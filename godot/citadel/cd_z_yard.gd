extends RefCounted
## THE YARD (2026-12-24). Backstage: here the wonders are taken apart, and one sees how it is done. Whoever brings a load goes in under the belly of the beast that
## carries everything: the Gate of Loads is a glyptodont of stone and glaze, as wide as the way between two towers. Then come, one behind the other as the carts meet
## them: the great balance, on which a cart and its beast hang from one side and a few sleeping ducks from the other; the servants' street on the left hand, and on
## the right the arcade where last year's marvels hang in the dark; the workshops of next year's; a curtain of cloths from one side of the yard to the other, every
## length a step on from the last; the pits it was dyed in, nine dyes in five strengths; the granary, whose whole front is hung with maize. Behind it lie the fuel
## court and the Meadow of Shells (cd_yard_fuel.gd). One light: the noon through the drying cloths.
## Axes: (173, 0.4, 190): x east, z south; the gate is in the south, the yard at 0. (Rooms: cd_yard_rooms.gd; the arcade and the workshops: cd_yard_shed.gd.)
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Fuel := preload("res://citadel/cd_yard_fuel.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Roofs := preload("res://citadel/cd_roofs.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Within := preload("res://citadel/cd_yard_rooms.gd")

const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const WARM := Color(1.0, 0.78, 0.50)
const LAUNDRY := {"lean": 0.03, "foot": [["poly", 1.0, 0.10]], "body": "pt.#8fb4c8", "frieze": {"key": "pt.wh", "h": 0.5, "line": "cu.bk", "end": "pt.bl"}, "cap": "cu.bk", "crest": ""}
const FAMILIES := {"lean": 0.03, "foot": [["poly", 1.1, 0.10]], "body": "ad.#e2b27c", "frieze": {"key": "pt.ma", "h": 0.6, "line": "cu.bk", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
# the pits
const VAT := 0.83                        # half a cell, flat to flat
const DECK := 0.62


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the way through the gate climbs to the town's level
static func gate_y(w: float) -> float:
	return 0.72 * clampf((w - 46.0) / 12.0, 0.0, 1.0)


static func ground(x: float, w: float) -> float:
	if w > 46.0:
		if x > -3.6 and x < 5.6 and w < 60.0:
			return gate_y(w)
		return 0.0 if w < 51.0 and x > -10.6 and x < 14.6 else -100.0
	if w > -44.9:
		return 0.0 if x > -29.8 and x < 30.8 else -100.0
	return 0.0 if w > -47.4 and x > -10.4 and x < 4.7 else -100.0


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("plants_far", 1.6)
	z.set_meta("start", [Vector3(1.6, 0.0, 43.4), 0.0])
	Garden.floor_(z, -30.0, -48.0, 31.0, 60.0, 0.5, func(x: float, w: float) -> float: return ground(x, w), "Yard")
	_floor(k)
	_gate(z, k)
	_balance(z, k)
	_pits(z, k)
	_gantry(z, k)
	_market(z, k)
	_porters(z, k)
	_houses(z, k)
	Shed.build(z)
	Within.build(z)
	Fuel.build(z)


# ------------------------------------------------------------------ the ground
static func beside(line: PackedVector2Array, d: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in line.size():
		var t := (line[mini(j + 1, line.size() - 1)] - line[maxi(j - 1, 0)]).normalized()
		out.append(line[j] + v2(-t.y, t.x) * d)
	return out


static func _floor(k: Cd) -> void:
	var holes := [Cd.rect2(-0.78, 30.2, 2.78, 35.8), Cd.rect2(0.62, -43.4, 1.58, -20.4)]
	for p: PackedVector2Array in Rooms.cut(PackedVector2Array([v2(-10.2, -47.4), v2(4.8, -47.4), v2(4.8, -44.7), v2(14.4, -44.7), v2(14.4, 46.1), v2(-10.2, 46.1)]), holes):
		k.flat("cobb", p, 0.0)
	k.flat("cobb", Cd.rect2(14.4, -44.7, 30.7, -40.6), 0.0)
	k.flat("cobb", Cd.rect2(-10.2, 46.1, -3.0, 51.0), 0.0)
	k.flat("cobb", Cd.rect2(5.0, 46.1, 14.4, 51.0), 0.0)
	# two strips of slate as far apart as two wheels: whoever drives in is led, first over the balance, then to where the load is wanted
	for way: Array in [[v2(1.0, 46.0), v2(1.0, 41.0), v2(1.0, 36.0)], [v2(1.0, 30.0), v2(1.6, 23.0), v2(4.0, 12.0), v2(5.6, 0.0), v2(5.8, -12.0), v2(5.8, -24.0), v2(6.4, -34.0), v2(9.0, -40.5), v2(9.4, -44.6)],
			[v2(5.8, -26.0), v2(5.2, -36.0), v2(1.6, -42.4), v2(-4.0, -43.6), v2(-10.2, -43.4)]]:
		var line := Garden.snake(way, 0.9)
		for s: float in [-1.0, 1.0]:
			Flow.ribbon(k, "cu.gy", beside(line, s * 0.76), 0.46, 0.010)
	# where the awnings are tied on market day
	if not k.has_part("tie"):
		var p := k.piece("tie", 40.0)
		p.lathe("pt.wh", PackedVector2Array([v2(0.17, 0.0), v2(0.16, 0.006), v2(0.0, 0.006)]), 16)
		p.tube("iron", Cd.up3(Cd.ring(12, 0.055, v2(0.0, 0.06)), 0.0), 0.008, 5)
	for i in 3:
		for j in 6:
			k.put("tie", Transform3D(Basis(Vector3.UP, 0.4 * i + j), Vector3(6.9 + 3.2 * i, 0.0, 4.6 + 4.2 * j)))


# ------------------------------------------------------------------ the Gate of Loads
const AT := Vector3(1.0, 5.9, 51.4)          # the middle of the shell, at its rim
const R := Vector3(5.45, 6.8, 6.4)


static func armour(a: float, b: float) -> Vector3:
	var q := pow(cos(a), 0.62)
	return Vector3(cos(b) * R.x * q, R.y * pow(sin(a), 0.9), sin(b) * R.z * q)


static func _gate(z: Node3D, k: Cd) -> void:
	# the ground under it and before it
	var line := PackedVector2Array()
	var lev: Array = []
	for j in 15:
		line.append(v2(1.0, 46.0 + j))
		lev.append(gate_y(46.0 + j) + (0.0 if j < 13 else 0.03))
	Flow.ribbon(k, "cobb", line, 8.4, lev)
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array()
		var h: Array = []
		var l3 := PackedVector2Array()
		var h3: Array = []
		for j in 15:
			l.append(v2(1.0 + s * 0.76, 46.0 + j))
			h.append(float(lev[j]) + 0.010)
			if j >= 7:
				l3.append(v2(1.0 + s * 5.1, 46.0 + j))
				h3.append(float(lev[j]) - 0.012 + 0.04 * maxf(0.0, j - 12.0))
		Flow.ribbon(k, "cu.gy", l, 0.46, h)
		Flow.ribbon(k, "cobb", l3, 2.0, h3)
	# its two ends, an arch in each, the way 4 m wide
	var op := {"w": 4.0, "h": 4.75, "head": "persian", "n": 14, "orders": [[0.16, -0.10, "gz.tq"], [0.10, -0.05, "gz.wh"], [0.30, 0.10, "cu.cm"]], "rev": "cu.cm", "sill": ""}
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(1.0, 0.52, 56.0)), 5.45, 6.0, 0.9, op, {"key": "buff", "foot": "poly", "foot_h": 1.1, "frieze": "buff", "band": 0.2})
	Garden.arch(k, Transform3D(Basis(Vector3.UP, PI), Vector3(1.0, 0.0, 46.9)), 5.45, 6.2, 0.9, op, {"key": "buff", "foot": "poly", "foot_h": 1.1, "frieze": "buff", "band": 0.2})
	for s: float in [-1.0, 1.0]:      # its flanks, as thick as they must be to carry it
		k.bx("buff", 1.0 + minf(s * 4.0, s * 5.45), -0.2, 47.35, 1.0 + maxf(s * 4.0, s * 5.45), 5.9, 55.55, 0.0, "tb")
		k.sol_box(1.0 + minf(s * 4.0, s * 5.5), -0.2, 46.5, 1.0 + maxf(s * 4.0, s * 5.5), 8.0, 56.4)
	k.sol_box(-4.4, 7.4, 46.5, 6.4, 12.0, 56.4)
	# four legs, wrinkled, five blunt toes to a foot
	for q: Array in [[-2.95, 56.5, 0.45], [4.95, 56.5, 0.45], [-2.95, 46.4, 0.0], [4.95, 46.4, 0.0]]:
		var prof := PackedVector2Array()
		for j in 25:
			var t := j / 24.0
			prof.append(v2(1.34 - 0.30 * sin(PI * minf(t * 1.25, 1.0)) + 0.34 * pow(t, 3.0) + 0.045 * sin(t * 44.0) * (1.0 - 0.4 * t), -0.3 + 6.3 * t))
		var out := 1.0 if float(q[1]) > 51.0 else -1.0
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], q[2], q[1])))
		k.lathe("buff", prof, 28)
		for j in 5:
			var a := (j - 2) * 0.46
			k.push(Transform3D(Basis(Vector3.UP, a if out > 0.0 else PI - a), Vector3(sin(a) * 1.22, 0.10, out * cos(a) * 1.22)))
			k.ball("cu.sl", Vector3.ZERO, 0.36, 14, 0.95)
			k.pop()
		k.pop()
		k.sol_cyl(Vector3(q[0], q[2], q[1]), 1.5, 5.8)
	# the shell
	k.push(Transform3D(Basis.IDENTITY, AT))
	var rows: Array = []
	for j in 15:
		var r := PackedVector3Array()
		for i in 49:
			r.append(armour(j / 14.0 * PI * 0.5, TAU * i / 48.0))
		rows.append(r)
	k.sheet("gz.nv", rows, true, -1.0)
	var oval := PackedVector2Array()
	var rim := PackedVector3Array()
	for i in 49:
		var p := armour(0.0, TAU * i / 48.0)
		rim.append(Vector3(p.x * 1.005, 0.02, p.z * 1.005))
		if i < 48:
			oval.append(v2(p.x, p.z))
	Rooms.flat_hole(k, "buff", oval, Cd.rect2(-4.0, -4.1, 4.0, 4.1), -0.04, false)
	k.tube("gz.tq", rim, 0.30, 10)
	var knob := k.piece("gate_knob")
	knob.lathe("gz.wh", PackedVector2Array([v2(0.40, -0.10), v2(0.38, 0.04), v2(0.25, 0.10), v2(0.24, 0.13)]), 12)
	knob.lathe("gz.sf", PackedVector2Array([v2(0.25, 0.10), v2(0.22, 0.20), v2(0.11, 0.27), v2(0.0, 0.29)]), 12)
	for i in 40:
		var b := TAU * (i + 0.5) / 40.0
		var p := armour(0.0, b)
		var n := v2(cos(b) / R.x, sin(b) / R.z).normalized()
		k.put("gate_knob", Transform3D(Basis(Vector3(-n.y, 0, n.x), Vector3(n.x, 0, n.y), Vector3(0, -1, 0)).orthonormalized(), Vector3(p.x + n.x * 0.22, 0.02, p.z + n.y * 0.22)))
	for v: Array in [["a", "gz.tq", "gz.wh"], ["b", "gz.bl", "gz.sf"]]:      # a plate of it: one great boss, eight small ones round it
		var s := k.piece("gate_plate_" + str(v[0]))
		s.lathe("gz.wh" if v[0] == "a" else "gz.tq", PackedVector2Array([v2(0.47, -0.07), v2(0.455, 0.012), v2(0.0, 0.012)]), 16)
		s.lathe(v[1], PackedVector2Array([v2(0.275, 0.0), v2(0.262, 0.055), v2(0.17, 0.105), v2(0.07, 0.125)]), 14)
		s.lathe("gilt", PackedVector2Array([v2(0.075, 0.120), v2(0.05, 0.155), v2(0.0, 0.165)]), 10)
		for j in 9:
			var a := TAU * j / 9.0
			s.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * 0.365, 0.0, sin(a) * 0.365)))
			s.lathe(v[2] if v[0] == "b" else "gz.nv", PackedVector2Array([v2(0.098, 0.0), v2(0.085, 0.040), v2(0.04, 0.062), v2(0.0, 0.066)]), 8)
			s.pop()
	var cnt := 0
	for lv in 11:
		var a: float = [0.075, 0.185, 0.305, 0.43, 0.56, 0.695, 0.835, 0.98, 1.13, 1.29, 1.46][lv]
		var q := pow(cos(a), 0.62)
		var round_ := TAU * sqrt((R.x * R.x + R.z * R.z) * 0.5) * q
		var n := maxi(4, int(round_ / 0.97))
		for i in n:
			var b := TAU * (i + 0.5 * (lv % 2)) / n
			var p := armour(a, b)
			var N := (armour(a + 0.01, b) - armour(a - 0.01, b)).cross(armour(a, b + 0.01) - armour(a, b - 0.01)).normalized()
			if N.dot(p) < 0.0:
				N = -N
			var side := N.cross(Vector3.UP).normalized()
			k.put("gate_plate_b" if (lv + i) % 3 == 0 else "gate_plate_a", Transform3D(Basis(side, N, side.cross(N)), p + N * 0.02))
			cnt += 1
	var top := armour(PI * 0.5, 0.0)
	k.put("gate_plate_b", Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.5), top + Vector3(0, 0.02, 0)))
	k.pop()
	_gate_head(k)
	_gate_tail(z, k)
	_belly(z, k)
	# between the shell and the towers: the wall, its walk, and a little door on either side by which the round goes through the beast's back
	for s: float in [-1.0, 1.0]:
		var x0 := 1.0 + minf(s * 4.7, s * 6.6)
		var x1 := 1.0 + maxf(s * 4.7, s * 6.6)
		k.bx("reda", x0, 0.0, 50.0, x1, 8.1, 54.0, 0.0, "bew")
		k.bx("reda", x0, 8.1, 53.4, x1, 9.1, 54.0, 0.0, "bew")
		k.bx("cal", x0, 9.1, 53.3, x1, 9.24, 54.16, 0.0, "ew")
		k.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(1.0 + s * 4.72, 8.1, 51.6)))
		k.bx("buff", -0.95, 0.0, -1.6, 0.95, 2.62, 0.0, 0.0, "bs")
		var door := {"s": 0.0, "w": 1.0, "h": 2.1, "head": "persian", "n": 8, "orders": [[0.09, -0.04, "gz.tq"]], "rev": "cu.cm", "deep": 0.3, "sill": "", "fill": "maho", "fill_d": 0.26, "shut": true}
		k.skin("buff", -0.95, 0.95, 0.0, 2.62, [Cd.hole(door)])
		k.opening(door)
		k.bx("cal", -1.05, 2.60, -1.6, 1.05, 2.74, 0.10, 0.02, "n")
		k.pop()
	z.thing({"id": "yard.gate", "p": Vector3(1.0, 6.4, 59.4), "kind": "look", "reach": 14.0})


static func _gate_head(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.0, 7.75, 56.4)))
	var W := [1.75, 1.92, 1.98, 1.95, 1.86, 1.74, 1.60, 1.40, 1.02, 0.0]
	var H := [1.70, 1.96, 2.04, 1.98, 1.86, 1.72, 1.55, 1.30, 0.92, 0.0]
	var Zs := [0.0, 0.7, 1.4, 2.1, 2.8, 3.45, 4.0, 4.42, 4.66, 4.72]
	var rows: Array = []
	for j in W.size():
		var r := PackedVector3Array()
		for i in 33:
			var b := TAU * i / 32.0
			var sq := pow(absf(sin(b)), 0.86) * signf(sin(b))
			r.append(Vector3(pow(absf(cos(b)), 0.86) * signf(cos(b)) * float(W[j]), sq * float(H[j]) * (1.0 if sq > 0.0 else 1.10) - 0.055 * float(Zs[j]) + 0.05 * sin(float(Zs[j]) * 5.0) * (1.0 if j < 6 else 0.0), Zs[j]))
		rows.append(r)
	k.sheet("buff", rows, true, 1.0)
	# its cap: three rows of plates, the colours of the shell
	for j in 5:
		var zz := 0.55 + 0.80 * j
		var n: int = [5, 5, 4, 3, 2][j]
		for i in n:
			var b := PI * 0.5 + (i - (n - 1) * 0.5) * 0.40
			var jj := clampi(int(zz / 0.7), 0, 7)
			var p := Vector3(cos(b) * float(W[jj]) * 0.98, sin(b) * float(H[jj]) - 0.055 * zz + 0.02, zz)
			var N := Vector3(cos(b), sin(b) * 1.1, 0.10 + 0.10 * j).normalized()
			var side := N.cross(Vector3.BACK).normalized()
			k.put("gate_plate_a" if (i + j) % 2 == 0 else "gate_plate_b", Transform3D(Basis(side, N, side.cross(N)).scaled(Vector3.ONE * 0.88), p))
	for s: float in [-1.0, 1.0]:      # eyes that have seen a great many carts: a heavy lid, and a fold under it
		k.push(Transform3D(Basis(Vector3.UP, s * 1.12) * Basis(Vector3.RIGHT, 0.06), Vector3(s * 1.60, 0.42, 2.45)))
		k.ball("gz.wh", Vector3.ZERO, 0.40, 18, 0.86)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.14), Vector3(0, -0.02, 0)))
		k.lathe("gz.sf", PackedVector2Array([v2(0.245, 0.318), v2(0.20, 0.352), v2(0.12, 0.388), v2(0.10, 0.394)]), 18)
		k.lathe("obs", PackedVector2Array([v2(0.125, 0.384), v2(0.07, 0.402), v2(0.0, 0.408)]), 14)
		k.pop()
		var lid: Array = []
		for j in 6:
			var r := PackedVector3Array()
			for i in 13:
				var a := PI * i / 12.0
				var e := lerpf(-0.15, 1.45, j / 5.0)
				r.append(Vector3(cos(a) * 0.45, sin(e) * 0.42 * sin(a) * 0.98 + 0.02, cos(e) * 0.45 * sin(a)))
			lid.append(r)
		k.sheet("buff", lid, false, 1.0, true)
		k.tube("cu.br", PackedVector3Array([Vector3(-0.46, -0.10, 0.02), Vector3(-0.28, -0.32, 0.27), Vector3(0.0, -0.40, 0.36), Vector3(0.28, -0.32, 0.27), Vector3(0.46, -0.10, 0.02)]), 0.045, 6)
		k.pop()
		k.ball("obs", Vector3(s * 0.46, 0.12, 4.60), 0.17, 12, 1.15)      # nostrils
		k.push(Transform3D(Basis(Vector3.BACK, -s * 0.5), Vector3(s * 1.62, 1.42, 0.9)))      # ears
		k.ball("buff", Vector3.ZERO, 0.42, 14, 1.35)
		k.ball("ad.pk", Vector3(s * 0.10, 0.02, 0.20), 0.27, 12, 1.4)
		k.pop()
	var lip := PackedVector3Array()
	for j in 15:
		var t := j / 14.0 * 2.0 - 1.0
		lip.append(Vector3(t * 1.52, -0.62 - 0.30 * (1.0 - t * t) + 0.16 * pow(absf(t), 3.0), 4.62 - 1.35 * pow(absf(t), 2.4)))
	k.tube("cu.br", lip, 0.05, 6)
	k.pop()
	for s: float in [-1.0, 1.0]:      # it rests its chin on three courses of stone
		for j in 3:
			k.bx("cu.cm", 1.0 + s * 1.0 - 0.34, 5.30 - 0.0 + 0.30 * j - 0.30, 56.4, 1.0 + s * 1.0 + 0.34, 5.32 + 0.30 * j, 57.0 + 0.62 * j, 0.03, "n")


static func _gate_tail(z: Node3D, k: Cd) -> void:
	var line := Garden.snake([v2(45.4, 7.3), v2(43.2, 7.5), v2(41.2, 8.6), v2(40.2, 10.6), v2(40.6, 12.6), v2(42.2, 13.6)], 0.24)      # (z, y)
	var L := Garden.long(line)
	var off := func(s: float) -> float: return 1.0 + 3.4 * pow(clampf(s / L, 0.0, 1.0), 1.6)
	var n := 13
	for j in n:
		var s := L * j / (n - 1)
		var q: Array = Garden.along(line, s)
		var q2: Array = Garden.along(line, minf(s + 0.2, L))
		var p := Vector3(off.call(s), (q[0] as Vector2).y, (q[0] as Vector2).x)
		var way := Vector3(float(off.call(s + 0.2)) - float(off.call(s)), (q[1] as Vector2).y * 0.2, (q[1] as Vector2).x * 0.2).normalized()
		if way.length() < 0.5:
			way = Vector3.UP
		var X := way.cross(Vector3.RIGHT).normalized() if absf(way.x) < 0.9 else way.cross(Vector3.UP).normalized()
		var r := lerpf(1.45, 0.34, pow(float(j) / (n - 1), 0.85))
		var h := L / (n - 1) * 0.60
		k.push(Transform3D(Basis(X, way, X.cross(way)), p))
		k.lathe("buff", PackedVector2Array([v2(r * 0.78, -h), v2(r * 0.96, -h * 0.72), v2(r, 0.0), v2(r * 0.94, h * 0.62), v2(r * 0.72, h)]), 22)
		k.lathe("gz.tq" if j % 2 == 0 else "gz.sf", PackedVector2Array([v2(r * 0.99, -h * 0.30), v2(r * 1.07, -h * 0.16), v2(r * 1.07, h * 0.16), v2(r * 0.97, h * 0.30)]), 22)
		if j == n - 1:
			k.ball("gilt", Vector3(0, h, 0), r * 0.78, 16, 1.0)
		k.pop()
	# at its end a bell, one stroke for every load
	var tip := Vector3(off.call(L), line[-1].y, line[-1].x)
	k.tube("iron", PackedVector3Array([tip, tip - Vector3(0, 1.3, 0)]), 0.035, 7)
	k.push(Transform3D(Basis.IDENTITY, tip - Vector3(0, 2.35, 0)))
	k.lathe("bron", PackedVector2Array([v2(0.62, 0.0), v2(0.60, 0.10), v2(0.50, 0.26), v2(0.43, 0.52), v2(0.40, 0.80), v2(0.30, 0.98), v2(0.10, 1.06), v2(0.0, 1.07)]), 26)
	k.lathe("bron", PackedVector2Array([v2(0.0, 0.94), v2(0.34, 0.86), v2(0.39, 0.52), v2(0.56, 0.0), v2(0.62, 0.0)]), 26, 0.0, TAU, true)
	for y: float in [0.13, 0.36, 0.72]:
		k.lathe("gilt.2", PackedVector2Array([v2(0.0, y - 0.022), v2(0.60 - 0.30 * y + 0.02, y - 0.020), v2(0.60 - 0.30 * y + 0.035, y), v2(0.60 - 0.30 * y + 0.02, y + 0.020), v2(0.0, y + 0.022)]), 26)
	k.ball("iron", Vector3(0, -0.02, 0), 0.11, 12)
	k.pop()
	k.tube("rope", PackedVector3Array([tip - Vector3(0, 2.4, 0), tip - Vector3(-0.05, 7.0, 0.1), Vector3(tip.x + 0.1, 1.55, tip.z)]), 0.022, 6)
	Parts.tassel(k, "sk.cr", Vector3(tip.x + 0.1, 1.55, tip.z), 1.5)
	z.thing({"id": "yard.bell", "p": Vector3(tip.x + 0.1, 1.5, tip.z), "kind": "use", "reach": 2.0})


## inside it: a barrel of white ribs, and along both sides stones at the height of a man's load, so that he can put it down without taking it off
static func _belly(z: Node3D, k: Cd) -> void:
	var l := Cd._vault_line("persian", 4.0, 0.0, 12)
	k.push(Transform3D(Basis.IDENTITY, Vector3(1.0, 3.1, 0.0)))
	k.barrel("ad.#c98f6a", "persian", 4.0, 0.0, 47.35, 55.55, {"n": 12})
	for j in 9:
		var zz := 47.75 + 0.925 * j
		var q: Array = Cd.on_vault_line(l, v2(-3.99, zz), v2(3.99, zz), 26)
		k.strap("cal", q[0], q[1], 0.26, 0.20)
	var hi: float = Cd.on_vault(l, 0.0)[0]
	for j in 9:
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, hi - 0.24, 47.75 + 0.925 * j)))
		k.lathe("cal", PackedVector2Array([v2(0.0, -0.20), v2(0.20, -0.20), v2(0.27, -0.05), v2(0.27, 0.05), v2(0.20, 0.20), v2(0.0, 0.20)]), 14)
		k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		var x := 1.0 + s * 4.0
		k.quad("ad.#c98f6a", Vector3(x, -0.2, 47.35), Vector3(x, -0.2, 55.55), Vector3(x, 3.12, 55.55), Vector3(x, 3.12, 47.35), Vector3(-s, 0, 0))
		k.bx("cal", minf(x, x - s * 0.10), 3.02, 47.35, maxf(x, x - s * 0.10), 3.18, 55.55, 0.02, "ns")
		var a := 1.0 + s * 3.30
		for j in 4:      # the resting stones: a shelf at 1.4 over the floor, a step before it for whoever is short
			var z0 := 47.7 + 1.95 * j
			var y := gate_y(z0 + 0.9)
			k.bx("cu.gy", minf(a, x), y - 0.3, z0, maxf(a, x), y + 1.38, z0 + 1.78, 0.03, "b" + ("e" if s > 0.0 else "w"))
			k.sol_box(minf(a, x), y - 0.3, z0, maxf(a, x), y + 1.38, z0 + 1.78)
			k.bx("cu.gy", minf(a, a - s * 0.36), y - 0.3, z0 + 0.12, maxf(a, a - s * 0.36), y + 0.42, z0 + 1.66, 0.03, "b")
			k.sol_box(minf(a, a - s * 0.36), y - 0.3, z0 + 0.12, maxf(a, a - s * 0.36), y + 0.42, z0 + 1.66)
			if (j + int(s > 0.0)) % 2 == 0:
				k.put(Shed.sack(k, (j * 3 + int(s)) % 4), Transform3D(Basis(Vector3.UP, 0.5 * s + j), Vector3(1.0 + s * 3.64, y + 1.38, z0 + 0.55)))
			elif j != 3:
				k.put(Shed.basket(k, ["plum", "saff", "orange"][j % 3]), Transform3D(Basis(Vector3.UP, j), Vector3(1.0 + s * 3.62, y + 1.38, z0 + 1.0)))
		# the leaves stand open against the far end
		k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(1.0 + s * 2.10, 0.50, 54.45)))
		k.bx("maho", -1.05, 0.02, -0.07, 1.05, 4.55, 0.07, 0.01)
		for y: float in [0.45, 1.6, 2.75, 3.9]:
			k.bx("iron", -1.02, y, -0.085, 1.02, y + 0.10, 0.085, 0.004)
			for i in 7:
				for f: float in [-1.0, 1.0]:
					k.ball("iron", Vector3(-0.9 + 0.3 * i, y + 0.05, f * 0.085), 0.030, 6)
		k.sol_box(-1.05, 0.0, -0.08, 1.05, 4.55, 0.08)
		k.pop()
		k.put(Parts.glass_lamp(k, 1.5, 1.5, "g.amber"), Transform3D(Basis.IDENTITY, Vector3(1.0 + s * 1.7, 5.75, 51.4)))
		z.omni(Vector3(1.0 + s * 1.7, 4.1, 51.4), WARM, 1.5, 9.0, {"role": "eve", "by": 0.5, "nogi": true, "shadow": s > 0.0})
	z.probe(Vector3(1.0, 3.0, 51.4), Vector3(8.4, 7.4, 9.2), {"interior": true, "box": true, "ambc": Color(0.72, 0.70, 0.72), "ambe": 0.32, "off": Vector3(0, -0.6, 0)})
	z.thing({"id": "yard.rests", "p": Vector3(-2.2, 1.6, 50.0), "kind": "sit", "reach": 2.0})
	z.thing({"id": "yard.belly", "p": Vector3(1.0, 5.2, 51.4), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ the balance
const PIVOT := Vector3(4.0, 7.3, 33.0)
const SHORT := 3.0
const LONG := 8.0


static func _duck(k: Cd, s: float, key: String) -> String:
	var nm := "duck_%d_%s" % [int(s * 100), key]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.push(Transform3D(Basis.from_scale(Vector3(0.62, 0.62, 1.0) * s), Vector3(0, 0.24 * s, 0)))
	p.ball(key, Vector3.ZERO, 0.46, 22, 0.86)
	p.pop()
	p.prism(key, PackedVector2Array([v2(-0.17 * s, -0.30 * s), v2(0.17 * s, -0.30 * s), v2(0.20 * s, 0.0), v2(0.16 * s, 0.28 * s), v2(-0.16 * s, 0.28 * s), v2(-0.20 * s, 0.0)]), 0.0, 0.06 * s, {"bot": false, "top": false})
	p.tube(key, PackedVector3Array([Vector3(0, 0.24, 0.34) * s, Vector3(0, 0.37, 0.42) * s, Vector3(0, 0.50, 0.38) * s, Vector3(0, 0.565, 0.26) * s, Vector3(0, 0.55, 0.12) * s, Vector3(0, 0.53, 0.02) * s]), [0.105 * s, 0.095 * s, 0.085 * s, 0.080 * s, 0.078 * s, 0.076 * s], 12, true)
	p.ball(key, Vector3(0, 0.545, 0.0) * s, 0.098 * s, 14, 0.92)
	p.tube(key, PackedVector3Array([Vector3(0, 0.53, -0.06) * s, Vector3(0, 0.505, -0.15) * s, Vector3(0, 0.475, -0.235) * s]), [0.055 * s, 0.040 * s, 0.026 * s], 9, true)
	p.tube(key, PackedVector3Array([Vector3(0, 0.33, -0.36) * s, Vector3(0, 0.40, -0.50) * s, Vector3(0, 0.45, -0.58) * s]), [0.11 * s, 0.060 * s, 0.018 * s], 9, true)
	for sx: float in [-1.0, 1.0]:      # a wing's line; an eye that is shut
		p.tube("gilt.2", PackedVector3Array([Vector3(sx * 0.20, 0.36, 0.22) * s, Vector3(sx * 0.285, 0.28, 0.02) * s, Vector3(sx * 0.235, 0.32, -0.22) * s, Vector3(sx * 0.12, 0.42, -0.36) * s]), 0.010 * s, 5)
		p.tube("gilt.2", PackedVector3Array([Vector3(sx * 0.080, 0.565, 0.035) * s, Vector3(sx * 0.096, 0.548, 0.005) * s, Vector3(sx * 0.080, 0.560, -0.028) * s]), 0.006 * s, 4)
	return nm


static func _balance(z: Node3D, k: Cd) -> void:
	# two trestles of red lacquer, the beam between them, a small roof over what turns
	for x: float in [-0.40, 0.40]:
		for s: float in [-1.0, 1.0]:
			var a := Vector3(PIVOT.x + x, 0.35, PIVOT.z + s * 2.35)
			var b := Vector3(PIVOT.x + x, 8.55, PIVOT.z + s * 0.16)
			k.tube("lq.cr", PackedVector3Array([a, b]), 0.17, 8, true)
			for t: float in [0.03, 0.27, 0.55, 0.83]:
				var c := a.lerp(b, t)
				k.push(Transform3D(Basis(Vector3.RIGHT, -s * 0.262), c))
				k.lathe("gilt", PackedVector2Array([v2(0.17, -0.07), v2(0.195, -0.05), v2(0.195, 0.05), v2(0.17, 0.07)]), 12)
				k.pop()
			k.sol_hull(PackedVector3Array([a + Vector3(-0.2, -0.35, 0.2), a + Vector3(0.2, -0.35, 0.2), a + Vector3(-0.2, -0.35, -0.2), a + Vector3(0.2, -0.35, -0.2), b + Vector3(-0.2, 0, 0.2), b + Vector3(0.2, 0, 0.2), b + Vector3(-0.2, 0, -0.2), b + Vector3(0.2, 0, -0.2)]))
		for y: float in [2.55, 5.05]:
			var w := lerpf(2.35, 0.16, (y - 0.35) / 8.2)
			k.bx("lq.cr", PIVOT.x + x - 0.09, y - 0.13, PIVOT.z - w - 0.1, PIVOT.x + x + 0.09, y + 0.13, PIVOT.z + w + 0.1, 0.02)
	for s: float in [-1.0, 1.0]:
		k.bx("cu.sl", PIVOT.x - 0.95, -0.1, PIVOT.z + s * 2.38 - 0.42, PIVOT.x + 0.95, 0.42, PIVOT.z + s * 2.38 + 0.42, 0.05, "b")
		k.sol_box(PIVOT.x - 0.95, 0.0, PIVOT.z + s * 2.38 - 0.42, PIVOT.x + 0.95, 0.42, PIVOT.z + s * 2.38 + 0.42)
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), PIVOT + Vector3(0.62, 0, 0)))
	k.lathe("gilt", PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.16, 0.04), v2(0.12, 0.10), v2(0.10, 0.10), v2(0.10, 1.14), v2(0.12, 1.14), v2(0.16, 1.20), v2(0.12, 1.24), v2(0.0, 1.24)]), 16)
	k.pop()
	Shell.hipped(k, "rf.go", PIVOT + Vector3(0, 1.45, 0), 1.35, 1.05, 0.95, {"ridge": 0.25, "fin": 1.0})
	k.bx("lq.cr", PIVOT.x - 0.75, 8.42, PIVOT.z - 0.5, PIVOT.x + 0.75, 8.74, PIVOT.z + 0.5, 0.03)
	# an arc of brass with the pointer before it
	var arc := PackedVector2Array()
	for j in 13:
		var a := (j - 6) * 0.045
		arc.append(v2(sin(a) * 2.30, -cos(a) * 2.30))
	k.push(Transform3D(Basis.IDENTITY, PIVOT + Vector3(0, 0, 0.56)))
	k.mould("brass", arc, Cd.prof_flat(-0.06, 0.12, 0.03, 0.006), false)
	for j in 13:
		k.push(Transform3D(Basis.IDENTITY, Vector3(arc[j].x * 1.0, arc[j].y * 1.0, 0.03)))
		k.ball("lq.cr" if j % 3 == 0 else "gz.wh", Vector3.ZERO, 0.030 if j % 3 == 0 else 0.018, 8)
		k.pop()
	k.bx("lq.cr", -0.05, -2.36, -0.62, 0.05, -2.24, 0.02, 0.0)
	k.pop()
	# the pit under the platform
	k.band("cu.sl", Cd.rect2(-0.98, 30.0, 2.98, 36.0), Cd.rect2(-0.72, 30.24, 2.72, 35.76), 0.012)
	for q: Array in [[v2(-0.72, 30.24), v2(2.72, 30.24), v2(1, 33)], [v2(-0.72, 35.76), v2(2.72, 35.76), v2(1, 33)], [v2(-0.72, 30.24), v2(-0.72, 35.76), v2(1, 33)], [v2(2.72, 30.24), v2(2.72, 35.76), v2(1, 33)]]:
		var L := k.on_wall(q[0], q[1], q[2], -0.5)
		k.quad("cu.sl", Vector3(0, 0, 0), Vector3(L, 0, 0), Vector3(L, 0.515, 0), Vector3(0, 0.515, 0), Vector3(0, 0, 1))
		k.pop()
	k.flat("cu.bk", Cd.rect2(-0.72, 30.24, 2.72, 35.76), -0.5)
	# what moves: the beam ...
	var b := Cd.new()
	var n := 23
	for j in n:
		var x0 := lerpf(-SHORT - 0.35, LONG + 0.35, float(j) / n)
		var x1 := lerpf(-SHORT - 0.35, LONG + 0.35, float(j + 1) / n)
		var r := func(x: float) -> float: return 0.235 - 0.013 * absf(x)
		b.push(Transform3D(Basis(Vector3.RIGHT, PI / 8.0), Vector3.ZERO))
		b.tube("lq.cr" if j % 2 == 0 else "lq.wh", PackedVector3Array([Vector3(x0, 0, 0), Vector3(x1, 0, 0)]), [r.call(x0), r.call(x1)], 8, j == 0 or j == n - 1)
		b.pop()
		if j > 0:
			b.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x0, 0, 0)))
			b.lathe("gilt", PackedVector2Array([v2(float(r.call(x0)) - 0.01, -0.03), v2(float(r.call(x0)) + 0.022, -0.02), v2(float(r.call(x0)) + 0.022, 0.02), v2(float(r.call(x0)) - 0.01, 0.03)]), 12)
			b.pop()
	b.tube("brass", PackedVector3Array([Vector3(0, -0.2, 0.56), Vector3(0, -1.5, 0.60), Vector3(0, -2.26, 0.60)]), [0.05, 0.030, 0.008], 6, true)
	b.bx("brass", -0.06, -0.24, 0.10, 0.06, -0.14, 0.60, 0.01)
	for q: Array in [[-SHORT, 0.42], [LONG, 0.42], [4.9, 0.36]]:
		b.tube("iron", PackedVector3Array([Vector3(q[0], 0.24, 0), Vector3(float(q[0]) + 0.14, 0.05, 0), Vector3(q[0], -float(q[1]), 0), Vector3(float(q[0]) - 0.14, 0.05, 0), Vector3(q[0], 0.24, 0)]), 0.030, 7)
	b.ball("copp", Vector3(4.9, -0.86, 0), 0.40, 22, 1.12)      # what is shoved along it
	b.push(Transform3D(Basis.IDENTITY, Vector3(4.9, -0.86, 0)))
	b.lathe("gilt", PackedVector2Array([v2(0.395, -0.06), v2(0.425, -0.03), v2(0.425, 0.03), v2(0.395, 0.06)]), 22)
	b.pop()
	var beam: Node3D = z.mover("Beam", b, Transform3D(Basis.IDENTITY, PIVOT))
	# ... the pan and its ducks ...
	var pan := Cd.new()
	pan.push(Transform3D(Basis.IDENTITY, Vector3(0, -6.05, 0)))
	pan.lathe("copp", PackedVector2Array([v2(0.0, 0.0), v2(0.5, 0.05), v2(0.84, 0.22), v2(0.98, 0.42), v2(1.02, 0.42)]), 32)
	pan.lathe("gbeat", PackedVector2Array([v2(1.0, 0.43), v2(0.96, 0.42), v2(0.82, 0.235), v2(0.5, 0.07), v2(0.0, 0.02)]), 32)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		pan.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.0, 0.42, sin(a) * 1.0), Vector3(0, 5.55, 0)]), 0.018, 6)
		pan.ball("gilt", Vector3(cos(a) * 1.0, 0.44, sin(a) * 1.0), 0.055, 8)
	for q: Array in [[0.30, 0.10, 0.9, "blk", 0.4], [-0.38, 0.22, 0.75, "alab", 2.0], [-0.06, -0.46, 0.6, "blk", -1.0]]:
		pan.put_flat(_duck(pan, q[2], q[3]), Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[0], 0.07, q[1])), pan)
	pan.pop()
	var pn: Node3D = z.mover("Pan", pan, Transform3D(Basis.IDENTITY, PIVOT + Vector3(LONG, 0, 0)))
	# ... and the platform, a cart of wool on it
	var t := Cd.new()
	t.push(Transform3D(Basis.IDENTITY, Vector3(0, -PIVOT.y, 0)))
	t.bx("plank", -1.70, -0.10, -2.74, 1.70, 0.014, 2.74, 0.0, "b")
	for x: float in [-1.70, 0.0, 1.70]:
		t.bx("maho", x - 0.09, -0.24, -2.74, x + 0.09, 0.022, 2.74, 0.01)
	for s: float in [-1.0, 1.0]:
		t.bx("iron", -1.72, -0.12, s * 2.70 - 0.05, 1.72, 0.030, s * 2.70 + 0.05, 0.005)
		t.bx("maho", -1.86, 4.62, s * 2.66 - 0.10, 1.86, 4.84, s * 2.66 + 0.10, 0.02)
		t.bx("maho", s * 1.66 - 0.10, 4.60, -2.66, s * 1.66 + 0.10, 4.82, 2.66, 0.02)
		for s2: float in [-1.0, 1.0]:
			var cl := PackedVector3Array()
			var cr: Array = []
			for j in 47:
				cl.append(Vector3(s * 1.62, 0.02 + 0.1 * j, s2 * 2.62))
				cr.append(0.030 if j % 2 == 0 else 0.013)
			t.tube("iron", cl, cr, 6)
			t.tube("iron", PackedVector3Array([Vector3(s * 1.62, 4.72, s2 * 2.62), Vector3(0, 6.86, 0)]), 0.026, 6)
	t.put_flat(Shed.cart(t, "wool", true), Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0.2)), t)
	t.pop()
	var pl: Node3D = z.mover("Platform", t, Transform3D(Basis.IDENTITY, PIVOT + Vector3(-SHORT, 0, 0)))
	k.sol_box(-0.4, 0.0, 31.6, 2.4, 1.5, 34.8)
	var st := {"t": 0.0}
	z.tick(func(dt: float) -> void:
		st["t"] = fmod(float(st["t"]) + dt, 6283.0)
		var a := 0.0085 * sin(float(st["t"]) * 0.55) + 0.0040 * sin(float(st["t"]) * 1.31)
		beam.rotation.z = a
		pn.position.y = PIVOT.y + LONG * sin(a)
		pl.position.y = PIVOT.y - SHORT * sin(a))
	# the weights: ducks asleep, black stone and alabaster, the largest as long as a child
	for j in 3:
		k.bx("cu.gy", 7.6, 0.0, 28.6 + 0.52 * j, 13.0, 0.84 - 0.27 * j, 29.2 + 0.52 * j, 0.03, "b")
		k.sol_box(7.6, 0.0, 28.6 + 0.52 * j, 13.0, 0.84 - 0.27 * j, 29.2 + 0.52 * j)
	for q: Array in [[8.3, 0, 1.25, "blk"], [9.6, 0, 1.15, "alab"], [10.8, 0, 1.0, "blk"], [11.9, 0, 0.9, "alab"], [8.1, 1, 0.74, "alab"], [8.9, 1, 0.66, "blk"], [9.6, 1, 0.58, "blk"], [10.3, 1, 0.50, "alab"], [10.9, 1, 0.42, "blk"], [8.0, 2, 0.34, "blk"], [8.5, 2, 0.30, "alab"], [8.95, 2, 0.26, "blk"], [9.35, 2, 0.22, "alab"], [9.7, 2, 0.18, "blk"], [10.0, 2, 0.14, "blk"]]:
		k.put(_duck(k, q[2], q[3]), Transform3D(Basis(Vector3.UP, 1.9 + 0.7 * sin(float(q[0]) * 5.0)), Vector3(q[0], 0.84 - 0.27 * int(q[1]), 28.9 + 0.52 * int(q[1]) + (0.06 if int(q[1]) > 0 else 0.0))))
	# the clerk's table, and on the wall of the servants' houses the chair in which the Sultan is weighed
	Rooms.furnish(z, {"c": v2(7.4, 36.2), "y": 0.0}, [["xanadu_works_scribe_desk", 0.0, 0.0, 200.0], ["xanadu_common_stool", 0.3, 0.9, 10.0], ["xanadu_works_tally_board", 1.7, -0.3, 200.0, 0.0, 1.2], ["xanadu_works_weigh_scale", -1.5, 0.2, 170.0]])
	var seat := Craft.seat_of_state(k, "cr", "sun")
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-9.86, 0.0, 33.4)))
	for s: float in [-1.0, 1.0]:
		k.bx("lq.cr", s * 0.78 - 0.07, 1.90, 0.0, s * 0.78 + 0.07, 2.06, 1.30, 0.02)
		k.tube("lq.cr", PackedVector3Array([Vector3(s * 0.78, 1.25, 0.02), Vector3(s * 0.78, 1.93, 1.0)]), 0.04, 7)
	k.bx("plank", -0.95, 2.06, 0.02, 0.95, 2.11, 1.32, 0.01)
	k.pop()
	k.put(seat, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-9.10, 2.11, 33.4)))
	# a brass pin in the trestle for every year it has carried them, each higher than the last
	for j in 17:
		var y := 0.95 + 0.0105 * j * j * 0.55 + 0.045 * j
		var w := lerpf(2.35, 0.16, (y - 0.35) / 8.2)
		k.ball("brass", Vector3(PIVOT.x - 0.58, y, PIVOT.z + w), 0.024, 8)
	z.thing({"id": "yard.balance", "p": Vector3(4.0, 4.6, 33.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "yard.ducks", "p": Vector3(9.6, 1.0, 29.4), "kind": "look", "reach": 3.0})
	z.thing({"id": "yard.pins", "p": Vector3(3.4, 1.6, 35.0), "kind": "read", "reach": 2.0})
	z.thing({"id": "yard.chair", "p": Vector3(-9.0, 2.7, 33.4), "kind": "look", "reach": 4.0})


# ------------------------------------------------------------------ the dyers' pits
## a surface whose UVs say which vat it belongs to: rows of points, uvs(point) -> Vector2 (the facing: as `sheet` has it, or `sg` -1)
static func inked(k: Cd, key: String, rows: Array, uvs: Callable, sg := 1.0, up := Vector3.UP) -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var m := rows.size()
	var n := (rows[0] as PackedVector3Array).size()
	var shut := (rows[0] as PackedVector3Array)[0].distance_to((rows[0] as PackedVector3Array)[n - 1]) < 1e-4
	for j in m:
		var r: PackedVector3Array = rows[j]
		for i in n:
			var i0 := i - 1 if i > 0 else (n - 2 if shut else 0)
			var i1 := i + 1 if i < n - 1 else (1 if shut else n - 1)
			var du := r[i1] - r[i0]
			var dv: Vector3 = (rows[mini(j + 1, m - 1)] as PackedVector3Array)[i] - (rows[maxi(j - 1, 0)] as PackedVector3Array)[i]
			var c := dv.cross(du) * sg
			var nn := (k.xf.basis * (c if c.length() > 1e-9 else up)).normalized()
			var t := (k.xf.basis * (du if du.length() > 1e-6 else Vector3.RIGHT)).normalized()
			b.v.append(k.xf * r[i])
			b.n.append(nn)
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(uvs.call(r[i], j, i))
	for j in m - 1:
		for i in n - 1:
			var a := base + j * n + i
			for tri: Array in [[a, a + 1, a + n + 1], [a, a + n + 1, a + n]]:
				var c := (b.v[tri[1]] - b.v[tri[0]]).cross(b.v[tri[2]] - b.v[tri[0]])
				if c.length() < 1e-10:
					continue
				if c.dot(b.n[tri[0]] + b.n[tri[1]] + b.n[tri[2]]) < 0.0:
					b.i.append_array(PackedInt32Array(tri))
				else:
					b.i.append_array(PackedInt32Array([tri[0], tri[2], tri[1]]))


static func _vat(k: Cd, c: Vector2, uo: Vector2) -> void:
	var hexa := PackedVector3Array()
	var n := 24
	for j in n + 1:
		var a := TAU * j / n
		var d := fposmod(a, PI / 3.0) - PI / 6.0
		hexa.append(Vector3(c.x + cos(a) * VAT / cos(d), DECK, c.y + sin(a) * VAT / cos(d)))
	var ring := func(r: float, y: float) -> PackedVector3Array:
		var p := PackedVector3Array()
		for j in n + 1:
			p.append(Vector3(c.x + cos(TAU * j / n) * r, y, c.y + sin(TAU * j / n) * r))
		return p
	var uv := func(p: Vector3, _j: int, _i: int) -> Vector2: return v2(p.x - c.x, p.z - c.y) + uo
	inked(k, "dye.p", [hexa, ring.call(0.79, DECK), ring.call(0.745, DECK + 0.005)], uv)
	inked(k, "dye.p", [ring.call(0.745, DECK), ring.call(0.728, DECK + 0.055), ring.call(0.690, DECK + 0.070), ring.call(0.655, DECK + 0.055), ring.call(0.640, DECK), ring.call(0.637, DECK - 0.24)], uv)
	inked(k, "dye", [ring.call(0.639, DECK - 0.17), ring.call(0.33, DECK - 0.17), ring.call(0.0, DECK - 0.17)], uv)


## a skein over a pole: what goes round is wool; at (its middle) under the pole
static func _skein(k: Cd, at: Vector3, uo: Vector2, w: float, h: float, turn: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, turn), at))
	var rows: Array = []
	for j in 15:
		var a := TAU * j / 14.0
		var c := Vector3(0, -h * 0.5 + h * 0.5 * cos(a), 0.052 * sin(a) + 0.012 * sin(a * 2.0))
		var t := Vector3(0, -h * 0.5 * sin(a), 0.052 * cos(a)).normalized()
		var N := t.cross(Vector3.RIGHT)
		var r := PackedVector3Array()
		var ww := w * (0.86 + 0.24 * cos(a))
		for i in 7:
			var b := TAU * i / 6.0
			r.append(c + Vector3.RIGHT * ww * cos(b) + N * 0.030 * sin(b))
		rows.append(r)
	var uv := func(p: Vector3, j: int, _i: int) -> Vector2: return v2(p.x, h * (j / 14.0 - 0.5) * 2.0) + uo
	inked(k, "dye.w", rows, uv, 1.0)
	k.pop()


static func _pits(z: Node3D, k: Cd) -> void:
	var col := VAT * sqrt(3.0)      # from one column of cells to the next
	var had := {}
	var list: Array = []
	for j in 9:
		for i in 5:
			var c := v2(-6.25 + col * i, (-39.0 if j < 3 else -35.72) + 2.0 * VAT * (j + 0.5 * (i % 2)))
			had[Vector2i(i, j)] = c
			list.append([c, [7, 6, 5, 2, 0, 1, 8, 3, 9][j], [0, 1, 2, 3, 4][i]])
	for q: Array in list:
		var c: Vector2 = q[0]
		_vat(k, c, v2(10.0 * int(q[1]), 10.0 * int(q[2])))
		k.sol_cyl(Vector3(c.x, 0.0, c.y), VAT * 1.05, DECK + 0.05)
		for e in 6:      # the deck's sides, where no other vat stands
			var a := PI / 6.0 + PI / 3.0 * e
			var m := c + v2(cos(a), sin(a)) * VAT * 2.0
			var open := true
			for q2: Array in list:
				if (q2[0] as Vector2).distance_to(m) < 0.2:
					open = false
			if open:
				var p0 := c + v2(cos(a - PI / 6.0), sin(a - PI / 6.0)) * VAT / cos(PI / 6.0)
				var p1 := c + v2(cos(a + PI / 6.0), sin(a + PI / 6.0)) * VAT / cos(PI / 6.0)
				var uo := v2(10.0 * int(q[1]), 10.0 * int(q[2]))
				inked(k, "dye.p", [PackedVector3Array([Vector3(p0.x, 0.0, p0.y), Vector3(p1.x, 0.0, p1.y)]), PackedVector3Array([Vector3(p0.x, DECK, p0.y), Vector3(p1.x, DECK, p1.y)])],
					func(p: Vector3, jj: int, ii: int) -> Vector2: return v2((ii - 0.5) * 0.95, 1.36 - 0.62 * jj) + uo, 1.0 if (p1 - p0).orthogonal().dot(m - c) > 0.0 else -1.0)
	# over every other row a pole of what has come out of it, still running
	for j in [0, 2, 4, 6, 8]:
		var zz: float = (had[Vector2i(0, j)] as Vector2).y + 0.42
		var dy: int = [7, 6, 5, 2, 0, 1, 8, 3, 9][j]
		for x: float in [-7.0, 0.30]:
			k.tube("beam", PackedVector3Array([Vector3(x, 0.0, zz), Vector3(x + 0.03, 2.60, zz)]), [0.065, 0.045], 7, true)
			for s: float in [-1.0, 1.0]:
				k.tube("beam", PackedVector3Array([Vector3(x + 0.02, 2.36, zz), Vector3(x + 0.02, 2.62, zz + s * 0.10)]), [0.035, 0.022], 6, true)
		k.tube("bamb", PackedVector3Array([Vector3(-7.45, 2.52, zz), Vector3(-3.4, 2.44, zz), Vector3(0.75, 2.52, zz)]), 0.036, 8, true)
		for i in 10:
			var x := -6.55 + 0.66 * i
			if (i * 7 + j) % 11 == 3:
				continue
			_skein(k, Vector3(x, 2.50 - 0.07 * sin(PI * (x + 7.0) / 7.3), zz), v2(10.0 * dy, 10.0 * mini(4, i / 2)), 0.092 + 0.012 * sin(x * 9.0), 0.86 + 0.10 * sin(x * 5.0 + j), 0.10 * sin(x * 13.0 + j))
	# planks to stand on, a stirring pole left in a vat, buckets
	for q: Array in [[-5.5, -36.4, 0.02], [-2.6, -27.6, -0.03], [-4.1, -22.9, 0.05]]:
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], DECK + 0.072, q[1])))
		k.bx("plank", -1.75, 0.0, -0.16, 1.75, 0.045, 0.16, 0.006)
		k.pop()
	for q: Array in [[Vector2i(1, 1), 0.7], [Vector2i(3, 5), 2.4], [Vector2i(2, 7), 4.0]]:
		var c: Vector2 = had[q[0]]
		k.tube("bamb", PackedVector3Array([Vector3(c.x - cos(q[1]) * 0.35, 0.25, c.y - sin(q[1]) * 0.35), Vector3(c.x + cos(q[1]) * 0.95, 1.95, c.y + sin(q[1]) * 0.95)]), 0.026, 7, true)
	for q: Array in [[-8.0, -30.9, "lq.bl"], [-7.7, -30.4, "lq.cr"], [0.05, -33.9, "copp"], [-8.2, -24.0, "copp"]]:
		k.put(Shed.bucket(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0]) * 3.0), Vector3(q[0], 0.0, q[1])))
	# what is let out of them runs to the drain side by side, and does not mix until it is under the ground
	Garden.channel(k, PackedVector2Array([v2(1.1, -20.6), v2(1.1, -43.2)]), 0.78, 0.02, {"kb": 0.10, "deep": 0.17, "h": 0.12, "key": "cu.sl", "lining": "cu.gy", "run": ""})
	for i in 5:
		Flow.ribbon(k, "li.d%d" % i, PackedVector2Array([v2(1.1 - 0.30 + 0.15 * i, -20.7), v2(1.1 - 0.30 + 0.15 * i, -43.1)]), 0.128 if i % 2 == 0 else 0.105, -0.125 + 0.004 * i)
	for zz: float in [-33.0, -26.4]:
		k.bx("cu.sl", 0.50, -0.06, zz - 1.0, 1.70, 0.035, zz + 1.0, 0.012, "b")
	k.bx("cu.sl", 0.55, -0.16, -43.5, 1.65, 0.03, -43.1, 0.02, "b")
	for i in 7:
		k.bx("iron", 0.74 + 0.115 * i, -0.02, -43.12, 0.77 + 0.115 * i, 0.028, -42.5, 0.003)
	z.thing({"id": "yard.pits", "p": Vector3(-3.0, 0.7, -30.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "yard.rills", "p": Vector3(1.1, 0.2, -36.0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the curtain
static func _gantry(z: Node3D, k: Cd) -> void:
	var X := [-9.25, -4.1, 1.35, 9.55, 13.45]
	var H := 9.15
	for x: float in X:
		for zz: float in [-17.5, -14.5]:
			k.bx("maho", x - 0.15, 0.0, zz - 0.15, x + 0.15, H, zz + 0.15, 0.03, "b")
			k.bx("cu.sl", x - 0.27, 0.0, zz - 0.27, x + 0.27, 0.42, zz + 0.27, 0.04, "b")
			k.sol_box(x - 0.2, 0.0, zz - 0.2, x + 0.2, H, zz + 0.2)
		for y: float in [H - 0.10, 6.2]:
			k.bx("maho", x - 0.11, y - 0.13, -18.0, x + 0.11, y + 0.13, -14.0, 0.02)
		for s: float in [-1.0, 1.0]:      # it is braced across
			k.tube("maho", PackedVector3Array([Vector3(x, 6.3 if s > 0.0 else H - 0.2, -17.45), Vector3(x, H - 0.2 if s > 0.0 else 6.3, -14.55)]), 0.06, 7)
	for zz: float in [-17.5, -16.0, -14.5]:
		k.bx("maho", -9.75, H + 0.02, zz - 0.10, 13.95, H + 0.26, zz + 0.10, 0.02)
	k.bx("plank", -9.6, H + 0.27, -15.55, 13.8, H + 0.32, -14.85, 0.01)      # where the dyers go along it, and the rail they hold on to
	k.tube("rope", PackedVector3Array([Vector3(-9.6, H + 1.2, -14.75), Vector3(-4.1, H + 1.05, -14.75), Vector3(1.4, H + 1.2, -14.75), Vector3(7.6, H + 1.05, -14.75), Vector3(13.8, H + 1.2, -14.75)]), 0.018, 5)
	for x: float in [-9.6, -4.1, 1.4, 7.6, 13.8]:
		k.tube("maho", PackedVector3Array([Vector3(x, H + 0.2, -14.75), Vector3(x, H + 1.24, -14.75)]), 0.03, 6, true)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-8.6, 0.0, -13.5)))
	for s: float in [-0.24, 0.24]:
		k.tube("maho", PackedVector3Array([Vector3(s, 0.0, 0), Vector3(s, H + 1.2, 1.15)]), 0.035, 7, true)
	for j in range(1, 33):
		var t := j / 34.5
		k.tube("maho", PackedVector3Array([Vector3(-0.24, (H + 1.2) * t, 1.15 * t), Vector3(0.24, (H + 1.2) * t, 1.15 * t)]), 0.018, 5)
	k.pop()
	# nineteen places across, three deep: fifty-seven lengths. Where the carts go through they are drawn up
	var p := Cd.new()
	for i in 19:
		for d in 3:
			p.pid = i * 3 + d
			var x := -8.95 + 1.20 * i + 0.40 * d
			if absf(x - 1.35) < 0.10 or absf(x - 9.55) < 0.10:
				x += 0.14
			var zz := -17.5 + 1.5 * d
			var way := x > 1.4 and x < 9.2
			var h := (3.35 + 0.35 * sin(i * 2.1 + d)) if way else 7.35 + 0.45 * sin(i * 1.3 + d * 2.0)
			var w := 1.04
			var ph := i * 1.7 + d * 2.3
			for side: float in ([-1.0, 1.0] if way else [1.0]):      # (drawn up: it hangs doubled over the beam)
				if side < 0.0:
					p.pid = i * 3 + d
				Parts.cloth(p, "dyed", w, h, 7, 12, func(u: float, v: float) -> Vector3:
					var gather := 1.0 - 0.16 * v * (0.5 + 0.5 * sin(ph))
					return Vector3(x + (u - 0.5) * w * gather, H + 0.26 - v * h, zz + side * (0.115 + 0.03 * v) + (0.05 + 0.05 * v) * sin(u * 9.4 + ph) * smoothstep(0.0, 0.1, v)))
	for i in 57:
		var x := -8.95 + 1.20 * (i / 3) + 0.40 * (i % 3)
		k.bx("lq.wh" if i % 2 else "lq.cr", x - 0.03, H + 0.24, -17.5 + 1.5 * (i % 3) - 0.13, x + 0.03, H + 0.40, -17.5 + 1.5 * (i % 3) + 0.13, 0.0)
	_take(k, p)
	z.thing({"id": "yard.curtain", "p": Vector3(-3.0, 3.0, -14.4), "kind": "look", "reach": 7.0})


## a kit's stuffs as they are, laid into another
static func _take(k: Cd, from: Cd) -> void:
	for key: String in from.bufs:
		var s: Object = from.bufs[key]
		var d := k.buf(key)
		var base := d.v.size()
		d.v.append_array(s.v)
		d.n.append_array(s.n)
		d.t.append_array(s.t)
		d.u.append_array(s.u)
		for i: int in s.i:
			d.i.append(i + base)


# ------------------------------------------------------------------ the market's few that stay up; the trough; lamps
static func _market(z: Node3D, k: Cd) -> void:
	for q: Array in [[10.2, 9.0, "cr", "wh", 0.05], [10.6, 14.6, "sf", "wh", -0.06], [9.9, 20.6, "gr", "go", 0.03]]:
		k.push(Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[0], 0.0, q[1])))
		for x: float in [-1.6, 1.6]:
			for w: float in [-1.45, 1.45]:
				var h := 2.75 if x > 0.0 else 2.35
				k.tube("bamb", PackedVector3Array([Vector3(x, 0.0, w), Vector3(x, h, w)]), 0.035, 7, true)
				k.tube("rope", PackedVector3Array([Vector3(x, h - 0.05, w), Vector3(x + signf(x) * 0.75, 0.05, w + signf(w) * 0.35)]), 0.010, 4)
		for j in 6:
			Parts.cloth(k, "fl.%s" % str(q[2] if j % 2 == 0 else q[3]), 0.56, 3.5, 2, 8, func(u: float, v: float) -> Vector3:
				var x := lerpf(1.75, -1.75, v)
				return Vector3(x, 2.55 + 0.114 * x - 0.24 * sin(PI * v) * (0.6 + 0.4 * sin(PI * (j + u) / 6.0)), -1.68 + 0.56 * (j + u)), true, true)
		k.bx("plank", -0.9, 0.62, -1.3, 0.5, 0.67, 1.3, 0.01)
		for w: float in [-1.1, 1.1]:
			k.bx("beam", -0.8, 0.0, w - 0.05, 0.4, 0.62, w + 0.05, 0.01, "b")
		k.sol_box(-0.9, 0.0, -1.3, 0.5, 0.7, 1.3)
		k.pop()
		var goods: Array = {"cr": ["pome", "plum", "rose", "orange"], "sf": ["saff", "pist", "nut", "date"], "gr": ["melon", "pear", "green", "orange"]}[q[2]]
		for j in 6:
			k.put(Shed.basket(k, goods[j % 4]), Transform3D(Basis(Vector3.UP, j * 1.7), Vector3(float(q[0]) - 0.55 + 0.62 * (j % 2), 0.67, float(q[1]) - 0.95 + 0.92 * (j / 2))))
		for j in 2:
			k.put(Shed.sack(k, j + 1), Transform3D(Basis(Vector3.UP, j * 2.0), Vector3(float(q[0]) + 0.9, 0.0, float(q[1]) - 0.8 + 1.5 * j)))
	# a trough by the servants' wall, with a spout
	k.bx("cu.gy", -9.7, 0.0, 37.2, -8.75, 0.16, 42.2, 0.03, "b")
	for q: Array in [[-9.7, 37.2, -9.5, 42.2], [-8.95, 37.2, -8.75, 42.2], [-9.5, 37.2, -8.95, 37.4], [-9.5, 42.0, -8.95, 42.2]]:
		k.bx("cu.gy", q[0], 0.1, q[1], q[2], 0.66, q[3], 0.02, "b")
	k.flat("wa.tarn", Cd.rect2(-9.5, 37.4, -8.95, 42.0), 0.56)
	k.sol_box(-9.7, 0.0, 37.2, -8.75, 0.66, 42.2)
	k.tube("copp", PackedVector3Array([Vector3(-9.95, 1.30, 39.7), Vector3(-9.55, 1.32, 39.7), Vector3(-9.38, 1.24, 39.7)]), [0.05, 0.045, 0.055], 9)
	var f := Flow.new()
	f.arc(Vector3(-9.36, 1.20, 39.7), Vector3(0.35, -0.1, 0.0), 0.56, 0.028, 0.045)
	f.build(z, "Spout", {"rate": 1.3, "far": 60.0})
	# lamps
	for q: Array in [[-9.0, 45.0], [13.2, 24.6], [13.2, 2.0], [-9.0, -19.2], [13.0, -42.6], [-9.0, 14.0]]:
		Garden.lamp(z, Vector3(q[0], 0.0, q[1]), 2.3, "g.amber", "iron", 1.8, 12.0)
	z.omni(Vector3(4.0, 5.2, 34.4), WARM, 2.0, 13.0, EVE)
	for j in 5:      # who else is here
		var q: Array = [[-9.2, 0.0, 36.2, 0], [9.0, 0.67, 14.9, 2], [-5.0, 0.70, -31.3, 3], [12.2, 0.84, 28.8, 1], [1.9, 0.0, 43.0, 4]][j]
		k.put(_cat(k, int(q[3])), Transform3D(Basis(Vector3.UP, j * 1.9), Vector3(q[0], q[1], q[2])))


## along the servants' wall the porters wait: a bench, an awning over it in three stripes, their frames leaning beside them, a jar of water, somebody's dinner
static func _porters(z: Node3D, k: Cd) -> void:
	var x := -9.95
	var a := 12.2
	var b := 25.0
	k.sb("cu.gy", x, 0.0, a, x + 0.62, 0.44, b, 0.03)
	k.bx("pt.ma", x, 0.44, a + 0.1, x + 0.58, 0.47, b - 0.1, 0.0, "b")
	for j in 9:
		k.put(Parts.cushion(k, ["rp.cr", "vt.go", "rp.bl", "rp.sf", "vt.gr"][j % 5], 0.52, 0.52, 0.09), Transform3D(Basis(Vector3.UP, 0.09 * sin(j * 3.0)), Vector3(x + 0.32, 0.47, a + 0.75 + 1.36 * j + 0.2 * sin(j * 2.0))))
	# the awning, on bamboo: from a beam on the wall down to a rope between poles
	k.bx("maho", x, 3.18, a - 0.3, x + 0.10, 3.32, b + 0.3, 0.01)
	var n := 14
	for j in 5:
		k.tube("bamb", PackedVector3Array([Vector3(x + 2.65, 0.0, a + (b - a) * j / 4.0), Vector3(x + 2.60, 2.50, a + (b - a) * j / 4.0)]), 0.036, 7, true)
		k.sol_cyl(Vector3(x + 2.63, 0.0, a + (b - a) * j / 4.0), 0.06, 2.5)
	k.tube("rope", PackedVector3Array([Vector3(x + 2.60, 2.47, a), Vector3(x + 2.60, 2.47, b)]), 0.012, 5)
	for j in n:
		var w0 := a - 0.15 + (b - a + 0.3) * j / n
		var w1 := (b - a + 0.3) / n
		Parts.cloth(k, ["fl.cr", "fl.wh", "fl.sf", "fl.wh"][j % 4], w1, 3.1, 2, 8, func(u: float, v: float) -> Vector3:
			var t := minf(v / 0.90, 1.0)
			var bay := (float(j) + u) / n * 4.0
			var sag := 0.17 * sin(PI * t) * (0.55 + 0.45 * absf(sin(PI * bay)))
			var y := lerpf(3.27, 2.50, t) - sag - maxf(0.0, v - 0.90) * 3.4
			return Vector3(lerpf(x + 0.10, x + 2.66, t) + maxf(0.0, v - 0.90) * 0.3, y, w0 + (1.0 - u) * w1), true, true)
	# the frames they carry with: two poles, rungs, a shelf low down, a band for the forehead
	if not k.has_part("packframe"):
		var p := k.piece("packframe", 60.0)
		for s: float in [-1.0, 1.0]:
			p.tube("bamb", PackedVector3Array([Vector3(s * 0.20, 0.0, 0.0), Vector3(s * 0.17, 1.12, 0.0)]), 0.016, 6, true)
			p.tube("bamb", PackedVector3Array([Vector3(s * 0.19, 0.16, 0.0), Vector3(s * 0.17, 0.14, 0.30)]), 0.013, 6, true)
		for j in 5:
			p.tube("bamb", PackedVector3Array([Vector3(-0.19, 0.20 + 0.21 * j, 0.0), Vector3(0.19, 0.20 + 0.21 * j, 0.0)]), 0.010, 5, true)
		for j in 3:
			p.tube("bamb", PackedVector3Array([Vector3(-0.18, 0.15, 0.08 + 0.10 * j), Vector3(0.18, 0.15, 0.08 + 0.10 * j)]), 0.010, 5, true)
		p.strap("rp.cr", PackedVector3Array([Vector3(-0.17, 0.86, 0.0), Vector3(-0.13, 0.58, -0.10), Vector3(0.0, 0.50, -0.14), Vector3(0.13, 0.58, -0.10), Vector3(0.17, 0.86, 0.0)]), PackedVector3Array([Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1)]), 0.07, 0.006)
	for j in 6:
		k.put("packframe", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, 0.05 * sin(j * 5.0)), Vector3(x + 0.22, 0.0, b + 0.55 + 0.44 * j if j < 1 else a - 0.55 - 0.44 * (j - 1))))
	k.put(Parts.jar(k, 0.95, "gz.gr", "gz.go"), Transform3D(Basis.IDENTITY, Vector3(x + 1.05, 0.0, a - 0.35)))
	k.put(Shed.basket(k, "food.bread"), Transform3D(Basis.IDENTITY, Vector3(x + 0.34, 0.47, a + 3.95)))
	k.put(Parts.dish(k, "nuts", 0.16, "copr"), Transform3D(Basis.IDENTITY, Vector3(x + 0.36, 0.47, a + 8.1)))
	for j in 4:
		k.put(Shed.sack(k, [0, 1, 3, 0][j]), Transform3D(Basis(Vector3.UP, j * 2.3), Vector3(x + 1.5 + 0.35 * (j % 2), 0.0, a + 2.2 + 3.1 * j)))
	z.thing({"id": "yard.bench", "p": Vector3(x + 0.4, 0.6, a + 6.2), "kind": "sit", "reach": 2.6})


static func _cat(k: Cd, j: int) -> String:
	return preload("res://citadel/cd_z_street.gd")._cat(k, j)


# ------------------------------------------------------------------ the houses about it, from without
static func _houses(z: Node3D, k: Cd) -> void:
	Shell.block(z, Cd.rect2(-29.8, -40.6, -9.95, -25.9), 0.0, 6.4, LAUNDRY, {0: [-6.875, -3.375, 0.125, 3.625, 7.125].map(func(x: float) -> Dictionary:      # (its row of open lights to the lane)
		return {"x": x, "y": 3.72, "w": 1.9, "h": 0.86, "head": "flat", "orders": [[0.12, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.4, "sill": "pt.wh"})}, {"gold": "", "brow": "wh"})
	Shell.block(z, Cd.rect2(-29.8, 10.2, -9.95, 44.6), 0.0, 7.5, FAMILIES, {}, {"gold": "", "brow": ["cr", "tq", "go", "vi", "gr", "bl"]})
	Roofs.life(z, Rect2(-29.0, -39.8, 18.2, 13.0), 5.8, 31, {"kinds": ["line", "line", "line", "line", "pots", "cist", "birds"], "fill": 0.9, "hue": "tq"})
	Roofs.life(z, Rect2(-29.0, 11.0, 18.2, 32.6), 6.9, 32, {"keep": [Rect2(-22.0, 10.0, 4.0, 35.0)]})
	# the wall across the north, the two gates in it
	var W := {"t": 0.6, "cap": "cu.bk"}
	var g := {"w": 3.0, "h": 3.4, "head": "flat", "orders": [[0.22, -0.05, "maho"], [0.10, 0.06, "beam"]], "rev": "cu.cm", "sill": ""}
	Garden.wall(z, v2(-10.0, -47.4), v2(4.7, -47.4), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(4.7, -47.6), v2(4.7, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(4.7, -44.6), v2(7.2, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(9.4, 0.0, -44.6)), 2.2, 4.5, 0.8, g, {"foot": "poly", "crest": ["step", "pt.wh", 0.86, 0.6]})
	Garden.wall(z, v2(11.6, -44.6), v2(30.7, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(30.7, -44.6), v2(30.7, -40.8), 0.0, 3.6, "pt.wh", W)
	# and what is left open beside the towers of the gate
	Garden.wall(z, v2(-10.05, 44.5), v2(-10.05, 49.2), 0.0, 3.6, "reda", W)
	Garden.wall(z, v2(14.45, 46.2), v2(14.45, 49.2), 0.0, 3.6, "reda", W)
