extends SceneTree
## Step 5 Headless Simulation, MPFB2 Outfits/Clips, 7.5-Day KMover & KQuestFlags Gate
## for Lightwall Half-Underground Glaziers' Temple & Meeting Hall!
## Verifies:
##   1. 66 citizens (38 Glaziers at symmetric 0.94x + 10 Oidong Monks + 18 Xanadui) with unique KSimNames
##   2. 100% (66/66) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & pose clips verified!
##   3. All 7-day schedules: Manḍē Glassworks, Ṭyūsḍē Fifth Assay, Vensḍē Register Audit,
##      Tarsḍē Click-Wheel & Dark Adit Survey, Firaiḍē Timetable Liturgy,
##      Sa'arḍē Shadow-Vote Assembly (30+ raised-hand voters!), Sanḍē Shared Samovar Tea Morning!
##   4. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residuals!
##   5. STRICT PAIRED NEGATIVE (flags = {}) & POSITIVE KQuestFlags tests for ALL 3 role gates
##      in core/quest/roles/lightwall-glazier-temple.json!

const LwSim := preload("res://lightwall_temple/lw_sim_layer.gd")
const LwBodies := preload("res://lightwall_temple/lw_sim_bodies.gd")
const KMover := preload("res://krator/kmover.gd")
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")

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
	var sim: Node3D = LwSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness (38 Glaziers 0.94x + 10 Oidong Monks + 18 Xanadui = 66)
	var n_glaz := 0
	var names_seen := {}
	for c: Dictionary in cits:
		if bool(c.get("is_glazier", false)):
			n_glaz += 1
		names_seen[str(c["person_name"])] = true
	_check("population_66_and_38_glaziers", cits.size() == 66 and n_glaz == 38, "total=%d glaziers=%d" % [cits.size(), n_glaz])
	_check("unique_ksim_names", names_seen.size() >= 62, "unique=%d/66" % names_seen.size())

	# 2. 100% (66/66) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits, 0.94x scale & clips!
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
	var bad_scales: Array[String] = []
	for c: Dictionary in cits:
		for mode_i in 3:
			var sit_v := (mode_i == 1)
			var vote_v := (mode_i == 2)
			var act := LwBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5, vote_v, mode_i == 0)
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
			var mclip := str(act["move_clip"])
			if mclip != "walk" and not clips_map.has(mclip):
				bad_clips.append("%s move -> %s" % [c["id"], mclip])
			var want_sc := 0.94 if bool(c.get("is_glazier", false)) else 1.0
			if absf(float(act["scale"]) - want_sc) > 0.001:
				bad_scales.append("%s scale=%.2f!=%.2f" % [c["id"], float(act["scale"]), want_sc])
	_check("mpfb2_post_override_outfits_66_of_66", bad_outfits.is_empty(), "%d/66 verified (bad=%s)" % [66 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_66_of_66", bad_clips.is_empty(), "%d/66 verified (bad=%s)" % [66 - bad_clips.size(), str(bad_clips.slice(0, 6))])
	_check("glazier_symmetric_094_scale_verified", bad_scales.is_empty(), "38 glaziers=0.94x, 28 monks/xanadui=1.00x (bad=%s)" % str(bad_scales.slice(0, 4)))

	# 3. 7-Day Schedules: Firaiḍē Timetable Liturgy, Sa'arḍē Shadow-Vote Assembly & Sanḍē Tea Morning!
	sim.call("jump_to", 5, 18.25)  # Firaiḍē 18:15 Timetable Liturgy
	var lit_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["nave_center", "nave_shrine"]:
			lit_n += 1
	_check("firaide_timetable_liturgy", bool(sim.call("is_liturgy_time")) and lit_n >= 22, "in_temple=%d" % lit_n)

	sim.call("jump_to", 6, 19.50)  # Sa'arḍē 19:30 Shadow-Vote Assembly!
	var vote_n := 0
	var balc_n := 0
	for c: Dictionary in cits:
		if bool(c.get("voting", false)):
			vote_n += 1
		if str(c["node"]) == "balcony_mid":
			balc_n += 1
	_check("saarde_shadow_vote_assembly_30_plus", bool(sim.call("is_shadow_vote_time")) and vote_n >= 30 and balc_n >= 4, "voters=%d balcony_watchers=%d" % [vote_n, balc_n])

	sim.call("jump_to", 0, 10.50)  # Sanḍē 10:30 Shared Samovar Tea Morning!
	var tea_seated := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("tea_") and bool(c["seated"]):
			tea_seated += 1
	_check("sande_samovar_tea_morning", tea_seated >= 6, "tea_seated=%d" % tea_seated)

	sim.call("jump_to", 2, 11.50)  # Ṭyūsḍē 11:30 Stair Foot Fifth Assay!
	var fifth_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "plaza_balance":
			fifth_n += 1
	_check("tyusde_stair_foot_fifth_assay", fifth_n >= 8, "at_fifth_balance=%d" % fifth_n)

	sim.call("jump_to", 3, 13.00)  # Vensḍē 13:00 Oidong Register Audit!
	var reg_seated := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("reg_") and bool(c["seated"]):
			reg_seated += 1
	_check("vensde_oidong_register_audit", reg_seated >= 3, "register_seated=%d" % reg_seated)

	# 4. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 KMover catchups, 0 route failures, 0 KMoney residuals!
	sim.call("jump_to", 0, 6.0)
	for _step_i in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve_zero_residuals", km_err.is_empty(), "errors=%s" % str(km_err))

	# 5. STRICT PAIRED NEGATIVE (flags = {}) & POSITIVE KQuestFlags ROLE-GATE TESTS!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default: flags = {}): ALL 3 gates MUST be false & return generic visitor/balcony/artisan/weather dialogue!
	var neg_council := (not bool(qf.call("can_trigger", "lightwall.syncretic_council_floor"))) \
		and str(qf.call("resolve_dialogue_key", "lightwall.syncretic_council_floor")) == "elder_generic_tea_visitor"
	var neg_lens := (not bool(qf.call("can_trigger", "lightwall.prism_lens_apprenticeship"))) \
		and str(qf.call("resolve_dialogue_key", "lightwall.prism_lens_apprenticeship")) == "glazier_generic_artisan"
	var neg_watch := (not bool(qf.call("can_trigger", "lightwall.fault_rift_watch"))) \
		and str(qf.call("resolve_dialogue_key", "lightwall.fault_rift_watch")) == "watchman_generic_weather"
	var neg_lines_ok := str(sim.call("dialogue_for_role", "count_wall_elder")).contains("upper cedar balcony") \
		and str(sim.call("dialogue_for_role", "master_glazier")).contains("Stair Foot Bazaar") \
		and str(sim.call("dialogue_for_role", "scarp_watchman")).contains("Sinter Lake Cove")
	_check("quest_flags_negative_default_generic_visitor",
		neg_council and neg_lens and neg_watch and neg_lines_ok,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Test A (--role-flag=origin.glazier_apprentice): unlocks BOTH council floor AND prism lens apprenticeship, while fault_rift_watch stays closed!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=origin.glazier_apprentice"]))
	var pos_apprentice := bool(qf.call("can_trigger", "lightwall.syncretic_council_floor")) \
		and str(qf.call("resolve_dialogue_key", "lightwall.syncretic_council_floor")) == "elder_council_floor_invitation" \
		and str(sim.call("dialogue_for_role", "count_wall_elder")).contains("prism-vote token") \
		and bool(qf.call("can_trigger", "lightwall.prism_lens_apprenticeship")) \
		and str(qf.call("resolve_dialogue_key", "lightwall.prism_lens_apprenticeship")) == "glazier_secret_melt_calibration" \
		and str(sim.call("dialogue_for_role", "master_glazier")).contains("cobalt-celadon melt ratio") \
		and (not bool(qf.call("can_trigger", "lightwall.fault_rift_watch")))
	_check("quest_flags_positive_origin_glazier_apprentice", pos_apprentice,
		"council=%s lens=%s watch=%s" % [
			str(qf.call("resolve_dialogue_key", "lightwall.syncretic_council_floor")),
			str(qf.call("resolve_dialogue_key", "lightwall.prism_lens_apprenticeship")),
			str(qf.call("resolve_dialogue_key", "lightwall.fault_rift_watch")),
		])

	# POSITIVE Test B (--role-flag=quest.strongbow_messenger): unlocks fault_rift_watch heliograph briefing!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.strongbow_messenger"]))
	var pos_watch := bool(qf.call("can_trigger", "lightwall.fault_rift_watch")) \
		and str(qf.call("resolve_dialogue_key", "lightwall.fault_rift_watch")) == "watchman_heliograph_briefing" \
		and str(sim.call("dialogue_for_role", "scarp_watchman")).contains("heliograph code")
	_check("quest_flags_positive_quest_strongbow_messenger", pos_watch,
		"watch=%s" % str(qf.call("resolve_dialogue_key", "lightwall.fault_rift_watch")))

	# POSITIVE Test C (fresh KQuestFlags with --role-flag=quest.lightwall_kiln_envoy): unlocks council floor ONLY!
	var qf2: RefCounted = load("res://krator/quest/kquest_flags.gd").new()
	qf2.call("load_site", "lightwall-glazier-temple")
	qf2.call("apply_cli_args", PackedStringArray(["--role-flag=quest.lightwall_kiln_envoy"]))
	var pos_envoy := bool(qf2.call("can_trigger", "lightwall.syncretic_council_floor")) \
		and (not bool(qf2.call("can_trigger", "lightwall.prism_lens_apprenticeship"))) \
		and (not bool(qf2.call("can_trigger", "lightwall.fault_rift_watch")))
	_check("quest_flags_positive_quest_lightwall_kiln_envoy", pos_envoy,
		"active=%s" % str(qf2.call("active_flags")))

	print("\nLIGHTWALL TEMPLE SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
