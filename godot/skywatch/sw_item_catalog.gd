# SkywatchItemCatalog: Unified Registry & Hot-Swappable 3D Physical Prop Builder (`res://skywatch/sw_item_catalog.gd`).
# Ensures EVERY item of exchange, subsidy, craft, tool use, or currency in Skywatch has:
#   1. Canonical metadata (`id`, `label`, `category`, `origin`, `unit_kg`, `price_talents`, `hand_prop`, `container_kind`)
#   2. Hot-swappable `.glb` lookup: automatically loads bespoke `.glb`s dropped into
#      `res://data/props/trade/<id>.glb` or `res://data/characters/pieces/props/<prop>.glb`, or prototypes from
#      `catalog-props.glb` / `resources.glb`, with compact multi-material fallback meshes only when no `.glb` exists yet.
#   3. Physical 3D `StorageContainer` builders (`barrel`, `grain_bin`, `slatted_crate`, `optic_strongbox`, `corded_bale`,
#      `larder_chest`, `treasury_coffer`) whose child `StoredContents` node holds the actual physical item meshes
#      (invisible when sealed indoors/closed for zero draw overhead; visible on open market stalls, workshop benches,
#      cart/caravan cargo beds, or when inspected/opened!).
class_name SkywatchItemCatalog
extends RefCounted

const TRADE_PROPS_DIR := "res://data/props/trade"
const CHAR_PROPS_DIR := "res://data/characters/pieces/props"

# Complete 23-Good Subsidized & Import-Dependent Economy + 2 Currencies + 12 Working Tools
const ITEM_SPECS: Dictionary = {
	# --- A. ROYAL SUBSIDY LIFELINE IMPORTS (`Raja of Jimjam` Crown Convoy from `JJ1` Capital) ---
	"rice": {
		"label": "Lowland Lotus-Rice",
		"cat": "staple_food",
		"origin": "Royal Subsidy (Jimjam)",
		"unit_kg": 12.0,
		"density_kg_m3": 780.0, # 15.38 L / sack
		"price_t": 1.2,
		"food": true,
		"quality": 1.15,
		"hand_prop": "sack",
		"trade_glb": "rice_sack",
		"res_proto": "",
		"cat_proto": "job_bales",
		"container": "grain_bin",
		"tint": Color(0.88, 0.82, 0.66),
	},
	"salt": {
		"label": "Uppu-Mēṭu Evaporite Salt",
		"cat": "reagent_food",
		"origin": "Royal Subsidy (Dam-Bench)",
		"unit_kg": 10.0,
		"density_kg_m3": 1150.0, # 8.70 L / block-cask
		"price_t": 1.6,
		"food": false,
		"hand_prop": "bowl",
		"trade_glb": "salt_block",
		"res_proto": "res_halite",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.95, 0.94, 0.92),
	},
	"tea_leaves": {
		"label": "Kuḷir-Kuppam Dried Tea & Cardamom",
		"cat": "reagent_food",
		"origin": "Royal Subsidy (Foothills)",
		"unit_kg": 6.0,
		"density_kg_m3": 380.0, # 15.79 L / foil-lined chest
		"price_t": 2.8,
		"food": false,
		"hand_prop": "basket",
		"trade_glb": "tea_chest",
		"res_proto": "",
		"cat_proto": "",
		"container": "slatted_crate",
		"tint": Color(0.36, 0.48, 0.24),
	},
	"charcoal_fuel": {
		"label": "Kiln Charcoal & Lamp-Oil",
		"cat": "fuel",
		"origin": "Royal Subsidy + NW Cedar Camp",
		"unit_kg": 15.0,
		"density_kg_m3": 240.0, # 62.50 L / lump-charcoal bundle (volume-bound!)
		"price_t": 1.5,
		"food": false,
		"hand_prop": "bucket",
		"trade_glb": "charcoal_bundle",
		"res_proto": "res_coal",
		"cat_proto": "hl_rus_woodpile",
		"container": "fuel_rick",
		"tint": Color(0.22, 0.20, 0.19),
	},
	"cotton_bale": {
		"label": "Floodzone Raw Cotton Bale",
		"cat": "raw_fibre",
		"origin": "Royal Subsidy (Periya-Karai)",
		"unit_kg": 14.0,
		"density_kg_m3": 220.0, # 63.64 L / corded bale (volume-bound!)
		"price_t": 2.4,
		"food": false,
		"hand_prop": "sack",
		"trade_glb": "cotton_bale",
		"res_proto": "",
		"cat_proto": "job_bales",
		"container": "corded_bale",
		"tint": Color(0.93, 0.91, 0.86),
	},
	"palm_paper": {
		"label": "Tāmarai Palm-Folio & Ink Reams",
		"cat": "priory_input",
		"origin": "Royal Subsidy (Jimjam Scriptoria)",
		"unit_kg": 5.0,
		"density_kg_m3": 720.0, # 6.94 L / pressed folio ream
		"price_t": 3.8,
		"food": false,
		"hand_prop": "scroll",
		"trade_glb": "palm_paper_ream",
		"res_proto": "",
		"cat_proto": "",
		"container": "larder_chest",
		"tint": Color(0.86, 0.78, 0.58),
	},

	# --- B. ADVANCED IMPORTED OPTICS, CLOCKWORK & TOOLS (`Roketstad` Iron Republic & `Ardent` Free Clans) ---
	"lens_blanks": {
		"label": "Crown-Flint Optical Lens Blanks",
		"cat": "imported_component",
		"origin": "Imported (Jimjam & Eternal State)",
		"unit_kg": 8.0,
		"density_kg_m3": 1120.0, # 7.14 L / felt-padded glass disc case
		"price_t": 9.5,
		"food": false,
		"hand_prop": "smith_tongs",
		"trade_glb": "smith_tongs",
		"res_proto": "res_quartz",
		"cat_proto": "",
		"container": "optic_strongbox",
		"tint": Color(0.56, 0.86, 0.94),
	},
	"precision_parts": {
		"label": "Roketstad Micrometer & Clockwork Gears",
		"cat": "imported_component",
		"origin": "Imported (Iron Republic · Roketstad)",
		"unit_kg": 9.0,
		"density_kg_m3": 1800.0, # 5.00 L / oiled brass-steel gear case
		"price_t": 11.0,
		"food": false,
		"hand_prop": "censer",
		"trade_glb": "precision_gearbox",
		"res_proto": "",
		"cat_proto": "",
		"container": "optic_strongbox",
		"tint": Color(0.86, 0.68, 0.28),
	},
	"fine_tools": {
		"label": "Tempered Steel & Brass Guild Tools",
		"cat": "upkeep_good",
		"origin": "Imported (Ardent & Roketstad)",
		"unit_kg": 7.5,
		"density_kg_m3": 1500.0, # 5.00 L / fitted guild tool chest
		"price_t": 6.5,
		"food": false,
		"hand_prop": "hammer",
		"trade_glb": "guild_tool_chest",
		"res_proto": "res_iron",
		"cat_proto": "",
		"container": "slatted_crate",
		"tint": Color(0.62, 0.65, 0.70),
	},
	"bronze_ingots": {
		"label": "Ardent & Cempu-Malai Cast Bronze",
		"cat": "raw_metal",
		"origin": "Imported (Free Clans & Cempu Skarn)",
		"unit_kg": 16.0,
		"density_kg_m3": 6400.0, # 2.50 L / ingot stack (mass-bound!)
		"price_t": 4.8,
		"food": false,
		"hand_prop": "hammer",
		"trade_glb": "bronze_ingot_stack",
		"res_proto": "res_copper",
		"cat_proto": "",
		"container": "slatted_crate",
		"tint": Color(0.80, 0.52, 0.26),
	},

	# --- C. NORTHERN OUTER-WALL FRONTIER & DAM-SALVAGE IMPORTS (`Sasquatch` Bands & `Boatmurder`) ---
	"qiviut_wool": {
		"label": "Outer-Wall Qiviut Musk-Wool",
		"cat": "frontier_import",
		"origin": "Bartered (Sasquatch Border-Fair)",
		"unit_kg": 6.5,
		"density_kg_m3": 160.0, # 40.63 L / fluffy musk-fleece bale (strictly volume-bound!)
		"price_t": 7.2,
		"food": false,
		"hand_prop": "feedbag",
		"trade_glb": "qiviut_fleece_bale",
		"res_proto": "",
		"cat_proto": "job_bales",
		"container": "corded_bale",
		"tint": Color(0.76, 0.62, 0.42),
	},
	"ancient_salvage": {
		"label": "Boatmurder Dam-Breach Alloy Salvage",
		"cat": "frontier_import",
		"origin": "Imported (Boatmurder & Veladiga)",
		"unit_kg": 18.0,
		"density_kg_m3": 3600.0, # 5.00 L / heavy alloy scrap crate (mass-bound!)
		"price_t": 8.4,
		"food": false,
		"hand_prop": "bucket",
		"trade_glb": "ancient_salvage_crate",
		"res_proto": "res_rare_earth",
		"cat_proto": "hl_rep_scrap_heap",
		"container": "optic_strongbox",
		"tint": Color(0.44, 0.56, 0.58),
	},

	# --- D. LOCAL ALPINE TERRACE CROPS (~22% Calorie Supplement) ---
	"frostoat": {
		"label": "Alpine Terrace Frostoat",
		"cat": "staple_food",
		"origin": "Local (Skywatch Terraces)",
		"unit_kg": 11.0,
		"density_kg_m3": 550.0, # 20.00 L / oat sack
		"price_t": 1.0,
		"food": true,
		"quality": 0.95,
		"hand_prop": "sack",
		"trade_glb": "frostoat_sheaf",
		"res_proto": "",
		"cat_proto": "abyss_granary_basket",
		"container": "grain_bin",
		"tint": Color(0.82, 0.70, 0.38),
	},
	"snowpotato": {
		"label": "Highland Snowpotatoes",
		"cat": "staple_food",
		"origin": "Local (Skywatch Terraces)",
		"unit_kg": 12.0,
		"density_kg_m3": 680.0, # 17.65 L / tuber basket-cask
		"price_t": 1.0,
		"food": true,
		"quality": 0.95,
		"hand_prop": "basket",
		"trade_glb": "snowpotato_basket",
		"res_proto": "",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.74, 0.66, 0.54),
	},
	"apricot": {
		"label": "Sun-Wall Dried Apricots",
		"cat": "specialty_food",
		"origin": "Local (East & West Orchards)",
		"unit_kg": 8.0,
		"density_kg_m3": 640.0, # 12.50 L / dried fruit cask
		"price_t": 1.8,
		"food": true,
		"quality": 1.25,
		"hand_prop": "apricot_laddoo",
		"trade_glb": "apricot_laddoo",
		"res_proto": "",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.92, 0.54, 0.20),
	},
	"goldroot": {
		"label": "Alpine Goḷḍu-Rūṭṭu Herb",
		"cat": "raw_herb",
		"origin": "Local (West Herb Terraces)",
		"unit_kg": 4.0,
		"density_kg_m3": 320.0, # 12.50 L / dried rhizome bundle
		"price_t": 3.2,
		"food": false,
		"hand_prop": "basket",
		"trade_glb": "goldroot_bundle",
		"res_proto": "",
		"cat_proto": "",
		"container": "larder_chest",
		"tint": Color(0.86, 0.74, 0.18),
	},

	# --- E. LOCAL PROCESSED FOODS, UPKEEP CRAFTS & HIGH-VALUE CROWN EXPORTS ---
	"flour": {
		"label": "Wind-Milled Highland Flour",
		"cat": "food_input",
		"origin": "Local (Skywatch Windmills)",
		"unit_kg": 10.0,
		"density_kg_m3": 590.0, # 16.95 L / milled flour sack
		"price_t": 1.5,
		"food": true,
		"quality": 1.00,
		"hand_prop": "sack",
		"trade_glb": "flour_sack",
		"res_proto": "",
		"cat_proto": "",
		"container": "grain_bin",
		"tint": Color(0.94, 0.90, 0.80),
	},
	"flatbread": {
		"label": "Tandoor Naan Flatbread",
		"cat": "staple_food",
		"origin": "Local (Tandoor Kitchen & Inns)",
		"unit_kg": 6.0,
		"density_kg_m3": 420.0, # 14.29 L / cloth-wrapped flatbread stack
		"price_t": 2.1,
		"food": true,
		"quality": 1.30,
		"hand_prop": "tandoori_naan",
		"trade_glb": "tandoori_naan",
		"res_proto": "",
		"cat_proto": "",
		"container": "larder_chest",
		"tint": Color(0.86, 0.64, 0.34),
	},
	"spiced_chai": {
		"label": "Jamṭōkku Spiced Masala Chai",
		"cat": "specialty_food",
		"origin": "Local (Chai Karavan Hausu)",
		"unit_kg": 5.0,
		"density_kg_m3": 960.0, # 5.21 L / brewed chai urn
		"price_t": 2.6,
		"food": true,
		"quality": 1.35,
		"hand_prop": "chai_glass",
		"trade_glb": "chai_kettle",
		"res_proto": "",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.72, 0.42, 0.22),
	},
	"cloth": {
		"label": "Kalamkari & Qiviut Highland Cloth",
		"cat": "upkeep_good",
		"origin": "Local Weavers (from Imported Fibre)",
		"unit_kg": 7.0,
		"density_kg_m3": 460.0, # 15.22 L / woven cloth bolt
		"price_t": 5.2,
		"food": false,
		"hand_prop": "shuttle",
		"trade_glb": "kalamkari_cloth_bolt",
		"res_proto": "",
		"cat_proto": "",
		"container": "corded_bale",
		"tint": Color(0.68, 0.22, 0.32),
	},
	"poultice": {
		"label": "Goldroot Mountain Poultice",
		"cat": "upkeep_good",
		"origin": "Local (Goḷḍu-Rūṭṭu Apothecary)",
		"unit_kg": 3.5,
		"density_kg_m3": 1080.0, # 3.24 L / stoneware salve jar
		"price_t": 4.6,
		"food": false,
		"hand_prop": "mortar_pestle",
		"trade_glb": "mortar_pestle",
		"res_proto": "",
		"cat_proto": "yuni_poor_clay_pots",
		"container": "larder_chest",
		"tint": Color(0.38, 0.66, 0.46),
	},
	"brass_optics": {
		"label": "Collimated Astrolabes & Spyglasses",
		"cat": "export_craft",
		"origin": "Skywatch Guild (from Imported Blanks & Gears)",
		"unit_kg": 6.0,
		"density_kg_m3": 920.0, # 6.52 L / cased optical instrument
		"price_t": 16.5,
		"food": false,
		"hand_prop": "brass_spyglass",
		"trade_glb": "brass_spyglass",
		"res_proto": "",
		"cat_proto": "",
		"container": "optic_strongbox",
		"tint": Color(0.92, 0.74, 0.30),
	},
	"almanacs": {
		"label": "Sacred Six-Moon & Drawdown Almanacs",
		"cat": "crown_tribute_export",
		"origin": "Mesa Priory (from Imported Palm-Paper)",
		"unit_kg": 4.0,
		"density_kg_m3": 760.0, # 5.26 L / bound star codex
		"price_t": 14.0,
		"food": false,
		"hand_prop": "book",
		"trade_glb": "abacus_ledger",
		"res_proto": "",
		"cat_proto": "",
		"container": "optic_strongbox",
		"tint": Color(0.90, 0.80, 0.44),
	},

	# --- F. CURRENCIES & TREASURY STIPENDS (Physical Purse & Crown Coffer Representations) ---
	"talents": {
		"label": "Izani Silver Talents (Caravan & Customs Coin)",
		"cat": "currency",
		"origin": "Crown Stipend & Pass Customs",
		"unit_kg": 0.05,
		"density_kg_m3": 6500.0, # stacked silver coin rolls (0.0077 L / Talent)
		"price_t": 1.0,
		"food": false,
		"hand_prop": "purse",
		"trade_glb": "talent_coffer",
		"res_proto": "res_silver",
		"cat_proto": "",
		"container": "treasury_coffer",
		"tint": Color(0.86, 0.88, 0.92),
	},
	"rupees": {
		"label": "Jamṭōkku Crown Rupees (12 Rp = 1 Talent)",
		"cat": "currency",
		"origin": "Raja's Royal Subsidy Payroll",
		"unit_kg": 0.012,
		"density_kg_m3": 6800.0, # stacked rupee coin rolls (0.0018 L / Rupee)
		"price_t": 1.0 / 12.0,
		"food": false,
		"hand_prop": "purse",
		"trade_glb": "rupee_purse",
		"res_proto": "res_gold",
		"cat_proto": "",
		"container": "treasury_coffer",
		"tint": Color(0.94, 0.78, 0.32),
	},
}

# Working Tools & Personal Instruments Used by Citizens (each backed by a real `.glb` in `pieces/props/`!)
const TOOL_ITEM_SPECS: Dictionary = {
	"sickle": {"label": "Terrace Harvest Sickle", "glb": "sickle", "good": "fine_tools", "unit_kg": 0.90, "density_kg_m3": 1650.0},
	"hoe": {"label": "Terrace Irrigation Hoe", "glb": "hoe", "good": "fine_tools", "unit_kg": 1.80, "density_kg_m3": 1450.0},
	"hammer": {"label": "Calamine Forge Hammer", "glb": "hammer", "good": "fine_tools", "unit_kg": 1.60, "density_kg_m3": 2400.0},
	"saw": {"label": "Cedar Crosscut Saw", "glb": "saw", "good": "fine_tools", "unit_kg": 1.40, "density_kg_m3": 1350.0},
	"axe": {"label": "Woodcutter's Felling Axe", "glb": "axe", "good": "fine_tools", "unit_kg": 2.20, "density_kg_m3": 1950.0},
	"loom_shuttle": {"label": "Kalamkari Hardwood Shuttle", "glb": "shuttle", "good": "fine_tools", "unit_kg": 0.35, "density_kg_m3": 780.0},
	"copper_ladle": {"label": "Fluted Copper Masala Chai Kettle", "glb": "chai_kettle", "good": "fine_tools", "unit_kg": 0.85, "density_kg_m3": 1400.0},
	"reed_stylus": {"label": "Ephemerist Quill & Abacus Ledger", "glb": "abacus_ledger", "good": "palm_paper", "unit_kg": 0.45, "density_kg_m3": 650.0},
	"brass_astrolabe": {"label": "Planispheric Brass Astrolabe", "glb": "brass_astrolabe", "trade_glb": "brass_astrolabe", "good": "brass_optics", "unit_kg": 2.40, "density_kg_m3": 1850.0},
	"halberd_spear": {"label": "Jimjam Gate-Guard Spear", "glb": "msh_xanadu_spear", "good": "fine_tools", "unit_kg": 3.40, "density_kg_m3": 1600.0},
	"corsair_flask": {"label": "Hammered Copper Lota Vessel", "glb": "copper_lota", "good": "spiced_chai", "unit_kg": 0.65, "density_kg_m3": 1100.0},
	"satchel": {"label": "Highland Leather Satchel", "glb": "purse", "good": "cloth", "unit_kg": 0.80, "density_kg_m3": 480.0},
}

# Physical Storage Containers — usable internal volume (`cap_m3`) & structural load limit (`cap_kg`) derived from 3D geometry!
const CONTAINER_SPECS: Dictionary = {
	"grain_bin": {
		"label": "Banded Granary Bin", "cat_proto": "generic_trade_bin",
		"size": Vector3(1.05, 0.86, 1.05), "cap_m3": 0.64, "cap_kg": 480.0, "tare_kg": 38.0,
	},
	"banded_barrel": {
		"label": "Iron-Hooped Provision Cask", "cat_proto": "generic_trade_barrel",
		"size": Vector3(0.68, 0.88, 0.68), "cap_m3": 0.22, "cap_kg": 240.0, "tare_kg": 24.0,
	},
	"slatted_crate": {
		"label": "Stamped Royal Pass Cargo Crate", "cat_proto": "",
		"size": Vector3(0.92, 0.72, 0.76), "cap_m3": 0.36, "cap_kg": 380.0, "tare_kg": 26.0,
	},
	"optic_strongbox": {
		"label": "Brass-Bound Optical & Almanac Chest", "cat_proto": "",
		"size": Vector3(0.86, 0.56, 0.58), "cap_m3": 0.16, "cap_kg": 260.0, "tare_kg": 32.0,
	},
	"corded_bale": {
		"label": "Corded Caravan Fibre Bale", "cat_proto": "job_bales",
		"size": Vector3(0.96, 0.68, 0.74), "cap_m3": 0.44, "cap_kg": 220.0, "tare_kg": 10.0,
	},
	"larder_chest": {
		"label": "Carved Household Pantry Larder", "cat_proto": "generic_trade_larder",
		"size": Vector3(0.88, 0.84, 0.62), "cap_m3": 0.30, "cap_kg": 220.0, "tare_kg": 28.0,
	},
	"fuel_rick": {
		"label": "Stacked Charcoal & Cedar Fuel Rick", "cat_proto": "hl_rus_woodpile",
		"size": Vector3(1.15, 0.78, 0.82), "cap_m3": 0.68, "cap_kg": 320.0, "tare_kg": 18.0,
	},
	"treasury_coffer": {
		"label": "Raja's Seal Subsidy Strongbox", "cat_proto": "",
		"size": Vector3(0.76, 0.52, 0.52), "cap_m3": 0.11, "cap_kg": 420.0, "tare_kg": 44.0,
	},
}

var vehicles_loader: RefCounted = null
var mat_lib: RefCounted = null

var _item_mesh_cache: Dictionary = {}       # item_id -> Array[Dictionary {mesh: Mesh, xform: Transform3D, mat: Material}]
var _item_source_kind: Dictionary = {}      # item_id -> "trade_glb" | "char_prop_glb" | "vehicles_proto" | "compound_mesh"
var _container_mesh_cache: Dictionary = {}  # container_kind -> Array[Dictionary {mesh: Mesh, xform: Transform3D, mat: Material}]
var _tinted_mat_cache: Dictionary = {}      # key -> StandardMaterial3D


func setup(p_vehicles_loader: RefCounted, p_mat_lib: RefCounted = null) -> void:
	vehicles_loader = p_vehicles_loader
	mat_lib = p_mat_lib
	_warm_all_prototypes()


func _warm_all_prototypes() -> void:
	for item_id: String in ITEM_SPECS.keys():
		_ensure_item_parts(item_id)
	for tool_id: String in TOOL_ITEM_SPECS.keys():
		_ensure_tool_parts(tool_id)
	for c_kind: String in CONTAINER_SPECS.keys():
		_ensure_container_parts(c_kind)


func has_physical_representation(id: String) -> bool:
	if _item_mesh_cache.has(id):
		return not (_item_mesh_cache[id] as Array).is_empty()
	return false


func get_item_source_kind(id: String) -> String:
	return str(_item_source_kind.get(id, ""))


static func get_item_unit_kg(id: String) -> float:
	if ITEM_SPECS.has(id):
		return float((ITEM_SPECS[id] as Dictionary).get("unit_kg", 5.0))
	if TOOL_ITEM_SPECS.has(id):
		return float((TOOL_ITEM_SPECS[id] as Dictionary).get("unit_kg", 1.2))
	return 5.0


static func get_item_density_kg_m3(id: String) -> float:
	if ITEM_SPECS.has(id):
		return maxf(50.0, float((ITEM_SPECS[id] as Dictionary).get("density_kg_m3", 650.0)))
	if TOOL_ITEM_SPECS.has(id):
		return maxf(50.0, float((TOOL_ITEM_SPECS[id] as Dictionary).get("density_kg_m3", 1400.0)))
	return 650.0


static func get_item_unit_m3(id: String) -> float:
	return get_item_unit_kg(id) / get_item_density_kg_m3(id)


static func get_item_unit_liters(id: String) -> float:
	return get_item_unit_m3(id) * 1000.0


static func get_container_capacity(container_kind: String, bay_count: int = 1) -> Dictionary:
	var spec: Dictionary = CONTAINER_SPECS.get(container_kind, {"cap_m3": 0.30, "cap_kg": 250.0, "tare_kg": 24.0}) as Dictionary
	var bc: float = float(maxi(1, bay_count))
	return {
		"cap_m3": float(spec.get("cap_m3", 0.30)) * bc,
		"cap_kg": float(spec.get("cap_kg", 250.0)) * bc,
		"tare_kg": float(spec.get("tare_kg", 24.0)) * bc,
	}


static func calc_stock_mass_and_volume(stock_map: Dictionary) -> Dictionary:
	var mass_kg: float = 0.0
	var vol_m3: float = 0.0
	var units_tot: float = 0.0
	for k_v: Variant in stock_map.keys():
		var k: String = str(k_v)
		var q: float = maxf(0.0, float(stock_map[k_v]))
		if q <= 1e-6:
			continue
		if not ITEM_SPECS.has(k) and not TOOL_ITEM_SPECS.has(k):
			continue
		var u_kg: float = get_item_unit_kg(k)
		var u_m3: float = get_item_unit_m3(k)
		mass_kg += q * u_kg
		vol_m3 += q * u_m3
		units_tot += q
	var mean_dens: float = (mass_kg / vol_m3) if vol_m3 > 1e-6 else 0.0
	return {
		"units": units_tot,
		"mass_kg": mass_kg,
		"vol_m3": vol_m3,
		"vol_liters": vol_m3 * 1000.0,
		"mean_density_kg_m3": mean_dens,
	}


func instantiate_item_prop(id: String, scale_f: float = 1.0) -> Node3D:
	if not _item_mesh_cache.has(id):
		if ITEM_SPECS.has(id):
			_ensure_item_parts(id)
		elif TOOL_ITEM_SPECS.has(id):
			_ensure_tool_parts(id)
	var parts: Array = _item_mesh_cache.get(id, []) as Array
	var root := Node3D.new()
	root.name = ("ItemProp_" + id).validate_node_name()
	root.scale = Vector3.ONE * scale_f
	for pv: Variant in parts:
		var pd: Dictionary = pv as Dictionary
		var mi := MeshInstance3D.new()
		mi.mesh = pd["mesh"] as Mesh
		mi.transform = pd["xform"] as Transform3D
		if pd.get("mat") != null:
			mi.material_override = pd["mat"] as Material
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	return root


func instantiate_storage_container(container_kind: String, stored_items: Dictionary, contents_visible: bool = false, bay_count: int = 1) -> Node3D:
	if not _container_mesh_cache.has(container_kind):
		_ensure_container_parts(container_kind)
	var root := Node3D.new()
	root.name = ("Storage_" + container_kind).validate_node_name()
	var csz: Vector3 = (CONTAINER_SPECS.get(container_kind, {}) as Dictionary).get("size", Vector3(0.85, 0.70, 0.70)) as Vector3

	var shell := Node3D.new()
	shell.name = "ContainerShell"
	root.add_child(shell)
	var vis_units: int = clampi(bay_count, 1, 3)
	if vis_units >= 2:
		var pal_bm := BoxMesh.new()
		pal_bm.size = Vector3(csz.x * float(vis_units) * 0.94 + 0.16, 0.08, csz.z + 0.16)
		var pal_mi := MeshInstance3D.new()
		pal_mi.mesh = pal_bm
		pal_mi.position = Vector3(0.0, 0.04, 0.0)
		pal_mi.material_override = _mat("timber_dark", Color(0.32, 0.22, 0.14))
		shell.add_child(pal_mi)
	var lift_pal: float = 0.08 if vis_units >= 2 else 0.0
	for ui: int in range(vis_units):
		var ux: float = (float(ui) - float(vis_units - 1) * 0.5) * (csz.x * 0.96)
		var u_off := Transform3D(Basis.IDENTITY, Vector3(ux, lift_pal, 0.0))
		for pv: Variant in (_container_mesh_cache.get(container_kind, []) as Array):
			var pd: Dictionary = pv as Dictionary
			var mi := MeshInstance3D.new()
			mi.mesh = pd["mesh"] as Mesh
			mi.transform = u_off * (pd["xform"] as Transform3D)
			if pd.get("mat") != null:
				mi.material_override = pd["mat"] as Material
			shell.add_child(mi)

	# Physical stored item representations live directly inside `StoredContents`!
	# Closed indoor/sealed containers keep `StoredContents.visible = false` (zero render cost),
	# while open market bins, workshop benches, carts & inspected containers set `visible = true`!
	var contents := Node3D.new()
	contents.name = "StoredContents"
	contents.visible = contents_visible
	contents.position = Vector3(0.0, lift_pal + csz.y * 0.62, 0.0)
	root.add_child(contents)
	sync_container_contents(root, stored_items, contents_visible)
	return root


func sync_container_contents(container_node: Node3D, stored_items: Dictionary, contents_visible: bool) -> void:
	if container_node == null:
		return
	var contents := container_node.get_node_or_null("StoredContents") as Node3D
	if contents == null:
		return
	contents.visible = contents_visible
	# Reconcile child `ItemProp_<good>` nodes so every non-zero good inside the container has its physical prop node!
	var want_ids: Array[String] = []
	for gk_v: Variant in stored_items.keys():
		var gk: String = str(gk_v)
		if float(stored_items[gk]) >= 0.25 and (ITEM_SPECS.has(gk) or TOOL_ITEM_SPECS.has(gk)):
			want_ids.append(gk)
	want_ids.sort()

	var existing: Dictionary = {}
	for ch: Node in contents.get_children():
		var gid: String = str(ch.get_meta("item_id", ""))
		if gid == "" or not want_ids.has(gid):
			ch.free()
		else:
			existing[gid] = ch

	var n_items: int = want_ids.size()
	for idx: int in range(n_items):
		var gid2: String = want_ids[idx]
		var qty_f: float = float(stored_items.get(gid2, 0.0))
		var prop_n: Node3D = existing.get(gid2, null) as Node3D
		if prop_n == null:
			prop_n = instantiate_item_prop(gid2, 0.72)
			prop_n.set_meta("item_id", gid2)
			contents.add_child(prop_n)
		var ring_r: float = 0.0 if n_items == 1 else 0.18
		var ang: float = TAU * float(idx) / float(maxi(1, n_items))
		var stack_sc: float = clampf(0.62 + log(qty_f + 1.0) * 0.09, 0.62, 0.96)
		prop_n.position = Vector3(cos(ang) * ring_r, 0.02 * float(idx % 2), sin(ang) * ring_r)
		prop_n.rotation.y = ang * 0.5
		prop_n.scale = Vector3.ONE * stack_sc
		prop_n.set_meta("qty", qty_f)


func _ensure_item_parts(item_id: String) -> void:
	if _item_mesh_cache.has(item_id):
		return
	var spec: Dictionary = ITEM_SPECS[item_id] as Dictionary
	var parts: Array = []

	# Priority 1: Dedicated trade-good `.glb` from the prop session (`res://data/props/trade/<trade_glb>.glb` or `pieces/props/<trade_glb>.glb`)
	var t_glb: String = str(spec.get("trade_glb", item_id))
	for cand_p: String in [
		"%s/%s.glb" % [TRADE_PROPS_DIR, item_id],
		"%s/%s.glb" % [TRADE_PROPS_DIR, t_glb],
		"%s/%s.glb" % [CHAR_PROPS_DIR, t_glb],
	]:
		parts = _extract_glb_meshes(cand_p, 0.55)
		if not parts.is_empty():
			_item_mesh_cache[item_id] = parts
			_item_source_kind[item_id] = "trade_glb"
			return

	# Priority 2: Authentic prototype in `resources.glb` or `catalog-props.glb` (for raw minerals, bales, scrap, clay pots)
	if vehicles_loader != null:
		var r_proto: String = str(spec.get("res_proto", ""))
		if r_proto != "":
			parts = _extract_vehicle_proto_parts("resources", r_proto, 0.42)
			if not parts.is_empty():
				_item_mesh_cache[item_id] = parts
				_item_source_kind[item_id] = "vehicles_proto"
				return
		var c_proto: String = str(spec.get("cat_proto", ""))
		if c_proto != "" and item_id in ["charcoal_fuel", "ancient_salvage", "poultice"]:
			parts = _extract_vehicle_proto_parts("catalog-props", c_proto, 0.48)
			if not parts.is_empty():
				_item_mesh_cache[item_id] = parts
				_item_source_kind[item_id] = "vehicles_proto"
				return

	# Priority 3: Authentic character hand-prop `.glb` (`sack.glb`, `basket.glb`, `bread.glb`, `book.glb`, `scroll.glb`, `cup.glb`, `purse.glb`, `hammer.glb`)
	# paired with item-specific color/brass trim so `rice`, `flour`, `cotton_bale`, `lens_blanks`, `precision_parts`, `brass_optics` are visually distinct!
	var h_prop: String = str(spec.get("hand_prop", ""))
	if h_prop != "" and item_id in ["frostoat", "snowpotato", "apricot", "flatbread", "spiced_chai", "almanacs", "palm_paper", "fine_tools", "talents", "rupees", "qiviut_wool"]:
		parts = _extract_glb_meshes("%s/%s.glb" % [CHAR_PROPS_DIR, h_prop], 0.48)
		if not parts.is_empty():
			_item_mesh_cache[item_id] = parts
			_item_source_kind[item_id] = "char_prop_glb"
			return

	# Priority 4: Clean, low-poly multi-part PBR parcel/case mesh tailored to the good's exact form factor
	parts = _build_tailored_good_parts(item_id, spec)
	_item_mesh_cache[item_id] = parts
	_item_source_kind[item_id] = "compound_mesh"


func _ensure_tool_parts(tool_id: String) -> void:
	if _item_mesh_cache.has(tool_id):
		return
	var spec: Dictionary = TOOL_ITEM_SPECS[tool_id] as Dictionary
	var t_glb: String = str(spec.get("trade_glb", ""))
	if t_glb != "":
		var p0: Array = _extract_glb_meshes("%s/%s.glb" % [CHAR_PROPS_DIR, t_glb], 0.50)
		if not p0.is_empty():
			_item_mesh_cache[tool_id] = p0
			_item_source_kind[tool_id] = "trade_glb"
			return
	var g_id: String = str(spec.get("glb", tool_id))
	var parts: Array = _extract_glb_meshes("%s/%s.glb" % [CHAR_PROPS_DIR, g_id], 0.50)
	if parts.is_empty():
		parts = _build_tailored_good_parts(tool_id, {"cat": "upkeep_good", "tint": Color(0.75, 0.65, 0.40)})
		_item_source_kind[tool_id] = "compound_mesh"
	else:
		_item_source_kind[tool_id] = "char_prop_glb"
	_item_mesh_cache[tool_id] = parts


func _ensure_container_parts(c_kind: String) -> void:
	if _container_mesh_cache.has(c_kind):
		return
	var spec: Dictionary = CONTAINER_SPECS.get(c_kind, {"size": Vector3(0.85, 0.70, 0.70)}) as Dictionary
	var c_proto: String = str(spec.get("cat_proto", ""))
	if vehicles_loader != null and c_proto != "":
		var vparts: Array = _extract_vehicle_proto_parts("catalog-props", c_proto, 1.15)
		if not vparts.is_empty():
			_container_mesh_cache[c_kind] = vparts
			return

	var sz: Vector3 = spec.get("size", Vector3(0.86, 0.68, 0.68)) as Vector3
	var parts: Array = []
	var body_bm := BoxMesh.new()
	body_bm.size = Vector3(sz.x, sz.y * 0.86, sz.z)
	var lid_bm := BoxMesh.new()
	lid_bm.size = Vector3(sz.x + 0.04, sz.y * 0.16, sz.z + 0.04)
	var is_metal_box: bool = c_kind in ["optic_strongbox", "treasury_coffer"]
	var main_mat: Material = _mat("timber_dark" if is_metal_box else "timber_warm", Color(0.30, 0.21, 0.13) if is_metal_box else Color(0.52, 0.36, 0.20))
	var trim_mat: Material = _mat("gilt_bronze" if c_kind == "treasury_coffer" else "brass", Color(0.88, 0.70, 0.28))
	parts.append({"mesh": body_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, sz.y * 0.43, 0.0)), "mat": main_mat})
	parts.append({"mesh": lid_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, sz.y * 0.92, 0.0)), "mat": trim_mat if is_metal_box else main_mat})
	var strap_bm := BoxMesh.new()
	strap_bm.size = Vector3(0.06, sz.y + 0.02, sz.z + 0.05)
	for sx: float in [-0.28, 0.28]:
		parts.append({"mesh": strap_bm, "xform": Transform3D(Basis.IDENTITY, Vector3(sx * sz.x, sz.y * 0.50, 0.0)), "mat": trim_mat})
	_container_mesh_cache[c_kind] = parts


func _build_tailored_good_parts(item_id: String, spec: Dictionary) -> Array:
	var tint: Color = spec.get("tint", Color(0.80, 0.72, 0.55)) as Color
	var parts: Array = []
	if item_id == "lens_blanks":
		var ring := CylinderMesh.new()
		ring.top_radius = 0.20; ring.bottom_radius = 0.21; ring.height = 0.08; ring.radial_segments = 16
		var glass := CylinderMesh.new()
		glass.top_radius = 0.17; glass.bottom_radius = 0.17; glass.height = 0.09; glass.radial_segments = 16
		parts.append({"mesh": ring, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.04, 0.0)), "mat": _mat("brass", Color(0.86, 0.68, 0.26))})
		parts.append({"mesh": glass, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.045, 0.0)), "mat": _mat("lens_glass", tint)})
	elif item_id in ["precision_parts", "brass_optics"]:
		var box := BoxMesh.new()
		box.size = Vector3(0.38, 0.20, 0.28)
		var tube := CylinderMesh.new()
		tube.top_radius = 0.055; tube.bottom_radius = 0.070; tube.height = 0.36; tube.radial_segments = 12
		parts.append({"mesh": box, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.10, 0.0)), "mat": _mat("timber_dark", Color(0.28, 0.18, 0.11))})
		parts.append({"mesh": tube, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.23, 0.0)), "mat": _mat("brass", tint)})
	elif item_id in ["cloth", "cotton_bale"]:
		var roll := CylinderMesh.new()
		roll.top_radius = 0.13; roll.bottom_radius = 0.13; roll.height = 0.48; roll.radial_segments = 14
		var m_cloth := _tinted_std(tint, 0.85, 0.0)
		parts.append({"mesh": roll, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.13, -0.07)), "mat": m_cloth})
		parts.append({"mesh": roll, "xform": Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(0.0, 0.13, 0.09)), "mat": m_cloth})
	elif item_id == "bronze_ingots":
		var bar := BoxMesh.new()
		bar.size = Vector3(0.34, 0.08, 0.12)
		var m_brz := _mat("gilt_bronze", tint)
		for bi: int in range(3):
			parts.append({"mesh": bar, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.04 + float(bi / 2) * 0.08, (-0.07 if bi == 0 else (0.07 if bi == 1 else 0.0)))), "mat": m_brz})
	else:
		# Tied burlap sack / tea chest parcel
		var parcel := BoxMesh.new()
		parcel.size = Vector3(0.38, 0.28, 0.30)
		parts.append({"mesh": parcel, "xform": Transform3D(Basis.IDENTITY, Vector3(0.0, 0.14, 0.0)), "mat": _tinted_std(tint, 0.82, 0.05)})
	return parts


func _extract_glb_meshes(res_path: String, max_extent_target: float) -> Array:
	if not FileAccess.file_exists(res_path) or KratorGalleryNav.is_lfs_pointer(res_path):
		return []
	var root: Node = null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(res_path), st) == OK:
		root = doc.generate_scene(st)
	elif ResourceLoader.exists(res_path):
		var sc_res := load(res_path)
		if sc_res is PackedScene:
			root = (sc_res as PackedScene).instantiate()
	if root == null:
		return []

	var raw: Array = []
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	for n_v: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n_v as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var xf: Transform3D = _accum_local_xform(root, mi)
		var ab: AABB = xf * mi.mesh.get_aabb()
		bmin = bmin.min(ab.position)
		bmax = bmax.max(ab.end)
		raw.append({"mesh": mi.mesh, "xform": xf, "mat": mi.material_override})
	if root is MeshInstance3D and (root as MeshInstance3D).mesh != null:
		var mroot := root as MeshInstance3D
		var ab0: AABB = mroot.mesh.get_aabb()
		bmin = bmin.min(ab0.position)
		bmax = bmax.max(ab0.end)
		raw.append({"mesh": mroot.mesh, "xform": Transform3D.IDENTITY, "mat": mroot.material_override})
	root.free()
	if raw.is_empty():
		return []

	var span: Vector3 = bmax - bmin
	var max_dim: float = maxf(0.05, maxf(span.x, maxf(span.y, span.z)))
	var sc: float = clampf(max_extent_target / max_dim, 0.35, 1.85)
	var center_xz := Vector3((bmin.x + bmax.x) * 0.5, bmin.y, (bmin.z + bmax.z) * 0.5)
	for rd_v: Variant in raw:
		var rd: Dictionary = rd_v as Dictionary
		var xf0: Transform3D = rd["xform"] as Transform3D
		xf0.origin = (xf0.origin - center_xz) * sc
		xf0.basis = xf0.basis.scaled(Vector3.ONE * sc)
		rd["xform"] = xf0
	return raw


func _extract_vehicle_proto_parts(col_id: String, key: String, max_extent_target: float) -> Array:
	if vehicles_loader == null or not vehicles_loader.has_method("get_proto"):
		return []
	var proto: Dictionary = vehicles_loader.call("get_proto", col_id, key, 0) as Dictionary
	if proto.is_empty():
		return []
	var surfs: Array = proto.get("surfaces", []) as Array
	if surfs.is_empty():
		return []
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	var meshes: Array[ArrayMesh] = []
	for si: int in range(surfs.size()):
		var sd: Dictionary = surfs[si] as Dictionary
		var am: ArrayMesh = sd.get("array_mesh", null) as ArrayMesh
		if am == null or am.get_surface_count() == 0:
			continue
		var ab: AABB = am.get_aabb()
		bmin = bmin.min(ab.position)
		bmax = bmax.max(ab.end)
		meshes.append(am)
	if meshes.is_empty():
		return []
	var span: Vector3 = bmax - bmin
	var max_d: float = maxf(0.1, maxf(span.x, maxf(span.y, span.z)))
	var sc: float = clampf(max_extent_target / max_d, 0.18, 1.25)
	var off := Vector3(-(bmin.x + bmax.x) * 0.5 * sc, -bmin.y * sc, -(bmin.z + bmax.z) * 0.5 * sc)
	var xform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * sc), off)
	var out: Array = []
	for am_use: ArrayMesh in meshes:
		out.append({"mesh": am_use, "xform": xform, "mat": null})
	return out


static func _accum_local_xform(anc: Node, leaf: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = leaf
	while cur != null and cur != anc:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


func _mat(mat_key: String, fallback_col: Color) -> Material:
	if mat_lib != null and mat_lib.has_method("get_mat"):
		var m: Material = mat_lib.call("get_mat", mat_key) as Material
		if m != null:
			return m
	return _tinted_std(fallback_col, 0.55, 0.25)


func _tinted_std(col: Color, rough: float, met: float) -> StandardMaterial3D:
	var ck := "%s|%.2f|%.2f" % [col.to_html(false), rough, met]
	if _tinted_mat_cache.has(ck):
		return _tinted_mat_cache[ck] as StandardMaterial3D
	var sm := StandardMaterial3D.new()
	sm.albedo_color = col
	sm.roughness = rough
	sm.metallic = met
	_tinted_mat_cache[ck] = sm
	return sm
