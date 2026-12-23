extends RefCounted
## Qiblai — Holy Mandala City of the Decree, Prismarchy Kora, 8 Colored Monastery Spokes,
## Qiblai Oilfield & Rainbow Sanctum Interior (`godot/qiblai/qb_city.gd`).
## Canonical `settlements/qiblai/PLAN.md` (`px 922, 1595`, `-1,900 m` Vale flat).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaInteriorBuilder := preload("res://xanadu/xa_interior_builder.gd")

const BASE_Y := -1900.0
const RIVER_Y := -1904.5

## every lot the builder laid (the town's venues among them: their "venue" id), for the sim's places and the tests
var placed_lots: Array = []
var metrics := {"derricks": 0, "oil_seeps": 0, "prayer_wheels": 0, "interiors": 0, "props": 0}


func _add_pbr_box(parent: Node3D, body: StaticBody3D, nm: String, pos: Vector3, sz: Vector3, mat: Material, rot_z: float = 0.0, rot_x: float = 0.0, collide := true) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = Vector3(rot_x, 0.0, rot_z)
	parent.add_child(mi)
	if collide and body != null:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		cs.transform = Transform3D(Basis.from_euler(Vector3(rot_x, 0.0, rot_z)), pos)
		body.add_child(cs)


func build(host: Node3D) -> void:
	var mats: Dictionary = XaPbrMaterials.get_palette()
	var helper: RefCounted = XaPbrMaterials.get_helper()
	var town_root: Node3D = host.get("town_root")
	var interiors_root: Node3D = host.get("interiors_root")
	var static_body: StaticBody3D = host.get("static_body")

	# 1. Nahr ash-Shalalat River & Cataracts along east bank (x = 560)
	host.call("add_water_plane", "NahrAshShalalat", Vector3(680.0, RIVER_Y, 0.0), Vector2(280.0, 2000.0), Vector3(0.025, 0.085, 0.125), 0.04)

	# 2. Nested Mandala Lots from `qiblai.glb` + `xanadu.glb`
	var lots: Array = []
	var kit_dirs := {
		"qiblai": "res://data/qiblai/kits",
		"xanadu": "res://data/erewhon/kits",
	}
	var add_lot := func(kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		var hy := float(host.call("height_at", x, z)) - 0.1
		lots.append({
			"id": "qb.lot.%d" % lots.size(),
			"kit": kit, "key": key, "v": 0, "x": x, "y": hy, "z": z, "ry": ry, "w": w, "d": d, "h": h,
		})

	# Central Rainbow Temple Mountain (-1894 m central terrace)
	add_lot.call("qiblai", "qb_temple_mountain", 0.0, -32.0, 0.0, 42.0, 42.0, 26.0)
	add_lot.call("qiblai", "qb_hall_decree", -58.0, 0.0, PI * 0.5, 22.0, 18.0, 12.0)

	# Prismarchy Kora Square Ring (r ~ 88 m)
	for side_i in range(4):
		var a := float(side_i) * PI * 0.5
		var cx := sin(a) * 88.0
		var cz := cos(a) * 88.0
		add_lot.call("qiblai", "qb_gate_temple", cx, cz, a + PI, 16.0, 12.0, 12.0)
		add_lot.call("qiblai", "qb_kora_arcade", cx + cos(a) * 32.0, cz - sin(a) * 32.0, a, 20.0, 8.0, 6.0)
		add_lot.call("qiblai", "qb_kora_arcade", cx - cos(a) * 32.0, cz + sin(a) * 32.0, a, 20.0, 8.0, 6.0)
		var cnr_a := a + PI * 0.25
		add_lot.call("qiblai", "qb_kora_corner", sin(cnr_a) * 116.0, cos(cnr_a) * 116.0, a, 12.0, 12.0, 7.0)
		add_lot.call("qiblai", "qb_chorten", sin(cnr_a) * 96.0, cos(cnr_a) * 96.0, a, 8.0, 8.0, 11.0)

	# 8 Monasteries along the 8 spokes (r ~ 168 m)
	for sp in range(8):
		var a := float(sp) * TAU / 8.0
		add_lot.call("qiblai", "qb_monastery", sin(a) * 168.0, cos(a) * 168.0, a + PI, 28.0, 24.0, 12.0)

	# Concentric Rich / Mid / Poor Mandala Lay Quarters mixing Qiblai & Xanadu kits
	var ring_defs := [
		{"r": 218.0, "n": 16, "keys": ["qb_row_rich", "xa_rich_a", "qb_great_wheel", "qb_row_rich"]},
		{"r": 268.0, "n": 20, "keys": ["qb_row_mid", "xa_mid_a", "xa_mid_b", "qb_row_mid"]},
		{"r": 318.0, "n": 24, "keys": ["qb_row_poor", "xa_poor_a", "xa_poor_b", "qb_row_poor"]},
	]
	for rd_v: Variant in ring_defs:
		var rd: Dictionary = rd_v
		var rad := float(rd["r"])
		var cnt := int(rd["n"])
		var keys: Array = rd["keys"] as Array
		for idx in range(cnt):
			var a := float(idx) * TAU / float(cnt) + 0.08
			# Keep cardinal avenues clear
			if absf(sin(a)) < 0.14 or absf(cos(a)) < 0.14:
				continue
			var lx := sin(a) * rad
			var lz := cos(a) * rad
			var k := str(keys[idx % keys.size()])
			var kit := "xanadu" if k.begins_with("xa_") else "qiblai"
			add_lot.call(kit, k, lx, lz, a + PI, 13.0, 11.0, 8.0)

	# Outer Mandala Wall & 4 Cardinal Gate Markets (half-width ~ 365 m)
	var wall_r := 365.0
	for s in range(4):
		var a := float(s) * PI * 0.5
		add_lot.call("qiblai", "qb_wall_gate", sin(a) * wall_r, cos(a) * wall_r, a + PI, 22.0, 14.0, 14.0)
		add_lot.call("qiblai", "qb_gate_market", sin(a) * (wall_r - 24.0), cos(a) * (wall_r - 24.0), a, 24.0, 18.0, 9.0)
		for wi: float in [-260.0, -170.0, -85.0, 85.0, 170.0, 260.0]:
			var wx := (sin(a) * wall_r) + cos(a) * wi
			var wz := (cos(a) * wall_r) - sin(a) * wi
			add_lot.call("qiblai", "qb_wall", wx, wz, a, 38.0, 6.0, 9.0)
		var ca := a + PI * 0.25
		add_lot.call("qiblai", "qb_wall_corner", sin(ca) * wall_r * 1.414, cos(ca) * wall_r * 1.414, a, 16.0, 16.0, 12.0)

	add_lot.call("xanadu", "xa_caravanserai", -310.0, -32.0, PI * 0.5, 28.0, 22.0, 9.0)

	# Systemic venues (settlements/ALL-BUILDS-REBUILD-PLAN.md Queue 3; their sim places: qiblai/qb_sim.gd VENUE_PLACES). The
	# West Gate caravanserai above is the 2.02 atm Catch tank-wagon & camel transshipment yard (the camel train's end); the
	# saffron spoke's monastery (spoke 7 in the Hall's colour order) is the Order of Historians' HM-03 house
	# (core/region/MONASTERY-NETWORK-SCOPE.md). Two new buildings from the full Qiblai and Highlands packs (res://data/kits,
	# drawn in their own batch): the Prismatic Council Magistrate Tribunal on the square beside the +z gate market, its front to
	# the market, and the Two Horns Muster Court (core/region/MERCENARIES-SCOPE.md 3 no. 6, shared with Strongbow) facing the
	# caravanserai across the West Gate avenue; both clear of every lot's real footprint and of the avenues by >= 8 m.
	lots[lots.size() - 1]["venue"] = "transshipment_caravanserai"
	for L_v: Variant in lots:
		var Lm: Dictionary = L_v
		if str(Lm["key"]) == "qb_monastery" and is_equal_approx(float(Lm["ry"]), 7.0 * TAU / 8.0 + PI):
			Lm["venue"] = "order_chapterhouse"
	var venue_lots: Array = []
	var add_venue := func(venue: String, kit: String, key: String, x: float, z: float, ry: float, w: float, d: float, h: float) -> void:
		add_lot.call(kit, key, x, z, ry, w, d, h)
		var L: Dictionary = lots.pop_back()
		L["id"] = "qb.venue.%s" % venue
		L["venue"] = venue
		venue_lots.append(L)
	add_venue.call("magistrate_court", "qiblai", "qb_court_house", 60.0, 290.0, -PI * 0.5, 26.0, 30.0, 17.0)
	add_venue.call("mercenary_bourse", "highlands-rustic", "hl_rus_mercenary_bourse", -290.0, 50.0, PI, 19.0, 16.0, 23.0)

	host.call("place_multidir_kit_lots", kit_dirs, lots, "QiblaiMandala")
	host.call("place_multidir_kit_lots", {"qiblai": "res://data/kits", "highlands-rustic": "res://data/kits"}, venue_lots, "QiblaiVenues")
	placed_lots = lots + venue_lots

	# 3. 4 Cardinal Great Prayer Wheels along the Kora Plaza on textured stone pedestals
	var kora_nodes: Array[Vector2] = [
		Vector2(0.0, 32.0),
		Vector2(52.0, -32.0),
		Vector2(-46.0, -68.0),
		Vector2(44.0, 52.0),
	]
	for pi_idx in range(kora_nodes.size()):
		var pt: Vector2 = kora_nodes[pi_idx]
		var py := float(host.call("height_at", pt.x, pt.y)) + 0.35
		_add_pbr_box(town_root, static_body, "PrayerPlinth_%d" % pi_idx, Vector3(pt.x, py - 0.9, pt.y), Vector3(3.4, 1.8, 3.4), mats["ashlar_plinth"] as Material)
		host.call("place_runtime_glb", town_root, "res://data/xanadu/theodiga_great_prayer_wheel.glb",
			"KoraGreatWheel_%d" % pi_idx, Vector3(pt.x, py, pt.y), float(pi_idx) * PI * 0.5, 1.0, Vector3(2.8, 3.8, 2.8), static_body)
		metrics["prayer_wheels"] += 1

	# 4. Qiblai Oilfield outside the West Gate (timber derricks, oil seep pools, pitch cisterns)
	var oil_root := Node3D.new()
	oil_root.name = "QiblaiOilfield"
	town_root.add_child(oil_root)
	var m_beam := mats["raw_beam"] as Material
	var m_slate := mats["slate_wall"] as Material
	var m_bronze := mats["bronze_trim"] as Material
	var m_sand := mats["sandstone_ashlar"] as Material
	for di in range(6):
		var dx := -460.0 - float(di % 3) * 58.0
		var dz := -90.0 + float(int(di / 3)) * 125.0 + float(di % 2) * 28.0
		var dy := float(host.call("height_at", dx, dz))
		_add_pbr_box(oil_root, static_body, "DerrickPad_%d" % di, Vector3(dx, dy - 0.4, dz), Vector3(8.5, 1.6, 8.5), m_slate)
		for sx: float in [-2.6, 2.6]:
			for sz: float in [-2.6, 2.6]:
				_add_pbr_box(oil_root, static_body, "DerrickLeg_%d" % di, Vector3(dx + sx * 0.65, dy + 6.5, dz + sz * 0.65),
					Vector3(0.36, 13.0, 0.36), m_beam, sx * 0.045, -sz * 0.045)
		_add_pbr_box(oil_root, static_body, "DerrickCrown_%d" % di, Vector3(dx, dy + 13.0, dz), Vector3(3.2, 0.8, 3.2), m_bronze)
		_add_pbr_box(oil_root, static_body, "WalkingBeam_%d" % di, Vector3(dx + 2.0, dy + 4.8, dz), Vector3(6.8, 0.48, 0.52), m_beam, 0.14 if di % 2 == 0 else -0.14)
		metrics["derricks"] += 1
		if di < 4:
			host.call("add_water_plane", "OilSeep_%d" % di, Vector3(dx + 16.0, dy + 0.12, dz + 12.0), Vector2(14.0, 11.0), Vector3(0.012, 0.010, 0.008), 0.03)
			_add_pbr_box(oil_root, static_body, "PitchCistern_%d" % di, Vector3(dx - 11.0, dy + 0.9, dz + 10.0), Vector3(6.2, 2.2, 6.2), m_sand)
			metrics["oil_seeps"] += 1

	# Walking-beam pump & bitumen still between the two derrick rows (ASSETS-NEEDED A)
	var still_y := float(host.call("height_at", -490.0, -12.0))
	var pump: Node3D = KratorHeroStationRig.make("qiblai_oilfield_pump_and_still",
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-490.0, still_y, -12.0)))
	if pump != null:
		oil_root.add_child(pump)

	# Guild and Order stations (GUILDS-FITS-PROPS-SCOPE.md sections 4 and 8), clear of every lot above by >= 3 m. The spokes
	# take the Hall's colour order (spoke 3 violet: the Tempest's daughter house; spoke 4 white: the White Lily's house).
	var wa := TAU * 2.0 / 16.0 + 0.08   # the first great-wheel lot of the rich ring: the wheel works
	var guild_st := [
		["xg_prayer_wheel_lathe_rig", Vector3(sin(wa) * 218.0 + cos(wa) * 11.0, 0.0, cos(wa) * 218.0 - sin(wa) * 11.0), wa],
		["xg_spice_quern_rig", Vector3(17.0, 0.0, 338.0), PI],                                  # beside the north gate market
		["tempest_archery_butts_and_target_wheel", Vector3(sin(TAU * 3.0 / 8.0) * 200.0, 0.0, cos(TAU * 3.0 / 8.0) * 200.0), TAU * 3.0 / 8.0 + PI],
		["lily_opium_cake_press", Vector3(14.0, 0.0, -197.0), PI],                             # behind the White house, off the avenue
	]
	for gs_v: Variant in guild_st:
		var gs: Array = gs_v
		var gp: Vector3 = gs[1]
		gp.y = float(host.call("height_at", gp.x, gp.z)) - 0.02
		var grig: Node3D = KratorHeroStationRig.make(str(gs[0]), Transform3D(Basis(Vector3.UP, float(gs[2])), gp))
		if grig != null:
			town_root.add_child(grig)

	# 5. Gap-Free World-PBR Interiors (Hall of Decree with 8 Prismarchy Pillar Colors + Pilgrim Hospice)
	var ibody := StaticBody3D.new()
	ibody.name = "QiblaiInteriorColliders"
	interiors_root.add_child(ibody)

	# 8 Prismarchy spoke colors: crimson, gold, turquoise, violet, white, viridian, azure, saffron
	var spoke_colors := [
		Vector3(0.68, 0.12, 0.10),
		Vector3(0.86, 0.68, 0.18),
		Vector3(0.14, 0.58, 0.56),
		Vector3(0.46, 0.20, 0.64),
		Vector3(0.92, 0.91, 0.88),
		Vector3(0.16, 0.52, 0.26),
		Vector3(0.16, 0.36, 0.72),
		Vector3(0.88, 0.44, 0.12),
	]
	var spoke_mats: Array = []
	for sc: Vector3 in spoke_colors:
		spoke_mats.append(helper.call("make_tinted_marble", sc, 2.2))

	var decree_x := 0.0
	var decree_z := 58.0
	var decree_y := float(host.call("height_at", decree_x, decree_z)) + 0.45
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "HallOfDecreeSanctum",
		"origin": Vector3(decree_x, decree_y, decree_z),
		"w": 22.0, "d": 16.0, "h": 6.8, "plinth_depth": 5.0,
		"cols_x": 5, "cols_z": 4,
		"back_wall": "north", "step_sides": ["south"], "side_wainscot": true, "roof_tiers": 2,
		"floor_mat": "marble_floor", "plinth_mat": "ashlar_plinth", "pillar_mat": "marble_wall",
		"pillar_mats": spoke_mats,
		"wall_mat": "ganch_plaster", "mural_mat": "temple_mural", "beam_mat": "carved_wood",
		"soffit_mat": "temple_coffer", "roof_mat": "azure_roof", "trim_mat": "gold_trim",
		"dado_mat": "temple_tile_crimson", "carpet_mat": "crimson_carpet",
		"painting": "patterns/xanadu/damsel-mural", "saf_tint": Color(0.62, 0.25, 0.21),
	}, mats)
	metrics["interiors"] += 1

	# the gilder's scaffold (settlements/xanadu/GOLD-PROPS-SCOPE.md 7.1) against the sanctum's east eaves (the roof slab's edge
	# at x = w / 2 + 0.925), its platform (8.0 m up) level with the roof's top (h + 0.79) so the gilders step onto the roof to
	# lay the gilt crown; where the ground stands higher than that its poles are sunk to meet it
	var gild_top := decree_y + 6.8 + 0.79
	var gsx := decree_x + 11.0 + 0.925 + 0.06 + 0.92
	var gsz := decree_z - 4.0
	var g_min := float(host.call("height_at", gsx, gsz))
	for o: Vector2 in [Vector2(-1.0, -1.7), Vector2(1.7, -1.7), Vector2(1.7, 1.4), Vector2(-1.0, 1.4)]:
		g_min = minf(g_min, float(host.call("height_at", gsx + o.x, gsz + o.y)))
	var gild: Node3D = KratorHeroStationRig.make("xau_gilders_roof_scaffold",
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(gsx, minf(gild_top - 8.0, g_min - 0.02), gsz)))
	if gild != null:
		gild.set_meta("roof_top_y", gild_top)
		town_root.add_child(gild)

	var hospice_x := 128.0
	var hospice_z := 0.0
	var hospice_y := float(host.call("height_at", hospice_x, hospice_z)) + 0.42
	XaInteriorBuilder.build_hall(interiors_root, ibody, {
		"name": "KoraPilgrimHospice",
		"origin": Vector3(hospice_x, hospice_y, hospice_z),
		"w": 14.0, "d": 10.0, "h": 4.8, "plinth_depth": 4.5,
		"cols_x": 4, "cols_z": 3,
		"back_wall": "east", "step_sides": ["west"], "side_wainscot": true, "roof_tiers": 1,
		"floor_mat": "timber_floor", "plinth_mat": "sandstone_ashlar", "pillar_mat": "raw_beam",
		"wall_mat": "white_stucco", "mural_mat": "dream_mural", "beam_mat": "timber_beam",
		"soffit_mat": "star_ceiling", "roof_mat": "celadon_roof", "trim_mat": "gold_trim",
		"dado_mat": "yeseria_trim",
	}, mats)
	metrics["interiors"] += 1

	var pkeys := [
		"xanadu_court_peacock_throne", "xanadu_court_council_table", "xanadu_court_great_wheel",
		"dasri_qishr_brazier_hearth", "generic_trade_bunk", "generic_trade_barrel", "generic_trade_bin",
	]
	var prop_recs := [
		{"key": "xanadu_court_peacock_throne", "x": decree_x, "y": decree_y + 0.03, "z": decree_z - 4.4, "ry": 0.0},
		{"key": "xanadu_court_council_table", "x": decree_x, "y": decree_y + 0.03, "z": decree_z + 1.4, "ry": 0.0},
		{"key": "xanadu_court_great_wheel", "x": decree_x - 6.8, "y": decree_y + 0.03, "z": decree_z - 2.0, "ry": 0.4},
		{"key": "xanadu_court_great_wheel", "x": decree_x + 6.8, "y": decree_y + 0.03, "z": decree_z - 2.0, "ry": -0.4},
		{"key": "dasri_qishr_brazier_hearth", "x": decree_x - 4.8, "y": decree_y + 0.03, "z": decree_z + 4.2, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": decree_x + 4.8, "y": decree_y + 0.03, "z": decree_z + 4.2, "ry": 0.0},
		{"key": "generic_trade_bunk", "x": hospice_x + 4.0, "y": hospice_y + 0.03, "z": hospice_z - 2.6, "ry": -1.57},
		{"key": "generic_trade_bunk", "x": hospice_x + 4.0, "y": hospice_y + 0.03, "z": hospice_z + 2.4, "ry": -1.57},
		{"key": "generic_trade_barrel", "x": hospice_x - 2.8, "y": hospice_y + 0.03, "z": hospice_z + 2.5, "ry": 0.0},
		{"key": "dasri_qishr_brazier_hearth", "x": hospice_x, "y": hospice_y + 0.03, "z": hospice_z, "ry": 0.0},
	]
	metrics["props"] = int(host.call("place_catalog_props", interiors_root, prop_recs, pkeys, ibody))

	# Wire existing Kora trailside sanctuary monuments, Royal Palanquin & Hospice trade stores
	host.call("place_runtime_glb_node", town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Oidong_ZenGraniteTriadAndManiWall", "KoraManiWall", Vector3(-18.0, float(host.call("height_at", -18.0, 34.0)), 34.0), 0.0, 1.0, Vector3(3.2, 2.6, 1.6), static_body)
	host.call("place_runtime_glb_node", town_root, "res://data/xanadu/xanadu_oidong_trailside_kit.glb",
		"Longsong_QuietVaultStele", "KoraQuietStele", Vector3(18.0, float(host.call("height_at", 18.0, 34.0)), 34.0), -0.3, 1.0, Vector3(1.8, 2.8, 1.8), static_body)
	host.call("place_runtime_glb", town_root, "res://data/vehicles/xanadu_palanquin.glb",
		"DecreePalanquin", Vector3(16.0, float(host.call("height_at", 16.0, 62.0)), 62.0), 0.35, 1.0, Vector3(2.4, 2.2, 3.4), static_body)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/kalamkari_cloth_bolt.glb",
		"HospiceClothBolt", Vector3(hospice_x - 3.6, hospice_y + 0.03, hospice_z - 2.4), 0.2, 1.0, Vector3(0.9, 0.7, 0.9), ibody)
	host.call("place_runtime_glb", interiors_root, "res://data/props/trade/stone_honey_jar_crate.glb",
		"HospiceHoneyCrate", Vector3(hospice_x - 3.6, hospice_y + 0.03, hospice_z + 0.4), -0.1, 1.0, Vector3(0.9, 0.8, 0.9), ibody)

	# Wire rigged bactrian-camel caravan train arriving at Qiblai West Gate & Caravanserai
	var qb_pts := PackedVector3Array([
		Vector3(-410.0, BASE_Y, -32.0),
		Vector3(-340.0, BASE_Y, -28.0),
		Vector3(-270.0, BASE_Y, -24.0),
		Vector3(-210.0, BASE_Y, -10.0),
	])
	host.call("add_caravan_train", "bactrian-camel", 4, 5.5, qb_pts, 1.35)

	# 6. Four Corner Meditation Garden Flora
	var tree_pts := []
	for ci in range(4):
		var ang := float(ci) * PI * 0.5 + PI * 0.25
		var gx := sin(ang) * 320.0
		var gz := cos(ang) * 320.0
		for j in range(12):
			var ta := float(j) * TAU / 12.0
			var tr := 10.0 + float(j % 3) * 9.0
			var px := gx + cos(ta) * tr
			var pz := gz + sin(ta) * tr
			tree_pts.append({"pos": Vector3(px, float(host.call("height_at", px, pz)) - 0.1, pz), "scale": 1.0 + float(j % 2) * 0.35, "ry": ta})
	host.call("build_simple_trees", tree_pts)
