extends RefCounted
## THE CHANCELLERY OF SEALS (2026-12-24). The hall: every promise this state has made and still keeps hangs from the ceiling on a red ribbon with a seal at its
## end, a little longer each year, so that the ends of two thousand of them make a vault with a dome in it, though nobody ever built one; in the middle the
## Great Seal, handle and all, hangs from eight more. The wax room, where it boiled over once. The province tables are in cd_seals_maps.gd.
## Axes: the zone's own (117, -0.3, 121): x east, z south. The orchard's door is in the north.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Mint := preload("res://citadel/cd_z_mint.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Maps := preload("res://citadel/cd_seals_maps.gd")
const WARM := Color(1.0, 0.76, 0.48)
const FIRE := Color(1.0, 0.48, 0.16)
const DAY := Color(1.0, 0.97, 0.90)
const TOP := 7.54                         # the laths the ribbons are tied to
const C := Vector2(-6.2, -5.7)            # the Great Seal
const RIVER := Vector2(-3.55, -8.55)      # the oldest promise
const REDS := ["rb.cr", "rb.sc", "rb.cr", "rb.ma", "rb.ro", "rb.cr"]
const HUNG := ["rb.cr", "rb.sc", "rb.ma", "rb.ro", "rb.bl", "rb.wax", "rb.dk", "rb.wh", "rb.gi", "rb.le"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_hall(z)
	_wax(z)
	Maps.build(z)
	z.bounce(Vector3(-6.0, 3.9, -5.5), Vector3(19.4, 9.2, 24.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(9.7, 3.9, 1.0), Vector3(12.0, 9.2, 37.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-6.0, 2.4, 13.2), Vector3(19.4, 6.4, 13.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-6.0, 0.05, -15.7), 180.0])


# ------------------------------------------------------------------ the hall
static func _hall(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.14, -0.04, "lq.cr"], [0.03, 0.02, "gilt"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "cu.wh"}
	var west: Array = []
	for x: float in [7.7, 2.7, -2.3, -7.3]:
		west.append(pane.merged({"x": x, "y": 2.4, "w": 1.5, "h": 3.2, "lamp": [DAY, 0.62, 12.0, 0.6]}))
	var south: Array = []
	for x: float in [4.85, 0.25, -4.35]:
		south.append(pane.merged({"x": x, "y": 6.55, "w": 1.0, "h": 1.0, "lamp": [DAY, 0.4, 9.0, 0.5]}))
	var frame := {"head": "persian", "n": 12, "orders": [[0.09, -0.05, "gilt"], [0.26, 0.05, "lq.cr"], [0.06, 0.06, "gilt"]], "rev": "pt.wh", "sill": "cu.wh"}
	var r := Rooms.dress(z, "seals.hall", {"floor": {"key": "cu.wh", "border": [[0.42, "cu.cr"], [0.04, "brass"]]}, "bands": [[0.0, 0.18, "cu.sl"], [0.18, 2.06, "pt.wh"], [2.06, 2.12, "gilt", 0.03], [2.12, 2.36, "lq.cr"], [2.36, 2.42, "gilt", 0.03], [2.42, 99.0, "pt.wh"]],
		"door": {"o": frame}, "at": {"street.orchard": {"head": "trap", "n": 2, "deep": 1.21}},
		"ceil": {"k": "beams", "beam": "maho", "bracket": "maho", "gold": "gilt", "gap": 1.64, "board": "pt.#f3ead2", "h": 0.40, "w": 0.26}}, {"win": {3: west, 2: south}})
	# the vault's plan, drawn on the floor in case anybody should let go of it
	for q: Array in [[-8.05, -16.4, -8.00, -9.75], [-4.40, -16.4, -4.35, -9.75], [-8.05, -1.65, -8.00, 5.4], [-4.40, -1.65, -4.35, 5.4], [-2.05, -6.58, 2.4, -6.53], [-2.05, -3.47, 2.4, -3.42], [-14.4, -7.28, -10.35, -7.23], [-14.4, -4.17, -10.35, -4.12]]:
		k.flat("cu.cr", Cd.rect2(q[0], q[1], q[2], q[3]), 0.005, true)
	k.band("cu.cr", Cd.ring(96, 4.40, C), Cd.ring(96, 4.32, C), 0.005, true)
	for i in 47:      # the laths
		var x := -14.0 + 0.335 * i
		k.bx("maho", x - 0.016, TOP, -16.6, x + 0.016, TOP + 0.05, 5.6, 0.0)
	_ribbons(z, k)
	_great(z, k)
	_river(z, k)
	_clerks(z, k, r)
	z.probe(Vector3(-6.0, 4.0, -5.5), Vector3(18.4, 8.6, 23.4), {"interior": true, "box": true, "off": Vector3(-0.2, -2.0, -4.6)})
	# they are all one thing to the air, and to whoever comes through
	var stuffs: Array = []
	for key: String in HUNG:
		stuffs.append(z.mats.mat(key))
	z.tick(func(_dt: float) -> void:
		if z.host == null:
			return
		var y: float = z.global_transform.origin.y + TOP
		var feet: Vector3 = z.host.eye_feet()
		var eye: Vector3 = z.host.cam.global_position
		for m: ShaderMaterial in stuffs:
			m.set_shader_parameter("top", y)
			m.set_shader_parameter("who", feet + Vector3(0, 1.72, 0))
			m.set_shader_parameter("eye", eye))
	z.thing({"id": "seals.vault", "p": Vector3(-6.0, 2.6, -12.0), "kind": "look", "reach": 5.0})


static func _arch(d: float, half: float, spring: float, crown: float) -> float:
	return spring + (crown - spring) * sqrt(1.0 - pow(d / half, 2.0)) if absf(d) < half else 0.0


## how high over the floor the ribbons end at a place: they make a cross of four naves and a dome
static func ends(x: float, w: float) -> float:
	var y := 0.52 + 0.26 * sin(x * 0.9 + 1.0) * sin(w * 0.7) + 0.15 * sin(x * 2.3 + w * 1.7)
	var r := v2(x, w).distance_to(C)
	if w < C.y:
		y = maxf(y, _arch(x + 6.2, 1.85, 1.10, 3.30))
	if w > C.y:
		y = maxf(y, _arch(x + 6.2, 1.85, 1.10, 3.30))
	if x > C.x:
		y = maxf(y, _arch(w + 5.0, 1.58, 1.10, 3.05))
	else:
		y = maxf(y, _arch(w + 5.7, 1.58, 1.10, 3.05))
	return maxf(y, _arch(r, 4.36, 1.05, 5.3))


static func _ribbons(z: Node3D, k: Cd) -> void:
	for key: String in ["rb.cr", "rb.sc", "rb.ma", "rb.ro", "rb.bl"]:
		_ribbon(k, key)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1816
	var g := 0.335
	for i in 47:
		for j in 62:
			var x := -14.0 + g * i + rng.randf_range(-0.006, 0.006)
			var w := -15.95 + g * j + rng.randf_range(-0.10, 0.10)
			var a := rng.randf()
			var b := rng.randf()
			var c := rng.randf()
			var turn := rng.randf() * TAU
			if x < -13.75 or x > 1.75 or w > 4.75 or v2(x, w).distance_to(C) < 2.30 or v2(x, w).distance_to(RIVER) < 0.62:
				continue
			var low := ends(x, w)
			if low < 1.12 and a < 0.55:
				continue
			low += rng.randf_range(-0.05, 0.11)
			var hue: String = REDS[rng.randi_range(0, 5)]
			if b < 0.035:      # one that was not kept: it is cut, and nobody ties it again
				low = rng.randf_range(3.4, 6.2) if low < 3.2 else 6.4
				k.put("ribbon_" + hue, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(0.04, TOP - low, 0.04)), Vector3(x, TOP, w)))
				continue
			var wide: float = [0.030, 0.040, 0.040, 0.056][rng.randi_range(0, 3)]
			k.put("ribbon_" + hue, Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(wide, TOP - low, wide)), Vector3(x, TOP, w)))
			var kind := "rb.wax" if c < 0.72 else ("rb.dk" if c < 0.86 else ("rb.gi" if c < 0.95 else "rb.wh"))
			var s := rng.randf_range(0.85, 1.30)
			k.put(_seal(k, kind, rng.randi_range(0, 7)), Transform3D(Basis(Vector3.UP, turn + 0.4).scaled(Vector3(s, s, s)), Vector3(x, low + 0.02, w)))
			if a > 0.70:
				k.put(_letter(k, rng.randi_range(0, 2)), Transform3D(Basis(Vector3.UP, turn * 3.0), Vector3(x, low + rng.randf_range(0.10, 0.42), w)))
	# lamps between them
	for i in 26:
		var a := i * 2.399
		var d := 0.97 * sqrt((i + 0.5) / 26.0)
		var p := v2(-6.0 + 7.4 * cos(a) * d, -5.6 + 9.8 * sin(a) * d)
		var y := maxf(ends(p.x, p.y) + 0.55, 1.9) + 0.9 * absf(sin(i * 1.7))
		if p.distance_to(C) < 2.6 or p.distance_to(RIVER) < 0.8:
			continue
		k.put(Parts.glass_lamp(k, snappedf(TOP - y, 0.25), 0.8, "g.amber", "brass"), Transform3D(Basis.IDENTITY, Vector3(p.x, TOP, p.y)))
		if i % 3 == 0:
			z.omni(Vector3(p.x, TOP - snappedf(TOP - y, 0.25) - 0.1, p.y), WARM, 1.0, 6.5, {"role": "eve", "by": 0.40, "gi": 0.9, "fog": 0.4, "flick": 0.4})


## a ribbon a metre long and a metre wide: whoever hangs it stretches it
static func _ribbon(k: Cd, key: String) -> void:
	var p := k.piece("ribbon_" + key, 90.0)
	var b := p.buf(key)
	var n := 14
	for i in n + 1:
		var t := float(i) / n
		var a := 0.75 * TAU * t + 0.35 * sin(t * 9.0)
		var d := Vector3(cos(a), 0, sin(a))
		var N := Vector3(-d.z, 0, d.x)
		for s: float in [-0.5, 0.5]:
			b.v.append(d * s + Vector3(0, -t, 0))
			b.n.append(N)
			b.t.append_array(PackedFloat32Array([d.x, d.y, d.z, 1.0]))
			b.u.append(v2(s + 0.5, t))
		if i < n:
			var o := i * 2
			b.i.append_array(PackedInt32Array([o, o + 1, o + 3, o, o + 3, o + 2]))


## the seal at its end, and the two tails. What is pressed in it is one of the eight offices' signs, made simple enough for wax
static func _seal(k: Cd, key: String, j: int) -> String:
	var nm := "seal_%s_%d" % [key.replace(".", "_"), j]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	var r := 0.058
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, -r * 0.7, 0)))
	p.lathe(key, PackedVector2Array([v2(0.0, -0.009), v2(r * 0.93, -0.009), v2(r, 0.0), v2(r * 0.94, 0.010), v2(r * 0.80, 0.011), v2(r * 0.76, 0.005), v2(0.0, 0.005)]), 16)
	p.pop()
	var c := v2(0, -r * 0.7)
	var u := r * 0.52
	var sign_: Array = []
	match j:
		0: sign_ = [Cd.ring(3, u, c, PI * 0.5)]
		1: sign_ = [Cd.ring(4, u, c, PI * 0.25)]
		2: sign_ = [Cd.ring(10, u * 0.34, c), Cd.ring(8, u * 0.22, c + v2(0, u * 0.75)), Cd.ring(8, u * 0.22, c - v2(0, u * 0.75)), Cd.ring(8, u * 0.22, c + v2(u * 0.75, 0)), Cd.ring(8, u * 0.22, c - v2(u * 0.75, 0))]
		3: sign_ = [Cd.moved(Cd.rect2(-u, -u * 0.2, u, u * 0.2), c), Cd.moved(Cd.rect2(-u * 0.2, u * 0.22, u * 0.2, u), c), Cd.moved(Cd.rect2(-u * 0.2, -u, u * 0.2, -u * 0.22), c)]
		4: sign_ = [Cd.moved(PackedVector2Array([v2(-u, 0), v2(-u * 0.5, u * 0.5), v2(u * 0.5, u * 0.5), v2(u, 0), v2(u * 0.5, -u * 0.5), v2(-u * 0.5, -u * 0.5)]), c)]
		5: sign_ = [Cd.moved(PackedVector2Array([v2(0, u), v2(u * 0.7, -u * 0.35), v2(0, -u * 0.95), v2(-u * 0.7, -u * 0.35)]), c)]
		6: sign_ = [Cd.moved(Cd.rect2(-u, u * 0.35, u, u * 0.75), c), Cd.moved(Cd.rect2(-u, -u * 0.2, u, u * 0.2), c), Cd.moved(Cd.rect2(-u, -u * 0.75, u, -u * 0.35), c)]
		_: sign_ = [Cd.moved(PackedVector2Array([v2(-u, -u * 0.8), v2(0, u), v2(u, -u * 0.8), v2(0, -u * 0.25)]), c)]
	for poly: PackedVector2Array in sign_:
		p.plate(key, poly, 0.0085, {})
	for s: float in [-1.0, 1.0]:
		p.quad("rb.cr", Vector3(s * 0.016 - 0.010, -r * 1.5, 0), Vector3(s * 0.016 + 0.010, -r * 1.5, 0), Vector3(s * 0.030 + 0.010, -r * 2.9 - 0.012 * s, 0.012 * s), Vector3(s * 0.030 - 0.010, -r * 2.9 + 0.012, 0.012 * s), Vector3.BACK)
	return nm


static func _letter(k: Cd, j: int) -> String:
	var nm := "letter_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	match j:
		0:      # a sheet folded once
			for s: float in [-1.0, 1.0]:
				p.panel("rb.le", Vector3(0, -0.05, 0.02 * s), Vector3(0.15, -0.05, 0.006 * s), Vector3(0.15, 0.055, 0.006 * s), Vector3(0, 0.055, 0.02 * s), Vector3(0, 0, s), v2(0.15, 0.105))
		1:      # one that has come open
			p.panel("rb.le", Vector3(-0.05, -0.11, 0.0), Vector3(0.055, -0.11, 0.0), Vector3(0.055, 0.0, 0.022), Vector3(-0.05, 0.0, 0.022), Vector3(0, 0.2, 1), v2(0.105, 0.11))
			p.panel("rb.le", Vector3(-0.05, 0.0, 0.022), Vector3(0.055, 0.0, 0.022), Vector3(0.055, 0.10, 0.004), Vector3(-0.05, 0.10, 0.004), Vector3(0, -0.2, 1), v2(0.105, 0.10))
		_:      # a roll
			p.push(Transform3D(Basis(Vector3.BACK, 0.5), Vector3.ZERO))
			p.lathe("rb.le", PackedVector2Array([v2(0.010, -0.075), v2(0.016, -0.075), v2(0.016, 0.075), v2(0.010, 0.075)]), 10)
			p.lathe("rb.cr", PackedVector2Array([v2(0.0165, -0.008), v2(0.0175, 0.0), v2(0.0165, 0.008)]), 10)
			p.pop()
	return nm


## a coin's face, laid as one likes; mirrored, as a stamp is
static func _face(k: Cd, key: String, r: float, mirrored: bool, n := 96) -> void:
	var b := k.buf(key)
	var base := b.v.size()
	var N := (k.xf.basis * Vector3.BACK).normalized()
	var T := (k.xf.basis * Vector3.RIGHT).normalized()
	for i in n + 1:
		var a := TAU * i / n
		var p := v2(cos(a), sin(a)) if i < n else Vector2.ZERO
		b.v.append(k.xf * Vector3(p.x * r, p.y * r, 0.0))
		b.n.append(N)
		b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
		b.u.append(v2(-p.x if mirrored else p.x, p.y))
	for i in n:
		b.i.append_array(PackedInt32Array([base + n, base + (i + 1) % n, base + i]))


static func _great(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0, C.y)))
	k.lathe("cu.sl", PackedVector2Array([v2(1.80, 0.0), v2(1.80, 0.13), v2(1.76, 0.155), v2(1.28, 0.155)]), 64)
	k.lathe("cal", PackedVector2Array([v2(1.32, 0.15), v2(1.32, 0.23), v2(1.20, 0.28), v2(1.15, 0.60), v2(1.27, 0.67), v2(1.27, 0.74), v2(1.22, 0.765), v2(0.0, 0.765)]), 64)
	k.lathe("gilt", PackedVector2Array([v2(1.275, 0.685), v2(1.29, 0.69), v2(1.29, 0.725), v2(1.275, 0.73)]), 64)
	k.sol_cyl(Vector3.ZERO, 1.80, 0.155)
	k.sol_cyl(Vector3.ZERO, 1.28, 0.80)
	# the last thing it was set to: wax two metres wide
	var rows: Array = []
	for q: Array in [[1.02, 0.765], [1.045, 0.80], [1.03, 0.845], [0.98, 0.875], [0.93, 0.872], [0.905, 0.850]]:
		var row := PackedVector3Array()
		for i in 97:
			var a := TAU * i / 96.0
			var f := 1.0 + (0.022 * sin(a * 3.0 + 1.0) + 0.016 * sin(a * 7.0) + 0.05 * pow(maxf(0.0, sin(a * 5.0 + 2.0)), 6.0)) * smoothstep(0.90, 1.0, float(q[0]))
			row.append(Vector3(cos(a) * float(q[0]) * f, q[1], sin(a) * float(q[0]) * f))
		rows.append(row)
	k.sheet("lq.cr", rows, true, -1.0)
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.852, 0)))
	_face(k, "seal.w", 0.910, false)
	k.pop()
	# and what set it
	k.push(Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 2.62, 0)))
	_face(k, "seal.g", 0.93, true)
	k.pop()
	k.lathe("gilt", PackedVector2Array([v2(0.925, 2.622), v2(1.00, 2.60), v2(1.03, 2.63), v2(1.04, 2.78), v2(1.00, 2.92), v2(0.90, 2.97), v2(0.84, 2.97), v2(0.80, 3.03), v2(0.52, 3.12), v2(0.40, 3.28), v2(0.36, 3.55), v2(0.42, 3.62), v2(0.42, 3.68), v2(0.33, 3.74)]), 64)
	k.lathe("coin.m", PackedVector2Array([v2(1.043, 2.68), v2(1.055, 2.70), v2(1.055, 2.80), v2(1.040, 2.82)]), 64)
	k.lathe("cal", PackedVector2Array([v2(0.32, 3.70), v2(0.27, 4.0), v2(0.25, 5.2), v2(0.29, 6.4), v2(0.38, 7.2), v2(0.44, 7.62)]), 40)
	for y: float in [4.55, 5.75]:
		k.lathe("gilt", PackedVector2Array([v2(0.27, y - 0.05), v2(0.32, y - 0.03), v2(0.32, y + 0.03), v2(0.27, y + 0.05)]), 40)
	k.lathe("gilt", PackedVector2Array([v2(0.42, 7.44), v2(0.60, 7.46), v2(0.72, 7.52), v2(0.76, 7.62)]), 48)
	k.lathe("lq.cr", PackedVector2Array([v2(0.74, 7.57), v2(1.9, 7.56), v2(2.12, 7.52), v2(2.16, 7.56), v2(2.16, 7.66)]), 64)
	# eight ribbons hold it, and the handle on the roof as well
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var o := Vector3(cos(a), 0, sin(a))
		var u := Vector3(-o.z, 0, o.x)
		var f := o * 0.98 + Vector3(0, 2.93, 0)
		var h := o * 1.96 + Vector3(0, 7.55, 0)
		var out: Array = []
		for j in 9:
			var t := j / 8.0
			var c := f.lerp(h, t)
			var w := 0.085 * (0.55 + 0.45 * smoothstep(0.0, 0.10, t))
			out.append(PackedVector3Array([c - u * w, c + o * 0.012, c + u * w]))
		k.sheet("sk.cr", out, false, 1.0, true)
		k.ball("gilt", f + Vector3(0, -0.03, 0), 0.055, 12)
		k.put(_knife(k), Transform3D(Basis(o, Vector3.UP, o.cross(Vector3.UP)), o * 1.55 + Vector3(0, 0.158, 0)))
		# whose it is
		var n := (h - f).normalized()
		var side := u
		var face := side.cross(n).normalized()
		if face.dot(o) < 0.0:
			face = -face
			side = -side
		k.put(_office(k, i), Transform3D(Basis(side, n, face), f.lerp(h, 0.30) + face * 0.010))
	k.pop()
	for s: float in [-1.0, 1.0]:
		z.spot(Vector3(C.x + 1.5 * s, 7.2, C.y - 1.0), Vector3(C.x, 0.9, C.y), Color(1.0, 0.86, 0.66), 2.6, 9.0, 13.0, {"role": "eve", "by": 0.8, "gi": 0.6, "fog": 0.6, "edge": 0.6})
		z.omni(Vector3(C.x + 1.7 * s, 1.35, C.y + 1.3), WARM, 0.35, 3.6, {"gi": 0.3, "fog": 0.0, "spec": 0.6})
	z.thing({"id": "seals.great", "p": Vector3(C.x, 2.6, C.y), "kind": "look", "reach": 4.2})
	z.thing({"id": "seals.wax", "p": Vector3(C.x, 0.9, C.y), "kind": "read", "reach": 3.0})
	z.thing({"id": "seals.knives", "p": Vector3(C.x + 1.1, 0.2, C.y - 1.1), "kind": "look", "reach": 2.6})


## one knife for each office: when all eight agree they cut, and it falls
static func _knife(k: Cd) -> String:
	if k.has_part("sealknife"):
		return "sealknife"
	var p := k.piece("sealknife", 24.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
	Parts.raised(p, "silv", PackedVector2Array([v2(-0.17, 0.0), v2(-0.10, 0.021), v2(0.03, 0.017), v2(0.03, -0.012), v2(-0.10, -0.008)]), 0.0, 0.006)
	p.pop()
	p.bx("gilt", 0.03, 0.0, -0.024, 0.042, 0.016, 0.022, 0.0)
	p.tube("lq.cr", PackedVector3Array([Vector3(0.042, 0.009, 0), Vector3(0.10, 0.010, 0.004), Vector3(0.155, 0.011, -0.002)]), [0.009, 0.012, 0.010], 8, true)
	return "sealknife"


static func _office(k: Cd, j: int) -> String:
	var nm := "office_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("lq.cr", PackedVector2Array([v2(0.150, -0.02), v2(0.158, 0.0), v2(0.150, 0.026), v2(0.128, 0.030), v2(0.120, 0.018), v2(0.0, 0.018)]), 28)
	p.lathe("lq.ma", PackedVector2Array([v2(0.0, -0.02), v2(0.150, -0.02)]), 28)
	p.pop()
	p.put_flat(Craft.sign_of(k, j, "lq.cr", 0.092, 0.010, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.018)), k)
	return nm


## the first promise this house ever made: to the river, that it would be let go again at the other end. The only blue one; its end is kept wet
static func _river(z: Node3D, k: Cd) -> void:
	var c := Vector3(RIVER.x, 0, RIVER.y)
	k.put("ribbon_rb.bl", Transform3D(Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3(0.075, TOP - 0.21, 0.075)), c + Vector3(0, TOP, 0)))
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe("cal", PackedVector2Array([v2(0.36, 0.0), v2(0.36, 0.05), v2(0.31, 0.07), v2(0.29, 0.13), v2(0.36, 0.20), v2(0.375, 0.235), v2(0.345, 0.24), v2(0.30, 0.17)]), 40)
	k.lathe("gz.tq", PackedVector2Array([v2(0.31, 0.19), v2(0.22, 0.12), v2(0.0, 0.10)]), 40)
	k.lathe("wa.still", PackedVector2Array([v2(0.345, 0.222), v2(0.0, 0.222)]), 40)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.7), Vector3(0.02, 0.215, 0.03)))
	k.lathe_z("lq.wh", Vector3.ZERO, 0.105, 0.016, 32)
	k.put(Craft.sign_of(k, 5, "lq.bl", 0.062, 0.006, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.016)))
	k.pop()
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var o := Vector3(cos(a), 0, sin(a)) * 0.56
		k.lathe_at("brass", v2(o.x, o.z), PackedVector2Array([v2(0.045, 0.0), v2(0.045, 0.02), v2(0.012, 0.04), v2(0.012, 0.52), v2(0.026, 0.55), v2(0.0, 0.58)]), 12)
		var e := Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5)) * 0.56
		k.tube("sk.bl", PackedVector3Array([o + Vector3(0, 0.50, 0), o.lerp(e, 0.5) + Vector3(0, 0.40, 0), e + Vector3(0, 0.50, 0)]), 0.010, 6)
	k.sol_cyl(Vector3.ZERO, 0.56, 0.6)
	k.pop()
	z.omni(c + Vector3(0.2, 1.1, 0.5), Color(0.92, 0.96, 1.0), 0.45, 2.4, {"gi": 0.3, "fog": 0.0})
	z.thing({"id": "seals.river", "p": c + Vector3(0, 0.4, 0), "kind": "read", "reach": 2.8})


static func _clerks(z: Node3D, k: Cd, r: Dictionary) -> void:
	var list: Array = []
	for x: float in [-7.95, -6.5, -5.05, -3.6, 3.6, 5.05, 6.5, 7.95]:
		list.append(["xanadu_court_card_cabinet", x, -11.2, 0.0])
		if absf(x) > 4.0 or x < 0.0:
			list.append(["xanadu_court_card_cabinet", x, 11.2, 180.0])
	for w: float in [-9.3, -7.85, -6.4, -4.95, -3.5, 3.1, 4.55, 6.0, 7.45, 8.9]:
		list.append(["xanadu_court_card_cabinet", 8.7, w, -90.0])
	for w: float in [-10.0, -5.1, 5.0, 10.0]:
		list.append(["xanadu_court_card_cabinet", -8.7, w, 90.0])
	Rooms.furnish(z, r, list, {"cr": "wh"})
	# the book everything here is entered in, and whoever enters it
	Rooms.furnish(z, r, [["xanadu_court_table", -7.7, -0.2, 90.0], ["xanadu_common_desk", -8.1, -7.7, 90.0], ["xanadu_common_stool", -7.3, -7.7, 0.0], ["xanadu_common_desk", -8.1, 2.3, 90.0], ["xanadu_common_stool", -7.3, 2.3, 0.0], ["xanadu_common_desk", -8.1, 7.3, 90.0], ["xanadu_common_stool", -7.3, 7.3, 0.0]])
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-13.62, 0.83, -5.7)))
	_book(k, 0.52, 0.72, 0.13)
	k.pop()
	k.put(Parts.cushion(k, "vt.cr", 0.62, 0.62, 0.16, "gilt"), Transform3D(Basis.IDENTITY, Vector3(-14.55, 0.42, -5.7)))
	k.bx("maho", -14.88, 0.0, -6.02, -14.22, 0.42, -5.38, 0.012)
	k.put(Parts.stand_lamp(k, 1.55, "g.oil", "brass"), Transform3D(Basis.IDENTITY, Vector3(-13.6, 0, -4.05)))
	z.omni(Vector3(-13.6, 1.75, -4.05), WARM, 0.9, 5.0, {"role": "eve", "by": 0.3, "gi": 0.8, "fog": 0.3, "flick": 0.5})
	# where they go up to hang one
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.95, 0, 1.9)))
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3.ZERO))
		for s: float in [-1.0, 1.0]:
			k.tube("maho", PackedVector3Array([Vector3(s * 0.42, 0.06, 1.05), Vector3(s * 0.24, 5.3, 0.08)]), 0.034, 6, true)
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.42, 0.09, 1.05)))
			k.lathe_z("brass", Vector3(0, 0, -0.02), 0.09, 0.04, 14)
			k.lathe_z("brass", Vector3.ZERO, 0.088, -0.02, 14)
			k.pop()
		for i in 17:
			var t := (i + 0.6) / 17.6
			var w := lerpf(0.42, 0.24, t)
			k.tube("maho", PackedVector3Array([Vector3(-w, 0.06 + 5.24 * t, lerpf(1.05, 0.08, t)), Vector3(w, 0.06 + 5.24 * t, lerpf(1.05, 0.08, t))]), 0.019, 5)
		k.pop()
	k.bx("maho", -0.32, 5.30, -0.22, 0.32, 5.34, 0.22, 0.006)
	k.put(Shed.basket(k, "sk.cr", 0.20), Transform3D(Basis.IDENTITY, Vector3(0.0, 5.34, 0.0)))
	k.sol_box(-0.46, 0.0, -1.1, 0.46, 2.4, 1.1)
	k.pop()
	# the ones that were cut are swept into a corner. They make good stuffing
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for i in 120:
		var a := rng.randf() * TAU
		var d := 0.95 * sqrt(rng.randf())
		var y := 0.42 * (1.0 - d * d) * rng.randf_range(0.3, 1.0)
		var o := Vector3(1.25 + cos(a) * d, y, -15.55 + sin(a) * d * 0.8)
		var b := rng.randf() * TAU
		var u := Vector3(cos(b), 0, sin(b))
		var s := Vector3(-u.z, 0, u.x) * 0.021
		var rows: Array = []
		var turn := rng.randf_range(-3.0, 3.0)
		for j in 9:
			var t := j / 8.0
			var c := o + u * (t - 0.5) * 0.62 + Vector3(-u.z, 0, u.x) * 0.12 * sin(t * 5.0 + turn) + Vector3(0, 0.05 + 0.09 * sin(t * 6.0 + b) - 0.16 * pow(t - 0.5, 2.0), 0)
			var q := s.rotated(u, turn * t)
			c.y = maxf(c.y, 0.026)
			rows.append(PackedVector3Array([c - q, c + q]))
		k.sheet(["sk.cr", "sk.#d1301c", "sk.ma"][i % 3], rows, false, 1.0, true)
	k.put(Street._cat(k, 3), Transform3D(Basis(Vector3.UP, 2.4), Vector3(1.22, 0.40, -15.5)))
	z.thing({"id": "seals.book", "p": Vector3(-13.6, 1.0, -5.7), "kind": "read", "reach": 2.8})
	z.thing({"id": "seals.cut", "p": Vector3(1.2, 0.5, -15.5), "kind": "take", "reach": 2.6})
	z.thing({"id": "seals.ladder", "p": Vector3(0.95, 1.7, 1.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "seals.drawers", "p": Vector3(2.5, 1.4, -11.0), "kind": "read", "reach": 2.6})


## a great book lying open: w across a page, h its height, t how thick it is. Its spine runs along z
static func _book(k: Cd, w: float, h: float, t: float) -> void:
	k.bx("le.#6a0f16", -w - 0.03, 0.0, -h * 0.5 - 0.02, w + 0.03, 0.016, h * 0.5 + 0.02, 0.005)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []
		for i in 9:
			var u := i / 8.0
			var y := 0.016 + t * (0.42 + 0.58 * pow(sin(PI * clampf(u * 0.86 + 0.14, 0.0, 1.0)), 0.6)) * (1.0 - 0.50 * u)
			rows.append(PackedVector3Array([Vector3(s * w * u, y, -h * 0.5), Vector3(s * w * u, y, h * 0.5)]))
		k.sheet("page.a", rows, false, s)
		for e: float in [-1.0, 1.0]:
			for i in 8:
				var a: PackedVector3Array = rows[i]
				var b: PackedVector3Array = rows[i + 1]
				var q := 0 if e < 0.0 else 1
				k.quad("pp.cm", Vector3(a[q].x, 0.016, a[q].z), Vector3(b[q].x, 0.016, b[q].z), b[q], a[q], Vector3(0, 0, e))
		var last: PackedVector3Array = rows[8]
		k.quad("pp.cm", Vector3(s * w, 0.016, -h * 0.5), Vector3(s * w, 0.016, h * 0.5), last[1], last[0], Vector3(s, 0, 0))
	k.tube("sk.cr", PackedVector3Array([Vector3(0.02, 0.016 + t * 0.62, -h * 0.46), Vector3(0.03, 0.02 + t * 0.62, h * 0.3), Vector3(0.05, 0.05, h * 0.5 + 0.03), Vector3(0.07, -0.16, h * 0.5 + 0.05)]), 0.006, 5)


# ------------------------------------------------------------------ the wax
const FLOW := [[-3.2, 10.2, 1.25], [-4.6, 11.3, 1.2], [-5.2, 12.9, 1.45], [-3.4, 13.0, 1.6], [-1.4, 12.9, 1.55], [0.9, 12.5, 1.15], [-6.7, 14.3, 1.35], [-4.4, 15.2, 1.25], [-7.9, 12.9, 1.0], [-8.9, 15.2, 1.05], [-10.3, 14.6, 0.75],
	[-6.0, 10.4, 0.85], [-6.1, 9.25, 0.62], [-6.0, 8.35, 0.44], [-2.0, 15.7, 1.0], [-0.5, 16.8, 0.55], [-11.3, 14.0, 0.42], [1.9, 14.0, 0.5], [-7.4, 16.6, 0.6]]


## how far a place is inside the flood (below 0: out of it)
static func _in(x: float, w: float) -> float:
	var f := 0.0
	for q: Array in FLOW:
		var d := (pow(x - float(q[0]), 2.0) + pow(w - float(q[1]), 2.0)) / pow(1.55 * float(q[2]), 2.0)
		if d < 1.0:
			f += (1.0 - d) * (1.0 - d)
	return f - 0.34 + 0.018 * sin(x * 7.0 + w * 3.0) + 0.012 * sin(w * 11.0 - x * 5.0)


## how thick it lies there: it set in folds, one behind the other, as it ran
static func _thick(x: float, w: float) -> float:
	var f := _in(x, w)
	if f <= 0.0:
		return maxf(-0.05, f * 0.6)
	return 0.088 * pow(minf(f / 0.55, 1.0), 0.42) + 0.0042 * sin(f * 34.0) * smoothstep(0.02, 0.12, f)


static func _wax(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.13, -0.04, "plank"]], "rev": "pt.wh", "deep": 0.6, "open": true, "sill": "cu.gy"}
	var west: Array = []
	for x: float in [2.375, -2.425]:
		west.append(pane.merged({"x": x, "y": 2.2, "w": 1.2, "h": 1.7, "lamp": [DAY, 1.7, 11.0, 0.5]}))
	var south: Array = []
	for x: float in [7.15, 2.55, -2.05, -6.65]:
		south.append(pane.merged({"x": x, "y": 3.45, "w": 0.9, "h": 0.95, "lamp": [DAY, 2.0, 10.0, 0.5]}))
	var r := Rooms.dress(z, "seals.wax", {"floor": {"key": "cu.gy", "border": [[0.30, "cu.bk"]]}, "bands": [[0.0, 1.0, "pt.#6e1418"], [1.0, 1.05, "lq.cr", 0.02], [1.05, 99.0, "pt.#ece2cc"]],
		"door": {"o": {"head": "trap", "orders": [[0.18, -0.03, "lq.cr"], [0.04, 0.03, "gilt.2"]], "rev": "pt.#ece2cc", "sill": "cu.gy"}},
		"ceil": {"k": "beams", "beam": "plank", "bracket": "plank", "gold": "iron", "gap": 1.5, "board": "pt.#dccfae", "h": 0.32, "w": 0.24, "wells": [Cd.ring(8, 0.80, v2(0.0, 10.2), PI / 8.0)]}}, {"win": {3: west, 2: south}})
	_flood(z, k)
	_range(z, k)
	_stuck(z, k)
	_skins(z, k)
	_reels(z, k, r)
	Rooms.furnish(z, r, [["xanadu_common_bed", -7.9, 0.0, 90.0], ["xanadu_common_bed", -7.9, 4.75, 90.0], ["xanadu_common_workbench", -4.4, -2.5, 0.0], ["xanadu_common_table", -5.0, 5.1, 180.0], ["xanadu_common_stool", -4.4, -1.6, 30.0], ["xanadu_works_weigh_scale", -6.6, -4.9, 0.0], ["xanadu_common_chest", -8.6, 2.4, 90.0], ["xanadu_common_robe_rack", 8.4, 4.6, -90.0]])
	for q: Array in [[-9.3, 0.0], [-3.0, 15.0]]:
		Sets.hung(z, r, "star", float(q[0]) + 6.0, float(q[1]) - 13.2 if float(q[1]) > 0.0 else 0.0, 4.66, 1.7, 1.0, 7.0, {"r": 0.24, "role": {"role": "eve", "by": 0.5}, "glow": "g.oil"})
	z.probe(Vector3(-6.0, 2.4, 13.2), Vector3(18.4, 5.4, 12.0), {"interior": true, "box": true, "off": Vector3(-0.6, 0.2, -1.0)})
	z.thing({"id": "wax.flood", "p": Vector3(-5.2, 0.2, 13.0), "kind": "look", "reach": 4.0})


static func _flood(_z: Node3D, k: Cd) -> void:
	var g := 0.062
	var b := k.buf("lq.cr")
	var ids := {}
	var nx := 236
	var nz := 162
	var x0 := -12.0
	var z0 := 7.7
	var lie := {}
	for i in nx + 1:
		for j in nz + 1:
			var h := _thick(x0 + g * i, z0 + g * j)
			if h > -0.049:
				lie[Vector2i(i, j)] = h
	for c: Vector2i in lie:
		var q: Array = [c, c + Vector2i(1, 0), c + Vector2i(1, 1), c + Vector2i(0, 1)]
		var up := false
		var all := true
		for e: Vector2i in q:
			if not lie.has(e):
				all = false
				break
			up = up or float(lie[e]) > 0.0
		if not all or not up:
			continue
		var n: Array = []
		for e: Vector2i in q:
			if not ids.has(e):
				var x := x0 + g * e.x
				var w := z0 + g * e.y
				ids[e] = b.v.size()
				var s := 0.02
				var N := Vector3(_thick(x - s, w) - _thick(x + s, w), 2.0 * s, _thick(x, w - s) - _thick(x, w + s)).normalized()
				b.v.append(k.xf * Vector3(x, float(lie[e]) + 0.001, w))
				b.n.append((k.xf.basis * N).normalized())
				b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				b.u.append(v2(x, w))
			n.append(ids[e])
		b.i.append_array(PackedInt32Array([n[0], n[1], n[2], n[0], n[2], n[3]]))


## wax over the edge of something: a closed line (clockwise from above), how high it is, how much of it ran down to the floor
static func _skirt(k: Cd, line: PackedVector2Array, y: float, y0: float, seed_: float, cover: float, inner := 0.22) -> void:
	# (finer, and with the corners rounded)
	var p := PackedVector2Array()
	var n := line.size()
	for j in n:
		var a := line[j]
		var b := line[(j + 1) % n]
		var m := maxi(2, roundi(a.distance_to(b) / 0.045))
		for i in m:
			p.append(a.lerp(b, float(i) / m))
	var m2 := p.size()
	var c := Vector2.ZERO
	for q in p:
		c += q / m2
	var rows: Array = []
	for e in 10:
		var row := PackedVector3Array()
		for i in m2 + 1:
			var q := p[i % m2]
			var before := p[(i + m2 - 3) % m2]
			var after := p[(i + 3) % m2]
			var d := (after - before).normalized()
			var o := v2(d.y, -d.x)
			if o.dot(q - c) < 0.0:
				o = -o
			q = (before + after + q * 2.0) / 4.0
			var s := i * 0.045
			var run := clampf(cover + 0.36 * sin(s * 5.1 + seed_) + 0.30 * sin(s * 11.3 + seed_ * 2.0) + 0.22 * sin(s * 23.0 + seed_), 0.06, 1.0)
			var h := (y - y0) * run
			var bump := 0.012 + 0.012 * sin(s * 11.3 + seed_ * 2.0) + 0.008 * sin(s * 23.0 + seed_)
			match e:
				0: row.append(Vector3(q.x - o.x * inner, y + 0.012, q.y - o.y * inner))
				1: row.append(Vector3(q.x - o.x * 0.05, y + 0.026, q.y - o.y * 0.05))
				2: row.append(Vector3(q.x + o.x * 0.022, y + 0.012, q.y + o.y * 0.022))
				_:
					var t := (e - 2) / 7.0
					var fat := 0.030 + bump * (0.6 + 0.8 * t) if e < 9 else 0.004
					row.append(Vector3(q.x + o.x * fat, y - h * minf(t, 1.0) - (0.01 if e == 9 else 0.0), q.y + o.y * fat))
		rows.append(row)
	k.sheet("lq.cr", rows, false, 1.0, true)


static func _range(z: Node3D, k: Cd) -> void:
	k.bx("brkr", -2.6, 0.0, 9.4, 3.0, 0.80, 11.0, 0.02)
	k.bx("cu.bk", -2.66, 0.80, 9.34, 3.0, 0.86, 11.06, 0.012)
	k.sol_box(-2.66, 0.0, 9.34, 3.0, 0.95, 11.06)
	_skirt(k, PackedVector2Array([v2(-2.64, 9.36), v2(-0.2, 9.36), v2(-0.2, 9.9), v2(1.1, 9.9), v2(1.1, 11.04), v2(-2.64, 11.04)]), 0.86, 0.03, 0.7, 0.80, 0.5)
	k.flat("lq.cr", Cd.rect2(-2.4, 9.6, 0.9, 10.8), 0.876, true)
	for i in 4:
		for j in 2:
			var c := v2(-1.95 + 1.30 * i, 9.80 + 0.80 * j)
			k.lathe_at("copp", c, PackedVector2Array([v2(0.20, 0.87), v2(0.31, 0.93), v2(0.35, 1.08), v2(0.34, 1.26), v2(0.37, 1.28), v2(0.33, 1.29), v2(0.31, 1.24)]), 26)
			k.lathe_at("lq.cr", c, PackedVector2Array([v2(0.325, 1.255 if i < 2 else 1.20), v2(0.16, 1.27 if i < 2 else 1.205), v2(0.0, 1.265 if i < 2 else 1.20)]), 26)
			for s: float in [-1.0, 1.0]:
				k.tube("copp", PackedVector3Array([Vector3(c.x + s * 0.33, 1.16, c.y - 0.06), Vector3(c.x + s * 0.43, 1.20, c.y - 0.04), Vector3(c.x + s * 0.43, 1.20, c.y + 0.04), Vector3(c.x + s * 0.33, 1.16, c.y + 0.06)]), 0.012, 6)
			if i < 2:      # these are the ones
				_skirt(k, Cd.ring(20, 0.345, c), 1.27, 0.87, 1.7 * i + j, 0.72, 0.10)
	for i in 3:      # the fires; the two nearest the west have not been lit since
		var x := 0.72 + 0.95 * i - (0.0 if i < 2 else 0.05)
		if x > 2.6:
			continue
		k.bx("iron", x - 0.24, 0.16, 10.98, x + 0.24, 0.60, 11.03, 0.01)
		k.quad("g.ember", Vector3(x - 0.18, 0.21, 11.034), Vector3(x + 0.18, 0.21, 11.034), Vector3(x + 0.18, 0.55, 11.034), Vector3(x - 0.18, 0.55, 11.034), Vector3.BACK)
		for e in 3:
			k.tube("iron", PackedVector3Array([Vector3(x - 0.11 + 0.11 * e, 0.19, 11.05), Vector3(x - 0.11 + 0.11 * e, 0.57, 11.05)]), 0.010, 5)
		z.omni(Vector3(x, 0.40, 11.5), FIRE, 0.7, 3.6, {"flick": 1.0, "gi": 0.8, "fog": 0.4})
	# the hood, hung from the ceiling on four irons
	var sq := Cd.rect2(-2.75, 9.25, 2.98, 11.15)
	k.push(Transform3D(Basis.IDENTITY, Vector3.ZERO))
	k.taper("copp", sq, 2.30, Cd.rect2(-0.62, 9.58, 0.62, 10.82), 4.70, {"top": false, "bot": false})
	k.taper("copp", Cd.inset(sq, -0.03), 2.22, Cd.inset(sq, -0.03), 2.34, {"top": false, "bot": false})
	k.taper("pt.#100b09", sq, 2.30, Cd.rect2(-0.60, 9.60, 0.60, 10.80), 4.70, {"top": false, "bot": false, "in": true})
	k.pop()
	k.lathe_at("copp", v2(0.0, 10.2), PackedVector2Array([v2(0.70, 4.62), v2(0.62, 4.74), v2(0.62, 5.2)]), 24)
	for q: Vector2 in [v2(-2.6, 9.4), v2(-2.6, 11.0), v2(2.8, 11.0)]:
		k.tube("iron", PackedVector3Array([Vector3(q.x, 2.3, q.y), Vector3(q.x, 5.0, q.y)]), 0.018, 6)
	Garden.steam(z, Vector3(0.7, 1.35, 10.2), 0.7, {"n": 16, "size": 0.9, "up": 0.5, "a": 0.10, "life": 3.0, "col": Color(0.95, 0.86, 0.82), "far": 30.0})
	z.omni(Vector3(0.7, 1.9, 10.2), FIRE, 0.8, 4.5, {"flick": 0.6, "gi": 0.8, "fog": 0.5})
	z.thing({"id": "wax.kettles", "p": Vector3(-1.0, 1.2, 11.1), "kind": "look", "reach": 3.0})


## what was standing in its way
static func _stuck(z: Node3D, k: Cd) -> void:
	# a chair
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(-4.75, 0.0, 13.1)))
	for q: Array in [[-0.21, -0.20, 1.12], [0.21, -0.20, 1.12], [-0.21, 0.20, 0.46], [0.21, 0.20, 0.46]]:
		k.tube("plank", PackedVector3Array([Vector3(q[0], 0.0, q[1]), Vector3(q[0], q[2], float(q[1]) - (0.06 if float(q[2]) > 1.0 else 0.0))]), 0.020, 7, true)
	k.bx("plank", -0.25, 0.43, -0.24, 0.25, 0.47, 0.25, 0.01)
	for y: float in [0.72, 0.88, 1.04]:
		k.bx("plank", -0.21, y, -0.27, 0.21, y + 0.07, -0.235, 0.006)
	_skirt(k, Cd.rect2(-0.25, -0.24, 0.25, 0.25), 0.47, 0.05, 4.2, 0.48, 0.16)
	k.flat("lq.cr", Cd.rect2(-0.12, -0.11, 0.12, 0.12), 0.481, true)
	k.sol_box(-0.27, 0.0, -0.27, 0.27, 0.5, 0.27)
	k.pop()
	# a table with the day's work on it
	k.push(Transform3D(Basis(Vector3.UP, -0.12), Vector3(-1.75, 0.0, 13.25)))
	for q: Array in [[-0.80, -0.36], [0.80, -0.36], [-0.80, 0.36], [0.80, 0.36]]:
		k.bx("plank", float(q[0]) - 0.035, 0.0, float(q[1]) - 0.035, float(q[0]) + 0.035, 0.74, float(q[1]) + 0.035, 0.006)
	k.bx("plank", -0.90, 0.72, -0.44, 0.90, 0.765, 0.44, 0.01)
	_skirt(k, Cd.rect2(-0.90, -0.44, 0.90, 0.44), 0.765, 0.05, 2.6, 0.55, 0.30)
	k.flat("lq.cr", Cd.rect2(-0.66, -0.20, 0.66, 0.20), 0.777, true)
	k.lathe_at("brass", v2(-0.5, 0.05), PackedVector2Array([v2(0.07, 0.77), v2(0.03, 0.80), v2(0.02, 0.95), v2(0.045, 0.97), v2(0.02, 0.98)]), 14)
	k.lathe_at("cal.o", v2(-0.5, 0.05), PackedVector2Array([v2(0.018, 0.97), v2(0.016, 1.09), v2(0.0, 1.095)]), 10)
	k.put(Parts.cup(k, "gz.wh", 0.07), Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0.32, 0.775, -0.12)))
	k.bx("pp.cm", 0.0, 0.777, -0.14, 0.24, 0.80, 0.18, 0.0)
	k.tube("pt.wh", PackedVector3Array([Vector3(0.10, 0.80, 0.02), Vector3(0.03, 0.96, 0.05), Vector3(-0.03, 1.06, 0.08)]), [0.003, 0.012, 0.002], 5)
	k.sol_box(-0.92, 0.0, -0.46, 0.92, 0.8, 0.46)
	k.pop()
	# somebody's boots: they were in a hurry
	k.put(Sets.boots(k, "bl"), Transform3D(Basis(Vector3.UP, 2.7), Vector3(-7.3, 0.035, 13.7)))
	# and the cat, who was not
	for i in 22:
		var t := i / 21.0
		var c := v2(lerpf(-9.6, -2.6, t), 15.6 - 1.0 * t + 0.8 * sin(t * 4.0))
		var d := v2(7.0, -1.0 + 3.2 * cos(t * 4.0)).normalized()
		var u := v2(-d.y, d.x)
		c += u * (0.045 if i % 2 else -0.045)
		var y := _thick(c.x, c.y)
		if y < 0.03:
			continue
		for q: Array in [[0.0, 0.0, 0.013], [0.021, -0.014, 0.006], [0.026, -0.005, 0.006], [0.026, 0.005, 0.006], [0.021, 0.014, 0.006]]:
			var e := c + d * float(q[0]) + u * float(q[1])
			k.flat("lq.#4a060c", Cd.ring(8, q[2], e), _thick(e.x, e.y) + 0.0035, true)
	z.thing({"id": "wax.chair", "p": Vector3(-4.75, 0.8, 13.1), "kind": "look", "reach": 2.8})
	z.thing({"id": "wax.boots", "p": Vector3(-7.3, 0.3, 13.7), "kind": "look", "reach": 2.6})
	z.thing({"id": "wax.cat", "p": Vector3(-8.4, 0.15, 15.8), "kind": "look", "reach": 2.6})


## skins on their frames, before the windows and in the middle of the room: the light comes through them as through a hand
static func _skins(z: Node3D, k: Cd) -> void:
	for q: Array in [[-13.9, 10.85, 90.0, 0], [-13.9, 15.65, 90.0, 1], [-13.0, 18.2, 180.0, 2], [-8.7, 18.3, 176.0, 1], [-7.35, 18.25, 184.0, 0], [-4.0, 18.3, 180.0, 2], [-2.6, 18.25, 186.0, 1], [0.6, 18.3, 180.0, 0], [-10.9, 17.0, 138.0, 1]]:
		k.put(_skin(k, q[3]), Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])) * Basis(Vector3.RIGHT, -0.10), Vector3(q[0], 0.0, q[1])))
		k.sol_box(float(q[0]) - 0.45, 0.0, float(q[1]) - 0.2, float(q[0]) + 0.45, 1.9, float(q[1]) + 0.2)
	z.thing({"id": "wax.skins", "p": Vector3(-8.0, 1.3, 18.0), "kind": "look", "reach": 3.0})


static func _skin(k: Cd, j: int) -> String:
	var nm := "parchment_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var W := 0.62
	var H := 1.86
	for s: float in [-1.0, 1.0]:
		p.tube("plank", PackedVector3Array([Vector3(s * W, 0.0, 0), Vector3(s * W, H + 0.10, 0)]), 0.028, 7, true)
		p.tube("plank", PackedVector3Array([Vector3(s * (W - 0.06), 1.45, -0.02), Vector3(s * (W - 0.10), 0.0, -0.52)]), 0.022, 6, true)
	for y: float in [0.30, H]:
		p.tube("plank", PackedVector3Array([Vector3(-W - 0.08, y, 0), Vector3(W + 0.08, y, 0)]), 0.028, 7, true)
	var out := PackedVector2Array()
	var n := 40
	for i in n:
		var a := TAU * i / n
		var d := v2(cos(a), sin(a))
		var f := 1.0 + 0.16 * pow(absf(sin(2.0 * a)), 6.0) + 0.03 * sin(a * 5.0 + j) + 0.02 * sin(a * 9.0 + 2.0 * j)
		out.append(v2(d.x * 0.43 * f, 1.08 + d.y * 0.62 * f))
	p.plate("gl.skin", out, 0.0, {"metres": true})
	p.plate("gl.skin", out, -0.003, {"back": true, "metres": true})
	for i in 20:
		var q := out[i * 2]
		var d := (q - v2(0, 1.08))
		var t := minf(W / maxf(absf(d.x), 1e-4), (H - 1.08) / maxf(absf(d.y), 1e-4))
		p.tube("rope", PackedVector3Array([Vector3(q.x, q.y, 0), Vector3(d.x * t, 1.08 + d.y * t, 0)]), 0.004, 4)
		p.ball("cal.o", Vector3(q.x, q.y, 0), 0.011, 6)
	return nm


## ribbon by the reel, sticks of wax by the row
static func _reels(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		k.bx("plank", 1.05, 0.90, 0.0, 8.75, 2.62, 0.035, 0.004)
		for i in 21:
			for j in 5:
				k.put(_spool(k, ["sk.cr", "sk.#d1301c", "sk.cr", "sk.ma", "sk.#c22a48"][(i * 2 + j * 3) % 5], (i * 7 + j * 5) % 3), Transform3D(Basis.IDENTITY, Vector3(1.26 + 0.363 * i, 1.08 + 0.335 * j, 0.035)))
		for j in 3:
			k.tube("plank", PackedVector3Array([Vector3(-8.7, 2.45 - 0.52 * j, 0.20), Vector3(-2.4, 2.45 - 0.52 * j, 0.20)]), 0.018, 6, true)
			for x: float in [-8.6, -5.5, -2.5]:
				k.bx("plank", x - 0.02, 2.42 - 0.52 * j, 0.0, x + 0.02, 2.47 - 0.52 * j, 0.22, 0.004)
			for i in 58:
				if (i * 7 + j * 11) % 13 == 0:
					continue
				var x := -8.45 + 0.103 * i
				if absf(x + 5.5) < 0.05:
					continue
				k.put(_stick(k, (i / 6 + j) % 3), Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 2.3)), Vector3(x, 2.44 - 0.52 * j, 0.20))))
	z.thing({"id": "wax.reels", "p": Vector3(-1.0, 1.7, 7.7), "kind": "take", "reach": 2.6})
	z.thing({"id": "wax.sticks", "p": Vector3(-11.5, 1.8, 7.8), "kind": "take", "reach": 2.6})


static func _spool(k: Cd, key: String, full: int) -> String:
	var nm := "spool_%s_%d" % [key.replace(".", "_").replace("#", ""), full]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 34.0)
	var r: float = [0.135, 0.115, 0.080][full]
	p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	p.lathe("maho", PackedVector2Array([v2(0.158, 0.0), v2(0.158, 0.012), v2(0.05, 0.012)]), 20)
	p.lathe(key, PackedVector2Array([v2(r, 0.012), v2(r, 0.105)]), 20)
	p.lathe("maho", PackedVector2Array([v2(0.0, 0.105), v2(0.158, 0.105), v2(0.158, 0.117), v2(0.045, 0.117), v2(0.035, 0.135), v2(0.0, 0.135)]), 20)
	p.pop()
	return nm


static func _stick(k: Cd, j: int) -> String:
	var nm := "waxstick_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var key: String = ["lq.cr", "lq.#d1301c", "lq.#5e0a10"][j]
	p.tube("rope", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.09, 0)]), 0.003, 4)
	p.lathe(key, PackedVector2Array([v2(0.0, -0.36), v2(0.013, -0.355), v2(0.017, -0.33), v2(0.014, -0.20), v2(0.012, -0.10), v2(0.004, -0.085)]), 8)
	return nm
