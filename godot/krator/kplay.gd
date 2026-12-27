extends RefCounted
## Children running about where they play.
##
## A town's sim gives a child at play a spot of its own and a time to leave it; drawn as that, it stands there all through the
## game. This runs it about from there: to a clear point of the ground it plays on, up to a playmate, after one who has just run
## off, with a rest between two runs, and onto its own spot again by the time it must go. What the sim holds never changes.
##
##   var play := preload("res://krator/kplay.gd").new()
##   play.step(dt, who, others)     # a frame, in real seconds: a body runs at its gait's own speed whatever the town's clock does
##   play.kids[id]                  # {"pos", "yaw", "v": m/s now}: where to draw it; play.with(id): it stands with a playmate
##
##   who      id -> {"home": its own spot, "yaw": the way it stands there, "speed": the m/s it runs at, "left": s until it must
##            be home, "goals": the points it may run to, "clear": Callable(a, b) -> bool, a body can go straight from a to b,
##            "still": kept where it is (someone talks to it), "over": its game is done, "home" is where its walk away has got to}
##   others   everyone else there: [[where, the m/s it walks at (a Vector2)], ...]
##
## A run is laid out before it is begun: a slight curve to a clear point, that meets nobody on the way (each as they will be by
## then), with the time and a straight clear way home left from its end. Whoever steps into it all the same (the player) is not
## run into: the child stops short, and goes back if they stay. A child no longer in `who` is forgotten.
## Data and arithmetic, no nodes: the hosts draw it (isles/is_sim_layer.gd). Test: tests/kplay_test.gd

const KRand := preload("res://tests/rand/krand.gd")
const SALT := 7151
const RUN_M := [3.5, 11.0]        # how far a run goes, and from home at the most
const REST_S := [1.5, 7.0]        # between two runs
const BEND := 0.24                # how far its curve is pulled aside, of its length (it swings out half of that) ...
const ROUND := 0.6                # ... and on the way home, which may have to go round somebody
const TURN := 9.0                 # rad/s, to face the way it runs
const RAMP_S := 0.3               # from a stand to the run, and to a stand again
const ABOUT := 0.6                # rad: turned to its way as near as this, it starts
const APART := 0.6                # m between two bodies that pass ...
const TIGHT := 0.45               # ... past the ones a child on its way home has to get by, ...
const TOUCH := 0.38               # ... and never nearer than this
const SPACE := 0.7                # m between two that stand
const FRIEND_M := 5.0             # a playmate this near may run along
const BESIDE_M := 1.1             # how near one runs up to another
const TRIES := 4                  # goals looked at for a run
const LOOK_S := 0.15              # s between two looks along a run
const AGAIN_S := 0.25             # s until one who found no way home looks again
const SPARE_S := [4.0, 9.0]       # s before its time that a child turns for home (each its own: they do not all go at once)

var kids := {}


## is this child standing with a playmate (who stands too)
func with(id: String) -> bool:
	var k: Dictionary = kids[id]
	var o: Dictionary = kids.get(str(k["mate"]), {})
	return (k["run"] as Dictionary).is_empty() and not o.is_empty() and (o["run"] as Dictionary).is_empty() \
		and (o["pos"] as Vector2).distance_to(k["pos"]) < BESIDE_M * 1.5


func step(dt: float, who: Dictionary, others: Array) -> void:
	for id: String in kids.keys():
		if not who.has(id):
			kids.erase(id)
	for id: String in who:
		if not kids.has(id):
			var w: Dictionary = who[id]
			kids[id] = {"pos": w["home"], "home": w["home"], "yaw": w["yaw"], "face": w["yaw"], "v": 0.0, "run": {}, "n": 0, "mate": "",
				"rest": _draw(id, [0]) * REST_S[1], "spare": lerpf(SPARE_S[0], SPARE_S[1], _draw(id, [1]))}
	var looked := false             # (one child a frame looks for a run: it is the looking that costs)
	for id: String in who:
		var w: Dictionary = who[id]
		var k: Dictionary = kids[id]
		if bool(w.get("still", false)):
			k["v"] = 0.0
		elif bool(w.get("over", false)):
			_rejoin(id, w, dt)
		elif not (k["run"] as Dictionary).is_empty():
			_run(id, who, others, dt)
		else:
			k["rest"] = float(k["rest"]) - dt
			k["yaw"] = rotate_toward(float(k["yaw"]), float(k["face"]), TURN * 0.5 * dt)
			var due: bool = _late(k, w)
			if due:
				k["rest"] = minf(k["rest"], AGAIN_S)
			if not looked and float(k["rest"]) <= 0.0:
				looked = true
				_set_off(id, due, who, others)


static func _draw(id: String, of: Array) -> float:
	return KRand.unit(KRand.hash_ints(SALT, [hash(id)] + of))


## s a way takes, its turn, start and stop with it
static func _secs(m: float, w: Dictionary) -> float:
	return m / float(w["speed"]) + RAMP_S + 0.4


## away from home, and time to turn for it
func _late(k: Dictionary, w: Dictionary) -> bool:
	var m: float = (k["pos"] as Vector2).distance_to(w["home"])
	return m > 0.01 and float(w["left"]) < _secs(m, w) + float(k["spare"])


func _set_off(id: String, due: bool, who: Dictionary, others: Array) -> void:
	var k: Dictionary = kids[id]
	var w: Dictionary = who[id]
	k["n"] = int(k["n"]) + 1
	var rng := KRand.Stream.new(KRand.hash_ints(SALT, [hash(id), k["n"]]))
	if due:
		if not _begin(id, w["home"], rng.range_f(-ROUND, ROUND), 0.0, who, others) \
				and float(w["left"]) < _secs((k["pos"] as Vector2).distance_to(w["home"]), w) + 1.0:
			k["run"] = _lay(k["pos"], w["home"], 0.0, 0.0, w["speed"])           # (no time left to wait for a clear way)
		k["rest"] = AGAIN_S
		return
	for i in range(TRIES):
		var to := _goal(id, w, rng)
		var bend: float = rng.range_f(-BEND, BEND)
		if to == Vector2.INF or not _begin(id, to, bend, 0.0, who, others):
			continue
		# a playmate who stands near may run along, a step behind and to a place beside
		for o: String in kids:
			if o != id and (kids[o]["run"] as Dictionary).is_empty() and not bool(who[o].get("over", false)) and not bool(who[o].get("still", false)) \
					and (kids[o]["pos"] as Vector2).distance_to(k["pos"]) < FRIEND_M and rng.chance(0.5) \
					and _begin(o, to + Vector2.from_angle(rng.range_f(0.0, TAU)) * BESIDE_M, bend, rng.range_f(0.3, 0.6), who, others):
				break
		return
	k["rest"] = rng.range_f(1.0, 3.0)


## somewhere to run to: beside a playmate who stands about, or any of the ground's points a run away. INF: none came up
func _goal(id: String, w: Dictionary, rng: RefCounted) -> Vector2:
	var from: Vector2 = kids[id]["pos"]
	var home: Vector2 = w["home"]
	if rng.chance(0.35):
		var mates: Array = kids.keys().filter(func(o: String) -> bool:
			return (kids[o]["run"] as Dictionary).is_empty() and _a_run_off(kids[o]["pos"], from, home))
		if not mates.is_empty():
			return (kids[rng.pick(mates)]["pos"] as Vector2) + Vector2.from_angle(rng.range_f(0.0, TAU)) * BESIDE_M
	var goals: PackedVector2Array = w["goals"]
	for i in range(8 if not goals.is_empty() else 0):
		var q: Vector2 = goals[rng.int_in(0, goals.size() - 1)]
		if _a_run_off(q, from, home):
			return q
	return Vector2.INF


static func _a_run_off(q: Vector2, from: Vector2, home: Vector2) -> bool:
	var m: float = q.distance_to(from)
	return m > RUN_M[0] and m < RUN_M[1] and q.distance_to(home) < RUN_M[1]


## the child takes up this run, if there is the time for it and the way home, nobody is in it and nothing solid
func _begin(id: String, to: Vector2, bend: float, wait: float, who: Dictionary, others: Array) -> bool:
	var k: Dictionary = kids[id]
	var w: Dictionary = who[id]
	var home: Vector2 = w["home"]
	var run := _lay(k["pos"], to, bend, wait, w["speed"])
	var pts: PackedVector2Array = run["pts"]
	var back: float = _secs(to.distance_to(home), w) + float(k["spare"]) if to != home else 0.0
	if (to != home and not _a_run_off(to, k["pos"], home)) or wait + _secs(float(run["at"][-1]), w) + back > float(w["left"]) \
			or _meets(id, run, to == home, others):
		return false
	# (it is looked along in straight pieces, which leave the curve by 0.1 m at the most)
	var clear: Callable = w["clear"]
	var n: int = pts.size() - 1
	var piece: int = clampi(int(n * sqrt(0.2 / maxf(absf(bend) * pts[0].distance_to(to), 1e-6))), 1, 4)
	for i in range(0, n, piece):
		if not bool(clear.call(pts[i], pts[mini(i + piece, n)])):
			return false
	if to != home and not bool(clear.call(to, home)):
		return false
	k["run"] = run
	return true


static func _lay(from: Vector2, to: Vector2, bend: float, wait: float, speed: float) -> Dictionary:
	var by: Vector2 = (from + to) * 0.5 + (to - from).orthogonal() * bend
	var n: int = maxi(2, ceili(from.distance_to(to) / 0.7))
	var pts := PackedVector2Array([from])
	var at := PackedFloat32Array([0.0])
	for i in range(1, n + 1):
		var u := float(i) / float(n)
		pts.append(from.lerp(by, u).lerp(by.lerp(to, u), u))
		at.append(at[i - 1] + pts[i - 1].distance_to(pts[i]))
	return {"pts": pts, "at": at, "s": 0.0, "wait": wait, "speed": speed, "look": 0.0, "stop": false, "held": 0.0, "near": []}


## the point s metres along a run
static func along(run: Dictionary, s: float) -> Vector2:
	var at: PackedFloat32Array = run["at"]
	var pts: PackedVector2Array = run["pts"]
	var i: int = clampi(at.bsearch(s), 1, at.size() - 1)
	return pts[i - 1].lerp(pts[i], clampf((s - at[i - 1]) / maxf(at[i] - at[i - 1], 1e-6), 0.0, 1.0))


## where child k, on `run`, will be in t seconds (what its turn and its start cost it reckoned in)
static func _by_then(k: Dictionary, run: Dictionary, t: float) -> Vector2:
	var late: float = maxf(0.0, float(run["wait"])) + RAMP_S * 0.5 * pow(1.0 - minf(float(k["v"]) / float(run["speed"]), 1.0), 2.0)
	if float(k["v"]) < 0.1:
		late += maxf(0.0, _off_course(k, run) - ABOUT) / TURN
	return along(run, float(run["s"]) + maxf(0.0, t - late) * float(run["speed"]))


## how far the child is turned from the way its run goes, in rad
static func _off_course(k: Dictionary, run: Dictionary) -> float:
	var on: Vector2 = along(run, float(run["s"]) + 0.3) - (k["pos"] as Vector2)
	return absf(angle_difference(float(k["yaw"]), atan2(on.x, on.y))) if on.length() > 0.05 else 0.0


## would this run bring its child up against somebody: on the way, where it ends, or there while those now on the move go by
func _meets(id: String, run: Dictionary, homeward: bool, others: Array) -> bool:
	var pts: PackedVector2Array = run["pts"]
	var to: Vector2 = pts[-1]
	var secs: float = float(run["wait"]) + float(run["at"][-1]) / float(run["speed"]) + 3.0
	var mid: Vector2 = (pts[0] + to) * 0.5
	var apart: float = TIGHT if homeward else APART
	var reach: float = float(run["at"][-1]) * 0.5 + APART
	var way := PackedVector2Array()
	for i in range(ceili(secs / LOOK_S)):
		way.append(_by_then(kids[id], run, i * LOOK_S))
	for o: String in kids:
		if o == id:
			continue
		var k: Dictionary = kids[o]
		var r: Dictionary = k["run"]
		var last: Vector2 = k["pos"] if r.is_empty() else (r["pts"] as PackedVector2Array)[-1]
		if not homeward and (last.distance_to(to) < SPACE - 0.01 or (k["home"] as Vector2).distance_to(to) < SPACE - 0.01):
			return true
		if r.is_empty():
			if last.distance_to(mid) < reach and _passes(way, last, Vector2.ZERO, apart):
				return true
		elif ((k["pos"] as Vector2) + last).distance_to(mid * 2.0) * 0.5 < reach + float(r["at"][-1]) * 0.5:
			for i in range(way.size()):
				if way[i].distance_to(_by_then(k, r, i * LOOK_S)) < apart:
					return true
	for o_v: Array in others:
		var at: Vector2 = o_v[0]
		var vel: Vector2 = o_v[1]
		if not homeward and vel == Vector2.ZERO and at.distance_to(to) < SPACE - 0.01:
			return true
		if at.distance_to(mid) < reach + vel.length() * secs and _passes(way, at, vel, apart):
			return true
	return false


static func _passes(way: PackedVector2Array, at: Vector2, vel: Vector2, apart: float) -> bool:
	for i in range(way.size()):
		if way[i].distance_to(at + vel * (i * LOOK_S)) < apart:
			return true
	return false


func _run(id: String, who: Dictionary, others: Array, dt: float) -> void:
	var k: Dictionary = kids[id]
	var w: Dictionary = who[id]
	var run: Dictionary = k["run"]
	if float(run["wait"]) > 0.0:
		run["wait"] = float(run["wait"]) - dt
		return
	var whole: float = run["at"][-1]
	var s: float = run["s"]
	var on: Vector2 = along(run, s + 0.3) - (k["pos"] as Vector2)
	var want: float = atan2(on.x, on.y) if on.length() > 0.05 else float(k["yaw"])
	k["yaw"] = rotate_toward(float(k["yaw"]), want, TURN * dt)
	run["look"] = float(run["look"]) - dt
	if float(run["look"]) <= 0.0:
		run["look"] = 0.1
		run["stop"] = _in_the_way(id, others, TIGHT if (run["pts"] as PackedVector2Array)[-1] == w["home"] else APART)
		if not bool(run["stop"]):
			run["held"] = 0.0
		elif float(run["held"]) > 1.0:
			# round them if it is on its way home, back to where it came from if not (or if there is no way round)
			var homeward: bool = (run["pts"] as PackedVector2Array)[-1] == w["home"]
			if homeward and _begin(id, w["home"], (_draw(id, [3, k["n"], roundi(float(run["held"]) * 60.0)]) * 2.0 - 1.0) * ROUND, 0.0, who, others):
				return
			if not homeward or float(run["held"]) > 3.0:
				_turn_back(run)
				return
	var top: float = run["speed"]
	var brake: float = top / RAMP_S
	if bool(run["stop"]):
		run["held"] = float(run["held"]) + dt
		top = 0.0
	elif float(k["v"]) < 0.1 and _off_course(k, run) > ABOUT:
		top = 0.0                                                      # (it turns first)
	k["v"] = move_toward(float(k["v"]), minf(top, sqrt(2.0 * brake * maxf(whole - s, 0.0))), brake * dt)
	s = minf(s + float(k["v"]) * dt, whole)
	for o: String in run["near"]:
		var by: Vector2 = kids[o]["pos"] if kids.has(o) else Vector2.INF
		if along(run, s).distance_to(by) < minf(TOUCH, (k["pos"] as Vector2).distance_to(by)):
			s = run["s"]
			k["v"] = 0.0
			run["stop"] = true
			break
	run["s"] = s
	k["pos"] = along(run, s)
	if whole - s < 0.03:
		_arrive(id, w)


## will a runner come up against anybody in the next half second. Of two who run one gives way, and the other minds it only once
## it stops (where it will come to a stand)
func _in_the_way(id: String, others: Array, apart: float) -> bool:
	var me: Dictionary = kids[id]
	var top: float = me["run"]["speed"]
	var ahead: Array = [0.15, 0.3, 0.45].map(func(t: float) -> Vector2: return along(me["run"], float(me["run"]["s"]) + t * top))
	me["run"]["near"] = kids.keys().filter(func(o: String) -> bool: return o != id and (kids[o]["pos"] as Vector2).distance_to(me["pos"]) < 3.5)
	for o: String in me["run"]["near"]:
		var k: Dictionary = kids[o]
		var r: Dictionary = k["run"]
		var stands: Vector2 = k["pos"] if r.is_empty() else along(r, float(r["s"]) + float(k["v"]) * RAMP_S * 0.5)
		var runs: bool = not r.is_empty() and float(k["v"]) > 0.3 and not bool(r["stop"])
		for i in range(3):
			if not (runs and o > id) and (_by_then(k, r, 0.15 * (i + 1)) if runs else stands).distance_to(ahead[i]) < apart - 0.05:
				return true
	for o_v: Array in others:
		for i in range(3):
			if ((o_v[0] as Vector2) + (o_v[1] as Vector2) * 0.15 * (i + 1)).distance_to(ahead[i]) < apart - 0.05:
				return true
	return false


## the way it came, back to where the run began
static func _turn_back(run: Dictionary) -> void:
	var whole: float = run["at"][-1]
	var pts: PackedVector2Array = (run["pts"] as PackedVector2Array).duplicate()
	var at := PackedFloat32Array([0.0])
	pts.reverse()
	for i in range(1, pts.size()):
		at.append(at[i - 1] + pts[i - 1].distance_to(pts[i]))
	run["pts"] = pts
	run["at"] = at
	run["s"] = whole - float(run["s"])
	run["held"] = 0.0
	run["look"] = 0.0


## it stands a while: on its own spot the way it stood there, anywhere else turned to the nearest who stands
func _arrive(id: String, w: Dictionary) -> void:
	var k: Dictionary = kids[id]
	k["pos"] = (k["run"]["pts"] as PackedVector2Array)[-1]
	k["run"] = {}
	k["v"] = 0.0
	k["mate"] = ""
	k["face"] = k["yaw"]
	k["rest"] = lerpf(REST_S[0], REST_S[1], _draw(id, [2, k["n"]]))
	if (k["pos"] as Vector2).distance_to(w["home"]) < 0.01:
		k["face"] = w["yaw"]
		return
	var near := FRIEND_M
	for o: String in kids:
		var to: Vector2 = (kids[o]["pos"] as Vector2) - (k["pos"] as Vector2)
		if o != id and (kids[o]["run"] as Dictionary).is_empty() and to.length() < near:
			near = to.length()
			k["face"] = atan2(to.x, to.y)
			k["mate"] = o if near < BESIDE_M * 1.5 else ""
	var m: Dictionary = kids.get(str(k["mate"]), {})
	if not m.is_empty() and not with(str(k["mate"])):
		m["mate"] = id
		m["face"] = float(k["face"]) + PI


## its game ended while it was away from its spot (the clock was put forward): it runs after the walk it should be on
func _rejoin(id: String, w: Dictionary, dt: float) -> void:
	var k: Dictionary = kids[id]
	var to: Vector2 = (w["home"] as Vector2) - (k["pos"] as Vector2)
	if to.length() < 0.3 or to.length() > 25.0:
		kids.erase(id)
		return
	k["run"] = {}
	k["v"] = float(w["speed"]) * 1.5
	k["pos"] = (k["pos"] as Vector2) + to.limit_length(float(k["v"]) * dt)
	k["yaw"] = rotate_toward(float(k["yaw"]), atan2(to.x, to.y), TURN * dt)
