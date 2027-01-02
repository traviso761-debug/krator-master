extends SceneTree
## OPEN-WORLD ROYAL XANADU EREHWON: FULL CITADEL + SPRINKLED GARDENS + [E] DRESSED SHOP SIGNS +
## LIVING SIMULATION CONTAINERS / SAFES / COOKING / WELLS / SEATING / SLEEPING + DUAL SIMS TEST
## (`godot/tests/xanadu_erehwon_citadel_harbour_test.gd`)
##
## Run via lane lock:
##   py -3 tools/harness.py lock --desc "gemini fold/main-2026-12-31: royal xanadu living interiors & dual sim test" --lane auto --stall 12 -- godot --headless --path godot -s res://tests/xanadu_erehwon_citadel_harbour_test.gd -- --drawn --no-gi

const CdPlace := preload("res://citadel/cd_place.gd")
const BdPlan := preload("res://bay_dome/bd_plan.gd")
const ThPlan := preload("res://two_horns/th_plan.gd")
const XaErehwonHarbour := preload("res://xanadu/xa_erehwon_harbour.gd")
const XaModularInteriors := preload("res://xanadu/xa_modular_interiors.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KLock := preload("res://krator/interact/klock.gd")

var passed := 0
var failed := 0


func ok(label: String, cond: bool, detail: Variant = "") -> void:
	if cond:
		passed += 1
		print("  PASS  ", label, ("  [" + str(detail) + "]") if str(detail) != "" else "")
	else:
		failed += 1
		print("  FAIL  ", label, ("  [" + str(detail) + "]") if str(detail) != "" else "")


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_test_zoning_and_hollow_colliders()
	await _test_open_world_royal_xanadu_and_living_interiors()
	print("xanadu_erehwon_citadel_harbour_test: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


func _test_zoning_and_hollow_colliders() -> void:
	ok("CdPlace.on() is enabled by default without --citadel flag", CdPlace.on())
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/erehwon-city/town-laid.json"))
	var trimmed := XaErehwonHarbour.augment_erehwon_laid(BdPlan.trim_erehwon_laid(ThPlan.trim_erehwon_laid(CdPlace.trim(raw))))

	var bldgs: Array = (trimmed["lots"] as Array).filter(func(L: Dictionary) -> bool: return not bool(L.get("garden", false)))
	var gardens: Array = (trimmed["lots"] as Array).filter(func(L: Dictionary) -> bool: return bool(L.get("garden", false)))
	var ways: Array = trimmed["ways"]

	var leftover_standins := bldgs.filter(func(L: Dictionary) -> bool:
		return str(L.get("key", "")) in ["xa_cit_palace", "xa_pleasure_dome", "xa_pleasure_dome_bay"] or str(L.get("id", "")) in ["er:lm:1042", "er:lm:1043", "er:lm:1044", "er:lm:1045", "er:lm:1088"])
	ok("old Citadel & Bay Islet stand-in lots are completely trimmed", leftover_standins.is_empty(), leftover_standins.size())
	var dup_barge := (trimmed["boats"] as Array).filter(func(b: Dictionary) -> bool: return str(b.get("id", "")) == "er:boat:royal")
	ok("duplicate Bay Islet er:boat:royal stand-in boat is trimmed", dup_barge.is_empty())
	ok("Grand Imperial Harbour injects 10 berthed lake vessels + pier ways", (trimmed["boats"] as Array).size() == (raw["boats"] as Array).size() - 1 + 10, (trimmed["boats"] as Array).size())
	ok("sprinkled pocket gardens are preserved across city wards", gardens.size() >= 300, gardens.size())

	var cats := {}
	var shop_specs := {}
	var work_specs := {}
	var tav_specs := {}
	var res_specs := {}
	for L: Dictionary in bldgs:
		var r := XaModularInteriors.classify_lot(L, ways)
		var c := str(r["category"])
		var sp := str(r["specialty"])
		cats[c] = int(cats.get(c, 0)) + 1
		if c in ["shophouse", "bazaar"]:
			shop_specs[sp] = true
		elif c == "workshop":
			work_specs[sp] = true
		elif c == "tavern":
			tav_specs[sp] = true
		elif c == "residential":
			res_specs[sp] = true

	var n_tot := float(bldgs.size())
	var res_pct := 100.0 * float(cats.get("residential", 0)) / n_tot
	var shop_pct := 100.0 * float(int(cats.get("shophouse", 0)) + int(cats.get("bazaar", 0))) / n_tot
	ok("urban zoning keeps ~60-74% purely residential buildings", res_pct >= 58.0 and res_pct <= 75.0, "%.1f%% (%d/%d)" % [res_pct, int(cats.get("residential", 0)), bldgs.size()])
	ok("urban zoning places ~12-22% street-front shophouses & bazaars", shop_pct >= 11.5 and shop_pct <= 23.0, "%.1f%%" % shop_pct)
	ok("diverse procedural specialties across shops, workshops, taverns & households",
		shop_specs.size() >= 10 and work_specs.size() >= 7 and tav_specs.size() >= 4 and res_specs.size() >= 8,
		"shops=%d works=%d taverns=%d res_personas=%d" % [shop_specs.size(), work_specs.size(), tav_specs.size(), res_specs.size()])


func _test_open_world_royal_xanadu_and_living_interiors() -> void:
	if OS.get_cmdline_user_args().has("--skip-open-mount"):
		return
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("res://data/xanadu-drawn")):
		print("  SKIP  drawn open-world terrain not present on this machine")
		return

	var world: Node = (load("res://xanadu_open.tscn") as PackedScene).instantiate()
	root.add_child(world)
	await process_frame
	await process_frame

	var em: RefCounted = world.get("erehwon_mount")
	var cm: RefCounted = world.get("citadel_mount")
	ok("xanadu_open initializes both erehwon_mount and citadel_mount by default", em != null and cm != null)
	if em == null or cm == null:
		world.queue_free()
		return

	# Wait for background open-world workers (e.g. xa_flora library read) before main-thread mesh builds in headless RendererDummy:
	var KW := preload("res://krator/kworkers.gd")
	var fl: Object = world.get("flora")
	if fl != null:
		var t_fl0 := Time.get_ticks_msec()
		while int(fl.get("_lib_task")) >= 0 and Time.get_ticks_msec() - t_fl0 < 90000:
			var cur_tid := int(fl.get("_lib_task"))
			if cur_tid < 0 or WorkerThreadPool.is_task_completed(cur_tid):
				break
			RenderingServer.force_sync()
			await process_frame
	KW.settle_headless()

	# 1a. Benchmark Phase 1 Superficial Load-In (`RoyalXanaduExteriors` + `ImperialHarbour` + `Port` + `Ways/Alph/Lamps`):
	var t_sup := Time.get_ticks_msec()
	em.call("mount_superficial_now")
	var sup_wall_ms := Time.get_ticks_msec() - t_sup
	var sup_node: Node3D = em.get("node")
	ok("Phase 1 Superficial Royal Xanadu city stands on screen in <= 8.0 s before Phase 2 detail interiors run",
		sup_node != null and sup_node.get_node_or_null("RoyalXanaduExteriors") != null and not bool(em.get("detail_ready")) and sup_wall_ms <= 8000,
		"phase1_superficial=%d ms" % sup_wall_ms)

	# 1b. Complete Phase 2 Detail + Living Interiors + Landmarks + PlacedErehwonSim (`mount_now()`):
	var t_em := Time.get_ticks_msec()
	em.call("mount_now")
	var em_ms := sup_wall_ms + (Time.get_ticks_msec() - t_em)
	var city_nd: Node3D = em.get("node")
	var em_stats: Dictionary = em.get("stats")
	var town_stats: Dictionary = em_stats.get("town", {})
	var sup_ms := int(em_stats.get("superficial_ms", town_stats.get("superficial_ms", sup_wall_ms)))
	var ext_ms := int((town_stats.get("laps", {}) as Dictionary).get("exteriors", 0))
	ok("Erehwon City completes Phase 2 living interiors, gardens, landmarks & sim cleanly",
		city_nd != null and bool(em.get("detail_ready")) and em.get("sim") != null,
		"total=%d ms phase1=%d ms exteriors=%d ms" % [em_ms, sup_ms, ext_ms])
	ok("Royal Xanadu Tier-0 exterior shells build in under 3.0 s", ext_ms > 0 and ext_ms <= 3000, "exteriors=%d ms" % ext_ms)

	var rx_ext: Node3D = city_nd.get_node_or_null("RoyalXanaduExteriors") if city_nd != null else null
	var rx_gdn: Node3D = city_nd.get_node_or_null("RoyalXanaduGardens") if city_nd != null else null
	var rx_int: Node3D = city_nd.get_node_or_null("RxInteriorShells") if city_nd != null else null
	var rx_col: Node3D = city_nd.get_node_or_null("RxBuildingColliders") if city_nd != null else null
	var rx_sgn: Node3D = city_nd.get_node_or_null("RxShopSigns") if city_nd != null else null
	var rx_frn: Node3D = city_nd.get_node_or_null("RxFurniture") if city_nd != null else null
	var rx_lw: Node3D = city_nd.get_node_or_null("RxLivingWorld") if city_nd != null else null
	var bd_nd: Node3D = em.get("bay_dome")
	var th_nd: Node3D = em.get("two_horns_hq")
	var hb_nd: Node3D = city_nd.get_node_or_null("ImperialHarbour") if city_nd != null else null

	ok("Royal Xanadu exteriors, sprinkled gardens & doorway-gapped colliders are mounted",
		rx_ext != null and rx_gdn != null and rx_col != null and rx_col.get_child_count() >= 10)
	ok("RxInteriorShells are built and tagged as Tier 1 ('in') for exterior-first streaming",
		rx_int != null and str(rx_int.get_meta("krator_indoor_part", "")) == "in" and rx_int.get_child_count() >= 10)
	ok("Dressed street-level shops mount >= 300 [E]-readable canonical script signs & 3D emblems",
		rx_sgn != null and (rx_sgn.get("signs") as Array).size() >= 300,
		(rx_sgn.get("signs") as Array).size() if rx_sgn != null else 0)
	ok("RxFurniture & RxLivingWorld mount rich custom 1K PBR interiors & interactables",
		rx_frn != null and rx_lw != null and (rx_lw.get("entries") as Array).size() >= 3000,
		(rx_lw.get("entries") as Array).size() if rx_lw != null else 0)
	ok("Pleasure Dome of the Bay (5 zones) & Two-Horns Fondaco (8 zones) & Grand Imperial Harbour remain mounted",
		bd_nd != null and int((bd_nd.get("stats") as Dictionary).get("zones", 0)) == 5
		and th_nd != null and int((th_nd.get("stats") as Dictionary).get("zones", 0)) == 8
		and hb_nd != null)

	# Verify `_strip` puts RxInteriorShells after Tier 0 exteriors (`ex_end`)!
	var dummy := Node3D.new()
	var ex_mi := MeshInstance3D.new(); ex_mi.name = "ExteriorWall"; dummy.add_child(ex_mi)
	var in_sh := Node3D.new(); in_sh.name = "RxInteriorShells"; in_sh.set_meta("krator_indoor_part", "in")
	var in_mi := MeshInstance3D.new(); in_mi.name = "Int_plaster"; in_mi.set_meta("krator_indoor_part", "in"); in_sh.add_child(in_mi)
	dummy.add_child(in_sh)
	var q_test: Array = []
	var ex_end := XsLakeTownsMount._strip(dummy, q_test)
	ok("Tiered load order keeps RxInteriorShells in Tier 1 strictly after Tier 0 exteriors", ex_end == 1 and q_test.size() >= 2)
	for pair_q: Array in q_test:
		if is_instance_valid(pair_q[1]):
			(pair_q[1] as Node).free()
	dummy.free()

	# 2. Mount Full Citadel & verify Dual Sims (`PlacedErehwonSim` + Citadel 333-citizen sim)!
	cm.call("mount_now")
	var cd_host: Node3D = cm.get("node")
	await physics_frame
	await process_frame
	cm.call("update", (world.get("cam") as Camera3D).global_position)
	ok("Full Citadel mounts cleanly onto xanadu_open alongside Royal Xanadu City",
		cd_host != null and bool(cd_host.get("stands")) and cd_host.visible,
		"zones=%d" % ((cd_host.get("zones") as Dictionary).size() if cd_host != null else 0))

	var er_sim: Node3D = em.get("sim")
	var cd_sim: Node = cd_host.get("sim") if cd_host != null else null
	ok("Both PlacedErehwonSim (~15k citizens) and Citadel household sim (333 citizens) are active",
		er_sim != null and cd_sim != null,
		"erehwon_pop=%d citadel_pop=%d" % [(er_sim.get("citizens") as Array).size() if er_sim != null else 0, (cd_sim.get("citizens") as Array).size() if cd_sim != null else 0])

	# 3. Verify Living World Simulation-Backed Containers, Thief-Stopping Safes, Hearth Cooking, Wells, Seats & Beds!
	if rx_lw != null and er_sim != null:
		er_sim.call("step_minutes", 10.0)
		var lw_entries: Array = rx_lw.get("entries")
		var pantry_idx := -1
		var wardrobe_idx := -1
		var stock_idx := -1
		var safe_idx := -1
		var hearth_idx := -1
		var well_idx := -1
		var seat_idx := -1
		var bed_idx := -1

		for i in range(lw_entries.size()):
			var e: Dictionary = lw_entries[i]
			var k := str(e.get("kind", ""))
			var sub := str(e.get("sub_role", ""))
			var lid := str(e.get("lot_id", ""))
			if k == "container" and sub == "pantry" and pantry_idx < 0:
				var hh_p: Dictionary = rx_lw.call("_household_for_lot", er_sim, lid)
				if not hh_p.is_empty() and float((hh_p.get("pantry", {}) as Dictionary).get("grain", 0.0)) >= 2.0:
					pantry_idx = i
			elif k == "container" and sub == "wardrobe" and wardrobe_idx < 0:
				var hh_w: Dictionary = rx_lw.call("_household_for_lot", er_sim, lid)
				if not hh_w.is_empty() and not (hh_w.get("members", []) as Array).is_empty():
					wardrobe_idx = i
			elif k == "container" and sub == "stock" and stock_idx < 0:
				var ps: Dictionary = (er_sim.get("places") as Dictionary).get(lid, {})
				var st_d: Dictionary = ps.get("stock", {})
				for gk_s: Variant in st_d.keys():
					if not (str(gk_s) in ["gold", "saffron", "brocade", "silk"]) and float(st_d[gk_s]) >= 2.0:
						stock_idx = i
						break
			elif k == "safe" and safe_idx < 0 and str(e.get("role", "")) != "residential":
				var ps2: Dictionary = (er_sim.get("places") as Dictionary).get(lid, {})
				if float(ps2.get("cash", 0.0)) >= 15.0:
					safe_idx = i
			elif k == "hearth" and hearth_idx < 0:
				hearth_idx = i
			elif k == "well" and well_idx < 0:
				well_idx = i
			elif k == "seat" and seat_idx < 0:
				seat_idx = i
			elif k == "bed" and bed_idx < 0:
				bed_idx = i

		ok("RxLivingWorld indexes live pantry, wardrobe, shop stock, locked safe, hearth, well, seat & bed",
			pantry_idx >= 0 and wardrobe_idx >= 0 and stock_idx >= 0 and safe_idx >= 0 and hearth_idx >= 0 and well_idx >= 0 and seat_idx >= 0 and bed_idx >= 0,
			"pantry=%d wardrobe=%d stock=%d safe=%d hearth=%d well=%d seat=%d bed=%d" % [pantry_idx, wardrobe_idx, stock_idx, safe_idx, hearth_idx, well_idx, seat_idx, bed_idx])

		# 3a. Household Pantry Container <-> PlacedErehwonSim hh["pantry"] sync!
		if pantry_idx >= 0:
			var pe: Dictionary = lw_entries[pantry_idx]
			var hh_pt: Dictionary = rx_lw.call("_household_for_lot", er_sim, str(pe["lot_id"]))
			var grain_before := float((hh_pt["pantry"] as Dictionary).get("grain", 0.0))
			var p_inv: RefCounted = rx_lw.call("ensure_container_inventory", pantry_idx)
			var c_grain := int(p_inv.call("count", "er_grain"))
			p_inv.call("remove", "er_grain", 1)
			var grain_after := float((hh_pt["pantry"] as Dictionary).get("grain", 0.0))
			ok("Taking er_grain from household pantry container decrements live sim hh['pantry']['grain']",
				c_grain >= 1 and is_equal_approx(grain_after, grain_before - 1.0),
				"before=%.1f after=%.1f" % [grain_before, grain_after])

		# 3b. Household Wardrobe Chest reflects owner-stored personal belongings!
		if wardrobe_idx >= 0:
			var w_inv: RefCounted = rx_lw.call("ensure_container_inventory", wardrobe_idx)
			var we: Dictionary = lw_entries[wardrobe_idx]
			var non_empty := 0
			for sl_v: Variant in (w_inv.get("body") as Array):
				if sl_v != null:
					non_empty += 1
			ok("Household chest exposes owner-stored possessions tracked by simulated household members",
				non_empty >= 1 and int(we.get("owners_total", 0)) >= 1,
				"slots=%d owners_home=%d/%d" % [non_empty, int(we.get("owners_at_home", 0)), int(we.get("owners_total", 0))])

		# 3c. Shop / Workshop Stock Container <-> PlacedErehwonSim places[lot_id]["stock"] sync!
		if stock_idx >= 0:
			var se: Dictionary = lw_entries[stock_idx]
			var ps_d: Dictionary = (er_sim.get("places") as Dictionary)[str(se["lot_id"])]
			var s_inv: RefCounted = rx_lw.call("ensure_container_inventory", stock_idx)
			var pick_iid := ""
			for sl_s: Variant in (s_inv.get("body") as Array):
				if sl_s is Dictionary and str((sl_s as Dictionary)["id"]).begins_with("er_"):
					pick_iid = str((sl_s as Dictionary)["id"])
					break
			var g_nm := pick_iid.substr(3)
			var st_before := float((ps_d["stock"] as Dictionary).get(g_nm, 0.0))
			s_inv.call("remove", pick_iid, 1)
			var st_after := float((ps_d["stock"] as Dictionary).get(g_nm, 0.0))
			ok("Taking ware from shop/workshop container decrements live sim places[lot_id]['stock']",
				pick_iid != "" and is_equal_approx(st_after, st_before - 1.0),
				"%s: %.1f -> %.1f" % [pick_iid, st_before, st_after])

		# 3d. Locked Safe / Strongbox (`KLock` + `KLock.Pick` sweet-spot lockpicking + KMoney double-entry conservation)!
		if safe_idx >= 0:
			var sfe: Dictionary = lw_entries[safe_idx]
			var lk: Dictionary = sfe["lock"]
			var thief_inv := KInventory.new(18.0)
			var res_no_pick := str(rx_lw.call("attempt_pick_safe", safe_idx, thief_inv, 0.0, 1.0, 45.0))
			thief_inv.call("add", KLock.PICK_ITEM, 3)
			var sweet := KLock.Pick.new(lk, 75.0).sweet
			var bad_angle := wrapf(sweet + 78.0 + 90.0, 0.0, 180.0) - 90.0
			if absf(bad_angle - sweet) < 40.0:
				bad_angle = -sweet
			var res_broke := str(rx_lw.call("attempt_pick_safe", safe_idx, thief_inv, bad_angle, 2.5, 35.0))
			var picks_after_break := int(thief_inv.call("count", KLock.PICK_ITEM))
			var res_open := str(rx_lw.call("attempt_pick_safe", safe_idx, thief_inv, sweet, 3.0, 75.0))
			ok("Safe refuses without lockpick, snaps pick when forced off-angle, and unlocks at sweet spot",
				res_no_pick == "no_pick" and res_broke == "broke" and picks_after_break == 2 and res_open == "open" and not bool(lk["locked"]),
				"no_pick=%s off_angle=%s sweet=%s" % [res_no_pick, res_broke, res_open])

			var safe_inv: RefCounted = rx_lw.call("ensure_container_inventory", safe_idx)
			var coins_in_safe := int(safe_inv.call("count", "qud_coin"))
			var take_c := mini(5, coins_in_safe)
			if take_c > 0:
				safe_inv.call("remove", "qud_coin", take_c)
			var ledger_rep: Dictionary = er_sim.call("get_ledger_report")
			var mirror_off: Array = er_sim.call("money_mirror_off")
			ok("Safe holds till qud_coin & valuables, and taking goods/coin preserves 0.000 goods & KMoney ledger conservation",
				coins_in_safe >= 5 and bool(ledger_rep.get("ok", false)) and mirror_off.is_empty(),
				"safe_coins=%d ledger_ok=%s mirror_off=%s" % [coins_in_safe, str(ledger_rep.get("ok")), str(mirror_off)])

		# 3e. Interactive Wells (fill empty waterskin & empty clay water jug) + Interactive Hearth Cooking!
		var cook_inv := KInventory.new(18.0)
		var cook_actor := Node3D.new()
		world.add_child(cook_actor)
		cook_actor.set_meta("skin_draughts", 0)
		cook_actor.set_meta("hp", 54.0)
		cook_actor.set_meta("max_hp", 100.0)
		cook_inv.call("add", "empty_waterskin", 1)
		cook_inv.call("add", "empty_water_jug", 1)
		var well_res: Dictionary = rx_lw.call("fill_water_containers", cook_inv, cook_actor)
		ok("Interactive stone draw-well fills empty_waterskin (6/6 draughts) and empty_water_jug -> water_jug",
			bool(well_res.get("ok", false))
			and int(cook_inv.call("count", "waterskin")) == 1
			and int(cook_inv.call("count", "water_jug")) == 1
			and int(cook_actor.get_meta("skin_draughts", 0)) == 6)

		cook_inv.call("add", "er_grain", 1)
		cook_inv.call("add", "er_fruit", 1)
		var cook_res: Dictionary = rx_lw.call("cook_recipe", "orchard_pottage", cook_inv, cook_actor)
		ok("Interactive stove/hearth cooks Spiced Barley & Apricot Pottage from inventory grain, fruit & well-water",
			bool(cook_res.get("ok", false))
			and int(cook_inv.call("count", "cooked_pottage")) == 2
			and int(cook_inv.call("count", "er_grain")) == 0
			and int(cook_actor.get_meta("skin_draughts", 0)) == 5)

		# 3f. Interactive Chairs/Seats (`KSeats` + Walk Sit) & Interactive Beds (Timed Sleep & Health Recovery)!
		if seat_idx >= 0:
			var sat_ok := bool(rx_lw.call("_interact_seat", seat_idx, cook_actor))
			var is_seated := not (rx_lw.get("_walk_seated") as Dictionary).is_empty()
			var stood_ok := bool(rx_lw.call("stand_from_walk_seat"))
			ok("Interactive chair/seat seats character at calibrated KSeats posture and stands cleanly",
				sat_ok and is_seated and stood_ok and (rx_lw.get("_walk_seated") as Dictionary).is_empty())

		if bed_idx >= 0:
			var sky_o: Object = world.get("sky")
			var hr_before := float(sky_o.get("hour"))
			var sleep_res: Dictionary = rx_lw.call("sleep_in_bed", bed_idx, 4.0, cook_actor, true)
			var hr_after := float(sky_o.get("hour"))
			var hp_after := float(cook_actor.get_meta("hp"))
			ok("Interactive bed advances world time and recovers health/wounds over sleep duration",
				bool(sleep_res.get("ok", false)) and hp_after > 75.0 and not is_equal_approx(hr_before, hr_after),
				"hp=54->%.1f hour=%.1f->%.1f" % [hp_after, hr_before, hr_after])
		cook_actor.free()

		# 3g. Step sims & verify zero upward-teleporting NPCs
		var sky_o2: Object = world.get("sky")
		var cam_o: Camera3D = world.get("cam")
		cam_o.global_position = city_nd.global_transform * Vector3(-60.0, -512.0, -10.0)
		for _f in 6:
			em.call("tick", 0.05, float(sky_o2.get("day")), float(sky_o2.get("hour")), cam_o.global_position)
			if cd_host != null:
				cd_host.call("_process", 0.05)
			await process_frame
		var cr: Node3D = em.get("crowd")
		var sky_walkers := 0
		if cr != null and cr.get("npc_nodes") is Array:
			for nd_v: Variant in (cr.get("npc_nodes") as Array):
				if nd_v is Dictionary and (nd_v as Dictionary).get("root") is Node3D:
					var r3 := (nd_v as Dictionary)["root"] as Node3D
					if r3.visible:
						var lp := r3.position
						var gy := float(em.call("height_in_town_frame", lp.x, lp.z))
						if lp.y > gy + 28.0:
							sky_walkers += 1
		ok("Zero upward-teleporting NPCs in ErehwonSimCrowd", sky_walkers == 0, sky_walkers)

	world.queue_free()
	await process_frame
	await process_frame
