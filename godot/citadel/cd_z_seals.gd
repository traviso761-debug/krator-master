extends RefCounted
## THE CHANCELLERY OF SEALS (2026-12-24; made new on the 25th). The hall: every promise this state has made and still keeps hangs from the ceiling on a silk ribbon with a
## seal at its end, a little longer each year and a little darker, so that the ends of two thousand of them make a vault with a dome in it, though nobody ever built one.
## Under the dome there is nothing, but eight ribbons that come down from its rim to one place, and there, a hand over a black table, hangs the Great Seal. It is as large
## as a thumb. The silk is all of one red when it is tied on; it goes by way of crimson and purple to a black with blue in it, as cochineal does; and so does the vault. The wax room, where the skins are stretched before the light. The survey's room is in cd_seals_maps.gd.
## Axes: the zone's own (117, -0.3, 121): x east, z south. The orchard's door is in the north.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Mint := preload("res://citadel/cd_z_mint.gd")
const Bath := preload("res://citadel/cd_bath_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")
const Old := preload("res://citadel/cd_old.gd")
const Street := preload("res://citadel/cd_z_street.gd")
const Maps := preload("res://citadel/cd_seals_maps.gd")
const TALLOW := Color(1.0, 0.87, 0.68)
const FIRE := Color(1.0, 0.70, 0.43)
const DAY := Color(0.94, 0.97, 1.0)
const LIME := "lime.w"
const SAFFRON := "lw.#bd8a36"             # the hall of ribbons: walls, reveals and boards
const STONE := "old.d"
const OAK := "oak"
const PALE := {"lacquer": "oak", "gold": "bron", "brass": "bron", "cr": "br", "cloth": "mu.#7d7362", "wood": "oak", "stone": "cu.sl", "tile": "cu.sl", "ceramic": "cu.#54504a", "reed": "plait"}
const TOP := 7.54                         # the laths the ribbons are tied to
const C := Vector2(-6.2, -5.7)            # the Great Seal
const RIVER := Vector2(-3.55, -8.55)      # the oldest promise
const REDS := ["rb.cr", "rb.sc", "rb.ma", "rb.ro", "rb.ol"]      # from this year to the first: the one scarlet, and what the years make of it
const MONKS := Vector2(-8.85, -8.55)      # the History Monks' ribbon, as far from the Great Seal on the one hand as the river's on the other
const HUNG := ["rb.sf", "rb.cr", "rb.sc", "rb.ma", "rb.ro", "rb.ol", "rb.bl", "rb.wax", "rb.dk", "rb.wh", "rb.gi", "rb.le"]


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
	var pane := {"head": "trap", "orders": [[0.12, -0.04, OAK]], "rev": SAFFRON, "deep": 0.6, "open": true, "sill": SAFFRON}
	var west: Array = []
	for x: float in [7.7, 2.7, -2.3, -7.3]:
		west.append(pane.merged({"x": x, "y": 2.4, "w": 1.5, "h": 3.2, "lamp": [DAY, 0.62, 12.0, 0.6]}))
	var south: Array = []
	for x: float in [4.85, 0.25, -4.35]:
		south.append(pane.merged({"x": x, "y": 6.55, "w": 1.0, "h": 1.0, "lamp": [DAY, 0.4, 9.0, 0.5]}))
	var frame := {"head": "persian", "n": 12, "orders": [[0.24, -0.05, STONE], [0.09, 0.06, STONE]], "rev": STONE, "sill": STONE}
	var r := Rooms.dress(z, "seals.hall", {"floor": {"key": "slab", "border": [[0.60, "mb.#33393d"]]}, "bands": [[0.0, 0.18, "mb.#33393d"], [0.18, 99.0, SAFFRON]],
		"door": {"o": frame}, "at": {"street.orchard": {"head": "trap", "n": 2, "deep": 1.21}},
		"ceil": {"k": "beams", "beam": OAK, "bracket": OAK, "gold": OAK, "gap": 1.64, "board": SAFFRON, "h": 0.40, "w": 0.26}}, {"win": {3: west, 2: south}})
	# the vault's plan, drawn on the floor in case anybody should let go of it
	for q: Array in [[-8.05, -16.4, -8.00, -9.75], [-4.40, -16.4, -4.35, -9.75], [-8.05, -1.65, -8.00, 5.4], [-4.40, -1.65, -4.35, 5.4], [-2.05, -6.58, 2.4, -6.53], [-2.05, -3.47, 2.4, -3.42], [-14.4, -7.28, -10.35, -7.23], [-14.4, -4.17, -10.35, -4.12]]:
		k.flat("bron.d", Cd.rect2(q[0], q[1], q[0] + 0.022, q[3]) if float(q[2]) - float(q[0]) < 0.1 else Cd.rect2(q[0], q[1], q[2], q[1] + 0.022), 0.005, true)
	k.band("bron.d", Cd.ring(96, 4.38, C), Cd.ring(96, 4.358, C), 0.005, true)
	for i in 47:      # the laths
		var x := -14.0 + 0.335 * i
		k.bx(OAK, x - 0.016, TOP, -16.6, x + 0.016, TOP + 0.05, 5.6, 0.0)
	_ribbons(z, k)
	_great(z, k)
	_river(z, k)
	_monks(z, k)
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
		var feet: Vector3 = z.host.there(z.host.eye_feet())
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
	for key: String in REDS + ["rb.bl", "rb.sf"]:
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
			if x < -13.75 or x > 1.75 or w > 4.75 or v2(x, w).distance_to(C) < 2.30 or v2(x, w).distance_to(RIVER) < 0.62 or v2(x, w).distance_to(MONKS) < 0.62:
				continue
			var low := ends(x, w)
			if low < 1.12 and a < 0.55:
				continue
			low += rng.randf_range(-0.05, 0.11)
			var hue: String = REDS[clampi(roundi((TOP - low) / (TOP - 0.6) * 5.6 - 1.3 + rng.randf_range(-0.9, 0.9)), 0, 4)]      # (the longer, the older; the older, the darker)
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
	# lanterns between them, of iron: silk and an open flame would have been the end of the state
	for i in 17:
		var a := i * 2.399
		var d := 0.97 * sqrt((i + 0.5) / 17.0)
		var p := v2(-6.0 + 7.4 * cos(a) * d, -5.6 + 9.8 * sin(a) * d)
		var y := maxf(ends(p.x, p.y) + 0.55, 1.9) + 0.9 * absf(sin(i * 1.7))
		if p.distance_to(C) < 2.9 or p.distance_to(RIVER) < 0.8 or p.distance_to(MONKS) < 0.8:
			continue
		k.tube("fe", PackedVector3Array([Vector3(p.x, TOP, p.y), Vector3(p.x, y + 0.03, p.y)]), 0.006, 5)
		k.put(Stores._lantern(k), Transform3D(Basis(Vector3.UP, a), Vector3(p.x, y, p.y)))
		if i % 2 == 0:
			z.omni(Vector3(p.x, y - 0.2, p.y), TALLOW, 1.2, 7.0, {"role": "eve", "by": 0.12, "gi": 0.9, "fog": 0.4, "flick": 0.15})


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


## the Great Seal, as large as it needs to be: a thumb of black stone. Eight ribbons hold it, one for each office, a hand over the table; when all eight agree they cut,
## and it falls. The table has a hollow where it has fallen, for some two hundred years
static func _great(z: Node3D, k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(C.x, 0, C.y)))
	var oct := Cd.ring(8, 0.66 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0)
	k.prism("noir", Cd.ring(8, 0.76 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 0.0, 0.10, {"ch": 0.012, "bot": false})
	k.prism("noir", Cd.ring(8, 0.56 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 0.10, 0.80, {"ch": 0.0, "bot": false, "top": false})
	k.taper("noir", Cd.ring(8, 0.56 / cos(PI / 8.0), Vector2.ZERO, PI / 8.0), 0.80, oct, 0.86, {"bot": false, "top": false})
	k.prism("noir", oct, 0.86, 0.94, {"ch": 0.010})
	k.sol_cyl(Vector3.ZERO, 0.70, 0.94)
	# what it was last set to
	k.push(Transform3D(Basis(Vector3.UP, 0.06), Vector3(0.02, 0.941, -0.14)))
	k.quad("rb.le", Vector3(-0.17, 0.0, 0.25), Vector3(0.17, 0.0, 0.25), Vector3(0.17, 0.0, -0.25), Vector3(-0.17, 0.0, -0.25), Vector3.UP)
	k.lathe_at("wax.d", v2(-0.03, 0.150), PackedVector2Array([v2(0.036, 0.0), v2(0.039, 0.003), v2(0.034, 0.006), v2(0.023, 0.0056), v2(0.0215, 0.003), v2(0.0, 0.003)]), 24)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(-0.03, 0.0032, 0.150)))
	k.put(Craft.sign_of(k, 5, "wax.d", 0.030, 0.0025, "wax.d"), Transform3D.IDENTITY)
	k.pop()
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(0, 0.0012, 0)))      # nine lines of it
	for i in 9:
		var id: String = ["decree", "xanadu", "circle", "thread", "decree", "paradise", "xanadu", "rills", "thread"][i]
		k.song("ink.p", id, -0.135, 0.205 - 0.030 * i, 0.021, 0.0, 0.27 if i < 8 else 0.16)
	k.pop()
	k.pop()
	k.lathe_at("fe", v2(0.36, -0.20), PackedVector2Array([v2(0.0, 0.942), v2(0.030, 0.942), v2(0.044, 0.968), v2(0.040, 0.968), v2(0.026, 0.948), v2(0.0, 0.947)]), 16)      # the pan
	k.lathe_at("wax", v2(0.36, -0.20), PackedVector2Array([v2(0.038, 0.962), v2(0.0, 0.962)]), 16)
	k.tube("fe", PackedVector3Array([Vector3(0.395, 0.966, -0.18), Vector3(0.51, 0.985, -0.11)]), 0.005, 6, true)
	# the seal
	var y := 1.10
	k.prism("obs", Cd.rect2(-0.024, -0.024, 0.024, 0.024), y, y + 0.020, {"ch": 0.003})
	k.taper("obs", Cd.rect2(-0.017, -0.017, 0.017, 0.017), y + 0.020, Cd.rect2(-0.010, -0.010, 0.010, 0.010), y + 0.060, {"bot": false})
	k.lathe_z("bron", Vector3(0, y + 0.066, -0.003), 0.010, 0.006, 14)
	var g := PackedVector3Array()
	for i in 17:
		g.append(Vector3(cos(TAU * i / 16.0) * 0.022, y + 0.094, sin(TAU * i / 16.0) * 0.022))
	k.tube("bron", g, 0.0035, 6)
	k.tube("sk.#3c1210", PackedVector3Array([Vector3(0, y + 0.070, 0), Vector3(0.002, y + 0.094, 0.0)]), 0.004, 5)
	for i in 8:
		var a := TAU * (i + 0.5) / 8.0
		var o := Vector3(cos(a), 0, sin(a))
		var u := Vector3(-o.z, 0, o.x)
		var f := o * 0.022 + Vector3(0, y + 0.094, 0)
		var h := o * 2.05 + Vector3(0, TOP, 0)
		var out: Array = []
		for j in 25:
			var t := j / 24.0
			var c := f.lerp(h, t) + Vector3(0, -0.16 * sin(PI * t), 0)      # (it hangs through a little: it weighs nothing to speak of)
			var w := 0.022 * smoothstep(-0.02, 0.05, t) + 0.004
			var turn := 0.5 * sin(t * 5.0 + i)
			var q := (u * cos(turn) + o * sin(turn) * 0.6).normalized() * w
			out.append(PackedVector3Array([c - q, c + q]))
		k.sheet("sk.#3f1110", out, false, 1.0, true)
		k.put(_knife(k, i == 7), Transform3D(Basis(o, Vector3.UP, o.cross(Vector3.UP)), o * 0.55 + Vector3(0, 0.941, 0)))
		k.push(Transform3D(Basis(u, Vector3.UP, u.cross(Vector3.UP)), f.lerp(h, 0.115) + Vector3(0, -0.055, 0)))      # whose it is: a tag of bone
		k.bx("pt.#a89c84", -0.017, -0.034, -0.002, 0.017, 0.024, 0.002, 0.0008)
		k.put(Craft.sign_of(k, i, "bron.d", 0.022, 0.0012, "bron.d"), Transform3D(Basis.IDENTITY, Vector3(0, -0.004, 0.002)))
		k.pop()
	k.pop()
	z.spot(Vector3(C.x + 0.5, 7.3, C.y - 0.6), Vector3(C.x, 1.0, C.y), Color(1.0, 0.94, 0.84), 4.0, 9.5, 9.0, {"gi": 0.5, "fog": 1.2, "edge": 0.7, "spec": 0.12})
	z.omni(Vector3(C.x + 0.55, 1.25, C.y - 0.35), TALLOW, 0.30, 2.6, {"gi": 0.3, "fog": 0.0, "spec": 0.08})
	z.thing({"id": "seals.great", "p": Vector3(C.x, 1.15, C.y), "kind": "look", "reach": 3.4})
	z.thing({"id": "seals.wax", "p": Vector3(C.x, 0.95, C.y + 0.05), "kind": "read", "reach": 2.4})
	z.thing({"id": "seals.knives", "p": Vector3(C.x + 0.55, 0.95, C.y - 0.2), "kind": "look", "reach": 2.4})


## one knife for each office
static func _knife(k: Cd, used := false) -> String:
	var nm := "sealknife_old" if used else "sealknife"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO))
	Parts.raised(p, "steel", PackedVector2Array([v2(-0.125, 0.0), v2(-0.075, 0.013), v2(0.0, 0.011), v2(0.0, -0.008), v2(-0.075, -0.005)]) if not used else PackedVector2Array([v2(-0.064, 0.0045), v2(-0.050, 0.0085), v2(-0.022, 0.0070), v2(0.0, 0.0105), v2(0.0, -0.008), v2(-0.020, -0.0015), v2(-0.046, 0.0015)]), 0.0, 0.003)
	p.pop()
	p.tube("pt.#1c1712", PackedVector3Array([Vector3(0.0, 0.006, 0), Vector3(0.05, 0.007, 0.002), Vector3(0.095, 0.007, -0.001)]), [0.006, 0.008, 0.007], 8, true)
	return nm


## the first promise this house ever made: to the river, that it would be let go again at the other end. The only blue one; its end is kept wet
static func _river(z: Node3D, k: Cd) -> void:
	var c := Vector3(RIVER.x, 0, RIVER.y)
	k.put("ribbon_rb.bl", Transform3D(Basis(Vector3.UP, 0.6) * Basis.from_scale(Vector3(0.075, TOP - 0.21, 0.075)), c + Vector3(0, TOP, 0)))
	k.push(Transform3D(Basis.IDENTITY, c))
	k.lathe(STONE, PackedVector2Array([v2(0.36, 0.0), v2(0.36, 0.05), v2(0.31, 0.07), v2(0.29, 0.13), v2(0.36, 0.20), v2(0.375, 0.235), v2(0.345, 0.24), v2(0.30, 0.17)]), 40)
	k.lathe("noir", PackedVector2Array([v2(0.31, 0.19), v2(0.22, 0.12), v2(0.0, 0.10)]), 40)
	k.lathe("wa.brim", PackedVector2Array([v2(0.345, 0.222), v2(0.0, 0.222)]), 40)
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5) * Basis(Vector3.BACK, 0.7), Vector3(0.02, 0.215, 0.03)))
	k.lathe_z("pt.#a89c84", Vector3.ZERO, 0.070, 0.012, 32)
	k.put(Craft.sign_of(k, 5, "pt.#1d2b45", 0.042, 0.004, "pt.#1d2b45"), Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.012)))
	k.pop()
	for i in 4:
		var a := PI * 0.25 + PI * 0.5 * i
		var o := Vector3(cos(a), 0, sin(a)) * 0.56
		k.lathe_at("fe", v2(o.x, o.z), PackedVector2Array([v2(0.045, 0.0), v2(0.045, 0.012), v2(0.009, 0.020), v2(0.008, 0.52), v2(0.012, 0.53), v2(0.0, 0.545)]), 12)
		var e := Vector3(cos(a + PI * 0.5), 0, sin(a + PI * 0.5)) * 0.56
		k.tube("rope", PackedVector3Array([o + Vector3(0, 0.50, 0), o.lerp(e, 0.5) + Vector3(0, 0.40, 0), e + Vector3(0, 0.50, 0)]), 0.010, 6)
	k.sol_cyl(Vector3.ZERO, 0.56, 0.6)
	k.pop()
	z.omni(c + Vector3(0.2, 1.1, 0.5), Color(0.92, 0.96, 1.0), 0.45, 2.4, {"gi": 0.3, "fog": 0.0})
	z.thing({"id": "seals.river", "p": c + Vector3(0, 0.4, 0), "kind": "read", "reach": 2.8})


## THE OLDEST OF THEM ALL: eight hundred years long, and every year each ribbon comes down a little further. This one has long since reached the floor. It is laid there in folds, knee-high,
## between four rods, and its seal lies before it on the oak
static func _monks(z: Node3D, k: Cd) -> void:
	var c := Vector3(MONKS.x, 0, MONKS.y)
	k.push(Transform3D(Basis(Vector3.UP, -0.35), c))
	k.put("ribbon_rb.sf", Transform3D(Basis(Vector3.UP, 0.4) * Basis.from_scale(Vector3(0.095, TOP - 0.44, 0.095)), Vector3(0, TOP, 0)))
	k.bx(OAK, -0.31, 0.0, -0.13, 0.31, 0.035, 0.20, 0.008, "b")
	k.bx(OAK, -0.29, 0.035, -0.085, 0.29, 0.062, 0.085, 0.006, "b")
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = 800
	var n := 33
	for i in n:      # back and forth, back and forth; the lower the flatter
		var t := float(i) / n
		var y := 0.066 + 0.375 * pow(t, 1.16)
		var up := 0.375 * 1.16 * pow(t, 0.16) / n
		var s := 1.0 if i % 2 == 0 else -1.0
		var half := 0.236 + rng.randf_range(-0.012, 0.010)
		var off := rng.randf_range(-0.006, 0.006)
		for q: Array in [[-0.80, 0.02], [-0.35, 0.10], [0.20, 0.06], [0.72, 0.16], [0.96, 0.45], [1.0, 0.80]]:
			var p := Vector3(s * half * float(q[0]), y + up * float(q[1]), off)
			a.append(p + Vector3(0, 0, 0.048))
			b.append(p + Vector3(0, 0, -0.048))
	k.sheet("sk.#b87820", [a, b], false, 1.0, true)
	for q: Array in [[-0.272, -0.066], [0.272, -0.066], [0.272, 0.066], [-0.272, 0.066]]:
		k.lathe_at("fe", v2(q[0], q[1]), PackedVector2Array([v2(0.0085, 0.035), v2(0.0070, 0.60), v2(0.012, 0.608), v2(0.014, 0.622), v2(0.008, 0.636), v2(0.0, 0.640)]), 10)
	for y: float in [0.30, 0.56]:
		k.tube("fe", PackedVector3Array([Vector3(-0.272, y, -0.066), Vector3(0.272, y, -0.066), Vector3(0.272, y, 0.066), Vector3(-0.272, y, 0.066), Vector3(-0.272, y, -0.066)]), 0.0042, 6)
	# its other end: it comes out from under everything, and there is the seal, which nobody has moved for a long time
	var ea := PackedVector3Array()
	var eb := PackedVector3Array()
	for q: Array in [[0.02, 0.066, 0.050], [0.0, 0.064, 0.090], [-0.01, 0.040, 0.100], [-0.02, 0.039, 0.140], [-0.03, 0.042, 0.165]]:
		ea.append(Vector3(float(q[0]) + 0.046, q[1], q[2]))
		eb.append(Vector3(float(q[0]) - 0.046, q[1], q[2]))
	k.sheet("sk.#b87820", [ea, eb], false, 1.0, true)
	k.put(_seal(k, "rb.dk", 5), Transform3D(Basis(Vector3.UP, 0.2) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis.from_scale(Vector3(1.5, 1.5, 1.5)), Vector3(-0.03, 0.050, 0.125)))
	k.put(_letter(k, 1), Transform3D(Basis(Vector3.UP, 0.12) * Basis(Vector3.RIGHT, -0.12), Vector3(0.262, 0.47, 0.092)))      # the tag, tied to a rod
	k.tube("rope", PackedVector3Array([Vector3(0.262, 0.565, 0.090), Vector3(0.272, 0.585, 0.072), Vector3(0.281, 0.582, 0.062)]), 0.0022, 5)
	k.pop()
	k.sol_cyl(c, 0.33, 0.62)
	z.omni(c + Vector3(-0.2, 1.1, 0.5), Color(1.0, 0.92, 0.78), 0.50, 2.4, {"gi": 0.3, "fog": 0.0})
	z.thing({"id": "seals.monks", "p": c + Vector3(0, 0.45, 0), "kind": "read", "reach": 2.8})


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
	Rooms.furnish(z, r, list, PALE)
	# the book everything here is entered in, and whoever enters it
	Rooms.furnish(z, r, [["xanadu_court_table", -7.7, -0.2, 90.0], ["xanadu_common_desk", -8.1, -7.7, 90.0], ["xanadu_common_stool", -7.3, -7.7, 0.0], ["xanadu_common_desk", -8.1, 2.3, 90.0], ["xanadu_common_stool", -7.3, 2.3, 0.0], ["xanadu_common_desk", -8.1, 7.3, 90.0], ["xanadu_common_stool", -7.3, 7.3, 0.0]], PALE)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-13.62, 0.83, -5.7)))
	_book(k, 0.52, 0.72, 0.13)
	k.pop()
	k.put(Bath.pad(k, "wo.#3b352f", 0.60, 0.60, 0.06), Transform3D(Basis.IDENTITY, Vector3(-14.55, 0.42, -5.7)))
	k.bx(OAK, -14.88, 0.0, -6.02, -14.22, 0.42, -5.38, 0.012)
	k.put(Bath.stem(k, 1.45), Transform3D(Basis.IDENTITY, Vector3(-13.6, 0, -4.05)))
	z.omni(Vector3(-13.5, 1.62, -4.05), TALLOW, 1.0, 6.0, {"role": "eve", "by": 0.3, "gi": 0.8, "fog": 0.3, "flick": 0.5})
	# where they go up to hang one
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.95, 0, 1.9)))
	for e: float in [-1.0, 1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3.ZERO))
		for s: float in [-1.0, 1.0]:
			k.tube(OAK, PackedVector3Array([Vector3(s * 0.42, 0.06, 1.05), Vector3(s * 0.24, 5.3, 0.08)]), 0.034, 6, true)
			k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.42, 0.09, 1.05)))
			k.lathe_z("fe", Vector3(0, 0, -0.02), 0.09, 0.04, 14)
			k.lathe_z("fe", Vector3.ZERO, 0.088, -0.02, 14)
			k.pop()
		for i in 17:
			var t := (i + 0.6) / 17.6
			var w := lerpf(0.42, 0.24, t)
			k.tube(OAK, PackedVector3Array([Vector3(-w, 0.06 + 5.24 * t, lerpf(1.05, 0.08, t)), Vector3(w, 0.06 + 5.24 * t, lerpf(1.05, 0.08, t))]), 0.019, 5)
		k.pop()
	k.bx(OAK, -0.32, 5.30, -0.22, 0.32, 5.34, 0.22, 0.006)
	k.put(Shed.basket(k, "sk.#5a1614", 0.20), Transform3D(Basis.IDENTITY, Vector3(0.0, 5.34, 0.0)))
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
		k.sheet(["sk.#5a1614", "sk.#6d1f1a", "sk.#33100f"][i % 3], rows, false, 1.0, true)
	k.put(Street._cat(k, 3), Transform3D(Basis(Vector3.UP, 2.4), Vector3(1.22, 0.40, -15.5)))
	z.thing({"id": "seals.book", "p": Vector3(-13.6, 1.0, -5.7), "kind": "read", "reach": 2.8})
	z.thing({"id": "seals.cut", "p": Vector3(1.2, 0.5, -15.5), "kind": "take", "reach": 2.6})
	z.thing({"id": "seals.ladder", "p": Vector3(0.95, 1.7, 1.9), "kind": "look", "reach": 3.0})
	z.thing({"id": "seals.drawers", "p": Vector3(2.5, 1.4, -11.0), "kind": "read", "reach": 2.6})


## a great book lying open: w across a page, h its height, t how thick it is. Its spine runs along z
static func _book(k: Cd, w: float, h: float, t: float) -> void:
	k.bx("le.#2f2119", -w - 0.03, 0.0, -h * 0.5 - 0.02, w + 0.03, 0.016, h * 0.5 + 0.02, 0.005)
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
	k.tube("sk.#5a1614", PackedVector3Array([Vector3(0.02, 0.016 + t * 0.62, -h * 0.46), Vector3(0.03, 0.02 + t * 0.62, h * 0.3), Vector3(0.05, 0.05, h * 0.5 + 0.03), Vector3(0.07, -0.16, h * 0.5 + 0.05)]), 0.006, 5)


# ------------------------------------------------------------------ the wax
## it boiled over once: down the front of the range and two paces into the room. Nobody has scraped it off; it has gone dark, and hard as horn
const FLOW := [[-2.9, 10.0, 0.62], [-3.2, 11.0, 0.74], [-2.2, 11.6, 0.68], [-4.0, 11.7, 0.52], [-1.1, 11.6, 0.50], [-3.1, 12.3, 0.44], [-4.7, 12.2, 0.27], [-2.0, 12.5, 0.24], [0.0, 11.45, 0.28], [-3.5, 9.2, 0.26]]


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


## ... the skins, stretched on their frames before the light, until they are what one writes on
const PANES := [-13.25, -10.35, -7.45, -4.55, -1.65, 1.25]
static func _wax(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"head": "trap", "orders": [[0.12, -0.04, OAK]], "rev": LIME, "deep": 0.6, "open": true, "sill": LIME}
	var west: Array = []
	for x: float in [2.375, -2.425]:
		west.append(pane.merged({"x": x, "y": 2.2, "w": 1.0, "h": 1.5, "rev": "wax.w", "sill": "wax.w", "lamp": [DAY, 2.8, 12.0, 0.6]}))
	var south: Array = []
	for x: float in PANES:
		south.append(pane.merged({"x": -6.0 - x, "y": 0.90, "w": 0.84, "h": 1.34, "rev": "wax.w", "sill": "wax.w"}))
	var r := Rooms.dress(z, "seals.wax", {"floor": {"key": "flag.w", "border": [[0.30, STONE]]}, "bands": [[0.0, 0.16, STONE, 0.02], [0.16, 99.0, "wax.w"]],
		"door": {"o": {"head": "trap", "orders": [[0.20, -0.04, STONE]], "rev": STONE, "sill": STONE}},
		"ceil": {"k": "beams", "beam": OAK, "bracket": OAK, "gold": OAK, "gap": 1.5, "board": "smok.w", "h": 0.32, "w": 0.24, "wells": [Cd.ring(8, 0.80, v2(0.0, 10.2), PI / 8.0)]}}, {"win": {3: west, 2: south}})
	_flood(z, k)
	_range(z, k)
	_stuck(z, k)
	_skins(z, k)
	_reels(z, k, r)
	Rooms.furnish(z, r, [["xanadu_common_bed", -7.9, -4.2, 90.0], ["xanadu_common_bed", -7.9, -1.5, 90.0], ["xanadu_common_workbench", 0.4, 3.0, 8.0], ["xanadu_common_stool", 0.6, 2.1, 30.0], ["xanadu_works_weigh_scale", 4.6, 3.2, 0.0], ["xanadu_common_chest", -8.55, -2.85, 90.0], ["xanadu_common_robe_rack", 8.4, 4.6, -90.0]], PALE)
	for q: Array in [[-10.6, 11.4], [-4.5, 14.9], [0.9, 14.9]]:
		k.put(Old.hoop(k, 1.55, 0.40), Transform3D(Basis.IDENTITY, Vector3(q[0], 4.68, q[1])))
		z.omni(Vector3(q[0], 3.35, q[1]), TALLOW, 1.3, 7.5, {"role": "eve", "by": 0.0, "gi": 1.0, "fog": 0.4, "flick": 0.12, "spec": 0.2})
	z.probe(Vector3(-6.0, 2.4, 13.2), Vector3(18.4, 5.4, 12.0), {"interior": true, "box": true, "off": Vector3(-0.6, 0.2, -1.0)})
	z.thing({"id": "wax.flood", "p": Vector3(-3.4, 0.15, 12.0), "kind": "look", "reach": 4.0})


static func _flood(_z: Node3D, k: Cd) -> void:
	var g := 0.046
	var b: Variant = k.buf("wax.d")
	var nx := 158
	var nz := 140
	var x0 := -6.4
	var z0 := 7.7
	var H := {}
	for i in nx + 1:
		for j in nz + 1:
			H[Vector2i(i, j)] = _thick(x0 + g * i, z0 + g * j)
	for i in nx:
		for j in nz:
			var at: Array = []      # (this cell as far as there is wax on it)
			var c: Array = [Vector2i(i, j), Vector2i(i + 1, j), Vector2i(i + 1, j + 1), Vector2i(i, j + 1)]
			for e in 4:
				var p: Vector2i = c[e]
				var q: Vector2i = c[(e + 1) % 4]
				var hp: float = H[p]
				var hq: float = H[q]
				if hp > 0.0:
					at.append(v2(x0 + g * p.x, z0 + g * p.y))
				if (hp > 0.0) != (hq > 0.0):
					var lo := v2(x0 + g * p.x, z0 + g * p.y)
					var hi := v2(x0 + g * q.x, z0 + g * q.y)
					if hp <= 0.0:
						var t := lo
						lo = hi
						hi = t
					for turn in 9:      # (where exactly it ends)
						var m := (lo + hi) * 0.5
						if _thick(m.x, m.y) > 0.0:
							lo = m
						else:
							hi = m
					at.append(lo)
			if at.size() < 3:
				continue
			var base: int = b.v.size()
			for p: Vector2 in at:
				var s := 0.012
				var N := Vector3(_thick(p.x - s, p.y) - _thick(p.x + s, p.y), 2.0 * s, _thick(p.x, p.y - s) - _thick(p.x, p.y + s)).normalized()
				b.v.append(k.xf * Vector3(p.x, maxf(0.0, _thick(p.x, p.y)) + 0.002, p.y))
				b.n.append((k.xf.basis * N).normalized())
				b.t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
				b.u.append(p)
			for e in range(1, at.size() - 1):
				b.i.append_array(PackedInt32Array([base, base + e, base + e + 1]))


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
	k.sheet("wax.d", rows, false, 1.0, true)


static func _range(z: Node3D, k: Cd) -> void:
	k.bx("brk.s", -2.6, 0.0, 9.4, 3.0, 0.80, 11.0, 0.02)
	k.bx(STONE, -2.66, 0.80, 9.34, 3.0, 0.86, 11.06, 0.012)
	k.sol_box(-2.66, 0.0, 9.34, 3.0, 0.95, 11.06)
	_skirt(k, PackedVector2Array([v2(-2.64, 9.36), v2(-0.2, 9.36), v2(-0.2, 9.9), v2(1.1, 9.9), v2(1.1, 11.04), v2(-2.64, 11.04)]), 0.86, 0.03, 0.7, 0.80, 0.5)
	k.flat("wax.d", Cd.rect2(-2.4, 9.6, 0.9, 10.8), 0.876, true)
	for i in 4:
		for j in 2:
			var c := v2(-1.95 + 1.30 * i, 9.80 + 0.80 * j)
			k.lathe_at("bron.d", c, PackedVector2Array([v2(0.20, 0.87), v2(0.31, 0.93), v2(0.35, 1.08), v2(0.34, 1.26), v2(0.37, 1.28), v2(0.33, 1.29), v2(0.31, 1.24)]), 26)
			k.lathe_at("wax", c, PackedVector2Array([v2(0.325, 1.255 if i < 2 else 1.20), v2(0.16, 1.27 if i < 2 else 1.205), v2(0.0, 1.265 if i < 2 else 1.20)]), 26)
			for s: float in [-1.0, 1.0]:
				k.tube("bron.d", PackedVector3Array([Vector3(c.x + s * 0.33, 1.16, c.y - 0.06), Vector3(c.x + s * 0.43, 1.20, c.y - 0.04), Vector3(c.x + s * 0.43, 1.20, c.y + 0.04), Vector3(c.x + s * 0.33, 1.16, c.y + 0.06)]), 0.012, 6)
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
	k.taper("fe.w", sq, 2.30, Cd.rect2(-0.62, 9.58, 0.62, 10.82), 4.70, {"top": false, "bot": false})
	k.taper("fe.w", Cd.inset(sq, -0.03), 2.22, Cd.inset(sq, -0.03), 2.34, {"top": false, "bot": false})
	k.band("fe.w", Cd.inset(sq, -0.03), sq, 2.22, false)
	k.taper("pt.#100b09", sq, 2.22, sq, 2.30, {"top": false, "bot": false, "in": true})
	k.taper("pt.#100b09", sq, 2.30, Cd.rect2(-0.60, 9.60, 0.60, 10.80), 4.70, {"top": false, "bot": false, "in": true})
	k.pop()
	k.lathe_at("fe.w", v2(0.0, 10.2), PackedVector2Array([v2(0.70, 4.62), v2(0.62, 4.74), v2(0.62, 5.2)]), 24)
	for q: Vector2 in [v2(-2.6, 9.4), v2(-2.6, 11.0), v2(2.8, 11.0)]:
		k.tube("iron", PackedVector3Array([Vector3(q.x, 2.3, q.y), Vector3(q.x, 5.0, q.y)]), 0.018, 6)
	Garden.steam(z, Vector3(0.7, 1.35, 10.2), 0.7, {"n": 16, "size": 0.9, "up": 0.5, "a": 0.10, "life": 3.0, "col": Color(0.95, 0.86, 0.82), "far": 30.0})
	z.omni(Vector3(0.7, 1.9, 10.2), FIRE, 0.8, 4.5, {"flick": 0.6, "gi": 0.8, "fog": 0.5})
	z.thing({"id": "wax.kettles", "p": Vector3(-1.0, 1.2, 11.1), "kind": "look", "reach": 3.0})


## what was standing in its way
static func _stuck(z: Node3D, k: Cd) -> void:
	# a chair
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(-4.05, 0.0, 11.7)))
	for q: Array in [[-0.21, -0.20, 1.12], [0.21, -0.20, 1.12], [-0.21, 0.20, 0.46], [0.21, 0.20, 0.46]]:
		k.tube(OAK, PackedVector3Array([Vector3(q[0], 0.0, q[1]), Vector3(q[0], q[2], float(q[1]) - (0.06 if float(q[2]) > 1.0 else 0.0))]), 0.020, 7, true)
	k.bx(OAK, -0.25, 0.43, -0.24, 0.25, 0.47, 0.25, 0.01)
	for y: float in [0.72, 0.88, 1.04]:
		k.bx(OAK, -0.21, y, -0.27, 0.21, y + 0.07, -0.235, 0.006)
	_skirt(k, Cd.rect2(-0.25, -0.24, 0.25, 0.25), 0.47, 0.05, 4.2, 0.48, 0.16)
	k.flat("wax.d", Cd.rect2(-0.12, -0.11, 0.12, 0.12), 0.481, true)
	k.sol_box(-0.27, 0.0, -0.27, 0.27, 0.5, 0.27)
	k.pop()
	# and the cat went over it, before it was cold
	for i in 22:
		var t := i / 21.0
		var c := v2(lerpf(-6.0, -0.4, t), 12.9 - 1.3 * t + 0.25 * sin(t * 5.0))
		var d := v2(5.6, -1.3 + 1.25 * cos(t * 5.0)).normalized()
		var u := v2(-d.y, d.x)
		c += u * (0.045 if i % 2 else -0.045)
		var y := _thick(c.x, c.y)
		if y < 0.03:
			continue
		for q: Array in [[0.0, 0.0, 0.013], [0.021, -0.014, 0.006], [0.026, -0.005, 0.006], [0.026, 0.005, 0.006], [0.021, 0.014, 0.006]]:
			var e := c + d * float(q[0]) + u * float(q[1])
			k.flat("pt.#150b0a", Cd.ring(8, q[2], e), _thick(e.x, e.y) + 0.0035, true)
	z.thing({"id": "wax.chair", "p": Vector3(-4.05, 0.8, 11.7), "kind": "look", "reach": 2.8})
	z.thing({"id": "wax.cat", "p": Vector3(-5.2, 0.1, 12.7), "kind": "look", "reach": 2.6})


## skins on their frames, two deep along the south wall: the light comes through them as through a hand
static func _skins(z: Node3D, k: Cd) -> void:
	for i in PANES.size():      # one before each window
		var x: float = PANES[i]
		k.put(_skin(k, i % 4, "calf"), Transform3D(Basis(Vector3.UP, PI + 0.012 * sin(i * 1.7)) * Basis(Vector3.RIGHT, -0.05), Vector3(x, 0.0, 18.42)))
		k.sol_box(x - 0.86, 0.0, 18.10, x + 0.86, 2.4, 18.62)
		z.area(Vector3(x, 1.55, 18.30), Vector3(0, -0.12, -1).normalized(), 0.95, 1.35, Color(1.0, 0.86, 0.66), 1.9, 10.0, {"role": "day", "gi": 1.4, "fog": 0.8, "spec": 0.12})
		z.area(Vector3(x, 1.55, 18.55), Vector3(0, 0, 1), 0.8, 1.2, DAY, 0.7, 1.6, {"role": "day", "gi": 0.0, "nogi": true, "fog": 0.0, "spec": 0.0})      # (what gets past it, on the wall)
	for q: Array in [[-13.6, 14.9, 128.0, 1], [-9.0, 15.9, 197.0, 3], [-3.2, 16.0, 168.0, 0], [1.35, 14.6, 236.0, 2]]:      # and those that are done, or have not had their turn
		k.put(_skin(k, q[3], "calf.n"), Transform3D(Basis(Vector3.UP, deg_to_rad(q[2])) * Basis(Vector3.RIGHT, -0.07), Vector3(q[0], 0.0, q[1])))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.6, 2.2)
	# whoever scrapes them stands here: a round iron with a handle in its middle, a bucket of chalk
	k.lathe_at("oak", v2(-8.05, 15.1), PackedVector2Array([v2(0.17, 0.0), v2(0.19, 0.30), v2(0.18, 0.305), v2(0.16, 0.04), v2(0.0, 0.03)]), 20)
	k.lathe_at("pt.#b9b3a5", v2(-8.05, 15.1), PackedVector2Array([v2(0.175, 0.24), v2(0.10, 0.27), v2(0.0, 0.28)]), 20)
	for y: float in [0.07, 0.23]:
		k.lathe_at("fe", v2(-8.05, 15.1), PackedVector2Array([v2(0.178 + 0.02 * y / 0.3, y), v2(0.180 + 0.02 * y / 0.3, y + 0.025)]), 20)
	k.sol_cyl(Vector3(-8.05, 0, 15.1), 0.19, 0.3)
	z.thing({"id": "wax.skins", "p": Vector3(-6.3, 1.3, 16.9), "kind": "look", "reach": 4.0})


## the half of a calf's outline, from the neck down its right side to the tail
const HIDE := [[0.0, 0.76], [0.09, 0.80], [0.15, 0.72], [0.19, 0.60], [0.31, 0.62], [0.46, 0.72], [0.54, 0.68], [0.50, 0.55], [0.42, 0.42], [0.385, 0.22], [0.39, 0.0], [0.41, -0.20], [0.455, -0.36], [0.55, -0.50], [0.545, -0.62], [0.43, -0.60], [0.29, -0.565], [0.16, -0.62], [0.07, -0.74], [0.0, -0.73]]


static func _skin(k: Cd, j: int, key := "calf.n") -> String:
	var nm := "parchment_%d%s" % [j, "_n" if key == "calf.n" else ""]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	const W := 0.72
	const H := 2.52
	const MID := 1.56
	for s: float in [-1.0, 1.0]:
		p.bx("oak", s * W - 0.035, 0.0, -0.030, s * W + 0.035, H + 0.10, 0.030, 0.006)
		p.tube("oak", PackedVector3Array([Vector3(s * (W - 0.05), 1.60, -0.03), Vector3(s * (W - 0.09), 0.0, -0.60)]), 0.020, 6, true)
	for y: float in [0.56, H]:
		p.bx("oak", -W - 0.09, y - 0.032, -0.022, W + 0.09, y + 0.032, 0.022, 0.006)
	# it is drawn out by cords to every side, and gives where there is none
	var half: Array = []
	for i in HIDE.size():
		var q: Array = HIDE[i]
		half.append(v2(float(q[0]) * (1.0 + 0.03 * sin(i * 1.9 + j * 2.0)), float(q[1]) * (1.0 + 0.02 * sin(i * 2.3 + j))))
	var line := PackedVector2Array(half)
	for i in range(half.size() - 2, 0, -1):
		var q: Vector2 = half[i]
		line.append(v2(-q.x * (1.0 + 0.03 * sin(i * 2.7 + j)), q.y + 0.014 * sin(i * 1.3 + j * 3.0)))
	var ties := line.duplicate()
	for turn in 2:
		var next := PackedVector2Array()
		for i in line.size():
			var a := line[i]
			var b := line[(i + 1) % line.size()]
			next.append(a.lerp(b, 0.25))
			next.append(a.lerp(b, 0.75))
		line = next
	line = Cd.moved(line, v2(0, MID))
	for back: bool in [false, true]:
		p.plate(key, line, -0.002 if back else 0.002, {"pic": true, "box": Rect2(-0.62, MID - 0.86, 1.24, 1.72), "back": back})
	for i in ties.size():
		var q := (line[(i * 4 + 1) % line.size()] + line[(i * 4 + 2) % line.size()]) * 0.5 - v2(0, MID)
		var d := q.normalized()
		var t := minf((W - 0.03) / maxf(absf(d.x), 1e-4), (H - 0.03 - MID) / maxf(d.y, 1e-4) if d.y > 0.0 else (MID - 0.59) / maxf(-d.y, 1e-4))
		p.tube("rope", PackedVector3Array([Vector3(q.x * 0.985, MID + q.y * 0.985, 0.004), Vector3(d.x * t, MID + d.y * t, 0.012)]), 0.0035, 5)
		p.ball("calf.d", Vector3(q.x * 0.975, MID + q.y * 0.975, 0.004), 0.013, 6)      # (a pebble tied into its edge)
		p.push(Transform3D(Basis.IDENTITY, Vector3(d.x * (t + 0.02), MID + d.y * (t + 0.02), 0.0)))
		p.lathe_z("oak", Vector3(0, 0, 0.026), 0.011, 0.045, 7)
		p.pop()
	return nm


## silk by the reel, on five rods: a promise is cut from it by the arm's length. And the sticks of wax, hung up to harden
static func _reels(z: Node3D, k: Cd, r: Dictionary) -> void:
	Sets.on(z, r, 0, func(_L: float) -> void:
		for x: float in [1.12, 3.62, 6.12, 8.62]:
			k.bx(OAK, x - 0.032, 0.0, 0.0, x + 0.032, 2.74, 0.30, 0.006, "n")
			k.sol_box(x - 0.04, 0.0, 0.0, x + 0.04, 2.74, 0.36)
		k.bx(OAK, 1.02, 2.74, 0.0, 8.72, 2.79, 0.36, 0.006, "n")
		k.bx(OAK, 1.02, 0.30, 0.0, 8.72, 0.34, 0.34, 0.006, "n")
		for j in 5:
			var y := 0.70 + 0.445 * j
			for a in 3:
				var x0 := 1.152 + 2.5 * a
				k.tube("fe", PackedVector3Array([Vector3(x0, y, 0.19), Vector3(x0 + 2.436, y, 0.19)]), 0.011, 7)
				var x := x0 + 0.10
				var i := 0
				while x < x0 + 2.34:
					if (i * 5 + j * 7 + a * 3) % 17 != 0:
						k.put(_spool(k, (i / 4 + j * 2 + a) % 3, (i * 7 + j * 5 + a) % 4), Transform3D(Basis(Vector3.RIGHT, 0.10 * sin(i * 2.1 + j)), Vector3(x, y, 0.19)))
					x += 0.158
					i += 1
		for j in 3:
			k.tube(OAK, PackedVector3Array([Vector3(-8.7, 2.45 - 0.52 * j, 0.20), Vector3(-2.4, 2.45 - 0.52 * j, 0.20)]), 0.018, 6, true)
			for x: float in [-8.6, -5.5, -2.5]:
				k.bx(OAK, x - 0.02, 2.42 - 0.52 * j, 0.0, x + 0.02, 2.47 - 0.52 * j, 0.22, 0.004)
			for i in 58:
				if (i * 7 + j * 11) % 13 == 0:
					continue
				var x := -8.45 + 0.103 * i
				if absf(x + 5.5) < 0.05:
					continue
				k.put(_stick(k, (i / 6 + j) % 3), Transform3D(Basis(Vector3.BACK, 0.05 * sin(i * 2.3)), Vector3(x, 2.44 - 0.52 * j, 0.20))))
	z.thing({"id": "wax.reels", "p": Vector3(-1.0, 1.7, 7.7), "kind": "take", "reach": 2.6})
	z.thing({"id": "wax.sticks", "p": Vector3(-11.5, 1.8, 7.8), "kind": "take", "reach": 2.6})


## a reel on its rod (along x), its end hanging down in front
static func _spool(k: Cd, dye: int, full: int) -> String:
	var nm := "spool_%d_%d" % [dye, full]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 34.0)
	var key: String = ["sk.#5a1614", "sk.#4c1211", "sk.#641a17"][dye]
	var r: float = [0.128, 0.112, 0.088, 0.060][full]
	p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3.ZERO))
	for s: float in [-1.0, 1.0]:
		p.lathe(OAK, PackedVector2Array([v2(0.012, 0.074 * s - 0.0035), v2(0.140, 0.074 * s - 0.0035), v2(0.143, 0.074 * s), v2(0.140, 0.074 * s + 0.0035), v2(0.012, 0.074 * s + 0.0035)]), 22)
	p.lathe(key, PackedVector2Array([v2(r - 0.002, -0.070), v2(r, -0.035), v2(r - 0.001, 0.0), v2(r + 0.001, 0.035), v2(r - 0.002, 0.070)]), 22)
	p.pop()
	var long: float = [0.20, 0.09, 0.15, 0.24][full] + 0.02 * dye
	var w := 0.060
	var rows: Array = []
	for i in 7:
		var t := i / 6.0
		var q := Vector3(0.004 * sin(t * 5.0 + full), -long * t, r + 0.001 + 0.006 * sin(t * 4.0 + dye))
		var a := 0.35 * sin(t * 3.0 + full * 2.0) * t
		rows.append(PackedVector3Array([q - Vector3(cos(a), 0, sin(a)) * w, q + Vector3(cos(a), 0, sin(a)) * w]))
	p.sheet(key, rows, false, 1.0, true)
	return nm


static func _stick(k: Cd, j: int) -> String:
	var nm := "waxstick_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var key: String = ["wax", "wax.d", "wax"][j]
	p.tube("rope", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.09, 0)]), 0.003, 4)
	p.lathe(key, PackedVector2Array([v2(0.0, -0.36), v2(0.013, -0.355), v2(0.017, -0.33), v2(0.014, -0.20), v2(0.012, -0.10), v2(0.004, -0.085)]), 8)
	return nm
