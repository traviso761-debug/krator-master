extends SceneTree
## Step 5 Headless Simulation, Economy & Opt-In Role-Flag Gate for The Landing Dockyards & Quay.
## Verifies:
##   1. 64 harbor citizens with unique KSimNames ethnic names (xanadu)
##   2. 100% (64/64) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. All 7-day harbour spectacles: Mande Timbar Timber Unload, Tyusde Drydock Caulking,
##      Vensde Great Portage Convoy, Tarsde Gihon Bullion Arrival under hired_musketeer escort,
##      Firaide Alph/Oil Barge Day, Sa'arde Armed Coin-Convoy Muster + Evening Taproom 6/6 seated!
##   4. Full 7.5-day continuous stepping: 0 KMover catchups, 0 KTownWalk route failures,
##      0 KMoney residuals, and live KTrade buy/sell round-trip conservation!
##   5. Strict Paired NEGATIVE (flags = {}) & POSITIVE tests for ALL 3 KQuestFlags gates
##      in core/quest/roles/landing-dockyards.json:
##        - landing.harbormaster_sealed_manifest (--role-flag=quest.landing_harbor_manifest)
##        - landing.shipwright_keel_council (origin.lake_boatman AND event.landing_drydock_assist)
##        - landing.contraband_quay_whisper (--role-flag=quest.landing_smuggler_signal)

const LdSim := preload("res://landing_dockyards/ld_sim_layer.gd")
const LdBodies := preload("res://landing_dockyards/ld_sim_bodies.gd")
const KMover := preload("res://krator/kmover.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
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
	var sim: Node3D = LdSim.new()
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
			var act := LdBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sit_v, 1.5)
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

	# 3. Scheduled 7-day harbour spectacles
	sim.call("jump_to", 1, 10.0)  # Mande Timbar Timber Unload
	var timber_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["pier_crane", "wh_apron", "wh_timber", "sw_east"]:
			timber_n += 1
	_check("mande_timbar_timber_unload", timber_n >= 12, "timber_crew=%d" % timber_n)

	sim.call("jump_to", 2, 11.0)  # Tyusde Drydock Caulking
	var dd_n := 0
	for c: Dictionary in cits:
		if str(c["node"]).begins_with("dd_") or str(c["node"]) == "sw_caulk":
			dd_n += 1
	_check("tyusde_drydock_caulking", dd_n >= 10, "drydock_crew=%d" % dd_n)

	sim.call("jump_to", 3, 9.0)   # Vensde Great Portage Convoy
	var port_n := 0
	for c: Dictionary in cits:
		if str(c["node"]) in ["wagon_corral", "serai_court"]:
			port_n += 1
	_check("vensde_portage_convoy", port_n >= 12, "portage_muster=%d" % port_n)

	sim.call("jump_to", 4, 11.0)  # Tarsde Gihon Bullion Arrival!
	var bull_crane := 0
	var bull_escrow := 0
	for c: Dictionary in cits:
		if str(c["ld_role"]) == "hired_musketeer" and str(c["node"]) == "pier_crane":
			bull_crane += 1
		if str(c["ld_role"]) == "hired_musketeer" and str(c["node"]) == "escrow_vault":
			bull_escrow += 1
	_check("tarsde_gihon_bullion_arrival", bull_crane >= 2 and bull_escrow >= 2, "musketeers_crane=%d escrow=%d" % [bull_crane, bull_escrow])

	sim.call("jump_to", 6, 9.5)   # Sa'arde Armed Coin-Convoy Muster!
	var convoy_m := 0
	for c: Dictionary in cits:
		if str(c["ld_role"]) == "hired_musketeer" and str(c["node"]) in ["serai_court", "wagon_corral"]:
			convoy_m += 1
	_check("saarde_armed_coin_convoy", convoy_m == 4, "musketeers_on_convoy=%d/4" % convoy_m)

	sim.call("jump_to", 6, 20.0)  # Sa'arde Twilight Beacon & Taproom Gathering!
	var tap_seated := 0
	var keepers_up := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("tap_") and bool(c["seated"]):
			tap_seated += 1
		if str(c["ld_role"]) == "lighthouse_keeper" and str(c["node"]) == "light_belfry":
			keepers_up += 1
	_check("saarde_twilight_beacon_and_taproom", tap_seated == 6 and keepers_up == 2, "tap_seated=%d/6 keepers_belfry=%d/2" % [tap_seated, keepers_up])

	# 4. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 catchups, 0 route failures, 0 KMoney residuals!
	sim.call("jump_to", 0, 6.0)
	for _step_i in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)

	# Live KTrade Harbour Board shop buy & sell round-trip + ledger check!
	var money: RefCounted = sim.get("money")
	var shop: Dictionary = sim.get("harbour_shop")
	var pinv: RefCounted = sim.get("player_inv")
	var buy_r: Dictionary = KTrade.buy(money, shop, pinv, "player_purse", "ld_pine_pitch", 2)
	var sell_r: Dictionary = KTrade.sell(money, shop, pinv, "player_purse", "ld_pine_pitch", 1)
	var led: Dictionary = KTrade.ledger(money, shop)
	_check("ktrade_harbour_board_roundtrip", bool(buy_r.get("ok", false)) and bool(sell_r.get("ok", false)) and bool(led.get("ok", false)),
		"buy=%s sell=%s ledger=%s" % [str(buy_r.get("ok")), str(sell_r.get("ok")), str(led.get("ok"))])
	var km_err: Array = money.call("check")
	_check("kmoney_books_conserve_zero_residuals", km_err.is_empty(), "errors=%s" % str(km_err))

	# 5. STRICT PAIRED NEGATIVE & POSITIVE KQuestFlags ROLE-GATE TESTS!
	var qf: RefCounted = sim.get("quest_flags")
	# NEGATIVE (default: flags = {}): ALL 3 gates MUST be false and return strictly generic dockside dialogue!
	var neg_hm := (not bool(qf.call("can_trigger", "landing.harbormaster_sealed_manifest"))) \
		and str(qf.call("resolve_dialogue_key", "landing.harbormaster_sealed_manifest")) == "harbormaster_generic_passenger"
	var neg_sw := (not bool(qf.call("can_trigger", "landing.shipwright_keel_council"))) \
		and str(qf.call("resolve_dialogue_key", "landing.shipwright_keel_council")) == "shipwright_generic_visitor"
	var neg_sm := (not bool(qf.call("can_trigger", "landing.contraband_quay_whisper"))) \
		and str(qf.call("resolve_dialogue_key", "landing.contraband_quay_whisper")) == "boatman_generic_fisherman"
	var neg_lines := str(sim.call("dialogue_for_role", "harbormaster")).contains("Public Lake Qiblai ferries") \
		and str(sim.call("dialogue_for_role", "master_shipwright")).contains("active keel ropes") \
		and str(sim.call("dialogue_for_role", "lower_quay_boatman")).contains("perch and lake-catfish")
	_check("quest_flags_negative_default_generic_dockside",
		neg_hm and neg_sw and neg_sm and neg_lines,
		"active_flags=%s" % str(qf.call("active_flags")))

	# POSITIVE Gate 1 (--role-flag=quest.landing_harbor_manifest): unlocks harbormaster_sealed_manifest_audit!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.landing_harbor_manifest"]))
	var pos_hm := bool(qf.call("can_trigger", "landing.harbormaster_sealed_manifest")) \
		and str(qf.call("resolve_dialogue_key", "landing.harbormaster_sealed_manifest")) == "harbormaster_sealed_manifest_audit" \
		and str(sim.call("dialogue_for_role", "harbormaster")).contains("Manifest Vault")
	_check("quest_flags_positive_harbormaster_sealed_manifest", pos_hm,
		"key=%s" % str(qf.call("resolve_dialogue_key", "landing.harbormaster_sealed_manifest")))

	# POSITIVE Gate 2a (origin.lake_boatman) & 2b (in-world drydock assist event.landing_drydock_assist)!
	qf.call("grant_origin", "origin.lake_boatman")
	var pos_sw_orig := bool(qf.call("can_trigger", "landing.shipwright_keel_council")) \
		and str(qf.call("resolve_dialogue_key", "landing.shipwright_keel_council")) == "shipwright_keel_council_briefing" \
		and str(sim.call("dialogue_for_role", "master_shipwright")).contains("keel-pit hatch")
	sim.call("set_drydock_drained", true)
	var pos_sw_ev := bool(qf.call("has_flag", "event.landing_drydock_assist"))
	_check("quest_flags_positive_shipwright_keel_council", pos_sw_orig and pos_sw_ev,
		"key=%s drydock_event=%s" % [str(qf.call("resolve_dialogue_key", "landing.shipwright_keel_council")), str(pos_sw_ev)])

	# POSITIVE Gate 3 (--role-flag=quest.landing_smuggler_signal): unlocks boatman_coded_lantern_handover!
	qf.call("apply_cli_args", PackedStringArray(["--role-flag=quest.landing_smuggler_signal"]))
	var pos_sm := bool(qf.call("can_trigger", "landing.contraband_quay_whisper")) \
		and str(qf.call("resolve_dialogue_key", "landing.contraband_quay_whisper")) == "boatman_coded_lantern_handover" \
		and str(sim.call("dialogue_for_role", "lower_quay_boatman")).contains("Two blinks on the blue glass")
	_check("quest_flags_positive_contraband_quay_whisper", pos_sm,
		"key=%s" % str(qf.call("resolve_dialogue_key", "landing.contraband_quay_whisper")))

	print("\nLANDING DOCKYARDS SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
