extends SceneTree
## LONGSONG IN THE OPEN WORLD (xanadu/xa_longsong_mount.gd): the monastery and its people on the sphere's drawn ground, mounted
## as in play, over real frames. Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_longsong_test.gd
##   - the seat keeps clear of the Lotus Mirror; the region's ground lies under its courts and rooms (negative: the ground before
##     it was laid does not), meets them at the box's edge, and is as it was past the apron
##   - it stands by itself when the eye comes near, the building made on a worker
##   - it is where its frame says it is: its Great Gate, its Vault, a room named from the world's own point (negative: the
##     point unturned names none)
##   - a day passes: they sleep, eat and work, on its floors; the goods and money books close (negative: a kilo lost shows)
##   - a caravan on the avenue walks its ground (negative: the avenue's own line is metres over it)
##   - out of range it sleeps with its people; back in range they are the same people, moved on to the clock
const XaRegion := preload("res://krator/xa_region_ground.gd")
const Mount := preload("res://xanadu/xa_longsong_mount.gd")

var region: RefCounted = null
var anchor: Node3D = null
var M: RefCounted = null
var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("couldn't check: no drawn ground (godot/data/xanadu-drawn)")
		quit(77)
		return
	anchor = Node3D.new()
	root.add_child(anchor)
	region.set("anchor", anchor)
	for nm: String in ["TerrainRoot", "WaterRoot"]:
		var n := Node3D.new()
		n.name = nm
		anchor.add_child(n)
	region.call("build", anchor.get_child(0), anchor.get_child(1))
	M = Mount.new()
	if not bool(M.call("setup", region, anchor)):
		print("couldn't check: no monastery case, or no data/longsong-open/site.json")
		quit(77)
		return
	await process_frame
	_ground()
	# the bodies and clips every crowd shares, read by whichever is first (in play, another's)
	if KratorSimCrowd.has_character_pieces():
		var t0 := Time.get_ticks_msec()
		for b: String in ["mpfb_male", "mpfb_female"]:
			var f := KCharFigure.new()
			f.crowd_lite = true
			f.load_body("res://data/characters", b)
			f.free()
		print("the shared bodies read in %d ms" % (Time.get_ticks_msec() - t0))
	await _stands()
	if M.get("monastery") == null:
		_end()
		return
	_frame()
	_day()
	_caravan()
	_away()
	_end()


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _at(x: float, z: float) -> float:
	var p: Vector3 = (M.get("xf") as Transform3D) * Vector3(x, 0.0, z)
	return float(region.call("height_at", p.x, p.z)) - float((M.get("site") as Dictionary)["y"])


func _ground() -> void:
	var site: Dictionary = M.get("site")
	var box: Rect2 = M.get("box")
	var xf: Transform3D = M.get("xf")
	var lot: Array = site["lotus_drawn"]
	var lc: Vector2 = region.call("sphere_to_scene", float(lot[0]), float(lot[1]))
	var gap := INF
	for i in range(21):
		for j in range(21):
			var p := xf * Vector3(box.position.x + box.size.x * i / 20.0, 0.0, box.position.y + box.size.y * j / 20.0)
			gap = minf(gap, maxf(absf(p.x - lc.x), absf(p.z - lc.y)) - float(site["lotus_half"]))
	ok("the seat keeps clear of the Lotus Mirror's box", gap >= 55.0, "%.0f m" % gap)
	var im: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(str(site["case"]) + "/interiors.json"))
	var over := func() -> int:
		var n := 0
		for r_v: Variant in (im["rooms"] as Array):
			var b: Array = (r_v as Dictionary)["box"]
			for u: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
				for v: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
					n += 1 if _at(lerpf(float(b[0]), float(b[3]), u), lerpf(float(b[2]), float(b[5]), v)) > float(b[1]) else 0
		return n
	var far := []
	for k in range(24):
		var a := TAU * k / 24.0
		far.append(Vector2(box.get_center()) + Vector2(cos(a), sin(a)) * 860.0)
	var before := far.map(func(q: Vector2) -> float: return _at(q.x, q.y))
	var crossed := int(over.call())
	M.call("lay_ground")
	var now := int(over.call())
	ok("the drawn ground crosses no room of it", now == 0, "%d points of %d rooms" % [now, (im["rooms"] as Array).size()])
	ok("  negative: before its ground was laid it did", crossed > 100, "%d" % crossed)
	# what the chunks' builder asks before it cuts anything: every 32 m of its box, then with the shape taken off the list
	var untouched := func() -> int:
		var n := 0
		var x := box.position.x
		while x < box.end.x:
			var z := box.position.y
			while z < box.end.y:
				var p := xf * Vector3(x, 0.0, z)
				n += 0 if bool(region.call("_carve_box", p.x - 1.0, p.z - 1.0, p.x + 1.0, p.z + 1.0)) else 1
				z += 32.0
			x += 32.0
		return n
	var drawn_off := int(untouched.call())
	var shapes: Array = region.get("shapes")
	var mine: Variant = shapes.pop_back()
	var bare := int(untouched.call())
	shapes.append(mine)
	ok("the chunks drawn there are cut to its ground", drawn_off == 0, "%d squares left as they were" % drawn_off)
	ok("  negative: with its shape off the list they are not", bare > 100, "%d" % bare)
	var worst := 0.0
	for k in range(far.size()):
		worst = maxf(worst, absf(_at(far[k].x, far[k].y) - float(before[k])))
	ok("past its apron the ground is as it was", worst < 0.01, "%.3f m" % worst)
	var step := 0.0
	for k in range(200):
		var x := box.position.x + box.size.x * k / 199.0
		var z := box.position.y + box.size.y * k / 199.0
		for e: Array in [[x, box.position.y, 0.0, -1.0], [x, box.end.y, 0.0, 1.0], [box.position.x, z, -1.0, 0.0], [box.end.x, z, 1.0, 0.0]]:
			step = maxf(step, absf(_at(e[0], e[1]) - _at(float(e[0]) + 4.0 * float(e[2]), float(e[1]) + 4.0 * float(e[3]))))
	ok("no step in the ground at its edge", step < 2.5, "%.2f m in 4 m at the most" % step)


func _stands() -> void:
	var c: Vector3 = (M.get("frame") as Node3D).global_position
	M.set("auto", true)
	M.call("update", c + Vector3(5000, 0, 0))
	ok("far off only its shape is drawn", not bool(M.call("is_busy")) and (M.get("far_node") as Node3D).visible)
	var t0 := Time.get_ticks_msec()
	while M.get("monastery") == null and not bool(M.get("_failed")) and Time.get_ticks_msec() - t0 < 900000:
		M.call("update", c + Vector3(2000, 0, 0))
		await process_frame
	var st: Dictionary = M.get("stats")
	ok("it stands by itself when the eye comes near", M.get("monastery") != null, str(st.keys().filter(func(k: String) -> bool: return k.begins_with("ms: ")).map(func(k: String) -> String: return "%s %.0f ms" % [k.substr(4), st[k]])) + ", %d ms on the worker" % int(st["build_ms"]))
	if M.get("monastery") == null:
		return
	# (the sealed ones apart: the first in each outfit reads its pieces, 3-5 s headless, and KCharFigure's shared caches are not
	# safe on a worker: RECONCILE.md, known)
	var worst := 0.0
	for k: String in st.keys():
		if k.begins_with("ms: ") and k != "ms: a sealed one":
			worst = maxf(worst, float(st[k]))
	ok("no step of it on the main thread holds a frame long, the sealed ones' first read apart", worst < 1000.0, "%.0f ms, %s" % [worst, str(st["steps"])])
	ok("its rooms, its people and its economy are up", int((st["monastery"] as Dictionary)["rooms"]) >= 700 and M.get("sim") != null and M.get("econ") != null
		and M.get("affairs") != null and M.get("ops") != null and M.get("cham") != null)
	_furniture(M.get("monastery"))
	ok("the far shape is put away", not (M.get("far_node") as Node3D).visible and (M.get("node") as Node3D).visible)


## the rooms' furniture casts no shadow but about a room's shadowed lamps (ov_monastery.gd _quiet_furniture)
func _casting(mo: RefCounted) -> int:
	var n := 0
	for f: Node in (mo.get("node") as Node).get_node("Items").get_children():
		if f is MultiMeshInstance3D and f.has_meta("furn_pts") and (f as MultiMeshInstance3D).layers == 2 \
				and (f as MultiMeshInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			n += 1
	return n


func _furniture(mo: RefCounted) -> void:
	var quiet := int((mo.get("stats") as Dictionary).get("furn_quiet", 0))
	mo.call("_update_lamp_pool", mo.call("to_world", Vector3(0, -2.8, -160)), 0.8)
	ok("the rooms' furniture casts no sun shadow: none of it from the avenue", quiet > 10000 and _casting(mo) == 0, "%d nodes at rest, %d cast" % [quiet, _casting(mo)])
	var cell: Vector3 = mo.call("to_world", Vector3(-89.3, 46.2, 42.91))   # (interiors.json's view of a monk's cell)
	mo.call("_update_lamp_pool", cell, 0.05)
	var lamps := 0
	for L: Light3D in mo.get("_lamp_pool"):
		lamps += int(L.shadow_enabled)
	var near := _casting(mo)
	ok("  negative: in a monk's cell the pieces about its shadowed lamps do", lamps > 0 and near > 0 and near < 1500, "%d lamps, %d cast" % [lamps, near])
	mo.call("_update_lamp_pool", mo.call("to_world", Vector3(0, -2.8, -160)), 0.8)
	ok("  and none once out of doors again", _casting(mo) == 0, "%d" % _casting(mo))


func _frame() -> void:
	var mo: RefCounted = M.get("monastery")
	var fr: Node3D = M.get("frame")
	var xf: Transform3D = M.get("xf")
	var worst := 0.0
	for p: Vector3 in [Vector3(0, -7.5, -196), Vector3(0, -62, 160), Vector3(-90, 80, 62)]:
		worst = maxf(worst, (fr.global_transform * (mo.call("to_world", p) as Vector3)).distance_to(anchor.global_transform * (xf * p)))
		worst = maxf(worst, ((mo.get("node") as Node3D).global_transform * p).distance_to(anchor.global_transform * (xf * p)))
	ok("its gate, Vault and roof are where its frame puts them", worst < 0.1, "%.3f m" % worst)
	var g := anchor.global_transform * (xf * Vector3(0, -60, 160))
	ok("one in its Vault is under ground by right", bool(M.call("contains_point", g)) and str((mo.call("room_at", fr.global_transform.affine_inverse() * g) as Dictionary).get("id", "")).begins_with("lv."))
	ok("  negative: a world point not turned into the frame names no room", (mo.call("room_at", g) as Dictionary).is_empty())
	ok("the ground read there is its courts' own", absf(float(M.call("terrain_h", (xf * Vector3(0, 0, -150)).x, (xf * Vector3(0, 0, -150)).z)) - xf.origin.y + 7.5) < 0.3)


func _tick(t: float) -> void:
	var c: Vector3 = (M.get("frame") as Node3D).global_position
	M.call("tick", 0.05, floorf(t / 1440.0), fposmod(t / 60.0, 24.0), c + Vector3(0, float(M.get("site")["y"]), 0), 0.5)


func _day() -> void:
	var sim: Node = M.get("sim")
	var econ: Node = M.get("econ")
	var mo: RefCounted = M.get("monastery")
	var t := float(sim.get("now_min"))
	var acts := {}
	var off := 0
	var seen := 0
	var t0 := Time.get_ticks_msec()
	for k in range(24 * 12):
		t += 5.0
		_tick(t)
		if k % 24 == 0:
			for p_v: Variant in (sim.get("people") as Array):
				var p: Dictionary = p_v
				if str(p["mode"]) == "away":
					continue
				acts[str(p["doing"])] = int(acts.get(str(p["doing"]), 0)) + 1
				var q: Vector3 = p["page_pos"]
				seen += 1
				# (nobody under the region's ground: it would stand over their heads)
				if _at(q.x, q.z) > q.y + 0.5:
					off += 1
					if off <= 6:
						print("  under it: %s %s %s %s ground %.1f" % [p["id"], p["mode"], p["doing"], q, _at(q.x, q.z)])
	ok("a day passes in it", absf(float(sim.get("now_min")) - t) < 1.01 and absf(float(econ.get("clock_min")) - float(sim.get("now_min"))) < 1.01, "%d ms" % (Time.get_ticks_msec() - t0))
	ok("they sleep, eat and work", int(acts.get("SLEEP", 0)) > 0 and int(acts.get("EAT", 0)) > 0 and acts.size() > 5, str(acts))
	ok("nobody is under the drawn ground", off == 0, "%d of %d" % [off, seen])
	_books("over the day")
	var dep: Dictionary = (econ.get("depots") as Dictionary).values()[0]
	var g: String = (dep["stock"] as Dictionary).keys()[0]
	dep["stock"][g] = float(dep["stock"][g]) - 1.0
	ok("  negative: a kilo lost shows", float((econ.call("get_ledger_report") as Dictionary)["max_residual"]) > 0.5)
	dep["stock"][g] = float(dep["stock"][g]) + 1.0


func _books(when: String) -> void:
	var L: Dictionary = M.get("econ").call("get_ledger_report")
	ok("its books close %s" % when, float(L["max_residual"]) < 1e-3 and float((M.get("econ").get("metrics") as Dictionary)["treasury_res"]) == 0.0, "%.6f" % float(L["max_residual"]))


func _caravan() -> void:
	var econ: Node = M.get("econ")
	var worst := 0.0
	var line := 0.0
	var mo: RefCounted = M.get("monastery")
	for z in range(-340, -200, 10):
		var y := float(econ.call("_road_y", Vector3(0, -7.5, z)))
		# (inside the box the monastery's own ground, past it the region's)
		var w: Vector3 = mo.call("to_world", Vector3(0, 0, z))
		var h := float(mo.call("terrain_h", w.x, w.z)) - float(mo.get("y"))
		worst = maxf(worst, absf(y - (_at(0, z) if is_nan(h) else h)))
		line = maxf(line, -7.5 - _at(0, z))
	ok("a caravan on the avenue walks the ground", worst < 0.05, "%.2f m off it at the most" % worst)
	ok("  negative: the avenue's own line is metres over it", line > 5.0, "%.1f m" % line)


func _away() -> void:
	var c: Vector3 = (M.get("frame") as Node3D).global_position
	var sim: Node = M.get("sim")
	var ids := (sim.get("people") as Array).map(func(p: Dictionary) -> String: return str(p["id"]))
	M.call("update", c + Vector3(9000, 0, 0))
	ok("out of range it sleeps, its far shape back", not (M.get("node") as Node3D).visible and (M.get("far_node") as Node3D).visible and not bool(M.call("contains_point", c)))
	var t := float(sim.get("now_min"))
	_tick(t + 600.0)
	ok("  and nothing of it is stepped", float(sim.get("now_min")) == t)
	M.call("update", c)
	var t0 := Time.get_ticks_msec()
	_tick(t + 2.0 * 1440.0 + 300.0)
	var ms := Time.get_ticks_msec() - t0
	ok("back two days later they are the same people, on the clock", ids == (sim.get("people") as Array).map(func(p: Dictionary) -> String: return str(p["id"]))
		and absf(float(sim.get("now_min")) - t - 3180.0) < 1.01, "%d ms to catch up" % ms)
	_books("after two days away")
