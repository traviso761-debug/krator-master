extends RefCounted
## Gihon — Domain of the Sultan's Heir, Lower Xanadu Lake Garrison City, Inner "Forbidden City",
## Palace Audience Pavilion of the Sultan's Heir, Sultan's Mint & Fifth Hall, Golden Tears Head House,
## and Opal River Waterfront (`godot/gihon/gh_city.gd`).
## Canonical `settlements/gihon/PLAN.md` (`px 955, 1607`, Lower Lake `-1,685 m`, pop 8,500; 2026-12-29: Heir's domain).

const WatercraftScript := preload("res://krator/watercraft_spline.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShore := preload("res://xanadu/xa_shore.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

const LAKE_Y := -1685.0
const CITY_Y := -1658.0

var vessels: Array = []
## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var metrics := {"outer_lots": 0, "forbidden_lots": 0, "mint_props": 0, "watercraft_count": 0, "interiors": 0, "props": 0}


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var water_root: Node3D = host.get("water_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Lower Xanadu Lake (north shore z < -270) + Opal River Channel (east edge x > 340)
	host.call("add_water_plane", "LowerXanaduLake", Vector3(0.0, LAKE_Y, -620.0), Vector2(2200.0, 740.0), Vector3(0.020, 0.088, 0.105), 0.04)
	host.call("add_water_plane", "OpalRiverChannel", Vector3(440.0, LAKE_Y, 260.0), Vector2(220.0, 1280.0), Vector3(0.025, 0.105, 0.115), 0.05)

	# 2. Outer Irregular Square + Inner Forbidden City from `xanadu.glb` & `xanadu-citadel.glb`
	var lots: Array = []
	var kit_dirs := {
		"xanadu": "res://data/erewhon/kits",
		"xanadu-citadel": "res://data/xanadu-marches/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float, inner := false, y_ov: float = INF) -> void:
		var hy := y_ov if y_ov < 999999.0 else (float(host.call("height_at", x, z)) - 0.1)
		lots.append({
			"id": "gh.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})
		if inner:
			metrics["forbidden_lots"] += 1
		else:
			metrics["outer_lots"] += 1

	# Lake Gate Waterfront Quays at -1,682.8 m
	add_lot.call("xanadu", "xa_harbour_quay", 0.0, -264.0, PI, 24.0, 14.0, 6.0, false, LAKE_Y + 2.2)
	add_lot.call("xanadu", "xa_quay", -68.0, -264.0, PI, 34.0, 16.0, 8.0, false, LAKE_Y)   # its origin is its waterline (xanadu/xa_shore.gd)
	add_lot.call("xanadu", "xa_ghat", 68.0, -264.0, PI, 18.0, 12.0, 6.0, false, LAKE_Y + 2.2)

	# Outer Walled Square Perimeter around (0, 40) with half-side 235 m
	var cz := 40.0
	var out_r := 235.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		add_lot.call("xanadu-citadel", "xa_slate_gate", sin(a) * out_r, cz + cos(a) * out_r, a + PI, 20.0, 12.0, 14.0)
		for wi: float in [-168.0, -92.0, 92.0, 168.0]:
			var wx := (sin(a) * out_r) + cos(a) * wi
			var wz := cz + (cos(a) * out_r) - sin(a) * wi
			add_lot.call("xanadu-citadel", "xa_slate_wall", wx, wz, a, 34.0, 5.0, 9.0)
		var ca := a + PI * 0.25
		add_lot.call("xanadu-citadel", "xa_slate_bastion", sin(ca) * out_r * 1.38, cz + cos(ca) * out_r * 1.38, a, 14.0, 14.0, 12.0)

	# White & Violet Daughter Houses + Main Bazaar + Goldsmiths' Quarters between outer & inner wall (r = 140..205)
	add_lot.call("xanadu", "xa_monastery", -158.0, -86.0, 0.0, 26.0, 22.0, 12.0)
	add_lot.call("xanadu", "xa_temple", 158.0, -86.0, 0.0, 24.0, 20.0, 14.0)
	add_lot.call("xanadu", "xa_shops", -158.0, 165.0, 0.0, 24.0, 20.0, 9.0)
	add_lot.call("xanadu", "xa_caravanserai", 158.0, 165.0, 0.0, 26.0, 22.0, 9.0)
	var town_keys := ["xa_rich_a", "xa_rich_b", "xa_mid_a", "xa_mid_b", "xa_shop_turk_b", "xa_poor_a", "xa_house_turk_a"]
	for i in range(28):
		var a := float(i) * TAU / 28.0 + 0.11
		if absf(sin(a)) < 0.16 or absf(cos(a)) < 0.16:
			continue
		var r := 152.0 if (i % 2 == 0) else 192.0
		add_lot.call("xanadu", town_keys[i % town_keys.size()], sin(a) * r, cz + cos(a) * r, a + PI, 12.0, 11.0, 8.0)

	# Inner "Forbidden City" Fortress Wall (half-side 96 m around (0, 40)) + Garrison & Treasury Citadel Buildings
	var in_r := 96.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		add_lot.call("xanadu-citadel", "xa_fort_gate", sin(a) * in_r, cz + cos(a) * in_r, a + PI, 14.0, 10.0, 11.0, true)
		for wi: float in [-54.0, 54.0]:
			var wx := (sin(a) * in_r) + cos(a) * wi
			var wz := cz + (cos(a) * in_r) - sin(a) * wi
			add_lot.call("xanadu-citadel", "xa_slate_wall", wx, wz, a, 28.0, 4.5, 9.0, true)
		var ca := a + PI * 0.25
		add_lot.call("xanadu-citadel", "xa_slate_tower", sin(ca) * in_r * 1.38, cz + cos(ca) * in_r * 1.38, a, 12.0, 12.0, 14.0, true)

	# The citadel pack's courtyard buildings (xa_cit_treasurer, xa_cit_barracks, xa_cit_mines, xa_cit_temple in
	# xanadu-citadel.glb) are hollow: their walls come from KratorInteriors' room plan (78n-xa-citadel.js xcItem), which the
	# pack's export did not have, so only the parapet rings (and the temple's dome) were baked and stood floating over an
	# empty lot. Whole Xanadu buildings stand in their lots until that pack is re-exported with the interiors bundle
	# (tools/kit_surface_probe.gd shows the gap).
	add_lot.call("xanadu", "xa_governor", 0.0, -14.0, 0.0, 30.0, 26.0, 14.0, true)
	add_lot.call("xanadu", "xa_serai", -54.0, 10.0, PI * 0.5, 46.0, 46.0, 12.0, true)
	add_lot.call("xanadu", "xa_temple", 54.0, 10.0, -PI * 0.5, 34.0, 32.0, 19.0, true)
	add_lot.call("xanadu", "xa_rich_b", 54.0, 74.0, -PI * 0.5, 32.0, 26.0, 21.0, true)

	# Systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3: Gihon bonded warehouse & Mint Tribunal; their sim places:
	# gihon/gh_sim.gd VENUE_PLACES). The Bonded Bullion Vaults stand on the Lake Gate waterfront outside the north wall, their
	# front to the barge quays (Xanadu's own harbour warehouse; this pack has no bonded-warehouse piece); the Mint Magistrate
	# Tribunal in the Forbidden City's south court, its front to the Mint's approach from the south gate (the full Qiblai pack's
	# courtyard court house, res://data/kits, drawn in its own batch). Both clear of every lot's real footprint by >= 10 m.
	var venue_lots: Array = []
	var add_venue := func(venue: String, kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float, inner: bool) -> void:
		add_lot.call(kit, key, x, z, ry, w, d, h, inner)
		var L: Dictionary = lots.pop_back()
		L["id"] = "gh.venue.%s" % venue
		L["venue"] = venue
		venue_lots.append(L)
	add_venue.call("bonded_warehouse", "xanadu", "xa_harbour_warehouse", -110.0, -219.0, PI, 33.0, 24.0, 15.0, false)
	add_venue.call("magistrate_court", "qiblai", "qb_court_house", -40.0, 108.0, PI * 0.5, 26.0, 30.0, 17.0, true)

	XaShore.seat_quays(lots, Callable(host, "height_at"))
	metrics["quay_landings"] = XaShore.build_landings(town_root, lots, Callable(host, "height_at"))
	host.call("place_multidir_kit_lots", kit_dirs, lots + [venue_lots[0]], "GihonCity")
	host.call("place_multidir_kit_lots", {"qiblai": "res://data/kits"}, [venue_lots[1]], "GihonVenues")
	placed_lots = lots + venue_lots

	# 3. Gap-Free World-PBR Interiors inside the Forbidden City
	var ibody := StaticBody3D.new()
	ibody.name = "GihonInteriorColliders"
	interiors_root.add_child(ibody)

	# Sultan's Mint & Fifth Assay Treasury Hall (center of Forbidden City at (0, 28))
	var mint_x := 0.0
	var mint_z := 28.0
	var mint_y := float(host.call("height_at", mint_x, mint_z)) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "SultansMintAndFifthHall",
		"origin": Vector3(mint_x, mint_y, mint_z),
		"w": 22.0, "d": 16.0, "h": 6.4, "plinth_depth": 4.8,
		"cols_x": 5, "cols_z": 4,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "marble_black", "pillar_mat": "marble_wall",
		"wall_mat": "ashlar_plinth", "mural_mat": "temple_mural", "beam_mat": "carved_wood",
		"soffit_mat": "temple_coffer", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "temple_tile_turquoise", "carpet_mat": "crimson_carpet",
	}, mats)
	metrics["interiors"] += 1

	# Genuine Sultan's Fifth Bullion Scale + TWO Qud Coin Presses inside the Mint Hall!
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_fifth_bullion_scale.glb",
		"GihonFifthBullionScale", Vector3(mint_x - 4.4, mint_y + 0.03, mint_z - 2.2), 0.25, 1.0, Vector3(2.2, 2.2, 1.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_qud_coin_press.glb",
		"GihonQudCoinPress_A", Vector3(mint_x + 4.2, mint_y + 0.03, mint_z - 2.4), -0.3, 1.0, Vector3(2.0, 2.2, 2.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/xanadu/gihon_qud_coin_press.glb",
		"GihonQudCoinPress_B", Vector3(mint_x + 4.2, mint_y + 0.03, mint_z + 1.8), -0.3, 1.0, Vector3(2.0, 2.2, 2.0), ibody)
	metrics["mint_props"] = 3
	# Qud counting trays & ingot barrow, and the mint guard's matchlock rack on the west wall (ASSETS-NEEDED B)
	host.call("place_runtime_glb_node", interiors_root, "res://data/props/world/xanadu_frontier_props_kit.glb",
		"Gihon_MintQudCountingTrays", "MintQudCountingTrays", Vector3(mint_x + 4.6, mint_y + 0.03, mint_z + 4.6), 0.0, 1.0, Vector3(1.6, 0.9, 1.2), ibody)
	host.call("place_runtime_glb_node", interiors_root, "res://data/props/world/xanadu_frontier_props_kit.glb",
		"Marches_MatchlockArmoryRack", "MintGuardMatchlockRack", Vector3(mint_x - 9.0, mint_y + 0.03, mint_z - 5.0), PI * 0.5, 1.0, Vector3(2.2, 1.5, 0.7), ibody)
	metrics["mint_props"] += 2

	# Golden Tears Head House Counting Room inside SW corner of Forbidden City (-48, 72)
	var tears_x := -48.0
	var tears_z := 72.0
	var tears_y := float(host.call("height_at", tears_x, tears_z)) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "GoldenTearsCountingHouse",
		"origin": Vector3(tears_x, tears_y, tears_z),
		"w": 14.0, "d": 12.0, "h": 5.2, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "west", "step_sides": ["east"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "timber_floor", "plinth_mat": "sandstone_ashlar", "pillar_mat": "carved_wood",
		"wall_mat": "white_stucco", "mural_mat": "yeseria_trim", "beam_mat": "timber_beam",
		"soffit_mat": "ganch_plaster", "roof_mat": "celadon_roof", "trim_mat": "gold_trim",
		"dado_mat": "sandstone_ashlar",
	}, mats)
	metrics["interiors"] += 1

	# Palace Audience Pavilion of the Sultan's Heir inside the Forbidden City south-central court (0, 82), facing north across the court
	var heir_x := 0.0
	var heir_z := 82.0
	var heir_y := float(host.call("height_at", heir_x, heir_z)) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "HeirsAudiencePavilion",
		"origin": Vector3(heir_x, heir_y, heir_z),
		"w": 16.0, "d": 14.0, "h": 6.2, "plinth_depth": 4.8,
		"cols_x": 4, "cols_z": 4,
		"back_wall": "south", "step_sides": ["north"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"wall_mat": "ganch_plaster", "mural_mat": "temple_mural", "beam_mat": "carved_wood",
		"soffit_mat": "temple_coffer", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "yeseria_trim", "carpet_mat": "crimson_carpet",
		"pillar_wrap": "patterns/xanadu/column-diaper",
	}, mats)
	metrics["interiors"] += 1

	var pkeys := [
		"xanadu_court_peacock_throne", "xanadu_court_state_bed", "xanadu_court_council_table",
		"xanadu_common_bench", "generic_trade_display", "generic_trade_barrel", "dasri_qishr_brazier_hearth",
	]
	var prop_recs := [
		{"key": "xanadu_court_council_table", "x": mint_x, "y": mint_y + 0.03, "z": mint_z + 1.6, "ry": 0.0, "room": "gh.hall.mint"},
		{"key": "xanadu_common_bench", "x": mint_x, "y": mint_y + 0.03, "z": mint_z + 2.7, "ry": PI, "room": "gh.hall.mint"},
		{"key": "generic_trade_display", "x": mint_x - 7.4, "y": mint_y + 0.03, "z": mint_z + 1.6, "ry": 1.57, "room": "gh.hall.mint"},
		{"key": "generic_trade_barrel", "x": mint_x + 7.4, "y": mint_y + 0.03, "z": mint_z - 3.6, "ry": 0.0, "room": "gh.hall.mint"},
		{"key": "dasri_qishr_brazier_hearth", "x": mint_x - 4.6, "y": mint_y + 0.03, "z": mint_z + 4.4, "ry": 0.0, "room": "gh.hall.mint"},
		{"key": "xanadu_court_council_table", "x": tears_x - 1.5, "y": tears_y + 0.03, "z": tears_z, "ry": 0.0, "room": "gh.hall.tears"},
		{"key": "xanadu_common_bench", "x": tears_x - 1.5, "y": tears_y + 0.03, "z": tears_z + 1.15, "ry": PI, "room": "gh.hall.tears"},
		{"key": "xanadu_common_bench", "x": tears_x - 1.5, "y": tears_y + 0.03, "z": tears_z - 1.15, "ry": 0.0, "room": "gh.hall.tears"},
		{"key": "generic_trade_display", "x": tears_x - 1.5, "y": tears_y + 0.03, "z": tears_z - 3.6, "ry": 0.0, "room": "gh.hall.tears"},
		{"key": "dasri_qishr_brazier_hearth", "x": tears_x + 2.4, "y": tears_y + 0.03, "z": tears_z + 2.8, "ry": 0.0, "room": "gh.hall.tears"},
		# Sultan's Heir's Audience Pavilion (throne against south wall facing north across Forbidden City court)
		{"key": "xanadu_court_peacock_throne", "x": heir_x, "y": heir_y + 0.03, "z": heir_z + 4.4, "ry": PI, "room": "gh.hall.heir"},
		{"key": "xanadu_court_council_table", "x": heir_x, "y": heir_y + 0.03, "z": heir_z - 0.6, "ry": 0.0, "room": "gh.hall.heir"},
		{"key": "xanadu_common_bench", "x": heir_x, "y": heir_y + 0.03, "z": heir_z - 1.75, "ry": 0.0, "room": "gh.hall.heir"},
		{"key": "xanadu_common_bench", "x": heir_x, "y": heir_y + 0.03, "z": heir_z + 0.55, "ry": PI, "room": "gh.hall.heir"},
		{"key": "xanadu_court_state_bed", "x": heir_x + 5.2, "y": heir_y + 0.03, "z": heir_z + 2.6, "ry": -PI * 0.5, "room": "gh.hall.heir"},
		{"key": "dasri_qishr_brazier_hearth", "x": heir_x - 4.4, "y": heir_y + 0.03, "z": heir_z + 3.2, "ry": 0.0, "room": "gh.hall.heir"},
		{"key": "dasri_qishr_brazier_hearth", "x": heir_x - 4.4, "y": heir_y + 0.03, "z": heir_z - 2.8, "ry": 0.0, "room": "gh.hall.heir"},
	]
	metrics["props"] = int(host.call("place_catalog_props", interiors_root, prop_recs, pkeys, ibody))

	# Wire Mint bullion ingots, talent coffers, gold pouches, Golden Tears strongboxes, Royal Palanquin & pack-glyptodont train
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/bronze_ingot_stack.glb",
		"MintBullionStack", Vector3(mint_x + 7.2, mint_y + 0.03, mint_z + 2.8), 0.3, 1.0, Vector3(1.1, 0.8, 1.0), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/talent_coffer.glb",
		"MintTalentCoffer", Vector3(mint_x - 7.0, mint_y + 0.03, mint_z - 2.6), -0.2, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/placer_gold_pouch.glb",
		"MintGoldPouch", Vector3(mint_x - 2.6, mint_y + 0.03, mint_z - 2.4), 0.0, 1.0, Vector3(0.6, 0.5, 0.6), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/container_treasury_coffer.glb",
		"TearsTreasuryCoffer", Vector3(tears_x + 2.6, tears_y + 0.03, tears_z - 2.6), 0.2, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/talent_coffer.glb",
		"HeirAppanageCoffer", Vector3(heir_x - 5.4, heir_y + 0.03, heir_z + 4.4), 0.35, 1.0, Vector3(1.0, 0.8, 0.8), ibody)
	host.call("place_runtime_glb", town_root, "res://data/vehicles/xanadu_palanquin.glb",
		"ForbiddenGatePalanquin", Vector3(18.0, float(host.call("height_at", 18.0, -56.0)), -56.0), 0.15, 1.0, Vector3(2.4, 2.2, 3.4), static_body)

	# Treadwheel wharf crane on the Lake Gate quay, its jib out over the barges (ASSETS-NEEDED A)
	var crane: Node3D = KratorHeroStationRig.make("gihon_opal_barge_wharf_crane",
		Transform3D(Basis(Vector3.UP, PI), Vector3(7.0, LAKE_Y + 2.2, -268.5)))
	if crane != null:
		town_root.add_child(crane)

	# 4. Lower Xanadu Lake Harbour & Opal River Watercraft (`KratorWatercraftSpline`)
	vessels.clear()
	var boats := [
		{"key": "lake_cargo_barge", "speed": 2.4, "pts": [Vector3(-120, LAKE_Y, -320), Vector3(0, LAKE_Y, -305), Vector3(140, LAKE_Y, -325), Vector3(10, LAKE_Y, -410)]},
		{"key": "lake_sail_junk", "speed": 3.1, "pts": [Vector3(-240, LAKE_Y, -380), Vector3(-60, LAKE_Y, -460), Vector3(180, LAKE_Y, -430), Vector3(40, LAKE_Y, -350)]},
		{"key": "lake_reed_skiff", "speed": 2.8, "pts": [Vector3(260, LAKE_Y, -310), Vector3(410, LAKE_Y, -160), Vector3(420, LAKE_Y, 80), Vector3(290, LAKE_Y, -240)]},
		{"key": "lake_cargo_barge", "speed": 2.1, "pts": [Vector3(415, LAKE_Y, 220), Vector3(425, LAKE_Y, 40), Vector3(420, LAKE_Y, -180), Vector3(390, LAKE_Y, 120)]},
	]
	for b_v: Variant in boats:
		var bd: Dictionary = b_v
		var wc := WatercraftScript.new()
		wc.auto_step = false
		water_root.add_child(wc)
		wc.setup({
			"vessel": str(bd["key"]),
			"water_y": LAKE_Y,
			"cruise_mps": float(bd["speed"]),
			"closed": true,
			"waypoints": bd["pts"],
		})
		vessels.append(wc)
	metrics["watercraft_count"] = vessels.size()

	# 5. Tropical Lower-Lake Palms & Avenue Trees
	var tree_pts := []
	for ti in range(44):
		var a := float(ti) * 2.39996
		var r := 255.0 + float(ti % 6) * 26.0
		var tx := cos(a) * r
		var tz := cz + sin(a) * r
		var ty := float(host.call("height_at", tx, tz))
		var in_venue := false
		for V_v: Variant in venue_lots:
			var V: Dictionary = V_v
			in_venue = in_venue or (absf(tx - float(V["x"])) < float(V["w"]) * 0.5 + 4.0 and absf(tz - float(V["z"])) < float(V["d"]) * 0.5 + 4.0)
		if ty > LAKE_Y + 2.5 and tx < 310.0 and not in_venue:
			tree_pts.append({"pos": Vector3(tx, ty - 0.1, tz), "scale": 1.0 + float(ti % 3) * 0.25, "ry": a})
	host.call("build_simple_trees", tree_pts)
