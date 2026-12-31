extends Node
## Esper's host: Skywatch's KratorHostUI (godot/krator/host_ui.gd) on the town (settlements/esper/PLAN.md section 6).
## The owner's layout (2026-11-30): the status and inspector window in the lower left; the dev tools, and later the game's
## menus, upper left and right.
##   upper left   the host's toolbar: views (POIs), walk / fly, the clock and its rates, layers
##   upper right  coordinates, the sim's line, the town's heat
##   lower left   the status window (krator/selection_status.gd): a clicked citizen (activity, needs, BODY HEAT), or with
##                nothing selected the walker: where you are, the air, how hot it feels there and your own heat
## Picking a citizen is on the screen (the drawn figure nearest the click), so no hitbox stands in the walker's way.

const KratorClimateScript := preload("res://esper/es_climate.gd")

var scene: Node3D = null
var ui: KratorHostUI = null
var selected_ci := -1
var walker_heat := 0.0
var walker_where := "outdoors"
var walker_felt := 20.0
var _acc := 0.0
var _sim_acc := INF             # the town's lines are read once a second (they walk every citizen and store); the rest 5 a second
var _sim_extra := ""
var _last_clock_min := -1.0
var _map_dead := -1
var _last_status_sig := ""


func setup(p_scene: Node3D) -> void:
	scene = p_scene
	ui = KratorHostUI.new()
	ui.name = "HostUI"
	scene.add_child(ui)
	ui.btn_ride.visible = false
	ui.set_custom_cases([{"label": str(scene.call("site_title")) if scene.has_method("site_title") else "Esper", "path": "Overview"}], "Overview")
	ui.set_custom_pois(_pois())
	ui.poi_selected.connect(_on_poi)
	ui.walk_toggled.connect(func(on: bool) -> void:
		scene.set("walk_mode", on)
		if on:
			var c: Camera3D = scene.get("cam")
			scene.call("_place_walker", c.global_position.x, c.global_position.z)
	)
	ui.ground_requested.connect(func() -> void:
		var c2: Camera3D = scene.get("cam")
		scene.call("_place_walker", c2.global_position.x, c2.global_position.z)
		scene.set("walk_mode", true)
	)
	ui.hour_changed.connect(func(h: float) -> void:
		var sky: Node = scene.get("sky")
		sky.set("hour", fposmod(h, 24.0))
		sky.call("_update")
	)
	ui.clock_rate_selected.connect(func(rv: float) -> void: scene.set("clock_rate", rv))
	ui.first_person_toggled.connect(func(on: bool) -> void: scene.set("first_person", on))
	ui.speed_selected.connect(func(m: float) -> void: scene.set("speed_mult", m))
	ui.layer_toggled.connect(func(lname: String, on: bool) -> void:
		if lname == "flora" and scene.get("flora_root") is Node3D:
			(scene.get("flora_root") as Node3D).visible = on
		elif lname == "buildings":
			if scene.get("town_root") is Node3D:
				(scene.get("town_root") as Node3D).visible = on
			if scene.get("wall_root") is Node3D:
				(scene.get("wall_root") as Node3D).visible = on
		elif lname == "cutaway" and scene.has_method("set_cutaway"):
			scene.call("set_cutaway", on)
	)
	ui.gi_toggled.connect(func(on: bool) -> void:
		var sky_n: Node = scene.get("sky")
		if sky_n != null and sky_n.get("env") is Environment:
			(sky_n.get("env") as Environment).sdfgi_enabled = on
	)
	ui.minimap_picked.connect(func(xz: Vector2, shift_p: bool, _rec: Dictionary) -> void:
		var gy_p := float(scene.call("height_at", xz.x, xz.y))
		if shift_p:
			scene.set("walk_mode", true)
			scene.call("_place_walker", xz.x, xz.y)
		else:
			scene.set("walk_mode", false)
			scene.call("_look_from", Vector3(xz.x - 42.0, gy_p + 38.0, xz.y + 48.0), Vector3(xz.x, gy_p + 2.0, xz.y))
	)
	if ui.status_window != null and ui.status_window.has_signal("closed"):
		ui.status_window.connect("closed", func() -> void: selected_ci = -1)
	if ui.status_window != null and ui.status_window.has_signal("citizen_selected"):
		ui.status_window.connect("citizen_selected", func(ci: int) -> void: selected_ci = ci)
	_populate_minimap()
	call_deferred("_register_scene_shortcuts")


func _register_scene_shortcuts() -> void:
	if ui == null or scene == null:
		return
	ui.register_shortcut("es_interact", "Settlement & Simulation", "Talk to Nearest / Interact", "E", KEY_E, func() -> void:
		if not bool(scene.get("walk_mode")):
			return
		var m_int: Node = scene.get("monastery_interact") as Node
		if m_int != null:
			var w_n := scene.get("walker") as Node3D
			var c_n := scene.get("cam") as Camera3D
			m_int.call("interact", w_n.global_position if w_n != null else c_n.global_position)
			return
		var tk: Node = scene.get("talk") as Node
		var cm: Camera3D = scene.get("cam") as Camera3D
		var wk: Node3D = scene.get("walker") as Node3D
		if tk != null and cm != null and wk != null and not bool(tk.call("is_open")):
			var fw: Vector3 = -cm.global_transform.basis.z
			if not bool(tk.call("talk_to_nearest", wk.global_position, 3.2, fw, 0.42)) and scene.get("party") != null:
				var hit: Dictionary = (scene.get("party") as Node).call("pick", cm.global_position, fw)
				if not hit.is_empty() and str(hit.get("id", "")) != "":
					(scene.get("party") as Node).call("order_interact", str(hit["id"]))
	)
	ui.register_shortcut("es_cutaway", "Layers & View", "Toggle Building Cutaway (Reveal Windowless Rooms)", "X", KEY_X, func() -> void:
		if scene.has_method("set_cutaway"):
			scene.call("set_cutaway", not bool(scene.get("cutaway_mode")))
	)
	ui.register_shortcut("es_polities", "Settlement & Simulation", "Governance, Trade & Factions", "P", KEY_P, func() -> void:
		var ph: Node = scene.get("polity_hud") as Node
		if ph != null and ph.has_method("toggle_panel"):
			ph.call("toggle_panel")
	)
	if scene.has_method("preserve_nearest_body"):
		ui.register_shortcut("es_preserve", "Settlement & Simulation", "Preserve Nearest Fallen Body", "L", KEY_L, func() -> void:
			if bool(scene.get("walk_mode")):
				scene.call("preserve_nearest_body")
		)
	if scene.get("monastery_hud") != null:
		ui.register_shortcut("ov_order_ops", "Settlement & Simulation", "Longsong Monastery Order Ops", "O", KEY_O, func() -> void:
			var mhud: Node = scene.get("monastery_hud") as Node
			if mhud != null:
				mhud.call("toggle_panel")
		)


## the host's minimap (krator/minimap.gd) from the laid town: the ground's relief, the ways, every lot at its turn, the
## wall built and scaffolded, the gardens (burnt plots charred), the tanks and the gates; live dots for caravans and raiders
const MAP_HALF := 430.0
## the map's site (Solta's host extends this one and sets these); Esper's by default
var map_half := MAP_HALF
var map_centre := Vector2(INF, INF)     # INF: the laid town's centre
var map_title := "ESPER (+763 m) · THE BRUK CEDRA"
var map_centre_label := "the market"
var map_h_lo := 740.0
var map_h_span := 70.0


func _populate_minimap() -> void:
	var mm: KratorMinimap = ui.minimap
	if mm == null:
		return
	var town: RefCounted = scene.get("town")
	if town == null:
		return
	var laid: Dictionary = town.get("laid")
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var fc: Vector2 = cen if map_centre.x == INF else map_centre
	mm.clear()
	if ui.minimap_title != null:
		ui.minimap_title.text = map_title
	mm.set_frame(fc.x - map_half, fc.x + map_half, fc.y - map_half, fc.y + map_half)
	# the town painted into the relief image once (one texture draw), not ~700 canvas records redrawn every tick: the
	# records were 620 draw calls on the market view (the perf gate's view with the host's panels)
	var f0: Array = mm.base_frame
	var img := _paint_map(laid, cen, [float(f0[0]), float(f0[1]), float(f0[2]), float(f0[3])])
	mm.relief_img = img
	mm.relief_tex = ImageTexture.create_from_image(img)
	mm.relief_frame = [float(f0[0]), float(f0[1]), float(f0[2]), float(f0[3])]
	for g_v: Variant in (laid.get("gates", []) as Array):
		var g: Dictionary = g_v
		mm.add_label(float(g["x"]), float(g["z"]), str(g.get("name", "gate")), {"size": 9})
	mm.add_label(cen.x, cen.y, map_centre_label, {"size": 9})
	_map_dead = int((town.get("stats") as Dictionary).get("dead_palms", 0))


const MAP_PX := 256   # 3.4 m a pixel over the 860 m frame; a repaint after a raid's burning is a short pause


## the static town as one image over the minimap's frame [x0, x1, z0, z1]: the ground shaded by height (12 m bands), the
## gardens (burnt plots charred), the tracks and the streets, every lot at its turn, the wall built and going up, the tanks
func _paint_map(laid: Dictionary, cen: Vector2, fr: Array) -> Image:
	var n := MAP_PX
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	var x0: float = fr[0]
	var x1: float = fr[1]
	var z0: float = fr[2]
	var z1: float = fr[3]
	var px_m: float = (x1 - x0) / float(n)
	for iy in range(n):
		var wz: float = lerpf(z0, z1, (float(iy) + 0.5) / float(n))
		for ix in range(n):
			var wx: float = lerpf(x0, x1, (float(ix) + 0.5) / float(n))
			var h: float = float(scene.call("height_at", wx, wz))
			var t: float = clampf((h - map_h_lo) / map_h_span, 0.0, 1.0)
			var c := Color(0.42, 0.34, 0.24).lerp(Color(0.74, 0.62, 0.46), t)
			if int(floorf(h / 6.0)) % 2 == 0:
				c = c.lightened(0.04)
			img.set_pixel(ix, iy, c)
	var to_px := func(p: Vector2) -> Vector2: return Vector2((p.x - x0) / px_m, (p.y - z0) / px_m)
	var fill_obb := func(cx: float, cz: float, hx: float, hz: float, ry: float, col: Color) -> void:
		var r: float = sqrt(hx * hx + hz * hz)
		var a: Vector2 = to_px.call(Vector2(cx - r, cz - r))
		var b: Vector2 = to_px.call(Vector2(cx + r, cz + r))
		var cr := cos(ry)
		var sr := sin(ry)
		for iy2 in range(maxi(0, int(a.y)), mini(n, int(b.y) + 1)):
			for ix2 in range(maxi(0, int(a.x)), mini(n, int(b.x) + 1)):
				var wx2: float = x0 + (float(ix2) + 0.5) * px_m - cx
				var wz2: float = z0 + (float(iy2) + 0.5) * px_m - cz
				# into the box's own frame (the inverse of the lot's turn about +y)
				var u: float = wx2 * cr - wz2 * sr
				var v: float = wx2 * sr + wz2 * cr
				if absf(u) <= hx and absf(v) <= hz:
					img.set_pixel(ix2, iy2, col)
	var fill_strip := func(pa: Vector2, pb: Vector2, w: float, col: Color) -> void:
		var d: Vector2 = pb - pa
		var L: float = d.length()
		if L < 0.01:
			return
		fill_obb.call((pa.x + pb.x) * 0.5, (pa.y + pb.y) * 0.5, w * 0.5, L * 0.5, atan2(d.x, d.y), col)
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		var burnt: bool = bool(f["burnt"])
		var fc: Color = Color(0.18, 0.15, 0.12) if burnt else (Color(0.26, 0.44, 0.22) if str(f["crop"]) == "dates" else Color(0.46, 0.52, 0.22))
		fill_obb.call(float(f["x"]), float(f["z"]), float(f["w"]) * 0.5, float(f["d"]) * 0.5, float(f["ry"]), fc)
	var gm: Dictionary = (scene.get("ground") as RefCounted).get("meta")
	for t_k: String in (gm.get("tracks", {}) as Dictionary).keys():
		var tr: Array = (gm["tracks"] as Dictionary)[t_k]
		for i in range(mini(tr.size(), 40) - 1):
			fill_strip.call(Vector2(float(tr[i][0]), float(tr[i][1])), Vector2(float(tr[i + 1][0]), float(tr[i + 1][1])), 4.0, Color(0.62, 0.52, 0.38))
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var pts: Array = w["pts"]
		for i in range(pts.size() - 1):
			fill_strip.call(Vector2(float(pts[i][0]), float(pts[i][1])), Vector2(float(pts[i + 1][0]), float(pts[i + 1][1])), maxf(3.0, float(w.get("w", 4.0))), Color(0.80, 0.70, 0.52))
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L2: Dictionary = L_v
		fill_obb.call(float(L2["x"]), float(L2["z"]), float(L2["w"]) * 0.5, float(L2["d"]) * 0.5, float(L2["ry"]), Color(0.86, 0.74, 0.54))
	for r_v: Variant in (laid.get("wall", []) as Array):
		var r: Dictionary = r_v
		fill_strip.call(Vector2(float(r["a"][0]), float(r["a"][1])), Vector2(float(r["b"][0]), float(r["b"][1])), 3.5 if bool(r["built"]) else 2.5,
			Color(0.96, 0.86, 0.64) if bool(r["built"]) else Color(0.60, 0.50, 0.38))
	if (laid.get("extras", []) as Array).any(func(e: Variant) -> bool: return str((e as Dictionary).get("kind", "")) == "tanks"):
		fill_obb.call(-185.0, -182.0, 12.0, 12.0, 0.0, Color(0.18, 0.40, 0.58))
	_paint_site(laid, fill_obb, fill_strip)
	return img


## a site's own marks on the map, over the town (Solta's host paints its pans here); none for Esper
func _paint_site(_laid: Dictionary, _fill_obb: Callable, _fill_strip: Callable) -> void:
	pass


func _update_minimap() -> void:
	var mm: KratorMinimap = ui.minimap
	if mm == null or not ui.minimap_open or scene.get("town") == null:
		return
	# a raid that burnt plots redraws the gardens
	var dead_now: int = int(((scene.get("town") as RefCounted).get("stats") as Dictionary).get("dead_palms", 0))
	if dead_now != _map_dead:
		_map_dead = dead_now
		_populate_minimap()
	var cam: Camera3D = scene.get("cam")
	var walker: Node3D = scene.get("walker")
	var p: Vector3 = walker.global_position if bool(scene.get("walk_mode")) else cam.global_position
	var f: Vector3 = -cam.global_transform.basis.z
	mm.has_viewer = true
	mm.viewer_xz = Vector2(p.x, p.z)
	mm.viewer_dir = Vector2(f.x, f.z).normalized() if Vector2(f.x, f.z).length() > 1e-4 else Vector2(0.0, -1.0)
	var dots: Array = []
	var sim: Node = scene.get("sim")
	if sim != null:
		for cv_v: Variant in (sim.get("caravans") as Array):
			var po: Dictionary = sim.call("_caravan_pose", cv_v, 0, float(sim.get("clock_min")))
			if bool(po.get("on", false)):
				dots.append({"x": (po["pos"] as Vector2).x, "z": (po["pos"] as Vector2).y, "col": Color(0.96, 0.74, 0.30), "r": 3.5})
		for r_v: Variant in (sim.call("raider_actors") as Array):
			var r: Dictionary = r_v
			if r.has("pos") and str(r.get("group", "")) == "raider":
				dots.append({"x": (r["pos"] as Vector2).x, "z": (r["pos"] as Vector2).y, "col": Color(0.92, 0.22, 0.18), "r": 2.2})
		if selected_ci >= 0:
			var cp: Dictionary = sim.call("citizen_pos", (sim.get("citizens") as Array)[selected_ci])
			dots.append({"x": (cp["pos"] as Vector2).x, "z": (cp["pos"] as Vector2).y, "col": Color(0.52, 0.92, 1.0), "r": 3.0})
	mm.dynamic_dots = dots
	mm.queue_redraw()


func _pois() -> Array:
	if scene.has_method("site_pois"):
		return scene.call("site_pois")
	var y := func(x: float, z: float) -> float: return float(scene.call("height_at", x, z))
	return [
		{"label": "The market square (walk)", "walk": true, "walk_pos": Vector3(4, 0, 40), "yaw_deg": 10.0},
		{"label": "The North Gate, from inside (walk)", "walk": true, "walk_pos": Vector3(14, 0, -170), "yaw_deg": 0.0},
		{"label": "The River Gate and the halt (walk)", "walk": true, "walk_pos": Vector3(-110, 0, 120), "yaw_deg": 215.0},
		{"label": "The town from above", "eye": Vector3(380, 930, -460), "target": Vector3(0, 766, -20)},
		{"label": "The outer gardens and the burnt plots", "eye": Vector3(470, 800, -330), "target": Vector3(230, y.call(230.0, -170.0), -170)},
		{"label": "The caravan halt and the north track", "eye": Vector3(90, 800, -360), "target": Vector3(15, 766, -250)},
		{"label": "The tanks and the leat", "eye": Vector3(-120, 800, -260), "target": Vector3(-185, 768, -182)},
	]


func _on_poi(pd: Dictionary) -> void:
	# a streamed world's view (xanadu_open.gd go_view: scene-frame points, the floating origin moved to them)
	if pd.has("scene_eye") and scene.has_method("go_view"):
		scene.call("go_view", pd)
		if ui.btn_walk != null:
			ui.btn_walk.set_pressed_no_signal(false)
		return
	if bool(pd.get("walk", false)):
		var wp: Vector3 = pd["walk_pos"]
		scene.set("walk_mode", true)
		scene.call("_place_walker", wp.x, wp.z)
		scene.set("yaw", deg_to_rad(float(pd.get("yaw_deg", 0.0))))
		scene.set("pitch", -0.04)
		if ui.btn_walk != null:
			ui.btn_walk.set_pressed_no_signal(true)
	else:
		scene.set("walk_mode", false)
		scene.call("_look_from", pd["eye"], pd["target"])
		if ui.btn_walk != null:
			ui.btn_walk.set_pressed_no_signal(false)


func set_chrome(on: bool) -> void:
	if ui != null:
		ui.set_chrome_visible(on)


func toggle_chrome() -> void:
	if ui != null:
		ui.set_chrome_visible(not ui.chrome_visible)


# ------------------------------------------------------------------------------------------------ the frame
func tick(dt: float) -> void:
	if ui == null:
		return
	var sky: Node = scene.get("sky")
	var cam: Camera3D = scene.get("cam")
	var gi_now: bool = (sky.get("env") as Environment).sdfgi_enabled if (sky != null and sky.get("env") is Environment) else false
	# the panel's title is the scene's: its host_title, else its site_title's first part (Esper's by default)
	var site_lbl: String = str(scene.call("host_title")) if scene.has_method("host_title") else (str(scene.call("site_title")).split("—")[0].strip_edges() if scene.has_method("site_title") else "ESPER (+763 m)")
	ui.sync_standalone_state(site_lbl, float(sky.get("hour")), float(scene.get("clock_rate")), gi_now, false)
	ui._syncing = true
	var wm_now := bool(scene.get("walk_mode"))
	var fp_now := bool(scene.get("first_person")) if scene.get("first_person") != null else true
	if ui.btn_walk != null:
		ui.btn_walk.button_pressed = wm_now
		ui.btn_walk.text = "Walk (F)" if wm_now else "Free Fly (F)"
	if ui.btn_fp != null:
		ui.btn_fp.disabled = not wm_now
		ui.btn_fp.button_pressed = fp_now
		ui.btn_fp.text = "1st Person (V)" if fp_now else "3rd Person (V)"
	ui._syncing = false
	_acc += dt
	if _acc < 0.2:
		return
	_sim_acc += _acc
	_acc = 0.0
	if _sim_acc >= 1.0:
		_sim_acc = 0.0
		_sim_extra = _sim_lines(scene.get("sim"))
	var p: Vector3 = cam.global_position
	var extra := _sim_extra
	if scene.has_method("hud_line"):
		var hl := str(scene.call("hud_line"))
		if hl != "":
			extra = hl + ("
" + extra if extra != "" else "")
	ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, float(scene.call("height_at", p.x, p.z)), null, extra)
	_tick_walker_heat()
	_refresh_status()
	_update_minimap()


## the panel's lines on the town: its air and heat, its people, its trade, its raiders
func _sim_lines(sim: Node) -> String:
	var extra := ""
	if sim != null:
		var hs: Dictionary = sim.call("heat_summary")
		var sm: Dictionary = sim.get("metrics")
		var rep: Dictionary = sim.call("get_ledger_report")
		var band: Dictionary = sim.get("band")
		# short lines: the panel's width is its longest line, and it must not reach the toolbar
		var sun_s: String = ("  (in the sun %+.0f)" % float(hs["sun_c"])) if float(hs["sun_c"]) - float(hs["air_c"]) > 0.5 else "  (night)"
		extra = "Air:     %+.0f °C%s  ·  year day %d" % [float(hs["air_c"]), sun_s, int(hs["year_day"])]
		extra += "\nHeat:    %d hot · %d cold · %d seeking relief%s" % [int(hs["hot"]), int(hs["cold"]), int(hs["seeking"]),
			(" · %d struck" % int(hs["struck"])) if int(hs["struck"]) > 0 else ""]
		extra += "\nTown:    %d people · %d outdoors (%d drawn)" % [(sim.get("citizens") as Array).size(), int(sm.get("outdoor", 0)), int(sm.get("rigged", 0))]
		extra += "\nTrade:   %d caravans · ledger %s" % [(sim.get("caravans") as Array).size(), "closed" if bool(rep["ok"]) else "OFF"]
		if not band.is_empty():
			var rd: Dictionary = sim.get("raid")
			extra += "\nRaiders: %s, %d riders%s" % [str(band["name"]), int(band["riders_now"]), ("  ·  RAID: " + str(rd.get("state", ""))) if not rd.is_empty() else ""]
	return extra


## the walker's own heat: where it stands (under a roof, in a shadow, by the water, in the sun), on the sim's clock
func _tick_walker_heat() -> void:
	var sim: Node = scene.get("sim")
	if sim == null or sim.get("climate") == null:
		return
	var climate: RefCounted = sim.get("climate")
	var clock_min: float = float(sim.get("clock_min"))
	var mins: float = 0.0 if _last_clock_min < 0.0 else clampf(clock_min - _last_clock_min, 0.0, 240.0)
	_last_clock_min = clock_min
	var walker: Node3D = scene.get("walker")
	var pos: Vector3 = walker.global_position + Vector3(0.0, 1.5, 0.0) if bool(scene.get("walk_mode")) else (scene.get("cam") as Camera3D).global_position
	var hour: float = fposmod(clock_min / 60.0, 24.0)
	walker_where = _exposure_at(pos, climate, hour)
	walker_felt = float(climate.felt_c(clock_min / 1440.0, hour, walker_where))
	if bool(scene.get("walk_mode")):
		walker_heat = float(climate.step_heat(walker_heat, walker_felt, mins))


func _exposure_at(pos: Vector3, climate: RefCounted, hour: float) -> String:
	var space := (scene as Node3D).get_world_3d().direct_space_state
	var walker: CharacterBody3D = scene.get("walker")
	var ex: Array[RID] = [walker.get_rid()]
	var up := PhysicsRayQueryParameters3D.create(pos, pos + Vector3(0.0, 30.0, 0.0))
	up.exclude = ex
	if not space.intersect_ray(up).is_empty():
		return "indoors"
	var tanks := Vector2(-185.0, -182.0)
	if Vector2(pos.x, pos.z).distance_to(tanks) < 26.0:
		return "water"
	if float(climate.sun_k(hour)) <= 0.05:
		return "shade"
	var sky: Node = scene.get("sky")
	var st: Dictionary = sky.get("state") if sky.get("state") is Dictionary else {}
	var sun_dir: Vector3 = st.get("sunDir", Vector3(0.3, 0.8, 0.2)) if st.get("sunDir") is Vector3 else Vector3(0.3, 0.8, 0.2)
	var sray := PhysicsRayQueryParameters3D.create(pos, pos + sun_dir.normalized() * 120.0)
	sray.exclude = ex
	return "shade" if not space.intersect_ray(sray).is_empty() else "sun"


const WHERE_WORDS := {"sun": "in the sun", "shade": "in shade", "water": "by the water", "indoors": "under a roof"}
var inspected_card: Dictionary = {}


func _refresh_status() -> void:
	if ui == null or ui.status_window == null:
		return
	var chrome_on: bool = ui.chrome_visible and not bool(scene.get("_cli_hide_ui"))
	if not inspected_card.is_empty():
		var isig: String = JSON.stringify(inspected_card) + str(chrome_on)
		if isig != _last_status_sig:
			_last_status_sig = isig
			ui.status_window.call("show_status", inspected_card, chrome_on)
		return
	var sim: Node = scene.get("sim")
	if sim == null:
		return
	var data: Dictionary
	if selected_ci >= 0:
		data = sim.call("get_citizen_status_data", selected_ci)
	if data.is_empty():
		selected_ci = -1
		var hs: Dictionary = sim.call("heat_summary")
		data = {"kind": "object", "badge": "YOU", "name": "The walker" if bool(scene.get("walk_mode")) else "The camera",
			"subtitle": str(scene.call("site_subtitle")) if scene.has_method("site_subtitle") else "",
			"properties": [["Where", str(WHERE_WORDS.get(walker_where, walker_where))],
				["The town", "%d hot, %d cold, %d seeking relief" % [int(hs["hot"]), int(hs["cold"]), int(hs["seeking"])]]],
			"heat": sim.call("heat_row", walker_heat, walker_felt, str(WHERE_WORDS.get(walker_where, walker_where)))}
	# the window rebuilds its rows on every show: only when what it shows has changed (the values are rounded)
	var sig: String = JSON.stringify(data) + str(chrome_on)
	if sig == _last_status_sig:
		return
	_last_status_sig = sig
	ui.status_window.call("show_status", data, chrome_on)


# ------------------------------------------------------------------------------------------------ picking
## the drawn townsperson nearest the camera and in front of it (shots and demos: `select_nearest` in a --shot-batch job)
func select_nearest_drawn() -> int:
	var crowd: Node = scene.get("crowd")
	var sim: Node = scene.get("sim")
	var cam: Camera3D = scene.get("cam")
	if crowd == null or sim == null:
		return -1
	var slots: Dictionary = sim.get("_slot_to_cit")
	var npcs: Array = crowd.get("npcs")
	var best := -1
	var best_d := 1e9
	for i: int in slots.keys():
		if i >= npcs.size():
			continue
		var a := (npcs[i] as Dictionary).get("actor") as Node3D
		var ci := _citizen_of(str(slots[i]))
		if a == null or not a.visible or ci < 0 or cam.is_position_behind(a.global_position + Vector3.UP):
			continue
		var d: float = a.global_position.distance_to(cam.global_position)
		if d < best_d:
			best_d = d
			best = ci
	selected_ci = best
	_refresh_status()
	return best


## the citizen a body is drawn for, by the id the sim gave it: each town's are "<town>.cit.N" (es, is, er, bp); -1 for a caravan's, a raider
func _citizen_of(id: String) -> int:
	return int(id.get_slice(".", 2)) if id.get_slice(".", 1) == "cit" else -1


## a click with no tool (or with the inspect tool): picks any citizen, building, door, furniture, prop, highway, flora, or terrain
## for the lower-left SelectionStatusWindow (with full building status + Dev item tags); clicking empty sky clears it.
func click(screen_pos: Vector2) -> void:
	if ui == null or (ui.active_tool != "" and ui.active_tool != "inspect"):
		return
	var cam: Camera3D = scene.get("cam")
	if cam == null:
		return
	if ui.status_window != null and not ui.status_window.closed.is_connected(_on_status_closed):
		ui.status_window.closed.connect(_on_status_closed)
	var crowd: Node = scene.get("crowd")
	var sim: Node = scene.get("sim")
	if crowd != null and sim != null:
		var slots: Dictionary = sim.get("_slot_to_cit")
		var npcs: Array = crowd.get("npcs")
		var best := -1
		var best_d := 36.0
		for i: int in slots.keys():
			if i >= npcs.size():
				continue
			var a := (npcs[i] as Dictionary).get("actor") as Node3D
			if a == null or not a.visible:
				continue
			var head: Vector3 = a.global_position + Vector3(0.0, 1.1, 0.0)
			if cam.is_position_behind(head):
				continue
			var d: float = cam.unproject_position(head).distance_to(screen_pos)
			var ci := _citizen_of(str(slots[i]))
			if d < best_d and ci >= 0:
				best_d = d
				best = ci
		if best >= 0:
			inspected_card = {}
			selected_ci = best
			_refresh_status()
			return
	selected_ci = -1
	var card := KratorWorldInspector.inspect_click(scene, cam, screen_pos, true)
	inspected_card = card
	if card.is_empty():
		_last_status_sig = ""
		if sim == null and ui.status_window != null:
			ui.status_window.call("clear_selection")
		else:
			_refresh_status()
	else:
		_refresh_status()


func _on_status_closed() -> void:
	inspected_card = {}
	selected_ci = -1
	_last_status_sig = ""
