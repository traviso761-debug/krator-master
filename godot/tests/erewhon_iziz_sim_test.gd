extends SceneTree
## Gate 3 Headless Simulation, MPFB2 Crowd, Green-Skin Dalab Attachés, KMoney (20 quds = 1 Talent)
## & Opt-In Role-Flags Gate for the Custom Iziz Embassy & Trade Mission for Erewhon.
## Verifies:
##   1. 66 citizens (10 Diplomatic Corps, 16 Rival Noble Houses, 18 Watch Garrison, 22 Courtyard/Envoys) & KSimNames
##   2. 66/66 verified post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips
##   3. Canonical green-skinned Dalab reciprocal attachés (#9cae78..#4c6436) in BOTH MPFB2 & iz_folk.gd!
##   4. Paired NEGATIVE (flags = {} -> generic courtesy) & POSITIVE (--role-flag=...) tests for ALL 3
##      registered KQuestFlags gates in `core/quest/roles/erewhon-iziz-embassy.json`!
##   5. 7-Day Schedule spectacles incl. Tarsḍē Pouch Sealing Day & Sa'arḍē Electric Banquet!
##   6. Full 7.5-day stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residual incl. 20 quds = 1 Talent!

const IzSim := preload("res://erewhon_iziz/iz_sim_layer.gd")
const IzBodies := preload("res://erewhon_iziz/iz_sim_bodies.gd")
const IzFolk := preload("res://erewhon_iziz/iz_folk.gd")
const KMover := preload("res://krator/kmover.gd")
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const KQuestFlags := preload("res://krator/quest/kquest_flags.gd")

var _pass := 0
var _fail := 0


func _check(name: String, ok: bool, detail := "") -> void:
	if ok:
		_pass += 1
		print("  [PASS] %s%s" % [name, (": " + detail) if detail != "" else ""])
	else:
		_fail += 1
		printerr("  [FAIL] %s%s" % [name, (": " + detail) if detail != "" else ""])


func _init() -> void:
	var sim: Node3D = IzSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)  # Start clean with flags = {} (no CLI flags!)
	var cits: Array = sim.get("citizens")

	# 1. Population & Ethnic KSimNames
	_check("population_66", cits.size() == 66, "count=%d" % cits.size())
	var names_seen := {}
	var dalab_count := 0
	var izani_count := 0
	var has_legate := false; var has_factor := false; var has_agent := false
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
		var rl := str(c["iz_role"])
		if rl == "imperial_legate": has_legate = true
		elif rl == "getmastarz_chief": has_factor = true
		elif rl == "watch_quiet_copy": has_agent = true
		elif rl == "dalab_attache": dalab_count += 1
		if str(c["name_culture"]) == "izani": izani_count += 1
	_check("role_gate_npcs_present", has_legate and has_factor and has_agent,
		"legate=%s factor=%s quiet_copy=%s" % [str(has_legate), str(has_factor), str(has_agent)])
	_check("unique_ksim_names_and_izani_majority", names_seen.size() >= 62 and izani_count >= 50,
		"unique=%d/66 izani=%d" % [names_seen.size(), izani_count])

	# 2. 66/66 Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits, clips & Dalab green skin!
	var merged := {}
	var p_base: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/peoples.json"))
	if p_base is Dictionary:
		for row: Variant in (p_base as Dictionary).get("peoples", []):
			if row is Dictionary and (row as Dictionary).has("id"):
				merged[str((row as Dictionary)["id"])] = row
	KCharNativeKits.merge_peoples_map("res://data/characters", merged)
	var clips_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/clips.json"))
	var clips_map := {}
	if clips_raw is Dictionary:
		var cl_v: Variant = (clips_raw as Dictionary).get("clips", [])
		if cl_v is Array:
			for row: Variant in (cl_v as Array):
				if row is Dictionary and (row as Dictionary).has("key"):
					clips_map[str((row as Dictionary)["key"])] = true
		elif cl_v is Dictionary:
			clips_map = cl_v as Dictionary

	var bad_outfits: Array[String] = []
	var bad_clips: Array[String] = []
	for c: Dictionary in cits:
		var act := IzBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, false, 1.5)
		var pid := str(act["people"]); var tid := str(act["tier"])
		var sx := str(act["body"]).trim_prefix("mpfb_")
		var pdict: Dictionary = merged.get(pid, {})
		var outs: Dictionary = pdict.get("outfits", {})
		var sex_map: Dictionary = outs.get(sx, {})
		if not sex_map.has(tid):
			bad_outfits.append("%s -> %s/%s/%s" % [c["id"], pid, sx, tid])
		var clip := str(act["clip"])
		if not clips_map.has(clip):
			bad_clips.append("%s -> %s" % [c["id"], clip])
		var act_sit := IzBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, true, 1.5)
		if not clips_map.has(str(act_sit["clip"])):
			bad_clips.append("%s(sit) -> %s" % [c["id"], str(act_sit["clip"])])
	_check("mpfb2_post_override_outfits_66", bad_outfits.is_empty(), "%d/66 verified (bad=%s)" % [66 - bad_outfits.size(), str(bad_outfits)])
	_check("mpfb2_pose_clips_66", bad_clips.is_empty(), "%d/66 verified (bad=%s)" % [66 - bad_clips.size(), str(bad_clips)])

	# Verify Dalab reciprocal attachés (2x) have canonical green skin in BOTH MPFB2 `dalabites` & sculpted `iz_folk.gd`!
	var dalab_p: Dictionary = merged.get("dalabites", {})
	var dalab_skins: Array = dalab_p.get("skin", [])
	var folk_dalab_skin: Color = (IzFolk.ROLE_STYLE["dalab_attache"] as Dictionary)["skin"]
	var green_ok := (
		dalab_count == 2
		and dalab_skins.has("#9cae78") and dalab_skins.has("#4c6436")
		and folk_dalab_skin.g > folk_dalab_skin.r and folk_dalab_skin.g > folk_dalab_skin.b
	)
	_check("dalab_green_skin_attaches", green_ok,
		"count=%d mpfb_skins=%s folk_skin=%s" % [dalab_count, str(dalab_skins), str(folk_dalab_skin)])

	# 3. OPT-IN ROLE-FLAGS CONTRACT (NEGATIVE & POSITIVE FOR ALL 3 GATES!)
	var qf: KQuestFlags = sim.get("quest_flags")
	_check("kquest_flags_loaded_3_gates", qf != null and qf.gates.size() == 3, "gates=%s" % str(qf.gates.keys()))

	# 3a. NEGATIVE DEFAULT (flags = {}): ALL 3 gates false -> generic stranger courtesy!
	var neg_ok := (
		(not qf.can_trigger("iziz_embassy.legate_salon_audience"))
		and (not qf.can_trigger("iziz_embassy.strongbow_caravan_pouch"))
		and (not qf.can_trigger("iziz_embassy.deviser_salvage_parley"))
		and str(sim.call("dialogue_key_for_role", "imperial_legate")) == "legate_watch_generic_courtesy"
		and str(sim.call("dialogue_key_for_role", "getmastarz_chief")) == "factor_generic_bourse_trade"
		and str(sim.call("dialogue_key_for_role", "watch_quiet_copy")) == "watch_generic_workshop_politeness"
	)
	_check("role_flags_negative_default_generic_courtesy", neg_ok,
		"legate=%s factor=%s watch=%s" % [
			sim.call("dialogue_key_for_role", "imperial_legate"),
			sim.call("dialogue_key_for_role", "getmastarz_chief"),
			sim.call("dialogue_key_for_role", "watch_quiet_copy"),
		])

	# 3b. POSITIVE CLI opt-in #1: --role-flag=quest.strongbow_messenger unlocks pouch weigh-room ONLY!
	qf.apply_cli_args(PackedStringArray(["--role-flag=quest.strongbow_messenger"]))
	var pos_pouch := (
		qf.can_trigger("iziz_embassy.strongbow_caravan_pouch")
		and str(sim.call("dialogue_key_for_role", "getmastarz_chief")) == "factor_pouch_weigh_access"
		and (not qf.can_trigger("iziz_embassy.legate_salon_audience"))
		and (not qf.can_trigger("iziz_embassy.deviser_salvage_parley"))
	)
	_check("role_flags_positive_strongbow_pouch", pos_pouch, "active=%s" % str(qf.active_flags()))

	# 3c. POSITIVE CLI opt-in #2: --role-flag=event.devisers_proven_ally + --role-flag=origin.xanadu_noble unlocks all 3!
	qf.apply_cli_args(PackedStringArray([
		"--role-flag=event.devisers_proven_ally",
		"--role-flag=origin.xanadu_noble",
	]))
	var pos_all := (
		qf.can_trigger("iziz_embassy.legate_salon_audience")
		and qf.can_trigger("iziz_embassy.strongbow_caravan_pouch")
		and qf.can_trigger("iziz_embassy.deviser_salvage_parley")
		and str(sim.call("dialogue_key_for_role", "imperial_legate")) == "legate_crater_map_audience"
		and str(sim.call("dialogue_key_for_role", "getmastarz_chief")) == "factor_pouch_weigh_access"
		and str(sim.call("dialogue_key_for_role", "watch_quiet_copy")) == "watch_deviser_rivalry_parley"
	)
	_check("role_flags_positive_all_3_gates", pos_all, "active=%s" % str(qf.active_flags()))

	# 4. 7-Day Schedule Spectacles (Tarsde Pouch Sealing Day & Sa'arde Electric Banquet & Vensde Dalab Tea)
	sim.call("jump_to", 4, 11.5)  # Tarsde Pouch Sealing Day in -3.6 m Z8
	var pouch_heads := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "pouch_cage":
			pouch_heads += 1
	_check("tarsde_pouch_sealing_day", pouch_heads >= 4, "in_pouch_cage=%d" % pouch_heads)

	sim.call("jump_to", 6, 19.5)  # Sa'arde Electric Banquet on klinae in Z3
	var klinae_s := 0; var leg_throne := false
	for c: Dictionary in cits:
		if str(c["seat_id"]) == "legate_throne" and bool(c["seated"]): leg_throne = true
		if str(c["seat_id"]).begins_with("klinae_") and bool(c["seated"]): klinae_s += 1
	_check("saarde_electric_banquet_klinae", leg_throne and klinae_s == 4, "legate_throne=%s klinae=%d/4" % [str(leg_throne), klinae_s])

	sim.call("jump_to", 3, 15.0)  # Vensde Dalab Attaché Tea
	var dalab_tea := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("dalab_tea_") and bool(c["seated"]): dalab_tea += 1
	_check("vensde_dalab_attache_tea", dalab_tea == 2, "dalab_seated=%d/2" % dalab_tea)

	# 5. KMoney Exact 20 quds = 1 Izani Talent Exchange + 7.5-Day Continuous Stepping (0 catchups, 0 residual!)
	var money: RefCounted = sim.get("money")
	var q_before := int(money.call("balance", "player_purse_qud"))
	var t_before := int(money.call("balance", "player_purse_talent"))
	var ex: Dictionary = sim.call("exchange_qud_to_talent", 3)   # 60 quds -> 3.00 Izani Talents!
	var q_after := int(money.call("balance", "player_purse_qud"))
	var t_after := int(money.call("balance", "player_purse_talent"))
	_check("kmoney_20_quds_eq_1_talent",
		bool(ex["ok"]) and (q_before - q_after) == 6000 and (t_after - t_before) == 300,
		"paid_quds=%d got_talents=%.2f" % [(q_before - q_after) / 100, float(t_after - t_before) / 100.0])

	sim.call("jump_to", 1, 6.0)
	for _s in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)

	var km_err: Array = money.call("check")
	_check("kmoney_books_zero_residual", km_err.is_empty(), "errors=%s" % str(km_err))

	print("\nEREWHON IZIZ EMBASSY SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
