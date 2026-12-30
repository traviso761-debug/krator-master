extends "res://tests/sim/adapters/gihon_city.gd"
## Open-world Guari (`guari`, Capital of the Principality of Tiguantin on the Eastern Highlands Puna)
## adapter for `tests/sim/town_audit.gd` (`--town=guari`), mounted in `ehighlands.tscn` (`ehighlands_open.gd`).


func scene_path() -> String:
	return "res://tests/sim/guari_city_scene.tscn"


func label() -> String:
	return "Guari Capital (Eastern Highlands Open World)"


func host_checks(off: Callable) -> void:
	if FileAccess.get_file_as_string("res://ehighlands_open.gd").find("_setup_sim") < 0:
		off.call("H1 day fixed", "ehighlands_open.gd does not initialize Guari's sim in _ready")
	if _body(FileAccess.get_file_as_string("res://esper.gd"), "_process").find("sim.tick_frame") < 0:
		off.call("H1 day fixed", "esper.gd base host does not tick Guari's sim with sky.day and sky.hour")
	var ss := FileAccess.get_file_as_string("res://xanadu/xa_placed_city_sim.gd")
	var sm := _body(ss, "step_minutes")
	if sm.find("_hour_chores(") < 0 or sm.find("_run_due()") < 0 or _body(ss, "_hour_chores").find("_produce_hour") < 0:
		off.call("H2 two clocks", "the city's economy is not stepped by the people's minute")
