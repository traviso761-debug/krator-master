extends "res://esper.gd"
## Guari, the capital of the Principality of Tiguantin on the eastern highlands' puna (kits/guari/PLAN.md;
## biomes/ehighlands/PLAN-PLATEAU.md section 7). Esper's scene (esper.gd) on Guari's site: the sky at Guari's seat and its thin
## air, Esper's ground module on godot/data/guari (ground.json and its grids, baked by settlements/guari/tools/bake_ground.py;
## the far land the plateau region's, godot/data/ehighlands, and the ground's texture set godot/data/ground_layers/ehighlands,
## both named by ground.json), and the puna's plants (guari/gu_puna.gd, on Esper's desert module and the region's flora).
## Stage G1: the ground and the flora; the town (the painted platform, the benches' halls, the terraces and canals) is G6.
## Same CLI and --shot-batch as Esper's.
const GuariPuna := preload("res://guari/gu_puna.gd")
const GuariHost := preload("res://guari/gu_host.gd")


func _site_px() -> Vector2:
	return Vector2(1095.0, 911.0)


## the air at 3,500 m: Esper's 1.45 at 763 m and Mantis's 1.81 at -1,071 m give a scale height of about 8.3 km
func _site_pressure() -> float:
	return 1.04


func _site_data_dir() -> String:
	return "res://data/guari/"


func _site_laid_file() -> String:
	return "guari-laid.json"


func site_title() -> String:
	return "Guari — the capital of Tiguantin on the puna"


func site_subtitle() -> String:
	return "Guari, the Principality of Tiguantin's seat · G1: the ground and the puna"


## the puna's air: thin and clear, a little cloud from the cloud forest's edge to the west
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.16
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000012
	sky._constants()
	sky._update()


## G1: the ground only. The town module is not built (no laid town yet), but the host's map reads its laid centre, so it
## stands as an empty record at the seat
func _setup_world() -> void:
	world_root = Node3D.new()
	world_root.name = "GuariWorld"
	add_child(world_root)
	for nm: String in ["TerrainRoot", "WaterRoot", "FloraRoot", "TownRoot", "WallRoot", "PeopleRoot"]:
		var n := Node3D.new()
		n.name = nm
		world_root.add_child(n)
	terrain_root = world_root.get_node("TerrainRoot")
	water_root = world_root.get_node("WaterRoot")
	flora_root = world_root.get_node("FloraRoot")
	town_root = world_root.get_node("TownRoot")
	wall_root = world_root.get_node("WallRoot")
	people_root = world_root.get_node("PeopleRoot")
	ground = EsperGround.new()
	ground.data_dir = _site_data_dir()
	ground.skirts = not _cli_no_skirts
	var t0 := Time.get_ticks_msec()
	metrics["ground_loaded"] = ground.load_data()
	if metrics["ground_loaded"]:
		ground.build(terrain_root, water_root)
		var mat: ShaderMaterial = ground.get("mat_ground")
		# the puna's tawny gold over the set (the shader's desert variety reads pink on it from a distance), and the bofedales
		# drawn toward the cushion bogs' deep green (the shader's own multiply cannot green pale turf)
		mat.set_shader_parameter("ground_tint", Vector3(0.96, 0.86, 0.58))
		mat.set_shader_parameter("wet_tint", Vector3(0.40, 0.62, 0.30))
		mat.set_shader_parameter("wet_color", Vector3(0.045, 0.13, 0.025))
		mat.set_shader_parameter("wet_mix", 0.85)
		if _cli_ground_debug > 0:
			mat.set_shader_parameter("debug_mode", _cli_ground_debug)
	metrics["ground_ms"] = Time.get_ticks_msec() - t0
	for k: String in ground.stats.keys():
		stats[k] = ground.stats[k]
	town = EsperTown.new()
	town.set("laid", {"centre": [0.0, 0.0]})
	metrics["town_loaded"] = false


func _setup_sim() -> void:
	pass


## the puna's plants and stones (guari/gu_puna.gd)
func _setup_desert() -> void:
	if _cli_no_desert or not metrics.get("ground_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	desert = GuariPuna.new()
	desert.name = "Puna"
	flora_root.add_child(desert)
	desert.setup(self, ground, cam)
	metrics["desert_ms"] = Time.get_ticks_msec() - t0


func _setup_hud() -> void:
	host = GuariHost.new()
	host.name = "GuariHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## the walker starts on the seat, looking west down the slope toward the cloud forest's edge
func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(0.0, 0.0)
	if _cli_yaw == INF:
		_cli_yaw = deg_to_rad(90.0)
	super._apply_initial_view()


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "The seat (walk)", "walk": true, "walk_pos": Vector3(0, 0, 0), "yaw_deg": 90.0},
		{"label": "The bofedal north of the seat (walk)", "walk": true, "walk_pos": Vector3(0, 0, -790), "yaw_deg": 0.0},
		{"label": "The capital's ground from above", "eye": Vector3(-1400, y.call(0.0, 0.0) + 520.0, 1300), "target": Vector3(0, y.call(0.0, 0.0), 0)},
		{"label": "West to the cloud forest's edge", "eye": Vector3(1200, y.call(1200.0, 300.0) + 90.0, 300), "target": Vector3(-6000, y.call(-6000.0, 0.0), 0)},
		{"label": "East up the puna", "eye": Vector3(-900, y.call(-900.0, 0.0) + 40.0, 0), "target": Vector3(4000, y.call(4000.0, 0.0) + 60.0, -200)},
	]
