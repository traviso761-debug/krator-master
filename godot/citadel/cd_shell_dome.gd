extends RefCounted
## THE PLEASURE DOME FROM WITHOUT (2026-12-24): black, white and gold, as it has always been. A white block in which four great arches look the four ways, each of
## three black and white frames one in another; at its corners four round towers no higher than its roof, wound in black and white; and the dome, whose thirty-two
## gores lean as they rise, a black, a white, with a gilt reed between: they are the gores one sees from inside. The round house in front of the door is wound the
## same way, only flatter, for its stripes go up with the stair in it. The place breathes: in the black foot are grilles white with hoar frost, where the cold of
## the caves of ice comes out. In the Dome's own turned axes (cd_z_dome.gd): x to its door, the great arch at -z, its floor at 0, the garden at -3.7.
const Cd := preload("res://citadel/cd_kit.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Plan := preload("res://citadel/cd_plan.gd")

const BW := ["blk", "cal"]
const W := 21.62               # the block's half side
const G := -3.72               # the garden
const TOP := 19.4
const ROT := Vector2(37.5, 0.0)
const WARM := Color(1.0, 0.84, 0.62)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func draw(z: Node3D) -> void:
	var k: Cd = z.k
	k.push(Plan.frame("dome"))
	_block(z)
	for j in 4:
		_turret(z, j)
	_dome(z)
	_door_house(z)
	_rotunda(z)
	_behind(z)
	k.pop()


## what is lit is told in the world's axes
static func _p(x: float, y: float, w: float) -> Vector3:
	return Plan.frame("dome") * Vector3(x, y, w)


# ------------------------------------------------------------------ the block and its four arches
static func _block(z: Node3D) -> void:
	var k: Cd = z.k
	var ids := [["honey", "sunny", "flashing"], ["paradise", "miracle", "circle"], ["wailing", "shadow", "thread"], ["midway", "damsel", "mingled"]]
	# what stands in front of each wall, and so is not drawn: [from the middle, half as broad, how high]
	var before := [[], [0.0, 5.42, 11.5], [0.0, 12.9, 5.8], [0.0, 12.9, 6.9]]
	for e in 4:      # north-east, south-east, south-west, north-west
		var d := [v2(0, -1), v2(1, 0), v2(0, 1), v2(-1, 0)][e] as Vector2
		var t := v2(-d.y, d.x)
		var a := d * W + t * W
		var b := d * W - t * W
		var L := k.on_wall(a, b, d * 60.0, 0.0)
		var m := L * 0.5
		var holes: Array = []
		if e > 0:
			var q: Array = before[e]
			holes.append(PackedVector2Array([v2(m - float(q[1]), G - 1.0), v2(m + float(q[1]), G - 1.0), v2(m + float(q[1]), q[2]), v2(m - float(q[1]), q[2])]))
		# two storeys of echoes either side: an arch in an arch in an arch
		for s: float in [-1.0, 1.0]:
			for i in 2:
				for r in 2:
					var x := m + s * (12.9 + 4.35 * i)
					if e == 3 and r == 0 and i == 0:      # (here the Hall's own lattice looks out into the household's garden)
						continue
					var o: Array = [[0.07, -0.06, "gilt"]]
					for j in 4:
						o.append([0.27, 0.13, BW[j % 2], BW[(j + 1) % 2]])
					var op := {"s": x, "y": 1.0 + 9.3 * r, "w": 1.1, "h": 5.2 if r == 0 else 4.6, "head": "persian", "n": 10, "orders": o, "deep": 0.72, "rev": "blk", "fill": "mi.h", "fill_d": 0.60, "pic": false, "shut": true}
					k.opening(op)
					holes.append(Cd.hole(op))
		# the great arch: a slab that stands proud of the wall and over it
		var P := 0.92
		var B := 10.7
		var T := 22.6
		var foot := 0.0 if e == 0 else float(before[e][2])
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, P)))
		var arch := {"s": m, "w": 12.4, "h": 17.0, "head": "persian", "n": 18, "deep": P + 0.02 if e == 0 else 0.80, "rev": "cal", "sill": "",
			"orders": [[0.12, -0.08, "gilt"], [0.52, 0.20, "blk"], [0.52, 0.20, "cal"], [0.52, 0.20, "blk"], [0.10, -0.05, "gilt"]]}
		if e > 0:
			arch["shut"] = true
			arch["fill"] = "fi.star"      # (stars of black and white marble in brass)
			arch["fill_d"] = 0.74
			arch["pic"] = false
			arch["y"] = foot
			arch["h"] = maxf(17.0 - foot, 6.1)      # (no lower than its own head)
		k.opening(arch)
		k.skin("cal.o", m - B, m + B, foot, T, [Cd.hole(arch)])
		var w := 1.30      # the Song on black round it, white
		for s: float in [-1.0, 1.0]:
			k.push(Transform3D(Basis(Vector3.BACK, -s * PI * 0.5), Vector3(m + s * (B - 0.45 - w), foot + 0.3 if s < 0.0 else T - 0.45 - w, 0.0)))
			k.frieze("ink.k", [ids[e][0 if s < 0.0 else 2]], 0.0, T - 0.75 - w - foot, 0.0, w, 0.03, {"gold": "gilt"})
			k.pop()
			k.plate("blk", Cd.rect2(minf(m + s * (B - 0.45), m + s * (B - 0.45 - w)), T - 0.45 - w, maxf(m + s * (B - 0.45), m + s * (B - 0.45 - w)), T - 0.45), 0.03)
			k.put(k.wheel_part("gilt", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * w * 0.42), Vector3(m + s * (B - 0.45 - w * 0.5), T - 0.45 - w * 0.5, 0.03)))
		k.frieze("ink.k", [ids[e][1]], m - B + 0.45 + w, (B - 0.45 - w) * 2.0, T - 0.45 - w, w, 0.03, {"gold": "gilt"})
		for s: float in [-1.0, 1.0]:      # a wheel in either corner, gilt on black, in a white rim
			var c := Vector3(m + s * 5.9, 15.9, 0.02)
			k.lathe_z("cal", c, 1.45, 0.05, 40)
			k.lathe_z("blk", c + Vector3(0, 0, 0.03), 1.33, 0.05, 40)
			k.put(k.wheel_part("gilt", 8, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3(1.22, 1.22, 1.0)), c + Vector3(0, 0, 0.058)))
		k.pop()
		for s: float in [-1.0, 1.0]:      # its sides, and its black marble pedestal where the stairs climb past it
			var x := m + s * B
			k.quad("cal.o", Vector3(x, foot, 0), Vector3(x, foot, P), Vector3(x, T, P), Vector3(x, T, 0), Vector3(s, 0, 0))
			if e == 0:
				var px0 := minf(m + s * 6.18, x)
				var px1 := maxf(m + s * 6.18, x)
				k.bx("blk", px0, G, -0.45, px1, 0.01, P, 0.015)
				k.bx("blk", px0 - 0.03, -0.05, -0.45, px1 + 0.03, 0.03, P + 0.03, 0.01)
			holes.append(PackedVector2Array())
		if e > 0:
			k.quad("cal.o", Vector3(m - B, foot, 0), Vector3(m + B, foot, 0), Vector3(m + B, foot, P), Vector3(m - B, foot, P), Vector3.DOWN)
		holes = holes.filter(func(h: PackedVector2Array) -> bool: return not h.is_empty())
		k.bx("cal", m - B, TOP - 0.7, -1.3, m + B, T, 0.0, 0.0, "s")
		k.bx("blk", m - B - 0.22, T, -1.5, m + B + 0.22, T + 0.28, P + 0.22, 0.02)
		k.crest("gilt", PackedVector2Array([v2(m - B, -P), v2(m + B, -P)]).duplicate(), T + 0.28, 0.72, 0.9, {"kind": "leaf", "t": 0.14})
		holes.append(PackedVector2Array([v2(m - B + 0.02, G - 1.0), v2(m + B - 0.02, G - 1.0), v2(m + B - 0.02, TOP - 0.02), v2(m - B + 0.02, TOP - 0.02)]) if e == 0 else PackedVector2Array([v2(m - B + 0.02, foot), v2(m + B - 0.02, foot), v2(m + B - 0.02, TOP - 0.02), v2(m - B + 0.02, TOP - 0.02)]))
		if e == 3:
			for s: float in [-1.0, 1.0]:
				var op := {"s": m + s * 14.35, "y": 0.95, "w": 2.5, "h": 6.4, "head": "persian", "n": 10, "orders": [[0.09, -0.05, "gilt"], [0.24, 0.05, "blk"], [0.06, 0.06, "gilt"]], "deep": 0.7, "rev": "cal", "fill": "ja.wh", "fill_d": 0.55, "pic": false, "shut": true}
				k.opening(op)
				holes.append(Cd.hole(op))
		# the wall itself: white, a black line under each storey, the black band and the gilt under the slates
		for q: Array in [[0.0, 0.62, "blk", 0.04], [0.62, 9.3, "cal.o", 0.0], [9.3, 9.75, "blk", 0.03], [9.75, 17.9, "cal.o", 0.0], [17.9, 18.95, "ink.k", 0.02], [18.95, 19.08, "gilt", 0.06], [19.08, TOP, "blk", 0.03]]:
			k.skin(q[2], 0.0, L, q[0], q[1], holes, q[3])
		k.pop()
		# the foot: black, leaning, with the grilles it breathes by
		var f := Shell.frame(d * (W + 0.62) + t * (W + 0.62), d * (W + 0.62) - t * (W + 0.62), d * 60.0, G, 0.15)
		k.push(f)
		var LL := L + 1.24
		var gaps: Array = []
		if e > 0:
			var h2 := [0.0, 5.42, 12.9, 12.9][e] as float
			gaps.append(PackedVector2Array([v2(LL * 0.5 - h2, -1.0), v2(LL * 0.5 + h2, -1.0), v2(LL * 0.5 + h2, 9.0), v2(LL * 0.5 - h2, 9.0)]))
		for s: float in [-1.0, 1.0]:
			for x: float in [15.2, 18.6]:
				var op := {"s": LL * 0.5 + s * x, "y": 0.9, "w": 1.5, "h": 1.7, "head": "persian", "n": 8, "orders": [[0.20, 0.06, "hoar.f"], [0.08, 0.05, "cal"]], "deep": 0.6, "rev": "hoar.f", "fill": "ja.wh", "fill_d": 0.24, "pic": false, "shut": true}
				k.opening(op)
				gaps.append(Cd.hole(op))
		Shell.course(k, "blk", LL, 0.0, 3.76, gaps, 0.0, 0.15, 0.15)
		k.pop()
		var core := PackedVector3Array()      # (nobody walks in under the house)
		for q: Array in [[W + 0.62, G - 1.0], [W + 0.62, G], [W + 0.08, -0.05], [W - 0.8, G - 1.0], [W - 0.8, -0.05]]:
			for s: float in [-1.0, 1.0]:
				var c := d * float(q[0]) + t * s * minf(float(q[0]), W + 0.62)
				core.append(Vector3(c.x, q[1], c.y))
		k.sol_hull(core)
	k.band("blk", Cd.rect2(-W - 0.10, -W - 0.10, W + 0.10, W + 0.10), Cd.rect2(-W + 0.05, -W + 0.05, W - 0.05, W - 0.05), 0.0)
	# the roof: a terrace nobody goes to but the man who oils the Moon's winch
	Shell.coping(z, Cd.rect2(-W, -W, W, W), TOP, {"cap": "blk", "body": "cal", "crest": ""}, {"roof": "cu.gy", "gold": "", "hole": Cd.ring(32, 13.6, Vector2.ZERO)})
	k.sol_floor(Cd.rect2(-W, -W, W, W), TOP - 0.6, 0.5)


## four towers wound in black and white, each under a little dome of its own mind
static func _turret(z: Node3D, j: int) -> void:
	var k: Cd = z.k
	var c := v2([-1.0, 1.0, 1.0, -1.0][j], [-1.0, -1.0, 1.0, 1.0][j]) * (W + 0.2)
	var r := 2.05
	screw(k, c, r, G, 20.2, 15.0 * [1.0, -1.0, 1.0, -1.0][j], 8, Callable())
	k.lathe_at("gilt", c, PackedVector2Array([v2(r, 20.1), v2(r + 0.14, 20.2), v2(r + 0.14, 20.32), v2(r + 0.02, 20.4)]), 40)
	k.honey_ring(["cal", "blk"], "gilt", c, PackedFloat32Array([r + 0.02, r + 0.26, r + 0.5]), 20.4, 0.42, 20, 0.0, TAU)
	k.lathe_at("blk", c, PackedVector2Array([v2(r + 0.45, 21.22), v2(r + 0.72, 21.28), v2(r + 0.72, 21.44), v2(r - 0.3, 21.5)]), 40)
	k.lathe_at("cal", c, PackedVector2Array([v2(r - 0.15, 21.45), v2(r - 0.15, 22.5), v2(r + 0.02, 22.56), v2(r + 0.02, 22.7), v2(r - 0.4, 22.74)]), 40)
	var at := Vector3(c.x, 22.7, c.y)
	var prof := Cd.dome_prof("onion", r + 0.06, 3.4, 16)
	match j:
		0:      # rings
			for i in 8:
				var part := prof.slice(i * 2, i * 2 + 3)
				if part.size() > 1:
					k.lathe_at(BW[i % 2], c, PackedVector2Array(Array(part).map(func(q: Vector2) -> Vector2: return v2(q.x, q.y + at.y))), 32)
		1:      # a melon
			k.dome(BW, at, prof, 16, {"lobe": 0.14, "per": 5})
		2:      # a turban
			Shell._wound(k, BW, at, prof, 12, 1.5, 0.14, "", 0.0)
		3:      # a board to play on
			for i in 8:
				var ring: Array = [BW[i % 2], BW[(i + 1) % 2]]
				var part := prof.slice(i * 2, i * 2 + 3)
				if part.size() > 1:
					k.dome(ring, at, part, 16, {"lobe": 0.0, "per": 2})
	k.put(Parts.finial(k, 1.7, "gilt"), Transform3D(Basis.IDENTITY, at + Vector3(0, 3.3, 0)))
	k.sol_cyl(Vector3(c.x, G, c.y), r, 24.0)


## a round wall wound in black and white: n bands to a turn, rising `rise` metres a turn; lo(angle) says from what height it is to be seen there
static func screw(k: Cd, c: Vector2, r: float, y0: float, y1: float, rise: float, n: int, lo: Callable, seg := 0) -> void:
	var m := seg if seg > 0 else maxi(48, int(r * 12.0))
	var b := absf(rise) / n
	for i in m:
		var a0 := TAU * i / m
		var a1 := TAU * (i + 1) / m
		var f := y0 if not lo.is_valid() else maxf(float(lo.call(a0)), float(lo.call(a1)))
		if f >= y1:
			continue
		var s0 := -rise * a0 / TAU      # (the angle grows to the right hand of one who looks from the middle)
		var s1 := -rise * a1 / TAU
		var p0 := v2(cos(a0), sin(a0))
		var p1 := v2(cos(a1), sin(a1))
		var j := floori((f - maxf(s0, s1)) / b) - 1
		while j * b + minf(s0, s1) < y1:
			var l0 := clampf(j * b + s0, f, y1)
			var l1 := clampf(j * b + s1, f, y1)
			var h0 := clampf((j + 1) * b + s0, f, y1)
			var h1 := clampf((j + 1) * b + s1, f, y1)
			if h0 - l0 > 1e-3 or h1 - l1 > 1e-3:
				k.sheet(BW[posmod(j, 2)], [PackedVector3Array([Vector3(c.x + p0.x * r, l0, c.y + p0.y * r), Vector3(c.x + p1.x * r, l1, c.y + p1.y * r)]), PackedVector3Array([Vector3(c.x + p0.x * r, h0, c.y + p0.y * r), Vector3(c.x + p1.x * r, h1, c.y + p1.y * r)])], false, -1.0)
			j += 1


# ------------------------------------------------------------------ the dome
static func _dome(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector2.ZERO
	k.prism("cal", Cd.ring(8, 17.6, c, PI / 8), TOP - 0.62, 19.9, {"in": Cd.ring(8, 13.4, c, PI / 8)})
	k.sweep("blk", Cd.ring(8, 17.6, c, PI / 8), PackedVector2Array([v2(0.0, -0.2), v2(-0.14, -0.14), v2(-0.14, 0.0), v2(0.35, 0.02)]), 19.9, {"closed": true})
	Shell.cupola(z, c, 19.8, {"r": 14.1, "drum": 6.2, "n": 32, "win": [1.5, 3.7, 0.84], "glass": ["gl.frost"], "dkey": "cal", "jamb": "blk", "line": ["sunny", "miracle", "shadow", "midway"], "line_h": 1.15, "ink": "ink.k", "eave": "cal",
		"dome": ["onion", 14.7, 17.6], "rows": 34, "keys": ["cal", "blk"], "gores": 32, "lobe": 0.10, "turn": -1.2, "rib": "gilt", "rw": 0.085, "fin": 5.4})
	for j in 8:      # by night there are lamps on the cornice of the drum, and the dome hangs over them
		var a := TAU * (j + 0.5) / 8.0
		z.omni(_p(cos(a) * 16.0, 27.4, sin(a) * 16.0), WARM, 2.6, 17.0, {"role": "eve", "by": 0.0, "nogi": true, "spec": 0.4})


# ------------------------------------------------------------------ the way in
static func _door_house(z: Node3D) -> void:
	var k: Cd = z.k
	var x0 := W - 0.1
	var x1 := 31.4
	for s: float in [-1.0, 1.0]:
		var L := k.on_wall(v2(x0, s * 5.42), v2(x1, s * 5.42), v2(26.0, s * 40.0), 0.0)
		var o: Array = [[0.07, -0.06, "gilt"]]
		for j in 6:
			o.append([0.27, 0.13, BW[j % 2], BW[(j + 1) % 2]])
		var op := {"s": L * 0.5, "y": 1.0, "w": 1.5, "h": 5.6, "head": "persian", "n": 10, "orders": o, "deep": 0.95, "rev": "blk", "fill": "mi.h", "fill_d": 0.86, "pic": false, "shut": true}
		k.opening(op)
		var h: Array = [Cd.hole(op)]
		k.skin("blk", 0.0, L, G, 0.62, h, 0.04)
		k.skin("cal", 0.0, L, 0.62, 9.6, h)
		k.frieze("ink.k", ["revive" if s < 0.0 else "loud"], 0.0, L, 9.6, 1.05, 0.02, {"gold": "gilt"})
		k.skin("cal", 0.0, L, 10.65, 11.5)
		k.bx("blk", 0.0, 11.5, -0.4, L, 11.72, 0.24, 0.02, "ew")
		k.pop()
		k.sol_box(x0, G, s * 5.42 - 0.9 * maxf(0.0, s), x1, 11.6, s * 5.42 + 0.9 * maxf(0.0, -s))
	k.flat("cu.gy", Cd.rect2(x0, -5.5, x1, 5.5), 11.496)
	k.sol_floor(Cd.rect2(x0, -5.5, x1, 5.5), 11.5, 0.4)


static func _rotunda(z: Node3D) -> void:
	var k: Cd = z.k
	var r := 8.32
	var top := 12.4
	var turn := 24.0 * 11.5 / 66.0
	var lo := func(a: float) -> float:
		if absf(wrapf(a - PI, -PI, PI)) < 0.72:      # (the door's house stands against it here)
			return 11.45
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.24:      # (and here is the way out)
			return 5.0
		return 0.0
	screw(k, ROT, r, 0.0, top, turn, 4, lo, 120)
	k.lathe_at("blk", ROT, PackedVector2Array([v2(r + 0.62, G), v2(r + 0.14, -0.05), v2(r + 0.14, 0.12), v2(r, 0.16)]), 72)
	k.lathe_at("gilt", ROT, PackedVector2Array([v2(r, top - 0.05), v2(r + 0.12, top), v2(r + 0.12, top + 0.1), v2(r, top + 0.14)]), 72)
	k.lathe_at("ink.k", ROT, PackedVector2Array([v2(r + 0.02, top + 0.12), v2(r + 0.02, top + 1.42)]), 72)
	var h := 1.0
	var ids := ["vision", "damsel", "mazy"]
	var long := 0.0
	for id: String in ids:
		long += Cd.song_long(id, h)
	var R := r + 0.05
	k.song_along("ink.k", ids, h, func(s: float) -> Array:
		var a := -s / R
		return [Vector3(ROT.x + cos(a) * R, top + 0.27, sin(a) * R), Vector3.UP], func(s: float) -> Vector3: return Vector3(cos(-s / R), 0, sin(-s / R)), 0.0, (TAU * R - long) / 3.0, 0.3)
	k.lathe_at("cal", ROT, PackedVector2Array([v2(r + 0.05, top + 1.40), v2(r + 0.30, top + 1.50), v2(r + 0.55, top + 1.56), v2(r + 0.55, top + 1.74), v2(r - 0.2, top + 1.80)]), 72)
	k.lathe_at("gilt", ROT, PackedVector2Array([v2(r + 0.52, top + 1.73), v2(r + 0.60, top + 1.78), v2(r + 0.48, top + 1.84), v2(r + 0.3, top + 1.80)]), 72)
	# its dome is the night: black, with the gilt stars that are gilt inside
	var prof := Cd.dome_prof("persian", r + 0.05, 9.4, 26)
	var at := Vector3(ROT.x, top + 1.78, ROT.y)
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe("blk", prof, 80)
	k.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 98
	for j in 190:
		var q := rng.randf()
		var i := clampi(int(q * q * 0.2 * prof.size() + q * 0.78 * prof.size()), 0, prof.size() - 2)
		var u := rng.randf()
		var p := prof[i].lerp(prof[i + 1], u)
		var e := prof[i + 1] - prof[i]
		var n2 := v2(e.y, -e.x).normalized()
		var a := rng.randf() * TAU
		var n := Vector3(cos(a) * n2.x, n2.y, sin(a) * n2.x)
		k.put(star(k), Transform3D(Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.95 else Vector3.RIGHT).scaled(Vector3.ONE * rng.randf_range(0.7, 2.1)), at + Vector3(cos(a) * p.x, p.y, sin(a) * p.x) + n * 0.02))
	k.put(Parts.finial(k, 3.0, "gilt"), Transform3D(Basis.IDENTITY, at + Vector3(0, 9.3, 0)))
	# the way out into the garden, down the stair a litter can be carried on
	var f := -9.35
	k.on_wall(v2(ROT.x - 3.1, f), v2(ROT.x + 3.1, f), v2(ROT.x, -60.0), 0.0)
	var op := {"s": 3.1, "w": 2.8, "h": 4.0, "head": "persian", "n": 12, "orders": [[0.09, -0.06, "gilt"], [0.40, 0.14, "blk"], [0.40, 0.14, "cal"], [0.08, -0.04, "gilt"]], "deep": -f - 8.18, "rev": "blk", "sill": "blk"}
	k.opening(op)
	k.skin("cal", 0.0, 6.2, 0.0, 6.6, [Cd.hole(op)])
	k.skin("blk", 0.0, 6.2, G, 0.0)
	k.frieze("ink.k", ["honey"], 0.3, 5.6, 5.5, 0.62, 0.02, {"gold": "gilt"})
	k.bx("blk", -0.16, 6.6, -1.6, 6.36, 6.82, 0.16, 0.02)
	k.crest("gilt", PackedVector2Array([v2(0.0, -0.05), v2(6.2, -0.05)]), 6.82, 0.5, 0.6, {"kind": "leaf", "t": 0.10})
	k.pop()
	for s: float in [-1.0, 1.0]:
		var x := ROT.x + s * 3.1
		k.quad("cal", Vector3(x, 0.0, f), Vector3(x, 0.0, -7.6), Vector3(x, 6.6, -7.6), Vector3(x, 6.6, f), Vector3(s, 0, 0))
		k.quad("blk", Vector3(x, G, f), Vector3(x, G, -7.6), Vector3(x, 0.0, -7.6), Vector3(x, 0.0, f), Vector3(s, 0, 0))
		k.sol_box(minf(ROT.x + s * 1.4, x), 0.0, f, maxf(ROT.x + s * 1.4, x), 6.6, -8.0)
		z.omni(_p(ROT.x + s * 2.6, 3.4, f - 0.9), WARM, 1.6, 7.5, {"role": "eve", "by": 0.0, "nogi": true})
	k.sol_box(ROT.x - 3.1, 4.1, f, ROT.x + 3.1, 6.6, -8.0)
	for i in 20:
		var a := TAU * (i + 0.5) / 20.0
		if absf(wrapf(a + PI * 0.5, -PI, PI)) < 0.34 or absf(wrapf(a - PI, -PI, PI)) < 0.34:      # (its own door, and the way over to the Dome)
			continue
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(ROT.x, 0, 0)))
		k.sol_box(r - 0.8, G, -1.4, r, 21.0, 1.4)
		k.pop()


## a gilt star of eight points, flat, facing +z
static func star(k: Cd) -> String:
	if k.has_part("roof_star"):
		return "roof_star"
	var p := k.piece("roof_star", 130.0)
	var l := PackedVector2Array()
	for j in 16:
		var a := TAU * j / 16.0
		l.append(v2(cos(a), sin(a)) * (0.15 if j % 2 == 0 else 0.07))
	p.plate("gilt", l, 0.0)
	return "roof_star"


# ------------------------------------------------------------------ behind: the household's gallery, the servery
static func _behind(z: Node3D) -> void:
	var k: Cd = z.k
	var st := {"lean": 0.03, "foot": [["blk", 0.8, 0.08]], "body": "cal", "frieze": {"key": "blk", "h": 0.8, "disc": 1.9}, "cap": "blk", "crest": ""}
	Shell.block(z, Cd.rect2(-30.2, -13.0, -W + 0.1, 13.0), G, 7.0, st, {3: [{"x": 0.0, "y": -G, "w": 2.4, "h": 3.2, "head": "persian", "n": 10, "door": true, "deep": 0.9, "rev": "ta.#26221e", "sill": "blk",
		"orders": [[0.05, -0.05, "gilt"], [0.32, 0.10, "basp"], [0.03, 0.03, "gilt"], [0.18, 0.06, "blk"]]}].duplicate(true) + Shell.row(2, 13.6, 5.2, 1.1, 1.8, {"brow": "wh"})}, {"skip": [1], "behind": false, "roof": "cu.gy", "gold": "gilt", "solid": true, "t": 0.8})
	for j in 3:      # three small domes, white
		Shell.cupola(z, v2(-26.0, -8.0 + 8.0 * j), 6.4, {"r": 1.9, "drum": 1.1, "n": 12, "dkey": "cal", "eave": "blk", "dome": ["onion", 2.05, 2.7], "rows": 14, "keys": ["cal"], "gores": 16, "lobe": 0.12, "fin": 1.1, "solid": false})
	var plain := {"lean": 0.03, "foot": [["cu.gy", 0.8, 0.08]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
	var ops: Array = []
	for x: float in [-7.4, 7.4]:
		ops.append({"x": x, "y": 2.2 - G, "w": 1.6, "h": 1.7, "head": "trap", "orders": [[0.22, -0.03, "pt.bk"]], "rev": "pt.bk", "deep": 0.42, "fill": "gl.oros.o", "fill_d": 0.3, "shut": true, "brow": "wh"})      # (the only two panes of the whole house that are in colours: nobody looked round here either)
	Shell.block(z, Cd.rect2(-13.0, W - 0.1, 13.0, 31.3), G, 5.9, plain, {2: ops}, {"skip": [0], "behind": false, "gold": "", "solid": true, "t": 0.7})
	for x: float in [-10.4, 10.4]:      # its ovens
		k.sb("pt.wh", x - 0.5, 5.2, 27.6, x + 0.5, 8.6, 28.6, 0.0, "b")
		k.bx("cu.bk", x - 0.6, 8.6, 27.5, x + 0.6, 8.75, 28.7, 0.0)
		k.lathe_at("copp", v2(x, 28.1), PackedVector2Array([v2(0.34, 8.75), v2(0.34, 9.2), v2(0.55, 9.24), v2(0.1, 9.75), v2(0.0, 9.78)]), 20)
