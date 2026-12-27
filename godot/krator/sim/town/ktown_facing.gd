extends RefCounted
## ktown_facing.gd -- which way the people who stand about a town look: at what they are at (a stall, a trough, the rows of a
## field), or at whom they are with. A heading is a figure's rotation.y (0 looks down +z), a position is on the ground (x, z).
## Nobody is moved.
##
## The host makes one of these with its table of what there is to look at, by a lot's key or a place's kind, in the lot's own
## frame (u along its front, v out through it). An entry is a list of things:
##   [u, v]              one at a point (a well head, a heap)
##   [u0, v0, u1, v1]    one along a line (a trough, a stall, the edge of a quay)
## or, for ground worked in rows, the angle from the way the front faces to the rows. What is laid at a place (its "containers")
## is looked at too. A place may name one point of the world instead ("look": what a line of guards stands up to, a ship at its
## berth), and one with nothing in it is looked at in its middle (its "centre", or its "door" where it has none). Then
##   when somebody is sent somewhere:  c["face"] = facing.at(place, spot, seed, act)     the heading they take there alone
##   each drawn frame:                 facing.stand(...) for every body that stands, then facing.turn(...) once

const COMPANY := ["SOCIALIZE", "PLAY", "RELAX", "COOL_OFF", "EAT", "DRINK", "FEAST", "MEET", "WAIT"]   # what is done with others
const BUY := ["BUY", "DOLE"]                                                                            # and with who sells, at a market
## what somebody is at a place for (a bit), and whom there they look to: those there for company to one another and to who sells, a seller
## to who comes to buy or to talk (not to the next seller), a buyer to the seller; all others to nobody
const WITH := 1
const SELLS := 2
const BUYS := 4
const LOOK_TO := {0: 0, WITH: WITH | SELLS, SELLS: WITH | BUYS, BUYS: SELLS}
const NEAR := 4.0           # metres: nobody further off than this is company
const SAME := 0.3           # two people nearer than this stand on one spot
const FEET := 0.4           # a thing nearer than this is underfoot, and gives no direction
const LOOK_EVERY := 16      # frames between one look round at who is by and the next
const TURN := 5.0           # how fast a body comes round: this share of what is left of its turn, a second

var table := {}
var _things := {}           # place id -> what is in it, in the world, two points a thing
var _here := {}             # place id -> {slot: (x, z, what for)}: who is there this frame
var _stand := {}            # slot -> [the heading they have of their own, place id]: who stands this frame
var _seen := {}             # slot -> [place id, own heading, (x, z, what for), the heading taken] at the last look round
var _who := {}              # slot -> who had that body in the last frame
var _frame := 0


func _init(p_table: Dictionary = {}) -> void:
	table = p_table


## the heading of somebody at a spot of a place, nobody else by: one who works in rows along them, half of them each way; all others
## to the nearest thing there. With nothing to turn to, any way (the seed's)
func at(p: Dictionary, spot: Vector2, seed: int, act: String) -> float:
	var what: Variant = table.get(str(p.get("key", "")), table.get(str(p.get("kind", "")), []))
	if what is float and act == "WORK":
		return float((p.get("lot", p) as Dictionary).get("ry", 0.0)) + float(what) + PI * float(posmod(seed, 2))
	var lines := PackedVector2Array([p["look"], p["look"]]) if p.has("look") else _laid(p, what)
	var way := Vector2.INF
	for k in range(0, lines.size(), 2):
		var to := Geometry2D.get_closest_point_to_segment(spot, lines[k], lines[k + 1]) - spot
		if to.length() >= FEET and to.length() < way.length():
			way = to
	if p.has("look") and not way.is_finite():                                     # (who stands on that very point looks the way the others do)
		way = p["look"] - (p["centre"] if p.has("centre") else p["door"])
	return atan2(way.x, way.y) if way.is_finite() and way.length() >= FEET else deg_to_rad(float(posmod(seed, 360)))


## what there is in a place, in the world (worked out once)
func _laid(p: Dictionary, what: Variant) -> PackedVector2Array:
	var id := str(p["id"])
	if not _things.has(id):
		var lot: Dictionary = p.get("lot", {})
		var mid: Vector2 = p["centre"] if p.has("centre") else p["door"]
		var o := Vector2(float(lot["x"]), float(lot["z"])) if lot.has("x") else mid
		var ry := float(lot.get("ry", p.get("ry", 0.0)))
		var out := PackedVector2Array()
		if what is Array:
			for t: Array in what:
				out.append(o + Vector2(t[0], t[1]).rotated(-ry))
				out.append(o + Vector2(t[-2], t[-1]).rotated(-ry))
		for r: Dictionary in p.get("containers", []):
			var q := Vector2(float(r["x"]), float(r["z"]))
			out.append_array([q, q])
		_things[id] = out if not out.is_empty() else PackedVector2Array([mid, mid])
	return _things[id]


## the heading of a path's first leg from corner i on that goes anywhere: for one who waits on it, or to set off
static func leg(path: Array, i: int, otherwise: float) -> float:
	for k in range(i, path.size() - 1):
		var d: Vector2 = path[k + 1] - path[k]
		if d.length() > 0.01:
			return atan2(d.x, d.y)
	return otherwise


## a body that stands this frame: its own heading, and the place, the spot and the act it is there for (the place {} for one on the way)
func stand(slot: int, own: float, p: Dictionary, spot: Vector2, act: String) -> void:
	_stand[slot] = [own, str(p.get("id", ""))]
	if not p.is_empty():
		here(slot, p, spot, act)


## somebody at a place, for the others there to look at: `stand` says it for those who stand, the host for those who sit
func here(slot: int, p: Dictionary, spot: Vector2, act: String) -> void:
	var kind := str(p["kind"])
	var what_for := 0
	if COMPANY.has(act):
		what_for = WITH if not (act == "DRINK" and kind == "well") else 0        # (at a well one looks to the water)
	elif kind == "market":
		what_for = SELLS if act == "WORK" else BUYS if BUY.has(act) else 0
	(_here.get_or_add(str(p["id"]), {}) as Dictionary)[slot] = Vector3(spot.x, spot.y, what_for)


## all of this frame's bodies are in: each that stands comes round to what it looks at, on its entry of the crowd ("yaw"). At once when
## somebody else has just been given the body; not at all while the player talks to them (the crowd turns them to the player)
func turn(npcs: Array, who: Dictionary, dt: float) -> void:
	_frame += 1
	for slot: int in _stand:
		var e: Dictionary = npcs[slot]
		var to := _look(slot)
		var off := angle_difference(float(e["yaw"]), to)
		if _who.get(slot) != who.get(slot):
			e["yaw"] = to
		elif not bool(e.get("talking", false)):
			e["yaw"] = to if absf(off) < 0.01 else float(e["yaw"]) + off * minf(dt * TURN, 1.0)
	_who = who
	_stand.clear()
	_here.clear()


func _look(slot: int) -> float:
	var own: float = _stand[slot][0]
	var id: String = _stand[slot][1]
	if id == "":
		return own
	var me: Vector3 = _here[id][slot]
	var was: Array = _seen.get(slot, [])
	if (_frame + slot) % LOOK_EVERY == 0 or was.is_empty() or was[0] != id or was[1] != own or was[2] != me:
		was = [id, own, me, _among(slot, me, _here[id], own)]
		_seen[slot] = was
	return was[3]


## the heading of somebody among those who are there: to those by them whom they look to, the nearer the more, and to the nearest where
## they stand on all sides. Several on one spot are fanned out from it, so that no two bodies are in one pose
func _among(slot: int, me: Vector3, others: Dictionary, own: float) -> float:
	var near := Vector2.ZERO
	var all := Vector2.ZERO
	var on := 0
	var before := 0
	var whom: int = LOOK_TO[int(me.z)]
	for j: int in others:
		var o: Vector3 = others[j]
		var to := Vector2(o.x - me.x, o.y - me.y)
		var d := to.length()
		if j == slot or d >= NEAR:
			continue
		if d < SAME:
			on += 1
			before += int(j < slot)
		elif (whom & int(o.z)) != 0:
			to /= d * d * d                       # (its length one over the distance squared)
			all += to
			if to.length() > near.length():
				near = to
	if near != Vector2.ZERO:
		var way := all if all.length() >= near.length() else near
		own = atan2(way.x, way.y)
	return own + (float(before) - float(on) * 0.5) * minf(1.0, TAU / float(on + 1))
