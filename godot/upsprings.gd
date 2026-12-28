extends "res://esper.gd"
## Upsprings, the Yuni Emirate's muster ground where the valley meets the Stalker Range (settlements/upsprings/PLAN.md). Esper's
## scene (esper.gd) on Upsprings' site: the sky at the bench's px and its air, Esper's ground on godot/data/upsprings (the fan,
## the bench, the spring's pool and its runnel as a stream ribbon), Upsprings' town module (upsprings/us_town.gd) on
## upsprings-laid.json (core/hamlet's village, the caravanserai, the well-house), and the native works (upsprings/us_works.gd:
## the spring's water, the gate gun). No sim layer (the GX wave's brief).
const UsWorks := preload("res://upsprings/us_works.gd")
const UsHost := preload("res://upsprings/us_host.gd")
const UsTown := preload("res://upsprings/us_town.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "upsprings"


func _site_px() -> Vector2:
	return Vector2(1280.0, 1106.0)


func _site_pressure() -> float:
	return 1.38   # the scale height of 8 km from Ruinsgate's 1.29 atm at 1,716 m, at 1,185 m


func _site_data_dir() -> String:
	return "res://data/upsprings/"


func _site_laid_file() -> String:
	return "upsprings-laid.json"


func _make_town() -> RefCounted:
	return UsTown.new()


func site_title() -> String:
	return "Upsprings — the muster ground"


func site_subtitle() -> String:
	return "the muster yard and its gate gun · the village on the fan · the spring and the Order's well-house"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "At the yard's gate (walk)", "walk": true, "walk_pos": Vector3(-4, 0, -12), "yaw_deg": 180.0},
		{"label": "By the spring (walk)", "walk": true, "walk_pos": Vector3(-30, 0, 240), "yaw_deg": 180.0},
		{"label": "The village on its fan", "eye": Vector3(-320, 1290, -520), "target": Vector3(0, y.call(0.0, -120.0), -120)},
		{"label": "The road out toward the range", "eye": Vector3(60, 1230, -120), "target": Vector3(0, y.call(0.0, 600.0), 600)},
	]


## no sim layer: the spring's water and the gate gun
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	works = UsWorks.new()
	works.build(town, ground, works_root, water_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t0
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


func _setup_hud() -> void:
	host = UsHost.new()
	host.name = "UpspringsHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(-4.0, -12.0)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(180.0)
	_open_past_eclipse()
	super._apply_initial_view()
