extends RefCounted
## THE CAVES OF ICE (2026-12-24): *it was a miracle of rare device, a sunny pleasure-dome with caves of ice.* Nine brick vaults under the Pleasure Dome, laid out like a
## Persian ice house: each a stepped cone over four round arches. Three of them stand over pits. In the first is this winter's ice, stacked to the height of a
## man; in the second last winter's, half gone, with the men at work in it; in the third a pond of ice so old and so clear that one sees what is in it.
## The light comes from the middle: the pool in the floor above has a glass bottom, black from up there because it is dark down here. From down here it is a sun in
## eclipse, a ring of moving water round the black stone the musician sits on, and under it stands the Dome itself, a man high, cut out of ice for this week.
## Axes: as the Dome's, x to the black stair, z to the south-west; the floor at 0, eleven and a half metres under the Dome's.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Dome := preload("res://citadel/cd_z_dome.gd")
const Facade := preload("res://citadel/cd_facade.gd")
const House := preload("res://citadel/cd_house.gd")
const Plants := preload("res://citadel/cd_plants.gd")
const COLD := Color(0.46, 0.76, 1.0)
const DEEP := Color(0.20, 0.52, 1.0)
const WET := Color(0.80, 0.94, 1.0)
const WARM := Color(1.0, 0.77, 0.49)
const B := 10.66           # from the middle of one vault to the middle of the next
const T := 0.75            # half a pier
const A := B * 0.5 - T     # half a vault, inside
const SP := 1.7            # where the arches spring
const Y1 := SP + A         # the foot of the cones
const PIT := 3.7
const FALLS := [[-B, 0.0], [0.0, -B], [0.0, B]]      # the pits: the old ice; this winter's; last winter's


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_vaults(z)
	_floor(z)
	_eclipse(z)
	_new_ice(z)
	_last_ice(z)
	_old_ice(z)
	_garden(z)
	_wind(z)
	_sherbet(z)
	_carvers(z)
	_coats(z)
	_neck(z)
	_foot(z)
	z.bounce(Vector3(0.0, 3.6, 0.0), Vector3(33.0, 14.4, 33.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.probe(Vector3(0, 4.6, 0), Vector3(32.4, 10.8, 32.4), {"box": true, "interior": true, "off": Vector3(3.4, -2.6, 3.4)})
	z.set_meta("start", [Vector3(13.6, 0.05, 0.0), 90.0])


# ------------------------------------------------------------------ nine cones on four piers
static func _vaults(z: Node3D) -> void:
	var k: Cd = z.k
	var arch := Cd.outline("persian", 8.1, SP + 3.75, 12)
	# the sail between two arches: a piece of a ball, eight courses high
	var ball := A * sqrt(2.0)
	var rows: Array = []
	for j in 11:
		var h := A * j / 10.0
		var rr := sqrt(ball * ball - h * h)
		var f0 := acos(clampf(A / rr, -1.0, 1.0))
		var row := PackedVector3Array()
		for i in 13:
			var f := lerpf(f0, PI * 0.5 - f0, i / 12.0)
			row.append(Vector3(cos(f) * rr, SP + h, sin(f) * rr))
		rows.append(row)
	for f: String in ["v", "c"]:
		k.piece("ice_sail_" + f).sheet("hoar." + f, rows, false, 1.0)
	# the cone: courses each a hand further in than the last, every fourth one glazed
	var n := 15
	for f: String in ["v", "c"]:
		var cone := k.piece("ice_cone_" + f)
		for j in n:
			var r0 := lerpf(A, 0.62, pow(float(j) / n, 1.12))
			var r1 := lerpf(A, 0.62, pow(float(j + 1) / n, 1.12))
			var y := Y1 + 0.24 * j
			cone.lathe("kash" if j % 4 == 2 else "hoar." + f, PackedVector2Array([v2(r0, y), v2(r0, y + 0.24)]), 56, 0.0, TAU, true)
			cone.lathe("hoar." + f, PackedVector2Array([v2(r0, y + 0.24), v2(r1, y + 0.24)]), 56, 0.0, TAU, true)
		cone.lathe("blk", PackedVector2Array([v2(0.62, Y1 + 0.24 * n), v2(0.62, Y1 + 0.24 * n + 0.6), v2(0.0, Y1 + 0.24 * n + 0.6)]), 24, 0.0, TAU, true)
	# the middle one stops short, round the glass
	var eye := k.piece("ice_eye")
	for j in 9:
		var r0 := lerpf(A, 2.75, pow(j / 9.0, 0.9))
		var r1 := lerpf(A, 2.75, pow((j + 1) / 9.0, 0.9))
		var y := Y1 + 0.29 * j
		eye.lathe("kash" if j % 4 == 2 else "hoar.v", PackedVector2Array([v2(r0, y), v2(r0, y + 0.29)]), 72, 0.0, TAU, true)
		eye.lathe("hoar.v", PackedVector2Array([v2(r0, y + 0.29), v2(r1, y + 0.29)]), 72, 0.0, TAU, true)
	# a twisted cord of glazed brick over every arch
	Facade.rope(k.piece("ice_cord"), "gz.#2c7f8b", Cd.up3(Facade._over(Cd.grow(arch, 0.47, false), SP), 0.030), 0.052, {"pitch": 0.42})
	for ix in 3:
		for iz in 3:
			var c := Vector3((ix - 1) * B, 0, (iz - 1) * B)
			var f := "c" if FALLS.any(func(p: Array) -> bool: return c.distance_to(Vector3(p[0], 0, p[1])) < 0.1) else "v"      # (over a pit the frost is up in the cone)
			k.put("ice_eye" if ix == 1 and iz == 1 else "ice_cone_" + f, Transform3D(Basis.IDENTITY, c))
			for q in 4:
				k.put("ice_sail_" + f, Transform3D(Basis(Vector3.UP, PI * 0.5 * q), c))
			# its four faces, each with its arch; the black and blue bricks of the arch
			for q in 4:
				var d := Vector3(0, 0, -1).rotated(Vector3.UP, PI * 0.5 * q)
				var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 * q), c + d * A)
				var edge := (ix == 1 and iz == 1) or absf((c + d * B).x) < B + 1.0 and absf((c + d * B).z) < B + 1.0
				k.push(fr)
				k.skin("hoar", -A, A, 0.0, Y1 + 0.02, [arch], 0.0)
				k.voussoirs(["hoar.v", "lat.b", "hoar.v", "kash"], arch, 0.42, SP, 0.02, 0.30, 0.0, "")
				k.put("ice_cord", Transform3D.IDENTITY)
				# the arch's own thickness: half of it, the other vault has the rest
				k.rule("hoar", Cd.up3(arch, 0.0), Cd.up3(arch, -T), -1.0, false)
				k.pop()
				if not edge:
					_back_wall(z, fr, ix, iz, q)
	# what is solid
	for ix in 4:
		for iz in 4:
			var x := (ix - 1.5) * B
			var zz := (iz - 1.5) * B
			k.sol_box(clampf(x - T - 0.55, -16.2, 16.2), 0.0, clampf(zz - T - 0.55, -16.2, 16.2), clampf(x + T + 0.55, -16.2, 16.2), 6.0, clampf(zz + T + 0.55, -16.2, 16.2))
	var s: Cd = z.sh
	s.flat("shade", Cd.rect2(-16.6, -16.6, 16.6, 16.6), 10.8, true)
	for q in 4:
		s.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Vector3.ZERO))
		s.quad("shade", Vector3(-16.6, -1.0, -16.6), Vector3(16.6, -1.0, -16.6), Vector3(16.6, 10.8, -16.6), Vector3(-16.6, 10.8, -16.6), Vector3(0, 0, -1))
		s.pop()


## the outer walls stand a shelf's depth behind the arches; door: where the cold passage comes in
static func _back_wall(z: Node3D, fr: Transform3D, ix: int, iz: int, q: int) -> void:
	var k: Cd = z.k
	k.push(fr * Transform3D(Basis.IDENTITY, Vector3(0, 0, -T)))
	var door := ix == 2 and iz == 1 and q == 3
	var ops: Array = []
	if door:
		ops.append({"s": 0.0, "y": 0.0, "w": 1.6, "h": 2.6, "head": "persian", "n": 8, "orders": [[0.09, -0.04, "gz.tq"], [0.26, 0.05, "blk"]], "rev": "ice.w", "deep": 0.55, "sill": "blk"})
		k.opening(ops[0])
	var duct := ix == 0 and iz == 0
	var holes: Array = [Cd.hole(ops[0])] if door else []
	if duct:
		holes.append(PackedVector2Array([v2(-2.6, 0.9), v2(2.6, 0.9), v2(2.6, 4.2), v2(-2.6, 4.2)]))
	k.skin("hoar", -4.4, 4.4, 0.0, Y1, holes, 0.0)
	if door:
		k.sol_box(-4.6, 0.0, -0.4, -0.8, 6.0, 0.0)
		k.sol_box(0.8, 0.0, -0.4, 4.6, 6.0, 0.0)
		k.sol_box(-0.8, 2.3, -0.4, 0.8, 6.0, 0.0)
	else:
		k.sol_box(-4.6, 0.0, -0.4, 4.6, 6.0, 0.0)
	k.pop()


# ------------------------------------------------------------------ the floor, the gutters, the pits
static func _floor(z: Node3D) -> void:
	var k: Cd = z.k
	var room := Cd.rect2(-16.02, -16.02, 16.02, 16.02)
	# flags, cut in nine
	for ix in 3:
		for iz in 3:
			var c := v2((ix - 1) * B, (iz - 1) * B)
			var h := B * 0.5
			for q: PackedVector2Array in Geometry2D.intersect_polygons(Cd.rect2(c.x - h - (0.4 if ix == 0 else 0.0), c.y - h - (0.4 if iz == 0 else 0.0), c.x + h + (0.4 if ix == 2 else 0.0), c.y + h + (0.4 if iz == 2 else 0.0)), room):
				var pit := false
				for f: Array in FALLS:
					pit = pit or c.distance_to(v2(f[0], f[1])) < 0.1
				if pit:
					Rooms.flat_hole(k, "hoar.f", q, Cd.ring(48, PIT + 0.42, c), 0.0)
				else:
					k.flat("hoar.f", q, 0.0)
	var solid: Array = [room]
	for f: Array in FALLS:
		var c := v2(f[0], f[1])
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		# a rim to lean on: brick, a black stone on it, a gutter round its foot
		k.lathe("hoar", PackedVector2Array([v2(PIT + 0.42, 0.0), v2(PIT + 0.42, 0.62)]), 48)
		k.lathe("blk", PackedVector2Array([v2(PIT + 0.40, 0.60), v2(PIT + 0.48, 0.62), v2(PIT + 0.48, 0.70), v2(PIT - 0.06, 0.70), v2(PIT - 0.06, 0.62), v2(PIT, 0.60)]), 48)
		k.lathe("hoar", PackedVector2Array([v2(PIT, -3.4), v2(PIT, 0.62)]), 48, 0.0, TAU, true)
		k.flat("hoar", Cd.ring(48, PIT), -3.4)
		k.band("blk", Cd.ring(48, PIT + 0.66), Cd.ring(48, PIT + 0.42), 0.004)
		for j in 16:
			var a0 := TAU * j / 16.0
			var a1 := TAU * (j + 1) / 16.0
			var pts := PackedVector3Array()
			for a: float in [a0, a1]:
				for rr: float in [PIT - 0.05, PIT + 0.48]:
					pts.append(Vector3(cos(a) * rr, 0.0, sin(a) * rr))
					pts.append(Vector3(cos(a) * rr, 1.05, sin(a) * rr))
			k.sol_hull(pts)
		k.pop()
		solid = _cut(solid, Cd.ring(12, PIT, c))
		# the melt goes by a gutter to the middle, round it, and out under the stair
		var d := -c.normalized()
		var a := c + d * (PIT + 0.55)
		var b := d * -3.55
		var t := v2(-d.y, d.x) * 0.10
		k.flat("wa.black", PackedVector2Array([a - t, a + t, b + t, b - t]), 0.006)
	k.band("wa.black", Cd.ring(48, 3.65), Cd.ring(48, 3.45), 0.006)
	k.flat("wa.black", Cd.rect2(3.6, -0.10, 15.0, 0.10), 0.006)
	for p: PackedVector2Array in solid:
		k.sol_floor(p, 0.0, 0.5)
	for j in 2:
		k.flat("mist.i%d" % (j + 1), Cd.ring(48, 15.2), 0.16 + 0.16 * j)
	z.dust(Vector3(0, 4.4, 0), Vector3(5.0, 8.0, 5.0), 160, Color(0.85, 0.95, 1.0), 0.010)


static func _cut(polys: Array, hole: PackedVector2Array) -> Array:
	var out: Array = []
	var b := Rect2(hole[0], Vector2.ZERO)
	for p in hole:
		b = b.expand(p)
	var c := b.get_center()
	for poly: PackedVector2Array in polys:
		for s in 2:
			var side := Cd.rect2(-1e3 if s == 0 else c.x, -1e3, c.x if s == 0 else 1e3, 1e3)
			for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, side):
				for q: PackedVector2Array in Geometry2D.clip_polygons(part, hole):
					if absf(Cd.area2(q)) > 0.01:
						out.append(q)
	return out


# ------------------------------------------------------------------ the middle: a sun in eclipse, and the Dome in ice
static func _eclipse(z: Node3D) -> void:
	var k: Cd = z.k
	var y := Y1 + 0.29 * 9
	k.lathe("gilt", PackedVector2Array([v2(2.78, y - 0.02), v2(2.66, y - 0.05), v2(2.60, y + 0.0), v2(2.60, y + 0.12)]), 72, 0.0, TAU, true)
	k.band("ice.sun", Cd.ring(72, 2.62), Cd.ring(72, 1.0), y + 0.10, false)
	k.lathe("blk", PackedVector2Array([v2(0.0, y - 0.10), v2(0.98, y - 0.10), v2(1.04, y - 0.06), v2(1.04, y + 0.12)]), 60)
	k.lathe("gilt", PackedVector2Array([v2(1.05, y - 0.03), v2(1.075, y - 0.005), v2(1.05, y + 0.02)]), 60)
	z.area(Vector3(0, y - 0.15, 0), Vector3(0, -1, 0), 4.6, 4.6, WET, 0.62, 16.0, {"gi": 1.0, "fog": 1.0, "spec": 0.6, "name": "Eclipse"})
	z.spot(Vector3(0, y - 0.2, 0), Vector3(0, 0, 0), WET, 8.0, 13.0, 24.0, {"shadow": true, "size": 0.5, "blur": 1.4, "att": 0.6, "gi": 0.5, "fog": 1.6, "spec": 0.5, "name": "EclipseSpot"})
	# four black steps, and on them the Dome as it stands above, the arch toward the door, in two kinds of ice
	for j in 4:
		k.prism("blk", Cd.ring(8, 2.75 - 0.30 * j, Vector2.ZERO, PI / 8), 0.17 * j, 0.17 * (j + 1))
	k.sol_hull(_hull(Cd.ring(8, 2.75, Vector2.ZERO, PI / 8), 0.0, 0.17))
	k.sol_hull(_hull(Cd.ring(8, 2.30, Vector2.ZERO, PI / 8), 0.17, 0.60))
	k.sol_hull(_hull(Cd.ring(8, 1.60, Vector2.ZERO, PI / 8), 0.60, 3.0))
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(0, 0.68, 0)))
	_little_dome(k)
	k.pop()
	z.thing({"id": "ice.model", "p": Vector3(1.6, 1.6, 0.0), "kind": "look", "reach": 3.2})
	z.thing({"id": "ice.eclipse", "p": Vector3(2.6, 2.4, 1.6), "kind": "look", "reach": 2.6})


static func _hull(poly: PackedVector2Array, y0: float, y1: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p in poly:
		out.append(Vector3(p.x, y0, p.y))
		out.append(Vector3(p.x, y1, p.y))
	return out


## the Pleasure Dome at one in fifteen
static func _little_dome(k: Cd) -> void:
	k.prism("ice", Cd.ring(8, 1.62, Vector2.ZERO, PI / 8), 0.0, 0.10)
	k.prism("ice.w", Cd.rect2(-1.10, -1.10, 1.10, 1.10), 0.10, 0.20)
	var fl := 0.20
	var h := 0.92
	# four walls with five arches each, the broad one in the middle, and little posts at the corners
	for q in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Vector3.ZERO))
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, fl, 0.98)))
		var ops: Array = []
		for i in 5:
			var w := 0.62 if i == 2 else 0.24
			ops.append({"s": [-0.77, -0.46, 0.0, 0.46, 0.77][i], "y": 0.02, "w": w, "h": 0.80 if i == 2 else 0.62, "head": "persian", "n": 7})
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.line_of(op))
			k.rule("ice.w", Cd.up3(holes[-1], 0.0), Cd.up3(holes[-1], -0.09), -1.0, true)
		k.skin("ice.w", -0.98, 0.98, 0.0, h, holes, 0.0)
		k.pop()
		k.lathe_at("ice", v2(0.98, 0.98), PackedVector2Array([v2(0.09, fl), v2(0.075, fl + 0.05), v2(0.07, fl + h), v2(0.11, fl + h + 0.04), v2(0.11, fl + h + 0.08), v2(0.075, fl + h + 0.16), v2(0.03, fl + h + 0.24), v2(0.0, fl + h + 0.32)]), 14)
		k.pop()
	k.prism("ice.w", Cd.rect2(-1.03, -1.03, 1.03, 1.03), fl + h, fl + h + 0.06)
	k.crest("ice.w", PackedVector2Array([v2(-1.0, 1.0), v2(1.0, 1.0), v2(1.0, -1.0), v2(-1.0, -1.0), v2(-1.0, 1.0)]), fl + h + 0.06, 0.10, 0.07, {"kind": "step", "t": 0.03})
	# the drum with its windows, and the leaning gores
	var y := fl + h + 0.06
	k.lathe("ice.w", PackedVector2Array([v2(0.86, y), v2(0.86, y + 0.05), v2(0.80, y + 0.07), v2(0.80, y + 0.31), v2(0.86, y + 0.33), v2(0.86, y + 0.37)]), 32)
	for j in 16:
		var a := TAU * j / 16.0
		k.tube("ice", PackedVector3Array([Vector3(cos(a) * 0.83, y + 0.07, sin(a) * 0.83), Vector3(cos(a) * 0.83, y + 0.31, sin(a) * 0.83)]), 0.028, 6)
	var rows := 16
	for g in 16:
		var l := PackedVector3Array()
		var m := PackedVector3Array()
		var r := PackedVector3Array()
		for j in rows + 1:
			var t := float(j) / rows
			var rr := 0.80 * cos(t * PI * 0.5 * 0.99) + 0.03 * sin(t * PI)
			var yy := y + 0.36 + 0.92 * sin(t * PI * 0.5)
			var a := TAU * g / 16.0 - 1.0 * pow(t, 0.8)
			l.append(Vector3(cos(a) * rr, yy, sin(a) * rr))
			var am := a + TAU / 32.0
			m.append(Vector3(cos(am) * rr * 1.045, yy + 0.01, sin(am) * rr * 1.045))
			var ar := a + TAU / 16.0
			r.append(Vector3(cos(ar) * rr, yy, sin(ar) * rr))
		k.sheet(["ice.w", "ice"][g % 2], [l, m, r], false, -1.0)
	k.put(Parts.finial(k, 0.34, "ice.w", true), Transform3D(Basis.IDENTITY, Vector3(0, y + 1.27, 0)))
	# a splinter on every step
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for j in 46:
		var a := rng.randf() * TAU
		var rr := rng.randf_range(1.15, 2.0)
		var s := rng.randf_range(0.02, 0.07)
		var yy := 0.10 if rr < 1.45 else (0.0 if rr < 1.72 else -0.17)
		k.push(Transform3D(Basis(Vector3.UP, rng.randf() * TAU) * Basis(Vector3.RIGHT, rng.randf_range(-0.4, 0.4)), Vector3(cos(a) * rr, yy + s * 0.3, sin(a) * rr)))
		k.bx("ice.w", -s, -s * 0.5, -s * 0.6, s, s * 0.5, s * 0.6, 0.0)
		k.pop()


# ------------------------------------------------------------------ the pits
## blocks laid in rings, each ring half a block further round than the one under it. top(a): how high the pile is on that side
static func _heap(k: Cd, c: Vector2, y0: float, r0: float, r1: float, layers: int, gone: Callable, seed_: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var hi := 0.48
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	for j in layers:
		var r := lerpf(r0, r1, float(j) / maxi(1, layers - 1))
		var y := y0 + hi * j
		for ring in 2:
			var rr := r - 0.62 * ring
			if rr < 0.4:
				continue
			var n := maxi(3, int(TAU * rr / 1.02))
			for i in n:
				var a := TAU * (i + 0.5 * (j % 2) + 0.17 * j) / n
				if gone.call(a, j, ring):
					continue
				var w := TAU * rr / n * 0.5 - 0.012
				var out := rng.randf_range(-0.03, 0.05)
				k.push(Transform3D(Basis(Vector3.UP, -a + PI * 0.5 + rng.randf_range(-0.03, 0.03)), Vector3(cos(a) * (rr + out), y, sin(a) * (rr + out))))
				k.bx("ice.l", -w, 0.004, -0.32, w, hi, 0.32, 0.018, "b")
				k.pop()
	k.pop()


## this winter's: a stepped hill of it, straw on its shoulders, the last cartload still on the sledge
static func _new_ice(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(0.0, -B)
	_heap(k, c, -3.4, 3.35, 0.72, 12, func(a: float, j: int, _r: int) -> bool: return j == 11 and a > 2.0, 5)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	for j in 5:      # straw where the ring below sticks out
		var rng := RandomNumberGenerator.new()
		rng.seed = 100 + j
		var yy := -0.52 + 0.48 * j
		var rr := lerpf(3.35, 0.72, (6 + j) / 11.0) + 0.34
		for i in 26 - j * 3:
			var a := TAU * i / (26 - j * 3) + rng.randf_range(-0.1, 0.1)
			if rng.randf() < 0.45:
				continue
			k.push(Transform3D(Basis(Vector3.UP, -a + rng.randf_range(-0.6, 0.6)), Vector3(cos(a) * rr, yy, sin(a) * rr)))
			k.lathe("straw", PackedVector2Array([v2(0.30, 0.0), v2(0.22, 0.05), v2(0.10, 0.08), v2(0.0, 0.085)]), 9)
			k.pop()
	k.sol_cyl(Vector3(0, -3.4, 0), 2.4, 4.6)
	k.pop()
	_glow(z, c, -0.8, COLD, 1.5)
	z.omni(Vector3(c.x, 4.4, c.y), DEEP, 1.0, 7.5, {"gi": 1.2, "fog": 0.5})
	z.thing({"id": "ice.new", "p": Vector3(c.x + 1.2, 1.1, c.y + PIT + 0.1), "kind": "look", "reach": 2.4})


## blue from inside it: four lamps low in the gap between the ice and the wall
static func _glow(z: Node3D, c: Vector2, y: float, col: Color, e: float) -> void:
	for j in 3:
		var a := TAU * j / 3.0 + 0.5
		z.omni(Vector3(c.x + cos(a) * 3.3, y, c.y + sin(a) * 3.3), col, e, 7.0, {"gi": 1.3, "fog": 0.5, "spec": 0.4, "name": "Pit"})


## last winter's: half of it is gone. A ladder, a crane over it with a block in its tongs, a lamp, the saw where he left it
static func _last_ice(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(0.0, B)
	_heap(k, c, -3.4, 3.35, 2.9, 5, func(a: float, j: int, r: int) -> bool: return j == 4 and (a > 1.0 or r == 1) or j == 3 and a > 2.4 and a < 5.8 or j == 2 and r == 1 and a > 3.4 and a < 5.2, 9)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	for i in 5:
		for j in 5:
			var p := v2(-2.05 + 1.03 * i, -2.05 + 1.03 * j)
			if p.length() < 2.55:
				k.push(Transform3D(Basis(Vector3.UP, 0.02 * (i - j)), Vector3(p.x, -3.4, p.y)))
				k.bx("ice.l", -0.505, 0.0, -0.505, 0.505, 0.96 + 0.48 * float((i * 7 + j * 3) % 3 == 0 and i > 1), 0.505, 0.018, "b")
				k.pop()
	k.sol_cyl(Vector3(0, -3.4, 0), 3.6, 0.9)
	k.put(Craft.ladder(k, 3.7, 0.62), Transform3D(Basis(Vector3.UP, PI), Vector3(1.5, -2.44, -2.75)))
	# the crane: a mast on the rim, a boom, a wheel, a rope, tongs, a block
	var m := Vector3(-3.0, 0.0, -3.35)
	k.push(Transform3D(Basis(Vector3.UP, -0.72), m))
	k.sb("beam", -0.13, 0.0, -0.13, 0.13, 4.3, 0.13, 0.012)
	k.bx("beam", -0.9, 4.0, -0.10, 3.9, 4.22, 0.10, 0.012)
	k.tube("beam", PackedVector3Array([Vector3(0.0, 2.6, 0), Vector3(1.9, 4.02, 0)]), 0.07, 8)
	k.lathe_z("iron", Vector3(3.55, 3.86, 0.05), 0.20, 0.10, 18)
	var up := Cd.new()      # (what hangs on it, about the end of its rope)
	up.tube("straw", PackedVector3Array([Vector3(0, 2.24, 0), Vector3(0, 0, 0)]), 0.016, 6)
	k.tube("straw", PackedVector3Array([Vector3(3.55, 4.06, 0), Vector3(0.18, 3.7, 0.0), Vector3(0.16, 1.2, 0.0)]), 0.016, 6)
	k.lathe_z("beam", Vector3(0.0, 1.15, 0.30), 0.22, 0.34, 14)
	k.tube("iron", PackedVector3Array([Vector3(0, 1.15, 0.32), Vector3(0.30, 1.15, 0.36), Vector3(0.30, 1.15, 0.56)]), 0.016, 6)
	for s: float in [-1.0, 1.0]:
		up.tube("iron", PackedVector3Array([Vector3(-0.10 * s, 0.0, 0), Vector3(0.30 * s, -0.34, 0), Vector3(0.47 * s, -0.64, 0), Vector3(0.42 * s, -0.76, 0)]), 0.020, 6)
	up.bx("ice.w", -0.48, -1.10, -0.28, 0.48, -0.58, 0.28, 0.02)
	for s: float in [-1.0, 1.0]:      # a leaf in it, just under the surface, on the one side and through to the other
		up.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI) * Basis(Vector3.BACK, 0.6 * s), Vector3(-0.13, -0.86, 0.2812 * s)))
		var leaf := PackedVector2Array()
		for i in 17:
			var u := TAU * i / 16.0
			leaf.append(v2(cos(u) * 0.052, sin(u) * 0.021 * (1.0 - 0.45 * cos(u))))
		up.plate("mu.#3b2c1a", leaf, 0.0)
		up.tube("mu.#3b2c1a", PackedVector3Array([Vector3(0.050, 0, 0), Vector3(0.082, 0.006, 0)]), 0.0014, 4)
		up.pop()
	var hangs := k.xf * Transform3D(Basis.IDENTITY, Vector3(3.74, 1.62, 0))
	for q: String in up.bufs:
		z.wants.append(q)
	var block: Node3D = z.mover("Block", up, hangs, false)
	var st := {"to": 0.0, "now": 0.0, "a": 0.0}
	z.tick(func(dt: float) -> void:
		if float(st["now"]) == 0.0 and float(st["to"]) == 0.0:
			return
		st["now"] = move_toward(float(st["now"]), float(st["to"]), dt / 2.6)
		st["a"] = float(st["a"]) + dt * 0.22 * float(st["now"])
		var e := smoothstep(0.0, 1.0, float(st["now"]))
		block.transform = hangs * Transform3D(Basis(Vector3.UP, float(st["a"])), Vector3(0, 0.11 * e, 0)))
	k.put(Parts.bowl_lamp(k, 0.24, 0.7, "al.o", "silv"), Transform3D(Basis.IDENTITY, Vector3(1.5, 4.0, 0)))
	k.pop()
	k.pop()
	z.omni(Vector3(c.x - 1.8, 2.6, c.y - 2.2), WARM, 0.9, 6.0, {"shadow": true, "cube": true, "size": 0.05, "gi": 1.0, "fog": 0.8})
	_glow(z, c, -2.0, DEEP, 1.6)
	z.thing({"id": "ice.crane", "p": Vector3(c.x - 3.0, 1.2, c.y - 3.9), "kind": "use", "reach": 2.2, "act": func() -> void: st["to"] = 0.0 if float(st["to"]) > 0.5 else 1.0})


## the oldest: not in blocks. It froze in the pit, clear as a window, over something with wings
static func _old_ice(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(-B, 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.flat("ice.o", Cd.ring(48, PIT), 0.22)
	k.lathe("ice.w", PackedVector2Array([v2(PIT, 0.20), v2(PIT - 0.10, 0.23), v2(PIT - 0.05, 0.30), v2(PIT, 0.40)]), 48, 0.0, TAU, true)
	k.flat("obs", Cd.ring(48, PIT), -2.4)
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.BACK, 0.10), Vector3(0.1, -0.62, 0.1)))
	_great_bird(k)
	k.pop()
	# bubbles that never got out
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for j in 90:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 3.4
		k.ball("ice.w", Vector3(cos(a) * r, -0.06 - rng.randf() * 1.3, sin(a) * r), rng.randf_range(0.012, 0.045), 6)
	k.sol_cyl(Vector3(0, -3.4, 0), PIT, 3.62)
	k.pop()
	z.omni(Vector3(c.x + 0.6, -0.16, c.y - 0.6), WET, 0.9, 3.6, {"gi": 0.4, "fog": 0.0, "spec": 0.3, "att": 0.8})
	z.omni(Vector3(c.x - 1.6, -0.30, c.y + 1.4), COLD, 0.9, 3.4, {"gi": 0.4, "fog": 0.0, "spec": 0.3, "att": 0.8})
	z.omni(Vector3(c.x, 1.2, c.y), DEEP, 0.7, 7.0, {"gi": 1.0, "fog": 0.5})
	z.thing({"id": "ice.bird", "p": Vector3(c.x + PIT - 0.2, 0.9, c.y), "kind": "look", "reach": 2.6})


## five metres from tip to tip, white, and of no kind that anybody has a word for
static func _great_bird(k: Cd) -> void:
	var feather := func(l: float, w: float, key: String) -> String:
		var nm := "feather_%d_%d_%s" % [int(l * 100), int(w * 1000), key]
		if k.has_part(nm):
			return nm
		var p := k.piece(nm)
		var a := PackedVector3Array()
		var m := PackedVector3Array()
		var b := PackedVector3Array()
		for j in 9:
			var t := j / 8.0
			var ww := w * (0.35 + 0.65 * sin(minf(1.0, t * 1.6) * PI * 0.5)) * sqrt(maxf(0.0, 1.0 - pow(t, 5.0)))
			var bend := -0.10 * l * t * t
			a.append(Vector3(-ww * 0.42 + bend * 0.6, bend * 0.4, t * l))
			m.append(Vector3(bend * 0.6, 0.012 + bend * 0.4, t * l))
			b.append(Vector3(ww * 0.58 + bend * 0.6, bend * 0.4, t * l))
		p.sheet(key, [a, m, b], false, -1.0, true)
		return nm
	for s: float in [1.0, -1.0]:
		k.push(Transform3D(Basis.IDENTITY if s > 0.0 else Basis(Vector3.BACK, PI) * Basis(Vector3.UP, 0.0), Vector3.ZERO))
		# the arm: from the shoulder out and back
		var arm := PackedVector3Array([Vector3(0.18, 0, 0.25), Vector3(0.85, 0.06, 0.62), Vector3(1.55, 0.05, 0.38), Vector3(1.95, 0.02, 0.30)])
		k.tube("mu.wh", arm, [0.13, 0.11, 0.08, 0.03], 9)
		var rows := [[11, 0.95, 0.15, 0.25, 1.95, "mu.wh"], [12, 1.25, 0.17, 0.20, 1.60, "mu.cm"]]
		for i in 10:      # the ten long ones
			var t := i / 9.0
			var ang := lerpf(1.62, 0.55, t)
			k.put(feather.call(lerpf(1.35, 1.05, absf(t - 0.35)), 0.17, "mu.wh"), Transform3D(Basis(Vector3.UP, PI - ang), Vector3(lerpf(1.95, 1.60, t), 0.0 + 0.012 * i * s, lerpf(0.30, 0.36, t))))
		for r: Array in rows:
			for i in int(r[0]):
				var t := float(i) / (int(r[0]) - 1)
				var x := lerpf(float(r[3]), float(r[4]), t)
				k.put(feather.call(float(r[1]) * lerpf(0.8, 0.62, t), r[2], r[5]), Transform3D(Basis(Vector3.UP, PI - lerpf(-0.08, 0.42, t)), Vector3(x, (0.05 + 0.014 * (i % 2)) * s, 0.45 - 0.28 * absf(t - 0.45))))
		k.pop()
	for i in 9:
		k.put(feather.call(1.15, 0.16, "mu.wh"), Transform3D(Basis(Vector3.UP, PI + (i - 4) * 0.15), Vector3(0.02 * (i - 4), 0.02 * absf(i - 4), -0.55)))
	# the body, the neck laid along one shoulder, the head
	var spine := PackedVector3Array([Vector3(0, 0, -0.85), Vector3(0, 0.02, -0.45), Vector3(0, 0.03, 0.0), Vector3(0, 0.03, 0.40), Vector3(0.04, 0.04, 0.72), Vector3(0.16, 0.06, 1.05), Vector3(0.36, 0.08, 1.30), Vector3(0.60, 0.08, 1.42)])
	k.tube("mu.wh", spine, [0.05, 0.20, 0.27, 0.24, 0.13, 0.085, 0.075, 0.09], 14, true)
	k.ball("mu.wh", Vector3(0.66, 0.08, 1.43), 0.105, 14, 0.9)
	k.tube("gilt", PackedVector3Array([Vector3(0.74, 0.08, 1.44), Vector3(0.96, 0.06, 1.44), Vector3(1.06, 0.02, 1.42)]), [0.042, 0.026, 0.006], 8)
	k.ball("obs", Vector3(0.70, 0.15, 1.40), 0.018, 8)


# ------------------------------------------------------------------ the frozen garden (south-west): what will stand on the tables
## A pile of lake ice, every block sawn to what is in it, laid as a mason lays them, with straw in the joints; it is taken down from the top. West wall, then south wall, the lowest
## course first: [how high, [[how wide, [[plant, where between its sides (-1 to 1), how large], ...], what else is in it], ...]]. "air": what the lake breathed out, and nothing else.
## "petal:<colour>": some had already let go. "-": sent up
const COURSES := [
	[[1.26, [[1.34, [["treelily", -0.7, 1.0], ["treelily", 0.8, 0.74]], ""], [1.02, [["firelily", 0.0, 1.0]], "petal:8c1d16"], [1.30, [["lupin", -0.9, 1.0], ["salvia", 0.1, 1.0], ["lupin", 0.95, 0.9]], ""],
		[0.94, [["lobelia", 0.0, 1.0]], ""], [1.46, [["poppy", -0.9, 1.0], ["penst", 0.05, 1.0], ["poppy", 0.95, 0.9]], ""], [1.14, [["cornlily", -0.6, 1.0], ["cornlily", 0.8, 0.8]], ""]]],
	[1.06, [[0.92, [["aster", 0.0, 1.0]], ""], [1.22, [["orchid", -0.8, 1.0], ["orchid", 0.8, 0.86]], ""], [0.80, [], "air"], [1.26, [["daisy", -0.8, 1.0], ["daisy", 0.8, 0.92]], ""],
		[0.90, [["fireweed", 0.0, 1.0]], "petal:a8447c"], [1.34, [["spider", -0.6, 1.0], ["spider", 0.9, 0.72]], ""], [0.76, [["flag", 0.0, 1.0]], ""]]],
	[0.94, [[1.50, [], "-"], [1.05, [["osmanthus", 0.0, 1.0]], ""], [1.05, [["trumpet", -0.4, 1.0], ["trumpet", 0.9, 0.7]], ""], [1.05, [["snow", 0.0, 1.0]], ""],
		[1.10, [["poppy", -0.7, 1.0], ["aster", 0.9, 0.9]], ""], [1.45, [], "-"]]]],
	[[1.12, [[0.98, [["penst", -0.5, 1.0], ["penst", 0.9, 0.72]], ""], [1.36, [["orchid", -0.95, 1.0], ["trumpet", 0.1, 1.0], ["orchid", 0.95, 0.8]], ""], [0.84, [["cornlily", 0.0, 1.0]], ""],
		[1.22, [["daisy", -0.8, 1.0], ["daisy", 0.75, 0.9]], "petal:c9a43c"], [1.06, [], "air"], [1.74, [["aster", -0.95, 1.0], ["aster", -0.2, 0.84], ["flag", 0.45, 1.0], ["aster", 1.0, 0.94]], ""]]],
	[1.24, [[1.40, [["firelily", -0.6, 1.0], ["firelily", 0.8, 0.8]], ""], [1.30, [["poppy", -0.9, 1.0], ["poppy", 0.0, 1.12], ["poppy", 0.95, 0.9]], ""],
		[1.10, [["fireweed", -0.5, 1.0], ["fireweed", 0.8, 0.82]], "petal:a8447c"], [1.02, [["treelily", 0.0, 1.0]], ""], [1.18, [["spider", 0.0, 1.1]], ""],
		[1.20, [["lupin", -0.7, 1.0], ["salvia", 0.8, 1.0]], ""]]],
	[0.94, [[0.90, [], "-"], [1.16, [["snow", -0.6, 1.0], ["eve", 0.8, 1.0]], ""], [0.98, [["osmanthus", 0.0, 1.0]], ""], [1.32, [["penst", -0.8, 1.0], ["daisy", 0.8, 0.9]], ""],
		[0.86, [["saffron", 0.0, 1.3]], ""], [1.98, [], "-"]]]]]
const FACE_Z := 0.60      # how far the pile stands out from the wall


## one sawn face: o its lower left corner, r and u to its right and up, w by h metres. How large it is stands in the whole numbers of its UV, in centimetres (cd_block)
static func _sawn(k: Cd, o: Vector3, r: Vector3, u: Vector3, w: float, h: float) -> void:
	var b := k.buf("ice.b")
	var base: int = b.v.size()
	var N := (k.xf.basis * r.cross(u)).normalized()
	var T := (k.xf.basis * r).normalized()
	for q: Vector2 in [v2(0, 0), v2(1, 0), v2(1, 1), v2(0, 1)]:
		b.v.append(k.xf * (o + r * (w * q.x) + u * (h * q.y)))
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(v2(roundf(w * 100.0) + 0.001 + 0.998 * q.x, roundf(h * 100.0) + 0.999 - 0.998 * q.y))
	b.i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))


## what hangs out of a metre of joint
static func _chaff(k: Cd) -> String:
	if k.has_part("ice_chaff"):
		return "ice_chaff"
	var p := k.piece("ice_chaff", 16.0)
	var g := RandomNumberGenerator.new()
	g.seed = 733
	for j in 44:
		var a := Vector3(g.randf_range(-0.49, 0.49), g.randf_range(-0.005, 0.005), -0.03)
		var side := g.randf_range(-1.2, 1.2)
		var d := Vector3(sin(side), -0.15 * g.randf(), cos(side)) * g.randf_range(0.045, 0.105)
		p.tube("straw", PackedVector3Array([a, a + d, a + d * 1.5 + Vector3(0, -0.035 * g.randf(), 0)]), 0.0019, 3)
	return "ice_chaff"


## the breath of a lake, caught on its way up when it froze: white discs, one over the other
static func _air(k: Cd) -> String:
	if k.has_part("ice_air"):
		return "ice_air"
	var p := k.piece("ice_air", 40.0)
	var g := RandomNumberGenerator.new()
	g.seed = 911
	for c: Vector2 in [v2(-0.22, 0.04), v2(0.05, -0.09), v2(0.25, 0.07), v2(-0.05, 0.12)]:
		var y := g.randf_range(0.08, 0.26)
		while y < 0.90:
			var r := g.randf_range(0.014, 0.034) if g.randf() < 0.45 else g.randf_range(0.045, 0.085)
			var t := 0.005 + 0.10 * r
			p.lathe_at("snow", c + v2(g.randf_range(-0.014, 0.014), g.randf_range(-0.014, 0.014)), PackedVector2Array([v2(0.0, y - t * 0.5), v2(r * 0.84, y - t * 0.4), v2(r, y), v2(r * 0.78, y + t * 0.6), v2(0.0, y + t)]), 18)
			y += g.randf_range(0.035, 0.105)
	return "ice_air"


static func _petals(k: Cd, hue: String) -> String:
	var nm := "ice_petals_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var g := RandomNumberGenerator.new()
	g.seed = hash(hue)
	for j in 15:
		var at := Vector3(g.randf_range(-0.34, 0.34), g.randf_range(0.10, 0.86), g.randf_range(-0.10, 0.16))
		var turn := Basis(Vector3(g.randf() - 0.5, g.randf() - 0.5, g.randf() - 0.5).normalized(), g.randf() * TAU)
		var s := g.randf_range(0.022, 0.036)
		Parts.cloth(p, "mu.#" + hue, s, s * 1.5, 3, 4, func(u: float, v: float) -> Vector3:
			var wide := sin(PI * (0.10 + 0.80 * v)) * (u - 0.5) * s
			return at + turn * Vector3(wide, (0.5 - v) * s * 1.5, 0.30 * s * (4.0 * (u - 0.5) * (u - 0.5) + v * v)), false, true)
	return nm


## where the picture of a sheet of light begins: dx to the right of the frame's middle, dy over its foot
static func _lit_from(k: Cd, dx: float, dy: float) -> Vector2:
	return v2(dx - k.xf.origin.dot((k.xf.basis * Vector3.RIGHT).normalized()), k.xf.origin.y + dy)


## a plant caught in the ice: it stands on nothing. room: how high and wide a one there is place for; middle: where that room is (the frame's axes); up: which way it grew
static func _caught(z: Node3D, key: String, room: Vector2, deep: float, foot: Vector3, share: float, size: float, turn: float, lying := false) -> void:
	var card: Array = Plants.CARDS[key]
	var s := minf(minf((room.y - 0.12) / float(card[3]), (room.x - 0.10) / float(card[4])), 1.5) * size
	var free := maxf(0.0, room.x * 0.5 - 0.05 - float(card[4]) * s * 0.5)
	var flat := minf(1.0, (deep - 0.08) / (float(card[4]) * s))
	var up := 0.05 + maxf(0.0, room.y - 0.10 - float(card[3]) * s) * 0.42
	var g: RefCounted = z.grow()
	var at: Dictionary = g.at
	if not at.has(key + ".ice"):
		at[key + ".ice"] = []
	var b := Basis.from_scale(Vector3(s, s, s * flat)) * Basis(Vector3.UP, turn)
	var t := Transform3D(b, Vector3(share * free, up, 0.0))
	if lying:
		t = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO) * t
	(at[key + ".ice"] as Array).append((z.k.xf as Transform3D) * Transform3D(Basis.IDENTITY, foot) * t)


static func _garden(z: Node3D) -> void:
	var k: Cd = z.k
	var g := RandomNumberGenerator.new()
	g.seed = 1816
	for side in 2:
		# along the west wall, and round the corner along the south one
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-B - A - T, 0, B)) if side == 0 else Transform3D(Basis(Vector3.UP, PI), Vector3(-B, 0, B + A + T))
		k.push(fr)
		k.sb("blk", -3.66, 0.0, 0.0, 3.66, 0.34, 0.72, 0.0)
		var y := 0.34
		for c: Array in COURSES[side]:
			var h: float = c[0]
			var row: Array = c[1]
			var x := -3.6
			for i in row.size() + 1:
				# the joint on its left: what has grown between two of them, or a side that looks at nothing
				var left: bool = i > 0 and str(row[i - 1][2]) != "-"
				var here: bool = i < row.size() and str(row[i][2]) != "-"
				var z1 := FACE_Z - 0.035
				if left or here:
					k.quad("rime", Vector3(x, y, z1), Vector3(x, y, 0.06), Vector3(x, y + h, 0.06), Vector3(x, y + h, z1), Vector3.RIGHT)
				if left and not here:
					_sawn(k, Vector3(x + 0.006, y, z1), Vector3.FORWARD, Vector3.UP, z1 - 0.06, h)
				elif here and not left:
					_sawn(k, Vector3(x - 0.006, y, 0.06), Vector3.BACK, Vector3.UP, z1 - 0.06, h)
				if i == row.size():
					break
				var w: float = row[i][0]
				if here:
					var out := FACE_Z + g.randf_range(-0.026, 0.022)
					_sawn(k, Vector3(x + 0.007, y + 0.010, out), Vector3.RIGHT, Vector3.UP, w - 0.014, h - 0.016)
					_sawn(k, Vector3(x + 0.007, y + h - 0.006, out), Vector3.RIGHT, Vector3.FORWARD, w - 0.014, out - 0.06)
					# (no two stand out equally far: what one sees of its cheeks and of its foot)
					var past := out - z1 + 0.02
					_sawn(k, Vector3(x + 0.007, y + 0.010, out - past), Vector3.BACK, Vector3.UP, past, h - 0.016)
					_sawn(k, Vector3(x + w - 0.007, y + 0.010, out), Vector3.FORWARD, Vector3.UP, past, h - 0.016)
					_sawn(k, Vector3(x + 0.007, y + 0.010, out - past), Vector3.RIGHT, Vector3.BACK, w - 0.014, past)
					k.plate("ph.ice", Cd.rect2(x + 0.01, y + 0.01, x + w - 0.01, y + h - 0.01), 0.05, {"uo": _lit_from(k, 0.55, 0.10)})
					var bed := PackedVector2Array([v2(x, 0.05), v2(x + w, 0.05), v2(x + w, z1), v2(x, z1)])
					k.flat("straw", bed, y + 0.008)
					k.flat("rime", bed, y + h - 0.008)
					k.put(_chaff(k), Transform3D(Basis.from_scale(Vector3(w, 1, 1)), Vector3(x + w * 0.5, y + 0.004, FACE_Z - 0.01)))
					var mid := Vector3(x + w * 0.5, y, 0.33)
					for q: Array in row[i][1]:
						_caught(z, q[0], v2(w, h), z1 - 0.06, mid, q[1], q[2], g.randf_range(-0.5, 0.5))
					var more: String = row[i][2]
					if more == "air":
						k.put(_air(k), Transform3D(Basis.from_scale(Vector3(w, h, 1.0)), mid))
					elif more.begins_with("petal:"):
						k.put(_petals(k, more.substr(6)), Transform3D(Basis.from_scale(Vector3(w, h, 1.0)), mid))
				x += w
			y += h
		k.pop()
		var o := fr * Vector3(0, 2.0, 0.9)
		z.area(o, fr.basis.z, 6.8, 3.2, Color(0.70, 0.90, 1.0), 0.20, 9.0, {"gi": 1.2, "fog": 0.5, "spec": 0.4, "name": "Frozen"})
		z.area(fr * Vector3(0, 2.0, 0.08), fr.basis.z, 6.8, 3.2, Color(0.92, 0.97, 1.0), 1.2, 1.4, {"gi": 0.0, "fog": 0.0, "spec": 0.2, "name": "Behind"})
	# a sledge with two of them roped to it, on their way up
	k.push(Transform3D(Basis(Vector3.UP, 0.75), Vector3(-B + 0.8, 0, B - 0.6)))
	_sledge(k)
	for j in 2:
		var x0 := -0.90 if j == 0 else 0.03
		var x1 := x0 + 0.87
		var y0 := 0.262
		var y1 := y0 + (0.42 if j == 0 else 0.39)
		var z0 := -0.66
		var z1 := 0.66 + 0.05 * j
		k.flat("straw", Cd.rect2(x0 - 0.02, z0 - 0.03, x1 + 0.02, z1 + 0.03), y0)
		_sawn(k, Vector3(x0, y0, z1), Vector3.RIGHT, Vector3.UP, x1 - x0, y1 - y0)
		_sawn(k, Vector3(x1, y0, z0), Vector3.LEFT, Vector3.UP, x1 - x0, y1 - y0)
		_sawn(k, Vector3(x1, y0, z1), Vector3.FORWARD, Vector3.UP, z1 - z0, y1 - y0)
		_sawn(k, Vector3(x0, y0, z0), Vector3.BACK, Vector3.UP, z1 - z0, y1 - y0)
		_sawn(k, Vector3(x0, y1, z1), Vector3.RIGHT, Vector3.FORWARD, x1 - x0, z1 - z0)
		_caught(z, ["treelily", "firelily"][j], v2(x1 - x0, z1 - z0), y1 - y0, Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, z1), 0.0, 1.0, 0.3, true)
		k.put(_chaff(k), Transform3D(Basis.from_scale(Vector3(x1 - x0, 1, 1)), Vector3((x0 + x1) * 0.5, y0 + 0.004, z1 + 0.02)))
	for q: float in [-0.34, 0.33]:
		k.tube("rope", PackedVector3Array([Vector3(-0.965, 0.12, q), Vector3(-0.955, 0.24, q), Vector3(-0.922, 0.672, q + 0.01), Vector3(-0.88, 0.694, q + 0.01), Vector3(-0.46, 0.696, q + 0.02), Vector3(-0.04, 0.692, q + 0.02),
			Vector3(0.05, 0.664, q + 0.01), Vector3(0.46, 0.666, q), Vector3(0.88, 0.664, q), Vector3(0.922, 0.640, q), Vector3(0.955, 0.24, q), Vector3(0.965, 0.12, q)]), 0.011, 7)
	k.pop()
	z.thing({"id": "ice.garden", "p": Vector3(-B - 3.2, 1.5, B + 0.4), "kind": "look", "reach": 3.0})


static func _sledge(k: Cd) -> void:
	for s: float in [-0.8, 0.8]:
		k.tube("beam", PackedVector3Array([Vector3(s, 0.06, 0.9), Vector3(s, 0.05, -0.8), Vector3(s, 0.14, -1.1), Vector3(s, 0.34, -1.25)]), 0.05, 8)
	for j in 7:
		k.bx("plank", -0.95, 0.20, -0.85 + 0.26 * j, 0.95, 0.25, -0.65 + 0.26 * j, 0.006)
	for s: float in [-0.8, 0.8]:
		for q: float in [-0.6, 0.0, 0.6]:
			k.bx("beam", s - 0.04, 0.08, q - 0.04, s + 0.04, 0.20, q + 0.04, 0.0)
	k.sol_box(-0.95, 0.0, -0.9, 0.95, 0.68, 0.95)


# ------------------------------------------------------------------ the wind (north-west)
static func _wind(z: Node3D) -> void:
	var k: Cd = z.k
	for side in 2:
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-B - A - T, 0, -B)) if side == 0 else Transform3D(Basis.IDENTITY, Vector3(-B, 0, -B - A - T))
		k.push(fr)
		# the mouth of the tower's shaft: a stone frame, brick going away into the dark, bars, and strips of white silk that never hang down
		k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.9, 0)))
		k.rule("hoar", PackedVector3Array([Vector3(-2.6, 0, 0), Vector3(2.6, 0, 0), Vector3(2.6, 3.3, 0), Vector3(-2.6, 3.3, 0)]), PackedVector3Array([Vector3(-1.9, 0.4, -4.0), Vector3(1.9, 0.4, -4.0), Vector3(1.9, 2.9, -4.0), Vector3(-1.9, 2.9, -4.0)]), 1.0, true)
		k.quad("void", Vector3(-1.9, 0.4, -4.0), Vector3(1.9, 0.4, -4.0), Vector3(1.9, 2.9, -4.0), Vector3(-1.9, 2.9, -4.0), Vector3(0, 0, 1))
		for q: Array in [[Vector3(0, 3.62, -2.1), Vector3(6.0, 0.3, 4.8)], [Vector3(0, 1.7, -4.3), Vector3(6.0, 4.2, 0.3)], [Vector3(-2.85, 1.7, -2.1), Vector3(0.3, 4.2, 4.8)], [Vector3(2.85, 1.7, -2.1), Vector3(0.3, 4.2, 4.8)]]:
			z.cast_only.append([k.xf * Transform3D(Basis.IDENTITY, q[0]), q[1]])      # (there is earth on every side of it)
		k.mould("blk", PackedVector2Array([v2(-2.72, -0.12), v2(2.72, -0.12), v2(2.72, 3.42), v2(-2.72, 3.42)]), Cd.prof_flat(0.0, 0.26, 0.10, 0.02), true)
		for j in 9:
			var x := -2.2 + 0.55 * j
			k.tube("iron", PackedVector3Array([Vector3(x, 0.0, -0.12), Vector3(x, 3.3, -0.12)]), 0.024, 6)
		for j in 3:
			k.tube("iron", PackedVector3Array([Vector3(-2.6, 0.82 + 0.82 * j, -0.12), Vector3(2.6, 0.82 + 0.82 * j, -0.12)]), 0.018, 6)
		var rng := RandomNumberGenerator.new()
		rng.seed = 300 + side
		for j in 19:
			var x := rng.randf_range(-2.3, 2.3)
			var y := rng.randf_range(0.7, 3.1)
			var l := rng.randf_range(1.5, 3.4)
			var ph := rng.randf() * TAU
			var key_r := "silk.wind" if j % 4 else "silk.wind.c"
			Parts.cloth(k, key_r, 0.09, l, 2, 18, func(u: float, t: float) -> Vector3:
				var p := Vector3(x + 0.16 * sin(t * 5.0 + ph) * t, y - 0.42 * t * t * l * 0.5 + 0.10 * sin(t * 9.0 + ph) * t, -0.10 + t * l)
				var w := 0.045 * (1.0 - 0.4 * t)
				var tw := t * 2.6 * sin(ph)
				return p + Vector3(cos(tw), sin(tw), 0) * (w * (2.0 * u - 1.0)), false, false)
		if side == 0:      # and one that is not white, and not silk
			var hk := Cd.new()
			hk.put(House.blown(hk), Transform3D.IDENTITY)
			var hnode: Node3D = z.mover("BlownHair", hk, fr * Transform3D(Basis.IDENTITY, Vector3(-0.31, 1.703, -0.094)), false)
			var hbase := hnode.basis
			var ht := [0.0]
			z.tick(func(dt: float) -> void:
				ht[0] = float(ht[0]) + dt
				if is_instance_valid(hnode):
					var tt := float(ht[0])
					hnode.basis = hbase * Basis.from_euler(Vector3(-0.055 * sin(tt * 4.6) - 0.025 * sin(tt * 9.3), 0.045 * sin(tt * 3.7 + 0.8), 0.035 * cos(tt * 5.4))))
			k.tube("hair", PackedVector3Array([Vector3(-0.31, 0.803, -0.094), Vector3(-0.306, 0.846, -0.110), Vector3(-0.302, 0.844, -0.136), Vector3(-0.306, 0.800, -0.146), Vector3(-0.31, 0.794, -0.110), Vector3(-0.31, 0.803, -0.094)]), 0.0085, 6)
			z.thing({"id": "ice.hair", "p": fr * Vector3(-0.31, 1.58, 0.05), "kind": "look", "reach": 2.3})
		# ice on its upper lip
		for j in 34:
			_icicle(k, Vector3(-2.55 + 5.1 * j / 33.0, 3.30, 0.0), rng.randf_range(0.10, 0.62))
		k.pop()
		k.pop()
		z.omni(fr * Vector3(0.0, 2.3, -1.6), DEEP, 2.6, 5.5, {"gi": 1.0, "fog": 1.2, "spec": 0.0})
	# two shelves of snow from the high ground, for the sherbet
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.25), Vector3(-B - 3.1, 0, -B - 3.1)))
	k.sb("plank", -1.1, 0.0, -0.7, 1.1, 0.75, 0.7, 0.0, "t")
	k.lathe("snow", PackedVector2Array([v2(1.15, 0.66), v2(0.95, 0.86), v2(0.6, 1.06), v2(0.25, 1.18), v2(0.0, 1.2)]), 20)
	k.tube("maho", PackedVector3Array([Vector3(0.45, 0.9, 0.35), Vector3(0.95, 2.0, 0.95)]), 0.02, 6)
	k.pop()
	z.thing({"id": "ice.wind", "p": Vector3(-B - 2.6, 1.6, -B + 0.4), "kind": "look", "reach": 3.0})


static func _icicle(k: Cd, p: Vector3, l: float) -> void:
	if not k.has_part("icicle"):
		var q := k.piece("icicle", 26.0)
		q.lathe("ice.w", PackedVector2Array([v2(0.0, -1.0), v2(0.10, -0.93), v2(0.32, -0.62), v2(0.62, -0.30), v2(1.0, 0.0)]), 7)
	k.put("icicle", Transform3D(Basis.from_scale(Vector3(0.014 + l * 0.05, l, 0.014 + l * 0.05)), p))


# ------------------------------------------------------------------ the sherbet makers (north-east)
static func _sherbet(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(B, -B)
	# eight syrups in glass, a lamp behind them: the eight colours, and each of them tastes of something
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, -B - A - T)))
	k.sb("zell", -3.3, 0.0, 0.0, 3.3, 0.86, 0.66, 0.0)
	k.bx("cal", -3.36, 0.86, -0.02, 3.36, 0.93, 0.72, 0.008)
	for y: float in [1.42, 2.36]:
		k.bx("plank", -3.2, y, 0.0, 3.2, y + 0.05, 0.40, 0.006)
		for x: float in [-3.12, -2.4, -0.8, 0.8, 2.4, 3.12]:      # on iron knees, that go out from an upright bar and curl under its edge
			var l := PackedVector3Array()
			for i in 13:
				var a := PI * 0.5 * i / 12.0
				l.append(Vector3(x, y - 0.262 + 0.250 * sin(a), 0.036 + 0.290 * (1.0 - cos(a))))
			for i in 9:
				var a := TAU * 0.72 * i / 8.0
				l.append(Vector3(x, y - 0.040 + 0.028 * cos(a), 0.330 + 0.024 * sin(a) * (1.0 - 0.06 * i)))
			k.tube("iron", l, 0.0065, 7, true)
	for x: float in [-3.12, -2.4, -0.8, 0.8, 2.4, 3.12]:
		k.bx("iron", x - 0.013, 0.93, 0.022, x + 0.013, 2.36, 0.034, 0.002, "n")
	k.plate("ph.syr", Cd.rect2(-3.15, 1.0, 3.15, 3.3), 0.02, {"uo": _lit_from(k, 0.0, 0.27)})
	for j in 8:
		_syrup(k, j, Vector3(-2.8 + 0.8 * j, 1.47, 0.20))
	# and over them what is needed with them: beakers, sugar in its blue paper, silver, and what has been laid down in syrup itself
	var cup := k.piece("beaker", 40.0)
	k.shadeless("beaker")
	cup.lathe("ph.gl", PackedVector2Array([v2(0.0, 0.0), v2(0.031, 0.0), v2(0.034, 0.010), v2(0.041, 0.112), v2(0.0415, 0.117), v2(0.039, 0.112)]), 14)
	var loaf := k.piece("syrloaf", 40.0)
	loaf.lathe("pp.#22395c", PackedVector2Array([v2(0.0, 0.0), v2(0.080, 0.0), v2(0.082, 0.008), v2(0.052, 0.205), v2(0.056, 0.212), v2(0.050, 0.214)]), 16)
	loaf.lathe("sugar", PackedVector2Array([v2(0.049, 0.205), v2(0.030, 0.318), v2(0.018, 0.338), v2(0.0, 0.344)]), 16)
	for q: Array in [[-2.84, 5, 3], [2.30, 6, 3], [0.86, 4, 2]]:
		for i in int(q[1]):
			for l in int(q[2]):
				if l > 0 and (i * 3 + l * 5) % 7 == 1:
					continue
				k.put("beaker", Transform3D(Basis.IDENTITY, Vector3(float(q[0]) + 0.098 * i, 2.41, 0.32 - 0.10 * l)))
	for i in 6:
		k.put("syrloaf", Transform3D(Basis(Vector3.UP, i * 2.1), Vector3(-0.98 + 0.185 * i + 0.012 * sin(i * 5.0), 2.41, 0.19 + 0.03 * sin(i * 3.0))))
	for q: Array in [[-2.06, "ph.j1", 0.74], [-1.70, "ph.j0", 0.62], [-1.36, "ph.j2", 0.80], [1.52, "ph.j6", 0.70], [1.88, "ph.j3", 0.58]]:
		_jar(k, str(q[1]), float(q[2]), Vector3(q[0], 2.41, 0.21))
	for i in 5:      # (bowls, one in the other)
		k.lathe_at("silv", v2(0.44, 0.21), PackedVector2Array([v2(0.0, 2.418 + 0.016 * i), v2(0.045, 2.410 + 0.016 * i), v2(0.094, 2.446 + 0.016 * i), v2(0.112, 2.482 + 0.016 * i), v2(0.115, 2.483 + 0.016 * i), v2(0.108, 2.478 + 0.016 * i)]), 22)
	for j in 7:
		k.put(Parts.cup(k, "silv", 0.11), Transform3D(Basis.IDENTITY, Vector3(-2.7 + 0.32 * j, 0.93, 0.5)))
	k.put(Parts.dish(k, "fruit", 0.34, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(1.2, 0.93, 0.36)))
	k.put(Parts.dish(k, "melon", 0.30, "silv"), Transform3D(Basis.IDENTITY, Vector3(2.2, 0.93, 0.36)))
	k.pop()
	z.area(Vector3(c.x, 2.2, -B - A - T + 0.45), Vector3(0, 0, 1), 6.0, 2.2, Color(0.95, 0.82, 0.86), 0.24, 6.0, {"gi": 1.2, "fog": 0.4, "spec": 0.4})
	# the freezing tubs: copper in wood, ice and salt between, a crank on top
	for q: Array in [[-1.9, 0.3], [0.1, -0.5], [2.0, 0.4]]:
		k.push(Transform3D(Basis(Vector3.UP, float(q[0]) * 2.0), Vector3(c.x + float(q[0]), 0, c.y + float(q[1]))))
		k.lathe("beam", PackedVector2Array([v2(0.40, 0.0), v2(0.46, 0.60), v2(0.42, 0.60), v2(0.40, 0.5)]), 20)
		for y: float in [0.12, 0.46]:
			k.lathe("iron", PackedVector2Array([v2(0.412 + 0.05 * y / 0.6, y), v2(0.425 + 0.05 * y / 0.6, y + 0.02), v2(0.417 + 0.05 * y / 0.6, y + 0.05)]), 20)
		k.lathe("snow", PackedVector2Array([v2(0.42, 0.53), v2(0.36, 0.58), v2(0.24, 0.585)]), 20)
		k.lathe("copr", PackedVector2Array([v2(0.24, 0.5), v2(0.24, 0.80), v2(0.255, 0.82), v2(0.24, 0.85), v2(0.12, 0.90), v2(0.0, 0.92)]), 24)
		k.tube("iron", PackedVector3Array([Vector3(0, 0.90, 0), Vector3(0, 1.04, 0), Vector3(0.24, 1.04, 0), Vector3(0.24, 1.20, 0)]), 0.014, 6)
		k.ball("beam", Vector3(0.24, 1.24, 0), 0.045, 10)
		k.sol_cyl(Vector3.ZERO, 0.46, 0.92)
		k.pop()
	z.prop("xanadu_court_sorbet_table", Vector3(c.x + 3.2, 0.0, c.y + 1.4), -PI * 0.5)
	Rooms.furnish(z, {"c": c, "y": 0.0}, [["xanadu_common_stool", -1.0, 1.0, 30.0], ["xanadu_common_stool", 1.0, 0.5, -40.0]])
	z.omni(Vector3(c.x, 3.4, c.y), WARM, 0.75, 6.0, {"shadow": true, "cube": true, "size": 0.05, "gi": 1.0, "fog": 0.5})
	k.put(Parts.bowl_lamp(k, 0.30, 5.0, "al.o", "silv"), Transform3D(Basis.IDENTITY, Vector3(c.x, 8.9, c.y)))
	z.thing({"id": "ice.syrups", "p": Vector3(c.x, 1.5, -B - 3.9), "kind": "take", "reach": 2.6})


## one of the eight, in glass from the coast, of which no two are of a size: a foot turned of elm, the syrup up to where they have got with it, over it only glass; wood in its neck,
## and on a string the tag that says which it is, in dots, for the lamp behind them makes the first and the second look alike
static func _syrup(k: Cd, j: int, at: Vector3) -> void:
	var forms: Array = [
		[[0.0, 0.0], [0.115, 0.0], [0.160, 0.030], [0.192, 0.095], [0.196, 0.165], [0.172, 0.236], [0.116, 0.300], [0.062, 0.352], [0.046, 0.400], [0.044, 0.482], [0.050, 0.506], [0.062, 0.516], [0.062, 0.532], [0.046, 0.536]],
		[[0.0, 0.0], [0.120, 0.0], [0.133, 0.014], [0.138, 0.120], [0.136, 0.300], [0.122, 0.356], [0.080, 0.396], [0.049, 0.424], [0.045, 0.500], [0.050, 0.524], [0.062, 0.534], [0.062, 0.550], [0.046, 0.554]],
		[[0.0, 0.0], [0.118, 0.0], [0.166, 0.040], [0.178, 0.110], [0.150, 0.186], [0.092, 0.232], [0.103, 0.262], [0.120, 0.312], [0.104, 0.364], [0.058, 0.402], [0.043, 0.440], [0.042, 0.500], [0.048, 0.522], [0.060, 0.532], [0.060, 0.546], [0.044, 0.550]],
		[[0.0, 0.0], [0.126, 0.0], [0.164, 0.050], [0.172, 0.130], [0.152, 0.226], [0.108, 0.316], [0.066, 0.396], [0.047, 0.468], [0.045, 0.520], [0.050, 0.540], [0.062, 0.550], [0.062, 0.564], [0.046, 0.568]]]
	var up: float = [0.205, 0.312, 0.300, 0.150, 0.236, 0.176, 0.344, 0.262][j]
	var s: float = [1.0, 1.06, 1.12, 1.04, 0.94, 1.0, 1.03, 1.10][j]
	var l: Array = forms[[0, 1, 3, 2, 0, 3, 1, 2][j]]
	var low := PackedVector2Array()
	var high := PackedVector2Array()
	for i in l.size():
		var p := v2(l[i][0], l[i][1])
		if p.y <= up:
			low.append(p)
			continue
		if high.is_empty():
			var q := v2(l[i - 1][0], l[i - 1][1])
			var m := q.lerp(p, (up - q.y) / maxf(p.y - q.y, 1e-4))
			low.append(m)
			high.append(m)
		high.append(p)
	var top: float = l[-1][1]
	k.push(Transform3D(Basis(Vector3.UP, j * 0.9).scaled(Vector3.ONE * s), at + Vector3(0, 0.016, 0)))
	k.lathe("ph.s%d" % j, low, 26)
	k.lathe("ph.gl", high, 26)
	Parts.turn(k, "elm.g", [[0.0, -0.016 / s], [0.128, -0.016 / s], [0.136, -0.010], [0.132, 0.010], [0.112, 0.012]], 24)
	Parts.turn(k, "elm.g" if j % 3 else "oak.d", [[0.043, top - 0.030], [0.043, top + 0.004], [0.058, top + 0.010], [0.056, top + 0.024], [0.026, top + 0.034], [0.022, top + 0.048], [0.030, top + 0.062], [0.024, top + 0.078], [0.0, top + 0.082]], 16)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, 0.25 * sin(j * 2.3)), at + Vector3(0, 0.016, 0)))
	var y := (float(l[-6][1]) + 0.014) * s
	var ring := PackedVector3Array()
	for i in 13:
		ring.append(Vector3(cos(TAU * i / 12.0) * 0.050 * s, y, sin(TAU * i / 12.0) * 0.050 * s))
	k.tube("hay", ring, 0.0022, 5)
	k.tube("hay", PackedVector3Array([Vector3(0.0, y, 0.050 * s), Vector3(0.004, y - 0.030, 0.090), Vector3(0.0, y - 0.062, 0.152 if j % 2 == 0 else 0.128)]), 0.0014, 4)
	var o := Vector3(0.0, y - 0.092, 0.160 if j % 2 == 0 else 0.140) + Vector3(0, 0, 0.030)
	k.bx("parch", o.x - 0.019, o.y - 0.034, o.z, o.x + 0.019, o.y + 0.030, o.z + 0.0012, 0.0)
	for i in j + 1:
		k.bx("noir", o.x - 0.0125 + 0.0125 * (i % 3) - 0.0030, o.y + 0.010 - 0.016 * (i / 3) - 0.0030, o.z + 0.0012, o.x - 0.0125 + 0.0125 * (i % 3) + 0.0030, o.y + 0.010 - 0.016 * (i / 3) + 0.0030, o.z + 0.0016, 0.0)
	k.pop()


## a wide jar with a wooden lid, and in it something that has lain in syrup since the summer
static func _jar(k: Cd, key: String, full: float, at: Vector3) -> void:
	var h := 0.30
	k.push(Transform3D(Basis.IDENTITY, at))
	k.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(0.104, 0.0), v2(0.116, 0.016), v2(0.118, h * full)]), 24)
	k.lathe("ph.gl", PackedVector2Array([v2(0.118, h * full), v2(0.117, h * 0.94), v2(0.106, h)]), 24)
	Parts.turn(k, "oak.d", [[0.108, h - 0.006], [0.120, h], [0.120, h + 0.016], [0.034, h + 0.022], [0.026, h + 0.034], [0.034, h + 0.052], [0.0, h + 0.058]], 20)
	k.pop()


# ------------------------------------------------------------------ the carvers (south-east)
static func _carvers(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(B, B)
	# finished: they wait along the wall on black blocks, a lamp behind
	var shows: Array = [[Regalia.peacock(k, "ice.w", "ice"), 0.9, -2.7, 0.3], [Parts.chorten(k, 1.5, "ice.w", "ice"), 1.0, -0.9, 0.0], [Parts.glyptodont(k, 1.5, "ice", "ice.w", "ice.w"), 1.0, 1.1, 0.5], [Parts.chorten(k, 1.1, "ice", "ice.w"), 1.0, 2.8, 0.0]]
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x, 0, B + A + T)))
	k.plate("ph.ice", Cd.rect2(-3.3, 0.7, 3.3, 3.5), 0.02, {"uo": _lit_from(k, 0.55, 0.42)})
	for q: Array in shows:
		k.sb("blk", float(q[2]) - 0.62, 0.0, 0.05, float(q[2]) + 0.62, 0.62, 1.15, 0.01)
		k.put(str(q[0]), Transform3D(Basis(Vector3.UP, float(q[3])).scaled(Vector3.ONE * float(q[1])), Vector3(q[2], 0.62, 0.62)))
	k.pop()
	z.area(Vector3(c.x, 2.0, B + A + T - 0.1), Vector3(0, 0, -1), 6.4, 2.6, Color(0.76, 0.92, 1.0), 0.26, 6.0, {"gi": 1.2, "fog": 0.4, "spec": 0.6})
	# under the chisel: a great block with half a glyptodont out of it, on a sledge; chips everywhere
	k.push(Transform3D(Basis(Vector3.UP, 0.55), Vector3(c.x - 0.4, 0, c.y - 0.5)))
	_sledge(k)
	k.put(Parts.glyptodont(k, 2.0, "ice.w", "ice", "ice.w"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-0.1, 0.26, 0.0)))
	k.bx("ice", -1.05, 0.25, -0.62, -0.05, 1.12, 0.62, 0.03)
	k.sol_box(-1.1, 0.0, -0.8, 1.1, 1.2, 0.8)
	k.pop()
	var rng := RandomNumberGenerator.new()
	rng.seed = 18
	for j in 90:
		var a := rng.randf() * TAU
		var r := 0.9 + 1.9 * pow(rng.randf(), 1.6)
		var s := rng.randf_range(0.015, 0.06)
		k.push(Transform3D(Basis(Vector3.UP, a * 3.0) * Basis(Vector3.RIGHT, rng.randf_range(-0.5, 0.5)), Vector3(c.x - 0.4 + cos(a) * r, s * 0.3, c.y - 0.5 + sin(a) * r)))
		k.bx("ice.w", -s, -s * 0.5, -s * 0.6, s, s * 0.5, s * 0.6, 0.0)
		k.pop()
	Rooms.furnish(z, {"c": c, "y": 0.0}, [["xanadu_common_workbench", 3.5, -1.2, -90.0], ["xanadu_common_tool_rack", 4.2, 1.6, -90.0], ["xanadu_common_stool", 1.8, -0.4, 20.0]])
	# the lamp over the bench: an arm of iron, and as little fire as one can carve by
	k.tube("iron", PackedVector3Array([Vector3(B + A + T, 2.62, c.y - 1.2), Vector3(B + A + T - 0.5, 2.66, c.y - 1.2), Vector3(B + A + T - 1.42, 2.60, c.y - 1.2)]), [0.017, 0.014, 0.010], 8, true)
	k.tube("iron", PackedVector3Array([Vector3(B + A + T, 2.20, c.y - 1.2), Vector3(B + A + T - 0.34, 2.38, c.y - 1.2), Vector3(B + A + T - 0.80, 2.63, c.y - 1.2)]), 0.009, 6)
	k.bx("iron", B + A + T - 0.012, 2.10, c.y - 1.235, B + A + T, 2.72, c.y - 1.165, 0.003)
	k.put(Parts.horn_lamp(k, 1.0, 0.44), Transform3D(Basis.IDENTITY, Vector3(B + A + T - 1.40, 2.60, c.y - 1.2)))
	z.omni(Vector3(B + A + T - 1.40, 1.86, c.y - 1.2), WARM, 0.62, 4.6, {"size": 0.04, "gi": 1.0, "fog": 0.4})
	k.put(Parts.bowl_lamp(k, 0.30, 5.0, "al.o", "silv"), Transform3D(Basis.IDENTITY, Vector3(c.x, 8.9, c.y)))
	z.omni(Vector3(c.x, 3.4, c.y), WARM, 0.75, 6.0, {"shadow": true, "cube": true, "size": 0.05, "gi": 1.0, "fog": 0.5})
	z.thing({"id": "ice.carving", "p": Vector3(c.x - 0.6, 1.1, c.y - 0.6), "kind": "look", "reach": 2.6})


# ------------------------------------------------------------------ by the door: whoever comes down is lent a coat
static func _coats(z: Node3D) -> void:
	var k: Cd = z.k
	for s: float in [-1.0, 1.0]:
		var rail := Vector3(B + A + T - 0.40, 1.98, 3.0 * s)
		k.tube("iron", PackedVector3Array([rail + Vector3(0, 0, -1.12), rail + Vector3(0, 0, 1.12)]), 0.014, 8, true)
		for e: float in [-1.0, 1.0]:
			k.tube("iron", PackedVector3Array([rail + Vector3(0.40, 0.06, e), rail + Vector3(0.04, 0.06, e), rail + Vector3(0, 0, e)]), 0.011, 6)
		for j in 6:      # (sheepskin with the wool turned in: one size)
			k.put(Craft.robe(k, ["wo.#5a4431", "wo.#3f342a", "wo.#6a5239"][(j * 2 + int(s > 0.0)) % 3], "wo.#bdb196", 1.36), Transform3D(Basis(Vector3.UP, 0.10 * sin(j * 2.3 + s)).scaled_local(Vector3(1.0, 1.0, 1.35)), rail + Vector3(0, -0.02, -0.92 + 0.368 * j)))
		k.sb("plank", B + A + T - 0.62, 0.0, 3.0 * s - 1.1, B + A + T - 0.05, 0.44, 3.0 * s + 1.1, 0.006)
		for j in 4:
			k.put(Sets.boots(k, ["le.#2a1f16", "le.#3d2c1d", "le.#1e1915", "le.#4a3522"][j]), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(B + A + T - 0.95, 0.0, 3.0 * s - 0.75 + 0.5 * j)))
		k.put(Parts.arm_lamp(k, "g.oil", "brass"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(B + A + T, 2.3, 1.45 * s)))
	z.omni(Vector3(B + 3.2, 2.6, 0.0), WARM, 0.55, 5.0, {"gi": 1.0, "fog": 0.5})
	z.thing({"id": "ice.coats", "p": Vector3(B + 4.6, 1.3, 3.0), "kind": "use", "reach": 2.2})
	# ice on the ribs nearest the pits
	var rng := RandomNumberGenerator.new()
	rng.seed = 64
	for f: Array in FALLS:
		for q in 4:
			var d := Vector3(0, 0, -1).rotated(Vector3.UP, PI * 0.5 * q)
			var t := Vector3(d.z, 0, -d.x)
			var l := Cd.outline("persian", 8.1, SP + 3.75, 12)
			for j in 40:
				var x := -3.7 + 7.4 * j / 39.0 + rng.randf_range(-0.06, 0.06)
				var y := 0.0
				for i in l.size() - 1:
					if (l[i].x - x) * (l[i + 1].x - x) <= 0.0 and absf(l[i].x - l[i + 1].x) > 1e-6:
						y = maxf(y, lerpf(l[i].y, l[i + 1].y, (x - l[i].x) / (l[i + 1].x - l[i].x)))
				if y < 2.9 or rng.randf() < 0.25:
					continue
				_icicle(k, Vector3(f[0], 0, f[1]) + d * (A + 0.05 + rng.randf() * 0.2) + t * x + Vector3(0, y + 0.01, 0), rng.randf_range(0.06, 0.5) * rng.randf_range(0.5, 1.0))


# ------------------------------------------------------------------ the cold passage
static func _neck(z: Node3D) -> void:
	var k: Cd = z.k
	# the stripes of the stair go on: ribs of black stone, and between them slabs of ice with a lamp behind each
	var x0 := 16.56      # (from the end of the one door's reveal to the end of the other's)
	var x1 := 30.085
	var n := 13
	var b := (x1 - x0) / (n * 2 + 1)
	var l := Cd.outline("persian", 3.0, 3.1, 9)
	for j in n * 2 + 1:
		var a := x0 + b * j
		var ice := j % 2 == 1
		var line := Cd.grow(l, 0.0 if ice else -0.10, false)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, 0)))
		k.rule("ice.w" if ice else "blk", Cd.up3(line, a + b), Cd.up3(line, a), -1.0, false)
		if not ice:      # (the rib's two sides)
			var g := Cd.grow(l, 0.05, false)
			for e: float in [a, a + b]:
				for i in line.size() - 1:
					k.quad("blk", Vector3(line[i].x, line[i].y, e), Vector3(line[i + 1].x, line[i + 1].y, e), Vector3(g[i + 1].x, g[i + 1].y, e), Vector3(g[i].x, g[i].y, e), Vector3(0, 0, -1.0 if e == a else 1.0))
		k.pop()
		k.flat("hoar.f" if ice else "blk", Cd.rect2(a, -1.5, a + b, 1.5), 0.0)
	for e in 2:      # (and at either end a wall of the black stone round a door that is narrower than the passage)
		k.push(Transform3D(Basis(Vector3.UP, PI * (0.5 if e == 0 else -0.5)), Vector3(x0 + 0.01 if e == 0 else x1 - 0.01, 0, 0)))
		k._ring("blk", Cd.grow(l, 0.05, false), Cd.outline("persian", 1.6, 2.6, 9), 0.0, false)
		k.pop()
	k.sol_floor(Cd.rect2(15.9, -1.6, 31.0, 1.6), 0.0, 0.5)
	for s: float in [-1.0, 1.0]:
		k.sol_box(16.4, 0.0, minf(1.42 * s, 1.9 * s), 30.6, 3.2, maxf(1.42 * s, 1.9 * s))
	k.sol_box(16.4, 2.9, -1.6, 30.6, 3.4, 1.6)
	for x: float in [18.6, 22.0, 25.4, 28.8]:
		z.omni(Vector3(x, 1.7, 0.0), Color(0.62, 0.86, 1.0), 0.45, 4.4, {"gi": 1.0, "fog": 0.5})
	k.flat("mist.1", PackedVector2Array([v2(17.0, -1.5), v2(17.0, 1.5), v2(21.0, 1.5), v2(21.0, -1.5)]), 0.12)
	z.probe(Vector3(23.8, 1.6, 0), Vector3(14.0, 3.6, 3.4), {"box": true, "interior": true, "off": Vector3(0, 0, 0)})
	z.bounce(Vector3(23.8, 1.6, 0.0), Vector3(14.6, 4.0, 4.0), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})


# ------------------------------------------------------------------ the foot of the black stair
static func _foot(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector2(37.5, 0.0)
	var r := 7.0
	var h := 10.6
	Dome.stripes(k, c, r, 0.0, h, 11.5, ["blk", "ice.w"], [[PI, 1.6, 2.6, "blk"]])
	for i in 24:
		var th := TAU * (i + 0.5) / 24.0
		var open := 2.2 if absf(wrapf(th - PI, -PI, PI)) < 0.20 else 0.0
		k.push(Cd.facing_in(th, 0.0, r, c))
		k.sol_box(-0.95, open, -0.5, 0.95, h, 0.0)
		k.pop()
	# the way through, its face a little into the room
	var g := 0.62
	var w0 := 0.8 + g
	var face := sqrt(r * r - w0 * w0)
	k.push(Cd.facing_in(PI, 0.0, face, c))
	k.opening({"s": 0.0, "y": 0.0, "w": 1.6, "h": 2.6, "head": "persian", "n": 10, "orders": [[0.08, -0.05, "gilt"], [0.46, 0.05, "blk"], [0.08, 0.06, "gilt"]], "rev": "blk", "deep": 0.55, "sill": "blk"})
	var l := Cd.grow(Cd.outline("persian", 1.6, 2.6, 10), g, false)
	var back := PackedVector3Array()
	for p in l:
		back.append(Vector3(p.x, p.y, face - sqrt(maxf(0.0, r * r - p.x * p.x)) - 0.02))
	k.rule("blk", Cd.up3(l, 0.0), back, -1.0, false)
	k.pop()
	# the floor's rings, and the round at the stair's own foot; a ceiling round the well
	var radii := [0.0, 0.75, 2.9, 3.5, 4.1, 4.75, 5.45, 6.2, r + 0.05]
	for j in 8:
		if j == 0:
			k.flat("ice.w", Cd.ring(48, radii[1], c), 0.0)
		else:
			k.band(["blk", "ice.w"][j % 2], Cd.ring(96, radii[j + 1], c), Cd.ring(96, radii[j], c), 0.0)
	k.sol_floor(Cd.ring(24, r + 0.3, c), 0.0, 0.5)
	k.band("blk", Cd.ring(96, r + 0.05, c), Cd.ring(96, 2.95, c), h, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("gilt", PackedVector2Array([v2(r, h - 0.30), v2(r - 0.10, h - 0.26), v2(r - 0.16, h - 0.10), v2(r - 0.10, h - 0.02), v2(r - 0.02, h)]), 96, 0.0, TAU, true)
	k.pop()
	(z.sh as Cd).flat("shade", Cd.ring(24, 7.6, c), h + 0.5, true)
	for j in 3:
		var a := TAU * j / 3.0 + 0.6
		z.omni(Vector3(c.x + cos(a) * 5.0, 2.2, c.y + sin(a) * 5.0), COLD, 1.1, 8.0, {"gi": 1.2, "fog": 0.7})
	z.omni(Vector3(c.x, 8.6, c.y + 4.4), Color(1.0, 0.88, 0.70), 0.9, 8.0, {"gi": 1.0, "fog": 0.5})
	z.probe(Vector3(c.x, 5.0, c.y), Vector3(14.4, 10.8, 14.4), {"box": true, "interior": true, "off": Vector3(3.8, -2.8, 3.4)})
	z.bounce(Vector3(c.x, 5.2, c.y), Vector3(15.2, 11.6, 15.2), {"sub": 0, "interior": true, "energy": 1.0, "prop": 0.7})
	z.thing({"id": "ice.stair", "p": Vector3(c.x - 2.2, 1.4, c.y + 2.2), "kind": "look", "reach": 2.6})
