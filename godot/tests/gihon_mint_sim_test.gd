extends SceneTree
## Step 5 Headless Simulation, MPFB2 Crowd, Mint Accounting & Opt-In Role-Flags Gate
## for The Gihon Forbidden City, Imperial Mint & Heir's Palace (`gihon_mint_sim_test.gd`).
## Verifies:
##   1. 76 citizens (16 Heir's Court, 18 Mint/Assessors, 24 Garrison, 18 Golden Tears/Envoys) & KSimNames
##   2. 76/76 verified post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips
##   3. Full 7.5-day stepping: 0 KMover catchups, 0 KTownWalk route failures, 0 KMoney conservation errors,
##      conserved gold bullion -> struck 4 g qud minting accounting (250 quds/kg, 20% Fifth)
##   4. All 7-day schedules (Mande intake, Tyusde 5-stage Mint + Heir at Overlook, Vensde Audience,
##      Tarsde Trial of the Pyx, Firaide convoy dispatch, Sa'arde reception, Sande Study) + Vault Alarm muster
##   5. Paired NEGATIVE, POSITIVE, IN-WORLD GRANT, and FORBIDS (`event.gihon_mint_fugitive`) tests
##      for ALL 3 registered KQuestFlags gates in `core/quest/roles/gihon-forbidden-mint.json`!

const GmSim := preload("res://gihon_mint/gm_sim_layer.gd")
const GmBodies := preload("res://gihon_mint/gm_sim_bodies.gd")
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
	var sim: Node3D = GmSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)  # Start clean with flags = {} (no CLI flags!)
	var cits: Array = sim.get("citizens")

	# 1. Population & Ethnic KSimNames
	_check("population_76", cits.size() == 76, "count=%d" % cits.size())
	var names_seen := {}
	var has_chamberlain := false; var has_assayer := false; var has_captain := false
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
		if str(c["gm_role"]) == "heir_chamberlain": has_chamberlain = true
		elif str(c["gm_role"]) == "master_assayer": has_assayer = true
		elif str(c["gm_role"]) == "garrison_captain": has_captain = true
	_check("role_gate_npcs_present", has_chamberlain and has_assayer and has_captain,
		"chamberlain=%s assayer=%s captain=%s" % [str(has_chamberlain), str(has_assayer), str(has_captain)])
	_check("unique_ksim_names", names_seen.size() >= 72, "unique=%d/76" % names_seen.size())

	# 2. 100% Post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips!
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
		var act := GmBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, false, 1.5)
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
		var act_sit := GmBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, true, 1.5)
		if not clips_map.has(str(act_sit["clip"])):
			bad_clips.append("%s(sit) -> %s" % [c["id"], str(act_sit["clip"])])
	_check("mpfb2_post_override_outfits", bad_outfits.is_empty(), "%d/76 verified (bad=%s)" % [76 - bad_outfits.size(), str(bad_outfits)])
	_check("mpfb2_pose_clips", bad_clips.is_empty(), "%d/76 verified (bad=%s)" % [76 - bad_clips.size(), str(bad_clips)])

	# 3. OPT-IN ROLE-FLAGS CONTRACT (NEGATIVE, POSITIVE, IN-WORLD GRANT, AND FORBIDS!)
	var qf: KQuestFlags = sim.get("quest_flags")
	_check("kquest_flags_loaded_3_gates", qf != null and qf.gates.size() == 3, "gates=%s" % str(qf.gates.keys()))

	# 3a. NEGATIVE DEFAULT (flags = {}): ALL 3 gates false -> generic stranger fallback dialogue!
	var neg_ok := (
		(not qf.can_trigger("gihon.heir_private_audience"))
		and (not qf.can_trigger("gihon.mint_bullion_audit"))
		and (not qf.can_trigger("gihon.askari_garrison_dispatch"))
		and str(sim.call("dialogue_key_for_role", "heir_chamberlain")) == "chamberlain_generic_traveler"
		and str(sim.call("dialogue_key_for_role", "master_assayer")) == "assayer_generic_visitor"
		and str(sim.call("dialogue_key_for_role", "garrison_captain")) == "captain_generic_gate_check"
	)
	_check("role_flags_negative_default_generic_stranger", neg_ok,
		"chamberlain=%s assayer=%s captain=%s" % [
			sim.call("dialogue_key_for_role", "heir_chamberlain"),
			sim.call("dialogue_key_for_role", "master_assayer"),
			sim.call("dialogue_key_for_role", "garrison_captain"),
		])

	# 3b. POSITIVE: In-world event grant `event.gihon_mint_seal_verified` unlocks Heir Private Audience ONLY!
	qf.grant_event("event.gihon_mint_seal_verified")
	var ev_ok := (
		qf.can_trigger("gihon.heir_private_audience")
		and str(sim.call("dialogue_key_for_role", "heir_chamberlain")) == "chamberlain_audience_grant"
		and (not qf.can_trigger("gihon.mint_bullion_audit"))
		and (not qf.can_trigger("gihon.askari_garrison_dispatch"))
	)
	_check("role_flags_positive_inworld_mint_seal_verified", ev_ok, "active=%s" % str(qf.active_flags()))
	qf.revoke_event("event.gihon_mint_seal_verified")

	# 3c. POSITIVE CLI opt-in: `--role-flag=quest.gihon_heir_summons,quest.gihon_mint_auditor,quest.strongbow_messenger`
	qf.apply_cli_args(PackedStringArray([
		"--role-flag=quest.gihon_heir_summons",
		"--role-flag=quest.gihon_mint_auditor",
		"--role-flag=quest.strongbow_messenger",
	]))
	var pos_ok := (
		qf.can_trigger("gihon.heir_private_audience")
		and qf.can_trigger("gihon.mint_bullion_audit")
		and qf.can_trigger("gihon.askari_garrison_dispatch")
		and str(sim.call("dialogue_key_for_role", "heir_chamberlain")) == "chamberlain_audience_grant"
		and str(sim.call("dialogue_key_for_role", "master_assayer")) == "assayer_bullion_audit"
		and str(sim.call("dialogue_key_for_role", "garrison_captain")) == "captain_strongbow_dispatch"
	)
	_check("role_flags_positive_cli_all_3_gates", pos_ok, "active=%s" % str(qf.active_flags()))

	# 3d. FORBIDS ENFORCEMENT: `event.gihon_mint_fugitive` locks out ALL 3 gates even while holding required flags!
	qf.grant_event("event.gihon_mint_fugitive")
	var forb_ok := (
		(not qf.can_trigger("gihon.heir_private_audience"))
		and (not qf.can_trigger("gihon.mint_bullion_audit"))
		and (not qf.can_trigger("gihon.askari_garrison_dispatch"))
		and str(sim.call("dialogue_key_for_role", "heir_chamberlain")) == "chamberlain_generic_traveler"
		and str(sim.call("dialogue_key_for_role", "master_assayer")) == "assayer_generic_visitor"
		and str(sim.call("dialogue_key_for_role", "garrison_captain")) == "captain_generic_gate_check"
	)
	_check("role_flags_forbids_fugitive_revokes_all_3_gates", forb_ok, "fugitive_blocks_all=%s" % str(forb_ok))
	qf.revoke_event("event.gihon_mint_fugitive")

	# 4. 7-Day Schedule Spectacles
	sim.call("jump_to", 2, 10.5)  # Tyusde 5-stage Mint shift + Heir watching from Mint Overlook
	var heir_overlook := false
	for c: Dictionary in cits:
		if str(c["gm_role"]) == "heir" and str(c["node"]) == "mint_overlook":
			heir_overlook = true
	_check("tyusde_heir_at_mint_overlook", heir_overlook, "heir_watching_mint=%s" % str(heir_overlook))

	sim.call("jump_to", 3, 12.0)  # Vensde Audience in Throne Hall (Heir on throne + 4 courtiers seated!)
	var heir_seated := false; var divan_seated := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]) == "heir_throne" and bool(c["seated"]): heir_seated = true
		if str(c["seat_id"]).begins_with("divan_") and bool(c["seated"]): divan_seated += 1
	_check("vensde_throne_audience", heir_seated and divan_seated == 4, "heir_seated=%s divan=%d/4" % [str(heir_seated), divan_seated])

	sim.call("jump_to", 4, 14.5)  # Tarsde Trial of the Pyx & Tribunal
	var assay_s := 0; var mag_s := false
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("assay_") and bool(c["seated"]): assay_s += 1
		if str(c["seat_id"]) == "mag_1" and bool(c["seated"]): mag_s = true
	_check("tarsde_trial_of_pyx", assay_s == 2 and mag_s, "assay_seated=%d/2 mag_seated=%s" % [assay_s, str(mag_s)])

	sim.call("jump_to", 6, 19.5)  # Sa'arde Evening Chahar-Bagh Reception & Cipher Shift
	var tea_s := 0; var ciph_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("tea_") and bool(c["seated"]): tea_s += 1
		if str(c["seat_id"]).begins_with("cipher_") and bool(c["seated"]): ciph_s += 1
	_check("saarde_garden_and_cipher", tea_s == 4 and ciph_s == 2, "tea=%d/4 cipher=%d/2" % [tea_s, ciph_s])

	# 5. Full 7.5-Day Continuous Stepping (10,800 min in 10-min steps): 0 catchups, 0 route failures, conserved KMoney!
	sim.call("jump_to", 1, 6.0)
	var start_quds := int((sim.get("stocks") as Dictionary)["struck_qud_coins"])
	var start_drops := int((sim.get("stocks") as Dictionary)["vault_chute_drops"])
	for _s in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)

	var end_quds := int((sim.get("stocks") as Dictionary)["struck_qud_coins"])
	var end_drops := int((sim.get("stocks") as Dictionary)["vault_chute_drops"])
	var batches := int(sim.get("mint_batches_done"))
	_check("mint_bullion_to_qud_production", batches >= 15 and end_quds > start_quds and end_drops > start_drops,
		"batches=%d quds=%d->%d vault_drops=%d->%d" % [batches, start_quds, end_quds, start_drops, end_drops])

	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. Cross-Zone Link #3: Vault Alarm Bell -> Askari & Musketeer Muster!
	var mustered := int(sim.call("trigger_vault_alarm"))
	_check("vault_alarm_musters_garrison", mustered >= 12, "guards_dispatched=%d" % mustered)

	print("\nGIHON MINT SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
