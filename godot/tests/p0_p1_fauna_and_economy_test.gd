extends SceneTree
## Headless Verification Suite for P0 + P1 Cross-Biome Fauna & Animal/Plant Cargo Economy:
##   1. `KratorItemCatalog` + `cargo_amounts.json` across 123 canonical + 86 regional biological
##      (animal, plant, and fungal) trade goods -> real `.glb` cargo containers with `holds_m3`/`unit_kg > 0`.
##   2. P0 Zero-Fauna Remedies: `ehighlands` (`tiguantin`, `montane`), `copperglacier` (`azurite`, `snout`),
##      `firebliss` (`vale` + thermally bare `glass` negative check), and subterranean `hearths` (`hold`).
##   3. P1 Roster & Homonym Fixes: `nhighlands` (`0.75` ratio, `0` proxy keys), `shighlands` (`1.0` ratio
##      with `giant-hellbender` & `mountain-lion`), `leucoxene` (3-species 2-level food web), and
##      `scablands` (`coulee_hexapika` disambiguated from High Rift's `colonnade_pika`).
## (`godot/tests/p0_p1_fauna_and_economy_test.gd`).

var passed: int = 0
var failed: int = 0
var _frame: int = 0
var _running: bool = false


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  " + label + (" (" + detail + ")" if detail != "" else ""))
	else:
		failed += 1
		print("FAIL  " + label + (" (" + detail + ")" if detail != "" else ""))


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 2 and not _running:
		_running = true
		_run_suite()
	return false


func _count_label3ds(root: Node) -> int:
	if root == null:
		return 0
	var cnt := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			cnt += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return cnt


func _count_emissive_surfaces(root: Node) -> int:
	if root == null:
		return 0
	var cnt := 0
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var mats: Array[Material] = []
			if mi.material_override != null:
				mats.append(mi.material_override)
			if mi.mesh != null:
				for si: int in mi.mesh.get_surface_count():
					var om := mi.get_surface_override_material(si)
					mats.append(om if om != null else mi.mesh.surface_get_material(si))
			for m: Material in mats:
				if m is StandardMaterial3D and (m as StandardMaterial3D).emission_enabled:
					cnt += 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return cnt


func _collect_species_meta(root: Node) -> Dictionary:
	var out: Dictionary = {}
	if root == null:
		return out
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur.has_meta("species"):
			var sp := str(cur.get_meta("species"))
			out[sp] = int(out.get(sp, 0)) + 1
		for ch: Node in cur.get_children():
			stack.append(ch)
	return out


func _test_animal_and_plant_cargo_economy() -> void:
	var cat := KratorItemCatalog.shared()
	var canon: Dictionary = KratorItemCatalog.CANONICAL_TRADE_GOOD_MAP
	var reg: Dictionary = KratorItemCatalog.REGIONAL_BIOLOGICAL_GOOD_MAP

	_check(canon.size() == 123, "CANONICAL_TRADE_GOOD_MAP keeps strict 123-good schema", str(canon.size()))
	_check(reg.size() >= 80, "REGIONAL_BIOLOGICAL_GOOD_MAP covers >= 80 animal & plant goods", str(reg.size()))
	_check(KratorItemCatalog.good_prop_id("no_such_good") == "", "NEG unknown trade good resolves to empty prop id")

	var bad_glb: Array[String] = []
	var bad_holds: Array[String] = []
	var bad_cargo: Array[String] = []
	var all_goods: Array[String] = []
	for g1: String in canon.keys():
		all_goods.append(g1)
	for g2: String in reg.keys():
		if not (g2 in all_goods):
			all_goods.append(g2)

	for g: String in all_goods:
		var pid := KratorItemCatalog.good_prop_id(g)
		if pid == "" or not KratorItemCatalog.has_trade_glb(pid):
			bad_glb.append("%s->%s" % [g, pid])
			continue
		if KratorItemCatalog.good_moves(g) != "":
			continue
		var h := cat.cargo_holds(g)
		var rule := KratorItemCatalog.cargo_rule(pid)
		var mode := str(rule.get("mode", "parcels"))
		var rule_ok := true
		if mode == "parcels":
			rule_ok = float(rule.get("holds_m3", 0.0)) > 0.0 and float(rule.get("holds_kg", 0.0)) > 0.0
		if float(h.get("unit_kg", 0.0)) <= 0.0 or not rule_ok:
			bad_holds.append("%s(%s|%s)" % [g, str(h), str(rule)])
		var cnode := cat.instantiate_cargo(g, 25.0)
		if cnode == null or cnode.get_child_count() == 0:
			bad_cargo.append(g)
		if cnode != null:
			cnode.free()

	_check(bad_glb.is_empty(), "100% of canonical + regional animal/plant goods resolve to existing trade .glb", "; ".join(bad_glb.slice(0, 6)))
	_check(bad_holds.is_empty(), "100% of non-moving goods have measured cargo_amounts.json holds_m3/holds_kg & unit_kg > 0", "; ".join(bad_holds.slice(0, 6)))
	_check(bad_cargo.is_empty(), "100% of non-moving animal & botanical goods instantiate multi-parcel cargo cleanly", "; ".join(bad_cargo.slice(0, 6)))

	# Cross-verify every botanical trade good emitted in `biomes/botany_census.json` (1,833 species)
	var bc_path := ProjectSettings.globalize_path("res://../biomes/botany_census.json").simplify_path()
	var bc_raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(bc_path)) if FileAccess.file_exists(bc_path) else []
	var bc_arr: Array = bc_raw if bc_raw is Array else []
	var unmapped_botany: Array[String] = []
	for rec_v: Variant in bc_arr:
		var rec: Dictionary = rec_v
		for bg_v: Variant in (rec.get("trade_goods", []) as Array):
			var bg := str(bg_v)
			if KratorItemCatalog.good_prop_id(bg) == "":
				if not (bg in unmapped_botany):
					unmapped_botany.append(bg)
	_check(
		bc_arr.size() >= 1830 and unmapped_botany.is_empty(),
		"100% of botanical trade_goods across 1,833 botany_census.json species resolve in KratorItemCatalog",
		"species=%d unmapped=%s" % [bc_arr.size(), ", ".join(unmapped_botany)]
	)

	var spot_expected := {
		"chitin": "chitin_scute_bale",
		"plumes": "ostrich_plume_case_bale",
		"honey": "combtree_honey_wax_firkin",
		"stone-honey": "stone_honey_jar_crate",
		"sea-byssus": "golden_sea_byssus_skein_bale",
		"grub-wine": "grub_wine_carboy_crate",
		"wormwick": "wormwick_fungus_lacquer_caddy",
		"pycnandra-sap": "pycnandra_nickel_bioash_cask",
		"hearth-wax": "machine_wax_ingot_crate",
		"alecap": "zeijani_alecap_fungal_crock_rack",
		"sundew-mucilage": "theodiga_reagent_case",
		"numbthorn-venom": "canyon_poison_and_plum_gourds",
		"pitcher-chitin": "chitin_scute_bale",
		"gallows-cord": "spinner_cord_cable_reel",
		"smudge-myrtle": "korona_reagent_herb_bale",
		"lotus-silk": "spider_silk_hawser_reel",
		"lung-rope": "spinner_cord_cable_reel",
		"anatase-white": "mineral_pigment_tus_pack",
		"opal-pearl": "pearl_nacre_ambergris_strongbox",
	}
	var bad_spot: Array[String] = []
	for sk: String in spot_expected.keys():
		if KratorItemCatalog.good_prop_id(sk) != spot_expected[sk]:
			bad_spot.append("%s!=%s" % [sk, KratorItemCatalog.good_prop_id(sk)])
	_check(bad_spot.is_empty(), "Spot-checked animal & plant specialty goods map to exact cultural .glb props", "; ".join(bad_spot))


func _run_suite() -> void:
	_test_animal_and_plant_cargo_economy()

	var tb_scene := load("res://biome_testbed.tscn") as PackedScene
	var tb := tb_scene.instantiate() as Node3D
	get_root().add_child(tb)
	await process_frame
	await process_frame

	# ------------------------------------------------------------------
	# P0.1 — EHIGHLANDS (`tiguantin` dry puna + `montane` wet scarp)
	# ------------------------------------------------------------------
	var ok_eh1 := bool(tb.call("load_station", "ehighlands", "tiguantin"))
	await process_frame
	var eh_pass := tb.get("eh_region_pass") as Node3D
	var st_eh1: Dictionary = eh_pass.get("last_stats") if eh_pass != null else {}
	var sp_eh1: Dictionary = st_eh1.get("species_counts", {})
	_check(ok_eh1 and eh_pass != null, "ehighlands/tiguantin loads EhRegionLook pass")
	_check(
		int(st_eh1.get("fauna_total", 0)) >= 20 and int(st_eh1.get("fauna_species", 0)) >= 8,
		"ehighlands/tiguantin spawns full Guari high-puna herd + endemics",
		"total=%d spp=%d" % [int(st_eh1.get("fauna_total", 0)), int(st_eh1.get("fauna_species", 0))]
	)
	_check(
		int(sp_eh1.get("cushion-llama", 0)) > 0 and int(sp_eh1.get("vicuna", 0)) > 0 and int(sp_eh1.get("pallidine_root_moth", 0)) > 0 and int(sp_eh1.get("pallidine_cliff_bee", 0)) > 0,
		"ehighlands/tiguantin includes cushion-llama, vicuna, pallidine_root_moth & pallidine_cliff_bee",
		str(sp_eh1)
	)
	_check(
		int(st_eh1.get("trade_cargo_placed", 0)) == 3 and _count_label3ds(eh_pass) == 0 and _count_emissive_surfaces(eh_pass) == 0,
		"ehighlands/tiguantin places 3 grounded cargo props with 0 Label3Ds and 0 emissives"
	)

	var ok_eh2 := bool(tb.call("load_station", "ehighlands", "montane"))
	await process_frame
	var st_eh2: Dictionary = eh_pass.get("last_stats") if eh_pass != null else {}
	var sp_eh2: Dictionary = st_eh2.get("species_counts", {})
	_check(
		ok_eh2 and str(st_eh2.get("guild", "")) == "hill_talei_scarp" and int(sp_eh2.get("sheep", 0)) > 0 and int(sp_eh2.get("ridge-ibex", 0)) > 0 and int(sp_eh2.get("crag-eagle", 0)) > 0,
		"ehighlands/montane switches cleanly to Hill-Talei scarp transhumance guild",
		str(sp_eh2)
	)

	# ------------------------------------------------------------------
	# P0.2 — COPPER GLACIER (`azurite` & `snout`)
	# ------------------------------------------------------------------
	var ok_cg1 := bool(tb.call("load_station", "copperglacier", "azurite"))
	await process_frame
	var mvg_pass := tb.get("mvg_region_pass") as Node3D
	var st_cg1: Dictionary = mvg_pass.get("last_stats") if mvg_pass != null else {}
	var sp_cg1: Dictionary = st_cg1.get("species_counts", {})
	_check(
		ok_cg1 and int(sp_cg1.get("azurite_ice_crawler", 0)) > 0 and int(sp_cg1.get("opal_tahr", 0)) > 0 and int(sp_cg1.get("bone-eater", 0)) > 0,
		"copperglacier/azurite spawns endemic azurite_ice_crawler + shared opal_tahr & bone-eater",
		str(sp_cg1)
	)

	var ok_cg2 := bool(tb.call("load_station", "copperglacier", "snout"))
	await process_frame
	var st_cg2: Dictionary = mvg_pass.get("last_stats") if mvg_pass != null else {}
	var sp_cg2: Dictionary = st_cg2.get("species_counts", {})
	_check(
		ok_cg2 and int(sp_cg2.get("frost-trunker", 0)) > 0 and int(sp_cg2.get("azurite_ice_crawler", 0)) > 0,
		"copperglacier/snout shares woolly frost-trunker alongside azurite_ice_crawler",
		str(sp_cg2)
	)

	# ------------------------------------------------------------------
	# P0.3 — FIREBLISS (`vale` warm tarn + `glass` bare lava negative check)
	# ------------------------------------------------------------------
	var ok_fb1 := bool(tb.call("load_station", "firebliss", "vale"))
	await process_frame
	var st_fb1: Dictionary = mvg_pass.get("last_stats") if mvg_pass != null else {}
	var sp_fb1: Dictionary = st_fb1.get("species_counts", {})
	_check(
		ok_fb1 and int(sp_fb1.get("firebliss_char_salamander", 0)) > 0 and int(sp_fb1.get("ash-goat", 0)) > 0 and int(sp_fb1.get("cinder-crawler", 0)) > 0 and int(sp_fb1.get("steam-newt", 0)) > 0 and int(sp_fb1.get("thin-air-kite", 0)) > 0,
		"firebliss/vale spawns all 5 volcanic-tarn species including endemic firebliss_char_salamander",
		str(sp_fb1)
	)

	var ok_fb2 := bool(tb.call("load_station", "firebliss", "glass"))
	await process_frame
	var st_fb2: Dictionary = mvg_pass.get("last_stats") if mvg_pass != null else {}
	var sp_fb2: Dictionary = st_fb2.get("species_counts", {})
	_check(
		ok_fb2 and int(sp_fb2.get("firebliss_char_salamander", 0)) == 0 and int(sp_fb2.get("ash-goat", 0)) == 0 and int(sp_fb2.get("thin-air-kite", 0)) > 0,
		"NEG firebliss/glass keeps active lava floor free of ground fauna while thin-air-kite soars overhead",
		str(sp_fb2)
	)

	# ------------------------------------------------------------------
	# P0.4 — HEARTHS SUBTERRANEAN (`hold`)
	# ------------------------------------------------------------------
	var ok_hh := bool(tb.call("load_station", "hearths", "hold"))
	await process_frame
	var hg_pass := tb.get("hg_thermosynth_pass") as Node3D
	var st_hh: Dictionary = hg_pass.get("last_stats") if hg_pass != null else {}
	var sp_hh: Dictionary = st_hh.get("species_counts", {})
	_check(
		ok_hh and int(st_hh.get("fauna_species", 0)) == 4 and int(sp_hh.get("selenite_cave_spinner", 0)) > 0 and int(sp_hh.get("stoker-worm", 0)) > 0 and int(sp_hh.get("cavern-leaper", 0)) > 0 and int(sp_hh.get("zeijani_cave_olm_salamander", 0)) > 0,
		"hearths/hold spawns 4-species subterranean troglobitic guild including selenite_cave_spinner & stoker-worm",
		str(sp_hh)
	)
	_check(
		int(st_hh.get("trade_props", 0)) == 4 and _count_label3ds(hg_pass) == 0,
		"hearths/hold preserves 4 grounded Tungang trade props (with alecap crocks) and 0 Label3Ds"
	)

	# ------------------------------------------------------------------
	# P1.1 — NHIGHLANDS (`oldgrowth` — 75% Terran / 25% Xeno, 0 proxies, sky restored after underground!)
	# ------------------------------------------------------------------
	var ok_nh := bool(tb.call("load_station", "nhighlands", "oldgrowth"))
	await process_frame
	var sky_post: Object = tb.get("sky")
	var env_post: Environment = sky_post.get("env") as Environment if sky_post != null else null
	var sun_post: DirectionalLight3D = sky_post.get("sun") as DirectionalLight3D if sky_post != null else null
	_check(
		env_post != null and env_post.background_mode == Environment.BG_SKY and sun_post != null and sun_post.light_energy > 0.05,
		"Paired underground -> surface transition restores Environment.BG_SKY and sun.light_energy > 0"
	)
	var hl_pass := tb.get("hl_region_pass") as Node3D
	var st_nh: Dictionary = hl_pass.get("last_stats") if hl_pass != null else {}
	var sp_nh := _collect_species_meta(hl_pass)
	_check(
		ok_nh and absf(float(st_nh.get("terrestrial_fauna_ratio", 0.0)) - 0.75) < 0.01,
		"nhighlands/oldgrowth enforces 75.0% terrestrial / 25.0% xeno fauna ratio",
		"ratio=%.3f" % float(st_nh.get("terrestrial_fauna_ratio", 0.0))
	)
	_check(
		not sp_nh.has("chamber_climber") and not sp_nh.has("two-snout-mammoth") and int(sp_nh.get("ridge-ibex", 0)) > 0 and int(sp_nh.get("upland-elk", 0)) > 0 and int(sp_nh.get("frost-trunker", 0)) > 0 and int(sp_nh.get("gapebill", 0)) > 0,
		"nhighlands/oldgrowth eliminates visual proxy stand-ins in favor of dedicated species",
		str(sp_nh)
	)

	# ------------------------------------------------------------------
	# P1.2 — SHIGHLANDS (`cloud` & `conifers` — 100% Terran + hellbender & lion)
	# ------------------------------------------------------------------
	var ok_sh1 := bool(tb.call("load_station", "shighlands", "cloud"))
	await process_frame
	var st_sh1: Dictionary = hl_pass.get("last_stats") if hl_pass != null else {}
	var sp_sh1 := _collect_species_meta(hl_pass)
	_check(
		ok_sh1 and absf(float(st_sh1.get("terrestrial_fauna_ratio", 0.0)) - 1.0) < 0.001 and int(sp_sh1.get("giant-hellbender", 0)) > 0,
		"shighlands/cloud preserves 100% terrestrial ratio and spawns riparian giant-hellbender",
		str(sp_sh1)
	)

	var ok_sh2 := bool(tb.call("load_station", "shighlands", "conifers"))
	await process_frame
	var st_sh2: Dictionary = hl_pass.get("last_stats") if hl_pass != null else {}
	var sp_sh2 := _collect_species_meta(hl_pass)
	_check(
		ok_sh2 and absf(float(st_sh2.get("terrestrial_fauna_ratio", 0.0)) - 1.0) < 0.001 and int(sp_sh2.get("mountain-lion", 0)) > 0,
		"shighlands/conifers preserves 100% terrestrial ratio and spawns apex mountain-lion",
		str(sp_sh2)
	)

	# ------------------------------------------------------------------
	# P1.3 — LEUCOXENE (`cloud-edge` — 3-species 2-level food web, 0 emissives)
	# ------------------------------------------------------------------
	var ok_lx := bool(tb.call("load_station", "leucoxene", "cloud-edge"))
	await process_frame
	var lx_pass := tb.get("lx_region_pass") as Node3D
	var st_lx: Dictionary = lx_pass.get("last_stats") if lx_pass != null else {}
	_check(
		ok_lx and int(st_lx.get("fauna_species", 0)) == 3 and int(st_lx.get("salt_lickers", 0)) > 0 and int(st_lx.get("thin_air_kites", 0)) > 0 and int(st_lx.get("cinder_crawlers", 0)) > 0,
		"leucoxene/cloud-edge spawns 2-trophic-level food web (salt_licker + thin-air-kite + cinder-crawler)",
		str(st_lx)
	)
	_check(_count_emissive_surfaces(lx_pass) == 0, "leucoxene/cloud-edge maintains strict 0 emissive surfaces")

	# ------------------------------------------------------------------
	# P1.4 — SCABLANDS (`coulee` — `coulee_hexapika` homonym disambiguation)
	# ------------------------------------------------------------------
	var ok_sc := bool(tb.call("load_station", "scablands", "coulee"))
	await process_frame
	var sc_pass := tb.get("sc_region_pass") as Node3D
	var sp_sc := _collect_species_meta(sc_pass)
	_check(
		ok_sc and int(sp_sc.get("coulee_hexapika", 0)) > 0 and not sp_sc.has("colonnade_pika"),
		"scablands/coulee spawns 6-limbed coulee_hexapika with 0 colonnade_pika homonym collisions",
		str(sp_sc)
	)

	tb.queue_free()
	await process_frame
	print("p0_p1_fauna_and_economy_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
