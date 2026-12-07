extends SceneTree
## Unit test for the unified, interchangeable Settlement Governance & Faction System
## (denominated in canonical Izani Talents across the 8 core Godot-native settlements and the 7 Xanadu Sphere polities;
## Mav's Refuge joins only through the additive KSimWorldPolities.register_mavs_refuge)

var passes := 0
var fails := 0


func ok(label: String, cond: bool) -> void:
	if cond:
		passes += 1
		print("  PASS  %s" % label)
	else:
		fails += 1
		print("  FAIL  %s" % label)


func _initialize() -> void:
	print("=== ksim_governance_test ===")
	var world := KSimWorldPolities.build_canonical_world()
	ok("Canonical world built (factions=%d, settlements=%d)" % [world.factions.size(), world.governances.size()],
		world.factions.size() == 27 and world.governances.size() == 15)

	# Verify all 8 Godot-native settlements have active interchangeable KSimGovernance
	var all_8 := ["longsong_monastery", "skywatch", "esper", "guari", "airuna", "tiguantin_viejo", "solta", "mantis"]
	var have_all := true
	for sid: String in all_8:
		if not world.governances.has(sid):
			have_all = false
	ok("All 8 Godot-native settlements wired into KSimWorldPolities", have_all)

	# The Xanadu Sphere open-world polities are part of the canonical world; Mav's Refuge is not
	var sphere_7 := ["erewhon", "theodiga_city", "gihon", "strongbow", "lightwall", "godshearth_camp", "twins_pass"]
	var have_sphere := true
	for sid: String in sphere_7:
		if not world.governances.has(sid):
			have_sphere = false
	ok("All 7 Xanadu Sphere settlements wired into KSimWorldPolities", have_sphere)
	ok("Mav's Refuge stays out of the canonical world (registered additively)", not world.factions.has("mavs_refuge"))

	var longsong: KSimFaction = world.factions["longsong_monastery"]
	var qiblai: KSimFaction = world.factions["qiblai_prismarchy"]
	var xanadu: KSimFaction = world.factions["xanadu_sultanate"]
	var esper: KSimFaction = world.factions["esper"]
	var catch_bowl: KSimFaction = world.factions["catch_bowl_nomads"]
	var hill_talei: KSimFaction = world.factions["hill_talei_tribes"]

	var ls_start := longsong.treasury_talents
	var cb_start := catch_bowl.treasury_talents
	var ht_start := hill_talei.treasury_talents

	# Step 14 days across ALL 8 settlements uniformly
	for d in range(1, 15):
		world.step_world_day(d)

	ok("Longsong received Qiblai 1/8 Prismarchy seat share (before=%.1f T, after=%.1f T)" % [ls_start, longsong.treasury_talents],
		longsong.treasury_talents > ls_start)
	ok("Tribal pacts settled uniformly (Catch-Bowl +%.1f T, Hill Talei +%.1f T)" % [
		catch_bowl.treasury_talents - cb_start, hill_talei.treasury_talents - ht_start],
		catch_bowl.treasury_talents > cb_start and hill_talei.treasury_talents > ht_start)

	# Cross-polity actions: Gift of Fealty + Intel Trade (SEEN/SAID/INFERRED) in Talents
	KSimFaction.transfer_talents(xanadu, longsong, 450.0, "gift_of_fealty", 15, 6.0)
	var trade := KSimFaction.trade_intel(longsong, qiblai, "SEEN", "Lizardmen anomaly spike on Eastern Watch", 120.0, 15)
	ok("Cross-polity Gift of Fealty & SEEN intel trade succeeded (intel_logged=%d)" % qiblai.intel_log.size(),
		qiblai.intel_log.size() == 1 and str((trade["intel"] as Dictionary)["tier"]) == "SEEN")

	# Interchangeability: hot-swap Esper from FREE_TOWN_COUNCIL -> IMPERIAL_VASSAL and verify tithe runs
	var esper_gov: KSimGovernance = world.governances["esper"]
	var swapped := esper_gov.swap_archetype("IMPERIAL_VASSAL")
	KSimFaction.establish_treaty(esper, xanadu, "vassalage", 5.0)
	var xanadu_before := xanadu.treasury_talents
	world.step_world_day(16)
	ok("Interchangeable governance hot-swap (Esper -> IMPERIAL_VASSAL remits tithe to Xanadu: +%.2f T)" % [
		xanadu.treasury_talents - xanadu_before],
		swapped and xanadu.treasury_talents > xanadu_before and int(esper_gov.metrics["archetype_swaps"]) == 1)

	# Strict global double-entry Talent conservation across ALL 27 polities
	var res := world.conservation_residual()
	ok("Global faction Talents strictly conserved (residual=%.6f T)" % res, res < 1e-4)

	print("=== ksim_governance_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
