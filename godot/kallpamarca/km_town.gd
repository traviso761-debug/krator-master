extends RefCounted
## Kallpamarca town & country chunk builder (settlements/kallpamarca/PLAN.md):
## Batches Northern Huaca, Hanan Tiguantin Bench Hall, Pasture Gatehouse, Tower-Honey Vaults,
## 3 Charcoal Yards, 14 qollqa stores, spring-house/basin/canals/terraces, Guari canchas,
## 12 T3 hamlets & 3 seasonal expedition camps into 120 m KBuild chunks, plus 2 live-toggleable Pasture Muster camps.

const KmArch := preload("res://kallpamarca/km_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const EsTown := preload("res://esper/es_town.gd")
const CHUNK := 120.0
const ROAD_DRAWN_M := 9000.0

const HAMLET_KINDS := {
	"gu_cancha_small": ["cancha", {"v": "small"}], "gu_cancha_mid": ["cancha", {"v": "mid"}], "gu_cancha_lord": ["cancha", {"v": "lord"}],
	"gu_shrine": ["shrine", {}], "gu_hall_small": ["hall", {"w": 12.0, "d": 7.0}], "gu_qollqa": ["qollqa", {}],
	"gu_corral": ["corral", {"w": 14.0, "d": 10.0}], "gu_chuno": ["chuno", {"w": 12.0, "d": 8.0}],
}

var laid: Dictionary = {"centre": [0.0, 0.0]}
var stats := {"chunks": 0, "pieces": 0, "tris": 0, "inverted": 0, "shapes": 0, "ms": 0, "fair_camp_pieces": 0}
var chunks: Array = []
var fair_camps_root: Node3D = null
var _fair_camp_pieces := 0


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
		out.append([str(L["kind"]), {
			"id": L["id"], "x": float(L["x"]), "z": float(L["z"]), "yaw": float(L["ry"]),
			"v": str(L["v"]), "w": float(L["w"]), "d": float(L["d"]),
		}])
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v as Dictionary
		for r_v: Variant in (h.get("records", []) as Array):
			var r: Dictionary = r_v as Dictionary
			var kv: Array = HAMLET_KINDS.get(str(r.get("key", "")), [])
			if kv.is_empty():
				continue
			var yaw := float(r["ry"])
			var rec := {"id": r["id"], "x": float(r["x"]), "z": float(r["z"]), "yaw": yaw}
			rec.merge(kv[1] as Dictionary)
			if str(kv[0]) == "hall":
				rec["x"] = float(rec["x"]) - sin(yaw) * 1.8
				rec["z"] = float(rec["z"]) - cos(yaw) * 1.8
			out.append([str(kv[0]), rec])
	for cm_v: Variant in (laid.get("camps", []) as Array):
		var cm: Dictionary = cm_v as Dictionary
		var focus := str(cm.get("focus", "wormwick"))
		for t_v: Variant in (cm.get("records", []) as Array):
			var t: Dictionary = t_v as Dictionary
			out.append([str(t.get("kind", "km_expedition_tent")), {
				"id": str(t["id"]), "x": float(t["x"]), "z": float(t["z"]),
				"yaw": float(t.get("ry", 0.0)), "w": float(t.get("w", 5.8)),
				"d": float(t.get("d", 4.4)), "h": float(t.get("h", 2.9)),
				"focus": str(t.get("focus", focus)), "roleKind": str(t.get("roleKind", "dwelling")),
			}])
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
			KmArch.draw_into(str(R[0]), R[1], mats, node, ground, B, origin)
			ids.append(str((R[1] as Dictionary).get("id", "")))
		B.commit(node, mats, "Build")
		node.set_meta("ids", ids)
		chunks.append(node)
		stats["pieces"] = int(stats["pieces"]) + ids.size()
		stats["tris"] = int(stats["tris"]) + int(B.stats["tris"])
		stats["inverted"] = int(stats["inverted"]) + int(B.stats["inverted"])
		stats["shapes"] = int(stats["shapes"]) + int(B.stats["shapes"])
	_build_fair_camps(town_root, mats, ground)
	stats["chunks"] = chunks.size()
	stats["ms"] = Time.get_ticks_msec() - t0


func _build_fair_camps(town_root: Node3D, mats: Dictionary, ground: Callable) -> void:
	var fcamps: Array = laid.get("fair_camps", []) as Array
	_fair_camp_pieces = 0
	if fcamps.is_empty():
		return
	fair_camps_root = Node3D.new()
	fair_camps_root.name = "PastureMusterCamps"
	fair_camps_root.visible = false
	town_root.add_child(fair_camps_root)
	var B := KBuild.new()
	var ids: Array = []
	for fc_v: Variant in fcamps:
		var fc: Dictionary = fc_v as Dictionary
		var focus := str(fc.get("focus", "pasture_muster"))
		for t_v: Variant in (fc.get("records", []) as Array):
			var t: Dictionary = t_v as Dictionary
			var kind := str(t.get("kind", "km_expedition_tent"))
			var rec := {
				"id": str(t["id"]), "x": float(t["x"]), "z": float(t["z"]),
				"yaw": float(t.get("ry", 0.0)), "w": float(t.get("w", 5.8)),
				"d": float(t.get("d", 4.4)), "h": float(t.get("h", 2.9)),
				"focus": focus, "roleKind": str(t.get("roleKind", "dwelling")),
			}
			KmArch.draw_into(kind, rec, mats, fair_camps_root, ground, B, Vector3.ZERO)
			ids.append(rec["id"])
	B.commit(fair_camps_root, mats, "MusterTents")
	fair_camps_root.set_meta("ids", ids)
	_fair_camp_pieces = ids.size()
	stats["fair_camp_pieces"] = _fair_camp_pieces


func set_fair_active(active: bool) -> int:
	if fair_camps_root != null:
		fair_camps_root.visible = active
	return _fair_camp_pieces if active else 0


func build_streets(town_root: Node3D, repo_root: String, ground_ref: RefCounted) -> void:
	var es: RefCounted = EsTown.new()
	es.set("repo_root", repo_root)
	es.set("ground", ground_ref)
	var lw: Dictionary = laid.duplicate()
	var ways: Array = (lw.get("ways", []) as Array).duplicate()
	var c_arr: Array = lw.get("centre", [0.0, 0.0]) as Array
	var pz: Dictionary = lw.get("plaza", {})
	var px: float = float(pz.get("x", float(c_arr[0])))
	var pz0: float = float(pz.get("z", float(c_arr[1])))
	var hx: float = float(pz.get("hx", 38.0))
	var hz: float = float(pz.get("hz", 28.0))
	if hx > 1.0 and hz > 1.0:
		var z := pz0 - hz + 5.0
		while z <= pz0 + hz - 4.0:
			ways.append({"id": "km.plaza.%d" % int(z), "cls": "square", "w": 11.0, "pts": [[px - hx, z], [px + hx, z]]})
			z += 10.0
	var roads_raw: Variant = laid.get("roads_out", laid.get("roadsOut", []))
	for R_v: Variant in (roads_raw as Array):
		var R: Dictionary = R_v
		if not R.has("pts"):
			continue
		var clipped := _clip_pts(R["pts"] as Array, ROAD_DRAWN_M)
		if clipped.size() >= 2:
			ways.append({"id": R["id"], "cls": "road", "w": float(R.get("w", 5.0)), "pts": clipped})
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		for l_v: Variant in (h.get("lanes", []) as Array):
			if l_v is Dictionary:
				var ld: Dictionary = l_v
				ways.append({"id": "%s.%d" % [h["id"], ways.size()], "cls": "lane", "w": float(ld.get("w", 4.0)), "pts": ld["pts"]})
	lw["ways"] = ways
	lw["lots"] = []
	lw["squares"] = []
	es.set("laid", lw)
	es.call("build_streets", town_root)


static func _clip_pts(pts: Array, max_r: float) -> Array:
	var out: Array = []
	for p_v: Variant in pts:
		var p: Array = p_v
		if Vector2(float(p[0]), float(p[1])).length() > max_r:
			break
		out.append([float(p[0]), float(p[1])])
	return out
