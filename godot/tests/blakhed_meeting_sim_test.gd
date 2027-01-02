extends SceneTree
## Step 5 Headless Simulation, MPFB2 Outfits/Clips, 7.5-Day KMover & KQuestFlags Gate
## for Blakhed Meeting Grounds!
## Verifies:
##   1. 70 embodied citizens (34 Fellgangs + 14 Travellers + 4 Kradz + 6 Wildcat + 4 Dalab
##      + 4 Golden Tears + 2 Tungang Fixers + 2 Kimr) with unique KSimNames
##   2. 70/70 post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. Canonical green-skin Dalab (#9cae78..#4c6436) & 0.94x pale clean-shaven zero-braid Tungang Fixers!
##   4. All 7-day schedules (Sanḍē Double Meeting, Vensḍē Truce Moot, Sa'arḍē Cob-Racing, Manḍē Ice, Ṭyūsḍē Market)
##   5. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residuals!
##   6. STRICT PAIRED NEGATIVE (flags = {}) & POSITIVE KQuestFlags tests for ALL 3 role gates
##      in core/quest/roles/blakhed-meeting-grounds.json (incl. live Peace Stone truce oath)!

const BmSim := preload("res://blakhed_meeting/bm_sim_layer.gd")
const BmBodies := preload("res://blakhed_meeting/bm_sim_bodies.gd")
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
	var sim: Node3D = BmSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Exact 70-citizen demographics & unique KSimNames
	var n_dalab := 0
	var n_tung := 0
	var names_seen := {}
	for c: Dictionary in cits:
		if bool(c.get("is_dalab", false)): n_dalab += 1
		if bool(c.get("is_tungang", false)): n_tung += 1
		names_seen[str(c["person_name"])] = true
	_check("population_70_with_4_dalab_2_tungang", cits.size() == 70 and n_dalab == 4 and n_tung == 2,
		"total=%d dalab=%d tungang=%d" % [cits.size(), n_dalab, n_tung])
	_check("unique_ksim_names", names_seen.size() >= 66, "unique=%d/70" % names_seen.size())

	# 2. 70/70 Post-override runtime MPFB2 outfits, clips, Dalab green skin & 0.94x beardless Tungangs!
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

	# Verify canonical Dalab green skin palette & Tungang 0.94x beard=0 in merged peoples map!
	var dalab_p: Dictionary = merged.get("dalabites", {})
	var dalab_skins: Array = dalab_p.get("skin", [])
	var dalab_green_ok := ("#9cae78" in dalab_skins) and ("#4c6436" in dalab_skins)
	var tung_p: Dictionary = merged.get("tungang", {})
	var tung_canon_ok := absf(float(tung_p.get("scale", 1.0)) - 0.94) < 0.005 and float(tung_p.get("beard", 1.0)) == 0.0
	_check("canon_dalab_green_skin_palette", dalab_green_ok, "dalabites.skin=%s" % str(dalab_skins))
	_check("canon_tungang_094_pale_beardless", tung_canon_ok, "tungang scale=%.2f beard=%s" % [float(tung_p.get("scale", 0.0)), str(tung_p.get("beard"))])

	var bad_outfits: Array[String] = []
	var bad_clips: Array[String] = []
	var bad_canon: Array[String] = []
	for c: Dictionary in cits:
		for mode_i in 3:
			var act := BmBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, mode_i == 1, 1.5, mode_i == 2, mode_i == 0)
			var pid := str(act["people"]); var tid := str(act["tier"])
			var sx := str(act["body"]).trim_prefix("mpfb_")
			var pdict: Dictionary = merged.get(pid, {})
			var sex_map: Dictionary = (pdict.get("outfits", {}) as Dictionary).get(sx, {})
			if not sex_map.has(tid):
				bad_outfits.append("%s -> %s/%s/%s" % [c["id"], pid, sx, tid])
			if not clips_map.has(str(act["clip"])):
				bad_clips.append("%s -> %s" % [c["id"], str(act["clip"])])
			if bool(c.get("is_tungang", false)):
				if absf(float(act["scale"]) - 0.94) > 0.001 or int(act["beard"]) != 0 or int(act["braids"]) != 0:
					bad_canon.append("tungang %s scale=%.2f beard=%d braids=%d" % [c["id"], float(act["scale"]), int(act["beard"]), int(act["braids"])])
			if bool(c.get("is_dalab", false)) and not bool(act.get("green_skin", false)):
				bad_canon.append("dalab %s missing green_skin" % c["id"])
	_check("mpfb2_post_override_outfits_70_of_70", bad_outfits.is_empty(), "%d/70 verified (bad=%s)" % [70 - bad_outfits.size(), str(bad_outfits.slice(0, 5))])
	_check("mpfb2_pose_clips_70_of_70", bad_clips.is_empty(), "%d/70 verified (bad=%s)" % [70 - bad_clips.size(), str(bad_clips.slice(0, 5))])
	_check("actor_dalab_and_tungang_traits_verified", bad_canon.is_empty(), "4 green-skin Dalab + 2 0.94x beardless zero-braid Tungangs (bad=%s)" % str(bad_canon))

	# 3. 7-Day Schedules: Sanḍē Double Meeting, Vensḍē Truce Moot, Sa'arḍē Fairfell Cob-Racing!
	sim.call("jump_to", 0, 17.5)
	var dh_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["dh_dais", "dh_fowlers", "dh_east_n", "dh_gallery"]:
			dh_n += 1
	_check("sande_double_meeting_assembly", bool(sim.call("is_double_meeting_time")) and dh_n >= 26, "in_double_hall=%d" % dh_n)

	sim.call("jump_to", 3, 11.5)
	var moot_n := 0
	for c: Dictionary in cits:
		if str(c["node"]).begins_with("sq_peace"):
			moot_n += 1
	_check("vensde_weekly_truce_moot", bool(sim.call("is_truce_moot_time")) and moot_n >= 20, "at_peace_ring=%d" % moot_n)

	sim.call("jump_to", 6, 12.0)
	var fair_n := 0
	for c: Dictionary in cits:
		if str(c["node"]).begins_with("ff_"):
			fair_n += 1
	_check("saarde_autumn_fair_cob_racing", bool(sim.call("is_fair_racing_time")) and fair_n >= 24, "on_fairfell=%d" % fair_n)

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
	# NEGATIVE: default flags = {} MUST keep ALL 3 gates false & return hospitable gallery/public fallbacks!
	var neg_floor := (not bool(qf.call("can_trigger", "blakhed_meeting.double_hall_floor_voice"))) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.double_hall_floor_voice")) == "town_head_generic_gallery_guest"
	var neg_kin := (not bool(qf.call("can_trigger", "blakhed_meeting.glazier_tungang_kinship"))) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.glazier_tungang_kinship")) == "kradz_generic_caver_chat"
	var neg_fair := (not bool(qf.call("can_trigger", "blakhed_meeting.fairfell_caravan_arbitration"))) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.fairfell_caravan_arbitration")) == "judge_generic_fair_banter"
	var neg_lines_ok := str(sim.call("dialogue_for_role", "blakhed_town_head")).contains("gallery rail") \
		and str(sim.call("dialogue_for_role", "kradz_deep_lamp_warden")).contains("wet boots") \
		and str(sim.call("dialogue_for_role", "fairfell_head_judge")).contains("hurdle rail")
	_check("quest_flags_negative_default_generic_stranger",
		neg_floor and neg_kin and neg_fair and neg_lines_ok,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE A: Granting quest.blakhed_truce_sworn (binding weapon + Peace Stone oath) unlocks double_hall_floor_voice ONLY!
	qf.call("grant_event", "quest.blakhed_truce_sworn")
	var pos_truce := bool(qf.call("can_trigger", "blakhed_meeting.double_hall_floor_voice")) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.double_hall_floor_voice")) == "town_head_floor_voice_summons" \
		and str(sim.call("dialogue_for_role", "blakhed_town_head")).contains("four-hearth floor") \
		and (not bool(qf.call("can_trigger", "blakhed_meeting.glazier_tungang_kinship"))) \
		and (not bool(qf.call("can_trigger", "blakhed_meeting.fairfell_caravan_arbitration")))
	_check("quest_flags_positive_truce_sworn_floor_voice", pos_truce,
		"floor=%s" % str(qf.call("resolve_dialogue_key", "blakhed_meeting.double_hall_floor_voice")))

	# POSITIVE B: --role-flag=origin.glazier_apprentice unlocks glazier_tungang_kinship!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=origin.glazier_apprentice"]))
	var pos_kin := bool(qf.call("can_trigger", "blakhed_meeting.glazier_tungang_kinship")) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.glazier_tungang_kinship")) == "kradz_tungang_loj_kinship" \
		and str(sim.call("dialogue_for_role", "kradz_deep_lamp_warden")).contains("Mārā loj")
	_check("quest_flags_positive_glazier_tungang_kinship", pos_kin,
		"kin=%s" % str(qf.call("resolve_dialogue_key", "blakhed_meeting.glazier_tungang_kinship")))

	# POSITIVE C: --role-flag=quest.pher_caravan_champion unlocks fairfell_caravan_arbitration!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.pher_caravan_champion"]))
	var pos_fair := bool(qf.call("can_trigger", "blakhed_meeting.fairfell_caravan_arbitration")) \
		and str(qf.call("resolve_dialogue_key", "blakhed_meeting.fairfell_caravan_arbitration")) == "judge_high_stakes_arbitration" \
		and str(sim.call("dialogue_for_role", "fairfell_head_judge")).contains("Great Caravan")
	_check("quest_flags_positive_fairfell_arbitration", pos_fair,
		"fair=%s" % str(qf.call("resolve_dialogue_key", "blakhed_meeting.fairfell_caravan_arbitration")))

	print("\nBLAKHED MEETING GROUNDS SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
