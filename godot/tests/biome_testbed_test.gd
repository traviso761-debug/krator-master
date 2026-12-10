# Automated Verification Suite for the 18-Biome Godot Look-Dev Testbed (`godot/tests/biome_testbed_test.gd`).
# Run headless:
#   godot --headless --path godot --script res://tests/biome_testbed_test.gd
# Verifies:
#   1. All 18 required biomes exist, are ready (non-LFS), and are strictly alphabetical A -> Z.
#   2. Every biome has >= 2 walkable stations underneath it (also sorted A -> Z) with world.json + far_terrain.json.
#   3. Main Godot Gallery (`res://gallery.tscn`) exposes the "Biomes Testbed (18)" nav menu with Biome -> Stations UI hierarchy.
#   4. Loading climax, open-woodland, arid, tectonic, hydrothermal, volcanic, and glacial stations in `res://biome_testbed.tscn`
#      builds PBR terrain, far_terrain, grass, understory, landforms, and ecologically weighted 5-stage tree growth cohorts.
extends SceneTree

const BiomeTestbedNav := preload("res://krator/biome_testbed_nav.gd")

const REQUIRED_BIOMES := [
	"batteredisle", "bowl-sedesert", "catch", "copperglacier", "eastabyss", "ebadlands", "ehighlands",
	"firebliss", "galvanic", "geyser", "godshearth", "godstep", "godthrone", "highrift", "k-guilin",
	"labyrinth", "loom-chasms", "northern-hyperjungle", "nwbay", "oidong", "opalvalley",
	"rift", "riftrim", "ringisles", "savage-hyperjungle", "seouterwall", "siphon-pits", "slabfields",
	"stalker-gate", "swbay", "throne", "twins", "xanadu",
]

var fails := 0
var _frame := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _initialize() -> void:
	_check_manifest_and_files()


func _process(_dt: float) -> bool:
	_frame += 1
	if _frame == 1:
		_check_gallery_biomes_menu()
		return false
	if _frame == 2:
		_check_testbed_scene_and_ecology()
		return false
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
	return true


func _check_manifest_and_files() -> void:
	var mf := BiomeTestbedNav.load_manifest()
	var biomes: Array = mf.get("biomes", [])
	var seen := {}
	var names := PackedStringArray()
	var all_ready := true
	var min_stations := 999
	var stations_sorted_ok := true
	var total_stations := 0

	for b_v: Variant in biomes:
		var b: Dictionary = b_v
		var bid := str(b.get("id", ""))
		var bname := str(b.get("name", ""))
		seen[bid] = true
		names.append(bname)
		if not bool(b.get("ready", false)):
			all_ready = false
		var sts: Array = b.get("stations", [])
		min_stations = mini(min_stations, sts.size())
		total_stations += sts.size()
		for i: int in sts.size():
			var st: Dictionary = sts[i]
			if i > 0:
				var prev_nm := str((sts[i - 1] as Dictionary).get("name", "")).to_lower()
				if prev_nm > str(st.get("name", "")).to_lower():
					stations_sorted_ok = false
			var wp := str(st.get("world_path", ""))
			var fp := str(st.get("far_terrain_path", ""))
			if not FileAccess.file_exists(wp) or not FileAccess.file_exists(fp) or KratorGalleryNav.is_lfs_pointer(wp):
				all_ready = false

	var missing := PackedStringArray()
	for req: String in REQUIRED_BIOMES:
		if not seen.has(req):
			missing.append(req)

	ok("all %d required biomes are present in manifest.json" % REQUIRED_BIOMES.size(),
		biomes.size() == REQUIRED_BIOMES.size() and missing.is_empty(),
		"%d biomes, %d stations, missing=%s" % [biomes.size(), total_stations, str(missing)])

	var alpha_ok := names.size() == REQUIRED_BIOMES.size()
	for i: int in range(1, names.size()):
		if names[i - 1].to_lower() >= names[i].to_lower():
			alpha_ok = false
	ok("biomes are strictly sorted alphabetically A -> Z (%s .. %s)" % [
		names[0] if not names.is_empty() else "?",
		names[names.size() - 1] if not names.is_empty() else "?"
	], alpha_ok, ", ".join(names))

	ok("every biome has >= 2 ready walkable stations sorted A -> Z with world.json + far_terrain.json",
		all_ready and min_stations >= 3 and stations_sorted_ok,
		"min_stations=%d, total=%d, all_ready=%s" % [min_stations, total_stations, str(all_ready)])


func _check_gallery_biomes_menu() -> void:
	var g: Control = load("res://gallery.tscn").instantiate()
	root.add_child(g)

	var has_card := false
	for e_v: Variant in g.get("entries"):
		var e: Dictionary = e_v
		if str(e.get("id", "")) == "biome:testbed" and bool(e.get("ready", false)):
			has_card = true
			break
	var btn: Button = g.get("btn_biomes_nav")
	ok("main Gallery registers ready biome:testbed entry and header Biomes Testbed button",
		has_card and btn != null,
		btn.text if btn != null else "missing button")

	g.call("toggle_biomes_nav", true)
	var nav_d: Dictionary = g.get("biomes_nav")
	var panel: PanelContainer = nav_d.get("panel")
	var list_box: VBoxContainer = nav_d.get("list_box")
	var st_dict: Dictionary = nav_d.get("state", {})
	var rendered: PackedStringArray = st_dict.get("rendered_biomes", PackedStringArray())
	ok("Gallery Biomes Nav Menu opens with all %d biome groups and indented station lists" % REQUIRED_BIOMES.size(),
		panel != null and panel.visible and list_box != null and list_box.get_child_count() == REQUIRED_BIOMES.size()
		and rendered.size() == REQUIRED_BIOMES.size(),
		"%d groups rendered" % (list_box.get_child_count() if list_box != null else 0))

	# Test search filter inside nav menu
	var srch: LineEdit = nav_d.get("search")
	srch.text = "Copper Glacier"
	srch.text_changed.emit(srch.text)
	var filtered: PackedStringArray = (nav_d["state"] as Dictionary).get("rendered_biomes", PackedStringArray())
	ok("Gallery Biomes Nav Menu search filters cleanly",
		filtered.size() == 1 and filtered[0] == "Copper Glacier",
		str(filtered))

	g.queue_free()


func _check_testbed_scene_and_ecology() -> void:
	var tb: Node3D = load("res://biome_testbed.tscn").instantiate()
	root.add_child(tb)

	# 1. Closed-canopy climax forest check (Xanadu Floor & Oidong Valley & Catch Oasis)
	var ok_climax := bool(tb.call("load_station", "xanadu", "floor"))
	var upass: Node3D = tb.get("understory_pass")
	var gpass: Node3D = tb.get("grass_pass")
	var lpass: Node3D = tb.get("landform_pass")
	var cc_climax: Dictionary = upass.get("cohort_counts")
	var uc_climax: Dictionary = upass.get("understory_counts")
	var lc_climax: Dictionary = lpass.get("landform_counts")
	var climax_young_r := float(cc_climax.get("young_ratio", 1.0))
	var climax_adults := int(cc_climax.get("mature", 0)) + int(cc_climax.get("veteran", 0))
	var climax_young := int(cc_climax.get("seedling", 0)) + int(cc_climax.get("sapling", 0))
	ok("climax forest (xanadu/floor) has all 5 tree growth stages, dense understory, and fewer young trees than canopy adults",
		ok_climax
		and int(cc_climax.get("total", 0)) > 20
		and climax_adults > climax_young
		and climax_young_r <= 0.28
		and int(uc_climax.get("total", 0)) > 60
		and int(lc_climax.get("total", 0)) > 10,
		"total=%d, S=%d Sp=%d J=%d M=%d V=%d, young_ratio=%.2f, understory=%d" % [
			int(cc_climax.get("total", 0)), int(cc_climax.get("seedling", 0)), int(cc_climax.get("sapling", 0)),
			int(cc_climax.get("juvenile", 0)), int(cc_climax.get("mature", 0)), int(cc_climax.get("veteran", 0)),
			climax_young_r, int(uc_climax.get("total", 0))
		])

	# 2. Open woodland / savanna multi-age recruitment check (Rift Savanna & High Rift Valley)
	var ok_open := bool(tb.call("load_station", "rift", "savannah"))
	var cc_open: Dictionary = upass.get("cohort_counts")
	var gc_open: Dictionary = gpass.get("last_counts")
	var open_young_r := float(cc_open.get("young_ratio", 0.0))
	var all_five_open := (
		int(cc_open.get("seedling", 0)) > 0
		and int(cc_open.get("sapling", 0)) > 0
		and int(cc_open.get("juvenile", 0)) > 0
		and int(cc_open.get("mature", 0)) > 0
		and int(cc_open.get("veteran", 0)) > 0
	)
	ok("open savanna (rift/savannah) exhibits all 5 tree stages, lush 3D grass, and higher young-tree recruitment than climax forest",
		ok_open
		and all_five_open
		and open_young_r > climax_young_r + 0.15
		and (int(gc_open.get("near", 0)) + int(gc_open.get("mid", 0))) > 150,
		"open young_ratio=%.2f vs climax=%.2f, S=%d Sp=%d J=%d M=%d V=%d, grass=%d" % [
			open_young_r, climax_young_r,
			int(cc_open.get("seedling", 0)), int(cc_open.get("sapling", 0)), int(cc_open.get("juvenile", 0)),
			int(cc_open.get("mature", 0)), int(cc_open.get("veteran", 0)),
			int(gc_open.get("near", 0)) + int(gc_open.get("mid", 0))
		])

	# 3. Synthesized Stalker Range / Gate tectonic station check
	var ok_sg := bool(tb.call("load_station", "stalker-gate", "defiles"))
	var cc_sg: Dictionary = upass.get("cohort_counts")
	var lc_sg: Dictionary = lpass.get("landform_counts")
	var far_root: Node3D = tb.get("far_terrain_root")
	ok("stalker-gate/defiles loads terrain, FarTerrain, multi-stage trees, and breccia landforms cleanly",
		ok_sg and far_root.get_child_count() >= 1 and int(cc_sg.get("total", 0)) > 10 and int(lc_sg.get("total", 0)) > 15,
		"trees=%d, landforms=%d, far_nodes=%d" % [int(cc_sg.get("total", 0)), int(lc_sg.get("total", 0)), far_root.get_child_count()])

	# 4. Treeless extreme zones check: Copper Glacier, Godthrone Summit, and God's Hearth Prismatic Basin
	for ex_pair: Array in [
		["copperglacier", "snout"],
		["godthrone", "summit"],
		["godshearth", "prismbasin"],
	]:
		var bid := str(ex_pair[0])
		var sid := str(ex_pair[1])
		var ok_ex := bool(tb.call("load_station", bid, sid))
		var cc_ex: Dictionary = upass.get("cohort_counts")
		var gc_ex: Dictionary = gpass.get("last_counts")
		var lc_ex: Dictionary = lpass.get("landform_counts")
		ok("extreme treeless zone (%s/%s) suppresses trees & grass while populating geological landforms" % [bid, sid],
			ok_ex
			and int(cc_ex.get("total", 0)) == 0
			and int(gc_ex.get("near", 0)) == 0
			and int(lc_ex.get("total", 0)) > 10,
			"trees=%d, grass_near=%d, landforms=%d" % [
				int(cc_ex.get("total", 0)), int(gc_ex.get("near", 0)), int(lc_ex.get("total", 0))
			])

	# 5. Xanadu climate-extreme stations (ranges subnival/alpine & gills breath-karst) exhibit all 5 architectural flora growth stages
	for xa_sid: String in ["ranges", "gills"]:
		var ok_xs := bool(tb.call("load_station", "xanadu", xa_sid))
		var xpass: Node3D = tb.get("xa_station_pass")
		var xstats: Dictionary = xpass.get("last_stats") if xpass != null else {}
		var xstg: Dictionary = xstats.get("stages", {})
		var all5_xa := (
			int(xstg.get("seedling", 0)) > 0
			and int(xstg.get("sapling", 0)) > 0
			and int(xstg.get("juvenile", 0)) > 0
			and int(xstg.get("mature", 0)) > 0
			and int(xstg.get("veteran", 0)) > 0
		)
		ok("xanadu/%s populates extreme-climate flora across all 5 growth stages (seedling..veteran)" % xa_sid,
			ok_xs and all5_xa and int(xstats.get("oriental_clusters", 0)) > 15,
			"stages=%s, clusters=%d" % [str(xstg), int(xstats.get("oriental_clusters", 0))])

	# 5b. Opal Valley stations (glacier periglacial moraines, middlebed opaline-sinter lakes, riftmouth cataract gorge) populate all 5 architectural growth stages
	for ov_sid: String in ["glacier", "middlebed", "riftmouth"]:
		var ok_ov := bool(tb.call("load_station", "opalvalley", ov_sid))
		var opass: Node3D = tb.get("ov_station_pass")
		var ostats: Dictionary = opass.get("last_stats") if opass != null else {}
		var ostg: Dictionary = ostats.get("stages", {})
		var all5_ov := (
			int(ostg.get("seedling", 0)) > 0
			and int(ostg.get("sapling", 0)) > 0
			and int(ostg.get("juvenile", 0)) > 0
			and int(ostg.get("mature", 0)) > 0
			and int(ostg.get("veteran", 0)) > 0
		)
		ok("opalvalley/%s populates photonic & extreme-climate flora across all 5 growth stages (seedling..veteran)" % ov_sid,
			ok_ov and all5_ov and int(ostats.get("opal_clusters", 0)) > 15,
			"stages=%s, clusters=%d" % [str(ostg), int(ostats.get("opal_clusters", 0))])

	# 5c. God's Hearth stations (prismbasin, ventgrove, amberheadwall, terraces, xanaduspill) populate all 5 Hearth growth stages, 3D sinter aprons/rimstone dams, and all 7 endemic & resident caldera hexapod species
	for gh_sid: String in ["prismbasin", "ventgrove", "amberheadwall", "terraces", "xanaduspill"]:
		var ok_gh := bool(tb.call("load_station", "godshearth", gh_sid))
		var ghpass: Node3D = tb.get("gh_station_pass")
		var gstats: Dictionary = ghpass.get("last_stats") if ghpass != null else {}
		var gstg: Dictionary = gstats.get("stages", {})
		var all5_gh := (
			int(gstg.get("seedling", 0)) > 0
			and int(gstg.get("sapling", 0)) > 0
			and int(gstg.get("juvenile", 0)) > 0
			and int(gstg.get("mature", 0)) > 0
			and int(gstg.get("veteran", 0)) > 0
		)
		var geo_ok := int(gstats.get("rimstone_dams", 0)) >= 10 if gh_sid == "terraces" else int(gstats.get("sinter_aprons", 0)) >= 1
		var fauna_ok := int(gstats.get("fauna_species", 0)) == 7 and int(gstats.get("fauna_total", 0)) >= 18
		ok("godshearth/%s populates 5-stage climax guild, 3D sinter/rimstone landforms & all 7 endemic fauna species" % gh_sid,
			ok_gh and all5_gh and int(gstats.get("hearth_clusters", 0)) > 15 and int(gstats.get("springs_dressed", 0)) >= 3 and geo_ok and fauna_ok,
			"stages=%s, springs=%d, aprons=%d, dams=%d, fauna=%d (%d spp)" % [
				str(gstg), int(gstats.get("springs_dressed", 0)), int(gstats.get("sinter_aprons", 0)),
				int(gstats.get("rimstone_dams", 0)), int(gstats.get("fauna_total", 0)), int(gstats.get("fauna_species", 0)),
			])

	# 5d. Rift stations segregate Steamy Abyssal Hyperjungle Floor (jungle, floor, savannah) from Temperate Cloud-Forest Sky-Island (highland, plateau) across 5 flora stages & native fauna guilds
	for rf_sid: String in ["jungle", "floor", "savannah", "highland", "plateau"]:
		var ok_rf := bool(tb.call("load_station", "rift", rf_sid))
		var rfpass: Node3D = tb.get("rf_station_pass")
		var rstats: Dictionary = rfpass.get("last_stats") if rfpass != null else {}
		var rstg: Dictionary = rstats.get("stages", {})
		var all5_rf := (
			int(rstg.get("seedling", 0)) > 0
			and int(rstg.get("sapling", 0)) > 0
			and int(rstg.get("juvenile", 0)) > 0
			and int(rstg.get("mature", 0)) > 0
			and int(rstg.get("veteran", 0)) > 0
		)
		var is_cloud_rf := rf_sid in ["highland", "plateau"]
		var guild_ok := false
		if is_cloud_rf:
			guild_ok = (
				str(rstats.get("guild", "")) == "cloud"
				and int(rstats.get("cloud_trees", 0)) >= 20
				and int(rstats.get("floor_trees", 0)) == 0
				and int(rstats.get("fauna_cloud_count", 0)) >= 18
				and int(rstats.get("fauna_floor_count", 0)) == 0
				and int(rstats.get("fauna_species", 0)) >= 3
			)
		elif rf_sid in ["jungle", "floor"]:
			guild_ok = (
				str(rstats.get("guild", "")) == "floor"
				and int(rstats.get("floor_trees", 0)) >= 20
				and int(rstats.get("cloud_trees", 0)) == 0
				and int(rstats.get("fauna_floor_count", 0)) >= 20
				and int(rstats.get("fauna_cloud_count", 0)) == 0
				and int(rstats.get("fauna_species", 0)) >= 5
			)
		else:
			guild_ok = (
				str(rstats.get("guild", "")) == "floor"
				and int(rstats.get("floor_trees", 0)) >= 10
				and int(rstats.get("cloud_trees", 0)) == 0
				and int(rstats.get("fauna_total", 0)) >= 10
				and int(rstats.get("fauna_species", 0)) >= 3
			)
		ok("rift/%s populates 5-stage alien flora, landforms & habitat-segregated native fauna (%s guild)" % [rf_sid, "cloud-island" if is_cloud_rf else "abyssal-floor"],
			ok_rf and all5_rf and int(rstats.get("alien_clusters", 0)) > 15 and int(rstats.get("landforms_built", 0)) >= 5 and guild_ok,
			"guild=%s, stages=%s, floor_trees=%d, cloud_trees=%d, clusters=%d, fauna=%d (%d spp, floor=%d, cloud=%d)" % [
				str(rstats.get("guild", "")), str(rstg), int(rstats.get("floor_trees", 0)), int(rstats.get("cloud_trees", 0)),
				int(rstats.get("alien_clusters", 0)), int(rstats.get("fauna_total", 0)), int(rstats.get("fauna_species", 0)),
				int(rstats.get("fauna_floor_count", 0)), int(rstats.get("fauna_cloud_count", 0)),
			])

	# 5e. Rift Rim stations keep North Glass Rim (lakes, hearths), South Black Rim (barrens, pass), and West Veiled Rim (escarpment, gorge) distinct across 5 flora stages, water/landforms & native fauna
	for rr_pair: Array in [
		["lakes", "north"],
		["hearths", "north"],
		["barrens", "south"],
		["pass", "south"],
		["escarpment", "west"],
		["gorge", "west"],
	]:
		var rr_sid := str(rr_pair[0])
		var exp_rim := str(rr_pair[1])
		var ok_rr := bool(tb.call("load_station", "riftrim", rr_sid))
		var rrpass: Node3D = tb.get("rr_station_pass")
		var rrs: Dictionary = rrpass.get("last_stats") if rrpass != null else {}
		var rrstg: Dictionary = rrs.get("stages", {})
		var all5_rr := (
			int(rrstg.get("seedling", 0)) > 0
			and int(rrstg.get("sapling", 0)) > 0
			and int(rrstg.get("juvenile", 0)) > 0
			and int(rrstg.get("mature", 0)) > 0
			and int(rrstg.get("veteran", 0)) > 0
		)
		var nt := int(rrs.get("north_trees", 0))
		var st := int(rrs.get("south_trees", 0))
		var wt := int(rrs.get("west_trees", 0))
		var nf := int(rrs.get("fauna_north_count", 0))
		var sf := int(rrs.get("fauna_south_count", 0))
		var wf := int(rrs.get("fauna_west_count", 0))
		var rim_seg_ok := false
		if exp_rim == "north":
			rim_seg_ok = (nt >= 15 and st == 0 and wt == 0 and nf >= 15 and sf == 0 and wf == 0)
		elif exp_rim == "south":
			rim_seg_ok = (st >= 10 and nt == 0 and wt == 0 and sf >= 15 and nf == 0 and wf == 0)
		else:
			rim_seg_ok = (wt >= 20 and nt == 0 and st == 0 and wf >= 15 and nf == 0 and sf == 0)
		ok("riftrim/%s populates distinct %s-rim 5-stage flora, water/landforms & segregated native fauna" % [rr_sid, exp_rim],
			ok_rr
			and str(rrs.get("rim", "")) == exp_rim
			and all5_rr
			and int(rrs.get("rim_clusters", 0)) >= 20
			and int(rrs.get("water_surfaces_built", 0)) >= 1
			and int(rrs.get("landforms_built", 0)) >= 3
			and int(rrs.get("fauna_species", 0)) == 3
			and rim_seg_ok,
			"rim=%s, stages=%s, trees(N=%d S=%d W=%d), clusters=%d, water=%d, landforms=%d, fauna(N=%d S=%d W=%d)" % [
				str(rrs.get("rim", "")), str(rrstg), nt, st, wt, int(rrs.get("rim_clusters", 0)),
				int(rrs.get("water_surfaces_built", 0)), int(rrs.get("landforms_built", 0)), nf, sf, wf,
			])

	# 5f. Combined Mountainous / Volcanic / Glacier Region Pass (`godthrone` + `copperglacier` + `firebliss`):
	#     Verifies smooth FarTerrain normal/cavity texture (`has_nc_tex`), Tier-3 Far-Horizon Skyline Landforms,
	#     grounded 3D glaciovolcanic landmarks, airless flora suppression on high `godthrone/flank`, and zero emissive fog!
	for mvg_pair: Array in [
		["godthrone", "summit"],
		["godthrone", "blood"],
		["godthrone", "flank"],
		["copperglacier", "snout"],
		["copperglacier", "azurite"],
		["firebliss", "vale"],
		["firebliss", "glen"],
		["firebliss", "mons"],
	]:
		var m_bid := str(mvg_pair[0])
		var m_sid := str(mvg_pair[1])
		var ok_mvg := bool(tb.call("load_station", m_bid, m_sid))
		var mvg_p: Node3D = tb.get("mvg_region_pass")
		var ms: Dictionary = mvg_p.get("last_stats") if mvg_p != null else {}
		var ft_root: Node3D = tb.get("far_terrain_root")
		var ft_mi: MeshInstance3D = ft_root.get_node_or_null("FarTerrain") as MeshInstance3D if ft_root != null else null
		var ft_mat: ShaderMaterial = ft_mi.material_override as ShaderMaterial if ft_mi != null else null
		var has_far_nc := ft_mat != null and bool(ft_mat.get_shader_parameter("has_nc_tex"))
		var lf_p: Node3D = tb.get("landform_pass")
		var lfc: Dictionary = lf_p.get("landform_counts") if lf_p != null else {}
		var airless_ok := true
		if m_bid == "godthrone" and m_sid == "flank":
			var us_p: Node3D = tb.get("understory_pass")
			var gr_p: Node3D = tb.get("grass_pass")
			var cc_f: Dictionary = us_p.get("cohort_counts") if us_p != null else {}
			var gc_f: Dictionary = gr_p.get("last_counts") if gr_p != null else {}
			airless_ok = int(cc_f.get("total", -1)) == 0 and int(gc_f.get("near", -1)) == 0
		var sky_n: Node3D = tb.get("sky")
		var env_m: Environment = sky_n.get("env") if sky_n != null else null
		var no_emissive_fog := env_m == null or env_m.volumetric_fog_emission_energy == 0.0
		ok("%s/%s builds MVG landmarks, FarTerrain normal/cavity LOD, far skyline outcrops & clean atmosphere" % [m_bid, m_sid],
			ok_mvg
			and int(ms.get("landmarks_built", 0)) >= 1
			and has_far_nc
			and int(lfc.get("far_outcrops", 0)) >= 1
			and airless_ok
			and no_emissive_fog,
			"landmarks=%d, buckets=%d, items=%d, water=%d, has_far_nc=%s, far_outcrops=%d, total_lf=%d, airless_ok=%s, no_emissive_fog=%s" % [
				int(ms.get("landmarks_built", 0)), int(ms.get("buckets_dressed", 0)), int(ms.get("items_dressed", 0)),
				int(ms.get("water_surfaces", 0)), str(has_far_nc), int(lfc.get("far_outcrops", 0)), int(lfc.get("total", 0)),
				str(airless_ok), str(no_emissive_fog),
			])

	# 5g. Galvanic ("The Rift Battery") stations (`strand`, `deep`, `gossan`):
	#     Verifies 5-stage <= 3.2 m electro-trophic flora, geochemical water & landmarks, Ochre Wader hexapod fauna,
	#     0 marine cathode towers & 0 iron-hat battery items on upland `gossan`, and STRICTLY 0 emissive materials (`noGlow`)!
	for gv_sid: String in ["strand", "deep", "gossan"]:
		var ok_gv := bool(tb.call("load_station", "galvanic", gv_sid))
		var gv_p: Node3D = tb.get("gv_station_pass")
		var gs: Dictionary = gv_p.get("last_stats") if gv_p != null else {}
		var gstg: Dictionary = gs.get("stages", {})
		var all5_gv := (
			int(gstg.get("seedling", 0)) > 0
			and int(gstg.get("sapling", 0)) > 0
			and int(gstg.get("juvenile", 0)) > 0
			and int(gstg.get("mature", 0)) > 0
			and int(gstg.get("veteran", 0)) > 0
		)
		var ct := int(gs.get("cathode_towers", -1))
		var marine_ok := (ct == 0) if gv_sid == "gossan" else (ct > 0)
		var hat_ok := int(gs.get("iron_hat_battery_items", -1)) == 0
		var stature_ok := float(gs.get("max_stature_m", 99.0)) > 0.2 and float(gs.get("max_stature_m", 99.0)) <= 3.2
		var wr_gv: Node3D = tb.get("world_root")
		var emissive_cnt := _count_emissive_materials(wr_gv) + _count_emissive_materials(gv_p)
		var sky_g: Node3D = tb.get("sky")
		var env_g: Environment = sky_g.get("env") if sky_g != null else null
		var fog_no_glow := env_g == null or env_g.volumetric_fog_emission_energy == 0.0
		ok("galvanic/%s populates 5-stage <=3.2m electro-flora, water/landmarks, hexapod fauna & strictly 0 emissive materials (noGlow)" % gv_sid,
			ok_gv
			and all5_gv
			and stature_ok
			and marine_ok
			and hat_ok
			and int(gs.get("items_dressed", 0)) >= 30
			and int(gs.get("water_surfaces", 0)) >= 5
			and int(gs.get("landmarks_built", 0)) >= 2
			and int(gs.get("fauna_total", 0)) >= 11
			and emissive_cnt == 0
			and fog_no_glow,
			"stages=%s, max_h=%.2fm, cathode_towers=%d, hat_items=%d, items=%d, water=%d, lm=%d, fauna=%d, emissive_mats=%d" % [
				str(gstg), float(gs.get("max_stature_m", 0.0)), ct, int(gs.get("iron_hat_battery_items", -1)),
				int(gs.get("items_dressed", 0)), int(gs.get("water_surfaces", 0)), int(gs.get("landmarks_built", 0)),
				int(gs.get("fauna_total", 0)), emissive_cnt,
			])

	# 5h. Labyrinth ("Chaos Canyon & Mammoth-Steppe") stations (`gate`, `paddocks`, `mesas`, `pits`):
	#     Verifies Hall of Heroes & Kimr Stepped Pueblo architecture, 5-stage browsed Mammoth-Steppe flora,
	#     strict Giant Wild Melon (warm stations) vs Iridescent Pit Tarn (`pits` only) segregation,
	#     megafauna wallows/boneyards/rubbing-rocks/Kimr skull totems, Pleistocene megafauna & Two-Snout vignettes,
	#     and strictly 0 emissive materials / 0 emissive fog!
	for lb_sid: String in ["gate", "paddocks", "mesas", "pits"]:
		var ok_lb := bool(tb.call("load_station", "labyrinth", lb_sid))
		var lb_p: Node3D = tb.get("lb_station_pass")
		var ls: Dictionary = lb_p.get("last_stats") if lb_p != null else {}
		var lstg: Dictionary = ls.get("stages", {})
		var all5_lb := (
			int(lstg.get("seedling", 0)) > 0
			and int(lstg.get("sapling", 0)) > 0
			and int(lstg.get("juvenile", 0)) > 0
			and int(lstg.get("mature", 0)) > 0
			and int(lstg.get("veteran", 0)) > 0
		)
		var arch_n := int(ls.get("host_arch_buckets", 0))
		var arch_ok := (arch_n >= 15) if lb_sid == "gate" else ((arch_n >= 10) if lb_sid == "mesas" else true)
		var melons := int(ls.get("wild_melon_patches", -1))
		var tarn_ir := int(ls.get("pit_tarn_iridescent", -1))
		var seg_ok := (melons == 0 and tarn_ir > 0) if lb_sid == "pits" else (melons > 0 and tarn_ir == 0)
		var sign_ok := (
			int(ls.get("wallows_built", 0)) > 0
			and int(ls.get("boneyards_built", 0)) > 0
			and int(ls.get("rubbing_rocks_built", 0)) > 0
			and (int(ls.get("kimr_totems_built", 0)) > 0 if lb_sid in ["gate", "mesas"] else true)
		)
		var f_by_sp: Dictionary = ls.get("fauna_by_species", {})
		var fauna_ok := (
			int(ls.get("fauna_total", 0)) >= 12
			and int(ls.get("fauna_species", 0)) >= 4
			and (int(ls.get("two_snout_vignettes", 0)) >= 1 if lb_sid in ["gate", "paddocks"] else true)
			and (int(f_by_sp.get("woolly-mammoth", 0)) >= 1 and int(f_by_sp.get("woolly-rhino", 0)) >= 1 if lb_sid == "pits" else int(f_by_sp.get("great-aurochs", 0)) >= 1 or lb_sid == "mesas")
		)
		var wr_lb: Node3D = tb.get("world_root")
		var lb_emissive := _count_emissive_materials(wr_lb) + _count_emissive_materials(lb_p)
		var sky_lb: Node3D = tb.get("sky")
		var env_lb: Environment = sky_lb.get("env") if sky_lb != null else null
		var lb_fog_ok := env_lb == null or env_lb.volumetric_fog_emission_energy == 0.0
		ok("labyrinth/%s populates architecture, 5-stage browsed steppe flora, melon/tarn segregation, megafauna sign, Pleistocene fauna & 0 emissives" % lb_sid,
			ok_lb
			and arch_ok
			and all5_lb
			and seg_ok
			and sign_ok
			and fauna_ok
			and lb_emissive == 0
			and lb_fog_ok,
			"arch=%d, stages=%s, melons=%d, tarn_ir=%d, wallows=%d, bones=%d, rub=%d, totems=%d, fauna=%d (%s), vignettes=%d, emissive=%d" % [
				arch_n, str(lstg), melons, tarn_ir, int(ls.get("wallows_built", 0)), int(ls.get("boneyards_built", 0)),
				int(ls.get("rubbing_rocks_built", 0)), int(ls.get("kimr_totems_built", 0)),
				int(ls.get("fauna_total", 0)), str(f_by_sp), int(ls.get("two_snout_vignettes", 0)), lb_emissive,
			])

	# 5i. Catch Oases & Crossing Stops (9 microstations): compounds, 5-stage flora, live caravans, fauna, 0 visible Stalkers & 0 fog emission
	for ct_sid: String in ["kolli", "arfwai", "stair", "bitta", "lasso", "salt-al-ban", "sand-sea", "white-dragon", "gills-candles"]:
		var ok_ct := bool(tb.call("load_station", "catch", ct_sid))
		var ct_p: Node3D = tb.get("ct_station_pass")
		var cs: Dictionary = ct_p.get("last_stats") if ct_p != null else {}
		var cstg: Dictionary = cs.get("stages", {})
		var all5_ct := (
			int(cstg.get("seedling", 0)) > 0
			and int(cstg.get("sapling", 0)) > 0
			and int(cstg.get("juvenile", 0)) > 0
			and int(cstg.get("mature", 0)) > 0
			and int(cstg.get("veteran", 0)) > 0
		)
		var wr_ct: Node3D = tb.get("world_root")
		var vis_stalkers := _count_visible_stalker_nodes(wr_ct) + _count_visible_stalker_nodes(ct_p)
		var sky_ct: Node3D = tb.get("sky")
		var env_ct: Environment = sky_ct.get("env") if sky_ct != null else null
		var ct_fog_ok := env_ct == null or env_ct.volumetric_fog_emission_energy == 0.0
		ok("catch/%s populates bespoke oasis/stop compounds, 5-stage flora, caravans, fauna, 0 visible Stalkers & 0 fog glow" % ct_sid,
			ok_ct
			and int(cs.get("compounds_placed", 0)) >= 1
			and int(cs.get("caravan_rigs", 0)) >= 3
			and int(cs.get("fauna_total", 0)) >= 2
			and all5_ct
			and vis_stalkers == 0
			and ct_fog_ok,
			"compounds=%d, caravans=%d, fauna=%d, stages=%s, vis_stalkers=%d" % [
				int(cs.get("compounds_placed", 0)), int(cs.get("caravan_rigs", 0)),
				int(cs.get("fauna_total", 0)), str(cstg), vis_stalkers
			])

	# 5j. Twins / Two Horns Guide-Path Stops & Traps (12 microstations)
	for tw_sid: String in [
		"route-a-choke-portal", "route-a-first-breath", "route-a-tally-hall", "route-a-north-arch",
		"route-b-sinter-gate", "route-b-mud-kettle", "route-b-brazier", "route-b-brimstone-tarn", "route-b-catch-lookout",
		"trap-red-cistern", "trap-shroud-vale", "erebus-rime-twin",
	]:
		var ok_tw := bool(tb.call("load_station", "twins", tw_sid))
		var tw_p: Node3D = tb.get("twins_station_pass") if tb.get("twins_station_pass") != null else tb.get("tw_station_pass")
		var ts: Dictionary = tw_p.get("last_stats") if tw_p != null else {}
		var tstg: Dictionary = ts.get("stages", {})
		var expect_flora := not (tw_sid in ["route-a-tally-hall", "trap-red-cistern", "trap-shroud-vale"])
		var all5_tw := (not expect_flora) or (
			int(tstg.get("seedling", 0)) > 0
			and int(tstg.get("sapling", 0)) > 0
			and int(tstg.get("juvenile", 0)) > 0
			and int(tstg.get("mature", 0)) > 0
			and int(tstg.get("veteran", 0)) > 0
		)
		var erebus_ok := (tw_sid != "erebus-rime-twin") or int(ts.get("erebus_chimneys", 0)) >= 10
		var sky_tw: Node3D = tb.get("sky")
		var env_tw: Environment = sky_tw.get("env") if sky_tw != null else null
		var tw_fog_ok := env_tw == null or env_tw.volumetric_fog_emission_energy == 0.0
		ok("twins/%s populates Two-Horns guide stop/trap setpieces, caravans, fauna, geothermal flora & 0 fog glow" % tw_sid,
			ok_tw
			and int(ts.get("compounds_placed", 0)) >= 1
			and int(ts.get("caravan_rigs", 0)) >= 2
			and int(ts.get("fauna_total", 0)) >= 1
			and all5_tw
			and erebus_ok
			and tw_fog_ok,
			"compounds=%d, caravans=%d, fauna=%d, stages=%s, erebus=%d" % [
				int(ts.get("compounds_placed", 0)), int(ts.get("caravan_rigs", 0)),
				int(ts.get("fauna_total", 0)), str(tstg), int(ts.get("erebus_chimneys", 0))
			])

	# 5k. Bowl Desert, Godsgate / Bab al-Hawa & Stalker-Gate Caravan Corridor
	for bc_pair: Array in [
		["bowl-sedesert", "bowl"], ["bowl-sedesert", "jabal-solta"], ["bowl-sedesert", "mantis"],
		["bowl-sedesert", "oasis"], ["bowl-sedesert", "parabola-apron"], ["bowl-sedesert", "steppe"],
		["seouterwall", "babalhawa"], ["stalker-gate", "defiles"], ["stalker-gate", "vapora"],
	]:
		var b_id := str(bc_pair[0])
		var s_id := str(bc_pair[1])
		var ok_bc := bool(tb.call("load_station", b_id, s_id))
		var bc_p: Node3D = tb.get("bc_region_pass")
		var bs: Dictionary = bc_p.get("last_stats") if bc_p != null else {}
		var bstg: Dictionary = bs.get("stages", {})
		var all5_bc := (
			int(bstg.get("seedling", 0)) > 0
			and int(bstg.get("sapling", 0)) > 0
			and int(bstg.get("juvenile", 0)) > 0
			and int(bstg.get("mature", 0)) > 0
			and int(bstg.get("veteran", 0)) > 0
		)
		var sky_bc: Node3D = tb.get("sky")
		var env_bc: Environment = sky_bc.get("env") if sky_bc != null else null
		var bc_fog_ok := env_bc == null or env_bc.volumetric_fog_emission_energy == 0.0
		ok("%s/%s populates regional compounds, 5-stage flora, live caravans, endemic fauna & 0 fog glow" % [b_id, s_id],
			ok_bc
			and int(bs.get("compounds_placed", 0)) >= 2
			and int(bs.get("caravan_rigs", 0)) >= 3
			and int(bs.get("fauna_total", 0)) >= 2
			and all5_bc
			and bc_fog_ok,
			"compounds=%d, caravans=%d, fauna=%d, stages=%s" % [
				int(bs.get("compounds_placed", 0)), int(bs.get("caravan_rigs", 0)),
				int(bs.get("fauna_total", 0)), str(bstg)
			])

	# 5l. Cohesive Oidong + High Rift Graphical/Station Pass & Shared Serene Terrestrial Fauna with Xanadu
	for oh_pair: Array in [
		["oidong", "lotus-mirror"], ["oidong", "valley"], ["oidong", "passes"], ["oidong", "hearths"],
		["highrift", "valley"], ["highrift", "mirror"], ["highrift", "wedge"], ["highrift", "coulee"], ["highrift", "gjar"],
	]:
		var ob_id := str(oh_pair[0])
		var os_id := str(oh_pair[1])
		var ok_oh := bool(tb.call("load_station", ob_id, os_id))
		var oh_p: Node3D = tb.get("oh_region_pass")
		var ohs: Dictionary = oh_p.get("last_stats") if oh_p != null else {}
		var ohstg: Dictionary = ohs.get("stages", {})
		var all5_oh := (
			int(ohstg.get("seedling", 0)) > 0
			and int(ohstg.get("sapling", 0)) > 0
			and int(ohstg.get("juvenile", 0)) > 0
			and int(ohstg.get("mature", 0)) > 0
			and int(ohstg.get("veteran", 0)) > 0
		)
		var treeless_ok := (not (os_id in ["passes", "wedge"])) or int(ohs.get("trees_placed", 0)) == 0
		var sky_oh: Node3D = tb.get("sky")
		var env_oh: Environment = sky_oh.get("env") if sky_oh != null else null
		var oh_fog_ok := env_oh == null or env_oh.volumetric_fog_emission_energy == 0.0
		ok("%s/%s builds cohesive 3D landmarks, 5-stage flora, serene terrestrial fauna & 0 fog glow" % [ob_id, os_id],
			ok_oh
			and int(ohs.get("landmarks_built", 0)) >= 2
			and int(ohs.get("fauna_total", 0)) >= 2
			and all5_oh
			and treeless_ok
			and oh_fog_ok,
			"landmarks=%d, shrines=%d, fauna=%d, trees=%d, stages=%s" % [
				int(ohs.get("landmarks_built", 0)), int(ohs.get("shrines_placed", 0)),
				int(ohs.get("fauna_total", 0)), int(ohs.get("trees_placed", 0)), str(ohstg)
			])

	for xa_sid: String in ["steppe", "floor", "ranges"]:
		var ok_xa := bool(tb.call("load_station", "xanadu", xa_sid))
		var xa_p: Node3D = tb.get("xa_station_pass")
		var xas: Dictionary = xa_p.get("last_stats") if xa_p != null else {}
		ok("xanadu/%s shares peaceful terrestrial fauna guild with Oidong & High Rift" % xa_sid,
			ok_xa and int(xas.get("fauna_total", 0)) >= 3 and int(xas.get("fauna_species", 0)) >= 2,
			"fauna_total=%d, fauna_species=%d" % [int(xas.get("fauna_total", 0)), int(xas.get("fauna_species", 0))])

	# 5m. SE Outer Wall (7 stations incl. jadecrest) & Stalker Range/Gate (4 stations) Near/Mid/Far Mountain Pass
	for mtn_pair: Array in [
		["seouterwall", "babalhawa"], ["seouterwall", "gatetarn"], ["seouterwall", "ambertarn"],
		["seouterwall", "mirrorscarp"], ["seouterwall", "jadecrest"], ["seouterwall", "coppertarn"], ["seouterwall", "crest"],
		["stalker-gate", "defiles"], ["stalker-gate", "gatehouse"], ["stalker-gate", "north-col"], ["stalker-gate", "vapora"],
	]:
		var mb_id := str(mtn_pair[0])
		var ms_id := str(mtn_pair[1])
		var ok_mtn := bool(tb.call("load_station", mb_id, ms_id))
		var m_p: Node3D = tb.get("bc_region_pass")
		var ms: Dictionary = m_p.get("last_stats") if m_p != null else {}
		var mstg: Dictionary = ms.get("stages", {})
		var all5_mtn := (
			int(mstg.get("seedling", 0)) > 0
			and int(mstg.get("sapling", 0)) > 0
			and int(mstg.get("juvenile", 0)) > 0
			and int(mstg.get("mature", 0)) > 0
			and int(mstg.get("veteran", 0)) > 0
		)
		var stalker_zero_ok := (mb_id != "stalker-gate") or _count_visible_stalker_nodes(tb) == 0
		var sky_mtn: Node3D = tb.get("sky")
		var env_mtn: Environment = sky_mtn.get("env") if sky_mtn != null else null
		var mtn_fog_ok := env_mtn == null or env_mtn.volumetric_fog_emission_energy == 0.0
		ok("%s/%s builds Near/Mid/Far 3D cordilleran relief, dry-shore staging, 5-stage flora & 0 fog glow" % [mb_id, ms_id],
			ok_mtn
			and int(ms.get("mountain_near_boulders", 0)) >= 40
			and int(ms.get("mountain_mid_massifs", 0)) >= 4
			and int(ms.get("mountain_far_peaks", 0)) >= 7
			and int(ms.get("compounds_placed", 0)) >= 2
			and int(ms.get("caravan_rigs", 0)) >= 1
			and all5_mtn
			and stalker_zero_ok
			and mtn_fog_ok,
			"near=%d, mid=%d, far=%d, compounds=%d, caravans=%d, stages=%s" % [
				int(ms.get("mountain_near_boulders", 0)), int(ms.get("mountain_mid_massifs", 0)),
				int(ms.get("mountain_far_peaks", 0)), int(ms.get("compounds_placed", 0)),
				int(ms.get("caravan_rigs", 0)), str(mstg)
			])

	# 5n. SE Tectonic Basin (`loom-chasms`, `siphon-pits`, `slabfields` — 18 walkable stations + TbTerrain geological math):
	var TbTerrain := load("res://tectonic_basin/tb_terrain.gd")
	var flex_moat: Dictionary = TbTerrain.flexural_hinge_deflection(12000.0)
	var flex_hinge: Dictionary = TbTerrain.flexural_hinge_deflection(62831.8)
	var flex_bulge: Dictionary = TbTerrain.flexural_hinge_deflection(105000.0)
	var arete_c: Dictionary = TbTerrain.eval_arete_septum(0.0, 0.0, 4269.0, 3850.0)
	var arete_n: Dictionary = TbTerrain.eval_arete_septum(0.0, -45.0, 4269.0, 3850.0)
	var cat_hang: Dictionary = TbTerrain.solve_kspan_catenary(Vector3(0.0, 100.0, 0.0), Vector3(180.0, 96.0, 0.0), 0.025, false, 0.09, 0.92)
	var cat_up: Dictionary = TbTerrain.solve_kspan_catenary(Vector3(0.0, 100.0, 0.0), Vector3(180.0, 96.0, 0.0), 0.038, true, 0.032, 0.92)
	var cat_mid_hang: Vector3 = TbTerrain.sample_kspan_point(cat_hang, 0.5)
	var cat_mid_up: Vector3 = TbTerrain.sample_kspan_point(cat_up, 0.5)
	ok("TbTerrain flexural hinge, 6m arete septum, and 60-step 3D KSPAN catenary/pioneer solvers satisfy physical invariants",
		str(flex_moat.get("regime", "")) == "compressional_slab"
		and str(flex_hinge.get("regime", "")) == "hinge_maar"
		and str(flex_bulge.get("regime", "")) == "tensile_chasm"
		and float(arete_c.get("h", 0.0)) > 4267.0
		and float(arete_n.get("h", 5000.0)) < 3900.0
		and bool(cat_hang.get("ok", false))
		and bool(cat_up.get("ok", false))
		and cat_mid_hang.y < 96.0
		and cat_mid_up.y > 100.0,
		"moat=%s, hinge=%s, bulge=%s, arete(0)=%.1f, arete(-45)=%.1f, hang_mid=%.1f, up_mid=%.1f" % [
			str(flex_moat.get("regime", "")), str(flex_hinge.get("regime", "")), str(flex_bulge.get("regime", "")),
			float(arete_c.get("h", 0.0)), float(arete_n.get("h", 0.0)), cat_mid_hang.y, cat_mid_up.y
		])

	var tb_stations := [
		["loom-chasms", "loom"], ["loom-chasms", "cradle"], ["loom-chasms", "spindle-fan"],
		["loom-chasms", "monocline"], ["loom-chasms", "caelum"], ["loom-chasms", "whiteloom"],
		["siphon-pits", "pitfloor"], ["siphon-pits", "terraces"], ["siphon-pits", "polynya"],
		["siphon-pits", "scarp"], ["siphon-pits", "arete"], ["siphon-pits", "gjar-siphon-hinge"],
		["slabfields", "foot"], ["slabfields", "leaner"], ["slabfields", "halves"],
		["slabfields", "siphon-breach"], ["slabfields", "warp-head"], ["slabfields", "relay-corridor"],
	]
	for tb_pair: Array in tb_stations:
		var t_bid := str(tb_pair[0])
		var t_sid := str(tb_pair[1])
		var ok_tb := bool(tb.call("load_station", t_bid, t_sid))
		var tb_p: Node3D = tb.get("tb_region_pass")
		var tbs: Dictionary = tb_p.get("last_stats") if tb_p != null else {}
		var tbstg: Dictionary = tbs.get("stages", {})
		var all5_tb := (
			int(tbstg.get("seedling", 0)) > 0
			and int(tbstg.get("sapling", 0)) > 0
			and int(tbstg.get("juvenile", 0)) > 0
			and int(tbstg.get("mature", 0)) > 0
			and int(tbstg.get("veteran", 0)) > 0
		)
		var cc_tb: Dictionary = upass.get("cohort_counts")
		var uc_tb: Dictionary = upass.get("understory_counts")
		var gc_tb: Dictionary = gpass.get("last_counts")
		var pure_xeno_ok := int(cc_tb.get("total", -1)) == 0 and int(uc_tb.get("total", -1)) == 0
		var t_fauna: Dictionary = tbs.get("fauna", {})
		var spec_ok := true
		var wr_tb: Node3D = tb.get("world_root")
		if t_bid == "loom-chasms" and t_sid == "loom":
			var kept_exported_cables := 0
			var it_n := wr_tb.get_node_or_null("Items") if wr_tb != null else null
			if it_n != null:
				for ch_c: Node in it_n.get_children():
					if ch_c is MultiMeshInstance3D and (ch_c as Node3D).visible:
						var km_c: Dictionary = ch_c.get_meta("krator", {}) if ch_c.has_meta("krator") else {}
						if str(km_c.get("id", "")).contains("loom-chasms/cable") and (ch_c as MultiMeshInstance3D).multimesh.instance_count > 0:
							kept_exported_cables += (ch_c as MultiMeshInstance3D).multimesh.instance_count
			spec_ok = kept_exported_cables > 0 and int(tbs.get("cables_built", 0)) >= 5 and int(t_fauna.get("cable-stryder", 0)) >= 2
		elif t_bid == "loom-chasms" and t_sid == "whiteloom":
			spec_ok = int(t_fauna.get("halite-sifter", 0)) >= 5 and int(gc_tb.get("near", -1)) == 0
		elif t_sid in ["cradle", "spindle-fan", "terraces", "polynya", "siphon-breach", "relay-corridor"]:
			spec_ok = int(tbs.get("homestead_pieces", 0)) >= 4 and int(tbs.get("yuni_flora", 0)) >= 80 and int(t_fauna.get("bactrian-camel", 0)) >= 1
		elif t_bid == "siphon-pits" and t_sid == "pitfloor":
			spec_ok = tb_p.find_child("WalkInAmethystGeode", true, false) != null and tb_p.find_child("SiphonInversionFogDeck", true, false) != null and int(t_fauna.get("pipe-borer", 0)) >= 3 and int(gc_tb.get("near", -1)) == 0
		elif t_bid == "siphon-pits" and t_sid == "arete":
			spec_ok = tb_p.find_child("SiphonInversionFogDeck", true, false) != null and int(tbs.get("homestead_pieces", 0)) >= 1 and int(t_fauna.get("flenser-hound", 0)) >= 3 and int(gc_tb.get("near", -1)) == 0
		elif t_bid == "siphon-pits" and t_sid in ["gjar-siphon-hinge", "scarp"]:
			spec_ok = tb_p.find_child("SiphonInversionFogDeck", true, false) != null
		elif t_bid == "slabfields" and t_sid == "foot":
			spec_ok = tb_p.find_child("SturzstromMegablockCave", true, false) != null and int(t_fauna.get("slabhorn", 0)) >= 2
		elif t_bid == "slabfields" and t_sid == "leaner":
			spec_ok = tb_p.find_child("BradyseismicTiltedWatchRuin", true, false) != null and int(t_fauna.get("slabhorn", 0)) >= 2
		elif t_bid == "slabfields" and t_sid == "halves":
			spec_ok = tb_p.find_child("RanjosOutlawSeat", true, false) != null and int(tbs.get("homestead_pieces", 0)) >= 5
		elif t_bid == "slabfields" and t_sid == "warp-head":
			spec_ok = tb_p.find_child("SilicifiedLoessNeedle_0", true, false) != null and int(tbs.get("cables_built", 0)) >= 5 and int(t_fauna.get("cable-stryder", 0)) >= 2
		var tb_emissive := _count_emissive_materials(tb_p)
		var sky_tb: Node3D = tb.get("sky")
		if t_bid == "siphon-pits" and t_sid == "pitfloor" and sky_tb != null:
			sky_tb.set("hour", 22.5)
			sky_tb.call("_update")
			tb_p.call("_process", 0.016)
		var env_tb: Environment = sky_tb.get("env") if sky_tb != null else null
		var tb_fog_ok := env_tb == null or env_tb.volumetric_fog_emission_energy == 0.0
		if t_bid == "siphon-pits" and t_sid == "pitfloor" and sky_tb != null:
			sky_tb.set("hour", 15.0)
			sky_tb.call("_update")
		ok("%s/%s builds faithful Tectonic Basin geology, 5-stage xeno/Yuni biology, hexapods/homesteads & 0 fog glow" % [t_bid, t_sid],
			ok_tb and all5_tb and pure_xeno_ok and spec_ok and tb_emissive == 0 and tb_fog_ok,
			"alien=%d, yuni=%d, home=%d, cables=%d, stages=%s, fauna=%s, emissive=%d" % [
				int(tbs.get("alien_flora", 0)), int(tbs.get("yuni_flora", 0)), int(tbs.get("homestead_pieces", 0)),
				int(tbs.get("cables_built", 0)), str(tbstg), str(t_fauna), tb_emissive
			])

	# 5o. Arid East Full Godot Elaboration (SE Desert / Bowl 8 stations, E Badlands 6 stations, East Abyss 5 stations):
	#     3-Tier 1K-PBR anti-monotony landforms, 5-stage flora, mostly-terrestrial (SE Desert & E Badlands >=75%) vs
	#     ~50/50 (East Abyss 40..60%) fauna ratios, cultural setpieces, insolation-coupled heat shimmer, 3D swirling
	#     sand devils, and strict nighttime shutoff (`0` night glow, `0` Stalker mechs).
	var ae_stations := [
		["bowl-sedesert", "oasis"], ["bowl-sedesert", "abyss-cataract"], ["bowl-sedesert", "bowl"], ["bowl-sedesert", "jabal-solta"],
		["bowl-sedesert", "erg-kaluts"], ["bowl-sedesert", "mantis"], ["bowl-sedesert", "parabola-apron"], ["bowl-sedesert", "steppe"],
		["ebadlands", "hoodoos"], ["ebadlands", "waste"], ["ebadlands", "slot-escarpment"],
		["ebadlands", "canyons"], ["ebadlands", "montane"], ["ebadlands", "tundra"],
		["eastabyss", "chasm"], ["eastabyss", "delta-sabkha"], ["eastabyss", "lakes"],
		["eastabyss", "savanna-belt"], ["eastabyss", "bench"],
	]
	for ae_pair: Array in ae_stations:
		var a_bid := str(ae_pair[0])
		var a_sid := str(ae_pair[1])
		var sky_ae: Node3D = tb.get("sky")
		if sky_ae != null:
			sky_ae.set("hour", 15.0)
			sky_ae.call("_update")
		var ok_ae := bool(tb.call("load_station", a_bid, a_sid))
		var ae_p: Node3D = tb.get("ae_region_pass")
		var aes: Dictionary = ae_p.get("last_stats") if ae_p != null else {}
		var aestg: Dictionary = aes.get("stages", {})
		var all5_ae := (
			int(aestg.get("seedling", 0)) > 0
			and int(aestg.get("sapling", 0)) > 0
			and int(aestg.get("juvenile", 0)) > 0
			and int(aestg.get("mature", 0)) > 0
			and int(aestg.get("veteran", 0)) > 0
		)
		var relief_tot := int(aes.get("near_landforms", 0)) + int(aes.get("mid_landforms", 0)) + int(aes.get("far_landforms", 0))
		var terr_ratio := float(aes.get("terrestrial_species_ratio", 0.0))
		var fauna_ratio_ok := (
			(terr_ratio >= 0.40 and terr_ratio <= 0.60 and int(aes.get("terrestrial_species_count", 0)) >= 4 and int(aes.get("alien_species_count", 0)) >= 4)
			if a_bid == "eastabyss"
			else (terr_ratio >= 0.75 and int(aes.get("fauna_species", 0)) >= 5)
		)
		var ae_spec_ok := true
		if a_bid == "ebadlands" and a_sid == "canyons":
			ae_spec_ok = ae_p.find_child("YuniCliffColonnadeArcade", true, false) != null
		elif a_bid == "ebadlands" and a_sid == "slot-escarpment":
			ae_spec_ok = ae_p.find_child("YuniSabilSlotCistern", true, false) != null and ae_p.find_child("QanatMotherWellCollar_0", true, false) != null
		elif a_bid == "ebadlands" and a_sid == "tundra":
			ae_spec_ok = ae_p.find_child("GlacierSnoutAblationPortal", true, false) != null and not bool(aes.get("shimmer_active", true)) and int(aes.get("sand_devils_spawned", -1)) == 0
		elif a_sid in ["erg-kaluts", "hoodoos", "lakes", "delta-sabkha"]:
			var d0 := ae_p.find_child("SandDevil_0", true, false) as Node3D
			var sh0 := ae_p.find_child("AridEastShimmerFx", true, false) as Node3D
			ae_spec_ok = bool(aes.get("shimmer_active", false)) and sh0 != null and int(aes.get("sand_devils_spawned", 0)) >= 2 and d0 != null and d0.visible
		var ae_emissive := _count_emissive_materials(ae_p)
		var ae_stalkers := _count_visible_stalker_nodes(ae_p)
		var night_shutoff_ok := true
		if a_sid in ["erg-kaluts", "lakes"] and sky_ae != null:
			sky_ae.set("hour", 1.5)
			sky_ae.call("_update")
			ae_p.call("_process", 0.032)
			var d_night := ae_p.find_child("SandDevil_0", true, false) as Node3D
			var sh_night := ae_p.find_child("AridEastShimmerFx", true, false) as Node3D
			var sh_quad: MeshInstance3D = sh_night.get("quad") if sh_night != null else null
			var env_night: Environment = sky_ae.get("env")
			night_shutoff_ok = (
				(d_night == null or not d_night.visible)
				and (sh_quad == null or not sh_quad.visible)
				and (env_night == null or env_night.volumetric_fog_emission_energy == 0.0)
			)
			sky_ae.set("hour", 15.0)
			sky_ae.call("_update")
		var env_ae: Environment = sky_ae.get("env") if sky_ae != null else null
		var ae_fog_ok := env_ae == null or env_ae.volumetric_fog_emission_energy == 0.0
		ok("%s/%s builds 3-tier anti-flatness landforms, 5-stage flora, ecological fauna ratio, shimmer/sand-devils & 0 night glow" % [a_bid, a_sid],
			ok_ae and relief_tot >= 20 and all5_ae and fauna_ratio_ok and ae_spec_ok and night_shutoff_ok and ae_emissive == 0 and ae_stalkers == 0 and ae_fog_ok,
			"relief=%d, trees=%d, under=%d, fauna=%d (terr=%.0f%%), shimmer=%s, devils=%d, emissive=%d" % [
				relief_tot, int(aes.get("trees_placed", 0)), int(aes.get("understory_placed", 0)),
				int(aes.get("fauna_total", 0)), terr_ratio * 100.0, str(aes.get("shimmer_active", false)),
				int(aes.get("sand_devils_spawned", 0)), ae_emissive
			])

	# 5p. Unified Hyperjungle, Bays, Ring Sea Isles, Throne & Geyser (all 8 biomes / 37 walkable stations)
	var rs_biomes := {
		"savage-hyperjungle": ["cathedral-canopy", "flooded-varzea", "great-bai", "talon-bluff"],
		"northern-hyperjungle": ["blind-grass-lanes", "howl-bamboo-stream", "screamer-wood-edge"],
		"nwbay": ["caverns", "stacks-jetty", "travertine-falls", "tsingy-tiankeng"],
		"k-guilin": ["fengcong-peaks", "lakeshore-fenglin", "stone-forest", "wadi-paddies"],
		"swbay": ["cataract-springs", "fungoid-shore", "parasol-savanna", "skarn-quarry"],
		"ringisles": ["atoll-pass-motu", "geyser-salt-isle", "high-valley-falls", "windward-spice-bay"],
		"throne": ["ash-plume", "caldera-rim", "elfin-cloud", "geyser-spice-isle", "kipuka-frontier", "lava-delta", "rift-vents"],
		"geyser": ["basin", "corona", "cove", "ice", "puna", "steampits", "stills"],
	}
	var sky_rs: Object = tb.get("sky")
	for rs_bid: String in rs_biomes.keys():
		var rs_sids: Array = rs_biomes[rs_bid]
		for rs_sid_v: Variant in rs_sids:
			var rs_sid := str(rs_sid_v)
			if sky_rs != null:
				sky_rs.set("hour", 11.0)
				sky_rs.call("_update")
			var ok_rs := bool(tb.call("load_station", rs_bid, rs_sid))
			var rs_p: Node3D = tb.get("rs_region_pass")
			var rss: Dictionary = rs_p.get("last_stats") if rs_p != null else {}
			var rs_stg: Dictionary = rss.get("stages", {})
			var is_barren := (rs_bid == "throne" and rs_sid == "caldera-rim") or (rs_bid == "geyser" and rs_sid == "ice")
			var rs_relief := int(rss.get("near_landforms", 0)) + int(rss.get("mid_landforms", 0)) + int(rss.get("far_landforms", 0))
			var rs_flora_ok := (
				(int(rss.get("trees_placed", -1)) == 0 and int(rss.get("understory_placed", -1)) == 0)
				if is_barren
				else (
					int(rs_stg.get("seedling", 0)) > 0
					and int(rs_stg.get("sapling", 0)) > 0
					and int(rs_stg.get("juvenile", 0)) > 0
					and int(rs_stg.get("mature", 0)) > 0
					and int(rs_stg.get("veteran", 0)) > 0
				)
			)
			var rs_sp_ratio := float(rss.get("terrestrial_species_ratio", 0.0))
			var rs_ind_ratio := float(rss.get("terrestrial_fauna_ratio", 0.0))
			var rs_fauna_ok := (
				int(rss.get("fauna_total", -1)) == 0
				if is_barren
				else (
					int(rss.get("terrestrial_species_count", 0)) == 6
					and int(rss.get("alien_species_count", 0)) == 2
					and rs_sp_ratio >= 0.72 and rs_sp_ratio <= 0.78
					and rs_ind_ratio >= 0.72 and rs_ind_ratio <= 0.78
					and int(rss.get("fauna_total", 0)) >= 18
				)
			)
			var rs_geo_ok := true
			if rs_bid == "geyser":
				var g_root := rs_p.find_child("GeothermalShowRoot", true, false)
				if rs_sid == "ice":
					rs_geo_ok = g_root != null and int(rss.get("erebus_chimneys", 0)) >= 6 and rs_p.find_child("GlacierSnoutAblationPortal", true, false) != null and rs_p.find_child("GlacierSnowfieldApron", true, false) != null
				else:
					rs_geo_ok = g_root != null and (int(rss.get("geysers_active", 0)) + int(rss.get("springs_active", 0)) + int(rss.get("steam_plumes", 0))) >= 2
			var rs_stalkers := _count_visible_stalker_nodes(rs_p)
			var env_day: Environment = sky_rs.get("env") if sky_rs != null else null
			var rs_day_fog_ok := env_day == null or (env_day.volumetric_fog_emission_energy == 0.0 and env_day.volumetric_fog_length <= 245.0)
			var rs_night_ok := true
			if rs_sid in ["cathedral-canopy", "fungoid-shore", "steampits", "caldera-rim"] and sky_rs != null:
				sky_rs.set("hour", 1.5)
				sky_rs.call("_update")
				rs_p.call("_process", 0.032)
				var env_n: Environment = sky_rs.get("env")
				rs_night_ok = env_n == null or (not env_n.volumetric_fog_enabled and env_n.volumetric_fog_emission_energy == 0.0)
				sky_rs.set("hour", 11.0)
				sky_rs.call("_update")
			ok("%s/%s builds Mav's-Refuge 3-tier landforms, 5-stage flora, 75%% terrestrial/arthropod fauna, geothermal/water & 0 night glow" % [rs_bid, rs_sid],
				ok_rs and rs_relief >= 12 and rs_flora_ok and rs_fauna_ok and rs_geo_ok and rs_stalkers == 0 and rs_day_fog_ok and rs_night_ok,
				"relief=%d, far_ht=%d, trees=%d, under=%d, fauna=%d (sp_terr=%.0f%%, ind_terr=%.0f%%), geysers=%d, springs=%d, boats=%d" % [
					rs_relief, int(rss.get("far_hypertrees", 0)), int(rss.get("trees_placed", 0)), int(rss.get("understory_placed", 0)),
					int(rss.get("fauna_total", 0)), rs_sp_ratio * 100.0, rs_ind_ratio * 100.0,
					int(rss.get("geysers_active", 0)), int(rss.get("springs_active", 0)), int(rss.get("boats_moored", 0))
				])

	# 6. Smoke-load default station of every remaining biome to guarantee 33/33 load with zero errors
	var loaded_all := 0
	for req_b: String in REQUIRED_BIOMES:
		if bool(tb.call("load_station", req_b, "")):
			var wr: Node3D = tb.get("world_root")
			if wr != null and wr.has_meta("ground"):
				loaded_all += 1
	ok("all %d biomes load their default 3D station cleanly in BiomeTestbed" % REQUIRED_BIOMES.size(),
		loaded_all == REQUIRED_BIOMES.size(),
		"%d / %d loaded with ground" % [loaded_all, REQUIRED_BIOMES.size()])

	tb.queue_free()


static func _is_mat_emissive(m: Material) -> bool:
	if m == null:
		return false
	if m is StandardMaterial3D:
		var sm := m as StandardMaterial3D
		return sm.emission_enabled and sm.emission_energy_multiplier > 0.001 and (sm.emission.r + sm.emission.g + sm.emission.b > 0.003)
	if m is ShaderMaterial:
		var shm := m as ShaderMaterial
		if shm.shader != null and (shm.shader.code.contains("EMISSION =") or shm.shader.code.contains("EMISSION=") or shm.shader.code.contains("EMISSION +=")):
			var ee: Variant = shm.get_shader_parameter("emit_energy")
			if ee != null and float(ee) > 0.001:
				return true
			var eg: Variant = shm.get_shader_parameter("emissive_gain")
			if eg != null and float(eg) > 0.001:
				return true
			var rpath := shm.shader.resource_path
			if rpath.contains("/water") and int(shm.get_shader_parameter("thermal_mode") if shm.get_shader_parameter("thermal_mode") != null else 0) == 0:
				var gw: Variant = shm.get_shader_parameter("glow")
				if gw == null or float(gw) <= 0.001:
					return false
			if ee == null and eg == null and not rpath.ends_with("bark.gdshader") and not rpath.ends_with("foliage.gdshader"):
				return true
	return false


static func _count_emissive_materials(n: Node) -> int:
	if n == null:
		return 0
	var cnt := 0
	if n is GeometryInstance3D and (n as Node3D).visible:
		var gi := n as GeometryInstance3D
		if _is_mat_emissive(gi.material_override):
			cnt += 1
		elif gi.material_override == null and n is MeshInstance3D and (n as MeshInstance3D).mesh != null:
			var msh := (n as MeshInstance3D).mesh
			for si in msh.get_surface_count():
				if _is_mat_emissive(msh.surface_get_material(si)):
					cnt += 1
	for ch: Node in n.get_children():
		cnt += _count_emissive_materials(ch)
	return cnt


static func _count_visible_stalker_nodes(n: Node) -> int:
	if n == null:
		return 0
	var cnt := 0
	if n is Node3D and (n as Node3D).visible:
		var low := String(n.name).to_lower()
		# `Catch_StalkerAmbushWreckAndHarpoonLine` is an overturned caravan wagon & cable aftermath (no creature mesh);
		# forbid actual Stalker creature/mech nodes (`st_harpooner`, `st_blade`, `mech.st_`, `stalker_mech`).
		if low.contains("st_harpoon") or low.contains("st_blade") or low.contains("harpooner") or low.contains("stalker_mech"):
			cnt += 1
	for ch: Node in n.get_children():
		cnt += _count_visible_stalker_nodes(ch)
	return cnt
