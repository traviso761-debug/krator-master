extends Node
## THE CITADEL'S PEOPLE (2026-12-26): the household by name, with its guests and those who come up from the town for the day (300), each with a bed, a table, a post and a week. What they do and when is
## cd_sim_plan.gd's (the household's book); where they stand, sit and lie and how one gets there is data/walk.json's; what they look like is cd_folk.gd's; the rules
## are those of the other settlements (krator/sim/town, KMover, KMoney). The model is sanctum/sn_sim_layer.gd; the difference is the week: here Vensḍē is not Tarsḍē.
##
## MOVEMENT IS KMover'S (krator/kmover.gd) AND NOBODY ELSE'S. A line of the book decides where a person wants to be (`_want`: along the way to it, then at its spot);
## `_pose_pass` hands that to the mover at the person's own pace. A new way starts from where the body is drawn. Set-up is `warp(c, "setup")`, a clock set is
## `warp(c, "jump")`; nothing else jumps. They walk as fast as they are drawn: a game minute is three seconds, the kitchens to the Dome are an hour of theirs.
##
## WHAT IS COUNTED. Grain, roots, tea and firewood come in by cart at four gates and lie in what is drawn there; greens grow in the kitchen garden; somebody carries every
## sack to every table; the kitchens make dishes of them, as many as are eaten (the governor); what is left over spoils a little every night. Once a week the Treasury pays.
## Nothing is made without a maker, nothing moves without a bearer, and no store holds more than its jars.
##
## Read by: the host (citadel.gd: tick_frame, figure, someone_near, describe), tests/citadel_sim_test.gd, the shared town audit (tests/sim/adapters/citadel.gd).

const KMover := preload("res://krator/kmover.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KSimNames := preload("res://krator/ksim_names.gd")
const SimPlan := preload("res://citadel/cd_sim_plan.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Looks := preload("res://citadel/cd_folk_looks.gd")
const SimChair := preload("res://citadel/cd_sim_chair.gd")

const SLICE_MIN := 1.0
const POSE_EVERY := 0.25                  # game minutes between the poses of those nobody can see
const CURRENCY := "qud"
const TREASURY := "treasury"
const TOWN := "town"
const REIGNING_ORGANIZATION_ID := "xanadu_sultanate"
const REIGNING_ORGANIZATION_NAME := "Xanadu Sultanate"
const Steps := preload("res://citadel/cd_steps.gd")
const Lanes := preload("res://citadel/cd_lanes.gd")
const TILL := "till:tea"
const WAGE := 54.0                        # quds a day (LORE.md)
const MARKUP := 1.25
const SPOIL := {"greens": 0.07, "roots": 0.01, "dish": 0.12}
const GOVERN := {"cover": 0.9, "ti": 0.5, "alpha": 0.5, "least": {"dish": 190.0, "greens": 14.0}, "max": 1.6}
const DISH_HR := 3.6                      # kilos of cooked food a cook makes in an hour, at the full rate
const DISH_OF := {"grain": 0.20, "veg": 0.094}
const KITCHENS_OWN := 9.0                 # cooked food that is never carried out of the kitchens: those who cook it eat too
const GREENS_HR := 1.8
const BURN_HR := 12.5                     # wood under the bath
const CARRY := {"": 30.0, "porter": 45.0, "fuelman": 45.0, "furnace.day": 45.0, "furnace.night": 45.0, "child.gate": 6.0, "child.lamp": 6.0}
const TRAY := 14.0                        # a tray of dishes with its covers
const COOKS := ["headcook", "cook.early", "cook.late", "cook.f", "confectioner"]
const ARRIVES := ["WORK", "DUTY", "EAT", "PACK"]      # the hour is when one is there; of the others, when one goes

## what they lack (KTownNeeds): in this house nobody lacks for beauty; what they are short of is an hour with nothing in it
const NEEDS := {
	"list": ["eat", "drink", "sleep", "company", "leisure"],
	"rate": {"eat": 4.5, "drink": 3.6, "sleep": 4.2, "company": 1.6, "leisure": 1.5},
	"fill": {"SLEEP": {"sleep": 14.0, "eat": 1.0, "leisure": 2.0}, "REST": {"sleep": 6.0, "leisure": 9.0}, "EAT": {"company": 9.0, "leisure": 3.0}, "SIT": {"company": 12.0, "leisure": 6.0}, "FREE": {"company": 12.0, "leisure": 14.0},
		"DUTY": {"company": 3.0}, "WORK": {"company": 2.0}, "PACK": {"leisure": 6.0}},
	"work": {"eat": 1.5, "sleep": 0.6, "leisure": 0.8},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 0.9, "leisure": 0.9},
	"traits": {"talker": {"company": 1.33}, "quiet": {"company": 0.67}, "hungry": {"eat": 1.15}, "lean": {"eat": 0.85}, "restless": {"leisure": 1.4}, "patient": {"leisure": 0.6}},
	"meal": {"full": {"eat": 100.0, "drink": 100.0}, "single": {"eat": 70.0, "drink": 60.0}, "drink": {"drink": 80.0}},
	"init": {"eat": [10.0, 35.0], "drink": [10.0, 30.0], "sleep": [0.0, 20.0], "company": [10.0, 40.0], "leisure": [10.0, 40.0]},
}
## whose names are not Xanadui
const FOREIGN := {"envoy.iron": "republic", "envoy.yuni": "yuni", "historian": "historians", "guest.dalab": "dalab", "guest.voth": "voth", "monk": "order", "abbot": "order"}
## whom the papers name already (cd_words.gd)
const NAMED := {"cooper:0": ["Nāijal Xop", "m"], "petitioner:0": ["Ḍoris Garĩ", "f"], "petitioner:1": ["Gwẽ Garĩ", "f"]}

static var W := {}                        # data/walk.json, read once

var pos := PackedVector3Array()
var node_zone := PackedInt32Array()
var node_room := PackedInt32Array()
var zones: Array = []
var rooms: Array = []
var open_room := {}                       # rooms that have the sky over them
var star := AStar3D.new()
var _edge := {}                           # a * 65536 + b -> [room to the right going from a to b, within a wall]
var _dist := {}

var walk_m_min := 4.29
var clock_min := 0.0
var seed := 20261226
var places := {}
var place_ids: Array = []
var stores := {}
var everybody: Array = []                 # the citizens, and after them those who only belong to the steps
var citizens: Array = []
var caravans: Array = []
var jobs: Array = []
var ledger := {}
var short := {}
var reigning_org: KSimOrganization = null
var world_polities: KSimWorldPolities = null
var metrics := {"population": 0, "homeless": 0, "route_failures": 0, "meals": 0, "walk_min": 0.0, "person_min": 0.0, "hungry": 0, "hungry_eg": [], "carried_loads": 0, "carried_kg": 0.0, "caravan_trades": 0, "store_pieces_assumed": [],
	"player_trades": 0, "undelivered_kg": 0.0, "waits": 0, "paid": 0.0, "mover": {}}
var kmoney: RefCounted = null
var books: RefCounted = null
var governor: RefCounted = null
var gov_k := {}
var needs: RefCounted = null
var player_inv: RefCounted = null
var mover_book := {}
var lord := {}                            # the Sultan's own record
var bearers: Array = []
var chair: RefCounted = null              # what they carry him in (cd_sim_chair.gd); null: he walks
var viewer := Vector3.INF
var eye := Vector3.ZERO
var time_moves := true
var mps := 0.33                           # game minutes a second, as they pass now
var _by_id := {}
var _by_line := {}
var _job_seq := 0
var _pose_turn := 0
var _pose_acc := 0.0
var _nd_acc := 0.0
var _last_hour := -1
var _last_day := -1
var _spoil_due := false
var _used_now := false
var _grid := {}
var _grid_acc := 0.0
var _shop := {}
var _near: Array = []                     # those within 45 m of the eye: posed every frame


# ================================================================================================================ setup
## the book of ways: most of the time it takes, and it touches nobody else's tables, so that whoever is in a hurry may have it read beforehand and elsewhere (cd_mounted.gd)
func read() -> bool:
	if W.is_empty():
		var t := FileAccess.get_file_as_string(SimPlan.FILE)
		var j: Variant = JSON.parse_string(t) if t != "" else null
		if not (j is Dictionary):
			return false
		W = j
	if pos.is_empty():
		_make_ways()
	return true


func setup_simulation(day: float, hour: float) -> bool:
	if not read():
		return false
	walk_m_min = KMover.m_min("walk")
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_make_places()
	_make_stores()
	needs = KTownNeeds.new(NEEDS)
	_populate()
	_open_accounts()
	_seed_stocks()
	_make_carts()
	reset_ledger()
	chair = SimChair.new()
	if lord.is_empty() or not chair.call("setup", self):
		chair = null
	if world_polities == null:
		world_polities = KSimWorldPolities.build_xanadu_world()
	reigning_org = world_polities.get_org(REIGNING_ORGANIZATION_ID)
	_last_hour = int(clock_min / 60.0)
	_last_day = int(clock_min / 1440.0)
	_start_day("setup")
	return true


func _h(a: int, b: int, c: int = 0) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791) ^ seed
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


func _make_ways() -> void:
	zones = W["zones"]
	rooms = W["rooms"]
	for r: Dictionary in Plan.rooms():
		if bool(r.get("open", false)):
			open_room[str(r["id"])] = true
	var N: Array = W["node"]
	pos.resize(N.size())
	node_zone.resize(N.size())
	node_room.resize(N.size())
	star.reserve_space(N.size() + 1)
	for i in N.size():
		var q: Array = N[i]
		pos[i] = Vector3(q[0], q[1], q[2])
		node_zone[i] = int(q[3])
		node_room[i] = int(q[4])
		star.add_point(i, pos[i])
	for q: Array in W["edge"]:
		var a := int(q[0])
		var b := int(q[1])
		star.connect_points(a, b)
		_edge[a * 65536 + b] = [float(q[2]), int(q[4]) == 1]
		_edge[b * 65536 + a] = [float(q[3]), int(q[4]) == 1]


func _place(id: String, nd: int) -> Dictionary:
	var room := str(rooms[node_room[nd]])
	var p := {"id": id, "zone": str(zones[node_zone[nd]]), "room": room, "node": nd, "door3": pos[nd], "outdoor": open_room.has(room), "spots": [], "yaw": [], "nodes": [], "how": [], "h": [], "kind": [], "taken": {}, "line": [], "workers": []}
	places[id] = p
	return p


## a standing spot is a point on the floor; of a seat, a bed or a wheel the point one steps up to it from is kept in `spots`, and it itself in `seat`
func _make_places() -> void:
	for id: String in W["spots"]:
		var S: Array = W["spots"][id]
		var p := _place(id, int(S[0][4]))
		p["seat"] = []
		for s: Array in S:
			var at := Vector3(s[0], s[1], s[2])
			var nd := int(s[4])
			var kind := str(s[7])
			var foot := at
			if kind != "at":
				var to := Vector2(pos[nd].x - at.x, pos[nd].z - at.z)
				var d := to.length()
				to = to.normalized() * minf(0.45, d)
				var f := Vector2(sin(float(s[3])), cos(float(s[3])))
				if kind == "seat" and to.dot(f) > 0.08:      # (straight before it, where one has it to oneself, if that is on one's way)
					to = f * minf(0.45, d)
				foot = Vector3(at.x + to.x, at.y - float(s[6]) if kind != "wheel" else pos[nd].y, at.z + to.y)
			(p["spots"] as Array).append(foot)
			(p["seat"] as Array).append(at)
			(p["yaw"] as Array).append(float(s[3]))
			(p["nodes"] as Array).append(nd)
			(p["how"] as Array).append(str(s[5]))
			(p["h"] as Array).append(float(s[6]))
			(p["kind"] as Array).append(kind)
	# the town: whoever goes home leaves the book here, where the road goes down; how one still sees them on the steps: `on_the_steps`
	var t := _place(TOWN, star.get_closest_point(SimPlan.DOOR))
	t["seat"] = []
	t["outdoor"] = true
	place_ids = places.keys()


func _make_stores() -> void:
	for id: String in SimPlan.STORES:
		_store(id, SimPlan.STORES[id])
	for j in 12:
		_store("house.%d" % j, {"at": "yard.house.%d" % j, "in": [["chest", 1], ["jar", 1]], "keep": {"grain": 5.0, "roots": 2.4, "tea": 0.2}, "from": ["granary"], "by": "house:%d" % j, "mess": "raw", "eats": ["yard.house.%d" % j]})


func _store(id: String, o: Dictionary) -> void:
	var s := {"id": id, "at": o["at"], "stock": {}, "keep": o.get("keep", {}), "days": o.get("days", {}), "from": o.get("from", []), "by": str(o.get("by", "")).split(" ", false), "mess": o.get("mess", ""), "eats": o.get("eats", []), "when": o.get("when", []),
		"containers": [], "cap_kg": 0.0, "cap_m3": 0.0}
	for q: Array in o["in"]:
		var hold: Array = SimPlan.HOLDS[q[0]]
		s["cap_kg"] = float(s["cap_kg"]) + float(hold[0]) * int(q[1])
		s["cap_m3"] = float(s["cap_m3"]) + float(hold[1]) * int(q[1])
		(s["containers"] as Array).append({"prop": q[0], "n": int(q[1])})
	stores[id] = s


# ================================================================================================================ people
func _populate() -> void:
	var beds := {}
	for b: Dictionary in W["beds"]:
		b["by"] = ""
		(beds.get_or_add(str(b["room"]), []) as Array).append(b)
	# (the Valide sleeps in the little house of salt blocks at the south wall, her maid outside it)
	if beds.has("harem.night"):
		(beds["harem.night"] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["p"][2]) > float(b["p"][2]))
	if beds.has("yard.families"):
		(beds["yard.families"] as Array).sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int((a["o"] as Dictionary).get("house", 0)) < int((b["o"] as Dictionary).get("house", 0)))
	# (whoever sleeps by day has a bunk with a curtain)
	var house := 0
	var homeless := 0
	for q: Dictionary in SimPlan.people():
		var i := citizens.size()
		var line := str(q["line"])
		var room := str(q["bed"])
		var bed := {}
		if room != TOWN:
			var by_day := line.ends_with(".night") or line in ["guard.e", "guest.dalab"]
			for b: Dictionary in beds.get(room, []):
				var o: Dictionary = b["o"]      # (whoever sleeps by day has the curtain drawn; the others take the open beds first)
				if str(b["by"]) == "" and not o.has("first") and (bed.is_empty() or (bool(o.get("shut", false)) == by_day and bool((bed["o"] as Dictionary).get("shut", false)) != by_day)):
					bed = b
			if bed.is_empty():
				homeless += 1
		var c := _person(i, q, bed)
		if str(q["mess"]) == "house":
			c["house"] = house / 2
			c["mess"] = "house.%d" % (house / 2)
			house += 1
		if not bed.is_empty():
			bed["by"] = c["id"]
		citizens.append(c)
		_by_id[c["id"]] = c
		(_by_line.get_or_add(line, []) as Array).append(c)
		if line == "sultan":
			lord = c
		elif line == "litterman":
			bearers.append(c)
	metrics["population"] = citizens.size()
	metrics["homeless"] = homeless
	# those who belong to the stair up from the town (cd_steps.gd): seen and spoken to, and in no book
	everybody = citizens.duplicate()
	var nr := {}
	for j in Steps.PASSERS.size():
		var q: Array = Steps.PASSERS[j]
		if str((q[4] as Array)[0]) == "drum" and Lanes.Town.doors.is_empty():      # (the harbour's drum stands only where the town below is ours, not in the open world)
			continue
		var i := everybody.size()
		var line := str(q[0])
		var k := int(nr.get(line, 0))
		nr[line] = k + 1
		var nm := str((KSimNames.draw_person("citadel", "cd.%s.%d" % [line, k], "xanadu", str(q[3]), "common", {}, seed) as Dictionary).get("typed", line))
		everybody.append({"id": "cd.%s.%d" % [line, k], "i": i, "passer": j, "line": line, "k": k, "says": str(q[1]), "sex": str(q[3]), "age": "child" if str(q[2]) == "child" else "adult", "name": nm, "person_name": nm,
			"look": Looks.look(str(q[2]), i, str(q[3])), "place": TOWN, "zone": "land", "hid": true, "spot": Vector3(0, -900, 0), "act": "FREE", "job": {}, "bed": {}, "week": [[0.0, "FREE", [], 0.0, "", ""]], "wk": 0,
			"speed": walk_m_min * (0.94 + 0.08 * _h(i, 78))})
	# and those who are about in the town (cd_lanes.gd)
	for q: Dictionary in Lanes.people():
		var i := everybody.size()
		var line := str(q["line"])
		var k := int(nr.get(line, 0))
		nr[line] = k + 1
		var nm := str((KSimNames.draw_person("citadel", "cd.%s.%d" % [line, k], "xanadu", str(q["sex"]), "common", {}, seed) as Dictionary).get("typed", line))
		everybody.append({"id": "cd.%s.%d" % [line, k], "i": i, "strolls": q, "line": line, "k": k, "says": str(Lanes.WHO[line]), "sex": str(q["sex"]), "age": "child" if str(q["look"]) == "child" else "adult", "name": nm, "person_name": nm,
			"look": Looks.look(str(q["look"]), i, str(q["sex"])), "place": TOWN, "zone": "land", "hid": true, "spot": Vector3(0, -900, 0), "act": "FREE", "job": {}, "bed": {}, "week": [[0.0, "FREE", [], 0.0, "", ""]], "wk": 0, "speed": Lanes.PACE})


var _named := {}
func _person(i: int, q: Dictionary, bed: Dictionary) -> Dictionary:
	var line := str(q["line"])
	var k := int(q["k"])
	var key := "%s:%d" % [line, k]
	var age := "child" if str(q["look"]) in ["child", "prince"] else "adult"
	var sx := str(q["sex"])
	if sx == "":      # (the lofts are the men's and the women's)
		sx = "m" if str(q["bed"]) == "under.men" else "f" if str(q["bed"]) == "under.women" or _h(i, 5) < 0.5 else "m"
	if NAMED.has(key):
		sx = NAMED[key][1]
	var look: Dictionary = Looks.look(str(q["look"]), i, sx)
	sx = "f" if str(look["b"]) == "f" else "m"
	var nd := int(bed["node"]) if not bed.is_empty() else int((places[TOWN] as Dictionary)["node"])
	var c := {"id": "cd.%s.%d" % [line, k], "i": i, "line": line, "k": k, "role": line, "says": str(q["says"]), "sex": sx, "age": age, "labour": float(q["labour"]), "rate": {}, "seed": 5000 + i * 37, "week": SimPlan.week(q), "bed": bed, "room": str(q["bed"]), "mess": str(q["mess"]),
		"node": nd, "speed": walk_m_min * (0.965 + 0.07 * _h(i, 78)), "lane": 0.35 + 0.30 * _h(i, 77), "bag": {}, "packed": 0, "carry_kg": float(CARRY.get(line, CARRY[""])), "act": "SLEEP", "place": "", "path": [], "path_in": [], "ids": [], "path_m": 0.0, "t0": clock_min, "t1": clock_min,
		"task_end": clock_min, "spot": pos[nd], "spot_yaw": 0.0, "how": "stand", "last_done": [], "job": {}, "seg": 0, "seg_m": 0.0, "last_meal": clock_min - 240.0, "wk": -1, "leg": 0, "leg_at": clock_min, "tries": 0, "fed": false, "zone": str(zones[node_zone[nd]]), "house": -1}
	var nm := str(NAMED[key][0]) if NAMED.has(key) else ""
	for again in 8:      # (in one house no two have the same name)
		if nm != "" and not _named.has(nm):
			break
		nm = str((KSimNames.draw_person("citadel", str(c["id"]) + ("" if again == 0 else ".%d" % again), str(FOREIGN.get(line, "xanadu")), sx, "common", {}, seed) as Dictionary).get("typed", c["id"]))
	_named[nm] = true
	c["person_name"] = nm
	c["name"] = c["person_name"]
	c["look"] = look
	needs.call("init_person", c, int(c["seed"]))
	return c


func who_is(line: String, k := 0) -> Dictionary:
	var L: Array = _by_line.get(line, [])
	return L[k] if k < L.size() else {}


# ================================================================================================================ ways
func route(a: int, b: int) -> PackedInt64Array:
	if a == b:
		return PackedInt64Array([a])
	var r := star.get_id_path(a, b)
	if r.is_empty():
		metrics["route_failures"] = int(metrics["route_failures"]) + 1
		r = PackedInt64Array([b])
	return r


func route_m(a: int, b: int) -> float:
	if a == b:
		return 0.0
	var k := a * 65536 + b if a < b else b * 65536 + a
	if _dist.has(k):
		return _dist[k]
	var ids := route(a, b)
	var m := 0.0
	for i in ids.size() - 1:
		m += pos[ids[i]].distance_to(pos[ids[i + 1]])
	_dist[k] = m
	return m


func walk_min(c: Dictionary, a: int, b: int) -> float:
	return route_m(a, b) / float(c["speed"]) * 1.015 + 0.4


## how long somebody is under way from one node to another: on foot, but for one of them
func trip_min(c: Dictionary, a: int, b: int) -> float:
	var m: float = chair.call("minutes", c, a, b) if chair != null and c == lord else -1.0
	return m if m >= 0.0 else walk_min(c, a, b)


## where the book has somebody at work or on duty for an hour or more of this day, from this minute of it (what the audit goes by)
func posts_of(day: int, since := 60.0) -> Array:
	var out := {}
	var from := posmod(day, 7) * 1440.0
	for c: Dictionary in citizens:
		var w: Array = c["week"]
		for j in w.size():
			var e: Array = w[j]
			var at := float(e[0]) - from
			if not str(e[1]) in ["WORK", "DUTY"] or at < since or at > 1320.0 or fposmod(float(w[(j + 1) % w.size()][0]) - float(e[0]), 10080.0) < 60.0:
				continue
			var q := _leg_place(c, e, 0)
			if places.has(q) and q != TOWN:
				out[q] = true
	return out.keys()


## the longest walk the book asks of anyone: from one line of anybody's week to the next
func longest_walk() -> float:
	var m := 0.0
	for c: Dictionary in citizens:
		var w: Array = c["week"]
		for j in w.size():
			m = maxf(m, walk_min(c, _node_for(c, w[j]), _node_for(c, w[(j + 1) % w.size()])))
	return m


# ================================================================================================================ the book
## the places a line of the week names, for this person ("own": the table of one's own house; "@sultan": where he is waited for)
func _where(c: Dictionary, e: Array) -> Array:
	if str(e[1]) == "HOME":
		return [TOWN]
	if str(e[1]) == "EAT" and (e[2] as Array).is_empty():
		return stores[_mess(c, e)]["eats"]
	var out: Array = []
	for q: String in e[2]:
		if q == "own":
			q = "yard.house.%d" % int(c["house"]) if int(c["house"]) >= 0 else "bed"
		elif q == "@sultan":
			q = _waits()
		out.append(q)
	return out


func _mess(c: Dictionary, e: Array) -> String:
	return str(e[4]) if str(e[4]) != "" else str(c["mess"])


## where whoever carries the Sultan waits while he is where he is
func _waits() -> String:
	if lord.is_empty() or int(lord["wk"]) < 0:
		return SimPlan.WAITS[""]
	var e: Array = (lord["week"] as Array)[int(lord["wk"])]
	var at := str(e[2][0]) if not (e[2] as Array).is_empty() else ""
	if SimPlan.WAITS.has(at):
		return SimPlan.WAITS[at]
	if at.begins_with("harem"):
		return SimPlan.WAITS["harem"]
	return SimPlan.WAITS[""]


## which of a line's places it is at the n-th change; each of a house starts his round at another
func _leg_place(c: Dictionary, e: Array, leg: int) -> String:
	var L := _where(c, e)
	if L.is_empty():
		return ""
	if str(e[1]) == "FREE":
		return L[int(_h(int(c["i"]), int(clock_min / 1440.0) * 40 + int(float(e[0]) / 60.0) % 24, 3) * 997.0 + leg) % L.size()]
	if str(e[1]) in ["EAT", "REST", "DUTY"] or L.size() == 1:
		return L[(leg if str(e[1]) == "EAT" else int(c["k"]) + leg) % L.size()]
	return L[(int(c["k"]) + leg) % L.size()]


## where one spends an hour of one's own: one of the line's places, as the day has it, that leaves more time to be there than it takes to go; and once there, no further than next door
func _leisure(c: Dictionary, e: Array, leg: int) -> String:
	var L := _where(c, e)
	var nd := int(c["node"])
	var q := _now_next(c)
	var f: Array = (c["week"] as Array)[int(q[1])]
	var left := float(q[2]) - clock_min
	var best := ""
	var bd := INF
	for j in L.size():
		var pid := _leg_place(c, e, leg + j)
		var to := _bed_node(c) if pid == "bed" or not places.has(pid) else int((places[pid] as Dictionary)["node"])
		var go := walk_min(c, nd, to)
		var on := walk_min(c, to, _node_for(c, f)) if str(f[1]) in ARRIVES else 0.0
		if leg > 0 and go > 12.0 and str(c["place"]) != "":
			continue
		if go + on < left * 0.5:
			return pid
		if go + on < bd:
			bd = go + on
			best = pid
	return best if leg == 0 or str(c["place"]) == "" else str(c["place"])


func _node_for(c: Dictionary, e: Array) -> int:
	var act := str(e[1])
	if act == "SLEEP" or (act in ["REST", "PACK"] and (e[2] as Array).is_empty()):
		return _bed_node(c)
	var q := _leg_place(c, e, 0)
	if q == "bed" or not places.has(q):
		return _bed_node(c)
	return int((places[q] as Dictionary)["node"])


func _bed_node(c: Dictionary) -> int:
	var b: Dictionary = c["bed"]
	return int(b["node"]) if not b.is_empty() else int((places[TOWN] as Dictionary)["node"])


## the minute at which one has to leave a node for the next line of one's week (`due`: when it begins)
func _sets_off(c: Dictionary, from: int, e: Array, due: float) -> float:
	var r := _h(int(c["i"]), int(due / 7.0), 4)
	var t := due + 9.0 * r
	if str(e[1]) in ARRIVES:
		t = due - trip_min(c, from, _node_for(c, e)) - (2.0 + 5.0 * r if str(e[5]) != "" else 5.0 * r)
	var w: Array = (c["week"] as Array)[int(c["wk"])] if int(c["wk"]) >= 0 else []
	if w.size() > 6 and str(e[5]) == "":      # (whoever is at an affair stays till its end, and is late for what comes after)
		var left := fposmod(float(w[6]) - clock_min, 10080.0)
		if left < 720.0:
			t = maxf(t, clock_min + left + 4.0 * r)
	return t


## [the line one is at, the next, when that begins]: the one in force, or the one already begun before its hour
func _now_next(c: Dictionary) -> Array:
	var w: Array = c["week"]
	var q := SimPlan.at(w, clock_min)
	var i := int(q[0])
	var due := clock_min + float(q[2])
	if int(c["wk"]) == (i + 1) % w.size() and w.size() > 1:
		i = int(c["wk"])
		var n := (i + 1) % w.size()
		return [i, n, due + fposmod(float(w[n][0]) - float(w[i][0]), 10080.0)]
	return [i, (i + 1) % w.size(), due]


## whatever comes next: the next line of the week if it is time to go, this one's beginning, or the next stretch of it
func _next(c: Dictionary) -> void:
	var w: Array = c["week"]
	var q := _now_next(c)
	var i := int(q[0])
	if int(c["wk"]) != i:
		# (a whole line slept through or walked past: one is where the hour has one, late)
		_begin(c, i)
		return
	if _sets_off(c, int(c["node"]), w[int(q[1])], float(q[2])) <= clock_min + 0.6:
		_begin(c, int(q[1]))
		return
	# (who carries looks for a load every few minutes, but changes post only when the stay is over)
	var e: Array = w[i]
	if not (str(e[1]) == "WORK" and _carries(c) and (float(e[3]) <= 0.0 or clock_min < float(c["leg_at"]) + float(e[3]))):
		c["leg"] = int(c["leg"]) + 1
		c["leg_at"] = clock_min
	_do(c, e)


func _begin(c: Dictionary, i: int) -> void:
	c["wk"] = i
	c["leg"] = 0
	c["leg_at"] = clock_min
	c["tries"] = 0
	c["fed"] = false
	_do(c, (c["week"] as Array)[i])
	if c["line"] == "sultan":
		for b: Dictionary in bearers:
			if not b.has("rides") and int(b["wk"]) >= 0 and str(((b["week"] as Array)[int(b["wk"])][2] as Array).front() if not ((b["week"] as Array)[int(b["wk"])][2] as Array).is_empty() else "") == "@sultan" and clock_min >= float(b["t1"]):
				b["task_end"] = clock_min


## until when: the minute one has to leave this node for what comes next
func _until(c: Dictionary, from: int) -> float:
	var q := _now_next(c)
	return _sets_off(c, from, (c["week"] as Array)[int(q[1])], float(q[2]))


func _do(c: Dictionary, e: Array) -> void:
	if chair != null and c == lord and bool(chair.call("fetch", c, _node_for(c, e))):
		return
	var act := str(e[1])
	var leg := int(c["leg"])
	var hauls := act == "WORK" or (act == "FREE" and int(c["house"]) >= 0)
	if hauls and _haul(c, e):
		return
	if act in ["HOME", "SLEEP", "REST"] and leg == 0 and str(c["place"]) != "" and _in_vain(c, e):
		return
	if act == "SLEEP" or (act in ["REST", "PACK"] and (e[2] as Array).is_empty()):
		_to_bed(c, "SIT" if act == "PACK" and bool(c["fed"]) else act)
		return
	if act in ["EAT", "PACK"] and bool(c["fed"]):
		_sit_on(c)
		c["task_end"] = maxf(_until(c, int(c["node"])), clock_min + 1.0)
		return
	var pid := _leisure(c, e, leg) if act == "FREE" else _leg_place(c, e, leg if act != "PACK" else 0)
	if pid == "bed":
		_to_bed(c, "SIT")
		return
	if act == "HOME":
		_away(c)
		return
	if pid == TOWN:
		_away(c, act)
		return
	var stay := float(e[3])
	# still there, and nothing to change for
	if str(c["place"]) == pid and c.has("stand") and str(c["act"]) == act and clock_min >= float(c["t1"]):
		c["task_end"] = _stretch(c, act, stay, clock_min, int(c["node"]))
		return
	var s := _pick(c, pid, act)
	if s.is_empty():
		var L := _where(c, e)
		for j in range(1, L.size()):      # (full: another of the same line's places)
			var alt := _leg_place(c, e, leg + j)
			if alt == "bed":
				_to_bed(c, "SIT")
				return
			if alt != pid and places.has(alt):
				s = _pick(c, alt, act)
				if not s.is_empty():
					pid = alt
					break
	if s.is_empty():
		c["tries"] = int(c["tries"]) + 1
		metrics["waits"] = int(metrics["waits"]) + 1
		s = _wait_by(c, pid)
		if int(c["tries"]) <= 3 and act != "FREE":      # (a relief waits for the one before him)
			_go(c, pid, "WAIT", s, 0.0)
			c["task_end"] = float(c["t1"]) + 5.0 + 3.0 * _h(int(c["i"]), int(clock_min), 13)
			return
		if act == "FREE":
			s["how"] = "talk|folded|tell"
		_go(c, pid, act, s, 0.0)
		c["task_end"] = maxf(_stretch(c, act, stay, float(c["t1"]), int(s["node"])), float(c["t1"]) + 0.5)
		return
	_go(c, pid, act, s, 0.0)
	c["task_end"] = maxf(_stretch(c, act, stay, float(c["t1"]), int(s["node"])), float(c["t1"]) + 0.5)


## home or to bed for less than a quarter of an hour before one has to be off again: then one stays where one is, or goes ahead to what comes next
func _in_vain(c: Dictionary, e: Array) -> bool:
	var nd := _node_for(c, e)
	if clock_min + trip_min(c, int(c["node"]), nd) + 15.0 <= _until(c, nd):
		return false
	var q := _now_next(c)
	if int(q[1]) == int(c["wk"]):
		return false
	if c.has("stand"):
		c["act"] = "FREE"
		c["task_end"] = maxf(_until(c, int(c["node"])), clock_min + 0.5)
	else:
		_begin(c, int(q[1]))
	return true


## until when one does it: a meal its half hour, a round its stay, a bearer a few minutes (then he looks whether there is anything to carry), else till one must go
func _stretch(c: Dictionary, act: String, stay: float, from: float, nd: int) -> float:
	var end := _until(c, nd)
	match act:
		"EAT":
			return from + 22.0 + 12.0 * _h(int(c["i"]), int(from / 60.0), 6)
		"PACK":
			return from + 15.0 + 8.0 * _h(int(c["i"]), int(from / 60.0), 6)
		"FREE":
			return minf(end, from + 30.0 + 40.0 * _h(int(c["i"]), int(from / 60.0), 7))
	if act == "WORK" and _carries(c):
		return minf(end, from + 6.0 + 6.0 * _h(int(c["i"]), int(from), 8))
	if stay > 0.0:
		return minf(end, from + stay * (0.85 + 0.3 * _h(int(c["i"]), int(from), 9)))
	return end


func _to_bed(c: Dictionary, act: String) -> void:
	var b: Dictionary = c["bed"]
	if b.is_empty():
		_away(c, act)
		return
	if str(c["place"]) != "bed" or clock_min < float(c["t1"]):
		var at := Vector3(b["p"][0], b["p"][1], b["p"][2])
		var nd := int(b["node"])
		var to := Vector2(pos[nd].x - at.x, pos[nd].z - at.z)
		to = to.normalized() * minf(0.7, to.length())
		_go(c, "bed", act, {"at": Vector3(at.x + to.x, pos[nd].y, at.z + to.y), "seat": at, "yaw": float(b["yaw"]), "node": nd, "how": "sleep" if act in ["SLEEP", "REST"] else "cross", "h": at.y - pos[nd].y, "kind": "lie"}, 0.0)
	else:
		c["act"] = act
		c["how"] = "sleep" if act in ["SLEEP", "REST"] else "cross"
	if act == "PACK":
		c["task_end"] = _stretch(c, act, 0.0, float(c["t1"]), int(b["node"]))
	else:
		c["task_end"] = maxf(_until(c, int(b["node"])), maxf(clock_min, float(c["t1"])) + 0.5)


## out at the gate: whoever lives in the town is not here till the morning
func _away(c: Dictionary, act := "HOME") -> void:
	var t: Dictionary = places[TOWN]
	if str(c["place"]) != TOWN:
		_go(c, TOWN, act, {"at": t["door3"], "yaw": 0.0, "node": int(t["node"]), "how": "stand", "h": 0.0, "kind": "at"}, 0.0)
	else:
		c["act"] = act
	c["task_end"] = _stretch(c, act, 0.0, maxf(clock_min, float(c["t1"])), int(t["node"])) if act == "EAT" else maxf(_until(c, int(t["node"])), maxf(clock_min, float(c["t1"])) + 0.5)
	c["up_at"] = _comes_up(c, int(t["node"]))


func _in_town(c: Dictionary, e: Array) -> bool:
	var act := str(e[1])
	if act == "HOME":
		return true
	if act == "SLEEP" or (act in ["REST", "PACK"] and (e[2] as Array).is_empty()):
		return (c["bed"] as Dictionary).is_empty()
	var L := _where(c, e)
	return not L.is_empty() and str(L[0]) == TOWN


## the minute at which whoever is in the town sets out from the gate's terrace again (so he has begun to climb long before it)
func _comes_up(c: Dictionary, nd: int) -> float:
	var w: Array = c["week"]
	var q := _now_next(c)
	var n := int(q[1])
	var due := float(q[2])
	for j in w.size():
		if not _in_town(c, w[n]):
			return _sets_off(c, nd, w[n], due)
		var m := (n + 1) % w.size()
		due += fposmod(float(w[m][0]) - float(w[n][0]), 10080.0)
		n = m
	return INF


## ON THE STEPS (cd_steps.gd). Whoever lives in the town is gone, for the book, as soon as they are out at the gate; but one sees them go down, and come up again in time. This asks
## only the clock: nobody is met or kept there, and nothing of the book hangs on it. {} when one sees nothing of them, else as `figure` has it
func on_the_steps(c: Dictionary) -> Dictionary:
	if c.has("passer"):
		return Steps.passer(c, clock_min)
	if c.has("strolls"):      # ("lane" is something else: how far from the wall a resident walks)
		return Lanes.now(c, clock_min)
	if str(c["place"]) != TOWN or clock_min < float(c["t1"]) or not c.has("down_at"):
		return {}
	var i := int(c["i"])
	if not c.has("road"):
		var sits := i % 3 == 0 and not str(c["line"]).begins_with("child")
		if sits:
			_benches += 1
		c["road"] = Steps.road(i, Steps.halt(["seat", (_benches * 5) % Steps.BENCHES]) if sits else {}, (places[TOWN] as Dictionary)["door3"])
	var r: Dictionary = c["road"]
	var v := float(c["speed"])
	var stop := float(r["stop"])
	var rests := 7.0 + 13.0 * _h(i, int(clock_min / 1440.0), 43) if stop >= 0.0 else 0.0
	var all := float(r["long"]) / v + rests
	var gone := clock_min - float(c["down_at"])
	var back := float(c.get("up_at", INF)) - clock_min
	var t := minf(gone, back)
	if t < 0.0 or t >= all:
		return {}
	var d := t * v
	if stop >= 0.0 and d > stop:
		if d < stop + rests * v:
			return Steps.halted(r, _h(i, int(clock_min / 7.0), 44))
		d -= rests * v
	var down := gone <= back
	var side := (0.32 + 0.62 * _h(i, 77)) * clampf((back - gone) * v / 4.0, -1.0, 1.0)
	return Steps.on_foot(r, d, side, down, _gait(c))


var _benches := 0


## a spot in a place: one's own, or the next free one (those of a house sit down side by side), or {} when it is full
func _pick(c: Dictionary, pid: String, act: String) -> Dictionary:
	var p: Dictionary = places[pid]
	var n := (p["spots"] as Array).size()
	var T: Dictionary = p["taken"]
	var kept: Dictionary = SimPlan.KEPT.get(pid, {})
	var j := -1
	for q: int in kept:
		if str(kept[q]) == str(c["line"]) and str(T.get(q, c["id"])) == str(c["id"]):
			j = q
	if j < 0:
		var from := int(c["k"])
		if act == "FREE":
			from = int(_h(int(c["i"]), int(clock_min / 60.0), 2) * n)
		elif n >= 12:
			from = int(_h(str(c["line"]).hash() % 9973, 1) * n) + int(c["k"])
		for q in n:
			var g := (from + q) % n
			if not T.has(g) and not kept.has(g):
				j = g
				break
	if j < 0:
		return {}
	return {"at": p["spots"][j], "seat": p["seat"][j], "yaw": p["yaw"][j], "node": int(p["nodes"][j]), "how": p["how"][j], "h": p["h"][j], "kind": p["kind"][j], "j": j}


## no place left: one stands in the way to it, behind whoever waits there already
func _wait_by(c: Dictionary, pid: String) -> Dictionary:
	var p: Dictionary = places[pid]
	var L: Array = p["line"]
	var at := 0
	while at < L.size() and str(L[at]) != "" and str(L[at]) != str(c["id"]):
		at += 1
	if at == L.size():
		L.append("")
	L[at] = c["id"]
	var ids := route(int(c["node"]), int(p["node"]))
	# (and not on top of whoever sits or stands there, nor of the others who wait)
	var full: Array = (p["spots"] as Array).duplicate()
	for id: String in L:
		if id != "" and id != str(c["id"]):
			full.append((_by_id[id] as Dictionary)["spot"])
	var back := 1.1
	var i := ids.size() - 1
	while i > 0:
		var d := pos[ids[i]].distance_to(pos[ids[i - 1]])
		while back <= d:
			var q := pos[ids[i]].lerp(pos[ids[i - 1]], back / d)
			var free := true
			for o: Vector3 in full:
				free = free and o.distance_squared_to(q) > 0.72
			if free:
				return {"at": q, "yaw": atan2(pos[ids[i]].x - q.x, pos[ids[i]].z - q.z), "node": int(ids[i - 1]), "how": "wait", "h": 0.0, "kind": "at", "line": at}
			back += 0.35
		back -= d
		i -= 1
	# (or, coming from close by, anywhere round it where there is room)
	var open: Array = [int(p["node"])]
	var seen := {int(p["node"]): true}
	while not open.is_empty() and seen.size() < 90:
		var n: int = open.pop_front()
		for m: int in star.get_point_connections(n):
			var long := pos[n].distance_to(pos[m])
			for u in range(1, int(long / 0.5) + 2):
				var q := pos[n].move_toward(pos[m], 0.5 * u)
				if full.all(func(o: Vector3) -> bool: return o.distance_squared_to(q) > 0.72):
					var to := pos[int(p["node"])] - q
					return {"at": q, "yaw": atan2(to.x, to.z), "node": n if 0.5 * u < long * 0.5 else m, "how": "wait", "h": 0.0, "kind": "at", "line": at}
			if not seen.has(m):
				seen[m] = true
				open.append(m)
	return {"at": pos[ids[0]], "yaw": float(c.get("ry", 0.0)), "node": int(ids[0]), "how": "wait", "h": 0.0, "kind": "at", "line": at}


func _release(c: Dictionary) -> void:
	if c.has("stand"):
		var p: Dictionary = places.get(str(c["stand"][0]), {})
		if not p.is_empty() and str((p["taken"] as Dictionary).get(int(c["stand"][1]), "")) == str(c["id"]):
			(p["taken"] as Dictionary).erase(int(c["stand"][1]))
		c.erase("stand")
	if c.has("in_line"):
		var L: Array = (places[str(c["in_line"][0])] as Dictionary)["line"]
		if int(c["in_line"][1]) < L.size() and str(L[int(c["in_line"][1])]) == str(c["id"]):
			L[int(c["in_line"][1])] = ""
		while not L.is_empty() and str(L.back()) == "":
			L.pop_back()
		c.erase("in_line")


## set off for a spot. The way starts where the body is drawn (KMover) and goes by the graph's nodes, a little to the right of each stretch where there is room.
## ago: minutes since one set off (whoever is under way when the visitor's day begins)
func _go(c: Dictionary, pid: String, act: String, s: Dictionary, ago: float) -> void:
	var from: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
	var was_hid := bool(c.get("hid", false))
	if c.has("rides") and pid != "chair" and chair != null:
		chair.call("leave", c)
	_release(c)
	if s.has("j"):
		((places[pid] as Dictionary)["taken"] as Dictionary)[int(s["j"])] = c["id"]
		c["stand"] = [pid, int(s["j"])]
	elif s.has("line"):
		c["in_line"] = [pid, int(s["line"])]
		var L: Array = (places[pid] as Dictionary)["line"]
		while L.size() <= int(s["line"]):
			L.append("")
		L[int(s["line"])] = c["id"]
	var to: Vector3 = s["at"]
	var ids := route(int(c["node"]), int(s["node"]))
	var path: Array = [from]
	var inn: Array = []
	var lane := float(c["lane"])
	var n := ids.size()
	if n == 1 and from.distance_to(to) < 0.05:
		n = 0
	for i in n:
		var q := pos[ids[i]]
		var room := lane
		var hid := false
		if i > 0:
			var e: Array = _edge.get(int(ids[i - 1]) * 65536 + int(ids[i]), [0.0, false])
			room = minf(room, float(e[0]))
			hid = bool(e[1])
		if i < n - 1:
			room = minf(room, float((_edge.get(int(ids[i]) * 65536 + int(ids[i + 1]), [0.0, false]) as Array)[0]))
		if room > 0.01 and n > 1:
			var d := (pos[ids[i + 1]] if i < n - 1 else to) - (pos[ids[i - 1]] if i > 0 else from)
			d.y = 0.0
			if d.length() > 0.2:
				q += d.normalized().cross(Vector3.UP) * room
		path.append(q)
		inn.append(hid if i > 0 else false)
	path.append(to)
	inn.append(false)
	if not inn.is_empty():
		inn[0] = (n > 1 and bool((_edge.get(int(ids[0]) * 65536 + int(ids[1]), [0.0, false]) as Array)[1])) or (was_hid and str(c["place"]) == TOWN)
		inn[inn.size() - 1] = pid == TOWN or (n > 1 and bool((_edge.get(int(ids[n - 2]) * 65536 + int(ids[n - 1]), [0.0, false]) as Array)[1]))
	if chair != null:
		chair.call("round", path, inn)
	var long := 0.0
	for i in path.size() - 1:
		long += (path[i] as Vector3).distance_to(path[i + 1])
	c["path"] = path
	c["path_in"] = inn
	c["ids"] = ids
	c["path_m"] = long
	c["seg"] = 0
	c["seg_m"] = 0.0
	c["t0"] = clock_min - ago
	c["t1"] = clock_min - ago + long / float(c["speed"])
	c["act"] = act
	c["place"] = pid
	c["spot"] = to
	c["seat"] = s.get("seat", to)
	c["spot_yaw"] = float(s["yaw"])
	c["how"] = _at_table(s) if act in ["EAT", "PACK"] else str(s["how"])
	c["kind"] = str(s["kind"])
	c["top"] = float(s["h"])
	c["goal"] = int(s["node"])
	if pid == TOWN:
		c["down_at"] = float(c["t1"])


## one has eaten, and sits on a while
func _sit_on(c: Dictionary) -> void:
	c["act"] = "SIT"
	c["how"] = {"eat": "talk|folded|tell", "cross": "cross"}.get(str(c["how"]), "sittalk|sit|sittalk")


## a desk one eats at is a table
static func _at_table(s: Dictionary) -> String:
	if str(s["kind"]) == "at":
		return "eat"
	return "cross" if str(s["kind"]) == "lie" else "sup|gab|sup|cross" if float(s["h"]) < 0.34 else "sitdrink|sitdrink|sittalk|sit"


# ================================================================================================================ the day begins
## everyone where the hour has them: at set-up and whenever the clock is set. Whoever would be on the way is on the way
func _start_day(why: String) -> void:
	jobs.clear()
	for id: String in place_ids:
		(places[id]["taken"] as Dictionary).clear()
		(places[id]["line"] as Array).clear()
	for c: Dictionary in citizens:
		c.erase("stand")
		c.erase("in_line")
		c.erase("rides")
		c["job"] = {}
		c["wk"] = -1
	if not lord.is_empty():
		_put(lord, why)
	for c: Dictionary in citizens:
		if c != lord:
			_put(c, why)
	if chair != null:
		chair.call("seize", why)
	_plan_jobs()
	_pose_pass(true)
	_make_grid()


func _put(c: Dictionary, why: String) -> void:
	var w: Array = c["week"]
	var q := SimPlan.at(w, clock_min)
	var i := int(q[0])
	var gone := -1.0      # (one whose way takes him hours may be found on it: he left so many minutes ago)
	if chair != null and c == lord and not (str(w[i][1]) in ARRIVES):
		var was := posmod(i - 1, w.size())
		if float(q[1]) < trip_min(c, _node_for(c, w[was]), _node_for(c, w[i])):
			gone = float(q[1])
			i = was
			q = [i, 600.0, 0.0]
	var e: Array = w[i]
	c["wk"] = i
	c["tries"] = 0
	c["fed"] = false
	c["leg"] = int(float(q[1]) / float(e[3])) if float(e[3]) > 0.0 and str(e[1]) == "WORK" else (int(float(q[1]) / 50.0) if str(e[1]) == "FREE" else 0)
	c["act"] = ""
	c["place"] = ""
	c["node"] = _node_for(c, e)
	c["spot"] = pos[int(c["node"])]
	c.erase("mv_at")
	if chair != null and c == lord:
		chair.call("stand", chair.call("dock_of", int(c["node"])))
	_do(c, e)
	c["t0"] = clock_min
	c["t1"] = clock_min
	c["path"] = [c["spot"], c["spot"]]
	c["path_in"] = [false]
	c["ids"] = PackedInt64Array([int(c["goal"])]) if c.has("goal") else PackedInt64Array([int(c["node"])])
	c["node"] = int(c["ids"][0])
	c["path_m"] = 0.0
	if str(c["act"]) in ["EAT", "PACK"] and float(q[1]) > 24.0:      # (he has eaten, and sits on)
		c["fed"] = true
		_sit_on(c)
	if str(c["place"]) == TOWN:      # (how long ago they went out at the gate)
		var last := posmod(i - 1, w.size())
		c["down_at"] = clock_min - (10080.0 if _in_town(c, w[last]) else float(q[1]) - 4.5 - trip_min(c, _node_for(c, w[last]), int((places[TOWN] as Dictionary)["node"])))
	c.erase("mv_at")      # (the mover has no spot of a person's before the first pass: what sets off from it has `spot`)
	KMover.warp(c, why)
	if chair != null and c == lord:
		chair.call("settle", c)
	# how long he has been at it; and who has to be elsewhere soon has left already
	c["task_end"] = clock_min + 1.0 + 12.0 * _h(int(c["i"]), 41) if str(c["act"]) in ["WORK", "FREE", "EAT", "PACK"] and _until(c, int(c["node"])) > clock_min + 14.0 else maxf(_until(c, int(c["node"])), clock_min)
	var nx := _now_next(c) if gone < 0.0 else [i, posmod(i + 1, w.size()), 0.0]
	var f: Array = w[int(nx[1])]
	var off := _sets_off(c, int(c["node"]), f, float(nx[2])) if gone < 0.0 else clock_min - gone
	if off < clock_min - 1.0:
		if chair != null and c == lord:
			chair.set("ago", clock_min - off)
		_begin(c, int(nx[1]))
		if chair != null:
			chair.set("ago", 0.0)
		var ago := minf(clock_min - off, maxf(0.0, float(c["t1"]) - float(c["t0"]) - 0.5))
		c["t0"] = float(c["t0"]) - ago
		c["t1"] = float(c["t1"]) - ago
		c["task_end"] = maxf(float(c["task_end"]) - ago, float(c["t1"]) + 0.5)
		KMover.warp(c, why)


# ================================================================================================================ goods
func _book(col: String, g: String, q: float) -> void:
	if not ledger.has(g):
		ledger[g] = {"opening": 0.0, "made": 0.0, "imported": 0.0, "exported": 0.0, "consumed": 0.0, "spoiled": 0.0, "stolen": 0.0}
	(ledger[g] as Dictionary)[col] = float((ledger[g] as Dictionary)[col]) + q
	if col == "consumed" and q > 0.0:
		_used_now = true


func _holdings() -> Dictionary:
	var out := {}
	for g: String in SimPlan.GOODS:
		out[g] = 0.0
	for id: String in stores:
		_sum(out, stores[id]["stock"])
	for c: Dictionary in citizens:
		_sum(out, c["bag"])
	for cv: Dictionary in caravans:
		if str(cv["state"]) == "here":
			_sum(out, cv["cargo"])
	return out


static func _sum(out: Dictionary, st: Dictionary) -> void:
	for g: String in st:
		out[g] = float(out.get(g, 0.0)) + float(st[g])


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


static func _room(st: Dictionary, cap_kg: float, cap_m3: float, g: String) -> float:
	var h := _kg_m3_of(st)
	return maxf(0.0, minf(cap_kg - h.x, (cap_m3 - h.y) * kg_m3(g)) - 1e-6)


func room_for(id: String, g: String) -> float:
	var s: Dictionary = stores[id]
	return _room(s["stock"], float(s["cap_kg"]), float(s["cap_m3"]), g)


func _add(id: String, g: String, kg: float) -> float:
	var q := minf(kg, room_for(id, g))
	if q <= 0.0:
		return 0.0
	var st: Dictionary = stores[id]["stock"]
	st[g] = float(st.get(g, 0.0)) + q
	return q


static func _take(st: Dictionary, g: String, kg: float) -> float:
	var q := minf(kg, float(st.get(g, 0.0)))
	if q <= 0.0:
		return 0.0
	st[g] = float(st[g]) - q
	if float(st[g]) < 1e-7:
		st.erase(g)
	return q


func _short(g: String, q: float) -> void:
	if q > 1e-6:
		short[g] = float(short.get(g, 0.0)) + q


func _has(id: String, g: String) -> float:
	return float(_stock(id).get(g, 0.0))


## a store's goods, or those on the cart that stands there
func _stock(id: String) -> Dictionary:
	if stores.has(id):
		return stores[id]["stock"]
	for cv: Dictionary in caravans:
		if str(cv["id"]) == id and str(cv["state"]) == "here":
			return cv["cargo"]
	return {}


func place_of(id: String) -> String:
	if stores.has(id):
		return stores[id]["at"]
	return SimPlan.CARTS[id][0]


func _wants(id: String, g: String) -> float:
	var s: Dictionary = stores[id]
	var q := float((s["keep"] as Dictionary).get(g, 0.0))
	var more: Dictionary = (s["days"] as Dictionary).get(str(posmod(int(clock_min / 1440.0), 7)), {})
	return q + (float(more.get(g, 0.0)) if fposmod(clock_min / 60.0, 24.0) >= float(more.get("after", 0.0)) else 0.0)


func _seed_stocks() -> void:
	for id: String in stores:
		for g: String in stores[id]["keep"]:
			_add(id, g, float(stores[id]["keep"][g]) * (0.72 + 0.28 * _h(id.hash() % 9973, g.hash() % 997)))
	_add("kitchen", "dish", 60.0)
	_add("garden", "greens", 12.0)
	# (as the week's day has them: the seven bays under the bath, a day's wood each)
	var d := fposmod(clock_min / 1440.0 + 1.0, 7.0)
	stores["furnace"]["stock"] = {"wood": maxf(60.0, 2100.0 - 300.0 * d)}
	# whoever is out with yesterday's bread in the bag
	for c: Dictionary in citizens:
		var w: Array = c["week"]
		var i := int(SimPlan.at(w, clock_min)[0])
		for j in w.size():
			var e: Array = w[(i + j) % w.size()]
			if str(e[1]) == "EAT":
				break
			if str(e[1]) == "PACK":
				_pack(c, stores[str(c["mess"])], false)


# ---------------------------------------------------------------------------------------------------- meals
func _meal_of(id: String) -> Dictionary:
	return SimPlan.MEAL[str(stores[id]["mess"])]


## one meal out of a mess's store into the bag
func _pack(c: Dictionary, s: Dictionary, lack := true) -> void:
	var M: Dictionary = SimPlan.MEAL[str(s["mess"])]
	var got := 0.0
	for g: String in M:
		var q := _take(s["stock"], g, float(M[g]))
		if q > 0.0:
			(c["bag"] as Dictionary)[g] = float((c["bag"] as Dictionary).get(g, 0.0)) + q
			got += q
		if lack:
			_short(g, float(M[g]) - q)
	if got > 0.08:
		c["packed"] = int(c["packed"]) + 1


func _eat(c: Dictionary, src: Dictionary, M: Dictionary) -> bool:
	var food := 0.0
	var need := 0.0
	for g: String in M:
		var q := _take(src, g, float(M[g]))
		if q > 0.0:
			_book("consumed", g, q)
		_short(g, float(M[g]) - q)
		if g != "tea":
			food += q
			need += float(M[g])
	c["fed"] = true
	if food < need * 0.5:
		metrics["hungry"] = int(metrics["hungry"]) + 1
		(metrics["hungry_eg"] as Array).append("%s at %s, %s %.2f h" % [c["id"], c["place"], SimPlan.DAYS[posmod(int(clock_min / 1440.0), 7)], fposmod(clock_min / 60.0, 24.0)])
		if (metrics["hungry_eg"] as Array).size() > 40:
			(metrics["hungry_eg"] as Array).pop_front()
		if food > 0.0:
			needs.call("meal", c, "single")
		return false
	c["last_meal"] = clock_min
	needs.call("meal", c, "full")
	metrics["meals"] = int(metrics["meals"]) + 1
	return true


func _finish(c: Dictionary) -> void:
	var act := str(c["act"])
	match act:
		"EAT":
			if not bool(c["fed"]):
				var w: Array = c["week"]
				var e: Array = w[int(c["wk"])]
				var id := _mess(c, e)
				_eat(c, stores[id]["stock"], _meal_of(id))
				# and what one takes along: a meal for each that comes before the next table
				for j in range(1, w.size()):
					var f: Array = w[(int(c["wk"]) + j) % w.size()]
					if str(f[1]) == "EAT":
						break
					if str(f[1]) == "PACK":
						_pack(c, stores[id])
		"PACK":
			if not bool(c["fed"]):
				var b: Dictionary = c["bag"]
				_eat(c, b, SimPlan.MEAL["dish"] if float(b.get("dish", 0.0)) > 0.2 else SimPlan.MEAL["raw"])
				c["packed"] = maxi(0, int(c["packed"]) - 1)
		"FETCH":
			_fetch(c)
		"DELIVER":
			_deliver(c)
	c["last_done"] = [act, str(c["place"]), clock_min]
	_next(c)


# ---------------------------------------------------------------------------------------------------- those who carry
func _carries(c: Dictionary) -> bool:
	if not c.has("carries"):
		var on := false
		for id: String in stores:
			for q: String in stores[id]["by"]:
				on = on or q == str(c["line"]) or (q.begins_with("house:") and int(q.get_slice(":", 1)) == int(c["house"]))
		c["carries"] = on
	return c["carries"]


## a load, if there is one that can be there and done with before one has to go: true when one is off with it
func _haul(c: Dictionary, e: Array) -> bool:
	if not _carries(c):
		return false
	var job: Dictionary = c["job"]
	if job.is_empty():
		job = _claim(c, str((places.get(_leg_place(c, e, 0), {}) as Dictionary).get("zone", "")) if str(e[5]) != "" else "")
	if job.is_empty():
		return false
	var load := bool(job["loaded"])
	var pid := place_of(str(job["to"]) if load else str(job["from"]))
	var s := _pick(c, pid, "FREE")
	if s.is_empty():
		s = _wait_by(c, pid)
	_go(c, pid, "DELIVER" if load else "FETCH", s, 0.0)
	c["task_end"] = float(c["t1"]) + 2.5
	return true


## (`only`: at a feast one carries for that house and no other)
func _claim(c: Dictionary, only: String) -> Dictionary:
	var best := {}
	var bd := INF
	var nd := int(c["node"])
	for j: Dictionary in jobs:
		if str(j["by"]) != "":
			continue
		var mine := false
		for q: String in j["who"]:
			mine = mine or q == str(c["line"]) or (q.begins_with("house:") and int(q.get_slice(":", 1)) == int(c["house"]))
		if not mine or (only != "" and str(places[place_of(str(j["to"]))]["zone"]) != only):
			continue
		var a := int(places[place_of(str(j["from"]))]["node"])
		var b := int(places[place_of(str(j["to"]))]["node"])
		var time := walk_min(c, nd, a) + walk_min(c, a, b) + 7.0
		if clock_min + time > _until(c, b):
			continue
		var d := time - float(j["late"])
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
	var q := _take(_stock(str(job["from"])), g, minf(float(job["kg"]), float(c["carry_kg"]) - _kg_m3_of(c["bag"]).x))
	if q > 0.0:
		(c["bag"] as Dictionary)[g] = float((c["bag"] as Dictionary).get(g, 0.0)) + q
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
	var q := _add(str(job["to"]), g, have)
	_take(c["bag"], g, q)
	metrics["carried_loads"] = int(metrics["carried_loads"]) + 1
	metrics["carried_kg"] = float(metrics["carried_kg"]) + q
	if have - q > 1e-6:      # (no room: the rest goes back to where it came from)
		metrics["undelivered_kg"] = float(metrics["undelivered_kg"]) + have - q
		if stores.has(str(job["from"])) and str(job["to"]) != str(job["from"]):
			job["to"] = job["from"]
			job["kg"] = have - q
			return
	jobs.erase(job)
	c["job"] = {}


func _bound(col: String, id: String, g: String) -> float:
	var s := 0.0
	for j: Dictionary in jobs:
		if str(j[col]) == id and str(j["g"]) == g and (col == "to" or not bool(j["loaded"])):
			s += float(j["kg"])
	return s


## the hour's loads: every store that has less than two thirds of what is wanted there, from the first of its sources that has some
func _plan_jobs() -> void:
	for j: Dictionary in jobs.duplicate():
		if str(j["by"]) == "":
			jobs.erase(j)
	var day := posmod(int(clock_min / 1440.0), 7)
	var hour := fposmod(clock_min / 60.0, 24.0)
	for id: String in stores:
		var s: Dictionary = stores[id]
		var W8: Array = s["when"]
		if not W8.is_empty():
			var h := hour + (24.0 if day != int(W8[0]) and posmod(day - 1, 7) == int(W8[0]) else 0.0)
			if (day != int(W8[0]) and h < 24.0) or h < float(W8[1]) or h > float(W8[2]):
				continue
		var goods := {}
		for g: String in s["keep"]:
			goods[g] = true
		for g: String in (s["days"] as Dictionary).get(str(day), {}):
			if g != "after":
				goods[g] = true
		for g: String in goods:
			var want := _wants(id, g)
			var lack := minf(want - _has(id, g) - _bound("to", id, g), room_for(id, g) - _bound("to", id, g))
			if lack < want * 0.3 and lack < 26.0:
				continue
			var load := TRAY if g == "dish" else 26.0
			if "porter" in s["by"] or "fuelman" in s["by"]:
				load = 42.0
			for src: String in s["from"]:
				var have := _has(src, g) - _bound("from", src, g) - (KITCHENS_OWN if src == "kitchen" and g == "dish" else 0.0)
				var n := 0
				while lack > (0.1 if g == "tea" else 0.8) and have > (0.1 if g == "tea" else 0.8) and n < 24:
					var k := minf(load, minf(lack, have))
					_job_seq += 1
					jobs.append({"id": "job.%d" % _job_seq, "who": s["by"], "from": src, "to": id, "g": g, "kg": k, "by": "", "loaded": false, "late": (30.0 if g == "dish" else 0.0) + 40.0 * clampf(lack / maxf(want, 0.1), 0.0, 1.0)})
					lack -= k
					have -= k
					n += 1
				if lack <= 0.8:
					break


# ---------------------------------------------------------------------------------------------------- what comes in at the gates
func _make_carts() -> void:
	for id: String in SimPlan.CARTS:
		var q: Array = SimPlan.CARTS[id]
		caravans.append({"id": id, "name": q[7], "kind": "cart", "state": "gone", "place": q[0], "cargo": {}, "cap_kg": float(q[4]), "cap_m3": float(q[5]), "leave": 0.0, "last": -1})
	_tick_carts()


func _tick_carts() -> void:
	var d := int(floorf(clock_min / 1440.0))
	var m := fposmod(clock_min, 1440.0)
	for cv: Dictionary in caravans:
		var q: Array = SimPlan.CARTS[cv["id"]]
		if str(cv["state"]) == "gone" and int(cv["last"]) != d and posmod(d, 7) in q[1] and m >= float(q[2]) * 60.0 and m < float(q[2]) * 60.0 + float(q[3]):
			cv["state"] = "here"
			cv["last"] = d
			cv["leave"] = d * 1440.0 + float(q[2]) * 60.0 + float(q[3])
			cv["cargo"] = {}
			var cost := 0.0
			for g: String in q[6]:
				var k := minf(float(q[6][g]), _room(cv["cargo"], cv["cap_kg"], cv["cap_m3"], g))
				var held := 0.0      # (nobody brings what the houses it goes to have plenty of)
				var want := 0.0
				for id: String in stores:
					if str(cv["id"]) in stores[id]["from"]:
						held += _has(id, g)
						want += _wants(id, g)
				k = minf(k, maxf(0.0, want * 1.05 - held))
				if k > (0.2 if g == "tea" else 1.0):
					cv["cargo"][g] = k
					_book("imported", g, k)
					cost += k * float(SimPlan.PRICE[g])
			_pay(TREASURY, TOWN, cost, str(cv["name"]))
			metrics["caravan_trades"] = int(metrics["caravan_trades"]) + 1
			_plan_jobs()
		elif str(cv["state"]) == "here" and clock_min >= float(cv["leave"]):
			for g: String in cv["cargo"]:
				_book("exported", g, float(cv["cargo"][g]))
			cv["cargo"] = {}
			cv["state"] = "gone"
			for j: Dictionary in jobs.duplicate():
				if str(j["from"]) == str(cv["id"]) and not bool(j["loaded"]):
					if str(j["by"]) != "":
						(_by_id[str(j["by"])] as Dictionary)["job"] = {}
					jobs.erase(j)


# ================================================================================================================ the hour, the night, the week's pay
func _at_post(place: String, lines: Array = []) -> float:
	var k := 0.0
	for c: Dictionary in citizens:
		if str(c["act"]) in ["WORK", "FETCH", "DELIVER"] and str(c["place"]).begins_with(place) and clock_min >= float(c["t1"]) and (lines.is_empty() or str(c["line"]) in lines):
			k += float(needs.call("efficiency", c, clock_min))
	return k


func _produce_hour() -> void:
	# the kitchens: cooked food out of what lies on the long table
	var raw: Dictionary = stores["kitchen.raw"]["stock"]
	var want := minf(_at_post("kitchen.", COOKS) * DISH_HR * float(gov_k.get("kitchen", 1.0)), room_for("kitchen", "dish"))
	var veg := float(raw.get("roots", 0.0)) + float(raw.get("greens", 0.0))
	var q := minf(want, minf(float(raw.get("grain", 0.0)) / float(DISH_OF["grain"]), veg / float(DISH_OF["veg"])))
	if q > 0.0:
		_book("consumed", "grain", _take(raw, "grain", q * float(DISH_OF["grain"])))
		var v := q * float(DISH_OF["veg"])
		var gr := _take(raw, "greens", minf(v, maxf(v * 0.6, v - float(raw.get("roots", 0.0)))))
		_book("consumed", "greens", gr)
		_book("consumed", "roots", _take(raw, "roots", v - gr))
		_book("made", "dish", _add("kitchen", "dish", q))
	_short("grain", maxf(0.0, want - q) * float(DISH_OF["grain"]) * 0.2)
	# the kitchen garden
	var g := _add("garden", "greens", (_at_post("street.week") + _at_post("street.orchard.work", ["gardener.kitchen"])) * GREENS_HR * float(gov_k.get("garden", 1.0)))
	if g > 0.0:
		_book("made", "greens", g)
	# the fire under the bath
	if _at_post("bath.fire") > 0.0:
		var b := _take(stores["furnace"]["stock"], "wood", BURN_HR)
		if b > 0.0:
			_book("consumed", "wood", b)
		_short("wood", BURN_HR - b)


func _govern_hour() -> void:
	books.call("observe", clock_min, _books_totals())
	var held := _holdings()
	# (a feast is cooked for from the morning: what is ordered and not yet carried up counts as wanting)
	var day := str(posmod(int(clock_min / 1440.0), 7))
	for id: String in stores:
		var more: Dictionary = (stores[id]["days"] as Dictionary).get(day, {})
		if more.has("dish") and fposmod(clock_min / 60.0, 24.0) < 20.0:
			held["dish"] = float(held["dish"]) - maxf(0.0, float(more["dish"]) + float((stores[id]["keep"] as Dictionary).get("dish", 0.0)) - _has(id, "dish"))
	gov_k = governor.call("look", clock_min, books, {"kitchen": {"out": ["dish"]}, "garden": {"out": ["greens"]}}, {}, func(g: Variant) -> float: return float(held.get(str(g), 0.0)), {})


func _night() -> void:
	var L: Array = []
	for id: String in stores:
		if not id.begins_with("house.") and id != TOWN and not (stores[id]["stock"] as Dictionary).is_empty():
			L.append(stores[id]["stock"])
	var rot: Dictionary = KTownSpoil.night(L, SPOIL, {"whole": false})
	for g: String in rot:
		if g != "kept":
			_book("spoiled", g, float(rot[g]))


## what a purse lets go in a day, and what of it the town pays back: the ground's rent, the gate's penny, the fifth in opals
func _end_of_day() -> void:
	for p: String in _purses():
		var b := _bal(p)
		if b > 1.0:
			_pay(p, TOWN, b / 7.0, "to the town")
	_pay(TOWN, TREASURY, maxf(0.0, _bal(TOWN) - 20000.0), "rents and dues")
	for g: String in stores[TOWN]["keep"]:      # (they have a market of their own down there)
		var q := _add(TOWN, g, maxf(0.0, float(stores[TOWN]["keep"][g]) - _has(TOWN, g)))
		if q > 0.0:
			_book("imported", g, q)
	if _bal(TILL) > 200.0:
		_pay(TILL, TREASURY, _bal(TILL) - 200.0, "the tea counter's takings")


## Firaiḍē at three: one from each table comes for the week's pay of all of them
func _payday() -> void:
	for p: String in _purses():
		var n := 0
		for c: Dictionary in citizens:
			if "purse:" + str(c["mess"]) == p and str(c["line"]) not in ["sultan", "petitioner", "stonesitter", "stander", "visitor", "caller", "buyer", "gazer", "child.town", "merchant", "envoy.iron", "envoy.yuni", "historian", "guest.dalab", "guest.voth"]:
				n += 1
		metrics["paid"] = float(metrics["paid"]) + _pay(TREASURY, p, n * WAGE * 6.0, "the week")


# ---------------------------------------------------------------------------------------------------- money
func _purses() -> Array:
	var out: Array = []
	for id: String in stores:
		if str(stores[id]["mess"]) != "" and id not in ["feast", "dome"]:
			out.append("purse:" + id)
	return out


func _open_accounts() -> void:
	kmoney = KMoney.new({CURRENCY: {"name": "qud", "talent": 0.05}})
	for q: Array in [[TREASURY, "citadel", "treasury", "the Treasury", 600000], [TOWN, "erehwon", "trader", "the town", 20000], [TILL, "tea", "workplace", "the tea counter's till", 200], ["player", "player", "player", "your purse", 120]]:
		_account(q[0], q[1], q[2], q[3], int(q[4]))
	for p: String in _purses():
		_account(p, p.trim_prefix("purse:"), "household", "the purse of " + p.trim_prefix("purse:"), 300)
	var specs := {}
	for g: String in SimPlan.GOODS:
		specs["cd_" + g] = {"label": SimPlan.LABEL[g], "unit_kg": 1.0, "food": g != "wood", "stack": 50}
	KItems.register_goods(specs)
	books = KTownBooks.new()
	governor = KTownGovern.new(GOVERN)


func _account(id: String, owner: String, kind: String, nm: String, n: int) -> void:
	kmoney.call("account", {"id": id, "owner": owner, "kind": kind, "currency": CURRENCY, "settlement": "citadel", "name": nm})
	kmoney.call("mint", id, n * KMoney.MINOR, "opening")


func _bal(acct: String) -> float:
	return float(kmoney.call("balance", acct)) / float(KMoney.MINOR)


func _pay(from: String, to: String, sum: float, why: String) -> float:
	var n := int(floor(sum * float(KMoney.MINOR) + 1e-6))
	if n <= 0 or from == to:
		return 0.0
	return float(kmoney.call("pay", from, to, n, why)) / float(KMoney.MINOR)


func reset_ledger() -> void:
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
	return {"max_abs_residual": worst, "money_residual": mres, "ok": worst < 0.01 and bad.is_empty(), "goods": rows, "treasury": _bal(TREASURY)}


func _books_totals() -> Dictionary:
	var out := {"made": {}, "used": {}, "short": short.duplicate(), "exported": {}, "imported": {}, "spoiled": {}}
	for g: String in ledger:
		for q: Array in [["made", "made"], ["used", "consumed"], ["exported", "exported"], ["imported", "imported"], ["spoiled", "spoiled"]]:
			(out[q[0]] as Dictionary)[g] = float((ledger[g] as Dictionary)[q[1]])
	return out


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
	_give_way(dtm)
	if chair != null:
		chair.call("tick", dtm)
	_nd_acc += dtm
	if _nd_acc >= 0.5:
		for c: Dictionary in citizens:
			var on_way := clock_min < float(c["t1"])
			needs.call("advance", c, _nd_acc, "WALK" if on_way else "SIT" if str(c["act"]) == "RIDE" else str(c["act"]), float(c["labour"]) if str(c["act"]) in ["WORK", "FETCH", "DELIVER"] and not on_way else 0.0, c["rate"])
			if on_way:
				metrics["walk_min"] = float(metrics["walk_min"]) + _nd_acc
		metrics["person_min"] = float(metrics["person_min"]) + _nd_acc * citizens.size()
		_nd_acc = 0.0
	for c: Dictionary in citizens:
		if clock_min >= float(c["task_end"]):
			_finish(c)
	var hb := int(clock_min / 60.0)
	if hb != _last_hour:
		_last_hour = hb
		_produce_hour()
		_govern_hour()
		_plan_jobs()
		if posmod(hb, 168) == 4 * 24 + 15:
			_payday()
	var db := int(clock_min / 1440.0)
	if db != _last_day:
		_last_day = db
		_spoil_due = true
		_end_of_day()
	_tick_carts()
	if _spoil_due and not _used_now:
		_spoil_due = false
		_night()
	_pose_acc += dtm
	_pose_pass(_pose_acc >= POSE_EVERY)


func set_viewer(p: Vector3) -> void:
	viewer = p


## whoever is about to walk into the visitor stops (his times slip, so the mover holds him); after a while he goes on, as one does
func _give_way(dtm: float) -> void:
	if viewer == Vector3.INF:
		return
	for c: Dictionary in _near:
		if clock_min >= float(c["t1"]) or not (c.get("mv_at") is Vector3):
			continue
		if clock_min <= float(c.get("pause", -INF)):
			hold(c, dtm)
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
		hold(c, dtm)


## somebody is spoken to: on their way they stop for it
func pause(c: Dictionary, minutes: float) -> void:
	if c.has("rides") and chair != null:
		chair.call("pause", minutes)
	c["pause"] = clock_min + minutes


## somebody stands still for a while on their way (spoken to, or in the visitor's): everything after it slips
func hold(c: Dictionary, minutes: float) -> void:
	if clock_min >= float(c["t1"]):
		return
	c["t0"] = float(c["t0"]) + minutes
	c["t1"] = float(c["t1"]) + minutes
	c["task_end"] = maxf(float(c["task_end"]), float(c["t1"]) + 0.5)
	c["waits"] = clock_min


func jump_to(day: float, hour: float) -> void:
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	_last_hour = int(clock_min / 60.0)
	_last_day = int(clock_min / 1440.0)
	for cv: Dictionary in caravans:
		for g: String in cv["cargo"]:
			_book("exported", g, float(cv["cargo"][g]))
		cv["cargo"] = {}
		cv["state"] = "gone"
		cv["last"] = -1
	# (what a bearer had on the back is put down where it came from)
	for c: Dictionary in citizens:
		var j: Dictionary = c["job"]
		if not j.is_empty() and bool(j["loaded"]):
			var g := str(j["g"])
			var q := _take(c["bag"], g, float(j["kg"]))
			var back := str(j["from"]) if stores.has(str(j["from"])) else str(j["to"])
			var left := q - _add(back, g, q)
			if left > 0.0:
				_book("spoiled", g, left)
		c["job"] = {}
	_start_day("jump")
	_tick_carts()


func tick_frame(dt: float, day: float, hour: float, viewer_pos: Vector3) -> void:
	eye = viewer_pos
	var target: float = floorf(day) * 1440.0 + hour * 60.0
	var was := clock_min
	if target - clock_min > 720.0 or target < clock_min - 1.0:
		jump_to(day, hour)
	elif target > clock_min:
		step_minutes(target - clock_min)
	time_moves = absf(clock_min - was) > 1e-7
	if time_moves and dt > 1e-4 and clock_min - was < 5.0:
		mps = lerpf(mps, (clock_min - was) / dt, 0.1)
	_grid_acc += dt
	if _grid_acc > 0.2:
		_grid_acc = 0.0
		_make_grid()


# ================================================================================================================ poses
## the great wheels of the gate (cd_z_gate.gd `_wheel`): whoever has a spot there with the movement "push" goes round with it, sunwise, a hand on the rail, as fast as it goes at the
## clock's own pace. The rail has two free holds, opposite one another: one waits until one of them comes by, walks whole turns, and is back where one came in when one has to go
const ROUNDS := {"gate.wheel.w": Vector3(-17.25, -1.5, -0.75), "gate.wheel.e": Vector3(17.25, -1.5, -0.75)}
const ROUND_MIN := 46.0 / 3.0             # game minutes to a turn
const ROUND_R := 3.43                     # so far from the axle one walks


## how far round one is: [radians since one took hold, radians until one lets go], or nothing
func _round(c: Dictionary) -> Array:
	if not ROUNDS.has(str(c["place"])) or str(c["how"]) != "push" or clock_min < float(c["t1"]):
		return []
	var d: Vector3 = (c["spot"] as Vector3) - (ROUNDS[str(c["place"])] as Vector3)
	var hold_ := 0.0 if d.z > 0.0 else PI
	var at0 := fposmod((atan2(d.z, d.x) - hold_) / TAU, 1.0) * ROUND_MIN      # (when a hold is at one's spot)
	var from := at0 + ROUND_MIN * ceilf((float(c["t1"]) + 0.2 - at0) / ROUND_MIN)
	var n := floorf((float(c["task_end"]) - 0.5 - from) / ROUND_MIN)
	var t := clock_min - from
	return [TAU * t / ROUND_MIN, TAU * (n - t / ROUND_MIN)] if t >= 0.0 and t < n * ROUND_MIN else []


## where a person's task has them now. Nobody draws this: it is what the mover is asked for
func _want(c: Dictionary) -> Dictionary:
	if c.has("rides"):      # (the Sultan in his chair, and the four under it)
		var q: Dictionary = chair.call("want", c)
		if not q.is_empty():
			return q
	var path: Array = c["path"]
	if clock_min < float(c["t1"]) and path.size() >= 2:
		var w := _on_way(c, maxf(0.0, clock_min - float(c["t0"])) * float(c["speed"]))
		return _makes_way(c, w)
	c["node"] = int(c.get("goal", c["node"]))
	var go := _round(c)
	if not go.is_empty():
		var o: Vector3 = ROUNDS[str(c["place"])]
		var d: Vector3 = (c["spot"] as Vector3) - o
		var a := atan2(d.z, d.x) + float(go[0])
		var r := lerpf(Vector2(d.x, d.z).length(), ROUND_R, smoothstep(0.0, 0.35, float(go[0])) * smoothstep(0.0, 0.35, float(go[1])))
		return {"at": Vector3(o.x + cos(a) * r, (c["spot"] as Vector3).y, o.z + sin(a) * r), "yaw": -a, "moving": false, "hid": false}
	return _makes_way(c, {"at": c["spot"], "yaw": float(c["spot_yaw"]), "moving": false, "hid": str(c["place"]) == TOWN or (str(c["place"]) == "bed" and bool(((c["bed"] as Dictionary).get("o", {}) as Dictionary).get("shut", false)))})


## he comes by: one goes to the side for it, turned to him
func _makes_way(c: Dictionary, w: Dictionary) -> Dictionary:
	if chair == null or str(c["kind"]) != "at" and clock_min >= float(c["t1"]):
		return w
	var a: Vector3 = chair.call("aside", w["at"], float(c.get("hand", 0.0)), 1.36 + 0.6 * _h(int(c["i"]), 31))
	var was: Vector3 = c.get("side", Vector3.ZERO)
	c["hand"] = chair.get("hand")
	if a != Vector3.ZERO or was != Vector3.ZERO:
		var m := minf(clock_min - float(c.get("side_t", -INF)), 0.25)
		a = was.move_toward(a, 5.0 * m)      # (on their own feet)
		if m > 1e-5:
			if a.distance_to(was) > 0.3 * m:
				c["sidles"] = clock_min
				c["side_m"] = float(c.get("side_m", 0.0)) + a.distance_to(was)
			c["side"] = a
			c["side_t"] = clock_min
		w["at"] = (w["at"] as Vector3) + a
	if not bool(w["moving"]) and clock_min - float(c.get("bows", -INF)) < 0.6:
		var to: Vector3 = (c["bow_to"] as Vector3) - (w["at"] as Vector3)
		w["yaw"] = atan2(to.x, to.z)
	return w


## s metres along one's way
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
	c["seg"] = i
	c["seg_m"] = acc
	var ids: PackedInt64Array = c["ids"]
	if i < ids.size():
		c["node"] = int(ids[i])
	var a: Vector3 = path[i]
	var b: Vector3 = path[i + 1]
	var yw := float(c.get("ry", 0.0))
	if Vector2(b.x - a.x, b.z - a.z).length() > 0.05:
		yw = atan2(b.x - a.x, b.z - a.z)
	return {"at": a.lerp(b, clampf((s - acc) / maxf(a.distance_to(b), 1e-6), 0.0, 1.0)), "yaw": yw, "moving": clock_min - float(c.get("waits", -INF)) > 0.05, "hid": bool((c["path_in"] as Array)[mini(i, (c["path_in"] as Array).size() - 1)])}


## the mover's pass: everyone when `all`, else those near the eye. The one place a drawn position is written
func _pose_pass(all: bool) -> void:
	if all:
		_pose_acc = 0.0
		_near.clear()
	for c: Dictionary in (citizens if all else _near):
		var w := _want(c)
		var r: Dictionary = KMover.follow(c, w["at"], clock_min, float(c["speed"]), mover_book)
		c["ry"] = float(w["yaw"])
		c["hid"] = bool(w["hid"])
		c["on_foot"] = bool(w["moving"]) or float(r["short_m"]) > 0.05
		c["zone"] = str(zones[node_zone[int(c["node"])]])
		if all and eye.distance_squared_to(c["mv_at"]) < 2025.0:
			_near.append(c)
	if all:
		metrics["mover"] = KMover.report(mover_book)


## where a citizen is: {pos (x, z), pos3, yaw, moving, outdoor, drawn}
func citizen_pos(c: Dictionary) -> Dictionary:
	var q: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
	var moving := bool(c.get("on_foot", false))
	return {"pos": Vector2(q.x, q.z), "pos3": q, "yaw": float(c.get("ry", 0.0)), "moving": moving, "outdoor": open_room.has(str(rooms[node_room[int(c["node"])]])), "drawn": not bool(c.get("hid", false))}


## what is to be drawn of a person: {hid, at (the floor under the feet, or the seat's or the bed's top), yaw, how (a movement of cd_folk.gd), went (metres walked) or -1, kind, h}
func figure(c: Dictionary) -> Dictionary:
	if str(c["place"]) == TOWN:
		var o := on_the_steps(c)
		if not o.is_empty():
			return o
		if c.has("passer") or c.has("strolls"):
			return {"hid": true, "at": c["spot"], "yaw": 0.0, "how": "stand", "went": -1.0, "kind": "at", "h": 0.0}
	if c.has("rides"):
		var r: Dictionary = chair.call("figure", c)
		if not r.is_empty():
			return r
	var q: Vector3 = c["mv_at"] if c.get("mv_at") is Vector3 else c["spot"]
	if bool(c.get("on_foot", false)):
		return {"hid": bool(c.get("hid", false)), "at": q, "yaw": float(c["ry"]), "how": _gait(c), "went": (clock_min - float(c["t0"])) * float(c["speed"]), "kind": "way", "h": 0.0}
	var kind := str(c.get("kind", "at"))
	if clock_min < float(c["t1"]) or kind == "at" and clock_min - float(c.get("bows", -INF)) < 0.6:
		if clock_min - float(c.get("sidles", -INF)) < 0.12:
			return {"hid": bool(c.get("hid", false)), "at": q, "yaw": float(c["ry"]), "how": "walk", "went": float(c["side_m"]), "kind": "at", "h": 0.0}
		return {"hid": bool(c.get("hid", false)), "at": q, "yaw": float(c["ry"]), "how": "bow" if clock_min - float(c.get("bows", -INF)) < 0.6 else "stand", "went": -1.0, "kind": "at", "h": 0.0}
	var how := str(c["how"])
	if how.contains("|"):
		var L := how.split("|")
		if str(c["place"]) == "feast.dance":      # (all of them the same step)
			how = L[int(clock_min / 5.0) % L.size()]
		else:
			how = L[int(_h(int(c["i"]), int(clock_min / (5.0 + 5.0 * _h(int(c["i"]), 19))), 20) * L.size()) % L.size()]
	if how == "push":
		var go := _round(c)
		if not go.is_empty():
			return {"hid": bool(c.get("hid", false)), "at": q, "yaw": float(c["ry"]), "how": how, "went": float(go[0]) * ROUND_R, "kind": "at", "h": 0.0}
		how = "wait"
	if kind == "wheel" and chair != null and not bool(chair.call("hoist_moves")):      # (they stand in it, and wait)
		how = "wait"
	return {"hid": bool(c.get("hid", false)), "at": c["seat"] if kind != "at" else q, "yaw": float(c["spot_yaw"]), "how": how, "went": -1.0, "kind": kind, "h": float(c.get("top", 0.0))}


func _gait(c: Dictionary) -> String:
	if str(c["act"]) == "DELIVER" and not (c["job"] as Dictionary).is_empty():
		var g := str((c["job"] as Dictionary)["g"])
		return "tray" if g == "dish" else "basket" if g in ["greens", "tea"] else "sack"
	if str(c["line"]) in ["sultan", "valide", "abbot", "vizier"]:
		return "pace"
	if str(c["act"]) == "WORK" and str(c.get("place", "")).get_slice(".", 1) in ["serve", "line"]:      # (nobody goes along a table empty-handed: full on the way out, and on the way back the plates)
		return "tray"
	return "stroll" if str(c["act"]) in ["FREE", "REST"] else "walk"


# ---------------------------------------------------------------------------------------------------- who is near what (doors, the visitor)
func _make_grid() -> void:
	_grid.clear()
	for c: Dictionary in citizens:
		if bool(c.get("hid", false)) or not (c.get("mv_at") is Vector3):
			continue
		var q: Vector3 = c["mv_at"]
		(_grid.get_or_add(Vector2i(int(floorf(q.x / 3.0)), int(floorf(q.z / 3.0))), []) as Array).append(q)


## where those are who stand or go in a part of the citadel (its axes)
func within(b: AABB) -> PackedVector3Array:
	var out := PackedVector3Array()
	for c: Dictionary in citizens:
		if not bool(c.get("hid", false)) and c.get("mv_at") is Vector3 and b.has_point(c["mv_at"]):
			out.append(c["mv_at"])
	return out


## somebody stands or goes within half a width hw of a door's middle and dz of its leaf (t: the door's own frame)
func someone_near(t: Transform3D, hw: float, dz: float) -> bool:
	var r := maxf(hw, dz)
	var o := t.origin
	var inv := t.affine_inverse()
	for x in range(int(floorf((o.x - r) / 3.0)), int(floorf((o.x + r) / 3.0)) + 1):
		for z in range(int(floorf((o.z - r) / 3.0)), int(floorf((o.z + r) / 3.0)) + 1):
			for q: Vector3 in _grid.get(Vector2i(x, z), []):
				var l := inv * q
				if absf(l.x) < hw and absf(l.z) < dz and l.y > -0.7 and l.y < 1.2:
					return true
	return false


## the platform between his rooms and the ground: how high it is, 1 above, and how far the gate above is open, and the one below
func hoist() -> Vector3:
	return chair.call("hoist") if chair != null else Vector3(1.0, 0.0, 0.0)


## the chair, wherever it is (cd_sim_chair.gd state): {} if there is none
func chair_now() -> Dictionary:
	return chair.call("state") if chair != null else {}


## two people standing still in the open within r of each other
func stacked_pairs(r: float = 0.6) -> int:
	var L: Array = []
	for c: Dictionary in citizens:
		var cp := citizen_pos(c)
		if bool(cp["outdoor"]) and bool(cp["drawn"]) and not bool(cp["moving"]) and clock_min >= float(c["t1"]):
			L.append([cp["pos3"], c])
	var n := 0
	var eg: Dictionary = metrics.get_or_add("stacked_eg", {})
	for i in L.size():
		for j in range(i + 1, L.size()):
			if (L[i][0] as Vector3).distance_to(L[j][0]) < r:
				n += 1
				if eg.size() < 30:
					eg["%s (%s %s) and %s (%s %s)" % [L[i][1]["id"], L[i][1]["act"], L[i][1]["place"], L[j][1]["id"], L[j][1]["act"], L[j][1]["place"]]] = true
	return n


## every spot has one person, and that one knows it
func seat_report() -> Dictionary:
	var out: Array = []
	var sat := 0
	for c: Dictionary in citizens:
		if c.has("stand"):
			sat += 1
			var p: Dictionary = places[str(c["stand"][0])]
			if str((p["taken"] as Dictionary).get(int(c["stand"][1]), "")) != str(c["id"]):
				out.append("%s thinks it has %s %d" % [c["id"], c["stand"][0], int(c["stand"][1])])
	for id: String in place_ids:
		for j: int in (places[id]["taken"] as Dictionary):
			var c: Dictionary = _by_id.get(str(places[id]["taken"][j]), {})
			if c.is_empty() or not c.has("stand") or str(c["stand"][0]) != id or int(c["stand"][1]) != j:
				out.append("%s %d is kept for %s, who is elsewhere" % [id, j, places[id]["taken"][j]])
	return {"audit": out, "sat": sat, "wrong": []}


func off_bed_sleepers() -> int:
	var n := 0
	for c: Dictionary in citizens:
		if str(c["act"]) != "SLEEP" or clock_min < float(c["t1"]) or str(c["place"]) == TOWN:
			continue
		var b: Dictionary = c["bed"]      # (what is drawn in the bed lies on it; the mover's point is the floor one gets in from, and an upper bunk is two metres over that)
		var at: Vector3 = citizen_pos(c)["pos3"]
		if b.is_empty() or str(b["by"]) != str(c["id"]) or (figure(c)["at"] as Vector3).distance_to(Vector3(b["p"][0], b["p"][1], b["p"][2])) > 0.3 or Vector2(at.x - float(b["p"][0]), at.z - float(b["p"][2])).length() > 1.2:
			n += 1
	return n


# ================================================================================================================ who one can buy from
func shop_record(_id: String = "") -> Dictionary:
	var each := maxi(1, int(round(float(SimPlan.PRICE["tea"]) * MARKUP * KMoney.MINOR)))
	var keep_ledger: Variant = _shop.get("ledger", null)
	var keep_open: Variant = _shop.get("open", null)
	_shop = {"id": "tea", "name": "the tea counter", "keeper": "the clerk", "till": TILL, "currency": CURRENCY, "stock": stores["tea"]["stock"], "prices": {"tea": each}, "buys": {"tea": maxi(1, int(each * 0.6))}, "room": {"tea": floorf(room_for("tea", "tea"))}, "items": {"tea": "citadel_brick" if KItems.has_item("citadel_brick") else "cd_tea"}}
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


## coins that lay about in the house were the Treasury's
func coins_found(n: int) -> bool:
	return int(kmoney.call("pay", TREASURY, "player", n * KMoney.MINOR, "coins picked up in the house")) > 0


func book_player_trade(kind: String, good: String, n: Variant) -> void:
	if kind == "buy":
		_book("exported", good, float(n))
	elif kind == "sell":
		_book("imported", good, float(n))
	metrics["player_trades"] = int(metrics["player_trades"]) + 1


# ================================================================================================================ telling
func find_actors_by_name(q: String) -> Array:
	return KSimNames.find_by_name(citizens, q)


func hud_line() -> String:
	var hap := 0.0
	var at := 0
	for c: Dictionary in citizens:
		hap += float(needs.call("happiness", c, clock_min))
		if str(c["act"]) in ["WORK", "DUTY"] and clock_min >= float(c["t1"]):
			at += 1
	return "%d of the household, %d at their posts, %.0f%% of their time on foot, %d meals, %d hungry; content %.0f" % [citizens.size(), at, 100.0 * float(metrics["walk_min"]) / maxf(1.0, float(metrics["person_min"])), int(metrics["meals"]), int(metrics["hungry"]),
		hap / maxf(1.0, float(citizens.size()))]
