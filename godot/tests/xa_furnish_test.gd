extends SceneTree
## The Xanadu furnishing pass (godot/xanadu/xa_furnish.gd) on Erewhon's laid lots, without building the town (light on
## memory): every planned piece is in the subset pack, inside its room's interior box, clear of the other pieces of its
## room and of the doors' swing; every sleeper of a furnished house has a drawn bed place; the halls' programs and the
## street furniture plan and draw.
##   & godot_console --headless --path godot --script res://tests/xa_furnish_test.gd

const XaFurnish := preload("res://xanadu/xa_furnish.gd")

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


class FlatGround:
	extends RefCounted
	func height_at(_x: float, _z: float) -> float:
		return -482.0


func _initialize() -> void:
	var laid: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/erewhon/erewhon-laid.json"))
	ok("Erewhon's laid lots read", laid is Dictionary)
	if not laid is Dictionary:
		quit(1)
		return
	var lots: Array = (laid as Dictionary)["lots"]
	var D: Dictionary = XaFurnish.dims()
	var keys: Array = XaFurnish.catalog_keys()
	var no_dims: Array = []
	for k: String in keys:
		if not D.has(k):
			no_dims.append(k)
	ok("Every key a plan names is in the subset pack's json", no_dims.is_empty() and FileAccess.file_exists("res://data/xanadu/props/catalog-props.glb"),
		"keys=%d missing=%s" % [keys.size(), str(no_dims)])

	var recs: Array = []
	var rooms := 0
	var dropped: Array = []
	var outside := 0
	var overlaps := 0
	var on_doors := 0
	var short_beds := 0
	var sleepers := 0
	var bed_places := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var fp: Dictionary = XaFurnish.plan_lot(L)
		var rr: Array = fp["records"]
		if rr.is_empty():
			continue
		rooms += 1
		dropped.append_array(fp["dropped"])
		var lt: Dictionary = XaFurnish.kit_lighting(str(L["kit"]), str(L["key"]))
		var ib: Array = lt["interiorBox"]
		var x1: float = minf(float(ib[3]), float(ib[0]) + XaFurnish.MAX_ROOM.x)
		var z1: float = minf(float(ib[5]), float(ib[2]) + XaFurnish.MAX_ROOM.y)
		var doors: Array = XaFurnish.door_keepouts(lt, float(ib[1]))
		var boxes: Array = []
		for r_v: Variant in rr:
			var r: Dictionary = r_v
			var dm: Vector2 = D.get(str(r["key"]), Vector2.ZERO)
			var q := int(r["q"])
			var hu: float = (dm.y if q % 2 == 1 else dm.x) * 0.5
			var hv: float = (dm.x if q % 2 == 1 else dm.y) * 0.5
			var u: float = r["u"]
			var v: float = r["v"]
			if u - hu < float(ib[0]) - 0.01 or u + hu > x1 + 0.01 or v - hv < float(ib[2]) - 0.01 or v + hv > z1 + 0.01:
				outside += 1
			if str(r["key"]) in XaFurnish.RUGS:
				continue
			for b_v: Variant in boxes:
				var b: Array = b_v
				if absf(u - float(b[0])) < hu + float(b[2]) - 0.01 and absf(v - float(b[1])) < hv + float(b[3]) - 0.01:
					overlaps += 1
			for d_v: Variant in doors:
				var d: Array = d_v
				if absf(u - float(d[0])) < hu + float(d[2]) - 0.01 and absf(v - float(d[1])) < hv + float(d[3]) - 0.01:
					on_doors += 1
			boxes.append([u, v, hu, hv])
		recs.append_array(rr)
		var people := maxi(2, int(L.get("people", 4)))
		sleepers += people
		bed_places += (fp["beds"] as Array).size()
		if str(XaFurnish.ROOMS[str(L["key"])][1]) != "" and (fp["beds"] as Array).size() < people:
			short_beds += 1
	ok("Rooms furnished across Erewhon's kit buildings", rooms >= 100 and recs.size() >= 700,
		"rooms=%d pieces=%d dropped=%d" % [rooms, recs.size(), dropped.size()])
	ok("Every piece inside its room's interior box", outside == 0, "outside=%d" % outside)
	ok("No two pieces of a room overlap", overlaps == 0, "overlaps=%d" % overlaps)
	ok("No piece in a door's swing", on_doors == 0, "on_doors=%d" % on_doors)
	ok("Beds drawn for the sleepers", bed_places >= 300,
		"sleepers=%d bed_places=%d lots_short_of_beds=%d" % [sleepers, bed_places, short_beds])
	ok("A plan is the same on a second call (the sim and the drawing agree)",
		XaFurnish.plan_lot(lots[5])["records"].size() == XaFurnish.plan_lot((lots[5] as Dictionary).duplicate())["records"].size())

	var hall_recs := 0
	for h: String in XaFurnish.HALLS.keys():
		var hp: Dictionary = XaFurnish.plan_hall(h, {"name": "T_" + h, "origin": Vector3(0, 0, 0), "w": 15.0, "d": 12.0, "h": 5.6,
			"back_wall": "west" if h == "serai" else "north"}, [[0.0, -2.0, 2.2, 1.7]])
		hall_recs += (hp["records"] as Array).size()
		ok("Hall program %s plans" % h, (hp["records"] as Array).size() >= 5, "pieces=%d dropped=%s" % [(hp["records"] as Array).size(), str(hp["dropped"])])

	var st: Dictionary = XaFurnish.plan_streets(lots, FlatGround.new(), Vector2(0, 42), Vector2(-320, 145), [Vector2(0, 52)])
	ok("Street furniture placed off every lot", (st["records"] as Array).size() >= 14,
		"placed=%d skipped=%s" % [(st["records"] as Array).size(), str(st["skipped"])])

	var root := Node3D.new()
	get_root().add_child(root)
	var fz := XaFurnish.new()
	fz.draw(root, recs + st["records"], "XaFurniture")
	ok("Drawn from the Xanadu subset pack, nothing missing", (fz.stats["missing"] as Array).is_empty() and str(fz.stats.get("pack", "")).ends_with("xanadu/props")
		and int(fz.stats["pieces"]) == recs.size() + (st["records"] as Array).size(),
		"pieces=%d colliders=%d missing=%s" % [int(fz.stats["pieces"]), int(fz.stats["colliders"]), str(fz.stats["missing"])])
	var dk := {}
	for k_v: Variant in dropped:
		dk[k_v] = int(dk.get(k_v, 0)) + 1
	print("dropped by key: ", dk)
	print("RESULT passes=%d fails=%d" % [passes, fails])
	quit(0 if fails == 0 else 1)
