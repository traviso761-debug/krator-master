extends RefCounted
## A WHOLE ROOM IN A HUNDRED AND SIXTY LINES (longsong/BUILDING.md): what every builder of Longsong has, at its smallest. It is not part of the house. Look at it in some
## zone's place:   bash godot/longsong/tools/once.sh press --try=press=res://longsong/tools/zone_sample.gd
## It is 10 x 8 m and 5.2 m high under a barrel of brick; one comes in from the north, a window looks north beside the door, and four people copy at a table.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

const X := 5.0                         # half its breadth
const Z := 4.0                         # half its depth
const H := 5.2                         # its crown
const S := 2.6                         # where the barrel springs
const T := 0.6                         # its walls: to the middle of what stands between it and the next room (the plan's link lies there)
const DOOR := {"s": 2.4, "w": 1.4, "h": 2.5, "rise": 1.3}
const WIN := {"s": 6.8, "w": 1.6, "y": 1.1, "h": 2.6, "rise": 1.5, "shut": true, "fill": "p.day", "fill_d": 0.42, "net": "x.quarry", "net_d": 0.40, "frame": ["m.beam", 0.08, 0.12, 0.24]}

const NOTES := [
	{"kind": "look", "id": "chest", "name": "A chest", "say": "Look at the chest", "p": Vector3(4.4, 0.4, -1.2), "reach": 2.4,
		"title": "What is not finished", "text": "Eleven books, each begun by somebody who was called away. The twelfth place has a pen in it."},
	{"kind": "read", "id": "copy", "name": "The page being copied", "say": "Read over a shoulder", "p": Vector3(0.0, 0.8, 0.6), "reach": 2.0,
		"title": "The page being copied", "text": "...and of the bridge at Jang nothing further is recorded, the recorder having been on it."},
]
const HOLDS := [
	{"is": "coffer", "id": "smp.chest", "p": Vector3(4.55, 0.0, -1.2), "yaw": -90.0, "w": 1.1, "d": 0.55, "h": 0.55, "name": "A chest", "sub": "It smells of cedar", "says": "Quires, tied in tens.",
		"in": [{"name": "Under the lid", "sub": "They will be counted", "with": [["quire", 2], ["ink", 1]]}]},
]
const LIES := [["pen", 0.42, 0.765, 0.50, 40.0, "Cut this morning", 1]]
const HINTS := {"Sharpen a pen": {"kind": "use", "id": "sharpen", "name": "The pen-knife", "sub": "On a string"}}


## WHERE PEOPLE ARE, in the zone's own axes: [x, y (the floor), z, the way they look (degrees from north, eastward)]. The builder sets its seats out from the same rows
static func places() -> Array:
	var at: Array = []
	for x: float in [-0.9, 0.9]:
		at.append([x, 0.0, -0.05, 180.0])
		at.append([x, 0.0, 1.25, 0.0])
	return [{"id": "smp.copy", "room": "pre.hall", "name": "The copying table", "acts": ["WORK"], "work": "copy", "pose": "sit", "h": 0.45, "at": at}]


## WHAT IS KEPT HERE for the house's economy: each a thing that is drawn, with what it can hold
static func stores() -> Array:
	return [{"id": "smp.paper", "room": "pre.hall", "kind": "paper chest", "good": "bark_paper", "kg": 60.0, "m3": 0.09, "p": [4.55, 0.0, 0.8], "n": 1}]


static func materials(m: RefCounted) -> void:
	LsMats.materials(m)


static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(-2.6, 0.1, -3.2), 180.0])      # (where one stands who comes in; yaw 0 looks to -z)
	# the floor, its edge and what one stands on
	k.flat("f.woodl", R(-X + 0.4, -Z + 0.4, X - 0.4, Z - 0.4), 0.0)
	k.band("m.hone", R(-X, -Z, X, Z), R(-X + 0.4, -Z + 0.4, X - 0.4, Z - 0.4), 0.0)
	k.flat("m.hone", R(-X + 2.4 - 0.7, -Z - T, -X + 2.4 + 0.7, -Z), 0.0)      # (through the door, as far as the middle of the wall)
	k.sol_floor(R(-X - T, -Z - T, X + T, Z + T), 0.0, 0.5)
	# the walls: the north one with its door and its window
	var mid := Vector2.ZERO
	var n := M.Flat.new(Vector2(-X, -Z), Vector2(X, -Z), mid)
	M.wall(k, "m.lime", n, T, 0.0, H, [DOOR, WIN], {"revkey": "m.lime", "sillkey": "m.hone", "back": true})
	for op: Dictionary in [DOOR, WIN]:
		M.band(k, "m.mold", n, op, 0.0, 0.09, -0.05, 0.0, op == WIN)
	var s := M.Flat.new(Vector2(X, Z), Vector2(-X, Z), mid)
	M.wall(k, "m.lime", s, T, 0.0, H, [])
	var gaps := [Vector2(2.4 - 0.80, 2.4 + 0.80)]
	P.mould(k, "m.hone", n, 0.0, P.skirting(), gaps)
	P.mould(k, "m.hone", s, 0.0, P.skirting())
	for e: float in [-1.0, 1.0]:
		var w := M.Flat.new(Vector2(e * X, -Z), Vector2(e * X, Z), mid)
		M.wall(k, "m.lime", w, T, 0.0, S, [])
		P.mould(k, "m.hone", w, 0.0, P.skirting())
	# the barrel: it springs from the long walls and runs from north to south
	M.vault(k, "m.brick", Vector2(0, -Z), Vector2(0, Z), 2.0 * X, S, H - S)
	for e: float in [-1.0, 1.0]:
		k.bx("m.hone", minf(e * X, e * (X - 0.10)), S - 0.10, -Z, maxf(e * X, e * (X - 0.10)), S + 0.04, Z, 0.01)
	# the door (one that leads into another zone is made by the zone farther from the entrance)
	P.door(z, "smp.door", Transform3D(Basis(Vector3.UP, PI), Vector3(-X + 2.4, 0, -Z)), 1.4, 2.5, {"rise": 1.3, "back": 0.3})
	_table(k, z)
	_light(k, m, z)


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func _table(k: Kit, z: Variant) -> void:
	k.put(P.table(k, 3.0, 0.8, {"key": "m.maho"}), k.at(Vector3(0, 0, 0.6)))
	k.sol_box(-1.5, 0.0, 0.2, 1.5, 0.76, 1.0)
	P.seats(k, P.stool(k), places()[0]["at"])
	for q: Array in places()[0]["at"]:
		k.put(P.open_leaves(k), k.at(Vector3(q[0], 0.76, 0.6 + 0.18 * (-1.0 if float(q[2]) < 0.6 else 1.0)), P.face(q[3])))
	k.put(P.chest(k, 1.1, 0.55, 0.55), k.at(Vector3(4.55, 0, -1.2), -PI * 0.5))      # (HOLDS says what is in it, and makes it solid)
	k.put(P.chest(k, 1.1, 0.55, 0.45, "m.timb"), k.at(Vector3(4.55, 0, 0.8), -PI * 0.5))
	k.sol_box(4.27, 0.0, 0.25, 4.83, 0.45, 1.35)
	var host: Node = z.host
	z.use(Vector3(1.3, 0.8, 0.6), "Sharpen a pen", func(_c: Dictionary) -> bool:
		host.call("sound", "tick", z.transform * Vector3(1.3, 0.8, 0.6), 0.5)
		host.call("toast", "Shorter", "It has been sharpened by better people.", 5.0)
		return true, {"reach": 1.8})


## THE LIGHT has one cause a room: here the window, and at night the lantern over the table
static func _light(k: Kit, _m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	host.call("with_day", "p.day", "up", 1.0, 0.02)      # (the oiled paper in the window is as bright as the day is)
	var wx := -X + 6.8
	z.lit(z.area(Vector3(wx, 2.4, -Z + 0.05), Vector3(0, -0.1, 1), 1.5, 2.4, Color(0.80, 0.88, 1.0), 0.9, 14.0), "day", 0.02)
	k.put(P.lantern(k, 1.1, 0.26, 0.66), k.at(Vector3(0, H - 0.05, 0.6)))
	z.lit(z.omni(Vector3(0, H - 1.6, 0.6), Color(1.0, 0.70, 0.40), 1.6, 9.0, {"att": 1.3}), "night", 0.12)
	z.bounce(Vector3(0, H * 0.5, 0), Vector3(2.0 * X + 1.0, H + 1.0, 2.0 * Z + 1.0), {"energy": 1.2, "prop": 0.6})
	z.probe(Vector3(0, H * 0.5, 0), Vector3(2.0 * X, H, 2.0 * Z), {"far": 20.0})
	z.dust(Vector3(1.0, 2.0, -1.0), Vector3(6, 3, 5), 90, Color(1.0, 0.95, 0.85), 0.008)
