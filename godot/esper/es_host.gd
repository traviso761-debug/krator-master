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
var _last_clock_min := -1.0


func setup(p_scene: Node3D) -> void:
	scene = p_scene
	ui = KratorHostUI.new()
	ui.name = "HostUI"
	scene.add_child(ui)
	ui.btn_ride.visible = false
	ui.set_custom_cases([{"label": "Esper — the walled town and caravan stop on the Bruk cedra", "path": "Overview"}], "Overview")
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
	if ui.status_window != null and ui.status_window.has_signal("closed"):
		ui.status_window.connect("closed", func() -> void: selected_ci = -1)
	if ui.status_window != null and ui.status_window.has_signal("citizen_selected"):
		ui.status_window.connect("citizen_selected", func(ci: int) -> void: selected_ci = ci)
	ui.set_minimap_open(false)   # Esper's map is not drawn for the host's minimap yet


func _pois() -> Array:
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
	ui.sync_standalone_state("ESPER (+763 m, the Bruk cedra)", float(sky.get("hour")), float(scene.get("clock_rate")), false, false)
	_acc += dt
	if _acc < 0.2:
		return
	_acc = 0.0
	var sim: Node = scene.get("sim")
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
	var p: Vector3 = cam.global_position
	ui.coords_lbl.text = KratorHostUI.format_standalone_coords(cam, float(scene.call("height_at", p.x, p.z)), null, extra)
	_tick_walker_heat()
	_refresh_status()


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


func _refresh_status() -> void:
	var sim: Node = scene.get("sim")
	if sim == null or ui.status_window == null:
		return
	var chrome_on: bool = ui.chrome_visible and not bool(scene.get("_cli_hide_ui"))
	var data: Dictionary
	if selected_ci >= 0:
		data = sim.call("get_citizen_status_data", selected_ci)
	if data.is_empty():
		selected_ci = -1
		var hs: Dictionary = sim.call("heat_summary")
		data = {"kind": "object", "badge": "YOU", "name": "The walker" if bool(scene.get("walk_mode")) else "The camera",
			"subtitle": "Esper, the walled town on the Bruk cedra · click a townsperson to see theirs",
			"properties": [["Where", str(WHERE_WORDS.get(walker_where, walker_where))],
				["The town", "%d hot, %d cold, %d seeking relief" % [int(hs["hot"]), int(hs["cold"]), int(hs["seeking"])]]],
			"heat": sim.call("heat_row", walker_heat, walker_felt, str(WHERE_WORDS.get(walker_where, walker_where)))}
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
		var cid: String = str(slots[i])
		if a == null or not a.visible or not cid.begins_with("es.cit.") or cam.is_position_behind(a.global_position + Vector3.UP):
			continue
		var d: float = a.global_position.distance_to(cam.global_position)
		if d < best_d:
			best_d = d
			best = int(cid.get_slice(".", 2))
	selected_ci = best
	_refresh_status()
	return best


## a click with no tool: the drawn townsperson nearest the click (within 36 px) is selected; a click on nothing clears it
func click(screen_pos: Vector2) -> void:
	if ui == null or ui.active_tool != "":
		return
	var crowd: Node = scene.get("crowd")
	var sim: Node = scene.get("sim")
	var cam: Camera3D = scene.get("cam")
	if crowd == null or sim == null:
		return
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
		var cid: String = str(slots[i])
		if d < best_d and cid.begins_with("es.cit."):
			best_d = d
			best = int(cid.get_slice(".", 2))
	selected_ci = best
	_refresh_status()
