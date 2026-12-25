extends RefCounted
## The core: a closed block hung in the hub behind the bulkhead's doorway (kf_inside.gd), 670 m over the desert and dark. A passage with rooms off it; the passage
## has come down half way, and the way round is through the pump hall, whose own floor has dropped out over the sand; at the end a locked door, a ramp
## and the memory. All of it is records in (along, across, up) metres off the chamber's deck: ROOMS, WALLS (with their doors), FITTED (what can be searched:
## kf_salvage.gd says what is in it). openworld/kyrene-fall/PLAN.md section 4d.

const KRand := preload("res://tests/rand/krand.gd")
const Fit := preload("res://kyrene_fall/kf_fit.gd")
const Interactable := preload("res://krator/interact/kinteractable.gd")
const KLock := preload("res://krator/interact/klock.gd")
const KItems := preload("res://krator/items/kitems.gd")
const KEY := "key:kyrene-memory"
const T := 0.4                              # how thick walls, floors and roofs are
## name -> [s0, s1, c0, c1, floor, headroom]
const ROOMS := {
	"passage": [1433.0, 1600.0, -4.0, 4.0, 0.0, 5.0],
	"suit store": [1433.0, 1470.0, 4.0, 20.0, 0.0, 5.0], "lamp control": [1433.0, 1478.0, -24.0, -4.0, 0.0, 5.0],
	"pump hall": [1474.0, 1560.0, 4.0, 34.0, 0.0, 14.0], "stores": [1482.0, 1506.0, -22.0, -4.0, 0.0, 5.0],
	"cabins": [1564.0, 1600.0, 4.0, 20.0, 0.0, 4.0], "relay hall": [1556.0, 1600.0, -22.0, -4.0, 0.0, 6.0],
	"memory": [1624.0, 1668.0, -22.0, 22.0, -6.0, 18.0],
}
## [along the axis?, the wall's line, from, to, foot, top, its doors: [middle, wide, high]]
const WALLS := [
	[false, 1433.0, -24.0, 20.0, 0.0, 5.0, [[0.0, 5.0, 4.2]]],
	[true, 4.0, 1433.0, 1474.0, 0.0, 5.0, [[1452.0, 2.4, 2.6]]], [true, 4.0, 1474.0, 1560.0, 0.0, 14.0, [[1484.0, 3.2, 3.2], [1547.0, 3.2, 3.2]]], [true, 4.0, 1560.0, 1600.0, 0.0, 5.0, [[1581.0, 2.0, 2.5]]],
	[true, -4.0, 1433.0, 1482.0, 0.0, 5.0, [[1456.0, 2.4, 2.6]]], [true, -4.0, 1482.0, 1556.0, 0.0, 5.0, [[1495.0, 2.4, 2.6]]], [true, -4.0, 1556.0, 1600.0, 0.0, 6.0, [[1574.0, 2.4, 2.6]]],
	[true, 20.0, 1433.0, 1470.0, 0.0, 5.0, []], [false, 1470.0, 4.0, 20.0, 0.0, 5.0, []],
	[true, -24.0, 1433.0, 1478.0, 0.0, 5.0, []], [false, 1478.0, -24.0, -4.0, 0.0, 5.0, []],
	[true, 34.0, 1474.0, 1560.0, 0.0, 14.0, []], [false, 1474.0, 4.0, 34.0, 0.0, 14.0, []], [false, 1560.0, 4.0, 34.0, 0.0, 14.0, []],
	[true, -22.0, 1482.0, 1506.0, 0.0, 5.0, []], [false, 1482.0, -22.0, -4.0, 0.0, 5.0, []], [false, 1506.0, -22.0, -4.0, 0.0, 5.0, []],
	[true, 20.0, 1564.0, 1600.0, 0.0, 4.0, []], [false, 1564.0, 4.0, 20.0, 0.0, 4.0, []], [false, 1600.0, 4.0, 20.0, 0.0, 4.0, []],
	[false, 1573.0, 9.0, 20.0, 0.0, 4.0, []], [false, 1590.0, 9.0, 20.0, 0.0, 4.0, []],      # between the cabins
	[true, -22.0, 1556.0, 1600.0, 0.0, 6.0, []], [false, 1556.0, -22.0, -4.0, 0.0, 6.0, []], [false, 1600.0, -22.0, -4.0, 0.0, 6.0, []],
	[false, 1600.0, -4.0, 4.0, 0.0, 5.0, [[0.0, 3.6, 3.6]]],                     # the locked one
	[true, 4.0, 1600.0, 1624.0, -6.0, 5.0, []], [true, -4.0, 1600.0, 1624.0, -6.0, 5.0, []],
	[false, 1624.0, -22.0, 22.0, -6.0, 12.0, [[0.0, 7.2, 6.0]]], [false, 1668.0, -22.0, 22.0, -6.0, 12.0, []], [true, 22.0, 1624.0, 1668.0, -6.0, 12.0, []], [true, -22.0, 1624.0, 1668.0, -6.0, 12.0, []],
]
const HOLE := [1503.0, 1531.0, 13.0, 31.0]  # the pump hall's floor, gone
const FALL := [1509.0, 1523.0]              # where the passage has come down
## rows of fittings: [kind, room, along the axis?, the line their backs are to, which way they face (+1 up the scale), from, step, how many]
const ROWS := [
	["locker", "suit store", true, 20.0, -1.0, 1437.0, 3.4, 9], ["locker", "suit store", false, 1470.0, -1.0, 9.0, 3.6, 3], ["crate", "suit store", false, 1433.0, 1.0, 9.0, 4.0, 3],
	["locker", "suit store", true, 12.0, 1.0, 1438.0, 2.2, 5], ["locker", "suit store", true, 12.0, -1.0, 1438.0, 2.2, 5], ["locker", "suit store", true, 12.0, 1.0, 1457.0, 2.2, 5], ["locker", "suit store", true, 12.0, -1.0, 1457.0, 2.2, 5],
	["console", "lamp control", true, -24.0, 1.0, 1440.0, 4.2, 8], ["cabinet", "lamp control", false, 1478.0, -1.0, -19.0, 4.6, 3], ["safe", "lamp control", false, 1433.0, 1.0, -21.0, 9.0, 1],
	["console", "lamp control", true, -13.0, -1.0, 1441.0, 3.0, 4], ["console", "lamp control", true, -13.0, -1.0, 1462.0, 3.0, 4],
	["pump", "pump hall", true, 34.0, -1.0, 1481.0, 6.5, 3], ["pump", "pump hall", true, 34.0, -1.0, 1537.0, 6.5, 3], ["cabinet", "pump hall", false, 1474.0, 1.0, 14.0, 5.0, 3], ["cabinet", "pump hall", false, 1560.0, -1.0, 12.0, 5.4, 3],
	["pump", "pump hall", false, 1497.0, -1.0, 17.0, 6.5, 2], ["crate", "pump hall", true, 4.0, 1.0, 1554.0, 2.0, 2],
	["crate", "stores", true, -22.0, 1.0, 1485.0, 2.3, 9], ["crate", "stores", false, 1482.0, 1.0, -18.0, 2.6, 5], ["crate", "stores", false, 1506.0, -1.0, -18.0, 2.6, 5],
	["crate", "stores", true, -13.5, 1.0, 1489.0, 1.7, 7], ["crate", "stores", true, -13.5, -1.0, 1489.0, 1.7, 7],
	["bunk", "cabins", true, 20.0, -1.0, 1567.5, 4.2, 8], ["locker", "cabins", false, 1564.0, 1.0, 9.0, 4.0, 2], ["bunk", "cabins", false, 1600.0, -1.0, 9.0, 4.4, 2],
	["locker", "cabins", false, 1573.0, -1.0, 13.0, 1.0, 1], ["bunk", "cabins", false, 1573.0, 1.0, 14.0, 1.0, 1], ["bunk", "cabins", false, 1590.0, -1.0, 14.0, 1.0, 1], ["locker", "cabins", false, 1590.0, 1.0, 13.0, 1.0, 1],
	["cabinet", "relay hall", true, -22.0, 1.0, 1559.0, 3.0, 13], ["cabinet", "relay hall", false, 1556.0, 1.0, -18.0, 3.2, 4], ["cabinet", "relay hall", false, 1600.0, -1.0, -18.0, 3.2, 4],
	["cabinet", "relay hall", true, -13.0, 1.0, 1560.0, 2.0, 6], ["cabinet", "relay hall", true, -13.0, -1.0, 1560.0, 2.0, 6], ["cabinet", "relay hall", true, -13.0, 1.0, 1579.0, 2.0, 8], ["cabinet", "relay hall", true, -13.0, -1.0, 1579.0, 2.0, 8],
	["memory", "memory", true, 22.0, -1.0, 1628.0, 3.6, 10], ["memory", "memory", true, -22.0, 1.0, 1628.0, 3.6, 10], ["memory", "memory", false, 1668.0, -1.0, -18.0, 3.6, 11],
	["memory", "memory", true, 11.0, -1.0, 1631.0, 2.6, 4], ["memory", "memory", true, 11.0, -1.0, 1653.0, 2.6, 4], ["memory", "memory", true, -11.0, 1.0, 1631.0, 2.6, 4], ["memory", "memory", true, -11.0, 1.0, 1653.0, 2.6, 4],
]

var _handle: Node3D                         # what E finds at the door
var h: Node3D                               # kf_sites
var fitted := []                            # [kind, room, Transform3D]: every one stands, and can be searched
var door: Node3D                            # the way to the memory
var lock := {}
var _light: OmniLight3D


func at(s: float, c: float, y: float) -> Vector3:
	return h._p(s, c, h.CY - 27.0 + y)                                           # kf_inside.gd's DECK


func _u(a: int, b: int) -> float:
	return KRand.unit(KRand.hash_ints(4600, [a, b]))


func build(host: Node3D) -> void:
	h = host
	KItems.register(KEY, {"n": "The memory's key", "kg": 0.2, "mat": "ancient_alloy", "cat": "tool", "stack": 1, "glb": ""})
	var sh := Fit.new()
	_shell(sh)
	_come_down(sh)
	_litter(sh)
	h._show(sh.mesh())
	for q: Array in fitted_records():
		fitted.append(q)
		_fit(q)
	_door()
	_glow()


## a box by its corners in the block's own measure
func _box(sh: RefCounted, s0: float, s1: float, c0: float, c1: float, y0: float, y1: float, col := Color(0.4, 0, 0)) -> void:
	sh.beam(at(s0, (c0 + c1) * 0.5, (y0 + y1) * 0.5), at(s1, (c0 + c1) * 0.5, (y0 + y1) * 0.5), c1 - c0, col, y1 - y0)


func _shell(sh: RefCounted) -> void:
	var soil := Color(0.4, 0, 0, 0)                                             # indoors: bare plate, and what dust got in
	_box(sh, 1418.0, 1433.3, -4.0, 4.0, -T, 0.02, soil)                         # the sill, off the chamber's floor
	for name: String in ROOMS:
		var r: Array = ROOMS[name]
		if name == "pump hall":
			for q in [[r[0], HOLE[0], r[2], r[3]], [HOLE[1], r[1], r[2], r[3]], [HOLE[0], HOLE[1], r[2], HOLE[2]], [HOLE[0], HOLE[1], HOLE[3], r[3]]]:
				_box(sh, q[0], q[1], q[2], q[3], -T, 0.0, soil)
			for k in 7:                                                         # bent ends of its joists over the drop, and one that still spans it
				var s: float = HOLE[0] + 4.0 * k + 2.0
				if k == 3:
					sh.beam(at(s, HOLE[2], -0.7), at(s, HOLE[3], -0.7), 0.45, Color(0, 0, 0), 0.6)
				else:
					sh.beam(at(s, HOLE[2], -0.7), at(s, HOLE[2] + 3.0 + 6.0 * _u(k, 1), -1.4 - 3.0 * _u(k, 2)), 0.35, Color(0, 0, 0), 0.6)
					sh.beam(at(s, HOLE[3], -0.7), at(s, HOLE[3] - 2.0 - 5.0 * _u(k, 3), -1.2 - 3.0 * _u(k, 4)), 0.35, Color(0, 0, 0), 0.6)
		else:
			_box(sh, r[0], r[1], r[2], r[3], r[4] - T, r[4], soil)
		_roof(sh, name, r)
	sh.beam(at(1600.0, 0.0, -0.2), at(1624.4, 0.0, -6.2), 8.0, soil, T)          # the ramp down to the memory, and its roof
	_box(sh, 1600.0, 1624.0, -4.0, 4.0, 5.0, 5.0 + T)
	for k in 17:
		var s := 1601.0 + 1.35 * k
		_box(sh, s, s + 0.12, -3.0, 3.0, -0.25 * (s - 1600.0) - 0.05, -0.25 * (s - 1600.0) + 0.05, Color(0, 0, 0))
	for w: Array in WALLS:
		_wall(sh, w)
	for k in 9:                                                                 # what it hangs on: deep girders to the hub's own wall
		var s := 1440.0 + 27.0 * k
		var y := -7.0 if s > 1590.0 else -1.0
		sh.beam(at(s, -254.0, y - 2.6), at(s, 254.0, y - 2.6), 2.2, Color(0, 0, 0), 4.4)
	for c: float in [-3.4, 3.4]:                                                # pipes down the passage under its roof, a cable tray, and what hangs from it
		var pipe := PackedVector3Array()
		for k in 22:
			var s := 1434.0 + 7.9 * k
			if s > FALL[0] - 3.0 and s < FALL[1] + 3.0:
				if pipe.size() > 1:
					sh.tube(pipe, 0.22, 10)
				pipe = PackedVector3Array()
				continue
			pipe.append(at(s, c, 4.45 - 0.25 * _u(k, 7)))
		sh.tube(pipe, 0.22, 10)
	for k in 26:
		var s := 1437.0 + 6.2 * k
		if s > FALL[0] - 2.0 and s < FALL[1] + 2.0 or s > 1597.0:
			continue
		_box(sh, s, s + 0.15, -3.9, 3.9, 4.78, 5.0, Color(0, 0, 0))
		if _u(k, 8) < 0.45:
			var c := -2.0 + 4.0 * _u(k, 9)
			var low := 1.0 + 1.5 * _u(k, 10)
			sh.tube(PackedVector3Array([at(s, c, 4.8), at(s + 0.2, c + 0.05, 4.8 - low * 0.6), at(s + 0.55, c + 0.25, 4.8 - low)]), 0.025, 5)


## a roof over a room, with a plate or two gone where the light comes in
func _roof(sh: RefCounted, name: String, r: Array) -> void:
	var y: float = r[4] + r[5]
	var n := maxi(1, int((r[1] - r[0]) / 6.0))
	for k in n:
		var s0 := lerpf(r[0], r[1], float(k) / n)
		var s1 := lerpf(r[0], r[1], float(k + 1) / n)
		if name in ["passage", "pump hall", "suit store"] and k > 1 and _u(k, 20 + name.length()) < 0.16 or name == "passage" and s0 < FALL[1] and s1 > FALL[0]:
			_box(sh, s0, s1, r[2], lerpf(r[2], r[3], 0.3), y, y + T)
			continue
		_box(sh, s0, s1, r[2], r[3], y, y + T)
		if r[5] > 8.0:
			_box(sh, s0 - 0.2, s0 + 0.2, r[2], r[3], y - 0.9, y, Color(0, 0, 0))


func _wall(sh: RefCounted, w: Array) -> void:
	var put := func(a: float, b: float, y0: float, y1: float, thick: float, col: Color) -> void:
		if b - a < 0.02 or y1 - y0 < 0.02:
			return
		if w[0]:
			_box(sh, a, b, w[1] - thick * 0.5, w[1] + thick * 0.5, y0, y1, col)
		else:
			_box(sh, w[1] - thick * 0.5, w[1] + thick * 0.5, a, b, y0, y1, col)
	var plate := Color(0.4, 0, 0)
	var frame := Color(0, 0, 0)
	var x: float = w[2]
	var foot: float = w[4]
	for d: Array in w[6] + [[w[3] + 0.0, 0.0, 0.0]]:
		var a: float = d[0] - d[1] * 0.5
		put.call(x, a, foot, w[5], T, plate)
		var n := int((a - x) / 3.0)
		for k in range(1, n + 1):                                               # studs, and two rails
			var m := lerpf(x, a, float(k) / (n + 1))
			put.call(m - 0.09, m + 0.09, foot, w[5], T + 0.24, frame)
		if a - x > 1.0:
			put.call(x + 0.2, a - 0.2, foot, foot + 0.18, T + 0.16, frame)
			put.call(x + 0.2, a - 0.2, foot + 1.02, foot + 1.12, T + 0.14, frame)
			put.call(x + 0.2, a - 0.2, foot + 3.0, foot + 3.08, T + 0.14, frame)
		if d[1] > 0.0:
			var b: float = d[0] + d[1] * 0.5
			put.call(a, b, foot + d[2], w[5], T, plate)
			put.call(a - 0.22, a, foot, foot + d[2], T + 0.34, frame)
			put.call(b, b + 0.22, foot, foot + d[2], T + 0.34, frame)
			put.call(a - 0.22, b + 0.22, foot + d[2], foot + d[2] + 0.24, T + 0.34, frame)
			x = b


## what every room has over it and under it by now: pipes and trays, cables hanging, bits of the roof lying about (low enough to step over)
func _litter(sh: RefCounted) -> void:
	var names := ROOMS.keys()
	for m in range(1, names.size()):
		var r: Array = ROOMS[names[m]]
		var y: float = r[4] + minf(r[5], 14.0)
		for k in 4:
			var c := lerpf(r[2], r[3], (k + 0.5) / 4.0)
			sh.tube(PackedVector3Array([at(r[0] + 0.3, c, y - 0.45), at((r[0] + r[1]) * 0.5, c, y - 0.5 - 0.5 * _u(m, 60 + k)), at(r[1] - 0.3, c, y - 0.45)]), 0.07 + 0.12 * _u(m, 64 + k), 8)
		for k in int((r[1] - r[0]) / 5.0):
			var s := lerpf(r[0], r[1], (k + 0.5) / int((r[1] - r[0]) / 5.0))
			_box(sh, s, s + 0.14, r[2] + 0.2, r[3] - 0.2, y - 0.30, y, Color(0, 0, 0))
			var c := lerpf(r[2] + 1.0, r[3] - 1.0, _u(m * 40 + k, 70))
			var low := minf(1.2 + 1.8 * _u(m * 40 + k, 71), r[5] - 2.2)
			sh.tube(PackedVector3Array([at(s, c, y - 0.3), at(s + 0.15, c + 0.1, y - 0.3 - low * 0.6), at(s + 0.5, c + 0.4, y - 0.3 - low)]), 0.02 + 0.02 * _u(m * 40 + k, 72), 5)
		for k in int((r[1] - r[0]) * (r[3] - r[2]) / 22.0):
			var s := lerpf(r[0] + 1.0, r[1] - 1.0, _u(m * 100 + k, 73))
			var c := lerpf(r[2] + 1.0, r[3] - 1.0, _u(m * 100 + k, 74))
			if m == 3 and s > HOLE[0] - 2.0 and s < HOLE[1] + 2.0 and c > HOLE[2] - 2.0:
				continue
			var a := TAU * _u(m * 100 + k, 75)
			var l := 0.3 + 0.9 * _u(m * 100 + k, 76)
			var o := Vector2(cos(a), sin(a)) * l
			var hi := 0.03 + 0.10 * _u(m * 100 + k, 77)
			sh.beam(at(s - o.x, c - o.y, r[4] + 0.02), at(s + o.x, c + o.y, r[4] + hi), 0.06 + 0.7 * pow(_u(m * 100 + k, 78), 2.0), Color(0.4 * float(k % 2), 0, 0), 0.04)


## the passage's roof on its floor, wall to wall, and what came through with it
func _come_down(sh: RefCounted) -> void:
	sh.beam(at(FALL[0] - 1.0, 0.0, 0.1), at(FALL[0] + 6.5, 0.0, 4.9), 7.5, Color(0.4, 0.1, 0), 0.3)
	sh.beam(at(FALL[1] + 1.0, 0.0, 0.1), at(FALL[1] - 6.5, 0.0, 4.9), 7.5, Color(0.4, 0.1, 0), 0.3)
	for k in 34:
		var a := at(lerpf(FALL[0] - 2.5, FALL[1] + 2.5, _u(k, 30)), -3.4 + 6.8 * _u(k, 31), 0.1 + 1.6 * _u(k, 32))
		var way := Vector3(_u(k, 33) - 0.5, 0.7 * _u(k, 34), _u(k, 35) - 0.5).normalized()
		sh.beam(a, a + way * (1.2 + 3.0 * _u(k, 36)), 0.12 + 0.5 * _u(k, 37), Color(0.4 * float(k % 2), 0, 0), 0.10 + 0.3 * _u(k, 38))


## every fitting's record; a few of the rows' places are empty
static func fitted_records() -> Array:
	var out := []
	for i in ROWS.size():
		var r: Array = ROWS[i]
		for k: int in r[7]:
			if r[7] > 1 and KRand.unit(KRand.hash_ints(4601, [i, k])) < 0.14:
				continue
			var p: float = r[5] + r[6] * k
			var off: float = r[3] + r[4] * (T * 0.5 + 0.14 + 0.10 * KRand.unit(KRand.hash_ints(4602, [i, k])))
			var yaw := (KRand.unit(KRand.hash_ints(4603, [i, k])) - 0.5) * 0.10
			out.append([r[0], r[1], p if r[2] else off, off if r[2] else p, ROOMS[r[1]][4], Vector2(yaw, r[4]) if r[2] else Vector2(r[4], yaw)])
	out.append(["heart", "memory", 1646.0, 0.0, -6.0, Vector2(-1, 0)])
	return out


func _fit(q: Array) -> void:
	var f: Vector2 = q[5].normalized()                                          # the way it faces: along, across
	var z := Vector3(h._ax.x * f.x + h._side.x * f.y, 0, h._ax.y * f.x + h._side.y * f.y)
	var b := Basis(Vector3.UP.cross(z), Vector3.UP, z)
	var o := at(q[2], q[3], q[4])
	var m := MeshInstance3D.new()
	m.mesh = Fit.fit(q[0])
	m.material_override = h._steel
	m.transform = Transform3D(b, o)
	m.visibility_range_end = 260.0
	var col := CollisionShape3D.new()
	col.shape = _solid(q[0])
	var body := StaticBody3D.new()
	body.add_child(col)
	var size: Vector3 = Fit.SIZE[q[0]]
	var mid := o + z * size.z * 0.5
	body.set_meta("piece", [q[0], m.transform, maxf(size.x, minf(size.y, 4.0)), Vector2(mid.x, mid.z)])
	m.add_child(body)
	h._piece.add_child(m)


static var _solids := {}
static func _solid(kind: String) -> ConcavePolygonShape3D:
	if not _solids.has(kind):
		var s := Fit.fit(kind).create_trimesh_shape() as ConcavePolygonShape3D
		s.backface_collision = true
		_solids[kind] = s
	return _solids[kind]


## the locked door: two leaves, and what E does at it
func _door() -> void:
	lock = KLock.make("kyrene-memory", KEY, 95.0)
	var sh := Fit.new()
	_box(sh, 1599.85, 1600.15, -1.8, 1.8, 0.0, 3.6)
	for k in 5:
		_box(sh, 1599.72, 1599.85, -1.7, 1.7, 0.35 + 0.72 * k, 0.47 + 0.72 * k, Color(0, 0, 0))
	_box(sh, 1599.66, 1599.85, -0.09, 0.09, 0.0, 3.6, Color(0, 0, 0))
	var had: int = h._piece.get_child_count()
	h._show(sh.mesh())
	door = h._piece.get_child(had)
	var it := Interactable.new()
	it.prompt = "Open the door"
	it.sub = "Shut, and it has kept: no rust in its seam"
	it.kind = "door"
	it.reach = 3.4
	it.lock = lock
	it.position = at(1599.6, 0.0, 1.2)
	it.interacted.connect(func(_c: Dictionary) -> void:
		open()
		h.save.keep())
	h._piece.add_child(it)
	_handle = it


func shut() -> void:
	_handle.free()
	if is_instance_valid(door):
		door.free()
	_door()


func open() -> void:
	lock.locked = false
	if is_instance_valid(door):
		door.free()


## the memory still has some power: strips up its stem, and what they light
func _glow() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.02, 0.05, 0.06)
	m.emission_enabled = true
	m.emission = Color(0.30, 0.85, 0.95)
	m.emission_energy_multiplier = 1.6
	var sh := Fit.new()
	for k in 6:
		if k == 4:
			continue                                                            # one is out
		var a := TAU * (k + 0.5) / 6.0
		var hi := 16.8 if k % 2 == 0 else 6.0 + 7.0 * _u(k, 50)
		sh.beam(at(1646.0 + 0.62 * cos(a), 0.62 * sin(a), -5.2), at(1646.0 + 0.62 * cos(a), 0.62 * sin(a), -6.0 + hi), 0.09)
	var i := MeshInstance3D.new()
	i.mesh = sh.mesh()
	i.material_override = m
	i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h._piece.add_child(i)
	for y: float in [-3.6, 4.0]:
		_light = OmniLight3D.new()
		_light.light_color = Color(0.42, 0.86, 0.95)
		_light.light_energy = 3.2
		_light.omni_range = 26.0
		_light.position = at(1643.4, 0.0, y)
		h._piece.add_child(_light)


## how dark it is at p: 0 in the open, 1 well inside
func dark(p: Vector3) -> float:
	var s := Vector2(p.x, p.z).dot(h._ax)
	var c := Vector2(p.x, p.z).dot(h._side)
	var y: float = p.y - at(0, 0, 0).y
	for r: Array in ROOMS.values() + [[1600.0, 1624.0, -4.0, 4.0, -6.0, 11.0]]:
		if s >= r[0] and s <= r[1] and c >= r[2] - T and c <= r[3] + T and y >= r[4] - 0.5 and y <= r[4] + r[5]:
			return smoothstep(1431.0, 1450.0, s)
	return 0.0


## the way through it, a point every 2 m at most: round by the pump hall, to the foot of the memory
func route() -> PackedVector3Array:
	var legs := [at(1420.0, 0, 0), at(1484.0, 0, 0), at(1484.0, 9.0, 0), at(1547.0, 9.0, 0), at(1547.0, 0, 0), at(1600.0, 0, 0), at(1624.0, 0, -6.0), at(1640.0, 0, -6.0)]
	var out := PackedVector3Array()
	for k in legs.size() - 1:
		var n := ceili(legs[k].distance_to(legs[k + 1]) / 2.0)
		for i in n:
			out.append(legs[k].lerp(legs[k + 1], float(i) / n))
	out.append(legs[-1])
	return out
