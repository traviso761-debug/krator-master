extends "res://esper.gd"
## Jabal, the Sheikhdom's seat and the Train of Jabal's city on the Hmm delta (settlements/jabal/PLAN.md). Esper's scene
## (esper.gd) on Jabal's site: the sky at Jabal's pin and air, Esper's ground on godot/data/jabal (ground.json and its grids:
## the rise and the citadel's knoll, the Brk Gbl and the Hmm, the levee, the causeway), Jabal's town module (jabal/jb_town.gd:
## Esper's, with the citadel's ring and the kit's corner towers) on jabal-laid.json (the city of 15,000 on core/city in the Dasri
## kit), and Jabal's native works (jabal/jb_works.gd: the Friday mosque, the birkas, the guard's barracks, the Hmm bridge).
## No sim layer (the GX wave's brief). Same CLI and --shot-batch as Esper's.
const JabalWorks := preload("res://jabal/jb_works.gd")
const JabalHost := preload("res://jabal/jb_host.gd")
const JabalTown := preload("res://jabal/jb_town.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "jabal"


func _site_px() -> Vector2:
	return Vector2(1224.665, 1150.75)


func _site_pressure() -> float:
	return 1.85


func _site_data_dir() -> String:
	return "res://data/jabal/"


func _site_laid_file() -> String:
	return "jabal-laid.json"


func _make_town() -> RefCounted:
	return JabalTown.new()


func site_title() -> String:
	return "Jabal — the Sheikhdom's seat on the Hmm delta"


func site_subtitle() -> String:
	return "Jabal, the walled city of the Train · the citadel on its rise · the date gardens to the levee"


func _xz(kind: String) -> Vector2:
	if town == null:
		return Vector2.ZERO
	for e_v: Variant in ((town.get("laid") as Dictionary).get("extras", []) as Array):
		if str((e_v as Dictionary).get("kind", "")) == kind:
			return Vector2(float(e_v["x"]), float(e_v["z"]))
	return Vector2.ZERO


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var mq := _xz("mosque")
	var c: Dictionary = (town.get("laid") as Dictionary).get("citadel", {"x": -300.0, "z": 330.0}) if town != null else {"x": -300.0, "z": 330.0}
	var cx: float = float(c["x"])
	var cz: float = float(c["z"])
	var br := _xz("bridge")
	return [
		{"label": "The souq (walk)", "walk": true, "walk_pos": Vector3(12, 0, 10), "yaw_deg": 0.0},
		{"label": "The Friday mosque's court (walk)", "walk": true, "walk_pos": Vector3(mq.x, 0, mq.y + 6.0), "yaw_deg": 180.0},
		{"label": "Inside Bab al-Jabal (walk)", "walk": true, "walk_pos": Vector3(-360, 0, -230), "yaw_deg": -50.0},
		{"label": "The citadel's court (walk)", "walk": true, "walk_pos": Vector3(cx + 20.0, 0, cz - 20.0), "yaw_deg": 45.0},
		{"label": "The city from above the yards", "eye": Vector3(-1150, -1000, -900), "target": Vector3(0, y.call(0.0, 0.0), 0)},
		{"label": "The citadel and the upper city", "eye": Vector3(-700, -1080, 760), "target": Vector3(cx, y.call(cx, cz), cz)},
		{"label": "The date gardens and the levee", "eye": Vector3(1500, -1090, 1300), "target": Vector3(700, y.call(700.0, 700.0), 700)},
		{"label": "The Hmm bridge", "eye": Vector3(br.x - 120.0, y.call(br.x, br.y) + 25.0, br.y + 80.0), "target": Vector3(br.x, y.call(br.x, br.y), br.y)},
	]


## no sim layer: the native works only
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	works = JabalWorks.new()
	works.build(town, ground, works_root, water_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t0
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


func _setup_hud() -> void:
	host = JabalHost.new()
	host.name = "JabalHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(12.0, 10.0)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(0.0)
	_open_past_eclipse()
	super._apply_initial_view()
