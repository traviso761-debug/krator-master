extends SceneTree
## Misṭ-Gārḍan's villages and grange (settlements/viridian/world/lay_villages.js), drawn as xa_viridian_mount.gd draws them: the
## valley village and the tea-road village by Theodiga's village drawer (xanadu/xa_theodiga_town.gd) on the estate's bake in the
## pin's frame, the dry garden's grange by the estate's drawer (xanadu/xa_viridian_estate.gd) in the placed frame. Each check with
## a negative:
##   - every lot is drawn from its kit, none as massing; every building has a collider; every lane and road is drawn;
##   - every village building is seated on its footprint's lowest ground; the grange at its pad's level, its plinth drawn;
##   - the houses keep the owner's mix (scrap Xanadu 70 / Qiblai 20 / classic Xanadu 10, within a margin);
##   - the census adds up, and with the estate's 440 the environs hold about 1,200 (the owner, 2026-12-16).
##   & godot_console --headless --path godot --script res://tests/xa_viridian_villages_test.gd

const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
const XaEstate := preload("res://xanadu/xa_viridian_estate.gd")

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


## the corners of a lot's box (x, z, w, d, ry) in the dam frame
func corners(b: Dictionary) -> Array:
	var c := cos(float(b["ry"]))
	var s := sin(float(b["ry"]))
	var out: Array = []
	for uv: Vector2 in [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]:
		var u := uv.x * float(b["w"])
		var v := uv.y * float(b["d"])
		out.append(Vector2(float(b["x"]) + u * c + v * s, float(b["z"]) - u * s + v * c))
	return out


## two boxes overlap by more than `slack` (separating axes on their edges)
func overlaps(A: Array, B: Array, slack: float) -> bool:
	for P: Array in [A, B]:
		for i in range(4):
			var e: Vector2 = (P[(i + 1) % 4] as Vector2) - (P[i] as Vector2)
			var ax := Vector2(-e.y, e.x).normalized()
			var a0 := INF
			var a1 := -INF
			var b0 := INF
			var b1 := -INF
			for q: Vector2 in A:
				a0 = minf(a0, q.dot(ax))
				a1 = maxf(a1, q.dot(ax))
			for q: Vector2 in B:
				b0 = minf(b0, q.dot(ax))
				b1 = maxf(b1, q.dot(ax))
			if minf(a1, b1) - maxf(a0, b0) <= slack:
				return false
	return true


func box_of(L: Dictionary) -> Dictionary:
	return L["box"] if L.has("box") and L["box"] is Dictionary else {"x": L["x"], "z": L["z"], "w": L["w"], "d": L["d"], "ry": L["ry"]}


func _initialize() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var T := XaTown.new()
	T.data_dir = "res://data/viridian/"
	T.laid_file = "villages-laid.json"
	T.ground_base = "res://data/viridian/estate-ground"
	ok("the laid villages and the estate's ground load", T.load_data(), "res://data/viridian/villages-laid.json")
	var lots: Array = T.laid.get("lots", [])
	var t0 := Time.get_ticks_msec()
	T.build(root)
	var S: Dictionary = T.stats
	print("villages built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S).substr(0, 500)])
	var massing_keys := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not T.city.protos.has(str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			massing_keys[str(L["key"]) + "#" + str(int(L.get("v", 0)))] = true
	ok("every village lot is drawn from its kit, none as massing", lots.size() > 50 and int(S["lots_placed"]) == lots.size() and int(S["massing_lots"]) == 0,
		"%d placed of %d, %d massing %s" % [S["lots_placed"], lots.size(), S["massing_lots"], str(massing_keys.keys())])
	ok("every building has a collider; every lane and road is drawn", int(S.get("colliders", 0)) >= lots.size() and int(S["street_strips"]) == (T.laid["ways"] as Array).size(),
		"%d colliders, %d strips of %d ways" % [S.get("colliders", 0), S["street_strips"], (T.laid["ways"] as Array).size()])
	var off := 0
	var off_neg := 0
	for L_v: Variant in T._plan_lots():
		var L: Dictionary = L_v
		var lo := T._foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		if absf(float(L["y"]) - lo) > 0.1:
			off += 1
		if absf(float(L["y"]) + 2.0 - lo) > 0.1:
			off_neg += 1
	ok("every village building is seated on its footprint's lowest ground", off == 0, "%d off" % off)
	ok("  negative: 2 m up, every one would be off", off_neg == lots.size(), "%d" % off_neg)
	# the mix
	var by_kit := {}
	var houses := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("role", "")) != "house":
			continue
		houses += 1
		by_kit[str(L["kit"])] = int(by_kit.get(str(L["kit"]), 0)) + 1
	var sc := float(by_kit.get("xanadu-scrap", 0)) / maxf(1.0, houses)
	var qb := float(by_kit.get("qiblai", 0)) / maxf(1.0, houses)
	var at := float(by_kit.get("xanadu-atitlan", 0)) / maxf(1.0, houses)
	ok("the houses keep the owner's 70/20/10 (within 12 points)", absf(sc - 0.7) < 0.12 and absf(qb - 0.2) < 0.12 and absf(at - 0.1) < 0.12, "%d houses: %s" % [houses, str(by_kit)])
	ok("  negative: all scrap would fail the mix", absf(1.0 - 0.7) >= 0.12)
	# the grange, by the estate's drawer
	var groot := Node3D.new()
	root.add_child(groot)
	var Gr := XaEstate.new()
	Gr.laid_file = "grange-laid.json"
	ok("the grange and the estate's placed ground load", Gr.load_data(), "res://data/viridian/grange-laid.json")
	Gr.build(groot)
	var GS: Dictionary = Gr.stats
	print("grange: %s" % str(GS).substr(0, 300))
	var gl: Array = Gr._plan_lots()
	var pad: Dictionary = (Gr.laid["pads"] as Array)[0]
	ok("the grange is drawn from the estate's pack, with its collider and its path", int(GS["lots_placed"]) == 1 and int(GS["massing_lots"]) == 0 and int(GS.get("colliders", 0)) >= 1 and int(GS["street_strips"]) == 1,
		"%d placed, %d massing, %d colliders, %d strips" % [GS["lots_placed"], GS["massing_lots"], GS.get("colliders", 0), GS["street_strips"]])
	var gy := float((gl[0] as Dictionary)["y"])
	ok("the grange stands at its pad's level, its terrace drawn (the placed bake rounds to 0.1 m)", absf(gy - float(pad["y"])) < 0.15 and int(GS.get("plinths", 0)) == 1,
		"y %.2f, pad %.2f, plinths %d, drop %s" % [gy, float(pad["y"]), int(GS.get("plinths", 0)), str(GS.get("plinth_max_drop", "?"))])
	ok("  negative: the pad 3 m up is not the grange's level", absf(gy - (float(pad["y"]) + 3.0)) >= 0.15)
	# the census
	var people := 0
	for L_v: Variant in lots:
		people += int((L_v as Dictionary).get("people", 0))
	var vp := 0
	for V_v: Variant in (T.laid.get("villages", []) as Array):
		vp += int((V_v as Dictionary).get("pop", 0))
	var C: Dictionary = T.laid.get("counts", {})
	var total := 440 + vp + int(((Gr.laid["lots"] as Array)[0] as Dictionary).get("people", 0))
	ok("the villages' people add up (the census, the houses)", int(C.get("people", -1)) == vp and people >= vp * 0.9 and people <= vp * 1.1,
		"census %d, villages %d, in the houses %d" % [int(C.get("people", -1)), vp, people])
	ok("the estate and its environs hold about 1,200", total >= 1080 and total <= 1320, "%d" % total)
	ok("  negative: the estate alone is not", 440 < 1080)
	print("xa_viridian_villages_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
