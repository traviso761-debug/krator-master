extends RefCounted
## ROYAL XANADU 1K PBR ARCHITECTURAL FIXTURES, CHIMNEYS, TEXTILES & HERO TRADE PROPS (`godot/royal_xanadu/rx_custom_fixtures.gd`)
## Procedural batched `MultiMeshInstance3D` meshes textured with real 1K PBR materials from `core/materials/`
## (`XaPbrMaterials.make_uv_material`) + Citadel cartographic art (`res://citadel/data/art/`):
##   - 7 distinct 1K woven framed & fringed carpets + reed mats (`rx_rug_*`);
##   - 15 distinct 1K woven wall tapestries, suzanis, vertical calligraphy scrolls, framed realm/vale maps & guild wall gear;
##   - Class-tiered hearths & stoves (`rx_hearth_clay_poor`, `rx_hearth_brick_mid`, `rx_hearth_tavern_stone`,
##     `rx_stove_kashi_rich`, `rx_tannur_bakery_oven`, `rx_smithy_stone_forge`) + ceiling-reaching chimneys & flues (`rx_flue_*`);
##   - Hero venue & trade centerpieces (`rx_hero_grand_samovar`, `rx_tapchan_dais`, `rx_sailor_ale_tap_bar`,
##     `rx_caravan_baggage_pile`, `rx_brass_armillary_stand`, `rx_walnut_treasure_chest`, `rx_court_velvet_divan`,
##     `rx_silk_rack_multi`, `rx_dye_vat_*`, `rx_copper_alembic_still`, `rx_flatbread_display_rack`, `rx_spice_sacks_island`,
##     `rx_oak_cask_rack`, `rx_porter_bales_yoke`, `rx_teller_iron_grille`, `rx_teller_wing_screen`, and trade tabletop kits).

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")

const CELL_M := 96.0

const DIMS := {
	# 1K Woven Fringed Carpets (floor layer "rug", non-colliding)
	"rx_rug_sun_a": Vector3(3.30, 0.02, 2.20),
	"rx_rug_sun_b": Vector3(3.30, 0.02, 2.20),
	"rx_rug_temple": Vector3(2.80, 0.02, 1.90),
	"rx_rug_kilim": Vector3(2.50, 0.02, 1.65),
	"rx_rug_pazyryk": Vector3(2.30, 0.02, 1.55),
	"rx_rug_brocade": Vector3(3.00, 0.02, 2.00),
	"rx_rug_reed_mat": Vector3(2.30, 0.015, 1.55),
	# 1K Woven Wall Tapestries, Calligraphy Scrolls, Framed Maps & Wall Gear (layer "wall", non-colliding)
	"rx_hang_suzani_a": Vector3(1.70, 1.70, 0.08),
	"rx_hang_suzani_b": Vector3(1.70, 1.70, 0.08),
	"rx_hang_suzani_small": Vector3(1.08, 1.08, 0.06),
	"rx_hang_damsel_dulcimer": Vector3(1.95, 1.65, 0.08),
	"rx_hang_pleasure_dome": Vector3(2.05, 1.65, 0.08),
	"rx_hang_sinuous_rills": Vector3(1.95, 1.60, 0.08),
	"rx_hang_peacock": Vector3(1.80, 1.50, 0.08),
	"rx_hang_damask": Vector3(1.60, 1.90, 0.08),
	"rx_hang_carpet_a": Vector3(1.75, 2.15, 0.08),
	"rx_hang_calligraphy_scrolls": Vector3(1.18, 1.34, 0.05),
	"rx_hang_chart_realm": Vector3(1.48, 1.00, 0.08),
	"rx_hang_chart_vale": Vector3(1.34, 0.92, 0.08),
	"rx_hang_celestial_planisphere": Vector3(1.26, 1.26, 0.07),
	"rx_porter_wall_gear": Vector3(0.84, 0.92, 0.18),
	"rx_fisher_wall_net_rack": Vector3(1.12, 1.18, 0.18),
	"rx_smith_wall_tools": Vector3(1.06, 0.82, 0.16),
	"rx_maritime_wall_trophy": Vector3(1.58, 1.28, 0.16),
	# Class-Tiered Hearths, Stoves, Ovens, Forges & Ceiling Flue Extensions
	"rx_hearth_clay_poor": Vector3(1.36, 1.88, 0.88),
	"rx_hearth_brick_mid": Vector3(1.52, 2.02, 0.92),
	"rx_hearth_tavern_stone": Vector3(1.96, 2.18, 1.02),
	"rx_stove_kashi_rich": Vector3(1.28, 2.26, 0.92),
	"rx_tannur_bakery_oven": Vector3(1.96, 2.16, 1.02),
	"rx_smithy_stone_forge": Vector3(1.94, 2.18, 1.04),
	"rx_flue_masonry": Vector3(0.76, 1.00, 0.60),
	"rx_flue_brick": Vector3(1.16, 1.00, 0.78),
	"rx_flue_forge": Vector3(1.24, 1.00, 0.86),
	"rx_flue_kashi": Vector3(0.68, 1.00, 0.54),
	"rx_flue_copper_hood": Vector3(0.92, 1.00, 0.68),
	"rx_flue_copper_pipe": Vector3(0.30, 1.00, 0.30),
	# Hero Venue, Period Joinery & Trade Centerpieces
	"rx_hero_grand_samovar": Vector3(2.36, 2.16, 0.92),
	"rx_tapchan_dais": Vector3(2.64, 0.34, 1.86),
	"rx_silk_rack_multi": Vector3(1.68, 1.72, 0.58),
	"rx_rolled_carpets_cradle": Vector3(1.26, 1.42, 0.60),
	"rx_dyed_silk_hang_rack": Vector3(1.72, 1.92, 0.64),
	"rx_dye_vat_crimson": Vector3(1.22, 0.96, 1.22),
	"rx_dye_vat_indigo": Vector3(1.22, 0.96, 1.22),
	"rx_dye_vat_saffron": Vector3(1.22, 0.96, 1.22),
	"rx_copper_alembic_still": Vector3(2.38, 2.48, 1.06),
	"rx_fruit_press_baskets": Vector3(1.56, 1.38, 0.84),
	"rx_oak_cask_rack": Vector3(1.86, 1.64, 0.88),
	"rx_flatbread_display_rack": Vector3(1.64, 1.16, 0.82),
	"rx_flour_sacks_trough": Vector3(1.58, 0.88, 0.84),
	"rx_spice_sacks_island": Vector3(1.76, 0.88, 1.08),
	"rx_porter_bales_yoke": Vector3(0.98, 1.12, 0.58),
	"rx_porter_rope_coil_boots": Vector3(0.92, 0.66, 0.56),
	"rx_fisher_creel_trap": Vector3(1.14, 0.78, 0.66),
	"rx_caravan_baggage_pile": Vector3(1.84, 1.16, 0.96),
	"rx_sailor_ale_tap_bar": Vector3(2.48, 1.34, 0.86),
	"rx_sailor_sea_chest": Vector3(1.06, 0.56, 0.54),
	"rx_brass_armillary_stand": Vector3(0.58, 1.30, 0.58),
	"rx_brass_standing_lantern": Vector3(0.46, 1.54, 0.46),
	"rx_walnut_treasure_chest": Vector3(1.06, 0.60, 0.56),
	"rx_walnut_inlaid_commode": Vector3(1.38, 0.96, 0.56),
	"rx_patrician_canopy_bed": Vector3(1.78, 2.08, 2.12),
	"rx_grand_bookseller_wall_case": Vector3(2.26, 2.24, 0.48),
	"rx_fisher_nets_drying": Vector3(1.76, 1.62, 0.32),
	"rx_fisher_gutting_bench": Vector3(1.56, 0.94, 0.78),
	"rx_coal_bellows_bin": Vector3(1.36, 0.86, 0.78),
	"rx_quench_stone_trough": Vector3(1.24, 0.66, 0.64),
	"rx_teller_iron_grille": Vector3(1.96, 1.18, 0.14),
	"rx_teller_wing_screen": Vector3(0.14, 2.14, 1.24),
	"rx_goldsmith_jewel_vitrine": Vector3(1.30, 1.72, 0.50),
	"rx_ironbound_strongbox": Vector3(0.84, 0.56, 0.54),
	"rx_court_velvet_divan": Vector3(2.16, 0.84, 0.88),
	"rx_humble_pine_table": Vector3(1.38, 0.76, 0.82),
	"rx_humble_stool": Vector3(0.44, 0.46, 0.44),
	"rx_industrial_trestle_bench": Vector3(1.72, 0.82, 0.84),
	"rx_tavern_trestle_table": Vector3(2.06, 0.78, 0.88),
	"rx_tavern_timber_bench": Vector3(1.88, 0.46, 0.44),
	"rx_tavern_backbar_rack": Vector3(2.08, 1.90, 0.50),
	"rx_walnut_scribe_desk": Vector3(1.46, 0.80, 0.76),
	"rx_walnut_bookcase": Vector3(1.42, 1.90, 0.46),
	"rx_merchant_chart_table": Vector3(1.52, 0.78, 0.98),
	"rx_court_inlaid_low_table": Vector3(1.44, 0.44, 0.88),
	"rx_walnut_folding_screen": Vector3(1.48, 1.76, 0.26),
	"rx_silk_floor_cushions": Vector3(1.12, 0.22, 0.56),
	"rx_humble_bed_pallet": Vector3(1.12, 0.28, 1.92),
	"rx_walnut_shop_counter": Vector3(1.96, 0.98, 0.74),
	"rx_walnut_dining_table": Vector3(1.58, 0.78, 0.92),
	"rx_coopered_mash_tun": Vector3(1.14, 1.02, 1.14),
	"rx_bunk_partition": Vector3(0.14, 1.82, 1.24),
	"rx_canopy_bed_drapes": Vector3(1.72, 1.95, 2.08),
	"rx_music_instruments_set": Vector3(1.18, 0.92, 0.56),
	# Loom Woven Silk Overlays & Trade Tabletop Kits (layer "surface")
	"rx_loom_silk_crimson": Vector3(0.86, 1.15, 0.65),
	"rx_loom_silk_gold": Vector3(0.86, 1.15, 0.65),
	"rx_loom_silk_azure": Vector3(0.86, 1.15, 0.65),
	"rx_counter_draped_silk": Vector3(1.18, 0.24, 0.62),
	"rx_assay_ledger_top": Vector3(0.96, 0.36, 0.48),
	"rx_smith_tools_ingots_top": Vector3(1.06, 0.28, 0.52),
	"rx_top_spice_scales": Vector3(1.02, 0.42, 0.48),
	"rx_top_scribe_parchment": Vector3(0.86, 0.28, 0.48),
	"rx_top_mapmaker_chart": Vector3(1.24, 0.24, 0.78),
	"rx_top_flatbread_baskets": Vector3(1.04, 0.26, 0.48),
	"rx_top_roast_fish": Vector3(0.68, 0.22, 0.42),
	"rx_top_brass_oil_lamp": Vector3(0.26, 0.34, 0.26),
	"rx_bottling_bench_top": Vector3(1.06, 0.44, 0.50),
	"rx_lantern_glow_core": Vector3(0.32, 0.36, 0.32),
}

static var _protos := {}      # key -> Array of [ArrayMesh, Material]
static var _mats := {}        # mat_id -> Material
static var _shapes := {}      # key -> BoxShape3D
static var _mutex := Mutex.new()


static func has_key(key: String) -> bool:
	return DIMS.has(key)


static func dims_2d(key: String) -> Vector2:
	var v: Vector3 = DIMS.get(key, Vector3(0.9, 0.9, 0.9))
	return Vector2(v.x, v.z)


static func height_of(key: String) -> float:
	var v: Vector3 = DIMS.get(key, Vector3(0.9, 0.9, 0.9))
	return v.y


static func merge_dims_into(base_dims: Dictionary) -> Dictionary:
	var out := base_dims.duplicate()
	for k: String in DIMS.keys():
		var v: Vector3 = DIMS[k]
		out[k] = Vector2(v.x, v.z)
	return out


## Draws all `rx_*` custom records as spatially cell-chunked `MultiMeshInstance3D`s under `furn_root` + physics colliders!
static func draw(furn_root: Node3D, custom_records: Array, vis_end: float) -> Dictionary:
	if furn_root == null or custom_records.is_empty():
		return {"custom_pieces": 0, "custom_mms": 0}
	_ensure_built()

	var col_body := furn_root.get_node_or_null("RxCustomColliders") as StaticBody3D
	if col_body == null:
		col_body = XaShapeBody.new()
		col_body.name = "RxCustomColliders"
		furn_root.add_child(col_body)

	var by_cell_key := {}     # Vector2i -> {key -> Array[Transform3D]}
	var pieces_n := 0

	for r_v: Variant in custom_records:
		var r: Dictionary = r_v
		var key := str(r.get("key", ""))
		if not _protos.has(key):
			continue
		var px := float(r["x"])
		var py := float(r["y"])
		var pz := float(r["z"])
		var ry := float(r.get("ry", 0.0))
		var sc: Vector3 = r.get("scale", Vector3.ONE)
		var xf := Transform3D(Basis(Vector3.UP, ry).scaled(sc), Vector3(px, py, pz))
		var cxy := Vector2i(floori(px / CELL_M), floori(pz / CELL_M))
		var bucket: Dictionary = by_cell_key.get_or_add(cxy, {})
		(bucket.get_or_add(key, []) as Array).append(xf)
		pieces_n += 1

		var lyr := str(r.get("layer", "floor"))
		if lyr == "floor" and not key.begins_with("rx_rug_") and not key.begins_with("rx_flue_"):
			var sz: Vector3 = DIMS.get(key, Vector3.ONE)
			if sz.y >= 0.18:
				_mutex.lock()
				var sh: BoxShape3D = _shapes.get(key)
				if sh == null:
					sh = BoxShape3D.new()
					sh.size = sz
					_shapes[key] = sh
				_mutex.unlock()
				col_body.call("queue_shape", sh, Transform3D(Basis(Vector3.UP, ry), Vector3(px, py + sz.y * 0.5, pz)))

	var mms_n := 0
	var eff_vis := vis_end + CELL_M * 0.71
	for cxy: Vector2i in by_cell_key.keys():
		var cell_nd := furn_root.get_node_or_null("Cell_%d_%d" % [cxy.x, cxy.y]) as Node3D
		if cell_nd == null:
			cell_nd = Node3D.new()
			cell_nd.name = "Cell_%d_%d" % [cxy.x, cxy.y]
			furn_root.add_child(cell_nd)
		var bucket: Dictionary = by_cell_key[cxy]
		for key: String in bucket.keys():
			var xfs: Array = bucket[key]
			var parts: Array = _protos[key]
			var is_rug_or_wall := key.begins_with("rx_rug_") or key.begins_with("rx_hang_") or key in ["rx_lantern_glow_core", "rx_porter_wall_gear", "rx_fisher_wall_net_rack", "rx_smith_wall_tools", "rx_maritime_wall_trophy"]
			for pi in range(parts.size()):
				var pair: Array = parts[pi]
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = pair[0] as ArrayMesh
				mm.instance_count = xfs.size()
				for i in range(xfs.size()):
					mm.set_instance_transform(i, xfs[i] as Transform3D)
				var mmi := MultiMeshInstance3D.new()
				mmi.name = "%s_%d_%d_p%d" % [key, cxy.x, cxy.y, pi]
				mmi.multimesh = mm
				mmi.material_override = pair[1] as Material
				mmi.layers = 3
				mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if is_rug_or_wall else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				mmi.visibility_range_end = eff_vis
				cell_nd.add_child(mmi)
				mms_n += 1

	return {"custom_pieces": pieces_n, "custom_mms": mms_n}


# ------------------------------------------------------------------------------------------------- Material & Mesh Factory
static func _ensure_built() -> void:
	_mutex.lock()
	if not _protos.is_empty():
		_mutex.unlock()
		return
	var hlp := XaPbrMaterials.get_helper()

	# Core joinery, masonry & specular metallic 1K PBR materials
	var m_wal: StandardMaterial3D = hlp.make_uv_material("wood.timber", Vector2.ONE, Color(0.45, 0.29, 0.18))
	m_wal.roughness = 0.56
	m_wal.metallic_specular = 0.18
	_mats["walnut"] = m_wal

	var m_pine: StandardMaterial3D = hlp.make_uv_material("wood.plank.smoked", Vector2.ONE, Color(0.68, 0.54, 0.39))
	m_pine.roughness = 0.84
	m_pine.metallic_specular = 0.12
	_mats["rough_pine"] = m_pine

	var m_char_oak: StandardMaterial3D = hlp.make_uv_material("wood.plank.smoked", Vector2.ONE, Color(0.34, 0.24, 0.17))
	m_char_oak.roughness = 0.76
	m_char_oak.metallic_specular = 0.15
	_mats["charred_oak"] = m_char_oak

	var m_oak_c: StandardMaterial3D = hlp.make_uv_material("wood.timber", Vector2(1.2, 1.2), Color(0.76, 0.52, 0.32))
	m_oak_c.roughness = 0.66
	m_oak_c.metallic_specular = 0.16
	_mats["oak_cask"] = m_oak_c

	_mats["wicker"] = hlp.make_uv_material("patterns/common/basket-coil", Vector2(2.0, 2.0), Color(0.82, 0.66, 0.42))
	_mats["burlap"] = hlp.make_uv_material("patterns/common/kilim-banded-brown", Vector2(1.8, 1.8), Color(0.86, 0.74, 0.56))
	_mats["whitewash"] = hlp.make_uv_material("plaster.white_stucco_02", Vector2.ONE, Color(0.90, 0.85, 0.76))
	_mats["ochre_brick"] = hlp.make_uv_material("stone.sandstone.ashlar", Vector2.ONE, Color(0.72, 0.54, 0.39))
	var m_stone_h: StandardMaterial3D = hlp.make_uv_material("stone.sandstone.ashlar", Vector2(1.8, 1.8), Color(0.58, 0.54, 0.48))
	m_stone_h.roughness = 0.84
	m_stone_h.metallic_specular = 0.14
	_mats["stone_hearth"] = m_stone_h
	_mats["kashi_stove"] = hlp.make_uv_material("patterns/common/zellige-lotus-teal", Vector2(1.4, 1.4), Color(0.92, 0.96, 0.96))

	var m_patina_cu: StandardMaterial3D = hlp.make_uv_material("metal.gold.sheet.beaten", Vector2(1.8, 1.8), Color(0.56, 0.34, 0.21))
	m_patina_cu.metallic_texture = null
	m_patina_cu.metallic = 0.0
	m_patina_cu.roughness = 0.68
	m_patina_cu.metallic_specular = 0.08
	_mats["patina_copper"] = m_patina_cu

	var m_flue_cu: StandardMaterial3D = hlp.make_uv_material("metal.gold.sheet.beaten", Vector2(2.0, 2.0), Color(0.78, 0.43, 0.23))
	m_flue_cu.metallic_texture = null
	m_flue_cu.metallic = 0.16
	m_flue_cu.roughness = 0.44
	m_flue_cu.metallic_specular = 0.38
	_mats["flue_warm_copper"] = m_flue_cu

	_mats["leather_emerald"] = _solid_mat(Color(0.13, 0.34, 0.25), 0.68, 0.0)
	_mats["quench_water"] = _solid_mat(Color(0.08, 0.14, 0.18), 0.08, 0.22)
	_mats["terracotta_jar"] = _solid_mat(Color(0.68, 0.38, 0.22), 0.74, 0.0)
	_mats["grape_purple"] = _solid_mat(Color(0.36, 0.14, 0.34), 0.52, 0.0)
	_mats["chart_realm"] = _make_crisp_cartography_mat(false)
	_mats["chart_vale"] = _make_crisp_cartography_mat(true)
	_mats["homespun_linen"] = hlp.make_uv_material("patterns/common/kilim-banded-brown", Vector2(2.2, 2.2), Color(0.84, 0.77, 0.64))
	_mats["homespun_wool"] = hlp.make_uv_material("patterns/common/kilim-banded-brown", Vector2(1.6, 1.6), Color(0.58, 0.34, 0.23))

	var m_copper: StandardMaterial3D = hlp.make_uv_material("metal.gold.sheet.beaten", Vector2(1.8, 1.8), Color(0.86, 0.47, 0.28))
	m_copper.metallic = 0.92
	m_copper.roughness = 0.22
	_mats["copper"] = m_copper

	var m_brass: StandardMaterial3D = hlp.make_uv_material("metal.brass.burnished", Vector2(1.5, 1.5), Color(0.94, 0.76, 0.34))
	m_brass.metallic = 0.92
	m_brass.roughness = 0.20
	_mats["brass"] = m_brass

	var m_silver := StandardMaterial3D.new()
	m_silver.albedo_color = Color(0.84, 0.86, 0.89)
	m_silver.metallic = 0.90
	m_silver.roughness = 0.22
	_mats["silver"] = m_silver

	var m_iron := StandardMaterial3D.new()
	m_iron.albedo_color = Color(0.15, 0.15, 0.16)
	m_iron.metallic = 0.30
	m_iron.roughness = 0.58
	m_iron.metallic_specular = 0.16
	_mats["iron"] = m_iron

	var m_coals := StandardMaterial3D.new()
	m_coals.albedo_color = Color(0.32, 0.09, 0.02)
	m_coals.roughness = 0.88
	m_coals.emission_enabled = true
	m_coals.emission = Color(1.0, 0.34, 0.05)
	m_coals.emission_energy_multiplier = 1.55
	_mats["embers"] = m_coals

	_mats["book_oxblood"] = _solid_mat(Color(0.34, 0.11, 0.10), 0.74, 0.0)
	_mats["book_vellum"] = _solid_mat(Color(0.78, 0.71, 0.56), 0.80, 0.0)
	_mats["book_indigo"] = _solid_mat(Color(0.16, 0.21, 0.32), 0.76, 0.0)
	_mats["book_tan_calf"] = _solid_mat(Color(0.52, 0.34, 0.19), 0.72, 0.0)
	_mats["calligraphy_scroll"] = _make_calligraphy_scroll_mat()
	_mats["celestial_chart"] = _make_celestial_planisphere_mat()

	var m_charcoal := StandardMaterial3D.new()
	m_charcoal.albedo_color = Color(0.11, 0.10, 0.10)
	m_charcoal.roughness = 0.92
	_mats["charcoal"] = m_charcoal

	var m_porcelain := StandardMaterial3D.new()
	m_porcelain.albedo_color = Color(0.94, 0.95, 0.97)
	m_porcelain.roughness = 0.14
	_mats["porcelain"] = m_porcelain

	var m_cobalt_porc := StandardMaterial3D.new()
	m_cobalt_porc.albedo_color = Color(0.14, 0.30, 0.68)
	m_cobalt_porc.roughness = 0.15
	_mats["cobalt_porc"] = m_cobalt_porc

	var m_fringe := StandardMaterial3D.new()
	m_fringe.albedo_color = Color(0.88, 0.82, 0.68)
	m_fringe.roughness = 0.88
	_mats["fringe"] = m_fringe

	var m_parchment := StandardMaterial3D.new()
	m_parchment.albedo_color = Color(0.92, 0.85, 0.68)
	m_parchment.roughness = 0.82
	_mats["parchment"] = m_parchment

	var m_bread_crust: StandardMaterial3D = hlp.make_uv_material("plaster.white_stucco_02", Vector2(3.6, 3.6), Color(0.79, 0.50, 0.21))
	m_bread_crust.roughness = 0.82
	m_bread_crust.metallic_specular = 0.12
	_mats["bread_crust"] = m_bread_crust

	var m_bread_center: StandardMaterial3D = hlp.make_uv_material("plaster.white_stucco_02", Vector2(4.2, 4.2), Color(0.68, 0.42, 0.18))
	m_bread_center.roughness = 0.86
	m_bread_center.metallic_specular = 0.10
	_mats["bread_center"] = m_bread_center

	var m_dough := StandardMaterial3D.new()
	m_dough.albedo_color = Color(0.93, 0.87, 0.72)
	m_dough.roughness = 0.78
	_mats["dough"] = m_dough

	var m_sheer := StandardMaterial3D.new()
	m_sheer.albedo_color = Color(0.96, 0.90, 0.80, 0.78)
	m_sheer.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_sheer.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_sheer.roughness = 0.65
	_mats["sheer_silk"] = m_sheer

	var m_lantern_core := StandardMaterial3D.new()
	m_lantern_core.albedo_color = Color(1.0, 0.84, 0.52)
	m_lantern_core.roughness = 0.35
	m_lantern_core.emission_enabled = true
	m_lantern_core.emission = Color(1.0, 0.72, 0.34)
	m_lantern_core.emission_energy_multiplier = 2.2
	_mats["lantern_glow"] = m_lantern_core

	# Earthy High-Contrast Botanical Spice & Loose-Leaf Tea Materials (256px macro-clump + fibrous strands/nibs/leaves, ZERO primary-RGB cones!)
	for sp_pair: Array in [
		["saffron_red", Color(0.58, 0.17, 0.09), Color(0.84, 0.44, 0.14), 11],
		["turmeric_gold", Color(0.68, 0.45, 0.12), Color(0.46, 0.28, 0.08), 29],
		["cacao_brown", Color(0.28, 0.16, 0.10), Color(0.48, 0.32, 0.20), 47],
		["tea_green", Color(0.20, 0.27, 0.15), Color(0.42, 0.48, 0.30), 71],
	]:
		_mats[str(sp_pair[0])] = _make_granular_spice_mat(sp_pair[1] as Color, sp_pair[2] as Color, int(sp_pair[3]))

	var m_dl_c := _solid_mat(Color(0.52, 0.07, 0.11), 0.44, 0.0)
	m_dl_c.metallic_specular = 0.12
	_mats["dye_liq_crimson"] = m_dl_c
	var m_dl_i := _solid_mat(Color(0.09, 0.16, 0.44), 0.44, 0.0)
	m_dl_i.metallic_specular = 0.12
	_mats["dye_liq_indigo"] = m_dl_i
	var m_dl_s := _solid_mat(Color(0.74, 0.46, 0.06), 0.44, 0.0)
	m_dl_s.metallic_specular = 0.12
	_mats["dye_liq_saffron"] = m_dl_s

	_mats["fish_silver"] = _solid_mat(Color(0.56, 0.64, 0.70), 0.26, 0.48)
	_mats["fish_roast"] = _solid_mat(Color(0.68, 0.42, 0.18), 0.36, 0.05)
	_mats["glass_green"] = _solid_mat(Color(0.20, 0.42, 0.28), 0.14, 0.10)

	_mats["silk_crimson"] = _art_or_pattern_mat(hlp, "res://citadel/data/art/ab_red", "patterns/court/brocade", Color(0.88, 0.18, 0.20))
	_mats["silk_gold"] = _art_or_pattern_mat(hlp, "res://citadel/data/art/ab_gold", "patterns/xanadu/khalat-wheel-brocade", Color(0.94, 0.74, 0.24))
	_mats["silk_azure"] = _art_or_pattern_mat(hlp, "res://citadel/data/art/ab_blue", "patterns/yuni/eucalyptus-opal-bazin", Color(0.20, 0.44, 0.82))
	_mats["silk_emerald"] = _art_or_pattern_mat(hlp, "res://citadel/data/art/ab_green", "patterns/scyvoi/arch-lining", Color(0.18, 0.58, 0.38))
	_mats["silk_purple"] = hlp.make_uv_material("patterns/voth/damask-purple-gold", Vector2(1.4, 1.4), Color.WHITE)

	# 1. Build 7 Distinct 1K Woven Fringed Carpets & Braided Reed Mat
	for rspec: Array in [
		["rx_rug_sun_a", "patterns/court/sun-carpet-a", Vector2(1.0, 1.0), 3.30, 2.20],
		["rx_rug_sun_b", "patterns/court/sun-carpet-b", Vector2(1.0, 1.0), 3.30, 2.20],
		["rx_rug_temple", "cloth.rug.temple", Vector2(1.2, 1.2), 2.80, 1.90],
		["rx_rug_kilim", "patterns/scyvoi/kilim-cold-flame", Vector2(1.3, 1.3), 2.50, 1.65],
		["rx_rug_pazyryk", "patterns/beast-riders/scythian-pazyryk-felt", Vector2(1.2, 1.2), 2.30, 1.55],
		["rx_rug_brocade", "patterns/xanadu/khalat-wheel-brocade", Vector2(1.5, 1.5), 3.00, 2.00],
	]:
		var rmat: StandardMaterial3D = hlp.make_uv_material(str(rspec[1]), rspec[2] as Vector2, Color.WHITE)
		rmat.roughness = 0.88
		_protos[str(rspec[0])] = _build_carpet_proto(float(rspec[3]), float(rspec[4]), rmat)

	var rmat_reed: StandardMaterial3D = hlp.make_uv_material("patterns/common/basket-coil", Vector2(2.4, 1.6), Color(0.78, 0.66, 0.44))
	rmat_reed.roughness = 0.92
	rmat_reed.metallic_specular = 0.08
	_protos["rx_rug_reed_mat"] = _build_reed_mat_proto(2.30, 1.55, rmat_reed)

	# 2. Build 15 Distinct 1K Woven Wall Tapestries, Suzanis, Calligraphy Scrolls, Framed Maps & Wall Gear
	for hspec: Array in [
		["rx_hang_suzani_a", "patterns/common/suzani-roundels", 1.70, 1.70, false],
		["rx_hang_suzani_b", "patterns/common/suzani-roundels.b", 1.70, 1.70, false],
		["rx_hang_damsel_dulcimer", "patterns/xanadu/tapestry-damsel-dulcimer", 1.95, 1.65, false],
		["rx_hang_pleasure_dome", "patterns/xanadu/tapestry-pleasure-dome", 2.05, 1.65, false],
		["rx_hang_sinuous_rills", "patterns/xanadu/tapestry-sinuous-rills", 1.95, 1.60, false],
		["rx_hang_peacock", "patterns/xanadu/peacock-band", 1.80, 1.50, false],
		["rx_hang_damask", "patterns/voth/damask-purple-gold", 1.60, 1.90, false],
		["rx_hang_carpet_a", "patterns/court/sun-carpet-a", 1.75, 2.15, false],
		["rx_hang_suzani_small", "patterns/common/suzani-roundels.b", 1.04, 1.04, false],
	]:
		var hmat: StandardMaterial3D = hlp.make_uv_material(str(hspec[1]), Vector2.ONE, Color.WHITE)
		hmat.cull_mode = BaseMaterial3D.CULL_DISABLED
		hmat.roughness = 0.86
		_protos[str(hspec[0])] = _build_hanging_proto(float(hspec[2]), float(hspec[3]), hmat)

	_protos["rx_hang_chart_realm"] = _build_framed_chart_proto(1.36, 0.90, _mats["chart_realm"])
	_protos["rx_hang_chart_vale"] = _build_framed_chart_proto(1.22, 0.82, _mats["chart_vale"])
	_protos["rx_hang_celestial_planisphere"] = _build_framed_chart_proto(1.16, 1.16, _mats["celestial_chart"])
	_protos["rx_hang_calligraphy_scrolls"] = _build_hang_calligraphy_scrolls()
	_protos["rx_porter_wall_gear"] = _build_porter_wall_gear()
	_protos["rx_fisher_wall_net_rack"] = _build_fisher_wall_net_rack()
	_protos["rx_smith_wall_tools"] = _build_smith_wall_tools()
	_protos["rx_maritime_wall_trophy"] = _build_maritime_wall_trophy()

	# 3. Class-Tiered Hearths, Stoves, Ovens, Forges & Flush/1:1-UV Ceiling-Reaching Chimneys
	_protos["rx_hearth_clay_poor"] = _build_hearth_poor()
	_protos["rx_hearth_brick_mid"] = _build_hearth_mid()
	_protos["rx_hearth_tavern_stone"] = _build_hearth_tavern()
	_protos["rx_stove_kashi_rich"] = _build_stove_kashi_rich()
	_protos["rx_tannur_bakery_oven"] = _build_tannur_bakery_oven()
	_protos["rx_smithy_stone_forge"] = _build_smithy_stone_forge()
	_protos["rx_flue_masonry"] = _build_flue_hearth_flush()
	_protos["rx_flue_brick"] = _build_flue(1.14, 0.76, _mats["ochre_brick"], _mats["walnut"], 1.8)
	_protos["rx_flue_forge"] = _build_flue(1.18, 0.82, _mats["stone_hearth"], _mats["iron"], 1.8)
	_protos["rx_flue_kashi"] = _build_flue(0.66, 0.52, _mats["kashi_stove"], _mats["brass"], 2.5)
	_protos["rx_flue_copper_hood"] = _build_flue_copper_hood()
	_protos["rx_flue_copper_pipe"] = _build_flue_copper_pipe()

	# 4. Hero Venue, Period Joinery & Trade Centerpieces
	_protos["rx_hero_grand_samovar"] = _build_hero_grand_samovar()
	_protos["rx_tapchan_dais"] = _build_tapchan_dais()
	_protos["rx_silk_rack_multi"] = _build_silk_rack_multi()
	_protos["rx_rolled_carpets_cradle"] = _build_rolled_carpets_cradle()
	_protos["rx_dyed_silk_hang_rack"] = _build_dyed_silk_hang_rack()
	_protos["rx_dye_vat_crimson"] = _build_dye_vat(_mats["dye_liq_crimson"])
	_protos["rx_dye_vat_indigo"] = _build_dye_vat(_mats["dye_liq_indigo"])
	_protos["rx_dye_vat_saffron"] = _build_dye_vat(_mats["dye_liq_saffron"])
	_protos["rx_copper_alembic_still"] = _build_copper_alembic_still()
	_protos["rx_fruit_press_baskets"] = _build_fruit_press_baskets()
	_protos["rx_oak_cask_rack"] = _build_oak_cask_rack()
	_protos["rx_flatbread_display_rack"] = _build_flatbread_display_rack()
	_protos["rx_flour_sacks_trough"] = _build_flour_sacks_trough()
	_protos["rx_spice_sacks_island"] = _build_spice_sacks_island()
	_protos["rx_porter_bales_yoke"] = _build_porter_bales_yoke()
	_protos["rx_porter_rope_coil_boots"] = _build_porter_rope_coil_boots()
	_protos["rx_fisher_creel_trap"] = _build_fisher_creel_trap()
	_protos["rx_caravan_baggage_pile"] = _build_caravan_baggage_pile()
	_protos["rx_sailor_ale_tap_bar"] = _build_sailor_ale_tap_bar()
	_protos["rx_sailor_sea_chest"] = _build_sailor_sea_chest()
	_protos["rx_brass_armillary_stand"] = _build_brass_armillary_stand()
	_protos["rx_brass_standing_lantern"] = _build_brass_standing_lantern()
	_protos["rx_walnut_treasure_chest"] = _build_walnut_treasure_chest()
	_protos["rx_walnut_inlaid_commode"] = _build_walnut_inlaid_commode()
	_protos["rx_patrician_canopy_bed"] = _build_patrician_canopy_bed()
	_protos["rx_grand_bookseller_wall_case"] = _build_grand_bookseller_wall_case()
	_protos["rx_fisher_nets_drying"] = _build_fisher_nets_drying()
	_protos["rx_fisher_gutting_bench"] = _build_fisher_gutting_bench()
	_protos["rx_coal_bellows_bin"] = _build_coal_bellows_bin()
	_protos["rx_quench_stone_trough"] = _build_quench_stone_trough()
	_protos["rx_teller_iron_grille"] = _build_teller_iron_grille()
	_protos["rx_teller_wing_screen"] = _build_teller_wing_screen()
	_protos["rx_goldsmith_jewel_vitrine"] = _build_goldsmith_jewel_vitrine()
	_protos["rx_ironbound_strongbox"] = _build_ironbound_strongbox()
	_protos["rx_court_velvet_divan"] = _build_court_velvet_divan()
	_protos["rx_humble_pine_table"] = _build_humble_pine_table()
	_protos["rx_humble_stool"] = _build_humble_stool()
	_protos["rx_industrial_trestle_bench"] = _build_industrial_trestle_bench()
	_protos["rx_tavern_trestle_table"] = _build_tavern_trestle_table()
	_protos["rx_tavern_timber_bench"] = _build_tavern_timber_bench()
	_protos["rx_tavern_backbar_rack"] = _build_tavern_backbar_rack()
	_protos["rx_walnut_scribe_desk"] = _build_walnut_scribe_desk()
	_protos["rx_walnut_bookcase"] = _build_walnut_bookcase()
	_protos["rx_merchant_chart_table"] = _build_merchant_chart_table()
	_protos["rx_court_inlaid_low_table"] = _build_court_inlaid_low_table()
	_protos["rx_walnut_folding_screen"] = _build_walnut_folding_screen()
	_protos["rx_silk_floor_cushions"] = _build_silk_floor_cushions()
	_protos["rx_humble_bed_pallet"] = _build_humble_bed_pallet()
	_protos["rx_walnut_shop_counter"] = _build_walnut_shop_counter()
	_protos["rx_walnut_dining_table"] = _build_walnut_dining_table()
	_protos["rx_coopered_mash_tun"] = _build_coopered_mash_tun()
	_protos["rx_bunk_partition"] = _build_bunk_partition()
	_protos["rx_canopy_bed_drapes"] = _build_canopy_bed_drapes()
	_protos["rx_music_instruments_set"] = _build_music_instruments_set()

	# 5. Loom Silk Overlays & Trade Tabletop Kits
	_protos["rx_loom_silk_crimson"] = _build_loom_silk_overlay(_mats["silk_crimson"])
	_protos["rx_loom_silk_gold"] = _build_loom_silk_overlay(_mats["silk_gold"])
	_protos["rx_loom_silk_azure"] = _build_loom_silk_overlay(_mats["silk_azure"])
	_protos["rx_counter_draped_silk"] = _build_counter_draped_silk()
	_protos["rx_assay_ledger_top"] = _build_assay_ledger_top()
	_protos["rx_smith_tools_ingots_top"] = _build_smith_tools_ingots_top()
	_protos["rx_top_spice_scales"] = _build_top_spice_scales()
	_protos["rx_top_scribe_parchment"] = _build_top_scribe_parchment()
	_protos["rx_top_mapmaker_chart"] = _build_top_mapmaker_chart()
	_protos["rx_top_flatbread_baskets"] = _build_top_flatbread_baskets()
	_protos["rx_top_roast_fish"] = _build_top_roast_fish()
	_protos["rx_top_brass_oil_lamp"] = _build_top_brass_oil_lamp()
	_protos["rx_bottling_bench_top"] = _build_bottling_bench_top()
	_protos["rx_lantern_glow_core"] = _build_lantern_glow_core()

	_mutex.unlock()


static func _solid_mat(col: Color, rough := 0.75, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m


static func _art_or_pattern_mat(hlp: RefCounted, art_dir_res: String, fallback_fam: String, fallback_col: Color) -> StandardMaterial3D:
	var gdir := ProjectSettings.globalize_path(art_dir_res)
	var map_p := gdir + "/map.webp"
	if FileAccess.file_exists(map_p):
		var img := Image.load_from_file(map_p)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			var sm := StandardMaterial3D.new()
			sm.albedo_texture = ImageTexture.create_from_image(img)
			sm.roughness = 0.56
			sm.cull_mode = BaseMaterial3D.CULL_DISABLED
			return sm
	var pm: StandardMaterial3D = hlp.make_uv_material(fallback_fam, Vector2(1.4, 1.4), fallback_col)
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return pm


# ------------------------------------------------------------------------------------------------- Low-Level Geometry Primitives
static func _new_st() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _commit_parts(pairs: Array) -> Array:
	var out: Array = []
	for pr: Array in pairs:
		var st: SurfaceTool = pr[0]
		st.generate_normals()
		var am := st.commit()
		if am != null and am.get_surface_count() > 0:
			out.append([am, pr[1]])
	return out


static func _q(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, want_n: Vector3, uv_s := Vector2.ONE) -> void:
	var uvs := [Vector2(0, uv_s.y), Vector2(uv_s.x, uv_s.y), Vector2(uv_s.x, 0), Vector2(0, 0)]
	var pts := [a, b, c, d]
	var flip := (b - a).cross(c - a).dot(want_n) > 0.0
	var idx := [0, 2, 1, 0, 3, 2] if flip else [0, 1, 2, 0, 2, 3]
	for k: int in idx:
		st.set_uv(uvs[k])
		st.add_vertex(pts[k])


static func _q_planar_xz(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, want_n: Vector3, uv_mul := 3.6) -> void:
	var pts := [a, b, c, d]
	var flip := (b - a).cross(c - a).dot(want_n) > 0.0
	var idx := [0, 2, 1, 0, 3, 2] if flip else [0, 1, 2, 0, 2, 3]
	for k: int in idx:
		var p: Vector3 = pts[k]
		st.set_uv(Vector2(p.x * uv_mul + 0.5, p.z * uv_mul + 0.5))
		st.add_vertex(p)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, want_n: Vector3, uva := Vector2(0.5, 0.5), uvb := Vector2(1, 0.5), uvc := Vector2(0, 0.5)) -> void:
	if (b - a).cross(c - a).dot(want_n) > 0.0:
		st.set_uv(uva); st.add_vertex(a)
		st.set_uv(uvc); st.add_vertex(c)
		st.set_uv(uvb); st.add_vertex(b)
	else:
		st.set_uv(uva); st.add_vertex(a)
		st.set_uv(uvb); st.add_vertex(b)
		st.set_uv(uvc); st.add_vertex(c)


static func _box(st: SurfaceTool, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, uv_m := 1.0) -> void:
	var sx := (x1 - x0) * uv_m
	var sy := (y1 - y0) * uv_m
	var sz := (z1 - z0) * uv_m
	_q(st, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), Vector3.UP, Vector2(sx, sz))
	_q(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y0, z0), Vector3(x0, y0, z0), Vector3.DOWN, Vector2(sx, sz))
	_q(st, Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), Vector3(x1, y1, z0), Vector3.RIGHT, Vector2(sz, sy))
	_q(st, Vector3(x0, y0, z1), Vector3(x0, y0, z0), Vector3(x0, y1, z0), Vector3(x0, y1, z1), Vector3.LEFT, Vector2(sz, sy))
	_q(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), Vector3(x0, y1, z0), Vector3.FORWARD, Vector2(sx, sy))
	_q(st, Vector3(x1, y0, z1), Vector3(x0, y0, z1), Vector3(x0, y1, z1), Vector3(x1, y1, z1), Vector3.BACK, Vector2(sx, sy))


static func _frustum_y(st: SurfaceTool, center: Vector3, r0: float, r1: float, y0: float, y1: float, segs := 14, cap_top := true, cap_bot := false) -> void:
	for i in range(segs):
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var a0 := TAU * u0
		var a1 := TAU * u1
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)
		var out_n := Vector3((c0 + c1) * 0.5, 0.0, (s0 + s1) * 0.5).normalized()
		var p00 := center + Vector3(c0 * r0, y0, s0 * r0)
		var p10 := center + Vector3(c1 * r0, y0, s1 * r0)
		var p11 := center + Vector3(c1 * r1, y1, s1 * r1)
		var p01 := center + Vector3(c0 * r1, y1, s0 * r1)
		_q(st, p00, p10, p11, p01, out_n, Vector2(1.0 / float(segs), absf(y1 - y0)))
		if cap_top and r1 > 0.002:
			_tri(st, center + Vector3(0.0, y1, 0.0), p01, p11, Vector3.UP, Vector2(0.5, 0.5), Vector2(0.5 + 0.5 * c0, 0.5 + 0.5 * s0), Vector2(0.5 + 0.5 * c1, 0.5 + 0.5 * s1))
		if cap_bot and r0 > 0.002:
			_tri(st, center + Vector3(0.0, y0, 0.0), p10, p00, Vector3.DOWN, Vector2(0.5, 0.5), Vector2(0.5 + 0.5 * c1, 0.5 + 0.5 * s1), Vector2(0.5 + 0.5 * c0, 0.5 + 0.5 * s0))


static func _cyl_x(st: SurfaceTool, center: Vector3, radius: float, half_len: float, segs := 12) -> void:
	var x0 := center.x - half_len
	var x1 := center.x + half_len
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var am := (a0 + a1) * 0.5
		var out_n := Vector3(0.0, cos(am), sin(am))
		var y0 := center.y + cos(a0) * radius; var z0 := center.z + sin(a0) * radius
		var y1 := center.y + cos(a1) * radius; var z1 := center.z + sin(a1) * radius
		_q(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1), out_n, Vector2(half_len * 2.0, 0.25))
		_tri(st, Vector3(x1, center.y, center.z), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3.RIGHT)
		_tri(st, Vector3(x0, center.y, center.z), Vector3(x0, y1, z1), Vector3(x0, y0, z0), Vector3.LEFT)


static func _tube_between(st: SurfaceTool, p0: Vector3, p1: Vector3, r0: float, r1: float, segs := 10) -> void:
	var dir := (p1 - p0)
	var length := dir.length()
	if length < 0.005:
		return
	var axis := dir / length
	var up_ref := Vector3.UP if absf(axis.y) < 0.92 else Vector3.RIGHT
	var u := axis.cross(up_ref).normalized()
	var v := axis.cross(u).normalized()
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var d0 := u * cos(a0) + v * sin(a0)
		var d1 := u * cos(a1) + v * sin(a1)
		var out_n := (d0 + d1).normalized()
		_q(st, p0 + d0 * r0, p1 + d0 * r1, p1 + d1 * r1, p0 + d1 * r0, out_n, Vector2(length, 0.2))


static func _taper_hood(st: SurfaceTool, hx0: float, hz0: float, hx1: float, hz1: float, tx0: float, tz0: float, tx1: float, tz1: float, y0: float, y1: float, uv_v_mul := 1.0) -> void:
	var dy := (y1 - y0) * uv_v_mul
	_q(st, Vector3(hx0, y0, hz1), Vector3(hx1, y0, hz1), Vector3(tx1, y1, tz1), Vector3(tx0, y1, tz1), Vector3.BACK, Vector2(hx1 - hx0, dy))
	_q(st, Vector3(hx1, y0, hz0), Vector3(hx0, y0, hz0), Vector3(tx0, y1, tz0), Vector3(tx1, y1, tz0), Vector3.FORWARD, Vector2(hx1 - hx0, dy))
	_q(st, Vector3(hx0, y0, hz0), Vector3(hx0, y0, hz1), Vector3(tx0, y1, tz1), Vector3(tx0, y1, tz0), Vector3.LEFT, Vector2(hz1 - hz0, dy))
	_q(st, Vector3(hx1, y0, hz1), Vector3(hx1, y0, hz0), Vector3(tx1, y1, tz0), Vector3(tx1, y1, tz1), Vector3.RIGHT, Vector2(hz1 - hz0, dy))


# ------------------------------------------------------------------------------------------------- 1. Carpets & Wall Tapestries
static func _build_reed_mat_proto(w: float, d: float, reed_mat: Material) -> Array:
	var st_r := _new_st()
	var st_b := _new_st()
	var hw := w * 0.5
	var hd := d * 0.5
	var h := 0.012
	_q(st_r, Vector3(-hw, h, -hd), Vector3(hw, h, -hd), Vector3(hw, h, hd), Vector3(-hw, h, hd), Vector3.UP, Vector2.ONE)
	_box(st_b, -hw - 0.02, 0.001, -hd - 0.02, hw + 0.02, h - 0.001, hd + 0.02, 1.5)
	return _commit_parts([[st_r, reed_mat], [st_b, _mats["rough_pine"]]])


static func _build_carpet_proto(w: float, d: float, rug_mat: Material) -> Array:
	var st_r := _new_st()
	var st_f := _new_st()
	var hw := w * 0.5
	var hd := d * 0.5
	var h := 0.016
	_q(st_r, Vector3(-hw, h, -hd), Vector3(hw, h, -hd), Vector3(hw, h, hd), Vector3(-hw, h, hd), Vector3.UP, Vector2.ONE)
	_box(st_r, -hw, 0.001, -hd, hw, h - 0.001, hd, 1.0)
	_box(st_f, -hw, 0.002, -hd - 0.06, hw, 0.009, -hd, 2.0)
	_box(st_f, -hw, 0.002, hd, hw, 0.009, hd + 0.06, 2.0)
	return _commit_parts([[st_r, rug_mat], [st_f, _mats["fringe"]]])


static func _build_hanging_proto(w: float, h: float, tap_mat: Material) -> Array:
	var st_t := _new_st()
	var st_w := _new_st()
	var st_b := _new_st()
	var hw := w * 0.5
	_cyl_x(st_w, Vector3(0.0, h - 0.04, 0.02), 0.026, hw + 0.10, 10)
	_frustum_y(st_b, Vector3(-hw - 0.11, h - 0.04, 0.02), 0.036, 0.012, -0.02, 0.04, 8)
	_frustum_y(st_b, Vector3(hw + 0.11, h - 0.04, 0.02), 0.036, 0.012, -0.02, 0.04, 8)
	_q(st_t, Vector3(-hw, 0.08, 0.022), Vector3(hw, 0.08, 0.022), Vector3(hw, h - 0.05, 0.022), Vector3(-hw, h - 0.05, 0.022), Vector3.BACK, Vector2.ONE)
	_box(st_b, -hw, 0.02, 0.016, hw, 0.08, 0.028, 2.0)
	return _commit_parts([[st_t, tap_mat], [st_w, _mats["walnut"]], [st_b, _mats["brass"]]])


static func _build_framed_chart_proto(w: float, h: float, chart_mat: Material) -> Array:
	var st_c := _new_st()
	var st_w := _new_st()
	var hw := w * 0.5
	var fr := 0.055
	_box(st_w, -hw - fr, 0.0, 0.0, hw + fr, fr, 0.036)
	_box(st_w, -hw - fr, h - fr, 0.0, hw + fr, h, 0.036)
	_box(st_w, -hw - fr, fr, 0.0, -hw, h - fr, 0.036)
	_box(st_w, hw, fr, 0.0, hw + fr, h - fr, 0.036)
	_q(st_c, Vector3(-hw, fr, 0.024), Vector3(hw, fr, 0.024), Vector3(hw, h - fr, 0.024), Vector3(-hw, h - fr, 0.024), Vector3.BACK, Vector2.ONE)
	return _commit_parts([[st_c, chart_mat], [st_w, _mats["walnut"]]])


# ------------------------------------------------------------------------------------------------- 2. Class-Tiered Hearths, Stoves, Ovens, Forges & Ceiling Flues
static func _build_flue(w: float, d: float, body_mat: Material, trim_mat: Material, uv_v_mul := 1.8) -> Array:
	var st_m := _new_st()
	var st_t := _new_st()
	var hw := w * 0.5
	var hd := d * 0.5
	_box(st_t, -hw * 1.04, 0.0, -hd * 1.02, hw * 1.04, 0.05, hd * 1.04)
	_taper_hood(st_m, -hw, -hd, hw, hd, -hw * 0.80, -hd, hw * 0.80, hd * 0.76, 0.04, 1.0, uv_v_mul)
	_box(st_t, -hw * 0.86, 0.94, -hd - 0.02, hw * 0.86, 1.02, hd * 0.82)
	return _commit_parts([[st_m, body_mat], [st_t, trim_mat]])


static func _build_flue_hearth_flush() -> Array:
	var st_m := _new_st()
	var st_w := _new_st()
	_box(st_w, -0.40, -0.02, -0.46, 0.40, 0.04, 0.16)
	_taper_hood(st_m, -0.37, -0.45, 0.37, 0.13, -0.31, -0.45, 0.31, 0.07, 0.03, 1.0, 1.8)
	_box(st_w, -0.34, 0.94, -0.46, 0.34, 1.02, 0.10)
	return _commit_parts([[st_m, _mats["whitewash"]], [st_w, _mats["walnut"]]])


static func _smooth_cone_y(st: SurfaceTool, c: Vector3, r0: float, r1: float, y0: float, y1: float, segs: int) -> void:
	var slope_y := (r0 - r1) / maxf(0.01, y1 - y0)
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var u0 := float(i) / float(segs)
		var u1 := float(i + 1) / float(segs)
		var n0 := Vector3(cos(a0), slope_y, sin(a0)).normalized()
		var n1 := Vector3(cos(a1), slope_y, sin(a1)).normalized()
		var p00 := c + Vector3(cos(a0) * r0, y0, sin(a0) * r0)
		var p10 := c + Vector3(cos(a1) * r0, y0, sin(a1) * r0)
		var p11 := c + Vector3(cos(a1) * r1, y1, sin(a1) * r1)
		var p01 := c + Vector3(cos(a0) * r1, y1, sin(a0) * r1)
		for vtx: Array in [
			[p00, n0, Vector2(u0, 1.0)], [p01, n0, Vector2(u0, 0.0)], [p11, n1, Vector2(u1, 0.0)],
			[p00, n0, Vector2(u0, 1.0)], [p11, n1, Vector2(u1, 0.0)], [p10, n1, Vector2(u1, 1.0)],
		]:
			st.set_normal(vtx[1] as Vector3)
			st.set_uv(vtx[2] as Vector2)
			st.add_vertex(vtx[0] as Vector3)


static func _build_flue_copper_hood() -> Array:
	var st_c := _new_st()
	var st_b := _new_st()
	_smooth_cone_y(st_b, Vector3(0.0, 0.0, -0.04), 0.42, 0.40, 0.0, 0.05, 32)
	_smooth_cone_y(st_c, Vector3(0.0, 0.05, -0.04), 0.40, 0.18, 0.0, 0.34, 32)
	_smooth_cone_y(st_b, Vector3(0.0, 0.39, -0.04), 0.19, 0.19, 0.0, 0.04, 32)
	_smooth_cone_y(st_c, Vector3(0.0, 0.43, -0.04), 0.17, 0.16, 0.0, 0.57, 32)
	_smooth_cone_y(st_b, Vector3(0.0, 0.95, -0.04), 0.20, 0.20, 0.0, 0.06, 32)
	var am_c := st_c.commit()
	var am_b := st_b.commit()
	return [[am_c, _mats["flue_warm_copper"]], [am_b, _mats["brass"]]]


static func _build_flue_copper_pipe() -> Array:
	var st_p := _new_st()
	var st_i := _new_st()
	_frustum_y(st_i, Vector3.ZERO, 0.15, 0.13, 0.0, 0.05, 14)
	_frustum_y(st_p, Vector3.ZERO, 0.12, 0.11, 0.04, 0.96, 14)
	for ry_b: float in [0.32, 0.64, 0.95]:
		_frustum_y(st_i, Vector3(0.0, ry_b, 0.0), 0.13, 0.13, 0.0, 0.035, 14)
	return _commit_parts([[st_p, _mats["patina_copper"]], [st_i, _mats["iron"]]])


static func _build_hearth_poor() -> Array:
	var st_p := _new_st()
	var st_s := _new_st()
	var st_i := _new_st()
	var st_e := _new_st()
	var st_ch := _new_st()
	var st_w := _new_st()
	_box(st_s, -0.68, 0.0, -0.44, 0.68, 0.20, 0.44)
	_box(st_p, -0.66, 0.20, -0.44, 0.66, 1.06, -0.26)
	_box(st_p, -0.66, 0.20, -0.26, -0.32, 1.06, 0.32)
	_box(st_p, 0.26, 0.20, -0.26, 0.36, 1.06, 0.32)
	_box(st_p, 0.58, 0.20, -0.26, 0.66, 1.06, 0.32)
	_box(st_w, -0.70, 1.04, -0.44, 0.70, 1.13, 0.38)
	_taper_hood(st_p, -0.66, -0.44, 0.66, 0.34, -0.36, -0.44, 0.36, 0.14, 1.13, 1.88)
	# Textured 3D charred-log & broken glowing coal bed (ZERO flat yellow frustum!)
	_frustum_y(st_ch, Vector3(-0.03, 0.20, 0.02), 0.25, 0.20, 0.0, 0.055, 10)
	for c_off: Vector3 in [Vector3(-0.11, 0.23, 0.06), Vector3(0.06, 0.23, 0.05), Vector3(-0.02, 0.24, -0.05), Vector3(-0.05, 0.25, 0.11)]:
		_frustum_y(st_e, c_off, 0.085, 0.045, 0.0, 0.055, 7)
	_cyl_x(st_ch, Vector3(-0.03, 0.26, 0.07), 0.044, 0.18, 8)
	_cyl_x(st_w, Vector3(-0.02, 0.25, -0.04), 0.040, 0.16, 8)
	for ly: float in [0.26, 0.36, 0.46]:
		for lx: float in [0.42, 0.52]:
			_frustum_y(st_w, Vector3(lx, ly, 0.02), 0.042, 0.042, -0.04, 0.04, 7)
			_box(st_w, lx - 0.038, ly - 0.035, -0.20, lx + 0.038, ly + 0.035, 0.24)
	_box(st_i, -0.20, 0.20, -0.14, 0.14, 0.38, -0.10)
	_frustum_y(st_i, Vector3(-0.03, 0.36, 0.02), 0.14, 0.18, 0.0, 0.15, 12)
	_frustum_y(st_i, Vector3(-0.03, 0.51, 0.02), 0.18, 0.15, 0.0, 0.08, 12)
	return _commit_parts([[st_p, _mats["whitewash"]], [st_s, _mats["stone_hearth"]], [st_i, _mats["iron"]], [st_e, _mats["embers"]], [st_ch, _mats["charcoal"]], [st_w, _mats["walnut"]]])


static func _build_hearth_mid() -> Array:
	var st_b := _new_st()
	var st_p := _new_st()
	var st_i := _new_st()
	var st_c := _new_st()
	var st_e := _new_st()
	var st_w := _new_st()
	_box(st_b, -0.76, 0.0, -0.46, 0.76, 0.22, 0.46)
	_box(st_b, -0.72, 0.22, -0.46, 0.72, 1.16, -0.24)
	_box(st_b, -0.72, 0.22, -0.24, -0.38, 1.16, 0.34)
	_box(st_b, 0.38, 0.22, -0.24, 0.72, 1.16, 0.34)
	_box(st_w, -0.78, 1.16, -0.46, 0.78, 1.26, 0.40)
	_taper_hood(st_p, -0.70, -0.46, 0.70, 0.36, -0.38, -0.46, 0.38, 0.12, 1.26, 2.02)
	_frustum_y(st_e, Vector3(0.0, 0.22, 0.02), 0.28, 0.19, 0.0, 0.12, 10)
	_box(st_i, -0.34, 0.22, 0.18, 0.34, 0.34, 0.22)
	_frustum_y(st_c, Vector3(0.16, 0.36, 0.02), 0.11, 0.14, 0.0, 0.14, 12)
	_frustum_y(st_c, Vector3(0.16, 0.50, 0.02), 0.14, 0.08, 0.0, 0.08, 12)
	return _commit_parts([[st_b, _mats["ochre_brick"]], [st_p, _mats["whitewash"]], [st_i, _mats["iron"]], [st_c, _mats["copper"]], [st_e, _mats["embers"]], [st_w, _mats["walnut"]]])


static func _build_hearth_tavern() -> Array:
	var st_s := _new_st()
	var st_b := _new_st()
	var st_i := _new_st()
	var st_c := _new_st()
	var st_e := _new_st()
	var st_w := _new_st()
	_box(st_s, -0.98, 0.0, -0.50, 0.98, 0.24, 0.50)
	_box(st_s, -0.94, 0.24, -0.50, 0.94, 1.32, -0.24)
	_box(st_s, -0.94, 0.24, -0.24, -0.56, 1.32, 0.38)
	_box(st_s, 0.56, 0.24, -0.24, 0.94, 1.32, 0.38)
	_box(st_w, -1.00, 1.32, -0.50, 1.00, 1.44, 0.44)
	_taper_hood(st_b, -0.92, -0.50, 0.92, 0.40, -0.42, -0.50, 0.42, 0.14, 1.44, 2.18)
	_frustum_y(st_e, Vector3(0.0, 0.24, 0.04), 0.44, 0.32, 0.0, 0.16, 12)
	_cyl_x(st_w, Vector3(0.0, 0.34, 0.08), 0.065, 0.36, 8)
	_box(st_i, -0.52, 0.98, -0.02, 0.52, 1.03, 0.03)
	_box(st_i, -0.02, 0.68, -0.01, 0.02, 1.00, 0.02)
	_frustum_y(st_c, Vector3(0.0, 0.42, 0.02), 0.19, 0.25, 0.0, 0.20, 14)
	_frustum_y(st_c, Vector3(0.0, 0.62, 0.02), 0.25, 0.21, 0.0, 0.08, 14)
	return _commit_parts([[st_s, _mats["stone_hearth"]], [st_b, _mats["ochre_brick"]], [st_i, _mats["iron"]], [st_c, _mats["copper"]], [st_e, _mats["embers"]], [st_w, _mats["walnut"]]])


static func _build_stove_kashi_rich() -> Array:
	var st_k := _new_st()
	var st_b := _new_st()
	var st_s := _new_st()
	var st_e := _new_st()
	_box(st_s, -0.64, 0.0, -0.46, 0.64, 0.20, 0.46)
	_box(st_k, -0.58, 0.20, -0.44, 0.58, 1.24, 0.40)
	_box(st_b, -0.62, 1.24, -0.45, 0.62, 1.31, 0.43)
	_box(st_k, -0.46, 1.31, -0.44, 0.46, 2.04, 0.30)
	_box(st_b, -0.50, 2.04, -0.45, 0.50, 2.12, 0.33)
	_frustum_y(st_b, Vector3(0.0, 2.12, -0.06), 0.24, 0.08, 0.0, 0.14, 12)
	_box(st_b, -0.26, 0.34, 0.39, 0.26, 0.78, 0.43)
	_box(st_e, -0.19, 0.39, 0.41, 0.19, 0.70, 0.44)
	return _commit_parts([[st_k, _mats["kashi_stove"]], [st_b, _mats["brass"]], [st_s, _mats["stone_hearth"]], [st_e, _mats["embers"]]])


# ------------------------------------------------------------------------------------------------- 3. Hero Grand Copper Samovar & Raised Tapchan Dais
static func _build_hero_grand_samovar() -> Array:
	var st_w := _new_st()
	var st_k := _new_st()
	var st_c := _new_st()
	var st_b := _new_st()
	var st_p := _new_st()
	var st_cp := _new_st()
	var st_e := _new_st()

	_box(st_w, -1.17, 0.0, -0.44, 1.17, 0.12, 0.44)
	_box(st_w, -1.14, 0.12, -0.41, 1.14, 0.86, 0.41)
	_box(st_w, -1.20, 0.86, -0.46, 1.20, 0.94, 0.46)
	for px: float in [-0.74, 0.0, 0.74]:
		_box(st_k, px - 0.30, 0.22, 0.40, px + 0.30, 0.78, 0.425)

	_box(st_c, -0.38, 0.94, -0.26, 0.38, 0.97, 0.34)
	var base := Vector3(0.0, 0.97, 0.0)
	_frustum_y(st_b, base, 0.24, 0.18, 0.0, 0.10, 16)
	_frustum_y(st_b, base, 0.18, 0.13, 0.10, 0.20, 16)
	_frustum_y(st_e, base, 0.13, 0.14, 0.20, 0.27, 14)
	_frustum_y(st_c, base, 0.14, 0.30, 0.27, 0.44, 18)
	_frustum_y(st_c, base, 0.30, 0.34, 0.44, 0.64, 18)
	_frustum_y(st_c, base, 0.34, 0.25, 0.64, 0.80, 18)
	_frustum_y(st_b, base, 0.25, 0.28, 0.80, 0.86, 18)
	for sgn: float in [-1.0, 1.0]:
		_tube_between(st_b, base + Vector3(sgn * 0.32, 0.56, 0.0), base + Vector3(sgn * 0.45, 0.66, 0.0), 0.022, 0.022, 8)
		_tube_between(st_b, base + Vector3(sgn * 0.45, 0.66, 0.0), base + Vector3(sgn * 0.28, 0.78, 0.0), 0.022, 0.018, 8)
		_tube_between(st_b, base + Vector3(sgn * 0.11, 0.36, 0.24), base + Vector3(sgn * 0.11, 0.34, 0.36), 0.020, 0.016, 8)
		_tube_between(st_b, base + Vector3(sgn * 0.11, 0.34, 0.36), base + Vector3(sgn * 0.11, 0.27, 0.37), 0.015, 0.012, 8)
	_frustum_y(st_b, base, 0.13, 0.15, 0.86, 0.98, 14)
	_frustum_y(st_cp, base, 0.08, 0.13, 0.98, 1.08, 14)
	_frustum_y(st_cp, base, 0.13, 0.05, 1.08, 1.16, 14)
	_tube_between(st_cp, base + Vector3(0.10, 1.04, 0.0), base + Vector3(0.20, 1.13, 0.0), 0.018, 0.010, 8)

	for cx_c: float in [-0.88, -0.68]:
		_frustum_y(st_b, Vector3(cx_c, 0.94, -0.10), 0.09, 0.10, 0.0, 0.22, 12)
		_frustum_y(st_c, Vector3(cx_c, 1.16, -0.10), 0.08, 0.03, 0.0, 0.06, 12)
	for bx_p: float in [0.54, 0.70, 0.86, 1.02]:
		for bz_p: float in [-0.14, 0.12]:
			_frustum_y(st_p, Vector3(bx_p, 0.94, bz_p), 0.032, 0.062, 0.0, 0.055, 10)
			_frustum_y(st_cp, Vector3(bx_p, 0.995, bz_p), 0.062, 0.064, 0.0, 0.015, 10)

	return _commit_parts([
		[st_w, _mats["walnut"]], [st_k, _mats["kashi_stove"]], [st_c, _mats["copper"]],
		[st_b, _mats["brass"]], [st_p, _mats["porcelain"]], [st_cp, _mats["cobalt_porc"]], [st_e, _mats["embers"]],
	])


static func _build_tapchan_dais() -> Array:
	var st_w := _new_st()
	var hw := 1.30
	var hd := 0.91
	var top_y := 0.34
	for lx: float in [-hw + 0.08, 0.0, hw - 0.08]:
		for lz: float in [-hd + 0.08, hd - 0.08]:
			_box(st_w, lx - 0.055, 0.0, lz - 0.055, lx + 0.055, top_y, lz + 0.055)
	_box(st_w, -hw, top_y - 0.08, -hd, hw, top_y, hd)
	var rail_y := top_y + 0.24
	for cx_p: float in [-hw + 0.05, hw - 0.05]:
		for cz_p: float in [-hd + 0.05, hd - 0.05]:
			_box(st_w, cx_p - 0.04, top_y, cz_p - 0.04, cx_p + 0.04, rail_y + 0.05, cz_p + 0.04)
	_box(st_w, -hw + 0.04, rail_y - 0.03, -hd + 0.02, hw - 0.04, rail_y, -hd + 0.07)
	_box(st_w, -hw + 0.02, rail_y - 0.03, -hd + 0.04, -hw + 0.07, rail_y, hd - 0.04)
	_box(st_w, hw - 0.07, rail_y - 0.03, -hd + 0.04, hw - 0.02, rail_y, hd - 0.04)
	var sx := -hw + 0.24
	while sx <= hw - 0.20:
		_box(st_w, sx - 0.015, top_y, -hd + 0.03, sx + 0.015, rail_y - 0.03, -hd + 0.06)
		sx += 0.22
	var sz := -hd + 0.24
	while sz <= hd - 0.20:
		_box(st_w, -hw + 0.03, top_y, sz - 0.015, -hw + 0.06, rail_y - 0.03, sz + 0.015)
		_box(st_w, hw - 0.06, top_y, sz - 0.015, hw - 0.03, rail_y - 0.03, sz + 0.015)
		sz += 0.22
	return _commit_parts([[st_w, _mats["walnut"]]])


# ------------------------------------------------------------------------------------------------- 4. Textiles, Dyeworks, Stillhouse, Bakery, Spice, Smithy, Caravan & Maritime Props
static func _build_silk_rack_multi() -> Array:
	var st_w := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_b := _new_st()
	var st_e := _new_st()
	var st_p := _new_st()
	for sx: float in [-0.78, 0.78]:
		_box(st_w, sx - 0.045, 0.0, -0.24, sx + 0.045, 1.68, -0.15)
		_box(st_w, sx - 0.045, 0.0, 0.15, sx + 0.045, 1.32, 0.24)
		_box(st_w, sx - 0.04, 0.06, -0.24, sx + 0.04, 0.12, 0.24)
		_box(st_w, sx - 0.04, 0.68, -0.24, sx + 0.04, 0.74, 0.24)
		_box(st_w, sx - 0.04, 1.24, -0.24, sx + 0.04, 1.30, 0.24)
	_box(st_w, -0.82, 1.62, -0.25, 0.82, 1.70, -0.13)
	_cyl_x(st_r, Vector3(-0.36, 0.24, 0.02), 0.11, 0.34, 12)
	_cyl_x(st_g, Vector3(0.36, 0.24, 0.02), 0.11, 0.34, 12)
	_cyl_x(st_b, Vector3(-0.36, 0.86, 0.0), 0.11, 0.34, 12)
	_cyl_x(st_e, Vector3(0.36, 0.86, 0.0), 0.11, 0.34, 12)
	_cyl_x(st_p, Vector3(0.0, 1.42, -0.04), 0.115, 0.66, 12)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_r, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]],
		[st_b, _mats["silk_azure"]], [st_e, _mats["silk_emerald"]], [st_p, _mats["silk_purple"]],
	])


static func _build_dyed_silk_hang_rack() -> Array:
	var st_w := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_b := _new_st()
	var st_e := _new_st()
	var st_p := _new_st()
	for sx: float in [-0.80, 0.80]:
		_tube_between(st_w, Vector3(sx, 0.0, -0.28), Vector3(sx, 1.88, -0.04), 0.038, 0.032, 6)
		_tube_between(st_w, Vector3(sx, 0.0, 0.28), Vector3(sx, 1.88, 0.04), 0.038, 0.032, 6)
		_box(st_w, sx - 0.03, 0.42, -0.22, sx + 0.03, 0.47, 0.22)
	_cyl_x(st_w, Vector3(0.0, 1.86, 0.0), 0.038, 0.88, 8)
	_cyl_x(st_w, Vector3(0.0, 1.38, 0.10), 0.028, 0.84, 8)
	for pair: Array in [
		[st_r, st_p, -0.54, 1.85, 0.42],
		[st_g, st_r, -0.18, 1.85, 0.48],
		[st_b, st_p, 0.18, 1.85, 0.44],
		[st_e, st_b, 0.54, 1.85, 0.46],
	]:
		var st_s: SurfaceTool = pair[0]
		var st_dip: SurfaceTool = pair[1]
		var cx_s := float(pair[2])
		var ty := float(pair[3])
		var by := float(pair[4])
		_box(st_s, cx_s - 0.14, by + 0.22, -0.07, cx_s + 0.14, ty + 0.03, -0.045)
		_box(st_dip, cx_s - 0.14, by, -0.072, cx_s + 0.14, by + 0.23, -0.043)
		_box(st_s, cx_s - 0.14, by + 0.28, 0.045, cx_s + 0.14, ty + 0.03, 0.07)
		_box(st_dip, cx_s - 0.14, by + 0.06, 0.043, cx_s + 0.14, by + 0.29, 0.072)
		_box(st_s, cx_s - 0.14, ty, -0.07, cx_s + 0.14, ty + 0.04, 0.07)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_r, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]],
		[st_b, _mats["silk_azure"]], [st_e, _mats["silk_emerald"]], [st_p, _mats["silk_purple"]],
	])


static func _build_dye_vat(liq_mat: Material) -> Array:
	var st_b := _new_st()
	var st_c := _new_st()
	var st_l := _new_st()
	var st_e := _new_st()
	var st_i := _new_st()
	var st_w := _new_st()
	_frustum_y(st_b, Vector3.ZERO, 0.58, 0.54, 0.0, 0.44, 16, true, false)
	_box(st_i, -0.20, 0.04, 0.46, 0.20, 0.32, 0.56)
	_frustum_y(st_e, Vector3(0.0, 0.06, 0.48), 0.15, 0.09, 0.0, 0.14, 10)
	_frustum_y(st_c, Vector3.ZERO, 0.46, 0.56, 0.36, 0.86, 18, false, false)
	_frustum_y(st_c, Vector3.ZERO, 0.58, 0.58, 0.84, 0.90, 18, false, false)
	_frustum_y(st_l, Vector3.ZERO, 0.53, 0.53, 0.78, 0.80, 18, true, false)
	_tube_between(st_w, Vector3(-0.18, 0.48, -0.10), Vector3(0.32, 1.24, 0.18), 0.026, 0.022, 8)
	return _commit_parts([[st_b, _mats["ochre_brick"]], [st_c, _mats["copper"]], [st_l, liq_mat], [st_e, _mats["embers"]], [st_i, _mats["iron"]], [st_w, _mats["walnut"]]])


static func _build_copper_alembic_still() -> Array:
	var st_b := _new_st()
	var st_c := _new_st()
	var st_br := _new_st()
	var st_o := _new_st()
	var st_i := _new_st()
	var st_e := _new_st()
	var st_g := _new_st()

	var f_c := Vector3(-0.58, 0.0, 0.0)
	_box(st_b, -1.14, 0.0, -0.48, -0.02, 0.78, 0.48)
	_box(st_e, -0.74, 0.14, 0.45, -0.42, 0.46, 0.50)
	_frustum_y(st_c, f_c, 0.44, 0.52, 0.76, 1.24, 18)
	_frustum_y(st_c, f_c, 0.52, 0.28, 1.24, 1.54, 18)
	_frustum_y(st_br, f_c, 0.28, 0.30, 1.54, 1.62, 16)
	_frustum_y(st_c, f_c, 0.24, 0.36, 1.62, 1.88, 16)
	_frustum_y(st_c, f_c, 0.36, 0.10, 1.88, 2.18, 16)
	_tube_between(st_c, Vector3(-0.58, 2.16, 0.0), Vector3(-0.32, 2.42, 0.0), 0.09, 0.07, 10)
	_tube_between(st_c, Vector3(-0.32, 2.42, 0.0), Vector3(0.66, 1.64, 0.0), 0.07, 0.045, 10)
	_tube_between(st_c, Vector3(0.66, 1.64, 0.0), Vector3(0.66, 1.15, 0.0), 0.045, 0.04, 10)

	var w_c := Vector3(0.66, 0.0, 0.0)
	_box(st_o, 0.22, 0.0, -0.42, 1.10, 0.52, 0.42)
	_frustum_y(st_o, w_c, 0.42, 0.48, 0.52, 1.48, 16, true, false)
	_frustum_y(st_i, w_c, 0.44, 0.44, 0.68, 0.73, 16, false, false)
	_frustum_y(st_i, w_c, 0.47, 0.47, 1.24, 1.29, 16, false, false)
	_tube_between(st_br, Vector3(0.66, 0.64, 0.43), Vector3(0.66, 0.56, 0.56), 0.024, 0.016, 8)
	_frustum_y(st_g, Vector3(0.66, 0.0, 0.58), 0.14, 0.18, 0.0, 0.28, 12)
	_frustum_y(st_g, Vector3(0.66, 0.0, 0.58), 0.18, 0.04, 0.28, 0.46, 12)

	return _commit_parts([
		[st_b, _mats["ochre_brick"]], [st_c, _mats["copper"]], [st_br, _mats["brass"]],
		[st_o, _mats["oak_cask"]], [st_i, _mats["iron"]], [st_e, _mats["embers"]], [st_g, _mats["glass_green"]],
	])


static func _build_oak_cask_rack() -> Array:
	var st_w := _new_st()
	var st_o := _new_st()
	var st_i := _new_st()
	_box(st_w, -0.88, 0.0, -0.34, 0.88, 0.22, -0.22)
	_box(st_w, -0.88, 0.0, 0.22, 0.88, 0.22, 0.34)
	_box(st_w, -0.62, 0.78, -0.32, 0.62, 0.90, -0.20)
	_box(st_w, -0.62, 0.78, 0.20, 0.62, 0.90, 0.32)
	for c_pos: Vector3 in [
		Vector3(-0.58, 0.48, 0.0), Vector3(0.0, 0.48, 0.0), Vector3(0.58, 0.48, 0.0),
		Vector3(-0.30, 1.18, 0.0), Vector3(0.30, 1.18, 0.0),
	]:
		for seg in range(12):
			var a0 := TAU * float(seg) / 12.0
			var a1 := TAU * float(seg + 1) / 12.0
			var r := 0.26
			var p0 := c_pos + Vector3(cos(a0) * r, sin(a0) * r, -0.38)
			var p1 := c_pos + Vector3(cos(a0) * r, sin(a0) * r, 0.38)
			var p2 := c_pos + Vector3(cos(a1) * r, sin(a1) * r, 0.38)
			var p3 := c_pos + Vector3(cos(a1) * r, sin(a1) * r, -0.38)
			var out_b := Vector3(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), 0.0)
			_q(st_o, p0, p1, p2, p3, out_b)
			_tri(st_o, c_pos + Vector3(0, 0, 0.38), p1, p2, Vector3.BACK)
			_tri(st_o, c_pos + Vector3(0, 0, -0.38), p3, p0, Vector3.FORWARD)
			for hz: float in [-0.28, -0.10, 0.10, 0.28]:
				var rh := r + 0.008
				var hp0 := c_pos + Vector3(cos(a0) * rh, sin(a0) * rh, hz - 0.022)
				var hp1 := c_pos + Vector3(cos(a0) * rh, sin(a0) * rh, hz + 0.022)
				var hp2 := c_pos + Vector3(cos(a1) * rh, sin(a1) * rh, hz + 0.022)
				var hp3 := c_pos + Vector3(cos(a1) * rh, sin(a1) * rh, hz - 0.022)
				_q(st_i, hp0, hp1, hp2, hp3, out_b)
		_box(st_i, c_pos.x - 0.03, c_pos.y - 0.03, 0.37, c_pos.x + 0.03, c_pos.y + 0.03, 0.44)
	return _commit_parts([[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_i, _mats["iron"]]])


static func _add_obi_non_loaf(st_bc: SurfaceTool, st_bi: SurfaceTool, c: Vector3, r: float) -> void:
	_frustum_y(st_bc, c, r * 0.86, r, 0.0, 0.014, 14, false, true)
	_frustum_y(st_bc, c, r, r * 0.88, 0.014, 0.030, 14, false, false)
	_frustum_y(st_bc, c, r * 0.88, r * 0.52, 0.030, 0.036, 14, false, false)
	_frustum_y(st_bi, c, r * 0.52, r * 0.48, 0.020, 0.025, 12, true, false)


static func _build_flatbread_display_rack() -> Array:
	var st_w := _new_st()
	var st_wk := _new_st()
	var st_bc := _new_st()
	var st_bi := _new_st()
	for sx: float in [-0.76, 0.76]:
		_box(st_w, sx - 0.04, 0.0, -0.36, sx + 0.04, 1.08, -0.28)
		_box(st_w, sx - 0.04, 0.0, 0.28, sx + 0.04, 0.76, 0.36)
		_tube_between(st_w, Vector3(sx, 1.04, -0.32), Vector3(sx, 0.74, 0.34), 0.035, 0.035, 6)
		_tube_between(st_w, Vector3(sx, 0.52, -0.32), Vector3(sx, 0.38, 0.34), 0.032, 0.032, 6)
	_box(st_wk, -0.74, 0.74, -0.28, 0.74, 0.80, 0.30)
	_box(st_wk, -0.74, 0.38, -0.26, 0.74, 0.43, 0.28)
	var j_idx := 0
	for row_y_z: Array in [[0.805, -0.11], [0.805, 0.13], [0.435, 0.02]]:
		var by := float(row_y_z[0])
		var bz := float(row_y_z[1])
		for bx: float in [-0.52, -0.26, 0.0, 0.26, 0.52]:
			var jx := sin(float(j_idx) * 1.9) * 0.018
			var jz := cos(float(j_idx) * 2.3) * 0.015
			_add_obi_non_loaf(st_bc, st_bi, Vector3(bx + jx, by, bz + jz), 0.118)
			if (j_idx % 2) == 0:
				_add_obi_non_loaf(st_bc, st_bi, Vector3(bx - jx * 0.7, by + 0.033, bz - jz * 0.6), 0.112)
			j_idx += 1
	return _commit_parts([[st_w, _mats["walnut"]], [st_wk, _mats["wicker"]], [st_bc, _mats["bread_crust"]], [st_bi, _mats["bread_center"]]])


static func _build_flour_sacks_trough() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	var st_d := _new_st()
	for lx: float in [-0.72, 0.12]:
		for lz: float in [-0.32, 0.32]:
			_box(st_w, lx - 0.04, 0.0, lz - 0.04, lx + 0.04, 0.72, lz + 0.04)
	_box(st_w, -0.76, 0.70, -0.36, 0.16, 0.78, 0.36)
	_box(st_w, -0.76, 0.78, -0.36, 0.16, 0.86, -0.31)
	_box(st_w, -0.76, 0.78, 0.31, 0.16, 0.86, 0.36)
	for dx: float in [-0.54, -0.30, -0.06]:
		_frustum_y(st_d, Vector3(dx, 0.78, 0.0), 0.095, 0.075, 0.0, 0.065, 10)
	for sp: Vector3 in [Vector3(0.46, 0.0, -0.14), Vector3(0.56, 0.0, 0.18), Vector3(0.32, 0.0, 0.16)]:
		_frustum_y(st_b, sp, 0.19, 0.22, 0.0, 0.34, 10)
		_frustum_y(st_b, sp, 0.22, 0.10, 0.34, 0.56, 10)
		_frustum_y(st_d, sp, 0.11, 0.11, 0.55, 0.57, 10)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["burlap"]], [st_d, _mats["dough"]]])


static func _add_spice_dome(st: SurfaceTool, sp: Vector3, r_base: float, y_start: float, h_dome: float, seed_ph: float) -> void:
	var rings := 4
	var segs := 14
	for ri in range(rings):
		var t0 := float(ri) / float(rings)
		var t1 := float(ri + 1) / float(rings)
		var ya := y_start + h_dome * pow(t0, 0.86)
		var yb := y_start + h_dome * pow(t1, 0.86)
		var ra := r_base * (1.0 - t0 * 0.92)
		var rb := maxf(0.014, r_base * (1.0 - t1 * 0.92))
		for si in range(segs):
			var a0 := TAU * float(si) / float(segs)
			var a1 := TAU * float(si + 1) / float(segs)
			var w0 := 1.0 + 0.08 * sin(a0 * 3.0 + seed_ph) + 0.05 * cos(a0 * 5.0 - seed_ph)
			var w1 := 1.0 + 0.08 * sin(a1 * 3.0 + seed_ph) + 0.05 * cos(a1 * 5.0 - seed_ph)
			var hy0 := 0.010 * sin(a0 * 4.0 + seed_ph * 1.3) * (1.0 - t0)
			var hy1 := 0.010 * sin(a1 * 4.0 + seed_ph * 1.3) * (1.0 - t1)
			var p00 := sp + Vector3(cos(a0) * ra * w0, ya + hy0, sin(a0) * ra * w0)
			var p10 := sp + Vector3(cos(a1) * ra * w1, ya + hy1, sin(a1) * ra * w1)
			var p11 := sp + Vector3(cos(a1) * rb * w1, yb + hy1 * 0.5, sin(a1) * rb * w1)
			var p01 := sp + Vector3(cos(a0) * rb * w0, yb + hy0 * 0.5, sin(a0) * rb * w0)
			var nrm := Vector3(cos((a0 + a1) * 0.5) * h_dome, r_base, sin((a0 + a1) * 0.5) * h_dome).normalized()
			_q_planar_xz(st, p00, p01, p11, p10, nrm, 3.8)


static func _build_spice_sacks_island() -> Array:
	# Authentic 6-compartment dark-walnut Silk-Road spice merchant's bin chest + open woven-jute sack, wooden scoops & Oidong tea bricks
	# (ZERO primary-RGB round cones, ZERO full-top yellow brass specular mirror!)
	var st_w := _new_st()
	var st_o := _new_st()
	var st_wk := _new_st()
	var st_l := _new_st()
	var st_br := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_c := _new_st()
	var st_t := _new_st()
	for lx: float in [-0.78, 0.28]:
		for lz: float in [-0.40, 0.40]:
			_box(st_w, lx - 0.045, 0.0, lz - 0.045, lx + 0.045, 0.44, lz + 0.045)
	_box(st_o, -0.82, 0.16, -0.44, 0.32, 0.44, 0.44)
	_box(st_w, -0.84, 0.44, -0.46, 0.34, 0.66, -0.41)
	_box(st_w, -0.84, 0.44, 0.41, 0.34, 0.58, 0.46)
	_box(st_w, -0.84, 0.44, -0.46, -0.79, 0.64, 0.46)
	_box(st_w, 0.29, 0.44, -0.46, 0.34, 0.64, 0.46)
	_box(st_w, -0.45, 0.44, -0.42, -0.41, 0.63, 0.42)
	_box(st_w, -0.07, 0.44, -0.42, -0.03, 0.63, 0.42)
	_box(st_w, -0.80, 0.44, -0.02, 0.30, 0.63, 0.02)
	var bins := [
		[Vector3(-0.62, 0.0, 0.21), st_r, 0.5],
		[Vector3(-0.24, 0.0, 0.21), st_g, 1.8],
		[Vector3(0.13, 0.0, 0.21), st_c, 3.2],
		[Vector3(-0.62, 0.0, -0.21), st_t, 4.4],
		[Vector3(-0.24, 0.0, -0.21), st_c, 2.5],
		[Vector3(0.13, 0.0, -0.21), st_r, 5.1],
	]
	for bn: Array in bins:
		var bc: Vector3 = bn[0]
		var st_b_sp: SurfaceTool = bn[1]
		var bph := float(bn[2])
		_box(st_b_sp, bc.x - 0.165, 0.44, bc.z - 0.185, bc.x + 0.165, 0.555, bc.z + 0.185, 2.8)
		_add_spice_dome(st_b_sp, bc, 0.155, 0.545, 0.068, bph)
		_tube_between(st_w, bc + Vector3(0.03, 0.58, 0.02), bc + Vector3(0.13, 0.66, 0.09), 0.020, 0.011, 6)
	var sk_p := Vector3(0.60, 0.0, 0.20)
	_frustum_y(st_wk, sk_p, 0.19, 0.23, 0.0, 0.36, 14, false, true)
	_frustum_y(st_l, sk_p, 0.245, 0.232, 0.32, 0.39, 14, false, false)
	_add_spice_dome(st_g, sk_p, 0.215, 0.355, 0.082, 1.3)
	_box(st_w, 0.40, 0.0, -0.44, 0.84, 0.28, -0.06)
	for bx_t: float in [0.51, 0.72]:
		for by_t: float in [0.28, 0.35, 0.42]:
			_box(st_c, bx_t - 0.09, by_t, -0.38, bx_t + 0.09, by_t + 0.065, -0.12, 2.2)
	_frustum_y(st_br, Vector3(0.62, 0.485, -0.24), 0.045, 0.032, 0.0, 0.05, 10)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_wk, _mats["wicker"]], [st_l, _mats["homespun_linen"]],
		[st_br, _mats["brass"]], [st_r, _mats["saffron_red"]], [st_g, _mats["turmeric_gold"]], [st_c, _mats["cacao_brown"]], [st_t, _mats["tea_green"]],
	])


static func _build_porter_bales_yoke() -> Array:
	var st_b := _new_st()
	var st_w := _new_st()
	var st_l := _new_st()
	var st_i := _new_st()
	_box(st_b, -0.54, 0.0, -0.28, 0.06, 0.48, 0.26)
	_box(st_l, -0.46, 0.48, -0.22, 0.02, 0.84, 0.20)
	for rx_b: float in [-0.38, -0.08]:
		_box(st_w, rx_b - 0.022, 0.0, -0.295, rx_b + 0.022, 0.85, 0.275)
	_box(st_i, -0.555, 0.22, -0.29, 0.075, 0.26, 0.27)
	_tube_between(st_w, Vector3(0.14, 0.0, 0.22), Vector3(0.14, 1.08, -0.20), 0.032, 0.028, 6)
	_tube_between(st_w, Vector3(0.48, 0.0, 0.22), Vector3(0.48, 1.08, -0.20), 0.032, 0.028, 6)
	for ry_f: float in [0.26, 0.56, 0.86]:
		var rz_f := lerpf(0.20, -0.16, ry_f / 1.08)
		_box(st_w, 0.10, ry_f, rz_f - 0.03, 0.52, ry_f + 0.05, rz_f + 0.03)
	_tube_between(st_w, Vector3(-0.32, 0.90, 0.02), Vector3(0.54, 1.02, -0.06), 0.034, 0.030, 8)
	_frustum_y(st_b, Vector3(0.30, 0.0, -0.04), 0.15, 0.13, 0.0, 0.20, 10)
	for bx_bt: float in [0.18, 0.34]:
		_frustum_y(st_w, Vector3(bx_bt, 0.0, 0.20), 0.052, 0.046, 0.0, 0.22, 8)
		_box(st_w, bx_bt - 0.048, 0.0, 0.16, bx_bt + 0.048, 0.075, 0.31)
	return _commit_parts([[st_b, _mats["burlap"]], [st_w, _mats["walnut"]], [st_l, _mats["homespun_wool"]], [st_i, _mats["iron"]]])


static func _build_fisher_nets_drying() -> Array:
	var st_w := _new_st()
	var st_n := _new_st()
	var st_f := _new_st()
	_cyl_x(st_w, Vector3(0.0, 1.56, 0.06), 0.032, 0.88, 8)
	_cyl_x(st_w, Vector3(0.0, 1.04, 0.08), 0.024, 0.84, 8)
	for sx: float in [-0.82, 0.82]:
		_box(st_w, sx - 0.035, 0.0, -0.10, sx + 0.035, 1.60, 0.12)
	var fx := -0.70
	while fx <= 0.70:
		_frustum_y(st_n, Vector3(fx, 1.52, 0.08), 0.04, 0.04, 0.0, 0.06, 8)
		_tube_between(st_n, Vector3(fx, 1.54, 0.08), Vector3(clampf(fx + 0.24, -0.76, 0.76), 0.28, 0.10), 0.008, 0.008, 4)
		_tube_between(st_n, Vector3(fx, 1.54, 0.08), Vector3(clampf(fx - 0.24, -0.76, 0.76), 0.28, 0.10), 0.008, 0.008, 4)
		fx += 0.18
	for tx: float in [-0.60, -0.36, -0.12, 0.12, 0.36, 0.60]:
		_frustum_y(st_f, Vector3(tx, 0.62, 0.11), 0.022, 0.058, 0.0, 0.18, 8)
		_frustum_y(st_f, Vector3(tx, 0.80, 0.11), 0.058, 0.018, 0.0, 0.20, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_n, _mats["burlap"]], [st_f, _mats["fish_silver"]]])


static func _add_fish_horiz(st: SurfaceTool, c: Vector3, len_x: float, body_r: float) -> void:
	var snout := c + Vector3(len_x * 0.5, 0.0, 0.0)
	var mid_x := c.x + len_x * 0.08
	var ped_x := c.x - len_x * 0.32
	var tail_x := c.x - len_x * 0.52
	var hy := body_r * 0.48
	var hz := body_r
	var m_t := Vector3(mid_x, c.y + hy, c.z)
	var m_b := Vector3(mid_x, c.y - hy * 0.6, c.z)
	var m_f := Vector3(mid_x, c.y, c.z + hz)
	var m_k := Vector3(mid_x, c.y, c.z - hz)
	_tri(st, snout, m_t, m_f, Vector3(0.3, 0.7, 0.7))
	_tri(st, snout, m_k, m_t, Vector3(0.3, 0.7, -0.7))
	_tri(st, snout, m_f, m_b, Vector3(0.3, -0.7, 0.7))
	_tri(st, snout, m_b, m_k, Vector3(0.3, -0.7, -0.7))
	var p_t := Vector3(ped_x, c.y + hy * 0.35, c.z)
	var p_b := Vector3(ped_x, c.y - hy * 0.25, c.z)
	var p_f := Vector3(ped_x, c.y, c.z + hz * 0.28)
	var p_k := Vector3(ped_x, c.y, c.z - hz * 0.28)
	_q(st, m_t, p_t, p_f, m_f, Vector3(0.0, 0.7, 0.7))
	_q(st, m_k, p_k, p_t, m_t, Vector3(0.0, 0.7, -0.7))
	_q(st, m_f, p_f, p_b, m_b, Vector3(0.0, -0.7, 0.7))
	_q(st, m_b, p_b, p_k, m_k, Vector3(0.0, -0.7, -0.7))
	var tf_a := Vector3(tail_x, c.y + hy * 0.15, c.z + hz * 0.85)
	var tf_b := Vector3(tail_x, c.y + hy * 0.15, c.z - hz * 0.85)
	_tri(st, Vector3(ped_x, c.y + 0.005, c.z), tf_a, tf_b, Vector3.UP)
	_tri(st, Vector3(ped_x, c.y - 0.005, c.z), tf_b, tf_a, Vector3.DOWN)


static func _build_fisher_gutting_bench() -> Array:
	var st_w := _new_st()
	var st_f := _new_st()
	var st_i := _new_st()
	var st_wk := _new_st()
	for lx: float in [-0.70, 0.70]:
		for lz: float in [-0.30, 0.30]:
			_box(st_w, lx - 0.045, 0.0, lz - 0.045, lx + 0.045, 0.76, lz + 0.045)
	_box(st_w, -0.76, 0.74, -0.36, 0.76, 0.80, 0.36)
	_frustum_y(st_wk, Vector3(-0.34, 0.0, 0.0), 0.22, 0.18, 0.0, 0.38, 10)
	_frustum_y(st_w, Vector3(0.36, 0.0, 0.0), 0.22, 0.25, 0.0, 0.34, 12)
	_add_fish_horiz(st_f, Vector3(-0.24, 0.83, -0.10), 0.44, 0.075)
	_add_fish_horiz(st_f, Vector3(-0.18, 0.83, 0.11), 0.40, 0.068)
	_box(st_i, 0.16, 0.80, -0.06, 0.34, 0.82, 0.08)
	_box(st_w, 0.34, 0.80, -0.02, 0.48, 0.83, 0.03)
	return _commit_parts([[st_w, _mats["walnut"]], [st_f, _mats["fish_silver"]], [st_i, _mats["iron"]], [st_wk, _mats["wicker"]]])


static func _build_coal_bellows_bin() -> Array:
	var st_w := _new_st()
	var st_c := _new_st()
	var st_i := _new_st()
	_box(st_w, -0.66, 0.0, -0.36, 0.16, 0.54, 0.36)
	_frustum_y(st_c, Vector3(-0.25, 0.48, 0.0), 0.34, 0.08, 0.0, 0.22, 10)
	_box(st_w, 0.24, 0.0, -0.24, 0.64, 0.36, 0.24)
	_taper_hood(st_w, 0.26, -0.22, 0.62, 0.22, 0.38, -0.06, 0.50, 0.06, 0.36, 0.76)
	_tube_between(st_i, Vector3(0.44, 0.76, 0.0), Vector3(0.44, 0.92, 0.0), 0.035, 0.020, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_c, _mats["charcoal"]], [st_i, _mats["iron"]]])


static func _build_teller_iron_grille() -> Array:
	var st_w := _new_st()
	var st_i := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.96, 0.0, -0.05, -0.86, 1.16, 0.05)
	_box(st_w, 0.86, 0.0, -0.05, 0.96, 1.16, 0.05)
	_box(st_w, -0.98, 1.08, -0.06, 0.98, 1.16, 0.06)
	_box(st_b, -0.32, 0.0, -0.04, 0.32, 0.04, 0.04)
	var gx := -0.76
	while gx <= 0.76:
		if absf(gx) > 0.28:
			_box(st_i, gx - 0.014, 0.0, -0.014, gx + 0.014, 1.08, 0.014)
		else:
			_box(st_i, gx - 0.014, 0.42, -0.014, gx + 0.014, 1.08, 0.014)
		gx += 0.14
	_box(st_i, -0.86, 0.42, -0.018, 0.86, 0.45, 0.018)
	_box(st_i, -0.86, 0.78, -0.018, 0.86, 0.81, 0.018)
	return _commit_parts([[st_w, _mats["walnut"]], [st_i, _mats["iron"]], [st_b, _mats["brass"]]])


static func _build_bunk_partition() -> Array:
	var st_w := _new_st()
	_box(st_w, -0.05, 0.0, -0.60, 0.05, 1.80, 0.60)
	_box(st_w, -0.07, 0.0, 0.52, 0.07, 1.84, 0.62)
	_box(st_w, -0.065, 1.74, -0.62, 0.065, 1.82, 0.62)
	return _commit_parts([[st_w, _mats["walnut"]]])


static func _build_canopy_bed_drapes() -> Array:
	var st_s := _new_st()
	var st_q := _new_st()
	var st_g := _new_st()
	_box(st_q, -0.78, 0.48, -0.82, 0.78, 0.58, 0.88)
	_cyl_x(st_g, Vector3(0.0, 0.64, -0.68), 0.10, 0.68, 10)
	for sx: float in [-0.75, 0.75]:
		for sz: float in [-0.84, 0.84]:
			_frustum_y(st_s, Vector3(sx, 0.48, sz), 0.10, 0.065, 0.0, 0.66, 8)
			_frustum_y(st_s, Vector3(sx, 1.14, sz), 0.065, 0.14, 0.0, 0.64, 8)
	_box(st_g, -0.80, 1.74, -0.89, 0.80, 1.84, -0.84)
	_box(st_g, -0.80, 1.74, 0.84, 0.80, 1.84, 0.89)
	_box(st_g, -0.80, 1.74, -0.89, -0.75, 1.84, 0.89)
	_box(st_g, 0.75, 1.74, -0.89, 0.80, 1.84, 0.89)
	return _commit_parts([[st_s, _mats["sheer_silk"]], [st_q, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]]])


static func _build_music_instruments_set() -> Array:
	var st_w := _new_st()
	var st_p := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.54, 0.0, -0.22, 0.54, 0.08, 0.22)
	_frustum_y(st_w, Vector3(-0.34, 0.08, 0.0), 0.10, 0.15, 0.0, 0.18, 12)
	_frustum_y(st_p, Vector3(-0.34, 0.26, 0.0), 0.15, 0.04, 0.0, 0.14, 12)
	_tube_between(st_w, Vector3(-0.34, 0.38, 0.0), Vector3(-0.26, 0.92, -0.06), 0.022, 0.018, 6)
	_tube_between(st_w, Vector3(0.02, 0.08, -0.10), Vector3(0.08, 0.88, -0.06), 0.036, 0.026, 8)
	_tube_between(st_w, Vector3(0.02, 0.12, -0.08), Vector3(0.32, 0.22, 0.06), 0.024, 0.020, 6)
	for si in range(5):
		var tf := float(si + 1) / 6.0
		_tube_between(st_b, Vector3(0.02 + 0.06 * tf, 0.18 + 0.64 * tf, -0.06), Vector3(0.04 + 0.24 * tf, 0.13 + 0.08 * tf, 0.04 * tf), 0.004, 0.004, 4)
	_cyl_x(st_p, Vector3(0.42, 0.26, 0.02), 0.18, 0.03, 14)
	_frustum_y(st_b, Vector3(0.42, 0.08, 0.02), 0.06, 0.04, 0.0, 0.04, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_p, _mats["parchment"]], [st_b, _mats["brass"]]])


# ------------------------------------------------------------------------------------------------- 5. Loom Overlays & Trade Tabletop Kits
static func _build_loom_silk_overlay(silk_mat: Material) -> Array:
	var st_s := _new_st()
	var st_w := _new_st()
	_cyl_x(st_s, Vector3(0.0, 1.08, -0.18), 0.065, 0.38, 10)
	_taper_hood(st_s, -0.36, 0.22, 0.36, 0.24, -0.36, -0.20, 0.36, -0.18, 0.68, 1.08)
	_frustum_y(st_w, Vector3(0.56, 0.0, 0.24), 0.13, 0.16, 0.0, 0.24, 10)
	_frustum_y(st_s, Vector3(0.56, 0.22, 0.24), 0.14, 0.04, 0.0, 0.10, 10)
	return _commit_parts([[st_s, silk_mat], [st_w, _mats["wicker"]]])


static func _build_counter_draped_silk() -> Array:
	var st_r := _new_st()
	var st_g := _new_st()
	var st_b := _new_st()
	var st_w := _new_st()
	_cyl_x(st_r, Vector3(-0.28, 0.095, -0.10), 0.085, 0.28, 12)
	_box(st_r, -0.54, 0.008, -0.10, 0.0, 0.028, 0.28)
	_cyl_x(st_g, Vector3(0.28, 0.080, -0.04), 0.075, 0.22, 12)
	_box(st_w, 0.06, 0.008, 0.16, 0.56, 0.025, 0.20)
	_box(st_b, 0.16, 0.009, 0.04, 0.32, 0.023, 0.10)
	return _commit_parts([[st_r, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]], [st_b, _mats["brass"]], [st_w, _mats["walnut"]]])


static func _build_assay_ledger_top() -> Array:
	var st_b := _new_st()
	var st_s := _new_st()
	var st_i := _new_st()
	var st_p := _new_st()
	var st_w := _new_st()
	_frustum_y(st_b, Vector3(-0.30, 0.0, 0.0), 0.08, 0.03, 0.0, 0.04, 10)
	_frustum_y(st_b, Vector3(-0.30, 0.04, 0.0), 0.016, 0.014, 0.0, 0.30, 8)
	_cyl_x(st_b, Vector3(-0.30, 0.33, 0.0), 0.010, 0.16, 6)
	for sx: float in [-0.45, -0.15]:
		_frustum_y(st_b, Vector3(sx, 0.12, 0.0), 0.065, 0.070, 0.0, 0.016, 10)
	for gi in range(3):
		_box(st_b, -0.06 + float(gi) * 0.06, 0.0, 0.04, -0.01 + float(gi) * 0.06, 0.032, 0.15)
	_box(st_b, -0.03, 0.032, 0.05, 0.08, 0.062, 0.14)
	for si in range(2):
		_box(st_s, -0.05 + float(si) * 0.07, 0.0, -0.14, 0.01 + float(si) * 0.07, 0.030, -0.03)
	_frustum_y(st_b, Vector3(0.14, 0.0, 0.10), 0.025, 0.025, 0.0, 0.055, 10)
	_frustum_y(st_s, Vector3(0.19, 0.0, 0.06), 0.025, 0.025, 0.0, 0.042, 10)
	_box(st_i, 0.24, 0.0, -0.18, 0.46, 0.16, -0.02)
	_box(st_b, 0.33, 0.06, -0.02, 0.37, 0.11, -0.005)
	_box(st_w, 0.18, 0.0, 0.04, 0.46, 0.018, 0.22)
	_box(st_p, 0.19, 0.018, 0.05, 0.45, 0.030, 0.21)
	return _commit_parts([[st_b, _mats["brass"]], [st_s, _mats["silver"]], [st_i, _mats["iron"]], [st_p, _mats["parchment"]], [st_w, _mats["walnut"]]])


static func _build_smith_tools_ingots_top() -> Array:
	var st_i := _new_st()
	var st_c := _new_st()
	var st_w := _new_st()
	_box(st_w, -0.44, 0.01, -0.04, -0.12, 0.04, -0.01)
	_box(st_i, -0.16, 0.0, -0.10, -0.08, 0.065, 0.05)
	_box(st_w, -0.34, 0.01, 0.10, -0.06, 0.035, 0.13)
	_box(st_i, -0.38, 0.0, 0.06, -0.31, 0.055, 0.17)
	for bi in range(3):
		_box(st_c, 0.02 + float(bi) * 0.08, 0.0, -0.14, 0.08 + float(bi) * 0.08, 0.042, 0.02)
	_box(st_c, 0.06, 0.042, -0.13, 0.20, 0.082, 0.01)
	_box(st_i, 0.04, 0.0, 0.08, 0.24, 0.040, 0.18)
	_box(st_i, 0.28, 0.005, -0.16, 0.31, 0.022, 0.18)
	_box(st_i, 0.33, 0.005, -0.16, 0.36, 0.022, 0.18)
	_box(st_i, 0.40, 0.004, -0.18, 0.46, 0.016, 0.16)
	return _commit_parts([[st_i, _mats["iron"]], [st_c, _mats["copper"]], [st_w, _mats["walnut"]]])


static func _build_top_spice_scales() -> Array:
	# Spice Factor counter kit: tall brass balance scale, 1K glazed zellige & hammered-copper tea caddies (ZERO flat white/blue cylinders!), saffron dish
	var st_b := _new_st()
	var st_cu := _new_st()
	var st_ks := _new_st()
	var st_r := _new_st()
	_frustum_y(st_b, Vector3(-0.24, 0.0, 0.0), 0.09, 0.03, 0.0, 0.04, 10)
	_frustum_y(st_b, Vector3(-0.24, 0.04, 0.0), 0.018, 0.015, 0.0, 0.34, 8)
	_cyl_x(st_b, Vector3(-0.24, 0.37, 0.0), 0.012, 0.18, 6)
	for sx: float in [-0.41, -0.07]:
		_frustum_y(st_b, Vector3(sx, 0.14, 0.0), 0.075, 0.080, 0.0, 0.018, 10)
	_frustum_y(st_r, Vector3(-0.41, 0.155, 0.0), 0.065, 0.01, 0.0, 0.045, 10)
	_frustum_y(st_ks, Vector3(0.16, 0.0, -0.06), 0.078, 0.088, 0.0, 0.18, 14)
	_frustum_y(st_b, Vector3(0.16, 0.18, -0.06), 0.072, 0.022, 0.0, 0.045, 12)
	_frustum_y(st_cu, Vector3(0.36, 0.0, 0.04), 0.074, 0.084, 0.0, 0.17, 14)
	_frustum_y(st_b, Vector3(0.36, 0.17, 0.04), 0.066, 0.020, 0.0, 0.042, 12)
	return _commit_parts([[st_b, _mats["brass"]], [st_cu, _mats["copper"]], [st_ks, _mats["kashi_stove"]], [st_r, _mats["saffron_red"]]])


static func _build_top_scribe_parchment() -> Array:
	var st_p := _new_st()
	var st_w := _new_st()
	var st_b := _new_st()
	var st_r := _new_st()
	_box(st_p, -0.24, 0.003, -0.14, 0.20, 0.012, 0.16)
	_cyl_x(st_p, Vector3(-0.24, 0.022, -0.14), 0.020, 0.01, 8)
	_box(st_w, -0.42, 0.0, -0.12, -0.26, 0.045, 0.12)
	_box(st_r, -0.41, 0.045, -0.11, -0.27, 0.085, 0.11)
	_box(st_b, -0.40, 0.085, -0.10, -0.28, 0.115, 0.10)
	_frustum_y(st_b, Vector3(0.28, 0.0, -0.06), 0.038, 0.030, 0.0, 0.055, 10)
	_tube_between(st_w, Vector3(0.28, 0.04, -0.06), Vector3(0.36, 0.18, 0.02), 0.005, 0.003, 5)
	_frustum_y(st_b, Vector3(0.34, 0.0, 0.10), 0.045, 0.016, 0.0, 0.12, 10)
	return _commit_parts([[st_p, _mats["parchment"]], [st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_r, _mats["book_oxblood"]]])


static func _build_top_mapmaker_chart() -> Array:
	var st_p := _new_st()
	var st_b := _new_st()
	_box(st_p, -0.52, 0.004, -0.32, 0.52, 0.012, 0.32)
	_cyl_x(st_p, Vector3(0.0, 0.034, -0.33), 0.030, 0.54, 10)
	_cyl_x(st_p, Vector3(0.0, 0.030, 0.33), 0.026, 0.54, 10)
	for cx_w: float in [-0.44, 0.44]:
		_frustum_y(st_b, Vector3(cx_w, 0.012, 0.24), 0.032, 0.028, 0.0, 0.028, 10)
	_tube_between(st_b, Vector3(0.18, 0.015, -0.08), Vector3(0.34, 0.018, 0.08), 0.008, 0.004, 6)
	_tube_between(st_b, Vector3(0.18, 0.015, -0.08), Vector3(0.28, 0.018, 0.14), 0.008, 0.004, 6)
	return _commit_parts([[st_p, _mats["parchment"]], [st_b, _mats["brass"]]])


static func _build_top_flatbread_baskets() -> Array:
	var st_wk := _new_st()
	var st_bc := _new_st()
	var st_bi := _new_st()
	for bx: float in [-0.28, 0.28]:
		_frustum_y(st_wk, Vector3(bx, 0.0, 0.0), 0.16, 0.22, 0.0, 0.085, 12)
		for si in range(3):
			var ly := 0.062 + float(si) * 0.033
			_add_obi_non_loaf(st_bc, st_bi, Vector3(bx + float(si - 1) * 0.022, ly, float((si % 2) * 2 - 1) * 0.014), 0.108)
	return _commit_parts([[st_wk, _mats["wicker"]], [st_bc, _mats["bread_crust"]], [st_bi, _mats["bread_center"]]])


static func _build_top_roast_fish() -> Array:
	var st_w := _new_st()
	var st_f := _new_st()
	var st_bc := _new_st()
	_box(st_w, -0.26, 0.0, -0.15, 0.12, 0.020, 0.15)
	_add_fish_horiz(st_f, Vector3(-0.07, 0.045, -0.04), 0.30, 0.052)
	_add_fish_horiz(st_f, Vector3(-0.06, 0.044, 0.06), 0.27, 0.048)
	_frustum_y(st_bc, Vector3(0.22, 0.0, 0.05), 0.088, 0.082, 0.0, 0.036, 10)
	_frustum_y(st_bc, Vector3(0.20, 0.0, -0.10), 0.055, 0.070, 0.0, 0.15, 10)
	return _commit_parts([[st_w, _mats["walnut"]], [st_f, _mats["fish_roast"]], [st_bc, _mats["bread_crust"]]])


static func _build_bottling_bench_top() -> Array:
	var st_g := _new_st()
	var st_wk := _new_st()
	var st_c := _new_st()
	for bx: float in [-0.36, -0.08, 0.22]:
		_frustum_y(st_wk, Vector3(bx, 0.0, 0.0), 0.095, 0.115, 0.0, 0.16, 12)
		_frustum_y(st_g, Vector3(bx, 0.15, 0.0), 0.11, 0.030, 0.0, 0.18, 12)
		_frustum_y(st_g, Vector3(bx, 0.33, 0.0), 0.030, 0.034, 0.0, 0.06, 10)
	_frustum_y(st_c, Vector3(0.22, 0.38, 0.0), 0.018, 0.075, 0.0, 0.08, 10)
	_frustum_y(st_wk, Vector3(0.42, 0.0, 0.06), 0.06, 0.07, 0.0, 0.10, 10)
	return _commit_parts([[st_g, _mats["glass_green"]], [st_wk, _mats["wicker"]], [st_c, _mats["copper"]]])


static func _build_lantern_glow_core() -> Array:
	var st_g := _new_st()
	_frustum_y(st_g, Vector3(0.0, 0.14, 0.0), 0.065, 0.085, 0.0, 0.18, 10, true, true)
	_frustum_y(st_g, Vector3(0.14, 0.04, 0.08), 0.050, 0.065, 0.0, 0.14, 8, true, true)
	_frustum_y(st_g, Vector3(-0.14, 0.02, -0.08), 0.050, 0.065, 0.0, 0.14, 8, true, true)
	return _commit_parts([[st_g, _mats["lantern_glow"]]])


# ------------------------------------------------------------------------------------------------- 6. Structural Ovens, Forges & Authentic Period Furniture
static func _build_tannur_bakery_oven() -> Array:
	var st_b := _new_st()
	var st_p := _new_st()
	var st_e := _new_st()
	var st_w := _new_st()
	var st_bc := _new_st()
	_box(st_b, -0.96, 0.0, -0.48, 0.96, 0.20, 0.48)
	_box(st_b, -0.94, 0.20, -0.48, -0.34, 0.76, 0.46)
	_box(st_b, 0.34, 0.20, -0.48, 0.94, 0.76, 0.46)
	_box(st_b, -0.34, 0.20, -0.48, 0.34, 0.76, -0.10)
	_box(st_b, -0.96, 0.72, -0.48, 0.96, 0.82, 0.48)
	for lx: float in [-0.18, 0.0, 0.18]:
		_box(st_w, lx - 0.05, 0.22, -0.06, lx + 0.05, 0.32, 0.38)
	_box(st_b, -0.92, 0.82, -0.48, -0.60, 1.46, 0.40)
	_box(st_b, 0.60, 0.82, -0.48, 0.92, 1.46, 0.40)
	_box(st_b, -0.60, 0.82, -0.48, 0.60, 1.46, -0.26)
	_frustum_y(st_p, Vector3(0.0, 0.82, -0.02), 0.54, 0.44, 0.0, 0.36, 14)
	_frustum_y(st_p, Vector3(0.0, 1.18, -0.02), 0.44, 0.22, 0.0, 0.26, 14)
	_frustum_y(st_e, Vector3(0.0, 0.83, 0.14), 0.34, 0.24, 0.0, 0.14, 12)
	_box(st_e, -0.26, 0.86, 0.32, 0.26, 1.12, 0.42)
	for bx_l: float in [-0.20, 0.0, 0.20]:
		_frustum_y(st_bc, Vector3(bx_l, 0.83, 0.42), 0.085, 0.080, 0.0, 0.036, 10)
	_box(st_w, -0.96, 1.44, -0.48, 0.96, 1.54, 0.44)
	_taper_hood(st_p, -0.90, -0.48, 0.90, 0.40, -0.57, -0.38, 0.57, 0.38, 1.54, 2.16)
	_tube_between(st_w, Vector3(0.84, 0.42, 0.44), Vector3(0.74, 1.86, 0.30), 0.020, 0.018, 6)
	_box(st_w, 0.75, 0.02, 0.42, 0.93, 0.44, 0.46)
	return _commit_parts([[st_b, _mats["ochre_brick"]], [st_p, _mats["whitewash"]], [st_e, _mats["embers"]], [st_w, _mats["walnut"]], [st_bc, _mats["bread_crust"]]])


static func _build_smithy_stone_forge() -> Array:
	var st_s := _new_st()
	var st_b := _new_st()
	var st_i := _new_st()
	var st_e := _new_st()
	var st_c := _new_st()
	var st_w := _new_st()
	var st_br := _new_st()
	_box(st_s, -0.94, 0.0, -0.50, 0.46, 0.84, 0.48)
	_box(st_s, -0.94, 0.84, -0.50, -0.64, 1.48, 0.38)
	_box(st_s, 0.16, 0.84, -0.50, 0.46, 1.48, 0.38)
	_box(st_s, -0.64, 0.84, -0.50, 0.16, 1.48, -0.26)
	_frustum_y(st_c, Vector3(-0.24, 0.84, 0.04), 0.38, 0.28, 0.0, 0.10, 12)
	_frustum_y(st_e, Vector3(-0.24, 0.90, 0.06), 0.28, 0.16, 0.0, 0.14, 12)
	_box(st_e, -0.28, 0.96, 0.04, -0.02, 1.00, 0.44)
	_box(st_i, -0.96, 1.46, -0.50, 0.48, 1.56, 0.42)
	_taper_hood(st_b, -0.92, -0.50, 0.44, 0.40, -0.83, -0.41, 0.35, 0.41, 1.56, 2.18)
	_box(st_w, 0.48, 0.0, -0.32, 0.92, 0.64, 0.28)
	_taper_hood(st_w, 0.50, -0.28, 0.92, 0.24, 0.46, -0.10, 0.64, 0.10, 0.64, 1.06)
	_box(st_br, 0.49, 0.63, -0.29, 0.93, 0.67, 0.25)
	_box(st_br, 0.48, 0.84, -0.20, 0.79, 0.87, 0.18)
	_tube_between(st_i, Vector3(0.52, 0.88, 0.02), Vector3(0.14, 0.90, 0.04), 0.042, 0.032, 8)
	_tube_between(st_w, Vector3(0.76, 1.04, 0.0), Vector3(0.94, 1.36, 0.18), 0.026, 0.022, 6)
	return _commit_parts([[st_s, _mats["stone_hearth"]], [st_b, _mats["ochre_brick"]], [st_i, _mats["iron"]], [st_e, _mats["embers"]], [st_c, _mats["charcoal"]], [st_w, _mats["oak_cask"]], [st_br, _mats["brass"]]])


static func _build_quench_stone_trough() -> Array:
	var st_o := _new_st()
	var st_i := _new_st()
	var st_w := _new_st()
	_box(st_o, -0.60, 0.0, -0.30, 0.60, 0.10, 0.30)
	_box(st_o, -0.60, 0.10, -0.30, 0.60, 0.64, -0.22)
	_box(st_o, -0.60, 0.10, 0.22, 0.60, 0.64, 0.30)
	_box(st_o, -0.60, 0.10, -0.22, -0.52, 0.64, 0.22)
	_box(st_o, 0.52, 0.10, -0.22, 0.60, 0.64, 0.22)
	for sx: float in [-0.56, 0.0, 0.56]:
		_box(st_i, sx - 0.03, 0.02, -0.315, sx + 0.03, 0.65, 0.315)
	_q(st_w, Vector3(-0.52, 0.55, -0.22), Vector3(0.52, 0.55, -0.22), Vector3(0.52, 0.55, 0.22), Vector3(-0.52, 0.55, 0.22), Vector3.UP, Vector2.ONE)
	_box(st_i, 0.12, 0.64, -0.33, 0.18, 0.665, 0.28)
	return _commit_parts([[st_o, _mats["charred_oak"]], [st_i, _mats["iron"]], [st_w, _mats["quench_water"]]])


static func _build_porter_wall_gear() -> Array:
	var st_p := _new_st()
	var st_b := _new_st()
	var st_t := _new_st()
	var st_o := _new_st()
	var st_cb := _new_st()
	var st_c := _new_st()
	_box(st_p, -0.40, 0.70, 0.0, 0.40, 0.75, 0.17)
	_box(st_p, -0.33, 0.56, 0.0, -0.27, 0.70, 0.14)
	_box(st_p, 0.27, 0.56, 0.0, 0.33, 0.70, 0.14)
	_frustum_y(st_o, Vector3(-0.24, 0.75, 0.09), 0.045, 0.082, 0.0, 0.068, 10)
	_frustum_y(st_cb, Vector3(-0.04, 0.75, 0.09), 0.042, 0.072, 0.0, 0.076, 10)
	_frustum_y(st_t, Vector3(0.20, 0.75, 0.09), 0.052, 0.072, 0.0, 0.17, 10)
	for hx: float in [-0.26, 0.0, 0.26]:
		_box(st_p, hx - 0.022, 0.58, 0.0, hx + 0.022, 0.64, 0.09)
	_cyl_x(st_b, Vector3(-0.26, 0.40, 0.06), 0.13, 0.040, 12)
	_cyl_x(st_b, Vector3(0.0, 0.38, 0.06), 0.14, 0.044, 12)
	_taper_hood(st_c, 0.14, 0.02, 0.39, 0.11, 0.22, 0.03, 0.31, 0.08, 0.04, 0.59)
	_box(st_c, 0.21, 0.56, 0.03, 0.32, 0.63, 0.09)
	return _commit_parts([[st_p, _mats["rough_pine"]], [st_b, _mats["burlap"]], [st_t, _mats["terracotta_jar"]], [st_o, _mats["oak_cask"]], [st_cb, _mats["cobalt_porc"]], [st_c, _mats["homespun_wool"]]])


static func _build_smith_wall_tools() -> Array:
	var st_w := _new_st()
	var st_i := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.50, 0.56, 0.0, 0.50, 0.66, 0.05)
	_box(st_w, -0.50, 0.18, 0.0, 0.50, 0.26, 0.04)
	for px: float in [-0.38, -0.14, 0.12, 0.36]:
		_box(st_i, px - 0.015, 0.59, 0.04, px + 0.015, 0.63, 0.11)
	_tube_between(st_i, Vector3(-0.40, 0.06, 0.07), Vector3(-0.36, 0.72, 0.07), 0.014, 0.012, 6)
	_tube_between(st_i, Vector3(-0.35, 0.06, 0.07), Vector3(-0.39, 0.72, 0.07), 0.014, 0.012, 6)
	_box(st_w, -0.16, 0.10, 0.055, -0.12, 0.62, 0.085)
	_box(st_i, -0.23, 0.58, 0.04, -0.05, 0.66, 0.11)
	_box(st_w, 0.10, 0.14, 0.055, 0.14, 0.62, 0.085)
	_box(st_i, 0.04, 0.59, 0.045, 0.20, 0.65, 0.10)
	_tube_between(st_b, Vector3(0.36, 0.62, 0.07), Vector3(0.29, 0.26, 0.07), 0.014, 0.008, 6)
	_tube_between(st_b, Vector3(0.36, 0.62, 0.07), Vector3(0.43, 0.26, 0.07), 0.014, 0.008, 6)
	_cyl_x(st_i, Vector3(0.36, 0.44, 0.09), 0.10, 0.018, 12)
	return _commit_parts([[st_w, _mats["oak_cask"]], [st_i, _mats["iron"]], [st_b, _mats["brass"]]])


static func _build_maritime_wall_trophy() -> Array:
	var st_w := _new_st()
	var st_o := _new_st()
	var st_i := _new_st()
	var st_n := _new_st()
	_tube_between(st_o, Vector3(-0.68, 0.16, 0.05), Vector3(0.68, 1.12, 0.05), 0.024, 0.022, 8)
	_box(st_o, -0.76, 0.08, 0.035, -0.46, 0.24, 0.065)
	_tube_between(st_o, Vector3(0.68, 0.16, 0.07), Vector3(-0.68, 1.12, 0.07), 0.024, 0.022, 8)
	_box(st_o, 0.46, 0.08, 0.055, 0.76, 0.24, 0.085)
	_tube_between(st_w, Vector3(-0.72, 0.64, 0.09), Vector3(0.54, 0.64, 0.09), 0.020, 0.018, 6)
	_tube_between(st_i, Vector3(0.54, 0.64, 0.09), Vector3(0.76, 0.64, 0.09), 0.022, 0.005, 6)
	_cyl_x(st_w, Vector3(0.0, 0.64, 0.11), 0.26, 0.025, 14)
	for sp_i in range(8):
		var a := TAU * float(sp_i) / 8.0
		_tube_between(st_w, Vector3(0.0, 0.64, 0.11), Vector3(cos(a) * 0.34, 0.64 + sin(a) * 0.34, 0.11), 0.016, 0.012, 6)
	for fx: float in [-0.48, -0.24, 0.0, 0.24, 0.48]:
		var fy := 0.34 + absf(fx) * 0.28
		_frustum_y(st_n, Vector3(fx, fy, 0.08), 0.036, 0.034, 0.0, 0.055, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_i, _mats["iron"]], [st_n, _mats["burlap"]]])


static func _build_hang_calligraphy_scrolls() -> Array:
	var st_s := _new_st()
	var st_b := _new_st()
	var st_w := _new_st()
	var st_g := _new_st()
	for cx_s: float in [-0.31, 0.31]:
		_cyl_x(st_w, Vector3(cx_s, 1.28, 0.02), 0.020, 0.26, 8)
		_cyl_x(st_w, Vector3(cx_s, 0.06, 0.022), 0.024, 0.27, 8)
		_frustum_y(st_g, Vector3(cx_s - 0.27, 0.06, 0.022), 0.024, 0.014, -0.01, 0.02, 8)
		_frustum_y(st_g, Vector3(cx_s + 0.27, 0.06, 0.022), 0.024, 0.014, -0.01, 0.02, 8)
		_q(st_b, Vector3(cx_s - 0.22, 0.08, 0.018), Vector3(cx_s + 0.22, 0.08, 0.018), Vector3(cx_s + 0.22, 1.26, 0.018), Vector3(cx_s - 0.22, 1.26, 0.018), Vector3.BACK, Vector2.ONE)
		_q(st_s, Vector3(cx_s - 0.17, 0.18, 0.024), Vector3(cx_s + 0.17, 0.18, 0.024), Vector3(cx_s + 0.17, 1.16, 0.024), Vector3(cx_s - 0.17, 1.16, 0.024), Vector3.BACK, Vector2.ONE)
	return _commit_parts([[st_s, _mats["calligraphy_scroll"]], [st_b, _mats["silk_gold"]], [st_w, _mats["walnut"]], [st_g, _mats["brass"]]])


static func _build_brass_armillary_stand() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	for li in range(3):
		var a := TAU * float(li) / 3.0 + 0.52
		var foot := Vector3(cos(a) * 0.25, 0.0, sin(a) * 0.25)
		_tube_between(st_w, foot + Vector3(0, 0.04, 0), Vector3(cos(a) * 0.07, 0.26, sin(a) * 0.07), 0.032, 0.038, 8)
		_frustum_y(st_b, foot, 0.040, 0.032, 0.0, 0.045, 8)
	_frustum_y(st_w, Vector3.ZERO, 0.085, 0.055, 0.22, 0.52, 12)
	_frustum_y(st_w, Vector3.ZERO, 0.055, 0.078, 0.52, 0.72, 12)
	_frustum_y(st_w, Vector3.ZERO, 0.22, 0.23, 0.72, 0.77, 14, true, true)
	_frustum_y(st_b, Vector3.ZERO, 0.14, 0.05, 0.77, 0.83, 12)
	var ac := Vector3(0.0, 1.05, 0.0)
	var r_arm := 0.21
	var segs := 18
	for i in range(segs):
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		_tube_between(st_b, ac + Vector3(cos(a0) * r_arm, sin(a0) * r_arm, 0.0), ac + Vector3(cos(a1) * r_arm, sin(a1) * r_arm, 0.0), 0.014, 0.014, 6)
		_tube_between(st_b, ac + Vector3(cos(a0) * r_arm, 0.0, sin(a0) * r_arm), ac + Vector3(cos(a1) * r_arm, 0.0, sin(a1) * r_arm), 0.015, 0.015, 6)
		var p0_e := Vector3(cos(a0) * r_arm * 0.92, sin(a0) * r_arm * 0.42, sin(a0) * r_arm * 0.82)
		var p1_e := Vector3(cos(a1) * r_arm * 0.92, sin(a1) * r_arm * 0.42, sin(a1) * r_arm * 0.82)
		_tube_between(st_b, ac + p0_e, ac + p1_e, 0.012, 0.012, 6)
	_tube_between(st_b, ac + Vector3(-0.12, -0.20, 0.0), ac + Vector3(0.12, 0.22, 0.0), 0.008, 0.008, 6)
	_frustum_y(st_b, ac, 0.02, 0.068, -0.065, 0.0, 12)
	_frustum_y(st_b, ac, 0.068, 0.02, 0.0, 0.065, 12)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]]])


static func _build_walnut_treasure_chest() -> Array:
	var st_w := _new_st()
	var st_o := _new_st()
	var st_b := _new_st()
	for lx: float in [-0.46, 0.46]:
		for lz: float in [-0.22, 0.22]:
			_box(st_w, lx - 0.05, 0.0, lz - 0.05, lx + 0.05, 0.08, lz + 0.05)
	_box(st_w, -0.51, 0.08, -0.26, 0.51, 0.54, 0.26)
	_taper_hood(st_w, -0.52, -0.27, 0.52, 0.27, -0.46, -0.22, 0.46, 0.22, 0.52, 0.60)
	_box(st_w, -0.46, 0.59, -0.22, 0.46, 0.605, 0.22)
	for px: float in [-0.26, 0.26]:
		_box(st_o, px - 0.17, 0.16, 0.255, px + 0.17, 0.46, 0.268)
	for sx: float in [-0.48, 0.0, 0.48]:
		_box(st_b, sx - 0.024, 0.08, -0.272, sx + 0.024, 0.595, 0.272)
	_box(st_b, -0.07, 0.34, 0.265, 0.07, 0.50, 0.285)
	return _commit_parts([[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_b, _mats["brass"]]])


static func _build_sailor_ale_tap_bar() -> Array:
	var st_o := _new_st()
	var st_w := _new_st()
	var st_i := _new_st()
	var st_b := _new_st()
	var st_s := _new_st()
	var st_n := _new_st()
	_box(st_w, -1.20, 0.0, -0.38, 1.20, 0.10, 0.38)
	_box(st_o, -1.16, 0.10, -0.35, 1.16, 0.90, 0.35)
	for sx: float in [-1.14, -0.38, 0.38, 1.14]:
		_box(st_w, sx - 0.04, 0.10, -0.37, sx + 0.04, 0.90, 0.37)
	_box(st_i, -1.17, 0.24, -0.365, 1.17, 0.28, 0.365)
	_box(st_i, -1.17, 0.72, -0.365, 1.17, 0.76, 0.365)
	_box(st_w, -1.24, 0.90, -0.43, 1.24, 0.97, 0.43)
	for kx: float in [-0.78, -0.18, 0.42]:
		_box(st_w, kx - 0.18, 0.97, -0.22, kx + 0.18, 1.07, 0.18)
		for seg in range(12):
			var a0 := TAU * float(seg) / 12.0
			var a1 := TAU * float(seg + 1) / 12.0
			var rk := 0.19
			var kc := Vector3(kx, 1.20, -0.02)
			var p0 := kc + Vector3(cos(a0) * rk, sin(a0) * rk, -0.26)
			var p1 := kc + Vector3(cos(a0) * rk, sin(a0) * rk, 0.26)
			var p2 := kc + Vector3(cos(a1) * rk, sin(a1) * rk, 0.26)
			var p3 := kc + Vector3(cos(a1) * rk, sin(a1) * rk, -0.26)
			var out_n := Vector3(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), 0.0)
			_q(st_o, p0, p1, p2, p3, out_n)
			_tri(st_o, kc + Vector3(0, 0, 0.26), p1, p2, Vector3.BACK)
			_tri(st_o, kc + Vector3(0, 0, -0.26), p3, p0, Vector3.FORWARD)
			for hz: float in [-0.18, 0.18]:
				var rh := rk + 0.007
				_q(st_i, kc + Vector3(cos(a0) * rh, sin(a0) * rh, hz - 0.018), kc + Vector3(cos(a0) * rh, sin(a0) * rh, hz + 0.018), kc + Vector3(cos(a1) * rh, sin(a1) * rh, hz + 0.018), kc + Vector3(cos(a1) * rh, sin(a1) * rh, hz - 0.018), out_n)
		_tube_between(st_b, Vector3(kx, 1.12, 0.24), Vector3(kx, 1.08, 0.34), 0.020, 0.014, 8)
	for mx: float in [0.74, 0.86, 0.96]:
		_frustum_y(st_s, Vector3(mx, 0.97, 0.16), 0.044, 0.038, 0.0, 0.12, 10)
	_box(st_w, 1.06, 0.97, -0.06, 1.13, 1.48, 0.02)
	_box(st_w, 0.90, 1.42, -0.05, 1.13, 1.47, 0.01)
	_frustum_y(st_b, Vector3(0.94, 1.26, -0.02), 0.095, 0.035, 0.0, 0.15, 12)
	_frustum_y(st_n, Vector3(-1.08, 0.97, 0.22), 0.12, 0.10, 0.0, 0.11, 10)
	return _commit_parts([
		[st_o, _mats["oak_cask"]], [st_w, _mats["walnut"]], [st_i, _mats["iron"]],
		[st_b, _mats["brass"]], [st_s, _mats["silver"]], [st_n, _mats["burlap"]],
	])


static func _build_caravan_baggage_pile() -> Array:
	var st_b := _new_st()
	var st_w := _new_st()
	var st_o := _new_st()
	var st_r := _new_st()
	var st_l := _new_st()
	var st_br := _new_st()
	var st_i := _new_st()
	_box(st_o, -0.88, 0.0, -0.44, 0.88, 0.08, 0.44)
	_box(st_b, -0.84, 0.08, -0.40, 0.02, 0.62, 0.36)
	_box(st_r, -0.74, 0.62, -0.32, -0.06, 1.02, 0.28)
	for sx: float in [-0.62, -0.22]:
		_box(st_w, sx - 0.025, 0.08, -0.415, sx + 0.025, 1.03, 0.375)
		_box(st_br, sx - 0.035, 0.44, 0.365, sx + 0.035, 0.50, 0.39)
	_box(st_w, 0.08, 0.08, -0.36, 0.84, 0.54, 0.22)
	for sx_t: float in [0.12, 0.46, 0.80]:
		_box(st_br, sx_t - 0.022, 0.08, -0.372, sx_t + 0.022, 0.55, 0.232)
	_cyl_x(st_l, Vector3(0.46, 0.67, -0.06), 0.135, 0.34, 12)
	_box(st_o, 0.16, 0.08, 0.22, 0.46, 0.44, 0.44)
	_box(st_o, 0.52, 0.08, 0.20, 0.80, 0.42, 0.42)
	_box(st_w, 0.28, 0.40, 0.20, 0.68, 0.46, 0.42)
	_tube_between(st_w, Vector3(0.84, 0.08, 0.38), Vector3(0.58, 1.16, -0.18), 0.024, 0.020, 6)
	_frustum_y(st_i, Vector3(0.84, 0.0, 0.38), 0.026, 0.024, 0.0, 0.10, 6)
	return _commit_parts([
		[st_b, _mats["burlap"]], [st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]],
		[st_r, _mats["silk_crimson"]], [st_l, _mats["homespun_wool"]], [st_br, _mats["brass"]], [st_i, _mats["iron"]],
	])


static func _build_teller_wing_screen() -> Array:
	var st_w := _new_st()
	var st_i := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.06, 0.0, -0.62, 0.06, 0.98, 0.62)
	_box(st_w, -0.055, 0.98, -0.62, 0.055, 2.14, -0.52)
	_box(st_w, -0.055, 0.98, 0.52, 0.055, 2.14, 0.62)
	_box(st_w, -0.065, 2.06, -0.63, 0.065, 2.14, 0.63)
	_box(st_b, -0.062, 0.96, -0.625, 0.062, 1.00, 0.625)
	var gz := -0.40
	while gz <= 0.40:
		_box(st_i, -0.016, 0.98, gz - 0.016, 0.016, 2.06, gz + 0.016)
		gz += 0.16
	_box(st_i, -0.020, 1.36, -0.52, 0.020, 1.39, 0.52)
	_box(st_i, -0.020, 1.74, -0.52, 0.020, 1.77, 0.52)
	return _commit_parts([[st_w, _mats["walnut"]], [st_i, _mats["iron"]], [st_b, _mats["brass"]]])


static func _build_court_velvet_divan() -> Array:
	var st_w := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_a := _new_st()
	var st_b := _new_st()
	for lx: float in [-0.98, 0.0, 0.98]:
		for lz: float in [-0.36, 0.36]:
			_frustum_y(st_w, Vector3(lx, 0.0, lz), 0.042, 0.056, 0.0, 0.18, 10)
			_box(st_b, lx - 0.046, 0.0, lz - 0.046, lx + 0.046, 0.04, lz + 0.046)
	_box(st_w, -1.04, 0.16, -0.41, 1.04, 0.26, 0.41)
	_box(st_b, -1.045, 0.24, 0.39, 1.045, 0.265, 0.418)
	for sgn: float in [-1.0, 1.0]:
		_box(st_w, sgn * 0.98 - 0.06, 0.26, -0.41, sgn * 0.98 + 0.06, 0.62, 0.40)
		_cyl_x(st_w, Vector3(sgn * 0.98, 0.62, 0.0), 0.065, 0.065, 10)
	_box(st_w, -1.04, 0.26, -0.42, 1.04, 0.80, -0.33)
	_box(st_w, -0.68, 0.78, -0.42, 0.68, 0.86, -0.33)
	_box(st_b, -0.64, 0.83, -0.335, 0.64, 0.86, -0.32)
	_box(st_r, -0.92, 0.26, -0.33, 0.92, 0.42, 0.39)
	for sgn_b: float in [-0.78, 0.78]:
		_tube_between(st_g, Vector3(sgn_b, 0.49, -0.28), Vector3(sgn_b, 0.49, 0.32), 0.088, 0.088, 12)
		_frustum_y(st_b, Vector3(sgn_b, 0.47, 0.33), 0.035, 0.015, 0.0, 0.04, 8)
	for px_p: Array in [[-0.52, st_a], [0.0, st_g], [0.52, st_a]]:
		var cx_p := float(px_p[0])
		var st_pm: SurfaceTool = px_p[1]
		_box(st_pm, cx_p - 0.23, 0.42, -0.32, cx_p + 0.23, 0.74, -0.17)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_r, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]],
		[st_a, _mats["silk_azure"]], [st_b, _mats["brass"]],
	])


static func _build_humble_pine_table() -> Array:
	var st_p := _new_st()
	for lx: float in [-0.58, 0.58]:
		for lz: float in [-0.32, 0.32]:
			_box(st_p, lx - 0.045, 0.0, lz - 0.045, lx + 0.045, 0.71, lz + 0.045)
		_box(st_p, lx - 0.035, 0.16, -0.32, lx + 0.035, 0.22, 0.32)
	_box(st_p, -0.58, 0.16, -0.03, 0.58, 0.22, 0.03)
	_box(st_p, -0.62, 0.64, -0.35, 0.62, 0.71, 0.35)
	_box(st_p, -0.69, 0.71, -0.41, 0.69, 0.76, 0.41)
	return _commit_parts([[st_p, _mats["rough_pine"]]])


static func _build_humble_stool() -> Array:
	var st_p := _new_st()
	for lx: float in [-0.15, 0.15]:
		for lz: float in [-0.15, 0.15]:
			_box(st_p, lx - 0.03, 0.0, lz - 0.03, lx + 0.03, 0.41, lz + 0.03)
		_box(st_p, lx - 0.02, 0.14, -0.15, lx + 0.02, 0.18, 0.15)
	_box(st_p, -0.21, 0.41, -0.21, 0.21, 0.46, 0.21)
	return _commit_parts([[st_p, _mats["rough_pine"]]])


static func _build_industrial_trestle_bench() -> Array:
	var st_o := _new_st()
	var st_i := _new_st()
	for lx: float in [-0.68, 0.68]:
		_tube_between(st_o, Vector3(lx, 0.0, -0.36), Vector3(lx, 0.76, -0.24), 0.052, 0.048, 6)
		_tube_between(st_o, Vector3(lx, 0.0, 0.36), Vector3(lx, 0.76, 0.24), 0.052, 0.048, 6)
		_box(st_o, lx - 0.045, 0.22, -0.34, lx + 0.045, 0.30, 0.34)
	_box(st_o, -0.72, 0.24, -0.045, 0.72, 0.32, 0.045)
	_box(st_o, -0.86, 0.75, -0.42, 0.86, 0.82, 0.42)
	for ix_b: float in [-0.84, 0.84]:
		_box(st_i, ix_b - 0.02, 0.745, -0.425, ix_b + 0.02, 0.825, 0.425)
	return _commit_parts([[st_o, _mats["charred_oak"]], [st_i, _mats["iron"]]])


static func _build_tavern_trestle_table() -> Array:
	var st_w := _new_st()
	for lx: float in [-0.82, 0.82]:
		_box(st_w, lx - 0.06, 0.0, -0.36, lx + 0.06, 0.08, 0.36)
		_box(st_w, lx - 0.055, 0.08, -0.08, lx + 0.055, 0.72, 0.08)
		_box(st_w, lx - 0.05, 0.64, -0.36, lx + 0.05, 0.72, 0.36)
	_box(st_w, -0.86, 0.20, -0.04, 0.86, 0.27, 0.04)
	_box(st_w, -1.03, 0.72, -0.44, 1.03, 0.78, 0.44)
	return _commit_parts([[st_w, _mats["oak_cask"]]])


static func _build_tavern_timber_bench() -> Array:
	var st_w := _new_st()
	for lx: float in [-0.74, 0.74]:
		_box(st_w, lx - 0.045, 0.0, -0.19, lx + 0.045, 0.41, 0.19)
	_box(st_w, -0.78, 0.16, -0.03, 0.78, 0.22, 0.03)
	_box(st_w, -0.94, 0.41, -0.21, 0.94, 0.46, 0.21)
	return _commit_parts([[st_w, _mats["oak_cask"]]])


static func _build_tavern_backbar_rack() -> Array:
	var st_w := _new_st()
	var st_o := _new_st()
	var st_g := _new_st()
	var st_b := _new_st()
	var st_s := _new_st()
	_box(st_w, -1.02, 0.0, -0.24, 1.02, 0.76, 0.24)
	for sx: float in [-1.00, 0.0, 1.00]:
		_box(st_w, sx - 0.04, 0.76, -0.22, sx + 0.04, 1.88, 0.18)
	for sy: float in [0.76, 1.16, 1.52, 1.84]:
		_box(st_w, -1.04, sy, -0.24, 1.04, sy + 0.05, 0.20)
	for kx: float in [-0.52, 0.52]:
		_cyl_x(st_o, Vector3(kx, 0.96, 0.0), 0.15, 0.22, 10)
	for bx_g: float in [-0.82, -0.64, -0.46, -0.22, 0.22, 0.42]:
		_frustum_y(st_g, Vector3(bx_g, 1.21, -0.02), 0.048, 0.052, 0.0, 0.16, 10)
		_frustum_y(st_g, Vector3(bx_g, 1.37, -0.02), 0.052, 0.018, 0.0, 0.10, 8)
	for bx_m: float in [0.62, 0.76, 0.90]:
		_frustum_y(st_s, Vector3(bx_m, 1.21, 0.0), 0.042, 0.038, 0.0, 0.12, 10)
	for bx_e: float in [-0.72, -0.34, 0.34, 0.72]:
		_frustum_y(st_b, Vector3(bx_e, 1.57, -0.02), 0.055, 0.072, 0.0, 0.16, 10)
		_frustum_y(st_b, Vector3(bx_e, 1.73, -0.02), 0.072, 0.026, 0.0, 0.08, 10)
	return _commit_parts([[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_g, _mats["glass_green"]], [st_b, _mats["brass"]], [st_s, _mats["silver"]]])


static func _build_walnut_scribe_desk() -> Array:
	var st_w := _new_st()
	var st_l := _new_st()
	var st_b := _new_st()
	var st_p := _new_st()
	for lx: float in [-0.66, 0.66]:
		for lz: float in [-0.32, 0.32]:
			_box(st_w, lx - 0.045, 0.0, lz - 0.045, lx + 0.045, 0.74, lz + 0.045)
	_box(st_w, -0.70, 0.58, -0.34, 0.70, 0.74, 0.34)
	_box(st_w, -0.73, 0.74, -0.38, 0.73, 0.79, 0.38)
	for dx_d: float in [-0.36, 0.36]:
		_box(st_b, dx_d - 0.06, 0.64, 0.34, dx_d + 0.06, 0.68, 0.36)
	_box(st_l, -0.46, 0.79, -0.22, 0.46, 0.802, 0.28)
	_box(st_w, -0.70, 0.79, -0.36, 0.70, 0.93, -0.24)
	for sx_p: float in [-0.46, -0.16, 0.16, 0.46]:
		_cyl_x(st_p, Vector3(sx_p, 0.85, -0.28), 0.024, 0.09, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_l, _mats["leather_emerald"]], [st_b, _mats["brass"]], [st_p, _mats["parchment"]]])


static func _build_walnut_bookcase() -> Array:
	# Satin dark-walnut scholar's bookcase (`1.42 x 1.90 x 0.46 m`) filled with antique Morocco oxblood, vellum, calfskin,
	# slate-indigo & emerald leather codices with gilt spine ribs + rolled parchment scrolls (ZERO primary-RGB plastic blocks!)
	var st_w := _new_st()
	var st_ox := _new_st()
	var st_vl := _new_st()
	var st_in := _new_st()
	var st_tn := _new_st()
	var st_em := _new_st()
	var st_br := _new_st()
	_box(st_w, -0.70, 0.0, -0.22, 0.70, 0.12, 0.22)
	_box(st_w, -0.70, 0.12, -0.22, 0.70, 1.84, -0.18)
	_box(st_w, -0.70, 0.12, -0.18, -0.63, 1.84, 0.21)
	_box(st_w, 0.63, 0.12, -0.18, 0.70, 1.84, 0.21)
	_box(st_w, -0.73, 1.84, -0.23, 0.73, 1.90, 0.24)
	var shelf_ys := [0.48, 0.84, 1.20, 1.54]
	for sy: float in shelf_ys:
		_box(st_w, -0.64, sy, -0.18, 0.64, sy + 0.04, 0.20)
	var bases := [0.12, 0.52, 0.88, 1.24]
	var book_sts := [st_ox, st_vl, st_tn, st_in, st_em, st_w]
	for si in range(bases.size()):
		var by := float(bases[si])
		var bx := -0.59
		var bi := si * 5 + 1
		while bx < 0.53:
			var bw := 0.038 + float((bi * 7) % 4) * 0.014
			var bh := 0.21 + float((bi * 5) % 5) * 0.024
			var dz_f := 0.13 + float((bi * 3) % 3) * 0.014
			var st_bk: SurfaceTool = book_sts[bi % book_sts.size()]
			_box(st_bk, bx, by, -0.16, bx + bw, by + bh, dz_f)
			if (bi % 2) == 0:
				_box(st_br, bx + 0.004, by + bh * 0.72, dz_f - 0.005, bx + bw - 0.004, by + bh * 0.76, dz_f + 0.004)
			bx += bw + (0.045 if (bi % 7 == 6) else 0.008)
			bi += 1
	_box(st_ox, -0.56, 1.58, -0.12, -0.22, 1.63, 0.14)
	_box(st_vl, -0.54, 1.63, -0.11, -0.24, 1.675, 0.13)
	for sx_r: float in [0.06, 0.22, 0.38]:
		_cyl_x(st_vl, Vector3(sx_r, 1.63, 0.0), 0.032, 0.065, 8)
	_frustum_y(st_br, Vector3(-0.08, 1.58, 0.02), 0.055, 0.035, 0.0, 0.14, 10)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_ox, _mats["book_oxblood"]], [st_vl, _mats["book_vellum"]],
		[st_in, _mats["book_indigo"]], [st_tn, _mats["book_tan_calf"]], [st_em, _mats["leather_emerald"]], [st_br, _mats["brass"]],
	])


static func _build_merchant_chart_table() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	var st_c := _new_st()
	var st_p := _new_st()
	for lx: float in [-0.66, 0.66]:
		for lz: float in [-0.38, 0.38]:
			_box(st_w, lx - 0.05, 0.0, lz - 0.05, lx + 0.05, 0.72, lz + 0.05)
			_box(st_b, lx - 0.055, 0.0, lz - 0.055, lx + 0.055, 0.07, lz + 0.055)
	_box(st_w, -0.66, 0.18, -0.38, 0.66, 0.23, 0.38)
	_box(st_w, -0.76, 0.70, -0.49, 0.76, 0.78, 0.49)
	_box(st_b, -0.66, 0.775, -0.39, 0.66, 0.786, 0.39)
	_q(st_c, Vector3(-0.63, 0.788, -0.36), Vector3(0.63, 0.788, -0.36), Vector3(0.63, 0.788, 0.36), Vector3(-0.63, 0.788, 0.36), Vector3.UP, Vector2.ONE)
	for rx_s: float in [-0.32, 0.0, 0.32]:
		_cyl_x(st_p, Vector3(rx_s, 0.27, 0.0), 0.036, 0.24, 8)
	_frustum_y(st_b, Vector3(0.52, 0.788, 0.26), 0.035, 0.030, 0.0, 0.035, 10)
	_frustum_y(st_b, Vector3(-0.52, 0.788, -0.26), 0.035, 0.030, 0.0, 0.035, 10)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_c, _mats["chart_realm"]], [st_p, _mats["parchment"]]])


static func _build_court_inlaid_low_table() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	for lx: float in [-0.62, 0.62]:
		for lz: float in [-0.35, 0.35]:
			_box(st_w, lx - 0.045, 0.0, lz - 0.045, lx + 0.045, 0.39, lz + 0.045)
			_box(st_b, lx - 0.05, 0.0, lz - 0.05, lx + 0.05, 0.05, lz + 0.05)
	_box(st_w, -0.72, 0.38, -0.44, 0.72, 0.44, 0.44)
	_box(st_b, -0.64, 0.436, -0.36, 0.64, 0.444, -0.33)
	_box(st_b, -0.64, 0.436, 0.33, 0.64, 0.444, 0.36)
	_box(st_b, -0.64, 0.436, -0.36, -0.61, 0.444, 0.36)
	_box(st_b, 0.61, 0.436, -0.36, 0.64, 0.444, 0.36)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]]])


static func _build_walnut_folding_screen() -> Array:
	var st_w := _new_st()
	var st_s := _new_st()
	var st_b := _new_st()
	var leaves := [
		[Vector3(-0.70, 0.0, 0.08), Vector3(-0.23, 0.0, -0.07)],
		[Vector3(-0.23, 0.0, -0.07), Vector3(0.24, 0.0, 0.08)],
		[Vector3(0.24, 0.0, 0.08), Vector3(0.71, 0.0, -0.07)],
	]
	for lf: Array in leaves:
		var p0: Vector3 = lf[0]
		var p1: Vector3 = lf[1]
		var dir := (p1 - p0).normalized()
		var nrm := Vector3(-dir.z, 0.0, dir.x)
		_tube_between(st_w, p0, p0 + Vector3(0, 1.74, 0), 0.026, 0.026, 6)
		_tube_between(st_w, p1, p1 + Vector3(0, 1.74, 0), 0.026, 0.026, 6)
		_tube_between(st_w, p0 + Vector3(0, 0.10, 0), p1 + Vector3(0, 0.10, 0), 0.024, 0.024, 6)
		_tube_between(st_w, p0 + Vector3(0, 1.72, 0), p1 + Vector3(0, 1.72, 0), 0.026, 0.026, 6)
		_q(st_s, p0 + Vector3(0, 0.12, 0), p1 + Vector3(0, 0.12, 0), p1 + Vector3(0, 1.70, 0), p0 + Vector3(0, 1.70, 0), nrm, Vector2.ONE)
		_q(st_s, p1 + Vector3(0, 0.12, 0), p0 + Vector3(0, 0.12, 0), p0 + Vector3(0, 1.70, 0), p1 + Vector3(0, 1.70, 0), -nrm, Vector2.ONE)
	for hx_p: Vector3 in [Vector3(-0.23, 0.45, -0.07), Vector3(-0.23, 1.35, -0.07), Vector3(0.24, 0.45, 0.08), Vector3(0.24, 1.35, 0.08)]:
		_frustum_y(st_b, hx_p, 0.030, 0.030, 0.0, 0.06, 8)
	return _commit_parts([[st_w, _mats["walnut"]], [st_s, _mats["silk_crimson"]], [st_b, _mats["brass"]]])


static func _build_goldsmith_jewel_vitrine() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	var st_s := _new_st()
	var st_r := _new_st()
	_box(st_w, -0.64, 0.0, -0.24, 0.64, 0.62, 0.24)
	_box(st_w, -0.64, 0.62, -0.24, 0.64, 1.66, -0.19)
	_box(st_r, -0.60, 0.64, -0.185, 0.60, 1.64, -0.175)
	for sx: float in [-0.61, 0.61]:
		for sz: float in [-0.21, 0.21]:
			_box(st_w, sx - 0.03, 0.62, sz - 0.03, sx + 0.03, 1.66, sz + 0.03)
	_box(st_w, -0.66, 1.66, -0.25, 0.66, 1.72, 0.25)
	_box(st_w, -0.62, 1.12, -0.20, 0.62, 1.16, 0.20)
	for gx: float in [-0.42, -0.16]:
		_frustum_y(st_b, Vector3(gx, 0.62, 0.02), 0.055, 0.022, 0.0, 0.10, 10)
		_frustum_y(st_b, Vector3(gx, 0.72, 0.02), 0.022, 0.085, 0.0, 0.14, 12)
	for bi in range(4):
		_box(st_b, 0.08 + float(bi) * 0.10, 0.62, -0.06, 0.16 + float(bi) * 0.10, 0.67, 0.10)
	_box(st_b, 0.14, 0.67, -0.05, 0.34, 0.72, 0.09)
	for ex: float in [-0.38, 0.38]:
		_frustum_y(st_s, Vector3(ex, 1.16, 0.0), 0.055, 0.095, 0.0, 0.18, 12)
		_frustum_y(st_s, Vector3(ex, 1.34, 0.0), 0.095, 0.030, 0.0, 0.14, 12)
	_frustum_y(st_r, Vector3(0.0, 1.16, 0.0), 0.12, 0.08, 0.0, 0.22, 12)
	_frustum_y(st_b, Vector3(0.0, 1.26, 0.0), 0.105, 0.095, 0.0, 0.04, 12)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_s, _mats["silver"]], [st_r, _mats["silk_crimson"]]])


static func _build_ironbound_strongbox() -> Array:
	var st_w := _new_st()
	var st_i := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.40, 0.04, -0.25, 0.40, 0.52, 0.25)
	for sx: float in [-0.38, 0.0, 0.38]:
		_box(st_i, sx - 0.035, 0.0, -0.265, sx + 0.035, 0.54, 0.265)
	_box(st_i, -0.415, 0.46, -0.265, 0.415, 0.54, 0.265)
	_box(st_i, -0.415, 0.04, -0.265, 0.415, 0.10, 0.265)
	_box(st_b, -0.06, 0.30, 0.25, 0.06, 0.44, 0.28)
	return _commit_parts([[st_w, _mats["charred_oak"]], [st_i, _mats["iron"]], [st_b, _mats["brass"]]])


static func _build_rolled_carpets_cradle() -> Array:
	var st_w := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_b := _new_st()
	var st_f := _new_st()
	_box(st_w, -0.60, 0.0, -0.28, 0.60, 0.10, 0.28)
	for sx: float in [-0.58, 0.58]:
		_box(st_w, sx - 0.04, 0.10, -0.26, sx + 0.04, 0.92, -0.18)
		_box(st_w, sx - 0.04, 0.10, 0.18, sx + 0.04, 0.62, 0.26)
	_box(st_w, -0.60, 0.56, 0.18, 0.60, 0.62, 0.24)
	_box(st_w, -0.60, 0.86, -0.24, 0.60, 0.92, -0.18)
	for cr: Array in [[-0.34, -0.02, 1.38, st_r], [0.0, -0.04, 1.42, st_b], [0.34, -0.02, 1.32, st_g]]:
		var cx_r := float(cr[0])
		var cz_r := float(cr[1])
		var ch_r := float(cr[2])
		var st_cr: SurfaceTool = cr[3]
		_frustum_y(st_cr, Vector3(cx_r, 0.10, cz_r), 0.125, 0.120, 0.0, ch_r - 0.14, 12)
		_frustum_y(st_f, Vector3(cx_r, ch_r - 0.04, cz_r), 0.122, 0.115, 0.0, 0.04, 12)
	_cyl_x(st_r, Vector3(0.0, 0.24, 0.14), 0.11, 0.52, 12)
	return _commit_parts([[st_w, _mats["walnut"]], [st_r, _mats["silk_crimson"]], [st_g, _mats["silk_gold"]], [st_b, _mats["silk_azure"]], [st_f, _mats["fringe"]]])


static func _build_fruit_press_baskets() -> Array:
	var st_o := _new_st()
	var st_i := _new_st()
	var st_wk := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_p := _new_st()
	var st_t := _new_st()
	_box(st_o, -0.74, 0.0, -0.36, -0.04, 0.34, 0.36)
	_frustum_y(st_o, Vector3(-0.39, 0.34, 0.0), 0.28, 0.28, 0.0, 0.48, 14)
	_frustum_y(st_i, Vector3(-0.39, 0.46, 0.0), 0.29, 0.29, 0.0, 0.04, 14)
	_frustum_y(st_i, Vector3(-0.39, 0.72, 0.0), 0.29, 0.29, 0.0, 0.04, 14)
	_box(st_o, -0.72, 0.34, -0.04, -0.64, 1.32, 0.04)
	_box(st_o, -0.14, 0.34, -0.04, -0.06, 1.32, 0.04)
	_box(st_o, -0.74, 1.24, -0.06, -0.04, 1.34, 0.06)
	_frustum_y(st_i, Vector3(-0.39, 0.82, 0.0), 0.038, 0.038, 0.0, 0.56, 10)
	_cyl_x(st_o, Vector3(-0.39, 1.12, 0.0), 0.028, 0.26, 8)
	for bk: Array in [[Vector3(0.24, 0.0, 0.16), st_r], [Vector3(0.56, 0.0, 0.12), st_g], [Vector3(0.32, 0.0, -0.20), st_p]]:
		var bp: Vector3 = bk[0]
		var st_fr: SurfaceTool = bk[1]
		_frustum_y(st_wk, bp, 0.15, 0.19, 0.0, 0.28, 12)
		_frustum_y(st_fr, bp, 0.17, 0.04, 0.26, 0.42, 12)
	_frustum_y(st_t, Vector3(0.64, 0.0, -0.22), 0.10, 0.18, 0.0, 0.38, 12)
	_frustum_y(st_t, Vector3(0.64, 0.38, -0.22), 0.18, 0.06, 0.0, 0.22, 12)
	return _commit_parts([
		[st_o, _mats["oak_cask"]], [st_i, _mats["iron"]], [st_wk, _mats["wicker"]],
		[st_r, _mats["saffron_red"]], [st_g, _mats["turmeric_gold"]], [st_p, _mats["grape_purple"]], [st_t, _mats["terracotta_jar"]],
	])


static func _build_silk_floor_cushions() -> Array:
	var st_r := _new_st()
	var st_g := _new_st()
	var st_a := _new_st()
	for pair_c: Array in [[-0.27, 0.0, st_r], [0.27, 0.02, st_a]]:
		var cx_c := float(pair_c[0])
		var cz_c := float(pair_c[1])
		var st_m: SurfaceTool = pair_c[2]
		_taper_hood(st_m, cx_c - 0.22, cz_c - 0.22, cx_c + 0.22, cz_c + 0.22, cx_c - 0.26, cz_c - 0.26, cx_c + 0.26, cz_c + 0.26, 0.0, 0.09)
		_taper_hood(st_m, cx_c - 0.26, cz_c - 0.26, cx_c + 0.26, cz_c + 0.26, cx_c - 0.18, cz_c - 0.18, cx_c + 0.18, cz_c + 0.18, 0.09, 0.17)
		var p00 := Vector3(cx_c - 0.18, 0.17, cz_c - 0.18)
		var p10 := Vector3(cx_c + 0.18, 0.17, cz_c - 0.18)
		var p11 := Vector3(cx_c + 0.18, 0.17, cz_c + 0.18)
		var p01 := Vector3(cx_c - 0.18, 0.17, cz_c + 0.18)
		var apex := Vector3(cx_c, 0.205, cz_c)
		_tri(st_m, apex, p10, p00, Vector3(0.0, 0.94, -0.34))
		_tri(st_m, apex, p11, p10, Vector3(0.34, 0.94, 0.0))
		_tri(st_m, apex, p01, p11, Vector3(0.0, 0.94, 0.34))
		_tri(st_m, apex, p00, p01, Vector3(-0.34, 0.94, 0.0))
		_frustum_y(st_g, Vector3(cx_c, 0.195, cz_c), 0.034, 0.018, 0.0, 0.022, 8)
		for sx: float in [-0.23, 0.23]:
			for sz: float in [-0.23, 0.23]:
				_frustum_y(st_g, Vector3(cx_c + sx, 0.02, cz_c + sz), 0.026, 0.012, 0.0, 0.055, 6)
	return _commit_parts([[st_r, _mats["silk_crimson"]], [st_a, _mats["silk_azure"]], [st_g, _mats["silk_gold"]]])


static func _build_humble_bed_pallet() -> Array:
	var st_p := _new_st()
	var st_l := _new_st()
	var st_w := _new_st()
	_box(st_p, -0.54, 0.0, -0.94, 0.54, 0.10, 0.94)
	_box(st_l, -0.49, 0.10, -0.89, 0.49, 0.21, 0.89)
	_box(st_w, -0.505, 0.11, -0.24, 0.505, 0.23, 0.90)
	_cyl_x(st_l, Vector3(0.0, 0.255, -0.66), 0.080, 0.38, 10)
	return _commit_parts([[st_p, _mats["rough_pine"]], [st_l, _mats["homespun_linen"]], [st_w, _mats["homespun_wool"]]])


static func _build_walnut_shop_counter() -> Array:
	var st_w := _new_st()
	var st_p := _new_st()
	var st_b := _new_st()
	_box(st_w, -0.94, 0.0, -0.34, 0.94, 0.10, 0.34)
	_box(st_p, -0.91, 0.10, -0.31, 0.91, 0.91, 0.31)
	for sx: float in [-0.92, -0.31, 0.31, 0.92]:
		_box(st_w, sx - 0.035, 0.10, -0.335, sx + 0.035, 0.91, 0.335)
	_box(st_w, -0.93, 0.10, 0.305, 0.93, 0.18, 0.335)
	_box(st_w, -0.93, 0.83, 0.305, 0.93, 0.91, 0.335)
	for px_m: float in [-0.615, 0.0, 0.615]:
		_box(st_b, px_m - 0.24, 0.21, 0.312, px_m + 0.24, 0.228, 0.324)
		_box(st_b, px_m - 0.24, 0.782, 0.312, px_m + 0.24, 0.80, 0.324)
	_box(st_w, -0.98, 0.91, -0.37, 0.98, 0.98, 0.37)
	for cx_b: float in [-0.96, 0.96]:
		for cz_b: float in [-0.35, 0.35]:
			_box(st_b, cx_b - 0.025, 0.912, cz_b - 0.025, cx_b + 0.025, 0.982, cz_b + 0.025)
	return _commit_parts([[st_w, _mats["walnut"]], [st_p, _mats["oak_cask"]], [st_b, _mats["brass"]]])


static func _build_walnut_dining_table() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	for lx: float in [-0.68, 0.68]:
		for lz: float in [-0.36, 0.36]:
			_frustum_y(st_w, Vector3(lx, 0.0, lz), 0.042, 0.052, 0.0, 0.36, 10)
			_frustum_y(st_w, Vector3(lx, 0.36, lz), 0.052, 0.040, 0.0, 0.36, 10)
			_box(st_b, lx - 0.046, 0.0, lz - 0.046, lx + 0.046, 0.045, lz + 0.046)
	_box(st_w, -0.68, 0.14, -0.38, -0.64, 0.18, 0.38)
	_box(st_w, 0.64, 0.14, -0.38, 0.68, 0.18, 0.38)
	_box(st_w, -0.68, 0.14, -0.02, 0.68, 0.18, 0.02)
	_box(st_w, -0.71, 0.65, -0.39, 0.71, 0.72, 0.39)
	_box(st_w, -0.79, 0.72, -0.46, 0.79, 0.78, 0.46)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]]])


static func _build_coopered_mash_tun() -> Array:
	var st_o := _new_st()
	var st_i := _new_st()
	var st_m := _new_st()
	var st_w := _new_st()
	_frustum_y(st_o, Vector3.ZERO, 0.50, 0.56, 0.0, 0.96, 18, false, true)
	_frustum_y(st_o, Vector3.ZERO, 0.56, 0.52, 0.88, 0.96, 18, false, false)
	for hy: float in [0.16, 0.50, 0.82]:
		var hr := lerpf(0.51, 0.565, hy / 0.96)
		_frustum_y(st_i, Vector3.ZERO, hr, hr, hy, hy + 0.048, 18, false, false)
	_frustum_y(st_m, Vector3(0.0, 0.82, 0.0), 0.52, 0.02, 0.0, 0.03, 16, true, false)
	_tube_between(st_w, Vector3(-0.14, 0.68, -0.06), Vector3(0.32, 1.24, 0.18), 0.024, 0.020, 6)
	return _commit_parts([[st_o, _mats["oak_cask"]], [st_i, _mats["iron"]], [st_m, _mats["grape_purple"]], [st_w, _mats["walnut"]]])


static func _make_granular_spice_mat(base_col: Color, accent_col: Color, seed_off: int) -> StandardMaterial3D:
	const S := 256
	var img_a := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var img_h := PackedFloat32Array()
	img_h.resize(S * S)
	for y in range(S):
		for x in range(S):
			var h1 := (((x * 73856093) ^ (y * 19349663) ^ (seed_off * 83492791)) & 0xFFFF) / 65535.0
			var h2 := ((((x / 3) * 37476139) ^ ((y / 3) * 66826526) ^ (seed_off * 22468225)) & 0xFFFF) / 65535.0
			var h3 := ((((x / 7) * 15485863) ^ ((y / 7) * 32452843) ^ (seed_off * 49979687)) & 0xFFFF) / 65535.0
			var strand := 0.5 + 0.5 * sin(float(x) * 0.42 + float(y) * 0.19 + sin(float(y) * 0.11 + float(seed_off)) * 3.4)
			var g := h1 * 0.36 + h2 * 0.30 + h3 * 0.18 + strand * 0.16
			img_h[y * S + x] = g
			var mix_t := clampf((strand * 0.55 + h2 * 0.45 - 0.32) * 1.6, 0.0, 1.0)
			var c_mix := base_col.lerp(accent_col, mix_t * 0.55)
			var shade := 0.52 + g * 0.88
			var c := Color(
				clampf(c_mix.r * shade, 0.02, 0.96),
				clampf(c_mix.g * shade, 0.02, 0.94),
				clampf(c_mix.b * shade, 0.01, 0.92),
				1.0
			)
			img_a.set_pixel(x, y, c)
	var img_n := Image.create(S, S, false, Image.FORMAT_RGBA8)
	for y in range(S):
		var ym := (y - 1 + S) % S
		var yp := (y + 1) % S
		for x in range(S):
			var xm := (x - 1 + S) % S
			var xp := (x + 1) % S
			var dx := (img_h[y * S + xp] - img_h[y * S + xm]) * 3.6
			var dy := (img_h[yp * S + x] - img_h[ym * S + x]) * 3.6
			var n := Vector3(-dx, -dy, 1.0).normalized()
			img_n.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	img_a.generate_mipmaps()
	img_n.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img_a)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(img_n)
	sm.normal_scale = 1.85
	sm.uv1_scale = Vector3(2.4, 2.4, 2.4)
	sm.roughness = 0.98
	sm.metallic = 0.0
	sm.metallic_specular = 0.03
	return sm


static func _make_calligraphy_scroll_mat() -> StandardMaterial3D:
	const W := 256
	const H := 512
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var c_p := Color(0.91, 0.85, 0.71, 1.0)
	var c_ink := Color(0.16, 0.12, 0.09, 1.0)
	var c_red := Color(0.72, 0.18, 0.13, 1.0)
	var c_gold := Color(0.74, 0.55, 0.18, 1.0)
	for y in range(H):
		for x in range(W):
			var gr := 0.025 * sin(float(x) * 0.14 + float(y) * 0.07)
			img.set_pixel(x, y, Color(c_p.r + gr, c_p.g + gr * 0.9, c_p.b + gr * 0.7, 1.0))
	_draw_line_px(img, Vector2(16, 16), Vector2(W - 16, 16), c_gold, 2)
	_draw_line_px(img, Vector2(16, H - 16), Vector2(W - 16, H - 16), c_gold, 2)
	_draw_line_px(img, Vector2(16, 16), Vector2(16, H - 16), c_gold, 2)
	_draw_line_px(img, Vector2(W - 16, 16), Vector2(W - 16, H - 16), c_gold, 2)
	var cc := Vector2(128.0, 108.0)
	for ri in range(28):
		var a0 := TAU * float(ri) / 28.0
		var a1 := TAU * float(ri + 1) / 28.0
		_draw_line_px(img, cc + Vector2(cos(a0), sin(a0)) * 54.0, cc + Vector2(cos(a1), sin(a1)) * 54.0, c_ink, 2)
		_draw_line_px(img, cc + Vector2(cos(a0), sin(a0) * 0.42) * 54.0, cc + Vector2(cos(a1), sin(a1) * 0.42) * 54.0, c_red, 1)
	for col_i in range(4):
		var cx_g := 52.0 + float(col_i) * 50.0
		for row_i in range(11):
			var cy_g := 188.0 + float(row_i) * 24.0
			var ph := float(col_i * 13 + row_i * 7)
			_draw_line_px(img, Vector2(cx_g - 9.0, cy_g), Vector2(cx_g + 10.0, cy_g + sin(ph) * 4.0), c_ink, 2)
			_draw_line_px(img, Vector2(cx_g + cos(ph) * 3.0, cy_g - 7.0), Vector2(cx_g - sin(ph) * 4.0, cy_g + 9.0), c_ink, 2)
			if (row_i + col_i) % 3 == 0:
				_draw_line_px(img, Vector2(cx_g + 2.0, cy_g + 2.0), Vector2(cx_g + 11.0, cy_g + 10.0), c_ink, 1)
	for sy in range(446, 478):
		for sx in range(34, 66):
			if ((sx + sy * 3) % 5) != 0:
				img.set_pixel(sx, sy, c_red)
	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.roughness = 0.78
	sm.metallic_specular = 0.10
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return sm


static func _draw_line_px(img: Image, p0: Vector2, p1: Vector2, col: Color, thick := 1) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var steps := maxi(2, int(p0.distance_to(p1) * 1.25))
	for i in range(steps + 1):
		var p := p0.lerp(p1, float(i) / float(steps))
		var ix := int(p.x)
		var iy := int(p.y)
		for dy in range(-thick + 1, thick):
			var py := iy + dy
			if py < 0 or py >= h:
				continue
			for dx in range(-thick + 1, thick):
				var px := ix + dx
				if px >= 0 and px < w:
					img.set_pixel(px, py, col)


static func _make_crisp_cartography_mat(is_vale: bool) -> StandardMaterial3D:
	const W := 1024
	const H := 768
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var c_parch := Color(0.89, 0.82, 0.67, 1.0)
	var c_ink := Color(0.20, 0.13, 0.08, 1.0)
	var c_sepia := Color(0.42, 0.29, 0.17, 1.0)
	var c_water := Color(0.32, 0.53, 0.58, 1.0)
	var c_shall := Color(0.56, 0.69, 0.66, 1.0)
	var c_red := Color(0.68, 0.19, 0.13, 1.0)
	var c_gold := Color(0.76, 0.56, 0.18, 1.0)

	var lcx := 440.0 if not is_vale else 610.0
	var lcy := 410.0 if not is_vale else 470.0
	var lrx := 250.0 if not is_vale else 195.0
	var lry := 145.0 if not is_vale else 120.0

	for y in range(H):
		var fy := float(y)
		for x in range(W):
			var fx := float(x)
			var grain := 0.032 * sin(fx * 0.09 + sin(fy * 0.05) * 2.0) + 0.022 * cos(fy * 0.13 - fx * 0.03)
			var vig := clampf(minf(minf(fx, float(W - 1) - fx), minf(fy, float(H - 1) - fy)) / 54.0, 0.0, 1.0)
			var col := Color(c_parch.r + grain - (1.0 - vig) * 0.11, c_parch.g + grain * 0.9 - (1.0 - vig) * 0.12, c_parch.b + grain * 0.7 - (1.0 - vig) * 0.13, 1.0)

			var dx := (fx - lcx) / lrx
			var dz := (fy - lcy) / lry
			var ang := atan2(dz, dx)
			var coast_wobble := 0.14 * sin(ang * 3.0 + (1.1 if is_vale else 0.3)) + 0.08 * cos(ang * 5.0 - 0.7) + 0.04 * sin(ang * 9.0)
			var d_lake := sqrt(dx * dx + dz * dz) + coast_wobble
			var d_islet := Vector2((fx - (lcx + 24.0)) / 24.0, (fy - (lcy + 36.0)) / 18.0).length()
			if d_lake < 1.0 and d_islet > 1.0:
				var depth_t := clampf((1.0 - d_lake) * 3.2, 0.0, 1.0)
				col = c_shall.lerp(c_water, depth_t)
				if absf(d_lake - 0.95) < 0.016 or absf(d_lake - 0.89) < 0.010:
					col = col.lerp(c_sepia, 0.45)
			elif absf(d_lake - 1.0) < 0.018 or (d_lake < 1.0 and absf(d_islet - 1.0) < 0.14):
				col = c_ink
			img.set_pixel(x, y, col)

	_draw_line_px(img, Vector2(24, 24), Vector2(W - 24, 24), c_ink, 3)
	_draw_line_px(img, Vector2(24, H - 24), Vector2(W - 24, H - 24), c_ink, 3)
	_draw_line_px(img, Vector2(24, 24), Vector2(24, H - 24), c_ink, 3)
	_draw_line_px(img, Vector2(W - 24, 24), Vector2(W - 24, H - 24), c_ink, 3)
	_draw_line_px(img, Vector2(36, 36), Vector2(W - 36, 36), c_gold, 2)
	_draw_line_px(img, Vector2(36, H - 36), Vector2(W - 36, H - 36), c_gold, 2)
	_draw_line_px(img, Vector2(36, 36), Vector2(36, H - 36), c_gold, 2)
	_draw_line_px(img, Vector2(W - 36, 36), Vector2(W - 36, H - 36), c_gold, 2)

	var rose := Vector2(820.0 if not is_vale else 210.0, 200.0 if not is_vale else 210.0)
	for ri in range(16):
		var a := TAU * float(ri) / 16.0
		var dir := Vector2(cos(a), sin(a))
		_draw_line_px(img, rose, rose + dir * 740.0, Color(c_sepia.r, c_sepia.g, c_sepia.b, 1.0).lerp(c_parch, 0.58), 1)
		var r_tip := 68.0 if (ri % 4 == 0) else (46.0 if (ri % 2 == 0) else 28.0)
		_draw_line_px(img, rose, rose + dir * r_tip, c_red if ri == 12 else c_ink, 2 if (ri % 2 == 0) else 1)

	var ranges := [
		[Vector2(140, 170), Vector2(540, 130), 11],
		[Vector2(560, 150), Vector2(890, 340), 9],
		[Vector2(160, 610), Vector2(720, 640), 12],
		[Vector2(90, 290), Vector2(220, 520), 6],
	]
	for rg: Array in ranges:
		var a_p: Vector2 = rg[0]
		var b_p: Vector2 = rg[1]
		var cnt := int(rg[2])
		for mi in range(cnt):
			var mp := a_p.lerp(b_p, float(mi) / float(maxi(1, cnt - 1))) + Vector2(sin(float(mi) * 2.7) * 14.0, cos(float(mi) * 1.9) * 12.0)
			var mh := 22.0 + float(mi % 3) * 7.0
			_draw_line_px(img, mp + Vector2(-mh * 1.1, mh * 0.7), mp + Vector2(0, -mh * 0.8), c_ink, 2)
			_draw_line_px(img, mp + Vector2(0, -mh * 0.8), mp + Vector2(mh * 1.1, mh * 0.7), c_sepia, 2)
			_draw_line_px(img, mp + Vector2(0, -mh * 0.8), mp + Vector2(mh * 0.25, mh * 0.65), c_sepia, 1)

	var hubs := [
		Vector2(lcx + 18.0, lcy + 132.0),
		Vector2(130.0, 410.0),
		Vector2(310.0, 210.0),
		Vector2(760.0, 490.0),
		Vector2(900.0, 610.0),
	]
	for hi in range(1, hubs.size()):
		var p_start: Vector2 = hubs[0] if hi <= 3 else hubs[3]
		var p_end: Vector2 = hubs[hi]
		var n_dots := 26
		for di in range(n_dots):
			if di % 2 == 0:
				var t0 := float(di) / float(n_dots)
				var t1 := float(di + 1) / float(n_dots)
				_draw_line_px(img, p_start.lerp(p_end, t0), p_start.lerp(p_end, t1), c_red, 2)
	for hp: Vector2 in hubs:
		_draw_line_px(img, hp + Vector2(-9, -9), hp + Vector2(9, -9), c_red, 2)
		_draw_line_px(img, hp + Vector2(-9, 9), hp + Vector2(9, 9), c_red, 2)
		_draw_line_px(img, hp + Vector2(-9, -9), hp + Vector2(-9, 9), c_red, 2)
		_draw_line_px(img, hp + Vector2(9, -9), hp + Vector2(9, 9), c_red, 2)
		for gi in range(5):
			var gx0 := hp.x + 16.0 + float(gi) * 11.0
			var gy0 := hp.y - 4.0 + sin(float(gi) * 2.1) * 4.0
			_draw_line_px(img, Vector2(gx0, gy0), Vector2(gx0 + 7.0, gy0 + cos(float(gi) * 1.7) * 7.0), c_ink, 2)
		_draw_line_px(img, hp + Vector2(15.0, -2.0), hp + Vector2(68.0, -2.0), c_ink, 1)

	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.roughness = 0.76
	sm.metallic_specular = 0.14
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return sm


# ------------------------------------------------------------------------------------------------- 7. Round-7 Occupational, Patrician Bedchamber & Grand Bookseller Fixtures
static func _build_fisher_wall_net_rack() -> Array:
	# Compact `1.12 x 1.18 m` wall-mounted Lakeshore Fisher occupational rack (fits between hearth & cottage door!):
	# Driftwood/oak peg rail, draped knotted hemp gill-net with cork floats & stone weights, 4 hanging smoked silver trout,
	# crossed wooden boat paddle & 3-pronged iron fish spear/leister!
	var st_w := _new_st()
	var st_o := _new_st()
	var st_n := _new_st()
	var st_f := _new_st()
	var st_i := _new_st()
	_cyl_x(st_w, Vector3(0.0, 1.08, 0.04), 0.028, 0.54, 8)
	for px: float in [-0.46, -0.16, 0.16, 0.46]:
		_box(st_w, px - 0.02, 1.04, 0.0, px + 0.02, 1.14, 0.10)
	# Crossed wooden boat paddle + iron 3-prong fish leister
	_tube_between(st_o, Vector3(-0.48, 0.18, 0.05), Vector3(0.48, 1.02, 0.05), 0.020, 0.018, 6)
	_box(st_o, -0.54, 0.10, 0.038, -0.30, 0.24, 0.064)
	_tube_between(st_w, Vector3(0.48, 0.16, 0.07), Vector3(-0.34, 0.92, 0.07), 0.018, 0.016, 6)
	_tube_between(st_i, Vector3(-0.34, 0.92, 0.07), Vector3(-0.50, 1.07, 0.07), 0.016, 0.004, 5)
	_tube_between(st_i, Vector3(-0.36, 0.90, 0.07), Vector3(-0.44, 1.09, 0.07), 0.012, 0.003, 5)
	_tube_between(st_i, Vector3(-0.36, 0.90, 0.07), Vector3(-0.52, 0.99, 0.07), 0.012, 0.003, 5)
	# Draped diamond-mesh knotted gill-net & cork floats
	for ni in range(7):
		var nx := lerpf(-0.44, 0.44, float(ni) / 6.0)
		var sag_top := 1.06 - 0.07 * sin(float(ni) / 6.0 * PI)
		var sag_bot := 0.20 + 0.10 * absf(float(ni) - 3.0) / 3.0
		_frustum_y(st_o, Vector3(nx, sag_top - 0.02, 0.08), 0.034, 0.030, 0.0, 0.05, 8)
		_frustum_y(st_i, Vector3(nx, sag_bot, 0.08), 0.022, 0.020, 0.0, 0.035, 6)
		var nx_r := clampf(nx + 0.26, -0.46, 0.46)
		var nx_l := clampf(nx - 0.26, -0.46, 0.46)
		_tube_between(st_n, Vector3(nx, sag_top, 0.085), Vector3(nx_r, sag_bot + 0.04, 0.095), 0.008, 0.008, 4)
		_tube_between(st_n, Vector3(nx, sag_top, 0.085), Vector3(nx_l, sag_bot + 0.04, 0.095), 0.008, 0.008, 4)
	for hy_n: float in [0.44, 0.68, 0.90]:
		_tube_between(st_n, Vector3(-0.45, hy_n, 0.09), Vector3(0.45, hy_n - 0.03, 0.09), 0.007, 0.007, 4)
	# String of 4 hanging silver lake-trout
	for fx_t: float in [-0.30, -0.10, 0.10, 0.30]:
		_frustum_y(st_f, Vector3(fx_t, 0.42, 0.12), 0.018, 0.052, 0.0, 0.16, 8)
		_frustum_y(st_f, Vector3(fx_t, 0.58, 0.12), 0.052, 0.016, 0.0, 0.17, 8)
		_tri(st_f, Vector3(fx_t, 0.43, 0.12), Vector3(fx_t - 0.045, 0.36, 0.12), Vector3(fx_t + 0.045, 0.36, 0.12), Vector3.BACK)
	return _commit_parts([[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_n, _mats["burlap"]], [st_f, _mats["fish_silver"]], [st_i, _mats["iron"]]])


static func _build_fisher_creel_trap() -> Array:
	# Woven willow conical fyke fish-trap + coiled float-line + catch creel basket overflowing with silver lake-trout!
	var st_wk := _new_st()
	var st_w := _new_st()
	var st_n := _new_st()
	var st_f := _new_st()
	var st_o := _new_st()
	# Horizontal conical woven willow fyke trap (`x = -0.50 .. 0.12`)
	var segs := 12
	for ri in range(4):
		var x_a := lerpf(-0.52, 0.12, float(ri) / 4.0)
		var x_b := lerpf(-0.52, 0.12, float(ri + 1) / 4.0)
		var r_a := lerpf(0.24, 0.075, float(ri) / 4.0)
		var r_b := lerpf(0.24, 0.075, float(ri + 1) / 4.0)
		var cy := 0.24
		var cz := -0.04
		for si in range(segs):
			var a0 := TAU * float(si) / float(segs)
			var a1 := TAU * float(si + 1) / float(segs)
			var nrm := Vector3(0.15, cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5)).normalized()
			var p00 := Vector3(x_a, cy + cos(a0) * r_a, cz + sin(a0) * r_a)
			var p10 := Vector3(x_b, cy + cos(a0) * r_b, cz + sin(a0) * r_b)
			var p11 := Vector3(x_b, cy + cos(a1) * r_b, cz + sin(a1) * r_b)
			var p01 := Vector3(x_a, cy + cos(a1) * r_a, cz + sin(a1) * r_a)
			_q(st_wk, p00, p10, p11, p01, nrm, Vector2(0.3, 0.25))
		_cyl_x(st_w, Vector3(x_a, cy, cz), r_a + 0.012, 0.014, 12)
	# Open wicker catch creel basket (`x = 0.30, z = 0.04`) brimming with silver trout
	var cp := Vector3(0.30, 0.0, 0.04)
	_frustum_y(st_wk, cp, 0.18, 0.23, 0.0, 0.32, 12, false, true)
	_frustum_y(st_w, cp, 0.235, 0.235, 0.30, 0.335, 12, false, false)
	_add_fish_horiz(st_f, Vector3(0.28, 0.33, 0.01), 0.38, 0.064)
	_add_fish_horiz(st_f, Vector3(0.33, 0.35, 0.09), 0.35, 0.058)
	_add_fish_horiz(st_f, Vector3(0.26, 0.34, -0.07), 0.34, 0.056)
	# Coiled hemp mooring rope + cork floats in front
	_frustum_y(st_n, Vector3(-0.18, 0.0, 0.20), 0.15, 0.12, 0.0, 0.11, 10)
	for cfx: float in [-0.30, -0.18, -0.06]:
		_frustum_y(st_o, Vector3(cfx, 0.10, 0.22), 0.036, 0.032, 0.0, 0.048, 8)
	# Short leaning boat paddle (`y = 0..0.78 m`)
	_tube_between(st_o, Vector3(0.48, 0.0, 0.20), Vector3(0.18, 0.76, -0.18), 0.020, 0.018, 6)
	_box(st_o, 0.42, 0.0, 0.16, 0.54, 0.24, 0.23)
	return _commit_parts([[st_wk, _mats["wicker"]], [st_w, _mats["walnut"]], [st_n, _mats["burlap"]], [st_f, _mats["fish_silver"]], [st_o, _mats["oak_cask"]]])


static func _build_porter_rope_coil_boots() -> Array:
	# Distinct porter hearth-side kit (eliminates duplicate pack-frame clone in Room 01!):
	# Heavy coiled hemp hauling ropes, tied grain sack, terracotta canteen flask, leather harness & muddy work boots!
	var st_b := _new_st()
	var st_w := _new_st()
	var st_t := _new_st()
	var st_br := _new_st()
	# Tied burlap grain/provision sack (`x = -0.22`)
	var sp := Vector3(-0.22, 0.0, -0.04)
	_frustum_y(st_b, sp, 0.20, 0.23, 0.0, 0.34, 12, false, true)
	_frustum_y(st_b, sp, 0.23, 0.09, 0.34, 0.56, 12)
	_frustum_y(st_w, sp, 0.10, 0.10, 0.54, 0.57, 10)
	_frustum_y(st_b, sp, 0.09, 0.13, 0.57, 0.64, 10)
	# Heavy stacked hemp rope coils (`x = 0.18, z = -0.06`)
	for ry_c: float in [0.0, 0.09, 0.18]:
		_frustum_y(st_b, Vector3(0.18, ry_c, -0.06), 0.17 - ry_c * 0.15, 0.16 - ry_c * 0.15, 0.0, 0.088, 12)
	# Glazed terracotta water canteen + brass stopper
	_frustum_y(st_t, Vector3(0.18, 0.26, -0.06), 0.075, 0.095, 0.0, 0.14, 10)
	_frustum_y(st_t, Vector3(0.18, 0.40, -0.06), 0.095, 0.028, 0.0, 0.08, 10)
	_frustum_y(st_br, Vector3(0.18, 0.48, -0.06), 0.024, 0.020, 0.0, 0.03, 8)
	# Pair of worn dark-leather work boots (`x = 0.08..0.30, z = 0.16`)
	for bx_bt: float in [0.06, 0.24]:
		_frustum_y(st_w, Vector3(bx_bt, 0.0, 0.15), 0.054, 0.048, 0.0, 0.24, 8)
		_box(st_w, bx_bt - 0.050, 0.0, 0.11, bx_bt + 0.050, 0.08, 0.27)
	return _commit_parts([[st_b, _mats["burlap"]], [st_w, _mats["walnut"]], [st_t, _mats["terracotta_jar"]], [st_br, _mats["brass"]]])


static func _build_patrician_canopy_bed() -> Array:
	# Unified, zero-artifact 1K PBR Patrician Four-Poster Canopy Bed (`1.78 x 2.08 x 2.12 m`) — replaces catalog `xanadu_court_bed`
	# (eliminating its 2 stray floating diamond vertices above the front-left finial!).
	var st_w := _new_st()
	var st_b := _new_st()
	var st_r := _new_st()
	var st_g := _new_st()
	var st_l := _new_st()
	var st_s := _new_st()
	var hw := 0.84
	var hd := 1.00
	# Four turned satin-walnut corner posts + brass foot ferrules, mid-collars & clean capped brass finials (`y <= 2.07 m`)
	for sx: float in [-hw, hw]:
		for sz: float in [-hd, hd]:
			_box(st_b, sx - 0.055, 0.0, sz - 0.055, sx + 0.055, 0.07, sz + 0.055)
			_box(st_w, sx - 0.050, 0.07, sz - 0.050, sx + 0.050, 0.56, sz + 0.050)
			_frustum_y(st_b, Vector3(sx, 0.56, sz), 0.056, 0.052, 0.0, 0.05, 10)
			_frustum_y(st_w, Vector3(sx, 0.61, sz), 0.046, 0.040, 0.0, 1.24, 12)
			_box(st_b, sx - 0.052, 1.85, sz - 0.052, sx + 0.052, 1.98, sz + 0.052)
			_frustum_y(st_b, Vector3(sx, 1.98, sz), 0.042, 0.010, 0.0, 0.085, 10)
	# Side & end bed-frame rails + carved walnut headboard (`-Z`) & low footboard (`+Z`)
	_box(st_w, -hw, 0.24, -hd, hw, 0.44, hd)
	_box(st_b, -hw - 0.008, 0.25, -hd - 0.008, hw + 0.008, 0.28, hd + 0.008)
	_box(st_w, -hw, 0.44, -hd - 0.03, hw, 1.18, -hd + 0.05)
	_box(st_w, -hw * 0.65, 1.18, -hd - 0.03, hw * 0.65, 1.32, -hd + 0.05)
	_box(st_b, -hw * 0.72, 0.56, -hd + 0.045, hw * 0.72, 1.10, -hd + 0.062)
	_box(st_r, -hw * 0.68, 0.60, -hd + 0.055, hw * 0.68, 1.06, -hd + 0.070)
	_box(st_w, -hw, 0.44, hd - 0.04, hw, 0.64, hd + 0.03)
	# Ivory linen under-mattress + plush crimson brocade quilt + golden brocade foot-runner & dual silk bolsters
	_box(st_l, -hw + 0.05, 0.44, -hd + 0.07, hw - 0.05, 0.54, hd - 0.05)
	_box(st_r, -hw + 0.03, 0.50, -hd + 0.28, hw - 0.03, 0.60, hd - 0.03)
	_box(st_g, -hw + 0.025, 0.51, 0.36, hw - 0.025, 0.612, 0.78)
	_cyl_x(st_g, Vector3(-0.38, 0.63, -hd + 0.22), 0.095, 0.34, 12)
	_cyl_x(st_g, Vector3(0.38, 0.63, -hd + 0.22), 0.095, 0.34, 12)
	# Coffered walnut & gilt-brass canopy tester cornice + crimson brocade canopy soffit
	_box(st_w, -hw - 0.04, 1.86, -hd - 0.04, hw + 0.04, 1.98, -hd + 0.05)
	_box(st_w, -hw - 0.04, 1.86, hd - 0.05, hw + 0.04, 1.98, hd + 0.04)
	_box(st_w, -hw - 0.04, 1.86, -hd - 0.04, -hw + 0.05, 1.98, hd + 0.04)
	_box(st_w, hw - 0.05, 1.86, -hd - 0.04, hw + 0.04, 1.98, hd + 0.04)
	_box(st_g, -hw - 0.045, 1.82, -hd - 0.045, hw + 0.045, 1.865, -hd + 0.04)
	_box(st_g, -hw - 0.045, 1.82, hd - 0.04, hw + 0.045, 1.865, hd + 0.045)
	_box(st_g, -hw - 0.045, 1.82, -hd - 0.045, -hw + 0.04, 1.865, hd + 0.045)
	_box(st_g, hw - 0.04, 1.82, -hd - 0.045, hw + 0.045, 1.865, hd + 0.045)
	_box(st_r, -hw + 0.02, 1.93, -hd + 0.02, hw - 0.02, 1.97, hd - 0.02)
	# Gathered sheer ivory-silk corner drapes tied neatly to the 4 posts
	for sx_d: float in [-hw + 0.08, hw - 0.08]:
		for sz_d: float in [-hd + 0.10, hd - 0.10]:
			_frustum_y(st_s, Vector3(sx_d, 0.54, sz_d), 0.105, 0.062, 0.0, 0.62, 10)
			_frustum_y(st_s, Vector3(sx_d, 1.16, sz_d), 0.062, 0.145, 0.0, 0.68, 10)
			_frustum_y(st_b, Vector3(sx_d, 1.14, sz_d), 0.068, 0.068, 0.0, 0.032, 10)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_r, _mats["silk_crimson"]],
		[st_g, _mats["silk_gold"]], [st_l, _mats["homespun_linen"]], [st_s, _mats["sheer_silk"]],
	])


static func _build_walnut_inlaid_commode() -> Array:
	# Grounded 1K PBR Patrician Inlaid Walnut & Burl-Oak 4-Drawer Bedroom Commode (`1.38 x 0.96 x 0.56 m`, `<= 1.06 m` so it fits under windows!)
	# Topped with a white-and-cobalt porcelain washbasin & ewer + folded crimson silk cloth (replaces loud cyan dresser in Room 07!).
	var st_w := _new_st()
	var st_o := _new_st()
	var st_b := _new_st()
	var st_p := _new_st()
	var st_cp := _new_st()
	var st_r := _new_st()
	for lx: float in [-0.62, 0.62]:
		for lz: float in [-0.22, 0.22]:
			_box(st_w, lx - 0.048, 0.0, lz - 0.048, lx + 0.048, 0.12, lz + 0.048)
			_box(st_b, lx - 0.052, 0.0, lz - 0.052, lx + 0.052, 0.04, lz + 0.052)
	_box(st_w, -0.66, 0.12, -0.25, 0.66, 0.78, 0.25)
	_box(st_w, -0.69, 0.78, -0.28, 0.69, 0.84, 0.28)
	_box(st_b, -0.685, 0.775, -0.275, 0.685, 0.79, 0.275)
	# 4 burl-oak marquetry drawer fronts + brass escutcheon ring pulls
	for dx_d: float in [-0.32, 0.32]:
		for dy_d: Array in [[0.17, 0.43], [0.48, 0.74]]:
			var ya := float(dy_d[0])
			var yb := float(dy_d[1])
			_box(st_o, dx_d - 0.27, ya, 0.245, dx_d + 0.27, yb, 0.264)
			_box(st_b, dx_d - 0.28, ya - 0.008, 0.242, dx_d + 0.28, ya + 0.006, 0.258)
			_box(st_b, dx_d - 0.05, (ya + yb) * 0.5 - 0.025, 0.262, dx_d + 0.05, (ya + yb) * 0.5 + 0.025, 0.278)
	# Porcelain washbasin & cobalt-banded ewer + crimson silk towel on commode top (`y = 0.84..0.96 m`)
	_frustum_y(st_p, Vector3(-0.22, 0.84, 0.0), 0.11, 0.19, 0.0, 0.065, 14, false, true)
	_frustum_y(st_cp, Vector3(-0.22, 0.895, 0.0), 0.188, 0.195, 0.0, 0.016, 14, false, false)
	_frustum_y(st_p, Vector3(-0.22, 0.85, 0.0), 0.045, 0.072, 0.0, 0.07, 12)
	_frustum_y(st_cp, Vector3(-0.22, 0.92, 0.0), 0.072, 0.032, 0.0, 0.045, 12)
	_box(st_r, 0.16, 0.84, -0.14, 0.52, 0.875, 0.16)
	_frustum_y(st_b, Vector3(0.34, 0.875, 0.0), 0.055, 0.038, 0.0, 0.08, 10)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_b, _mats["brass"]],
		[st_p, _mats["porcelain"]], [st_cp, _mats["cobalt_porc"]], [st_r, _mats["silk_crimson"]],
	])


static func _build_brass_standing_lantern() -> Array:
	var st_w := _new_st()
	var st_b := _new_st()
	var st_g := _new_st()
	_frustum_y(st_b, Vector3.ZERO, 0.21, 0.15, 0.0, 0.06, 12)
	_frustum_y(st_w, Vector3.ZERO, 0.13, 0.05, 0.06, 0.24, 12)
	_frustum_y(st_w, Vector3.ZERO, 0.038, 0.032, 0.24, 1.14, 10)
	_frustum_y(st_b, Vector3.ZERO, 0.055, 0.055, 0.68, 0.73, 10)
	_frustum_y(st_b, Vector3.ZERO, 0.045, 0.15, 1.14, 1.20, 12)
	_frustum_y(st_g, Vector3.ZERO, 0.11, 0.125, 1.20, 1.42, 12, true, true)
	for post_i in range(4):
		var a := TAU * float(post_i) / 4.0 + PI * 0.25
		_tube_between(st_b, Vector3(cos(a) * 0.135, 1.19, sin(a) * 0.135), Vector3(cos(a) * 0.145, 1.43, sin(a) * 0.145), 0.010, 0.010, 6)
	_frustum_y(st_b, Vector3.ZERO, 0.17, 0.03, 1.42, 1.53, 12)
	return _commit_parts([[st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_g, _mats["lantern_glow"]]])


static func _build_top_brass_oil_lamp() -> Array:
	var st_b := _new_st()
	var st_g := _new_st()
	_frustum_y(st_b, Vector3.ZERO, 0.095, 0.042, 0.0, 0.045, 12)
	_frustum_y(st_b, Vector3.ZERO, 0.024, 0.020, 0.045, 0.15, 10)
	_frustum_y(st_b, Vector3.ZERO, 0.025, 0.088, 0.15, 0.185, 12)
	_frustum_y(st_g, Vector3.ZERO, 0.068, 0.056, 0.185, 0.295, 12, true, true)
	_frustum_y(st_b, Vector3.ZERO, 0.076, 0.016, 0.295, 0.34, 12)
	return _commit_parts([[st_b, _mats["brass"]], [st_g, _mats["lantern_glow"]]])


static func _build_grand_bookseller_wall_case() -> Array:
	# Grand 3-Bay Carved Walnut & Brass Imperial Bookseller Library (`2.26 x 2.24 x 0.48 m`) — transforms Room 10's back wall!
	# Packed across 3 bays with polychrome gilt-spined codices, inclined open illuminated folios, and rolled parchment map tubes!
	var st_w := _new_st()
	var st_o := _new_st()
	var st_b := _new_st()
	var st_ox := _new_st()
	var st_vl := _new_st()
	var st_in := _new_st()
	var st_tn := _new_st()
	var st_em := _new_st()
	var st_gd := _new_st()
	var st_ch := _new_st()
	var hw := 1.11
	# Plinth, back panel, 4 vertical architectural pilasters & stepped cornice pediment
	_box(st_w, -hw, 0.0, -0.23, hw, 0.12, 0.23)
	_box(st_w, -hw, 0.12, -0.23, hw, 2.12, -0.18)
	for px: float in [-hw + 0.04, -0.37, 0.37, hw - 0.04]:
		_box(st_w, px - 0.04, 0.12, -0.18, px + 0.04, 2.12, 0.22)
		_box(st_b, px - 0.044, 2.02, 0.19, px + 0.044, 2.08, 0.23)
	_box(st_w, -hw - 0.03, 2.12, -0.24, hw + 0.03, 2.19, 0.25)
	_box(st_w, -0.46, 2.19, -0.23, 0.46, 2.25, 0.24)
	_box(st_b, -hw - 0.02, 2.11, 0.22, hw + 0.02, 2.135, 0.255)
	# Lower folio base cabinets (`y = 0.12..0.56`)
	_box(st_w, -hw + 0.04, 0.54, -0.18, hw - 0.04, 0.59, 0.23)
	for bay_x: float in [-0.74, 0.0, 0.74]:
		_box(st_o, bay_x - 0.29, 0.16, 0.18, bay_x + 0.29, 0.51, 0.21)
		_box(st_b, bay_x - 0.04, 0.31, 0.205, bay_x + 0.04, 0.36, 0.225)
	# Shelves across all 3 bays (`y = 0.96, 1.36, 1.74`)
	for sy: float in [0.96, 1.36, 1.74]:
		_box(st_w, -hw + 0.04, sy, -0.18, hw - 0.04, sy + 0.04, 0.21)
	# Center bay (`-0.32..0.32`): inclined illuminated folio display (`y = 0.59..0.95`) + 3 upper packed codex rows!
	_taper_hood(st_w, -0.31, -0.14, 0.31, 0.18, -0.31, -0.16, 0.31, -0.06, 0.59, 0.80)
	_q(st_ch, Vector3(-0.26, 0.81, -0.12), Vector3(0.26, 0.81, -0.12), Vector3(0.26, 0.63, 0.16), Vector3(-0.26, 0.63, 0.16), Vector3(0.0, 0.8, 0.6), Vector2.ONE)
	var book_sts := [st_ox, st_gd, st_in, st_vl, st_em, st_tn]
	var bays := [
		[-1.02, -0.42, [1.00, 1.40, 1.78]],
		[-0.32, 0.32, [1.00, 1.40, 1.78]],
		[0.42, 1.02, [1.00, 1.40, 1.78]],
	]
	for b_idx in range(bays.size()):
		var b_spec: Array = bays[b_idx]
		var xa_b := float(b_spec[0])
		var xb_b := float(b_spec[1])
		var sys: Array = b_spec[2]
		for s_i in range(sys.size()):
			var by := float(sys[s_i])
			var cur_x := xa_b
			var k_i := b_idx * 17 + s_i * 7 + 3
			while cur_x < xb_b - 0.055:
				var bw := 0.036 + float((k_i * 5) % 4) * 0.013
				var bh := 0.23 + float((k_i * 3) % 5) * 0.022
				var dz_f := 0.14 + float((k_i * 7) % 3) * 0.014
				var st_bk: SurfaceTool = book_sts[k_i % book_sts.size()]
				_box(st_bk, cur_x, by, -0.16, cur_x + bw, by + bh, dz_f)
				if (k_i % 2) == 0:
					_box(st_b, cur_x + 0.004, by + bh * 0.72, dz_f - 0.004, cur_x + bw - 0.004, by + bh * 0.77, dz_f + 0.005)
				cur_x += bw + 0.007
				k_i += 1
	# Left & Right lower-mid pigeonholes (`y = 0.59..0.96`): rolled parchment map tubes & wax seals jutting forward!
	for side_sgn: float in [-1.0, 1.0]:
		var px_c := side_sgn * 0.72
		for div_dx: float in [-0.15, 0.0, 0.15]:
			_box(st_w, px_c + div_dx - 0.012, 0.59, -0.16, px_c + div_dx + 0.012, 0.96, 0.18)
		_box(st_w, px_c - 0.31, 0.76, -0.16, px_c + 0.31, 0.785, 0.18)
		for rx_m: float in [-0.22, -0.075, 0.075, 0.22]:
			for ry_m: float in [0.66, 0.85]:
				for seg in range(8):
					var a0 := TAU * float(seg) / 8.0
					var a1 := TAU * float(seg + 1) / 8.0
					var rm := 0.036
					var mc := Vector3(px_c + rx_m, ry_m, 0.02)
					var out_n := Vector3(cos((a0 + a1) * 0.5), sin((a0 + a1) * 0.5), 0.0)
					_q(st_vl, mc + Vector3(cos(a0) * rm, sin(a0) * rm, -0.16), mc + Vector3(cos(a0) * rm, sin(a0) * rm, 0.21), mc + Vector3(cos(a1) * rm, sin(a1) * rm, 0.21), mc + Vector3(cos(a1) * rm, sin(a1) * rm, -0.16), out_n)
				_box(st_ox, px_c + rx_m - 0.016, ry_m - 0.016, 0.20, px_c + rx_m + 0.016, ry_m + 0.016, 0.222)
	return _commit_parts([
		[st_w, _mats["walnut"]], [st_o, _mats["oak_cask"]], [st_b, _mats["brass"]],
		[st_ox, _mats["silk_crimson"]], [st_vl, _mats["parchment"]], [st_in, _mats["book_indigo"]],
		[st_tn, _mats["book_tan_calf"]], [st_em, _mats["silk_emerald"]], [st_gd, _mats["silk_gold"]], [st_ch, _mats["chart_realm"]],
	])


static func _build_sailor_sea_chest() -> Array:
	# Cool slate-indigo painted ship's carpenter sea chest with brass corner plates & coiled hemp rope (breaks up warm wood wash in Room 16!)
	var st_in := _new_st()
	var st_w := _new_st()
	var st_b := _new_st()
	var st_n := _new_st()
	_box(st_w, -0.50, 0.0, -0.25, 0.50, 0.07, 0.25)
	_box(st_in, -0.49, 0.07, -0.24, 0.49, 0.48, 0.24)
	_taper_hood(st_in, -0.51, -0.25, 0.51, 0.25, -0.47, -0.22, 0.47, 0.22, 0.47, 0.55)
	_box(st_in, -0.47, 0.54, -0.22, 0.47, 0.555, 0.22)
	for sx: float in [-0.47, 0.0, 0.47]:
		_box(st_b, sx - 0.025, 0.07, -0.252, sx + 0.025, 0.55, 0.252)
	_box(st_b, -0.06, 0.32, 0.242, 0.06, 0.46, 0.265)
	_frustum_y(st_n, Vector3(0.24, 0.555, 0.0), 0.13, 0.11, 0.0, 0.055, 10)
	return _commit_parts([[st_in, _mats["silk_azure"]], [st_w, _mats["walnut"]], [st_b, _mats["brass"]], [st_n, _mats["burlap"]]])


static func _make_celestial_planisphere_mat() -> StandardMaterial3D:
	const S := 512
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var c_parch := Color(0.90, 0.84, 0.70, 1.0)
	var c_lapis := Color(0.09, 0.16, 0.34, 1.0)
	var c_deep := Color(0.05, 0.09, 0.22, 1.0)
	var c_gold := Color(0.90, 0.72, 0.28, 1.0)
	var c_red := Color(0.74, 0.22, 0.15, 1.0)
	var c_ink := Color(0.18, 0.12, 0.08, 1.0)
	var ctr := Vector2(256.0, 256.0)
	for y in range(S):
		for x in range(S):
			var p := Vector2(float(x), float(y))
			var r := p.distance_to(ctr)
			if r < 204.0:
				var t := clampf(r / 204.0, 0.0, 1.0)
				img.set_pixel(x, y, c_deep.lerp(c_lapis, t * 0.85))
			else:
				var gr := 0.02 * sin(float(x) * 0.11 + float(y) * 0.08)
				img.set_pixel(x, y, Color(c_parch.r + gr, c_parch.g + gr, c_parch.b + gr, 1.0))
	_draw_line_px(img, Vector2(18, 18), Vector2(S - 18, 18), c_ink, 3)
	_draw_line_px(img, Vector2(18, S - 18), Vector2(S - 18, S - 18), c_ink, 3)
	_draw_line_px(img, Vector2(18, 18), Vector2(18, S - 18), c_ink, 3)
	_draw_line_px(img, Vector2(S - 18, 18), Vector2(S - 18, S - 18), c_ink, 3)
	for rad: float in [204.0, 176.0, 128.0, 68.0]:
		for si in range(64):
			var a0 := TAU * float(si) / 64.0
			var a1 := TAU * float(si + 1) / 64.0
			_draw_line_px(img, ctr + Vector2(cos(a0), sin(a0)) * rad, ctr + Vector2(cos(a1), sin(a1)) * rad, c_gold, 2 if rad >= 176.0 else 1)
	# Off-center ecliptic zodiac ring
	var ecl_c := ctr + Vector2(26.0, -18.0)
	for si2 in range(56):
		var a0 := TAU * float(si2) / 56.0
		var a1 := TAU * float(si2 + 1) / 56.0
		_draw_line_px(img, ecl_c + Vector2(cos(a0), sin(a0)) * 134.0, ecl_c + Vector2(cos(a1), sin(a1)) * 134.0, c_red, 2)
	for sp_i in range(12):
		var a := TAU * float(sp_i) / 12.0
		_draw_line_px(img, ctr + Vector2(cos(a), sin(a)) * 68.0, ctr + Vector2(cos(a), sin(a)) * 204.0, c_gold, 1)
	var stars := [
		Vector2(190, 170), Vector2(230, 145), Vector2(280, 165), Vector2(325, 210),
		Vector2(310, 290), Vector2(260, 335), Vector2(185, 310), Vector2(150, 245),
		Vector2(256, 256), Vector2(215, 225), Vector2(295, 250), Vector2(240, 285),
	]
	for st_i in range(stars.size() - 1):
		if (st_i % 3) != 2:
			_draw_line_px(img, stars[st_i], stars[st_i + 1], Color(0.75, 0.84, 0.98, 1.0), 1)
	for sp_s: Vector2 in stars:
		_draw_line_px(img, sp_s + Vector2(-5, 0), sp_s + Vector2(5, 0), c_gold, 2)
		_draw_line_px(img, sp_s + Vector2(0, -5), sp_s + Vector2(0, 5), c_gold, 2)
	img.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.roughness = 0.68
	sm.metallic_specular = 0.18
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return sm
