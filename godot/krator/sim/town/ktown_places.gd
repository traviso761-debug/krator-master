extends RefCounted
## Places to stand, each for one person: beside the furniture and the houses, not in them, and never on somebody else's
## spot. Esper's slot claim and stand clash (esper/es_sim_layer.gd) as plain data, one of these for a whole town.
##
##   const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
##   var places := KTownPlaces.new()
##   places.block(at, yaw, dims)                        # what nobody stands in: a bench, a stall, a house
##   var sat := places.hold_posts(named, seats)         # the posts of those who have one, and the spots in front of the seats
##   c["social_pos"] = places.stand(bench, floor_at)    # the free place nearest to the bench, and his from now on
##
## `floor_at`: Callable(x, z) -> how high the floor is there, NAN where nobody can stand (a wall, a step). The same one
## each time a place is asked for: what lies nearer than the last one given is not looked at again.
## Who asks first stands nearest. Deterministic: no draws. Plain data; nothing here touches a node.

const KSeats := preload("res://krator/kseats.gd")
const APART := 0.9          # metres from one who stands to the next
const CLEAR := 0.35         # and to what he stands beside: half a body's breadth and a hand
const TALL := 1.8           # of the air above the floor he has as much; higher up is another floor, or a roof
const STEP := 0.3           # how finely the ground round a place is looked over
const TURN := 2.39996       # the golden angle: a spiral of such turns covers the ground evenly
const LOOKS := 20000        # and so many spots of it reach 42 m out; past that there is no place
const CELL := 4.0           # the grid the blocks are kept in
const AT_SEAT := 1.0        # as near to a seat as a post that is meant to be on it: a bench's middle is half a metre from its seats

var _held := {}             # Vector2i (cells of APART) -> the spots in it that are somebody's
var _blocks := {}           # Vector2i (cells of CELL) -> the blocks that reach into it
var _looked := {}           # a place asked for -> how many spots of the spiral round it are looked at


## nobody stands in this: `dims` broad, high and deep, its foot's middle at `at`
func block(at: Vector3, yaw: float, dims: Vector3) -> void:
	var half := Vector2(dims.x, dims.z) * 0.5 + Vector2(CLEAR, CLEAR)
	var b := {"at": Vector2(at.x, at.z), "yaw": yaw, "half": half, "foot": at.y, "top": at.y + dims.y}
	var r := half.length()
	for i: int in range(floori((at.x - r) / CELL), floori((at.x + r) / CELL) + 1):
		for j: int in range(floori((at.z - r) / CELL), floori((at.z + r) / CELL) + 1):
			(_blocks.get_or_add(Vector2i(i, j), []) as Array).append(b)


## this spot is somebody's
func hold(p: Vector3) -> void:
	(_held.get_or_add(_cell(p), []) as Array).append(p)


func is_free(p: Vector3) -> bool:
	for b: Dictionary in _blocks.get(Vector2i(floori(p.x / CELL), floori(p.z / CELL)), []):
		var q := (Vector2(p.x, p.z) - (b["at"] as Vector2)).rotated(b["yaw"])
		if absf(q.x) < b["half"].x and absf(q.y) < b["half"].y and p.y < b["top"] and p.y + TALL > b["foot"]:
			return false
	var k := _cell(p)
	for i: int in range(k.x - 1, k.x + 2):
		for j: int in range(k.y - 1, k.y + 2):
			for o: Vector3 in _held.get(Vector2i(i, j), []):
				if Vector2(o.x - p.x, o.z - p.z).length() < APART and absf(o.y - p.y) < TALL:
					return false
	return true


## what is somebody's before anybody asks for a place: the spot in front of every seat, and everybody's "duty_pos" who has a post. Whose post
## is on a seat gets that seat, and its place and yaw for a post -> {his id: the seat (KSeats.take)}
func hold_posts(people: Array[Dictionary], seats: KSeats) -> Dictionary:
	var sat := {}
	for s: Dictionary in seats.seats:
		hold(seats.stand_spot(s["id"]))
	for p: Dictionary in people:
		var seat := seats.take(p["id"], "social", p["duty_pos"], AT_SEAT)
		if seat:
			sat[p["id"]] = seat
			p["duty_pos"] = seat["pos"]
			p["duty_yaw"] = seat["yaw"]
		hold(p["duty_pos"])
	return sat


## -> the free place nearest to `near`, held from now on; `near` itself if there is none for 42 m
func stand(near: Vector3, floor_at: Callable) -> Vector3:
	for n: int in range(_looked.get(near, 0), LOOKS):
		var out := Vector2.from_angle(n * TURN) * (STEP * sqrt(n))
		var p := near + Vector3(out.x, 0.0, out.y)
		if not is_free(p):                  # (at once, as if the floor were level: to ask for the floor takes twenty times as long)
			continue
		p.y = floor_at.call(p.x, p.z)
		if not is_nan(p.y) and is_free(p):
			_looked[near] = n + 1
			hold(p)
			return p
	return near


func _cell(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / APART), floori(p.z / APART))
