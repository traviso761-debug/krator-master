extends "res://tests/sim/adapters/gihon_city.gd"
## Open-world Komodo (`spnqhezhiw`, East Coil Lizardman Tin Placers & Eastern Terminal Sea Weirs) adapter
## for `tests/sim/town_audit.gd` (`--town=komodo`), mounted in `xanadu_open.tscn --drawn`.


func scene_path() -> String:
	return "res://tests/sim/komodo_city_scene.tscn"


func label() -> String:
	return "Komodo Spiral-Town (Open World)"


func host_checks(off: Callable) -> void:
	if _body(FileAccess.get_file_as_string("res://xanadu/xa_lizard_town_mount.gd"), "tick").find("tick_frame") < 0:
		off.call("H1 day fixed", "xa_lizard_town_mount.gd does not tick Komodo's sim with the sky's day")
	if FileAccess.get_file_as_string("res://xanadu_open.gd").find("komodo_mount.call(\"tick\"") < 0:
		off.call("H1 day fixed", "xanadu_open.gd does not tick komodo_mount in _process")
	var ss := FileAccess.get_file_as_string("res://xanadu/xa_placed_city_sim.gd")
	var sm := _body(ss, "step_minutes")
	if sm.find("_hour_chores(") < 0 or sm.find("_run_due()") < 0 or _body(ss, "_hour_chores").find("_produce_hour") < 0:
		off.call("H2 two clocks", "the city's economy is not stepped by the people's minute")
