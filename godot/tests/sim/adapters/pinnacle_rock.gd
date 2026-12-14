extends "res://tests/sim/adapters/girder.gd"
## Pinnacle Rock's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). Pinnacle's sim
## (pinnacle_rock/pr_sim_layer.gd) subclasses Girder's layer and changes only who lives there (its census and households),
## and its host (pinnacle_rock.gd) extends girder.gd and keeps Girder's _process, so Girder's adapter reads it as it is.
## Read only: nothing in the sim changes.
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=pinnacle_rock --days=2


func scene_path() -> String:
	return "res://pinnacle_rock.tscn"


func label() -> String:
	return "Pinnacle Rock"


## H1 and H2 as Girder's, and the host and layer still on Girder's (the clock and the hourly step are inherited)
func host_checks(off: Callable) -> void:
	super.host_checks(off)
	if not FileAccess.get_file_as_string("res://pinnacle_rock.gd").begins_with("extends \"res://girder.gd\""):
		off.call("H1 day fixed", "pinnacle_rock.gd no longer takes Girder's clock (it does not extend girder.gd)")
	var ps := FileAccess.get_file_as_string("res://pinnacle_rock/pr_sim_layer.gd")
	if not ps.begins_with("extends \"res://girder/gi_sim_layer.gd\"") or ps.find("func _tick_slice(") >= 0:
		off.call("H2 two clocks", "pr_sim_layer.gd steps its own slices, not Girder's minute and hour")
