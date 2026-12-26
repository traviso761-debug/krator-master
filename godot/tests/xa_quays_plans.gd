extends RefCounted
## The Xanadu towns' plans that hold the low quay (kits/xanadu xa_quay), each with its own ground and its lake's level: read by
## tests/xa_quays_test.gd (the check) and tests/xa_quays_shots.gd (the pictures).

const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const LAKE := -520.0

var quays: Array = []          # {town, level, L, raw, h (the ground, a Callable), lots, boats}
var level_only: Array = []     # the quays whose ground is not in the checkout
var keep: Array = []           # the towns' own objects: a Callable does not hold the RefCounted it is on


func add(town: String, level: float, lots: Array, h: Callable, boats: Array = []) -> void:
	for L_v: Variant in lots:
		if str((L_v as Dictionary).get("key", "")) == "xa_quay":
			quays.append({"town": town, "level": level, "L": (L_v as Dictionary).duplicate(), "raw": (L_v as Dictionary).duplicate(), "h": h, "lots": lots, "boats": boats})


func grid(b: PackedFloat32Array, n: int, half: float, cell: float) -> Callable:
	return func(x: float, z: float) -> float:
		var fx := clampf((x + half) / cell, 0.0, n - 1.001)
		var fz := clampf((z + half) / cell, 0.0, n - 1.001)
		var i := int(fx)
		var j := int(fz)
		return lerpf(lerpf(b[j * n + i], b[j * n + i + 1], fx - i), lerpf(b[(j + 1) * n + i], b[(j + 1) * n + i + 1], fx - i), fz - j)


func gather() -> void:
	var E: RefCounted = load("res://xanadu/xa_erehwon_city_town.gd").new()
	E.load_data()
	keep.append(E)
	add("erehwon", LAKE, E.split_lots()["buildings"], E.height_at, E.boat_lots())
	var P: RefCounted = load("res://xanadu/xa_pher_town.gd").new()
	P.load_data()
	keep.append(P)
	add("pher", LAKE, P.page_lots(), P.height_at, P.boat_lots())
	var W: RefCounted = load("res://xanadu/xa_lightwall_town.gd").new()
	W.load_data()
	keep.append(W)
	add("lightwall", float(W._datum_m) + float(W.ground_meta["lake_y_rel"]), W.page_lots(), W.height_at, W.boat_lots())
	var M: RefCounted = load("res://xanadu/xa_lower_villages_mount.gd").new()
	var LV: Dictionary = KData.read_json("res://data/lower-lake-survey/lower-villages-laid.json")
	keep.append(M)
	var cuts := FileAccess.get_file_as_bytes("res://data/lower-lake-survey/lower-villages-cut-ground.bin")
	for v: Dictionary in (LV["villages"] as Array):
		var dm := float(v["frame"]["datum_m"])
		add("lower", dm, M._world_lots(v["lots"], dm), M._height_fn_for(v, cuts), v["boats"])
	var LT: Dictionary = KData.read_json("res://data/xanadu-lake/towns.json")
	for t: Dictionary in (LT["towns"] as Array):
		var gb := FileAccess.get_file_as_bytes(str((t.get("ground", {}) if t.get("ground") is Dictionary else {}).get("file", "res://none"))) if t.get("ground") is Dictionary else PackedByteArray()
		if gb.size() != 401 * 401 * 4:
			if not (t.get("lots", []) as Array).is_empty():
				print("NOTE  ", t["key"], ": no page ground (git lfs pull --include=godot/data/xanadu-lake/ground)")
			continue
		var f := gb.to_float32_array()
		for i in f.size():
			f[i] += LAKE
		add("lake", LAKE, XsLakeTownBuild.page_lots(t), grid(f, 401, 2000.0, 10.0))
	var T: RefCounted = load("res://xanadu/xa_theodiga_town.gd").new()
	T.laid_file = "villages-laid.json"
	T.load_data()
	keep.append(T)
	add("theodiga", float(T.laid["lake"]), T.laid["lots"], Callable(T.ground, "height_at"))
	var G: Node = load("res://gihon.gd").new()
	var gh := PackedFloat32Array()
	for j in 129:
		for i in 129:
			gh.append(G._compute_gihon_height(i * 16.0 - 1024.0, j * 16.0 - 1024.0))
	add("gihon", -1685.0, [{"id": "gh.quay", "key": "xa_quay", "v": 0, "x": -68.0, "z": -264.0, "ry": PI, "y": -1685.0, "w": 34.0, "d": 16.0}], grid(gh, 129, 1024.0, 16.0))
	G.free()
	for n: String in ["bay", "east", "west"]:
		var S: Dictionary = KData.read_json("res://data/south-sites/%s_isle-laid.json" % n)
		if n == "east":
			# its reef platform (masonry, 52 m square, its top at land_y), the bed 4 m down round it
			add("south", LAKE, S["lots"], func(x: float, z: float) -> float: return -516.6 if absf(x) < 26.0 and z < 24.5 else -524.0)
		else:
			for L: Dictionary in (S["lots"] as Array):
				if str(L.get("key", "")) == "xa_quay":
					level_only.append(L)
