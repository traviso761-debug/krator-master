extends Node3D
## THE SANCTUM'S PEOPLE (2026-12-23): two hundred and fifty residents with a bed, a post, a trade, a pantry and a name, on the shared
## town modules. The records and the calls are those of the other settlements' sims (loj_twenny/lt_sim_layer.gd: citizens, places,
## households, caravans, jobs, ledger, metrics; setup_simulation, step_minutes, jump_to, tick_frame, citizen_pos, shop_record ...), so
## what reads one of them reads this one: the town audit (tests/sim/town_audit.gd, adapter tests/sim/adapters/sanctum.gd), the trade
## window, the crowd pool. The layout is sn_sim_plan.gd's; the pictures are sn_folk.gd's.
##
## MOVEMENT IS KMover'S (krator/kmover.gd) AND NOBODY ELSE'S. A task decides where a person wants to be (`_want_pos`: along the way
## to it, then at its spot); `_pose_pass` hands that to `KMover.follow` at the person's own pace, and `citizen_pos` gives back what the
## mover says is drawn. A new way starts from where the body is drawn. Set-up is `warp(c, "setup")`, a clock set is `warp(c, "jump")`;
## nothing else jumps, and `metrics["mover"]` counts what the mover had to catch up.
##
## WHAT IS COUNTED. Near side (those who ask, those who write it down): grain, roots and tea come up the canal on the porters' backs
## and are doled to the wards; paper becomes files; the files go up the tubes and the great main, which is the last anyone hears of
## them. Far side: grain and tea come up the trunk, greens grow under the square, the provisioner sells, the wages come back. Nothing
## carried on one side reaches the other. Water is piped and not a stored good: a drink here is a cup of tea.
## Names of coin, posts and customs are *proposed*.

const KMover := preload("res://krator/kmover.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KSeats := preload("res://krator/kseats.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const SimPlan := preload("res://sanctum/sn_sim_plan.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

const SLICE_MIN := 1.0
const GOODS := ["grain", "roots", "greens", "tea", "paper", "files"]
const CURRENCY := "tally"
const CHEST := "chest:sanctum"
const TILL := "till:shop.provisions"
const TRUNK := "road:ministry"
const CANAL := "road:canal"
const MEALS_DAY := 3.0
const MEAL := {"near": {"grain": 0.100, "roots": 0.047, "tea": 0.0037}, "far": {"grain": 0.100, "greens": 0.047, "tea": 0.0037}}
const CUP_KG := 0.004
const CUP_PRICE := 0.05
const CARRY_KG := {"adult": 30.0, "elder": 12.0}
const PRICE := {"grain": 1.0, "greens": 0.8, "tea": 6.0}
const MARKUP := 1.2
const SHOP_BUYS := {"grain": 0.7, "greens": 0.7, "tea": 0.7}
const SPOIL := {"greens": 0.07, "roots": 0.01}
const PAPER_HR := 0.09                      # what a clerk turns into files an hour
const FILE_LOAD := 2.4                      # an armful of files
const GOVERN := {"cover": 2.5, "least": {"greens": 45.0}}
const TURNS := {"A": 6.0, "B": 14.0}
const HEAR_MIN := 22.0                      # how long the screen listens to one who kneels
const STILL_AT := [720.0, 1080.0]           # noon and dusk: the Stillness (*proposed*): a gong, and everyone stops where he is
const STILL_MIN := 5.0
const CANAL_RUN := {"hour": 7.0, "dwell": 256.0, "cap_kg": 480.0, "cap_m3": 0.95}
const TRUNK_RUN := {"hour": 5.5, "dwell": 240.0, "cap_kg": 900.0, "cap_m3": 1.6}
const KEEP := {"near.store": {"grain": 215.0, "roots": 90.0, "tea": 10.0, "paper": 120.0}, "far.store": {"grain": 260.0, "tea": 14.0},
	"shop.provisions": {"grain": 110.0, "greens": 48.0, "tea": 6.0}, "forum.tea": {"tea": 5.0}}

## who they are: role, how many, the side, the post, the turns, the day (`_schedule`), the figure's dress, labour
const ROLES := [
	{"role": "clerk", "n": 41, "side": "near", "work": "reg.desks", "day": "clerk", "look": "clerk", "labour": 0.25, "tier": "archivist", "cls": "register", "says": "a clerk of the Register"},
	{"role": "runner", "n": 6, "side": "near", "work": "reg.desks", "day": "turn", "look": "clerk", "labour": 0.5, "tier": "tube_runner", "cls": "register", "says": "a runner for the tubes"},
	{"role": "censor", "n": 4, "side": "near", "work": "pet.screen", "day": "turn", "look": "censor", "labour": 0.2, "tier": "censor", "cls": "censorate", "says": "a censor of the screen"},
	{"role": "usher", "n": 4, "side": "near", "work": "pet.round", "day": "turn", "look": "censor", "labour": 0.3, "tier": "censor", "cls": "censorate", "says": "an usher of the hall"},
	{"role": "warden", "n": 4, "side": "near", "work": "und.round", "day": "turn", "look": "steward", "labour": 0.4, "tier": "canal_citizen", "cls": "works", "says": "a warden of the undercroft"},
	{"role": "mainsman", "n": 1, "side": "near", "work": "und.mains", "day": "clerk", "look": "steward", "labour": 0.4, "tier": "tube_runner", "cls": "works", "says": "the man at the great main"},
	{"role": "joiner", "n": 1, "side": "near", "work": "near.bench", "day": "clerk", "look": "steward", "labour": 0.4, "tier": "glazier_mason", "cls": "works", "says": "the one who makes the giant"},
	{"role": "porter", "n": 5, "side": "near", "work": "near.store", "day": "porter", "look": "steward", "labour": 0.8, "tier": "canal_citizen", "cls": "works", "says": "a porter of the near store"},
	{"role": "asker", "n": 154, "side": "near", "work": "pet.hall", "day": "asker", "look": "asker", "labour": 0.1, "tier": "canal_citizen", "cls": "asker", "says": "one who has come to ask"},
	{"role": "proxy", "n": 156, "side": "far", "work": "forum.exchange", "day": "proxy", "look": "proxy", "labour": 0.2, "tier": "withdrawn_proxy", "cls": "proxy", "says": "a proxy, speaking for someone upstairs"},
	{"role": "shopkeeper", "n": 12, "side": "far", "work": "shop", "day": "turn", "look": "clerk", "labour": 0.3, "tier": "canal_citizen", "cls": "trade", "says": "a keeper of a shop in the arcade"},
	{"role": "teaman", "n": 2, "side": "far", "work": "forum.tea", "day": "turn", "look": "steward", "labour": 0.3, "tier": "canal_citizen", "cls": "trade", "says": "the tea seller"},
	{"role": "rollkeeper", "n": 2, "side": "far", "work": "roll.book", "day": "turn", "look": "censor", "labour": 0.1, "tier": "archivist", "cls": "register", "says": "a keeper of the Roll"},
	{"role": "porter", "n": 4, "side": "far", "work": "far.store", "day": "porter", "look": "steward", "labour": 0.8, "tier": "canal_citizen", "cls": "works", "says": "a porter of the cores"},
	{"role": "gardener", "n": 8, "side": "far", "work": "farm", "day": "gardener", "look": "quiet", "labour": 0.6, "tier": "canal_citizen", "cls": "works", "says": "a gardener of the beds under the square"},
	{"role": "surgeon", "n": 6, "side": "far", "work": "refuge.table", "day": "turn", "look": "steward", "labour": 0.4, "tier": "archivist", "cls": "refuge", "says": "a surgeon of the Refuge"},
	{"role": "kin", "n": 4, "side": "far", "work": "refuge.kin", "day": "kin", "look": "proxy", "labour": 0.0, "tier": "canal_citizen", "cls": "proxy", "says": "one of the family of the man in the chair"},
	{"role": "steward", "n": 8, "side": "far", "work": "house.solar", "day": "turn", "look": "steward", "labour": 0.3, "tier": "prefect", "cls": "house", "says": "a steward of the house"},
	{"role": "lampkeeper", "n": 2, "side": "far", "work": "gallery.lamps", "day": "turn", "look": "quiet", "labour": 0.3, "tier": "archivist", "cls": "dead", "says": "the lamp keeper of the Ancestors' Gallery"},
	{"role": "doorkeeper", "n": 2, "side": "far", "work": "quiet.door", "day": "turn", "look": "censor", "labour": 0.1, "tier": "censor", "cls": "dead", "says": "a keeper of the door that opens inward"},
	{"role": "lanterner", "n": 4, "side": "far", "work": "roof.garden", "day": "gardener", "look": "quiet", "labour": 0.5, "tier": "canal_citizen", "cls": "works", "says": "a gardener of the lantern"},
	{"role": "glasskeeper", "n": 1, "side": "far", "work": "roof.choir", "day": "gardener", "look": "steward", "labour": 0.5, "tier": "glazier_mason", "cls": "works", "says": "the keeper of the mirrors"},
	{"role": "pensioner", "n": 34, "side": "far", "work": "", "day": "elder", "look": "proxy", "labour": 0.0, "tier": "canal_citizen", "cls": "proxy", "says": "one who has served, and may sit", "age": "elder"},
	{"role": "writer", "n": 1, "side": "near", "work": "near.letters", "day": "clerk", "look": "clerk", "labour": 0.2, "tier": "archivist", "cls": "register", "says": "the one who writes for those who cannot"},
	{"role": "cloakkeeper", "n": 1, "side": "near", "work": "near.cloaks", "day": "clerk", "look": "steward", "labour": 0.3, "tier": "canal_citizen", "cls": "works", "says": "the keeper of the cloaks"},
]
const SHOPS := ["shop.provisions", "shop.lamps", "shop.masks", "shop.brushes", "shop.cloth", "shop.clocks"]

## the meters (KTownNeeds): the State's people sit still and drink tea; what they lack is a voice
const NEEDS := {
	"list": ["eat", "drink", "sleep", "company", "still", "voice"],
	"rate": {"eat": 4.5, "drink": 3.6, "sleep": 4.2, "company": 1.6, "still": 1.2, "voice": 0.5},
	"fill": {"SLEEP": {"sleep": 14.0, "eat": 1.0, "still": 3.0}, "REST": {"sleep": 6.0, "still": 8.0}, "EAT": {"company": 4.0}, "PAIL": {"company": 3.0}, "SOCIALIZE": {"company": 14.0},
		"SIT": {"still": 10.0, "company": 3.0}, "TEA": {"company": 10.0, "still": 5.0}, "READ": {"still": 16.0}, "LEAN": {"still": 14.0}, "ASK": {"voice": 7.0, "still": 1.0}, "BUY": {"company": 4.0}},
	"work": {"eat": 1.5, "sleep": 0.6},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 1.0, "still": 0.8, "voice": 0.8},
	"traits": {"talker": {"company": 1.33}, "quiet": {"company": 0.67}, "hungry": {"eat": 1.15}, "lean": {"eat": 0.85}, "asks": {"voice": 1.4}, "bows": {"voice": 0.6}},
	"meal": {"full": {"eat": 100.0, "drink": 100.0}, "single": {"eat": 70.0, "drink": 60.0}, "drink": {"drink": 80.0}},
	"init": {"eat": [10.0, 35.0], "drink": [10.0, 30.0], "sleep": [0.0, 20.0], "company": [10.0, 40.0], "still": [5.0, 30.0], "voice": [10.0, 45.0]},
}
const SEAT_FOR := {"PAIL": "eat", "SIT": "social", "TEA": "drink"}
const HAND_ACTS := ["FETCH", "DELIVER", "BUY", "STOW"]
## WHO HAS A BODY OF HIS OWN among the dressed ones (KratorSimCrowd): how many of a role, and always the same. A body is one resident's for good.
## They used to be dealt out again twice a second to whoever stood nearest, and a petitioner changed his face, his robe and his place in plain
## view (the owner, 2026-12-25: "unstable"; 179 changes of person in twenty seconds of strolling past the queue). Whoever has none is drawn by
## sn_folk.gd, always. A body may serve one of the near side and one of the far side: the two peoples never meet, nor are ever seen together
const CAST := {"asker": 64, "clerk": 24, "writer": 1, "runner": 6, "censor": 4, "usher": 4, "warden": 2, "mainsman": 1, "joiner": 1, "cloakkeeper": 1, "porter": 4,
	"proxy": 60, "steward": 8, "shopkeeper": 12, "teaman": 2, "rollkeeper": 2, "gardener": 8, "surgeon": 6, "kin": 4, "lampkeeper": 2, "doorkeeper": 2, "lanterner": 4, "glasskeeper": 1}
## WHO COMES TO ASK: the State's commons, each walk of life by its share of them (data/characters/godot_native_peoples.json) and by lot. With a body for
## each, sixty-four petitioners stood there in one and the same bargeman's outfit. [the tier whose clothes he wears, its share, where from (*proposed*)]
const COMMONS := [["canal_citizen", 0.220, "from the canal towns"], ["kiln_master", 0.064, "from the kilns"], ["wine_lacquer_factor", 0.054, "from the wine cellars"], ["glazier_mason", 0.042, "a glazier"],
	["farside_kelper", 0.040, "from the Farside shore"], ["farside_goat_wrack_herder", 0.032, "a herder of the Farside"], ["hayrant_highlander", 0.040, "from the Hayrant"], ["matok_broker", 0.034, "from the dam basins"],
	["farport_ma_ge_comprador", 0.024, "from Farport"]]
## and who keeps which shop is dressed as whoever makes what it sells
const SHOP_DRESS := {"shop.lamps": "glazier_mason", "shop.masks": "kiln_master", "shop.brushes": "wine_lacquer_factor", "shop.clocks": "glazier_mason", "shop.provisions": "matok_broker"}
## how the crowd draws them: no live cloth (a sitter's skirt jumped by half a metre a frame, and each costs as much as thirty people without), one mesh
## each past 22 m, and in sight as far as the robed figures are
const CROWD := {"cloth_hero_dist": 0.0, "near_ik_max": 8, "far_mesh_dist": 22.0, "far_share_dist": 38.0, "mid_mesh_dist": 10.0, "cull_dist": 170.0}
const QUIET := ["idle_7", "idle_12", "idle_3", "idle_9", "idle_4", "idle_6", "idle_11"]      # the library's ways of standing with one's feet together
const GAIT := {"walk": 1.68, "walk_formal": 1.03}      # how fast a body goes when the foot it stands on stays where it is, m/s
const COURTLY := ["withdrawn_proxy", "censor", "prefect", "archivist"]      # who goes in small steps
const RISE_S := 1.25                         # to get up from a seat, before the first step
const POSE_EVERY := 0.25                     # game minutes between the poses of those nobody can see

var plan: RefCounted = null
var walk: RefCounted = null
var crowd: Node3D = null
var _on_disk := {}                           # tier and body -> whether those clothes are on this machine
var walk_m_min := 4.29
var clock_min := 0.0
var seed := 20261223
var places := {}
var place_ids: Array = []
var households: Array = []
var citizens: Array = []
var caravans: Array = []
var carts: Array = []                        # none: nothing here has wheels
var jobs: Array = []
var _job_seq := 0
var ledger := {}
var short := {}
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "drinks": 0, "purchases": 0, "pails": 0, "walk_min": 0.0, "person_min": 0.0, "hungry": 0,
	"carried_loads": 0, "carried_kg": 0.0, "caravan_trades": 0, "store_pieces_assumed": [], "heard": 0, "files_sent": 0.0, "player_trades": 0, "undelivered_kg": 0.0, "mover": {}}
var kmoney: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var needs: RefCounted = null
var seats: RefCounted = null
var player_inv: RefCounted = null
var mover_book: Dictionary = {}              # KMover's counts for this place
var files := {"w": [], "e": []}              # the two files before the screen: who stands in each place, the head first
var hear := {"w": 0.0, "e": 0.0}             # until when the screen listens to the head of each
var events: Array = []
var time_moves := true
var side_seen := ""                          # the side the viewer is on ("near", "far"): its people are posed every frame
var eye := Vector3.ZERO                      # where one looks from
var _pose_turn := 0
var viewer := Vector3.INF                    # the walker's feet: whoever comes up against them waits, as he would for anyone
var _shop := {}
var _last_hour_bucket := -1
var _last_day_bucket := -1
var _spoil_due := false
var _used_now := false
var _nd_acc := 0.0
var _pose_acc := 0.0
var _file_acc := 0.0
var _still_day := -1.0
var still_until := -1.0
var _mps := 0.33
var host_draws := false                      # the host draws the residents itself and puts each body where he is (sn_folk.gd `draw`)
var _slot_to_cit := {}                       # a body's number -> the resident it is just now, of the side one sees
var _clips := {}                             # "body|clip" -> whether the library on this disk has it
var _cit_by_id := {}
var _seat_node := {}                         # seat id -> its node on the graph
var _mats: Array = []                        # the seats that are a mat on the forecourt's stone
var _dist := {}


# ================================================================================================================ setup
func setup_simulation(p_plan: RefCounted, day: float, hour: float, p_crowd: Node3D) -> void:
	plan = p_plan if p_plan != null else SimPlan.make()
	walk = plan.get("walk")
	crowd = p_crowd
	walk_m_min = KMover.m_min("walk")
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	places = plan.get("places")
	place_ids = plan.get("order")
	_make_seats()
	_open_accounts()
	needs = KTownNeeds.new(NEEDS)
	_populate()
	_seed_stocks()
	_make_carriers()
	reset_ledger()
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	_start_day("setup")
	_configure_pool()


## everyone where the hour has them, the files filled in order: at set-up and whenever the clock is set
func _start_day(why: String) -> void:
	for s: String in ["w", "e"]:
		files[s] = []
		for j in (plan.get("files")[s] as Array).size():
			(files[s] as Array).append("")
		hear[s] = clock_min + HEAR_MIN * (0.5 if s == "w" else 1.0)
	jobs.clear()
	for c: Dictionary in citizens:
		c["plan"] = []
		c["job"] = {}
		_release(c)
		c["place"] = str(c["home"])
		c["at_node"] = int((places[c["home"]] as Dictionary)["node"])
	_plan_jobs()      # (with the day, not at its next full hour: what the boat had brought lay on its stone till the boat took it home)
	for c: Dictionary in citizens:
		if _pail_ahead(c):
			_take_pail(c)
		# (his day began before the visitor's: he is asked where this hour has him, and not from his bed. Asked there, whoever lived far
		# from his post found that the walk was not worth it any more and sat down to eat: no writer, no keeper of the cloaks, nobody at
		# the great main, the Roll and the Forum's tea without their keepers, and all of it at the hour the visit begins)
		c["at_node"] = _node_of(_dest_for(c, str((c["sched"] as Array)[int(_block_at(c, clock_min)[0])][1])))
		_choose_task(c)
		_arrive_now(c)
		KMover.warp(c, why)
	still_until = -1.0
	for q: float in STILL_AT:
		if fposmod(clock_min, 1440.0) >= q:
			_still_day = floorf(clock_min / 1440.0) * 1440.0 + q
	_pose_pass(true)


func _h(a: int, b: int, c: int = 0) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


# ================================================================================================================ ways
func route(a: int, b: int) -> PackedInt32Array:
	if a == b:
		return PackedInt32Array([a])
	var r: PackedInt32Array = walk.call("route_ids", a, b)
	if r.is_empty():
		metrics["route_failures"] = int(metrics["route_failures"]) + 1
	return r


func route_m(a: int, b: int) -> float:
	if a == b:
		return 0.0
	var k := a * 100000 + b if a < b else b * 100000 + a
	if _dist.has(k):
		return _dist[k]
	var P: PackedVector3Array = walk.get("pos")
	var ids := route(a, b)
	var m := 0.0
	for i in ids.size() - 1:
		m += P[ids[i]].distance_to(P[ids[i + 1]])
	_dist[k] = m
	return m


func _node_of(pid: String) -> int:
	return int((places[pid] as Dictionary)["node"])


func walk_min(from_id: String, to_id: String) -> float:
	if from_id == to_id or not places.has(from_id) or not places.has(to_id):
		return 0.0
	return route_m(_node_of(from_id), _node_of(to_id)) / walk_m_min


## the longest walk the plan asks of anyone: between any two places of one side
func longest_walk() -> float:
	var m := 0.0
	for a: String in place_ids:
		for b: String in place_ids:
			if a < b and str(places[a]["side"]) == str(places[b]["side"]):
				m = maxf(m, walk_min(a, b))
	return m


# ================================================================================================================ people
func _make_seats() -> void:
	seats = KSeats.new()
	for q: Array in (plan.get("seats") as Array):
		var n0: int = (seats.get("seats") as Array).size()
		seats.call("add_piece", q[0], q[1], q[2], q[3], q[4], q[5])
		for i in range(n0, (seats.get("seats") as Array).size()):
			_seat_node[str(((seats.get("seats") as Array)[i] as Dictionary)["id"])] = int(q[6])
			if str(q[0]) == "sn_mat_seat":
				_mats.append(str(((seats.get("seats") as Array)[i] as Dictionary)["id"]))
	seats.call("link")
	var dk: Array = plan.get("desks")
	var j := 0
	for s: Dictionary in (seats.get("seats") as Array):
		if str(s["room"]) == "reg.desks":
			(dk[j] as Dictionary)["seat"] = str(s["id"])
			j += 1


func _populate() -> void:
	var by_home := {}
	for b: Dictionary in (plan.get("beds") as Array):
		b["by"] = ""
		(by_home.get_or_add(str(b["home"]), []) as Array).append(b)
	var hh_of := {}
	for pid: String in (plan.get("homes") as Array):
		var p: Dictionary = places[pid]
		hh_of[pid] = households.size()
		p["hh"] = households.size()
		households.append({"id": "hh." + pid, "home": pid, "pantry": {}, "members": [], "purse": "purse:" + pid, "side": p["side"],
			"cap_kg": p["cap_kg"], "cap_m3": p["cap_m3"], "runner": "", "runner_due": 0.0})
		p["cap_kg"] = 0.0
		p["cap_m3"] = 0.0
	var ci := 0
	var homeless := 0
	for R: Dictionary in ROLES:
		for k in int(R["n"]):
			var work := str(R["work"])
			if work == "shop":
				work = SHOPS[k / 2]
			var b := _berth_for(by_home, str(R["side"]), str(R["role"]), work)
			if b.is_empty():
				homeless += 1
				continue
			var c := _new_citizen(ci, k, R, work, b)
			b["by"] = str(c["id"])
			c["hh"] = int(hh_of[str(b["home"])])
			(households[int(c["hh"])]["members"] as Array).append(c["id"])
			citizens.append(c)
			_cit_by_id[str(c["id"])] = c
			if work != "":
				(places[work]["workers"] as Array).append(c["id"])
			ci += 1
	metrics["population"] = citizens.size()
	metrics["homeless"] = homeless
	for i in range(households.size() - 1, -1, -1):
		if ((households[i] as Dictionary)["members"] as Array).is_empty():
			households.remove_at(i)
	for i in households.size():
		places[str(households[i]["home"])]["hh"] = i
		for mid: String in (households[i]["members"] as Array):
			(_cit_by_id[mid] as Dictionary)["hh"] = i


## a bed: the asker's in the hostel, the clerk's in a ward of the near side; on the far side the nearest free to the post, a ward not
## yet full before an empty one
func _berth_for(by_home: Dictionary, side: String, role: String, work: String) -> Dictionary:
	var best := {}
	var bs := INF
	for pid: String in (plan.get("homes") as Array):
		var p: Dictionary = places[pid]
		if str(p["side"]) != side or (role == "asker") != pid.begins_with("home.hostel"):
			continue
		var own := {"home.stewards1": "steward", "home.stewards2": "steward", "home.surgeons1": "surgeon", "home.surgeons2": "surgeon", "home.kin": "kin", "home.gardeners": "gardener", "home.quiet": "lampkeeper doorkeeper", "home.lantern": "lanterner glasskeeper"}
		if own.has(pid) != _lives_in(role) or (own.has(pid) and not str(own[pid]).split(" ").has(role)):
			continue
		var free: Array = (by_home[pid] as Array).filter(func(b: Dictionary) -> bool: return str(b["by"]) == "")
		if free.is_empty():
			continue
		var s := (walk_min(pid, work) if work != "" else 0.0) + 1.5 * free.size()
		if s < bs:
			bs = s
			best = free[0]
	return best


func _lives_in(role: String) -> bool:
	return role in ["steward", "surgeon", "kin", "gardener", "lampkeeper", "doorkeeper", "lanterner", "glasskeeper"]


func _new_citizen(ci: int, k: int, R: Dictionary, work: String, b: Dictionary) -> Dictionary:
	var age := str(R.get("age", "adult"))
	var turn := ""
	if str(R["day"]) == "turn":
		turn = "A" if k % 2 == 0 else "B"
	var c := {"id": "sn.c%03d" % ci, "i": ci, "role": str(R["role"]), "age": age, "turn": turn, "side": str(R["side"]), "work": work, "home": str(b["home"]), "berth": str(b["id"]), "bed": b["at"],
		"slot": "N", "cls": str(R["cls"]), "tier": str(R["tier"]), "look": str(R["look"]), "labour": float(R["labour"]), "rate": {}, "seed": 9000 + ci * 37, "bag": {}, "carry_kg": float(CARRY_KG[age]),
		"act": "SLEEP", "place": str(b["home"]), "path": [], "path_in": [], "path_m": 0.0, "t0": clock_min, "t1": clock_min, "task_end": clock_min, "spot": b["at"], "spot_yaw": 0.0, "plan": [], "last_done": [], "cart": -1,
		"job": {}, "called": "", "at_node": int((places[str(b["home"])] as Dictionary)["node"]), "speed": walk_m_min, "says": str(R["says"]), "k": k, "seg": 0, "seg_m": 0.0, "heard": 0,
		"last_meal": clock_min - 240.0, "lane": 0.35 + 0.3 * _h(ci, 77)}
	if str(R["role"]) == "porter":
		c["speed"] = KMover.m_min("porter")
	if str(R["role"]) == "asker":
		if k % 2 == 1:
			c["look"] = "asker2"
		var lot: float = _h(ci, 613) * float(COMMONS.reduce(func(a: float, q: Array) -> float: return a + float(q[1]), 0.0))
		for q: Array in COMMONS:
			lot -= float(q[1])
			if lot < 0.0:
				c["tier"] = q[0]
				c["says"] = "%s, %s" % [c["says"], q[2]]
				break
	c["tier"] = SHOP_DRESS.get(work, c["tier"])
	if str(R["role"]) in ["proxy", "pensioner"] and k % 3 == 1:
		c["look"] = "clerk"
	var sx := "f" if _h(ci, 5) < 0.5 else "m"
	var nm: Dictionary = KSimNames.draw_person("sanctum", str(c["id"]), "eternian", sx, "common", {}, seed)
	c["person_name"] = str(nm.get("typed", c["id"]))
	c["name"] = c["person_name"]
	c["name_key"] = str(nm.get("key", ""))
	c["name_gloss"] = str(nm.get("gloss", ""))
	c["name_culture"] = str(nm.get("culture", ""))
	c["body"] = KSimNames.body_from_sex(str(nm.get("sex", sx)), ci)
	c["number"] = "%d-%04d" % [1 + int(_h(ci, 9) * 6.0), 1000 + int(_h(ci, 11) * 8999.0)]      # the State's name for him (*proposed*)
	c["sched"] = _schedule(c, str(R["day"]))
	needs.call("init_person", c, int(c["seed"]))
	return c


## a person's day: [hour, act] from midnight, wrapping
func _schedule(c: Dictionary, day: String) -> Array:
	var out: Array = []
	match day:
		"turn":
			var w: float = TURNS[str(c["turn"])]
			var commute := walk_min(str(c["home"]), str(c["work"])) / 60.0
			for r: Array in [[-9.0, "SLEEP"], [-0.5 - maxf(0.6, commute), "EAT"], [0.0, "WORK"], [4.4, "PAIL"], [4.9, "WORK"], [8.0, "FREE"], [11.4, "EAT"], [12.3, "REST"]]:
				out.append([fposmod(w + float(r[0]), 24.0), r[1]])
		"clerk":
			out = [[21.4, "SLEEP"], [5.6, "EAT"], [7.0, "WORK"], [11.6, "EAT"], [12.7, "WORK"], [17.0, "EAT"], [18.0, "FREE"]]
		"porter":
			var s := 0.0 if int(c["k"]) < 3 else 5.0
			for r: Array in [[20.6, "SLEEP"], [4.3, "EAT"], [5.4, "WORK"], [10.4, "PAIL"], [10.9, "WORK"], [15.0, "FREE"], [18.2, "EAT"], [19.0, "REST"]]:
				out.append([fposmod(float(r[0]) + s, 24.0), r[1]])
		"proxy":
			var s := (_h(int(c["i"]), 3) - 0.5) * 2.4
			for r: Array in [[22.0, "SLEEP"], [6.3, "EAT"], [7.6, "WORK"], [12.2, "PAIL"], [12.8, "WORK"], [16.6, "FREE"], [19.4, "EAT"], [20.4, "REST"]]:
				out.append([fposmod(float(r[0]) + s, 24.0), r[1]])
		"gardener":
			out = [[21.0, "SLEEP"], [5.4, "EAT"], [6.4, "WORK"], [11.2, "PAIL"], [11.8, "WORK"], [15.5, "FREE"], [18.6, "EAT"], [19.6, "REST"]]
		"kin":
			out = [[21.5, "SLEEP"], [6.4, "EAT"], [7.8, "WORK"], [12.4, "PAIL"], [13.0, "WORK"], [17.0, "FREE"], [19.0, "EAT"], [20.0, "REST"]]
		"asker":
			out = [[21.0, "SLEEP"], [5.0, "EAT"], [6.2, "ASK"], [11.9, "PAIL"], [12.4, "ASK"], [17.3, "EAT"], [18.2, "REST"]]
		_:
			var s := (_h(int(c["i"]), 3) - 0.5) * 1.6
			for r: Array in [[21.2, "SLEEP"], [6.0, "EAT"], [7.2, "FREE"], [12.2, "EAT"], [13.0, "REST"], [14.2, "FREE"], [18.5, "EAT"], [19.4, "REST"]]:
				out.append([fposmod(float(r[0]) + s, 24.0), r[1]])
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
	var add := func(st: Dictionary) -> void:
		for g: String in st:
			out[g] = float(out.get(g, 0.0)) + float(st[g])
	for id: String in place_ids:
		add.call((places[id] as Dictionary)["stock"])
	for hh: Dictionary in households:
		add.call(hh["pantry"])
	for c: Dictionary in citizens:
		add.call(c["bag"])
	for cv: Dictionary in caravans:
		if str(cv["state"]) == "here":
			add.call(cv["cargo"])
	return out


static func kg_m3(g: String) -> float:
	return float(SimPlan.KG_M3.get(g, 400.0))


static func _kg_m3_of(st: Dictionary) -> Vector2:
	var kg := 0.0
	var m3 := 0.0
	for g: String in st:
		var q := float(st[g])
		if q > 0.0:
			kg += q
			m3 += q / kg_m3(g)
	return Vector2(kg, m3)


func held(pid: String) -> Vector2:
	return _kg_m3_of((places[pid] as Dictionary)["stock"])


static func _room(st: Dictionary, cap_kg: float, cap_m3: float, g: String) -> float:
	var h := _kg_m3_of(st)
	return maxf(0.0, minf(cap_kg - h.x, (cap_m3 - h.y) * kg_m3(g)) - 1e-6)


## a good goes in the pieces that are for it, where the place has them (SimPlan.BOX), and no further than the whole place holds
func room_for(pid: String, g: String) -> float:
	var p: Dictionary = places[pid]
	var all := _room(p["stock"], float(p["cap_kg"]), float(p["cap_m3"]), g)
	var box := str(SimPlan.BOX.get(g, ""))
	var n := 0
	for e: Dictionary in (p["containers"] as Array):
		n += int(e["n"]) if str(e["prop"]) == box else 0
	if n == 0:
		return all
	var same := {}
	for q: String in (p["stock"] as Dictionary):
		if str(SimPlan.BOX.get(q, "")) == box:
			same[q] = p["stock"][q]
	return minf(all, _room(same, float(SimPlan.HOLDS[box][0]) * n, float(SimPlan.HOLDS[box][1]) * n, g))


## how many of a place's pieces of a kind have something in them (what is drawn: a sack with nothing in it is folded and put away)
func pieces_at(pid: String, prop: String) -> int:
	var n := 0.0
	var st := _stock_at(pid)
	for g: String in st:
		if str(SimPlan.BOX.get(g, "")) == prop:
			n += ceilf(float(st[g]) / minf(float(SimPlan.HOLDS[prop][0]), float(SimPlan.HOLDS[prop][1]) * kg_m3(g)) - 1e-6)
	return int(n)


## puts what fits of kg into a place, a good that has a share of it (`KEEP`) no further than a half over that share
func _put(p: Dictionary, g: String, kg: float) -> float:
	var q := minf(kg, room_for(str(p["id"]), g))
	if q <= 0.0:
		return 0.0
	(p["stock"] as Dictionary)[g] = float((p["stock"] as Dictionary).get(g, 0.0)) + q
	return q


func _take(st: Dictionary, g: String, kg: float) -> float:
	var q := minf(kg, float(st.get(g, 0.0)))
	if q <= 0.0:
		return 0.0
	st[g] = float(st[g]) - q
	if float(st[g]) < 1e-7:
		st.erase(g)
	return q


func _bag_kg(c: Dictionary) -> float:
	return _kg_m3_of(c["bag"]).x


func _bag_add(c: Dictionary, g: String, kg: float) -> void:
	if kg > 0.0:
		(c["bag"] as Dictionary)[g] = float((c["bag"] as Dictionary).get(g, 0.0)) + kg


func _pantry_room(hh: Dictionary, g: String) -> float:
	return _room(hh["pantry"], float(hh["cap_kg"]), float(hh["cap_m3"]), g)


func _short(g: String, q: float) -> void:
	if q > 1e-6:
		short[g] = float(short.get(g, 0.0)) + q


## a place's goods, or the caravan's that stands at it (a dock holds nothing of its own)
func _stock_at(pid: String) -> Dictionary:
	if str(places[pid]["kind"]) == "dock":
		for cv: Dictionary in caravans:
			if str(cv["place"]) == pid and str(cv["state"]) == "here":
				return cv["cargo"]
	return places[pid]["stock"]


func _seed_stocks() -> void:
	for pid: String in KEEP:
		for g: String in KEEP[pid]:      # (the near side's store as a boat finds it: a day's bread short)
			_put(places[pid], g, float(KEEP[pid][g]) * (0.72 if pid == "near.store" else 1.0))
	_put(places["farm"], "greens", 14.0)
	_put(places["reg.desks"], "files", 6.0)
	_put(places["reg.desks"], "paper", 30.0)
	for i in households.size():
		var hh: Dictionary = households[i]
		var n := float((hh["members"] as Array).size())
		var d := 1.4 + 1.8 * _h(i, 31)
		for g: String in MEAL[str(hh["side"])]:
			var q := minf(n * MEALS_DAY * float(MEAL[str(hh["side"])][g]) * d, _pantry_room(hh, g))
			(hh["pantry"] as Dictionary)[g] = q


# ================================================================================================================ money
func _open_accounts() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "State tally", "talent": 0.02}})
	for q: Array in [[CHEST, "sanctum", "treasury", "the house's chest", 900], [TILL, "shop.provisions", "workplace", "the provisioner's till", 20], [TRUNK, "ministry", "trader", "the Ministry of Stores", 4000],
		[CANAL, "canal", "trader", "the canal porters", 100], ["player", "player", "player", "your purse", 40]]:
		kmoney.call("account", {"id": q[0], "owner": q[1], "kind": q[2], "currency": CURRENCY, "settlement": "sanctum", "name": q[3]})
		kmoney.call("mint", q[0], int(q[4]) * KMoney.MINOR, "opening")
	var specs := {}
	for g: String in GOODS:
		specs["sn_" + g] = {"label": {"grain": "Grain", "roots": "Snow roots", "greens": "Greens", "tea": "Tea", "paper": "Paper", "files": "Files"}[g], "unit_kg": 1.0, "food": g in ["grain", "roots", "greens", "tea"], "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _open_purses() -> void:
	for hh: Dictionary in households:
		kmoney.call("account", {"id": hh["purse"], "owner": hh["id"], "kind": "household", "currency": CURRENCY, "settlement": "sanctum", "name": "the purse of %s" % str(places[hh["home"]]["name"])})
		kmoney.call("mint", hh["purse"], (12 if str(hh["side"]) == "far" else 2) * KMoney.MINOR, "opening")


func _bal(acct: String) -> float:
	return float(kmoney.call("balance", acct)) / float(KMoney.MINOR)


func _pay(from: String, to: String, sum: float, why: String) -> float:
	var n := int(floor(sum * float(KMoney.MINOR) + 1e-6))
	if n <= 0 or from == to:
		return 0.0
	return float(kmoney.call("pay", from, to, n, why)) / float(KMoney.MINOR)


func _money_total() -> float:
	var s := 0.0
	for a: Dictionary in kmoney.call("accounts"):
		s += float(kmoney.call("balance", str(a["id"])))
	return s / float(KMoney.MINOR)


func reset_ledger() -> void:
	if not kmoney.call("has", str((households[0] as Dictionary)["purse"])):
		_open_purses()
	ledger = {}
	short = {}
	var h := _holdings()
	for g: String in h:
		_book("opening", g, float(h[g]))
	kmoney.call("open_books")
	books.call("rebase", _books_totals())


func get_ledger_report() -> Dictionary:
	var h := _holdings()
	var worst := 0.0
	var rows := {}
	for g: String in ledger:
		var L: Dictionary = ledger[g]
		var res: float = float(h.get(g, 0.0)) - (float(L["opening"]) + float(L["made"]) + float(L["imported"]) - float(L["exported"]) - float(L["consumed"]) - float(L["spoiled"]) - float(L["stolen"]))
		rows[g] = {"closing": h.get(g, 0.0), "made": L["made"], "consumed": L["consumed"], "imported": L["imported"], "exported": L["exported"], "stolen": L["stolen"], "spoiled": L["spoiled"], "residual": res}
		worst = maxf(worst, absf(res))
	var mres := 0.0
	var bad: Array = kmoney.call("check")
	for b: Dictionary in bad:
		mres += float(int(b["have"]) - int(b["want"])) / float(KMoney.MINOR)
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows, "chest": _bal(CHEST), "money_total": _money_total()}


func _books_totals() -> Dictionary:
	var out := {"made": {}, "used": {}, "short": short.duplicate(), "exported": {}, "imported": {}, "spoiled": {}}
	for g: String in ledger:
		for q: Array in [["made", "made"], ["used", "consumed"], ["exported", "exported"], ["imported", "imported"], ["spoiled", "spoiled"]]:
			(out[q[0]] as Dictionary)[g] = float((ledger[g] as Dictionary)[q[1]])
	return out


# ================================================================================================================ the day's tasks
func _hour_of(t: float) -> float:
	return fposmod(t / 60.0, 24.0)


## the block of the schedule at absolute minute t: [index, its start, the next block's start]
func _block_at(c: Dictionary, t: float) -> Array:
	var S: Array = c["sched"]
	var h := _hour_of(t)
	var day0 := floorf(t / 1440.0) * 1440.0
	var bi := S.size() - 1
	for i in S.size():
		if float(S[i][0]) <= h + 1e-6:
			bi = i
	var start := day0 + float(S[bi][0]) * 60.0
	if start > t + 1e-6:
		start -= 1440.0
	var nxt := day0 + float(S[(bi + 1) % S.size()][0]) * 60.0
	while nxt <= t + 1e-6:
		nxt += 1440.0
	return [bi, start, nxt]


func _dest_for(c: Dictionary, act: String) -> String:
	match act:
		"WORK", "PAIL", "ASK":
			return str(c["work"]) if str(c["work"]) != "" else ("forum" if str(c["side"]) == "far" else "reg.ways")
		"FREE", "SOCIALIZE":
			return "reg.ways" if str(c["side"]) == "near" else "forum"
	return str(c["home"])


func _choose_task(c: Dictionary) -> void:
	var t := clock_min
	if not (c["plan"] as Array).is_empty():
		var nx: Array = (c["plan"] as Array).pop_front()
		_assign(c, str(nx[1]), str(nx[0]), t + float(nx[2]))
		return
	var B := _block_at(c, t)
	var S: Array = c["sched"]
	var act := str(S[B[0]][1])
	var nxt_act := str(S[(int(B[0]) + 1) % S.size()][1])
	var nxt_start: float = B[2]
	var dest := _dest_for(c, act)
	var nxt_dest := _dest_for(c, nxt_act)
	var here := int(c["at_node"])
	# set off for the next block in time to be there when it starts
	var lead := walk_min(dest, nxt_dest)
	var lead_now := route_m(here, _node_of(nxt_dest)) / walk_m_min
	if t >= nxt_start - lead_now - 1.0 or t + route_m(here, _node_of(dest)) / walk_m_min >= nxt_start - lead:
		act = nxt_act
		dest = nxt_dest
		var B2 := _block_at(c, nxt_start + 0.5)
		nxt_start = B2[2]
		lead = walk_min(dest, _dest_for(c, str(S[(int(B2[0]) + 1) % S.size()][1])))
	var end_t := maxf(t + 4.0, nxt_start - lead)
	# (one pail a stretch: with it eaten, he goes on to what comes after it)
	if act == "PAIL" and t - float(c.get("pail_at", -INF)) < 100.0:
		act = "ASK" if str(c["role"]) == "asker" else "WORK"
	# a meal missed is eaten at home before the rest or the sleep
	if act in ["REST", "SLEEP"] and t - maxf(float(c.get("last_meal", -INF)), float(c.get("meal_try", -INF))) > 7.0 * 60.0:
		_assign(c, str(c["home"]), "EAT", t + route_m(here, _node_of(str(c["home"]))) / walk_m_min + 25.0)
		return
	if act != "ASK" and act != "PAIL" and c.has("file"):
		_leave_file(c)
	match act:
		"FREE":
			_free_time(c, end_t)
			return
		"ASK":
			if str(c["place"]) == str(c["home"]):
				_take_pail(c)
			_ask(c, end_t)
			return
		"PAIL":
			_pail(c, end_t)
			return
		"WORK":
			if str(c["place"]) == str(c["home"]):
				_take_pail(c)
			if str(c["role"]) in ["porter", "runner"]:
				_haul(c, end_t)
				return
			_work(c, end_t)
			return
	_assign(c, dest, act, end_t)


## a stretch of work: a clerk's is at his own stool to the end of it; a round's, an exchange's or a bed's is one spot after another
func _work(c: Dictionary, end_t: float) -> void:
	var pid := str(c["work"])
	var i := int(c["i"])
	var bucket := int(clock_min)
	var stay := end_t - clock_min
	match str(places[pid]["kind"]):
		"round":
			if str(c["role"]) == "usher":
				_usher(c, end_t)
				return
			stay = 3.0 + 7.0 * _h(i, bucket, 1)
		"exchange":
			stay = 28.0 + 42.0 * _h(i, bucket, 1)
			# (a third of the proxies' talk is at the parapets of their own floors, a whole morning or a whole afternoon of it)
			var hy := (places[c["home"]]["door3"] as Vector3).y
			var rail := "rail.%d" % int(hy)
			if _h(i, int(clock_min / 720.0), 2) < 0.34 and places.has(rail):
				_assign(c, rail, "WORK", minf(end_t, clock_min + stay))
				return
			# (and a few on the roof, by daylight: nobody's own dead can hear them there)
			var q := _h(i, int(clock_min / 720.0), 2)
			if q >= 0.34 and q < 0.44 and _hour_of(clock_min) > 7.2 and _hour_of(clock_min) < 15.6 and _out(c, "roof.prow", "WORK", stay, end_t):
				return
		"farm", "garden":
			stay = 14.0 + 16.0 * _h(i, bucket, 1)
			# (up under the lantern there is a table laid in the tea: one goes and sits down at it, a quarter of the time)
			if str(c["role"]) == "lanterner" and _h(i, bucket, 5) < 0.30:
				_assign(c, pid, "SIT", minf(end_t, clock_min + 0.6 * stay))
				return
		"house", "clinic":
			stay = 20.0 + 30.0 * _h(i, bucket, 1)
	_assign(c, pid, "WORK", minf(end_t, clock_min + stay))


## an usher's round: what has been given up at the screen goes behind it on his tray, in by the door at the end of one aisle and out again
## by the other's; then a while about the hall. (No petitioner is told where one goes on from here. He can see where they go: with two
## of them about, each of the doors opens every forty seconds or so)
func _usher(c: Dictionary, end_t: float) -> void:
	var leg := int(c.get("leg", 3 * int(c["k"]) + 2)) + 1
	c["leg"] = leg
	var w := (leg / 3 + int(c["k"]) / 2) % 2 == 0
	var to: String = ["pet.trays", "near.slips.w" if w else "near.slips.e", str(c["work"])][leg % 3]
	c["tray"] = leg % 3 == 1
	var stay: float = [1.0, 1.2, 2.0][leg % 3] + float([0.8, 0.6, 4.0][leg % 3]) * _h(int(c["i"]), int(clock_min), 1)
	_assign(c, to, "WORK", minf(end_t, clock_min + route_m(int(c["at_node"]), _node_of(to)) / walk_m_min + stay))


## the pail: eaten from the bag where one is posted, on a bench if the place has one, or standing in the file, which nobody leaves
func _pail(c: Dictionary, end_t: float) -> void:
	c["pail_at"] = clock_min
	if str(c["place"]) == str(c["home"]):
		_take_pail(c)
	if c.has("file") or _in_line(c) or (_old_hand(c) and str(c["place"]) == "near.fore" and c.has("seat")):
		c["act"] = "PAIL"
		c["task_end"] = maxf(clock_min + 14.0, float(c["t1"]) + 14.0)
		return
	# (a long way above the Forum, or below it, he eats it where he is: he would be called back up before he had come down)
	if str(c["side"]) == "far" and str(c["place"]) != str(c["home"]) and places.has(c["place"]) and route_m(int(c["at_node"]), _node_of("forum")) / walk_m_min > 12.0:
		_assign(c, str(c["place"]), "PAIL", minf(end_t, clock_min + 24.0))
		return
	if str(c["side"]) == "far" and str(c["work"]) in ["forum.exchange", "roll.book", "forum.tea"] or str(c["work"]).begins_with("shop."):
		_assign(c, "forum", "PAIL", minf(end_t, clock_min + 30.0))
		return
	_assign(c, str(c["work"]), "PAIL", minf(end_t, clock_min + 24.0))


func _errand_due(c: Dictionary, hh: Dictionary) -> bool:
	if str(hh["side"]) != "far" or (clock_min < float(hh["runner_due"]) and str(hh["runner"]) != str(c["id"])):
		return false
	var n := float((hh["members"] as Array).size())
	var days := INF
	for g: String in ["grain", "greens", "tea"]:
		days = minf(days, float((hh["pantry"] as Dictionary).get(g, 0.0)) / maxf(1e-6, n * MEALS_DAY * float(MEAL["far"][g])))
	return days < 1.6


## the free hours: the household's errand when the pantry is low; else a while of one thing, then another
func _free_time(c: Dictionary, end_t: float) -> void:
	var hh := _hh(c)
	var home := str(c["home"])
	var t := clock_min
	if _errand_due(c, hh):
		var m := route_m(int(c["at_node"]), _node_of("shop.provisions")) / walk_m_min + 10.0 + walk_min("shop.provisions", home) + 5.0
		if t + m < end_t:
			hh["runner"] = c["id"]
			hh["runner_due"] = t + m + 40.0
			c["plan"] = [["STOW", home, 4.0]]
			_assign(c, "shop.provisions", "BUY", t + 8.0)
			return
	# (what he is in the mood for lasts an hour and a half; the spots he takes for it are near one another)
	var r := _h(int(c["i"]), int(t / 95.0 + _h(int(c["i"]), 1)), 4)
	var dur := 20.0 + 34.0 * _h(int(c["i"]), int(t), 5)
	var until := minf(end_t, t + dur)
	if str(c["side"]) == "near":
		# (by evening the hall is empty of those who ask, and belongs to those who work it)
		if r < 0.5 and _hour_of(t) > 17.2:
			_assign(c, "pet.hall", "SIT", until)
		elif r < 0.42 and _hour_of(t) > 6.5 and _out(c, "near.atrium", "SOCIALIZE" if r < 0.26 else "READ", dur, end_t):
			return
		elif r < 0.55 and _hour_of(t) > 6.5 and _hour_of(t) < 17.5 and _out(c, "near.fore", ["SOCIALIZE", "SIT", "READ"][int(c["i"]) % 3], dur, end_t):
			return
		elif r < 0.75:
			_assign(c, "reg.ways", "SOCIALIZE", until)
		else:
			_assign(c, "und.pool", "READ", until)
		return
	var thirsty := float((c["nd"] as Dictionary)["drink"]) > 40.0
	if thirsty and _bal(str(hh["purse"])) > 1.0 and r < 0.7:
		_assign(c, "forum.tea", "TEA", t + 6.0)
		c["plan"] = [["SIT", "forum", 16.0 + 10.0 * r]]
		return
	if r < 0.36:
		_assign(c, "forum", "SIT", until)
	elif r < 0.52:
		_assign(c, "forum.exchange", "SOCIALIZE", until)
	elif r < 0.62 and _hour_of(t) > 7.0 and _hour_of(t) < 16.4 and _out(c, "roof.prow", ["SOCIALIZE", "SIT", "READ"][int(c["i"]) % 3], dur, end_t):      # (and up into the sun, while there is any)
		return
	elif r < 0.72:
		_assign(c, "roll.names", "READ", until)
	elif r > 0.93:
		_assign(c, "forum.lift", "SOCIALIZE", until)
	else:
		var hy := int((places[home]["door3"] as Vector3).y)
		_assign(c, ("rail.%d" % hy) if places.has("rail.%d" % hy) else "rail.145", "LEAN", until)


## out for a while to a place that is a way off. The stay is counted from when he gets there (the roof is fifty minutes by lift and
## stair from the Forum: an hour's leave was all spent on the way), and nobody sets out who could not stay ten minutes
func _out(c: Dictionary, dest: String, act: String, stay: float, end_t: float) -> bool:
	var way := route_m(int(c["at_node"]), _node_of(dest)) / walk_m_min
	if clock_min + way + 10.0 > end_t:
		return false
	_assign(c, dest, act, minf(end_t, clock_min + way + stay))
	return true


## at his post now, with the pail still to come before he goes home
func _pail_ahead(c: Dictionary) -> bool:
	var S: Array = c["sched"]
	var i: int = _block_at(c, clock_min)[0]
	for k in S.size():
		var act := str(S[(i + k) % S.size()][1])
		if act == "PAIL":
			return true
		if not (act in ["WORK", "ASK"]):
			return false
	return false


## (he fills it up to one meal: what is left in it from yesterday counts, a sack of somebody else's on his shoulder does not)
func _take_pail(c: Dictionary) -> void:
	var pn: Dictionary = _hh(c)["pantry"]
	var M: Dictionary = MEAL[str(c["side"])]
	var job: Dictionary = c["job"]
	var filled := false
	for g: String in M:
		var own := float((c["bag"] as Dictionary).get(g, 0.0))
		if not job.is_empty() and bool(job.get("loaded", false)) and str(job["g"]) == g:
			own -= float(job["kg"])
		var need := float(M[g]) - maxf(own, 0.0)
		if need < 0.001:
			continue
		var q := _take(pn, g, need)
		_bag_add(c, g, q)
		_short(g, need - q)
		filled = filled or q > 0.0
	if filled:
		metrics["pails"] = int(metrics["pails"]) + 1


## send a person to do `act` at a place till `end_t`. The way starts where the body is drawn (KMover) and goes by the graph's nodes,
## kept a little to the right of each stretch, to the spot
func _assign(c: Dictionary, dest: String, act: String, end_t: float) -> void:
	if not places.has(dest):
		dest = str(c["home"])
	var sat := c.has("seat") and not bool(c.get("on_foot", false)) and clock_min >= float(c["t1"])
	var s := _pick_spot(c, places[dest], act)
	if s.is_empty() and (act in HAND_ACTS or act == "TEA"):
		# nothing passes from hand to hand across a room: in a ward one squeezes in at the door; at a counter one waits near by for a
		# place at it, and comes back (a porter's load is still his: `_haul` sends him again)
		if str(places[dest]["kind"]) == "home":
			_release(c)
			s = {"at": (places[dest]["door3"] as Vector3) + Vector3(0.5 * _h(int(c["i"]), 21), 0, 0.5 * _h(int(c["i"]), 22)), "yaw": 0.0, "node": places[dest]["node"]}
		else:
			if not (act in ["FETCH", "DELIVER"]):
				(c["plan"] as Array).push_front([act, dest, 5.0])
			act = "WAIT"
			end_t = clock_min + 4.0 + 3.0 * _h(int(c["i"]), int(clock_min), 13)
	if s.is_empty():
		# (a full bench, a full parapet: another of the side's places, and at the last one's own room)
		for alt: String in (["forum", "forum.exchange", "rail.145", "roll.names"] if str(c["side"]) == "far" else ["pet.hall", "reg.ways", "und.pool", "near.porters"]):
			if alt != dest:
				s = _pick_spot(c, places[alt], act)
				if not s.is_empty():
					dest = alt
					break
		if s.is_empty():
			dest = str(c["home"])
			act = "REST"
			s = _pick_spot(c, places[dest], act)
		if s.is_empty():
			_release(c)
			s = {"at": c["bed"], "yaw": 0.0, "node": places[dest]["node"]}
	# (one gets up before one goes)
	_go(c, dest, act, end_t, s, RISE_S * KGamePace.game_min_per_s() if sat and c.get("mv_at") is Vector3 and (c["mv_at"] as Vector3).distance_to(s["at"]) > 0.3 else 0.0)


func _go(c: Dictionary, dest: String, act: String, end_t: float, s: Dictionary, wait := 0.0) -> void:
	var from: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
	var to: Vector3 = s["at"]
	var P: PackedVector3Array = walk.get("pos")
	var T: PackedStringArray = walk.get("tag")
	var path: Array = [from]
	var hid: Array = [str(places.get(c["place"], {}).get("kind", "")) == "home"]
	var a := int(c["at_node"])
	var b := int(s["node"])
	if s.has("by"):      # (a step from one place in the line to the next: straight, and down the steps where they are)
		for q: Vector3 in s["by"]:
			path.append(q)
			hid.append(false)
	elif from.distance_to(to) > 3.2 or a != b:
		var ids := route(a, b)
		for i in ids.size():
			var q := P[ids[i]]
			var inn := T[ids[i]] == "in"
			if not inn:
				var d := (P[ids[i + 1]] if i < ids.size() - 1 else to) - (P[ids[i - 1]] if i > 0 else from)
				d.y = 0.0
				if d.length() > 0.2:
					q += d.normalized().cross(Vector3.UP) * _lane_at(c, ids[i])
			path.append(q)
			hid.append(inn)
	path.append(to)
	hid.append(str(places[dest]["kind"]) == "home")
	var L := 0.0
	for i in path.size() - 1:
		L += (path[i] as Vector3).distance_to(path[i + 1])
	c["path"] = path
	c["path_in"] = hid
	c["path_m"] = L
	c["seg"] = 0
	c["seg_m"] = 0.0
	c["t0"] = clock_min + wait
	c["t1"] = clock_min + wait + L / float(c["speed"])
	c["task_end"] = maxf(end_t, float(c["t1"]) + 1.0)
	c["act"] = act
	c["place"] = dest
	c["spot"] = to
	c["spot_yaw"] = float(s["yaw"])
	c["at_node"] = b


## how far to the right of the middle one keeps at a node (another house's ways are not all as wide as these: it may answer otherwise)
func _lane_at(c: Dictionary, _node: int) -> float:
	return c["lane"]


func _arrive_now(c: Dictionary) -> void:
	c["path"] = [c["spot"], c["spot"]]
	c["path_in"] = [false, false]
	c["path_m"] = 0.0
	c["seg"] = 0
	c["seg_m"] = 0.0
	c["t0"] = clock_min
	c["t1"] = clock_min
	# (a load is lifted now, too: two porters stood at their stone for as long as the walk to it would have taken them)
	c["task_end"] = minf(float(c["task_end"]), clock_min + 3.0 + 27.0 * _h(int(c["i"]), 41)) if str(c["act"]) in ["WORK", "SIT", "SOCIALIZE", "LEAN", "READ", "FETCH", "DELIVER"] and str(c["role"]) != "clerk" else float(c["task_end"])


func _release(c: Dictionary) -> void:
	seats.call("release", str(c["id"]))
	c.erase("seat")
	c.erase("seat_for")
	var tk: Variant = c.get("stand", null)
	if tk != null:
		var p: Dictionary = places.get(str(tk[0]), {})
		if not p.is_empty() and str((p["taken"] as Dictionary).get(int(tk[1]), "")) == str(c["id"]):
			(p["taken"] as Dictionary).erase(int(tk[1]))
		c.erase("stand")


## where in a place one does an act: {at, yaw, node}, or {} when it is full
func _pick_spot(c: Dictionary, p: Dictionary, act: String) -> Dictionary:
	var pid := str(p["id"])
	var home := str(p["kind"]) == "home"
	if home and act == "SLEEP":
		_release(c)
		return {"at": c["bed"], "yaw": 0.0, "node": p["node"]}
	if str(c["role"]) == "clerk" and pid == "reg.desks" and act == "WORK":
		var d: Dictionary = (plan.get("desks") as Array)[int(c["k"]) % (plan.get("desks") as Array).size()]
		if bool(seats.call("claim", str(d["seat"]), str(c["id"]))):
			_unstand(c)
			c["seat"] = d["seat"]
			c["seat_for"] = "sit"
			return {"at": seats.call("stand_spot", str(d["seat"])), "yaw": float(seats.call("facing", str(d["seat"]))), "node": d["node"]}
	if SEAT_FOR.has(act) or (act == "READ" and pid == "roll.names" and _h(int(c["i"]), int(clock_min), 8) < 0.3):
		var near: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 and absf((c["mv_at"] as Vector3).y - float(p["deck_y"])) < 3.0 else p["door3"]
		if pid == "near.fore" and _old_hand(c):
			for m: String in _mats:
				if bool(seats.call("claim", m, str(c["id"]))):
					_unstand(c)
					c["seat"] = m
					c["seat_for"] = "social"
					return {"at": seats.call("stand_spot", m), "yaw": float(seats.call("facing", m)), "node": _seat_node[m]}
		if p.has("spread"):      # a great room: each has a corner of it of his own today
			near = (p["spread"] as Array)[mini(int(_h(int(c["i"]), int(clock_min / 100.0), 9) * (p["spread"] as Array).size()), (p["spread"] as Array).size() - 1)]
		var sid := str(seats.call("find", str(SEAT_FOR.get(act, "relax")), near + Vector3(9.0 * (_h(int(c["i"]), int(clock_min), 6) - 0.5), 0, 9.0 * (_h(int(c["i"]), int(clock_min), 7) - 0.5)), pid, 70.0))
		if sid != "" and bool(seats.call("claim", sid, str(c["id"]))):
			_unstand(c)
			c["seat"] = sid
			c["seat_for"] = str(SEAT_FOR.get(act, "relax"))
			return {"at": seats.call("stand_spot", sid), "yaw": float(seats.call("facing", sid)), "node": _seat_node[sid]}
	var spots: Array = p["spots"]
	var taken: Dictionary = p["taken"]
	var pairs: Dictionary = p["pairs"]
	if pid == "near.line":
		var tail := _line_end()
		if tail >= spots.size():
			return {}
		_release(c)
		taken[tail] = str(c["id"])
		c["stand"] = [pid, tail]
		return {"at": spots[tail], "yaw": float(p["yaws"][tail]), "node": int(p["spot_node"][tail])}
	var best := -1
	var bd := INF
	var keeper: bool = act == "WORK" and int(p["posts"]) > 0
	var first := str(p["kind"]) in ["shop", "tea"]        # the keeper's own spot is the first of a shop's
	for i in spots.size():
		if str(taken.get(i, c["id"])) != str(c["id"]) or (first and (i == 0) != keeper):
			continue
		var d := 0.0
		if act in HAND_ACTS or act == "TEA":
			d = (spots[i] as Vector3).distance_to(p["door3"]) + 0.4 * i
		else:
			d = 24.0 * _h(int(c["i"]) * 7 + i, int(clock_min / 3.0), 12)
			if c.get("mv_at") is Vector3:
				d += 0.8 * (spots[i] as Vector3).distance_to(c["mv_at"])
			if pairs.has(i):        # one stands alone there already, waiting to be talked to
				d += -16.0 if str(taken.get(pairs[i], c["id"])) != str(c["id"]) else 5.0
		if c.has("stand") and str(c["stand"][0]) == pid and int(c["stand"][1]) == i:
			d += 30.0
		if d < bd:
			bd = d
			best = i
	if best < 0:
		if home and pid == str(c["home"]):      # (every seat of his own room taken: he sits on his bed)
			_release(c)
			return {"at": c["bed"], "yaw": 0.0, "node": p["node"]}
		return {}
	_release(c)
	taken[best] = str(c["id"])
	c["stand"] = [pid, best]
	return {"at": spots[best], "yaw": float((p["yaws"] as Array)[best]), "node": int((p["spot_node"] as Array)[best])}


## the standing spot let go (a seat was taken: `claim` has let go of any other seat itself)
func _unstand(c: Dictionary) -> void:
	var tk: Variant = c.get("stand", null)
	if tk != null:
		(places[str(tk[0])]["taken"] as Dictionary).erase(int(tk[1]))
		c.erase("stand")


func _complete(c: Dictionary) -> void:
	var act := str(c["act"])
	match act:
		"EAT":
			_eat(c, _hh(c)["pantry"], "home")
		"PAIL":
			_eat(c, c["bag"], "pail")
			if c.has("file"):
				c["last_done"] = [act, str(c["place"]), clock_min]
				c["act"] = "ASK"
				c["task_end"] = _block_at(c, clock_min)[2] if str((c["sched"] as Array)[_block_at(c, clock_min)[0]][1]) == "ASK" else clock_min + 5.0
				return
		"BUY":
			_buy(c, _hh(c))
		"STOW":
			_stow(c, _hh(c))
		"FETCH":
			_fetch(c)
		"DELIVER":
			_deliver(c)
		"TEA":
			_cup(c)
	c["last_done"] = [act, str(c["place"]), clock_min]
	_choose_task(c)


func _eat(c: Dictionary, src: Dictionary, how: String) -> void:
	c["meal_try"] = clock_min
	var got := {}
	var M: Dictionary = MEAL[str(c["side"])]
	for g: String in M:
		var q := _take(src, g, float(M[g]))
		got[g] = q
		if q > 0.0:
			_book("consumed", g, q)
		_short(g, float(M[g]) - q)
	var second := "roots" if str(c["side"]) == "near" else "greens"
	var food := float(got["grain"]) + float(got[second])
	if food >= 0.08:
		c["last_meal"] = clock_min
		needs.call("meal", c, "full" if float(got["grain"]) > 0.02 and float(got[second]) > 0.01 else "single")
		metrics["meals"] = int(metrics["meals"]) + 1
	else:
		metrics["hungry"] = int(metrics["hungry"]) + 1
		c["went_hungry"] = clock_min
	if float(got["tea"]) > 0.001:
		needs.call("meal", c, "drink")
		metrics["drinks"] = int(metrics["drinks"]) + 1
	if how == "home":
		for g2: String in (c["bag"] as Dictionary).keys():
			if g2 in ["paper", "files"]:
				continue
			var q2 := minf(float((c["bag"] as Dictionary)[g2]), _pantry_room(_hh(c), g2))
			if q2 > 0.0:
				_take(c["bag"], g2, q2)
				(_hh(c)["pantry"] as Dictionary)[g2] = float((_hh(c)["pantry"] as Dictionary).get(g2, 0.0)) + q2


## a cup at the stand: the leaf out of the seller's jar, the coin into the till
func _cup(c: Dictionary) -> void:
	var q := _take(places["forum.tea"]["stock"], "tea", CUP_KG)
	if q < CUP_KG * 0.5:
		_short("tea", CUP_KG)
		return
	_book("consumed", "tea", q)
	_pay(str(_hh(c)["purse"]), TILL, CUP_PRICE, "a cup of tea")
	needs.call("meal", c, "drink")
	metrics["drinks"] = int(metrics["drinks"]) + 1


## the errand at the provisioner's: the ward's food for some days, as the pantry, the bag and the purse allow
func _buy(c: Dictionary, hh: Dictionary) -> void:
	var stk: Dictionary = places["shop.provisions"]["stock"]
	var n := float((hh["members"] as Array).size())
	var bought := 0.0
	for g: String in ["grain", "greens", "tea"]:
		var want := n * MEALS_DAY * float(MEAL["far"][g]) * (3.4 if g != "greens" else 2.6) - float((hh["pantry"] as Dictionary).get(g, 0.0)) - float((c["bag"] as Dictionary).get(g, 0.0))
		want = minf(minf(want, _pantry_room(hh, g)), float(c["carry_kg"]) - _bag_kg(c))
		var price := float(PRICE[g]) * MARKUP
		want = minf(want, _bal(str(hh["purse"])) / price)
		var have := float(stk.get(g, 0.0))
		if have < want:
			_short(g, want - have)
		want = floorf(minf(want, have) * 100.0) / 100.0
		if want < 0.01:
			continue
		var paid := _pay(str(hh["purse"]), TILL, want * price, "the provisioner")
		var q := _take(stk, g, minf(want, (paid + 0.011) / price))
		_bag_add(c, g, q)
		bought += q
	if bought > 0.0:
		metrics["purchases"] = int(metrics["purchases"]) + 1


func _stow(c: Dictionary, hh: Dictionary) -> void:
	var bag: Dictionary = c["bag"]
	for g: String in bag.keys():
		var q := minf(float(bag[g]), _pantry_room(hh, g))
		if q > 0.0:
			_take(bag, g, q)
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
	hh["runner_due"] = clock_min


# ================================================================================================================ those who ask
## the hall by day: a place in a file if there is one behind the last, else a bench under the statues for a while
func _ask(c: Dictionary, end_t: float) -> void:
	if c.has("file") or _in_line(c):
		c["act"] = "ASK"
		c["task_end"] = end_t
		return
	if _old_hand(c):      # (his number is good till the afternoon; he knows when to go in)
		if str(c["place"]) == "near.fore" and c.has("seat"):
			c["act"] = "SIT"
			c["task_end"] = end_t
		else:
			_assign(c, "near.fore", "SIT", end_t)
		return
	var rested := clock_min - float(c.get("heard_at", -INF)) > 90.0
	if rested and end_t - clock_min > 45.0:
		for s: String in (["w", "e"] if int(c["i"]) % 2 == 0 else ["e", "w"]):
			var F: Array = files[s]
			var last := -1
			for j in F.size():
				if str(F[j]) != "":
					last = j
			if last + 1 < F.size():
				_release(c)
				F[last + 1] = c["id"]
				c["file"] = [s, last + 1]
				_go(c, "pet.hall", "ASK", end_t, _slot(s, last + 1))
				return
	# no room at the end of either file: he sits in the hall, or stands in the line at the door for a number, or goes out for a while,
	# for the air, as far as the pool or the trees
	if end_t - clock_min > 40.0:
		var m := _h(int(c["i"]), int(clock_min / 100.0), 8)
		var a_while := minf(end_t, clock_min + 24.0 + 30.0 * _h(int(c["i"]), int(clock_min), 3))
		if clock_min - float(c.get("number_at", -INF)) > 200.0 and _line_end() < (places["near.line"]["spots"] as Array).size() and str(c["place"]) != "near.line":
			_assign(c, "near.line", "ASK", end_t)
			return
		if m < 0.19:
			_assign(c, "near.atrium", "SOCIALIZE" if int(c["i"]) % 3 > 0 else "READ", a_while)
			return
		if m < 0.48:
			_assign(c, "near.fore", ["SOCIALIZE", "SIT", "SOCIALIZE", "READ"][int(c["i"]) % 4], a_while)
			return
	_assign(c, "pet.hall", "READ" if _h(int(c["i"]), int(clock_min), 11) < 0.24 else "SIT", minf(end_t, clock_min + 12.0 + 16.0 * _h(int(c["i"]), int(clock_min), 3)))


## one in ten has been here before, and brought a mat (sn_z_gate.gd `MATS`)
func _old_hand(c: Dictionary) -> bool:
	return str(c["role"]) == "asker" and int(c["k"]) % 10 == 7


## the first free place behind the last who already stands in the line (those on their way to it have the places after his)
func _line_end() -> int:
	var taken: Dictionary = places["near.line"]["taken"]
	var end := 0
	for i: int in taken:
		var o := _cit(str(taken[i]))
		if not o.is_empty() and (clock_min >= float(o["t1"]) or float(o["path_m"]) < 7.5):
			end = maxi(end, i + 1)
	while taken.has(end):
		end += 1
	return end


## whether one has a place in the line out of doors, which nobody gives up but at the door
func _in_line(c: Dictionary) -> bool:
	return c.has("stand") and str(c["stand"][0]) == "near.line" and str(c["place"]) == "near.line" and clock_min - float(c.get("number_at", -INF)) > 1.0


func _slot(s: String, j: int) -> Dictionary:
	return {"at": plan.get("files")[s][j], "yaw": float(plan.call("yaw_of", "petitions", PI)), "node": plan.get("file_nodes")[s][j]}


func _leave_file(c: Dictionary) -> void:
	var f: Array = c["file"]
	if str((files[f[0]] as Array)[int(f[1])]) == str(c["id"]):
		(files[f[0]] as Array)[int(f[1])] = ""
	c.erase("file")


## the files move up: whoever stands with an empty place before him steps into it, a breath after the one ahead; the head of each
## kneels until the screen has done with him (it does not say so; the lamp behind it goes to the other side)
func _tick_files() -> void:
	for s: String in ["w", "e"]:
		var F: Array = files[s]
		var head := _cit(str(F[0]))
		if not head.is_empty() and clock_min >= float(head["t1"]) and str(head["act"]) == "ASK":
			if float(hear[s]) <= 0.0:
				hear[s] = clock_min + HEAR_MIN * (0.8 + 0.5 * _h(int(head["i"]), int(clock_min / 1440.0), 6))
			elif clock_min >= float(hear[s]):
				hear[s] = 0.0
				_leave_file(head)
				head["heard_at"] = clock_min
				head["heard"] = int(head["heard"]) + 1
				metrics["heard"] = int(metrics["heard"]) + 1
				_choose_task(head)
		for j in range(1, F.size()):
			if str(F[j - 1]) != "" or str(F[j]) == "":
				continue
			var c := _cit(str(F[j]))
			if clock_min < float(c["t1"]):
				continue
			F[j - 1] = c["id"]
			F[j] = ""
			c["file"] = [s, j - 1]
			var act := str(c["act"])
			var till := float(c["task_end"])
			_go(c, "pet.hall", act, till, _slot(s, j - 1), 0.10 + 0.12 * _h(int(c["i"]), j))
			c["task_end"] = maxf(till, float(c["t1"]) + 0.5)
	_tick_line()


## the line out of doors: its first is let in every few minutes, and the rest step up, each when he has seen that the one before him has
## (`NOTICE_MIN`), so that the step runs back along the line, round the pool and out through the gate, and the next is on its way
## before it has got there. One who finds more than one place empty before him walks up to the last back in one go, along the line
const LINE_MIN := 4.4
const NOTICE_MIN := 0.16
var _line_at := 0.0
var _gap_at := {}            # place in the line -> since when it has stood empty
func _tick_line() -> void:
	var p: Dictionary = places["near.line"]
	var taken: Dictionary = p["taken"]
	var spots: Array = p["spots"]
	var by: Dictionary = p.get("by", {})
	var first := _cit(str(taken.get(0, "")))
	if not first.is_empty() and clock_min >= float(first["t1"]) and clock_min >= _line_at:
		_line_at = clock_min + LINE_MIN * (0.7 + 0.6 * _h(int(first["i"]), int(clock_min), 14))
		first["number_at"] = clock_min
		_choose_task(first)
	var to := 0              # the first place that nobody has, before this one
	for j in spots.size():
		if not taken.has(j):
			if not _gap_at.has(j):
				_gap_at[j] = clock_min
			continue
		_gap_at.erase(j)
		if to == j:
			to = j + 1
			continue
		var c := _cit(str(taken[j]))
		var at := float(_gap_at.get(j - 1, clock_min)) + NOTICE_MIN * (0.6 + 0.8 * _h(int(c.get("i", 0)), j))
		if c.is_empty() or clock_min < float(c["t1"]) or clock_min < at:
			to = j + 1
			continue
		taken.erase(j)
		taken[to] = str(c["id"])
		_gap_at.erase(to)
		_gap_at[j] = at
		c["stand"] = ["near.line", to]
		var way: Array = []
		for q in range(j, to, -1):
			way.append_array(by.get(q, []))
			if q - 1 > to:
				way.append(spots[q - 1])
		var till := float(c["task_end"])
		_go(c, "near.line", str(c["act"]), till, {"at": spots[to], "yaw": float(p["yaws"][to]), "node": int(p["spot_node"][to]), "by": way})
		c["task_end"] = maxf(till, float(c["t1"]) + 0.5)
		to += 1


# ================================================================================================================ those who carry
## a porter's or a runner's turn: the next load of his own kind, fetched and delivered in his arms; between loads he waits at his post
func _haul(c: Dictionary, end_t: float) -> void:
	var job: Dictionary = c["job"]
	if job.is_empty() and clock_min >= end_t - 25.0:
		_assign(c, _dest_for(c, "FREE"), "SOCIALIZE", end_t)
		return
	var minds := str(c["side"]) == "near" and str(c["role"]) == "porter" and int(c["k"]) == 0      # (one of them keeps the store, and leaves it for the boats only)
	if job.is_empty():
		job = _claim_job(c, "near.dock" if minds else "")
	if job.is_empty():
		var w := str(c["work"])
		if str(c["role"]) == "runner":
			w = "reg.dispatch" if _h(int(c["i"]), int(clock_min), 9) < 0.5 else "reg.desks"
		elif str(c["side"]) == "near" and not minds:
			w = "near.porters" if _h(int(c["i"]), int(clock_min), 9) < 0.35 else "near.store"
		_assign(c, w, "WORK", minf(end_t, clock_min + 6.0 + 8.0 * _h(int(c["i"]), int(clock_min), 10)))
		return
	if not bool(job.get("loaded", false)):
		_assign(c, str(job["from"]), "FETCH", clock_min + 3.0)
	else:
		_assign(c, str(job["to"]), "DELIVER", clock_min + 3.0)


## the nearest load; but the emptier a ward's chest is, the sooner it is his turn. from: only a load from there
func _claim_job(c: Dictionary, from := "") -> Dictionary:
	var best := {}
	var bd := INF
	for j: Dictionary in jobs:
		if str(j["by"]) != "" or str(j["who"]) != str(c["role"]) or str(j["side"]) != str(c["side"]) or (from != "" and str(j["from"]) != from):
			continue
		var d := route_m(int(c["at_node"]), _node_of(str(j["from"]))) + float(j.get("late", 0.0))
		var to: Dictionary = places[str(j["to"])]
		if str(to["kind"]) == "home":
			var hh: Dictionary = households[int(to["hh"])]
			var day := (hh["members"] as Array).size() * MEALS_DAY * float((MEAL[str(hh["side"])] as Dictionary).get(str(j["g"]), 0.0))
			d -= 220.0 * clampf(1.5 - float((hh["pantry"] as Dictionary).get(str(j["g"]), 0.0)) / maxf(day, 0.001), 0.0, 1.5)
		if d < bd:
			bd = d
			best = j
	if not best.is_empty():
		best["by"] = c["id"]
		c["job"] = best
	return best


func _fetch(c: Dictionary) -> void:
	var job: Dictionary = c["job"]
	if job.is_empty():
		return
	var g := str(job["g"])
	var q := _take(_stock_at(str(job["from"])), g, minf(float(job["kg"]), float(c["carry_kg"]) - _bag_kg(c)))
	if q > 0.0:
		_bag_add(c, g, q)
		job["loaded"] = true
		job["kg"] = q
	else:
		jobs.erase(job)
		c["job"] = {}


func _deliver(c: Dictionary) -> void:
	var job: Dictionary = c["job"]
	if job.is_empty():
		return
	var g := str(job["g"])
	var have := minf(float(job["kg"]), float((c["bag"] as Dictionary).get(g, 0.0)))
	var dst: Dictionary = places[str(job["to"])]
	var q := 0.0
	if str(dst["kind"]) == "home":
		var hh: Dictionary = households[int(dst["hh"])]
		q = minf(have, _pantry_room(hh, g))
		if q > 0.0:
			(hh["pantry"] as Dictionary)[g] = float((hh["pantry"] as Dictionary).get(g, 0.0)) + q
	else:
		q = _put(dst, g, have)
	_take(c["bag"], g, q)
	metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
	metrics["carried_kg"] = float(metrics["carried_kg"]) + q
	if have - q > 1e-6:
		# no room there: the rest goes back where it came from
		metrics["undelivered_kg"] = float(metrics["undelivered_kg"]) + have - q
		var back := "near.store" if str(c["side"]) == "near" else "far.store"
		if str(job["to"]) != back and g != "files":
			job["to"] = back
			job["kg"] = have - q
			return
	jobs.erase(job)
	c["job"] = {}


func _job_kg(from: String, to: String, g: String) -> float:
	var s := 0.0
	for j: Dictionary in jobs:
		if (from == "*" or str(j["from"]) == from) and (to == "*" or str(j["to"]) == to) and str(j["g"]) == g:
			s += float(j["kg"])
	return s


func _add_job(who: String, side: String, from: String, to: String, g: String, kg: float, late := 0.0) -> void:
	if kg < (0.3 if g in ["tea", "files"] else 2.0):
		return
	_job_seq += 1
	jobs.append({"id": "job.%d" % _job_seq, "who": who, "side": side, "from": from, "to": to, "g": g, "kg": minf(kg, 26.0), "by": "", "late": late})


## the hour's loads: the dock's cargo to the store, the stores to whoever is short
func _plan_jobs() -> void:
	for side: String in ["near", "far"]:
		var dock := side + ".dock"
		var store := side + ".store"
		var cargo := _stock_at(dock)
		for g: String in cargo.keys():
			var left := float(cargo[g]) - _job_kg(dock, "*", g)
			var room := room_for(store, g) - _job_kg("*", store, g)
			while left > 0.3 and room > 0.3:
				var k := minf(26.0, minf(left, room))
				if left - k > 0.0 and left - k < 2.5 and k > 5.0:      # (nobody is sent for a handful: the last two loads share it)
					k = left * 0.5
				_add_job("porter", side, dock, store, g, k, -200.0)      # (before the round of the wards, but not before an empty chest)
				left -= k
				room -= k
	var top := func(side: String, from: String, to: String, g: String, want: float, part: float) -> void:
		var hh_to: bool = str(places[to]["kind"]) == "home"
		var st: Dictionary = households[int(places[to]["hh"])]["pantry"] if hh_to else places[to]["stock"]
		var lack: float = want - float(st.get(g, 0.0)) - _job_kg("*", to, g)
		var have: float = float((places[from]["stock"] as Dictionary).get(g, 0.0)) - _job_kg(from, "*", g)
		if lack >= want * part:
			_add_job("porter", side, from, to, g, minf(lack, have))
	for g: String in KEEP["shop.provisions"]:
		top.call("far", "farm" if g == "greens" else "far.store", "shop.provisions", g, KEEP["shop.provisions"][g], 0.35)
	top.call("far", "far.store", "forum.tea", "tea", KEEP["forum.tea"]["tea"], 0.4)
	top.call("near", "near.store", "reg.desks", "paper", 34.0, 0.4)
	# the dole: each ward and each row of the hostel its three days, when under half of it is left
	for hh: Dictionary in households:
		if str(hh["side"]) == "near":
			for g: String in MEAL["near"]:
				top.call("near", "near.store", str(hh["home"]), g, float((hh["members"] as Array).size()) * MEALS_DAY * float(MEAL["near"][g]) * 3.0, 0.5)
	# the files: an armful at a time to the tubes, and one in three by hand to the great main
	var ready := float((places["reg.desks"]["stock"] as Dictionary).get("files", 0.0)) - _job_kg("reg.desks", "*", "files")
	while ready >= FILE_LOAD and jobs.size() < 60:
		_add_job("runner", "near", "reg.desks", "und.mains" if _job_seq % 3 == 0 else "reg.dispatch", "files", FILE_LOAD)
		ready -= FILE_LOAD


# ================================================================================================================ what comes from outside
func _make_carriers() -> void:
	for q: Array in [["near.canal", "the canal porters", "porters", "near.dock", CANAL_RUN], ["far.trunk", "the trunk's freight car", "train", "far.dock", TRUNK_RUN]]:
		var R: Dictionary = q[4]
		var cv := {"id": q[0], "name": q[1], "kind": q[2], "state": "gone", "door": places[q[3]]["door"], "place": q[3], "cargo": {}, "cap_kg": R["cap_kg"], "cap_m3": R["cap_m3"], "camels": 0, "drovers": 0,
			"arrive": 0.0, "leave": 0.0, "run": R}
		var day0 := floorf(clock_min / 1440.0) * 1440.0
		cv["arrive"] = day0 + float(R["hour"]) * 60.0
		if clock_min > float(cv["arrive"]) + float(R["dwell"]):
			cv["arrive"] = float(cv["arrive"]) + 1440.0
		caravans.append(cv)
	_tick_caravans()


## what its side is short of, as the store and the bearers hold it; paid for out of the chest on the far side, the State's own on the near
func _caravan_in(cv: Dictionary) -> void:
	var near := str(cv["place"]).begins_with("near")
	var store := "near.store" if near else "far.store"
	cv["state"] = "here"
	cv["leave"] = clock_min + float(cv["run"]["dwell"])
	cv["cargo"] = {}
	var cost := 0.0
	for g: String in KEEP[store]:
		var want := maxf(0.0, float(KEEP[store][g]) * 1.15 - float((places[store]["stock"] as Dictionary).get(g, 0.0)))
		var q := floorf(minf(want, _room(cv["cargo"], cv["cap_kg"], cv["cap_m3"], g)) * 10.0) / 10.0
		if q >= (0.5 if g == "tea" else 2.5):      # (nor does a boat bring one)
			cv["cargo"][g] = q
			_book("imported", g, q)
			cost += q * float(PRICE.get(g, 0.4))
	metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
	if not near:
		_pay(CHEST, TRUNK, cost, "the trunk's stores")
		_pay(TRUNK, CHEST, cost, "the Ministry's grant")
	_plan_jobs()


func _tick_caravans() -> void:
	for cv: Dictionary in caravans:
		if str(cv["state"]) == "gone" and clock_min >= float(cv["arrive"]):
			_caravan_in(cv)
		elif str(cv["state"]) == "here" and clock_min >= float(cv["leave"]):
			for g: String in (cv["cargo"] as Dictionary):
				_book("exported", g, float(cv["cargo"][g]))
			cv["cargo"] = {}
			cv["state"] = "gone"
			cv["arrive"] = floorf(float(cv["arrive"]) / 1440.0) * 1440.0 + 1440.0 + float(cv["run"]["hour"]) * 60.0
			for j: Dictionary in jobs.duplicate():
				if str(j["from"]) == str(cv["place"]) and str(j["by"]) == "":
					jobs.erase(j)


# ================================================================================================================ the hour, the night
func _present(pid: String) -> Array:
	var out: Array = []
	for id: String in places[pid]["workers"]:
		var c := _cit(id)
		if str(c["act"]) == "WORK" and str(c["place"]) == pid and clock_min >= float(c["t1"]):
			out.append(c)
	return out


func _at_work() -> int:
	var n := 0
	for c: Dictionary in citizens:
		if str(c["act"]) == "WORK" and clock_min >= float(c["t1"]):
			n += 1
	return n


func _produce_hour() -> void:
	var F: Dictionary = places["farm"]
	var eff := 0.0
	for c: Dictionary in _present("farm"):
		eff += float(needs.call("efficiency", c, clock_min))
	var made := _put(F, "greens", eff * float(F["recipe"]["rate"]) * float(gov_k.get("farm", 1.0)))
	if made > 0.0:
		_book("made", "greens", made)
	# paper into files: at every desk with someone at it
	var D: Dictionary = places["reg.desks"]
	var k := 0.0
	for c: Dictionary in _present("reg.desks"):
		if str(c["role"]) == "clerk":
			k += float(needs.call("efficiency", c, clock_min))
	var pq := _take(D["stock"], "paper", k * PAPER_HR)
	_short("paper", k * PAPER_HR - pq)
	if pq > 0.0:
		_book("consumed", "paper", pq)
		var fq := _put(D, "files", pq)
		_book("made", "files", fq)
	# the tubes and the great main take up what lies in their racks
	for pid: String in ["reg.dispatch", "und.mains"]:
		var st: Dictionary = places[pid]["stock"]
		var q := _take(st, "files", 9.0)
		if q > 0.0:
			_book("exported", "files", q)
			metrics["files_sent"] = float(metrics["files_sent"]) + q


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var pos := 0.0
	for pid: String in ["farm", "shop.provisions"]:
		pos += float((places[pid]["stock"] as Dictionary).get("greens", 0.0))
	for c: Dictionary in citizens:
		if not (c["job"] as Dictionary).is_empty():
			pos += float((c["bag"] as Dictionary).get("greens", 0.0))
	gov_k = governor.call("look", clock_min, books, {"farm": {"out": ["greens"]}}, {}, func(_g: Variant) -> float: return pos, {})


func _night() -> void:
	var stores: Array = []
	for id: String in place_ids:
		if not (places[id]["stock"] as Dictionary).is_empty():
			stores.append(places[id]["stock"])
	for hh: Dictionary in households:
		stores.append(hh["pantry"])
	var rot: Dictionary = KTownSpoil.night(stores, SPOIL, {"whole": false})
	for g: String in rot:
		if g != "kept":
			_book("spoiled", g, float(rot[g]))


func _end_of_day() -> void:
	if _bal(TILL) > 20.0:
		_pay(TILL, CHEST, _bal(TILL) - 20.0, "the provisioner's takings")
	# the wages and the pensions: what a day's food costs and a little over, on the far side; the near side is kept, not paid
	for c: Dictionary in citizens:
		if str(c["side"]) == "far" and _bal(str(_hh(c)["purse"])) < 40.0:
			_pay(CHEST, str(_hh(c)["purse"]), 0.72, "wages")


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
	_stillness(dtm)
	_give_way(dtm)
	_nd_acc += dtm
	if _nd_acc >= 0.5:
		for c: Dictionary in citizens:
			var on_way := clock_min < float(c["t1"])
			needs.call("advance", c, _nd_acc, "WALK" if on_way else str(c["act"]), float(c["labour"]) if str(c["act"]) == "WORK" and not on_way else 0.0, c["rate"])
			if on_way:
				metrics["walk_min"] = float(metrics["walk_min"]) + _nd_acc
		metrics["person_min"] = float(metrics["person_min"]) + _nd_acc * citizens.size()
		_nd_acc = 0.0
	if clock_min >= still_until:
		for c: Dictionary in citizens:
			if clock_min >= float(c["task_end"]):
				_complete(c)
		_file_acc += dtm
		if _file_acc >= 0.1:
			_file_acc = 0.0
			_tick_files()
	var hb := int(clock_min / 60.0)
	if hb != _last_hour_bucket:
		_last_hour_bucket = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
	var db := int(clock_min / 1440.0)
	if db != _last_day_bucket:
		_last_day_bucket = db
		_spoil_due = true
		_end_of_day()
	_tick_caravans()
	if _spoil_due and not _used_now:
		_spoil_due = false
		_night()
	_pose_acc += dtm
	_pose_pass(_pose_acc >= POSE_EVERY)


func set_viewer(p: Vector3) -> void:
	viewer = p


## whoever is about to walk into the walker stops (his task's times slip, so the mover holds him); after a while he goes on, as one does
func _give_way(dtm: float) -> void:
	if viewer == Vector3.INF:
		return
	for c: Dictionary in citizens:
		if clock_min >= float(c["t1"]) or not (c.get("mv_at") is Vector3):
			continue
		var to: Vector3 = viewer - (c["mv_at"] as Vector3)
		if absf(to.y) > 1.6 or to.length_squared() > 2.0:
			if c.has("gave"):
				c["gave"] = maxf(0.0, float(c["gave"]) - 0.25 * dtm)
			continue
		var y := float(c.get("ry", 0.0))
		if to.normalized().dot(Vector3(sin(y), 0, cos(y))) < 0.35 or float(c.get("gave", 0.0)) > 3.0:
			continue
		c["gave"] = float(c.get("gave", 0.0)) + dtm
		c["t0"] = float(c["t0"]) + dtm
		c["t1"] = float(c["t1"]) + dtm
		c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 0.5)
		c["waits"] = clock_min


## the Stillness: whoever is on his way stops where he is, for as long as the note lasts, and goes on after
func _stillness(dtm: float) -> void:
	if clock_min < still_until:
		for c: Dictionary in citizens:
			if clock_min - dtm < float(c["t1"]):
				var on := minf(float(c.get("steps", 0.0)), dtm)
				if on > 0.0:                      # (a few steps more, to stand clear of the one before)
					c["steps"] = float(c["steps"]) - on
				c["t0"] = float(c["t0"]) + dtm - on
				c["t1"] = float(c["t1"]) + dtm - on
				c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 0.5)
		return
	var day0 := floorf(clock_min / 1440.0) * 1440.0
	for q: float in STILL_AT:
		if clock_min >= day0 + q and _still_day < day0 + q:
			_still_day = day0 + q
			still_until = clock_min + STILL_MIN
			events.append({"t": clock_min, "kind": "stillness"})
			_stand_clear()


## the same note, struck by hand (the host's: someone stands at the end of the white way)
func hush(minutes: float) -> void:
	if clock_min < still_until:
		return
	still_until = clock_min + minutes
	events.append({"t": clock_min, "kind": "stillness"})
	_stand_clear()


## the note has fallen: whoever would stop on another's heels takes some steps more first, along his own way
func _stand_clear() -> void:
	var stood: Array[Vector3] = []
	var going: Array[Dictionary] = []
	for c: Dictionary in citizens:
		c["steps"] = 0.0
		if clock_min >= float(c["t1"]):
			if c.get("mv_at") is Vector3 and not bool(c.get("hid", false)):
				stood.append(c["mv_at"])
		elif clock_min >= float(c["t0"]) and (c["path"] as Array).size() >= 2:
			going.append(c)
	for c: Dictionary in going:
		var s: float = (clock_min - float(c["t0"])) * float(c["speed"])
		for k in 12:
			var q: Vector3 = _on_way(c, s + 0.72 * k)["at"]
			var room := true
			for o: Vector3 in stood:
				if o.distance_squared_to(q) < 0.5:
					room = false
					break
			if room or k == 11:
				c["steps"] = 0.72 * k / maxf(float(c["speed"]), 0.1)
				stood.append(q)
				break


func is_still() -> bool:
	return clock_min < still_until


func jump_to(day: float, hour: float) -> void:
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_last_hour_bucket = int(clock_min / 60.0)
	_last_day_bucket = int(clock_min / 1440.0)
	for cv: Dictionary in caravans:
		var R: Dictionary = cv["run"]
		if str(cv["state"]) == "gone":
			cv["arrive"] = floorf(clock_min / 1440.0) * 1440.0 + float(R["hour"]) * 60.0
			if clock_min > float(cv["arrive"]) + float(R["dwell"]):
				cv["arrive"] = float(cv["arrive"]) + 1440.0
	# (what a bearer had in his arms is his to put back: the loads under way are dropped at the store of his side)
	for c: Dictionary in citizens:
		for g: String in (c["bag"] as Dictionary).keys():
			if g in ["paper", "files"] or float((c["bag"] as Dictionary)[g]) > 1.0:
				var home := str((c["job"] as Dictionary).get("from", ""))
				if places.has(home) and str(places[home]["kind"]) != "dock":
					_take(c["bag"], g, _put(places[home], g, float((c["bag"] as Dictionary)[g])))
	_start_day("jump")


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	eye = viewer_pos
	var target: float = day * 1440.0 + hour * 60.0
	var was := clock_min
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - was) > 1e-7
	if time_moves and dt > 1e-4 and clock_min - was < 5.0:
		_mps = lerpf(_mps, (clock_min - was) / dt, 0.1)
	if not host_draws:
		_update_embodiment(viewer_pos, dt)


# ================================================================================================================ poses
## where a person's task has them now: {at, yaw, moving, hid}. Nobody draws this: it is what the mover is asked for
func _want_pos(c: Dictionary) -> Dictionary:
	var t := clock_min
	var path: Array = c["path"]
	if t < float(c["t1"]) and path.size() >= 2:
		var w := _on_way(c, maxf(0.0, t - float(c["t0"])) * float(c["speed"]))
		c["seg"] = w["i"]
		c["seg_m"] = w["acc"]
		var hid: Array = c["path_in"]
		var i := int(w["i"])
		return {"at": w["at"], "yaw": w["yaw"], "moving": t >= float(c["t0"]) and (not is_still() or float(c.get("steps", 0.0)) > 0.0) and t - float(c.get("waits", -INF)) > 0.05, "hid": bool(hid[i]) and bool(hid[i + 1])}
	return {"at": c["spot"], "yaw": float(c["spot_yaw"]), "moving": false, "hid": str((places[c["place"]] as Dictionary)["kind"]) == "home"}


## s metres along one's way: {at, yaw, i (the leg), acc (the metres before it)}
func _on_way(c: Dictionary, s: float) -> Dictionary:
	var path: Array = c["path"]
	var i := int(c["seg"])
	var acc := float(c["seg_m"])
	while i < path.size() - 2:
		var sl := (path[i] as Vector3).distance_to(path[i + 1])
		if acc + sl >= s:
			break
		acc += sl
		i += 1
	var a: Vector3 = path[i]
	var b: Vector3 = path[i + 1]
	var yw := float(c.get("ry", 0.0))
	if Vector2(b.x - a.x, b.z - a.z).length() > 0.05:
		yw = atan2(b.x - a.x, b.z - a.z)
	return {"at": a.lerp(b, clampf((s - acc) / maxf(a.distance_to(b), 1e-6), 0.0, 1.0)), "yaw": yw, "i": i, "acc": acc}


## the mover's pass: everyone when `all`, else those on the side one is looking at. The one place a drawn position is written
func _pose_pass(all: bool) -> void:
	if all:
		_pose_acc = 0.0
	_pose_turn = (_pose_turn + 1) % 4
	for c: Dictionary in citizens:
		# (between two passes over everyone: those on the viewer's side, the near ones each frame, the others one frame in four)
		if not all and (str(c["side"]) != side_seen or (int(c["i"]) % 4 != _pose_turn and c.get("mv_at") is Vector3 and eye.distance_squared_to(c["mv_at"]) > 2500.0)):
			continue
		var w := _want_pos(c)
		var r: Dictionary = KMover.follow(c, w["at"], clock_min, float(c["speed"]), mover_book)
		c["ry"] = float(w["yaw"])
		c["hid"] = bool(w["hid"])
		c["on_foot"] = bool(w["moving"]) or float(r["short_m"]) > 0.05
	if all:
		metrics["mover"] = KMover.report(mover_book)


## where a citizen is drawn: {pos (x, z), pos3, yaw, moving, outdoor (not in a room of his own), drawn, seat ...}
func citizen_pos(c: Dictionary) -> Dictionary:
	var q: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
	var p: Dictionary = places[c["place"]]
	var moving := bool(c.get("on_foot", false))
	var home := str(p["kind"]) == "home"
	var out := {"pos": Vector2(q.x, q.z), "pos3": q, "yaw": float(c.get("ry", 0.0)), "moving": moving, "outdoor": moving or bool(p["outdoor"]), "drawn": not bool(c.get("hid", home))}
	# (on it when he has come to it: whoever was held up on the way there, by the walker or by the Stillness, was drawn on his bench already)
	if not moving and c.has("seat") and clock_min >= float(c["t1"]) - 1e-4:
		out["seat"] = str(c["seat"])
		out["purpose"] = str(c.get("seat_for", "sit"))
		out["sat_t"] = (clock_min - float(c["t1"])) / maxf(_mps, 1e-4)
	return out


## two people standing still in the open within r of each other (3D: the floors are stacked)
func stacked_pairs(r: float = 0.6) -> int:
	var by := {}
	for c: Dictionary in citizens:
		var cp := citizen_pos(c)
		if bool(cp["outdoor"]) and bool(cp["drawn"]) and not bool(cp["moving"]) and clock_min >= float(c["t1"]):
			var q: Vector3 = cp["pos3"]
			(by.get_or_add(Vector3i(int(floor(q.x / 2.0)), int(floor(q.y / 2.0)), int(floor(q.z / 2.0))), []) as Array).append(q)
	var n := 0
	for k: Vector3i in by:
		var near: Array = []
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for dz in range(-1, 2):
					near.append_array(by.get(k + Vector3i(dx, dy, dz), []))
		for a: Vector3 in by[k]:
			for b: Vector3 in near:
				if a != b and a.distance_to(b) < r:
					n += 1
		n += (by[k] as Array).size() - _uniq(by[k])
	return n / 2


static func _uniq(a: Array) -> int:
	var d := {}
	for q: Vector3 in a:
		d[q] = true
	return d.size()


func seat_report() -> Dictionary:
	var r: Dictionary = seats.call("report")
	var sat := 0
	var wrong: Array = []
	for c: Dictionary in citizens:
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
	for c: Dictionary in citizens:
		if str(c["act"]) == "SLEEP" and clock_min >= float(c["t1"]) and (citizen_pos(c)["pos3"] as Vector3).distance_to(c["bed"]) > 0.5:
			n += 1
	return n


# ================================================================================================================ who one can talk to, and buy from
func find_actors_by_name(q: String) -> Array:
	return KSimNames.find_by_name(citizens, q)


## what a person says of themselves when spoken to: [who, what]
func describe(c: Dictionary) -> Array:
	var act := str(c["act"])
	var moving := bool(citizen_pos(c)["moving"])
	var l := ""
	if is_still():
		l = "Does not answer. Nobody does until the note stops."
	elif moving:
		l = {"FETCH": "On an errand. Does not slow down.", "DELIVER": "Arms full, and walking.", "SLEEP": "Going to lie down.", "EAT": "Going to eat, and not late yet."}.get(act, "Bows, and goes on walking.")
	else:
		match str(c["role"]):
			"asker":
				if c.has("file"):
					var j := int(c["file"][1])
					l = "\"I am next.\"" if j == 0 else ("\"%d before me. This morning it was more.\"" % j)
				elif int(c["heard"]) > 0:
					l = "\"I have been heard.\"  They show me nothing that says so."
				else:
					l = "\"The file is full. I am keeping a place on the bench.\""
			"clerk":
				l = "Does not look up. The stamp comes down, and the next sheet is already there."
			"runner":
				l = "\"Up,\" they say, and show me the capsule. That is the whole of the answer."
			"proxy":
				l = ["\"The one I speak for is well.\"", "\"She prefers not to be described.\"", "\"He asked me to say that he agrees.\"", "\"I have not seen them. One does not.\""][int(c["i"]) % 4]
			"shopkeeper":
				l = "\"It can be mended. It can always be mended.\""
			"teaman":
				l = "\"A cup? Turn your back to the hole when you lift the mask. It is only manners.\""
			"rollkeeper":
				l = "\"Three hundred and fifty-one. There is a line ruled for the next.\""
			"gardener":
				l = "\"The light comes at ten and goes at two. Everything here knows it.\""
			"lanterner":
				l = "\"We asked. Eleven years ago, we asked. Sit down, there is a cup.\""
			"glasskeeper":
				l = "\"There is never anything on them. That is the work.\""
			"joiner":
				l = "\"I have made nine pairs. They only ever ask for the one.\""
			"writer":
				l = "\"What did you lose? Slowly. I have to put it in their words.\""
			"cloakkeeper":
				l = "\"Keep the check in your left hand. They will want to see the right one.\""
			"surgeon":
				l = "\"They ask us to stop at the elbow. Then they come back.\""
			"kin":
				l = "\"He waved. With the new one.\""
			"steward":
				l = "\"Nine are lit. We lay forty-two places.\""
			"censor", "usher":
				l = "The mask turns to my hands, to see that they are empty."
			"pensioner":
				l = "\"I used to know who it was I spoke for.\""
			"porter", "mainsman", "warden":
				l = "\"It goes up. I have never been asked to carry anything down.\""
			_:
				l = "Bows. It is a complete reply."
	var hap := float(needs.call("happiness", c, clock_min))
	var mood := "content" if hap >= 70.0 else ("uneasy" if hap >= 50.0 else "unhappy")
	if str(c["role"]) == "proxy":      # (a proxy gave up its name at the foot of the Throat, and got a receipt for it: the record has it, whoever speaks to them does not)
		return ["No. %s · %s" % [str(c["number"]), str(c["says"])], "%s  (%s)" % [l, mood]]
	return ["%s · %s" % [str(c["person_name"]), str(c["says"])], "%s  (No. %s, %s)" % [l, str(c["number"]), mood]]


func shop_record(_pid: String = "") -> Dictionary:
	var stk: Dictionary = places["shop.provisions"]["stock"]
	var prices := {}
	var buys := {}
	var room := {}
	var items := {}
	for g: String in ["grain", "greens", "tea"]:
		var each := maxi(1, int(round(float(PRICE[g]) * MARKUP * KMoney.MINOR)))
		prices[g] = each
		buys[g] = maxi(1, int(float(each) * float(SHOP_BUYS[g])))
		room[g] = floorf(room_for("shop.provisions", g))
		items[g] = "sn_" + g
	var keep_ledger: Variant = _shop.get("ledger", null)
	var keep_open: Variant = _shop.get("open", null)
	_shop = {"id": "shop.provisions", "name": "the provisioner of the arcade", "keeper": "the provisioner", "till": TILL, "currency": CURRENCY, "stock": stk, "prices": prices, "buys": buys, "room": room, "items": items}
	if keep_ledger == null:
		KTrade.open_shop(kmoney, _shop)
	else:
		_shop["ledger"] = keep_ledger
		_shop["open"] = keep_open
	return _shop


func get_player_inv() -> RefCounted:
	if player_inv == null:
		player_inv = KInventory.new(40.0)
	return player_inv


func book_player_trade(kind: String, good: String, n: int) -> void:
	if kind == "buy":
		_book("exported", good, float(n))
	elif kind == "sell":
		_book("imported", good, float(n))
	metrics["player_trades"] = int(metrics["player_trades"]) + 1


func hud_line() -> String:
	var hap := 0.0
	for c: Dictionary in citizens:
		hap += float(needs.call("happiness", c, clock_min))
	var walkp := 100.0 * float(metrics["walk_min"]) / maxf(1.0, float(metrics["person_min"]))
	return "%d residents, %d at their posts, %.0f%% of their time on foot; %d heard at the screen; %.0f kg of files sent up; content %.0f" % [citizens.size(), _at_work(), walkp, int(metrics["heard"]),
		float(metrics["files_sent"]), hap / maxf(1.0, float(citizens.size()))]


# ================================================================================================================ the crowd pool (KratorSimCrowd)
## the shared pool of dressed bodies, as every settlement drives it: a spec a body, its place and clip set each frame, one step for all.
## Where the character pieces are not on disk the host passes no crowd, and the Sanctum's own figures (sn_folk.gd) are all there is
func _configure_pool() -> void:
	if crowd == null:
		return
	var specs: Array[Dictionary] = []
	var open := {}                               # rank and sex -> the bodies of the near side nobody of the far side has yet
	var order := citizens.duplicate()
	# (who: by lot. Of the clerks those in the front rows, which one walks past)
	var lot := func(c: Dictionary) -> float: return float(int(c["k"]) % maxi(1, (plan.get("desks") as Array).size())) if str(c["role"]) == "clerk" else _h(int(c["i"]), 611)
	order.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return lot.call(a) < lot.call(b))
	for side: String in ["near", "far"]:
		var n := {}
		for c: Dictionary in order:
			var role := str(c["role"])
			if str(c["side"]) != side or str(c["age"]) != "adult" or int(n.get(role, 0)) >= int(CAST.get(role, 0)):
				continue
			n[role] = int(n.get(role, 0)) + 1
			var tier := worn_tier(c)
			if tier == "":      # (none of the State's clothes on this machine: sn_folk.gd draws him in his robe)
				continue
			var like := "%s|%s" % [tier, c["body"]]
			var free: Array = open.get_or_add(like, [])
			if side == "far" and not free.is_empty():
				c["dressed"] = free.pop_front()
				continue
			c["dressed"] = specs.size()
			if side == "near":
				free.append(specs.size())
			specs.append({"id": "Sanctum_%03d" % specs.size(), "people": "eternian", "tier": tier, "body": str(c["body"]), "seed": int(c["seed"]), "group": tier,
				"schedules": {"day": [KratorSimCrowdScript._wp(Vector3(0, -300.0, 0), 5.0)]}})
	crowd.set("spawn_specs", specs)
	crowd.set("external_sim_driven", true)
	crowd.set("spawn_batch_per_frame", 1)
	for k: String in CROWD:
		crowd.set(k, CROWD[k])


## the clothes he is drawn in: his own walk of life's where they are on this machine (each bakes its own), else a bargeman's, else "": none
func worn_tier(c: Dictionary) -> String:
	for t: String in [str(c["tier"]), "canal_citizen"]:
		var k := "%s|%s" % [t, c["body"]]
		if not _on_disk.has(k):
			_on_disk[k] = bool(crowd.call("has_tier_pieces", "eternian", t, str(c["body"]))) if crowd != null and crowd.has_method("has_tier_pieces") else true
		if _on_disk[k]:
			return t
	return ""


## who is in a dressed body of his own just now
func in_pool() -> Dictionary:
	var out := {}
	for i: int in _slot_to_cit:
		out[_slot_to_cit[i]] = true
	return out


## his own body's entry in the crowd, or {}: he has none, or it is not made yet
func body_of(c: Dictionary) -> Dictionary:
	if crowd == null or not c.has("dressed"):
		return {}
	var npcs: Array = crowd.get("npcs")
	return npcs[int(c["dressed"])] if int(c["dressed"]) < npcs.size() else {}


## where nobody else draws them (a test, a scene without the Sanctum's figures): every body of the side one sees
func _update_embodiment(viewer: Vector3, dt: float) -> void:
	if crowd == null:
		return
	clear_bodies()
	for c: Dictionary in citizens:
		if c.has("dressed") and str(c["side"]) == side_seen and not bool(c.get("hid", true)):
			embody(c, dt)
	step_bodies(viewer, dt)


func clear_bodies() -> void:
	_slot_to_cit.clear()


## his body stays his for this frame, as it was put last
func keep_body(c: Dictionary) -> void:
	_slot_to_cit[int(c["dressed"])] = str(c["id"])


func step_bodies(viewer: Vector3, dt: float) -> void:
	metrics["rigged"] = _slot_to_cit.size()
	if crowd != null:
		crowd.call("step_external_pool", dt, viewer, _slot_to_cit)


## A RESIDENT IN HIS OWN BODY, for this frame: where he is comes from the mover, as ever; here he is sat down and got up again by the seats' own
## movements, knelt at the head of the file, set walking at the pace he goes, or stood in a way of his own. `s`: how sn_folk.gd draws him (its
## `_st`: the way he is turned, his step), {} where nobody does. Returns his entry in the crowd, {} when he has no body (yet)
func embody(c: Dictionary, dt: float, s: Dictionary = {}, cp: Dictionary = {}) -> Dictionary:
	var e := body_of(c)
	if e.is_empty():
		return e
	keep_body(c)
	if cp.is_empty():
		cp = citizen_pos(c)
	var at: Vector3 = cp["pos3"]
	var yaw: float = s.get("yaw", cp["yaw"])
	var go: bool = time_moves and (bool(cp["moving"]) or float(s.get("walk", 0.0)) > 0.5)
	var clip := ""
	var b: Dictionary = c.get("is_at", {})       # what his body is in the middle of
	var first := b.is_empty()
	if first:
		b["t"] = 0.0
		c["is_at"] = b
	b["t"] = float(b["t"]) + dt
	# ---- a seat: down onto it, on it, up from it
	if cp.has("seat") and str(b.get("seat", "")) != str(cp["seat"]):
		b["seat"] = str(cp["seat"])
		b["sat"] = 9.0 if first or not time_moves else 0.0
		b.erase("up")
	elif b.has("seat") and not cp.has("seat") and not b.has("up"):
		b["up"] = 0.0
	if b.has("up"):
		b["up"] = float(b["up"]) + dt
		var r: Dictionary = seats.call("rise", b["seat"], b["for"], b["up"], KSeats.BODY.get(e["body"], 1.0))
		var k := smoothstep(0.0, 1.0, float(b["up"]) / RISE_S)
		at = (r["pos"] as Vector3).lerp(at, k)
		yaw = lerp_angle(float(r["yaw"]), yaw, k)
		clip = str(r["clip"])
		if bool(r["done"]):
			b.erase("seat")
			b.erase("up")
	elif b.has("seat"):
		b["sat"] = float(b["sat"]) + dt
		var to_do := str(cp["purpose"])
		if is_still():
			to_do = "sit"
		elif to_do == "sit" and str(c["role"]) in ["clerk", "writer"] and str(c["act"]) == "WORK":
			to_do = "write"
		b["for"] = to_do
		var fr: Dictionary = seats.call("frame", b["seat"], to_do, b["sat"], KSeats.BODY.get(e["body"], 1.0))
		at = fr["pos"]
		yaw = float(fr["yaw"])
		clip = str(fr["clip"])
		if clip == KSeats.CROSS_CLIP and _first(e, [clip]) == "":      # (a library without it: down on his knees)
			clip = "kneel_pray"
			at = seats.call("stand_spot", b["seat"], KSeats.BODY.get(e["body"], 1.0))
		# (one way of sitting has the hips a hand's breadth from where another has them)
		b["at"] = at if float(b["sat"]) - dt < 1e-4 or not b.has("at") else (b["at"] as Vector3).lerp(at, clampf(dt * 9.0, 0.0, 1.0))
		at = b["at"]
	else:
		b.erase("at")
		# ---- his knees
		if kneels(c, cp):
			b["knelt"] = 9.0 if first else float(b.get("knelt", 0.0)) + dt
			clip = KSeats.DOWN_CLIP if float(b["knelt"]) < 0.7 else "kneel_pray"
			b.erase("rose")
		elif b.has("knelt"):
			b["rose"] = float(b.get("rose", 0.0)) + dt
			clip = KSeats.UP_CLIP
			if float(b["rose"]) > 0.9:
				b.erase("knelt")
				b.erase("rose")
	var gait := "walk_formal" if str(c["tier"]) in COURTLY and _first(e, ["walk_formal"]) != "" else "walk"
	e["exact_y"] = true
	e["world_pos"] = at
	e["yaw"] = yaw
	e["moving"] = go and clip == ""
	e["move_clip"] = gait
	e["idle_clip"] = clip if clip != "" else _stands(c, e)
	e["cadence_jitter"] = clampf(float(c["speed"]) * maxf(_mps, 0.0) / float(GAIT[gait]), 0.5, 3.0) if bool(e["moving"]) else 0.92 + 0.16 * _h(int(c["i"]), 613)
	return e


## the first three of a file are on their knees
func kneels(c: Dictionary, cp: Dictionary) -> bool:
	return not bool(cp["moving"]) and not cp.has("seat") and c.has("file") and int((c["file"] as Array)[1]) < 3 and clock_min >= float(c["t1"])


## how he stands: in a way of his own, which stays his; talking and listened to by turns; bowed when the note sounds or one speaks to him
func _stands(c: Dictionary, e: Dictionary) -> String:
	var i := int(c["i"])
	var own: String = QUIET[int(_h(i, 607) * QUIET.size()) % QUIET.size()]
	if is_still():
		return _first(e, ["bow_formal", own, "idle"])
	if c.has("greet") and clock_min < float(c["greet"]):
		return _first(e, ["eternian_closed_eye_reverence_bow", "nod", own, "idle"])
	var act := str(c["act"])
	if act == "LEAN":
		return _first(e, ["lean_rail", own, "idle"])
	if act in ["WORK", "SOCIALIZE"] and str(c["role"]) in ["proxy", "asker", "usher", "shopkeeper", "teaman", "writer", "cloakkeeper", "kin"]:
		if sin((_h(i, 504) * 40.0 + clock_min * 3.0) * 0.42) > 0.35:
			return _first(e, ["talk_open" if i % 2 == 0 else "ual_talk", own, "idle"])
	elif act == "WORK" and str(c["role"]) in ["gardener", "lanterner"] and sin((_h(i, 504) * 40.0 + clock_min * 3.0) * 0.2) > -0.2:
		return _first(e, ["collect", own, "idle"])
	return _first(e, [own, "idle"])


## the first of these movements that the library on this disk has ("" when none): one it has not got would be drawn as a walk on the spot
func _first(e: Dictionary, clips: Array) -> String:
	var fig: Object = e.get("fig")
	if fig == null:
		return str(clips[0])
	for q: String in clips:
		var id := "%s|%s" % [e["body"], q]
		if not _clips.has(id):
			_clips[id] = (fig.get("player") as AnimationPlayer).has_animation(q)
		if bool(_clips[id]):
			return q
	return ""
