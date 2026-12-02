extends RefCounted
## Guari's town (settlements/guari/PLAN.md stage G6a), drawn from godot/data/guari/guari-laid.json (core/city, baked in node by
## settlements/guari/bake_guari.js): the compounds (canchas), the huaca, the Four Benches' halls and the Izani tollhouse, each by
## the kit's own builder (guari/gu_arch.gd draw_into) into one KBuild a 120 m chunk (krator/kbuild.gd): a chunk is one mesh a
## material and one body of volumetric shapes, so the town is a few hundred draws, every footing and ramp still its own ground's.
## A builder draws a record; it decides nothing about where things go (CLAUDE.md).
##   laid      the records, as the host's map and the puna's exclusion read them (Esper's laid-town shape)
##   build     the chunks under the town root; stats: chunks, pieces, triangles, shapes, ms

const GuArch := preload("res://guari/gu_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const EsTown := preload("res://esper/es_town.gd")
const CHUNK := 120.0

var laid: Dictionary = {"centre": [0.0, 0.0]}
var stats := {"chunks": 0, "pieces": 0, "tris": 0, "shapes": 0, "ms": 0}
var chunks: Array = []


func load_data(path: String) -> bool:
	var doc: Variant = KData.read_json(path)
	if not (doc is Dictionary) or not (doc as Dictionary).has("lots"):
		return false
	laid = doc
	return true


## every record to draw: [kind, rec] (rec: x, z, yaw and the builder's own fields)
func records() -> Array:
	var out: Array = []
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = f_v
		out.append([str(f["kind"]), {"id": f["id"], "x": float(f["x"]), "z": float(f["z"]), "yaw": float(f["yaw"]), "panel": str(f.get("panel", "qori apu"))}])
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		out.append([str(e["kind"]), {"id": e["id"], "x": float(e["x"]), "z": float(e["z"]), "yaw": float(e["yaw"])}])
	var sp: Variant = laid.get("spring")
	if sp is Dictionary:
		for part: String in ["house", "basin"]:
			var r: Dictionary = ((sp as Dictionary)[part] as Dictionary).duplicate()
			out.append([str(r["kind"]), r])
	for key: String in ["canals", "terraces", "stores"]:
		for r_v: Variant in (laid.get(key, []) as Array):
			var r: Dictionary = (r_v as Dictionary).duplicate()
			out.append([str(r["kind"]), r])
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		out.append([str(L["kind"]), {"id": L["id"], "x": float(L["x"]), "z": float(L["z"]), "yaw": float(L["ry"]), "v": str(L["v"]),
			"w": float(L["w"]), "d": float(L["d"])}])
	# the hamlets (G6c, core/hamlet's records): each key to its builder
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		for r_v: Variant in (h.get("records", []) as Array):
			var r: Dictionary = r_v
			var kv: Array = HAMLET_KINDS.get(str(r["key"]), [])
			if kv.is_empty():
				continue
			var yaw := float(r["ry"])
			var rec := {"id": r["id"], "x": float(r["x"]), "z": float(r["z"]), "yaw": yaw}
			rec.merge(kv[1] as Dictionary)
			if str(kv[0]) == "hall":
				# the hall's plinth reaches 3.6 m further in front for its porch: its record is the plinth's middle
				rec["x"] = float(rec["x"]) - sin(yaw) * 1.8
				rec["z"] = float(rec["z"]) - cos(yaw) * 1.8
			out.append([str(kv[0]), rec])
	return out


## core/hamlet's keys (core/hamlet/ext/21-hamlet-guari.js) to the kit's builders and their fields
const HAMLET_KINDS := {
	"gu_cancha_small": ["cancha", {"v": "small"}], "gu_cancha_mid": ["cancha", {"v": "mid"}], "gu_cancha_lord": ["cancha", {"v": "lord"}],
	"gu_shrine": ["shrine", {}], "gu_hall_small": ["hall", {"w": 12.0, "d": 7.0}], "gu_qollqa": ["qollqa", {}],
	"gu_corral": ["corral", {"w": 14.0, "d": 10.0}], "gu_chuno": ["chuno", {"w": 12.0, "d": 8.0}],
}


## the roads out as earth strips as far as the drawn ground holds them (the near and mid rings, 9 km): beyond, the wide ring's
## 160 m cells are too coarse for a strip to lie on (the records hold the whole road for the open world)
const ROAD_DRAWN_M := 9000.0


func build(town_root: Node3D, mats: Dictionary, ground: Callable) -> void:
	var t0 := Time.get_ticks_msec()
	var by_cell := {}
	for R: Array in records():
		var rec: Dictionary = R[1]
		var key := Vector2i(floori(float(rec["x"]) / CHUNK), floori(float(rec["z"]) / CHUNK))
		if not by_cell.has(key):
			by_cell[key] = []
		(by_cell[key] as Array).append(R)
	var keys := by_cell.keys()
	keys.sort()
	for key: Vector2i in keys:
		var origin := Vector3((float(key.x) + 0.5) * CHUNK, 0.0, (float(key.y) + 0.5) * CHUNK)
		var node := Node3D.new()
		node.name = "Chunk_%d_%d" % [key.x, key.y]
		node.position = origin
		town_root.add_child(node)
		var B := KBuild.new()
		var ids: Array = []
		for R: Array in by_cell[key]:
			GuArch.draw_into(str(R[0]), R[1], mats, node, ground, B, origin)
			ids.append(str((R[1] as Dictionary)["id"]))
		B.commit(node, mats, "Build")
		node.set_meta("ids", ids)
		chunks.append(node)
		stats["pieces"] = int(stats["pieces"]) + ids.size()
		stats["tris"] = int(stats["tris"]) + int(B.stats["tris"])
		stats["shapes"] = int(stats["shapes"]) + int(B.stats["shapes"])
	stats["chunks"] = chunks.size()
	stats["ms"] = Time.get_ticks_msec() - t0


## the streets and the plaza as packed earth on the ground (G6b): Esper's street strips (esper/es_town.gd build_streets, taken,
## not copied) over the laid ways, with the plaza laid as strips 10 m wide across it
func build_streets(town_root: Node3D, repo_root: String, ground_ref: RefCounted) -> void:
	var es: RefCounted = EsTown.new()
	es.set("repo_root", repo_root)
	es.set("ground", ground_ref)
	var lw: Dictionary = laid.duplicate()
	var ways: Array = (laid.get("ways", []) as Array).duplicate()
	var pz: Dictionary = laid.get("plaza", {"x": 0.0, "z": 0.0, "hx": 60.0, "hz": 45.0})
	var c_arr: Array = laid.get("centre", [0.0, 0.0]) as Array
	var px := float(pz.get("x", float(c_arr[0])))
	var pz0 := float(pz.get("z", float(c_arr[1])))
	var hz := float(pz["hz"])
	var hx := float(pz["hx"])
	var n := int(ceil(2.0 * hz / 10.0))
	for i in range(n):
		var z := pz0 - hz + (float(i) + 0.5) * (2.0 * hz / float(n))
		ways.append({"id": "gu.plaza.%d" % i, "cls": "plaza", "w": 2.0 * hz / float(n) + 0.3, "pts": [[px - hx, z], [px + hx, z]]})
	# the roads out (G6c) to 9 km, a little higher off the ground (the mid ring's 32 m cells), and the hamlets' lanes
	for r_v: Variant in (laid.get("roads_out", []) as Array):
		var r: Dictionary = r_v
		var pts: Array = []
		for p_v: Variant in (r.get("pts", []) as Array):
			var p: Array = p_v
			if Vector2(float(p[0]), float(p[1])).length() > ROAD_DRAWN_M:
				break
			pts.append([float(p[0]), float(p[1])])
		if pts.size() >= 2:
			ways.append({"id": str(r["id"]), "cls": "avenue", "w": float(r.get("w", 6.0)), "pts": pts})
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		for l_v: Variant in ((h_v as Dictionary).get("lanes", []) as Array):
			ways.append({"id": "lane", "cls": "main", "w": float((l_v as Dictionary).get("w", 6.0)), "pts": (l_v as Dictionary)["pts"]})
	lw["ways"] = ways
	es.set("laid", lw)
	es.call("build_streets", town_root)
	stats["street_strips"] = int((es.get("stats") as Dictionary).get("street_strips", 0))
