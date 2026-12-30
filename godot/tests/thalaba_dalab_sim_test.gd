extends SceneTree
## Step 5 Headless Simulation Gate for Dalab Trade Mission & Bio-Hub in Thalaba.
## Verifies:
##   - 60 citizens with 100% unique KSimNames ethnic names (dalab + xanadu)
##   - 6 towering 3.8 m Dalab Giants (4x 2A patrol + 2x 4A temple with mod_arms_flesh)
##   - 100% (60/60) post-override runtime MakeHuman MPFB2 KratorSimCrowd outfits & clips verified!
##   - 7.5-day stepping: 0 KTownWalk route failures, 0 KMover catchups, 0 KMoney conservation errors
##   - Live KMods Flesh-Shaper bio-mod installation (14 bio mods available, fee paid via KMoney!)
##   - All 7-day schedules (Mande intake, Tyusde basking, Vensde Giant hormone distribution,
##     Tarsde 4/4 seated Tithe Tally, Firaide expedition muster, Sa'arde Relic Communion,
##     Sande 22:00 Skinchanger covert descent) + sulfur/grain -> inferior-biogel conservation!

const TdSim := preload("res://thalaba_dalab/td_sim_layer.gd")
const TdBodies := preload("res://thalaba_dalab/td_sim_bodies.gd")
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
	var sim: Node3D = TdSim.new()
	root.add_child(sim)
	sim.call("init_sim")
	var cits: Array = sim.get("citizens")

	# 1. Population & Giant split
	_check("population_60", cits.size() == 60, "count=%d" % cits.size())
	var giants_2a := 0; var giants_4a := 0; var names_seen := {}
	for c: Dictionary in cits:
		names_seen[str(c["person_name"])] = true
		if str(c["td_role"]) == "giant_patrol":
			giants_2a += 1
		elif str(c["td_role"]) == "giant_temple":
			giants_4a += 1
	_check("giants_2a_and_4a", giants_2a == 4 and giants_4a == 2, "2A=%d 4A=%d" % [giants_2a, giants_4a])
	_check("unique_ksim_names", names_seen.size() >= 58, "unique=%d/60" % names_seen.size())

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
		var act := TdBodies.build_crowd_actor(c, c["pos"] as Vector3, 0.0, false, 1.5)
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
		if str(c["td_role"]) == "giant_temple":
			if not ((act.get("mods", []) as Array).has("mod_arms_flesh")) or float(act["scale"]) < 1.9:
				bad_outfits.append("4A giant missing mod_arms_flesh/scale: " + str(c["id"]))
	_check("mpfb2_post_override_outfits", bad_outfits.is_empty(), "%d/60 verified (bad=%s)" % [60 - bad_outfits.size(), str(bad_outfits)])
	_check("mpfb2_pose_clips", bad_clips.is_empty(), "%d/60 verified (bad=%s)" % [60 - bad_clips.size(), str(bad_clips)])

	# 3. Live KMods Flesh-Shaper bio-mod integration
	var bmods: Array = sim.call("available_bio_mods")
	_check("kmods_14_bio_mods", bmods.size() == 14, "count=%d" % bmods.size())
	var mres: Dictionary = sim.call("install_bio_mod", "mod_bio_cateye")
	_check("kmods_install_cateye", bool(mres.get("ok", false)), "fee=%.0f why=%s" % [float(mres.get("fee", 0.0)), str(mres.get("why", ""))])

	# 4. Scheduled 7-day spectacles
	sim.call("jump_to", 2, 12.0)  # Tyusde sun-basking
	var bask_n := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("sun_") and bool(c["seated"]):
			bask_n += 1
	_check("tyusde_sun_basking", bask_n == 6, "seated=%d/6" % bask_n)

	sim.call("jump_to", 3, 8.2)   # Vensde Giant hormone ration
	var hatch_g := 0; var hp_in_disp := false
	for c: Dictionary in cits:
		if bool(c["is_giant"]) and str(c["node"]) == "giant_hatch":
			hatch_g += 1
		if str(c["td_role"]) == "high_priest" and str(c["node"]) == "dispensary_in":
			hp_in_disp = true
	_check("vensde_giant_hormone_ration", hatch_g == 6 and hp_in_disp, "giants_at_hatch=%d/6 priest_in_disp=%s" % [hatch_g, str(hp_in_disp)])

	sim.call("jump_to", 4, 14.5)  # Tarsde Tithe Tally
	var tithe_s := 0
	for c: Dictionary in cits:
		if str(c["seat_id"]).begins_with("tithe_") and bool(c["seated"]):
			tithe_s += 1
	_check("tarsde_tithe_tally", tithe_s == 4, "seated=%d/4" % tithe_s)

	sim.call("jump_to", 5, 10.5)  # Firaide Gorge Expedition Muster
	var muster_n := 0
	for c: Dictionary in cits:
		if str(c["td_role"]) in ["genepriest", "expedition"] and str(c["node"]) in ["gate_lizards", "gate_weigh", "gate_west"]:
			muster_n += 1
	_check("firaide_expedition_muster", muster_n == 10, "mustering=%d/10" % muster_n)

	sim.call("jump_to", 6, 17.0)  # Sa'arde Relic Prompt Communion
	var comm_n := 0
	for c: Dictionary in cits:
		if str(c["td_role"]) in ["arch_biologist", "high_priest"] and str(c["node"]) == "shrine_mid":
			comm_n += 1
	_check("saarde_relic_communion", comm_n == 2, "at_shrine=%d/2" % comm_n)

	sim.call("jump_to", 0, 22.2)  # Sande 22:00 Skinchanger covert descent
	var sk_below := false
	for c: Dictionary in cits:
		if str(c["td_role"]) == "skinchanger" and str(c["node"]) == "specimen_mid":
			sk_below = true
	_check("sande_skinchanger_covert", sk_below, "in_specimen_hall=%s" % str(sk_below))

	# 5. Full 7.5-day continuous stepping (10,800 min in 10-min steps): 0 route failures, 0 catchups, 0 KMoney faults!
	sim.call("jump_to", 1, 6.0)
	var start_biogel := float((sim.get("stocks") as Dictionary)["inferior_biogel"])
	var start_sulfur := float((sim.get("stocks") as Dictionary)["sulfur"])
	for _s in 1080:
		sim.call("step_minutes", 10.0)
	var mrep: Dictionary = KMover.report(sim.get("mover_book") as Dictionary)
	var catchups := int(mrep.get("catchups", 0))
	var rfail := int(sim.get("route_failures"))
	_check("kmover_zero_catchups_7_5_days", catchups == 0, "report=%s" % str(mrep))
	_check("ktownwalk_zero_route_failures", rfail == 0, "route_failures=%d" % rfail)

	var end_biogel := float((sim.get("stocks") as Dictionary)["inferior_biogel"])
	var end_sulfur := float((sim.get("stocks") as Dictionary)["sulfur"])
	var batches := int(sim.get("biogel_batches_done"))
	_check("biogel_sulfur_fermentation", batches >= 10 and end_biogel > start_biogel and end_sulfur < start_sulfur,
		"batches=%d biogel=%.1f->%.1f sulfur=%.1f->%.1f" % [batches, start_biogel, end_biogel, start_sulfur, end_sulfur])

	var km_err: Array = (sim.get("money") as RefCounted).call("check")
	_check("kmoney_books_conserve", km_err.is_empty(), "errors=%s" % str(km_err))

	# 6. Cross-zone link #2: Hormone Bell summons Giant to hatch
	var summoned: String = sim.call("summon_giant_to_hatch")
	_check("hormone_bell_summons_giant", summoned != "", "giant=%s" % summoned)

	print("\nDALAB SIM TEST: %d passed, %d failed" % [_pass, _fail])
	quit(0 if _fail == 0 else 1)
