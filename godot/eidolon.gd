extends "res://esper.gd"
## Eidolon, the Legion's town round the refurbished Arckibuz on the Bowl's NW plateau (settlements/eidolon/PLAN.md). Esper's
## scene (esper.gd) on Eidolon's site: the sky at the Citadel's pin and air (2,119 m), Esper's ground on godot/data/eidolon
## (ground.json and its grids: the town's pad, the Citadel's pit, the sunken highway trench), Eidolon's town module
## (eidolon/eid_town.gd: Esper's, in the three vassal kits and the Tents kit) on eidolon-laid.json (the walled town of 6,200 on
## core/city, its Talia curtain, the Godsgate faubourg of 1,300 on core/camp), and the Citadel and the garrison
## (eidolon/eid_citadel.gd: arckibuz.glb seated in its pit, the walkers and vehicles parked). The frame is the Citadel's own,
## turned 24 deg from the map's (ground.json yaw_deg: the sky's sun is the map's, the town is not turned here). No sim layer
## (the GX wave's brief). Same CLI and --shot-batch as Esper's.
const EidCitadel := preload("res://eidolon/eid_citadel.gd")
const EidHost := preload("res://eidolon/eid_host.gd")
const EidTown := preload("res://eidolon/eid_town.gd")

var works: RefCounted = null
var works_root: Node3D = null


func _settlement_polity_id() -> String:
	return "eidolon"


func _site_px() -> Vector2:
	return Vector2(1016.0, 1058.0)


func _site_pressure() -> float:
	return 1.23


func _site_data_dir() -> String:
	return "res://data/eidolon/"


func _site_laid_file() -> String:
	return "eidolon-laid.json"


func _make_town() -> RefCounted:
	return EidTown.new()


func site_title() -> String:
	return "Eidolon — the Legion's town round the Citadel"


func site_subtitle() -> String:
	return "Eidolon, the walled town · the Citadel in its pit · the King's Trench · the Godsgate faubourg"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "Inside the Godsgate (walk)", "walk": true, "walk_pos": Vector3(154, 0, 470), "yaw_deg": 0.0},
		{"label": "The King's Trench beside the Citadel (walk)", "walk": true, "walk_pos": Vector3(154, 0, 60), "yaw_deg": 0.0},
		{"label": "The caravanserai ward (walk)", "walk": true, "walk_pos": Vector3(390, 0, -60), "yaw_deg": 90.0},
		{"label": "Before the Praetorium (walk)", "walk": true, "walk_pos": Vector3(-320, 0, -12), "yaw_deg": -90.0},
		{"label": "The town and the Citadel from the south", "eye": Vector3(300, 2240, 1100), "target": Vector3(0, y.call(0.0, 0.0), 0)},
		{"label": "The Forgemasters and the mech paddock", "eye": Vector3(-750, 2190, -60), "target": Vector3(-420, y.call(-420.0, 0.0), 0)},
		{"label": "The Godsgate faubourg", "eye": Vector3(500, 2170, 1050), "target": Vector3(154, y.call(154.0, 760.0), 760)},
	]


## no sim layer: the Citadel and the garrison
func _setup_sim() -> void:
	if not metrics.get("town_loaded", false):
		return
	var t0 := Time.get_ticks_msec()
	# the cool upland's ground (Cfa, 847 mm): greener than the Bowl's desert floor
	if ground.get("mat_ground") != null:
		(ground.get("mat_ground") as ShaderMaterial).set_shader_parameter("verdure", 0.6)
	works_root = Node3D.new()
	works_root.name = "CitadelRoot"
	world_root.add_child(works_root)
	works = EidCitadel.new()
	works.build(town, ground, works_root)
	metrics["works_ms"] = Time.get_ticks_msec() - t0
	for k: String in (works.get("stats") as Dictionary).keys():
		stats["works_" + k] = works.get("stats")[k]


func _setup_hud() -> void:
	host = EidHost.new()
	host.name = "EidolonHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(154.0, 470.0)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(0.0)
	_open_past_eclipse()
	super._apply_initial_view()
