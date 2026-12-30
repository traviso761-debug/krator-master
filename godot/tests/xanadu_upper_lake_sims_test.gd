extends SceneTree
## Open-World Upper Lake Towns, Islands & Ring Villages Mount + Sim Verification (`res://xanadu_open.tscn --drawn`).
## Verifies that:
##   1. `upper_villages_mount` sets up all 9 previously unbuilt Upper Lake settlements (`West-Ēn`, `Nōr-Shōr`, `Īst-Ēn`, `pher_farm_1..6`)
##      with localized terrain cuts, flora keep-outs, and dry seating strictly above Lake Erehwon (`-520.0 m`);
##   2. `pher_mount`, `lake_towns` (`tea-terraces`), `south_sites_mount` (`gret_ail`), `caves_of_ice_mount`, and
##      `upper_villages_mount` (`great_isle_west` & `pher_farm_1`) mount cleanly at 1:1 on `xanadu_open.tscn --drawn`;
##   3. Every mounted settlement runs an active `XaUpperLakeSim` on `registry.json` (`0` gate refusals, `kmoney.check().ok`,
##      `max_abs_residual < 1e-3`, `open_nearest_town_trade()` succeeds).

var scene: Node3D = null
var frame := 0
var _ran := false
var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  PASS ", name)
	else:
		failed += 1
		print("  FAIL ", name, " :: ", why)


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(dt: float) -> bool:
	frame += 1
	if frame > 20:
		quit(1)
		return true
	if frame < 8 or _ran:
		return false
	_ran = true
	var region: RefCounted = scene.get("region")
	ok("drawn ground loaded", region != null and bool(scene.get("drawn")))

	var uv: RefCounted = scene.get("upper_villages_mount")
	ok("upper_villages_mount registered 9 villages & cuts", uv != null and (uv.get("villages") as Array).size() == 9 and (uv.get("cut_records") as Array).size() == 9)
	if uv != null:
		var dry_ok := true
		var dry_note := ""
		for V_v: Variant in (uv.get("villages") as Array):
			var V: Dictionary = V_v
			var sc: Vector2 = V["origin_sc"]
			var h := float(region.call("height_at", sc.x, sc.y))
			if not bool(V["is_island"]) and h <= -518.5:
				dry_ok = false
				dry_note = "%s h=%.2f" % [str(V["key"]), h]
		ok("all 6 Pher ring farming villages sit on dry valley benches above Lake Erehwon", dry_ok, dry_note)

	var ph: RefCounted = scene.get("pher_mount")
	ph.call("mount_now")
	var ph_sim: Node = ph.get("sim")
	ok("Pher mounted with active XaUpperLakeSim", ph.get("node") != null and ph_sim != null)

	var lt: RefCounted = scene.get("lake_towns")
	lt.call("mount_now", "tea-terraces")
	var tt_rec: Dictionary = lt.call("town_of", "tea-terraces")
	var tt_sim: Node = tt_rec.get("sim")
	ok("Sani-Grinari (tea-terraces) lake town mounted with active XaUpperLakeSim", tt_rec.get("node") != null and tt_sim != null)

	var ss: RefCounted = scene.get("south_sites_mount")
	ss.call("mount_now", "gret_ail")
	var ga_rec: Dictionary = ss.call("site_of", "gret_ail")
	var ga_sim: Node = ga_rec.get("sim")
	ok("Gret-Ail Azure Dream island monastery mounted with active XaUpperLakeSim (100% barge trade)",
		ga_rec.get("node") != null and ga_sim != null and bool(ga_sim.get("is_island")) and int((ga_sim.get("metrics") as Dictionary).get("trains_a_day", 0)) == 0)

	var ci: RefCounted = scene.get("caves_of_ice_mount")
	ci.call("mount_now")
	ok("Caves of Ice sanctuary mounted with active XaUpperLakeSim", ci.get("node") != null and ci.get("sim") != null)

	var we_rec: Dictionary = {}
	var pf_rec: Dictionary = {}
	if uv != null:
		uv.call("mount_now", "great_isle_west")
		uv.call("mount_now", "pher_farm_1")
		we_rec = uv.call("village_of", "great_isle_west")
		pf_rec = uv.call("village_of", "pher_farm_1")
	ok("West-En Great Isle village built & mounted with active island XaUpperLakeSim",
		we_rec.get("node") != null and we_rec.get("sim") != null and bool((we_rec["sim"] as Node).get("is_island")))
	ok("Pher-Phild ring hamlet built & mounted with active XaUpperLakeSim",
		pf_rec.get("node") != null and pf_rec.get("sim") != null)

	# Step sims and verify ledgers, KMoney & trade window binding
	for sm_v: Variant in [ph_sim, tt_sim, ga_sim, ci.get("sim"), we_rec.get("sim"), pf_rec.get("sim")]:
		var sm := sm_v as Node
		if sm == null:
			continue
		var nm := str(sm.call("get_city_title"))
		sm.call("step_minutes", 180.0)
		var lr: Dictionary = sm.call("get_ledger_report")
		var km: RefCounted = sm.get("kmoney")
		var km_bad: Array = km.call("check")
		var refused: Array = (sm.get("metrics") as Dictionary).get("gate_refused", [])
		ok(nm + ": 0 gate refusals, ledger & KMoney close cleanly",
			refused.is_empty() and float(lr.get("max_abs_residual", 1.0)) < 1e-3 and km_bad.is_empty(),
			"refused=%s lr=%s km_bad=%s" % [str(refused), str(lr), str(km_bad)])

	ok("open_nearest_town_trade binds to Pher's sim", bool(scene.call("open_nearest_town_trade", ph_sim)))
	var _d := dt
	print("xanadu_upper_lake_sims_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true
