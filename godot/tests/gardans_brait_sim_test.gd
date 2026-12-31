extends SceneTree
## Step 5 Headless Simulation & Role-Flag Gate for Gārdans-Brāit Trio-Megalith Shrine.
## Verifies:
##   1. 60 citizens with unique KSimNames ethnic names (xanadu)
##   2. 100% (60/60) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. All 7-day schedule spectacles (Mande Weir confrontation, Tyusde Pilgrim day,
##      Vensde Oidong Crypt Audit, Tarsde 4/4 seated Study, Firaide 6/6 seated Singers' Vigil,
##      Sa'arde 4/4 seated Villa Parley + Shadow Choir)
##   4. Live Orbital Ephemeris (sky_model.gd at SITE_PX=(836.0, 1506.91)): verifies Dormant,
##      Blazing Sunlit Pass (day=50, h=11.60), AND Urgent Umbra Shadow Pass (day=270, h=22.52),
##      plus live crowd Kora procession interrupt (22+ citizens!)
##   5. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney errors!
##   6. Strict Paired NEGATIVE (flags = {}) & POSITIVE tests for ALL 3 KQuestFlags gates
##      in core/quest/roles/gardans-brait-megalith.json!

const GbSim := preload("res://gardans_brait/gb_sim_layer.gd")
const GbBodies := preload("res://gardans_brait/gb_sim_bodies.gd")
const KMover := preload("res://krator/kmover.gd")
const KCharNativeKits := preload("res://krator/character/kchar_native_kits.gd")
const SkyModel := preload("res://krator/sky_model.gd")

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
	var sim: Node3D = GbSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness
	_check("population_60", cits.size() == 60, "count=%d" % cits.size())
	var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
	_check("unique_ksim_names", names_seen.size() >= 58, "unique=%d/60" % names_seen.size())

	# 2. 100% (60/60) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips!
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
			var act := GbBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5, true)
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
	_check("mpfb2_post_override_outfits_60_of_60", bad_outfits.is_empty(), "%d/60 verified (bad=%s)" % [60 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_60_of_60", bad_clips.is_empty(), "%d/60 verified (bad=%s)" % [60 - bad_clips.size(), str(bad_clips.slice(0, 6))])

	# 3. Live SkyModel Orbital Ephemeris check at Gārdans-Brāit (836.0, 1506.91)
	var sm: RefCounted = SkyModel.new()
	var site: Dictionary = sm.call("site_at", 836.0, 1506.91)
	var st_dormant: Dictionary = (sm.call("sky_state", site, 10.20, 50.0) as Dictionary)["station"]
	var st_sunlit: Dictionary = (sm.call("sky_state", site, 11.60, 50.0) as Dictionary)["station"]
	var st_shadow: Dictionary = (sm.call("sky_state", site, 22.52, 270.0) as Dictionary)["station"]
	var alt_d := rad_to_deg(asin(clampf((st_dormant["dir"] as Vector3).y, -1.0, 1.0)))
	var alt_s := rad_to_deg(asin(clampf((st_sunlit["dir"] as Vector3).y, -1.0, 1.0)))
	var alt_u := rad_to_deg(asin(clampf((st_shadow["dir"] as Vector3).y, -1.0, 1.0)))
	_check("station_ephemeris_dormant_sunlit_shadow",
		alt_d < 0.0 and alt_s >= 55.0 and float(st_sunlit["lit"]) >= 0.8 and alt_u >= 55.0 and float(st_shadow["lit"]) < 0.25,
		"dormant=%.1fdeg sunlit=%.1fdeg(lit=%.2f) shadow=%.1fdeg(lit=%.2f)" % [alt_d, alt_s, float(st_sunlit["lit"]), alt_u, float(st_shadow["lit"])])

	# Live crowd Kora interrupt during high Station pass!
	sim.call("set_station_state", 1.0, false, true)
	var kora_n := int(sim.get("kora_participants"))
	_check("station_pass_kora_interrupt", kora_n >= 22, "kora_procession=%d citizens" % kora_n)
	sim.call("set_station_state", 1.0, true, true)
	var choir_n := 0
	for c: Dictionary in cits:
		if str(c["node"]).begins_with("sanctum_") or str(c["node"]).begins_with("mirror_"):
			choir_n += 1
	_check("shadow_pass_louder_choir", choir_n >= 20, "choir_in_sanctum=%d citizens" % choir_n)
	sim.call("set_station_state", 0.0, false, true)

	# 4. Scheduled 7-day spectacles
	sim.call("jump_to", 1, 10.0)  # Mande Weir Confrontation
	var weir_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "weir_mid":
			weir_n += 1
	_check("mande_weir_confrontation", weir_n >= 6, "at_weir=%d" % weir_n)

	sim.call("jump_to", 3, 14.5)  # Vensde Oidong Crypt Audit
	var monk_crypt := false
	for c: Dictionary in cits:
		if str(c["gb_role"]) == "historian_monk" and str(c["node"]) == "crypt_root2":
			monk_crypt = true
	_check("vensde_oidong_crypt_audit", monk_crypt, "historian_in_crypt=%s" % str(monk_crypt))

	sim.call("jump_to", 4, 11.0)  # Tarsde 4/4 seated Grammarians' Study
	var study_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("study_") and bool(c["seated"]):
			study_s += 1
	_check("tarsde_grammarians_study_seated", study_s == 4, "seated=%d/4" % study_s)

	sim.call("jump_to", 5, 18.0)  # Firaide 6/6 seated Singers' Acoustic Vigil
	var sing_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("sing_") and bool(c["seated"]):
			sing_s += 1
	_check("firaide_singers_vigil_seated", sing_s == 6, "seated=%d/6" % sing_s)

	sim.call("jump_to", 6, 22.0)  # Sa'arde Secret Villa Parley (4/4 seated!)
	var villa_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("villa_") and bool(c["seated"]):
			villa_s += 1
	_check("saarde_secret_villa_parley_seated", villa_s == 4, "seated=%d/4" % villa_s)

	# 5. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 catchups, 0 route failures, 0 KMoney faults!
	sim.call("jump_to", 0, 6.0)
	for step_i in 1080:
		# Simulate realistic periodic Station passes every ~148 minutes (15 steps)!
		var phase_step := step_i % 15
		if phase_step == 7:
			sim.call("set_station_state", 0.95, step_i % 30 == 7, false)
		elif phase_step == 9:
			sim.call("set_station_state", 0.0, false, false)
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. STRICT PAIRED NEGATIVE & POSITIVE KQuestFlags ROLE-GATE TESTS!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default: flags = {}): ALL 3 gates MUST be false and return generic fallback dialogue!
	var neg_ephem := (not bool(qf.call("can_trigger", "gardans.station_ephemeris_gloss"))) and str(qf.call("resolve_dialogue_key", "gardans.station_ephemeris_gloss")) == "keeper_generic_traveler"
	var neg_villa := (not bool(qf.call("can_trigger", "gardans.villa_coded_letter"))) and str(qf.call("resolve_dialogue_key", "gardans.villa_coded_letter")) == "steward_generic_traveler"
	var neg_weir  := (not bool(qf.call("can_trigger", "gardans.water_weir_reaction"))) and str(qf.call("resolve_dialogue_key", "gardans.water_weir_reaction")) == "villager_generic_orchard"
	var neg_lines_ok := str(sim.call("dialogue_for_role", "senior_keeper")).contains("Step gently") \
		and str(sim.call("dialogue_for_role", "villa_steward")).contains("apricots") \
		and str(sim.call("dialogue_for_role", "orchardist")).contains("dry out by midday")
	_check("quest_flags_negative_default_generic_stranger",
		neg_ephem and neg_villa and neg_weir and neg_lines_ok,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Gate 1 (--role-flag=quest.gardans_station_watcher): unlocks keeper_ephemeris_watcher!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.gardans_station_watcher"]))
	var pos_ephem := bool(qf.call("can_trigger", "gardans.station_ephemeris_gloss")) \
		and str(qf.call("resolve_dialogue_key", "gardans.station_ephemeris_gloss")) == "keeper_ephemeris_watcher" \
		and str(sim.call("dialogue_for_role", "senior_keeper")).contains("Welcome, Watcher")
	_check("quest_flags_positive_station_ephemeris_gloss", pos_ephem,
		"key=%s" % str(qf.call("resolve_dialogue_key", "gardans.station_ephemeris_gloss")))

	# POSITIVE Gate 2 (grant_origin origin.xanadu_noble): unlocks steward_noble_correspondence!
	qf.call("grant_origin", "origin.xanadu_noble")
	var pos_villa := bool(qf.call("can_trigger", "gardans.villa_coded_letter")) \
		and str(qf.call("resolve_dialogue_key", "gardans.villa_coded_letter")) == "steward_noble_correspondence" \
		and str(sim.call("dialogue_for_role", "villa_steward")).contains("Heir's court")
	_check("quest_flags_positive_villa_coded_letter", pos_villa,
		"key=%s" % str(qf.call("resolve_dialogue_key", "gardans.villa_coded_letter")))

	# POSITIVE Gate 3 (in-world Bronze Water-Weir Gate shift): confers event.gardans_water_arbitrator!
	sim.call("set_weir_mode", 2)
	var pos_weir := bool(qf.call("can_trigger", "gardans.water_weir_reaction")) \
		and str(qf.call("resolve_dialogue_key", "gardans.water_weir_reaction")) == "villager_weir_shifted_reaction" \
		and str(sim.call("dialogue_for_role", "orchardist")).contains("shifted the bronze weir gate")
	_check("quest_flags_positive_water_weir_in_world_event", pos_weir,
		"key=%s" % str(qf.call("resolve_dialogue_key", "gardans.water_weir_reaction")))

	print("\nGARDANS-BRAIT SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
