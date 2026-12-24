extends RefCounted
## THE GUARD (2026-12-24): *And all should cry, Beware! Beware!* They are called the Biwēr after their cry, and for a hundred and ninety years there has been nothing to
## beware of. Peace has gone to their heads *(p)*: the drill has become a dance, with ribbons, three times round and with lowered eyes; the armoury is a jewel case; the
## barrack is two water lilies, one that opens for the night watch and one that opens for the day; and the pack beasts are painted as the citadel's domes, so that when the
## court goes travelling it has the citadel with it. In one corner of the armoury, behind a canvas, stand twelve muskets that nobody has tied anything to.
## Local axes: x east, z south, y 0 = the rooms' floor (world 1.4). The yard and the lane are open: their walls are the outsides of the houses (cd_shell_guard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Arms := preload("res://citadel/cd_guard_arms.gd")
const Stable := preload("res://citadel/cd_guard_stable.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const YARD := -0.1                                   # the drill yard's floor
const C := Vector3(8.9, YARD, -8.0)                  # its mast
const DAYS := Vector2(-11.5, -12.2)                  # the lily of the day watch
const NIGHTS := Vector2(-11.5, -23.8)                # and the night watch's, under its leaf
const RED := "#e06a93"


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_yard(z)
	_barrack(z)
	Arms.build(z)
	Stable.build(z)
	z.bounce(Vector3(-11.5, 2.5, -18.0), Vector3(13.6, 6.2, 24.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(6.7, 3.0, -23.0), Vector3(21.2, 7.2, 14.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-2.0, 3.9, 9.0), Vector3(38.6, 9.0, 18.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-4.3, -1.0, -15.2), Vector3(31.0, 21.0, 14.5)), "out": true, "exp": 1.0, "fog": 0.4},
		{"box": AABB(Vector3(-32.0, -1.0, -14.6), Vector3(13.4, 21.0, 13.9)), "out": true, "exp": 1.0, "fog": 0.4},
		{"box": AABB(Vector3(-19.0, -1.0, -5.3), Vector3(14.8, 21.0, 4.5)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(23.6, 0.05, -8.0), 90.0])


# ------------------------------------------------------------------ the drill yard
static func _yard(z: Node3D) -> void:
	var k: Cd = z.k
	var P := Cd.rect2(-3.6, -14.6, 21.0, -1.4)
	k.flat("cu.cm", P, YARD, true)
	k.sol_floor(P, YARD)
	k.band("cu.bk", P, Cd.inset(P, 0.42), YARD + 0.004, true)
	# the way of the dance, let into the floor: twelve go one way round and twelve the other, over and under, and as the plait grows the ribbons shorten, so the
	# second round is nearer in than the first and the third nearer than the second
	for j in 3:
		_braid(k, C, 5.25 - 1.02 * j, YARD + 0.006)
	k.push(Transform3D(Basis.IDENTITY, C))
	for q: Array in [[6.12, 6.20, "cu.bk"], [1.52, 1.60, "cu.bk"]]:
		var ring := Cd.ring(72, q[1])
		k.band(q[2], ring, Cd.ring(72, q[0]), 0.007, true)
	k.pop()
	mast(k)
	k.sol_cyl(C, 1.05, 0.34)
	k.sol_cyl(C, 0.52, 9.0)
	# those who have had the command: whoever takes it over is made into a post, and gives his hat
	for j in 8:
		var w := (-13.7 + 1.08 * j) if j < 4 else (-5.55 + 1.08 * (j - 4))
		k.put(captain(k, j), Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.10 * sin(j * 2.7)), Vector3(20.05, YARD, w)))
		k.sol_cyl(Vector3(20.05, YARD, w), 0.28, 1.8)
	# three eyes of straw. They have become very good at missing them
	for j in 3:
		var x := 13.6 + 2.35 * j
		k.put(_butt(k), Transform3D(Basis(Vector3.UP, PI), Vector3(x, YARD, -2.05)))
		k.sol_box(x - 0.6, YARD, -2.4, x + 0.6, YARD + 1.9, -1.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = 190
	for i in 54:
		var j := i % 3
		var a := rng.randf() * TAU
		var d := rng.randf_range(0.64, 1.10) if i % 9 else 0.60
		var x := 13.6 + 2.35 * j + cos(a) * d
		var y := YARD + 1.36 + sin(a) * d
		if y < 0.15:
			continue
		var way := Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(-0.20, 0.05), 1.0).normalized()
		k.put(_arrow(k, i % 2), Transform3D(Basis.looking_at(-way, Vector3.UP), Vector3(x, y, -1.34 + 0.04 * (y - YARD))))
	# what they dance to: a kettle drum, two long horns, a row of bells; and the basket of ribbons
	k.put(_kettle(k), Transform3D(Basis(Vector3.UP, 0.3), Vector3(-2.35, YARD, -6.35)))
	k.sol_cyl(Vector3(-2.35, YARD, -6.35), 0.62, 1.0)
	k.put(_horns(k), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-2.7, YARD, -13.0)))
	k.sol_box(-3.2, YARD, -14.1, -2.2, YARD + 0.8, -11.9)
	k.put(_ribbons_kept(k), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-2.9, YARD, -7.9)))
	k.sol_cyl(Vector3(-2.9, YARD, -7.9), 0.34, 0.5)
	for q: Array in [[4.0, -14.12], [13.8, -14.12]]:      # two benches along the jewel case
		k.push(Transform3D(Basis.IDENTITY, Vector3(q[0], YARD, q[1])))
		k.sb("lq.cr", -1.5, 0.40, -0.24, 1.5, 0.47, 0.24, 0.012)
		for s: float in [-1.0, 1.0]:
			k.bx("brass", s * 1.2 - 0.07, 0.0, -0.18, s * 1.2 + 0.07, 0.40, 0.18, 0.01)
		k.pop()
	for q: Array in [[-3.2, -1.9], [20.5, -1.9], [20.5, -14.1], [-3.2, -14.2]]:      # four lamps, for the night watch dances too
		k.put(Shed.lantern(k, "wh", 1), Transform3D(Basis.IDENTITY, Vector3(q[0], YARD + 2.9, q[1])))
		k.tube("iron", PackedVector3Array([Vector3(q[0], YARD, q[1]), Vector3(q[0], YARD + 3.2, q[1])]), 0.028, 8, true)
		z.omni(Vector3(q[0], YARD + 2.6, q[1]), WARM, 2.4, 13.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.4})
	# where one comes in from the forest
	var G := PackedVector2Array([v2(21.0, -9.6), v2(26.4, -9.6), v2(26.4, -6.4), v2(21.0, -6.4)])
	var rise := func(x: float) -> float: return lerpf(YARD, -0.56, smoothstep(21.0, 26.4, x))
	var rows: Array = []
	for j in 7:
		var w := -9.6 + 3.2 * j / 6.0
		var row := PackedVector3Array()
		for i in 13:
			var x := lerpf(21.0, 26.4, i / 12.0)
			row.append(Vector3(x, rise.call(x), w))
		rows.append(row)
	k.sheet("cu.cm", rows, false, -1.0)
	k.sol_hull(PackedVector3Array([Vector3(20.9, YARD, G[0].y), Vector3(20.9, YARD, G[2].y), Vector3(23.7, rise.call(23.7) + 0.01, G[0].y), Vector3(23.7, rise.call(23.7) + 0.01, G[2].y), Vector3(20.9, -1.4, G[0].y), Vector3(20.9, -1.4, G[2].y), Vector3(23.7, -1.4, G[0].y), Vector3(23.7, -1.4, G[2].y)]))
	k.sol_hull(PackedVector3Array([Vector3(23.7, rise.call(23.7) + 0.01, G[0].y), Vector3(23.7, rise.call(23.7) + 0.01, G[2].y), Vector3(26.6, -0.56, G[0].y), Vector3(26.6, -0.56, G[2].y), Vector3(23.7, -1.4, G[0].y), Vector3(23.7, -1.4, G[2].y), Vector3(26.6, -1.4, G[0].y), Vector3(26.6, -1.4, G[2].y)]))
	z.thing({"id": "guard.mast", "p": C + Vector3(0, 1.4, 0), "kind": "use", "reach": 3.2})
	z.thing({"id": "guard.knot", "p": C + Vector3(0, 8.7, 0), "kind": "look", "reach": 11.0})
	z.thing({"id": "guard.braid", "p": C + Vector3(4.2, 0.1, 0), "kind": "look", "reach": 3.0})
	z.thing({"id": "guard.captains", "p": Vector3(20.0, 1.4, -4.0), "kind": "look", "reach": 4.0})
	z.thing({"id": "guard.eyes", "p": Vector3(15.95, 1.3, -1.9), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.drum", "p": Vector3(-2.35, 0.8, -6.35), "kind": "use", "reach": 2.2})
	z.thing({"id": "guard.horns", "p": Vector3(-2.7, 0.7, -13.0), "kind": "look", "reach": 2.4})
	z.thing({"id": "guard.bench", "p": Vector3(4.0, 0.4, -14.1), "kind": "sit", "reach": 2.2})
	z.use(C + Vector3(1.2, 1.3, 0.6), "Take hold of a ribbon", func() -> bool:
		z.host.toast("Three times round, and one keeps one's eyes down. The others will go under where you go over.")
		return true, {"reach": 3.0, "sub": "the drill is at seven and at six"})
	z.use(Vector3(-2.35, 0.9, -6.35), "Strike the drum", func() -> bool:
		z.host.sound("drum_low", z.to_global(Vector3(-2.35, 0.9, -6.35)), 0.0)
		return true, {"reach": 2.2, "sub": "somebody will come"})


## one round of the dance: two strands that pass over and under each other twenty-four times. R its radius
static func _braid(k: Cd, c: Vector3, R: float, y: float) -> void:
	var n := 12
	var A := 0.25
	var w := 0.075
	var cut := 0.165 / R
	for s in 2:
		var sg := 1.0 if s == 0 else -1.0
		var at := func(a: float) -> Vector2:
			var q := R + sg * A * cos(n * a)
			return v2(cos(a) * q, sin(a) * q)
		for j in n:
			var a0 := TAU * (2.0 * j + s + 0.5) / (2.0 * n) + cut
			var a1 := a0 + TAU / n - 2.0 * cut
			var inn := PackedVector3Array()
			var out := PackedVector3Array()
			for i in 23:
				var a := lerpf(a0, a1, i / 22.0)
				var p: Vector2 = at.call(a)
				var d := ((at.call(a + 0.004) as Vector2) - (at.call(a - 0.004) as Vector2)).normalized()
				var m := v2(d.y, -d.x)
				inn.append(Vector3(c.x + p.x - m.x * w, y, c.z + p.y - m.y * w))
				out.append(Vector3(c.x + p.x + m.x * w, y, c.z + p.y + m.y * w))
			k.sheet("cu.#d98a9b" if s == 0 else "cu.#2c3f78", [inn, out], false, 1.0)


## the mast with its plait half down, and twenty-four ribbons standing in the air because nobody has come to take them up again (cd_z_shells draws it too, from afar)
static func mast(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, C))
	for q: Array in [["cu.nv", 1.20, 0.0, 0.16], ["cal", 0.84, 0.16, 0.34], ["cu.#d98a9b", 0.48, 0.34, 0.66]]:
		k.prism(q[0], Cd.ring(8, q[1], Vector2.ZERO, PI / 8.0), q[2], q[3])
	k.lathe("maho", PackedVector2Array([v2(0.165, 0.60), v2(0.155, 5.0), v2(0.12, 8.7)]), 20)
	k.lathe("gilt", PackedVector2Array([v2(0.27, 0.65), v2(0.28, 0.70), v2(0.21, 0.80), v2(0.17, 0.86)]), 24)
	var h := 0.082
	for j in 40:      # the plait, as it is this morning
		var y := 8.55 - h * j
		for i in 12:
			var a := TAU * (i + 0.5 * (j % 2)) / 12.0
			var da := TAU / 24.0
			k.quad("sk.pk" if j % 2 == 0 else "sk.nv", Vector3(cos(a - da) * 0.166, y, sin(a - da) * 0.166), Vector3(cos(a) * 0.172, y - h, sin(a) * 0.172), Vector3(cos(a + da) * 0.166, y, sin(a + da) * 0.166), Vector3(cos(a) * 0.172, y + h, sin(a) * 0.172), Vector3(cos(a), 0, sin(a)))
	for j in 7:      # and the knot at its head
		var b := Basis(Vector3(sin(j * 2.1), cos(j * 1.3), sin(j * 0.7 + 1.0)).normalized(), j * 1.7)
		var ring := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			ring.append(Vector3(0, 8.74, 0) + b * Vector3(cos(a) * (0.17 + 0.03 * sin(3.0 * a)), 0.05 * sin(2.0 * a + j), sin(a) * 0.17))
		k.tube(["sk.pk", "sk.nv"][j % 2], ring, 0.030, 7)
	k.put(Parts.finial(k, 1.1, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 8.86, 0)))
	for j in 24:
		var turn := Transform3D(Basis(Vector3.UP, TAU * j / 24.0), Vector3.ZERO)
		k.put(_ribbon(k, "sk.pk" if j % 2 == 0 else "sk.nv", j % 3), turn)
		k.put(_weight(k), turn * Transform3D(Basis.IDENTITY, Vector3(5.72, 0.0, 0.0)))
	k.pop()


static func _ribbon(k: Cd, key: String, j: int) -> String:
	var nm := "drill_ribbon_%s_%d" % [key, j]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 260.0)
	var A := PackedVector3Array()
	var B := PackedVector3Array()
	var sag: float = [0.36, 0.46, 0.56][j]
	var at := func(t: float) -> Vector3: return Vector3(lerpf(0.16, 5.72, t), lerpf(5.36, 0.27, t) - sag * 4.0 * t * (1.0 - t), 0.10 * sin(t * PI) * sin(t * 5.0 + j))
	for i in 41:
		var t := i / 40.0
		var q: Vector3 = at.call(t)
		var d := ((at.call(minf(1.0, t + 0.01)) as Vector3) - (at.call(maxf(0.0, t - 0.01)) as Vector3)).normalized()
		var s := d.cross(Vector3.UP).normalized()
		var n := s.cross(d)
		var tw: float = TAU * float([0.75, 1.25, -1.0][j]) * smoothstep(0.02, 0.98, t)
		var o := (s * cos(tw) + n * sin(tw)) * 0.058
		A.append(q - o)
		B.append(q + o)
	p.sheet(key, [A, B], false, 1.0, true)
	return nm


static func _weight(k: Cd) -> String:
	var nm := "drill_weight"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 80.0)
	p.lathe("brass", PackedVector2Array([v2(0.115, 0.0), v2(0.12, 0.03), v2(0.095, 0.10), v2(0.055, 0.17), v2(0.03, 0.205), v2(0.0, 0.21)]), 20)
	var ring := PackedVector3Array()
	for i in 13:
		var a := TAU * i / 12.0
		ring.append(Vector3(cos(a) * 0.034, 0.24 + sin(a) * 0.034, 0))
	p.tube("brass", ring, 0.007, 6)
	return nm


## a former captain: a post, a sack of straw, a sash, a moustache, and the hat, which is real. j 0..7
static func captain(k: Cd, j: int) -> String:
	var nm := "captain_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var hue: String = ["cr", "bl", "go", "gr", "vi", "sf", "tq", "pk"][j]
	for a in 2:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.25 + PI * 0.5 * a), Vector3.ZERO))
		p.bx("maho", -0.36, 0.0, -0.045, 0.36, 0.07, 0.045, 0.008)
		p.pop()
	p.lathe("maho", PackedVector2Array([v2(0.042, 0.05), v2(0.040, 1.52)]), 10)
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.70)), Vector3.ZERO))
	var fat: float = [1.0, 1.28, 0.86, 1.1, 0.94, 1.34, 1.0, 0.9][j]
	p.lathe("bu.#c4a26c", PackedVector2Array([v2(0.03, 0.60), v2(0.17 * fat, 0.63), v2(0.24 * fat, 0.78), v2(0.25 * fat, 0.94), v2(0.21, 1.14), v2(0.20, 1.28), v2(0.12, 1.40), v2(0.045, 1.44)]), 26)
	p.lathe("sk." + hue, PackedVector2Array([v2(0.246 * fat, 0.86), v2(0.268 * fat, 0.88), v2(0.268 * fat, 1.00), v2(0.236 * fat, 1.03)]), 26)
	p.pop()
	p.tube("maho", PackedVector3Array([Vector3(-0.44, 1.24, 0), Vector3(0.44, 1.24, 0)]), 0.026, 8, true)
	for s: float in [-1.0, 1.0]:
		p.tube("bu.#c4a26c", PackedVector3Array([Vector3(s * 0.13, 1.30, 0), Vector3(s * 0.28, 1.25, 0), Vector3(s * 0.40, 1.235, 0)]), [0.075, 0.062, 0.050], 10, true)
		for i in 9:      # straw for hands
			var a := TAU * i / 9.0
			p.tube("hay", PackedVector3Array([Vector3(s * 0.40, 1.235 + 0.02 * sin(a), 0.02 * cos(a)), Vector3(s * (0.50 + 0.03 * sin(i * 2.3)), 1.22 + 0.055 * sin(a), 0.055 * cos(a))]), [0.006, 0.003], 4)
	# (where he has been practised on)
	for i in 5:
		var y := 0.76 + 0.115 * i
		var a := 0.9 * sin(i * 2.4 + j)
		var R := 0.20 * (fat if i < 3 else 1.0) + 0.02
		p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.BACK, 0.5 * sin(i * 3.1 + j)), Vector3(sin(a) * R, y, cos(a) * R * 0.76)))
		p.quad("hay", Vector3(-0.055, -0.006, 0.012), Vector3(0.055, -0.010, 0.012), Vector3(0.050, 0.010, 0.012), Vector3(-0.050, 0.008, 0.012), Vector3(0, 0, 1))
		p.pop()
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.57, 0)))
	p.ball("bu.#d6b680", Vector3.ZERO, 0.135, 22, 1.08)
	for s: float in [-1.0, 1.0]:      # he shuts his eyes, as he has taught them to
		var lid := PackedVector3Array()
		for i in 7:
			var t := i / 6.0
			lid.append(Vector3(s * lerpf(0.018, 0.080, t), 0.020 - 0.016 * sin(t * PI), 0.0) + Vector3(0, 0, sqrt(maxf(0.0, 0.0186 - pow(lerpf(0.018, 0.080, t), 2.0))) + 0.001))
		p.tube("pt.bk", lid, 0.0045, 5)
		var m := PackedVector3Array()
		var long: float = [0.12, 0.09, 0.16, 0.07, 0.13, 0.11, 0.19, 0.10][j]
		var up: float = [0.03, -0.05, 0.05, 0.0, -0.08, 0.06, 0.02, -0.03][j]
		for i in 7:
			var t := i / 6.0
			m.append(Vector3(s * (0.006 + long * t), -0.048 - 0.022 * sin(t * PI) + up * t * t, 0.132 - 0.045 * t))
		p.tube(["pt.bk", "pt.wh", "pt.#a5521f", "pt.gy", "pt.bk", "pt.#e2c27a", "pt.bk", "pt.#7a4a2a"][j], m, [0.013, 0.018, 0.019, 0.016, 0.012, 0.008, 0.003], 7, true)
	p.ball("pt.#c96a4e", Vector3(0, -0.012, 0.140), 0.021, 9)
	p.pop()
	match j:
		0:
			p.put_flat(Craft.turban(k, "sk.cr"), Transform3D(Basis.IDENTITY, Vector3(0, 1.63, 0)), k)
		1:      # a round hard hat of brown felt, from the passes
			p.lathe("wo.#4a3122", PackedVector2Array([v2(0.128, 1.655), v2(0.215, 1.640), v2(0.232, 1.662), v2(0.215, 1.655), v2(0.133, 1.672), v2(0.135, 1.74), v2(0.112, 1.80), v2(0.06, 1.832), v2(0.0, 1.838)]), 30)
			p.lathe("sk.bk", PackedVector2Array([v2(0.136, 1.672), v2(0.140, 1.675), v2(0.139, 1.705), v2(0.135, 1.706)]), 30)
		2:      # yellow, of the abbeys, with its crest
			for i in 15:
				var t := i / 14.0
				p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.64 + 0.16 * sin(t * PI * 0.86 + 0.2), 0.115 - 0.27 * t)))
				p.ball("wo.#e6a92c", Vector3.ZERO, 0.055 + 0.022 * sin(t * PI), 9, 1.5)
				p.pop()
			p.lathe("wo.#e6a92c", PackedVector2Array([v2(0.140, 1.60), v2(0.145, 1.66), v2(0.10, 1.74), v2(0.0, 1.77)]), 22)
		3:      # a cap of somebody's fur
			for i in 26:
				var a := i * 2.399
				var q := sqrt((i + 0.5) / 26.0)
				p.ball("wo.#5e4126", Vector3(cos(a) * 0.135 * q, 1.70 + 0.075 * sqrt(1.0 - q * q * 0.96), sin(a) * 0.135 * q), 0.052, 8)
		4:      # steel, with a spike: the only one that was ever needed
			p.lathe("steel", PackedVector2Array([v2(0.142, 1.615), v2(0.146, 1.65), v2(0.128, 1.72), v2(0.085, 1.785), v2(0.030, 1.825), v2(0.014, 1.88), v2(0.0, 1.97)]), 28)
			p.lathe("gilt", PackedVector2Array([v2(0.143, 1.61), v2(0.158, 1.625), v2(0.157, 1.648), v2(0.146, 1.655)]), 28)
		5:      # plaited straw
			p.lathe("plait", PackedVector2Array([v2(0.30, 1.625), v2(0.305, 1.635), v2(0.14, 1.72), v2(0.03, 1.86), v2(0.0, 1.87)]), 30)
			p.lathe("plait", PackedVector2Array([v2(0.0, 1.80), v2(0.13, 1.70), v2(0.30, 1.625)]), 30)
		6:      # tall and white: he whirled
			p.lathe("wo.#efe6d2", PackedVector2Array([v2(0.138, 1.62), v2(0.135, 1.70), v2(0.112, 1.95), v2(0.085, 1.985), v2(0.0, 1.99)]), 26)
		7:      # paper. He was seven years old
			p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.625, 0)))
			for i in 9:
				var a := TAU * i / 9.0
				var b := TAU * (i + 1) / 9.0
				var m := (a + b) * 0.5
				for s: float in [1.0, -1.0]:
					var N := Vector3(cos(m), 0, sin(m)) * s
					p.quad("gilt" if i % 2 == 0 else "pp.wh", Vector3(cos(a) * 0.142, 0, sin(a) * 0.142), Vector3(cos(b) * 0.142, 0, sin(b) * 0.142), Vector3(cos(b) * 0.150, 0.075, sin(b) * 0.150), Vector3(cos(a) * 0.150, 0.075, sin(a) * 0.150), N)
					p.face("gilt" if i % 2 == 0 else "pp.wh", PackedVector3Array([Vector3(cos(a) * 0.150, 0.075, sin(a) * 0.150), Vector3(cos(b) * 0.150, 0.075, sin(b) * 0.150), Vector3(cos(m) * 0.160, 0.155, sin(m) * 0.160)]), N)
			p.pop()
	return nm


## a target: an eye of straw rope on three poles, facing +z
static func _butt(k: Cd) -> String:
	var nm := "butt"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 1.36, 0)))
	for j in 7:      # coil on coil
		var ring := PackedVector3Array()
		for i in 37:
			var a := TAU * i / 36.0
			ring.append(Vector3(cos(a) * 0.082 * (j + 0.45), sin(a) * 0.082 * (j + 0.45), 0))
		p.tube("plait", ring, 0.052, 7)
	p.lathe_z("pt.wh", Vector3(0, 0, 0.050), 0.36, 0.006, 36)
	p.lathe_z("pt.tq", Vector3(0, 0, 0.056), 0.225, 0.005, 32)
	p.lathe_z("pt.bk", Vector3(0, 0, 0.061), 0.105, 0.005, 24)
	p.lathe_z("pt.wh", Vector3(0.045, 0.045, 0.066), 0.026, 0.003, 12)
	for s: float in [-1.0, 1.0]:
		var lid := PackedVector3Array()
		for i in 17:
			var t := i / 16.0
			lid.append(Vector3(lerpf(-0.50, 0.50, t), s * 0.345 * sin(t * PI), 0.066))
		p.tube("pt.bk", lid, 0.013, 6)
	for i in 9:
		var t := (i + 0.5) / 9.0
		var q := Vector3(lerpf(-0.50, 0.50, t), 0.345 * sin(t * PI), 0.066)
		p.tube("pt.bk", PackedVector3Array([q, q + Vector3((t - 0.5) * 0.12, 0.10, 0.0)]), [0.009, 0.003], 5)
	p.pop()
	p.tube("wood", PackedVector3Array([Vector3(-0.52, 0.0, 0.30), Vector3(-0.06, 1.98, -0.12)]), 0.026, 8, true)
	p.tube("wood", PackedVector3Array([Vector3(0.52, 0.0, 0.30), Vector3(0.06, 1.98, -0.12)]), 0.026, 8, true)
	p.tube("wood", PackedVector3Array([Vector3(0.0, 0.0, -0.36), Vector3(0.0, 1.95, -0.12)]), 0.026, 8, true)
	return nm


## an arrow, its point at the origin and in the wall, its feathers toward +z
static func _arrow(k: Cd, j: int) -> String:
	var nm := "arrow_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("wood", PackedVector3Array([Vector3(0, 0, -0.03), Vector3(0, 0, 0.74)]), 0.0048, 6, true)
	for i in 3:
		p.push(Transform3D(Basis(Vector3.BACK, TAU * i / 3.0), Vector3.ZERO))
		for s: float in [-1.0, 1.0]:
			p.quad("sk.pk" if j == 0 else "sk.nv", Vector3(0, 0.004, 0.56), Vector3(0, 0.030, 0.62), Vector3(0, 0.034, 0.73), Vector3(0, 0.004, 0.73), Vector3(s, 0, 0))
		p.pop()
	return nm


static func _kettle(k: Cd) -> String:
	var nm := "kettle_drum"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	p.lathe("copr", PackedVector2Array([v2(0.0, 0.20), v2(0.22, 0.22), v2(0.44, 0.38), v2(0.555, 0.62), v2(0.575, 0.86)]), 40)
	p.lathe("brass", PackedVector2Array([v2(0.575, 0.85), v2(0.605, 0.86), v2(0.605, 0.92), v2(0.56, 0.935)]), 40)
	p.lathe("pt.#ead9b4", PackedVector2Array([v2(0.57, 0.925), v2(0.0, 0.93)]), 40)
	p.lathe("pt.#c9ab78", PackedVector2Array([v2(0.16, 0.9335), v2(0.0, 0.934)]), 24)
	for i in 8:
		var a := TAU * i / 8.0
		p.tube("rope", PackedVector3Array([Vector3(cos(a) * 0.60, 0.88, sin(a) * 0.60), Vector3(cos(a + 0.2) * 0.56, 0.58, sin(a + 0.2) * 0.56), Vector3(cos(a + 0.4) * 0.30, 0.27, sin(a + 0.4) * 0.30)]), 0.009, 5)
		p.ball("brass", Vector3(cos(a) * 0.61, 0.89, sin(a) * 0.61), 0.022, 8)
	for i in 3:
		var a := TAU * i / 3.0
		p.tube("maho", PackedVector3Array([Vector3(cos(a) * 0.56, 0.0, sin(a) * 0.56), Vector3(cos(a) * 0.30, 0.26, sin(a) * 0.30)]), 0.035, 8, true)
	for s: float in [-1.0, 1.0]:
		p.tube("maho", PackedVector3Array([Vector3(s * 0.12, 0.945, 0.30), Vector3(s * 0.05, 0.955, -0.12)]), 0.011, 6, true)
		p.ball("wo.#efe6d2", Vector3(s * 0.05, 0.965, -0.14), 0.034, 9)
	return nm


## two of the long horns, asleep on their trestle; the mouths toward +x
static func _horns(k: Cd) -> String:
	var nm := "long_horns"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for x: float in [-0.75, 0.75]:
		for s: float in [-1.0, 1.0]:
			p.tube("maho", PackedVector3Array([Vector3(x, 0.0, s * 0.30), Vector3(x, 0.60, s * 0.06)]), 0.024, 7, true)
		p.bx("maho", x - 0.04, 0.58, -0.36, x + 0.04, 0.63, 0.36, 0.006)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.BACK, -PI * 0.5), Vector3(-1.35, 0.70, s * 0.18)))
		p.lathe("copr", PackedVector2Array([v2(0.0, 0.0), v2(0.022, 0.004), v2(0.014, 0.03), v2(0.020, 0.55), v2(0.030, 0.56), v2(0.030, 1.25), v2(0.046, 1.26), v2(0.050, 2.05), v2(0.075, 2.45), v2(0.145, 2.66), v2(0.150, 2.67)]), 22)
		p.lathe("pt.bk", PackedVector2Array([v2(0.146, 2.665), v2(0.06, 2.42), v2(0.0, 2.40)]), 22)
		for y: float in [0.55, 1.25, 2.05]:
			p.lathe("gilt", PackedVector2Array([v2(0.028, y - 0.05), v2(0.054, y - 0.03), v2(0.056, y + 0.03), v2(0.030, y + 0.05)]), 18)
		p.pop()
	return nm


static func _ribbons_kept(k: Cd) -> String:
	var nm := "ribbons_kept"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("reedm", PackedVector2Array([v2(0.22, 0.0), v2(0.25, 0.02), v2(0.33, 0.40), v2(0.34, 0.42), v2(0.31, 0.42), v2(0.24, 0.10), v2(0.0, 0.09)]), 28)
	for i in 15:      # rolled up like buns
		var a := i * 2.399
		var q := 0.27 * sqrt((i + 0.4) / 15.0)
		p.push(Transform3D(Basis(Vector3(cos(a), 0, sin(a)).normalized(), 0.4 * sin(i * 1.7)), Vector3(cos(a) * q, 0.40 + 0.05 * sin(i * 2.1), sin(a) * q)))
		p.lathe("sk.pk" if i % 2 == 0 else "sk.nv", PackedVector2Array([v2(0.0, -0.055), v2(0.066, -0.055), v2(0.070, 0.0), v2(0.066, 0.055), v2(0.050, 0.050), v2(0.046, 0.056), v2(0.030, 0.050), v2(0.026, 0.056), v2(0.0, 0.050)]), 16)
		p.pop()
	return nm


# ------------------------------------------------------------------ the barrack
static func _barrack(z: Node3D) -> void:
	var k: Cd = z.k
	var win: Array = []
	for x: float in [-7.4, 0.0, 7.4]:      # (from its middle: along the west wall over the reeds)
		win.append({"x": x, "y": 3.35, "w": 1.0, "h": 1.1, "head": "trap", "orders": [[0.10, -0.03, "pt.wh"], [0.03, 0.02, "gilt"]], "rev": "pt.wh", "deep": 0.55, "open": true, "sill": "cal", "lamp": [DAY, 0.7, 9.0, 0.4]})
	var P := Cd.rect2(-18.0, -30.0, -5.0, -6.0)
	var r := Rooms.dress(z, "guard.barrack", {
		"bands": [[0.0, 0.20, "cu.bk"], [0.20, 0.30, "gilt", 0.02], [0.30, 2.60, "ta.#1e5a5c"], [2.60, 3.10, "ta.#2f7a78"], [3.10, 3.14, "ta.#9fd0c6", 0.012], [3.14, 99.0, "pt.#bfe0d8"]],
		"door": {"o": {"head": "persian", "orders": [[0.12, -0.05, "lq.#f6e3e1"], [0.10, 0.0, "lq.#ee9fb4"], [0.10, 0.04, "lq.#d9527f"], [0.04, 0.05, "gilt"]], "rev": "pt.wh"}}}, {"win": {3: win}})
	k.sol_floor(P, 0.0)
	# the pond: dark lime polished with a stone, and in it the rings that two lilies make when somebody turns over in bed
	k.flat("ta.#123f44", P, 0.0, true)
	for q: Array in [[DAYS, 0], [NIGHTS, 1]]:
		var c: Vector2 = q[0]
		for j in 9:
			_ripple(k, c, 4.15 + 0.62 * j + 0.035 * j * j, 0.030 + 0.012 * (j % 3), P, 0.004 + 0.0012 * int(q[1]))
	# overhead: a pale sky, with two holes in it
	var eyes: Array = [Cd.ring(36, 1.62, DAYS), Cd.ring(36, 1.62, NIGHTS)]
	for poly: PackedVector2Array in Rooms.cut(P, eyes):
		k.flat("pt.#d9ece6", poly, 5.0, false)
	Rooms.shade_top(z, P, 5.5)
	k.sweep("pt.wh", PackedVector2Array([v2(-18.0, -30.0), v2(-5.0, -30.0), v2(-5.0, -6.0), v2(-18.0, -6.0)]), PackedVector2Array([v2(0.0, -0.22), v2(0.05, -0.20), v2(0.10, -0.10), v2(0.20, -0.04), v2(0.22, 0.0)]), 5.0, {"closed": true, "flip": true})
	for c: Vector2 in [DAYS, NIGHTS]:
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 5.0, c.y)))
		k.lathe("pt.wh", PackedVector2Array([v2(1.62, -0.02), v2(1.62, 1.05)]), 48, 0.0, TAU, true)
		k.flat("win", Cd.ring(48, 1.62), 1.04, false)
		for i in 16:      # painted petals round the hole
			k.push(Transform3D(Basis(Vector3.UP, TAU * i / 16.0), Vector3.ZERO))
			var l := PackedVector2Array([v2(-0.10, 1.66), v2(0.10, 1.66), v2(0.30, 2.05), v2(0.26, 2.45), v2(0.0, 2.90), v2(-0.26, 2.45), v2(-0.30, 2.05)])
			k.flat("pt.#f3c9d2" if c == DAYS else "pt.#b9c6e6", l, -0.004, false)
			k.pop()
		k.lathe("gilt", PackedVector2Array([v2(1.60, -0.03), v2(1.66, -0.055), v2(1.72, -0.03), v2(1.73, 0.0)]), 48)
		k.pop()
		z.area(Vector3(c.x, 5.75, c.y), Vector3.DOWN, 2.5, 2.5, DAY, 2.1 if c == DAYS else 1.3, 15.0, {"role": "day", "gi": 1.5, "fog": 0.4})
	z.beam("Lily", Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(DAYS.x, 5.9, DAYS.y)), 3.1, 3.1, 5.4, 0.7, {"k": 0.035, "dust": 0.6})
	# the two lilies
	for w in 2:
		var c: Vector2 = [DAYS, NIGHTS][w]
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		k.lathe("lq.#1c4a35", PackedVector2Array([v2(3.06, 0.0), v2(3.16, 0.06), v2(3.10, 0.14), v2(2.86, 0.22), v2(1.10, 0.29), v2(0.0, 0.29)]), 60)
		for i in 12:
			var a := TAU * (i + 0.5) / 12.0
			k.push(Transform3D(Basis(Vector3.UP, a), Vector3.ZERO))
			k.put(_petal_bed(k, w), Transform3D.IDENTITY)
			k.sol_box(-0.52, 0.0, 1.45, 0.52, 0.48, 3.35)
			k.put(_petal_small(k, w), Transform3D(Basis(Vector3.UP, PI / 12.0), Vector3.ZERO))
			k.pop()
			z.thing({"id": "guard.bed.%d" % (w * 12 + i + 1), "p": Vector3(c.x + sin(a) * 2.8, 0.7, c.y + cos(a) * 2.8), "kind": "sit", "reach": 2.0})
		_pod(k)
		k.sol_cyl(Vector3.ZERO, 1.35, 1.2)
		k.pop()
		z.omni(Vector3(c.x, 1.75, c.y), Color(1.0, 0.46, 0.18), 1.5, 6.5, {"gi": 1.3, "fog": 0.4, "flick": 0.6})
	# the stalk of the one goes up to the light, and that of the other holds a leaf over whoever has to sleep by day
	k.lathe_at("copp", DAYS, PackedVector2Array([v2(0.115, 1.20), v2(0.095, 1.5), v2(0.085, 6.05)]), 18)
	k.lathe_at("copp", NIGHTS, PackedVector2Array([v2(0.115, 1.20), v2(0.095, 1.5), v2(0.085, 6.05)]), 18)
	_leaf(k, NIGHTS, 3.46)
	z.area(Vector3(NIGHTS.x, 3.36, NIGHTS.y), Vector3.DOWN, 5.6, 5.6, Color(0.52, 1.0, 0.56), 0.55, 8.0, {"role": "day", "gi": 1.2, "fog": 0.8})
	# round the edge of the pond the reeds: a hundred and sixty pikes, with their plush covers on
	Sets.on(z, r, 3, func(L: float) -> void: _reeds(z, k, L, 0))
	Sets.on(z, r, 0, func(L: float) -> void: _reeds(z, k, L, 1))
	Sets.on(z, r, 2, func(L: float) -> void: _reeds(z, k, L, 2))
	# leaves to step on, one to each bed; and between the lilies a big one, with supper on it
	var rng := RandomNumberGenerator.new()
	rng.seed = 24
	for w in 2:
		var c: Vector2 = [DAYS, NIGHTS][w]
		for i in 12:
			var a := TAU * i / 12.0 + 0.10
			k.put(_pad(k, i % 3), Transform3D(Basis(Vector3.UP, a + rng.randf_range(-0.6, 0.6)), Vector3(c.x + sin(a) * 3.95, 0.006, c.y + cos(a) * 3.95)))
	var M := Vector3(-11.5, 0, -18.0)
	k.put(_pad(k, 3), Transform3D(Basis(Vector3.UP, 0.5), M + Vector3(0, 0.012, 0)))
	k.put(Parts.tray_table(k, 0.52, 0.34, "copp"), Transform3D(Basis.IDENTITY, M))
	k.sol_cyl(M, 0.5, 0.36)
	var feast: Array = [["pilaf", 0.0, 0.0], ["bread", 0.27, 0.14], ["nuts", -0.24, 0.20], ["fruit", -0.10, -0.29]]
	for q: Array in feast:
		k.put(Parts.dish(k, q[0], 0.14), Transform3D(Basis.IDENTITY, M + Vector3(q[1], 0.355, q[2])))
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		k.put(Parts.cushion(k, ["vt.#2f7a4b", "vt.#d9527f", "vt.#2b3f8a"][i % 3], 0.50, 0.50, 0.13), Transform3D(Basis(Vector3.UP, a), M + Vector3(sin(a) * 1.05, 0.02, cos(a) * 1.05)))
	Sets.hung(z, r, "glass", 0.0, 0.0, 5.0, 2.4, 1.6, 8.0, {"glow": "g.lime", "s": 1.2, "key": "brass", "role": {"role": "eve", "by": 0.10}, "gi": 1.3})
	for q: Array in [[-6.4, -27.6], [-16.6, -8.2]]:
		k.put(Parts.stand_lamp(k, 1.5, "g.lime", "brass"), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
		z.omni(Vector3(q[0], 1.7, q[1]), WARM, 1.1, 7.0, {"role": "eve", "by": 0.08, "gi": 1.2, "fog": 0.3})
	# their chests and their boots
	for i in 24:
		var p := Vector3(-5.42, 0, -28.9 + 1.18 * i) if i < 12 else Vector3(-16.95, 0, -28.6 + 1.80 * (i - 12))
		if i < 12 and p.z > -15.6:
			p = Vector3(-17.0 + 0.95 * (i - 11), 0, -6.95)
		z.prop("xanadu_common_chest", p, -PI * 0.5 if p.x > -6.0 else (PI if p.z > -7.2 else PI * 0.5), 0.60)
		if i % 2 == 0:
			var d := Vector3(-0.42, 0, 0.12) if p.x > -6.0 else Vector3(0.42, 0, 0.10)
			k.put(Sets.boots(k, "nv" if i % 4 == 0 else "pk"), Transform3D(Basis(Vector3.UP, i * 0.6), p + d))
	# somebody has carved five frogs, and set them where one does not look. There are six
	for q: Array in [[Vector3(-11.5 + 0.55, 1.225, -12.2 + 0.30), 2.2, "maho", 1.0], [Vector3(-16.95, 0.43, -26.8), 1.2, "maho", 1.0], [Vector3(-6.6, 0.012, -17.2), -1.2, "lq.gr", 1.2], [Vector3(-14.9, 3.55, -25.6), 0.6, "maho", 1.4], [Vector3(-10.98, 0.36, -17.82), 2.9, "maho", 0.7], [Vector3(-8.75, 0.012, -14.95), 0.4, "hide.g", 0.9]]:
		k.put(_frog(k, q[2]), Transform3D(Basis(Vector3.UP, q[1]).scaled(Vector3.ONE * float(q[3])), q[0]))
	_flies(z, k)
	z.probe(Vector3(-11.5, 2.4, -11.8), Vector3(13.4, 5.3, 12.0), {"interior": true, "box": true})
	z.probe(Vector3(-11.5, 2.0, -24.0), Vector3(13.4, 5.3, 12.2), {"interior": true, "box": true})
	z.thing({"id": "guard.lily.day", "p": Vector3(DAYS.x, 1.3, DAYS.y), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.lily.night", "p": Vector3(NIGHTS.x, 1.3, NIGHTS.y), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.leaf", "p": Vector3(NIGHTS.x, 3.4, NIGHTS.y), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.reeds", "p": Vector3(-17.7, 1.8, -18.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "guard.frogs", "p": Vector3(-8.75, 0.1, -14.95), "kind": "look", "reach": 1.8})
	z.thing({"id": "guard.supper", "p": M + Vector3(0, 0.4, 0), "kind": "take", "reach": 2.0})


## a ring on the pond, as much of it as lies in the room
static func _ripple(k: Cd, c: Vector2, R: float, w: float, room: PackedVector2Array, y: float) -> void:
	var n := maxi(48, roundi(R * 14.0))
	var b := Rect2(room[0], Vector2.ZERO)
	for p in room:
		b = b.expand(p)
	b = b.grow(-0.02)
	var inn := PackedVector3Array()
	var out := PackedVector3Array()
	for i in n + 1:
		var a := TAU * i / n
		var p := c + v2(cos(a), sin(a)) * (R - w)
		var q := c + v2(cos(a), sin(a)) * (R + w)
		if b.has_point(p) and b.has_point(q) and minf(p.distance_to(DAYS), p.distance_to(NIGHTS)) > 3.3:
			inn.append(Vector3(p.x, y, p.y))
			out.append(Vector3(q.x, y, q.y))
		if inn.size() > 1 and (i == n or inn.size() > n or not (b.has_point(p) and b.has_point(q) and minf(p.distance_to(DAYS), p.distance_to(NIGHTS)) > 3.3)):
			k.sheet("ta.#2f7d7b", [inn, out], false, 1.0)
			inn = PackedVector3Array()
			out = PackedVector3Array()
		elif not (b.has_point(p) and b.has_point(q) and minf(p.distance_to(DAYS), p.distance_to(NIGHTS)) > 3.3):
			inn = PackedVector3Array()
			out = PackedVector3Array()


# a petal: u from the stove outward 0..1, v across −1..1; z out, x across
static func _wide(u: float) -> float:
	if u < 0.60:
		return lerpf(0.28, 0.65, smoothstep(0.0, 1.0, u / 0.60))
	var t := (u - 0.60) / 0.40
	return 0.65 * pow(maxf(0.0, 1.0 - t * t), 0.58)


static func _on_petal(u: float, v: float) -> Vector3:
	return Vector3(v * _wide(u), 0.31 + 0.17 * v * v * smoothstep(0.0, 0.35, u) + 1.02 * pow(smoothstep(0.64, 1.0, u), 1.25), lerpf(1.46, 3.76, u) - 0.24 * smoothstep(0.86, 1.0, u))


static func _petal_rows(u0: float, u1: float, n: int, off: float) -> Array:
	var rows: Array = []
	for j in n + 1:
		var u := lerpf(u0, u1, float(j) / n)
		var row := PackedVector3Array()
		for i in 13:
			var v := lerpf(-1.0, 1.0, i / 12.0)
			var p := _on_petal(u, v)
			if off > 0.0:
				var du := _on_petal(minf(1.0, u + 0.01), v) - _on_petal(maxf(0.0, u - 0.01), v)
				var nn := du.normalized().cross(Vector3.RIGHT).normalized()      # (out of the inner side: up, and in toward the stove at the tip)
				p -= nn * off
			row.append(p)
		rows.append(row)
	return rows


## one bed: a petal of six coats, from white to the colour; in it a mattress, a golden blanket, a pillow. w 0 the day's, 1 the night's
static func _petal_bed(k: Cd, w: int) -> String:
	var nm := "petal_bed_%d" % w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var coat: Array = [["#fbf1ee", "#f8dfe1", "#f2bfca", "#ea97ae", "#e06a93", "#cf3f77"], ["#eef2fb", "#d3dcf3", "#a9b9e6", "#7489d0", "#3f57b0", "#243586"]][w]
	for j in 6:
		var a := j / 6.0
		var b := (j + 1) / 6.0
		if j == 5:
			b = 0.996
		p.sheet("lq." + str(coat[j]), _petal_rows(a, b, 5, 0.0), false, -1.0)
		p.sheet("lq." + str(coat[j]), _petal_rows(a, b, 5, 0.035), false, 1.0)
	for s in 2:      # its rim, gilt
		var A := PackedVector3Array()
		for i in 33:
			A.append(_on_petal(minf(0.996, i / 32.0), -1.0 if s == 0 else 1.0) - Vector3(0, 0.015, 0))
		p.tube("gilt", A, 0.020, 7)
	# the mattress
	var bed := func(u: float, v: float, up: float, over: float) -> Vector3:
		var q := _on_petal(u, v * over)
		return q + Vector3(0, up * pow(maxf(0.0, 1.0 - pow(absf(v), 7.0)), 0.5), 0)
	var lay := func(key: String, u0: float, u1: float, up: float, over: float, n: int, round_ends: bool) -> void:
		var rows: Array = []
		for j in n + 1:
			var t := float(j) / n
			var e := 1.0
			if round_ends:
				e = pow(maxf(0.0, 1.0 - pow(absf(2.0 * t - 1.0), 14.0)), 0.5)
			var row := PackedVector3Array()
			for i in 15:
				row.append(bed.call(lerpf(u0, u1, t), lerpf(-1.0, 1.0, i / 14.0), up * e, over))
			rows.append(row)
		p.sheet(key, rows, false, -1.0)
	lay.call("mu.wh", 0.04, 0.80, 0.17, 0.86, 26, true)
	for q: Array in [["wo.#e8ae32", 0.045, 0.17], ["wo.#fbf1dc", 0.17, 0.205], ["wo.#e8ae32", 0.205, 0.36], ["wo.#fbf1dc", 0.36, 0.395], ["wo.#e8ae32", 0.395, 0.50]]:
		lay.call(q[0], q[1], q[2], 0.20, 0.90, 5, false)
	var roll := PackedVector3Array()
	for i in 15:
		var v := lerpf(-0.97, 0.97, i / 14.0)
		roll.append(bed.call(0.505, v, 0.205, 0.90))
	p.tube("wo.#fbf1dc", roll, 0.034, 9, true)
	var P := _on_petal(0.70, 0.0)
	p.put_flat(Parts.cushion(k, "mu.wh", 0.60, 0.36, 0.13, "sk.pk" if w == 0 else "sk.bl"), Transform3D(Basis(Vector3.RIGHT, -0.16), P + Vector3(0, 0.17, 0.02)), k)
	return nm


## the small petals nearest the fire: they are a fender
static func _petal_small(k: Cd, w: int) -> String:
	var nm := "petal_small_%d" % w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var at := func(t: float, v: float, off: float) -> Vector3:
		var wd := 0.245 * pow(sin(clampf(t * 0.90 + 0.10, 0.0, 1.0) * PI), 0.55) * (1.0 if t < 0.99 else 0.0)
		return Vector3(v * wd, 0.28 + 0.66 * t, 1.02 + 0.20 * t - 0.10 * t * t * t - 0.06 * v * v + off)
	for q: Array in [[0.0, -1.0], [0.022, 1.0]]:
		var rows: Array = []
		for j in 11:
			var row := PackedVector3Array()
			for i in 7:
				row.append(at.call(j / 10.0, lerpf(-1.0, 1.0, i / 6.0), q[0]))
			rows.append(row)
		p.sheet("lq.#fdf6ec" if w == 0 else "lq.#e4ebfa", rows, false, float(q[1]))
	return nm


## the stove: a lily's seed pod of brass, with the fire looking out of the seeds
static func _pod(k: Cd) -> void:
	k.lathe("copr", PackedVector2Array([v2(0.46, 0.28), v2(0.47, 0.33), v2(0.33, 0.42), v2(0.30, 0.55), v2(0.42, 0.80), v2(0.62, 1.02), v2(0.70, 1.10)]), 36)
	k.lathe("brass", PackedVector2Array([v2(0.69, 1.09), v2(0.745, 1.12), v2(0.755, 1.17), v2(0.72, 1.205)]), 36)
	k.lathe("copr", PackedVector2Array([v2(0.73, 1.20), v2(0.10, 1.215)]), 36)
	for j in 18:
		var ring := 0 if j < 6 else 1
		var a := TAU * (j / 6.0 if ring == 0 else (j - 6) / 12.0 + 0.04)
		var q := 0.31 if ring == 0 else 0.56
		k.push(Transform3D(Basis.IDENTITY, Vector3(cos(a) * q, 1.214, sin(a) * q)))
		k.lathe("brass", PackedVector2Array([v2(0.082, 0.0), v2(0.080, 0.018), v2(0.062, 0.022), v2(0.056, 0.004)]), 16)
		k.lathe("g.ember", PackedVector2Array([v2(0.058, 0.004), v2(0.0, 0.005)]), 14)
		k.pop()
	for j in 9:      # and between its ribs, low down
		var a := TAU * j / 9.0
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a) * Basis(Vector3.RIGHT, 0.62), Vector3(cos(a) * 0.532, 0.92, sin(a) * 0.532)))
		k.plate("g.ember", Cd.outline("almond", 0.10, 0.20, 10), 0.006)
		k.mould("brass", Cd.outline("almond", 0.10, 0.20, 10), Cd.prof_flat(0.0, 0.018, 0.012, 0.004), true)
		k.pop()


## the leaf over the night watch, as one sees it from under water: a skin of waxed silk on bronze ribs that fork toward the edge, one slit, the rim turned up
static func _leaf(k: Cd, c: Vector2, y: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, 0.75), Vector3(c.x, y, c.y)))
	var R := 3.95
	var gap := 0.075
	var lie := func(a: float, q: float) -> Vector3:      # (the disc sags a little between its ribs)
		return Vector3(cos(a) * q, 0.16 * pow(q / R, 2.0) - 0.05 * sin(q / R * PI) * absf(sin(a * 9.0)), sin(a) * q)
	var rows: Array = []
	for j in 12:
		var q := lerpf(0.10, R, j / 11.0)
		var row := PackedVector3Array()
		for i in 109:
			row.append(lie.call(lerpf(gap * minf(1.0, 0.4 / maxf(q, 0.1)) + 0.03, TAU - 0.03 - gap * minf(1.0, 0.4 / maxf(q, 0.1)), i / 108.0), q))
		rows.append(row)
	k.sheet("lily", rows, false, 1.0, true)
	var rim: Array = []
	for h: float in [0.0, 0.10, 0.20]:
		var row := PackedVector3Array()
		for i in 109:
			var a := lerpf(0.05, TAU - 0.05, i / 108.0)
			row.append((lie.call(a, R) as Vector3) + Vector3(cos(a) * 0.05 * h * 5.0, h, sin(a) * 0.05 * h * 5.0))
		rim.append(row)
	k.sheet("lily", rim, false, 1.0, true)
	var edge := PackedVector3Array()
	for i in 109:
		var a := lerpf(0.05, TAU - 0.05, i / 108.0)
		edge.append((lie.call(a, R) as Vector3) + Vector3(0, -0.03, 0))
	k.tube("bron", edge, 0.022, 6)
	for i in 18:      # the ribs: one goes out, and forks, and forks again
		var a := TAU * (i + 0.5) / 18.0
		var main := PackedVector3Array()
		for j in 9:
			main.append((lie.call(a, lerpf(0.10, 2.35, j / 8.0)) as Vector3) + Vector3(0, -0.035, 0))
		k.tube("bron", main, [0.034, 0.032, 0.030, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018], 7)
		for s: float in [-1.0, 1.0]:
			var fork := PackedVector3Array()
			for j in 6:
				var t := j / 5.0
				fork.append((lie.call(a + s * 0.085 * smoothstep(0.0, 1.0, t), lerpf(2.33, 3.25, t)) as Vector3) + Vector3(0, -0.03, 0))
			k.tube("bron", fork, [0.017, 0.016, 0.015, 0.014, 0.013, 0.012], 6)
			for s2: float in [-1.0, 1.0]:
				var tip := PackedVector3Array()
				for j in 5:
					var t := j / 4.0
					tip.append((lie.call(a + s * 0.085 + s2 * 0.042 * smoothstep(0.0, 1.0, t), lerpf(3.23, R, t)) as Vector3) + Vector3(0, -0.026, 0))
				k.tube("bron", tip, [0.012, 0.011, 0.010, 0.009, 0.008], 5)
	for j in 3:      # and the hoops across them
		var hoop := PackedVector3Array()
		var q: float = [1.15, 2.33, 3.24][j]
		for i in 91:
			hoop.append((lie.call(lerpf(0.08, TAU - 0.08, i / 90.0), q) as Vector3) + Vector3(0, -0.028, 0))
		k.tube("bron", hoop, 0.012, 5)
	k.lathe("bron", PackedVector2Array([v2(0.10, -0.40), v2(0.13, -0.16), v2(0.24, -0.03), v2(0.10, 0.04)]), 18)
	k.pop()


## the pikes along a wall in their rack: long shafts lacquered green, brown plush over the blade: bulrushes. One in nine has its cover off
static func _reeds(z: Node3D, k: Cd, L: float, e: int) -> void:
	var gaps: Array = [[-7.4, 0.0], [0.0, 0.0], [7.4, 0.0]] if e == 0 else []
	var x0 := -L * 0.5 + 0.35
	var x1 := L * 0.5 - 0.35
	for y: float in [0.86, 1.98]:
		k.tube("copp", PackedVector3Array([Vector3(x0, y, 0.20), Vector3(x1, y, 0.20)]), 0.021, 8, true)
		var n := maxi(2, roundi((x1 - x0) / 2.2))
		for i in n + 1:
			var x := lerpf(x0, x1, float(i) / n)
			k.tube("copp", PackedVector3Array([Vector3(x, y, 0.0), Vector3(x, y, 0.20)]), 0.016, 7)
	k.sb("cu.bk", x0, 0.0, 0.02, x1, 0.16, 0.34, 0.012)
	k.sol_box(x0, 0.16, 0.0, x1, 2.4, 0.30)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7 + e
	var x := x0 + 0.12
	var i := 0
	while x < x1 - 0.05:
		var h := rng.randf_range(0.86, 1.10)
		var low := false
		for q: Array in gaps:
			if absf(x - float(q[0])) < 0.66:
				low = true
		k.put(_pike(k, 1 if i % 9 == 4 else 0), Transform3D(Basis(Vector3.BACK, rng.randf_range(-0.028, 0.028)) * Basis(Vector3.RIGHT, rng.randf_range(-0.012, 0.004)) * Basis.from_scale(Vector3(1, h * (0.94 if low else 1.0), 1)), Vector3(x, 0.10, 0.225 if i % 2 == 0 else 0.175)))
		x += rng.randf_range(0.17, 0.33)
		i += 1


static func _pike(k: Cd, bare: int) -> String:
	var nm := "pike_%d" % bare
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.lathe("lq.#3f6b3a", PackedVector2Array([v2(0.0, 0.0), v2(0.013, 0.01), v2(0.015, 1.2), v2(0.012, 2.55)]), 8)
	if bare == 0:
		p.lathe("vt.#5b3a22", PackedVector2Array([v2(0.0, 2.44), v2(0.026, 2.455), v2(0.033, 2.50), v2(0.033, 2.74), v2(0.026, 2.785), v2(0.008, 2.80), v2(0.004, 2.90), v2(0.0, 2.91)]), 12)
	else:
		p.lathe("brass", PackedVector2Array([v2(0.012, 2.46), v2(0.024, 2.48), v2(0.024, 2.53), v2(0.014, 2.56)]), 12)
		for s: float in [-1.0, 1.0]:
			p.face("steel", PackedVector3Array([Vector3(0, 2.55, 0.006 * s), Vector3(0.036, 2.64, 0), Vector3(0, 2.88, 0)]), Vector3(0.3, 0.1, s))
			p.face("steel", PackedVector3Array([Vector3(0, 2.55, 0.006 * s), Vector3(-0.036, 2.64, 0), Vector3(0, 2.88, 0)]), Vector3(-0.3, 0.1, s))
		for i in 7:
			var a := TAU * i / 7.0
			p.tube("sk.pk", PackedVector3Array([Vector3(cos(a) * 0.015, 2.50, sin(a) * 0.015), Vector3(cos(a) * 0.034, 2.43, sin(a) * 0.034), Vector3(cos(a) * 0.026, 2.33, sin(a) * 0.026)]), [0.008, 0.007, 0.004], 5)
	return nm


## a mat like a lily pad: green pile, a slit, paler veins. j 0..2 for one pair of feet, 3 for a supper of seven
static func _pad(k: Cd, j: int) -> String:
	var nm := "lily_pad_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var R: float = [0.42, 0.36, 0.47, 1.62][j]
	var l := PackedVector2Array([v2(R * 0.10, 0.0)])
	for i in 35:
		var a := lerpf(0.20, TAU - 0.20, i / 34.0)
		l.append(v2(cos(a), sin(a)) * R * (1.0 + 0.018 * sin(a * 7.0 + j)))
	p.prism("rp.#2b6b40" if j != 1 else "rp.#3c7d47", l, 0.0, 0.012, {})
	for i in 9:
		var a := lerpf(0.5, TAU - 0.5, i / 8.0)
		var d := v2(cos(a), sin(a))
		var s := v2(-d.y, d.x) * 0.010 * sqrt(R / 0.42)
		p.face("rp.#7fb36a", PackedVector3Array([Vector3(d.x * R * 0.10 - s.x, 0.0145, d.y * R * 0.10 - s.y), Vector3(d.x * R * 0.10 + s.x, 0.0145, d.y * R * 0.10 + s.y), Vector3(d.x * R * 0.88, 0.0145, d.y * R * 0.88)]), Vector3.UP)
	return nm


static func _frog(k: Cd, key: String) -> String:
	var nm := "frog_" + key.replace(".", "_").replace("#", "")
	if k.has_part(nm):
		return nm
	var stuff := "pt.#5f9a3e" if key == "hide.g" else key
	var p := k.piece(nm, 30.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.42).scaled_local(Vector3(0.040, 0.032, 0.056)), Vector3(0, 0.038, 0)))
	p.ball(stuff, Vector3.ZERO, 1.0, 18, 1.0)
	p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.05).scaled_local(Vector3(0.033, 0.022, 0.032)), Vector3(0, 0.061, 0.040)))
	p.ball(stuff, Vector3.ZERO, 1.0, 16, 1.0)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.ball(stuff, Vector3(s * 0.021, 0.080, 0.040), 0.0115, 10)
		p.ball("obs", Vector3(s * 0.026, 0.082, 0.045), 0.0072, 9)
		p.tube(stuff, PackedVector3Array([Vector3(s * 0.026, 0.032, -0.030), Vector3(s * 0.058, 0.040, -0.004), Vector3(s * 0.046, 0.008, -0.036), Vector3(s * 0.066, 0.004, 0.006)]), [0.017, 0.014, 0.009, 0.006], 8, true)
		p.tube(stuff, PackedVector3Array([Vector3(s * 0.026, 0.042, 0.030), Vector3(s * 0.038, 0.020, 0.036), Vector3(s * 0.040, 0.003, 0.052)]), [0.011, 0.008, 0.006], 7, true)
	return nm


## dragonflies of glass, on threads: they turn when a door is opened
static func _flies(z: Node3D, k: Cd) -> void:
	var w := Cd.new()
	for i in 9:
		var a := i * 2.399
		var q := 1.9 * sqrt((i + 1.0) / 9.0)
		var p := Vector3(cos(a) * q, 2.7 + 0.17 * ((i * 4) % 9), sin(a) * q)
		w.tube("pt.bk", PackedVector3Array([p, Vector3(p.x, 4.98, p.z)]), 0.0018, 4)
		w.push(Transform3D(Basis(Vector3.UP, a * 1.7) * Basis(Vector3.RIGHT, 0.12), p))
		w.tube("gz.bl" if i % 2 == 0 else "gz.tq", PackedVector3Array([Vector3(0, 0, 0.035), Vector3(0, 0.004, 0.0), Vector3(0, 0.0, -0.05), Vector3(0, -0.004, -0.13)]), [0.012, 0.015, 0.008, 0.005], 8, true)
		w.ball("obs", Vector3(0.008, 0.004, 0.042), 0.010, 8)
		w.ball("obs", Vector3(-0.008, 0.004, 0.042), 0.010, 8)
		for s: float in [-1.0, 1.0]:
			for d: float in [0.010, -0.022]:
				for up: float in [-1.0, 1.0]:
					w.face("lens.aq" if d > 0.0 else "lens.sk", PackedVector3Array([Vector3(0, 0.012, d), Vector3(s * 0.06, 0.020, d + 0.014), Vector3(s * 0.125, 0.024, d + 0.004), Vector3(s * 0.115, 0.022, d - 0.016), Vector3(s * 0.05, 0.016, d - 0.012)]), Vector3(0, up, 0))
		w.pop()
	var n: Node3D = z.mover("Dragonflies", w, Transform3D(Basis.IDENTITY, Vector3(DAYS.x, 0, DAYS.y)))
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		n.rotation.y = 0.35 * sin(float(t[0]) * 0.23) + 0.10 * sin(float(t[0]) * 0.71))


## what of the yard is seen while the guard's own zone is put away
static func stand_in(k: Cd) -> void:
	mast(k)
