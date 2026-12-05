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
extends KratorItemCatalog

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
		"label": "Uppu-Mētu Evaporite Salt",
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
		"label": "Kulhir-Kuppam Dried Tea & Cardamom",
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
		"trade_glb": "crown_flint_lens_case",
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
	"birch_tar": {
		"label": "Birch-Bark Waterproofing Tar",
		"cat": "frontier_import",
		"origin": "Bartered (NW Camp & Sasquatch Moot)",
		"culture": "sasquatch",
		"unit_kg": 8.0,
		"density_kg_m3": 960.0, # 8.33 L / pitch keg
		"price_t": 3.4,
		"food": false,
		"hand_prop": "bucket",
		"trade_glb": "birch_tar_cask",
		"res_proto": "",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.20, 0.16, 0.14),
	},
	"ivanchai": {
		"label": "Pressed Khaayken Ivan-Chai Brick",
		"cat": "specialty_food",
		"origin": "Imported (Leng & Northern Pass)",
		"culture": "sasquatch",
		"unit_kg": 5.0,
		"density_kg_m3": 520.0, # 9.62 L / fermented tea-brick bundle
		"price_t": 3.6,
		"food": true,
		"quality": 1.28,
		"hand_prop": "basket",
		"trade_glb": "ivanchai_brick_bundle",
		"res_proto": "",
		"cat_proto": "",
		"container": "slatted_crate",
		"tint": Color(0.42, 0.22, 0.28),
	},
	"amber": {
		"label": "North-Rim Fossil Amber",
		"cat": "frontier_import",
		"origin": "Bartered (Sasquatch Silent Moot)",
		"culture": "sasquatch",
		"unit_kg": 4.0,
		"density_kg_m3": 1080.0, # 3.70 L / fur-lined amber strongbox
		"price_t": 12.5,
		"food": false,
		"hand_prop": "purse",
		"trade_glb": "north_rim_amber_strongbox",
		"res_proto": "res_amber",
		"cat_proto": "",
		"container": "optic_strongbox",
		"tint": Color(0.92, 0.54, 0.12),
	},
	"placer_gold": {
		"label": "Outer-Wall Stream Placer Gold",
		"cat": "frontier_import",
		"origin": "Bartered (Sasquatch Silent Moot)",
		"culture": "sasquatch",
		"unit_kg": 2.5,
		"density_kg_m3": 4200.0, # 0.60 L / buckskin nugget poke
		"price_t": 18.0,
		"food": false,
		"hand_prop": "purse",
		"trade_glb": "placer_gold_pouch",
		"res_proto": "res_gold",
		"cat_proto": "",
		"container": "treasury_coffer",
		"tint": Color(0.96, 0.78, 0.22),
	},
	"spirits": {
		"label": "High-Pass Spiced Arrack & Malt",
		"cat": "specialty_food",
		"origin": "Imported & Brewed (Rivet & Yak Tavern)",
		"culture": "ardent",
		"unit_kg": 7.0,
		"density_kg_m3": 940.0, # 7.45 L / brass-hooped spirit keg
		"price_t": 4.8,
		"food": true,
		"quality": 1.22,
		"hand_prop": "copper_lota",
		"trade_glb": "spiced_arrack_keg",
		"res_proto": "",
		"cat_proto": "",
		"container": "banded_barrel",
		"tint": Color(0.56, 0.30, 0.16),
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
		"label": "Alpine Golhdu-Rūttu Herb",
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
		"label": "Jamtōkku Spiced Masala Chai",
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
		"origin": "Local (Golhdu-Rūttu Apothecary)",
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
		"label": "Jamtōkku Crown Rupees (12 Rp = 1 Talent)",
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
# a container's `sections`: how many goods it keeps apart, each on its own strip of the floor; `stack`: how high closed
# ones are piled in a bay (an open bin or rick is never stacked: its load would be hidden and crushed); `bulk`: it holds
# its goods loose, drawn as a heap at its fill, not as parcels
const CONTAINER_SPECS: Dictionary = {
	"grain_bin": {
		"label": "Banded Granary Bin", "cat_proto": "generic_trade_bin",
		"size": Vector3(1.05, 0.86, 1.05), "cap_m3": 0.64, "cap_kg": 480.0, "tare_kg": 38.0, "sections": 1, "stack": 1, "bulk": true,
	},
	"banded_barrel": {
		"label": "Iron-Hooped Provision Cask", "cat_proto": "generic_trade_barrel",
		"size": Vector3(0.68, 0.88, 0.68), "cap_m3": 0.22, "cap_kg": 240.0, "tare_kg": 24.0, "sections": 1, "stack": 2,
	},
	"slatted_crate": {
		"label": "Stamped Royal Pass Cargo Crate", "cat_proto": "",
		"size": Vector3(0.92, 0.72, 0.76), "cap_m3": 0.36, "cap_kg": 380.0, "tare_kg": 26.0, "sections": 2, "stack": 3,
	},
	"optic_strongbox": {
		"label": "Brass-Bound Optical & Almanac Chest", "cat_proto": "",
		"size": Vector3(0.86, 0.56, 0.58), "cap_m3": 0.16, "cap_kg": 260.0, "tare_kg": 32.0, "sections": 2, "stack": 3,
	},
	"corded_bale": {
		"label": "Corded Caravan Fibre Bale", "cat_proto": "job_bales",
		"size": Vector3(0.96, 0.68, 0.74), "cap_m3": 0.44, "cap_kg": 220.0, "tare_kg": 10.0, "sections": 1, "stack": 2,
	},
	"larder_chest": {
		"label": "Carved Household Pantry Larder", "cat_proto": "generic_trade_larder",
		"size": Vector3(0.88, 0.84, 0.62), "cap_m3": 0.30, "cap_kg": 220.0, "tare_kg": 28.0, "sections": 2, "stack": 1,
	},
	"fuel_rick": {
		"label": "Stacked Charcoal & Cedar Fuel Rick", "cat_proto": "hl_rus_woodpile",
		"size": Vector3(1.15, 0.78, 0.82), "cap_m3": 0.68, "cap_kg": 320.0, "tare_kg": 18.0, "sections": 1, "stack": 1, "bulk": true,
	},
	"treasury_coffer": {
		"label": "Raja's Seal Subsidy Strongbox", "cat_proto": "",
		"size": Vector3(0.76, 0.52, 0.52), "cap_m3": 0.11, "cap_kg": 420.0, "tare_kg": 44.0, "sections": 1, "stack": 2,
	},
}

func _init() -> void:
	default_culture = "jimjam"
	register_specs(ITEM_SPECS, TOOL_ITEM_SPECS, CONTAINER_SPECS)


func setup(p_vehicles_loader: RefCounted = null, p_mat_lib: RefCounted = null) -> void:
	register_specs(ITEM_SPECS, TOOL_ITEM_SPECS, CONTAINER_SPECS)
	super.setup(p_vehicles_loader, p_mat_lib)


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
