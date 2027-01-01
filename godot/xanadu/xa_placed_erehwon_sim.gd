extends "res://erewhon/er_sim_layer.gd"
## Erehwon City's sim in the open world (the owner, 2026-12-24: "the whole city"): Erewhon's own town sim
## (erewhon/er_sim_layer.gd: its chain of choice, porters, works on the registry, money, governor) run on the city the open
## world draws (data/erehwon-city/town-laid.json: 1,524 buildings, a census of 33,588). A person for every bed the houses are
## drawn with, about 15,000; the rest of the census is kept as totals (`rest`, KTownAbstract).
##
## What is the city's own here, and not the small town's:
##   ROLES      what its buildings are in its life, by their piece without its variant ("xa_mid_a~badgir" is xa_mid_a)
##   depots     the district markets, chosen so that nearly every house has one within DEPOT_R: food and the works' goods
##              land there, a lake barge at the quays and a pack train by road at the rest (SUPPLIERS), and the porters
##              carry on from there to the shops and works round it
##   time       15,000 people are not asked every frame: a person's needs are drained when its task ends, tasks end off a
##              list by the minute (_due), the figures drawn are those near the eye, and in play all of it keeps to
##              TICK_MS a frame (what does not fit waits for the next)
## The food is the lake towns' for now (the owner: its books are not balanced till the rest of the kingdom is there; farms
## round the city and a hamlet or two upland are to come, each a row in SUPPLIERS).

const KTownAbstract := preload("res://krator/sim/town/ktown_abstract.gd")
const KWalk := preload("res://krator/sim/town/ktown_walk.gd")

const HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX"], "hours": [0, 24], "posts": 0}
## a great house keeps servants: the only houses with posts
const GREAT_HOUSE := {"kind": "house", "acts": ["SLEEP", "EAT", "RELAX", "WORK"], "hours": [0, 24], "posts": 6}
const GREAT := ["xa_rich_a", "xa_rich_b", "xa_rich_c", "xa_atl_rich", "xa_andean_rich", "qb_row_rich", "qb_court_house", "ds_jabal_mansion_stepped",
	"vern_factor_house", "vern_merchant_tower"]
const SHRINE := {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 1, "outdoor": true}
const TEMPLE := {"kind": "temple", "acts": ["SOCIALIZE", "RELAX", "WORK"], "hours": [5, 22], "posts": 14}
const OFFICE := {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 19], "posts": 16}
const GUILD := {"kind": "court", "acts": ["WORK", "SOCIALIZE"], "hours": [7, 20], "posts": 12}
## works whose goods the city does not count yet (no clay, ore, lacquer or coin among its goods): hands at posts, nothing made
const YARD := {"kind": "yard", "acts": ["WORK"], "hours": [6, 18], "posts": 12}
const YARD_OUT := {"kind": "yard", "acts": ["WORK"], "hours": [6, 18], "posts": 16, "outdoor": true}
const GUARD := {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 4, "outdoor": true}
const FOOD_SHOP := {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 3, "shop": ["grain", "fruit", "fish", "tea", "salt"]}
const ROLES := {
	"xa_quay": {"kind": "harbour", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [5, 21], "outdoor": true, "shop": ["fish"], "lines": [["fish", 16, "fishing_stage", "hand"]]},
	"xa_harbour_quay": {"kind": "market", "acts": ["BUY", "SOCIALIZE", "WORK"], "hours": [5, 22], "posts": 12, "outdoor": true, "shop": ["fish", "salt", "mats", "pottery"]},
	"xa_shops_palopo": FOOD_SHOP, "qb_shop_row": FOOD_SHOP, "xa_scrap_bazaar": FOOD_SHOP, "ds_jabal_bazaar_gate": FOOD_SHOP,
	"ds_jabal_spice_khan": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [7, 20], "posts": 3, "shop": ["saffron", "tea", "cacao", "salt"]},
	"vern_warehouse": {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 6, "store": true},
	"xa_scrap_store": {"kind": "store", "acts": ["WORK"], "hours": [6, 20], "posts": 4, "store": true},
	"xa_orchard_plot": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "outdoor": true, "shop": ["fruit"], "lines": [["orchard", 6, "field", "hand"]]},
	"xa_apiary": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "outdoor": true, "shop": ["honey"], "lines": [["hives", 2, "apiary", "hand"]]},
	"qb_hostel": {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "shop": ["grain", "fruit"]},
	"xa_customs_house": OFFICE, "xa_governor": OFFICE, "xa_cit_chancellor": OFFICE, "xa_cit_vizier": OFFICE, "xa_cit_mines": OFFICE, "xa_mint_hall": OFFICE,
	"xa_guild_gold": GUILD, "xa_guild_alch": GUILD, "xa_guild_mason": GUILD, "xa_guild_mine": GUILD, "xa_scrap_guild_hall": GUILD, "xa_scrap_guild_salvage": GUILD,
	"xa_cit_kitchens": {"kind": "yard", "acts": ["WORK"], "hours": [5, 21], "posts": 10},
	"xa_prison": {"kind": "guard", "acts": ["WORK"], "hours": [0, 24], "posts": 8},
	"xa_cit_temple": TEMPLE, "xa_monastery": TEMPLE, "xa_monastery_white": TEMPLE, "xa_monastery_violet": TEMPLE, "xa_temple_palopo": TEMPLE,
	"xa_temple_town": TEMPLE, "xa_temple_chapel": TEMPLE, "xa_lhakhang": TEMPLE,
	"xa_wayside_shrine": SHRINE, "qb_chorten": SHRINE, "qb_wheel_house": SHRINE, "xa_wheel_house": SHRINE, "qb_kora_arcade": SHRINE, "vern_shrine_small": SHRINE,
	"ds_vil_shade_loggia": SHRINE, "ds_vil_saqiya_well": SHRINE, "ds_jabal_call_tower": SHRINE,
	"xa_kiln_yard": YARD_OUT, "xa_quarry_yard": YARD_OUT, "xa_drydock": YARD_OUT, "xa_slipway": YARD_OUT, "xa_corral": YARD_OUT,
	"xa_lacquer_works": YARD, "xa_generator": YARD, "xa_watermill": YARD, "xa_windmill": YARD, "xa_dairy": YARD, "xa_scrap_silos": YARD, "xa_scrap_tower": YARD,
	"xa_lighthouse": {"kind": "yard", "acts": ["WORK"], "hours": [0, 24], "posts": 2},
	"xa_palace_gate": GUARD, "xa_slate_gate": GUARD, "xa_slate_bastion": GUARD,
}
## the town's nineteen workshops, turn about: what each runs
const WORKSHOPS := [["tools", "forge"], ["silk_cloth", "loom"], ["dyed_cloth", "dye_vat"]]
const WORKSHOP_SHOP := {"tools": "tools", "silk_cloth": "silk-cloth", "dyed_cloth": "dyed-cloth"}
## drawn, but no place anyone goes to
const NO_PLACE := ["xa_slate_wall", "xa_bridge"]
## the gardens' tiles people sit and talk among
const GARDEN_SEATS := ["xa_garden_walk", "xa_brick_court", "xa_star_court"]
const GARDEN_CELL := 48.0

## a district market: any of these may be one, chosen by the people within DEPOT_R it is the first to reach
const DEPOT_KEYS := ["xa_shops", "xa_shops_palopo", "xa_shop_turk_a", "xa_shop_turk_b", "qb_shop_row", "xa_granary", "xa_harbour_warehouse", "xa_warehouse",
	"vern_warehouse", "xa_scrap_store", "xa_scrap_bazaar", "xa_caravanserai", "xa_serai", "qb_hostel", "ds_jabal_bazaar_gate", "xa_workshop", "xa_teahouse",
	"xa_orchard_plot", "xa_guild_mason", "xa_guild_alch", "xa_guild_mine", "xa_kiln_yard", "xa_dairy", "xa_cit_kitchens"]
const DEPOT_R := 260.0
const DEPOT_LEAST := 60              # people a further one must be the first to reach
const DEPOT_MAX := 40
const DEPOT_ROOM_KG := 1500.0        # of containers, at least
const DEPOT_POSTS := 20
const DEPOT_DAYS := 1.7              # of its district's food held
## a kilo a head a day by food: two meals of MEAL
const DIET := {"grain": 0.42, "salted-fish": 0.10, "fish": 0.08, "fruit": 0.10}

## who sends what, and how it comes: each district market is served daily by the first supplier whose way in fits it. The
## lake towns' barges to the quays, their pack trains by the highway or the South March to the rest. A farm belt or an
## upland hamlet is a row here: the point its road comes in at, and what it can send (kg a day, over all its markets)
const SUPPLIERS := [
	{"id": "lake", "name": "a lake towns' barge", "by": "barge", "sends": INF},
	{"id": "highway", "name": "a lake towns' pack train", "by": "train", "gate": Vector2(1160, -24), "z": [-INF, 330.0], "sends": INF},
	{"id": "march", "name": "an upland pack train", "by": "train", "gate": Vector2(18, 1180), "z": [330.0, INF], "sends": INF},
]
const BARGE_KG := 8000.0
const TRAIN_BEASTS_MAX := 12
const CV_PURSE := 260.0
const STAY_MIN := 180.0

const TICK_MS := 4.0
const SCAN_N := 700                  # people looked over a frame for who is near the eye
const COMMUTE_M := 230.0             # a post is dealt within this of home, on the flat and CLIMB a metre climbed
const COMMUTE_WAY_M := 330.0         # and by the streets
const ROUND_M := 515.0               # a porter's round from the market, by the streets (JOB_M, two hours)
const CLIMB := 5.0

var census := 0
var rest: RefCounted = null          # the census past the drawn beds, as totals (KTownAbstract)
var depots: Array = []               # the district markets' place ids
var depot_of := {}                   # place id -> its district's market
var target := {}                     # depot id -> {good: kg it is filled to}
var supply := {}                     # depot id -> {by, route, hour, name}
var jobs := {}                       # depot id -> the loads wanted out of it, oldest first
var budget_ms := INF                 # a frame's share in play (tick_frame); a test's step_minutes runs all that is due

var _lived_off := 0.0                # the clock's jumps: minutes nobody lived through
var _buckets := {}                   # minute -> the people whose task may end in it
var _next_key := 0
var _chores: Array = []              # the hour's work still to do, [name, call]
var _t_end := INF                    # (usec) this frame's share is spent
var _workers: Array = []
var _served: Array = []              # the places a market fills, and the next of them to look at
var _near_ids := {}
var _scan_at := 0
var _out_n := 0
var _moved: Array = []


static func base_key(k: String) -> String:
	return k.get_slice("~", 0)


## the town and its ground as the sim reads them (`laid`; `meta`, `height_at`), from the city's laid plan
class Town extends RefCounted:
	var laid := {}


class Ground extends RefCounted:
	var meta := {}
	var fn := Callable()
	func height_at(x: float, z: float) -> float:
		return float(fn.call(x, z))


## [town, ground] over the city's plan and the ground it stands on (height_fn in the town's frame)
static func adapt(plan: Dictionary, height_fn: Callable, px: Array = []) -> Array:
	var T := Town.new()
	T.laid = plan.duplicate()
	var datum := float((plan.get("frame", {}) as Dictionary).get("datum_m", -520.0))
	var lots: Array = []
	var tiles: Array = []
	for L_v: Variant in (plan.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		if bool(L.get("garden", false)):
			tiles.append(L)
			continue
		if NO_PLACE.has(base_key(str(L["key"]))):
			continue
		L["y"] = datum + float(L.get("y", 0.0))
		lots.append(L)
	T.laid["lots"] = lots
	T.laid["garden_tiles"] = tiles
	var G := Ground.new()
	G.fn = height_fn
	G.meta = {"lake": {"level_m": float((plan.get("frame", {}) as Dictionary).get("lake_level_m", -520.0))}}
	if not px.is_empty():
		G.meta["px"] = px
	return [T, G]


func _init() -> void:
	walk = KWalk.new(28.0, true)
	opening_treasury = 90000.0
	jump_min = 45.0
	leave_by_door = true
	govern_cfg = GOVERN.duplicate(true)
	for g: String in (govern_cfg["least"] as Dictionary):
		govern_cfg["least"][g] = float(govern_cfg["least"][g]) * 20.0
	govern_policy = {"fish": {"max": 9000.0}}


func setup_steps(p_town: RefCounted, p_ground: RefCounted, day: float, hour: float, p_crowd: Node3D, p_water_root: Node3D = null) -> Array:
	var out: Array = super.setup_steps(p_town, p_ground, day, hour, p_crowd, p_water_root)
	census = int((laid.get("census", {}) as Dictionary).get("people", 0))
	for i in range(out.size()):
		if str(out[i][0]) == "containers_open":
			out.insert(i, ["depots", _choose_depots, "people"])
			break
	# the trains' ways before the people's first tasks, for the hours lived before the start (_warm); their beasts after
	for i in range(out.size()):
		if str(out[i][0]) == "warm":
			out.insert(i, ["supply", _setup_supply, "warm"])
			break
	return out


# ------------------------------------------------------------------------------------------------- the streets
## the ways as laid, 14 m a node; pieces that do not meet are joined where they come nearest (no link across a block, which
## the small town's 56 m joins make: here they would walk people through the houses)
func _build_nav() -> void:
	for w_v: Variant in (laid.get("ways", []) as Array):
		var P: Array = []
		for q: Variant in ((w_v as Dictionary)["pts"] as Array):
			P.append(Vector3(float((q as Array)[0]), 0.0, float((q as Array)[1])))
		for i: int in walk.add_line(P, 14.0, 4.0):
			walk.set_tag(i, _side(nav_pt(i)))
	for r: float in [9.0, 20.0, 36.0, 60.0, 90.0]:
		var comp: PackedInt32Array = walk.pieces()
		var best := {}
		for i in range(walk.size()):
			for j: int in walk.around(walk.pos[i], r):
				if j <= i or comp[i] == comp[j] or walk.tag[i] != walk.tag[j]:
					continue
				# (at the first two radii every near pair of two pieces is a crossing; past them, the one nearest)
				var k := "%d:%d" % [i, j] if r <= 20.0 else "%d:%d" % [mini(comp[i], comp[j]), maxi(comp[i], comp[j])]
				var d: float = walk.pos[i].distance_to(walk.pos[j])
				if not best.has(k) or d < float(best[k][0]):
					best[k] = [d, i, j]
		for k: String in best:
			walk.link(int(best[k][1]), int(best[k][2]))
	metrics["nav_nodes"] = walk.size()


func nearest_nav(p: Vector2) -> int:
	return walk.nearest_cached(_v3(p), [_side(p)])


func _dist(a: Vector2, b: Vector2) -> float:
	return a.distance_to(b) + CLIMB * absf(ground.height_at(a.x, a.y) - ground.height_at(b.x, b.y))


# ------------------------------------------------------------------------------------------------- the places
const RX_SHOP_WARES := {
	"spice_tea_factor": ["saffron", "tea", "cacao", "salt"],
	"grain_chandler": ["grain", "salt", "fruit"],
	"silk_carpet_draper": ["silk", "brocade", "silk-cloth", "dyed-cloth", "mats"],
	"tailor_furrier": ["cloth", "dyed-cloth", "silk-cloth"],
	"goldsmith_changer": ["gold", "saffron", "brocade"],
	"bookseller_scribe": ["tea", "beeswax", "dyed-cloth", "saffron"],
	"baker_tannur": ["grain", "honey", "fruit", "salt"],
	"fruiterer_honey": ["fruit", "honey", "beeswax"],
	"fishmonger": ["fish", "salted-fish", "salt"],
	"apothecary_perfumer": ["honey", "beeswax", "saffron", "tea"],
	"potter_kashi": ["pottery", "salt", "tea"],
	"ironmonger_tack": ["tools", "iron", "charcoal"],
	"reed_mat_weaver": ["mats", "cloth", "pottery"],
	"salvage_moonglass": ["tools", "iron", "pottery"],
}
const RX_WORKSHOP_ROLES := {
	"smithy_forge": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 4, "forge", "hand"]]},
	"fletcher_bowyer": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 3, "forge", "hand"]]},
	"salvage_artificer": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tools"], "lines": [["tools", 3, "forge", "hand"]]},
	"weaver_loom": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["brocade", "silk-cloth"], "lines": [["brocade", 3, "drawloom", "hand"], ["silk_cloth", 2, "loom", "hand"]]},
	"dyeworks": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["dyed-cloth"], "lines": [["dyed_cloth", 4, "dye_vat", "hand"]]},
	"tea_withering": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["tea"], "lines": [["tea", 4, "tea_works", "hand"]]},
	"fermentary_still": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["cacao", "fruit"], "lines": [["cacao", 4, "cacao_press", "hand"]]},
	"boatwright_net": {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": ["fish", "mats"], "lines": [["fish", 4, "fishing_stage", "hand"]]},
	"pottery_kiln": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["pottery", "beeswax"]},
	"lacquer_studio": {"kind": "shop", "acts": ["BUY", "WORK"], "hours": [6, 18], "posts": 4, "shop": ["pottery", "beeswax", "dyed-cloth"]},
}
const KEEP_BASE_KINDS := ["store", "harbour", "market", "temple", "court", "guard", "bath", "palace", "legation", "yard"]


func _role_of(L: Dictionary) -> Dictionary:
	var k := base_key(str(L["key"]))
	if ROLES.has(k) and KEEP_BASE_KINDS.has(str((ROLES[k] as Dictionary).get("kind", ""))):
		return ROLES[k]
	if ROLE.has(k) and KEEP_BASE_KINDS.has(str((ROLE[k] as Dictionary).get("kind", ""))):
		return ROLE[k]
	if L.has("rx_plan"):
		var rxp: Dictionary = L["rx_plan"]
		if str(rxp.get("special", "")) == "":
			var cls: Dictionary = rxp.get("cls", {})
			var rx_role := str(cls.get("role", "residential"))
			if rx_role == "shop":
				var spec := str(cls.get("specialty", "spice_tea_factor"))
				var wares: Array = RX_SHOP_WARES.get(spec, ["grain", "fruit", "fish", "tea", "salt"])
				return {"kind": "shop", "acts": ["BUY", "WORK", "SOCIALIZE"], "hours": [7, 21], "posts": 3, "shop": wares}
			elif rx_role == "workshop":
				var craft := str(cls.get("craft", "smithy_forge"))
				if RX_WORKSHOP_ROLES.has(craft):
					return RX_WORKSHOP_ROLES[craft]
			elif rx_role == "tavern":
				var arch := str(cls.get("archetype", "neighbourhood_tavern"))
				if arch == "caravanserai_inn":
					return {"kind": "serai", "acts": ["SLEEP", "EAT", "DRINK", "WORK", "SOCIALIZE"], "hours": [0, 24], "posts": 6, "store": true, "shop": ["grain", "tea", "fruit", "salt"]}
				elif arch == "grand_samovar_teahouse":
					return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [7, 24], "posts": 4, "shop": ["tea", "cacao", "honey", "fruit"]}
				return {"kind": "tavern", "acts": ["EAT", "DRINK", "SOCIALIZE", "WORK"], "hours": [8, 24], "posts": 4, "shop": ["fish", "salted-fish", "grain", "fruit", "tea"]}
			elif rx_role == "residential" and str(cls.get("wealth", "")) == "rich":
				return GREAT_HOUSE
	if k == "xa_workshop":
		var w: Array = WORKSHOPS[absi(str(L["id"]).hash()) % WORKSHOPS.size()]
		return {"kind": "works", "acts": ["BUY", "WORK"], "hours": [6, 18], "shop": [WORKSHOP_SHOP[w[0]]], "lines": [[w[0], 4, w[1], "hand"]]}
	if ROLES.has(k):
		return ROLES[k]
	if GREAT.has(k):
		return GREAT_HOUSE
	return ROLE.get(k, HOUSE)


func _register_lot(L: Dictionary) -> void:
	super._register_lot(L)
	var p: Dictionary = places[str(L["id"])]
	p["key"] = base_key(str(p["key"]))
	p["by_door"] = true                  # (an open place too: its far side can be nearer a street a terrace down)
	if L.has("rx_plan"):
		var rxp: Dictionary = L["rx_plan"]
		var dw: Array = rxp.get("doors_world", [])
		if not dw.is_empty():
			var dp: Vector3 = (dw[0] as Dictionary)["pos"]
			var dd: Vector3 = (dw[0] as Dictionary).get("dir", Vector3.BACK)
			p["door"] = _standing(Vector2(dp.x + dd.x * 1.1, dp.z + dd.z * 1.1))
		var cls: Dictionary = rxp.get("cls", {})
		var rx_role := str(cls.get("role", ""))
		if str(cls.get("specialty", "")) == "goldsmith_changer":
			p["cash"] = 180.0
		elif rx_role in ["shop", "workshop", "tavern"]:
			p["cash"] = 65.0
	L["people"] = (p["beds"] as Array).size() if bool(p["drawn_beds"]) else 0


## the squares and the gardens (the laid garden tiles by GARDEN_CELL: the walks and courts of one stand for its places,
## with a gardener for every three tiles), and the train halts, one before each road market
func _register_gathering() -> void:
	for fs_v: Variant in (laid.get("focal_squares", []) as Array):
		var fs: Dictionary = fs_v
		var c := Vector2(float(fs["cx"]), float(fs["cz"]))
		var spots: Array = []
		for k in range(16):
			spots.append(c + Vector2.from_angle(TAU * float(k) / 16.0) * float(fs["r"]) * (0.45 if k % 2 == 0 else 0.7))
		_open_place("er.sq." + str(fs["id"]), "square", c, spots, ["SOCIALIZE", "PLAY", "DRINK"], 0, str(fs["name"]))
	if not OS.get_cmdline_user_args().has("--no-two-horns-hq"):
		var th_spots: Array = [Vector2(-702, 30), Vector2(-696, 30), Vector2(-698, 25), Vector2(-704, 26)]
		_open_place("er.hq.two_horns", "square", Vector2(-698.0, 28.0), th_spots, ["SOCIALIZE", "DRINK"], 0, "Two Horns Grand Fondaco Cloister")
		var rd_spots: Array = [Vector2(-670, 78), Vector2(-666, 78), Vector2(-668, 74)]
		_open_place("er.hq.rare_devisers_fondaco", "square", Vector2(-668.0, 78.0), rd_spots, ["SOCIALIZE"], 0, "Rare Devisers D7 Fondaco Court")
	var cells := {}
	for L: Dictionary in (laid["garden_tiles"] as Array):
		var ck := Vector2i(floori(float(L["x"]) / GARDEN_CELL), floori(float(L["z"]) / GARDEN_CELL))
		var c2: Array = cells.get_or_add(ck, [[], 0])
		c2[1] = int(c2[1]) + 1
		if GARDEN_SEATS.has(base_key(str(L["key"]))):
			(c2[0] as Array).append(Vector2(float(L["x"]), float(L["z"])))
	for ck: Vector2i in cells:
		var sp: Array = cells[ck][0]
		if sp.size() < 2:
			continue
		_open_place("er.gd.%d.%d" % [ck.x, ck.y], "shade", sp[sp.size() / 2], sp, ["SOCIALIZE", "RELAX", "WORK"], maxi(1, int(cells[ck][1]) / 3), "the gardens")
	metrics["gardens"] = cells.size()


func _open_place(id: String, kind: String, c: Vector2, spots: Array, acts: Array, posts: int, nm: String) -> void:
	places[id] = {"id": id, "key": id, "name": nm, "kind": kind, "acts": acts, "hours": [5, 23] if kind == "shade" else [0, 24], "posts": posts,
		"outdoor": true, "shop": [], "recipe": {}, "lines": [], "hold": [], "keep": {}, "store": false, "door": c, "centre": c, "beds": [], "spots": spots,
		"by_door": true, "taken": {}, "residents": [], "workers": [], "stock": {}, "cash": 0.0, "is_isle": _side(c) == "isle"}
	place_ids.append(id)


## the district markets: the quays (the barges'), then of DEPOT_KEYS the one that is the first to reach most people, again
## till no other would reach DEPOT_LEAST
func _choose_depots() -> void:
	var homes: Array = []
	var cand: Array = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["is_isle"]):
			continue
		if p.has("lot") and int((p["lot"] as Dictionary)["people"]) > 0:
			homes.append(id)
		if p["key"] in ["xa_quay", "xa_harbour_quay"]:
			depots.append(id)
		elif DEPOT_KEYS.has(str(p["key"])):
			cand.append(id)
	var hy := {}
	for id: String in homes + cand + depots:
		var d: Vector2 = places[id]["door"]
		hy[id] = Vector3(d.x, ground.height_at(d.x, d.y) * CLIMB, d.y)
	var near := func(a: String, b: String) -> bool:
		var u: Vector3 = hy[a]
		var v: Vector3 = hy[b]
		return absf(u.x - v.x) < DEPOT_R and absf(u.z - v.z) < DEPOT_R and Vector2(u.x - v.x, u.z - v.z).length() + absf(u.y - v.y) < DEPOT_R
	var covers := {}
	for id: String in cand:
		covers[id] = homes.filter(func(h: String) -> bool: return near.call(id, h))
	var got := {}
	for id: String in depots:
		for h: String in homes:
			if near.call(id, h):
				got[h] = true
	while depots.size() < DEPOT_MAX:
		var best := ""
		var bn := DEPOT_LEAST - 1
		for id: String in covers:
			var n := 0
			for h: String in covers[id]:
				if not got.has(h):
					n += int(places[h]["lot"]["people"])
			if n > bn:
				bn = n
				best = id
		if best == "":
			break
		# (its room must hold a market's bins: the dairy's took one, and its district walked past it for food)
		if _bins_kg(best) < DEPOT_ROOM_KG:
			covers.erase(best)
			continue
		depots.append(best)
		for h: String in covers[best]:
			got[h] = true
		covers.erase(best)
	_reach_the_far(homes)
	var served := 0
	for h: String in got:
		served += int(places[h]["lot"]["people"])
	metrics["depots"] = depots.size()
	metrics["people_near_a_market"] = served
	for id: String in depots:
		var p: Dictionary = places[id]
		var wares: Array = (p["shop"] as Array).duplicate()
		for g: String in FOOD:
			if not wares.has(g):
				wares.append(g)
		var acts: Array = (p["acts"] as Array).duplicate()
		for a: String in ["BUY", "WORK"]:
			if not acts.has(a):
				acts.append(a)
		p["shop"] = wares
		p["acts"] = acts
		p["hours"] = [5, 22]
		p["store"] = true
		p["posts"] = maxi(DEPOT_POSTS, int(p["posts"]) + 4)
		p["kind_was"] = p["kind"]
		p["kind"] = "depot"          # (what er_goods.gd lays its containers by; "market" from _set_keeps on)
	places_reg.call("add", places[depots[0]])      # (the acts changed: the places' index by act is made again)


func _bins_kg(id: String) -> float:
	var kg := 0.0
	for r: Dictionary in ErGoods.containers(places[id]["lot"], "depot", bool(places[id]["outdoor"]), ground):
		kg += float(r["kg"])
	return kg


## the houses still more than FOOD_WAY_M by the streets from any food (a terrace's wall between: the palace's nearest market is
## 170 m off and two and a half kilometres round): a market in the building that is the nearest to most of them, any but a
## house, a temple or a gate
const FOOD_WAY_M := 400.0
func _reach_the_far(homes: Array) -> void:
	var sells: Array = place_ids.filter(func(id: String) -> bool:
		return not bool(places[id]["is_isle"]) and (places[id]["shop"] as Array).any(func(g: String) -> bool: return FOOD.has(g)))
	sells.append_array(depots)
	var in_way := func(h: String, id: String) -> bool:
		return (places[h]["door"] as Vector2).distance_to(places[id]["door"] as Vector2) < FOOD_WAY_M and _way(h, id) < FOOD_WAY_M
	var far: Array = homes.filter(func(h: String) -> bool: return not sells.any(func(id: String) -> bool: return in_way.call(h, id)))
	metrics["far_from_food_at_first"] = far.size()
	var reach := {}
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["is_isle"]) or not p.has("lot") or depots.has(id) or p["kind"] in ["house", "temple", "guard", "harbour"]:
			continue
		var of: Array = far.filter(func(h: String) -> bool: return in_way.call(h, id))
		if not of.is_empty():
			reach[id] = of
	while depots.size() < DEPOT_MAX and not reach.is_empty():
		var best := ""
		var bn := 0
		for id: String in reach:
			var n := 0
			for h: String in reach[id]:
				n += int(places[h]["lot"]["people"]) if far.has(h) else 0
			if n > bn:
				bn = n
				best = id
		if best == "":
			break
		if _bins_kg(best) >= DEPOT_ROOM_KG:
			depots.append(best)
			far = far.filter(func(h: String) -> bool: return not (reach[best] as Array).has(h))
		reach.erase(best)
	metrics["far_from_food"] = far.size()


func _set_keeps() -> void:
	super._set_keeps()
	# each place's district market, then what each market is filled to: DEPOT_DAYS of its people's food, and half as much
	# again as the shops and works round it keep of the rest
	var need := {}
	for id: String in depots:
		places[id]["kind"] = "market"
		places[id]["keep"] = {}
		need[id] = {}
		jobs[id] = []
	for id: String in place_ids:
		var p: Dictionary = places[id]
		if bool(p["is_isle"]):
			continue
		var at: Vector2 = p["door"]
		var best := id if need.has(id) else ""
		if best == "":
			var bd := INF
			for d_id: String in depots:
				var dd: Vector2 = places[d_id]["door"]
				if at.distance_to(dd) < bd:
					var d := _dist(at, dd)
					if d < bd:
						bd = d
						best = d_id
		if best != id and not (p["keep"] as Dictionary).is_empty() and _way(best, id) > ROUND_M:
			var bw := _way(best, id)
			for d_id2: String in depots:       # (the nearest by the streets, then, of those near enough to be it)
				if at.distance_to(places[d_id2]["door"] as Vector2) < minf(bw, ROUND_M):
					var w := _way(d_id2, id)
					if w < bw:
						bw = w
						best = d_id2
		depot_of[id] = best
		var N: Dictionary = need[best]
		var n := int((p.get("lot", {}) as Dictionary).get("people", 0))
		if n > 0:
			for g: String in DIET:
				N[g] = float(N.get(g, 0.0)) + float(n) * float(DIET[g]) * DEPOT_DAYS
		if best != id and not (p["keep"] as Dictionary).is_empty() and _way(best, id) > ROUND_M:
			p["keep"] = {}                   # (no market's porters reach it: it sells what it makes)
			metrics["past_porters"] = int(metrics.get("past_porters", 0)) + 1
		if best != id and not (p["keep"] as Dictionary).is_empty():
			_served.append(id)
			for g2: String in (p["keep"] as Dictionary):
				if not FOOD.has(g2) or not (p["lines"] as Array).is_empty():
					N[g2] = float(N.get(g2, 0.0)) + 1.5 * float(p["keep"][g2])
	var short_room := 0
	for id: String in depots:
		var p: Dictionary = places[id]
		var kg := 0.0
		var m3 := 0.0
		for g: String in need[id]:
			kg += float(need[id][g])
			m3 += float(need[id][g]) / float(ErGoods.KG_M3[g])
		var f := minf(1.0, 0.85 * minf(float(p["cap_kg"]) / maxf(kg, 1e-6), float(p["cap_m3"]) / maxf(m3, 1e-9)))
		if f < 1.0 / DEPOT_DAYS:
			short_room += 1
		target[id] = {}
		for g: String in need[id]:
			target[id][g] = float(need[id][g]) * f
	metrics["markets_short_of_room"] = short_room       # (those whose containers hold under a day of their district's food)


func _seed_stocks() -> void:
	super._seed_stocks()
	for id: String in depots:
		for g: String in target[id]:
			var lack := float(target[id][g]) - float((places[id]["stock"] as Dictionary).get(g, 0.0))
			if lack > 0.0:
				KTownStore.put(places[id], g, lack, ErGoods.KG_M3)
	var n := census - citizens.size()
	if n > 0:
		var g_rest := {}
		var stock := {}
		for g: String in DIET:
			g_rest[g] = {"kg": 1.0, "m3": 1.0 / float(ErGoods.KG_M3[g])}
			stock[g] = float(n) * float(DIET[g]) * 3.0
		rest = KTownAbstract.new({"id": "erehwon.rest", "name": "the rest of Erehwon City", "people": n, "goods": g_rest, "stock": stock,
			"store": {"cap_kg": float(n) * 4.0, "cap_m3": float(n) * 0.01}, "use": DIET, "spoil": SPOIL, "govern": {"cover": 3.0}})
	metrics["as_totals"] = maxi(0, n)


# ------------------------------------------------------------------------------------------------- the posts
## the posts to the adults nearest them, shortest walk first, none past COMMUTE_M (a climb counts CLIMB times its height). By
## home and place in one-metre steps, not every pair of person and post: 8,000 by 2,000 of those
func _deal_posts(isle: bool, posts: Array) -> void:
	var open := {}
	for id: String in posts:
		open[id] = int(open.get(id, 0)) + 1
	posts.clear()
	var by_home := {}
	for c: Dictionary in citizens:
		if bool(c["is_isle"]) == isle and str(c["age"]) == "adult" and str(c["work"]) == "":
			(by_home.get_or_add(str(c["home"]), []) as Array).append(c)
	var steps := {}
	var h_at := {}
	for id: String in open:
		var d: Vector2 = places[id]["door"]
		h_at[id] = ground.height_at(d.x, d.y)
	for h: String in by_home:
		var hd: Vector2 = places[h]["door"]
		var hh: float = ground.height_at(hd.x, hd.y)
		for id: String in open:
			var m := hd.distance_to(places[id]["door"] as Vector2)
			if m < COMMUTE_M:
				m += CLIMB * absf(hh - float(h_at[id]))
				if m < COMMUTE_M:
					(steps.get_or_add(int(m), []) as Array).append([h, id])
	var dealt := 0
	for m in range(int(COMMUTE_M) + 1):
		for pr: Array in steps.get(m, []):
			var who: Array = by_home[pr[0]]
			if who.is_empty() or int(open[pr[1]]) <= 0 or _way(pr[0], pr[1]) > COMMUTE_WAY_M:
				continue                     # (near on the flat, far by the streets: a terrace wall between)
			# (one of a house a pass at a near place, so a barracks does not take every post of the shop next door)
			while not who.is_empty() and int(open[pr[1]]) > 0:
				(who.pop_back() as Dictionary)["work"] = pr[1]
				open[pr[1]] = int(open[pr[1]]) - 1
				dealt += 1
	var vacant := 0
	for id: String in open:
		vacant += int(open[id])
	if not isle:
		metrics["posts_dealt"] = dealt
	metrics["posts_vacant"] = int(metrics.get("posts_vacant", 0)) + vacant


func _people_close() -> void:
	super._people_close()
	for c: Dictionary in citizens:
		if str(c["work"]) != "":
			_workers.append(c)


# ------------------------------------------------------------------------------------------------- time
func _lived() -> float:
	return clock_min - _lived_off


func _due_at(c: Dictionary) -> void:
	var k := maxi(int(float(c["task_end"])), _next_key)
	c["due"] = k
	var b: PackedInt32Array = _buckets.get(k, PackedInt32Array())
	b.append(int(c["seed"]))
	_buckets[k] = b                      # (a packed array read out of a Dictionary is a copy)


func _assign(c: Dictionary, dest: String, act: String, dur: float, at: Variant = null) -> void:
	super._assign(c, dest, act, dur, at)
	_due_at(c)


## a person's needs as they are now: drained for the minutes lived since they were last asked
func fresh_needs(c: Dictionary) -> Dictionary:
	var now := _lived()
	var dt := now - float(c.get("needs_t", now))
	if dt > 0.0:
		KTownNeeds.drain(c["needs"], dt)
	c["needs_t"] = now
	return c["needs"]


func _complete(c: Dictionary) -> void:
	fresh_needs(c)
	super._complete(c)


## at the start the city has lived the LEAD_MIN before it: everyone's task is over then, and each has chosen since (without
## it all 15,000 stood at home, and the streets were empty till they had walked out)
const LEAD_MIN := 150.0
func _warm() -> void:
	clock_min -= LEAD_MIN
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_next_key = int(clock_min)
	for c: Dictionary in citizens:
		# (not all in the one minute: the everyday acts take everyone the same time, and a house of fourteen that began
		# together went to market and home again on one spot)
		c["task_end"] = clock_min + float(absi(str(c["id"]).hash()) % 6000) * 0.01
		c["needs_t"] = clock_min
		_due_at(c)
	_spawn_due_caravans(true)
	step_minutes(LEAD_MIN)


func _spent() -> bool:
	return _t_end < INF and float(Time.get_ticks_usec()) > _t_end


func _run_due() -> void:
	var now_k := int(clock_min)
	while _next_key <= now_k:
		var got: PackedInt32Array = _buckets.get(_next_key, PackedInt32Array())
		var later := PackedInt32Array()
		var i := 0
		while i < got.size():
			if _spent():
				break
			var c: Dictionary = citizens[got[i]]
			i += 1
			if int(c.get("due", -1)) != _next_key:
				continue                     # (given another task since)
			if float(c["task_end"]) <= clock_min:
				_complete(c)
			elif int(float(c["task_end"])) <= _next_key:
				later.append(int(c["seed"]))
			else:
				_due_at(c)                   # (its task was made longer: it took a seat)
		# (what was added to this minute while it ran is in the bucket past `got`)
		var now_in: PackedInt32Array = _buckets.get(_next_key, PackedInt32Array())
		if i < got.size() or now_in.size() > got.size():
			var left := now_in.slice(i)
			left.append_array(later)
			_buckets[_next_key] = left
			if i < got.size():
				metrics["due_waiting"] = left.size()
				return
			if _next_key == now_k:
				return
			continue
		if _next_key == now_k:
			_buckets[_next_key] = later
			metrics["due_waiting"] = 0
			return
		_buckets.erase(_next_key)
		_next_key += 1
		for l: int in later:
			_due_at(citizens[l])


func step_minutes(m: float) -> void:
	var left := m
	while left > 1e-6:
		var dtm := minf(SLICE_MIN, left)
		clock_min += dtm
		left -= dtm
		var hb := int(clock_min / 60.0)
		if hb != _last_hour_bucket:
			_last_hour_bucket = hb
			_hour_chores(hb)
		var db := int(clock_min / 1440.0)
		if db != _last_day_bucket:
			_last_day_bucket = db
			_chores.append(["day", _end_of_day])
		_tick_caravans()
		_run_chores()
		_run_due()
	_pose_pass()


const PLAN_PARTS := 12
func _hour_chores(hb: int) -> void:
	_chores.append(["govern", _govern_hour])
	_chores.append(["produce", _produce_hour])
	for k in range(PLAN_PARTS):
		_chores.append(["loads", _plan_part.bind(k)])
	_chores.append(["trains", _spawn_due_caravans.bind(false)])
	if rest != null:
		_chores.append(["rest", func() -> void: rest.call("hour", float(hb) * 60.0, 1.0)])


## the hour's work: all of it now, or in play one piece a frame
func _run_chores() -> void:
	while not _chores.is_empty():
		var ch: Array = _chores.pop_front()
		var t := Time.get_ticks_usec()
		(ch[1] as Callable).call()
		var by: Dictionary = metrics.get_or_add("chore_ms", {})
		by[ch[0]] = maxf(float(by.get(ch[0], 0.0)), (Time.get_ticks_usec() - t) / 1000.0)
		if _t_end < INF:
			return


## the clock moved on without the city (it was out of range, or the hour was set): the minutes between are nobody's, its
## stores as they were left; each chooses again as it comes up, which is now for most
func _jump_to(to: float) -> void:
	_lived_off += to - clock_min
	clock_min = to
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	# (one list of them all, not a push each: 15,000 of those was a frame of 95 ms)
	_next_key = int(clock_min)
	var all := PackedInt32Array()
	all.resize(citizens.size())
	for i in range(citizens.size()):
		var c: Dictionary = citizens[i]
		if float(c["t1"]) > clock_min:
			c["t1"] = clock_min
		c["task_end"] = clock_min
		c["due"] = _next_key
		all[i] = i
	_buckets = {_next_key: all}
	for cv: Dictionary in caravans:
		if str(cv["state"]) == "coming" and clock_min > float(cv["t_arrive"]):
			cv["t_leave"] = clock_min + STAY_MIN      # (late, not missed: its load is owed)
	metrics["jumps"] = int(metrics.get("jumps", 0)) + 1


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	var t0 := Time.get_ticks_usec()
	_t_end = float(t0) + budget_ms * 1000.0 if budget_ms < INF else INF
	_eye = Vector2(viewer_pos.x, viewer_pos.z)
	_scan(_eye)
	super.tick_frame(dt, day, hour, viewer_pos)
	_t_end = INF
	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	metrics["tick_ms"] = lerpf(float(metrics.get("tick_ms", ms)), ms, 0.02)
	metrics["tick_ms_max"] = maxf(float(metrics.get("tick_ms_max", 0.0)), ms)


# ------------------------------------------------------------------------------------------------- who is near
## SCAN_N of the people looked over: who is out within EMBODY_RADIUS of the eye, and a little past it
func _scan(vp: Vector2) -> void:
	if crowd == null or citizens.is_empty():
		return
	for _k in range(mini(SCAN_N, citizens.size())):
		if _scan_at >= citizens.size():
			_scan_at = 0
			metrics["outdoor"] = _out_n
			_out_n = 0
		var c: Dictionary = citizens[_scan_at]
		var is_near := false
		if clock_min < float(c["t1"]):
			_out_n += 1
			is_near = (citizen_pos(c)["pos"] as Vector2).distance_squared_to(vp) < EMBODY_RADIUS * EMBODY_RADIUS * 1.5
		elif bool((places[str(c["place"])] as Dictionary)["outdoor"]) or c.has("seat"):
			_out_n += 1
			is_near = (c["spot"] as Vector2).distance_squared_to(vp) < EMBODY_RADIUS * EMBODY_RADIUS * 1.5
		if is_near:
			_near_ids[_scan_at] = true
		else:
			_near_ids.erase(_scan_at)
		_scan_at += 1


func _embody_cands(vp: Vector2) -> Array:
	var cands: Array = []
	for i: int in _near_ids:
		var cp := citizen_pos(citizens[i])
		if bool(cp["outdoor"]):
			var d: float = (cp["pos"] as Vector2).distance_to(vp)
			if d < EMBODY_RADIUS:
				cands.append([d, citizens[i]["id"]])
	return cands


## KMover walks only those drawn: the rest are where their task has them
func _pose_pass() -> void:
	var now: Array = []
	var drawn := {}
	for i: int in _slot_to_cit:
		var c: Dictionary = citizens[int(str(_slot_to_cit[i]).get_slice(".", 2))]
		var wp: Vector2 = _want_pos(c)["pos"]
		KMover.follow(c, Vector3(wp.x, 0.0, wp.y), clock_min, float(c.get("speed", WALK_M_MIN)), mover_book)
		now.append(c)
		drawn[c["id"]] = true
	for c: Dictionary in _moved:
		if not drawn.has(c["id"]):
			c.erase("mv_at")
	_moved = now


## the drawn stand on what is drawn: a ray down on the plinths, the garden paving and the ground's own triangles, past the
## bodies of the houses (`not_floor`, the mount's). On the bare height half of those by a house were sunk in its plinth, a metre deep
## THE LIST IS NOT GIVEN TO THE RAY (2026-12-28): the city has 6,493 such bodies, and a ray told to leave them all out took 0.235 ms,
## 14 ms a frame for the sixty drawn. The ray is cast with nothing left out, and again past a house's body only where it met one
var not_floor := {}               # RID -> true
const PLINTH_MOST := 14.0
func _is_not_floor(hit: Dictionary) -> bool:
	var rid: RID = hit["rid"]
	if not_floor.has(rid):
		return true
	var col: Object = hit.get("collider")
	if col is CharacterBody3D or col is RigidBody3D:
		not_floor[rid] = true
		return true
	if col is Node:
		var nd := col as Node
		if nd.name == "TalkHitbox" or nd.has_meta("krator_talk_npc") or is_ancestor_of(nd) or (crowd != null and crowd.is_ancestor_of(nd)):
			not_floor[rid] = true
			return true
	return false


func _stand_y(p: Vector2, gy: float) -> float:
	if not is_inside_tree():
		return gy
	var xf := global_transform
	var q := PhysicsRayQueryParameters3D.create(xf * Vector3(p.x, gy + PLINTH_MOST, p.y), xf * Vector3(p.x, gy - 1.5, p.y))
	var space := get_world_3d().direct_space_state
	var hit := space.intersect_ray(q)
	var past: Array[RID] = []
	while not hit.is_empty() and _is_not_floor(hit):
		past.append(hit["rid"])
		q.exclude = past
		hit = space.intersect_ray(q)
	return gy if hit.is_empty() else (xf.affine_inverse() * (hit["position"] as Vector3)).y


# ------------------------------------------------------------------------------------------------- where they go
## company at the nearest place with room for one more, by the streets from where one is: a place keeps twice as many as it
## has standing spots (a mason's guild with four hundred before its door handed out grain 17 m from its bins). At the
## district markets half that: their forecourts are for the shoppers
func _nearest_social(c: Dictionary, h: float) -> String:
	var lim := SOCIAL_WALK_MIN * WALK_M_MIN
	for q: Array in _near_places(str(c["place"]), "social"):
		var id: String = q[1]
		if float(q[0]) > lim:
			break
		var p: Dictionary = places[id]
		var room: int = (p["spots"] as Array).size()
		if not jobs.has(id):
			room *= 2
		if (p["taken"] as Dictionary).size() < room and places_reg.open_at(id, h):
			return id
	return ""


## food at the store nearest by the streets (a terrace's wall can put the shop next door ten minutes away)
func _food_near(c: Dictionary) -> Dictionary:
	if bool(c.get("is_isle", false)):
		return super._food_near(c)
	for q: Array in _near_places(str(c["place"]), "food"):
		var st: Dictionary = places[q[1]]["stock"]
		for g: String in FOOD:
			if float(st.get(g, 0.0)) >= MEAL:
				return places[q[1]]
	return super._food_near(c)


## [[metres by the streets, place id]...] of the dozen places for `what` nearest a place, nearest first (kept)
var _near_memo := {}
func _near_places(from_id: String, what: String) -> Array:
	var k := what + from_id
	if _near_memo.has(k):
		return _near_memo[k]
	var at: Vector2 = places[from_id]["door"]
	var isle: bool = places[from_id]["is_isle"]
	var ids: Array = places_reg.by_act("SOCIALIZE", ["house"])
	if what == "food":
		ids = stock_ids.filter(func(id: String) -> bool:
			var p: Dictionary = places[id]
			return bool(p["store"]) or (p["shop"] as Array).any(func(g: String) -> bool: return FOOD.has(g)))
	var near: Array = []
	for id: String in ids:
		if bool(places[id]["is_isle"]) == isle:
			var d := at.distance_to(places[id]["door"] as Vector2)
			if d < 420.0:
				near.append([d, id])
	near.sort()
	near = near.slice(0, 12)
	for q: Array in near:
		q[0] = _way(from_id, q[1])
	near.sort()
	_near_memo[k] = near
	return near


# ------------------------------------------------------------------------------------------------- goods
func _town_stock() -> Dictionary:
	var pos := {}
	for id: String in stock_ids:
		var st: Dictionary = (places[id] as Dictionary)["stock"]
		for g: String in st:
			pos[g] = float(pos.get(g, 0.0)) + float(st[g])
	for c: Dictionary in _workers:
		if c.has("load"):
			var ld: Dictionary = c["load"]
			for g2: String in ld:
				pos[g2] = float(pos.get(g2, 0.0)) + float(ld[g2])
	return pos


func _plan_jobs() -> void:
	for k in range(PLAN_PARTS):
		_plan_part(k)


## the loads a twelfth of the shops and works want of their district's market
func _plan_part(k: int) -> void:
	var n := _served.size()
	for i in range(n * k / PLAN_PARTS, n * (k + 1) / PLAN_PARTS):
		var id: String = _served[i]
		var p: Dictionary = places[id]
		var src: Dictionary = places[depot_of[id]]
		var out: Array = jobs[src["id"]]
		for j in range(out.size() - 1, -1, -1):
			if str((out[j] as Dictionary)["to"]) == id:      # (asked for an hour ago, taken by nobody)
				KTownCarry.drop(book, out[j])
				out.remove_at(j)
		for g: String in (p["keep"] as Dictionary):
			var keep: float = float(p["keep"][g])
			var coming: float = KTownCarry.coming_into(book, id, g)
			var have: float = float((p["stock"] as Dictionary).get(g, 0.0)) + coming
			if keep <= 0.0 or have >= keep * 0.75:
				continue
			var want: float = minf(minf(keep - have, room_for(p, g) - coming), _spare(src, g))
			while want > 0.05:
				var q := minf(want, HAUL_KG)
				out.append(KTownCarry.want(book, str(src["id"]), id, g, q, {"kind": "porter", "min_kg": 0.0, "job": true}))
				want -= q


func _take_job(c: Dictionary) -> bool:
	var out: Array = jobs.get(str(c["work"]), [])
	if out.is_empty() or not (c.get("load", {}) as Dictionary).is_empty():
		return false
	var h := _hour_of(clock_min)
	var n: Dictionary = c["needs"]
	if h < 6.5 or h >= 17.5 or float(n["eat"]) < NEED_LOW or float(n["drink"]) < NEED_LOW:
		return false
	var w: Dictionary = out.pop_front()
	w["by"] = str(c["id"])
	c["job"] = w
	_assign(c, str(w["from"]), "FETCH", 3.0)
	return true


# ------------------------------------------------------------------------------------------------- barges and trains
## each market's way in: a barge straight off the lake to a quay; a train from the first road supplier whose stretch of the
## city it stands in, by the streets to a few metres short of its door
func _setup_supply() -> void:
	var n_by := {}
	for id: String in depots:
		var p: Dictionary = places[id]
		var S := {}
		var door: Vector2 = p["door"]
		if p["key"] in ["xa_quay", "xa_harbour_quay"]:
			S = {"by": "barge", "route": [Vector2((p["centre"] as Vector2).x, -420.0), p["centre"]], "name": str(SUPPLIERS[0]["name"])}
		else:
			for R: Dictionary in SUPPLIERS:
				if str(R["by"]) != "train" or door.y < float(R["z"][0]) or door.y >= float(R["z"][1]):
					continue
				var rt: Array = find_route(R["gate"], door)
				var last: Vector2 = rt[-2]
				if last.distance_to(door) > 9.0:
					rt[-1] = door + (last - door).normalized() * 6.0
				else:
					rt.pop_back()
				S = {"by": "train", "route": rt, "name": str(R["name"])}
				break
		if S.is_empty():
			continue
		var k := int(n_by.get(S["by"], 0))
		n_by[S["by"]] = k + 1
		S["hour"] = 6.0 + fposmod(float(k) * 1.7, 9.0)       # (spread over the day: six to three)
		supply[id] = S
	metrics["barges_a_day"] = int(n_by.get("barge", 0))
	metrics["trains_a_day"] = int(n_by.get("train", 0))


## the six beasts that are drawn (_update_glyptodonts)
func _setup_caravans() -> void:
	if crowd == null:
		return
	_caravan_spawner = KratorCaravanSpawnerScript.make()
	_caravan_spawner.name = "PackTrains"
	add_child(_caravan_spawner)
	for bi in range(6):
		var rig: Variant = _caravan_spawner.call("spawn_hitched_rig", {"fauna": "pack-glyptodont",
			"tack": ["Slot_Tack_Howdah"] if bi == 0 else ["Slot_Tack_TwoHorns"], "trailer": "", "trailer_slots": []})
		if rig is Dictionary and not (rig as Dictionary).is_empty():
			_glyp_rigs.append(rig)
	_caravan_spawner.visible = false


func _setup_watercraft() -> void:
	metrics["watercraft_count"] = 0      # (the city's boats lie at their moorings: the barges' coming and going is not drawn)


func _spawn_due_caravans(initial: bool) -> void:
	# a day's trains are made up the evening before, to what each market is short of then
	var day := int((clock_min + 360.0) / 1440.0)
	if int(metrics.get("trains_made_for", -1)) >= day:
		return
	metrics["trains_made_for"] = day
	for id: String in supply:
		var S: Dictionary = supply[id]
		var t_arr := float(day) * 1440.0 + float(S["hour"]) * 60.0
		if initial and t_arr < clock_min:
			continue                        # (this morning's have been: the stores are full)
		var L := 0.0
		for i in range((S["route"] as Array).size() - 1):
			L += (S["route"][i] as Vector2).distance_to(S["route"][i + 1])
		var cargo := {}
		var kg := 0.0
		for g: String in target[id]:
			# (a day's eating goes before it comes)
			var q := maxf(0.0, float(target[id][g]) * (1.0 + (0.6 if FOOD.has(g) else 0.0)) - float((places[id]["stock"] as Dictionary).get(g, 0.0)))
			q = minf(q, float(target[id][g]))
			if q > 0.05:
				cargo[g] = q
				kg += q
		var barge: bool = S["by"] == "barge"
		var beasts := 1 if barge else clampi(1 + ceili(maxf(kg, 200.0) / PACK_KG), 2, TRAIN_BEASTS_MAX)
		var cap := BARGE_KG if barge else KTownCarry.pack_cap(beasts, PACK_KG)
		if kg > cap:
			for g2: String in cargo:
				cargo[g2] = float(cargo[g2]) * cap / kg
			metrics["trains_overbooked"] = int(metrics.get("trains_overbooked", 0)) + 1
		var cid := "er.supply.%d.%s" % [day, id]
		var cr := KTownCarry.carrier(str(S["by"]), cid, {"cap_kg": cap})
		cr["load"] = cargo
		var pace := KGamePace.m_per_min(FERRY_MPS) if barge else GLYP_M_MIN
		caravans.append({"id": cid, "name": S["name"], "by": S["by"], "glyptodonts": beasts, "carrier": cr, "cargo": cargo, "to": id, "buys": CARAVAN_BUYS,
			"purse": CV_PURSE, "route": S["route"], "route_len": L, "t_start": t_arr - L / pace, "t_arrive": t_arr, "t_leave": t_arr + STAY_MIN, "state": "coming"})


func _halt_store(cv: Dictionary) -> Dictionary:
	return places[str(cv["to"])]


func _caravan_halt(cv: Dictionary) -> String:
	return str(cv["to"])


## the whole load is the market's, asked for the day before: the containers take what they have room for, the treasury pays
## what it has and the rest is owed to the lake towns (metrics["owed"]; the owner: the kingdom's books come later)
func _trade_in(cv: Dictionary) -> bool:
	var store := _halt_store(cv)
	var cargo: Dictionary = cv["cargo"]
	for g: String in cargo.keys():
		var q := _put(store, g, minf(float(cargo[g]), room_for(store, g)))
		cargo[g] = float(cargo[g]) - q
		var cost := q * float(PRICE[g]) * 0.85
		var paid := _pay(TREASURY, _acct_cv(cv), minf(cost, maxf(0.0, float(money["treasury"]) - 2000.0)), "the city's stores")
		metrics["owed"] = float(metrics.get("owed", 0.0)) + cost - paid
		if FOOD.has(g):
			metrics["food_in"] = float(metrics.get("food_in", 0.0)) + q
	return true


## a train buys of its own market's district: the works there with most of a good to spare
func _source_for(g: String, _but: String) -> Dictionary:
	var best: Dictionary = {}
	var bq := 0.05
	for id: String in _buy_from:
		var p: Dictionary = places[id]
		if (p["stock"] as Dictionary).has(g):
			var q := _spare(p, g)
			if q > bq:
				bq = q
				best = p
	return best


var _buy_from: Array = []
func _trade_out(cv: Dictionary) -> void:
	_buy_from = _served.filter(func(id: String) -> bool: return depot_of[id] == cv["to"] and not (places[id]["lines"] as Array).is_empty())
	if not _buy_from.is_empty():
		super._trade_out(cv)


func _tick_ferry() -> void:
	pass


## the capital's revenue: the kingdom fills the treasury back to where it opened, each night, and feeds the uncounted
func _end_of_day() -> void:
	super._end_of_day()
	var lack := opening_treasury - float(money["treasury"])
	if lack > 1.0:
		kmoney.call("mint", TREASURY, int(round(lack * KMoney.MINOR)), "the kingdom's revenue")
		_mirror(TREASURY)
		money["imported"] = float(money["imported"]) + lack
		metrics["revenue"] = float(metrics.get("revenue", 0.0)) + lack
	if rest != null:
		rest.call("night", clock_min)
		for g: String in DIET:
			rest.call("land", g, float(rest.people) * float(DIET[g]) * 1.05, clock_min)


# ------------------------------------------------------------------------------------------------- what is drawn
## the rigs are given to the train nearest the eye within sight of it, six of its beasts at most
const TRAIN_SIGHT := 420.0
var _eye := Vector2.ZERO
var _shown_cv := ""
var _shown_route := PackedVector3Array()
func _update_glyptodonts(dt: float) -> void:
	if _glyp_rigs.is_empty():
		return
	var best := {}
	var bd := TRAIN_SIGHT
	for cv: Dictionary in caravans:
		if str(cv["by"]) != "train":
			continue
		var po := _caravan_pose(cv, 0, clock_min)
		if bool(po["on"]):
			var d := (po["pos"] as Vector2).distance_to(_eye)
			if d < bd:
				bd = d
				best = cv
	_caravan_spawner.visible = not best.is_empty()
	if best.is_empty():
		_shown_cv = ""
		return
	if _shown_cv != str(best["id"]):
		_shown_cv = str(best["id"])
		_shown_route.clear()
		for i in range((best["route"] as Array).size() - 1):
			var a: Vector2 = best["route"][i]
			var b: Vector2 = best["route"][i + 1]
			var m := maxi(1, ceili(a.distance_to(b) / 5.0))
			for k in range(m + (1 if i == (best["route"] as Array).size() - 2 else 0)):
				var q := a.lerp(b, float(k) / float(m))
				_shown_route.append(Vector3(q.x, ground.height_at(q.x, q.y), q.y))
	var world_route: PackedVector3Array = global_transform * _shown_route      # (the spawner poses in the world, the city is in its own frame)
	var L3 := 0.0
	for i in range(_shown_route.size() - 1):
		L3 += _shown_route[i].distance_to(_shown_route[i + 1])
	for bi in range(_glyp_rigs.size()):
		var rig: Dictionary = _glyp_rigs[bi]
		var po := _caravan_pose(best, bi, clock_min)
		var root := rig.get("beast_root") as Node3D
		var on: bool = bi < int(best["glyptodonts"]) and bool(po["on"])
		if root != null:
			root.visible = on
		if on:
			_caravan_spawner.call("pose_along_polyline", rig, world_route, float(po["s"]) / maxf(float(best["route_len"]), 0.1) * L3,
				1.05 if bool(po.get("moving", false)) and time_moves else 0.0, dt)


func get_citizen_status_data(ci: int) -> Dictionary:
	if ci >= 0 and ci < citizens.size():
		fresh_needs(citizens[ci])
	return super.get_citizen_status_data(ci)


## the city in numbers, for the open world's metrics and a test
func city_report() -> Dictionary:
	return {"people": citizens.size(), "as_totals": int(metrics.get("as_totals", 0)), "census": census, "households": households.size(), "places": place_ids.size(),
		"markets": depots.size(), "near_a_market": int(metrics.get("people_near_a_market", 0)), "short_of_room": int(metrics.get("markets_short_of_room", 0)),
		"posts": int(metrics.get("posts_dealt", 0)), "vacant": int(metrics.get("posts_vacant", 0)), "barges": int(metrics.get("barges_a_day", 0)),
		"trains": int(metrics.get("trains_a_day", 0)), "past_porters": int(metrics.get("past_porters", 0)),
		"houses_far_from_food": [int(metrics.get("far_from_food_at_first", 0)), int(metrics.get("far_from_food", 0))], "overbooked": int(metrics.get("trains_overbooked", 0)), "food_in": float(metrics.get("food_in", 0.0)),
		"owed": float(metrics.get("owed", 0.0)), "revenue": float(metrics.get("revenue", 0.0)), "meals": int(metrics["meals"]), "route_failures": int(metrics["route_failures"]),
		"step_ms": metrics.get("step_ms", {}), "chore_ms": metrics.get("chore_ms", {}), "tick_ms": metrics.get("tick_ms", 0.0), "tick_ms_max": metrics.get("tick_ms_max", 0.0)}
