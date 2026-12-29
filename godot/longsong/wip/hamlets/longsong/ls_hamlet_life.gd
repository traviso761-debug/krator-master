extends Node3D
## A HAMLET'S PEOPLE, by the clock and by nothing else: whoever asks where somebody is at a certain hour is told, and nobody has to be moved for it. A few dozen of its two hundred
## and forty are seen; the rest are out in the fields. It answers what ls_folk.gd asks of the house's sim (citizens, citizen_pos, seats, clock_min ...), so the same bodies,
## robes and movements serve here. The house's own sim goes on meanwhile, unseen.
##
## A builder (ls_h_<id>.gd) gives it, all in the zone's own metres:
##   places()  as in the house: {"id", "name", "acts", "work", "pose", "h", "at": [[x, y, z, azimuth], ...]}; and here also "from", "to" (hours), "bring" (what is carried there: sack
##             basket tray pail wood broom staff book lamp), "much" (how gladly one goes: 1), "ground": true (out of doors: the height is the ground's)
##   ways()    [[[x, z], [x, z], ...], ...] the lines one walks along; where two of them come within 2.5 m of one another one can change over
##   homes()   [[x, z, azimuth the door looks to, how many come out of it (, whose house it is)], ...] the spot before a door
##   away()    [[x, z], ...] where the ways leave for the fields: who works out there is gone from sight there
##   folk()    those one gets to know: {"id", "name", "sex", "age", "look", "calling", "home": number, "says": [...], "day": [[hour, place id | "home" | "away"], ...]}
##   says()    {"": [...], "WORK": [...], "EAT": [...], "evening": [...]} what the others say, one after another

const Folk := preload("res://longsong/ls_folk.gd")
const Names := preload("res://krator/ksim_names.gd")
const KGamePace := preload("res://krator/game_pace.gd")
const P_ := preload("res://longsong/ls_parts.gd")

class Seats:
	extends RefCounted
	var by_id := {}

const WORKS := ["WORK", "FARM", "KEEP", "GUARD", "STUDY", "WATCH"]
const EVENING := ["TALK", "REST", "PRAY", "PILGRIM", "WATCH", "READ_IN"]

var citizens: Array = []
var clock_min := 0.0
var side_seen := ""
var still_day := false
var seats := Seats.new()
var P: Object = null
var zone: Node3D = null
var folk: Node3D = null
var _by := {}
var _net := AStar2D.new()
var _spots := {}                # place id -> [seat ids]
var _rows := {}                 # place id -> its row
var _paths := {}
var _on := Callable()
var _says := {}
var _day := -1
var _pace := 4.0


func _h(a: int, b: int, c := 0) -> float:
	return fposmod(sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453, 1.0)


func in_pool() -> Dictionary: return {}
func is_still() -> bool: return false
func _cit(id: String) -> Dictionary: return _by.get(id, {})


## on: (x, z) -> how high the ground lies there, in the zone's metres
func settle(z: Node3D, from: Script, on: Callable, n := 44) -> void:
	zone = z
	name = "Life"
	_on = on
	_pace = KGamePace.town_m_per_min()
	side_seen = z.get("id")
	var ask := func(what: String) -> Variant: return from.call(what) if from.has_method(what) else []
	_says = from.call("says") if from.has_method("says") else {}
	for w: Array in ask.call("ways"):
		_lay_way(w)
	_join()
	for r: Dictionary in ask.call("places"):
		_rows[r["id"]] = r
		var ids: Array = []
		for j in (r["at"] as Array).size():
			var a: Array = r["at"][j]
			var id := "%s#%d" % [r["id"], j]
			var lp := Vector3(a[0], a[1], a[2])
			if r.get("ground", false):      # (out of doors: on the valley's own ground, whatever the row says)
				lp.y = on.call(lp.x, lp.z)
			seats.by_id[id] = {"id": id, "piece": "", "key": r["id"], "room": side_seen, "at": z.global_transform * lp + Vector3(0, float(r.get("h", 0.0)), 0), "floor_y": z.global_position.y + lp.y,
				"h": float(r.get("h", 0.0)), "yaw": P_.face(float(a[3]) if a.size() > 3 else 0.0), "pose": str(r.get("pose", "stand")), "lp": lp}
			ids.append(id)
		_spots[r["id"]] = ids
	var homes: Array = ask.call("homes")
	var away: Array = ask.call("away")
	var i := 0
	for q: Dictionary in ask.call("folk"):
		var c := q.duplicate()
		c["i"] = i
		c["own"] = q.get("day", [])
		_add(c, homes, away)
		i += 1
	var beds := PackedInt32Array()
	for j in homes.size():
		for q in int(homes[j][3]) if (homes[j] as Array).size() > 3 else 3:
			beds.append(j)
	while i < n and not beds.is_empty():
		var j := beds[int(_h(i, 5) * beds.size()) % beds.size()]
		var sex := "f" if _h(i, 1) < 0.5 else "m"
		var who: Dictionary = Names.draw_person("longsong." + side_seen, "p%d" % i, "xanadu", sex)
		var u := _h(i, 2)
		_add({"id": "%s.%d" % [side_seen, i], "i": i, "name": who.get("name", "somebody"), "sex": sex, "age": "elder" if u > 0.86 else ("young" if u < 0.22 else "adult"), "home": j,
			"look": "lay2" if _h(i, 3) < 0.25 else "villager", "calling": ""}, homes, away)
		i += 1
	z.add_child(self)


func _add(c: Dictionary, homes: Array, away: Array) -> void:
	var o := {"role": "villager", "calling": "", "look": "villager", "sex": "m", "age": "adult", "act": "SLEEP", "work": "", "load": "", "hid": true, "mv_at": Vector3(0, -9000, 0), "side": side_seen, "st": 0, "seat": -1,
		"says": "Speak", "home": 0, "own": []}
	o.merge(c, true)
	var h: Array = homes[int(o["home"]) % maxi(1, homes.size())] if not homes.is_empty() else [0.0, 0.0, 0.0]
	o["door"] = Vector2(h[0], h[1])
	var a := Vector2(h[0], h[1])
	if not away.is_empty():
		var q: Array = away[int(_h(int(o["i"]), 7) * away.size()) % away.size()]
		a = Vector2(q[0], q[1])
	o["gone"] = a
	o["turn"] = 0
	citizens.append(o)
	_by[o["id"]] = o


# ------------------------------------------------------------------ the web of ways
func _lay_way(w: Array) -> void:
	var last := -1
	for q in w.size() - 1:
		var a := Vector2(w[q][0], w[q][1])
		var b := Vector2(w[q + 1][0], w[q + 1][1])
		var n := maxi(1, ceili(a.distance_to(b) / 3.0))
		for j in range(0 if q == 0 else 1, n + 1):
			var id := _net.get_available_point_id()
			_net.add_point(id, a.lerp(b, float(j) / n))
			if last >= 0:
				_net.connect_points(last, id)
			last = id


func _join() -> void:
	var ids := _net.get_point_ids()
	for a in ids.size():
		for b in range(a + 1, ids.size()):
			if _net.get_point_position(ids[a]).distance_squared_to(_net.get_point_position(ids[b])) < 6.3:
				_net.connect_points(ids[a], ids[b])


func _path(a: Vector2, b: Vector2) -> PackedVector2Array:
	var key := "%.1f %.1f %.1f %.1f" % [a.x, a.y, b.x, b.y]
	if _paths.has(key):
		return _paths[key]
	var o := PackedVector2Array([a])
	if _net.get_point_count() > 0 and a.distance_to(b) > 3.5:
		o.append_array(_net.get_point_path(_net.get_closest_point(a), _net.get_closest_point(b)))
	o.append(b)
	while o.size() > 2 and o[0].distance_to(o[2]) < o[0].distance_to(o[1]):      # (not first back to the nearest knot, and then past oneself)
		o.remove_at(1)
	while o.size() > 2 and o[-1].distance_to(o[-3]) < o[-1].distance_to(o[-2]):
		o.remove_at(o.size() - 2)
	_paths[key] = o
	return o


# ------------------------------------------------------------------ a day
## everybody's legs: [minute one sets out, whence, whither, seat id or "", act, work, what one carries there, whether one is gone from sight at the end of it]
func _plan(day: int) -> void:
	_day = day
	still_day = posmod(day, 7) == 3
	var taken := {}      # "slot|seat" -> true
	for c: Dictionary in citizens:
		var i := int(c["i"])
		var legs: Array = []
		var at: Vector2 = c["door"]
		var own: Array = c["own"]
		if not own.is_empty():
			for q: Array in own:
				at = _leg(legs, float(q[0]) * 60.0, at, str(q[1]), c, taken, "own%d" % int(float(q[0]) * 2.0))
		else:
			var w := 318.0 + 52.0 * _h(i, 11)
			var old: bool = c["age"] == "elder"
			at = _leg(legs, w, at, _choose(["WASH"], 5.5, i, 12, taken, "wash", ""), c, taken, "wash")
			at = _leg(legs, w + 26.0, at, "home", c, taken, "")
			var a := _choose(["REST", "TALK", "WATCH", "PRAY"] if old else WORKS, 8.0, i, 13 + day, taken, "am", "away")
			at = _leg(legs, 412.0 + 44.0 * _h(i, 14), at, a, c, taken, "am")
			var eats := _choose(["EAT"], 12.2, i, 15, taken, "noon", "home") if a != "away" else ""
			if eats != "":
				at = _leg(legs, 702.0 + 22.0 * _h(i, 16), at, eats, c, taken, "noon")
				at = _leg(legs, 776.0 + 30.0 * _h(i, 17), at, _choose(["REST", "TALK", "WATCH"] if old else WORKS, 14.5, i, 18 + day, taken, "pm", "away"), c, taken, "pm")
			at = _leg(legs, 1000.0 + 62.0 * _h(i, 19), at, _choose(EVENING, 18.0, i, 20 + day, taken, "eve", "home"), c, taken, "eve")
			at = _leg(legs, 1165.0 + 95.0 * _h(i, 21), at, "home", c, taken, "")
		c["legs"] = legs


func _choose(acts: Array, hour: float, i: int, salt: int, taken: Dictionary, slot: String, other: String) -> String:
	var l: Array = []
	var sum := 0.0
	for id: String in _rows:
		var r: Dictionary = _rows[id]
		if hour < float(r.get("from", 0.0)) or hour > float(r.get("to", 24.0)) or not (r["acts"] as Array).any(func(a: String) -> bool: return a in acts):
			continue
		var free := 0
		for s: String in _spots[id]:
			free += 0 if taken.has(slot + "|" + s) else 1
		if free > 0:
			sum += free * float(r.get("much", 1.0))
			l.append([id, sum])
	if l.is_empty():
		return other
	var t := _h(i, salt, 3) * (sum + (sum * 0.35 if other == "away" else 0.0))
	for q: Array in l:
		if t < float(q[1]):
			return q[0]
	return other


func _leg(legs: Array, t: float, at: Vector2, to: String, c: Dictionary, taken: Dictionary, slot: String) -> Vector2:
	if to == "":
		return at
	if to == "home" or to == "away" or not _rows.has(to):
		var p: Vector2 = c["gone"] if to == "away" else c["door"]
		legs.append([t, at, p, "", "FARM" if to == "away" else "SLEEP", "", "staff" if to == "away" and _h(int(c["i"]), 31) < 0.4 else "", true])
		return p
	var r: Dictionary = _rows[to]
	var ids: Array = _spots[to]
	var k := int(_h(int(c["i"]), 41 + legs.size()) * ids.size())
	for q in ids.size():
		var s: String = ids[(k + q) % ids.size()]
		if not taken.has(slot + "|" + s):
			taken[slot + "|" + s] = true
			var lp: Vector3 = (seats.by_id[s] as Dictionary)["lp"]
			legs.append([t, at, Vector2(lp.x, lp.z), s, (r["acts"] as Array)[int(_h(int(c["i"]), 43 + legs.size()) * (r["acts"] as Array).size()) % (r["acts"] as Array).size()], str(r.get("work", "")), str(r.get("bring", "")), false])
			return Vector2(lp.x, lp.z)
	return at


func tick(day: float, hour: float) -> void:
	if int(floorf(day)) != _day:
		_plan(int(floorf(day)))
	clock_min = floorf(day) * 1440.0 + hour * 60.0
	var t := hour * 60.0
	for c: Dictionary in citizens:
		var legs: Array = c["legs"]
		var j := -1
		for q in legs.size():
			if t >= float(legs[q][0]):
				j = q
		if j < 0:
			c["hid"] = true
			c["leg"] = -1
			c["act"] = "SLEEP"
			continue
		var L: Array = legs[j]
		var path := _path(L[1], L[2])
		var s := (t - float(L[0])) * _pace * (0.92 + 0.16 * _h(int(c["i"]), 51))
		var at := path[-1]
		var dir := Vector2.ZERO
		for q in path.size() - 1:
			var d := path[q].distance_to(path[q + 1])
			if s < d:
				at = path[q].lerp(path[q + 1], s / maxf(d, 0.001))
				dir = path[q + 1] - path[q]
				break
			s -= d
		c["leg"] = j
		c["act"] = L[4]
		c["work"] = L[5]
		var goes := dir != Vector2.ZERO
		c["load"] = L[6] if goes else ""
		c["st"] = 1 if goes else 0
		c["hid"] = not goes and bool(L[7])
		var seat: Dictionary = seats.by_id.get(L[3], {})
		var y: float = _on.call(at.x, at.y) if _on.is_valid() else 0.0
		if not seat.is_empty():
			var lp: Vector3 = seat["lp"]
			y = lerpf(lp.y, y, smoothstep(0.4, 2.6, at.distance_to(Vector2(lp.x, lp.z))))
		c["mv_at"] = zone.global_transform * Vector3(at.x, y, at.y)
		c["dir"] = dir


func citizen_pos(c: Dictionary) -> Dictionary:
	var dir: Vector2 = c.get("dir", Vector2.ZERO)
	var goes := dir != Vector2.ZERO
	var o := {"pos3": c["mv_at"], "yaw": atan2(dir.x, dir.y), "moving": goes, "drawn": not bool(c["hid"]), "outdoor": true, "purpose": c["act"]}
	if not goes and int(c.get("leg", -1)) >= 0:
		var seat: Dictionary = seats.by_id.get((c["legs"] as Array)[int(c["leg"])][3], {})
		if not seat.is_empty():
			o["yaw"] = seat["yaw"]
			if seat["pose"] != "stand":
				o["seat"] = seat["id"]
	return o


## what somebody says who is spoken to: [who it is, what they say], the next thing each time
func describe(c: Dictionary) -> Array:
	var who := str(c["name"]) + (", " + str(c["calling"]) if str(c["calling"]) != "" else "")
	var l: Array = c["says"] if c["says"] is Array else []
	if l.is_empty():
		var hour := fposmod(clock_min / 60.0, 24.0)
		l = _says.get("evening", []) if hour > 17.0 or hour < 5.0 else []
		if l.is_empty():
			l = _says.get(c["act"], _says.get("WORK" if c["act"] in WORKS else "", _says.get("", [])))
	if l.is_empty():
		return [who, ""]
	var k := int(c["turn"])
	c["turn"] = k + 1
	return [who, str(l[(k + int(c["i"]) * (1 if not c["says"] is Array else 0)) % l.size()])]
