extends Node3D
## Darling's residents. darling-people.json (openworld/kyrene-fall/tools/darling-people.js) gives every one of them a home, a trade and a day; `where`
## says where a person is at an hour from that record alone, so the town is the same town whether or not anyone is looking. Those near the eye are
## drawn as themselves (krator/sim_crowd.gd's external pool; a person's face and build are a hash of their id), the rest not at all.
## No goods move with them yet: a hauler's load is his clip's. PLAN-DARLING.md section 5.

const Rooms := preload("res://kyrene_fall/kf_rooms.gd")
const Seats := preload("res://krator/kseats.gd")
const KRand := preload("res://tests/rand/krand.gd")
const DOC := "res://kyrene_fall/darling-people.json"
const R_IN := 72.0
const R_OUT := 88.0
const MOST := 64                            # figures standing at once

static var _doc := {}

var h: Node3D                               # kf_sites
var rooms: RefCounted                       # kf_rooms.gd
var crowd: KratorSimCrowd
var hour := 16.5                            # of the day, 0 to 24
var time_moves := true
var _walks := {}                            # path number -> [points, distance to each]
var _legs := {}                             # "person/entry" -> the whole way of that leg
var _seats := {}                            # piece id -> kseats.gd of its room
var _near := []                             # the people close enough to draw, nearest first
var _undrawn := {}                          # children the crowd made no figure of: their clothes are not in this checkout
var _scan := 0
var _found := []
var _t := 0.0


static func doc() -> Dictionary:
	if _doc.is_empty():
		_doc = JSON.parse_string(FileAccess.get_file_as_string(DOC))
	return _doc


func setup(host: Node3D, r: RefCounted) -> void:
	h = host
	rooms = r
	if not KratorSimCrowd.has_character_pieces():
		push_warning("Darling: no character pieces, so its people are not drawn (core/charactermodels/README.md)")
		return
	crowd = KratorSimCrowd.new()
	crowd.mode = "darling"
	crowd.external_sim_driven = true
	crowd.far_mesh_dist = 24.0
	crowd.cull_dist = R_OUT
	add_child(crowd)


# ---- where a person is ----

## metres a person walks in an hour of the game
static func _speed(p: Dictionary) -> float:
	return float(doc().walk) * float(p.pace)


func _ground(s: float, c: float) -> Vector3:
	var w: Vector2 = h._xz(s, c)
	return Vector3(w.x, h.height(w.x, w.y), w.y)


func _pt(q: Array) -> Vector3:
	if q.size() < 3 or float(q[2]) <= 0.0:
		return _ground(q[0], q[1])
	var w: Vector2 = h._xz(q[0], q[1])
	return Vector3(w.x, h._base + float(q[2]) + 0.09, w.y)


static func _measured(p: PackedVector3Array) -> Array:
	var at := PackedFloat32Array([0.0])
	for i in range(1, p.size()):
		at.append(at[i - 1] + p[i].distance_to(p[i - 1]))
	return [p, at]


## a path of the plan in the scene; the ground is followed every 4 m
func _path(n: int) -> PackedVector3Array:
	if not _walks.has(n):
		var out := PackedVector3Array()
		var L: Array = doc().paths[absi(n) - 1]
		for i in L.size():
			if i > 0 and L[i].size() < 3 and L[i - 1].size() < 3:
				var a := Vector2(L[i - 1][0], L[i - 1][1])
				var b := Vector2(L[i][0], L[i][1])
				var k := int(a.distance_to(b) / 4.0)
				for j in range(1, k + 1):
					var m := a.lerp(b, j / float(k + 1))
					out.append(_ground(m.x, m.y))
			out.append(_pt(L[i]))
		if n < 0:
			out.reverse()
		_walks[n] = out
	return _walks[n]


## from the street to where a stay is: up a piece's steps, through its door and along its room; [] for a stay the path ends at
func _inside(st: Dictionary) -> PackedVector3Array:
	var out := PackedVector3Array()
	if st.k == "yard":
		out.append(_pt(st.at))
	if not st.has("p"):
		return out
	var l: Dictionary = rooms.at.get(st.p, {})
	if l.is_empty():
		return out
	var r: Dictionary = Rooms.doc().rooms[l.key]
	var d: Dictionary = r.door
	var foot := Rooms.world(l, d.stair[0], 0.0, d.stair[1])
	foot.y = maxf(l.y, h.height(foot.x, foot.z)) if not l.has("step") else l.y + 0.1
	for k in range(d.way.size() - 1, -1, -1):
		var e := Rooms.world(l, d.way[k][0], 0.0, d.way[k][1])
		e.y = maxf(l.y, h.height(e.x, e.z))
		out.append(e)
	out.append(foot)
	if d.stair[1] - d.stair[2] > 0.5:                                           # a flight's top tread; its head is 0.3 m further on
		out.append(Rooms.world(l, d.stair[0], d.foot, d.stair[2] + 0.3))
	out.append(Rooms.world(l, d.stair[0], maxf(d.foot, r.floor if r.slab != null else d.foot), d.stair[2]))
	out.append(Rooms.world(l, d.out[0], maxf(d.foot, r.floor if r.slab != null else d.foot), d.out[1]))
	if st.k == "room":
		for q: Array in KratorHamletRooms.layout_for(l.key, l.id).routes[int(st.i)].pts:
			out.append(Rooms.world(l, q[0], r.floor, q[1]))
	return out


## the whole way of one entry of a person's day, from the stay before it
func _leg(n: int, i: int) -> Array:
	var id := n * 16 + i
	if not _legs.has(id):
		var p: Dictionary = doc().people[n]
		var was: Dictionary = doc().stays[int(p.day[(i + p.day.size() - 1) % p.day.size()][1])]
		var to: Dictionary = doc().stays[int(p.day[i][1])]
		var w := PackedVector3Array()
		if p.day[i][1] != p.day[(i + p.day.size() - 1) % p.day.size()][1]:
			if was.k == "beat":                                                 # wherever they had got to, back along it
				w = _back(p, was, fposmod(float(p.day[i][0]) - float(p.day[(i + p.day.size() - 1) % p.day.size()][0]), 24.0) - _leg(n, (i + p.day.size() - 1) % p.day.size())[1][-1] / _speed(p))
			else:
				w = _inside(was)
				w.reverse()
			if int(p.day[i][2]) != 0:
				var way := _path(int(p.day[i][2])).duplicate()
				var side := 0.3 * _u(p, "side") - 0.15                          # people keep a little apart on the same way
				for k in range(1, way.size() - 1):
					var f := (way[k + 1] - way[k - 1]) * Vector3(1, 0, 1)
					way[k] += f.normalized().cross(Vector3.UP) * side
				w.append_array(way)
			w.append_array(_inside(to))
		if w.is_empty():                                                        # nothing walked: they are where they were
			w = _inside(to)
			w = PackedVector3Array([w[-1] if not w.is_empty() else _leg(n, (i + p.day.size() - 1) % p.day.size())[0][-1]])
		_legs[id] = _measured(w)
	return _legs[id]


static func _u(p: Dictionary, salt: String) -> float:
	return KRand.unit(KRand.child(5190, p.id + "/" + salt))


## the point `d` metres along a measured way: [position, yaw]
static func _along(w: Array, d: float) -> Array:
	var at: PackedFloat32Array = w[1]
	var i := clampi(at.bsearch(d), 1, at.size() - 1)
	var a: Vector3 = w[0][i - 1]
	var b: Vector3 = w[0][i]
	var k := i
	while (b - a).length_squared() < 0.01 and k < at.size() - 1:
		k += 1
		b = w[0][k]
	return [a.lerp(w[0][i], clampf((d - at[i - 1]) / maxf(at[i] - at[i - 1], 1e-4), 0.0, 1.0)), atan2(b.x - a.x, b.z - a.z)]


## person n at hour t: {pos, yaw, moving, clip, seen: is there anyone to see, indoors: the piece they are in or ""}
func where(n: int, t: float) -> Dictionary:
	var p: Dictionary = doc().people[n]
	var i: int = p.day.size() - 1                                               # before the first entry, yesterday's last
	for k in p.day.size():
		if float(p.day[k][0]) <= t:
			i = k
	var gone := fposmod(t - float(p.day[i][0]), 24.0)
	if t < float(p.day[0][0]):
		gone = t + 24.0 - float(p.day[i][0])
	var st: Dictionary = doc().stays[int(p.day[i][1])]
	var leg := _leg(n, i)
	var long: float = leg[1][-1]
	var d := gone * _speed(p)
	if d < long:
		var q := _along(leg, d)
		var was: Dictionary = doc().stays[int(p.day[(i + p.day.size() - 1) % p.day.size()][1])]
		return {"pos": q[0], "yaw": q[1], "moving": true, "clip": "walk", "seen": not ((st.k == "away" and long - d < 1.0) or (was.k == "away" and d < 1.0)), "indoors": ""}
	return _stay(p, st, gone - long / _speed(p), leg)


func _stay(p: Dictionary, st: Dictionary, since: float, leg: Array) -> Dictionary:
	var end: Vector3 = leg[0][-1] if leg[0].size() > 0 else Vector3.ZERO
	match st.k:
		"away", "shut":
			return {"pos": end, "yaw": 0.0, "moving": false, "clip": "idle", "seen": false, "indoors": st.get("p", "")}
		"yard":
			var f: Vector2 = h._xz(st.f[0], st.f[1])
			return {"pos": _pt(st.at), "yaw": atan2(f.x, f.y), "moving": false, "clip": st.clip, "seen": true, "indoors": ""}
		"beat":
			return _beat(p, st, since)
	var l: Dictionary = rooms.at[st.p]
	var way: Dictionary = KratorHamletRooms.layout_for(l.key, l.id).routes[int(st.i)]
	var out := {"pos": end if leg[0].size() > 0 else Rooms.world(l, way.pts[-1][0], Rooms.doc().rooms[l.key].floor, way.pts[-1][1]), "moving": false, "seen": true, "indoors": st.p}
	var at := Rooms.world(l, way.at[0], way.at[1], way.at[2])
	if way.act == "sleep":
		return _lie(out, st, way, l, at)
	if way.act == "sit":
		var s := _seats_of(l)
		var id := "%s/%d" % [st.p, int(st.i)]
		if s.has(id):
			out.merge(s.all.frame(s[id], ["relax", "eat", "social"][int(3.0 * _u(p, "sit"))], maxf(0.0, since) * 180.0), true)
			out.erase("once")
			return out
	out.yaw = atan2(at.x - out.pos.x, at.z - out.pos.z)
	out.clip = _use(way.to, p)
	return out


## what is done at a piece of furniture
static func _use(key: String, p: Dictionary) -> String:
	for q in [["bellows", "forge_pump_bellows"], ["anvil", "hammer_anvil"], ["counter", "ual_pickup_table"], ["hearth", "cook_stir"], ["stove", "cook_stir"], ["mortar", "cook_stir"], ["quern", "cook_stir"]]:
		if key.contains(q[0]):
			return q[1]
	if p.job == "assessor":
		return "hold_astrolabe_sight"
	return ["ual_pickup_table", "craft_bench", "ual_talk"][int(3.0 * _u(p, "use"))]


## to and fro: stood at one end, walked to the other, stood there, and back
func _beat(p: Dictionary, st: Dictionary, since: float) -> Dictionary:
	var w := _measured(_path(int(st.to)))
	var go: float = w[1][-1] / _speed(p)
	var t := fposmod(since, 2.0 * (go + float(st.rest)))
	for side in 2:
		if t < float(st.rest):
			var e := _along(w, 0.0 if side == 0 else w[1][-1])
			return {"pos": e[0], "yaw": e[1] + (PI if side == 0 else 0.0), "moving": false, "clip": st.a if side == 0 else st.b, "seen": true, "indoors": ""}
		t -= float(st.rest)
		if t < go:
			var q := _along(w, t * _speed(p) if side == 0 else w[1][-1] - t * _speed(p))
			return {"pos": q[0], "yaw": q[1] + (0.0 if side == 0 else PI), "moving": true, "clip": st.out if side == 0 else st.back, "seen": true, "indoors": ""}
		t -= go
	return {}


func _back(p: Dictionary, st: Dictionary, since: float) -> PackedVector3Array:
	var way := _path(int(st.to))
	var at: Vector3 = _beat(p, st, since).pos
	var out := PackedVector3Array([at])
	var best := 0
	var off := INF
	for i in way.size() - 1:
		var d := at.distance_to(Geometry3D.get_closest_point_to_segment(at, way[i], way[i + 1]))
		if d < off:
			off = d
			best = i
	for i in range(best, -1, -1):
		out.append(way[i])
	return out


## lying on a bed: along it, head to its head, each on their own half
func _lie(out: Dictionary, st: Dictionary, way: Dictionary, l: Dictionary, at: Vector3) -> Dictionary:
	var ry: float = l.ry + float(way.at[3])
	var wide: float = way.at[4]
	var deep: float = way.at[6]
	if wide > deep:                                                             # a bed laid along the wall
		ry += PI * 0.5
		wide = deep
	var b := Basis(Vector3.UP, ry)
	out.pos = at + b * Vector3(float(st.get("side", 0)) * wide * 0.23, _top(way), 0.0)
	out.yaw = ry
	out.clip = "sleep"
	return out


static func _top(way: Dictionary) -> float:
	return minf(float(way.at[5]), 0.46)


func _seats_of(l: Dictionary) -> Dictionary:
	if not _seats.has(l.id):
		var s := Seats.new()
		var got := {"all": s}
		var L: Dictionary = KratorHamletRooms.layout_for(l.key, l.id)
		var first := {}
		for q: Dictionary in L.pieces:
			var from: int = s.seats.size()
			s.add_piece(q.key, Rooms.world(l, q.x, q.y, q.z), l.ry + float(q.ry), Vector3(q.w, q.h, q.d), l.id)
			if s.seats.size() > from:
				first["%.3f,%.3f" % [q.x, q.z]] = s.seats[from].id
		s.link()
		for i in L.routes.size():
			var k := "%.3f,%.3f" % [L.routes[i].at[0], L.routes[i].at[2]]
			if L.routes[i].act == "sit" and first.has(k):
				got["%s/%d" % [l.id, i]] = first[k]
		_seats[l.id] = got
	return _seats[l.id]


# ---- drawing those near the eye ----

func step(dt: float, eye: Vector3) -> void:
	if time_moves:
		hour = fposmod(hour + dt * KGamePace.game_min_per_s() / 60.0, 24.0)
	if crowd == null:
		return
	var all: Array = doc().people
	for k in 220:                                                               # the town is looked over a part at a time: all of it in nine frames
		var w := where(_scan, hour)
		if w.seen and not _undrawn.has(_scan):
			var d: float = eye.distance_to(w.pos)
			if d < R_OUT:
				_found.append([d, _scan])
		_scan += 1
		if _scan >= all.size():
			_take()
			break
	_draw(dt, eye)


## the nearest of those found become the ones drawn; one new figure a call
func _take() -> void:
	_scan = 0
	_found.sort()
	_near = _found.slice(0, MOST)
	_found = []


func _slot(n: int) -> int:
	for i in crowd.npcs.size():
		if int(crowd.npcs[i].who) == n:
			return i
	return -1


func _draw(dt: float, eye: Vector3) -> void:
	var on := {}
	var fresh := 1
	for q: Array in _near:
		var i := _slot(q[1])
		if i < 0:
			if fresh <= 0 or _undrawn.has(q[1]) or (q[0] > R_IN and crowd.npcs.size() >= MOST):
				continue
			fresh -= 1
			i = _embody(q[1])
			if i < 0:
				continue
		var e: Dictionary = crowd.npcs[i]
		var w := where(q[1], hour)
		e.world_pos = w.pos
		e.yaw = w.yaw
		e.moving = w.moving
		e.idle_clip = w.clip if not w.moving else e.idle_clip
		e.move_clip = w.clip if w.moving else "walk"
		if w.seen:
			on[i] = n_id(q[1])
	crowd.step_external_pool(dt, eye, on)
	if crowd.npcs.size() > MOST:                                                # the one longest out of sight makes room
		for i in crowd.npcs.size():
			if not on.has(i):
				crowd.npcs[i].actor.queue_free()
				crowd.npcs.remove_at(i)
				break


static func n_id(n: int) -> String:
	return doc().people[n].id


## a body for person n: its place in crowd.npcs, or -1 for a child who cannot be dressed (KratorSimCrowd.child_dressed)
func _embody(n: int) -> int:
	var p: Dictionary = doc().people[n]
	var spec := {"id": p.id, "seed": KRand.child(5190, p.id) & 0x3fffffff, "people": "yuni", "tier": p.tier if p.tier != "child" else "peasant",
		"body": "mpfb_male" if p.sex == "m" else "mpfb_female", "label": "%s, %s" % [p.name, "%d years old" % int(p.age) if p.job == "child" else String(p.job)],
		"talk_name": p.name, "allow_outfit_weapons": p.job == "ranger", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
	if int(p.age) < 13:
		spec.age = float(p.age)
	var e := crowd._instantiate_npc(spec)
	if e.is_empty():
		_undrawn[n] = true
		return -1
	e.who = n
	e.exact_y = true
	return crowd.npcs.size() - 1


## everyone who should be in sight, there at once (a shot, a test)
func settle(eye: Vector3) -> void:
	var was := time_moves
	time_moves = false
	_scan = 0
	_found = []
	for k in 10:
		step(0.0, eye)
	for k in MOST:
		_draw(0.05, eye)
	time_moves = was
