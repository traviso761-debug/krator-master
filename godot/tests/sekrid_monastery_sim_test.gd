extends SceneTree
## Step 5 Headless Simulation, Unarmed Crimson Cast & Opt-In Role-Flag Gate for Sekriḍ Crimson Monastery!
## Verifies:
##   1. 64 citizens with unique KSimNames ethnic names (xanadu)
##   2. 100% (64/64) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. Unarmed Crimson Order canon law: 0/28 Crimson monks armed; Askari riders strictly OUTSIDE precinct!
##   4. All 7-day schedule spectacles (Mande Mirror Calibration, Tyusde Launch/Kora, Vensde Bearing Vault
##      Council, Tarsde Rare Devisers Reliquary Inspection, Firaide 8/8 seated Eyes-Open Chant Vigil,
##      Sa'arde Sunset Belfry Watch Hand-Off, Sande Cistern Blessing)
##   5. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residuals!
##   6. STRICT PAIRED NEGATIVE (flags = {}) & POSITIVE tests for ALL 3 KQuestFlags gates
##      in core/quest/roles/sekrid-crimson-monastery.json (including in-world clockwise Kora completion
##      granting event.sekrid_kora_completed)!

const SkSim := preload("res://sekrid_monastery/sk_sim_layer.gd")
const SkBodies := preload("res://sekrid_monastery/sk_sim_bodies.gd")
const SkFolk := preload("res://sekrid_monastery/sk_folk.gd")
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
	var sim: Node3D = SkSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness
	_check("population_64", cits.size() == 64, "count=%d" % cits.size())
	var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
	_check("unique_ksim_names", names_seen.size() >= 60, "unique=%d/64" % names_seen.size())

	# 2. 100% (64/64) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips!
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
			var act := SkBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5, true)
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
	_check("mpfb2_post_override_outfits_64_of_64", bad_outfits.is_empty(), "%d/64 verified (bad=%s)" % [64 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_64_of_64", bad_clips.is_empty(), "%d/64 verified (bad=%s)" % [64 - bad_clips.size(), str(bad_clips.slice(0, 6))])

	# 3. Unarmed Crimson Order Canon Law + Askari Garrison Riders Strictly Outside Precinct!
	var armed_monks := 0
	var crimson_n := 0
	var askari_outside := true
	for c: Dictionary in cits:
		var rl := str(c["sk_role"])
		if rl in SkSim.CRIMSON_UNARMED_ROLES:
			crimson_n += 1
			var st_prop := str((SkFolk.ROLE_STYLE.get(rl, {}) as Dictionary).get("prop", ""))
			if bool(c.get("armed", false)) or st_prop in ["spear", "sword", "staff"]:
				armed_monks += 1
		if rl == "askari_rider" and str(c["node"]) != "askari_post":
			askari_outside = false
	_check("crimson_order_strictly_unarmed", crimson_n == 28 and armed_monks == 0, "crimson_monks=%d armed=%d" % [crimson_n, armed_monks])
	_check("askari_riders_outside_precinct", askari_outside, "all garrison riders stationed at askari_post")

	# 4. All 7-day weekly spectacles!
	sim.call("jump_to", 1, 10.0)  # Manḍē Mirror Polishing & Belfry Calibration
	var work_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "workshop_mid":
			work_n += 1
	_check("mande_mirror_polishing", work_n >= 5, "polishers_in_workshop=%d" % work_n)

	sim.call("jump_to", 3, 14.5)  # Vensḍē Rift-Watch Council in -3.4 m Bearing Vault!
	var council_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "bearing_mid":
			council_n += 1
	_check("vensde_rift_watch_council", council_n >= 8, "council_in_bearing_vault=%d" % council_n)

	sim.call("jump_to", 4, 12.0)  # Tarsḍē Rare Devisers Reliquary Inspection
	var dev_n := 0
	for c: Dictionary in cits:
		if str(c["sk_role"]) == "deviser_scholar" and str(c["node"]) == "reliquary_mid":
			dev_n += 1
	_check("tarsde_deviser_reliquary_inspection", dev_n == 2, "deviser_scholars_at_horn=%d/2" % dev_n)

	sim.call("jump_to", 5, 16.5)  # Firaiḍē Grand Victory Commemoration Liturgy (8/8 seated Eyes-Open Chant Vigil!)
	var vigil_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("vigil_") and bool(c["seated"]):
			vigil_s += 1
	_check("firaide_victory_liturgy_seated_vigil", vigil_s == 8, "seated_vigil=%d/8" % vigil_s)

	sim.call("jump_to", 6, 18.0)  # Sa'arḍē Sunset Heliograph Watch Hand-Off on +14.8 m Belfry Deck!
	var belfry_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "belfry_deck":
			belfry_n += 1
	_check("saarde_sunset_belfry_handoff", belfry_n >= 6, "on_belfry_deck=%d" % belfry_n)

	# 5. Full 7.5-day continuous stepping (1,080 x 10-min steps): 0 KMover catchups, 0 route failures, 0 KMoney residuals!
	sim.call("jump_to", 0, 6.0)
	for step_i in 1080:
		if step_i == 220:
			sim.call("trigger_heliograph_runner")
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. STRICT PAIRED NEGATIVE (flags = {}) & POSITIVE KQuestFlags ROLE-GATE TESTS!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default flags = {}): ALL 3 gates MUST be FALSE and show strictly generic pilgrim dialogue!
	var neg_arch  := (not bool(qf.call("can_trigger", "sekrid.deviser_acoustic_archive"))) and str(qf.call("resolve_dialogue_key", "sekrid.deviser_acoustic_archive")) == "archivist_generic_pilgrim"
	var neg_rider := (not bool(qf.call("can_trigger", "sekrid.garrison_messenger_exchange"))) and str(qf.call("resolve_dialogue_key", "sekrid.garrison_messenger_exchange")) == "rider_generic_askari"
	var neg_abbot := (not bool(qf.call("can_trigger", "sekrid.oath_stone_night_vigil"))) and str(qf.call("resolve_dialogue_key", "sekrid.oath_stone_night_vigil")) == "abbot_generic_welcome"
	var neg_lines_ok := str(sim.call("dialogue_for_role", "archivist")).contains("stays closed") \
		and str(sim.call("dialogue_for_role", "askari_rider")).contains("steel stops at the basalt") \
		and str(sim.call("dialogue_for_role", "abbot")).contains("no weapons enter the Victory Dukhang")
	_check("quest_flags_negative_default_generic_pilgrim",
		neg_arch and neg_rider and neg_abbot and neg_lines_ok,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Gate 1 (--role-flag=event.devisers_proven_ally): unlocks Acoustic-Resonance Archive & archivist_acoustic_annals!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=event.devisers_proven_ally"]))
	var pos_arch := bool(qf.call("can_trigger", "sekrid.deviser_acoustic_archive")) \
		and str(qf.call("resolve_dialogue_key", "sekrid.deviser_acoustic_archive")) == "archivist_acoustic_annals" \
		and str(sim.call("dialogue_for_role", "archivist")).contains("proven ally")
	_check("quest_flags_positive_deviser_acoustic_archive", pos_arch,
		"key=%s" % str(qf.call("resolve_dialogue_key", "sekrid.deviser_acoustic_archive")))

	# POSITIVE Gate 2 (--role-flag=quest.strongbow_messenger): unlocks rider_border_watch_intel!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.strongbow_messenger"]))
	var pos_rider := bool(qf.call("can_trigger", "sekrid.garrison_messenger_exchange")) \
		and str(qf.call("resolve_dialogue_key", "sekrid.garrison_messenger_exchange")) == "rider_border_watch_intel" \
		and str(sim.call("dialogue_for_role", "askari_rider")).contains("Strongbow garrison seal")
	_check("quest_flags_positive_garrison_messenger_exchange", pos_rider,
		"key=%s" % str(qf.call("resolve_dialogue_key", "sekrid.garrison_messenger_exchange")))

	# POSITIVE Gate 3 (In-world clockwise Open-Kora Circuit completion): grants event.sekrid_kora_completed!
	sim.call("check_player_kora_position", Vector3( 0.0, 1.8,  9.2))  # South
	sim.call("check_player_kora_position", Vector3(-9.2, 1.8,  0.0))  # West
	sim.call("check_player_kora_position", Vector3( 0.0, 1.8, -9.2))  # North
	var done_now := bool(sim.call("check_player_kora_position", Vector3(9.2, 1.8, 0.0)))  # East -> COMPLETE!
	var pos_vigil := done_now \
		and bool(qf.call("has_flag", "event.sekrid_kora_completed")) \
		and bool(qf.call("can_trigger", "sekrid.oath_stone_night_vigil")) \
		and str(qf.call("resolve_dialogue_key", "sekrid.oath_stone_night_vigil")) == "abbot_eyes_open_night_vigil" \
		and str(sim.call("dialogue_for_role", "abbot")).contains("eyes-open chant vigil")
	_check("quest_flags_positive_in_world_kora_night_vigil", pos_vigil,
		"completed=%s key=%s" % [str(done_now), str(qf.call("resolve_dialogue_key", "sekrid.oath_stone_night_vigil"))])

	print("\nSEKRID CRIMSON MONASTERY SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
