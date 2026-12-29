extends RefCounted
## THE ABBOT'S ROOMS (PLAN.md, section 3), at the top of the Red House. One waits. Everything here is plain, and none of it was cheap: it was made by people who could have had anything
## for somebody who could have had anything, and who asked for a bench, a table and a cot. Six rooms, and no two have the same thing over one's head:
##   THE ANTECHAMBER  a low white barrel, wider than it is long, and in it one bench, one lamp and one door. The lamp hangs on a long cord and swings in the draught of whoever comes in,
##                    and every shadow with it. If one sits still it hangs still in forty seconds, and when it hangs still the door is open. Nobody opened it.
##   THE STUDY        a roof of straight beams, not one of them bent, that lies flat over the bedroom's door and stands up in a parabola over the window. The window is round, and what one
##                    sees through it is the roof of the Assembly, which is in the way.
##   THE LOGGIA       the valley, to the left and to the right of a cone of tiles.
##   THE BEDCHAMBER   one old post in the middle, and the vault opens out from it like a tree's crown over a cot. The walls were painted once from the floor up, and let fade; where a great
##                    bed stood nobody saw the picture, so there it is still fresh.
##   ONE BREATH       a boat of blue glass, turned over. One lamp. Eight pieces of the glass are gold. There is a gap.
##   THE ATTENDANT    three bays of brick, warm and full: a kettle, forty keys, and what people have sent.
## Axes: x east, z south, y up from the floor (67 m). Azimuths in degrees from north, eastward.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Wares := preload("res://longsong/ls_wares.gd")
const Flora := preload("res://longsong/ls_tree.gd")

const SH := "res://longsong/shaders/"
const O := Vector3(0.0, 67.0, 134.0)       # where this zone's axes begin, in the world
const LIME := "plaster.white_stucco_02"

# the antechamber: a barrel from east to west
const AX0 := 2.6
const AX1 := 12.0
const AZ := -9.5                           # its middle line, on which the study's door is
const AH := 6.1                            # half its breadth
const AS := 1.0                            # where it springs
const AC := 3.6                            # ... and how high over that it goes
const HANG := Vector3(7.0, 4.58, -9.5)     # what the lamp hangs from
const CORD := 2.42
const BENCH := Vector3(11.62, 0.0, -6.25)
const SEATS := [-1.45, -0.87, -0.29, 0.29, 0.87, 1.45]
# the study
const SX0 := -9.4                          # its arcade's face
const SX1 := 1.4
const SC := -4.0                           # its middle line, and the window's
const N := -15.6
const S := -3.4
const LOW := 3.1                           # the beams lie so high at the walls, and all along the south
const UP := 2.9                            # and so much higher over the window
const BEAMS := 19
const EYE := Vector2(2.20, 1.75)           # the window: how high its middle, and its radius
const NT := 1.4                            # the wall it is in
const LX := 5.85                           # the loggia, half: the outer wall leans, and its opening is narrower the higher one stands
const TABLE := Vector3(-4.0, 0.0, -12.25)
const GLOBE := Vector3(-7.75, 1.18, -13.75)
# the bedchamber
const BX0 := -12.0
const BX1 := -1.4
const BZ0 := -2.0
const BZ1 := 8.0
const POST := Vector3(-6.7, 0.0, 3.0)
const PR := 0.17
const FOOT := 1.55                         # where the vault leaves the post
const FAN := 0.6835                        # r = PR + FAN (y - FOOT)^2: a parabola on its side
# one breath
const HX0 := -0.2
const HX1 := 12.0
const HZ := 3.0
const GLIM := Vector3(5.9, 1.56, 3.0)      # its lamp
const GOLD := [[2.35, -1.0, 1.52], [3.55, 1.0, 1.86], [4.7, -1.0, 1.12], [6.1, 1.0, 1.34], [6.9, -1.0, 1.98], [8.1, 1.0, 1.62], [8.9, -1.0, 1.44], [10.2, 1.0, 1.20]]
const GAP := [5.35, -1.0, 1.62]
# the attendant's
const PX := [-12.0, -4.45, -3.95, 3.35, 3.85, 12.0]
const PZ0 := 9.4
const PZ1 := 16.0


static func R(x0: float, z0: float, x1: float, z1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)])


static func V(r: float, y: float) -> Vector2:
	return Vector2(r, y)


# ------------------------------------------------------------------ what it is made of
static func materials(m: RefCounted) -> void:
	LsMats.materials(m)
	if (m.get("added") as Dictionary).has("ab.lime"):
		return
	var a: Color = m.call("avg", LIME)
	var mean := Vector3(a.r, a.g, a.b)
	var heads := PackedVector4Array()
	for s: float in SEATS:
		var h := 0.5 + 0.5 * sin(s * 7.3 + 1.0)
		heads.append(Vector4(O.x + AX1, O.y + 1.20 + 0.10 * h, O.z + BENCH.z + s + 0.05 * sin(s * 11.0), 0.105 + 0.035 * h))
	var lime := func(name: String, tint: Vector3, spots: PackedVector4Array) -> void:
		var s := ShaderMaterial.new()
		s.shader = load(SH + "ls_abbot_lime.gdshader")
		s.set_shader_parameter("alb", m.call("tex", LIME, "albedo"))
		s.set_shader_parameter("nrm", m.call("tex", LIME, "normal"))
		s.set_shader_parameter("mean_c", mean)
		s.set_shader_parameter("tint", tint)
		var sp := spots.duplicate()
		sp.resize(16)
		s.set_shader_parameter("spots", sp)
		s.set_shader_parameter("spots_n", spots.size())
		m.call("add", name, {"mat": s, "gi": Color(tint.x, tint.y, tint.z)})
	lime.call("ab.lime", Vector3(0.80, 0.755, 0.665), PackedVector4Array())
	lime.call("ab.limeh", Vector3(0.80, 0.755, 0.665), heads)
	# the floor one waits on
	var fl := ShaderMaterial.new()
	fl.shader = load(SH + "ls_abbot_floor.gdshader")
	var st: Color = m.call("avg", "stone.chiselled")
	for q: Array in [["alb", m.call("tex", LIME, "albedo")], ["nrm", m.call("tex", LIME, "normal")], ["stone", m.call("tex", "stone.chiselled", "albedo")], ["mean_c", mean], ["mean_s", Vector3(st.r, st.g, st.b)]]:
		fl.set_shader_parameter(q[0], q[1])
	var way := PackedVector4Array()
	for q: Array in [[12.6, -9.62, 0.60, 0.52], [11.4, -9.45, 0.62, 0.55], [10.75, -8.6, 0.66, 0.55], [10.72, -7.2, -0.72, 0.62],      # from the stair to the bench
			[10.85, -7.75, 0.80, 0.55], [10.80, -6.3, 0.84, 0.60], [10.85, -4.85, -0.74, 0.55],                                              # where their feet have been
			[10.55, -6.45, 0.72, 0.50], [8.9, -7.35, 0.84, 0.44], [6.4, -8.45, 0.86, 0.43], [4.2, -9.25, 0.90, 0.45], [2.75, -9.5, -1.0, 0.56],   # from the bench to the door
			[6.15, -8.60, 0.34, 0.34], [5.35, -8.20, 0.62, 0.40], [5.55, -7.62, 0.58, 0.40], [6.35, -7.70, 0.36, 0.36], [7.10, -8.05, -0.22, 0.32]]:   # and where some have turned back
		way.append(Vector4(O.x + float(q[0]), O.z + float(q[1]), q[2], q[3]))
	fl.set_shader_parameter("worn_n", way.size())
	way.resize(24)
	fl.set_shader_parameter("worn", way)
	m.call("add", "ab.floor", {"mat": fl, "gi": Color(0.13, 0.060, 0.042)})
	# the painted room
	var g := ShaderMaterial.new()
	g.shader = load(SH + "ls_abbot_ghost.gdshader")
	for q: Array in [["alb", m.call("tex", LIME, "albedo")], ["nrm", m.call("tex", LIME, "normal")], ["pic", m.call("tex", LsMats.PAT + "order/mural-cataclysm", "albedo")], ["mean_c", mean], ["o", O], ["room", Vector4(BX0, BZ0, BX1, BZ1)]]:
		g.set_shader_parameter(q[0], q[1])
	m.call("add", "ab.ghost", {"mat": g, "gi": Color(0.56, 0.49, 0.40)})
	# the globe
	var gl := ShaderMaterial.new()
	gl.shader = load(SH + "ls_abbot_globe.gdshader")
	var pa: Color = m.call("avg", "paper.parchment")
	gl.set_shader_parameter("alb", m.call("tex", "paper.parchment", "albedo"))
	gl.set_shader_parameter("mean_c", Vector3(pa.r, pa.g, pa.b))
	m.call("add", "ab.globe", {"mat": gl, "gi": Color(0.42, 0.32, 0.20)})
	# the blue
	var b := ShaderMaterial.new()
	b.shader = load(SH + "ls_abbot_blue.gdshader")
	b.set_shader_parameter("lamp", O + GLIM)
	b.set_shader_parameter("mid_z", O.z + HZ)
	b.set_shader_parameter("way", Vector3(O.x + HX0, O.x + GLIM.x - 0.55, 0.42))
	var gold := PackedVector4Array()
	for q: Array in GOLD:
		var p := O + at_hull(q)
		gold.append(Vector4(p.x, p.y, p.z, 0.052))
	b.set_shader_parameter("gold", gold)
	var gp := O + at_hull(GAP)
	b.set_shader_parameter("gap", Vector4(gp.x, gp.y, gp.z, 0.056))
	m.call("add", "ab.blue", {"mat": b, "gi": Color(0.010, 0.050, 0.30)})
	# and what is a shade off what the house has
	LsMats.variant(m, "f.wood", "ab.boardd", {"tint": "d8b894", "gain": 0.92, "rough_add": 0.22})      # boards on which a bed stood: they were never waxed
	LsMats.variant(m, "m.timb", "ab.post", {"tint": "f0d6b8", "gain": 0.98, "nscale": 0.7})
	LsMats.variant(m, "m.timb", "ab.polish", {"tint": "ffe0b8", "gain": 1.45, "rough_mul": 0.45, "rough_add": 0.0, "nscale": 0.15})
	LsMats.variant(m, "m.timb", "ab.beam", {"tint": "e2c6a8", "gain": 0.86, "nscale": 0.8})
	LsMats.variant(m, "c.maro", "ab.seat", {"tint": "8c3a2e", "gain": 3.2})
	LsMats.variant(m, "m.brick", "ab.brick", {"tile": 0.92, "tint": "f4ebde", "gain": 1.45, "sat": 0.42})      # brick that has been limewashed, and brushed, and limewashed
	LsMats.variant(m, "m.iron", "ab.dusty", {"tint": "d8cfc0", "gain": 1.35, "metal": 0.25, "rough_add": 0.35})
	m.call("add", "g.breath", {"s": "sn_glow", "lib": "stone.alabaster", "glow": Vector3(1.0, 0.86, 0.66), "energy": 1.7, "tile": 0.7, "rim": 0.6, "flick": 0.4, "lit": 1.0})
	Flora.materials(m)


# ------------------------------------------------------------------ shapes this zone needs and nobody else has
## one of the small things that lie about (part)
static func _ware(k: Kit, id: String) -> String:
	var nm := "ab_w_" + id
	if not k.has_part(nm):
		Wares.draw(id, k.part(nm, 30.0))
	return nm


## a full round opening in a wall whose mason leaves it a square one: the four corners, before and behind, and the reveal all round. s along the run, cy its middle, r its radius
static func _eye(k: Kit, key: String, rev: String, run: RefCounted, s: float, cy: float, r: float, t: float, back := "") -> void:
	var n := 64
	for j in n:
		var a := TAU * j / n
		var b := TAU * (j + 1) / n
		var A := Vector2(s + cos(a) * r, cy + sin(a) * r)
		var B := Vector2(s + cos(b) * r, cy + sin(b) * r)
		var y := cy + r if sin((a + b) * 0.5) > 0.0 else cy - r
		for q: Array in ([[0.0, key], [t, back]] if back != "" else [[0.0, key]]):
			var d: float = q[0]
			k.face(q[1], PackedVector3Array([run.p(A.x, y, d), run.p(B.x, y, d), run.p(B.x, B.y, d), run.p(A.x, A.y, d)]), run.n(s) * (1.0 if d == 0.0 else -1.0))
		var na: Vector3 = -(run.t(s) * cos(a) + Vector3(0, sin(a), 0))
		var nb: Vector3 = -(run.t(s) * cos(b) + Vector3(0, sin(b), 0))
		M.q4(k, rev, [run.p(A.x, A.y, 0.0), run.p(B.x, B.y, 0.0), run.p(B.x, B.y, t), run.p(A.x, A.y, t)], [na, nb, nb, na], [Vector2(0, r * a), Vector2(0, r * b), Vector2(t, r * b), Vector2(t, r * a)])


## one leaf that fills a parabola by itself (P.door's `draw`): boards, two ledges on either side, iron, a ring
static func _leaf(q: Kit, w: float, h: float, rise: float, key := "ab.post", strap := "m.iron") -> void:
	var hd := func(x: float) -> float: return h - 0.012 - rise * pow(clampf((x - w * 0.5) / (w * 0.5), -1.0, 1.0), 2.0)
	var n := maxi(3, roundi(w / 0.19))
	for j in n:
		var a := w * j / n + 0.002
		var b := w * (j + 1) / n - 0.002
		var pl := PackedVector2Array([V(a, 0.004), V(b, 0.004)])
		for c in 5:
			var x := lerpf(b, a, c / 4.0)
			pl.append(V(x, hd.call(x)))
		P.slab(q, key, pl, -0.030, 0.030)
		if j > 0:
			P.slab(q, key, PackedVector2Array([V(a - 0.012, 0.01), V(a + 0.008, 0.01), V(a + 0.008, (hd.call(a) as float) - 0.02), V(a - 0.012, (hd.call(a) as float) - 0.02)]), -0.010, 0.010)
	for e: float in [-1.0, 1.0]:
		for y: float in [0.17, (h - rise) * 0.93]:
			q.bx(strap, 0.0, y - 0.030, minf(e * 0.030, e * 0.040), w - 0.16, y + 0.030, maxf(e * 0.030, e * 0.040), 0.003)
			for c in 4:
				q.put(P.stud(q), Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(0.10 + (w - 0.30) * c / 3.0, y, e * 0.040)))
		q.put(P.pull(q), Transform3D(Basis(Vector3.UP, 0.0 if e > 0.0 else PI), Vector3(w - 0.17, 1.05, e * 0.034)))


## two barrels through one another over a room of four walls, each a parabola from wall to wall: under every wall's arch one can stand, and in the four corners it comes down to y0. The
## courses run along each of the barrels; over the lines where they meet there is a rib of lime, and a thinner one along each wall
static func _groin(k: Kit, key: String, x0: float, z0: float, x1: float, z1: float, y0: float, h: float) -> void:
	var c := Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)
	var hw := Vector2((x1 - x0) * 0.5, (z1 - z0) * 0.5)
	var n := 32
	for s in 4:
		var e := -1.0 if s % 2 == 0 else 1.0
		var w := hw.x if s < 2 else hw.y
		var far := hw.y if s < 2 else hw.x
		var run := 0.0
		for j in n:
			var a := -1.0 + 2.0 * j / n
			var b := -1.0 + 2.0 * (j + 1) / n
			var step := Vector2((b - a) * w, h * (a * a - b * b)).length()
			var p: Array = []
			var nn: Array = []
			var uv: Array = []
			for q: Array in [[a, 1.0, run], [b, 1.0, run + step], [b, absf(b), run + step], [a, absf(a), run]]:
				var u: float = q[0]
				var v: float = e * float(q[1]) * far
				var y := y0 + h * (1.0 - u * u)
				p.append(Vector3(c.x + (u * w if s < 2 else v), y, c.y + (v if s < 2 else u * w)))
				nn.append((Vector3(-2.0 * h * u, -w, 0.0) if s < 2 else Vector3(0.0, -w, -2.0 * h * u)).normalized())
				uv.append(Vector2(v, float(q[2])))
			M.q4(k, key, p, nn, uv)
			run += step
	for e: float in [1.0, -1.0]:
		var way := Vector3(hw.x, 0.0, hw.y * e)
		M.rib(k, "ab.lime", Vector3(c.x, y0 - 0.115, c.y), way, 2.0 * way.length(), h, 0.19, 0.15, {"n": 34, "solid": false})
	for e: float in [-1.0, 1.0]:
		M.rib(k, "ab.lime", Vector3(c.x, y0 - 0.085, c.y + e * (hw.y - 0.05)), Vector3.RIGHT, 2.0 * hw.x, h, 0.11, 0.12, {"n": 30, "solid": false})
		M.rib(k, "ab.lime", Vector3(c.x + e * (hw.x - 0.05), y0 - 0.085, c.y), Vector3.BACK, 2.0 * hw.y, h, 0.11, 0.12, {"n": 30, "solid": false})
	k.push(k.at(Vector3(c.x, y0 + h - 0.095, c.y)))
	k.lathe("ab.lime", PackedVector2Array([V(0.0, -0.075), V(0.045, -0.075), V(0.055, -0.050), V(0.115, -0.046), V(0.185, -0.020), V(0.205, 0.015), V(0.205, 0.10)]), 28)
	k.pop()
	for ex: float in [-1.0, 1.0]:
		for ez: float in [-1.0, 1.0]:
			k.push(k.at(Vector3(c.x + ex * hw.x, y0, c.y + ez * hw.y)))
			k.lathe("ab.lime", PackedVector2Array([V(0.0, -0.46), V(0.045, -0.45), V(0.075, -0.40), V(0.080, -0.33), V(0.150, -0.24), V(0.235, -0.17), V(0.255, -0.15), V(0.255, -0.085), V(0.0, -0.085)]), 24)
			k.pop()
			k.sol_box(c.x + ex * hw.x - 0.34, 0.0, c.y + ez * hw.y - 0.34, c.x + ex * hw.x + 0.34, 2.4, c.y + ez * hw.y + 0.34)


## a hoop about an axis that lies north and south: prof (radius, how far north of c), clockwise as one looks along it from the middle of the hoop
static func _hoop(k: Kit, key: String, c: Vector3, prof: PackedVector2Array, seg := 64) -> void:
	var p := prof.duplicate()
	p.reverse()
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), c))
	k.lathe(key, p, seg)
	k.pop()


## what an arch's haunches are to a shoulder (the mason leaves a way through a wall square): c is the middle of its foot, along its breadth, half its depth
static func _haunch(k: Kit, c: Vector3, along: Vector3, half: Vector3, w: float, h: float, rise: float) -> void:
	for e: float in [-1.0, 1.0]:
		for q: Array in [[1.0, 0.74], [0.74, 0.45]]:
			var pts := PackedVector3Array()
			for s: Vector3 in [half, -half]:
				for t: float in q:
					pts.append(c + s + along * e * w * 0.5 + Vector3(0, h - rise * t, 0))
					if t < 1.0:
						pts.append(c + s + along * e * w * 0.5 * sqrt(t) + Vector3(0, h - rise * t, 0))
			k.sol_hull(pts)


## how high the study's beams lie: flat along the south wall, a parabola on the north one, and straight from one to the other
static func roof(x: float, z: float) -> float:
	var q := clampf((x - SC) / (SX1 - SC), -1.0, 1.0)
	return LOW + UP * (1.0 - q * q) * (S - z) / (S - N)


## the lamp on the post hangs from an arm as long as a forearm, on the side of whoever comes in: so the post throws its shadow into the corner where there is nothing
const ARM := 338.0
static func arm_end() -> Vector3:
	return POST + Basis(Vector3.UP, P.face(ARM)) * Vector3(0, 1.44, PR + 0.36)


## the vault over the bed: how high at so far from the post
static func fan(r: float) -> float:
	return FOOT + sqrt(maxf(0.0, r - PR) / FAN)


## the blue boat: half its breadth and its height at x
static func beam_of(x: float) -> float:
	var t := lerpf(0.092, 1.0, clampf((x - HX0) / (HX1 - HX0), 0.0, 1.0))
	return 4.55 * pow(maxf(0.0, sin(PI * t)), 1.32)


static func keel(x: float) -> float:
	var t := clampf((x - HX0) / (HX1 - HX0), 0.0, 1.0)
	return 2.62 + 1.55 * pow(sin(PI * lerpf(0.0, 0.93, pow(t, 0.92))), 0.9)


## its section on one side: [z out from the middle, y], from the middle of the floor over the cove to the keel; and which of them is the foot
static func section(x: float) -> Array:
	var a := maxf(beam_of(x), 0.004)
	var h := keel(x)
	var c := minf(0.85, a * 0.55)
	var yc := c * 0.72
	var p := PackedVector2Array()
	for j in 9:
		p.append(Vector2((a - c) * j / 8.0, 0.0))
	var e := Vector2(a * sqrt(1.0 - yc / h), yc)
	for j in range(1, 9):
		var t := j / 8.0
		p.append(Vector2(a - c, 0.0).lerp(Vector2(a, 0.0), t).lerp(Vector2(a, 0.0).lerp(e, t), t))
	for j in range(1, 23):
		var z := e.x * (1.0 - j / 22.0)
		p.append(Vector2(z, h * (1.0 - z * z / (a * a))))
	return [p, 8]


## where a piece of its glass is: [x, side, how high]
static func at_hull(q: Array) -> Vector3:
	var x: float = q[0]
	return Vector3(x, q[2], HZ + float(q[1]) * beam_of(x) * sqrt(1.0 - float(q[2]) / keel(x)))


# ------------------------------------------------------------------ building it
static func build(z: Node3D) -> void:
	var k: Kit = z.get("k")
	var m: RefCounted = z.get("mats")
	z.set_meta("start", [Vector3(11.0, 0.1, -9.6), PI * 0.5])
	_ante(k, z)
	_study(k, m, z)
	_loggia(k, z)
	_bed(k, m, z)
	_blue(k, z)
	_attendant(k, m, z)
	_light(k, m, z)


# ------------------------------------------------------------------ the antechamber
static func _ante(k: Kit, z: Variant) -> void:
	k.flat("ab.floor", R(AX0, AZ - AH, AX1, AZ + AH), 0.0)
	k.sol_floor(R(1.4, AZ - AH - 0.6, 12.8, AZ + AH + 0.6), 0.0, 0.5)
	M.vault(k, "ab.lime", Vector2(AX0, AZ), Vector2(AX1, AZ), 2.0 * AH, AS, AC, {"n": 56, "m": 5})
	var mid := Vector2(7.0, AZ)
	for e: float in [-1.0, 1.0]:
		var w := M.Flat.new(Vector2(AX0, AZ + e * AH), Vector2(AX1, AZ + e * AH), mid)
		M.wall(k, "ab.lime", w, 0.5, 0.0, AS, [])
		k.sol_hull(PackedVector3Array([Vector3(AX0, AS, AZ + e * AH), Vector3(AX1, AS, AZ + e * AH), Vector3(AX0, 2.6, AZ + e * 4.5), Vector3(AX1, 2.6, AZ + e * 4.5), Vector3(AX0, 2.6, AZ + e * AH), Vector3(AX1, 2.6, AZ + e * AH)]))
	# the wall with the door in it: a white parabola twelve metres wide, and nothing on it
	var door := {"s": AH, "w": 1.4, "h": 2.6, "rise": 1.43}
	M.tympanum(k, "ab.lime", Vector2(AX0, AZ), Vector2(0, 1), mid, 2.0 * AH, AS, AC, 0.0, [door], {"t": 0.6, "sillkey": "m.hone"})
	var into := {"s": AH - 0.1, "w": 1.4, "h": 2.6, "rise": 1.43}
	M.tympanum(k, "ab.limeh", Vector2(AX1, AZ), Vector2(0, 1), mid, 2.0 * AH, AS, AC, 0.0, [into], {"t": 0.8, "revkey": "ab.lime", "sillkey": "m.hone"})
	_bench(k)


## the bench: one plank as thick as a hand, on three stones. It has been sat in for so long that one knows where to
static func _bench(k: Kit) -> void:
	k.push(k.at(BENCH, P.face(270.0)))
	var L := 1.86
	var rows: Array = []
	for j in 9:
		var zz := lerpf(-0.19, 0.19, j / 8.0)
		var row := PackedVector3Array()
		for c in 73:
			var x := lerpf(-L, L, c / 72.0)
			var y := 0.470
			for s: float in SEATS:
				y -= 0.024 * exp(-pow((x - s) / 0.185, 2.0)) * (1.0 - 0.75 * pow((zz + 0.01) / 0.19, 2.0))
			row.append(Vector3(x, y - 0.006 * pow(absf(zz) / 0.19, 6.0), zz))
		rows.append(row)
	k.sheet("ab.polish", rows, false, -1.0)
	for e: float in [-1.0, 1.0]:      # its long edges follow the hollows
		var top: PackedVector3Array = rows[0 if e < 0.0 else 8]
		var low := PackedVector3Array()
		for p: Vector3 in top:
			low.append(Vector3(p.x, 0.385, p.z))
		k.sheet("ab.post", [top, low], false, -e)
		k.face("ab.post", PackedVector3Array([Vector3(e * L, 0.385, -0.19), Vector3(e * L, 0.385, 0.19), Vector3(e * L, 0.464, 0.19), Vector3(e * L, 0.464, -0.19)]), Vector3(e, 0, 0))
	k.face("ab.post", PackedVector3Array([Vector3(-L, 0.385, -0.19), Vector3(L, 0.385, -0.19), Vector3(L, 0.385, 0.19), Vector3(-L, 0.385, 0.19)]), Vector3.DOWN)
	for x: float in [-1.42, 0.0, 1.42]:
		k.bx("m.chis", x - 0.11, 0.0, -0.17, x + 0.11, 0.385, 0.155, 0.018, "b")
	k.pop()
	k.sol_box(BENCH.x - 0.19, 0.0, BENCH.z - 1.86, BENCH.x + 0.19, 0.46, BENCH.z + 1.86)


# ------------------------------------------------------------------ the study
static func _study(k: Kit, m: RefCounted, z: Variant) -> void:
	k.flat("f.wood", R(-12.0, N, SX1, S), 0.0)
	k.sol_floor(R(-12.6, N - NT, 2.0, S + 0.7), 0.0, 0.5)
	var mid := Vector2(SC, -9.0)
	# the north wall, under the beams' ends: the great window, and the way out beside it
	var out := {"s": 0.0 - SX0, "w": 1.6, "h": 2.6, "rise": 1.43}
	var eye := {"s": SC - SX0, "w": EYE.y * 2.0, "y": EYE.x - EYE.y, "h": EYE.y * 2.0, "head": "flat"}
	M.tympanum(k, "ab.lime", Vector2(SC, N), Vector2(1, 0), mid, SX1 - SX0, LOW, UP, 0.0, [eye, out], {"t": NT, "sillkey": "m.hone"})
	var nr := M.Flat.new(Vector2(SX0, N), Vector2(SX1, N), mid)
	_eye(k, "ab.lime", "ab.lime", nr, SC - SX0, EYE.x, EYE.y, NT)
	# the other walls, no higher than a room for writing in
	M.wall(k, "ab.lime", M.Flat.new(Vector2(SX1, S), Vector2(SX1, N), mid), 0.6, 0.0, LOW, [{"s": S - AZ, "w": 1.4, "h": 2.6, "rise": 1.43}], {"sillkey": "m.hone"})
	M.wall(k, "ab.lime", M.Flat.new(Vector2(SX1, S), Vector2(SX0, S), mid), 0.7, 0.0, LOW, [{"s": SX1 + 6.0, "w": 1.1, "h": 2.3, "rise": 1.02}], {"sillkey": "m.hone"})
	# three arches, and behind them the books
	var arches: Array = []
	for s: float in [2.15, 6.10, 10.05]:
		arches.append({"s": s, "w": 2.9, "h": 2.62, "rise": 1.75, "nosill": true})
		_haunch(k, Vector3(SX0 - 0.25, 0.0, N + s), Vector3(0, 0, 1), Vector3(0.25, 0, 0), 2.9, 2.62, 1.75)
	M.wall(k, "ab.lime", M.Flat.new(Vector2(SX0, N), Vector2(SX0, S), mid), 0.5, 0.0, LOW, arches, {"back": true})
	var aisle := Vector2(-10.9, -9.0)
	for w: Array in [[Vector2(-12.0, N), Vector2(-9.9, N)], [Vector2(-9.9, S), Vector2(-12.0, S)], [Vector2(-12.0, S), Vector2(-12.0, N)]]:
		M.wall(k, "ab.lime", M.Flat.new(w[0], w[1], aisle), 0.5, 0.0, 2.78, [])
	k.flat("m.plank", R(-12.0, N, -9.9, S), 2.78, false)
	for j in 17:
		var jz := lerpf(N + 0.35, S - 0.35, j / 16.0)
		k.bx("ab.beam", -12.0, 2.62, jz - 0.05, -9.9, 2.78, jz + 0.05, 0.008, "tew")
	# the roof: nineteen beams, each as straight as the day it was sawn
	var rows: Array = []
	for r in 15:
		var zz := lerpf(S, N, r / 14.0)
		var row := PackedVector3Array()
		for c in 41:
			var x := lerpf(SX0, SX1, c / 40.0)
			row.append(Vector3(x, roof(x, zz), zz))
		rows.append(row)
	k.sheet("ab.lime", rows, false, -1.0)
	for j in BEAMS:
		var x := lerpf(SX0, SX1, (j + 0.5) / BEAMS)
		P.slope(k, "ab.beam", Vector3(x, roof(x, S) - 0.10, S), Vector3(x, roof(x, N) - 0.10, N + 0.005), 0.155, 0.235, false)
		# what each lies on: a stone let into the wall, of the length that was left over
		k.push(Transform3D(Basis.IDENTITY, Vector3(x, roof(x, N) - 0.215, N)))
		k.bx("m.hone", -0.135, -0.13, 0.0, 0.135, 0.0, 0.34, 0.02, "n")
		k.pop()
	k.bx("ab.beam", SX0, LOW - 0.36, S - 0.12, SX1, LOW - 0.215, S, 0.012, "sew")
	_window(k, z)
	_desk(k, m, z)
	_books(k)
	_globe(k)
	_stove(k, z)
	_lies(k)
	_sticks(k)
	# the doors
	var host: Node = z.host
	var waited := func() -> bool:
		return bool(host.call("has", "waited")) or bool(host.call("has", "anywhere")) or not bool(host.get("walk_mode"))
	var d: Dictionary = P.door(z, "abb.waits", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(2.0, 0.0, AZ)), 1.4, 2.6, {"rise": 1.43, "way": 1.0, "speed": 0.5, "key": "ab.post", "strap": "m.iron", "when": waited, "name": "The door",
		"no": ["From inside, kindly", "\"Do sit down.\""], "knock": "Knock"})
	z.set_meta("door", d)
	P.door(z, "abb.out", Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, 0.03, -16.3)), 1.6, 2.57, {"rise": 1.40, "key": "ab.post", "strap": "m.iron", "back": 0.0})
	P.door(z, "abb.rest", Transform3D(Basis(Vector3.UP, PI), Vector3(-6.0, 0.0, -2.7)), 1.1, 2.3, {"one": true, "draw": func(q: Kit, w: float, h: float) -> void: _leaf(q, w, h, 1.02)})
	P.door(z, "abb.ask", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(12.8, 0.0, -9.6)), 1.4, 2.6, {"rise": 1.43, "key": "m.lacr"})


## THE WINDOW: a wheel of eight spokes in a hole one could walk through, set so far out that there is a bed's breadth of sill before it. Its hub opens, if one lifts first
static func _window(k: Kit, z: Variant) -> void:
	var c := Vector3(SC, EYE.x, N)
	_hoop(k, "m.hone", c, PackedVector2Array([V(EYE.y + 0.13, 0.0), V(EYE.y + 0.13, -0.05), V(EYE.y + 0.10, -0.075), V(EYE.y + 0.03, -0.075), V(EYE.y - 0.004, -0.045), V(EYE.y - 0.004, 0.02)]), 72)
	var f := Vector3(SC, EYE.x, N - 0.98)
	_hoop(k, "ab.post", f, PackedVector2Array([V(EYE.y + 0.01, -0.07), V(EYE.y - 0.11, -0.07), V(EYE.y - 0.13, -0.05), V(EYE.y - 0.13, 0.05), V(EYE.y - 0.11, 0.07), V(EYE.y + 0.01, 0.07)]), 72)
	_hoop(k, "ab.post", f, PackedVector2Array([V(0.62, -0.06), V(0.54, -0.06), V(0.525, -0.045), V(0.525, 0.045), V(0.54, 0.06), V(0.62, 0.06), V(0.635, 0.045), V(0.635, -0.045), V(0.62, -0.06)]), 56)
	k.push(Transform3D(Basis.IDENTITY, f))
	for j in 8:
		k.push(Transform3D(Basis(Vector3.BACK, TAU * (j + 0.5) / 8.0), Vector3.ZERO))
		k.bx("ab.post", 0.60, -0.030, -0.045, EYE.y - 0.10, 0.030, 0.045, 0.012, "ew")
		k.pop()
	k.pop()
	_hoop(k, "glass", f, PackedVector2Array([V(EYE.y - 0.12, 0.004), V(0.58, 0.004)]), 40)
	# what one sits on in it
	var y := 0.60
	var hw := sqrt(EYE.y * EYE.y - pow(EYE.x - y, 2.0))
	k.bx("ab.polish", SC - hw - 0.10, y - 0.045, N - 0.88, SC + hw + 0.10, y, N + 0.06, 0.012)
	k.bx("c.wool", SC - hw + 0.06, y, N - 0.78, SC + hw - 0.40, y + 0.055, N - 0.04, 0.025)
	k.put(P.cushion(k, "c.maro"), k.at(Vector3(SC - hw + 0.42, y + 0.055, N - 0.42), 0.25))
	k.sol_box(SC - hw, 0.0, N - 0.95, SC + hw, y + 0.04, N)
	k.sol_box(SC - EYE.y, 0.0, N - 1.05, SC + EYE.y, 4.0, N - 0.92)
	# the hub
	var g := Kit.new()
	_hoop(g, "ab.post", Vector3(0.52, 0, 0), PackedVector2Array([V(0.515, -0.035), V(0.455, -0.035), V(0.445, -0.025), V(0.445, 0.025), V(0.455, 0.035), V(0.515, 0.035), V(0.520, 0.025), V(0.520, -0.025), V(0.515, -0.035)]), 48)
	_hoop(g, "glass", Vector3(0.52, 0, 0), PackedVector2Array([V(0.45, 0.003), V(0.0, 0.003)]), 36)
	g.push(g.at(Vector3(0.98, 0.0, 0.03)))
	g.lathe_z("m.brass", Vector3.ZERO, 0.030, 0.020, 14)
	g.tube("m.brass", PackedVector3Array([Vector3(0, 0, 0.018), Vector3(-0.01, 0.0, 0.050), Vector3(-0.012, -0.085, 0.055)]), 0.0085, 7, true)
	g.pop()
	var hub: Node3D = z.mover("Hub", g, Transform3D(Basis.IDENTITY, f + Vector3(-0.52, 0, 0)))
	var st := {"open": 0.0, "to": 0.0, "jerk": 0.0, "tries": 0}
	var host: Node = z.host
	z.set_meta("hub", st)
	z.tick(func(dt: float) -> void:
		if float(st["jerk"]) > 0.0:
			st["jerk"] = maxf(0.0, float(st["jerk"]) - dt * 2.2)
		var was: float = st["open"]
		st["open"] = move_toward(was, st["to"], dt * 0.55)
		if was != float(st["open"]) or float(st["jerk"]) > 0.0:
			var e: float = st["open"]
			e = e * e * (3.0 - 2.0 * e)
			hub.transform = Transform3D(Basis(Vector3.UP, 1.25 * e + 0.018 * sin(float(st["jerk"]) * 22.0) * float(st["jerk"])), f + Vector3(-0.52, 0.018 * smoothstep(0.0, 0.12, float(st["open"])) * (1.0 - e), 0)))
	var at := Vector3(SC, 1.75, N - 0.55)
	var shut := func() -> bool: return float(st["to"]) < 0.5
	z.use(at, "Push the window", func(_c: Dictionary) -> bool:
		st["jerk"] = 1.0
		st["tries"] = int(st["tries"]) + 1
		host.call("sound", "wood", z.transform * f, 0.7)
		host.call("toast", "It sticks", "It has given a finger's breadth, and taken it back." if int(st["tries"]) < 3 else "There are marks under the frame, where it has been lifted.", 5.0)
		return true, {"id": "window", "name": "The window", "sub": "The middle of it opens", "reach": 2.6, "toward": f, "when": func() -> bool: return bool(shut.call()) and int(st["tries"]) < 3 and not bool(host.call("has", "read.abb.predecessors"))})
	z.use(at, "Lift, and then push", func(_c: Dictionary) -> bool:
		st["to"] = 1.0
		host.call("sound", "latch", z.transform * f, 0.7)
		host.call("sound", "bowl", z.transform * (f + Vector3(0, 6.0, -20.0)), 0.5)
		host.call("deed", "window", "Lift it first", "Somebody is asking something, down there, under the tiles. One cannot hear what. One can hear that nobody knows.")
		return true, {"id": "window2", "name": "The window", "sub": "The middle of it opens", "reach": 2.6, "toward": f, "when": func() -> bool: return bool(shut.call()) and (int(st["tries"]) >= 3 or bool(host.call("has", "read.abb.predecessors")))})
	z.use(at, "Pull the window to", func(_c: Dictionary) -> bool:
		st["to"] = 0.0
		host.call("sound", "wood", z.transform * f, 0.5)
		return true, {"id": "window3", "name": "The window", "sub": "It is cold", "reach": 2.6, "toward": f, "when": func() -> bool: return not bool(shut.call())})


## the table, with two chairs, the same
static func _desk(k: Kit, m: RefCounted, z: Variant) -> void:
	k.lathe_at("f.reed", Vector2(TABLE.x, TABLE.z), PackedVector2Array([V(1.95, 0.0), V(1.95, 0.012), V(1.90, 0.016), V(0.0, 0.016)]), 56)
	k.push(k.at(TABLE, PI * 0.5))      # (its long side runs from the window into the room)
	k.put(P.table(k, 1.9, 0.95, {"key": "ab.post", "top": "ab.polish", "h": 0.76}), Transform3D.IDENTITY)
	k.pop()
	k.sol_box(TABLE.x - 0.47, 0.0, TABLE.z - 0.95, TABLE.x + 0.47, 0.76, TABLE.z + 0.95)
	k.put(P.chair(k, "ab.post", "ab.seat"), k.at(Vector3(TABLE.x - 0.86, 0.016, TABLE.z - 0.10), P.face(88.0)))
	k.put(P.chair(k, "ab.post", "c.maro"), k.at(Vector3(TABLE.x + 0.86, 0.016, TABLE.z - 0.10), P.face(270.0)))
	for e: float in [-1.0, 1.0]:
		k.sol_cyl(Vector3(TABLE.x + e * 0.90, 0.0, TABLE.z - 0.10), 0.22, 0.92)
	# two drawers, on the side of whoever sits with their back to the books. One is not quite shut
	for q: Array in [[-0.36, 0.0], [0.36, 0.115]]:
		var x0: float = TABLE.x - 0.475 - float(q[1])
		var zc: float = TABLE.z + float(q[0])
		k.bx("ab.post", x0 - 0.018, 0.585, zc - 0.30, x0, 0.700, zc + 0.30, 0.004)
		k.lathe_z("m.brass", Vector3(x0 - 0.018, 0.642, zc), 0.0, 0.0, 6)
		k.ball("m.brass", Vector3(x0 - 0.034, 0.642, zc), 0.016, 10)
		if float(q[1]) > 0.0:
			for e: float in [-1.0, 1.0]:
				k.bx("ab.post", x0, 0.595, zc + e * 0.292 - 0.006, x0 + 0.30, 0.690, zc + e * 0.292 + 0.006)
			k.bx("ab.post", x0, 0.590, zc - 0.29, x0 + 0.30, 0.600, zc + 0.29)
			for j in 4:
				k.push(Transform3D(Basis(Vector3.UP, 0.10 * (j - 1.4)), Vector3(x0 + 0.075, 0.602 + 0.006 * j, zc - 0.12 + 0.08 * j)))
				k.bx("m.parch", -0.055, 0.0, -0.085, 0.055, 0.004, 0.085)
				k.lathe_at("m.redd", Vector2(0.0, 0.0), PackedVector2Array([V(0.015, 0.004), V(0.013, 0.008), V(0.0, 0.008)]), 10)
				k.pop()
	# what lies on it: not much. A bowl turned over; before the other chair a bowl the right way up
	k.put(P.desk_lamp(k), k.at(Vector3(TABLE.x + 0.05, 0.76, TABLE.z - 0.72), 0.4))
	k.put(P.open_leaves(k), k.at(Vector3(TABLE.x - 0.20, 0.76, TABLE.z - 0.08), P.face(90.0)))
	var over := _ware(k, "bowl")
	k.put(over, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(TABLE.x - 0.22, 0.76 + 0.062, TABLE.z + 0.46)))
	k.put(over, Transform3D(Basis.IDENTITY, Vector3(TABLE.x + 0.26, 0.76, TABLE.z + 0.18)))
	k.put(_ware(k, "ink"), k.at(Vector3(TABLE.x - 0.02, 0.76, TABLE.z + 0.30), 0.9))
	var host: Node = z.host
	z.use(Vector3(TABLE.x + 0.86, 0.7, TABLE.z - 0.10), "Sit down", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(TABLE.x + 0.80, 1.18, TABLE.z - 0.10), z.transform * Vector3(TABLE.x - 1.2, 1.35, TABLE.z - 1.6))):
			host.call("sound", "wood", z.transform * Vector3(TABLE.x + 0.86, 0.5, TABLE.z), 0.4)
			host.call("deed", "chair", "It is the right height", "Both chairs were made in the same week. This one has been dusted every day since, and nobody has ever sat in it.")
		return true, {"id": "sit", "name": "The other chair", "sub": "There is no shine on the arms of it", "reach": 2.2, "toward": Vector3(TABLE.x + 0.90, 0.6, TABLE.z - 0.10)})


## BOOKS IN PILES: a pile (part), of whatever was read last. Wrapped ones and bound ones, none of them straight
static func _pile(k: Kit, n: int) -> String:
	var nm := "ab_pile%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 44.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7100 + n * 31
	var y := 0.0
	var many: int = [7, 11, 16, 21, 13, 5][n]
	for j in many:
		var h := rng.randf_range(0.045, 0.105)
		var l := rng.randf_range(0.40, 0.56) * (1.0 - 0.12 * j / many)
		var w := rng.randf_range(0.17, 0.25) if rng.randf() < 0.7 else rng.randf_range(0.27, 0.34)
		p.push(p.at(Vector3(rng.randf_range(-0.03, 0.03), y, rng.randf_range(-0.03, 0.03)), rng.randf_range(-0.22, 0.22) + (PI * 0.5 if rng.randf() < 0.22 else 0.0)))
		if rng.randf() < 0.66:
			var cl: String = P.WRAPS[rng.randi() % P.WRAPS.size()]
			p.bx(cl, -l * 0.5, 0.008, -w * 0.5, l * 0.5, h - 0.008, w * 0.5, 0.012, "tb")
			p.bx("m.beam", -l * 0.5 - 0.006, 0.0, -w * 0.5 - 0.004, l * 0.5 + 0.006, 0.010, w * 0.5 + 0.004)
			p.bx("m.beam", -l * 0.5 - 0.006, h - 0.010, -w * 0.5 - 0.004, l * 0.5 + 0.006, h, w * 0.5 + 0.004)
			p.quad("c.white", Vector3(-0.03, -0.018, w * 0.5 + 0.006), Vector3(0.03, -0.018, w * 0.5 + 0.006), Vector3(0.03, h * 0.7, w * 0.5 + 0.003), Vector3(-0.03, h * 0.7, w * 0.5 + 0.003), Vector3.BACK)
		else:
			w = maxf(w, 0.24)
			l = minf(l, w * 1.42)
			var ck: String = ["m.maho", "m.beam", "m.maho", "c.dark"][rng.randi() % 4]
			p.bx("m.parch", -l * 0.5 + 0.008, 0.005, -w * 0.5 + 0.004, l * 0.5 - 0.008, h - 0.005, w * 0.5 - 0.010, 0.0, "tb")
			p.bx(ck, -l * 0.5, 0.0, -w * 0.5, l * 0.5, 0.006, w * 0.5)
			p.bx(ck, -l * 0.5, h - 0.006, -w * 0.5, l * 0.5, h, w * 0.5)
			p.bx(ck, -l * 0.5, 0.0, -w * 0.5 - 0.004, l * 0.5, h, -w * 0.5 + 0.004)
		if rng.randf() < 0.3:      # (somebody meant to come back to this)
			p.quad("m.parch", Vector3(l * 0.18, h * 0.5, w * 0.5 + 0.05), Vector3(l * 0.18 + 0.03, h * 0.5, w * 0.5 + 0.05), Vector3(l * 0.18 + 0.03, h * 0.5, w * 0.5 - 0.02), Vector3(l * 0.18, h * 0.5, w * 0.5 - 0.02), Vector3.UP)
		p.pop()
		y += h
	return nm


static func _books(k: Kit) -> void:
	# along the aisle's wall, two deep, with a way left between; and against the piers
	var tops := [0.52, 0.82, 1.20, 1.58, 0.98, 0.36]
	for j in 34:
		var h := absi(hash([j, "pile"]))
		var row := j % 2
		var x := -11.66 + 0.46 * row + 0.05 * float(h % 5 - 2)
		var zz := N + 0.45 + 0.68 * floorf(j / 2.0) + 0.06 * float((h / 7) % 5 - 2)
		if zz > S - 0.4 or (row == 1 and h % 4 == 0):
			continue
		var n := (h / 11) % 6
		if row == 0 and n == 5:
			n = 3
		if row == 1 and n == 3:
			n = 1
		k.put(_pile(k, n), k.at(Vector3(x, 0, zz), PI * 0.5 + 0.12 * float((h / 3) % 5 - 2)))
		k.sol_box(x - 0.17, 0.0, zz - 0.26, x + 0.17, tops[n], zz + 0.26)
	for q: Array in [[-9.10, -11.45, 2, 0.1], [-9.08, -7.55, 4, -0.2], [-9.05, -3.85, 1, 0.3], [-8.55, -3.78, 0, 0.1], [-7.35, -3.76, 3, -0.1], [0.98, -4.0, 2, 0.2], [0.40, -3.85, 0, -0.3], [-5.95, -14.95, 0, 0.5], [-1.75, -15.15, 4, -0.2],
			[-5.75, -11.15, 5, 0.7], [-6.05, -12.55, 0, 0.2]]:
		k.put(_pile(k, q[2]), k.at(Vector3(q[0], 0, q[1]), PI * 0.5 * float(int(q[2]) % 2) + float(q[3])))
		k.sol_box(float(q[0]) - 0.22, 0.0, float(q[1]) - 0.22, float(q[0]) + 0.22, tops[q[2]], float(q[1]) + 0.22)
	# a stool among them, and on it the lamp somebody reads by who has only come to fetch one
	k.put(P.stool(k), k.at(Vector3(-10.35, 0, -9.35), 0.4))
	k.sol_cyl(Vector3(-10.35, 0, -9.35), 0.17, 0.45)
	P.light_butter(k, Vector3(-10.35, 0.45, -9.35))


## the stove: a white one, low, where the roof is low, with a bench round two sides of it. What it has to say it says through eight holes
static func _stove(k: Kit, z: Variant) -> void:
	var x0 := -3.05
	var x1 := -1.35
	var z0 := S - 0.86
	k.bx("ab.lime", x0, 0.0, z0, x1, 1.46, S, 0.07, "sb")
	k.bx("ab.lime", x0 + 0.11, 1.46, z0 + 0.11, x1 - 0.11, 1.56, S, 0.05, "sb")
	k.bx("ab.lime", -2.52, 1.56, S - 0.44, -1.88, LOW - 0.36, S, 0.05, "stb")
	k.bx("ab.lime", x0 - 0.40, 0.0, z0 - 0.38, x1, 0.36, z0, 0.03, "sb")
	k.bx("ab.lime", x0 - 0.40, 0.0, z0, x0, 0.36, S, 0.0, "nseb")
	k.bx("ab.polish", x0 - 0.44, 0.36, z0 - 0.42, x1 + 0.03, 0.405, z0, 0.012, "s")
	k.bx("ab.polish", x0 - 0.44, 0.36, z0, x0, 0.405, S, 0.0, "nse")
	k.push(k.at(Vector3(-1.80, 0.84, z0), PI))
	k.bx("m.iron", -0.17, -0.20, 0.0, 0.17, 0.20, 0.016, 0.006, "n")
	k.lathe_z("m.brass", Vector3(0, 0.02, 0.016), 0.128, 0.012, 32)
	for j in 8:
		var a := TAU * j / 8.0
		k.lathe_z("g.valve", Vector3(cos(a) * 0.082, 0.02 + sin(a) * 0.082, 0.028), 0.0145, 0.0015, 12)
	k.ball("m.brass", Vector3(-0.145, -0.02, 0.030), 0.017, 10)
	k.pop()
	k.sol_box(x0 - 0.44, 0.0, z0 - 0.42, x1, 0.405, S)
	k.sol_box(x0, 0.0, z0, x1, 1.6, S)
	z.omni(Vector3(-1.80, 0.86, z0 - 0.16), Color(1.0, 0.50, 0.18), 0.32, 2.2, {"att": 1.2, "fog": 0.2, "stands": "the stove"})
	# on the bench, where the bricks are warm: a blanket, folded, and a cushion with a hollow in it
	for j in 2:
		k.bx("c.grey", x0 - 0.36, 0.406 + 0.030 * j, z0 + 0.18 + 0.01 * j, x0 - 0.05, 0.437 + 0.030 * j, z0 + 0.62 - 0.01 * j, 0.014)
	k.put(P.cushion(k, "ab.seat"), k.at(Vector3(-2.62, 0.405, z0 - 0.21), 0.12))
	k.sol_box(-3.02, 0.0, z0 - 0.60, -2.22, 0.50, z0)
	k.put(P.basket(k, 0.24, 0.34), k.at(Vector3(-1.00, 0.0, S - 0.42)))
	for j in 6:
		k.push(Transform3D(Basis(Vector3.UP, 0.9 + 0.35 * sin(j * 4.0)) * Basis(Vector3.RIGHT, 0.10 * sin(j * 3.0)), Vector3(-1.00 + 0.03 * sin(j * 2.0), 0.20 + 0.028 * j, S - 0.42)))
		k.tube("m.bark", PackedVector3Array([Vector3(-0.19, 0, 0.04 * sin(j * 2.7)), Vector3(0.19, 0, 0.04 * sin(j * 2.7))]), 0.021, 7, true)
		k.pop()
	k.sol_cyl(Vector3(-1.00, 0, S - 0.42), 0.25, 0.4)


## BEFORE THE STOVE: somebody reads here, on their stomach. A rug, and on it a cushion with the places of two elbows, a book, and the glasses that were taken off
static func _lies(k: Kit) -> void:
	P.rug(k, Vector3(-2.25, 0.0, -6.02), 2.7, 1.85, 0.05, "m.rug")
	var rows: Array = []
	for j in 15:
		var v := -1.0 + j / 7.0
		var row := PackedVector3Array()
		for i in 21:
			var u := -1.0 + i / 10.0
			var y := 0.105 * sqrt(maxf(0.0, 1.0 - pow(absf(u), 5.0))) * sqrt(maxf(0.0, 1.0 - pow(absf(v), 5.0)))
			for e: float in [-0.44, 0.40]:
				y *= 1.0 - 0.52 * exp(-(pow((u - e) / 0.20, 2.0) + pow((v + 0.12) / 0.34, 2.0)))
			row.append(Vector3(u * 0.40, y, v * 0.27))
		rows.append(row)
	k.push(k.at(Vector3(-2.52, 0.014, -5.72), 0.09))
	k.sheet("ab.seat", rows, false, -1.0)
	k.pop()
	k.put(P.open_book(k), k.at(Vector3(-2.55, 0.014, -5.24), 0.05))
	k.push(k.at(Vector3(-2.20, 0.016, -5.18), -0.55))
	for e: float in [-1.0, 1.0]:
		k.tube("m.brass", P.circle(0.021, 0.0, 18, Vector2(e * 0.027, 0.0)), 0.0013, 5)
		k.tube("m.brass", PackedVector3Array([Vector3(e * 0.048, 0.0, 0.0), Vector3(e * 0.052, 0.002, -0.012), Vector3(e * 0.045, 0.002, -0.12)]), 0.0011, 5)
	k.tube("m.brass", PackedVector3Array([Vector3(-0.007, 0.0, -0.004), Vector3(0.0, 0.0, -0.009), Vector3(0.007, 0.0, -0.004)]), 0.0013, 5)
	k.pop()


## NINE PEGS beside the door, and eight sticks on them, each as long as whoever walked with it was tall. The ninth leans on the table
static func _sticks(k: Kit) -> void:
	var tall := [1.28, 1.13, 1.36, 1.22, 1.04, 1.31, 1.25, 1.10, 1.19]
	var of := ["m.timb", "m.maho", "m.pale", "ab.post", "m.bark", "m.beam", "m.timb", "m.lack", "ab.post"]
	k.bx("ab.post", SX1 - 0.030, 1.575, -12.62, SX1, 1.665, -10.76, 0.008, "e")
	for j in 9:
		var zz := -12.48 + 0.20 * j
		k.tube("ab.polish", PackedVector3Array([Vector3(SX1 - 0.02, 1.622, zz), Vector3(SX1 - 0.095, 1.640, zz)]), PackedFloat32Array([0.013, 0.010]), 8, true)
		if j < 8:
			k.push(Transform3D(Basis(Vector3.RIGHT, 0.012 * sin(j * 5.0)), Vector3(SX1 - 0.060, 1.632, zz)))
			_stick(k, tall[j], of[j], j)
			k.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.012, 0.0), Vector3(0.0, -0.030, 0.017), Vector3(0.0, -0.078, 0.012), Vector3(0.0, -0.078, -0.012), Vector3(0.0, -0.030, -0.017), Vector3(0.0, 0.012, 0.0)]), 0.0026, 5)
			k.pop()
	# (from the floor over the table's edge)
	var foot := Vector3(-4.30, 0.0, -10.93)
	var over := Vector3(-4.26, 0.775, -11.275)
	var up := (over - foot).normalized()
	var ax := Vector3.RIGHT.slide(up).normalized()
	k.push(Transform3D(Basis(ax, up, ax.cross(up)), foot + up * (float(tall[8]) + 0.045)))
	_stick(k, tall[8], of[8], 8)
	k.pop()


## a stick that hangs from the origin: a hand's breadth down its head begins, and where a hand has been it is as smooth as glass
static func _stick(k: Kit, l: float, key: String, n: int) -> void:
	var p := PackedVector3Array()
	var r := PackedFloat32Array()
	for j in 9:
		var t := j / 8.0
		p.append(Vector3(0.006 * sin(t * 5.0 + n * 1.7), -0.045 - l * t, 0.007 * sin(t * 4.0 + n * 2.9)))
		r.append(lerpf(0.0155, 0.0115, t) + 0.0012 * sin(t * 17.0 + n))
	k.tube(key, p, r, 9, true)
	k.ball(key, p[0] + Vector3(0, -0.006, 0), 0.019 + 0.004 * float(n % 3), 10)
	k.tube("ab.polish", PackedVector3Array([p[0].lerp(p[1], 0.55), p[1], p[1].lerp(p[2], 0.75)]), r[1] + 0.0013, 9)
	k.tube("m.iron" if n % 2 == 0 else "m.brass", PackedVector3Array([p[8] + Vector3(0, 0.035, 0), p[8] + Vector3(0, -0.004, 0)]), 0.0135, 8, true)


## the globe: as high as one's chest, in a ring of wood on four legs
static func _globe(k: Kit) -> void:
	var r := 0.56
	if not k.has_part("ab_globe"):
		var p := k.part("ab_globe", 0.0)
		p.ball("ab.globe", Vector3.ZERO, r, 56)
	# it is hung so that the hole looks at whoever comes in, and the south is on top
	var la := -1.082
	var lo := 0.35
	var hd := Vector3(cos(la) * cos(lo), sin(la), cos(la) * sin(lo))
	var to := Vector3(0.50, 0.66, 0.56).normalized()
	var pole := to.lerp(Vector3.UP, 0.62).normalized()
	var fr := func(a: Vector3, b: Vector3) -> Basis:
		var w := a.cross(b).normalized()
		return Basis(a, w.cross(a), w)
	var B: Basis = (fr.call(to, pole) as Basis) * (fr.call(hd, Vector3.DOWN) as Basis).inverse()
	k.put("ab_globe", Transform3D(B.orthonormalized(), GLOBE))
	k.push(k.at(GLOBE))
	k.lathe("ab.post", PackedVector2Array([V(r + 0.012, -0.03), V(r + 0.13, -0.03), V(r + 0.14, -0.02), V(r + 0.14, 0.02), V(r + 0.13, 0.03), V(r + 0.012, 0.03), V(r + 0.012, -0.03)]), 56)
	k.lathe("m.brass", PackedVector2Array([V(r + 0.065, 0.030), V(r + 0.060, 0.034), V(r + 0.050, 0.034), V(r + 0.045, 0.030)]), 56)
	var ax: Vector3 = (B * Vector3.UP).normalized()
	k.tube("m.brass", PackedVector3Array([-ax * (r + 0.07), -ax * (r - 0.02)]), 0.016, 8, true)
	k.tube("m.brass", PackedVector3Array([ax * (r + 0.07), ax * (r - 0.02)]), 0.016, 8, true)
	for j in 4:
		var a := TAU * (j + 0.5) / 4.0
		var d := Vector3(cos(a), 0, sin(a))
		k.tube("ab.post", PackedVector3Array([d * (r + 0.09) + Vector3(0, -0.03, 0), d * (r + 0.05) + Vector3(0, -0.62, 0), d * (r + 0.12) + Vector3(0, -GLOBE.y, 0)]), PackedFloat32Array([0.030, 0.024, 0.032]), 9, true)
	for q: float in [0.0, PI * 0.5]:
		var d := Vector3(cos(q + PI * 0.25), 0, sin(q + PI * 0.25)) * (r + 0.07)
		k.tube("ab.post", PackedVector3Array([d + Vector3(0, -0.86, 0), -d + Vector3(0, -0.86, 0)]), 0.017, 7)
	k.pop()
	k.sol_cyl(Vector3(GLOBE.x, 0, GLOBE.z), r + 0.13, 1.6)


# ------------------------------------------------------------------ the loggia
static func _loggia(k: Kit, z: Variant) -> void:
	var z0 := N - NT
	var z1 := -21.72
	var y := 0.03
	k.flat("f.brick", R(-LX, z1, LX, z0), y)
	k.bx("m.hone", -LX, 0.0, z1, LX, y + 0.012, z1 + 0.40, 0.006, "b")
	k.sol_floor(R(-6.4, z1 - 0.3, 6.4, z0 + 0.7), y, 0.5)
	var c := Vector2(0, -19.0)
	var run := M.Flat.new(Vector2(LX, z0), Vector2(-LX, z0), c)
	var eye := {"s": LX - SC, "w": EYE.y * 2.0, "y": EYE.x - EYE.y, "h": EYE.y * 2.0, "head": "flat"}
	M.wall(k, "m.saff", run, 0.002, 0.0, 4.27, [eye, {"s": LX, "w": 1.6, "h": 2.6, "rise": 1.43}], {"solid": false, "revkey": "ab.lime", "sillkey": "m.hone"})
	_eye(k, "m.saff", "ab.lime", run, LX - SC, EYE.x, EYE.y, 0.002)
	_hoop(k, "m.hone", Vector3(SC, EYE.x, z0), PackedVector2Array([V(EYE.y - 0.004, -0.02), V(EYE.y - 0.004, 0.045), V(EYE.y + 0.03, 0.075), V(EYE.y + 0.10, 0.075), V(EYE.y + 0.13, 0.05), V(EYE.y + 0.13, 0.0)]), 72)
	for j in 9:
		var pts := PackedVector3Array()
		for e in 2:
			var t := deg_to_rad(-180.0 + 20.0 * (j + e))
			for r: float in [EYE.y, EYE.y + 0.13]:
				for d: float in [0.0, -0.075]:
					pts.append(Vector3(SC + cos(t) * r, EYE.x + sin(t) * r, z0 + d))
		k.sol_hull(pts)
	for e: float in [-1.0, 1.0]:
		M.wall(k, "m.saff", M.Flat.new(Vector2(e * LX, z0), Vector2(e * LX, z1), c), 0.03, 0.0, 4.27, [], {"solid": false})
		k.sol_box(minf(e * LX, e * 6.6), 0.0, z1, maxf(e * LX, e * 6.6), 4.2, z0)
	k.sol_box(1.2, 0.0, z0, 6.6, 4.2, z0 + 1.1)      # (to the west of that the study's own wall is behind it)
	k.flat("m.plank", R(-LX, z1, LX, z0), 4.27, false)
	for j in 21:
		var x := -5.6 + 0.56 * j
		k.bx("ab.beam", x - 0.06, 4.09, z1, x + 0.06, 4.27, z0, 0.01, "tns")
	k.bx("ab.beam", -LX, 3.94, z0 - 0.10, LX, 4.09, z0, 0.012, "sew")
	# what the house's outside has in this hole for whoever looks up from the valley, a wall and a pane: it is not there while one is up here
	var host: Node = z.host
	var nd: Node3D = z
	var st := {"it": null}
	var hide := func() -> void:
		if st["it"] == null and host.get("out") != null:
			st["it"] = (host.get("out") as Node).find_child("Loggia", false, false)
		if st["it"] != null and is_instance_valid(st["it"]):
			(st["it"] as Node3D).visible = not nd.is_visible_in_tree()
	z.tick(func(_dt: float) -> void:
		if st["it"] == null or (st["it"] as Node3D).visible:
			hide.call())
	nd.visibility_changed.connect(hide)
	# the rail is the house's; the board on it is not: it has been put there to lean on, and is worn where one leans to see past
	k.bx("ab.post", -LX + 0.01, 1.062, -21.70, LX - 0.01, 1.110, -21.43, 0.016)
	for q: Array in [[-3.9, 0.62], [3.75, 0.50], [0.0, 0.34]]:
		k.push(k.at(Vector3(q[0], 1.1126, -21.565)))
		k.flat("ab.polish", Kit.scaled(PackedVector2Array(_oval(float(q[1]), 0.115)), 1.0), 0.0)
		k.pop()
	k.sol_box(-6.2, 0.0, -21.74, 6.2, 1.11, -21.42)
	# who sits out here: whoever is left of the cone
	k.put(P.stool(k), k.at(Vector3(-4.75, y, -20.95), 0.2))
	k.sol_cyl(Vector3(-4.75, 0, -20.95), 0.17, 0.48)
	k.put(_ware(k, "bowl"), k.at(Vector3(-4.42, 1.110, -21.56)))
	k.put(P.jar(k, 0.34, 0.62, "m.pot", false), k.at(Vector3(4.9, y, -18.1)))
	k.lathe_at("m.turf", Vector2(4.9, -18.1), PackedVector2Array([V(0.235, y + 0.55), V(0.10, y + 0.575), V(0.0, y + 0.58)]), 18)
	k.put(Flora.apricot(k, 0), Transform3D(Basis(Vector3.UP, 0.7).scaled(Vector3(0.42, 0.42, 0.42)), Vector3(4.9, y + 0.50, -18.1)))
	k.sol_cyl(Vector3(4.9, 0, -18.1), 0.34, 1.6)
	z.lean(Vector3(-3.9, 1.1, -21.3), Vector3(-4.3, 1.78, -21.95), Vector3(-30.0, -12.0, -120.0), "Lean out", "Past the tiles", "To the left of it", "The river, the bridge at Chuzom, a cart that has stopped on it, and the road to the pass.\n\nEverything else is behind the roof of the Assembly.", {"reach": 2.0, "toward": Vector3(-3.9, 1.1, -21.56), "id": "west", "name": "The rail", "wide": 1.2})


static func _oval(a: float, b: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for j in 28:
		p.append(Vector2(cos(TAU * j / 28.0) * a, sin(TAU * j / 28.0) * b))
	return p


# ------------------------------------------------------------------ the bedchamber
static func _bed(k: Kit, m: RefCounted, z: Variant) -> void:
	# the floor, and on it where a bed stood that four people could not have lifted
	var bed := R(BX0, 1.28, -9.72, 4.72)
	k.flat("f.wood", R(BX0, BZ0, BX1, 1.28), 0.0)
	k.flat("f.wood", R(BX0, 4.72, BX1, BZ1), 0.0)
	k.flat("f.wood", R(-9.72, 1.28, BX1, 4.72), 0.0)
	k.flat("ab.boardd", bed, 0.0)
	for q: Array in [[-11.80, 1.48], [-11.80, 4.52], [-9.92, 1.48], [-9.92, 4.52]]:
		k.push(k.at(Vector3(q[0], 0.0025, q[1]), 0.06))
		k.flat("m.beamd", R(-0.075, -0.075, 0.075, 0.075), 0.0)
		k.pop()
	k.sol_floor(R(BX0 - 0.5, BZ0 - 0.7, BX1 + 0.6, BZ1 + 0.7), 0.0, 0.5)
	var mid := Vector2(POST.x, POST.z)
	var o := {"revkey": "ab.lime", "sillkey": "m.hone"}
	M.wall(k, "ab.ghost", M.Flat.new(Vector2(BX0, BZ0), Vector2(BX1, BZ0), mid), 0.7, 0.0, 4.9, [{"s": -6.0 - BX0, "w": 1.1, "h": 2.3, "rise": 1.02}], o)
	M.wall(k, "ab.ghost", M.Flat.new(Vector2(BX1, BZ0), Vector2(BX1, BZ1), mid), 0.6, 0.0, 4.9, [{"s": HZ - BZ0, "w": 1.0, "h": 2.2, "rise": 0.86}], o)
	M.wall(k, "ab.ghost", M.Flat.new(Vector2(BX1, BZ1), Vector2(BX0, BZ1), mid), 0.7, 0.0, 4.9, [{"s": BX1 + 6.0, "w": 0.95, "h": 2.1, "rise": 0.64}], o)
	M.wall(k, "ab.ghost", M.Flat.new(Vector2(BX0, BZ1), Vector2(BX0, BZ0), mid), 0.5, 0.0, 4.9, [], o)
	# the vault: it leaves the post at one's shoulder and is over one's head at the next step
	var az := PackedFloat32Array()
	var cs := [Vector2(BX1 - POST.x, BZ1 - POST.z), Vector2(BX0 - POST.x, BZ1 - POST.z), Vector2(BX0 - POST.x, BZ0 - POST.z), Vector2(BX1 - POST.x, BZ0 - POST.z)]
	for j in 4:
		var a0: float = (cs[j] as Vector2).angle()
		var a1: float = (cs[(j + 1) % 4] as Vector2).angle()
		if a1 < a0:
			a1 += TAU
		for q in 26:
			az.append(lerpf(a0, a1, q / 26.0))
	az.append(az[0])
	var reach := func(a: float) -> float:
		var d := Vector2(cos(a), sin(a))
		var tx: float = ((BX1 if d.x > 0.0 else BX0) - POST.x) / d.x if absf(d.x) > 1e-5 else 1e9
		var tz: float = ((BZ1 if d.y > 0.0 else BZ0) - POST.z) / d.y if absf(d.y) > 1e-5 else 1e9
		return minf(tx, tz)
	var rows: Array = []
	for r in 23:
		var t := r / 22.0
		var row := PackedVector3Array()
		for a: float in az:
			var rr: float = PR + ((reach.call(a) as float) - PR) * t * t
			row.append(Vector3(POST.x + cos(a) * rr, fan(rr), POST.z + sin(a) * rr))
		rows.append(row)
	k.sheet("ab.lime", rows, true, -1.0)
	# sixteen ribs, as thick as an arm where they begin
	for j in 16:
		var a := TAU * (j + 0.5) / 16.0
		var side := Vector3(-sin(a), 0, cos(a))
		var out := Vector3(cos(a), 0, sin(a))
		var far: float = reach.call(a)
		var bar: Array = []
		for r in 23:
			var t := r / 22.0
			var rr := PR + (far - PR) * t * t
			var y := fan(rr)
			var dy := 1.0 / maxf(0.02, 2.0 * FAN * (y - FOOT))      # (how steeply it goes up there)
			var n := (out * dy - Vector3.UP).normalized()
			var w := lerpf(0.034, 0.062, sqrt(t))
			var row := PackedVector3Array()
			for c in 7:
				var q := PI * c / 6.0
				row.append(Vector3(POST.x, y, POST.z) + out * rr + side * cos(q) * w + n * (sin(q) * w * 1.15 - 0.006))
			bar.append(row)
		k.sheet("ab.lime", bar, false, 1.0)
	# the post: older than the house it holds up. As high as a shoulder it has a shine
	var pf := PackedVector2Array([V(PR + 0.055, 0.0), V(PR + 0.055, 0.10), V(PR + 0.020, 0.15), V(PR, 0.22), V(PR - 0.012, 1.02)])
	k.push(k.at(POST))
	k.lathe("ab.post", pf, 16)
	k.lathe("ab.polish", PackedVector2Array([V(PR - 0.012, 1.02), V(PR - 0.020, 1.25), V(PR - 0.014, 1.46)]), 16)
	k.lathe("ab.post", PackedVector2Array([V(PR - 0.014, 1.46), V(PR + 0.012, 1.50), V(PR + 0.034, 1.53), V(PR + 0.034, 1.57), V(PR + 0.018, 1.60), V(PR + 0.004, 1.62)]), 16)
	k.pop()
	k.sol_cyl(POST, PR + 0.02, 2.2)
	_cot(k, z)
	_mended(k)
	# the blue room's leaf is glass on that side: when it is shut there is nothing else in there
	P.door(z, "abb.breath", Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-0.8, 0, HZ)), 1.0, 2.2, {"rise": 0.86, "one": true, "way": -1.0, "near": 1.3, "speed": 0.9, "draw": func(q: Kit, w: float, h: float) -> void: _blue_leaf(q, w, h)})
	P.door(z, "abb.house", Transform3D(Basis.IDENTITY, Vector3(-6.0, 0, 8.7)), 0.95, 2.1, {"one": true, "draw": func(q: Kit, w: float, h: float) -> void: _leaf(q, w, h, 0.64), "ring": 2, "name": "The attendant's door", "no": ["Not that way", "It is the kettle in there, and somebody asleep."]})


## a door's leaf of boards on one side and of blue on the other
static func _blue_leaf(q: Kit, w: float, h: float) -> void:
	var rise := 0.86
	var hd := func(x: float) -> float: return h - rise * pow(clampf((x - w * 0.5) / (w * 0.5), -1.0, 1.0), 2.0)
	var pl := PackedVector2Array([V(0.0, 0.004), V(w, 0.004)])
	for j in 17:
		var x := w * (1.0 - j / 16.0)
		pl.append(V(x, hd.call(x)))
	P.slab(q, "ab.post", pl, -0.030, 0.030)
	var n := 16
	for j in n:
		var a := w * j / n
		var b := w * (j + 1) / n
		var p := [Vector3(a, 0.004, -0.032), Vector3(b, 0.004, -0.032), Vector3(b, hd.call(b), -0.032), Vector3(a, hd.call(a), -0.032)]
		M.q4(q, "ab.blue", p, [Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD], [Vector2(a, 0.004), Vector2(b, 0.004), Vector2(b, hd.call(b)), Vector2(a, hd.call(a))])
	for e: float in [-1.0, 1.0]:
		q.ball("m.brass", Vector3(w - 0.09, 1.02, e * 0.055), 0.022, 10)


## a cot, a blanket, a peg, a lamp
static func _cot(k: Kit, z: Variant) -> void:
	var x0 := -7.86
	var x1 := -7.06
	var z0 := 2.62
	var z1 := 4.62
	for q: Array in [[x0 + 0.03, z0 + 0.03], [x1 - 0.03, z0 + 0.03], [x0 + 0.03, z1 - 0.03], [x1 - 0.03, z1 - 0.03]]:
		k.bx("ab.post", float(q[0]) - 0.026, 0.0, float(q[1]) - 0.026, float(q[0]) + 0.026, 0.40, float(q[1]) + 0.026, 0.006, "b")
	for x: float in [x0, x1 - 0.045]:
		k.bx("ab.post", x, 0.25, z0, x + 0.045, 0.34, z1, 0.008)
	for zz: float in [z0, z1 - 0.045]:
		k.bx("ab.post", x0 + 0.045, 0.25, zz, x1 - 0.045, 0.34, zz + 0.045, 0.008)
	for j in 14:
		var zz := lerpf(z0 + 0.12, z1 - 0.12, j / 13.0)
		k.tube("m.rope", PackedVector3Array([Vector3(x0 + 0.02, 0.325, zz), Vector3((x0 + x1) * 0.5, 0.310, zz), Vector3(x1 - 0.02, 0.325, zz)]), 0.009, 5)
	# straw in a sack, and somebody's shape in it
	var rows: Array = []
	for r in 21:
		var v := r / 20.0
		var row := PackedVector3Array()
		for c in 13:
			var u := -1.0 + c / 6.0
			var y := 0.435 - 0.045 * exp(-pow(u / 0.55, 2.0)) * (0.55 + 0.45 * sin(v * PI)) - 0.055 * pow(absf(u), 5.0) - 0.05 * pow(absf(2.0 * v - 1.0), 9.0)
			row.append(Vector3(lerpf(x0 + 0.02, x1 - 0.02, c / 12.0), y, lerpf(z0 + 0.03, z1 - 0.03, v)))
		rows.append(row)
	k.sheet("c.wool", rows, false, -1.0)
	k.bx("c.wool", x0 + 0.02, 0.325, z0 + 0.03, x1 - 0.02, 0.385, z1 - 0.03, 0.02, "t")
	k.ball("c.white", Vector3((x0 + x1) * 0.5, 0.445, z0 + 0.24), 0.175, 16, 0.32)
	# the blanket is folded in three at the foot, the way one is taught to on the first day
	for j in 3:
		k.bx("c.maro", x0 + 0.05, 0.405 + 0.034 * j, z1 - 0.56 + 0.012 * j, x1 - 0.05, 0.442 + 0.034 * j, z1 - 0.10 - 0.010 * j, 0.016)
	k.sol_box(x0, 0.0, z0, x1, 0.44, z1)
	# on the post: a peg with a robe, and the lamp
	k.push(Transform3D(Basis(Vector3.UP, P.face(65.0)), POST))
	k.tube("ab.post", PackedVector3Array([Vector3(0, 1.40, PR - 0.03), Vector3(0, 1.43, PR + 0.10)]), 0.013, 7, true)
	_robe(k, Vector3(0, 1.415, PR + 0.085))
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, P.face(ARM)), POST))
	k.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(0, 1.36, PR - 0.03), Vector3(0, 1.62, PR + 0.12), Vector3(0, 1.70, PR + 0.36), Vector3(0, 1.655, PR + 0.40)]), 0.08, 5), 0.0085, 7, true)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 1.62, PR - 0.03), Vector3(0, 1.60, PR + 0.105)]), 0.0065, 6, true)
	k.pop()
	_glass(k, arm_end(), 0.22)
	# the sandals: the left stands, the right lies on its side, and one sees through it
	for q: Array in [[-6.77, 0.0, 3.62, 0.15, false], [-6.94, 0.046, 3.70, 0.30, true]]:
		var b := Basis(Vector3.UP, float(q[3]))
		if q[4]:
			b = b * Basis(Vector3.BACK, 1.35)
		k.put(_sandal(k, q[4], 1.0 if q[4] else -1.0), Transform3D(b, Vector3(q[0], q[1], q[2])))
	# a stool at the head of it, with a bowl; and in the bowl
	k.put(P.stool(k), k.at(Vector3(-8.16, 0, 2.78), 0.3))
	k.sol_cyl(Vector3(-8.16, 0, 2.78), 0.17, 0.45)
	k.put(_ware(k, "bowl"), k.at(Vector3(-8.18, 0.452, 2.80)))
	k.push(Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.16), Vector3(-8.175, 0.468, 2.805)))
	k.bx("m.gilt", -0.019, 0.0, -0.019, 0.019, 0.010, 0.019, 0.003)
	k.pop()
	var host: Node = z.host
	z.use(Vector3(-7.46, 0.5, 3.5), "Lie down for a moment", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(-7.46, 0.62, 2.95), z.transform * Vector3(-7.20, 3.6, 4.4))):
			host.call("sound", "cloth", z.transform * Vector3(-7.46, 0.5, 3.5), 0.5)
			host.call("toast", "From here", "Sixteen ribs, and one does not get as far as counting them.", 6.0)
		return true, {"id": "lie", "name": "The cot", "sub": "Straw, and a blanket", "reach": 2.2, "toward": Vector3(-7.46, 0.45, 3.6)})


## a small glass lamp that hangs by a wire, `up` long: p is where its flame is
static func _glass(k: Kit, p: Vector3, up: float, r := 0.055) -> void:
	k.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (r / 0.055)), p))
	k.lathe("m.brassl", PackedVector2Array([V(0.0, -0.075), V(0.008, -0.072), V(0.014, -0.060), V(0.034, -0.050), V(0.042, -0.038), V(0.038, -0.034)]), 16)
	k.lathe("g.oil", PackedVector2Array([V(0.036, -0.036), V(0.055, 0.004), V(0.050, 0.050), V(0.030, 0.086)]), 18)
	k.lathe("m.brassl", PackedVector2Array([V(0.030, 0.085), V(0.036, 0.090), V(0.030, 0.100), V(0.012, 0.112), V(0.005, 0.130)]), 14)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.041, -0.036, sin(a) * 0.041), Vector3(cos(a) * 0.060, 0.006, sin(a) * 0.060), Vector3(cos(a) * 0.033, 0.092, sin(a) * 0.033)]), 0.0024, 5)
	k.pop()
	k.tube("m.brassl", PackedVector3Array([p + Vector3(0, 0.125 * r / 0.055, 0), p + Vector3(0, up, 0)]), 0.0026, 5)


## a robe on a peg: from one point, in folds that open as they go down
static func _robe(k: Kit, p: Vector3) -> void:
	for lay: Array in [["c.maro", 1.02, 0.17, 0.0, 1.7], ["c.saff", 0.62, 0.12, 0.030, 4.1]]:
		var rows: Array = []
		for r in 12:
			var t := r / 11.0
			var row := PackedVector3Array()
			for c in 23:
				var u := -1.0 + c / 11.0
				var w := lerpf(0.030, float(lay[2]), pow(t, 0.55))
				var f := sin(u * 9.0 + float(lay[4])) * 0.6 + sin(u * 16.0 + t * 1.3 + float(lay[4])) * 0.4
				row.append(p + Vector3(u * w + 0.01 * sin(t * 4.0), 0.03 - float(lay[1]) * t * (1.0 - 0.09 * u * u * t), float(lay[3]) + (0.016 + 0.038 * t) * f * smoothstep(0.0, 0.2, t) + 0.030 * (1.0 - u * u) - 0.050 * t))
			rows.append(row)
		k.sheet(lay[0], rows, false, -1.0, true)


## a sandal (part), its heel at the origin, its toe along +z; worn: there is a hole in the sole, under the ball of the foot
static func _sandal(k: Kit, worn: bool, foot := 1.0, upto := 1.0) -> String:
	var nm := "ab_sandal%d%d%d" % [int(worn), int(foot > 0.0), roundi(upto * 10.0)]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 22.0)
	var line := func(t: float) -> float: return 0.030 + 0.020 * sin(clampf(t * 1.12, 0.0, 1.0) * PI) + 0.014 * smoothstep(0.35, 0.75, t) - 0.050 * smoothstep(0.90, 1.0, t)
	var lean := func(t: float) -> float: return foot * (0.026 * smoothstep(0.45, 1.0, t) - 0.006 * sin(clampf(t * 1.4, 0.0, 1.0) * PI))      # (towards the great toe)
	var n := roundi(26 * upto)
	for j in n:
		var a := j / 26.0
		var b := (j + 1) / 26.0
		var wa := maxf(0.006, line.call(a))
		var wb := maxf(0.006, line.call(b))
		var ca: float = lean.call(a)
		var cb: float = lean.call(b)
		var ha := 0.0
		var hb := 0.0
		if worn:
			ha = 0.021 * sqrt(maxf(0.0, 1.0 - pow((a - 0.70) / 0.105, 2.0)))
			hb = 0.021 * sqrt(maxf(0.0, 1.0 - pow((b - 0.70) / 0.105, 2.0)))
		for e: float in [-1.0, 1.0]:
			for y: Array in [[0.014, Vector3.UP], [0.0, Vector3.DOWN]]:
				p.face("m.reed", PackedVector3Array([Vector3(ca + e * ha, y[0], a * 0.265), Vector3(ca + e * wa, y[0], a * 0.265), Vector3(cb + e * wb, y[0], b * 0.265), Vector3(cb + e * hb, y[0], b * 0.265)]), y[1])
			p.face("m.rope", PackedVector3Array([Vector3(ca + e * wa, 0.0, a * 0.265), Vector3(cb + e * wb, 0.0, b * 0.265), Vector3(cb + e * wb, 0.014, b * 0.265), Vector3(ca + e * wa, 0.014, a * 0.265)]), Vector3(e, 0, 0))
			if ha + hb > 0.0:
				p.face("m.rope", PackedVector3Array([Vector3(ca + e * ha, 0.0, a * 0.265), Vector3(cb + e * hb, 0.0, b * 0.265), Vector3(cb + e * hb, 0.014, b * 0.265), Vector3(ca + e * ha, 0.014, a * 0.265)]), Vector3(-e, 0, 0))
	if upto < 1.0:      # (the reeds that are still to be plaited in)
		for j in 13:
			var u := -1.0 + j / 6.0
			var z0 := upto * 0.265
			var l := 0.15 + 0.05 * sin(j * 2.7)
			p.tube("m.reed", PackedVector3Array([Vector3(u * 0.044, 0.007, z0 - 0.01), Vector3(u * 0.062 + 0.01 * sin(j * 1.9), 0.018 + 0.008 * sin(j * 3.1), z0 + l * 0.5), Vector3(u * 0.115 + 0.02 * sin(j * 2.3), 0.006, z0 + l)]), 0.0022, 4)
		return nm
	var toe := foot * 0.017
	for e: float in [-1.0, 1.0]:
		p.tube("m.rope", Kit.bend(PackedVector3Array([Vector3(e * 0.048, 0.010, 0.110), Vector3(e * 0.036, 0.055, 0.150), Vector3(toe * 0.8, 0.058, 0.185), Vector3(toe, 0.012, 0.222)]), 0.02, 3), 0.0055, 6)
	return nm


## one board, from the study's door to the bed: it has split eleven times, and been held together eleven times, by eleven people, each with the wood they had
static func _mended(k: Kit) -> void:
	k.push(k.at(Vector3(-5.05, 0.0, -0.35), 0.0))
	var L := 3.3
	var crack := PackedVector2Array()
	for j in 23:
		crack.append(Vector2(0.010 * sin(j * 1.9) + 0.006 * sin(j * 4.3), L * j / 22.0))
	for j in 22:
		var a := crack[j]
		var b := crack[j + 1]
		var w := 0.0028 * (0.5 + 0.5 * sin(j * 2.2 + 1.0)) + 0.0014
		k.face("m.beamd", PackedVector3Array([Vector3(a.x - w, 0.0022, a.y), Vector3(a.x + w, 0.0022, a.y), Vector3(b.x + w, 0.0022, b.y), Vector3(b.x - w, 0.0022, b.y)]), Vector3.UP)
	var wood := ["m.pale", "m.maho", "ab.polish", "m.beam", "m.pale", "m.brass", "m.maho", "ab.post", "m.pale", "m.lack", "m.maho"]
	for j in 11:
		var zz := 0.16 + (L - 0.34) * j / 10.0 + 0.03 * sin(j * 5.0)
		var x := 0.010 * sin(zz / L * 22.0 * 1.9) + 0.004
		var a := 0.050 + 0.012 * sin(j * 3.7)
		var b := 0.026 + 0.006 * sin(j * 2.1)
		k.push(k.at(Vector3(x, 0.0032, zz), 0.10 * sin(j * 7.0)))
		k.flat(wood[j], PackedVector2Array([Vector2(-a, -b), Vector2(0.0, -b * 0.36), Vector2(a, -b), Vector2(a, b), Vector2(0.0, b * 0.36), Vector2(-a, b)]), 0.0)
		k.pop()
	k.pop()


# ------------------------------------------------------------------ one breath
static func _blue(k: Kit, z: Variant) -> void:
	var nx := 64
	var secs: Array = []
	var xs := PackedFloat32Array()
	for i in nx + 1:
		var t := i / float(nx)
		var x := lerpf(HX0, HX1, t)      # (closer together where it closes)
		x = lerpf(x, HX1 - (HX1 - HX0) * pow(1.0 - t, 1.25), 0.5)
		xs.append(x)
		secs.append((section(x) as Array)[0])
	var np := (secs[0] as PackedVector2Array).size()
	# how far along, and how far up from the foot, in metres: the pieces are laid by that
	var U: Array = []
	var W: Array = []
	for i in nx + 1:
		var s: PackedVector2Array = secs[i]
		var w := PackedFloat32Array()
		w.resize(np)
		for j in range(9, np):
			w[j] = w[j - 1] + s[j].distance_to(s[j - 1])
		for j in range(7, -1, -1):
			w[j] = w[j + 1] - s[j].distance_to(s[j + 1])
		W.append(w)
		var u := PackedFloat32Array()
		u.resize(np)
		if i > 0:
			for j in np:
				var d := s[j] - (secs[i - 1] as PackedVector2Array)[j]
				u[j] = (U[i - 1] as PackedFloat32Array)[j] + Vector3(xs[i] - xs[i - 1], d.x, d.y).length()
		U.append(u)
	for e: float in [-1.0, 1.0]:
		var pt := func(i: int, j: int) -> Vector3:
			var s: Vector2 = (secs[i] as PackedVector2Array)[j]
			return Vector3(xs[i], s.y, HZ + e * s.x)
		var nn: Array = []
		for i in nx + 1:
			var r := PackedVector3Array()
			for j in np:
				var dx: Vector3 = (pt.call(mini(i + 1, nx), j) as Vector3) - (pt.call(maxi(i - 1, 0), j) as Vector3)
				var dy: Vector3 = (pt.call(i, mini(j + 1, np - 1)) as Vector3) - (pt.call(i, maxi(j - 1, 0)) as Vector3)
				var n := dx.cross(dy).normalized() * -e
				if j == 0:
					n = Vector3.UP
				elif j == np - 1:
					n = Vector3(n.x, n.y, 0.0).normalized() if absf(n.y) > 0.01 else Vector3.DOWN
				if j < 8:
					n = Vector3.UP
				elif n.y > 0.0 and j > 18:
					n = -n
				r.append(n)
			nn.append(r)
		for i in nx:
			for j in np - 1:
				M.q4(k, "ab.blue", [pt.call(i, j), pt.call(i + 1, j), pt.call(i + 1, j + 1), pt.call(i, j + 1)], [nn[i][j], nn[i + 1][j], nn[i + 1][j + 1], nn[i][j + 1]],
					[Vector2(U[i][j], W[i][j] + e * 40.0), Vector2(U[i + 1][j], W[i + 1][j] + e * 40.0), Vector2(U[i + 1][j + 1], W[i + 1][j + 1] + e * 40.0), Vector2(U[i][j + 1], W[i][j + 1] + e * 40.0)])
		for i in 18:      # (what stops one: a hand's breadth up the cove, and from there the glass itself, as it leans in)
			var at := func(x: float, y: float) -> float: return maxf(0.03, beam_of(x) - 0.34 * minf(0.85, beam_of(x) * 0.55) if y == 0.0 else beam_of(x) * sqrt(maxf(0.0, 1.0 - y / keel(x))))
			var a := lerpf(HX0, HX1, i / 18.0)
			var b := lerpf(HX0, HX1, (i + 1) / 18.0)
			for y: Array in [[0.0, 0.8], [0.8, 1.4], [1.4, 2.0]]:
				var pts := PackedVector3Array()
				for x: float in [a, b]:
					var o: float = maxf(at.call(x, y[0]), at.call(x, y[1])) + 0.30
					for h: float in y:
						pts.append(Vector3(x, h, HZ + e * float(at.call(x, h))))
						pts.append(Vector3(x, h, HZ + e * o))
				k.sol_hull(pts)
	k.sol_floor(R(HX0 - 0.7, HZ - 5.0, HX1, HZ + 5.0), 0.0, 0.5)
	# its near end, round the door, and the door's reveal: the same glass
	var a := beam_of(HX0)
	var h := keel(HX0)
	M.tympanum(k, "ab.blue", Vector2(HX0, HZ), Vector2(0, 1), Vector2(6.0, HZ), 2.0 * a, 0.0, h, 0.0, [{"s": a, "w": 1.0, "h": 2.2, "rise": 0.86}], {"t": 0.6, "revkey": "ab.blue", "sillkey": "m.hone"})
	# its keel, and its stem: the line both halves were set out from
	var keelson := PackedVector3Array()
	for i in 49:
		var x := lerpf(HX0 + 0.004, HX1 - 0.02, i / 48.0)
		keelson.append(Vector3(x, keel(x) - 0.004, HZ))
	keelson.append(Vector3(HX1 - 0.02, 0.0, HZ))
	k.tube("m.brz2", keelson, 0.021, 8)
	# the lamp: one flame in a glass, on a thread
	k.tube("m.brassl", PackedVector3Array([Vector3(GLIM.x, keel(GLIM.x) + 0.02, GLIM.z), GLIM + Vector3(0, 0.25, 0)]), 0.0035, 5)
	k.push(k.at(GLIM))
	k.lathe("m.brassl", PackedVector2Array([V(0.0, -0.150), V(0.010, -0.146), V(0.016, -0.128), V(0.020, -0.112), V(0.052, -0.096), V(0.062, -0.078), V(0.055, -0.072)]), 20)
	k.lathe("g.breath", PackedVector2Array([V(0.050, -0.074), V(0.078, -0.020), V(0.074, 0.045), V(0.044, 0.112)]), 24)
	k.lathe("m.brassl", PackedVector2Array([V(0.044, 0.110), V(0.052, 0.116), V(0.046, 0.130), V(0.014, 0.156), V(0.006, 0.180), V(0.004, 0.250)]), 18)
	for j in 4:
		var q := Vector3(cos(TAU * (j + 0.5) / 4.0), 0.0, sin(TAU * (j + 0.5) / 4.0))
		k.tube("m.brassl", PackedVector3Array([q * 0.060 + Vector3(0, -0.076, 0), q * 0.086 + Vector3(0, -0.015, 0), q * 0.050 + Vector3(0, 0.118, 0)]), 0.0028, 5)
	k.pop()
	k.sol_cyl(Vector3(GLIM.x, 0.0, GLIM.z), 0.10, 1.9)


# ------------------------------------------------------------------ the attendant's
static func _attendant(k: Kit, m: RefCounted, z: Variant) -> void:
	k.flat("f.honey", R(-12.0, PZ0, 12.0, PZ1), 0.0)
	k.sol_floor(R(-12.8, PZ0 - 0.7, 12.5, PZ1 + 0.8), 0.0, 0.5)
	var bays := [[PX[0], PX[1], 1.35, 2.10], [PX[2], PX[3], 0.0, 0.0], [PX[4], PX[5], 1.20, 1.95]]
	for i in 3:
		var b: Array = bays[i]
		var x0: float = b[0]
		var x1: float = b[1]
		var c := (x0 + x1) * 0.5
		var w := x1 - x0
		var mid := Vector2(c, 12.7)
		var win := {"s": 0.0, "w": 1.5, "y": 0.98, "h": 1.62, "rise": 0.95, "shut": true, "fill": "p.day", "fill_d": 0.46, "net": "x.quarry", "net_d": 0.42, "frame": ["ab.beam", 0.07, 0.10, 0.30]}
		if i == 1:
			# the middle one is where they sit: boards on beams, and low
			for q: float in [PZ0, PZ1]:
				var run := M.Flat.new(Vector2(x0, q), Vector2(x1, q), mid)
				var ops: Array = []
				if q == PZ1:
					for x: float in [-1.9, 1.3]:
						var o := win.duplicate()
						o["s"] = x - x0
						o["w"] = 1.25
						o["h"] = 1.42
						ops.append(o)
				M.wall(k, "ab.brick", run, 0.6, 0.0, 2.92, ops, {"revkey": "ab.lime", "sillkey": "m.hone"})
			k.flat("m.plank", R(x0, PZ0, x1, PZ1), 2.92, false)
			for j in 5:
				var bz := lerpf(PZ0 + 0.7, PZ1 - 0.7, j / 4.0)
				k.bx("ab.beam", x0, 2.66, bz - 0.10, x1, 2.92, bz + 0.10, 0.014, "tew")
		else:
			var y0: float = b[2]
			var h: float = b[3]
			_groin(k, "ab.brick", x0, PZ0, x1, PZ1, y0, h)
			for q: float in [PZ0, PZ1]:
				var ops: Array = []
				if q == PZ1:
					var o := win.duplicate()
					o["s"] = w * 0.5
					o["w"] = 1.8 if i == 0 else 1.5
					ops = [o]
				elif i == 0:
					ops = [{"s": -6.0 - x0, "w": 0.95, "h": 2.1, "rise": 0.64}]
				M.tympanum(k, "ab.brick", Vector2(c, q), Vector2(1, 0), mid, w, y0, h, 0.0, ops, {"t": 0.7, "revkey": "ab.lime", "sillkey": "m.hone"})
			var out: float = PX[0] if i == 0 else PX[5]
			M.tympanum(k, "ab.brick", Vector2(out, 12.7), Vector2(0, 1), mid, PZ1 - PZ0, y0, h, 0.0, [{"s": 10.6 - PZ0, "w": 0.95, "h": 2.1, "rise": 0.64}] if i == 0 else [], {"t": 0.8, "revkey": "ab.lime", "sillkey": "m.hone"})
			var inn: Array = [PX[1], PX[2], 3.2, 12.9] if i == 0 else [PX[4], PX[3], 2.6, 12.3]
			M.tympanum(k, "ab.brick", Vector2(inn[0], 12.7), Vector2(0, 1), mid, PZ1 - PZ0, y0, h, 0.0, [{"s": float(inn[3]) - PZ0, "w": inn[2], "h": 2.50, "rise": 1.42, "nosill": true}], {"t": 0.25, "revkey": "ab.brick"})
			_haunch(k, Vector3((float(inn[0]) + float(inn[1])) * 0.5, 0.0, inn[3]), Vector3(0, 0, 1), Vector3(0.25, 0, 0), inn[2], 2.50, 1.42)
			M.wall(k, "ab.brick", M.Flat.new(Vector2(inn[1], PZ0), Vector2(inn[1], PZ1), Vector2(-0.3, 12.7)), 0.25, 0.0, 2.92, [{"s": float(inn[3]) - PZ0, "w": inn[2], "h": 2.50, "rise": 1.42, "nosill": true}], {"revkey": "ab.brick"})
	_kettle(k, z)
	_keys(k, z)
	_plait(k, z)
	_sent(k)
	_crates(k, z)


## the west bay: a range of tiles, a kettle that is never cold, and the Abbot's tray, which has one bowl on it
static func _kettle(k: Kit, z: Variant) -> void:
	var f := Transform3D(Basis(Vector3.UP, 0.0), Vector3(-9.35, 0, PZ0))
	k.push(f)
	k.bx("ab.lime", -1.05, 0.0, 0.0, 1.05, 0.80, 0.78, 0.02, "nb")
	k.bx("m.hone", -1.10, 0.80, 0.0, 1.10, 0.87, 0.83, 0.012, "n")
	for x: float in [-0.52, 0.52]:
		k.push(k.at(Vector3(x, 0.0, 0.0)))
		k.bx("m.iron", -0.20, 0.30, 0.775, 0.20, 0.60, 0.80, 0.006, "n")
		k.bx("g.valve", -0.13, 0.325, 0.800, 0.13, 0.345, 0.802, 0.0, "n")
		k.ball("m.brass", Vector3(0.12, 0.46, 0.815), 0.018, 8)
		k.lathe_at("m.iron", Vector2(0.0, 0.42), PackedVector2Array([V(0.23, 0.870), V(0.23, 0.884), V(0.21, 0.892), V(0.0, 0.892)]), 22)
		k.pop()
	# a hood of lime over it, as wide below as the range is
	var a := PackedVector2Array([V(-1.12, 0.0), V(1.12, 0.0), V(1.12, 0.86), V(-1.12, 0.86)])
	var b := PackedVector2Array([V(-0.42, 0.0), V(0.42, 0.0), V(0.42, 0.40), V(-0.42, 0.40)])
	k.taper("ab.lime", a, 1.88, b, 3.10, {"bot": false, "top": false})
	k.bx("ab.beam", -1.16, 1.78, 0.0, 1.16, 1.88, 0.90, 0.012, "n")
	k.pop()
	k.sol_box(-10.45, 0.0, PZ0, -8.25, 0.87, PZ0 + 0.82)
	k.put(_pot(k), k.at(Vector3(-8.83, 0.892, PZ0 + 0.42), 0.6))
	k.put(P.jar(k, 0.13, 0.24, "m.pot", true), k.at(Vector3(-10.25, 0.87, PZ0 + 0.22)))
	k.put(P.jar(k, 0.10, 0.18, "m.pot", true), k.at(Vector3(-10.00, 0.87, PZ0 + 0.18)))
	# shelves between the range and the door: bowls, tea in bricks, a jar of meal under them
	k.push(k.at(Vector3(-7.35, 0, PZ0)))
	for y: float in [1.02, 1.42, 1.80]:
		k.bx("ab.beam", -0.52, y, 0.0, 0.52, y + 0.035, 0.26, 0.006, "n")
	for x: float in [-0.50, 0.46]:
		k.bx("ab.beam", x, 0.86, 0.0, x + 0.04, 2.02, 0.24, 0.006, "n")
	for j in 8:
		k.put(_ware(k, "tea"), k.at(Vector3(-0.36 + 0.24 * (j % 4), 1.055 + 0.058 * (j / 4), 0.13), 0.04 * sin(j * 5.0)))
	for j in 9:
		k.put(_ware(k, "bowl"), k.at(Vector3(-0.38 + 0.19 * (j % 5), 1.455 + 0.034 * (j / 5), 0.13), j * 1.1))
	k.put(P.jar(k, 0.11, 0.22, "m.pot", true), k.at(Vector3(-0.30, 1.835, 0.13)))
	k.put(P.jar(k, 0.09, 0.17, "m.brz2", true), k.at(Vector3(0.02, 1.835, 0.13)))
	k.put(_ware(k, "butter"), k.at(Vector3(0.30, 1.835, 0.13)))
	k.put(P.jar(k, 0.21, 0.52), k.at(Vector3(-0.12, 0.0, 0.30)))
	k.pop()
	k.sol_cyl(Vector3(-7.47, 0, PZ0 + 0.30), 0.21, 0.55)
	# their own table, under the window
	k.put(P.table(k, 2.1, 0.82, {"key": "ab.post"}), k.at(Vector3(-8.25, 0, 14.15)))
	k.sol_box(-9.30, 0.0, 13.74, -7.20, 0.76, 14.56)
	for q: Array in [[-8.85, 14.92, 0.2], [-7.70, 14.95, 1.1], [-8.20, 13.35, 0.5]]:
		k.put(P.stool(k), k.at(Vector3(q[0], 0, q[1]), q[2]))
		k.sol_cyl(Vector3(q[0], 0, q[1]), 0.17, 0.45)
	k.push(k.at(Vector3(-8.75, 0.76, 14.12), 0.12))      # (the tray)
	k.bx("m.lacr", -0.21, 0.0, -0.15, 0.21, 0.012, 0.15, 0.004)
	for q: Array in [[-0.21, -0.15, 0.21, -0.138], [-0.21, 0.138, 0.21, 0.15], [-0.21, -0.138, -0.198, 0.138], [0.198, -0.138, 0.21, 0.138]]:
		k.bx("m.lacr", q[0], 0.012, q[1], q[2], 0.036, q[3], 0.003, "b")
	k.put(_ware(k, "bowl"), k.at(Vector3(-0.06, 0.012, 0.0)))
	k.bx("c.white", 0.07, 0.012, -0.10, 0.18, 0.022, 0.10, 0.004)
	k.pop()
	k.put(_ware(k, "bun"), k.at(Vector3(-7.95, 0.76, 14.05)))
	k.put(_ware(k, "bun"), k.at(Vector3(-7.80, 0.76, 14.16), 1.0))
	k.put(P.basket(k, 0.26, 0.36), k.at(Vector3(-10.75, 0, PZ0 + 0.42)))
	for j in 7:
		k.push(Transform3D(Basis(Vector3.UP, 0.5 + 0.35 * sin(j * 4.0)) * Basis(Vector3.RIGHT, 0.10 * sin(j * 3.0)), Vector3(-10.75 + 0.04 * sin(j * 2.0), 0.20 + 0.028 * j, PZ0 + 0.42)))
		k.tube("m.bark", PackedVector3Array([Vector3(-0.21, 0, 0.05 * sin(j * 2.7)), Vector3(0.21, 0, 0.05 * sin(j * 2.7))]), 0.022, 7, true)
		k.pop()
	k.sol_cyl(Vector3(-10.75, 0, PZ0 + 0.42), 0.26, 0.4)
	k.sol_box(-12.0, 0.95, 12.55, -11.60, 1.60, 14.85)
	# cloths on a line before the warmth, and a broom
	k.tube("m.rope", PackedVector3Array([Vector3(-11.96, 1.52, 12.4), Vector3(-11.55, 1.44, 13.7), Vector3(-11.96, 1.52, 15.0)]), 0.006, 5)
	var ends := [Vector3(-11.96, 1.52, 12.4), Vector3(-11.55, 1.44, 13.7), Vector3(-11.96, 1.52, 15.0)]
	for q: Array in [[0, 0.22, 0.50, 0.40, 0.31, "c.white"], [0, 0.62, 0.95, 0.52, 0.44, "c.maro"], [1, 0.12, 0.42, 0.36, 0.40, "c.white"], [1, 0.55, 0.70, 0.22, 0.17, "c.wool"]]:
		var from: Vector3 = ends[int(q[0])]
		var to: Vector3 = ends[int(q[0]) + 1]
		_over(k, q[5], from.lerp(to, q[1]), from.lerp(to, q[2]), q[3], q[4])
	k.put(_ware(k, "broom"), Transform3D(Basis(Vector3.UP, 1.2) * Basis(Vector3.RIGHT, -0.13), Vector3(-11.72, 0.02, 11.75)))


## a cloth hung over a line from a to b: so far down on this side of it, and on that
static func _over(k: Kit, key: String, a: Vector3, b: Vector3, front: float, back: float) -> void:
	var n := (b - a).cross(Vector3.UP).normalized()
	var rows: Array = []
	for r in 11:
		var row := PackedVector3Array()
		for c in 9:
			var u := c / 8.0
			var y := 0.0
			var off := 0.0
			if r < 5:
				var t := 1.0 - r / 5.0
				y = -front * t * (1.0 + 0.02 * sin(u * 5.0))
				off = 0.012 + 0.010 * t * sin(u * 11.0 + front * 9.0)
			elif r > 5:
				var t := (r - 5) / 5.0
				y = -back * t
				off = -0.012 - 0.008 * t * sin(u * 9.0 + 1.0)
			else:
				y = 0.009
			row.append(a.lerp(b, u) + n * off + Vector3(0, y, 0))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)


## a kettle (part): bronze, black below, its spout to +x
static func _pot(k: Kit) -> String:
	if k.has_part("ab_kettle"):
		return "ab_kettle"
	var p := k.part("ab_kettle", 34.0)
	p.lathe("m.brz2", PackedVector2Array([V(0.0, 0.0), V(0.115, 0.0), V(0.150, 0.025), V(0.165, 0.080), V(0.150, 0.140), V(0.105, 0.180), V(0.062, 0.195), V(0.060, 0.205), V(0.030, 0.222), V(0.014, 0.230), V(0.018, 0.246), V(0.0, 0.256)]), 26)
	p.tube("m.brz2", Kit.bend(PackedVector3Array([Vector3(0.13, 0.09, 0), Vector3(0.205, 0.10, 0), Vector3(0.235, 0.19, 0), Vector3(0.275, 0.205, 0)]), 0.04, 4), PackedFloat32Array([0.030, 0.028, 0.026, 0.024, 0.022, 0.020, 0.018, 0.016, 0.015, 0.014, 0.013, 0.013]), 9)
	p.tube("m.iron", Kit.bend(PackedVector3Array([Vector3(-0.115, 0.17, 0), Vector3(-0.09, 0.32, 0), Vector3(0.09, 0.32, 0), Vector3(0.115, 0.17, 0)]), 0.06, 4), 0.0085, 7)
	return "ab_kettle"


## FORTY KEYS, each for a door of this house. None of them has been turned
static func _keys(k: Kit, z: Variant) -> void:
	var f := Transform3D(Basis.IDENTITY, Vector3(-0.30, 0, PZ0))
	k.push(f)
	k.bx("m.pale", -1.62, 0.92, 0.0, 1.62, 2.28, 0.045, 0.012, "n")
	k.bx("ab.beam", -1.70, 2.28, 0.0, 1.70, 2.35, 0.10, 0.010, "n")
	for j in 40:
		var x := -1.40 + 0.40 * (j % 8)
		var y := 2.14 - 0.255 * (j / 8)
		k.tube("m.brass", PackedVector3Array([Vector3(x, y, 0.045), Vector3(x, y - 0.004, 0.078), Vector3(x, y + 0.014, 0.090)]), 0.0045, 5, true)
		k.put(_key(k, absi(hash([j, "key"])) % 5), Transform3D(Basis(Vector3.BACK, 0.05 * sin(j * 5.3)), Vector3(x, y + 0.004, 0.072)))
	k.pop()
	# the tall desk, with the week in a book
	k.push(k.at(Vector3(1.75, 0, 12.0), P.face(300.0)))
	for sx: float in [-0.36, 0.36]:
		for sz: float in [-0.22, 0.22]:
			k.tube("ab.post", PackedVector3Array([Vector3(sx * 1.08, 0, sz * 1.12), Vector3(sx, 0.96, sz)]), PackedFloat32Array([0.024, 0.019]), 7, true)
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.21), Vector3(0, 1.03, 0)))
	k.bx("ab.post", -0.44, -0.035, -0.29, 0.44, 0.0, 0.29, 0.008)
	k.bx("ab.post", -0.44, 0.0, 0.265, 0.44, 0.022, 0.29, 0.005)
	k.put(P.open_book(k), k.at(Vector3(0.0, 0.0, 0.0)))
	k.pop()
	k.bx("ab.post", -0.37, 0.30, -0.235, 0.37, 0.325, 0.235, 0.005)
	k.put(_pile(k, 5), k.at(Vector3(0.0, 0.325, 0.0), 0.2))
	k.pop()
	k.sol_cyl(Vector3(1.75, 0, 12.0), 0.40, 1.05)


## a key (part), hung by its ring from the origin, five sorts
static func _key(k: Kit, n: int) -> String:
	var nm := "ab_key%d" % n
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 18.0)
	var l: float = [0.150, 0.175, 0.125, 0.160, 0.138][n]
	var r: float = [0.024, 0.028, 0.021, 0.026, 0.022][n]
	var ring := PackedVector3Array()
	for j in 15:
		ring.append(Vector3(sin(TAU * j / 14.0) * r, -r + cos(TAU * j / 14.0) * r, 0.0))
	p.tube("ab.dusty", ring, 0.0042, 6)
	p.tube("ab.dusty", PackedVector3Array([Vector3(0, -r * 2.0, 0), Vector3(0, -l, 0)]), 0.0050, 7, true)
	p.lathe_at("ab.dusty", Vector2.ZERO, PackedVector2Array([V(0.005, -r * 2.0 - 0.016), V(0.009, -r * 2.0 - 0.010), V(0.005, -r * 2.0 - 0.004)]), 8)
	for j in ([2, 3, 1, 2, 3][n] as int):
		var y := -l + 0.006 + 0.014 * j
		p.bx("ab.dusty", 0.003, y, -0.0025, [0.026, 0.020, 0.030, 0.024, 0.018][n] - 0.004 * (j % 2), y + 0.009, 0.0025)
	return nm


## where the two of them sit in the evening: a low table, and on it the sandal that will be wanted next. The Abbot wears out the right one. The left ones hang on a string
static func _plait(k: Kit, z: Variant) -> void:
	var c := Vector3(-1.65, 0.0, 12.75)
	k.push(k.at(c, 0.06))
	k.bx("c.maro", -1.20, 0.0, -0.95, 1.20, 0.0105, 0.95, 0.004, "b")
	k.flat("c.rug", R(-1.17, -0.92, 1.17, 0.92), 0.0135)
	k.pop()
	k.put(P.low_table(k, 1.15, 0.62, 0.34, "ab.post"), k.at(c + Vector3(0, 0.0135, 0), 0.06))
	k.sol_box(c.x - 0.56, 0.0, c.z - 0.34, c.x + 0.56, 0.35, c.z + 0.34)
	for q: Array in [[-0.14, -0.66, 0.10, "c.maro"], [0.98, 0.06, 1.44, "ab.seat"], [-0.30, 0.68, -0.16, "c.maro"]]:
		k.put(P.cushion(k, q[3]), k.at(c + Vector3(q[0], 0.013, q[1]), q[2]))
	k.push(k.at(c + Vector3(0, 0.3535, 0), 0.06))
	k.put(_sandal(k, false, 1.0, 0.54), k.at(Vector3(-0.10, 0.0, -0.20), 0.35))
	k.put(_ware(k, "bowl"), k.at(Vector3(0.42, 0.0, 0.04)))
	k.put(_ware(k, "bowl"), k.at(Vector3(-0.40, 0.0, 0.17), 1.0))
	k.put(_ware(k, "beads"), k.at(Vector3(-0.42, 0.0, -0.14), 0.7))
	for j in 4:      # a coil of the cord it is sewn with
		var co := PackedVector3Array()
		for i in 17:
			var a := TAU * i / 16.0
			co.append(Vector3(0.17 + cos(a) * (0.052 - 0.007 * (j % 2)), 0.005 + 0.009 * j, 0.14 + sin(a) * (0.052 - 0.007 * (j % 2))))
		k.tube("m.rope", co, 0.0048, 5)
	k.push(k.at(Vector3(0.20, 0.0, -0.16), 1.1))      # an awl
	k.lathe_z("ab.post", Vector3(0, 0.012, 0.0), 0.012, 0.055, 10)
	k.tube("m.iron", PackedVector3Array([Vector3(0, 0.012, 0.0), Vector3(0, 0.008, -0.085)]), PackedFloat32Array([0.0036, 0.0008]), 6, true)
	k.pop()
	k.pop()
	# reeds, standing in water so that they stay soft
	var jar := c + Vector3(0.93, 0.0, -0.72)
	k.put(P.jar(k, 0.15, 0.40, "m.pot", false), k.at(jar))
	k.sol_cyl(jar, 0.16, 0.55)
	for j in 26:
		var a := j * 2.39996
		var r := 0.080 * sqrt((j + 0.5) / 26.0)
		var o := Vector3(cos(a), 0, sin(a))
		var h := 0.86 + 0.16 * sin(j * 3.3)
		k.tube("m.reed", PackedVector3Array([jar + o * r * 0.7 + Vector3(0, 0.10, 0), jar + o * r + Vector3(0, 0.40, 0), jar + o * (r * 1.9 + 0.03) + Vector3(0.02 * sin(j * 1.7), h, 0.02 * cos(j * 2.9))]), PackedFloat32Array([0.0036, 0.0034, 0.0022]), 5, true)
	# the string
	var top := Vector3(PX[2], 2.10, 10.32)
	k.tube("ab.post", PackedVector3Array([top + Vector3(-0.02, 0, 0), top + Vector3(0.115, 0.022, 0)]), 0.012, 7, true)
	k.tube("m.rope", PackedVector3Array([top + Vector3(0.060, 0.016, 0), top + Vector3(0.050, -0.55, 0.012), top + Vector3(0.050, -1.13, 0.0)]), 0.0045, 5, true)
	for j in 14:
		var e := -1.0 if j % 2 == 0 else 1.0
		var B := Basis(Vector3.RIGHT, e * (0.44 + 0.13 * sin(j * 2.3))) * Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))
		k.put(_sandal(k, false, -1.0), Transform3D(B, top + Vector3(0.020 + 0.017 * (j % 3), -0.05 - 0.078 * j, 0.0) - B * Vector3(-0.016, 0, 0.226)))
	var host: Node = z.host
	z.use(top + Vector3(0.10, -0.55, 0), "Look at the string", func(_c: Dictionary) -> bool:
		host.call("toast", "The left ones", "Fourteen, and none of them has been worn. On the table there is a right one, half done.", 7.0)
		return true, {"id": "lefts", "name": "Sandals, on a string", "reach": 2.2, "toward": top + Vector3(0.05, -0.55, 0)})


## a tag on a thread, blank on the side one sees (part): it hangs from the origin and faces +z
static func _tag(k: Kit) -> String:
	if not k.has_part("ab_tag"):
		var p := k.part("ab_tag", 20.0)
		p.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.004, -0.05), Vector3(0.0, 0.003, 0.0), Vector3(0.001, -0.040, 0.003)]), 0.0011, 4)
		p.bx("m.parch", -0.018, -0.098, 0.0018, 0.020, -0.040, 0.0032)
	return "ab_tag"


## what people have sent, in the order in which it came. There is a tag on each, and none has been opened. When the shelf is full it goes down to whoever can use it
static func _sent(k: Kit) -> void:
	var x0 := -3.62
	var x1 := 3.04
	var zf := PZ1 - 0.42
	var top := 0.855
	var low := 0.432
	k.bx("ab.post", x0, 0.815, zf, x1, top, PZ1, 0.008, "s")
	k.bx("ab.post", x0 + 0.04, 0.400, zf + 0.02, x1 - 0.04, low, PZ1, 0.006, "sew")
	for j in 5:
		var x := lerpf(x0, x1 - 0.045, j / 4.0)
		k.bx("ab.post", x, 0.0, zf + 0.012, x + 0.045, 0.816, PZ1, 0.006, "stb")
	k.sol_box(x0, 0.0, zf, x1, 0.86, PZ1)
	var on := func(x: float, y: float, dz: float, yaw: float) -> Transform3D: return k.at(Vector3(x, y, PZ1 - 0.22 + dz), PI + yaw)
	# a hat for the sun, two pots of honey, a drum
	k.push(on.call(-3.27, top, 0.0, 0.0))
	k.lathe("m.reed", PackedVector2Array([V(0.225, 0.0), V(0.232, 0.004), V(0.155, 0.045), V(0.088, 0.072), V(0.078, 0.122), V(0.048, 0.146), V(0.0, 0.150)]), 26)
	k.lathe("c.maro", PackedVector2Array([V(0.0905, 0.074), V(0.0855, 0.096)]), 26)
	k.pop()
	k.put(_ware(k, "honey"), on.call(-2.84, top, -0.07, 0.3))
	k.put(_ware(k, "honey"), on.call(-2.72, top, 0.05, 1.3))
	k.push(on.call(-2.36, top, 0.0, 0.0))
	k.lathe("m.maho", PackedVector2Array([V(0.112, 0.0), V(0.126, 0.03), V(0.134, 0.11), V(0.126, 0.19), V(0.114, 0.216)]), 22)
	k.lathe("m.parch", PackedVector2Array([V(0.121, 0.196), V(0.122, 0.218), V(0.112, 0.226), V(0.0, 0.228)]), 22)
	var zig := PackedVector3Array()
	for j in 23:
		var a := TAU * j / 22.0
		zig.append(Vector3(cos(a), 0, sin(a)) * (0.127 if j % 2 == 0 else 0.124) + Vector3(0, 0.196 if j % 2 == 0 else 0.022, 0))
		if j < 22:
			zig.append(Vector3(cos(a + TAU / 44.0), 0, sin(a + TAU / 44.0)) * 0.1375 + Vector3(0, 0.11, 0))
	k.tube("m.rope", zig, 0.0032, 5)
	k.pop()
	# a cheese, a pair of boots for somebody very small, three books, a quilt
	k.push(on.call(-1.86, top, 0.02, 0.0))
	k.lathe("m.parch", PackedVector2Array([V(0.150, 0.0), V(0.165, 0.018), V(0.165, 0.078), V(0.150, 0.096), V(0.0, 0.099)]), 28)
	k.lathe("m.rope", PackedVector2Array([V(0.1655, 0.044), V(0.1690, 0.048), V(0.1655, 0.052)]), 28)
	k.pop()
	for e: float in [-1.0, 1.0]:
		var b: Transform3D = on.call(-1.40 + 0.045 * e, top, 0.10, 0.10 * e)
		k.put(P.overshoe(k, "c.maro"), Transform3D(b.basis.scaled(Vector3.ONE * 0.56), b.origin))
	for j in 3:
		k.put(_ware(k, "bookling"), on.call(-0.98 + 0.012 * j, top + 0.060 * j, 0.02, 0.10 * sin(j * 3.0)))
	k.push(on.call(-0.42, top, 0.0, 0.05))
	for j in 4:
		k.bx(["c.maro", "c.wool", "c.grey", "c.kesa"][j], -0.23 + 0.006 * j, 0.047 * j, -0.165, 0.23 - 0.004 * j, 0.047 * j + 0.046, 0.165 - 0.006 * j, 0.018)
	k.tube("m.rope", PackedVector3Array([Vector3(0.0, 0.0, 0.168), Vector3(0.002, 0.10, 0.170), Vector3(0.0, 0.190, 0.158), Vector3(0.0, 0.192, -0.150)]), 0.004, 5)
	k.pop()
	# apricots, tea, soap, a wheel that is turned by hand, a small bell, herbs
	k.put(P.basket(k, 0.15, 0.16), on.call(0.12, top, 0.0, 0.0))
	for j in 4:
		k.put(_ware(k, "apricots"), on.call(0.12 + 0.050 * cos(j * 1.7), top + 0.118, 0.045 * sin(j * 1.7), j * 1.3))
	for j in 3:
		k.put(_ware(k, "tea"), on.call(0.52 + 0.01 * j, top + 0.058 * j, 0.03, 0.08 * sin(j * 5.0)))
	k.put(_ware(k, "soap"), on.call(0.80, top, -0.06, 0.4))
	k.put(_ware(k, "soap"), on.call(0.83, top, 0.05, -0.3))
	k.put(_ware(k, "handwheel"), on.call(1.10, top, -0.02, 0.5))
	k.push(on.call(1.42, top + 0.155, 0.0, 0.0))
	P.bell(k, 0.088, 0.155, "m.brz2")
	k.pop()
	k.put(_ware(k, "herbs"), on.call(1.82, top, -0.05, 0.9))
	k.put(_ware(k, "herbs"), on.call(1.95, top, 0.04, 1.2))
	k.put(P.jar(k, 0.10, 0.24, "m.pot", true), on.call(2.24, top, 0.0, 0.0))
	k.put(_ware(k, "glasslet"), on.call(2.52, top, -0.03, 0.2))
	k.put(_ware(k, "cheese"), on.call(2.78, top, 0.0, 0.2))
	# below: a carpet, baskets, a chest, somebody's own case
	k.tube("c.rug", PackedVector3Array([Vector3(-3.50, low + 0.100, PZ1 - 0.20), Vector3(-2.04, low + 0.100, PZ1 - 0.20)]), 0.099, 18, true)
	for x: float in [-3.22, -2.77, -2.32]:
		k.tube("m.rope", PackedVector3Array([Vector3(x - 0.008, low + 0.100, PZ1 - 0.20), Vector3(x + 0.008, low + 0.100, PZ1 - 0.20)]), 0.1025, 18)
	k.put(P.basket(k, 0.17, 0.26), on.call(-1.62, low, 0.0, 0.0))
	k.put(P.basket(k, 0.15, 0.20), on.call(-1.20, low, 0.0, 0.0))
	k.put(P.jar(k, 0.14, 0.27, "m.pot", true), on.call(-0.66, low, 0.0, 0.0))
	k.put(P.chest(k, 0.74, 0.34, 0.31, "m.lacr"), on.call(0.22, low, 0.02, 0.03))
	k.put(P.jar(k, 0.12, 0.25, "m.pot", false), on.call(0.98, low, 0.0, 0.0))
	k.put(P.crate(k, 0.66, 0.34, 0.31, "m.pale"), on.call(1.84, low, 0.03, -0.04))
	for e: float in [-1.0, 1.0]:
		k.put(P.overshoe(k, "c.felt"), on.call(2.62 + 0.085 * e, low, 0.13, 0.06 * e))
	for q: Array in [[-3.20, 1], [-2.78, 1], [-2.31, 1], [-1.90, 1], [-1.36, 1], [-0.93, 1], [-0.45, 1], [0.09, 1], [0.56, 1], [0.82, 1], [1.13, 1], [1.45, 1], [1.90, 1], [2.22, 1], [2.50, 1], [2.80, 1], [-2.72, 0], [-1.60, 0], [-1.18, 0], [-0.64, 0], [0.24, 0], [1.00, 0], [1.80, 0], [2.60, 0]]:
		var hi := int(q[1]) == 1
		k.put(_tag(k), Transform3D(Basis(Vector3.UP, PI + 0.5 * sin(float(q[0]) * 7.0)), Vector3(q[0], top if hi else low, zf - 0.002 if hi else zf + 0.018)))
	# a cage, with its door open. It came like that
	k.push(k.at(Vector3(1.32, 1.80, 15.30)))
	k.lathe("m.pale", PackedVector2Array([V(0.0, 0.0), V(0.150, 0.0), V(0.156, 0.010), V(0.150, 0.022), V(0.0, 0.024)]), 28)
	for j in 18:
		if j in [12, 13, 14]:
			continue
		var a := TAU * j / 18.0
		var o := Vector3(cos(a), 0, sin(a))
		k.tube("m.brassl", PackedVector3Array([o * 0.145 + Vector3(0, 0.02, 0), o * 0.145 + Vector3(0, 0.27, 0), o * 0.118 + Vector3(0, 0.345, 0), o * 0.066 + Vector3(0, 0.395, 0), Vector3(0, 0.412, 0)]), 0.0024, 5)
	for j: int in [12, 13, 14]:
		var a := TAU * j / 18.0
		var o := Vector3(cos(a), 0, sin(a))
		k.tube("m.brassl", PackedVector3Array([o * 0.145 + Vector3(0, 0.215, 0), o * 0.145 + Vector3(0, 0.27, 0), o * 0.118 + Vector3(0, 0.345, 0), o * 0.066 + Vector3(0, 0.395, 0), Vector3(0, 0.412, 0)]), 0.0024, 5)
	for y: float in [0.115, 0.215, 0.27]:
		var ring := PackedVector3Array()
		for i in 27:
			var a := TAU * (i + 14.7) / 18.0
			if y < 0.2 and i > 14:
				break
			ring.append(Vector3(cos(a) * 0.146, y, sin(a) * 0.146))
		k.tube("m.brassl", ring, 0.0026, 5)
	k.push(k.at(Vector3(cos(TAU * 11.5 / 18.0) * 0.146, 0.0, sin(TAU * 11.5 / 18.0) * 0.146), 0.75))
	for q: Array in [[0.0, 0.03, 0.0, 0.21], [-0.045, 0.03, -0.045, 0.21], [-0.090, 0.03, -0.090, 0.21], [0.0, 0.03, -0.090, 0.03], [0.0, 0.21, -0.090, 0.21]]:
		k.tube("m.brassl", PackedVector3Array([Vector3(q[0], q[1], 0), Vector3(q[2], q[3], 0)]), 0.0022, 5, true)
	k.pop()
	k.tube("ab.post", PackedVector3Array([Vector3(-0.118, 0.17, 0.0), Vector3(0.118, 0.17, 0.0)]), 0.006, 7)
	k.tube("m.rope", PackedVector3Array([Vector3(0, 0.41, 0), Vector3(0.004, 0.62, 0), Vector3(0, 0.865, 0)]), 0.0035, 5)
	k.pop()


## the east bay: what people send to an Abbot. It is carried up, and carried down, and carried up
static func _crates(k: Kit, z: Variant) -> void:
	var at := [[4.75, 10.15, 1.0, 0.70, 0.62, 0.06, 0, "m.pale"], [4.72, 10.15, 0.78, 0.58, 0.46, -0.10, 1, "m.timb"], [5.95, 10.05, 0.84, 0.62, 0.74, 0.02, 0, "m.timb"], [7.15, 10.20, 1.12, 0.74, 0.50, -0.05, 0, "m.pale"], [7.05, 10.22, 0.70, 0.52, 0.40, 0.18, 1, "m.pale"],
		[10.55, 14.95, 0.92, 0.66, 0.66, 0.08, 0, "m.timb"], [9.45, 15.20, 0.80, 0.60, 0.48, -0.12, 0, "m.pale"], [10.50, 14.93, 0.62, 0.48, 0.38, -0.20, 1, "m.pale"], [4.55, 15.25, 0.90, 0.64, 0.56, 0.22, 0, "m.pale"]]
	var under := 0.0
	for q: Array in at:
		var y := 0.0 if int(q[6]) == 0 else under
		var p := Vector3(q[0], y, q[1])
		k.put(P.crate(k, q[2], q[3], q[4], q[7]), k.at(p, q[5]))
		if int(q[6]) == 0:
			under = float(q[4])
			k.sol_box(p.x - float(q[2]) * 0.5, 0.0, p.z - float(q[3]) * 0.5, p.x + float(q[2]) * 0.5, q[4], p.z + float(q[3]) * 0.5)
		# what has been drawn on it, each time by whoever had it on their back: up, down, up
		var side := 1.0 if p.z < 12.0 else -1.0
		k.push(k.at(p, float(q[5]) + (0.0 if side > 0.0 else PI)))
		var n := 2 + absi(hash([q[0], q[1], q[6]])) % 4
		for j in n:
			var x := -float(q[2]) * 0.5 + 0.15 + 0.11 * j
			var up := j % 2 == 0
			var yy := float(q[4]) * 0.62
			var zf := float(q[3]) * 0.5 - 0.0155
			var tri := PackedVector3Array([Vector3(x - 0.035, yy - 0.035, zf), Vector3(x + 0.035, yy - 0.035, zf), Vector3(x, yy + 0.040, zf)]) if up else PackedVector3Array([Vector3(x - 0.035, yy + 0.035, zf), Vector3(x + 0.035, yy + 0.035, zf), Vector3(x, yy - 0.040, zf)])
			k.face("m.redd" if up else "m.black", tri, Vector3.BACK)
		k.pop()
	# the place where one stood until it was allowed to stay somewhere else
	k.push(k.at(Vector3(8.95, 0.003, 10.25), 0.03))
	var g := 0.012
	for q: Array in [[-0.42, -0.31, 0.42, -0.31 + g], [-0.42, 0.31 - g, 0.42, 0.31], [-0.42, -0.31, -0.42 + g, 0.31], [0.42 - g, -0.31, 0.42, 0.31]]:
		k.flat("m.white", R(q[0], q[1], q[2], q[3]), 0.0)
	for j in 5:
		k.flat("m.white", R(-0.30 + 0.05 * j, 0.33, -0.294 + 0.05 * j, 1.35 + 0.16 * sin(j * 2.4)), 0.0)
	k.pop()
	# where two of them sleep: a cot each, and a curtain that is not drawn
	for q: Array in [[11.25, 10.75, 0.0], [11.25, 13.05, 0.0]]:
		k.push(k.at(Vector3(q[0], 0, q[1])))
		for sx: float in [-0.38, 0.33]:
			for sz: float in [-0.93, 0.88]:
				k.bx("ab.post", sx, 0.0, sz, sx + 0.05, 0.42, sz + 0.05, 0.006, "b")
		k.bx("ab.post", -0.40, 0.27, -0.95, 0.40, 0.35, 0.95, 0.010)
		k.bx("c.wool", -0.37, 0.35, -0.92, 0.37, 0.43, 0.92, 0.035)
		k.bx("c.maro" if float(q[1]) < 12.0 else "c.grey", -0.40, 0.43, -0.35, 0.40, 0.475, 0.94, 0.022)
		k.ball("c.white", Vector3(0, 0.455, -0.68), 0.17, 14, 0.34)
		k.pop()
		k.sol_box(float(q[0]) - 0.40, 0.0, float(q[1]) - 0.95, float(q[0]) + 0.40, 0.45, float(q[1]) + 0.95)
	k.put(P.chest(k, 0.62, 0.40, 0.36, "ab.post"), k.at(Vector3(11.55, 0, 11.92), -PI * 0.5))
	k.put(P.butter(k), k.at(Vector3(11.52, 0.36, 11.80)))
	k.put(_ware(k, "beads"), k.at(Vector3(11.50, 0.36, 12.06), 0.8))
	P.rug(k, Vector3(10.38, 0.0, 11.90), 0.80, 1.90, 0.04, "c.rug")
	# over each of them a shelf and three pegs: a robe, a bag, and one that is for whatever has got wet
	for q: Array in [[10.75, 1.0], [13.05, -1.0]]:
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(PX[5], 0.0, q[0])))
		k.bx("ab.post", -0.62, 1.70, 0.0, 0.62, 1.735, 0.20, 0.006, "n")
		k.bx("ab.post", -0.62, 1.52, 0.0, 0.62, 1.61, 0.022, 0.006, "n")
		for x: float in [-0.46, 0.0, 0.46]:
			k.tube("ab.post", PackedVector3Array([Vector3(x, 1.565, 0.0), Vector3(x, 1.585, 0.085)]), 0.011, 7, true)
		k.push(k.at(Vector3(0.0, 1.56, 0.06)))
		_robe(k, Vector3(0.46 * float(q[1]), 0.0, 0.0))
		k.pop()
		k.pop()
	for j in 3:
		k.put(_ware(k, "bookling"), k.at(Vector3(11.89, 1.739 + 0.060 * j, 10.45), PI * 0.5 + 0.2 * sin(j * 4.0)))
	k.put(P.jar(k, 0.06, 0.13, "m.pot", true), k.at(Vector3(11.89, 1.735, 11.05)))
	k.put(_ware(k, "bowl"), k.at(Vector3(11.89, 1.735, 13.35)))
	k.put(_ware(k, "scarf"), k.at(Vector3(11.89, 1.735, 12.85), 0.3))
	# the curtain round it, pushed to the end of its rod
	k.tube("m.iron", PackedVector3Array([Vector3(9.92, 2.02, 10.30), Vector3(9.92, 2.02, 15.10)]), 0.011, 7, true)
	for z1: float in [10.36, 15.04]:
		k.tube("m.iron", PackedVector3Array([Vector3(9.92, 2.02, z1), Vector3(9.92, 2.36, z1)]), 0.007, 6)
	var rows: Array = []
	for r in 9:
		var t := r / 8.0
		var row := PackedVector3Array()
		for c in 57:
			var u := c / 56.0
			row.append(Vector3(9.92 + (0.050 + 0.045 * t) * sin(u * 62.0) + 0.02 * sin(u * 17.0 + t * 2.0), 2.00 - 1.94 * t, 14.98 - (0.50 + 0.12 * t) * u))
		rows.append(row)
	k.sheet("c.wool", rows, false, -1.0, true)
	# and what the crates come up on: two frames for the back, and a rope
	k.put(P.pack(k, "c.wool", "c.maro"), k.at(Vector3(6.55, 0, 15.45), PI))
	k.put(P.pack(k, "c.wool", "c.grey"), k.at(Vector3(5.75, 0, 15.52), PI - 0.2))
	k.tube("m.iron", PackedVector3Array([Vector3(8.05, 1.72, PZ0 - 0.01), Vector3(8.05, 1.73, PZ0 + 0.09), Vector3(8.05, 1.77, PZ0 + 0.10)]), 0.008, 6, true)
	for j in 5:
		var co := PackedVector3Array()
		for i in 19:
			var a := TAU * i / 18.0
			co.append(Vector3(8.05 + sin(a) * (0.125 + 0.006 * j), 1.50 - 0.01 * j + cos(a) * (0.215 + 0.012 * sin(j * 2.0)), PZ0 + 0.030 + 0.011 * j))
		k.tube("m.rope", co, 0.0085, 6)


# ------------------------------------------------------------------ the light: one cause to a room
static func _light(k: Kit, m: RefCounted, z: Variant) -> void:
	var host: Node = z.host
	var amber := Color(1.0, 0.72, 0.43)
	var sky := Color(0.93, 0.95, 1.0)
	host.call("with_day", "p.day", "up", 1.0, 0.02)
	_pendulum(k, z)
	# the study: the window
	var w := Vector3(SC, EYE.x, N - 0.05)
	z.lit(z.area(w, Vector3(0, -0.12, 1), 2.9, 2.9, sky, 1.75, 18.0, {"att": 0.85, "spec": 0.12, "fog": 0.7, "shadow": true, "gi": 1.4, "nbias": 3.0, "bias": 0.08}), "day", 0.012)
	z.lit(z.area(Vector3(0.0, 1.5, N + 0.10), Vector3(0, -0.05, 1), 1.2, 1.9, sky, 0.30, 7.0, {"spec": 0.3, "fog": 0.4, "stands": "the loggia's door"}), "day", 0.0)
	# (the real sun comes in up here, by the loggia. This one has no light of its own: it is what the floors throw back of it)
	z.sun("Sun", Vector3(-1.0, 1.9, -21.7), 6.9, 0.02, {"az": Vector2(-84, 84), "reach": 26.0, "soft": 0.10, "bounce": 420.0})
	z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(0, 7.8, -21.75)), Vector3(22.0, 7.0, 0.3)])
	for e: float in [-1.0, 1.0]:
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(e * 9.4, 2.0, -21.75)), Vector3(7.0, 8.0, 0.3)])
	for x: float in [-5.72, -2.86, 0.0, 2.86, 5.72]:
		z.cast_only.append([Transform3D(Basis.IDENTITY, Vector3(x, 2.1, -21.36)), Vector3(0.28, 4.4, 0.28)])
	for q: Array in [[12.4, 5.4, 1.3], [13.7, 3.6, 1.4], [15.1, 1.7, 1.5], [18.2, 0.32, 5.0]]:      # (the lantern of the Assembly: at noon it stands before the sun)
		z.cast_only.append([Transform3D(Basis(Vector3.UP, 0.4), Vector3(0, q[0], -42.0)), Vector3(q[1], q[2], q[1])])
	# by night the lamp on the table, and one among the books whatever the hour is
	z.lit(z.omni(Vector3(TABLE.x + 0.05, 1.14, TABLE.z - 0.72), amber, 1.7, 9.0, {"att": 1.3, "shadow": true, "size": 0.05, "fog": 0.5}), "night", 0.0)
	z.omni(Vector3(-10.35, 0.72, -9.35), Color(1.0, 0.63, 0.32), 1.25, 5.5, {"att": 1.3, "fog": 0.5, "shadow": true})
	# the loggia: a lantern, when the day has gone
	k.put(P.lantern(k, 0.55, 0.19, 0.50), k.at(Vector3(2.9, 4.09, -19.4)))
	z.lit(z.omni(Vector3(2.9, 2.75, -19.4), amber, 1.1, 7.0, {"att": 1.3, "fog": 0.4}), "night", 0.0)
	z.lit(z.area(Vector3(0, 2.6, -21.5), Vector3(0, -0.15, 1), 11.8, 3.0, sky, 0.62, 7.0, {"spec": 0.3, "fog": 0.0}), "day", 0.02)
	# the bedchamber: the lamp on the post, under the vault's own foot
	z.omni(arm_end(), Color(1.0, 0.70, 0.40), 3.1, 13.0, {"att": 1.15, "fog": 0.55, "shadow": true, "size": 0.05})
	# the blue: one flame
	var gl: OmniLight3D = z.omni(GLIM, Color(1.0, 0.88, 0.72), 3.4, 14.0, {"att": 0.95, "fog": 0.25, "spec": 0.42, "shadow": true, "size": 0.04, "name": "Breath"})
	_breath(k, z, gl)
	# the attendant's: the window, the lantern over their table, the lamp at the desk
	for q: Array in [[-8.22, 1.75, 1.6, 0.75], [-1.9, 1.62, 1.1, 0.45], [1.3, 1.62, 1.1, 0.45], [7.92, 1.75, 1.3, 0.65]]:
		z.lit(z.area(Vector3(q[0], q[1], PZ1 - 0.05), Vector3(0, -0.1, -1), q[2], 1.3, Color(1.0, 0.95, 0.88), q[3], 9.0, {"spec": 0.3, "fog": 0.5}), "day", 0.02)
	var warm := Color(1.0, 0.78, 0.54)
	k.put(P.lantern(k, 0.95, 0.22, 0.56), k.at(Vector3(-8.25, 3.45, 13.6)))
	z.lit(z.omni(Vector3(-8.25, 1.62, 13.6), warm, 2.9, 9.0, {"att": 1.2, "fog": 0.4, "shadow": true, "size": 0.06}), "night", 0.25)
	z.omni(Vector3(-9.35, 0.55, PZ0 + 1.15), Color(1.0, 0.46, 0.16), 0.55, 2.6, {"att": 1.2, "fog": 0.3, "stands": "the range"})
	k.put(P.lantern(k, 0.35, 0.17, 0.44, "p.bone"), k.at(Vector3(1.05, 2.66, 12.2)))
	z.lit(z.omni(Vector3(1.05, 1.62, 12.2), warm, 2.4, 8.0, {"att": 1.2, "fog": 0.4, "shadow": true, "size": 0.05}), "night", 0.30)
	k.put(P.sconce(k), Transform3D(Basis(Vector3.UP, 0.0), Vector3(8.95, 1.72, PZ0 + 0.01)))
	z.lit(z.omni(Vector3(8.95, 1.95, PZ0 + 0.55), warm, 2.4, 8.5, {"att": 1.2, "fog": 0.4, "shadow": true, "size": 0.05}), "night", 0.25)
	# what the walls give back
	z.bounce(Vector3(0.0, 2.6, -11.8), Vector3(26.0, 7.6, 20.4), {"energy": 1.2, "prop": 0.6})
	z.bounce(Vector3(0.0, 2.2, 7.4), Vector3(26.0, 6.8, 18.8), {"energy": 1.2, "prop": 0.6, "more": true})
	z.probe(Vector3(7.3, 1.9, AZ), Vector3(9.6, 4.8, 12.4), {"far": 14.0, "off": Vector3(0, -0.4, 0)})
	z.probe(Vector3(-5.3, 2.6, -9.5), Vector3(13.6, 6.4, 12.4), {"far": 24.0, "off": Vector3(1.0, -0.6, 0)})
	z.probe(Vector3(0.0, 2.1, -19.4), Vector3(12.6, 4.6, 4.8), {"far": 60.0})
	z.probe(Vector3(-6.7, 2.2, 3.0), Vector3(10.8, 5.2, 10.2), {"far": 14.0, "off": Vector3(1.6, -0.4, 1.8)})
	z.probe(Vector3(5.9, 2.0, 3.0), Vector3(12.4, 4.6, 10.2), {"far": 14.0, "off": Vector3(-1.2, 0, 0)})
	z.probe(Vector3(0.0, 1.7, 12.7), Vector3(24.4, 3.8, 6.8), {"far": 26.0})
	z.set_meta("airs", [
		{"box": AABB(Vector3(HX0 - 0.4, -0.5, BZ0), Vector3(12.8, 5.4, 10.0)), "sky": true, "exp": 1.35, "fog": 0.6},
		{"box": AABB(Vector3(BX0, -0.5, BZ0 - 0.4), Vector3(10.8, 5.6, 10.4)), "sky": true, "exp": 1.18, "fog": 1.4},
		{"box": AABB(Vector3(-6.4, -0.5, -22.4), Vector3(12.8, 6.0, 5.4)), "sky": true, "pane": false, "exp": 1.0, "fog": 0.3},
		{"box": AABB(Vector3(-14.0, -1.0, -24.0), Vector3(29.0, 9.0, 42.0)), "sky": true, "amb": 0.6}])
	z.dust(Vector3(SC, 1.8, -12.6), Vector3(4.0, 2.4, 4.6), 60, Color(1.0, 0.95, 0.85), 0.006)


## THE LAMP ONE WAITS BY. It is moved by whoever moves: by a walk through the room, by a door. It takes forty seconds to forget one
static func _pendulum(k: Kit, z: Variant) -> void:
	var host: Node = z.host
	var g := Kit.new()
	g.tube("m.brassl", PackedVector3Array([Vector3.ZERO, Vector3(0, -CORD + 0.20, 0)]), 0.0045, 6)
	g.push(g.at(Vector3(0, -CORD, 0)))
	g.lathe("m.brassl", PackedVector2Array([V(0.014, 0.120), V(0.020, 0.170), V(0.138, 0.144), V(0.135, 0.150), V(0.022, 0.185), V(0.016, 0.205), V(0.004, 0.215)]), 24)
	g.lathe("m.brassl", PackedVector2Array([V(0.0, -0.085), V(0.010, -0.080), V(0.018, -0.066), V(0.044, -0.052), V(0.052, -0.038), V(0.046, -0.034)]), 18)
	g.lathe("g.oil", PackedVector2Array([V(0.040, -0.036), V(0.062, 0.010), V(0.056, 0.062), V(0.030, 0.108)]), 20)
	for j in 3:
		var a := TAU * j / 3.0
		g.tube("m.brassl", PackedVector3Array([Vector3(cos(a) * 0.050, -0.040, sin(a) * 0.050), Vector3(cos(a) * 0.070, 0.02, sin(a) * 0.070), Vector3(cos(a) * 0.020, 0.150, sin(a) * 0.020)]), 0.0028, 5)
	g.pop()
	var lamp: Node3D = z.mover("Lamp", g, Transform3D(Basis.IDENTITY, HANG))
	k.push(k.at(HANG))
	k.lathe("m.brassl", PackedVector2Array([V(0.0, -0.05), V(0.03, -0.045), V(0.05, -0.01), V(0.05, 0.03)]), 14)
	k.pop()
	var home := HANG + Vector3(0, -CORD + 0.02, 0)
	var e := 2.7
	var l: OmniLight3D = z.omni(home, Color(1.0, 0.76, 0.48), e, 13.0, {"att": 1.0, "fog": 0.5, "shadow": true, "size": 0.05, "nogi": true, "name": "Waiting"})
	z.omni(home, Color(1.0, 0.76, 0.48), 0.001, 13.0, {"att": 1.0, "fog": 0.0, "spec": 0.0, "gi": 1000.0 * e, "stands": "the light that lamp has thrown back"})
	var st := {"x": 0.0, "z": 0.0, "vx": 0.0, "vz": 0.0, "was": Vector3.INF, "still": 0.0, "sat": false, "t": 0.0}
	z.set_meta("waiting", st)
	var d: Dictionary = z.get_meta("door")
	z.tick(func(dt: float) -> void:
		dt = minf(dt, 0.05)
		var p: Vector3 = (z.transform as Transform3D).affine_inverse() * (host.call("eye_feet") as Vector3)
		var here := p.x > AX0 - 0.6 and p.x < AX1 + 0.8 and absf(p.z - AZ) < AH and absf(p.y) < 2.4
		var v := Vector3.ZERO
		if (st["was"] as Vector3) != Vector3.INF and bool(host.get("walk_mode")):
			v = (p - (st["was"] as Vector3)) / maxf(dt, 0.001)
			v.y = 0.0
			if v.length() > 9.0:
				v = Vector3.ZERO
		st["was"] = p
		var push := Vector2.ZERO
		if here:
			var off := Vector2(p.x - HANG.x, p.z - HANG.z)
			push = Vector2(v.x, v.z) * 0.085 / (0.6 + 0.10 * off.length_squared())      # (the air one pushes before one)
		for c: Array in [["x", "vx", push.x], ["z", "vz", push.y]]:
			var a: float = -2.90 * float(st[c[0]]) - 0.235 * float(st[c[1]]) + float(c[2])
			st[c[1]] = float(st[c[1]]) + a * dt
			st[c[0]] = clampf(float(st[c[0]]) + float(st[c[1]]) * dt, -0.62, 0.62)
		var b := Vector3(st["x"], -sqrt(CORD * CORD - pow(st["x"], 2.0) - pow(st["z"], 2.0)), st["z"])
		var up := -b.normalized()
		var ex := (Vector3.RIGHT - up * up.x).normalized()
		lamp.transform = Transform3D(Basis(ex, up, ex.cross(up)), HANG)
		l.position = HANG + b * ((CORD - 0.02) / CORD)
		# forty seconds
		if not bool(st["sat"]) or bool(host.call("has", "waited")):
			return
		if not bool((host.get("_lean") as Dictionary).get("out", false)):
			st["sat"] = false
			st["t"] = 0.0
			return
		var was: float = st["t"]
		st["t"] = was + dt
		# (one is not the only one here: a leaf is turned, another, and a chair is pushed back)
		for q: Array in [[9.0, "paper", 0.55], [20.5, "paper", 0.55], [31.0, "wood", 0.40], [33.2, "wood", 0.22]]:
			if was < float(q[0]) and float(st["t"]) >= float(q[0]):
				host.call("sound", q[1], (z.transform as Transform3D) * Vector3(TABLE.x + 1.2, 0.8, TABLE.z + 0.8), q[2])
		if float(st["t"]) >= 40.0:
			st["sat"] = false
			host.call("set_flag", "waited")
			d["force"] = true)
	var at := Vector3(BENCH.x - 0.05, 0.5, BENCH.z)
	z.use(at, "Sit down", func(_c: Dictionary) -> bool:
		if bool(host.call("lean", z.transform * Vector3(BENCH.x - 0.16, 1.20, BENCH.z - 0.29), z.transform * Vector3(AX0, 1.42, AZ + 0.35))):
			host.call("sound", "wood", z.transform * at, 0.35)
			st["sat"] = true
			st["t"] = 0.0
		return true, {"id": "bench", "name": "The bench", "sub": "It is worn in six places", "reach": 2.3, "toward": Vector3(BENCH.x, 0.45, BENCH.z), "wide": 1.6})
	z.snare(Vector3(1.0, 0.0, AZ), 0.9, func() -> void:
		if bool(host.call("has", "waited")):
			d.erase("force")
			host.call("deed", "came_in", "Come in", "There is nobody behind the door."))


## ONE BREATH: the light is drawn in, and let go
static func _breath(_k: Kit, z: Variant, l: OmniLight3D) -> void:
	var host: Node = z.host
	var m := (z.get("mats") as Object).call("mat", "ab.blue") as ShaderMaterial
	var g := (z.get("mats") as Object).call("mat", "g.breath") as ShaderMaterial
	var st := {"t": -1.0}
	var e := l.light_energy
	z.set_meta("breath", st)
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var b := sin(clampf(t / 4.6, 0.0, 1.0) * PI)
		b = b * b * (3.0 - 2.0 * b)
		l.light_energy = e * (1.0 + 1.5 * b)
		m.set_shader_parameter("breath", b)
		g.set_shader_parameter("energy", 1.7 * (1.0 + 1.2 * b))
		if t > 4.6:
			st["t"] = -1.0)
	z.use(GLIM + Vector3(0, -0.2, 0), "Take one breath", func(_c: Dictionary) -> bool:
		if float(st["t"]) >= 0.0:
			return false
		st["t"] = 0.0
		if not bool(host.call("has", "breath")):
			host.call("deed", "breath", "One", "It is done every morning, before anybody asks anything.")
		return true, {"id": "breath", "name": "A lamp", "sub": "The only one", "reach": 2.6, "toward": GLIM, "when": func() -> bool: return float(st["t"]) < 0.0})


# ------------------------------------------------------------------ who is here, and what is kept
static func places() -> Array:
	var bench: Array = []
	for s: float in SEATS:
		bench.append([BENCH.x, 0.0, snappedf(BENCH.z + s, 0.01), 270.0])
	return [
		{"id": "abb.bench", "room": "abb.ante", "name": "The bench", "acts": ["AUDIENCE"], "pose": "sit", "h": 0.45, "at": bench},
		{"id": "abb.table", "room": "abb.study", "name": "The table with two chairs", "acts": ["AUDIENCE"], "pose": "sit", "h": 0.48, "at": [[TABLE.x - 0.86, 0.016, TABLE.z - 0.10, 90.0], [TABLE.x + 0.86, 0.016, TABLE.z - 0.10, 270.0]]},
		{"id": "abb.cot", "room": "abb.bed", "name": "The cot", "acts": ["SLEEP"], "pose": "lie", "h": 0.42, "at": [[-7.46, 0.0, 3.62, 0.0]]},
		{"id": "abb.cots", "room": "abb.pantry", "name": "The attendants' cots", "acts": ["SLEEP"], "pose": "lie", "h": 0.44, "at": [[11.25, 0.0, 10.75, 0.0], [11.25, 0.0, 13.05, 0.0]]},
		{"id": "abb.kettle", "room": "abb.pantry", "name": "The kettle", "acts": ["WORK"], "work": "cook", "pose": "stand", "at": [[-8.83, 0.0, 10.62, 0.0]]},
		{"id": "abb.week", "room": "abb.pantry", "name": "The week's visitors", "acts": ["WORK"], "work": "clerk", "pose": "stand", "at": [[2.32, 0.0, 12.33, 300.0]]},
		{"id": "abb.crates", "room": "abb.pantry", "name": "The crates", "acts": ["WORK"], "work": "carry", "pose": "stand", "at": [[6.2, 0.0, 11.15, 0.0]]},
	]


static func stores() -> Array:
	return [
		{"id": "abb.tea", "room": "abb.pantry", "kind": "shelf", "good": "tea_bricks", "kg": 8.0, "m3": 0.010, "p": [-7.35, 1.05, 9.53], "n": 8},
		{"id": "abb.meal", "room": "abb.pantry", "kind": "jar", "good": "tsampa", "kg": 20.0, "m3": 0.042, "p": [-7.47, 0.0, 9.70], "n": 1},
	]


# ------------------------------------------------------------------ what there is to look at
const NOTES := [
	{"kind": "look", "id": "floor", "name": "The floor", "say": "Look at the floor", "sub": "It is worn in a line", "p": Vector3(5.6, 0.0, -8.0), "reach": 2.0, "toward": Vector3(5.5, 0.0, -7.9), "wide": 1.6, "plate": [4.75, 0.006, -8.65, 6.35, -7.15],
		"title": "As far as here", "text": "The line goes from the bench to the door. Here, three steps short of it, there is a second one, not so deep. It goes round, and back to the bench."},
	{"kind": "read", "id": "letters", "name": "A drawer that is not quite shut", "say": "Look in the drawer", "p": Vector3(-4.60, 0.66, -11.89), "reach": 2.0, "toward": Vector3(-4.6, 0.66, -11.89), "book": "abb.letters"},
	{"kind": "read", "id": "predecessors", "name": "The other drawer", "say": "Open the other drawer", "sub": "It has only one paper in it", "p": Vector3(-4.52, 0.64, -12.61), "reach": 2.0, "toward": Vector3(-4.52, 0.64, -12.61), "book": "abb.predecessors", "deed": "read.abb.predecessors"},
	{"kind": "look", "id": "globe", "name": "A globe", "say": "Look at the globe", "sub": "The south is on top", "p": Vector3(-7.4, 1.5, -13.4), "reach": 2.4, "toward": Vector3(-7.45, 1.55, -13.45),
		"title": "Here", "text": "There is a hole in it. It is where people have put a finger to show where the house is.\n\nEverything else is in good condition. Nobody in the pictures has a face."},
	{"kind": "look", "id": "cone", "name": "The tiles", "say": "Look straight ahead", "sub": "One would expect a valley", "p": Vector3(0.0, 1.4, -21.3), "reach": 1.9, "toward": Vector3(0.0, 1.6, -21.6), "wide": 0.9, "view": 30.0,
		"title": "In the way", "text": "The roof of the Assembly, where the view would be. Nine Abbots have been asked whether it could be moved.\n\nOne can hear the hall from here. It is said that this is not a coincidence, and it is not said by the builders."},
	{"kind": "look", "id": "wall", "name": "The wall", "say": "Look at the wall", "sub": "Something large stood here", "p": Vector3(-11.8, 1.5, 3.0), "reach": 2.8, "toward": Vector3(-12.0, 1.6, 3.0), "wide": 1.8, "box": [-12.03, 0.10, 1.28, -11.985, 2.58, 4.72],
		"title": "Behind the bed", "text": "People walking through snow, in red and in yellow, and none of them looks round. It was painted from wall to wall.\n\nThis much of it was behind the head of a bed, where nobody has seen it. It is as good as new."},
	{"kind": "look", "id": "sandal", "name": "A pair of sandals", "say": "Look at the sandals", "p": Vector3(-6.85, 0.1, 3.75), "reach": 1.9, "toward": Vector3(-6.85, 0.05, 3.72),
		"title": "The right one", "text": "Reed, plaited twice. The left one would do for another year.\n\nThe right one is worn through, under the ball of the foot."},
	{"kind": "look", "id": "board", "name": "A floorboard", "say": "Look at the board", "sub": "It has been mended", "p": Vector3(-5.05, 0.0, 1.2), "reach": 2.0, "toward": Vector3(-5.05, 0.0, 1.2),
		"title": "One board", "text": "It has split, and somebody has let a key of wood in across the split. Then it split a hand farther on.\n\nThere are eleven keys, and one of them is brass. There are new boards in the barn."},
	{"kind": "look", "id": "gap", "name": "The glass", "say": "Look closely", "sub": "One piece is missing", "p": Vector3(5.35, 1.5, -0.4), "reach": 2.4, "toward": Vector3(5.35, 1.55, -0.5), "wide": 0.8, "box": [5.26, 1.53, -0.60, 5.44, 1.71, -0.50],
		"title": "Eight, and a place", "text": "Eight pieces in the whole room are gold. Each was set by an Abbot, by hand, on their last morning, and each is a little crooked.\n\nHere there is lime, smoothed with a thumb, and nothing in it."},
	{"kind": "look", "id": "keys", "name": "Forty keys", "say": "Look at the keys", "p": Vector3(-0.3, 1.6, 9.5), "reach": 2.4, "toward": Vector3(-0.3, 1.6, 9.45), "wide": 1.5,
		"title": "For every door in the house", "text": "Forty, on forty hooks. The bits are as sharp as on the day they were filed, and there is dust on every one.\n\nWho dusts the hooks is not known."},
	{"kind": "read", "id": "week", "name": "The week's visitors", "say": "Read the book", "p": Vector3(1.72, 1.1, 12.0), "reach": 2.0, "toward": Vector3(1.72, 1.06, 12.0),
		"title": "To see the Abbot", "text": "Manḍē | A man from Voth, about a well | waited two hours. It was not about a well.\nṬyūsḍē | Two sisters, who wished to be told which of them was right | went away together, after an hour. Were not told.\nVensḍē | The Prior | did not wait.\nTarsḍē | A crate | sent down.\nFiraiḍē | The same crate | sent up.\nSa'arḍē | A child, to ask whether it is true | was asked what. Is thinking about it.\nSanḍē | Nobody | the bench was sat on all the same."},
]
const HINTS := {}
const LINES := {"window": ["Hub"], "window2": ["Hub"], "window3": ["Hub"]}
