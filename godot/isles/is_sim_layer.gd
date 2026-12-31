extends Node3D
## An isle town's simulation (the isle demo's Kautoa, and Valapo on the same code): Esper's sim
## (esper/es_sim_layer.gd) on Skywatch's rules (the sim-integration skill), for a town of six thousand.
##   places      the page's own places (godot/data/<town>/sim.json, settlements/isle-demo/tools/export-godot-town.js):
##               homes with beds (mats laid in each house's interior box), the trades' workplaces with recipes, the
##               shops and markets, the granaries and warehouses, the quays the sea trade lands at, the fields and
##               orchards, the greens and plazas
##   nav         a graph on the town's streets (laid.ways), every part joined to the whole, routed by A* on a heap
##   citizens    the houses' households (the page's census), each with a home, a bed, a work place, a day off in the
##               week, needs (eat, drink, sleep, social, rest), a purse and a pantry shared with the household
##   economy     goods as masses in drawn containers (bounded by them: godot/krator/CARGO.md), moved only in someone's
##               hands (shoppers, porters, farmers' baskets), a ledger per good that closes (opening + made + imported -
##               exported - consumed - spoiled - stolen = closing), the works governed (krator/sim/town/ktown_govern.gd),
##               the perishables rotting each night (ktown_spoil.gd), the money on KMoney accounts (the treasury, the
##               tills, the households, the ships', the player's), a market the player trades at (ktrade.gd)
##   the week    Longsong's role weeks: every worker of a place with more than one has its day off; the week's market
##               feast (FEAST_DAY) closes the works at three and gathers the town on its greens until nine
##   sea trade   the page's routes (lakatoi, oruwa) to the other town of the polity, kept as an abstract town
##               (ktown_abstract.gd) from its own export: each ship's hold bounded by kg and m3, landing at the quays
##   embodiment  krator/sim_crowd.gd's external pool: the citizens outdoors nearest the viewer drawn rigged, the rest not
##               drawn (no placeholder boxes); what they do where they stand, and what they hold to do it, is
##               data/characters/activities.json's (DOING)
## Built for scale (Kautoa: 5,920 people, 2,156 places): households and places are found by id and by grid, not by a
## walk of every record; the nav graph is joined in a spatial hash; the job plan is indexed.

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const EsperInteriors := preload("res://esper/es_interiors.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const EsGoods := preload("res://esper/es_goods.gd")
const IsInteriors := preload("res://isles/is_interiors.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownAbstract := preload("res://krator/sim/town/ktown_abstract.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KSeats := preload("res://krator/kseats.gd")
const KPlay := preload("res://krator/kplay.gd")
const KRand := preload("res://tests/rand/krand.gd")
const IsSimWards := preload("res://isles/is_sim_wards.gd")
const IsHooks := preload("res://isles/is_hooks.gd")

## THE WALK AT 1x (the owner's rule, 2026-12-12): a figure walks 1.3 m a WORLD second and never zooms. KGamePace sets the
## 1x clock (a game day in DAY_REAL_MIN real minutes: 60, so a game minute is 2.5 s), so a walk is ~3.25 m a game minute
## and a walk across Kautoa an hour or more. The town absorbs that in its schedules, not in the speed: workers take posts
## within COMMUTE_M of home and leave for work early by their walk, those who live far carry a basket meal and eat at work,
## and the split day (home at midday) is kept only by those who live by their work.
static var WALK_MPS: float = KGamePace.TOWN_WALK_MPS                 # the owner's town walk (params.json town.walk_ms)
static var WALK_M_MIN: float = KGamePace.town_m_per_min()             # metres a game minute at the 1x clock
static var PORTER_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS)   # a laden carrier's walk (town.porter_ms)
const COMMUTE_M := 450.0          # the farthest post a worker is given from home
const COMMUTE_ROUTE_M := 900.0    # and the longest walk to it by the streets
const NEAR_M := 150.0             # lives by its work: home at midday, no basket meal
const JOB_M := 320.0              # the farthest a porter goes to pick up a job
const BEAT_M := 320.0             # a porter's beat round its store
const HAUL_M := 300.0             # the farthest a job carries a load (a store farther off is the next quarter's)
const JOB_ROUTE_M := 720.0        # and the longest a porter's walk by the streets to a load or with it (about 170 minutes)
const LEISURE_M := 260.0          # the farthest c walks for company, play or a drink: else it keeps them at home
## THE FARMS (the island's farmland, 0.6 to 2 km past the last house: no townsman walks there at 1x). The fields and orchards
## are worked by the hamlets round them, kept as books (ktown_abstract.gd) as Valapo is; their harvest comes in on the
## farms' buffalo carts (a carrier with a bed of cap_kg), each to its own warehouse in the town, and they take back pots,
## tools and salt. A cart is a ship's round on land (_ship_*: here at its store, out on the road, at the farms).
const FARM_CARTS := 6
const CART := {"key": "buffalo_cart", "cap_kg": 900.0, "cap_m3": 2.2, "crew": 1}
const CART_PORT_MIN := 90.0
const STORE_KEEP := {"rice": 300.0, "taro": 220.0, "coconut": 80.0, "banana": 60.0}
const ERRAND_M := 320.0           # the day's errand: a shop in its own quarter
const FAR_ROUTE_M := 720.0        # a hungry walk for food, by the streets (about 220 minutes at the 1x walk)
const FAR_SHOP_M := 440.0         # the farthest a household walks for its food when its own quarter has none (a long errand, rare)
const FARM_RENT := 0.8            # the share of the farms' takings paid back as rents (the land is the crown's and the nobles')
const LOAD_MIN := 20.0            # a carrier takes its outbound load this long before it leaves
const FOOD_TARGET := 45000.0      # the town's staples (kg) the farms keep it at: about twelve days' eating
const CART_ROAD_MIN := 75.0
const SLICE_MIN := 2.0            # the sim's step, minutes
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 75.0
# the need meters and their fall: KTownNeeds.KEYS and RATE (RECONCILE step 7b)
const DOLE_MIN := 4.0          # the dole handed out at a store's door (no everyday act: its own minutes)
const BEAT_WAIT_MIN := 10.0    # a porter with no load to fetch waits at its store this long, then looks again

## the goods (kg) and their packed densities (kg a m3)
const KG_M3 := {"water": 1000.0, "rice": 750.0, "taro": 650.0, "banana": 450.0, "coconut": 400.0, "fish": 550.0, "meat": 700.0,
	"bread": 300.0, "salt": 1200.0, "kava": 400.0, "fibre": 120.0, "mats": 150.0, "clay": 1500.0, "pots": 400.0, "stone": 1600.0,
	"iron": 2000.0, "tools": 900.0, "hides": 400.0, "leather": 500.0, "cloves": 350.0, "cacao": 550.0, "timber": 600.0}
const GOODS := ["water", "rice", "taro", "banana", "coconut", "fish", "meat", "bread", "salt", "kava", "fibre", "mats", "clay", "pots",
	"stone", "iron", "tools", "hides", "leather", "cloves", "cacao", "timber"]
const FOOD := ["bread", "rice", "taro", "fish", "banana", "coconut", "meat"]   # rice and taro cooked at the household's own hearth
const MEAL := 0.3
## prices in shell-strings a kg (the Kautoan shell money: a string is a tenth of an Izani Talent)
const PRICE := {"water": 0.0, "rice": 0.5, "taro": 0.4, "banana": 0.5, "coconut": 0.4, "fish": 0.9, "meat": 1.6, "bread": 0.8,
	"salt": 0.6, "kava": 4.0, "fibre": 0.6, "mats": 3.0, "clay": 0.1, "pots": 2.5, "stone": 0.2, "iron": 3.0, "tools": 9.0,
	"hides": 1.2, "leather": 3.4, "cloves": 8.0, "cacao": 5.0, "timber": 0.6}
const SPOIL := {"bread": 0.10, "fish": 0.18, "meat": 0.12, "banana": 0.05, "taro": 0.008, "coconut": 0.004, "rice": 0.002, "hides": 0.02}
const GOVERN := {"cover": 3.0, "least": {"bread": 80.0, "fish": 60.0, "rice": 200.0, "taro": 200.0, "mats": 30.0, "pots": 30.0, "tools": 20.0,
	"leather": 20.0, "salt": 40.0, "clay": 60.0}, "min": 0.25, "max": 1.6}
const STORE_GOODS := ["rice", "taro", "coconut", "banana", "salt", "kava", "fibre", "mats", "clay", "pots", "stone", "iron", "tools",
	"hides", "leather", "cloves", "cacao", "fish", "meat", "timber"]
const CARRY_KG := {"adult": 30.0, "elder": 12.0, "child": 8.0}
const KEEP_KG := 40.0
const FOOD_KEEP_KG := 240.0
const BASKET_KG := 10.0
const JOB_KG := 60.0
const SHOP_MARKUP := 1.2
const SHOP_BUYS := {"fish": 0.7, "taro": 0.7, "coconut": 0.7, "salt": 0.7, "mats": 0.7, "pots": 0.7}
const PLAYER_PURSE := 60.0
const PLAYER_STRENGTH := 40.0
const CURRENCY := "shell"
const FEAST_DAY := 5             # the week's market feast: day % 7
const WEEK := 7
const FARM_SHARE := 0.55         # of the adults no post takes, the share who work the fields; the rest keep house
const QUAY_KEEP := {"cloves": 160.0, "cacao": 160.0, "pots": 80.0, "mats": 80.0, "rice": 200.0}   # what the ships take out

## what each place is in the town's life, by the page's place kind (`kind`), a kit key overriding it (KEY_ROLE)
const KIND_ROLE := {
	"market": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 20], "posts": 8, "outdoor": true,
		"shop": ["fish", "taro", "banana", "coconut", "rice", "salt", "mats", "pots", "kava"]},
	"shop": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 20], "posts": 2, "shop": ["rice", "taro", "banana", "coconut", "salt"]},
	"butcher": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [6, 14], "posts": 2, "shop": ["meat"]},
	"bakehouse": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [3, 15], "posts": 6, "shop": ["bread"],
		"recipe": {"in": {"rice": 1.0, "water": 0.5}, "out": {"bread": 1.3}, "per_hour": 28.0}},
	"mill": {"kind": "works", "acts": ["WORK"], "hours": [6, 17], "posts": 2},
	"potter": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 2, "shop": ["pots"],
		"recipe": {"in": {"clay": 1.2, "water": 0.3}, "out": {"pots": 1.0}, "per_hour": 1.5}},
	"smithy": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 3, "recipe": {"in": {"iron": 1.0}, "out": {"tools": 0.6}, "per_hour": 0.6}},
	"weaver": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "posts": 2, "shop": ["mats"],
		"recipe": {"in": {"fibre": 1.0}, "out": {"mats": 0.8}, "per_hour": 1.5}},
	"tannery": {"kind": "works", "acts": ["WORK"], "hours": [5, 15], "posts": 3, "recipe": {"in": {"hides": 1.0, "water": 2.0}, "out": {"leather": 0.8}, "per_hour": 1.0}},
	"workshop": {"kind": "works", "acts": ["WORK"], "hours": [7, 18], "posts": 2},
	"dockyard": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "posts": 10},
	"saltworks": {"kind": "works", "acts": ["WORK"], "hours": [6, 17], "posts": 3, "recipe": {"in": {"water": 5.0}, "out": {"salt": 1.0}, "per_hour": 4.0}},
	"quarry": {"kind": "works", "acts": ["WORK"], "hours": [6, 16], "posts": 4, "recipe": {"in": {}, "out": {"clay": 3.0}, "per_hour": 6.0}},
	"fishdock": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [4, 15], "posts": 8, "shop": ["fish"],
		"recipe": {"in": {}, "out": {"fish": 1.0}, "per_hour": 36.0}},
	"granary": {"kind": "store", "acts": ["WORK"], "hours": [5, 19], "posts": 1, "store": true},
	"warehouse": {"kind": "store", "acts": ["WORK"], "hours": [5, 19], "posts": 4, "store": true},
	"quay": {"kind": "quay", "acts": ["WORK"], "hours": [5, 20], "posts": 6, "store": true},
	"customs": {"kind": "office", "acts": ["WORK"], "hours": [7, 18], "posts": 3},
	"ferry": {"kind": "office", "acts": ["WORK"], "hours": [6, 19], "posts": 2},
	"canoe stop": {"kind": "office", "acts": ["WORK"], "hours": [6, 19], "posts": 1},
	"beacon": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 1},
	"canoeshed": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3},
	"barracks": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 8},
	"watchtower": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3},
	"tavern": {"kind": "tavern", "acts": ["DRINK", "SOCIALIZE", "WORK", "BUY"], "hours": [10, 24], "posts": 4, "shop": ["kava", "bread"]},
	"inn": {"kind": "inn", "acts": ["DRINK", "WORK"], "hours": [0, 24], "posts": 3},
	"pens": {"kind": "pens", "acts": ["WORK"], "hours": [5, 19], "posts": 3, "outdoor": true,
		"recipe": {"in": {"water": 2.0}, "out": {"meat": 3.0, "hides": 0.4}, "per_hour": 2.0}},
	"byre": {"kind": "pens", "acts": ["WORK"], "hours": [5, 19], "posts": 3,
		"recipe": {"in": {"water": 2.0}, "out": {"meat": 3.0, "hides": 0.4}, "per_hour": 2.0}},
	"stable": {"kind": "stable", "acts": ["WORK"], "hours": [5, 20], "posts": 3},
	"rookery": {"kind": "stable", "acts": ["WORK"], "hours": [5, 20], "posts": 2},
	"hall": {"kind": "civic", "acts": ["WORK", "SOCIALIZE"], "hours": [8, 18], "posts": 6},
	"school": {"kind": "civic", "acts": ["WORK"], "hours": [8, 15], "posts": 4},
	"healer": {"kind": "civic", "acts": ["WORK"], "hours": [7, 19], "posts": 2},
	"temple": {"kind": "civic", "acts": ["WORK", "PRAY"], "hours": [6, 20], "posts": 4},
	"shrine": {"kind": "civic", "acts": ["WORK", "PRAY"], "hours": [6, 20], "posts": 1},
	"residence": {"kind": "civic", "acts": ["WORK"], "hours": [7, 19], "posts": 3},
	"square": {"kind": "square", "acts": ["SOCIALIZE", "RELAX", "PLAY", "FEAST", "DRINK"], "hours": [0, 24], "outdoor": true},
	"green": {"kind": "square", "acts": ["SOCIALIZE", "RELAX", "PLAY", "FEAST"], "hours": [0, 24], "outdoor": true},
	"plaza": {"kind": "square", "acts": ["SOCIALIZE", "RELAX", "PLAY", "FEAST", "DRINK"], "hours": [0, 24], "outdoor": true},
	"park": {"kind": "square", "acts": ["SOCIALIZE", "RELAX", "PLAY", "FEAST"], "hours": [0, 24], "outdoor": true},
	"home": {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "DRINK"], "hours": [0, 24]},
	"camp": {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "DRINK"], "hours": [0, 24], "outdoor": true},
}
const KEY_ROLE := {
	"ward-stall": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [5, 22], "posts": 2, "shop": ["fish", "taro", "banana", "coconut", "rice", "salt"]},
	"ie-chandler": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 19], "posts": 2, "shop": ["salt", "mats", "pots", "tools"]},
	"ie-market": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 20], "posts": 8, "outdoor": true,
		"shop": ["fish", "taro", "banana", "coconut", "rice", "salt", "mats", "pots", "kava"]},
	"ip-palace": {"kind": "civic", "acts": ["WORK"], "hours": [6, 20], "posts": 12},
	"vern_governor_palace": {"kind": "civic", "acts": ["WORK"], "hours": [7, 19], "posts": 8},
	"ie-granary-great": {"kind": "store", "acts": ["WORK"], "hours": [5, 19], "posts": 4, "store": true},
}
## a field's crop by the page's key (field:rice), kg a worker-crew hour at its posts
const CROPS := {"field:rice": ["rice", 26.0], "field:taro": ["taro", 30.0], "field:coconut": ["coconut", 22.0], "field:banana": ["banana", 24.0],
	"field:cloves": ["cloves", 3.0], "field:cacao": ["cacao", 3.0]}
const FIELD_POSTS := 12
## the store furniture each kind of place lays (es_goods.gd plan_store), and how many at most
const STORE_PIECES := {
	"store": ["generic_sack", 90], "quay": ["islander_trade_bin", 14], "market": ["generic_sack", 30], "shop": ["generic_storage_jar", 12],
	"works": ["generic_sack", 14], "tavern": ["generic_storage_jar", 8], "pens": ["islander_trade_hayrack", 6],
	"ward-stall": ["generic_sack", 30],   # (by key: a ward's corner stall under a house, sacks of its quarter's food)
}
## who the town's figures are (core/charactermodels peoples: the Islanders' tiers), by role
const LOOKS := [["islanders", "kau_fisher_diver"], ["islanders", "kau_salt_weaver"], ["islanders", "kau_shell_factor"], ["islanders", "west_rumah_planter"],
	["islanders", "kau_valapo_smith"], ["islanders", "kau_tebutebu_guard"], ["islanders", "kau_marapu_noble"], ["islanders", "west_master_carver"]]
const POOL_TOWN := 50             # the grown bodies, and
const POOL_KIDS := 20             # as many boys' and as many girls': these towns are full of children, out at play by day
const DRAWN := 62                 # no more of them all at once
const KID_AGES := [8.0, 5.0, 11.0, 6.5, 9.5, 4.0]      # years: how big each child's body is
const PLAY_R := 16.0              # m from a green's middle its children run at the most
const FAR_MESH_M := 22.0
const SEAT_FOR := {"EAT": "eat", "DRINK": "drink", "SOCIALIZE": "social", "RELAX": "relax"}
const HAND_ACTS := ["FETCH", "DELIVER", "STOW", "BUY", "DOLE"]
## the hulls of the page's routes: what each holds (kg, m3; a lakatoi's twin hulls and deck, an oruwa's one), its berth
const HULLS := {"lakatoi": {"key": "islanderLakatoi", "cap_kg": 5000.0, "cap_m3": 10.0, "crew": 8},
	"oruwa": {"key": "islanderOruwa", "cap_kg": 1400.0, "cap_m3": 3.0, "crew": 3}}
const SAIL_MIN := 660.0          # Kautoa to Valapo, some 120 km on the trade wind
const PORT_MIN := 1080.0         # at the quay

signal trade_requested(pid: String)

var town_id := "kautoa"
var laid: Dictionary = {}
var simdata: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null
var harbour: RefCounted = null
var seats: RefCounted = null
var treasury := "treasury:kautoa"

var places := {}
var place_ids: Array = []
var lots_by_id := {}
var households: Array = []
var hh_by_id := {}
var citizens: Array = []
var ships: Array = []            # the sea trade's hulls (the audit reads them as carriers)
## what the Esper host's panel and minimap read (esper/es_host.gd): the isle has no land caravans, no raiders and no heat model
## of its own; its air is the Ring Sea's (warm and even), and its trade is the ships (format_sim_hud says so)
var caravans: Array = []
var band := {}
var raid := {}
var raids: Array = []
var climate: RefCounted = null
var partner: RefCounted = null   # the polity's other town, kept as books (ktown_abstract.gd)
var farms: RefCounted = null     # the farmland's hamlets, kept as books
var partner_id := ""
var ledger := {}
var short := {}
var money := {"opening": 0.0}
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "work_hours": 0.0,
	"produced": 0.0, "outdoor": 0, "rigged": 0, "embodied_hidden": 0, "ship_arrivals": 0, "ship_departures": 0, "ship_trades": 0,
	"voyages_landed": 0, "feast_days": 0, "days_off": 0}
var clock_min := 0.0
var hooks: RefCounted = null      # the quest hooks (isles/is_hooks.gd): states the sim reaches, a notice while each holds
var seed := 20261212
var _last_hour_bucket := -1
var _last_day_bucket := -1
var _acc_embody := 0.0
var _slot_to_cit := {}
var _pool_groups := {}                # slot -> "grown", or a child's "child/<body>" (_body_for)
var play: RefCounted = KPlay.new()        # the drawn children running about where they play
var _grounds := {}                        # place id -> where they can (_playground)
var _runner: PhysicsShapeQueryParameters3D = null
var _mps := 0.5
var time_moves := true

var kmoney: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var govern_enabled := true
var spoil_enabled := true
var player_inv: RefCounted = null
var _shop := {}
var book := KTownCarry.book()    # the order book (KTownCarry, RECONCILE step 6): the loads to move, one want each
var jobs: Array:                  # (the book's wants in posting order, as the audits read them)
	get:
		return KTownCarry.wants(book)
## (what the book has promised out of a place and has on its way into it are KTownCarry.promised_from and coming_into,
## read by the book's own "place|good" index: RECONCILE step 7c item 12; every want goes on through KTownCarry.want)
var places_reg = KTownPlaces.new(places, place_ids)   # the places' slots and the town's stand grid (ktown_places, step 5)
var _work_places: Array = []
var _store_ids: Array = []
var _food_shop_ids: Array = []
var _holder_ids: Array = []      # places that hold goods (containers laid)
var _sq_lot_cells := {}
var _sq_trees_checked := false


# ================================================================================================================ setup
func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	gmeta = ground.get("meta")
	crowd = p_crowd
	var tid: Variant = town.get("town_id")
	if tid != null and str(tid) != "":
		town_id = str(tid)
	treasury = "treasury:" + town_id
	var dd: String = str(town.get("data_dir"))
	var sj: Variant = JSON.parse_string(FileAccess.get_file_as_string(dd.path_join("sim.json")))
	simdata = sj if sj is Dictionary else {}
	if str(town.get("plan_kind")) == "wards":
		# the ward plan (isles/is_wards.gd): the page's places turned onto its compounds, plots and natara
		var ws: Dictionary = IsSimWards.adapt(simdata, laid, town.get("js_lot_ids"))
		for k: String in ws.keys():
			metrics["wards_" + k] = ws[k]
	_add_venue_places()
	var t := Time.get_ticks_msec()
	_build_nav()
	metrics["ms_nav"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_register_places()
	_seal_venue_stores()
	_index_places()
	_lay_containers()
	_open_accounts()
	_populate()
	_seed_stocks()
	_setup_partner()
	reset_ledger()
	metrics["ms_people"] = Time.get_ticks_msec() - t
	_configure_pool()
	clock_min = day * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	t = Time.get_ticks_msec()
	for c_v: Variant in citizens:
		# the town as it stands at the hour it is entered: each at the task it chose, not all setting out from home at once
		_choose_task(c_v as Dictionary)
		_arrive_now(c_v as Dictionary)
		var cw: Dictionary = c_v
		if str(cw["work"]) != "" and (str(cw["role"]) == "porter" or float(cw.get("commute", 0.0)) > NEAR_M) and str(cw["place"]) != str(cw["home"]):
			_pack_meal(cw, _hh(cw), true)  # (out at work as the town is entered: the basket it left with this morning)
	metrics["ms_warm"] = Time.get_ticks_msec() - t
	_setup_ships()
	_setup_farms()
	_plan_jobs()
	metrics["population"] = citizens.size()
	if str(town.get("plan_kind")) == "wards":
		hooks = IsHooks.new()
		hooks.call("setup", self)
	if not _sq_trees_checked:
		set_process(true)


## the systemic venues' lots (isles/is_town.gd VENUES) as places in the page's record shape, of the page's own kinds
## (KIND_ROLE: residence, hall, temple, warehouse), each staffed and none slept in; its door on the footprint's front edge
var venue_place_ids: Array = []

func _add_venue_places() -> void:
	venue_place_ids.clear()
	var places_arr: Array = simdata.get("places", [])
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if str(L.get("venue", "")) == "" or not KIND_ROLE.has(str(L.get("kind", ""))):
			continue
		var ry: float = float(L.get("ry", 0.0))
		var r: float = float(L["d"]) * 0.5 + 0.6
		var y: float = float(L.get("y", 0.0)) if L.get("y") != null else 0.0
		var pid := "%s.%s" % [town_id, str(L["id"]).get_slice(".", 2)]
		places_arr.append({"id": pid, "name": str(L.get("name", "")), "kind": str(L["kind"]),
			"x": float(L["x"]), "z": float(L["z"]), "y": y, "ry": ry,
			"door": {"x": snappedf(float(L["x"]) + sin(ry) * r, 0.01), "z": snappedf(float(L["z"]) + cos(ry) * r, 0.01), "y": y},
			"activities": {"WORK": 8}, "indoor": true, "people": 0, "cls": "civic", "rentBeds": 0, "layer": "pedestrian", "wander": 0,
			"tags": {"key": str(L["key"]), "lot": str(L["id"]), "cls": "civic", "district": "venue", "role": str(L.get("role", "")), "venue": str(L["venue"])}})
		venue_place_ids.append(pid)
	simdata["places"] = places_arr
	metrics["venue_places"] = venue_place_ids.size()


## the venues' stores (Valapo's bonded warehouse, Kautoa's cove cellar) hold their goods under seal, as the old arsenal does
## (isles/is_hooks.gd): on the books and staffed, but no porter draws from or fills them, no farm cart docks at them and
## the town's opening food is not laid in them. As open stores they joined the town's goods network: Valapo's bonded
## warehouse, the largest store, took the farm carts and the surplus, and two porters walked 1.5 km for loads (C6a).
## They open empty (_seed_stocks)
func _seal_venue_stores() -> void:
	for pid: Variant in venue_place_ids:
		var p: Dictionary = places.get(str(pid), {})
		if not p.is_empty() and bool(p["store"]):
			p["sealed"] = true
			p["bonded"] = true


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


# ================================================================================================================ navigation
## the walk graph on the town's streets (krator/sim/town/ktown_walk.gd, RECONCILE.md step 5): a node every 12 m along the
## plan's ways (merged within 3 m), the near nodes joined where the line clears the houses, every piece joined to the
## largest; routed by AStar3D (every edge its own length), routes cached by the pair of nodes
const NAV_GRID_M := 40.0
const LINK_M := 9.0             # street nodes this near are joined (crossings, a lane meeting a street)
const LANE_M := 30.0             # nodes this near are joined where the line between them clears every house (a lane, a yard gap)
const ENTRY_M := 45.0            # a walk joins the streets at a node this near
const DIRECT_M := 45.0           # a door this near is walked to straight, across the open ground
var walk = KTownWalk.new(NAV_GRID_M, true)


static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


## a node's place on the flat
func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


func _nav_line(pts: Array, step: float, closed: bool) -> void:
	var P: Array = []
	for q: Variant in pts:
		P.append(Vector3(float((q as Array)[0]), 0.0, float((q as Array)[1])))
	if closed and P.size() > 2:
		P.append(P[0])
	walk.add_line(P, step, 3.0)


func _build_nav() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		_nav_line(w["pts"], 12.0, bool(w.get("closed", false)))
	# where two streets cross or run into one another without a shared node (the plan's ways are separate lines), the
	# nodes within LINK_M of each other are joined: without it a walk to a door 150 m off went 600 m round
	var linked := 0
	_index_lot_rects()
	for i2 in range(walk.size()):
		var p2 := nav_pt(i2)
		var have := {}
		for e: Array in walk.adj[i2]:
			have[int(e[0])] = true
		for j: int in walk.around(walk.pos[i2], LANE_M):
			if j <= i2 or have.has(j):
				continue
			var pj := nav_pt(j)
			var dj: float = p2.distance_to(pj)
			if dj < LINK_M or (dj < LANE_M and _seg_clear(p2, pj)):
				walk.link(i2, j)
				have[j] = true
				linked += 1
	metrics["nav_links"] = linked
	# every part of the graph joined to the largest: each smaller part by its nearest pair of nodes (a footpath across
	# where the plan's streets do not meet: a spur's end, a lane cut by the wall). The largest's nodes are tagged "main"
	# so the nearest search finds only them; a part joined becomes the largest's
	var comp: PackedInt32Array = walk.pieces()
	var main: int = KTownWalk.main_piece(comp)
	var parts := {}
	for i in range(comp.size()):
		if not parts.has(comp[i]):
			parts[comp[i]] = []
		(parts[comp[i]] as Array).append(i)
		walk.set_tag(i, "main" if comp[i] == main else "")
	var bridges := 0
	var bridge_m := 0.0
	var order: Array = parts.keys()
	order.sort()
	for pi: int in order:
		if pi == main:
			continue
		var best_a := -1
		var best_b := -1
		var bd := INF
		for a: int in parts[pi]:
			var j: int = walk.nearest(walk.pos[a], ["main"])
			if j >= 0:
				var d: float = nav_pt(a).distance_squared_to(nav_pt(j))
				if d < bd:
					bd = d
					best_a = a
					best_b = j
		if best_a >= 0:
			walk.link(best_a, best_b)
			for m: int in parts[pi]:
				walk.set_tag(m, "main")
			bridges += 1
			bridge_m = maxf(bridge_m, sqrt(bd))
	for i in range(walk.size()):
		walk.set_tag(i, "")
	walk.clear_cache()
	metrics["nav_nodes"] = walk.size()
	metrics["nav_parts"] = parts.size()
	metrics["nav_bridges"] = bridges
	metrics["nav_longest_bridge_m"] = snappedf(bridge_m, 0.1)


var _lot_rects := {}              # 40 m cells -> [centre, ry, half-w, half-d] of the houses (a walk's line must clear them)


func _index_lot_rects() -> void:
	_lot_rects = {}
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var c := Vector2(float(L["x"]), float(L["z"]))
		var hw: float = float(L.get("w", 8.0)) * 0.45
		var hd: float = float(L.get("d", 8.0)) * 0.45
		var rr: float = sqrt(hw * hw + hd * hd)
		var rec := [c, float(L.get("ry", 0.0)), hw, hd]
		for cx in range(int(floor((c.x - rr) / NAV_GRID_M)), int(floor((c.x + rr) / NAV_GRID_M)) + 1):
			for cz in range(int(floor((c.y - rr) / NAV_GRID_M)), int(floor((c.y + rr) / NAV_GRID_M)) + 1):
				var k := Vector2i(cx, cz)
				if not _lot_rects.has(k):
					_lot_rects[k] = []
				(_lot_rects[k] as Array).append(rec)


## does the line a-b clear every house (each lot's rectangle, a little inside its plot)?
func _seg_clear(a: Vector2, b: Vector2) -> bool:
	var seen := {}
	var steps: int = maxi(1, int(ceil(a.distance_to(b) / NAV_GRID_M)) + 1)
	for si in range(steps + 1):
		var q: Vector2 = a.lerp(b, float(si) / float(steps))
		var k := Vector2i(int(floor(q.x / NAV_GRID_M)), int(floor(q.y / NAV_GRID_M)))
		if seen.has(k):
			continue
		seen[k] = true
		for rec_v: Variant in _lot_rects.get(k, []):
			var rec: Array = rec_v
			var c: Vector2 = rec[0]
			# into the lot's frame (x across, y along its depth), then Liang-Barsky against the box
			var la: Vector2 = (a - c).rotated(float(rec[1]))
			var lb: Vector2 = (b - c).rotated(float(rec[1]))
			var d: Vector2 = lb - la
			var t0 := 0.0
			var t1 := 1.0
			var ok := true
			for ax in range(2):
				var pmin: float = -float(rec[2]) if ax == 0 else -float(rec[3])
				var pmax: float = -pmin
				var o: float = la.x if ax == 0 else la.y
				var dv: float = d.x if ax == 0 else d.y
				if absf(dv) < 1e-9:
					if o < pmin or o > pmax:
						ok = false
						break
				else:
					var ta: float = (pmin - o) / dv
					var tb: float = (pmax - o) / dv
					t0 = maxf(t0, minf(ta, tb))
					t1 = minf(t1, maxf(ta, tb))
					if t0 > t1:
						ok = false
						break
			if ok:
				return false
	return true


## the cells of ring r round cell k (its perimeter only)
static func _ring(k: Vector2i, r: int) -> Array:
	if r == 0:
		return [k]
	var out: Array = []
	for d in range(-r, r + 1):
		out.append(k + Vector2i(d, -r))
		out.append(k + Vector2i(d, r))
	for d in range(-r + 1, r):
		out.append(k + Vector2i(-r, d))
		out.append(k + Vector2i(r, d))
	return out


## where a walk from p toward `to` joins the streets: of the nodes within ENTRY_M, the one that puts it most on its way
## (a door's own street, not the one behind its block)
func _entry_nav(p: Vector2, to: Vector2) -> int:
	var best := -1
	var bs := INF
	for i: int in walk.around(_v3(p), ENTRY_M):
		var q := nav_pt(i)
		var sc: float = q.distance_to(p) * 1.6 + q.distance_to(to)
		if sc < bs:
			bs = sc
			best = i
	return best if best >= 0 else nearest_nav(p)


func nearest_nav(p: Vector2) -> int:
	return walk.nearest(_v3(p))


## a route is a polyline of Vector2 from a to b: straight across the open ground to a near door, else over the street
## graph from the nodes where it joins the streets (ktown_walk's route, cached by the pair)
func find_route(a: Vector2, b: Vector2) -> Array:
	if a.distance_to(b) < DIRECT_M and _seg_clear(a, b):
		return [a, b]
	var na := _entry_nav(a, b)
	var nb := _entry_nav(b, a)
	var out: Array = [a]
	if na < 0 or nb < 0:
		out.append(b)
		return out
	var f0 := int(walk.metrics["route_fail"])
	var ids: PackedInt32Array = walk.route_ids(na, nb)
	if int(walk.metrics["route_fail"]) > f0:
		metrics["route_failures"] += 1
	for k: int in ids:
		out.append(nav_pt(k))
	out.append(b)
	return out


# ================================================================================================================ places
func _role_for(sp: Dictionary) -> Dictionary:
	var key: String = str((sp.get("tags", {}) as Dictionary).get("key", ""))
	var kind: String = str(sp.get("kind", "home"))
	if KEY_ROLE.has(key):
		return (KEY_ROLE[key] as Dictionary).duplicate(true)
	if key.begins_with("field:"):
		var cr: Array = CROPS.get(key, ["rice", 20.0])
		return {"kind": "field", "acts": ["WORK"], "hours": [5, 18], "posts": FIELD_POSTS, "outdoor": true,
			"recipe": {"in": {"water": 0.4}, "out": {str(cr[0]): 1.0}, "per_hour": float(cr[1])}}
	if KIND_ROLE.has(kind):
		return (KIND_ROLE[kind] as Dictionary).duplicate(true)
	return {"kind": "none", "acts": [], "hours": [0, 24]}


func _add_place(id: String, spec: Dictionary) -> Dictionary:
	var p: Dictionary = {"id": id, "kind": spec.get("kind", "house"), "acts": spec.get("acts", []), "hours": spec.get("hours", [0, 24]),
		"posts": int(spec.get("posts", 0)), "workers": [], "residents": [], "beds": [], "rent_beds": int(spec.get("rent_beds", 0)),
		"outdoor": bool(spec.get("outdoor", false)), "shop": spec.get("shop", []), "recipe": spec.get("recipe", {}),
		"store": bool(spec.get("store", false)), "stock": {}, "till": "", "keep": {}, "door": Vector2.ZERO,
		"centre": Vector2.ZERO, "spots": [], "taken": {}, "key": spec.get("key", ""), "name": spec.get("name", "")}
	places[id] = p
	place_ids.append(id)
	return p


func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))


const SQUARE_SEA_CLEAR := 0.7
const SQUARE_LOT_PAD := 0.55


static func _lot_outer_r(L: Dictionary) -> float:
	var w: float = float(L.get("w", 8.0))
	var d: float = float(L.get("d", 8.0))
	var drop: float = float(L.get("foot_drop", 0.0))
	var bat: float = minf(1.6, (drop + 0.6) * 0.45) if drop > 0.35 else 0.0
	return Vector2(maxf(w * 0.5, w * 0.46 + bat), maxf(d * 0.5, d * 0.46 + bat)).length()


func _collect_tree_trunks() -> Dictionary:
	var cells := {}
	var world_n: Node = get_parent().get_parent() if get_parent() != null else null
	var fl: Node = world_n.get_node_or_null("FloraRoot") if world_n != null else null
	if fl == null:
		return cells
	var stack: Array = [fl]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		for ch in cur.get_children():
			if ch is CollisionShape3D:
				var cs: CollisionShape3D = ch
				var cyl := cs.shape as CylinderShape3D
				if cyl != null:
					var pos: Vector3 = cs.global_position if cs.is_inside_tree() else cs.position
					var ck := Vector2i(int(floor(pos.x / 40.0)), int(floor(pos.z / 40.0)))
					if not cells.has(ck):
						cells[ck] = []
					(cells[ck] as Array).append(Vector3(pos.x, pos.z, cyl.radius + 0.45))
			else:
				stack.append(ch)
	return cells


static func _spot_hits_tree(pt: Vector2, tree_cells: Dictionary) -> bool:
	var ck := Vector2i(int(floor(pt.x / 40.0)), int(floor(pt.y / 40.0)))
	for dz_t in range(-1, 2):
		for dx_t in range(-1, 2):
			for tr_v: Variant in (tree_cells.get(ck + Vector2i(dx_t, dz_t), []) as Array):
				var tr: Vector3 = tr_v
				if Vector2(pt.x - tr.x, pt.y - tr.y).length_squared() < tr.z * tr.z:
					return true
	return false


func _fill_square_spots(p: Dictionary, tree_cells: Dictionary) -> void:
	var c: Vector2 = p["centre"]
	var L: Dictionary = p.get("lot", {})
	var own_id := str(L.get("id", ""))
	var sq_spots: Array = p["spots"]
	sq_spots.clear()
	# Walk outward along a golden-angle spiral, skipping lots, monuments, footings, tree trunks and the sea
	for s in range(1200):
		if sq_spots.size() >= 40:
			break
		var r_sp: float = 3.0 + 1.15 * sqrt(float(s))
		var a_sp: float = float(s) * 2.39996323
		var cand := c + Vector2(cos(a_sp), sin(a_sp)) * r_sp
		if not _square_spot_clear(cand, own_id, L, _sq_lot_cells, tree_cells):
			continue
		var too_near := false
		for prev_v: Variant in sq_spots:
			if (prev_v as Vector2).distance_squared_to(cand) < 1.44:
				too_near = true
				break
		if not too_near:
			sq_spots.append(cand)
	if sq_spots.is_empty():
		sq_spots.append(c)


func _process(_dt: float) -> void:
	if not _sq_trees_checked:
		_sync_square_trees()
	if _sq_trees_checked:
		set_process(false)


func _sync_square_trees() -> void:
	if _sq_trees_checked:
		return
	var world_n: Node = get_parent().get_parent() if get_parent() != null else null
	var fl: Node = world_n.get_node_or_null("FloraRoot") if world_n != null else null
	var isl_fl: Node = fl.get_node_or_null("IsleFlora") if fl != null else null
	if isl_fl != null and not bool(isl_fl.get("done")):
		return
	_sq_trees_checked = true
	var tree_cells := _collect_tree_trunks()
	if tree_cells.is_empty():
		return
	var dirty_pids := {}
	for pid: String in place_ids:
		var p: Dictionary = places[pid]
		if str(p["kind"]) != "square":
			continue
		var hit := false
		for sp_v: Variant in (p["spots"] as Array):
			if _spot_hits_tree(sp_v as Vector2, tree_cells):
				hit = true
				break
		if hit:
			_fill_square_spots(p, tree_cells)
			dirty_pids[pid] = true
	if dirty_pids.is_empty():
		return
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var pid := str(c.get("place", ""))
		if not dirty_pids.has(pid):
			continue
		if _spot_hits_tree(c["spot"] as Vector2, tree_cells):
			var p: Dictionary = places[pid]
			if (p["spots"] as Array).size() > 0:
				_stand_release(c)
				var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000)
				var ns: Vector2 = got[1]
				c["slot"] = int(got[0])
				c["spot"] = ns
				c["pos"] = ns
				c["stand_key"] = places_reg.stand_hold(str(c["id"]), ns)


func _square_spot_clear(pt: Vector2, own_id: String, own_L: Dictionary, lot_cells: Dictionary, tree_cells: Dictionary) -> bool:
	if float(ground.call("height_at", pt.x, pt.y)) < SQUARE_SEA_CLEAR:
		return false
	if not own_L.is_empty():
		var own_key := str(own_L.get("key", ""))
		var ry: float = float(own_L.get("ry", 0.0))
		var dx: float = pt.x - float(own_L["x"])
		var dz: float = pt.y - float(own_L["z"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if own_key == "ie-square":
			if absf(u) > 20.5 or absf(v) > 16.5:
				return false
			if absf(u) <= 6.8 and absf(v) <= 6.8:
				return false
			if Vector2(absf(u) - 7.5, absf(v) - 7.5).length() < 1.3:
				return false
			if absf(absf(u) - 12.0) <= 2.6 and absf(v + 8.0) <= 2.4:
				return false
		elif own_key == "iw-square":
			if absf(u) > 12.2 or v < -8.0 or v > 13.0:
				return false
			if Vector2(u, v - 3.0).length() < 2.2:
				return false
			if Vector2(u + 9.6, v - 6.6).length() < 2.2:
				return false
			if Vector2(u - 9.8, v - 9.4).length() < 2.8:
				return false
	var ck := Vector2i(int(floor(pt.x / 40.0)), int(floor(pt.y / 40.0)))
	for L_v: Variant in (lot_cells.get(ck, []) as Array):
		var L: Dictionary = L_v
		if own_id != "" and str(L["id"]) == own_id:
			continue
		var dx: float = pt.x - float(L["x"])
		var dz: float = pt.y - float(L["z"])
		var ry: float = float(L.get("ry", 0.0))
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		var w: float = float(L.get("w", 8.0))
		var d: float = float(L.get("d", 8.0))
		var drop: float = float(L.get("foot_drop", 0.0))
		var bat: float = minf(1.6, (drop + 0.6) * 0.45) if drop > 0.35 else 0.0
		var hw: float = maxf(w * 0.5 + SQUARE_LOT_PAD, w * 0.46 + bat + SQUARE_LOT_PAD)
		var hd: float = maxf(d * 0.5 + SQUARE_LOT_PAD, d * 0.46 + bat + SQUARE_LOT_PAD)
		if absf(u) <= hw and absf(v) <= hd:
			return false
	for dz_t in range(-1, 2):
		for dx_t in range(-1, 2):
			for tr_v: Variant in (tree_cells.get(ck + Vector2i(dx_t, dz_t), []) as Array):
				var tr: Vector3 = tr_v
				if Vector2(pt.x - tr.x, pt.y - tr.y).length_squared() < tr.z * tr.z:
					return false
	return true


func _register_places() -> void:
	var all_lots: Array = town.call("_plan_lots") as Array
	var lot_cells := {}
	for L_v: Variant in all_lots:
		var L_it: Dictionary = L_v
		lots_by_id[str(L_it["id"])] = L_it
		var rad: float = _lot_outer_r(L_it) + SQUARE_LOT_PAD + 1.0
		var x0 := int(floor((float(L_it["x"]) - rad) / 40.0))
		var x1 := int(floor((float(L_it["x"]) + rad) / 40.0))
		var z0 := int(floor((float(L_it["z"]) - rad) / 40.0))
		var z1 := int(floor((float(L_it["z"]) + rad) / 40.0))
		for cz in range(z0, z1 + 1):
			for cx in range(x0, x1 + 1):
				var ck := Vector2i(cx, cz)
				if not lot_cells.has(ck):
					lot_cells[ck] = []
				(lot_cells[ck] as Array).append(L_it)
	_sq_lot_cells = lot_cells
	var world_n: Node = get_parent().get_parent() if get_parent() != null else null
	var fl: Node = world_n.get_node_or_null("FloraRoot") if world_n != null else null
	var isl_fl: Node = fl.get_node_or_null("IsleFlora") if fl != null else null
	_sq_trees_checked = (isl_fl == null) or bool(isl_fl.get("done"))
	var tree_cells := _collect_tree_trunks() if _sq_trees_checked else {}
	for sp_v: Variant in (simdata.get("places", []) as Array):
		var sp: Dictionary = sp_v
		var tags: Dictionary = sp.get("tags", {})
		var spec := _role_for(sp)
		var people: int = int(sp.get("people", 0))
		if str(spec["kind"]) == "none" and people <= 0:
			continue
		if str(sp.get("kind", "")) == "lot" and people <= 0:
			continue                      # (a lot being built: the builders' site, not yet a place anyone uses)
		spec["key"] = str(tags.get("key", ""))
		spec["name"] = str(sp.get("name", ""))
		var p := _add_place(str(sp["id"]), spec)
		p["page_kind"] = str(sp.get("kind", ""))
		p["district"] = str(tags.get("district", ""))
		p["ward"] = str(tags.get("ward", ""))
		p["compound"] = str(tags.get("compound", ""))
		p["ward_plot"] = bool(tags.get("ward_plot", false))
		p["under_house"] = bool(tags.get("under_house", false))
		var c := Vector2(float(sp["x"]), float(sp["z"]))
		p["centre"] = c
		var dr: Dictionary = sp.get("door", {})
		p["door"] = Vector2(float(dr.get("x", c.x)), float(dr.get("z", c.y)))
		p["ry"] = float(sp.get("ry", 0.0))
		p["people"] = people
		var L: Dictionary = lots_by_id.get(str(tags.get("lot", "")), {})
		if not L.is_empty():
			p["lot"] = L
			# the page's door can stand at the end of its path to the street, 50 m off a landmark: the door the goods and the
			# people are counted at is the building's own, on its footprint's edge toward the page's door
			var lc := Vector2(float(L["x"]), float(L["z"]))
			var reach: float = maxf(float(L.get("w", 8.0)), float(L.get("d", 8.0))) * 0.5 + 1.5
			var dd: Vector2 = (p["door"] as Vector2) - lc
			if dd.length() > reach + 4.0:
				p["door"] = lc + dd.normalized() * reach
				metrics["doors_pulled_in"] = int(metrics.get("doors_pulled_in", 0)) + 1
			if people > 0 and maxf(float(L.get("w", 0.0)), float(L.get("d", 0.0))) > 50.0:
				p["door"] = lc                 # a great house's larder and hearth are in its hall, at its middle
		# where people stand at work or at leisure: indoors in the lot's interior box, outdoors round the centre
		var nspots: int = maxi(4, int(p["posts"]) + 4)
		if str(p["kind"]) == "square":
			_fill_square_spots(p, tree_cells)
		elif str(p["kind"]) == "field":
			for s in range(FIELD_POSTS + 4):
				(p["spots"] as Array).append(c + Vector2(-16.0 + 4.0 * float(s % 9), -8.0 + 8.0 * float(s / 9)).rotated(-float(p["ry"])))
		elif not L.is_empty():
			var ib: Array = EsperInteriors.interior_box(str(L.get("kit", "islanders")), str(L["key"]))
			if ib.size() < 6 or bool(p["outdoor"]):
				ib = EsGoods.lot_box(L)
			p["ib"] = ib
			for s in range(nspots):
				var u: float = lerpf(float(ib[0]) + 0.5, float(ib[3]) - 0.5, fposmod(float(s) * 0.754 + 0.13, 1.0))
				var v: float = lerpf(float(ib[2]) + 0.5, float(ib[5]) - 0.5, fposmod(float(s) * 0.381 + 0.21, 1.0))
				(p["spots"] as Array).append(_lot_local(L, u, v))
		else:
			for s in range(nspots):
				(p["spots"] as Array).append(c + Vector2(-3.0 + 1.5 * float(s % 5), -2.0 + 1.5 * float(s / 5)))
		if people > 0:
			_lay_beds(p, L, people)


## a house's beds: sleeping mats in rows across its interior box from the back wall, the front metre left for the door;
## where the house has fewer mats than sleepers they share them (a couple, the children) and every sleeper lies on one
func _lay_beds(p: Dictionary, L: Dictionary, people: int) -> void:
	var mats: Array = []
	if not L.is_empty():
		var ib: Array = p.get("ib", EsGoods.lot_box(L))
		var y0: float = float(ib[1]) if ib.size() >= 6 else 0.0
		var u0: float = float(ib[0]) + 0.35
		var u1: float = float(ib[3]) - 0.35
		var v0: float = float(ib[2]) + 0.3
		var v1: float = float(ib[5]) - 1.0
		var cols: int = maxi(1, int(floor((u1 - u0) / 1.0)))
		var rows: int = maxi(1, int(floor((v1 - v0) / 1.95)))
		var pu: float = (u1 - u0) / float(cols)
		for r in range(rows):
			for cc in range(cols):
				if mats.size() >= people:
					break
				var u: float = u0 + pu * (float(cc) + 0.5)
				var v: float = v0 + 0.95 + 1.95 * float(r)
				mats.append({"pos": _lot_local(L, u, v), "u": u, "v": v, "y": float(L["y"]) + y0, "ry": float(L["ry"]) + PI * 0.5})
		if mats.is_empty():
			mats.append({"pos": _lot_local(L, 0.0, 0.0), "u": 0.0, "v": 0.0, "y": float(L["y"]) + y0, "ry": float(L["ry"])})
	else:
		var c: Vector2 = p["centre"]
		for k in range(people):
			mats.append({"pos": c + Vector2(-2.0 + 1.0 * float(k % 5), -1.0 + 2.0 * float(k / 5)), "y": 0.0, "ry": 0.0, "outdoor": true})
	p["mats"] = mats
	for k in range(people):
		(p["beds"] as Array).append((mats[k % mats.size()] as Dictionary)["pos"])


## the work places, stores and food shops; the places for each act are places_reg's, searched on a 160 m grid
## (KTownPlaces.nearest_with, RECONCILE step 7c item 10: the town's own act grid and search are gone)
func _index_places() -> void:
	places_reg.use_grid(160.0)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0:
			_work_places.append(id)
		if bool(p["store"]):
			_store_ids.append(id)
		var food := false
		for g: Variant in (p["shop"] as Array):
			if str(g) in FOOD:
				food = true
		if food and (p["acts"] as Array).has("BUY"):
			_food_shop_ids.append(id)


## a DRINK place that is not a house (one's own rain jar is its home, never another's)
func _not_a_house(id: String) -> bool:
	return str((places[id] as Dictionary)["kind"]) != "house"


# ================================================================================================================ people
func _populate() -> void:
	# the free posts, each place's as many as it has
	var free := {}
	for id: String in _work_places:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "field":
			free[id] = int(p["posts"])
	var fields: Array = []
	for id2: String in place_ids:
		if str((places[id2] as Dictionary)["kind"]) == "field":
			fields.append(id2)
	var post_grid := {}
	for id3: String in free.keys():
		var k := Vector2i(int(floor(((places[id3] as Dictionary)["door"] as Vector2).x / 200.0)), int(floor(((places[id3] as Dictionary)["door"] as Vector2).y / 200.0)))
		if not post_grid.has(k):
			post_grid[k] = []
		(post_grid[k] as Array).append(id3)
	var ci := 0
	var sur := ["Ama", "Kahi", "Ruo", "Tevake", "Malo", "Hiko", "Lanu", "Wairua", "Taio", "Mehe", "Ranu", "Kalea"]
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var n: int = int(p.get("people", 0))
		if n <= 0 or (p["beds"] as Array).is_empty():
			continue
		var hh: Dictionary = {"id": "hh.%d" % households.size(), "home": id, "members": [], "pantry": {"rice": 3.0, "taro": 3.0, "fish": 1.0},
			"purse0": 20.0 + 40.0 * _h(ci, 7), "surname": sur[households.size() % sur.size()]}
		households.append(hh)
		hh_by_id[hh["id"]] = hh
		_open_purse(hh)
		for k in range(n):
			var age := "child" if k >= 2 and _h(ci, 1) < 0.46 else ("elder" if k >= 2 and _h(ci, 2) < 0.16 else "adult")
			var c := _new_citizen(ci, id, hh, k, age)
			if age == "adult":
				var w := _nearest_post(p["door"], post_grid, free)
				# the walk by the streets, not the crow's line (K4: a ward joined to the town on one side sent its
				# traders 1.3 km round to a post 360 m off): up to four posts tried, nearest first
				var skipped := {}
				while w != "" and skipped.size() < 4 and ((places[w] as Dictionary)["door"] as Vector2).distance_to(p["door"]) <= COMMUTE_M \
						and _route_len(p["door"], (places[w] as Dictionary)["door"]) > COMMUTE_ROUTE_M:
					skipped[w] = int(free[w])
					free[w] = 0
					w = _nearest_post(p["door"], post_grid, free)
				for sk: String in skipped.keys():
					free[sk] = skipped[sk]
				if w != "" and (((places[w] as Dictionary)["door"] as Vector2).distance_to(p["door"]) > COMMUTE_M or skipped.has(w)):
					w = ""
				if w != "":
					free[w] = int(free[w]) - 1
					c["work"] = w
					var wk: String = str((places[w] as Dictionary)["kind"])
					c["role"] = "porter" if wk in ["store", "quay"] else ("guard" if wk == "guard" else _role_name(places[w]))
					if wk == "guard":
						c["shift"] = "night" if _h(ci, 6) < 0.5 else "day"
				elif _h(ci, 4) < FARM_SHARE and not fields.is_empty():
					var fw := _nearest_of(p["door"], fields.filter(func(f: String) -> bool: return ((places[f] as Dictionary)["workers"] as Array).size() < FIELD_POSTS))
					if fw != "" and ((places[fw] as Dictionary)["door"] as Vector2).distance_to(p["door"]) <= COMMUTE_M \
							and _route_len(p["door"], (places[fw] as Dictionary)["door"]) <= COMMUTE_ROUTE_M:
						c["work"] = fw
						c["role"] = "farmer"
				if str(c["work"]) != "":
					c["commute"] = ((places[c["work"]] as Dictionary)["door"] as Vector2).distance_to(p["door"])
					((places[c["work"]] as Dictionary)["workers"] as Array).append(c["id"])
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
	# the day off: a worker's in the week, where its place has another hand to work that day
	# (staggered: the place's hands each a different day, so the place is never shut for want of them all at once)
	for id4: String in place_ids:
		var ws: Array = (places[id4] as Dictionary)["workers"]
		if ws.size() < 2:
			continue
		var base: int = int(_h(id4.hash(), 21) * float(WEEK)) % WEEK
		for wi in range(ws.size()):
			var c2: Dictionary = _cit(str(ws[wi]))
			if not c2.is_empty():
				c2["off"] = (base + wi) % WEEK
	metrics["households"] = households.size()


func _role_name(p: Dictionary) -> String:
	var k: String = str(p.get("page_kind", p["kind"]))
	return {"market": "trader", "shop": "trader", "butcher": "butcher", "bakehouse": "baker", "potter": "potter", "smithy": "smith",
		"weaver": "weaver", "tannery": "tanner", "fishdock": "fisher", "tavern": "keeper", "inn": "keeper", "pens": "herder",
		"byre": "herder", "stable": "groom", "rookery": "groom", "dockyard": "shipwright", "workshop": "carver", "quarry": "labourer",
		"saltworks": "labourer", "temple": "priest", "shrine": "priest", "school": "teacher", "healer": "healer"}.get(k, "official")


func _nearest_post(from: Vector2, grid: Dictionary, free: Dictionary) -> String:
	var k := Vector2i(int(floor(from.x / 200.0)), int(floor(from.y / 200.0)))
	var best := ""
	var bd := INF
	for r in range(0, 30):
		for cell: Vector2i in _ring(k, r):
			for id: String in grid.get(cell, []):
				if int(free.get(id, 0)) <= 0:
					continue
				var d: float = ((places[id] as Dictionary)["door"] as Vector2).distance_squared_to(from)
				if d < bd:
					bd = d
					best = id
		if best != "" and sqrt(bd) <= float(r) * 200.0:
			return best
	return best


func _nearest_of(from: Vector2, ids: Array) -> String:
	var best := ""
	var bd := INF
	for id: String in ids:
		var d: float = ((places[id] as Dictionary)["door"] as Vector2).distance_squared_to(from)
		if d < bd:
			bd = d
			best = id
	return best


func _new_citizen(ci: int, home: String, hh: Dictionary, k: int, age: String) -> Dictionary:
	var p: Dictionary = places[home]
	var bed_i: int = (p["residents"] as Array).size()
	var beds: Array = p["beds"]
	var look: Array = LOOKS[ci % LOOKS.size()]
	var c := {"id": "is.cit.%d" % ci, "home": home, "hh": hh["id"], "bed": beds[bed_i % beds.size()] if not beds.is_empty() else p["centre"],
		"age": age, "people": look[0], "tier": look[1], "body": "mpfb_male" if _h(ci, 9) < 0.5 else "mpfb_female", "role": "household",
		"group": "town", "work": "", "shift": "day", "off": -1, "needs": {"eat": 0.55 + 0.4 * _h(ci, 11), "drink": 0.6 + 0.35 * _h(ci, 12),
		"sleep": 0.6, "social": 0.6, "rest": 0.7}, "act": "IDLE", "place": home, "spot": p["door"], "pos": p["door"], "path": [],
		"t0": 0.0, "t1": 0.0, "task_end": 0.0, "name": _given_name(ci) + " " + str(hh["surname"]), "seed": ci, "bag": {}}
	c["carry_kg"] = float(CARRY_KG.get(age, 20.0))
	if age == "child":
		c["years"] = lerpf(KID_AGES.min(), KID_AGES.max(), _h(ci, 23))      # (how they are drawn: the sim's decisions do not read it)
	(p["residents"] as Array).append(c["id"])
	if bed_i >= beds.size():
		metrics["homeless"] += 1
	return c


const GIVEN := ["Aru", "Hina", "Kalani", "Moana", "Tane", "Lea", "Rangi", "Mere", "Koa", "Ana", "Pita", "Sina", "Eru", "Tia", "Nalu", "Ola"]


func _given_name(ci: int) -> String:
	return str(GIVEN[int(_h(ci, 17) * GIVEN.size()) % GIVEN.size()])


# ================================================================================================================ the day
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _day_of(t: float) -> int:
	return int(floor(t / 1440.0))


func _in_window(h: float, w: Array) -> bool:
	return KTownPlaces.in_window(h, w)


func is_feast_day(t: float = -1.0) -> bool:
	return posmod(_day_of(clock_min if t < 0.0 else t), WEEK) == FEAST_DAY


func _feast_now(h: float) -> bool:
	return is_feast_day() and h >= 16.0 and h < 21.0


func _day_off(c: Dictionary) -> bool:
	return int(c.get("off", -1)) == posmod(_day_of(clock_min), WEEK)


func _work_window(c: Dictionary) -> Array:
	var role: String = str(c["role"])
	if role == "guard":
		return [6.0, 18.0] if str(c.get("shift", "day")) != "night" else [18.0, 30.0]
	var w: Array = (places[c["work"]] as Dictionary)["hours"] if str(c["work"]) != "" else [8, 17]
	var w1: float = float(w[1])
	# the feast closes the works at three (the bakers, the kava houses and the guard keep theirs)
	if is_feast_day() and not role in ["baker", "keeper"]:
		w1 = minf(w1, 15.0)
	if float(c.get("commute", 0.0)) > NEAR_M:
		return [float(w[0]), w1]
	if _hour_of(clock_min) < 12.5:
		return [float(w[0]), minf(12.0, w1)]
	return [maxf(float(w[0]), 13.5), w1]


func _route_len(a: Vector2, b: Vector2) -> float:
	var path := find_route(a, b)
	var L := 0.0
	for i in range(path.size() - 1):
		L += (path[i] as Vector2).distance_to(path[i + 1])
	return L


## the hours a walk from where c stands to a place takes, at the 1x walk
func _lead_h(c: Dictionary, dest: String) -> float:
	if not places.has(dest):
		return 0.0
	return ((places[dest] as Dictionary)["door"] as Vector2).distance_to(c["spot"]) / WALK_M_MIN / 60.0


## the food in c's bag (a basket meal)
func _bag_food(c: Dictionary) -> float:
	var q := 0.0
	for g: String in FOOD:
		q += float((c.get("bag", {}) as Dictionary).get(g, 0.0))
	return q


func _hh(c: Dictionary) -> Dictionary:
	return hh_by_id.get(str(c["hh"]), households[0])


## the choice of task on the shared chain (KTownTask, RECONCILE step 7b): Kautoa's steps in Kautoa's order, each an
## everyday act timed by the one table (KGamePace.ACT_MIN through KTownTask.act); the dole, the feast, a sleep to the
## morning and a porter's beat say their own minutes (they are no everyday act)
const TASK_ORDER := ["night_eat", "night", "drink", "basket", "shop_meal", "eat", "errand", "work", "feast", "midday", "social", "play"]
var _chain: Dictionary = {}


func _build_task_chain() -> void:
	_chain = KTownTask.chain({
		# (home late with the food it went for: it eats before it sleeps)
		"night_eat": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool:
			return (bool(x["night"]) and not bool(x["on_watch"]) and float(x["n"]["eat"]) < 0.35 and str(c["place"]) == str(c["home"])
				and _larder(x["hh"]) >= MEAL),
			func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "EAT")),
		"night": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool: return bool(x["night"]) and not bool(x["on_watch"]),
			func(c: Dictionary, x: Dictionary) -> Dictionary:
				return KTownTask.task(str(c["home"]), "SLEEP", minf(60.0 * (fposmod(5.0 - float(x["h"]), 24.0)) + 10.0, 420.0))),
		"drink": KTownTask.need_step("drink", _task_drink),
		# the basket meal, eaten where c is (at its work, far from home)
		"basket": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool:
			return (float(x["n"]["eat"]) < 0.45 and _bag_food(c) >= MEAL and str(c["place"]) != str(c["home"])
				and _lead_h(c, str(c["home"])) * 60.0 * WALK_M_MIN > NEAR_M),
			func(c: Dictionary, _x: Dictionary) -> Dictionary:
				c["bag_meal"] = true
				return KTownTask.act(str(c["place"]), "EAT", "EAT_PACKED")),
		# far from home with no basket: a bowl at the cookshop or the stall nearest (it eats there, and pays)
		"shop_meal": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool:
			return (float(x["n"]["eat"]) < 0.35 and str(c["age"]) == "adult" and str(c["place"]) != str(c["home"])
				and (_lead_h(c, str(c["home"])) * 60.0 * WALK_M_MIN > NEAR_M or _sells_food_here(c)) and _meal_shop(c) != ""),
			func(c: Dictionary, _x: Dictionary) -> Dictionary:
				c["shop_meal"] = true
				return KTownTask.act(_meal_shop(c), "EAT")),
		"eat": KTownTask.meal_step(_meal_pol, _task_eat),
		"errand": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool:
			return str(c["age"]) != "child" and _errand_due(c, x["hh"], float(x["h"])), _task_errand),
		"work": KTownTask.step(_work_due, _task_work),
		"feast": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool: return _feast_now(float(x["h"])),
			func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.task(_feast_ground(c), "FEAST", 45.0)),
		"midday": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool:
			return float(x["h"]) >= 12.0 and float(x["h"]) < 14.0 and float(x["n"]["rest"]) < 0.7,
			func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "REST")),
		"social": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool: return float(x["n"]["social"]) < 0.45,
			func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.act(places_reg.nearest_with("SOCIALIZE", c["spot"], _hour_of(clock_min)), "SOCIALIZE")),
		"play": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool:
			return str(c["age"]) == "child" and float(x["h"]) >= 7.0 and float(x["h"]) < 18.0,
			func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.act(places_reg.nearest_with("PLAY", c["spot"], _hour_of(clock_min)), "PLAY")),
	}, TASK_ORDER, func(c: Dictionary, _x: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "RELAX"))


## the meal policy: the eat meter under LOW (KTownNeeds.meal_policy "meter")
var _meal_pol: Dictionary = KTownNeeds.meal_policy("meter")


## the house's rain jar, the water jar at the work place, a green's cistern: whichever is at hand
func _task_drink(c: Dictionary, x: Dictionary) -> Dictionary:
	var dest := ""
	if bool(x["at_work_now"]) or str(c["place"]) == str(c["home"]) or places.has(str(c["place"])):
		dest = str(c["place"])
	else:
		dest = places_reg.nearest_with("DRINK", c["spot"], _hour_of(clock_min), _not_a_house)   # (another's house: never)
		if dest == "" or ((places[dest] as Dictionary)["door"] as Vector2).distance_to(c["spot"]) > ((places[c["home"]] as Dictionary)["door"] as Vector2).distance_to(c["spot"]):
			dest = str(c["home"])
	return KTownTask.act(dest, "DRINK")


## a meal at home; with the pantry bare, the nearest food shop, then the dole, then (nothing to be had) its work
func _task_eat(c: Dictionary, x: Dictionary) -> Dictionary:
	var hh: Dictionary = x["hh"]
	var food_in := KTownNeeds.food_kg(hh["pantry"], FOOD)
	if food_in >= MEAL:
		return KTownTask.act(str(c["home"]), "EAT")
	var home_door: Vector2 = (places[c["home"]] as Dictionary)["door"]
	var dest := _nearest_food_shop(home_door)
	var shop_d: float = ((places[dest] as Dictionary)["door"] as Vector2).distance_to(home_door) if dest != "" else -1.0
	if dest != "" and not _in_reach(c, dest):
		dest = ""              # (the quarter's shops sold out: the dole from its store, below)
	var t := KTownTask.act(dest, "BUY")
	if dest == "":
		metrics["no_food_shop"] = int(metrics.get("no_food_shop", 0)) + 1
		dest = _dole_source(home_door)
		c["why_dole"] = ((places[dest] as Dictionary)["door"] as Vector2).distance_to(home_door) if dest != "" else -1.0
		if dest != "" and not _in_reach(c, dest):
			dest = ""          # (nothing in its quarter: it goes hungry rather than cross the town)
		t = KTownTask.task(dest, "DOLE", DOLE_MIN)
	c["why"] = "hungry: pantry %.2f, dest '%s' (%s), shop at %.0f m, dole at %.0f m, off %s, bal %.2f" % [food_in, dest, t["act"], shop_d, float(c.get("why_dole", -1.0)), str(_day_off(c)), _bal("hh:" + str(hh["id"]))]
	if dest == "" and str(c["age"]) == "adult" and str(c["work"]) != "" and not _day_off(c) and _in_window(float(x["h"]), _work_window(c)):
		t = KTownTask.act(str(c["work"]), "WORK")  # (nothing to be had: it works, and buys its bowl where it can)
	return t


func _task_errand(c: Dictionary, x: Dictionary) -> Dictionary:
	var hh: Dictionary = x["hh"]
	var dest := _nearest_food_shop((places[c["home"]] as Dictionary)["door"])
	if dest != "" and ((places[dest] as Dictionary)["door"] as Vector2).distance_to((places[c["home"]] as Dictionary)["door"]) > ERRAND_M:
		dest = ""                  # (the corner shop sold out: the errand waits for its next delivery)
	hh["shopper"] = str(c["id"])
	hh["shopper_t"] = clock_min
	c["errand"] = true
	return KTownTask.act(dest, "BUY")


func _work_due(c: Dictionary, x: Dictionary) -> bool:
	if str(c["age"]) != "adult" or str(c["work"]) == "" or _day_off(c):
		return false
	var h: float = float(x["h"])
	return _in_window(h, _work_window(c)) or bool(x["on_watch"]) \
		or (str(c["place"]) != str(c["work"]) and _in_window(h + _lead_h(c, str(c["work"])), _work_window(c)) and h < float(_work_window(c)[1]))


## the work: a porter's beat (a claimed load fetched), a shopkeeper fetching its own shop's stock, else its post
func _task_work(c: Dictionary, x: Dictionary) -> Dictionary:
	var hh: Dictionary = x["hh"]
	var role: String = str(x["role"])
	var at_work_now: bool = bool(x["at_work_now"])
	var t := KTownTask.act(str(c["work"]), "WORK")
	if str(c["place"]) == str(c["home"]) and (float(c.get("commute", 0.0)) > NEAR_M or role == "porter"):
		_pack_meal(c, hh)          # (a porter's day is on the roads: it always takes one)
	if role == "porter" and (at_work_now or (str(c["place"]) != str(c["home"])
			and ((places[c["place"]] as Dictionary)["door"] as Vector2).distance_to((places[c["work"]] as Dictionary)["door"]) <= BEAT_M)):
		var job := _claim_job(c)
		if job.is_empty() and at_work_now:
			job = _claim_job_to(c, str(c["work"]))   # (its own store's stock, fetched from the next quarter's)
		if not job.is_empty():
			_assign(c, str(job["from"]), "FETCH", 3.0)
			return KTownTask.done()
		t["dur"] = BEAT_WAIT_MIN    # (no load to fetch: it waits at its store a while, then looks again)
	elif role != "porter" and at_work_now and str((places[c["work"]] as Dictionary)["kind"]) == "shop":
		# a shopkeeper fetches its own shop's stock when the porters have not (one of its hands at a time: the other keeps
		# the counter; K4's audit found 21 of 57 food shops empty on day 4 with their jobs unclaimed)
		var minding := false
		for wid: Variant in ((places[c["work"]] as Dictionary)["workers"] as Array):
			if str(wid) != str(c["id"]) and str((_cit(str(wid)).get("job", {}) as Dictionary).get("to", "")) == str(c["work"]):
				minding = true
		if not minding:
			var job2 := _claim_job_to(c, str(c["work"]))
			if not job2.is_empty():
				_assign(c, str(job2["from"]), "FETCH", 3.0)
				return KTownTask.done()
	return t


func _choose_task(c: Dictionary) -> void:
	if _chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var role: String = str(c["role"])
	var x := {"h": h, "now": clock_min, "n": c["needs"], "hh": _hh(c), "role": role,
		"night": h >= 22.0 - minf(1.5, _lead_h(c, str(c["home"]))) or h < 5.0,
		"on_watch": role == "guard" and str(c.get("shift", "day")) == "night" and (h >= 18.0 or h < 6.0),
		"at_work_now": str(c["work"]) != "" and str(c["place"]) == str(c["work"])}
	var t := KTownTask.choose(_chain, c, x)
	if bool(t.get("done", false)):
		return
	var dest: String = str(t.get("dest", ""))
	var act: String = str(t["act"])
	var dur: float = float(t["dur"])
	if act in ["SOCIALIZE", "PLAY", "FEAST"] and dest != "" and places.has(dest) \
			and (((places[dest] as Dictionary)["door"] as Vector2).distance_to(c["spot"]) > LEISURE_M
				or ((places[dest] as Dictionary)["door"] as Vector2).distance_to((places[c["home"]] as Dictionary)["door"]) > LEISURE_M
				or _route_len(c["spot"], (places[dest] as Dictionary)["door"]) > LEISURE_M * 1.8):
		dest = ""                      # too far at a walk (or round about by the streets): kept at home
	if dest == "" or not places.has(dest):
		dest = str(c["home"])
		if act in ["BUY", "DOLE", "SOCIALIZE", "PLAY", "FEAST"]:
			act = "RELAX"
			dur = maxf(dur, 30.0)
	_assign(c, dest, act, dur)


## where the feast is kept: the town's square or ceremonial ground nearest the house (the greens of its quarter)
func _feast_ground(c: Dictionary) -> String:
	return places_reg.nearest_with("FEAST", (places[c["home"]] as Dictionary)["door"], _hour_of(clock_min))


func _assign(c: Dictionary, dest: String, act: String, dur: float) -> void:
	var p: Dictionary = places[dest]
	var was_moving: bool = clock_min < float(c.get("t1", 0.0))
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if was_moving else (c["spot"] as Vector2)
	if c.has("seat") and seats != null and not was_moving and str(c["place"]) == dest and SEAT_FOR.has(act):
		c["act"] = act
		c["seat_for"] = str(SEAT_FOR[act])
		c["task_end"] = clock_min + dur
		c.erase("rise")
		return
	var rise_min := 0.0
	c.erase("rise")
	if c.has("seat"):
		if seats != null:
			if not was_moving:
				rise_min = (KSeats.UP_S + KSeats.SWAP_S * 0.5) * _mps
				c["rise"] = {"id": str(c["seat"]), "purpose": str(c.get("seat_for", "relax")), "from": clock_min, "until": clock_min + rise_min}
			seats.call("release", str(c["id"]))
		c.erase("seat")
	var prev: Dictionary = places.get(str(c["place"]), {})
	if c.has("slot"):
		KTownPlaces.release_slot(prev, int(c["slot"]))
	c.erase("slot")
	if not prev.is_empty() and c.has("hand"):
		(prev.get("hand_taken", {}) as Dictionary).erase(int(c["hand"]))
	c.erase("hand")
	var target: Vector2
	var sid := ""
	if seats != null and SEAT_FOR.has(act) and not bool(p.get("outdoor", false)):
		sid = str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), dest, 40.0))
		if sid != "" and bool(seats.call("claim", sid, str(c["id"]))):
			var st3: Vector3 = seats.call("stand_spot", sid)
			target = Vector2(st3.x, st3.z)
			c["seat"] = sid
			c["seat_for"] = str(SEAT_FOR[act])
		else:
			sid = ""
	if sid != "":
		pass
	elif act in HAND_ACTS:
		target = _hand_spot(p, c)
	elif act == "SLEEP" or act == "REST":
		target = c["bed"] if dest == str(c["home"]) else p["door"]
	elif act == "EAT" and dest == str(c["home"]) and not bool(c.get("bag_meal", false)):
		# the meal at the house's hearth, by its larder inside the door (a great house's in its hall)
		var lc: Vector2 = p["centre"] if p.has("centre") else p["door"]
		var inward: Vector2 = (lc - (p["door"] as Vector2)).limit_length(3.0)
		var a := float(int(c["seed"]) % 7) * 0.9
		target = (p["door"] as Vector2) + inward + Vector2(cos(a), sin(a)) * 0.9
	elif (p["spots"] as Array).size() > 0:
		var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000)
		target = got[1]
		c["slot"] = int(got[0])
	else:
		target = p["door"]
	var same: bool = str(c["place"]) == dest and not was_moving
	var hand: bool = act in HAND_ACTS
	var path: Array = [here, target] if same else find_route(here, p["door"] if not bool(p["outdoor"]) and not hand else target)
	if not same and not bool(p["outdoor"]) and not hand:
		path.append(target)
	var L := 0.0
	for i in range(path.size() - 1):
		L += (path[i] as Vector2).distance_to(path[i + 1])
	c["path"] = path
	c["path_len"] = L
	c["t0"] = clock_min + rise_min
	# a laden carrier (a porter's load, a farmer's basket to the granary) walks at the porter's pace, the rest at the town walk
	c["speed"] = PORTER_M_MIN if float(c.get("load", 0.0)) > 1e-6 else WALK_M_MIN
	c["t1"] = float(c["t0"]) + L / float(c["speed"])
	c["task_end"] = float(c["t1"]) + dur
	c["act"] = act
	c["place"] = dest
	_stand_release(c)
	c["spot"] = target
	c["face"] = facing.at(p, target, int(c["seed"]), act)
	c["pos"] = target
	if c.has("slot") or c.has("seat") or c.has("hand"):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)


func _stand_clash(q: Vector2, cid: String) -> bool:
	return places_reg.stand_clash(q, cid)


func _stand_release(c: Dictionary) -> void:
	if c.has("stand_key"):
		places_reg.stand_release(str(c["id"]), c["stand_key"])
		c.erase("stand_key")


func stacked_pairs(r: float = 0.6) -> int:
	var grid := {}
	var n := 0
	for c_v: Variant in citizens:
		var cp := citizen_pos(c_v as Dictionary)
		if not bool(cp["outdoor"]) or bool(cp["moving"]):
			continue
		var q: Vector2 = cp["pos"]
		var key := Vector2i(int(floor(q.x / r)), int(floor(q.y / r)))
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				for o: Variant in grid.get(key + Vector2i(dx, dz), []):
					if (o as Vector2).distance_to(q) < r:
						n += 1
		if not grid.has(key):
			grid[key] = []
		(grid[key] as Array).append(q)
	return n


func _complete(c: Dictionary) -> void:
	var act: String = str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pantry: Dictionary = hh["pantry"]
	c["last_done"] = [act, str(c["place"]), clock_min]
	match act:
		"EAT":
			var ate := false
			if bool(c.get("shop_meal", false)):
				c.erase("shop_meal")
				var sp: Dictionary = places[str(c["place"])]
				for gs: String in FOOD:
					if (sp["shop"] as Array).has(gs) and float((sp["stock"] as Dictionary).get(gs, 0.0)) >= MEAL:
						var got: float = _take(sp, gs, MEAL)
						_book("consumed", gs, got)
						_pay("hh:" + str(hh["id"]), str(sp["till"]) if str(sp["till"]) != "" else treasury, got * float(PRICE[gs]) * 1.5, "a bowl bought")
						n["eat"] = 1.0
						metrics["meals"] += 1
						metrics["shop_meals"] = int(metrics.get("shop_meals", 0)) + 1
						ate = true
						break
				if not ate:
					c["no_bowl_t"] = clock_min
			if not ate and bool(c.get("bag_meal", false)):
				c.erase("bag_meal")
				var bag: Dictionary = c["bag"]
				for g0: String in FOOD:
					if float(bag.get(g0, 0.0)) >= MEAL - 1e-9:
						bag[g0] = float(bag[g0]) - MEAL
						if float(bag[g0]) <= 1e-9:
							bag.erase(g0)
						_book("consumed", g0, MEAL)
						n["eat"] = 1.0
						metrics["meals"] += 1
						metrics["basket_meals"] = int(metrics.get("basket_meals", 0)) + 1
						ate = true
						break
			for g: String in FOOD:
				if ate or str(c["place"]) != str(c["home"]):
					break                  # (the larder is eaten from at home only)
				if float(pantry.get(g, 0.0)) >= MEAL:
					pantry[g] = float(pantry[g]) - MEAL
					_book("consumed", g, MEAL)
					n["eat"] = 1.0
					metrics["meals"] += 1
					ate = true
					break
			if not ate and str(c["place"]) == str(c["home"]):
				# a meal of the larder's odds and ends (no one food enough alone)
				var odds := 0.0
				for g3: String in FOOD:
					odds += float(pantry.get(g3, 0.0))
				if odds >= MEAL - 1e-6:
					var left := MEAL
					for g3: String in FOOD:
						var q3: float = minf(left, float(pantry.get(g3, 0.0)))
						if q3 > 0.0:
							pantry[g3] = float(pantry[g3]) - q3
							_book("consumed", g3, q3)
							left -= q3
						if left <= 1e-6:
							break
					n["eat"] = 1.0
					metrics["meals"] += 1
					ate = true
			if not ate:
				short["rice"] = float(short.get("rice", 0.0)) + MEAL
		"DRINK":
			_book("made", "water", 1.0)
			_book("consumed", "water", 1.0)
			n["drink"] = 1.0
			metrics["drinks"] += 1
		"BUY", "DOLE":
			if _buy(c, hh):
				return
		"STOW":
			_stow(c, hh)
		"FETCH":
			if _fetch(c):
				return
		"DELIVER":
			if _deliver(c):
				return
		"WORK":
			metrics["work_hours"] += (float(c["task_end"]) - float(c["t1"])) / 60.0
			if _carry_crop(c):
				return
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.6)
			n["rest"] = 1.0
		"SOCIALIZE", "PLAY", "FEAST":
			n["social"] = 1.0
			n["rest"] = minf(1.0, float(n["rest"]) + 0.3)
	_choose_task(c)


## a basket meal for the day's work, taken from the house's larder as c leaves (a hand-over at home)
func _pack_meal(c: Dictionary, hh: Dictionary, entering: bool = false) -> void:
	if _bag_food(c) >= MEAL or (not entering and (c["spot"] as Vector2).distance_to((places[c["home"]] as Dictionary)["door"]) > 10.0):
		return
	var pantry: Dictionary = hh["pantry"]
	for g: String in FOOD:
		if float(pantry.get(g, 0.0)) >= MEAL * 3.0:
			pantry[g] = float(pantry[g]) - MEAL
			var bag: Dictionary = c["bag"]
			bag[g] = float(bag.get(g, 0.0)) + MEAL
			return


func walk_m_min() -> float:
	return WALK_M_MIN


func _buy(c: Dictionary, hh: Dictionary) -> bool:
	var p: Dictionary = places[c["place"]]
	var stock: Dictionary = p["stock"]
	var acct := "hh:" + str(hh["id"])
	if str(c["act"]) == "BUY":
		var need: float = float((hh["members"] as Array).size()) * MEAL * 6.0
		# a mixed basket: first an even share of each food the shop has, then what is still wanted in the usual order (K4: buying
		# rice and taro first left the fish unsold and piling at the docks)
		var sold: Array = FOOD.filter(func(gf: String) -> bool: return (p["shop"] as Array).has(gf) and float(stock.get(gf, 0.0)) >= MEAL)
		var share: float = need / maxf(1.0, float(sold.size()))
		for pass_i in 2:
			for g: String in (sold if pass_i == 0 else FOOD):
				if not (p["shop"] as Array).has(g) or need < MEAL:
					continue
				var q: float = minf(minf(need if pass_i == 1 else minf(need, share), float(stock.get(g, 0.0))), _carry_room(c))
				q = minf(q, _bal(acct) / maxf(float(PRICE[g]), 0.01))
				if q < MEAL:
					continue
				var got: float = _take(p, g, q)
				_bag_add(c, g, got)
				_pay(acct, str(p["till"]) if str(p["till"]) != "" else treasury, got * float(PRICE[g]), "food")
				metrics["purchases"] += 1
				need -= got
	if _bag_kg(c) <= 1e-6 and bool(c.get("errand", false)):
		c.erase("errand")
		hh["shopper"] = ""
		return false
	c.erase("errand")
	if _bag_kg(c) <= 1e-6:
		if str(c["act"]) == "DOLE" or bool(p["store"]):
			for g2: String in ["rice", "taro", "coconut", "banana", "fish"]:
				var q2: float = minf(minf(float((hh["members"] as Array).size()) * MEAL * 3.0, _carry_room(c)), float(stock.get(g2, 0.0)))
				if q2 >= MEAL:
					var got2: float = _take(p, g2, q2)
					_bag_add(c, g2, got2)
					if str(p["till"]) != "" and not bool(p["store"]):
						_pay(treasury, str(p["till"]), got2 * float(PRICE[g2]), "the dole")
					metrics["doles"] = int(metrics.get("doles", 0)) + 1
					metrics["dole_units"] = float(metrics.get("dole_units", 0.0)) + got2
					break
		if _bag_kg(c) <= 1e-6 and str(c["act"]) == "BUY" and not bool(c.get("shop_tried", false)):
			# (sold out before it came: the next shop with food in reach, before the dole; K4, a ward's stall emptied by
			# its neighbours left a household of five unfed all day)
			var here_id := str(p["id"])
			var nxt: String = places_reg.nearest_with("BUY", (places[c["home"]] as Dictionary)["door"], _hour_of(clock_min), func(qid: String) -> bool:
				if qid == here_id:
					return false
				var q: Dictionary = places[qid]
				for g3: Variant in (q["shop"] as Array):
					if str(g3) in FOOD and float((q["stock"] as Dictionary).get(g3, 0.0)) >= MEAL * 3.0:
						return true
				return false)
			if nxt != "" and _in_reach(c, nxt):
				c["shop_tried"] = true
				_assign(c, nxt, "BUY", KGamePace.act_min("BUY"))
				return true
		if _bag_kg(c) <= 1e-6 and not bool(c.get("dole_tried", false)):
			var src := _dole_source((places[c["home"]] as Dictionary)["door"], str(p["id"]))
			if src != "" and _in_reach(c, src):
				c["dole_tried"] = true
				_assign(c, src, "DOLE", DOLE_MIN)
				return true
	c.erase("dole_tried")
	c.erase("shop_tried")
	if str(hh.get("shopper", "")) == str(c["id"]) and _bag_kg(c) <= 1e-6:
		hh["shopper"] = ""
	if _bag_kg(c) > 1e-6:
		_assign(c, str(c["home"]), "STOW", 3.0)
		return true
	metrics["hungry"] = int(metrics.get("hungry", 0)) + 1
	return false


func _errand_due(c: Dictionary, hh: Dictionary, h: float) -> bool:
	if h < 6.0 or h >= 20.0:
		return false
	if str(hh.get("shopper", "")) != "" and clock_min - float(hh.get("shopper_t", -1e9)) < 120.0:
		return false
	var food := 0.0
	for g: String in FOOD:
		food += float((hh["pantry"] as Dictionary).get(g, 0.0))
	if food >= float((hh["members"] as Array).size()) * MEAL * 6.0:
		return false
	if str(c["work"]) != "" and not _day_off(c) and _in_window(h, _work_window(c)):
		return false
	if str(c["place"]) != str(c["home"]):
		return false                   # the day's errand is run from home: the house's shop, round the corner
	var shop := _nearest_food_shop((places[c["home"]] as Dictionary)["door"])
	# (only a shop in reach: an errand to nowhere would keep it home from work all day)
	return shop != "" and ((places[shop] as Dictionary)["door"] as Vector2).distance_to((places[c["home"]] as Dictionary)["door"]) <= ERRAND_M


func _dole_source(from: Vector2, not_id: String = "") -> String:
	var best := ""
	var bd := INF
	for id: String in _holder_ids:
		var p: Dictionary = places[id]
		if id == not_id or str(p["kind"]) in ["field", "house"] or bool(p.get("sealed", false)):
			continue
		var food := 0.0
		for g: String in ["rice", "taro", "coconut", "banana", "fish"]:
			food += float((p["stock"] as Dictionary).get(g, 0.0))
		if food < MEAL * 3.0:
			continue
		var d: float = (p["door"] as Vector2).distance_squared_to(from) * (0.25 if bool(p["store"]) else 1.0)
		if d < bd:
			bd = d
			best = id
	return best


## a food source c may walk to when hungry: by the streets from where it stands, within a long errand (STUCK in the
## audit is 220 minutes, 715 m at the 1x walk: a hungry walk stays well inside it)
func _in_reach(c: Dictionary, id: String) -> bool:
	var door: Vector2 = (places[id] as Dictionary)["door"]
	if door.distance_to(c["spot"]) > FAR_ROUTE_M or door.distance_to((places[c["home"]] as Dictionary)["door"]) > FAR_ROUTE_M * 0.8:
		return false                   # (and home again from it: the walk back is the same length)
	return _route_len(c["spot"], door) <= FAR_ROUTE_M


func _larder(hh: Dictionary) -> float:
	var q := 0.0
	for g: String in FOOD:
		q += float((hh["pantry"] as Dictionary).get(g, 0.0))
	return q


func _sells_food_here(c: Dictionary) -> bool:
	var p: Dictionary = places[c["place"]]
	for g: Variant in (p["shop"] as Array):
		if str(g) in FOOD and float((p["stock"] as Dictionary).get(g, 0.0)) >= MEAL:
			return true
	return false


## a cookshop or stall within NEAR_M of c, open, with a meal on its shelves
func _meal_shop(c: Dictionary) -> String:
	if clock_min - float(c.get("no_bowl_t", -1e9)) < 120.0:
		return ""                      # (it went for a bowl and found none: not again for a while)
	var id: String = places_reg.nearest_with("BUY", c["spot"], _hour_of(clock_min), func(pid: String) -> bool:
		var p: Dictionary = places[pid]
		for g: Variant in (p["shop"] as Array):
			if str(g) in FOOD and float((p["stock"] as Dictionary).get(g, 0.0)) >= MEAL:
				return true
		return false)
	if id == "" or ((places[id] as Dictionary)["door"] as Vector2).distance_to(c["spot"]) > NEAR_M \
			or _route_len(c["spot"], (places[id] as Dictionary)["door"]) > NEAR_M * 1.6:
		return ""
	return id


func _nearest_food_shop(from: Vector2) -> String:
	return places_reg.nearest_with("BUY", from, _hour_of(clock_min), func(pid: String) -> bool:
		var p: Dictionary = places[pid]
		for g: Variant in (p["shop"] as Array):
			if str(g) in FOOD and float((p["stock"] as Dictionary).get(g, 0.0)) >= MEAL * 3.0:
				return true             # (a meal's worth or more: _buy sells nothing under a meal, and a stall with a scrap
		return false)                   # left drew the hungry to it and sent them home empty)


# ================================================================================================================ economy
func _book(col: String, g: String, q: float) -> void:
	if not ledger.has(g):
		ledger[g] = {"opening": 0.0, "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q


func _holdings() -> Dictionary:
	var out := {}
	for g: String in GOODS:
		out[g] = 0.0
	for id: String in _holder_ids:
		var st: Dictionary = (places[id] as Dictionary)["stock"]
		for g: String in st.keys():
			out[g] = float(out.get(g, 0.0)) + float(st[g])
	for hh_v: Variant in households:
		var pn: Dictionary = (hh_v as Dictionary)["pantry"]
		for g: String in pn.keys():
			out[g] = float(out.get(g, 0.0)) + float(pn[g])
	for c_v: Variant in citizens:
		var bag: Dictionary = (c_v as Dictionary)["bag"]
		for g: String in bag.keys():
			out[g] = float(out.get(g, 0.0)) + float(bag[g])
	for s_v: Variant in ships:
		var s: Dictionary = s_v
		if str(s["state"]) != "here":
			continue      # (at sea or at the far town: outside the town's books, exported as it sails, imported as it lands)
		for g: String in (s["cargo"] as Dictionary).keys():
			out[g] = float(out.get(g, 0.0)) + float((s["cargo"] as Dictionary)[g])
	return out


func _money_total() -> float:
	if kmoney == null:
		return 0.0
	return float(((kmoney.call("totals") as Dictionary).get(town_id, {}) as Dictionary).get(CURRENCY, 0)) / float(KMoney.MINOR)


func _seed_stocks() -> void:
	for id: String in _holder_ids:
		var p: Dictionary = places[id]
		var kind: String = str(p["kind"])
		if kind == "field":
			continue
		for g: String in (p["shop"] as Array):
			_put(p, g, 60.0 if g in FOOD else 30.0)
		var rc: Dictionary = p["recipe"]
		if not rc.is_empty():
			for g: String in (rc["in"] as Dictionary).keys():
				if g != "water":
					_put(p, g, 40.0)
		if bool(p.get("bonded", false)):
			# a venue's sealed store opens empty: the town's opening food and stuff laid in it would count toward the farm
			# carts' and the governor's stock, and the ships' wants, while no one could draw them
			pass
		elif kind == "store":
			# the granaries and warehouses: a fortnight's food in the town's stores at the start, and the trades' stuff
			for g: String in ["rice", "taro", "coconut", "salt", "fibre", "clay", "iron", "hides"]:
				_put(p, g, 220.0 if g in ["rice", "taro"] else 60.0)
		if kind == "quay":
			for g: String in ["kava", "iron", "fibre", "salt"]:
				_put(p, g, 120.0)
		if str(p["till"]) != "":
			kmoney.call("mint", str(p["till"]), 40 * KMoney.MINOR, "opening")
	kmoney.call("mint", treasury, 1600 * KMoney.MINOR, "opening")
	for hh_v: Variant in households:
		var hh: Dictionary = hh_v
		kmoney.call("mint", "hh:" + str(hh["id"]), int(round(float(hh.get("purse0", 30.0)) * KMoney.MINOR)), "opening")


func reset_ledger() -> void:
	ledger = {}
	short = {}
	var h := _holdings()
	for g: String in h.keys():
		_book("opening", g, float(h[g]))
	if kmoney != null:
		kmoney.call("open_books")
	money["opening"] = _money_total()
	if books != null:
		books.call("rebase", _books_totals())


func get_ledger_report() -> Dictionary:
	var h := _holdings()
	var worst := 0.0
	var rows := {}
	for g: String in ledger.keys():
		var L: Dictionary = ledger[g]
		var expect: float = float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"])
		var res: float = float(h.get(g, 0.0)) - expect
		rows[g] = {"closing": h.get(g, 0.0), "made": L["made"], "consumed": L["consumed"], "imported": L["imported"], "exported": L["exported"],
			"stolen": L["stolen"], "spoiled": L["spoiled"], "residual": res}
		worst = maxf(worst, absf(res))
	var mres := 0.0
	var bad: Array = kmoney.call("check") if kmoney != null else []
	for b_v: Variant in bad:
		mres += float(int((b_v as Dictionary)["have"]) - int((b_v as Dictionary)["want"])) / float(KMoney.MINOR)
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows, "treasury": _bal(treasury),
		"money_total": _money_total()}


func _produce_hour() -> void:
	for id: String in _work_places:
		var p: Dictionary = places[id]
		var rc: Dictionary = p["recipe"]
		if rc.is_empty() or bool(p.get("blight", false)):
			continue                      # (a blighted plot yields nothing until replanted: is_hooks.gd, hook 6)
		var present := KTownWork.hands_present(p["workers"], _cit, id, clock_min)
		if present == 0:
			continue
		var k: float = KTownWork.rate(gov_k, id, govern_enabled)
		var batches: float = float(rc["per_hour"]) * k * KTownWork.crew_share(present, p["posts"])
		var st: Dictionary = p["stock"]
		batches = KTownWork.inputs_limit(rc["in"], st, batches, ["water"], short)
		var free_kg := 0.0
		var free_m3 := 0.0
		for g: String in (rc["in"] as Dictionary).keys():
			if g != "water":
				free_kg += float((rc["in"] as Dictionary)[g])
				free_m3 += float((rc["in"] as Dictionary)[g]) / float(KG_M3[g])
		var out_kg := 0.0
		var out_m3 := 0.0
		for g: String in (rc["out"] as Dictionary).keys():
			out_kg += float((rc["out"] as Dictionary)[g])
			out_m3 += float((rc["out"] as Dictionary)[g]) / float(KG_M3[g])
		var hm := held(id)
		if out_kg - free_kg > 1e-9:
			batches = minf(batches, maxf(0.0, float(p.get("cap_kg", 0.0)) - hm.x) / (out_kg - free_kg))
		if out_m3 - free_m3 > 1e-12:
			batches = minf(batches, maxf(0.0, float(p.get("cap_m3", 0.0)) - hm.y) / (out_m3 - free_m3))
		if batches <= 1e-6:
			continue
		for g: String in (rc["in"] as Dictionary).keys():
			var q: float = float((rc["in"] as Dictionary)[g]) * batches
			if g == "water":
				_book("made", "water", q)
				_book("consumed", "water", q)
				continue
			st[g] = float(st[g]) - q
			_book("consumed", g, q)
		for g: String in (rc["out"] as Dictionary).keys():
			var q2: float = float((rc["out"] as Dictionary)[g]) * batches
			st[g] = float(st.get(g, 0.0)) + q2
			_book("made", g, q2)
			metrics["produced"] += q2


func _store_for(g: String, not_id: String = "") -> Dictionary:
	var best: Dictionary = {}
	var br := 0.5
	for id: String in _store_ids:
		if id == not_id:
			continue
		var p: Dictionary = places[id]
		if not _holds(p, g) or bool(p.get("sealed", false)):
			continue
		var r := room_for(id, g) - KTownCarry.coming_into(book, id, g)
		if r > br:
			br = r
			best = p
	return best


## the nearest store with room for a good (a farmer's basket goes to the granary of its quarter, not across the town)
func _store_near(g: String, from: Vector2, need: float, max_m: float = INF) -> Dictionary:
	var best: Dictionary = {}
	var bd := INF
	for id: String in _store_ids:
		var p: Dictionary = places[id]
		if not _holds(p, g) or str(p["kind"]) == "quay" or bool(p.get("sealed", false)):
			continue
		if room_for(id, g) < need:
			continue
		var d: float = (p["door"] as Vector2).distance_squared_to(from)
		if d < bd and d <= max_m * max_m:
			bd = d
			best = p
	if best.is_empty() and max_m < INF:
		return {}                         # (none within its walk: the crop waits in the field's own baskets)
	return best if not best.is_empty() else _store_for(g)


# ================================================================================================================ stores and carriers
func _open_accounts() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Kautoan shell-string", "talent": 0.1}})
	kmoney.call("account", {"id": treasury, "owner": town_id + ":chief", "kind": "treasury", "currency": CURRENCY, "settlement": town_id,
		"name": "the chief's treasury at %s" % town_id.capitalize()})
	for id: String in _holder_ids:
		var p: Dictionary = places[id]
		if (p["shop"] as Array).is_empty() and (p["recipe"] as Dictionary).is_empty():
			continue
		if str(p["kind"]) == "field":
			continue
		p["till"] = "till:" + id
		kmoney.call("account", {"id": p["till"], "owner": id, "owned_by": treasury, "kind": "workplace", "currency": CURRENCY,
			"settlement": town_id, "name": _place_name(p)})
	kmoney.call("account", {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"})
	kmoney.call("mint", "player", int(round(PLAYER_PURSE * KMoney.MINOR)), "opening")
	var specs := {}
	for g: String in GOODS:
		specs["isle_" + g] = {"label": g.capitalize(), "unit_kg": 1.0, "food": g in FOOD or g == "salt" or g == "kava", "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _open_purse(hh: Dictionary) -> void:
	kmoney.call("account", {"id": "hh:" + str(hh["id"]), "owner": str(hh["id"]), "kind": "household", "currency": CURRENCY,
		"settlement": town_id, "name": "the house of %s" % str(hh["surname"])})


func _bal(acct: String) -> float:
	return KTownMoney.balance(kmoney, acct)


## pay `amount` strings (as much of it as `from` holds, whole hundredths) -> what was paid (ktown_money, RECONCILE step 4)
func _pay(from: String, to: String, amount: float, why: String) -> float:
	return KTownMoney.pay(kmoney, from, to, amount, why)


func treasury_t() -> float:
	return _bal(treasury)


## each place's store furniture (es_goods.gd plan_store, off the room's own furniture: is_interiors.gd ROOMS): sacks, jars,
## bins and hay racks along its walls, a field's sacks at its middle; the place's capacity is what they hold
func _lay_containers() -> void:
	var dims := IsInteriors.catalog_dims()
	var boxes := EsGoods.catalog_boxes()
	var laid_n := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var kind := str(p["kind"])
		var keeps: bool = not (p["shop"] as Array).is_empty() or not (p["recipe"] as Dictionary).is_empty() or bool(p["store"])
		if not keeps:
			continue
		var recs: Array = []
		if kind == "field":
			for r_v: Variant in EsGoods.field_sacks(p["centre"], float(p.get("ry", 0.0))):
				var r: Dictionary = r_v
				r["y"] = float(ground.call("height_at", float(r["x"]), float(r["z"])))
				r["draw"] = true
				recs.append(r)
		elif p.has("lot"):
			var L: Dictionary = p["lot"]
			var ib: Array = p.get("ib", EsGoods.lot_box(L))
			var occ: Array = []
			for r2_v: Variant in IsInteriors.plan_public(L, ib, dims):
				var r2: Dictionary = r2_v
				var od: Vector2 = dims.get(str(r2["key"]), Vector2(1, 1))
				var oq: int = int(r2.get("q", 0))
				occ.append([float(r2["u"]), float(r2["v"]), (od.y if oq % 2 == 1 else od.x) * 0.5 + 0.05, (od.x if oq % 2 == 1 else od.y) * 0.5 + 0.05])
				if EsGoods.is_store_piece(str(r2["key"])) or str(r2["key"]).begins_with("islander_trade_bin") or str(r2["key"]).begins_with("islander_trade_larder"):
					r2["y"] = float(L["y"]) + float(r2["y_local"])
					recs.append(r2)
			for m_v: Variant in (p.get("mats", []) as Array):
				var m: Dictionary = m_v
				if m.has("u"):
					occ.append([float(m["u"]), float(m["v"]), 0.5, 1.0])
			var spec: Array = STORE_PIECES.get(str(p.get("key", "")), STORE_PIECES.get(kind, []))
			if not spec.is_empty():
				for r3_v: Variant in EsGoods.plan_store(L, ib, str(spec[0]), int(spec[1]), dims, occ):
					var r3: Dictionary = r3_v
					r3["y"] = float(L["y"]) + float(r3["y_local"])
					r3["draw"] = true
					recs.append(r3)
					laid_n += 1
		var kg := 0.0
		var m3 := 0.0
		for r4_v: Variant in recs:
			var hold: Array = EsGoods.piece_hold(str((r4_v as Dictionary)["key"]), boxes.get(str((r4_v as Dictionary)["key"]), Vector3.ZERO))
			kg += float(hold[0])
			m3 += float(hold[1])
		p["containers"] = recs
		p["cap_kg"] = kg
		p["cap_m3"] = m3
		p["gen_kg"] = kg
		p["gen_m3"] = m3
		_holder_ids.append(id)
		if kind == "quay":
			for g: String in QUAY_KEEP.keys():
				(p["keep"] as Dictionary)[g] = minf(float(QUAY_KEEP[g]), room_for(id, g) / 4.0)
		elif bool(p["store"]) and str(p.get("key", "")).begins_with("ie-granary") and bool((p.get("lot", {}) as Dictionary).get("outbuilding", false)):
			# a compound's granary keeps its ward a stock of the staples (K4: the ward stalls stood 600 m from the harbour's
			# warehouses with nothing between, and sold out)
			for g: String in STORE_KEEP.keys():
				(p["keep"] as Dictionary)[g] = minf(float(STORE_KEEP[g]), room_for(id, g) / 4.0)
		elif not bool(p["store"]) and kind != "field":
			for g: String in (p["shop"] as Array):
				(p["keep"] as Dictionary)[g] = minf(FOOD_KEEP_KG if g in FOOD else KEEP_KG, room_for(id, g) / 3.0)
			var rc: Dictionary = p["recipe"]
			for g2: String in (rc.get("in", {}) as Dictionary).keys():
				if g2 != "water":
					(p["keep"] as Dictionary)[g2] = minf(maxf(KEEP_KG, float(rc["in"][g2]) * float(rc["per_hour"]) * 4.0), room_for(id, g2) / 3.0)
	metrics["store_pieces_laid"] = laid_n
	metrics["store_pieces_assumed"] = EsGoods.assumed.keys()


func _holds(p: Dictionary, g: String) -> bool:
	match str(p["kind"]):
		"store":
			return g in STORE_GOODS
		"quay":
			return true
	return false


## what a place holds now, kg and m3 (KTownStore, RECONCILE step 3)
func held(pid: String) -> Vector2:
	return KTownStore.held(places[pid], KG_M3)


## the room a place's containers have left for a good, kg
func room_for(pid: String, g: String) -> float:
	return KTownStore.room_for(places[pid], g, KG_M3)


## put kg of a good into a place's containers -> what fitted
func _put(p: Dictionary, g: String, kg: float) -> float:
	return KTownStore.put(p, g, kg, KG_M3)


## take up to kg of a good from a place -> what it got
func _take(p: Dictionary, g: String, kg: float) -> float:
	return KTownStore.take(p, g, kg)


func _bag_kg(c: Dictionary) -> float:
	return KTownStore.load_kg(c["bag"])


func _carry_room(c: Dictionary) -> float:
	return KTownCarry.carry_room(c)


func _bag_add(c: Dictionary, g: String, kg: float) -> void:
	KTownCarry.load_add(c["bag"], g, kg)


## the room a ship's hold or a cart's bed has left for a good: min(kg left, m3 left x density) (CARGO.md)
func _hold_room(s: Dictionary, g: String) -> float:
	return KTownStore.load_room(s["cargo"], g, float(s["cap_kg"]), float(s["cap_m3"]), KG_M3)


func _hand_spot(p: Dictionary, c: Dictionary) -> Vector2:
	if not p.has("hand_taken"):
		p["hand_taken"] = {}
	var taken: Dictionary = p["hand_taken"]
	var door: Vector2 = p["door"]
	var out: Vector2 = door - (p["centre"] as Vector2) if not bool(p["outdoor"]) else Vector2(0, 1)
	var a0: float = atan2(out.y, out.x) if out.length() > 0.1 else 0.0
	var si := 0
	var q := door
	while si < 600:
		if not taken.has(si):
			var ring := 0
			var j := si
			var per := 8
			while j >= per:
				j -= per
				ring += 1
				per = 8 * (ring + 1)
			var rr: float = 1.3 + 1.1 * float(ring)
			var a: float = a0 + (float(j) - 3.5) * 0.56 if ring == 0 else a0 + float(j) * TAU / float(per)
			q = door + Vector2(cos(a), sin(a)) * rr
			if not _stand_clash(q, str(c["id"])):
				break
		si += 1
	taken[si] = c["id"]
	c["hand"] = si
	return q


func _source_for(g: String, not_id: String, near: Vector2, reach: float = HAUL_M) -> Dictionary:
	var best: Dictionary = {}
	var bscore := -INF
	for id: String in _holder_ids:
		if id == not_id:
			continue
		var p: Dictionary = places[id]
		var kind := str(p["kind"])
		if kind == "field" or bool(p.get("sealed", false)):
			continue                      # (a sealed store's holdings stay where they are: the old arsenal, is_hooks.gd)
		var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, id, g)
		var spare: float
		if bool(p["store"]):
			spare = have - float((p["keep"] as Dictionary).get(g, 0.0))
		elif ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g):
			spare = have - float((p["keep"] as Dictionary).get(g, 0.0)) * 0.5
		else:
			continue
		if spare <= 4.0:
			continue
		if (p["door"] as Vector2).distance_to(near) > reach:
			continue
		# the most to spare, the nearer the better (a kilometre counts as much as 60 kg)
		var score: float = minf(spare, JOB_KG) - (p["door"] as Vector2).distance_to(near) / 1000.0 * 60.0
		if score > bscore:
			bscore = score
			best = p
	return best


func _plan_jobs() -> void:
	KTownCarry.reopen(book)
	for id: String in _holder_ids:
		var p: Dictionary = places[id]
		var keep: Dictionary = p["keep"]
		for g: String in keep.keys():
			var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) + KTownCarry.coming_into(book, id, g)
			if have >= float(keep[g]) * 0.75:
				continue
			var fill: float = float(keep[g])
			var want: float = minf(fill - have, room_for(id, g) - KTownCarry.coming_into(book, id, g))
			while want >= 4.0:
				var src := _source_for(g, id, p["door"])
				if src.is_empty():
					src = _source_for(g, id, p["door"], HAUL_M * 2.0)   # (nothing to spare in its quarter: the next one's)
				if src.is_empty() and not bool(p["store"]):
					src = _source_for(g, id, p["door"], HAUL_M * 3.0)   # (a ward's stall far out: its own hands go further)
					if not src.is_empty() and _route_len(src["door"], p["door"]) > COMMUTE_ROUTE_M:
						src = {}                                         # (judged by the streets: 750 m straight was 1.4 km in Valapo)
				if src.is_empty():
					break
				var avail: float = float((src["stock"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, str(src["id"]), g)
				if bool(src["store"]):
					avail -= float((src["keep"] as Dictionary).get(g, 0.0))
				var q: float = minf(minf(want, avail), JOB_KG)
				if q < 2.0:
					break
				_add_job(str(src["id"]), id, g, q)
				want -= q
	# the surplus out: a works' make past twice its keep, the quay's landed goods past its keep, to the store with room
	for id2: String in _holder_ids:
		var p2: Dictionary = places[id2]
		var kind := str(p2["kind"])
		if kind == "field" or kind == "store":
			continue
		for g2: String in (p2["stock"] as Dictionary).keys():
			var lim: float = float((p2["keep"] as Dictionary).get(g2, 0.0)) * (1.0 if kind == "quay" else 2.0)
			var over: float = float((p2["stock"] as Dictionary)[g2]) - lim - KTownCarry.promised_from(book, id2, g2)
			if over < 10.0:
				continue
			var dst := _store_near(g2, p2["door"], minf(over, JOB_KG))
			if dst.is_empty() or str(dst["id"]) == id2 or str(dst["kind"]) == "quay":
				continue
			# (a store 270 m off across a bay can be 1.2 km round by the streets: Valapo's south quay to its warehouses, the
			# porters who took its surplus on the way past the audit's 300 minutes, C6a; the surplus waits, the shelves'
			# refills above are not held to it)
			if _route_len(p2["door"], dst["door"]) > JOB_ROUTE_M:
				continue
			_add_job(id2, str(dst["id"]), g2, minf(minf(over, room_for(str(dst["id"]), g2) - KTownCarry.coming_into(book, str(dst["id"]), g2)), JOB_KG))


func _add_job(from: String, to: String, g: String, kg: float) -> void:
	# a load is judged by the streets, not the line: across an inlet 400 m straight was 1.3 km round in Valapo (a porter
	# on it for five hours); one farther than a commute by the streets is not posted (the walk caches the pair's route)
	if kg >= KTownCarry.MIN_JOB_KG and _route_len((places[from] as Dictionary)["door"], (places[to] as Dictionary)["door"]) > COMMUTE_ROUTE_M:
		metrics["haul_too_far"] = int(metrics.get("haul_too_far", 0)) + 1
		return
	KTownCarry.want(book, from, to, g, kg)


## a porter takes the nearest open want on the book (its own store's first, at a quarter of the squared line) on its
## beat: KTownCarry.claim (RECONCILE step 7c item 11) with the town's beat as its `ok`: within a haul end to end, both
## ends round its own store and the end near home, and no further than JOB_M by the claim's own weighed measure (a
## kilometre's walk for a load is the town's other stores' hands'). `max_d` only skips what no weighing brings in
func _claim_job(c: Dictionary) -> Dictionary:
	var here: Vector2 = c["spot"]
	var own: String = str(c["work"])
	var beat: Vector2 = (places[own] as Dictionary)["door"] if own != "" else here
	var hd: Vector2 = (places[c["home"]] as Dictionary)["door"]
	var on_beat := func(w: Dictionary) -> bool:
		var fd: Vector2 = (places[str(w["from"])] as Dictionary)["door"]
		var td: Vector2 = (places[str(w["to"])] as Dictionary)["door"]
		if fd.distance_to(td) > HAUL_M:
			return false
		if own != "" and (fd.distance_to(beat) > BEAT_M or td.distance_to(beat) > BEAT_M or td.distance_to(hd) > BEAT_M + 80.0):
			return false
		var d2: float = fd.distance_squared_to(here)
		if str(w["from"]) == own:
			d2 *= 0.25
		return sqrt(d2) < JOB_M and _porter_reach(c, w)
	var best: Dictionary = KTownCarry.claim(book, here, _door_of, own, str(c["id"]), {}, {"ok": on_beat, "max_d": JOB_M * 2.0})
	if not best.is_empty():
		c["job"] = best
	return best


func _door_of(id: String) -> Vector2:
	return (places[id] as Dictionary)["door"]


## a porter's load is a walk by the streets, to it and with it, each within JOB_ROUTE_M: Valapo's south quay is 270-470 m
## by the crow from the potters and warehouses over its bay and 1.2-1.5 km round by the streets, and its porters were on
## the way past the audit's 300 minutes (C6a). (A shop's own keepers still fetch its stock however far round: its shelves.)
func _porter_reach(c: Dictionary, j: Dictionary) -> bool:
	var a: Vector2 = (places[str(j["from"])] as Dictionary)["door"]
	return _route_len(c["spot"], a) <= JOB_ROUTE_M and _route_len(a, (places[str(j["to"])] as Dictionary)["door"]) <= JOB_ROUTE_M


## an open want on the book bringing stock to c's own place, from within a haul
func _claim_job_to(c: Dictionary, to: String) -> Dictionary:
	for j_v: Variant in jobs:
		var j: Dictionary = j_v
		if str(j["by"]) != "" or str(j["to"]) != to:
			continue
		if ((places[str(j["from"])] as Dictionary)["door"] as Vector2).distance_to((places[to] as Dictionary)["door"]) > HAUL_M * (2.0 if bool((places[to] as Dictionary)["store"]) else 3.0):
			continue
		if str(c["role"]) == "porter" and not _porter_reach(c, j):
			continue
		j["by"] = str(c["id"])
		c["job"] = j
		return j
	return {}


func _drop_job(c: Dictionary) -> void:
	KTownCarry.let_go(book, c.get("job", {}))
	c.erase("job")


func _fetch(c: Dictionary) -> bool:
	var j: Dictionary = c.get("job", {})
	if j.is_empty():
		return false
	var src: Dictionary = places[str(j["from"])]
	var got: float = _take(src, str(j["g"]), minf(float(j["kg"]), _carry_room(c)))
	if got <= 1e-6:
		KTownCarry.drop(book, j)
		c.erase("job")
		return false
	_bag_add(c, str(j["g"]), got)
	KTownCarry.take_up(j, got)
	c["load"] = float(c.get("load", 0.0)) + got      # (the load, apart from a basket meal of the same good)
	_assign(c, str(j["to"]), "DELIVER", 3.0)
	return true


func _deliver(c: Dictionary) -> bool:
	var j: Dictionary = c.get("job", {})
	var dst: Dictionary = places[str(c["place"])]
	var bag: Dictionary = c["bag"]
	var put_kg := 0.0
	for g: String in bag.keys():
		if j.has("g") and g != str(j["g"]):
			continue                   # (its basket meal stays in its bag)
		var q: float = _put(dst, g, minf(float(bag[g]), float(c.get("load", bag[g]))))
		if q > 0.0:
			bag[g] = float(bag[g]) - q
			c["load"] = maxf(0.0, float(c.get("load", 0.0)) - q)
			put_kg += q
			var src: Dictionary = places.get(str(j.get("from", "")), {})
			var payer: String = str(dst["till"]) if str(dst["till"]) != "" and not bool(dst["store"]) else treasury
			var payee: String = str(src.get("till", "")) if not src.is_empty() and str(src.get("till", "")) != "" and not bool(src.get("store", false)) else treasury
			if not j.get("farm", false):
				_pay(payer, payee, q * float(PRICE[g]) * 0.8, "goods in")
		if float(bag[g]) <= 1e-6:
			bag.erase(g)
	metrics["porter_trips"] = int(metrics.get("porter_trips", 0)) + (0 if bool(j.get("farm", false)) else 1)
	metrics["carried_loads"] = int(metrics.get("carried_loads", 0)) + 1
	metrics["carried_kg"] = float(metrics.get("carried_kg", 0.0)) + put_kg
	if not j.is_empty():
		KTownCarry.landed(j, put_kg)
	if bag.is_empty() or not j.has("g") or not bag.has(str(j["g"])) or float(c.get("load", 0.0)) <= 1e-6:
		c.erase("load")
		_drop_job(c)
		return false
	var g2: String = str(j["g"])
	var alt := _store_near(g2, dst["door"], float(bag[g2]))
	if alt.is_empty() or str(alt["id"]) == str(dst["id"]):
		alt = places.get(str(j.get("from", c["work"])), {})
	if alt.is_empty() or str(alt["id"]) == str(dst["id"]) or room_for(str(alt["id"]), g2) < 0.5:
		metrics["undelivered_kg"] = float(metrics.get("undelivered_kg", 0.0)) + float(bag[g2])
		_assign(c, str(alt.get("id", dst["id"])) if not alt.is_empty() else str(dst["id"]), "DELIVER", 3.0)
		return true
	_assign(c, str(alt["id"]), "DELIVER", 3.0)
	return true


func _stow(c: Dictionary, hh: Dictionary) -> void:
	if str(hh.get("shopper", "")) == str(c["id"]):
		hh["shopper"] = ""
	var bag: Dictionary = c["bag"]
	for g: String in bag.keys():
		(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + float(bag[g])
	bag.clear()


func _carry_crop(c: Dictionary) -> bool:
	var p: Dictionary = places.get(str(c["place"]), {})
	if p.is_empty() or str(p["kind"]) != "field":
		return false
	if _in_window(_hour_of(clock_min), _work_window(c)) and held(str(p["id"])).x < BASKET_KG:
		return false
	for g: String in (p["stock"] as Dictionary).keys():
		if float((p["stock"] as Dictionary)[g]) < 1.0:
			continue
		var q0: float = minf(_carry_room(c), float((p["stock"] as Dictionary)[g]))
		var dst := _store_near(g, p["door"], q0, COMMUTE_M)
		if dst.is_empty():
			continue
		var q: float = minf(q0, room_for(str(dst["id"]), g))
		if q <= 1e-6:
			continue
		c["job"] = {"id": -1, "from": str(p["id"]), "to": str(dst["id"]), "g": g, "kg": q, "by": str(c["id"]), "farm": true}
		_assign(c, str(p["id"]), "FETCH", 2.0)
		return true
	return false


func _books_totals() -> Dictionary:
	var out := {"made": {}, "used": {}, "short": short.duplicate(), "exported": {}, "imported": {}, "spoiled": {}}
	for g: String in ledger.keys():
		var L: Dictionary = ledger[g]
		(out["made"] as Dictionary)[g] = float(L["made"])
		(out["used"] as Dictionary)[g] = float(L["consumed"])
		(out["exported"] as Dictionary)[g] = float(L["exported"])
		(out["imported"] as Dictionary)[g] = float(L["imported"])
		(out["spoiled"] as Dictionary)[g] = float(L["spoiled"])
	return out


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	if not govern_enabled:
		return
	var recipes := {}
	var ins := {}
	var n_in := {}
	for id: String in _work_places:
		var rc: Dictionary = (places[id] as Dictionary)["recipe"]
		if rc.is_empty():
			continue
		var outs: Dictionary = rc["out"]
		recipes[id] = {"out": outs.keys()}
		var o_sum := 0.0
		for og: String in outs.keys():
			o_sum += float(outs[og])
		for og2: String in outs.keys():
			if not ins.has(og2):
				ins[og2] = {}
			n_in[og2] = int(n_in.get(og2, 0)) + 1
			for ig: String in (rc["in"] as Dictionary).keys():
				if ig != "water":
					ins[og2][ig] = float((ins[og2] as Dictionary).get(ig, 0.0)) + float(rc["in"][ig]) / maxf(o_sum, 1e-6)
	for og3: Variant in ins:
		for ig2: Variant in ins[og3]:
			ins[og3][ig2] = float(ins[og3][ig2]) / float(n_in[og3])
	var pos := {}
	for id2: String in _holder_ids:
		# (a field's own baskets count: a crop waiting in the field for a store in reach is the town's, and the governor
		# that left it out kept the clove gardens picking, K4)
		var st: Dictionary = (places[id2] as Dictionary)["stock"]
		for g2: String in st.keys():
			pos[g2] = float(pos.get(g2, 0.0)) + float(st[g2])
	for c_v: Variant in citizens:
		var bag: Dictionary = (c_v as Dictionary)["bag"]
		for g3: String in bag.keys():
			pos[g3] = float(pos.get(g3, 0.0)) + float(bag[g3])
	gov_k = governor.call("look", clock_min, books, recipes, ins, func(g: Variant) -> float: return float(pos.get(g, 0.0)))


# ---------------------------------------------------------------- the player at the market (the trade screen)
func _market() -> Dictionary:
	var best: Dictionary = {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "market" and str(p["till"]) != "":
			if best.is_empty() or held(id).x > held(str(best["id"])).x:
				best = p
	return best


func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty():
		return {}
	var stk: Dictionary = m["stock"]
	var goods: Array = GOODS.duplicate()
	goods.erase("water")
	var mid := str(m["id"])
	var ln: Dictionary = KTownMoney.shop_lines(goods, stk, func(g: String) -> float: return float(PRICE[g]), {"markup": SHOP_MARKUP,
		"buys": SHOP_BUYS, "room": func(g: String) -> float: return room_for(mid, g), "item": func(g: String) -> String: return "isle_" + g})
	# the ledger is kept while the market is the same one (the fullest market is the shop: another one opens its own)
	var prev: Dictionary = _shop if str(_shop.get("id", "")) == mid else {}
	_shop = KTownMoney.shop_open(kmoney, prev, {"id": mid, "name": "%s's market" % town_id.capitalize(), "keeper": "the market's traders",
		"till": str(m["till"]), "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": ln["buys"], "room": ln["room"],
		"items": ln["items"]})
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(PLAYER_STRENGTH)
	return player_inv


func book_player_trade(kind: String, good: String, n: int) -> void:
	KTownMoney.book_trade(_book, kind, good, n)
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1


func _end_of_day() -> void:
	if spoil_enabled:
		var stores: Array = []
		for id: String in _holder_ids:
			stores.append((places[id] as Dictionary)["stock"])
		var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
		for g: Variant in rot:
			_book("spoiled", str(g), float(rot[g]))
	if is_feast_day(clock_min - 1.0):
		metrics["feast_days"] += 1
	# the day's close (ktown_money): each till past a float of 20 pays the rest to the treasury as dues, then each working
	# adult's household a wage of up to 2.5 strings out of what the treasury holds over its reserve of 120
	var tills: Array = []
	for id: String in _holder_ids:
		tills.append(str((places[id] as Dictionary)["till"]))
	var earners: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult":
			earners.append("hh:" + str(c["hh"]))
	var pay: float = KTownMoney.day_close(kmoney, tills, treasury, earners, {"float": 20.0, "cap": 2.5, "reserve": 120.0})
	if pay >= 0.0:
		metrics["wage"] = pay


func _cit(id: String) -> Dictionary:
	var i: int = int(id.get_slice(".", 2)) if id.begins_with("is.cit.") else -1
	if i >= 0 and i < citizens.size():
		return citizens[i]
	return {}


# ================================================================================================================ the sea trade
## the polity's other town, as books (ktown_abstract.gd) from its own export: its people, its stocks, what its trades make
func _setup_partner() -> void:
	var others: Array = simdata.get("others", [])
	if others.is_empty():
		return
	var o: Dictionary = others[0]
	partner_id = str(o.get("id", "valapo"))
	var gk := {}
	for g: String in GOODS:
		gk[g] = {"kg": 1.0, "m3": 1.0 / float(KG_M3[g])}
	var stock := {}
	for g: String in (o.get("goods", {}) as Dictionary).keys():
		if gk.has(g):
			stock[g] = minf(float(((o["goods"] as Dictionary)[g] as Dictionary).get("total", 0.0)), 20000.0)
	for g2: String in ["iron", "kava", "fibre"]:
		stock[g2] = maxf(float(stock.get(g2, 0.0)), 1500.0)
	var people: int = int(o.get("people", 2000))
	partner = KTownAbstract.new({"id": partner_id, "name": partner_id.capitalize(), "people": people, "goods": gk,
		"store": {"cap_kg": 400000.0, "cap_m3": 900.0}, "stock": stock,
		# Valapo's trades (its smiths' bog iron, the kava gardens, the coir walks, its fishers and gardens), a worker-hour each
		"trades": {"ironworks": {"workers": 30, "shift": "day", "out": {"iron": 0.8}}, "kava": {"workers": 40, "shift": "day", "out": {"kava": 0.9}},
			"coir": {"workers": 40, "shift": "day", "out": {"fibre": 1.2}}, "fishers": {"workers": 120, "shift": "day", "out": {"fish": 9.0}},
			"gardens": {"workers": 300, "shift": "day", "out": {"taro": 6.0}}},
		"use": {"taro": 0.6, "fish": 0.35, "rice": 0.15, "pots": 0.01, "mats": 0.01, "cloves": 0.002, "cacao": 0.002},
		"spoil": {"fish": 0.18, "taro": 0.008}, "govern": GOVERN})


## the page's routes' hulls, each on its round: at the quay PORT_MIN, out SAIL_MIN to the far town, back SAIL_MIN
func _setup_ships() -> void:
	if partner == null:
		return
	var quay := _quay()
	if quay.is_empty():
		return
	var berths := {}
	for L_v: Variant in (laid.get("landings", []) as Array):
		for b_v: Variant in ((L_v as Dictionary).get("berths", []) as Array):
			berths[str((b_v as Dictionary)["key"])] = str((b_v as Dictionary)["id"])
	var k := 0
	for r_v: Variant in (simdata.get("routes", []) as Array):
		var r: Dictionary = r_v
		var hull: Dictionary = HULLS.get(str(r["id"]), HULLS["oruwa"])
		for cr_v: Variant in (r.get("carriers", []) as Array):
			var period: float = PORT_MIN + SAIL_MIN * 2.0
			# their rounds staggered (each its own arrival hour), the two lakatoi a day apart so one berth serves both
			var phase: float = 600.0 + float(k) * 1440.0 * 0.5 + _h(k, 31) * 120.0
			# a ship carrier on the shared record (KTownCarry.ship): its hold, its berth, its port the abstract town (Valapo)
			var s := KTownCarry.ship(str((cr_v as Dictionary)["id"]), float(hull["cap_kg"]), str(berths.get(str(hull["key"]), "")), [partner_id],
				{"route": str(r["id"]), "key": hull["key"], "cap_m3": hull["cap_m3"], "crew": hull["crew"], "state": "out", "period": period,
				"phase": phase, "quay": str(quay["id"]), "n": -1, "landed_far": -1, "purse0": 200.0,
				# what the town wants of Valapo's goods: its smiths', kava houses' and weavers' fortnight, no more (G1)
				"want": {"iron": 4600.0, "kava": 900.0, "fibre": 5000.0}})
			s["cargo"] = s["load"]       # the hold's load: one Dictionary under the record's name and the town's
			# where the round stands now: a ship whose arrival is past and leaving not yet is moored (its cargo the far town's)
			ships.append(s)
			k += 1
	for s_v: Variant in ships:
		_ship_state(s_v as Dictionary, true)
	_moor_hulls()


## the store (granary or warehouse) with the least food that has room for a cart's load
func _hungriest_store() -> String:
	var best := ""
	var low := INF
	for id: String in _store_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "store" or room_for(id, "rice") < 300.0 or bool(p.get("sealed", false)):
			continue
		var f := 0.0
		for g: String in ["rice", "taro", "coconut", "banana"]:
			f += float((p["stock"] as Dictionary).get(g, 0.0))
		if f < low:
			low = f
			best = id
	return best


## the town's whole stock of a good in its stores, shops and works (what a carrier's load is measured against)
## the town's own stock of a good: its holders' and what its porters carry between them on the book (step 7c: the ships'
## clove cap read the stores alone, so a load in a porter's hands at a ship's loading was bought again: G1, 130 kg)
func _town_has(g: String) -> float:
	var q := 0.0
	for id: String in _holder_ids:
		q += float(((places[id] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
	for w: Dictionary in KTownCarry.wants(book):
		if str(w["g"]) == g:
			q += float(w.get("carrying", 0.0))
	return q


## the farms' books (fields' and orchards' yields, the hamlets' own eating) and their carts' rounds
func _setup_farms() -> void:
	var crops := {}
	var nf := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "field" or bool(p.get("ward_plot", false)):
			continue                      # (a ward's plot is worked by the ward's own people, not kept in the farms' books)
		nf += 1
		for g: String in ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).keys():
			# a field's day: its crew of FIELD_POSTS for ten hours at the crop's rate
			crops[g] = float(crops.get(g, 0.0)) + float((p["recipe"] as Dictionary)["per_hour"]) * 10.0
	if nf == 0:
		return
	var gk := {}
	for g2: String in GOODS:
		gk[g2] = {"kg": 1.0, "m3": 1.0 / float(KG_M3[g2])}
	var trades := {}
	var stock := {}
	for g3: String in crops.keys():
		# a worker-hour's yield: the day's harvest over 60 hands for ten hours
		trades["fields:" + g3] = {"workers": 60, "shift": "day", "out": {g3: float(crops[g3]) / 600.0}}
		stock[g3] = float(crops[g3]) * 2.0
	farms = KTownAbstract.new({"id": "farms", "name": "the farms", "people": 900, "goods": gk, "store": {"cap_kg": 200000.0, "cap_m3": 500.0},
		"stock": stock, "trades": trades, "use": {"rice": 0.3, "taro": 0.3, "pots": 0.005, "tools": 0.003, "salt": 0.01},
		"spoil": {"taro": 0.008, "banana": 0.05}, "govern": GOVERN})
	metrics["farms_day_kg"] = crops
	# each cart to its own warehouse, the largest first (the town's quarters each fed from their own)
	var stores: Array = []
	for id2: String in _store_ids:
		if str((places[id2] as Dictionary)["kind"]) == "store" and not bool((places[id2] as Dictionary).get("sealed", false)):
			stores.append(id2)   # (a sealed store is no cart's dock)
	stores.sort_custom(func(a: String, b: String) -> bool: return float((places[a] as Dictionary).get("cap_kg", 0.0)) > float((places[b] as Dictionary).get("cap_kg", 0.0)))
	var want := {}
	for g4: String in crops.keys():
		# the town's want of each crop: two days of its eating of it (the share of the day's food a crop is)
		want[g4] = maxf(400.0, float(crops[g4]) * 2.0)
	for i in range(mini(FARM_CARTS, stores.size())):
		var period: float = CART_PORT_MIN + CART_ROAD_MIN * 2.0 + 60.0
		# a cart carrier on the shared record (KTownCarry.carrier "cart"), its far end the farms' abstract books
		var s := KTownCarry.carrier("cart", "farmcart#%d" % i, {"route": "farms", "far": "farms", "key": CART["key"], "cap_kg": CART["cap_kg"],
			"cap_m3": CART["cap_m3"], "crew": CART["crew"], "state": "out", "period": period, "phase": 300.0 + float(i) * period / float(FARM_CARTS),
			"port": CART_PORT_MIN, "road": CART_ROAD_MIN, "berth": "", "quay": str(stores[i]), "n": -1, "landed_far": -1, "purse0": 60.0,
			"brings": crops.keys(), "takes": ["pots", "tools", "salt"], "want": want, "ends": [str(stores[i]), "farms"]})
		s["cargo"] = s["load"]
		ships.append(s)
		_ship_state(s, true)


func _quay() -> Dictionary:
	var best: Dictionary = {}
	for id: String in _holder_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "quay" and (best.is_empty() or float(p.get("cap_kg", 0.0)) > float(best.get("cap_kg", 0.0))):
			best = p
	return best


## the round the ship is on at time t: n, and when it came in and leaves
func _round(s: Dictionary, t: float) -> Array:
	var n: int = int(floor((t - float(s["phase"])) / float(s["period"])))
	var arr: float = float(s["phase"]) + float(n) * float(s["period"])
	return [n, arr, arr + float(s.get("port", PORT_MIN))]


## the books at the far end of a carrier's round: Valapo for a hull, the farms for a cart
func _far(s: Dictionary) -> RefCounted:
	return farms if str(s.get("far", "")) == "farms" else partner


func _ship_state(s: Dictionary, initial: bool) -> void:
	var rd := _round(s, clock_min)
	var n: int = rd[0]
	var arr: float = rd[1]
	var leave: float = rd[2]
	var here: bool = clock_min >= arr and clock_min < leave
	if initial:
		s["n"] = n
		s["state"] = "here" if here else "out"
		if here:
			_ship_arrives(s, arr, true)
		return
	# its load for the far end taken aboard before it casts off (a hand-over seen at the quay, not a vanishing)
	if str(s["state"]) == "here" and clock_min >= float(s.get("t_leave", INF)) - LOAD_MIN and int(s.get("loaded_n", -9)) != int(s["n"]):
		s["loaded_n"] = int(s["n"])
		_ship_load(s)
	if str(s["state"]) == "here" and clock_min >= float(s.get("t_leave", INF)):
		_ship_leaves(s)
	if str(s["state"]) != "here":
		# at the far town half way round: it lands what it took out and loads what it brings back
		var far_t: float = float(s.get("t_leave", -INF)) + float(s.get("road", SAIL_MIN))
		if int(s["landed_far"]) != int(s["n"]) and clock_min >= far_t and float(s.get("t_leave", -INF)) > -INF:
			_ship_at_far(s)
		if here and n != int(s["n"]):
			s["n"] = n
			_ship_arrives(s, arr, false)


func _ship_arrives(s: Dictionary, arr: float, initial: bool) -> void:
	if str(s.get("far", "")) == "farms":
		var dock := _hungriest_store()
		if dock != "":
			s["quay"] = dock               # the cart goes in to the quarter whose store holds least
	s["state"] = "here"
	s["t_arrive"] = arr
	s["t_leave"] = arr + float(s.get("port", PORT_MIN))
	if initial and (s["cargo"] as Dictionary).is_empty():
		# (the one moored as the town is entered came in laden from the far town: its round's return cargo)
		_load_far(s)
	if str(s.get("far", "")) == "farms":
		metrics["cart_arrivals"] = int(metrics.get("cart_arrivals", 0)) + 1
	else:
		metrics["ship_arrivals"] += 1
	for g: String in (s["cargo"] as Dictionary).keys():
		_book("imported", g, float((s["cargo"] as Dictionary)[g]))
	var ca := "ship:" + str(s["id"])
	if not bool(kmoney.call("has", ca)):
		kmoney.call("account", {"id": ca, "owner": str(s["id"]), "kind": "caravan", "currency": CURRENCY, "settlement": "sea", "name": "the %s's purse" % str(s["route"])})
	kmoney.call("mint", ca, int(round(float(s["purse0"]) * KMoney.MINOR)), "a ship's purse")
	_trade(s)
	_moor_hulls()


func _ship_load(s: Dictionary) -> void:
	# what it came for, from the quay's stock (the porters keep the quay stocked: QUAY_KEEP)
	var quay: Dictionary = places[str(s["quay"])]
	var acct := "ship:" + str(s["id"])
	for g: String in (s.get("takes", ["cloves", "cacao", "pots", "mats", "rice"]) as Array):
		var q: float = minf(float((quay["stock"] as Dictionary).get(g, 0.0)) - float((quay["keep"] as Dictionary).get(g, 0.0)) * (1.0 if str(s.get("far", "")) == "farms" else 0.0), _hold_room(s, g))
		if str(s.get("far", "")) == "farms":
			q = minf(q, 40.0)
		q = minf(q, _bal(acct) / maxf(float(PRICE[g]) * 1.05, 0.01))
		if q < 1.0:
			continue
		var got: float = _take(quay, g, q)
		(s["cargo"] as Dictionary)[g] = float((s["cargo"] as Dictionary).get(g, 0.0)) + got
		_pay(acct, treasury, got * float(PRICE[g]) * 1.05, "ship buys")


func _ship_leaves(s: Dictionary) -> void:
	var acct := "ship:" + str(s["id"])
	s["state"] = "out"
	metrics["ship_departures" if str(s.get("far", "")) != "farms" else "cart_departures"] = int(metrics.get("ship_departures" if str(s.get("far", "")) != "farms" else "cart_departures", 0)) + 1
	for g2: String in (s["cargo"] as Dictionary).keys():
		_book("exported", g2, float((s["cargo"] as Dictionary)[g2]))
	if str(s.get("far", "")) == "farms":
		# the farms are the crown's and the nobles' land: of what the carts took in town, the rents come back to the treasury
		var earned: float = _bal(acct) - float(s.get("purse0", 0.0))
		if earned > 0.0:
			_pay(acct, treasury, earned * FARM_RENT, "the farms' rents")
	kmoney.call("burn", acct, int(kmoney.call("balance", acct)), "a ship gone")
	_moor_hulls()


func _ship_at_far(s: Dictionary) -> void:
	s["landed_far"] = int(s["n"])
	var cargo: Dictionary = s["cargo"]
	for g: String in cargo.keys():
		var landed: float = float(_far(s).call("land", g, float(cargo[g]), clock_min))
		cargo[g] = float(cargo[g]) - landed
		if float(cargo[g]) <= 1e-6:
			cargo.erase(g)
	_load_far(s)
	metrics["voyages_landed"] += 1


## the far town's load: what Kautoa wants of it (iron for the smiths, kava, coir, its taro and fish), as far as it can
## spare (over three days of its own use) and the hold takes
func _load_far(s: Dictionary) -> void:
	var far := _far(s)
	s["bill_kg"] = 0.0                # the voyage's bill (what the far town says it loaded), and what it fell short by
	s["short_kg"] = 0.0
	var brings: Array = s.get("brings", ["iron", "kava", "fibre", "taro", "fish"])
	var dock: Dictionary = places.get(str(s["quay"]), {})
	for g: String in brings:
		var spare: float = float(far.call("available", g)) - float((far.get("use") as Dictionary).get(g, 0.0)) * float(far.get("people")) * 3.0
		var q: float = minf(spare, _hold_room(s, g)) * (0.5 if g in ["taro", "fish"] and far == partner else 1.0)
		# what the town wants of it: no more than its stores (the dock's quarter) have room and need for (G1)
		if not dock.is_empty() and far == partner:
			var want: float = float((s.get("want", {}) as Dictionary).get(g, INF))
			q = minf(q, maxf(0.0, want - float(_town_has(g))))
		if far == farms:
			var staples := 0.0
			for g5: String in ["rice", "taro", "coconut", "banana"]:
				staples += _town_has(g5)
			# (each staple judged by its own: the ward plots' taro kept the total over the target while the rice, which no field
			# here grows, ran out of the shops by day 4)
			if staples > FOOD_TARGET and _town_has(g) > maxf(200.0, float((ledger.get(g, {}) as Dictionary).get("opening", 0.0))):
				q = 0.0
		if far == farms:
			q = minf(q, float(s["cap_kg"]) / float(brings.size()) * 1.6)
			# each staple no more than its stores' usual stock again and a bit (what is afloat counted) (a staple the town eats little of, Valapo's
			# bananas, was brought as much of as its rice and piled up: G1)
			var usual: float = maxf(200.0, float((ledger.get(g, {}) as Dictionary).get("opening", 0.0)))
			var afloat := 0.0
			for s3: Dictionary in ships:
				afloat += float((s3["cargo"] as Dictionary).get(g, 0.0))
			q = minf(q, maxf(0.0, usual * 2.2 - _town_has(g) - afloat))
			if g in ["cloves", "cacao"]:
				var aboard := 0.0
				for s2: Dictionary in ships:
					if s2 != s:
						aboard += float((s2["cargo"] as Dictionary).get(g, 0.0))
				# (and what the porters are carrying to the quay: two loads in hand were not counted, and a cart's 100 kg came
				# in on top of them, cloves 159 kg in the audit's G1 once the venues' posts had moved the porters' rounds)
				for c_v: Variant in citizens:
					aboard += float(((c_v as Dictionary)["bag"] as Dictionary).get(g, 0.0))
				q = minf(q, maxf(0.0, 100.0 - _town_has(g) - aboard))   # (the spice the ships take out: no more than they will)
		if q < 5.0:
			continue
		var got: float = float(far.call("draw", g, q, clock_min))
		(s["cargo"] as Dictionary)[g] = float((s["cargo"] as Dictionary).get(g, 0.0)) + got
		# short weight (hook 4): the far town bills the ship for more than it loaded; the town's own books see only what lands
		var sk: float = float(s.get("skim", 0.0))
		var billed: float = got / (1.0 - sk) if sk > 0.0 else got
		s["bill_kg"] = float(s["bill_kg"]) + billed
		s["short_kg"] = float(s["short_kg"]) + billed - got
	s["skim"] = 0.0


## at the quay: the ship sells its cargo into the quay's bins as far as they have room (the treasury pays), the rest stays
## aboard; every kilo and shell moved between two books
func _trade(s: Dictionary) -> void:
	var quay: Dictionary = places[str(s["quay"])]
	var acct := "ship:" + str(s["id"])
	for g: String in (s["cargo"] as Dictionary).keys():
		var q: float = minf(float((s["cargo"] as Dictionary)[g]), room_for(str(quay["id"]), g))
		q = minf(q, _bal(treasury) / maxf(float(PRICE[g]) * 0.85, 0.01))
		if q <= 1e-6:
			continue
		(s["cargo"] as Dictionary)[g] = float((s["cargo"] as Dictionary)[g]) - q
		_put(quay, g, q)
		_pay(treasury, acct, q * float(PRICE[g]) * 0.85, "ship's goods")
	metrics["ship_trades"] += 1


func _moor_hulls() -> void:
	if harbour == null:
		return
	var on := {}
	for s_v: Variant in ships:
		var s: Dictionary = s_v
		if str(s["berth"]) != "" and str(s["state"]) == "here":
			on[str(s["berth"])] = true
	for s_v: Variant in ships:
		var b: String = str((s_v as Dictionary)["berth"])
		if b != "":
			harbour.call("set_moored", b, on.has(b))


## the ship moored for the audit's hand-overs: its cargo lies at the quay's door
func _serai() -> Dictionary:
	return _quay()


# ================================================================================================================ the clock
func jump_to(day: float, hour: float) -> void:
	(play.get("kids") as Dictionary).clear()
	var t := day * 1440.0 + hour * 60.0
	if t < clock_min:
		clock_min = t
		for c_v: Variant in citizens:
			_choose_task(c_v as Dictionary)
			_arrive_now(c_v as Dictionary)
		return
	step_minutes(t - clock_min)


func _arrive_now(c: Dictionary) -> void:
	var walk: float = float(c["t1"]) - float(c["t0"])
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = float(c["task_end"]) - walk
	c["path"] = [c["spot"], c["spot"]]


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm: float = minf(SLICE_MIN, left)
		_slice(dtm)
		left -= dtm


func _slice(dtm: float) -> void:
	clock_min += dtm
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		KTownNeeds.decay(c["needs"], dtm)
		if clock_min >= float(c["task_end"]):
			_complete(c)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
		if hooks != null:
			hooks.call("hour", self)
		if partner != null:
			partner.call("hour", clock_min, 1.0)
		if farms != null:
			farms.call("hour", clock_min, 1.0)
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_end_of_day()
		if hooks != null:
			hooks.call("dawn", self)
		if partner != null:
			partner.call("night", clock_min)
		if farms != null:
			farms.call("night", clock_min)
	for s_v: Variant in ships:
		_ship_state(s_v as Dictionary, false)


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	if not _sq_trees_checked:
		_sync_square_trees()
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	var u0 := Time.get_ticks_usec()
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - clock_was) > 1.0e-7
	if time_moves and dt > 1e-4 and clock_min - clock_was < 5.0:
		_mps = lerpf(_mps, (clock_min - clock_was) / dt, 0.1)
	var u1 := Time.get_ticks_usec()
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
	metrics["us_step"] = lerpf(float(metrics.get("us_step", 0.0)), float(u1 - u0), 0.05)
	metrics["us_embody"] = lerpf(float(metrics.get("us_embody", 0.0)), float(Time.get_ticks_usec() - u1), 0.05)


## the sim's pace cap: a town this size steps at most this many sim minutes a real second (the host's clock waits)
func clock_cap() -> float:
	return 240.0


# ================================================================================================================ the host's panel
## the Ring Sea's air: 24-30 °C round the day (the isle demo's climate), the sun's warmth on top by day
func _air_c() -> Vector2:
	var h: float = fposmod(clock_min, 1440.0) / 60.0
	var air: float = 27.0 + 3.0 * sin((h - 9.0) / 24.0 * TAU)
	var sun: float = air + (5.0 * maxf(0.0, sin((h - 6.0) / 12.0 * PI)) if h > 6.0 and h < 18.0 else 0.0)
	return Vector2(air, sun)


func heat_summary() -> Dictionary:
	var a := _air_c()
	return {"air_c": a.x, "sun_c": a.y, "hot": 0, "cold": 0, "struck": 0, "seeking": 0, "year_day": fposmod(clock_min / 1440.0, 360.0)}


func heat_row(h: float, felt: float, where: String) -> Dictionary:
	return {"value": snappedf(h, 0.02), "label": EsperClimate.label(h), "air_c": snappedf(_air_c().x, 0.5), "felt_c": snappedf(felt, 0.5), "where": where}


func raider_actors() -> Array:
	return []


func _caravan_pose(_cv: Variant, _i: int, _t: float) -> Dictionary:
	return {"on": false}


# ================================================================================================================ poses
func citizen_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var rs: Dictionary = c.get("rise", {})
	if seats != null and not rs.is_empty() and t < float(rs["until"]) and (seats.get("by_id") as Dictionary).has(str(rs["id"])):
		var st: Vector3 = seats.call("stand_spot", str(rs["id"]))
		return {"pos": Vector2(st.x, st.z), "yaw": float(seats.call("facing", str(rs["id"]))), "moving": false, "outdoor": true,
			"seat": str(rs["id"]), "purpose": str(rs["purpose"]), "rise_t": (t - float(rs["from"])) / maxf(_mps, 1e-4)}
	if t < float(c["t0"]):
		return {"pos": c["path"][0] if (c["path"] as Array).size() > 0 else c["spot"], "yaw": KTownFacing.leg(c["path"], 0, float(c.get("face", 0.0))),
			"moving": false, "outdoor": true}
	if t < float(c["t1"]) and (c["path"] as Array).size() >= 2:
		var path: Array = c["path"]
		var s: float = (t - float(c["t0"])) * float(c.get("speed", WALK_M_MIN))
		var acc := 0.0
		for i in range(path.size() - 1):
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var sl: float = a.distance_to(b)
			if acc + sl >= s:
				var q: Vector2 = a.lerp(b, (s - acc) / maxf(sl, 1e-6))
				var d: Vector2 = (b - a).normalized()
				return {"pos": q, "yaw": atan2(d.x, d.y), "moving": true, "outdoor": true}
			acc += sl
	if seats != null and c.has("seat"):
		return {"pos": c["spot"], "yaw": float(seats.call("facing", str(c["seat"]))), "moving": false, "outdoor": true, "seat": str(c["seat"]),
			"purpose": str(c.get("seat_for", "relax")), "sat_t": (t - float(c["t1"])) / maxf(_mps, 1e-4)}
	var p: Dictionary = places.get(str(c["place"]), {})
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT"]
	return {"pos": c["spot"], "yaw": float(c.get("face", 0.0)), "moving": false, "outdoor": not indoor}


func seat_present() -> int:
	if seats == null:
		return 0
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var act := str(c["act"])
		var p: Dictionary = places.get(str(c["place"]), {})
		if c.has("seat") or not SEAT_FOR.has(act) or p.is_empty() or bool(p.get("outdoor", false)):
			continue
		var sid := str(seats.call("find", str(SEAT_FOR[act]), Vector3((p["door"] as Vector2).x, 0.0, (p["door"] as Vector2).y), str(c["place"]), 40.0))
		if sid == "" or not bool(seats.call("claim", sid, str(c["id"]))):
			continue
		if c.has("slot"):
			KTownPlaces.release_slot(p, int(c["slot"]))
			c.erase("slot")
		_stand_release(c)
		var st3: Vector3 = seats.call("stand_spot", sid)
		var target := Vector2(st3.x, st3.z)
		c["seat"] = sid
		c["seat_for"] = str(SEAT_FOR[act])
		c["spot"] = target
		c["pos"] = target
		var path: Array = c["path"]
		if clock_min < float(c["t1"]) and path.size() >= 2:
			path[path.size() - 1] = target
		else:
			c["path"] = [target, target]
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)
		n += 1
	return n


func seat_report() -> Dictionary:
	if seats == null:
		return {"seats": 0}
	var r: Dictionary = seats.call("report")
	var sat := 0
	var wrong: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if c.has("seat") and clock_min >= float(c["t1"]):
			sat += 1
			if str(((seats.get("by_id") as Dictionary)[str(c["seat"])] as Dictionary)["by"]) != str(c["id"]):
				wrong.append(str(c["id"]))
	r["wrong"] = wrong
	r["sat"] = sat
	r["audit"] = seats.call("audit")
	return r


func off_bed_sleepers() -> int:
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" and clock_min >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(c["bed"]) > 0.5:
				n += 1
	return n


# ================================================================================================================ talk and status
func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	var p: Dictionary = places.get(str(c["place"]), {})
	var pname: String = _place_name(p)
	var moving: bool = clock_min < float(c["t1"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "SIM CITIZEN", "name": str(c["name"]),
		"subtitle": "%s · %s · %s" % [str(c["role"]).capitalize(), str(c["tier"]).replace("_", " "), str(c["age"])],
		"activity_code": ("WALK -> " + str(c["act"])) if moving else str(c["act"]),
		"activity_text": ("Walking to %s (%s)" % [pname, str(c["act"]).to_lower()]) if moving else ("%s at %s" % [str(c["act"]).capitalize(), pname]),
		"household_summary": "%s · %d in the house · purse %.1f shells" % [str(hh["surname"]), (hh["members"] as Array).size(), _bal("hh:" + str(hh["id"]))],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [],
		"need_bars": [
			{"label": "Food", "pct": snappedf(float(n["eat"]) * 100.0, 5.0)}, {"label": "Water", "pct": snappedf(float(n["drink"]) * 100.0, 5.0)},
			{"label": "Sleep", "pct": snappedf(float(n["sleep"]) * 100.0, 5.0)}, {"label": "Social", "pct": snappedf(float(n["social"]) * 100.0, 5.0)},
			{"label": "Rest", "pct": snappedf(float(n["rest"]) * 100.0, 5.0)}],
	}


func _place_name(p: Dictionary) -> String:
	if p.is_empty():
		return "?"
	var nm: String = str(p.get("name", ""))
	if nm != "" and not nm.begins_with("site_"):
		return nm
	match str(p["kind"]):
		"house":
			return "a house"
		"field":
			return "the gardens"
		"square":
			return "the green"
	return str(p.get("key", p["kind"])).replace("ie-", "the ").replace("_", " ")


func get_talk_actions(ci: int) -> Array:
	if ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		return [{"id": "trade", "label": "Trade", "tip": "Buy and sell at the market: its stock, its prices, your purse"}]
	return []


func _is_market_hand(c: Dictionary) -> bool:
	var w: Dictionary = places.get(str(c.get("work", "")), {})
	return not w.is_empty() and str(w["kind"]) == "market"


func do_talk_action(ci: int, id: String) -> Dictionary:
	if id == "trade" and ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		var m := _market()
		trade_requested.emit(str(m.get("id", "")))
	return {"line": ""}


func talk_index_for(npc_id: String) -> int:
	if crowd == null:
		return -1
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		if str((npcs[i] as Dictionary).get("id", "")) == npc_id and _slot_to_cit.has(i):
			return int(str(_slot_to_cit[i]).get_slice(".", 2))
	return -1


func hero_index(_hero: String) -> int:
	return -1


# ================================================================================================================ embodiment
## what the crowd has the isles' people do where they stand (krator/sim_crowd.gd, doing_of): for each act, and for WORK by the
## place's key or its kind. An act that is not here is stood through; the seated have their seat's clip
const DOING := {
	"SOCIALIZE": {"act": "SOCIALIZE"}, "RELAX": {"act": "RELAX"}, "DRINK": {"act": "DRINK"}, "BUY": {"act": "BUY"}, "DOLE": {"act": "BUY"}, "FEAST": {"act": "FESTIVAL"},
	"PLAY": {"act": "SOCIALIZE"},      # (at PLAY they would jump on the spot)
	"FETCH": {"act": "LOAD"}, "DELIVER": {"act": "STORE"}, "STOW": {"act": "STORE"}, "market": {"act": "SELL"}, "pens": {"act": "FEED", "furniture": "trough"},
	"field:taro": {"act": "FARM", "trade": "farmhands and ploughmen"}, "field:rice": {"act": "FARM"},
	"field:banana": {"act": "FARM", "trade": "orchardmen"}, "field:coconut": {"act": "FARM", "trade": "orchardmen"},
	"field:cloves": {"act": "FARM", "trade": "orchardmen"}, "field:cacao": {"act": "FARM", "trade": "orchardmen"},
}
## what there is to look at where they stand (krator/sim/town/ktown_facing.gd): the pens' sty, hen house and duck pond, and at the markets
## the sacks laid there; a field's rows run away from its front
const FACING := {"ie-pens": [[-4.0, -1.4], [3.4, -2.4], [4.0, 3.2]], "field": 0.0}
var facing := KTownFacing.new(FACING)


const KID_SEED := 12448      # (one child in twenty is drawn without hair: none of these)


## which of the bodies may be a citizen's: a key of _pool_groups
func _body_for(c: Dictionary) -> String:
	return "child/%s" % c["body"] if str(c["age"]) == "child" else "grown"


## who is drawn, and on which body: the nearest DRAWN of those for whom one of their kind is free. Whoever is drawn already keeps
## the body they have; a child who comes in has the free one nearest its years
func _hand_out(cands: Array, count: int) -> Dictionary:
	var slots := {}
	for i in range(count):
		(slots.get_or_add(_pool_groups[i], []) as Array).append(i)
	var near := {}
	var n := 0
	for cand: Array in cands:
		var g := _body_for(_cit(str(cand[1])))
		var them: Array = near.get_or_add(g, [])
		if n < DRAWN and them.size() < (slots.get(g, []) as Array).size():
			them.append(cand)
			n += 1
	var out := {}
	for g: String in near.keys():
		var kept: Dictionary = KratorSimCrowdScript.keep_bodies(_slot_to_cit, near[g], slots.get(g, []))
		out.merge(kept if g == "grown" else _by_years(kept, slots.get(g, [])))      # (none of its bodies stands yet while the crowd is being made)
	return out


func _by_years(kept: Dictionary, slots: Array) -> Dictionary:
	var npcs: Array = crowd.get("npcs")
	var out := {}
	var fresh: Array = []
	for i: int in kept:
		if str(_slot_to_cit.get(i, "")) == kept[i]:
			out[i] = kept[i]
		else:
			fresh.append(kept[i])
	var free := slots.filter(func(i: int) -> bool: return not out.has(i))
	for id: String in fresh:
		var years: float = _cit(id)["years"]
		var off := func(i: int) -> float: return absf(float((npcs[i] as Dictionary)["age"]) - years) if (npcs[i] as Dictionary).get("age") != null else 0.0
		var best: int = free[0]
		for i: int in free:
			if off.call(i) < off.call(best):
				best = i
		out[best] = id
		free.erase(best)
	return out


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var sd := 9000
	for i in range(POOL_TOWN):
		_pool_groups[i] = "grown"
		sd += 37
		var lk: Array = LOOKS[i % LOOKS.size()]
		specs.append({"id": "IsleTown_%02d" % i, "people": lk[0], "tier": lk[1], "body": "mpfb_male" if i % 2 == 0 else "mpfb_female", "seed": sd,
			"group": "town", "schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 0, 0), 5.0)]}})
	for i in range(POOL_KIDS * 2):
		var body: String = "mpfb_male" if i % 2 == 0 else "mpfb_female"
		_pool_groups[specs.size()] = "child/%s" % body
		specs.append({"id": "IsleChild_%02d" % i, "people": "islanders", "tier": LOOKS[i % LOOKS.size()][1], "body": body, "seed": KID_SEED + 37 * i,
			"age": KID_AGES[(i >> 1) % KID_AGES.size()], "group": "town", "schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 0, 0), 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", FAR_MESH_M)
	crowd.set("will_do", DOING.values())


func _update_embodiment(viewer: Vector3, dt: float, reassign: bool) -> void:
	if crowd == null:
		return
	var vp := Vector2(viewer.x, viewer.z)
	var npcs: Array = crowd.get("npcs")
	if reassign:
		var cands: Array = []
		var outdoor := 0
		# (only those near: a 200 m box round the viewer, by the citizens' last spot; the walk's own position for the rest)
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			var sp: Vector2 = c["spot"]
			if absf(sp.x - vp.x) > 260.0 and absf(sp.y - vp.y) > 260.0 and (c["path"] as Array).is_empty():
				continue
			var cp := citizen_pos(c)
			if not bool(cp["outdoor"]):
				continue
			outdoor += 1
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if (play.get("kids") as Dictionary).has(c["id"]):
				d = minf(d, (play.get("kids")[c["id"]]["pos"] as Vector2).distance_to(vp))      # (one who has run up to the viewer stays drawn)
			if d < EMBODY_RADIUS:
				cands.append([d, c["id"]])
		metrics["outdoor"] = outdoor
		cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		_slot_to_cit = _hand_out(cands, npcs.size())
		metrics["rigged"] = _slot_to_cit.size()
		metrics["embodied_hidden"] = maxi(0, cands.size() - _slot_to_cit.size())
	var at_play := {}
	var others := _on_foot()
	for i: int in _slot_to_cit.keys():
		if i >= npcs.size():
			continue
		var e: Dictionary = npcs[i]
		var c2 := _cit(str(_slot_to_cit[i]))
		if c2.is_empty():
			continue
		var cp2 := citizen_pos(c2)
		var w := _at_play(i, e, c2, cp2)
		e["idle_clip"] = "idle"
		e.erase("seat_h")
		if e.has("walk_own"):
			e["move_clip"] = "walk"
			e["walk_speed"] = e["walk_own"]
		var there: bool = clock_min >= float(c2["t1"]) and bool(cp2["outdoor"]) and not cp2.has("seat")
		var place: Dictionary = places.get(str(c2["place"]), {}) if there else {}
		e["doing"] = KratorSimCrowdScript.doing_of(c2, place, DOING) if there else {}
		if str(e["doing"].get("act", "")) == "DRINK" and str(c2["age"]) == "child":
			e["doing"] = {"act": "DRINK", "furniture": "well"}         # (water: the Islanders' own drink is kava)
		if cp2.has("seat") and seats != null:
			var sid2 := str(cp2["seat"])
			var st_t: float = float(cp2["rise_t"]) if cp2.has("rise_t") else float(cp2["sat_t"])
			var legs: float = KSeats.legs_of(e["fig"]) if KratorSimCrowdScript.is_child(e) else 1.0
			var fr: Dictionary = seats.call("rise" if cp2.has("rise_t") else "frame", sid2, str(cp2["purpose"]), st_t, legs)
			e["exact_y"] = true
			e["world_pos"] = fr["pos"]
			e["yaw"] = float(fr["yaw"])
			e["seat_h"] = fr["seat_h"]
			e["moving"] = false
			e["idle_clip"] = str(fr["clip"])
			continue
		var pos2: Vector2 = cp2["pos"]
		e["exact_y"] = false
		e["world_pos"] = Vector3(pos2.x, ground.call("height_at", pos2.x, pos2.y), pos2.y)
		e["moving"] = bool(cp2["moving"]) and time_moves
		if not w.is_empty():
			at_play[str(c2["id"])] = w                     # (put where it has run to, and turned, by _run_about)
			continue
		if bool(e["moving"]):
			e["yaw"] = float(cp2["yaw"])
		else:
			facing.stand(i, float(cp2["yaw"]), place, pos2, str(c2["act"]))
		others.append([pos2, Vector2(sin(float(e["yaw"])), cos(float(e["yaw"]))) * WALK_M_MIN * _mps if bool(e["moving"]) else Vector2.ZERO])
	facing.turn(npcs, _slot_to_cit, dt)
	_run_about(npcs, at_play, others, dt)
	crowd.call("step_external_pool", dt, viewer, _slot_to_cit)


# ---------------------------------------------------------------------------------------------------- the children at play
## a drawn child at play as krator/kplay.gd has it: its own spot, how fast it runs, how long it has and where it may go. {}: not
## at play, nor still running after what the sim has it doing next
func _at_play(slot: int, e: Dictionary, c: Dictionary, cp: Dictionary) -> Dictionary:
	var on: bool = str(c["act"]) == "PLAY" and clock_min >= float(c["t1"])
	if not KratorSimCrowdScript.is_child(e) or not (on or (play.get("kids") as Dictionary).has(c["id"])):
		return {}
	if not e.has("jog"):
		e["jog"] = float((e["fig"] as Node).call("loco_natural_speed", "ual_jog"))
		e["walk_own"] = e["walk_speed"]
	if float(e["jog"]) <= 0.0:
		return {}
	var w := {"slot": slot, "home": cp["pos"], "yaw": cp["yaw"], "speed": float(e["jog"]) * float(e["cadence_jitter"]), "over": not on,
		"still": bool(e.get("talking", false)), "faces": e["yaw"]}
	if on:
		var g := _playground(str(c["place"]))
		w["left"] = (float(c["task_end"]) - clock_min) / maxf(_mps, 1e-4)
		w["goals"] = g["goals"]
		w["clear"] = _can_run.bind(g["boxes"], c["spot"])
	return w


## the drawn children at play, put where they have run to. What the sim has of them stays: on their spots, for as long as they play
func _run_about(npcs: Array, who: Dictionary, others: Array, dt: float) -> void:
	play.call("step", dt if time_moves else 0.0, who, others)
	for cid: String in who:
		var k: Dictionary = (play.get("kids") as Dictionary).get(cid, {})
		if k.is_empty():
			continue                                     # (it is back with its walk)
		var w: Dictionary = who[cid]
		var e: Dictionary = npcs[int(w["slot"])]
		var at: Vector2 = k["pos"]
		if bool(w["still"]):
			k["yaw"] = w["faces"]                        # (the crowd turns it to whoever it talks with)
		e["exact_y"] = true
		e["world_pos"] = Vector3(at.x, ground.call("height_at", at.x, at.y), at.y)
		e["yaw"] = float(k["yaw"])
		e["moving"] = float(k["v"]) > 0.3 and time_moves
		e["move_clip"] = "ual_jog"
		e["walk_speed"] = e["jog"]
		e["doing"] = {} if bool(e["moving"]) else DOING["PLAY"]


## the player and whoever goes with them, for the children not to run into (the group whose feet tread the grass down)
func _on_foot() -> Array:
	var out: Array = []
	for n: Node in get_tree().get_nodes_in_group(&"k_trampler") if is_inside_tree() else []:
		if n is Node3D and (n as Node3D).is_visible_in_tree():
			out.append([Vector2((n as Node3D).global_position.x, (n as Node3D).global_position.z), Vector2.ZERO])
	return out


## where children can run about on a place: points a stride apart on dry ground clear of the houses, inside its outline (a disc
## of 10 m where it has none) and PLAY_R of its middle; and the houses round it, each [middle, turn, box]
func _playground(pid: String) -> Dictionary:
	if _grounds.has(pid):
		return _grounds[pid]
	var p: Dictionary = places[pid]
	var mid: Vector2 = p["centre"]
	var outline := PackedVector2Array()
	for g_v: Variant in (laid.get("greens", []) as Array):
		var line := PackedVector2Array(((g_v as Dictionary)["poly"] as Array).map(func(q: Variant) -> Vector2: return Vector2(float(q[0]), float(q[1]))))
		if Geometry2D.is_point_in_polygon(mid, line):
			outline = line
			break
	var own := str((p.get("lot", {}) as Dictionary).get("id", ""))       # (a paved square is a lot itself)
	var boxes: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var at := Vector2(float(L["x"]), float(L["z"]))
		var half := Vector2(float(L.get("w", 8.0)), float(L.get("d", 8.0))) * 0.45
		if str(L["id"]) != own and at.distance_to(mid) < PLAY_R * 1.5 + half.length():
			boxes.append([at, float(L.get("ry", 0.0)), AABB(Vector3(-half.x, -1.0, -half.y), Vector3(half.x * 2.0, 2.0, half.y * 2.0))])
	var goals := PackedVector2Array()
	var rng := KRand.Stream.new(KRand.hash_ints(seed, [hash(pid), 23]))
	for x in range(-10, 11):
		for z in range(-10, 11):
			var q := mid + (Vector2(x, z) + Vector2(rng.range_f(-0.25, 0.25), rng.range_f(-0.25, 0.25))) * (PLAY_R / 10.0)
			if q.distance_to(mid) > (10.0 if outline.is_empty() else PLAY_R) or not (outline.is_empty() or Geometry2D.is_point_in_polygon(q, outline)):
				continue
			if float(ground.call("height_at", q.x, q.y)) > 0.3 and not boxes.any(func(b: Array) -> bool: return _in_box(b, q, 0.4)):
				goals.append(q)
	_grounds[pid] = {"goals": goals, "boxes": boxes}
	return _grounds[pid]


static func _in_box(b: Array, q: Vector2, by: float) -> bool:
	var l := (q - (b[0] as Vector2)).rotated(b[1])
	return (b[2] as AABB).grow(by).has_point(Vector3(l.x, 0.0, l.y))


## can a child run straight from a to b: past no house (`boxes`; not one its own spot is on, as a monument's steps), over level
## ground, with nothing solid in the way (a tree, a wall, a stall). From inside something it cannot: there it stays where it is
func _can_run(a: Vector2, b: Vector2, boxes: Array, home: Vector2) -> bool:
	for B: Array in boxes:
		var p := (a - (B[0] as Vector2)).rotated(B[1])
		var q := (b - (B[0] as Vector2)).rotated(B[1])
		if (B[2] as AABB).intersects_segment(Vector3(p.x, 0.0, p.y), Vector3(q.x, 0.0, q.y)) != null and not _in_box(B, home, 0.0):
			return false
	var m := (a + b) * 0.5
	var ya: float = ground.call("height_at", a.x, a.y)
	var yb: float = ground.call("height_at", b.x, b.y)
	var ym: float = ground.call("height_at", m.x, m.y)
	if absf(yb - ya) > 0.1 + 0.3 * a.distance_to(b) or absf(ym - (ya + yb) * 0.5) > 0.35 or minf(ym, minf(ya, yb)) < 0.3:
		return false
	if _runner == null:
		_runner = PhysicsShapeQueryParameters3D.new()
		var ball := SphereShape3D.new()
		ball.radius = 0.3
		_runner.shape = ball
	_runner.transform = Transform3D(Basis(), Vector3(a.x, ya + 0.65, a.y))
	_runner.motion = Vector3(b.x - a.x, yb - ya, b.y - a.y)
	var space := get_world_3d().direct_space_state
	return space.cast_motion(_runner)[0] > 0.999 and space.intersect_shape(_runner, 1).is_empty()      # (a cast passes over what it begins in)


func format_sim_hud() -> String:
	var r := get_ledger_report()
	var here := 0
	for s_v: Variant in ships:
		if str((s_v as Dictionary)["state"]) == "here":
			here += 1
	return "%s sim: %d people, %d outdoors (%d drawn), %d ships at the quay of %d, meals %d, purchases %d%s, ledger %s (goods %.4f, money %.4f)" % [
		town_id.capitalize(), citizens.size(), int(metrics["outdoor"]), int(metrics["rigged"]), here, ships.size(), int(metrics["meals"]),
		int(metrics["purchases"]), ", the market feast" if _feast_now(_hour_of(clock_min)) else "", "ok" if bool(r["ok"]) else "OFF",
		float(r["max_abs_residual"]), float(r["money_residual"])]
