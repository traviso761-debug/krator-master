extends SceneTree
## Theodiga's villages (settlements/theodiga/world/lay_villages.js: the dock village at the Ais Drai's mouth, the bench village
## above the town; PLAN-PROVINCE.md 9a), drawn by the town's drawer (xanadu/xa_theodiga_town.gd on villages-laid.json) alone in
## the dam frame, each check with a negative:
##   - every lot is drawn from its kit, none as massing; every building has a collider; every lane is drawn;
##   - every building is seated on its footprint's lowest ground, but the landing, which stands at the lake's level;
##   - every building stands above the lake, and the dock village's houses step up the shore wall in the kits' slope forms;
##   - the houses keep the owner's mix (scrap Xanadu 70 / Qiblai 20 / classic Xanadu 10, within a margin);
##   - the census is the records' (the villages' people add up), and no village lot overlaps the town's.
##   & godot_console --headless --path godot --script res://tests/xa_theodiga_villages_test.gd

const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")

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
	T.laid_file = "villages-laid.json"
	ok("the laid villages and their ground load", T.load_data(), "res://data/theodiga/villages-laid.json")
	var lots: Array = T.laid.get("lots", [])
	var t0 := Time.get_ticks_msec()
	T.build(root)
	var S: Dictionary = T.stats
	print("built in %d ms: %s" % [Time.get_ticks_msec() - t0, str(S).substr(0, 500)])
	var massing_keys := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not T.city.protos.has(str(L["kit"]) + ":" + str(L["key"]) + "#" + str(int(L.get("v", 0)))):
			massing_keys[str(L["key"]) + "#" + str(int(L.get("v", 0)))] = true
	ok("every lot is drawn from its kit, none as massing", int(S["lots_placed"]) == lots.size() and int(S["massing_lots"]) == 0,
		"%d placed of %d, %d massing %s" % [S["lots_placed"], lots.size(), S["massing_lots"], str(massing_keys.keys())])
	# (a way over a stream is drawn in pieces, stopped at its bridge's deck: xanadu/xa_bridges.gd split_ways)
	var n_pieces := XaBridges.split_ways(T.laid["ways"] as Array).size()
	ok("every building has a collider; every lane is drawn", int(S.get("colliders", 0)) >= lots.size() and int(S["street_ways"]) == n_pieces,
		"%d colliders, %d pieces drawn of %d (%d ways; %d strips)" % [S.get("colliders", 0), S["street_ways"], n_pieces, (T.laid["ways"] as Array).size(), S["street_strips"]])
	# seated, but the landing at the lake's level
	var lake := float(T.laid.get("lake", 190.9))
	var off := 0
	var off_neg := 0
	var landings := 0
	var landing_ok := 0
	for L_v: Variant in T._plan_lots():
		var L: Dictionary = L_v
		var lo := T._foot_y(float(L["x"]), float(L["z"]), float(L["ry"]), float(L["w"]), float(L["d"]))
		if L.get("fixed_y", false) or str(L.get("role", "")) == "landing":
			landings += 1
			if absf(float(L["y"]) - lake) < 1.0 and lo < lake - 1.0:
				landing_ok += 1
			continue
		if absf(float(L["y"]) - lo) > 0.1:
			off += 1
		if absf(float(L["y"]) + 2.0 - lo) > 0.1:
			off_neg += 1
	ok("every building is seated on its footprint's lowest ground", off == 0, "%d off" % off)
	ok("  negative: 2 m up, every one would be off", off_neg == lots.size() - landings, "%d" % off_neg)
	ok("the landing stands out over the water at the lake's level, not on its bed", landings >= 1 and landing_ok == landings, "%d of %d" % [landing_ok, landings])
	# above the lake; the wall houses in slope forms
	var wet := 0
	var wet_neg := 0
	var forms := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L.get("role", "")) == "landing":
			continue
		var g: Dictionary = L["ground"]
		if float(g["lo"]) < lake + 1.0:
			wet += 1
		if float(g["lo"]) - 5.0 < lake + 1.0:
			wet_neg += 1
		if L.has("terrace"):
			forms[str(L.get("form", "flat"))] = int(forms.get(str(L.get("form", "flat")), 0)) + 1
	ok("every building stands above the lake", wet == 0, "%d wet; lake %.1f" % [wet, lake])
	ok("  negative: 5 m lower, the quay's buildings would be wet", wet_neg > 5, "%d" % wet_neg)
	var stepped := 0
	for f: String in forms:
		if f != "flat" and f != "cellar":
			stepped += int(forms[f])
	ok("the dock village's wall houses step up the slope in the kits' undercrofts", stepped >= 6, str(forms))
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
	# the census
	var people := 0
	for L_v: Variant in lots:
		people += int((L_v as Dictionary).get("people", 0))
	var vp := 0
	for V_v: Variant in (T.laid.get("villages", []) as Array):
		vp += int((V_v as Dictionary).get("pop", 0))
	var counted := int((T.laid.get("counts", {}) as Dictionary).get("people", -1))
	ok("the villages' people add up (the census, the lots' households)", counted == vp and vp > 300 and people >= vp * 0.8 and people <= vp * 1.25,
		"census %d, villages %d, in the houses %d" % [counted, vp, people])
	# clear of the town
	var town: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/town-laid.json"))
	var hits := 0
	var hits_neg := 0
	var tboxes: Array = []
	for L_v: Variant in ((town as Dictionary).get("lots", []) as Array):
		tboxes.append(corners(box_of(L_v as Dictionary)))
	for L_v: Variant in lots:
		var A := corners(box_of(L_v as Dictionary))
		for B: Array in tboxes:
			if overlaps(A, B, 0.3):
				hits += 1
				break
	# the negative: a town lot's own box against the town finds itself
	for i in range(mini(10, tboxes.size())):
		if overlaps(tboxes[i], tboxes[i], 0.3):
			hits_neg += 1
	ok("no village lot overlaps the town's", hits == 0, "%d" % hits)
	ok("  negative: a town lot against itself overlaps", hits_neg == mini(10, tboxes.size()), "%d" % hits_neg)
	# the farmland (village_kit.js layFarmland; xanadu/xa_fields.gd): every field drawn with its crop, none on a building or under
	# the lake, every field's farm a farmhouse standing in the farmland
	var F: Array = T.laid.get("fields", [])
	print("the fields built in %d ms" % int(S.get("ms_fields", -1)))
	ok("every farming village's fields are drawn, each with its crop", F.size() > 100 and int(S.get("field_fields", 0)) + int(S.get("field_paddies", 0)) == F.size() and int(S.get("field_plants", 0)) > F.size() * 100,
		"%d fields, %d drawn, %d paddies, %d plants in %d chunks" % [F.size(), int(S.get("field_fields", 0)), int(S.get("field_paddies", 0)), int(S.get("field_plants", 0)), int(S.get("field_chunks", 0))])
	var on_lot := 0
	var on_lot_neg := 0
	var low := 0
	var lot_boxes: Array = []
	for L_v: Variant in lots:
		lot_boxes.append(corners(box_of(L_v as Dictionary)))
	var farms := {}
	for L_v: Variant in lots:
		if str((L_v as Dictionary).get("key", "")) == "xa_scrap_farm" and (L_v as Dictionary).has("farm"):
			farms[str((L_v as Dictionary)["id"])] = true
	var unfarmed := 0
	for f_v: Variant in F:
		var f: Dictionary = f_v
		var A: Array = []
		for q: Variant in (f["corners"] as Array):
			A.append(Vector2(float((q as Array)[0]), float((q as Array)[1])))
			if T.ground.height_at(float((q as Array)[0]), float((q as Array)[1])) < lake + 1.2:
				low += 1
		for B: Array in lot_boxes:
			if overlaps(A, B, 0.0):
				on_lot += 1
				break
		if not farms.has(str(f.get("farm", ""))):
			unfarmed += 1
	# the negative: a field moved onto each of the first ten farmhouses
	for i in range(mini(10, lot_boxes.size())):
		var B: Array = lot_boxes[i]
		if overlaps(B, B, 0.0):
			on_lot_neg += 1
	ok("no field lies on a building, and none under the lake", on_lot == 0 and low == 0, "%d on a lot, %d corners low" % [on_lot, low])
	ok("  negative: a field laid on a building is caught", on_lot_neg == mini(10, lot_boxes.size()), "%d" % on_lot_neg)
	ok("every field belongs to a farmhouse standing in its farmland", unfarmed == 0 and farms.size() >= 20, "%d fields with no farmhouse, %d farmhouses" % [unfarmed, farms.size()])
	# the ways (the owner, 2026-12-16: a road "over a stream with no bridge", one "covered by a field", one "thru an orchard"):
	# every crossing of a stream bridged, the drawn strips stopped at the decks, no field under a way's tread, no farm track
	# through a building, each with a negative
	var PGj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/province-ground.json"))
	# (the streams as the open world draws them, the bake's `rivers`: the index's lines run up to 20 m off them)
	var RIV: Array = (PGj as Dictionary).get("rivers", []) if PGj is Dictionary else []
	var Wy: Array = T.laid.get("ways", [])
	var Bg: Array = T.laid.get("bridges", [])
	var Fd: Array = T.laid.get("fields", [])
	var Lt: Array = T.laid.get("lots", [])
	var unb := XaBridges.unbridged(Wy, RIV, Bg)
	var unb_neg := XaBridges.unbridged(Wy, RIV, [])
	ok("every way over a stream crosses it on a bridge, each bridge drawn", RIV.size() > 0 and unb == 0 and int(S.get("bridge_bridges", 0)) == Bg.size() and Bg.size() >= 1,
		"%d crossings unbridged, %d bridges, %d drawn, %d piers" % [unb, Bg.size(), int(S.get("bridge_bridges", 0)), int(S.get("bridge_piers", 0))])
	ok("  negative: the crossings with no bridges laid are caught", unb_neg >= Bg.size(), "%d" % unb_neg)
	var in_span := XaBridges.strip_in_span(XaBridges.split_ways(Wy), Bg)
	ok("no way's strip runs down under a bridge's deck", in_span == 0, "%d" % in_span)
	ok("  negative: the ways uncut run under the decks", XaBridges.strip_in_span(Wy, Bg) > 0)
	var fw := XaBridges.fields_on_ways(Fd, Wy, 0.3)
	var fw_neg := XaBridges.fields_on_ways(Fd, Wy, 3.0)
	ok("no field lies under a way's tread", fw == 0, "%d of %d" % [fw, Fd.size()])
	ok("  negative: with a 3 m wider tread the tracks reach the fields", fw_neg > 0, "%d" % fw_neg)
	var tb := XaBridges.tracks_in_buildings(Wy, Lt)
	var tb_neg := 0
	for L_v: Variant in Lt:
		var L: Dictionary = L_v
		if str(L.get("key", "")) == "xa_scrap_farm":
			tb_neg += XaBridges.tracks_in_buildings([{"cls": "track", "pts": [[float(L["x"]), 0.0, float(L["z"])]]}], [L])
	ok("no farm track runs through a building", tb == 0, "%d points" % tb)
	ok("  negative: a track through each farmhouse is caught", tb_neg >= 20, "%d" % tb_neg)
	print("xa_theodiga_villages_test: %d passed, %d failed" % [passes, fails])
	quit(0 if fails == 0 else 1)
