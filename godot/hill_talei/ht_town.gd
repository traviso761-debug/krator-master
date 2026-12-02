extends RefCounted
## Hill Talei settlements & uplands builder (Airuna, Furtxa, Tumak, Samarfera, Nurzkeita, Uintarfera).
## Mirrors godot/guari/gu_town.gd: batches laid records into 120 m KBuild chunks via HtArch.draw_into
## and lays packed-earth town streets, market fairground strips, and regional drove roads via EsTown.

const HtArch := preload("res://hill_talei/ht_arch.gd")
const KBuild := preload("res://krator/kbuild.gd")
const EsTown := preload("res://esper/es_town.gd")

const CHUNK := 120.0
const ROAD_DRAWN_M := 9000.0
const LIST_KINDS := {
	"forges": "forge",
	"stores": "store",
	"circles": "circle",
	"stelae": "stele",
	"tombs": "tombs",
	"nuraghi": "nuraghe",
	"folds": "fold",
	"threshings": "threshing",
	"megaliths": "megalith",
}

var laid: Dictionary = {"centre": [0.0, 0.0]}
var stats := {"chunks": 0, "pieces": 0, "tris": 0, "shapes": 0, "ms": 0}
var chunks: Array = []

const HAMLET_KINDS := {
	"ht_baserri_small": ["baserri", {"v": "small"}],
	"ht_baserri": ["baserri", {"v": "mid"}],
	"ht_baserri_lord": ["baserri", {"v": "lord"}],
	"ht_txabola": ["txabola", {}],
	"ht_shrine": ["shrine", {}],
	"ht_council_small": ["council", {}],
	"ht_store": ["store", {}],
	"ht_fold": ["fold", {}],
	"ht_threshing": ["threshing", {}],
	"ht_forge": ["forge", {}],
}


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
		f["x"] = float(f.get("x", 0.0))
		f["z"] = float(f.get("z", 0.0))
		f["yaw"] = float(f.get("yaw", 0.0))
		if not f.has("name"):
			f["name"] = "airuna"
		out.append([str(f["kind"]), f])
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		out.append([str(e["kind"]), e.duplicate()])
	for key: String in LIST_KINDS.keys():
		var fallback_kind: String = str(LIST_KINDS[key])
		for r_v: Variant in (laid.get(key, []) as Array):
			var r: Dictionary = (r_v as Dictionary).duplicate()
			out.append([str(r.get("kind", fallback_kind)), r])
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var kind := str(L.get("kind", "baserri"))
		var kv: Array = HAMLET_KINDS.get(str(L.get("key", "")), [])
		var rec := {
			"id": L["id"], "x": float(L["x"]), "z": float(L["z"]),
			"yaw": float(L.get("ry", L.get("yaw", 0.0))),
			"v": str(L.get("v", "mid")),
		}
		if L.has("name"):
			rec["name"] = L["name"]
		if not kv.is_empty():
			kind = str(kv[0])
			rec.merge(kv[1] as Dictionary, false)
		out.append([kind, rec])
	for h_v: Variant in (laid.get("hamlets", []) as Array):
		var h: Dictionary = h_v
		for r_v: Variant in (h.get("records", []) as Array):
			var r: Dictionary = r_v
			var kv: Array = HAMLET_KINDS.get(str(r.get("key", "")), [])
			if kv.is_empty():
				continue
			var rec := {
				"id": r["id"], "x": float(r["x"]), "z": float(r["z"]),
				"yaw": float(r.get("ry", 0.0)),
			}
			rec.merge(kv[1] as Dictionary)
			out.append([str(kv[0]), rec])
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
			HtArch.draw_into(str(R[0]), R[1], mats, node, ground, B, origin)
			ids.append(str((R[1] as Dictionary).get("id", "")))
		B.commit(node, mats, "Build")
		node.set_meta("ids", ids)
		chunks.append(node)
		stats["pieces"] = int(stats["pieces"]) + ids.size()
		stats["tris"] = int(stats["tris"]) + int(B.stats["tris"])
		stats["shapes"] = int(stats["shapes"]) + int(B.stats["shapes"])
	stats["chunks"] = chunks.size()
	stats["ms"] = Time.get_ticks_msec() - t0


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
	var hx: float = float(pz.get("hx", 30.0))
	var hz: float = float(pz.get("hz", 24.0))
	if hx > 1.0 and hz > 1.0:
		var z := pz0 - hz + 5.0
		while z <= pz0 + hz - 4.0:
			ways.append({"id": "ht.plaza.%d" % int(z), "cls": "square", "w": 11.0, "pts": [[px - hx, z], [px + hx, z]]})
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
				var lpts: Array = ld.get("pts", [])
				if lpts.size() >= 2:
					ways.append({"id": h["id"], "cls": "lane", "w": float(ld.get("w", 3.4)), "pts": lpts})
			elif l_v is Array and (l_v as Array).size() >= 2:
				ways.append({"id": h["id"], "cls": "lane", "w": 3.4, "pts": l_v})
	lw["ways"] = ways
	es.set("laid", lw)
	es.call("build_streets", town_root)


static func _clip_pts(pts: Array, max_r: float) -> Array:
	var out: Array = []
	for p_v: Variant in pts:
		var p: Array = p_v
		if Vector2(float(p[0]), float(p[1])).length() > max_r:
			break
		out.append(p)
	return out
