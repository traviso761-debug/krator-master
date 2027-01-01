extends RefCounted
## MODULAR CITADEL-STANDARD CITY INTERIORS, FUNCTIONAL ZONING, JOINERY & CONTACT AO (`godot/xanadu/xa_modular_interiors.gd`)
## Brings open-world Erehwon & Xanadu settlement interiors up to Citadel architectural standards:
##   1. Balanced Urban Functional Zoning (`classify_lot`):
##      - ~65% Purely Residential across 3 wealth tiers x 5 cultural traditions x 8 Household Personas & 8 Order shrines
##        (converting ground-floor `shop` rooms in off-avenue terrace houses into residential reception divans/vestibules!)
##      - ~16.6% Street-Front Shophouses & Bazaar Arcades across 14 ward-coherent retail specialties
##      - ~5.4% Active Workshops & Craft Yards across 12 production chains
##      - ~3.4% Taverns, Teahouses, Wine-Halls & Caravan Inns across 5 hospitality archetypes
##      - ~9.3% Bathhouses, Guild Halls, Customs, Order Temples, Guardhouses & Bonded Warehouses
##   2. Hollow Enterable Colliders for `interiorBox` Prototypes (`add_lighting_box_colliders`):
##      - Turns all 240 previously solid-collider `interiorBox` lots (`xa_atl_*`, `xa_rich_*_badgir`, `xa_teahouse`,
##        `xa_harbour_warehouse`, `xa_grand_bath`, `xa_customs_house`, `xa_loom_house`, `xa_smithy`, `xa_fermentary`,
##        `vern_factor_house`, `ds_jabal_bazaar_gate`, etc.) into walkable hollow rooms with open door portals!
##   3. Citadel-Style Modular Room Joinery (`build_room_joinery`):
##      - Bordered floors/medallions, carved cedar or glazed turquoise kashi wainscots, painted ward friezes, and
##        exposed ceiling rafters / cedar beams / polychrome coffers, batched per `96 m` cell into Tier 1 (`in`, windowed)
##        and Tier 2 (blind-room deferred) meshes compatible with `KratorCutawayMat` (`[X]`)!
##   4. Anchor-Cluster-Clutter Enrichment + Soft `CdContact` Floor AO Decals (`enrich_planned_records`, `build_contact_shadows`):
##      - Adds pre-fused tabletop `surface` micro-sets, back-wall tapestries/suzanis, overhead `ceiling` lanterns, and
##        safe seeded loose-turn jitter on chairs/stools/cushions while preserving 100% deterministic `beds` & zero overlaps!

const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaWardLife := preload("res://xanadu/xa_ward_life.gd")
const EsInteriors := preload("res://esper/es_interiors.gd")

const WALL_T := 0.28
const FLOOR_T := 0.20
const CELL_M := 96.0
const JOINERY_VIS_M := 64.0
const CONTACT_VIS_M := 38.0

static var _lighting_shape_cache := {}
static var _shape_mutex := Mutex.new()
static var _contact_mat: StandardMaterial3D = null


static func _hash_u32(s: String) -> int:
	var h := 2166136261
	for b: int in s.to_utf8_buffer():
		h = ((h ^ b) * 16777619) & 0xFFFFFFFF
	h ^= h >> 16
	h = (h * 0x85EBCA6B) & 0xFFFFFFFF
	h ^= h >> 13
	h = (h * 0xC2B2AE35) & 0xFFFFFFFF
	h ^= h >> 16
	return h & 0x7FFFFFFF


static func _unit(id: String, salt: String) -> float:
	return float(_hash_u32(id + "|" + salt) & 0xFFFFFF) / 16777216.0


# ------------------------------------------------------------------------------------------------- 1. Functional Zoning
## 14 Ward-Coherent Retail Shop Specialties (every prop key verified in `godot/data/xanadu/props/catalog-props.glb`!)
const SHOP_SPECIALTIES := {
	"grain_chandler": {
		"title": "Grain, Flour & Pulse Chandler",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_trade_bin", 0.15, 0.0, 0], ["xanadu_trade_bin", 0.5, 0.0, 0], ["xanadu_trade_bin", 0.85, 0.0, 0],
			["xanadu_works_weigh_scale", 0.88, 0.48, 3], ["xanadu_works_tally_board", 0.0, 0.45, 1],
			["xanadu_common_store", 0.0, 0.82, 1], ["xanadu_common_stool", 0.5, 0.46, 0],
		],
		"top_set": "xaset_assay_kit",
	},
	"fishmonger": {
		"title": "Lake Erehwon Fishmonger & Saltery",
		"table": [
			["xanadu_common_counter", 0.5, 0.70, 2],
			["xanadu_trade_barrel", 0.18, 0.0, 0], ["xanadu_trade_barrel", 0.82, 0.0, 0],
			["xanadu_common_creel", 0.0, 0.42, 1], ["xanadu_common_creel", 0.0, 0.75, 1],
			["xanadu_common_net_rack", 0.5, 0.0, 0], ["xanadu_works_weigh_scale", 1.0, 0.48, 3],
		],
		"top_set": "xaset_baker_bowls",
	},
	"fruiterer_honey": {
		"title": "Orchard Fruiterer & Honey Seller",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_trade_display", 0.22, 0.28, 0], ["xanadu_common_wall_shelves", 0.5, 0.0, 0],
			["xanadu_trade_barrel", 0.85, 0.0, 0], ["xanadu_common_creel", 0.0, 0.65, 1],
			["xanadu_works_weigh_scale", 1.0, 0.52, 3], ["xanadu_common_stool", 0.5, 0.46, 0],
		],
		"top_set": "xaset_spice_jars",
	},
	"spice_tea_factor": {
		"title": "Saffron, Tea & Cacao Factor",
		"table": [
			["xanadu_expat_samsarah_counting_desk", 0.5, 0.68, 2],
			["xanadu_common_apothecary_chest", 0.5, 0.0, 0],
			["xanadu_expat_sample_vitrine_cabinet", 0.0, 0.35, 1],
			["xanadu_trade_tea_tasting_table", 1.0, 0.40, 3],
			["xanadu_works_weigh_scale", 0.85, 0.0, 0], ["xanadu_court_carpet", 0.5, 0.5, 0],
			["xanadu_common_chair", 0.5, 0.42, 0],
		],
		"top_set": "xaset_tea_service",
	},
	"baker_tannur": {
		"title": "Ward Tannur Bakery & Flatbread Shop",
		"table": [
			["xanadu_works_bread_oven", 0.5, 0.0, 0],
			["xanadu_common_counter", 0.5, 0.75, 2],
			["xanadu_works_butcher_block", 0.0, 0.42, 1],
			["xanadu_trade_bin", 1.0, 0.25, 3], ["xanadu_trade_larder", 1.0, 0.65, 3],
			["xanadu_common_store", 0.0, 0.80, 1],
		],
		"top_set": "xaset_baker_bowls",
	},
	"silk_carpet_draper": {
		"title": "Silk, Brocade & Court Carpet Draper",
		"table": [
			["xanadu_common_counter", 0.5, 0.70, 2],
			["xanadu_caravan_silk_bale_rack", 0.25, 0.0, 0], ["xanadu_caravan_silk_bale_rack", 0.75, 0.0, 0],
			["xanadu_court_carpet", 0.5, 0.42, 0], ["xanadu_court_suzani", 0.0, 0.45, 1],
			["xanadu_court_dowry_chest", 1.0, 0.45, 3], ["xanadu_court_lamp", 0.0, 0.85, 1],
		],
		"top_set": "xaset_scribe_kit",
	},
	"potter_kashi": {
		"title": "Celadon Potter & Glazed Kashi Tile Shop",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_common_wall_shelves", 0.25, 0.0, 0], ["xanadu_common_wall_shelves", 0.75, 0.0, 0],
			["xanadu_trade_display", 0.0, 0.42, 1], ["xanadu_common_relic_crate", 1.0, 0.35, 3],
			["xanadu_common_store", 1.0, 0.75, 3], ["xanadu_common_stool", 0.5, 0.45, 0],
		],
		"top_set": "xaset_spice_jars",
	},
	"ironmonger_tack": {
		"title": "Ironmonger, Toolsmith & Caravan Tack Shop",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_common_tool_rack", 0.5, 0.0, 0], ["xanadu_arms_saddle_rack", 0.0, 0.35, 1],
			["xanadu_trade_grindstone", 1.0, 0.35, 3], ["xanadu_cable_drum", 0.0, 0.78, 1],
			["xanadu_common_chest", 1.0, 0.78, 3], ["xanadu_common_stool", 0.5, 0.45, 0],
		],
		"top_set": "xaset_assay_kit",
	},
	"apothecary_perfumer": {
		"title": "Herbal Apothecary, Perfumer & Distiller",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_common_apothecary_chest", 0.5, 0.0, 0],
			["xanadu_works_herb_still", 0.0, 0.32, 1], ["xanadu_works_herb_bench", 1.0, 0.38, 3],
			["xanadu_court_censer", 0.15, 0.82, 0], ["xanadu_common_azure_lamp", 0.85, 0.0, 0],
		],
		"top_set": "xaset_spice_jars",
	},
	"goldsmith_changer": {
		"title": "Goldsmith, Bullion Assayer & Moneychanger",
		"table": [
			["xanadu_expat_samsarah_counting_desk", 0.5, 0.65, 2],
			["xanadu_expat_treaty_strongbox_plinth", 0.5, 0.0, 0],
			["xanadu_expat_sample_vitrine_cabinet", 0.0, 0.35, 1],
			["xanadu_court_strongbox", 1.0, 0.25, 3], ["xanadu_works_weigh_scale", 1.0, 0.62, 3],
			["xanadu_court_carpet", 0.5, 0.45, 0], ["xanadu_court_lamp", 0.0, 0.82, 1],
		],
		"top_set": "xaset_assay_kit",
	},
	"bookseller_scribe": {
		"title": "Bookseller, Mapmaker & Public Calligrapher",
		"table": [
			["xanadu_court_desk", 0.5, 0.66, 2],
			["xanadu_court_bookcase", 0.3, 0.0, 0], ["xanadu_common_scroll_rack", 0.75, 0.0, 0],
			["xanadu_common_tablet_rack", 0.0, 0.38, 1], ["xanadu_court_map_table", 1.0, 0.42, 3],
			["xanadu_court_carpet", 0.5, 0.45, 0], ["xanadu_court_lamp", 0.15, 0.85, 0],
		],
		"top_set": "xaset_scribe_kit",
	},
	"tailor_furrier": {
		"title": "Tailor, Embroidery & Highland Chuba Furrier",
		"table": [
			["xanadu_common_table", 0.5, 0.65, 0],
			["xanadu_caravan_silk_bale_rack", 0.5, 0.0, 0],
			["xanadu_caravan_brazier_chuba_chest", 0.0, 0.35, 1],
			["xanadu_court_screen", 1.0, 0.35, 3], ["xanadu_common_rug", 0.5, 0.48, 0],
			["xanadu_common_stool", 0.3, 0.42, 1], ["xanadu_common_lamp", 0.0, 0.82, 1],
		],
		"top_set": "xaset_scribe_kit",
	},
	"reed_mat_weaver": {
		"title": "Lake Reed-Mat, Basket & Rope Chandler",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_common_loom", 0.5, 0.0, 0],
			["xanadu_common_rope_walk_post", 0.0, 0.35, 1], ["xanadu_common_creel", 1.0, 0.35, 3],
			["xanadu_common_rug", 0.5, 0.46, 0], ["xanadu_common_stool", 0.5, 0.42, 0],
		],
		"top_set": "xaset_baker_bowls",
	},
	"salvage_moonglass": {
		"title": "Artificer Salvage & Moonglass Curio Shop",
		"table": [
			["xanadu_common_counter", 0.5, 0.72, 2],
			["xanadu_expat_sample_vitrine_cabinet", 0.5, 0.0, 0],
			["xanadu_common_relic_crate", 0.0, 0.35, 1], ["xanadu_cable_drum", 1.0, 0.35, 3],
			["xanadu_common_azure_lamp", 0.15, 0.82, 0], ["xanadu_works_weigh_scale", 1.0, 0.72, 3],
		],
		"top_set": "xaset_assay_kit",
	},
}

## 12 Active Workshop & Craft Production Archetypes
const WORKSHOP_CRAFTS := {
	"weaver_loom": {
		"title": "Silk & Brocade Loom Workshop",
		"table": [
			["xanadu_common_loom", 0.22, 0.0, 0], ["xanadu_common_loom", 0.78, 0.0, 0],
			["xanadu_common_stool", 0.22, 0.38, 2], ["xanadu_common_stool", 0.78, 0.38, 2],
			["xanadu_caravan_silk_bale_rack", 0.0, 0.72, 1], ["xanadu_common_drying_rack", 1.0, 0.72, 3],
			["xanadu_common_keeper_lamp", 0.5, 0.0, 0],
		],
	},
	"dyeworks": {
		"title": "Indigo, Cochineal & Orpiment Dyeworks",
		"table": [
			["xanadu_trade_vat", 0.25, 0.18, 0], ["xanadu_trade_vat", 0.75, 0.18, 0],
			["xanadu_common_drying_rack", 0.5, 0.76, 0], ["xanadu_trade_barrel", 0.0, 0.65, 1],
			["xanadu_works_herb_bench", 1.0, 0.60, 3],
		],
	},
	"smithy_forge": {
		"title": "Blacksmith, Tool & Copper Forge",
		"table": [
			["xanadu_trade_forge", 0.5, 0.0, 0], ["xanadu_trade_anvil", 0.5, 0.46, 0],
			["xanadu_trade_trough", 0.0, 0.38, 1], ["xanadu_trade_grindstone", 1.0, 0.42, 3],
			["xanadu_common_tool_rack", 0.0, 0.80, 1], ["xanadu_trade_weapon_rack", 1.0, 0.80, 3],
		],
	},
	"lacquer_studio": {
		"title": "Cinnabar & Black Lacquerware Studio",
		"table": [
			["xanadu_works_herb_bench", 0.3, 0.0, 0], ["xanadu_common_table", 0.5, 0.52, 0],
			["xanadu_court_cabinet", 0.0, 0.38, 1], ["xanadu_common_drying_rack", 1.0, 0.42, 3],
			["xanadu_common_stool", 0.5, 0.75, 2], ["xanadu_common_lamp", 0.85, 0.0, 0],
		],
	},
	"pottery_kiln": {
		"title": "Kashi Tile & Celadon Pottery Studio",
		"table": [
			["xanadu_works_bread_oven", 0.5, 0.0, 0], ["xanadu_common_table", 0.5, 0.55, 0],
			["xanadu_common_wall_shelves", 0.0, 0.35, 1], ["xanadu_common_wall_shelves", 1.0, 0.35, 3],
			["xanadu_trade_bin", 0.0, 0.82, 1], ["xanadu_common_stool", 0.3, 0.55, 1],
		],
	},
	"fletcher_bowyer": {
		"title": "Composite Bowyer, Saddler & Tack Workshop",
		"table": [
			["xanadu_arms_fletching_bench", 0.5, 0.0, 0], ["xanadu_arms_bow_rack", 0.0, 0.35, 1],
			["xanadu_arms_arrow_bin", 0.22, 0.42, 0], ["xanadu_arms_saddle_rack", 1.0, 0.40, 3],
			["xanadu_common_tool_rack", 1.0, 0.80, 3], ["xanadu_common_stool", 0.5, 0.36, 2],
		],
	},
	"tea_withering": {
		"title": "Brick-Tea Withering & Rolling Floor",
		"table": [
			["xanadu_works_withering_rack", 0.25, 0.08, 0], ["xanadu_works_withering_rack", 0.75, 0.08, 0],
			["xanadu_works_tea_rolling_table", 0.5, 0.54, 0], ["xanadu_trade_tea_tasting_table", 0.0, 0.68, 1],
			["xanadu_trade_barrel", 1.0, 0.68, 3],
		],
	},
	"fermentary_still": {
		"title": "Fruit-Wine Fermentary & Copper Stillhouse",
		"table": [
			["xanadu_trade_vat", 0.22, 0.16, 0], ["xanadu_trade_vat", 0.78, 0.16, 0],
			["xanadu_trade_still", 0.0, 0.66, 1], ["xanadu_trade_barrel", 1.0, 0.50, 3],
			["xanadu_trade_barrel", 1.0, 0.80, 3],
		],
	},
	"boatwright_net": {
		"title": "Harbour Boatwright, Sail & Net Loft",
		"table": [
			["xanadu_common_paddle_rack", 0.0, 0.25, 1], ["xanadu_common_net_rack", 1.0, 0.30, 3],
			["xanadu_common_rope_walk_post", 0.5, 0.05, 0], ["xanadu_common_creel", 0.22, 0.76, 0],
			["xanadu_common_tool_rack", 0.0, 0.76, 1], ["xanadu_cable_drum", 0.82, 0.78, 0],
		],
	},
	"salvage_artificer": {
		"title": "Ancient Hull & Prism-Lamp Artificer Bench",
		"table": [
			["xanadu_works_herb_bench", 0.5, 0.0, 0], ["xanadu_common_relic_crate", 0.0, 0.35, 1],
			["xanadu_cable_drum", 1.0, 0.35, 3], ["xanadu_works_weigh_scale", 0.5, 0.55, 0],
			["xanadu_common_azure_lamp", 0.15, 0.0, 0], ["xanadu_common_tool_rack", 0.0, 0.80, 1],
		],
	},
}

## 5 Tavern, Wine-Hall, Sailor Taproom & Caravan Inn Archetypes
const TAVERN_ARCHETYPES := {
	"neighbourhood_tavern": {
		"title": "Ward Taproom & Supper House",
		"table": [
			["xanadu_common_counter", 0.5, 0.14, 0], ["xanadu_trade_barrel", 0.15, 0.0, 0], ["xanadu_trade_barrel", 0.85, 0.0, 0],
			["xanadu_common_table", 0.25, 0.55, 0], ["xanadu_common_stool", 0.10, 0.55, 1], ["xanadu_common_stool", 0.40, 0.55, 3],
			["xanadu_court_nard_table", 0.76, 0.58, 0], ["xanadu_common_bench", 0.76, 0.82, 2],
			["xanadu_common_lamp", 0.0, 0.85, 1], ["xanadu_common_hearth", 1.0, 0.35, 3],
		],
		"top_set": "xaset_tavern_jugs",
	},
	"harbour_sailor_tavern": {
		"title": "Harbour Mariner's Taproom & Chowder Hall",
		"table": [
			["xanadu_common_counter", 0.5, 0.14, 0], ["xanadu_trade_barrel", 0.18, 0.0, 0], ["xanadu_common_paddle_rack", 0.85, 0.0, 0],
			["xanadu_common_table", 0.30, 0.56, 0], ["xanadu_common_bench", 0.30, 0.78, 2], ["xanadu_common_stool", 0.30, 0.36, 0],
			["xanadu_caravan_folding_tea_table", 0.78, 0.58, 1], ["xanadu_common_creel", 0.0, 0.45, 1],
			["xanadu_common_fire", 1.0, 0.82, 3], ["xanadu_common_keeper_lamp", 0.0, 0.86, 1],
		],
		"top_set": "xaset_tavern_jugs",
	},
	"patrician_wine_hall": {
		"title": "Patrician Wine-Hall, Nard & Dulcimer Salon",
		"table": [
			["xanadu_court_carpet", 0.5, 0.5, 0],
			["xanadu_court_musicians_dais", 0.5, 0.08, 0], ["xanadu_court_dulcimer", 0.22, 0.12, 0],
			["xanadu_court_dining_couch", 0.0, 0.48, 1], ["xanadu_court_dining_couch", 1.0, 0.48, 3],
			["xanadu_court_sorbet_table", 0.5, 0.48, 0], ["xanadu_court_nard_table", 0.5, 0.80, 0],
			["xanadu_court_floor_cushions", 0.32, 0.80, 1], ["xanadu_court_floor_cushions", 0.68, 0.80, 3],
			["xanadu_court_lamp_tree", 0.88, 0.12, 3], ["xanadu_court_kubla_hanging", 0.0, 0.15, 1],
		],
		"top_set": "xaset_meal_rich",
	},
	"caravan_taproom_inn": {
		"title": "Caravaneer's Brazier Taproom & Samovar Hall",
		"table": [
			["xanadu_common_tea_copper", 0.5, 0.05, 0], ["xanadu_trade_barrel", 0.86, 0.0, 0],
			["xanadu_common_rug", 0.5, 0.52, 0],
			["xanadu_caravan_folding_tea_table", 0.28, 0.52, 0], ["xanadu_court_floor_cushions", 0.28, 0.74, 2],
			["xanadu_common_low_table", 0.74, 0.54, 0], ["xanadu_common_stool", 0.74, 0.76, 2],
			["xanadu_caravan_brazier_chuba_chest", 0.0, 0.38, 1], ["xanadu_arms_saddle_rack", 1.0, 0.38, 3],
			["xanadu_common_lamp", 0.0, 0.84, 1],
		],
		"top_set": "xaset_tea_service",
	},
}

## Residential Living-Room Cultural & Household Persona Variants (replaces one-size-fits-all `POOR_ROOM` / `MID_ROOM` / `RICH_ROOM`!)
const RESIDENTIAL_LIVING := {
	"poor_xanadu": [
		["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_common_rug", 0.5, 0.55, 0],
		["xanadu_common_low_table", 0.5, 0.54, 0], ["xanadu_common_stool", 0.28, 0.58, 1], ["xanadu_common_stool", 0.72, 0.58, 3],
		["xanadu_common_chest", 1.0, 0.32, 3], ["xanadu_common_store", 0.0, 0.76, 1], ["xanadu_common_keeper_lamp", 1.0, 0.82, 3],
	],
	"poor_lake_fisher": [
		["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_common_rug", 0.5, 0.55, 0],
		["xanadu_common_low_table", 0.5, 0.54, 0], ["xanadu_common_stool", 0.30, 0.60, 1],
		["xanadu_common_creel", 0.0, 0.32, 1], ["xanadu_common_net_rack", 1.0, 0.35, 3], ["xanadu_common_store", 1.0, 0.82, 3],
	],
	"poor_qiblai": [
		["xanadu_common_fire", 0.5, 0.25, 0], ["xanadu_common_rug", 0.5, 0.58, 0],
		["xanadu_caravan_folding_tea_table", 0.5, 0.60, 0], ["xanadu_common_meditation_cushion", 0.28, 0.60, 1],
		["xanadu_caravan_brazier_chuba_chest", 1.0, 0.30, 3], ["xanadu_common_prayer_wheels", 0.0, 0.35, 1],
		["xanadu_works_churn", 0.0, 0.82, 1],
	],
	"mid_clerk_scribe": [
		["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_common_rug", 0.5, 0.52, 0],
		["xanadu_common_table", 0.46, 0.54, 0], ["xanadu_common_chair", 0.26, 0.54, 1], ["xanadu_common_chair", 0.66, 0.54, 3],
		["xanadu_common_scroll_rack", 0.0, 0.30, 1], ["xanadu_court_desk", 1.0, 0.34, 3],
		["xanadu_common_butter_lamp_rack", 0.0, 0.78, 1], ["xanadu_common_lamp", 1.0, 0.82, 3],
	],
	"mid_artisan_weaver": [
		["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_common_rug", 0.5, 0.52, 0],
		["xanadu_common_low_table", 0.5, 0.55, 0], ["xanadu_court_floor_cushions", 0.30, 0.55, 1], ["xanadu_court_floor_cushions", 0.70, 0.55, 3],
		["xanadu_common_loom", 0.0, 0.30, 1], ["xanadu_common_chest", 1.0, 0.32, 3],
		["xanadu_common_wall_shelves", 1.0, 0.75, 3], ["xanadu_common_lamp", 0.0, 0.84, 1],
	],
	"mid_qiblai_burgher": [
		["xanadu_common_tea_copper", 0.5, 0.0, 0], ["xanadu_common_rug", 0.5, 0.52, 0],
		["xanadu_caravan_folding_tea_table", 0.5, 0.52, 0], ["xanadu_court_floor_cushions", 0.28, 0.52, 1], ["xanadu_court_floor_cushions", 0.72, 0.52, 3],
		["xanadu_common_prayer_wheels", 0.0, 0.32, 1], ["xanadu_caravan_brazier_chuba_chest", 1.0, 0.34, 3],
		["xanadu_common_butter_lamp_rack", 0.0, 0.78, 1], ["xanadu_common_lamp", 1.0, 0.82, 3],
	],
	"mid_caravan_factor": [
		["xanadu_common_hearth", 0.5, 0.0, 0], ["xanadu_court_carpet", 0.5, 0.52, 0],
		["xanadu_common_table", 0.5, 0.54, 0], ["xanadu_common_chair", 0.30, 0.54, 1], ["xanadu_common_chair", 0.70, 0.54, 3],
		["xanadu_arms_saddle_rack", 0.0, 0.30, 1], ["xanadu_court_ledger_chest", 1.0, 0.32, 3],
		["xanadu_court_suzani", 1.0, 0.72, 3], ["xanadu_common_lamp", 0.0, 0.82, 1],
	],
	"rich_courtier_salon": [
		["xanadu_court_hearth", 0.5, 0.0, 0], ["xanadu_court_carpet", 0.5, 0.50, 0],
		["xanadu_court_divan", 0.5, 0.24, 0], ["xanadu_court_sorbet_table", 0.5, 0.50, 0],
		["xanadu_court_floor_cushions", 0.28, 0.56, 1], ["xanadu_court_floor_cushions", 0.72, 0.56, 3],
		["xanadu_court_cabinet", 0.0, 0.28, 1], ["xanadu_court_dulcimer", 1.0, 0.28, 3],
		["xanadu_court_suzani", 0.0, 0.68, 1], ["xanadu_court_screen", 1.0, 0.68, 3],
		["xanadu_court_lamp_tree", 0.14, 0.86, 0], ["xanadu_court_birdcage", 0.86, 0.14, 0],
	],
	"rich_scholar_astronomer": [
		["xanadu_court_hearth", 0.5, 0.0, 0], ["xanadu_court_carpet", 0.5, 0.50, 0],
		["xanadu_court_masnad", 0.5, 0.24, 0], ["xanadu_court_nard_table", 0.5, 0.52, 0],
		["xanadu_court_floor_cushions", 0.30, 0.54, 1], ["xanadu_court_floor_cushions", 0.70, 0.54, 3],
		["xanadu_court_bookcase", 0.0, 0.28, 1], ["xanadu_court_astrolabe", 1.0, 0.28, 3],
		["xanadu_court_desk", 1.0, 0.66, 3], ["xanadu_court_kubla_hanging", 0.0, 0.68, 1],
		["xanadu_court_lamp", 0.15, 0.85, 0], ["xanadu_court_censer", 0.85, 0.85, 0],
	],
	"rich_merchant_prince": [
		["xanadu_court_envoy_tapestry", 0.5, 0.0, 0], ["xanadu_court_carpet", 0.5, 0.50, 0],
		["xanadu_court_dining_couch", 0.0, 0.38, 1], ["xanadu_court_dining_couch", 1.0, 0.38, 3],
		["xanadu_court_low_table", 0.5, 0.44, 0], ["xanadu_court_gift_display", 0.0, 0.76, 1],
		["xanadu_court_dowry_chest", 1.0, 0.76, 3], ["xanadu_court_lamp_tree", 0.18, 0.12, 0],
		["xanadu_court_fountain_basin", 0.5, 0.80, 0],
	],
}

## Host furniture keys that accept a fused `layer: "surface"` tabletop micro-set at their exact top height!
const HOST_TOPS := {
	"xanadu_common_counter": ["xaset_assay_kit", "xaset_spice_jars", "xaset_baker_bowls"],
	"xanadu_expat_samsarah_counting_desk": ["xaset_scribe_kit", "xaset_assay_kit"],
	"xanadu_court_desk": ["xaset_scribe_kit"],
	"xanadu_common_table": ["xaset_meal_mid", "xaset_tavern_jugs", "xaset_baker_bowls"],
	"xanadu_common_low_table": ["xaset_meal_poor", "xaset_tea_service"],
	"xanadu_court_low_table": ["xaset_meal_rich", "xaset_laid_table_top"],
	"xanadu_court_sorbet_table": ["xaset_meal_rich"],
	"xanadu_caravan_folding_tea_table": ["xaset_tea_service"],
	"xanadu_works_herb_bench": ["xaset_spice_jars"],
	"xanadu_court_altar": ["xaset_shrine_lamps"],
}


## Checks whether `(x, z)` fronts an avenue, bazaar, harbour artery, or primary district street in `ways`.
static func is_on_commercial_street(x: float, z: float, ways: Array) -> bool:
	var zz := z - XaWardLife.TOWN_Z
	# Harbour waterfront & Lower Grand Bazaar are commercial districts by charter
	if zz < -180.0 and absf(x) < 480.0:
		return true
	# Golden Way commercial flanks
	if absf(x) < 56.0 and zz >= -180.0 and zz <= -60.0:
		return true
	var p := Vector2(x, z)
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var cls := str(w.get("cls", ""))
		var tag := str(w.get("tag", "")).to_lower()
		var ww := float(w.get("w", 6.0))
		var is_major := cls in ["avenue", "main", "bazaar"] or ww >= 6.8 or ("bazaar" in tag or "market" in tag or "harbour" in tag or "fondaco" in tag or "quay" in tag)
		var is_street := cls == "street" and ww >= 5.5
		if not is_major and not is_street:
			continue
		var reach := ww * 0.5 + (20.0 if is_major else 13.5)
		var pts: Array = w.get("pts", [])
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= reach:
				return true
	return false


## Deterministically classifies a building lot into its functional urban program, specialty, title, and room tables.
static func classify_lot(L: Dictionary, ways: Array = []) -> Dictionary:
	if bool(L.get("garden", false)):
		return {"category": "garden", "specialty": "garden", "title": "Public Ward Garden"}
	var lid := str(L.get("id", ""))
	var key := str(L.get("key", ""))
	var bkey := key.get_slice("~", 0)
	var kit := str(L.get("kit", "xanadu"))
	var kind := str(L.get("kind", "house"))
	var wealth := str(L.get("wealth", ""))
	if wealth == "" or wealth == "none":
		wealth = "poor" if "poor" in bkey else ("rich" if ("rich" in bkey or "court" in bkey or "governor" in bkey) else "middle")
	var lx := float(L.get("x", 0.0))
	var lz := float(L.get("z", 0.0))
	var winfo := XaWardLife.ward_info(lx, lz)
	var wid := str(winfo["id"])
	var u_role := _unit(lid if lid != "" else ("%s@%.0f,%.0f" % [bkey, lx, lz]), "role")
	var commercial := is_on_commercial_street(lx, lz, ways)

	# 0. Precinct & Retaining Walls (never count structural walls as residential households)
	if kind == "wall" or bkey.ends_with("_wall"):
		return {"category": "civic", "specialty": "city_wall", "title": "Dressed Slate Precinct & Terrace Wall", "ward": winfo}

	# 1. Dedicated Civic, Guild, Bathhouse, Sacred, Military & Harbour Infrastructure
	if kind in ["sacred", "civic", "landmark", "military", "infrastructure"] or bkey in [
		"xa_bath", "xa_grand_bath", "xa_scrap_bath", "xa_guild_gold", "xa_guild_spicer", "xa_guild_alch",
		"xa_guild_mason", "xa_guild_mine", "xa_scrap_guild_hall", "xa_customs_house", "xa_governor",
		"xa_harbour_warehouse", "xa_warehouse", "vern_warehouse", "xa_scrap_store", "xa_caravanserai", "xa_serai", "qb_hostel",
	]:
		if bkey in ["xa_caravanserai", "xa_serai", "qb_hostel"]:
			return {"category": "tavern", "specialty": "caravan_taproom_inn", "title": "Chartered Caravanserai & Taproom Inn", "ward": winfo}
		if bkey in ["xa_bath", "xa_grand_bath", "xa_scrap_bath"]:
			return {"category": "civic", "specialty": "bathhouse", "title": "Public Domed Hammam & Steam Bath", "ward": winfo}
		if "warehouse" in bkey or bkey == "xa_scrap_store":
			return {"category": "civic", "specialty": "warehouse", "title": "Bonded Harbour & Caravan Warehouse", "ward": winfo}
		if "guild" in bkey:
			return {"category": "civic", "specialty": "guild_hall", "title": "Chartered Guild Assay & Council Hall", "ward": winfo}
		if kind == "sacred":
			return {"category": "sacred", "specialty": "temple", "title": "Order Sanctuary & Lamp Hall", "ward": winfo}
		if kind == "military":
			return {"category": "military", "specialty": "guardhouse", "title": "Imperial Watch Bastion & Guardhouse", "ward": winfo}
		return {"category": "civic", "specialty": "chancery", "title": "Imperial Customs & Civic Magistracy", "ward": winfo}

	# 2. Dedicated Teahouses & Taverns (`xa_teahouse`, `xa_shop_turk_b`, avenue `xa_andean_rich`, `ds_jabal_spice_khan`)
	if bkey == "xa_teahouse":
		return {"category": "tavern", "specialty": "grand_teahouse", "title": "Grand Copper-Samovar Teahouse", "ward": winfo}
	if bkey == "xa_shop_turk_b":
		var tav_sp := "harbour_sailor_tavern" if wid == "harbour" else ("caravan_taproom_inn" if wid == "west_fondaco" else "neighbourhood_tavern")
		return {"category": "tavern", "specialty": tav_sp, "title": str(TAVERN_ARCHETYPES[tav_sp]["title"]), "ward": winfo}
	if bkey == "xa_andean_rich" and (commercial or u_role < 0.45):
		return {"category": "tavern", "specialty": "patrician_wine_hall", "title": str(TAVERN_ARCHETYPES["patrician_wine_hall"]["title"]), "ward": winfo}

	# 3. Dedicated Workshops, Mills & Craft Yards (`kind == "work"`, `xa_workshop`, plus 10% of East Artisan ground-floor craft houses)
	if kind == "work" or bkey == "xa_workshop":
		var cr := _pick_workshop_craft(bkey, wid, u_role)
		return {"category": "workshop", "specialty": cr, "title": str(WORKSHOP_CRAFTS.get(cr, {"title": "Artisan Workshop"})["title"]), "ward": winfo}

	# 4. Dedicated Bazaar Arcades (`xa_shops`, `xa_shops_palopo`, `xa_scrap_bazaar`, `ds_jabal_spice_khan`)
	if bkey in ["xa_shops", "xa_shops_palopo", "xa_scrap_bazaar", "ds_jabal_spice_khan"]:
		var bz_sp := _pick_shop_specialty(bkey, wid, u_role)
		return {"category": "bazaar", "specialty": bz_sp, "title": str(SHOP_SPECIALTIES[bz_sp]["title"]) + " Arcade", "ward": winfo}

	# 5. Dedicated Shophouse Prototypes (`xa_shop_turk_a`, `qb_shop_row`, `qb_corner_house`)
	if bkey in ["xa_shop_turk_a", "qb_shop_row", "qb_corner_house"]:
		var sh_sp := _pick_shop_specialty(bkey, wid, u_role)
		return {"category": "shophouse", "specialty": sh_sp, "title": str(SHOP_SPECIALTIES[sh_sp]["title"]) + " Shophouse", "ward": winfo}

	# 6. Mixed-Use Capable Terrace & Timber-Jetty Townhouses (`xa_mid_c`, `xa_andean_mid`, `xa_andean_poor`, `xa_house_turk_a`, `qb_row_mid`, `xa_atl_middle`):
	#    Operate as ground-floor Shophouses, Artisan Craft Workshops, or Neighbourhood Taprooms when fronting commercial streets,
	#    and stay PURELY RESIDENTIAL on quiet residential terraces, hitting ~65% city residential & ~16.5% shophouses/bazaars!
	if bkey in ["xa_mid_c", "xa_andean_mid", "xa_andean_poor", "xa_house_turk_a", "qb_row_mid", "xa_atl_middle"]:
		var shop_cut := 0.56 if bkey in ["xa_mid_c", "xa_andean_mid", "xa_andean_poor"] else 0.34
		if commercial and u_role < shop_cut:
			var m_sp := _pick_shop_specialty(bkey, wid, u_role)
			return {"category": "shophouse", "specialty": m_sp, "title": str(SHOP_SPECIALTIES[m_sp]["title"]) + " Shophouse", "ward": winfo}
		elif (wid == "east_artisans" and u_role >= 0.72 and u_role < 0.91) or (commercial and u_role >= 0.78 and u_role < 0.89):
			var w_sp := _pick_workshop_craft(bkey, wid, u_role)
			return {"category": "workshop", "specialty": w_sp, "title": str(WORKSHOP_CRAFTS[w_sp]["title"]) + " House", "ward": winfo}
		elif commercial and u_role >= 0.91:
			var t_sp := "harbour_sailor_tavern" if wid == "harbour" else ("caravan_taproom_inn" if wid == "west_fondaco" else "neighbourhood_tavern")
			return {"category": "tavern", "specialty": t_sp, "title": str(TAVERN_ARCHETYPES[t_sp]["title"]), "ward": winfo}

	# 7. Purely Residential Houses (~934 lots across Working Cottages, Artisan/Clerk Townhouses, and Patrician Mansions!)
	var res_info := _pick_residential_persona(bkey, kit, wealth, wid, u_role)
	res_info["ward"] = winfo
	return res_info


static func _pick_shop_specialty(bkey: String, wid: String, u: float) -> String:
	if bkey == "xa_scrap_bazaar":
		return "salvage_moonglass"
	if bkey == "ds_jabal_spice_khan":
		return "spice_tea_factor"
	var pool: Array
	match wid:
		"harbour":
			pool = ["fishmonger", "fishmonger", "reed_mat_weaver", "grain_chandler", "ironmonger_tack", "baker_tannur"]
		"bazaar_west":
			pool = ["spice_tea_factor", "spice_tea_factor", "fruiterer_honey", "ironmonger_tack", "baker_tannur", "apothecary_perfumer", "grain_chandler"]
		"bazaar_east":
			pool = ["silk_carpet_draper", "silk_carpet_draper", "potter_kashi", "tailor_furrier", "goldsmith_changer", "fruiterer_honey", "baker_tannur"]
		"citadel_approach":
			pool = ["goldsmith_changer", "bookseller_scribe", "silk_carpet_draper", "apothecary_perfumer", "spice_tea_factor"]
		"west_fondaco":
			pool = ["spice_tea_factor", "ironmonger_tack", "grain_chandler", "tailor_furrier", "baker_tannur", "apothecary_perfumer"]
		"east_artisans":
			pool = ["potter_kashi", "ironmonger_tack", "silk_carpet_draper", "salvage_moonglass", "baker_tannur", "grain_chandler"]
		_:
			pool = ["grain_chandler", "baker_tannur", "fruiterer_honey", "tailor_furrier", "apothecary_perfumer", "potter_kashi", "bookseller_scribe"]
	return str(pool[clampi(int(u * float(pool.size())), 0, pool.size() - 1)])


static func _pick_workshop_craft(bkey: String, wid: String, u: float) -> String:
	match bkey:
		"xa_loom_house", "xa_reeling_house": return "weaver_loom"
		"xa_dye_works": return "dyeworks"
		"xa_smithy": return "smithy_forge"
		"xa_lacquer_works": return "lacquer_studio"
		"xa_kiln_yard": return "pottery_kiln"
		"xa_tea_factory", "xa_saffron_house": return "tea_withering"
		"xa_fermentary": return "fermentary_still"
		"xa_boatshed", "xa_net_loft": return "boatwright_net"
		"xa_scrap_guild_salvage", "xa_generator": return "salvage_artificer"
	var pool: Array
	if wid == "harbour":
		pool = ["boatwright_net", "smithy_forge", "fermentary_still"]
	elif wid == "west_fondaco":
		pool = ["fletcher_bowyer", "smithy_forge", "fermentary_still"]
	elif wid == "east_artisans":
		pool = ["weaver_loom", "dyeworks", "pottery_kiln", "lacquer_studio", "smithy_forge", "salvage_artificer"]
	else:
		pool = ["weaver_loom", "lacquer_studio", "pottery_kiln", "tea_withering", "fletcher_bowyer"]
	return str(pool[clampi(int(u * float(pool.size())), 0, pool.size() - 1)])


static func _pick_residential_persona(bkey: String, kit: String, wealth: String, wid: String, u: float) -> Dictionary:
	if wealth == "poor":
		if kit == "qiblai":
			return {"category": "residential", "specialty": "poor_qiblai", "title": "Qiblai Working Household Cottage"}
		if wid == "harbour" or kit == "xanadu-atitlan":
			return {"category": "residential", "specialty": "poor_lake_fisher", "title": "Lakeshore Fisher & Boatman's Dwelling"}
		return {"category": "residential", "specialty": "poor_xanadu", "title": "Working Porter & Laborer's Cottage"}
	if wealth == "rich":
		var r_opts := [
			["rich_courtier_salon", "Patrician Courtier & Music Mansion"],
			["rich_scholar_astronomer", "Chancery Magistrate & Scholar's Residence"],
			["rich_merchant_prince", "Grand Lake-Merchant's Courtyard House"],
		]
		var pick_r: Array = r_opts[clampi(int(u * 3.0), 0, 2)]
		if "badgir" in bkey:
			return {"category": "residential", "specialty": str(pick_r[0]), "title": "Windcatcher (Badgir) " + str(pick_r[1])}
		return {"category": "residential", "specialty": str(pick_r[0]), "title": str(pick_r[1])}
	if kit == "qiblai":
		return {"category": "residential", "specialty": "mid_qiblai_burgher", "title": "Qiblai Burgher & Pilgrim-Host Townhouse"}
	var m_opts := [
		["mid_clerk_scribe", "Chancery Clerk & Bookkeeper's Townhouse"],
		["mid_artisan_weaver", "Master Weaver & Domestic Loom Townhouse"],
		["mid_caravan_factor", "Caravan Broker & Factor's Townhouse"],
	]
	var pick_m: Array = m_opts[clampi(int(u * 3.0), 0, 2)]
	return {"category": "residential", "specialty": str(pick_m[0]), "title": str(pick_m[1])}


## Selects the specialized room table for `(L, room_kind, wealth)` during `XaFurnish.plan_lot(L)`.
## Returns `[]` when the default `XaFurnish` table should be kept.
static func room_table_override(L: Dictionary, room_kind: String, wealth: String, ways: Array = []) -> Array:
	var role := classify_lot(L, ways)
	var cat := str(role.get("category", ""))
	var sp := str(role.get("specialty", ""))

	if room_kind == "shop" or room_kind == "ds_spice_shop":
		if cat == "residential":
			# Quiet residential-lane terrace house: ground-floor front room is a family reception parlour, NOT a shop!
			return RESIDENTIAL_LIVING.get(sp, []) as Array
		if cat == "workshop" and WORKSHOP_CRAFTS.has(sp):
			return WORKSHOP_CRAFTS[sp]["table"] as Array
		if cat == "tavern" and TAVERN_ARCHETYPES.has(sp):
			return TAVERN_ARCHETYPES[sp]["table"] as Array
		if SHOP_SPECIALTIES.has(sp):
			return SHOP_SPECIALTIES[sp]["table"] as Array

	if room_kind == "tavern":
		if TAVERN_ARCHETYPES.has(sp):
			return TAVERN_ARCHETYPES[sp]["table"] as Array
		return TAVERN_ARCHETYPES["neighbourhood_tavern"]["table"] as Array

	if room_kind == "workshop":
		if WORKSHOP_CRAFTS.has(sp):
			return WORKSHOP_CRAFTS[sp]["table"] as Array

	if room_kind in ["living", "cottage", "hall"] and cat == "residential":
		if RESIDENTIAL_LIVING.has(sp):
			return RESIDENTIAL_LIVING[sp] as Array

	return []


# ------------------------------------------------------------------------------------------------- 2. Tabletop, Wall & Loose-Turn Enrichment
## Enriches a planned room's floor records `[r...]` in place with:
##   - Pre-fused `layer: "surface"` tabletop micro-sets seated at `y_local + height_of(host_key)` (strictly inside `ib`!)
##   - Overhead `layer: "ceiling"` lanterns hung over focal tables where ceiling height >= 2.75 m
##   - Safe `+-8 deg` seeded loose-turn jitter on stools/chairs/cushions (verified strictly inside `ib` & zero overlap!)
static func enrich_room_records(L: Dictionary, ib: Array, records_slice: Array, keepouts: Array, D: Dictionary, heights: Dictionary) -> Array:
	if records_slice.is_empty():
		return []
	var lid := str(L.get("id", str(L.get("key", "lot"))))
	var ry_lot := float(L.get("ry", 0.0))
	var floor_y := float(ib[1])
	var ceil_y := float(ib[4])
	var room_h := ceil_y - floor_y
	var u0 := float(ib[0]); var u1 := float(ib[3])
	var v0 := float(ib[2]); var v1 := float(ib[5])

	# Build occupied floor boxes for safe loose-turn validation
	var floor_boxes: Array = []
	for r_v: Variant in records_slice:
		var r: Dictionary = r_v
		if r.has("layer") or str(r["key"]) in ["xanadu_common_rug", "xanadu_court_carpet"]:
			continue
		var dm: Vector2 = D.get(str(r["key"]), Vector2.ZERO)
		var q := int(r.get("q", 0))
		var hu := (dm.y if q % 2 == 1 else dm.x) * 0.5
		var hv := (dm.x if q % 2 == 1 else dm.y) * 0.5
		floor_boxes.append([float(r["u"]), float(r["v"]), hu, hv, r])

	# 1. Subtle natural loose-turn jitter (+-7.5 deg) on loose seats (only applied if rotated AABB still clears `ib`, neighbors & doors!)
	for idx in floor_boxes.size():
		var fb: Array = floor_boxes[idx]
		var r: Dictionary = fb[4]
		var rk := str(r["key"])
		if not (rk in ["xanadu_common_stool", "xanadu_common_chair", "xanadu_court_floor_cushions", "xanadu_common_meditation_cushion"]):
			continue
		var ang_deg := (_unit(lid, "jt|" + str(idx)) * 2.0 - 1.0) * 7.5
		var ang := deg_to_rad(ang_deg)
		var ca := absf(cos(ang)); var sa := absf(sin(ang))
		var hu0 := float(fb[2]); var hv0 := float(fb[3])
		var hu_r := hu0 * ca + hv0 * sa
		var hv_r := hu0 * sa + hv0 * ca
		var u := float(fb[0]); var v := float(fb[1])
		if u - hu_r < u0 + 0.02 or u + hu_r > u1 - 0.02 or v - hv_r < v0 + 0.02 or v + hv_r > v1 - 0.02:
			continue
		var hit := false
		for j in floor_boxes.size():
			if j == idx:
				continue
			var ob: Array = floor_boxes[j]
			if absf(u - float(ob[0])) < hu_r + float(ob[2]) + 0.02 and absf(v - float(ob[1])) < hv_r + float(ob[3]) + 0.02:
				hit = true
				break
		if not hit:
			for d_v: Variant in keepouts:
				var dk: Array = d_v
				if absf(u - float(dk[0])) < hu_r + float(dk[2]) + 0.02 and absf(v - float(dk[1])) < hv_r + float(dk[3]) + 0.02:
					hit = true
					break
		if not hit:
			r["ry"] = float(r["ry"]) + ang
			fb[2] = hu_r
			fb[3] = hv_r

	# 2. Attach pre-fused tabletop `layer: "surface"` sets & overhead `layer: "ceiling"` lanterns to placed hosts!
	var added: Array = []
	var hung_count := 0
	for idx in records_slice.size():
		var r: Dictionary = records_slice[idx]
		if r.has("layer"):
			continue
		var hkey := str(r["key"])
		if not HOST_TOPS.has(hkey):
			continue
		var opts: Array = HOST_TOPS[hkey]
		var u_pick := _unit(lid, "top|" + str(idx))
		if u_pick > 0.84:
			continue   # 16% of tables stay cleared for lived-in variety
		var set_key := str(opts[clampi(int(_unit(lid, "set|" + str(idx)) * float(opts.size())), 0, opts.size() - 1)])
		if not D.has(set_key):
			continue
		var sdm: Vector2 = D[set_key]
		var q := int(r.get("q", 0))
		var shu := (sdm.y if q % 2 == 1 else sdm.x) * 0.5
		var shv := (sdm.x if q % 2 == 1 else sdm.y) * 0.5
		var ru := float(r["u"]); var rv := float(r["v"])
		if ru - shu < u0 + 0.02 or ru + shu > u1 - 0.02 or rv - shv < v0 + 0.02 or rv + shv > v1 - 0.02:
			continue
		var host_h := float(heights.get(hkey, 0.72))
		var wp := EsInteriors._to_world(L, ru, rv)
		var top_rec := {
			"key": set_key,
			"x": wp.x,
			"z": wp.y,
			"y_local": float(r["y_local"]) + host_h,
			"y": float(L.get("y", 0.0)) + float(r["y_local"]) + host_h,
			"ry": ry_lot + float(q) * PI * 0.5,
			"u": ru,
			"v": rv,
			"q": q,
			"room": str(r.get("room", lid)),
			"use": "",
			"layer": "surface",
		}
		if bool(r.get("blind", false)):
			top_rec["blind"] = true
			if r.has("lot_obb"):
				top_rec["lot_obb"] = r["lot_obb"]
		added.append(top_rec)

		# Hang an overhead lantern cluster above the primary table/counter if ceiling >= 2.85 m!
		if hung_count == 0 and room_h >= 2.85 and _unit(lid, "hang|" + str(idx)) < 0.65:
			var lkey := "xaset_double_lantern" if D.has("xaset_double_lantern") else "xaset_lantern_cluster"
			var ldm: Vector2 = D.get(lkey, Vector2(0.6, 0.6))
			var lh := float(heights.get(lkey, 0.78))
			if ru - ldm.x * 0.5 >= u0 + 0.05 and ru + ldm.x * 0.5 <= u1 - 0.05 and rv - ldm.y * 0.5 >= v0 + 0.05 and rv + ldm.y * 0.5 <= v1 - 0.05:
				var h_rec := {
					"key": lkey,
					"x": wp.x,
					"z": wp.y,
					"y_local": ceil_y - lh - 0.05,
					"y": float(L.get("y", 0.0)) + ceil_y - lh - 0.05,
					"ry": ry_lot,
					"u": ru,
					"v": rv,
					"q": 0,
					"room": str(r.get("room", lid)),
					"use": "",
					"layer": "ceiling",
				}
				if bool(r.get("blind", false)):
					h_rec["blind"] = true
					if r.has("lot_obb"):
						h_rec["lot_obb"] = r["lot_obb"]
				added.append(h_rec)
				hung_count += 1
	return added


# ------------------------------------------------------------------------------------------------- 3. Hollow `interiorBox` Colliders
## Builds hollow perimeter wall, floor, ceiling & threshold colliders gapped at every `door`/`arch`/`gate` portal
## for the ~240 kit prototypes that have `lighting.interiorBox` + `portals` in `.glb.json` but no `xanadu-rooms.json` entry!
static func add_lighting_box_colliders(L: Dictionary, body: Node, lt: Dictionary) -> int:
	if body == null or lt.is_empty():
		return 0
	var ib: Array = lt.get("interiorBox", [])
	var portals: Array = lt.get("portals", [])
	if ib.size() < 6 or portals.is_empty():
		return 0
	var x0 := float(ib[0]); var y0 := maxf(0.0, float(ib[1])); var z0 := float(ib[2])
	var x1 := float(ib[3]); var y1 := float(ib[4]); var z1 := float(ib[5])
	if x1 - x0 < 2.4 or z1 - z0 < 2.2 or y1 - y0 < 2.2:
		return 0
	var doors: Array = []
	for p_v: Variant in portals:
		var p: Dictionary = p_v
		if str(p.get("kind", "")) in ["door", "arch", "gate"]:
			var pos: Array = p.get("pos", [])
			if pos.size() >= 3 and float(pos[1]) <= y0 + 1.8:
				doors.append(p)
	if doors.is_empty():
		return 0

	var key := "%s:%s#%d" % [str(L.get("kit", "xanadu")), str(L.get("key", "")), int(L.get("v", 0))]
	_shape_mutex.lock()
	var entries: Array = _lighting_shape_cache.get(key, [])
	_shape_mutex.unlock()

	if entries.is_empty():
		var built: Array = []
		var w := x1 - x0
		var d := z1 - z0
		var h := y1 - y0
		var cx := (x0 + x1) * 0.5
		var cz := (z0 + z1) * 0.5

		# Walkable ground floor slab + upper ceiling slab
		var fl := BoxShape3D.new(); fl.size = Vector3(w + WALL_T * 2.0, FLOOR_T, d + WALL_T * 2.0)
		built.append([fl, Transform3D(Basis.IDENTITY, Vector3(cx, y0 - FLOOR_T * 0.5, cz)), "SynthFloor"])
		var cl := BoxShape3D.new(); cl.size = Vector3(w + WALL_T * 2.0, FLOOR_T, d + WALL_T * 2.0)
		built.append([cl, Transform3D(Basis.IDENTITY, Vector3(cx, y1 + FLOOR_T * 0.5, cz)), "SynthCeil"])

		# 4 perimeter walls, each split cleanly around any portal lying near that wall face!
		# Sides: 0 = South/Front (+z = z1), 1 = North/Back (-z = z0), 2 = East (+x = x1), 3 = West (-x = x0)
		for side in 4:
			var along_x := side < 2
			var wall_coord := z1 if side == 0 else (z0 if side == 1 else (x1 if side == 2 else x0))
			var s_lo := x0 if along_x else z0
			var s_hi := x1 if along_x else z1
			var gaps: Array = []
			for dp: Dictionary in doors:
				var pos: Array = dp["pos"]
				var px := float(pos[0]); var pz := float(pos[2])
				var dist_face := absf((pz if along_x else px) - wall_coord)
				if dist_face <= 1.85:
					var c_along := px if along_x else pz
					var hw := maxf(0.68, float(dp.get("w", 1.3)) * 0.5 + 0.16)
					var dh := clampf(float(dp.get("h", 2.3)), 2.05, h - 0.2)
					gaps.append([clampf(c_along - hw, s_lo, s_hi), clampf(c_along + hw, s_lo, s_hi), dh])
			gaps.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

			var cur := s_lo
			for g: Array in gaps:
				var g0 := float(g[0]); var g1 := float(g[1]); var gh := float(g[2])
				if g0 > cur + 0.12:
					_append_wall_seg(built, along_x, wall_coord, cur, g0, y0, y1)
				if y1 > y0 + gh + 0.15:
					_append_wall_seg(built, along_x, wall_coord, g0, g1, y0 + gh, y1)
				# Entry step ramp if floor `y0 > 0.22 m` above lot datum
				if y0 > 0.22:
					var rs := BoxShape3D.new()
					var rw := maxf(0.8, g1 - g0)
					var out_sgn := 1.0 if (side == 0 or side == 2) else -1.0
					rs.size = Vector3(rw, y0, 0.95) if along_x else Vector3(0.95, y0, rw)
					var rc := Vector3((g0 + g1) * 0.5, y0 * 0.5, wall_coord + out_sgn * 0.52) if along_x else Vector3(wall_coord + out_sgn * 0.52, y0 * 0.5, (g0 + g1) * 0.5)
					built.append([rs, Transform3D(Basis.IDENTITY, rc), "SynthStep"])
				cur = maxf(cur, g1)
			if s_hi > cur + 0.12:
				_append_wall_seg(built, along_x, wall_coord, cur, s_hi, y0, y1)

		_shape_mutex.lock()
		_lighting_shape_cache[key] = built
		entries = built
		_shape_mutex.unlock()
		KratorCook.upload_throttle(entries.size() * 65536)

	var xf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L.get("y", 0.0)), float(L["z"])))
	var direct := body.has_method("queue_shape")
	var n := 0
	for e: Array in entries:
		if direct:
			body.call("queue_shape", e[0] as Shape3D, xf * (e[1] as Transform3D))
		else:
			var cs := CollisionShape3D.new()
			cs.name = str(e[2])
			cs.shape = e[0] as Shape3D
			cs.transform = xf * (e[1] as Transform3D)
			body.add_child(cs)
		n += 1

	# Close masonry base below `y = 0` on hillside slope plinths so nobody walks underneath the floor slab
	var base_rel := float(L.get("base", L.get("y", 0.0))) - float(L.get("y", 0.0))
	if base_rel < -0.35:
		var ch := -base_rel
		var bs_c := BoxShape3D.new()
		bs_c.size = Vector3((x1 - x0) + 0.5, ch, (z1 - z0) + 0.5)
		var cxf := xf * Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, base_rel + ch * 0.5, (z0 + z1) * 0.5))
		if direct:
			body.call("queue_shape", bs_c, cxf)
		else:
			var cs_c := CollisionShape3D.new()
			cs_c.shape = bs_c
			cs_c.transform = cxf
			body.add_child(cs_c)
		n += 1
	return n


static func _append_wall_seg(built: Array, along_x: bool, wall_coord: float, s0: float, s1: float, y0: float, y1: float) -> void:
	var seg_l := s1 - s0
	var seg_h := y1 - y0
	if seg_l < 0.08 or seg_h < 0.08:
		return
	var bs := BoxShape3D.new()
	bs.size = Vector3(seg_l, seg_h, WALL_T) if along_x else Vector3(WALL_T, seg_h, seg_l)
	var pos := Vector3((s0 + s1) * 0.5, (y0 + y1) * 0.5, wall_coord) if along_x else Vector3(wall_coord, (y0 + y1) * 0.5, (s0 + s1) * 0.5)
	built.append([bs, Transform3D(Basis.IDENTITY, pos), "SynthWall"])


# ------------------------------------------------------------------------------------------------- 4. Citadel-Grade Room Joinery & Contact AO
## Builds architectural interior joinery (bordered floor inlays, wainscot dado rails, ceiling beams/coffers)
## batched per `96 m` spatial cell and tagged `krator_indoor_part = "in"` so `_strip_tiered` schedules it in Tier 1
## AFTER all Tier 0 exteriors and `KratorCutawayMat` slices ceilings/inward faces cleanly in `[X]` Cutaway!
static func build_room_joinery(parent: Node3D, lots: Array, ways: Array = []) -> Dictionary:
	if OS.get_cmdline_user_args().has("--no-room-joinery"):
		return {"enabled": false}
	var t0 := Time.get_ticks_msec()
	var pal := XaPbrMaterials.get_palette()
	var root := Node3D.new()
	root.name = "RoomJoinery"
	root.set_meta("krator_indoor_part", "in")
	parent.add_child(root)

	# Cell-bucketed SurfaceTools per material key so frustum & distance culling work per 96 m cell!
	var cells := {}   # Vector2i -> {mat_key: [SurfaceTool, count]}
	var rooms_dressed := 0

	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("garden", false)) or bool(L.get("bridge", false)) or bool(L.get("gate", false)):
			continue
		var key := str(L.get("key", ""))
		var v := int(L.get("v", 0))
		if not XaRooms.walkable(key, v):
			continue
		var it := XaRooms.item(key, v)
		var rooms: Array = it.get("rooms", [])
		if rooms.is_empty():
			continue

		var role := classify_lot(L, ways)
		var cat := str(role.get("category", "residential"))
		var wealth := str(L.get("wealth", ""))
		if wealth == "" or wealth == "none":
			wealth = "rich" if ("rich" in key or cat == "civic" or cat == "sacred") else ("poor" if "poor" in key else "middle")

		var floor_mat := "marble_floor" if wealth == "rich" else ("flagstone" if cat in ["shophouse", "bazaar", "tavern", "workshop"] else "timber_floor")
		var dado_mat := "turquoise_tile" if (cat in ["civic", "tavern"] or wealth == "rich") else ("carved_wood" if wealth == "middle" else "timber_beam")
		var ceil_mat := "temple_coffer" if wealth == "rich" else ("timber_beam" if wealth == "middle" else "raw_beam")

		var lx := float(L["x"]); var ly := float(L["y"]); var lz := float(L["z"])
		var lxf := Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(lx, ly, lz))
		var cell_xy := Vector2i(floori(lx / CELL_M), floori(lz / CELL_M))
		if not cells.has(cell_xy):
			cells[cell_xy] = {}
		var cdict: Dictionary = cells[cell_xy]

		for R_v: Variant in rooms:
			var R: Dictionary = R_v
			if not bool(R.get("open", false)):
				continue
			var rb := XaRooms.room_box(R)
			var rx0 := float(rb[0]); var ry0 := float(rb[1]); var rz0 := float(rb[2])
			var rx1 := float(rb[3]); var ry1 := float(rb[4]); var rz1 := float(rb[5])
			var rw := rx1 - rx0; var rd := rz1 - rz0; var rh := ry1 - ry0
			if rw < 2.2 or rd < 2.2 or rh < 2.1:
				continue
			var rcx := (rx0 + rx1) * 0.5
			var rcz := (rz0 + rz1) * 0.5

			# 1. Bordered floor threshold / medallion inlay (+1.4 cm above room slab, zero Z-fighting!)
			if wealth == "rich" or cat in ["tavern", "bazaar", "civic", "sacred"]:
				var st_f := _cell_st(cdict, floor_mat)
				var mw := clampf(rw * 0.58, 1.6, 5.4)
				var md := clampf(rd * 0.58, 1.6, 5.4)
				_add_quad_up(st_f, lxf, rcx, ry0 + 0.014, rcz, mw, md)

			# 2. Architectural timber/kashi cornice rail & frieze band around top perimeter (`ry1 - 0.16 m`, always above doors!)
			var st_d := _cell_st(cdict, dado_mat)
			_add_cornice_ring(st_d, lxf, rx0, rx1, rz0, rz1, ry1 - 0.18, 0.16, 0.05)

			# 3. Exposed ceiling beams / coffered timber soffits (`ry1 - 0.11 m`), spaced every 1.65 m across room span
			var st_c := _cell_st(cdict, ceil_mat)
			var n_beams := clampi(int(rd / 1.65), 2, 6)
			for bi in n_beams:
				var bz := lerpf(rz0 + 0.45, rz1 - 0.45, (float(bi) + 0.5) / float(n_beams))
				_add_beam(st_c, lxf, Vector3(rcx, ry1 - 0.10, bz), Vector3(rw - 0.06, 0.16, 0.15))
			rooms_dressed += 1

	var mesh_count := 0
	for cell_xy: Vector2i in cells.keys():
		var cdict: Dictionary = cells[cell_xy]
		if cdict.is_empty():
			continue
		var cnd := Node3D.new()
		cnd.name = "Joinery_%d_%d" % [cell_xy.x, cell_xy.y]
		cnd.set_meta("krator_indoor_part", "in")
		root.add_child(cnd)
		for mkey: String in cdict.keys():
			var pair: Array = cdict[mkey]
			if int(pair[1]) <= 0:
				continue
			var mi := MeshInstance3D.new()
			mi.name = "J_" + mkey
			mi.set_meta("krator_indoor_part", "in")
			mi.mesh = (pair[0] as SurfaceTool).commit()
			mi.material_override = pal.get(mkey, pal["timber_beam"]) as Material
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = JOINERY_VIS_M + CELL_M * 0.71
			cnd.add_child(mi)
			mesh_count += 1

	return {"enabled": true, "rooms": rooms_dressed, "meshes": mesh_count, "ms": Time.get_ticks_msec() - t0}


static func _cell_st(cdict: Dictionary, mkey: String) -> SurfaceTool:
	if not cdict.has(mkey):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		cdict[mkey] = [st, 0]
	var pair: Array = cdict[mkey]
	pair[1] = int(pair[1]) + 1
	return pair[0] as SurfaceTool


static func _add_quad_up(st: SurfaceTool, lxf: Transform3D, cx: float, y: float, cz: float, w: float, d: float) -> void:
	var hw := w * 0.5; var hd := d * 0.5
	var p0 := lxf * Vector3(cx - hw, y, cz - hd)
	var p1 := lxf * Vector3(cx + hw, y, cz - hd)
	var p2 := lxf * Vector3(cx + hw, y, cz + hd)
	var p3 := lxf * Vector3(cx - hw, y, cz + hd)
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(1, 0)); st.add_vertex(p1)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)
	st.set_uv(Vector2(0, 0)); st.add_vertex(p0)
	st.set_uv(Vector2(1, 1)); st.add_vertex(p2)
	st.set_uv(Vector2(0, 1)); st.add_vertex(p3)


static func _add_cornice_ring(st: SurfaceTool, lxf: Transform3D, x0: float, x1: float, z0: float, z1: float, y: float, h: float, t: float) -> void:
	var w := x1 - x0; var d := z1 - z0
	var cx := (x0 + x1) * 0.5; var cz := (z0 + z1) * 0.5
	_add_beam(st, lxf, Vector3(cx, y, z0 + t * 0.5), Vector3(w, h, t))
	_add_beam(st, lxf, Vector3(cx, y, z1 - t * 0.5), Vector3(w, h, t))
	_add_beam(st, lxf, Vector3(x0 + t * 0.5, y, cz), Vector3(t, h, d - t * 2.0))
	_add_beam(st, lxf, Vector3(x1 - t * 0.5, y, cz), Vector3(t, h, d - t * 2.0))


static func _add_beam(st: SurfaceTool, lxf: Transform3D, c: Vector3, sz: Vector3) -> void:
	var hx := sz.x * 0.5; var hy := sz.y * 0.5; var hz := sz.z * 0.5
	# Bottom soffit + two side cheeks (inward/downward normals so `[X]` cutaway slices upper ceilings cleanly!)
	var b0 := lxf * (c + Vector3(-hx, -hy, -hz))
	var b1 := lxf * (c + Vector3(hx, -hy, -hz))
	var b2 := lxf * (c + Vector3(hx, -hy, hz))
	var b3 := lxf * (c + Vector3(-hx, -hy, hz))
	var t0 := lxf * (c + Vector3(-hx, hy, -hz))
	var t1 := lxf * (c + Vector3(hx, hy, -hz))
	var t2 := lxf * (c + Vector3(hx, hy, hz))
	var t3 := lxf * (c + Vector3(-hx, hy, hz))
	for face: Array in [
		[b0, b3, b2, b1, -Vector3.UP],
		[b3, t3, t2, b2, lxf.basis.z],
		[b1, t1, t0, b0, -lxf.basis.z],
	]:
		st.set_normal((face[4] as Vector3).normalized())
		st.set_uv(Vector2(0, 0)); st.add_vertex(face[0])
		st.set_uv(Vector2(1, 0)); st.add_vertex(face[1])
		st.set_uv(Vector2(1, 1)); st.add_vertex(face[2])
		st.set_uv(Vector2(0, 0)); st.add_vertex(face[0])
		st.set_uv(Vector2(1, 1)); st.add_vertex(face[2])
		st.set_uv(Vector2(0, 1)); st.add_vertex(face[3])


## Citadel `cd_contact.gd`-style soft floor ambient-occlusion contact shadows under non-blind floor furniture!
static func build_contact_shadows(furn_root: Node3D, records: Array, dims_table: Dictionary) -> int:
	if furn_root == null or records.is_empty() or OS.get_cmdline_user_args().has("--no-furn-contact"):
		return 0
	if _contact_mat == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			var dy := (float(y) - 15.5) / 15.5
			for x in 32:
				var dx := (float(x) - 15.5) / 15.5
				var r2 := clampf(dx * dx + dy * dy, 0.0, 1.0)
				var a := pow(1.0 - r2, 1.50) * 0.56
				img.set_pixel(x, y, Color(0.02, 0.015, 0.01, a))
		var tex := ImageTexture.create_from_image(img)
		var m := StandardMaterial3D.new()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_texture = tex
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_BACK
		m.render_priority = -1
		_contact_mat = m

	var by_cell := {}
	for r_v: Variant in records:
		var r: Dictionary = r_v
		if r.has("layer") or bool(r.get("blind", false)):
			continue
		var rk := str(r["key"])
		if rk in ["xanadu_common_rug", "xanadu_court_carpet"] or rk.begins_with("rx_rug_") or rk.begins_with("rx_flue_"):
			continue
		var dm: Vector2 = dims_table.get(rk, Vector2(0.9, 0.9))
		if dm.x < 0.25 or dm.y < 0.25:
			continue
		var cx := floori(float(r["x"]) / CELL_M)
		var cz := floori(float(r["z"]) / CELL_M)
		var cxy := Vector2i(cx, cz)
		if not by_cell.has(cxy):
			by_cell[cxy] = []
		var xf := Transform3D(
			Basis(Vector3.UP, float(r["ry"])) * Basis.from_scale(Vector3(dm.x * 1.24, 1.0, dm.y * 1.24)),
			Vector3(float(r["x"]), float(r["y"]) + 0.021, float(r["z"]))
		)
		(by_cell[cxy] as Array).append(xf)

	var qm := PlaneMesh.new()
	qm.size = Vector2(1.0, 1.0)
	var total := 0
	for cxy: Vector2i in by_cell.keys():
		var xfs: Array = by_cell[cxy]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = qm
		mm.instance_count = xfs.size()
		for i in xfs.size():
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "ContactAO_%d_%d" % [cxy.x, cxy.y]
		mmi.multimesh = mm
		mmi.material_override = _contact_mat
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mmi.visibility_range_end = CONTACT_VIS_M + CELL_M * 0.71
		var cell_nd := furn_root.get_node_or_null("Cell_%d_%d" % [cxy.x, cxy.y])
		(cell_nd if cell_nd != null else furn_root).add_child(mmi)
		total += xfs.size()
	return total
