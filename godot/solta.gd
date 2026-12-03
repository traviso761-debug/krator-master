extends "res://esper.gd"
## Solta, the Train of Jabal's salt works on the sabkha (settlements/solta/PLAN.md). Esper's scene (esper.gd) on Solta's site:
## the sky at Solta's pin and air, Esper's ground and town modules on godot/data/solta (ground.json and its grids, the pans
## as earthworks; solta-laid.json, the works yard on core/city), and Solta's own works outside the yard (solta/so_works.gd:
## the bunds, the brine, the salt, the ricks, the saqiyas, the lake, the quarry, the loading yard). Stage S1: no sim yet
## (S3 is solta/so_sim_layer.gd). Same CLI and --shot-batch as Esper's.
const SoltaWorks := preload("res://solta/so_works.gd")
const SoltaHost := preload("res://solta/so_host.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "solta"


func _site_px() -> Vector2:
	return Vector2(1169, 1149)


func _site_pressure() -> float:
	return 1.84


func _site_data_dir() -> String:
	return "res://data/solta/"


func _site_laid_file() -> String:
	return "solta-laid.json"


func site_title() -> String:
	return "Solta — the Train of Jabal's salt works on the sabkha"


func site_subtitle() -> String:
	return "Solta, the salt works on the sabkha · the pans south of the yard"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "The works yard and the cistern (walk)", "walk": true, "walk_pos": Vector3(0, 0, 50), "yaw_deg": 0.0},
		{"label": "The qasr and its burj (walk)", "walk": true, "walk_pos": Vector3(60, 0, -20), "yaw_deg": 40.0},
		{"label": "The pans' causeway (walk)", "walk": true, "walk_pos": Vector3(-380, 0, 1468), "yaw_deg": 90.0},
		{"label": "The works from above", "eye": Vector3(260, -900, -420), "target": Vector3(0, y.call(0.0, 0.0), 40)},
		{"label": "The pans from above", "eye": Vector3(-300, -960, 900), "target": Vector3(-960, y.call(-960.0, 1400.0), 1400)},
		{"label": "The brine wells and the concentrators", "eye": Vector3(-1100, -1080, 1080), "target": Vector3(-1200, y.call(-1200.0, 1260.0), 1260)},
		{"label": "The loading yard on Yuni's highway", "eye": Vector3(-60, -1095, 1890), "target": Vector3(-150, y.call(-150.0, 1973.0), 1973)},
		{"label": "The quarry face", "eye": Vector3(4060, -1058, 330), "target": Vector3(4100, y.call(4100.0, 260.0), 260)},
	]


## stage S1: the works outside the yard; no sim yet (S3)
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	works = SoltaWorks.new()
	works.build(town, ground, works_root, water_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t0
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


func _setup_hud() -> void:
	host = SoltaHost.new()
	host.name = "SoltaHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)
