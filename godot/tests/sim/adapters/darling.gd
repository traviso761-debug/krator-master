extends "res://tests/sim/adapters/gihon_city.gd"
## Open-world Darling (`kf-darling`, SE Basins / Kyrene's Fall) adapter for `tests/sim/town_audit.gd` (`--town=darling`).
## Reads `kyrene_fall/kf_darling_sim.gd` mounted in `se_basins_open.tscn` (`sb_kyrene_host.gd`).


func scene_path() -> String:
	return "res://tests/sim/darling_city_scene.tscn"


func label() -> String:
	return "Darling Scrap Town (SE Basins Open World)"


func host_checks(off: Callable) -> void:
	if _body(FileAccess.get_file_as_string("res://se_basins/sb_kyrene_host.gd"), "tick_sim").find("tick_frame") < 0:
		off.call("H1 day fixed", "sb_kyrene_host.gd does not tick Darling's sim with the sky's day")
	if FileAccess.get_file_as_string("res://se_basins_open.gd").find("tick_sim") < 0:
		off.call("H1 day fixed", "se_basins_open.gd does not tick Darling's sim in _process")
	var ss := FileAccess.get_file_as_string("res://xanadu/xa_placed_city_sim.gd")
	var sm := _body(ss, "step_minutes")
	if sm.find("_hour_chores(") < 0 or sm.find("_run_due()") < 0 or _body(ss, "_hour_chores").find("_produce_hour") < 0:
		off.call("H2 two clocks", "the town's economy is not stepped by the people's minute")


func extra_report() -> void:
	super.extra_report()
	if sim != null and sim.has_method("food_self_sufficiency_report"):
		var fs: Dictionary = sim.call("food_self_sufficiency_report")
		print("  darling hulk food self-sufficiency: %.1f kg grown locally / %.1f kg eaten (%.1f%%)" % [
			float(fs.get("local_food_grown_kg", 0.0)),
			float(fs.get("total_food_consumed_kg", 0.0)),
			100.0 * float(fs.get("local_share", 0.0)),
		])
