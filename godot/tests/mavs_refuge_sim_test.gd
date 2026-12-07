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
	ok("Sim layer initialized with 4,400 Confederacy citizens & 44 named leaders/envoys",
		sim != null and int(sim.metrics["population"]) == MavsRefugeSimLayer.POPULATION_TARGET
		and int(sim.metrics["population"]) == 4400 and int(sim.metrics["named_npcs"]) == 44,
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
	# Lamp oil is priced at the 20% Yuni Concession discount (1.50 -> 1.20 T/kg) and then scaled by the same
	# 72h-EMA scarcity multiplier as every good (and a 1.06 bad-news bias when one is fresh), so 2 kg costs
	# 2.40 T only at equilibrium stock. Rebuild the expected discounted price from the sim's own stock figures.
	var oil_tgt: float = maxf(20.0, float(sim.target_stock.get("lamp_oil", 100.0)))
	var oil_ema: float = maxf(10.0, float(sim.stock_ema_72h.get("lamp_oil", oil_tgt)))
	var oil_scarcity: float = clampf(pow(oil_tgt / oil_ema, 0.55), 0.70, 1.65)
	var oil_disc_base: float = float(MavsRefugeSimLayer.BASE_PRICES["lamp_oil"]) * 0.80
	var barter: Dictionary = sim.player_buy_from_market("lamp_oil", 2.0)
	var oil_unit: float = float(barter.get("unit_price", 0.0))
	var oil_disc_ok := false
	for bias: float in [1.0, 1.06]:
		if absf(oil_unit - snappedf(oil_disc_base * oil_scarcity * bias, 0.01)) < 0.011:
			oil_disc_ok = true
	ok("Player market barter applies 20%% Yuni Concession lamp-oil discount (1.20 T/kg x %.3f scarcity)" % oil_scarcity,
		bool(barter.get("ok", false)) and oil_disc_ok
		and absf(float(barter.get("cost_talents", 0.0)) - snappedf(2.0 * oil_unit, 0.01)) < 0.001,
		str(barter))

	# Step visual convoys & crowd pool across multiple frames at Mav's Crown Market to verify sticky non-teleporting slots!
	if sim.crowd != null and sim.crowd.has_method("flush_spawns"):
		sim.crowd.flush_spawns()
	var cr: Dictionary = (mr.get("layout") as MavsRefugeLayout).crown_plat
	var market_view := Vector3(float(cr["x"]) + float(cr["rt"]) + 12.0, float(cr["y"]) + 3.0, float(cr["z"]) + 6.0)
	sim.step_frame(0.70, sim.clock_min, market_view)
	var first_ids: Dictionary = {}
	for sk0: Variant in sim._slot_bindings.keys():
		var bv0: Dictionary = sim._slot_bindings[sk0]
		first_ids[sk0] = str((bv0["src"] as Dictionary)["id"]) if bv0.has("src") else str(bv0.get("id", ""))
	var slot_swaps: int = 0
	for _fi: int in range(8):
		sim.step_minutes(0.15)
		sim.step_frame(0.70, sim.clock_min, market_view + Vector3(0.8 * float(_fi), 0.0, -0.5 * float(_fi)))
		for sk: Variant in first_ids.keys():
			if sim._slot_bindings.has(sk):
				var bv: Dictionary = sim._slot_bindings[sk]
				var cur_id: String = str((bv["src"] as Dictionary)["id"]) if bv.has("src") else str(bv.get("id", ""))
				if cur_id != str(first_ids[sk]):
					slot_swaps += 1
	ok("Sticky hysteresis crowd pool prevents citizen outfit/position teleportation at Crown Market",
		first_ids.size() >= 8 and slot_swaps == 0,
		"bound=%d swaps=%d" % [first_ids.size(), slot_swaps])

	# Exercise Nomadic Band Campground arrival/pitching, wholesale trade & all 3 diplomatic actions!
	var ncamp: MavsRefugeNomadCamp = mr.get("nomad_camp")
	ncamp.step_camp_sim(180.0)
	var pitched_idx: int = -1
	for si: int in range(ncamp.slots.size()):
		if str((ncamp.slots[si] as Dictionary).get("state", "")) == "pitched":
			pitched_idx = si
			break
	var tr_res: Dictionary = ncamp.trade_with_slot(pitched_idx) if pitched_idx >= 0 else {}
	var dip_compact: Dictionary = ncamp.sign_diplomatic_compact(pitched_idx) if pitched_idx >= 0 else {}
	var dip_feast: Dictionary = ncamp.sponsor_clan_moot_feast()
	var other_pitched: int = -1
	for si2: int in range(ncamp.slots.size()):
		if si2 != pitched_idx and str((ncamp.slots[si2] as Dictionary).get("state", "")) == "pitched":
			other_pitched = si2
			break
	var dip_expel: Dictionary = ncamp.levy_toll_and_expel(other_pitched) if other_pitched >= 0 else {"ok": true}
	ok("Nomadic Campground bands pitch pavilions, trade cargo & execute diplomatic compacts/feasts/tolls",
		pitched_idx >= 0 and bool(tr_res.get("ok", false)) and bool(dip_compact.get("ok", false)) and bool(dip_feast.get("ok", false)) and bool(dip_expel.get("ok", false)),
		"pitched=%d trade=%s" % [pitched_idx, str(tr_res.get("good", ""))])

	var m: Dictionary = sim.metrics
	ok("Workshops & bough-farms produced goods over 2 days",
		float(m["produced_kg"]) > 100.0, "produced_kg=%.1f" % float(m["produced_kg"]))
	# Since the household overhaul a market sale is one 1.2 kg pantry restock for a ~4-kin household, not one meal,
	# so sales are counted against households rather than against the 1,500-meal floor.
	ok("Low-g 2/3 appetite citizens ate meals & households restocked pantries from market provisions",
		int(m["meals_eaten"]) >= 1500 and int(m["households"]) > 0 and int(m["market_sales"]) >= int(m["households"]) / 2,
		"meals=%d sales=%d households=%d" % [int(m["meals_eaten"]), int(m["market_sales"]), int(m["households"])])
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
