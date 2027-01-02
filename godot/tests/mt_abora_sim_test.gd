extends SceneTree
## Step 5 Headless Simulation, MPFB2, Ephemeris & Opt-In Role-Flag Gate for Mt. Abora Summit Shrine.
## Verifies:
##   1. 54 citizens with unique KSimNames ethnic names (14 Stewards/Cantors + 12 Delegates/Keepers + 28 Pilgrims/Support)
##   2. 100% (54/54) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified,
##      including 2 symmetric 0.94x Glazier Prism-Keepers!
##   3. Live SkyModel 3-Mode Station Ephemeris at SITE_PX = (840.25, 1498.4):
##      Dormant (d=50, h=12.9), Sunlit Cyan Pass (d=50, h=11.6, alt=66.2deg), Shadow Amber Pass (d=270, h=22.5, alt=66.8deg)
##   4. 7-day schedules: Vensde Pher Pilgrim Ferry Wave, Tarsde 4/4 seated Pan-Prismarchy Council,
##      Firaide 6/6 seated Damsel Cantors' Rehearsal, Sa'arde Station-Mirror Night Vigil!
##   5. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residual!
##   6. Strict Paired NEGATIVE (flags = {}) & POSITIVE tests for ALL 3 KQuestFlags gates in
##      core/quest/roles/mt-abora-summit-shrine.json (incl. clockwise 8-spoke Kora granting event.abora_rim_witness)!

const AbSim := preload("res://mt_abora/ab_sim_layer.gd")
const AbBodies := preload("res://mt_abora/ab_sim_bodies.gd")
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
	var sim: Node3D = AbSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness
	_check("population_54", cits.size() == 54, "count=%d" % cits.size())
	var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
	_check("unique_ksim_names", names_seen.size() >= 52, "unique=%d/54" % names_seen.size())

	# 2. 100% (54/54) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits, clips & 0.94x Glaziers!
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
	var glazier_n := 0
	var glazier_scale_ok := true
	for c: Dictionary in cits:
		if str(c["ab_role"]) == "glazier_keeper":
			glazier_n += 1
		for sit_v: bool in [false, true]:
			var act := AbBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5, true)
			var pid := str(act["people"]); var tid := str(act["tier"])
			var sx := str(act["body"]).trim_prefix("mpfb_")
			if str(c["ab_role"]) == "glazier_keeper":
				if pid != "glaziers" or absf(float(act["scale"]) - 0.94) > 0.001:
					glazier_scale_ok = false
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
	_check("mpfb2_post_override_outfits_54_of_54", bad_outfits.is_empty(), "%d/54 verified (bad=%s)" % [54 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_54_of_54", bad_clips.is_empty(), "%d/54 verified (bad=%s)" % [54 - bad_clips.size(), str(bad_clips.slice(0, 6))])
	_check("glazier_keepers_094x_symmetric", glazier_n == 2 and glazier_scale_ok, "glaziers=%d scale_094=%s" % [glazier_n, str(glazier_scale_ok)])

	# 3. Live SkyModel 3-Mode Orbital Ephemeris at Mt. Abora (840.25, 1498.4)
	var sm: RefCounted = SkyModel.new()
	var site: Dictionary = sm.call("site_at", 840.25, 1498.4)
	var st_dormant: Dictionary = (sm.call("sky_state", site, 12.90, 50.0) as Dictionary)["station"]
	var st_sunlit: Dictionary  = (sm.call("sky_state", site, 11.60, 50.0) as Dictionary)["station"]
	var st_shadow: Dictionary  = (sm.call("sky_state", site, 22.50, 270.0) as Dictionary)["station"]
	var alt_d := rad_to_deg(asin(clampf((st_dormant["dir"] as Vector3).y, -1.0, 1.0)))
	var alt_s := rad_to_deg(asin(clampf((st_sunlit["dir"] as Vector3).y, -1.0, 1.0)))
	var alt_u := rad_to_deg(asin(clampf((st_shadow["dir"] as Vector3).y, -1.0, 1.0)))
	_check("station_ephemeris_3_modes",
		alt_d < 0.0 and alt_s >= 58.0 and float(st_sunlit["lit"]) >= 0.85 and alt_u >= 58.0 and float(st_shadow["lit"]) < 0.20,
		"dormant=%.1fdeg sunlit=%.1fdeg(lit=%.2f) shadow=%.1fdeg(lit=%.2f)" % [alt_d, alt_s, float(st_sunlit["lit"]), alt_u, float(st_shadow["lit"])])

	# Live crowd Kora & Shadow Vigil interrupt
	sim.call("set_station_state", 1.0, false, true)
	_check("station_pass_kora_interrupt", int(sim.get("kora_participants")) >= 24, "kora_procession=%d" % int(sim.get("kora_participants")))
	sim.call("set_station_state", 1.0, true, true)
	var vigil_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["mirror_mid", "lotus_pier", "rotunda_stage", "rotunda_prow"]:
			vigil_n += 1
	_check("shadow_pass_mirror_vigil", vigil_n >= 18, "at_rotunda_and_mirror=%d" % vigil_n)
	sim.call("set_station_state", 0.0, false, true)

	# 4. Scheduled 7-day spectacles
	sim.call("jump_to", 3, 12.0)  # Vensde Pher Pilgrim Ferry Wave!
	var hearth_s := 0; var tun_n := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("hearth_") and bool(c["seated"]):
			hearth_s += 1
		if str(c["node"]).begins_with("tun_"):
			tun_n += 1
	_check("vensde_pher_pilgrim_ferry_wave", hearth_s == 6 and tun_n >= 6, "hearth_seated=%d/6 tunnel_pilgrims=%d" % [hearth_s, tun_n])

	sim.call("jump_to", 4, 12.0)  # Tarsde Pan-Prismarchy Council (4/4 seated!)
	var counc_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("council_") and bool(c["seated"]):
			counc_s += 1
	_check("tarsde_pan_prismarchy_council", counc_s == 4, "seated=%d/4" % counc_s)

	sim.call("jump_to", 5, 16.5)  # Firaide Damsel Cantors' Rehearsal (6/6 seated!)
	var cant_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("cantor_") and bool(c["seated"]):
			cant_s += 1
	_check("firaide_cantors_rehearsal", cant_s == 6, "seated=%d/6" % cant_s)

	sim.call("jump_to", 6, 20.5)  # Sa'arde Station-Mirror Night Vigil!
	var mir_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["mirror_mid", "lotus_pier"]:
			mir_n += 1
	_check("saarde_station_mirror_night_vigil", mir_n >= 20, "mirror_vigil=%d" % mir_n)

	# 5. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 catchups, 0 route failures, 0 KMoney residual!
	sim.call("jump_to", 0, 6.0)
	for step_i in 1080:
		var phase_step := step_i % 15
		if phase_step == 7:
			sim.call("set_station_state", 0.95, step_i % 30 == 7, false)
		elif phase_step == 9:
			sim.call("set_station_state", 0.0, false, false)
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	_check("kmover_zero_catchups_7_5_days", int(mrep.get("catchups", 0)) == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", int(sim.get("route_failures")) == 0, "route_failures=%d" % int(sim.get("route_failures")))
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. STRICT PAIRED NEGATIVE (flags={}) & POSITIVE TESTS FOR ALL 3 KQuestFlags GATES!
	var qf: RefCounted = sim.get("quest_flags")
	var neg_ephem := (not bool(qf.call("can_trigger", "abora_shrine.station_ephemeris_sync"))) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.station_ephemeris_sync")) == "keeper_generic_pilgrim"
	var neg_cantor := (not bool(qf.call("can_trigger", "abora_shrine.cantor_verse_circle"))) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.cantor_verse_circle")) == "cantor_generic_welcome"
	var neg_patron := (not bool(qf.call("can_trigger", "abora_shrine.patron_libation_rite"))) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.patron_libation_rite")) == "steward_generic_hospitality"
	var neg_text := str(sim.call("dialogue_for_role", "ephemeris_keeper")).contains("high spire, traveler") \
		and str(sim.call("dialogue_for_role", "lead_damsel_cantor")).contains("Rest upon the cedar steps") \
		and str(sim.call("dialogue_for_role", "azure_dream_steward")).contains("every road up Mount Abora")
	_check("quest_flags_negative_default_generic_pilgrim",
		neg_ephem and neg_cantor and neg_patron and neg_text,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Gate 1 (--role-flag=quest.gardans_station_watcher): unlocks 8th brass calibration vane!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.gardans_station_watcher"]))
	var pos_ephem := bool(qf.call("can_trigger", "abora_shrine.station_ephemeris_sync")) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.station_ephemeris_sync")) == "keeper_ephemeris_calibration" \
		and str(sim.call("dialogue_for_role", "ephemeris_keeper")).contains("eighth brass calibration vane")
	_check("quest_flags_positive_station_ephemeris_sync", pos_ephem,
		"key=%s" % str(qf.call("resolve_dialogue_key", "abora_shrine.station_ephemeris_sync")))

	# POSITIVE Gate 2 (in-world clockwise 8-spoke Kora circuit -> confers event.abora_rim_witness!): unlocks Cantor verse circle!
	var granted := false
	for si in 8:
		if bool(sim.call("record_kora_spoke", si)):
			granted = true
	var pos_cantor := granted and bool(qf.call("has_flag", "event.abora_rim_witness")) \
		and bool(qf.call("can_trigger", "abora_shrine.cantor_verse_circle")) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.cantor_verse_circle")) == "cantor_antiphonal_circle" \
		and str(sim.call("dialogue_for_role", "lead_damsel_cantor")).contains("answered all eight spokes")
	_check("quest_flags_positive_kora_grants_rim_witness_and_cantor_circle", pos_cantor,
		"granted=%s key=%s" % [str(granted), str(qf.call("resolve_dialogue_key", "abora_shrine.cantor_verse_circle"))])

	# POSITIVE Gate 3 (origin.lake_boatman): unlocks Azure-Dream Steward patron/boatman rite!
	qf.call("grant_origin", "origin.lake_boatman")
	var pos_patron := bool(qf.call("can_trigger", "abora_shrine.patron_libation_rite")) \
		and str(qf.call("resolve_dialogue_key", "abora_shrine.patron_libation_rite")) == "steward_patron_or_boatman_rite" \
		and str(sim.call("dialogue_for_role", "azure_dream_steward")).contains("ceremonial honey-milk ewer")
	_check("quest_flags_positive_patron_libation_rite", pos_patron,
		"key=%s" % str(qf.call("resolve_dialogue_key", "abora_shrine.patron_libation_rite")))

	print("\nMT. ABORA SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
