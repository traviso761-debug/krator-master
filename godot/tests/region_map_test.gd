extends SceneTree
## THE REGION MAP ON M (krator/region_map.gd; the owner, 2026-12-28: "a map mode ... pressing 'm' - this pulls up the whole region
## zoomable at every level. in dev mode you can click to move camera like on the minimap, but this will be limited to just
## browsing and clicking for movement in party/game mode"). Headless, one scene a run:
##   & <godot> --headless --path <abs godot> --script res://tests/region_map_test.gd '--' --map=sphere
##   ... --map=open --drawn --no-grass     the open Xanadu        ... --map=esper     a town      ... --map=girder  a site with a party
## Checks, each with a negative where one can be had:
##   - M opens the map and shuts it again, Esc shuts it, Shift+M leaves it alone; the widest view holds the whole region
##   - screen and world agree both ways at every zoom; the wheel keeps the ground under the cursor; the nearest view is a street's
##   - the ground is painted at every level and is not one flat colour
##   - dev mode: a click moves the camera there and shuts the map; a drag moves the map and not the camera
##   - party mode: a click sends the party there and moves no dev camera; the map stays open. Water is refused (the sphere)
##   - the open world: Shift+click drops a pin in the test's own file; the owner's pins are not touched

const TEST_PINS := "user://region_map_pins_test.json"
var which := "sphere"
var scene: Node = null
var map: CanvasLayer = null
var fails := 0
var passes := 0
var frame := 0
var _going := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--map="):
			which = a.trim_prefix("--map=")
	var path: String = {"sphere": "res://xanadu_sphere.tscn", "open": "res://xanadu_open.tscn", "esper": "res://esper.tscn", "girder": "res://girder.tscn"}[which]
	scene = (load(path) as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 8 or _going:
		return false
	_going = true
	_run()
	return false


func key(code: Key, shift := false) -> void:
	for down: bool in [true, false]:
		var k := InputEventKey.new()
		k.keycode = code
		k.physical_keycode = code
		k.shift_pressed = shift
		k.pressed = down
		root.push_input(k)
	await process_frame


func mouse(at: Vector2, btn: MouseButton, down: bool, shift := false) -> void:
	var m := InputEventMouseButton.new()
	m.position = at
	m.global_position = at
	m.button_index = btn
	m.pressed = down
	m.shift_pressed = shift
	map.call("_on_gui", m)


func click(at: Vector2, btn := MOUSE_BUTTON_LEFT, shift := false) -> void:
	mouse(at, btn, true, shift)
	mouse(at, btn, false, shift)


func drag(a: Vector2, b: Vector2) -> void:
	mouse(a, MOUSE_BUTTON_LEFT, true)
	for k in range(1, 5):
		var m := InputEventMouseMotion.new()
		m.position = a.lerp(b, k / 4.0)
		m.relative = (b - a) / 4.0
		map.call("_on_gui", m)
	mouse(b, MOUSE_BUTTON_LEFT, false)


func settle(max_s: float) -> float:
	var t0 := Time.get_ticks_msec()
	while not bool(map.call("settled")) and Time.get_ticks_msec() - t0 < max_s * 1000.0:
		await process_frame
	return (Time.get_ticks_msec() - t0) / 1000.0


func find_map() -> CanvasLayer:
	for n: Node in root.find_children("RegionMap*", "CanvasLayer", true, false):
		return n
	return null


func _run() -> void:
	map = find_map()
	ok("the scene has a region map", map != null)
	if map == null:
		return _end()
	var mp: Node = scene.get("map_pins") if which == "open" else null
	if mp != null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PINS))
		mp.set("pins_path", TEST_PINS)
		mp.call("_load")
	await key(KEY_M, true)
	ok("Shift+M leaves it shut", not bool(map.get("is_open")))
	await key(KEY_M)
	ok("M opens it", bool(map.get("is_open")) and map.visible)
	if not bool(map.get("is_open")):
		return _end()
	await key(KEY_ESCAPE)
	ok("Esc shuts it", not bool(map.get("is_open")) and not map.visible)
	await key(KEY_M)
	await key(KEY_M)
	ok("M shuts it", not bool(map.get("is_open")))
	await key(KEY_M)
	# a headless window is 64 pixels a side and stays so: the map given a real one's
	for c: Control in [map.get("view"), map.get("over")]:
		c.set_anchors_preset(Control.PRESET_TOP_LEFT)
		c.size = Vector2(1600.0, 900.0)
	await _view_checks()
	await _dev_checks(mp)
	if scene.get("game_mode") != null:
		await _game_checks()
	_end()


func _view_checks() -> void:
	var src: RefCounted = map.get("src")
	var b: Rect2 = src.get("bounds")
	var s: Vector2 = map.call("_size")
	print("region %s, window %s, places %d, lines %d, plans %d" % [b, s, (map.get("_places") as Array).size(), (map.get("_lines") as Array).size(), (map.get("_plans") as Array).size()])
	map.call("whole")
	var a: Vector2 = map.call("to_world", Vector2.ZERO)
	var c: Vector2 = map.call("to_world", s)
	ok("the widest view holds the whole region", Rect2(a, c - a).encloses(b), "%.1f m a pixel, %.0f x %.0f km" % [map.get("mpp"), b.size.x / 1000.0, b.size.y / 1000.0])
	ok("the region has land in it", b.size.x > 100.0 and b.size.y > 100.0)
	# every level painted, and none flat
	var cells: Array = src.get("cells")
	var mid := b.get_center()
	var v: Array = src.call("viewer")
	if not v.is_empty() and b.has_point(v[0]):
		mid = v[0]
	var worst := 0.0
	var flat: Array = []
	var keep_wrong := 0.0
	for lv in range(cells.size() - 1, -1, -1):
		map.call("look_at_point", mid, float(cells[lv]))
		worst = maxf(worst, await settle(40.0))
		var now: int = map.call("level_now")
		var seen := {}
		for k: Vector3i in map.call("_in_view", now):
			if (map.get("_tiles") as Dictionary).has(k):
				var img: Image = src.call("paint", k.x, k.y, k.z)
				for q in 64:
					seen[img.get_pixel((q * 37) % 128, (q * 53) % 128).to_html(false)] = true
				if seen.size() > 12:
					break
		if seen.size() < 6:
			flat.append([cells[lv], seen.size()])
		# the wheel at a corner of the window
		var at := s * Vector2(0.62, 0.4)
		var w0: Vector2 = map.call("to_world", at)
		map.call("zoom_at", at, 1.25)
		keep_wrong = maxf(keep_wrong, w0.distance_to(map.call("to_world", at)) / float(map.get("mpp")))
		var back: Vector2 = map.call("to_screen", map.call("to_world", at))
		keep_wrong = maxf(keep_wrong, back.distance_to(at))
	if not cells.is_empty():
		ok("every level is painted, none flat", flat.is_empty() and not (map.get("_tiles") as Dictionary).is_empty(), "%d levels, %d tiles kept, the slowest view %.1f s; flat %s" % [cells.size(), (map.get("_tiles") as Dictionary).size(), worst, flat])
	ok("the wheel keeps the ground under the cursor, and screen and world agree", keep_wrong < 1.0, "%.3f px" % keep_wrong)
	for _k in 80:
		map.call("zoom_at", s * 0.5, 1.25)
	ok("it zooms in to a street", float(map.get("mpp")) <= (2.0 if which == "sphere" else 0.5), "%.2f m a pixel" % map.get("mpp"))
	for _k in 120:
		map.call("zoom_at", s * 0.5, 0.8)
	ok("and out to the whole region, no further", is_equal_approx(float(map.get("mpp")), float(map.call("fit_mpp"))))
	# a town's plan stands where its own mount puts it
	for k in (map.get("_plans") as Array).size():
		var m: Array = map.call("_plan_mesh", (map.get("_plans") as Array)[k])
		if m[0] == null:
			ok("plan %d has buildings" % k, false)
	if which == "open":
		var LM: GDScript = load("res://xsphere/xs_lake_mount.gd")
		var T: Dictionary = ((scene.get("lake_towns") as RefCounted).get("towns") as Array)[0]
		var want: Dictionary = (LM.call("world_lots", T["town"], T["pin"]) as Array)[0]
		var mine: Array = (load("res://krator/region_map_source.gd").call("laid_plan", T["town"], T["xf"]) as Dictionary)["lots"][0]
		ok("a lake town's houses lie on the map where the town is built", (want["p"] as Vector2).distance_to(Vector2(mine[0], mine[1])) < 0.1 and absf(wrapf(float(want["yaw"]) - float(mine[4]), -PI, PI)) < 0.001,
			"%s, %s" % [want["p"], mine])


func cam_at() -> Vector2:
	var c: Vector3 = (scene.get("cam") as Camera3D).global_position
	if which == "open":
		c = (scene.get("region") as RefCounted).call("local_to_scene", c)
	return Vector2(c.x, c.z)


func _dev_checks(mp: Node) -> void:
	var s: Vector2 = map.call("_size")
	var b: Rect2 = (map.get("src") as RefCounted).get("bounds")
	var was := cam_at()
	map.call("look_at_point", b.get_center(), float(map.call("fit_mpp")) / 6.0)
	var c0: Vector2 = map.get("centre")
	drag(s * 0.5, s * 0.5 + Vector2(90, 40))
	ok("a drag moves the map, not the camera", (map.get("centre") as Vector2).distance_to(c0) > 50.0 * float(map.get("mpp")) and cam_at().distance_to(was) < 1.0 and bool(map.get("is_open")))
	if mp != null:
		var owner_file := ProjectSettings.globalize_path("res://../openworld/xanadu-sphere/pins.json")
		var before := FileAccess.get_md5(owner_file)
		var n := (mp.get("pins") as Array).size()
		click(s * 0.5, MOUSE_BUTTON_LEFT, true)
		ok("Shift+click drops a pin and the map stays", (mp.get("pins") as Array).size() == n + 1 and bool(map.get("is_open")))
		ok("the owner's pins are untouched", FileAccess.get_md5(owner_file) == before)
	# clear of every place's dot, so the point itself is asked for
	map.call("look_at_point", b.position + b.size * Vector2(0.43, 0.41), float(map.call("fit_mpp")) / 10.0)
	var at := s * Vector2(0.55, 0.45)
	for _k in 40:
		if (map.call("place_at", at) as Dictionary).is_empty():
			break
		at += Vector2(9, 5)
	var w: Vector2 = map.call("to_world", at)
	click(at, MOUSE_BUTTON_RIGHT)
	ok("a right click in dev mode does nothing", cam_at().distance_to(was) < 1.0)
	click(at)
	for _k in 3:
		await process_frame
	var far := cam_at().distance_to(w)
	ok("a click moves the camera there and shuts the map", far < (12000.0 if which == "sphere" else 160.0) and not bool(map.get("is_open")), "%.0f m from the point, %.0f m from where it was" % [far, cam_at().distance_to(was)])
	if which == "open":
		await key(KEY_M)
		var city: Dictionary = {}
		for P: Dictionary in map.get("_places"):
			if str(P["name"]).begins_with("Qiblai"):
				city = P
		ok("Qiblai is on the map", not city.is_empty())
		if not city.is_empty():
			map.call("look_at_point", city["p"], 60.0)
			click(map.call("to_screen", city["p"]))
			ok("a click on a city takes its view", str(((scene.get("metrics") as Dictionary).get("last_view", {}) as Dictionary).get("label", "")).contains("Qiblai"), str(cam_at().distance_to(city["p"])))


func _game_checks() -> void:
	var gm: KGameMode = scene.get("game_mode")
	gm.set_game(true)
	await process_frame
	await key(KEY_M)
	ok("M opens it in party mode", bool(map.get("is_open")))
	if not bool(map.get("is_open")):
		return
	var src: RefCounted = map.get("src")
	ok("it knows the mode", bool(src.call("is_game")) and str(src.call("hint")).begins_with("PARTY"))
	var v: Array = src.call("viewer")
	ok("its marker is the party's leader", not v.is_empty())
	if v.is_empty():
		return
	var was := cam_at()
	var s: Vector2 = map.call("_size")
	var step := 3000.0 if which == "sphere" else 25.0
	map.call("look_at_point", v[0], step / 100.0)
	var party: Node3D = (scene.get("xs_party") as Node3D).get("party") if which == "sphere" else (scene.get("party_mode") as Node3D).get("party")
	var sent := false
	var to := Vector2.ZERO
	for k in 16:
		var at := s * 0.5 + Vector2.from_angle(TAU * k / 16.0) * 100.0
		if not (map.call("place_at", at) as Dictionary).is_empty():
			continue
		to = map.call("to_world", at)
		click(at)
		for m: Node3D in party.get("members"):
			if not (m.get("path") as Array).is_empty() or bool(m.get("moving")):
				sent = true
		if sent:
			break
	ok("a click sends the party", sent, str(map.get("last_say")))
	ok("the map stays open and the dev camera has not moved", bool(map.get("is_open")) and cam_at().distance_to(was) < 1.0)
	if which == "sphere":
		var xp: Node3D = scene.get("xs_party")
		var way: PackedVector2Array = src.call("route")
		ok("the way is drawn to the spot", way.size() >= 2 and way[way.size() - 1].distance_to(to) < 600.0, "%d points, ends %.0f m off" % [way.size(), way[way.size() - 1].distance_to(to) if way.size() > 0 else -1.0])
		var march: Array = (xp.get("march") as Array).duplicate()
		# the lake: refused, and the march stands
		var wet := Vector2.INF
		for k in 4000:
			var q := (v[0] as Vector2) + Vector2.from_angle(k * 0.7) * (k * 20.0)
			if float(scene.call("coast_c_at", q.x, q.y)) < -500.0:
				wet = q
				break
		if wet.x != INF:
			var told := str(xp.call("travel_to_point", wet))
			ok("water is refused and the march stands", told.contains("water") and (xp.get("march") as Array) == march, told)
		var qb: Dictionary = {}
		for P: Dictionary in map.get("_places"):
			if P.has("row") and str(P["name"]).begins_with("Qiblai"):
				qb = P
		map.call("look_at_point", qb["p"], 60.0)
		click(map.call("to_screen", qb["p"]), MOUSE_BUTTON_RIGHT)
		ok("a click on a town takes the road to it", str((xp.get("march_to") as Dictionary).get("name", "")).begins_with("Qiblai"), str(map.get("last_say")))
		var lw: Vector3 = xp.call("leader_world")
		for _k in 240:
			scene.call("step_world", 0.25)
		var lw2: Vector3 = xp.call("leader_world")
		ok("and the party walks", lw.distance_to(lw2) > 20.0, "%.0f m in a minute" % lw.distance_to(lw2))
	await key(KEY_M)
	ok("M shuts it in party mode", not bool(map.get("is_open")))


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
