extends RefCounted
## Places to stand, each for one person: beside the furniture and the houses, not in them, and never on somebody else's
## spot. Esper's slot claim and stand clash (esper/es_sim_layer.gd) as plain data, one of these for a whole town.
##
##   const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")
##   var places := KTownStanding.new()
##   places.block(at, yaw, dims)                        # what nobody stands in: a bench, a stall, a house
##   places.block_routes(convoys, porters, terrain_h)   # nor in the way of the caravans and the porters
##   var sat := places.hold_posts(named, seats)         # the posts of those who have one, and the spots in front of the seats
##   c["social_pos"] = places.stand(bench, floor_at)    # the free place nearest to the bench, and his from now on
##   c["refuge_pos"] = places.stand(square, floor_at, KTownStanding.BELL)     # and one to go to when the refuge bell rings
##   places.give_work(citizens, floors)                 # a way of his own beside where he works, for everybody, to go to and fro on
##   var spot := places.perch(near, yaw, floors)        # the nearest place with room for a flyer: whoever puts it there blocks it
##
## `floor_at`: Callable(x, z) -> how high the floor is there, NAN where nobody can stand (a wall, a step). The same one
## each time a place is asked for: what lies nearer than the last one given is not looked at again. `floors`: krator/kfloor.gd,
## or whatever answers its three questions.
## Who asks first stands nearest. Deterministic: no draws. Plain data; nothing here touches a node.

const KSeats := preload("res://krator/kseats.gd")
const KTownCaravan := preload("res://krator/sim/town/ktown_caravan.gd")
const APART := 0.9          # metres from one who stands to the next
const CLEAR := 0.35         # and to what he stands beside: half a body's breadth and a hand
const TALL := 1.8           # of the air above the floor he has as much; higher up is another floor, or a roof
const STEP := 0.3           # how finely the ground round a place is looked over
const TURN := 2.39996       # the golden angle: a spiral of such turns covers the ground evenly
const LOOKS := 20000        # and so many spots of it reach 42 m out; past that there is no place
const CELL := 4.0           # the grid the blocks are kept in
const PACE := 4.2           # how far he goes to and fro who works: he is there, and back, long before he turns round
const PARTS := 6            # his way is looked over in so many parts, none longer than APART: no two ways cross unseen
const LEVEL := 0.15         # and the floor is as level along it
const TURNS := [0.0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1, 2.8, -2.8]      # which way he can go, from straight out
const NONE := []
const DAY := 1              # when a spot is somebody's: while people work,
const MEET := 2             # while they meet, at lunch and in the evening (and who works then has his way at both times),
const BELL := 4             # and while the refuge bell rings, which calls everybody away from both;
const ALWAYS := DAY | MEET | BELL      # a post
const MOUNT := Vector3(9.6, 3.0, 9.6)       # the room a beast takes, with its wings, whichever way it stands
const FLYER := Vector3(9.6, 3.0, 7.6)       # and one with its wings out, if it is known which way it stands
const BEAST := Vector3(3.0, 4.0, 7.4)       # and on the road, with its load: the longcrawler is the broadest and the longest, the mammoth the highest
const ROUND := Vector3(8.0, 4.0, 8.0)       # and where it turns round
const PORTER := Vector3(2.0 * (APART - CLEAR), TALL, 2.0 * (APART - CLEAR))
const AT_SEAT := 1.0        # as near to a seat as a post that is meant to be on it: a bench's middle is half a metre from its seats

var _held := {}             # Vector2i (cells of APART) -> the spots in it that are somebody's, and when: [Vector3, DAY | MEET | BELL]
var _blocks := {}           # Vector2i (cells of CELL) -> the blocks that reach into it
var _looked := {}           # a place asked for, and when -> how many spots of the spiral round it are looked at


## nobody stands in this: `dims` broad, high and deep, its foot's middle at `at`. In a `route` nobody sits either (hold_posts)
func block(at: Vector3, yaw: float, dims: Vector3, route := false) -> void:
	var half := Vector2(dims.x, dims.z) * 0.5 + Vector2(CLEAR, CLEAR)
	var b := {"at": Vector2(at.x, at.z), "yaw": yaw, "half": half, "foot": at.y, "top": at.y + dims.y, "route": route}
	var r := half.length()
	for i: int in range(floori((at.x - r) / CELL), floori((at.x + r) / CELL) + 1):
		for j: int in range(floori((at.z - r) / CELL), floori((at.z + r) / CELL) + 1):
			(_blocks.get_or_add(Vector2i(i, j), []) as Array).append(b)


## the beasts kept in a town ("ground_beasts" of its fauna_stations): a mount stands on its spot, any other strolls round its own
func block_beasts(beasts: Array[Dictionary]) -> void:
	for b: Dictionary in beasts:
		block(b["home_pos"], b["home_yaw"], MOUNT if b["mountable"] or b["fixed_deck"] else Vector3(12.0, 3.0, 12.0))


## the shafts of a town's lifts ("lifts" of its layout), each with its counterweight's
func block_lifts(lifts: Array[Dictionary]) -> void:
	for l: Dictionary in lifts:
		block(Vector3(l["x"], l["y0"], l["z"]), 0.0, Vector3(7.4, l["y_top"] - l["y0"] + 2.0, 7.4))


## where a band pitches its two tents, now or later, and where it ties its beast. (The largest reaches 6 m from its middle; the second stands
## beside it, 5.8 m to the left)
func block_camp(at: Vector3, yaw: float, tether: Vector3) -> void:
	block(at + Vector3(-2.3, 0.0, 0.0).rotated(Vector3.UP, yaw), yaw, Vector3(16.6, 4.0, 12.0))
	block(tether, yaw, MOUNT)


## -> the place nearest to `near` for a flyer that stands turned by `yaw`: a floor under all of its room (FLYER), as high as at `near`, and
## nothing and nobody in it. `near` itself if there is none for 21 m
func perch(near: Vector3, yaw: float, floors: Object) -> Vector3:
	for n: int in range(LOOKS):
		var out := Vector2.from_angle(n * TURN) * (STEP / 2.0 * sqrt(n))          # (on a small deck there is no more than a hand's breadth to spare)
		var p := near + Vector3(out.x, 0.0, out.y)
		if _has_room(p, yaw, floors):
			return p
	return near


func _has_room(at: Vector3, yaw: float, floors: Object) -> bool:
	var n := Vector2i(ceili(FLYER.x / APART), ceili(FLYER.z / APART))         # (squares; the middle of each is looked at)
	var edge := Vector2(FLYER.x - FLYER.x / n.x, FLYER.z - FLYER.z / n.y) / 2.0
	for i: int in n.x:
		var side := lerpf(-edge.x, edge.x, i / (n.x - 1.0))
		for k: int in n.y:
			if not is_free(at + Vector3(side, 0.0, lerpf(-edge.y, edge.y, k / (n.y - 1.0))).rotated(Vector3.UP, yaw)):
				return false
	for i: int in n.x:
		var side := lerpf(-edge.x, edge.x, i / (n.x - 1.0))
		var a := at + Vector3(side, 0.0, -edge.y).rotated(Vector3.UP, yaw)
		var b := at + Vector3(side, 0.0, edge.y).rotated(Vector3.UP, yaw)
		if not floors.clear(a, b) or not absf(floors.at(a.x, a.z, a.y) - a.y) < LEVEL or not absf(floors.at(b.x, b.z, b.y) - b.y) < LEVEL:
			return false
	return true


## the ways of a town's caravans ("convoys" of its sim layer, over ground as high as `height`(x, z)) and of its porters, who come along day and
## night and stop for nobody
func block_routes(caravans: Array[Dictionary], porters: Array[Dictionary], height: Callable) -> void:
	for c: Dictionary in caravans:
		var last := -CELL                             # (every 4 m of the road, and every quarter as they swing through a bend, with 10 cm more round them)
		var looked := Vector2.ZERO
		for k: int in ceili(c["len"] * 4.0) + 1:
			var s: float = minf(k / 4.0, c["len"])
			var on := KTownCaravan.at(c, s)
			var p: Vector2 = on["pos"]
			var way: Vector2 = on["dir"]
			var next: Vector2 = KTownCaravan.at(c, minf(s + 0.25, c["len"]))["dir"]
			var swings := absf(way.angle_to(looked)) >= 0.03 or absf(way.angle_to(next)) >= 0.03          # (or it is about to)
			if s - last < CELL and s < c["len"] and not swings:
				continue
			last = s
			looked = way
			var h0: float = height.call(p.x - way.x * CELL / 2.0, p.y - way.y * CELL / 2.0)
			var h1: float = height.call(p.x + way.x * CELL / 2.0, p.y + way.y * CELL / 2.0)
			block(Vector3(p.x, minf(h0, h1), p.y), atan2(way.x, way.y), BEAST + Vector3(0.2 if swings else 0.0, absf(h1 - h0), 0.2 if swings else 0.0), true)
		for p: Vector2 in KTownCaravan.turn_spots(c):
			block(Vector3(p.x, height.call(p.x, p.y), p.y), 0.0, ROUND, true)
	var paths := {}
	for p: Dictionary in porters:
		paths[p["path"]] = true                       # (many have the same)
	for path: PackedVector3Array in paths:
		_block_line(path, PORTER)


## the way of a porter along this line: he turns round on the spot at the bends, and half of him reaches beyond them
func _block_line(line: PackedVector3Array, dims: Vector3) -> void:
	for i: int in range(1, line.size()):
		var way := line[i] - line[i - 1]
		var far := Vector2(way.x, way.z).length()
		if far < 0.1:                                 # (up or down a lift)
			continue
		var parts := ceili(maxf(far / CELL, absf(way.y)))
		var rise := absf(way.y) / parts
		for k: int in parts:
			var at := line[i - 1] + way * ((k + 0.5) / parts)
			block(at - Vector3(0.0, rise / 2.0, 0.0), atan2(way.x, way.z), Vector3(dims.x, dims.y + rise, far / parts + dims.z), true)


## this spot is somebody's
func hold(p: Vector3, when := ALWAYS) -> void:
	(_held.get_or_add(_cell(p), []) as Array).append([p, when])


## something stands here, or comes along here: a piece, a house, a beast, a caravan's way
func in_the_way(p: Vector3) -> bool:
	return _blocked(p)


func is_free(p: Vector3, when := ALWAYS) -> bool:
	if _blocked(p):
		return false
	var k := _cell(p)
	for i: int in range(k.x - 1, k.x + 2):
		for j: int in range(k.y - 1, k.y + 2):
			for h: Array in _held.get(Vector2i(i, j), NONE):
				var o: Vector3 = h[0]
				if h[1] & when and Vector2(o.x - p.x, o.z - p.z).length() < APART and absf(o.y - p.y) < TALL:
					return false
	return true


## what is somebody's before anybody asks for a place: the spot in front of every seat, and everybody's "duty_pos" who has a post. Whose post
## is on a seat gets that seat, and its place and yaw for a post -> {his id: the seat (KSeats.take)}. A seat in the way of a caravan or a porter
## is nobody's any more: the routes are blocked first
func hold_posts(people: Array[Dictionary], seats: KSeats) -> Dictionary:
	var sat := {}
	for s: Dictionary in seats.seats.duplicate():
		var front := seats.stand_spot(s["id"])
		if _blocked(s["at"], true) or _blocked(front, true):
			seats.remove(s["id"])
		else:
			hold(front)
	for p: Dictionary in people:
		var seat := seats.take(p["id"], "social", p["duty_pos"], AT_SEAT)
		if seat:
			sat[p["id"]] = seat
			p["duty_pos"] = seat["pos"]
			p["duty_yaw"] = seat["yaw"]
		hold(p["duty_pos"])
	return sat


## -> the free place nearest to `near` to meet the others at, or to be at when the bell rings, held from now on; `near` itself if there is
## none for 42 m
func stand(near: Vector3, floor_at: Callable, when := MEET) -> Vector3:
	var key := Vector4(near.x, near.y, near.z, when)
	for n: int in range(_looked.get(key, 0), LOOKS):
		var out := Vector2.from_angle(n * TURN) * (STEP * sqrt(n))
		var p := near + Vector3(out.x, 0.0, out.y)
		if not is_free(p, when):            # (at once, as if the floor were level: to ask for the floor takes twenty times as long)
			continue
		p.y = floor_at.call(p.x, p.z)
		if not is_nan(p.y) and is_free(p, when):
			_looked[key] = n + 1
			hold(p, when)
			return p
	return near


## everybody's work, once all have their places to meet the others: "work_pos" is where it is, and becomes the near end of a way of his own
## there, "work_pos_b" the far end. By day it may lead over the places where people meet; whoever does not have the first shift works while
## the others meet, and keeps clear of them
func give_work(people: Array[Dictionary], floors: Object) -> void:
	for c: Dictionary in people:
		var way := pace(c["work_pos"], floors, DAY if c["shift"] == 0 else DAY | MEET)
		c["work_pos"] = way[0]
		c["work_pos_b"] = way[1]
		c["pos"] = way[0]
		c["yaw"] = atan2(way[0].x - way[1].x, way[0].z - way[1].z)          # (he faces his work)


## -> [the near end, the far end] of the free way nearest to `near`, held from now on: PACE long, straight, away from `near` or as nearly so as
## can be, with a floor and nothing and nobody on it. `near` twice if there is none for 42 m
func pace(near: Vector3, floors: Object, when := ALWAYS) -> Array[Vector3]:
	var key := Vector4(near.x, near.y, near.z, when)
	for n: int in range(_looked.get(key, 0), LOOKS / 4):
		var out := Vector2.from_angle(n * TURN)
		var a := near + Vector3(out.x, 0.0, out.y) * (STEP * 2.0 * sqrt(n))
		if not is_free(a, when):
			continue
		a.y = floors.room(a.x, a.z, near.y)
		if is_nan(a.y) or not is_free(a, when):
			continue
		for turn: float in TURNS:
			var way := _way(a, out.rotated(turn) * PACE, floors, when)
			if not way.is_empty():
				for p: Vector3 in way:
					hold(p, when)
				_looked[key] = n + 1
				return [a, way[PARTS]]
	_looked[key] = LOOKS
	return [near, near]


## the spots of the way from `a` that far; none if he cannot go there
func _way(a: Vector3, to: Vector2, floors: Object, when: int) -> Array[Vector3]:
	var b := a + Vector3(to.x, 0.0, to.y)
	if not is_free(b, when):
		return []
	b.y = floors.at(b.x, b.z, a.y)
	if is_nan(b.y):
		return []
	var way: Array[Vector3] = [a]
	for i: int in range(1, PARTS + 1):
		var p := a.lerp(b, float(i) / PARTS)
		if not is_free(p, when) or not absf(floors.at(p.x, p.z, p.y) - p.y) < LEVEL:      # (NAN is not less either)
			return []
		way.append(p)
	if not floors.clear(a, b):
		return []
	return way


func _blocked(p: Vector3, by_a_route := false) -> bool:
	for b: Dictionary in _blocks.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), NONE):
		var q := (Vector2(p.x, p.z) - (b["at"] as Vector2)).rotated(b["yaw"])
		if absf(q.x) < b["half"].x and absf(q.y) < b["half"].y and p.y < b["top"] and p.y + TALL > b["foot"] and (b["route"] or not by_a_route):
			return true
	return false


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / APART), floori(p.z / APART))
