extends RefCounted
## Umapampa Stage U2 town builder (settlements/umapampa/PLAN.md):
## Mirrors godot/guari/gu_town.gd & hill_talei/ht_town.gd: loads godot/data/umapampa/umapampa-laid.json,
## batches Guari compounds, highland-adapted Jimjamite Quarter buildings (Umapampa-Pēṭṭai), Lunar Megalith
## Sanctuary Ridge landmarks, Foreign Factor Row, Maidan piers, and outskirt qollqa storehouses into 120 m
## KBuild chunks via UmArch.draw_into, and lays packed-earth ways, plaza, and Maidan fair avenues via EsTown.

const UmArch := preload("res://umapampa/um_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const EsTown := preload("res://esper/es_town.gd")
const CHUNK := 120.0
const ROAD_DRAWN_M := 9000.0

var laid: Dictionary = {"centre": [0.0, 0.0]}
var stats := {"chunks": 0, "pieces": 0, "tris": 0, "inverted": 0, "shapes": 0, "ms": 0}
var chunks: Array = []


func load_data(path: String) -> bool:
	var doc: Variant = KData.read_json(path)
	if not (doc is Dictionary) or not (doc as Dictionary).has("lots"):
		return false
	laid = doc
	return true


func records() -> Array:
	var out: Array = []
	for f_v: Variant in (laid.get("fixed", []) as Array):
		var f: Dictionary = (f_v as Dictionary).duplicate()
		out.append([str(f["kind"]), f])
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = (e_v as Dictionary).duplicate()
		out.append([str(e["kind"]), e])
	for m_v: Variant in (laid.get("megaliths", []) as Array):
		var m: Dictionary = (m_v as Dictionary).duplicate()
		out.append([str(m.get("kind", "megalith")), m])
	for p_v: Variant in (laid.get("maidan", []) as Array):
		var p: Dictionary = (p_v as Dictionary).duplicate()
		out.append([str(p.get("kind", "jj_maidan_pier")), p])
	var sp: Variant = laid.get("spring")
	if sp is Dictionary:
		for part: String in ["house", "basin"]:
			if (sp as Dictionary).has(part):
				var r: Dictionary = ((sp as Dictionary)[part] as Dictionary).duplicate()
				out.append([str(r["kind"]), r])
	for key: String in ["canals", "terraces", "stores"]:
		for r_v: Variant in (laid.get(key, []) as Array):
			var r: Dictionary = (r_v as Dictionary).duplicate()
			out.append([str(r["kind"]), r])
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var rec := {
			"id": L["id"],
			"x": float(L["x"]),
			"z": float(L["z"]),
			"yaw": float(L["ry"]),
			"v": str(L["v"]),
			"w": float(L["w"]),
			"d": float(L["d"]),
		}
		if L.has("plaque"):
			rec["plaque"] = L["plaque"]
		out.append([str(L["kind"]), rec])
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
			UmArch.draw_into(str(R[0]), R[1], mats, node, ground, B, origin)
			ids.append(str((R[1] as Dictionary).get("id", "")))
		B.commit(node, mats, "Build")
		node.set_meta("ids", ids)
		chunks.append(node)
		stats["pieces"] = int(stats["pieces"]) + ids.size()
		stats["tris"] = int(stats["tris"]) + int(B.stats["tris"])
		stats["inverted"] = int(stats["inverted"]) + int(B.stats["inverted"])
		stats["shapes"] = int(stats["shapes"]) + int(B.stats["shapes"])
	stats["chunks"] = chunks.size()
	stats["ms"] = Time.get_ticks_msec() - t0


func build_streets(town_root: Node3D, repo_root: String, ground_ref: RefCounted) -> void:
	var es: RefCounted = EsTown.new()
	es.set("repo_root", repo_root)
	es.set("ground", ground_ref)
	var lw: Dictionary = laid.duplicate()
	var ways: Array = (laid.get("ways", []) as Array).duplicate()
	var pz: Dictionary = laid.get("plaza", {"x": 0.0, "z": 0.0, "hx": 52.0, "hz": 40.0})
	var c_arr: Array = laid.get("centre", [0.0, 0.0]) as Array
	var px := float(pz.get("x", float(c_arr[0])))
	var pz0 := float(pz.get("z", float(c_arr[1])))
	var hz := float(pz["hz"])
	var hx := float(pz["hx"])
	var n := int(ceil(2.0 * hz / 10.0))
	for i in range(n):
		var z := pz0 - hz + (float(i) + 0.5) * (2.0 * hz / float(n))
		ways.append({"id": "um.plaza.%d" % i, "cls": "plaza", "w": 2.0 * hz / float(n) + 0.3, "pts": [[px - hx, z], [px + hx, z]]})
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
	lw["ways"] = ways
	es.set("laid", lw)
	es.call("build_streets", town_root)
	stats["street_strips"] = int((es.get("stats") as Dictionary).get("street_strips", 0))
