extends SceneTree
## Headless 2-day (`2,880`-minute) embodied simulation, `0.00000` conservation ledger,
## `off_bed_sleepers == 0`, `box_npcs_vis == 0`, `_reserve_out_sections` cargo, and Yuni royalty gate
## for Godot-Native Mav's Refuge (`res://mavs_refuge.tscn`).

var passes: int = 0
var fails: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== mavs_refuge_sim_test ===")
	var mr: Node3D = (load("res://mavs_refuge.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(mr)
	mr.set_process(false)
	mr.set_physics_process(false)
	await process_frame

	var sim: MavsRefugeSimLayer = mr.get("sim_layer")
	ok("Sim layer initialized with 4,000 Confederacy citizens & 36 named leaders",
		sim != null and int(sim.metrics["population"]) == 4000 and int(sim.metrics["named_npcs"]) == 36,
		"pop=%d named=%d" % [int(sim.metrics["population"]), int(sim.metrics["named_npcs"])])
	ok("Zero box placeholder NPCs (box_npcs_vis == 0)", int(sim.metrics["box_npcs_vis"]) == 0)

	var r0: Dictionary = sim.get_ledger_report()
	ok("Initial double-entry conservation residual == 0.00000",
		float(r0["max_residual"]) < 1e-4, "res=%.6f" % float(r0["max_residual"]))

	# Advance from 10:12 Day 0 -> 02:12 Day 1 (960 min) to verify nighttime bed assignment!
	sim.step_minutes(960.0)
	var night_bad: int = sim.off_bed_sleepers()
	ok("Nighttime (02:12) off_bed_sleepers == 0", night_bad == 0, "off_bed=%d" % night_bad)

	# Advance -> 12:12 Day 1 (600 min) to verify night-shift midday sleepers + full workday!
	sim.step_minutes(600.0)
	var noon_bad: int = sim.off_bed_sleepers()
	ok("Midday (12:12) night-watch shift off_bed_sleepers == 0", noon_bad == 0, "off_bed=%d" % noon_bad)

	# Complete 2 full days (total 2,880 simulated minutes) + exercise player market barter!
	sim.step_minutes(1320.0)
	var barter: Dictionary = sim.player_buy_from_market("lamp_oil", 2.0)
	ok("Player market barter applies 20% Yuni Concession lamp-oil discount (2.40 T for 2 kg)",
		bool(barter.get("ok", false)) and absf(float(barter.get("cost_talents", 0.0)) - 2.40) < 0.01,
		str(barter))

	# Step visual convoys & crowd pool once near Mav's Crown to verify embodiment & headway
	var cr: Dictionary = (mr.get("layout") as MavsRefugeLayout).crown_plat
	sim.step_frame(0.1, sim.clock_min, Vector3(float(cr["x"]), float(cr["y"]), float(cr["z"])))

	var m: Dictionary = sim.metrics
	ok("Workshops & bough-farms produced goods over 2 days",
		float(m["produced_kg"]) > 100.0, "produced_kg=%.1f" % float(m["produced_kg"]))
	ok("Low-g 2/3 appetite citizens ate meals & bought market provisions",
		int(m["meals_eaten"]) >= 1500 and int(m["market_sales"]) >= 1500,
		"meals=%d sales=%d" % [int(m["meals_eaten"]), int(m["market_sales"])])
	ok("End-to-end vertical logistics hauled cargo (convoys -> Baobab lifts -> canopy porters)",
		int(m["convoy_deliveries"]) > 0 and int(m["lift_loads_hauled"]) > 0 and int(m["porter_deliveries"]) > 0,
		"convoys=%d lifts=%d porters=%d" % [int(m["convoy_deliveries"]), int(m["lift_loads_hauled"]), int(m["porter_deliveries"])])
	ok("Yuni Geomancer Enclave remitted 10% lamp-oil royalty to Confederacy treasury",
		float(sim.money["royalty_paid"]) > 0.1, "royalty=%.3f T" % float(sim.money["royalty_paid"]))
	ok("Zero workshop hold overflows (_reserve_out_sections respected) & convoy sep >= 4.8 m",
		int(m["cargo_overflow"]) == 0 and float(m["min_veh_sep"]) >= 4.8,
		"overflow=%d min_sep=%.2f m" % [int(m["cargo_overflow"]), float(m["min_veh_sep"])])

	var r_end: Dictionary = sim.get_ledger_report()
	ok("Post-2-day double-entry conservation ledger residual == 0.00000 (< 1e-4)",
		float(r_end["max_residual"]) < 1e-4 and float(r_end["money_residual"]) < 1e-4,
		"max_res=%.6f money_res=%.6f" % [float(r_end["max_residual"]), float(r_end["money_residual"])])

	print("=== mavs_refuge_sim_test: %d passed, %d failed ===" % [passes, fails])
	mr.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)
