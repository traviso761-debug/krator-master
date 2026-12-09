extends SceneTree
## Headless High Council Governance (`KSimWorldPolities`), `KNews`, `KCrime`,
## `KParty` recruitment, `KMount` Beast Rider riding, and `KGameMode` (`F9`) digest invariance gate
## for Godot-Native Mav's Refuge (`res://mavs_refuge.tscn`).

var passes: int = 0
var fails: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("  PASS  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])
	else:
		fails += 1
		print("  FAIL  %s%s" % [label, (" (" + detail + ")") if detail != "" else ""])


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	print("=== mavs_refuge_society_party_test ===")
	var a: Node3D = (load("res://mavs_refuge.tscn") as PackedScene).instantiate() as Node3D
	var b: Node3D = (load("res://mavs_refuge.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(a)
	root.add_child(b)
	a.set_process(false)
	a.set_physics_process(false)
	b.set_process(false)
	b.set_physics_process(false)
	await process_frame
	await process_frame

	var gm_a: KGameMode = a.get("game_mode")
	var pm_a: MavsRefugePartyMode = a.get("party_mode")

	# 1. KGameMode (`F9`) Double-Toggle Digest Invariance (`Xanadu 06` contract)
	var d0_a: int = KGameMode.digest(a.call("game_state"))
	var d0_b: int = KGameMode.digest(b.call("game_state"))
	ok("Two Mav's Refuge instances start with identical game_state digests", d0_a == d0_b)

	gm_a.set_game(true)
	ok("F9 switches camera & HUD cleanly to Game Mode", gm_a.is_game() and pm_a.party_cam.current)
	gm_a.set_game(false)
	ok("Toggling Dev -> Game -> Dev without stepping preserves exact state digest",
		KGameMode.digest(a.call("game_state")) == d0_a and (a.get("cam") as Camera3D).current)

	# Step both `a` and `b` identically while toggling `a` into Game Mode mid-run
	gm_a.set_game(true)
	for _i: int in range(12):
		(a.get("sim_layer") as MavsRefugeSimLayer).step_minutes(5.0)
		(b.get("sim_layer") as MavsRefugeSimLayer).step_minutes(5.0)
		pm_a.step(0.05, (a.get("sim_layer") as MavsRefugeSimLayer).clock_min)
		(b.get("party_mode") as MavsRefugePartyMode).step(0.05, (b.get("sim_layer") as MavsRefugeSimLayer).clock_min)
	gm_a.set_game(false)
	ok("Stepping while toggled in Game Mode matches untoggled reference digest 100%",
		KGameMode.digest(a.call("game_state")) == KGameMode.digest(b.call("game_state")))

	# 2. Quetzal High CouncilPolities, Decrees, Treaties & Talent Conservation
	var pol: KSimWorldPolities = pm_a.polities
	var gov: KSimGovernance = pm_a.governance
	ok("Mav's Refuge registered on KSimWorldPolities with Yuni Oil Lease IV treaty",
		pol != null and gov != null and gov.faction.treaties.has("yuni_geomancers"))
	var dec_ok: bool = gov.enact_decree("canopy_quarantine") or gov.enact_decree(str((gov.profile.get("decrees", ["open_boughs"]) as Array)[0]))
	for day_i: int in range(1, 15):
		pm_a.step_politics(float(day_i) * 1440.0 + 600.0)
	var pol_res: float = pol.conservation_residual()
	ok("14-day High Council & Confederacy polity Talents conserved (residual < 1e-4)",
		dec_ok and pol_res < 1e-4, "res=%.6f T" % pol_res)

	# 3. Word-of-Mouth `KNews` & Confederacy `KCrime`
	var known_elder: Dictionary = pm_a.news.call("what", "named_elder_quetzal") as Dictionary
	var known_warden: Dictionary = pm_a.news.call("what", "named_gate_warden_0") as Dictionary
	ok("Word-of-mouth KNews propagated council peace & oil lease across elders/wardens",
		known_elder.size() >= 1 and known_warden.size() >= 1,
		"elder=%d warden=%d" % [known_elder.size(), known_warden.size()])

	var s_before: float = float(pm_a.crime.call("standing_of", "mavs_refuge", "test_poacher"))
	pm_a.crime.call("offence", "theft", "test_poacher", "mavs_refuge", true, 120.0)
	var s_after: float = float(pm_a.crime.call("standing_of", "mavs_refuge", "test_poacher"))
	ok("Confederacy KCrime records witnessed offence & lowers faction standing",
		s_after < s_before, "before=%.1f after=%.1f" % [s_before, s_after])

	# 4. `KParty` Companion Recruitment & `KMount` Beast Rider Riding
	var members_init: int = (pm_a.party.get("members") as Array).size()
	var rec_res: Dictionary = pm_a.recruit_companion("pc_landcrab_trapper")
	var members_after: int = (pm_a.party.get("members") as Array).size()
	ok("Starter Beast Rider party (3 PCs) recruits Land-Crab Trapper -> 4 PCs",
		members_init == 3 and bool(rec_res.get("ok", false)) and members_after == 4,
		"init=%d after=%d" % [members_init, members_after])

	var mounted_n: int = pm_a.toggle_mount_selected()
	var lead: Node3D = pm_a.party.call("leader")
	var is_riding: bool = lead != null and lead.get("mount") != null
	for _mi: int in range(10):
		pm_a.step(0.05, 1500.0)
	var dismounted_n: int = pm_a.toggle_mount_selected()
	var is_dismounted: bool = lead != null and lead.get("mount") == null
	ok("Party leader mounts & rides Beast Rider steed (`br_ridge_raptor`) and dismounts cleanly",
		mounted_n >= 1 and is_riding and dismounted_n >= 1 and is_dismounted)

	print("=== mavs_refuge_society_party_test: %d passed, %d failed ===" % [passes, fails])
	a.queue_free()
	b.queue_free()
	await process_frame
	quit(0 if fails == 0 else 1)
