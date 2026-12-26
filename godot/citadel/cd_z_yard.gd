extends RefCounted
## THE YARD (2026-12-25, PLAN.md 2a). Where everything the palace uses comes in, is weighed, washed, dyed, mended and put away. It has one chord: undyed wood, lime, clay,
## black iron; and one colour, indigo, because the Treasury allowed the dyers one. So far they have found fifty-seven of it.
## Whoever brings a load comes through a gate of plain brick whose only ornament is wear; then come, one behind the other as the carts meet them, the great balance, on which
## a cart and its beast hang from one side and a few river stones from the other; the servants' street on the left hand, and on the right, under brick vaults, what last
## year's feasts have left, standing in the dark under sheets; the workshops; a curtain of fifty-seven lengths of cloth from one side of the yard to the other, each dipped
## once more than the one before it; the vats they were dipped in; the granary, hung with this year's maize. Behind it lie the fuel court and the Meadow of Shells
## (cd_yard_fuel.gd). One light: the noon through the drying cloths.
## Axes: (173, 0.4, 190): x east, z south; the gate is in the south, the yard at 0. (Rooms: cd_yard_rooms.gd; the arcade and the workshops: cd_yard_shed.gd.)
const Cd := preload("res://citadel/cd_kit.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Facade := preload("res://citadel/cd_facade.gd")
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
const PALE := {"lacquer": "wal", "gold": "brass", "cr": "br", "cloth": "mu.cm", "wood": "wal"}      # the catalogue's pieces, as a yard has them
const LAUNDRY := {"lean": 0.03, "foot": [["poly", 1.0, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.bl", "h": 0.5, "line": "cu.bk", "end": "pt.wh"}, "cap": "cu.bk", "crest": ""}
const FAMILIES := {"lean": 0.03, "foot": [["poly", 1.1, 0.10]], "body": "ad.#a8695a", "frieze": {"key": "pt.wh", "h": 0.55, "line": "beam.k", "end": "beam.k"}, "cap": "cu.bk", "crest": ""}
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
		return 0.0 if w < 54.0 and x > -10.6 and x < 14.6 else -100.0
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
	k.flat("cobb", Cd.rect2(-10.2, 46.1, -3.0, 53.6), 0.0)
	k.flat("cobb", Cd.rect2(5.0, 46.1, 14.4, 53.6), 0.0)
	# two strips of slate as far apart as two wheels: whoever drives in is led, first over the balance, then to where the load is wanted
	for way: Array in [[v2(1.0, 46.0), v2(1.0, 41.0), v2(1.0, 36.0)], [v2(1.0, 30.0), v2(1.6, 23.0), v2(4.0, 12.0), v2(5.6, 0.0), v2(5.8, -12.0), v2(5.8, -24.0), v2(6.4, -34.0), v2(9.0, -40.5), v2(9.4, -44.6)],
			[v2(5.8, -26.0), v2(5.2, -36.0), v2(1.6, -42.4), v2(-4.0, -43.6), v2(-10.2, -43.4)]]:
		var line := Garden.snake(way, 0.9)
		for s: float in [-1.0, 1.0]:
			Flow.ribbon(k, "cu.gy", beside(line, s * 0.76), 0.46, 0.010)
	# where the awnings are tied on market day
	if not k.has_part("tie"):
		var p := k.piece("tie", 40.0)
		p.lathe("cu.gy", PackedVector2Array([v2(0.17, 0.0), v2(0.16, 0.006), v2(0.0, 0.006)]), 16)
		p.tube("iron", Cd.up3(Cd.ring(12, 0.055, v2(0.0, 0.06)), 0.0), 0.008, 5)
	for i in 3:
		for j in 6:
			k.put("tie", Transform3D(Basis(Vector3.UP, 0.4 * i + j), Vector3(6.9 + 3.2 * i, 0.0, 4.6 + 4.2 * j)))


# ------------------------------------------------------------------ the Gate of Loads
const GX := 1.0                          # the middle of the way
const OUTER := 56.4                      # the planes of its two fronts
const INNER := 46.4
const WALK := 8.1                        # the deck, level with the walk on the walls
const SPRING := 3.05
const HALF := 4.0
const HUB := 0.74                        # how high a hub goes by
## no glaze on it anywhere: a front made of nothing but bricks, some of them laid back into the wall
const RAW := [[0.20, "bk.plain", 0.07], [0.54, "bk.uzig", 0.0], [0.14, "bk.plain", 0.06], [1.07, "bk.ubask", 0.0], [0.14, "bk.plain", 0.07]]


## what its arches stand on: a stone of granite at either side, and at the height of a hub a groove in it as smooth as the inside of a cup
static func _jamb(k: Cd, s: float, x0: float, x1: float, h: float, deep: float) -> void:
	var worn := func(y: float) -> float: return 0.012 + 0.105 * exp(-pow((y - HUB) / 0.115, 2.0)) + 0.035 * exp(-pow((y - 0.34) / 0.16, 2.0))
	var at := func(y: float) -> Array:
		var g: float = worn.call(y)
		var c := 0.05 + g * 0.9
		var p := PackedVector2Array([v2(x0 + g, 0.12 - c), v2(x0 + g + c * 0.32, 0.12 - c * 0.32), v2(x0 + g + c, 0.12), v2(x1, 0.12), v2(x1, -deep - 0.012), v2(x0 + g * 0.7, -deep - 0.012)])
		if s < 0.0:
			for j in p.size():
				p[j].x = -p[j].x
			p.reverse()
		return [p, y]
	for q: Array in [["cu.gy", -0.3, 0.50, 7], ["basp", 0.50, 0.98, 10], ["cu.gy", 0.98, h, 3]]:
		var rows: Array = []
		for j in int(q[3]) + 1:
			rows.append(at.call(lerpf(q[1], q[2], float(j) / int(q[3]))))
		for j in rows.size() - 1:
			k.taper(q[0], rows[j][0], rows[j][1], rows[j + 1][0], rows[j + 1][1], {"top": false, "bot": false, "smooth": false})
	var top: PackedVector2Array = at.call(h)[0]
	k.flat("cu.gy", top, h, true)


## a stone to rest a load on: 1.4 m over the way, which is where a man has the load he carries on his back; and each has the hollow of a great many loads in it.
## Drawn on a wall's frame, x0..x1 along it, d deep
static func _rest(k: Cd, x0: float, x1: float, h: float, d: float, sag: float) -> void:
	var rows: Array = []
	var n := 12
	for i in n + 1:
		var t := float(i) / n
		var g := sag * pow(sin(PI * t), 0.8)
		var x := lerpf(x0, x1, t)
		rows.append(PackedVector3Array([Vector3(x, -0.3, d), Vector3(x, h - 0.16 - g, d + 0.015), Vector3(x, h - 0.05 - g, d - 0.012), Vector3(x, h - 0.008 - g * 0.98, d - 0.07), Vector3(x, h - g * 0.90, d * 0.55), Vector3(x, h - g * 0.35, d * 0.20), Vector3(x, h, 0.0)]))
	k.sheet("cu.gy", rows, false, -1.0)
	for e in 2:
		var r: PackedVector3Array = rows[0 if e == 0 else n]
		var p := r.duplicate()
		p.append(Vector3(r[0].x, -0.3, 0.0))
		k.face("cu.gy", p, Vector3(-1.0 if e == 0 else 1.0, 0, 0))
	k.sol_box(x0, -0.3, 0.0, x1, h - sag * 0.8, d)


static func _gate(z: Node3D, k: Cd) -> void:
	# the ground under it and before it
	var line := PackedVector2Array()
	var lev: Array = []
	for j in 15:
		line.append(v2(GX, 46.0 + j))
		lev.append(gate_y(46.0 + j) + (0.0 if j < 13 else 0.03))
	Flow.ribbon(k, "cobb", line, 8.4, lev)
	for s: float in [-1.0, 1.0]:
		var l := PackedVector2Array()
		var h: Array = []
		var r: Array = []
		var l3 := PackedVector2Array()
		var h3: Array = []
		for j in 15:
			l.append(v2(GX + s * 0.76, 46.0 + j))
			h.append(float(lev[j]) + 0.010)
			r.append(float(lev[j]) + 0.013)
			if j >= 7:
				l3.append(v2(GX + s * 5.1, 46.0 + j))
				h3.append(float(lev[j]) - 0.012 + 0.04 * maxf(0.0, j - 12.0))
		Flow.ribbon(k, "cu.#7d7a70", l, 0.46, h)
		Flow.ribbon(k, "cu.#4b4740", l, 0.13, r)      # (the wheels have found their line in it)
		Flow.ribbon(k, "cobb", l3, 2.0, h3)
	# its two fronts
	var front := {"hw": 5.45, "h": 9.9, "aw": 4.6, "ah": 5.5, "t": 0.95, "side": 0.95, "foot": 1.15, "frames": RAW, "span": "bk.uloz", "rope": "cu.#625a4e", "vase": "cu.#625a4e", "cord": 0.10, "bead": "bk.plain", "rev": "bk.plain", "flank": "bk.ubask", "cells_out": "bk.plain", "rear": WALK - 0.55,
		"jamb": func(p: Cd, s: float, x0: float, x1: float, h: float, deep: float) -> void: _jamb(p, s, x0, x1, h, deep)}
	k.push(Transform3D(Basis.IDENTITY, Vector3(GX, 0.55, OUTER)))
	Facade.portal(k, front)
	k.pop()
	var back := front.duplicate()
	back["h"] = 8.4
	back["rear"] = WALK
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(GX, 0.0, INNER)))
	Facade.portal(k, back)
	k.pop()
	_throat(z, k)
	# its deck, and how the walk on the walls goes over it from tower to tower
	var hole := Cd.moved(Cd.rect2(-0.62, -0.62, 0.62, 0.62), v2(GX, 51.4))
	for p: PackedVector2Array in Rooms.cut(Cd.rect2(GX - 5.45, INNER + 0.95, GX + 5.45, OUTER - 0.95), [hole]):
		k.flat("brk", p, WALK)
	k.sol_box(GX - 5.4, WALK - 0.7, INNER + 0.1, GX + 5.4, WALK, OUTER - 0.1)
	k.sol_box(GX - 2.4, WALK - 0.4, OUTER - 0.95, GX + 2.4, 10.4, OUTER)
	k.sol_box(GX - 2.4, WALK - 0.4, INNER, GX + 2.4, 9.3, INNER + 0.95)
	for s: float in [-1.0, 1.0]:
		var x := GX + s * 5.45
		k.quad("bk.net", Vector3(x, -0.2, INNER + 0.95), Vector3(x, -0.2, OUTER - 0.95), Vector3(x, WALK, OUTER - 0.95), Vector3(x, WALK, INNER + 0.95), Vector3(s, 0, 0))
		k.sol_box(GX + minf(s * HALF, s * 5.5), -0.2, INNER + 0.1, GX + maxf(s * HALF, s * 5.5), WALK, OUTER - 0.1)
		for q: Array in [[INNER + 0.95, 50.0], [54.0, OUTER - 0.95]]:
			k.sb("bk.plain", minf(x, x - s * 0.34), WALK, q[0], maxf(x, x - s * 0.34), WALK + 1.02, q[1], 0.0, "ns" if float(q[0]) < 50.0 else "b")
			k.bx("cu.gy", minf(x + s * 0.05, x - s * 0.40), WALK + 1.02, q[0], maxf(x + s * 0.05, x - s * 0.40), WALK + 1.13, q[1], 0.02)
		var x0 := GX + minf(s * 5.44, s * 6.6)
		var x1 := GX + maxf(s * 5.44, s * 6.6)
		k.bx("bk.net", x0, 0.0, 50.0, x1, WALK, 54.0, 0.0, "bew")
		k.sol_box(x0, -0.2, 50.0, x1, WALK, 54.0)
		k.bx("bk.net", x0, WALK, 53.4, x1, 9.1, 54.0, 0.0, "bew")
		k.bx("cal", x0, 9.1, 53.3, x1, 9.24, 54.16, 0.0, "ew")
	for p: PackedVector2Array in [Cd.rect2(-1.0, -1.0, 1.0, 1.0)]:      # the kerb of the eye, and its grate
		k.band("cu.gy", Cd.moved(p, v2(GX, 51.4)), hole, WALK + 0.16)
		k.prism("cu.gy", Cd.moved(p, v2(GX, 51.4)), WALK, WALK + 0.16, {"top": false, "bot": false})
	for i in 6:
		k.bx("iron", GX - 0.60 + 0.225 * i, WALK + 0.10, 50.76, GX - 0.565 + 0.225 * i, WALK + 0.145, 52.04, 0.0)
		k.bx("iron", GX - 0.64, WALK + 0.105, 50.80 + 0.225 * i, GX + 0.64, WALK + 0.140, 50.835 + 0.225 * i, 0.0)
	k.sol_box(GX - 1.0, WALK, 50.4, GX + 1.0, WALK + 0.15, 52.4)
	# through the grate a cord, and at the end of it a basket: at noon it is let down. The rest of the cord lies on the kerb
	k.put(Shed.basket(k, "linen", 0.17), Transform3D(Basis(Vector3.UP, 0.8), Vector3(GX + 0.24, WALK - 0.86, 51.58)))
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([Vector3(GX + 0.24 + s * 0.13, WALK - 0.71, 51.58 - s * 0.13), Vector3(GX + 0.24, WALK - 0.40, 51.58)]), 0.006, 6)
	k.tube("rope", PackedVector3Array([Vector3(GX + 0.24, WALK - 0.40, 51.58), Vector3(GX + 0.245, WALK + 0.155, 51.585), Vector3(GX + 0.60, WALK + 0.172, 51.72), Vector3(GX + 0.80, WALK + 0.168, 51.80)]), 0.006, 6)
	var coil := PackedVector3Array()
	for j in 61:
		var a := TAU * j / 12.0
		coil.append(Vector3(GX + 0.80 + cos(a) * (0.070 + 0.0009 * j), WALK + 0.168 + 0.0009 * j, 51.88 + sin(a) * (0.070 + 0.0009 * j)))
	k.tube("rope", coil, 0.006, 5)
	_bell(z, k)
	z.thing({"id": "yard.gate", "p": Vector3(GX, 6.4, 57.4), "kind": "look", "reach": 14.0})
	z.thing({"id": "yard.hubs", "p": Vector3(GX - 2.3, 1.2, OUTER - 0.4), "kind": "look", "reach": 2.4})


## within: a barrel of brick black with torches over the heads of whoever goes through, one square of daylight in its crown, and the resting stones
static func _throat(z: Node3D, k: Cd) -> void:
	var l := Cd._vault_line("persian", HALF, 0.0, 14)
	var hi: float = Cd.on_vault(l, 0.0)[0]
	var z0 := INNER + 0.95
	var z1 := OUTER - 0.95
	k.push(Transform3D(Basis.IDENTITY, Vector3(GX, SPRING, 0.0)))
	k.barrel("bk.plain", "persian", HALF, 0.0, z0, 50.78, {"n": 14})
	k.barrel("bk.plain", "persian", HALF, 0.0, 52.02, z1, {"n": 14})
	for s: float in [-1.0, 1.0]:      # beside the hole
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for p in l:
			if p.x * s > 0.62:
				a.append(Vector3(p.x, p.y, 50.78))
				b.append(Vector3(p.x, p.y, 52.02))
		var e := Vector3(s * 0.62, Cd.on_vault(l, s * 0.62)[0], 50.78)
		if s < 0.0:
			a.append(e)
			b.append(e + Vector3(0, 0, 1.24))
		else:
			a.insert(0, e)
			b.insert(0, e + Vector3(0, 0, 1.24))
		k.rule("bk.plain", a, b, 1.0, false, 0.6)
	for zz: float in [48.35, 50.10, 52.70, 54.45]:      # four ribs, black underneath
		var q: Array = Cd.on_vault_line(l, v2(-HALF + 0.01, zz), v2(HALF - 0.01, zz), 30)
		k.strap("bk.plain", q[0], q[1], 0.54, 0.16)
	k.pop()
	# the shaft of the eye
	k.push(Transform3D(Basis.IDENTITY, Vector3(GX, 0.0, 51.4)))
	for j in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * j), Vector3.ZERO))
		var side := PackedVector3Array([Vector3(-0.62, SPRING + float(Cd.on_vault(l, 0.62)[0]), -0.62)])
		if j % 2 == 0:
			for p in l:
				if absf(p.x) < 0.615:
					side.append(Vector3(p.x, SPRING + p.y, -0.62))
		side.append_array(PackedVector3Array([Vector3(0.62, SPRING + float(Cd.on_vault(l, 0.62)[0]), -0.62), Vector3(0.62, WALK + 0.1, -0.62), Vector3(-0.62, WALK + 0.1, -0.62)]))
		k.face("bk.plain", side, Vector3(0, 0, 1))
		k.pop()
	k.pop()
	z.area(Vector3(GX, WALK - 0.1, 51.4), Vector3(0, -1, 0), 1.1, 1.1, Color(0.92, 0.96, 1.0), 6.5, 9.0, {"role": "day", "nogi": true, "fog": 0.8, "spec": 0.2})
	z.beam("GateEye", Transform3D(Basis(Vector3.RIGHT, Vector3.BACK, Vector3.DOWN), Vector3(GX, SPRING + hi - 0.1, 51.4)), 1.15, 1.15, 6.4, 0.42, {"k": 0.03, "round": false, "dust": 0.6})
	# the walls of it: the ends beside the two arches, the sides; along both the stones
	for e in 2:
		k.push(Transform3D(Basis(Vector3.UP, PI * e), Vector3(GX, 0.55 if e == 1 else 0.0, z1 if e == 1 else z0)))
		k.skin("bk.plain", -HALF, HALF, -0.6, SPRING + hi, [Cd.outline("persian", 4.6, 5.5, 18)])
		k.pop()
	for s: float in [-1.0, 1.0]:
		var X := GX + s * HALF
		var L := k.on_wall(v2(X, z0), v2(X, z1), v2(GX, 51.4), 0.0)
		k.skin("bk.plain", 0.0, L, -0.3, SPRING + 0.03)
		k.bx("cu.gy", 0.0, SPRING - 0.10, 0.0, L, SPRING + 0.04, 0.12, 0.02)
		k.skin("smok.w", 0.0, L, 2.02, 2.12, [], 0.012)      # (where the loads rub)
		k.pop()
		for j in 4:
			var c := z0 + 0.12 + 2.03 * j
			var y := gate_y(c + 0.9)
			k.on_wall(v2(X, c), v2(X, c + 1.86), v2(GX, c + 0.9), y)
			_rest(k, 0.0, 1.86, 1.38, 0.68, [0.055, 0.085, 0.070, 0.040][(j + int(s > 0.0)) % 4])
			k.bx("cu.gy", 0.14, -0.3, 0.68, 1.72, 0.42, 1.02, 0.05, "bn")
			k.sol_box(0.14, -0.3, 0.68, 1.72, 0.42, 1.02)
			if (j + int(s > 0.0)) % 2 == 0:
				k.put(Shed.sack(k, (j * 3 + int(s) + 4) % 4), Transform3D(Basis(Vector3.UP, 0.3 * s + j), Vector3(0.62, 1.33, 0.35)))
			elif j != 3:
				k.put(Shed.basket(k, ["nut", "date", "food.bread"][j % 3]), Transform3D(Basis(Vector3.UP, j), Vector3(1.12, 1.32, 0.35)))
			k.pop()
		# the leaves stand open against them
		k.push(Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(GX + s * 2.40, 0.50, z1 - 1.22)))
		k.bx("wal", -1.18, 0.03, -0.08, 1.18, 5.05, 0.08, 0.012)
		for i in 5:      # (boards, and the straps that hold them)
			k.bx("iron", -1.18 + 0.472 * i - 0.004, 0.05, -0.083, -1.18 + 0.472 * i + 0.004, 5.0, 0.083, 0.0)
		for y: float in [0.45, 1.65, 2.85, 4.05]:
			k.bx("iron", -1.15, y, -0.096, 1.15, y + 0.12, 0.096, 0.005)
			for i in 8:
				for f: float in [-1.0, 1.0]:
					k.ball("iron", Vector3(-1.0 + 0.285 * i, y + 0.06, f * 0.096), 0.026, 6)
		k.sol_box(-1.18, 0.0, -0.08, 1.18, 5.05, 0.08)
		k.pop()
		var p := Vector3(GX + s * 2.95, 3.2, 49.2)
		k.put(Parts.arm_lamp(k, "g.amber", "iron"), Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(GX + s * (HALF - 0.12), 2.75, 49.2)))
		z.omni(p, WARM, 1.5, 9.0, {"role": "eve", "by": 0.35, "nogi": true, "shadow": s > 0.0})
	z.probe(Vector3(GX, 3.2, 51.4), Vector3(8.4, 7.6, 9.0), {"interior": true, "box": true, "ambc": Color(0.80, 0.72, 0.62), "ambe": 0.24, "off": Vector3(0, -0.6, 0)})
	z.thing({"id": "yard.rests", "p": Vector3(GX - 3.4, 1.6, 50.0), "kind": "sit", "reach": 2.0})
	z.thing({"id": "yard.belly", "p": Vector3(GX, 5.6, 51.4), "kind": "look", "reach": 6.0})


## one stroke for every load: a bell on a beam of the inner front
static func _bell(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(GX - 4.35, 0.0, INNER)))
	k.bx("beam.k", -0.12, 4.62, -0.30, 0.12, 4.88, 1.62, 0.02)
	k.tube("beam.k", PackedVector3Array([Vector3(0, 3.62, 0.0), Vector3(0, 4.66, 1.10)]), 0.075, 7, true)
	k.bx("iron", -0.135, 4.60, 1.18, 0.135, 4.90, 1.26, 0.004)
	k.tube("iron", PackedVector3Array([Vector3(0, 4.62, 1.22), Vector3(0, 4.44, 1.22)]), 0.022, 6)
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.72), Vector3(0, 3.68, 1.22)))
	k.lathe("bron", PackedVector2Array([v2(0.62, 0.0), v2(0.60, 0.10), v2(0.50, 0.26), v2(0.43, 0.52), v2(0.40, 0.80), v2(0.30, 0.98), v2(0.10, 1.06), v2(0.0, 1.07)]), 28)
	k.lathe("bron", PackedVector2Array([v2(0.0, 0.94), v2(0.34, 0.86), v2(0.39, 0.52), v2(0.56, 0.0), v2(0.62, 0.0)]), 28, 0.0, TAU, true)
	for y: float in [0.13, 0.36, 0.72]:
		k.lathe("bron", PackedVector2Array([v2(0.0, y - 0.018), v2(0.60 - 0.30 * y + 0.014, y - 0.016), v2(0.60 - 0.30 * y + 0.024, y), v2(0.60 - 0.30 * y + 0.014, y + 0.016), v2(0.0, y + 0.018)]), 28)
	k.ball("iron", Vector3(0, -0.02, 0), 0.10, 12)
	k.pop()
	k.tube("rope", PackedVector3Array([Vector3(0, 3.62, 1.22), Vector3(0.04, 2.6, 1.20), Vector3(0, 1.45, 1.22)]), 0.016, 6)
	k.ball("rope", Vector3(0, 1.42, 1.22), 0.045, 8, 1.3)
	k.pop()
	z.thing({"id": "yard.bell", "p": Vector3(GX - 4.35, 1.5, INNER - 1.22), "kind": "use", "reach": 2.0})


# ------------------------------------------------------------------ the balance
const PIVOT := Vector3(4.0, 7.3, 33.0)
const SHORT := 3.0
const LONG := 8.0


## a weight: a stone out of the river with an iron staple let into it. s: how long it is, in metres
static func _weight(k: Cd, j: int, s: float, xf: Transform3D, into: Cd = null) -> void:
	var nm := "weight_%d" % (j % 4)
	if not k.has_part(nm):
		var p := k.piece(nm, 90.0)
		var ns := FastNoiseLite.new()
		ns.seed = 210 + j % 4
		ns.frequency = 0.75
		var big: Vector3 = [Vector3(0.50, 0.27, 0.37), Vector3(0.45, 0.35, 0.39), Vector3(0.52, 0.31, 0.32), Vector3(0.46, 0.25, 0.43)][j % 4]
		var rows: Array = []
		for r in 13:      # (worn round: long, a little flat, its foot broader than its head)
			var a := lerpf(-1.25, PI * 0.5, r / 12.0)
			var row := PackedVector3Array()
			for c in 25:
				var b := TAU * c / 24.0
				var d := Vector3(cos(b) * cos(a), sin(a), sin(b) * cos(a))
				row.append(d * big * (1.0 + 0.55 * ns.get_noise_3dv(d * 1.1 + Vector3((j % 4) * 5.0, 0, 0)) + 0.16 * ns.get_noise_3dv(d * 3.1)) + Vector3(0, big.y * 0.66, 0))
			rows.append(row)
		p.sheet("river", rows, true, -1.0)
		var top: float = (rows[12] as PackedVector3Array)[0].y
		p.tube("iron", Cd.bend(PackedVector3Array([Vector3(-0.115, top - 0.06, 0), Vector3(-0.115, top + 0.125, 0), Vector3(0.115, top + 0.125, 0), Vector3(0.115, top - 0.06, 0)]), 0.06, 4), 0.017, 7)
		for e: float in [-1.0, 1.0]:
			p.lathe_at("rf.pb", v2(e * 0.115, 0.0), PackedVector2Array([v2(0.040, top - 0.03), v2(0.034, top + 0.004), v2(0.018, top + 0.008)]), 9)      # (run in with lead)
	if into != null:
		into.put_flat(nm, xf * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO), k)
	else:
		k.put(nm, xf * Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))


static func _balance(z: Node3D, k: Cd) -> void:
	# two trestles of old timber, the beam between them, a small roof of lead over what turns
	for x: float in [-0.40, 0.40]:
		for s: float in [-1.0, 1.0]:
			var a := Vector3(PIVOT.x + x, 0.35, PIVOT.z + s * 2.35)
			var b := Vector3(PIVOT.x + x, 8.55, PIVOT.z + s * 0.16)
			k.tube("beam.k", PackedVector3Array([a, b]), 0.18, 8, true)
			for t: float in [0.03, 0.27, 0.55, 0.83]:
				var c := a.lerp(b, t)
				k.push(Transform3D(Basis(Vector3.RIGHT, -s * 0.262), c))
				k.lathe("iron", PackedVector2Array([v2(0.18, -0.055), v2(0.198, -0.050), v2(0.198, 0.050), v2(0.18, 0.055)]), 12)
				k.pop()
			k.sol_hull(PackedVector3Array([a + Vector3(-0.2, -0.35, 0.2), a + Vector3(0.2, -0.35, 0.2), a + Vector3(-0.2, -0.35, -0.2), a + Vector3(0.2, -0.35, -0.2), b + Vector3(-0.2, 0, 0.2), b + Vector3(0.2, 0, 0.2), b + Vector3(-0.2, 0, -0.2), b + Vector3(0.2, 0, -0.2)]))
		for y: float in [2.55, 5.05]:
			var w := lerpf(2.35, 0.16, (y - 0.35) / 8.2)
			k.bx("beam.k", PIVOT.x + x - 0.09, y - 0.13, PIVOT.z - w - 0.32, PIVOT.x + x + 0.09, y + 0.13, PIVOT.z + w + 0.32, 0.02)
			for s: float in [-1.0, 1.0]:      # (the pegs that hold it)
				k.bx("wal", PIVOT.x + x - 0.13, y - 0.05, PIVOT.z + s * (w + 0.22) - 0.03, PIVOT.x + x + 0.13, y + 0.05, PIVOT.z + s * (w + 0.22) + 0.03, 0.006)
	for s: float in [-1.0, 1.0]:
		k.bx("cu.sl", PIVOT.x - 0.95, -0.1, PIVOT.z + s * 2.38 - 0.42, PIVOT.x + 0.95, 0.42, PIVOT.z + s * 2.38 + 0.42, 0.05, "b")
		k.sol_box(PIVOT.x - 0.95, 0.0, PIVOT.z + s * 2.38 - 0.42, PIVOT.x + 0.95, 0.42, PIVOT.z + s * 2.38 + 0.42)
	k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), PIVOT + Vector3(0.62, 0, 0)))
	k.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.12, 0.0), v2(0.15, 0.04), v2(0.12, 0.10), v2(0.10, 0.10), v2(0.10, 1.14), v2(0.12, 1.14), v2(0.15, 1.20), v2(0.12, 1.24), v2(0.0, 1.24)]), 16)
	k.pop()
	Shell.hipped(k, "rf.pb", PIVOT + Vector3(0, 1.45, 0), 1.35, 1.05, 0.80, {"ridge": 0.25, "fin": 0.55, "gold": "iron", "under": "beam.k"})
	k.bx("beam.k", PIVOT.x - 0.75, 8.42, PIVOT.z - 0.5, PIVOT.x + 0.75, 8.74, PIVOT.z + 0.5, 0.03)
	# an arc of brass with the pointer before it
	var arc := PackedVector2Array()
	for j in 13:
		var a := (j - 6) * 0.045
		arc.append(v2(sin(a) * 2.30, -cos(a) * 2.30))
	k.push(Transform3D(Basis.IDENTITY, PIVOT + Vector3(0, 0, 0.56)))
	k.mould("brass", arc, Cd.prof_flat(-0.06, 0.12, 0.03, 0.006), false)
	for j in 13:
		k.bx("iron", arc[j].x - (0.006 if j % 3 == 0 else 0.003), arc[j].y - (0.055 if j % 3 == 0 else 0.030), 0.028, arc[j].x + (0.006 if j % 3 == 0 else 0.003), arc[j].y + (0.055 if j % 3 == 0 else 0.030), 0.034, 0.0)
	k.bx("beam.k", -0.05, -2.36, -0.62, 0.05, -2.24, 0.02, 0.0)
	k.pop()
	# the pit under the platform
	k.band("cu.sl", Cd.rect2(-0.98, 30.0, 2.98, 36.0), Cd.rect2(-0.72, 30.24, 2.72, 35.76), 0.012)
	for q: Array in [[v2(-0.72, 30.24), v2(2.72, 30.24), v2(1, 33)], [v2(-0.72, 35.76), v2(2.72, 35.76), v2(1, 33)], [v2(-0.72, 30.24), v2(-0.72, 35.76), v2(1, 33)], [v2(2.72, 30.24), v2(2.72, 35.76), v2(1, 33)]]:
		var L := k.on_wall(q[0], q[1], q[2], -0.5)
		k.quad("cu.sl", Vector3(0, 0, 0), Vector3(L, 0, 0), Vector3(L, 0.515, 0), Vector3(0, 0.515, 0), Vector3(0, 0, 1))
		k.pop()
	k.flat("cu.bk", Cd.rect2(-0.72, 30.24, 2.72, 35.76), -0.5)
	# what moves: the beam, one tree squared and rounded again, in rings of iron, with a row of studs along its top to read it by ...
	var b := Cd.new()
	var r := func(x: float) -> float: return 0.245 - 0.0135 * absf(x)
	var pts := PackedVector3Array()
	var rad: Array = []
	for j in 24:
		var x := lerpf(-SHORT - 0.35, LONG + 0.35, j / 23.0)
		pts.append(Vector3(x, 0, 0))
		rad.append(r.call(x))
	b.tube("beam.k", pts, rad, 14, true)
	for x: float in [-3.28, -2.2, -1.1, -0.36, 0.36, 1.6, 2.9, 4.2, 5.5, 6.8, 7.55, 8.28]:
		b.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x, 0, 0)))
		var q: float = r.call(x)
		b.lathe("iron", PackedVector2Array([v2(q - 0.01, -0.045), v2(q + 0.016, -0.040), v2(q + 0.016, 0.040), v2(q - 0.01, 0.045)]), 14)
		b.pop()
	for j in 41:
		var x := 1.0 + 0.175 * j
		b.ball("brass", Vector3(x, float(r.call(x)) - 0.004, 0.0), 0.020 if j % 5 == 0 else 0.010, 7)
	b.tube("brass", PackedVector3Array([Vector3(0, -0.2, 0.56), Vector3(0, -1.5, 0.60), Vector3(0, -2.26, 0.60)]), [0.05, 0.030, 0.008], 6, true)
	b.bx("brass", -0.06, -0.24, 0.10, 0.06, -0.14, 0.60, 0.01)
	for q: Array in [[-SHORT, 0.42], [LONG, 0.42], [4.9, 0.36]]:
		b.tube("iron", PackedVector3Array([Vector3(q[0], 0.27, 0), Vector3(float(q[0]) + 0.14, 0.05, 0), Vector3(q[0], -float(q[1]), 0), Vector3(float(q[0]) - 0.14, 0.05, 0), Vector3(q[0], 0.27, 0)]), 0.030, 7)
	b.ball("river", Vector3(4.9, -0.80, 0), 0.40, 24, 0.86)      # what is shoved along it: a stone too, in a sling of iron
	for a: float in [0.0, PI * 0.5]:
		var ring := PackedVector3Array()
		for j in 25:
			var c := TAU * j / 24.0
			ring.append(Vector3(4.9 + cos(a) * sin(c) * 0.412, -0.80 + cos(c) * 0.356, sin(a) * sin(c) * 0.412))
		b.tube("iron", ring, 0.016, 6)
	var beam: Node3D = z.mover("Beam", b, Transform3D(Basis.IDENTITY, PIVOT))
	# ... the pan and its stones ...
	var pan := Cd.new()
	pan.push(Transform3D(Basis.IDENTITY, Vector3(0, -6.05, 0)))
	pan.lathe("copp", PackedVector2Array([v2(0.0, 0.0), v2(0.5, 0.05), v2(0.84, 0.22), v2(0.98, 0.42), v2(1.02, 0.42)]), 32)
	pan.lathe("copr", PackedVector2Array([v2(1.0, 0.43), v2(0.96, 0.42), v2(0.82, 0.235), v2(0.5, 0.07), v2(0.0, 0.02)]), 32)
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		pan.tube("iron", PackedVector3Array([Vector3(cos(a) * 1.0, 0.42, sin(a) * 1.0), Vector3(0, 5.55, 0)]), 0.018, 6)
		pan.ball("iron", Vector3(cos(a) * 1.0, 0.44, sin(a) * 1.0), 0.045, 8)
	for q: Array in [[0.34, 0.08, 0.92, 0, 0.4], [-0.40, 0.24, 0.74, 1, 2.0], [-0.10, -0.50, 0.60, 2, -1.0]]:
		_weight(k, int(q[3]), q[2], Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[0], 0.09, q[1])), pan)
	pan.pop()
	var pn: Node3D = z.mover("Pan", pan, Transform3D(Basis.IDENTITY, PIVOT + Vector3(LONG, 0, 0)))
	# ... and the platform, a cart of wool on it
	var t := Cd.new()
	t.push(Transform3D(Basis.IDENTITY, Vector3(0, -PIVOT.y, 0)))
	t.bx("plank", -1.70, -0.10, -2.74, 1.70, 0.014, 2.74, 0.0, "b")
	for x: float in [-1.70, 0.0, 1.70]:
		t.bx("beam.k", x - 0.09, -0.24, -2.74, x + 0.09, 0.022, 2.74, 0.01)
	for s: float in [-1.0, 1.0]:
		t.bx("iron", -1.72, -0.12, s * 2.70 - 0.05, 1.72, 0.030, s * 2.70 + 0.05, 0.005)
		t.bx("beam.k", -1.86, 4.62, s * 2.66 - 0.10, 1.86, 4.84, s * 2.66 + 0.10, 0.02)
		t.bx("beam.k", s * 1.66 - 0.10, 4.60, -2.66, s * 1.66 + 0.10, 4.82, 2.66, 0.02)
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
	# the weights: stones out of the river, the largest as long as a child, the least as a fist; on three steps, each in the hollow it has made itself
	for j in 3:
		k.bx("cu.gy", 7.6, 0.0, 28.6 + 0.62 * j, 13.0, 0.84 - 0.27 * j, 29.35 + 0.62 * j, 0.03, "b")
		k.sol_box(7.6, 0.0, 28.6 + 0.62 * j, 13.0, 0.84 - 0.27 * j, 29.35 + 0.62 * j)
	var x := 8.15
	for j in 5:
		var s := 1.12 - 0.12 * j
		_weight(k, j, s, Transform3D(Basis(Vector3.UP, 0.16 * sin(j * 4.0)), Vector3(x, 0.82, 28.95)))
		x += s * 0.5 + (s - 0.12) * 0.5 + 0.12
	x = 7.95
	for j in 8:
		var s := 0.56 - 0.042 * j
		_weight(k, j + 1, s, Transform3D(Basis(Vector3.UP, 0.3 * sin(j * 5.0)), Vector3(x, 0.56, 29.64)))
		x += s + 0.12
	x = 7.85
	for j in 13:
		var s := 0.245 - 0.0125 * j
		if j != 7:      # (one is lent out)
			_weight(k, j + 2, s, Transform3D(Basis(Vector3.UP, 0.7 * sin(j * 3.0)), Vector3(x, 0.295, 30.24)))
		x += s + 0.095
	# the clerk's table
	Rooms.furnish(z, {"c": v2(7.4, 36.2), "y": 0.0}, [["xanadu_works_scribe_desk", 0.0, 0.0, 200.0], ["xanadu_common_stool", 0.3, 0.9, 10.0], ["xanadu_works_tally_board", 1.7, -0.3, 200.0, 0.0, 1.2], ["xanadu_works_weigh_scale", -1.5, 0.2, 170.0]], PALE)
	# and on the wall of the servants' houses the chair in which the Sultan is weighed: it is as broad as a bed, and there is a ring at each corner of it
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-9.86, 0.0, 33.4)))
	for s: float in [-1.0, 1.0]:
		k.bx("beam.k", s * 0.86 - 0.07, 1.90, 0.0, s * 0.86 + 0.07, 2.06, 1.30, 0.02)
		k.tube("beam.k", PackedVector3Array([Vector3(s * 0.86, 1.25, 0.02), Vector3(s * 0.86, 1.93, 1.0)]), 0.045, 7)
	k.bx("plank", -1.05, 2.06, 0.02, 1.05, 2.11, 1.32, 0.01)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.11, 0.66)))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.bx("wal", sx * 0.80 - 0.05, 0.0, sz * 0.46 - 0.05, sx * 0.80 + 0.05, 0.72 if sz > 0.0 else 1.42, sz * 0.46 + 0.05, 0.012)
			k.tube("iron", Cd.up3(Cd.ring(14, 0.055, v2(sx * 0.80, 0.0)), sz * 0.46 + 0.062) if sz > 0.0 else PackedVector3Array([Vector3(sx * 0.80, 1.42, -0.46), Vector3(sx * 0.80, 1.50, -0.46)]), 0.012, 6)
		k.bx("wal", sx * 0.80 - 0.055, 0.70, -0.46, sx * 0.80 + 0.055, 0.76, 0.55, 0.015)
		k.bx("wal", sx * 0.80 - 0.04, 0.32, -0.46, sx * 0.80 + 0.04, 0.42, 0.46, 0.008)
	for sz: float in [-1.0, 1.0]:
		k.bx("wal", -0.80, 0.32, sz * 0.46 - 0.04, 0.80, 0.42, sz * 0.46 + 0.04, 0.008)
	k.bx("plait", -0.76, 0.375, -0.42, 0.76, 0.415, 0.42, 0.0)
	k.bx("wal", -0.80, 1.28, -0.49, 0.80, 1.40, -0.43, 0.01)
	for j in 11:
		k.bx("wal", -0.70 + 0.14 * j - 0.018, 0.42, -0.475, -0.70 + 0.14 * j + 0.018, 1.30, -0.445, 0.004)
	k.pop()
	k.pop()
	# a brass pin in the trestle for every year it has carried them, each higher than the last
	for j in 17:
		var y := 0.95 + 0.0105 * j * j * 0.55 + 0.045 * j
		var w := lerpf(2.35, 0.16, (y - 0.35) / 8.2)
		k.ball("brass", Vector3(PIVOT.x - 0.59, y, PIVOT.z + w), 0.024, 8)
	z.thing({"id": "yard.balance", "p": Vector3(4.0, 4.6, 33.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "yard.stones", "p": Vector3(9.6, 1.0, 29.4), "kind": "look", "reach": 3.0})
	z.thing({"id": "yard.pins", "p": Vector3(3.4, 1.6, 35.0), "kind": "read", "reach": 2.0})
	z.thing({"id": "yard.chair", "p": Vector3(-9.0, 2.7, 33.4), "kind": "look", "reach": 4.0})


# ------------------------------------------------------------------ the dyers' pits: one dye in fifty-seven strengths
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


## how strong a vat is: from the north, where one can still see its bottom, there and back again to the mother vat beside the curtain, which has never been empty
static func strong(i: int, j: int) -> int:
	return j * 5 + (i if j % 2 == 0 else 4 - i)


static func _pits(z: Node3D, k: Cd) -> void:
	var col := VAT * sqrt(3.0)      # from one column of cells to the next
	var had := {}
	var list: Array = []
	for j in 9:
		for i in 5:
			var c := v2(-6.25 + col * i, (-39.0 if j < 3 else -35.72) + 2.0 * VAT * (j + 0.5 * (i % 2)))
			had[Vector2i(i, j)] = c
			list.append([c, (i * 7 + j * 11) % 9, strong(i, j)])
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
		for x: float in [-7.0, 0.30]:
			k.tube("beam", PackedVector3Array([Vector3(x, 0.0, zz), Vector3(x + 0.03, 2.60, zz)]), [0.065, 0.045], 7, true)
			for s: float in [-1.0, 1.0]:
				k.tube("beam", PackedVector3Array([Vector3(x + 0.02, 2.36, zz), Vector3(x + 0.02, 2.62, zz + s * 0.10)]), [0.035, 0.022], 6, true)
		k.tube("bamb", PackedVector3Array([Vector3(-7.45, 2.52, zz), Vector3(-3.4, 2.44, zz), Vector3(0.75, 2.52, zz)]), 0.036, 8, true)
		for i in 10:
			var x := -6.55 + 0.66 * i
			if (i * 7 + j) % 11 == 3:
				continue
			_skein(k, Vector3(x, 2.50 - 0.07 * sin(PI * (x + 7.0) / 7.3), zz), v2(10.0 * ((i * 5 + j) % 9), 10.0 * strong(mini(4, i / 2), j)), 0.092 + 0.012 * sin(x * 9.0), 0.86 + 0.10 * sin(x * 5.0 + j), 0.10 * sin(x * 13.0 + j))
	# planks to stand on, a stirring pole left in a vat, buckets
	for q: Array in [[-5.5, -36.4, 0.02], [-2.6, -27.6, -0.03], [-4.1, -22.9, 0.05]]:
		k.push(Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], DECK + 0.072, q[1])))
		k.bx("plank", -1.75, 0.0, -0.16, 1.75, 0.045, 0.16, 0.006)
		k.pop()
	for q: Array in [[Vector2i(1, 1), 0.7], [Vector2i(3, 5), 2.4], [Vector2i(2, 7), 4.0]]:
		var c: Vector2 = had[q[0]]
		k.tube("bamb", PackedVector3Array([Vector3(c.x - cos(q[1]) * 0.35, 0.25, c.y - sin(q[1]) * 0.35), Vector3(c.x + cos(q[1]) * 0.95, 1.95, c.y + sin(q[1]) * 0.95)]), 0.026, 7, true)
	for q: Array in [[-8.0, -30.9, "wal"], [-7.7, -30.4, "plank"], [0.05, -33.9, "copp"], [-8.2, -24.0, "copp"]]:
		k.put(Shed.bucket(k, q[2]), Transform3D(Basis(Vector3.UP, float(q[0]) * 3.0), Vector3(q[0], 0.0, q[1])))
	# what is let out of them, all of it in one channel
	Garden.channel(k, PackedVector2Array([v2(1.1, -20.6), v2(1.1, -43.2)]), 0.78, 0.02, {"kb": 0.10, "deep": 0.17, "h": 0.12, "key": "cu.sl", "lining": "cu.#2a3550", "run": ""})
	Flow.ribbon(k, "li.d3", PackedVector2Array([v2(1.1, -20.7), v2(1.1, -43.1)]), 0.70, -0.120)
	for zz: float in [-33.0, -26.4]:
		k.bx("cu.sl", 0.50, -0.06, zz - 1.0, 1.70, 0.035, zz + 1.0, 0.012, "b")
	k.bx("cu.sl", 0.55, -0.16, -43.5, 1.65, 0.03, -43.1, 0.02, "b")
	for i in 7:
		k.bx("iron", 0.74 + 0.115 * i, -0.02, -43.12, 0.77 + 0.115 * i, 0.028, -42.5, 0.003)
	z.thing({"id": "yard.pits", "p": Vector3(-3.0, 0.7, -30.0), "kind": "look", "reach": 6.0})
	z.thing({"id": "yard.drain", "p": Vector3(1.1, 0.2, -36.0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the curtain
static func _gantry(z: Node3D, k: Cd) -> void:
	var X := [-9.25, -4.1, 1.35, 9.55, 13.45]
	var H := 9.15
	for x: float in X:
		for zz: float in [-17.5, -14.5]:
			k.bx("beam.k", x - 0.15, 0.0, zz - 0.15, x + 0.15, H, zz + 0.15, 0.03, "b")
			k.bx("cu.sl", x - 0.27, 0.0, zz - 0.27, x + 0.27, 0.42, zz + 0.27, 0.04, "b")
			k.sol_box(x - 0.2, 0.0, zz - 0.2, x + 0.2, H, zz + 0.2)
		for y: float in [H - 0.10, 6.2]:
			k.bx("beam.k", x - 0.11, y - 0.13, -18.0, x + 0.11, y + 0.13, -14.0, 0.02)
		for s: float in [-1.0, 1.0]:      # it is braced across
			k.tube("beam.k", PackedVector3Array([Vector3(x, 6.3 if s > 0.0 else H - 0.2, -17.45), Vector3(x, H - 0.2 if s > 0.0 else 6.3, -14.55)]), 0.06, 7)
	for zz: float in [-17.5, -16.0, -14.5]:
		k.bx("beam.k", -9.75, H + 0.02, zz - 0.10, 13.95, H + 0.26, zz + 0.10, 0.02)
	k.bx("plank", -9.6, H + 0.27, -15.55, 13.8, H + 0.32, -14.85, 0.01)      # where the dyers go along it, and the rail they hold on to
	k.tube("rope", PackedVector3Array([Vector3(-9.6, H + 1.2, -14.75), Vector3(-4.1, H + 1.05, -14.75), Vector3(1.4, H + 1.2, -14.75), Vector3(7.6, H + 1.05, -14.75), Vector3(13.8, H + 1.2, -14.75)]), 0.018, 5)
	for x: float in [-9.6, -4.1, 1.4, 7.6, 13.8]:
		k.tube("beam.k", PackedVector3Array([Vector3(x, H + 0.2, -14.75), Vector3(x, H + 1.24, -14.75)]), 0.03, 6, true)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-8.6, 0.0, -13.5)))
	for s: float in [-0.24, 0.24]:
		k.tube("beam.k", PackedVector3Array([Vector3(s, 0.0, 0), Vector3(s, H + 1.2, 1.15)]), 0.035, 7, true)
	for j in range(1, 33):
		var t := j / 34.5
		k.tube("beam.k", PackedVector3Array([Vector3(-0.24, (H + 1.2) * t, 1.15 * t), Vector3(0.24, (H + 1.2) * t, 1.15 * t)]), 0.018, 5)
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
		k.bx("willow", x - 0.03, H + 0.24, -17.5 + 1.5 * (i % 3) - 0.13, x + 0.03, H + 0.40, -17.5 + 1.5 * (i % 3) + 0.13, 0.0)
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
	for q: Array in [[10.2, 9.0, "mu.#c9922c", 0, 0.05], [10.6, 14.6, "mu.#2f5f92", 1, -0.06], [9.9, 20.6, "mu.#9a4034", 2, 0.03]]:
		k.push(Transform3D(Basis(Vector3.UP, q[4]), Vector3(q[0], 0.0, q[1])))
		for x: float in [-1.6, 1.6]:
			for w: float in [-1.45, 1.45]:
				var h := 2.75 if x > 0.0 else 2.35
				k.tube("bamb", PackedVector3Array([Vector3(x, 0.0, w), Vector3(x, h, w)]), 0.035, 7, true)
				k.tube("rope", PackedVector3Array([Vector3(x, h - 0.05, w), Vector3(x + signf(x) * 0.75, 0.05, w + signf(w) * 0.35)]), 0.010, 4)
		Parts.cloth(k, str(q[2]), 3.36, 3.5, 24, 9, func(u: float, v: float) -> Vector3:
			var x := lerpf(1.75, -1.75, v)
			return Vector3(x, 2.55 + 0.114 * x - 0.24 * sin(PI * v) * (0.6 + 0.4 * sin(PI * u)) - 0.03 * absf(sin(u * PI * 6.0)) * sin(PI * v), -1.68 + 3.36 * u), true, true)
		k.bx("plank", -0.9, 0.62, -1.3, 0.5, 0.67, 1.3, 0.01)
		for w: float in [-1.1, 1.1]:
			k.bx("beam", -0.8, 0.0, w - 0.05, 0.4, 0.62, w + 0.05, 0.01, "b")
		k.sol_box(-0.9, 0.0, -1.3, 0.5, 0.7, 1.3)
		k.pop()
		var goods: Array = [["pome", "plum", "date", "pear"], ["saff", "pist", "nut", "date"], ["melon", "pear", "green", "nut"]][int(q[3])]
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


## along the servants' wall the porters wait: a bench, an awning over it that has been mended with whatever there was, their frames leaning beside them, a jar of water, somebody's dinner
static func _porters(z: Node3D, k: Cd) -> void:
	var x := -9.95
	var a := 12.2
	var b := 25.0
	k.sb("cu.gy", x, 0.0, a, x + 0.62, 0.44, b, 0.03)
	k.bx("plait", x, 0.44, a + 0.1, x + 0.58, 0.47, b - 0.1, 0.0, "b")
	for j in 9:
		k.put(Parts.cushion(k, ["felt.b", "rp.#6a5742", "felt.w", "rp.#2b3a5c", "rp.#4a3a2c"][j % 5], 0.52, 0.52, 0.09), Transform3D(Basis(Vector3.UP, 0.09 * sin(j * 3.0)), Vector3(x + 0.32, 0.47, a + 0.75 + 1.36 * j + 0.2 * sin(j * 2.0))))
	# the awning, on bamboo: from a beam on the wall down to a rope between poles
	k.bx("beam.k", x, 3.18, a - 0.3, x + 0.10, 3.32, b + 0.3, 0.01)
	var n := 14
	for j in 5:
		k.tube("bamb", PackedVector3Array([Vector3(x + 2.65, 0.0, a + (b - a) * j / 4.0), Vector3(x + 2.60, 2.50, a + (b - a) * j / 4.0)]), 0.036, 7, true)
		k.sol_cyl(Vector3(x + 2.63, 0.0, a + (b - a) * j / 4.0), 0.06, 2.5)
	k.tube("rope", PackedVector3Array([Vector3(x + 2.60, 2.47, a), Vector3(x + 2.60, 2.47, b)]), 0.012, 5)
	for j in n:
		var w0 := a - 0.15 + (b - a + 0.3) * j / n
		var w1 := (b - a + 0.3) / n
		Parts.cloth(k, ["mu.cm", "mu.#cfc1a2", "mu.cm", "mu.cm", "mu.#8f8064", "mu.#d8ccb2", "mu.cm", "mu.#5f6f8c", "mu.#cfc1a2"][j % 9], w1, 3.1, 2, 8, func(u: float, v: float) -> Vector3:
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
		p.strap("rp.#2b3a5c", PackedVector3Array([Vector3(-0.17, 0.86, 0.0), Vector3(-0.13, 0.58, -0.10), Vector3(0.0, 0.50, -0.14), Vector3(0.13, 0.58, -0.10), Vector3(0.17, 0.86, 0.0)]), PackedVector3Array([Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1), Vector3(0, 0, -1)]), 0.07, 0.006)
	for j in 6:
		k.put("packframe", Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -0.16) * Basis(Vector3.BACK, 0.05 * sin(j * 5.0)), Vector3(x + 0.22, 0.0, b + 0.55 + 0.44 * j if j < 1 else a - 0.55 - 0.44 * (j - 1))))
	k.put(Parts.jar(k, 0.95, "cu.#7d4a30", "cu.#7d4a30"), Transform3D(Basis.IDENTITY, Vector3(x + 1.05, 0.0, a - 0.35)))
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
		return {"x": x, "y": 3.72, "w": 1.9, "h": 0.86, "head": "flat", "orders": [[0.12, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.4, "sill": "pt.wh"})}, {"gold": "", "brow": "wh", "trim": "beam"})
	Shell.block(z, Cd.rect2(-29.8, 10.2, -9.95, 44.6), 0.0, 7.5, FAMILIES, {}, {"gold": "", "brow": "wh", "trim": "beam"})
	Roofs.life(z, Rect2(-29.0, -39.8, 18.2, 13.0), 5.8, 31, {"kinds": ["line", "line", "line", "line", "pots", "cist", "birds"], "fill": 0.9, "hue": "tq"})
	Roofs.life(z, Rect2(-29.0, 11.0, 18.2, 32.6), 6.9, 32, {"keep": [Rect2(-22.0, 10.0, 4.0, 35.0)], "fill": 0.92, "cell": 3.6})
	# the wall across the north, the two gates in it
	var W := {"t": 0.6, "cap": "cu.bk"}
	var g := {"w": 3.0, "h": 3.4, "head": "flat", "orders": [[0.22, -0.05, "beam.k"], [0.10, 0.06, "beam"]], "rev": "cu.cm", "sill": ""}
	Garden.wall(z, v2(-10.0, -47.4), v2(4.7, -47.4), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(4.7, -47.6), v2(4.7, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(4.7, -44.6), v2(7.2, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.arch(k, Transform3D(Basis.IDENTITY, Vector3(9.4, 0.0, -44.6)), 2.2, 4.5, 0.8, g, {"foot": "poly", "crest": ["step", "pt.wh", 0.86, 0.6]})
	Garden.wall(z, v2(11.6, -44.6), v2(30.7, -44.6), 0.0, 3.6, "pt.wh", W)
	Garden.wall(z, v2(30.7, -44.6), v2(30.7, -40.8), 0.0, 3.6, "pt.wh", W)
	# and what is left open beside the towers of the gate
	Garden.wall(z, v2(-10.05, 44.5), v2(-10.05, 49.2), 0.0, 3.6, "bk.plain", W)
	Garden.wall(z, v2(14.45, 46.2), v2(14.45, 49.2), 0.0, 3.6, "bk.plain", W)
