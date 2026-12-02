extends SceneTree
## Unit test for the unified, interchangeable Settlement Governance & Faction System
## (godot/krator/sim/ksim_faction.gd, ksim_governance.gd, ksim_world_polities.gd)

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
		world.factions.size() >= 15 and world.governances.size() == 6)

	var longsong: KSimFaction = world.factions["longsong_monastery"]
	var qiblai: KSimFaction = world.factions["qiblai_prismarchy"]
	var xanadu: KSimFaction = world.factions["xanadu_sultanate"]
	var esper: KSimFaction = world.factions["esper"]
	var catch_bowl: KSimFaction = world.factions["catch_bowl_nomads"]
	var airuna: KSimFaction = world.factions["airuna"]
	var hill_talei: KSimFaction = world.factions["hill_talei_tribes"]

	var ls_start := longsong.treasury_silver
	var cb_start := catch_bowl.treasury_silver
	var ht_start := hill_talei.treasury_silver

	# Step 14 days across ALL 6 settlements uniformly
	for d in range(1, 15):
		world.step_world_day(d)

	ok("Longsong received Qiblai 1/8 Prismarchy seat share (before=%.1f, after=%.1f)" % [ls_start, longsong.treasury_silver],
		longsong.treasury_silver > ls_start)
	ok("Tribal pacts settled uniformly (Catch-Bowl +%.1f, Hill Talei +%.1f)" % [
		catch_bowl.treasury_silver - cb_start, hill_talei.treasury_silver - ht_start],
		catch_bowl.treasury_silver > cb_start and hill_talei.treasury_silver > ht_start)

	# Cross-polity actions: Gift of Fealty + Intel Trade (SEEN/SAID/INFERRED)
	KSimFaction.transfer_silver(xanadu, longsong, 450.0, "gift_of_fealty", 15, 6.0)
	var trade := KSimFaction.trade_intel(longsong, qiblai, "SEEN", "Lizardmen anomaly spike on Eastern Watch", 120.0, 15)
	ok("Cross-polity Gift of Fealty & SEEN intel trade succeeded (intel_logged=%d)" % qiblai.intel_log.size(),
		qiblai.intel_log.size() == 1 and str((trade["intel"] as Dictionary)["tier"]) == "SEEN")

	# Interchangeability: hot-swap Esper from FREE_TOWN_COUNCIL -> IMPERIAL_VASSAL and verify tithe runs
	var esper_gov: KSimGovernance = world.governances["esper"]
	var swapped := esper_gov.swap_archetype("IMPERIAL_VASSAL")
	KSimFaction.establish_treaty(esper, xanadu, "vassalage", 5.0)
	var xanadu_before := xanadu.treasury_silver
	world.step_world_day(16)
	ok("Interchangeable governance hot-swap (Esper -> IMPERIAL_VASSAL remits tithe to Xanadu: +%.2f)" % [
		xanadu.treasury_silver - xanadu_before],
		swapped and xanadu.treasury_silver > xanadu_before and int(esper_gov.metrics["archetype_swaps"]) == 1)

	# Strict global double-entry conservation across ALL countries, tribes, orders & settlements
	var res := world.conservation_residual()
	ok("Global faction silver strictly conserved (residual=%.6f)" % res, res < 1e-4)

	print("=== ksim_governance_test: %d pass, %d fail ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
