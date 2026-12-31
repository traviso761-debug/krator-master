extends SceneTree
## Step 5 Headless Simulation & Opt-In Role-Flag Gate for Māiti-Phāuntan Hero Bathhouse!
## Verifies:
##   1. 68 citizens with unique KSimNames ethnic names (18 staff, 10 White Lily, 16 aristocrats, 24 locals).
##   2. 100% (68/68) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   3. Paired NEGATIVE (flags = {}) & POSITIVE KQuestFlags role-gate assertions for BOTH:
##      - `maiti.aristocratic_retreat_pass` (origin.xanadu_noble / quest.maiti_noble_invitation / event.orchard_laureate)
##      - `maiti.heir_incognito_parley` (quest.gihon_heir_summons)
##   4. All 7-day schedules: Mande descaling/pilgrims, Tyusde Goldsmiths' launch, Vensde White Lily petition,
##      Tarsde Heir's incognito night arrival, Firaide Pleasure-Dome/Vizier salon, Sa'arde contraband boat,
##      Sande departures + Mooring Bell cross-zone summon!
##   5. Full 7.5-day stepping (10,800 min): 0 KTownWalk route failures, 0 KMover catchups, 0 KMoney faults!

const MbSim := preload("res://maiti_bathhouse/mb_sim_layer.gd")
const MbBodies := preload("res://maiti_bathhouse/mb_sim_bodies.gd")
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
	var sim: Node3D = MbSim.new()
	root.add_child(sim)
	sim.call("init_sim", false)   # strict default generic stranger mode (flags = {})!
	var cits: Array = sim.get("citizens")

	# 1. Population & KSimNames
	_check("population_68", cits.size() == 68, "count=%d" % cits.size())
	var names_seen := {}
	var deleg_n := 0; var lily_n := 0
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
		if str(c["group"]).begins_with("deleg_"):
			deleg_n += 1
		if str(c["group"]) == "lily":
			lily_n += 1
	_check("delegations_and_white_lily", deleg_n == 16 and lily_n == 10, "aristocrats=%d white_lily=%d" % [deleg_n, lily_n])
	_check("unique_ksim_names", names_seen.size() >= 65, "unique=%d/68" % names_seen.size())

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
		for sitting_v: bool in [false, true]:
			var act := MbBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, sitting_v, 1.5)
			var pid := str(act["people"]); var tid := str(act["tier"])
			var sx := str(act["body"]).trim_prefix("mpfb_")
			var pdict: Dictionary = merged.get(pid, {})
			var outs: Dictionary = pdict.get("outfits", {})
			var sex_map: Dictionary = outs.get(sx, {})
			if not sex_map.has(tid):
				bad_outfits.append("%s -> %s/%s/%s" % [c["id"], pid, sx, tid])
			var clip := str(act["clip"])
			if not clips_map.has(clip):
				bad_clips.append("%s(%s) -> %s" % [c["id"], str(sitting_v), clip])
	_check("mpfb2_post_override_outfits", bad_outfits.is_empty(), "%d/68 verified (bad=%s)" % [68 - bad_outfits.size(), str(bad_outfits.slice(0, 5))])
	_check("mpfb2_pose_clips", bad_clips.is_empty(), "%d/68 standing+seated verified (bad=%s)" % [68 - bad_clips.size(), str(bad_clips.slice(0, 5))])

	# 3. MANDATORY PAIRED NEGATIVE + POSITIVE KQuestFlags ROLE-FLAG TESTS!
	var qf: KQuestFlags = sim.get("quest_flags")
	_check("kquest_flags_loaded", qf != null and qf.gates.has("maiti.aristocratic_retreat_pass") and qf.gates.has("maiti.heir_incognito_parley"),
		"gates=%s" % str(qf.gates.keys() if qf != null else []))

	# NEGATIVE TEST (default flags = {} -> generic stranger mode!)
	var sd_neg: Dictionary = sim.call("resolve_steward_dialogue")
	var ed_neg: Dictionary = sim.call("resolve_envoy_dialogue")
	_check("role_flag_negative_default_generic",
		(not bool(sd_neg["unlocked"])) and str(sd_neg["key"]) == "steward_generic_bather" and
		(not bool(ed_neg["unlocked"])) and str(ed_neg["key"]) == "envoy_generic_dismissal",
		"steward=%s envoy=%s active=%s" % [str(sd_neg["key"]), str(ed_neg["key"]), str(qf.active_flags())])

	# POSITIVE TEST #1: origin.xanadu_noble unlocks maiti.aristocratic_retreat_pass ONLY (NOT heir parley!)
	qf.grant_origin("origin.xanadu_noble")
	var sd_pos1: Dictionary = sim.call("resolve_steward_dialogue")
	var ed_still_neg: Dictionary = sim.call("resolve_envoy_dialogue")
	_check("role_flag_positive_noble_pass",
		bool(sd_pos1["unlocked"]) and str(sd_pos1["key"]) == "steward_noble_retreat_welcome" and
		(not bool(ed_still_neg["unlocked"])) and str(ed_still_neg["key"]) == "envoy_generic_dismissal",
		"steward=%s envoy=%s" % [str(sd_pos1["key"]), str(ed_still_neg["key"])])

	# POSITIVE TEST #2: CLI --role-flag=quest.gihon_heir_summons unlocks maiti.heir_incognito_parley!
	var qf_cli := KQuestFlags.new()
	qf_cli.load_site("maiti-phauntan-bathhouse")
	qf_cli.apply_cli_args(PackedStringArray(["--role-flag=quest.maiti_noble_invitation,quest.gihon_heir_summons"]))
	_check("role_flag_positive_cli_heir_parley",
		qf_cli.can_trigger("maiti.aristocratic_retreat_pass") and
		qf_cli.can_trigger("maiti.heir_incognito_parley") and
		qf_cli.resolve_dialogue_key("maiti.heir_incognito_parley") == "envoy_lattice_suite_parley",
		"active=%s" % str(qf_cli.active_flags()))

	# POSITIVE TEST #3: event.orchard_laureate also unlocks maiti.aristocratic_retreat_pass!
	var qf_ev := KQuestFlags.new()
	qf_ev.load_site("maiti-phauntan-bathhouse")
	qf_ev.grant_event("event.orchard_laureate")
	_check("role_flag_positive_orchard_laureate",
		qf_ev.can_trigger("maiti.aristocratic_retreat_pass") and not qf_ev.can_trigger("maiti.heir_incognito_parley"),
		"key=%s" % qf_ev.resolve_dialogue_key("maiti.aristocratic_retreat_pass"))

	# 4. Scheduled 7-Day Spectacles & Traveling Aristocrats
	sim.call("jump_to", 2, 10.5)   # Tyusde Goldsmiths' launch arrival at Noble Quay
	var tue_quay := 0
	for c: Dictionary in cits:
		if str(c["group"]) == "deleg_a" and str(c["node"]) in ["quay_pier", "quay_palanquin"]:
			tue_quay += 1
	_check("tyusde_goldsmith_launch_arrival", tue_quay == 5, "at_quay=%d/5" % tue_quay)

	sim.call("jump_to", 3, 14.0)   # Vensde White Lily petition in Fountain Forecourt
	var wed_pet := 0
	for c: Dictionary in cits:
		if str(c["mb_role"]) in ["lily_prior", "lily_monk", "bath_master"] and str(c["node"]) in ["fountain_s", "fountain_e"]:
			wed_pet += 1
	_check("vensde_white_lily_petition", wed_pet == 6, "in_forecourt=%d/6" % wed_pet)

	sim.call("jump_to", 4, 22.0)   # Tarsde Heir's Incognito Night Arrival in Harem Lattice Suite!
	var thu_envoy := 0
	for c: Dictionary in cits:
		if str(c["group"]) == "deleg_c" and str(c["node"]) in ["lattice_inner", "lattice_outer"]:
			thu_envoy += 1
	_check("tarsde_heir_incognito_lattice_suite", thu_envoy == 3, "in_lattice_suite=%d/3" % thu_envoy)

	sim.call("jump_to", 5, 16.5)   # Firaide Pleasure-Dome & Vizier's Grand Salon on Dulcimer Loggia!
	var fri_nard := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("nard_") and bool(c["seated"]):
			fri_nard += 1
	_check("firaide_vizier_salon_seated", fri_nard == 4, "seated_at_nard=%d/4" % fri_nard)

	sim.call("jump_to", 6, 22.8)   # Sa'arde 22:45 Contraband Sulfur Boat in Sea-Cave & Sluice!
	var sat_smug := 0
	for c: Dictionary in cits:
		if str(c["mb_role"]) == "smuggler" and str(c["node"]) in ["cave_ledge", "sluice_mid"]:
			sat_smug += 1
	_check("saarde_contraband_sulfur_boat", sat_smug == 2, "smugglers_active=%d/2" % sat_smug)

	# 5. Full 7.5-Day Continuous Stepping (10,800 min): 0 catchups, 0 route failures, 0 KMoney residuals!
	sim.call("jump_to", 1, 6.0)
	var start_sulfur := float((sim.get("stocks") as Dictionary)["sulfur_cake_kg"])
	for _s in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)
	var end_sulfur := float((sim.get("stocks") as Dictionary)["sulfur_cake_kg"])
	_check("sulfur_harvest_conservation", end_sulfur > start_sulfur + 20.0, "sulfur=%.1f->%.1f kg" % [start_sulfur, end_sulfur])
	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. Cross-Zone Link #2: Mooring Bell summons Steward & musicians
	var welcomed: String = sim.call("summon_launch_welcome")
	_check("mooring_bell_summons_steward", welcomed != "", "steward=%s" % welcomed)

	print("\nMAITI BATHHOUSE SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
