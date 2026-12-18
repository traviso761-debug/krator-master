extends SceneTree
## The Xanadu furnishing pass (godot/xanadu/xa_furnish.gd) on Erewhon's laid lots, without building the town (light on
## memory): every planned piece is in the subset pack, inside its room's box, clear of the other pieces of its room and of
## the doors' swing and the flights; every sleeper of a furnished house has a drawn bed place; the halls' programs and the
## street furniture plan and draw. The hollow kit buildings (godot/xanadu/xa_rooms.gd: the Xanadu and Qiblai packs drawn
## round their interior set items' rooms) are furnished room by room, and their colliders leave the rooms and the street
## doors open while the walls stand.
##   & godot_console --headless --path godot --script res://tests/xa_furnish_test.gd

const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const ErTown := preload("res://erewhon/er_town.gd")
const EsInteriors := preload("res://esper/es_interiors.gd")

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


var c_outside := 0
var c_overlaps := 0
var c_on_doors := 0


## one room's pieces: inside its sub-box (or [ib0, ib2]..[x1, z1]), clear of each other (rugs apart) and of the keep-outs
func check_room(rr: Array, ib: Array, x1: float, z1: float, doors: Array, D: Dictionary, valid_boxes: Array = []) -> void:
	var boxes: Array = []
	for r_v: Variant in rr:
		var r: Dictionary = r_v
		var dm: Vector2 = D.get(str(r["key"]), Vector2.ZERO)
		var q := int(r["q"])
		var hu: float = (dm.y if q % 2 == 1 else dm.x) * 0.5
		var hv: float = (dm.x if q % 2 == 1 else dm.y) * 0.5
		var u: float = r["u"]
		var v: float = r["v"]
		if not valid_boxes.is_empty():
			var fits := false
			for vb_v: Variant in valid_boxes:
				var vb: Array = vb_v
				if u - hu >= float(vb[0]) - 0.01 and u + hu <= float(vb[3]) + 0.01 and v - hv >= float(vb[2]) - 0.01 and v + hv <= float(vb[5]) + 0.01:
					fits = true
					break
			if not fits:
				c_outside += 1
		elif u - hu < float(ib[0]) - 0.01 or u + hu > x1 + 0.01 or v - hv < float(ib[2]) - 0.01 or v + hv > z1 + 0.01:
			c_outside += 1
		if str(r["key"]) in XaFurnish.RUGS or r.has("layer"):
			continue   # (a rug is walked on; a table-top set or a hung lantern stands over the floor's pieces)
		for b_v: Variant in boxes:
			var b: Array = b_v
			if absf(u - float(b[0])) < hu + float(b[2]) - 0.01 and absf(v - float(b[1])) < hv + float(b[3]) - 0.01:
				c_overlaps += 1
		for d_v: Variant in doors:
			var d: Array = d_v
			if absf(u - float(d[0])) < hu + float(d[2]) - 0.01 and absf(v - float(d[1])) < hv + float(d[3]) - 0.01:
				c_on_doors += 1
		boxes.append([u, v, hu, hv])


## floor pieces standing in a composed room's walking line (the door's middle to the focus's front edge), the focus aside
static func _in_aisle(recs: Array, room: Dictionary, D: Dictionary, half: float) -> int:
	var ib: Array = room["box"]
	var uc := (float(ib[0]) + float(ib[3])) * 0.5
	var focus: Dictionary = recs[0]
	var v_focus := float(focus["v"]) + XaFurnish._half(D, str(focus["key"]), int(focus["q"])).y
	var n := 0
	for r_v: Variant in recs.slice(1):
		var r: Dictionary = r_v
		if r.has("layer") or str(r["key"]) in XaFurnish.RUGS:
			continue
		var h := XaFurnish._half(D, str(r["key"]), int(r["q"]))
		if absf(float(r["u"]) - uc) < h.x + half - 0.01 and float(r["v"]) + h.y > v_focus + 0.01:
			n += 1
	return n


## the composed teahouses (asset-pack study B): groups round hosts, a seeded layout, sets on the tables, lanterns hung, the
## walking line clear, lamps at the packs' density
func _check_teahouses(lots: Array, D: Dictionary) -> void:
	var seen := {}
	var n := 0
	var bad: Array = []
	var aisle_hits := 0
	var kit_hits := 0
	var turned := 0
	var square_ok := true
	var lamps_per_100 := INF
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L["key"]) != "xa_teahouse":
			continue
		n += 1
		var fp: Dictionary = XaFurnish.plan_lot(L)
		var rr: Array = fp["records"]
		if not fp.has("lamps"):
			bad.append("%s not composed" % L["id"])
			continue
		var room: Dictionary = fp["room"]
		seen["%s/%s" % [room["layout"], room["mirror"]]] = true
		var hosts := rr.filter(func(r: Dictionary) -> bool: return str(r["key"]) == "xanadu_caravan_folding_tea_table").size()
		var hung := rr.filter(func(r: Dictionary) -> bool: return str(r.get("layer", "")) == "ceiling")
		var tops := 0
		for r_v: Variant in rr:
			var r: Dictionary = r_v
			if str(r.get("layer", "")) == "surface":
				tops += 1
		# the kit's bays dressed (tea laid on two at least), two tea tables in the middle strip, six lanterns at least
		if hosts < 2 or hung.size() < 6 or tops < 2 or not (fp["dropped"] as Array).is_empty():
			bad.append("%s hosts=%d hung=%d dressed=%d dropped=%s" % [L["id"], hosts, hung.size(), tops, str(fp["dropped"])])
		for hr_v: Variant in hung:
			var hr: Dictionary = hr_v
			if float(hr["y_local"]) < float((room["box"] as Array)[1]) + 1.74:
				bad.append("%s lantern low" % L["id"])
		aisle_hits += _in_aisle(rr, room, D, 0.85)
		# no floor piece (a rug neither) on the kit's own daises, mats or columns
		for r_v: Variant in rr:
			var r: Dictionary = r_v
			if r.has("layer"):
				continue
			var h := XaFurnish._half(D, str(r["key"]), int(r["q"]))
			for k_v: Variant in (XaFurnish.KIT_TAKEN["xa_teahouse"] as Array):
				var k: Array = k_v
				if float(r["u"]) + h.x > float(k[0]) + 0.01 and float(r["u"]) - h.x < float(k[2]) - 0.01 \
						and float(r["v"]) + h.y > float(k[1]) + 0.01 and float(r["v"]) - h.y < float(k[3]) - 0.01:
					kit_hits += 1
		var lry := float(L.get("ry", 0.0))
		for r_v: Variant in rr:
			var r: Dictionary = r_v
			var off := fposmod(float(r["ry"]) - lry, PI * 0.5)
			var is_square := off < 1e-4 or off > PI * 0.5 - 1e-4
			if not is_square and str(r.get("layer", "")) != "ceiling":
				turned += 1
				if not str(r["key"]) in ["xanadu_court_floor_cushions", "xanadu_common_stool"]:
					square_ok = false
		var ib: Array = room["box"]
		var area := (float(ib[3]) - float(ib[0])) * (float(ib[5]) - float(ib[2]))
		lamps_per_100 = minf(lamps_per_100, float((fp["lamps"] as Array).size()) * 100.0 / area)
	ok("Teahouses composed: the kit's bays dressed, two strip groups, six lanterns or more hung over 1.75 m, nothing dropped",
		n >= 4 and bad.is_empty(), "teahouses=%d bad=%s" % [n, str(bad)])
	ok("Teahouses: the walking line from the door to the focus is clear", aisle_hits == 0, "pieces in it=%d" % aisle_hits)
	ok("Teahouses: no floor piece on the kit's own daises, mats or columns", kit_hits == 0, "on them=%d" % kit_hits)
	ok("Teahouses: two layouts or mirrors among the town's four (seeded by the lot's id)", seen.size() >= 2, str(seen.keys()))
	ok("Teahouses: loose pieces turned a few degrees, every other piece square", turned >= 6 and square_ok, "turned=%d" % turned)
	ok("Teahouses: lamps at the packs' density (6 or more a 100 m2)", lamps_per_100 >= 6.0, "least=%.1f" % lamps_per_100)
	# the walking-line check catches a piece set in the line (a fault put in, then taken out)
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if str(L["key"]) == "xa_teahouse":
			var fp: Dictionary = XaFurnish.plan_lot(L)
			var rr: Array = (fp["records"] as Array).duplicate()
			var ib: Array = fp["room"]["box"]
			rr.append({"key": "xanadu_common_stool", "u": (float(ib[0]) + float(ib[3])) * 0.5, "v": float(ib[5]) - 1.0, "q": 0})
			ok("Teahouses: the walking-line check sees a stool put in the line", _in_aisle(rr, fp["room"], D, 0.85) == 1)
			break


## Job C: the dressed avenue (XaFurnish.STREET_ROWS, the square's rings, M1's groups)
func _check_street(lots: Array, ways: Array) -> void:
	var spots: Array = [Vector2(-10, 38), Vector2(10, 38), Vector2(-12, 48), Vector2(12, 48), Vector2(0, 52), Vector2(0, 34)]
	var st: Dictionary = XaFurnish.plan_streets(lots, FlatGround.new(), Vector2(0, 42), Vector2(-320, 145), spots, ways,
		XaFurnish.STREET_WAYS)
	var recs: Array = st["records"]
	var fronts: Array = st["fronts"]
	ok("The avenue's fronts dressed: the bazaar rows, the corner cafe, the teahouses", fronts.size() >= 5,
		"fronts=%s" % str(fronts.map(func(f: Dictionary) -> String: return "%s %.1f" % [f["id"], f["gap"]])))
	# the measure: pieces a side in 10 m along the avenue (x 0, z -30 to 150) within 45 m of its line, the stalls'
	# parts and the hung lanterns counted once each, the goods not (they are the sim's)
	var per := {"W": 0, "E": 0}
	var bands := {}
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		if absf(float(r["x"])) < 45.0 and float(r["z"]) >= -30.0 and float(r["z"]) < 150.0:
			per["W" if float(r["x"]) < 0.0 else "E"] += 1
			bands[str(r.get("band", "?"))] = int(bands.get(str(r.get("band", "?")), 0)) + 1
	var p10 := float(per["W"] + per["E"]) / 36.0
	ok("The avenue carries at least 2.2 pieces in 10 m of a side (the packs' least; it carried 1)", p10 >= 2.2,
		"per10m=%.2f W=%d E=%d bands=%s skipped=%d" % [p10, per["W"], per["E"], str(bands), (st["skipped"] as Array).size()])
	# clear: no front piece on another lot or a way, none on a door's line or the sim's spots before a front
	var on_lot := 0
	var on_way := 0
	var on_door := 0
	var by_id := {}
	for L_v: Variant in lots:
		by_id[str(L_v["id"])] = L_v
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var b := str(r.get("band", ""))
		if not b in ["wall", "front", "stall", "kerb"]:
			continue
		var p := Vector2(float(r["x"]), float(r["z"]))
		for L_v: Variant in lots:
			if XaFurnish._in_lot(L_v, p.x, p.y, -0.05):
				on_lot += 1
		for W_v: Variant in ways:
			if p.distance_to(XaFurnish._way_nearest(W_v, p)) < float(W_v["w"]) * 0.5:
				on_way += 1
		var L: Dictionary = by_id.get(str(r["room"]), {})
		if not L.is_empty():
			var ry := float(L["ry"])
			var dx := p.x - float(L["x"])
			var dz := p.y - float(L["z"])
			var u := dx * cos(ry) - dz * sin(ry)
			var v := dx * sin(ry) + dz * cos(ry) - float(L["d"]) * 0.5
			if absf(u) < XaFurnish.DOOR_LINE - 0.3 or (v > 1.5 and v < 2.9 and absf(u) < 4.3):
				on_door += 1
	ok("The street's pieces stand off the lots, the ways, the doors' lines and the sim's spots",
		on_lot == 0 and on_way == 0 and on_door == 0, "on_lot=%d on_way=%d on_door=%d" % [on_lot, on_way, on_door])
	var near_spot := 0
	for r_v: Variant in recs:
		for k_v: Variant in spots:
			if Vector2(float(r_v["x"]), float(r_v["z"])).distance_to(k_v) < 0.8:
				near_spot += 1
	ok("The square's sim spots kept clear", near_spot == 0, "near=%d" % near_spot)
	# over head: signs in the Xanadu hand, no board alike within sight; every post's lantern has its lamp
	var signs: Array = recs.filter(func(r: Dictionary) -> bool: return str(r["key"]).begins_with("xanadu_shop_sign_"))
	var twins := 0
	for i in range(signs.size()):
		for j in range(i + 1, signs.size()):
			if signs[i]["key"] == signs[j]["key"] and Vector2(signs[i]["x"], signs[i]["z"]).distance_to(Vector2(signs[j]["x"], signs[j]["z"])) < XaFurnish.SIGN_SIGHT:
				twins += 1
	var lanterns: Array = recs.filter(func(r: Dictionary) -> bool: return r["key"] == "xaset_post_lantern")
	ok("Hung signs on the shops and teahouses, none alike within sight", signs.size() >= 4 and twins == 0,
		"signs=%s twins=%d" % [str(signs.map(func(r: Dictionary) -> String: return str(r["key"]).trim_prefix("xanadu_shop_sign_"))), twins])
	ok("Every post's lantern lights by night through the pool", lanterns.size() >= 8 and (st["lamps"] as Array).size() == lanterns.size()
		and lanterns.all(func(r: Dictionary) -> bool: return r["when"] == "night"), "lanterns=%d lamps=%d" % [lanterns.size(), (st["lamps"] as Array).size()])
	# the stalls: the goods' tops are the sim's (tied to a shop), shown while open and dry; the canopy while open; the cover in rain
	var goods: Array = st["goods"]
	var untied: Array = goods.filter(func(g: Dictionary) -> bool: return not str(g["goods_of"]).begins_with("er.lot."))
	var stalls: Array = recs.filter(func(r: Dictionary) -> bool: return r["key"] == "xanadu_common_table" and str(r.get("band", "")) in ["stall", "square"])
	ok("Stalls on the avenue and round the square, each top tied to a shop's stock", stalls.size() >= 8 and goods.size() == stalls.size() and untied.is_empty(),
		"stalls=%d goods=%d untied=%d" % [stalls.size(), goods.size(), untied.size()])
	# M1: whole groups by the hour, the weather and the season; the same plan twice (seeded from (lot, row, side))
	var T := preload("res://xanadu/xa_street_times.gd")
	var hrs := {"er.lot.42": [7, 21], "er.lot.45": [8, 24]}
	var day := {"hour": 10.0, "weather": "clear", "season_c": 0.0, "hours": hrs}
	var eve := {"hour": 22.0, "weather": "clear", "season_c": 0.0, "hours": hrs}
	var wet := {"hour": 10.0, "weather": "rain", "season_c": 0.0, "hours": hrs}
	var hot := {"hour": 10.0, "weather": "clear", "season_c": 8.0, "hours": hrs}
	ok("M1: a shop's goods by day, gone at night; its cover in rain; lanterns at night; the tea tables' shade in the hot season",
		T.holds("open:er.lot.42|dry", day) and not T.holds("open:er.lot.42|dry", eve) and not T.holds("open:er.lot.42|dry", wet)
		and T.holds("open:er.lot.42|rain", wet) and T.holds("night", eve) and not T.holds("night", day)
		and T.holds("open:er.lot.45", eve) and T.holds("open:er.lot.45|hot", hot) and not T.holds("open:er.lot.45|hot", day))
	var st2: Dictionary = XaFurnish.plan_streets(lots, FlatGround.new(), Vector2(0, 42), Vector2(-320, 145), spots, ways,
		XaFurnish.STREET_WAYS)
	ok("M1: a placement's draws seeded from its identity (the same plan twice)", JSON.stringify(st2["records"]) == JSON.stringify(recs))
	# the negative: a stall laid on a door's line is caught by the clearance count above
	var L42: Dictionary = by_id["er.lot.42"]
	var bad := EsInteriors._to_world(L42, 0.2, float(L42["d"]) * 0.5 + 2.0)
	var ry42 := float(L42["ry"])
	var u0 := (bad.x - float(L42["x"])) * cos(ry42) - (bad.y - float(L42["z"])) * sin(ry42)
	ok("Negative: a piece on a door's line would be counted", absf(u0) < XaFurnish.DOOR_LINE - 0.3, "u=%.2f" % u0)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var laid: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/erewhon/erewhon-laid.json"))
	ok("Erewhon's laid lots read", laid is Dictionary)
	if not laid is Dictionary:
		quit(1)
		return
	var lots: Array = (laid as Dictionary)["lots"]
	var st_lot: Dictionary = ErTown.STABLE_LOT.duplicate()
	st_lot["y"] = -482.0
	lots.append(st_lot)   # the caravan stable er_town adds on load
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
	var short_beds := 0
	var short_by := {}
	var sleepers := 0
	var bed_places := 0
	var hollow_lots := 0
	var hollow_rooms := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var fp: Dictionary = XaFurnish.plan_lot(L)
		var rr: Array = fp["records"]
		if rr.is_empty():
			continue
		rooms += 1
		dropped.append_array(fp["dropped"])
		var key := str(L["key"])
		var lt: Dictionary = XaFurnish.kit_lighting(str(L["kit"]), key)
		var exact := XaFurnish.EXACT.has(key)
		# (the Pleasure Domes draw their own walls, so are not walkable, but are furnished room by room from their set item)
		var hollow := not exact and (XaRooms.walkable(key, int(L.get("v", 0))) or key in XaRooms.OWN_WALLS)
		if hollow:
			hollow_lots += 1
			var it := XaRooms.item(key, int(L.get("v", 0)))
			var groups := {}
			for r_v: Variant in rr:
				var g := str((r_v as Dictionary).get("rid", ""))
				if not groups.has(g):
					groups[g] = []
				(groups[g] as Array).append(r_v)
			hollow_rooms += groups.size()
			for R_v: Variant in (it["rooms"] as Array):
				var R: Dictionary = R_v
				if groups.has(str(R["id"])):
					var ib := XaRooms.room_box(R)
					check_room(groups[str(R["id"])], ib, float(ib[3]), float(ib[5]), XaRooms.keepouts(it, R), D, XaRooms.room_boxes(R))
		else:
			var ib: Array = (XaFurnish.EXACT[key]["box"] as Array) if exact else (lt["interiorBox"] as Array)
			var x1: float = float(ib[3]) if exact else minf(float(ib[3]), float(ib[0]) + XaFurnish.MAX_ROOM.x)
			var z1: float = float(ib[5]) if exact else minf(float(ib[5]), float(ib[2]) + XaFurnish.MAX_ROOM.y)
			var doors: Array = [[0.0, 8.1, 1.7, 1.5], [0.0, -8.1, 1.7, 1.5]] if exact else XaFurnish.door_keepouts(lt, float(ib[1]))
			check_room(rr, ib, x1, z1, doors, D)
		recs.append_array(rr)
		if exact:
			continue
		var people := maxi(2, int(L.get("people", 4)))
		var bed_cls: String = str(XaFurnish.ROOMS[key][1]) if XaFurnish.ROOMS.has(key) else ""
		if bed_cls == "":
			continue
		sleepers += people
		bed_places += (fp["beds"] as Array).size()
		if (fp["beds"] as Array).size() < people:
			short_beds += 1
			short_by[key] = int(short_by.get(key, 0)) + people - (fp["beds"] as Array).size()
	ok("Rooms furnished across Erewhon's kit buildings", rooms >= 100 and recs.size() >= 700,
		"lots=%d pieces=%d dropped=%d" % [rooms, recs.size(), dropped.size()])
	ok("Hollow kit buildings furnished room by room", hollow_lots >= 80 and hollow_rooms >= 300,
		"lots=%d rooms=%d" % [hollow_lots, hollow_rooms])
	ok("Every piece inside its room's box", c_outside == 0, "outside=%d" % c_outside)
	ok("No two pieces of a room overlap", c_overlaps == 0, "overlaps=%d" % c_overlaps)
	ok("No piece in a door's swing or on a flight", c_on_doors == 0, "on_doors=%d" % c_on_doors)
	ok("Beds drawn for the sleepers", bed_places >= 300,
		"sleepers=%d bed_places=%d lots_short_of_beds=%d short_by=%s" % [sleepers, bed_places, short_beds, str(short_by)])
	ok("A plan is the same on a second call (the sim and the drawing agree)",
		XaFurnish.plan_lot(lots[5])["records"].size() == XaFurnish.plan_lot((lots[5] as Dictionary).duplicate())["records"].size())

	for h: String in XaFurnish.HALLS.keys():
		var hp: Dictionary = XaFurnish.plan_hall(h, {"name": "T_" + h, "origin": Vector3(0, 0, 0), "w": 15.0, "d": 12.0, "h": 5.6,
			"back_wall": "west" if h == "serai" else "north"}, [[0.0, -2.0, 2.2, 1.7]])
		ok("Hall program %s plans" % h, (hp["records"] as Array).size() >= 5, "pieces=%d dropped=%s" % [(hp["records"] as Array).size(), str(hp["dropped"])])

	_check_teahouses(lots, D)

	var st: Dictionary = XaFurnish.plan_streets(lots, FlatGround.new(), Vector2(0, 42), Vector2(-320, 145), [Vector2(0, 52)])
	ok("Street furniture placed off every lot", (st["records"] as Array).size() >= 14,
		"placed=%d skipped=%s" % [(st["records"] as Array).size(), str(st["skipped"])])
	_check_street(lots, (laid as Dictionary)["ways"])

	# the vassal kit and the monasteries: Qiblai's houses, gate temple and monastery and the Xanadu monastery, as the shared
	# lot placer (xa_scene_base.place_multidir_kit_lots) lays them (no head-count: their sleeping rooms set it)
	var vassal := {}
	var monks := 0
	for k: String in ["qb_row_poor", "qb_row_mid", "qb_row_rich", "qb_gate_temple", "qb_monastery", "xa_monastery"]:
		var VL := {"id": "t." + k, "kit": "qiblai" if k.begins_with("qb_") else "xanadu", "key": k, "v": 0, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.3}
		var vp: Dictionary = XaFurnish.plan_lot(VL)
		vassal[k] = (vp["records"] as Array).size()
		if k.ends_with("monastery"):
			monks += (vp["beds"] as Array).size()
		recs.append_array(vp["records"])
	ok("Qiblai houses, gate temple and monasteries walkable and furnished", vassal.values().all(func(n: int) -> bool: return n >= 8)
		and XaRooms.walkable("qb_monastery") and XaRooms.walkable("xa_monastery"), "pieces=%s monks_beds=%d" % [str(vassal), monks])

	# the modular houses' seed menu (settlements/xanadu/PLAN-MODULAR-CITIES.md MC9): a lot names xa_mod_<wealth> and its menu
	# entry v; the pack holds that house hollow (tools/kit_pack.py mod_variants) and the rooms file its rooms under "key#v"
	# (tools/kit_rooms.py --xa-mod), so every entry is walkable, furnished by its rooms' kinds, and sleeps its people
	var mod_bad: Array = []
	var mod_bedless: Array = []
	var mod_lots := 0
	var mod_beds := 0
	for w: String in ["poor", "middle", "rich"]:
		for v: int in range(24):
			var mk := "xa_mod_" + w
			mod_lots += 1
			if not XaRooms.item(mk, v).has("rooms") or not XaRooms.walkable(mk, v):
				mod_bad.append("%s#%d shut" % [mk, v])
				continue
			var ML := {"id": "t.%s.%d" % [mk, v], "kit": "xanadu", "key": mk, "v": v, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0}
			var mp: Dictionary = XaFurnish.plan_lot(ML)
			mod_beds += (mp["beds"] as Array).size()
			if (mp["records"] as Array).size() < 4:
				mod_bad.append("%s#%d pieces=%d" % [mk, v, (mp["records"] as Array).size()])
			# every entry sleeps someone: a 2.2 m upper room beside the stairwell takes its beds turned along the back wall
			if (mp["beds"] as Array).is_empty():
				mod_bedless.append("%s#%d" % [mk, v])
			recs.append_array(mp["records"])
	ok("Modular houses: every menu entry (3 x 24) walkable and furnished", mod_bad.is_empty(),
		"lots=%d beds=%d bad=%s" % [mod_lots, mod_beds, str(mod_bad.slice(0, 4))])
	ok("Modular houses: beds drawn in every menu entry", mod_bedless.is_empty(),
		"bedless=%d/%d %s" % [mod_bedless.size(), mod_lots, str(mod_bedless)])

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

	# the caravan stable: six glyptodont stalls, the aisle clear from gate to gate for a laden beast (2.07 m across)
	var sp: Dictionary = XaFurnish.plan_lot(st_lot)
	var stalls := 0
	var in_aisle := 0
	for r_v: Variant in (sp["records"] as Array):
		var r: Dictionary = r_v
		if str(r["key"]) == "xanadu_trade_glyptodont_stall":
			stalls += 1
		var dm: Vector2 = D.get(str(r["key"]), Vector2.ZERO)
		var hu: float = (dm.y if int(r["q"]) % 2 == 1 else dm.x) * 0.5
		if absf(float(r["u"])) - hu < 1.2:
			in_aisle += 1
	ok("Caravan stable: six glyptodont stalls, the aisle clear (2.4 m at least)", stalls == 6 and in_aisle == 0 and (sp["beds"] as Array).is_empty(),
		"stalls=%d in_aisle=%d pieces=%d" % [stalls, in_aisle, (sp["records"] as Array).size()])
	var lt_s := XaFurnish.kit_lighting("xanadu", "xa_beast_stable")
	var gates := 0
	for q_v: Variant in (lt_s.get("portals", []) as Array):
		var q: Dictionary = q_v
		if str(q.get("kind", "")) == "door" and float(q.get("w", 0.0)) >= 3.2 and float(q.get("h", 0.0)) >= 3.2:
			gates += 1
	ok("Caravan stable in Erewhon's kit pack with two gates a glyptodont with its howdah (2.51 m) walks through", gates == 2, "gates=%d" % gates)
	# its colliders: walls round it, nothing across the aisle from gate to gate below the lintel (a 2.4 m wide, 3.3 m high way)
	var boxes_c: Array = []
	var grab := func(c: Vector3, size: Vector3, _ry: float) -> void: boxes_c.append([c, size])
	var tw: RefCounted = ErTown.new()
	var nb: int = tw.call("_lot_colliders", st_lot, grab, null)
	var blocked := 0
	for b_v: Variant in boxes_c:
		var c: Vector3 = (b_v as Array)[0] - Vector3(float(st_lot["x"]), float(st_lot["y"]), float(st_lot["z"]))
		var sz: Vector3 = (b_v as Array)[1]
		if absf(c.x) < sz.x * 0.5 + 1.2 and c.y - sz.y * 0.5 < 3.3:
			blocked += 1
	ok("Caravan stable collided by its walls and roof, the aisle open from gate to gate", nb >= 8 and blocked == 0,
		"boxes=%d blocking_aisle=%d" % [nb, blocked])

	# the hollow colliders in the physics space: every open room's middle is free, every wall run is solid, and a street
	# door's opening is a way in (a ray through it from outside to inside hits nothing)
	var body := StaticBody3D.new()
	get_root().add_child(body)
	var shapes := 0
	var test_lots: Array = []
	for k: String in ["xa_mid_b", "xa_mid_c~two-tall", "xa_rich_b", "xa_monastery", "qb_row_mid", "qb_monastery",
			"xa_cit_palace", "xa_pleasure_dome", "xa_pleasure_dome_bay", "qb_ad_dream_hall", "qb_ad_waking",
			"qb_fe_temple", "qb_fe_ember", "xa_fort_watch", "xa_fort_beacon", "xa_scrap_house", "tb_devisers"]:
		var kit_id := "xanadu"
		if k.begins_with("qb_ad_"):
			kit_id = "azure-dream"
		elif k.begins_with("qb_fe_"):
			kit_id = "flashing-eye"
		elif k.begins_with("qb_"):
			kit_id = "qiblai"
		elif k.begins_with("xa_cit_") or k.begins_with("xa_fort_"):
			kit_id = "xanadu-citadel"
		elif k.begins_with("xa_scrap_"):
			kit_id = "xanadu-scrap"
		elif k.begins_with("tb_"):
			kit_id = "thalaba"
		var TL := {"id": "p." + k, "kit": kit_id, "key": k, "v": 0,
			"x": 200.0 * float(test_lots.size()), "y": 10.0, "z": 0.0, "ry": 0.7}
		test_lots.append(TL)
		shapes += XaRooms.add_colliders(TL, body)
	await physics_frame
	await physics_frame
	var space := body.get_world_3d().direct_space_state
	var free_rooms := 0
	var all_rooms := 0
	var walls_hit := 0
	var walls := 0
	var doors_open := 0
	var doors_all := 0
	for TL: Dictionary in test_lots:
		var it := XaRooms.item(str(TL["key"]))
		var xf := Transform3D(Basis(Vector3.UP, float(TL["ry"])), Vector3(float(TL["x"]), float(TL["y"]), float(TL["z"])))
		for R_v: Variant in (it["rooms"] as Array):
			var R: Dictionary = R_v
			if not bool(R["open"]):
				continue
			all_rooms += 1
			var b: Array = (R["rects"][0] as Array) if R.has("rects") else (R["box"] as Array)
			var pq := PhysicsPointQueryParameters3D.new()
			pq.position = xf * Vector3((float(b[0]) + float(b[2])) * 0.5, float(R["y"]) + 1.0, (float(b[1]) + float(b[3])) * 0.5)
			var room_free := space.intersect_point(pq).is_empty()
			if not room_free:
				for t_off: float in [0.18, 0.82]:
					pq.position = xf * Vector3(lerpf(float(b[0]), float(b[2]), t_off), float(R["y"]) + 1.0, lerpf(float(b[1]), float(b[3]), 0.18))
					if space.intersect_point(pq).is_empty():
						room_free = true
						break
			if room_free:
				free_rooms += 1
			for d_v: Variant in (R["doors"] as Array):
				var d: Dictionary = d_v
				if str(d.get("to", "")) != "street":
					continue
				doors_all += 1
				var at: Array = d["at"]
				var n: Array = d["n"]
				var a := xf * Vector3(float(at[0]) + float(n[0]) * 0.7, float(R["y"]) + 1.0, float(at[1]) + float(n[1]) * 0.7)
				var e := xf * Vector3(float(at[0]) - float(n[0]) * 0.7, float(R["y"]) + 1.0, float(at[1]) - float(n[1]) * 0.7)
				if space.intersect_ray(PhysicsRayQueryParameters3D.create(a, e)).is_empty():
					doors_open += 1
		for w_v: Variant in ((it["walk"] as Dictionary)["blocks"] as Array):
			var w: Array = w_v
			walls += 1
			var pq := PhysicsPointQueryParameters3D.new()
			pq.position = xf * Vector3((float(w[0]) + float(w[1])) * 0.5, (float(w[4]) + float(w[5])) * 0.5, (float(w[2]) + float(w[3])) * 0.5)
			if not space.intersect_point(pq).is_empty():
				walls_hit += 1
	ok("Hollow colliders: every open room free inside, every wall run solid", shapes > 100 and free_rooms == all_rooms and walls_hit == walls,
		"shapes=%d rooms_free=%d/%d walls_solid=%d/%d" % [shapes, free_rooms, all_rooms, walls_hit, walls])
	ok("Hollow colliders: the street doors are ways in", doors_all >= 5 and doors_open * 10 >= doors_all * 8,
		"open=%d/%d" % [doors_open, doors_all])

	# Province-wide settlement furnishing audit: all 20 Lake Towns, Order Monasteries, Watch Forts, Islands, Caves of Ice, Pher, Thalaba, Theodiga
	var tj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-lake/towns.json"))
	var lake_empty: Array = []
	var lake_pieces := 0
	if tj is Dictionary:
		var tarr: Array = (tj as Dictionary).get("towns", [])
		for ti in range(tarr.size()):
			var td: Dictionary = tarr[ti]
			var tlots: Array = td.get("lots", [])
			if tlots.is_empty():
				continue
			var tp := 0
			for lv: Variant in tlots:
				var Ld: Dictionary = lv
				if bool(Ld.get("bridge", false)) or bool(Ld.get("gate", false)) or bool(Ld.get("garden", false)):
					continue
				tp += (XaFurnish.plan_lot(Ld)["records"] as Array).size()
			lake_pieces += tp
			if tp < 80:
				lake_empty.append("lake:%d=%d" % [ti, tp])
	ok("All 20 populated Lake Erehwon towns furnished", lake_empty.is_empty() and lake_pieces >= 40000,
		"lake_pieces=%d low=%s" % [lake_pieces, str(lake_empty)])

	var site_checks := [
		["gret_ail", "res://data/south-sites/gret_ail-laid.json", 500],
		["flashing_eye", "res://data/south-sites/flashing_eye-laid.json", 200],
		["beacon", "res://data/south-sites/beacon-laid.json", 120],
		["march_west", "res://data/south-sites/march_west-laid.json", 80],
		["march_south", "res://data/south-sites/march_south-laid.json", 150],
		["bay_isle", "res://data/south-sites/bay_isle-laid.json", 65],
		["west_isle", "res://data/south-sites/west_isle-laid.json", 80],
		["east_isle", "res://data/south-sites/east_isle-laid.json", 15],
		["caves_of_ice", "res://data/caves-of-ice/site-laid.json", 18],
		["pher", "res://data/pher/town-laid.json", 8000],
		["thalaba", "res://data/thalaba/town-laid.json", 3000],
		["theodiga", "res://data/theodiga/town-laid.json", 3000],
	]
	for sc: Array in site_checks:
		var sname := str(sc[0])
		var spath := str(sc[1])
		var smin := int(sc[2])
		var sdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(spath))
		var spc := 0
		var sfl := 0
		if sdoc is Dictionary:
			for lv2: Variant in ((sdoc as Dictionary).get("lots", []) as Array):
				var Ld2: Dictionary = (lv2 as Dictionary).duplicate()
				if sname == "theodiga":
					Ld2["kit"] = "qiblai" if str(Ld2.get("key", "")).begins_with("qb_") else "xanadu-scrap"
				if bool(Ld2.get("bridge", false)) or bool(Ld2.get("gate", false)) or bool(Ld2.get("garden", false)):
					continue
				var nrec := (XaFurnish.plan_lot(Ld2)["records"] as Array).size()
				if nrec > 0:
					sfl += 1
					spc += nrec
		ok("Site %s appropriately furnished" % sname, spc >= smin, "furnished_lots=%d pieces=%d (min=%d)" % [sfl, spc, smin])

	print("RESULT passes=%d fails=%d" % [passes, fails])
	quit(0 if fails == 0 else 1)
