extends RefCounted
## WHO IS ABOUT IN THE TOWN (2026-12-29). More people live under the wall than inside it, and from the road to the steps one ought to see some of them: on the bench before the door, at
## a shop, on the way from one door to another with something in a basket, sweeping the Sultan's road, up among the beds of a terrace. They are in nobody's book: what each of them is at
## is asked of the clock, as it is of those on the stair (cd_steps.gd PASSERS), and nothing hangs on it. They come out of the town's own doors (cd_town.gd `doors`) and walk in its own
## streets, and up the gardeners' stair; where the town has not been built (the larger world has one of its own) there is nobody.
##
## Everybody goes a round: a line that comes back to where it began, with places on it where they stay for so and so many minutes. Indoors is such a place too. A day is as many
## whole rounds as go into it, so that at night everybody is at home.

const Town := preload("res://citadel/cd_town.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const Andenes := preload("res://citadel/cd_andenes.gd")
const Place := preload("res://citadel/cd_place.gd")
const Steps := preload("res://citadel/cd_steps.gd")
const Squares := preload("res://citadel/cd_squares.gd")
const Quarters := preload("res://citadel/cd_quarters.gd")

## what they are (the talk goes by these, cd_talk.gd)
const WHO := {
	"town.shop": "who keeps a shop",
	"town.bench": "who sits before the door",
	"town.goer": "who is on the way somewhere",
	"town.sweep": "who sweeps the road",
	"town.met": "who has met somebody",
	"town.child": "who is the Sultan, or his chair",
	"town.eight": "who goes from silk to silk",
	"town.garden": "who has a terrace",
	"town.dyer": "who dyes",
	"town.tea": "who makes the tea",
	"town.guest": "who has come for tea",
	"town.ware": "who sells what grows on her terrace",
	"town.stroll": "who is in the garden",
	"town.lawn": "who has the garden in hand",
	"town.bower": "who sits in the house of twelve doors",
	"town.story": "who tells the story",
	"town.hark": "who is listening",
}
const PACE := 4.1                 # metres a minute of the game, what their rounds are reckoned with; each walks a little faster or slower


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the streets as a net
static var _g: AStar3D = null
static var _wide := PackedFloat32Array()      # by point: how far off the middle one keeps there


## a line of points, joined up, and joined to whatever other line it comes close to
static func _line(pts: Array, wide: float, cells: Dictionary) -> void:
	var last := -1
	for p: Vector3 in pts:
		if not Town.near(p.x, p.z, 118.0):
			last = -1
			continue
		var id := _wide.size()
		_g.add_point(id, p)
		_wide.append(wide)
		if last >= 0:
			var o := _g.get_point_position(last)
			if pts.size() < 3 or absf(p.y - o.y) < 0.45 * Vector2(p.x - o.x, p.z - o.z).length() + 0.02 or wide == 0.0:      # (steeper than that a lane goes by steps, or not at all: the gardeners' stair is one of the few)
				_g.connect_points(last, id)
		var c := Vector2i(floori(p.x / 5.0), floori(p.z / 5.0))
		for a in [-1, 0, 1]:
			for b in [-1, 0, 1]:
				for o: Array in cells.get(c + Vector2i(a, b), []):
					if int(o[1]) != pts.hash() and _g.get_point_position(o[0]).distance_to(p) < 4.8:
						_joined(o[0], id)
		(cells.get_or_add(c, []) as Array).append([id, pts.hash()])
		last = id


## from one line to the other; and where the ground lies hollow between the two, or stands up, there is a point on it half way
static func _joined(a: int, b: int) -> void:
	var p := (_g.get_point_position(a) + _g.get_point_position(b)) * 0.5
	var y := Ground.town(p.x, p.z) + 0.10
	if absf(y - p.y) < 0.12:
		_g.connect_points(a, b)
		return
	var id := _wide.size()
	_g.add_point(id, Vector3(p.x, y, p.z))
	_wide.append(minf(_wide[a], _wide[b]))
	_g.connect_points(a, id)
	_g.connect_points(id, b)


static func _net() -> void:
	_g = AStar3D.new()
	_wide.clear()
	var cells := {}
	var on := func(p: Vector2) -> Vector3: return Vector3(p.x, Ground.town(p.x, p.y) + 0.10, p.y)
	for q: Array in Town._avenues():
		_line(_finer(Array(q[0] as PackedVector2Array).map(on), 0.10), float(q[1]) - 1.3, cells)
	for q: Dictionary in (Place.trim(JSON.parse_string(FileAccess.get_file_as_string(Town.DATA))) as Dictionary)["ways"]:
		if str(q["cls"]) != "avenue":
			_line(_finer((q["pts"] as Array).map(func(p: Array) -> Vector3: return on.call(v2(p[0], float(p[1]) - 404.0))), 0.10), float(q["w"]) * 0.5 - 0.7, cells)
	for j in Town.PATHS.size():
		_line(_finer(Array(Town.path_line(j)).map(on)), 0.5, cells)
	_line(climb(), 0.0, cells)
	for l: PackedVector3Array in Squares.walks():
		_spur(l, 0.25)
	for l: PackedVector3Array in Quarters.walks():
		_spur(l, 0.30)


## with a point at least every two metres and a half, each as high as the ground (over: by how much it lies over it; without it whatever is not near the ground is a step, a bridge, a stair)
static func _finer(l: Array, over := INF) -> Array:
	var out: Array = [l[0]]
	for i in l.size() - 1:
		var a: Vector3 = l[i]
		var b: Vector3 = l[i + 1]
		var n := maxi(1, ceili(a.distance_to(b) / 2.5))
		for e in range(1, n + 1):
			var p := a.lerp(b, float(e) / n)
			if over != INF and e < n:
				p.y = Ground.town(p.x, p.z) + over
			out.append(b if e == n else Vector3(p.x, p.y if over != INF or absf(p.y - Ground.town(p.x, p.z)) > 0.15 else Ground.town(p.x, p.z) + 0.02, p.z))
	return out


## a way that hangs on the others only where it begins, and where it ends if it ends on one of them: what lies between two such ways may be a wall, or a table
static func _spur(l: PackedVector3Array, wide: float) -> void:
	var last := _g.get_closest_point(l[0])
	if _g.get_point_position(last).distance_to(l[0]) > 5.0:
		push_warning("a way in the town that hangs on nothing: %s" % str(l[0]))
		return
	var pts := _finer(Array(l))
	for i in pts.size():
		var p: Vector3 = pts[i]
		var on := _g.get_closest_point(p) if i == 0 or i == pts.size() - 1 else -1
		if on >= 0 and _g.get_point_position(on).distance_to(p) < 0.15:
			if on != last:
				_g.connect_points(last, on)
			last = on
			continue
		var id := _wide.size()
		_g.add_point(id, p)
		_wide.append(wide)
		_g.connect_points(last, id)
		last = id


## up the gardeners' stair beside the great one: from the lowest lane to the head of the hill
static func climb() -> Array:
	Andenes.lay()
	var out: Array = [Vector3(28.6, Ground.town(28.6, -98.0) + 0.10, -98.0), Vector3(28.6, Andenes.y0[Andenes.bank.rfind(5)], -94.6)]
	for b in [5, 4, 3, 2]:
		var q: Array = (Andenes.stairs[b] as Array)[0]
		for i in range(Andenes.bank.rfind(b), Andenes.bank.find(b) - 1, -1):
			var w := Andenes._way(i, q)
			var run := (Andenes.rise(i) - 1) * Andenes.GOING
			var a := float(q[0]) - w * run * 0.5
			var z := float(q[1]) - float(q[2]) * Andenes.nr[i] - Andenes.LANE + 0.72
			out.append(Vector3(a - w * 0.62, Andenes.y0[i], z))
			out.append(Vector3(a, Andenes.y0[i], z))
			out.append(Vector3(a + w * run, Andenes.y1[i], z))
			out.append(Vector3(a + w * (run + 0.62), Andenes.y1[i], z))
	return out


## is there no house between the two?
static func _free(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / 0.5)
	for q: Array in Town.stand:
		var c: Vector2 = q[0]
		if c.distance_to(v2(a.x, a.z)) > 40.0:
			continue
		for i in range(1, n + 1):
			var p := v2(lerpf(a.x, b.x, float(i) / n), lerpf(a.z, b.z, float(i) / n)) - c
			var o := p.rotated(float(q[2]))
			if absf(o.x) < (q[1] as Vector2).x + 0.2 and absf(o.y) < (q[1] as Vector2).y + 0.2:
				return false
	return true


## the street before a door (or -1): the nearest point of it one gets to in a straight line
static func _before(p: Vector3, out: Vector3) -> int:
	var from := p + out * 0.9
	var best := -1
	var far := 17.0
	for id in _g.get_point_ids():
		var o := _g.get_point_position(id)
		var d := o.distance_to(from)
		if d < far and absf(o.y - p.y) < 2.0 and _free(from, o):
			far = d
			best = id
	return best


# ------------------------------------------------------------------ rounds
## the way from here to there through the streets, without its two ends: [[where, how much one keeps to one's side], …]
static func _through(a: int, b: int) -> Array:
	var out: Array = []
	for id in _g.get_id_path(a, b):
		out.append([_g.get_point_position(id), _wide[id]])
	return out


## a round, measured: `L` as cd_steps.gd's `_strung` has it, `stays`: [index in L, minutes, what one does there ("" is indoors), yaw, "at"|"seat", height of the seat, the seat, how one goes on]
static func _round(L: Array, stays: Array) -> Dictionary:
	var r := Steps._strung(L, -1, {})
	var acc: PackedFloat32Array = r["acc"]      # (measured along the side of the way on which one goes, or whoever crosses a wide road would fly)
	var pts: PackedVector3Array = r["pts"]
	var off: PackedVector3Array = r["off"]
	for j in off.size():      # (at the side of a road that runs across the slope one goes higher, or lower, than in its middle)
		var o := off[j]
		if v2(o.x, o.z).length() > 0.4 and absf(pts[j].y - Ground.town(pts[j].x, pts[j].z)) < 0.2:
			o.y = clampf(Ground.town(pts[j].x + o.x, pts[j].z + o.z) - Ground.town(pts[j].x, pts[j].z), -1.2, 1.2)
			off[j] = o
	r["off"] = off
	for j in range(1, acc.size()):
		acc[j] = acc[j - 1] + (pts[j] + off[j] * 0.67).distance_to(pts[j - 1] + off[j - 1] * 0.67)
	r["acc"] = acc
	r["long"] = acc[-1]
	var S: Array = []
	var m := 0.0
	for q: Array in stays:
		S.append([acc[int(q[0])]] + q.slice(1))
		m += float(q[1])
	r["stays"] = S
	r["min"] = float(r["long"]) / PACE + m
	return r


## somebody whose day is a row of places: out at their own door, through the streets to the first of them, from there to the next, and home. `calls`: [where (the seat, if it is one),
## yaw, what one does, "at"|"seat", height of the seat, minutes, how one goes on(, the place from which one gets up there)]
static func _calls(h: Array, calls: Array, home: float, gait := "walk") -> Dictionary:
	var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.2]]
	var stays: Array = [[0, home, "", 0.0, "at", 0.0, h[0], gait]]
	var at: int = h[3]
	for q: Array in calls:
		var p: Vector3 = q[0]
		if str(q[3]) == "seat":
			p += Vector3(sin(float(q[1])) * 0.46, -float(q[4]), cos(float(q[1])) * 0.46)
		var id := _g.get_closest_point(p)
		L.append_array(_through(at, id))
		if q.size() > 7:
			L.append([q[7], 0.0])
		stays.append([L.size(), q[5], q[2], q[1], q[3], q[4], q[0], q[6]])
		L.append([p, 0.0])
		if q.size() > 7:
			L.append([q[7], 0.0])
		at = id
	L.append_array(_through(at, h[3]))
	L.append_array([[(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.2], [(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0]])
	return _round(L, stays)


## how long the way through the streets is (INF: there is none)
static func _far(a: int, b: int) -> float:
	var l := _g.get_id_path(a, b)
	if l.is_empty():
		return INF
	var d := 0.0
	for i in l.size() - 1:
		d += _g.get_point_position(l[i]).distance_to(_g.get_point_position(l[i + 1]))
	return d


## where somebody is on their round at this minute of the week, as cd_sim_layer.gd `figure` has it; {} when they are indoors
static func now(c: Dictionary, t: float) -> Dictionary:
	var q: Dictionary = c["strolls"]
	var r: Dictionary = q["round"]
	var day := int(t / 1440.0)
	var from := float(q["from"]) * 60.0 + (0.0 if q.has("sharp") else 24.0 * Steps._lot(int(c["i"]), 100 + day))
	var m := fposmod(t, 1440.0) - from
	var whole := float(r["min"])
	if m < 0.0 or m >= whole * maxi(1, int((float(q["to"]) * 60.0 - from) / whole)):
		return {}
	var u := fposmod(m, whole)
	var d := 0.0
	var gait := "walk"
	for s: Array in r["stays"]:
		var way := (float(s[0]) - d) / PACE
		if u < way:
			return _aside(Steps.on_foot(r, d + u * PACE, _lane(c), true, gait), q, 0.0)
		u -= way
		d = s[0]
		if u < float(s[1]):
			if str(s[2]) == "":
				return {}
			var L := str(s[2]).split("|")
			var lot := Steps._lot(int(c["i"]), int(t / (4.0 + 6.0 * Steps._lot(int(c["i"]), 1))))
			return _aside({"hid": false, "at": s[6], "yaw": s[3], "how": L[int(lot * L.size()) % L.size()], "went": -1.0, "kind": s[4], "h": s[5]}, q, 0.32)
		u -= float(s[1])
		gait = str(s[7])
	return _aside(Steps.on_foot(r, minf(d + u * PACE, float(r["long"]) - 0.01), _lane(c), true, gait), q, 0.0)


static func _lane(c: Dictionary) -> float:
	return 0.35 + 0.65 * Steps._lot(int(c["i"]), 2) if not (c["strolls"] as Dictionary).has("side") else 0.5


## two who go together go side by side; and where they stand they have turned to one another a little
static func _aside(w: Dictionary, q: Dictionary, turn: float) -> Dictionary:
	if q.has("side"):
		var by: float = q["side"]
		var yaw: float = w["yaw"]
		var p: Vector3 = w["at"]
		var beside := Vector3(cos(yaw), 0.0, -sin(yaw)) * by * 0.36
		var ahead := Vector3(sin(yaw), 0.0, cos(yaw))
		var file := 0.0      # (over a bridge they go one after the other)
		for e in 5:
			for t: float in [-1.0, 1.0]:
				var o := p + ahead * (0.45 * e - 0.9) + beside * t
				if Quarters.amiss(o.x, o.z) != "":
					file += 0.2
					break
		w["at"] = p + beside * (1.0 - file) + ahead * by * 0.5 * file
		w["yaw"] = yaw - by * turn
	return w


# ------------------------------------------------------------------ and who they are
## [{line, look, sex, from, to (hours), round, …}, …]
static func people() -> Array:
	if Town.doors.is_empty():
		return []
	_net()
	var g := RandomNumberGenerator.new()
	g.seed = 2912
	var out: Array = []
	var homes: Array = []      # [sill, which way, what it is, the street before it]
	for q: Array in Town.doors:
		var id := _before(q[0], q[1])
		if id >= 0 and _g.get_point_position(id).distance_to(q[0]) < 17.0:      # (from the others it is a long way to the street, over whatever lies between)
			homes.append([q[0], q[1], q[2], id])
	var live: Array = homes.filter(func(h: Array) -> bool: return int(h[2]) != 1)
	if live.size() < 4:
		return []
	var near := func(p: Vector3, skip := [], to := -1) -> Array:      # the house nearest to a place from which there is a way to it ([] if from none)
		var best: Array = []
		var far := INF
		var id := to if to >= 0 else _g.get_closest_point(p)
		for h: Array in live:
			if h in skip or (h[0] as Vector3).distance_to(p) >= far:
				continue
			var d := _far(h[3], id)
			if d < far:
				far = d
				best = h
		return best
	var who := func(line: String, look: String, sex: String, from: float, to: float, r: Dictionary, o := {}) -> void:
		var q := {"line": line, "look": look, "sex": sex, "from": from, "to": to, "round": r}
		q.merge(o)
		out.append(q)
	var yaw := func(d: Vector3) -> float: return atan2(d.x, d.z)
	# whoever keeps a shop stands at the end of the counter; and goes home at noon
	var shops: Array = homes.filter(func(h: Array) -> bool: return int(h[2]) == 1 and (h[0] as Vector3).distance_to(Vector3(0, -120, -180)) < 118.0)
	for h: Array in shops:
		var o: Vector3 = h[1]
		var side := o.cross(Vector3.UP) * (1.0 if g.randf() < 0.5 else -1.0)
		var at: Vector3 = (h[0] as Vector3) + side * 2.25 + o * 0.62
		var a: Array = near.call(h[0], [], h[3])
		var L: Array = [[(h[0] as Vector3) - o * 0.3, 0.0], [(h[0] as Vector3) + o * 1.8, 0.0]]      # (where no other house is in the same street, they live over the shop)
		if not a.is_empty():
			L = [[(a[0] as Vector3) - (a[1] as Vector3) * 0.2, 0.0], [(a[0] as Vector3) + (a[1] as Vector3) * 0.8, 0.0]] + _through(a[3], h[3])
		var j := L.size() + 1
		L.append_array([[(h[0] as Vector3) + side * 2.25 + o * 1.8, 0.0], [at, 0.0], [(h[0] as Vector3) + side * 2.25 + o * 1.8, 0.0]])
		L.append_array(_back(L.slice(0, j - 1)))
		var r := _round(L, [[0, 34.0, "", 0.0, "at", 0.0, at, "walk"], [j, 262.0, "wait|folded|tell|wait|clasp", yaw.call(o.rotated(Vector3.UP, 0.35 * signf(side.dot(o.cross(Vector3.UP))))), "at", 0.0, at, "walk"]])
		who.call("town.shop", ["towns", "petitioner", "towns", "countrywoman"][g.randi() % 4], "m" if g.randf() < 0.5 else "f", 6.9, 18.4, r)
	# the benches: before some doors one sits, by oneself or not
	for h: Array in homes:
		if int(h[2]) != 2:
			continue
		var o: Vector3 = h[1]
		var right := -o.cross(Vector3.UP)
		for n in 1 + int(g.randf() < 0.55):
			var seat: Vector3 = (h[0] as Vector3) + right * (1.42 + 0.98 * n) + o * 0.30 + Vector3(0, 0.44, 0)
			var foot: Vector3 = (h[0] as Vector3) + right * (1.42 + 0.98 * n) + o * 0.92
			var L: Array = [[(h[0] as Vector3) - o * 0.2, 0.0], [(h[0] as Vector3) + o * 0.92, 0.0], [foot, 0.0], [(h[0] as Vector3) + o * 0.92, 0.0], [(h[0] as Vector3) - o * 0.2, 0.0]]
			who.call("town.bench", ["towns", "countrywoman", "petitioner"][g.randi() % 3], "f" if g.randf() < 0.5 else "m", 7.6 + 0.4 * n, 18.6,
				_round(L, [[0, g.randf_range(14.0, 40.0), "", 0.0, "at", 0.0, foot, "walk"], [2, g.randf_range(80.0, 190.0), "sit|sittalk|folded|sit|mend" if n == 0 else "sittalk|sit|folded", yaw.call(o), "seat", 0.44, seat, "walk"]]))
	# from door to door, with something to carry there and nothing back
	var met := {}
	for n in 220:
		if met.size() >= 26:
			break
		var a: Array = live[g.randi() % live.size()]
		var b: Array = live[g.randi() % live.size()]
		var key := "%d %d" % [a[3], b[3]]
		if a == b or met.has(key):
			continue
		var W := _through(a[3], b[3])
		var long := 0.0
		for j in range(1, W.size()):
			long += (W[j][0] as Vector3).distance_to(W[j - 1][0])
		if long < 34.0 or long > 210.0:
			continue
		met[key] = true
		var L: Array = [[(a[0] as Vector3) - (a[1] as Vector3) * 0.2, 0.0], [(a[0] as Vector3) + (a[1] as Vector3) * 1.0, 0.2]] + W + [[(b[0] as Vector3) + (b[1] as Vector3) * 1.0, 0.2]]
		var j := L.size()
		L.append([(b[0] as Vector3) - (b[1] as Vector3) * 0.2, 0.0])
		L.append_array(_back(L.slice(0, j)))
		var kid := g.randf() < 0.12
		who.call("town.goer", "child" if kid else ["towns", "countrywoman", "towns", "petitioner", "caller"][g.randi() % 5], "f" if g.randf() < 0.55 else "m", g.randf_range(6.5, 7.6), 19.0,
			_round(L, [[0, g.randf_range(5.0, 16.0), "", 0.0, "at", 0.0, a[0], "walk" if kid else ["basket", "sack", "basket", "stroll", "tray", "walk"][g.randi() % 6]], [j, g.randf_range(5.0, 18.0), "", 0.0, "at", 0.0, b[0], "walk"]]))
	# those who have met on the road, and stand at its edge
	for q: Array in [[v2(3.0, -148.6), 3, 13.2, 17.6], [v2(-3.1, -129.6), 2, 9.0, 16.9], [v2(-13.0, -171.4), 3, 8.4, 17.2], [v2(17.2, -262.0), 2, 9.6, 17.9], [v2(27.0, -121.0), 2, 10.0, 17.4]]:
		var c: Vector2 = q[0]
		var many: int = q[1]
		var used: Array = []
		var turn := g.randf() * TAU
		var ways: Array = []
		var longest := 0.0
		for n in many:
			var e := v2(cos(turn + TAU * n / many), sin(turn + TAU * n / many)) * (0.52 if many == 2 else 0.68)
			var at := Vector3(c.x + e.x, 0.0, c.y + e.y)
			at.y = Ground.town(at.x, at.z) + 0.10
			var h: Array = near.call(at, used)
			if h.is_empty():
				h = near.call(at)
			if h.is_empty():
				continue
			used.append(h)
			var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.2]] + _through(h[3], _g.get_closest_point(at))
			var j := L.size()
			L.append([at, 0.0])
			L.append_array(_back(L.slice(0, j)))
			ways.append([L, j, at, yaw.call(Vector3(-e.x, 0, -e.y))])
			longest = maxf(longest, float((Steps._strung(L, -1, {}) as Dictionary)["long"]) * 0.5 / PACE)
		for w: Array in ways:      # (they are there together: whoever has further to go leaves earlier)
			var mine := float((Steps._strung(w[0], -1, {}) as Dictionary)["long"]) * 0.5 / PACE
			who.call("town.met", ["towns", "caller", "petitioner", "countrywoman"][g.randi() % 4], "m" if g.randf() < 0.5 else "f", q[2], q[3],
				_round(w[0], [[0, 2.0 + longest - mine, "", 0.0, "at", 0.0, w[2], "stroll"], [w[1], 96.0, "talk|tell|folded|talk|hark", w[3], "at", 0.0, w[2], "walk"], [(w[0] as Array).size() - 1, 2.0 + longest - mine, "", 0.0, "at", 0.0, w[2], "walk"]]), {"sharp": true})
	# two who sweep the road, one from the steps down, one from the lake up, and never seem to meet
	for s: float in [1.0, -1.0]:
		var zs := range(9).map(func(j: int) -> float: return -111.4 - 6.4 * (j if s > 0.0 else 8 - j))
		var first := Vector3(s * 1.4, 0, zs[0])
		first.y = Ground.town(first.x, first.z) + 0.10
		var h: Array = near.call(first)
		var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.2]] + _through(h[3], _g.get_closest_point(first))
		var stays: Array = [[0, 26.0, "", 0.0, "at", 0.0, first, "walk"]]
		for j in zs.size():
			var p := Vector3(s * (0.7 + 2.3 * g.randf()), 0, zs[j])
			p.y = Ground.town(p.x, p.z) + 0.10
			stays.append([L.size(), 11.0, "sweep|sweep|sweep|stand", g.randf() * TAU, "at", 0.0, p, "walk"])
			L.append([p, 0.0])
		L.append_array(_back((_through(h[3], _g.get_closest_point(L[-1][0])) as Array)))
		L.append_array([[(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.0], [(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0]])
		who.call("town.sweep", "gardener" if s > 0.0 else "petitioner", "m" if s > 0.0 else "f", 6.6 if s > 0.0 else 7.4, 18.2, _round(L, stays))
	# one is the Sultan, and one is his chair
	for n in 2:
		var at := Vector3(2.9 + 0.75 * n, 0.0, -117.4 - 0.5 * n)
		at.y = Ground.town(at.x, at.z) + 0.10
		var h: Array = near.call(at)
		var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.0]] + _through(h[3], _g.get_closest_point(at))
		var j := L.size()
		L.append([at, 0.0])
		L.append_array(_back(L.slice(0, j)))
		who.call("town.child", "child", "f" if n == 0 else "m", 9.2, 17.5, _round(L, [[0, 38.0, "", 0.0, "at", 0.0, at, "walk"], [j, 84.0, "wave|cheer|stand|wave" if n == 0 else "folded|bow|hop|folded", 2.2 - 2.6 * n, "at", 0.0, at, "walk"]]), {"sharp": true})
	# and one goes from silk to silk, up one side of the road and down the other, and bows to each
	if Town.silks.size() == 16:
		var h: Array = near.call(Town.silks[14])
		var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.0]] + _through(h[3], _g.get_closest_point(Town.silks[14]))
		var stays: Array = [[0, 18.0, "", 0.0, "at", 0.0, h[0], "stroll"]]
		for j in 16:
			var k := 14 - 2 * j if j < 8 else 2 * (j - 8) + 1      # (from the white one at the lake's end to the crimson, across, and back again)
			var p: Vector3 = Town.silks[k]
			var at := Vector3(p.x - signf(p.x) * 2.35, 0.0, p.z)
			at.y = Ground.town(at.x, at.z) + 0.10
			stays.append([L.size(), 3.6, "pray|bow|pray|stand", yaw.call(Vector3(signf(p.x), 0, 0)), "at", 0.0, at, "stroll"])
			L.append([at, 0.0])
		L.append_array(_back(_through(h[3], _g.get_closest_point(L[-1][0]))))
		L.append_array([[(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.0], [(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0]])
		who.call("town.eight", "monk", "m", 6.8, 18.8, _round(L, stays))
	_gardeners(g, near, who)
	# and those on the squares and in the gardens
	var lent: Array = []
	var last: Array = []      # (of two who go together the second goes exactly as the first)
	for q: Dictionary in Squares.people() + Quarters.people():
		if float(q.get("side", 0.0)) > 0.0 and not last.is_empty():
			who.call(q["line"], q["look"], q["sex"], q["from"], q["to"], last[0], {"side": q["side"], "sharp": true})
			continue
		var first: Vector3 = q["stays"][0][0]
		var h: Array = near.call(first, lent.slice(-9))
		if h.is_empty():
			h = near.call(first)
		if h.is_empty():
			continue
		lent.append(h)
		last = [_calls(h, q["stays"], g.randf_range(12.0, 40.0), q.get("gait", "walk"))]
		who.call(q["line"], q["look"], q["sex"], q["from"], q["to"], last[0], {"side": q["side"], "sharp": true} if q.has("side") else {})
	return out


## those who have a terrace: up the gardeners' stair as far as their wall, along its head between the beds, and there they stay for a morning or an afternoon
static func _gardeners(g: RandomNumberGenerator, near: Callable, who: Callable) -> void:
	var up := climb()
	var beds: Array = []      # [wall, how far along it one gets from the stair before a house stands on it]
	for i in Andenes.N:
		if not Andenes.bank[i] in [3, 5]:      # (on the others the beds are half a metre deep, and one tends them from a ladder)
			continue
		var x := 27.6
		while x < 92.0 and _dug(i, x + 1.5):
			x += 1.5
		if x > 35.0:
			beds.append([i, x])
	for n in mini(6, beds.size()):
		var q: Array = beds[n * beds.size() / mini(6, beds.size())]
		var i: int = q[0]
		var x := lerpf(33.0, float(q[1]) - 4.2, g.randf_range(0.2, 0.9))
		var h: Array = near.call(up[0])
		var L: Array = [[(h[0] as Vector3) - (h[1] as Vector3) * 0.2, 0.0], [(h[0] as Vector3) + (h[1] as Vector3) * 1.0, 0.0]] + _through(h[3], _g.get_closest_point(up[0]))
		var there := 0
		for p: Vector3 in up:
			there += int(p.y > Andenes.y1[i] - 0.05)
			if there > 2:      # (on the head of their wall, and not yet at the foot of the next flight)
				break
			L.append([p, 0.0])
		var bed := func(bx: float, o: float) -> Vector3:
			var bz := Andenes.head(i, bx) + o
			return Vector3(bx, Andenes.top(bx, bz), bz)
		var step: float = (L[-1][0] as Vector3).x      # (off the landing straight in over the wall's head, and then along it)
		L.append([bed.call(step, 0.55), 0.0])
		step = maxf(step, 27.6)
		while step < x:
			step += 1.5
			L.append([bed.call(step, 0.55), 0.0])
		var a := L.size()
		L.append([bed.call(x, 0.75), 0.0])
		L.append([bed.call(x + 3.4, 0.80), 0.0])
		L.append_array(_back(L.slice(0, a)))
		var act := ["plant|plant|water|stand", "water|plant|plant", "plant|water|folded"][g.randi() % 3] as String
		who.call("town.garden", "gardener", "f" if g.randf() < 0.45 else "m", g.randf_range(6.4, 7.4), 18.3, _round(L, [[0, 52.0, "", 0.0, "at", 0.0, h[0], "basket"],
			[a, 74.0, act, g.randf_range(2.2, 4.0), "at", 0.0, bed.call(x, 0.75), "walk"], [a + 1, 62.0, act, g.randf_range(2.2, 4.0), "at", 0.0, bed.call(x + 3.4, 0.80), "walk"]]))


## does the bed behind wall i's head go on at x: nobody's house on it, and as high as the wall?
static func _dug(i: int, x: float) -> bool:
	for o: float in [0.55, 0.85]:
		var z := Andenes.head(i, x) + o
		if Andenes.in_house(x, z, 0.75) or not Andenes.held(x, z) or absf(Andenes.top(x, z) - Andenes.y1[i]) > 0.35:
			return false
	return true


static func _back(L: Array) -> Array:
	var r := L.duplicate()
	r.reverse()
	return r
