extends "res://esper.gd"
## Ruinsgate, the Bowl's severed arcology on the SE outer wall's north flank (settlements/ruinsgate/PLAN.md; it replaces Parabola
## at scyeauyek7). Esper's scene (esper.gd) on Ruinsgate's site: the sky at px 970,1186 and its air (1.29 atm), Esper's ground on
## godot/data/ruinsgate (the bench cut and filled into the flank, the pit, the cistern shelves, the roads E and ENE), the kit
## pieces and the divers' tents (ruinsgate/rg_town.gd), the severed Arckibuz (ruinsgate/rg_sever.gd: the core's east half down
## in wrecks and rubble heaps) and the works (ruinsgate/rg_works.gd: the rain lake, the cisterns, the overlook). No sim layer.
const RgSever := preload("res://ruinsgate/rg_sever.gd")
const RgWorks := preload("res://ruinsgate/rg_works.gd")
const RgHost := preload("res://ruinsgate/rg_host.gd")
const RgTown := preload("res://ruinsgate/rg_town.gd")

var sever: RefCounted = null
var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "ruinsgate"


func _site_px() -> Vector2:
	return Vector2(970.0, 1186.0)


func _site_pressure() -> float:
	return 1.29


func _site_data_dir() -> String:
	return "res://data/ruinsgate/"


func _site_laid_file() -> String:
	return "ruinsgate-laid.json"


func _make_town() -> RefCounted:
	return RgTown.new()


func site_title() -> String:
	return "Ruinsgate — the severed arcology"


func site_subtitle() -> String:
	return "Ruinsgate, the bench on the flank · the blown core · the rain lake · the divers' camps · the cisterns"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "The highway's end at the post (walk)", "walk": true, "walk_pos": Vector3(410, 0, -118), "yaw_deg": 90.0},
		{"label": "The divers' camp (walk)", "walk": true, "walk_pos": Vector3(380, 0, 100), "yaw_deg": 90.0},
		{"label": "The pit's rim over the lake (walk)", "walk": true, "walk_pos": Vector3(-60, 0, -130), "yaw_deg": 180.0},
		{"label": "The ruin from the Bowl (north)", "eye": Vector3(100, 1800, -1300), "target": Vector3(0, y.call(0.0, 0.0) + 40.0, 0)},
		{"label": "The blown core", "eye": Vector3(330, 1790, -260), "target": Vector3(80, y.call(80.0, 0.0) + 20.0, 0)},
		{"label": "The cistern shelves", "eye": Vector3(-60, 1800, 160), "target": Vector3(-80, y.call(-80.0, 330.0), 330)},
	]


## no sim layer: the sever and the works
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	sever = RgSever.new()
	sever.build(town, ground, works_root)
	metrics["sever_ms"] = Time.get_ticks_msec() - t0
	for k: String in (sever.get("stats") as Dictionary).keys():
		stats["sever_" + k] = sever.get("stats")[k]
	var t1 := Time.get_ticks_msec()
	works = RgWorks.new()
	works.build(town, ground, works_root, water_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t1
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


func _setup_hud() -> void:
	host = RgHost.new()
	host.name = "RuinsgateHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## the highway's end at the post, facing the ruin, at half past ten: the Giant hides the sun here every day about 9:30, Esper's
## opening hour (krator/sky_model.gd eclipse), and the scene opened in the dark
func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(410.0, -118.0)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(90.0)
	if _cli_hour < 0.0:
		_cli_hour = 10.5
	super._apply_initial_view()
