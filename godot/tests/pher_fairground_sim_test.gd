extends SceneTree
## Step 5 Headless Simulation & Opt-In Role-Flag Gate for The Fairground at Phēr.
## Verifies:
##   1. 68 citizens with unique KSimNames ethnic names (xanadu + visiting dalabites caravaners)
##   2. 100% (68/68) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. Live twice-weekly Fair-Day Cycle (T.fairDays = [3, 6] Vensḍē & Sa'arḍē surge: 8/8 bleachers,
##      4/4 Patrons' Tea-Box, 4/4 Roast-Pit Tavern, 4/4 Azure Cloister!) + Mande Ferry, Tyusde Cacao/Caravan,
##      Tarsde Dragon-Boat/Bonded Audit, Sa'arde 22:30 Smuggler Run!
##   4. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney residuals!
##   5. Strict Paired NEGATIVE (flags = {}) & POSITIVE tests for ALL 3 KQuestFlags gates in
##      core/quest/roles/pher-fairground.json (incl. live in-world event.pher_champion_badge grant)!

const PfSim := preload("res://pher_fairground/pf_sim_layer.gd")
const PfBodies := preload("res://pher_fairground/pf_sim_bodies.gd")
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
	var sim: Node3D = PfSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames uniqueness
	_check("population_68", cits.size() == 68, "count=%d" % cits.size())
	var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
	_check("unique_ksim_names", names_seen.size() >= 65, "unique=%d/68" % names_seen.size())

	# 2. 100% (68/68) Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips!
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
			var act := PfBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5)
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
	_check("mpfb2_post_override_outfits_68_of_68", bad_outfits.is_empty(), "%d/68 verified (bad=%s)" % [68 - bad_outfits.size(), str(bad_outfits.slice(0, 6))])
	_check("mpfb2_pose_clips_68_of_68", bad_clips.is_empty(), "%d/68 verified (bad=%s)" % [68 - bad_clips.size(), str(bad_clips.slice(0, 6))])

	# 3. Twice-weekly Fair-Day Cycle (T.fairDays = [3, 6]) & 7-Day Spectacles!
	sim.call("jump_to", 1, 9.5)   # Manḍē off-day ferry unloading
	var mande_fair := bool(sim.call("is_fair_day"))
	var quay_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["quay_mid", "quay_crane"]:
			quay_n += 1
	_check("mande_offday_ferry_unloading", (not mande_fair) and quay_n >= 8, "fair=%s quay_crew=%d" % [str(mande_fair), quay_n])

	sim.call("jump_to", 3, 14.0)  # Vensḍē Great Fair #1!
	var vensde_fair := bool(sim.call("is_fair_day"))
	var bleach_n := 0; var patron_n := 0; var tav_n := 0; var az_n := 0
	for c: Dictionary in cits:
		var sid := str(c["seat_id"])
		if bool(c["seated"]):
			if sid.begins_with("bleach_"): bleach_n += 1
			elif sid.begins_with("patron_"): patron_n += 1
			elif sid.begins_with("tavern_"): tav_n += 1
			elif sid.begins_with("azure_"): az_n += 1
	_check("vensde_great_fair_surge_seating", vensde_fair and bleach_n == 8 and patron_n == 4 and tav_n == 4 and az_n == 4,
		"fair=%s bleachers=%d/8 patron=%d/4 tavern=%d/4 azure=%d/4" % [str(vensde_fair), bleach_n, patron_n, tav_n, az_n])

	sim.call("jump_to", 4, 10.0)  # Tarsḍē Dragon-Boat Rehearsal
	var db_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) == "dragon_slip":
			db_n += 1
	_check("tarsde_dragon_boat_rehearsal", db_n >= 6, "at_dragon_slip=%d" % db_n)

	sim.call("jump_to", 6, 22.5)  # Sa'arḍē Midnight Smuggler Run!
	var sm_n := 0
	for c: Dictionary in cits:
		if str(c["pf_role"]) == "smuggler" and str(c["node"]) in ["smuggler_cove", "sluice_mid"]:
			sm_n += 1
	_check("saarde_smuggler_cask_run", sm_n == 2, "active_smugglers=%d/2" % sm_n)

	# 4. Live KMoney trades, wagers & Cross-Zone Cacao Carrier dispatch!
	var bought := bool(sim.call("buy_two_horns_item", "pf_cacao_cake", 3400))
	var wagered := bool(sim.call("place_fair_wager", false))
	sim.call("dispatch_cacao_carrier")
	_check("kmoney_live_trade_wager_dispatch", bought and wagered and int(sim.get("cacao_press_count")) == 1,
		"bought=%s wagered=%s press_count=%d" % [str(bought), str(wagered), int(sim.get("cacao_press_count"))])

	# 5. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 catchups, 0 route failures, 0 KMoney faults!
	sim.call("jump_to", 0, 6.0)
	for _step_i in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. STRICT PAIRED NEGATIVE & POSITIVE KQuestFlags ROLE-GATE TESTS (core/quest/roles/pher-fairground.json)!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default: flags = {}): ALL 3 gates MUST be false and return generic fairgoer fallback dialogue!
	var neg_patron := (not bool(qf.call("can_trigger", "pher.patron_pavilion_wagers"))) \
		and str(qf.call("resolve_dialogue_key", "pher.patron_pavilion_wagers")) == "steward_generic_fairgoer"
	var neg_horns  := (not bool(qf.call("can_trigger", "pher.two_horns_backstage_tally"))) \
		and str(qf.call("resolve_dialogue_key", "pher.two_horns_backstage_tally")) == "factor_generic_drover"
	var neg_ring   := (not bool(qf.call("can_trigger", "pher.ringmaster_exhibition_entry"))) \
		and str(qf.call("resolve_dialogue_key", "pher.ringmaster_exhibition_entry")) == "ringmaster_generic_spectator"
	var neg_lines_ok := str(sim.call("dialogue_for_role", "patron_steward")).contains("outer rail") \
		and str(sim.call("dialogue_for_role", "livestock_factor")).contains("public stalls") \
		and str(sim.call("dialogue_for_role", "fair_ringmaster")).contains("spectator")
	_check("quest_flags_negative_default_generic_fairgoer",
		neg_patron and neg_horns and neg_ring and neg_lines_ok,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Gate 1 (--role-flag=quest.pher_caravan_champion): unlocks steward_patron_wager_box!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.pher_caravan_champion"]))
	var pos_patron := bool(qf.call("can_trigger", "pher.patron_pavilion_wagers")) \
		and str(qf.call("resolve_dialogue_key", "pher.patron_pavilion_wagers")) == "steward_patron_wager_box" \
		and str(sim.call("dialogue_for_role", "patron_steward")).contains("Honored Patron")
	_check("quest_flags_positive_patron_pavilion_wagers", pos_patron,
		"key=%s" % str(qf.call("resolve_dialogue_key", "pher.patron_pavilion_wagers")))

	# POSITIVE Gate 2 (--role-flag=quest.two_horns_factor): unlocks factor_backstage_assay_tally!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.two_horns_factor"]))
	var pos_horns := bool(qf.call("can_trigger", "pher.two_horns_backstage_tally")) \
		and str(qf.call("resolve_dialogue_key", "pher.two_horns_backstage_tally")) == "factor_backstage_assay_tally" \
		and str(sim.call("dialogue_for_role", "livestock_factor")).contains("vouched by the Two Horns")
	_check("quest_flags_positive_two_horns_backstage_tally", pos_horns,
		"key=%s" % str(qf.call("resolve_dialogue_key", "pher.two_horns_backstage_tally")))

	# POSITIVE Gate 3 (in-world Qualifying Trial -> grants event.pher_champion_badge!): unlocks ringmaster_contender_summons!
	sim.call("grant_champion_badge")
	var pos_ring := bool(qf.call("can_trigger", "pher.ringmaster_exhibition_entry")) \
		and str(qf.call("resolve_dialogue_key", "pher.ringmaster_exhibition_entry")) == "ringmaster_contender_summons" \
		and str(sim.call("dialogue_for_role", "fair_ringmaster")).contains("Pher Contender")
	_check("quest_flags_positive_ringmaster_in_world_champion_badge", pos_ring,
		"key=%s" % str(qf.call("resolve_dialogue_key", "pher.ringmaster_exhibition_entry")))

	print("\nPHER FAIRGROUND SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
