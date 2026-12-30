extends Node3D
## Loj Twenny's life, Godot-native (godot/loj_twenny/PLAN.md): the hold's people on its turns, their goods in drawn
## containers, its carriers and its money on one clock, on Skywatch's rules (.claude/skills/sim-integration; the audit
## tests/loj_twenny_sim_audit_test.gd), with the page's own features kept (settlements/loj-twenny/src/40-lt-sim.js):
##
##   THE TURNS     every worker on one of three turns (A works 6-14, B 14-22, C 22-6); the loj's bell rings at each. A
##                 berth sleeps three, one a turn (hot-bunked: N 21-5 turn A, the children, the elders and the keepers; D
##                 5-13 turn B; E 13-21 turn C), so the census is what the drawn beds hold.
##   THE WALKS     at the one town pace under KGamePace's 1x (TOWN_WALK_MPS, 1.43 m/s: 4.29 m a game minute). A worker leaves home an
##                 hour before the turn with a pail (a meal from the pantry, eaten at the works), and the bedsmen and
##                 miners live on the west siding over the works deck, the Line's crews on the east.
##   THE GOODS     kg with densities (lt_goods.gd), held in the containers the page furnished (a home's mash bin, water
##                 butt, plate shelves, footlocker) and the Tungang store pieces laid at the stand-in places (the stores,
##                 the stop, the island market, the Fixers' shop, the vein, the shaft's foot). The dark beds grow the mash,
##                 the vein gives ore, the cistern water; the fanmen burn wax at the fans, the Fixers spend plate at their
##                 shop; the ice keeps the stores' mash and melts. Haulers push trolleys (250 kg, 0.6 m3) between them; a
##                 household's errand-runner buys at the island market, draws water at the cistern and stows it at home.
##   THE CARRIERS  the segment's train from the G2 gap station (grain, wax, plate in; ore and mash out) and the Travellers
##                 down the great shaft (the Fellgangs' ice), each bounded in kg and m3.
##   THE MONEY     KMoney accounts in chits (the Union's scrip): the loj's chest, the market's till, the households'
##                 purses, the Line's and the Travellers' accounts, the player's purse; the trade screen at the market.
##   THE RULES     KTownBooks, KTownGovern (the beds, the vein and the cistern made to need), KTownSpoil (the mash rots,
##                 the ice keeps it); KTownNeeds (five meters and drink, with traits), KTownUnrest (grumbling, demands,
##                 strikes, a steward by show of hands), KTownMeetings (the loj meeting, the Big Meeting); the blight.

const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownUnrest := preload("res://krator/sim/town/ktown_unrest.gd")
const KTownMeetings := preload("res://krator/sim/town/ktown_meetings.gd")
const KTownCrisis := preload("res://krator/sim/town/ktown_crisis.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")
const KTownRegistry := preload("res://krator/sim/town/ktown_registry.gd")
const KTownLines := preload("res://krator/sim/town/ktown_lines.gd")
const KSeats := preload("res://krator/kseats.gd")
const LtGoods := preload("res://loj_twenny/lt_goods.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KPerson := preload("res://krator/sim/town/kperson.gd")

static var WALK_MPS: float = KGamePace.TOWN_WALK_MPS   # a figure's walk in world seconds: the one town pace (RECONCILE step 2)
const SLICE_MIN := 1.0
const GOODS := ["fungus", "grain", "water", "wax", "ore", "plate", "ice"]
const CURRENCY := "chit"
const CHEST := "chest:loj20"
const TILL := "till:lt.market"
const LINE := "line:g2"
const KRADZ := "road:kradz"
## a meal (kg): two of mash to one of grain by the bowl, and a drink of water with it
const MEAL := {"fungus": 0.30, "grain": 0.10, "water": 0.40}
const MEALS_DAY := 3.0
## a missed meal is eaten at home before a rest or a sleep once seven hours have gone since the last (or the last try): a
## "fed_time" meal policy (KTownNeeds), the hold's own gate in the chain (the timetable's EAT blocks feed it otherwise).
## Its hungry_min is strictly past seven hours, as the hold's gate was
const MISSED_MEAL := {"fed_key": "last_meal", "try_key": "meal_try", "hungry_min": 420.001, "fed_day_min": 420.001, "retry_min": 420.001}
const CART_KG := 250.0                      # a hand trolley's bed (tg_trolley)
const CART_M3 := 0.6
## chits a kg the loj pays and is paid; the market sells at MARKUP
const PRICE := {"fungus": 0.6, "grain": 1.0, "water": 0.0, "wax": 3.0, "ore": 0.5, "plate": 4.0, "ice": 0.5}
const MARKUP := 1.2
const SHOP_BUYS := {"fungus": 0.7, "grain": 0.7}
## THE REGISTRY (krator/sim/registry.json, KTownRegistry, KTownLines; RECONCILE.md "Loj Twenny on the registry"): a works
## kind's lines as [recipe, posts, station kind, power], under the hold's own names for the goods. The vein's ore is copper
## with rare earths in it (settlements/loj-twenny/PLAN.md), cut with picks; the beds' mushroom is the hold's mash
const POLITY := "tungang"
const LINES := {"beds": [["fungus_bed", 4, "fungus_bed", "hand"]], "vein": [["copper_ore", 8, "mine_face", "hand"]]}
const NAMES := {"fungal": "fungus", "copper-ore": "ore"}
## water is drawn, not made: the registry has no recipe for it (it is in its `gathered` list), so its rate at the cistern's
## tap is the hold's own (kg a worker-hour)
const WATER_HR := 15.0
const WAX_HR := 0.4                         # the lamps' wax the fans' man burns an hour
const PLATE_HR := 0.08                      # the plate a Fixer at the bench spends an hour
const ICE_MELT_DAY := 4.0
const SPOIL := {"fungus": 0.06}
const KEEP := {"by": "ice", "goods": ["fungus"], "share": 0.6, "per": 3.0}
const GOVERN := {"cover": 3.0, "least": {"fungus": 150.0, "ore": 150.0, "water": 150.0}, "minBy": {"ore": 0.1}}
## the train: 18 km at 15 m/s each way (LINE_RUN 431 world minutes on the page at its 3 s a minute: 517 game minutes at
## the drawn pace), its dwells; first in at 11:30 on day 0
const TRAIN := {"first": 690.0, "dwell": 120.0, "cycle": 1250.0, "cap_kg": 12000.0, "cap_m3": 40.0}
const TRAIN_WANTS := {"grain": 4.0, "wax": 4.0, "plate": 4.0}       # days of use the gap station sends up to
const G2_STOCK := {"grain": 900.0, "wax": 400.0, "plate": 200.0}
## what the gap station eats of the hold's mash a day (the JS: G2.eats 120 servings against the hold's 332, a share of 0.36):
## the governor counts it as the trade's demand, so the beds run for it
## and its standing order for ore: the train takes no more, so the vein cuts to the order (with no bound every kilo sent read
## as demand, and the vein ran up until ore filled the bins). A tonne a day, most of what the three turns cut at the registry's
## rate (the owner, 2026-12-27: "Bigger ore order"; the page's 48 lots are 275 kg, a fifth of their hours)
const G2_EATS := {"fungus": 55.0, "ore": 1000.0}
## the ore the hold means to have cut and waiting: a train's load (870 kg) and a third, not three days of the order
const STOCK_POLICY := {"ore": {"target": 1200.0}}
## the Line's purse, made up from the Union's stores down the bore each time the train comes in (off the map, as a ship's)
const LINE_PURSE := 4000.0
const KRADZ_RUN := {"hour": 10.0, "dwell": 60.0, "cap_kg": 60.0, "cap_m3": 0.2, "target": 40.0}
## the turns, their starts; the roles, their counts, turns, homes' sidings and works
const TURNS := {"A": 6.0, "B": 14.0, "C": 22.0}
const SLOT_OF_TURN := {"A": "N", "B": "D", "C": "E"}
const ROLES := [
	{"id": "bedsman", "n": 36, "ways": ["lt.n3"], "work": ["lt.beds-a", "lt.beds-b", "lt.beds-c"], "tier": "crew", "labour": 0.7, "cls": "beds"},
	{"id": "miner", "n": 24, "ways": ["lt.n3"], "work": ["lt.vein"], "tier": "crew", "labour": 1.0, "cls": "vein", "rate": {"eat": 1.1}},
	{"id": "fixer", "n": 12, "ways": ["lt.n1", "lt.n2"], "work": ["lt.shop"], "tier": "fixer", "labour": 0.6, "cls": "fixers"},
	{"id": "fanman", "n": 6, "ways": ["lt.n2", "lt.n1"], "work": ["lt.fan-house", "lt.cistern"], "tier": "crew", "labour": 0.6, "cls": "loj"},
	{"id": "watch", "n": 12, "ways": ["lt.n1", "lt.n2"], "work": ["lt.doors", "lt.night-mouth"], "tier": "crew", "labour": 0.4, "cls": "loj"},
	{"id": "stoord", "n": 3, "ways": ["lt.n1", "lt.n2"], "work": ["lt.signal-box"], "tier": "steward", "labour": 0.1, "cls": "loj"},
	{"id": "trader", "n": 8, "ways": ["lt.n1", "lt.n2"], "work": ["lt.market"], "tier": "crew", "labour": 0.2, "cls": "loj"},
	{"id": "hauler", "n": 9, "ways": ["lt.n2", "lt.n1"], "work": ["lt.stores"], "tier": "crew", "labour": 0.8, "cls": "loj"},
]
const KEEPERS := 2
## the JS hold's census (40-lt-sim.js: forty children, the elders filling it to 166); the children sleep on the mats laid
## on their family's floor (lt_hold.gd _lay_mats) when the berths' night slots are taken
const CHILDREN := 40
const ELDERS := 14
## the page's need meters (LTS.NEEDS) with drink, and a meal that meets the eat and drink meters. Kept the hold's own:
## KGamePace.ACT_MIN says how long an everyday act takes, not what it does to a meter, and these pressure meters (0 met
## .. 100) are filled by the hour an act lasts (`fill`) and rise by the hold's rates and traits; no shared table carries
## them yet (Skywatch keeps its own `NEED_FILL` for the same reason)
const NEEDS := {
	"list": ["eat", "drink", "sleep", "company", "wash", "voice"],
	"rate": {"eat": 4.5, "drink": 3.6, "sleep": 4.2, "company": 2.0, "wash": 1.2, "voice": 0.3},
	"fill": {"SLEEP": {"sleep": 14.0, "eat": 1.0}, "REST": {"sleep": 6.0, "company": 2.0, "wash": 2.0}, "EAT": {"company": 2.0},
		"PAIL": {"company": 2.0}, "SOCIALIZE": {"company": 24.0}, "PLAY": {"company": 20.0}, "BATHE": {"wash": 40.0, "company": 6.0, "sleep": 2.0},
		"MEET": {"voice": 30.0, "company": 10.0}, "BUY": {"company": 4.0}, "MOURN": {"company": 3.0}, "FETCH": {"company": 2.0}},
	"work": {"eat": 1.5, "sleep": 0.6},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 1.0, "wash": 0.7, "voice": 1.0},
	"traits": {"talker": {"company": 1.33}, "quiet": {"company": 0.67}, "hungry": {"eat": 1.15}, "lean": {"eat": 0.85},
		"hands": {"voice": 1.33}, "meek": {"voice": 0.67}},
	"meal": {"full": {"eat": 100.0, "drink": 100.0}, "single": {"eat": 70.0, "drink": 100.0}, "drink": {"drink": 100.0}},
	"init": {"eat": [10.0, 35.0], "drink": [10.0, 30.0], "sleep": [0.0, 20.0], "company": [10.0, 40.0], "wash": [10.0, 40.0], "voice": [0.0, 25.0]},
}
const UNREST := {"smooth": 5.0, "hyst": 5.0, "stages": {"grumble": 50.0, "demand": 40.0, "strike": 30.0, "treason": 20.0},
	"demand": {"goods": 2, "days": 5.0, "every": 5, "grant": 0.4, "granted": {"n": -10.0, "days": 10.0}, "refused": {"n": 5.0, "days": 10.0}},
	"strike": {"after": 5, "share": 0.5, "days": 1}}
const MEETINGS := [{"id": "big", "name": "the Big Meeting", "day": 1, "every": 365, "hour": 18, "hours": 2, "cheer": 8.0, "days": 6.0},
	{"id": "loj", "name": "the loj meeting", "day": 4, "every": 7, "hour": 18, "hours": 2}]
const SEAT_FOR := {"EAT": "eat", "PAIL": "eat", "REST": "relax", "MEET": "sit", "SOCIALIZE": "social"}
const HAND_ACTS := ["FETCH", "DELIVER", "BUY", "WATER", "STOW", "TAKE", "PARK"]
const WORK_PIECES := {"beds": ["fungus_trays"], "vein": ["ore_bins", "pick_rack"], "shop": ["fixers_bench"], "fans": ["fan_frame", "wax_vat"],
	"cistern": ["cistern_tap", "water_butt"], "office": ["lever_frame", "steward_desk"], "post": ["door_winch", "bench", "click_ribs"],
	"market": ["platform_stall"], "last": ["seal_plate"], "bath": ["wash_trough"], "hall": ["meeting_bench"]}
const POOL_N := 40
const EMBODY_RADIUS := 70.0
const EMBODY_EVERY := 0.45

var hold: RefCounted = null
var H: Dictionary = {}
var crowd: Node3D = null
var walk_m_min := 4.29
var trolley_m_min := 4.29       # a haulier pushing its trolley (KGamePace.TOWN_TROLLEY_MPS, step 7c: a hand trolley at the walk)
var clock_min := 0.0
var seed := 20261120

var walk = KTownWalk.new(8.0)   # the hold's ways (KTownWalk): its galleries, stairs, bridges and sidings, keyed by nav id

var places := {}
var place_ids: Array = []
var places_reg = KTownPlaces.new(places, place_ids)
var households: Array = []
var citizens: Array = []
var caravans: Array = []
var carts: Array = []           # the trolleys: KTownCarry carrier records ("trolley")
var book := KTownCarry.book()   # the order book (KTownCarry): the loads the trolleys move, one want each
## the book's wants, read-only (the audits read `jobs`)
var jobs: Array:
	get:
		return KTownCarry.wants(book)
var _task_chain := {}
var ledger := {}
var short := {}                # good -> kg wanted and not had, since the last midnight
var _short_day := {}
var metrics := {"allowances": 0, "allowance_chits": 0.0, "gate_refused": [], "line_diag": {}, "batches": {}, "population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "pails": 0,
	"caravan_trades": 0, "carried_loads": 0, "carried_kg": 0.0, "porter_trips": 0, "hungry": 0, "walk_min": 0.0, "person_min": 0.0,
	"store_pieces_assumed": [], "player_trades": 0, "bells": 0, "undelivered_kg": 0.0, "wage": 0.0}
var kmoney: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var needs: RefCounted = null
var unrest: RefCounted = null
var meetings: RefCounted = null
var seats: RefCounted = null
var player_inv: RefCounted = null
var _shop := {}
var stewards: Array = []
var _reg: RefCounted = null     # the shared registry (KTownRegistry)
var lamps_lit := true           # the fans' man had wax for the hold's lamps the last hour he burned it
var strikes := {}              # cls -> {until, share}
var crisis: RefCounted = null
var turns_rung: Array = []
var events: Array = []
var _last_hour_bucket := -1
var _last_day_bucket := -1
var _spoil_due := false
var _used_now := false
var _mps := 0.4
var time_moves := true
var _acc_embody := 0.0
var _slot_to_cit := {}
var _pool_groups := {}
var _cit_by_id := {}
var _grown := {}               # home -> the grown-ups housed there (the census)


# ================================================================================================================ setup
func setup_simulation(p_hold: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	hold = p_hold
	H = hold.get("hold")
	crowd = p_crowd
	walk_m_min = WALK_MPS / KGamePace.game_min_per_s()
	trolley_m_min = KGamePace.TOWN_TROLLEY_MPS / KGamePace.game_min_per_s()
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_build_nav()
	_register_places()
	_lay_containers()
	_make_seats()
	_open_accounts()
	needs = KTownNeeds.new(NEEDS)
	_populate()
	unrest = KTownUnrest.new(UNREST, Callable(self, "_elect_steward"))
	meetings = KTownMeetings.new(MEETINGS, 120.0)
	crisis = KTownCrisis.new()
	_seed_stocks()
	_make_carriers()
	reset_ledger()
	_build_task_chain()
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	for c_v: Variant in citizens:
		_choose_task(c_v)
		_arrive_now(c_v)
	_configure_pool()


func _h(a: int, b: int, c: int = 0) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


# ================================================================================================================ nav
func _build_nav() -> void:
	var N: Dictionary = H["nav"]
	for n_v: Variant in (N["nodes"] as Array):
		var n: Dictionary = n_v
		walk.add(Vector3(float(n["x"]), float(n["y"]), float(n["z"])), "", str(n["id"]))
	for e_v: Variant in (N["edges"] as Array):
		var e: Dictionary = e_v
		walk.link(walk.id(str(e["a"])), walk.id(str(e["b"])))


## the nodes from a to b over the hold's ways (KTownWalk); [a, b] when no way joins them (a failure counted)
func route(a: int, b: int) -> PackedInt32Array:
	var ids: PackedInt32Array = walk.route_ids(a, b)
	metrics["route_failures"] = int(walk.metrics["route_fail"])
	return ids if not ids.is_empty() else PackedInt32Array([a, b])


## game minutes from one place's door to another's (with a few minutes in and out of the rooms)
func walk_min(from_id: String, to_id: String) -> float:
	if from_id == to_id or not places.has(from_id) or not places.has(to_id):
		return 0.0
	var pa: Dictionary = places[from_id]
	var pb: Dictionary = places[to_id]
	var m: float = walk.pair_m(from_id, to_id, pa["door3"], pb["door3"], int(pa["node"]), int(pb["node"]))
	metrics["route_failures"] = int(walk.metrics["route_fail"])
	return m / walk_m_min + 3.0


# ================================================================================================================ places
const KINDS := {"tg-set": "home", "tg-cut": "home", "tg-loj-hall": "hall", "tg-signal-box": "office", "tg-dark-beds": "beds",
	"tg-cistern": "cistern", "tg-bath": "bath", "tg-fan-house": "fans", "tg-doors": "post", "tg-night-mouth": "post", "tg-last-stop": "last"}
const EXTRA := [["lt.market", "market", "lt.pi@350", "the island market"], ["lt.stores", "stores", "lt.pe@520", "the hold's stores"],
	["lt.stop", "stop", "lt.pe@500", "the train's stop"], ["lt.shop", "shop", "lt.pe@330", "the Fixers' shop"],
	["lt.vein", "vein", "lt.s1:end", "the vein working"], ["lt.shaftfoot", "shaft", "lt.pw@540", "the great shaft's foot"]]
## the stand-in places' standing ground: [x0, x1, z0, z1] on their platform (clear of the laid pieces and the stair)
const GROUND := {"lt.market": [-2.0, 2.0, 337.0, 356.0], "lt.stores": [18.8, 20.6, 503.0, 518.0], "lt.stop": [18.8, 20.6, 483.0, 497.0],
	"lt.shop": [19.4, 20.8, 322.0, 338.0], "lt.vein": [-97.6, -90.6, 560.3, 561.4], "lt.shaftfoot": [-27.9, -26.4, 533.0, 547.0]}


func _add_place(id: String, kind: String, node_id: String, name: String, outdoor: bool) -> Dictionary:
	var ni: int = walk.id(node_id)
	if ni < 0:
		push_warning("lt_sim: no nav node %s for %s" % [node_id, id])
		return {}
	var p3: Vector3 = walk.pos[ni]
	var p := {"id": id, "kind": kind, "key": "", "name": name, "node": ni, "door": Vector2(p3.x, p3.z), "door3": p3, "outdoor": outdoor,
		"posts": 0, "workers": [], "stock": {}, "containers": [], "till": "", "recipe": {}, "spots": [], "taken": {}, "keep": {},
		"deck_y": p3.y, "site": {}}
	return places_reg.add(p)


func _register_places() -> void:
	for s_v: Variant in (H["sites"] as Array):
		var s: Dictionary = s_v
		var kind := str(KINDS.get(str(s["key"]), ""))
		if kind == "" or str(s["state"]) == "abandoned" and kind == "home":
			continue
		var p := _add_place(str(s["id"]), kind, str(s["id"]), str(s["key"]), false)
		if p.is_empty():
			continue
		p["key"] = str(s["key"])
		p["site"] = s
		p["way"] = str(s.get("way", ""))
		var ry := float(s["ry"])
		p["inward"] = Vector2(-sin(ry), -cos(ry))
		p["spots"] = _room_spots(s)
	for e: Array in EXTRA:
		var p2 := _add_place(e[0], e[1], e[2], e[3], true)
		var g: Array = GROUND[e[0]]
		var sp: Array = []
		var y: float = float(p2["deck_y"])
		var x := float(g[0])
		while x <= float(g[1]) + 1e-3:
			var z := float(g[2])
			while z <= float(g[3]) + 1e-3:
				sp.append(Vector3(x, y, z))
				z += 1.0
			x += 1.0 if float(g[1]) - float(g[0]) > 1.6 else maxf(0.8, float(g[1]) - float(g[0]))
		p2["spots"] = sp
	# the homes' sidings: a yard at each siding's far end where the children play and the elders sit
	var yards := {}
	for id: String in place_ids.duplicate():
		var w := str((places[id] as Dictionary).get("way", ""))
		if w != "" and not yards.has(w) and walk.id(w + ":end") >= 0:
			yards[w] = true
			var py := _add_place("yard:" + w, "yard", w + ":end", "the siding's end", true)
			py["way"] = w
			py["spots"] = _way_spots(w)
	# posts: the places work is done at (the C7 check); the market's traders, the watch's posts
	for id2: String in place_ids:
		var p3: Dictionary = places[id2]
		match str(p3["kind"]):
			"beds":
				p3["posts"] = 4
			"vein":
				p3["posts"] = 8
			"shop":
				p3["posts"] = 4
			"fans", "cistern", "office", "last":
				p3["posts"] = 1
			"market":
				p3["posts"] = 3
			"post":
				p3["posts"] = 2
	_reg = KTownRegistry.shared()
	var techs: Array = _reg.call("techs", POLITY)
	for id3: String in place_ids:
		var p4: Dictionary = places[id3]
		if LINES.has(str(p4["kind"])):
			var got: Dictionary = KTownLines.place(_reg, {"region": POLITY, "techs": techs}, LINES[str(p4["kind"])], NAMES)
			for why: String in got["refused"]:
				push_warning("loj twenny: %s cannot run %s" % [id3, why])
				(metrics["gate_refused"] as Array).append("%s:%s" % [id3, why])
			p4["lines"] = got["lines"]
			p4["hold"] = []
			p4["recipe"] = {"in": got["in"], "out": got["out"]}
		elif str(p4["kind"]) == "cistern":
			p4["recipe"] = KTownWork.recipe("lt.cistern", {}, {"water": WATER_HR}, 60.0, {"trade": "cistern"})


## a room's standing spots: a 0.9 m grid in its box, clear of its furniture
func _room_spots(s: Dictionary) -> Array:
	var bb: Dictionary = s.get("bbox", {})
	if bb.is_empty():
		return [Vector3(float(s["x"]), float(s["y"]), float(s["z"]))]
	var mn: Array = bb["mn"]
	var mx: Array = bb["mx"]
	var y := float(s["y"])
	var pieces: Array = hold.call("pieces_of", str(s["id"]), ["tungang"])
	var out: Array = []
	var x := float(mn[0]) + 0.55
	while x <= float(mx[0]) - 0.55:
		var z := float(mn[2]) + 0.55
		while z <= float(mx[2]) - 0.55:
			var q := Vector3(x, y, z)
			var clear := true
			for f_v: Variant in pieces:
				var f: Dictionary = f_v
				if _in_piece(f, q, 0.35):
					clear = false
					break
			if clear:
				out.append(q)
			z += 0.9
		x += 0.9
	if out.is_empty():
		out.append(Vector3(float(s["x"]), y, float(s["z"])))
	return out


func _in_piece(f: Dictionary, q: Vector3, margin: float) -> bool:
	var ry := float(f["ry"])
	var d := Vector2(q.x - float(f["x"]), q.z - float(f["z"]))
	var lx := d.x * cos(ry) - d.y * sin(ry)
	var lz := d.x * sin(ry) + d.y * cos(ry)
	return absf(lx) < float(f.get("w", 1.0)) * 0.5 + margin and absf(lz) < float(f.get("d", 1.0)) * 0.5 + margin


## a siding's spots near its far end: three files 0.8 m apart (the siding is 2.4 m wide), twenty deep
func _way_spots(w: String) -> Array:
	var ei: int = walk.id(w + ":end")
	var end3: Vector3 = walk.pos[ei]
	var dir := Vector2.ZERO
	for ed: Array in (walk.adj[ei] as Array):
		var o: Vector3 = walk.pos[int(ed[0])]
		dir = Vector2(o.x - end3.x, o.z - end3.z).normalized()
		break
	var side := Vector2(-dir.y, dir.x)
	var out: Array = []
	for i in range(1, 21):
		for k in [-0.8, 0.0, 0.8]:
			var q := Vector2(end3.x, end3.z) + dir * (float(i) * 0.9 + 0.5) + side * float(k)
			out.append(Vector3(q.x, end3.y, q.y))
	return out


func _lay_containers() -> void:
	var unruled := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var recs: Array = []
		for f_v: Variant in (hold.get("furniture") as Array):
			var f: Dictionary = f_v
			if str(f["site"]) == id and LtGoods.STORE_KEYS.has(str(f["key"])):
				recs.append(f)
				if not LtGoods.ruled(str(f["key"])):
					unruled[str(f["key"])] = true
		var kg := 0.0
		var m3 := 0.0
		for r_v: Variant in recs:
			var hd: Array = LtGoods.piece_hold(str((r_v as Dictionary)["key"]))
			kg += float(hd[0])
			m3 += float(hd[1])
		p["containers"] = recs
		if str(p["kind"]) == "home":
			p["pantry_kg"] = kg
			p["pantry_m3"] = m3
		elif not recs.is_empty():
			p["cap_kg"] = kg
			p["cap_m3"] = m3
	metrics["store_pieces_assumed"] = unruled.keys()


func _make_seats() -> void:
	var S: RefCounted = KSeats.new()
	for f_v: Variant in (hold.get("furniture") as Array):
		var f: Dictionary = f_v
		var key := str(f["key"])
		if KSeats.kind_of(key) == "" or not places.has(str(f["site"])):
			continue
		S.call("add_piece", key, Vector3(float(f["x"]), float(f["y"]), float(f["z"])), float(f["ry"]),
			Vector3(float(f.get("w", 1.0)), float(f.get("h", 0.5)), float(f.get("d", 0.5))), str(f["site"]), NAN)
	S.call("link")
	seats = S
	metrics["seats"] = S.call("report")


# ================================================================================================================ people
func _populate() -> void:
	# the berths: a box bed sleeps one, a gallery bunk two (as drawn); three slots a berth, one a turn
	var berths: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if str(p["kind"]) != "home":
			continue
		for f_v: Variant in (hold.get("furniture") as Array):
			var f: Dictionary = f_v
			if str(f["site"]) != id:
				continue
			var key := str(f["key"])
			var lv: Array = []
			var mat := false
			if key == "tungang_common_mat_bed":
				lv = [0.12]
				mat = true
			elif key == "tungang_common_box_bed":
				lv = [0.62]
			elif key == "tungang_poor_gallery_bunk":
				lv = [0.36, 1.1]
			for li in range(lv.size()):
				berths.append({"home": id, "way": str(p.get("way", "")), "at": Vector3(float(f["x"]), float(f["y"]) + float(lv[li]), float(f["z"])),
					"N": "", "D": "", "E": "", "mat": mat, "id": "%s.b%d" % [id, berths.size()]})
	metrics["berths"] = berths.size()
	var hh_of := {}
	for id2: String in place_ids:
		var p2: Dictionary = places[id2]
		if str(p2["kind"]) == "home":
			var hh := {"id": id2, "home": id2, "pantry": {}, "members": [], "purse": "hh:" + id2, "cap_kg": float(p2.get("pantry_kg", 0.0)),
				"cap_m3": float(p2.get("pantry_m3", 0.0)), "runner_due": 0.0}
			hh_of[id2] = households.size()
			households.append(hh)
	var ci := 0
	var people: Array = []
	for R_v: Variant in ROLES:
		var R: Dictionary = R_v
		for k in range(int(R["n"])):
			var turn: String = ["A", "B", "C"][k % 3]
			var work: String = (R["work"] as Array)[(k / 3) % (R["work"] as Array).size()]
			people.append({"role": str(R["id"]), "age": "adult", "turn": turn, "work": work, "R": R})
	for k2 in range(KEEPERS):
		people.append({"role": "keeper", "age": "adult", "turn": "", "work": "lt.last-stop", "R": {"ways": ["lt.n4", "lt.n3"], "tier": "bookman", "labour": 0.3, "cls": "loj"}})
	for k3 in range(ELDERS):
		people.append({"role": "elder", "age": "elder", "turn": "", "work": "", "R": {"ways": ["lt.n1", "lt.n2", "lt.n4"], "tier": "crew", "labour": 0.0, "cls": "loj", "rate": {"sleep": 0.9}}})
	for k4 in range(CHILDREN):
		people.append({"role": "child", "age": "child", "turn": "", "work": "", "R": {"ways": ["lt.n1", "lt.n2", "lt.n4"], "tier": "crew", "labour": 0.0, "cls": "", "rate": {"voice": 0.0, "wash": 0.7}}})
	var homeless := 0
	for pp_v: Variant in people:
		var pp: Dictionary = pp_v
		var slot: String = SLOT_OF_TURN.get(str(pp["turn"]), "N")
		var b := _berth_for(berths, pp, slot, hh_of)
		if b.is_empty():
			homeless += 1
			var nb: Dictionary = metrics.get("not_housed_by", {})
			nb[str(pp["role"])] = int(nb.get(str(pp["role"]), 0)) + 1
			metrics["not_housed_by"] = nb
			continue
		var c := _new_citizen(ci, pp, b, slot)
		b[slot] = str(c["id"])
		if str(pp["age"]) != "child":
			_grown[str(b["home"])] = int(_grown.get(str(b["home"]), 0)) + 1
		var hh: Dictionary = households[hh_of[str(b["home"])]]
		c["hh"] = int(hh_of[str(b["home"])])
		(hh["members"] as Array).append(c["id"])
		citizens.append(c)
		_cit_by_id[str(c["id"])] = c
		ci += 1
	# the people the drawn beds do not hold are not in the hold (the census is the berths': PLAN.md)
	metrics["population"] = citizens.size()
	metrics["not_housed"] = homeless
	metrics["homeless"] = 0
	var empty: Array = []
	for hh2_v: Variant in households:
		if ((hh2_v as Dictionary)["members"] as Array).is_empty():
			empty.append(hh2_v)
	for e_v: Variant in empty:
		households.erase(e_v)
	for i in range(households.size()):
		var hh3: Dictionary = households[i]
		for mid: Variant in (hh3["members"] as Array):
			(_cit_by_id[str(mid)] as Dictionary)["hh"] = i


## (step 7c: kept off KTownPlaces.beds_open_shifts, whose bed_take_shift deals a home's next free bed in a shift; Loj scores
## every berth of every home by way, walk to work, mats and the grown-ups already there, which that cannot express)
func _berth_for(berths: Array, pp: Dictionary, slot: String, hh_of: Dictionary) -> Dictionary:
	var R: Dictionary = pp["R"]
	var ways: Array = R["ways"]
	var best := {}
	var bs := INF
	for b_v: Variant in berths:
		var b: Dictionary = b_v
		if str(b[slot]) != "":
			continue
		# a mat is a child's (a grown-up's berth is a box bed or a bunk); a child takes a mat before a berth's night slot
		var is_child := str(pp["age"]) == "child"
		if bool(b["mat"]) and not is_child:
			continue
		var wi := ways.find(str(b["way"]))
		if wi < 0:
			wi = 9
		var score := float(wi) * 10000.0
		if is_child and not bool(b["mat"]):
			score += 500.0
		var work := str(pp["work"])
		if work != "" and places.has(work):
			score += walk_min(str(b["home"]), work)
		# a child goes where a grown-up of a turn already sleeps (no home of children alone); the grown-ups spread over the
		# homes (a few minutes' walk for a home not yet full), so the homes have their children's night slots free
		if str(pp["age"]) == "child":
			if int(_grown.get(str(b["home"]), 0)) == 0:
				continue
			score += float(absi(str(b["home"]).hash()) % 97)
		else:
			score += 4.0 * float(_grown.get(str(b["home"]), 0))
		if score < bs:
			bs = score
			best = b
	return best


func _new_citizen(ci: int, pp: Dictionary, b: Dictionary, slot: String) -> Dictionary:
	var R: Dictionary = pp["R"]
	var age := str(pp["age"])
	var c := {"id": ("lt.k%03d" % ci) if age == "child" else ("lt.c%03d" % ci), "i": ci, "role": str(pp["role"]), "age": age, "turn": str(pp["turn"]),
		"work": str(pp["work"]), "home": str(b["home"]), "berth": str(b["id"]), "bed": b["at"], "slot": slot, "cls": str(R.get("cls", "")),
		"tier": str(R.get("tier", "crew")), "labour": float(R.get("labour", 0.0)), "rate": R.get("rate", {}), "seed": 9000 + ci * 37,
		"bag": {}, "carry_kg": KTownCarry.strength(age), "act": "SLEEP", "place": str(b["home"]), "path": [], "t0": clock_min, "t1": clock_min,
		"task_end": clock_min, "spot": b["at"], "plan": [], "last_done": [], "cart": -1, "job": {}, "called": "", "walking": 0.0}
	c["sched"] = _schedule(c)
	needs.call("init_person", c, int(c["seed"]))
	return c


## a person's day: [hour, act] from midnight, wrapping
func _schedule(c: Dictionary) -> Array:
	var role := str(c["role"])
	var out: Array = []
	if str(c["turn"]) != "":
		var w: float = TURNS[str(c["turn"])]
		# breakfast at home before the walk to the works (an n1 Fixer's is an hour and a half down the stair at 476)
		var commute := walk_min(str(c["home"]), str(c["work"])) / 60.0 if places.has(str(c["work"])) else 0.0
		var rel := [[-9.0, "SLEEP"], [-0.6 - maxf(0.9, commute), "EAT"], [0.0, "WORK"], [4.5, "PAIL"], [5.0, "WORK"], [8.0, "FREE"], [12.5, "EAT"], [13.5, "REST"]]
		for r: Array in rel:
			out.append([fposmod(w + float(r[0]), 24.0), str(r[1])])
	elif role == "child":
		out = [[21.0, "SLEEP"], [5.0, "EAT"], [6.0, "PLAY"], [11.0, "EAT"], [12.0, "PLAY"], [18.0, "EAT"], [19.0, "REST"]]
	elif role == "elder":
		out = [[21.0, "SLEEP"], [5.0, "EAT"], [6.0, "SOCIALIZE"], [11.0, "EAT"], [12.0, "REST"], [14.0, "FREE"], [18.0, "EAT"], [19.0, "REST"]]
	else:
		# the keepers: the last stop's watch by day, the afternoon their own (their household's round to the market)
		out = [[21.0, "SLEEP"], [5.0, "EAT"], [6.0, "WORK"], [11.0, "EAT"], [12.0, "FREE"], [15.0, "WORK"], [18.0, "EAT"], [19.0, "REST"]]
	out.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	return out


func _cit(id: String) -> Dictionary:
	return _cit_by_id.get(id, {})


func _hh(c: Dictionary) -> Dictionary:
	return households[int(c["hh"])]


# ================================================================================================================ goods
func _book(col: String, g: String, q: float) -> void:
	if not ledger.has(g):
		ledger[g] = {"opening": 0.0, "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q
	if col == "consumed" and q > 0.0:
		_used_now = true


func _holdings() -> Dictionary:
	var out := {}
	for g: String in GOODS:
		out[g] = 0.0
	for id: String in place_ids:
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
	for ct_v: Variant in carts:
		var ld: Dictionary = (ct_v as Dictionary)["load"]
		for g: String in ld.keys():
			out[g] = float(out.get(g, 0.0)) + float(ld[g])
	for cv_v: Variant in caravans:
		if str((cv_v as Dictionary)["state"]) != "here":
			continue
		var cg: Dictionary = (cv_v as Dictionary)["cargo"]
		for g: String in cg.keys():
			out[g] = float(out.get(g, 0.0)) + float(cg[g])
	return out


## what a place holds now, kg and m3 (KTownStore)
func held(pid: String) -> Vector2:
	return KTownStore.held(places[pid], LtGoods.KG_M3, 800.0)


## the room a place's drawn containers have for a good (a place with none holds nothing)
func room_for(pid: String, g: String) -> float:
	return KTownStore.room_for(places[pid], g, LtGoods.KG_M3, 800.0)


func _put(p: Dictionary, g: String, kg: float) -> float:
	return KTownStore.put(p, g, kg, LtGoods.KG_M3, null, 800.0)


## take up to kg of a good out of a stock, a pantry, a bag or a load ({good: kg}); a good used up leaves it (an empty
## trolley is one with nothing on it)
func _take(st: Dictionary, g: String, kg: float) -> float:
	var q: float = KTownStore.take({"stock": st}, g, kg)
	if st.has(g) and float(st[g]) < 1e-7:
		st.erase(g)
	return q


## the room a load in a bounded hold (a pantry's pieces, a train's wagons, the Travellers' packs) has for a good
static func _room(ld: Dictionary, cap_kg: float, cap_m3: float, g: String) -> float:
	return KTownStore.load_room(ld, g, cap_kg, cap_m3, LtGoods.KG_M3, 800.0)


func _bag_kg(c: Dictionary) -> float:
	return KTownStore.load_kg(c["bag"])


func _bag_add(c: Dictionary, g: String, kg: float) -> void:
	KTownCarry.load_add(c["bag"], g, kg)


func _pantry_room(hh: Dictionary, g: String) -> float:
	return _room(hh["pantry"], float(hh["cap_kg"]), float(hh["cap_m3"]), g)


func _cart_room(ct: Dictionary, g: String) -> float:
	return KTownCarry.room_of(ct, g, LtGoods.KG_M3)


func _short(g: String, q: float) -> void:
	if q > 1e-6:
		short[g] = float(short.get(g, 0.0)) + q
		_short_day[g] = float(_short_day.get(g, 0.0)) + q


func _seed_stocks() -> void:
	var seedq := {"lt.stores": {"fungus": 420.0, "grain": 140.0, "wax": 40.0, "plate": 20.0, "ice": 30.0},
		"lt.market": {"fungus": 140.0, "grain": 45.0}, "lt.stop": {"ore": 600.0}, "lt.vein": {"ore": 300.0},
		"lt.cistern": {"water": 450.0}, "lt.fan-house": {"wax": 15.0}, "lt.shop": {"plate": 10.0}, "lt.shaftfoot": {"ice": 20.0},
		"lt.beds-a": {"fungus": 60.0}, "lt.beds-b": {"fungus": 60.0}, "lt.beds-c": {"fungus": 60.0}}
	for pid: String in seedq.keys():
		if not places.has(pid):
			continue
		for g: String in (seedq[pid] as Dictionary).keys():
			_put(places[pid], g, float(seedq[pid][g]))
	# a home opens with one to three days of its people's meals, as its pieces hold
	for i in range(households.size()):
		var hh: Dictionary = households[i]
		var n := float((hh["members"] as Array).size())
		var d := 1.0 + 2.0 * _h(i, 31)
		for g: String in MEAL.keys():
			var q := minf(n * MEALS_DAY * float(MEAL[g]) * d, _pantry_room(hh, g))
			if q > 0.0:
				(hh["pantry"] as Dictionary)[g] = q
	for k: String in ["fungus", "grain"]:
		(places["lt.market"]["keep"] as Dictionary)[k] = 140.0 if k == "fungus" else 45.0


# ================================================================================================================ money
func _open_accounts() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "Union chit", "talent": 0.02}})
	KTownMoney.open_account(kmoney, {"id": CHEST, "owner": "loj20", "kind": "treasury", "currency": CURRENCY, "settlement": "loj-twenny",
		"name": "the loj's chest at Loj Twenny"}, 2000.0)
	KTownMoney.open_account(kmoney, {"id": TILL, "owner": "lt.market", "owned_by": CHEST, "kind": "workplace", "currency": CURRENCY,
		"settlement": "loj-twenny", "name": "the island market's till"}, 10.0)
	KTownMoney.open_account(kmoney, {"id": LINE, "owner": "g2", "kind": "trader", "currency": CURRENCY, "settlement": "g2",
		"name": "the Line's stores at the G2 gap station"}, 4000.0)
	KTownMoney.open_account(kmoney, {"id": KRADZ, "owner": "travellers", "kind": "trader", "currency": CURRENCY, "settlement": "icecutters",
		"name": "the Travellers (the Kradz)"}, 100.0)
	KTownMoney.open_account(kmoney, {"id": "player", "owner": "player", "kind": "player", "currency": CURRENCY, "name": "your purse"}, 40.0)
	var specs := {}
	for g: String in GOODS:
		specs["loj_" + g] = {"label": {"fungus": "Mash", "grain": "Grain", "water": "Water", "wax": "Wax", "ore": "Ore", "plate": "Plate",
			"ice": "Ice"}[g], "unit_kg": 1.0, "food": g in ["fungus", "grain"], "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _open_purses() -> void:
	for hh_v: Variant in households:
		var hh: Dictionary = hh_v
		KTownMoney.open_account(kmoney, {"id": hh["purse"], "owner": hh["id"], "kind": "household", "currency": CURRENCY,
			"settlement": "loj-twenny", "name": "the berths of %s" % str(hh["id"])}, 15.0)


func _bal(acct: String) -> float:
	return KTownMoney.balance(kmoney, acct)


func _pay(from: String, to: String, chits: float, why: String) -> float:
	return KTownMoney.pay(kmoney, from, to, chits, why)


func _money_total() -> float:
	var s := 0.0
	for a_v: Variant in kmoney.call("accounts"):
		s += float(kmoney.call("balance", str((a_v as Dictionary)["id"])))
	return s / float(KMoney.MINOR)


func reset_ledger() -> void:
	if not kmoney.call("has", "hh:" + str((households[0] as Dictionary)["id"])):
		_open_purses()
	ledger = {}
	short = {}
	var h := _holdings()
	for g: String in h.keys():
		_book("opening", g, float(h[g]))
	kmoney.call("open_books")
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
	var bad: Array = kmoney.call("check")
	for b_v: Variant in bad:
		mres += float(int((b_v as Dictionary)["have"]) - int((b_v as Dictionary)["want"])) / float(KMoney.MINOR)
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows,
		"chest": _bal(CHEST), "money_total": _money_total()}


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


# ================================================================================================================ the day's tasks
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


## the block of the schedule at absolute minute t: [index, its start (absolute), the next block's start (absolute)]
func _block_at(c: Dictionary, t: float) -> Array:
	var S: Array = c["sched"]
	var h := _hour_of(t)
	var day0 := floorf(t / 1440.0) * 1440.0
	var bi := S.size() - 1
	for i in range(S.size()):
		if float(S[i][0]) <= h + 1e-6:
			bi = i
	var start := day0 + float(S[bi][0]) * 60.0
	if start > t + 1e-6:
		start -= 1440.0
	var ni := (bi + 1) % S.size()
	var nxt := day0 + float(S[ni][0]) * 60.0
	while nxt <= t + 1e-6:
		nxt += 1440.0
	return [bi, start, nxt]


## where a block's act is done
func _dest_for(c: Dictionary, act: String) -> String:
	match act:
		"SLEEP", "EAT", "REST":
			return str(c["home"])
		"WORK", "PAIL":
			return str(c["work"])
		"PLAY", "SOCIALIZE", "FREE":
			var y := "yard:" + str((places[c["home"]] as Dictionary).get("way", ""))
			return y if places.has(y) else str(c["home"])
		"MEET":
			return "lt.loj-hall"
	return str(c["home"])


## the order the hold's chain asks its steps in (KTownTask): a meeting called first, then the errand under way, a missed
## meal, the hauliers' trolleys, the time off, the turn's work; the timetable's block is the fallback (the hold's day is
## its turns' timetable, `_schedule`, not the needs' pressure: its meters set the mood and the work's efficiency)
const TASK_ORDER := ["meet", "errand", "eat", "haul", "park", "free", "work"]


func _build_task_chain() -> void:
	_task_chain = KTownTask.chain({
		# a meeting called: everyone but the children goes to the hall till it rises
		"meet": KTownTask.step(_meet_called, _task_meet),
		# the errand or the chain under way (BUY, WATER, STOW, BATHE ...)
		"errand": KTownTask.step(func(c: Dictionary, _x: Dictionary) -> bool: return not (c["plan"] as Array).is_empty(), _task_errand),
		# a meal missed (a meeting over supper, a long round): eaten at home first, before the rest or the sleep
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("fed_time", MISSED_MEAL), _task_missed_meal),
		# the hauliers: their turn's work is the trolley's jobs; off it, the trolley goes back
		"haul": KTownTask.step(func(c: Dictionary, x: Dictionary) -> bool: return str(x["act"]) == "WORK" and str(c["role"]) == "hauler",
			func(c: Dictionary, x: Dictionary) -> Dictionary:
				_haul(c, float(x["end_t"]))
				return KTownTask.done()),
		"park": KTownTask.step(func(c: Dictionary, _x: Dictionary) -> bool: return str(c["role"]) == "hauler" and int(c["cart"]) >= 0,
			func(c: Dictionary, _x: Dictionary) -> Dictionary:
				_park_cart(c)
				return KTownTask.done()),
		"free": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool: return str(x["act"]) == "FREE",
			func(c: Dictionary, x: Dictionary) -> Dictionary:
				_free_time(c, float(x["end_t"]))
				return KTownTask.done()),
		"work": KTownTask.step(func(_c: Dictionary, x: Dictionary) -> bool: return str(x["act"]) == "WORK", _task_work),
	}, TASK_ORDER, func(_c: Dictionary, x: Dictionary) -> Dictionary:
		return KTownTask.task(str(x["dest"]), str(x["act"]), float(x["end_t"]) - float(x["now"])))


## what the chain reads, worked out once a choice: the meeting sitting, the timetable's block (or the next, when it is time
## to set off for it) with its place and the minute it ends
func _task_ctx(c: Dictionary) -> Dictionary:
	var t := clock_min
	var x := {"now": t, "sit": meetings.call("sitting", t) if meetings != null else {}}
	var B := _block_at(c, t)
	var S: Array = c["sched"]
	var act := str(S[B[0]][1])
	var nxt_act := str(S[(int(B[0]) + 1) % S.size()][1])
	var nxt_start: float = B[2]
	var dest := _dest_for(c, act)
	var nxt_dest := _dest_for(c, nxt_act)
	# set off for the next block in time to be there when it starts
	var lead := walk_min(dest, nxt_dest)
	var lead_now := walk_min(str(c["place"]), nxt_dest)
	if t >= nxt_start - lead_now - 1.0 or t + walk_min(str(c["place"]), dest) >= nxt_start - lead:
		act = nxt_act
		dest = nxt_dest
		var B2 := _block_at(c, nxt_start + 0.5)
		var after_act := str(S[(int(B2[0]) + 1) % S.size()][1])
		nxt_start = B2[2]
		lead = walk_min(dest, _dest_for(c, after_act))
	x["act"] = act
	x["dest"] = dest
	x["end_t"] = maxf(t + 5.0, nxt_start - lead)
	return x


func _choose_task(c: Dictionary) -> void:
	var x := _task_ctx(c)
	var tk := KTownTask.settle(KTownTask.choose(_task_chain, c, x), func(id: String) -> bool: return places.has(id), str(c["home"]))
	if not bool(tk.get("done", false)):
		_assign(c, str(tk["dest"]), str(tk["act"]), clock_min + float(tk["dur"]))


## called to the meeting sitting now (not a child), and it does not rise within five minutes
func _meet_called(c: Dictionary, x: Dictionary) -> bool:
	var sit: Dictionary = x["sit"]
	return str(c["age"]) != "child" and not sit.is_empty() and str(c["called"]) == str(sit["id"]) + str(sit["start"]) \
		and float(x["now"]) < float(sit["until"]) - 5.0


func _task_meet(c: Dictionary, x: Dictionary) -> Dictionary:
	if str(c["role"]) == "hauler" and int(c["cart"]) >= 0:
		_park_cart(c)
		return KTownTask.done()
	return KTownTask.task("lt.loj-hall", "MEET", float((x["sit"] as Dictionary)["until"]) - float(x["now"]))


func _task_errand(c: Dictionary, _x: Dictionary) -> Dictionary:
	var nx: Array = (c["plan"] as Array).pop_front()
	return KTownTask.task(str(nx[1]), str(nx[0]), float(nx[2]))


## the missed meal: only before a rest or a sleep at home, the walk there and the meal's own time
func _task_missed_meal(c: Dictionary, x: Dictionary) -> Dictionary:
	var dest := str(x["dest"])
	if not (str(x["act"]) in ["REST", "SLEEP"] and dest == str(c["home"])):
		return {}
	return KTownTask.task(dest, "EAT", walk_min(str(c["place"]), dest) + KGamePace.act_min("EAT"))


## the turn's work: the pail (a meal from the pantry) taken from home to the works
func _task_work(c: Dictionary, x: Dictionary) -> Dictionary:
	if str(c["place"]) == str(c["home"]) and str(c["turn"]) != "":
		_take_pail(c)
	return KTownTask.task(str(x["dest"]), "WORK", float(x["end_t"]) - float(x["now"]))


## the time off a turn (or an elder's afternoon): the household's errand when it is this one's to run, the bath when the
## body asks for it, else company on the siding
func _free_time(c: Dictionary, end_t: float) -> void:
	var hh := _hh(c)
	var plan: Array = []
	var home := str(c["home"])
	var t := clock_min
	if _errand_due(c, hh):
		# the whole round (the market, the cistern, home) when the free hours hold it; else the scarcer of the two alone (a
		# west-siding home is three hours' round from both); the household's runner is named only for a round that fits
		var here := str(c["place"])
		var n := float((hh["members"] as Array).size())
		var d_food := float((hh["pantry"] as Dictionary).get("fungus", 0.0)) / maxf(1e-6, n * MEALS_DAY * float(MEAL["fungus"]))
		var d_water := float((hh["pantry"] as Dictionary).get("water", 0.0)) / maxf(1e-6, n * MEALS_DAY * float(MEAL["water"]))
		var buy_min := KGamePace.act_min("BUY")
		var water_min := KGamePace.act_min("WATER")
		var stow_min := KGamePace.act_min("STOW")
		var food := [["BUY", "lt.market", buy_min], ["STOW", home, stow_min]]
		var water := [["WATER", "lt.cistern", water_min], ["STOW", home, stow_min]]
		var rounds: Array = [[["BUY", "lt.market", buy_min], ["WATER", "lt.cistern", water_min], ["STOW", home, stow_min]]]
		rounds.append_array([water, food] if d_water < d_food else [food, water])
		for r: Array in rounds:
			var m := 0.0
			var at := here
			for st: Array in r:
				m += walk_min(at, str(st[1])) + float(st[2])
				at = str(st[1])
			if t + m < end_t:
				plan = r.duplicate(true)
				hh["runner"] = c["id"]
				hh["runner_due"] = t + m + 60.0
				break
	if plan.is_empty() and float((c["nd"] as Dictionary).get("wash", 0.0)) > 45.0 and str(c["age"]) == "adult":
		var bathe_min := KGamePace.act_min("BATHE")
		var bm := walk_min(str(c["place"]), "lt.bath") + walk_min("lt.bath", home) + bathe_min + 5.0
		if t + bm < end_t:
			plan = [["BATHE", "lt.bath", bathe_min]]
	if plan.is_empty():
		_assign(c, _dest_for(c, "SOCIALIZE"), "SOCIALIZE", end_t)
		return
	c["plan"] = plan
	var nx: Array = (c["plan"] as Array).pop_front()
	_assign(c, str(nx[1]), str(nx[0]), t + float(nx[2]))


func _errand_due(c: Dictionary, hh: Dictionary) -> bool:
	if str(c["age"]) == "child":
		return false
	if clock_min < float(hh.get("runner_due", 0.0)) and str(hh.get("runner", "")) != str(c["id"]):
		return false
	var n := float((hh["members"] as Array).size())
	var days := INF
	for g: String in ["fungus", "water"]:
		var have := float((hh["pantry"] as Dictionary).get(g, 0.0))
		days = minf(days, have / maxf(1e-6, n * MEALS_DAY * float(MEAL[g])))
	return days < 2.0


## the longest walk the plan asks between two of its places (game minutes at the drawn pace)
func longest_walk() -> float:
	var m := 0.0
	for a: String in place_ids:
		if str((places[a] as Dictionary)["kind"]) == "yard":
			continue
		for b: String in place_ids:
			m = maxf(m, walk_min(a, b))
	return m


func _take_pail(c: Dictionary) -> void:
	var hh := _hh(c)
	var pn: Dictionary = hh["pantry"]
	for g: String in MEAL.keys():
		var q := _take(pn, g, float(MEAL[g]))
		_bag_add(c, g, q)
		if q < float(MEAL[g]) - 1e-6:
			_short(g, float(MEAL[g]) - q)
	metrics["pails"] = int(metrics["pails"]) + 1


func _assign(c: Dictionary, dest: String, act: String, end_t: float) -> void:
	if not places.has(dest):
		dest = str(c["home"])
	_release(c)
	var cp := citizen_pos(c)
	var from: Vector3 = cp["pos3"]
	var p: Dictionary = places[dest]
	var spot := _pick_spot(c, p, act)
	if spot == Vector3.INF:
		# (a full yard or platform: the time is spent at home instead)
		dest = str(c["home"])
		p = places[dest]
		spot = _pick_spot(c, p, "REST")
		if spot == Vector3.INF:
			spot = c["bed"]
	var path: Array = [from]
	var cur: String = str(c["place"])
	if cur != dest and places.has(cur):
		var a: int = (places[cur] as Dictionary)["node"]
		var b: int = p["node"]
		for ni: Variant in route(a, b):
			path.append(walk.pos[ni])
	path.append(spot)
	var clean: Array = [path[0]]
	for q: Variant in path.slice(1):
		if (q as Vector3).distance_to(clean.back()) > 0.05:
			clean.append(q)
	if clean.size() < 2:
		clean.append(spot)
	var L := 0.0
	for i in range(clean.size() - 1):
		L += (clean[i] as Vector3).distance_to(clean[i + 1])
	# a haulier with its trolley goes at the trolley's pace, anyone else at the walk
	var m_min: float = trolley_m_min if str(c["role"]) == "hauler" and int(c["cart"]) >= 0 else walk_m_min
	c["path"] = clean
	c["path_m"] = L
	c["m_min"] = m_min
	c["t0"] = clock_min
	c["t1"] = clock_min + L / m_min
	c["task_end"] = maxf(end_t, float(c["t1"]) + 1.0)
	c["act"] = act
	c["place"] = dest
	c["spot"] = spot


func _arrive_now(c: Dictionary) -> void:
	c["path"] = [c["spot"], c["spot"]]
	c["t0"] = clock_min
	c["t1"] = clock_min
	if str(c["role"]) == "hauler" and int(c["cart"]) >= 0:
		_cart_follow(c)


func _release(c: Dictionary) -> void:
	if seats != null:
		seats.call("release", str(c["id"]))
	c.erase("seat")
	c.erase("seat_for")
	var tk: Variant = c.get("stand", null)
	if tk != null:
		var p: Dictionary = places.get(str(tk[0]), {})
		if not p.is_empty() and str((p["taken"] as Dictionary).get(int(tk[1]), "")) == str(c["id"]):
			KTownPlaces.release_slot(p, int(tk[1]))
		c.erase("stand")


## where in a place one does an act: the berth to sleep, a seat to eat or rest or meet in, else a free standing spot
## (the nearest the door for a hand-over, by the work pieces for work)
func _pick_spot(c: Dictionary, p: Dictionary, act: String) -> Vector3:
	if act == "SLEEP":
		return c["bed"]
	if SEAT_FOR.has(act) and seats != null and not bool(p["outdoor"]):
		var sid := str(seats.call("find", str(SEAT_FOR[act]), p["door3"], str(p["id"]), 40.0))
		if sid != "" and bool(seats.call("claim", sid, str(c["id"]))):
			c["seat"] = sid
			c["seat_for"] = str(SEAT_FOR[act])
			return seats.call("stand_spot", sid)
	var spots: Array = p["spots"]
	if spots.is_empty():
		return Vector3.INF
	var taken: Dictionary = p["taken"]
	var near: Vector3 = p["door3"]
	if act == "WORK" or act == "PAIL" or act == "MOURN":
		var words: Array = WORK_PIECES.get(str(p["kind"]), [])
		var pcs: Array = hold.call("pieces_of", str(p["id"]), words) if not words.is_empty() else []
		if not pcs.is_empty():
			var f: Dictionary = pcs[int(c["i"]) % pcs.size()]
			near = Vector3(float(f["x"]), float(f["y"]), float(f["z"]))
	elif act in ["SOCIALIZE", "PLAY"]:
		near = spots[int(_h(int(c["i"]), int(clock_min / 60.0)) * spots.size()) % spots.size()]
	var best := KTownPlaces.spot_nearest_free(spots, taken, near, str(c["id"]))
	if best < 0:
		return Vector3.INF
	c["stand"] = [str(p["id"]), best]
	return spots[best]


func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	var pid := str(c["place"])
	var p: Dictionary = places.get(pid, {})
	match act:
		"EAT":
			_eat(c, _hh(c)["pantry"], "home")
		"PAIL":
			_eat(c, c["bag"], "pail")
		"BUY":
			_buy(c, _hh(c))
		"WATER":
			_draw_water(c, _hh(c))
		"STOW":
			_stow(c, _hh(c))
		"FETCH":
			_fetch(c)
		"DELIVER":
			_deliver(c)
	c["last_done"] = [act, pid, clock_min]
	_choose_task(c)


func _eat(c: Dictionary, src: Dictionary, how: String) -> void:
	c["meal_try"] = clock_min
	var got := {}
	for g: String in MEAL.keys():
		var q := _take(src, g, float(MEAL[g]))
		got[g] = q
		if q > 0.0:
			_book("consumed", g, q)
		if q < float(MEAL[g]) - 1e-6:
			_short(g, float(MEAL[g]) - q)
	var food := float(got["fungus"]) + float(got["grain"])
	if food >= 0.3:
		c["last_meal"] = clock_min
		needs.call("meal", c, "full" if float(got["grain"]) > 0.05 else "single")
		metrics["meals"] = int(metrics["meals"]) + 1
	elif float(got["water"]) > 0.2:
		needs.call("meal", c, "drink")
		metrics["drinks"] = int(metrics["drinks"]) + 1
	else:
		metrics["hungry"] = int(metrics["hungry"]) + 1
	if float(got["water"]) > 0.2:
		metrics["drinks"] = int(metrics["drinks"]) + 1
	# (what is left of the pail goes home in the bag and back into the pantry at the next meal there)
	if how == "home":
		for g2: String in (c["bag"] as Dictionary).keys():
			var q2 := minf(float((c["bag"] as Dictionary)[g2]), _pantry_room(_hh(c), g2))
			if q2 > 0.0:
				_take(c["bag"], g2, q2)
				(_hh(c)["pantry"] as Dictionary)[g2] = float((_hh(c)["pantry"] as Dictionary).get(g2, 0.0)) + q2


## the errand at the market: the household's food for some days, as the pantry, the bag and the purse allow
func _buy(c: Dictionary, hh: Dictionary) -> void:
	var m: Dictionary = places["lt.market"]
	var n := float((hh["members"] as Array).size())
	var bought := 0.0
	# the water drawn after at the cistern comes home in the same bag: room is kept for it
	var to_cistern := false
	for st: Variant in (c["plan"] as Array):
		if str((st as Array)[0]) == "WATER":
			to_cistern = true
	var water := 0.0 if not to_cistern else clampf(n * MEALS_DAY * float(MEAL["water"]) * 3.0 - float((hh["pantry"] as Dictionary).get("water", 0.0)), 0.0, float(c["carry_kg"]) * 0.7)
	_loj_allowance(c, hh, n)
	for g: String in ["fungus", "grain"]:
		var want := n * MEALS_DAY * float(MEAL[g]) * 3.0 - float((hh["pantry"] as Dictionary).get(g, 0.0)) - float((c["bag"] as Dictionary).get(g, 0.0))
		var price := float(PRICE[g]) * MARKUP
		want = KTownNeeds.buy_kg(minf(want, _pantry_room(hh, g)), float((m["stock"] as Dictionary).get(g, 0.0)),
			float(c["carry_kg"]) - _bag_kg(c) - water, _bal(str(hh["purse"])), price)
		if want < 0.2:
			if want < 0.0 or float((m["stock"] as Dictionary).get(g, 0.0)) < 0.2:
				_short(g, maxf(0.0, n * float(MEAL[g])))
			continue
		var q := floorf(want * 10.0) / 10.0
		var paid := _pay(str(hh["purse"]), TILL, q * price, "the market")
		q = minf(q, paid / maxf(price, 1e-6))
		q = _take(m["stock"], g, q)
		_bag_add(c, g, q)
		bought += q
	if bought > 0.0:
		metrics["purchases"] = int(metrics["purchases"]) + 1


## the loj feeds its own: what a house's purse is short of for the food it came for, out of the loj's chest (a house with one
## wage and five mouths earns two chits a day and eats five: its larder was bare in ten days, where Esper and Battered Port
## give a dole)
func _loj_allowance(c: Dictionary, hh: Dictionary, n: float) -> void:
	var bill := 0.0
	for g: String in ["fungus", "grain"]:
		var want := n * MEALS_DAY * float(MEAL[g]) * 3.0 - float((hh["pantry"] as Dictionary).get(g, 0.0)) - float((c["bag"] as Dictionary).get(g, 0.0))
		bill += maxf(0.0, minf(want, _pantry_room(hh, g))) * float(PRICE[g]) * MARKUP
	var paid := _pay(CHEST, str(hh["purse"]), bill - _bal(str(hh["purse"])), "the loj's allowance")
	if paid > 0.0:
		metrics["allowances"] = int(metrics["allowances"]) + 1
		metrics["allowance_chits"] = float(metrics["allowance_chits"]) + paid


func _draw_water(c: Dictionary, hh: Dictionary) -> void:
	var cs: Dictionary = places["lt.cistern"]
	var n := float((hh["members"] as Array).size())
	var want := n * MEALS_DAY * float(MEAL["water"]) * 3.0 - float((hh["pantry"] as Dictionary).get("water", 0.0))
	want = minf(want, _pantry_room(hh, "water") - _bag_kg(c))
	want = minf(want, float(c["carry_kg"]) - _bag_kg(c))
	if want <= 0.2:
		return
	var q := _take(cs["stock"], "water", want)
	_bag_add(c, "water", q)
	if q < want - 1e-6:
		_short("water", want - q)


func _stow(c: Dictionary, hh: Dictionary) -> void:
	var bag: Dictionary = c["bag"]
	for g: String in bag.keys():
		var q := minf(float(bag[g]), _pantry_room(hh, g))
		if q > 0.0:
			_take(bag, g, q)
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
	hh["runner_due"] = clock_min


# ================================================================================================================ hauliers
## a haulier's turn: take a trolley at the stores, then the jobs one after the other (the load fetched, the load
## delivered), waiting at the stores when there is none; at the turn's end the trolley goes back to the stores
func _haul(c: Dictionary, end_t: float) -> void:
	if clock_min >= end_t - 20.0:
		if int(c["cart"]) >= 0:
			_park_cart(c)
		else:
			_assign(c, _dest_for(c, "FREE"), "SOCIALIZE", end_t)
		return
	if int(c["cart"]) < 0:
		if str(c["place"]) != "lt.stores":
			_assign(c, "lt.stores", "TAKE", clock_min + 2.0)
			return
		for i in range(carts.size()):
			var ct: Dictionary = carts[i]
			if str(ct["by"]) == "":
				ct["by"] = c["id"]
				c["cart"] = i
				break
		if int(c["cart"]) < 0:
			_assign(c, "lt.stores", "WAIT", clock_min + 15.0)
			return
	var job: Dictionary = c["job"]
	if job.is_empty():
		job = _claim_job(c)
	if job.is_empty():
		_assign(c, "lt.stores", "WAIT", clock_min + 20.0)
		return
	if not bool(job.get("loaded", false)):
		_assign(c, str(job["from"]), "FETCH", clock_min + 6.0)
	else:
		_assign(c, str(job["to"]), "DELIVER", clock_min + 6.0)


func _park_cart(c: Dictionary) -> void:
	if str(c["place"]) != "lt.stores" or str(c["act"]) != "PARK":
		var job: Dictionary = c["job"]
		if not job.is_empty() and bool(job.get("loaded", false)):
			_assign(c, str(job["to"]), "DELIVER", clock_min + 6.0)
			return
		_assign(c, "lt.stores", "PARK", clock_min + 3.0)
		return
	var ct: Dictionary = carts[int(c["cart"])]
	# what is left on the trolley goes into the stores
	for g: String in (ct["load"] as Dictionary).keys():
		var q := _put(places["lt.stores"], g, float((ct["load"] as Dictionary)[g]))
		_take(ct["load"], g, q)
	if (ct["load"] as Dictionary).is_empty():
		ct["by"] = ""
		c["cart"] = -1
		var job2: Dictionary = c["job"]
		if not job2.is_empty():
			job2["by"] = ""
			job2.erase("loaded")
		c["job"] = {}
	_assign(c, _dest_for(c, "FREE"), "SOCIALIZE", clock_min + KGamePace.act_min("SOCIALIZE"))


## the open want on the book nearest the haulier by the walk to its source (a cavern's ways are not the straight line: the
## walk's minutes are the distance the book weighs) that its trolley can take
func _claim_job(c: Dictionary) -> Dictionary:
	var here := str(c["place"])
	var j: Dictionary = KTownCarry.claim(book, Vector2.ZERO, Callable(), "", str(c["id"]), carts[int(c["cart"])],
		{"dist": func(_at: Vector2, pid: String) -> float: return walk_min(here, pid)})
	if not j.is_empty():
		c["job"] = j
	return j


func _fetch(c: Dictionary) -> void:
	var job: Dictionary = c["job"]
	if job.is_empty() or int(c["cart"]) < 0:
		return
	var ct: Dictionary = carts[int(c["cart"])]
	var src: Dictionary = places[str(job["from"])]
	var q := minf(float(job["kg"]), _cart_room(ct, str(job["g"])))
	q = _take(src["stock"], str(job["g"]), q)
	if q > 0.0:
		(ct["load"] as Dictionary)[job["g"]] = float((ct["load"] as Dictionary).get(job["g"], 0.0)) + q
		job["loaded"] = true
		job["kg"] = q
		# loaded: promised_from no longer counts it at its source (step 7c)
		KTownCarry.take_up(job, q)
	else:
		KTownCarry.drop(book, job)
		c["job"] = {}


func _deliver(c: Dictionary) -> void:
	var job: Dictionary = c["job"]
	if job.is_empty() or int(c["cart"]) < 0:
		return
	var ct: Dictionary = carts[int(c["cart"])]
	var g := str(job["g"])
	var dst: Dictionary = places[str(job["to"])]
	var have := float((ct["load"] as Dictionary).get(g, 0.0))
	var q := _put(dst, g, have)
	_take(ct["load"], g, q)
	metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
	metrics["carried_kg"] = float(metrics["carried_kg"]) + q
	metrics["porter_trips"] = int(metrics["porter_trips"]) + 1
	if have - q > 1e-6:
		metrics["undelivered_kg"] = float(metrics["undelivered_kg"]) + have - q
		# no room there: the rest goes back to the stores
		if str(job["to"]) != "lt.stores":
			KTownCarry.reroute(book, job, "lt.stores")
			return
	KTownCarry.drop(book, job)
	c["job"] = {}


## a trolley-load wanted from one place to another: at most a trolley's bed, not less than 5 kg (a walk with a trolley
## for less is not made)
func _add_job(from: String, to: String, g: String, kg: float) -> void:
	KTownCarry.want(book, from, to, g, minf(kg, KTownCarry.room_of(KTownCarry.carrier("trolley", "", {"cap_kg": CART_KG, "cap_m3": CART_M3}),
		g, LtGoods.KG_M3)), {"kind": "trolley", "min_kg": 5.0})


## the hour's loads to move: the beds' mash and the vein's ore to the stores and the stop, the train's goods from the stop
## to the stores, the ice from the shaft's foot, the market, the fans and the shop kept stocked, the mash for the train
func _plan_jobs() -> void:
	var S: Dictionary = places["lt.stores"]
	var day_use := {"fungus": float(citizens.size()) * MEALS_DAY * float(MEAL["fungus"]), "grain": float(citizens.size()) * MEALS_DAY * float(MEAL["grain"])}
	for id: String in ["lt.beds-a", "lt.beds-b", "lt.beds-c"]:
		var q := float((places[id]["stock"] as Dictionary).get("fungus", 0.0)) - KTownCarry.promised_from(book, id, "fungus")
		if q >= 60.0 and room_for("lt.stores", "fungus") > q:
			_add_job(id, "lt.stores", "fungus", q)
	var ore := float((places["lt.vein"]["stock"] as Dictionary).get("ore", 0.0)) - KTownCarry.promised_from(book, "lt.vein", "ore")
	if ore >= 120.0:
		_add_job("lt.vein", "lt.stop", "ore", ore)
	for g: String in ["grain", "wax", "plate", "fungus"]:
		var q2 := float((places["lt.stop"]["stock"] as Dictionary).get(g, 0.0)) - KTownCarry.promised_from(book, "lt.stop", g)
		if g != "fungus" and q2 >= 10.0:
			_add_job("lt.stop", "lt.stores", g, q2)
	var ice := float((places["lt.shaftfoot"]["stock"] as Dictionary).get("ice", 0.0)) - KTownCarry.promised_from(book, "lt.shaftfoot", "ice")
	if ice >= 15.0:
		_add_job("lt.shaftfoot", "lt.stores", "ice", ice)
	var keep := {"lt.market": {"fungus": 140.0, "grain": 45.0}, "lt.fan-house": {"wax": 15.0}, "lt.shop": {"plate": 10.0}}
	for pid: String in keep.keys():
		for g2: String in (keep[pid] as Dictionary).keys():
			var lack := float(keep[pid][g2]) - float((places[pid]["stock"] as Dictionary).get(g2, 0.0)) - KTownCarry.coming_into(book, pid, g2)
			var have := float((S["stock"] as Dictionary).get(g2, 0.0)) - KTownCarry.promised_from(book, "lt.stores", g2)
			if lack >= float(keep[pid][g2]) * 0.4 and have > 5.0:
				_add_job("lt.stores", pid, g2, minf(lack, have))
	# the mash the gap station eats: what the stores hold over four days of the hold's own, to the stop before the train
	# the stores keep 2.5 days of the hold's mash (under the governor's cover of 3 days of all its demand): above that it goes south
	var surplus := float((S["stock"] as Dictionary).get("fungus", 0.0)) - 2.5 * float(day_use["fungus"]) - KTownCarry.coming_into(book, "lt.stop", "fungus")
	if surplus >= 40.0 and float((places["lt.stop"]["stock"] as Dictionary).get("fungus", 0.0)) < 150.0:
		_add_job("lt.stores", "lt.stop", "fungus", minf(surplus, 150.0))


# ================================================================================================================ carts
func _make_carriers() -> void:
	var sd: Dictionary = places["lt.stores"]
	for i in range(3):
		var p3: Vector3 = (sd["spots"] as Array)[(sd["spots"] as Array).size() - 1 - i * 2]
		carts.append(KTownCarry.carrier("trolley", "lt.trolley.%d" % i, {"cap_kg": CART_KG, "cap_m3": CART_M3, "pos": Vector2(p3.x, p3.z),
			"p3": p3, "yaw": 0.0, "by": ""}))
	var st: Dictionary = places["lt.stop"]
	caravans.append({"id": "lt.line", "name": "the segment's train", "kind": "train", "state": "gone", "door": st["door"], "place": "lt.stop",
		"cargo": {}, "cap_kg": TRAIN["cap_kg"], "cap_m3": TRAIN["cap_m3"], "camels": 0, "drovers": 0, "arrive": _next_train(clock_min - TRAIN["dwell"]),
		"leave": 0.0, "extra": {}})
	var sf: Dictionary = places["lt.shaftfoot"]
	caravans.append({"id": "lt.kradz", "name": "the Travellers", "kind": "porters", "state": "gone", "door": sf["door"], "place": "lt.shaftfoot",
		"cargo": {}, "cap_kg": KRADZ_RUN["cap_kg"], "cap_m3": KRADZ_RUN["cap_m3"], "camels": 0, "drovers": 2, "arrive": _next_kradz(clock_min - KRADZ_RUN["dwell"]),
		"leave": 0.0})
	if _next_train(clock_min - TRAIN["dwell"]) <= clock_min:
		_train_in(caravans[0])
	var kz: Dictionary = caravans[1]
	if float(kz["arrive"]) <= clock_min:
		_kradz_in(kz)


func _next_train(after: float) -> float:
	var k := ceilf((after - float(TRAIN["first"])) / float(TRAIN["cycle"]))
	return float(TRAIN["first"]) + maxf(0.0, k) * float(TRAIN["cycle"])


func _next_kradz(after: float) -> float:
	var t := floorf(after / 1440.0) * 1440.0 + float(KRADZ_RUN["hour"]) * 60.0
	while t < after:
		t += 1440.0
	return t


## the hold's stock of a good off the households (the stores, the stop, the shops, the trolleys)
func _hold_stock(g: String) -> float:
	var s := 0.0
	for id: String in place_ids:
		s += float(((places[id] as Dictionary)["stock"] as Dictionary).get(g, 0.0))
	for ct_v: Variant in carts:
		s += float(((ct_v as Dictionary)["load"] as Dictionary).get(g, 0.0))
	return s


func _train_in(cv: Dictionary) -> void:
	cv["state"] = "here"
	cv["leave"] = float(cv["arrive"]) + float(TRAIN["dwell"])
	var use := {"grain": float(citizens.size()) * MEALS_DAY * float(MEAL["grain"]), "wax": WAX_HR * 24.0, "plate": PLATE_HR * 24.0 * 4.0}
	var cargo := {}
	for g: String in TRAIN_WANTS.keys():
		var want := float(TRAIN_WANTS[g]) * float(use[g]) - _hold_stock(g)
		want += float((cv.get("extra", {}) as Dictionary).get(g, 0.0))
		if want > 1.0:
			cargo[g] = minf(want, _room(cargo, float(cv["cap_kg"]), float(cv["cap_m3"]), g))
	cv["extra"] = {}
	cv["cargo"] = cargo
	# the ore this train is to take: the order since the last one, and what that one went short of (at most a train's worth)
	var per: float = float(G2_EATS["ore"]) * float(TRAIN["cycle"]) / 1440.0
	cv["ore_left"] = per + minf(float(cv.get("ore_left", 0.0)), per)
	var lack: float = LINE_PURSE - _bal(LINE)
	if lack >= 0.01:
		kmoney.call("mint", LINE, int(round(lack * KMoney.MINOR)), "the Line's purse")
	for g2: String in cargo.keys():
		_book("imported", g2, float(cargo[g2]))
	metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
	events.append({"t": clock_min, "kind": "train in", "cargo": cargo.duplicate()})


## the train at the stop: its crew hands its goods into the stop's bins and takes the ore and the mash the hold sends
func _train_tick(cv: Dictionary) -> void:
	var st: Dictionary = places["lt.stop"]
	var cg: Dictionary = cv["cargo"]
	for g: String in ["grain", "wax", "plate"]:
		var q := minf(float(cg.get(g, 0.0)), 60.0)
		if q > 0.0:
			q = _put(st, g, q)
			_take(cg, g, q)
			_pay(CHEST, LINE, q * float(PRICE[g]), "the Line's goods")
	for g2: String in ["ore", "fungus"]:
		var q2 := minf(float((st["stock"] as Dictionary).get(g2, 0.0)), 80.0)
		q2 = minf(q2, _room(cg, float(cv["cap_kg"]), float(cv["cap_m3"]), g2))
		q2 = minf(q2, _bal(LINE) / float(PRICE[g2]))     # (no more than the Line can pay for)
		if g2 == "ore":
			q2 = minf(q2, float(cv["ore_left"]))
			cv["ore_left"] = float(cv["ore_left"]) - maxf(q2, 0.0)
		if q2 > 0.0:
			q2 = _take(st["stock"], g2, q2)
			cg[g2] = float(cg.get(g2, 0.0)) + q2
			_pay(LINE, CHEST, q2 * float(PRICE[g2]), "the hold's " + g2)


func _train_out(cv: Dictionary) -> void:
	var cg: Dictionary = cv["cargo"]
	# what could not be handed in goes back south (booked out as it came in)
	for g: String in cg.keys():
		_book("exported", g, float(cg[g]))
	events.append({"t": clock_min, "kind": "train out", "cargo": cg.duplicate()})
	cv["cargo"] = {}
	cv["state"] = "gone"
	cv["arrive"] = _next_train(clock_min + 1.0)


func _kradz_in(cv: Dictionary) -> void:
	cv["state"] = "here"
	cv["leave"] = float(cv["arrive"]) + float(KRADZ_RUN["dwell"])
	var want := float(KRADZ_RUN["target"]) - _hold_stock("ice")
	var q := clampf(want, 0.0, _room({}, float(cv["cap_kg"]), float(cv["cap_m3"]), "ice"))
	cv["cargo"] = {"ice": q} if q > 1.0 else {}
	if q > 1.0:
		_book("imported", "ice", q)
		metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1


func _kradz_tick(cv: Dictionary) -> void:
	var sf: Dictionary = places["lt.shaftfoot"]
	var cg: Dictionary = cv["cargo"]
	var q := minf(float(cg.get("ice", 0.0)), 20.0)
	if q > 0.0:
		q = _put(sf, "ice", q)
		_take(cg, "ice", q)
		_pay(CHEST, KRADZ, q * float(PRICE["ice"]), "the Fellgangs' ice")


func _kradz_out(cv: Dictionary) -> void:
	for g: String in (cv["cargo"] as Dictionary).keys():
		_book("exported", g, float(cv["cargo"][g]))
	cv["cargo"] = {}
	cv["state"] = "gone"
	cv["arrive"] = _next_kradz(clock_min + 1.0)


func _tick_caravans() -> void:
	var tr: Dictionary = caravans[0]
	if str(tr["state"]) == "gone" and clock_min >= float(tr["arrive"]):
		_train_in(tr)
	if str(tr["state"]) == "here":
		if clock_min >= float(tr["leave"]):
			_train_out(tr)
		elif int(clock_min) % 5 == 0:
			_train_tick(tr)
	var kz: Dictionary = caravans[1]
	if str(kz["state"]) == "gone" and clock_min >= float(kz["arrive"]):
		_kradz_in(kz)
	if str(kz["state"]) == "here":
		if clock_min >= float(kz["leave"]):
			_kradz_out(kz)
		elif int(clock_min) % 5 == 0:
			_kradz_tick(kz)


## the audit's serai: the train's stop
func _serai() -> Dictionary:
	return places["lt.stop"]


## the train for the host: at the stop while it is in, sliding in from the south and out again
func train_pose() -> Dictionary:
	var tr: Dictionary = caravans[0]
	if str(tr["state"]) == "here":
		var k_out := clampf((clock_min - (float(tr["leave"]) - 4.0)) / 4.0, 0.0, 1.0)
		return {"visible": true, "dz": 320.0 * k_out * k_out}
	var k_in := clampf((float(tr["arrive"]) - clock_min) / 4.0, 0.0, 1.0)
	return {"visible": k_in < 1.0, "dz": 320.0 * k_in * k_in}


func cart_world(ct: Dictionary) -> Vector3:
	return ct["p3"]


func _cart_follow(c: Dictionary) -> void:
	if int(c["cart"]) < 0:
		return
	var ct: Dictionary = carts[int(c["cart"])]
	var cp := citizen_pos(c)
	var p3: Vector3 = cp["pos3"]
	var yw := float(cp["yaw"])
	ct["p3"] = p3 + Vector3(sin(yw), 0.0, cos(yw)) * 0.9
	ct["pos"] = Vector2(p3.x, p3.z)
	ct["yaw"] = yw


# ================================================================================================================ the hour, the night
func _produce_hour() -> void:
	var h := int(_hour_of(clock_min) + 0.01)
	for id: String in place_ids:
		var p: Dictionary = places[id]
		var rc: Dictionary = p["recipe"]
		# the hands at work here now (KTownWork's rule: of the place's workers, at WORK there and arrived)
		var hands: Array = []
		for w_id: Variant in p["workers"]:
			hands.append(_cit(str(w_id)))
		var n_present: float = float(KTownWork.present_weighted(hands, clock_min).get(id, 0.0))
		var kind := str(p["kind"])
		if kind == "fans" and n_present > 0.0:
			var w := _take(p["stock"], "wax", WAX_HR)
			lamps_lit = w >= 0.5 * WAX_HR
			if w > 0.0:
				_book("consumed", "wax", w)
			_short("wax", WAX_HR - w)
		if kind == "shop" and n_present > 0.0:
			var pl := _take(p["stock"], "plate", PLATE_HR * n_present)
			if pl > 0.0:
				_book("consumed", "plate", pl)
			_short("plate", PLATE_HR * n_present - pl)
		if rc.is_empty() or n_present <= 0.0:
			continue
		# each hand weighed by its efficiency (the meters' band)
		var eff: float = float(KTownWork.present_weighted(hands, clock_min, "WORK", KTownWork.KEYS,
			func(c: Dictionary) -> float: return float(needs.call("efficiency", c, clock_min))).get(id, 0.0))
		var k: float = KTownWork.rate(gov_k, id)
		k *= float(crisis.call("factor", kind, clock_min))
		var cl := "beds" if kind == "beds" else ("vein" if kind == "vein" else "")
		if cl != "" and strikes.has(cl) and clock_min < float(strikes[cl]["until"]):
			k *= 1.0 - float(strikes[cl]["share"])
		# the registry's lines on the hands present, at their mean efficiency; in the dark when the lamps have no wax
		if p.has("lines"):
			var r: Dictionary = KTownLines.run(p, int(n_present), {"now_h": clock_min / 60.0, "k": k * eff / n_present,
				"space": {"indoor": true, "windows": 0, "light": lamps_lit}, "table": _reg.call("table"), "dens": LtGoods.KG_M3,
				"diag": metrics["line_diag"], "batches": metrics["batches"]})
			for g_l: String in (r["made"] as Dictionary):
				_book("made", g_l, float(r["made"][g_l]))
			continue
		# (the cistern) each hand present draws the worker-hour's water at its own efficiency (the meters' band)
		for g_out: String in (rc["out"] as Dictionary).keys():
			var out := eff * float(rc["out"][g_out]) * KTownWork.per_hour(rc) * k
			var q := _put(p, g_out, out)
			if q > 0.0:
				_book("made", g_out, q)
	# the ice melts in the stores and at the shaft's foot
	for id2: String in ["lt.stores", "lt.shaftfoot"]:
		var m := _take(places[id2]["stock"], "ice", ICE_MELT_DAY / 24.0 * 0.5)
		if m > 0.0:
			_book("spoiled", "ice", m)
	# the bell at each turn
	for tn: String in TURNS.keys():
		if h == int(TURNS[tn]):
			turns_rung.append({"t": clock_min, "turn": tn, "at_work": _at_work()})
			metrics["bells"] = int(metrics["bells"]) + 1


func _at_work() -> int:
	var n := 0
	var by: Dictionary = KTownWork.present_by_place(citizens, clock_min)
	for pid: Variant in by:
		n += int(by[pid])
	return n


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var recipes := {}
	for id: String in place_ids:
		var rc: Dictionary = (places[id] as Dictionary)["recipe"]
		if not rc.is_empty():
			recipes[id] = {"out": (rc["out"] as Dictionary).keys()}
	var pos := {}
	for id2: String in place_ids:
		var st: Dictionary = (places[id2] as Dictionary)["stock"]
		for g: String in st.keys():
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
	for ct_v: Variant in carts:
		for g2: String in ((ct_v as Dictionary)["load"] as Dictionary).keys():
			pos[g2] = float(pos.get(g2, 0.0)) + float((ct_v as Dictionary)["load"][g2])
	gov_k = governor.call("look", clock_min, books, recipes, {}, func(g: Variant) -> float: return float(pos.get(g, 0.0)), STOCK_POLICY,
		func(g: Variant) -> float: return float(G2_EATS.get(str(g), 0.0)))


## the night's rot (once no one is eating that minute: the audit's rule that a good used is used where someone eats), the
## market's takings to the chest, the wages, the unrest's day
func _night() -> void:
	var cold: Array = [places["lt.stores"]["stock"]]
	var warm: Array = []
	for id: String in place_ids:
		if id != "lt.stores" and not ((places[id] as Dictionary)["stock"] as Dictionary).is_empty():
			warm.append((places[id] as Dictionary)["stock"])
	var st: Dictionary = places["lt.stores"]["stock"]
	var rot: Dictionary = KTownSpoil.night(cold, SPOIL, {"whole": false, "keep": KEEP,
		"draw": func(by: Variant, n: Variant) -> float: return _take(st, str(by), float(n)),
		"stock_of": func(by: Variant) -> float: return float(st.get(str(by), 0.0))})
	for g: Variant in rot:
		if str(g) == "kept":
			var kept: Dictionary = rot["kept"]
			if float(kept.get("ice", 0.0)) > 0.0:
				_book("spoiled", "ice", float(kept["ice"]))
			continue
		_book("spoiled", str(g), float(rot[g]))
	var rot2: Dictionary = KTownSpoil.night(warm, SPOIL, {"whole": false})
	for g2: Variant in rot2:
		_book("spoiled", str(g2), float(rot2[g2]))


func _end_of_day() -> void:
	# the market's takings past its float to the chest, then a wage a worker into its household's purse
	var earners: Array = []
	for c_v: Variant in citizens:
		if str((c_v as Dictionary)["work"]) != "":
			earners.append(str(_hh(c_v)["purse"]))
	metrics["wage"] = maxf(0.0, KTownMoney.day_close(kmoney, [TILL], CHEST, earners, {"float": 10.0, "cap": 2.0, "reserve": 300.0}))
	# THE UNREST: the hold's happiness pool, all and by trade; the day's shortfalls
	var pool := {}
	var n := {}
	for c3_v: Variant in citizens:
		var c3: Dictionary = c3_v
		if str(c3["age"]) == "child":
			continue
		var hp := float(needs.call("happiness", c3, clock_min))
		for k: String in ["all", str(c3["cls"])]:
			if k == "":
				continue
			pool[k] = float(pool.get(k, 0.0)) + hp
			n[k] = int(n.get(k, 0)) + 1
	for k2: Variant in pool:
		pool[k2] = float(pool[k2]) / float(n[k2])
	var day := int(floor(clock_min / 1440.0))
	var ev: Array = unrest.call("midnight", day, pool, _short_day.duplicate(), Callable(self, "_ask_g2"))
	_short_day = {}
	for e_v: Variant in ev:
		var e: Dictionary = e_v
		events.append({"t": clock_min, "kind": "unrest " + str(e["kind"]), "e": e})
		match str(e["kind"]):
			"mood":
				for c4_v: Variant in citizens:
					var c4: Dictionary = c4_v
					if (e["keys"] as Array).has("all") or (e["keys"] as Array).has(str(c4["cls"])):
						needs.call("add_mod", c4, float(e["n"]), float(e["days"]), str(e["why"]), clock_min)
			"strike":
				strikes[str(e["key"])] = {"until": clock_min + float(e["days"]) * 1440.0, "share": float(e["share"])}


## the Union's answer to a demand for goods: the gap station sends what it has on the next train
func _ask_g2(goods: Dictionary) -> Dictionary:
	var sent := {}
	var tr: Dictionary = caravans[0]
	if not tr.has("extra"):
		tr["extra"] = {}
	for g: Variant in goods:
		var q := minf(float(goods[g]), float(G2_STOCK.get(str(g), 0.0)))
		if q > 0.0:
			sent[g] = q
			(tr["extra"] as Dictionary)[g] = float((tr["extra"] as Dictionary).get(g, 0.0)) + q
	return sent


## a demand for a new ruler: the loj's own to grant. It summons the hold to the hall that evening (or the next), and the new steward
## is chosen there by show of hands (the hands counted while that meeting sits: `steward_hands`)
func _elect_steward(D: Dictionary) -> bool:
	var day := int(floor(clock_min / 1440.0))
	var at := day * 1440.0 + 18.0 * 60.0
	if at - clock_min < float(meetings.get("call_min")) + 60.0:
		at += 1440.0
	var start: float = meetings.call("summon", "steward", "the steward's meeting", at, 2.0,
		{"why": str(D.get("id", "")), "cheer": 4.0, "days": 4.0})
	stewards.append({"t": clock_min, "day": day, "demand": str(D.get("id", "")), "meeting": start, "hands": 0})
	return true


## the hands each steward's election drew (read off its meeting)
func steward_hands() -> Array:
	var out: Array = []
	for s_v: Variant in stewards:
		var s: Dictionary = s_v
		var r: Dictionary = meetings.call("held_at", float(s["meeting"]))
		s["hands"] = int(r.get("hands", 0))
		out.append(s.duplicate())
	return out


func _on_turn_during(c: Dictionary, a: float, b: float) -> bool:
	if str(c["turn"]) == "" and str(c["role"]) != "keeper":
		return false
	# (and the turn about to go down: asleep before it, or eating before it, it keeps its rest)
	for t: float in [a, (a + b) * 0.5, b - 1.0, b + 60.0, b + 150.0]:
		var B := _block_at(c, t)
		if str((c["sched"] as Array)[B[0]][1]) in ["WORK", "PAIL"] and (t < b or str(c["turn"]) != ""):
			return true
	return false


## the blight: the dark beds' fungus dies back for `days` (the crisis the page's plan names: PLAN.md 1.2)
func start_blight(days: float) -> void:
	start_crisis("blight", days)


## a crisis by kind (KTownCrisis: the blight, the flood, the fever): its works' output cut while it lasts, the hold's mood
## lowered for as long
func start_crisis(kind: String, days: float) -> Dictionary:
	var r: Dictionary = crisis.call("start", kind, clock_min, days)
	if r.is_empty():
		return r
	for c_v: Variant in citizens:
		if str((c_v as Dictionary)["age"]) != "child":
			needs.call("add_mod", c_v, float(r["mood"]), days + 2.0, str(r["name"]), clock_min)
	events.append({"t": clock_min, "kind": "crisis", "id": r["id"], "name": r["name"], "days": days})
	return r


func _call_meeting(M: Dictionary) -> void:
	var n := 0
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["age"]) == "child":
			continue
		# the turn at work keeps the hold running (the beds, the vein, the posts): the meeting is the off-turns' and the
		# elders'; a worker whose turn covers the meeting's hours stays at work
		if _on_turn_during(c, float(M["start"]), float(M["until"])):
			continue
		c["called"] = str(M["id"]) + str(M["start"])
		if float(M.get("cheer", 0.0)) > 0.0:
			needs.call("add_mod", c, -float(M["cheer"]), float(M["days"]), str(M["name"]), clock_min)
		n += 1
		# those at a task (not on their way) leave it now; those walking go when they get there (their errands dropped)
		if clock_min < float(c["t1"]) and str(c["act"]) in ["BUY", "WATER", "BATHE", "SOCIALIZE", "PLAY"]:
			c["plan"] = []
		if clock_min >= float(c["t1"]):
			c["plan"] = []
			if str(c["role"]) == "hauler" and int(c["cart"]) >= 0:
				continue
			_choose_task(c)
	M["called"] = n
	events.append({"t": clock_min, "kind": "meeting called", "id": M["id"], "called": n})


# ================================================================================================================ the clock
func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm: float = minf(SLICE_MIN, left)
		_slice(dtm)
		left -= dtm


func _slice(dtm: float) -> void:
	clock_min += dtm
	_used_now = false
	var M: Dictionary = meetings.call("call_due", clock_min)
	if not M.is_empty():
		_call_meeting(M)
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		var act := str(c["act"])
		var walking := clock_min < float(c["t1"])
		needs.call("advance", c, dtm, "WALK" if walking else act, float(c["labour"]) if act == "WORK" and not walking else 0.0, c["rate"])
		metrics["person_min"] = float(metrics["person_min"]) + dtm
		if walking:
			metrics["walk_min"] = float(metrics["walk_min"]) + dtm
		if clock_min >= float(c["task_end"]):
			_complete(c)
		if int(c["cart"]) >= 0:
			_cart_follow(c)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
		var sit: Dictionary = meetings.call("sitting", clock_min)
		if not sit.is_empty():
			var k := 0
			for c2_v: Variant in citizens:
				if str((c2_v as Dictionary)["act"]) == "MEET" and str((c2_v as Dictionary)["place"]) == "lt.loj-hall" and clock_min >= float((c2_v as Dictionary)["t1"]):
					k += 1
			meetings.call("hands", clock_min, k)
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_spoil_due = true
		_end_of_day()
	_tick_caravans()
	if _spoil_due and not _used_now:
		_spoil_due = false
		_night()


func jump_to(day: float, hour: float) -> void:
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		c["plan"] = []
		_choose_task(c)
		_arrive_now(c)


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var target: float = day * 1440.0 + hour * 60.0
	var was := clock_min
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - was) > 1e-7
	if time_moves and dt > 1e-4 and clock_min - was < 5.0:
		_mps = lerpf(_mps, (clock_min - was) / dt, 0.1)
	_acc_embody += dt
	_update_embodiment(viewer_pos, dt, _acc_embody >= EMBODY_EVERY)
	if _acc_embody >= EMBODY_EVERY:
		_acc_embody = 0.0


# ================================================================================================================ poses
## where a citizen is now: {pos (x, z), pos3, yaw, moving, outdoor (on the hold's ways, not in a room), drawn, seat ...}
func citizen_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var p: Dictionary = places.get(str(c["place"]), {})
	var path: Array = c["path"]
	if t < float(c["t1"]) and path.size() >= 2:
		var s: float = (t - float(c["t0"])) * float(c.get("m_min", walk_m_min))
		var acc := 0.0
		for i in range(path.size() - 1):
			var a: Vector3 = path[i]
			var b: Vector3 = path[i + 1]
			var sl: float = a.distance_to(b)
			if acc + sl >= s:
				var q: Vector3 = a.lerp(b, (s - acc) / maxf(sl, 1e-6))
				var d := Vector2(b.x - a.x, b.z - a.z)
				var yw := atan2(d.x, d.y) if d.length() > 1e-4 else 0.0
				return {"pos": Vector2(q.x, q.z), "pos3": q, "yaw": yw, "moving": true, "outdoor": true, "drawn": true}
			acc += sl
	var spot: Vector3 = c["spot"]
	var home := str(p.get("kind", "")) == "home"
	var out := {"pos": Vector2(spot.x, spot.z), "pos3": spot, "yaw": float(int(c["seed"]) % 360) * 0.0174533, "moving": false,
		"outdoor": bool(p.get("outdoor", false)), "drawn": not home}
	if c.has("seat") and seats != null:
		out["seat"] = str(c["seat"])
		out["purpose"] = str(c.get("seat_for", "sit"))
		out["sat_t"] = (t - float(c["t1"])) / maxf(_mps, 1e-4)
		out["yaw"] = float(seats.call("facing", str(c["seat"])))
	elif str(c["act"]) in ["WORK", "PAIL", "MOURN"] and not p.is_empty():
		var near: Vector3 = p["door3"]
		var words: Array = WORK_PIECES.get(str(p["kind"]), [])
		if not words.is_empty():
			var pcs: Array = hold.call("pieces_of", str(p["id"]), words)
			if not pcs.is_empty():
				var f: Dictionary = pcs[int(c["i"]) % pcs.size()]
				near = Vector3(float(f["x"]), float(f["y"]), float(f["z"]))
		var dd := Vector2(near.x - spot.x, near.z - spot.z)
		if dd.length() > 0.05:
			out["yaw"] = atan2(dd.x, dd.y)
	elif str(c["act"]) in HAND_ACTS and not p.is_empty():
		var dd2 := Vector2((p["door3"] as Vector3).x - spot.x, (p["door3"] as Vector3).z - spot.z)
		if dd2.length() > 0.05:
			out["yaw"] = atan2(dd2.x, dd2.y)
	return out


## two people standing still on the hold's ways within r of each other (3D: the decks are stacked)
func stacked_pairs(r: float = 0.6) -> int:
	var pts: Array = []
	for c_v: Variant in citizens:
		var cp := citizen_pos(c_v)
		if bool(cp["outdoor"]) and not bool(cp["moving"]):
			pts.append(cp["pos3"])
	var n := 0
	for i in range(pts.size()):
		for j in range(i + 1, pts.size()):
			if (pts[i] as Vector3).distance_to(pts[j]) < r:
				n += 1
	return n


func seat_report() -> Dictionary:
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
			if (c["spot"] as Vector3).distance_to(c["bed"]) > 0.5:
				n += 1
	return n


# ================================================================================================================ the market
func shop_record(_pid: String = "") -> Dictionary:
	var m: Dictionary = places["lt.market"]
	var stk: Dictionary = m["stock"]
	var ln: Dictionary = KTownMoney.shop_lines(["fungus", "grain"], stk, func(g: String) -> float: return float(PRICE[g]),
		{"markup": MARKUP, "buys": SHOP_BUYS, "listed": "all", "room": func(g: String) -> float: return room_for("lt.market", g),
		"item": func(g: String) -> String: return "loj_" + g})
	_shop = KTownMoney.shop_open(kmoney, _shop, {"id": "lt.market", "name": "the island market", "keeper": "the market's traders",
		"till": TILL, "currency": CURRENCY, "stock": stk, "prices": ln["prices"], "buys": ln["buys"], "room": ln["room"], "items": ln["items"]})
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


func book_player_trade(kind: String, good: String, n: int) -> void:
	KTownMoney.book_trade(_book, kind, good, n)
	metrics["player_trades"] = int(metrics["player_trades"]) + 1


# ================================================================================================================ the HUD
func hud_line() -> String:
	var walk := 100.0 * float(metrics["walk_min"]) / maxf(1.0, float(metrics["person_min"]))
	var hap := 0.0
	var n := 0
	for c_v: Variant in citizens:
		if str((c_v as Dictionary)["age"]) != "child":
			hap += float(needs.call("happiness", c_v, clock_min))
			n += 1
	var stage := str((unrest.get("stage") as Dictionary).get("all", "calm"))
	var tr: Dictionary = caravans[0]
	return "%d people, %d at work, %.0f%% of their time walking; mash in the stores %.0f kg; content %.0f, %s; the train %s" % [
		citizens.size(), _at_work(), walk, float((places["lt.stores"]["stock"] as Dictionary).get("fungus", 0.0)), hap / maxf(1.0, float(n)), stage,
		"at the stop" if str(tr["state"]) == "here" else "on the Line"]


# ================================================================================================================ the crowd
func _configure_pool() -> void:
	# the workers' places: who works where (the C7 check reads them)
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["work"]) != "" and places.has(str(c["work"])):
			((places[c["work"]] as Dictionary)["workers"] as Array).append(c["id"])
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var tiers := ["crew", "crew", "crew", "crew", "fixer", "crew", "crew", "steward", "crew", "bookman"]
	for i in range(POOL_N):
		var tier: String = tiers[i % tiers.size()]
		specs.append({"id": "LojTwenny_%02d" % i, "people": "tungang", "tier": tier, "body": "mpfb_male" if i % 2 == 0 else "mpfb_female",
			"seed": 7100 + i * 37, "group": tier, "schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, 1.8, 400), 5.0)]}})
		_pool_groups[i] = tier
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)


func _tier_of(c: Dictionary) -> String:
	match str(c["role"]):
		"fixer":
			return "fixer"
		"stoord":
			return "steward"
		"keeper":
			return "bookman"
	return "crew"


## WHO A CITIZEN IS: name, body, temper and skills (krator/sim/town/kperson.gd), the same each time
func person(ci: int) -> Dictionary:
	var c: Dictionary = citizens[ci]
	var parents: Array = []
	if str(c["age"]) == "child":
		for id: String in (_hh(c)["members"] as Array):
			var q := _cit(id)
			if str(q["age"]) != "child" and parents.size() < 2:
				parents.append(person(int(q["i"])))
	var facts := {"id": c["id"], "born": "%s/%s" % [c["berth"], c["slot"]], "age": c["age"], "people": "tungang", "tier": _tier_of(c),
		"body": "mpfb_male" if _h(absi(str(c["berth"]).hash()) % 100003, 9, str(c["slot"]).hash() % 1009) < 0.5 else "mpfb_female"}
	return KPerson.of("loj_twenny", facts, parents)


func _look_of(id: String) -> Dictionary:
	return KPerson.look(person(int(_cit(id)["i"])))


func _update_embodiment(viewer: Vector3, dt: float, reassign: bool) -> void:
	if crowd == null:
		return
	var npcs: Array = crowd.get("npcs")
	if reassign:
		var cands: Array = []
		for c_v: Variant in citizens:
			var c: Dictionary = c_v
			if str(c["age"]) == "child":
				continue                             # (child bodies are owed: the crowd's are grown)
			var cp := citizen_pos(c)
			if not bool(cp["drawn"]):
				continue
			var d: float = (cp["pos3"] as Vector3).distance_to(viewer)
			if d < EMBODY_RADIUS:
				cands.append([d, c["id"]])
		cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		_slot_to_cit = crowd.call("deal", _slot_to_cit, cands, range(npcs.size()))
		metrics["rigged"] = _slot_to_cit.size()
	for i: int in _slot_to_cit.keys():
		if i >= npcs.size():
			continue
		var e: Dictionary = npcs[i]
		var c2 := _cit(str(_slot_to_cit[i]))
		if c2.is_empty():
			continue
		var cp2 := citizen_pos(c2)
		e["exact_y"] = true
		if cp2.has("seat") and seats != null:
			var sid := str(cp2["seat"])
			var fr: Dictionary = seats.call("frame", sid, str(cp2["purpose"]), maxf(float(cp2["sat_t"]), 9.0) if not time_moves else float(cp2["sat_t"]))
			e["world_pos"] = fr["pos"]
			e["yaw"] = float(fr["yaw"])
			e["moving"] = false
			e["idle_clip"] = str(fr["clip"])
			continue
		e["world_pos"] = cp2["pos3"]
		e["yaw"] = float(cp2["yaw"])
		e["moving"] = bool(cp2["moving"]) and time_moves
		e["idle_clip"] = "idle"
	crowd.call("step_external_pool", dt, viewer, crowd.call("stand_for", _slot_to_cit, _look_of))
