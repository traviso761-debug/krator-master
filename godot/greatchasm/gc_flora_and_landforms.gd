extends RefCounted
## Great Chasm 18-Species 5-Stage Alien Fungoid & Abyssal Xerophyte Flora (`0` Bioluminescence),
## Dual-Culture Sill Trade Post ("The Deppo" — Yuni West Caravanserai + 6-Shaft Qanat Chain +
## **SOLE Open Water Body in the Entire Great Chasm: the Sill Stone Cistern** vs Coyote East
## Half Separated by 7 `cy_boundary_stone#0`), NNW-SSE Basalt Feeder-Dike Fins, 8 Split Amethyst
## Geode Clusters on `eastrim`, Emerald/Turquoise Pegmatite Veins on `headwall`, 5 Trade Goods &
## `KScript` Steles (`godot/greatchasm/gc_flora_and_landforms.gd`).

const StationCamps := preload("res://krator/station_camps.gd")
## the stations' camps by their census (krator/station_camps.gd): the Sill's two halves, divided at x = 0 by the boundary stones
const CAMPS := {
	"sill": [{"id": "the-sill-yuni", "people": 150, "at": Vector2(-50.0, 22.0), "side": -1, "reach": 240.0,
		"homes": [["yuni", "poor_mud_house#0", 6], ["yuni", "mid_djenne_house#0", 8], ["yuni", "poor_musgum#1", 5], ["yuni", "poor_mud_house#1", 6]]},
		{"id": "the-sill-coyote", "people": 100, "at": Vector2(42.0, 22.0), "side": 1,
		"homes": [["coyote", "cy_house_poor#0", 6], ["coyote", "cy_house_mid#0", 8], ["coyote", "cy_room#1", 4], ["coyote", "cy_house_poor#1", 6]]}],
}
const KRand := preload("res://tests/rand/krand.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const SPECIES_LIST: Array[String] = [
	# 6 Tall / Columnar Alien Fungoid & Xerophyte Forms
	"pleatcolumn", "basaltbottle", "sillspindle", "thermalspear", "sacbrush", "headwallthorn",
	# 12 Furnace-Floor, Salt-Hollow, Dike-Shade & High-HT Rim Cushions/Mats
	"ember", "furnacescale", "obsidianmoss", "salttuft", "needlefur", "greycush",
	"pebblemat", "rosette", "bunchgrass", "walllichen", "frostpuff", "dikesilk",
]

const STAGE_SCALES: Array[float] = [0.24, 0.46, 0.72, 1.00, 1.28]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_w: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-5 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func build_flora_prototypes(flora_mat: Material) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in SPECIES_LIST:
		var stages: Array[ArrayMesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var salt := sp.hash() + stg * 37

	if sp == "pleatcolumn":
		# 12-pleat ribbed water-bladder fungoid column growing in NNW-SSE feeder-dike shade!
		var hp := 3.6 * sc
		var c0 := OrganicLoft.srgb(0.24, 0.30, 0.22)
		var c1 := OrganicLoft.srgb(0.42, 0.50, 0.36)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.2, 0.0), Vector3(0.0, hp * 0.48, 0.0), Vector3(0.0, hp, 0.0)
		], [0.26 * sc, 0.34 * sc, 0.16 * sc], [c0, c1, c0], 12, 2)
		for pi: int in range(12):
			var pa := float(pi) / 12.0 * TAU
			var pd := Vector3(cos(pa), 0.0, sin(pa))
			OrganicLoft.append_tube_to_st(st, [
				pd * (0.24 * sc) + Vector3(0.0, -0.1, 0.0),
				pd * (0.37 * sc) + Vector3(0.0, hp * 0.48, 0.0),
				pd * (0.15 * sc) + Vector3(0.0, hp * 0.96, 0.0),
			], [0.04 * sc, 0.055 * sc, 0.022 * sc], [c0 * 0.8, c1 * 1.1, c0], 6, 2)

	elif sp in ["basaltbottle", "sillspindle"]:
		var is_bot := (sp == "basaltbottle")
		var hb := (4.2 if is_bot else 3.2) * sc
		var cb0 := OrganicLoft.srgb(0.28, 0.24, 0.22) if is_bot else OrganicLoft.srgb(0.46, 0.42, 0.34)
		var cb1 := OrganicLoft.srgb(0.44, 0.38, 0.32) if is_bot else OrganicLoft.srgb(0.62, 0.56, 0.44)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.25, 0.0),
			Vector3(0.03 * sc, hb * 0.38, 0.0),
			Vector3(0.06 * sc, hb * 0.78, 0.0),
			Vector3(0.08 * sc, hb, 0.0),
		], [0.32 * sc, (0.58 if is_bot else 0.26) * sc, 0.22 * sc, 0.10 * sc], [cb0, cb1, cb1, cb0], 12, 2)
		var cf := OrganicLoft.srgb(0.32, 0.44, 0.20) if is_bot else OrganicLoft.srgb(0.68, 0.54, 0.22)
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.08 * sc, hb + 0.14 * sc, 0.0), 0.68 * sc, 0.34 * sc, cf * 0.75, cf, salt, 7)

	elif sp == "thermalspear":
		# Compass-blade desert xerophyte holding vertical silver-olive blades edge-on to midday sun!
		var ns := 5 + stg * 2
		var cs0 := OrganicLoft.srgb(0.32, 0.36, 0.26)
		var cs1 := OrganicLoft.srgb(0.64, 0.68, 0.54)
		for si: int in range(ns):
			var off_x := (float(si) - float(ns - 1) * 0.5) * 0.11 * sc
			OrganicLoft.append_blade_or_petal_to_st(
				st, Vector3(off_x, -0.04, 0.0), Vector3(0.08 * sin(float(si)), 0.0, 1.0).normalized(),
				0.26 * sc, 0.16 * sc, (1.35 + 0.22 * float(si % 3)) * sc, 0.04 * sc, cs0, cs1
			)

	elif sp in ["ember", "furnacescale", "obsidianmoss"]:
		# `ember` flushes vivid non-emissive thermal scarlet on the > 35 C `deep` furnace floor (`0` glow at night!)
		var is_emb := (sp == "ember")
		var is_obs := (sp == "obsidianmoss")
		var ce0 := OrganicLoft.srgb(0.54, 0.10, 0.07) if is_emb else (
			OrganicLoft.srgb(0.14, 0.22, 0.18) if is_obs else OrganicLoft.srgb(0.34, 0.24, 0.18))
		var ce1 := OrganicLoft.srgb(0.88, 0.20, 0.10) if is_emb else (
			OrganicLoft.srgb(0.26, 0.38, 0.28) if is_obs else OrganicLoft.srgb(0.56, 0.38, 0.24))
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.06 * sc, 0.0), 0.64 * sc, 0.14 * sc, ce0, ce1, salt, 8)

	elif sp in ["sacbrush", "headwallthorn"]:
		var is_th := (sp == "headwallthorn")
		var hs := (1.55 if is_th else 1.25) * sc
		var c_br := OrganicLoft.srgb(0.30, 0.24, 0.18)
		var c_tp := OrganicLoft.srgb(0.42, 0.46, 0.24) if is_th else OrganicLoft.srgb(0.58, 0.44, 0.26)
		for bi: int in range(4 + stg):
			var ba := float(bi) * 1.45 + 0.2
			var btip := Vector3(cos(ba) * 0.68 * sc, hs * (0.72 + 0.22 * float(bi % 2)), sin(ba) * 0.68 * sc)
			OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.12, 0.0), btip * 0.5 + Vector3(0.0, hs * 0.25, 0.0), btip], [0.08 * sc, 0.05 * sc, 0.025 * sc], [c_br, c_br, c_tp], 7, 2)
			OrganicLoft.append_foliage_cluster_to_st(st, btip, 0.32 * sc, 0.20 * sc, c_tp * 0.78, c_tp, salt + bi * 17, 6)

	elif sp in ["frostpuff", "greycush", "pebblemat", "walllichen", "dikesilk"]:
		var is_fp := (sp == "frostpuff")
		var c_a := OrganicLoft.srgb(0.54, 0.56, 0.58) if is_fp else OrganicLoft.srgb(0.36, 0.38, 0.32)
		var c_b := OrganicLoft.srgb(0.76, 0.79, 0.82) if is_fp else OrganicLoft.srgb(0.54, 0.56, 0.46)
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.08 * sc, 0.0), 0.46 * sc, (0.24 if is_fp else 0.14) * sc, c_a, c_b, salt, 7)

	else:
		# `salttuft`, `needlefur`, `rosette`, `bunchgrass`
		var is_sl := (sp == "salttuft")
		var nb := 10 + stg * 3
		var ca2 := OrganicLoft.srgb(0.48, 0.52, 0.46) if is_sl else OrganicLoft.srgb(0.38, 0.36, 0.20)
		var cb2 := OrganicLoft.srgb(0.72, 0.74, 0.68) if is_sl else OrganicLoft.srgb(0.62, 0.56, 0.32)
		for bi2: int in range(nb):
			var a2 := float(bi2) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3.ZERO, Vector3(cos(a2), 0.0, sin(a2)), 0.48 * sc, 0.08 * sc, 0.44 * sc, 0.16 * sc, ca2, cb2)

	st.generate_tangents()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_culture_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	kits: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "GreatChasmLandformsAndSites"
	parent.add_child(grp)

	var yuni_kit: Dictionary = kits["yuni"]
	var coyote_kit: Dictionary = kits["coyote"]
	var tents_kit: Dictionary = kits["tents"]

	var dike_fins := 0
	var qanat_shafts := 0
	var cistern_built := 0
	var boundary_stones := 0
	var geodes_built := 0
	var gem_veins := 0
	var buildings_placed := 0
	var trade_placed := 0

	# 1. Geological Setpieces & the SOLE Open Water Body in Great Chasm (`sill` Yuni Qanat Cistern!)
	if station_id == "sill":
		# 1a. 6 Qanat Spoil-Ring Vertical Shaft Collars marching W-to-E into the Yuni Dressed-Stone Cistern at `(-20, -6)`!
		for qi: int in range(6):
			var qx := -124.0 + float(qi) * 18.0
			var qz := -22.0 + float(qi) * 2.8
			_build_qanat_spoil_shaft(grp, sampler, qx, qz, mats["arid_loess"] as Material, mats["cave_dark"] as Material)
			qanat_shafts += 1
			avoid_2d.append(Vector3(qx, qz, 6.5))

		# 1b. THE SOLE WATER BODY IN GREAT CHASM: Yuni Dressed-Basalt Qanat Cistern at `(-20, -6)` (completely open & unobstructed!)
		_build_sole_sill_qanat_cistern(grp, sampler, -20.0, -6.0, mats["flood_basalt"] as Material, mats["cistern_water"] as Material)
		cistern_built = 1
		avoid_2d.append(Vector3(-20.0, -6.0, 12.0))

		# 1c. 7 Carved Coyote Boundary Stones dividing Yuni West Half (`x < 0`) from Coyote East Half (`x > 0`) along `x = 0`!
		for bi_s: int in range(7):
			var bz_s := -46.0 + float(bi_s) * 17.0
			var b_inst := KitPbrHydrator.spawn_seated_kit_proto(grp, coyote_kit, "cy_boundary_stone#0", "SillBoundaryStone_%d" % bi_s, 0.0, bz_s, 0.0, 1.25, sampler, mats["flood_basalt"] as Material)
			if b_inst != null:
				boundary_stones += 1
				avoid_2d.append(Vector3(0.0, bz_s, 4.2))

		# 4 NNW-SSE basalt feeder-dike spine ribs flanking the saddle
		for df_rec: Array in [[-92.0, -56.0, 13.0], [-74.0, 62.0, 15.0], [82.0, -52.0, 14.0], [96.0, 54.0, 16.0]]:
			_build_feeder_dike_fin(grp, sampler, float(df_rec[0]), float(df_rec[1]), float(df_rec[2]), 0.38, mats["flood_basalt"] as Material, dike_fins)
			dike_fins += 1
			avoid_2d.append(Vector3(float(df_rec[0]), float(df_rec[1]), 9.0))

	elif station_id == "bench":
		# 10 Towering NNW-SSE Black Basalt Feeder-Dike Fins ribbing the East Bench Caravan Road (kept clear of camera `(38, 42)` -> `(-18, -14)` sightline!)
		var bench_dikes := [
			[-38.0, -76.0, 16.0], [6.0, -82.0, 18.0], [52.0, -68.0, 15.0],
			[-44.0, -32.0, 19.0], [58.0, -24.0, 17.0], [-42.0, 12.0, 20.0],
			[66.0, 18.0, 16.0], [-36.0, 58.0, 18.0], [8.0, 78.0, 15.0], [64.0, 74.0, 17.0],
		]
		for di: int in range(bench_dikes.size()):
			var bd: Array = bench_dikes[di]
			_build_feeder_dike_fin(grp, sampler, float(bd[0]), float(bd[1]), float(bd[2]), 0.38, mats["flood_basalt"] as Material, di)
			dike_fins += 1
			avoid_2d.append(Vector3(float(bd[0]), float(bd[1]), 9.5))

	elif station_id == "deep":
		# Flaked obsidian & komatiite pressure-ridge monoliths surrounding the 3 dry white CO2 salt hollows (`0` water!)
		for oi: int in range(12):
			var ox := -115.0 + float(oi % 4) * 74.0 + sin(float(oi) * 2.3) * 12.0
			var oz := -84.0 + float(oi / 4) * 78.0
			var gy_o := float(sampler.call("terrain_h", ox, oz))
			var omi := MeshInstance3D.new()
			omi.name = "DeepKomatiiteObsidianSpire_%d" % oi
			omi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.8, 6.5 + float(oi % 3) * 2.8, 7.6), 0.12, mats["komatiite" if oi % 3 != 0 else "obsidian_crust"] as Material, 1401 + oi)
			omi.position = Vector3(ox, gy_o - 3.2, oz)
			omi.rotation.y = float(oi) * 0.72
			grp.add_child(omi)
			dike_fins += 1
			avoid_2d.append(Vector3(ox, oz, 7.0))

	elif station_id == "headwall":
		# 6 Emerald & Turquoise Pegmatite Gem-Vein Outcrops exposed along the Headwall Chaos fault blocks!
		var vein_pts := [[-58.0, -48.0], [-42.0, -56.0], [48.0, -52.0], [56.0, 52.0], [-62.0, 54.0], [12.0, -86.0]]
		for vi: int in range(vein_pts.size()):
			var vp: Array = vein_pts[vi]
			_build_pegmatite_gem_outcrop(grp, sampler, float(vp[0]), float(vp[1]), (vi % 2 == 0), mats, vi)
			gem_veins += 1
			avoid_2d.append(Vector3(float(vp[0]), float(vp[1]), 6.5))

	elif station_id == "eastrim":
		# 8 Split Flood-Basalt Volcanic Geode Clusters right along the +6,850 m brink exposing vivid purple Amethyst Druses (`0` glow!)
		var geode_pts := [
			[4.0, 12.0], [-8.0, 4.0], [8.0, -6.0], [-14.0, -10.0],
			[22.0, -16.0], [-6.0, 22.0], [46.0, -14.0], [74.0, -24.0],
		]
		for gi: int in range(geode_pts.size()):
			var gp: Array = geode_pts[gi]
			_build_amethyst_geode_cluster(grp, sampler, float(gp[0]), float(gp[1]), mats["flood_basalt"] as Material, mats["amethyst_druse"] as Material, gi)
			geodes_built += 1
			avoid_2d.append(Vector3(float(gp[0]), float(gp[1]), 5.5))

	# 2. Hydrated Cultural Architecture (`yuni.glb`, `coyote.glb`, `tents.glb`)
	var b_specs: Array = []
	if station_id == "sill":
		# Dual-Culture "The Deppo": Human-scale Yuni West Half (`x < -28`, leaving the `-20, -6` Qanat Cistern open!) + Coyote East Half (`x > 18`)!
		b_specs = [
			[yuni_kit, "trade_tavern#0", -46.0, 18.0, 0.15],
			[yuni_kit, "mid_round_tower_house#0", -64.0, 12.0, 0.35],
			[yuni_kit, "poor_musgum#0", -42.0, 34.0, -0.25],
			[yuni_kit, "prop_market_stall#0", -30.0, 12.0, 0.08],
			[yuni_kit, "prop_granary#0", -58.0, 30.0, 0.50],
			[coyote_kit, "cy_runner_shrine#0", 22.0, 14.0, -0.15],
			[coyote_kit, "cy_room#0", 40.0, 20.0, -0.30],
			[coyote_kit, "cy_stone_store#0", 56.0, 12.0, 0.25],
			[coyote_kit, "cy_ostrich_pen#0", 46.0, 36.0, -0.10],
		]
	elif station_id == "bench":
		b_specs = [
			[tents_kit, "tn-dress-yuni#0", 8.0, 4.0, 0.25],
			[tents_kit, "tn-camp-halt#0", 4.0, 18.0, -0.40],
			[tents_kit, "tn-struck-camel-bale#0", -4.0, 12.0, 0.65],
			[coyote_kit, "cy_milestone#0", -8.0, -14.0, 0.10],
		]
	elif station_id == "deep":
		# Bone-dry -1,180 m furnace surveyor/salt-cutter cairns on high komatiite ribs clear of CO2 sumps
		b_specs = [
			[coyote_kit, "cy_cairn#0", -44.0, 8.0, 0.20],
			[coyote_kit, "cy_shun_stone#0", 26.0, -8.0, -0.45],
		]
	elif station_id == "headwall":
		b_specs = [
			[coyote_kit, "cy_adit#0", -48.0, -34.0, 0.55],
			[coyote_kit, "cy_sorting_shed#0", -34.0, -26.0, 0.20],
			[coyote_kit, "cy_tipi_s#0", -22.0, -18.0, -0.35],
			[coyote_kit, "cy_ore_bench#0", -40.0, -16.0, 0.10],
		]
	elif station_id == "eastrim":
		b_specs = [
			[coyote_kit, "cy_cairn#0", 12.0, 18.0, 0.15],
			[coyote_kit, "cy_cairn#0", 54.0, -6.0, -0.35],
		]

	var camp_anchor := Vector2(-22.0, 12.0)
	for bi: int in range(b_specs.size()):
		var br: Array = b_specs[bi]
		var kd: Dictionary = br[0]
		var pid := str(br[1])
		var bx := float(br[2])
		var bz := float(br[3])
		var byaw := float(br[4])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, kd, pid, "GcSite_%s_%d" % [station_id, bi], bx, bz, byaw, 1.0, sampler, mats["flood_basalt"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 8.5))
			if buildings_placed == 1:
				camp_anchor = Vector2(bx, bz)

	# 2b. the Sill's 250 housed (openworld/se-basins/settlements.json "the-sill"): the Yuni west of the boundary stones, the Coyote east,
	# clear of the qanat line, the cistern and the graben's edge (its fall hazard at 0, -134)
	if station_id == "sill":
		avoid_2d.append(Vector3(0.0, -134.0, 55.0))
		for qi2: int in range(5):
			avoid_2d.append(Vector3(-115.0 + float(qi2) * 18.0, -20.6 + float(qi2) * 2.8, 6.0))
	var census := StationCamps.house(grp, station_id, CAMPS.get(station_id, []), kits, b_specs, sampler, avoid_2d,
		mats["flood_basalt"] as Material)
	buildings_placed += int(census.placed)

	# 3. 5 Canonical Great Chasm 1K-PBR Trade Goods + Non-ASCII `KScript` Plaque (`0` English Label3Ds!)
	trade_placed = _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x + 7.0, camp_anchor.y - 6.5, 7.0))

	return {
		"census": census.groups,
		"dike_fins": dike_fins,
		"qanat_shafts": qanat_shafts,
		"cistern_built": cistern_built,
		"boundary_stones": boundary_stones,
		"geodes_built": geodes_built,
		"gem_veins": gem_veins,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _build_qanat_spoil_shaft(parent: Node3D, sampler: RefCounted, cx: float, cz: float, spoil_mat: Material, throat_mat: Material) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var ring := CylinderMesh.new()
	ring.top_radius = 2.6
	ring.bottom_radius = 4.6
	ring.height = 2.8
	ring.radial_segments = 32
	var r_mi := MeshInstance3D.new()
	r_mi.name = "YuniQanatSpoilCollar"
	r_mi.mesh = ring
	r_mi.material_override = spoil_mat
	r_mi.position = Vector3(cx, gy - 0.35, cz)
	parent.add_child(r_mi)

	var hole := CylinderMesh.new()
	hole.top_radius = 1.45
	hole.bottom_radius = 1.45
	hole.height = 0.14
	hole.radial_segments = 24
	var h_mi := MeshInstance3D.new()
	h_mi.name = "YuniQanatShaftMouth"
	h_mi.mesh = hole
	h_mi.material_override = throat_mat
	h_mi.position = Vector3(cx, gy + 1.02, cz)
	parent.add_child(h_mi)


static func _build_sole_sill_qanat_cistern(parent: Node3D, sampler: RefCounted, cx: float, cz: float, masonry_mat: Material, water_mat: Material) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var wall := CylinderMesh.new()
	wall.top_radius = 7.8
	wall.bottom_radius = 8.6
	wall.height = 3.2
	wall.radial_segments = 48
	var w_mi := MeshInstance3D.new()
	w_mi.name = "SillSoleQanatStoneCisternRim"
	w_mi.mesh = wall
	w_mi.material_override = masonry_mat
	w_mi.position = Vector3(cx, gy - 0.65, cz)
	parent.add_child(w_mi)

	var water := CylinderMesh.new()
	water.top_radius = 6.9
	water.bottom_radius = 6.9
	water.height = 0.08
	water.radial_segments = 48
	var mirror := MeshInstance3D.new()
	mirror.name = "SillSoleQanatCisternWater"
	mirror.mesh = water
	mirror.material_override = water_mat
	mirror.position = Vector3(cx, gy + 0.94, cz)
	parent.add_child(mirror)


static func _build_feeder_dike_fin(parent: Node3D, sampler: RefCounted, cx: float, cz: float, fin_h: float, az: float, mat: Material, idx: int) -> void:
	# Continuous craggy volcanic basalt feeder-dike hogback fin (`28 x 16` closed razor-crest surface with natural FBM tooth profile + tangents!)
	var gy := float(sampler.call("terrain_h", cx, cz))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 28
	var nv := 16
	var half_len := 14.5 + float(idx % 3) * 2.5
	var grid_p: Array = []
	var grid_n: Array = []
	var fl_id := float(idx) * 1.93
	for iu: int in range(nu + 1):
		var u := float(iu) / float(nu) # 0..1 along NNW-SSE strike
		var lz := lerpf(-half_len, half_len, u)
		var meander_x := 1.15 * sin(u * PI * 2.2 + fl_id)
		var wx := cx + sin(az) * lz + cos(az) * meander_x
		var wz := cz + cos(az) * lz - sin(az) * meander_x
		var ly := float(sampler.call("terrain_h", wx, wz)) - gy
		var env := pow(sin(clampf(u * PI, 0.03, PI - 0.03)), 0.58)
		var jag := 0.78 + 0.20 * sin(u * 13.0 + fl_id) + 0.11 * cos(u * 27.0 - fl_id * 1.4) + 0.06 * sin(u * 43.0)
		var crest_h := maxf(1.2, fin_h * env * jag)
		var base_w := (2.6 + 1.4 * env) * (0.9 + 0.15 * cos(u * 17.0 + fl_id))
		var p_row: Array[Vector3] = []
		var n_row: Array[Vector3] = []
		for iv: int in range(nv + 1):
			# Cross-profile angle from `-PI/2` (west base) -> `0` (razor crest) -> `+PI/2` (east base)
			var w := (float(iv) / float(nv) - 0.5) * 2.0 # -1..+1 across dike thickness
			var aw := absf(w)
			var py := lerpf(ly + crest_h, ly - 4.2, pow(aw, 0.85))
			var rib := 1.0 + 0.14 * sin(py * 1.35 + u * 9.0) + 0.08 * cos(u * 31.0 + w * 5.0)
			var px := meander_x + signf(w) * pow(aw, 0.72) * base_w * rib
			p_row.append(Vector3(px, py, lz))
			var nx := signf(w) * (0.85 + 0.15 * aw)
			var ny := 1.0 - aw * 0.72
			var nz := -0.18 * cos(u * PI)
			n_row.append(Vector3(nx if aw > 0.02 else 0.0, ny, nz).normalized())
		grid_p.append(p_row)
		grid_n.append(n_row)

	for iu2: int in range(nu):
		for iv2: int in range(nv):
			# clockwise seen from outside (Godot's front face: (v1-v0)x(v2-v0) . N < 0); the old order showed the fin's back faces, near-black
			for qp: Array in [[iu2, iv2], [iu2, iv2 + 1], [iu2 + 1, iv2], [iu2, iv2 + 1], [iu2 + 1, iv2 + 1], [iu2 + 1, iv2]]:
				var uu := int(qp[0])
				var vv := int(qp[1])
				var vp: Vector3 = grid_p[uu][vv]
				st.set_normal(grid_n[uu][vv])
				st.set_uv(Vector2(vp.z * 0.24, vp.y * 0.24))
				st.add_vertex(vp)
	st.generate_tangents()

	var fmi := MeshInstance3D.new()
	fmi.name = "BasaltFeederDikeFin_%d" % idx
	fmi.mesh = st.commit()
	fmi.material_override = mat
	fmi.position = Vector3(cx, gy, cz)
	fmi.rotation.y = az
	parent.add_child(fmi)


static func _build_amethyst_geode_cluster(parent: Node3D, sampler: RefCounted, cx: float, cz: float, basalt_mat: Material, amethyst_mat: Material, idx: int) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var lo_y := gy
	for ki: int in range(6):
		var ka := float(ki) * TAU / 6.0
		lo_y = minf(lo_y, float(sampler.call("terrain_h", cx + cos(ka) * 2.0, cz + sin(ka) * 2.0)))
	var shell := MeshInstance3D.new()
	shell.name = "EastRimGeodeShell_%d" % idx
	shell.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.8, 2.8 + (gy - lo_y), 3.2), 0.22, basalt_mat, 1511 + idx, 14, 10)
	shell.position = Vector3(cx, lo_y - 1.15, cz)
	shell.rotation.y = 0.55 + float(idx % 3) * 0.28
	parent.add_child(shell)

	# Split crystalline violet amethyst druse points bursting out of the basalt cavity (`0` emission!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c0 := OrganicLoft.srgb(0.36, 0.14, 0.56)
	var c1 := OrganicLoft.srgb(0.76, 0.44, 0.96)
	for ci: int in range(14):
		var ca := (float(ci) / 14.0 - 0.5) * 2.2
		var row_y := 1.25 + float(ci % 3) * 0.34 + (gy - lo_y) * 0.5
		var dir := Vector3(sin(ca) * 0.62, 0.62 + 0.25 * float(ci % 2), 0.68 + 0.22 * cos(ca)).normalized()
		var clen := 1.05 + 0.34 * float(ci % 3)
		var base_p := Vector3(sin(ca) * 0.55, row_y, 0.42)
		OrganicLoft.append_tube_to_st(st, [
			base_p,
			base_p + dir * (clen * 0.72),
			base_p + dir * clen,
		], [0.24, 0.20, 0.02], [c0, c1, c1 * 1.15], 6, 1)
	st.generate_tangents()
	var druse := MeshInstance3D.new()
	druse.name = "AmethystGeodeDruse_%d" % idx
	druse.mesh = st.commit()
	druse.material_override = amethyst_mat
	shell.add_child(druse)


static func _build_pegmatite_gem_outcrop(parent: Node3D, sampler: RefCounted, cx: float, cz: float, is_emerald: bool, mats: Dictionary, idx: int) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var host := MeshInstance3D.new()
	host.name = "HeadwallPegmatiteHost_%d" % idx
	host.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(3.8, 2.8, 3.2), 0.16, mats["ochre_cap"] as Material, 1561 + idx)
	host.position = Vector3(cx, gy - 0.95, cz)
	host.rotation.y = float(idx) * 0.65
	parent.add_child(host)

	var gem := MeshInstance3D.new()
	gem.name = "PegmatiteEmeraldTurquoiseVein"
	gem.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(2.2, 1.3, 0.95), 0.12, mats["trade_emerald" if is_emerald else "trade_turquoise"] as Material, 1591 + idx)
	gem.position = Vector3(0.0, 1.15, 0.85)
	host.add_child(gem)


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	## 5 Canonical Great Chasm Trade Goods:
	##   1. `headwall_emerald_caskets`      2. `chaos_turquoise_slabs`
	##   3. `coyote_ostrich_plume_bales`    4. `chasm_dripgum_incense_jars`
	##   5. `yuni_foundry_tool_crates`
	var specs := [
		["headwall_emerald_caskets", Vector3(0.72, 0.56, 0.62), "trade_emerald"],
		["chaos_turquoise_slabs", Vector3(0.78, 0.50, 0.66), "trade_turquoise"],
		["coyote_ostrich_plume_bales", Vector3(1.10, 0.52, 0.66), "arid_loess"],
		["chasm_dripgum_incense_jars", Vector3(0.64, 0.78, 0.64), "ochre_cap"],
		["yuni_foundry_tool_crates", Vector3(0.96, 0.64, 0.74), "flood_basalt"],
	]
	var placed := 0
	var cx := anchor.x + 7.5
	var cz := anchor.y - 6.5
	for ti: int in range(specs.size()):
		var ts: Array = specs[ti]
		var px := cx + float(ti % 3) * 1.75
		var pz := cz + float(ti / 3) * 1.65
		var py := float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "GcTradeGood_" + str(ts[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(ts[1] as Vector3, 0.06, mats[str(ts[2])] as Material, 1621 + ti)
		mi.position = Vector3(px, py - 0.06, pz)
		mi.rotation.y = float(ti) * 0.52
		parent.add_child(mi)
		placed += 1

	var sx := cx - 2.0
	var sz := cz + 0.8
	var sy := float(sampler.call("terrain_h", sx, sz))
	var stele := MeshInstance3D.new()
	stele.name = "GreatChasmKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 1.58, 0.34), 0.05, mats["flood_basalt"] as Material, 1659)
	stele.position = Vector3(sx, sy - 0.16, sz)
	parent.add_child(stele)
	if KScript != null:
		var qm_p := QuadMesh.new()
		qm_p.size = Vector2(0.54, 0.30)
		var pmi := MeshInstance3D.new()
		pmi.mesh = qm_p
		pmi.material_override = KScript.qori_plaque_mat("yuni qanat " + station_id)
		pmi.position = Vector3(sx, sy + 1.00, sz + 0.19)
		parent.add_child(pmi)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "GreatChasmFloraGuilds"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x47434853 + station_id.hash())
	var xforms_by_sp: Dictionary = {}
	for sp: String in SPECIES_LIST:
		xforms_by_sp[sp] = [[], [], [], [], []]

	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var ember_count := 0

	var allowed: Array[String] = []
	if station_id == "sill":
		allowed = [
			"sillspindle", "pleatcolumn", "thermalspear", "sacbrush", "basaltbottle",
			"needlefur", "rosette", "bunchgrass", "pebblemat", "walllichen", "dikesilk",
		]
	elif station_id == "bench":
		allowed = [
			"pleatcolumn", "thermalspear", "sillspindle", "sacbrush", "dikesilk",
			"needlefur", "rosette", "bunchgrass", "pebblemat", "walllichen",
		]
	elif station_id == "deep":
		# -1,180 m +38..52 C komatiite furnace & dry halite CO2 hollows: scarlet-flushing `ember`, `furnacescale`, `obsidianmoss`, `salttuft`!
		allowed = [
			"ember", "furnacescale", "obsidianmoss", "salttuft", "pebblemat",
			"thermalspear", "sacbrush",
		]
	elif station_id == "headwall":
		allowed = [
			"basaltbottle", "headwallthorn", "pleatcolumn", "thermalspear", "sacbrush",
			"rosette", "needlefur", "bunchgrass", "walllichen", "pebblemat",
		]
	else:
		# `eastrim` (+6,850 m, 0.68 atm, -16 C HT): ultra-hardy `frostpuff`, `greycush`, `walllichen`, `pebblemat`!
		allowed = ["frostpuff", "greycush", "walllichen", "pebblemat", "needlefur"]

	var n_attempts := 1050 if station_id != "eastrim" else 520
	for _i: int in range(n_attempts):
		var px := (rng.next() * 2.0 - 1.0) * 265.0
		var pz := (rng.next() * 2.0 - 1.0) * 265.0
		var bad := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				bad = true
				break
		if bad:
			continue

		var py := float(sampler.call("terrain_h", px, pz))
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		if nrm.y < 0.58:
			continue

		var sp := allowed[int(rng.next() * float(allowed.size())) % allowed.size()]
		var stg := mini(4, int(floor(pow(rng.next(), 0.85) * 5.0)))
		var sc := 0.85 + 0.32 * rng.next()
		# Compass alignment: `thermalspear` aligns blades N-S (`yaw ~ 0`) edge-on to midday sun!
		var yaw := ((rng.next() - 0.5) * 0.16) if sp == "thermalspear" else (rng.next() * TAU)
		var align_w := 0.10 if sp in ["pleatcolumn", "basaltbottle", "sillspindle", "thermalspear"] else 0.35
		((xforms_by_sp[sp] as Array)[stg] as Array).append(_grounded_xform(px, py - 0.05, pz, nrm, yaw, sc, align_w))
		stage_totals[stg] += 1
		total_flora += 1
		if sp == "ember":
			ember_count += 1

	var species_present := 0
	for sp2: String in SPECIES_LIST:
		var any_sp := false
		var st_arr: Array = xforms_by_sp[sp2]
		var meshes: Array = protos[sp2]
		for stg2: int in range(5):
			var xf_list: Array = st_arr[stg2]
			if xf_list.is_empty():
				continue
			any_sp = true
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = meshes[stg2] as Mesh
			mm.instance_count = xf_list.size()
			for idx: int in range(xf_list.size()):
				mm.set_instance_transform(idx, xf_list[idx] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "GcFlora_%s_s%d" % [sp2, stg2]
			mmi.multimesh = mm
			grp.add_child(mmi)
		if any_sp:
			species_present += 1

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"stage_totals": stage_totals,
		"ember_count": ember_count,
	}
