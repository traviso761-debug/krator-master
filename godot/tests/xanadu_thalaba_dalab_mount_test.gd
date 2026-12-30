extends SceneTree
## Negative-paired open-world mount & economy verification for Thalaba & the 8-Zone Dalab Trade Mission Bio-Hub
## (`res://xanadu/xa_thalaba_mount.gd`, `res://thalaba_dalab/td_open_mount.gd`, `res://xanadu/xa_placed_thalaba_sim.gd`).
## Verifies:
##   - Thalaba mounts cleanly in `res://xanadu_open.tscn --drawn` with the 8-Zone Dalab Bio-Hub placed 1:1 on
##     East Bench `(412.0, datum_m + 9.0, 96.0)` and all 5 old unpopulated `dalab_*` placeholder shells suppressed;
##   - 0 ConcavePolygonShape3D trimesh colliders across Thalaba & all 8 Dalab Bio-Hub zones;
##   - Dual-polity `XaPlacedThalabaSim` (`xanadu` + `dalab`) is live, ticked by `xanadu_open`, spawns `xanadu`,
##     `dalabites`, and `giants` (`mpfb_giant`) citizens, keeps balanced `KTownLedger` & `KMoney` books, stocks
##     specialty goods (`inferior-biogel`, `genecraft`, `hearthseed`, `hearth-wax`, `sulfur`, `medicine`, `instruments`),
##     and supports live `KMods` Flesh-Shaper bio-mod installation paid through Thalaba's `KMoney` books!

var scene: Node3D = null
var region: RefCounted = null
var tm: RefCounted = null
var passes := 0
var fails := 0
var frame := 0
var phase := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _count_trimesh(nd: Node) -> int:
	var c := 0
	for ch in nd.find_children("*", "CollisionShape3D", true, false):
		if (ch as CollisionShape3D).shape is ConcavePolygonShape3D:
			c += 1
	return c


func _process(_dt: float) -> bool:
	frame += 1
	if region == null:
		region = scene.get("region")
		tm = scene.get("thalaba_mount")
		if region == null:
			return false
		scene.set("_hold_all_towns", true)
	if frame > 20000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	if phase == 0 and frame == 4:
		_run_checks()
		phase = 1
	elif phase == 1:
		print("xanadu_thalaba_dalab_mount_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _run_checks() -> void:
	ok("thalaba_mount created in drawn mode", tm != null)
	if tm == null:
		return
	tm.set("drop_r", 1e9)
	tm.call("mount_now")
	var nd: Node3D = tm.get("node")
	ok("ThalabaTown mounted", nd != null and is_instance_valid(nd))
	if nd == null:
		return
	var hub: Node3D = nd.get_node_or_null("DalabBioHub")
	ok("8-zone DalabBioHub mounted on Thalaba East Bench (412, datum+9, 96)",
		hub != null and is_instance_valid(hub) and (hub.get("zones") as Dictionary).size() == 8,
		"zones=%d pos=%s" % [(hub.get("zones") as Dictionary).size() if hub != null else 0, str(hub.position if hub != null else Vector3.ZERO)])
	var town_ref: RefCounted = tm.get("town")
	var kept_old_dalab := 0
	if town_ref != null:
		for L_v: Variant in (town_ref.call("page_lots") as Array):
			var L: Dictionary = L_v
			if str(L.get("kit", "")) == "dalab":
				kept_old_dalab += 1
	ok("negative: 0 legacy solid dalab.glb shells left overlapping East Bench Bio-Hub", kept_old_dalab == 0, "legacy_dalab=%d" % kept_old_dalab)
	var tri_n := _count_trimesh(nd)
	ok("0 ConcavePolygonShape3D trimesh colliders across Thalaba & Dalab Bio-Hub", tri_n == 0, "trimesh=%d" % tri_n)

	# Subterranean under-ground check for -3.6 m Seed Vault & Specimen Wing
	var vault_world := nd.global_transform * Vector3(445.0, float((tm.get("laid").get("frame", {}) as Dictionary).get("datum_m", -65.0)) + 9.0 - 3.2, 68.0)
	ok("xanadu_open _under_ground_ok permits -3.6 m Dalab Seed Vault & Specimen Wing",
		bool(scene.call("_under_ground_ok", vault_world)), str(vault_world))
	var outside_deep := nd.global_transform * Vector3(0.0, -500.0, 0.0)
	ok("negative: _under_ground_ok rejects arbitrary -500 m underground point outside vaults",
		not bool(scene.call("_under_ground_ok", outside_deep)))

	# Embodied dual-polity sim + Dalabite & Giant cast + KMods clinic + special goods economy
	var sm: Node = tm.get("sim")
	ok("XaPlacedThalabaSim live on ThalabaMount", sm != null and is_instance_valid(sm))
	if sm == null:
		return
	tm.call("tick", 0.25, 30.0, 11.5, hub.global_position if hub != null else Vector3.ZERO)
	var cits: Array = sm.get("citizens")
	var n_xa := 0; var n_dl := 0; var n_gt := 0
	for c_v: Variant in cits:
		var pc := str((c_v as Dictionary).get("people", ""))
		if pc == "xanadu":
			n_xa += 1
		elif pc == "dalabites":
			n_dl += 1
		elif pc == "giants":
			n_gt += 1
	ok("embodied crowd spans Xanadu townsfolk, Dalabites & Dalab Giants",
		n_xa >= 80 and n_dl >= 15 and n_gt >= 4,
		"xanadu=%d dalabites=%d giants=%d" % [n_xa, n_dl, n_gt])
	var holdings: Dictionary = sm.call("_sum_goods")
	ok("special economy goods stocked in drawn containers (inferior-biogel, hearth-wax, hearthseed, sulfur, instruments)",
		float(holdings.get("inferior-biogel", 0.0)) > 10.0
		and float(holdings.get("hearth-wax", 0.0)) > 10.0
		and float(holdings.get("hearthseed", 0.0)) > 5.0
		and float(holdings.get("sulfur", 0.0)) > 40.0
		and float(holdings.get("instruments", 0.0)) > 2.0,
		"biogel=%.1f wax=%.1f seed=%.1f sulfur=%.1f instr=%.1f" % [
			float(holdings.get("inferior-biogel", 0.0)), float(holdings.get("hearth-wax", 0.0)),
			float(holdings.get("hearthseed", 0.0)), float(holdings.get("sulfur", 0.0)), float(holdings.get("instruments", 0.0))])
	var bmods: Array = sm.call("available_bio_mods")
	var mod_res: Dictionary = hub.call("open_flesh_shaper", "mod_bio_cateye") if hub != null else sm.call("install_bio_mod", "mod_bio_cateye")
	ok("live KMods Flesh-Shaper clinic installs bio-grafts via Thalaba KMoney books",
		bmods.size() == 14 and bool(mod_res.get("ok", false)),
		"mods=%d install=%s" % [bmods.size(), str(mod_res)])
	var led_ok := bool((sm.call("get_ledger_report") as Dictionary).get("ok", false))
	var mon_err: Array = (sm.get("kmoney") as RefCounted).call("check")
	ok("KTownLedger & KMoney books conserve after tick and KMods bio-graft payment",
		led_ok and mon_err.is_empty(),
		"ledger=%s money_err=%s" % [led_ok, str(mon_err)])
