class_name SkywatchSimLayer
extends Node3D
## Full Godot-Native Settlement Simulation, Subsidized Trade Economy & Physical Prop Layer for Skywatch (`res://skywatch.tscn`).
## Faithful GDScript twin of Krator's canonical simulation engine (`core/simulation/77-sim-*.js`, `PROPOSAL-ARDENT-JIMJAM.md`,
## `PLAN-MONEY.md`, `PLAN-PILGRIMS.md`, & `SCHEMA.md`):
## - `420` persistent named citizens across Priory halls, Mesa Basement vaults, havelis, townhouses, inns, gates & farmsteads
## - Royal Subsidy Lifeline (`Raja of Jimjam`), Southern Precision Guild Caravan (`Roketstad` & `Ardent`), Northern Frontier
##   Convoy (`Boatmurder` & `Sasquatch`), & Astrological Pilgrim Cohorts (`0` conjured crafts; strict `0.00` Ledger & Money residual!)
## - Walkable Sub-Observatory Mesa Basement (`sw_mesa_cliff_vault` ground-level cart dock + `3` undercroft vaults/workshops)
##   with embodied `Mesa Undercroft Porters` physically on/off-loading carts and carrying cargo up into the Mesa & Priory
## - Explicit physical Mass (`kg`), Bulk Density (`kg/m³`), Volume (`m³` / `L`), and Container/Building Storage Space Budgets
## - 1:1 Physical 3D Prop Representation (`SkywatchItemCatalog`) for all 23 goods, 2 currencies & 12 tools across containers
##   (hidden inside sealed storage when closed; visible on stalls, open docks, loaded carts/caravans, hands & when selected!).

const SkywatchTerrainFlora := preload("res://skywatch/sw_terrain_flora.gd")
const SkywatchItemCatalogScript := preload("res://skywatch/sw_item_catalog.gd")
const KratorVehiclesLoaderScript := preload("res://krator/vehicles_loader.gd")

const TARGET_POPULATION := 420
const NUM_CARTS := 12
const WALK_M_PER_MIN := 80.0
const CART_M_PER_MIN := 66.0
const CART_CAP_M3 := 0.85
const CART_CAP_KG := 320.0
const CARAVAN_CAP_M3 := 4.80
const CARAVAN_CAP_KG := 1650.0

const PHIL_ENTERTAINMENT_PLACES: Array[String] = [
	"sw_chai_tavern",
	"sw_pilgrim_inn",
	"sw_caravanserai",
	"sw_forecourt_plaza",
	"sw_shop_food",
	"sw_shop_spice",
	"sw_stall_0",
	"sw_stall_2",
	"sw_stall_8",
]

const WEEKDAYS: Array[String] = [
	"Sanḍē (Sun-Day)", "Mūnḍē (Moon-Day)", "Faiarḍē (Fire-Day)",
	"Vāṭṭarḍē (Water-Day)", "Vuḍḍē (Wood-Day)", "Gōḷḍuḍē (Gold-Day)", "Ērtuḍē (Earth-Day)",
]

const NEED_KEYS: Array[String] = ["eat", "drink", "sleep", "socialize", "relax", "contemplate", "material"]
const NEED_RATES_PER_MIN: Dictionary = {
	"eat": 120.0 / 1440.0,
	"drink": 156.0 / 1440.0,
	"sleep": 106.0 / 1440.0,
	"socialize": 48.0 / 1440.0,
	"relax": 42.0 / 1440.0,
	"contemplate": 38.0 / 1440.0,
	"material": 24.0 / 1440.0,
}

const FOOD_GOODS: Array[String] = [
	"rice", "frostoat", "snowpotato", "apricot", "flour", "flatbread", "spiced_chai",
]
const ALL_GOODS: Array[String] = [
	"rice", "salt", "tea_leaves", "charcoal_fuel", "cotton_bale", "palm_paper",
	"lens_blanks", "precision_parts", "fine_tools", "bronze_ingots",
	"qiviut_wool", "ancient_salvage",
	"frostoat", "snowpotato", "apricot", "goldroot",
	"flour", "flatbread", "spiced_chai", "cloth", "poultice", "brass_optics", "almanacs",
]
const GOOD_LABELS: Dictionary = {
	"rice": "Lowland Rice",
	"salt": "Evaporite Salt",
	"tea_leaves": "Dried Tea & Spice",
	"charcoal_fuel": "Kiln Charcoal",
	"cotton_bale": "Raw Cotton Bale",
	"palm_paper": "Palm-Folio Reams",
	"lens_blanks": "Optical Lens Blanks",
	"precision_parts": "Roketstad Gears",
	"fine_tools": "Tempered Guild Tools",
	"bronze_ingots": "Cast Bronze Ingots",
	"qiviut_wool": "Qiviut Musk-Wool",
	"ancient_salvage": "Dam-Breach Salvage",
	"frostoat": "Frostoat Grain",
	"snowpotato": "Snowpotatoes",
	"apricot": "Sun-Apricots",
	"goldroot": "Goldroot Herb",
	"flour": "Milled Flour",
	"flatbread": "Tandoor Flatbread",
	"spiced_chai": "Spiced Chai",
	"cloth": "Kalamkari Cloth",
	"poultice": "Goldroot Poultice",
	"brass_optics": "Collimated Optics",
	"almanacs": "Sacred Almanacs",
}

const FIRST_NAMES_M: Array[String] = [
	"Arul", "Kavi", "Devraj", "Senthil", "Bala", "Maran", "Vikram", "Chotu", "Rajan", "Tariq",
	"Navin", "Pranav", "Kiran", "Harish", "Jayan", "Murugan", "Selvam", "Anand", "Dinesh", "Gopal",
	"Qasim", "Zafar", "Tenzin", "Lobsang", "Bao", "Chen", "Farid", "Ishan", "Madhav", "Nikhil",
]
const FIRST_NAMES_F: Array[String] = [
	"Meera", "Ananya", "Kavya", "Selvi", "Priya", "Lakshmi", "Nila", "Valli", "Devi", "Tara",
	"Roshni", "Revathi", "Malathi", "Indira", "Sita", "Padma", "Uma", "Deepa", "Kamala", "Shanti",
	"Yasmin", "Soraya", "Pema", "Dolma", "Mei", "Lin", "Zoya", "Asha", "Bhavana", "Chitra",
]
const SURNAMES: Array[String] = [
	"Vān-Kāval", "Cempu", "Kōṭṭai", "Mirkeṭṭu", "Sērai", "Giḷāsu", "Rūṭṭu", "Kaunṭu",
	"Pāsu", "Kiḷnu", "Nāḍu", "Sundar", "Vēlu", "Tārā", "Qiblai", "Kalam",
]

const CART_DROVER_OUTFIT_ROSTER: Array[Dictionary] = [
	{"people": "northern_pass_caravaneers", "tier": "royal_subsidy_purser", "role": "Royal Subsidy Dock Purser", "hold": {"L": "abacus_ledger", "R": "lantern"}, "col": Color(0.74, 0.20, 0.18)},
	{"people": "northern_pass_caravaneers", "tier": "roketstad_optics_factor", "role": "Roketstad Bonded Optics Factor", "hold": {"R": "brass_spyglass", "L": "abacus_ledger"}, "col": Color(0.22, 0.34, 0.56)},
	{"people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "role": "Cempu Granary Yak-Teamster", "hold": {"R": "goad", "L": "feedbag"}, "col": Color(0.38, 0.42, 0.28)},
	{"people": "northern_pass_caravaneers", "tier": "serai_soda_factor", "role": "Serai Soda-Pan Silk Factor", "hold": {"L": "salt_assay_scale", "R": "goad"}, "col": Color(0.20, 0.54, 0.62)},
	{"people": "northern_pass_caravaneers", "tier": "pioneer_line_courier", "role": "Pioneer Undercroft Relay Drover", "hold": {"R": "lantern", "L": "scroll"}, "col": Color(0.72, 0.52, 0.24)},
	{"people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "role": "Tithe Granary Draft Teamster", "hold": {"R": "goad", "L": "feedbag"}, "col": Color(0.42, 0.46, 0.30)},
	{"people": "northern_pass_caravaneers", "tier": "ardent_silk_guard", "role": "Ardent Customs Convoy Drover", "hold": {"R": "msh_fell_lochaber_axe", "L": "ardent_bronze_horn"}, "col": Color(0.64, 0.24, 0.20)},
	{"people": "northern_pass_caravaneers", "tier": "silent_moot_broker", "role": "Silent-Moot Salt & Truce Broker", "hold": {"R": "cairn_truce_clapper", "L": "salt_assay_scale"}, "col": Color(0.78, 0.80, 0.82)},
	{"people": "northern_pass_caravaneers", "tier": "matok_salvage_drover", "role": "Boatmurder Alloy Freight Drover", "hold": {"R": "msh_bandit_hullcutter_boarding_axe", "L": "rivet_token_ring"}, "col": Color(0.58, 0.26, 0.22)},
	{"people": "northern_pass_caravaneers", "tier": "leng_qiviut_outlander", "role": "Leng Qiviut Bale Carrier", "hold": {"R": "msh_khaayken_spear", "L": "lantern"}, "col": Color(0.76, 0.72, 0.62)},
	{"people": "northern_pass_caravaneers", "tier": "cut_contraband_smuggler", "role": "Night-Pass Bonded Cask Runner", "hold": {"R": "goad", "L": "sack"}, "col": Color(0.28, 0.28, 0.30)},
	{"people": "sasquatch", "tier": "scree_tooth_panner", "role": "Sasquatch Tarn-Clan Trade Porter", "hold": {"R": "sack"}, "scale": 1.35, "col": Color(0.42, 0.30, 0.22)},
]

const CARAVAN_ESCORT_OUTFIT_ROSTER: Dictionary = {
	"royal_subsidy": [
		{"people": "northern_pass_caravaneers", "tier": "royal_subsidy_purser", "role": "Raja's Crown Subsidy Purser", "hold": {"L": "abacus_ledger", "R": "lantern"}, "col": Color(0.84, 0.26, 0.22)},
		{"people": "northern_pass_caravaneers", "tier": "cempu_yak_teamster", "role": "Cempu Royal Stipend Teamster", "hold": {"R": "goad", "L": "feedbag"}, "col": Color(0.52, 0.44, 0.28)},
		{"people": "northern_pass_caravaneers", "tier": "serai_soda_factor", "role": "Serai Salt & Folio Factor", "hold": {"L": "salt_assay_scale", "R": "goad"}, "col": Color(0.22, 0.58, 0.64)},
	],
	"precision_guild": [
		{"people": "northern_pass_caravaneers", "tier": "roketstad_optics_factor", "role": "Roketstad Precision Optics Factor", "hold": {"R": "brass_spyglass", "L": "abacus_ledger"}, "col": Color(0.24, 0.42, 0.70)},
		{"people": "northern_pass_caravaneers", "tier": "ardent_silk_guard", "role": "Ardent Free-Clan Brigandine Escort", "hold": {"R": "msh_fell_lochaber_axe", "L": "ardent_bronze_horn"}, "col": Color(0.68, 0.24, 0.20)},
		{"people": "northern_pass_caravaneers", "tier": "pioneer_line_courier", "role": "Pioneer Beacon-Line Courier", "hold": {"R": "lantern", "L": "scroll"}, "col": Color(0.74, 0.54, 0.24)},
	],
	"north_frontier": [
		{"people": "northern_pass_caravaneers", "tier": "leng_qiviut_outlander", "role": "Leng Qiviut Pass Outlander", "hold": {"R": "msh_khaayken_spear", "L": "lantern"}, "col": Color(0.78, 0.74, 0.64)},
		{"people": "northern_pass_caravaneers", "tier": "matok_salvage_drover", "role": "Boatmurder Hull-Rivet Salvage Drover", "hold": {"R": "msh_bandit_hullcutter_boarding_axe", "L": "rivet_token_ring"}, "col": Color(0.62, 0.26, 0.20)},
		{"people": "sasquatch", "tier": "hoar_wind_packer", "role": "Sasquatch Tarn-Clan Qiviut Packer", "hold": {"L": "feedbag"}, "scale": 1.35, "col": Color(0.46, 0.33, 0.22)},
	],
	"silent_moot": [
		{"people": "northern_pass_caravaneers", "tier": "silent_moot_broker", "role": "Silent-Moot Truce-Quartz Broker", "hold": {"R": "cairn_truce_clapper", "L": "salt_assay_scale"}, "col": Color(0.82, 0.82, 0.84)},
		{"people": "sasquatch", "tier": "bone_larch_elder", "role": "Sasquatch Bone-Larch Truce Elder", "hold": {"R": "cairn_truce_clapper"}, "scale": 1.35, "col": Color(0.76, 0.70, 0.58)},
		{"people": "sasquatch", "tier": "frost_jaw_forager", "role": "Sasquatch Frost-Jaw Tarn Escort", "hold": {"R": "msh_khaayken_spear"}, "scale": 1.35, "col": Color(0.38, 0.26, 0.18)},
	],
}

var terrain: RefCounted = null
var citadel: RefCounted = null
var town: RefCounted = null
var celestial: RefCounted = null
var sim_crowd: Node3D = null
var item_catalog: RefCounted = null

# Core Simulation Registries
var places: Dictionary = {}          # place_id -> Dictionary
var place_ids: Array[String] = []
var warehouse_ids: Array[String] = []
var _places_by_act: Dictionary = {}  # act -> Array[String]
var _shops_by_good: Dictionary = {}  # good -> Array[String]
var nav_nodes: Dictionary = {}       # node_id -> {id, pos: Vector3, road: bool, snap: bool, edges: Array}
var _route_cache: Dictionary = {}    # "src|dst|road" -> Array[String]

var citizens: Array[Dictionary] = []
var carts: Array[Dictionary] = []
var caravans: Array[Dictionary] = []
var storage_containers: Array[Dictionary] = []

# Simulation Clock, Royal Subsidy Money & Strict Zero-Residual Ledger
var sim_minute: float = 0.0
var _accum_min: float = 0.0
var _last_sky_abs_min: float = -1e9
var _last_hour_bucket: int = -1
var _last_day_bucket: int = -1
var imports_enabled: bool = true

var money: Dictionary = {
	"treasury_talents": 640.0,
	"market_talents": 260.0,
	"opening": 0.0,
	"in": 0.0,
	"out": 0.0,
	"subsidy_received": 0.0,
	"customs_received": 0.0,
	"export_revenue": 0.0,
	"pilgrim_revenue": 0.0,
	"import_bills_paid": 0.0,
}
var ledger: Dictionary = {
	"opening": {},
	"made": {},
	"imported": {},
	"exported": {},
	"consumed": {},
	"spoiled": {},
	"short": {},
}

var metrics: Dictionary = {
	"population": 0,
	"workers": 0,
	"dependants": 0,
	"homeless": 0,
	"route_failures": 0,
	"meals_eaten": 0,
	"cooked_meals": 0,
	"eaten_out": 0,
	"drinks_had": 0,
	"errands_completed": 0,
	"porter_hauls": 0,
	"goods_produced": 0.0,
	"cart_deliveries": 0,
	"caravan_trades": 0,
	"royal_subsidy_convoys": 0,
	"precision_guild_convoys": 0,
	"frontier_convoys": 0,
	"active_pilgrims": 8,
	"mean_happiness": 82.0,
	"mean_efficiency": 1.0,
	"active_outdoor": 0,
	"embodied_rigged": 0,
	"embodied_multimesh": 0,
	"by_activity": {},
}
var daily_production: Dictionary = {}
var daily_consumption: Dictionary = {}

# Open-World 3D Embodiment Nodes
var citizens_mmi: MultiMeshInstance3D = null
var carts_mmi: MultiMeshInstance3D = null
var vehicles_loader: RefCounted = null
var vehicles_root: Node3D = null
var storage_root: Node3D = null
var _cart_nodes: Array[Node3D] = []
var _caravan_wagon_nodes: Array = [] # Array[Array[Node3D]]
var _mmi_to_citizen_idx: PackedInt32Array = PackedInt32Array()
var _mmi_to_cart_idx: PackedInt32Array = PackedInt32Array()
var _slot_to_citizen: Dictionary = {}   # sim_crowd npc index -> citizen idx
var _citizen_to_slot: Dictionary = {}   # citizen idx -> sim_crowd npc index
var _last_pool_size: int = 0
var _pool_reassign_acc: float = 99.0
var _storage_sync_acc: float = 99.0
var _selected_storage_idx: int = -1
var _current_sky_day: float = 44.0
var _current_sky_hour: float = 23.5
var _current_sky_state: Dictionary = {}


func setup_simulation(
	p_terrain: RefCounted,
	p_citadel: RefCounted,
	p_town: RefCounted,
	p_celestial: RefCounted,
	p_sim_crowd: Node3D,
	init_day: float,
	init_hour: float,
	init_sky_state: Dictionary = {}
) -> void:
	name = "SkywatchSimLayer"
	terrain = p_terrain
	citadel = p_citadel
	town = p_town
	celestial = p_celestial
	sim_crowd = p_sim_crowd
	_current_sky_day = init_day
	_current_sky_hour = init_hour
	_current_sky_state = init_sky_state

	for g_k: String in ALL_GOODS:
		daily_production[g_k] = 0.0
		daily_consumption[g_k] = 0.0

	vehicles_loader = KratorVehiclesLoaderScript.new()
	vehicles_loader.call("ensure_collection", "carts-sleds")
	vehicles_loader.call("ensure_collection", "catalog-props")
	vehicles_loader.call("ensure_collection", "resources")

	item_catalog = SkywatchItemCatalogScript.new()
	item_catalog.call("setup", vehicles_loader, citadel.get("mat_lib") if citadel != null else null)

	_build_nav_graph()
	_register_all_places()
	_connect_places_to_nav()
	_populate_village(TARGET_POPULATION)
	_spawn_economy_carts_and_caravans()
	_build_storage_containers()
	_seed_initial_stocks_within_budgets()
	reset_ledger()
	_build_embodiment_multimeshes()
	_configure_sim_crowd_pool()

	jump_to_clock(init_day, fposmod(init_hour - 1.5, 24.0))
	step_minutes(90.0)
	jump_to_clock(init_day, init_hour)
	_sync_all_storage_containers(Vector3(-2.6, 6.0, 102.5), true)
	_update_embodiment(Vector3(-2.6, 6.0, 102.5), 0.016, true)


# ===========================================================================
# 1. MULTI-LEVEL 3D NAVIGATION GRAPH (INCLUDING MESA BASEMENT & FRONTIER PASS)
# ===========================================================================

func _add_nav_node(nid: String, pos: Vector3, is_road: bool = false, snap_terrain: bool = true) -> void:
	var p_use: Vector3 = pos
	if snap_terrain and terrain != null:
		p_use.y = float(terrain.height_at(pos.x, pos.z))
	nav_nodes[nid] = {
		"id": nid,
		"pos": p_use,
		"road": is_road,
		"snap": snap_terrain,
		"edges": [],
	}


func _link_nav(a_id: String, b_id: String, road_ok: bool = false, snap_edge: bool = true, cost_mult: float = 1.0) -> void:
	if not nav_nodes.has(a_id) or not nav_nodes.has(b_id):
		return
	var na: Dictionary = nav_nodes[a_id] as Dictionary
	var nb: Dictionary = nav_nodes[b_id] as Dictionary
	var pa: Vector3 = na["pos"] as Vector3
	var pb: Vector3 = nb["pos"] as Vector3
	var dist: float = maxf(0.5, pa.distance_to(pb)) * cost_mult
	(na["edges"] as Array).append({"to": b_id, "cost": dist, "road": road_ok, "snap": snap_edge})
	(nb["edges"] as Array).append({"to": a_id, "cost": dist, "road": road_ok, "snap": snap_edge})


func _build_nav_graph() -> void:
	nav_nodes.clear()
	_route_cache.clear()

	# A. Summit Observatory (+77.16 m) <-> Meridian (+53.02 m) <-> Orrery (+31.25 m) (`snap = false`)
	_add_nav_node("sum_dome", Vector3(0.0, 77.16, 4.8), false, false)
	_add_nav_node("sum_door", Vector3(0.0, 77.13, 13.4), false, false)
	_add_nav_node("st3_a", Vector3(11.5, 69.2, 11.2), false, false)
	_add_nav_node("st3_b", Vector3(16.0, 61.0, -1.0), false, false)
	_add_nav_node("mer_n", Vector3(-3.8, 53.02, -18.2), false, false)
	_add_nav_node("mer_w", Vector3(-18.4, 53.02, 2.0), false, false)
	_add_nav_node("mer_s", Vector3(0.0, 53.02, 19.0), false, false)
	_add_nav_node("mer_e", Vector3(18.4, 53.02, 2.0), false, false)
	_add_nav_node("st2_a", Vector3(-20.2, 45.8, -8.2), false, false)
	_add_nav_node("st2_b", Vector3(-20.5, 38.2, 7.6), false, false)
	_add_nav_node("orr_porch", Vector3(-8.5, 31.25, 20.2), false, false)
	_add_nav_node("orr_s", Vector3(0.0, 31.25, 21.8), false, false)
	_add_nav_node("orr_in", Vector3(0.0, 31.25, 9.5), false, false)

	_link_nav("sum_dome", "sum_door", false, false)
	_link_nav("sum_door", "st3_a", false, false, 1.15)
	_link_nav("st3_a", "st3_b", false, false, 1.15)
	_link_nav("st3_b", "mer_n", false, false, 1.15)
	_link_nav("mer_n", "mer_w", false, false)
	_link_nav("mer_w", "mer_s", false, false)
	_link_nav("mer_s", "mer_e", false, false)
	_link_nav("mer_e", "mer_n", false, false)
	_link_nav("mer_n", "st2_a", false, false, 1.15)
	_link_nav("st2_a", "st2_b", false, false, 1.15)
	_link_nav("st2_b", "orr_porch", false, false, 1.15)
	_link_nav("orr_porch", "orr_s", false, false)
	_link_nav("orr_s", "orr_in", false, false)

	# B. Natural Mesa Crown (`+28.03 m`) Cloister Ring & 7 Skybridges/Minarets
	var mesa_ring: Array = [
		["mesa_s", Vector3(0.0, 28.03, 28.8)],
		["mesa_sw", Vector3(-22.0, 28.03, 19.0)],
		["mesa_w", Vector3(-28.0, 28.03, 8.0)],
		["mesa_nw", Vector3(-21.5, 28.03, -18.5)],
		["mesa_n", Vector3(0.0, 28.03, -29.5)],
		["mesa_ne", Vector3(21.5, 28.03, -18.5)],
		["mesa_e", Vector3(28.0, 28.03, 8.0)],
		["mesa_se", Vector3(22.0, 28.03, 19.0)],
	]
	for mr_v: Variant in mesa_ring:
		var mra: Array = mr_v as Array
		_add_nav_node(str(mra[0]), mra[1] as Vector3, false, false)
	for mi_r: int in mesa_ring.size():
		var cur_k: String = str((mesa_ring[mi_r] as Array)[0])
		var nxt_k: String = str((mesa_ring[(mi_r + 1) % mesa_ring.size()] as Array)[0])
		_link_nav(cur_k, nxt_k, false, false)
	_link_nav("orr_s", "mesa_s", false, false)

	_add_nav_node("mesa_torana", Vector3(0.0, 28.03, 49.5), false, false)
	_link_nav("mesa_s", "mesa_torana", false, false)
	_add_nav_node("mesa_tel_lunar", Vector3(41.5, 28.04, -14.0), false, false)
	_add_nav_node("mesa_tel_app", Vector3(47.5, 28.04, 21.0), false, false)
	_link_nav("mesa_ne", "mesa_tel_lunar", false, false)
	_link_nav("mesa_e", "mesa_tel_lunar", false, false)
	_link_nav("mesa_e", "mesa_tel_app", false, false)
	_link_nav("mesa_se", "mesa_tel_app", false, false)

	if celestial != null and (celestial.get("minarets") is Array):
		var mins: Array = celestial.get("minarets") as Array
		for m_idx: int in mins.size():
			var md: Dictionary = mins[m_idx] as Dictionary
			var bpos: Vector3 = md["base_pos"] as Vector3
			var wspot: Vector3 = md.get("walk_station_pos", md["top_pos"]) as Vector3
			var dir_xz: Vector2 = Vector2(bpos.x, bpos.z).normalized()
			var br_in_id: String = "min_br_in_%d" % m_idx
			var br_out_id: String = "min_br_out_%d" % m_idx
			var sum_id: String = "min_top_%d" % m_idx
			_add_nav_node(br_in_id, Vector3(dir_xz.x * 56.0, 28.05, dir_xz.y * 56.0), false, false)
			_add_nav_node(br_out_id, Vector3(dir_xz.x * 110.5, bpos.y + 0.92, dir_xz.y * 110.5), false, false)
			_add_nav_node(sum_id, wspot, false, false)
			var best_mr: String = "mesa_n"
			var best_md: float = 1e9
			for mr_v2: Variant in mesa_ring:
				var mra2: Array = mr_v2 as Array
				var d2: float = (mra2[1] as Vector3).distance_to(Vector3(dir_xz.x * 56.0, 28.05, dir_xz.y * 56.0))
				if d2 < best_md:
					best_md = d2
					best_mr = str(mra2[0])
			_link_nav(best_mr, br_in_id, false, false)
			_link_nav(br_in_id, br_out_id, false, false, 1.1)
			_link_nav(br_out_id, sum_id, false, false, 1.35)

	# C. Rock-Cut Mesa Stairway, Sanctuary Bailey (`z = 50..168 m`) & Sub-Observatory Mesa Basement (`snap = false` underground!)
	_add_nav_node("stair_cleft_mid", Vector3(0.0, 16.3, 67.5), false, false)
	_add_nav_node("hearth_n", Vector3(0.0, 4.55, 85.0), false, false)
	_add_nav_node("hearth_w", Vector3(-6.8, 4.55, 91.0), false, false)
	_add_nav_node("hearth_e", Vector3(6.8, 4.55, 91.0), false, false)
	_add_nav_node("hearth_s", Vector3(0.0, 4.52, 99.0), true, false)
	_add_nav_node("hearth_cart_turn", Vector3(-18.5, 4.52, 97.2), true, false)
	_add_nav_node("undercroft_dock_out", Vector3(-20.0, 4.52, 81.8), true, false)
	_add_nav_node("undercroft_lower_hall", Vector3(-20.0, 4.52, 60.0), true, false)
	_add_nav_node("undercroft_ramp_bot", Vector3(-20.0, 4.52, 44.0), false, false)
	_add_nav_node("undercroft_ramp_top", Vector3(-20.0, 16.52, 20.6), false, false)
	_add_nav_node("undercroft_w", Vector3(-18.5, 16.52, 0.0), false, false)
	_add_nav_node("undercroft_n", Vector3(0.0, 16.52, -13.0), false, false)
	_add_nav_node("undercroft_e", Vector3(18.5, 16.52, 0.0), false, false)
	_add_nav_node("undercroft_stair_bot", Vector3(26.0, 16.52, 21.0), false, false)
	_add_nav_node("undercroft_stair_top", Vector3(26.0, 28.03, 41.2), false, false)

	_add_nav_node("stepwell_mid", Vector3(23.5, 4.10, 96.0), false, true)
	_add_nav_node("stepwell_kund", Vector3(33.4, 3.28, 98.5), false, true)
	_add_nav_node("priory_gate", Vector3(0.0, 4.52, 104.0), true, false)
	_add_nav_node("bridge_n", Vector3(0.0, 4.55, 110.5), true, false)
	_add_nav_node("bridge_c", Vector3(0.0, 4.55, 132.0), true, false)
	_add_nav_node("bridge_s", Vector3(0.0, 4.55, 153.5), true, false)
	_add_nav_node("arch_s", Vector3(0.0, 2.82, 166.5), true, false)

	_link_nav("mesa_torana", "stair_cleft_mid", false, false, 1.2)
	_link_nav("stair_cleft_mid", "hearth_n", false, false, 1.2)
	_link_nav("hearth_n", "hearth_w", false, false)
	_link_nav("hearth_n", "hearth_e", false, false)
	_link_nav("hearth_w", "hearth_s", false, false)
	_link_nav("hearth_e", "hearth_s", false, false)
	_link_nav("hearth_e", "stepwell_mid", false, true)
	_link_nav("stepwell_mid", "stepwell_kund", false, true)
	_link_nav("hearth_s", "priory_gate", true, false)
	_link_nav("hearth_s", "hearth_cart_turn", true, false)
	_link_nav("hearth_cart_turn", "undercroft_dock_out", true, false)
	_link_nav("hearth_w", "undercroft_dock_out", false, false)
	_link_nav("undercroft_dock_out", "undercroft_lower_hall", true, false)
	_link_nav("undercroft_lower_hall", "undercroft_ramp_bot", false, false)
	_link_nav("undercroft_ramp_bot", "undercroft_ramp_top", false, false, 1.15)
	_link_nav("undercroft_ramp_top", "undercroft_w", false, false)
	_link_nav("undercroft_w", "undercroft_n", false, false)
	_link_nav("undercroft_n", "undercroft_e", false, false)
	_link_nav("undercroft_e", "undercroft_stair_bot", false, false)
	_link_nav("undercroft_stair_bot", "undercroft_stair_top", false, false, 1.15)
	_link_nav("undercroft_stair_top", "mesa_torana", false, false)
	_link_nav("undercroft_stair_top", "mesa_se", false, false)

	_link_nav("priory_gate", "bridge_n", true, false)
	_link_nav("bridge_n", "bridge_c", true, false)
	_link_nav("bridge_c", "bridge_s", true, false)
	_link_nav("bridge_s", "arch_s", true, false)

	# D. Walled `Karavan-Peṭ` Street Grid (`x = -96..+96, z = 168..336`, `y = 2.8 m`)
	var main_zs: Array[float] = [175.0, 188.0, 204.0, 218.0, 234.0, 250.0, 263.0, 276.0, 294.0, 314.0, 328.0, 336.0]
	var prev_ms: String = "arch_s"
	for zi: int in main_zs.size():
		var mz: float = main_zs[zi]
		var nid_m: String = "tw_m_%d" % int(mz)
		_add_nav_node(nid_m, Vector3(0.0, 2.8, mz), true, true)
		_link_nav(prev_ms, nid_m, true, true)
		prev_ms = nid_m

	for row_spec: Array in [
		[175, [-84.0, -72.0, -56.0, -32.0, 0.0, 32.0, 58.0, 84.0], true],
		[204, [-84.0, -60.0, -34.0, -10.5, 0.0, 11.5, 34.0, 60.0, 84.0], true],
		[276, [-96.0, -84.0, -60.0, -34.0, -11.5, 0.0, 11.5, 34.0, 60.0, 84.0, 96.0], true],
		[314, [-84.0, -60.0, -34.0, 0.0, 34.0, 60.0, 84.0], true],
		[328, [-84.0, -48.0, 0.0, 48.0, 84.0], false],
	]:
		var rz_i: int = int(row_spec[0])
		var xs_a: Array = row_spec[1] as Array
		var is_rd: bool = bool(row_spec[2])
		var prev_id: String = ""
		for x_v: Variant in xs_a:
			var xv: float = float(x_v)
			var cid: String = ("tw_m_%d" % rz_i) if absf(xv) < 0.1 else ("tw_r%d_x%d" % [rz_i, int(round(xv))])
			if not nav_nodes.has(cid):
				_add_nav_node(cid, Vector3(xv, 2.8, float(rz_i)), is_rd, true)
			if prev_id != "":
				_link_nav(prev_id, cid, is_rd, true)
			prev_id = cid

	for side_x: int in [-84, 84]:
		var vzs: Array[int] = [175, 204, 238, 276, 314, 328]
		var prv_v: String = ""
		for vz_i: int in vzs:
			var vid: String = "tw_r%d_x%d" % [vz_i, side_x]
			if not nav_nodes.has(vid):
				_add_nav_node(vid, Vector3(float(side_x), 2.8, float(vz_i)), true, true)
			if prv_v != "":
				_link_nav(prv_v, vid, true, true)
			prv_v = vid

	_add_nav_node("tw_serai_gate", Vector3(15.5, 2.8, 234.0), true, true)
	_add_nav_node("tw_serai_court", Vector3(44.5, 2.85, 234.0), true, false)
	_link_nav("tw_m_234", "tw_serai_gate", true, true)
	_link_nav("tw_serai_gate", "tw_serai_court", true, false)

	_add_nav_node("tw_tavern_porch", Vector3(-15.6, 2.80, 214.0), false, true)
	_add_nav_node("tw_tavern_door", Vector3(-19.1, 3.43, 214.0), false, false)
	_add_nav_node("tw_tavern_hall", Vector3(-27.2, 3.43, 214.5), false, false)
	_link_nav("tw_m_218", "tw_tavern_porch", false, true)
	_link_nav("tw_tavern_porch", "tw_tavern_door", false, false)
	_link_nav("tw_tavern_door", "tw_tavern_hall", false, false)

	_add_nav_node("tw_well_n", Vector3(-8.2, 2.8, 221.5), false, true)
	_link_nav("tw_m_218", "tw_well_n", false, true)
	_add_nav_node("tw_well_s", Vector3(9.2, 2.8, 282.5), false, true)
	_link_nav("tw_r276_x12", "tw_well_s", false, true)

	_add_nav_node("wg_west_in", Vector3(-41.5, 1.8, 120.0), false, true)
	_link_nav("tw_r175_x-56", "wg_west_in", false, true)
	_add_nav_node("wg_east_in", Vector3(41.5, 1.8, 144.0), false, true)
	_link_nav("tw_r175_x58", "wg_east_in", false, true)

	# NW Forest Gate (`(-72, 168)`) -> Woodcutters' Camp -> Northern Frontier Trail (`Boatmurder` & `Sasquatch` border pass!)
	_add_nav_node("gate_nw_out", Vector3(-72.0, 2.75, 162.0), true, true)
	_add_nav_node("port_nw_forest", Vector3(-72.0, 2.45, 142.0), true, true)
	_add_nav_node("n_pass_mid", Vector3(-98.0, 2.10, 98.0), true, true)
	_add_nav_node("port_north_frontier", Vector3(-128.0, 1.80, 48.0), true, true)
	_link_nav("tw_r175_x-72", "gate_nw_out", true, true)
	_link_nav("gate_nw_out", "port_nw_forest", true, true)
	_link_nav("port_nw_forest", "n_pass_mid", true, true)
	_link_nav("n_pass_mid", "port_north_frontier", true, true)

	# E. Outlying West & East Agricultural Terraces
	var w_xs: Array[int] = [-114, -152, -190, -220]
	var prev_w: String = "tw_r276_x-96"
	for wx_i: int in w_xs:
		var wid: String = "farm_w_x%d" % wx_i
		_add_nav_node(wid, Vector3(float(wx_i), 2.2, 276.0), true, true)
		_link_nav(prev_w, wid, true, true)
		prev_w = wid
	for wz_f: Array in [["farm_w_z202", 202.0], ["farm_w_z232", 232.0], ["farm_w_z254", 254.0], ["farm_w_z298", 298.0]]:
		_add_nav_node(str(wz_f[0]), Vector3(-152.0, 2.2, float(wz_f[1])), true, true)
	_link_nav("farm_w_z202", "farm_w_z232", true, true)
	_link_nav("farm_w_z232", "farm_w_z254", true, true)
	_link_nav("farm_w_z254", "farm_w_x-152", true, true)
	_link_nav("farm_w_x-152", "farm_w_z298", true, true)
	_add_nav_node("farm_w_orchard", Vector3(-206.0, 2.2, 216.0), false, true)
	_link_nav("farm_w_z232", "farm_w_orchard", false, true)

	var e_xs: Array[int] = [114, 152, 190, 220]
	var prev_e: String = "tw_r276_x96"
	for ex_i: int in e_xs:
		var eid: String = "farm_e_x%d" % ex_i
		_add_nav_node(eid, Vector3(float(ex_i), 2.0, 276.0), true, true)
		_link_nav(prev_e, eid, true, true)
		prev_e = eid
	for ez_f: Array in [["farm_e_z198", 198.0], ["farm_e_z224", 224.0], ["farm_e_z254", 254.0], ["farm_e_z298", 298.0]]:
		_add_nav_node(str(ez_f[0]), Vector3(152.0, 2.0, float(ez_f[1])), true, true)
	_link_nav("farm_e_z198", "farm_e_z224", true, true)
	_link_nav("farm_e_z224", "farm_e_z254", true, true)
	_link_nav("farm_e_z254", "farm_e_x152", true, true)
	_link_nav("farm_e_x152", "farm_e_z298", true, true)
	_add_nav_node("farm_e_orchard", Vector3(206.0, 2.0, 216.0), false, true)
	_link_nav("farm_e_z224", "farm_e_orchard", false, true)

	# F. Royal Jimjam Pass Highway (`z = 336..522 m`) & South-Highway Farm Benches
	var hwy_zs: Array[int] = [352, 378, 404, 430, 456, 474, 500, 522]
	var prev_h: String = "tw_m_336"
	for hz_i: int in hwy_zs:
		var hzf: float = float(hz_i)
		var hid: String = "hwy_z%d" % hz_i
		_add_nav_node(hid, Vector3(SkywatchTerrainFlora.highway_center_x(hzf), SkywatchTerrainFlora.highway_elevation(hzf), hzf), true, true)
		_link_nav(prev_h, hid, true, true)
		prev_h = hid

	var hx378: float = SkywatchTerrainFlora.highway_center_x(378.0)
	_add_nav_node("sf_378_w1", Vector3(hx378 - 28.0, 1.2, 378.0), true, true)
	_add_nav_node("sf_378_w2", Vector3(hx378 - 64.0, 1.2, 378.0), true, true)
	_add_nav_node("sf_378_e1", Vector3(hx378 + 34.0, 1.2, 378.0), true, true)
	_add_nav_node("sf_378_e2", Vector3(hx378 + 72.0, 1.2, 378.0), true, true)
	_add_nav_node("sf_378_wm", Vector3(hx378 + 96.0, 1.2, 378.0), true, true)
	_link_nav("hwy_z378", "sf_378_w1", true, true)
	_link_nav("sf_378_w1", "sf_378_w2", true, true)
	_link_nav("hwy_z378", "sf_378_e1", true, true)
	_link_nav("sf_378_e1", "sf_378_e2", true, true)
	_link_nav("sf_378_e2", "sf_378_wm", true, true)

	var hx430: float = SkywatchTerrainFlora.highway_center_x(430.0)
	_add_nav_node("sf_430_w", Vector3(hx430 - 32.0, -1.2, 430.0), true, true)
	_add_nav_node("sf_430_e1", Vector3(hx430 + 26.0, -1.2, 430.0), true, true)
	_add_nav_node("sf_430_e2", Vector3(hx430 + 60.0, -1.2, 430.0), true, true)
	_link_nav("hwy_z430", "sf_430_w", true, true)
	_link_nav("hwy_z430", "sf_430_e1", true, true)
	_link_nav("sf_430_e1", "sf_430_e2", true, true)


func _nearest_nav_node(pos: Vector3, require_road: bool = false) -> String:
	var best_id: String = ""
	var best_d: float = 1e12
	for nid_v: Variant in nav_nodes.keys():
		var nid: String = str(nid_v)
		var nd: Dictionary = nav_nodes[nid] as Dictionary
		if require_road and not bool(nd["road"]):
			continue
		var np: Vector3 = nd["pos"] as Vector3
		var d: float = Vector2(pos.x - np.x, pos.z - np.z).length() + absf(pos.y - np.y) * 3.5
		if d < best_d:
			best_d = d
			best_id = nid
	return best_id


func find_nav_route(src_node: String, dst_node: String, road_only: bool = false) -> Array[String]:
	if src_node == "" or dst_node == "" or not nav_nodes.has(src_node) or not nav_nodes.has(dst_node):
		return []
	if src_node == dst_node:
		var single: Array[String] = [src_node]
		return single
	var ckey: String = "%s|%s|%d" % [src_node, dst_node, 1 if road_only else 0]
	if _route_cache.has(ckey):
		return _route_cache[ckey] as Array[String]

	var goal_p: Vector3 = (nav_nodes[dst_node] as Dictionary)["pos"] as Vector3
	var open_list: Array[String] = [src_node]
	var g_score: Dictionary = {src_node: 0.0}
	var f_score: Dictionary = {src_node: ((nav_nodes[src_node] as Dictionary)["pos"] as Vector3).distance_to(goal_p)}
	var came_from: Dictionary = {}
	var closed: Dictionary = {}

	while not open_list.is_empty():
		var best_i: int = 0
		var best_f: float = float(f_score.get(open_list[0], 1e12))
		for oi: int in range(1, open_list.size()):
			var fv: float = float(f_score.get(open_list[oi], 1e12))
			if fv < best_f:
				best_f = fv
				best_i = oi
		var cur: String = open_list[best_i]
		open_list.remove_at(best_i)
		if cur == dst_node:
			var rev: Array[String] = [cur]
			var step_k: String = cur
			while came_from.has(step_k):
				step_k = str(came_from[step_k])
				rev.append(step_k)
			rev.reverse()
			_route_cache[ckey] = rev
			return rev
		closed[cur] = true
		var cur_nd: Dictionary = nav_nodes[cur] as Dictionary
		var cur_g: float = float(g_score[cur])
		for ed_v: Variant in (cur_nd["edges"] as Array):
			var ed: Dictionary = ed_v as Dictionary
			if road_only and not bool(ed["road"]):
				continue
			var nb: String = str(ed["to"])
			if closed.has(nb):
				continue
			var tent_g: float = cur_g + float(ed["cost"])
			if tent_g < float(g_score.get(nb, 1e12)):
				came_from[nb] = cur
				g_score[nb] = tent_g
				var nb_p: Vector3 = (nav_nodes[nb] as Dictionary)["pos"] as Vector3
				f_score[nb] = tent_g + nb_p.distance_to(goal_p)
				if not open_list.has(nb):
					open_list.append(nb)

	if road_only:
		var fb: Array[String] = find_nav_route(src_node, dst_node, false)
		_route_cache[ckey] = fb
		return fb
	return []


# ===========================================================================
# 2. PLACES REGISTRY + ARCHITECTURAL STORAGE VOLUME (`m³`) & MASS (`kg`) BUDGETS
# ===========================================================================

func _default_storage_budget_for_kind(kind_s: String, is_store: bool, beds: int) -> Vector2:
	# Returns Vector2(budget_m3, budget_kg) derived from architectural floor bay area × stack height × aisle factor!
	if is_store:
		match kind_s:
			"caravanserai":
				return Vector2(180.0, 72000.0)
			"warehouse":
				return Vector2(145.0, 64000.0)
			"workshop":
				return Vector2(72.0, 38000.0)
		return Vector2(120.0, 52000.0)
	match kind_s:
		"observatory", "library":
			return Vector2(14.0, 6500.0)
		"workshop":
			return Vector2(18.0, 9500.0)
		"shop":
			return Vector2(12.0, 5800.0)
		"stall":
			return Vector2(2.2, 1100.0)
		"inn", "tavern", "dormitory":
			return Vector2(15.0, 7200.0)
		"windmill", "forestry":
			return Vector2(14.0, 6800.0)
		"field", "orchard":
			return Vector2(4.2, 2100.0)
		"home", "farmhouse":
			return Vector2(3.6, 1600.0) if beds >= 14 else Vector2(2.0, 950.0)
		"civic", "guardpost":
			return Vector2(4.5, 2800.0)
	return Vector2(2.0, 1000.0)


func _add_place(spec: Dictionary) -> void:
	var pid: String = str(spec["id"])
	var door_p: Vector3 = spec["door"] as Vector3
	var spots_in: Array = spec.get("spots", []) as Array
	if spots_in.is_empty():
		spots_in = [door_p]
	var kind_s: String = str(spec.get("kind", "civic"))
	var is_store: bool = bool(spec.get("store", false))
	var beds_n: int = int(spec.get("beds", 0))
	var def_bud: Vector2 = _default_storage_budget_for_kind(kind_s, is_store, beds_n)
	var b_m3: float = float(spec.get("budget_m3", def_bud.x))
	var b_kg: float = float(spec.get("budget_kg", def_bud.y))
	var p: Dictionary = {
		"id": pid,
		"name": str(spec.get("name", pid)),
		"kind": kind_s,
		"pos": spec.get("pos", door_p) as Vector3,
		"door": door_p,
		"nav_id": str(spec.get("nav_id", "")),
		"indoor": bool(spec.get("indoor", false)),
		"walkable_interior": bool(spec.get("walkable_interior", false)),
		"subterranean": bool(spec.get("subterranean", false)),
		"spots": spots_in,
		"activities": spec.get("activities", []) as Array,
		"hours": spec.get("hours", [0.0, 24.0]) as Array,
		"beds": beds_n,
		"residents": [],
		"mess": bool(spec.get("mess", false)),
		"pantry": {},
		"posts": spec.get("posts", []) as Array,
		"workers": [],
		"store": is_store,
		"stock": {},
		"shop": spec.get("shop", []) as Array,
		"recipe": spec.get("recipe", {}) as Dictionary,
		"budget_m3": b_m3,
		"budget_kg": b_kg,
		"container_cap_m3": b_m3,
		"container_cap_kg": b_kg,
		"container_indices": [],
	}
	for g_k: String in ALL_GOODS:
		(p["stock"] as Dictionary)[g_k] = 0.0
	places[pid] = p
	place_ids.append(pid)
	if is_store:
		warehouse_ids.append(pid)


func _make_ring_spots(center: Vector3, rad: float, count: int, snap_t: bool = false) -> Array:
	var arr: Array = []
	for i: int in range(count):
		var a: float = TAU * float(i) / float(maxi(1, count)) + 0.25
		var sp := Vector3(center.x + cos(a) * rad, center.y, center.z + sin(a) * rad)
		if snap_t and terrain != null:
			sp.y = float(terrain.height_at(sp.x, sp.z))
		arr.append(sp)
	return arr


func _make_field_spots(center: Vector3, yaw_r: float) -> Array:
	var xf := Transform3D(Basis(Vector3.UP, yaw_r), center)
	var arr: Array = []
	for lx: float in [-8.5, -3.0, 3.0, 8.5]:
		for lz: float in [-5.5, 0.0, 5.5]:
			arr.append(xf * Vector3(lx, 0.46, lz))
	return arr


func _register_all_places() -> void:
	places.clear()
	place_ids.clear()
	warehouse_ids.clear()
	var y0: float = 2.8

	# --- A. Mesa Priory & Summit Observatory Landmarks (100% Import-Dependent Recipes: `palm_paper`, `lens_blanks`, `precision_parts`!) ---
	_add_place({
		"id": "sw_summit_observatory", "name": "Raja's Eye Summit Observatory", "kind": "observatory",
		"pos": Vector3(0.0, 77.16, 0.0), "door": Vector3(0.0, 77.13, 13.4), "nav_id": "sum_door",
		"indoor": true, "walkable_interior": true, "budget_m3": 9.0, "budget_kg": 4800.0,
		"spots": [Vector3(0.0, 77.16, 4.8), Vector3(-5.2, 77.16, 1.8), Vector3(5.2, 77.16, 1.8), Vector3(-3.8, 77.16, -3.6), Vector3(3.8, 77.16, -3.6)],
		"activities": ["WORK", "CONTEMPLATE"],
		"posts": [
			{"role": "Royal Eye Astronomer", "count": 5, "shift": "day", "tier": "skywatch_royal_eye", "people": "jimjam"},
			{"role": "Night-Watch Astronomer", "count": 4, "shift": "night", "tier": "skywatch_royal_eye", "people": "jimjam"},
		],
		"recipe": {"in": {"palm_paper": 0.09, "charcoal_fuel": 0.04, "lens_blanks": 0.02}, "out": {"almanacs": 0.36}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_meridian_terraces", "name": "Meridian Court & Secondary Cupolas", "kind": "observatory",
		"pos": Vector3(0.0, 53.02, 0.0), "door": Vector3(-3.8, 53.02, -18.2), "nav_id": "mer_n",
		"indoor": false, "walkable_interior": true,
		"spots": [Vector3(-17.8, 53.02, -6.0), Vector3(-18.2, 53.02, 4.0), Vector3(17.8, 53.02, 6.0), Vector3(0.0, 53.02, 18.5)],
		"activities": ["WORK", "CONTEMPLATE", "RELAX"],
		"posts": [
			{"role": "Syzygy Heliographer", "count": 4, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
			{"role": "Deep-Sky Observer", "count": 3, "shift": "night", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_orrery_rotunda", "name": "Grand Planetarium & Mechanical Orrery", "kind": "observatory",
		"pos": Vector3(0.0, 31.25, 0.0), "door": Vector3(0.0, 31.25, 21.8), "nav_id": "orr_s",
		"indoor": true, "walkable_interior": true, "budget_m3": 12.0, "budget_kg": 6200.0,
		"spots": _make_ring_spots(Vector3(0.0, 31.26, 0.0), 11.2, 8),
		"activities": ["WORK", "CONTEMPLATE", "SOCIALIZE"],
		"posts": [
			{"role": "Orrery Mechanician", "count": 5, "shift": "day", "tier": "school_wheel_horologer", "people": "jimjam"},
			{"role": "Nocturnal Clock-Keeper", "count": 2, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
		],
		"recipe": {"in": {"precision_parts": 0.04, "palm_paper": 0.08}, "out": {"almanacs": 0.30}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_scholars_residence", "name": "Kaunṭavan Hōḷ — Scholars' Residence", "kind": "dormitory",
		"pos": Vector3(-40.5, 28.18, 8.0), "door": Vector3(-33.0, 28.05, 8.0), "nav_id": "mesa_w",
		"indoor": true, "walkable_interior": true, "beds": 44, "mess": true,
		"spots": [Vector3(-37.5, 28.18, 4.0), Vector3(-42.5, 28.18, 4.0), Vector3(-37.5, 28.18, 12.0), Vector3(-42.5, 28.18, 12.0), Vector3(-40.0, 28.18, 8.0)],
		"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [{"role": "Cloister Steward", "count": 3, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_visitor_residence", "name": "Gesṭu-Van Hōḷ — Visitors' Residence", "kind": "dormitory",
		"pos": Vector3(40.5, 28.18, 8.0), "door": Vector3(33.0, 28.05, 8.0), "nav_id": "mesa_e",
		"indoor": true, "walkable_interior": true, "beds": 34, "mess": true,
		"spots": [Vector3(37.5, 28.18, 4.0), Vector3(42.5, 28.18, 4.0), Vector3(37.5, 28.18, 12.0), Vector3(42.5, 28.18, 12.0), Vector3(40.0, 28.18, 8.0)],
		"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		"posts": [{"role": "Guest-Hall Warden", "count": 3, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_ephemeris_library", "name": "Grand Ephemeris Library", "kind": "library",
		"pos": Vector3(-29.5, 28.18, -27.5), "door": Vector3(-23.5, 28.06, -20.5), "nav_id": "mesa_nw",
		"indoor": true, "walkable_interior": true, "budget_m3": 16.0, "budget_kg": 7600.0,
		"spots": [Vector3(-27.0, 28.18, -24.5), Vector3(-31.5, 28.18, -25.5), Vector3(-28.0, 28.18, -29.8), Vector3(-32.0, 28.18, -29.5), Vector3(-25.5, 28.18, -27.0)],
		"activities": ["WORK", "CONTEMPLATE", "RELAX"],
		"posts": [
			{"role": "Synodical Ephemerist", "count": 10, "shift": "day", "tier": "skywatch_ephemerist", "people": "jimjam"},
			{"role": "Visiting Historian Scribe", "count": 5, "shift": "day", "tier": "visiting_monk_scholar", "people": "historians"},
		],
		"recipe": {"in": {"palm_paper": 0.14, "charcoal_fuel": 0.04}, "out": {"almanacs": 0.48}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_ceremonial_sanctuary", "name": "Sanctuary of the Six Moons", "kind": "sanctuary",
		"pos": Vector3(30.5, 28.18, -26.5), "door": Vector3(24.0, 28.06, -20.0), "nav_id": "mesa_ne",
		"indoor": true, "walkable_interior": true,
		"spots": [Vector3(27.8, 28.18, -24.0), Vector3(31.8, 28.18, -24.5), Vector3(29.0, 28.18, -28.5), Vector3(32.8, 28.18, -28.5)],
		"activities": ["WORK", "CONTEMPLATE", "SOCIALIZE"],
		"posts": [
			{"role": "Six-Moons Cantor-Priest", "count": 7, "shift": "day", "tier": "astronomer_priest", "people": "jimjam"},
			{"role": "Vigil Star-Priest", "count": 4, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_mesa_telescopes", "name": "East Rim Lunar Synod Refractors", "kind": "observatory",
		"pos": Vector3(43.0, 28.04, -14.0), "door": Vector3(41.5, 28.04, -14.0), "nav_id": "mesa_tel_lunar",
		"spots": [Vector3(41.5, 28.04, -14.0), Vector3(40.2, 28.04, -12.2), Vector3(47.8, 28.04, 21.0), Vector3(46.2, 28.04, 19.2)],
		"activities": ["WORK", "CONTEMPLATE"],
		"posts": [
			{"role": "Terrace Refractor Observer", "count": 3, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
			{"role": "Lunar Synod Watcher", "count": 3, "shift": "night", "tier": "skywatch_ephemerist", "people": "jimjam"},
		],
	})

	if celestial != null and (celestial.get("minarets") is Array):
		var mins_p: Array = celestial.get("minarets") as Array
		for m_i: int in mins_p.size():
			var md_p: Dictionary = mins_p[m_i] as Dictionary
			var wsp: Vector3 = md_p.get("walk_station_pos", md_p["top_pos"]) as Vector3
			_add_place({
				"id": str(md_p["id"]), "name": str(md_p["name"]), "kind": "minaret",
				"pos": wsp, "door": wsp, "nav_id": "min_top_%d" % m_i,
				"spots": [wsp, wsp + Vector3(0.6, 0.0, -0.5), wsp + Vector3(-0.6, 0.0, 0.5)],
				"activities": ["WORK", "CONTEMPLATE"],
				"posts": [
					{"role": "Minaret Alidade Watcher", "count": 1, "shift": "day", "tier": "skywatch_heliographer", "people": "jimjam"},
					{"role": "Nocturnal Horizon Sight-Keeper", "count": 1, "shift": "night", "tier": "astronomer_priest", "people": "jimjam"},
				],
			})

	# --- A2. Sub-Observatory Walkable Mesa Basement Warehouses, Workshops & Ground-Level Cart Dock (`Mēsa Aṇḍar-Hōḷ`)! ---
	_add_place({
		"id": "sw_mesa_cliff_vault",
		"name": "Mēsa Aṇḍar-Vōḷṭu — Cliff-Foot Freight Dock & Royal Subsidy Vault",
		"kind": "warehouse",
		"pos": Vector3(-20.0, 4.52, 62.0), "door": Vector3(-20.0, 4.52, 81.8), "nav_id": "undercroft_dock_out",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true, "beds": 8, "mess": true,
		"budget_m3": 165.0, "budget_kg": 76000.0,
		"spots": [
			Vector3(-23.4, 5.05, 81.2), Vector3(-16.6, 5.05, 81.2),
			Vector3(-20.0, 4.54, 72.0), Vector3(-20.0, 4.54, 62.0), Vector3(-20.0, 4.54, 52.0),
		],
		"activities": ["WORK", "SLEEP", "EAT", "BUY"],
		"shop": ["rice", "salt", "charcoal_fuel", "palm_paper", "almanacs"],
		"posts": [
			{"role": "Mesa Undercroft Porter", "count": 6, "shift": "early", "tier": "pass_muleteer", "people": "jimjam"},
			{"role": "Mesa Undercroft Porter", "count": 4, "shift": "market", "tier": "pass_muleteer", "people": "jimjam"},
		],
	})
	_add_place({
		"id": "sw_mesa_optics_cellar",
		"name": "Aṇḍar-Hōḷ Giḷāsu-Vōrk — Sub-Observatory Lens & Clockwork Vault",
		"kind": "workshop",
		"pos": Vector3(-19.0, 16.54, 0.0), "door": Vector3(-18.5, 16.54, 0.0), "nav_id": "undercroft_w",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 68.0, "budget_kg": 38000.0,
		"spots": [
			Vector3(-17.2, 16.54, -3.2), Vector3(-17.2, 16.54, 3.2),
			Vector3(-23.4, 16.54, -4.5), Vector3(-23.4, 16.54, 4.5),
		],
		"activities": ["WORK", "BUY"],
		"shop": ["brass_optics", "fine_tools"],
		"posts": [{"role": "Subterranean Lens-Collimator", "count": 6, "shift": "day", "tier": "calamine_smith", "people": "jimjam"}],
		"recipe": {
			"in": {"lens_blanks": 0.12, "precision_parts": 0.10, "bronze_ingots": 0.10, "charcoal_fuel": 0.08},
			"out": {"brass_optics": 0.34},
			"per_hr": 1.0,
		},
	})
	_add_place({
		"id": "sw_mesa_almanac_depository",
		"name": "Lōṅ-Kaunṭu Vōḷṭu — Subterranean Almanac Press & Bullion Vault",
		"kind": "warehouse",
		"pos": Vector3(0.0, 16.54, -13.2), "door": Vector3(0.0, 16.54, -13.0), "nav_id": "undercroft_n",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 74.0, "budget_kg": 44000.0,
		"spots": [
			Vector3(-3.2, 16.54, -11.6), Vector3(3.2, 16.54, -11.6),
			Vector3(-5.0, 16.54, -16.8), Vector3(5.0, 16.54, -16.8),
		],
		"activities": ["WORK", "CONTEMPLATE", "BUY"],
		"shop": ["almanacs", "palm_paper"],
		"posts": [{"role": "Undercroft Almanac Binder", "count": 5, "shift": "day", "tier": "almanac_factor", "people": "jimjam"}],
		"recipe": {"in": {"palm_paper": 0.14, "charcoal_fuel": 0.04}, "out": {"almanacs": 0.40}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_mesa_provisions_cellar",
		"name": "Mēsa Dippu Sṭōr — Priory Deep Reserve Granary & Cold Cellar",
		"kind": "warehouse",
		"pos": Vector3(19.0, 16.54, 0.0), "door": Vector3(18.5, 16.54, 0.0), "nav_id": "undercroft_e",
		"indoor": true, "walkable_interior": true, "subterranean": true, "store": true,
		"budget_m3": 118.0, "budget_kg": 56000.0,
		"spots": [
			Vector3(16.8, 16.54, -3.0), Vector3(16.8, 16.54, 3.0),
			Vector3(21.5, 16.54, -6.0), Vector3(21.5, 16.54, 6.0),
		],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "frostoat", "flour", "snowpotato", "apricot", "cloth"],
		"posts": [{"role": "Deep-Cellar Tally-Keeper", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})

	# --- B. Enclosed Sanctuary Forecourt, Sacred Hearth & Contact-Spring Stepwell Kund ---
	_add_place({
		"id": "sw_forecourt_plaza", "name": "Sacred Hearth Fire-Court", "kind": "sacred_plaza",
		"pos": Vector3(0.0, 4.55, 91.0), "door": Vector3(0.0, 4.55, 85.5), "nav_id": "hearth_n",
		"spots": _make_ring_spots(Vector3(0.0, 4.58, 91.0), 6.2, 10),
		"activities": ["WORK", "SOCIALIZE", "RELAX", "CONTEMPLATE"],
		"posts": [{"role": "Sacred Hearth Fire-Keeper", "count": 4, "shift": "late", "tier": "oracle_attendant", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_stepwell_kund", "name": "Contact-Spring Stepwell Kund", "kind": "well",
		"pos": Vector3(38.0, 3.25, 98.5), "door": Vector3(33.4, 3.28, 98.5), "nav_id": "stepwell_kund",
		"spots": [Vector3(33.2, 3.28, 97.2), Vector3(33.2, 3.28, 99.8), Vector3(34.5, 3.25, 95.8), Vector3(34.5, 3.25, 101.2)],
		"activities": ["DRINK", "RELAX", "SOCIALIZE"],
	})

	# --- C. Walled `Karavan-Peṭ` Civic, Hospitality, Warehouses, Wells, Shops & Bazaar Stalls ---
	_add_place({
		"id": "sw_well_north", "name": "North Bazaar Windlass Well", "kind": "well",
		"pos": Vector3(-10.5, y0, 221.5), "door": Vector3(-8.2, y0, 221.5), "nav_id": "tw_well_n",
		"spots": _make_ring_spots(Vector3(-10.5, y0, 221.5), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_well_south", "name": "South Crossroads Public Well", "kind": "well",
		"pos": Vector3(11.5, y0, 282.5), "door": Vector3(9.2, y0, 282.5), "nav_id": "tw_well_s",
		"spots": _make_ring_spots(Vector3(11.5, y0, 282.5), 2.35, 6, true),
		"activities": ["DRINK", "SOCIALIZE"],
	})
	_add_place({
		"id": "sw_caravanserai", "name": "Raja-Pāsu Courtyard Caravanserai", "kind": "caravanserai",
		"pos": Vector3(53.0, y0, 234.0), "door": Vector3(15.8, y0, 234.0), "nav_id": "tw_serai_court",
		"indoor": false, "walkable_interior": true, "beds": 38, "mess": true, "store": true,
		"budget_m3": 178.0, "budget_kg": 68000.0,
		"spots": _make_ring_spots(Vector3(45.5, y0 + 0.05, 234.0), 7.5, 12),
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"shop": ["rice", "spiced_chai", "flatbread", "frostoat", "cloth", "fine_tools", "brass_optics", "almanacs", "qiviut_wool"],
		"posts": [
			{"role": "Caravan Sarai Factor", "count": 5, "shift": "market", "tier": "serai_soda_factor", "people": "northern_pass_caravaneers"},
			{"role": "Qiblai Silk Factor", "count": 4, "shift": "market", "tier": "ardent_silk_guard", "people": "northern_pass_caravaneers"},
			{"role": "Convoy Muleteer", "count": 4, "shift": "early", "tier": "cempu_yak_teamster", "people": "northern_pass_caravaneers"},
		],
	})
	_add_place({
		"id": "sw_pilgrim_inn", "name": "Sēvan-Sṭār Coaching Inn & Hostel", "kind": "inn",
		"pos": Vector3(-34.0, y0, 308.0), "door": Vector3(-15.0, y0, 308.0), "nav_id": "tw_m_314",
		"indoor": true, "beds": 28, "mess": true,
		"spots": [Vector3(-13.8, y0, 305.5), Vector3(-13.8, y0, 310.5), Vector3(-16.2, y0, 308.0)],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX"],
		"hours": [5.5, 23.5],
		"posts": [{"role": "Coaching-Inn Hosteler", "count": 7, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"flour": 0.24, "tea_leaves": 0.10, "charcoal_fuel": 0.08}, "out": {"flatbread": 0.52, "spiced_chai": 0.36}, "per_hr": 1.0},
	})
	_add_place({
		"id": "sw_chai_tavern", "name": "Chai Karavan Hausu (Chai & Caravan Inn)", "kind": "tavern",
		"pos": Vector3(-26.5, y0 + 0.63, 214.0), "door": Vector3(-19.1, y0 + 0.63, 214.0), "nav_id": "tw_tavern_hall",
		"indoor": true, "walkable_interior": true, "beds": 12, "mess": true,
		"spots": [
			Vector3(-33.70, 3.43, 215.75),
			Vector3(-29.20, 3.43, 212.40),
			Vector3(-29.20, 3.43, 216.20),
			Vector3(-25.40, 3.43, 214.20),
			Vector3(-15.20, y0, 211.50),
			Vector3(-15.20, y0, 216.50),
		],
		"activities": ["SLEEP", "WORK", "EAT", "DRINK", "SOCIALIZE", "RELAX", "BUY"],
		"hours": [6.0, 24.0],
		"shop": ["spiced_chai", "flatbread"],
		"posts": [{"role": "Chai-House Brewer", "count": 6, "shift": "late", "tier": "chai_wallah", "people": "jimjam"}],
		"recipe": {"in": {"tea_leaves": 0.18, "goldroot": 0.08, "charcoal_fuel": 0.08}, "out": {"spiced_chai": 0.85, "flatbread": 0.28}, "per_hr": 1.0},
	})

	_add_place({
		"id": "sw_customs_warehouse", "name": "Royal Pass Bonded Customs Warehouse", "kind": "warehouse",
		"pos": Vector3(68.0, y0, 299.0), "door": Vector3(68.0, y0, 286.0), "nav_id": "tw_r276_x60",
		"indoor": true, "store": true, "beds": 4, "mess": true,
		"budget_m3": 140.0, "budget_kg": 62000.0,
		"spots": [Vector3(64.0, y0, 285.5), Vector3(71.0, y0, 285.5), Vector3(67.5, y0, 283.5)],
		"activities": ["WORK", "SLEEP", "BUY"],
		"shop": ["rice", "frostoat", "flour", "cloth", "fine_tools", "brass_optics"],
		"posts": [{"role": "Customs Warehouse Factor", "count": 4, "shift": "day", "tier": "royal_subsidy_purser", "people": "northern_pass_caravaneers"}],
	})
	_add_place({
		"id": "sw_town_granary", "name": "Bonded Caravan Granary", "kind": "warehouse",
		"pos": Vector3(-70.0, y0, 297.0), "door": Vector3(-70.0, y0, 285.0), "nav_id": "tw_r276_x-60",
		"indoor": true, "store": true,
		"budget_m3": 132.0, "budget_kg": 60000.0,
		"spots": [Vector3(-67.5, y0, 284.5), Vector3(-72.5, y0, 284.5)],
		"activities": ["WORK", "BUY"],
		"shop": ["rice", "frostoat", "snowpotato", "flour", "apricot", "salt"],
		"posts": [{"role": "Granary Tally-Keeper", "count": 4, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_east_granary", "name": "Priory Tithe Granary", "kind": "warehouse",
		"pos": Vector3(176.0, 2.0, 256.0), "door": Vector3(176.0, 2.0, 268.0), "nav_id": "farm_e_x190",
		"indoor": true, "store": true,
		"budget_m3": 88.0, "budget_kg": 42000.0,
		"spots": [Vector3(173.5, 2.0, 269.0), Vector3(178.5, 2.0, 269.0)],
		"activities": ["WORK", "BUY"],
		"shop": ["frostoat", "snowpotato", "apricot"],
		"posts": [{"role": "Tithe Granary Factor", "count": 3, "shift": "early", "tier": "cempu_villager", "people": "jimjam"}],
	})

	_add_place({
		"id": "sw_magistrate_court", "name": "Pass-Magistrate's Kacheri Court", "kind": "civic",
		"pos": Vector3(31.0, y0, 304.0), "door": Vector3(16.5, y0, 304.0), "nav_id": "tw_m_294",
		"indoor": true, "beds": 6, "mess": true, "budget_m3": 6.0, "budget_kg": 4500.0,
		"spots": [Vector3(15.5, y0, 301.5), Vector3(15.5, y0, 306.5), Vector3(18.0, y0, 304.0)],
		"activities": ["WORK", "SLEEP", "SOCIALIZE"],
		"posts": [{"role": "Kacheri Pass-Clerk", "count": 7, "shift": "day", "tier": "almanac_factor", "people": "jimjam"}],
	})
	_add_place({
		"id": "sw_optics_smithy", "name": "Birāsu Giḷāsu Kiḷnu (Brass & Optics Guild)", "kind": "workshop",
		"pos": Vector3(23.0, y0, 183.0), "door": Vector3(14.5, y0, 183.0), "nav_id": "tw_m_188",
		"indoor": false, "walkable_interior": true, "beds": 6, "budget_m3": 20.0, "budget_kg": 11000.0,
		"spots": [Vector3(21.5, y0 + 0.2, 181.5), Vector3(24.5, y0 + 0.2, 184.8), Vector3(15.8, y0, 182.5), Vector3(15.8, y0, 184.5)],
		"activities": ["WORK", "SLEEP", "BUY"],
		"shop": ["brass_optics", "fine_tools"],
		"posts": [{"role": "Calamine Lens-Smith", "count": 9, "shift": "day", "tier": "calamine_smith", "people": "jimjam"}],
		"recipe": {
			"in": {"lens_blanks": 0.14, "precision_parts": 0.12, "bronze_ingots": 0.14, "charcoal_fuel": 0.14},
			"out": {"brass_optics": 0.42},
			"per_hr": 1.0,
		},
	})

	var shop_defs: Array = [
		["sw_shop_jeweler", "Astrolabe & Brass Jeweler", Vector3(19.5, y0, 197.0), Vector3(13.2, y0, 197.0), "tw_m_204", 4, "Precision Astrolabe Maker", 5, "school_eye_optician", ["brass_optics", "almanacs"], {"in": {"lens_blanks": 0.08, "precision_parts": 0.08, "bronze_ingots": 0.08}, "out": {"brass_optics": 0.26}, "per_hr": 1.0}],
		["sw_apothecary", "Goḷḍu-Rūṭṭu Apothecary", Vector3(-18.5, y0, 176.5), Vector3(-12.8, y0, 176.5), "tw_m_175", 4, "Goldroot Apothecary", 5, "goldroot_apothecary", ["poultice", "goldroot"], {"in": {"goldroot": 0.18, "salt": 0.06}, "out": {"poultice": 0.52}, "per_hr": 1.0}],
		["sw_shop_spice", "Saffron & Star-Anise Vault", Vector3(-18.5, y0, 187.0), Vector3(-12.8, y0, 187.0), "tw_m_188", 4, "High-Pass Spice Factor", 5, "spice_merchant", ["spiced_chai", "tea_leaves", "goldroot", "apricot"], {"in": {"tea_leaves": 0.12, "goldroot": 0.06}, "out": {"spiced_chai": 0.36}, "per_hr": 1.0}],
		["sw_shop_textiles", "Silk & Dome-Velvet Weavers", Vector3(-19.0, y0, 197.5), Vector3(-12.8, y0, 197.5), "tw_m_204", 5, "Kalamkari Loom-Weaver", 7, "lotus_weaver", ["cloth"], {"in": {"cotton_bale": 0.22}, "out": {"cloth": 0.48}, "per_hr": 1.0}],
		["sw_shop_food", "Tandoor Flatbread Kitchen", Vector3(-19.0, y0, 232.5), Vector3(-12.8, y0, 232.5), "tw_m_234", 5, "Tandoor Bread-Baker", 7, "tandoor_baker", ["flatbread", "rice", "flour", "snowpotato", "apricot"], {"in": {"flour": 0.40, "salt": 0.06, "charcoal_fuel": 0.10}, "out": {"flatbread": 1.10}, "per_hr": 1.0}],
		["sw_shop_general", "High-Pass Provisioner", Vector3(-19.0, y0, 244.0), Vector3(-12.8, y0, 244.0), "tw_m_250", 4, "Expedition Provisioner", 5, "spice_merchant", ["rice", "frostoat", "snowpotato", "flour", "fine_tools", "cloth", "poultice"], {}],
		["sw_shop_weapons", "Caravan Escort Bladesmith", Vector3(-19.0, y0, 256.5), Vector3(-12.8, y0, 256.5), "tw_m_263", 4, "Pass-Escort Bladesmith", 5, "calamine_smith", ["fine_tools"], {"in": {"bronze_ingots": 0.12, "ancient_salvage": 0.08, "charcoal_fuel": 0.12}, "out": {"fine_tools": 0.22}, "per_hr": 1.0}],
		["sw_shop_armor", "Calamine Leather Outfitter", Vector3(-42.0, y0, 260.5), Vector3(-42.0, y0, 267.5), "tw_r276_x-34", 4, "Leather & Felt Outfitter", 5, "lotus_weaver", ["cloth", "fine_tools"], {"in": {"qiviut_wool": 0.15}, "out": {"cloth": 0.34}, "per_hr": 1.0}],
	]
	for sd_v: Variant in shop_defs:
		var sd: Array = sd_v as Array
		var d_door: Vector3 = sd[3] as Vector3
		var out_x: float = 1.6 if d_door.x < 0.0 else -1.6
		_add_place({
			"id": str(sd[0]), "name": str(sd[1]), "kind": "shop",
			"pos": sd[2] as Vector3, "door": d_door, "nav_id": str(sd[4]),
			"indoor": true, "beds": int(sd[5]),
			"spots": [
				d_door + Vector3(out_x * 0.4, 0.0, -2.2),
				d_door + Vector3(out_x * 0.9, 0.0, -0.8),
				d_door + Vector3(out_x * 0.4, 0.0, 0.8),
				d_door + Vector3(out_x * 1.1, 0.0, 2.2),
				d_door + Vector3(out_x * 1.6, 0.0, 0.0),
			],
			"activities": ["WORK", "SLEEP", "EAT", "BUY", "SOCIALIZE"],
			"hours": [6.5, 20.0],
			"shop": sd[9] as Array,
			"posts": [{"role": str(sd[6]), "count": int(sd[7]), "shift": "market", "tier": str(sd[8]), "people": "jimjam"}],
			"recipe": sd[10] as Dictionary,
		})

	# Sixteen Open-Air Bazaar Stalls (`sw_stall_0` .. `sw_stall_15`)
	var w_stalls: Array[float] = [178.0, 192.0, 206.0, 232.0, 250.0, 262.5, 290.0, 310.0]
	var e_stalls: Array[float] = [178.0, 192.0, 206.0, 217.0, 256.0, 263.5, 292.0, 312.0]
	for si: int in range(16):
		var is_w: bool = si < 8
		var sz_s: float = w_stalls[si] if is_w else e_stalls[si - 8]
		var sx_s: float = -8.8 if is_w else 8.8
		var front_x: float = -5.6 if is_w else 5.6
		var is_food_stall: bool = (si % 2 == 0)
		_add_place({
			"id": "sw_stall_%d" % si,
			"name": ("Fresh Produce & Flatbread Stall #%d" if is_food_stall else "Bazaar Craft & Almanac Stall #%d") % (si + 1),
			"kind": "stall",
			"pos": Vector3(sx_s, y0, sz_s),
			"door": Vector3(front_x, y0, sz_s),
			"spots": [
				Vector3(sx_s + (1.2 if is_w else -1.2), y0, sz_s - 0.8),
				Vector3(sx_s + (1.2 if is_w else -1.2), y0, sz_s + 0.8),
				Vector3(front_x, y0, sz_s - 1.5),
				Vector3(front_x, y0, sz_s + 1.5),
			],
			"activities": ["WORK", "BUY", "EAT", "SOCIALIZE"],
			"hours": [7.0, 19.5],
			"shop": ["rice", "frostoat", "snowpotato", "apricot", "flatbread", "spiced_chai"] if is_food_stall else ["cloth", "fine_tools", "poultice", "almanacs", "brass_optics"],
			"posts": [{"role": "Bazaar Stallholder", "count": 2, "shift": "market", "tier": "spice_merchant" if not is_food_stall else "lotus_gardener", "people": "xanadu" if si % 5 == 3 else "jimjam"}],
		})

	# --- D. Residential Havelis & Townhouses ---
	var house_defs: Array = [
		["sw_haveli_west", "Lord High Astrologer's Haveli", Vector3(-72.0, y0, 192.0), Vector3(-59.5, y0, 192.0), 18],
		["sw_haveli_east", "Royal Factor's Turret Haveli", Vector3(70.0, y0, 190.0), Vector3(57.5, y0, 190.0), 18],
		["sw_townhouse_0", "Chief Ephemeris-Factor's Haveli", Vector3(-49.0, y0, 200.0), Vector3(-37.5, y0, 200.0), 18],
		["sw_townhouse_1", "Master Lens-Grinder's House", Vector3(-44.0, y0, 180.0), Vector3(-36.5, y0, 180.0), 12],
		["sw_townhouse_2", "Synodical Scribe's Townhouse", Vector3(-45.0, y0, 224.0), Vector3(-38.5, y0, 224.0), 12],
		["sw_townhouse_3", "Caravan Dragoman's Tower-House", Vector3(-45.0, y0, 240.0), Vector3(-39.5, y0, 240.0), 12],
		["sw_townhouse_4", "Copper-Brazier Artisan House", Vector3(-72.0, y0, 248.0), Vector3(-72.0, y0, 255.0), 12],
		["sw_townhouse_5", "Muleteer's Ochre Cottage", Vector3(-58.0, y0, 260.5), Vector3(-58.0, y0, 266.5), 9],
		["sw_townhouse_6", "Mountain Guide's Dwelling", Vector3(-76.0, y0, 318.0), Vector3(-70.5, y0, 318.0), 9],
		["sw_townhouse_9", "Convoy Farrier's House", Vector3(-60.0, y0, 318.0), Vector3(-60.0, y0, 311.5), 12],
		["sw_townhouse_7", "Spring-Keeper's Terracotta House", Vector3(42.0, y0, 181.0), Vector3(36.5, y0, 181.0), 9],
		["sw_townhouse_8", "Lamp-Oil & Wax Chandler's House", Vector3(43.0, y0, 195.0), Vector3(37.5, y0, 195.0), 12],
		["sw_townhouse_10", "Customs Clerk's Cottage", Vector3(60.0, y0, 321.5), Vector3(60.0, y0, 315.5), 9],
		["sw_townhouse_11", "Toll-Guard's Terracotta House", Vector3(76.0, y0, 321.5), Vector3(76.0, y0, 315.5), 9],
	]
	for hd_v: Variant in house_defs:
		var hd: Array = hd_v as Array
		var hdoor: Vector3 = hd[3] as Vector3
		_add_place({
			"id": str(hd[0]), "name": str(hd[1]), "kind": "home",
			"pos": hd[2] as Vector3, "door": hdoor, "indoor": true, "beds": int(hd[4]),
			"spots": [hdoor, hdoor + Vector3(1.2, 0.0, 0.8), hdoor + Vector3(-1.2, 0.0, -0.8)],
			"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE"],
		})

	# --- E. City Gates, Water-Gates, Watchtower & NW Woodcutters' Camp ---
	var fort_posts: Array = [
		["sw_wall_gate_north", "Vāṉ-Kāval NW Priory Gate", Vector3(-72.0, y0, 168.0), Vector3(-72.0, y0, 173.5), "tw_r175_x-72", 8, 6],
		["sw_town_caravan_gate", "South Royal Highway Gate", Vector3(0.0, y0, 336.0), Vector3(3.5, y0, 329.5), "tw_m_328", 10, 8],
		["sw_wall_gate_west", "West Goldroot Farm Gate", Vector3(-96.0, y0, 276.0), Vector3(-89.5, y0, 273.0), "tw_r276_x-84", 8, 6],
		["sw_wall_gate_east", "East Orchard Gate", Vector3(96.0, y0, 276.0), Vector3(89.5, y0, 273.0), "tw_r276_x84", 8, 6],
		["sw_watergate_west", "West Emerald-Stream Water-Gate", Vector3(-48.0, 1.8, 120.0), Vector3(-41.5, 1.8, 120.0), "wg_west_in", 4, 4],
		["sw_watergate_east", "East Emerald-Stream Water-Gate", Vector3(48.0, 1.8, 144.0), Vector3(41.5, 1.8, 144.0), "wg_east_in", 4, 4],
		["sw_highway_watchtower", "Royal Pass Convoy Watchtower", Vector3(SkywatchTerrainFlora.highway_center_x(474.0) - 15.0, SkywatchTerrainFlora.highway_elevation(474.0), 474.0), Vector3(SkywatchTerrainFlora.highway_center_x(474.0) - 7.5, SkywatchTerrainFlora.highway_elevation(474.0), 474.0), "hwy_z474", 4, 4],
	]
	for fp_v: Variant in fort_posts:
		var fp: Array = fp_v as Array
		var fdoor: Vector3 = fp[3] as Vector3
		var n_g: int = int(fp[6])
		var n_day: int = maxi(1, int(ceil(float(n_g) * 0.65)))
		var n_ngt: int = maxi(1, n_g - n_day)
		_add_place({
			"id": str(fp[0]), "name": str(fp[1]), "kind": "guardpost",
			"pos": fp[2] as Vector3, "door": fdoor, "nav_id": str(fp[4]),
			"indoor": false, "beds": int(fp[5]), "mess": true,
			"spots": [fdoor, fdoor + Vector3(-2.0, 0.0, 1.5), fdoor + Vector3(2.0, 0.0, -1.5)],
			"activities": ["WORK", "SLEEP", "EAT", "DRINK"],
			"posts": [
				{"role": "Skywatch Wall Guard", "count": n_day, "shift": "day", "tier": "skywatch_guard", "people": "jimjam"},
				{"role": "Night-Watch Sentinel", "count": n_ngt, "shift": "night", "tier": "skywatch_guard", "people": "jimjam"},
			],
		})

	_add_place({
		"id": "sw_nw_cedar_camp", "name": "NW Cedar-Grove Woodcutters' Yard", "kind": "forestry",
		"pos": Vector3(-76.0, 2.45, 145.0), "door": Vector3(-72.0, 2.45, 144.0), "nav_id": "port_nw_forest",
		"spots": _make_ring_spots(Vector3(-76.0, 2.45, 145.0), 5.5, 6, true),
		"activities": ["WORK", "RELAX"],
		"posts": [
			{"role": "Cedar Woodcutter", "count": 3, "shift": "early", "tier": "silent_moot_broker", "people": "northern_pass_caravaneers"},
			{"role": "Silent-Moot Tarn Barterer", "count": 2, "shift": "early", "tier": "bone_larch_elder", "people": "sasquatch"},
		],
		"recipe": {"in": {}, "out": {"charcoal_fuel": 0.22}, "per_hr": 1.0},
	})

	# --- F. Outlying Windmills, Farmhouses, 15 Modest Alpine Terrace Fields (~22% Calorie Supplement!) & 2 Orchards ---
	var windmills: Array = [
		["sw_town_windmill", "Karavan-Peṭ Grain Windmill", Vector3(-72.0, y0, 224.0), Vector3(-64.5, y0, 224.0), "tw_r204_x-60"],
		["sw_west_windmill", "West Terrace Grain Windmill", Vector3(-154.0, 2.8, 196.0), Vector3(-152.0, 2.6, 203.5), "farm_w_z202"],
		["sw_south_windmill", "Royal Pass Ridge Windmill", Vector3(SkywatchTerrainFlora.highway_center_x(378.0) + 104.0, 1.2, 378.0), Vector3(SkywatchTerrainFlora.highway_center_x(378.0) + 96.0, 1.2, 378.0), "sf_378_wm"],
	]
	for wm_v: Variant in windmills:
		var wm: Array = wm_v as Array
		var wdoor: Vector3 = wm[3] as Vector3
		_add_place({
			"id": str(wm[0]), "name": str(wm[1]), "kind": "windmill",
			"pos": wm[2] as Vector3, "door": wdoor, "nav_id": str(wm[4]),
			"spots": [wdoor, wdoor + Vector3(-2.0, 0.0, 1.8), wdoor + Vector3(2.0, 0.0, -1.8)],
			"activities": ["WORK"],
			"posts": [{"role": "Windmill Grain-Miller", "count": 4, "shift": "early", "tier": "tandoor_baker", "people": "jimjam"}],
			"recipe": {"in": {"frostoat": 0.28, "rice": 0.30}, "out": {"flour": 0.78}, "per_hr": 1.0},
		})

	var hx_378: float = SkywatchTerrainFlora.highway_center_x(378.0)
	var hx_430: float = SkywatchTerrainFlora.highway_center_x(430.0)
	var farmhouses: Array = [
		["sw_farmhouse_w1", "Goldroot Terrace Farmhouse", Vector3(-132.0, 2.2, 254.0), Vector3(-132.0, 2.2, 265.0), "farm_w_x-114", 11],
		["sw_farmhouse_w2", "West Frostoat Domed Farmhouse", Vector3(-178.0, 2.2, 256.0), Vector3(-178.0, 2.2, 266.0), "farm_w_x-190", 11],
		["sw_farmhouse_e1", "East Orchard Courtyard Farmhouse", Vector3(132.0, 2.0, 254.0), Vector3(132.0, 2.0, 265.0), "farm_e_x114", 11],
		["sw_farmhouse_e2", "Apricot Terrace Domed Farmhouse", Vector3(132.0, 2.0, 298.0), Vector3(132.0, 2.0, 287.0), "farm_e_x114", 11],
		["sw_farmhouse_s1", "Upper Pass Highway Homestead", Vector3(hx_378 - 34.0, 1.2, 376.0), Vector3(hx_378 - 25.0, 1.2, 376.0), "sf_378_w1", 11],
		["sw_farmhouse_s2", "Lower Saddle Terrace Farmhouse", Vector3(hx_430 + 32.0, -1.2, 430.0), Vector3(hx_430 + 23.0, -1.2, 430.0), "sf_430_e1", 11],
	]
	for fh_v: Variant in farmhouses:
		var fh: Array = fh_v as Array
		var fh_door: Vector3 = fh[3] as Vector3
		_add_place({
			"id": str(fh[0]), "name": str(fh[1]), "kind": "farmhouse",
			"pos": fh[2] as Vector3, "door": fh_door, "nav_id": str(fh[4]),
			"indoor": true, "beds": int(fh[5]),
			"spots": [fh_door, fh_door + Vector3(-2.5, 0.0, 1.5), fh_door + Vector3(2.5, 0.0, 1.5)],
			"activities": ["SLEEP", "EAT", "DRINK", "RELAX", "SOCIALIZE", "WORK"],
			"posts": [{"role": "Homestead Yeoman", "count": 2, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
		})

	var fields: Array = [
		["sw_field_w1", "West Frostoat Plot I", Vector3(-128.0, 2.2, 220.0), 0.0, "frostoat", 0.22],
		["sw_field_w2", "West Goldroot Plot II", Vector3(-182.0, 2.2, 222.0), 0.0, "goldroot", 0.20],
		["sw_field_w3", "West Snowpotato Plot III", Vector3(-130.0, 2.2, 300.0), PI, "snowpotato", 0.22],
		["sw_field_w4", "West Frostoat Plot IV", Vector3(-176.0, 2.2, 300.0), PI, "frostoat", 0.22],
		["sw_field_w5", "West Goldroot Plot V", Vector3(-210.0, 2.2, 300.0), PI, "goldroot", 0.20],
		["sw_field_e1", "East Frostoat Plot I", Vector3(130.0, 2.0, 220.0), 0.0, "frostoat", 0.22],
		["sw_field_e2", "East Snowpotato Plot II", Vector3(176.0, 2.0, 220.0), 0.0, "snowpotato", 0.22],
		["sw_field_e3", "East Frostoat Plot III", Vector3(174.0, 2.0, 300.0), PI, "frostoat", 0.22],
		["sw_field_e4", "East Goldroot Plot IV", Vector3(210.0, 2.0, 300.0), PI, "goldroot", 0.20],
		["sw_field_e5", "East Snowpotato Plot V", Vector3(130.0, 2.0, 192.0), 0.0, "snowpotato", 0.22],
		["sw_field_s1", "Upper Pass Frostoat Terrace I", Vector3(hx_378 - 68.0, 1.2, 376.0), PI * 0.5, "frostoat", 0.22],
		["sw_field_s2", "Upper Pass Goldroot Terrace II", Vector3(hx_378 + 36.0, 1.2, 376.0), -PI * 0.5, "goldroot", 0.20],
		["sw_field_s3", "Upper Pass Frostoat Terrace III", Vector3(hx_378 + 72.0, 1.2, 376.0), -PI * 0.5, "frostoat", 0.22],
		["sw_field_s4", "Lower Pass Snowpotato Terrace IV", Vector3(hx_430 - 36.0, -1.2, 430.0), PI * 0.5, "snowpotato", 0.22],
		["sw_field_s5", "Lower Pass Frostoat Terrace V", Vector3(hx_430 + 66.0, -1.2, 430.0), -PI * 0.5, "frostoat", 0.22],
	]
	for fl_v: Variant in fields:
		var fl: Array = fl_v as Array
		var fpos: Vector3 = fl[2] as Vector3
		var fyaw: float = float(fl[3])
		var crop_g: String = str(fl[4])
		var rate_g: float = float(fl[5])
		var fspots: Array = _make_field_spots(fpos, fyaw)
		_add_place({
			"id": str(fl[0]), "name": str(fl[1]), "kind": "field",
			"pos": fpos, "door": fspots[0] as Vector3,
			"spots": fspots,
			"activities": ["WORK"],
			"posts": [{"role": "Terrace Crop-Farmer", "count": 4, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
			"recipe": {"in": {}, "out": {crop_g: rate_g}, "per_hr": 1.0},
		})

	for orch_s: Array in [
		["sw_orchard_west", "West Blossom Apricot Orchard", Vector3(-212.0, 2.2, 214.0), "farm_w_orchard"],
		["sw_orchard_east", "East Blossom Apricot Orchard", Vector3(212.0, 2.0, 214.0), "farm_e_orchard"],
	]:
		var opos: Vector3 = orch_s[2] as Vector3
		_add_place({
			"id": str(orch_s[0]), "name": str(orch_s[1]), "kind": "orchard",
			"pos": opos, "door": opos + Vector3(-4.0 if opos.x > 0.0 else 4.0, 0.0, 0.0), "nav_id": str(orch_s[3]),
			"spots": _make_ring_spots(opos, 7.5, 8, true),
			"activities": ["WORK", "RELAX"],
			"posts": [{"role": "Apricot Orchardist", "count": 5, "shift": "early", "tier": "highland_farmer", "people": "jimjam"}],
			"recipe": {"in": {}, "out": {"apricot": 0.26}, "per_hr": 1.0},
		})

	# Map-Edge Trade Ports for Visiting Caravans (South Royal Pass + North Boatmurder/Sasquatch Frontier Trail!)
	_add_place({
		"id": "port_south_highway", "name": "Royal Jimjam Pass Southern Entry", "kind": "port",
		"pos": Vector3(SkywatchTerrainFlora.highway_center_x(522.0), SkywatchTerrainFlora.highway_elevation(522.0), 522.0),
		"door": Vector3(SkywatchTerrainFlora.highway_center_x(522.0), SkywatchTerrainFlora.highway_elevation(522.0), 522.0),
		"nav_id": "hwy_z522", "activities": [],
	})
	_add_place({
		"id": "port_north_frontier", "name": "Northern Boatmurder & Sasquatch Border Trail", "kind": "port",
		"pos": Vector3(-128.0, 1.80, 48.0),
		"door": Vector3(-128.0, 1.80, 48.0),
		"nav_id": "port_north_frontier", "activities": [],
	})


func _connect_places_to_nav() -> void:
	_places_by_act.clear()
	_shops_by_good.clear()
	var fail_cnt: int = 0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		p["hash_f"] = float(pid.hash() & 0xFFFF)
		var nid: String = str(p["nav_id"])
		if nid == "" or not nav_nodes.has(nid):
			nid = _nearest_nav_node(p["door"] as Vector3, false)
			p["nav_id"] = nid
		var test_r: Array[String] = find_nav_route(nid, "tw_m_234", false)
		if test_r.is_empty():
			fail_cnt += 1
		for av: Variant in (p["activities"] as Array):
			var ak: String = str(av)
			if not _places_by_act.has(ak):
				_places_by_act[ak] = []
			(_places_by_act[ak] as Array).append(pid)
		for gv: Variant in (p["shop"] as Array):
			var gk: String = str(gv)
			if not _shops_by_good.has(gk):
				_shops_by_good[gk] = []
			(_shops_by_good[gk] as Array).append(pid)
	metrics["route_failures"] = fail_cnt


# ===========================================================================
# 3. 420-CITIZEN POPULATION, BUDGETED STORAGE CONTAINERS & ZERO-RESIDUAL LEDGER
# ===========================================================================

func _shift_window(shift_key: String) -> Vector2:
	match shift_key:
		"early":
			return Vector2(6.0, 15.0)
		"market":
			return Vector2(7.5, 18.0)
		"late":
			return Vector2(11.5, 22.5)
		"night":
			return Vector2(19.5, 5.0)
	return Vector2(7.0, 16.5)


static func _is_hour_in_window(hr: float, win: Vector2) -> bool:
	if win.x <= win.y:
		return hr >= win.x and hr < win.y
	return hr >= win.x or hr < win.y


func _populate_village(target_n: int) -> void:
	citizens.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7704201

	var job_tickets: Array[Dictionary] = []
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		for post_v: Variant in (p["posts"] as Array):
			var post: Dictionary = post_v as Dictionary
			var cnt: int = int(post.get("count", 1))
			for _k: int in range(cnt):
				job_tickets.append({
					"work_id": pid,
					"role": str(post["role"]),
					"shift": str(post.get("shift", "day")),
					"tier": str(post.get("tier", "cempu_townsfolk")),
					"people": str(post.get("people", "jimjam")),
				})

	var home_slots: Array[String] = []
	for pid_h: String in place_ids:
		var ph: Dictionary = places[pid_h] as Dictionary
		var beds: int = int(ph["beds"])
		for _b: int in range(beds):
			home_slots.append(pid_h)

	var used_bed: PackedByteArray = PackedByteArray()
	used_bed.resize(home_slots.size())
	var citizen_specs: Array[Dictionary] = []

	var hero_defs: Array[Dictionary] = [
		{
			"id": "sw_phil_spawn",
			"name": "Phil",
			"hero_kind": "phil",
			"home_id": "sw_chai_tavern",
			"work_id": "",
			"role": "Izani Corsair & Tavern Regular",
			"shift": "day",
			"tier": "phil",
			"people": "izani",
			"dependant": true,
			"seed": 4001,
			"tool_name": "corsair_flask",
		},
		{
			"id": "sw_priest_summit",
			"name": "Ambro",
			"hero_kind": "ambro",
			"home_id": "sw_scholars_residence",
			"work_id": "sw_ceremonial_sanctuary",
			"role": "High Astronomer-Priest",
			"shift": "day",
			"tier": "astronomer_priest",
			"people": "jimjam",
			"dependant": false,
			"seed": 4002,
			"tool_name": "brass_astrolabe",
		},
		{
			"id": "sw_chai_barista",
			"name": "Ustad Chotu",
			"hero_kind": "barista",
			"home_id": "sw_chai_tavern",
			"work_id": "sw_chai_tavern",
			"role": "Master Chai-Wallah",
			"shift": "market",
			"tier": "chai_wallah",
			"people": "jimjam",
			"dependant": false,
			"seed": 4003,
			"tool_name": "copper_ladle",
		},
	]
	for hdef: Dictionary in hero_defs:
		var h_hid: String = str(hdef["home_id"])
		for bi_h: int in range(home_slots.size()):
			if used_bed[bi_h] == 0 and home_slots[bi_h] == h_hid:
				used_bed[bi_h] = 1
				break
		citizen_specs.append(hdef)

	for jt: Dictionary in job_tickets:
		if citizen_specs.size() >= target_n - 26:
			break
		var wid: String = str(jt["work_id"])
		var wp: Dictionary = places[wid] as Dictionary
		var wpos: Vector3 = wp["door"] as Vector3
		var best_bi: int = -1
		var best_d: float = 1e12
		for bi: int in range(home_slots.size()):
			if used_bed[bi] != 0:
				continue
			var hid_c: String = home_slots[bi]
			var d_hb: float = 0.0 if hid_c == wid else wpos.distance_to((places[hid_c] as Dictionary)["door"] as Vector3)
			if float(wpos.y) > 14.0 and float(((places[hid_c] as Dictionary)["door"] as Vector3).y) < 10.0:
				d_hb += 140.0
			if best_bi < 0 or d_hb < best_d:
				best_d = d_hb
				best_bi = bi
		var chosen_home: String = home_slots[best_bi] if best_bi >= 0 else "sw_caravanserai"
		if best_bi >= 0:
			used_bed[best_bi] = 1
		citizen_specs.append({
			"home_id": chosen_home,
			"work_id": wid,
			"role": str(jt["role"]),
			"shift": str(jt["shift"]),
			"tier": str(jt["tier"]),
			"people": str(jt["people"]),
			"dependant": false,
		})

	var dep_roles: Array[String] = [
		"Household Elder", "Apprentice Star-Student", "Priory Pilgrim", "Homestead Kin", "Town Weaver's Apprentice"
	]
	var bi_scan: int = 0
	while citizen_specs.size() < target_n:
		while bi_scan < home_slots.size() and used_bed[bi_scan] != 0:
			bi_scan += 1
		var dep_home: String = home_slots[bi_scan % home_slots.size()] if not home_slots.is_empty() else "sw_caravanserai"
		if bi_scan < used_bed.size():
			used_bed[bi_scan] = 1
			bi_scan += 1
		var dep_idx: int = citizen_specs.size()
		var is_mesa_dep: bool = float(((places[dep_home] as Dictionary)["door"] as Vector3).y) > 20.0
		citizen_specs.append({
			"home_id": dep_home,
			"work_id": "",
			"role": "Novice Star-Student" if is_mesa_dep else dep_roles[dep_idx % dep_roles.size()],
			"shift": "day",
			"tier": "visiting_monk_scholar" if is_mesa_dep else "cempu_villager",
			"people": "jimjam",
			"dependant": true,
		})

	var workers_cnt: int = 0
	var deps_cnt: int = 0
	for ci: int in range(citizen_specs.size()):
		var cs: Dictionary = citizen_specs[ci]
		var hero_k: String = str(cs.get("hero_kind", ""))
		var is_hero: bool = hero_k != ""
		var is_f: bool = false if is_hero else (ci % 2 == 1)
		var fn_arr: Array[String] = FIRST_NAMES_F if is_f else FIRST_NAMES_M
		var full_name: String = str(cs["name"]) if cs.has("name") else ("%s %s" % [fn_arr[(ci * 7 + rng.randi_range(0, 5)) % fn_arr.size()], SURNAMES[(ci * 3 + rng.randi_range(0, 3)) % SURNAMES.size()]])
		var hid: String = str(cs["home_id"])
		var wid_c: String = str(cs["work_id"])
		var is_dep: bool = bool(cs["dependant"])
		if is_dep:
			deps_cnt += 1
		else:
			workers_cnt += 1

		var home_p: Dictionary = places[hid] as Dictionary
		(home_p["residents"] as Array).append(ci)
		if wid_c != "" and places.has(wid_c):
			((places[wid_c] as Dictionary)["workers"] as Array).append(ci)

		var home_spots: Array = home_p["spots"] as Array
		var init_spot: Vector3 = home_spots[ci % home_spots.size()] as Vector3
		var role_s: String = str(cs["role"])
		var is_sacred: bool = role_s.contains("Astronomer") or role_s.contains("Priest") or role_s.contains("Ephemerist") or role_s.contains("Scribe") or role_s.contains("Student")
		var needs_d: Dictionary = {
			"eat": rng.randf_range(12.0, 46.0),
			"drink": rng.randf_range(10.0, 44.0),
			"sleep": rng.randf_range(8.0, 38.0),
			"socialize": rng.randf_range(14.0, 42.0),
			"relax": rng.randf_range(12.0, 40.0),
			"contemplate": rng.randf_range(10.0, 42.0),
			"material": rng.randf_range(8.0, 28.0),
		}
		var traits_d: Dictionary = {
			"sociable": 2.85 if hero_k == "phil" else (1.55 if hero_k == "barista" else rng.randf_range(0.75, 1.35)),
			"devout": 2.25 if hero_k == "ambro" else (0.30 if hero_k == "phil" else (rng.randf_range(1.15, 1.55) if is_sacred else rng.randf_range(0.75, 1.25))),
			"hardy": rng.randf_range(0.85, 1.25),
			"tavern_proclivity": 4.0 if hero_k == "phil" else 1.0,
		}
		var tool_name: String = str(cs.get("tool_name", _tool_for_role(role_s, ci)))
		var citizen: Dictionary = {
			"idx": ci,
			"id": str(cs.get("id", "cit_%03d" % ci)),
			"name": full_name,
			"hero_kind": hero_k,
			"is_hero": is_hero,
			"sex": "f" if is_f else "m",
			"body": "mpfb_female" if is_f else "mpfb_male",
			"people": str(cs["people"]),
			"tier": str(cs["tier"]),
			"role": role_s,
			"dependant": is_dep,
			"home_id": hid,
			"work_id": wid_c,
			"shift": str(cs["shift"]),
			"rest_day": -1 if is_hero else ((ci * 3 + 1) % 7),
			"seed": int(cs.get("seed", 5000 + ci * 31)),
			"needs": needs_d,
			"traits": traits_d,
			"happiness": 86.0 if is_hero else 82.0,
			"mood": "thriving",
			"eff": 1.12 if is_hero else 1.08,
			"loyalty": rng.randf_range(0.76, 0.94),
			"clothes_wear": rng.randf_range(0.05, 0.25) if is_hero else rng.randf_range(0.05, 0.42),
			"tool_name": tool_name,
			"tool_wear": rng.randf_range(0.04, 0.22) if is_hero else rng.randf_range(0.05, 0.45),
			"wallet_talents": 18.0 if is_hero else rng.randf_range(2.5, 8.5),
			"carrying_good": "",
			"carrying_qty": 0.0,
			"porter_cargo_good": "",
			"porter_cargo_qty": 0.0,
			"porter_dst_id": "",
			"cooked_bonus_until": -999.0,
			"venues_visited": {},
			"meals_count": 0,
			"drinks_count": 0,
			"sleeps_count": 0,
			"act": "RELAX",
			"place_id": hid,
			"spot": init_spot,
			"exact_spot": false,
			"exact_y": bool(home_p.get("subterranean", false)) or float(init_spot.y) > 12.0,
			"has_look_target": false,
			"look_target": Vector3.ZERO,
			"task_end_min": 0.0,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": [],
			"path_total_m": 0.0,
			"errand_kind": "",
			"errand_good": "",
			"pos": init_spot,
			"yaw": rng.randf() * TAU,
			"moving": false,
			"hidden": false,
			"tunic_col": _color_for_tier(str(cs["tier"]), ci),
			"combat": _build_initial_combat_profile(hero_k, role_s, ci),
			"disposition_base": 74.0 if hero_k == "phil" else (82.0 if hero_k == "ambro" else (80.0 if hero_k == "barista" else rng.randf_range(32.0, 68.0))),
			"disposition": 75.0,
		}
		_recompute_citizen_mood(citizen, 0.0)
		citizens.append(citizen)

	metrics["population"] = citizens.size()
	metrics["workers"] = workers_cnt
	metrics["dependants"] = deps_cnt
	metrics["homeless"] = 0


static func _tool_for_role(role_s: String, seed_i: int = 0) -> String:
	if role_s.contains("Farmer") or role_s.contains("Orchard") or role_s.contains("Yeoman"):
		return "sickle" if seed_i % 2 == 0 else "hoe"
	elif role_s.contains("Woodcutter"):
		return "axe" if seed_i % 2 == 0 else "saw"
	elif role_s.contains("Smith") or role_s.contains("Mechanician") or role_s.contains("Collimator"):
		return "hammer"
	elif role_s.contains("Astronomer") or role_s.contains("Heliographer") or role_s.contains("Watcher") or role_s.contains("Observer") or role_s.contains("Jeweler"):
		return "brass_astrolabe"
	elif role_s.contains("Ephemerist") or role_s.contains("Scribe") or role_s.contains("Clerk") or role_s.contains("Priest") or role_s.contains("Binder"):
		return "reed_stylus"
	elif role_s.contains("Guard") or role_s.contains("Sentinel"):
		return "halberd_spear"
	elif role_s.contains("Weaver") or role_s.contains("Outfitter"):
		return "loom_shuttle"
	elif role_s.contains("Baker") or role_s.contains("Brewer") or role_s.contains("Hosteler") or role_s.contains("Miller"):
		return "copper_ladle"
	return "satchel"


static func _build_initial_combat_profile(hero_k: String, role_s: String, seed_i: int) -> Dictionary:
	var is_guard: bool = role_s.contains("Guard") or role_s.contains("Sentinel") or role_s.contains("Bladesmith")
	var is_hardy_worker: bool = role_s.contains("Smith") or role_s.contains("Farmer") or role_s.contains("Woodcutter") or role_s.contains("Muleteer") or role_s.contains("Porter")
	var atk: float = 18.0 + float((seed_i * 7) % 14)
	var def_v: float = 17.0 + float((seed_i * 11) % 14)
	var tgh: float = 18.0 + float((seed_i * 5) % 15)
	var str_v: float = 17.0 + float((seed_i * 3) % 14)
	var ma_v: float = 14.0 + float((seed_i * 9) % 12)
	var armor_kg: float = 3.5
	var base_limb_hp: float = 100.0
	if hero_k == "phil":
		atk = 58.0; def_v = 54.0; tgh = 52.0; str_v = 48.0; ma_v = 44.0; armor_kg = 6.5; base_limb_hp = 115.0
	elif hero_k == "ambro":
		atk = 28.0; def_v = 36.0; tgh = 34.0; str_v = 26.0; ma_v = 38.0; armor_kg = 4.0; base_limb_hp = 100.0
	elif hero_k == "barista":
		atk = 30.0; def_v = 32.0; tgh = 38.0; str_v = 34.0; ma_v = 28.0; armor_kg = 3.0; base_limb_hp = 105.0
	elif is_guard:
		atk += 24.0; def_v += 24.0; tgh += 20.0; str_v += 18.0; armor_kg = 11.0; base_limb_hp = 110.0
	elif is_hardy_worker:
		atk += 8.0; tgh += 12.0; str_v += 14.0; armor_kg = 4.5
	var max_poise_v: float = roundf(40.0 + tgh * 0.8 + str_v * 0.4 + armor_kg * 0.5)
	var max_focus_v: float = roundf(100.0 + ma_v * 0.25)
	var limbs_d: Dictionary = {}
	for lk: String in ["head", "chest", "stomach", "left_arm", "right_arm", "left_leg", "right_leg"]:
		limbs_d[lk] = {"hp": base_limb_hp, "max_hp": base_limb_hp}
	return {
		"blood": 100.0,
		"max_blood": 100.0,
		"poise": max_poise_v,
		"max_poise": max_poise_v,
		"focus": max_focus_v,
		"max_focus": max_focus_v,
		"melee_attack": atk,
		"melee_defense": def_v,
		"toughness": tgh,
		"strength": str_v,
		"martial_arts": ma_v,
		"limbs": limbs_d,
	}


static func _hold_spec_for_citizen(c: Dictionary) -> Dictionary:
	var hk: String = str(c.get("hero_kind", ""))
	var act: String = str(c["act"])
	if hk == "phil":
		return {}
	elif hk == "ambro":
		return {"L": "lantern", "R": "brass_astrolabe"} if act == "CONTEMPLATE" else {"R": "brass_astrolabe"}
	elif hk == "barista":
		if act == "DRINK":
			return {"R": "copper_lota"}
		return {"R": "chai_kettle", "L": "chai_glass"} if act == "WORK" else {"R": "chai_glass"}
	if act == "DRINK":
		return {"R": "copper_lota"}
	elif act == "EAT":
		return {"L": "tandoori_naan", "R": "chai_glass"} if int(c["seed"]) % 2 == 0 else {"L": "apricot_laddoo", "R": "chai_glass"}

	var p_good: String = str(c.get("porter_cargo_good", ""))
	if p_good == "":
		p_good = str(c.get("carrying_good", ""))
	if p_good != "":
		if SkywatchItemCatalogScript.ITEM_SPECS.has(p_good):
			var hp: String = str((SkywatchItemCatalogScript.ITEM_SPECS[p_good] as Dictionary).get("hand_prop", "sack"))
			return {"R": hp}
		return {"R": "sack"}

	if act == "WORK":
		var r: String = str(c["role"])
		if r.contains("Porter"):
			return {"R": "sack"}
		elif r.contains("Guard") or r.contains("Sentinel"):
			return {"R": "msh_xanadu_spear", "L": "msh_xanadu_oval_shield"}
		elif r.contains("Farmer") or r.contains("Yeoman"):
			return {"R": "sickle", "L": "basket"} if int(c["seed"]) % 2 == 0 else {"R": "hoe"}
		elif r.contains("Orchard"):
			return {"R": "pruning_shears", "L": "basket"}
		elif r.contains("Apothecary"):
			return {"L": "mortar_pestle", "R": "pruning_shears"}
		elif r.contains("Woodcutter"):
			return {"R": "axe"} if int(c["seed"]) % 2 == 0 else {"R": "saw"}
		elif r.contains("Muleteer"):
			return {"R": "goad", "L": "lantern"}
		elif r.contains("Smith") or r.contains("Mechanician") or r.contains("Collimator"):
			return {"R": "hammer", "L": "smith_tongs"}
		elif r.contains("Weaver") or r.contains("Outfitter"):
			return {"R": "shuttle"}
		elif r.contains("Brewer"):
			return {"R": "chai_kettle", "L": "chai_glass"}
		elif r.contains("Hosteler"):
			return {"L": "serving_tray", "R": "chai_kettle"}
		elif r.contains("Baker") or r.contains("Miller"):
			return {"R": "baker_peel", "both": true} if int(c["seed"]) % 2 == 0 else {"L": "tandoori_naan"}
		elif r.contains("Fire-Keeper") or r.contains("Cantor"):
			return {"R": "censer"}
		elif r.contains("Ephemerist") or r.contains("Scribe") or r.contains("Clerk") or r.contains("Binder"):
			return {"L": "abacus_ledger", "R": "quill"}
		elif r.contains("Watcher") or r.contains("Heliographer") or r.contains("Sight-Keeper"):
			return {"L": "brass_astrolabe", "R": "quill"}
		elif r.contains("Astronomer") or r.contains("Observer"):
			return {"R": "brass_spyglass"}
		elif r.contains("Factor") or r.contains("Stallholder") or r.contains("Provisioner") or r.contains("Tally"):
			return {"L": "abacus_ledger"} if int(c["seed"]) % 2 == 0 else {"L": "purse"}
	return {}


static func _color_for_tier(tier_s: String, seed_i: int) -> Color:
	var v: float = float(seed_i % 7) / 6.0
	match tier_s:
		"skywatch_royal_eye", "astronomer_priest":
			return Color(lerpf(0.68, 0.84, v), lerpf(0.18, 0.28, v), lerpf(0.16, 0.24, v))
		"skywatch_ephemerist", "skywatch_heliographer":
			return Color(lerpf(0.82, 0.94, v), lerpf(0.58, 0.72, v), lerpf(0.18, 0.28, v))
		"visiting_monk_scholar", "skywatch_visiting_scholar":
			return Color(lerpf(0.56, 0.70, v), lerpf(0.24, 0.34, v), lerpf(0.16, 0.22, v))
		"skywatch_guard":
			return Color(lerpf(0.18, 0.26, v), lerpf(0.28, 0.38, v), lerpf(0.46, 0.58, v))
		"highland_farmer", "goldroot_apothecary", "lotus_gardener":
			return Color(lerpf(0.32, 0.48, v), lerpf(0.48, 0.62, v), lerpf(0.24, 0.34, v))
		"chai_wallah":
			return Color(lerpf(0.58, 0.74, v), lerpf(0.18, 0.28, v), lerpf(0.18, 0.26, v))
		"tandoor_baker":
			return Color(lerpf(0.84, 0.92, v), lerpf(0.80, 0.88, v), lerpf(0.68, 0.78, v))
		"calamine_smith":
			return Color(lerpf(0.42, 0.56, v), lerpf(0.28, 0.38, v), lerpf(0.16, 0.24, v))
		"pass_muleteer":
			return Color(lerpf(0.26, 0.38, v), lerpf(0.32, 0.44, v), lerpf(0.24, 0.34, v))
		"spice_merchant", "guild", "rich":
			return Color(lerpf(0.16, 0.28, v), lerpf(0.44, 0.58, v), lerpf(0.52, 0.66, v))
		"lotus_weaver":
			return Color(lerpf(0.62, 0.78, v), lerpf(0.24, 0.38, v), lerpf(0.46, 0.58, v))
	return Color(lerpf(0.66, 0.82, v), lerpf(0.56, 0.70, v), lerpf(0.42, 0.54, v))


# ===========================================================================
# 3B. PHYSICAL 3D STORAGE CONTAINERS & VOLUME / MASS / DENSITY BUDGETING
# ===========================================================================

func _add_storage_bay(
	pid: String,
	label_s: String,
	c_kind: String,
	world_pos: Vector3,
	yaw_r: float,
	bay_count: int,
	goods_filter: Array,
	always_open: bool = false,
	source_dict_key: String = "stock",
	currency_mode: String = "",
	spare_tools: Array = [],
	snap_ground: bool = false
) -> void:
	if not places.has(pid) or item_catalog == null or storage_root == null:
		return
	var use_p: Vector3 = world_pos
	if snap_ground and terrain != null and use_p.y < 10.0:
		use_p.y = float(terrain.height_at(use_p.x, use_p.z))
	var st_idx: int = storage_containers.size()
	var cap_d: Dictionary = SkywatchItemCatalogScript.get_container_capacity(c_kind, bay_count)
	var node_c: Node3D = item_catalog.call("instantiate_storage_container", c_kind, {}, always_open, bay_count) as Node3D
	node_c.position = use_p
	node_c.rotation.y = yaw_r
	var rec_meta: Dictionary = {
		"id": "storage_%03d" % st_idx,
		"name": label_s,
		"key": c_kind,
		"family": "Skywatch Storage Bay",
		"culture": "jimjam",
		"sim_storage_idx": st_idx,
		"place_id": pid,
	}
	node_c.set_meta("krator_piece_record", rec_meta)
	for mi_ch: Node in node_c.find_children("*", "MeshInstance3D", true, false):
		mi_ch.set_meta("krator_piece_record", rec_meta)
	# Lightweight non-blocking Area3D hitbox (`monitoring = false`) so clicking any crate/barrel/coffer hits cleanly without impeding Walker!
	var area := Area3D.new()
	area.name = "StoragePickArea"
	area.monitoring = false
	area.monitorable = false
	area.set_meta("krator_piece_record", rec_meta)
	var csz: Vector3 = (SkywatchItemCatalogScript.CONTAINER_SPECS.get(c_kind, {}) as Dictionary).get("size", Vector3(0.86, 0.72, 0.72)) as Vector3
	var vis_u: float = float(clampi(bay_count, 1, 3))
	var bshape := BoxShape3D.new()
	bshape.size = Vector3(csz.x * vis_u + 0.16, csz.y + 0.16, csz.z + 0.16)
	var col_s := CollisionShape3D.new()
	col_s.shape = bshape
	col_s.position = Vector3(0.0, csz.y * 0.5 + 0.06, 0.0)
	area.add_child(col_s)
	node_c.add_child(area)
	storage_root.add_child(node_c)

	var entry: Dictionary = {
		"idx": st_idx,
		"id": "storage_%03d" % st_idx,
		"name": label_s,
		"place_id": pid,
		"container_kind": c_kind,
		"bay_count": bay_count,
		"cap_m3": float(cap_d["cap_m3"]),
		"cap_kg": float(cap_d["cap_kg"]),
		"tare_kg": float(cap_d["tare_kg"]),
		"pos": use_p,
		"always_open": always_open,
		"source_key": source_dict_key,
		"goods_filter": goods_filter,
		"currency_mode": currency_mode,
		"spare_tools": spare_tools,
		"node": node_c,
	}
	storage_containers.append(entry)
	((places[pid] as Dictionary)["container_indices"] as Array).append(st_idx)


func _build_storage_containers() -> void:
	storage_containers.clear()
	if storage_root != null:
		storage_root.queue_free()
	storage_root = Node3D.new()
	storage_root.name = "SimStorageRoot"
	add_child(storage_root)

	# 1. Sub-Observatory Mesa Basement Vaults & Ground-Level Freight Dock (`Mēsa Aṇḍar-Hōḷ`!)
	# Lower Cliff-Foot Freight Vault (`sw_mesa_cliff_vault`, `y = +4.52 m`, carts roll right up to `(-20, 4.52, 81.8)`!)
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Royal Subsidy Rice Bins", "grain_bin", Vector3(-27.2, 4.53, 72.0), PI * 0.5, 22, ["rice", "frostoat", "flour"], true, "stock", "", ["satchel"])
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Kiln-Charcoal & Fuel Ricks", "fuel_rick", Vector3(-27.2, 4.53, 63.0), PI * 0.5, 20, ["charcoal_fuel"], true, "stock", "", ["axe"])
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Salt, Tea & Folio Crates", "slatted_crate", Vector3(-27.2, 4.53, 54.0), PI * 0.5, 20, ["salt", "tea_leaves", "palm_paper", "cotton_bale"], false)
	_add_storage_bay("sw_mesa_cliff_vault", "Dockside Heavy Bronze & Salvage Pallets", "slatted_crate", Vector3(-12.6, 4.53, 62.0), -PI * 0.5, 20, ["bronze_ingots", "ancient_salvage", "fine_tools", "almanacs"], true)

	# Sub-Observatory West Optics & Clockwork Cellar (`sw_mesa_optics_cellar`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_optics_cellar", "Undercroft Annealed Lens-Blank Vault", "optic_strongbox", Vector3(-28.4, 16.54, -6.5), PI * 0.5, 20, ["lens_blanks", "brass_optics"], true, "stock", "", ["brass_astrolabe"])
	_add_storage_bay("sw_mesa_optics_cellar", "Roketstad Clockwork & Bronze Strongboxes", "slatted_crate", Vector3(-28.4, 16.54, 6.5), PI * 0.5, 18, ["precision_parts", "bronze_ingots", "fine_tools", "charcoal_fuel"], false, "stock", "", ["hammer"])

	# Sub-Observatory North Almanac Depository & Crown Bullion Vault (`sw_mesa_almanac_depository`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_almanac_depository", "Palm-Folio & Sacred Almanac Strongboxes", "optic_strongbox", Vector3(-8.5, 16.54, -12.5), PI * 0.5, 20, ["palm_paper", "almanacs", "charcoal_fuel"], true, "stock", "", ["reed_stylus"])
	_add_storage_bay("sw_mesa_almanac_depository", "Raja's Crown Subsidy Bullion Coffers", "treasury_coffer", Vector3(8.5, 16.54, -12.5), -PI * 0.5, 14, [], false, "stock", "treasury")

	# Sub-Observatory East Deep Provisions Cellar (`sw_mesa_provisions_cellar`, `y = +16.54 m`)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Lotus-Rice & Frostoat Bins", "grain_bin", Vector3(27.6, 16.54, -8.5), -PI * 0.5, 24, ["rice", "frostoat", "flour"], false)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Tuber, Apricot & Salt Casks", "banded_barrel", Vector3(27.6, 16.54, 0.0), -PI * 0.5, 22, ["snowpotato", "apricot", "salt", "spiced_chai"], false)
	_add_storage_bay("sw_mesa_provisions_cellar", "Deep Cellar Qiviut & Cotton Fibre Bales", "corded_bale", Vector3(27.6, 16.54, 8.5), -PI * 0.5, 20, ["qiviut_wool", "cotton_bale", "cloth", "poultice"], false)

	# 2. Town Warehouses, Caravanserai & Magistracy Treasury
	_add_storage_bay("sw_caravanserai", "Caravanserai Royal Subsidy Grain Bins", "grain_bin", Vector3(38.5, 2.85, 226.5), 0.3, 8, ["rice", "frostoat", "flour"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Tea, Spice & Folio Crates", "slatted_crate", Vector3(52.0, 2.85, 226.5), -0.2, 8, ["tea_leaves", "palm_paper", "salt", "spiced_chai", "flatbread"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Qiviut & Cotton Caravan Bales", "corded_bale", Vector3(52.0, 2.85, 241.5), PI, 8, ["qiviut_wool", "cotton_bale", "cloth"], true)
	_add_storage_bay("sw_caravanserai", "Caravanserai Export Optics, Salvage & Almanacs", "optic_strongbox", Vector3(38.5, 2.85, 241.5), 0.0, 8, ["almanacs", "brass_optics", "ancient_salvage", "fine_tools", "poultice"], true)

	_add_storage_bay("sw_customs_warehouse", "Bonded Roketstad Optics & Gear Vault", "optic_strongbox", Vector3(61.5, 2.80, 287.2), PI, 8, ["lens_blanks", "precision_parts", "brass_optics", "almanacs"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Ardent Bronze & Guild Tool Crates", "slatted_crate", Vector3(74.2, 2.80, 287.2), PI, 8, ["bronze_ingots", "fine_tools", "ancient_salvage"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Cotton, Cloth & Grain Bins", "grain_bin", Vector3(61.5, 2.80, 310.5), 0.0, 8, ["rice", "frostoat", "flour", "cotton_bale", "cloth"], false)
	_add_storage_bay("sw_customs_warehouse", "Bonded Kiln-Charcoal & Fuel Ricks", "fuel_rick", Vector3(74.2, 2.80, 310.5), 0.0, 8, ["charcoal_fuel", "tea_leaves", "salt", "poultice"], false)

	_add_storage_bay("sw_town_granary", "Town Granary Lowland Rice & Frostoat Bins", "grain_bin", Vector3(-64.5, 2.80, 286.2), PI, 8, ["rice", "frostoat"], false)
	_add_storage_bay("sw_town_granary", "Town Granary Milled Flour & Flatbread Bins", "grain_bin", Vector3(-75.5, 2.80, 286.2), PI, 8, ["flour", "flatbread"], false)
	_add_storage_bay("sw_town_granary", "Town Granary Snowpotato, Apricot & Salt Casks", "banded_barrel", Vector3(-64.5, 2.80, 307.5), 0.0, 8, ["snowpotato", "apricot", "salt", "spiced_chai"], false)

	_add_storage_bay("sw_east_granary", "Tithe Granary Frostoat Bins", "grain_bin", Vector3(171.5, 2.0, 267.5), 0.0, 6, ["frostoat", "rice", "flour"], false, "stock", "", ["sickle", "hoe"], true)
	_add_storage_bay("sw_east_granary", "Tithe Granary Snowpotato & Apricot Casks", "banded_barrel", Vector3(180.5, 2.0, 267.5), 0.0, 6, ["snowpotato", "apricot", "goldroot"], false, "stock", "", [], true)

	_add_storage_bay("sw_magistrate_court", "Kacheri Customs & Market Coin Coffers", "treasury_coffer", Vector3(18.2, 2.80, 300.2), -PI * 0.5, 3, [], false, "stock", "market")

	# 3. Priory Halls, Workshops, Guild Shops, Inns & Windmills
	_add_storage_bay("sw_summit_observatory", "Summit Folio & Eyepiece Chest", "optic_strongbox", Vector3(4.2, 77.16, 8.8), -0.5, 3, ["palm_paper", "lens_blanks", "charcoal_fuel", "almanacs"], false, "stock", "", ["brass_astrolabe"])
	_add_storage_bay("sw_orrery_rotunda", "Orrery Gear & Almanac Calibration Chest", "optic_strongbox", Vector3(-6.2, 31.26, 16.4), 0.4, 3, ["precision_parts", "palm_paper", "almanacs"], false)
	_add_storage_bay("sw_ephemeris_library", "Scriptorium Palm-Folio & Ink Chests", "larder_chest", Vector3(-25.8, 28.18, -22.2), 0.68, 4, ["palm_paper", "charcoal_fuel", "almanacs"], false, "stock", "", ["reed_stylus"])

	_add_storage_bay("sw_optics_smithy", "Optics Kiln Lens & Spyglass Bench", "optic_strongbox", Vector3(16.2, 2.82, 179.8), -PI * 0.5, 4, ["lens_blanks", "precision_parts", "brass_optics"], true, "stock", "", ["hammer"])
	_add_storage_bay("sw_optics_smithy", "Optics Kiln Bronze & Charcoal Crate", "slatted_crate", Vector3(16.2, 2.82, 186.4), -PI * 0.5, 4, ["bronze_ingots", "charcoal_fuel", "fine_tools"], true)

	for sh_spec: Array in [
		["sw_shop_jeweler", "Astrolabe Display Strongbox", "optic_strongbox", Vector3(14.2, 2.80, 194.2), -PI * 0.5, 3, ["lens_blanks", "precision_parts", "bronze_ingots", "brass_optics", "almanacs"], true, []],
		["sw_apothecary", "Apothecary Goldroot & Salve Chest", "larder_chest", Vector3(-13.8, 2.80, 173.8), PI * 0.5, 3, ["goldroot", "salt", "poultice"], true, []],
		["sw_shop_spice", "Tea & Cardamom Chests", "slatted_crate", Vector3(-13.8, 2.80, 184.2), PI * 0.5, 3, ["tea_leaves", "goldroot", "apricot", "spiced_chai"], true, []],
		["sw_shop_textiles", "Weaver's Cotton & Kalamkari Bales", "corded_bale", Vector3(-13.8, 2.80, 194.6), PI * 0.5, 3, ["cotton_bale", "cloth"], true, ["loom_shuttle"]],
		["sw_shop_food", "Tandoor Flour, Fuel & Naan Larder", "larder_chest", Vector3(-13.8, 2.80, 229.6), PI * 0.5, 4, ["flour", "salt", "charcoal_fuel", "flatbread", "rice", "snowpotato", "apricot"], true, ["copper_ladle"]],
		["sw_shop_general", "Provisioner's Supply Crates", "slatted_crate", Vector3(-13.8, 2.80, 241.2), PI * 0.5, 4, ["rice", "frostoat", "snowpotato", "flour", "fine_tools", "cloth", "poultice"], true, []],
		["sw_shop_weapons", "Bladesmith Salvage & Tool Rack", "slatted_crate", Vector3(-13.8, 2.80, 253.8), PI * 0.5, 3, ["bronze_ingots", "ancient_salvage", "charcoal_fuel", "fine_tools"], true, ["halberd_spear", "hammer"]],
		["sw_shop_armor", "Outfitter Qiviut Fleece & Cloth Bales", "corded_bale", Vector3(-38.8, 2.80, 266.8), 0.0, 3, ["qiviut_wool", "cloth", "fine_tools"], true, []],
	]:
		_add_storage_bay(str(sh_spec[0]), str(sh_spec[1]), str(sh_spec[2]), sh_spec[3] as Vector3, float(sh_spec[4]), int(sh_spec[5]), sh_spec[6] as Array, bool(sh_spec[7]), "stock", "", sh_spec[8] as Array)

	_add_storage_bay("sw_pilgrim_inn", "Coaching-Inn Kitchen Larder", "larder_chest", Vector3(-15.8, 2.80, 304.2), PI * 0.5, 4, ["flour", "tea_leaves", "charcoal_fuel", "flatbread", "spiced_chai"], false)
	_add_storage_bay("sw_chai_tavern", "Chai-House Tea & Samovar Casks", "banded_barrel", Vector3(-16.4, 2.80, 210.4), PI * 0.5, 4, ["tea_leaves", "goldroot", "charcoal_fuel", "spiced_chai", "flatbread"], true, "stock", "", ["copper_ladle", "corsair_flask"])

	for wm_id: String in ["sw_town_windmill", "sw_west_windmill", "sw_south_windmill"]:
		var wp_m: Dictionary = places[wm_id] as Dictionary
		var wd_p: Vector3 = wp_m["door"] as Vector3
		_add_storage_bay(wm_id, "%s Grain Hopper Bins" % str(wp_m["name"]), "grain_bin", wd_p + Vector3(2.8, 0.0, 1.8), 0.0, 3, ["frostoat", "rice", "flour"], false, "stock", "", [], true)

	_add_storage_bay("sw_nw_cedar_camp", "Cedar Camp Charcoal & Timber Rick", "fuel_rick", Vector3(-75.5, 2.45, 142.0), 0.2, 3, ["charcoal_fuel"], true, "stock", "", ["saw", "axe"], true)

	# 4. Sixteen Open-Air Bazaar Stalls (`always_open = true` so goods are displayed in-world!)
	for si_b: int in range(16):
		var st_pid: String = "sw_stall_%d" % si_b
		var st_p: Dictionary = places[st_pid] as Dictionary
		var spos: Vector3 = st_p["pos"] as Vector3
		var is_f_st: bool = (si_b % 2 == 0)
		_add_storage_bay(
			st_pid,
			"%s Display Counter" % str(st_p["name"]),
			"banded_barrel" if is_f_st else "optic_strongbox",
			spos + Vector3(0.95 if spos.x < 0.0 else -0.95, 0.0, 1.35),
			PI * 0.5 if spos.x < 0.0 else -PI * 0.5,
			2,
			st_p["shop"] as Array,
			true
		)

	# 5. Household Pantries (`source_key = "pantry"`, closed `StoredContents.visible = false` unless inspected!) & Field Harvest Bins
	for pid_h: String in place_ids:
		var ph: Dictionary = places[pid_h] as Dictionary
		var hk_s: String = str(ph["kind"])
		if hk_s in ["home", "farmhouse"]:
			var hpos: Vector3 = ph["door"] as Vector3
			var p_cnt: int = 3 if int(ph["beds"]) >= 14 else 2
			_add_storage_bay(pid_h, "%s Pantry Larder" % str(ph["name"]), "larder_chest", hpos + Vector3(2.2, 0.0, -1.8), 0.0, p_cnt, FOOD_GOODS, false, "pantry", "", [], true)
		elif hk_s in ["field", "orchard"]:
			var fdoor: Vector3 = ph["door"] as Vector3
			var rec_out: Dictionary = (ph["recipe"] as Dictionary).get("out", {}) as Dictionary
			var f_goods: Array = rec_out.keys()
			var f_ckind: String = "grain_bin" if f_goods.has("frostoat") else ("larder_chest" if f_goods.has("goldroot") else "banded_barrel")
			_add_storage_bay(pid_h, "%s Harvest Bin" % str(ph["name"]), f_ckind, fdoor + Vector3(2.2, 0.0, 2.0), 0.0, 2, f_goods, false, "stock", "", [], true)

	# Compute exact container-backed `container_cap_m3` & `container_cap_kg` (clamped within `budget_m3` / `budget_kg`!) for every place
	for pid_c: String in place_ids:
		var pc: Dictionary = places[pid_c] as Dictionary
		var c_idxs: Array = pc["container_indices"] as Array
		if c_idxs.is_empty():
			pc["container_cap_m3"] = float(pc["budget_m3"])
			pc["container_cap_kg"] = float(pc["budget_kg"])
		else:
			var sum_m3: float = 0.0
			var sum_kg: float = 0.0
			for idx_v: Variant in c_idxs:
				var sc_d: Dictionary = storage_containers[int(idx_v)]
				sum_m3 += float(sc_d["cap_m3"])
				sum_kg += float(sc_d["cap_kg"])
			pc["container_cap_m3"] = minf(float(pc["budget_m3"]), sum_m3)
			pc["container_cap_kg"] = minf(float(pc["budget_kg"]), sum_kg)


func get_place_storage_usage(pid: String) -> Dictionary:
	if not places.has(pid):
		return {}
	var p: Dictionary = places[pid] as Dictionary
	var combined: Dictionary = {}
	for gk: String in ALL_GOODS:
		var q: float = float((p["stock"] as Dictionary).get(gk, 0.0)) + float((p["pantry"] as Dictionary).get(gk, 0.0))
		if q > 1e-6:
			combined[gk] = q
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume(combined)
	var cap_m3: float = maxf(0.05, float(p["container_cap_m3"]))
	var cap_kg: float = maxf(1.0, float(p["container_cap_kg"]))
	var used_m3: float = float(mv["vol_m3"])
	var used_kg: float = float(mv["mass_kg"])
	var pct_vol: float = (used_m3 / cap_m3) * 100.0
	var pct_mass: float = (used_kg / cap_kg) * 100.0
	return {
		"used_m3": used_m3,
		"cap_m3": cap_m3,
		"budget_m3": float(p["budget_m3"]),
		"used_kg": used_kg,
		"cap_kg": cap_kg,
		"budget_kg": float(p["budget_kg"]),
		"mean_density_kg_m3": float(mv["mean_density_kg_m3"]),
		"fill_pct_vol": pct_vol,
		"fill_pct_mass": pct_mass,
		"limiting": "VOLUME" if pct_vol >= pct_mass else "MASS",
		"over_budget": used_m3 > cap_m3 + 0.02 or used_kg > cap_kg + 0.5,
	}


func get_place_remaining_units_for_good(pid: String, good_id: String) -> float:
	if not places.has(pid):
		return 0.0
	var u: Dictionary = get_place_storage_usage(pid)
	var rem_m3: float = maxf(0.0, float(u["cap_m3"]) - float(u["used_m3"]))
	var rem_kg: float = maxf(0.0, float(u["cap_kg"]) - float(u["used_kg"]))
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var u_kg: float = maxf(0.01, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	return minf(rem_m3 / u_m3, rem_kg / u_kg)


func get_city_storage_budget_report() -> Dictionary:
	var tot_used_m3: float = 0.0
	var tot_cap_m3: float = 0.0
	var tot_bud_m3: float = 0.0
	var tot_used_kg: float = 0.0
	var tot_cap_kg: float = 0.0
	var over_cnt: int = 0
	var mesa_basement_used_m3: float = 0.0
	var mesa_basement_cap_m3: float = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		if (p["container_indices"] as Array).is_empty() and not bool(p["store"]):
			continue
		var u: Dictionary = get_place_storage_usage(pid)
		tot_used_m3 += float(u["used_m3"])
		tot_cap_m3 += float(u["cap_m3"])
		tot_bud_m3 += float(u["budget_m3"])
		tot_used_kg += float(u["used_kg"])
		tot_cap_kg += float(u["cap_kg"])
		if bool(u["over_budget"]):
			over_cnt += 1
		if bool(p.get("subterranean", false)):
			mesa_basement_used_m3 += float(u["used_m3"])
			mesa_basement_cap_m3 += float(u["cap_m3"])
	return {
		"used_m3": tot_used_m3,
		"cap_m3": tot_cap_m3,
		"budget_m3": tot_bud_m3,
		"used_kg": tot_used_kg,
		"cap_kg": tot_cap_kg,
		"overflow_places": over_cnt,
		"mesa_basement_used_m3": mesa_basement_used_m3,
		"mesa_basement_cap_m3": mesa_basement_cap_m3,
		"containers_count": storage_containers.size(),
	}


func _add_clamped_stock(pid: String, dict_name: String, good_id: String, want_qty: float) -> float:
	if want_qty <= 0.0 or not places.has(pid):
		return 0.0
	var room: float = get_place_remaining_units_for_good(pid, good_id)
	var add_q: float = minf(want_qty, room)
	if add_q > 1e-5:
		var d: Dictionary = (places[pid] as Dictionary)[dict_name] as Dictionary
		d[good_id] = float(d.get(good_id, 0.0)) + add_q
	return add_q


func _seed_initial_stocks_within_budgets() -> void:
	# 1. Household Pantries (~3.5 days initial cover, strictly clamped to household larder `m³` & `kg` capacity!)
	for pid_s: String in place_ids:
		var ps: Dictionary = places[pid_s] as Dictionary
		var res_arr: Array = ps["residents"] as Array
		if not res_arr.is_empty() and not bool(ps["mess"]):
			var n_res: float = float(res_arr.size())
			_add_clamped_stock(pid_s, "pantry", "rice", roundf(n_res * 1.2))
			_add_clamped_stock(pid_s, "pantry", "flatbread", roundf(n_res * 1.2))
			_add_clamped_stock(pid_s, "pantry", "frostoat", roundf(n_res * 1.0))
			_add_clamped_stock(pid_s, "pantry", "snowpotato", roundf(n_res * 0.9))
			_add_clamped_stock(pid_s, "pantry", "apricot", roundf(n_res * 0.8))

	# 2. Specialized Warehouse & Sub-Observatory Mesa Basement Stocks
	#    (High-tech imported components `lens_blanks`, `precision_parts`, `palm_paper` hold ~18-22 hrs buffer so pass blockades stall crafts cleanly!)
	var store_seeds: Dictionary = {
		"sw_mesa_cliff_vault": {
			"rice": 55.0, "charcoal_fuel": 24.0, "salt": 24.0, "tea_leaves": 18.0,
			"palm_paper": 2.5, "cotton_bale": 10.0, "bronze_ingots": 16.0, "ancient_salvage": 10.0, "fine_tools": 12.0,
		},
		"sw_mesa_optics_cellar": {
			"lens_blanks": 3.5, "precision_parts": 3.5, "bronze_ingots": 12.0,
			"charcoal_fuel": 8.0, "brass_optics": 14.0, "fine_tools": 10.0,
		},
		"sw_mesa_almanac_depository": {
			"palm_paper": 2.5, "charcoal_fuel": 5.0, "almanacs": 22.0,
		},
		"sw_mesa_provisions_cellar": {
			"rice": 70.0, "frostoat": 55.0, "flour": 48.0, "snowpotato": 42.0,
			"apricot": 32.0, "salt": 24.0, "qiviut_wool": 10.0, "cloth": 18.0, "poultice": 16.0,
		},
		"sw_caravanserai": {
			"rice": 65.0, "frostoat": 45.0, "spiced_chai": 32.0, "flatbread": 34.0,
			"tea_leaves": 20.0, "palm_paper": 2.0, "cotton_bale": 12.0, "qiviut_wool": 12.0,
			"cloth": 22.0, "fine_tools": 16.0, "brass_optics": 16.0, "almanacs": 20.0, "ancient_salvage": 10.0, "poultice": 14.0,
		},
		"sw_customs_warehouse": {
			"lens_blanks": 3.5, "precision_parts": 3.5, "bronze_ingots": 20.0, "fine_tools": 22.0,
			"ancient_salvage": 10.0, "charcoal_fuel": 22.0, "cotton_bale": 12.0, "cloth": 20.0,
			"rice": 45.0, "frostoat": 40.0, "flour": 36.0, "salt": 18.0, "poultice": 12.0,
		},
		"sw_town_granary": {
			"rice": 85.0, "frostoat": 75.0, "flour": 68.0, "flatbread": 40.0,
			"snowpotato": 55.0, "apricot": 40.0, "salt": 26.0, "spiced_chai": 22.0,
		},
		"sw_east_granary": {
			"frostoat": 48.0, "snowpotato": 38.0, "apricot": 28.0, "goldroot": 18.0,
		},
	}
	for sp_id_v: Variant in store_seeds.keys():
		var sp_id: String = str(sp_id_v)
		var smap: Dictionary = store_seeds[sp_id] as Dictionary
		for gk_v: Variant in smap.keys():
			_add_clamped_stock(sp_id, "stock", str(gk_v), float(smap[gk_v]))

	# 3. Retail Shops, Bazaar Stalls & Workshop Input Buffers (fit cleanly inside each stall/shop's container budget!)
	for pid_r: String in place_ids:
		var pr: Dictionary = places[pid_r] as Dictionary
		if bool(pr["store"]):
			continue
		var shop_g: Array = pr["shop"] as Array
		var is_stall: bool = str(pr["kind"]) == "stall"
		for sg_v: Variant in shop_g:
			var sg: String = str(sg_v)
			var init_q: float = 1.5 if sg in ["lens_blanks", "precision_parts", "palm_paper"] else (4.5 if is_stall else 10.0)
			_add_clamped_stock(pid_r, "stock", sg, init_q)
		var rec_p: Dictionary = pr["recipe"] as Dictionary
		if rec_p.has("in"):
			for ig_v: Variant in (rec_p["in"] as Dictionary).keys():
				var ig: String = str(ig_v)
				var cur_v: float = float((pr["stock"] as Dictionary).get(ig, 0.0))
				var want_in: float = 1.6 if ig in ["lens_blanks", "precision_parts", "palm_paper"] else 10.0
				if cur_v < want_in:
					_add_clamped_stock(pid_r, "stock", ig, want_in - cur_v)


# ===========================================================================
# 3C. STRICT ZERO-RESIDUAL GOODS & MONEY LEDGER (`SIM.ledger` Twin)
# ===========================================================================

func get_total_city_holdings() -> Dictionary:
	var tot: Dictionary = {}
	for gk: String in ALL_GOODS:
		tot[gk] = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var stk: Dictionary = p["stock"] as Dictionary
		var pan: Dictionary = p["pantry"] as Dictionary
		for gk2: String in ALL_GOODS:
			tot[gk2] = float(tot[gk2]) + float(stk.get(gk2, 0.0)) + float(pan.get(gk2, 0.0))
	for ct: Dictionary in carts:
		var cg: String = str(ct.get("good", ""))
		var cq: float = float(ct.get("qty", 0.0))
		if cg != "" and cq > 0.0 and tot.has(cg):
			tot[cg] = float(tot[cg]) + cq
	for c: Dictionary in citizens:
		var pg: String = str(c.get("porter_cargo_good", ""))
		var pq: float = float(c.get("porter_cargo_qty", 0.0))
		if pg != "" and pq > 0.0 and tot.has(pg):
			tot[pg] = float(tot[pg]) + pq
	return tot


func get_total_money_talents() -> float:
	var tot_m: float = float(money["treasury_talents"]) + float(money["market_talents"])
	for c: Dictionary in citizens:
		tot_m += float(c.get("wallet_talents", 0.0))
	return tot_m


func reset_ledger() -> void:
	var hold: Dictionary = get_total_city_holdings()
	for gk: String in ALL_GOODS:
		(ledger["opening"] as Dictionary)[gk] = float(hold[gk])
		(ledger["made"] as Dictionary)[gk] = 0.0
		(ledger["imported"] as Dictionary)[gk] = 0.0
		(ledger["exported"] as Dictionary)[gk] = 0.0
		(ledger["consumed"] as Dictionary)[gk] = 0.0
		(ledger["spoiled"] as Dictionary)[gk] = 0.0
		(ledger["short"] as Dictionary)[gk] = 0.0
	money["opening"] = get_total_money_talents()
	money["in"] = 0.0
	money["out"] = 0.0
	money["subsidy_received"] = 0.0
	money["customs_received"] = 0.0
	money["export_revenue"] = 0.0
	money["pilgrim_revenue"] = 0.0
	money["import_bills_paid"] = 0.0


func get_ledger_report() -> Dictionary:
	var closing: Dictionary = get_total_city_holdings()
	var by_good: Dictionary = {}
	var max_res: float = 0.0
	for gk: String in ALL_GOODS:
		var op: float = float((ledger["opening"] as Dictionary).get(gk, 0.0))
		var md: float = float((ledger["made"] as Dictionary).get(gk, 0.0))
		var im: float = float((ledger["imported"] as Dictionary).get(gk, 0.0))
		var ex: float = float((ledger["exported"] as Dictionary).get(gk, 0.0))
		var co: float = float((ledger["consumed"] as Dictionary).get(gk, 0.0))
		var sp: float = float((ledger["spoiled"] as Dictionary).get(gk, 0.0))
		var cl: float = float(closing.get(gk, 0.0))
		var exp_cl: float = op + md + im - ex - co - sp
		var res: float = cl - exp_cl
		max_res = maxf(max_res, absf(res))
		by_good[gk] = {
			"opening": op, "made": md, "imported": im,
			"exported": ex, "consumed": co, "spoiled": sp,
			"closing": cl, "residual": res,
		}
	var m_close: float = get_total_money_talents()
	var m_exp: float = float(money["opening"]) + float(money["in"]) - float(money["out"])
	var m_res: float = m_close - m_exp
	return {
		"ok": max_res < 0.01 and absf(m_res) < 0.01,
		"max_abs_residual": max_res,
		"money_opening": float(money["opening"]),
		"money_in": float(money["in"]),
		"money_out": float(money["out"]),
		"money_closing": m_close,
		"money_residual": m_res,
		"subsidy_talents": float(money["subsidy_received"]),
		"by_good": by_good,
	}


func _book_make(pid: String, good_id: String, want_qty: float) -> float:
	var added: float = _add_clamped_stock(pid, "stock", good_id, want_qty)
	if added > 0.0:
		(ledger["made"] as Dictionary)[good_id] = float((ledger["made"] as Dictionary).get(good_id, 0.0)) + added
		daily_production[good_id] = float(daily_production.get(good_id, 0.0)) + added
		metrics["goods_produced"] = float(metrics["goods_produced"]) + added
	return added


func _book_import(pid: String, good_id: String, want_qty: float) -> float:
	var added: float = _add_clamped_stock(pid, "stock", good_id, want_qty)
	if added > 0.0:
		(ledger["imported"] as Dictionary)[good_id] = float((ledger["imported"] as Dictionary).get(good_id, 0.0)) + added
	return added


func _book_export_from_stores(store_list: Array, good_id: String, want_qty: float, min_keep: float = 4.0) -> float:
	var rem: float = want_qty
	var taken_tot: float = 0.0
	for sp_v: Variant in store_list:
		if rem <= 0.01:
			break
		var sp_id: String = str(sp_v)
		if not places.has(sp_id):
			continue
		var stk: Dictionary = (places[sp_id] as Dictionary)["stock"] as Dictionary
		var cur: float = float(stk.get(good_id, 0.0))
		var avail: float = maxf(0.0, cur - min_keep)
		if avail <= 0.01:
			continue
		var t: float = minf(rem, avail)
		stk[good_id] = cur - t
		rem -= t
		taken_tot += t
	if taken_tot > 0.0:
		(ledger["exported"] as Dictionary)[good_id] = float((ledger["exported"] as Dictionary).get(good_id, 0.0)) + taken_tot
	return taken_tot


func _book_consume_dict(dict_ref: Dictionary, good_id: String, want_qty: float) -> float:
	var cur: float = float(dict_ref.get(good_id, 0.0))
	var take: float = minf(cur, maxf(0.0, want_qty))
	if take > 0.0:
		dict_ref[good_id] = cur - take
		(ledger["consumed"] as Dictionary)[good_id] = float((ledger["consumed"] as Dictionary).get(good_id, 0.0)) + take
		daily_consumption[good_id] = float(daily_consumption.get(good_id, 0.0)) + take
	if take + 1e-4 < want_qty:
		(ledger["short"] as Dictionary)[good_id] = float((ledger["short"] as Dictionary).get(good_id, 0.0)) + (want_qty - take)
	return take


func _book_money_in(pool_key: String, amount: float, kind_key: String = "") -> void:
	if amount <= 0.0:
		return
	money[pool_key] = float(money.get(pool_key, 0.0)) + amount
	money["in"] = float(money["in"]) + amount
	if kind_key != "" and money.has(kind_key):
		money[kind_key] = float(money[kind_key]) + amount


func _book_money_out(pool_key: String, amount: float, kind_key: String = "") -> float:
	var avail: float = float(money.get(pool_key, 0.0))
	var paid: float = minf(avail, maxf(0.0, amount))
	if paid > 0.0:
		money[pool_key] = avail - paid
		money["out"] = float(money["out"]) + paid
		if kind_key != "" and money.has(kind_key):
			money[kind_key] = float(money[kind_key]) + paid
	return paid


func set_external_imports_enabled(enabled: bool) -> void:
	imports_enabled = enabled


# ===========================================================================
# 4. HAULING CARTS (INCLUDING MESA DOCK) & 3 EXTERNAL TRADE CARAVANS
# ===========================================================================

func _spawn_economy_carts_and_caravans() -> void:
	carts.clear()
	caravans.clear()
	var home_whs: Array[String] = [
		"sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_town_granary", "sw_caravanserai",
		"sw_mesa_cliff_vault", "sw_east_granary", "sw_customs_warehouse", "sw_town_granary",
		"sw_mesa_cliff_vault", "sw_caravanserai", "sw_customs_warehouse", "sw_town_granary",
	]
	for ci: int in range(NUM_CARTS):
		var wh_id: String = home_whs[ci % home_whs.size()]
		var wp: Vector3 = (places[wh_id] as Dictionary)["door"] as Vector3
		var drover_spec: Dictionary = CART_DROVER_OUTFIT_ROSTER[ci % CART_DROVER_OUTFIT_ROSTER.size()]
		carts.append({
			"id": "cart_%02d" % ci,
			"name": "Guild Hauling Handcart #%d" % (ci + 1),
			"home_wh": wh_id,
			"drover_people": str(drover_spec.get("people", "northern_pass_caravaneers")),
			"drover_tier": str(drover_spec.get("tier", "cempu_yak_teamster")),
			"drover_role": str(drover_spec.get("role", "Cempu Yak-Teamster")),
			"drover_hold": (drover_spec.get("hold", {}) as Dictionary).duplicate(true),
			"drover_scale": float(drover_spec.get("scale", 1.0)),
			"drover_col": drover_spec.get("col", Color(0.72, 0.58, 0.34)) as Color,
			"state": "idle",
			"good": "",
			"qty": 0.0,
			"cap_m3": CART_CAP_M3,
			"cap_kg": CART_CAP_KG,
			"src_id": wh_id,
			"dst_id": wh_id,
			"place_id": wh_id,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": PackedFloat32Array(),
			"path_total_m": 0.0,
			"pos": wp + Vector3(float(ci % 3 - 1) * 1.6, 0.0, 1.5),
			"yaw": 0.0,
			"moving": false,
		})

	# 3 Canonical External Convoys:
	# 0 = Raja's Royal Subsidy Convoy (`port_south_highway <-> sw_mesa_cliff_vault` ground-level Mesa Basement dock!)
	# 1 = Roketstad & Ardent Precision Guild Caravan (`port_south_highway <-> sw_customs_warehouse`)
	# 2 = Boatmurder & Sasquatch Frontier Convoy (`port_north_frontier <-> sw_caravanserai`)
	var cv_defs: Array = [
		["caravan_0", "Raja's Royal Subsidy Convoy", "royal_subsidy", "port_south_highway", "sw_mesa_cliff_vault", "rice", 15.0],
		["caravan_1", "Roketstad & Ardent Precision Guild Caravan", "precision_guild", "port_south_highway", "sw_customs_warehouse", "lens_blanks", 55.0],
		["caravan_2", "Boatmurder & Sasquatch Frontier Convoy", "north_frontier", "port_north_frontier", "sw_caravanserai", "qiviut_wool", 95.0],
	]
	for k_i: int in range(cv_defs.size()):
		var cd: Array = cv_defs[k_i] as Array
		var port_id: String = str(cd[3])
		var port_p: Vector3 = (places[port_id] as Dictionary)["door"] as Vector3
		var c_kind_s: String = str(cd[2])
		var esc_roster: Array = CARAVAN_ESCORT_OUTFIT_ROSTER.get(c_kind_s, CARAVAN_ESCORT_OUTFIT_ROSTER["royal_subsidy"]) as Array
		var esc_summary := PackedStringArray()
		for es_v: Variant in esc_roster:
			var es_d: Dictionary = es_v as Dictionary
			esc_summary.append("%s (%s)" % [str(es_d.get("role", "")), str(es_d.get("tier", ""))])
		caravans.append({
			"id": str(cd[0]),
			"name": str(cd[1]),
			"convoy_kind": c_kind_s,
			"escort_roster": esc_roster.duplicate(true),
			"escort_labels": ", ".join(esc_summary),
			"port_id": port_id,
			"depot_id": str(cd[4]),
			"state": "away",
			"next_event_min": float(cd[6]),
			"good": str(cd[5]),
			"qty": 48.0,
			"cap_m3": CARAVAN_CAP_M3,
			"cap_kg": CARAVAN_CAP_KG,
			"travel_start_min": 0.0,
			"travel_end_min": 0.0,
			"path_pts": [],
			"path_snaps": [],
			"path_cum": PackedFloat32Array(),
			"path_total_m": 0.0,
			"pos": port_p,
			"yaw": PI,
			"moving": false,
			"visible": false,
		})


# ===========================================================================
# 5. SIMULATION STEPPING, PORTERS, SUBSIDY CONVOYS, BUDGETED RECIPES & MEALS
# ===========================================================================

func sync_sky_context(sky_day: float, sky_hour: float, sky_state: Dictionary = {}) -> void:
	_current_sky_day = sky_day
	_current_sky_hour = fposmod(sky_hour, 24.0)
	if not sky_state.is_empty():
		_current_sky_state = sky_state


func tick_frame(dt: float, sky_day: float, sky_hour: float, clock_rate: float, viewer_pos: Vector3, sky_state: Dictionary = {}) -> void:
	sync_sky_context(sky_day, sky_hour, sky_state)
	var clamped_dt: float = clampf(dt, 0.0, 0.1)
	var sky_abs_min: float = sky_day * 1440.0 + fposmod(sky_hour, 24.0) * 60.0
	if _last_sky_abs_min < -1e8:
		_last_sky_abs_min = sky_abs_min
	else:
		var sky_jump: float = absf(sky_abs_min - _last_sky_abs_min)
		var expected_adv: float = maxf(2.0, (clock_rate * clamped_dt) / 60.0 * 4.0)
		if sky_jump > maxf(12.0, expected_adv):
			jump_to_clock(sky_day, sky_hour)
			_last_sky_abs_min = sky_abs_min
			_sync_all_storage_containers(viewer_pos, true)
			_update_embodiment(viewer_pos, clamped_dt, true)
			return
		_last_sky_abs_min = sky_abs_min

	var eff_rate_sec_per_sec: float = maxf(1.0, clock_rate)
	var d_min: float = (eff_rate_sec_per_sec * clamped_dt) / 60.0
	step_minutes(d_min)
	_storage_sync_acc += clamped_dt
	if _storage_sync_acc >= 0.65:
		_storage_sync_acc = 0.0
		_sync_all_storage_containers(viewer_pos, false)
	_update_embodiment(viewer_pos, clamped_dt, false)


func _return_in_transit_goods_conservatively() -> void:
	# Return any cart or porter in-transit cargo back to source/depot before resetting routes on `jump_to_clock` (`0.00` ledger drift!)
	for ct: Dictionary in carts:
		var g_c: String = str(ct.get("good", ""))
		var q_c: float = float(ct.get("qty", 0.0))
		if g_c != "" and q_c > 0.0:
			var back_id: String = str(ct.get("src_id", "sw_mesa_cliff_vault"))
			if not places.has(back_id):
				back_id = "sw_mesa_cliff_vault"
			var stk_b: Dictionary = (places[back_id] as Dictionary)["stock"] as Dictionary
			stk_b[g_c] = float(stk_b.get(g_c, 0.0)) + q_c
		ct["qty"] = 0.0
		ct["good"] = ""
	for c: Dictionary in citizens:
		var pg: String = str(c.get("porter_cargo_good", ""))
		var pq: float = float(c.get("porter_cargo_qty", 0.0))
		if pg != "" and pq > 0.0:
			var vstk: Dictionary = (places["sw_mesa_cliff_vault"] as Dictionary)["stock"] as Dictionary
			vstk[pg] = float(vstk.get(pg, 0.0)) + pq
		c["porter_cargo_good"] = ""
		c["porter_cargo_qty"] = 0.0
		c["porter_dst_id"] = ""


func jump_to_clock(day_val: float, hour_val: float) -> void:
	_return_in_transit_goods_conservatively()
	_current_sky_day = day_val
	_current_sky_hour = fposmod(hour_val, 24.0)
	if celestial != null and celestial.get("sky_model") != null:
		var sm: Object = celestial.get("sky_model") as Object
		var site_d: Variant = celestial.get("site")
		if sm != null and sm.has_method("sky_state") and site_d is Dictionary:
			_current_sky_state = sm.call("sky_state", site_d, _current_sky_hour, day_val) as Dictionary

	var target_min: float = maxf(0.0, day_val * 1440.0 + fposmod(hour_val, 24.0) * 60.0)
	sim_minute = target_min
	_accum_min = 0.0
	_last_hour_bucket = int(floorf(sim_minute / 60.0))
	_last_day_bucket = int(floorf(sim_minute / 1440.0))
	_last_sky_abs_min = target_min

	var hr_now: float = fposmod(hour_val, 24.0)
	var wday: int = posmod(int(floorf(day_val)), 7)

	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		var needs: Dictionary = c["needs"] as Dictionary
		var since_morn: float = fposmod(hr_now - 6.5, 24.0)
		if bool(c.get("is_hero", false)):
			needs["eat"] = clampf(16.0 + fmod(since_morn, 6.5) * 5.2, 8.0, 48.0)
			needs["drink"] = clampf(14.0 + fmod(since_morn, 4.5) * 6.5, 8.0, 48.0)
			needs["sleep"] = 18.0 if (hr_now >= 8.0 and hr_now < 23.8) else 34.0
		else:
			needs["eat"] = clampf(18.0 + fmod(since_morn, 7.5) * 7.2 + float(ci % 11), 8.0, 68.0)
			needs["drink"] = clampf(14.0 + fmod(since_morn, 4.5) * 9.5 + float(ci % 9), 8.0, 66.0)
			needs["sleep"] = clampf(10.0 + since_morn * 4.2, 6.0, 82.0) if (hr_now >= 6.0 and hr_now < 22.5) else clampf(58.0 - fposmod(hr_now - 22.5, 24.0) * 6.5, 10.0, 72.0)

		var decision: Dictionary = _choose_next_task(c, hr_now, wday, true)
		_assign_task(c, decision, sim_minute, true)
		_recompute_citizen_mood(c, sim_minute)

	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		ct["state"] = "idle"
		ct["travel_end_min"] = sim_minute
		if ki % 2 == 0:
			_dispatch_idle_cart(ct, sim_minute + float(ki) * 0.4, true)

	if not caravans.is_empty():
		var cv0: Dictionary = caravans[0]
		if imports_enabled:
			cv0["visible"] = true
			cv0["good"] = "rice"
			cv0["qty"] = 52.0
			_route_vehicle(cv0, str(cv0["port_id"]), str(cv0["depot_id"]), sim_minute, CART_M_PER_MIN * 0.92)
			var cv_span: float = float(cv0["travel_end_min"]) - float(cv0["travel_start_min"])
			cv0["travel_start_min"] = sim_minute - cv_span * 0.58
			cv0["travel_end_min"] = float(cv0["travel_start_min"]) + cv_span
			cv0["state"] = "inbound"
		else:
			cv0["visible"] = false
			cv0["state"] = "away"
		for cvi: int in range(1, caravans.size()):
			var cv_o: Dictionary = caravans[cvi]
			cv_o["visible"] = false
			cv_o["state"] = "away"
			cv_o["next_event_min"] = sim_minute + float(cvi * 28)
	_evaluate_all_poses(sim_minute)
	_refresh_summary_metrics()


func step_minutes(delta_min: float) -> void:
	if delta_min <= 0.0:
		return
	_accum_min += delta_min
	var step_sz: float = 1.0 if _accum_min <= 30.0 else (3.0 if _accum_min <= 360.0 else 6.0)
	while _accum_min >= 0.20:
		var dt_m: float = minf(_accum_min, step_sz)
		_accum_min -= dt_m
		sim_minute += dt_m
		_step_slice(dt_m)
	_evaluate_all_poses(sim_minute + _accum_min)
	_refresh_summary_metrics()


func _step_slice(dt_m: float) -> void:
	var day_idx: int = int(floorf(sim_minute / 1440.0))
	var wday: int = posmod(day_idx, 7)
	var hr_now: float = fposmod(sim_minute / 60.0, 24.0)

	var n_cit: int = citizens.size()
	for ci: int in range(n_cit):
		var c: Dictionary = citizens[ci]
		_drift_needs_and_relief(c, dt_m)

		var arrived: bool = sim_minute >= float(c["travel_end_min"])
		var cur_act: String = str(c["act"])

		if cur_act == "WORK" and arrived and float((c["needs"] as Dictionary)["drink"]) >= 68.0 and float(c.get("porter_cargo_qty", 0.0)) <= 0.0:
			var well_id: String = _nearest_place_with_activity(c["pos"] as Vector3, "DRINK", hr_now)
			if well_id != "":
				_assign_task(c, {"act": "DRINK", "place_id": well_id, "dur": 10.0, "errand_kind": "", "errand_good": ""}, sim_minute, false)
				continue

		if sim_minute >= float(c["task_end_min"]):
			_complete_current_task(c, sim_minute)
			var next_dec: Dictionary = _choose_next_task(c, hr_now, wday, false)
			_assign_task(c, next_dec, sim_minute, false)
			_recompute_citizen_mood(c, sim_minute)

	var hr_bucket: int = int(floorf(sim_minute / 60.0))
	if hr_bucket != _last_hour_bucket:
		var hrs_elapsed: float = clampf(float(hr_bucket - _last_hour_bucket), 1.0, 6.0)
		_last_hour_bucket = hr_bucket
		_restock_workshops_and_stalls_conservatively()
		_tick_hourly_production(hrs_elapsed)
		_tick_hourly_pilgrims(hrs_elapsed)

	var day_bucket: int = int(floorf(sim_minute / 1440.0))
	if day_bucket != _last_day_bucket:
		_last_day_bucket = day_bucket
		_tick_daily_wear_payroll_and_loyalty()

	_tick_carts_and_caravans(sim_minute)


func _drift_needs_and_relief(c: Dictionary, dt_m: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var act: String = str(c["act"])
	var arrived: bool = sim_minute >= float(c["travel_end_min"])

	for nk: String in NEED_KEYS:
		var rate: float = float(NEED_RATES_PER_MIN[nk])
		if nk == "drink" and act == "WORK":
			rate *= 1.32
		needs[nk] = clampf(float(needs[nk]) + rate * dt_m, 0.0, 100.0)

	if not arrived:
		return

	match act:
		"SLEEP":
			needs["sleep"] = maxf(0.0, float(needs["sleep"]) - 0.34 * dt_m)
			needs["relax"] = maxf(0.0, float(needs["relax"]) - 0.12 * dt_m)
		"EAT":
			needs["eat"] = maxf(0.0, float(needs["eat"]) - 2.6 * dt_m)
			needs["drink"] = maxf(0.0, float(needs["drink"]) - 1.2 * dt_m)
			needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 0.55 * dt_m)
		"DRINK":
			needs["drink"] = maxf(0.0, float(needs["drink"]) - 5.2 * dt_m)
			needs["relax"] = maxf(0.0, float(needs["relax"]) - 0.65 * dt_m)
		"SOCIALIZE":
			needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 1.85 * dt_m)
			needs["relax"] = maxf(0.0, float(needs["relax"]) - 0.65 * dt_m)
		"RELAX":
			needs["relax"] = maxf(0.0, float(needs["relax"]) - 1.90 * dt_m)
			needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 0.45 * dt_m)
		"CONTEMPLATE":
			needs["contemplate"] = maxf(0.0, float(needs["contemplate"]) - 2.10 * dt_m)
			needs["relax"] = maxf(0.0, float(needs["relax"]) - 0.50 * dt_m)
		"BUY":
			needs["material"] = maxf(0.0, float(needs["material"]) - 2.40 * dt_m)
			needs["socialize"] = maxf(0.0, float(needs["socialize"]) - 0.65 * dt_m)
		"WORK":
			if str(c["role"]).contains("Astronomer") or str(c["role"]).contains("Priest") or str(c["role"]).contains("Ephemerist"):
				needs["contemplate"] = maxf(0.0, float(needs["contemplate"]) - 0.25 * dt_m)


func _draw_good_from_place_or_warehouses(primary_pid: String, good_id: String, want_qty: float, consume_immediately: bool) -> float:
	var rem: float = want_qty
	var got: float = 0.0
	var search: Array = [primary_pid, "sw_town_granary", "sw_customs_warehouse", "sw_caravanserai", "sw_mesa_cliff_vault", "sw_mesa_provisions_cellar"]
	for pid_v: Variant in search:
		if rem <= 1e-4:
			break
		var pid: String = str(pid_v)
		if not places.has(pid):
			continue
		var stk: Dictionary = (places[pid] as Dictionary)["stock"] as Dictionary
		var av: float = float(stk.get(good_id, 0.0))
		if av <= 1e-4:
			continue
		var take: float = minf(rem, av)
		if consume_immediately:
			_book_consume_dict(stk, good_id, take)
		else:
			stk[good_id] = av - take
		got += take
		rem -= take
	if consume_immediately and rem > 1e-4:
		(ledger["short"] as Dictionary)[good_id] = float((ledger["short"] as Dictionary).get(good_id, 0.0)) + rem
	return got


func _complete_current_task(c: Dictionary, now_min: float) -> void:
	var act: String = str(c["act"])
	var pid: String = str(c["place_id"])
	var needs: Dictionary = c["needs"] as Dictionary
	if not places.has(pid):
		return
	var p: Dictionary = places[pid] as Dictionary

	# Complete embodied Porter cargo drop-off (`0.00` conservation drift!)
	var p_good: String = str(c.get("porter_cargo_good", ""))
	var p_qty: float = float(c.get("porter_cargo_qty", 0.0))
	if p_good != "" and p_qty > 0.0:
		var dst_p_id: String = str(c.get("porter_dst_id", pid))
		if not places.has(dst_p_id):
			dst_p_id = "sw_mesa_cliff_vault"
		var accepted: float = _add_clamped_stock(dst_p_id, "stock", p_good, p_qty)
		if accepted < p_qty:
			var fallback_stk: Dictionary = (places["sw_mesa_cliff_vault"] as Dictionary)["stock"] as Dictionary
			fallback_stk[p_good] = float(fallback_stk.get(p_good, 0.0)) + (p_qty - accepted)
		c["porter_cargo_good"] = ""
		c["porter_cargo_qty"] = 0.0
		c["porter_dst_id"] = ""
		metrics["porter_hauls"] = int(metrics["porter_hauls"]) + 1

	if act == "EAT":
		_consume_meal_at(c, p, now_min)
		c["meals_count"] = int(c.get("meals_count", 0)) + 1
	elif act == "DRINK":
		needs["drink"] = maxf(0.0, float(needs["drink"]) - 42.0)
		c["drinks_count"] = int(c.get("drinks_count", 0)) + 1
		metrics["drinks_had"] = int(metrics["drinks_had"]) + 1
	elif act == "BUY":
		var ekind: String = str(c["errand_kind"])
		if ekind == "food":
			# Strictly conservative transfer from shop/granary stock -> household pantry within household `larder_chest` `m³` & `kg` capacity! (`0` conjured food!)
			var hid_b: String = str(c["home_id"])
			var total_b: float = 0.0
			var last_fg: String = ""
			for fg: String in FOOD_GOODS:
				if total_b >= 5.0:
					break
				var room_h: float = get_place_remaining_units_for_good(hid_b, fg)
				var want_f: float = minf(2.0, minf(5.0 - total_b, room_h))
				if want_f >= 0.5:
					var pulled: float = _draw_good_from_place_or_warehouses(pid, fg, want_f, false)
					if pulled > 0.0:
						var pan: Dictionary = (places[hid_b] as Dictionary)["pantry"] as Dictionary
						pan[fg] = float(pan.get(fg, 0.0)) + pulled
						total_b += pulled
						last_fg = fg
			c["carrying_good"] = last_fg
			c["carrying_qty"] = total_b
			_citizen_spend_internal(c, total_b * 0.35)
		elif ekind == "tool":
			var got_t: float = _draw_good_from_place_or_warehouses(pid, "fine_tools", 1.0, true)
			if got_t >= 0.5:
				c["tool_wear"] = 0.0
				c["carrying_good"] = "fine_tools"
				c["carrying_qty"] = got_t
				_citizen_spend_internal(c, 1.8)
		elif ekind == "clothes":
			var got_c: float = _draw_good_from_place_or_warehouses(pid, "cloth", 1.0, true)
			if got_c >= 0.5:
				c["clothes_wear"] = 0.0
				c["carrying_good"] = "cloth"
				c["carrying_qty"] = got_c
				_citizen_spend_internal(c, 1.5)
		elif ekind == "poultice":
			var got_p: float = _draw_good_from_place_or_warehouses(pid, "poultice", 1.0, true)
			if got_p >= 0.5:
				c["carrying_good"] = "poultice"
				c["carrying_qty"] = got_p
				_citizen_spend_internal(c, 1.2)
		needs["material"] = maxf(0.0, float(needs["material"]) - 38.0)
		c["errand_kind"] = ""
		metrics["errands_completed"] = int(metrics["errands_completed"]) + 1
	elif act == "SLEEP":
		c["sleeps_count"] = int(c.get("sleeps_count", 0)) + 1
		if pid == str(c["home_id"]):
			c["carrying_good"] = ""
			c["carrying_qty"] = 0.0


func _citizen_spend_internal(c: Dictionary, amount_t: float) -> void:
	# Internal circulation (`citizen wallet -> market_talents`): leaves `get_total_money_talents()` strictly invariant!
	var pay: float = minf(float(c.get("wallet_talents", 0.0)), maxf(0.0, amount_t))
	if pay > 0.0:
		c["wallet_talents"] = float(c["wallet_talents"]) - pay
		money["market_talents"] = float(money["market_talents"]) + pay


func _consume_meal_at(c: Dictionary, p: Dictionary, now_min: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var is_home: bool = str(p["id"]) == str(c["home_id"])
	var ate_two: bool = false
	var ate_any: bool = false

	if bool(p["mess"]):
		var used_n: int = 0
		for fg: String in ["rice", "flatbread", "frostoat", "snowpotato", "apricot", "spiced_chai"]:
			if used_n >= 2:
				break
			var got_m: float = _draw_good_from_place_or_warehouses("sw_town_granary", fg, 0.45, true)
			if got_m >= 0.25:
				used_n += 1
		ate_any = used_n >= 1
		ate_two = used_n >= 2
	elif is_home:
		var pantry: Dictionary = p["pantry"] as Dictionary
		var types_used: int = 0
		for fg_h: String in FOOD_GOODS:
			if float(pantry.get(fg_h, 0.0)) >= 0.5 and types_used < 2:
				_book_consume_dict(pantry, fg_h, 0.5)
				types_used += 1
		if types_used > 0:
			ate_any = true
			ate_two = types_used >= 2
	else:
		var out_used: int = 0
		for fg_o: String in ["flatbread", "spiced_chai", "rice", "apricot", "snowpotato", "frostoat"]:
			if out_used >= 2:
				break
			var got_o: float = _draw_good_from_place_or_warehouses(str(p["id"]), fg_o, 0.45, true)
			if got_o >= 0.25:
				out_used += 1
		ate_any = out_used >= 1
		ate_two = out_used >= 1
		_citizen_spend_internal(c, 0.45)
		metrics["eaten_out"] = int(metrics["eaten_out"]) + 1

	if ate_two:
		needs["eat"] = maxf(0.0, float(needs["eat"]) - 76.0)
		needs["drink"] = maxf(0.0, float(needs["drink"]) - 32.0)
		c["cooked_bonus_until"] = now_min + 480.0
		metrics["cooked_meals"] = int(metrics["cooked_meals"]) + 1
	elif ate_any:
		needs["eat"] = maxf(0.0, float(needs["eat"]) - 42.0)
		needs["drink"] = maxf(0.0, float(needs["drink"]) - 18.0)
	else:
		needs["eat"] = maxf(0.0, float(needs["eat"]) - 16.0)
	metrics["meals_eaten"] = int(metrics["meals_eaten"]) + 1


func _household_food_days(home_id: String) -> float:
	if not places.has(home_id):
		return 5.0
	var hp: Dictionary = places[home_id] as Dictionary
	if bool(hp["mess"]):
		return 5.0
	var n_res: float = maxf(1.0, float((hp["residents"] as Array).size()))
	var pantry: Dictionary = hp["pantry"] as Dictionary
	var tot: float = 0.0
	for fg: String in FOOD_GOODS:
		tot += float(pantry.get(fg, 0.0))
	return tot / (n_res * 2.0)


func detect_special_astrological_occasion(day_val: float, hour_val: float, sky_state: Dictionary = {}) -> Dictionary:
	var hr: float = fposmod(hour_val, 24.0)
	var sun_alt: float = float(sky_state.get("sunAlt", -14.0 if (hr >= 18.8 or hr < 6.4) else 22.0))
	var ecl_frac: float = float(sky_state.get("eclipse", 0.0))
	var is_night_or_twilight: bool = (hr >= 17.4 or hr < 6.8) or sun_alt < -1.0
	var day_i: int = int(roundf(day_val))

	if ecl_frac > 0.04:
		return {
			"id": "total_eclipse",
			"title": "Gerēṭṭu Saisijī — Total Solar-Giant Syzygy",
			"lines": [
				"Behold, traveler! I am Ambro—even in daytime I keep vigil at the Sacred Hearth for Gerēṭṭu Saisijī, the Grand Syzygy Eclipse!",
				"Right now the Sun passes directly behind our tidally locked Ringed Sovereign, turning midday twilight-violet while the Giant's ice-rings blaze like a golden halo.",
				"In Jamṭōkku chronicle, a Royal Syzygy seals the boundary of an epoch. Peer through any eyepiece on the [Sun/Eclipse] setting to witness the ring-plane corona!",
			],
		}

	if not is_night_or_twilight:
		return {}

	var matched_id: String = ""
	if day_i == 44 and absf(hr - 23.5) < 0.35:
		matched_id = "spawn_six_moon_night"

	if matched_id == "" and celestial != null and (celestial.get("astrological_dates") is Array):
		for ad_v: Variant in (celestial.get("astrological_dates") as Array):
			var ad: Dictionary = ad_v as Dictionary
			var ad_id: String = str(ad.get("id", ""))
			if ad_id == "total_eclipse":
				continue
			var ad_day: int = int(roundf(float(ad.get("day", -999.0))))
			if day_i == ad_day or ((ad_id == "double_dark" or ad_id == "full_concordance") and posmod(day_i - ad_day, 91) == 0):
				matched_id = ad_id
				break

	if matched_id == "" and day_i == 44:
		matched_id = "spawn_six_moon_night"

	if matched_id == "" and not sky_state.is_empty():
		var wk_lit: float = 0.5
		var th_lit: float = 0.5
		var day_transit_now: bool = false
		var td_occult_now: bool = false
		var lap_up: int = 0
		for mv: Variant in (sky_state.get("moons", []) as Array):
			var md: Dictionary = mv as Dictionary
			var mn: String = str(md.get("name", "")).to_lower()
			var mlit: float = float(md.get("lit", 0.5))
			var mdir: Vector3 = md.get("dir", Vector3.ZERO) as Vector3
			if mn == "week":
				wk_lit = mlit
			elif mn == "thirteen":
				th_lit = mlit
			elif mn == "day":
				if int(md.get("front", 0)) == 1 and absf(float(md.get("along", 99.0))) < 1.05:
					day_transit_now = true
				if mdir.y > 0.08:
					lap_up += 1
			elif mn == "two-day":
				if int(md.get("front", 1)) == 0 and absf(float(md.get("along", 99.0))) < 1.65:
					td_occult_now = true
				if mdir.y > 0.08:
					lap_up += 1
			elif mn == "four-day" and mdir.y > 0.08:
				lap_up += 1
		if wk_lit <= 0.08 and th_lit <= 0.08:
			matched_id = "double_dark"
		elif wk_lit >= 0.88 and th_lit >= 0.88:
			matched_id = "full_concordance"
		elif day_transit_now:
			matched_id = "day_transit"
		elif td_occult_now:
			matched_id = "hidden_child"
		elif lap_up == 3 and day_i % 11 == 0:
			matched_id = "laplace_parade"

	var j_date: String = str(celestial.call("format_jamtokku_date", day_val, hr)) if (celestial != null and celestial.has_method("format_jamtokku_date")) else ("Day %d" % day_i)
	match matched_id:
		"spawn_six_moon_night":
			return {
				"id": "spawn_six_moon_night",
				"title": "Six-Moon Arrival Vigil (%s)" % j_date,
				"lines": [
					"Peace of the Six Spheres upon you, traveler! I am Ambro, Astronomer-Priest of Skywatch. You arrive on an auspicious vigil—%s, near the heart of our 91-day Count." % j_date,
					"Look eastward above the Mesa: because Krator is tidally locked to the Ringed Sovereign, our Giant hangs motionless in Skywatch's sky while its six moons—Ḍē, Ṭū-Ḍē, crimson Fōr-Ḍē, Vīkku, Tarṭīn, and Trojan Kampaniyan—weave the living clock of the heavens.",
					"Tonight the moons stand high along the ring-plane, blessing pilgrims and pass-caravans alike. Climb the Rock-Cut Stairway behind me and press [E] at any refractor or minaret alidade to behold their discs magnified!",
				],
			}
		"full_concordance":
			return {
				"id": "full_concordance",
				"title": "Gerēṭṭu Kankōrḍansu — Full-Moons Concordance",
				"lines": [
					"Rejoice by the Sacred Hearth, traveler! I am Ambro—tonight is Gerēṭṭu Kankōrḍansu, the Full Concordance of the Counting Moons (%s)!" % j_date,
					"Both seven-day Vīkku and thirteen-day Tarṭīn blaze at full phase together beside the Ringed Sovereign, flooding our 3,817-metre summit in twin silver ring-light.",
					"In Jamṭōkku custom this is a Raja's Night: caravan charters, treaties, and marriage vows sworn beneath the Double Full Moon carry the witness of the entire Count.",
				],
			}
		"double_dark":
			return {
				"id": "double_dark",
				"title": "Ḍabal Ḍārkku · Van Sanḍē (Count 1/91)",
				"lines": [
					"Step softly toward the fire, pilgrim—I am Ambro. Tonight is Ḍabal Ḍārkku, Van Sanḍē, the sacred Double Dark that resets our 91-day Count (%s)." % j_date,
					"Once every ninety-one days—thirteen seven-day weeks matching seven thirteen-day circuits—both Counting Moons, Vīkku and Tarṭīn, turn their unlit hemispheres toward Krator at the same hour.",
					"With the two great lantern-moons dark, only the inner Laplace trio—volcanic Ḍē, grooved Ṭū-Ḍē, and red Fōr-Ḍē—gleam like coals on the rings, marking a clean slate for debts and ledgers.",
				],
			}
		"day_transit":
			return {
				"id": "day_transit",
				"title": "Ḍē-Kuros — Kiln-Blessed Transit",
				"lines": [
					"Welcome, traveler! I am Ambro, keeping watch over Ḍē-Kuros—the Kiln-Blessed Transit (%s)!" % j_date,
					"Innermost Ḍē laps Krator every twelve hours, tidally kneaded until its sulfur calderas glow; tonight it crosses directly across the sunlit cloud-bands of the Ringed Sovereign.",
					"Down in Karavan-Peṭ, our calamine lens-founders light their glass kilns under this transit so telescope objectives anneal without flaw. Aim an eyepiece at [Ḍē (Day)] to watch its crossing!",
				],
			}
		"laplace_parade":
			return {
				"id": "laplace_parade",
				"title": "Laplāsu Chēn — Inner Moon Resonance Trio",
				"lines": [
					"Greetings, star-seeker! I am Ambro—tonight the Priory celebrates the Laplāsu Chēn, the Triple Resonance Parade (%s)." % j_date,
					"Volcanic Ḍē, icy grooved Ṭū-Ḍē, and iron-red Fōr-Ḍē are locked in an ancient 1:2:4 orbital harmony; tonight all three gather side-by-side within a single eyepiece field beside the rings!",
					"Walk up to the East Rim Lunar Refractor or the Raja's Eye at the +77-metre summit to compare all three worlds in one breath.",
				],
			}
		"hidden_child":
			return {
				"id": "hidden_child",
				"title": "Hiḍḍan Chaiḷḍu — Limb-Graze Occultation",
				"lines": [
					"Peace be upon your road, traveler—I am Ambro. Tonight we observe the Hiḍḍan Chaiḷḍu, the Omen of the Hidden Child (%s)." % j_date,
					"Watch the Ringed Sovereign's rim closely: grooved icy Ṭū-Ḍē is slipping behind the Giant's limb in occultation, hiding from Krator while its sister moons shine on.",
					"Our day-keepers teach that counsels sworn or children born during Ṭū-Ḍē's hiding keep secrets deeper than the contact-spring cavern.",
				],
			}
		"new_fire_solstice":
			return {
				"id": "new_fire_solstice",
				"title": "Nyū Faiyar — Winter Solstice Vigil",
				"lines": [
					"Warmth of the New Fire upon you, pilgrim! I am Ambro—tonight is Nyū Faiyar, the Winter Solstice vigil (%s) that anchors our 365-day solar year." % j_date,
					"At sundown the Sun set at azimuth 242° straight along our Solstice Minaret's alidade; every hearth in Karavan-Peṭ and the Priory was extinguished and relit from this Sacred Hearth behind me.",
					"Warm your hands by the newborn flame, then ascend the Mesa to watch the evening moons bless the turning of the year.",
				],
			}
		"planetary_parade":
			return {
				"id": "planetary_parade",
				"title": "Sēvan-Sṭār Parēḍu — Seven Sister Planets",
				"lines": [
					"Up before daybreak, traveler? Well timed! I am Ambro, greeting observers for the Sēvan-Sṭār Parēḍu—the Dawn Parade of all Seven Sister Planets (%s)." % j_date,
					"Arcing above Skywatch's negative horizon shine scorched Āshu, the double planet Rastu & Sinḍar, clouded Vēlu, golden Kraun, ringed Furostu, and eccentric Vanḍiraru.",
					"Open any telescope eyepiece and use the [Planets] bar—at high magnification you can split the Rust-and-Cinder binary pair yourself!",
				],
			}
		"spring_equinox":
			return {
				"id": "spring_equinox",
				"title": "17 Ceppaṭampar — Equinox First-Crescent Watch",
				"lines": [
					"Welcome to the Equinox Watch of 17 Ceppaṭampar, traveler! I am Ambro—tonight day and night stand in equal balance across Krator (%s)." % j_date,
					"Following the Double Dark, both Counting Moons—Vīkku and Tarṭīn—emerge tonight as slender waxing crescents beside the Giant's rings.",
					"Our ephemerists in the Grand Library measure tonight's first crescent to calibrate every star-almanac carried down the Royal Jimjam Pass.",
				],
			}
	return {}


func _pick_phil_entertainment_venue(c: Dictionary, hr_now: float) -> String:
	var cur_pid: String = str(c["place_id"])
	var best_pid: String = "sw_chai_tavern"
	var best_score: float = -1e9
	var step_hash: int = int(floorf(sim_minute / 22.0)) + int(c["seed"])
	for i: int in range(PHIL_ENTERTAINMENT_PLACES.size()):
		var pid: String = PHIL_ENTERTAINMENT_PLACES[i]
		if not places.has(pid):
			continue
		var p: Dictionary = places[pid] as Dictionary
		var hrs: Array = p["hours"] as Array
		if hrs.size() >= 2 and not _is_hour_in_window(hr_now, Vector2(float(hrs[0]), float(hrs[1]))):
			continue
		var kind_s: String = str(p["kind"])
		var tavern_wt: float = 4.2 if kind_s in ["tavern", "inn", "caravanserai"] else (2.6 if kind_s in ["sacred_plaza", "shop"] else 2.1)
		if pid == cur_pid:
			tavern_wt *= 0.18
		var roll_v: float = fposmod(sin(float((step_hash + i * 17) * 12.9898)) * 43758.5453, 1.0)
		var sc: float = tavern_wt * (0.65 + 0.75 * roll_v)
		if sc > best_score:
			best_score = sc
			best_pid = pid
	return best_pid


func _choose_hero_task(c: Dictionary, hr_now: float, _wday: int, initial_snap: bool) -> Dictionary:
	var hk: String = str(c["hero_kind"])
	var needs: Dictionary = c["needs"] as Dictionary
	var cur_pos: Vector3 = c["pos"] as Vector3

	if hk == "phil":
		var phil_sleep_hr: bool = (hr_now >= 2.25 and hr_now < 8.0)
		if phil_sleep_hr or float(needs["sleep"]) >= 80.0:
			return {
				"act": "SLEEP", "place_id": "sw_chai_tavern", "dur": 95.0,
				"custom_spot": Vector3(-31.20, 3.43, 211.20), "exact_spot": true, "exact_y": true,
			}
		if float(needs["drink"]) >= 58.0:
			var drink_tavern: bool = (int(sim_minute) % 3 != 0) and (hr_now >= 6.0 and hr_now < 23.9)
			var w_dest: String = "sw_chai_tavern" if drink_tavern else _nearest_place_with_activity(cur_pos, "DRINK", hr_now)
			if w_dest == "":
				w_dest = "sw_well_north"
			return {"act": "DRINK", "place_id": w_dest, "dur": 16.0}
		if float(needs["eat"]) >= 50.0 or ((hr_now >= 8.2 and hr_now < 9.5 or hr_now >= 18.5 and hr_now < 20.5) and float(needs["eat"]) >= 30.0):
			var eat_spots: Array[String] = ["sw_chai_tavern", "sw_pilgrim_inn", "sw_caravanserai", "sw_shop_food"]
			var eat_pick: String = eat_spots[posmod(int(floorf(sim_minute / 30.0)), eat_spots.size())]
			if hr_now >= 20.0 and eat_pick == "sw_shop_food":
				eat_pick = "sw_chai_tavern"
			return {"act": "EAT", "place_id": eat_pick, "dur": 24.0}
		if initial_snap and int(roundf(_current_sky_day)) == 44 and hr_now >= 22.8:
			return {
				"act": "SOCIALIZE", "place_id": "sw_forecourt_plaza", "dur": 16.0,
				"custom_spot": Vector3(2.20, 4.64, 95.80), "exact_spot": true, "exact_y": false,
				"look_target": Vector3(-2.60, 4.66, 102.50),
			}
		var ent_pid: String = _pick_phil_entertainment_venue(c, hr_now)
		var ent_act: String = "SOCIALIZE" if float(needs["socialize"]) >= float(needs["relax"]) * 0.65 else "RELAX"
		return {"act": ent_act, "place_id": ent_pid, "dur": 24.0}

	if hk == "ambro":
		var occ: Dictionary = detect_special_astrological_occasion(_current_sky_day, hr_now, _current_sky_state)
		var on_special_vigil: bool = not occ.is_empty()
		var ambro_sleep_hr: bool = (hr_now >= 3.6 and hr_now < 8.0) if on_special_vigil else (hr_now >= 22.2 or hr_now < 5.7)
		if (ambro_sleep_hr and not (on_special_vigil and initial_snap)) or float(needs["sleep"]) >= 84.0:
			return {"act": "SLEEP", "place_id": "sw_scholars_residence", "dur": 90.0}
		if float(needs["drink"]) >= 66.0 and not initial_snap:
			return {"act": "DRINK", "place_id": "sw_stepwell_kund", "dur": 13.0}
		if (float(needs["eat"]) >= 58.0 or ((hr_now >= 7.2 and hr_now < 8.3 or hr_now >= 17.8 and hr_now < 18.8) and float(needs["eat"]) >= 32.0 and not on_special_vigil)) and not initial_snap:
			return {"act": "EAT", "place_id": "sw_scholars_residence", "dur": 22.0}

		if on_special_vigil:
			return {
				"act": "CONTEMPLATE",
				"place_id": "sw_forecourt_plaza",
				"dur": 45.0,
				"custom_spot": Vector3(-3.35, 4.64, 99.75),
				"exact_spot": true,
				"exact_y": false,
				"look_target": Vector3(-2.60, 4.66, 102.50),
			}

		if hr_now >= 5.7 and hr_now < 10.0:
			return {"act": "WORK", "place_id": "sw_ceremonial_sanctuary", "dur": 42.0}
		elif hr_now >= 10.0 and hr_now < 12.5:
			return {"act": "WORK", "place_id": "sw_ephemeris_library", "dur": 40.0}
		elif hr_now >= 12.5 and hr_now < 14.7:
			return {"act": "WORK", "place_id": "sw_orrery_rotunda", "dur": 38.0}
		elif hr_now >= 14.7 and hr_now < 17.6:
			return {
				"act": "WORK",
				"place_id": "sw_summit_observatory",
				"dur": 45.0,
				"custom_spot": Vector3(-1.65, 77.14, 13.45),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(0.80, 77.14, 15.60),
			}
		return {"act": "CONTEMPLATE", "place_id": "sw_forecourt_plaza", "dur": 34.0}

	if hk == "barista":
		var chotu_sleep_hr: bool = (hr_now >= 23.4 or hr_now < 6.3)
		if chotu_sleep_hr or float(needs["sleep"]) >= 78.0:
			return {
				"act": "SLEEP", "place_id": "sw_chai_tavern", "dur": 95.0,
				"custom_spot": Vector3(-31.80, 3.43, 209.80), "exact_spot": true, "exact_y": true,
			}
		if float(needs["drink"]) >= 64.0 and not initial_snap:
			return {"act": "DRINK", "place_id": "sw_well_north", "dur": 12.0}
		if (float(needs["eat"]) >= 56.0 or ((hr_now >= 6.3 and hr_now < 7.3 or hr_now >= 21.3 and hr_now < 22.3) and float(needs["eat"]) >= 28.0)) and not initial_snap:
			var meal_pl: String = "sw_shop_food" if (hr_now >= 7.0 and hr_now < 19.8) else "sw_pilgrim_inn"
			return {"act": "EAT", "place_id": meal_pl, "dur": 22.0}
		if hr_now >= 7.3 and hr_now < 21.3:
			return {
				"act": "WORK",
				"place_id": "sw_chai_tavern",
				"dur": 55.0,
				"custom_spot": Vector3(-33.70, 3.43, 218.76),
				"exact_spot": true,
				"exact_y": true,
				"look_target": Vector3(-33.70, 3.43, 215.50),
			}
		if float(needs["material"]) >= 45.0 and hr_now >= 7.5 and hr_now < 19.2:
			return {"act": "BUY", "place_id": "sw_shop_spice", "dur": 18.0, "errand_kind": "browse", "errand_good": "spiced_chai"}
		var eve_pl: String = "sw_caravanserai" if int(floorf(sim_minute / 30.0)) % 2 == 0 else "sw_forecourt_plaza"
		return {"act": "SOCIALIZE", "place_id": eve_pl, "dur": 28.0}

	return {"act": "RELAX", "place_id": str(c["home_id"]), "dur": 30.0}


func _choose_porter_work_task(c: Dictionary, initial_snap: bool) -> Dictionary:
	# Embodied `Mesa Undercroft Porter` loop: carries goods from the Ground-Level Cart Dock (`sw_mesa_cliff_vault`)
	# up the subterranean ramp & Mesa stair to the Under-Observatory Cellars & Priory Halls, and carries finished
	# `almanacs` / `brass_optics` back down to the Ground-Level Cart Dock for outbound caravans!
	var cur_pl: String = str(c["place_id"])
	if initial_snap:
		var stage_pls: Array[String] = ["sw_mesa_cliff_vault", "sw_mesa_optics_cellar", "sw_mesa_almanac_depository", "sw_mesa_provisions_cellar"]
		return {"act": "WORK", "place_id": stage_pls[int(c["idx"]) % stage_pls.size()], "dur": 16.0}

	if cur_pl != "sw_mesa_cliff_vault":
		# Pick up finished Priory/Undercroft exports (`almanacs` or `brass_optics`) to bring down to the ground-level cart dock!
		var up_stk: Dictionary = (places[cur_pl] as Dictionary)["stock"] as Dictionary if places.has(cur_pl) else {}
		for exp_g: String in ["almanacs", "brass_optics"]:
			var av_e: float = float(up_stk.get(exp_g, 0.0))
			var room_d: float = get_place_remaining_units_for_good("sw_mesa_cliff_vault", exp_g)
			if av_e >= 4.0 and room_d >= 2.0:
				var take_e: float = minf(3.0, minf(av_e - 2.0, room_d))
				if take_e >= 0.5:
					up_stk[exp_g] = av_e - take_e
					c["porter_cargo_good"] = exp_g
					c["porter_cargo_qty"] = take_e
					c["porter_dst_id"] = "sw_mesa_cliff_vault"
					break
		return {"act": "WORK", "place_id": "sw_mesa_cliff_vault", "dur": 12.0}

	# At `sw_mesa_cliff_vault`: pick an upper vault or Priory hall needing restock!
	var dock_stk: Dictionary = (places["sw_mesa_cliff_vault"] as Dictionary)["stock"] as Dictionary
	var porter_routes: Array = [
		["palm_paper", "sw_mesa_almanac_depository"],
		["palm_paper", "sw_ephemeris_library"],
		["palm_paper", "sw_summit_observatory"],
		["lens_blanks", "sw_mesa_optics_cellar"],
		["precision_parts", "sw_mesa_optics_cellar"],
		["bronze_ingots", "sw_mesa_optics_cellar"],
		["charcoal_fuel", "sw_mesa_almanac_depository"],
		["rice", "sw_mesa_provisions_cellar"],
		["salt", "sw_mesa_provisions_cellar"],
	]
	var offset_k: int = int(c["idx"]) + int(floorf(sim_minute / 15.0))
	for ri: int in range(porter_routes.size()):
		var pr: Array = porter_routes[(offset_k + ri) % porter_routes.size()] as Array
		var pg: String = str(pr[0])
		var dst_id: String = str(pr[1])
		var av_d: float = float(dock_stk.get(pg, 0.0))
		var room_u: float = get_place_remaining_units_for_good(dst_id, pg)
		var max_carry: float = clampf(22.0 / maxf(1.0, SkywatchItemCatalogScript.get_item_unit_kg(pg)), 1.5, 4.5)
		if av_d >= 1.5 and room_u >= 1.0:
			var take_u: float = minf(max_carry, minf(av_d, room_u))
			dock_stk[pg] = av_d - take_u
			c["porter_cargo_good"] = pg
			c["porter_cargo_qty"] = take_u
			c["porter_dst_id"] = dst_id
			return {"act": "WORK", "place_id": dst_id, "dur": 12.0}

	return {"act": "WORK", "place_id": "sw_mesa_provisions_cellar" if offset_k % 2 == 0 else "sw_mesa_optics_cellar", "dur": 16.0}


func _choose_next_task(c: Dictionary, hr_now: float, wday: int, initial_snap: bool) -> Dictionary:
	if bool(c.get("is_hero", false)):
		return _choose_hero_task(c, hr_now, wday, initial_snap)
	var needs: Dictionary = c["needs"] as Dictionary
	var traits: Dictionary = c["traits"] as Dictionary
	var cur_pos: Vector3 = c["pos"] as Vector3
	var hid: String = str(c["home_id"])
	var wid: String = str(c["work_id"])
	var is_dep: bool = bool(c["dependant"])
	var shift_s: String = str(c["shift"])

	var is_sleep_hours: bool = (hr_now >= 9.0 and hr_now < 16.5) if shift_s == "night" else (hr_now >= 22.2 or hr_now < 5.6)
	if is_sleep_hours or float(needs["sleep"]) >= 76.0:
		return {"act": "SLEEP", "place_id": hid, "dur": 120.0 if initial_snap else 95.0, "errand_kind": "", "errand_good": ""}

	if float(needs["drink"]) >= 66.0:
		var w_pl: String = _nearest_place_with_activity(cur_pos, "DRINK", hr_now)
		if w_pl != "":
			return {"act": "DRINK", "place_id": w_pl, "dur": 14.0, "errand_kind": "", "errand_good": ""}

	var meal_time: bool = (hr_now >= 5.6 and hr_now < 7.6) or (hr_now >= 18.0 and hr_now < 20.6)
	if float(needs["eat"]) >= 56.0 or (meal_time and float(needs["eat"]) >= 34.0):
		var food_days: float = _household_food_days(hid)
		var eat_out_roll: bool = ((int(c["seed"]) + int(sim_minute)) % 5 == 0) and hr_now >= 7.0 and hr_now < 22.0
		if food_days > 0.35 and not eat_out_roll:
			return {"act": "EAT", "place_id": hid, "dur": 26.0, "errand_kind": "", "errand_good": ""}
		var tavern_id: String = _nearest_place_with_activity(cur_pos, "EAT", hr_now, true)
		if tavern_id != "":
			return {"act": "EAT", "place_id": tavern_id, "dur": 28.0, "errand_kind": "", "errand_good": ""}
		return {"act": "EAT", "place_id": hid, "dur": 24.0, "errand_kind": "", "errand_good": ""}

	var on_rest_day: bool = (wday == int(c["rest_day"]))
	if not is_dep and wid != "" and not on_rest_day:
		var win: Vector2 = _shift_window(shift_s)
		if _is_hour_in_window(hr_now, win):
			if float(c["tool_wear"]) >= 0.88 and hr_now >= 7.0 and hr_now < 19.0:
				var tool_shop: String = _find_shop_selling("fine_tools", cur_pos)
				if tool_shop != "":
					return {"act": "BUY", "place_id": tool_shop, "dur": 18.0, "errand_kind": "tool", "errand_good": "fine_tools"}
			if str(c["role"]) == "Mesa Undercroft Porter":
				return _choose_porter_work_task(c, initial_snap)
			return {"act": "WORK", "place_id": wid, "dur": 75.0, "errand_kind": "", "errand_good": ""}

	if hr_now >= 7.0 and hr_now < 19.2:
		if _household_food_days(hid) < 1.8:
			var f_shop: String = _find_shop_selling("flatbread", cur_pos)
			if f_shop != "":
				return {"act": "BUY", "place_id": f_shop, "dur": 22.0, "errand_kind": "food", "errand_good": "flatbread"}
		if float(c["clothes_wear"]) >= 0.88:
			var c_shop: String = _find_shop_selling("cloth", cur_pos)
			if c_shop != "":
				return {"act": "BUY", "place_id": c_shop, "dur": 20.0, "errand_kind": "clothes", "errand_good": "cloth"}

	var s_soc: float = float(needs["socialize"]) * float(traits["sociable"])
	var s_rel: float = float(needs["relax"])
	var s_con: float = float(needs["contemplate"]) * float(traits["devout"])
	var s_mat: float = float(needs["material"]) * (1.2 if (hr_now >= 8.0 and hr_now < 18.5) else 0.2)

	var best_act: String = "SOCIALIZE"
	var best_sc: float = s_soc
	if s_con > best_sc:
		best_sc = s_con
		best_act = "CONTEMPLATE"
	if s_rel > best_sc:
		best_sc = s_rel
		best_act = "RELAX"
	if s_mat > best_sc and hr_now >= 7.5 and hr_now < 19.0:
		best_act = "BUY"

	var free_pl: String = _nearest_place_with_activity(cur_pos, best_act, hr_now, best_act != "RELAX")
	if free_pl == "":
		free_pl = hid
		best_act = "RELAX"
	return {"act": best_act, "place_id": free_pl, "dur": 38.0, "errand_kind": "browse" if best_act == "BUY" else "", "errand_good": ""}


func _nearest_place_with_activity(from_pos: Vector3, act: String, hr_now: float, prefer_public: bool = false) -> String:
	var list_p: Array = _places_by_act.get(act, []) as Array
	var best_id: String = ""
	var best_score: float = 1e12
	for pid_v: Variant in list_p:
		var pid: String = str(pid_v)
		var p: Dictionary = places[pid] as Dictionary
		if prefer_public and str(p["kind"]) == "home":
			continue
		var hrs: Array = p["hours"] as Array
		if hrs.size() >= 2 and not _is_hour_in_window(hr_now, Vector2(float(hrs[0]), float(hrs[1]))):
			continue
		var dp: Vector3 = p["door"] as Vector3
		var d: float = from_pos.distance_to(dp) + absf(from_pos.y - dp.y) * 2.2
		var jitter: float = fposmod(sin(float(p["hash_f"]) * 0.013 + sim_minute * 0.07) * 437.5, 18.0)
		if d + jitter < best_score:
			best_score = d + jitter
			best_id = pid
	return best_id


func _find_shop_selling(good_key: String, from_pos: Vector3) -> String:
	var list_s: Array = _shops_by_good.get(good_key, []) as Array
	var best_id: String = ""
	var best_d: float = 1e12
	for pid_v: Variant in list_s:
		var pid: String = str(pid_v)
		var p: Dictionary = places[pid] as Dictionary
		var stk_v: float = float((p["stock"] as Dictionary).get(good_key, 0.0))
		var penalty: float = 0.0 if stk_v >= 1.0 else 180.0
		var d: float = from_pos.distance_to(p["door"] as Vector3) + penalty
		if d < best_d:
			best_d = d
			best_id = pid
	return best_id


func _assign_task(c: Dictionary, dec: Dictionary, now_min: float, snap_in_progress: bool) -> void:
	var dst_id: String = str(dec["place_id"])
	if not places.has(dst_id):
		dst_id = str(c["home_id"])
	var src_id: String = str(c["place_id"])
	var dst_p: Dictionary = places[dst_id] as Dictionary
	var spots: Array = dst_p["spots"] as Array
	var has_custom: bool = dec.get("custom_spot") is Vector3
	var dst_spot: Vector3 = (dec["custom_spot"] as Vector3) if has_custom else (spots[(int(c["idx"]) + int(now_min)) % spots.size()] as Vector3)

	c["act"] = str(dec["act"])
	c["errand_kind"] = str(dec.get("errand_kind", ""))
	c["errand_good"] = str(dec.get("errand_good", ""))
	c["exact_spot"] = bool(dec.get("exact_spot", false))
	c["exact_y"] = bool(dec.get("exact_y", false)) or bool(dst_p.get("subterranean", false))
	c["has_look_target"] = dec.get("look_target") is Vector3
	c["look_target"] = (dec["look_target"] as Vector3) if bool(c["has_look_target"]) else Vector3.ZERO
	if c.get("venues_visited") is Dictionary:
		(c["venues_visited"] as Dictionary)[dst_id] = int((c["venues_visited"] as Dictionary).get(dst_id, 0)) + 1

	var pts: Array[Vector3] = []
	var snaps: Array[bool] = []
	if src_id != dst_id and places.has(src_id):
		var src_nav: String = str((places[src_id] as Dictionary)["nav_id"])
		var dst_nav: String = str(dst_p["nav_id"])
		var nroute: Array[String] = find_nav_route(src_nav, dst_nav, false)
		pts.append(c["pos"] as Vector3)
		snaps.append(false)
		for nid: String in nroute:
			var nd: Dictionary = nav_nodes[nid] as Dictionary
			pts.append(nd["pos"] as Vector3)
			snaps.append(bool(nd["snap"]))
		pts.append(dst_spot)
		snaps.append((not bool(c["exact_y"])) and (not bool(dst_p["indoor"])) and float(dst_spot.y) < 12.0)

	var cum := PackedFloat32Array()
	var total_m: float = 0.0
	if pts.size() >= 2:
		cum.resize(pts.size())
		cum[0] = 0.0
		for pi: int in range(1, pts.size()):
			total_m += pts[pi - 1].distance_to(pts[pi])
			cum[pi] = total_m

	var walk_min: float = total_m / WALK_M_PER_MIN
	var dwell_min: float = float(dec.get("dur", 35.0)) * (1.0 if bool(c.get("is_hero", false)) else (0.80 + 0.40 * fposmod(float(c["seed"]) * 0.137, 1.0)))

	c["place_id"] = dst_id
	c["spot"] = dst_spot
	c["path_pts"] = pts
	c["path_snaps"] = snaps
	c["path_cum"] = cum
	c["path_total_m"] = total_m

	if snap_in_progress:
		var roll_walk: bool = (not bool(c.get("is_hero", false))) and (int(c["idx"]) % 4 == 1) and total_m > 8.0 and str(c["act"]) != "SLEEP"
		if roll_walk:
			var frac: float = 0.15 + 0.70 * fposmod(float(c["seed"]) * 0.271, 1.0)
			c["travel_start_min"] = now_min - walk_min * frac
			c["travel_end_min"] = float(c["travel_start_min"]) + walk_min
			c["task_end_min"] = float(c["travel_end_min"]) + dwell_min * 0.6
		else:
			c["travel_start_min"] = now_min - walk_min - 2.0
			c["travel_end_min"] = now_min - 1.0
			c["pos"] = dst_spot
			c["task_end_min"] = now_min + (dwell_min if bool(c.get("is_hero", false)) else dwell_min * (0.25 + 0.75 * fposmod(float(c["seed"]) * 0.313, 1.0)))
	else:
		c["travel_start_min"] = now_min
		c["travel_end_min"] = now_min + walk_min
		c["task_end_min"] = now_min + walk_min + dwell_min


func _recompute_citizen_mood(c: Dictionary, now_min: float) -> void:
	var needs: Dictionary = c["needs"] as Dictionary
	var sat_sum: float = (
		(100.0 - float(needs["eat"])) * 1.45
		+ (100.0 - float(needs["drink"])) * 1.45
		+ (100.0 - float(needs["sleep"])) * 1.30
		+ (100.0 - float(needs["socialize"])) * 0.90
		+ (100.0 - float(needs["relax"])) * 0.85
		+ (100.0 - float(needs["contemplate"])) * 0.85
		+ (100.0 - float(needs["material"])) * 0.70
	) / 7.50

	if now_min < float(c["cooked_bonus_until"]):
		sat_sum += 6.5
	if float(c["clothes_wear"]) > 0.85:
		sat_sum -= 5.0
	if float(c["tool_wear"]) > 0.85:
		sat_sum -= 4.0

	var worst_vital: float = maxf(float(needs["eat"]), maxf(float(needs["drink"]), float(needs["sleep"])))
	if worst_vital > 82.0:
		sat_sum = minf(sat_sum, 100.0 - (worst_vital - 45.0))

	var hap: float = clampf(sat_sum, 5.0, 100.0)
	c["happiness"] = hap
	if hap >= 76.0:
		c["mood"] = "thriving"
		c["eff"] = 1.12
	elif hap >= 56.0:
		c["mood"] = "content"
		c["eff"] = 1.00
	elif hap >= 36.0:
		c["mood"] = "strained"
		c["eff"] = 0.82
	else:
		c["mood"] = "miserable"
		c["eff"] = 0.58
	var base_disp: float = float(c.get("disposition_base", 50.0))
	c["disposition"] = clampf(base_disp + (hap - 65.0) * 0.35 + (float(c["loyalty"]) - 0.80) * 25.0, -100.0, 100.0)


func _restock_workshops_and_stalls_conservatively() -> void:
	# Strictly conservative internal redistribution (`src_stk[g] -= q; dst_stk[g] += q`, respecting `m³` & `kg` capacity!)
	# so workshops, mills, Priory halls & bazaar stalls draw smoothly from warehouses while carts & porters embody the routes!
	var wh_sources: Array[String] = [
		"sw_mesa_cliff_vault", "sw_mesa_optics_cellar", "sw_mesa_almanac_depository",
		"sw_mesa_provisions_cellar", "sw_customs_warehouse", "sw_town_granary", "sw_caravanserai", "sw_east_granary",
	]
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		if bool(p["store"]):
			continue
		var dst_stk: Dictionary = p["stock"] as Dictionary
		var rec: Dictionary = p["recipe"] as Dictionary
		if rec.has("in"):
			for ig_v: Variant in (rec["in"] as Dictionary).keys():
				var ig: String = str(ig_v)
				var cur_i: float = float(dst_stk.get(ig, 0.0))
				if cur_i < 4.5:
					var room_i: float = get_place_remaining_units_for_good(pid, ig)
					var need_i: float = minf(5.0 - cur_i, room_i)
					if need_i >= 0.4:
						for ws_id: String in wh_sources:
							var wstk: Dictionary = (places[ws_id] as Dictionary)["stock"] as Dictionary
							var wav: float = float(wstk.get(ig, 0.0))
							if wav >= 0.5:
								var xfer: float = minf(need_i, wav)
								wstk[ig] = wav - xfer
								dst_stk[ig] = float(dst_stk.get(ig, 0.0)) + xfer
								need_i -= xfer
								if need_i <= 0.1:
									break
		if str(p["kind"]) == "stall":
			for sg_v: Variant in (p["shop"] as Array):
				var sg: String = str(sg_v)
				if float(dst_stk.get(sg, 0.0)) < 2.0:
					var room_s: float = get_place_remaining_units_for_good(pid, sg)
					var want_s: float = minf(3.0, room_s)
					if want_s >= 0.5:
						for ws_id2: String in wh_sources:
							var wstk2: Dictionary = (places[ws_id2] as Dictionary)["stock"] as Dictionary
							if float(wstk2.get(sg, 0.0)) >= 4.0:
								var xf2: float = minf(want_s, float(wstk2[sg]) - 2.0)
								wstk2[sg] = float(wstk2[sg]) - xf2
								dst_stk[sg] = float(dst_stk.get(sg, 0.0)) + xf2
								break


func _tick_hourly_production(hrs: float) -> void:
	var place_eff_sum: Dictionary = {}
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		if str(c["act"]) == "WORK" and sim_minute >= float(c["travel_end_min"]):
			var wid: String = str(c["place_id"])
			place_eff_sum[wid] = float(place_eff_sum.get(wid, 0.0)) + float(c["eff"])
			c["tool_wear"] = clampf(float(c["tool_wear"]) + 0.012 * hrs, 0.0, 1.0)

	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var rec: Dictionary = p["recipe"] as Dictionary
		if rec.is_empty():
			continue
		var eff_workers: float = float(place_eff_sum.get(pid, 0.0))
		if eff_workers <= 0.01:
			continue
		var stk: Dictionary = p["stock"] as Dictionary
		var in_map: Dictionary = rec.get("in", {}) as Dictionary
		var out_map: Dictionary = rec.get("out", {}) as Dictionary
		var scale_f: float = eff_workers * hrs * float(rec.get("per_hr", 1.0))

		# 1. Clamp by available recipe inputs (`0` conjured crafts when `lens_blanks`, `precision_parts`, `palm_paper`, `cotton_bale`, etc. run out!)
		for ig_v: Variant in in_map.keys():
			var ig: String = str(ig_v)
			var req: float = float(in_map[ig]) * scale_f
			if req > 1e-4:
				var avail: float = float(stk.get(ig, 0.0))
				if avail < req:
					(ledger["short"] as Dictionary)[ig] = float((ledger["short"] as Dictionary).get(ig, 0.0)) + (req - avail)
					scale_f *= (avail / req)

		# 2. Clamp by physical building storage headroom (`m³` & `kg` budget!)
		for og_v0: Variant in out_map.keys():
			var og0: String = str(og_v0)
			var want_out: float = float(out_map[og0]) * scale_f
			if want_out > 1e-4:
				var room_o: float = get_place_remaining_units_for_good(pid, og0)
				if room_o < want_out:
					scale_f *= (room_o / want_out)

		if scale_f <= 0.005:
			continue

		for ig_v2: Variant in in_map.keys():
			var ig2: String = str(ig_v2)
			var used: float = float(in_map[ig2]) * scale_f
			_book_consume_dict(stk, ig2, used)

		for og_v: Variant in out_map.keys():
			var og: String = str(og_v)
			var made: float = float(out_map[og]) * scale_f
			_book_make(pid, og, made)


func _tick_hourly_pilgrims(hrs: float) -> void:
	# Astrological Pilgrim Cohort (`PLAN-PILGRIMS.md` twin): surges on special Almanac dates, spending Talents at inns & buying Almanacs!
	var occ: Dictionary = detect_special_astrological_occasion(_current_sky_day, _current_sky_hour, _current_sky_state)
	var pilg_cnt: int = 36 if not occ.is_empty() else 8
	metrics["active_pilgrims"] = pilg_cnt
	if not imports_enabled:
		return
	var hr_now: float = fposmod(sim_minute / 60.0, 24.0)
	if hr_now < 7.0 or hr_now > 22.5:
		return
	var pilg_scale: float = (float(pilg_cnt) / 36.0) * hrs
	var ate_f: float = _draw_good_from_place_or_warehouses("sw_pilgrim_inn", "flatbread", 0.35 * pilg_scale, true)
	var ate_c: float = _draw_good_from_place_or_warehouses("sw_chai_tavern", "spiced_chai", 0.40 * pilg_scale, true)
	var souv_a: float = _book_export_from_stores(["sw_caravanserai", "sw_mesa_almanac_depository"], "almanacs", 0.18 * pilg_scale, 6.0)
	var spend_t: float = ate_f * 2.2 + ate_c * 2.6 + souv_a * 14.0
	if spend_t > 0.01:
		_book_money_in("market_talents", spend_t, "pilgrim_revenue")


func _tick_daily_wear_payroll_and_loyalty() -> void:
	# Daily Crown Subsidy Payroll (`treasury_talents -> citizen wallets`) & Bazaar Excise (`market_talents -> treasury_talents`) — strictly conservative!
	var excise: float = minf(float(money["market_talents"]) * 0.25, 120.0)
	money["market_talents"] = float(money["market_talents"]) - excise
	money["treasury_talents"] = float(money["treasury_talents"]) + excise

	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		c["clothes_wear"] = clampf(float(c["clothes_wear"]) + 0.06, 0.0, 1.0)
		var hap: float = float(c["happiness"])
		c["loyalty"] = clampf(float(c["loyalty"]) + (0.02 if hap >= 65.0 else (-0.03 if hap < 40.0 else 0.0)), 0.1, 1.0)
		if not bool(c["dependant"]) and float(money["treasury_talents"]) >= 0.4:
			var wage: float = 0.35
			money["treasury_talents"] = float(money["treasury_talents"]) - wage
			c["wallet_talents"] = float(c.get("wallet_talents", 0.0)) + wage


static func _cart_max_units_for_good(good_id: String, cap_m3: float, cap_kg: float) -> float:
	var u_m3: float = maxf(1e-5, SkywatchItemCatalogScript.get_item_unit_m3(good_id))
	var u_kg: float = maxf(0.05, SkywatchItemCatalogScript.get_item_unit_kg(good_id))
	return floorf(minf(cap_m3 / u_m3, cap_kg / u_kg))


func _tick_carts_and_caravans(now_min: float) -> void:
	# 1. Economy Hauling Carts (`fields/workshops/mesa-basement-dock <-> warehouses <-> mills/bakeries/shops`, strictly mass & volume budgeted!)
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if now_min < float(ct["travel_end_min"]):
			continue
		var st_c: String = str(ct["state"])
		if st_c == "to_pickup":
			var sp: Dictionary = places[str(ct["src_id"])] as Dictionary
			var sstk: Dictionary = sp["stock"] as Dictionary
			var g_k: String = str(ct["good"])
			var max_u: float = _cart_max_units_for_good(g_k, float(ct["cap_m3"]), float(ct["cap_kg"]))
			var room_dst: float = get_place_remaining_units_for_good(str(ct["dst_id"]), g_k)
			var take_q: float = minf(max_u, minf(float(sstk.get(g_k, 0.0)), room_dst))
			if take_q >= 0.25:
				sstk[g_k] = float(sstk.get(g_k, 0.0)) - take_q
				ct["qty"] = take_q
				ct["place_id"] = str(ct["src_id"])
				_route_vehicle(ct, str(ct["src_id"]), str(ct["dst_id"]), now_min, CART_M_PER_MIN)
				ct["state"] = "to_dropoff"
			else:
				ct["qty"] = 0.0
				ct["good"] = ""
				ct["place_id"] = str(ct["src_id"])
				ct["state"] = "idle"
				ct["travel_end_min"] = now_min + 3.0
		elif st_c == "to_dropoff":
			var dst_id_c: String = str(ct["dst_id"])
			var g_d: String = str(ct["good"])
			var q_d: float = float(ct["qty"])
			var placed_q: float = _add_clamped_stock(dst_id_c, "stock", g_d, q_d)
			if placed_q < q_d:
				# Overflow goes back to a warehouse with free space (`0.00` loss!)
				var rem_o: float = q_d - placed_q
				for fb_wh: String in ["sw_mesa_cliff_vault", "sw_customs_warehouse", "sw_town_granary", "sw_caravanserai"]:
					var p_fb: float = _add_clamped_stock(fb_wh, "stock", g_d, rem_o)
					rem_o -= p_fb
					if rem_o <= 1e-4:
						break
				if rem_o > 1e-4:
					var stk_force: Dictionary = (places[dst_id_c] as Dictionary)["stock"] as Dictionary
					stk_force[g_d] = float(stk_force.get(g_d, 0.0)) + rem_o
			ct["qty"] = 0.0
			ct["good"] = ""
			ct["place_id"] = dst_id_c
			ct["state"] = "idle"
			ct["travel_end_min"] = now_min + 3.5
			metrics["cart_deliveries"] = int(metrics["cart_deliveries"]) + 1
		else:
			_dispatch_idle_cart(ct, now_min, false)

	# 2. Three External Trade & Royal Subsidy Caravans
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var vst: String = str(cv["state"])
		var ckind: String = str(cv["convoy_kind"])
		var port_id: String = str(cv["port_id"])
		var depot_id: String = str(cv["depot_id"])

		if vst == "away" and now_min >= float(cv["next_event_min"]):
			if not imports_enabled:
				cv["next_event_min"] = now_min + 30.0
				continue
			cv["visible"] = true
			cv["good"] = "rice" if ckind == "royal_subsidy" else ("lens_blanks" if ckind == "precision_guild" else "qiviut_wool")
			cv["qty"] = _cart_max_units_for_good(str(cv["good"]), CARAVAN_CAP_M3 * 0.45, CARAVAN_CAP_KG * 0.45)
			_route_vehicle(cv, port_id, depot_id, now_min, CART_M_PER_MIN * 0.92)
			cv["state"] = "inbound"
		elif vst == "inbound" and now_min >= float(cv["travel_end_min"]):
			if imports_enabled:
				_execute_caravan_exchange(cv)
			cv["state"] = "trading"
			cv["moving"] = false
			cv["next_event_min"] = now_min + 38.0
			metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
		elif vst == "trading" and now_min >= float(cv["next_event_min"]):
			cv["good"] = "almanacs" if ckind == "royal_subsidy" else ("brass_optics" if ckind == "precision_guild" else "flatbread")
			cv["qty"] = 18.0
			_route_vehicle(cv, depot_id, port_id, now_min, CART_M_PER_MIN * 0.92)
			cv["state"] = "outbound"
		elif vst == "outbound" and now_min >= float(cv["travel_end_min"]):
			cv["visible"] = false
			cv["moving"] = false
			cv["state"] = "away"
			var cadence: float = 155.0 if ckind == "royal_subsidy" else (195.0 if ckind == "precision_guild" else 225.0)
			cv["next_event_min"] = now_min + cadence


func _land_import_across_stores(stores: Array, good_id: String, want_qty: float, max_city_stock: float = -1.0) -> float:
	var rem: float = want_qty
	if max_city_stock > 0.0:
		var cur_tot: float = 0.0
		for pid_chk: String in place_ids:
			cur_tot += float(((places[pid_chk] as Dictionary)["stock"] as Dictionary).get(good_id, 0.0))
		rem = minf(rem, maxf(0.0, max_city_stock - cur_tot))
	var landed: float = 0.0
	for sp_v: Variant in stores:
		if rem <= 0.05:
			break
		var got: float = _book_import(str(sp_v), good_id, rem)
		landed += got
		rem -= got
	return landed


func _execute_caravan_exchange(cv: Dictionary) -> void:
	var ckind: String = str(cv["convoy_kind"])
	if ckind == "royal_subsidy":
		# 1. Raja's Royal Subsidy Convoy (`JJ1` Capital -> Ground-Level Mesa Basement Dock `sw_mesa_cliff_vault` + `sw_town_granary` + `sw_caravanserai`):
		#    Delivers lowland Lotus-Rice, Salt, Tea, Charcoal, Cotton, Palm-Paper & Crown Treasury Stipend; collects Sacred Almanacs!
		var sub_stores: Array = ["sw_mesa_cliff_vault", "sw_town_granary", "sw_caravanserai", "sw_mesa_provisions_cellar"]
		_land_import_across_stores(sub_stores, "rice", 58.0)
		_land_import_across_stores(sub_stores, "salt", 14.0)
		_land_import_across_stores(sub_stores, "tea_leaves", 14.0)
		_land_import_across_stores(sub_stores, "charcoal_fuel", 18.0)
		_land_import_across_stores(sub_stores, "cotton_bale", 10.0)
		_land_import_across_stores(["sw_mesa_cliff_vault", "sw_mesa_almanac_depository", "sw_caravanserai"], "palm_paper", 6.0, 9.5)
		_book_money_in("treasury_talents", 185.0, "subsidy_received")
		_book_export_from_stores(["sw_mesa_cliff_vault", "sw_mesa_almanac_depository", "sw_caravanserai"], "almanacs", 14.0, 6.0)
		metrics["royal_subsidy_convoys"] = int(metrics["royal_subsidy_convoys"]) + 1
	elif ckind == "precision_guild":
		# 2. Roketstad & Ardent Southern Precision Guild Caravan (`sw_customs_warehouse` + `sw_mesa_cliff_vault`):
		#    Delivers Crown-Flint Lens Blanks, Roketstad Clockwork Parts, Tempered Fine Tools & Cast Bronze; buys Collimated Brass Optics, Qiviut & Salvage!
		var prec_stores: Array = ["sw_customs_warehouse", "sw_mesa_cliff_vault", "sw_mesa_optics_cellar"]
		var l_lens: float = _land_import_across_stores(prec_stores, "lens_blanks", 6.5, 9.0)
		var l_gear: float = _land_import_across_stores(prec_stores, "precision_parts", 6.0, 8.5)
		var l_tool: float = _land_import_across_stores(prec_stores, "fine_tools", 11.0)
		var l_brnz: float = _land_import_across_stores(prec_stores, "bronze_ingots", 12.0)
		_land_import_across_stores(prec_stores, "charcoal_fuel", 10.0)
		var bill: float = l_lens * 4.5 + l_gear * 5.2 + l_tool * 3.0 + l_brnz * 2.2
		_book_money_out("treasury_talents", bill, "import_bills_paid")
		_book_money_in("treasury_talents", 32.0, "customs_received")
		var ex_opt: float = _book_export_from_stores(["sw_customs_warehouse", "sw_caravanserai", "sw_mesa_cliff_vault", "sw_optics_smithy"], "brass_optics", 12.0, 5.0)
		var ex_qiv: float = _book_export_from_stores(["sw_caravanserai", "sw_customs_warehouse"], "qiviut_wool", 6.0, 4.0)
		var ex_sal: float = _book_export_from_stores(["sw_caravanserai", "sw_customs_warehouse", "sw_mesa_cliff_vault"], "ancient_salvage", 6.0, 4.0)
		var ex_plt: float = _book_export_from_stores(["sw_caravanserai", "sw_customs_warehouse", "sw_apothecary"], "poultice", 5.0, 4.0)
		_book_money_in("market_talents", ex_opt * 12.0 + ex_qiv * 7.0 + ex_sal * 8.0 + ex_plt * 4.5, "export_revenue")
		metrics["precision_guild_convoys"] = int(metrics["precision_guild_convoys"]) + 1
	else:
		# 3. Boatmurder & Sasquatch Northern Frontier Convoy (`port_north_frontier -> sw_caravanserai`):
		#    Delivers Outer-Wall Qiviut Musk-Wool, Dam-Breach Alloy Salvage & Lung-Salt; buys Flatbread, Spiced Chai, Highland Cloth & Poultice!
		var fr_stores: Array = ["sw_caravanserai", "sw_mesa_cliff_vault", "sw_customs_warehouse"]
		var l_qiv: float = _land_import_across_stores(fr_stores, "qiviut_wool", 11.0)
		var l_sal: float = _land_import_across_stores(fr_stores, "ancient_salvage", 10.0)
		_land_import_across_stores(fr_stores, "salt", 8.0)
		_book_money_out("market_talents", l_qiv * 2.2 + l_sal * 2.5, "import_bills_paid")
		_book_money_in("treasury_talents", 24.0, "customs_received")
		var ex_fb: float = _book_export_from_stores(["sw_caravanserai", "sw_shop_food", "sw_town_granary"], "flatbread", 10.0, 8.0)
		var ex_ch: float = _book_export_from_stores(["sw_caravanserai", "sw_chai_tavern"], "spiced_chai", 9.0, 6.0)
		var ex_cl: float = _book_export_from_stores(["sw_caravanserai", "sw_customs_warehouse"], "cloth", 7.0, 6.0)
		_book_money_in("market_talents", ex_fb * 2.1 + ex_ch * 2.6 + ex_cl * 5.2, "export_revenue")
		metrics["frontier_convoys"] = int(metrics["frontier_convoys"]) + 1


func _dispatch_idle_cart(ct: Dictionary, now_min: float, immediate_midroute: bool) -> void:
	var best_src: String = ""
	var best_dst: String = ""
	var best_good: String = ""

	# Priority 1: Collect harvested crops / charcoal from fields, orchards & NW cedar camp to granaries or Mesa dock!
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		var k_s: String = str(p["kind"])
		if k_s in ["field", "orchard", "forestry"]:
			var stk: Dictionary = p["stock"] as Dictionary
			for gk: String in ALL_GOODS:
				if float(stk.get(gk, 0.0)) >= 4.0:
					var cand_dst: String = "sw_mesa_cliff_vault" if gk == "charcoal_fuel" else ("sw_east_granary" if float((p["pos"] as Vector3).x) > 105.0 else "sw_town_granary")
					if get_place_remaining_units_for_good(cand_dst, gk) >= 2.0:
						best_src = pid
						best_good = gk
						best_dst = cand_dst
						break
		if best_src != "":
			break

	# Priority 2: Ground-level logistics between `sw_mesa_cliff_vault` (Mesa Basement Dock!), `sw_customs_warehouse`, `sw_caravanserai`, `sw_town_granary`, `sw_optics_smithy` & mills!
	if best_src == "":
		var routes_fallback: Array = [
			["sw_mesa_cliff_vault", "sw_town_granary", "rice"],
			["sw_mesa_cliff_vault", "sw_optics_smithy", "charcoal_fuel"],
			["sw_customs_warehouse", "sw_mesa_cliff_vault", "lens_blanks"],
			["sw_customs_warehouse", "sw_mesa_cliff_vault", "precision_parts"],
			["sw_customs_warehouse", "sw_optics_smithy", "bronze_ingots"],
			["sw_caravanserai", "sw_mesa_cliff_vault", "palm_paper"],
			["sw_mesa_cliff_vault", "sw_caravanserai", "almanacs"],
			["sw_town_granary", "sw_town_windmill", "rice"],
			["sw_town_granary", "sw_west_windmill", "frostoat"],
			["sw_town_windmill", "sw_shop_food", "flour"],
			["sw_caravanserai", "sw_shop_textiles", "cotton_bale"],
			["sw_caravanserai", "sw_shop_armor", "qiviut_wool"],
		]
		var base_k: int = posmod(int(ct["id"].substr(5)) + int(now_min * 0.12), routes_fallback.size())
		for try_i: int in range(routes_fallback.size()):
			var pick_r: Array = routes_fallback[(base_k + try_i) % routes_fallback.size()] as Array
			var s_c: String = str(pick_r[0])
			var d_c: String = str(pick_r[1])
			var g_c: String = str(pick_r[2])
			var s_av: float = float(((places[s_c] as Dictionary)["stock"] as Dictionary).get(g_c, 0.0))
			if s_av >= 2.0 and get_place_remaining_units_for_good(d_c, g_c) >= 1.5:
				best_src = s_c
				best_dst = d_c
				best_good = g_c
				break

	if best_src == "":
		ct["state"] = "idle"
		ct["travel_end_min"] = now_min + 6.0
		return

	ct["src_id"] = best_src
	ct["dst_id"] = best_dst
	ct["good"] = best_good
	var cur_pl: String = str(ct["place_id"])
	if cur_pl == best_src:
		var src_stk: Dictionary = (places[best_src] as Dictionary)["stock"] as Dictionary
		var max_u0: float = _cart_max_units_for_good(best_good, float(ct["cap_m3"]), float(ct["cap_kg"]))
		var room_d0: float = get_place_remaining_units_for_good(best_dst, best_good)
		var take0: float = minf(max_u0, minf(float(src_stk.get(best_good, 0.0)), room_d0))
		if take0 >= 0.25:
			src_stk[best_good] = float(src_stk.get(best_good, 0.0)) - take0
			ct["qty"] = take0
			_route_vehicle(ct, best_src, best_dst, now_min, CART_M_PER_MIN)
			ct["state"] = "to_dropoff"
		else:
			ct["qty"] = 0.0
			ct["good"] = ""
			ct["state"] = "idle"
			ct["travel_end_min"] = now_min + 4.0
			return
	else:
		ct["qty"] = 0.0
		_route_vehicle(ct, cur_pl, best_src, now_min, CART_M_PER_MIN)
		ct["state"] = "to_pickup"

	if immediate_midroute and float(ct["path_total_m"]) > 10.0:
		var span: float = float(ct["travel_end_min"]) - float(ct["travel_start_min"])
		var frac: float = 0.25 + 0.50 * fposmod(float(ct["id"].hash()) * 0.017, 1.0)
		ct["travel_start_min"] = now_min - span * frac
		ct["travel_end_min"] = float(ct["travel_start_min"]) + span


func _route_vehicle(v: Dictionary, src_place: String, dst_place: String, now_min: float, speed_m_min: float) -> void:
	var s_nav: String = str((places[src_place] as Dictionary)["nav_id"])
	var d_nav: String = str((places[dst_place] as Dictionary)["nav_id"])
	var r_nodes: Array[String] = find_nav_route(s_nav, d_nav, true)
	var pts: Array[Vector3] = []
	var snaps: Array[bool] = []
	for nid: String in r_nodes:
		var nd: Dictionary = nav_nodes[nid] as Dictionary
		pts.append(nd["pos"] as Vector3)
		snaps.append(bool(nd["snap"]))
	if pts.size() < 2:
		pts = [(places[src_place] as Dictionary)["door"] as Vector3, (places[dst_place] as Dictionary)["door"] as Vector3]
		snaps = [true, true]
	var cum := PackedFloat32Array()
	cum.resize(pts.size())
	cum[0] = 0.0
	var tot: float = 0.0
	for i: int in range(1, pts.size()):
		tot += pts[i - 1].distance_to(pts[i])
		cum[i] = tot
	v["path_pts"] = pts
	v["path_snaps"] = snaps
	v["path_cum"] = cum
	v["path_total_m"] = tot
	v["travel_start_min"] = now_min
	v["travel_end_min"] = now_min + maxf(0.5, tot / speed_m_min)


# ===========================================================================
# 6. PURE-TIME 3D POSE EVALUATION, CONTAINER CONTENTS & CARGO EMBODIMENT
# ===========================================================================

func _sample_polyline_pose(pts: Array, snaps: Array, cum: PackedFloat32Array, total_m: float, u01: float) -> Dictionary:
	var n: int = pts.size()
	if n == 0:
		return {"pos": Vector3.ZERO, "yaw": 0.0}
	if n == 1 or total_m <= 0.01:
		return {"pos": pts[0] as Vector3, "yaw": 0.0}
	var dist_t: float = clampf(u01, 0.0, 1.0) * total_m
	var seg_i: int = 0
	for i: int in range(n - 1):
		if dist_t <= cum[i + 1] or i == n - 2:
			seg_i = i
			break
	var d0: float = cum[seg_i]
	var d1: float = maxf(d0 + 0.001, cum[seg_i + 1])
	var f: float = clampf((dist_t - d0) / (d1 - d0), 0.0, 1.0)
	var p0: Vector3 = pts[seg_i] as Vector3
	var p1: Vector3 = pts[seg_i + 1] as Vector3
	var p: Vector3 = p0.lerp(p1, f)
	if terrain != null and bool(snaps[seg_i]) and bool(snaps[seg_i + 1]):
		p.y = float(terrain.height_at(p.x, p.z))
	var dv: Vector3 = p1 - p0
	var yaw_r: float = atan2(dv.x, dv.z) if Vector2(dv.x, dv.z).length_squared() > 1e-5 else 0.0
	return {"pos": p, "yaw": yaw_r}


func _evaluate_all_poses(motion_min: float) -> void:
	var outdoor_cnt: int = 0
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		var t0: float = float(c["travel_start_min"])
		var t1: float = float(c["travel_end_min"])
		var pts: Array = c["path_pts"] as Array
		if motion_min < t1 and pts.size() >= 2 and t1 > t0 + 1e-4:
			var u: float = clampf((motion_min - t0) / (t1 - t0), 0.0, 1.0)
			var smp: Dictionary = _sample_polyline_pose(pts, c["path_snaps"] as Array, c["path_cum"] as PackedFloat32Array, float(c["path_total_m"]), u)
			var lane_off: float = (float(ci % 5) - 2.0) * 0.30
			var yw: float = float(smp["yaw"])
			var side_v := Vector3(cos(yw) * lane_off, 0.0, -sin(yw) * lane_off)
			c["pos"] = (smp["pos"] as Vector3) + side_v
			c["yaw"] = yw
			c["moving"] = true
			c["hidden"] = false
			outdoor_cnt += 1
		else:
			var pid: String = str(c["place_id"])
			var p: Dictionary = places[pid] as Dictionary
			var sp: Vector3 = c["spot"] as Vector3
			var is_ind: bool = bool(p["indoor"]) and not bool(p["walkable_interior"])
			var hide_inside: bool = (not bool(c.get("is_hero", false))) and is_ind and (str(c["act"]) == "SLEEP" or (str(p["kind"]) == "home" and int(c["idx"]) % 3 != 0))
			var ph: float = motion_min * 0.85 + float(c["seed"]) * 0.17
			var wander_r: float = 0.0 if bool(c.get("exact_spot", false)) else (0.85 if str(c["act"]) == "WORK" else 0.68)
			var wp := Vector3(sp.x + cos(ph) * wander_r, sp.y, sp.z + sin(ph * 1.3) * wander_r)
			if terrain != null and (not bool(c.get("exact_y", false))) and (not bool(p.get("subterranean", false))) and (not bool(p["indoor"])) and wp.y < 12.0 and str(p["kind"]) != "field":
				wp.y = float(terrain.height_at(wp.x, wp.z))
			c["pos"] = wp
			var center_p: Vector3 = (c["look_target"] as Vector3) if bool(c.get("has_look_target", false)) else (p["pos"] as Vector3)
			var to_c: Vector3 = center_p - wp
			c["yaw"] = atan2(to_c.x, to_c.z) if Vector2(to_c.x, to_c.z).length_squared() > 0.04 else float(c["yaw"])
			c["moving"] = false
			c["hidden"] = hide_inside
			if not hide_inside:
				outdoor_cnt += 1

	metrics["active_outdoor"] = outdoor_cnt

	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var ct0: float = float(ct["travel_start_min"])
		var ct1: float = float(ct["travel_end_min"])
		var cpts: Array = ct["path_pts"] as Array
		if motion_min < ct1 and cpts.size() >= 2 and ct1 > ct0 + 1e-4:
			var cu: float = clampf((motion_min - ct0) / (ct1 - ct0), 0.0, 1.0)
			var csmp: Dictionary = _sample_polyline_pose(cpts, ct["path_snaps"] as Array, ct["path_cum"] as PackedFloat32Array, float(ct["path_total_m"]), cu)
			ct["pos"] = csmp["pos"] as Vector3
			ct["yaw"] = float(csmp["yaw"])
			ct["moving"] = true
		else:
			ct["moving"] = false

	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		if not bool(cv["visible"]):
			continue
		var vt0: float = float(cv["travel_start_min"])
		var vt1: float = float(cv["travel_end_min"])
		var vpts: Array = cv["path_pts"] as Array
		if motion_min < vt1 and vpts.size() >= 2 and vt1 > vt0 + 1e-4:
			var vu: float = clampf((motion_min - vt0) / (vt1 - vt0), 0.0, 1.0)
			var vsmp: Dictionary = _sample_polyline_pose(vpts, cv["path_snaps"] as Array, cv["path_cum"] as PackedFloat32Array, float(cv["path_total_m"]), vu)
			cv["pos"] = vsmp["pos"] as Vector3
			cv["yaw"] = float(vsmp["yaw"])
			cv["moving"] = true
		else:
			cv["moving"] = false


func _get_container_live_items(entry: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	var cmode: String = str(entry.get("currency_mode", ""))
	if cmode == "treasury":
		var tal: float = float(money.get("treasury_talents", 0.0))
		if tal >= 0.5:
			out["talents"] = tal * 0.65
			out["rupees"] = tal * 0.35 * 12.0
		return out
	elif cmode == "market":
		var m_tal: float = float(money.get("market_talents", 0.0))
		if m_tal >= 0.5:
			out["talents"] = m_tal * 0.50
			out["rupees"] = m_tal * 0.50 * 12.0
		return out

	var pid: String = str(entry["place_id"])
	if not places.has(pid):
		return out
	var p: Dictionary = places[pid] as Dictionary
	var src_d: Dictionary = p[str(entry["source_key"])] as Dictionary
	var filt: Array = entry["goods_filter"] as Array
	for gk_v: Variant in filt:
		var gk: String = str(gk_v)
		var q: float = float(src_d.get(gk, 0.0))
		if q >= 0.25:
			out[gk] = q
	for tk_v: Variant in (entry.get("spare_tools", []) as Array):
		out[str(tk_v)] = 1.0
	return out


func _sync_single_storage_container(st_idx: int, viewer_pos: Vector3) -> void:
	if st_idx < 0 or st_idx >= storage_containers.size() or item_catalog == null:
		return
	var entry: Dictionary = storage_containers[st_idx]
	var node_c: Node3D = entry.get("node", null) as Node3D
	if node_c == null:
		return
	var items_map: Dictionary = _get_container_live_items(entry)
	var is_sel: bool = (_selected_storage_idx == st_idx)
	var near_open: bool = bool(entry["always_open"]) and (entry["pos"] as Vector3).distance_to(viewer_pos) <= 105.0
	item_catalog.call("sync_container_contents", node_c, items_map, is_sel or near_open)


func _sync_all_storage_containers(viewer_pos: Vector3, force_all: bool) -> void:
	for si: int in range(storage_containers.size()):
		if not force_all and si != _selected_storage_idx:
			var cp: Vector3 = storage_containers[si]["pos"] as Vector3
			if cp.distance_to(viewer_pos) > 115.0:
				continue
		_sync_single_storage_container(si, viewer_pos)


func set_selected_storage(st_idx: int) -> void:
	var prev: int = _selected_storage_idx
	_selected_storage_idx = st_idx
	if prev >= 0 and prev < storage_containers.size():
		_sync_single_storage_container(prev, Vector3.ZERO)
	if st_idx >= 0 and st_idx < storage_containers.size():
		_sync_single_storage_container(st_idx, (storage_containers[st_idx]["pos"] as Vector3))


func _configure_sim_crowd_pool() -> void:
	if sim_crowd == null:
		return
	if "external_sim_driven" in sim_crowd:
		sim_crowd.set("external_sim_driven", true)
	if "spawn_batch_per_frame" in sim_crowd:
		sim_crowd.set("spawn_batch_per_frame", 4)


func _spawn_vehicle_proto_node(parent: Node3D, node_name: String, piece_key: String, variant_i: int, rec_meta: Dictionary) -> Node3D:
	var holder := Node3D.new()
	holder.name = node_name
	holder.set_meta("krator_piece_record", rec_meta)
	parent.add_child(holder)
	var pdict: Dictionary = vehicles_loader.call("get_proto", "carts-sleds", piece_key, variant_i) as Dictionary if vehicles_loader != null else {}
	var surfs: Array = pdict.get("surfaces", []) as Array
	if not surfs.is_empty():
		for si: int in range(surfs.size()):
			var sd: Dictionary = surfs[si] as Dictionary
			var mi := MeshInstance3D.new()
			mi.name = "Surf_%d" % si
			mi.mesh = sd["array_mesh"] as ArrayMesh
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mi.set_meta("krator_piece_record", rec_meta)
			holder.add_child(mi)
	else:
		var fb_mi := MeshInstance3D.new()
		fb_mi.mesh = _build_hauling_cart_mesh()
		fb_mi.set_meta("krator_piece_record", rec_meta)
		holder.add_child(fb_mi)
	var cargo_mount := Node3D.new()
	cargo_mount.name = "CargoPropMount"
	cargo_mount.position = Vector3(0.0, 0.88, -0.25)
	cargo_mount.visible = false
	holder.add_child(cargo_mount)
	return holder


func _sync_vehicle_cargo_prop(veh_node: Node3D, good_id: String, qty: float) -> void:
	if veh_node == null or item_catalog == null:
		return
	var mount := veh_node.get_node_or_null("CargoPropMount") as Node3D
	if mount == null:
		return
	if good_id == "" or qty <= 0.1 or not SkywatchItemCatalogScript.ITEM_SPECS.has(good_id):
		mount.visible = false
		return
	mount.visible = true
	var cur_g: String = str(mount.get_meta("cargo_good", ""))
	if cur_g != good_id:
		for ch: Node in mount.get_children():
			ch.free()
		var pnode: Node3D = item_catalog.call("instantiate_item_prop", good_id, 0.92) as Node3D
		mount.add_child(pnode)
		mount.set_meta("cargo_good", good_id)


func _build_embodiment_multimeshes() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.vertex_color_use_as_albedo = true
	body_mat.roughness = 0.78
	body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var c_mm := MultiMesh.new()
	c_mm.transform_format = MultiMesh.TRANSFORM_3D
	c_mm.use_colors = true
	c_mm.mesh = _build_embodied_citizen_mesh()
	c_mm.instance_count = citizens.size()
	citizens_mmi = MultiMeshInstance3D.new()
	citizens_mmi.name = "VillageSimCitizensMMI"
	citizens_mmi.multimesh = c_mm
	citizens_mmi.material_override = body_mat
	citizens_mmi.set_meta("krator", {
		"id": "VillageSimCitizensMMI",
		"kit": "skywatch-sim",
		"name": "Embodied Skywatch Citizen",
		"label": "Skywatch Village Citizen",
	})
	add_child(citizens_mmi)

	var v_mm := MultiMesh.new()
	v_mm.transform_format = MultiMesh.TRANSFORM_3D
	v_mm.use_colors = true
	v_mm.mesh = _build_embodied_citizen_mesh()
	v_mm.instance_count = NUM_CARTS + 9
	carts_mmi = MultiMeshInstance3D.new()
	carts_mmi.name = "VillageSimCartsMMI"
	carts_mmi.multimesh = v_mm
	carts_mmi.material_override = body_mat
	carts_mmi.set_meta("krator", {
		"id": "VillageSimCartsMMI",
		"kit": "skywatch-sim",
		"name": "Economy Cart Drover",
		"label": "Skywatch Cart Drover",
	})
	add_child(carts_mmi)

	vehicles_root = Node3D.new()
	vehicles_root.name = "SimVehiclesRoot"
	add_child(vehicles_root)

	_cart_nodes.clear()
	var cart_proto_specs: Array = [
		["hl_rep_farm_cart", 0, "Loaded Sack Farm-Cart"],
		["hl_rep_wagon", 0, "Four-Wheel Freight Wagon"],
		["hl_rep_farm_cart", 1, "Harvest Hay & Produce Cart"],
		["hl_rus_cart", 1, "Highland Rustic Cart"],
		["hl_rep_hand_cart", 0, "Bazaar Street Hand-Cart"],
		["hl_rep_wagon", 1, "Guild Flatbed Wagon"],
	]
	for ki: int in range(carts.size()):
		var ct: Dictionary = carts[ki]
		var ps: Array = cart_proto_specs[ki % cart_proto_specs.size()] as Array
		ct["proto_key"] = str(ps[0])
		ct["proto_var"] = int(ps[1])
		ct["proto_label"] = str(ps[2])
		var c_rec: Dictionary = {
			"id": str(ct["id"]),
			"name": "%s (%s)" % [str(ct["name"]), str(ps[2])],
			"key": str(ps[0]),
			"family": "Skywatch Hauling Cart",
			"culture": "jimjam",
			"sim_cart_idx": ki,
		}
		_cart_nodes.append(_spawn_vehicle_proto_node(vehicles_root, "SimCart_%02d" % ki, str(ps[0]), int(ps[1]), c_rec))

	_caravan_wagon_nodes.clear()
	var caravan_unit_specs: Array = [
		[
			["nomad_camel_cart", 0, "Royal Subsidy Camel Cart"],
			["scyvoi_cart_supply", 0, "Crown Stipend & Folio Wagon"],
			["nomad_camel_hawdaj", 0, "Raja's Factor Camel Litter"],
		],
		[
			["hl_rep_wagon", 0, "Roketstad Precision Optics Wagon"],
			["fellgang_vardo_wagon", 0, "Ardent Instrument & Gear Vardo"],
			["scyvoi_cart_supply", 1, "Cempu Bronze & Tool Supply Wagon"],
		],
		[
			["nomad_camel_cart", 1, "Outer-Wall Qiviut Pack Cart"],
			["hl_rus_cart", 1, "Boatmurder Alloy Salvage Cart"],
			["scyvoi_cart_supply", 0, "Sasquatch Border-Fair Wagon"],
		],
	]
	for vi: int in range(caravans.size()):
		var cv: Dictionary = caravans[vi]
		var u_specs: Array = caravan_unit_specs[vi % caravan_unit_specs.size()] as Array
		var unit_nodes: Array[Node3D] = []
		var unit_names := PackedStringArray()
		for ui: int in range(u_specs.size()):
			var us: Array = u_specs[ui] as Array
			unit_names.append(str(us[2]))
			var cv_rec: Dictionary = {
				"id": "%s_u%d" % [str(cv["id"]), ui],
				"name": "%s — %s" % [str(cv["name"]), str(us[2])],
				"key": str(us[0]),
				"family": "Royal Pass Trade Caravan",
				"culture": str(((cv.get("escort_roster", []) as Array)[ui % maxi(1, (cv.get("escort_roster", []) as Array).size())] as Dictionary).get("people", "northern_pass_caravaneers")) if (cv.get("escort_roster", []) is Array and not (cv.get("escort_roster", []) as Array).is_empty()) else "northern_pass_caravaneers",
				"sim_caravan_idx": vi,
			}
			unit_nodes.append(_spawn_vehicle_proto_node(vehicles_root, "SimCaravan_%d_%d" % [vi, ui], str(us[0]), int(us[1]), cv_rec))
		cv["unit_labels"] = ", ".join(unit_names)
		_caravan_wagon_nodes.append(unit_nodes)


func _update_embodiment(viewer_pos: Vector3, dt: float, force_reassign: bool) -> void:
	_pool_reassign_acc += dt
	var npcs_arr: Array = (sim_crowd.get("npcs") as Array) if (sim_crowd != null and "npcs" in sim_crowd) else []

	var pool_grew: bool = npcs_arr.size() != _last_pool_size
	_last_pool_size = npcs_arr.size()
	if npcs_arr.size() >= 1 and (force_reassign or pool_grew or _pool_reassign_acc >= 0.45):
		_pool_reassign_acc = 0.0
		_reassign_rigged_pool(npcs_arr, viewer_pos)

	var rigged_cnt: int = 0
	for slot_k_v: Variant in _slot_to_citizen.keys():
		var slot_i: int = int(slot_k_v)
		var cit_i: int = int(_slot_to_citizen[slot_i])
		if slot_i < 0 or slot_i >= npcs_arr.size() or cit_i < 0 or cit_i >= citizens.size():
			continue
		var npc_e: Dictionary = npcs_arr[slot_i] as Dictionary
		var c: Dictionary = citizens[cit_i]
		if bool(c["hidden"]):
			var act_h: Node3D = npc_e.get("actor") as Node3D
			if act_h != null:
				act_h.visible = false
			continue
		rigged_cnt += 1
		var c_pl: Dictionary = places.get(str(c["place_id"]), {}) as Dictionary
		npc_e["exact_y"] = (not bool(c["moving"]) and bool(c.get("exact_y", false))) or bool(c_pl.get("subterranean", false)) or float((c["pos"] as Vector3).y) > 6.0
		if not bool(npc_e.get("talking", false)):
			npc_e["world_pos"] = c["pos"] as Vector3
			npc_e["yaw"] = float(c["yaw"])
			npc_e["moving"] = bool(c["moving"])
			npc_e["idle_clip"] = _clip_for_citizen_activity(c)
			var hk_s: String = str(c.get("hero_kind", ""))
			npc_e["talk_name"] = str(c["name"])
			npc_e["talk_role"] = str(c["role"])
			npc_e["label"] = "%s · %s" % [str(c["role"]), str(c["mood"]).capitalize()]
			npc_e["talk_lines"] = build_citizen_dialogue(c)
			var fig_obj: Variant = npc_e.get("fig", null)
			if fig_obj is Object and (fig_obj as Object).has_method("hold"):
				var want_hold: Dictionary = _hold_spec_for_citizen(c)
				var hold_sig: String = "%s|%s|%s" % [str(want_hold.get("L", "")), str(want_hold.get("R", "")), str(want_hold.get("both", false))]
				if str(npc_e.get("last_hold_sig", "__init__")) != hold_sig:
					npc_e["last_hold_sig"] = hold_sig
					(fig_obj as Object).call("hold", want_hold)
			var actor_n: Node3D = npc_e.get("actor") as Node3D
			if actor_n != null:
				var rec_meta: Dictionary = {
					"id": str(c["id"]),
					"name": "%s (%s)" % [str(c["name"]), str(c["role"])],
					"key": str(c["tier"]),
					"family": "Skywatch Hero Citizen" if hk_s != "" else "Skywatch Sim Citizen",
					"culture": str(c["people"]),
					"sim_citizen_idx": cit_i,
				}
				actor_n.set_meta("krator_piece_record", rec_meta)
				var hb: Node = actor_n.get_node_or_null("TalkHitbox")
				if hb != null:
					hb.set_meta("krator_piece_record", rec_meta)

	if sim_crowd != null and sim_crowd.has_method("step_external_pool"):
		sim_crowd.call("step_external_pool", dt, viewer_pos, _slot_to_citizen)

	var walk_phase_base: float = Time.get_ticks_msec() * 0.009
	if citizens_mmi != null and citizens_mmi.multimesh != null:
		var mm: MultiMesh = citizens_mmi.multimesh
		_mmi_to_citizen_idx.resize(citizens.size())
		var write_i: int = 0
		for ci: int in range(citizens.size()):
			if _citizen_to_slot.has(ci):
				continue
			var c_m: Dictionary = citizens[ci]
			if bool(c_m["hidden"]):
				continue
			var cp: Vector3 = c_m["pos"] as Vector3
			var cyaw: float = float(c_m["yaw"])
			var bob: float = absf(sin(walk_phase_base + float(ci) * 0.7)) * 0.055 if bool(c_m["moving"]) else 0.0
			var lean: float = 0.08 if bool(c_m["moving"]) else (0.14 if str(c_m["act"]) == "WORK" else 0.0)
			var sc_h: float = 0.94 + 0.12 * float((ci * 5) % 7) / 6.0
			var bas := Basis(Vector3.UP, cyaw) * Basis(Vector3.RIGHT, lean)
			bas = bas.scaled(Vector3(sc_h, sc_h, sc_h))
			mm.set_instance_transform(write_i, Transform3D(bas, cp + Vector3(0.0, bob, 0.0)))
			mm.set_instance_color(write_i, c_m["tunic_col"] as Color)
			_mmi_to_citizen_idx[write_i] = ci
			write_i += 1
		mm.visible_instance_count = write_i
		metrics["embodied_multimesh"] = write_i
	metrics["embodied_rigged"] = rigged_cnt

	if carts_mmi != null and carts_mmi.multimesh != null:
		var cmm: MultiMesh = carts_mmi.multimesh
		_mmi_to_cart_idx.resize(cmm.instance_count)
		var cw_i: int = 0
		for ki: int in range(carts.size()):
			var ct: Dictionary = carts[ki]
			var cpos: Vector3 = ct["pos"] as Vector3
			var cyaw_c: float = float(ct["yaw"])
			var is_mv: bool = bool(ct["moving"])
			var fwd_c := Vector3(sin(cyaw_c), 0.0, cos(cyaw_c))
			var pkey_c: String = str(ct.get("proto_key", ""))
			if ki < _cart_nodes.size() and _cart_nodes[ki] != null:
				var cn: Node3D = _cart_nodes[ki]
				cn.visible = true
				var yaw_model: float = cyaw_c + (PI if pkey_c == "hl_rep_hand_cart" else 0.0)
				var pitch_shafts: float = 0.0
				var lift_y: float = 0.0
				if is_mv and pkey_c == "hl_rep_farm_cart":
					pitch_shafts = -0.22
					lift_y = 0.05
				elif is_mv and pkey_c == "hl_rep_hand_cart":
					pitch_shafts = 0.24
					lift_y = 0.04
				cn.global_transform = Transform3D(Basis(Vector3.UP, yaw_model) * Basis(Vector3.RIGHT, pitch_shafts), cpos + Vector3(0.0, lift_y, 0.0))
				_sync_vehicle_cargo_prop(cn, str(ct["good"]), float(ct["qty"]))
			var drover_off: float = 2.45 if pkey_c != "hl_rep_hand_cart" else 1.55
			var d_pos: Vector3 = cpos + fwd_c * drover_off
			if terrain != null and d_pos.y < 12.0 and not (d_pos.x > -28.0 and d_pos.x < -12.0 and d_pos.z < 83.0):
				d_pos.y = float(terrain.height_at(d_pos.x, d_pos.z))
			var dbob: float = absf(sin(walk_phase_base + float(ki) * 1.1)) * 0.055 if is_mv else 0.0
			var loaded: bool = float(ct["qty"]) > 0.1
			var base_dcol: Color = ct.get("drover_col", Color(0.88, 0.72, 0.36)) as Color
			var col_c: Color = base_dcol if loaded else base_dcol.darkened(0.24)
			var d_sc: float = float(ct.get("drover_scale", 1.0))
			cmm.set_instance_transform(cw_i, Transform3D(Basis(Vector3.UP, cyaw_c).scaled(Vector3.ONE * d_sc), d_pos + Vector3(0.0, dbob, 0.0)))
			cmm.set_instance_color(cw_i, col_c)
			_mmi_to_cart_idx[cw_i] = ki
			cw_i += 1
		for vi: int in range(caravans.size()):
			var cv: Dictionary = caravans[vi]
			var vis_v: bool = bool(cv["visible"])
			var u_nodes: Array = _caravan_wagon_nodes[vi] as Array if vi < _caravan_wagon_nodes.size() else []
			if not vis_v:
				for un_h: Variant in u_nodes:
					if un_h is Node3D:
						(un_h as Node3D).visible = false
				continue
			var vpos: Vector3 = cv["pos"] as Vector3
			var vyaw: float = float(cv["yaw"])
			var fwd_v := Vector3(sin(vyaw), 0.0, cos(vyaw))
			var side_v := Vector3(cos(vyaw), 0.0, -sin(vyaw))
			var is_cv_mv: bool = bool(cv["moving"])
			var esc_arr: Array = cv.get("escort_roster", []) as Array
			var wagon_goods: Array = (
				["rice", "palm_paper", "tea_leaves"] if vi == 0
				else (["lens_blanks", "precision_parts", "bronze_ingots"] if vi == 1 else ["qiviut_wool", "ancient_salvage", "salt"])
			)
			for wagon_k: int in range(3):
				var w_p: Vector3 = vpos - fwd_v * (float(wagon_k) * 7.6)
				if terrain != null and w_p.y < 12.0 and not (w_p.x > -28.0 and w_p.x < -12.0 and w_p.z < 83.0):
					w_p.y = float(terrain.height_at(w_p.x, w_p.z))
				if wagon_k < u_nodes.size() and u_nodes[wagon_k] is Node3D:
					var wn := u_nodes[wagon_k] as Node3D
					wn.visible = true
					wn.global_transform = Transform3D(Basis(Vector3.UP, vyaw), w_p)
					var wg_show: String = str(cv["good"]) if str(cv["state"]) == "outbound" else str(wagon_goods[wagon_k])
					_sync_vehicle_cargo_prop(wn, wg_show, float(cv["qty"]))
				if cw_i < cmm.instance_count:
					var es_spec: Dictionary = (esc_arr[wagon_k % esc_arr.size()] as Dictionary) if not esc_arr.is_empty() else {}
					var escort_p: Vector3 = w_p + side_v * (1.85 if wagon_k % 2 == 0 else -1.85) + fwd_v * 1.6
					if terrain != null and escort_p.y < 12.0 and not (escort_p.x > -28.0 and escort_p.x < -12.0 and escort_p.z < 83.0):
						escort_p.y = float(terrain.height_at(escort_p.x, escort_p.z))
					var ebob: float = absf(sin(walk_phase_base + float(vi * 5 + wagon_k))) * 0.055 if is_cv_mv else 0.0
					var esc_col: Color = es_spec.get("col", Color(0.84, 0.30, 0.22) if vi == 0 else (Color(0.26, 0.50, 0.76) if vi == 1 else Color(0.68, 0.52, 0.30))) as Color
					var esc_sc: float = float(es_spec.get("scale", 1.0))
					cmm.set_instance_transform(cw_i, Transform3D(Basis(Vector3.UP, vyaw).scaled(Vector3.ONE * esc_sc), escort_p + Vector3(0.0, ebob, 0.0)))
					cmm.set_instance_color(cw_i, esc_col)
					_mmi_to_cart_idx[cw_i] = 100 + vi
					cw_i += 1
		cmm.visible_instance_count = cw_i


func _reassign_rigged_pool(npcs_arr: Array, viewer_pos: Vector3) -> void:
	var locked_slots: Dictionary = {}
	var locked_cits: Dictionary = {}
	for hero_i: int in range(mini(3, mini(npcs_arr.size(), citizens.size()))):
		locked_slots[hero_i] = hero_i
		locked_cits[hero_i] = hero_i

	for sk_v: Variant in _slot_to_citizen.keys():
		var si: int = int(sk_v)
		if si < 3:
			continue
		var ci_cur: int = int(_slot_to_citizen[si])
		if si < npcs_arr.size() and ci_cur >= 3 and ci_cur < citizens.size():
			var ne: Dictionary = npcs_arr[si] as Dictionary
			var c_cur: Dictionary = citizens[ci_cur]
			if bool(ne.get("talking", false)) or (not bool(c_cur["hidden"]) and (c_cur["pos"] as Vector3).distance_to(viewer_pos) < 62.0):
				locked_slots[si] = ci_cur
				locked_cits[ci_cur] = si

	_slot_to_citizen = locked_slots.duplicate()
	_citizen_to_slot = locked_cits.duplicate()

	var cands: Array = []
	for ci: int in range(3, citizens.size()):
		if _citizen_to_slot.has(ci):
			continue
		var c: Dictionary = citizens[ci]
		if bool(c["hidden"]):
			continue
		var d: float = (c["pos"] as Vector3).distance_to(viewer_pos)
		if d <= 105.0:
			cands.append([d, ci])
	cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))

	var cand_cursor: int = 0
	for si2: int in range(3, npcs_arr.size()):
		if _slot_to_citizen.has(si2):
			continue
		var ne2: Dictionary = npcs_arr[si2] as Dictionary
		var slot_body: String = str(ne2.get("body", "mpfb_male"))
		var chosen_k: int = -1
		for ck: int in range(cand_cursor, cands.size()):
			var ci_test: int = int((cands[ck] as Array)[1])
			if _citizen_to_slot.has(ci_test):
				continue
			if str(citizens[ci_test]["body"]) == slot_body:
				chosen_k = ck
				break
		if chosen_k < 0:
			for ck2: int in range(cand_cursor, cands.size()):
				var ci_t2: int = int((cands[ck2] as Array)[1])
				if not _citizen_to_slot.has(ci_t2):
					chosen_k = ck2
					break
		if chosen_k >= 0:
			var best_ci: int = int((cands[chosen_k] as Array)[1])
			_slot_to_citizen[si2] = best_ci
			_citizen_to_slot[best_ci] = si2
		else:
			var act_unused: Node3D = ne2.get("actor") as Node3D
			if act_unused != null:
				act_unused.visible = false


static func _clip_for_citizen_activity(c: Dictionary) -> String:
	var hk: String = str(c.get("hero_kind", ""))
	var act: String = str(c["act"])
	var pid: String = str(c.get("place_id", ""))
	if hk == "phil":
		return "idle_11"
	elif hk == "ambro":
		if act == "SLEEP":
			return "sleep"
		elif act == "DRINK":
			return "drink"
		elif act == "EAT":
			return "ual_consume"
		elif pid == "sw_ephemeris_library":
			return "read"
		elif pid == "sw_ceremonial_sanctuary":
			return "kneel_pray"
		elif pid == "sw_summit_observatory":
			return "hold_astrolabe_sight"
		return "idle_5" if act in ["WORK", "CONTEMPLATE"] else "ual_talk"
	elif hk == "barista":
		if act == "SLEEP":
			return "sleep"
		elif act == "DRINK":
			return "drink"
		elif act == "EAT":
			return "ual_consume"
		return "pour_high_chai" if act == "WORK" else "ual_talk"
	var sd: int = int(c["seed"])
	match act:
		"WORK":
			var r: String = str(c["role"])
			if r.contains("Porter"):
				return "give" if sd % 2 == 0 else "take"
			elif r.contains("Watcher") or r.contains("Heliographer") or r.contains("Sight-Keeper"):
				return "hold_astrolabe_sight"
			elif r.contains("Astronomer") or r.contains("Observer"):
				return "peer_eyepiece" if sd % 2 == 0 else "idle_5"
			elif r.contains("Collimator") or r.contains("Astrolabe Maker"):
				return "grind_lens_rotary"
			elif r.contains("Smith") or r.contains("Farrier") or r.contains("Mechanician"):
				return "hammer_anvil" if sd % 3 != 0 else "grind_lens_rotary"
			elif r.contains("Brewer"):
				return "pour_high_chai"
			elif r.contains("Baker"):
				return "knead_tandoor_slap" if sd % 2 == 0 else "give"
			elif r.contains("Hosteler") or r.contains("Cook") or r.contains("Miller"):
				return "cook_stir" if sd % 3 != 0 else "give"
			elif r.contains("Weaver") or r.contains("Tailor") or r.contains("Outfitter"):
				return "weave"
			elif r.contains("Clerk") or r.contains("Ephemerist") or r.contains("Factor") or r.contains("Tally") or r.contains("Binder"):
				return "write" if sd % 2 == 0 else "read"
			elif r.contains("Priest") or r.contains("Acolyte") or r.contains("Fire-Keeper"):
				return "kneel_pray" if sd % 2 == 0 else "idle_5"
			elif r.contains("Orchard"):
				return "pick_fruit" if sd % 2 == 0 else "harvest"
			elif r.contains("Farmer") or r.contains("Yeoman"):
				return "harvest" if sd % 2 == 0 else "dig"
			elif r.contains("Woodcutter"):
				return "saw"
			elif r.contains("Steward") or r.contains("Warden"):
				return "sweep" if sd % 2 == 0 else "walk_carry"
			return ["talk_open", "ual_talk", "give", "idle_3"][sd % 4]
		"EAT":
			return ["ual_consume", "sit_drink", "take"][sd % 3]
		"DRINK":
			if pid in ["sw_well_north", "sw_well_south"] and sd % 2 == 0:
				return "crank_windlass"
			return ["drink", "sit_drink", "take"][sd % 3]
		"SLEEP":
			return "sleep"
		"BUY":
			return ["give", "take", "talk_open"][sd % 3]
		"CONTEMPLATE":
			return ["kneel_pray", "ual_arms_folded", "idle_5"][sd % 3]
		"SOCIALIZE":
			return ["ual_talk", "talk_open", "agree"][sd % 3]
	return ["idle", "idle_3", "stretch"][sd % 3]


# ===========================================================================
# 7. TELEMETRY, STORAGE / VOLUME / MASS CARDS, DIALOGUE & INSPECTOR
# ===========================================================================

func _refresh_summary_metrics() -> void:
	var by_act: Dictionary = {
		"WORK": 0, "EAT": 0, "DRINK": 0, "BUY": 0,
		"SOCIALIZE": 0, "RELAX": 0, "CONTEMPLATE": 0, "SLEEP": 0, "WALK": 0,
	}
	var hap_sum: float = 0.0
	var eff_sum: float = 0.0
	for ci: int in range(citizens.size()):
		var c: Dictionary = citizens[ci]
		hap_sum += float(c["happiness"])
		eff_sum += float(c["eff"])
		var ak: String = str(c["act"])
		by_act[ak] = int(by_act.get(ak, 0)) + 1
		if bool(c["moving"]):
			by_act["WALK"] = int(by_act["WALK"]) + 1
	var n_f: float = maxf(1.0, float(citizens.size()))
	metrics["mean_happiness"] = hap_sum / n_f
	metrics["mean_efficiency"] = eff_sum / n_f
	metrics["by_activity"] = by_act


func get_warehouse_stocks() -> Dictionary:
	var totals: Dictionary = {}
	for gk: String in ALL_GOODS:
		totals[gk] = 0.0
	for pid: String in place_ids:
		var p: Dictionary = places[pid] as Dictionary
		if bool(p["store"]) or not (p["shop"] as Array).is_empty():
			var stk: Dictionary = p["stock"] as Dictionary
			for gk2: String in ALL_GOODS:
				totals[gk2] = float(totals[gk2]) + float(stk.get(gk2, 0.0))
	return totals


func build_citizen_dialogue(c: Dictionary) -> Array:
	var pid_s: String = str(c["place_id"])
	var pname: String = str((places[pid_s] as Dictionary)["name"]) if places.has(pid_s) else pid_s
	var hname: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var needs: Dictionary = c["needs"] as Dictionary
	var act: String = str(c["act"])
	var hk: String = str(c.get("hero_kind", ""))

	if hk == "phil":
		var phil_classic: String = "I don't put much trust in astrology, except when Four-Day and Thirteen are full, I always seem to meet shady dames... None of these priests here mentioned THAT in their almanac."
		var phil_live: String = ""
		if bool(c["moving"]):
			phil_live = "Just stretching my sea-legs over toward %s—a corsair's gotta sample every tavern, tea-house, and bazaar table in Karavan-Peṭ." % pname
		elif act == "SLEEP":
			phil_live = "Catching some shut-eye upstairs at %s before the next round of taverns opens up." % pname
		elif act == "EAT":
			phil_live = "Hot tandoor flatbread and lowland lotus-rice here at %s beats hardtack on the Ring Sea any day!" % pname
		elif act == "DRINK":
			phil_live = "Wetting my whistle at %s—this mountain air at three thousand eight hundred meters dries a man right out." % pname
		else:
			phil_live = "Holding court here at %s. If there's a livelier bar or caravan lounge in Skywatch, point me at it!" % pname
		return [phil_classic, phil_live]

	if hk == "ambro":
		var occ: Dictionary = detect_special_astrological_occasion(_current_sky_day, _current_sky_hour, _current_sky_state)
		if not occ.is_empty() and act != "SLEEP":
			return (occ["lines"] as Array).duplicate()
		if bool(c["moving"]):
			return [
				"Peace of the Six Spheres, traveler! I am Ambro—walking across the Priory toward %s for my %s." % [pname, "priestly duties" if act == "WORK" else act.to_lower()],
				"Seek me out by the Sacred Hearth on auspicious nights of the Count—such as Double Dark, Full Concordance, or Kiln-Blessed Transit—and I will gladly read the sky for you.",
			]
		elif act == "WORK":
			var duty_desc: String = "leading the Six-Moons liturgy beneath the Suspended Lunar Rood"
			if pid_s == "sw_ephemeris_library":
				duty_desc = "cross-checking the 91-day synodical tables on Royal Subsidy palm-paper in the Grand Ephemeris Library"
			elif pid_s == "sw_orrery_rotunda":
				duty_desc = "verifying the Roketstad differential brass gear-train of our Grand Mechanical Orrery"
			elif pid_s == "sw_summit_observatory":
				duty_desc = "inspecting the meridian seals of the 22-metre Raja's Eye Great Refractor"
			return [
				"Blessings upon you, traveler. I am Ambro, Astronomer-Priest of Skywatch, currently %s here at %s." % [duty_desc, pname],
				"When night falls on special astrological dates of our Jamṭōkku Almanac, meet me down at the Sacred Hearth and I shall explain the alignment overhead!",
			]
		elif act == "EAT" or act == "DRINK":
			return [
				"Even an astronomer-priest must tend the mortal vessel—pausing at %s for %s before returning to the spheres." % [pname, "snowmelt spring water" if act == "DRINK" else "warm mess rations"],
			]
		elif act == "SLEEP":
			return ["Resting in Kaunṭavan Hōḷ before the next meridian watch."]
		return [
			"I am Ambro, tending the evening incense at %s. Step to any Almanac preset on the top-left bar to witness Skywatch's sacred nights!" % pname,
		]

	if hk == "barista":
		if bool(c["moving"]):
			return [
				"One moment, friend! Ustad Chotu is stepping over to %s (%s)—back behind the brass samovars shortly!" % [pname, act.to_lower()],
			]
		elif act == "WORK":
			return [
				"Step right up to the brass samovars, traveler—fresh masala chai steeped from Kuḷir-Kuppam Royal Subsidy tea leaves, cardamom, and high-pasture cream!",
				"Phil's usually propping up one of my booths when he isn't roaming the Caravanserai—take a seat and warm yourself!",
			]
		elif act == "DRINK":
			return ["Fetching a fresh pail of snowmelt water at %s—only sweet spring water makes proper Karavan-Peṭ chai!" % pname]
		elif act == "EAT":
			return ["Grabbing hot tandoor flatbread at %s after hours on my feet behind the tea counter!" % pname]
		elif act == "SLEEP":
			return ["Resting my bones after steaming three hundred cups of cardamom chai today..."]
		return [
			"Off shift from the Chai House samovars for an hour—catching up with caravan friends here at %s!" % pname,
		]

	var line1: String = ""
	var p_cargo: String = str(c.get("porter_cargo_good", ""))
	if p_cargo != "":
		line1 = "Make way on the ramp! I am %s, %s—hauling %.1f units of %s up to %s." % [
			str(c["name"]), str(c["role"]), float(c["porter_cargo_qty"]), str(GOOD_LABELS.get(p_cargo, p_cargo)), pname
		]
	elif bool(c["moving"]):
		line1 = "Blessings of the Six Moons! I am %s, %s—walking over to %s for %s." % [str(c["name"]), str(c["role"]), pname, act.to_lower()]
	elif act == "WORK":
		line1 = "I am %s (%s), on duty here at %s. Working efficiency is %d%% today." % [str(c["name"]), str(c["role"]), pname, int(round(float(c["eff"]) * 100.0))]
	elif act == "DRINK":
		line1 = "Drawing cool snowmelt spring water here at %s before returning to my duties." % pname
	elif act == "EAT":
		line1 = "Sharing a warm meal of lowland rice, tandoor flatbread, and spiced chai at %s." % pname
	elif act == "BUY":
		var eg: String = str(c["errand_kind"])
		line1 = "Running an errand at %s (%s) to keep our household stocked at %s." % [pname, eg if eg != "" else "market browsing", hname]
	elif act == "CONTEMPLATE":
		line1 = "Keeping quiet contemplation under the Count of the Moons at %s." % pname
	else:
		line1 = "Taking a breather at %s. Our home is %s." % [pname, hname]

	var line2: String = "Mood: %s (%d/100) · Purse %.1f Talents · Hunger %d%% · Thirst %d%% · Tool (%s) wear %d%%." % [
		str(c["mood"]).capitalize(),
		int(round(float(c["happiness"]))),
		float(c.get("wallet_talents", 0.0)),
		int(round(float(needs["eat"]))),
		int(round(float(needs["drink"]))),
		str(c["tool_name"]).replace("_", " "),
		int(round(float(c["tool_wear"]) * 100.0)),
	]
	return [line1, line2]


static func _disposition_label(disp_score: float) -> String:
	if disp_score >= 70.0:
		return "Warm / Devoted"
	elif disp_score >= 45.0:
		return "Friendly"
	elif disp_score >= 20.0:
		return "Cordial"
	elif disp_score >= -15.0:
		return "Neutral"
	elif disp_score >= -50.0:
		return "Wary"
	return "Hostile"


func get_citizen_status_data(cit_idx: int) -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return {}
	var c: Dictionary = citizens[cit_idx]
	var needs: Dictionary = c["needs"] as Dictionary
	var combat_d: Dictionary = c["combat"] as Dictionary
	var limbs_d: Dictionary = combat_d["limbs"] as Dictionary
	var pname: String = str((places[str(c["place_id"])] as Dictionary)["name"]) if places.has(str(c["place_id"])) else str(c["place_id"])
	var eta_m: float = maxf(0.0, float(c["travel_end_min"]) - sim_minute) if bool(c["moving"]) else maxf(0.0, float(c["task_end_min"]) - sim_minute)
	var pg_s: String = str(c.get("porter_cargo_good", ""))
	var act_text: String = ("Hauling %s -> %s" % [str(GOOD_LABELS.get(pg_s, pg_s)), pname]) if pg_s != "" else (("Walking -> %s (%s · %.1fm)" % [pname, str(c["act"]), eta_m]) if bool(c["moving"]) else ("%s @ %s" % [str(c["act"]), pname]))

	var hp_sum: float = 0.0
	var hp_max_sum: float = 0.0
	var limb_rows: Array = []
	var limb_labels: Array = [
		["head", "Head"], ["chest", "Chest"], ["stomach", "Stomach"],
		["left_arm", "L.Arm"], ["right_arm", "R.Arm"], ["left_leg", "L.Leg"], ["right_leg", "R.Leg"],
	]
	for lp: Array in limb_labels:
		var lk: String = str(lp[0])
		var ld: Dictionary = limbs_d.get(lk, {"hp": 100.0, "max_hp": 100.0}) as Dictionary
		var chp: float = float(ld["hp"])
		var mhp: float = maxf(1.0, float(ld["max_hp"]))
		hp_sum += maxf(0.0, chp)
		hp_max_sum += mhp
		limb_rows.append({"key": lk, "label": str(lp[1]), "cur": chp, "max": mhp})

	var disp: float = float(c.get("disposition", 55.0))
	return {
		"kind": "npc",
		"citizen_idx": cit_idx,
		"id": str(c["id"]),
		"badge": "HERO NPC" if bool(c.get("is_hero", false)) else "SIM CITIZEN",
		"name": str(c["name"]),
		"subtitle": "%s · %s (%s)" % [str(c["role"]), str(c["people"]).capitalize(), str(c["mood"]).capitalize()],
		"activity_code": "WALK -> " + str(c["act"]) if bool(c["moving"]) else str(c["act"]),
		"activity_text": act_text,
		"disposition": disp,
		"disposition_label": "%s (%+d)" % [_disposition_label(disp), int(round(disp))],
		"combat_summary": "Atk %d · Def %d · Tgh %d · %s" % [
			int(round(float(combat_d["melee_attack"]))),
			int(round(float(combat_d["melee_defense"]))),
			int(round(float(combat_d["toughness"]))),
			str(c["tool_name"]).replace("_", " "),
		],
		"combat_bars": [
			{"label": "Health", "cur": roundf(hp_sum / 7.0), "max": roundf(hp_max_sum / 7.0), "color": Color(0.26, 0.78, 0.42)},
			{"label": "Blood", "cur": float(combat_d["blood"]), "max": float(combat_d["max_blood"]), "color": Color(0.84, 0.22, 0.24)},
			{"label": "Poise", "cur": float(combat_d["poise"]), "max": float(combat_d["max_poise"]), "color": Color(0.90, 0.72, 0.26)},
			{"label": "Focus", "cur": float(combat_d["focus"]), "max": float(combat_d["max_focus"]), "color": Color(0.32, 0.72, 0.92)},
		],
		"limbs": limb_rows,
		"need_bars": [
			{"label": "Food", "pct": clampf(100.0 - float(needs["eat"]), 0.0, 100.0)},
			{"label": "Water", "pct": clampf(100.0 - float(needs["drink"]), 0.0, 100.0)},
			{"label": "Rest", "pct": clampf(100.0 - float(needs["sleep"]), 0.0, 100.0)},
			{"label": "Social", "pct": clampf(100.0 - float(needs["socialize"]), 0.0, 100.0)},
			{"label": "Relax", "pct": clampf(100.0 - float(needs["relax"]), 0.0, 100.0)},
			{"label": "Spirit", "pct": clampf(100.0 - float(needs["contemplate"]), 0.0, 100.0)},
		],
	}


func get_object_status_data(base_pick: Dictionary) -> Dictionary:
	if not bool(base_pick.get("hit", false)):
		return {}

	var mmi_obj: Object = base_pick.get("mmi", null)
	if mmi_obj == citizens_mmi:
		var inst_i: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if inst_i >= 0 and inst_i < _mmi_to_citizen_idx.size():
			return get_citizen_status_data(_mmi_to_citizen_idx[inst_i])
	elif mmi_obj == carts_mmi:
		var c_inst: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if c_inst >= 0 and c_inst < _mmi_to_cart_idx.size():
			var code: int = _mmi_to_cart_idx[c_inst]
			if code < 100 and code < carts.size():
				return _format_cart_status_data(code)
			elif code >= 100 and (code - 100) < caravans.size():
				return _format_caravan_status_data(code - 100)

	var rec: Dictionary = base_pick.get("record", {}) as Dictionary if base_pick.get("record") is Dictionary else {}
	if rec.has("sim_citizen_idx"):
		return get_citizen_status_data(int(rec["sim_citizen_idx"]))
	if rec.has("sim_storage_idx"):
		return _format_storage_status_data(int(rec["sim_storage_idx"]))
	if rec.has("sim_cart_idx"):
		return _format_cart_status_data(int(rec["sim_cart_idx"]))
	if rec.has("sim_caravan_idx"):
		return _format_caravan_status_data(int(rec["sim_caravan_idx"]))

	var pid_check: String = str(rec.get("id", base_pick.get("id", "")))
	if pid_check != "" and places.has(pid_check):
		return _format_place_status_data(pid_check, base_pick)

	var raw_title: String = str(rec.get("name", base_pick.get("title", "Selected Object")))
	var cat_s: String = str(rec.get("family", rec.get("kit", base_pick.get("kind", "WORLD OBJECT")))).to_upper()
	var props_arr: Array = []
	if base_pick.get("pos") is Vector3:
		var hp: Vector3 = base_pick["pos"] as Vector3
		props_arr.append(["Location", "x %.1f · y %.1f · z %.1f" % [hp.x, hp.y, hp.z]])
	if str(rec.get("key", "")) != "":
		props_arr.append(["Piece Key", str(rec["key"])])
	if str(rec.get("culture", "")) != "":
		props_arr.append(["Culture", str(rec["culture"]).capitalize()])
	var body_lines: PackedStringArray = str(base_pick.get("body", "")).split("\n", false)
	for bl: String in body_lines:
		if props_arr.size() >= 6:
			break
		var kv: PackedStringArray = bl.split(":", true, 1)
		if kv.size() == 2:
			props_arr.append([kv[0].strip_edges(), kv[1].strip_edges()])
		else:
			props_arr.append(["Detail", bl.strip_edges()])
	return {
		"kind": "object",
		"id": pid_check if pid_check != "" else raw_title,
		"badge": cat_s.substr(0, 18),
		"name": raw_title,
		"subtitle": str(base_pick.get("tooltip", cat_s)),
		"properties": props_arr,
		"bars": [],
	}


func _format_storage_status_data(st_idx: int) -> Dictionary:
	if st_idx < 0 or st_idx >= storage_containers.size():
		return {}
	var entry: Dictionary = storage_containers[st_idx]
	var pid: String = str(entry["place_id"])
	var pname: String = str((places[pid] as Dictionary)["name"]) if places.has(pid) else pid
	var items_map: Dictionary = _get_container_live_items(entry)
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume(items_map)
	var cap_m3: float = maxf(0.05, float(entry["cap_m3"]))
	var cap_kg: float = maxf(1.0, float(entry["cap_kg"]))
	var used_m3: float = minf(cap_m3, float(mv["vol_m3"]))
	var used_kg: float = minf(cap_kg, float(mv["mass_kg"]))
	var c_lbl: String = str((SkywatchItemCatalogScript.CONTAINER_SPECS.get(str(entry["container_kind"]), {}) as Dictionary).get("label", str(entry["container_kind"])))

	var manifest_parts := PackedStringArray()
	for ik_v: Variant in items_map.keys():
		var ik: String = str(ik_v)
		var qv: float = float(items_map[ik])
		if qv >= 0.25:
			var u_l: float = SkywatchItemCatalogScript.get_item_unit_liters(ik)
			var u_k: float = SkywatchItemCatalogScript.get_item_unit_kg(ik)
			manifest_parts.append("%s ×%.0f (%.0f kg / %.0f L)" % [str(GOOD_LABELS.get(ik, ik.capitalize())), qv, qv * u_k, qv * u_l])
	var manifest_s: String = ", ".join(manifest_parts) if not manifest_parts.is_empty() else "Empty Container"
	var lim_s: String = "Volume-Bound" if (used_m3 / cap_m3) >= (used_kg / cap_kg) else "Mass-Bound"

	return {
		"kind": "object",
		"sim_storage_idx": st_idx,
		"id": str(entry["id"]),
		"badge": "STORAGE CONTAINER",
		"name": str(entry["name"]),
		"subtitle": "%s (×%d Bay) · %s" % [c_lbl, int(entry["bay_count"]), pname],
		"properties": [
			["Contents", manifest_s],
			["Volume Budget", "%.2f / %.2f m³ (%.0f L)" % [used_m3, cap_m3, used_m3 * 1000.0]],
			["Mass Budget", "%.1f / %.0f kg (+%.0f kg tare)" % [used_kg, cap_kg, float(entry["tare_kg"])]],
			["Bulk Density", "%.0f kg/m³ (%s)" % [float(mv["mean_density_kg_m3"]), lim_s]],
			["Visibility", "Open / Inspected (3D Props Shown)" if (_selected_storage_idx == st_idx or bool(entry["always_open"])) else "Sealed Container (Props Stowed)"],
		],
		"bars": [
			{"label": "Volume m³", "cur": roundf(used_m3 * 100.0), "max": roundf(cap_m3 * 100.0), "color": Color(0.32, 0.74, 0.90)},
			{"label": "Mass kg", "cur": roundf(used_kg), "max": roundf(cap_kg), "color": Color(0.90, 0.68, 0.26)},
		],
	}


func _format_cart_status_data(cart_idx: int) -> Dictionary:
	if cart_idx < 0 or cart_idx >= carts.size():
		return {}
	var ct: Dictionary = carts[cart_idx]
	var src_nm: String = str((places[str(ct["src_id"])] as Dictionary)["name"]) if places.has(str(ct["src_id"])) else str(ct["src_id"])
	var dst_nm: String = str((places[str(ct["dst_id"])] as Dictionary)["name"]) if places.has(str(ct["dst_id"])) else str(ct["dst_id"])
	var cg: String = str(ct["good"])
	var cq: float = float(ct["qty"])
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume({cg: cq} if cg != "" and cq > 0.0 else {})
	return {
		"kind": "object",
		"sim_cart_idx": cart_idx,
		"id": str(ct["id"]),
		"badge": "HAULING CART",
		"name": str(ct["name"]),
		"subtitle": "%s · %s" % [str(ct.get("proto_label", "Timber Cart")), str(ct["state"]).to_upper()],
		"properties": [
			["Drover", "%s (%s · %s)" % [str(ct.get("drover_role", "Cart Drover")), str(ct.get("drover_people", "northern_pass_caravaneers")), str(ct.get("drover_tier", "cempu_yak_teamster"))]],
			["State", "Hauling Cargo" if str(ct["state"]) == "to_dropoff" else ("En Route to Pickup" if str(ct["state"]) == "to_pickup" else "Parked at Depot")],
			["Origin", src_nm],
			["Destination", dst_nm],
			["Cargo", "%s (%.1f u · %.0f kg · %.0f L)" % [str(GOOD_LABELS.get(cg, "Empty Bed")), cq, float(mv["mass_kg"]), float(mv["vol_liters"])]],
			["Density", "%.0f kg/m³" % float(mv["mean_density_kg_m3"]) if cq > 0.0 else "—"],
		],
		"bars": [
			{"label": "Mass kg", "cur": roundf(float(mv["mass_kg"])), "max": CART_CAP_KG, "color": Color(0.88, 0.70, 0.28)},
			{"label": "Vol L", "cur": roundf(float(mv["vol_liters"])), "max": CART_CAP_M3 * 1000.0, "color": Color(0.34, 0.76, 0.88)},
		],
	}


func _format_caravan_status_data(cv_idx: int) -> Dictionary:
	if cv_idx < 0 or cv_idx >= caravans.size():
		return {}
	var cv: Dictionary = caravans[cv_idx]
	var cg: String = str(cv["good"])
	var cq: float = float(cv["qty"])
	var mv: Dictionary = SkywatchItemCatalogScript.calc_stock_mass_and_volume({cg: cq})
	var depot_nm: String = str((places[str(cv["depot_id"])] as Dictionary)["name"]) if places.has(str(cv["depot_id"])) else str(cv["depot_id"])
	return {
		"kind": "object",
		"sim_caravan_idx": cv_idx,
		"id": str(cv["id"]),
		"badge": "TRADE CARAVAN",
		"name": str(cv["name"]),
		"subtitle": "3-Vehicle Convoy · %s" % str(cv["state"]).to_upper(),
		"properties": [
			["Convoy State", str(cv["state"]).capitalize()],
			["Depot", depot_nm],
			["Lead Cargo", "%s (%.0f u · %.0f kg · %.2f m³)" % [str(GOOD_LABELS.get(cg, cg)), cq, float(mv["mass_kg"]), float(mv["vol_m3"])]],
			["Vehicles", str(cv.get("unit_labels", "Camel Cart, Supply Wagon, Hawdaj"))],
			["Escorts", str(cv.get("escort_labels", "Northern Pass Caravaneers & Sasquatch"))],
		],
		"bars": [
			{"label": "Mass kg", "cur": roundf(float(mv["mass_kg"])), "max": CARAVAN_CAP_KG, "color": Color(0.30, 0.74, 0.86)},
			{"label": "Vol L", "cur": roundf(float(mv["vol_liters"])), "max": CARAVAN_CAP_M3 * 1000.0, "color": Color(0.88, 0.68, 0.28)},
		],
	}


func _format_place_status_data(pid: String, _base_pick: Dictionary = {}) -> Dictionary:
	var pl: Dictionary = places[pid] as Dictionary
	var present: int = 0
	for ci_p: int in range(citizens.size()):
		if str(citizens[ci_p]["place_id"]) == pid and not bool(citizens[ci_p]["moving"]):
			present += 1
	var u: Dictionary = get_place_storage_usage(pid)
	var props_p: Array = [
		["Building Type", "%s%s" % [str(pl["kind"]).capitalize(), " (Mesa Basement)" if bool(pl.get("subterranean", false)) else ""]],
		["Citizens Here", "%d present now (%d workers)" % [present, (pl["workers"] as Array).size()]],
		["Storage Vol", "%.2f / %.2f m³ (%.0f%% · %d bays)" % [float(u["used_m3"]), float(u["cap_m3"]), float(u["fill_pct_vol"]), (pl["container_indices"] as Array).size()]],
		["Storage Mass", "%.0f / %.0f kg (%.0f kg/m³ · %s)" % [float(u["used_kg"]), float(u["cap_kg"]), float(u["mean_density_kg_m3"]), str(u["limiting"])]],
	]
	if int(pl["beds"]) > 0:
		props_p.append(["Housing", "%d / %d beds (%s)" % [(pl["residents"] as Array).size(), int(pl["beds"]), "Mess Hall" if bool(pl["mess"]) else ("Pantry %.1fd" % _household_food_days(pid))]])
	var bars_p: Array = [
		{"label": "Vol m³", "cur": roundf(float(u["used_m3"]) * 10.0), "max": maxf(1.0, roundf(float(u["cap_m3"]) * 10.0)), "color": Color(0.34, 0.76, 0.90)},
		{"label": "Mass kg", "cur": roundf(float(u["used_kg"])), "max": maxf(10.0, roundf(float(u["cap_kg"]))), "color": Color(0.88, 0.68, 0.28)},
	]
	var stk_p: Dictionary = pl["stock"] as Dictionary
	for gk_p: String in ALL_GOODS:
		var qv: float = float(stk_p.get(gk_p, 0.0))
		if qv >= 1.0 and bars_p.size() < 4:
			bars_p.append({"label": str(GOOD_LABELS.get(gk_p, gk_p)).split(" ")[-1], "cur": qv, "max": maxf(40.0, qv * 1.4), "color": Color(0.46, 0.78, 0.44)})
	return {
		"kind": "object",
		"place_id": pid,
		"id": pid,
		"badge": str(pl["kind"]).to_upper(),
		"name": str(pl["name"]),
		"subtitle": "Skywatch Sim Building · %s" % pid,
		"properties": props_p,
		"bars": bars_p,
	}


func format_citizen_inspector_card(cit_idx: int) -> Dictionary:
	if cit_idx < 0 or cit_idx >= citizens.size():
		return {}
	var c: Dictionary = citizens[cit_idx]
	var needs: Dictionary = c["needs"] as Dictionary
	var pname: String = str((places[str(c["place_id"])] as Dictionary)["name"]) if places.has(str(c["place_id"])) else str(c["place_id"])
	var hname: String = str((places[str(c["home_id"])] as Dictionary)["name"]) if places.has(str(c["home_id"])) else str(c["home_id"])
	var wname: String = str((places[str(c["work_id"])] as Dictionary)["name"]) if places.has(str(c["work_id"])) else "Household Dependant"
	var eta_m: float = maxf(0.0, float(c["travel_end_min"]) - sim_minute) if bool(c["moving"]) else maxf(0.0, float(c["task_end_min"]) - sim_minute)
	var state_s: String = ("Walking -> %s (%s, %.1f min)" % [pname, str(c["act"]), eta_m]) if bool(c["moving"]) else ("%s @ %s (%.1f min left)" % [str(c["act"]), pname, eta_m])
	var fdays: float = _household_food_days(str(c["home_id"]))

	var lines := PackedStringArray()
	lines.append("Role:      %s (%s · shift: %s · %.1f Talents)" % [str(c["role"]), str(c["people"]).capitalize(), str(c["shift"]), float(c.get("wallet_talents", 0.0))])
	lines.append("Home:      %s (Pantry: %.1f days)" % [hname, fdays])
	lines.append("Workplace: %s" % wname)
	lines.append("Activity:  %s" % state_s)
	lines.append("Mood:      %s (Happiness %.0f/100 · Work Eff %d%% · Loyalty %d%%)" % [
		str(c["mood"]).to_upper(), float(c["happiness"]), int(round(float(c["eff"]) * 100.0)), int(round(float(c["loyalty"]) * 100.0))
	])
	lines.append("Needs (0=full, 100=urgent): Eat %.0f | Drink %.0f | Sleep %.0f | Soc %.0f | Relax %.0f | Pray %.0f | Mat %.0f" % [
		float(needs["eat"]), float(needs["drink"]), float(needs["sleep"]),
		float(needs["socialize"]), float(needs["relax"]), float(needs["contemplate"]), float(needs["material"])
	])
	lines.append("Gear:      Tunic wear %d%% · Tool: %s (wear %d%%)%s" % [
		int(round(float(c["clothes_wear"]) * 100.0)),
		str(c["tool_name"]),
		int(round(float(c["tool_wear"]) * 100.0)),
		(" · Carrying " + str(c["carrying_good"])) if str(c["carrying_good"]) != "" else "",
	])
	return {
		"hit": true,
		"title": "CITIZEN — %s (%s)" % [str(c["name"]), str(c["id"])],
		"tooltip": "%s · %s [%s]" % [str(c["name"]), str(c["role"]), str(c["act"])],
		"body": "\n".join(lines),
	}


func enrich_inspect_pick(base_pick: Dictionary) -> Dictionary:
	if not bool(base_pick.get("hit", false)):
		return base_pick

	var mmi_obj: Object = base_pick.get("mmi", null)
	if mmi_obj == citizens_mmi:
		var inst_i: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if inst_i >= 0 and inst_i < _mmi_to_citizen_idx.size():
			return format_citizen_inspector_card(_mmi_to_citizen_idx[inst_i])
	elif mmi_obj == carts_mmi:
		var c_inst: int = int(base_pick.get("instance", base_pick.get("idx", -1)))
		if c_inst >= 0 and c_inst < _mmi_to_cart_idx.size():
			var code: int = _mmi_to_cart_idx[c_inst]
			if code < 100 and code < carts.size():
				var ct: Dictionary = carts[code]
				return {
					"hit": true,
					"title": "SIM CART — %s" % str(ct["name"]),
					"tooltip": "%s (%s)" % [str(ct["name"]), str(ct["state"])],
					"body": "State: %s\nRoute: %s -> %s\nCargo: %s (%.1f units)" % [
						str(ct["state"]), str(ct["src_id"]), str(ct["dst_id"]),
						GOOD_LABELS.get(str(ct["good"]), "Empty"), float(ct["qty"])
					],
				}
			elif code >= 100 and (code - 100) < caravans.size():
				var cv: Dictionary = caravans[code - 100]
				return {
					"hit": true,
					"title": "TRADE CARAVAN — %s" % str(cv["name"]),
					"tooltip": "%s (%s)" % [str(cv["name"]), str(cv["state"])],
					"body": "State: %s\nCargo: %s (%.0f units)\nDepot: %s" % [
						str(cv["state"]), GOOD_LABELS.get(str(cv["good"]), str(cv["good"])), float(cv["qty"]), str(cv["depot_id"])
					],
				}

	var rec: Dictionary = base_pick.get("record", {}) as Dictionary if base_pick.get("record") is Dictionary else {}
	if rec.has("sim_citizen_idx"):
		return format_citizen_inspector_card(int(rec["sim_citizen_idx"]))
	if rec.has("sim_storage_idx"):
		var sd_st: Dictionary = _format_storage_status_data(int(rec["sim_storage_idx"]))
		var body_st := PackedStringArray()
		for pr_row: Array in (sd_st.get("properties", []) as Array):
			body_st.append("%s: %s" % [str(pr_row[0]), str(pr_row[1])])
		return {
			"hit": true,
			"title": "STORAGE — %s" % str(sd_st.get("name", "")),
			"tooltip": "%s · %s" % [str(sd_st.get("name", "")), str(sd_st.get("subtitle", ""))],
			"body": "\n".join(body_st),
		}
	if rec.has("sim_cart_idx"):
		var ci_c: int = int(rec["sim_cart_idx"])
		if ci_c >= 0 and ci_c < carts.size():
			var ct2: Dictionary = carts[ci_c]
			return {
				"hit": true,
				"title": "SIM CART — %s (%s)" % [str(ct2["name"]), str(ct2.get("proto_label", ""))],
				"tooltip": "%s (%s)" % [str(ct2["name"]), str(ct2["state"])],
				"body": "Model: %s\nState: %s\nRoute: %s -> %s\nCargo: %s (%.1f units)" % [
					str(ct2.get("proto_key", "")), str(ct2["state"]), str(ct2["src_id"]), str(ct2["dst_id"]),
					GOOD_LABELS.get(str(ct2["good"]), "Empty"), float(ct2["qty"])
				],
			}
	if rec.has("sim_caravan_idx"):
		var vi_c: int = int(rec["sim_caravan_idx"])
		if vi_c >= 0 and vi_c < caravans.size():
			var cv2: Dictionary = caravans[vi_c]
			return {
				"hit": true,
				"title": "TRADE CARAVAN — %s" % str(cv2["name"]),
				"tooltip": "%s (%s)" % [str(cv2["name"]), str(cv2["state"])],
				"body": "Vehicles: %s\nState: %s\nCargo: %s (%.0f units)\nDepot: %s" % [
					str(cv2.get("unit_labels", "")), str(cv2["state"]), GOOD_LABELS.get(str(cv2["good"]), str(cv2["good"])), float(cv2["qty"]), str(cv2["depot_id"])
				],
			}

	var pid_check: String = str(rec.get("id", base_pick.get("id", "")))
	if pid_check != "" and places.has(pid_check):
		var pl: Dictionary = places[pid_check] as Dictionary
		var u_pl: Dictionary = get_place_storage_usage(pid_check)
		var present: int = 0
		for ci_p: int in range(citizens.size()):
			if str(citizens[ci_p]["place_id"]) == pid_check and not bool(citizens[ci_p]["moving"]):
				present += 1
		var st_parts := PackedStringArray()
		var stk_p: Dictionary = pl["stock"] as Dictionary
		for gk_p: String in ALL_GOODS:
			var qv: float = float(stk_p.get(gk_p, 0.0))
			if qv >= 0.5:
				st_parts.append("%s:%.0f" % [gk_p, qv])
		var sim_note: String = "\n--- SIM & STORAGE BUDGET ---\nKind: %s | Residents: %d/%d | Workers: %d | Present: %d\nStorage: %.2f / %.2f m³ | %.0f / %.0f kg (%s)" % [
			str(pl["kind"]), (pl["residents"] as Array).size(), int(pl["beds"]), (pl["workers"] as Array).size(), present,
			float(u_pl["used_m3"]), float(u_pl["cap_m3"]), float(u_pl["used_kg"]), float(u_pl["cap_kg"]), str(u_pl["limiting"])
		]
		if not st_parts.is_empty():
			sim_note += "\nStocks: " + ", ".join(st_parts)
		var out_d: Dictionary = base_pick.duplicate()
		out_d["body"] = str(base_pick.get("body", "")) + sim_note
		return out_d

	return base_pick


func format_sim_hud_text(day_val: float, hour_val: float) -> String:
	var wday: int = posmod(int(floorf(day_val)), 7)
	var by_act: Dictionary = metrics.get("by_activity", {}) as Dictionary
	var stks: Dictionary = get_warehouse_stocks()
	var lrep: Dictionary = get_ledger_report()
	var srep: Dictionary = get_city_storage_budget_report()
	var active_carts: int = 0
	for ct: Dictionary in carts:
		if bool(ct["moving"]):
			active_carts += 1
	var vis_cv: int = 0
	for cv: Dictionary in caravans:
		if bool(cv["visible"]):
			vis_cv += 1

	var lines := PackedStringArray()
	lines.append("SKYWATCH SUBSIDIZED ECONOMY & SIM LAYER  ·  %s  %02d:%02d" % [WEEKDAYS[wday], int(floorf(hour_val)), int(floorf(fposmod(hour_val, 1.0) * 60.0))])
	lines.append("Pop: %d (%d Workers · %d Dependants · 0 Homeless) | Pilgrims: %d | Embodied: %d (%d Rigged + %d MMI)" % [
		int(metrics["population"]), int(metrics["workers"]), int(metrics["dependants"]),
		int(metrics["active_pilgrims"]), int(metrics["active_outdoor"]), int(metrics["embodied_rigged"]), int(metrics["embodied_multimesh"])
	])
	lines.append("Treasury: %.0f Talents (Subsidy +%.0f T) | Hauling Carts: %d/%d | Porter Hauls: %d | Convoys: %d" % [
		float(money["treasury_talents"]), float(money["subsidy_received"]),
		active_carts, carts.size(), int(metrics["porter_hauls"]), vis_cv
	])
	lines.append("Storage Budget: %.1f / %.1f m³ (%.1f t / %.1f t · %d 3D Bays · Mesa Basement %.1f/%.1f m³) | Ledger Res: %.4f" % [
		float(srep["used_m3"]), float(srep["cap_m3"]), float(srep["used_kg"]) * 0.001, float(srep["cap_kg"]) * 0.001,
		int(srep["containers_count"]), float(srep["mesa_basement_used_m3"]), float(srep["mesa_basement_cap_m3"]),
		float(lrep["max_abs_residual"])
	])
	lines.append("Now: Work %d · Walk %d · Eat %d · Drink %d · Shop %d · Social/Relax %d · Pray %d · Sleep %d" % [
		int(by_act.get("WORK", 0)), int(by_act.get("WALK", 0)), int(by_act.get("EAT", 0)), int(by_act.get("DRINK", 0)),
		int(by_act.get("BUY", 0)), int(by_act.get("SOCIALIZE", 0)) + int(by_act.get("RELAX", 0)),
		int(by_act.get("CONTEMPLATE", 0)), int(by_act.get("SLEEP", 0))
	])
	lines.append("--- ROYAL SUBSIDY, IMPORTED PRECISION REAGENTS & EXPORT STOCKS ---")
	lines.append("Food:   Rice %.0f · Frostoat %.0f · Flour %.0f · Flatbread %.0f · Snowpotato %.0f · Apricot %.0f · Chai %.0f" % [
		float(stks["rice"]), float(stks["frostoat"]), float(stks["flour"]), float(stks["flatbread"]),
		float(stks["snowpotato"]), float(stks["apricot"]), float(stks["spiced_chai"])
	])
	lines.append("Import: Lens Blanks %.0f · Roketstad Gears %.0f · Fine Tools %.0f · Bronze %.0f · Folio %.0f · Qiviut %.0f · Salvage %.0f" % [
		float(stks["lens_blanks"]), float(stks["precision_parts"]), float(stks["fine_tools"]),
		float(stks["bronze_ingots"]), float(stks["palm_paper"]), float(stks["qiviut_wool"]), float(stks["ancient_salvage"])
	])
	lines.append("Export: Brass Optics %.0f · Star Almanacs %.0f · Cloth %.0f · Poultice %.0f · Salt %.0f · Tea %.0f · Charcoal %.0f" % [
		float(stks["brass_optics"]), float(stks["almanacs"]), float(stks["cloth"]),
		float(stks["poultice"]), float(stks["salt"]), float(stks["tea_leaves"]), float(stks["charcoal_fuel"])
	])
	return "\n".join(lines)


func get_minimap_crowd_points(max_pts: int = 120) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var step_c: int = maxi(1, int(citizens.size() / maxi(1, max_pts)))
	for i: int in range(0, citizens.size(), step_c):
		var c: Dictionary = citizens[i]
		if not bool(c["hidden"]):
			var p: Vector3 = c["pos"] as Vector3
			out.append(Vector2(p.x, p.z))
	return out


# ===========================================================================
# 8. PROCEDURAL MULTIMESH GEOMETRY FOR FAR CITIZENS & HAULING CARTS
# ===========================================================================

static func _append_box_to_st(st: SurfaceTool, center: Vector3, sz: Vector3, col: Color) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var arr: Array = bm.surface_get_arrays(0)
	var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var ii: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for idx: int in ii:
		st.set_normal(nn[idx])
		st.set_color(col)
		st.add_vertex(vv[idx] + center)


static func _build_embodied_citizen_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box_to_st(st, Vector3(-0.11, 0.38, 0.0), Vector3(0.14, 0.76, 0.16), Color(0.32, 0.28, 0.25))
	_append_box_to_st(st, Vector3(0.11, 0.38, 0.0), Vector3(0.14, 0.76, 0.16), Color(0.32, 0.28, 0.25))
	_append_box_to_st(st, Vector3(0.0, 0.72, 0.0), Vector3(0.42, 0.44, 0.28), Color(0.92, 0.92, 0.92))
	_append_box_to_st(st, Vector3(0.0, 1.14, 0.0), Vector3(0.44, 0.50, 0.26), Color(1.0, 1.0, 1.0))
	_append_box_to_st(st, Vector3(0.0, 0.92, 0.0), Vector3(0.45, 0.10, 0.28), Color(1.15, 1.05, 0.78))
	_append_box_to_st(st, Vector3(-0.27, 1.08, 0.03), Vector3(0.11, 0.48, 0.13), Color(0.94, 0.94, 0.94))
	_append_box_to_st(st, Vector3(0.27, 1.08, 0.03), Vector3(0.11, 0.48, 0.13), Color(0.94, 0.94, 0.94))
	_append_box_to_st(st, Vector3(0.0, 1.50, 0.02), Vector3(0.21, 0.23, 0.22), Color(0.76, 0.56, 0.42))
	_append_box_to_st(st, Vector3(0.0, 1.63, -0.01), Vector3(0.26, 0.14, 0.27), Color(1.08, 1.04, 0.96))
	return st.commit()


static func _build_hauling_cart_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wood := Color(0.54, 0.38, 0.24)
	var rim := Color(0.32, 0.26, 0.22)
	_append_box_to_st(st, Vector3(0.0, 0.62, -0.35), Vector3(1.18, 0.10, 1.75), wood)
	_append_box_to_st(st, Vector3(-0.56, 0.84, -0.35), Vector3(0.08, 0.36, 1.72), wood)
	_append_box_to_st(st, Vector3(0.56, 0.84, -0.35), Vector3(0.08, 0.36, 1.72), wood)
	_append_box_to_st(st, Vector3(0.0, 0.84, -1.18), Vector3(1.18, 0.36, 0.08), wood)
	_append_box_to_st(st, Vector3(-0.36, 0.72, 0.95), Vector3(0.07, 0.07, 1.15), wood)
	_append_box_to_st(st, Vector3(0.36, 0.72, 0.95), Vector3(0.07, 0.07, 1.15), wood)
	for sx: float in [-0.66, 0.66]:
		for wi: int in range(8):
			var a: float = TAU * float(wi) / 8.0
			var wy: float = 0.46 + sin(a) * 0.42
			var wz: float = -0.35 + cos(a) * 0.42
			_append_box_to_st(st, Vector3(sx, wy, wz), Vector3(0.08, 0.22, 0.22), rim)
		_append_box_to_st(st, Vector3(sx, 0.46, -0.35), Vector3(0.12, 0.18, 0.18), wood)
	_append_box_to_st(st, Vector3(-0.22, 0.96, -0.45), Vector3(0.46, 0.46, 0.68), Color(1.05, 1.0, 0.90))
	_append_box_to_st(st, Vector3(0.24, 0.92, -0.22), Vector3(0.44, 0.38, 0.62), Color(0.98, 0.94, 0.86))
	_append_box_to_st(st, Vector3(0.0, 0.52, 1.35), Vector3(0.34, 0.96, 0.24), Color(0.55, 0.48, 0.40))
	_append_box_to_st(st, Vector3(0.0, 1.16, 1.38), Vector3(0.40, 0.46, 0.24), Color(0.88, 0.82, 0.72))
	_append_box_to_st(st, Vector3(0.0, 1.52, 1.40), Vector3(0.22, 0.24, 0.22), Color(0.76, 0.56, 0.42))
	return st.commit()
