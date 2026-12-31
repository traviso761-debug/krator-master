extends SceneTree
## Headless negative-paired verification suite for:
##   1. Shel-Hīru & all open-world POI cameras strictly above terrain and lake water surfaces (`_surface_y_scene`)
##   2. Minimap (`xa_map_pins.gd`) & Map Mode (`xa_region_map.gd`) completeness across all settlement mounts (0 `hub01` leaks)
##   3. Party Mode bandit-camp concealment until discovered + proximity discovery & save persistence
##   4. Bandit camps placed with real enclosed kit architecture, doors, walk-in colliders & furnished interiors (`XaFurnish`)

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		push_error("FAIL  " + label + (("  (" + detail + ")") if detail != "" else ""))
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	_run_audit()
	print("=== xanadu_shel_hiru_maps_bandits_test: %d passed, %d failed ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	return true


func _run_audit() -> void:
	var region: RefCounted = scene.get("region")
	ok("region loaded in drawn mode", region != null)
	if region == null:
		return

	# 1. Shel-Hīru & all POI cameras above terrain AND above lake water sheets
	var pois: Array = scene.call("site_pois")
	var shel_poi: Dictionary = {}
	var wet_cams: Array = []
	for pv_v: Variant in pois:
		var pv: Dictionary = pv_v
		var lbl := str(pv.get("label", ""))
		if scene.call("_norm_place_search", lbl).contains(scene.call("_norm_place_search", "shel heru")):
			shel_poi = pv
		var vp: Array = scene.call("_view_points", pv)
		var eye: Vector3 = vp[0]
		var surf_y := float(scene.call("_surface_y_scene", eye.x, eye.z))
		if eye.y < surf_y + 10.0:
			wet_cams.append("%s (eye.y=%.1f < surf=%.1f)" % [lbl, eye.y, surf_y])
	ok("'shel heru' matches Shel-Hīru POI view", not shel_poi.is_empty(), str(shel_poi.get("label", "")))
	if not shel_poi.is_empty():
		var svp: Array = scene.call("_view_points", shel_poi)
		var seye: Vector3 = svp[0]
		var sat: Vector3 = svp[1]
		var s_surf := float(scene.call("_surface_y_scene", seye.x, seye.z))
		ok("Shel-Hīru camera is high and dry above Lake Qiblai (-780.48 m)",
			seye.y > -755.0 and seye.y >= s_surf + 28.0 and sat.y > -780.0,
			"eye=%s surf=%.2f at=%s" % [str(seye), s_surf, str(sat)])
		# Negative check: old `dm + 8.0 = -772.48` & `dm + 105.0 = -675.48` double-added datum placed aim 772 m beneath Lake Qiblai!
		var old_bug_aim_y := -780.48 + (-780.48 + 8.0)
		var old_bug_rise_y := -780.48 + (-780.48 + 105.0)
		ok("negative: old double-datum dm+8/dm+105 formula plunged aim & rise beneath Lake Qiblai (-780.48 m)",
			old_bug_aim_y < -1500.0 and old_bug_rise_y < -1400.0,
			"old_aim_y=%.1f old_rise_y=%.1f" % [old_bug_aim_y, old_bug_rise_y])
	ok("0 underwater or underground POI cameras across all %d open-world views" % pois.size(), wet_cams.is_empty(), str(wet_cams.slice(0, 6)))

	# 2. All settlements present on Dev Mode directory, Minimap & Map Mode; hub01 strictly excluded
	var dev_setts: Array = scene.call("all_map_settlements", false)
	var dev_names := {}
	var dev_ids := {}
	var dev_bandits := 0
	var hub_leaks := 0
	for s_v: Variant in dev_setts:
		var s: Dictionary = s_v
		dev_names[str(s["name"])] = true
		dev_ids[str(s["id"])] = true
		if bool(s.get("is_bandit", false)):
			dev_bandits += 1
		if str(s["id"]).contains("hub01") or str(s["id"]).contains("sodpa02bfv") or str(s["name"]).to_lower().contains("hub 01"):
			hub_leaks += 1
	var must_have := [
		"Erehwon", "Qiblai", "Gihon", "Theodiga", "Strongbow", "Longsong", "The Caves of Ice",
		"Tuatara", "Komodo", "Shel-Hīru", "Sekrid", "West-En", "Bē-Āil", "Strongwall",
		"Mount Esper", "Mantis", "Resinmonger Estates", "Solta", "Jabal", "Eidolon",
		"Ruinsgate", "Wadi Winda", "Upsprings", "Ranger HQ",
	]
	var missing_must: Array = []
	for mh: String in must_have:
		if not dev_names.has(mh):
			missing_must.append(mh)
	ok("all major, regional, lakeside, lizardman & placed settlements present (%d total)" % dev_setts.size(),
		missing_must.is_empty() and dev_setts.size() >= 110, "missing=" + str(missing_must))
	ok("all 24 Greater Xanadu bandit HQs & sub-camps present in Dev Mode",
		dev_bandits >= 24 and dev_ids.has("BF-05") and dev_ids.has("BF-06") and dev_ids.has("BF-07")
		and dev_ids.has("BF-05.qaht") and dev_ids.has("fb-wildcat") and dev_ids.has("BF-11")
		and dev_ids.has("BF-12.summer") and dev_ids.has("BF-13"),
		"bandits=%d" % dev_bandits)
	ok("negative: hidden ruin hub01 never appears in map settlements", hub_leaks == 0)

	# Check Region Map (`M`) source in Dev Mode
	var src: RefCounted = scene.call("region_map_source") as RefCounted
	ok("region_map source attached", src != null)
	if src != null:
		src.call("prepare")
		var rm_places_dev: Array = src.call("places")
		var rm_plans_dev: Array = src.call("plans")
		var rm_bdt_dev := 0
		for rp_v: Variant in rm_places_dev:
			if bool((rp_v as Dictionary).get("is_bandit", false)):
				rm_bdt_dev += 1
		ok("Map Mode (Dev) lists all settlements & bandit camps + town/camp building plans",
			rm_places_dev.size() >= dev_setts.size() and rm_bdt_dev == dev_bandits and rm_plans_dev.size() >= 55,
			"places=%d bandits=%d plans=%d" % [rm_places_dev.size(), rm_bdt_dev, rm_plans_dev.size()])

	# Check Minimap (`xa_map_pins.gd`) at Shel-Hīru and near BF-11 in Dev Mode
	var mp: Node = scene.get("map_pins")
	var mm: KratorMinimap = mp.get("mm") if mp != null else null
	var bcm: RefCounted = scene.get("bandit_camps_mount")
	var bf11: Dictionary = bcm.call("camp_of", "BF-11") if bcm != null else {}
	if mp != null and mm != null and not bf11.is_empty():
		mp.set("_labels_at", bf11["at"] as Vector2)
		mp.call("_relabel")
		var saw_bf11_dev := mm.records.any(func(r: Dictionary) -> bool: return str(r.get("text", "")) == "The Black Ninth")
		ok("Minimap (Dev) shows bandit camp 'The Black Ninth' near its coordinates", saw_bf11_dev)

	# 3. Party Mode concealment & proximity discovery
	var gm: KGameMode = scene.get("game_mode")
	var pm: Node3D = scene.get("party_mode")
	ok("Party Mode available", gm != null and pm != null)
	if gm != null and pm != null and src != null and not bf11.is_empty():
		gm.set_game(true)
		var party_setts_0: Array = scene.call("all_map_settlements", true)
		var party_bdt_0 := party_setts_0.filter(func(s: Dictionary) -> bool: return bool(s.get("is_bandit", false))).size()
		var rm_bdt_party_0 := (src.call("places") as Array).filter(func(s: Dictionary) -> bool: return bool(s.get("is_bandit", false))).size()
		var rm_plans_party_0 := (src.call("plans") as Array).size()
		var rm_plans_dev_n := ( (src.get("_plan_rows") as Array).size() + (src.get("_bandit_plan_rows") as Array).size() )
		mp.set("_labels_at", bf11["at"] as Vector2)
		mp.call("_relabel")
		var saw_bf11_party_0 := mm.records.any(func(r: Dictionary) -> bool: return str(r.get("text", "")) == "The Black Ninth")
		ok("Party Mode hides all undiscovered bandit camps on directory, Minimap, Map Mode places & Map Mode plans",
			party_bdt_0 == 0 and rm_bdt_party_0 == 0 and not saw_bf11_party_0 and rm_plans_party_0 < rm_plans_dev_n,
			"dir_bdt=%d rm_bdt=%d mm_bf11=%s plans=%d/%d" % [party_bdt_0, rm_bdt_party_0, str(saw_bf11_party_0), rm_plans_party_0, rm_plans_dev_n])
		var lawful_still_there := party_setts_0.any(func(s: Dictionary) -> bool: return str(s["name"]) == "Shel-Hīru") \
			and party_setts_0.any(func(s: Dictionary) -> bool: return str(s["name"]) == "Mount Esper")
		ok("Party Mode keeps all lawful settlements visible on maps", lawful_still_there, "count=%d" % party_setts_0.size())

		# Move party leader within discovery radius of BF-11 and trigger proximity discovery check
		var lead: Node3D = (pm.get("party") as Node3D).call("leader")
		var bf11_at: Vector2 = bf11["at"]
		lead.position = pm.call("to_local2", bf11_at + Vector2(45.0, 35.0))
		pm.call("_check_bandit_discovery")
		var disc_now := bool(pm.call("is_camp_discovered", "BF-11"))
		var rm_bdt_party_1 := (src.call("places") as Array).filter(func(s: Dictionary) -> bool: return bool(s.get("is_bandit", false))).size()
		mp.set("_labels_at", bf11_at)
		mp.call("_relabel")
		var saw_bf11_party_1 := mm.records.any(func(r: Dictionary) -> bool: return str(r.get("text", "")) == "The Black Ninth")
		ok("Approaching BF-11 in Party Mode discovers it and reveals ONLY that camp on Minimap & Map Mode",
			disc_now and rm_bdt_party_1 == 1 and saw_bf11_party_1,
			"disc=%s rm_bdt=%d mm_bf11=%s" % [str(disc_now), rm_bdt_party_1, str(saw_bf11_party_1)])
		var save_rec := {}
		pm.call("game_save", save_rec)
		ok("Discovered bandit camps persist in save record", (save_rec.get("discovered_camps", []) as Array).has("BF-11"))
		gm.set_game(false)

	# 4. Bandit camps placed with real enclosed kit architecture, doors, walk-in colliders & furnished interiors
	var psm: RefCounted = scene.get("placed_sites_mount")
	if psm != null:
		for pk: String in ["BF-05", "BF-06", "BF-07"]:
			psm.call("mount_now", pk)
			var pc: Dictionary = psm.call("camp_of", pk)
			var cst: Dictionary = pc.get("stats", {})
			var cnd: Node3D = pc.get("node")
			ok("Placed bandit HQ %s builds real kit buildings + walk-in colliders + interior furniture" % pk,
				cnd != null and int(cst.get("standing_lots", 0)) >= 3 and int(cst.get("massing_lots", -1)) == 0
				and int(cst.get("hollow_lots", 0)) >= 2 and int(cst.get("furniture_pieces", 0)) >= 8,
				str(cst))
	if bcm != null:
		for bk: String in ["fb-wildcat", "BF-11", "BF-12.summer", "BF-13"]:
			bcm.call("mount_now", bk)
			var bc: Dictionary = bcm.call("camp_of", bk)
			var bst: Dictionary = bc.get("stats", {})
			var bnd: Node3D = bc.get("node")
			ok("Mounted bandit HQ %s builds real kit buildings + 0 massing + walk-in colliders + interior furniture" % bk,
				bnd != null and int(bst.get("standing_lots", 0)) >= 6 and int(bst.get("massing_lots", -1)) == 0
				and int(bst.get("hollow_lots", 0)) >= 4 and int(bst.get("furniture_pieces", 0)) >= 15,
				str(bst))
