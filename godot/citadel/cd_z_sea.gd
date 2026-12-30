extends RefCounted
## THE SUNLESS SEA (2026-12-24): the cistern under the court. "Through caverns measureless to man / Down to a sunless sea." Fifty-four columns, each from some
## older building, stand in black water that shows them twice (cd_zone.gd `mirrored`). One lamp, on the Keeper's boat; the court's river comes down through
## the vault as a white column in a cold light; far off at the north a slot of day, where the sea runs out of the cliff. East, the caverns the river comes in by.
## Axes: the zone's own (0, -8.5, 50): the quays at 0, the water at WATER.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const SnFace := preload("res://sanctum/sn_face.gd")
const WATER := -1.0
const FAR_BIT := 8                 # (the Wheel House's layer and the envoys': nothing of theirs is within a hundred metres)
const B := 6.0                     # a bay
const SP := 1.80                   # the arches spring here
const HALF := 2.54                 # half an arch's opening
const RING := 0.36                 # and its stones are so deep
const T := 0.28                    # half an arch's thickness
const WEB := 2.84                  # half the vault's own curve
const FALL := Vector2(0.0, -21.0)
const WARM := Color(1.0, 0.70, 0.38)
const COLD := Color(0.62, 0.82, 1.0)
const NICHES := [-21.0, -9.0, 3.0, 15.0]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var w: Cd = z.mirrored(WATER, FAR_BIT)
	_vaults(w)
	_columns(w)
	_quays(z, w)
	_fall(z, w)
	_boat(z)
	_afloat(z)
	_keeper(z, w)
	_mouth(z)
	_adit(z, w)
	_cave(z)
	z.set_meta("start", [Vector3(-16.8, 0.05, 28.2), -60.0])


# ------------------------------------------------------------------ the forest
static func _line() -> PackedVector2Array:
	return Cd._vault_line("persian", WEB, 0.0, 10)


static func _high(l: PackedVector2Array, u: float) -> float:
	return (Cd.on_vault(l, clampf(u, -WEB, WEB)) as Array)[0]


## a striped arch from one column's head to the next, along x, its springing at 0; `half`: only the half to the left of its crown (against a wall)
static func _arch(w: Cd, half: bool) -> String:
	var nm := "seaarch" + ("h" if half else "")
	if w.has_part(nm):
		return nm
	var p := w.piece(nm)
	var a := Cd._vault_line("persian", HALF, 0.0, 14)
	var n := a.size() - 1
	var out := PackedVector2Array()
	for j in n + 1:
		var d := (a[mini(j + 1, n)] - a[maxi(j - 1, 0)]).normalized()
		out.append(a[j] + v2(-d.y, d.x) * RING)
	out[n / 2] = v2(0, a[n / 2].y + RING * 1.10)
	out[0] = v2(-HALF - RING, 0)
	out[n] = v2(HALF + RING, 0)
	var step := 2
	for j in range(0, n / 2 if half else n, step):
		var key: String = "red" if (j / step) % 2 == 0 else "cu.cm"
		for q in step:
			var i0 := a[j + q]
			var i1 := a[j + q + 1]
			var o0 := out[j + q]
			var o1 := out[j + q + 1]
			for s: float in [-1.0, 1.0]:
				p.quad(key, Vector3(i0.x, i0.y, s * T), Vector3(i1.x, i1.y, s * T), Vector3(o1.x, o1.y, s * T), Vector3(o0.x, o0.y, s * T), Vector3(0, 0, s))
			var d := (i1 - i0).normalized()
			p.quad(key, Vector3(i0.x, i0.y, -T), Vector3(i1.x, i1.y, -T), Vector3(i1.x, i1.y, T), Vector3(i0.x, i0.y, T), Vector3(d.y, -d.x, 0))
	return nm


## a bay's vault, its springing at 0, its middle at the origin. half: the part of it left of its middle
static func _cell(w: Cd, half: bool) -> String:
	var nm := "seacell" + ("h" if half else "")
	if w.has_part(nm):
		return nm
	var p := w.piece(nm)
	var l := _line()
	var e := B * 0.5 - T + 0.05
	for q in 4:
		if half and q == 1:      # (the web on the far side of the wall)
			continue
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Vector3.ZERO))
		var s0 := -1.0
		var s1 := 1.0
		if half and q == 0:
			s1 = 0.0
		if half and q == 2:
			s0 = 0.0
		var rows: Array = []
		for i in 9:
			var zz := e * i / 8.0
			var row := PackedVector3Array()
			for j in 13:
				var x := zz * lerpf(s0, s1, j / 12.0)
				row.append(Vector3(x, _high(l, x), zz))
			rows.append(row)
		p.sheet("haz", rows, false, 1.0)
		p.pop()
	for q in 4:      # a rib of cut stone up each groin
		var sx := [-1.0, -1.0, 1.0, 1.0][q] as float
		var sz := [-1.0, 1.0, 1.0, -1.0][q] as float
		if half and sx > 0.0:
			continue
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		for j in 11:
			var u := e * j / 10.0
			pts.append(Vector3(sx * u, _high(l, u), sz * u))
			nr.append(Vector3(-sx * 0.3, -1.0, -sz * 0.3).normalized())
		p.strap("cu.cm", pts, nr, 0.17, 0.07)
	return nm


static func _vaults(w: Cd) -> void:
	for i in range(-3, 4):
		for j in 10:
			var c := v2(B * i, -27.0 + B * j)
			if c == FALL:
				continue
			var turn := Basis.IDENTITY if i < 3 else Basis(Vector3.UP, 0.0)
			if absi(i) == 3:
				if i < 0:
					turn = Basis(Vector3.UP, PI)
				w.put(_cell(w, true), Transform3D(turn, Vector3(c.x, SP, c.y)))
			else:
				w.put(_cell(w, false), Transform3D(turn, Vector3(c.x, SP, c.y)))
	# the bay the river comes down through: the vault about a round eye
	var l := _line()
	var e := B * 0.5 - T + 0.05
	var rows: Array = []
	for r in 8:
		var row := PackedVector3Array()
		for j in 65:
			var a := TAU * j / 64.0
			var d := lerpf(1.2, e / maxf(absf(cos(a)), absf(sin(a))), r / 7.0)
			var q := v2(cos(a), sin(a)) * d
			row.append(Vector3(FALL.x + q.x, SP + maxf(_high(l, q.x), _high(l, q.y)), FALL.y + q.y))
		rows.append(row)
	w.sheet("haz", rows, true, 1.0)
	# arches: across (each row of columns, and both end walls), and along
	for j in 11:
		for i in range(-3, 4):
			var x := B * i
			if absi(i) == 3:
				w.put(_arch(w, true), Transform3D(Basis.IDENTITY if i > 0 else Basis(Vector3.UP, PI), Vector3(x, SP, -30.0 + B * j)))
			else:
				w.put(_arch(w, false), Transform3D(Basis.IDENTITY, Vector3(x, SP, -30.0 + B * j)))
	for i in 6:
		for j in 10:
			w.put(_arch(w, false), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.0 + B * i, SP, -27.0 + B * j)))


## fifty-four, in twenty-seven kinds: one base, one shaft, one head of three different houses, cut or blocked up to one height
const STONES := ["cal", "red", "serp", "cu.cm", "blk", "ony", "neph", "mb.#6e2c25", "alab", "amaz.d", "opal", "cal", "porph", "mb.#8a5a4f"]      # (nothing that no quarry has: white, sandstone, serpentine, tuff, basalt, onyx, jade, two red marbles, alabaster, amazonite, opal, porphyry)
static func _column(w: Cd, j: int) -> String:
	var nm := "seacol_%d" % j
	if w.has_part(nm):
		return nm
	var p := w.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9100 + j * 77
	var r := rng.randf_range(0.26, 0.37)
	var foot := WATER - 0.25
	var top := SP - 0.27
	var s0: String = STONES[(j * 5 + 2) % STONES.size()]
	var s1: String = STONES[(j * 3) % STONES.size()]
	var s2: String = STONES[(j * 7 + 5) % STONES.size()]
	var y := foot
	match j % 5:      # what it stands on
		0:
			p.prism(s0, Cd.rect2(-0.48, -0.48, 0.48, 0.48), y, y + 0.62)
			y += 0.62
			p.loft(s0, [[Cd.ring(28, r * 1.45), y], [Cd.ring(28, r * 1.5), y + 0.07], [Cd.ring(28, r * 1.2), y + 0.15], [Cd.ring(28, r * 1.02), y + 0.20]])
			y += 0.20
		1:
			p.prism(s0, Cd.cruci(0.52, 0.52, 3, 0.09), y, y + 0.95)
			y += 0.95
		2:
			p.loft(s0, [[Cd.ring(8, 0.56, Vector2.ZERO, PI / 8), y], [Cd.ring(8, 0.50, Vector2.ZERO, PI / 8), y + 0.48], [Cd.ring(8, r * 1.3, Vector2.ZERO, PI / 8), y + 0.56]], false)
			y += 0.55
		3:      # (another column's head, upside down)
			p.loft(s0, [[Cd.fluted(0.50, 12, 0.10, 0.0, 4, true), y], [Cd.fluted(0.52, 12, 0.13, 0.0, 4, true), y + 0.42], [Cd.fluted(0.42, 12, 0.10, 0.0, 4, true), y + 0.66], [Cd.fluted(r * 1.05, 12, 0.02, 0.0, 4, true), y + 0.82]])
			y += 0.80
		4:
			p.lathe(s0, PackedVector2Array([v2(0.52, y), v2(0.52, y + 0.30), v2(0.46, y + 0.34), v2(0.46, y + 0.70), v2(r * 1.25, y + 0.78), v2(r * 1.25, y + 0.84), v2(0.0, y + 0.84)]), 32)
			y += 0.84
	var cap := top - [0.42, 0.58, 0.34, 0.50][j % 4] as float
	match j % 7:      # the shaft
		0:
			p.loft(s1, [[Cd.ring(28, r), y], [Cd.ring(28, r * 0.98), lerpf(y, cap, 0.4)], [Cd.ring(28, r * 0.88), cap]])
		1:
			p.loft(s1, [[Cd.fluted(r, 16, 0.10), y], [Cd.fluted(r * 0.88, 16, 0.10), cap]])
		2, 6:
			var rows: Array = []
			for q in 15:
				rows.append([Cd.fluted(r * lerpf(1.02, 0.92, q / 14.0), 6 + j % 4, 0.20, (1.0 if j % 2 == 0 else -1.0) * q / 14.0 * 2.3, 5, true), lerpf(y, cap, q / 14.0)])
			p.loft(s1, rows)
		3:
			p.taper(s1, Cd.ring(8, r * 1.08, Vector2.ZERO, PI / 8), y, Cd.ring(8, r * 0.94, Vector2.ZERO, PI / 8), cap, {"top": false})
			p.lathe("gilt", PackedVector2Array([v2(r * 1.02, lerpf(y, cap, 0.52)), v2(r * 1.14, lerpf(y, cap, 0.54)), v2(r * 1.14, lerpf(y, cap, 0.58)), v2(r * 1.02, lerpf(y, cap, 0.60))]), 24)
		4:      # drums of two stones
			var nd := 5
			for q in nd:
				p.lathe([s1, s2][q % 2], PackedVector2Array([v2(r, lerpf(y, cap, float(q) / nd)), v2(r, lerpf(y, cap, (q + 1.0) / nd))]), 28)
		5:      # a bundle of reeds, tied
			p.loft(s1, [[Cd.fluted(r * 1.05, 10, 0.22, 0.0, 5, true), y], [Cd.fluted(r * 0.95, 10, 0.22, 0.0, 5, true), cap]])
			p.lathe(s2, PackedVector2Array([v2(r * 0.9, cap - 0.30), v2(r * 1.10, cap - 0.28), v2(r * 1.10, cap - 0.14), v2(r * 0.9, cap - 0.12)]), 28)
	var neck := r * 0.90
	match j % 4:      # its head
		0:
			p.loft(s2, [[Cd.ring(28, neck * 1.1), cap - 0.02], [Cd.ring(28, neck * 1.15), cap + 0.05], [Cd.fluted(0.36, 12, 0.10, 0.0, 4, true), cap + 0.22], [Cd.fluted(0.47, 12, 0.13, 0.0, 4, true), top]])
		1:
			for q in 4:
				p.prism(s2, Cd.cruci(lerpf(neck, 0.47, q / 3.0), lerpf(neck, 0.47, q / 3.0), 2, 0.05), lerpf(cap, top, q / 4.0), lerpf(cap, top, (q + 1) / 4.0), {"bot": true})
		2:
			p.taper(s2, Cd.ring(8, neck * 1.05, Vector2.ZERO, PI / 8), cap, Cd.ring(8, 0.50, Vector2.ZERO, PI / 8), top, {"bot": true})
		3:
			p.loft(s2, [[Cd.ring(28, neck * 1.12), cap - 0.02], [Cd.ring(28, neck * 1.22), cap + 0.06], [Cd.ring(28, neck * 1.0), cap + 0.12], [Cd.ring(28, 0.40), cap + 0.30], [Cd.ring(28, 0.49), cap + 0.42], [Cd.ring(28, 0.47), top]])
	# the block they all have in common
	p.taper("cu.cm", Cd.rect2(-0.36, -0.36, 0.36, 0.36), top - 0.02, Cd.rect2(-0.47, -0.47, 0.47, 0.47), SP - 0.08, {"bot": true, "top": false})
	p.prism("cu.cm", Cd.rect2(-0.47, -0.47, 0.47, 0.47), SP - 0.08, SP + 0.01, {"top": true})
	p.sol_cyl(Vector3(0, WATER - 1.0, 0), 0.46, SP + 1.0 - WATER)
	return nm


static func _columns(w: Cd) -> void:
	var j := 0
	for r in 9:
		for i in 6:
			var at := Vector3(-15.0 + B * i, 0.0, -24.0 + B * r)
			if i == 1 and r == 8:
				_queen(w, at)
			else:
				w.put(_column(w, (j * 11) % 27), Transform3D(Basis(Vector3.UP, 0.4 * j), at))
			j += 1


## THE ONE THAT STANDS ON ITS HEAD: some old kingdom's colossus, set crown down for a foot, so that only the water shows her the right way up
static func _queen(w: Cd, at: Vector3) -> void:
	var p := w.piece("seaqueen")
	p.push(Transform3D(Basis(Vector3.RIGHT, PI) * Basis(Vector3.UP, PI), Vector3(0, WATER + 0.60, 0.10)))
	SnFace.head(p, "red", 0.50, 34, 52, true)
	p.pop()
	p.loft("red", [[Cd.ring(28, 0.34, v2(0, -0.14)), WATER + 1.10], [Cd.ring(28, 0.33, v2(0, -0.10)), WATER + 1.40], [Cd.ring(28, 0.40, v2(0, -0.04)), WATER + 1.52], [Cd.ring(28, 0.44), WATER + 1.58]])
	p.lathe("red", PackedVector2Array([v2(0.44, WATER + 1.58), v2(0.44, WATER + 1.67), v2(0.0, WATER + 1.67)]), 28)
	p.lathe("cal", PackedVector2Array([v2(0.34, WATER + 1.65), v2(0.35, WATER + 1.73), v2(0.28, WATER + 1.77), v2(0.27, 1.15)]), 28)
	p.loft("gz.tq", [[Cd.ring(28, 0.30), 1.12], [Cd.fluted(0.36, 12, 0.10, 0.0, 4, true), 1.30], [Cd.fluted(0.47, 12, 0.13, 0.0, 4, true), SP - 0.27]])
	p.taper("cu.cm", Cd.rect2(-0.36, -0.36, 0.36, 0.36), SP - 0.29, Cd.rect2(-0.47, -0.47, 0.47, 0.47), SP - 0.08, {"bot": true, "top": false})
	p.prism("cu.cm", Cd.rect2(-0.47, -0.47, 0.47, 0.47), SP - 0.08, SP + 0.01, {"top": true})
	p.sol_cyl(Vector3(0, WATER - 1.0, 0), 0.5, SP + 1.0 - WATER)
	w.put("seaqueen", Transform3D(Basis.IDENTITY, at))


# ------------------------------------------------------------------ the quays, the walls, the water
const STEPS := 1.05                # half the landing's width
static func _quays(z: Node3D, w: Cd) -> void:
	var q := PackedVector2Array([v2(-18, -30), v2(-11.5, -30), v2(-11.5, -27.4), v2(-15.4, -27.4), v2(-15.4, 26.4), v2(-STEPS, 26.4), v2(-STEPS, 28.0), v2(STEPS, 28.0), v2(STEPS, 26.4), v2(15.4, 26.4), v2(15.4, 18.0), v2(18, 18), v2(18, 30), v2(-18, 30)])
	w.flat("wetr", q, 0.0)
	w.sol_floor(q, 0.0, 1.4)
	var edge := PackedVector3Array()
	for j in range(1, 12):
		var a := q[j]
		var b := q[(j + 1) % q.size()]
		if j >= 11:
			break
		var n2 := (b - a).orthogonal().normalized()
		# (the water is on the side away from the quay's own middle)
		var mid := (a + b) * 0.5
		if Geometry2D.is_point_in_polygon(mid + n2 * 0.05, q):
			n2 = -n2
		if absf(a.x) == STEPS and absf(b.x) == STEPS and a.y == 28.0:
			continue
		w.quad("wetr", Vector3(a.x, WATER - 0.2, a.y), Vector3(b.x, WATER - 0.2, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(n2.x, 0, n2.y))
		var kerb := PackedVector2Array([a - n2 * 0.30, b - n2 * 0.30, b + n2 * 0.03, a + n2 * 0.03])
		w.prism("cu.cm", kerb if Cd.area2(kerb) > 0.0 else PackedVector2Array([kerb[3], kerb[2], kerb[1], kerb[0]]), -0.06, 0.075, {"bot": true})
	# down to the boat
	for j in 5:
		var y := -0.17 * (j + 1)
		w.bx("wetr", -STEPS, WATER - 0.2, 28.0 - 0.32 * (j + 1), STEPS, y, 28.0 - 0.32 * j, 0.0, "bew")
	for s: float in [-1.0, 1.0]:
		w.quad("wetr", Vector3(s * STEPS, WATER, 26.4), Vector3(s * STEPS, WATER, 28.0), Vector3(s * STEPS, 0, 28.0), Vector3(s * STEPS, 0, 26.4), Vector3(-s, 0, 0))
	w.sol_hull(PackedVector3Array([Vector3(-STEPS, 0, 28.05), Vector3(STEPS, 0, 28.05), Vector3(-STEPS, -0.85, 26.4), Vector3(STEPS, -0.85, 26.4), Vector3(-STEPS, -1.4, 26.4), Vector3(STEPS, -1.4, 26.4), Vector3(-STEPS, -1.4, 28.05), Vector3(STEPS, -1.4, 28.05)]))
	# the thread: a red rope on bronze pins along every edge one could walk off. It begins at the Keeper's door and it ends at the boat
	var runs := [[v2(-15.62, -27.2), v2(-15.62, 26.62), v2(-STEPS - 0.18, 26.62)], [v2(STEPS + 0.18, 26.62), v2(15.62, 26.62), v2(15.62, 18.2), v2(17.8, 18.2)], [v2(-15.62, -27.62), v2(-11.72, -27.62), v2(-11.72, -29.8)]]
	for run: Array in runs:
		for i in run.size() - 1:
			var a: Vector2 = run[i]
			var b: Vector2 = run[i + 1]
			var n := maxi(1, roundi(a.distance_to(b) / 3.0))
			for j in n:
				var c := a.lerp(b, float(j) / n)
				var d := a.lerp(b, (j + 1.0) / n)
				_pin(w, c)
				var rope := PackedVector3Array()
				for t in 9:
					var u := t / 8.0
					rope.append(Vector3(lerpf(c.x, d.x, u), 0.93 - 0.17 * 4.0 * u * (1.0 - u), lerpf(c.y, d.y, u)))
				w.tube("vt.cr", rope, 0.019, 8)
			_pin(w, b)
			var m := (a + b) * 0.5
			var h := (b - a) * 0.5
			w.sol_box(m.x - absf(h.x) - 0.04, 0.0, m.y - absf(h.y) - 0.04, m.x + absf(h.x) + 0.04, 1.15, m.y + absf(h.y) + 0.04)
	# the walls: brick, a dark foot as high as the water has ever stood, a line of white salt over it
	var keep: Cd = z.k
	z.k = w
	var r := Rooms.rec(z, "sea.water")
	var lit: Array = []
	for nz: float in NICHES:
		lit.append({"x": -nz, "y": 0.98, "w": 0.72, "h": 1.05, "head": "persian", "orders": [[0.10, 0.03, "cu.cm"]], "niche": {"back": "gz.tq", "hood": ["haz", "gz.tq"], "edge": "cu.cm", "deep": 0.34, "tiers": 2, "cells": 3, "floor": "cu.cm"}})
	Rooms.walls(z, r, {"bands": [[0.0, 0.34, "wetr"], [0.34, 0.40, "cu.cm"], [0.40, 99.0, "haz"]], "wall_h": 4.60, "cut": ["sea.mouth"], "at": {"sea.mouth": {"head": "persian", "orders": [[0.22, -0.03, "cu.cm"]], "rev": "cu.cm"}}}, {"more": {3: lit}, "win": {}})
	for nz: float in NICHES:
		w.put(Parts.butter_lamps(w, 0.46, 3, 2), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-18.17, 1.02, nz)))
		z.lamp_under(z.omni(Vector3(-17.55, 1.50, nz), WARM, 1.05, 7.5, {"gi": 1.5, "fog": 0.7, "name": "Niche%d" % roundi(nz)}), WATER, FAR_BIT)
	z.k = keep
	for q4: Array in [[v2(-18, -30), v2(-18, 30), v2(1, 0)], [v2(18, -30), v2(18, 30), v2(-1, 0)], [v2(-18, 30), v2(18, 30), v2(0, -1)], [v2(-18, -30), v2(-11.5, -30), v2(0, 1)], [v2(-10.0, -30), v2(18, -30), v2(0, 1)]]:
		var a: Vector2 = q4[0]
		var b: Vector2 = q4[1]
		var n: Vector2 = q4[2]
		w.quad("wetr", Vector3(a.x, WATER - 0.3, a.y), Vector3(b.x, WATER - 0.3, b.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.0, a.y), Vector3(n.x, 0, n.y))
	z.k.flat("wa.still", PackedVector2Array([v2(-18, -30), v2(18, -30), v2(18, 26.4), v2(STEPS, 26.4), v2(STEPS, 28.0), v2(-STEPS, 28.0), v2(-STEPS, 26.4), v2(-18, 26.4)]), WATER)
	z.sh.flat("shade", Cd.rect2(-19, -31, 19, 31), 4.75, true)
	z.bounce(Vector3(0, 1.9, 0), Vector3(36.6, 5.7, 60.6), {"sub": 2, "interior": true, "energy": 0.8, "prop": 0.6})
	z.probe(Vector3(0, 1.6, 0), Vector3(36, 6.0, 60), {"interior": true, "off": Vector3(0, 0.6, 12), "ambc": Color(0.02, 0.03, 0.04), "ambe": 0.2})


static func _pin(w: Cd, at: Vector2) -> void:
	if not w.has_part("seapin"):
		var p := w.piece("seapin")
		p.lathe("brz", PackedVector2Array([v2(0.07, 0.0), v2(0.075, 0.03), v2(0.03, 0.07), v2(0.021, 0.12), v2(0.021, 0.88), v2(0.045, 0.90), v2(0.05, 0.94), v2(0.03, 0.99), v2(0.0, 1.03)]), 12)
	w.put("seapin", Transform3D(Basis.IDENTITY, Vector3(at.x, 0.0, at.y)))


# ------------------------------------------------------------------ the river comes down
static func _fall(z: Node3D, w: Cd) -> void:
	var k: Cd = z.k
	w.push(Transform3D(Basis.IDENTITY, Vector3(FALL.x, 0, FALL.y)))
	w.lathe("cu.cm", PackedVector2Array([v2(1.34, 4.30), v2(1.18, 4.34), v2(1.18, 4.62)]), 40, 0.0, TAU, true)
	w.lathe("haz", PackedVector2Array([v2(1.2, 4.60), v2(1.2, 6.9)]), 40, 0.0, TAU, true)
	# the water: a rope of it that opens as it falls, two torn veils round it
	for q: Array in [["wa.fall", 0.26, 0.40, 0.0], ["wa.foam", 0.32, 0.56, 1.3], ["wa.fall", 0.20, 0.30, 2.6]]:
		var rows: Array = []
		for j in 13:
			var t := j / 12.0
			var row := PackedVector3Array()
			for i in 25:
				var a := TAU * i / 24.0
				var r := lerpf(q[1], q[2], pow(t, 0.7)) * (1.0 + 0.16 * sin(a * 3.0 + t * 5.0 + float(q[3])) + 0.07 * sin(a * 7.0 - t * 9.0))
				row.append(Vector3(cos(a) * r, lerpf(6.8, WATER - 0.05, t), sin(a) * r))
			rows.append(row)
		w.sheet(q[0], rows, true, -1.0)
	w.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(FALL.x, WATER + 0.012, FALL.y)))
	k.flat("wa.foam", Cd.fluted(0.86, 11, 0.16, 0.0, 4, true), 0.0)
	k.pop()
	# day comes down with it, and in the evening a little of the court's lamps
	var s: SpotLight3D = z.spot(Vector3(FALL.x, 6.7, FALL.y), Vector3(FALL.x, -1.0, FALL.y + 0.001), COLD, 60.0, 11.0, 17.0, {"role": "day", "shadow": false, "att": 0.8, "fog": 5.0, "gi": 2.0, "spec": 0.4})
	z.lamp_under(s, WATER, FAR_BIT)
	var o: OmniLight3D = z.omni(Vector3(FALL.x, 0.7, FALL.y), COLD, 3.0, 20.0, {"role": "day", "gi": 1.6, "fog": 0.7, "spec": 0.2})
	z.lamp_under(o, WATER, FAR_BIT)
	var g: OmniLight3D = z.omni(Vector3(FALL.x, 5.0, FALL.y), WARM, 0.5, 7.0, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 1.0})
	z.lamp_under(g, WATER, FAR_BIT)
	z.dust(Vector3(FALL.x, -0.3, FALL.y), Vector3(4.4, 1.6, 4.4), 90, Color(0.75, 0.86, 1.0), 0.05)
	z.thing({"id": "sea.fall", "p": Vector3(FALL.x, 0.4, FALL.y), "kind": "look", "reach": 12.0})


# ------------------------------------------------------------------ the boat
const MOOR := Vector3(0.0, WATER, 25.35)
static func _boat(z: Node3D) -> void:
	var p := Cd.new()
	# her hull: ribs from stern to prow (along -x), black without and red within
	var rows: Array = []
	var inner: Array = []
	var n := 22
	for j in n + 1:
		var t := float(j) / n
		var x := lerpf(2.35, -2.35, t)
		var wide := 0.56 * pow(sin(PI * clampf(lerpf(0.13, 0.97, t), 0.0, 1.0)), 0.55)
		var lift := 0.62 * pow(maxf(0.0, t - 0.70) / 0.30, 2.0) + 0.24 * pow(maxf(0.0, 0.22 - t) / 0.22, 2.0)
		var row := PackedVector3Array()
		var row2 := PackedVector3Array()
		for i in 13:
			var a := PI * i / 12.0
			var c := cos(a)
			var s := sin(a)
			row.append(Vector3(x, 0.30 + lift - (0.50 * (1.0 - 0.55 * pow(maxf(0.0, t - 0.72) / 0.28, 1.5))) * pow(s, 0.65), -signf(c) * pow(absf(c), 0.72) * wide))
			row2.append(Vector3(x, 0.30 + lift - (0.44 * (1.0 - 0.55 * pow(maxf(0.0, t - 0.72) / 0.28, 1.5))) * pow(s, 0.65), -signf(c) * pow(absf(c), 0.72) * maxf(0.004, wide - 0.035)))
		rows.append(row)
		inner.append(row2)
	p.sheet("lq.bk", rows, false, 1.0)
	p.sheet("lq.cr", inner, false, -1.0)
	for e in 2:      # the gunwales, gilt
		var gun := PackedVector3Array()
		for row: PackedVector3Array in rows:
			gun.append(row[0 if e == 0 else 12] + Vector3(0, 0.008, 0))
		p.tube("gilt.2", gun, 0.021, 8, true)
	var pr: Vector3 = (rows[n] as PackedVector3Array)[0]
	# the prow goes up and over and holds the lamp
	p.tube("lq.bk", PackedVector3Array([pr + Vector3(0.30, -0.16, 0.0), pr + Vector3(0.0, 0.06, 0), pr + Vector3(-0.16, 0.42, 0), pr + Vector3(-0.17, 0.86, 0), pr + Vector3(0.0, 1.16, 0), pr + Vector3(0.24, 1.20, 0), pr + Vector3(0.36, 1.06, 0)]), [0.10, 0.075, 0.052, 0.042, 0.034, 0.026, 0.018], 12, true)
	p.ball("gilt", pr + Vector3(0.36, 1.04, 0), 0.035, 12)
	for x: float in [1.45, 0.35, -0.95]:      # thwarts
		p.bx("maho", x - 0.13, 0.13, -0.50, x + 0.13, 0.165, 0.50, 0.006)
	p.bx("maho", -1.5, -0.115, -0.33, 1.9, -0.09, 0.33, 0.0, "b")
	p.put_flat(Parts.cushion(p, "vt.nv", 0.52, 0.52, 0.14, "vt.go"), Transform3D(Basis(Vector3.UP, 0.12), Vector3(1.45, 0.165, 0)), p)
	# the line she sounds with: a reel of knotted cord, a red rag at every fathom, a lead
	p.tube("wood", PackedVector3Array([Vector3(0.35, 0.33, -0.30), Vector3(0.35, 0.33, 0.30)]), 0.03, 10, true)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.35, 0.33, s * 0.22)))
		p.lathe("maho", PackedVector2Array([v2(0.0, -0.012), v2(0.17, -0.012), v2(0.17, 0.012), v2(0.0, 0.012)]), 20)
		p.pop()
		p.bx("maho", 0.31, 0.16, s * 0.26 - 0.015, 0.39, 0.35, s * 0.26 + 0.015, 0.0, "b")
	for j in 9:
		var zz := -0.17 + 0.042 * j
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.35, 0.33, zz)))
		p.lathe("mu.cm", PackedVector2Array([v2(0.10, -0.022), v2(0.125, 0.0), v2(0.10, 0.022)]), 18)
		p.pop()
	for j in 12:      # a rag at every fathom: eleven have faded
		var a := 0.5 + j * 2.399
		var o := Vector3(0.35 + cos(a) * 0.126, 0.33 + sin(a) * 0.126, -0.165 + 0.030 * j)
		var w := Vector3(-sin(a), cos(a), 0.0) * 0.011
		var h := Vector3(cos(a), sin(a), 0.0) * 0.030 + Vector3(0, -0.022, 0.006 * sin(j * 2.0))
		p.sheet("vt.cr" if j == 7 else ["mu.#8a5a52", "mu.#7d564c", "mu.#93675c"][j % 3], [PackedVector3Array([o - w, o + w]), PackedVector3Array([o - w * 1.2 + h * 0.6 + w * 0.3, o + w * 1.1 + h * 0.6]), PackedVector3Array([o - w * 1.5 + h, o + w * 1.3 + h * 1.15])], false, 1.0, true)
	p.tube("mu.cm", PackedVector3Array([Vector3(0.24, 0.29, 0.15), Vector3(0.16, 0.02, 0.17), Vector3(0.02, -0.080, 0.19), Vector3(-0.22, -0.084, 0.17), Vector3(-0.40, -0.02, 0.15), Vector3(-0.45, 0.12, 0.14)]), 0.0045, 5)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.45, -0.09, 0.14)))
	p.lathe("iron", PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.05, 0.12), v2(0.02, 0.20), v2(0.0, 0.21)]), 14)
	p.pop()
	p.tube("wood", PackedVector3Array([Vector3(2.2, 0.36, 0.30), Vector3(-1.7, 0.56, 0.24)]), 0.021, 8, true)
	var lamp := Parts.star_lamp(p, 0.17, 0.20)
	p.put_flat(lamp, Transform3D(Basis.IDENTITY, pr + Vector3(0.36, 1.03, 0)), p)
	for q: String in p.bufs:
		z.wants.append(q)
	p.parts.clear()
	p.puts.clear()
	var b: Node3D = z.mover("Boat", p, Transform3D(Basis.IDENTITY, MOOR))
	z.hears("lap", MOOR + Vector3(0.7, 0.0, 0.4), 43.0)
	z.set_meta("boat", b)
	z.set_meta("boat_kit", p)
	var at := pr + Vector3(0.36, 0.66, 0)
	var l: OmniLight3D = z.omni(MOOR + at, WARM, 3.8, 26.0, {"att": 1.25, "shadow": true, "cube": true, "size": 0.05, "gi": 1.4, "fog": 1.6, "name": "BoatLamp", "live": false})
	var u: Light3D = z.lamp_under(l, WATER, FAR_BIT)
	z.ticks.append(func(_dt: float) -> void:
		if not is_instance_valid(b):
			return
		var t := Time.get_ticks_msec() * 0.001
		var home: Transform3D = b.get_meta("home", Transform3D(Basis.IDENTITY, MOOR))
		b.transform = home * Transform3D(Basis(Vector3.RIGHT, 0.018 * sin(t * 0.9)) * Basis(Vector3.BACK, 0.010 * sin(t * 0.63 + 1.0)), Vector3(0, 0.012 * sin(t * 0.8), 0))
		l.position = b.transform * at
		u.position = Vector3(l.position.x, 2.0 * WATER - l.position.y, l.position.z)
		var f := 1.0 + 0.05 * sin(t * 7.3) * sin(t * 2.9) + 0.03 * sin(t * 17.0)
		l.light_energy = 3.8 * f
		u.light_energy = 3.8 * f)
	z.thing({"id": "sea.boat", "p": MOOR + Vector3(0.9, 0.4, 0), "kind": "use", "reach": 2.6})
	z.thing({"id": "sea.line", "p": MOOR + Vector3(0.35, 0.4, 0), "kind": "look", "reach": 2.8})
	z.k.sol_box(-2.4, WATER - 0.2, 24.7, 2.4, 0.1, 26.0)
	z.k.sol_box(-STEPS, -1.0, 26.30, STEPS, 0.6, 26.42)


# ------------------------------------------------------------------ the lamps afloat
## Whoever has lost someone to the river sets a lamp on the water at the landing. They go up the middle aisle, round the fall, and out over the sill,
## some twenty minutes in all; no one has ever seen one founder (cd_lore.gd `sea.lamps`)
const WAY := [Vector2(0.9, 24.4), Vector2(0.4, 21.0), Vector2(0.0, 12.0), Vector2(0.3, 3.0), Vector2(-0.2, -6.0), Vector2(-1.2, -13.0), Vector2(-5.6, -15.4), Vector2(-9.0, -21.0), Vector2(-10.8, -26.5), Vector2(-10.75, -30.3)]
static func _afloat(z: Node3D) -> void:
	var line := Curve3D.new()
	for j in WAY.size():
		var a: Vector2 = WAY[maxi(j - 1, 0)]
		var b: Vector2 = WAY[mini(j + 1, WAY.size() - 1)]
		var t := (b - a) / 6.0
		line.add_point(Vector3(WAY[j].x, WATER, WAY[j].y), Vector3(-t.x, 0, -t.y), Vector3(t.x, 0, t.y))
	var L := line.get_baked_length()
	var n := 13
	var all: Array = []
	for j in n:
		var p := Cd.new()
		var hue: String = ["lq.cr", "lq.go", "lq.gr", "lq.tq", "lq.vi"][j % 5]
		p.loft(hue, [[Cd.fluted(0.05, 8, 0.12, 0.0, 4, true), -0.02], [Cd.fluted(0.12, 8, 0.16, 0.0, 4, true), 0.0], [Cd.fluted(0.165, 8, 0.24, 0.0, 4, true), 0.05]])
		p.lathe("gilt", PackedVector2Array([v2(0.0, 0.012), v2(0.10, 0.014), v2(0.13, 0.036)]), 16)
		p.lathe("brass", PackedVector2Array([v2(0.045, 0.012), v2(0.05, 0.05), v2(0.03, 0.055), v2(0.0, 0.05)]), 14)
		p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.055), v2(0.011, 0.066), v2(0.0125, 0.082), v2(0.006, 0.106), v2(0.0, 0.122)]), 10)
		for q: String in p.bufs:
			if not z.wants.has(q):
				z.wants.append(q)
		var b: Node3D = z.mover("Afloat%d" % j, p, Transform3D(Basis.IDENTITY, Vector3(0, WATER, 0)), false)
		var l: OmniLight3D = z.omni(Vector3(0, WATER + 0.25, 0), WARM, 0.62, 6.5, {"nogi": true, "fog": 0.9, "att": 1.3, "spec": 0.7, "name": "Afloat%dLamp" % j})
		all.append([b, l, z.lamp_under(l, WATER, FAR_BIT), p])
	z.set_meta("afloat", all)
	z.ticks.append(func(_dt: float) -> void:
		var t := Time.get_ticks_msec() * 0.001
		for j in n:
			var q: Array = all[j]
			if not is_instance_valid(q[0]):
				continue
			var d := fposmod(L * j / n + t * 0.05 + 0.8 * sin(j * 2.4), L)
			var at := line.sample_baked(d)
			at.x += 0.16 * sin(t * 0.11 + j * 1.7)
			(q[0] as Node3D).transform = Transform3D(Basis(Vector3.UP, t * 0.05 + j), at + Vector3(0, 0.004 * sin(t * 1.3 + j), 0))
			var f := (0.62 + 0.10 * sin(t * 5.1 + j * 3.0) * sin(t * 2.3 + j)) * smoothstep(0.0, 1.2, minf(d, L - d))
			(q[1] as Light3D).position = at + Vector3(0, 0.24, 0)
			(q[2] as Light3D).position = at - Vector3(0, 0.24, 0)
			(q[1] as Light3D).light_energy = f
			(q[2] as Light3D).light_energy = f)
	z.thing({"id": "sea.lamps", "p": Vector3(1.8, 0.1, 27.0), "kind": "use", "reach": 2.2})


# ------------------------------------------------------------------ the Keeper's corner
static func _keeper(z: Node3D, w: Cd) -> void:
	# the Staff: a post of white marble standing in the water by the landing, a band of enamel for every span, counted downward
	var at := Vector3(2.1, 0, 25.9)
	w.push(Transform3D(Basis.IDENTITY, at))
	w.prism("cal", Cd.ring(8, 0.16, Vector2.ZERO, PI / 8), WATER - 0.2, 2.10)
	for j in 11:      # (one enamel, darker the farther down)
		var y := WATER + 0.05 + 0.27 * j
		var blue: Array = ["0a1430", "0d1b3e", "10244e", "14305e", "193d6e", "1f4c7e", "285e8c", "357299", "4888a4", "639eae", "86b6ba"]
		w.prism("gz.#" + str(blue[j]), Cd.ring(8, 0.167, Vector2.ZERO, PI / 8), y + 0.008, y + 0.052, {"bot": true, "top": true})
		for e: float in [0.0, 0.052]:
			w.prism("gilt", Cd.ring(8, 0.170, Vector2.ZERO, PI / 8), y + e, y + e + 0.008, {"bot": true, "top": true})
	w.lathe("gilt", PackedVector2Array([v2(0.17, 2.08), v2(0.19, 2.12), v2(0.10, 2.18), v2(0.06, 2.24), v2(0.10, 2.32), v2(0.02, 2.42), v2(0.0, 2.52)]), 20)
	w.pop()
	z.thing({"id": "sea.staff", "p": at + Vector3(0, 1.2, 0), "kind": "look"})
	z.thing({"id": "sea.queen", "p": Vector3(-9.0, -0.7, 24.5), "kind": "look", "reach": 4.5})
	z.thing({"id": "sea.columns", "p": Vector3(-15.0, 1.2, 12.0), "kind": "look"})
	# someone always leaves lamps before the one who stands on her head
	w.put(Parts.butter_lamps(w, 1.1, 7, 2), Transform3D(Basis(Vector3.UP, PI), Vector3(-10.9, 0.0, 27.0)))
	var lb: OmniLight3D = z.omni(Vector3(-9.7, 0.55, 26.45), WARM, 1.6, 7.5, {"gi": 1.0, "fog": 0.8, "name": "Offered"})
	z.lamp_under(lb, WATER, FAR_BIT)
	# her desk in the corner by the adit, out of the wind
	z.prop("xanadu_works_scribe_desk", Vector3(-12.6, 0, 29.25), PI)
	z.prop("jn_high_stool", Vector3(-12.6, 0, 28.35), 0.3)
	z.prop("xanadu_common_wall_shelves", Vector3(-10.4, 0, 29.72), PI)
	z.prop("xanadu_common_tea_copper", Vector3(-8.5, 0, 29.35), PI)
	z.prop("xanadu_common_scroll_rack", Vector3(-6.7, 0, 29.6), PI)
	z.prop("xanadu_common_bench", Vector3(5.2, 0, 29.5), PI)
	w.put(Parts.horn_lamp(w, 1.5, 1.7), Transform3D(Basis.IDENTITY, Vector3(-12.0, 4.0, 28.6)))
	z.lamp_under(z.omni(Vector3(-12.0, 1.95, 28.6), WARM, 1.1, 7.5, {"gi": 1.4, "fog": 0.7, "name": "Desk"}), WATER, FAR_BIT)
	z.thing({"id": "sea.book", "p": Vector3(-12.6, 0.9, 29.2), "kind": "read"})
	# coils of rope, a spare pole, jars along the wall
	for j in 5:
		w.put(Parts.jar(w, 0.62 + 0.10 * (j % 3), ["gz.tq", "terr", "gz.nv"][j % 3], "terr"), Transform3D(Basis(Vector3.UP, j * 1.3), Vector3(8.2 + 0.62 * j, 0, 29.55 - 0.10 * (j % 2))))
	for q: Array in [[7.4, 28.9, "vt.cr"], [-4.6, 29.4, "mu.cm"]]:
		for t in 4:
			var pts := PackedVector3Array()
			for i in 25:
				var a := TAU * i / 24.0
				pts.append(Vector3(q[0] + cos(a) * (0.27 - 0.012 * t), 0.024 + 0.044 * t, q[1] + sin(a) * (0.27 - 0.012 * t)))
			w.tube(q[2], pts, 0.024, 8)


# ------------------------------------------------------------------ where it runs out
static func _mouth(z: Node3D) -> void:
	var k: Cd = z.k
	var y := -2.0
	var wy := -2.25
	var z0 := -65.0
	var z1 := -31.2
	var c0 := -11.2
	var c1 := -10.0
	k.flat("wetr", Cd.rect2(-15, z0, c0, z1), y)
	k.flat("wetr", Cd.rect2(c1, z0, -8, z1), y)
	k.sol_floor(Cd.rect2(-15, z0, c0, z1), y)
	k.sol_floor(Cd.rect2(c1, z0, -8, z1), y)
	k.sol_box(c0 - 0.02, y - 1.0, z0, c1 + 0.02, y - 0.7, z1)
	for q: Array in [[c0, 1.0], [c1, -1.0]]:
		k.quad("wetr", Vector3(q[0], y - 0.7, z0), Vector3(q[0], y - 0.7, z1), Vector3(q[0], y, z1), Vector3(q[0], y, z0), Vector3(q[1], 0, 0))
		var x: float = q[0]
		k.bx("cu.cm", x - 0.16 if q[1] > 0.0 else x - 0.02, y - 0.05, z0, x + 0.02 if q[1] > 0.0 else x + 0.16, y + 0.10, z1, 0.02, "b")
	k.flat("wa.run", Cd.rect2(c0, z0, c1, z1 - 0.5), wy)
	# over the sill, down beside the stair
	var rows: Array = []
	for j in 9:
		var t := j / 8.0
		var a := t * PI * 0.5
		rows.append(PackedVector3Array([Vector3(-11.45, WATER - 0.02 - 1.25 * (1.0 - cos(a)), -30.1 - 1.6 * sin(a)), Vector3(-10.05, WATER - 0.02 - 1.25 * (1.0 - cos(a)), -30.1 - 1.6 * sin(a))]))
	k.sheet("wa.fall", rows, false, -1.0, true)
	k.flat("wa.foam", Cd.rect2(c0, -33.4, c1, -31.3), wy + 0.012)
	k.bx("cu.cm", -11.55, WATER - 0.5, -31.2, -10.0, WATER - 0.06, -30.0, 0.0, "b")
	# the stair
	var n := 12
	for j in n:
		var yy := -2.0 / n * (j + 1)
		var zz := z1 - 5.0 / n * j
		k.bx("wetr", -13.0, y - 0.05, zz - 5.0 / n, -11.5, yy, zz, 0.0, "b")
	k.sol_hull(PackedVector3Array([Vector3(-13.0, 0, z1 + 0.02), Vector3(-11.5, 0, z1 + 0.02), Vector3(-13.0, y, z1 - 5.0), Vector3(-11.5, y, z1 - 5.0), Vector3(-13.0, y - 0.3, z1 + 0.02), Vector3(-11.5, y - 0.3, z1 + 0.02), Vector3(-13.0, y - 0.3, z1 - 5.0), Vector3(-11.5, y - 0.3, z1 - 5.0)]))
	k.flat("wetr", Cd.rect2(-13.0, z1, -11.5, -30.0), 0.0)
	k.sol_box(-13.0, -0.6, z1 - 0.05, -11.5, 0.0, -29.9)
	for x: float in [-13.0, -11.5]:
		k.tube("vt.cr", PackedVector3Array([Vector3(x, 0.94, z1 + 0.6), Vector3(x, 0.94, z1), Vector3(x, y + 0.94, z1 - 5.0), Vector3(x, y + 0.94, z1 - 5.6)]), 0.019, 8)
		for j in 5:
			k.put("seapin", Transform3D(Basis.IDENTITY, Vector3(x, y * j / 4.0, z1 - 5.0 * j / 4.0))) if k.has_part("seapin") else _pin3(k, Vector3(x, y * j / 4.0, z1 - 5.0 * j / 4.0))
	k.sol_box(-13.04, y, z1 - 5.0, -12.96, 1.0, z1)
	k.sol_box(-11.54, y, z1 - 5.0, -11.46, 1.0, -29.9)
	k.sol_box(-11.72, y, z0, -11.66 + 0.5, y + 1.0, z1 - 5.2)
	k.sol_box(c1, y, z0, c1 + 0.1, y + 1.0, z1)
	# its vault, and the wall it begins in
	var sp := -0.12
	k.push(Transform3D(Basis.IDENTITY, Vector3(-11.5, 0, 0)))
	k.barrel("haz", "persian", 3.5, sp, z0, z1, {"n": 10})
	for j in 6:
		var l := Cd._vault_line("persian", 3.44, sp, 10)
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		var zz := z0 + 0.4 + 6.7 * j
		for q in l:
			pts.append(Vector3(q.x, q.y, zz))
			nr.append(Vector3(-q.x, -(q.y - sp) - 0.8, 0).normalized())
		k.strap("cu.cm", pts, nr, 0.62, 0.16)
	for s: float in [-1.0, 1.0]:
		k.quad("haz", Vector3(s * 3.5, y, z0), Vector3(s * 3.5, y, z1), Vector3(s * 3.5, sp, z1), Vector3(s * 3.5, sp, z0), Vector3(-s, 0, 0))
		k.sol_box(s * 3.5, y, z0, s * 4.0, y + 5.2, z1)
	var gate := Cd.outline("persian", 3.0, 2.9, 10)
	k.throat("cu.cm", gate, z1 - 0.02, -30.5)
	gate[0] = v2(-1.5, y)
	gate[-1] = v2(1.5, y)
	for s: float in [-1.0, 1.0]:      # (under the sill: the sides of the river's own way)
		k.quad("wetr", Vector3(s * 1.5, y, z1), Vector3(s * 1.5, y, -30.0), Vector3(s * 1.5, 0.0, -30.0), Vector3(s * 1.5, 0.0, z1), Vector3(-s, 0, 0))
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, z1 + 0.02)))
	k.skin("haz", -3.5, 3.5, y, 3.4, [gate], 0.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * 1.5, s * 3.5), y, z1, maxf(s * 1.5, s * 3.5), 3.4, z1 + 0.3)
	k.pop()
	# the end of it: a rail of bronze, and nothing beyond
	k.parapet("cu.cm", "ja.c", PackedVector3Array([Vector3(-15.0, y, z0 + 0.35), Vector3(-11.6, y, z0 + 0.35)]), 1.05, {"gold": "brz"})
	k.parapet("cu.cm", "ja.c", PackedVector3Array([Vector3(-9.7, y, z0 + 0.35), Vector3(-8.0, y, z0 + 0.35)]), 1.05, {"gold": "brz"})
	for j in 7:
		k.tube("brz", PackedVector3Array([Vector3(c0 + 0.1 + j * 0.167, y - 0.7, z0 + 0.35), Vector3(c0 + 0.1 + j * 0.167, y + 1.0, z0 + 0.35)]), 0.018, 8)
	k.bx("brz", c0 - 0.3, y + 0.96, z0 + 0.31, c1 + 0.3, y + 1.03, z0 + 0.39, 0.0)
	k.sol_box(-15, y, z0 + 0.2, -8, y + 1.1, z0 + 0.45)
	z.prop("xanadu_common_stool", Vector3(-13.8, y, z0 + 1.6), 0.6)
	z.thing({"id": "sea.outfall", "p": Vector3(-12.6, y + 1.1, z0 + 0.5), "kind": "look"})
	z.area(Vector3(-11.5, y + 2.0, z0 + 0.4), Vector3(0, -0.12, 1), 6.4, 3.8, COLD, 1.4, 34.0, {"role": "day", "gi": 1.4, "fog": 0.5, "spec": 0.7})
	var day: SpotLight3D = z.spot(Vector3(-11.9, 0.9, -34.0), Vector3(-12.2, 0.3, 0.0), COLD, 4.2, 36.0, 15.0, {"role": "day", "shadow": true, "att": 0.7, "size": 1.2, "fog": 0.6, "gi": 0.6, "spec": 0.8, "name": "Slot"})
	z.lamp_under(day, WATER, FAR_BIT)
	# the grille it shuts with is up in the vault; its shutters keep the sun off what has no window
	z.sh.flat("shade", Cd.rect2(-16, z0 + 0.2, -7, z1), 3.7, true)
	z.sh.quad("shade", Vector3(-15.4, y - 0.5, z0), Vector3(-15.4, y - 0.5, z1), Vector3(-15.4, 2.8, z1), Vector3(-15.4, 2.8, z0), Vector3.RIGHT)
	z.sh.quad("shade", Vector3(-7.6, y - 0.5, z0), Vector3(-7.6, y - 0.5, z1), Vector3(-7.6, 2.8, z1), Vector3(-7.6, 2.8, z0), Vector3.RIGHT)


static func _pin3(k: Cd, at: Vector3) -> void:
	_pin(k, Vector2(at.x, at.z))
	(k.puts["seapin"] as Array)[-1] = Transform3D(Basis.IDENTITY, at)


# ------------------------------------------------------------------ the way down to it
static func _adit(z: Node3D, w: Cd) -> void:
	var k: Cd = z.k
	var x0 := -59.6
	var x1 := -19.0
	var c := 28.4
	k.flat("wetr", Cd.rect2(x0, c - 1.5, x1, c + 1.5), 0.0)
	k.sol_floor(Cd.rect2(x0 - 2.0, c - 1.5, x1 + 1.2, c + 1.5), 0.0)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, c)))      # (its z runs along the world's x)
	k.barrel("haz", "round", 1.5, 1.5, x0, x1, {"n": 8})
	for s: float in [-1.0, 1.0]:
		k.quad("rock", Vector3(s * 1.5, 0, x0), Vector3(s * 1.5, 0, x1), Vector3(s * 1.5, 1.42, x1), Vector3(s * 1.5, 1.42, x0), Vector3(-s, 0, 0))
		k.bx("cu.cm", minf(s * 1.5, s * 1.44), 1.42, x0, maxf(s * 1.5, s * 1.44), 1.52, x1, 0.012, "ns" + ("e" if s > 0.0 else "w"))
		k.sol_box(s * 1.5, 0.0, x0, s * 2.0, 3.0, x1)
	for j in 7:
		var l := Cd._vault_line("round", 1.46, 1.5, 8)
		var pts := PackedVector3Array()
		var nr := PackedVector3Array()
		for q in l:
			pts.append(Vector3(q.x, q.y, x0 + 3.0 + 5.8 * j))
			nr.append(Vector3(-q.x, 1.5 - q.y, 0).normalized())
		k.strap("red", pts, nr, 0.40, 0.10)
	k.pop()
	# the thread begins here, at the height of a hand
	var rope := PackedVector3Array()
	for j in 15:
		for t in 4:
			var u := (j + t / 4.0) / 15.0
			rope.append(Vector3(lerpf(x0 + 0.2, x1 - 0.1, u), 0.98 - 0.30 * (t / 4.0) * (1.0 - t / 4.0), c + 1.40))
	k.tube("vt.cr", rope, 0.019, 8)
	for j in 16:
		var x := lerpf(x0 + 0.2, x1 - 0.1, j / 15.0)
		k.tube("brz", PackedVector3Array([Vector3(x, 0.98, c + 1.5), Vector3(x, 0.98, c + 1.38)]), 0.016, 8, true)
	for j in 3:      # three lamps on brackets, far apart
		var x := x0 + 5.0 + 13.4 * j
		k.bx("cu.cm", x - 0.16, 1.18, c - 1.50, x + 0.16, 1.26, c - 1.26, 0.012)
		k.put(Parts.stand_lamp(k, 0.34, "g.oil", "brz"), Transform3D(Basis.IDENTITY, Vector3(x, 1.26, c - 1.38)))
		z.omni(Vector3(x, 1.70, c - 1.16), WARM, 0.9, 7.0, {"gi": 1.2, "fog": 0.8})
	for q: Array in [[-60.98, x0, 1.2, 2.2], [x1, -18.45, 1.6, 2.4]]:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, c)))
		k.throat("cu.cm", Cd.outline("persian", q[2], q[3], 8), q[0], q[1])
		k.pop()
		k.flat("wetr", Cd.rect2(q[0], c - float(q[2]) * 0.5, q[1], c + float(q[2]) * 0.5), 0.0)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-60.94, 0, c)))      # (the shaft's door is a hand narrower than the way to it)
	k.skin("cu.cm", -0.62, 0.62, 0.0, 2.24, [Cd.outline("persian", 0.98, 2.2, 8)], 0.0)
	k.pop()
	for q: Array in [[x0 + 0.01, 1.0], [x1 - 0.01, -1.0]]:      # its two end walls, flush inside the barrel vault with no 2 cm slit
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * float(q[1])), Vector3(q[0], 0, c)))
		k.skin("haz", -1.54, 1.54, 0.0, 3.04, [Cd.outline("persian", 1.2 if q[1] > 0.0 else 1.6, 2.2 if q[1] > 0.0 else 2.4, 8)], 0.0)
		k.pop()
	z.bounce(Vector3((x0 + x1) * 0.5, 1.4, c), Vector3(x1 - x0 + 0.2, 3.4, 3.3), {"sub": 1, "interior": true, "energy": 0.9, "prop": 0.7})
	# the shaft and its stair
	var s := v2(-63.5, c)
	z.set_meta("shaft", [s, 7.0])
	shaft(w, s, 7.0, "")
	k.flat("wa.well", Cd.ring(40, 1.19, s), WATER, true)
	for q: Array in SHAFT_LAMPS:
		z.lamp_under(z.omni(Vector3(s.x + cos(q[0]) * 2.36, float(q[1]) + 0.45, s.y + sin(q[0]) * 2.36), WARM, 0.9, 6.0, {"gi": 1.0, "name": "Shaft%d" % roundi(float(q[1]) * 10.0)}), WATER, FAR_BIT)
	# what comes down of the day: through the eye in the Keeper's roof, and past the edge of her floor
	z.lamp_under(z.area(Vector3(s.x, 6.55, s.y), Vector3.DOWN, 1.8, 1.8, COLD.lerp(Color.WHITE, 0.6), 3.0, 10.5, {"role": "day", "shadow": true, "gi": 1.0, "fog": 0.9, "spec": 0.0, "name": "ShaftDay"}), WATER, FAR_BIT)
	z.lamp_under(z.omni(Vector3(s.x + cos(-1.6) * 1.7, 6.35, s.y + sin(-1.6) * 1.7), COLD.lerp(Color.WHITE, 0.7), 1.5, 4.2, {"role": "day", "gi": 0.5, "fog": 0.0, "spec": 0.0, "name": "ShaftRim"}), WATER, FAR_BIT)
	z.probe(Vector3(s.x, 3.0, s.y), Vector3(5.4, 8.4, 5.4), {"interior": true, "ambc": Color(0.5, 0.6, 0.62), "ambe": 0.05, "off": Vector3(0, -2.2, 0)})


## a round shaft in the rock, `top` high. The stair goes up along its wall, every step with one end in the rock; the middle is left open from top to bottom, and at the bottom of it, a man's
## height under the floor, is the sea. The last metre of the wall is limed, and one sees it as a bright bow in the black water. (The Keeper's house is over it: cd_court_keeper.gd draws the shaft
## too, for whoever looks down while the sea is not drawn.) `water`: its stuff, "" = none
const SHAFT_R := 2.6                     # the rock
const SHAFT_EYE := 1.42                  # the inner ends of its steps
const SHAFT_FROM := -0.30                # the first step, just beside the door
const SHAFT_TURN := -TAU / 28.0
const SHAFT_STEPS := 42
const SHAFT_LAMPS := [[PI * 0.52, 1.45], [-1.05, 2.35], [PI * 1.12, 3.55]]      # (the angle, the height)
static func shaft(k: Cd, s: Vector2, top: float, water: String) -> void:
	var seg := 16
	for j in seg:
		var a0 := TAU * j / seg - PI / seg
		var a1 := a0 + TAU / seg
		var p0 := v2(cos(a0), sin(a0)) * SHAFT_R + s
		var p1 := v2(cos(a1), sin(a1)) * SHAFT_R + s
		var L := k.on_wall(p0, p1, s, 0.0)
		var holes: Array = []
		if j == 0:
			holes.append(Cd.moved(Cd.outline("persian", 0.98, 2.2, 8), v2(L * 0.5, 0)))
		k.skin("tuffa", 0.0, L, 0.0, top - 0.95, holes, 0.0)
		k.skin("lime.w", 0.0, L, top - 0.95, top, [], 0.0)
		k.bx("lime.w", -0.01, top - 1.0, 0.0, L + 0.01, top - 0.94, 0.03, 0.0, "nwe")
		k.walls_solid(L, 0.0, top, [] if j > 0 else [{"s": L * 0.5, "w": 0.98, "h": 2.2, "head": "persian"}], 0.3)
		k.pop()
	# the floor round the well, its kerb, and the black water
	var all := Cd.ring(seg, SHAFT_R / cos(PI / seg), s, -PI / seg)
	for q: PackedVector2Array in Rooms.cut(all, [Cd.ring(32, 1.20, s)]):
		k.flat("wetr", q, 0.0)
	k.sol_floor(Cd.ring(seg, 3.0, s), 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(s.x, 0, s.y)))
	k.lathe("old.d", PackedVector2Array([v2(1.38, 0.0), v2(1.37, 0.40), v2(1.33, 0.44), v2(1.20, 0.44), v2(1.17, 0.40), v2(1.17, WATER - 0.02)]), 40)
	k.sol_cyl(Vector3.ZERO, 1.38, 0.95)
	k.pop()
	if water != "":
		k.flat(water, Cd.ring(40, 1.19, s), WATER, true)
	# the stair
	var rise := top / SHAFT_STEPS
	k.helix("wetr", s, SHAFT_EYE, SHAFT_R + 0.06, 0.0, SHAFT_FROM, SHAFT_TURN, rise, SHAFT_STEPS, {"thick": 0.17, "per": 3})
	k.helix_guard(s, SHAFT_EYE + 0.04, 1.0, 0.0, SHAFT_FROM, SHAFT_TURN, rise, 0, SHAFT_STEPS, 1)
	k.helix_rail("iron", s, SHAFT_EYE + 0.04, 0.0, SHAFT_FROM, SHAFT_TURN, rise, 0, SHAFT_STEPS - 1, 0.92, 2, 0.017)
	# lamps where the stair does not pass over them: beside the door, and twice on the way
	for q: Array in SHAFT_LAMPS:
		k.push(Cd.facing_in(q[0], q[1], SHAFT_R, s))
		k.bx("cu.cm", -0.16, -0.08, 0.0, 0.16, 0.0, 0.30, 0.01)
		k.put(Parts.stand_lamp(k, 0.34, "g.oil", "brz"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.17)))
		k.pop()


# ------------------------------------------------------------------ the caverns
const CAVE := [[18.6, 22.0, 1.75, 3.5], [22.0, 22.4, 2.6, 3.7], [27.0, 24.0, 4.2, 4.6], [35.0, 26.6, 5.2, 5.2], [43.0, 32.8, 5.6, 5.6], [51.0, 39.5, 6.0, 5.2], [60.0, 44.8, 6.4, 5.6], [68.0, 48.0, 6.6, 5.4], [74.0, 50.0, 6.0, 5.0], [76.4, 53.4, 4.6, 4.6], [76.4, 57.4, 3.3, 4.1]]
static func _cave(z: Node3D) -> void:
	var k: Cd = z.k
	var ns := FastNoiseLite.new()
	ns.seed = 1797
	ns.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ns.frequency = 0.16
	ns.fractal_octaves = 4
	ns.fractal_gain = 0.52
	# its line, smoothed: [point, half width, height], a step a metre
	var L: Array = []
	for j in CAVE.size() - 1:
		var p0: Array = CAVE[maxi(j - 1, 0)]
		var p1: Array = CAVE[j]
		var p2: Array = CAVE[j + 1]
		var p3: Array = CAVE[mini(j + 2, CAVE.size() - 1)]
		var n := maxi(2, roundi(v2(p1[0], p1[1]).distance_to(v2(p2[0], p2[1])) / 0.95))
		for t in n:
			var u := float(t) / n
			var o: Array = []
			for q in 4:
				o.append(0.5 * (2.0 * float(p1[q]) + (float(p2[q]) - float(p0[q])) * u + (2.0 * float(p0[q]) - 5.0 * float(p1[q]) + 4.0 * float(p2[q]) - float(p3[q])) * u * u + (-float(p0[q]) + 3.0 * float(p1[q]) - 3.0 * float(p2[q]) + float(p3[q])) * u * u * u))
			L.append(o)
	L.append(CAVE[-1].duplicate())
	var m := L.size()
	var shell: Array = []
	var bed: Array = []
	var water: Array = []
	for j in m:
		var c := v2(L[j][0], L[j][1])
		var d := (v2(L[mini(j + 1, m - 1)][0], L[mini(j + 1, m - 1)][1]) - v2(L[maxi(j - 1, 0)][0], L[maxi(j - 1, 0)][1])).normalized()
		var r := v2(-d.y, d.x)      # (to the right hand of one who goes in from the sea: south)
		var hw: float = L[j][2]
		var h: float = L[j][3]
		var calm := smoothstep(0.0, 5.0, float(mini(j, m - 1 - j)))      # (it is cut square where it meets a doorway)
		var row := PackedVector3Array()
		for i in 33:
			var a := lerpf(-0.10, PI + 0.10, i / 32.0)
			var x := -cos(a)
			var y := sin(a)
			x = signf(x) * pow(absf(x), 0.72) * hw
			y = signf(y) * pow(absf(y), 0.66) * h
			var q := Vector3(c.x + r.x * x, y, c.y + r.y * x)
			var out := Vector3(r.x * x / hw, y / h, r.y * x / hw).normalized()
			var big := ns.get_noise_3d(q.x, q.y * 1.4, q.z)
			var fold := absf(ns.get_noise_3d(q.x * 2.3 + 40.0, q.y * 0.7, q.z * 2.3))      # curtains: narrow along, long down
			q += out * (big * 1.5 - 0.15 + 0.55 * fold) * calm * (0.35 + 0.65 * clampf(y / 1.2, 0.0, 1.0))
			if i in [0, 32]:
				q.y = -0.6
			row.append(q)
		shell.append(row)
		# its floor: a path on the left, the river in its bed on the right
		var bc := hw * 0.42
		var bw := lerpf(0.62, 1.25, calm)
		if hw < 2.7:
			bc = lerpf(0.95, hw * 0.42, smoothstep(1.7, 2.7, hw))
		var fl := PackedVector3Array()
		var wl := lerpf(WATER + 0.46, -0.40, float(j) / (m - 1))
		for i in 41:
			var x := lerpf(-hw * 1.18, hw * 1.18, i / 40.0)
			var q := v2(c.x + r.x * x, c.y + r.y * x)
			var e := absf(x - bc - 0.5 * sin(j * 0.21) * calm)
			var y := -0.10 + 0.10 * ns.get_noise_2d(q.x * 3.0, q.y * 3.0) * calm + 0.75 * pow(clampf((absf(x) - hw * 0.80) / (hw * 0.38), 0.0, 1.0), 2.0) * calm
			y = lerpf(wl - 0.45, y, smoothstep(bw * 0.80, bw * 1.25, e))
			fl.append(Vector3(q.x, y, q.y))
		bed.append(fl)
		var cx := bc + 0.5 * sin(j * 0.21) * calm
		water.append(PackedVector3Array([Vector3(c.x + r.x * (cx - bw * 1.2), wl, c.y + r.y * (cx - bw * 1.2)), Vector3(c.x + r.x * cx, wl, c.y + r.y * cx), Vector3(c.x + r.x * (cx + bw * 1.2), wl, c.y + r.y * (cx + bw * 1.2))]))
	k.sheet("cave", shell, false, -1.0)
	k.sheet("cavef", bed)
	k.sheet("wa.run", water)
	# what one stands on, and what one cannot go through
	for j in range(0, m - 1, 2):
		var j1 := mini(j + 2, m - 1)
		var a: PackedVector3Array = bed[j]
		var b: PackedVector3Array = bed[j1]
		for i in range(0, 40, 4):
			k.sol_hull(PackedVector3Array([a[i], a[i + 4], b[i], b[i + 4], a[i] - Vector3(0, 0.6, 0), a[i + 4] - Vector3(0, 0.6, 0), b[i] - Vector3(0, 0.6, 0), b[i + 4] - Vector3(0, 0.6, 0)]))
		var s0: PackedVector3Array = shell[j]
		var s1: PackedVector3Array = shell[j1]
		for q: Array in [[2, 6], [30, 26]]:
			var o0 := (s0[q[0]] - Vector3(L[j][0], s0[q[0]].y, L[j][1])).normalized() * 0.7
			var o1 := (s1[q[0]] - Vector3(L[j1][0], s1[q[0]].y, L[j1][1])).normalized() * 0.7
			k.sol_hull(PackedVector3Array([s0[q[0]], s0[q[1]], s1[q[0]], s1[q[1]], s0[q[0]] + o0, s0[q[1]] + o0, s1[q[0]] + o1, s1[q[1]] + o1]))
	# stone that has dripped: from the roof, from the floor, and where the two have met
	var rng := RandomNumberGenerator.new()
	rng.seed = 54
	for v in 4:
		var p := k.piece("drip%d" % v)
		var rows: Array = []
		var hh := [1.0, 1.0, 1.0, 1.0][v] as float
		for j in 11:
			var t := j / 10.0
			var row := PackedVector3Array()
			for i in 13:
				var a := TAU * i / 12.0
				var rr := 0.17 * pow(1.0 - t, 0.8) * (1.0 + 0.22 * sin(a * 3.0 + v * 2.0 + t * 3.0) + 0.12 * sin(t * 21.0 + v)) + 0.006
				row.append(Vector3(cos(a) * rr + 0.05 * t * sin(v * 2.0), -t * hh, sin(a) * rr + 0.05 * t * cos(v * 3.0)))
			rows.append(row)
		p.sheet("cave", rows, true, 1.0)
	for j in range(4, m - 4):
		var row: PackedVector3Array = shell[j]
		var fl: PackedVector3Array = bed[j]
		for q in 5:
			var i := rng.randi_range(7, 25)
			var s := rng.randf_range(0.5, 1.0)
			var l := rng.randf_range(0.25, 1.5) * (1.6 if absf(i - 16.0) > 5.0 else 0.8)
			if row[i].y - l < 2.5 and absf(i - 16.0) <= 6.0:
				l = maxf(0.2, row[i].y - 2.5)
			k.put("drip%d" % (rng.randi() % 4), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(s, l, s)), row[i] + Vector3(0, 0.10, 0)))
		if rng.randf() < 0.55:
			var i := rng.randi_range(4, 8) if rng.randf() < 0.6 else rng.randi_range(34, 37)
			var s := rng.randf_range(0.9, 2.0)
			k.put("drip%d" % (rng.randi() % 4), Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis.from_scale(Vector3(s, -rng.randf_range(0.4, 1.6), s)), fl[i] - Vector3(0, 0.08, 0)))
	for q: Array in [[24, 9, 1.9], [37, 33, 2.4], [49, 8, 2.8], [58, 34, 2.0]]:      # four that go from floor to roof
		if int(q[0]) >= m:
			continue
		var f: Vector3 = (bed[q[0]] as PackedVector3Array)[q[1]]
		var hh := 4.6
		var rows: Array = []
		for j in 15:
			var t := j / 14.0
			var row := PackedVector3Array()
			for i in 17:
				var a := TAU * i / 16.0
				var rr := float(q[2]) * 0.17 * (0.55 + 1.15 * pow(absf(t * 2.0 - 1.0), 2.2)) * (1.0 + 0.16 * sin(a * 4.0 + t * 3.0) + 0.07 * sin(t * 33.0))
				row.append(f + Vector3(cos(a) * rr, -0.2 + t * hh, sin(a) * rr))
			rows.append(row)
		k.sheet("cave", rows, true, -1.0)
		k.sol_cyl(f - Vector3(0, 0.2, 0), float(q[2]) * 0.17, hh)
	# the wall at the sea's side, the river's own way under the quay
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(19.15, 0, 22.0)))
	k.skin("haz", -4.0, 4.0, -1.2, 4.6, [Cd.outline("persian", 3.0, 3.6, 8)], 0.0)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, 22.0)))
	k.throat("cu.cm", Cd.outline("persian", 3.0, 3.6, 8), 18.55, 19.2)
	k.pop()
	k.flat("wetr", Cd.rect2(18.0, 20.5, 19.3, 23.5), -0.005)
	# light: day from the chasm's end, one lamp where the way turns
	z.area(Vector3(76.4, 2.0, 57.0), Vector3(0, -0.1, -1), 5.6, 3.6, Color(0.80, 0.92, 1.0), 2.4, 30.0, {"role": "day", "gi": 1.6, "fog": 0.8, "spec": 0.6})
	z.omni(Vector3(70.0, 2.4, 48.5), Color(0.75, 0.88, 1.0), 0.7, 15.0, {"role": "day", "gi": 1.6, "fog": 0.6})
	var la := Vector3(43.0, 0.0, 29.3)
	var fy := -0.05
	k.put(Parts.stand_lamp(k, 1.35, "g.oil", "brz"), Transform3D(Basis.IDENTITY, la + Vector3(0, fy, 0)))
	z.omni(la + Vector3(0.05, 1.75, 0.1), WARM, 1.5, 11.0, {"gi": 1.4, "fog": 1.0, "shadow": true, "cube": true, "size": 0.05})
	z.thing({"id": "sea.cave", "p": Vector3(43.0, 1.2, 29.0), "kind": "look"})
	z.bounce(Vector3(48.0, 1.9, 39.5), Vector3(64.0, 7.4, 40.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.sh.flat("shade", PackedVector2Array([v2(18, 14), v2(40, 18), v2(56, 30), v2(86, 40), v2(86, 56.5), v2(60, 56.5), v2(40, 46), v2(18, 32)]), 6.6, true)
