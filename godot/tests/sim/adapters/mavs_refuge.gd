extends "res://tests/sim/adapters/girder.gd"
## Mav's Refuge's adapter for the one town audit (tests/sim/town_audit.gd; RECONCILE.md step 1). Girder's layer was forked
## from Mav's (mavs_refuge/mr_sim_layer.gd), and the fields this audit reads have the same names and shapes in both (the
## people, households and pantries, holds with a fixed max_good_kg, market stalls, convoys, the ledger, the seat registry),
## so this reads Mav's through Girder's adapter and overrides only what differs: the scene, Mav's own constants (pace,
## goods), its porters (`canopy_porters`, not `town_porters`), and its money, which has a third pot (`geomancers`, the Yuni
## oil enclave that pays its royalty into the treasury). Read only: it steps the sim by its own step_minutes and switches
## the host's process off (the host steps the sim, the Coterie village and the nomad camp from its _process).
##   & <godot> --headless --path godot --script res://tests/sim/town_audit.gd '--' --town=mavs_refuge --days=2
##
## What differs from Girder in what is read (the rest is as girder.gd's header says):
## - People: the 4,400 citizens (the Coterie village's 400 among them), the 44 named NPCs, the present nomad band members
##   (frozen as loaded: the camp is stepped by the host) and the 20 canopy porters (lift top to the Crown, 4 kg loads).
## - The Coterie village's canoes land fish and dock cargo through signals the village emits from its step_village, which
##   the host calls: with the host off they do not fire during the run.
## - "Lifts": the sim has no lift carrier. metrics.lift_loads_hauled counts porter pickups and convoy deliveries; the 28 kg
##   pallets drawn on the lifts (_refresh_lift_pallets) are visual only and hold no stock.
const MrSim := preload("res://mavs_refuge/mr_sim_layer.gd")


func scene_path() -> String:
	return "res://mavs_refuge.tscn"


func label() -> String:
	return "Mav's Refuge"


## the pace the sim moves its people at: WALK_M_SIM_MIN metres a sim minute (_update_citizen_poses_for_hour's max_step;
## an empty porter walks at it too, a loaded one at PORTER_M_SIM_MIN)
func walk_m_min() -> float:
	return MrSim.WALK_M_SIM_MIN


func _food_goods() -> Array:
	return MrSim.FOOD_GOODS


func _porter_m_min() -> float:
	return MrSim.PORTER_M_SIM_MIN


func _porters() -> Array:
	return sim.get("canopy_porters")


func _porter_role() -> String:
	return "Canopy Hauler"


func _convoy_head(cv: Dictionary) -> Vector2:
	var pose: Dictionary = MrSim._sample_poly(cv["poly"] as PackedVector2Array, cv["cum"] as PackedFloat32Array, float(cv["head_s"]))
	return pose["pos"] as Vector2


## H1: the host ticks the sim with the sky's day, on the one clock's day; H2: the economy's hour is stepped from the
## people's minute (the hourly audits are run from the slice that moves the people)
func host_checks(off: Callable) -> void:
	var src := FileAccess.get_file_as_string("res://mavs_refuge.gd")
	if src.find("sim_layer.step_frame(") < 0 or src.find("sky.day * 1440.0") < 0:
		off.call("H1 day fixed", "mavs_refuge.gd does not tick the sim with the sky's day")
	elif src.find("KGamePace.DAY_REAL_MIN") < 0:
		off.call("H1 day fixed", "mavs_refuge.gd's sky day is not the one clock's (KGamePace.DAY_REAL_MIN)")
	var ss := FileAccess.get_file_as_string("res://mavs_refuge/mr_sim_layer.gd")
	if ss.find("func _tick_slice(") < 0 or ss.find("_hourly_acc_min += dt_m") < 0 or ss.find("_step_hourly_audits(hrs_elapsed)") < 0:
		off.call("H2 two clocks", "the economy is not stepped by the people's minute")


## the residuals get_ledger_report computes, worked here so the sim's metrics are not written (get_ledger_report sets
## metrics.ledger_max_res). Mav's money closes on three pots: treasury, citizens and the geomancers' enclave
func ledger_report() -> Variant:
	var L: Dictionary = sim.get("ledger")
	var mx := 0.0
	for g: Variant in L:
		var r: Dictionary = L[g]
		var want: float = float(r["opening"]) + float(r["produced"]) + float(r["imported"]) - float(r["exported"]) \
			- float(r["consumed"]) - float(r["spoiled"]) - float(r["stolen"])
		mx = maxf(mx, absf(want - float(sim.call("_total_world_stock", str(g)))))
	var m: Dictionary = sim.get("money")
	var m_want: float = float(m["opening"]) + float(m["imported"]) - float(m["exported"]) - float(m["stolen"])
	var m_res: float = m_want - (float(m["treasury"]) + float(m["citizens"]) + float(m["geomancers"]))
	return {"max_abs_residual": mx, "money_residual": m_res}


func holdings() -> Variant:
	var out := {}
	for g: String in MrSim.GOODS:
		out[g] = float(sim.call("_total_world_stock", g))
	return out


func extra_report() -> void:
	super.extra_report()
	var mt: Dictionary = sim.get("metrics")
	var m: Dictionary = sim.get("money")
	print("  Mav's: %d porter pickups + convoy deliveries (metrics.lift_loads_hauled; no lift carrier); canoes %.0f kg fish, %d cargo dockings (the village is host-stepped: off here)" % [
		int(mt.get("lift_loads_hauled", 0)), float(mt.get("canoe_fish_kg", 0.0)), int(mt.get("canoe_cargo_deliveries", 0))])
	print("  money: treasury %.1f, citizens %.1f, geomancers %.1f T; royalty paid %.2f T" % [float(m["treasury"]), float(m["citizens"]),
		float(m["geomancers"]), float(m["royalty_paid"])])
