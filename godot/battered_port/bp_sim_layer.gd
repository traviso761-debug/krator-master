extends Node3D
## Bè-tõ-pò's simulation (settlements/battered-port/PLAN-GODOT.md section 2), on Esper's model (esper/es_sim_layer.gd, whose
## public API and signals it keeps, so esper.gd's party wiring, es_host, npc_talk, es_fight's twin and es_dead run on it
## unchanged) with Skywatch's systems (skywatch/sw_sim_layer.gd: items, news, unrest, law, prices). Every record a
## Dictionary, every change to a stock or a purse booked.
##   data        godot/data/battered-port/battered-port-laid.json (the lots D1-D7 with their people, the ways with the cliff
##               stair and the quay-vault passage, the four hoists, the boom, the vault, the berths) and bp-sim.json (BP_SIM
##               on core/simulation: factions, roles with schedules and posts, places, economies, the four SIM.trade lines)
##   places      a place a lot: houses with a bed a resident, works with the tune's recipes, shops, taverns, stores, the quay
##               and the vault, guard posts; the tune's places tied to their lots (on.lot)
##   nav         the rim's and the cove's ways, joined where they cross; the cliff stair; the quay-vault tunnel; the four
##               hoists as links with a wait and a capacity (a cradle every HOIST_CYCLE minutes, HOIST_PEOPLE aboard)
##   people      the census's 5,000 in their households (Unpainted Eternian exiles, Farport creoles, truce envoys), each with
##               a home, a bed, a post by the tune's roles and schedules, lazy needs, a household pantry and purse
##   economy     goods and money with a ledger (opening + made + imported - exported - consumed - spoiled - stolen =
##               closing, to the hundredth), recipes hourly for the hands present, shops restocked from the stores, wages
##   ships       the four trade lines' carriers come in through the jaws' throat on their timers, berth in the Kettle or the
##               cave vault, are unloaded and loaded by the riggers (porters with loads in their KInventory), and leave;
##               the hoists lift the quay's goods to the rim (and bring the ships' outbound down); six carters' hand carts
##               take them between the hoist tops and the rim's stores (sequential headway >= 4.8 m, kept off the lots)
##   news        KNews: the ships bring their home ports' news and carry the town's out; townsfolk pass it on
##   unrest      KUnrest: shortages, hunger, unpaid wages, the Censorate at the door; the Council answers
##   law         KCrime: the player taking from a store, seen or not, the Ring's guards, standing; looting the dead
##   venture     the Eternal State's revenue cutter lands a boarding party for the Ring's ledgers on a calendar (the raid
##               of Esper turned to the sea): the Ring's guards sally, the hoist crews hold the line; fought for real near
##               the player (battered_port/bp_fight.gd on krator/party/kparty_combat.gd), rolled when far
## Esper's names are kept where the host calls them: `caravans` are the ships, `band` the Censorate's boarding party,
## `raid` a landing, the heroes "rigo" (the Ring's captain) and "kamal" (the turncoat censor-officer).

const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KPerson := preload("res://krator/sim/town/kperson.gd")
const EsperClimate := preload("res://esper/es_climate.gd")
const EsDead := preload("res://esper/es_dead.gd")
const BpFight := preload("res://battered_port/bp_fight.gd")
const BpShips := preload("res://battered_port/bp_ships.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const BpGoods := preload("res://battered_port/bp_goods.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KNews := preload("res://krator/news.gd")
const KUnrest := preload("res://krator/unrest.gd")
const KCrime := preload("res://krator/crime.gd")
const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")

const DATA_DIR := "res://data/battered-port/"
const SITE_PX := Vector2(435, 259)
## the one town pace (RECONCILE step 2, 2026-12-14; KGamePace): every speed below in metres a game minute at 1x. Until
## then the town walked 72 m a game minute (24 m/s on a 72-minute day): its times were set for a 24-hour day
static var WALK_M_MIN: float = KGamePace.town_m_per_min()
const SLICE_MIN := 2.0
const EMBODY_EVERY := 0.45
const EMBODY_RADIUS := 75.0
const NEED_KEYS := ["eat", "drink", "sleep", "social", "rest"]
const DECAY := {"eat": 1.0 / 420.0, "drink": 1.0 / 260.0, "sleep": 1.0 / 1080.0, "social": 1.0 / 600.0, "rest": 1.0 / 500.0}
const MEAL := 0.35
const SOCIAL_KEPT := 0.3          # the company a household meal or evening, or a shift, gives
const STAIR_SLOW := 0.6            # a climber's pace on the cliff stair, of the walking pace
const STAIR_COST := 1.6            # the stair's cost in the route, a metre of it
# the hoists (PLAN.md 3.3): counterweighted twin cradles, 90 s a lift; one cradle up and one down every cycle (the
# lift and the cycle are world seconds, in game minutes on the one clock: 30 and 80 at a 72-minute day)
static var HOIST_CYCLE: float = KGamePace.game_min(240.0)   # minutes between departures (the lift, the sluice, loading)
static var HOIST_RIDE: float = KGamePace.game_min(90.0)     # minutes a ride
const HOIST_PEOPLE := 30           # people a cradle
const HOIST_GOODS := 60.0          # units of goods a cradle (12 crates)
static var HOIST_COST_M: float = (HOIST_RIDE + 0.5 * HOIST_CYCLE) * WALK_M_MIN   # the hoist's weight in a route (a ride and the mean wait, in walking metres)
# the ships
static var SHIP_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_SHIP_MPS)   # in the Kettle and the throat, under oars and a reefed sail
const MAX_DWELL := 360.0
const PORTER_LOAD := 30.0          # units a porter carries a trip
const PORTER_STRENGTH := 16.0
# the carts (krator/wheeled.gd draws them in bp_ships.gd)
static var CART_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_PORTER_MPS)   # a carter's hand cart, pushed laden
const CART_CAP := 120.0
const CART_HEADWAY := 6.0          # the dispatcher's headway (the gate is 4.8 m)
const CART_LANE := 1.2

const PRICE := {"sweet_potato": 0.3, "taro": 0.3, "fish": 0.5, "wheat": 0.4, "rice": 0.45, "tea": 2.5, "alecap": 0.8, "coke_coal": 0.6,
	"nickel_steel": 4.0, "sail_hemp": 1.6, "celadon": 5.0, "uncensored_books": 6.0, "spider_silk": 9.0, "ria_amber": 7.0, "jade": 8.0,
	"paktong": 5.5, "alabaster": 4.5, "circuit_glass": 12.0, "saltpeter": 2.0, "tin": 2.4, "whale_oil": 1.8, "superconductors": 20.0, "ship_timber": 0.9,
	# (on the registry, 2026-12-27) the works' own goods, at Esper's and Erewhon's prices where they name one
	"coal": 0.25, "iron-ore": 0.2, "nickel-ore": 0.2, "iron": 1.5, "nickel": 6.0, "marble": 0.2, "clay": 0.1, "brick": 0.2, "lime": 0.6,
	"kelp": 0.05, "alkali": 2.5, "potash": 2.8, "fuelwood": 0.2, "timber": 0.5, "hemp": 0.5, "yarn": 2.0, "paper": 3.2, "ink": 3.0, "salt": 0.5,
	"tea-leaf": 0.12, "fodder": 0.15, "livestock": 0.8, "meat": 1.2, "hides": 1.0, "tallow": 0.9, "bone": 0.1, "tanbark": 0.4, "leather": 2.6,
	"milk": 0.4, "flour": 0.5, "bread": 0.6, "sake": 1.0, "water": 0.0}
## what each lot kind is in the town's life (posts: hands at once); keys below refine it
const LOT_KIND := {
	"dwelling-single": {"kind": "house", "acts": ["SLEEP", "EAT", "DRINK", "RELAX"]},
	"dwelling-multi": {"kind": "house", "acts": ["SLEEP", "EAT", "DRINK", "RELAX"]},
	"agriculture": {"kind": "terrace", "acts": ["WORK"], "hours": [6, 19], "posts": 4, "outdoor": true, "role": "bp_terrace"},
	"industry": {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "posts": 6, "role": "bp_collier"},
	"industrial": {"kind": "works", "acts": ["WORK"], "hours": [6, 19], "posts": 6, "role": "bp_collier"},
	"shop": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 21], "posts": 2, "role": "bp_factor", "shop": "food"},
	"tavern": {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "BUY", "WORK"], "hours": [9, 24], "posts": 3, "role": "bp_factor", "shop": "food"},
	"storage": {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 2, "store": true, "role": "bp_factor"},
	"harbor": {"kind": "harbor", "acts": ["WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "outdoor": true, "role": "bp_rigger"},
	"civic": {"kind": "civic", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 4, "role": "bp_envoy"},
	"religious": {"kind": "shrine", "acts": ["SOCIALIZE", "RELAX", "PRAY"], "hours": [0, 24], "posts": 0},
	"defense": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 6, "role": "guard"},
	"infrastructure": {"kind": "works", "acts": ["WORK", "DRINK"], "hours": [0, 24], "posts": 2, "role": "bp_rigger"},
}
## THE REGISTRY (krator/sim/registry.json, KTownRegistry, KTownLines; RECONCILE.md "Battered Port on the registry"): a lot
## key's works names only the recipes it runs, at which station on which power, and its posts ([recipe, posts, station,
## power]); the rates, inputs and outputs are the registry's, gated by the polity's techs: the exiles are the Eternal
## State's people and hold its crafts. Where the tune names more hands for a works its lines' posts grow in proportion
const POLITY := "eternal_state"
## the registry's goods under the town's names (its trade lines, news and saves name them so)
const NAMES := {"grain": "wheat", "sweet-potato": "sweet_potato", "fungal": "alecap", "coke": "coke_coal", "nickel-steel": "nickel_steel",
	"cloth": "sail_hemp", "porcelain": "celadon", "books": "uncensored_books", "ship-timber": "ship_timber",
	# (of a recipe's either-or, what the isle has: coke for charcoal, hemp for the other fibres)
	"charcoal": "coke_coal", "wool": "hemp", "cotton": "hemp", "qiviut": "hemp"}
const LINES := {
	"et_terraces": {"role": "bp_terrace", "lines": [["sweet_potato_field", 3, "field", "hand"], ["taro_field", 1, "field", "hand"]]},
	"et_wrack_heap": {"role": "bp_terrace", "lines": [["sweet_potato_field", 2, "field", "hand"], ["taro_field", 1, "field", "hand"], ["kelp", 1, "field", "hand"]]},
	"et_farmstead": {"role": "bp_terrace", "lines": [["sweet_potato_field", 1, "field", "hand"], ["hemp_field", 2, "field", "hand"], ["fuelwood", 1, "field", "hand"]]},
	"et_paddy": {"role": "bp_terrace", "lines": [["taro_field", 2, "field", "hand"], ["rice_field", 2, "field", "hand"]]},
	"et_tea_garden": {"role": "bp_terrace", "lines": [["tea_field", 2, "field", "hand"], ["tea", 2, "tea_works", "hand"]]},
	"et_goat_fold": {"role": "bp_terrace", "lines": [["fodder_field", 1, "field", "hand"], ["milk", 2, "byre", "hand"], ["livestock", 1, "byre", "hand"]]},
	"et_stock_pens": {"role": "bp_terrace", "lines": [["fodder_field", 2, "field", "hand"], ["livestock", 2, "byre", "hand"]]},
	"et_mushroom_cellar": {"role": "bp_terrace", "lines": [["fungus_bed", 4, "fungus_bed", "hand"]]},
	"et_mine": {"role": "bp_collier", "lines": [["coal", 9, "mine_face", "hand"], ["iron_ore", 8, "mine_face", "hand"], ["nickel_ore", 3, "mine_face", "hand"]]},
	"et_quarry": {"role": "bp_collier", "lines": [["marble", 2, "quarry", "hand"], ["clay", 4, "quarry", "hand"]]},
	"et_kiln": {"role": "bp_collier", "lines": [["coke", 3, "charcoal_kiln", "hand"], ["brick", 3, "brick_kiln", "hand"]]},
	"et_lime_kiln": {"role": "bp_collier", "lines": [["lime", 3, "lime_kiln", "hand"]]},
	"et_kelp_kiln": {"role": "bp_collier", "lines": [["alkali", 1, "ash_works", "hand"], ["kelp_potash", 2, "ash_works", "hand"]]},
	"et_smithy": {"role": "bp_smith", "lines": [["iron_blast", 1, "blast_furnace", "water"], ["nickel", 1, "crucible_furnace", "hand"], ["nickel_steel", 4, "crucible_furnace", "hand"]]},
	"et_porcelain": {"role": "bp_smith", "lines": [["porcelain", 6, "porcelain_kiln", "hand"]]},
	"et_tile_works": {"role": "bp_smith", "lines": [["porcelain", 3, "porcelain_kiln", "hand"], ["brick", 3, "brick_kiln", "hand"]]},
	"et_printer": {"role": "bp_factor", "lines": [["books_print", 6, "print_press", "hand"]]},
	"et_paper_mill": {"role": "bp_factor", "lines": [["paper", 6, "paper_vat", "water"]]},
	"et_weaver": {"role": "bp_terrace", "lines": [["yarn", 3, "spinning_wheel", "hand"], ["cloth", 3, "loom", "hand"]]},
	"et_tannery": {"role": "bp_terrace", "lines": [["tanbark", 1, "field", "hand"], ["leather", 3, "tannery", "hand"]]},
	"et_brewhouse": {"role": "bp_terrace", "lines": [["sake", 6, "ferment_vat", "hand"]]},
	"et_bakehouse": {"role": "bp_factor", "lines": [["flour", 3, "quern", "hand"], ["bread", 1, "bread_oven", "hand"]], "shop": ["bread", "sweet_potato", "rice"]},
	"et_butcher": {"role": "bp_factor", "lines": [["butcher", 2, "butcher_block", "hand"]], "shop": ["meat", "fish", "sweet_potato"]},
	"et_fish_landing": {"role": "bp_mariner", "lines": [["fish", 6, "fishing_stage", "hand"]]},
	"et_ferry_landing": {"role": "bp_mariner", "lines": [["fish", 6, "fishing_stage", "hand"]]},
	"et_canal_landing": {"role": "bp_mariner", "lines": [["fish", 6, "fishing_stage", "hand"]]},
	"et_dock": {"role": "bp_mariner", "lines": [["timber", 3, "field", "hand"], ["boards", 3, "saw_pit", "hand"]]},
}
## what the works made here put on the table beside the tune's foods, and what the ships bring that no works here makes
## (kg a visit: the ovens' salt, the press's ink)
const FOOD_MADE := ["bread", "meat", "milk"]
const BROUGHT := {"ring:farport_night": {"salt": 24.0, "ink": 3.0}}
## the crowd's dress by role (godot/data/characters/godot_native_peoples.json: battered_isle, yonni)
const ROLE_DRESS := {"bp_rigger": ["battered_isle", "bp_kettle_hoist_rigger"], "bp_smith": ["battered_isle", "bp_crucible_nickel_smith"],
	"bp_collier": ["battered_isle", "bp_crucible_nickel_smith"], "bp_mariner": ["battered_isle", "bp_blockade_lugger_corsair"],
	"guard": ["battered_isle", "bp_blockade_lugger_corsair"], "bp_factor": ["battered_isle", "bp_nine_hull_syndic"],
	"bp_envoy": ["yonni", "sun_sabre_scabbard_envoy"], "bp_carter": ["battered_isle", "bp_kettle_hoist_rigger"],
	"bp_terrace": ["battered_isle", "bp_unmasked_rim_citizen"], "household": ["battered_isle", "bp_unmasked_rim_citizen"]}
const BOARDER_DRESS := [["eternian", "canal_gendarme"], ["eternian", "farport_guard"], ["eternian", "aux_arquebus_lancer"], ["eternian", "censor"]]
const CREOLE := ["Kik-a", "Tamo", "Ruè", "Qbo", "Hanu", "Sel-i", "Pio", "Mak-ta", "Ulè", "Fen", "Daro", "Kèo"]      # (the Farport creole's given names; the exiles' are the State's, the envoys' the Yonni's: person())
const SURNAMES := ["of the Bare Lintel", "Salt-Scar", "of the Nine Hulls", "Wash-Face", "of the Tuff Spring", "Crucible", "Hoist-Line", "of the Wrack Terrace",
	"Dark-Water", "Open-Letter", "Driftwood", "Kettle-Born"]

# ------------------------------------------------------------------------------------------------ state (Esper's names)
var laid: Dictionary = {}
var tune: Dictionary = {}
var gmeta: Dictionary = {}
var ground: RefCounted = null
var town: RefCounted = null
var crowd: Node3D = null
var places := {}
var place_ids: Array = []
var alias := {}                    # the tune's place id -> the lot's place id
var citizens: Array = []
var households: Array = []
var caravans: Array = []           # the ships (Esper's name, read by es_host)
var ships: Array = caravans
var ledger := {}
var money := {"treasury": 0.0, "opening": 0.0, "imported": 0.0, "exported": 0.0, "stolen": 0.0}
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "work_hours": 0.0,
	"produced": 0.0, "caravan_arrivals": 0, "caravan_trades": 0, "caravan_departures": 0, "rigged": 0, "outdoor": 0, "embodied_hidden": 0,
	"box_npcs_vis": 0, "min_camel_sep": 1e9, "hoist_runs": 0, "hoist_goods_up": 0.0, "hoist_goods_down": 0.0, "hoist_riders": 0,
	"hoist_waits": 0, "porter_trips": 0, "cart_trips": 0, "min_cart_sep": 1e9, "cart_clips": 0}
var clock_min := 0.0
var climate: RefCounted = null
var _felt := {}
var _acc_embody := 0.0
var _slot_to_cit := {}
var dead_layer: Node3D = null
var live_fights := true
var fight: Node = null
var fight_party: Node3D = null
var _viewer := Vector3(INF, INF, INF)
var _in_frame := false
var _blend := {}
const BLEND_S := 1.4
var _pool_groups := {}
var _last_hour_bucket := -1
var _last_day_bucket := -1
var seed := 20261202
var goods: Array = []
var food: Array = []
var roles := {}                    # role id -> the tune's role
var lines := {}                    # line id -> the tune's trade line
var ships_view: Node3D = null      # bp_ships.gd: the ships, the cutter and the carts drawn
var landings_enabled := true

# ================================================================================================================ setup
func setup_simulation(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	town = p_town
	ground = p_ground
	crowd = p_crowd
	var t := Time.get_ticks_msec()
	var tl: Variant = town.get("laid") if town != null else null
	laid = (tl as Dictionary).duplicate(true) if tl is Dictionary and not (tl as Dictionary).is_empty() else _load_json(DATA_DIR + "battered-port-laid.json")
	if not (tl is Dictionary) or (tl as Dictionary).is_empty():
		# standalone (no town): the systemic venues the town lays on load (bp_town.gd VENUE_LOTS) are laid here the same
		var have := {}
		for L_v: Variant in (laid.get("lots", []) as Array):
			have[str((L_v as Dictionary)["id"])] = true
		for V_v: Variant in ((load("res://battered_port/bp_town.gd") as GDScript).get_script_constant_map()["VENUE_LOTS"] as Array):
			if not have.has(str((V_v as Dictionary)["id"])):
				(laid["lots"] as Array).append((V_v as Dictionary).duplicate(true))
	tune = _load_json(DATA_DIR + "bp-sim.json")
	gmeta = ground.get("meta") if ground != null and ground.get("meta") is Dictionary else {}
	# (es_dead.gd lays its burial ground and pit out from the laid town's centre and its "river" gate: the rim's, away from
	# the Kettle; the Kettle's own centre is kept as kettle_v)
	kettle_v = Vector2(float((laid.get("centre", [0, 90]) as Array)[0]), float((laid.get("centre", [0, 90]) as Array)[1]))
	laid["centre"] = [-120.0, -560.0]
	laid["gates"] = [{"id": "bp.rim_gate", "role": "river", "x": -360.0, "z": -760.0}]
	goods = (tune.get("goods", []) as Array).duplicate()
	for g: String in PRICE:
		if not goods.has(g):
			goods.append(g)
	var econ: Dictionary = (tune.get("economies", [{}]) as Array)[0] if not (tune.get("economies", []) as Array).is_empty() else {}
	food = ((econ.get("meal", {}) as Dictionary).get("foods", ["sweet_potato", "taro", "fish", "wheat", "rice", "alecap"]) as Array).duplicate()
	for r_v: Variant in (tune.get("roles", []) as Array):
		roles[str((r_v as Dictionary)["id"])] = r_v
	for l_v: Variant in (tune.get("trades", []) as Array):
		lines[str((l_v as Dictionary)["id"])] = l_v
	food.append_array(FOOD_MADE)
	for lid: String in BROUGHT:
		if lines.has(lid):
			for bg: String in BROUGHT[lid]:
				(lines[lid]["inn"] as Array).append(bg)
				lines[lid]["expect"]["battered_port"][bg] = float(BROUGHT[lid][bg])
	climate = EsperClimate.new()
	metrics["climate_loaded"] = _load_climate()
	_build_nav()
	metrics["ms_nav"] = Time.get_ticks_msec() - t
	t = Time.get_ticks_msec()
	_register_places()
	_setup_hoists()
	_lay_containers()
	_setup_band()
	_populate()
	_seed_stocks()
	_open_money()
	_register_goods_as_items()
	_setup_carts()
	reset_ledger()
	dead_layer = EsDead.new()
	add_child(dead_layer)
	dead_layer.call("setup", self)
	metrics["ms_people"] = Time.get_ticks_msec() - t
	ships_view = BpShips.new()
	add_child(ships_view)
	ships_view.call("setup", self)
	_configure_pool()
	t = Time.get_ticks_msec()
	clock_min = day * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_due_cursor = int(floor(clock_min / SLICE_MIN))
	for c_v: Variant in citizens:
		(c_v as Dictionary)["nt"] = clock_min
		_choose_task(c_v as Dictionary)
	for c_v: Variant in citizens:
		_arrive_now(c_v as Dictionary)
	metrics["ms_warm"] = Time.get_ticks_msec() - t
	_spawn_due_ships(true)
	_plan_raid_day(_last_day_bucket)
	_news_ready()
	metrics["population"] = citizens.size()


var kettle_v := Vector2(0, 90)


func _load_json(path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(path)
	var d: Variant = JSON.parse_string(txt) if txt != "" else null
	return d if d is Dictionary else {}


## the air where the town stands: the battered-isle region's temperature (godot/data/battered-isle/temp.png, r * 255 - 90)
func _load_climate() -> bool:
	var meta := _load_json("res://data/battered-isle/meta.json")
	var img := Image.new()
	if meta.is_empty() or img.load("res://data/battered-isle/temp.png") != OK:
		climate.set("base_c", 24.0)
		return false
	var bx: Array = meta.get("box_px", [0, 0, 0, 0])
	var ix := clampi(int(round(SITE_PX.x - float(bx[0]))), 0, img.get_width() - 1)
	var iz := clampi(int(round(SITE_PX.y - float(bx[1]))), 0, img.get_height() - 1)
	climate.set("base_c", img.get_pixel(ix, iz).r * 255.0 - 90.0)
	climate.set("loaded", true)
	return true


func _h(a: int, b: int, c: int = 0) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 0xFFFFFF) / float(0xFFFFFF)


func height_at(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z)) if ground != null else 0.0


# ================================================================================================================ navigation
## the walk graph (krator/sim/town/ktown_walk.gd, 12 m cells): a node's tag is its tier ("rim", "cove", "stair",
## "tunnel"); its y where it is off the ground (NAN on it) and the way it lies on are kept here; edges [j, cost, kind
## ("walk", "stair", "tunnel", "hoist:<i>")]
var walk = KTownWalk.new(12.0)
var places_reg = KTownPlaces.new(places, place_ids)
var nav_y := PackedFloat32Array()
var nav_way := PackedInt32Array()
var nav_w := PackedFloat32Array()
const TIER_OK := {"rim": ["rim"], "cove": ["cove", "tunnel"], "tunnel": ["tunnel", "cove"], "stair": ["stair"]}


static func _v3(p: Vector2) -> Vector3:
	return Vector3(p.x, 0.0, p.y)


## a node's place on the flat
func nav_pt(i: int) -> Vector2:
	var v: Vector3 = walk.pos[i]
	return Vector2(v.x, v.z)


func nav_tier(i: int) -> String:
	return walk.tag[i]


func _nav_add(p: Vector2, tier: String, way: int, w: float, y: float = NAN) -> int:
	var hit: int = walk.within(_v3(p), 1.5, tier, true)
	if hit >= 0:
		return hit
	var id: int = walk.add(_v3(p), tier)
	nav_y.append(y)
	nav_way.append(way)
	nav_w.append(w)
	return id


func _nav_link(a: int, b: int, kind: String = "walk", cost: float = -1.0) -> void:
	walk.link(a, b, kind, cost)


## a way resampled every `step` metres along its length, its points linked in order
func _nav_way(pts: Array, tier: String, way: int, w: float, step: float, ys: Array = []) -> Array:
	var ids: Array = []
	var P: Array = []
	for p_v: Variant in pts:
		P.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
	if P.size() < 2:
		return ids
	var kind := "stair" if tier == "stair" else ("tunnel" if tier == "tunnel" else "walk")
	var acc := 0.0
	var next_at := 0.0
	for i in range(P.size() - 1):
		var a: Vector2 = P[i]
		var b: Vector2 = P[i + 1]
		var sl: float = a.distance_to(b)
		var ya: float = float(ys[i]) if i < ys.size() else NAN
		var yb: float = float(ys[i + 1]) if i + 1 < ys.size() else NAN
		while next_at <= acc + sl + 1e-6:
			var f: float = (next_at - acc) / maxf(sl, 1e-6)
			ids.append(_nav_add(a.lerp(b, f), tier, way, w, lerpf(ya, yb, f) if not is_nan(ya) else NAN))
			next_at += step
		acc += sl
	var last := _nav_add(P[-1], tier, way, w, float(ys[-1]) if not ys.is_empty() else NAN)
	if ids.is_empty() or int(ids[-1]) != last:
		ids.append(last)
	for i in range(ids.size() - 1):
		var a2: int = ids[i]
		var b2: int = ids[i + 1]
		_nav_link(a2, b2, kind, nav_pt(a2).distance_to(nav_pt(b2)) * (STAIR_COST if kind == "stair" else 1.0))
	return ids


func _nearest_tier(p: Vector2, tiers: Array, not_id: int = -1, way_not: int = -9) -> int:
	var best := -1
	var bd := 1e18
	for i in range(walk.size()):
		if i == not_id or not tiers.has(nav_tier(i)) or (way_not != -9 and nav_way[i] == way_not):
			continue
		var d: float = nav_pt(i).distance_squared_to(p)
		if d < bd:
			bd = d
			best = i
	return best


func _build_nav() -> void:
	var wi := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var cls: String = str(w.get("cls", ""))
		var tier: String = str(w.get("tier", "rim"))
		if cls == "stair":
			var ids := _nav_way(w["pts"], "stair", wi, float(w.get("w", 3.5)), 10.0, w.get("ys", []))
			_nav_link(int(ids[0]), _nearest_tier(nav_pt(int(ids[0])), ["rim"]), "walk")
			_nav_link(int(ids[-1]), _nearest_tier(nav_pt(int(ids[-1])), ["cove"]), "walk")
		elif cls == "tunnel":
			var ids2 := _nav_way(w["pts"], "tunnel", wi, float(w.get("w", 3.5)), 10.0, w.get("ys", []))
			_nav_link(int(ids2[0]), _nearest_tier(nav_pt(int(ids2[0])), ["cove"], int(ids2[0])), "walk")
			# and at its far end: joined at its mouth only, the passage led nowhere, and the vault's shore (hoists 1 and 2)
			# was reached from the quay up a hoist, across the rim and down another, five hours (C6a)
			var far_n := _nearest_tier(nav_pt(int(ids2[-1])), ["cove"], int(ids2[-1]))
			var far_d: float = nav_pt(far_n).distance_to(nav_pt(int(ids2[-1]))) if far_n >= 0 else INF
			metrics["tunnel_ends"] = str(metrics.get("tunnel_ends", "")) + " %.0f m" % far_d
			if far_d < 30.0:
				_nav_link(int(ids2[-1]), far_n, "walk")
		else:
			_nav_way(w["pts"], "rim" if tier == "rim" else "cove", wi, float(w.get("w", 6.0)), 12.0)
		wi += 1
	for tk: Array in RIM_TRACKS:
		_nav_way(tk, "rim", wi, 4.0, 12.0)
		wi += 1
	# where two ways cross or meet: nodes of different ways within 8.5 m on one tier are joined
	var joins := 0
	for i in range(walk.size()):
		var ti: String = nav_tier(i)
		if ti != "rim" and ti != "cove":
			continue
		for j: int in walk.around(walk.pos[i], 8.5):
			if j > i and nav_tier(j) == ti and nav_way[j] != nav_way[i]:
				_nav_link(i, j)
				joins += 1
	metrics["nav_joins"] = joins
	metrics["rim_ends_joined"] = _join_dead_ends()
	# the hoists: a node at each cradle's foot and head, joined by the lift
	var hi := 0
	for h_v: Variant in ((laid.get("extras", {}) as Dictionary).get("hoists", []) as Array):
		var h: Dictionary = h_v
		var b: Dictionary = h["bottom"]
		var tp: Dictionary = h["top"]
		var bn := _nav_add(Vector2(float(b["x"]), float(b["z"])), "cove", -10 - hi, 4.0, 3.8)
		var tn := _nav_add(Vector2(float(tp["x"]), float(tp["z"])), "rim", -20 - hi, 4.0, float(tp.get("y", 110.0)))
		_nav_link(bn, _nearest_tier(nav_pt(bn), ["cove"], bn), "walk")
		_nav_link(tn, _nearest_tier(nav_pt(tn), ["rim"], tn), "walk")
		_nav_link(bn, tn, "hoist:%d" % hi, HOIST_COST_M)
		hi += 1
	# a way left apart from the rest of its tier (a lane end short of the street) is joined to the nearest of the main part
	metrics["nav_bridged"] = walk.join_all(TIER_OK)
	# the cove's ways in pieces joined only through the hoists: the vault's shore with hoists 1 and 2 lay 67-77 m from the
	# quay as the crow flies and five hours round by the rim (a rigger feeding hoist 1 walked four hours; C6a). Each piece
	# the cove's walks (stairs and hoists left out) do not join to its largest is joined at its nearest pair of nodes, if
	# that gap is COVE_GAP_MAX or less (a missed meeting of two ways, not a way across the water); the gaps are reported
	metrics["cove_gaps"] = walk.join_pieces(TIER_OK["cove"], ["walk"], COVE_GAP_MAX)
	metrics["nav_nodes"] = walk.size()


## a rim way that stops short of the next street over clear ground is walked on to it (the kiln row stops 16 m from the
## mid-rim street: its people were three hours' walk from the mine they see from their doors)
const RIM_END_MAX := 35.0
## tracks the town walks that the laid ways do not have: the ore track, from the outer ring's end past the mine to the kiln row
const RIM_TRACKS := [[[525.0, -375.0], [521.0, -330.0], [524.0, -308.0], [495.0, -275.0]]]


## each end of a rim way joined to the nearest node of another within RIM_END_MAX, no lot between -> how many
func _join_dead_ends() -> int:
	var n := 0
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("tier", "rim")) != "rim" or str(w.get("cls", "")) in ["stair", "tunnel"]:
			continue
		for e: Array in [w["pts"][0], w["pts"][-1]]:
			var at := Vector2(float(e[0]), float(e[1]))
			var a := _nearest_tier(at, ["rim"])
			var b := _nearest_tier(at, ["rim"], a, nav_way[a])
			if a < 0 or b < 0 or nav_pt(b).distance_to(at) > RIM_END_MAX or _lot_between(at, nav_pt(b)):
				continue
			_nav_link(a, b)
			n += 1
	return n


## does a lot's box stand on the line a-b (asked before the lots are registered: read from the laid lots)
func _lot_between(a: Vector2, b: Vector2) -> bool:
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var c := Vector2(float(L["x"]), float(L["z"]))
		if str(L.get("tier", "rim")) != "rim" or Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) > 20.0:
			continue
		var ry: float = float(L.get("ry", 0.0))
		for k in range(21):
			var q: Vector2 = a.lerp(b, float(k) / 20.0) - c
			if absf(q.x * cos(ry) - q.y * sin(ry)) < float(L.get("w", 8.0)) * 0.5 and absf(q.x * sin(ry) + q.y * cos(ry)) < float(L.get("d", 8.0)) * 0.5:
				return true
	return false


const COVE_GAP_MAX := 40.0


## the nearest node of a tier to a point (cached by the metre: doors, spots and beds come back again and again)
func nearest_nav(p: Vector2, tier: String = "rim") -> int:
	return walk.nearest_cached(_v3(p), TIER_OK.get(tier, [tier]))


const CART_HALF_W := 0.55


## does a cart's body (CART_HALF_W either side of its line, `lane` off the way's middle to its right) run into a lot
## along this line (`both`: going either way)
func _line_clips(pa: Vector2, pb: Vector2, both: bool = true, lane: float = 0.0) -> bool:
	var d: Vector2 = pb - pa
	var L: float = d.length()
	var u: Vector2 = Vector2(-d.y, d.x) / maxf(L, 1e-6)
	var n: int = maxi(1, int(ceil(L / 1.0)))
	var offs: Array = [lane - CART_HALF_W, lane, lane + CART_HALF_W]
	if both and lane != 0.0:
		offs.append_array([-lane - CART_HALF_W, -lane, -lane + CART_HALF_W])
	for k in range(n + 1):
		var q: Vector2 = pa.lerp(pb, float(k) / float(n))
		for o: float in offs:
			if building_clip_at(q + u * o):
				return true
	return false


var _narrow := {}


## the lane a cart keeps on a stretch: to the right of the middle, or the middle itself where the way is too tight
## between the lots for two (single file there)
func _lane_for(pa: Vector2, pb: Vector2) -> float:
	var key := Vector4i(int(round(pa.x * 4.0)), int(round(pa.y * 4.0)), int(round(pb.x * 4.0)), int(round(pb.y * 4.0)))
	if not _narrow.has(key):
		_narrow[key] = 0.0 if _line_clips(pa, pb, false, CART_LANE) else CART_LANE
	return float(_narrow[key])


## a cart's route on the rim's ways, from a to b ([] when there is none)
func cart_route(a: Vector2, b: Vector2) -> Array:
	var na := nearest_nav(a, "rim")
	var nb := nearest_nav(b, "rim")
	if na < 0 or nb < 0:
		return []
	var ids: PackedInt32Array = walk.tree_ids(na, nb)
	if ids.is_empty():
		return []
	# straight from each to the next where that is clear, and round the lots by their corners where it is not: a door on
	# the far side of its building from the street, or a street that runs over a lot (a node in a lot is passed by)
	var stops: Array = []
	for u: int in ids:
		if not _line_clips(nav_pt(u), nav_pt(u), false, 0.0):
			stops.append(nav_pt(u))
	stops.append(b)
	var out: Array = [a]
	for w: Vector2 in stops:
		out.append_array(_clear_hop(out[-1], w)["via"])
		out.append(w)
	return out


const HOP_CORNER := 0.8            # a waypoint's distance off a lot's corner, both ways
const HOP_REACH := 45.0            # the lots looked at: their centres within this of the straight hop
const HOP_TRIES := 200             # the lines tried before a hop is given up
var _hops := {}


## the hop p -> q round the lots it would cut: {ok, via: the waypoints between}. The shortest way by the lots' corners
## (a cart's body clear on every line of it), kept a pair of ends; ok false (and no waypoints) when there is none
func _clear_hop(p: Vector2, q: Vector2) -> Dictionary:
	if q < p:                                     # (one answer for both ways of it)
		var back: Dictionary = _clear_hop(q, p)
		var via: Array = (back["via"] as Array).duplicate()
		via.reverse()
		return {"ok": back["ok"], "via": via}
	var key := Vector4i((Vector4(p.x, p.y, q.x, q.y) * 20.0).round())
	if not _hops.has(key):
		_hops[key] = _find_hop(p, q)
	return _hops[key]


func _find_hop(p: Vector2, q: Vector2) -> Dictionary:
	if p.distance_to(q) < 0.01 or not _line_clips(p, q, false, 0.0):
		return {"ok": true, "via": []}
	if _line_clips(p, p, false, 0.0) or _line_clips(q, q, false, 0.0):
		return {"ok": false, "via": []}
	var at: Array = [p, q]
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if _seg_dist(Vector2(float(L["x"]), float(L["z"])), p, q) > HOP_REACH:
			continue
		var hw: float = float(L.get("w", 8.0)) * 0.5 + HOP_CORNER
		var hd: float = float(L.get("d", 8.0)) * 0.5 + HOP_CORNER
		for k: Vector2 in [Vector2(hw, hd), Vector2(-hw, hd), Vector2(-hw, -hd), Vector2(hw, -hd)]:
			var w: Vector2 = _lot_local(L, k.x, k.y)
			if not building_clip_at(w, -CART_HALF_W):
				at.append(w)
	# the shortest first, a line tried only when its turn comes: [length by it to the end, length to its far end, from, to]
	var longest: float = 3.0 * p.distance_to(q) + 80.0
	var open: Array = [[p.distance_to(q), 0.0, -1, 0]]
	var came := {}
	var tries := 0
	while not open.is_empty() and tries < HOP_TRIES:
		var e: Array = KTownWalk.heap_pop(open)
		var n: int = e[3]
		if came.has(n):
			continue
		if int(e[2]) >= 0:
			tries += 1
			if _line_clips(at[int(e[2])], at[n], false, 0.0):
				continue
		came[n] = int(e[2])
		if n == 1:
			var via: Array = []
			var u: int = came[1]
			while u > 0:
				via.push_front(at[u])
				u = came[u]
			return {"ok": true, "via": via}
		for m in range(1, at.size()):
			if came.has(m):
				continue
			var g: float = float(e[1]) + (at[n] as Vector2).distance_to(at[m])
			var f: float = g + (at[m] as Vector2).distance_to(q)
			if f < longest:
				KTownWalk.heap_push(open, [f, g, n, m])
	return {"ok": false, "via": []}


func _edge_kind(a: int, b: int) -> String:
	return walk.edge_kind(a, b)


## a route from a (on tier ta) to b (on tier tb): {pts, ys, kinds (one a segment), tiers (one a point), ok}
func find_route(a: Vector2, b: Vector2, ta: String = "rim", tb: String = "rim", ya: float = NAN, yb: float = NAN) -> Dictionary:
	var na := nearest_nav(a, ta)
	var nb := nearest_nav(b, tb)
	var out := {"pts": [a], "ys": [ya], "kinds": ["walk"], "tiers": [ta], "ok": true}
	if na < 0 or nb < 0:
		metrics["route_failures"] += 1
		out["ok"] = false
		(out["pts"] as Array).append(b)
		(out["ys"] as Array).append(yb)
		(out["kinds"] as Array).append("walk")
		(out["tiers"] as Array).append(tb)
		return out
	var tree: PackedInt32Array = walk.tree_to(nb)
	metrics["trees"] = int(walk.metrics["trees"])
	if tree[na] < 0:
		metrics["route_failures"] += 1
		out["ok"] = false
		(out["pts"] as Array).append(b)
		(out["ys"] as Array).append(yb)
		(out["kinds"] as Array).append("walk")
		(out["tiers"] as Array).append(tb)
		return out
	var mid: Array = _route_mid(na, nb, tree)
	(out["pts"] as Array).append_array(mid[0])
	(out["ys"] as Array).append_array(mid[1])
	(out["tiers"] as Array).append_array(mid[2])
	(out["kinds"] as Array).append_array(mid[3])
	(out["pts"] as Array).append(b)
	(out["ys"] as Array).append(yb)
	(out["kinds"] as Array).append("walk")
	(out["tiers"] as Array).append(tb)
	return out


var _mids := {}
const ROUTE_TOL := 0.35            # a corner dropped from a route if the straight line passes within this of it


## the nodes of a route between two nav nodes [pts, ys, tiers, kinds], cached, with the corners that do not turn dropped
## (kept: where the kind of way or the tier changes, the stair's and the passage's heights, the hoists' ends)
func _route_mid(na: int, nb: int, tree: PackedInt32Array) -> Array:
	var key := na * 65536 + nb
	if _mids.has(key):
		return _mids[key]
	var P: Array = []
	var Y: Array = []
	var T: Array = []
	var K: Array = []
	var u := na
	var prev := -1
	var guard := 0
	while guard < 20000:
		guard += 1
		P.append(nav_pt(u))
		Y.append(nav_y[u])
		T.append(nav_tier(u))
		K.append("walk" if prev < 0 else _edge_kind(prev, u))
		if u == nb:
			break
		prev = u
		u = tree[u]
	var keep: Array = [0]
	var n := P.size()
	for i in range(1, n - 1):
		var must: bool = str(K[i]) != str(K[i + 1]) or str(T[i]) != str(T[i + 1]) or str(T[i]) != str(T[i - 1]) or not is_nan(float(Y[i])) or str(K[i]) != "walk"
		if not must:
			var a: Vector2 = P[int(keep[-1])]
			var c: Vector2 = P[i + 1]
			for j in range(int(keep[-1]) + 1, i + 1):
				if _seg_dist(P[j], a, c) > ROUTE_TOL:
					must = true
					break
		if must:
			keep.append(i)
	if n > 1:
		keep.append(n - 1)
	var out: Array = [[], [], [], []]
	for idx: int in keep:
		(out[0] as Array).append(P[idx])
		(out[1] as Array).append(Y[idx])
		(out[2] as Array).append(T[idx])
		(out[3] as Array).append(K[idx])
	_mids[key] = out
	return out


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 1e-9:
		return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))


# ================================================================================================================ places
func _add_place(id: String, spec: Dictionary) -> Dictionary:
	var p: Dictionary = {"id": id, "kind": spec.get("kind", "house"), "acts": spec.get("acts", []), "hours": spec.get("hours", [0, 24]),
		"posts": int(spec.get("posts", 0)), "workers": [], "residents": [], "beds": [], "rent_beds": int(spec.get("rent_beds", 0)),
		"outdoor": bool(spec.get("outdoor", false)), "shop": spec.get("shop", []), "recipe": {}, "lines": [], "hold": [], "keep": {}, "specs": spec.get("lines", []), "role": str(spec.get("role", "")),
		"store": bool(spec.get("store", false)), "stock": {}, "cash": 0.0, "door": Vector2.ZERO, "centre": Vector2.ZERO, "spots": [], "taken": {},
		"key": spec.get("key", ""), "tier": str(spec.get("tier", "rim")), "y": float(spec.get("y", NAN)), "name": str(spec.get("name", ""))}
	places[id] = p
	place_ids.append(id)
	return p


func _lot_door(L: Dictionary, out_m: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + sin(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m), float(L["z"]) + cos(ry) * (float(L.get("d", 8.0)) * 0.5 + out_m))


func _lot_local(L: Dictionary, u: float, v: float) -> Vector2:
	var ry: float = float(L.get("ry", 0.0))
	return Vector2(float(L["x"]) + u * cos(ry) + v * sin(ry), float(L["z"]) - u * sin(ry) + v * cos(ry))


var _lot_grid := {}               # 20 m cells -> lots (the cart clip check)


func _register_places() -> void:
	var tp_by_lot := {}
	for tp_v: Variant in (tune.get("places", []) as Array):
		var tp: Dictionary = tp_v
		var on: Variant = tp.get("on", null)
		if on is Dictionary and float((on as Dictionary).get("d", 99.0)) <= 30.0 and not str(tp["id"]).begins_with("bp.home."):
			tp_by_lot[str((on as Dictionary)["lot"])] = tp
	var shop_food: Array = food.filter(func(g: String) -> bool: return not FOOD_MADE.has(g))
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var key: String = str(L["key"])
		var spec: Dictionary = (LOT_KIND.get(str(L.get("kind", "")), LOT_KIND["dwelling-single"]) as Dictionary).duplicate(true)
		spec["key"] = key
		spec["tier"] = "cove" if str(L.get("tier", "rim")) == "cove" else "rim"
		spec["name"] = str(L.get("role", "")) if L.get("role", null) != null else ""
		if str(L.get("district", "")) == "D7":
			spec["y"] = float(L.get("y", 3.2))
		if str(spec.get("shop", "")) == "food":
			spec["shop"] = shop_food + (["milk"] if key == "et_tea_house" else [])
		elif not (spec.get("shop", []) is Array):
			spec["shop"] = []
		# (the cove's butchers sell only: no beast is walked down the stair)
		if LINES.has(key) and not (key == "et_butcher" and spec["tier"] == "cove"):
			var W: Dictionary = LINES[key]
			spec["lines"] = W["lines"]
			spec["role"] = W["role"]
			spec["posts"] = 0
			for ln_v: Variant in (W["lines"] as Array):
				spec["posts"] = int(spec["posts"]) + int((ln_v as Array)[1])
			if W.has("shop"):
				spec["shop"] = (W["shop"] as Array).duplicate()
			if str(spec["kind"]) == "harbor":
				spec["kind"] = "works"
				spec["outdoor"] = true
		if key == "et_granary" or key == "et_warehouse":
			spec["kind"] = "store"
			spec["store"] = true
			spec["role"] = "bp_rigger" if spec["tier"] == "cove" else "bp_factor"
		if key == "et_market_hall":
			spec = {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [6, 22], "posts": 8, "outdoor": true, "role": "bp_factor",
				"shop": shop_food + ["bread", "meat", "milk", "tea", "sail_hemp"], "key": key, "tier": spec["tier"], "name": spec["name"]}
		if key == "et_inn":
			spec["rent_beds"] = 8
			spec["acts"] = ["SLEEP", "EAT", "DRINK", "SOCIALIZE", "WORK"]
		if key == "et_barracks" or key == "et_wall_tower" or key == "et_gate":
			spec["kind"] = "guard"
			spec["role"] = "guard"
			spec["acts"] = ["WORK"]
			spec["posts"] = 8
			spec["hours"] = [0, 24]
		var p := _add_place(str(L["id"]), spec)
		p["door"] = _lot_door(L, 1.2)
		p["centre"] = Vector2(float(L["x"]), float(L["z"]))
		p["lot"] = L
		# the tune's place on this lot: its name, store, recipe and the role's posts
		if tp_by_lot.has(str(L["id"])):
			var tp: Dictionary = tp_by_lot[str(L["id"])]
			alias[str(tp["id"])] = str(L["id"])
			p["name"] = str(tp.get("name", p["name"]))
			p["bp"] = str(tp["id"])
			var st: Variant = tp.get("store", null)
			# (its warehouses; a works' own floor is no store of the town's, or nothing is carried to it or from it)
			if st is Dictionary and str(tp.get("kind", "")) != "works":
				p["store"] = true
				p["cap"] = float((st as Dictionary).get("cap", 4000))
				p["open_stock"] = ((st as Dictionary).get("stock", {}) as Dictionary).duplicate()
			match str(tp.get("kind", "")):
				"harbor":
					p["kind"] = "harbor"
					p["outdoor"] = true
					p["role"] = "bp_rigger"
					p["acts"] = ["WORK", "SOCIALIZE"]
					p["hours"] = [0, 24]
				"market":
					p["kind"] = "market"
				"civic":
					p["kind"] = "civic"
					p["role"] = "bp_envoy"
					p["acts"] = ["WORK", "SOCIALIZE", "BUY"]
		var people: int = int(L.get("people", 0))
		var bw: float = float(L.get("w", 8.0)) * 0.36
		var bd: float = float(L.get("d", 8.0)) * 0.36
		var nb: int = people + int(p["rent_beds"])
		for b in range(nb):
			var u: float = -bw + 2.0 * bw * fposmod(float(b) * 0.618, 1.0)
			var v: float = -bd + 2.0 * bd * float(b % 5) / 4.0
			(p["beds"] as Array).append(_lot_local(L, u, v))
		# spots: an open place's within its ground; a hall's on the apron before its door; inside otherwise
		var outdoor: bool = bool(p["outdoor"])
		var hall_apron: bool = str(p["kind"]) in ["market", "civic"]
		for s in range(maxi(4, int(p["posts"]) + 4)):
			var u2: float = (fposmod(float(s) * 0.754, 1.0) - 0.5) * float(L.get("w", 8.0)) * (0.8 if outdoor and not hall_apron else 0.5)
			var v2: float = (fposmod(float(s) * 0.381, 1.0) - 0.5) * float(L.get("d", 8.0)) * (0.8 if outdoor and not hall_apron else 0.5)
			if hall_apron:
				v2 = float(L.get("d", 8.0)) * 0.5 + 2.0 + fposmod(float(s) * 0.381, 1.0) * 5.0
			(p["spots"] as Array).append(_lot_local(L, u2, v2))
		var gk := Vector2i(int(floor(float(L["x"]) / 20.0)), int(floor(float(L["z"]) / 20.0)))
		for dx in range(-2, 3):
			for dz in range(-2, 3):
				var kk := gk + Vector2i(dx, dz)
				if not _lot_grid.has(kk):
					_lot_grid[kk] = []
				(_lot_grid[kk] as Array).append(L)
	# the roles' posts (bp-sim.json): at least as many hands at each post as the tune names
	for r_v: Variant in roles.values():
		for ps_v: Variant in ((r_v as Dictionary).get("posts", []) as Array):
			var pid: String = str(alias.get(str((ps_v as Dictionary)["place"]), ""))
			if pid != "" and places.has(pid):
				var p2: Dictionary = places[pid]
				p2["posts"] = maxi(int(p2["posts"]), int((ps_v as Dictionary).get("actors", 0)))
				p2["role"] = str((r_v as Dictionary)["id"])
				if not (p2["acts"] as Array).has("WORK"):
					(p2["acts"] as Array).append("WORK")
	for id_l: String in place_ids:
		_place_lines(places[id_l])
	_quay_id = str(alias.get("bp.stop.kettle", ""))
	_vault_id = str(alias.get("bp.wh.vault", ""))
	_rimwh_id = str(alias.get("bp.wh.rim", ""))
	_granary_id = str(alias.get("bp.wh.granary", ""))
	if _quay_id != "":
		(places[_quay_id] as Dictionary)["store"] = true
	# a landing's places: the target (the guards' line) and the hoist crews' line
	for id2: String in ["bp.raid.target", "bp.raid.wall"]:
		var rp := _add_place(id2, {"kind": "raid", "acts": [], "hours": [0, 24], "outdoor": true, "tier": "cove"})
		rp["door"] = Vector2(0, -130)
		rp["centre"] = rp["door"]


## a works' lines from the registry (KTownLines.place), gated by the polity's techs, their posts grown to the hands the tune
## names for it; `recipe` the works seen whole: its outside inputs and its outputs an hour at full posts
var _reg: RefCounted = null
var _techs: Array = []
func _place_lines(p: Dictionary) -> void:
	var specs: Array = p["specs"]
	p.erase("specs")
	if specs.is_empty():
		return
	if _reg == null:
		_reg = KTownRegistry.shared()
		_techs = _reg.call("techs", POLITY)
	var n := 0
	for ln: Array in specs:
		n += int(ln[1])
	if int(p["posts"]) > n:
		var grown: Array = []
		for ln2: Array in specs:
			var g2: Array = ln2.duplicate()
			g2[1] = int(ceil(float(ln2[1]) * float(p["posts"]) / float(n)))
			grown.append(g2)
		specs = grown
	var got: Dictionary = KTownLines.place(_reg, {"region": POLITY, "techs": _techs}, specs, NAMES)
	for why: String in got["refused"]:
		push_warning("battered port: %s cannot run %s" % [p["id"], why])
		metrics["gate_refused"] = (metrics.get("gate_refused", []) as Array) + ["%s:%s" % [p["id"], why]]
	p["lines"] = got["lines"]
	if not (got["lines"] as Array).is_empty():
		p["recipe"] = {"in": got["in"], "out": got["out"]}


var _quay_id := ""
var _vault_id := ""
var _rimwh_id := ""
var _granary_id := ""


## is a point inside a lot's footprint (less a margin): the carts' clip check
func building_clip_at(p: Vector2, margin: float = 0.3) -> bool:
	return building_clip_lot(p, margin) != ""


## the id of the lot whose box (less `margin`) holds p, or "" (cart_audit counts its clips by lot)
func building_clip_lot(p: Vector2, margin: float = 0.3) -> String:
	var k := Vector2i(int(floor(p.x / 20.0)), int(floor(p.y / 20.0)))
	for L_v: Variant in _lot_grid.get(k, []):
		var L: Dictionary = L_v
		var ry: float = float(L.get("ry", 0.0))
		var dx: float = p.x - float(L["x"])
		var dz: float = p.y - float(L["z"])
		var u: float = dx * cos(ry) - dz * sin(ry)
		var v: float = dx * sin(ry) + dz * cos(ry)
		if absf(u) < float(L.get("w", 8.0)) * 0.5 - margin and absf(v) < float(L.get("d", 8.0)) * 0.5 - margin:
			return str(L.get("id", "?"))
	return ""


# ================================================================================================================ the hoists
var hoists: Array = []
var _hoist_seats := {}            # "<hoist>:<slot>:<dir>" -> riders booked


func _setup_hoists() -> void:
	var hi := 0
	for h_v: Variant in ((laid.get("extras", {}) as Dictionary).get("hoists", []) as Array):
		var h: Dictionary = h_v
		var b := Vector2(float((h["bottom"] as Dictionary)["x"]), float((h["bottom"] as Dictionary)["z"]))
		var t := Vector2(float((h["top"] as Dictionary)["x"]), float((h["top"] as Dictionary)["z"]))
		var foot := _add_place("bp.hoist.%d.foot" % hi, {"kind": "hoist", "acts": ["WORK"], "hours": [0, 24], "posts": 3, "outdoor": true, "role": "bp_rigger", "tier": "cove", "name": str(h.get("name", "a hoist")) + " (foot)"})
		foot["door"] = b + Vector2(0, 6)
		foot["centre"] = b
		for s in range(6):
			(foot["spots"] as Array).append(b + Vector2(-5.0 + 2.0 * s, 7.0 + 1.2 * float(s % 2)))
		var top := _add_place("bp.hoist.%d.top" % hi, {"kind": "hoist", "acts": ["WORK"], "hours": [0, 24], "posts": 2, "outdoor": true, "role": "bp_rigger", "tier": "rim", "name": str(h.get("name", "a hoist")) + " (head)"})
		top["door"] = t + Vector2(0, -6)
		top["centre"] = t
		top["store"] = false
		for s in range(4):
			(top["spots"] as Array).append(t + Vector2(-3.0 + 2.0 * s, -7.0))
		hoists.append({"i": hi, "id": str(h.get("id", "hoist_%d" % hi)), "name": str(h.get("name", "")), "bottom": b, "top": t, "y0": 3.8,
			"y1": float((h["top"] as Dictionary).get("y", 110.0)), "foot": foot["id"], "head": top["id"], "phase": float(hi) * 0.9, "next": 0.0,
			"flight": [], "runs": 0, "landed": {}, "claimed_feed": 0.0, "claimed_unfeed": 0.0,
			# (its cradle as a carrier on the order book: kind "hoist", between its two ends, HOIST_GOODS a run each way)
			"cr": KTownCarry.carrier("hoist", str(h.get("id", "hoist_%d" % hi)), {"cap_kg": HOIST_GOODS, "ends": [foot["id"], top["id"]]})})
		hi += 1


## the seat the last _hoist_board booked, and how many cradles on from the next it is (where the rider waits and stands)
var _last_seat := 0
var _last_wait := 0


## where seat `k` stands in a cradle or at a hoist's foot, off the cradle's point: a sunflower 0.4 m apart (30 seats in
## some 2.2 m), so the riders of one cradle, and the queue for the next, do not stand on one point
static func _seat_off(k: int) -> Vector2:
	if k <= 0:
		return Vector2.ZERO
	var r: float = 0.4 * sqrt(float(k))
	var ang: float = float(k) * 2.39996
	return Vector2(cos(ang), sin(ang)) * r


## the next cradle a rider at the foot (or head) at time t can board: its departure (a seat booked)
func _hoist_board(hi: int, t: float, up: bool) -> float:
	var h: Dictionary = hoists[hi]
	var slot: int = int(ceil((t - float(h["phase"])) / HOIST_CYCLE - 1e-6))
	for k in range(40):
		var key := "%d:%d:%s" % [hi, slot + k, "u" if up else "d"]
		var n: int = int(_hoist_seats.get(key, 0))
		if n < HOIST_PEOPLE:
			_hoist_seats[key] = n + 1
			_last_seat = n
			_last_wait = k
			if k > 0:
				metrics["hoist_waits"] += 1
			metrics["hoist_riders"] += 1
			return float(h["phase"]) + float(slot + k) * HOIST_CYCLE
	return t + 40.0 * HOIST_CYCLE


## the goods' runs: each cycle one cradle lifts the quay's goods bound for the rim and one lowers the ships' outbound
func _tick_hoists() -> void:
	if _quay_id == "":
		return
	var quay: Dictionary = places[_quay_id]
	for h_v: Variant in hoists:
		var h: Dictionary = h_v
		# (the cradles in flight land their loads)
		var keep: Array = []
		for f_v: Variant in (h["flight"] as Array):
			var f: Dictionary = f_v
			if clock_min < float(f["t_arr"]):
				keep.append(f)
				continue
			# (into the landing's barrels; what has no room stays in the cradle, which waits to be unloaded)
			var head: Dictionary = places[h["head"]]
			for g: String in (f["up"] as Dictionary).keys():
				var got_u: float = _put(head, g, float((f["up"] as Dictionary)[g]))
				(f["up"] as Dictionary)[g] = float((f["up"] as Dictionary)[g]) - got_u
				if float((f["up"] as Dictionary)[g]) <= 1e-6:
					(f["up"] as Dictionary).erase(g)
			# what is lowered is set down at the foot; the porters carry it to the quay (_porter_job, "unfeed")
			var foot0: Dictionary = places[h["foot"]]
			for g2: String in (f["down"] as Dictionary).keys():
				var got_d: float = _put(foot0, g2, float((f["down"] as Dictionary)[g2]))
				if got_d > 0.0:
					(h["landed"] as Dictionary)[g2] = true
				(f["down"] as Dictionary)[g2] = float((f["down"] as Dictionary)[g2]) - got_d
				if float((f["down"] as Dictionary)[g2]) <= 1e-6:
					(f["down"] as Dictionary).erase(g2)
			if not (f["up"] as Dictionary).is_empty() or not (f["down"] as Dictionary).is_empty():
				keep.append(f)
				metrics["cradle_waits"] = int(metrics.get("cradle_waits", 0)) + 1
				continue
		h["flight"] = keep
		if float(h["next"]) <= 0.0:
			h["next"] = float(h["phase"]) + ceil((clock_min - float(h["phase"])) / HOIST_CYCLE) * HOIST_CYCLE
		while clock_min >= float(h["next"]):
			var t0: float = float(h["next"])
			h["next"] = t0 + HOIST_CYCLE
			if not _crew_at(str(h["foot"])):
				continue
			# the cradle is loaded from what the porters have brought to the foot (RECONCILE step 2a: it was loaded from the
			# quay's stock, 60-170 m off)
			# (each run a cradle up and one down, each the hoist's carrier record with a load of its own)
			var cr_up: Dictionary = (h["cr"] as Dictionary).duplicate()
			cr_up["load"] = {}
			var up: Dictionary = cr_up["load"]
			var foot: Dictionary = places[h["foot"]]
			for g: String in goods:
				if (h["landed"] as Dictionary).has(g):
					continue
				var avail: float = float((foot["stock"] as Dictionary).get(g, 0.0))
				var room: float = KTownCarry.room_of(cr_up, g)
				if avail < 1.0 or room <= 0.0:
					continue
				var q: float = minf(minf(avail, room), room_left(str(h["head"]), g))
				if q < 1.0:
					continue
				(foot["stock"] as Dictionary)[g] = float((foot["stock"] as Dictionary)[g]) - q
				up[g] = q
			var cr_down: Dictionary = (h["cr"] as Dictionary).duplicate()
			cr_down["load"] = {}
			var down: Dictionary = cr_down["load"]
			var head2: Dictionary = places[h["head"]]
			var full := false
			# (the foot holds two cradles' loads set down: past that the cradle lowers nothing till the porters clear it)
			var waiting := 0.0
			for g3: String in (foot["stock"] as Dictionary):
				if (h["landed"] as Dictionary).has(g3):
					waiting += float((foot["stock"] as Dictionary)[g3])
			for f2: Variant in (h["flight"] as Array):
				for g4: String in ((f2 as Dictionary)["down"] as Dictionary):
					waiting += float(((f2 as Dictionary)["down"] as Dictionary)[g4])
			if waiting >= 2.0 * HOIST_GOODS:
				full = true
			# the ships' wants down the hoists (kind "hoist" on the book): what the head holds of each, lowered
			for dw: Dictionary in ([] if full else _wants_of("down")):
				if str(dw["kind"]) != str((h["cr"] as Dictionary)["kind"]):
					continue
				var g: String = dw["g"]
				var q2: float = minf(minf(float(dw["kg"]), float((head2["stock"] as Dictionary).get(g, 0.0))), KTownCarry.room_of(cr_down, g))
				q2 = minf(q2, room_left(str(h["foot"]), g))
				if q2 < 0.5:
					continue
				(head2["stock"] as Dictionary)[g] = float((head2["stock"] as Dictionary)[g]) - q2
				KTownCarry.less(book, str(dw["key"]), q2)
				down[g] = q2
			if up.is_empty() and down.is_empty():
				continue
			(h["flight"] as Array).append({"t0": t0, "t_arr": t0 + HOIST_RIDE, "up": up, "down": down})
			h["runs"] = int(h["runs"]) + 1
			metrics["hoist_runs"] += 1
			for g: String in up:
				metrics["hoist_goods_up"] = float(metrics["hoist_goods_up"]) + float(up[g])
			for g: String in down:
				metrics["hoist_goods_down"] = float(metrics["hoist_goods_down"]) + float(down[g])


func _crew_at(pid: String) -> bool:
	for cid: Variant in ((places[pid] as Dictionary)["workers"] as Array):
		var c: Dictionary = _cit(str(cid))
		if not c.is_empty() and str(c["act"]) in ["WORK", "LOAD", "UNLOAD"] and clock_min >= float(c["t1"]) and str(c["place"]) == pid:
			return true
	return false


## where a hoist's cradle is now (for drawing): [{pos, y, up}]
func hoist_cradles(hi: int) -> Array:
	var h: Dictionary = hoists[hi]
	var f: float = fposmod(clock_min - float(h["phase"]), HOIST_CYCLE) / HOIST_RIDE
	var k: float = clampf(f, 0.0, 1.0)
	var b: Vector2 = h["bottom"]
	var t: Vector2 = h["top"]
	return [{"pos": b.lerp(t, k), "y": lerpf(float(h["y0"]), float(h["y1"]), k), "up": true}, {"pos": t.lerp(b, k), "y": lerpf(float(h["y1"]), float(h["y0"]), k), "up": false}]


# ================================================================================================================ people
func _populate() -> void:
	# the posts: every work place's hands, nearest first
	var open_posts := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if int(p["posts"]) > 0 and str(p["role"]) != "":
			open_posts[id] = int(p["posts"])
	var ci := 0
	var census_people := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if not p.has("lot"):
			continue
		var L: Dictionary = p["lot"]
		var n: int = int(L.get("people", 0))
		census_people += n
		if n <= 0:
			continue
		var nh: int = maxi(1, int(L.get("households", 1)))
		var per: int = maxi(1, int(ceil(float(n) / float(nh))))
		var barracks: bool = str(p["kind"]) == "guard"
		var k := 0
		var hh: Dictionary = {}
		for m in range(n):
			if m % per == 0:
				var hix: int = households.size()
				hh = {"id": "hh.%d" % hix, "home": id, "members": [], "pantry": {}, "purse": 30.0 + 50.0 * _h(hix, 7), "surname": SURNAMES[hix % SURNAMES.size()]}
				households.append(hh)
				k = 0
			var age := "adult"
			if not barracks and k >= 2:
				age = "child" if _h(ci, 1) < 0.42 else ("elder" if _h(ci, 2) < 0.2 else "adult")
			var cohort: String = "exile" if _h(ci, 3) < 0.62 else ("creole" if _h(ci, 3) < 0.9 else "truce")
			var c := _new_citizen(ci, id, hh, age, cohort)
			if barracks and age == "adult":
				c["role"] = "guard"
				c["group"] = "guard"
				c["work"] = id
				c["shift"] = "night" if ci % 2 == 1 else "day"
				(p["workers"] as Array).append(c["id"])
			citizens.append(c)
			(hh["members"] as Array).append(c["id"])
			ci += 1
			k += 1
	metrics["census_people"] = census_people
	# the pantries: a household's stores (bp-sim.json homeStore: about two weeks of staples for five)
	for hh_v: Variant in households:
		var hh: Dictionary = hh_v
		var m: float = float((hh["members"] as Array).size()) / 5.0
		hh["pantry"] = {"sweet_potato": 24.0 * m, "fish": 18.0 * m, "wheat": 14.0 * m, "rice": 12.0 * m}
	# the adults to their posts by the shortest walks over the whole town (a climb down the cliff counts 300 m against
	# it): every (adult, post) pair taken shortest first, so no one is left the far posts the earlier adults passed over
	# (dealt person by person, the last were sent to rim posts they could not reach in a day: C7, RECONCILE step 2)
	var dealt: Dictionary = _deal_posts(open_posts)
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["age"]) != "adult" or str(c["role"]) == "guard":
			continue
		var hp: Dictionary = places[c["home"]]
		var best: String = str(dealt.get(c["id"], ""))
		if best != "" and _post_walk_min(str(c["home"]), best) > POST_MAX_MIN:
			best = ""                 # (near as the crow flies, but round the cliff: the post stays open)
			metrics["posts_too_far"] = int(metrics.get("posts_too_far", 0)) + 1
		if best == "":
			# no post left: one in nine keeps the Ring's watch, the rest keep house
			if _h(int(c["seed"]), 4) < 0.11:
				c["role"] = "guard"
				c["group"] = "guard"
				c["work"] = _guard_post(int(c["seed"]), str(hp["tier"]), hp["door"] as Vector2)
				if str(c["work"]) != "" and _post_walk_min(str(c["home"]), str(c["work"])) > POST_MAX_MIN:
					c["work"] = ""
					c["role"] = "household"
					c["group"] = "town"
					metrics["posts_too_far"] = int(metrics.get("posts_too_far", 0)) + 1
					continue
				c["shift"] = "night" if int(c["seed"]) % 2 == 1 else "day"
				if str(c["work"]) != "":
					((places[c["work"]] as Dictionary)["workers"] as Array).append(c["id"])
			continue
		c["work"] = best
		c["role"] = str((places[best] as Dictionary)["role"])
		if c["role"] == "guard":
			c["group"] = "guard"
		if c["role"] == "bp_rigger" or c["role"] == "guard":
			c["shift"] = "night" if int(c["seed"]) % 3 == 0 else "day"
		((places[best] as Dictionary)["workers"] as Array).append(c["id"])
	# the Ring's captain: a guard of the quay (talk_index_for, get_talk_actions: hero "rigo")
	var cap := -1
	for i in range(citizens.size()):
		var c2: Dictionary = citizens[i]
		if str(c2["role"]) == "guard" and str((places[c2["home"]] as Dictionary)["tier"]) == "cove":
			cap = i
			break
	if cap >= 0:
		var cc: Dictionary = citizens[cap]
		cc["name"] = "Captain Dò-wen Salt-Scar"
		cc["title"] = "captain"
		cc["hero"] = "rigo"
		cc["shift"] = "day"
		var qp: String = _quay_id if _quay_id != "" else str(cc["work"])
		((places[cc["work"]] as Dictionary)["workers"] as Array).erase(cc["id"])
		cc["work"] = qp
		((places[qp] as Dictionary)["workers"] as Array).append(cc["id"])
	# the town starts mid-morning with its hands at their posts: each worker has the pail it left home with
	for c_p: Variant in citizens:
		var cp: Dictionary = c_p
		if str(cp["age"]) == "adult" and str(cp["work"]) != "":
			_take_pail(cp, _hh(cp))
	metrics["households"] = households.size()


## posts dealt to the town's adults (not guards) by the shortest walk from home: every (adult, place) pair sorted by its
## walk (ties by index), each taken while the adult has no post and the place has one open. {citizen id: place id}
## the farthest a post is dealt from its worker's door (the climb's 300 m counted): an hour and a half's walk
const POST_MAX_M := 350.0
## the posts dealt before the others near them: the coal, ore and stone every works of the ward waits on (the ward has more
## posts than hands, and dealt by the walk alone the mine at its edge had none)
const POST_FIRST := ["et_mine", "et_quarry"]
const POST_FIRST_M := 200.0
## and the farthest by the walk itself (the stair at STAIR_SLOW, a hoist its ride and a wait), game minutes
const POST_MAX_MIN := 90.0
## the farthest the landing bell calls one to the wall or home to shelter, game minutes' walk
const RAID_REACH_MIN := 60.0


## the walk from a home to a post on the layer's routes, game minutes (as the audit's commute bound reckons it)
func _post_walk_min(home_id: String, post_id: String) -> float:
	var hp: Dictionary = places[home_id]
	var wp: Dictionary = places[post_id]
	var r: Dictionary = find_route(hp["door"], wp["door"], str(hp["tier"]), str(wp["tier"]), float(hp.get("y", NAN)), float(wp.get("y", NAN)))
	if not bool(r["ok"]):
		return 1e9
	var pts: Array = r["pts"]
	var kinds: Array = r["kinds"]
	var mins := 0.0
	for i: int in range(1, pts.size()):
		var kind: String = str(kinds[i]) if i < kinds.size() else "walk"
		if kind.begins_with("hoist:"):
			mins += HOIST_RIDE + HOIST_CYCLE
		else:
			mins += (pts[i - 1] as Vector2).distance_to(pts[i] as Vector2) / (WALK_M_MIN * (STAIR_SLOW if kind == "stair" else 1.0))
	return mins


func _deal_posts(open_posts: Dictionary) -> Dictionary:
	var adults: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["age"]) == "adult" and str(c["role"]) != "guard":
			adults.append(c)
	var pids: Array = open_posts.keys()
	pids.sort()
	var pairs: Array = []
	for ai: int in range(adults.size()):
		var hp: Dictionary = places[(adults[ai] as Dictionary)["home"]]
		for pi: int in range(pids.size()):
			var q: Dictionary = places[pids[pi]]
			var d: float = (q["door"] as Vector2).distance_to(hp["door"]) + (300.0 if str(q["tier"]) != str(hp["tier"]) else 0.0)
			pairs.append([d - (POST_FIRST_M if POST_FIRST.has(str(q["key"])) else 0.0), ai, pi])
	pairs.sort_custom(func(x: Array, y: Array) -> bool:
		if float(x[0]) != float(y[0]):
			return float(x[0]) < float(y[0])
		if int(x[1]) != int(y[1]):
			return int(x[1]) < int(y[1])
		return int(x[2]) < int(y[2]))
	var left: Dictionary = open_posts.duplicate()
	var out: Dictionary = {}
	for pr: Array in pairs:
		var c2: Dictionary = adults[int(pr[1])]
		var pid: String = str(pids[int(pr[2])])
		if out.has(c2["id"]) or int(left[pid]) <= 0:
			continue
		var dq: Dictionary = places[pid]
		var dh: Dictionary = places[c2["home"]]
		if (dq["door"] as Vector2).distance_to(dh["door"]) + (300.0 if str(dq["tier"]) != str(dh["tier"]) else 0.0) > POST_MAX_M:
			continue                     # (past this the post stays open: a rim guard sent 3.5 h from home ate once a day)
		out[c2["id"]] = pid
		left[pid] = int(left[pid]) - 1
	for pid2: Variant in left:
		open_posts[pid2] = left[pid2]
	return out


func _new_citizen(ci: int, home: String, hh: Dictionary, age: String, cohort: String) -> Dictionary:
	var p: Dictionary = places[home]
	var bed_i: int = (p["residents"] as Array).size()
	var beds: Array = p["beds"]
	var people := "yonni" if cohort == "truce" else "battered_isle"
	var c := {"id": "bp.cit.%d" % ci, "idx": ci, "home": home, "hh": hh["id"], "bed": beds[bed_i] if bed_i < beds.size() else p["door"],
		"age": age, "cohort": cohort, "people": people, "tier": "", "body": "mpfb_male" if _h(ci, 9) < 0.5 else "mpfb_female", "role": "household",
		"group": "town", "work": "", "shift": "day", "needs": {"eat": 0.6 + 0.4 * _h(ci, 21), "drink": 0.7 + 0.3 * _h(ci, 22), "sleep": 0.6, "social": 0.5 + 0.5 * _h(ci, 23), "rest": 0.7},
		"nt": 0.0, "act": "IDLE", "place": home, "spot": p["door"], "pos": p["door"], "path": [], "ts": PackedFloat32Array(), "ys": [], "ptiers": [],
		"t0": 0.0, "t1": 0.0, "task_end": 0.0, "born": "%s/%d" % [home, bed_i], "seed": ci, "heat": 0.0, "exposure": "home",
		"load": {}, "disposition": 50.0}
	(p["residents"] as Array).append(c["id"])
	if bed_i >= beds.size():
		metrics["homeless"] += 1
	return c


## the guard post nearest the guard's door (one on its own tier first: a climb counts 300 m against the other); of
## posts within 40 m of the nearest, the seed picks, so a street's guards are spread over the posts at hand (picked
## by the seed alone, a guard could be sent four hours' walk from home: C9, RECONCILE step 2)
func _guard_post(i: int, tier: String, from: Vector2) -> String:
	var cands: Array = []
	var bd := 1e18
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "guard":
			continue
		var d: float = (p["door"] as Vector2).distance_to(from) + (0.0 if str(p["tier"]) == tier else 300.0)
		cands.append([d, id])
		bd = minf(bd, d)
	var near: Array = []
	for cd: Array in cands:
		if float(cd[0]) <= bd + 40.0:
			near.append(str(cd[1]))
	near.sort()
	return str(near[i % near.size()]) if not near.is_empty() else ""


func _cit(id: String) -> Dictionary:
	var i: int = int(id.get_slice(".", 2)) if id.begins_with("bp.cit.") else -1
	if i >= 0 and i < citizens.size():
		return citizens[i]
	return {}


func _hh(c: Dictionary) -> Dictionary:
	return households[int(str(c["hh"]).get_slice(".", 1))]


# ================================================================================================================ the day
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


## a window of hours [from, to), `to` past 24 for one over midnight ([18, 30]: the night watch): the shared test, which
## wraps (step 7c)
func _in_window(h: float, w: Array) -> bool:
	return KTownPlaces.in_window(h, w)


## the role's working hours now (the tune's schedule: the hours its work activity holds), split by the noon meal
func _work_window(c: Dictionary) -> Array:
	var role: String = str(c["role"])
	if role == "guard" or role == "bp_rigger":
		return [6.0, 18.0] if str(c.get("shift", "day")) != "night" else [18.0, 30.0]
	var R: Dictionary = roles.get(role, {})
	var h := _hour_of(clock_min)
	if R.is_empty():
		var w: Array = (places[c["work"]] as Dictionary)["hours"] if str(c["work"]) != "" else [8, 17]
		return w
	var act: String = str(R.get("work", "WORK"))
	var sched: Array = R.get("sched", [])
	var hi: int = int(h)
	if hi < sched.size() and str(sched[hi]) == act:
		var a := hi
		while a > 0 and str(sched[a - 1]) == act:
			a -= 1
		var b := hi
		while b < 23 and str(sched[b + 1]) == act:
			b += 1
		return [float(a), float(b + 1)]
	return [0.0, 0.0]


func _sched_act(c: Dictionary) -> String:
	var R: Dictionary = roles.get(str(c["role"]), {})
	var sched: Array = R.get("sched", [])
	var hi: int = int(_hour_of(clock_min))
	if sched.is_empty() and str(c["role"]) == "guard":
		# the Ring's guards keep no tune schedule: three meal hours round the watch (day 6-18; the night watch 18-06,
		# asleep 7-15), so a guard eats as a townsman does, not only when hunger bites
		var meals: Array = [16, 23, 5] if str(c.get("shift", "day")) == "night" else [6, 12, 18]
		return "EAT" if hi in meals else ""
	return str(sched[hi]) if hi < sched.size() else ""


func _needs_now(c: Dictionary) -> void:
	var dt: float = clock_min - float(c.get("nt", clock_min))
	if dt <= 0.0:
		return
	KTownNeeds.decay(c["needs"], dt, DECAY, NEED_KEYS)
	c["nt"] = clock_min


## the order Bè-tõ-pò's chain asks its steps in (KTownTask.ORDER with its own: the dead, a landing's bell, the
## undertakers and the heat before the night; the night watch's morning sleep after it; the market hour's company
## before the lonely's; a child's play). RECONCILE step 7b: the old if-chain, each branch now a policy, in its order
const TASK_ORDER := ["dead", "raid", "undertaking", "heat", "night", "watch_sleep", "drink", "eat", "work", "trade", "social", "play"]
var _task_chain: Dictionary = {}


## Bè-tõ-pò's chain of choice (KTownTask): each step a gate and the town's policy for it; the times of the everyday acts
## are the one table's (KGamePace.ACT_MIN, KTownTask.act), the town keeps none of its own
func _build_task_chain() -> void:
	_task_chain = KTownTask.chain({
		"dead": KTownTask.step(func(c: Dictionary, _t: Dictionary) -> bool: return bool(c.get("dead", false)),
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "DEAD", 1.0e7)),
		"raid": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.done() if _raid_task(c) else {}),
		"undertaking": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.done() if dead_layer != null and bool(dead_layer.call("task", c)) else {}),
		"heat": KTownTask.step(Callable(), _heat_task),
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return bool(t["night"]) and not (bool(t["night_role"]) and bool(t["at_work"])),
			func(c: Dictionary, t: Dictionary) -> Dictionary:
				return KTownTask.task(str(c["home"]), "SLEEP", minf(60.0 * fposmod(6.0 - float(t["h"]), 24.0) + 5.0, 480.0))),
		# the night watch sleeps the morning
		"watch_sleep": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool:
				return bool(t["night_role"]) and not bool(t["at_work"]) and float(t["h"]) >= 7.0 and float(t["h"]) < 15.0,
			func(c: Dictionary, t: Dictionary) -> Dictionary:
				return KTownTask.task(str(c["home"]), "SLEEP", minf(60.0 * (15.0 - float(t["h"])) + 5.0, 480.0))),
		"drink": KTownTask.need_step("drink", _task_drink),
		"eat": KTownTask.step(_hungry, _task_eat),
		"work": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return bool(t["at_work"]), _task_work),
		# the market hour: an adult out to the market or the tavern, for company and a look at the stalls
		"trade": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(t["sched"]) == "TRADE" and str(c["age"]) == "adult" and float((t["n"] as Dictionary)["social"]) < 0.8,
			func(c: Dictionary, _t: Dictionary) -> Dictionary:
				return KTownTask.act(_nearest_with("BUY", c, "") if _h(int(c["seed"]), int(clock_min / 60.0)) < 0.5
					else _nearest_with("SOCIALIZE", c, ""), "SOCIALIZE")),
		"social": KTownTask.need_step("social", func(c: Dictionary, _t: Dictionary) -> Dictionary:
			return KTownTask.act(_nearest_with("SOCIALIZE", c, ""), "SOCIALIZE"), 0.45),
		"play": KTownTask.step(func(c: Dictionary, t: Dictionary) -> bool:
				return str(c["age"]) == "child" and float(t["h"]) >= 7.0 and float(t["h"]) < 18.0,
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(_nearest_with("SOCIALIZE", c, ""), "PLAY")),
	}, TASK_ORDER, func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act(str(c["home"]), "RELAX"))


func _choose_task(c: Dictionary) -> void:
	_needs_now(c)
	if _task_chain.is_empty():
		_build_task_chain()
	var h := _hour_of(clock_min)
	var role: String = str(c["role"])
	var ctx := {"now": clock_min, "h": h, "n": c["needs"], "hh": _hh(c), "role": role, "sched": _sched_act(c),
		"night": KTownTask.is_night(h, 22.0, 6.0),
		"night_role": (role == "guard" or role == "bp_rigger") and str(c.get("shift", "day")) == "night",
		"at_work": str(c["age"]) == "adult" and str(c["work"]) != "" and _in_window(h, _work_window(c))}
	var t := KTownTask.settle(KTownTask.choose(_task_chain, c, ctx), func(id: String) -> bool: return places.has(id), str(c["home"]))
	if bool(t.get("done", false)):
		return
	var dest: String = str(t["dest"])
	var act: String = str(t["act"])
	# (under a landing's bell nobody goes down to the quay who has no business there: a host rule, after the chain)
	if alarm and str((places[dest] as Dictionary)["tier"]) == "cove" and dest != str(c["home"]) and act != "WORK":
		dest = str(c["home"])
		act = "RELAX"
	_assign(c, dest, act, float(t["dur"]))


## a drink at the nearest open well or tavern; a watch at its post drinks the water kept there, not a walk off the watch
func _task_drink(c: Dictionary, t: Dictionary) -> Dictionary:
	var role: String = str(t["role"])
	if (role == "guard" or role == "bp_rigger") and bool(t["at_work"]) and str(c["place"]) == str(c["work"]):
		metrics["drinks_at_post"] = int(metrics.get("drinks_at_post", 0)) + 1
		return KTownTask.act(str(c["work"]), "DRINK")
	return KTownTask.act(_nearest_with("DRINK", c, str(c["home"])), "DRINK")


## Bè-tõ-pò's meal policy: the eat meter under KTownNeeds.LOW (the "meter" policy), or the schedule's meal hour with the
## meter under 0.75 (a townsman eats at the hour, not only when hunger bites)
func _hungry(_c: Dictionary, t: Dictionary) -> bool:
	var e: float = float((t["n"] as Dictionary)["eat"])
	return KTownNeeds.low(t["n"], "eat") or (str(t["sched"]) == "EAT" and e < 0.75)


## where to eat: the pail at the post (RECONCILE step 2: a walk home is a real walk now); else at home; with the pantry
## short, at the nearest food shop open; with none, the Council's dole
func _task_eat(c: Dictionary, t: Dictionary) -> Dictionary:
	var pail: Dictionary = c.get("pail", {})
	if KTownNeeds.has_meal(pail, pail.keys(), MEAL) and str(c["work"]) != "" \
			and (bool(t["at_work"]) or (str(t["sched"]) == "EAT" and str(c["place"]) == str(c["work"]))):
		return KTownTask.act(str(c["work"]), "EAT", "EAT_PACKED")
	if KTownNeeds.has_meal((t["hh"] as Dictionary)["pantry"], food, MEAL):
		return KTownTask.act(str(c["home"]), "EAT")
	var shop := _nearest_food_shop(c)
	if shop != "":
		return KTownTask.act(shop, "BUY")
	return KTownTask.act(str(c["home"]), "DOLE")


## a stretch of the shift at the post (the pail taken on the way out); a rigger's or a hand's carrying job first
func _task_work(c: Dictionary, t: Dictionary) -> Dictionary:
	if str(c["place"]) == str(c["home"]):
		_take_pail(c, t["hh"])
	var job := _porter_job(c) if str(t["role"]) == "bp_rigger" else _hand_job(c)
	if not job.is_empty():
		return KTownTask.task(str(job["place"]), str(job["act"]), float(job["dur"]))
	return KTownTask.act(str(c["work"]), "WORK")


## the nearest open place for an activity by the walk on the routes from where one stands (as the crow flies, a cove's
## other shore or the rim above looked near and was four hours round; C6a, RECONCILE step 2): KTownPlaces.nearest_by_walk,
## the fallback's walk the one to beat. A full venue is passed over: its spots ring outward with each comer, and past
## CROWD_MAX no stand is clear of another (_assign gives up looking at slot 400): the market hall's crowd stood two to a
## place (C11)
func _nearest_with(act: String, c: Dictionary, fallback: String) -> String:
	var from_id: String = str(c["place"]) if places.has(str(c["place"])) else str(c["home"])
	var h := _hour_of(clock_min)
	var bd := 1e18 if fallback == "" else _walk_between(from_id, fallback) * WALK_M_MIN
	var here: String = str(c["place"])
	var skip := func(id: String) -> bool:
		var p: Dictionary = places[id]
		if not _in_window(h, p["hours"]):
			return true
		if bool(p["outdoor"]) and (p["taken"] as Dictionary).size() >= CROWD_MAX and id != here:
			metrics["venue_full"] = int(metrics.get("venue_full", 0)) + 1
			return true
		return false
	var walk_m := func(id: String) -> float: return _walk_between(from_id, id) * WALK_M_MIN
	var r: Array = KTownPlaces.nearest_by_walk(places, _act_index(act), c["spot"], walk_m, skip, fallback, bd)
	return str(r[0])


var _store_near := {}            # "store>" + place id -> the store its hands reach soonest
const CROWD_MAX := 300


## the walk between two places on the routes, game minutes (cached a pair)
func _walk_between(a_id: String, b_id: String) -> float:
	if a_id == b_id:
		return 0.0
	return walk.pair_cached(a_id, b_id, func() -> float: return _post_walk_min(a_id, b_id))


func _act_index(act: String) -> Array:
	return places_reg.by_act(act, ["house"])


func _nearest_food_shop(c: Dictionary) -> String:
	var best := ""
	var bd := 1e18
	var h := _hour_of(clock_min)
	var from: Vector2 = c["spot"]
	var tier: String = str((places[c["home"]] as Dictionary)["tier"])
	for id: String in _act_index("BUY"):
		var p: Dictionary = places[id]
		if not _in_window(h, p["hours"]):
			continue
		var has := false
		for g: String in food:
			if (p["shop"] as Array).has(g) and float((p["stock"] as Dictionary).get(g, 0.0)) >= 1.0:
				has = true
				break
		if not has:
			continue
		var d: float = (p["door"] as Vector2).distance_to(from) + (300.0 if str(p["tier"]) != tier else 0.0)
		if d < bd:
			bd = d
			best = id
	return best


# ------------------------------------------------------------------------------------------------ the scheduler
var _due := {}                    # slice bucket -> [citizen idx]
var _due_cursor := 0


func _schedule(c: Dictionary) -> void:
	var b: int = maxi(int(ceil(float(c["task_end"]) / SLICE_MIN)), int(floor(clock_min / SLICE_MIN)) + 1)
	c["due"] = b
	if not _due.has(b):
		_due[b] = []
	(_due[b] as Array).append(int(c["idx"]))


## where a delivery is taken up or set down: at the door, the first free stand round it (given a stand with the place's
## crowd, a carrier at the full bazaar put its load down from 14 m off; I2)
func _door_stand(p: Dictionary, cid: String) -> Vector2:
	var q: Vector2 = p["door"]
	for k in range(1, 60):
		if not places_reg.stand_clash(q, cid):
			break
		q = (p["door"] as Vector2) + Vector2.from_angle(2.39996 * float(k)) * 0.75 * sqrt(float(k))
	return q


## the walk to a place and the task there. A walk in hand is left at its next corner, so nobody jumps
func _assign(c: Dictionary, dest: String, act: String, dur: float, speed: float = WALK_M_MIN) -> void:
	if not places.has(dest):
		dest = str(c["home"])
	var p: Dictionary = places[dest]
	var here: Vector2 = c["spot"]
	# a walk starts where the body is drawn (KMover may not have brought it to its spot yet), so the wanted way never
	# hops ahead of the body; only when the body is near (same tier: the cove and the rim are a hoist apart)
	if c.get("mv_at") is Vector3:
		var at0: Vector3 = c["mv_at"]
		if Vector2(at0.x, at0.z).distance_to(here) < 25.0:
			here = Vector2(at0.x, at0.z)
	var t_here: float = clock_min
	var tier_here: String = str((places.get(str(c["place"]), places[c["home"]]) as Dictionary)["tier"])
	var y_here: float = float((places.get(str(c["place"]), {}) as Dictionary).get("y", NAN))
	var lead: Array = []              # [pos, t, y, tier] of the walk in hand up to its next corner
	if clock_min < float(c["t1"]) and (c["ts"] as PackedFloat32Array).size() >= 2:
		var ts: PackedFloat32Array = c["ts"]
		var k: int = ts.bsearch(clock_min, false)
		k = clampi(k, 1, ts.size() - 1)
		var cp := citizen_pos(c)
		lead.append([cp["pos"], clock_min, float(cp.get("y", NAN)), str((c["ptiers"] as Array)[k - 1])])
		here = (c["path"] as Array)[k]
		t_here = ts[k]
		y_here = float((c["ys"] as Array)[k])
		tier_here = str((c["ptiers"] as Array)[k])
	var prev: Dictionary = places.get(str(c["place"]), {})
	if not prev.is_empty() and c.has("slot"):
		(prev["taken"] as Dictionary).erase(int(c["slot"]))
	c.erase("slot")
	var target: Vector2
	var u_sp := Time.get_ticks_usec()
	if act == "SLEEP" or act == "REST" or act == "DEAD":
		target = c["bed"] if dest == str(c["home"]) else p["door"]
	elif act in ["LOAD", "UNLOAD"] and str(c.get("job_dir", "")) == "deliver":
		target = _door_stand(p, str(c["id"]))
	elif (p["spots"] as Array).size() > 0:
		var got: Array = places_reg.take_slot(p, str(c["id"]), bool(p["outdoor"]), 400)
		target = got[1]
		c["slot"] = int(got[0])
	else:
		target = p["door"]
	u_sp = _prof("a_spot", u_sp)
	var same: bool = str(c["place"]) == dest and lead.is_empty()
	var pts: Array = []
	var ys: Array = []
	var kinds: Array = []
	var tiers: Array = []
	if same:
		pts = [here, target]
		ys = [y_here, float(p["y"])]
		kinds = ["walk", "walk"]
		tiers = [tier_here, str(p["tier"])]
	else:
		# a place is left by its door and reached by its door, as _walk_between reckons the walk: a spot snapped to the
		# path of a cove's far shore, and a walk chosen as an hour's went round by the hoists, six hours (a landing's
		# defenders three hours each way; C6a, RECONCILE step 2)
		var by_door: bool = true
		var src_p: Dictionary = places.get(str(c["place"]), {})
		var from_door: bool = lead.is_empty() and not src_p.is_empty()
		var r_from: Vector2 = (src_p["door"] as Vector2) if from_door else here
		var r := find_route(r_from, (p["door"] as Vector2) if by_door else target, tier_here, str(p["tier"]), y_here, float(p["y"]))
		pts = r["pts"]
		ys = r["ys"]
		kinds = r["kinds"]
		tiers = r["tiers"]
		if from_door:
			pts.insert(0, here)
			ys.insert(0, y_here)
			kinds.insert(0, "walk")
			tiers.insert(0, tier_here)
		if by_door:
			pts.append(target)
			ys.append(float(p["y"]))
			kinds.append("walk")
			tiers.append(str(p["tier"]))
	u_sp = _prof("a_route", u_sp)
	# the times: walked at the citizen's pace (slower on the stair), a hoist boarded at its next cradle with a seat
	var P: Array = []
	var Y: Array = []
	var T: Array = []
	var TI: Array = []
	for l_v: Variant in lead:
		var l: Array = l_v
		P.append(l[0])
		T.append(float(l[1]))
		Y.append(float(l[2]))
		TI.append(str(l[3]))
	var t := t_here
	for i in range(pts.size()):
		var off := Vector2.ZERO
		if i > 0:
			var kind: String = str(kinds[i])
			var a: Vector2 = pts[i - 1]
			var b: Vector2 = pts[i]
			if kind.begins_with("hoist:"):
				var hi: int = int(kind.get_slice(":", 1))
				var up: bool = str(tiers[i]) == "rim"
				var dep := _hoist_board(hi, t, up)
				# the rider waits in the queue at the foot (its place in it by seat and cradle), steps aboard at the
				# departure to its seat, and rides there: a cradle's 30 do not stand on one point
				off = _seat_off(_last_seat)
				var q_off: Vector2 = _seat_off(_last_seat + HOIST_PEOPLE * (_last_wait + 1)) if _last_wait < 3 else _seat_off(_last_seat + HOIST_PEOPLE * 4)
				var t_q: float = minf(dep, t + q_off.length() / speed)
				for pt: Vector2 in [a + q_off, a + q_off, a + off]:
					P.append(pt)
					Y.append(float(ys[i - 1]))
					TI.append(str(tiers[i - 1]))
				T.append(t_q)
				T.append(maxf(t_q, dep - 0.2))
				T.append(dep)
				t = dep + HOIST_RIDE
			else:
				t += a.distance_to(b) / (speed * (STAIR_SLOW if kind == "stair" else 1.0))
		P.append((pts[i] as Vector2) + off)
		T.append(t)
		Y.append(float(ys[i]))
		TI.append(str(tiers[i]))
	var ts2 := PackedFloat32Array()
	for v in T:
		ts2.append(float(v))
	c["path"] = P
	c["ts"] = ts2
	c["ys"] = Y
	c["ptiers"] = TI
	c["speed"] = speed
	c["t0"] = float(T[0])
	c["t1"] = float(T[-1])
	c["task_end"] = float(c["t1"]) + maxf(dur, 1.0)
	c["act"] = act
	c["place"] = dest
	_stand_release(c)
	c["spot"] = target
	c["pos"] = target
	if c.has("slot") or (act in ["LOAD", "UNLOAD"] and str(c.get("job_dir", "")) == "deliver"):
		c["stand_key"] = places_reg.stand_hold(str(c["id"]), target)
	_schedule(c)


## the town-wide standing grid (0.7 m cells, krator/sim/town/ktown_places.gd)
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
	_needs_now(c)
	var act: String = str(c["act"])
	# a carter stays with the cart until its trip is done (its stages put back by headway can outrun the task's end):
	# held over to the cart's next stage, not given another task while the cart is out
	if act == "CART" and c.has("cart") and not ((carts[int(c["cart"])] as Dictionary)["job"] as Dictionary).is_empty():
		c["task_end"] = maxf(clock_min + SLICE_MIN, float(((carts[int(c["cart"])] as Dictionary)["job"] as Dictionary).get("t_next", clock_min)))
		_schedule(c)
		return
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var pantry: Dictionary = hh["pantry"]
	match act:
		"EAT":
			var pail: Dictionary = c.get("pail", {})
			if str(c["place"]) != str(c["home"]) and KTownCarry.load_kg(c.get("pail", {})) >= MEAL:
				var g0 := KTownNeeds.eat_from(pail, pail.keys(), MEAL, 1e-9)
				if g0 != "":
					_book("consumed", g0, MEAL)
					n["eat"] = 1.0
					metrics["meals"] += 1
					c["meals_n"] = int(c.get("meals_n", 0)) + 1
					metrics["pail_meals"] = int(metrics.get("pail_meals", 0)) + 1
			var g := "" if float(n["eat"]) >= 1.0 else KTownNeeds.eat_from(pantry, food, MEAL)
			if g != "":
				_book("consumed", g, MEAL)
				n["eat"] = 1.0
				metrics["meals"] += 1
				c["meals_n"] = int(c.get("meals_n", 0)) + 1
		"DRINK":
			n["drink"] = 1.0
			metrics["drinks"] += 1
			c["drinks_n"] = int(c.get("drinks_n", 0)) + 1
		"BUY":
			_buy(c, hh)
		"DOLE":
			_dole(hh)
		"WORK":
			metrics["work_hours"] += (float(c["task_end"]) - float(c["t1"])) / 60.0
		"LOAD":
			_porter_pick(c)
		"UNLOAD":
			_porter_drop(c)
		"SLEEP", "REST", "RELAX":
			n["sleep"] = minf(1.0, float(n["sleep"]) + 0.6)
			n["rest"] = 1.0
		"SOCIALIZE", "PLAY":
			n["social"] = 1.0
	if act in ["SOCIALIZE", "EAT"] and str((places[str(c["place"])] as Dictionary)["kind"]) == "tavern":
		n["drink"] = 1.0
	# (company is also kept at a meal or an evening at home with one's household, and at a shift with one's fellows:
	# only a lonely one walks to a venue for it; a cliff town's nearest venue is a long climb, C6b)
	if (act in ["EAT", "RELAX"] and str(c["place"]) == str(c["home"]) and (hh["members"] as Array).size() > 1) or act == "WORK":
		n["social"] = minf(1.0, float(n["social"]) + SOCIAL_KEPT)
	_choose_task(c)


## a worker leaving home for the post takes a pail: up to two meals of one food from the household's pantry (carried, so
## held by the worker: _holdings and the audit's holders count it); eaten at the post when hungry, kept till the next day
## if not
const PAIL_MEALS := 2
func _take_pail(c: Dictionary, hh: Dictionary) -> void:
	var want: float = float(PAIL_MEALS) * MEAL - KTownCarry.load_kg(c.get("pail", {}))
	if want < MEAL - 1e-9:
		return
	var pantry: Dictionary = hh["pantry"]
	var pail: Dictionary = c.get("pail", {})
	for g: String in food:
		var have: float = float(pantry.get(g, 0.0))
		# (one meal left at home for each of the household, so the pail never empties the pantry)
		var spare: float = have - float((hh["members"] as Array).size()) * MEAL
		var q: float = minf(want, floorf(spare / MEAL) * MEAL)
		if q >= MEAL:
			pantry[g] = have - q
			pail[g] = float(pail.get(g, 0.0)) + q
			c["pail"] = pail
			metrics["pails"] = int(metrics.get("pails", 0)) + 1
			return


func _buy(c: Dictionary, hh: Dictionary) -> void:
	var p: Dictionary = places[c["place"]]
	var stock: Dictionary = p["stock"]
	# (each trip starts at another good, so a house eats of all the shops sell, not sweet potato alone)
	var turn: int = int(clock_min / 1440.0) + int(str(hh["id"]).get_slice(".", 1))
	for gi in range(food.size()):
		var g: String = food[(turn + gi) % food.size()]
		if not (p["shop"] as Array).has(g):
			continue
		var need: float = float((hh["members"] as Array).size()) * MEAL * 6.0
		var pr: float = float(PRICE.get(g, 1.0)) * price_factor(g)
		var q: float = minf(need, float(stock.get(g, 0.0)))
		if float(hh["purse"]) < q * pr:
			q = float(hh["purse"]) / maxf(pr, 0.01)
		var cost: float = q * pr
		if q >= MEAL:
			stock[g] = float(stock[g]) - q
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
			_pay(_acct_hh(hh), _acct_place(p), cost, "food")
			metrics["purchases"] += 1
			return
	_dole(hh)


## the Council's dole from the granary: a move between two stocks, so a hungry house is never left walking shop to shop
func _dole(hh: Dictionary) -> void:
	var q_d := 2.0
	for g2: String in food:
		var store := _store_for(g2)
		if not store.is_empty() and float((store["stock"] as Dictionary).get(g2, 0.0)) >= q_d:
			(store["stock"] as Dictionary)[g2] = float((store["stock"] as Dictionary)[g2]) - q_d
			(hh["pantry"] as Dictionary)[g2] = float((hh["pantry"] as Dictionary).get(g2, 0.0)) + q_d
			metrics["doles"] = int(metrics.get("doles", 0)) + 1
			return
	metrics["hungry"] = int(metrics.get("hungry", 0)) + 1


# ================================================================================================================ items
func item_of(g: String) -> String:
	return "bp_" + g


func _register_goods_as_items() -> void:
	var specs := {}
	for g: String in goods:
		specs[item_of(g)] = {"label": g.replace("_", " ").capitalize(), "unit_kg": 1.0, "food": food.has(g), "stack": 50}
	KItems.register_goods(specs)


var _invs := {}


## a citizen's KInventory (made the first time it carries anything: a porter's loads, a carter's, what it bought)
func get_citizen_inventory(ci: int) -> RefCounted:
	if ci < 0 or ci >= citizens.size():
		return null
	if not _invs.has(ci):
		_invs[ci] = KInventory.new(PORTER_STRENGTH + 4.0 * _h(ci, 31))
	return _invs[ci]


# ================================================================================================================ economy
func _book(col: String, g: String, q: float) -> void:
	if not ledger.has(g):
		ledger[g] = {"opening": 0.0, "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q


func _add_into(out: Dictionary, d: Dictionary) -> void:
	for g: String in d:
		out[g] = float(out.get(g, 0.0)) + float(d[g])


func _holdings() -> Dictionary:
	var out := {}
	for g: String in goods:
		out[g] = 0.0
	for id: String in place_ids:
		_add_into(out, (places[id] as Dictionary)["stock"])
	for hh_v: Variant in households:
		_add_into(out, (hh_v as Dictionary)["pantry"])
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			_add_into(out, (sh_v as Dictionary)["cargo"])
			_add_into(out, (sh_v as Dictionary).get("unsold", {}))
	for c_v: Variant in citizens:
		if not ((c_v as Dictionary)["load"] as Dictionary).is_empty():
			_add_into(out, (c_v as Dictionary)["load"])
		if (c_v as Dictionary).has("pail"):
			_add_into(out, (c_v as Dictionary)["pail"])
	for h_v: Variant in hoists:
		for f_v: Variant in ((h_v as Dictionary)["flight"] as Array):
			_add_into(out, (f_v as Dictionary)["up"])
			_add_into(out, (f_v as Dictionary)["down"])
	for ct_v: Variant in carts:
		_add_into(out, (ct_v as Dictionary)["load"])
	_add_into(out, player_bag)
	return out


# ================================================================================================================ money
## KMoney accounts (krator/items/kmoney.gd, M1): the Council's treasury, a till for every place, a household's purse, a
## ship's sea account while it is berthed, the player's purse. Every payment is `_pay`, and the old fields
## (money["treasury"], a place's cash, a purse) mirror the balances it moves, read by the panels as before
## (RECONCILE step 2)
const KMoney := preload("res://krator/items/kmoney.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const CURRENCY := "talent"
const TREASURY := "treasury:battered_port"
const PLAYER_PURSE := 60.0
var kmoney: RefCounted = null


func _acct_hh(hh: Dictionary) -> String:
	return "hh:" + str(hh["id"])


func _acct_place(p: Dictionary) -> String:
	return "till:" + str(p["id"])


func _acct_ship(sh: Dictionary) -> String:
	return "ship:" + str(sh["id"])


## the accounts opened with what each holds now (minted: the opening balances), and the books opened
func _open_money() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Izani Talent", "talent": 1.0}})
	KTownMoney.open_account(kmoney, {"id": TREASURY, "owner": "battered_port:council", "kind": "treasury", "currency": CURRENCY,
		"settlement": "battered_port", "name": "the Council's treasury"}, float(money["treasury"]))
	for id: String in place_ids:
		var p: Dictionary = places[id]
		KTownMoney.open_account(kmoney, {"id": _acct_place(p), "owner": id, "owned_by": TREASURY, "kind": "workplace", "currency": CURRENCY,
			"settlement": "battered_port", "name": id}, float(p["cash"]))
	for hh: Dictionary in households:
		KTownMoney.open_account(kmoney, {"id": _acct_hh(hh), "owner": str(hh["id"]), "kind": "household", "currency": CURRENCY,
			"settlement": "battered_port", "name": "the house of %s" % str(hh["surname"])}, float(hh["purse"]))
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"}, PLAYER_PURSE)
	_hh_by_id.clear()
	for hh2: Dictionary in households:
		_hh_by_id[str(hh2["id"])] = hh2
	for id2: String in kmoney.get("order"):
		_mirror(id2)
	kmoney.call("open_books")


var _hh_by_id := {}


## pay as much of `amount` as `from` holds -> what was paid; both mirrors set from the balances
func _pay(from: String, to: String, amount: float, why: String) -> float:
	var k: float = KTownMoney.pay(kmoney, from, to, amount, why)
	if kmoney != null and from != to:
		_mirror(from)
		_mirror(to)
	return k


## an account's balance written into the field the sim reads for it
func _mirror(id: String) -> void:
	var v: float = KTownMoney.balance(kmoney, id)
	if id == TREASURY:
		money["treasury"] = v
	elif id.begins_with("till:"):
		var p: Dictionary = places.get(id.substr(5), {})
		if not p.is_empty():
			p["cash"] = v
	elif id.begins_with("hh:"):
		var hh: Dictionary = _hh_by_id.get(id.substr(3), {})
		if not hh.is_empty():
			hh["purse"] = v
	elif id.begins_with("ship:"):
		var sh := _ship_by_id(id.substr(5))
		if not sh.is_empty():
			sh["purse"] = v


## M1's mirror check: each field the sim reads equal to its account's balance (a write past `_pay` shows here)
func money_mirror_off() -> Array:
	if kmoney == null:
		return []
	var pairs: Array = [[TREASURY, float(money["treasury"])]]
	for id: String in place_ids:
		pairs.append([_acct_place(places[id]), float((places[id] as Dictionary)["cash"])])
	for hh: Dictionary in households:
		pairs.append([_acct_hh(hh), float(hh["purse"])])
	for sh: Dictionary in ships:
		if str(sh["state"]) == "here":
			pairs.append([_acct_ship(sh), float(sh["purse"])])
	return KTownMoney.mirror_off(kmoney, pairs)


# ================================================================================================================ governor
## the works run as the governor sets them (krator/sim/town/ktown_govern.gd, G1): an order-up-to rule over what the
## town uses, sends away by sea and holds in its stores and in its carriers' hands, so the terraces and works make
## what is wanted and a few days' cover, not tea and celadon by the tonne (RECONCILE step 2)
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
## (`least`: what the town keeps by it with no one asking: food, and what is laid in for building and repair; `GOVERN_POLICY`:
## the most the town heaps of the bulky goods its works draw on)
const GOVERN := {"cover": 3.0, "least": {"sweet_potato": 200.0, "taro": 200.0, "rice": 200.0, "wheat": 200.0, "fish": 150.0,
	"coke_coal": 60.0, "coal": 200.0, "iron-ore": 200.0, "nickel-ore": 60.0, "clay": 100.0, "marble": 100.0, "brick": 400.0, "lime": 150.0,
	"ship_timber": 300.0, "kelp": 100.0, "alkali": 30.0, "potash": 20.0, "hemp": 60.0, "fuelwood": 200.0, "leather": 30.0, "hides": 20.0,
	"sake": 80.0, "tea": 40.0, "paper": 20.0, "livestock": 60.0, "bread": 60.0, "milk": 40.0, "meat": 40.0,
	# (a few calls' lading of what the ships come for: with none kept, the crucibles stood cold once the shelf had stock)
	"nickel_steel": 150.0, "sail_hemp": 300.0, "celadon": 150.0, "uncensored_books": 60.0},
	"minBy": {"coal": 0.05, "coke_coal": 0.05, "kelp": 0.02, "fuelwood": 0.02, "fodder": 0.02, "clay": 0.05, "marble": 0.05}}
const GOVERN_POLICY := {"coal": {"max": 2000.0}, "iron-ore": {"max": 1200.0}, "nickel-ore": {"max": 400.0}, "kelp": {"max": 600.0},
	"clay": {"max": 800.0}, "marble": {"max": 600.0}, "fuelwood": {"max": 800.0}, "hemp": {"max": 600.0}, "brick": {"max": 800.0},
	"livestock": {"max": 400.0}}
## a raw good's most is never under this many times what the works' own bins of it hold (_govern_policy): capped at 800 kg,
## the clay could not fill the bins of the twelve works that burn it
const KEEPS_COVER := 1.5
var _policy := {}
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}                   # "place id#line" -> the governor's multiplier on that line's full rate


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


## the hour's look: the books observed, each works' multiplier from its outputs' demand and supply line
func _govern_hour() -> void:
	if books == null:
		books = KTownBooks.new()
		governor = KTownGovern.new(GOVERN)
		books.call("rebase", _books_totals())
	books.call("observe", clock_min, _books_totals())
	# each line is looked at by itself (a kiln's coke is wanted when its brick is not); what a good takes is its works' whole
	var works := {}
	var recipes := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["recipe"] as Dictionary).is_empty():
			continue
		works[id] = p["recipe"]
		for li in range((p["lines"] as Array).size()):
			var outs: Array = (p["lines"][li]["rc"]["out"] as Dictionary).keys().filter(func(g: Variant) -> bool: return (p["recipe"]["out"] as Dictionary).has(g))
			if not outs.is_empty():
				recipes["%s#%d" % [id, li]] = {"out": outs}
	var ins: Dictionary = KTownLines.govern_view(works)[1]
	# the supply line: the places' stocks (the households' pantries left out) and what is in carriers' hands and carts
	var pos := {}
	for id2: String in place_ids:
		_add_into(pos, (places[id2] as Dictionary)["stock"])
	for c_v: Variant in citizens:
		_add_into(pos, (c_v as Dictionary)["load"])
	for ct_v: Variant in carts:
		_add_into(pos, (ct_v as Dictionary)["load"])
	for id3: String in works:               # (and what waits in the vats and kilns: a month of sake was laid down in a day)
		for b_v: Variant in (places[id3]["hold"] as Array):
			_add_into(pos, (b_v as Dictionary)["out"])
	gov_k = governor.call("look", clock_min, books, recipes, ins, func(g: Variant) -> float: return float(pos.get(g, 0.0)), _govern_policy())
	# (a line all of whose goods stand past twice their target rests: the tea bushes left while the store is full)
	for lid: String in recipes:
		var full := true
		for g2: String in (recipes[lid]["out"] as Array):
			var v: Dictionary = (governor.get("view") as Dictionary)[g2]
			if float(v["pos"]) <= 2.0 * maxf(float(v["target"]), 1.0):
				full = false
		if full:
			gov_k[lid] = 0.0
			(governor.get("last") as Dictionary)[lid] = 0.0


## GOVERN_POLICY with each most raised to what fills the works' bins (KEEPS_COVER)
func _govern_policy() -> Dictionary:
	if not _policy.is_empty():
		return _policy
	var bins := {}
	for id: String in place_ids:
		if (places[id]["recipe"] as Dictionary).is_empty():
			continue
		for g: String in (places[id]["keep"] as Dictionary):
			bins[g] = float(bins.get(g, 0.0)) + float(places[id]["keep"][g])
	_policy = GOVERN_POLICY.duplicate(true)
	for g2: String in _policy:
		_policy[g2]["max"] = maxf(float(_policy[g2]["max"]), KEEPS_COVER * float(bins.get(g2, 0.0)))
	return _policy


## a line's pace: the governor's; one making what its own works uses up (the weaver's yarn, the smithy's iron), full while
## the works has under INNER_H hours of it at full posts, else none
const INNER_H := 8.0
func _line_k(p: Dictionary, li: int) -> float:
	var key := "%s#%d" % [p["id"], li]
	if gov_k.has(key):
		return float(gov_k[key])
	var outs: Dictionary = p["lines"][li]["rc"]["out"]
	for g: String in outs:
		if (p["recipe"]["out"] as Dictionary).has(g):
			return 1.0
	for g2: String in outs:
		var use := 0.0
		for lj in range((p["lines"] as Array).size()):
			var ln: Dictionary = p["lines"][lj]
			# (at the pace of the line that uses it: no leaf is picked to rot while the tea made from it rests)
			use += float(KTownWork.pick_inputs(ln["rc"]["in"], {}).get(g2, 0.0)) * float(ln["nominal"]) * float(gov_k.get("%s#%d" % [p["id"], lj], 1.0))
		if float((p["stock"] as Dictionary).get(g2, 0.0)) < use * INNER_H:
			return 1.0
	return 0.0


func _money_total() -> float:
	var m: float = float(money["treasury"])
	for id: String in place_ids:
		m += float((places[id] as Dictionary)["cash"])
	for hh_v: Variant in households:
		m += float((hh_v as Dictionary)["purse"])
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			m += float((sh_v as Dictionary)["purse"])
	return m


# ================================================================================================================ containers
## each place that keeps goods holds them in drawn containers (bp_goods.gd: the store pieces along an Eternian room's
## walls, on an open place's lot, in a row at a hoist's landing): its room is what they hold (I4). bp_interiors.gd draws
## every record laid here
func _lay_containers() -> void:
	var n := 0
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var recs: Array = []
		if str(p["kind"]) == "hoist":
			var hy: float = 3.8
			for h_v: Variant in hoists:
				if str((h_v as Dictionary)["head"]) == id:
					hy = float((h_v as Dictionary)["y1"])
			recs = BpGoods.landing(p["centre"], p["door"], hy)
		elif p.has("lot") and _keeps(p):
			var L: Dictionary = p["lot"]
			var occ: Array = []
			for b_v: Variant in (p["beds"] as Array):
				var lb: Vector2 = _lot_uv(L, b_v as Vector2)
				occ.append([lb.x, lb.y, 1.1, 0.6])
			recs = BpGoods.containers(L, str(p["kind"]), bool(p["outdoor"]), occ, ground)
		var kg := 0.0
		var m3 := 0.0
		for r_v: Variant in recs:
			kg += float((r_v as Dictionary)["kg"])
			m3 += float((r_v as Dictionary)["m3"])
		p["containers"] = recs
		p["cap_kg"] = kg
		p["cap_m3"] = m3
		_set_keep(p)
		n += recs.size()
	metrics["store_pieces_laid"] = n


## what a place has carried to it: a works some hours of its inputs, a shop its wares; within 0.7 of what its containers hold
const KEEP_HOURS := 8.0
const KEEP_MOST := 240.0
const KEEP_WARE := 60.0
func _set_keep(p: Dictionary) -> void:
	var keep := {}
	for g: String in ((p["recipe"] as Dictionary).get("in", {}) as Dictionary):
		if g != "water":
			keep[g] = clampf(float(p["recipe"]["in"][g]) * KEEP_HOURS, 4.0, KEEP_MOST)
	for g2: String in (p["shop"] as Array):
		if not ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g2):
			keep[g2] = maxf(float(keep.get(g2, 0.0)), KEEP_WARE)
	var kg := 0.0
	var m3 := 0.0
	for g3: String in keep:
		kg += float(keep[g3])
		m3 += float(keep[g3]) / float(BpGoods.KG_M3[g3])
	var f := minf(1.0, 0.7 * minf(float(p["cap_kg"]) / maxf(kg, 1e-6), float(p["cap_m3"]) / maxf(m3, 1e-9)))
	for g4: String in keep:
		keep[g4] = float(keep[g4]) * f
	p["keep"] = keep


## a place that keeps goods: a store, a shop or tavern, a works or terrace, the quay
func _keeps(p: Dictionary) -> bool:
	return bool(p["store"]) or not (p["shop"] as Array).is_empty() or not (p["recipe"] as Dictionary).is_empty() or str(p["kind"]) in ["harbor", "hoist"]


## a lot's frame: world (x, z) to its (u, v)
func _lot_uv(L: Dictionary, w: Vector2) -> Vector2:
	var ry := float(L.get("ry", 0.0))
	var c := cos(ry)
	var s := sin(ry)
	var dx := w.x - float(L["x"])
	var dz := w.y - float(L["z"])
	return Vector2(dx * c - dz * s, dx * s + dz * c)


## the room a place's containers have left for a good (kg)
func room_for(p: Dictionary, g: String) -> float:
	var r: float = KTownStore.room_for(p, g, BpGoods.KG_M3)
	if not (p["hold"] as Array).is_empty():           # (the batches waiting in its kilns and vats fill it too)
		var hv := KTownWork.hold_held(p["hold"], BpGoods.KG_M3)
		r = maxf(0.0, r - maxf(hv.x, hv.y * float(BpGoods.KG_M3[g])))
	return r


## what a place holds now, kg and m3
func held(pid: String) -> Vector2:
	return KTownStore.held(places[pid], BpGoods.KG_M3) + KTownWork.hold_held(places[pid]["hold"], BpGoods.KG_M3)


## the room a place will have for a good once what is on its way to it is in: what a carrier takes up for it is cut to
## this, so a load is not carried to a store that cannot take it
func room_left(pid: String, g: String) -> float:
	if not places.has(pid):
		return 0.0
	return KTownCarry.room_left(room_for(places[pid], g), _coming(pid, g))


## what is on its way to a place of a good: in the porters' and hands' loads bound there, the carts' bound there, the
## cradles in flight to a landing
func _coming(pid: String, g: String) -> float:
	var q := KTownCarry.coming_in(citizens, pid, g, func(c: Dictionary) -> String: return str(c.get("job_to", "")),
		func(c: Dictionary) -> Dictionary: return c["load"])
	q += KTownCarry.coming_in(carts, pid, g, func(ct: Dictionary) -> String: return str((ct.get("job", {}) as Dictionary).get("to", "")),
		func(ct: Dictionary) -> Dictionary: return ct["load"])
	for h_v: Variant in hoists:
		var h: Dictionary = h_v
		var dir := "up" if str(h["head"]) == pid else ("down" if str(h["foot"]) == pid else "")
		if dir == "":
			continue
		for f_v: Variant in (h["flight"] as Array):
			q += float(((f_v as Dictionary)[dir] as Dictionary).get(g, 0.0))
	return q


## kg of a good into a place's containers -> what fitted (the rest is the caller's, never written)
func _put(p: Dictionary, g: String, kg: float) -> float:
	var got: float = KTownStore.put(p, g, kg, BpGoods.KG_M3)
	if got < kg - 1e-6:
		metrics["over_room"] = float(metrics.get("over_room", 0.0)) + kg - got
	return got


## what a works' lines take an hour, at full posts, of goods its other lines make and it sends to no store: {good: kg}
func _inner_use(p: Dictionary) -> Dictionary:
	var out := {}
	for ln: Dictionary in (p["lines"] as Array):
		for g: String in (ln["rc"]["out"] as Dictionary):
			if not ((p["recipe"] as Dictionary).get("out", {}) as Dictionary).has(g):
				out[g] = 0.0
	for ln2: Dictionary in (p["lines"] as Array):
		var takes: Dictionary = KTownWork.pick_inputs(ln2["rc"]["in"], {})
		for g2: String in takes:
			if out.has(g2):
				out[g2] = float(out[g2]) + float(takes[g2]) * float(ln2["nominal"])
	return out


## what the strongroom opens with for the works, beside the tune's stock
const OPEN_STOCK := {"coal": 400.0, "salt": 60.0, "ink": 10.0, "iron": 40.0, "nickel": 4.0, "fuelwood": 100.0, "paper": 20.0, "potash": 5.0}
func _seed_stocks() -> void:
	for id: String in place_ids:
		var p: Dictionary = places[id]
		# (into its containers: what does not fit is not there)
		for gk: String in (p["keep"] as Dictionary):
			if not (p["shop"] as Array).has(gk):
				KTownStore.put(p, gk, float(p["keep"][gk]), BpGoods.KG_M3)
		# (and what its own lines make for one another, the smithy's iron and the fold's fodder, as it stands in a working week)
		for g_in: String in _inner_use(p):
			KTownStore.put(p, g_in, minf(float(_inner_use(p)[g_in]) * INNER_H, room_for(p, g_in) * 0.3), BpGoods.KG_M3)
		if p.has("open_stock"):
			for g0: String in (p["open_stock"] as Dictionary):
				KTownStore.put(p, g0, float((p["open_stock"] as Dictionary)[g0]), BpGoods.KG_M3)
		elif bool(p["store"]):
			for g: String in ["sweet_potato", "taro", "fish", "rice", "coke_coal", "sail_hemp"]:
				KTownStore.put(p, g, 60.0, BpGoods.KG_M3)
		for g: String in (p["shop"] as Array):
			KTownStore.put(p, g, minf(40.0, room_for(p, g) / float(maxi(1, (p["shop"] as Array).size()))), BpGoods.KG_M3)
		p["cash"] = 60.0
	if _rimwh_id != "":
		for gs: String in OPEN_STOCK:
			KTownStore.put(places[_rimwh_id], gs, float(OPEN_STOCK[gs]), BpGoods.KG_M3)
	money["treasury"] = 20000.0


func reset_ledger() -> void:
	ledger = {}
	var h := _holdings()
	for g: String in h.keys():
		_book("opening", g, float(h[g]))
	money["opening"] = _money_total()
	money["imported"] = 0.0
	money["exported"] = 0.0
	money["stolen"] = 0.0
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
		rows[g] = {"closing": h.get(g, 0.0), "made": L["made"], "consumed": L["consumed"], "imported": L["imported"], "exported": L["exported"], "stolen": L["stolen"], "residual": res}
		worst = maxf(worst, absf(res))
	var mres: float = _money_total() - (float(money["opening"]) + float(money["imported"]) - float(money["exported"]) - float(money["stolen"]))
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and absf(mres) < 0.01, "goods": rows}


func ledger_report() -> Dictionary:
	return get_ledger_report()


## the hour's work, on the registry: first what has waited out its hold comes out, then each works' lines run for the hands
## at work there (KTownLines.run); the made goods to the stores (the cove's to the quay, for the hoists), the shops and
## works restocked from the stores
var short := {}                   # what the works went short of, for the audit
func _produce_hour() -> void:
	var now_h: float = clock_min / 60.0
	if not metrics.has("line_diag"):
		metrics["line_diag"] = {}
		metrics["batches"] = {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["lines"] as Array).is_empty() or bool(p.get("burnt", false)):
			continue
		_book_made(KTownLines.come_due(p, now_h))
		var hands := KTownWork.hands_present(p["workers"], _cit, id, clock_min)
		if hands <= 0:
			continue
		var r: Dictionary = KTownLines.run(p, hands, {"now_h": now_h, "k": func(li: int) -> float: return _line_k(p, li),
			"space": _work_space(p), "table": _reg.call("table"), "dens": BpGoods.KG_M3, "short": short, "diag": metrics["line_diag"], "batches": metrics["batches"]})
		_book_made(r["made"])
		for gu: String in r["used"]:
			_book("consumed", gu, float(r["used"][gu]))
		if bool(r["full"]):
			metrics["works_full_hours"] = int(metrics.get("works_full_hours", 0)) + 1
	_carry_orders()


func _book_made(made: Dictionary) -> void:
	for g: String in made:
		_book("made", g, float(made[g]))
		if g != "water":
			metrics["produced"] = float(metrics["produced"]) + float(made[g])


## the light a works has (KTownWork.lit): an indoor works keeps its hearth and lamps lit; outdoors, the day
func _work_space(p: Dictionary) -> Dictionary:
	if not bool(p["outdoor"]):
		return {"indoor": true, "windows": 1, "light": true, "night": false}
	var h := _hour_of(clock_min)
	return {"indoor": false, "light": false, "night": h < 6.0 or h >= 19.0}


## the least carried off at a time of what is made a little at a time (8 kg of the rest)
const LEAST_LOAD := {"uncensored_books": 2.0, "tea": 3.0, "sail_hemp": 3.0, "nickel_steel": 4.0, "celadon": 4.0, "paper": 3.0, "potash": 1.0,
	"alkali": 2.0, "hides": 2.0, "leather": 2.0}
## the hour's orders on the book: the made goods to their stores, the shops' and works' restock from them
func _carry_orders() -> void:
	# the made goods carried to the stores (a move between two stocks): the rim's to its stores, the cove's onto the quay
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if (p["recipe"] as Dictionary).is_empty() or bool(p["store"]):
			continue
		for g: String in ((p["recipe"] as Dictionary)["out"] as Dictionary):
			# (what it sells itself, the baker's bread, stays on its shelf up to a shop's keep)
			var q3: float = float((p["stock"] as Dictionary).get(g, 0.0)) - (KEEP_WARE if (p["shop"] as Array).has(g) else 0.0)
			if q3 < float(LEAST_LOAD.get(g, 8.0)):
				continue
			var dst: Dictionary = places[_quay_id] if str(p["tier"]) == "cove" and _quay_id != "" else _nearest_store(p)
			if dst.is_empty():
				continue
			# carried by a porter (the cove) or a cart (the rim) unless the store is at the door (_order)
			if not _near_doors(p, dst):
				_order(str(p["id"]), str(dst["id"]), g, q3, 0.0)
				continue
			var q3m: float = _put(dst, g, minf(q3, room_left(str(dst["id"]), g)))
			(p["stock"] as Dictionary)[g] = float((p["stock"] as Dictionary)[g]) - q3m
	# restock: the shops and works draw what they sell and burn from the stores (paid to the treasury)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["store"]):
			continue
		for g: String in (p["keep"] as Dictionary):
			var keep: float = float(p["keep"][g])
			# (one order a good at a time: a store passed over for another keeps only what is on its way, else a shop
			# asked its whole want of each store that had once held the most)
			var open_from := ""
			var carrying := 0.0
			for w_o: Dictionary in KTownCarry._touching(book, "to", id, g):
				if str(w_o.get("use", "")) != "deliver":
					continue
				carrying += float(w_o["carrying"])
				if open_from == "" and KTownCarry.asked(w_o) > KTownCarry.MIN_ORDER:
					open_from = str(w_o["from"])
			if open_from == "" and float((p["stock"] as Dictionary).get(g, 0.0)) >= keep * 0.5:
				continue
			var src := _source_for(p, g, keep - float((p["stock"] as Dictionary).get(g, 0.0)) - carrying, open_from)
			for w_p: Dictionary in KTownCarry._touching(book, "to", id, g):
				if str(w_p.get("use", "")) == "deliver" and str(w_p["from"]) != str(src.get("id", "")):
					w_p["kg"] = float(w_p["carrying"])
					KTownCarry.close_if_done(book, str(w_p["key"]))
			if src.is_empty() or src == p:
				continue
			# (the works are the Council's, their goods go to its stores unpaid and their inputs come so; a shop buys its wares)
			var pr: float = float(PRICE.get(g, 1.0)) * 0.8 if (p["shop"] as Array).has(g) else 0.0
			# a store across the town sends it by a carrier, paid for as it comes in; a store of the other tier sends
			# nothing (the hoists carry between the tiers). Before, it was written from the store into the shop: the
			# quay's paktong and jade into cove:14, 305 m off (I2, RECONCILE step 2)
			if not _near_doors(p, src):
				if str(src["tier"]) != str(p["tier"]):
					continue
				_order(str(src["id"]), str(p["id"]), g, keep - float((p["stock"] as Dictionary).get(g, 0.0)) - carrying, pr)
				continue
			var q: float = minf(keep - float((p["stock"] as Dictionary).get(g, 0.0)), float((src["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(str(src["id"])).get(g, 0.0)))
			q = minf(q, room_left(str(p["id"]), g))
			if q <= 0.0:
				continue
			if float(p["cash"]) < q * pr:
				q = float(p["cash"]) / maxf(pr, 0.01)
			if q <= 0.0:
				continue
			q = _put(p, g, q)
			(src["stock"] as Dictionary)[g] = float((src["stock"] as Dictionary)[g]) - q
			_pay(_acct_place(p), TREASURY, q * pr, "stock from the stores")


## the store a place draws a good from: where its open order stands while that store can still fill a load of it, else the
## soonest walked to of those that hold a load no one else has asked for, else the one holding most (by most
## alone, the shops' and works' orders lay two to four hours off, and no hand could carry them)
const DRAW_LOAD := 25.0
func _source_for(p: Dictionary, g: String, need: float, open_from: String) -> Dictionary:
	var least: float = maxf(1.0, minf(need, DRAW_LOAD))
	if open_from != "" and places.has(open_from) and float((places[open_from]["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(open_from).get(g, 0.0)) >= least:
		return places[open_from]
	var near: Array = []
	for id: String in place_ids:
		var q: Dictionary = places[id]
		if not bool(q["store"]) or str(q["tier"]) != str(p["tier"]) or q == p:
			continue
		var have: float = float((q["stock"] as Dictionary).get(g, 0.0))
		if have < least or have - float(_reserved_at(id).get(g, 0.0)) - KTownCarry.promised_from(book, id, g) < least:
			continue
		near.append([_store_walk(id, p), id])
	near.sort()
	return places[str(near[0][1])] if not near.is_empty() else _store_for(g, str(p["tier"]))


## the way from a store to a place along the streets, metres: one pass over the ways a store, kept (a route traced to
## each store for every shop and works took a minute of the town's setting up)
var _store_tree := {}
func _store_walk(store_id: String, p: Dictionary) -> float:
	if not _store_tree.has(store_id):
		_store_tree[store_id] = walk.dist_from(nearest_nav(places[store_id]["door"], str(places[store_id]["tier"])))
	var tree: PackedFloat32Array = _store_tree[store_id]
	var n := nearest_nav(p["door"], str(p["tier"]))
	return tree[n] + nav_pt(n).distance_to(p["door"]) if n >= 0 and n < tree.size() else INF


## the store of a place's tier its hands reach soonest (by the walk, _walk_between): a terrace's crop to the store
## holding most of it was over an hour's walk for most of the rim, and stood uncarried (RECONCILE step 2)
func _nearest_store(p: Dictionary) -> Dictionary:
	var key := "store>" + str(p["id"])
	if not _store_near.has(key):
		var best := ""
		var bm := INF
		for id: String in place_ids:
			var q: Dictionary = places[id]
			if not bool(q["store"]) or str(q["tier"]) != str(p["tier"]):
				continue
			if (q["door"] as Vector2).distance_to(p["door"] as Vector2) / WALK_M_MIN >= bm:
				continue
			var m := _walk_between(str(p["id"]), id)
			if m < bm:
				bm = m
				best = id
		_store_near[key] = best
	var b_id: String = str(_store_near[key])
	return places[b_id] if b_id != "" else _store_for("", str(p["tier"]))


## a move between two stocks with no carrier only between doors this close (the audit's hand-over reach)
const NEAR_DOORS_M := 10.0
func _near_doors(a: Dictionary, b: Dictionary) -> bool:
	return (a["door"] as Vector2).distance_to(b["door"] as Vector2) <= NEAR_DOORS_M


## THE ORDER BOOK (krator/sim/town/ktown_carry.gd; RECONCILE step 7b): every move of goods the town asks for is a want on
## one book, told apart by the host's field `use`:
##   "deliver"  a standing want a (from, to, good) between two places of a tier (made goods to their store, a shop's or a
##              works' restock from it), set to the hour's want (`standing`); the cove's porters (_porter_job), the rim's
##              carts (_cart_job) and a place's own hands (_hand_job) take loads of it, a restock paid at `pay` a unit as
##              it lands. Kept in `tier`.
##   "down"     a good the ships want down the hoists (one a good, kind "hoist", from the rim's stores to the quay): the
##              carts bring it to a hoist's head (their CART_CAP a trip in `claimed`), the cradles lower it (its kg falls)
##   "ship"     a ship's outbound from its store, carried aboard by the porters (kind "porter", its ship in `ship`)
## The carriers are records on it (KTownCarry.carrier): the hoists' cradles (kind "hoist", their two ends), the ships'
## holds (KTownCarry.ship: the ship's cargo is its load).
var book := KTownCarry.book()


## the book's wants of one use, in posting order
func _wants_of(use: String) -> Array:
	return KTownCarry.wants(book).filter(func(w: Dictionary) -> bool: return str(w.get("use", "")) == use)


func _order(from_id: String, to_id: String, g: String, q: float, pay: float) -> void:
	if KTownCarry.standing(book, from_id, to_id, g, q, {"pay": pay, "tier": str((places[from_id] as Dictionary)["tier"]), "use": "deliver",
			"since": clock_min}):
		metrics["delivery_orders"] = int(metrics.get("delivery_orders", 0)) + 1


## what of a delivery can be taken up now: what it still asks, the stock at its source less the ships' outbound, and for
## a paid restock what the buyer's purse holds
func _delivery_avail(d: Dictionary) -> float:
	var src: Dictionary = places[d["from"]]
	var g: String = d["g"]
	var q: float = minf(KTownCarry.asked(d), float((src["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(str(d["from"])).get(g, 0.0)))
	if float(d["pay"]) > 0.0:
		q = minf(q, float((places[d["to"]] as Dictionary)["cash"]) / float(d["pay"]))
	return q


## a hand at a works or shop carries its place's deliveries within an hour's walk: its made goods to the store, its
## restock from it (as many hands as there are loads); the porters and the carts take the rest
const HAND_WALK_MIN := 60.0
## the farthest its hands go for what the place has run out of (they would stand idle: the kelp grows on the north terraces,
## its kilns stand in the east), and the least a second hand is sent for on one order
const HAND_FAR_MIN := 130.0
const HAND_SHARE_KG := 10.0
func _hand_job(c: Dictionary) -> Dictionary:
	var load: Dictionary = c.get("load", {})
	if not load.is_empty():
		var to: String = str(c.get("job_to", c["work"]))
		return {"place": to if places.has(to) else str(c["work"]), "act": "UNLOAD", "dur": 1.5}
	var w: String = str(c["work"])
	var wp: Dictionary = places.get(w, {})
	if wp.is_empty() or bool(wp["store"]) or ((wp["recipe"] as Dictionary).is_empty() and (wp["shop"] as Array).is_empty()):
		return {}
	# (the fullest load first, not the first on the book: a hand's hour spent on 8 kg left 90 standing)
	var best: Dictionary = {}
	var bq := 0.5
	for d: Dictionary in _wants_of("deliver"):
		if str(d["from"]) != w and str(d["to"]) != w:
			continue
		var q: float = minf(_delivery_avail(d) - float(d["claimed"]), PORTER_LOAD)
		if q <= bq or (float(d["claimed"]) > 0.0 and q < HAND_SHARE_KG):
			continue
		var g: String = d["g"]
		var bare: bool = str(d["to"]) == w and q >= HAND_SHARE_KG and float((wp["stock"] as Dictionary).get(g, 0.0)) < 0.25 * float((wp["keep"] as Dictionary).get(g, 0.0))
		if _walk_between(str(d["from"]), str(d["to"])) > (HAND_FAR_MIN if bare else HAND_WALK_MIN):
			continue
		bq = q
		best = d
	if best.is_empty():
		return {}
	best["claimed"] = float(best["claimed"]) + PORTER_LOAD
	c["job_dir"] = "deliver"
	c["job_key"] = best["key"]
	c.erase("job_ship")
	metrics["delivery_hand_jobs"] = int(metrics.get("delivery_hand_jobs", 0)) + 1
	return {"place": best["from"], "act": "LOAD", "dur": 1.5}


## a load of a delivery taken up at its source (into the carrier's hands or cart): at most what is available, the
## carrier's room and the room left at its end; on its way now (KTownCarry.take_up) -> the kg taken
func _delivery_take(d: Dictionary, room: float, into: Dictionary) -> float:
	var g: String = d["g"]
	var q: float = minf(minf(_delivery_avail(d), room), room_left(str(d["to"]), g))
	if q <= 0.05:
		return 0.0
	var stock: Dictionary = (places[d["from"]] as Dictionary)["stock"]
	stock[g] = float(stock[g]) - q
	into[g] = float(into.get(g, 0.0)) + q
	KTownCarry.take_up(d, q)
	return q


## a delivery's load set down at its end (KTownCarry.landed): paid for (a restock), and the want closed once nothing is
## asked, carried or claimed of it
func _delivery_done(key: String, q: float) -> void:
	var d: Dictionary = KTownCarry.want_of(book, key)
	if d.is_empty():
		return
	KTownCarry.landed(d, q)
	var to: Dictionary = places[d["to"]]
	var pr: float = minf(float(d["pay"]) * q, maxf(0.0, float(to["cash"])))
	if pr > 0.0:
		_pay(_acct_place(to), TREASURY, pr, "stock delivered")
	metrics["delivery_loads"] = int(metrics.get("delivery_loads", 0)) + 1
	KTownCarry.close_if_done(book, key)


## a good the ships want down the hoists: its want on the book (`make`: posted when there is none)
func _down_want(g: String, make: bool = false) -> Dictionary:
	var w: Dictionary = KTownCarry.want_of(book, "down>" + g)
	if w.is_empty() and make:
		w = KTownCarry.want(book, "", _quay_id, g, 0.0, {"key": "down>" + g, "kind": "hoist", "use": "down", "min_kg": 0.0})
	return w


func _down_kg(g: String) -> float:
	return float(_down_want(g).get("kg", 0.0))


## the ships' wants down the hoists, {good: kg} (the trade report's)
func down_orders() -> Dictionary:
	var out := {}
	for w: Dictionary in _wants_of("down"):
		out[w["g"]] = float(w["kg"])
	return out


## a ship's outbound still to be taken up at its store, {good: kg}
func _to_load(sh: Dictionary) -> Dictionary:
	var out := {}
	for g: String in (sh["out"] as Dictionary):
		out[g] = KTownCarry.asked((sh["out"] as Dictionary)[g])
	return out


## the store holding most of a good (on a tier first)
func _store_for(g: String, tier: String = "") -> Dictionary:
	var best: Dictionary = {}
	var bq := -1.0
	for pass_i in range(2):
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if not bool(p["store"]) or (pass_i == 0 and tier != "" and str(p["tier"]) != tier):
				continue
			var q: float = float((p["stock"] as Dictionary).get(g, 0.0))
			if q > bq:
				bq = q
				best = p
		if bq > 0.0:
			return best
	return best


## the perishables of the places' stocks (not the households' larders) a night (krator/sim/town/ktown_spoil.gd, S1):
## fresh fish, roots and the cave mushroom (alecap) rot; grain keeps
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const SPOIL := {"fish": 0.06, "sweet_potato": 0.01, "taro": 0.012, "rice": 0.002, "wheat": 0.002, "alecap": 0.03,
	"bread": 0.1, "meat": 0.3, "milk": 0.3, "flour": 0.003, "hides": 0.02, "fodder": 0.01, "tea-leaf": 0.08}


func _end_of_day() -> void:
	var stores: Array = []
	for id_s: String in place_ids:
		stores.append((places[id_s] as Dictionary)["stock"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g_s: Variant in rot:
		_book("spoiled", str(g_s), float(rot[g_s]))
	# the tills' takings past a float of 40 to the treasury, then the wages: up to 2.5 a worker from what it holds over 2000
	var tills: Array = []
	for id: String in place_ids:
		tills.append(_acct_place(places[id]))
	var earners: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and str(c["age"]) == "adult" and not bool(c.get("dead", false)):
			earners.append(_acct_hh(_hh(c)))
	var pay: float = KTownMoney.day_close(kmoney, tills, TREASURY, earners, {"float": 40.0, "cap": 2.5, "reserve": 2000.0}, _pay)
	if pay >= 0.0:
		metrics["wage"] = pay
		metrics["wages_unpaid_share"] = clampf(1.0 - pay / 2.5, 0.0, 1.0)


# ------------------------------------------------------------------------------------------------ prices (Skywatch's rule)
const PRICE_MEMORY_H := 48.0
const PRICE_MIN := 0.6
const PRICE_MAX := 2.2
const PRICE_SHORT := 1.35
const PRICE_GLUT := 0.75
var _price_ref := {}
var _price_fac := {}


func _tick_prices(hrs: float) -> void:
	KTownMoney.ema_prices(_holdings(), goods, _price_ref, _price_fac, hrs, {"memory_h": PRICE_MEMORY_H, "lo": PRICE_MIN, "hi": PRICE_MAX})


func price_factor(good: String) -> float:
	return float(_price_fac.get(good, 1.0))


# ================================================================================================================ ships
## the four SIM.trade lines (bp-sim.json trades): each line's carriers come in on a period of its `minutes` at sea and
## `mins` at the berth, staggered; each berths at its line's berths (the contraband luggers in the cave vault), is unloaded
## by the riggers, sells its cargo to the Council, takes on its outbound and sails
const LINE_BERTHS := {"bpBlockadeLugger": ["berth:lugger_cave_1", "berth:lugger_cave_2", "berth:lugger_kettle_1", "berth:lugger_kettle_2"],
	"yonniTradeGalley": ["berth:yonni_galley_1", "berth:lugger_kettle_1"], "hkWhaler": ["berth:hk_whaler_1", "berth:ark_tri_1"],
	"bpDeltaSkiff": ["berth:skiff_delta_1", "berth:skiff_delta_2"]}
var berths := {}
var _ship_made := {}
const THROAT := Vector2(0.0, 392.0)


func _berth(id: String) -> Dictionary:
	if berths.is_empty():
		for b_v: Variant in (laid.get("berths", []) as Array):
			var b: Dictionary = b_v
			berths[str(b["id"])] = b
	return berths.get(id, {})


## the water route from a line's hub through the jaws' throat to a berth (the vault's through its mouth)
func _ship_route(hub: Vector2, b: Dictionary) -> Array:
	var bp := Vector2(float(b["x"]), float(b["z"]))
	var r: Array = [hub, THROAT + Vector2(0, 80), THROAT, THROAT + Vector2(0, -90)]
	match str(b.get("where", "kettle")):
		"vault":
			var mouth: Dictionary = ((laid.get("extras", {}) as Dictionary).get("vault", {}) as Dictionary).get("mouth", {"x": -212, "z": -5})
			var mv := Vector2(float(mouth["x"]), float(mouth["z"]))
			r.append(mv + Vector2(70, 0))
			r.append(mv)
		"hoist":
			r.append(Vector2(bp.x, -60.0))
			r.append(Vector2(bp.x, -98.0))
		_:
			r.append(Vector2(bp.x, bp.y + 50.0))
	r.append(bp)
	return r


func _hub_of(line: Dictionary) -> Vector2:
	var hid := "hub_" + str(line.get("partner", ""))
	for n_v: Variant in ((tune.get("nav", {}) as Dictionary).get("nodes", []) as Array):
		if str((n_v as Dictionary)["id"]) == hid:
			return Vector2(float((n_v as Dictionary)["x"]), float((n_v as Dictionary)["z"])) + Vector2(0, 260)
	return Vector2(0, 800)


func _spawn_due_ships(initial: bool) -> void:
	for lid: String in lines:
		var line: Dictionary = lines[lid]
		var per: float = float(line.get("minutes", 360)) + float(line.get("mins", 60))
		var nc: int = maxi(1, int(line.get("carriers", 1)))
		for k in range(nc):
			var off: float = 360.0 + float(line.get("stagger", 0)) + float(k) * per / float(nc)
			var n: int = int(floor((clock_min - off) / per))
			for nn in range(n, n + 2):
				var t_arr: float = off + float(nn) * per
				var id := "%s.%d.%d" % [lid, k, nn]
				if _ship_made.has(id) or t_arr > clock_min + 600.0:
					continue
				var hub := _hub_of(line)
				var vessel: String = str(line.get("vessel", "bpBlockadeLugger"))
				var bid := _free_berth(vessel, t_arr, bool(line.get("contraband", false)))
				var b := _berth(bid)
				if b.is_empty():
					continue
				var route := _ship_route(hub, b)
				var L := 0.0
				for i in range(route.size() - 1):
					L += (route[i] as Vector2).distance_to(route[i + 1])
				var t_start: float = t_arr - L / SHIP_M_MIN
				if t_start < clock_min - 1.0 and (initial or t_arr <= clock_min):
					_ship_made[id] = true
					continue           # (one already in when the clock started: not booked half-way)
				_ship_made[id] = true
				var cargo := {}
				for g: String in (line.get("inn", []) as Array):
					cargo[g] = float(((line.get("expect", {}) as Dictionary).get("battered_port", {}) as Dictionary).get(g, 30.0)) * (0.8 + 0.4 * _h(nn, k, 51))
				var store: String = _vault_id if str(b.get("where", "")) == "vault" and _vault_id != "" else _quay_id
				var sh := {"id": id, "line": lid, "name": "%s (%s)" % [str(b.get("vessel", {}).get("name", vessel)), str(line.get("partnerName", ""))], "vessel": vessel,
					"rs_key": str((b.get("vessel", {}) as Dictionary).get("rsKey", "vothDhow")), "berth": bid, "where": str(b.get("where", "kettle")),
					"from": lid, "state": "coming", "route": route, "route_len": L, "t_start": t_start, "t_arrive": t_arr, "t_leave": t_arr + float(line.get("mins", 60)),
					"cargo": cargo, "purse": 400.0 + 400.0 * _h(nn, k, 52), "out": {}, "loaded": 0.0, "camels": 1, "drovers": 0,
					"store": store,
					# (its hold as a carrier on the order book: the hull's burden, its berth and its store; its cargo the load)
					"cr": KTownCarry.ship(id, float(HOLD_KG.get(vessel, HOLD_KG_ELSE)), bid, [store])}
				(sh["cr"] as Dictionary)["load"] = cargo
				ships.append(sh)
				_berth_place(sh)


func _free_berth(vessel: String, t_arr: float, contraband: bool) -> String:
	var cands: Array = LINE_BERTHS.get(vessel, ["berth:lugger_kettle_1"])
	if vessel == "bpBlockadeLugger" and not contraband:
		cands = ["berth:lugger_kettle_1", "berth:lugger_kettle_2"]
	for bid: String in cands:
		var busy := false
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			if str(sh["berth"]) == bid and str(sh["state"]) != "gone" and t_arr < float(sh["t_leave"]) + MAX_DWELL + 30.0 and t_arr > float(sh["t_start"]) - 30.0:
				busy = true
		if not busy:
			return bid
	return ""


## the porters' place by a ship: the quay's edge at its berth (an anchored hull's boats bring its cargo to the quay steps)
func _berth_place(sh: Dictionary) -> void:
	var pid := "bp.berth.%s" % str(sh["berth"]).get_slice(":", 1)
	if places.has(pid):
		sh["pplace"] = pid
		return
	var b := _berth(str(sh["berth"]))
	var bp := Vector2(float(b["x"]), float(b["z"]))
	var at: Vector2
	var tier := "cove"
	var y := NAN
	if str(b.get("where", "")) == "vault":
		at = nav_pt(nearest_nav(bp, "cove"))
		y = 3.2
	else:
		at = Vector2(clampf(bp.x, -250.0, 250.0), -104.0)
	var p := _add_place(pid, {"kind": "berth", "acts": ["WORK"], "hours": [0, 24], "outdoor": true, "tier": tier, "y": y, "name": "the berth"})
	p["door"] = at
	p["centre"] = at
	for s in range(8):
		(p["spots"] as Array).append(at + Vector2(-5.0 + 1.5 * s, -1.0 - 1.2 * float(s % 2)))
	sh["pplace"] = pid


func _ship_pos(sh: Dictionary, t: float) -> Dictionary:
	var route: Array = sh["route"]
	var L: float = float(sh["route_len"])
	var s: float
	var back := false
	if t < float(sh["t_arrive"]):
		s = (t - float(sh["t_start"])) * SHIP_M_MIN
	elif t < float(sh["t_leave"]) or str(sh["state"]) == "here":
		s = L
	else:
		s = L - (t - float(sh["t_leave"])) * SHIP_M_MIN
		back = true
	if s < 0.0 or s > L + 1e-3:
		return {"on": false}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s - 1e-6:
			var p: Vector2 = a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0))
			var d: Vector2 = (b - a).normalized() * (-1.0 if back else 1.0)
			if s >= L - 1e-3:
				var bb := _berth(str(sh["berth"]))
				return {"pos": p, "yaw": float(bb.get("ry", 0.0)), "moving": false, "on": true}
			return {"pos": p, "yaw": atan2(d.x, d.y), "moving": true, "on": true}
		acc += sl
	return {"on": false}


## Esper's name (es_host draws a dot for each): where a ship is
func _caravan_pose(cv: Dictionary, _k: int, t: float) -> Dictionary:
	return _ship_pos(cv, t)


func _tick_ships() -> void:
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		var line: Dictionary = lines.get(str(sh["line"]), {})
		if str(sh["state"]) == "coming" and clock_min >= float(sh["t_arrive"]):
			sh["state"] = "here"
			metrics["caravan_arrivals"] += 1
			metrics["arrivals:" + str(sh["line"])] = int(metrics.get("arrivals:" + str(sh["line"]), 0)) + 1
			for g: String in (sh["cargo"] as Dictionary):
				_book("imported", g, float((sh["cargo"] as Dictionary)[g]))
			# the ship's purse: an account of the sea's, opened as it berths, its coin minted there (from off the map),
			# burned as it sails
			if kmoney != null and not bool(kmoney.call("has", _acct_ship(sh))):
				kmoney.call("account", {"id": _acct_ship(sh), "owner": str(sh["id"]), "kind": "caravan", "currency": CURRENCY,
					"settlement": "sea", "name": str(sh.get("name", sh["id"]))})
				kmoney.call("mint", _acct_ship(sh), int(round(float(sh["purse"]) * KMoney.MINOR)), "a ship's purse")
				_mirror(_acct_ship(sh))
			money["imported"] = float(money["imported"]) + float(sh["purse"])     # (as minted: whole hundredths)
			_trade(sh)
			_news_ship_in(sh)
		elif str(sh["state"]) == "here":
			var done: bool = (sh["cargo"] as Dictionary).is_empty() or KTownCarry.load_kg(sh["cargo"]) < 0.5
			var loaded: bool = KTownCarry.load_kg(_to_load(sh)) < 0.5
			if clock_min >= float(sh["t_arrive"]) + float(line.get("mins", 60)) and ((done and loaded) or clock_min >= float(sh["t_arrive"]) + MAX_DWELL):
				_ship_leave(sh)
	var keep: Array = []
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) == "gone" and clock_min > float(sh["t_leave"]) + float(sh["route_len"]) / SHIP_M_MIN + 5.0:
			continue
		keep.append(sh)
	ships.clear()
	ships.append_array(keep)


func _ship_leave(sh: Dictionary) -> void:
	sh["state"] = "gone"
	sh["t_leave"] = clock_min
	metrics["caravan_departures"] += 1
	metrics["departures:" + str(sh["line"])] = int(metrics.get("departures:" + str(sh["line"]), 0)) + 1
	for g: String in (sh["cargo"] as Dictionary):
		_book("exported", g, float((sh["cargo"] as Dictionary)[g]))
	for g_u: String in (sh.get("unsold", {}) as Dictionary):
		_book("exported", g_u, float((sh["unsold"] as Dictionary)[g_u]))
	sh["unsold"] = {}
	money["exported"] = float(money["exported"]) + float(sh["purse"])
	_news_ship_out(sh)
	# what it did not take is no longer wanted down the hoists, and its outbound leaves the book
	for g: String in (sh["out"] as Dictionary):
		var ow: Dictionary = (sh["out"] as Dictionary)[g]
		var dw := _down_want(g)
		if not dw.is_empty():
			KTownCarry.less(book, str(dw["key"]), minf(float(dw["kg"]), KTownCarry.asked(ow)))
		KTownCarry.drop(book, ow)
	sh["out"] = {}
	sh["cargo"] = {}
	(sh["cr"] as Dictionary)["load"] = sh["cargo"]
	if kmoney != null and bool(kmoney.call("has", _acct_ship(sh))):
		kmoney.call("burn", _acct_ship(sh), int(kmoney.call("balance", _acct_ship(sh))), "a ship sailed")
	sh["purse"] = 0.0


## at the berth: the ship sells its cargo to the Council's factors (the treasury pays, at the town's price and what the
## news has made of it) and orders its outbound from the town's stores (the porters load it; what is up on the rim comes
## down the hoists)
func _trade(sh: Dictionary) -> void:
	var line: Dictionary = lines.get(str(sh["line"]), {})
	var outbound := {}
	# the factors buy what the town can use or ship on: what stays aboard sails on with the ship (booked out as it goes)
	var unsold := {}
	for g0: String in (sh["cargo"] as Dictionary).keys():
		var q0: float = float((sh["cargo"] as Dictionary)[g0])
		var take: float = clampf(_factor_want(g0) - _held_for_factors(g0, sh), 0.0, q0)
		if take < 1.0:
			take = 0.0
		if q0 - take > 1e-6:
			unsold[g0] = q0 - take
			if take > 0.0:
				(sh["cargo"] as Dictionary)[g0] = take
			else:
				(sh["cargo"] as Dictionary).erase(g0)
	sh["unsold"] = unsold
	if not unsold.is_empty():
		metrics["cargo_left_aboard"] = float(metrics.get("cargo_left_aboard", 0.0)) + KTownCarry.load_kg(unsold)
	for g: String in (sh["cargo"] as Dictionary):
		var q: float = float((sh["cargo"] as Dictionary)[g])
		var pay: float = q * float(PRICE.get(g, 1.0)) * 0.85 * price_factor(g) * float(_trade_bias(sh, g, "in")["price"])
		pay = minf(pay, maxf(0.0, float(money["treasury"])))
		_pay(TREASURY, _acct_ship(sh), pay, "cargo bought")
	sh["sold"] = (sh["cargo"] as Dictionary).duplicate()
	var store_id: String = str(sh["store"])
	for g: String in (line.get("out", []) as Array):
		var want: float = float(((line.get("expect", {}) as Dictionary).get(str(line.get("partner", "")), {}) as Dictionary).get(g, 30.0)) * float(_trade_bias(sh, g, "out")["qty"])
		var held := 0.0
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if bool(p["store"]):
				held += float((p["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(id).get(g, 0.0))
		var q2: float = minf(want, held * 0.5)
		# (what the hold has room for: its burden less what is aboard and what is already ordered aboard)
		q2 = minf(q2, ship_cap(sh) - ship_kg(sh) - KTownCarry.load_kg(outbound))
		var pr: float = float(PRICE.get(g, 1.0)) * 1.1 * price_factor(g)
		q2 = minf(q2, float(sh["purse"]) / maxf(pr, 0.01) * 0.8)
		if q2 < 1.0:
			continue
		outbound[g] = q2
		var here_q: float = float(((places[store_id] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) - float(_reserved_at(store_id).get(g, 0.0))
		if here_q < q2:
			if store_id == _vault_id:
				# (the vault's luggers take what the vault holds and what the quay sends through the passage, carried by
				# the porters: it was written from the quay into the vault, 305 m, I2)
				var dv: Dictionary = KTownCarry.want_of(book, KTownCarry.order_key(_quay_id, _vault_id, g))
				_order(_quay_id, _vault_id, g, (KTownCarry.asked(dv) if not dv.is_empty() else 0.0) + q2 - maxf(0.0, here_q), 0.0)
			else:
				KTownCarry.less(book, str(_down_want(g, true)["key"]), -(q2 - maxf(0.0, here_q)))
	# the outbound on the book: a want a good from the ship's store aboard, for the porters
	for g: String in outbound:
		(sh["out"] as Dictionary)[g] = KTownCarry.want(book, store_id, "ship:" + str(sh["id"]), g, float(outbound[g]),
			{"key": "ship>%s>%s" % [str(sh["id"]), g], "kind": "porter", "use": "ship", "ship": str(sh["id"]), "min_kg": 0.0})
	metrics["caravan_trades"] += 1


## a hull's burden (kg of cargo its hold takes at a safe draught): the skiff an open boat, the lugger a small fast
## two-master, the galley and the whaler deep-hulled traders (CARGO.md: a ship holds what its hold and draught allow).
## The lines' lots are far below these; the limit is what the loading is bounded by
const HOLD_KG := {"bpDeltaSkiff": 1500.0, "bpBlockadeLugger": 8000.0, "yonniTradeGalley": 30000.0, "hkWhaler": 40000.0}
const HOLD_KG_ELSE := 6000.0


func ship_cap(sh: Dictionary) -> float:
	return float((sh["cr"] as Dictionary)["cap_kg"])


## what a ship has aboard: its cargo (inbound not yet ashore, outbound loaded) and what the factors did not buy
func ship_kg(sh: Dictionary) -> float:
	return KTownCarry.load_kg((sh["cr"] as Dictionary)["load"]) + KTownCarry.load_kg(sh.get("unsold", {}))


## how much of a good the Council's factors want on hand: two visits' worth of what the lines carry out of it, or the
## governor's target for what the town uses of it, whichever is more, and a shelf for the market
const FACTOR_VISITS := 2.0
const FACTOR_SHELF := 40.0


func _factor_want(g: String) -> float:
	var out_q := 0.0
	for lid: String in lines:
		var L: Dictionary = lines[lid]
		if (L.get("out", []) as Array).has(g):
			out_q += float(((L.get("expect", {}) as Dictionary).get(str(L.get("partner", "")), {}) as Dictionary).get(g, 30.0))
	var view: Dictionary = governor.get("view") if governor != null else {}
	var town_q: float = float((view[g] as Dictionary)["target"]) if view.has(g) else 0.0
	return maxf(FACTOR_VISITS * out_q, town_q) + FACTOR_SHELF


## what the town holds of a good for the factors' reckoning: its places' stocks and what other ships at the berths are
## landing
func _held_for_factors(g: String, sh: Dictionary) -> float:
	var q := 0.0
	for id: String in place_ids:
		q += float(((places[id] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
	for o_v: Variant in ships:
		var o: Dictionary = o_v
		if o != sh and str(o["state"]) == "here":
			q += float((o["cargo"] as Dictionary).get(g, 0.0))
	return q


func _move_between(a: String, b: String, g: String, q: float) -> float:
	if a == "" or b == "" or not places.has(a) or not places.has(b):
		return 0.0
	var sa: Dictionary = (places[a] as Dictionary)["stock"]
	var m: float = minf(minf(q, float(sa.get(g, 0.0))), room_for(places[b], g))
	if m <= 0.0:
		return 0.0
	m = _put(places[b], g, m)
	sa[g] = float(sa[g]) - m
	return m


## goods at a store promised to a ship in (what the hoists and the shops must leave)
func _reserved_at(store_id: String) -> Dictionary:
	var out := {}
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) == "here" and str(sh["store"]) == store_id:
			_add_into(out, _to_load(sh))
	return out


## a rigger's next job by a ship: carry its cargo ashore, or the outbound aboard ({} none)
func _porter_job(c: Dictionary) -> Dictionary:
	if not ((c["load"] as Dictionary).is_empty()):
		var sh0 := _ship_by_id(str(c.get("job_ship", "")))
		var to: String = str(c.get("job_to", _quay_id))
		if to == "ship" and not sh0.is_empty():
			return {"place": sh0["pplace"], "act": "UNLOAD", "dur": 1.5}
		return {"place": to if places.has(to) else _quay_id, "act": "UNLOAD", "dur": 1.5}
	var tier: String = str((places[str(c["work"])] as Dictionary)["tier"])
	if tier != "cove":
		return {}
	# a hoist's crew works its hoist: a crew off carrying for the ships leaves the cradles standing (_crew_at)
	if str((places[str(c["work"])] as Dictionary)["kind"]) == "hoist":
		return {}
	# what a cradle lowered is cleared from its foot first: the foot holds only two cradles' loads, and the ships load
	# from the quay what comes down
	for h_u: Variant in hoists:
		var hu: Dictionary = h_u
		var foot_u: Dictionary = places[hu["foot"]]
		var down_kg := 0.0
		for g_u: String in (foot_u["stock"] as Dictionary):
			if (hu["landed"] as Dictionary).has(g_u):
				down_kg += float((foot_u["stock"] as Dictionary)[g_u])
		if down_kg - float(hu["claimed_unfeed"]) > 0.5:
			hu["claimed_unfeed"] = float(hu["claimed_unfeed"]) + PORTER_LOAD
			c["job_dir"] = "unfeed"
			c["job_hoist"] = int(hu["i"])
			c.erase("job_ship")
			return {"place": foot_u["id"], "act": "LOAD", "dur": 1.5}
	for sh_v: Variant in ships:
		var sh: Dictionary = sh_v
		if str(sh["state"]) != "here":
			continue
		var claimed: float = float(sh.get("claimed_in", 0.0))
		if KTownCarry.load_kg(sh["cargo"]) - claimed > 0.5:
			sh["claimed_in"] = claimed + PORTER_LOAD
			c["job_ship"] = sh["id"]
			c["job_dir"] = "in"
			return {"place": sh["pplace"], "act": "LOAD", "dur": 1.5}
		var st: Dictionary = (places[str(sh["store"])] as Dictionary)["stock"]
		var claimed_out: float = float(sh.get("claimed_out", 0.0))
		var avail := 0.0
		for g: String in (sh["out"] as Dictionary):
			avail += minf(KTownCarry.asked((sh["out"] as Dictionary)[g]), float(st.get(g, 0.0)))
		if avail - claimed_out > 0.5:
			sh["claimed_out"] = claimed_out + PORTER_LOAD
			c["job_ship"] = sh["id"]
			c["job_dir"] = "out"
			return {"place": sh["store"], "act": "LOAD", "dur": 1.5}
	# the hoists: the quay's goods for the rim carried to a foot that has less than a cradle waiting, and what a cradle
	# lowered carried from the foot to the quay
	if _quay_id != "":
		var quay: Dictionary = places[_quay_id]
		var reserved := _reserved_at(_quay_id)
		for h_v: Variant in hoists:
			var h: Dictionary = h_v
			var foot: Dictionary = places[h["foot"]]
			var landed: Dictionary = h["landed"]
			var at_foot := 0.0
			var to_quay := 0.0
			for g: String in (foot["stock"] as Dictionary):
				if landed.has(g):
					to_quay += float((foot["stock"] as Dictionary)[g])
				else:
					at_foot += float((foot["stock"] as Dictionary)[g])
			if to_quay - float(h["claimed_unfeed"]) > 0.5:
				continue                # (taken first, above the ships)
			if not _crew_at(str(h["foot"])) or at_foot + float(h["claimed_feed"]) >= HOIST_GOODS:
				continue
			var avail := 0.0
			for g2: String in goods:
				if not landed.has(g2):
					avail += maxf(0.0, float((quay["stock"] as Dictionary).get(g2, 0.0)) - float(reserved.get(g2, 0.0)))
			if avail - float(h["claimed_feed"]) > 1.0:
				h["claimed_feed"] = float(h["claimed_feed"]) + PORTER_LOAD
				metrics["hoist_feed_jobs"] = int(metrics.get("hoist_feed_jobs", 0)) + 1
				c["job_dir"] = "feed"
				c["job_hoist"] = int(h["i"])
				c.erase("job_ship")
				return {"place": _quay_id, "act": "LOAD", "dur": 1.5}
	# the cove's deliveries: made goods to the quay, a shop's restock from it
	for d: Dictionary in _wants_of("deliver"):
		if str(d["tier"]) != "cove" or _delivery_avail(d) - float(d["claimed"]) <= 0.5:
			continue
		d["claimed"] = float(d["claimed"]) + PORTER_LOAD
		c["job_dir"] = "deliver"
		c["job_key"] = d["key"]
		c.erase("job_ship")
		return {"place": d["from"], "act": "LOAD", "dur": 1.5}
	return {}


func _ship_by_id(id: String) -> Dictionary:
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["id"]) == id:
			return sh_v
	return {}


## a porter takes up a load (into its KInventory): from the ship's hold, or the outbound from the store
func _porter_pick(c: Dictionary) -> void:
	var dir: String = str(c.get("job_dir", "in"))
	if dir == "feed" or dir == "unfeed":
		_porter_pick_hoist(c, dir)
		return
	if dir == "deliver":
		var d: Dictionary = KTownCarry.want_of(book, str(c.get("job_key", "")))
		if d.is_empty():
			return
		d["claimed"] = maxf(0.0, float(d["claimed"]) - PORTER_LOAD)
		if str(c["place"]) != str(d["from"]):
			return
		var got := {}
		var q := _delivery_take(d, PORTER_LOAD, got)
		if q > 0.0:
			_add_into(c["load"], got)
			get_citizen_inventory(int(c["idx"])).call("add_bulk", item_of(str(d["g"])), q)
			c["job_to"] = str(d["to"])
		return
	var sh := _ship_by_id(str(c.get("job_ship", "")))
	if sh.is_empty() or str(sh["state"]) != "here":
		return
	var inv := get_citizen_inventory(int(c["idx"]))
	var room := PORTER_LOAD
	if str(c.get("job_dir", "in")) == "in":
		sh["claimed_in"] = maxf(0.0, float(sh.get("claimed_in", 0.0)) - PORTER_LOAD)
		for g: String in (sh["cargo"] as Dictionary).keys():
			var q: float = minf(minf(float((sh["cargo"] as Dictionary)[g]), room), room_left(str(sh["store"]), g))
			if q <= 0.0:
				continue
			(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary)[g]) - q
			if float((sh["cargo"] as Dictionary)[g]) < 1e-6:
				(sh["cargo"] as Dictionary).erase(g)
			(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + q
			inv.call("add_bulk", item_of(g), q)
			room -= q
			if room <= 0.0:
				break
		c["job_to"] = str(sh["store"])
	else:
		sh["claimed_out"] = maxf(0.0, float(sh.get("claimed_out", 0.0)) - PORTER_LOAD)
		var st: Dictionary = (places[str(sh["store"])] as Dictionary)["stock"]
		for g: String in (sh["out"] as Dictionary).keys():
			var ow: Dictionary = (sh["out"] as Dictionary)[g]
			var q2: float = minf(minf(KTownCarry.asked(ow), float(st.get(g, 0.0))), room)
			if q2 <= 0.0:
				continue
			st[g] = float(st[g]) - q2
			KTownCarry.take_up(ow, q2)
			(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + q2
			inv.call("add_bulk", item_of(g), q2)
			room -= q2
			if room <= 0.0:
				break
		c["job_to"] = "ship"


## a hoist job's load taken up: at the quay, goods for the rim (none a cradle lowered); at the foot, what was lowered
func _porter_pick_hoist(c: Dictionary, dir: String) -> void:
	var hi: int = int(c.get("job_hoist", -1))
	if hi < 0 or hi >= hoists.size():
		return
	var h: Dictionary = hoists[hi]
	var landed: Dictionary = h["landed"]
	var feed: bool = dir == "feed"
	var key: String = "claimed_feed" if feed else "claimed_unfeed"
	h[key] = maxf(0.0, float(h[key]) - PORTER_LOAD)
	var from_id: String = _quay_id if feed else str(h["foot"])
	if str(c["place"]) != from_id:
		return
	var st: Dictionary = (places[from_id] as Dictionary)["stock"]
	var reserved: Dictionary = _reserved_at(_quay_id) if feed else {}
	var inv := get_citizen_inventory(int(c["idx"]))
	var room := PORTER_LOAD
	for g: String in st.keys():
		if feed == landed.has(g):
			continue
		var q: float = minf(float(st[g]) - float(reserved.get(g, 0.0)), room)
		q = minf(q, room_left(str(h["foot"]) if feed else _quay_id, g))
		if q <= 0.05:
			continue
		st[g] = float(st[g]) - q
		if not feed and float(st[g]) <= 1e-6:
			st.erase(g)
			landed.erase(g)
		(c["load"] as Dictionary)[g] = float((c["load"] as Dictionary).get(g, 0.0)) + q
		inv.call("add_bulk", item_of(g), q)
		room -= q
		if room <= 0.0:
			break
	if not (c["load"] as Dictionary).is_empty():
		c["job_to"] = str(h["foot"]) if feed else _quay_id
		metrics["hoist_feed_picks" if feed else "hoist_unfeed_picks"] = int(metrics.get("hoist_feed_picks" if feed else "hoist_unfeed_picks", 0)) + 1


## the load set down: in the store, or aboard (the ship pays for its outbound as it comes aboard)
func _porter_drop(c: Dictionary) -> void:
	var load: Dictionary = c["load"]
	if load.is_empty():
		return
	var inv := get_citizen_inventory(int(c["idx"]))
	var to: String = str(c.get("job_to", _quay_id))
	var sh := _ship_by_id(str(c.get("job_ship", "")))
	# a load is set down only where the porter stands: a ship sailed before its outbound came aboard, or a store that is
	# not this place, sends the porter on with it to the store (the next task, _porter_job: UNLOAD at job_to). Before,
	# it was written into a store 160 m off (RECONCILE step 2a)
	var aboard: bool = to == "ship" and not sh.is_empty() and str(sh["state"]) == "here"
	var left := {}
	if not aboard:
		var dst0: String = to if places.has(to) and to != "ship" else (str(sh.get("store", _quay_id)) if not sh.is_empty() else _quay_id)
		if str(c["place"]) != dst0:
			c["job_to"] = dst0
			metrics["porter_carried_back"] = int(metrics.get("porter_carried_back", 0)) + 1
			return
	for g: String in load:
		var q: float = float(load[g])
		inv.call("remove_bulk", item_of(g), q)
		if to == "ship" and not sh.is_empty() and str(sh["state"]) == "here":
			(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary).get(g, 0.0)) + q
			if (sh["out"] as Dictionary).has(g):
				KTownCarry.landed((sh["out"] as Dictionary)[g], q)   # (aboard: owed no longer)
			var pr: float = q * float(PRICE.get(g, 1.0)) * 1.1 * price_factor(g)
			_pay(_acct_ship(sh), TREASURY, minf(pr, float(sh["purse"])), "outbound")
		else:
			var dst: String = to if places.has(to) and to != "ship" else (str(sh.get("store", _quay_id)) if not sh.is_empty() else _quay_id)
			var put_q: float = _put(places[dst], g, q)
			if put_q < q - 1e-6:
				# (no room as it came: the porter keeps the rest and waits at the door to set it down)
				left[g] = q - put_q
				inv.call("add_bulk", item_of(g), q - put_q)
			if str(c.get("job_dir", "")) == "deliver":
				_delivery_done(str(c.get("job_key", "")), put_q)
	if not left.is_empty():
		c["load"] = left
		metrics["porter_waits"] = int(metrics.get("porter_waits", 0)) + 1
		return
	c["load"] = {}
	c.erase("job_to")
	c.erase("job_key")
	metrics["porter_trips"] += 1


# ================================================================================================================ carts
## six carters' hand carts on the rim (the tune's carts: bp_carter): from a hoist's head to the rim's stores (the granary
## for food) and back with what the ships want down. A trip is legs along the rim's ways at CART_M_MIN, with its start put
## back until no cart going the same way comes within CART_HEADWAY of it (sequential headway); the carts keep to the
## right of the way's middle (CART_LANE)
var carts: Array = []


func _setup_carts() -> void:
	var yard: String = _rimwh_id
	if yard == "":
		return
	var carters: Array = []
	for cid: Variant in ((places[yard] as Dictionary)["workers"] as Array):
		carters.append(str(cid))
	var bays := _bays_near(places[yard]["door"], maxi(6, carters.size()))
	for k in range(carters.size()):
		var c := _cit(str(carters[k]))
		c["cart"] = k
		carts.append({"i": k, "carter": c["id"], "yard": yard, "bay": bays[k % bays.size()], "legs": [], "t_free": 0.0, "load": {}, "job": {}, "trips": 0})
	# the carts' places at every door they may be sent to, found now: an awkward door takes a while, a hitch in play
	var t0 := Time.get_ticks_msec()
	for pid: String in places:
		if not carts.is_empty() and _cart_door(places[pid]):
			_stand_at(carts[0], pid)
	metrics["cart_stands_ms"] = Time.get_ticks_msec() - t0


## does a cart load or unload here: the rim's stores, works and shops
func _cart_door(p: Dictionary) -> bool:
	return str(p["tier"]) == "rim" and (bool(p["store"]) or not (p["recipe"] as Dictionary).is_empty() or not (p["shop"] as Array).is_empty())


## stands for parked carts near a door: nodes of the rim's ways 6.5 m apart or more
func _bays_near(door: Vector2, n: int) -> Array:
	var cand: Array = []
	for i in range(walk.size()):
		if nav_tier(i) == "rim" and nav_pt(i).distance_to(door) < 60.0:
			cand.append([nav_pt(i).distance_to(door), i])
	cand.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out: Array = []
	for c_v: Variant in cand:
		var p: Vector2 = nav_pt(int((c_v as Array)[1]))
		var ok := true
		for q: Vector2 in out:
			if q.distance_to(p) < 6.5:
				ok = false
		if ok:
			out.append(p)
		if out.size() >= n:
			break
	if out.is_empty():
		out.append(door)
	return out


## a cart's pose at time t: {pos, yaw, moving, hitch}
func cart_pose(ct: Dictionary, t: float) -> Dictionary:
	for l_v: Variant in (ct["legs"] as Array):
		var l: Dictionary = l_v
		if t < float(l["t0"]) or t > float(l["t1"]):
			continue
		var pts: Array = l["pts"]
		var s: float = (t - float(l["t0"])) * CART_M_MIN
		var acc := 0.0
		for i in range(pts.size() - 1):
			var a: Vector2 = pts[i]
			var b: Vector2 = pts[i + 1]
			var sl: float = a.distance_to(b)
			if acc + sl >= s or i == pts.size() - 2:
				var f: float = clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0)
				var d: Vector2 = (b - a).normalized()
				var lns: Array = l.get("lanes", [])
				var lane: Vector2 = Vector2(-d.y, d.x) * (float(lns[i]) if i < lns.size() else float(l.get("lane", CART_LANE)))
				return {"pos": a.lerp(b, f) + lane, "yaw": atan2(d.x, d.y), "moving": sl > 0.01, "dir": d}
			acc += sl
	# parked: at the last place it stopped (its yard's bay when free)
	var park: Vector2 = ct["bay"]
	var yaw := 0.0
	for l_v: Variant in (ct["legs"] as Array):
		var l: Dictionary = l_v
		if t >= float(l["t1"]):
			park = l["end"]
			yaw = float(l.get("end_yaw", 0.0))
	return {"pos": park, "yaw": yaw, "moving": false, "dir": Vector2(sin(yaw), cos(yaw))}


func _cart_leg(from: Vector2, to: Vector2, t0: float, must: bool = false) -> Dictionary:
	var pts: Array = cart_route(from, to)
	if pts.is_empty():
		if not must:
			return {}
		pts = find_route(from, to, "rim", "rim")["pts"]
		metrics["cart_unclear"] = int(metrics.get("cart_unclear", 0)) + 1
	var L := 0.0
	for i in range(pts.size() - 1):
		L += (pts[i] as Vector2).distance_to(pts[i + 1])
	var d: Vector2 = ((pts[-1] as Vector2) - (pts[-2] as Vector2)).normalized() if pts.size() >= 2 else Vector2(0, 1)
	var lanes: Array = []
	for i in range(pts.size() - 1):
		lanes.append(_lane_for(pts[i], pts[i + 1]))
	return {"pts": pts, "lanes": lanes, "t0": t0, "t1": t0 + L / CART_M_MIN, "end": pts[-1], "end_yaw": atan2(d.x, d.y), "lane": CART_LANE, "len": L}


## a cart stopping at a door stands at its own place before it (by its index: square on or 2.6 m to either side across
## its way in, in two rows, the second 6 m back up the way), so two carts loading or unloading at one door do not stand
## on each other (C11); where that place is in a lot, or cannot be come at clear of the lots, at the nearest to the door
## that can and is STAND_GAP from the others'. A door's places are found once, all the carts' together
const CART_STANDS := [Vector2(0.0, 0.0), Vector2(2.6, 0.0), Vector2(-2.6, 0.0), Vector2(0.0, 6.0), Vector2(2.6, 6.0), Vector2(-2.6, 6.0)]
const STAND_GAP := 2.4
var _stands := {}                 # a place's id -> its carts' stands


func _stand_at(ct: Dictionary, pid: String) -> Vector2:
	if not _stands.has(pid):
		_stands[pid] = _find_stands((places[pid] as Dictionary)["door"])
	var at: Array = _stands[pid]
	return at[int(ct["i"]) % at.size()]


func _find_stands(door: Vector2) -> Array:
	var out: Array = []
	var node := nearest_nav(door, "rim")
	if node < 0:
		return [door]
	var way: Vector2 = door - nav_pt(node)
	var d: Vector2 = way.normalized() if way.length() > 0.01 else Vector2(0, 1)
	for off: Vector2 in CART_STANDS:
		var cand: Array = [door + Vector2(-d.y, d.x) * off.x - d * minf(off.y, way.length() * 0.8)]
		for r: float in [0.0, 1.3, 2.6, 4.0, 5.2, 6.5, 8.0, 10.0, 12.0, 14.0, 17.0, 20.0]:
			for k in range(16 if r > 0.0 else 1):
				cand.append(door + Vector2.from_angle(TAU * k / 16.0) * r)
		var found := false
		for w: Vector2 in cand:
			var free := true
			for o: Vector2 in out:
				if o.distance_to(w) < STAND_GAP:
					free = false
					break
			if free and not building_clip_at(w, -CART_HALF_W) and bool(_clear_hop(nav_pt(nearest_nav(w, "rim")), w)["ok"]):
				out.append(w)
				found = true
				break
		if not found:
			metrics["cart_no_stand"] = int(metrics.get("cart_no_stand", 0)) + 1
			out.append(cand[0])
	return out


## a leg put back in time until it keeps its headway with every cart going its way (at most two hours)
func _keep_headway(ct: Dictionary, leg: Dictionary) -> Dictionary:
	var tries := 0
	while tries < 240 and _headway_clash(ct, leg):
		leg["t0"] = float(leg["t0"]) + 0.5
		leg["t1"] = float(leg["t1"]) + 0.5
		tries += 1
	metrics["cart_delays"] = int(metrics.get("cart_delays", 0)) + tries
	return leg


## the dispatcher: a free cart with its carter at work takes the job with most waiting (a hoist head's goods up to the
## stores, or what the ships want down to a hoist head)
func _tick_carts() -> void:
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var c := _cit(str(ct["carter"]))
		if not (ct["job"] as Dictionary).is_empty():
			_cart_progress(ct)
			continue
		if clock_min < float(ct["t_free"]) or c.is_empty() or bool(c.get("dead", false)) or alarm:
			continue
		if not (str(c["act"]) == "WORK" and str(c["place"]) == str(ct["yard"]) and clock_min >= float(c["t1"])):
			continue
		var job := _cart_job()
		if job.is_empty():
			continue
		_cart_start(ct, c, job)


## what an hour's wait counts for in a cart's choice, as so many kilos of load; a cart's coming starts the wait again
const CART_WAIT_KG_H := 10.0
func _cart_job() -> Dictionary:
	var best: Dictionary = {}
	var bq := 9.0
	for h_v: Variant in hoists:
		var head: Dictionary = places[(h_v as Dictionary)["head"]]
		var tot := 0.0
		for g: String in (head["stock"] as Dictionary):
			if _down_kg(g) <= 0.0:
				tot += float((head["stock"] as Dictionary)[g])
		var claimed: float = float(head.get("cart_claim", 0.0))
		if tot - claimed > bq:
			bq = tot - claimed
			best = {"kind": "up", "from": head["id"]}
	for dw: Dictionary in _wants_of("down"):
		var g: String = dw["g"]
		var want: float = float(dw["kg"]) - float(dw["claimed"])
		if want < 5.0:
			continue
		var src := _store_for(g, "rim")
		if src.is_empty() or float((src["stock"] as Dictionary).get(g, 0.0)) < 1.0 or str(src["tier"]) != "rim":
			continue
		if want > bq:
			bq = want
			best = {"kind": "down", "from": src["id"], "good": g}
	# the rim's deliveries: made goods to their store, a shop's restock from it
	for d: Dictionary in _wants_of("deliver"):
		if str(d["tier"]) != "rim":
			continue
		var want2: float = minf(_delivery_avail(d) - float(d["claimed"]), CART_CAP)
		if want2 <= 9.0:
			continue
		# (an order gains a turn by waiting: the biggest load always first, the pens' beasts never reached a butcher)
		want2 += CART_WAIT_KG_H * (clock_min - float(d.get("since", clock_min))) / 60.0
		if want2 > bq:
			bq = want2
			best = {"kind": "deliver", "from": d["from"], "to": d["to"], "good": d["g"], "key": d["key"]}
	return best


func _cart_start(ct: Dictionary, c: Dictionary, job: Dictionary) -> void:
	var from: Dictionary = places[job["from"]]
	var to_id := ""
	if str(job["kind"]) == "up":
		from["cart_claim"] = float(from.get("cart_claim", 0.0)) + CART_CAP
		to_id = ""                  # (decided at loading, by what it takes)
	elif str(job["kind"]) == "deliver":
		to_id = str(job["to"])
		var dd: Dictionary = KTownCarry.want_of(book, str(job["key"]))
		dd["claimed"] = float(dd["claimed"]) + CART_CAP
		dd["since"] = clock_min
	else:
		var best := ""
		var bd := 1e18
		for h_v: Variant in hoists:
			var hd: Dictionary = places[(h_v as Dictionary)["head"]]
			var d: float = (hd["door"] as Vector2).distance_to(from["door"])
			if d < bd:
				bd = d
				best = hd["id"]
		to_id = best
		var dw0 := _down_want(str(job["good"]))
		dw0["claimed"] = float(dw0["claimed"]) + CART_CAP
	job["to"] = to_id
	var start: Vector2 = (cart_pose(ct, clock_min)["pos"] as Vector2)
	# the carter walks from where he is to the cart's handles first, and the cart leaves when he is there (it used to
	# leave at once, with the carter put at its handles from the yard: a jump the one pace shows, RECONCILE step 2)
	var cp0 := cart_pose(ct, clock_min)
	var at_handles: Vector2 = (cp0["pos"] as Vector2) + (cp0["dir"] as Vector2) * 1.7
	var here_c: Vector2 = (citizen_pos(c)["pos"] as Vector2) if not c.is_empty() else at_handles
	var t_board: float = clock_min + here_c.distance_to(at_handles) / WALK_M_MIN
	ct["board"] = {"from": here_c, "to": at_handles, "t0": clock_min, "t1": t_board}
	var load_at: Vector2 = _stand_at(ct, str(from["id"]))
	var leg := _cart_leg(start, load_at, t_board)
	# (no way clear of the lots to it, or on from it: the job left, the claims given back)
	var onward: Vector2 = _stand_at(ct, to_id if to_id != "" else _rimwh_id)
	if leg.is_empty() or cart_route(load_at, onward).is_empty() or cart_route(onward, ct["bay"]).is_empty():
		if str(job["kind"]) == "up":
			from["cart_claim"] = maxf(0.0, float(from.get("cart_claim", 0.0)) - CART_CAP)
		elif str(job["kind"]) == "deliver":
			var dn: Dictionary = KTownCarry.want_of(book, str(job["key"]))
			if not dn.is_empty():
				dn["claimed"] = maxf(0.0, float(dn["claimed"]) - CART_CAP)
		else:
			var dw1 := _down_want(str(job["good"]))
			dw1["claimed"] = maxf(0.0, float(dw1["claimed"]) - CART_CAP)
		ct["t_free"] = clock_min + 30.0
		metrics["cart_no_way"] = int(metrics.get("cart_no_way", 0)) + 1
		metrics["cart_no_way_at"] = "%s %s from %s to %s start %s" % [str(job["kind"]), "leg" if leg.is_empty() else "onward", str(job["from"]), to_id, str(start)]
		return
	# sequential headway: the start put back until it keeps its distance from every cart going its way
	leg = _keep_headway(ct, leg)
	ct["legs"] = [leg]
	ct["job"] = job
	job["stage"] = "to_load"
	job["t_next"] = float(leg["t1"]) + 3.0
	c["cart_busy"] = true
	_assign(c, str(ct["yard"]), "CART", float(leg["t1"]) - clock_min + 3.0)


func _cart_progress(ct: Dictionary) -> void:
	var job: Dictionary = ct["job"]
	if clock_min < float(job["t_next"]):
		return
	var c := _cit(str(ct["carter"]))
	var legs: Array = ct["legs"]
	var last: Dictionary = legs[-1]
	if str(job["stage"]) == "to_load":
		var from: Dictionary = places[job["from"]]
		var room := CART_CAP
		if str(job["kind"]) == "up":
			from["cart_claim"] = maxf(0.0, float(from.get("cart_claim", 0.0)) - CART_CAP)
			var first_g := ""
			for g: String in (from["stock"] as Dictionary).keys():
				if _down_kg(g) > 0.0:
					continue
				var q: float = minf(float((from["stock"] as Dictionary)[g]), room)
				if first_g != "" and food.has(g) != food.has(first_g):
					continue                    # (food to the granary, the rest to the strongroom: one kind a trip)
				var dest_g: String = _granary_id if food.has(g) and _granary_id != "" else _rimwh_id
				q = minf(q, room_left(dest_g, g) - float((ct["load"] as Dictionary).get(g, 0.0)))
				if q <= 0.0:
					continue
				if first_g == "":
					first_g = g
				(from["stock"] as Dictionary)[g] = float((from["stock"] as Dictionary)[g]) - q
				(ct["load"] as Dictionary)[g] = float((ct["load"] as Dictionary).get(g, 0.0)) + q
				room -= q
			job["to"] = _granary_id if first_g != "" and food.has(first_g) and _granary_id != "" else _rimwh_id
		elif str(job["kind"]) == "deliver":
			var dl: Dictionary = KTownCarry.want_of(book, str(job["key"]))
			if not dl.is_empty():
				dl["claimed"] = maxf(0.0, float(dl["claimed"]) - CART_CAP)
				_delivery_take(dl, room, ct["load"])
		else:
			var g2: String = str(job["good"])
			var dw2 := _down_want(g2)
			dw2["claimed"] = maxf(0.0, float(dw2["claimed"]) - CART_CAP)
			var q2: float = minf(minf(float((from["stock"] as Dictionary).get(g2, 0.0)), room), float(dw2["kg"]))
			q2 = minf(q2, room_left(str(job["to"]), g2))
			if q2 > 0.0:
				(from["stock"] as Dictionary)[g2] = float((from["stock"] as Dictionary)[g2]) - q2
				(ct["load"] as Dictionary)[g2] = q2
		var inv := get_citizen_inventory(int(c["idx"])) if not c.is_empty() else null
		if inv != null:
			for g3: String in (ct["load"] as Dictionary):
				inv.call("add_bulk", item_of(g3), float((ct["load"] as Dictionary)[g3]))
			for g4: String in (ct["load"] as Dictionary):
				inv.call("remove_bulk", item_of(g4), float((ct["load"] as Dictionary)[g4]))   # (the cart carries it, not his back)
		var to: Dictionary = places[job["to"]]
		var leg := _keep_headway(ct, _cart_leg(last["end"], _stand_at(ct, str(to["id"])), clock_min, true))
		legs.append(leg)
		job["stage"] = "to_drop"
		job["t_next"] = float(leg["t1"]) + 3.0
		if not c.is_empty():
			_assign(c, str(ct["yard"]), "CART", float(job["t_next"]) - clock_min)
	elif str(job["stage"]) == "to_drop":
		var to2: Dictionary = places[job["to"]]
		var kg := 0.0
		for g5: String in (ct["load"] as Dictionary).keys():
			var put5: float = _put(to2, g5, float((ct["load"] as Dictionary)[g5]))
			kg += put5
			(ct["load"] as Dictionary)[g5] = float((ct["load"] as Dictionary)[g5]) - put5
			if float((ct["load"] as Dictionary)[g5]) <= 1e-6:
				(ct["load"] as Dictionary).erase(g5)
		if str(job["kind"]) == "deliver":
			_delivery_done(str(job["key"]), kg)
		if not (ct["load"] as Dictionary).is_empty():
			# (no room as it came: the carter waits at the door to unload the rest)
			job["t_next"] = clock_min + 10.0
			metrics["cart_waits"] = int(metrics.get("cart_waits", 0)) + 1
			if not c.is_empty():
				_assign(c, str(ct["yard"]), "CART", 10.0)
			return
		ct["load"] = {}
		var leg2 := _keep_headway(ct, _cart_leg(last["end"], ct["bay"], clock_min, true))
		legs.append(leg2)
		job["stage"] = "home"
		job["t_next"] = float(leg2["t1"])
		if not c.is_empty():
			_assign(c, str(ct["yard"]), "CART", float(job["t_next"]) - clock_min)
	else:
		# the carter leaves the cart at its bay and walks back into the yard from there (not put back in the yard)
		if not c.is_empty():
			var cpe := citizen_pos(c)
			c["spot"] = cpe["pos"]
			c["t1"] = clock_min
			c["ts"] = PackedFloat32Array()
		ct["job"] = {}
		ct.erase("board")
		if not c.is_empty() and str(c["act"]) == "CART":
			_assign(c, str(ct["yard"]), "WORK", 2.0)
		ct["t_free"] = clock_min + 2.0
		ct["trips"] = int(ct["trips"]) + 1
		metrics["cart_trips"] += 1
		# (the old legs kept a day for the audit, the cart parked at its bay)
		var hist: Array = ct.get("hist", [])
		hist.append_array(legs)
		while not hist.is_empty() and float((hist[0] as Dictionary)["t1"]) < clock_min - 1500.0:
			hist.pop_front()
		ct["hist"] = hist
		ct["legs"] = [{"pts": [ct["bay"], ct["bay"]], "t0": clock_min, "t1": clock_min, "end": ct["bay"], "end_yaw": float(last.get("end_yaw", 0.0)), "lane": 0.0}]
		if not c.is_empty():
			c.erase("cart_busy")
			_choose_task(c)


## would this leg bring the cart within CART_HEADWAY of another cart going the same way (sampled every 2.4 s)
func _headway_clash(ct: Dictionary, leg: Dictionary) -> bool:
	var t: float = float(leg["t0"])
	var probe := {"legs": [leg], "bay": ct["bay"]}
	while t <= float(leg["t1"]):
		var me := cart_pose(probe, t)
		for o_v: Variant in carts:
			var o: Dictionary = o_v
			if o == ct:
				continue
			var op := cart_pose(o, t)
			if not bool(op["moving"]):
				continue
			if (me["dir"] as Vector2).dot(op["dir"]) > 0.3 and (me["pos"] as Vector2).distance_to(op["pos"]) < CART_HEADWAY:
				return true
		t += 0.04
	return false


## the carts' sequential headway and their clips with the lots over a window (sampled; the test's and the HUD's measure)
func cart_audit(t0: float, t1: float, step: float = 0.04) -> Dictionary:
	var min_sep := 1e9
	var clips := 0
	var samples := 0
	var by_lot := {}
	var where := {}
	var t := t0
	var probes: Array = []
	for ct_v: Variant in carts:
		var ct: Dictionary = ct_v
		var all: Array = (ct.get("hist", []) as Array).duplicate()
		all.append_array(ct["legs"])
		probes.append({"legs": all, "bay": ct["bay"]})
	while t <= t1:
		var poses: Array = []
		for pr_v: Variant in probes:
			poses.append(cart_pose(pr_v as Dictionary, t))
		for i in range(poses.size()):
			var a: Dictionary = poses[i]
			if bool(a["moving"]):
				samples += 1
				var hit := building_clip_lot(a["pos"])
				if hit != "":
					clips += 1
					by_lot[hit] = int(by_lot.get(hit, 0)) + 1
					if not where.has(hit):
						where[hit] = a["pos"]
			for j in range(i + 1, poses.size()):
				var b: Dictionary = poses[j]
				if bool(a["moving"]) and bool(b["moving"]) and (a["dir"] as Vector2).dot(b["dir"]) > 0.3:
					min_sep = minf(min_sep, (a["pos"] as Vector2).distance_to(b["pos"]))
		t += step
	return {"min_sep": min_sep, "clips": clips, "samples": samples, "by_lot": by_lot, "where": where}


# ================================================================================================================ the landings
## The Eternal State's censorate: a revenue cutter off the sound with a boarding party come for the Ring's ledgers (Esper's
## band and raid, turned to the sea). A landing is one record with every time fixed when it is made:
##   t_ride      the cutter leaves its offing outside the jaws
##   t_spot      the Seamount-Watch sees her sails 2 km out: the gong. Everyone on the quay not of the defence goes home
##               (up the stair and the hoists for the rim's); the hoist crews man the line at the hoist feet; the Ring's
##               guards sally (those on watch at once, the rest 9 minutes behind)
##   t_shut      the chain boom is winched taut behind her (she is in: the boom shuts the throat on her way out)
##   t_dismount  she comes alongside the quay's edge and the boarders go ashore
##   t_contact   they reach the manifest shed: the outcome is the defence there against the party (R2's four words):
##               broken (>= 1.6x): a quarter of the boarders fall, the Council pays its bounty;  passed (1.0-1.6x): they
##               see the quay held and put off;  tolled (0.6-1.0x): they seize one store's contraband and the ledgers;
##               mauled (< 0.6x): every store at the target, the ledgers, and the shed fired
## What is taken is booked `stolen`. The turncoat officer's venture (from_v given): his men come by land from the vault
## through the passage, on foot, with the player.
static var RIDE_M_MIN: float = KGamePace.m_per_min(KGamePace.TOWN_SHIP_MPS * 1.2)   # the cutter, under oars and sail: a fifth faster than a laden ship
static var RUN_M_MIN: float = KGamePace.m_per_min(float(KGamePace.RUN["base"]))   # a raid's run (travel.run_ms)
const SPOT_M := 2000.0
const DISMOUNT_M := 30.0
const ALL_CLEAR_MIN := 20.0
const RAIDER_GAP := 1.6
const RAIDER_SIDE := 1.2

var band := {}
var raid := {}
signal hero_recruited(ci: int)
signal body_made(fallen: Node3D, body: Node3D)
signal raid_struck(raid: Dictionary)
var rigo_joined := false
var kamal_joined := false
var sided := ""
const KAMAL_I := 100000
var cut_shares := 1.5
var fight_side := "town"
var raid_camp := Vector2.ZERO
var raids: Array = []
var alarm := false
var gates_open := true
var _planned_days := {}
var _target_lot := ""


func _setup_band() -> void:
	band = {"id": "et_censorate", "name": "the Censorate's revenue cutter", "riders": 40, "riders_now": 40, "strength": 6.0, "pDay": 0.16,
		"cooldownDays": 4, "wants": ["uncensored_books", "spider_silk", "jade", "ria_amber", "celadon", "paktong", "circuit_glass", "superconductors"],
		"bounty": 10.0, "tollShare": 0.15, "maulShare": 0.35, "targets": {"train": 0.3}, "camp_v": Vector2(520.0, -760.0),
		"offing": Vector2(0.0, 1100.0), "next_ok_day": -1, "last_raid_min": -1e9, "killed": 0, "ledgers_lost": 0}
	# the manifest shed (the Kettle's hoist-tally and prize-manifest house): where the ledgers are
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if p.has("lot") and str((p["lot"] as Dictionary).get("key", "")) == "et_customs_house" and str(p["tier"]) == "cove":
			_target_lot = id
			break
	if _target_lot == "":
		_target_lot = _quay_id
	# the turncoat's meeting place: the vault's wharf, at the passage's end (his men came in through the bolt-hole)
	raid_camp = Vector2(-245.0, -5.0)
	for n_v: Variant in ((tune.get("nav", {}) as Dictionary).get("nodes", []) as Array):
		if str((n_v as Dictionary)["id"]) == "vault_d7_wharf":
			raid_camp = Vector2(float((n_v as Dictionary)["x"]), float((n_v as Dictionary)["z"])) + Vector2(-4.0, 3.0)


func _plan_raid_day(day: int) -> void:
	if band.is_empty() or _planned_days.has(day) or not raid.is_empty() or not landings_enabled:
		return
	_planned_days[day] = true
	if day < int(band["next_ok_day"]) or not raid_day(day):
		return
	var dawn: bool = _h(day, 403) < 0.5
	var hr: float = 5.5 + 1.5 * _h(day, 402) if dawn else 15.0 + 3.0 * _h(day, 404)
	var t_contact: float = float(day) * 1440.0 + hr * 60.0
	if t_contact < clock_min + 60.0:
		return
	make_raid("train" if _h(day, 405) < 0.3 else "fields", t_contact)


func raid_day(day: int) -> bool:
	return not band.is_empty() and _h(day, 401) < float(band["pDay"])


func raid_calendar(d0: int, n: int) -> Array:
	var out: Array = []
	var next_ok := -1
	for d in range(d0, d0 + n):
		if d >= next_ok and raid_day(d):
			out.append(d)
			next_ok = d + int(band["cooldownDays"])
	return out


## a landing, now or later: target "fields" (Esper's word) or "quay": the manifest shed; "train" or "ship": a Ring ship
## coming in through the throat. `from_v` given: on foot from there (the turncoat's men). -> the record ({} none)
func make_raid(target: String, t_contact: float, from_v: Vector2 = Vector2.INF) -> Dictionary:
	if band.is_empty() or not raid.is_empty():
		return {}
	var by_land: bool = from_v.is_finite()
	var r := {"id": "bp.raid.%d" % raids.size(), "band": band["id"], "target": "quay", "t_contact": t_contact, "plots": [], "cv": "",
		"riders": int(band["riders_now"]), "state": "planned", "take": {}, "burnt": [], "outcome": "", "outside_at_shut": -1, "booked": false, "by_land": by_land}
	var tp: Vector2 = (places[_target_lot] as Dictionary)["door"]
	var landing := Vector2(clampf(tp.x, -240.0, 240.0), -100.0)
	if (target == "train" or target == "ship") and not by_land:
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			if str(sh["state"]) != "coming" or float(sh["t_arrive"]) < t_contact + 2.0:
				continue
			var po := _ship_pos(sh, t_contact)
			if bool(po.get("on", false)) and (po["pos"] as Vector2).y > 150.0:
				r["cv"] = sh["id"]
				r["target"] = "ship"
				tp = po["pos"]
				landing = tp + Vector2(0, 40)
				break
	if str(r["target"]) == "quay":
		# (the shed with the ledgers, the quay, and the vault where the Ring keeps what the Censorate calls contraband)
		r["plots"] = [_target_lot, _quay_id] + ([_vault_id] if _vault_id != "" else [])
	r["target_pt"] = tp
	var route: Array
	if by_land:
		route = [from_v]
		var rr := find_route(from_v, tp, "cove", "cove")
		route = rr["pts"]
		r["dismount_pt"] = from_v
	else:
		var off: Vector2 = band["offing"]
		route = [off, THROAT + Vector2(0, 80), THROAT, THROAT + Vector2(0, -90), landing]
		r["dismount_pt"] = landing
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	r["route"] = route
	r["from_v"] = route[0]
	var run_m: float = (r["dismount_pt"] as Vector2).distance_to(tp) if not by_land else L
	r["t_dismount"] = t_contact - run_m / RUN_M_MIN
	r["t_ride"] = float(r["t_dismount"]) - (0.0 if by_land else L / RIDE_M_MIN)
	r["t_spot"] = maxf(float(r["t_ride"]), float(r["t_dismount"]) - (minf(SPOT_M, L) / RIDE_M_MIN if not by_land else 6.0))
	r["t_shut"] = float(r["t_spot"]) + 3.0
	r["t_end"] = t_contact + 20.0
	r["t_clear"] = float(r["t_end"]) + ALL_CLEAR_MIN
	r["t_gone"] = maxf(float(r["t_end"]) + run_m / RUN_M_MIN + (0.0 if by_land else L / RIDE_M_MIN), float(r["t_clear"]) + 2.0)
	# the guards' line between the shed and the water, the hoist crews' line along the quay before the hoists
	var tgt: Dictionary = places["bp.raid.target"]
	var seaward: Vector2 = ((r["dismount_pt"] as Vector2) - tp).normalized() if not by_land else (from_v - tp).normalized()
	if seaward.length() < 0.5:
		seaward = Vector2(0, 1)
	var line: Vector2 = tp + seaward * 9.0
	tgt["door"] = line
	tgt["centre"] = line
	tgt["spots"] = []
	tgt["taken"] = {}
	var side := seaward.orthogonal()
	for k in range(30):
		(tgt["spots"] as Array).append(line + side * (float(k) - 14.5) * 2.0 + seaward * (0.0 if k % 2 == 0 else 2.6))
	var wl: Dictionary = places["bp.raid.wall"]
	wl["spots"] = []
	wl["taken"] = {}
	var wp: Vector2 = tp - seaward * 14.0
	wl["door"] = wp
	wl["centre"] = wp
	for k in range(30):
		(wl["spots"] as Array).append(wp + side * (float(k) - 14.5) * 2.0)
	raid = r
	raids.append(r)
	return r


func _combatant(c: Dictionary) -> bool:
	return (str(c["role"]) == "guard" or (str(c["role"]) == "bp_rigger" and str(c.get("shift", "day")) != "x")) and not bool(c.get("dead", false)) and str(c["age"]) == "adult"


## a citizen's task while the gong is up (true when handled): the cove's guards sally, its hoist crews hold the line, the
## rest of the quay goes home (the rim's people go on with their day)
func _raid_task(c: Dictionary) -> bool:
	if not alarm or raid.is_empty() or bool(c.get("dead", false)) or bool(c.get("in_party", false)):
		return false
	var until: float = float(raid["t_clear"]) - clock_min
	if until <= 0.0:
		return false
	var role: String = str(c["role"])
	var home_tier: String = str((places[c["home"]] as Dictionary)["tier"])
	var work_tier: String = str((places[c["work"]] as Dictionary)["tier"]) if str(c["work"]) != "" else home_tier
	var here0: String = str(c["place"]) if places.has(str(c["place"])) else str(c["home"])
	if role == "guard" and (work_tier == "cove" or home_tier == "cove") and str(c["age"]) == "adult" \
			and (str(c["act"]) in ["SALLY", "MUSTER"] or _post_walk_min(here0, "bp.raid.target") <= RAID_REACH_MIN):
		var on_watch: bool = str(c["place"]) == str(c["work"]) and str(c["act"]) == "WORK"
		if not on_watch and not c.has("muster_at"):
			c["muster_at"] = clock_min + 9.0
		if clock_min < float(c.get("muster_at", clock_min)):
			_assign(c, str(c["home"]), "MUSTER", float(c["muster_at"]) - clock_min)
			return true
		_assign(c, "bp.raid.target", "SALLY", maxf(1.0, float(raid["t_end"]) + 8.0 - clock_min), RUN_M_MIN)
		return true
	# the bell calls those within reach (RAID_REACH_MIN's walk): a cove's far shore was three hours from the wall, and
	# its riggers spent the raid on the way and the evening coming back (C6a, RECONCILE step 2)
	var here: String = str(c["place"]) if places.has(str(c["place"])) else str(c["home"])
	if role == "bp_rigger" and work_tier == "cove" and str(c["age"]) == "adult" and (str(c["act"]) in ["WORK", "LOAD", "UNLOAD", "DEFEND"]) \
			and (str(c["act"]) == "DEFEND" or _post_walk_min(here, "bp.raid.wall") <= RAID_REACH_MIN):   # (the wall moves with each landing: not cached)
		_assign(c, "bp.raid.wall", "DEFEND", until, RUN_M_MIN)
		return true
	var at_tier: String = str((places.get(str(c["place"]), places[c["home"]]) as Dictionary)["tier"])
	if at_tier == "cove" or home_tier == "cove":
		var shelter: String = str(c["home"])
		if str(c["act"]) != "SHELTER" and _walk_between(here, shelter) > RAID_REACH_MIN:
			shelter = here            # (too far from home: under the roof at hand)
		elif str(c["act"]) == "SHELTER":
			shelter = str(c["place"])
		_assign(c, shelter, "SHELTER", until, RUN_M_MIN)
		return true
	return false


func _sound_bell() -> void:
	alarm = true
	raid["state"] = "alarm"
	metrics["bells"] = int(metrics.get("bells", 0)) + 1
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		c.erase("muster_at")
		_raid_task(c)
	_news_event("landing_seen", {"topic": "censorate:landing"}, "l:landing:%s" % str(raid["id"]), _witnesses_at_cove())


func _set_gates(open: bool) -> void:
	gates_open = open
	if town != null and town.has_method("set_boom"):
		town.call("set_boom", not open)
	elif town != null and town.has_method("open_gates"):
		town.call("open_gates", open)


func _defence() -> Dictionary:
	var guards := 0
	var crews := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SALLY" and clock_min >= float(c["t1"]) - 4.0:
			guards += 1
		elif str(c["act"]) == "DEFEND" and clock_min >= float(c["t1"]):
			crews += 1
	var party_n := 0
	if fight_party != null and fight_side == "town":
		party_n = (fight_party.get("members") as Array).size() if fight_party.get("members") != null else 0
	var d: float = 1.0 * float(guards) + 0.5 * float(crews) + 2.0 * float(party_n)
	var a: float = float(raid["riders"]) * float(band.get("strength", 5)) / 5.0
	if fight_side == "raiders" and fight_party != null:
		a += 2.0 * float((fight_party.get("members") as Array).size() if fight_party.get("members") != null else 0)
	return {"lancers": guards, "militia": crews, "escort": party_n, "defence": d, "attack": a}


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
	var wants: Array = band["wants"]
	var take: Dictionary = raid["take"]
	if outcome == "tolled" or outcome == "mauled":
		raid["ledgers"] = true
		band["ledgers_lost"] = int(band["ledgers_lost"]) + 1
		if str(raid["target"]) == "quay":
			# (tolled: the one store richest in what they want; mauled: all of them)
			var from_plots: Array = raid["plots"]
			if outcome != "mauled":
				var richest := ""
				var rq := -1.0
				for pid_v: Variant in (raid["plots"] as Array):
					var have := 0.0
					for g: String in wants:
						have += float(((places[str(pid_v)] as Dictionary)["stock"] as Dictionary).get(g, 0.0)) if places.has(str(pid_v)) else 0.0
					if have > rq:
						rq = have
						richest = str(pid_v)
				from_plots = [richest]
			for pid_v: Variant in from_plots:
				if not places.has(str(pid_v)):
					continue
				var st: Dictionary = (places[str(pid_v)] as Dictionary)["stock"]
				var share: float = float(band["maulShare"]) if outcome == "mauled" else float(band["tollShare"]) * 2.0
				for g: String in wants:
					var q: float = float(st.get(g, 0.0)) * share
					if q > 0.0:
						st[g] = float(st[g]) - q
						take[g] = float(take.get(g, 0.0)) + q
						_book("stolen", g, q)
			if outcome == "mauled":
				var fid: String = str((raid["plots"] as Array)[0])
				if town != null and town.has_method("burn_lot"):
					town.call("burn_lot", fid)
				(places[fid] as Dictionary)["burnt"] = true
				(raid["burnt"] as Array).append(fid)
		else:
			for sh_v: Variant in ships:
				var sh: Dictionary = sh_v
				if str(sh["id"]) != str(raid["cv"]):
					continue
				var share2: float = float(band["maulShare"]) if outcome == "mauled" else float(band["tollShare"])
				for g: String in (sh["cargo"] as Dictionary).keys():
					var q2: float = float((sh["cargo"] as Dictionary)[g]) * share2
					(sh["cargo"] as Dictionary)[g] = float((sh["cargo"] as Dictionary)[g]) - q2
					take[g] = float(take.get(g, 0.0)) + q2
					if str(sh["state"]) == "here":
						_book("stolen", g, q2)
				raid["train_loss_off_books"] = str(sh["state"]) != "here"
	elif outcome == "broken":
		var killed: int = maxi(1, int(raid["live_killed"])) if raid.has("live_killed") else maxi(1, int(round(float(raid["riders"]) * (0.18 + 0.14 * _h(raids.size(), 409)))))
		band["riders_now"] = maxi(8, int(band["riders_now"]) - killed)
		band["killed"] = int(band["killed"]) + killed
		var bounty: float = float(killed) * float(band.get("bounty", 10))
		bounty = roundf(bounty * KMoney.MINOR) / KMoney.MINOR
		if kmoney != null:
			kmoney.call("mint", TREASURY, int(round(bounty * KMoney.MINOR)), "the bounty on the raiders")
			_mirror(TREASURY)
		money["imported"] = float(money["imported"]) + bounty
		raid["killed"] = killed
		raid["bounty"] = bounty
		if dead_layer != null and not raid.has("live"):
			var tp0: Vector2 = raid["target_pt"]
			var away: Vector2 = ((raid["dismount_pt"] as Vector2) - tp0).normalized()
			if away.length() < 0.5:
				away = Vector2(0, 1)
			for k in range(killed):
				var at: Vector2 = tp0 + away * (4.0 + 10.0 * _h(raids.size(), 410 + k)) + away.orthogonal() * (float(k) - float(killed) * 0.5) * 2.4
				dead_layer.call("unseen", "A boarder of %s" % str(band["name"]), "enemy", at, "%s.rider.%d" % [raid["id"], k])
	if outcome == "passed":
		raid["t_end"] = float(raid["t_dismount"]) + 1.0
		raid["t_clear"] = float(raid["t_end"]) + ALL_CLEAR_MIN
	metrics["raids_" + outcome] = int(metrics.get("raids_" + outcome, 0)) + 1
	_news_event("landing", {"outcome": {"broken": "the boarders were beaten off the quay", "passed": "they saw the quay held and put off",
		"tolled": "they seized a store and the ledgers", "mauled": "they took the ledgers and fired the manifest shed"}[outcome], "topic": "censorate:landing"},
		"l:landed:%s" % str(raid["id"]), _witnesses_at_cove())
	if unrest != null and outcome in ["tolled", "mauled"]:
		unrest.press("censorate", 0.25 if outcome == "mauled" else 0.12, "the Censorate at the door", "crackdown", "world", "eternal_state", clock_min + 3.0 * 1440.0)
	raid_struck.emit(raid)


## a raid lasts as long as the fight for it: 20 game minutes are 60 real seconds at 1x, and a fight may take 150 (es_fight.gd
## TIMEOUT_S). While it goes on, the raid's end, the all-clear and the way home move on ahead of the clock, and with them the
## tasks of those who fight, hold the line or shelter
func _hold_raid() -> void:
	if fight == null or not bool(fight.get("active")) or not _frames_live() or clock_min < float(raid["t_end"]) - 2.0:
		return
	var by: float = clock_min + 5.0 - float(raid["t_end"])
	for k: String in ["t_end", "t_clear", "t_gone"]:
		raid[k] = float(raid[k]) + by
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) in ["SALLY", "DEFEND", "SHELTER"]:
			c["task_end"] = float(c["task_end"]) + by


func _tick_raid() -> void:
	if band.is_empty() or raid.is_empty():
		return
	var st: String = str(raid["state"])
	if st == "planned" and clock_min >= float(raid["t_spot"]):
		_sound_bell()
		st = "alarm"
	if st == "alarm" and gates_open and clock_min >= float(raid["t_shut"]) and not bool(raid["by_land"]):
		_set_gates(false)
		var outside := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if str(c["act"]) == "SHELTER" and clock_min < float(c["t1"]):
				outside += 1
		raid["outside_at_shut"] = outside
	if st == "alarm" and clock_min >= float(raid["t_dismount"]):
		if _fight_ready():
			raid["state"] = "fight"
			st = "fight"
		else:
			_strike()
			raid["state"] = "contact"
			st = "contact"
	if st == "fight":
		_hold_raid()
	if st == "fight" and (not _frames_live() or clock_min >= float(raid["t_end"])):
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


func _frames_live() -> bool:
	return _in_frame


func _fight_ready() -> bool:
	if not live_fights or crowd == null or not _frames_live() or raid.has("force_outcome"):
		return false
	if fight == null:
		fight = BpFight.new(self)
		fight.set("party", fight_party)
		fight.set("party_side", fight_side)
		(crowd.get_parent() if crowd.get_parent() != null else self).add_child(fight)
	return bool(fight.call("ready_for", raid))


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
	raid["t_gone"] = float(raid["t_clear"]) + 2.0
	metrics["raids_fought"] = int(metrics.get("raids_fought", 0)) + 1


func fight_abort() -> void:
	if raid.is_empty() or str(raid["state"]) != "fight":
		return
	_strike()
	raid["state"] = "contact"


func clock_cap() -> float:
	return float(fight.call("clock_cap")) if fight != null else INF


func band_about() -> bool:
	return not band.is_empty() and clock_min - float(band["last_raid_min"]) < 6.0 * 1440.0


## the cutter's pose: {pos, yaw, on, moving}
func cutter_pose() -> Dictionary:
	if raid.is_empty() or bool(raid.get("by_land", false)):
		return {"on": false}
	var t := clock_min
	var route: Array = raid["route"]
	var L := 0.0
	for i in range(route.size() - 1):
		L += (route[i] as Vector2).distance_to(route[i + 1])
	var s: float
	var back := false
	if t < float(raid["t_ride"]):
		return {"on": false}
	elif t < float(raid["t_dismount"]):
		s = (t - float(raid["t_ride"])) * RIDE_M_MIN
	elif t < float(raid["t_end"]) + DISMOUNT_M / RUN_M_MIN + 2.0:
		s = L
	else:
		s = L - (t - float(raid["t_end"]) - 2.0) * RIDE_M_MIN
		back = true
	if s < 0.0:
		return {"on": false}
	var acc := 0.0
	for i in range(route.size() - 1):
		var a: Vector2 = route[i]
		var b: Vector2 = route[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s - 1e-6:
			var d: Vector2 = (b - a).normalized() * (-1.0 if back else 1.0)
			return {"pos": a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0)), "yaw": atan2(d.x, d.y), "on": true, "moving": s < L - 1e-3}
		acc += sl
	return {"on": false}


## the boarders: aboard the cutter (mounted), then ashore on foot to the shed and back (Esper's riders' shape)
func raider_actors() -> Array:
	var out: Array = []
	if raid.is_empty():
		return out
	var t := clock_min
	var dsm: Vector2 = raid["dismount_pt"]
	var tp: Vector2 = raid["target_pt"]
	var n: int = int(raid["riders"])
	var passed: bool = str(raid["outcome"]) == "passed"
	var by_land: bool = bool(raid.get("by_land", false))
	var run_m: float = dsm.distance_to(tp) if not by_land else 0.0
	var t_back: float = float(raid["t_end"]) + run_m / RUN_M_MIN
	var dir_in: Vector2 = (tp - dsm).normalized() if dsm.distance_to(tp) > 0.5 else Vector2(0, -1)
	var side: Vector2 = dir_in.orthogonal()
	var fell: Dictionary = raid.get("down", {})
	var cp := cutter_pose()
	for k in range(n):
		if fell.has(k):
			continue
		var back: float = float(k / 4) * RAIDER_GAP
		var lat: float = (float(k % 4) - 1.5) * RAIDER_SIDE
		var e := {"id": "%s.rider.%d" % [raid["id"], k], "group": "raider"}
		if t < float(raid["t_dismount"]) or (not passed and t >= t_back) or (passed and t >= float(raid["t_dismount"]) + 1.0):
			if by_land and t >= float(raid["t_dismount"]) - 30.0 and t < float(raid["t_dismount"]):
				# (the turncoat's men waiting at the wharf for the word)
				e["pos"] = raid_camp + Vector2(float(k % 6) * 1.3, float(k / 6) * 1.3 + 2.0)
				e["yaw"] = 0.0
				e["moving"] = false
				e["mounted"] = false
				out.append(e)
				continue
			if not bool(cp.get("on", false)):
				continue
			e["pos"] = (cp["pos"] as Vector2) + Vector2(lat * 0.6, -back * 0.5).rotated(-float(cp["yaw"]))
			e["yaw"] = float(cp["yaw"])
			e["moving"] = false
			e["mounted"] = true          # (aboard: drawn as the cutter's crew, not on foot)
		else:
			var spot: Vector2 = tp + side * (float(k) - float(n) * 0.5) * 1.6 - dir_in * float(k % 3) * 1.6
			var start: Vector2 = dsm + side * lat - dir_in * back * 0.3
			if by_land:
				start = _along(raid["route"], float(k) * 1.4)
			var t_run: float = maxf(0.2, (float(raid["t_contact"]) - float(raid["t_dismount"])))
			if t < float(raid["t_contact"]):
				var f: float = clampf((t - float(raid["t_dismount"])) / t_run, 0.0, 1.0)
				e["pos"] = _along(raid["route"], f * _route_len(raid["route"])) + side * lat if by_land else start.lerp(spot, f)
				e["yaw"] = atan2(dir_in.x, dir_in.y)
				e["moving"] = true
			elif t < float(raid["t_end"]):
				e["pos"] = spot
				e["yaw"] = atan2(-dir_in.x, -dir_in.y) if str(raid["outcome"]) == "broken" else float(k) * 0.9
				e["moving"] = str(raid["outcome"]) == "broken"
			else:
				var f2: float = clampf((t - float(raid["t_end"])) / maxf(0.2, t_back - float(raid["t_end"])), 0.0, 1.0)
				e["pos"] = spot.lerp(start, f2)
				e["yaw"] = atan2(-dir_in.x, -dir_in.y)
				e["moving"] = true
			e["mounted"] = false
		out.append(e)
	return out


func _route_len(r: Array) -> float:
	var L := 0.0
	for i in range(r.size() - 1):
		L += (r[i] as Vector2).distance_to(r[i + 1])
	return L


func _along(r: Array, s: float) -> Vector2:
	var acc := 0.0
	for i in range(r.size() - 1):
		var a: Vector2 = r[i]
		var b: Vector2 = r[i + 1]
		var sl: float = a.distance_to(b)
		if acc + sl >= s:
			return a.lerp(b, clampf((s - acc) / maxf(sl, 1e-6), 0.0, 1.0))
		acc += sl
	return r[-1] if not r.is_empty() else Vector2.ZERO


func raid_report() -> Dictionary:
	var log: Array = []
	for r_v: Variant in raids:
		var r: Dictionary = r_v
		log.append({"id": r["id"], "target": r["target"], "outcome": r["outcome"], "take": r["take"], "burnt": r["burnt"], "killed": r.get("killed", 0),
			"bounty": r.get("bounty", 0.0), "ledgers": r.get("ledgers", false), "defence": r.get("defence", {}), "day": int(float(r["t_contact"]) / 1440.0)})
	return {"band": band.get("name", ""), "riders": band.get("riders_now", 0), "killed": band.get("killed", 0), "raids": log, "alarm": alarm, "gates_open": gates_open}


func _witnesses_at_cove() -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) != "SLEEP" and str((places.get(str(c["place"]), {"tier": ""}) as Dictionary)["tier"]) == "cove":
			out.append(int(c["idx"]))
			if out.size() > 60:
				break
	return out


# ================================================================================================================ heat
const HEAT_SEEK := 0.6
const HEAT_BREAK := 0.75
const HEAT_EVERY := 20.0
const EXPOSURES := ["sun", "shade", "water", "indoors", "home", "hearth"]
const KIND_EXPOSURE := {"shop": "indoors", "works": "indoors", "store": "indoors", "market": "sun", "terrace": "sun", "harbor": "sun", "berth": "sun",
	"hoist": "sun", "raid": "sun", "shrine": "shade", "civic": "shade", "tavern": "hearth", "guard": "sun"}
var _heat_acc := 0.0


func exposure_of(c: Dictionary) -> String:
	if clock_min < float(c.get("t1", 0.0)):
		return "sun" if float(climate.sun_k(_hour_of(clock_min))) > 0.05 else "shade"
	if str(c["place"]) == str(c["home"]):
		return "home"
	var p: Dictionary = places.get(str(c["place"]), {})
	var kind: String = str(p.get("kind", "house"))
	if kind == "house":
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
	_heat_acc += dtm
	if _heat_acc < HEAT_EVERY:
		return
	var dt: float = _heat_acc
	_heat_acc = 0.0
	_refresh_felt()
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var e: String = exposure_of(c)
		c["exposure"] = e
		var h0: float = float(c["heat"])
		var h: float = float(climate.step_heat(h0, float(_felt[e]), dt))
		c["heat"] = h
		if alarm or str(c["act"]) in ["COOL_OFF", "WARM_UP", "SLEEP", "CART", "LOAD", "UNLOAD"]:
			continue
		if (h >= HEAT_BREAK and h0 < HEAT_BREAK) or (h <= -HEAT_BREAK and h0 > -HEAT_BREAK):
			metrics["heat_breaks"] = int(metrics.get("heat_breaks", 0)) + 1
			_choose_task(c)


## the chain's heat step (a host policy): too hot, to the shade of a venue or home to rest; too cold, home to the hearth.
## COOL_OFF and REST are the one table's; WARM_UP, which the table does not hold, takes COOL_OFF's time (its mirror)
func _heat_task(c: Dictionary, _t: Dictionary = {}) -> Dictionary:
	var h: float = float(c.get("heat", 0.0))
	if h >= HEAT_SEEK:
		var dest := _nearest_with("SOCIALIZE", c, str(c["home"])) if _h(int(c["seed"]), 61) < 0.3 else str(c["home"])
		metrics["cool_trips"] = int(metrics.get("cool_trips", 0)) + 1
		return KTownTask.act(dest, "COOL_OFF" if dest != str(c["home"]) else "REST")
	elif h <= -HEAT_SEEK:
		metrics["warm_trips"] = int(metrics.get("warm_trips", 0)) + 1
		return KTownTask.act(str(c["home"]), "WARM_UP")
	return {}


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
	return {"value": snappedf(h, 0.02), "label": EsperClimate.label(h), "air_c": snappedf(float(_felt.get("air", 0.0)), 0.5), "felt_c": snappedf(felt, 0.5), "where": where}


const EXPOSURE_WORDS := {"sun": "in the sun", "shade": "in shade", "water": "by the water", "indoors": "indoors", "home": "at home", "hearth": "by a fire"}
const ROLE_WORDS := {"bp_smith": "Nickel-steel crucible smith", "bp_collier": "Collier and coker", "bp_rigger": "Hoist-rigger", "bp_mariner": "Lugger mariner",
	"bp_terrace": "Wrack-terrace grower", "bp_factor": "Sea-factor", "bp_envoy": "Truce envoy factor", "bp_carter": "Rim cart hand", "guard": "Guard of the Ring", "household": "Keeps house"}


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci < 0 or ci >= citizens.size():
		return {}
	var c: Dictionary = citizens[ci]
	_needs_now(c)
	var p: Dictionary = places.get(str(c["place"]), {})
	var pname: String = _place_name(p)
	var moving: bool = clock_min < float(c["t1"])
	var n: Dictionary = c["needs"]
	var hh := _hh(c)
	var e: String = str(c.get("exposure", "home"))
	if _felt.is_empty():
		_refresh_felt()
	var load_s := ""
	for g: String in (c["load"] as Dictionary):
		load_s += "%s%.0f %s" % [", " if load_s != "" else "", float((c["load"] as Dictionary)[g]), g.replace("_", " ")]
	var role_w: String = str(ROLE_WORDS.get(str(c["role"]), str((roles.get(str(c["role"]), {}) as Dictionary).get("name", str(c["role"]).capitalize()))))
	var pr := person(ci)
	return {
		"kind": "npc", "citizen_idx": ci, "id": str(c["id"]), "badge": "SIM CITIZEN", "name": str(pr["name"]), "person": pr,
		"subtitle": "%s · %s · %s" % [role_w, {"exile": "Unpainted exile", "creole": "Farport creole", "truce": "Truce envoy"}.get(str(c["cohort"]), ""), KPerson.line(pr)],
		"activity_code": ("WALK -> " + str(c["act"])) if moving else str(c["act"]),
		"activity_text": ("Walking to %s (%s)" % [pname, str(c["act"]).to_lower().replace("_", " ")]) if moving else ("%s at %s" % [str(c["act"]).capitalize().replace("_", " "), pname])
			+ ((" · carrying " + load_s) if load_s != "" else ""),
		"household_summary": "%s · %d in the house · purse %.1f" % [str(hh["surname"]), (hh["members"] as Array).size(), float(hh["purse"])],
		"social_ties": [], "combat_summary": "", "combat_bars": [], "limbs": [],
		"need_bars": [
			{"label": "Food", "pct": snappedf(float(n["eat"]) * 100.0, 5.0)}, {"label": "Water", "pct": snappedf(float(n["drink"]) * 100.0, 5.0)},
			{"label": "Sleep", "pct": snappedf(float(n["sleep"]) * 100.0, 5.0)}, {"label": "Social", "pct": snappedf(float(n["social"]) * 100.0, 5.0)},
			{"label": "Rest", "pct": snappedf(float(n["rest"]) * 100.0, 5.0)}],
		"heat": heat_row(float(c["heat"]), float(_felt.get(e, 0.0)), str(EXPOSURE_WORDS.get(e, e))),
		"news": get_citizen_news_line(ci),
	}


func _place_name(p: Dictionary) -> String:
	if p.is_empty():
		return "?"
	if str(p.get("name", "")) != "":
		return str(p["name"])
	match str(p["kind"]):
		"house":
			return "a house"
		"terrace":
			return "the wrack terraces"
		"harbor", "berth":
			return "the Kettle quay"
		"guard":
			return "a guard post"
		"shrine":
			return "a lintel shrine"
		"tavern":
			return "a tea house"
		"raid":
			return "the quay"
	return str(p.get("key", "")).replace("et_", "the ").replace("_", " ")


# ================================================================================================================ the clock
func jump_to(day: float, hour: float) -> void:
	var t := day * 1440.0 + hour * 60.0
	if t < clock_min:
		clock_min = t
		if not raid.is_empty():
			raid = {}
			alarm = false
			_set_gates(true)
		_planned_days = {}
		_due = {}
		_due_cursor = int(floor(clock_min / SLICE_MIN))
		for c_v: Variant in citizens:
			(c_v as Dictionary)["nt"] = clock_min
			_choose_task(c_v as Dictionary)
			_arrive_now(c_v as Dictionary)
		return
	step_minutes(t - clock_min)


func _arrive_now(c: Dictionary) -> void:
	var walk_t: float = float(c["t1"]) - float(c["t0"])
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["task_end"] = maxf(clock_min + 1.0, float(c["task_end"]) - walk_t)
	c["path"] = [c["spot"], c["spot"]]
	c["ts"] = PackedFloat32Array([clock_min, clock_min])
	var py: float = float((places.get(str(c["place"]), {}) as Dictionary).get("y", NAN))
	c["ys"] = [py, py]
	var tr: String = str((places.get(str(c["place"]), places[c["home"]]) as Dictionary)["tier"])
	c["ptiers"] = [tr, tr]
	_schedule(c)


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm: float = minf(SLICE_MIN, left)
		_slice(dtm)
		left -= dtm
	_pose_pass()


func _slice(dtm: float) -> void:
	clock_min += dtm
	var u := Time.get_ticks_usec()
	var cur: int = int(floor(clock_min / SLICE_MIN + 1e-6))
	while _due_cursor <= cur:
		var lst: Array = _due.get(_due_cursor, [])
		_due.erase(_due_cursor)
		for ci_v: Variant in lst:
			var c: Dictionary = citizens[int(ci_v)]
			if int(c.get("due", -1)) == _due_cursor:
				_complete(c)
		_due_cursor += 1
	u = _prof("people", u)
	_tick_heat(dtm)
	u = _prof("heat", u)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		var hrs: float = float(hb - _last_hour_bucket)
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_spawn_due_ships(false)
		_tick_prices(hrs)
		_tick_unrest(hrs, hb)
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_end_of_day()
		_plan_raid_day(db)
		_tick_news_daily(db)
	u = _prof("hourly", u)
	_tick_ships()
	_tick_hoists()
	u = _prof("ships", u)
	_tick_carts()
	u = _prof("carts", u)
	_tick_raid()
	_news_acc += dtm
	if _news_acc >= 20.0:
		_news_acc = 0.0
		_tick_news(int(clock_min / 20.0))
	u = _prof("news", u)
	if dead_layer != null:
		dead_layer.call("tick")
	_prof("dead", u)


## the sim's time by part (microseconds summed since the start): metrics["prof"]
func _prof(k: String, u0: int) -> int:
	var u := Time.get_ticks_usec()
	var pr: Dictionary = metrics.get("prof", {})
	pr[k] = int(pr.get(k, 0)) + (u - u0)
	metrics["prof"] = pr
	return u


var time_moves := true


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
	var u1 := Time.get_ticks_usec()
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if ships_view != null:
		ships_view.call("frame", dt)
	if fight != null:
		fight.call("step", dt)
	if dead_layer != null:
		dead_layer.call("frame")
	_law_step(viewer_pos)
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0
	metrics["us_step"] = lerpf(float(metrics.get("us_step", 0.0)), float(u1 - u0), 0.05)
	metrics["us_embody"] = lerpf(float(metrics.get("us_embody", 0.0)), float(Time.get_ticks_usec() - u1), 0.05)


# ================================================================================================================ poses
## the mover's book (KMover, RECONCILE step 2a): catch-ups and warps, reported in metrics["mover"]
var mover_book: Dictionary = {}


## where a citizen is drawn: where the task wants it (_want_pos), as far as KMover has brought it at its pace (the pose
## pass at the end of each step); a citizen not yet through the pass is where it wants to be
func citizen_pos(c: Dictionary) -> Dictionary:
	var w: Dictionary = _want_pos(c)
	if not (c.get("mv_at") is Vector3):
		return w
	var at: Vector3 = c["mv_at"]
	var wp: Vector2 = w["pos"]
	var dp := Vector2(at.x, at.z)
	if dp.distance_squared_to(wp) > 1e-6:
		var dd: Vector2 = wp - dp
		w["pos"] = dp
		w["yaw"] = atan2(dd.x, dd.y)
		w["moving"] = true
		w["outdoor"] = true
	if w.has("y"):
		w["y"] = at.y
	return w


## every citizen drawn through KMover at its pace: its own (a run under the bell), a cart's, or a ride's (a stage of its
## way lasting a minute or more faster than its own pace can only be a hoist's cradle or a cart)
func _pose_pass() -> void:
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var w: Dictionary = _want_pos(c)
		var wp: Vector2 = w["pos"]
		var wy: float = float(w["y"]) if w.has("y") and not is_nan(float(w["y"])) else ((c["mv_at"] as Vector3).y if c.get("mv_at") is Vector3 else 0.0)
		KMover.follow(c, Vector3(wp.x, wy, wp.y), clock_min, _mover_m_min(c), mover_book)
	metrics["mover"] = KMover.report(mover_book)


func _mover_m_min(c: Dictionary) -> float:
	var sp: float = float(c.get("speed", WALK_M_MIN))
	if str(c["act"]) == "CART":
		sp = maxf(sp, KMover.m_min("cart"))
	var ts: PackedFloat32Array = c["ts"]
	var path: Array = c["path"]
	if clock_min < float(c["t1"]) and ts.size() >= 2 and path.size() == ts.size():
		var k: int = clampi(ts.bsearch(clock_min, false), 1, ts.size() - 1)
		var dur: float = ts[k] - ts[k - 1]
		if dur >= 1.0:
			var seg: float = (path[k - 1] as Vector2).distance_to(path[k] as Vector2)
			var ys: Array = c["ys"]
			if k < ys.size() and not is_nan(float(ys[k - 1])) and not is_nan(float(ys[k])):
				seg = Vector3(seg, float(ys[k]) - float(ys[k - 1]), 0.0).length()
			sp = maxf(sp, seg / dur)
	return sp


func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	if str(c["act"]) == "CART" and c.has("cart"):
		var ct: Dictionary = carts[int(c["cart"])]
		if not (ct["job"] as Dictionary).is_empty():
			var bd: Dictionary = ct.get("board", {})
			if not bd.is_empty() and t < float(bd["t1"]):
				var fb: float = clampf((t - float(bd["t0"])) / maxf(float(bd["t1"]) - float(bd["t0"]), 1e-6), 0.0, 1.0)
				var db: Vector2 = (bd["to"] as Vector2) - (bd["from"] as Vector2)
				return {"pos": (bd["from"] as Vector2).lerp(bd["to"], fb), "yaw": atan2(db.x, db.y), "moving": db.length() > 0.05, "outdoor": true}
			var cp := cart_pose(ct, t)
			var d: Vector2 = cp["dir"]
			return {"pos": (cp["pos"] as Vector2) + d * 1.7, "yaw": float(cp["yaw"]), "moving": bool(cp["moving"]), "outdoor": true}
	var p: Dictionary = places.get(str(c["place"]), {})
	var ts: PackedFloat32Array = c["ts"]
	if t < float(c["t1"]) and ts.size() >= 2:
		var path: Array = c["path"]
		var k: int = clampi(ts.bsearch(t, false), 1, ts.size() - 1)
		var a: Vector2 = path[k - 1]
		var b: Vector2 = path[k]
		var f: float = clampf((t - ts[k - 1]) / maxf(ts[k] - ts[k - 1], 1e-6), 0.0, 1.0)
		var q: Vector2 = a.lerp(b, f)
		var mv: bool = a.distance_squared_to(b) > 1e-4
		var d2: Vector2 = (b - a).normalized() if mv else Vector2.ZERO
		var out := {"pos": q, "yaw": atan2(d2.x, d2.y) if mv else float(int(c["seed"]) % 360) * 0.0174533, "moving": mv, "outdoor": true}
		var ys: Array = c["ys"]
		if k < ys.size() and not is_nan(float(ys[k - 1])) and not is_nan(float(ys[k])):
			out["y"] = lerpf(float(ys[k - 1]), float(ys[k]), f)
		return out
	var indoor: bool = not bool(p.get("outdoor", false)) or str(c["act"]) in ["SLEEP", "REST", "EAT", "SHELTER", "DEAD", "MUSTER", "DOLE"]
	var res := {"pos": c["spot"], "yaw": float(int(c["seed"]) % 360) * 0.0174533, "moving": false, "outdoor": not indoor}
	if not is_nan(float(p.get("y", NAN))):
		res["y"] = float(p["y"])
	return res


func off_bed_sleepers() -> int:
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" and clock_min >= float(c["t1"]):
			if (c["spot"] as Vector2).distance_to(c["bed"]) > 0.5:
				n += 1
	return n


# ================================================================================================================ news
## KNews (krator/news.gd), as Skywatch keeps it: the ships bring what had happened at their home ports by the day they
## sailed and carry the town's own news out; townsfolk at a place pass it on. Sources and lines are made here from the
## trade lines (bp-sim.json), not from data/news/news.json (Skywatch's). Holders: "c:<idx>", "cv:<ship id>", "notice:<place>".
var news: KNews = null
var news_enabled := true
var _news_acc := 0.0
var _news_flags := {}
const NEWS_ABOUT := ["exile_syndicate", "eternal_state", "eternian_underground", "yonni_queens", "crook_mariners", "ria_smugglers", "player", "council"]


func _news_ready() -> bool:
	if not news_enabled:
		return false
	if news == null:
		news = KNews.new()
		var src := {}
		var tpl := {}
		for lid: String in lines:
			var line: Dictionary = lines[lid]
			var pid: String = str(line.get("partner", lid))
			var pname: String = str(line.get("partnerName", pid))
			src[lid] = {"id": pid, "name": pname, "about": str(line.get("faction", "")), "days": maxi(1, int(round(float(line.get("distKm", 400)) / 220.0))), "cap": 3,
				"notice": true, "teller": "a hand off the %s" % str(line.get("vessel", "ship")).replace("bp", "").to_lower()}
			var rows: Array = []
			for g: String in (line.get("out", []) as Array):
				rows.append({"kind": "market", "about": str(line.get("faction", "")), "text": "%s is dear at %s: they will pay well for it" % [g.replace("_", " ").capitalize(), pname],
					"weight": 0.45, "every": 3, "ttl_days": 6.0, "data": {"good": g, "dir": 1}, "topic": "mkt:%s:%s" % [pid, g]})
			for g2: String in (line.get("inn", []) as Array):
				rows.append({"kind": "market", "about": str(line.get("faction", "")), "text": "%s is going cheap at %s" % [g2.replace("_", " ").capitalize(), pname],
					"weight": 0.35, "every": 4, "ttl_days": 6.0, "data": {"good": g2, "dir": -1}, "topic": "mkt:%s:%s" % [pid, g2]})
			rows.append({"kind": "censorate", "about": "eternal_state", "text": "The Censorate's revenue cutters were seen off %s, asking after the Ring's ledgers" % pname,
				"weight": 0.7, "tone": -0.5, "power": 0.4, "every": 4, "urgent": true, "ttl_days": 5.0, "topic": "censorate:" + pid})
			rows.append({"kind": "talk", "about": str(line.get("faction", "")), "text": "%s keep the truce with the Ring and want more of its nickel-steel" % pname,
				"weight": 0.3, "tone": 0.3, "every": 2, "ttl_days": 4.0, "topic": "talk:" + pid})
			tpl[pid] = rows
		tpl["local"] = {
			"arrival": {"text": "{name} is in at the Kettle", "weight": 0.25, "ttl_days": 1.5},
			"landing_seen": {"text": "A revenue cutter is coming in through the jaws: the gong is up", "weight": 0.8, "about": "eternal_state", "tone": -0.6, "ttl_days": 2.0},
			"landing": {"text": "The Censorate landed at the Kettle quay: {outcome}", "weight": 0.9, "about": "eternal_state", "tone": -0.5, "power": 0.3, "ttl_days": 6.0},
			"shortage": {"text": "No {good} to be had on the rim", "weight": 0.5, "about": "council", "tone": -0.2, "ttl_days": 3.0},
			"glut": {"text": "{good} is going cheap at the Prize-Bazaar", "weight": 0.3, "ttl_days": 3.0},
			"player_theft": {"text": "A stranger was seen taking {good} from {where_name}", "weight": 0.6, "about": "player", "tone": -0.5, "ttl_days": 5.0},
			"player_arrest": {"text": "{name} of the Ring's guard took the stranger to the watch", "weight": 0.5, "about": "player", "tone": -0.3, "ttl_days": 4.0},
			"player_loot": {"text": "A stranger robbed the Ring's dead on the quay", "weight": 0.7, "about": "player", "tone": -0.7, "ttl_days": 6.0},
			"unrest_grumble": {"text": "The rim grumbles: {grievance}", "weight": 0.4, "about": "council", "tone": -0.2, "ttl_days": 3.0},
			"unrest_demand": {"text": "People stand before the Counting-Court: {grievance}", "weight": 0.6, "about": "council", "tone": -0.4, "ttl_days": 3.0},
			"unrest_strike": {"text": "The hoist crews have downed their lines: {grievance}", "weight": 0.8, "about": "council", "tone": -0.6, "ttl_days": 4.0},
			"unrest_calm": {"text": "The rim is quiet again", "weight": 0.3, "about": "council", "tone": 0.2, "ttl_days": 2.0},
			"crisis": {"text": "The Council of Bare Lintels sits through the night: {grievance}", "weight": 0.7, "about": "council", "ttl_days": 3.0},
			"crackdown": {"text": "The Ring's guards cleared the Counting-Court steps", "weight": 0.6, "about": "council", "tone": -0.5, "ttl_days": 4.0},
			"relief": {"text": "The Council paid out {n} from the treasury to the working hands", "weight": 0.5, "about": "council", "tone": 0.5, "ttl_days": 4.0},
			"player_stir": {"text": "A stranger says it aloud: {grievance}", "weight": 0.55, "about": "council", "tone": -0.4, "ttl_days": 4.0},
			"player_calm": {"text": "A stranger speaks for the Council's patience", "weight": 0.45, "about": "council", "tone": 0.35, "ttl_days": 4.0},
			"denial": {"text": "The Free Block-Press posts the Council's answer to the stranger's talk", "weight": 0.5, "about": "council", "tone": 0.3, "official": true, "ttl_days": 4.0},
		}
		news.sources = src
		news.templates = tpl
	return true


func _news_event(kind: String, vals: Dictionary, id: String, witnesses: Array) -> String:
	if not _news_ready():
		return ""
	var nid: String = news.local(kind, vals, clock_min, id)
	if nid == "":
		return ""
	metrics["news_local_events"] = int(metrics.get("news_local_events", 0)) + 1
	for w_v: Variant in witnesses:
		var wi: int = int(w_v)
		if wi < 0 or wi >= citizens.size():
			continue
		news.learn("c:%d" % wi, nid, clock_min)
	return nid


func _news_src(sh: Dictionary) -> Dictionary:
	return news.sources.get(str(sh["line"]), {}) if news != null else {}


func _news_ship_in(sh: Dictionary) -> void:
	if not _news_ready():
		return
	var src := _news_src(sh)
	if src.is_empty():
		return
	var day_n: int = int(floor(clock_min / 1440.0))
	var holder := "cv:" + str(sh["id"])
	var set_out: int = day_n - int(src.get("days", 2))
	var got: Array = news.load_carrier(holder, str(src["id"]), set_out - 6, set_out, clock_min, int(src.get("cap", 3)))
	metrics["news_brought"] = int(metrics.get("news_brought", 0)) + got.size()
	var pl: String = str(sh.get("pplace", _quay_id))
	for id_v: Variant in got:
		if bool((news.items[str(id_v)] as Dictionary)["official"]) or str((news.items[str(id_v)] as Dictionary)["kind"]) == "censorate":
			news.learn("notice:" + _quay_id, str(id_v), clock_min, holder, 1, 1.0)
	var seen: Array = _people_at(pl) + _people_at(_quay_id)
	_news_event("arrival", {"name": str(sh["name"]), "topic": "in:" + str(sh["id"])}, "l:in:%s" % str(sh["id"]), seen)
	for j in range(mini(4, seen.size())):
		news.tell(holder, "c:%d" % int(seen[j]), clock_min, 2)
		news.tell("c:%d" % int(seen[j]), holder, clock_min, 2)


func _news_ship_out(sh: Dictionary) -> void:
	if not _news_ready():
		return
	var src := _news_src(sh)
	if src.is_empty():
		return
	var holder := "cv:" + str(sh["id"])
	var seen: Array = _people_at(str(sh.get("pplace", _quay_id)))
	for j in range(mini(4, seen.size())):
		news.tell("c:%d" % int(seen[j]), holder, clock_min, 3)
	var n: int = news.carry_out(holder, str(src["id"]), clock_min + float(src.get("days", 2)) * 1440.0)
	metrics["news_carried_out"] = int(metrics.get("news_carried_out", 0)) + n


func _people_at(pid: String) -> Array:
	var out: Array = []
	if not places.has(pid):
		return out
	for cid: Variant in ((places[pid] as Dictionary)["workers"] as Array):
		var c := _cit(str(cid))
		if not c.is_empty() and str(c["act"]) != "SLEEP" and str(c["place"]) == pid:
			out.append(int(c["idx"]))
	return out


func _tick_news(bucket: int) -> void:
	if not _news_ready() or news.items.is_empty():
		return
	var by_place := {}
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == "SLEEP" or clock_min < float(c["t1"]):
			continue
		var pid: String = str(c["place"])
		if not by_place.has(pid):
			by_place[pid] = []
		(by_place[pid] as Array).append(int(c["idx"]))
	var told := 0
	var read := 0
	for pid2: String in by_place:
		var here: Array = by_place[pid2]
		var nh: String = "notice:" + pid2
		if news.known.has(nh):
			for j in range(mini(4, here.size())):
				read += news.tell(nh, "c:%d" % int(here[(bucket + j) % here.size()]), clock_min, 1, 1.0).size()
		if here.size() < 2:
			continue
		var talkers: Array = []
		for ci_v: Variant in here:
			var act: String = str((citizens[int(ci_v)] as Dictionary)["act"])
			if (bucket + int(ci_v)) % (2 if act in ["SOCIALIZE", "RELAX", "EAT", "BUY", "PLAY"] else 5) == 0:
				talkers.append(int(ci_v))
		var n: int = talkers.size()
		if n < 2:
			continue
		var off: int = (bucket + int(KNews.h32(pid2) % 97)) % n
		for j2 in range(0, n - 1, 2):
			told += news.exchange("c:%d" % int(talkers[(off + j2) % n]), "c:%d" % int(talkers[(off + j2 + 1) % n]), clock_min, 1, bucket)
	metrics["news_tellings"] = int(metrics.get("news_tellings", 0)) + told
	metrics["news_read"] = int(metrics.get("news_read", 0)) + read


const NEWS_STAPLES := ["sweet_potato", "taro", "fish", "rice", "wheat", "coke_coal"]


func _tick_news_daily(day_n: int) -> void:
	if not _news_ready():
		return
	news.tidy(clock_min)
	var at_market: Array = []
	for id: String in _act_index("BUY"):
		at_market.append_array(_people_at(id))
	for g2: String in NEWS_STAPLES:
		var pf: float = price_factor(g2)
		var kind: String = "shortage" if pf >= PRICE_SHORT else ("glut" if pf <= PRICE_GLUT else "")
		if kind != "" and int(_news_flags.get(kind + g2, -99)) < day_n - 3:
			_news_flags[kind + g2] = day_n
			_news_event(kind, {"good": g2.replace("_", " "), "data": {"good": g2, "dir": 1 if kind == "shortage" else -1}, "topic": "stores:" + g2}, "l:%s:%s:%d" % [kind, g2, day_n], at_market)


## what the news does to a ship's trade in a good: {qty, price, why} (its home's market as it carries the news of it in;
## what its home has heard of this town's stores)
func _trade_bias(sh: Dictionary, good: String, role: String) -> Dictionary:
	var out: Dictionary = {"qty": 1.0, "price": 1.0, "why": []}
	if news == null:
		return out
	var src := _news_src(sh)
	if src.is_empty():
		return out
	var q := 1.0
	var p := 1.0
	for id: String in news.what("cv:" + str(sh["id"])):
		var r: Dictionary = news.items.get(id, {})
		var d: Dictionary = r.get("data", {})
		if r.is_empty() or str(r["source"]) == "local" or str(d.get("good", "")) != good:
			continue
		var dir: float = float(d.get("dir", 0.0))
		var f: float = news.fresh(id, clock_min)
		if role == "out":
			q *= 1.0 + 0.45 * dir * f
			p *= 1.0 + 0.2 * dir * f
		else:
			q *= 1.0 - 0.35 * dir * f
			p *= 1.0 + 0.25 * dir * f
		(out["why"] as Array).append(id)
	for k_v: Variant in news.known_abroad(str(src["id"]), clock_min):
		var k: Dictionary = k_v
		var rec: Dictionary = k["rec"]
		if not (str(rec["kind"]) in ["shortage", "glut"]) or str((rec.get("data", {}) as Dictionary).get("good", "")) != good:
			continue
		var f2: float = clampf(1.0 - (clock_min - float(k["arrive"])) / (6.0 * 1440.0), 0.0, 1.0) * float(k["fid"])
		var short: bool = str(rec["kind"]) == "shortage"
		q *= 1.0 + ((0.6 if short else -0.4) if role == "in" else (-0.5 if short else 0.4)) * f2
		(out["why"] as Array).append(str(k["id"]))
	out["qty"] = clampf(q, 0.3, 2.2)
	out["price"] = clampf(p, 0.7, 1.6)
	return out


func get_trade_report() -> Dictionary:
	var rows: Array = []
	if news != null:
		for sh_v: Variant in ships:
			var sh: Dictionary = sh_v
			var line: Dictionary = lines.get(str(sh["line"]), {})
			for role: String in ["in", "out"]:
				for g: String in (line.get("inn" if role == "in" else "out", []) as Array):
					var b := _trade_bias(sh, g, role)
					if absf(float(b["qty"]) - 1.0) > 0.01 or absf(float(b["price"]) - 1.0) > 0.01:
						var why: Array = []
						for id_v: Variant in (b["why"] as Array):
							why.append(str((news.items.get(str(id_v), {}) as Dictionary).get("text", id_v)))
						rows.append({"caravan": str(sh["id"]), "good": g, "role": role, "qty": float(b["qty"]), "price": float(b["price"]), "why": why})
	var prices := {}
	for g2: String in _price_fac:
		if absf(float(_price_fac[g2]) - 1.0) > 0.02:
			prices[g2] = float(_price_fac[g2])
	var ships_rep: Array = []
	for sh_v: Variant in ships:
		var sh2: Dictionary = sh_v
		ships_rep.append({"id": sh2["id"], "line": sh2["line"], "state": sh2["state"], "berth": sh2["berth"], "cargo": KTownCarry.load_kg(sh2["cargo"]), "to_load": KTownCarry.load_kg(_to_load(sh2))})
	return {"rows": rows, "prices": prices, "ships": ships_rep, "down_orders": down_orders()}


func get_citizen_news_line(ci: int) -> String:
	if news == null or ci < 0 or ci >= citizens.size():
		return ""
	return news.say("c:%d" % ci, clock_min, _news_label)


func _news_label(holder: String) -> String:
	if holder.begins_with("cv:"):
		return "a hand off a ship in the Kettle"
	if holder.begins_with("c:"):
		var ci: int = int(holder.substr(2))
		return str(person(ci)["name"]) if ci >= 0 and ci < citizens.size() else "someone"
	if holder.begins_with("notice:"):
		return "the notice at the quay"
	if holder == "player":
		return "the stranger"
	return ""


func get_news_report() -> Dictionary:
	var rep: Dictionary = {"items": [], "standing": {}, "abroad": {}, "stats": {}}
	if news == null:
		return rep
	var holders: Array = []
	for ci in range(citizens.size()):
		holders.append("c:%d" % ci)
	for id: String in news.items:
		var r: Dictionary = news.items[id]
		(rep["items"] as Array).append({"id": id, "kind": str(r["kind"]), "about": str(r["about"]), "source": str(r["source"]), "text": str(r["text"]),
			"reach": news.reach(id, holders), "fresh": news.fresh(id, clock_min), "weight": float(r["weight"])})
	for about: String in NEWS_ABOUT:
		(rep["standing"] as Dictionary)[about] = {"tone": news.standing(holders, about, clock_min), "power": news.standing(holders, about, clock_min, "power")}
	for key: String in news.sources:
		var sid: String = str((news.sources[key] as Dictionary)["id"])
		(rep["abroad"] as Dictionary)[sid] = {"known": news.known_abroad(sid, clock_min).size(), "on_the_road": (news.abroad.get(sid, {}) as Dictionary).size() - news.known_abroad(sid, clock_min).size()}
	rep["stats"] = news.stats.duplicate()
	return rep


# ================================================================================================================ unrest
var unrest: KUnrest = null
var unrest_enabled := true
var _unrest_stage_i := 0
var _unrest_favours := {}
const UNREST_DOLE := 0.8


func _tick_unrest(hrs: float, hour_i: int) -> void:
	if not unrest_enabled:
		return
	if unrest == null:
		unrest = KUnrest.new()
		unrest.pushback = 1.3
		unrest.auto_answer = false
	for g: String in NEWS_STAPLES:
		var pf: float = price_factor(g)
		unrest.press("short:" + g, (pf - 1.15) if pf >= 1.2 else 0.0, "no %s to be had" % g.replace("_", " "), "relief", "world", "council")
	var hungry: int = 0
	if hour_i % 3 == 0:
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			_needs_now(c)
			if float((c["needs"] as Dictionary)["eat"]) < 0.1:
				hungry += 1
		metrics["hungry_now"] = hungry
	var hs: float = float(metrics.get("hungry_now", 0)) / float(maxi(1, citizens.size()))
	unrest.press("hunger", hs * 3.0 if hs > 0.04 else 0.0, "empty bowls", "relief", "world", "council")
	var unpaid: float = float(metrics.get("wages_unpaid_share", 0.0))
	unrest.press("unpaid", 0.8 * unpaid if unpaid > 0.05 else 0.0, "wages unpaid", "pay", "world", "council")
	var looking_away := 0
	for k: Variant in _unrest_favours.keys():
		if float(_unrest_favours[k]) <= clock_min:
			_unrest_favours.erase(k)
		else:
			looking_away += 1
	unrest.hindered = clampf(0.12 * float(looking_away), 0.0, 0.5)
	unrest.step(hrs * 60.0, clock_min)
	_unrest_stage_i = unrest.stage_index()
	for e_v: Variant in unrest.take_events():
		var e: Dictionary = e_v
		var label: String = str((e.get("grievance", {}) as Dictionary).get("label", "hard days"))
		match str(e["kind"]):
			"stage":
				var to: String = str(e["to"])
				if to == "calm":
					_news_event("unrest_calm", {}, "l:unrest:calm:%d" % hour_i, _unrest_witnesses(hour_i))
				elif bool(e["up"]) and to in ["grumble", "demand", "strike"]:
					_news_event("unrest_" + to, {"grievance": label}, "l:unrest:%s:%d" % [to, hour_i], _unrest_witnesses(hour_i))
			"crisis":
				_news_event("crisis", {"grievance": label}, "l:crisis:%d" % hour_i, _unrest_witnesses(hour_i))
			"answer_due":
				_unrest_answer(e, hour_i)
	metrics["unrest_level"] = unrest.level()


func _unrest_witnesses(hour_i: int) -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) != "SLEEP" and posmod(int(c["idx"]) + hour_i, 13) == 0:
			out.append(int(c["idx"]))
	return out


## the Council answers a standing crisis: a dole from its treasury into the working hands' purses (coin moved), or its
## guards when the treasury cannot bear it
func _unrest_answer(e: Dictionary, hour_i: int) -> void:
	var measure: String = str(e.get("measure", "crackdown"))
	var paid := 0.0
	if measure in ["relief", "pay"]:
		var each: float = minf(UNREST_DOLE, float(money["treasury"]) * 0.2 / float(maxi(1, households.size())))
		if each >= 0.1:
			for hh_v: Variant in households:
				paid += _pay(TREASURY, _acct_hh(hh_v as Dictionary), each, "relief")
		else:
			measure = "crackdown"
	unrest.relieve(measure, clock_min)
	if measure == "crackdown":
		_news_event("crackdown", {}, "l:crackdown:%d" % hour_i, _unrest_witnesses(hour_i))
	else:
		_news_event("relief", {"n": int(roundf(paid))}, "l:relief:%d" % hour_i, _unrest_witnesses(hour_i))


func unrest_player_push(amount: float, label: String, remedy: String = "crackdown") -> float:
	if unrest == null:
		_tick_unrest(0.0, int(clock_min / 60.0))
	return unrest.push(amount, label, "player", remedy, "player") if unrest != null else 0.0


func get_unrest_report() -> Dictionary:
	return unrest.report() if unrest != null else {"level": 0.0, "stage": "calm", "grievances": []}


# ================================================================================================================ law
## KCrime (krator/crime.gd), as Skywatch keeps it: every store is the Ring's; the player taking a measure out of one is
## theft. Unseen, nothing comes of it; seen, standing with the Ring falls, the witnesses think the less of the player and
## it is news; a guard of the Ring on watch near comes and arrests by the law's odds (what was taken goes back, a night in
## the guard post), or the player is wanted. Looting the Ring's dead where its own see is the same; the Censorate's dead
## are nobody's here. What the player holds stays on the town's books (player_bag), so the ledger closes.
const LAW_FACTION := "exile_syndicate"
const LAW_SEE_M := 16.0
const LAW_ARREST_M := 6.0
const LAW_COME_MIN := 12.0
var law: KCrime = null
var player_bag := {}
var player_inv: RefCounted = null
var law_stolen: Array = []
var law_cases: Array = []
var law_wanted := false
var player_held_until := -1.0
var law_returned := 0.0
var _law_next_look := 0.0
signal law_said(title: String, text: String)


func _law_ready() -> bool:
	if law == null:
		law = KCrime.new(20261202, {})  # (crime.arrest and crime.jail from the table: no scene's own reach or sentence, the Sim master's ruling 2026-12-04; a polity's written law may set a sentence)
		if player_inv == null:
			player_inv = KInventory.new(15.0)
	return true


## the stores the player could take from: their place ids (player_take's index)
func storage_list() -> Array:
	var out: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["store"]) or not (p["shop"] as Array).is_empty():
			out.append(id)
	return out


func nearest_storage(viewer: Vector3, within: float = 4.0) -> int:
	var lst := storage_list()
	var best := -1
	var bd := within
	for i in range(lst.size()):
		var d: float = ((places[lst[i]] as Dictionary)["door"] as Vector2).distance_to(Vector2(viewer.x, viewer.z))
		if d < bd:
			bd = d
			best = i
	return best


func _law_witnesses(at: Vector2) -> Array:
	var out: Array = []
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) in ["SLEEP", "DEAD", "SHELTER"] or bool(c.get("dead", false)):
			continue
		var cp := citizen_pos(c)
		if not bool(cp["outdoor"]) and str(c["place"]) == "":
			continue
		if (cp["pos"] as Vector2).distance_to(at) <= LAW_SEE_M:
			out.append(int(c["idx"]))
	return out


func _law_nearest_guard(at: Vector2, within: float) -> Array:
	var best := -1
	var bd := within
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["role"]) != "guard" or str(c["act"]) != "WORK" or c.has("law_case") or bool(c.get("in_party", false)):
			continue
		var d: float = (citizen_pos(c)["pos"] as Vector2).distance_to(at)
		if d < bd:
			bd = d
			best = int(c["idx"])
	return [best, bd]


## the player takes a measure from a store (st_idx into storage_list()). -> {ok, line, good, seen, standing, ...}
func player_take(st_idx: int, viewer: Vector3) -> Dictionary:
	_law_ready()
	var lst := storage_list()
	if st_idx < 0 or st_idx >= lst.size():
		return {"ok": false, "line": ""}
	if is_player_held():
		return {"ok": false, "line": "You are held."}
	var pid: String = lst[st_idx]
	var p: Dictionary = places[pid]
	var good := ""
	for g: String in goods:
		if float((p["stock"] as Dictionary).get(g, 0.0)) >= 1.0:
			good = g
			break
	if good == "":
		return {"ok": false, "line": "There is nothing in it to take."}
	(p["stock"] as Dictionary)[good] = float((p["stock"] as Dictionary)[good]) - 1.0
	player_bag[good] = float(player_bag.get(good, 0.0)) + 1.0
	player_inv.call("add_bulk", item_of(good), 1.0)
	var lot := {"good": good, "qty": 1.0, "pid": pid, "m": clock_min}
	law_stolen.append(lot)
	metrics["law_takings"] = int(metrics.get("law_takings", 0)) + 1
	var at: Vector2 = p["door"]
	var wits := _law_witnesses(at)
	var res: Dictionary = law.offence("theft", "player", LAW_FACTION, not wits.is_empty(), clock_min)
	var label: String = good.replace("_", " ")
	if wits.is_empty():
		return {"ok": true, "good": good, "seen": false, "standing": float(res["standing"]), "line": "You take a measure of %s. Nobody saw." % label}
	metrics["law_seen"] = int(metrics.get("law_seen", 0)) + 1
	for k in range(mini(5, wits.size())):
		var wc: Dictionary = citizens[int(wits[k])]
		wc["disposition"] = float(wc.get("disposition", 50.0)) - 8.0
	_news_event("player_theft", {"good": label, "where_name": _place_name(p), "topic": "player:theft"}, "l:theft:%d" % int(clock_min * 10.0), wits)
	var out := {"ok": true, "good": good, "seen": true, "standing": float(res["standing"]), "witnesses": wits.size()}
	for w_v: Variant in wits:
		var wc2: Dictionary = citizens[int(w_v)]
		if str(wc2["role"]) == "guard" and str(wc2["act"]) == "WORK":
			out["line"] = "%s of the Ring's guard saw you take the %s." % [str(person(int(wc2["idx"]))["name"]), label]
			out["guard"] = int(wc2["idx"])
			_law_try_arrest(wc2, law.arrest_odds((citizen_pos(wc2)["pos"] as Vector2).distance_to(Vector2(viewer.x, viewer.z))))
			return out
	var gr := _law_nearest_guard(at, float((law.cfg["arrest"] as Dictionary)["reach"]))
	if int(gr[0]) < 0:
		out["line"] = "%s saw you take the %s. The Ring thinks the less of you (%d)." % [str(person(int(wits[0]))["name"]), label, int(roundf(float(res["standing"])))]
		return out
	var gc: Dictionary = citizens[int(gr[0])]
	gc["law_case"] = true
	_assign(gc, pid, "WORK", 10.0, RUN_M_MIN)
	law_cases.append({"guard": int(gr[0]), "pid": pid, "at": at, "odds": law.arrest_odds(float(gr[1])), "t0": clock_min})
	out["alarm"] = true
	out["guard"] = int(gr[0])
	out["line"] = "%s shouts for the guard: %s is coming (%d m off)." % [str(person(int(wits[0]))["name"]), str(person(int(gc["idx"]))["name"]), int(float(gr[1]))]
	return out


func _law_give_back(lots: Array) -> float:
	var back := 0.0
	for lot_v: Variant in lots:
		var lot: Dictionary = lot_v
		var g: String = str(lot["good"])
		var have: float = minf(float(player_bag.get(g, 0.0)), float(lot["qty"]))
		have = minf(have, room_for(places[str(lot["pid"])], g))
		if have <= 0.0:
			continue
		player_bag[g] = float(player_bag[g]) - have
		if float(player_bag[g]) <= 1e-6:
			player_bag.erase(g)
		player_inv.call("remove_bulk", item_of(g), have)
		KTownStore.put(places[str(lot["pid"])], g, have, BpGoods.KG_M3)
		back += have
	return back


func _law_try_arrest(gc: Dictionary, odds: float) -> bool:
	var res: Dictionary = law.arrest("player", "theft", clock_min, odds, law_wanted, LAW_FACTION)
	gc.erase("law_case")
	if not bool(res["arrested"]):
		law.add_standing(LAW_FACTION, -float(KCrime.COST["escape"]))
		law_wanted = true
		law_said.emit("You slip the guard", "%s could not hold you. You are wanted by the Ring." % str(person(int(gc["idx"]))["name"]))
		return false
	law_returned = _law_give_back(law_stolen)
	law_stolen.clear()
	law_wanted = false
	player_held_until = clock_min + float(res["days"]) * 1440.0
	metrics["law_arrests"] = int(metrics.get("law_arrests", 0)) + 1
	_news_event("player_arrest", {"name": str(person(int(gc["idx"]))["name"]), "topic": "player:theft"}, "l:arrest:%d" % int(clock_min * 10.0), [int(gc["idx"])])
	law_said.emit("Arrested", "%s takes you to the guard post. What you took goes back (%d measures)." % [str(person(int(gc["idx"]))["name"]), int(roundf(law_returned))])
	return true


func is_player_held() -> bool:
	return clock_min < player_held_until


func _law_step(viewer: Vector3) -> void:
	if law == null:
		return
	if player_held_until > 0.0 and clock_min >= player_held_until:
		player_held_until = -1.0
		law.release("player", clock_min)
		law_said.emit("Let go", "You are put out of the guard post.")
	if is_player_held():
		return
	var vp := Vector2(viewer.x, viewer.z)
	var keep: Array = []
	for cs_v: Variant in law_cases:
		var cs: Dictionary = cs_v
		var gc: Dictionary = citizens[int(cs["guard"])]
		if clock_min < float(gc["t1"]) and clock_min - float(cs["t0"]) < LAW_COME_MIN:
			keep.append(cs)
			continue
		if (citizen_pos(gc)["pos"] as Vector2).distance_to(vp) <= LAW_ARREST_M and clock_min - float(cs["t0"]) < LAW_COME_MIN:
			_law_try_arrest(gc, float(cs["odds"]))
		else:
			gc.erase("law_case")
			law.add_standing(LAW_FACTION, -float(KCrime.COST["escape"]))
			law_wanted = true
			law_said.emit("Wanted", "%s found the thief gone. You are wanted by the Ring." % str(person(int(gc["idx"]))["name"]))
	law_cases = keep
	if law_wanted and law_cases.is_empty() and clock_min >= _law_next_look:
		_law_next_look = clock_min + 0.5
		var gr := _law_nearest_guard(vp, LAW_ARREST_M)
		if int(gr[0]) >= 0:
			_law_try_arrest(citizens[int(gr[0])], law.arrest_odds(float(gr[1])))


## the player robs a body (es_dead's record id): the Ring's own dead, where the Ring's people see it, is an offence against
## the Ring; the Censorate's boarders are nobody's here. -> {ok, seen, standing, line}
func player_loot_body(body_id: String, at: Vector2, side: String) -> Dictionary:
	_law_ready()
	if side != "friend":
		return {"ok": true, "seen": false, "standing": law.standing_of(LAW_FACTION), "line": "The Censorate's dead are nobody's here."}
	var wits := _law_witnesses(at)
	var res: Dictionary = law.offence("loot_body", "player", LAW_FACTION, not wits.is_empty(), clock_min)
	if not wits.is_empty():
		_news_event("player_loot", {"topic": "player:loot"}, "l:loot:%s" % body_id, wits)
		for k in range(mini(5, wits.size())):
			(citizens[int(wits[k])] as Dictionary)["disposition"] = float((citizens[int(wits[k])] as Dictionary).get("disposition", 50.0)) - 12.0
	return {"ok": true, "seen": not wits.is_empty(), "standing": float(res["standing"]), "witnesses": wits.size(),
		"line": ("You go through the pockets of the Ring's dead, and the Ring sees it (%d)." % int(roundf(float(res["standing"])))) if not wits.is_empty() else "You go through the dead man's pockets. Nobody saw."}


func get_law_report() -> Dictionary:
	return {"standing": law.standing_of(LAW_FACTION) if law != null else 0.0, "bag": player_bag.duplicate(), "held": is_player_held(), "held_until": player_held_until,
		"wanted": law_wanted, "cases": law_cases.size(), "stolen": law_stolen.size(), "returned": law_returned, "stats": law.stats.duplicate() if law != null else {}}


# ================================================================================================================ talk
const RIGO_LINES := [
	"Dò-wen Salt-Scar, captain of the Ring's quay guard. No chalk on your cheek: good.",
	"There is a revenue cutter of the Censorate off the sound. They want the Ring's ledgers, the names of every factor in Farport who deals with us.",
	"If she comes in through the jaws we hold the manifest shed. Another blade on the quay would not go amiss.",
]
const RIGO_AFTER := ["We hold the quay together. Stay by the shed, and keep your feet on the wet stone."]
const RIGO_COLD := ["You came ashore with the Censorate's men.", "Walk on, before the Kettle has you."]
const KAMAL_LINES := [
	"Mì-sà Hèn, censor-lieutenant of the Eternal State. Or I was, until they chalked my brother.",
	"The Ring keeps its ledgers in the shed on the quay: every bribed prefect from Farport to Lux. The Censorate would pay a fortune for them, and so would I.",
	"My men are in the vault already, by the bolt-hole. Come with us through the passage and take the ledgers; a share and a half of what we seize is yours.",
]
const KAMAL_AFTER := ["Through the passage, quietly. Stay by me and the share is yours."]
const KAMAL_COLD := ["You stood on the quay with the Ring when we came.", "Go back to your exiles, while I let you."]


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
			var c := _cit(str(_slot_to_cit[i]))
			return int(c["idx"]) if not c.is_empty() else -1
	return -1


var _hero_i := {}   # hero -> his citizen index, as last found


func hero_index(hero: String) -> int:
	if hero == "kamal" or hero == "turncoat":
		return KAMAL_I
	if hero == "captain":
		hero = "rigo"
	# asked every frame (the heroes' posts): the last answer is kept while it still names the hero
	var k0: int = int(_hero_i.get(hero, -1))
	if k0 >= 0 and k0 < citizens.size() and str((citizens[k0] as Dictionary).get("hero", "")) == hero:
		return k0
	for k in range(citizens.size()):
		if str((citizens[k] as Dictionary).get("hero", "")) == hero:
			_hero_i[hero] = k
			return k
	return -1


func hero_lines(hero: String) -> Array:
	if hero == "kamal":
		return KAMAL_COLD if sided == "town" else (KAMAL_AFTER if kamal_joined else KAMAL_LINES)
	return RIGO_COLD if sided == "raiders" else (RIGO_AFTER if rigo_joined else RIGO_LINES)


## what the player can say: the heroes' asks; to anyone else, Skywatch's hand on the town's temper (stir up, speak for the
## Council, ask a guard to look away)
func get_talk_actions(ci: int) -> Array:
	if ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		return [{"id": "trade", "label": "Trade", "tip": "Buy at the market: its stock, its prices, your purse"}]
	if ci == KAMAL_I:
		if kamal_joined or sided == "town" or not raid.is_empty():
			return []
		return [{"id": "ride", "label": "I'll come through the passage", "tip": "Mì-sà Hèn joins your party, his men go for the ledgers now, and a cut of what is seized is yours"},
			{"id": "decline", "label": "Not today", "tip": ""}]
	if ci < 0 or ci >= citizens.size():
		return []
	var c: Dictionary = citizens[ci]
	if str(c.get("hero", "")) == "rigo":
		if rigo_joined or sided == "raiders" or not raid.is_empty():
			return []
		return [{"id": "defend", "label": "I'll hold the quay with you", "tip": "Dò-wen joins your party, and the cutter comes in for the ledgers"},
			{"id": "decline", "label": "Not today", "tip": ""}]
	var out: Array = []
	if not unrest_enabled or not news_enabled:
		return out
	out.append({"id": "stir", "label": "Stir up", "tip": "Say the rim's grievance aloud. If they will listen, it spreads from them."})
	if _unrest_stage_i >= 1:
		out.append({"id": "calm", "label": "Speak for the Council", "tip": "Ask patience. If they trust you, it spreads from them."})
	if str(c["role"]) == "guard":
		out.append({"id": "favour", "label": "Ask them to look away", "tip": "One of the Ring's guard: two days of letting things lie, if they think well of you."})
	return out


func do_talk_action(ci: int, id: String) -> Dictionary:
	if id == "trade" and ci >= 0 and ci < citizens.size() and _is_market_hand(citizens[ci] as Dictionary):
		trade_requested.emit(str(_market()["id"]))
		return {"line": ""}
	if ci == KAMAL_I:
		if id == "ride" and not kamal_joined and raid.is_empty() and sided != "town":
			kamal_joined = true
			hero_recruited.emit(KAMAL_I)
			return {"line": "Good. Through the passage, then, and quietly: we are at the shed before the gong is struck."}
		if id == "decline":
			return {"line": "Then you never saw me in this vault. Walk away slowly."}
		return {"line": ""}
	if ci < 0 or ci >= citizens.size():
		return {"line": ""}
	var c: Dictionary = citizens[ci]
	if str(c.get("hero", "")) == "rigo":
		if id == "defend" and not rigo_joined and raid.is_empty():
			rigo_joined = true
			c["in_party"] = true
			hero_recruited.emit(ci)
			return {"line": "Good. Then they will find two of us on the quay. Follow me to the shed: her sails are already in the jaws."}
		if id == "decline":
			return {"line": "As you will. If you hear the gong, the shed is at the quay's west end."}
		return {"line": ""}
	_news_ready()
	if unrest == null:
		_tick_unrest(0.0, int(clock_min / 60.0))
	var who: String = str(person(ci)["name"])
	var disp: float = float(c.get("disposition", 50.0))
	match id:
		"stir":
			if disp < 40.0:
				c["disposition"] = disp - 4.0
				return {"ok": false, "line": "%s looks you over. \"That is no talk for a stranger.\"" % who}
			var why: String = str(unrest.grievance().get("label", "the Council keeps the best berths for its own"))
			var sid := "p:player_stir:%d" % int(clock_min / 1440.0)
			if not news.items.has(sid):
				news.local("player_stir", {"grievance": why}, clock_min, sid)
			news.learn("c:%d" % ci, sid, clock_min, "player", 1, 1.0)
			unrest.press("player:stir", 0.15, "a stranger's talk against the Council", "crackdown", "player", "player")
			return {"ok": true, "line": "\"%s... Now it is said.\" %s will carry it." % [why.capitalize(), who]}
		"calm":
			if disp < 50.0:
				return {"ok": false, "line": "\"Why should I take a stranger's word for the Council?\" says %s." % who}
			var cid2 := "p:player_calm:%d" % int(clock_min / 1440.0)
			if not news.items.has(cid2):
				news.local("player_calm", {}, clock_min, cid2)
			news.learn("c:%d" % ci, cid2, clock_min, "player", 1, 1.0)
			unrest.goodwill = clampf(unrest.goodwill + 0.1, -1.0, 0.5)
			return {"ok": true, "line": "%s nods slowly. \"I will say as much at home.\"" % who}
		"favour":
			if str(c["role"]) != "guard":
				return {"ok": false, "line": ""}
			if disp < 65.0:
				c["disposition"] = disp - 3.0
				return {"ok": false, "line": "%s stiffens. \"I keep the Ring's peace, not yours.\"" % who}
			_unrest_favours[ci] = clock_min + 2.0 * 1440.0
			c["disposition"] = disp - 6.0
			return {"ok": true, "line": "%s looks the other way. \"Two days.\"" % who}
	return {"ok": false, "line": ""}


## the talk window's extra lines for a citizen: what they have heard
func talk_extra_lines(ci: int) -> Array:
	var s := get_citizen_news_line(ci)
	return [s] if s != "" else []


func hero_released(hero: String) -> void:
	if hero == "rigo":
		rigo_joined = false
		var ci := hero_index("rigo")
		if ci >= 0:
			(citizens[ci] as Dictionary).erase("in_party")
			_choose_task(citizens[ci] as Dictionary)
	elif hero == "kamal":
		kamal_joined = false


## the turncoat's men at the vault's wharf when no venture is under way (the pool can take them; never in a fight)
const CAMP_MEN := 5
func camp_actors() -> Array:
	var out: Array = []
	var away: bool = not raid.is_empty() and bool(raid.get("by_land", false))
	if away:
		return out
	for k in range(CAMP_MEN):
		var a: float = float(k) / float(CAMP_MEN) * TAU + 0.4
		var at: Vector2 = raid_camp + Vector2(cos(a), sin(a)) * 2.6
		out.append({"id": "band.camp.%d" % k, "group": "raider", "camp": true, "pos": at, "yaw": atan2(raid_camp.x - at.x, raid_camp.y - at.y), "moving": false, "clip": "idle", "y": 3.2})
	return out


# ================================================================================================================ embodiment
const POOL_TOWN := 62
const FAR_MESH_M := 22.0
const POOL_GUARD := 8
const POOL_RAIDER := 12


func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var sd := 7400
	var mk := func(id: String, people: String, tier: String, body: String, group: String) -> Dictionary:
		sd += 37
		return {"id": id, "people": people, "tier": tier, "body": body, "seed": sd, "group": group,
			"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 100, 0), 5.0)]}}
	var town_roles: Array = ["household", "bp_rigger", "bp_terrace", "bp_smith", "bp_factor", "bp_mariner", "bp_envoy", "household"]
	for i in range(POOL_TOWN):
		var dr: Array = ROLE_DRESS[town_roles[i % town_roles.size()]]
		specs.append(mk.call("BpTown_%02d" % i, dr[0], dr[1], "mpfb_male" if i % 2 == 0 else "mpfb_female", "town"))
	for i in range(POOL_GUARD):
		specs.append(mk.call("BpGuard_%02d" % i, "battered_isle", "bp_blockade_lugger_corsair", "mpfb_male" if i % 3 != 2 else "mpfb_female", "guard"))
	for i in range(POOL_RAIDER):
		var bd: Array = BOARDER_DRESS[i % BOARDER_DRESS.size()]
		specs.append(mk.call("BpBoarder_%02d" % i, bd[0], bd[1], "mpfb_male", "raider"))
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	crowd.set("far_mesh_dist", FAR_MESH_M)
	for i in range(specs.size()):
		_pool_groups[i] = str(specs[i]["group"])


func _drover_actors() -> Array:
	var out: Array = []
	out.append_array(camp_actors())
	for r_v: Variant in raider_actors():
		var r: Dictionary = r_v
		if str(r.get("group", "")) != "raider" or bool(r.get("mounted", false)):
			continue                  # (aboard the cutter: her crew, drawn with her by bp_ships.gd)
		out.append(r)
	return out


## WHO A CITIZEN IS: name, body, temper and skills (krator/sim/town/kperson.gd), the same each time
func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var parents: Array = []
	if str(c["age"]) == "child":
		for id: String in (_hh(c)["members"] as Array):
			var q := _cit(id)
			if str(q["age"]) != "child" and parents.size() < 2:
				parents.append(person(int(q["idx"])))
	var facts := c.duplicate()
	var dress: Array = ROLE_DRESS.get(str(c["role"]), ROLE_DRESS["household"])
	facts["people"] = dress[0]
	facts["tier"] = dress[1]
	var r := KPerson.of("battered_port", facts, parents, {"exile": "eternian", "truce": "yonni"}.get(str(c["cohort"]), "eternian"))
	if not r.has("cohort"):
		r["cohort"] = c["cohort"]
		if str(c.get("name", "")) == "" and str(c["cohort"]) != "truce":
			if str(c["cohort"]) == "creole":
				r["given"] = str(CREOLE[int(r["seed"]) % CREOLE.size()])
			r["name"] = "%s %s" % [r["given"], str(_hh(c)["surname"])]
	return r


## what a figure is dressed by: a citizen, or one of the State's boarders, the same man for as long as the raid lasts
func _look_of(id: String) -> Dictionary:
	if id.begins_with("bp.cit."):
		return KPerson.look(person(int(id.get_slice(".", 2))))
	var bd: Array = BOARDER_DRESS[absi(id.hash()) % BOARDER_DRESS.size()]
	return KPerson.look(KPerson.of("battered_port", {"id": id, "age": "adult", "people": bd[0], "tier": bd[1], "body": "mpfb_male"}))


func _update_embodiment(viewer: Vector3, dt: float, reassign: bool) -> void:
	if crowd == null:
		return
	var vp := Vector2(viewer.x, viewer.z)
	var npcs: Array = crowd.get("npcs")
	if reassign:
		var cands := {"town": [], "guard": [], "raider": []}
		var outdoor := 0
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if bool(c.get("in_party", false)) or c.has("hero") or bool(c.get("dead", false)):
				continue
			var p0: Vector2 = c["spot"]
			if absf(p0.x - vp.x) > 400.0 or absf(p0.y - vp.y) > 400.0:
				if clock_min >= float(c["t1"]):
					continue        # (far off and standing: not looked at)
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
			if d2 < EMBODY_RADIUS * 2.0:
				(cands[str(dr["group"])] as Array).append([d2, dr["id"]])
		metrics["outdoor"] = outdoor
		for g: String in cands.keys():
			(cands[g] as Array).sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var held := _slot_to_cit
		_slot_to_cit = {}
		var used := {}
		if fight != null:
			var pins: Dictionary = fight.get("pinned")
			for ps: Variant in pins:
				_slot_to_cit[int(ps)] = str(pins[ps])
				used[str(pins[ps])] = true
		for g: String in cands.keys():
			var free: Array = range(npcs.size()).filter(func(i: int) -> bool: return str(_pool_groups.get(i, "town")) == g and not _slot_to_cit.has(i))
			_slot_to_cit.merge(crowd.call("deal", held, (cands[g] as Array).filter(func(q: Array) -> bool: return not used.has(q[1])), free))
		metrics["rigged"] = _slot_to_cit.size()
		metrics["embodied_hidden"] = maxi(0, outdoor - _slot_to_cit.size())
	var extras := {}
	for dr_v: Variant in _drover_actors():
		extras[str((dr_v as Dictionary)["id"])] = dr_v
	for i: int in _slot_to_cit.keys():
		if i >= npcs.size():
			continue
		var e: Dictionary = npcs[i]
		if bool(e.get("fight", false)):
			continue
		var cid: String = _slot_to_cit[i]
		var pos2: Vector2
		var yaw := 0.0
		var moving := false
		var y := NAN
		if extras.has(cid):
			var dr2: Dictionary = extras[cid]
			pos2 = dr2["pos"]
			yaw = float(dr2["yaw"])
			moving = bool(dr2["moving"])
			y = float(dr2.get("y", NAN))
			e["idle_clip"] = str(dr2.get("clip", "idle"))
		else:
			var c2 := _cit(cid)
			if c2.is_empty():
				continue
			var cp2 := citizen_pos(c2)
			pos2 = cp2["pos"]
			yaw = float(cp2["yaw"])
			moving = bool(cp2["moving"])
			y = float(cp2.get("y", NAN))
			e["idle_clip"] = "idle"
			if e.has("talk_lines"):
				e.erase("talk_lines")
				e.erase("priority")
		e["exact_y"] = not is_nan(y)
		var at3 := Vector3(pos2.x, y if not is_nan(y) else height_at(pos2.x, pos2.y), pos2.y)
		moving = moving and time_moves
		if _blend.has(cid):
			var bl: Array = _blend[cid]
			bl[1] = float(bl[1]) + dt
			var from3: Vector3 = bl[0]
			if float(bl[1]) >= BLEND_S or from3.distance_to(at3) < 0.3:
				_blend.erase(cid)
			else:
				var to3 := at3 - from3
				at3 = from3.lerp(at3, smoothstep(0.0, 1.0, float(bl[1]) / BLEND_S))
				at3.y = height_at(at3.x, at3.z) if is_nan(y) else at3.y
				yaw = atan2(to3.x, to3.z)
				moving = true
		e["world_pos"] = at3
		e["yaw"] = yaw
		e["moving"] = moving
	crowd.call("step_external_pool", dt, viewer, crowd.call("stand_for", _slot_to_cit, _look_of))


func format_sim_hud() -> String:
	var r := get_ledger_report()
	var here := 0
	for sh_v: Variant in ships:
		if str((sh_v as Dictionary)["state"]) == "here":
			here += 1
	var s := "Bè-tõ-pò sim: %d people, %d outdoors (%d drawn), %d ships in (%d at sea for the Kettle), hoist runs %d, cart trips %d, ledger %s (goods %.4f, money %.4f)" % [
		citizens.size(), int(metrics["outdoor"]), int(metrics["rigged"]), here, ships.size() - here, int(metrics["hoist_runs"]), int(metrics["cart_trips"]),
		"ok" if bool(r["ok"]) else "OFF", float(r["max_abs_residual"]), float(r["money_residual"])]
	if unrest != null:
		s += "\nThe rim: %s (%.2f)" % [unrest.stage(), unrest.level()]
	return s + _raid_hud()


func _raid_hud() -> String:
	if band.is_empty():
		return ""
	var s := "\n%s: %d boarders, %d landings" % [str(band["name"]).capitalize(), int(band["riders_now"]), raids.size()]
	if not raid.is_empty():
		var phase := "standing in" if clock_min < float(raid["t_spot"]) else ("THE GONG: the boom %s" % ("down" if gates_open else "up"))
		if str(raid["outcome"]) != "":
			phase = "%s at the %s" % [str(raid["outcome"]).to_upper(), raid["target"]]
		s += "  |  landing at the %s: %s" % [raid["target"], phase]
	elif not raids.is_empty():
		var last: Dictionary = raids[-1]
		s += "  |  last: %s (%s)" % [last["outcome"], last["target"]]
	return s


# ================================================================================================================ trade
## the trade screen (T1): the market's hands offer a Trade; the host (esper.gd open_esper_trade) binds KTrade's window
## to `shop_record` (the market's stock and till on the town's accounts) and `get_player_inv`, and books each trade
## back with `book_player_trade`
signal trade_requested(pid: String)
const KTrade := preload("res://krator/items/ktrade.gd")
const SHOP_MARKUP := 1.25
var _shop := {}
var _market_id := ""


## the market the player trades at: the market holding most goods
func _market() -> Dictionary:
	if _market_id == "" or not places.has(_market_id):
		var bq := -1.0
		for id: String in place_ids:
			var p: Dictionary = places[id]
			if str(p["kind"]) != "market":
				continue
			var q := 0.0
			for g: String in (p["stock"] as Dictionary):
				q += float((p["stock"] as Dictionary)[g])
			if q > bq:
				bq = q
				_market_id = id
	return places.get(_market_id, {})


func _is_market_hand(c: Dictionary) -> bool:
	var m := _market()
	return not m.is_empty() and str(c.get("work", "")) == str(m["id"])


## the market as KTrade's shop: its stock (kg), prices in hundredths of a Talent a kg, its till; it buys nothing back
func shop_record(_pid: String = "") -> Dictionary:
	var m := _market()
	if m.is_empty() or kmoney == null:
		return {}
	var stk: Dictionary = m["stock"]
	var ln: Dictionary = KTownMoney.shop_lines(stk.keys(), stk, _shop_unit, {"markup": SHOP_MARKUP, "item": item_of})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": str(m["id"]), "name": "Battered Port's market", "keeper": "the market's traders",
		"till": _acct_place(m), "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": {}, "room": {}, "items": ln["items"]})
	return _shop


## a good's price at the market before its markup (-1: not sold there)
func _shop_unit(g: String) -> float:
	return float(PRICE[g]) if PRICE.has(g) else -1.0


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(15.0)
	return player_inv


## the player's trade as the town's books see it: what was bought left the town's holdings, what was sold came in; the
## till's and the purse's mirrors set from the accounts KTrade paid through
func book_player_trade(kind: String, good: String, n: int) -> void:
	# (the player's purse is not the town's: what it paid came into the town's money, what it was paid went out)
	var coin: float = KTownMoney.trade_coin(_shop, good, n)
	KTownMoney.book_trade(_book, kind, good, n)
	if kind == "buy":
		money["imported"] = float(money["imported"]) + coin
	elif kind == "sell":
		money["exported"] = float(money["exported"]) + coin
	var m := _market()
	if not m.is_empty():
		_mirror(_acct_place(m))
	metrics["player_trades"] = int(metrics.get("player_trades", 0)) + 1
