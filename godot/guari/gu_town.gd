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
	return out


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
	var pz: Dictionary = laid.get("plaza", {"hx": 60.0, "hz": 45.0})
	var hz := float(pz["hz"])
	var hx := float(pz["hx"])
	var n := int(ceil(2.0 * hz / 10.0))
	for i in range(n):
		var z := -hz + (float(i) + 0.5) * (2.0 * hz / float(n))
		ways.append({"id": "gu.plaza.%d" % i, "cls": "plaza", "w": 2.0 * hz / float(n) + 0.3, "pts": [[-hx, z], [hx, z]]})
	lw["ways"] = ways
	es.set("laid", lw)
	es.call("build_streets", town_root)
	stats["street_strips"] = int((es.get("stats") as Dictionary).get("street_strips", 0))
