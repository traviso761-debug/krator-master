extends "res://esper.gd"
## W5, the Winda Riba oasis ("Wadi Winda", a working name: the owner has not ruled it), a Dasri farming village of 450 in Iziz
## land (settlements/wadi-winda/PLAN.md). Esper's scene (esper.gd) on W5's site: the sky at the well-head's px and its air, Esper's
## ground on godot/data/wadi-winda (the river and its floodplain, the terrace, the leat and its banks; the river and the leat
## drawn as Esper's stream ribbons), W5's town module (wadi_winda/ww_town.gd) on wadi-winda-laid.json (core/hamlet's village,
## the garden beds). No sim layer (the GX wave's brief).
const WwHost := preload("res://wadi_winda/ww_host.gd")
const WwTown := preload("res://wadi_winda/ww_town.gd")


func _settlement_polity_id() -> String:
	return "wadi-winda"


func _site_px() -> Vector2:
	return Vector2(1176.06, 1039.69)


func _site_pressure() -> float:
	return 1.57   # the Bowl's air at 165 m (Jabal 1.85 atm at -1,162 m, Ruinsgate 1.29 at 1,716: a scale height of 8 km)


func _site_data_dir() -> String:
	return "res://data/wadi-winda/"


func _site_laid_file() -> String:
	return "wadi-winda-laid.json"


func _make_town() -> RefCounted:
	return WwTown.new()


func site_title() -> String:
	return "Wadi Winda — the Winda Riba oasis"


func site_subtitle() -> String:
	return "the Dasri village on its terrace · the date gardens · the leat · the Winda Riba"


func site_pois() -> Array:
	var y := func(x: float, z: float) -> float: return height_at(x, z)
	return [
		{"label": "The village green (walk)", "walk": true, "walk_pos": Vector3(10, 0, 10), "yaw_deg": 0.0},
		{"label": "In the date gardens (walk)", "walk": true, "walk_pos": Vector3(-180, 0, 130), "yaw_deg": 45.0},
		{"label": "The oasis from the river", "eye": Vector3(-420, 185, 420), "target": Vector3(0, y.call(0.0, 0.0) + 6.0, 0)},
		{"label": "The village and its gardens from above", "eye": Vector3(260, 300, -260), "target": Vector3(-100, y.call(-100.0, 80.0), 80)},
	]


## no sim layer
func _setup_sim() -> void:
	pass


func _setup_hud() -> void:
	host = WwHost.new()
	host.name = "WadiWindaHost"
	add_child(host)
	host.setup(self)
	host.set_chrome(not _cli_hide_ui)


func _apply_initial_view() -> void:
	if _cli_walk.x == INF:
		_cli_walk = Vector2(10.0, 10.0)
		if _cli_yaw == INF:
			_cli_yaw = deg_to_rad(0.0)
	_open_past_eclipse()
	super._apply_initial_view()
