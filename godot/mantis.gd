extends "res://esper.gd"
## Mantis, the Bowl's second city on its fresh lake, and Resinmonger Estates, the incense village in its hinterland
## (settlements/mantis/PLAN.md). Esper's scene (esper.gd) on Mantis's site: the sky at Mantis's pin and air, Esper's ground and
## town modules on godot/data/mantis (ground.json and its grids; mantis-laid.json: the town of 15,000 on core/city in three
## kits by quarter, the estate on core/hamlet among its lots), and Mantis's own: the lake, the springs and their rills, the
## strand's boats and drying frames (mantis/mn_works.gd); the green pocket's woodland, the fig gardens and the village's
## groves, every tree a baked record (mantis/mn_flora.gd, on the region's flora module). Stage M1: no sim yet (M3).
## Same CLI and --shot-batch as Esper's.
const MantisWorks := preload("res://mantis/mn_works.gd")
const MantisFlora := preload("res://mantis/mn_flora.gd")
const MantisHost := preload("res://mantis/mn_host.gd")
const MantisTown := preload("res://mantis/mn_town.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "mantis"


func _site_px() -> Vector2:
	return Vector2(1112.425, 1164.0)


func _site_pressure() -> float:
	return 1.81


func _site_data_dir() -> String:
	return "res://data/mantis/"


func _site_laid_file() -> String:
	return "mantis-laid.json"


## Esper's town module with Mantis's systemic venue added on load (mantis/mn_town.gd)
func _make_town() -> RefCounted:
	return MantisTown.new()


func site_title() -> String:
	return "Mantis — the Bowl's second city on its fresh lake"


func site_subtitle() -> String:
	return "Mantis, the oasis city · Resinmonger Estates, the incense village, 7.8 km south-east"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	var v: Dictionary = (town.get("laid") as Dictionary).get("village", {}) if town != null else {}
	var vx: float = float(v.get("x", 5550.0))
	var vz: float = float(v.get("z", 5600.0))
	var vy: float = y.call(vx, vz)
	var parts: Array = v.get("parts", [])
	var ux: float = float((parts[1] as Dictionary)["green"]["x"]) if parts.size() > 1 else vx
	var uz: float = float((parts[1] as Dictionary)["green"]["z"]) if parts.size() > 1 else vz
	return [
		{"label": "The souq (walk)", "walk": true, "walk_pos": Vector3(90, 0, 60), "yaw_deg": -90.0},
		{"label": "The strand and the boats (walk)", "walk": true, "walk_pos": Vector3(-680, 0, 50), "yaw_deg": 90.0},
		{"label": "The walled gardens (walk)", "walk": true, "walk_pos": Vector3(-63, 0, 318), "yaw_deg": 180.0},
		{"label": "Inside the Caravan Gate (walk)", "walk": true, "walk_pos": Vector3(700, 0, -52), "yaw_deg": -95.0},
		{"label": "The town from above the lake", "eye": Vector3(-1250, -840, 420), "target": Vector3(120, y.call(120.0, 80.0), 80)},
		{"label": "The merchant quarter and the gardens", "eye": Vector3(980, -900, 760), "target": Vector3(330, y.call(330.0, 260.0), 260)},
		{"label": "The old town and the lake margin", "eye": Vector3(-150, -930, -520), "target": Vector3(-260, y.call(-260.0, 20.0), 20)},
		{"label": "Resinmonger Estates, the estate village (walk)", "walk": true, "walk_pos": Vector3(vx, 0, vz), "yaw_deg": 60.0},
		{"label": "The estate and its groves from above", "eye": Vector3(vx - 620.0, vy + 300.0, vz + 520.0), "target": Vector3(vx, vy, vz)},
		{"label": "The upper hamlet (walk)", "walk": true, "walk_pos": Vector3(ux, 0, uz), "yaw_deg": -110.0},
		{"label": "In the frankincense groves", "eye": Vector3(vx + 430.0, y.call(vx + 430.0, vz - 260.0) + 3.0, vz - 260.0), "target": Vector3(vx + 520.0, y.call(vx + 520.0, vz - 330.0) + 4.0, vz - 330.0)},
	]


## the monsoon pocket's air: more cloud and haze than the desert floor's
func _setup_sky() -> void:
	super._setup_sky()
	sky.cover = 0.24
	if sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.000036
	sky._constants()
	sky._update()


## stage M1: the works outside the kits (the lake, the springs, the strand); the green ground; no sim yet (M3)
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	if ground.get("mat_ground") != null:
		(ground.get("mat_ground") as ShaderMaterial).set_shader_parameter("verdure", 0.82)
	works_root = Node3D.new()
	works_root.name = "WorksRoot"
	world_root.add_child(works_root)
	works = MantisWorks.new()
	works.build(town, ground, works_root, water_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t0
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


## the green pocket: the woodland, the gardens' figs and the village's groves (mantis/mn_flora.gd, Esper's desert module's
## rocks and exclusion with Mantis's own plants)
func _setup_desert() -> void:
	if _cli_no_desert or not metrics.get("ground_loaded", false) or not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	desert = MantisFlora.new()
	desert.name = "Flora"
	flora_root.add_child(desert)
	desert.setup(self, ground, cam)
	metrics["desert_ms"] = Time.get_ticks_msec() - t0


func _setup_hud() -> void:
	host = MantisHost.new()
	host.name = "MantisHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


## the walker starts in the souq square (Esper's start is its market, at its own frame's origin)
func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(90.0, 60.0)
	super._apply_initial_view()
