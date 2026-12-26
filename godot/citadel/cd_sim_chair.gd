extends RefCounted
## HE IS CARRIED (2026-12-26). The Sultan does not walk from one part of his house to another. Four men carry him in an open chair on two poles, each pole on the outer shoulder of
## one man before and one behind; and between his rooms and the ground a platform goes down with all five of them (the great wheel under the house, cd_z_under.gd, lets it down).
## Where the chair can be set down, and for which of his places, is the book's (cd_sim_plan.gd CHAIR). By what ways it comes there was found by a body as broad as they are
## (tools/chair_ways.gd -> data/chair.json). Where there is no way for it, he walks.
##
## A RIDE is laid out when it begins. He goes to the chair on foot and sits down in it; the four come from wherever they wait for him; they kneel, take it up, turn it about, walk,
## stand on the platform, walk, set it down; he gets out, and goes on foot from there. All of it is a function of the clock: where the chair is (`state`), where each of the five is
## (`want`, for the mover) and what they are seen to do (`figure`). The rest of the book knows only that he is busy (act RIDE), and so are they.
##
## Whoever is on their way where he comes by goes to the side, stands still and bows (`aside`, `courtesy`): he has never seen anybody in this house walk towards him.
##
## Used by cd_sim_layer.gd only; drawn by cd_people.gd.

const SimPlan := preload("res://citadel/cd_sim_plan.gd")
const KMover := preload("res://krator/kmover.gd")
const FILE := "res://citadel/data/chair.json"
const PACE := 3.43                        # metres a game minute: four fifths of a walk
const RAMP := 0.30                        # minutes to come up to it, and to stop
const HALF := 1.05                        # from the chair's middle to either pair
const SIDE := 0.48                        # and from its long axis to a bearer's own: the pole lies on his outer shoulder (tools/make_folk.py POLE)
const WAIT := Vector3(1.15, 0.0, 1.35)    # where a man of the front pair stands till he has sat down
const END := 1.78                         # before the poles' ends: where he stands when he turns round to sit down, and where one goes past
const BOX := Vector2(0.95, 1.62)          # nobody walks through this much of it
const SEAT := Vector3(0.0, 0.48, -0.10)
const TURN := 0.52                        # minutes a radian
const T_SIT := 0.75
const T_IN := 0.65
const T_UP := 0.45
const T_HOIST := 8.6
const PATIENCE := 3.0                     # so long they wait for whoever stands in their way

var sim: Node = null
var D := {}
var dock := "home"                        # where it stands, or was last
var at := Vector3.ZERO
var yaw := 0.0
var sitting := false                      # he sits in it where it stands
var ride := {}
var rides := 0                            # how many there have been, and how many metres
var metres := 0.0
var ago := 0.0                            # the next ride began so long before now (a clock that was set)
var _rails := {}
var _dock := {}                           # zone -> where it is set down for it
var _st := {}
var _st_t := -INF


func setup(p_sim: Node) -> bool:
	sim = p_sim
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(FILE)) if FileAccess.file_exists(FILE) else null
	if not (j is Dictionary):
		return false
	D = j
	for id: String in SimPlan.CHAIR:
		for q: String in SimPlan.CHAIR[id]["from"]:
			if q != "bed":
				_dock[q.get_slice(".", 0)] = id
	stand("home")
	return true


# ================================================================================================================ where it stands
## which of its places is the one for a node of the household's ways ("" : it does not come there)
func dock_of(node: int) -> String:
	for id: String in _bys:
		if int(_bys[id]) == node:
			return id
	return str(_dock.get(str(sim.zones[sim.node_zone[node]]), ""))


func stand(id: String) -> void:
	if not SimPlan.CHAIR.has(id):
		id = "home"
	dock = id
	ride = {}
	sitting = false
	at = _v(D["at"][id])
	yaw = _came(id)
	_st_t = -INF


## which way it looks where it was set down, coming from his rooms (or into them)
func _came(id: String) -> float:
	if (SimPlan.CHAIR[id] as Dictionary).has("sits"):
		return deg_to_rad(float(SimPlan.CHAIR[id]["sits"]))
	var l := _rail("home>@up", true) if id == "home" else _rail("@down>" + id, false)
	return _heading(l, float(l["long"])) if not l.is_empty() else 0.0


## it is on its legs
func _stands() -> bool:
	return ride.is_empty() or bool(ride["new"]) or bool(ride["off"]) or _ready() > float(sim.clock_min)


func own(l: Vector3) -> Vector3:
	return at + l.rotated(Vector3.UP, yaw)


static func _v(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


# ================================================================================================================ rails
## a way out of chair.json as a rail, or the same way back: {p, acc, long, nd}
func _rail(name: String, back: bool) -> Dictionary:
	var key := name + ("<" if back else "")
	if _rails.has(key):
		return _rails[key]
	if not (D["ways"] as Dictionary).has(name):
		return {}
	var L: Array = (D["ways"][name] as Array).duplicate()
	if back:
		L.reverse()
	var p := PackedVector3Array()
	var acc := PackedFloat32Array()
	var s := 0.0
	for q: Array in L:
		var v := _v(q)
		s += v.distance_to(p[p.size() - 1]) if not p.is_empty() else 0.0
		p.append(v)
		acc.append(s)
	_rails[key] = {"p": p, "acc": acc, "long": s, "nd": PackedInt32Array()}
	return _rails[key]


## s metres along it; before its beginning and behind its end it goes straight on
static func _on(l: Dictionary, s: float) -> Vector3:
	var p: PackedVector3Array = l["p"]
	var n := p.size()
	if s <= 0.0:
		var d := p[0] - p[1]
		return p[0] - Vector3(d.x, 0, d.z).normalized() * s
	if s >= float(l["long"]):
		var d := p[n - 1] - p[n - 2]
		return p[n - 1] + Vector3(d.x, 0, d.z).normalized() * (s - float(l["long"]))
	var acc: PackedFloat32Array = l["acc"]
	var i := clampi(acc.bsearch(s), 1, n - 1)
	return p[i - 1].lerp(p[i], clampf((s - acc[i - 1]) / maxf(acc[i] - acc[i - 1], 1e-5), 0.0, 1.0))


static func _heading(l: Dictionary, s: float) -> float:
	var d := _on(l, s + HALF) - _on(l, s - HALF)
	return atan2(d.x, d.z)


## the node of the household's ways nearest to it: its room, its zone
func _node(l: Dictionary, s: float) -> int:
	var nd: PackedInt32Array = l["nd"]
	if nd.is_empty():
		for j in int(float(l["long"]) / 2.0) + 2:
			nd.append(sim.star.get_closest_point(_on(l, minf(2.0 * j, float(l["long"])))))
		l["nd"] = nd
	return nd[clampi(roundi(s / 2.0), 0, nd.size() - 1)]


# ================================================================================================================ a ride
## what lies between two of its places, one thing after another; [] : there is no way
func legs(from: String, to: String, y: float) -> Array:
	var L: Array = []
	if from == "home":
		L = [_rail("home>@up", false), "down", _rail("@down>" + to, false)]
	elif to == "home":
		L = [_rail("@down>" + from, true), "up", _rail("home>@up", true)]
	else:
		var l := _rail("%s>%s" % [from, to], false)
		L = [l if not l.is_empty() else _rail("%s>%s" % [to, from], true)]
	var out: Array = []
	for q: Variant in L:
		if q is String:
			out.append({"k": "hoist", "down": q == "down", "a": y, "b": y + PI, "m": T_HOIST})
			y += PI
			continue
		var l: Dictionary = q
		if l.is_empty():
			return []
		var s := 0.0
		if out.is_empty() and (SimPlan.CHAIR[from] as Dictionary).has("back"):      # (no room to turn it: they go out backwards)
			s = float(SimPlan.CHAIR[from]["back"])
			out.append({"k": "go", "l": l, "a": 0.0, "b": s, "back": true, "v": PACE * 0.7, "m": s / (PACE * 0.7) + RAMP})
			y = _heading(l, s) + PI
		var t := angle_difference(y, _heading(l, s))
		if absf(t) > 0.02:
			out.append({"k": "turn", "a": y, "b": y + t, "p": _on(l, s), "l": l, "s": s, "m": maxf(0.15, absf(t) * TURN)})
		out.append({"k": "go", "l": l, "a": s, "b": float(l["long"]), "back": false, "v": PACE, "m": (float(l["long"]) - s) / PACE + RAMP})
		y = _heading(l, float(l["long"]))
	if (SimPlan.CHAIR[to] as Dictionary).has("sits"):
		var l: Dictionary = L[L.size() - 1]
		var t := angle_difference(y, deg_to_rad(float(SimPlan.CHAIR[to]["sits"])))
		out.append({"k": "turn", "a": y, "b": y + t, "p": _on(l, float(l["long"])), "l": l, "s": float(l["long"]), "m": maxf(0.15, absf(t) * TURN)})
	return out


## how long he is on his way from one node to another if he is carried; -1: he is not
func minutes(c: Dictionary, a: int, b: int) -> float:
	var da := dock_of(a)
	var db := dock_of(b)
	if da == "" or db == "" or da == db:
		return -1.0
	var L := legs(da, db, _came(da))
	if L.is_empty():
		return -1.0
	var m := 0.0
	for q: Dictionary in L:
		m += float(q["m"])
	var v: float = c["speed"]
	var to_it: float = 0.0 if (SimPlan.CHAIR[da] as Dictionary).has("sits") else (sim.route_m(a, _by(da)) + 2.0) / v + T_SIT
	var from_it: float = 0.0 if (SimPlan.CHAIR[db] as Dictionary).has("sits") else (sim.route_m(_by(db), b) + 2.0) / v + T_SIT
	var men: int = _wait_node(da)      # (and they have to come from where they wait)
	return maxf(to_it, (sim.route_m(men, _by(da)) + 3.0) / v if men >= 0 else 0.0) + T_IN + T_UP + m + T_UP + T_IN + from_it + 1.5


var _bys := {}
func _by(id: String) -> int:
	if not _bys.has(id):
		_bys[id] = sim.star.get_closest_point(_v(D["at"][id]) + Vector3(0, 0, END).rotated(Vector3.UP, _came(id)))
	return _bys[id]


func _wait_node(id: String) -> int:
	for q: String in SimPlan.WAITS:
		if q != "" and sim.places.has(SimPlan.WAITS[q]):
			for p: String in SimPlan.CHAIR[id]["from"]:
				if q.begins_with(p.trim_suffix(".")):
					return int(sim.places[SimPlan.WAITS[q]]["node"])
	return int(sim.places[SimPlan.WAITS[""]]["node"]) if id == "home" else -1


## he has to be elsewhere (a line of his book, begun): if that is where the chair goes, it is sent for. false: he walks
func fetch(c: Dictionary, to: int) -> bool:
	var id := dock_of(to)
	if not ride.is_empty() or id == "" or id == dock or dock_of(int(c["node"])) != dock or sim.bearers.size() < 4:
		return false
	var L := legs(dock, id, yaw)
	if L.is_empty():
		return false
	var began: float = sim.clock_min - ago
	ride = {"from": dock, "to": id, "legs": L, "goal": to, "slip": 0.0, "pause": -INF, "still": 0.0, "new": true, "off": false, "t": began}
	rides += 1
	for q: Dictionary in L:
		if q["k"] == "go":
			metres += absf(float(q["b"]) - float(q["a"]))
	if sitting:
		sim._release(c)
		c["t0"] = began
		c["t1"] = began - T_SIT
		c["act"] = "RIDE"
		c["place"] = "chair"
		sitting = false
	else:
		sim._go(c, "chair", "RIDE", {"at": own(Vector3(0, 0, END)), "yaw": yaw, "node": _by(dock), "how": "stand", "h": 0.0, "kind": "at"}, ago)
	c["rides"] = 4
	c["task_end"] = INF
	c["goal"] = to
	for b: Dictionary in sim.bearers:
		if ago <= 0.0:
			_call(b)
	ride["new"] = false
	_wheel()
	_st_t = -INF
	return true


## one of the four is wanted: he gets up from wherever he waits (or from his bowl) and goes to his place at the chair
func _call(b: Dictionary) -> void:
	var j := int(b["k"]) % 4
	if str(b["act"]) in ["EAT", "PACK"] and not bool(b["fed"]) and sim.clock_min >= float(b["t1"]):
		sim._finish(b)
	var w := _waits(j)
	sim._go(b, "chair", "WORK", {"at": own(w), "yaw": yaw, "node": sim.star.get_closest_point(own(w)), "how": "wait", "h": 0.0, "kind": "at"}, 0.0)
	b["rides"] = j
	b["task_end"] = INF
	b["goal"] = int(ride["goal"])


## the clock was set, and a ride had begun: the four are at it
func seize(why: String) -> void:
	if ride.is_empty():
		return
	for b: Dictionary in sim.bearers:
		sim._release(b)
		var j := int(b["k"]) % 4
		b["rides"] = j
		b["act"] = "WORK"
		b["place"] = "chair"
		b["spot"] = own(_waits(j))
		b["spot_yaw"] = yaw
		b["kind"] = "at"
		b["how"] = "wait"
		b["path"] = [b["spot"], b["spot"]]
		b["path_in"] = [false]
		b["path_m"] = 0.0
		b["t0"] = float(ride["t"])
		b["t1"] = float(ride["t"])
		b["task_end"] = INF
		b["goal"] = int(ride["goal"])
		b.erase("mv_at")
		KMover.warp(b, why)


## whoever works at the great wheel and is not far goes into it: it is about to be needed
func _wheel() -> void:
	var due := -1.0
	var t := float(ride["t"]) + 4.0
	for q: Dictionary in ride["legs"]:
		t += float(q["m"])
		if q["k"] == "hoist":
			due = t
	if due < sim.clock_min:
		return
	for k in 2:
		var c: Dictionary = sim.who_is("winder", k)
		if c.is_empty() or int(c["wk"]) < 0 or str(((c["week"] as Array)[int(c["wk"])] as Array)[1]) != "WORK":
			continue
		if str(c["place"]) != "under.winch.wheel":
			var s: Dictionary = sim._pick(c, "under.winch.wheel", "WORK")
			if s.is_empty():
				continue
			sim._go(c, "under.winch.wheel", "WORK", s, 0.0)
		c["task_end"] = maxf(float(c["task_end"]) if str(c["place"]) == "under.winch.wheel" else 0.0, due + 1.0)


## he goes somewhere on foot after all
func leave(c: Dictionary) -> void:
	sitting = false
	c.erase("rides")
	_st_t = -INF


# ================================================================================================================ the clock
## when the last of them is there and he sits
func _ready() -> float:
	if ride.has("ready"):
		return ride["ready"]
	var t: float = float(sim.lord["t1"]) + T_SIT
	for b: Dictionary in sim.bearers:
		if b.has("rides"):
			t = maxf(t, float(b["t1"]))
	if t <= float(sim.clock_min) and not bool(ride["new"]):
		ride["ready"] = t
	return t


## once a slice, before anybody's time is up
func tick(dtm: float) -> void:
	if ride.is_empty():
		return
	var q := _phase(sim.clock_min)
	if q[0] == "go" and _held(dtm):
		ride["slip"] = float(ride["slip"]) + dtm
		_st_t = -INF
		return
	if q[0] in ["rise", "over"] and not bool(ride["off"]):      # the four are done
		var st := state()
		at = st["at"]
		yaw = st["yaw"]
		ride["off"] = true
		for b: Dictionary in sim.bearers:
			b.erase("rides")
			var p: Vector3 = b["mv_at"] if b.get("mv_at") is Vector3 else b["spot"]
			b["node"] = sim.star.get_closest_point(p)
			b["goal"] = b["node"]
			b["spot"] = p
			b["task_end"] = sim.clock_min
	if q[0] == "over":
		_arrive()
	elif q[0] == "go":
		_courtesy(dtm)


## somebody has spoken to one of them, or stands in the way: they stand still with it
func _held(dtm: float) -> bool:
	if sim.clock_min <= float(ride["pause"]):
		return true
	if sim.viewer == Vector3.INF:
		return false
	var st := state()
	var l: Vector3 = (sim.viewer - (st["at"] as Vector3)).rotated(Vector3.UP, -float(st["yaw"]))
	if st["moves"] and absf(l.x) < 0.95 and l.z > 1.2 and l.z < 2.6 and absf(l.y) < 1.7 and float(ride["still"]) < PATIENCE:
		ride["still"] = float(ride["still"]) + dtm
		return true
	if l.length() > 4.0:
		ride["still"] = maxf(0.0, float(ride["still"]) - 0.2 * dtm)
	return false


func pause(m: float) -> void:
	if not ride.is_empty() and _phase(sim.clock_min)[0] == "go":
		ride["pause"] = sim.clock_min + m


## they have set it down and stepped aside; he has got up. From here he goes on foot, or he keeps his seat
func _arrive() -> void:
	var st := state()
	var c: Dictionary = sim.lord
	at = st["at"]
	yaw = st["yaw"]
	dock = str(ride["to"])
	ride = {}
	_st_t = -INF
	c.erase("rides")
	c["node"] = _by(dock)
	c["goal"] = c["node"]
	c["spot"] = own(Vector3(0, 0, END))
	c["spot_yaw"] = yaw
	c["act"] = "FREE"
	c["place"] = ""
	c["how"] = "stand"
	c["kind"] = "at"
	c["t1"] = sim.clock_min
	sim._next(c)
	settle(c)


## he stays in it where it is set down: his place there is the chair
func settle(c: Dictionary) -> void:
	if not ride.is_empty():
		return
	sitting = (SimPlan.CHAIR[dock] as Dictionary).has("sits") and str(c["act"]) == "DUTY" and dock_of(int(c.get("goal", c["node"]))) == dock
	if not sitting:
		return
	c["rides"] = 4
	c["node"] = int(c["goal"])
	c["t1"] = sim.clock_min
	c["path"] = [at, at]
	c["path_in"] = [false]
	c["path_m"] = 0.0


## [what they are at, how long already, of how long(, the leg, where in it)]
func _phase(t: float) -> Array:
	var q := t - _ready() - float(ride["slip"])
	if q < 0.0:
		return ["gather", q, 0.0]
	if q < T_IN:
		return ["in", q, T_IN]
	q -= T_IN
	if q < T_UP:
		return ["up", q, T_UP]
	q -= T_UP
	for l: Dictionary in ride["legs"]:
		if q < float(l["m"]):
			return ["go", q, l["m"], l]
		q -= float(l["m"])
	if q < T_UP:
		return ["down", q, T_UP]
	q -= T_UP
	if q < T_IN:
		return ["out", q, T_IN]
	q -= T_IN
	if q < T_SIT and not (SimPlan.CHAIR[ride["to"]] as Dictionary).has("sits"):
		return ["rise", q, T_SIT]
	return ["over", 0.0, 0.0]


## metres along a leg after q minutes of it: it comes up to its pace and stops from it
static func _run(l: Dictionary, q: float) -> float:
	var d := absf(float(l["b"]) - float(l["a"]))
	var v: float = l["v"]
	var m: float = l["m"]
	if d < v * RAMP:
		return d * smoothstep(0.0, m, q)
	if q < RAMP:
		return v * q * q / (2.0 * RAMP)
	if q > m - RAMP:
		return d - v * (m - q) * (m - q) / (2.0 * RAMP)
	return v * (q - RAMP * 0.5)


## THE CHAIR NOW: {at: its middle on the floor, yaw, front, back: the middles of the two pairs, up: 0 on its legs .. 1 on their shoulders, went: metres they have gone, moves, lift: it is on
## the platform and there is no floor to look for, node, phase, u}
func state() -> Dictionary:
	var t: float = sim.clock_min
	if t == _st_t:
		return _st
	_st_t = t
	var o := {"at": at, "yaw": yaw, "up": 0.0, "went": 0.0, "moves": false, "lift": false, "node": _by(dock), "phase": "", "u": 0.0}
	if not ride.is_empty():
		var p := _phase(t)
		o["phase"] = p[0]
		o["u"] = clampf(float(p[1]) / maxf(float(p[2]), 1e-5), 0.0, 1.0)
		match str(p[0]):
			"gather", "in":
				pass
			"up":
				o["up"] = smoothstep(0.0, 1.0, float(o["u"]))
			"go":
				_leg(o, p[3], float(p[1]))
			_:
				var L: Array = ride["legs"]
				_leg(o, L[L.size() - 1], float(L[L.size() - 1]["m"]))
				o["moves"] = false
				o["up"] = 1.0 - smoothstep(0.0, 1.0, float(o["u"])) if p[0] == "down" else 0.0
				if p[0] == "over":
					o["phase"] = "rise"
					o["u"] = 1.0
	if not o.has("front"):
		var f := Vector3(0, 0, HALF).rotated(Vector3.UP, float(o["yaw"]))
		o["front"] = (o["at"] as Vector3) + f
		o["back"] = (o["at"] as Vector3) - f
	_st = o
	return o


func _leg(o: Dictionary, l: Dictionary, q: float) -> void:
	o["up"] = 1.0
	var went := 0.0
	for k: Dictionary in ride["legs"]:      # (whole legs before this one)
		if is_same(k, l):
			break
		went += absf(float(k["b"]) - float(k["a"])) * (1.0 if k["k"] == "go" else HALF)
	match str(l["k"]):
		"go":
			var d := _run(l, q)
			var s: float = float(l["a"]) + d
			var a := _on(l["l"], s + HALF)
			var b := _on(l["l"], s - HALF)
			o["front"] = b if l["back"] else a
			o["back"] = a if l["back"] else b
			o["at"] = (a + b) * 0.5
			o["yaw"] = _heading(l["l"], s) + (PI if l["back"] else 0.0)
			o["went"] = went + (-d if l["back"] else d)
			o["moves"] = q < float(l["m"])
			o["node"] = _node(l["l"], s)
			var end: float = l["l"]["long"]
			o["lift"] = s < 1.7 and _plat(_on(l["l"], 0.0)) or s > end - 1.7 and _plat(_on(l["l"], end))
		"turn":
			var u := smoothstep(0.0, float(l["m"]), q)
			o["at"] = l["p"]
			o["yaw"] = lerpf(float(l["a"]), float(l["b"]), u)
			o["went"] = went + absf(float(l["b"]) - float(l["a"])) * u * HALF
			o["moves"] = q < float(l["m"]) and absf(float(l["b"]) - float(l["a"])) > 0.1
			o["node"] = _node(l["l"], float(l["s"]))
		"hoist":
			var h := _height(l, q)
			o["at"] = Vector3(D["hoist"][0], lerpf(_foot(), _head(), h), D["hoist"][1])
			# (it is turned about where there is room for the poles: under the lower room's ceiling, over its floor)
			var u := 1.0 - smoothstep(0.05, 0.55, h) if l["down"] else smoothstep(0.05, 0.55, h)
			o["yaw"] = lerpf(float(l["a"]), float(l["b"]), u)
			o["went"] = went + PI * HALF * u
			o["moves"] = h > 0.05 and h < 0.55
			o["lift"] = true
			var r := _rail("home>@up", true)
			var g := _rail("@down>throne", false)
			o["node"] = _node(r, 0.0) if h > 0.5 or g.is_empty() else _node(g, 0.0)


func _foot() -> float:
	return _on(_rail("@down>throne", false), 0.0).y


func _head() -> float:
	return _on(_rail("home>@up", true), 0.0).y


func _plat(p: Vector3) -> bool:
	return Vector2(p.x - float(D["hoist"][0]), p.z - float(D["hoist"][1])).length() < 0.4


static func _height(l: Dictionary, q: float) -> float:
	var u := smoothstep(0.35, float(l["m"]) - 0.35, q)
	return 1.0 - u if l["down"] else u


## THE HOIST (the host asks; the wheels, the chains, the stone and the gates of three zones go by it): how high the platform is, 0 below .. 1 above; how far the gate above is open; and below
func hoist() -> Vector3:
	if ride.is_empty():
		return Vector3(1.0 if dock == "home" else 0.0, 0.0, 0.0)
	var t: float = sim.clock_min - _ready() - float(ride["slip"]) - T_IN - T_UP
	var h := -1.0
	var gate := [0.0, 0.0]
	for l: Dictionary in ride["legs"]:
		var m := float(l["m"])
		if l["k"] == "hoist":
			var g := smoothstep(-1.45, -1.08, t) * (1.0 - smoothstep(0.0, 0.3, t))
			var e := smoothstep(m - 0.34, m - 0.02, t) * (1.0 - smoothstep(m + 1.05, m + 1.4, t))
			gate = [g, e] if l["down"] else [e, g]
			h = _height(l, clampf(t, 0.0, m))
		t -= m
	if h < 0.0:
		h = 1.0 if dock == "home" else 0.0
	return Vector3(h, gate[0], gate[1])


## the platform is on its way: the men in the great wheel walk
func hoist_moves() -> bool:
	if ride.is_empty():
		return false
	var h := hoist().x
	return h > 0.001 and h < 0.999


# ================================================================================================================ the five of them
static func _waits(j: int) -> Vector3:
	var s := 1.0 if j % 2 == 0 else -1.0
	return Vector3(WAIT.x * s, 0.0, WAIT.z) if j < 2 else Vector3(SIDE * s, 0.0, -END)


static func _slot(j: int) -> Vector3:
	return Vector3(SIDE * (1.0 if j % 2 == 0 else -1.0), 0.0, HALF if j < 2 else -HALF)


## from where he waits to his place between the poles, u 0..1; he looks the way the chair does
static func _step_in(j: int, u: float) -> Vector3:
	var a := _waits(j)
	var c := _slot(j)
	if j >= 2:
		return a.lerp(c, u)
	var b := Vector3(c.x, 0.0, END)
	var d := a.distance_to(b)
	var e := b.distance_to(c)
	var s := u * (d + e)
	return a.lerp(b, s / d) if s < d else b.lerp(c, (s - d) / e)


## where one of them is; {} while he is still on his way to it on foot
func want(c: Dictionary) -> Dictionary:
	if ride.is_empty() and not sitting or sim.clock_min < float(c["t1"]):
		return {}
	var st := state()
	var j := int(c["rides"])
	c["node"] = st["node"]
	var p := Vector3.ZERO
	var on: bool = st["moves"]
	if j == 4:
		p = _his(st)
		on = on or str(st["phase"]) == "rise" or not sitting and sim.clock_min < float(c["t1"]) + T_SIT
	else:
		var side := Vector3(SIDE * (1.0 if j % 2 == 0 else -1.0), 0.0, 0.0).rotated(Vector3.UP, float(st["yaw"]))
		match str(st["phase"]):
			"gather":
				p = _of(st, _waits(j))
			"in":
				p = _of(st, _step_in(j, minf(1.0, float(st["u"]) * 1.4)))
				on = float(st["u"]) < 0.71
			"out":
				p = _of(st, _step_in(j, 1.0 - maxf(0.0, float(st["u"]) * 1.4 - 0.4)))
				on = float(st["u"]) > 0.29
			"rise":
				p = _of(st, _waits(j))
			_:
				p = (st["front"] if j < 2 else st["back"]) + side
	return {"at": p, "yaw": float(st["yaw"]), "moving": on, "hid": false}


static func _of(st: Dictionary, l: Vector3) -> Vector3:
	return (st["at"] as Vector3) + l.rotated(Vector3.UP, float(st["yaw"]))


## he goes up to it from before, turns round, and lets himself down; and the same the other way
func _his(st: Dictionary) -> Vector3:
	var u := _seated(st)
	return _of(st, Vector3(0, 0, lerpf(END, SEAT.z, minf(1.0, u / 0.72))))


## 0: he stands before it. 1: he sits
func _seated(st: Dictionary) -> float:
	if sitting:
		return 1.0
	if str(st["phase"]) == "rise":
		return 1.0 - float(st["u"])
	return clampf((sim.clock_min - float(sim.lord["t1"])) / T_SIT, 0.0, 1.0)


## what one of them is seen to do; {} while he is on his way on foot. `kind`: "carry": under the pole or beside it, on his feet where he is told, no floor to be looked for if `lift`;
## "ride": in the chair
func figure(c: Dictionary) -> Dictionary:
	if ride.is_empty() and not sitting or sim.clock_min < float(c["t1"]):
		return {}
	var st := state()
	var w := want(c)
	var j := int(c["rides"])
	var o := {"hid": false, "at": w["at"], "yaw": st["yaw"], "went": -1.0, "kind": "carry", "h": 0.0, "lift": st["lift"], "blend": 0.35}
	if j == 4:
		var u := _seated(st)
		if u >= 0.72:
			o["kind"] = "ride"
			o["how"] = "sit"
			o["h"] = SEAT.y
		else:
			o["how"] = "pace"
			o["went"] = 4.0 - u / 0.72 * (END - SEAT.z)
		return o
	var left := j % 2 == 0      # (the pole is on the outer shoulder)
	match str(st["phase"]):
		"gather", "rise":
			o["how"] = "wait"
		"in", "out":
			var going: bool = w["moving"]
			o["how"] = "walk" if going else "kneel2" if left else "kneel"
			if going:
				o["went"] = float(st["u"]) * 1.5
		"down":
			o["how"] = "kneel2" if left else "kneel"
			o["blend"] = 1.1
		_:
			o["how"] = ("litter2" if left else "litter") if st["moves"] else ("yoke2" if left else "yoke")
			if st["moves"]:
				o["went"] = 200.0 + float(st["went"])
			if str(st["phase"]) == "up":
				o["blend"] = 1.2
	return o


# ================================================================================================================ those he comes by
## whoever comes toward him or crosses his way stops where there is room beside the poles, and bows till he is past; and so does whoever stands at something close by
func _courtesy(dtm: float) -> void:
	var st := state()
	if not st["moves"] or st["lift"]:
		return
	var p: Vector3 = st["at"]
	var f := Vector3(sin(float(st["yaw"])), 0, cos(float(st["yaw"])))
	for c: Dictionary in sim.citizens:
		if c.has("rides") or not (c.get("mv_at") is Vector3) or bool(c["hid"]):
			continue
		var d: Vector3 = (c["mv_at"] as Vector3) - p
		if absf(d.y) > 1.6 or d.length_squared() > 36.0 or d.dot(f) < -0.6:
			continue
		if sim.clock_min >= float(c["t1"]):      # (who sits stays seated, and who has a spear stands as he stood)
			if str(c["kind"]) == "at" and str(c["place"]) != "bed" and not str(c["how"]).contains("spear") and d.length_squared() < (20.0 if sim.node_room[int(c["node"])] == sim.node_room[int(st["node"])] else 6.0):
				c["bows"] = sim.clock_min
				c["bow_to"] = p
			continue
		var y := float(c.get("ry", 0.0))
		if sim.clock_min - float(c.get("bows", -INF)) > 1.5 and Vector3(sin(y), 0, cos(y)).dot(f) > 0.5:
			continue      # (who goes the same way goes his way)
		sim.hold(c, dtm)
		c["bows"] = sim.clock_min
		c["bow_to"] = p


var hand := 0.0                           # to which side the last one asked about had to go
## how far somebody has to go to the side for it from where they are; `keep`: the side they have chosen already (1, -1; 0: none yet); `room`: how far from its middle they like to stand
func aside(q: Vector3, keep := 0.0, room := 1.36) -> Vector3:
	hand = 0.0
	if ride.is_empty():
		return Vector3.ZERO
	var st := state()
	var d := q - (st["at"] as Vector3)
	if absf(d.y) > 1.6 or d.x * d.x + d.z * d.z > 16.0 or not (str(st["phase"]) in ["go", "up", "down", "out"]):
		return Vector3.ZERO
	var l := d.rotated(Vector3.UP, -float(st["yaw"]))
	var need := room * (1.0 - smoothstep(1.9, 3.9, absf(l.z)))
	if absf(l.x) >= need:
		return Vector3.ZERO
	hand = keep if keep != 0.0 else 1.0 if l.x >= 0.0 else -1.0
	return Vector3(need * hand - l.x, 0, 0).rotated(Vector3.UP, float(st["yaw"]))


## a way that leads through the chair where it stands goes round its corners. inn: what the way's stretches are marked with
func round(path: Array, inn: Array) -> void:
	if not _stands():
		return
	var m := at
	var y := yaw
	var i := 0
	while i < path.size() - 1:
		var a: Vector3 = path[i]
		var b: Vector3 = path[i + 1]
		if absf(a.y - m.y) > 1.2 or Geometry3D.get_closest_point_to_segment(m, a, b).distance_squared_to(m) > 4.0:
			i += 1
			continue
		if i + 1 < path.size() - 1 and _inside(_mine(b, m, y)):      # (a node of the ways that it stands on)
			path.remove_at(i + 1)
			inn.remove_at(i + 1)
			continue
		var by := _round(_mine(a, m, y), _mine(b, m, y))
		for k in by.size():
			path.insert(i + 1 + k, m + Vector3(by[k].x, b.y - m.y, by[k].y).rotated(Vector3.UP, y))
			inn.insert(i + 1 + k, inn[i])
		i += 1 + by.size()


static func _mine(p: Vector3, m: Vector3, y: float) -> Vector2:
	var l := (p - m).rotated(Vector3.UP, -y)
	return Vector2(l.x, l.z)


static func _inside(p: Vector2) -> bool:
	return absf(p.x) < BOX.x and absf(p.y) < BOX.y


## through its box, or past it
static func _crosses(a: Vector2, b: Vector2) -> bool:
	var t0 := 0.0
	var t1 := 1.0
	for k in 2:
		var d := b[k] - a[k]
		var h := BOX[k] - 0.01
		if absf(d) < 1e-6:
			if absf(a[k]) >= h:
				return false
			continue
		var u := (-h - a[k]) / d
		var v := (h - a[k]) / d
		t0 = maxf(t0, minf(u, v))
		t1 = minf(t1, maxf(u, v))
	return t0 < t1 - 1e-4


## the corners one goes by from a to b, the shortest way
static func _round(a: Vector2, b: Vector2) -> Array:
	if not _crosses(a, b) or _inside(a):
		return []
	var C: Array = [Vector2(WAIT.x, END), Vector2(WAIT.x, -END), Vector2(-WAIT.x, -END), Vector2(-WAIT.x, END)]
	var best: Array = []
	var bd := INF
	for i in 4:
		for dir: int in [1, -1]:
			var l: Array = []
			var d := 0.0
			var p := a
			for n in 3:
				var q: Vector2 = C[posmod(i + dir * n, 4)]
				if _crosses(p, q):
					break
				l.append(q)
				d += p.distance_to(q)
				p = q
				if not _crosses(p, b):
					if d + p.distance_to(b) < bd:
						bd = d + p.distance_to(b)
						best = l.duplicate()
					break
	return best
