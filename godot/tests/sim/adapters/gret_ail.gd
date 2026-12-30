extends "res://tests/sim/adapters/gihon_city.gd"
## Open-world Grēt-Āil (`sgretail0001`, Order of the Azure Dream Head Monastery) adapter for `tests/sim/town_audit.gd`.


func scene_path() -> String:
	return "res://tests/sim/gret_ail_city_scene.tscn"


func label() -> String:
	return "Gret-Ail Azure Dream Island Monastery (Open World)"


func host_checks(off: Callable) -> void:
	if _body(FileAccess.get_file_as_string("res://xanadu/xa_south_sites_mount.gd"), "tick").find("tick_frame") < 0:
		off.call("H1 day fixed", "xa_south_sites_mount.gd does not tick island site sims with the sky's day")
	if FileAccess.get_file_as_string("res://xanadu_open.gd").find("south_sites_mount.call(\"tick\"") < 0:
		off.call("H1 day fixed", "xanadu_open.gd does not tick south_sites_mount in _process")
	var ss := FileAccess.get_file_as_string("res://xanadu/xa_placed_city_sim.gd")
	var sm := _body(ss, "step_minutes")
	if sm.find("_hour_chores(") < 0 or sm.find("_run_due()") < 0 or _body(ss, "_hour_chores").find("_produce_hour") < 0:
		off.call("H2 two clocks", "the city's economy is not stepped by the people's minute")
