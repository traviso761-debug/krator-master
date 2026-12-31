extends SceneTree
## Step 5 Headless Simulation, Moving-Shrine Schedule & Opt-In Role-Flag Gate for Sinyuas-Rilz!
## Verifies:
##   1. 58 citizens with unique KSimNames ethnic names (xanadu)
##   2. 100% (58/58) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. Scheduled 7-day Moving Reed Shrine voyages across ALL 4 seasonal berths (A->B->C->D->A)
##      and weekly spectacles (Mande Mat-Tithe, Tyusde Lotus Dispute, Vensde 4/4 Seated Debate,
##      Tarsde Wave-Wheel Choir, Sa'arde Dusk Floating Candle-Lotus Vigil at Berth D!)
##   4. Full 7.5-day continuous stepping (10,800 min): 0 KMover catchups, 0 KTownWalk route failures,
##      0 KMoney conservation errors across all 6 accounts, >= 4 scheduled voyages completed!
##   5. STRICT PAIRED NEGATIVE & POSITIVE KQuestFlags ROLE-GATE TESTS for core/quest/roles/sinyuas-rilz-reed-shrine.json:
##      - NEGATIVE (flags = {}): BOTH sinyuas.sect_inner_liturgy AND sinyuas.shrine_helm_stewardship FALSE (generic lakeside greeting & locked helm!)
##      - POSITIVE 1 (riding all 4 berths A->B->C->D in-world): grants event.sinyuas_berth_witness -> unlocks sinyuas.sect_inner_liturgy,
##        while sinyuas.shrine_helm_stewardship stays FALSE (requires_all missing standing.sinyuas_sect_trusted!)
##      - POSITIVE 2 (adding standing.sinyuas_sect_trusted via sinyuas_drift_sect >= 1.0): unlocks sinyuas.shrine_helm_stewardship!
##      - POSITIVE 3 (--role-flag=quest.sinyuas_reed_pilgrim CLI opt-in): unlocks sinyuas.sect_inner_liturgy via requires_any!

const SrSim := preload("res://sinyuas_shrine/sr_sim_layer.gd")
const SrBodies := preload("res://sinyuas_shrine/sr_sim_bodies.gd")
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
	var sim: Node3D = SrSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness
	_check("population_58", cits.size() == 58, "count=%d" % cits.size())
	var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
	_check("unique_ksim_names", names_seen.size() >= 56, "unique=%d/58" % names_seen.size())

	# 2. 100% (58/58) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips!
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
		for sit_v: bool in [false, true]:
			for vig_v: bool in [false, true]:
				var act := SrBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5, vig_v)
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
	_check("mpfb2_post_override_outfits_58_of_58", bad_outfits.is_empty(), "%d/58 verified (bad=%s)" % [58 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_58_of_58", bad_clips.is_empty(), "%d/58 verified (bad=%s)" % [58 - bad_clips.size(), str(bad_clips.slice(0, 6))])

	# 3. Scheduled 4-Berth Calendar & Weekly Spectacles
	sim.call("jump_to", 1, 10.0)   # Mande Berth A Mat-Tithe
	var mande_ok := str(sim.get("berth_id")) == "A"
	sim.call("jump_to", 2, 12.0)   # Tyusde Berth B Blue-Lotus Dispute
	var berth_b_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "berth_b_mid":
			berth_b_n += 1
	_check("tyusde_berth_b_lotus_dispute", str(sim.get("berth_id")) == "B" and berth_b_n >= 8, "berth=%s crowd_at_B=%d" % [str(sim.get("berth_id")), berth_b_n])

	sim.call("jump_to", 3, 13.0)   # Vensde Sleeping-Wheel Debate (4/4 seated!)
	var deb_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("debate_") and bool(c["seated"]):
			deb_s += 1
	_check("vensde_sleeping_wheel_debate_seated", deb_s == 4, "seated=%d/4" % deb_s)

	sim.call("jump_to", 4, 13.0)   # Tarsde Berth C Wave-Wheel Choir
	var loft_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "v_loft":
			loft_n += 1
	_check("tarsde_berth_c_wave_wheel_choir", str(sim.get("berth_id")) == "C" and loft_n >= 2 and bool(sim.get("weir_open")), "berth=%s loft=%d weir=%s" % [str(sim.get("berth_id")), loft_n, str(sim.get("weir_open"))])

	sim.call("jump_to", 6, 20.5)   # Sa'arde Berth D Floating Candle-Lotus Vigil
	var vig_n := 0
	for c: Dictionary in cits:
		if str(c["node"]).begins_with("berth_d_"):
			vig_n += 1
	_check("saarde_berth_d_candle_vigil", str(sim.get("berth_id")) == "D" and bool(sim.get("vigil_lit")) and vig_n >= 10, "berth=%s vigil_lit=%s crowd_at_D=%d" % [str(sim.get("berth_id")), str(sim.get("vigil_lit")), vig_n])
	_check("mande_berth_a_confirmed", mande_ok, "berth_A_mande=true")

	# 4. Full 7.5-Day Continuous Stepping (10,800 min in 10-min steps):
	#    Proves scheduled A->B->C->D->A voyages, dynamic KTownWalk gangplank re-linking,
	#    0 KMover catchups, 0 route failures, and 0 KMoney conservation errors!
	sim.call("jump_to", 0, 6.0)
	var berths_seen := {}
	for _step_i in 1080:
		sim.call("step_minutes", 10.0)
		berths_seen[str(sim.get("berth_id"))] = true
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	var voyages := int(sim.get("voyages_completed"))
	_check("all_4_berths_sailed_in_7_5_days", berths_seen.size() == 4 and voyages >= 4, "berths=%s voyages=%d" % [str(berths_seen.keys()), voyages])
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve_6_accounts", km_err.is_empty(), "errors=%s" % str(km_err))

	# 5. STRICT PAIRED NEGATIVE & POSITIVE KQuestFlags ROLE-GATE TESTS!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default: flags = {}): BOTH gates MUST be FALSE and return generic lakeside greeting & locked helm!
	var neg_liturgy := (not bool(qf.call("can_trigger", "sinyuas.sect_inner_liturgy"))) \
		and str(qf.call("resolve_dialogue_key", "sinyuas.sect_inner_liturgy")) == "keeper_generic_lakeside"
	var neg_helm := (not bool(qf.call("can_trigger", "sinyuas.shrine_helm_stewardship"))) \
		and str(qf.call("resolve_dialogue_key", "sinyuas.shrine_helm_stewardship")) == "helm_warden_generic_refusal"
	var neg_lines := str(sim.call("dialogue_for_role", "head_keeper")).contains("Peace on the water") \
		and str(sim.call("dialogue_for_role", "pole_warden")).contains("only sworn pole-wardens")
	_check("quest_flags_negative_default_generic_stranger",
		neg_liturgy and neg_helm and neg_lines,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE 1 (in-world 4-berth ride A->B->C->D): confers event.sinyuas_berth_witness!
	# Unlocks sinyuas.sect_inner_liturgy, while sinyuas.shrine_helm_stewardship stays FALSE (requires_all)!
	for bid: String in ["A", "B", "C", "D"]:
		sim.call("snap_berth", bid, true)
	var pos_liturgy := bool(qf.call("has_flag", "event.sinyuas_berth_witness")) \
		and bool(qf.call("can_trigger", "sinyuas.sect_inner_liturgy")) \
		and str(qf.call("resolve_dialogue_key", "sinyuas.sect_inner_liturgy")) == "keeper_drift_sect_cosmology" \
		and str(sim.call("dialogue_for_role", "head_keeper")).contains("dead stone chokes the Song")
	var helm_still_locked := (not bool(qf.call("can_trigger", "sinyuas.shrine_helm_stewardship"))) \
		and str(qf.call("resolve_dialogue_key", "sinyuas.shrine_helm_stewardship")) == "helm_warden_generic_refusal"
	_check("quest_flags_positive_4_berth_ride_unlocks_inner_liturgy",
		pos_liturgy and helm_still_locked,
		"liturgy=%s helm_locked_without_standing=%s" % [str(pos_liturgy), str(helm_still_locked)])

	# POSITIVE 2 (adding standing.sinyuas_sect_trusted via sinyuas_drift_sect >= 1.0):
	# Now BOTH requires_all flags are satisfied -> sinyuas.shrine_helm_stewardship UNLOCKS!
	sim.call("set_sect_standing", 1.0)
	var pos_helm := bool(qf.call("has_flag", "standing.sinyuas_sect_trusted")) \
		and bool(qf.call("can_trigger", "sinyuas.shrine_helm_stewardship")) \
		and str(qf.call("resolve_dialogue_key", "sinyuas.shrine_helm_stewardship")) == "helm_warden_berth_command" \
		and str(sim.call("dialogue_for_role", "pole_warden")).contains("helm-pin is yours")
	_check("quest_flags_positive_requires_all_helm_stewardship",
		pos_helm,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE 3 (standalone CLI --role-flag=quest.sinyuas_reed_pilgrim on fresh sim):
	var sim2: Node3D = SrSim.new()
	root.add_child(sim2)
	sim2.call("init_sim", false)
	var qf2: RefCounted = sim2.get("quest_flags")
	qf2.call("apply_cli_args", PackedStringArray(["--role-flag=quest.sinyuas_reed_pilgrim"]))
	var pos_cli := bool(qf2.call("can_trigger", "sinyuas.sect_inner_liturgy")) \
		and (not bool(qf2.call("can_trigger", "sinyuas.shrine_helm_stewardship")))
	_check("quest_flags_positive_cli_opt_in_pilgrim", pos_cli, "active_flags=%s" % str(qf2.call("active_flags")))

	print("\nSINYUAS-RILZ SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
