extends Node3D
## Esper's simulation (settlements/esper/PLAN.md section 6, stage E3), on Skywatch's model (godot/skywatch/sw_sim_layer.gd):
## every record a Dictionary, every change to a stock or a purse booked, poses a pure function of the clock.
##   places      from the laid lots (godot/data/esper/esper-laid.json): houses with beds, workshops with recipes, shops,
##               the serais (rentable beds, fodder, water, the caravans' dock), the well and the tanks, the fields, the
##               gate and wall posts, the refugees' tents
##   nav         a graph on core/city's streets, the gates, a path round the wall outside it and the two tracks out
##   citizens    the houses' households (the layout's census) and the lancers, each with a home, a bed, a work place, a
##               shift, needs (eat, drink, sleep, social, rest), a purse and a pantry shared with the household
##   economy     goods with a ledger: opening + made + imported - exported - consumed - spoiled - stolen = closing, per good
##               and for the money, to the hundredth (get_ledger_report)
##   caravans    camel trains down the north track (Eidolon) and up the valley track (the Bowl), halting at the serai,
##               trading, leaving; the camels in file at >= 4.8 m (sequential headway, pitfalls 19)
##   embodiment  krator/sim_crowd.gd's external pool: the citizens outdoors nearest the viewer drawn rigged, the rest not
##               drawn at all (no placeholder boxes: box_npcs_vis is 0 by construction)
## The raids (E4) book their take as `stolen` through the same ledger (es_raids section below).
## GOODS ON CARRIERS, MONEY ON ACCOUNTS (2026-12-12, the owner: "audit esper and implement sim to similar level", as
## Longsong's; tests/esper_sim_audit_test.gd reads Skywatch's rules on it). Every good is a mass held in drawn
## containers (esper/es_goods.gd: the stores' sacks and bins, the shops' jars, the pens' hay racks, the sacks at a
## field's edge; what a place holds is bounded by them). Goods move only in someone's hands: a shopper carries her
## purchase home, a hungry house's dole is fetched from the granary, the porters (the stores' and the serai's hands)
## carry the shops' and works' wants from the stores and the serai's imports in, the farmers carry the crop in at the end
## of a shift; every hand-over is at a door. The works run as the governor sets them (krator/sim/town/ktown_govern.gd),
## the perishables rot each night (ktown_spoil.gd), and the money is on accounts whose books close
## (krator/items/kmoney.gd): the treasury, the tills, the households' purses, the caravans' and the player's. The market
## is a shop the player trades at (krator/items/ktrade.gd, the trade screen: its keepers' Trade).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const EsperInteriors := preload("res://esper/es_interiors.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const LANCERS := 20

## the paces, metres a game minute, at the drawn speed under the game's 1x clock (KGamePace: a game day in 72 real minutes, a
## game minute 3 real seconds): a figure walks 1.43 m/s on the ground (KGamePace.TOWN_WALK_MPS), so at 1x nobody zooms (the owner, 2026-12-12: "citizens
## ideally should not be zooming around but walk at realistic speed when clock is at 1x"). They were 72 and 54 m a minute:
## real speeds only when the clock ran at real time, 24 times too fast at 1x. Long walks are met by the plan (jobs near
## homes, the midday rest and a packed meal at the works, the nearest square), never by walking faster
static var WALK_M_MIN: float = KGamePace.town_m_per_min()   # (1.43 m/s at a 72-minute day: 4.29)
static var CAMEL_M_MIN: float = 1.1 / KGamePace.game_min_per_s()
const CAMEL_GAP := 7.0            # metres between camels in file along the route (headway >= 4.8 m: 6 bunched to 4.2 at a right-angle turn)
const SLICE_MIN := 2.0            # the sim's step, minutes
const EMBODY_EVERY := 0.45        # seconds between pool reassignments
const EMBODY_RADIUS := 75.0      # sim_crowd culls past 98 m (Gemini's crowd pass, 618265da3); the pool fills within 75
const NEED_KEYS := ["eat", "drink", "sleep", "social", "rest"]
const GOODS := ["water", "grain", "bread", "dates", "fodder", "salt", "tea", "cloth", "wool", "hides", "leather", "tools", "timber",
	"flour", "fuelwood", "iron", "charcoal", "tanbark", "yarn", "livestock", "meat", "tallow", "bone"]
## grain cooked at home: porridge, flatbread on the household's own griddle. (The butcher's meat is not among them: the
## households' packed meals and the dole take bread, dates and grain only, so a larder of meat starved its far hands, run
## esper-reg-1; the meat goes out with the Jabal string, dried, and what waits for it spoils)
const FOOD := ["bread", "dates", "grain"]
const MEAL := 0.35                          # units of food a meal (a unit is a kilo; three meals a day)
const PRICE := {"water": 0.0, "grain": 0.4, "bread": 0.6, "dates": 0.7, "fodder": 0.15, "salt": 0.5, "tea": 3.0, "cloth": 2.2,
	"wool": 1.2, "hides": 1.0, "leather": 2.6, "tools": 4.0, "timber": 0.5, "flour": 0.5, "fuelwood": 0.2, "iron": 1.5, "charcoal": 0.6,
	"tanbark": 0.4, "yarn": 2.0, "livestock": 0.8, "meat": 1.2, "tallow": 0.9, "bone": 0.1}
## THE REGISTRY (krator/sim/registry.json, KTownRegistry; RECONCILE.md "Esper on the registry"): Esper's works run its
## recipes at its stations, gated by its polity's techs. Esper's polity is the Empire of Iziz: the reeve is Izani, the
## coin the Izani Talent, the garrison Iziz's lancers and the works Iziz Vernacular (PLAN.md section 1); the Dasri
## townsfolk hold the same levels in every family these recipes need (food 3, metal 2, textiles 2, agriculture 2)
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const POLITY := "iziz"
## every worker's skill, the registry's average (Esper keeps no skill by trade yet), and the tools in hand
const SKILL := 50.0
const TOOL := "common"
## each crop's registry recipe (a field is the `field` station worked by hand)
const FIELD_RECIPE := {"dates": "dates_grove", "fodder": "fodder_field", "grain": "grain_field"}

## what each kit piece is in the town's life (posts: people working there at once; beds: for the house kinds, from the lot)
const ROLE := {
	"vern_market": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 21], "posts": 6, "outdoor": true, "shop": ["bread", "dates", "grain", "salt", "cloth", "tools", "tea"]},
	"ds_jabal_souq_row": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "shop": ["cloth", "tea", "salt", "tools"]},
	"vern_shops": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "shop": ["bread", "dates", "cloth"]},
	"vern_provisioner": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [6, 20], "posts": 3, "shop": ["grain", "salt", "dates", "tea"]},
	# sixteen bakers (two shifts of eight, 3-9 and 9-13; was eight, see the mill below). A works names only the
	# registry's recipes it runs, at which station on which power, and its posts (`lines`, TECH-TREE 6.1): the rates,
	# inputs and outputs are the registry's (krator/sim/registry.json; _produce_hour)
	"vern_bakery": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [3, 14], "shop": ["bread"], "lines": [["bread", 16, "bread_oven", "hand"]]},
	"ds_jabal_brazier": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 3, "forge", "hand"]]},
	"vern_smithy": {"kind": "works", "acts": ["WORK"], "hours": [6, 18], "lines": [["tools", 4, "forge", "hand"]]},
	# the weaver's: three at spinning wheels (Iziz holds textiles 2: the wheel, three times the spindle) and four at looms
	"vern_weaver": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 19], "shop": ["cloth"], "lines": [["yarn", 3, "spinning_wheel", "hand"], ["cloth", 4, "loom", "hand"]]},
	"vern_tannery": {"kind": "works", "acts": ["WORK"], "hours": [5, 15], "lines": [["leather", 4, "tannery", "hand"]]},
	"vern_butcher": {"kind": "works", "acts": ["WORK"], "hours": [6, 13], "lines": [["butcher", 2, "butcher_block", "hand"]]},
	# the mill: a geared mill turned by a beast (a desert saqiya town has no stream to turn it, and a hand quern makes 2.5
	# kg an hour a hand, the geared mill on a beast 6.8). THE BREAD'S BOUND (run esper-fix-1, the line diagnostics): split
	# into an early and a late shift, kept out of the small hours by the night and the midday heat, the bakers were at the
	# ovens 8 hours a day, 3.3 at a time, and the mill's four hands 9 hours, 2.4 at a time: 100 kg of bread a day against
	# some 280 to 470 eaten. A baker makes 7 kg an hour and a miller 6.8 (the registry's rates, unchanged): so sixteen
	# bakers (two shifts of eight) and eight millers (two of four), some 370 kg of bread and 290 of flour a day
	"vern_mill": {"kind": "works", "acts": ["WORK"], "hours": [5, 17], "lines": [["flour", 8, "grain_mill", "beast"]]},
	"ds_jabal_spice_khan": {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [8, 22], "posts": 3, "shop": ["tea", "salt"]},
	"vern_tavern": {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [10, 24], "posts": 4, "shop": ["bread", "tea"]},
	"ds_jabal_hammam_cistern": {"kind": "bath", "acts": ["RELAX", "DRINK", "WORK"], "hours": [6, 22], "posts": 2},
	"ds_vil_shade_loggia": {"kind": "shade", "acts": ["SOCIALIZE", "RELAX", "PRAY"], "hours": [0, 24], "posts": 0, "outdoor": true},
	"ds_vil_saqiya_well": {"kind": "well", "acts": ["DRINK", "WORK"], "hours": [0, 24], "posts": 1, "outdoor": true, "source": "water"},
	"ds_jabal_caravanserai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "rent_beds": 24, "store": true},
	"vern_caravanserai": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK"], "hours": [0, 24], "posts": 4, "rent_beds": 16, "store": true},
	# the Dasri compound's flock is shorn (wool); the new pens fatten beasts for the butcher (livestock: live weight)
	"ds_vil_compound": {"kind": "pens", "acts": ["WORK"], "hours": [5, 20], "outdoor": true, "lines": [["wool", 2, "byre", "hand"]]},
	"vern_pens": {"kind": "pens", "acts": ["WORK"], "hours": [5, 20], "outdoor": true, "lines": [["livestock", 2, "byre", "hand"]]},
	"ds_vil_granary": {"kind": "store", "acts": ["WORK"], "hours": [5, 19], "posts": 6, "store": true},
	"vern_silos": {"kind": "store", "acts": ["WORK"], "hours": [5, 19], "posts": 6, "store": true},
	"vern_watch_house": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 3},
	"vern_scribe": {"kind": "works", "acts": ["WORK"], "hours": [8, 18], "posts": 2},
	"vern_apothecary": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [8, 19], "posts": 2, "shop": ["tea"]},
	"vern_house_rich_a": {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 2},
}

var laid: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null

var places := {}               # id -> place
var place_ids: Array = []
## the street graph (krator/sim/town/ktown_walk.gd, 40 m cells; a node's tag its side of the wall: "in", "out" or "gate")
## and the places' questions, slots and the stand grid (ktown_places.gd)
var walk = KTownWalk.new(40.0)
var places_reg = KTownPlaces.new(places, place_ids)
var citizens: Array = []
var households: Array = []
var caravans: Array = []
var camels_mmi: Array = []      # MultiMeshInstance3D per camel surface
var ledger := {}
var money := {"treasury": 0.0, "opening": 0.0, "imported": 0.0, "exported": 0.0, "stolen": 0.0}
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "work_hours": 0.0,
	"produced": 0.0, "caravan_arrivals": 0, "caravan_trades": 0, "caravan_departures": 0, "sleepers": 0, "rigged": 0,
	"outdoor": 0, "embodied_hidden": 0, "box_npcs_vis": 0, "min_camel_sep": 1e9}
var clock_min := 0.0            # absolute sim minutes (day * 1440 + hour * 60)
var climate: RefCounted = null  # es_climate.gd: the air, the felt temperature by exposure, the body's heat
var _felt := {}                 # exposure -> felt degC, refreshed each slice
var _acc_embody := 0.0
var _slot_to_cit := {}
# a raid fought for real where the player is there to see it (esper/es_fight.gd); the roll (_strike) everywhere else
const EsFight := preload("res://esper/es_fight.gd")
const EsDead := preload("res://esper/es_dead.gd")
var dead_layer: Node3D = null    # the dead (es_dead.gd): bodies, bearers, funerals, the pit
var live_fights := true
var fight: Node = null
const KSeats := preload("res://krator/kseats.gd")
## the acts sat for in a furnished room, and what each is sat for (krator/kseats.gd's purposes)
## a field shade (the Dasri way-shade among the far gardens, es_town._add_field_shades): a hand rests, eats her packed
## meal, drinks from its jars and sits out the heat there. Its jars are the town's water, as the wells' are (untracked)
const SABLAH := {"kind": "sablah", "acts": ["REST", "DRINK", "COOL_OFF"], "hours": [0, 24], "posts": 0}   # (no talk or prayer: those stay where she is, or the town's)
## a field hut (es_town._add_field_huts): the far hands sleep, eat their packed meals and sit out the evening there on
## the nights they stay out
const HUT := {"kind": "hut", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
## its bed rolls, [u, v] in the bayt's frame (tent-bayt-small: 8.2 by 9.4 m, its hearth at u 1.7, v 0.1)
const HUT_ROLLS := [[-1.65, -2.3], [-0.55, -2.3], [0.55, -2.3], [1.65, -2.3], [-1.65, 2.3], [-0.55, 2.3], [0.55, 2.3]]
## a hand whose field is this many minutes' walk from home sleeps at its shade's hut every other night (C6b)
const HUT_MIN := 20.0
const SEAT_FOR := {"EAT": "eat", "DRINK": "drink", "SOCIALIZE": "social", "RELAX": "relax"}
var seats: RefCounted = null      # the furnished rooms' seats (krator/kseats.gd; esper.gd sets it once the interiors are in)
var _mps := 0.5                   # sim minutes a real second, smoothed while the clock goes: the pace of sitting down
var fight_party: Node3D = null   # the player's party (esper.gd): it fights the raid with the lancers
var _viewer := Vector3(INF, INF, INF)
var _in_frame := false           # the sim is being ticked by a drawn frame (a fight needs frames: step_minutes alone has none)
var _blend := {}                 # actor id -> [where the fight left it, seconds since]: walked from there back to the sim's place
const BLEND_S := 1.4
var _pool_groups := {}          # slot -> group ("town", "caravan", "guard")
var _last_hour_bucket := -1
var _last_day_bucket := -1
var seed := 20261130

# ---- goods on carriers, money on accounts (the header)
const EsGoods := preload("res://esper/es_goods.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const CURRENCY := "talent"
const TREASURY := "treasury:esper"
const CARRY_KG := KTownCarry.CARRY_KG   # what one carries in a sack or a basket (kg)
const KEEP_KG := 40.0          # what a shop or a works keeps of each good it sells or works up
const FOOD_KEEP_KG := 160.0    # what a food shop keeps of each food it sells
const SERAI_KEEP := {"dates": 120.0, "leather": 30.0, "fodder": 80.0, "cloth": 40.0, "tallow": 20.0, "bone": 20.0, "meat": 20.0, "tools": 20.0}   # what the caravans buy
const BASKET_KG := 10.0       # what a farmer picks before carrying it in
const BREAD_CHAIN := ["grain", "flour", "fuelwood"]   # what the mill and the ovens work up: carried first (_claim_job), a day's work kept
const JOB_KG := 60.0           # the most one load-moving job asks (a porter takes it in sacks of CARRY_KG)
## what the town's stores hold (the granary, the silos, the khan); the pens hold the fodder; the serai anything
const STORE_GOODS := ["grain", "dates", "salt", "tea", "timber", "wool", "hides", "leather", "cloth", "tools", "flour", "fuelwood", "iron",
	"charcoal", "tanbark", "tallow", "bone"]
## the share of a perishable's stock that rots each night in the stores, shops and fields (not the households' larders)
const SPOIL := {"bread": 0.10, "dates": 0.004, "fodder": 0.01, "hides": 0.02, "grain": 0.002, "flour": 0.003, "meat": 0.3}
const GOVERN := {"cover": 3.0, "least": {"bread": 60.0, "tools": 20.0, "cloth": 30.0, "leather": 20.0, "hides": 20.0, "wool": 20.0,
	"fodder": 200.0, "grain": 200.0, "dates": 300.0, "flour": 60.0, "yarn": 5.0},
	# (on the registry a hand cuts 20 kg of lucerne an hour, 15 times Esper's old figure: 72 hands on the fodder plots
	# would heap 400 kg an hour at the governor's floor, run esper-reg-1. Their floor is low and the stock capped: at
	# GOVERN_POLICY's max the plots stop, as the pens and the serai cannot use more)
	"minBy": {"fodder": 0.005}}
## (and flour, milled to order: the mill of eight outran the ovens' draw, 30 -> 258 kg in six days, run esper-fix-2; at
## 90 kg the cap starved the ovens, 1646 kg of bread against 1987 eaten, run esper-fix-4)
## (grain: two days' use in the stores, the larders holding their own beside it; at the governor's three days the town
## stood at 1.8 t from 590 kg, run esper-trace-1; at 700 kg the mill went short, bread 1561 kg against 1938 eaten, run
## esper-fix-8). A max holds inside the hour too (_policy_room): 72 hands cut over a
## tonne of lucerne between two of the governor's looks
const GOVERN_POLICY := {"fodder": {"max": 700.0}, "flour": {"max": 240.0}, "grain": {"max": 800.0}}
const SHOP_MARKUP := 1.2
const WAGE_RESERVE := 600.0
const SHOP_BUYS := {"dates": 0.7, "salt": 0.7, "wool": 0.7, "hides": 0.7, "cloth": 0.7}
const PLAYER_PURSE := 20.0
const PLAYER_STRENGTH := 40.0
var kmoney: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}                  # place id -> the governor's multiplier on its recipe's full rate
var govern_enabled := true
var spoil_enabled := true
var player_inv: RefCounted = null
var _shop := {}
var book := KTownCarry.book()     # the order book (KTownCarry): the loads to move, one want each {id, from, to, g, kg, by, ...}
var jobs: Array:                   # (the book's wants in posting order, as the audits read them)
	get:
		return KTownCarry.wants(book)
var short := {}                  # good -> kg wanted and not had (a meal with nothing in the larder: the books' "short")
signal trade_requested(pid: String)


# ================================================================================================================ setup
func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	for st: Array in setup_steps(p_town, p_ground, day, hour, p_crowd):
		run_step(st)


## one step of the setup, its time in metrics["step_ms"] and under its ms_ total
func run_step(st: Array) -> void:
	var t := Time.get_ticks_usec()
	(st[1] as Callable).call()
	var ms := (Time.get_ticks_usec() - t) / 1000.0
	var by: Dictionary = metrics.get_or_add("step_ms", {})
	by[st[0]] = maxf(float(by.get(st[0], 0.0)), ms)
	metrics["ms_" + str(st[2])] = float(metrics.get("ms_" + str(st[2]), 0.0)) + ms


## the setup as [name, call, total] in order: run at once (setup_simulation), or a few a frame where the town comes up beside
## the player (xanadu/xa_placed_sites_mount.gd). The order is the sim's: the same steps give the same town either way
const WARM_N := 12       # citizens a warm step
func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D) -> Array:
	town = p_town
	ground = p_ground
	laid = town.get("laid")
	gmeta = ground.get("meta")
	crowd = p_crowd
	var out: Array = [
		["climate", func() -> void:
			climate = EsperClimate.new()
			var gpx: Array = gmeta.get("px", [1037, 1085])
			metrics["climate_loaded"] = climate.load_region(float(gpx[0]), float(gpx[1])), "climate"],
		["nav", _build_nav, "nav"],
		["nav_grid", _build_nav_grid, "nav"],
		["places", _register_places, "people"],
		["fields", _link_fields, "people"],
		["containers", _lay_containers, "people"],
		["accounts", _open_accounts, "people"],
		["band", _setup_band, "people"],
		["populate", _populate, "people"],
		["stocks", _seed_stocks, "people"],
		["dead", func() -> void:
			reset_ledger()
			dead_layer = EsDead.new()
			add_child(dead_layer)
			dead_layer.call("setup", self), "people"],
		["camels", _load_camels, "camels_pool"],
		["raid_camp", _draw_raid_camp, "camels_pool"],
		["pool", _configure_pool, "camels_pool"],
		["clock", func() -> void:
			clock_min = day * 1440.0 + hour * 60.0
			_last_hour_bucket = int(clock_min / 60.0)
			_last_day_bucket = int(clock_min / 1440.0), "warm"],
	]
	# warm the town into its hour: every citizen given a task for now. (how many there are is known once they are made: the
	# steps run to POP_MAX and those past the last citizen have nothing to do)
	for k in range(0, POP_MAX, WARM_N):
		out.append(["warm", func() -> void:
			for i in range(k, mini(k + WARM_N, citizens.size())):
				_choose_task(citizens[i] as Dictionary), "warm"])
	out.append(["last", func() -> void:
		for i in range(POP_MAX, citizens.size()):
			_choose_task(citizens[i] as Dictionary)
		_spawn_due_caravans(true)
		_plan_raid_day(_last_day_bucket)
		metrics["population"] = citizens.size(), "warm"])
	return out


const POP_MAX := 1200


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


# ================================================================================================================ navigation
static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


## a node's place on the flat
func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


func _nav_add(p: Vector2) -> int:
	return walk.add_merged(_v3(p), 3.0)


func _nav_link(a: int, b: int) -> void:
	walk.link(a, b)


func _nav_line(pts: Array, step: float) -> Array:
	var P: Array = []
	for q: Variant in pts:
		P.append(Vector3(float((q as Array)[0]), 0.0, float((q as Array)[1])))
	return walk.add_line(P, step, 3.0)


var _zone_poly := PackedVector2Array()


func inside_wall(p: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(p, _zone_poly)


## each node's side of the wall (its tag), so no first or last leg of a route crosses the wall
func _build_nav_grid() -> void:
	var gate_ids := {}
	for g_v: Variant in (laid.get("gates", []) as Array):
		gate_ids[int((g_v as Dictionary).get("nav", -1))] = true
	for i in range(walk.size()):
		walk.set_tag(i, "gate" if gate_ids.has(i) else ("in" if inside_wall(nav_pt(i)) else "out"))


## the nearest graph node on the same side of the wall as `p` (side -1: either; a gate is on both)
func nearest_nav(p: Vector2, side: int = -1) -> int:
	return walk.nearest(_v3(p), [] if side < 0 else (["in", "gate"] if side == 1 else ["out", "gate"]))


func _build_nav() -> void:
	walk.reopen = true
	for p_v: Variant in (laid.get("zone", []) as Array):
		_zone_poly.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	for w_v: Variant in (laid.get("ways", []) as Array):
		_nav_line((w_v as Dictionary)["pts"], 12.0)
	# the path round the wall outside it (the field hands' and the guards' way), 14 m out from the wall's line
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var ring: Array = []
	for p_v: Variant in (laid.get("zone", []) as Array):
		var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
		var q: Vector2 = p + (p - cen).normalized() * 14.0
		ring.append([q.x, q.y])
	ring.append(ring[0])
	var ring_ids := _nav_line(ring, 14.0)
	# each gate: the avenue's end inside, the ring outside, and the track beyond
	for g_v: Variant in (laid.get("gates", []) as Array):
		var g: Dictionary = g_v
		var gp := Vector2(float(g["x"]), float(g["z"]))
		var outp: Vector2 = gp + (gp - cen).normalized() * 14.0
		var gi := _nav_add(gp)
		_nav_link(gi, nearest_nav_in(gp - (gp - cen).normalized() * 10.0, gi))
		var oi := _nav_add(outp)
		_nav_link(gi, oi)
		var best_r := -1
		var bdr := 1e18
		for r_v: Variant in ring_ids:
			var dd: float = nav_pt(int(r_v)).distance_squared_to(outp)
			if dd < bdr and int(r_v) != oi:
				bdr = dd
				best_r = int(r_v)
		_nav_link(oi, best_r)
		g["nav"] = gi
		g["nav_out"] = oi
	for t_k: String in (gmeta.get("tracks", {}) as Dictionary).keys():
		var tr: Array = (gmeta["tracks"] as Dictionary)[t_k]
		var ids := _nav_line(tr.slice(0, mini(tr.size(), 40)), 40.0)
		_nav_link(int(ids[0]), nearest_nav_in(nav_pt(int(ids[0])), int(ids[0])))


## the field banks (2026-12-12, the short-trips plan): the gardens are open ground, walked along their banks. Each field's gate
## gets a node, linked to its nearest neighbours in the belt, to the path round the wall, and straight to any town gate in
## reach. Before, a field hand walked the ring round the wall from the gate to the point nearest the field: the lanes tripled
## the walk (a median 121 game minutes each way at the drawn pace)
const BANK_NEAR_M := 140.0
const BANK_GATE_M := 320.0
func _link_fields() -> void:
	var fids: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "field" and not inside_wall(p["door"]):
			fids.append(id)
	var nodes := {}
	for id: String in fids:
		nodes[id] = _nav_add((places[id] as Dictionary)["door"])
	var outs: Array = []
	for g_v: Variant in (laid.get("gates", []) as Array):
		if (g_v as Dictionary).has("nav_out"):
			outs.append(int((g_v as Dictionary)["nav_out"]))
	var n0: int = walk.size()
	var bank_ids := {}
	for v: Variant in nodes.values():
		bank_ids[int(v)] = true
	for id: String in fids:
		var a: int = nodes[id]
		var pa: Vector2 = nav_pt(a)
		var near: Array = []
		for id2: String in fids:
			if id2 != id:
				var d: float = pa.distance_to(nav_pt(int(nodes[id2])))
				if d <= BANK_NEAR_M:
					near.append([d, int(nodes[id2])])
		near.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]))
		for k in range(mini(4, near.size())):
			if _open_line(pa, nav_pt(int(near[k][1]))):
				_nav_link(a, int(near[k][1]))
		for o: int in outs:
			if pa.distance_to(nav_pt(o)) <= BANK_GATE_M and _open_line(pa, nav_pt(o)):
				_nav_link(a, o)
		# and the nearest point of the path round the wall
		var best := -1
		var bd := 1e18
		for i in range(n0):
			if i == a or inside_wall(nav_pt(i)):
				continue
			var d2: float = nav_pt(i).distance_squared_to(pa)
			if d2 < bd and not bank_ids.has(i):
				bd = d2
				best = i
		if best >= 0 and _open_line(pa, nav_pt(best)):
			_nav_link(a, best)
	_build_nav_grid()


## a straight walk outside the wall the whole way (sampled every 6 m)
func _open_line(a: Vector2, b: Vector2) -> bool:
	var n := maxi(2, int(a.distance_to(b) / 6.0))
	for k in range(1, n):
		if inside_wall(a.lerp(b, float(k) / float(n))):
			return false
	return true


func nearest_nav_in(p: Vector2, not_id: int) -> int:
	var best := -1
	var bd := 1e18
	for i in range(walk.size()):
		if i == not_id:
			continue
		var d: float = nav_pt(i).distance_squared_to(p)
		if d < bd:
			bd = d
			best = i
	return best


## a route is a polyline of Vector2 from a to b, over the street graph's cheapest way between the nodes nearest them on
## their sides of the wall (krator/sim/town/ktown_walk.gd, cached by the pair)
func find_route(a: Vector2, b: Vector2) -> Array:
	var na := nearest_nav(a, 1 if inside_wall(a) else 0)
	var nb := nearest_nav(b, 1 if inside_wall(b) else 0)
	var f0 := int(walk.metrics["route_fail"])
	var ids: PackedInt32Array = walk.route_ids(na, nb)
	if int(walk.metrics["route_fail"]) > f0:
		metrics["route_failures"] += 1
	var out: Array = [a]
	for k: int in ids:
		out.append(nav_pt(k))
	out.append(b)
	return out


# ================================================================================================================ places
func _add_place(id: String, spec: Dictionary) -> Dictionary:
	var p: Dictionary = {"id": id, "kind": spec.get("kind", "house"), "acts": spec.get("acts", []), "hours": spec.get("hours", [0, 24]),
		"posts": int(spec.get("posts", 0)), "workers": [], "residents": [], "beds": [], "bed_used": {}, "rent_beds": int(spec.get("rent_beds", 0)),
		"rented": 0, "outdoor": bool(spec.get("outdoor", false)), "shop": spec.get("shop", []), "recipe": {}, "lines": [], "hold": [],
		"source": spec.get("source", ""), "store": bool(spec.get("store", false)), "stock": {}, "till": "", "keep": {}, "door": Vector2.ZERO,
		"centre": Vector2.ZERO, "spots": [], "taken": {}, "key": spec.get("key", "")}
	places[id] = p
	place_ids.append(id)
	if spec.has("lines"):
		_place_lines(p, spec["lines"], spec.has("posts"))
	return p


## a works' lines from the registry (TECH-TREE 6.1: the town names the recipe, the station, its power and the posts; the
## rest is the registry's): each {rid, rc, posts, station, nominal (batches an hour at full posts)}, gated by Esper's
## polity (a line its polity cannot make is left out and named in metrics.gate_refused). `recipe` is the works' view for
## the governor, the keeps and the porters: its outside inputs and outputs an hour at full posts (a good it both makes and
## works up, the weaver's yarn, is inside it)
var _reg: RefCounted = null
var _techs: Array = []
func _place_lines(p: Dictionary, specs: Array, posts_given: bool) -> void:
	if _reg == null:
		_reg = KTownRegistry.shared()
		_techs = _reg.call("techs", POLITY)
	var lines: Array = []
	var posts := 0
	for ln_v: Variant in specs:
		var ln: Array = ln_v
		var rc: Dictionary = _reg.call("recipe", str(ln[0]))
		var st: Dictionary = _reg.call("station_at", str(ln[2]), str(ln[3]))
		var why: String = "recipe" if rc.is_empty() else KTownWork.can_make(rc, {"techs": _techs, "station": st})
		if why != "":
			push_warning("esper: %s cannot run %s (%s)" % [p["id"], ln[0], why])
			metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s:%s" % [p["id"], ln[0], why]]
			continue
		var crew: Array = []
		for k in range(int(ln[1])):
			crew.append(_worker_rec(rc))
		var nominal: float = KTownWork.per_hour(rc) * KTownWork.crew_factor(rc, crew, st, {}, _reg.call("table"))
		lines.append({"rid": str(ln[0]), "rc": rc, "posts": int(ln[1]), "station": st, "nominal": nominal})
		posts += int(ln[1])
	p["lines"] = lines
	if not posts_given:
		p["posts"] = posts
	var ins := {}
	var outs := {}
	for l2: Dictionary in lines:
		var rin: Dictionary = KTownWork.pick_inputs((l2["rc"] as Dictionary)["in"], {})
		for g: String in rin:
			ins[g] = float(ins.get(g, 0.0)) + float(rin[g]) * float(l2["nominal"])
		for g2: Variant in ((l2["rc"] as Dictionary)["out"] as Dictionary):
			outs[str(g2)] = float(outs.get(str(g2), 0.0)) + float(l2["rc"]["out"][g2]) * float(l2["nominal"])
	for g3: String in outs.keys():
		if ins.has(g3):
			ins.erase(g3)
			outs.erase(g3)
	p["recipe"] = {} if lines.is_empty() else {"in": ins, "out": outs, "per_hour": 1.0}


## a worker as KTownWork.work_factor reads one: the trade's skill (SKILL: Esper keeps none of its own yet), common tools
func _worker_rec(rc: Dictionary) -> Dictionary:
	return {"skill": {str(rc.get("trade", "")): SKILL}, "tool": TOOL}


func _lot_door(L: Dictionary, out_m: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + sin(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m), float(L["z"]) + cos(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m))


func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))


func _register_places() -> void:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key: String = str(L["key"])
		var spec: Dictionary = (ROLE.get(key, {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"]}) as Dictionary).duplicate()
		if bool(L.get("field_shade", false)):
			spec = SABLAH.duplicate(true)   # (es_town._add_field_shades: the gardens' way-shade, its bench and water jars)
		if bool(L.get("field_hut", false)):
			spec = HUT.duplicate(true)      # (es_town._add_field_huts: the far hands' bayt by the shade)
		spec["key"] = key
		var p := _add_place(str(L["id"]), spec)
		p["door"] = _lot_door(L, 1.2)
		p["centre"] = Vector2(float(L["x"]), float(L["z"]))
		p["lot"] = L
		if bool(L.get("field_hut", false)):
			# the bed rolls: a row across the back of the bayt and one across its front, the hearth's side kept clear
			# (each roll 0.94 m by 1.94 m, its length front to back; es_interiors draws one at each)
			p["rolls"] = []
			for row: Array in HUT_ROLLS:
				var bp := _lot_local(L, float(row[0]), float(row[1]))
				(p["beds"] as Array).append(bp)
				(p["rolls"] as Array).append({"pos": bp, "ry": float(L["ry"])})
			for s2 in range(4):
				(p["spots"] as Array).append(_lot_local(L, -1.8 + 1.2 * float(s2), 0.6))
			continue
		var people: int = int(L.get("people", 0))
		var bw: float = float(L.get("w", 8.0)) * 0.36
		var bd: float = float(L.get("d", 8.0)) * 0.36
		# the beds: one a resident (and the serais' rentable ones), laid in rows inside the footprint (the sim's bed spots)
		var nb: int = people + int(p["rent_beds"])
		var b0 := 0
		if key in EsperInteriors.BUNK_HOUSES:
			# the khan and the serai sleep on bunks (es_interiors.gd draws one at each): two beds a bunk, the lancers'
			# twenty counted in the khan
			if key == "vern_caravanserai":
				nb += LANCERS
			var kit: String = str(L.get("kit", "dasri"))
			var ib: Array = EsperInteriors.interior_box(kit, key)
			var bunks: Array = []
			# the khan's ranges are closed rooms the walker cannot enter: its sleepers lie out round the courtyard (its
			# open cells measured from the kit's own roofs); the fired serai's sleep along its roofless range's walls
			var city: KratorMultikitCity = town.get("city") if town != null else null
			var pk: String = "%s:%s#0" % [kit, key]
			if key == "vern_caravanserai" and city != null and city.protos.has(pk) and ib.size() >= 6:
				# 2.2 m: the market stalls' awnings along the courtyard's edge count as cover, so the bunks lie in front of them
				bunks = EsperInteriors.courtyard_bunks(L, EsperInteriors.roof_grid(city.protos[pk], ib, 2.2), nb)
			if bunks.size() * 2 < nb:
				bunks = EsperInteriors.bunk_spots(L, ib, nb)
			for bk_v: Variant in bunks:
				(bk_v as Dictionary)["y_local"] = float(ib[1]) if ib.size() >= 6 else 0.0
				(p["beds"] as Array).append((bk_v as Dictionary)["pos"])
				(p["beds"] as Array).append((bk_v as Dictionary)["pos"])
			p["bunks"] = bunks
			b0 = (p["beds"] as Array).size()
		for b in range(b0, nb):
			var u: float = -bw + 2.0 * bw * fposmod(float(b) * 0.618, 1.0)
			var v: float = -bd + 2.0 * bd * float(b % 5) / 4.0
			(p["beds"] as Array).append(_lot_local(L, u, v))
		# spots: where people stand at work or at leisure (outdoors in the open places, inside otherwise)
		for s in range(maxi(4, int(p["posts"]) + 4)):
			var u2: float = (fposmod(float(s) * 0.754, 1.0) - 0.5) * float(L.get("w", 8.0)) * (0.8 if p["outdoor"] else 0.5)
			var v2: float = (fposmod(float(s) * 0.381, 1.0) - 0.5) * float(L.get("d", 8.0)) * (0.8 if p["outdoor"] else 0.5)
			(p["spots"] as Array).append(_lot_local(L, u2, v2))
	# the market square itself, the refugees' tents and the halt, the tanks, the gates' and the towers' posts, the fields
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var sq := _add_place("es.square", {"kind": "square", "acts": ["SOCIALIZE", "BUY", "RELAX"], "hours": [0, 24], "outdoor": true})
	sq["door"] = cen
	sq["centre"] = cen
	for s in range(24):
		var a := TAU * s / 24.0
		(sq["spots"] as Array).append(cen + Vector2(cos(a), sin(a)) * (10.0 + 12.0 * fposmod(float(s) * 0.37, 1.0)))
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		var ep := Vector2(float(e["x"]), float(e["z"]))
		match str(e.get("kind", "")):
			"refugee-tent":
				var t := _add_place(str(e["id"]), {"kind": "tent", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24]})
				t["door"] = ep + Vector2(0, 3)
				t["centre"] = ep
				for b in range(int(e.get("people", 5))):
					(t["beds"] as Array).append(ep + Vector2(-1.6 + 0.8 * b, 0.0))
				(t["spots"] as Array).append(ep + Vector2(0, 3))
				t["lot"] = {"key": e.get("key", ""), "people": int(e.get("people", 5))}
			"tanks":
				var tk := _add_place("es.tanks", {"kind": "well", "acts": ["DRINK", "WORK"], "hours": [0, 24], "outdoor": true, "source": "water", "posts": 1})
				tk["door"] = ep + (cen - ep).normalized() * 20.0
				tk["centre"] = ep
				(tk["spots"] as Array).append(tk["door"])
			"halt":
				var hl := _add_place("es.halt", {"kind": "halt", "acts": ["SLEEP", "EAT"], "hours": [0, 24], "outdoor": true})
				hl["door"] = ep
				hl["centre"] = ep
				for s in range(16):
					(hl["spots"] as Array).append(ep + Vector2(-14 + 4 * (s % 8), -6 + 12 * int(s / 8)))
	for g_v: Variant in (laid.get("gates", []) as Array):
		var g: Dictionary = g_v
		var gp := Vector2(float(g["x"]), float(g["z"]))
		var gq := _add_place(str(g["id"]) + ".post", {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 2, "outdoor": true})
		gq["door"] = gp + (cen - gp).normalized() * 6.0
		gq["centre"] = gp
		gq["gate"] = g
		(gq["spots"] as Array).append_array([gp + (cen - gp).normalized() * 5.0 + Vector2(2.4, 0), gp + (cen - gp).normalized() * 5.0 - Vector2(2.4, 0)])
	var fi := 0
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		var fp := Vector2(float(f["x"]), float(f["z"]))
		var crop: String = str(f["crop"])
		var out: Dictionary = {"dates": {"dates": 0.0}, "fodder": {"fodder": 0.0}, "grain": {"grain": 0.0}}[crop]
		# (the yields feed the town from its own gardens, a little over what it eats: at the old 1.2 and 1.6 an hour the 755 ate twice what they grew, and
		# lived off the opening stock while the stores were unbounded; tests/esper_sim_audit_test.gd prints the food books)
		var fd := _add_place(str(f["id"]), {"kind": "field", "acts": ["WORK"], "hours": [5, 18], "posts": 0 if bool(f["burnt"]) else 3, "outdoor": true,
			"lines": [[FIELD_RECIPE[crop], 3, "field", "hand"]]})
		fd["door"] = fp
		fd["centre"] = fp
		fd["ry"] = float(f.get("ry", 0.0))
		fd["burnt"] = bool(f["burnt"])
		for s in range(6):
			(fd["spots"] as Array).append(fp + Vector2(-12 + 5 * s, -6 + 12 * (s % 2)).rotated(float(f["ry"])))
		fi += 1


# ================================================================================================================ people
const PEOPLE_TOWN := [["dasri", "peasant"], ["dasri", "town"], ["dasri", "peasant"], ["izani", "peasant"], ["izani", "trade"], ["dasri", "aquifer_warden"]]


func _populate() -> void:
	var work_ids: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and str(p["kind"]) not in ["guard"]:
			for k in range(int(p["posts"])):
				work_ids.append(id)
	var adults: Array = []
	var ci := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			continue
		var n: int = int((p["lot"] as Dictionary).get("people", 0))
		if n <= 0 or (p["beds"] as Array).is_empty():
			continue
		var hh: Dictionary = {"id": "hh.%d" % households.size(), "home": id, "members": [], "pantry": {"bread": 6.0, "dates": 6.0, "water": 20.0},
			"purse0": 30.0 + 50.0 * _h(ci, 7), "surname": ["al-Qass", "Bin Ruh", "Getmas", "al-Bīr", "Wardi", "Saqqa", "Holdan", "al-Nakhl"][households.size() % 8]}
		households.append(hh)
		_open_purse(hh)
		for k in range(n):
			var age := "child" if k >= 2 and _h(ci, 1) < 0.42 else ("elder" if k >= 2 and _h(ci, 2) < 0.18 else "adult")
			var ppl: Array = PEOPLE_TOWN[ci % PEOPLE_TOWN.size()] if str(p["key"]).begins_with("ds_") or str(p["kind"]) == "tent" else (["izani", "peasant"] if _h(ci, 3) < 0.5 else ["izani", "trade"])
			var c := _new_citizen(ci, id, hh, k, age, ppl)
			if age == "adult":
				adults.append(c)
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
	_give_works(adults, work_ids)
	_give_huts(adults)
	# the lancers: twenty of Iziz's, quartered in the khan, on the gates and the wall by watches
	var khan_id := ""
	for id: String in place_ids:
		if str((places[id] as Dictionary)["key"]) == "vern_caravanserai":
			khan_id = id
	if khan_id != "":
		var hh2 := {"id": "hh.lancers", "home": khan_id, "members": [], "pantry": {"bread": 40.0, "dates": 20.0, "water": 60.0}, "purse0": 400.0, "surname": "of the Eidolon cohort"}
		households.append(hh2)
		_open_purse(hh2)
		# their cots: a barrack row along the khan's back range (the khan's own rentable beds stay for travellers)
		var kL: Dictionary = (places[khan_id] as Dictionary)["lot"]
		var kb: Array = (places[khan_id] as Dictionary)["beds"]
		var kn: int = ((places[khan_id] as Dictionary)["residents"] as Array).size()
		while kb.size() < kn + LANCERS + int((places[khan_id] as Dictionary)["rent_beds"]):
			var b: int = kb.size() - kn
			kb.append(_lot_local(kL, (float(b % 10) / 9.0 - 0.5) * float(kL.get("w", 12.0)) * 0.7, -float(kL.get("d", 12.0)) * (0.30 if b < 10 else 0.18)))
		for k in range(LANCERS):
			var c2 := _new_citizen(ci, khan_id, hh2, k, "adult", ["izani", "legionary"])
			c2["role"] = "lancer"
			c2["group"] = "guard"
			c2["work"] = _guard_post(ci + k)
			c2["shift"] = "night" if k % 2 == 1 else "day"
			if k == 0:
				# the cohort's captain: the one the player can talk to about the raiders (talk_index_for, get_talk_actions)
				c2["name"] = "Rigo"
				c2["title"] = "captain"          # (still a lancer: the cohort is counted by role)
				c2["hero"] = "rigo"
				c2["shift"] = "day"
			citizens.append(c2)
			(hh2["members"] as Array).append(c2["id"])
			ci += 1
	metrics["households"] = households.size()


## each adult's work, near home (2026-12-12: at the drawn walking pace a far job costs hours a day on the way). The posts of the
## shops, works and stores go to the nearest adults first (every adult-post pair, shortest first); of the rest one in seven
## stands watch at the nearest guard post (the militia), and the others farm the nearest field that still has room (a field
## takes at most a fair share and a quarter, so no field is left unworked)
func _give_works(adults: Array, work_ids: Array) -> void:
	var slots := {}
	for id: String in work_ids:
		slots[id] = int(slots.get(id, 0)) + 1
	# the walk from each home along the lanes (out through the gates), one search from each home
	var from_home := {}
	for c: Dictionary in adults:
		var hid: String = str(c["home"])
		if not from_home.has(hid):
			from_home[hid] = _nav_dist_from(_place_nav(hid))
	var pairs: Array = []
	for i: int in range(adults.size()):
		var hid2: String = str((adults[i] as Dictionary)["home"])
		for id: String in slots.keys():
			pairs.append([_lane_m(hid2, id, from_home[hid2]), i, id])
	pairs.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var given := {}
	for pr: Array in pairs:
		var i: int = pr[1]
		var id: String = pr[2]
		if given.has(i) or int(slots[id]) <= 0:
			continue
		given[i] = true
		slots[id] = int(slots[id]) - 1
		var c: Dictionary = adults[i]
		c["work"] = id
		(places[id]["workers"] as Array).append(c["id"])
		if str((places[id] as Dictionary)["kind"]) in ["store", "serai"]:
			c["role"] = "porter"
	var guards: Array = []
	var fields: Array = []
	for id: String in place_ids:
		var k: String = str((places[id] as Dictionary)["kind"])
		if k == "guard":
			guards.append(id)
		elif k == "field" and not bool((places[id] as Dictionary).get("burnt", false)):
			fields.append(id)
	var rest: Array = []
	for i: int in range(adults.size()):
		if not given.has(i):
			rest.append(adults[i])
	var n_farm := 0
	for c: Dictionary in rest:
		if _h(int(c["seed"]), 4) >= 0.145:
			n_farm += 1
	var field_cap := ceili(float(n_farm) / maxf(1.0, float(fields.size())) * 1.25)
	var on_field := {}
	for c: Dictionary in rest:
		var militia: bool = _h(int(c["seed"]), 4) < 0.145   # (one in seven: the stores' porters came out of the same adults)
		var best := ""
		var bd := INF
		for id: String in (guards if militia else fields):
			if not militia and int(on_field.get(id, 0)) >= field_cap:
				continue
			var d: float = _lane_m(str(c["home"]), id, from_home[str(c["home"])])
			if d < bd:
				bd = d
				best = id
		c["role"] = "militia" if militia else "farmer"
		c["work"] = best
		if best != "":
			(places[best]["workers"] as Array).append(c["id"])
			on_field[best] = int(on_field.get(best, 0)) + 1


## the field huts' beds to the hands (farmers and the households' own) whose field is farthest from home (HUT_MIN's walk or more), each to the nearest
## hut with a bed free within HUT_NEAR_M of its field: c.hut and c.hut_bed; one who gets none walks home every night
const HUT_NEAR_M := 150.0
func _give_huts(adults: Array) -> void:
	var huts: Array = []
	for id: String in place_ids:
		if str((places[id] as Dictionary)["kind"]) == "hut":
			huts.append(id)
	var hut_of := {}
	for c: Dictionary in adults:
		var fid: String = str(c.get("work", ""))
		if fid == "" or hut_of.has(fid) or str((places[fid] as Dictionary)["kind"]) != "field":
			continue
		var fp: Vector2 = (places[fid] as Dictionary)["centre"]
		var near: Array = []
		for hid0: String in huts:
			var d: float = ((places[hid0] as Dictionary)["centre"] as Vector2).distance_to(fp)
			if d < HUT_NEAR_M:
				near.append([d, hid0])
		near.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		hut_of[fid] = near.map(func(e: Array) -> String: return str(e[1]))
	var far: Array = []
	for c: Dictionary in adults:
		if not (hut_of.get(str(c["work"]), []) as Array).is_empty():
			var wm: float = _walk_min(str(c["home"]), str(c["work"]))
			if wm >= HUT_MIN:
				far.append([wm, c])
	far.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for e: Array in far:
		var c: Dictionary = e[1]
		for hid: String in hut_of[str(c["work"])]:
			var hp: Dictionary = places[hid]
			var used: int = (hp["residents"] as Array).size()
			if used < (hp["beds"] as Array).size():
				(hp["residents"] as Array).append(c["id"])
				c["hut"] = hid
				c["hut_bed"] = (hp["beds"] as Array)[used]
				metrics["hut_sleepers"] = int(metrics.get("hut_sleepers", 0)) + 1
				break


## where one sleeps and spends the evening: the field hut on its nights out (two working days in three, by the day that
## began at five; home the third, to the household and the larder), else home
func _hut_night(c: Dictionary, day: int = -1) -> bool:
	if not c.has("hut"):
		return false
	if day < 0:
		day = int(floor((clock_min - 300.0) / 1440.0))
	return (day + int(c["seed"])) % 3 != 0


func _base(c: Dictionary) -> String:
	var h := _hour_of(clock_min)
	if (h >= 17.0 or h < 5.0) and _hut_night(c):
		# (unless the day ended nearer home: a hand who had carried the crop in and supped at the tavern walked 175 minutes
		# back out to the hut, run esper-14d-5)
		var at := str(c["place"])
		if places.has(at) and _walk_min(at, str(c["home"])) < _walk_min(at, str(c["hut"])):
			return str(c["home"])
		return str(c["hut"])
	# (the morning after a night out: warmed and fed at the hut's hearth, then out to the field, not an hour's walk home)
	if h >= 5.0 and h < 8.0 and str(c["place"]) == str(c.get("hut", "")) and _hut_night(c, int(floor((clock_min - 300.0) / 1440.0)) - 1):
		return str(c["hut"])
	return str(c["home"])


func _bed_of(c: Dictionary, dest: String) -> Vector2:
	return c["hut_bed"] if c.has("hut") and dest == str(c["hut"]) else c["bed"]


## metres along the lanes from every nav point to nav point n (Dijkstra on the walk graph)
func _nav_dist_from(n: int) -> PackedFloat32Array:
	return walk.dist_from(n)


var _pnav := {}
func _place_nav(id: String) -> int:
	if not _pnav.has(id):
		var dp: Vector2 = (places[id] as Dictionary)["door"]
		_pnav[id] = nearest_nav(dp, 1 if inside_wall(dp) else 0)
	return int(_pnav[id])


## metres along the lanes from a home to a place, given the home's search (_nav_dist_from)
func _lane_m(home: String, to: String, dist: PackedFloat32Array) -> float:
	var hd: Vector2 = (places[home] as Dictionary)["door"]
	var td: Vector2 = (places[to] as Dictionary)["door"]
	var nt := _place_nav(to)
	var nh := _place_nav(home)
	if nt < 0 or nh < 0 or dist[nt] >= 1.0e8:
		return hd.distance_to(td) * 3.0
	return hd.distance_to(nav_pt(nh)) + float(dist[nt]) + nav_pt(nt).distance_to(td)


## game minutes a walk between two places takes at the drawn pace, along the route the walker takes (out through the gates:
## a field beyond the wall can be twice its straight-line distance away), cached by the pair
func _walk_min(a: String, b: String) -> float:
	if not places.has(a) or not places.has(b):
		return 0.0
	return walk.pair_cached(a, b, func() -> float: return _route_m(a, b)) / WALK_M_MIN


## metres from a place's door to another's by its route, no shorter than the line
func _route_m(a: String, b: String) -> float:
	var pa: Vector2 = (places[a] as Dictionary)["door"]
	var pb: Vector2 = (places[b] as Dictionary)["door"]
	var r: Array = find_route(pa, pb)
	var L := 0.0
	var prev := pa
	for q: Variant in r:
		L += prev.distance_to(q as Vector2)
		prev = q
	L += prev.distance_to(pb)
	return maxf(L, pa.distance_to(pb))


## a far worker's meal for the day, packed from the household's larder (bread or dates: grain is cooked at home) when it
## leaves home for its work: eaten at the works, so the midday is not two walks home and back
const PACK_OVER_MIN := 10.0
## the midday rest is taken at the works (the field's bank, the shop's back room) when home is this far: a 45-minute rest
## is not worth two walks of this length
const REST_AT_WORK_MIN := 10.0
## the felt heat in the sun past which the open plots stop work for the afternoon (a dead-heat day's 46; an ordinary
## Bowl afternoon stays under it)
const SIESTA_SUN_C := 42.0
## ... once she feels it (heat units): a hand at work in the open plots goes to the shade at this line
const SIESTA_HEAT := 0.25
## the felt heat in the sun past which the hands cool off early (FIELD_COOL_H, WALK_COOL_H)
const HOT_SUN_C := 40.0
## a hand in the open plots goes to the near gardens' shade at this heat, any day (half an hour there)
const FIELD_COOL_H := 0.3
## a walker in the open sun turns for the nearest shade at this heat
const WALK_COOL_H := 0.3
## a gardens' shade within this walk of a field takes its hands' midday rest and packed meals
const SABLAH_NEAR_MIN := 12.0
## a talk is worth this many game minutes of walking at most (the drawn pace): past it she talks where she is
const NEAR_TALK_MIN := 15.0     # a home this many game minutes' walk from the works packs a meal and rests there at midday
func _pack_meal(c: Dictionary, hh: Dictionary) -> void:
	if str(c["place"]) != str(c["home"]) or str(c["role"]) == "porter":
		return   # (a porter's bag is the loads it moves: its meal would go into the store with them)
	c["skin"] = SKIN_DRINKS
	var pantry: Dictionary = hh["pantry"]
	for _k in range(_pack_n(c)):
		if _packed_kg(c) >= float(_pack_n(c)) * MEAL - 1e-6:
			return
		for g: String in ["bread", "dates", "grain"]:   # (grain: flatbread baked at home from the household's grain)
			if float(pantry.get(g, 0.0)) >= MEAL and _carry_room(c) >= MEAL:
				pantry[g] = float(pantry[g]) - MEAL
				_bag_add(c, g, MEAL)
				break


const SKIN_DRINKS := 4          # a full waterskin: drinks enough for a day at the works


## the meals a far hand packs: two for the day; leaving for k nights at its field's hut, the day's midday and three
## more a night out (supper, breakfast, the next midday)
func _pack_n(c: Dictionary) -> int:
	var d0 := int(floor((clock_min + 120.0 - 300.0) / 1440.0))
	var k := 0
	while k < 3 and _hut_night(c, d0 + k):
		k += 1
	return maxi(2, 1 + 3 * k)


## a far worker at home, about to go out, without its two meals or its water (and a larder with food to pack)
func _needs_pack(c: Dictionary, hh: Dictionary) -> bool:
	if str(c["place"]) != str(c["home"]) or str(c["role"]) == "porter":
		return false
	if int(c.get("skin", 0)) >= SKIN_DRINKS and _packed_kg(c) >= float(_pack_n(c)) * MEAL - 1e-6:
		return false
	return clock_min - float(c.get("packed_t", -1e9)) > 600.0


func _packed_kg(c: Dictionary) -> float:
	return float((c["bag"] as Dictionary).get("bread", 0.0)) + float((c["bag"] as Dictionary).get("dates", 0.0)) + float((c["bag"] as Dictionary).get("grain", 0.0))


## the food a citizen carries for a meal ("" none)
func _packed(c: Dictionary) -> String:
	for g: String in ["bread", "dates", "grain"]:
		if float((c["bag"] as Dictionary).get(g, 0.0)) >= MEAL - 1e-6:
			return g
	return ""


func _new_citizen(ci: int, home: String, hh: Dictionary, k: int, age: String, ppl: Array) -> Dictionary:
	var p: Dictionary = places[home]
	var bed_i: int = (p["residents"] as Array).size()
	var beds: Array = p["beds"]
	var c := {"id": "es.cit.%d" % ci, "home": home, "hh": hh["id"], "bed": beds[bed_i % beds.size()] if not beds.is_empty() else p["centre"],
		"age": age, "people": ppl[0], "tier": ppl[1], "body": "mpfb_male" if _h(ci, 9) < 0.5 else "mpfb_female", "role": "household",
		"group": "town", "work": "", "shift": "early" if _h(ci, 5) < 0.6 else "late", "needs": {"eat": 0.7, "drink": 0.7, "sleep": 0.6, "social": 0.6, "rest": 0.7},
		"act": "IDLE", "place": home, "spot": p["door"], "pos": p["door"], "path": [], "t0": 0.0, "t1": 0.0, "task_end": 0.0,
		"name": _given_name(ci, ppl[0], age) + " " + str(hh["surname"]), "seed": ci, "heat": 0.0, "exposure": "home", "bag": {}}
	c["carry_kg"] = float(CARRY_KG.get(age, 20.0))
	(p["residents"] as Array).append(c["id"])
	if bed_i >= beds.size():
		metrics["homeless"] += 1
	return c


## a given name for the status window (a short stand-in list per people; the names pipeline, tools/names, can replace it)
const GIVEN := {"dasri": ["Qadir", "Haleh", "Ruwa", "Saif", "Nura", "Tamim", "Ilham", "Bashir", "Yusra", "Dhaki", "Ghayth", "Salwa", "Faruq", "Amal", "Rashad", "Zaynab"],
	"izani": ["Marcan", "Tullo", "Severa", "Quintil", "Aurel", "Livara", "Cassio", "Domna", "Faustin", "Juna", "Petro", "Varra", "Cirro", "Emilla", "Gallo", "Ostra"]}


func _given_name(ci: int, people: String, age: String) -> String:
	var list: Array = GIVEN.get(people, GIVEN["dasri"])
	return str(list[int(_h(ci, 17) * list.size()) % list.size()])


func _guard_post(i: int) -> String:
	var posts: Array = []
	for id: String in place_ids:
		if str((places[id] as Dictionary)["kind"]) == "guard":
			posts.append(id)
	return posts[i % posts.size()] if not posts.is_empty() else ""


func _field_for(i: int) -> String:
	var fs: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "field" and not bool(p.get("burnt", false)):
			fs.append(id)
	return fs[i % fs.size()] if not fs.is_empty() else ""


# ================================================================================================================ the day
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


func _in_window(h: float, w: Array) -> bool:
	return h >= float(w[0]) and h < float(w[1])


## a worker whose home is a long walk from its works (PACK_OVER_MIN): it goes out once for the day, with two meals and a skin of
## water, and takes the midday rest at the works (the walks home and back at the drawn pace would eat the rest and the meals)
func _far(c: Dictionary) -> bool:
	return str(c["work"]) != "" and _walk_min(str(c["home"]), str(c["work"])) >= PACK_OVER_MIN


func _work_window(c: Dictionary) -> Array:
	var role: String = str(c["role"])
	if role == "lancer" or role == "militia":
		return [6.0, 18.0] if str(c.get("shift", "day")) != "night" else [18.0, 30.0]
	var far := _far(c)
	if role == "farmer":
		if far:
			return [5.0, 18.0]
		return [5.0, 11.0] if _hour_of(clock_min) < 13.0 else [15.0, 18.0]
	var w: Array = (places[c["work"]] as Dictionary)["hours"] if str(c["work"]) != "" else [8, 17]
	if far:
		return [float(w[0]), minf(float(w[1]), 20.0)] if str(c["shift"]) == "early" else [maxf(float(w[0]), 9.0), float(w[1])]
	if str(c["shift"]) == "early":
		return [float(w[0]), minf(float(w[0]) + 6.0, 13.0)] if _hour_of(clock_min) < 13.5 else [16.0, minf(float(w[1]), 20.0)]
	return [maxf(float(w[0]), 9.0), 13.0] if _hour_of(clock_min) < 13.5 else [16.0, float(w[1])]


## the order Esper's chain asks its steps in (KTownTask.ORDER with Esper's own: the dead, a raid, the undertakers, an
## escort's trip and the heat come before the night; the midday rest before company; a child's play)
const TASK_ORDER := ["dead", "raid", "undertaking", "escort", "heat", "night", "drink", "eat", "errand", "work", "rest", "social",
	"play"]
var _task_chain: Dictionary = {}


## Esper's chain of choice (KTownTask): each step a gate and Esper's policy for it
func _build_task_chain() -> void:
	_task_chain = KTownTask.chain({
		"dead": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool: return bool(c.get("dead", false)),
			func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.task(str(c["home"]), "DEAD", 1.0e7)),   # (indoors, never drawn: the dead are bodies, es_dead.gd)
		"raid": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.done() if _raid_task(c) else {}),
		"undertaking": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.done() if dead_layer != null and bool(dead_layer.call("task", c)) else {}),
		# out with a train's escort: drawn beside the train (_drover_actors), not in the town
		"escort": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool:
				return clock_min >= float(c.get("away_from", 1e18)) and clock_min < float(c.get("away_until", -1.0)),
			func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.task("es.halt" if places.has("es.halt") else str(c["home"]), "ESCORT", float(c["away_until"]) - clock_min)),
		"heat": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.done() if _heat_task(c) else {}),
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return bool(t["night"]) and not bool(t["on_watch"]),
			_task_sleep),
		"drink": KTownTask.need_step("drink", _task_drink),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("meter"), _task_eat),
		"errand": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) != "child" and _errand_due(c, t["hh"], float(t["h"])),
			_task_errand),
		"work": KTownTask.step(_work_due, _task_work),
		"rest": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return float(t["h"]) >= 12.0 and float(t["h"]) < 15.0 and float((t["n"] as Dictionary)["rest"]) < 0.8,
			_task_midday),
		"social": KTownTask.need_step("social", _task_social, 0.45),
		"play": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) == "child" and float(t["h"]) >= 7.0 and float(t["h"]) < 18.0,
			_task_play),
	}, TASK_ORDER, _task_relax)


func _choose_task(c: Dictionary) -> void:
	if _task_chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var role: String = str(c["role"])
	var ctx := {"now": clock_min, "h": h, "n": c["needs"], "hh": _hh(c), "night": KTownTask.is_night(h, 22.0, 4.5), "role": role,
		"on_watch": (role == "lancer" or role == "militia") and str(c.get("shift", "day")) == "night" and (h >= 18.0 or h < 6.0)}
	var t := KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), func(id: String) -> bool: return places.has(id), str(c["home"]))
	if bool(t.get("done", false)):
		return
	_assign(c, str(t["dest"]), str(t["act"]), float(t["dur"]))


## at ease at home; rested and the second shift still to come, at the works when home is far (as the midday rest is)
func _task_relax(c: Dictionary, t: Dictionary) -> Dictionary:
	var h: float = t["h"]
	if h >= 11.0 and h < 16.0 and str(c["age"]) == "adult" and str(c["work"]) != "" and str(c["place"]) == str(c["work"]) \
			and _walk_min(str(c["home"]), str(c["work"])) >= REST_AT_WORK_MIN:
		return KTownTask.act(str(c["work"]), "RELAX")
	return KTownTask.act(_base(c), "RELAX")


func _task_sleep(c: Dictionary, t: Dictionary) -> Dictionary:
	return KTownTask.task(_base(c), "SLEEP", minf(60.0 * (fposmod(5.0 - float(t["h"]), 24.0)) + 10.0, 420.0))


## at home (the house's water jar) or with water in the skin: drunk where one is; otherwise at the nearest well
func _task_drink(c: Dictionary, _t: Dictionary) -> Dictionary:
	return KTownTask.act(str(c["place"]) if str(c["place"]) == str(c["home"]) or int(c.get("skin", 0)) > 0
		else _nearest_with("DRINK", c["pos"]), "DRINK")


## Esper's "where to eat": the packed meal where one is (at the works, in the field's shade); else at home; with the
## larder short, at the nearest food shop open; with none, the reeve's dole, fetched from wherever the town holds food
func _task_eat(c: Dictionary, t: Dictionary) -> Dictionary:
	if _packed(c) != "" and str(c["place"]) != str(c["home"]):
		return KTownTask.act(str(c["place"]), "EAT", "EAT_PACKED")
	if KTownNeeds.has_meal((t["hh"] as Dictionary)["pantry"], FOOD, MEAL):
		return KTownTask.act(str(c["home"]), "EAT")
	var shop := _nearest_food_shop(c["pos"])
	if shop != "":
		return KTownTask.act(shop, "BUY")
	metrics["no_food_shop"] = int(metrics.get("no_food_shop", 0)) + 1
	return KTownTask.act(_dole_source(c["pos"]), "DOLE")


## the household's errand: its larder under ERRAND_MEALS a head and a food shop open, one of the house goes to buy (so the
## morning's hunger, before the shops open, finds food at home and not the reeve's dole)
func _task_errand(c: Dictionary, t: Dictionary) -> Dictionary:
	var hh: Dictionary = t["hh"]
	var dest := _errand_shop(c, hh)
	hh["shopper"] = str(c["id"])
	hh["shopper_t"] = clock_min
	c["errand"] = true
	return KTownTask.act(dest, "BUY")


## what counts as work: an adult with a works in its window, on its watch, or at home a walk's time before the window
## opens (so the shift starts at its hour)
func _work_due(c: Dictionary, t: Dictionary) -> bool:
	return str(c["age"]) == "adult" and str(c["work"]) != "" and (_in_window(float(t["h"]), _work_window(c)) or bool(t["on_watch"])
		or (str(c["place"]) == str(c["home"]) and _in_window(float(t["h"]) + _walk_min(str(c["home"]), str(c["work"])) / 60.0, _work_window(c))))


func _task_work(c: Dictionary, t: Dictionary) -> Dictionary:
	var h: float = t["h"]
	var n: Dictionary = t["n"]
	var dest: String = str(c["work"])
	var act := "WORK"
	var dur := KGamePace.act_min("WORK")
	if _far(c) and _needs_pack(c, t["hh"]):
		_assign(c, str(c["home"]), "PACK", 2.0)   # (at the larder first: two meals and the skin filled)
		return KTownTask.done()
	if _far(c) and str(c["place"]) == dest and h >= 12.0 and h < 15.0 and float(n["rest"]) < 0.8:
		act = "REST"   # the midday rest in the works' shade
		dur = KGamePace.act_min("REST")
		var sh0 := _noon_shade(dest)
		if sh0 != "":
			dest = sh0   # (a hot noon, or a plot with no palms: the gardens' shade; else under the plot's palms)
	if _siesta(c):
		# the open plots under a fierce sun: the hands sit it out in the gardens' shade (or the plot's palms) till it eases
		var sh2 := _near_sablah(str(c["work"]))
		dest = sh2 if sh2 != "" else str(c["work"])
		act = "COOL_OFF" if sh2 != "" else "REST"
		dur = KGamePace.act_min(act)
		if _place_exposure(str(c["place"])) in ["indoors", "home"] or str(c["place"]) == str(c["home"]):
			dest = str(c["place"])   # (not yet out: she waits out the heat where she is, never walks out into it)
			act = "REST"
		metrics["siesta"] = int(metrics.get("siesta", 0)) + 1
	if str(t["role"]) == "porter":
		var job := _claim_job(c)
		if not job.is_empty():
			_assign(c, str(job["from"]), "FETCH", 3.0)
			return KTownTask.done()
		dur = 10.0   # (a hand with nothing to carry looks again soon: the loads are planned each hour)
	return KTownTask.task(dest, act, dur)


## the long midday indoors; at the works when home is far (the walk home and back would eat the rest)
func _task_midday(c: Dictionary, _t: Dictionary) -> Dictionary:
	var dest := str(c["home"])
	if str(c["work"]) != "" and str(c["place"]) == str(c["work"]) and _walk_min(str(c["home"]), str(c["work"])) >= REST_AT_WORK_MIN:
		dest = str(c["work"])
		var sh := _noon_shade(str(c["work"]))
		if sh != "":
			dest = sh   # (the gardens' shade, out of the sun)
	return KTownTask.act(dest, "REST")


## the square when it is near; otherwise the nearest place to talk; and where she is, when every place to talk is far
## (the field gang talks in the field, the house at home)
func _task_social(c: Dictionary, _t: Dictionary) -> Dictionary:
	var dest := _nearest_with("SOCIALIZE", c["pos"])
	if places.has("es.square") and _h(int(c["seed"]), int(clock_min / 60.0)) < 0.55 \
			and ((places["es.square"] as Dictionary)["door"] as Vector2).distance_to(c["pos"]) / WALK_M_MIN < PACK_OVER_MIN:
		dest = "es.square"
	if dest == "" or not places.has(dest) or ((places[dest] as Dictionary)["door"] as Vector2).distance_to(c["pos"]) / WALK_M_MIN >= NEAR_TALK_MIN:
		dest = str(c["place"]) if places.has(str(c["place"])) else str(c["home"])
	return KTownTask.act(dest, "SOCIALIZE")


## a child's play: the square when it is near; otherwise in the lane outside home
func _task_play(c: Dictionary, _t: Dictionary) -> Dictionary:
	return KTownTask.act("es.square" if places.has("es.square") and ((places["es.square"] as Dictionary)["door"] as Vector2).distance_to(
			(places[str(c["home"])] as Dictionary)["door"]) / WALK_M_MIN < PACK_OVER_MIN else str(c["home"]), "PLAY")


func _hh(c: Dictionary) -> Dictionary:
	for hh_v: Variant in households:
		if str((hh_v as Dictionary)["id"]) == str(c["hh"]):
			return hh_v
	return households[0]


## a field hand in the open plots (not under date palms) while the sun is fierce (SIESTA_SUN_C felt in the sun)
func _siesta(c: Dictionary) -> bool:
	var w: Dictionary = places.get(str(c["work"]), {})
	if str(w.get("kind", "")) != "field" or climate == null:
		return false
	if ((w.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary).has("dates"):
		return false
	if _felt.is_empty():
		_refresh_felt()
	return float(_felt.get("sun", 0.0)) >= SIESTA_SUN_C


## a hot sun (HOT_SUN_C felt in it): the early cool-offs run (on an ordinary day the hands keep the old break line, so
## they do not walk to the shade and back all day)
func _hot_sun() -> bool:
	if climate == null:
		return false
	if _felt.is_empty():
		_refresh_felt()
	return float(_felt.get("sun", 0.0)) >= HOT_SUN_C


## the gardens' shade nearest a place, when it is a short walk (SABLAH_NEAR_MIN); "" otherwise
func _near_sablah(from_id: String) -> String:
	if not places.has(from_id):
		return ""
	var at: Vector2 = (places[from_id] as Dictionary)["door"]
	var best := ""
	var bd := SABLAH_NEAR_MIN * WALK_M_MIN
	for id: String in place_ids:
		if str((places[id] as Dictionary)["kind"]) != "sablah":
			continue
		var d: float = ((places[id] as Dictionary)["door"] as Vector2).distance_to(at)
		if d < bd:
			bd = d
			best = id
	return best


## where the midday rest at a works is taken, "" for the works itself: the gardens' shade on a hot noon, and on any noon
## from a grain or fodder plot or a well, which have no palms to sit under (seen in the shots of 2026-12-23); with no such
## shade in reach, the palms of the nearest date plot
func _noon_shade(work: String) -> String:
	var p: Dictionary = places.get(work, {})
	var kind := str(p.get("kind", ""))
	var dates: bool = ((p.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary).has("dates")
	var open_sun: bool = kind == "well" or (kind == "field" and not dates)
	var sh := _near_sablah(work) if open_sun or _hot_sun() else ""
	return sh if sh != "" or not open_sun else _near_palms(work)


## the date plot nearest a place, within the same short walk; "" otherwise
func _near_palms(from_id: String) -> String:
	var at: Vector2 = (places[from_id] as Dictionary)["door"]
	var best := ""
	var bd := SABLAH_NEAR_MIN * WALK_M_MIN
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "field" or bool(p.get("burnt", false)) \
				or not ((p.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary).has("dates"):
			continue
		var d: float = (p["door"] as Vector2).distance_to(at)
		if d < bd:
			bd = d
			best = id
	return best


func _nearest_with(act: String, from: Vector2) -> String:
	return places_reg.nearest_with(act, from, _hour_of(clock_min))


func _assign(c: Dictionary, dest: String, act: String, dur: float, speed: float = -1.0) -> void:
	if speed <= 0.0:
		speed = WALK_M_MIN
	var p: Dictionary = places[dest]
	# a task interrupted on the way (the bell) starts from where the citizen is, not where it was going
	var here: Vector2 = (citizen_pos(c)["pos"] as Vector2) if clock_min < float(c.get("t1", 0.0)) else (c["spot"] as Vector2)
	var was_moving: bool = clock_min < float(c.get("t1", 0.0))
	# sat, and the next task is sitting in the same room (another drink, the talk going on): she stays in her seat, the
	# task's end moved on (her walk and arrival stay as they were, so the sit-down is not played again)
	if c.has("seat") and seats != null and not was_moving and str(c["place"]) == dest and SEAT_FOR.has(act):
		c["act"] = act
		c["seat_for"] = str(SEAT_FOR[act])
		c["task_end"] = clock_min + dur
		c.erase("rise")
		return
	# a seat held is given back; one sat in is got up from first (the walk waits while she stands)
	var rise_min := 0.0
	c.erase("rise")
	if c.has("seat"):
		if seats != null:
			if not was_moving:
				rise_min = (KSeats.UP_S + KSeats.SWAP_S * 0.5) * _mps
				c["rise"] = {"id": str(c["seat"]), "purpose": str(c.get("seat_for", "relax")), "from": clock_min, "until": clock_min + rise_min}
			seats.call("release", str(c["id"]))
		c.erase("seat")
	# release the standing slot held at the last place, then take the lowest free one here: slot i stands at spot i % n, the
	# later rounds in rings round it (1.1 m a ring), so no two people at a place share a spot
	var prev: Dictionary = places.get(str(c["place"]), {})
	if not prev.is_empty() and c.has("slot"):
		(prev["taken"] as Dictionary).erase(int(c["slot"]))
	c.erase("slot")
	if not prev.is_empty() and c.has("hand"):
		(prev.get("hand_taken", {}) as Dictionary).erase(int(c["hand"]))
	c.erase("hand")
	var target: Vector2
	# eating, drinking, talking or at her ease in a furnished room: the best free seat there for it (at a table to eat,
	# by others to talk, a backed seat by the fire to rest), her target the spot she sits down from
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
	elif act == "SLEEP" or (act == "REST" and (dest == str(c["home"]) or dest == str(c.get("hut", "")))):
		# (a rest at the works or in the gardens' shade is taken there: every rest was sent to the bed at home, so a far
		# hand "resting at the works" walked home and back at midday, run esper-walkwhen)
		target = _bed_of(c, dest)
	elif (p["spots"] as Array).size() > 0:
		var got: Array = places_reg.take_slot(p, str(c["id"]), true, 4000)
		target = got[1]
		c["slot"] = int(got[0])
	else:
		target = p["door"]
	var from: Vector2 = here
	var same: bool = str(c["place"]) == dest and not was_moving
	var hand: bool = act in HAND_ACTS
	var path: Array = [from, target] if same else find_route(from, p["door"] if not bool(p["outdoor"]) and not hand else target)
	if not same and not bool(p["outdoor"]) and not hand:
		path.append(target)
	var L := 0.0
	for i in range(path.size() - 1):
		L += (path[i] as Vector2).distance_to(path[i + 1])
	if act == "WORK" and not same:
		var wk_k := "work_from_" + str(c.get("act", ""))
		metrics[wk_k] = float(metrics.get(wk_k, 0.0)) + L / speed
	c["path"] = path
	c["path_len"] = L
	c["speed"] = speed
	c["t0"] = clock_min + rise_min
	c["t1"] = float(c["t0"]) + L / speed
	c["task_end"] = float(c["t1"]) + dur
	c["act"] = act
	c["place"] = dest
	_stand_release(c)
	c["spot"] = target
	c["face"] = facing.at(p, target, int(c["seed"]), act)
	c["pos"] = target
	if c.has("slot") or c.has("seat") or c.has("hand"):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)


## the town-wide standing grid (0.7 m cells, krator/sim/town/ktown_places.gd): every slot-holder's spot, so two places'
## spots never put two people in one
func _stand_clash(q: Vector2, cid: String) -> bool:
	return places_reg.stand_clash(q, cid)


func _stand_release(c: Dictionary) -> void:
	if c.has("stand_key"):
		places_reg.stand_release(str(c["id"]), c["stand_key"])
		c.erase("stand_key")


## people standing outdoors closer than `r` to another (Skywatch's no-overlap rule for the embodied crowd; must be 0)
func stacked_pairs(r: float = 0.6) -> int:
	var pts: Array = []
	for c_v: Variant in citizens:
		var cp := citizen_pos(c_v as Dictionary)
		if bool(cp["outdoor"]) and not bool(cp["moving"]):
			pts.append(cp["pos"])
	return KTownPlaces.stacked(pts, r)


func _complete(c: Dictionary) -> void:
	var act: String = str(c["act"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pantry: Dictionary = hh["pantry"]
	c["last_done"] = [act, str(c["place"]), clock_min]
	match act:
		"EAT":
			var ate := false
			var pk := _packed(c) if str(c["place"]) != str(c["home"]) else ""
			if pk != "":
				(c["bag"] as Dictionary)[pk] = float((c["bag"] as Dictionary)[pk]) - MEAL
				if float((c["bag"] as Dictionary)[pk]) < 1e-6:
					(c["bag"] as Dictionary).erase(pk)
				_book("consumed", pk, MEAL)
				n["eat"] = 1.0
				metrics["meals"] += 1
				metrics["meals_packed"] = int(metrics.get("meals_packed", 0)) + 1
				ate = true
			var eaten := "" if ate else KTownNeeds.eat_from(pantry, FOOD, MEAL)
			if eaten != "":
				_book("consumed", eaten, MEAL)
				n["eat"] = 1.0
				metrics["meals"] += 1
				ate = true
			if not ate:
				short["bread"] = float(short.get("bread", 0.0)) + MEAL
		"DRINK":
			if str(c["place"]) != str(c["home"]) and not (places[str(c["place"])]["acts"] as Array).has("DRINK"):
				c["skin"] = maxi(0, int(c.get("skin", 0)) - 1)   # (a swallow from the skin)
			pantry["water"] = maxf(0.0, float(pantry.get("water", 0.0)))
			_book("made", "water", 1.0)
			_book("consumed", "water", 1.0)
			n["drink"] = 1.0
			metrics["drinks"] += 1
		"BUY", "DOLE":
			if _buy(c, hh):
				return
		"STOW":
			_stow(c, hh)
		"PACK":
			_pack_meal(c, hh)
			c["packed_t"] = clock_min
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
		"SOCIALIZE", "PLAY":
			n["social"] = 1.0
	_choose_task(c)


func _buy(c: Dictionary, hh: Dictionary) -> bool:
	## at a shop: a day of the household's meals into the shopper's bag, as much as the shelf has, her purse pays and
	## she can carry; at a store (no shop open), the reeve's dole. -> true when she has something to carry home (STOW)
	var p: Dictionary = places[c["place"]]
	var stock: Dictionary = p["stock"]
	var acct := "hh:" + str(hh["id"])
	if str(c["act"]) == "BUY":
		var want: float = float((hh["members"] as Array).size()) * MEAL * 6.0   # two days' meals (a sack's worth: CARRY_KG), of one food or several
		for g: String in FOOD:
			if not (p["shop"] as Array).has(g):
				continue
			if want < MEAL:
				break
			if g == "grain":
				# (grain is the mill's first: a house buys it only up to a day's meals, when bread and dates did not fill that;
				# bought for two days it lay a tonne deep in the larders while the mill stood empty, run esper-trace-2)
				want = minf(want, float((hh["members"] as Array).size()) * MEAL * 3.0 - KTownNeeds.food_kg(hh["pantry"], FOOD) - _packed_kg(c))
				if want < MEAL:
					break
			var q: float = KTownNeeds.buy_kg(want, float(stock.get(g, 0.0)), _carry_room(c), _bal(acct), float(PRICE[g]))
			if q < MEAL:
				continue
			var got: float = _take(p, g, q)
			_bag_add(c, g, got)
			_pay(acct, str(p["till"]) if str(p["till"]) != "" else TREASURY, got * float(PRICE[g]), "food")
			metrics["purchases"] += 1
			metrics["bought_units"] = float(metrics.get("bought_units", 0.0)) + got
			want -= got
	if _bag_kg(c) <= 1e-6 and bool(c.get("errand", false)):
		# an errand (nobody hungry yet) that found nothing it could pay for: home again; hunger, if it comes, asks the dole
		c.erase("errand")
		hh["shopper"] = ""
		return false
	c.erase("errand")
	if _bag_kg(c) <= 1e-6:
		# the dole: a day's food from where she is (a store, or a shop or the serai, the treasury paying its till), carried
		# home; with nothing here, on to the nearest place that holds food
		if str(c["act"]) == "DOLE" or bool(p["store"]):
			for g2: String in ["dates", "grain", "bread"]:
				var q2: float = minf(minf(float((hh["members"] as Array).size()) * MEAL * 3.0, _carry_room(c)), float(stock.get(g2, 0.0)))
				if q2 >= MEAL:
					var got2: float = _take(p, g2, q2)
					_bag_add(c, g2, got2)
					if str(p["till"]) != "" and not bool(p["store"]):
						_pay(TREASURY, str(p["till"]), got2 * float(PRICE[g2]), "the dole")
					metrics["doles"] = int(metrics.get("doles", 0)) + 1
					metrics["dole_units"] = float(metrics.get("dole_units", 0.0)) + got2
					break
		if _bag_kg(c) <= 1e-6 and not bool(c.get("dole_tried", false)):
			var src := _dole_source(c["pos"], str(p["id"]))
			if src != "":
				c["dole_tried"] = true
				_assign(c, src, "DOLE", KGamePace.act_min("DOLE"))
				return true
	c.erase("dole_tried")
	if str(hh.get("shopper", "")) == str(c["id"]) and _bag_kg(c) <= 1e-6:
		hh["shopper"] = ""
	if _bag_kg(c) > 1e-6:
		_assign(c, str(c["home"]), "STOW", KGamePace.act_min("STOW"))
		return true
	metrics["hungry"] = int(metrics.get("hungry", 0)) + 1
	return false


## the larder's level (meals a head) that sends a household to the shops: it buys two days' meals (six) a trip, so sent at six
## it went nearly every day and the town walked 15.2% of its time, run esper-fix-10
const ERRAND_MEALS := 4.0
## a household's errand is due: its larder under ERRAND_MEALS a head, nobody of it already out buying (or gone over two
## hours), a food shop open; one who works goes only outside its hours, and not on a night out at the hut (an elder any
## time); but with under a day's meals in the larder whoever can goes, work or no (a house whose grown hands all work the
## far plots is never home while the shops are open: hh.116 and hh.119 went hungry with 90 Talents, run esper-trace-1)
func _errand_due(c: Dictionary, hh: Dictionary, h: float) -> bool:
	if h < 6.0 or h >= 20.0:
		return false
	if str(hh.get("shopper", "")) != "" and clock_min - float(hh.get("shopper_t", -1e9)) < 120.0:
		return false
	var food := 0.0
	for g: String in FOOD:
		food += float((hh["pantry"] as Dictionary).get(g, 0.0))
	if food >= float((hh["members"] as Array).size()) * MEAL * ERRAND_MEALS:
		return false
	# (one who works leaves the shopping to whoever of the house works nowhere: the first to notice went, a field hand off
	# an hour's walk as soon as a grandmother at home, and the town walked 15.1% of its time, run esper-fix-11)
	if str(c["work"]) != "" and _house_has_free_hand(hh):
		return false
	if _hut_night(c) or (str(c["work"]) != "" and _in_window(h, _work_window(c))):
		# (from its work only for a larder under a day's meals, and in time to be back)
		if food >= float((hh["members"] as Array).size()) * MEAL * 2.0 or h >= 14.0:
			return false
	return _errand_shop(c, hh) != ""


## someone of the house, no child, who works nowhere: the one who does its shopping
func _house_has_free_hand(hh: Dictionary) -> bool:
	for m: Variant in (hh["members"] as Array):
		var o: Dictionary = _cit(str(m))
		if not o.is_empty() and str(o["age"]) != "child" and str(o["work"]) == "" and not bool(o.get("dead", false)):
			return true
	return false


## the shop an errand goes to: the nearest whose bread and dates (its grain too, for a larder under half a day) are worth
## the walk, a day of the household's meals; a shelf with a kilo left sent 929 errands in six days, run esper-fix-9
func _errand_shop(c: Dictionary, hh: Dictionary) -> String:
	var day_kg: float = minf(float((hh["members"] as Array).size()) * MEAL * 3.0, 10.0)   # (a sack, for the lancers' mess)
	var low: bool = KTownNeeds.food_kg(hh["pantry"], FOOD) < day_kg * 0.5
	return _nearest_food_shop(c["pos"], day_kg, FOOD if low else ["bread", "dates"])


## where the reeve's dole is drawn: the nearest place (not a field, not a house) holding a meal of food, stores first
func _dole_source(from: Vector2, not_id: String = "") -> String:
	var best := ""
	var bd := 1e18
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if id == not_id or str(p["kind"]) in ["field", "house", "tent"] or float(p.get("cap_kg", 0.0)) <= 0.0:
			continue
		var food := 0.0
		for g: String in ["dates", "grain", "bread"]:
			food += float((p["stock"] as Dictionary).get(g, 0.0))
		if food < MEAL * 3.0:
			continue
		var d: float = (p["door"] as Vector2).distance_squared_to(from) * (0.25 if bool(p["store"]) else 1.0)
		if d < bd:
			bd = d
			best = id
	return best


## the nearest open shop with food on its shelves (`least` kg in all of `foods`)
func _nearest_food_shop(from: Vector2, least: float = 1.0, foods: Array = FOOD) -> String:
	var best := ""
	var bd := 1e18
	var h := _hour_of(clock_min)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not (p["acts"] as Array).has("BUY") or not _in_window(h, p["hours"]):
			continue
		var kg := 0.0
		for g: String in foods:
			if (p["shop"] as Array).has(g):
				kg += float((p["stock"] as Dictionary).get(g, 0.0))
		if kg < least:
			continue
		var d: float = (p["door"] as Vector2).distance_squared_to(from)
		if d < bd:
			bd = d
			best = id
	return best


# ================================================================================================================ economy
func _book(col: String, g: String, q: float) -> void:
	KTownBooks.ledger_book(ledger, col, g, q)


func _holdings() -> Dictionary:
	var out := {}
	for g: String in GOODS:
		out[g] = 0.0
	for id: String in place_ids:
		for g: String in ((places[id] as Dictionary)["stock"] as Dictionary).keys():
			out[g] = float(out.get(g, 0.0)) + float(((places[id] as Dictionary)["stock"] as Dictionary)[g])
	for hh_v: Variant in households:
		for g: String in ((hh_v as Dictionary)["pantry"] as Dictionary).keys():
			out[g] = float(out.get(g, 0.0)) + float(((hh_v as Dictionary)["pantry"] as Dictionary)[g])
	for c_v: Variant in citizens:
		var bag: Dictionary = (c_v as Dictionary).get("bag", {})
		for g: String in bag.keys():
			out[g] = float(out.get(g, 0.0)) + float(bag[g])
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["state"]) != "here":
			continue   # a train on the road is outside the town's books: it comes in as imported, leaves as exported
		for g: String in ((cv_v as Dictionary)["cargo"] as Dictionary).keys():
			out[g] = float(out.get(g, 0.0)) + float(((cv_v as Dictionary)["cargo"] as Dictionary)[g])
	return out


func _money_total() -> float:
	## the money of the town's own accounts (the treasury, the tills, the purses), Talents
	if kmoney == null:
		return 0.0
	return float(((kmoney.call("totals") as Dictionary).get("esper", {}) as Dictionary).get(CURRENCY, 0)) / float(KMoney.MINOR)


func _seed_stocks() -> void:
	## the opening stocks, put into the containers (what does not fit is not there); each till its float, the treasury its coin
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) == "field":
			continue
		for g: String in (p["shop"] as Array):
			_put(p, g, 40.0)
		var rc: Dictionary = p["recipe"]
		if not rc.is_empty():
			for g: String in (rc["in"] as Dictionary).keys():
				if g != "water":
					_put(p, g, 30.0)
		if bool(p["store"]):
			for g: String in ["grain", "dates", "salt", "timber", "wool", "hides", "fuelwood"]:
				_put(p, g, 120.0)
			# (and flour: the ovens draw some 270 kg a day, and a town with a mill keeps flour in its stores, run esper-fix-4)
			for g1: String in ["iron", "charcoal", "tanbark", "flour"]:
				_put(p, g1, 40.0)
		if str(p["kind"]) == "pens":
			_put(p, "fodder", 200.0)
		if str(p["till"]) != "":
			kmoney.call("mint", str(p["till"]), 60 * KMoney.MINOR, "opening")
	kmoney.call("mint", TREASURY, 800 * KMoney.MINOR, "opening")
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
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0
	if books != null:
		books.call("rebase", _books_totals())


## the town's books: every good's residual (closing - (opening + made + imported - exported - consumed - spoiled - stolen)), and
## the money's; `ok` when both are under a hundredth (Skywatch's rule)
func get_ledger_report() -> Dictionary:
	var gr: Dictionary = KTownBooks.ledger_residuals(ledger.keys(), KTownBooks.by_good(ledger), _holdings())
	var worst: float = float(gr["max_abs_residual"])
	var rows: Dictionary = gr["rows"]
	# the money: the town's accounts against their books (opening + minted - burned + in - out), and every book closing
	var mres := 0.0
	var bad: Array = kmoney.call("check") if kmoney != null else []
	for b_v: Variant in bad:
		mres += float(int((b_v as Dictionary)["have"]) - int((b_v as Dictionary)["want"])) / float(KMoney.MINOR)
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows, "treasury": _bal(TREASURY),
		"money_total": _money_total()}


## what the town may still make of each good its policy caps before it holds the cap: the stock of every place but the
## houses, the fields' sacks and the loads in hand counted -> {good: kg}
func _policy_room() -> Dictionary:
	var left := {}
	if not govern_enabled:
		return left
	for g: String in GOVERN_POLICY:
		if (GOVERN_POLICY[g] as Dictionary).has("max"):
			left[g] = float(GOVERN_POLICY[g]["max"])
	for g: String in left:
		var has := 0.0
		for id: String in place_ids:
			has += float(((places[id] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
		for c_v: Variant in citizens:
			has += float(((c_v as Dictionary)["bag"] as Dictionary).get(g, 0.0))
		left[g] = maxf(0.0, float(left[g]) - has)
	return left


## the hour's work: the recipes run for the workers present (outdoor work turns to the cool hours in the heat), the wages
func _produce_hour() -> void:
	## the hour's work, on the registry (RECONCILE.md "Esper on the registry"): first what has waited out its hold (the
	## vat's leather, the risen dough's bread) comes out; then each line runs its registry recipe for the hands present at
	## it: batches = per_hour(rc) x crew_factor(the hands, the station, the space) x the governor's rate, as far as the
	## inputs on hand and the room in its containers (the waiting batches counted in) allow; a batch with a hold_h takes
	## its inputs now and books its output when it comes due (a field's crop not picked stays on the plant)
	var now_h: float = clock_min / 60.0
	var table: Dictionary = _reg.call("table") if _reg != null else {}
	var left := _policy_room()
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var lines: Array = p.get("lines", [])
		if lines.is_empty():
			continue
		var st: Dictionary = p["stock"]
		var due: Dictionary = KTownWork.hold_due(p["hold"], now_h)
		for g0: String in due:
			st[g0] = float(st.get(g0, 0.0)) + float(due[g0])
			_book("made", g0, float(due[g0]))
			metrics["produced"] += float(due[g0])
		if bool(p.get("burnt", false)):
			continue
		var present: int = mini(KTownWork.hands_present(p["workers"], _cit, id, clock_min), int(p["posts"]))
		if present <= 0:
			continue
		var k: float = KTownWork.rate(gov_k, id, govern_enabled)
		var space := _work_space(p)
		var split := _split_hands(present, lines)
		for li in range(lines.size()):
			if int(split[li]) <= 0:
				continue
			var ln: Dictionary = lines[li]
			var rc: Dictionary = ln["rc"]
			var crew: Array = []
			for n in range(int(split[li])):
				crew.append(_worker_rec(rc))
			var batches: float = KTownWork.per_hour(rc) * KTownWork.crew_factor(rc, crew, ln["station"], space, table) * k
			var ins: Dictionary = KTownWork.pick_inputs(rc["in"], st)
			# (what bounds each line, for the audit's print: [hand-hours, governor sum, hours worked, batches the hands
			# and governor allow, after the inputs on hand, after the room])
			var dg: Dictionary = metrics.get("line_diag", {})
			var dl: Array = dg.get(str(ln["rid"]), [0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
			dl[0] = float(dl[0]) + float(split[li])
			dl[1] = float(dl[1]) + k
			dl[2] = float(dl[2]) + 1.0
			dl[3] = float(dl[3]) + batches
			batches = KTownWork.inputs_limit(ins, st, batches, ["water"], short)
			dl[4] = float(dl[4]) + batches
			dg[str(ln["rid"])] = dl
			metrics["line_diag"] = dg
			# the room for what it makes (with what its inputs free), the waiting batches counted in (held)
			var free_kg := 0.0
			var free_m3 := 0.0
			for g: String in ins.keys():
				if g != "water":
					free_kg += float(ins[g])
					free_m3 += float(ins[g]) / float(EsGoods.KG_M3.get(g, 500.0))   # (a recipe's alternative, rice for the mill's grain, is no Esper good)
			var out_kg := 0.0
			var out_m3 := 0.0
			for g: String in (rc["out"] as Dictionary).keys():
				out_kg += float((rc["out"] as Dictionary)[g])
				out_m3 += float((rc["out"] as Dictionary)[g]) / float(EsGoods.KG_M3.get(g, 500.0))
			var hm := held(id)
			var net_kg: float = out_kg - free_kg
			var net_m3: float = out_m3 - free_m3
			if net_kg > 1e-9:
				batches = minf(batches, maxf(0.0, float(p.get("cap_kg", 0.0)) - hm.x) / net_kg)
			if net_m3 > 1e-12:
				batches = minf(batches, maxf(0.0, float(p.get("cap_m3", 0.0)) - hm.y) / net_m3)
			for g: String in (rc["out"] as Dictionary).keys():
				if left.has(g) and float(rc["out"][g]) > 0.0:
					batches = minf(batches, float(left[g]) / float(rc["out"][g]))
			dl[5] = float(dl[5]) + maxf(batches, 0.0)
			if batches <= 1e-6:
				continue
			for g: String in ins.keys():
				var q: float = float(ins[g]) * batches
				if g == "water":
					_book("made", "water", q)     # the leat and the well: drawn as it is used
					_book("consumed", "water", q)
					continue
				st[g] = float(st[g]) - q
				_book("consumed", g, q)
			var now_out: Dictionary = KTownWork.hold_start(p["hold"], rc, batches, now_h)
			for g: String in now_out.keys():
				st[g] = float(st.get(g, 0.0)) + float(now_out[g])
				_book("made", g, float(now_out[g]))
				metrics["produced"] += float(now_out[g])
				if left.has(g):
					left[g] = maxf(0.0, float(left[g]) - float(now_out[g]))
			var mk: Dictionary = metrics.get("batches", {})
			mk[str(ln["rid"])] = float(mk.get(str(ln["rid"]), 0.0)) + batches
			metrics["batches"] = mk


## the hands present split over a works' lines, each to the line least manned for its posts (the weaver's spinners and
## weavers in step) -> [n a line]
func _split_hands(present: int, lines: Array) -> Array:
	var split: Array = []
	split.resize(lines.size())
	split.fill(0)
	for n in range(present):
		var best := -1
		var br := INF
		for li in range(lines.size()):
			var posts: int = int((lines[li] as Dictionary)["posts"])
			if int(split[li]) >= posts:
				continue
			var r: float = float(split[li]) / float(posts)
			if r < br:
				br = r
				best = li
		if best < 0:
			break
		split[best] = int(split[best]) + 1
	return split


## the light a works has now (KTownWork.lit): an indoor works keeps its lamps and hearth lit (its oven, forge or brazier:
## Esper draws no lamp record yet, so every indoor works counts as lit); outdoors, the day (06:00 to 19:00)
func _work_space(p: Dictionary) -> Dictionary:
	if not bool(p["outdoor"]):
		return {"indoor": true, "windows": 1, "light": true, "night": false}
	var h := _hour_of(clock_min)
	return {"indoor": false, "light": false, "night": h < 6.0 or h >= 19.0}


func _store_for(g: String) -> Dictionary:
	## the store a good goes to: the one of those that hold it with the most room for it
	var best: Dictionary = {}
	var br := 0.5
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not _holds(p, g) or str(p["kind"]) == "serai":
			continue
		var r := room_for(id, g)
		if r > br:
			br = r
			best = p
	return best


# ================================================================================================================ stores and carriers
const HAND_ACTS := ["FETCH", "DELIVER", "STOW", "BUY", "DOLE", "PACK"]   # tasks done at a door: a hand-over, in a ring round it
const CAMEL_KG := 150.0                                          # what a pack camel carries
const CAMEL_M3 := 0.6


## the money's accounts: the treasury, a till for every place that sells or works, the player's purse
func _open_accounts() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	kmoney.call("account", {"id": TREASURY, "owner": "esper:reeve", "kind": "treasury", "currency": CURRENCY, "settlement": "esper",
		"name": "the reeve's treasury at Esper"})
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["shop"] as Array).is_empty() and (p["recipe"] as Dictionary).is_empty() and str(p["kind"]) != "serai":
			continue
		if str(p["kind"]) == "field":
			continue
		p["till"] = "till:" + id
		kmoney.call("account", {"id": p["till"], "owner": id, "owned_by": TREASURY, "kind": "workplace", "currency": CURRENCY,
			"settlement": "esper", "name": _place_name(p)})
	kmoney.call("account", {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"})
	kmoney.call("mint", "player", int(round(PLAYER_PURSE * KMoney.MINOR)), "opening")
	var specs := {}
	for g: String in GOODS:
		specs["esper_" + g] = {"label": g.capitalize(), "unit_kg": 1.0, "food": g in FOOD or g == "tea" or g == "salt", "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _open_purse(hh: Dictionary) -> void:
	kmoney.call("account", {"id": "hh:" + str(hh["id"]), "owner": str(hh["id"]), "kind": "household", "currency": CURRENCY,
		"settlement": "esper", "name": "the house of %s" % str(hh["surname"])})


func _bal(acct: String) -> float:
	return KTownMoney.balance(kmoney, acct)


## pay `talents` (as much of it as `from` holds) -> what was paid
func _pay(from: String, to: String, talents: float, why: String) -> float:
	return KTownMoney.pay(kmoney, from, to, talents, why)


func treasury_t() -> float:
	return _bal(TREASURY)


func till_t(pid: String) -> float:
	var p: Dictionary = places.get(pid, {})
	return _bal(str(p.get("till", ""))) if str(p.get("till", "")) != "" else 0.0


## each place's store furniture (es_goods.gd): its public room's own bins, larders and barrels, and the sacks, jars, bins or
## hay racks laid along its walls; a field's sacks at its middle. The place's capacity is what they hold; es_interiors.gd
## draws the laid ones (`draw`)
func _lay_containers() -> void:
	var dims := EsperInteriors.catalog_dims()
	var boxes := EsGoods.catalog_boxes()
	var laid_n := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var kind := str(p["kind"])
		var keeps: bool = not (p["shop"] as Array).is_empty() or not (p["recipe"] as Dictionary).is_empty() or bool(p["store"]) or kind in ["serai", "pens"]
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
			var key := str(L["key"])
			var ib: Array = EsperInteriors.interior_box(str(L.get("kit", "iziz-vernacular")), key)
			if ib.size() < 6 or bool(p["outdoor"]):
				ib = EsGoods.lot_box(L)
			var occ: Array = []
			var own: Array = []
			if EsperInteriors.PUBLIC_ROOMS.has(key):
				own = EsperInteriors.plan_room(L, ib, EsperInteriors.PUBLIC_ROOMS[key], dims)
			elif key == "ds_jabal_caravanserai":
				own = EsperInteriors.plan_room(L, ib, EsperInteriors.SERAI_GEAR, dims)
			elif key == "vern_caravanserai":
				own = EsperInteriors.plan_room(L, ib, EsperInteriors.KHAN_GEAR, dims)
			for r2_v: Variant in own:
				var r2: Dictionary = r2_v
				var od: Vector2 = dims.get(str(r2["key"]), Vector2(1, 1))
				var oq: int = int(r2.get("q", 0))
				occ.append([float(r2["u"]), float(r2["v"]), (od.y if oq % 2 == 1 else od.x) * 0.5 + 0.05, (od.x if oq % 2 == 1 else od.y) * 0.5 + 0.05])
				if EsGoods.is_store_piece(str(r2["key"])):
					r2["y"] = float(L["y"]) + float(r2["y_local"])
					recs.append(r2)
			for bk_v: Variant in (p.get("bunks", []) as Array):
				var bk: Dictionary = bk_v
				if bk.has("u"):
					var turned: bool = absf(sin(float(bk.get("ry_local", 0.0)))) > 0.5
					occ.append([float(bk["u"]), float(bk["v"]), (EsperInteriors.BUNK_D if turned else EsperInteriors.BUNK_W) * 0.5 + 0.1,
						(EsperInteriors.BUNK_W if turned else EsperInteriors.BUNK_D) * 0.5 + 0.1])
			var spec: Array = EsGoods.STORE_PIECES.get(kind, [])
			var bulk: Dictionary = EsGoods.bulk_of(key)
			if not bulk.is_empty():
				p["bulk"] = bulk
				if not bool(bulk["sacks"]):
					spec = []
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
		p["gen_kg"] = kg
		p["gen_m3"] = m3
		var bm3: float = float((p.get("bulk", {}) as Dictionary).get("m3", 0.0))
		p["cap_kg"] = kg + bm3 * EsGoods.BEAR_KG_M3
		p["cap_m3"] = m3 + bm3
		# what it keeps of each good: a shop what it sells, a works what it works up, the serai what the caravans buy
		if kind == "serai":
			p["keep"] = SERAI_KEEP.duplicate()
		elif not bool(p["store"]) and kind != "field" and kind != "pens":
			# a food shop keeps a day's custom (the town eats some 800 kg a day across its shops); a works four hours of its
			# inputs, the mill and the ovens eight (the bakers start at three, before the mill and the porters); never more than a third of its containers' room
			for g: String in (p["shop"] as Array):
				(p["keep"] as Dictionary)[g] = minf(FOOD_KEEP_KG if g in FOOD else KEEP_KG, room_for(id, g) / 3.0)
			var rc: Dictionary = p["recipe"]
			for g2: String in (rc.get("in", {}) as Dictionary).keys():
				if g2 != "water":
					(p["keep"] as Dictionary)[g2] = minf(maxf(KEEP_KG, float(rc["in"][g2]) * float(rc["per_hour"]) * (8.0 if BREAD_CHAIN.has(g2) else 4.0)), room_for(id, g2) / 3.0)
		elif kind == "pens":
			p["keep"] = {"fodder": 150.0}
	metrics["store_pieces_laid"] = laid_n
	metrics["store_pieces_assumed"] = EsGoods.assumed.keys()   # held by a share of the box: no cargo rule, no spec


func _holds(p: Dictionary, g: String) -> bool:
	match str(p["kind"]):
		"store":
			return g in STORE_GOODS
		"serai":
			return true
		"pens":
			return g == "fodder"
	return bool(p["store"]) and g in STORE_GOODS


## what a place holds now, kg and m3
func held(pid: String) -> Vector2:
	var p: Dictionary = places[pid]
	var h := KTownStore.held(p, EsGoods.KG_M3)
	if not (p.get("hold", []) as Array).is_empty():
		h += KTownWork.hold_held(p["hold"], EsGoods.KG_M3)   # the batches waiting in the vat or the oven fill it
	return h


## the room a place's containers have left for a good (kg): a kit's bulk bins for the goods they take, the laid pieces for
## the rest (each compartment bounded on its own, so the whole never holds more than both)
func room_for(pid: String, g: String) -> float:
	var p: Dictionary = places[pid]
	var r := KTownStore.room_for(p, g, EsGoods.KG_M3)
	if not (p.get("hold", []) as Array).is_empty():
		var hv := KTownWork.hold_held(p["hold"], EsGoods.KG_M3)
		r = maxf(0.0, r - maxf(hv.x, hv.y * float(EsGoods.KG_M3.get(g, 500.0))))
	return r


## put kg of a good into a place's containers -> what fitted
func _put(p: Dictionary, g: String, kg: float) -> float:
	return KTownStore.put(p, g, minf(kg, room_for(str(p["id"]), g)), EsGoods.KG_M3)


## take up to kg of a good from a place -> what it got
func _take(p: Dictionary, g: String, kg: float) -> float:
	return KTownStore.take(p, g, kg)


func _bag_kg(c: Dictionary) -> float:
	return KTownStore.load_kg(c["bag"])


func _carry_room(c: Dictionary) -> float:
	return KTownCarry.carry_room(c)


func _bag_add(c: Dictionary, g: String, kg: float) -> void:
	KTownCarry.load_add(c["bag"], g, kg)


func _caravan_room(cv: Dictionary, g: String) -> float:
	return KTownStore.load_room(cv["cargo"], g, float(cv["cap_kg"]), float(cv["cap_m3"]), EsGoods.KG_M3)


## where a hand-over is stood: a ring round the place's door (1.3 m, then 2.4 m), one to a spot
func _hand_spot(p: Dictionary, c: Dictionary) -> Vector2:
	if not p.has("hand_taken"):
		p["hand_taken"] = {}
	var taken: Dictionary = p["hand_taken"]
	var door: Vector2 = p["door"]
	var out: Vector2 = door - (p["centre"] as Vector2) if not bool(p["outdoor"]) else Vector2(0, 1)
	var a0: float = atan2(out.y, out.x) if out.length() > 0.1 else 0.0
	# slot si: the first 8 in an arc before the door (1.3 m), then full rings 1.1 m apart, 8 x (ring + 1) slots each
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


## the place to draw a good from: a store holding it, or a works or the serai with more of it than it keeps
func _source_for(g: String, not_id: String) -> Dictionary:
	var best: Dictionary = {}
	var bq := 4.0
	for id: String in place_ids:
		if id == not_id:
			continue
		var p: Dictionary = places[id]
		var kind := str(p["kind"])
		if kind == "field":
			continue
		var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) - _claimed_from(id, g)
		var spare: float
		if bool(p["store"]) and kind != "serai":
			spare = have
		elif kind == "serai":
			spare = have - float((p["keep"] as Dictionary).get(g, 0.0))
		elif ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g):
			spare = have - float((p["keep"] as Dictionary).get(g, 0.0)) * 0.5
		else:
			continue
		if spare > bq:
			bq = spare
			best = p
	return best


func _claimed_from(pid: String, g: String) -> float:
	return KTownCarry.promised_from(book, pid, g)


func _coming_to(pid: String, g: String) -> float:
	return KTownCarry.coming_into(book, pid, g)


## the loads to move this hour: what each shop, works and the serai keeps and is short of, from where it is held; and
## what the serai and the works hold past their keep, to the stores
func _plan_jobs() -> void:
	KTownCarry.reopen(book)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var keep: Dictionary = p["keep"]
		for g: String in keep.keys():
			var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) + _coming_to(id, g)
			if have >= float(keep[g]) * 0.75:
				continue
			var want: float = minf(float(keep[g]) - have, room_for(id, g) - _coming_to(id, g))
			# as many loads as fill the shelf, each from the place that has most to spare
			while want >= 4.0:
				var src := _source_for(g, id)
				if src.is_empty():
					break
				var avail: float = float((src["stock"] as Dictionary).get(g, 0.0)) - _claimed_from(str(src["id"]), g)
				var q: float = minf(minf(want, avail), JOB_KG)
				if q < 2.0:
					break
				_add_job(str(src["id"]), id, g, q)
				want -= q
	# the surplus out: the serai's imports, a works' make past twice its keep, to the store with room for it
	for id2: String in place_ids:
		var p2: Dictionary = places[id2]
		var kind := str(p2["kind"])
		if kind == "field" or (bool(p2["store"]) and kind != "serai"):
			continue
		for g2: String in (p2["stock"] as Dictionary).keys():
			var lim: float = float((p2["keep"] as Dictionary).get(g2, 0.0)) * (1.0 if kind == "serai" else 2.0)
			var over: float = float((p2["stock"] as Dictionary)[g2]) - lim - _claimed_from(id2, g2)
			if over < 10.0:
				continue
			var dst := _store_for(g2)
			if dst.is_empty() or str(dst["id"]) == id2:
				continue
			_add_job(id2, str(dst["id"]), g2, minf(minf(over, room_for(str(dst["id"]), g2) - _coming_to(str(dst["id"]), g2)), JOB_KG))


func _add_job(from: String, to: String, g: String, kg: float) -> void:
	KTownCarry.want(book, from, to, g, kg)


## a porter takes the nearest unclaimed load (from its own store first)
func _claim_job(c: Dictionary) -> Dictionary:
	var door := func(pid: String) -> Vector2: return places[pid]["door"]
	# the mill's grain and the ovens' flour and wood before any shelf: by the nearest load alone the shops filled to 160 kg
	# each while the mill stood empty, and 174 kg of flour lay unclaimed at the mill at nine (run esper-trace-2)
	var best := KTownCarry.claim(book, c["spot"], door, str(c["work"]), str(c["id"]), {}, {"ok": func(w: Dictionary) -> bool:
		return BREAD_CHAIN.has(str(w["g"])) and str((places[str(w["to"])] as Dictionary)["kind"]) == "works"})
	if best.is_empty():
		best = KTownCarry.claim(book, c["spot"], door, str(c["work"]), str(c["id"]))
	if not best.is_empty():
		c["job"] = best
	return best


func _drop_job(c: Dictionary) -> void:
	KTownCarry.let_go(book, c.get("job", {}))
	c.erase("job")


## at the source's door: the load into the porter's sack -> true when it is on its way to the destination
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
	_assign(c, str(j["to"]), "DELIVER", 3.0)
	return true


## at the destination's door: the sack emptied into its containers, paid for by its till (or the treasury's stores);
## what does not fit goes on to the store with room, or back -> true when it is still carrying
func _deliver(c: Dictionary) -> bool:
	var j: Dictionary = c.get("job", {})
	var dst: Dictionary = places[str(c["place"])]
	var bag: Dictionary = c["bag"]
	var put_kg := 0.0
	for g: String in bag.keys():
		if not j.is_empty() and str(j.get("g", g)) != g:
			continue   # (only the job's load: a packed meal stays in the bag)
		var q: float = _put(dst, g, float(bag[g]))
		if q > 0.0:
			bag[g] = float(bag[g]) - q
			put_kg += q
			var src: Dictionary = places.get(str(j.get("from", "")), {})
			var payer: String = str(dst["till"]) if str(dst["till"]) != "" and not bool(dst["store"]) else TREASURY
			var payee: String = str(src.get("till", "")) if not src.is_empty() and str(src.get("till", "")) != "" and not bool(src.get("store", false)) else TREASURY
			if not j.get("farm", false):
				_pay(payer, payee, q * float(PRICE[g]) * 0.8, "goods in")
		if float(bag[g]) <= 1e-6:
			bag.erase(g)
	metrics["porter_trips"] = int(metrics.get("porter_trips", 0)) + (0 if bool(j.get("farm", false)) else 1)
	metrics["carried_loads"] = int(metrics.get("carried_loads", 0)) + 1
	metrics["carried_kg"] = float(metrics.get("carried_kg", 0.0)) + put_kg
	if not j.is_empty():
		KTownCarry.landed(j, put_kg)
	var load_g: String = str(j.get("g", "")) if not j.is_empty() else (bag.keys()[0] if not bag.is_empty() else "")
	if load_g == "" or float(bag.get(load_g, 0.0)) <= 1e-6:
		_drop_job(c)
		return false
	# the rest: to the store with room for it, else back where it came from
	var g2: String = load_g
	var alt := _store_for(g2)
	if alt.is_empty() or str(alt["id"]) == str(dst["id"]):
		alt = places.get(str(j.get("from", c["work"])), {})
	if alt.is_empty() or str(alt["id"]) == str(dst["id"]) or room_for(str(alt["id"]), g2) < 0.5:
		# nowhere has room: it is left where it is (the place's floor is not a container: the next hand who comes takes it)
		metrics["undelivered_kg"] = float(metrics.get("undelivered_kg", 0.0)) + float(bag[g2])
		_assign(c, str(alt.get("id", dst["id"])) if not alt.is_empty() else str(dst["id"]), "DELIVER", 3.0)
		return true
	_assign(c, str(alt["id"]), "DELIVER", 3.0)
	return true


## home with the shopping: the bag into the household's larder
func _stow(c: Dictionary, hh: Dictionary) -> void:
	if str(hh.get("shopper", "")) == str(c["id"]):
		hh["shopper"] = ""
	var bag: Dictionary = c["bag"]
	# (one sleeping out at the field hut tonight keeps the meals it packed for the night)
	var keep := {}
	if _hut_night(c):
		var left: float = float(_pack_n(c)) * MEAL
		for g0: String in ["bread", "dates", "grain"]:
			var k0: float = minf(float(bag.get(g0, 0.0)), left)
			if k0 > 0.0:
				keep[g0] = k0
				left -= k0
	for g: String in bag.keys():
		var q: float = float(bag[g]) - float(keep.get(g, 0.0))
		if q > 0.0:
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
	bag.clear()
	for g1: String in keep:
		bag[g1] = keep[g1]


## a farmer's shift over: what lies picked in the field's sacks carried to the store that keeps it -> true when carrying
func _carry_crop(c: Dictionary) -> bool:
	var p: Dictionary = places.get(str(c["place"]), {})
	if p.is_empty() or str(p["kind"]) != "field":
		return false
	# at the shift's end, or whenever a basket is picked (BASKET_KG: the crop goes in through the day, not once at dusk)
	if _in_window(_hour_of(clock_min), _work_window(c)) and held(str(p["id"])).x < BASKET_KG:
		return false
	# (a hand sleeping out at the field hut leaves the shift's end sacks for the morning: a basket still goes in)
	if _hut_night(c) and held(str(p["id"])).x < BASKET_KG:
		return false
	for g: String in (p["stock"] as Dictionary).keys():
		if float((p["stock"] as Dictionary)[g]) < 1.0:
			continue
		var dst := _store_for(g)
		if dst.is_empty():
			continue
		var q: float = minf(minf(_carry_room(c), room_for(str(dst["id"]), g)), float((p["stock"] as Dictionary)[g]))
		if q <= 1e-6:
			continue
		# to the sacks at the field's middle first (es_goods.gd field_sacks), then on with the load
		c["job"] = {"id": -1, "from": str(p["id"]), "to": str(dst["id"]), "g": g, "kg": q, "by": str(c["id"]), "farm": true}
		_assign(c, str(p["id"]), "FETCH", 2.0)
		return true
	return false


## the books by the day and the governor's look (each hour): the works' rates from what is used, held and coming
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
	for id: String in place_ids:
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
	# the supply line: what the stores, shops and works hold and what is on its way in someone's hands (not the odd kilos
	# left in a field's sacks below a load: no one fetches those till the shift's end, and counted they ran the gardens at
	# the governor's floor while the stores stood empty)
	var pos := {}
	for id2: String in place_ids:
		if str((places[id2] as Dictionary)["kind"]) == "field":
			continue
		var st: Dictionary = (places[id2] as Dictionary)["stock"]
		for g2: String in st.keys():
			pos[g2] = float(pos.get(g2, 0.0)) + float(st[g2])
	for c_v: Variant in citizens:
		var bag: Dictionary = (c_v as Dictionary)["bag"]
		for g3: String in bag.keys():
			pos[g3] = float(pos.get(g3, 0.0)) + float(bag[g3])
	gov_k = governor.call("look", clock_min, books, recipes, ins, func(g: Variant) -> float: return float(pos.get(g, 0.0)), GOVERN_POLICY)


# ---------------------------------------------------------------- the player at the market (the trade screen)
func _market() -> Dictionary:
	for id: String in place_ids:
		if str((places[id] as Dictionary)["key"]) == "vern_market":
			return places[id]
	return {}


## the market as KTrade's shop: its stock (kg), prices in hundredths of a Talent a kg, what it buys back and its room for
## it, its till
func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty():
		return {}
	var stk: Dictionary = m["stock"]
	var goods: Array = GOODS.duplicate()
	goods.erase("water")
	var ln: Dictionary = KTownMoney.shop_lines(goods, stk, _shop_unit, {"markup": SHOP_MARKUP, "buys": SHOP_BUYS,
		"room": _shop_room, "item": _shop_item})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": str(m["id"]), "name": "Esper's market", "keeper": "the market's traders",
		"till": str(m["till"]), "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": ln["buys"], "room": ln["room"],
		"items": ln["items"]})
	return _shop


## a good's price at the market before its markup, its room for a good it buys back, the item it is carried as
func _shop_unit(g: String) -> float:
	return float(PRICE[g])


func _shop_room(g: String) -> float:
	return room_for(str(_market()["id"]), g)


func _shop_item(g: String) -> String:
	return "esper_" + g


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(PLAYER_STRENGTH)
	return player_inv


## the player's trade as the town's books see it: what was bought left the town's holdings, what was sold came in
func book_player_trade(kind: String, good: String, n: int) -> void:
	KTownMoney.book_trade(_book, kind, good, n)
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1


## the day's end: wages from the treasury (each worker's house a day's pay), the households' purses back into the market
func _end_of_day() -> void:
	# the night: the stores' perishables rot (the households' larders keep theirs)
	if spoil_enabled:
		var stores: Array = []
		for id: String in place_ids:
			stores.append((places[id] as Dictionary)["stock"])
		var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
		for g: Variant in rot:
			_book("spoiled", str(g), float(rot[g]))
	# the shops pay their takings into the treasury beyond a float of 20 (the reeve's market dues and the stores' price);
	# the wages: up to 2.5 a worker, out of what the treasury holds above a reserve of 60, so the town's coin goes round
	# (households -> shops -> treasury -> wages) and never runs out on one side. The Empire pays its lancers, not the town.
	var tills: Array = []
	for id: String in place_ids:
		tills.append(str((places[id] as Dictionary)["till"]))
	var earners: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult" and str(c["role"]) != "lancer":
			earners.append("hh:" + str(c["hh"]))
	# (the reeve keeps a reserve of WAGE_RESERVE: wages are paid out of what the treasury takes above it, so the treasury
	# holds level and the wage follows the town's takings. With a reserve of 60 it paid 2.5 a worker whatever came in:
	# 5957 Talents of wages against 2152 of dues and a trade surplus of 400 in six days, 800 -> 145, run esper-fix-2)
	var pay: float = KTownMoney.day_close(kmoney, tills, TREASURY, earners, {"float": 20.0, "cap": 2.5, "reserve": WAGE_RESERVE})
	if pay >= 0.0:
		metrics["wage"] = pay


func _cit(id: String) -> Dictionary:
	var i: int = int(id.get_slice(".", 2)) if id.begins_with("es.cit.") else -1
	if i >= 0 and i < citizens.size() and str((citizens[i] as Dictionary)["id"]) == id:
		return citizens[i]
	return {}


# ================================================================================================================ caravans
const CARAVAN_KINDS := [
	# (on the registry, 2026-12-21: what Esper cannot make comes in by train: the smiths' iron and charcoal, the
	# tanners' bark, the ovens' wood, paid for from the treasury like any import)
	{"from": "north", "name": "an Izani train from Eidolon", "cargo": {"tools": 18.0, "cloth": 30.0, "tea": 14.0, "timber": 40.0, "iron": 30.0,
		"charcoal": 30.0, "tanbark": 20.0, "fuelwood": 90.0}, "buys": ["dates", "leather", "tallow", "bone", "tools", "cloth", "fodder"]},
	# (the Bowl's grain: by hoe a hand grows a kilo an hour (the registry's grain_field), so Esper's 57 hands on its grain
	# plots feed its larders and not the mill as well; the string brings 300 kg a day up from the Bowl's fields, and the
	# north train no longer buys raw hides, which the tannery now works up: run esper-reg-3). The Bowl's herders' hides
	# come up with it: Esper's own pens fatten a few beasts for the butcher (some 2 kg of hides a day), the tannery works
	# 14, and the Jabal of the Bowl are herders (2026-12-21, the owner: "fix Esper's shortfalls"). The treasury buys of
	# any cargo only what the town will use (_import_want). Fuelwood 210 kg a day between the two: the ovens burn some 140,
	# and at 140 brought the stores ran down to nothing by the tenth day (run esper-14d)
	{"from": "valley", "name": "a Train of Jabal string up from the Bowl", "cargo": {"salt": 60.0, "tea": 10.0, "wool": 50.0, "grain": 200.0,
		"fuelwood": 120.0, "hides": 40.0}, "buys": ["dates", "fodder", "cloth", "meat"]}]


func _track_route(which: String, inward: bool) -> Array:
	var tr: Array = (gmeta.get("tracks", {}) as Dictionary).get(which, [])
	var pts: Array = []
	for i in range(mini(tr.size(), 40)):
		pts.append(Vector2(float((tr[i] as Array)[0]), float((tr[i] as Array)[1])))
	if inward:
		pts.reverse()
	return pts


func _serai() -> Dictionary:
	for id: String in place_ids:
		if str((places[id] as Dictionary)["key"]) == "ds_jabal_caravanserai":
			return places[id]
	return {}


func _spawn_due_caravans(initial: bool) -> void:
	var day: int = int(clock_min / 1440.0)
	for k in range(2):
		var id := "es.caravan.%d.%d" % [day, k]
		var exists := false
		for cv_v: Variant in caravans:
			if str((cv_v as Dictionary)["id"]) == id:
				exists = true
		if exists:
			continue
		var arrive_h: float = 9.0 + 6.0 * _h(day, k, 11) if k == 0 else 15.0 + 3.0 * _h(day, k, 12)
		var t_arr: float = float(day) * 1440.0 + arrive_h * 60.0
		var spec: Dictionary = CARAVAN_KINDS[k]
		var serai := _serai()
		if serai.is_empty():
			return
		var in_route: Array = _track_route(str(spec["from"]), true)
		var town_route := find_route(in_route[-1] if not in_route.is_empty() else serai["door"], serai["door"])
		var route: Array = in_route.duplicate()
		route.append_array(town_route.slice(1))
		var L := 0.0
		for i in range(route.size() - 1):
			L += (route[i] as Vector2).distance_to(route[i + 1])
		var t_start: float = t_arr - L / CAMEL_M_MIN
		if initial and t_start > clock_min + 600.0:
			continue
		var n: int = 8 + int(8.0 * _h(day, k, 13))
		var cv := {"id": id, "name": spec["name"], "from": spec["from"], "camels": n, "drovers": 3 + int(n / 5), "cargo": (spec["cargo"] as Dictionary).duplicate(),
			"cap_kg": float(n) * CAMEL_KG, "cap_m3": float(n) * CAMEL_M3,
			"buys": spec["buys"], "purse0": 300.0 + 200.0 * _h(day, k, 14), "route": route, "route_len": L, "t_start": t_start, "t_arrive": t_arr,
			"t_leave": t_arr + 60.0 * (10.0 + 6.0 * _h(day, k, 15)), "state": "coming", "traded": false}
		# what it brings and its purse come into the town's books as it arrives (imported then), not before
		caravans.append(cv)


func _caravan_pose(cv: Dictionary, k_camel: int, t: float) -> Dictionary:
	## where camel k of a train is at time t (the lead at the head, each behind by CAMEL_GAP along the route)
	var state: String = str(cv["state"])
	var route: Array = cv["route"]
	var L: float = float(cv["route_len"])
	var s: float
	if t < float(cv["t_arrive"]):
		s = (t - float(cv["t_start"])) * CAMEL_M_MIN
	elif t < float(cv["t_leave"]):
		s = L
	else:
		s = L - (t - float(cv["t_leave"])) * CAMEL_M_MIN   # back out the way it came
	var back: bool = t >= float(cv["t_leave"])
	var sk: float = s - float(k_camel) * CAMEL_GAP * (-1.0 if back else 1.0)
	if t >= float(cv["t_arrive"]) and t < float(cv["t_leave"]):
		# couched in the serai's yard and the halt beyond the gate, in rows
		var serai := _serai()
		var halt: Dictionary = places.get("es.halt", serai)
		var hp: Vector2 = halt["centre"]
		var row: int = k_camel / 8
		var col: int = k_camel % 8
		return {"pos": hp + Vector2(-17.5 + col * 5.0, -8.0 + row * 5.6), "yaw": 0.0, "moving": false, "on": true}
	if sk < 0.0 or sk > L:
		return {"on": false}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= sk:
			var p: Vector2 = a.lerp(b, (sk - acc) / maxf(sl, 1e-6))
			var d: Vector2 = (b - a).normalized() * (-1.0 if back else 1.0)
			return {"pos": p, "yaw": atan2(d.x, d.y), "moving": true, "on": true}
		acc += sl
	return {"on": false}


func _tick_caravans() -> void:
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "coming" and clock_min >= float(cv["t_arrive"]):
			cv["state"] = "here"
			metrics["caravan_arrivals"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("imported", g, float((cv["cargo"] as Dictionary)[g]))
			# its purse: an account of the road (not the town's), opened as it comes in
			var ca := "caravan:" + str(cv["id"])
			if not bool(kmoney.call("has", ca)):
				kmoney.call("account", {"id": ca, "owner": str(cv["name"]), "kind": "caravan", "currency": CURRENCY, "settlement": "road", "name": str(cv["name"])})
				kmoney.call("mint", ca, int(round(float(cv["purse0"]) * KMoney.MINOR)), "a train's purse")
			_trade(cv)
		elif str(cv["state"]) == "here" and not bool(cv.get("grouped", false)) and band_about():
			# the band is about: the train waits for the next group departure (06:30 or 16:30) and goes out under 4 lancers
			cv["grouped"] = true
			var tl: float = float(cv["t_leave"])
			var day0: float = floor(tl / 1440.0) * 1440.0
			var slots: Array = [day0 + 390.0, day0 + 990.0, day0 + 1440.0 + 390.0]
			for s_v: Variant in slots:
				if float(s_v) >= tl:
					cv["t_leave"] = float(s_v)
					break
			var picked := 0
			for c_v: Variant in citizens:
				var c: Dictionary = c_v
				if picked >= 4:
					break
				if str(c["role"]) == "lancer" and float(c.get("away_until", -1.0)) < float(cv["t_leave"]):
					c["away_from"] = float(cv["t_leave"])
					c["away_until"] = float(cv["t_leave"]) + 180.0
					picked += 1
			cv["escort"] = picked
			metrics["escorted_trains"] = int(metrics.get("escorted_trains", 0)) + 1
		elif str(cv["state"]) == "here" and clock_min >= float(cv["t_leave"]):
			cv["state"] = "gone"
			metrics["caravan_departures"] += 1
			for g: String in (cv["cargo"] as Dictionary).keys():
				_book("exported", g, float((cv["cargo"] as Dictionary)[g]))
			cv["cargo"] = {}
			var ca2 := "caravan:" + str(cv["id"])
			kmoney.call("burn", ca2, int(kmoney.call("balance", ca2)), "a train gone")
	# the trains that have left and are off the route are dropped (their books are closed above)
	var keep: Array = []
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		if str(cv["state"]) == "gone" and clock_min > float(cv["t_leave"]) + float(cv["route_len"]) / CAMEL_M_MIN + 30.0:
			continue
		keep.append(cv)
	caravans = keep


## at the serai: the train sells its cargo into the serai's store (paid by the treasury), buys what it came for, rents beds and
## fodder; every unit and coin moved between two books, so the ledger closes
## what the treasury buys of a good from a train (2026-12-21, the owner: "the town should pay its way"): up to
## IMPORT_DAYS of what the town used of it a day (the books' rate: the works and the meals) or the shelves' and works'
## keeps, whichever is more, less what its stores, shops, works and serai hold (not the larders nor a field's sacks: the
## larders' grain is the households' and never reaches the mill; counted, the treasury left the trains' grain on the
## camels and the mill stood short, 470 kg of bread in six days, run esper-fix-3). Two days, not three: at three the
## stores stood at 2194 kg of grain, run esper-fix-2. And only what the town does not make itself: its fields made
## 2434 kg of grain against 2435 used while the treasury bought 1200 more, run esper-trace-1
const IMPORT_DAYS := 2.0
func _import_want(g: String) -> float:
	var use := 0.0
	if books != null:
		var rt: Dictionary = books.call("rate", g, clock_min, ["used", "made"])
		use = maxf(0.0, float(rt.get("used", 0.0)) - float(rt.get("made", 0.0)))
	var floor_kg := 0.0
	var pos := 0.0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) in ["field", "house", "tent"]:
			continue
		pos += float((p["stock"] as Dictionary).get(g, 0.0))
		if str(p["kind"]) != "serai":
			floor_kg += float((p["keep"] as Dictionary).get(g, 0.0))
	var want: float = maxf(floor_kg, IMPORT_DAYS * use) - pos
	var cap: Dictionary = _policy_room()   # (nor past the cap its own makers stop at)
	if cap.has(g):
		want = minf(want, float(cap[g]))
	return maxf(0.0, want)


func _trade(cv: Dictionary) -> void:
	## at the serai: the train sells its cargo into the serai's bins as far as they have room (paid by the treasury; the
	## rest stays on the camels), buys what it came for from what the serai holds (the porters bring it there), rents
	## beds and fodder; every kilo and coin moved between two books, so the ledger closes
	var serai := _serai()
	var acct := "caravan:" + str(cv["id"])
	for g: String in (cv["cargo"] as Dictionary).keys():
		var q: float = minf(float((cv["cargo"] as Dictionary)[g]), room_for(str(serai["id"]), g))
		q = minf(q, _bal(TREASURY) / maxf(float(PRICE[g]) * 0.85, 0.01))
		q = minf(q, _import_want(g))   # (only what the town will use: the rest stays on the camels and goes on)
		if q <= 1e-6:
			continue
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q
		_put(serai, g, q)
		_pay(TREASURY, acct, q * float(PRICE[g]) * 0.85, "caravan goods")
	for g: String in (cv["buys"] as Array):
		var avail: float = float((serai["stock"] as Dictionary).get(g, 0.0))
		var q2: float = minf(avail, _bal(acct) / maxf(float(PRICE[g]) * 1.1, 0.01) * 0.4)
		q2 = minf(q2, _caravan_room(cv, g))
		if q2 <= 1e-6:
			continue
		var got: float = _take(serai, g, q2)
		(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary).get(g, 0.0)) + got
		_pay(acct, TREASURY, got * float(PRICE[g]) * 1.1, "caravan buys")
	var rent: float = 0.4 * float(cv["drovers"]) + 0.05 * float(cv["camels"])
	_pay(acct, str(serai["till"]) if str(serai["till"]) != "" else TREASURY, rent, "beds and fodder")
	cv["traded"] = true
	metrics["caravan_trades"] += 1


# ================================================================================================================ the raids (E4)
## The Bani Qaht (BOWL_TUNE.raiders, baked into esper-laid.json with BF-05's appetite and shares from core/simulation).
## A raid is one record with every time fixed when it is made (deterministic from the clock and the hash):
##   t_ride      the riders leave the camp in the hills, 12 km NE, in a loose file two abreast
##   t_spot      the watch on the rise sees their dust 3.5 km out: the bell. Everyone outside runs for the gates and every
##               non-combatant shelters indoors; the militia mans the wall nearest the target; the lancers sally
##   t_shut      the gates shut, once the last of the field hands is in
##   t_dismount  the riders couch their camels 260 m short and go in on foot
##   t_contact   they reach the target: the outcome is the defence there against the band (R2's four):
##               broken  (defence >= 1.6x): the band loses a quarter of its riders; the Empire's bounty to the treasury
##               passed  (1.0-1.6x): they see the town ready and turn at the camels; nothing taken
##               tolled  (0.6-1.0x): they take the heaps of one plot (or a train's tollShare) and go
##               mauled  (< 0.6x): every heap of the target plots (or a train's maulShare) and 2-3 plots burnt
##   t_end       they are gone from the target; the all-clear 20 minutes later opens the gates (a raid fought for real, before
##               the player's eyes, ends with its fight: these wait for it, _hold_raid)
## What they take is booked as `stolen`, in the wants' order (water, grain, salt, dates: BF-05's); a train still on the road
## is outside the town's books, so its loss is the train's (logged, not booked).
static var RIDE_M_MIN: float = 7.5 / KGamePace.game_min_per_s()   # the band at a canter
static var RUN_M_MIN: float = float(KGamePace.RUN.get("base", 4.4)) / KGamePace.game_min_per_s()   # the run (KGamePace's)
const SPOT_M := 3500.0
const DISMOUNT_M := 260.0
const ALL_CLEAR_MIN := 20.0
const RAIDER_GAP := 7.0
const RAIDER_SIDE := 5.0

var band := {}
var raid := {}
signal hero_recruited(ci: int)       # the player said yes to a hero's ask (Rigo: to help hold the fields; Kamal: to ride with the band); the host makes the party
signal body_made(fallen: Node3D, body: Node3D)   # es_fight left one who fell as a body (es_dead.gd): the host's search follows it
signal raid_struck(raid: Dictionary)  # a raid's outcome is fixed and its take counted (the host pays Kamal's cut)
var rigo_joined := false
var kamal_joined := false
var sided := ""                      # whose side the player has fought on: "town" (with Rigo) or "raiders" (with Kamal); each hero is cold to the other side's man
const KAMAL_I := 100000              # the talk index of the band's chief (no citizen of the town: talk_index_for, get_talk_actions)
var cut_shares := 1.5                # the player's cut: a rider's share and a half of what the band takes
var fight_side := "town"             # whose side the player's party fights a raid on (es_fight party_side)
var raid_camp := Vector2.ZERO        # the band's raiding camp, in the broken ground 1.1 km out toward their hills: Kamal, a few men, the camels
var raids: Array = []
var alarm := false
var gates_open := true
var _planned_days := {}


func _setup_band() -> void:
	var R: Array = laid.get("raiders", [])
	if R.is_empty():
		return
	band = (R[0] as Dictionary).duplicate(true)
	band["riders_now"] = int(band["riders"])
	band["camp_v"] = Vector2(float((band["camp"] as Dictionary)["x"]), float((band["camp"] as Dictionary)["z"]))
	band["next_ok_day"] = -1
	band["last_raid_min"] = -1e9
	band["killed"] = 0
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	raid_camp = cen + ((band["camp_v"] as Vector2) - cen).normalized() * 1100.0
	_add_place("es.raid.target", {"kind": "raid", "acts": [], "hours": [0, 24], "outdoor": true})
	_add_place("es.raid.wall", {"kind": "raid", "acts": [], "hours": [0, 24], "outdoor": true})


## the band's day: whether it rides today (hash against pDay, never inside the cooldown), when and at what
func _plan_raid_day(day: int) -> void:
	if band.is_empty() or _planned_days.has(day) or not raid.is_empty():
		return
	_planned_days[day] = true
	if day < int(band["next_ok_day"]) or not raid_day(day):
		return
	var dawn: bool = _h(day, 403) < 0.6
	var hr: float = 5.0 + 1.6 * _h(day, 402) if dawn else 17.2 + 1.4 * _h(day, 404)
	var want_train: bool = _h(day, 405) < float((band["targets"] as Dictionary).get("train", 0.4))
	var t_contact: float = float(day) * 1440.0 + hr * 60.0
	if t_contact < clock_min + 60.0:
		return
	make_raid("train" if want_train else "fields", t_contact)


func raid_day(day: int) -> bool:
	return not band.is_empty() and _h(day, 401) < float(band["pDay"])


## the band's calendar over n days from d0 as the cooldown lets it ride (each raid taken as not broken): the days it rides
func raid_calendar(d0: int, n: int) -> Array:
	var out: Array = []
	var next_ok := -1
	for d in range(d0, d0 + n):
		if d >= next_ok and raid_day(d):
			out.append(d)
			next_ok = d + int(band["cooldownDays"])
	return out


## a raid, now or later (the test forces one); returns the record
func make_raid(target: String, t_contact: float, from_v: Vector2 = Vector2.INF) -> Dictionary:
	if band.is_empty() or not raid.is_empty():
		return {}
	# (they ride from the hills, or from the raiding camp when it is Kamal's ride with the player)
	var camp: Vector2 = band["camp_v"] if not from_v.is_finite() else from_v
	var r := {"id": "es.raid.%d" % raids.size(), "band": band["id"], "target": target, "t_contact": t_contact, "plots": [], "cv": "",
		"riders": int(band["riders_now"]), "state": "planned", "take": {}, "burnt": [], "outcome": "", "outside_at_shut": -1, "booked": false}
	var tp := Vector2.ZERO
	if target == "train":
		for cv_v: Variant in caravans:
			var cv: Dictionary = cv_v
			if str(cv["from"]) != "north":
				continue
			var po := _caravan_pose(cv, 0, t_contact)
			if bool(po.get("on", false)) and not inside_wall(po["pos"]) and (po["pos"] as Vector2).length() > 900.0 and t_contact < float(cv["t_arrive"]):
				r["cv"] = cv["id"]
				tp = po["pos"]
				break
		if str(r["cv"]) == "":
			r["target"] = "fields"
	if str(r["target"]) == "fields":
		# the plots nearest the camp that still stand: 3-5 of them (the outer gardens on the raiders' side)
		var cand: Array = []
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if str(p["kind"]) == "field" and not bool(p.get("burnt", false)):
				cand.append([(p["centre"] as Vector2).distance_to(camp), id])
		cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var n: int = 3 + int(2.0 * _h(raids.size(), 406))
		for i in range(mini(n, cand.size())):
			(r["plots"] as Array).append(cand[i][1])
			tp += (places[cand[i][1]] as Dictionary)["centre"]
		tp /= maxf(1.0, float((r["plots"] as Array).size()))
	r["target_pt"] = tp
	r["from_v"] = camp
	var dist: float = camp.distance_to(tp)
	var dsm: Vector2 = tp + (camp - tp).normalized() * DISMOUNT_M
	r["dismount_pt"] = dsm
	r["t_dismount"] = t_contact - DISMOUNT_M / RUN_M_MIN
	r["t_ride"] = float(r["t_dismount"]) - (dist - DISMOUNT_M) / RIDE_M_MIN
	r["t_spot"] = maxf(float(r["t_ride"]), float(r["t_dismount"]) - (SPOT_M - DISMOUNT_M) / RIDE_M_MIN)
	r["t_shut"] = float(r["t_spot"]) + 3.0
	r["t_end"] = t_contact + 20.0
	r["t_clear"] = float(r["t_end"]) + ALL_CLEAR_MIN
	r["t_gone"] = float(r["t_end"]) + DISMOUNT_M / RUN_M_MIN + (dist - DISMOUNT_M) / RIDE_M_MIN
	# the places the town's answer goes to: the target (the lancers' line, 30 m town-side of it) and the wall nearest it
	var tgt: Dictionary = places["es.raid.target"]
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	var line: Vector2 = tp + (cen - tp).normalized() * 30.0
	tgt["door"] = line
	tgt["centre"] = line
	tgt["look"] = tp
	tgt["spots"] = []
	tgt["taken"] = {}
	var side := (tp - cen).normalized().orthogonal()
	for k in range(24):
		(tgt["spots"] as Array).append(line + side * (float(k) - 11.5) * 2.4 + (tp - cen).normalized() * (0.0 if k % 2 == 0 else 3.0))
	var wl: Dictionary = places["es.raid.wall"]
	wl["spots"] = []
	wl["taken"] = {}
	var wp: Vector2 = _nearest_on_wall(tp)
	var inward: Vector2 = (cen - wp).normalized()
	wl["door"] = wp + inward * 3.0
	wl["centre"] = wl["door"]
	wl["look"] = tp
	var along := inward.orthogonal()
	for k in range(24):
		(wl["spots"] as Array).append(wp + inward * 2.4 + along * (float(k) - 11.5) * 2.2)
	raid = r
	raids.append(r)
	return r


func _nearest_on_wall(p: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var bd := 1e18
	for w_v: Variant in (laid.get("wall", []) as Array):
		var w: Dictionary = w_v
		var a := Vector2(float((w["a"] as Array)[0]), float((w["a"] as Array)[1]))
		var b := Vector2(float((w["b"] as Array)[0]), float((w["b"] as Array)[1]))
		var q := Geometry2D.get_closest_point_to_segment(p, a, b)
		if q.distance_squared_to(p) < bd:
			bd = q.distance_squared_to(p)
			best = q
	return best


func _combatant(c: Dictionary) -> bool:
	return str(c["role"]) in ["lancer", "militia"] and not bool(c.get("dead", false))


## a citizen's task while the bell is up (true when handled)
func _raid_task(c: Dictionary) -> bool:
	if not alarm or raid.is_empty() or bool(c.get("dead", false)):
		return false
	var until: float = float(raid["t_clear"]) - clock_min
	if until <= 0.0:
		return false
	var role: String = str(c["role"])
	var away: bool = clock_min >= float(c.get("away_from", 1e18)) and clock_min < float(c.get("away_until", -1.0))
	if role == "lancer" and away:
		return false   # out with a train's escort
	if role == "lancer":
		# the lancers form a line town-side of the target; the off-watch turn out 9 minutes behind
		var on_watch: bool = str(c["place"]) == str(c["work"]) and str(c["act"]) == "WORK"
		if not on_watch and not c.has("muster_at"):
			c["muster_at"] = clock_min + 9.0
		if clock_min < float(c.get("muster_at", clock_min)):
			_assign(c, str(c["home"]), "MUSTER", float(c["muster_at"]) - clock_min)
			return true
		_assign(c, "es.raid.target", "SALLY", maxf(1.0, float(raid["t_end"]) + 8.0 - clock_min), RUN_M_MIN)
		return true
	if role == "militia":
		_assign(c, "es.raid.wall", "DEFEND", until, RUN_M_MIN)
		return true
	_assign(c, str(c["home"]), "SHELTER", until, RUN_M_MIN if not inside_wall(citizen_pos(c)["pos"]) else WALK_M_MIN)
	return true


func _sound_bell() -> void:
	alarm = true
	raid["state"] = "alarm"
	metrics["bells"] = int(metrics.get("bells", 0)) + 1
	var last_in := float(raid["t_spot"]) + 3.0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		c.erase("muster_at")
		var was_out: bool = not inside_wall(citizen_pos(c)["pos"])
		_raid_task(c)
		if was_out and not _combatant(c):
			last_in = maxf(last_in, _time_inside(c))
	# the gates shut once the last field hand is through (never before the bell plus 3 minutes)
	raid["t_shut"] = last_in + 0.5


## when a citizen running in first stands inside the wall on its path
func _time_inside(c: Dictionary) -> float:
	var path: Array = c["path"]
	var acc := 0.0
	for i in range(path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var sl: float = a.distance_to(b)
		var n: int = maxi(1, int(ceil(sl / 2.0)))
		for k in range(1, n + 1):
			var q: Vector2 = a.lerp(b, float(k) / n)
			if inside_wall(q):
				return float(c["t0"]) + (acc + sl * float(k) / n) / float(c.get("speed", WALK_M_MIN))
		acc += sl
	return float(c["t1"])


func _set_gates(open: bool) -> void:
	gates_open = open
	if town != null and town.has_method("open_gates"):
		town.call("open_gates", open)


## the defence at the target when the riders come in
func _defence() -> Dictionary:
	var tp: Vector2 = raid["target_pt"]
	var lancers := 0
	var militia := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SALLY" and clock_min >= float(c["t1"]) - 4.0:
			lancers += 1
		elif str(c["act"]) == "DEFEND" and clock_min >= float(c["t1"]):
			militia += 1
	var wall_d: float = _nearest_on_wall(tp).distance_to(tp)
	var escort := 0
	if str(raid["cv"]) != "":
		for cv_v: Variant in caravans:
			if str((cv_v as Dictionary)["id"]) == str(raid["cv"]):
				escort = int((cv_v as Dictionary).get("escort", 0))
	var on_target: float = 1.0 if tp.distance_to(Vector2.ZERO) < 1500.0 else 0.0
	var d: float = 2.0 * float(lancers) * on_target + 0.8 * float(militia) * (1.0 if wall_d < 250.0 else 0.0) + 2.0 * float(escort)
	var a: float = float(raid["riders"]) * float(band.get("strength", 5)) / 5.0
	return {"lancers": lancers, "militia": militia, "escort": escort, "defence": d, "attack": a}


func _strike() -> void:
	var dv := _defence()
	var ratio: float = float(dv["defence"]) / maxf(1.0, float(dv["attack"])) * (0.75 + 0.5 * _h(raids.size(), 407))
	var outcome := "mauled"
	if ratio >= 1.6:
		outcome = "broken"
	elif ratio >= 1.0:
		outcome = "passed"
	elif ratio >= 0.6:
		outcome = "tolled"
	if raid.has("force_outcome"):
		outcome = str(raid["force_outcome"])
	raid["outcome"] = outcome
	raid["defence"] = dv
	raid["ratio"] = ratio
	var wants: Array = band.get("wants", ["water", "grain", "salt", "dates"])
	var take: Dictionary = raid["take"]
	if outcome == "tolled" or outcome == "mauled":
		if str(raid["target"]) == "fields":
			var plots: Array = raid["plots"]
			var from_plots: Array = plots if outcome == "mauled" else plots.slice(0, 1)
			for fid: Variant in from_plots:
				var st: Dictionary = (places[str(fid)] as Dictionary)["stock"]
				for g: String in wants:
					var q: float = float(st.get(g, 0.0))
					if q > 0.0:
						st[g] = 0.0
						take[g] = float(take.get(g, 0.0)) + q
						_book("stolen", g, q)
			if outcome == "mauled":
				var nb: int = 2 + int(2.0 * _h(raids.size(), 408))
				for i in range(mini(nb, plots.size())):
					var fid2: String = str(plots[i])
					if town != null and town.has_method("burn_plot"):
						town.call("burn_plot", fid2)
					(places[fid2] as Dictionary)["burnt"] = true
					(raid["burnt"] as Array).append(fid2)
		else:
			for cv_v: Variant in caravans:
				var cv: Dictionary = cv_v
				if str(cv["id"]) != str(raid["cv"]):
					continue
				var share: float = float(band.get("maulShare", 0.32)) if outcome == "mauled" else float(band.get("tollShare", 0.12))
				for g: String in (cv["cargo"] as Dictionary).keys():
					var q2: float = float((cv["cargo"] as Dictionary)[g]) * share
					(cv["cargo"] as Dictionary)[g] = float((cv["cargo"] as Dictionary)[g]) - q2
					take[g] = float(take.get(g, 0.0)) + q2
					if str(cv["state"]) == "here":
						_book("stolen", g, q2)
				raid["train_loss_off_books"] = str(cv["state"]) != "here"
	elif outcome == "broken":
		# (a raid fought for real brings its own count of the fallen)
		var killed: int = maxi(1, int(raid["live_killed"])) if raid.has("live_killed") else maxi(1, int(round(float(raid["riders"]) * (0.18 + 0.14 * _h(raids.size(), 409)))))
		band["riders_now"] = maxi(6, int(band["riders_now"]) - killed)
		band["killed"] = int(band["killed"]) + killed
		var bounty: float = float(killed) * float(band.get("bounty", 12))
		kmoney.call("mint", TREASURY, int(round(bounty * KMoney.MINOR)), "the Empire's bounty")
		money["treasury"] = _bal(TREASURY)
		raid["killed"] = killed
		raid["bounty"] = bounty
		# (a raid rolled out of sight leaves its dead where they fell, short of the target: es_dead.gd draws them when
		# someone comes near, and the town sees to them; a raid fought for real gave its fallen as bodies already)
		if dead_layer != null and not raid.has("live"):
			var tp0: Vector2 = raid["target_pt"]
			var away: Vector2 = ((raid.get("from_v", band["camp_v"]) as Vector2) - tp0).normalized()
			for k in range(killed):
				var at: Vector2 = tp0 + away * (8.0 + 14.0 * _h(raids.size(), 410 + k)) + away.orthogonal() * (float(k) - float(killed) * 0.5) * 3.1
				dead_layer.call("unseen", "A rider of %s" % str(band.get("name", "the band")), "enemy", at, "%s.rider.%d" % [raid["id"], k])
	if outcome == "passed":
		raid["t_end"] = float(raid["t_dismount"]) + 1.0
		raid["t_clear"] = float(raid["t_end"]) + ALL_CLEAR_MIN
	metrics["raids_" + outcome] = int(metrics.get("raids_" + outcome, 0)) + 1
	raid_struck.emit(raid)


func _tick_raid() -> void:
	if band.is_empty():
		return
	if raid.is_empty():
		return
	var st: String = str(raid["state"])
	if st == "planned" and clock_min >= float(raid["t_spot"]):
		_sound_bell()
		st = "alarm"
	if st == "alarm" and gates_open and clock_min >= float(raid["t_shut"]):
		_set_gates(false)
		var outside := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if not _combatant(c) and not inside_wall(citizen_pos(c)["pos"]):
				outside += 1
		raid["outside_at_shut"] = outside
	if st == "alarm" and clock_min >= float(raid["t_contact"]) - (DISMOUNT_M / RUN_M_MIN):
		if _fight_ready():
			# the player is there: the lancers and the raiders fight it out (es_fight.gd), and fight_result strikes
			raid["state"] = "fight"
			st = "fight"
		else:
			_strike()
			raid["state"] = "contact"
			st = "contact"
	if st == "fight" and _frames_live() and fight != null and bool(fight.get("active")):
		_hold_raid()
	elif st == "fight" and (not _frames_live() or clock_min >= float(raid["t_end"])):
		# nobody is watching any more (the frames stopped), or it was never joined
		fight_abort()
		st = "contact"
	if st == "contact" and clock_min >= float(raid["t_clear"]):
		raid["state"] = "over"
		alarm = false
		_set_gates(true)
		var day: int = int(float(raid["t_contact"]) / 1440.0)
		band["next_ok_day"] = day + int(band["cooldownDays"]) * (2 if str(raid["outcome"]) == "broken" else 1)
		band["last_raid_min"] = float(raid["t_contact"])
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			c.erase("muster_at")
			if str(c["act"]) in ["SHELTER", "DEFEND", "SALLY", "MUSTER"]:
				_choose_task(c)
	if str(raid["state"]) == "over" and clock_min >= float(raid["t_gone"]):
		raid = {}


## while a raid is fought for real it is not over: its end, and the all-clear and the way home after it, are kept ahead of
## the clock till the fight ends by itself (es_fight.gd: one side beaten, or its own time limit) and fight_result sets them
## anew. Everybody's tasks go by these: the raiders stay at the target, the lancers out, the town indoors
const HOLD_MIN := 1.0            # sim minutes ahead
func _hold_raid() -> void:
	var by: float = clock_min + HOLD_MIN - float(raid["t_end"])
	if by > 0.0:
		for k: String in ["t_end", "t_clear", "t_gone"]:
			raid[k] = float(raid[k]) + by


func _frames_live() -> bool:
	return _in_frame


func _fight_ready() -> bool:
	# (a raid whose outcome was fixed beforehand, for a demo or a test, is not fought)
	if not live_fights or crowd == null or not _frames_live() or raid.has("force_outcome"):
		return false
	if fight == null:
		fight = EsFight.new(self)
		fight.set("party", fight_party)
		fight.set("party_side", fight_side)
		crowd.get_parent().add_child(fight)
	return bool(fight.call("ready_for", raid))


## a raid fought for real is over: its outcome (broken, tolled or mauled), the raiders who fell, the lancers who fell.
## The sim strikes as it would have on a roll, and the raiders are away at once
func fight_result(outcome: String, killed: int, lancers_down: int = 0) -> void:
	if raid.is_empty() or str(raid["state"]) != "fight":
		return
	raid["force_outcome"] = outcome
	raid["live"] = true
	raid["live_killed"] = killed
	raid["lancers_down"] = lancers_down
	_strike()
	raid["state"] = "contact"
	raid["t_end"] = clock_min + 0.35
	raid["t_clear"] = float(raid["t_end"]) + ALL_CLEAR_MIN
	var dist: float = (raid.get("from_v", band["camp_v"]) as Vector2).distance_to(raid["target_pt"] as Vector2)
	raid["t_gone"] = float(raid["t_end"]) + DISMOUNT_M / RUN_M_MIN + (dist - DISMOUNT_M) / RIDE_M_MIN
	metrics["raids_fought"] = int(metrics.get("raids_fought", 0)) + 1


## a raid that was to be fought for real is settled without that: nobody is watching any more, or the two sides never met.
## The fight lets go of everyone; one in which somebody has fallen is called as it stands (fight_result), else the raid is
## rolled after all
func fight_abort() -> void:
	if raid.is_empty() or str(raid["state"]) != "fight":
		return
	if fight != null and bool(fight.call("give_up")):
		return
	_strike()
	raid["state"] = "contact"


## one wounded in a fight that was given up: brought in, and at home till the all-clear
func bring_in(c: Dictionary) -> void:
	_assign(c, str(c["home"]), "SHELTER", maxf(1.0, float(raid["t_clear"]) - clock_min))
	_arrive_now(c)


## what the clock may run at now (sim seconds a real second): real time while a raid is being fought, else INF
func clock_cap() -> float:
	return float(fight.call("clock_cap")) if fight != null else INF


## the band is "about" for six days after a raid: the trains wait to leave together under an escort of lancers
func band_about() -> bool:
	return not band.is_empty() and clock_min - float(band["last_raid_min"]) < 6.0 * 1440.0


## the riders: in file on their camels, then on foot from the camels to the target and back (mounted: true for the camels)
func raider_actors() -> Array:
	var out: Array = []
	if raid.is_empty():
		return out
	var t := clock_min
	var camp: Vector2 = raid.get("from_v", band["camp_v"])
	var dsm: Vector2 = raid["dismount_pt"]
	var tp: Vector2 = raid["target_pt"]
	var n: int = int(raid["riders"])
	var passed: bool = str(raid["outcome"]) == "passed"
	var t_back: float = float(raid["t_end"]) + DISMOUNT_M / RUN_M_MIN   # mounted again, riding off
	var dir_in: Vector2 = (dsm - camp).normalized()
	var side: Vector2 = dir_in.orthogonal()
	var fell: Dictionary = raid.get("down", {})
	for k in range(n):
		if fell.has(k):
			continue                              # (he lies where the fight left him: es_fight.gd)
		var back: float = float(k / 2) * RAIDER_GAP
		var lat: float = (float(k % 2) - 0.5) * RAIDER_SIDE
		var e := {"id": "%s.rider.%d" % [raid["id"], k], "group": "raider"}
		if t < float(raid["t_ride"]):
			continue
		elif t < float(raid["t_dismount"]):
			var s: float = (t - float(raid["t_ride"])) * RIDE_M_MIN - back
			var Lr: float = camp.distance_to(dsm)
			if s < 0.0:
				continue
			e["pos"] = camp + dir_in * minf(s, Lr) + side * lat
			e["yaw"] = atan2(dir_in.x, dir_in.y)
			e["moving"] = s < Lr
			e["mounted"] = true
		elif not passed and t < t_back:
			# on foot: the camels couched at the dismount point, the men running in, looting, running back
			var couch: Vector2 = dsm + side * lat * 1.2 - dir_in * back * 0.8
			out.append({"id": e["id"] + ".camel", "group": "camel", "pos": couch, "yaw": atan2(dir_in.x, dir_in.y), "moving": false, "mounted": true, "couched": true})
			var spot: Vector2 = tp + side * (float(k) - float(n) * 0.5) * 2.2 + dir_in * float(k % 3) * 2.0
			var t_run: float = DISMOUNT_M / RUN_M_MIN
			if t < float(raid["t_contact"]):
				var f: float = clampf((t - float(raid["t_dismount"])) / t_run, 0.0, 1.0)
				e["pos"] = couch.lerp(spot, f)
				e["yaw"] = atan2(dir_in.x, dir_in.y)
				e["moving"] = true
			elif t < float(raid["t_end"]):
				e["pos"] = spot
				e["yaw"] = atan2(-dir_in.x, -dir_in.y) if str(raid["outcome"]) == "broken" else float(k) * 0.9
				e["moving"] = str(raid["outcome"]) == "broken"
			else:
				var f2: float = clampf((t - float(raid["t_end"])) / t_run, 0.0, 1.0)
				e["pos"] = spot.lerp(couch, f2)
				e["yaw"] = atan2(-dir_in.x, -dir_in.y)
				e["moving"] = true
			e["mounted"] = false
		else:
			var t0: float = float(raid["t_dismount"]) if passed else t_back
			var s2: float = (t - t0) * RIDE_M_MIN - back
			var Lr2: float = camp.distance_to(dsm)
			if s2 > Lr2:
				continue
			e["pos"] = dsm + (-dir_in) * maxf(0.0, s2) + side * lat
			e["yaw"] = atan2(-dir_in.x, -dir_in.y)
			e["moving"] = true
			e["mounted"] = true
		out.append(e)
	return out


func raid_report() -> Dictionary:
	var log: Array = []
	for r_v: Variant in raids:
		var r: Dictionary = r_v
		log.append({"id": r["id"], "target": r["target"], "outcome": r["outcome"], "take": r["take"], "burnt": r["burnt"], "killed": r.get("killed", 0),
			"bounty": r.get("bounty", 0.0), "outside_at_shut": r["outside_at_shut"], "defence": r.get("defence", {}), "day": int(float(r["t_contact"]) / 1440.0)})
	return {"band": band.get("name", ""), "riders": band.get("riders_now", 0), "killed": band.get("killed", 0), "raids": log, "alarm": alarm, "gates_open": gates_open}


# ================================================================================================================ heat
## Every citizen carries a body heat (-1 cold .. +1 hot, es_climate.gd), moved each slice by the felt temperature of where
## they are (their exposure). At 0.6 they go to cool off (or warm up) as their next task; at 0.75 they break off what they
## are doing. Where to: the nearest open place that is actually inside the comfort band now (a loggia's shade is no help at
## a dead-heat 15:00, the tanks and a mudbrick room are), else the least bad one.
const HEAT_SEEK := 0.6
const HEAT_BREAK := 0.75
const EXPOSURES := ["sun", "shade", "water", "indoors", "home", "hearth"]
const KIND_EXPOSURE := {"shop": "indoors", "works": "indoors", "store": "indoors", "market": "sun", "square": "sun", "pens": "sun",
	"halt": "sun", "raid": "sun", "shade": "shade", "sablah": "indoors", "well": "water", "bath": "water", "serai": "hearth", "tavern": "hearth"}


func exposure_of(c: Dictionary) -> String:
	if clock_min < float(c.get("t1", 0.0)):
		if float(climate.sun_k(_hour_of(clock_min))) <= 0.05:
			return "shade"
		# on the way: the lanes inside the wall run between high walls and under the houses' bridges (shade); the field
		# banks outside are open sun. At the drawn pace a walk is long enough for this to matter
		return "shade" if inside_wall(citizen_pos(c)["pos"]) else "sun"
	var p: Dictionary = places.get(str(c["place"]), {})
	var kind: String = str(p.get("kind", "house"))
	if str(c["place"]) == str(c["home"]) or kind == "hut":
		return "home"   # (the field hut: a bayt round its hearth, as a home round its brazier)
	if kind == "field":
		# under the date palms is shade; lucerne, grain and a burnt plot are open sun
		var crop_dates: bool = ((p.get("recipe", {}) as Dictionary).get("out", {}) as Dictionary).has("dates")
		# a hand resting, eating or cooling off sits under the palms on the field's bank (the oasis plants its plots
		# among palms); at work in lucerne or grain she is in the open
		var sitting: bool = str(c["act"]) in ["REST", "EAT", "DRINK", "COOL_OFF", "SOCIALIZE"]
		return "shade" if (crop_dates or sitting) and not bool(p.get("burnt", false)) else "sun"
	if kind == "guard":
		return "sun" if bool(p.get("outdoor", false)) else "indoors"
	if kind == "house" or kind == "tent" or kind == "hut":
		return "indoors"
	return str(KIND_EXPOSURE.get(kind, "sun" if bool(p.get("outdoor", false)) else "indoors"))


## a place's exposure as one standing there feels it (exposure_of's rules, for a place)
func _place_exposure(id: String) -> String:
	var p: Dictionary = places.get(id, {})
	var kind: String = str(p.get("kind", "house"))
	if kind == "field":
		return "shade" if not bool(p.get("burnt", false)) else "sun"   # (to sit: under the plot's palms, exposure_of)
	if kind == "guard":
		return "sun" if bool(p.get("outdoor", false)) else "indoors"
	if kind == "house" or kind == "tent" or kind == "hut":   # (the field hut: a bayt with its hearth)
		return "indoors"
	return str(KIND_EXPOSURE.get(kind, "sun" if bool(p.get("outdoor", false)) else "indoors"))


func _refresh_felt() -> void:
	var day: float = clock_min / 1440.0
	var hr: float = _hour_of(clock_min)
	for e: String in EXPOSURES:
		_felt[e] = float(climate.felt_c(day, hr, e))
	_felt["air"] = float(climate.air_c(day, hr))


func _tick_heat(dtm: float) -> void:
	if climate == null:
		return
	_refresh_felt()
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var e: String = exposure_of(c)
		c["exposure"] = e
		var h0: float = float(c["heat"])
		var h: float = float(climate.step_heat(h0, float(_felt[e]), dtm))
		c["heat"] = h
		if alarm or str(c["act"]) in ["COOL_OFF", "WARM_UP", "SLEEP", "ESCORT"]:
			continue
		# on the way in the open sun: she turns for shade at the walker's line, not when she is already overcome
		if e == "sun" and clock_min < float(c["t1"]) and h >= WALK_COOL_H and h0 < WALK_COOL_H and _hot_sun():
			_choose_task(c)
			continue
		if e in ["sun", "shade"] and clock_min >= float(c["t1"]) and ((str(c["act"]) == "WORK" and e == "sun" and _siesta(c) and h0 >= SIESTA_HEAT)
				or (h >= FIELD_COOL_H and _hot_sun() and str((places.get(str(c["place"]), {}) as Dictionary).get("kind", "")) == "field" and _near_sablah(str(c["place"])) != "")):
			_choose_task(c)
			continue
		# (the cold breaks off at the seek line: at the drawn pace the walk to a fire is long, and a night gale bites fast)
		if (h >= HEAT_BREAK and h0 < HEAT_BREAK) or (h <= -HEAT_SEEK and h0 > -HEAT_SEEK):
			metrics["heat_breaks"] = int(metrics.get("heat_breaks", 0)) + 1
			_choose_task(c)


## the place to cool off (or warm up) from where the citizen is
func _relief_place(c: Dictionary, hot: bool) -> String:
	if not hot and (_hour_of(clock_min) >= 20.0 or _hour_of(clock_min) < 6.0):
		return _base(c)   # (a cold night: home, or the field hut's hearth, to the brazier and bed, not a tavern's fire and the walk home after)
	var from: Vector2 = citizen_pos(c)["pos"]
	var h := _hour_of(clock_min)
	var best := ""
	var best_score := 1e18
	var base := _base(c)
	var cands: Array = [base]
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var k: String = str(p["kind"])
		if hot and k in ["shade", "sablah", "well", "bath"] and _in_window(h, p["hours"]):
			cands.append(id)   # (a sablah among the far gardens: at the drawn pace the town's shade is an hour off)
		elif not hot and k in ["tavern", "serai"] and _in_window(h, p["hours"]):
			cands.append(id)
		elif not hot and _place_exposure(id) == "indoors" and _in_window(h, p["hours"]):
			cands.append(id)   # (any open room with a roof and a fire: the nearest, not only the tavern)
	for id: String in cands:
		var p2: Dictionary = places[id]
		var e: String = "home" if id == base else _place_exposure(id)
		var felt: float = float(_felt.get(e, 25.0))
		var off: float = maxf(0.0, felt - EsperClimate.COMFORT_HI) if hot else maxf(0.0, EsperClimate.COMFORT_LO - felt)
		# metres to walk, with a cost on every degree the place is still outside the band (80 m a degree: at the drawn
		# pace a walk in the open is its own heat, so the near shade beats the cool room an hour off)
		var score: float = (p2["door"] as Vector2).distance_to(from) + off * 80.0
		if score < best_score:
			best_score = score
			best = id
	return best


func _heat_task(c: Dictionary) -> bool:
	var h: float = float(c.get("heat", 0.0))
	# a hand in the open plots with the gardens' shade near cools off there early and often (the drawn pace: the shade is
	# minutes away, the town's an hour)
	var at_field: bool = clock_min >= float(c.get("t1", 0.0)) and str((places.get(str(c["place"]), {}) as Dictionary).get("kind", "")) == "field"
	if h >= FIELD_COOL_H and _hot_sun() and at_field:
		var sh := _near_sablah(str(c["place"]))
		if sh != "":
			_assign(c, sh, "COOL_OFF", 30.0)
			metrics["cool_trips"] = int(metrics.get("cool_trips", 0)) + 1
			return true
	if h >= HEAT_SEEK or (h >= WALK_COOL_H and _hot_sun() and clock_min < float(c.get("t1", 0.0)) and str(c.get("exposure", "")) == "sun"):
		var dest := _relief_place(c, true)
		if dest != "":
			_assign(c, dest, "COOL_OFF" if dest != str(c["home"]) else "REST", 45.0)
			metrics["cool_trips"] = int(metrics.get("cool_trips", 0)) + 1
			return true
	elif h <= -HEAT_SEEK:
		var dest2 := _relief_place(c, false)
		# (already by the fire and hungry or thirsty: she eats or drinks there first, then warms on; a field hand's
		# packed breakfast at the hut's hearth went uneaten till noon)
		var nd: Dictionary = c["needs"]
		if dest2 == str(c["place"]) and (float(nd["eat"]) < 0.35 or float(nd["drink"]) < 0.35):
			return false
		if dest2 != "":
			_assign(c, dest2, "WARM_UP", KGamePace.act_min("WARM_UP"))
			metrics["warm_trips"] = int(metrics.get("warm_trips", 0)) + 1
			return true
	return false


## the town's heat at a glance: how many are hot, cold, heat-struck, and the air

func heat_summary() -> Dictionary:
	var hot := 0
	var cold := 0
	var struck := 0
	var cooling := 0
	for c_v: Variant in citizens:
		var h: float = float((c_v as Dictionary)["heat"])
		if h >= HEAT_SEEK:
			hot += 1
		if h <= -HEAT_SEEK:
			cold += 1
		if h >= 0.85:
			struck += 1
		if str((c_v as Dictionary)["act"]) in ["COOL_OFF", "WARM_UP"]:
			cooling += 1
	if _felt.is_empty() and climate != null:
		_refresh_felt()
	return {"air_c": float(_felt.get("air", 0.0)), "sun_c": float(_felt.get("sun", 0.0)), "hot": hot, "cold": cold, "struck": struck, "seeking": cooling,
		"year_day": float(climate.year_day(clock_min / 1440.0)) if climate != null else 0.0}


func heat_row(h: float, felt: float, where: String) -> Dictionary:
	# rounded: the status window redraws only when these change (es_host.gd)
	return {"value": snappedf(h, 0.02), "label": EsperClimate.label(h), "air_c": snappedf(float(_felt.get("air", 0.0)), 0.5), "felt_c": snappedf(felt, 0.5), "where": where}


const EXPOSURE_WORDS := {"sun": "in the sun", "shade": "in shade", "water": "by the water", "indoors": "indoors", "home": "at home", "hearth": "by a fire"}


## the lower-left status window's data for one citizen (krator/selection_status.gd, Skywatch's get_citizen_status_data shape)
func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	var p: Dictionary = places.get(str(c["place"]), {})
	var pname: String = _place_name(p)
	var moving: bool = clock_min < float(c["t1"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var e: String = str(c.get("exposure", "home"))
	if _felt.is_empty():
		_refresh_felt()
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "SIM CITIZEN", "name": str(c["name"]),
		"subtitle": "%s · %s (%s) · %s" % [str(c["role"]).capitalize(), str(c["people"]).capitalize(), str(c["tier"]).replace("_", " "), str(c["age"])],
		"activity_code": ("WALK -> " + str(c["act"])) if moving else str(c["act"]),
		"activity_text": ("Walking to %s (%s)" % [pname, str(c["act"]).to_lower().replace("_", " ")]) if moving else ("%s at %s" % [str(c["act"]).capitalize().replace("_", " "), pname]),
		"household_summary": "%s · %d in the house · purse %.1f" % [str(hh["surname"]), (hh["members"] as Array).size(), _bal("hh:" + str(hh["id"]))],
		"social_ties": [],
		"combat_summary": "", "combat_bars": [], "limbs": [],
		"need_bars": [
			{"label": "Food", "pct": snappedf(float(n["eat"]) * 100.0, 5.0)}, {"label": "Water", "pct": snappedf(float(n["drink"]) * 100.0, 5.0)},
			{"label": "Sleep", "pct": snappedf(float(n["sleep"]) * 100.0, 5.0)}, {"label": "Social", "pct": snappedf(float(n["social"]) * 100.0, 5.0)},
			{"label": "Rest", "pct": snappedf(float(n["rest"]) * 100.0, 5.0)}],
		"heat": heat_row(float(c["heat"]), float(_felt.get(e, 0.0)), str(EXPOSURE_WORDS.get(e, e))),
	}


func _place_name(p: Dictionary) -> String:
	if p.is_empty():
		return "?"
	var k: String = str(p.get("key", ""))
	var names := {"vern_market": "the market", "ds_jabal_caravanserai": "the caravanserai", "vern_caravanserai": "the khan", "vern_bakery": "the bakery",
		"vern_tavern": "the tavern", "ds_jabal_hammam_cistern": "the bath-house", "ds_vil_shade_loggia": "the shade loggia", "ds_vil_saqiya_well": "the well",
		"vern_watch_house": "the watch house", "ds_vil_granary": "the granary", "vern_silos": "the silos"}
	if names.has(k):
		return str(names[k])
	match str(p["kind"]):
		"sablah":
			return "the gardens' shade"
		"field":
			return "the gardens"
		"house":
			return "a house"
		"tent":
			return "the refugees' tents"
		"square":
			return "the square"
		"well":
			return "the tanks" if str(p["id"]) == "es.tanks" else "the well"
		"guard":
			return "the gate post"
		"halt":
			return "the caravan halt"
	return k.replace("vern_", "the ").replace("ds_jabal_", "the ").replace("ds_vil_", "the ").replace("_", " ")


# ================================================================================================================ the clock
func jump_to(day: float, hour: float) -> void:
	var t := day * 1440.0 + hour * 60.0
	if t < clock_min:
		clock_min = t
		# a jump back in time (the host's clock set back) drops a raid in hand: the bell is not rung twice
		if not raid.is_empty():
			raid = {}
			alarm = false
			_set_gates(true)
		_planned_days = {}
		for c_v: Variant in citizens:
			_choose_task(c_v as Dictionary)
			_arrive_now(c_v as Dictionary)
		return
	step_minutes(t - clock_min)


## a known issue fixed (2026-11-30): after the clock was set back, every citizen walked from wherever its last task left it
## to its new one at the same moment, so the whole town (755) was outdoors at once (the perf gate's "755 outdoors"). A
## jump is not time passing: the citizen is put at its task's place, with the task's own length still to run
func _arrive_now(c: Dictionary) -> void:
	var walk_t: float = float(c["t1"]) - float(c["t0"])
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = float(c["task_end"]) - walk_t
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
		KTownNeeds.decay(c["needs"], dtm, KTownNeeds.RATE, NEED_KEYS)
		if not bool(c.get("dead", false)):
			_walk_acc[1] += dtm
			if clock_min < float(c["t1"]):
				_walk_acc[0] += dtm
				var wk: String = str(c["act"])
				walk_by_act[wk] = float(walk_by_act.get(wk, 0.0)) + dtm
		if clock_min >= float(c["task_end"]):
			_complete(c)
	_tick_heat(dtm)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
		_spawn_due_caravans(false)
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_end_of_day()
		_plan_raid_day(db)
	_tick_caravans()
	_tick_raid()
	money["treasury"] = _bal(TREASURY)
	if dead_layer != null:
		dead_layer.call("tick")


var walk_by_act := {}               # citizen-minutes on the way, by what the walk is for (the audit's breakdown)
var _walk_acc := [0.0, 0.0]       # citizen-minutes on the way, citizen-minutes lived (metrics.walk_share)


## the share of the town's time spent walking (2026-12-12: the plan keeps it low at the drawn pace)
func walk_share() -> float:
	return float(_walk_acc[0]) / maxf(1.0, float(_walk_acc[1]))


var time_moves := true            # the clock went on this frame: with it held (the host's Hold) nobody walks in place mid-stride


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var clock_was: float = clock_min
	var u0 := Time.get_ticks_usec()
	_viewer = viewer_pos
	_in_frame = true
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	_in_frame = false
	time_moves = absf(clock_min - clock_was) > 1.0e-7
	if time_moves and dt > 1e-4 and clock_min - clock_was < 5.0:
		_mps = lerpf(_mps, (clock_min - clock_was) / dt, 0.1)
	var u1 := Time.get_ticks_usec()
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if fight != null:
		fight.call("step", dt)
	if dead_layer != null:
		dead_layer.call("frame")
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
	# the frame's cost, smoothed (the perf gate prints these): the sim's minutes, and the embodiment with the crowd's step
	metrics["us_step"] = lerpf(float(metrics.get("us_step", 0.0)), float(u1 - u0), 0.05)
	metrics["us_embody"] = lerpf(float(metrics.get("us_embody", 0.0)), float(Time.get_ticks_usec() - u1), 0.05)


# ================================================================================================================ poses
func citizen_pos(c: Dictionary) -> Dictionary:
	## where a citizen is now: walking its path, or at its spot (indoors = not seen)
	var t := clock_min
	var p: Dictionary = places.get(str(c["place"]), {})
	# getting up from a seat (the walk on waits for it), or sat in one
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
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "EAT", "SHELTER", "ESCORT", "DEAD"] \
		or (str(c["act"]) == "REST" and str(c["place"]) in [str(c["home"]), str(c.get("hut", ""))])   # (in her own bed: the market and the pens are lived at too)
	var spot: Vector2 = c["spot"]
	return {"pos": spot, "yaw": float(c.get("face", 0.0)), "moving": false, "outdoor": not indoor}


## the seats given (esper.gd, once the interiors are in): those already eating, drinking, talking or at ease in a
## furnished room, or on their way to one (their tasks set before there were seats), take a seat there: those there at
## once, from their standing slot; those on the way walk to it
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
			(p["taken"] as Dictionary).erase(int(c["slot"]))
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
			path[path.size() - 1] = target            # (on the way: the walk ends at the seat)
		else:
			c["path"] = [target, target]
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)
		n += 1
	return n


## the seats: how many there are, at tables, held now and sat in now, and the audit (no seat held twice, every holder's
## seat its own: [] is clean)
func seat_report() -> Dictionary:
	if seats == null:
		return {"seats": 0}
	var r: Dictionary = seats.call("report")
	var sat := 0
	var by_act := {}
	var wrong: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if c.has("seat") and clock_min >= float(c["t1"]):
			sat += 1
			by_act[str(c["act"])] = int(by_act.get(str(c["act"]), 0)) + 1
			if str(((seats.get("by_id") as Dictionary)[str(c["seat"])] as Dictionary)["by"]) != str(c["id"]):
				wrong.append(str(c["id"]))
	r["wrong"] = wrong
	r["sat"] = sat
	r["by_act"] = by_act
	r["audit"] = seats.call("audit")
	return r


## every sleeper on its bed: the count of citizens asleep away from a bed spot (Skywatch's off_bed_sleepers, must be 0)
func off_bed_sleepers() -> int:
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" and clock_min >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(_bed_of(c, str(c["place"]))) > 0.5:
				n += 1
	return n


# ================================================================================================================ talk
# Esper's people talk through the shared talk window (krator/npc_talk.gd, bound by esper.gd): its crowd entry for a hero
# carries the lines (set in _update_embodiment), and these are the window's hooks for the hero's own asks.
const RIGO_LINES := [
	"Rigo, captain of the lancers here. Stand easy.",
	"The Bani Qaht have been at the outer gardens again: their scouts were on the ridge at first light.",
	"If they come today I have twenty lancers and the militia on the wall. Another spear in the fields would not go amiss.",
]
const RIGO_AFTER := ["We hold the fields together. Keep close, and keep your feet."]
const RIGO_COLD := ["You rode with the Qaht against my lancers.", "Walk on. If I see you at the fields again it will be at the end of a hasta."]
const KAMAL_LINES := [
	"Kamal. These are my riders, and this is as near the walls as we sleep.",
	"The gardens out there are fat with dates and the leat runs full. The townsmen keep it all behind twenty lancers.",
	"We ride on them before the dust settles today. A rider's share and a half of what we take is yours, if you ride with us.",
]
const KAMAL_AFTER := ["Keep up. We go in on foot from the camels: stay by me and the share is yours."]
const KAMAL_COLD := ["You stood in the gardens with the lancers when we came.", "Go back to your walls, while I let you."]


## the citizen (or hero) a talk window's entry is drawn for, by the entry's id; -1 for none
func talk_index_for(npc_id: String) -> int:
	if npc_id == "hero.kamal":
		return KAMAL_I
	if npc_id.begins_with("hero."):
		return hero_index(npc_id.substr(5))
	if crowd == null:
		return -1
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		if str((npcs[i] as Dictionary).get("id", "")) == npc_id and _slot_to_cit.has(i):
			var cid := str(_slot_to_cit[i])
			for k in range(citizens.size()):
				if str((citizens[k] as Dictionary)["id"]) == cid:
					return k
	return -1


func hero_index(hero: String) -> int:
	if hero == "kamal":
		return KAMAL_I
	for k in range(citizens.size()):
		if str((citizens[k] as Dictionary).get("hero", "")) == hero:
			return k
	return -1


## what a hero says now: his ask, what he says once you are with him, or cold if you fought on the other side
func hero_lines(hero: String) -> Array:
	if hero == "kamal":
		return KAMAL_COLD if sided == "town" else (KAMAL_AFTER if kamal_joined else KAMAL_LINES)
	return RIGO_COLD if sided == "raiders" else (RIGO_AFTER if rigo_joined else RIGO_LINES)


func get_talk_actions(ci: int) -> Array:
	if ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		return [{"id": "trade", "label": "Trade", "tip": "Buy and sell at the market: its stock, its prices, your purse"}]
	if not raid.is_empty():
		return []                        # (one raid at a time: the band is already out, or the town is under the bell)
	if ci == KAMAL_I:
		if kamal_joined or sided == "town":
			return []
		return [{"id": "ride", "label": "I'll ride with you", "tip": "Kamal joins your party, the band rides on the gardens now, and a cut of the take is yours"},
			{"id": "decline", "label": "Not today", "tip": ""}]
	if ci < 0 or ci >= citizens.size() or str((citizens[ci] as Dictionary).get("hero", "")) != "rigo" or rigo_joined or sided == "raiders":
		return []
	return [{"id": "defend", "label": "I'll stand with you", "tip": "Rigo joins your party, and the raiders come for the fields"},
		{"id": "decline", "label": "Not today", "tip": ""}]


func _is_market_hand(c: Dictionary) -> bool:
	var m := _market()
	return not m.is_empty() and str(c.get("work", "")) == str(m["id"]) and str(c.get("hero", "")) == ""


func do_talk_action(ci: int, id: String) -> Dictionary:
	if id == "trade" and ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		trade_requested.emit(str(_market()["id"]))
		return {"line": ""}
	if ci == KAMAL_I:
		if id == "ride" and not kamal_joined and raid.is_empty() and sided != "town":
			kamal_joined = true
			hero_recruited.emit(KAMAL_I)
			return {"line": "Good. To the camels, then: we ride now. Run with me, and the gardens are ours before the bell is done ringing."}
		if id == "decline":
			return {"line": "Then you never saw this camp. Walk away slowly."}
		return {"line": ""}
	if ci < 0 or ci >= citizens.size() or str((citizens[ci] as Dictionary).get("hero", "")) != "rigo":
		return {"line": ""}
	if id == "defend" and not rigo_joined and raid.is_empty():
		rigo_joined = true
		(citizens[ci] as Dictionary)["in_party"] = true
		hero_recruited.emit(ci)
		return {"line": "Good. Then they will find two of us in the gardens. Follow me: they come within the quarter hour."}
	if id == "decline":
		return {"line": "As you will. If you hear the horn, the gardens are east of the wall."}
	return {"line": ""}


## the venture is over (the raid gone home): the hero is his own man again, back to his post (the host lets him go)
func hero_released(hero: String) -> void:
	if hero == "rigo":
		rigo_joined = false
		var ci := hero_index("rigo")
		if ci >= 0:
			(citizens[ci] as Dictionary).erase("in_party")
			_choose_task(citizens[ci] as Dictionary)
	elif hero == "kamal":
		kamal_joined = false


## the band's raiding camp: Kamal by the fire, a few of his men about it (pseudo-citizens the pool can take, group
## raider, never in a fight: es_fight takes only the raid's riders), the rest out on a raid when there is one
const CAMP_MEN := 7
func camp_actors() -> Array:
	var out: Array = []
	if band.is_empty():
		return out
	var away: bool = not raid.is_empty() and str(raid.get("state", "")) != "over"
	var n: int = 3 if away else CAMP_MEN
	for k in range(n):
		var a: float = float(k) / float(n) * TAU + 0.4
		var r: float = 3.2 + 0.6 * float(k % 2)
		var at: Vector2 = raid_camp + Vector2(cos(a), sin(a)) * r
		out.append({"id": "band.camp.%d" % k, "group": "raider", "camp": true, "pos": at, "yaw": atan2(raid_camp.x - at.x, raid_camp.y - at.y),
			"moving": false, "clip": "idle"})
	return out


# ================================================================================================================ embodiment
const POOL_TOWN := 62            # the perf gate (E5) cut the pool to 48 rigged slots from 84; the crowd's far meshes (krator/character/kchar_far.gd, tests/perf/crowd_stress.gd) give them back: 84 again
const FAR_MESH_M := 22.0          # past this a figure is its far mesh (one draw call for its fourteen)
const POOL_CARAVAN := 6
const POOL_GUARD := 8            # the lancers nearest: enough of them drawn for a fight at the fields to be seen
const POOL_RAIDER := 12           # the raid's nearest riders and men on foot
const RIDER_SEAT := 0.48          # the `sit` clip's seat over the figure's feet (a stool's height)
## what the crowd has the town's people do where they stand (krator/sim_crowd.gd, doing_of): for each act, and for WORK by the
## place's kind. An act that is not here is stood through; the seated have their seat's clip
const DOING := {
	"SOCIALIZE": {"act": "SOCIALIZE"}, "RELAX": {"act": "RELAX"}, "COOL_OFF": {"act": "RELAX"}, "DRINK": {"act": "DRINK"}, "BUY": {"act": "BUY"},
	"PLAY": {"act": "SOCIALIZE"},                 # (the crowd's bodies are all grown: at PLAY they would jump on the spot)
	"FETCH": {"act": "LOAD"}, "DELIVER": {"act": "STORE"}, "STOW": {"act": "STORE"}, "SALLY": {"act": "SENTRY"}, "DEFEND": {"act": "SENTRY"},
	"guard": {"act": "SENTRY"}, "field": {"act": "FARM", "trade": "farmhands and ploughmen"}, "pens": {"act": "FEED", "furniture": "trough"},
	"market": {"act": "SELL"}, "well": {"act": "WATER", "furniture": "well"},
}
## what there is to look at where they stand (krator/sim/town/ktown_facing.gd): the market's stalls, the pens' troughs, hobbling post and
## duck pond, the loggia's tea set and jars, the well's head, trough and jars; a field's rows run away from its front
const FACING := {
	"vern_market": [[-9.4, 5.1], [-4.7, 5.1], [0.0, 5.1], [4.7, 5.1], [9.4, 5.1], [-9.4, -5.1], [-4.7, -5.1], [0.0, -5.1], [4.7, -5.1], [9.4, -5.1],
		[-8.0, 1.6], [0.0, 1.6], [8.0, 1.6], [-8.0, -1.6], [0.0, -1.6], [8.0, -1.6]],
	"vern_pens": [[1.4, 0.45], [6.8, 0.45], [-1.0, 2.0], [-3.6, 3.6]], "ds_vil_compound": [[3.55, 0.8, 3.55, 4.2], [-0.5, 2.6]],
	"ds_vil_shade_loggia": [[0.0, -2.05], [-3.4, 1.8]], "ds_vil_saqiya_well": [[-1.1, -0.5], [-1.7, 3.15, 2.9, 3.15], [2.9, 2.0]], "field": 0.0,
}
var facing := KTownFacing.new(FACING)


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	# (the seeds are counted on the list: a lambda has its own copy of a local, and a count kept in one gave everybody one seed)
	var mk := func(id: String, people: String, tier: String, body: String, group: String) -> Dictionary:
		return {"id": id, "people": people, "tier": tier, "body": body, "seed": 7000 + 37 * (specs.size() + 1), "group": group,
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 763, 0), 5.0)]}}
	for i in range(POOL_TOWN):
		var pp: Array = PEOPLE_TOWN[i % PEOPLE_TOWN.size()]
		specs.append(mk.call("EsperTown_%02d" % i, pp[0], pp[1], "mpfb_male" if i % 2 == 0 else "mpfb_female", "town"))
	for i in range(POOL_CARAVAN):
		specs.append(mk.call("EsperDrover_%02d" % i, "catch_twins_caravaneers", ["jabal_camel_drover", "iziz_tube_packmaster", "catch_outrider"][i % 3], "mpfb_male", "caravan"))
	for i in range(POOL_GUARD):
		specs.append(mk.call("EsperLancer_%02d" % i, "izani", "legionary", "mpfb_male", "guard"))
	for i in range(POOL_RAIDER):
		specs.append(mk.call("EsperRaider_%02d" % i, "dasri", "dune_raider", "mpfb_male" if i % 4 != 3 else "mpfb_female", "raider"))
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	# one figure a frame: dressing a figure takes a fifth of a second, and four of them in one frame left the view
	# (and the mouse) all but frozen for the first half minute
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", FAR_MESH_M)
	crowd.set("carry_props", true)            # a carrier's bag is drawn in her hand (_update_embodiment, carry_prop)
	crowd.set("will_do", DOING.values())
	for i in range(specs.size()):
		_pool_groups[i] = str(specs[i]["group"])


## the prop a citizen's bag is drawn as (character pieces/props): the good with the most kilograms in it decides; an empty
## bag is empty hands. Grain, flour-like and dry goods go in a sack, dates and bread in a basket, fodder in the tall fuel
## basket, water in a waterskin
const CARRY_PROP := {"water": "qirba_waterskin", "dates": "basket", "bread": "basket", "fodder": "ds_dung_fuel_basket"}
const CARRY_PROP_DEFAULT := "car_corded_burlap_bale_sack"


static func carry_prop(bag: Dictionary) -> String:
	var best := ""
	var best_kg := 1e-6
	for g: String in bag.keys():
		if float(bag[g]) > best_kg:
			best_kg = float(bag[g])
			best = g
	if best == "":
		return ""
	return str(CARRY_PROP.get(best, CARRY_PROP_DEFAULT))


func _drover_actors() -> Array:
	## the caravans' drovers walking beside their trains, as pseudo-citizens the pool can take
	var out: Array = []
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		for k in range(int(cv["drovers"])):
			var po := _caravan_pose(cv, k * 4, clock_min)
			if not bool(po.get("on", false)):
				continue
			var side := Vector2(cos(float(po.get("yaw", 0.0))), -sin(float(po.get("yaw", 0.0)))) * 1.8
			out.append({"id": "%s.drover.%d" % [cv["id"], k], "pos": (po["pos"] as Vector2) + side, "yaw": po.get("yaw", 0.0), "moving": po.get("moving", false), "group": "caravan"})
		# the escort: lancers walking the off side of the train, at its head and tail
		for k in range(int(cv.get("escort", 0))):
			if str(cv["state"]) != "gone":
				continue
			var ki: int = 0 if k < 2 else maxi(0, int(cv["camels"]) - 1)
			var po2 := _caravan_pose(cv, ki, clock_min)
			if not bool(po2.get("on", false)):
				continue
			var yw: float = float(po2.get("yaw", 0.0))
			var off := Vector2(cos(yw), -sin(yw)) * -2.4 + Vector2(sin(yw), cos(yw)) * (2.6 if k % 2 == 0 else -2.6)
			out.append({"id": "%s.escort.%d" % [cv["id"], k], "pos": (po2["pos"] as Vector2) + off, "yaw": yw, "moving": po2.get("moving", false), "group": "guard"})
	# the band's raiding camp: a few men at the fire (Kamal is his own figure: esper's heroes)
	out.append_array(camp_actors())
	# the raiders: on foot, and riding (seated on the camel's saddle; the couched camels carry no one)
	for r_v: Variant in raider_actors():
		var r: Dictionary = r_v
		if str(r.get("group", "")) != "raider":
			continue
		if bool(r.get("mounted", false)):
			r["ride"] = true
		out.append(r)
	return out


func _update_embodiment(viewer: Vector3, dt: float, reassign: bool) -> void:
	var u0 := Time.get_ticks_usec()
	_update_camels()
	metrics["us_camels"] = lerpf(float(metrics.get("us_camels", 0.0)), float(Time.get_ticks_usec() - u0), 0.05)
	if crowd == null:
		return
	var vp := Vector2(viewer.x, viewer.z)
	var npcs: Array = crowd.get("npcs")
	if reassign:
		var cands := {"town": [], "caravan": [], "guard": [], "raider": []}
		var outdoor := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if bool(c.get("in_party", false)) or c.has("hero") or bool(c.get("dead", false)):
				continue                         # (the player's party draws its own; a hero has his own figure, esper.gd; the dead are bodies)
			var cp := citizen_pos(c)
			if not bool(cp["outdoor"]):
				continue
			outdoor += 1
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if d < EMBODY_RADIUS:
				(cands["guard" if str(c["group"]) == "guard" else "town"] as Array).append([d, c["id"]])
		for dr_v: Variant in _drover_actors():
			var dr: Dictionary = dr_v
			var d2: float = (dr["pos"] as Vector2).distance_to(vp)
			if d2 < EMBODY_RADIUS * (2.0 if str(dr["group"]) == "raider" else 1.0):
				(cands[str(dr["group"])] as Array).append([d2, dr["id"]])
		metrics["outdoor"] = outdoor
		var keep := {}
		for g: String in cands.keys():
			(cands[g] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var had := _slot_to_cit
		_slot_to_cit = {}
		var used := {}
		# (who is in a fight, or lies where one left him, keeps his slot)
		if fight != null:
			var pins: Dictionary = fight.get("pinned")
			for ps: Variant in pins:
				_slot_to_cit[int(ps)] = str(pins[ps])
				used[str(pins[ps])] = true
		for g: String in cands.keys():
			var slots := range(npcs.size()).filter(func(i: int) -> bool: return str(_pool_groups.get(i, "town")) == g and not _slot_to_cit.has(i))
			var near := (cands[g] as Array).filter(func(n: Array) -> bool: return not used.has(n[1]))
			_slot_to_cit.merge(KratorSimCrowdScript.keep_bodies(had, near, slots))
		metrics["rigged"] = _slot_to_cit.size()
		metrics["embodied_hidden"] = maxi(0, outdoor - _slot_to_cit.size())
	var drovers := {}
	for dr_v: Variant in _drover_actors():
		drovers[str((dr_v as Dictionary)["id"])] = dr_v
	for i: int in _slot_to_cit.keys():
		if i >= npcs.size():
			continue
		var e: Dictionary = npcs[i]
		if bool(e.get("fight", false)):
			continue                              # (the fight places him)
		var cid: String = _slot_to_cit[i]
		var pos2: Vector2
		var yaw := 0.0
		var moving := false
		var ride := false
		var place := {}                           # where they stand, and at what
		var act := ""
		if drovers.has(cid):
			var dr2: Dictionary = drovers[cid]
			pos2 = dr2["pos"]
			yaw = float(dr2["yaw"])
			moving = bool(dr2["moving"])
			e["idle_clip"] = str(dr2.get("clip", "idle"))
			e["doing"] = {}
			e["carry"] = ""
			e["goes_with"] = false
			ride = bool(dr2.get("ride", false))
		else:
			var c2 := _cit(cid)
			if c2.is_empty():
				continue
			var cp2 := citizen_pos(c2)
			pos2 = cp2["pos"]
			yaw = float(cp2["yaw"])
			moving = bool(cp2["moving"])
			# (a midday rest out of doors is taken sat on the ground, not standing in the plot: DOING has no word for REST)
			e["idle_clip"] = KSeats.CROSS_CLIP if str(c2["act"]) == "REST" and not moving else "idle"
			act = str(c2["act"])
			if clock_min >= float(c2["t1"]) and bool(cp2["outdoor"]) and not cp2.has("seat"):
				place = places.get(str(c2["place"]), {})
			e["doing"] = KratorSimCrowdScript.doing_of(c2, place, DOING) if not place.is_empty() else {}
			# what the bag holds is in the hand (the crowd's carry_props): a sack, a basket or a waterskin while it has goods
			e["carry"] = carry_prop(c2.get("bag", {}))
			e["goes_with"] = str(c2["act"]) == "BEAR"     # (the body between the bearers is drawn where they are here: es_dead.gd)
			# (a hero is his own figure, talked to through esper's heroes: nobody in the pool has lines)
			if e.has("talk_lines"):
				e.erase("talk_lines")
				e.erase("priority")
			if cp2.has("seat") and seats != null:
				# sat (or sitting down, or getting up): the seat's frame places the figure and says how high the seat is
				var sid2 := str(cp2["seat"])
				# (the figure's own clock in the seat, in real seconds: the sim's says when she sat, but with the clock held or
				# jumped every sitter sat "just now"; one first drawn already sitting is drawn sat, not sitting down again)
				var phase_k := "%s:%s:%s" % [cid, sid2, "up" if cp2.has("rise_t") else "down"]
				if str(e.get("seat_k", "")) != phase_k:
					e["seat_k"] = phase_k
					var sim_t := float(cp2["rise_t"]) if cp2.has("rise_t") else float(cp2["sat_t"])
					e["seat_rt"] = sim_t if (time_moves and sim_t < KSeats.DOWN_S + KSeats.SWAP_S) or cp2.has("rise_t") else 9.0
				else:
					e["seat_rt"] = float(e["seat_rt"]) + dt
				var st_t := maxf(float(e["seat_rt"]), float(cp2["rise_t"]) if cp2.has("rise_t") else float(cp2["sat_t"]))
				var fr: Dictionary = seats.call("rise", sid2, str(cp2["purpose"]), st_t) if cp2.has("rise_t") else seats.call("frame", sid2, str(cp2["purpose"]), st_t)
				e["exact_y"] = true
				e["world_pos"] = fr["pos"]
				e["yaw"] = float(fr["yaw"])
				e["seat_h"] = fr["seat_h"]
				e["moving"] = false
				e["idle_clip"] = str(fr["clip"])
				_blend.erase(cid)
				continue
		e.erase("seat_k")
		e.erase("seat_h")
		if ride:
			# a rider: seated (the `sit` clip, whose seat is RIDER_SEAT over the figure's feet) on the saddle, held at that
			# height (exact_y: the pool must not snap it to the ground), facing the camel's way, not walking
			e["exact_y"] = true
			e["idle_clip"] = "sit"
			e["world_pos"] = Vector3(pos2.x, ground.height_at(pos2.x, pos2.y) + saddle_y - RIDER_SEAT, pos2.y)
			e["yaw"] = yaw
			e["moving"] = false
			continue
		e["exact_y"] = false
		var at3 := Vector3(pos2.x, ground.height_at(pos2.x, pos2.y), pos2.y)
		# with the clock held, one who was walking stands where the held moment has him, not walking in place
		moving = moving and time_moves
		if _blend.has(cid):
			# out of a fight: he walks from where it left him back to where the sim has him
			var bl: Array = _blend[cid]
			bl[1] = float(bl[1]) + dt
			var from3: Vector3 = bl[0]
			if float(bl[1]) >= BLEND_S or from3.distance_to(at3) < 0.3:
				_blend.erase(cid)
			else:
				var to3 := at3 - from3
				at3 = from3.lerp(at3, smoothstep(0.0, 1.0, float(bl[1]) / BLEND_S))
				at3.y = ground.height_at(at3.x, at3.z)
				yaw = atan2(to3.x, to3.z)
				moving = true
		e["world_pos"] = at3
		e["moving"] = moving
		if moving:
			e["yaw"] = yaw
		else:
			facing.stand(i, yaw, place, pos2, act)
	facing.turn(npcs, _slot_to_cit, dt)
	var u2 := Time.get_ticks_usec()
	crowd.call("step_external_pool", dt, viewer, _slot_to_cit)
	metrics["us_pool"] = lerpf(float(metrics.get("us_pool", 0.0)), float(Time.get_ticks_usec() - u2), 0.05)


# ================================================================================================================ camels
## the trains' camels: res://data/vehicles/fauna.glb (dromedary#0), one MultiMesh a surface, placed each frame
## from the trains' poses; sequential headway along the file (each camel CAMEL_GAP behind the one before) gives >= 4.8 m
var riding_mmi: Array = []     # the raiders' riding camels (fauna:dromedary#0), one MultiMesh a surface
var fauna_loader: KratorVehiclesLoader = null


func _ensure_fauna_loader() -> KratorVehiclesLoader:
	if fauna_loader == null:
		fauna_loader = KratorVehiclesLoader.new("res://data/vehicles")
		fauna_loader.bevel = false
		fauna_loader.only_protos["fauna:dromedary#0"] = true
		fauna_loader.ensure_collection("fauna")
	return fauna_loader


func _load_camels() -> void:
	_ensure_fauna_loader()
	camels_mmi = _camel_set("dromedary", "Camels", 96)
	riding_mmi = _camel_set("dromedary", "RaiderCamels", 64)
	# the saddle's height on the riding camel: the top of the mesh over its middle third (the hump and the saddle on it,
	# not the head at the front), where a rider's seat goes
	saddle_y = _saddle_height("fauna:dromedary#0")


var saddle_y := 2.0


## the band's raiding camp drawn: the desert nomads' tents in a loose ring, a fire in the middle (Kamal's camp, furnished inside)
func _draw_raid_camp() -> void:
	var city: KratorMultikitCity = town.get("city") if town != null else null
	if band.is_empty() or city == null:
		return
	var root := Node3D.new()
	root.name = "RaidCamp"
	add_child(root)
	# First child sits directly at raid_camp ground height (`xanadu_placed_sites_test.gd` checks `RaidCamp.get_child(0)`)
	root.add_child(camp_fire(Vector3(raid_camp.x, ground.height_at(raid_camp.x, raid_camp.y), raid_camp.y)))
	var tents := [["tent-bayt-small", 0.0, 11.0, 7.2, 5.2], ["tent-hide-wedge", 1.3, 10.0, 4.8, 4.2], ["tent-bayt-small", 2.5, 12.0, 7.2, 5.2], ["tent-hide-wedge", 3.7, 10.5, 4.8, 4.2], ["tent-bayt-small", 5.0, 11.5, 7.2, 5.2]]
	var raid_lots: Array = []
	for ti in range(tents.size()):
		var t: Array = tents[ti]
		var at: Vector2 = raid_camp + Vector2(cos(float(t[1])), sin(float(t[1]))) * float(t[2])
		var gy: float = ground.height_at(at.x, at.y)
		var yaw: float = atan2(raid_camp.x - at.x, raid_camp.y - at.y)
		raid_lots.append({
			"id": "qaht.tent.%d" % ti,
			"kit": "desert-nomads",
			"key": str(t[0]),
			"v": 0,
			"slot": "boss" if ti == 0 else "raider",
			"x": at.x,
			"y": gy,
			"z": at.y,
			"ry": yaw,
			"w": float(t[3]),
			"d": float(t[4]),
			"h": 3.0,
		})
	var bcm_scr := load("res://xanadu/xa_bandit_camps_mount.gd") as GDScript
	if bcm_scr != null:
		bcm_scr.call("build_camp_kit_lots", root, bcm_scr.call("shared_camp_city"), raid_lots, "BF-05.qaht")


## a camp's fire: a ring of stones, the embers, its light at night (the open world's camps take it too:
## xanadu/xa_placed_sites_mount.gd)
static func camp_fire(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.name = "Fire"
	root.position = at
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.45, 0.40, 0.34).srgb_to_linear()
	stone.roughness = 0.9
	for k in range(9):
		var a: float = float(k) / 9.0 * TAU
		var mi2 := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.16
		sm.height = 0.22
		mi2.mesh = sm
		mi2.material_override = stone
		mi2.position = Vector3(cos(a) * 0.6, 0.05, sin(a) * 0.6)
		root.add_child(mi2)
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.25, 0.08, 0.02)
	ember.emission_enabled = true
	ember.emission = Color(1.0, 0.36, 0.08)
	ember.emission_energy_multiplier = 0.55
	var em := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.42
	cm.bottom_radius = 0.5
	cm.height = 0.1
	em.mesh = cm
	em.material_override = ember
	em.position = Vector3(0.0, 0.04, 0.0)
	root.add_child(em)
	var fl := OmniLight3D.new()
	fl.light_color = Color(1.0, 0.62, 0.3)
	fl.light_energy = 1.4
	fl.omni_range = 9.0
	fl.distance_fade_enabled = true
	fl.distance_fade_begin = 220.0
	fl.distance_fade_length = 60.0
	fl.position = Vector3(0.0, 0.8, 0.0)
	root.add_child(fl)
	return root


func _saddle_height(pk: String) -> float:
	var fl := _ensure_fauna_loader()
	if fl == null or not fl.protos.has(pk):
		return 2.0
	var P: Dictionary = fl.protos[pk]
	var zmin := INF
	var zmax := -INF
	for s_v: Variant in (P["surfaces"] as Array):
		for v: Vector3 in ((s_v as Dictionary)["arrays"] as Array)[Mesh.ARRAY_VERTEX]:
			zmin = minf(zmin, v.z)
			zmax = maxf(zmax, v.z)
	var lo: float = lerpf(zmin, zmax, 0.36)
	var hi: float = lerpf(zmin, zmax, 0.64)
	var top := 0.0
	for s_v: Variant in (P["surfaces"] as Array):
		for v: Vector3 in ((s_v as Dictionary)["arrays"] as Array)[Mesh.ARRAY_VERTEX]:
			if v.z >= lo and v.z <= hi:
				top = maxf(top, v.y)
	metrics["saddle_y"] = top
	return top if top > 0.5 else 2.0


func _camel_set(key: String, prefix: String, cap: int) -> Array:
	var out: Array = []
	var fl := _ensure_fauna_loader()
	if fl == null:
		return out
	var pk := "fauna:%s#0" % key
	if not fl.protos.has(pk):
		fl.only_protos[pk] = true
		fl.loaded_collections.erase("fauna")
		fl.ensure_collection("fauna")
	var P: Dictionary = fl.protos.get(pk, {})
	if P.is_empty():
		return out
	for s_v: Variant in (P["surfaces"] as Array):
		var s: Dictionary = s_v
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s["arrays"])
		if s["material"] != null:
			am.surface_set_material(0, s["material"])
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = am
		mm.instance_count = cap
		mm.visible_instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_s%d" % [prefix, out.size()]
		mmi.multimesh = mm
		add_child(mmi)
		out.append(mmi)
	return out


func _update_camels() -> void:
	if camels_mmi.is_empty() and riding_mmi.is_empty():
		return
	var xfs: Array = []
	var min_sep := 1e9
	for cv_v: Variant in caravans:
		var cv: Dictionary = cv_v
		var prev := Vector2(INF, INF)
		for k in range(int(cv["camels"])):
			var po := _caravan_pose(cv, k, clock_min)
			if not bool(po.get("on", false)):
				prev = Vector2(INF, INF)
				continue
			var p: Vector2 = po["pos"]
			if prev.x != INF:
				min_sep = minf(min_sep, p.distance_to(prev))
			prev = p
			xfs.append(Transform3D(Basis(Vector3.UP, float(po.get("yaw", 0.0))), Vector3(p.x, ground.height_at(p.x, p.y), p.y)))
			if xfs.size() >= 96:
				break
	if min_sep < 1e8:
		metrics["min_camel_sep"] = minf(float(metrics["min_camel_sep"]), min_sep) if float(metrics["min_camel_sep"]) < 1e8 else min_sep
	for mmi_v: Variant in camels_mmi:
		var mm: MultiMesh = (mmi_v as MultiMeshInstance3D).multimesh
		mm.visible_instance_count = xfs.size()
		for i in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i])
	metrics["camels_drawn"] = xfs.size()
	# the raiders' camels: ridden in file, or couched where the men went in on foot (a kneeling camel sits 0.9 m lower)
	var rx: Array = []
	var rp: Array = []
	# (the raiding camp's camels, couched in a line behind the tents: the ones not out on a raid)
	if not band.is_empty():
		var away: bool = not raid.is_empty() and str(raid.get("state", "")) != "over" and (raid.get("from_v", Vector2.INF) as Vector2).distance_to(raid_camp) < 1.0
		var back: Vector2 = ((band["camp_v"] as Vector2) - raid_camp).normalized()
		for k in range(2 if away else 6):
			var cp2: Vector2 = raid_camp + back * 16.0 + back.orthogonal() * (float(k) - 2.5) * 5.2
			rx.append(Transform3D(Basis(Vector3.UP, atan2(back.orthogonal().x, back.orthogonal().y) + 0.2 * float(k % 2)), Vector3(cp2.x, ground.height_at(cp2.x, cp2.y) - 0.9, cp2.y)))
	for r_v: Variant in raider_actors():
		var r: Dictionary = r_v
		if not bool(r.get("mounted", false)):
			continue
		var p2: Vector2 = r["pos"]
		var y: float = ground.height_at(p2.x, p2.y) - (0.9 if bool(r.get("couched", false)) else 0.0)
		rx.append(Transform3D(Basis(Vector3.UP, float(r["yaw"])), Vector3(p2.x, y, p2.y)))
		rp.append(p2)
		if rx.size() >= 64:
			break
	for i in range(rp.size()):
		for j in range(i + 1, rp.size()):
			var dd: float = (rp[i] as Vector2).distance_to(rp[j])
			metrics["min_raider_camel_sep"] = minf(float(metrics.get("min_raider_camel_sep", 1e9)), dd)
	for mmi_v: Variant in riding_mmi:
		var mm2: MultiMesh = (mmi_v as MultiMeshInstance3D).multimesh
		mm2.visible_instance_count = rx.size()
		for i in range(rx.size()):
			mm2.set_instance_transform(i, rx[i])
	metrics["raider_camels_drawn"] = rx.size()


func format_sim_hud() -> String:
	var r := get_ledger_report()
	return "Esper sim: %d people, %d outdoors (%d drawn), %d caravans here/coming, meals %d, purchases %d, ledger %s (goods %.4f, money %.4f)" % [
		citizens.size(), int(metrics["outdoor"]), int(metrics["rigged"]), caravans.size(), int(metrics["meals"]), int(metrics["purchases"]),
		"ok" if bool(r["ok"]) else "OFF", float(r["max_abs_residual"]), float(r["money_residual"])] + _raid_hud()


func _raid_hud() -> String:
	if band.is_empty():
		return ""
	var s := "\n%s (BF-05 sub-camp): %d riders, %d raids" % [band["name"], int(band["riders_now"]), raids.size()]
	if not raid.is_empty():
		var t := clock_min
		var phase := "riding in" if t < float(raid["t_spot"]) else ("THE BELL: gates %s" % ("open" if gates_open else "shut"))
		if str(raid["outcome"]) != "":
			phase = "%s at the %s" % [str(raid["outcome"]).to_upper(), raid["target"]]
		s += "  |  raid on the %s: %s" % [raid["target"], phase]
	elif not raids.is_empty():
		var last: Dictionary = raids[-1]
		s += "  |  last: %s (%s)" % [last["outcome"], last["target"]]
	return s
