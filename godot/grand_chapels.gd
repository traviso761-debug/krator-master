extends "res://xanadu/xa_scene_base.gd"
## Qiblai's eight grand chapels and the History Monks' two houses (the Grand Library of Longsong, the Singing Gjar's
## chapterhouse), lit (`res://grand_chapels.tscn`; kits/qiblai/PLAN-GRAND-CHAPELS.md sections 10 and 11).
## The ten in a row with their halls behind them, every lamp, wheel, wall of lamps, shaft of daylight and beacon lit from the
## hall's own record and run from the sky's clock: move the hour (the HUD's slider, or `--hour=`) and the daylight, the noon
## flash, the porch lamps and the beacon follow. Built by `res://qiblai/qb_grand_chapels.gd`.
##   godot --path godot res://grand_chapels.tscn -- --hour=21 --at=gold-hall
##   godot --path godot res://grand_chapels.tscn -- --shot-batch=<jobs.json>     (jobs: eye, at, hour, out)

const QbGrandChapels := preload("res://qiblai/qb_grand_chapels.gd")
const KitLightingScript := preload("res://krator/kit_lighting.gd")

var chapels: RefCounted = null
var light_state := {"lights_on": 0, "lamps_on": 0, "day": 1.0, "night": 0.0, "noon": 0.0}
var _t := 0.0


func _flat(_x: float, _z: float) -> float:
	return 0.0


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(922.0, 1595.0), 1.72, 10.4, 320.0)
	KitLightingScript.configure_exterior_sun(sky.sun, sky.shine)
	_setup_player_and_camera()
	enable_crowd = false
	build_heightfield_terrain(65, 16.0, Callable(self, "_flat"), "xanadu", -99999.0, {
		"verdure": 0.55,
		"desert_variety": 0.12,
		"ground_tint": Vector3(0.84, 0.88, 0.76),
	})
	chapels = QbGrandChapels.new()
	chapels.build(self)
	var pois: Array = []
	for e_v: Variant in (chapels.get("chapels") as Array):
		var e: Dictionary = e_v
		var x := float(e["x"])
		var hall: Dictionary = ((e["rec"] as Dictionary)["hall"] as Dictionary)
		var nz1 := float((hall["nave"] as Dictionary)["z1"])
		var tag := str(e["colour"]) if str(e["order"]) == str((e["rec"] as Dictionary)["order"]) else str(e["order"]).capitalize()
		pois.append({"label": "%s: %s" % [tag, str(e["name"])], "eye": Vector3(x - 26.0, 16.0, 62.0), "target": Vector3(x, 9.0, -2.0)})
		pois.append({"label": "%s hall (walk in)" % tag, "walk": true,
			"walk_pos": Vector3(x, float(e["floor_y"]) + 0.1, QbGrandChapels.HALL_Z + nz1 - 1.6), "yaw_deg": 0.0})
	pois.append({"label": "The row, from the kora", "eye": Vector3(0.0, 70.0, 280.0), "target": Vector3(0.0, 8.0, -10.0)})
	_setup_standard_hud(pois)
	_apply_named_view()
	_apply_cli_view_or_batch(Vector2(QbGrandChapels.row_x(0, (chapels.get("chapels") as Array).size()), 60.0), 0.0)
	_update_lights(0.0)


## `--at=<order>` looks at a chapel from the street, `--at=<order>-hall` stands inside its door, `--at=<order>-throne` at the
## sanctum's portal, `--at=<order>-above` looks down into the hall's roof line.
func _apply_named_view() -> void:
	if _cli_at_name == "" or _cli_has_eye:
		return
	var parts := _cli_at_name.split("-")
	for e_v: Variant in (chapels.get("chapels") as Array):
		var e: Dictionary = e_v
		if str(e["order"]) != parts[0]:
			continue
		var x := float(e["x"])
		var fy := float(e["floor_y"])
		var hall: Dictionary = ((e["rec"] as Dictionary)["hall"] as Dictionary)
		var N: Dictionary = hall["nave"]
		var A: Dictionary = hall["sanctum"]
		var hz := QbGrandChapels.HALL_Z
		var which := parts[1] if parts.size() > 1 else ""
		_cli_has_eye = true
		if which == "hall":
			_cli_eye = Vector3(x + 0.3, fy + 1.65, hz + float(N["z1"]) - 1.0)
			_cli_at = Vector3(x, fy + minf(float(A["h"]) * 0.42, 2.8), hz + float(A["z0"]) + 1.0)
		elif which == "throne":
			_cli_eye = Vector3(x + 0.25, fy + 1.6, hz + float(N["z0"]) + 1.2)
			_cli_at = Vector3(x, fy + 2.6, hz + float(A["z0"]) + 1.0)
		elif which == "wall":
			_cli_eye = Vector3(x - 0.4, fy + 1.7, hz + float(N["z1"]) - 4.5)   # in the aisle, clear of the columns
			_cli_at = Vector3(x + float(N["x1"]), fy + 2.4, hz + (float(N["z0"]) + float(N["z1"])) * 0.5 - 3.0)
		else:
			_cli_eye = Vector3(x - 26.0, 16.0, 62.0)
			_cli_at = Vector3(x, 9.0, -2.0)
		return


func _update_lights(dt: float) -> void:
	_t += dt
	if chapels == null or sky == null:
		return
	var sun_alt := 0.45
	if sky.state != null and sky.state.has("sunDir"):
		sun_alt = asin(clampf((sky.state["sunDir"] as Vector3).y, -1.0, 1.0))
	light_state = chapels.call("update", sun_alt, float(sky.hour), _t, cam.global_position if cam != null else Vector3.ZERO)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_update_lights(dt)
	var st: Dictionary = chapels.get("stats") if chapels != null else {}
	var shelf: Dictionary = chapels.call("shelf_near", walker.global_position if walk_mode else cam.global_position) if chapels != null else {}
	var extra := "Qiblai · the eight grand chapels\nLights on: %d of %d (%d lamps) · flames %d\nDay %.2f · night %.2f · noon %.2f" % [
		int(light_state["lights_on"]), int(st.get("lights", 0)), int(light_state["lamps_on"]), int(st.get("flames", 0)),
		float(light_state["day"]), float(light_state["night"]), float(light_state["noon"])]
	if not shelf.is_empty():
		extra += "\nOn this shelf: %s (LORE %s)" % [str(shelf["title"]), str(shelf["ref"])]
	_tick_shots_and_cam(dt, "QIBLAI · the grand chapels", extra)
