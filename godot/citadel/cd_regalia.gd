extends RefCounted
## WHAT BELONGS TO THE SULTAN (2026-12-24): the throne that is the body of the wall's peacock, the umbrella over it, the litter he is carried in (it docks
## into the throne from behind: he is never seen to arrive), the standards of the eight houses. As cd_parts.gd: each makes a part of the kit it is given and
## returns its name; its foot at the origin, its front +z.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const G := "gilt"
const EIGHT := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a box of joiner's work: a gilt edge round each face, `fill` in it, small arches along the front if `bays`
static func chest(p: Cd, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, body: String, fill: String, bays: int, side_bays := 0) -> void:
	p.bx(body, x0, y0, z0, x1, y1, z1, 0.0, "b")
	for f in 4:      # north, south, west, east
		var a := v2(x0 if f != 3 else x1, z0 if f != 1 else z1)
		var b := v2(x1 if f != 2 else x0, z1 if f != 0 else z0)
		var at := v2((x0 + x1) * 0.5 + [0.0, 0.0, -9.0, 9.0][f], (z0 + z1) * 0.5 + [-9.0, 9.0, 0.0, 0.0][f])
		var L := p.on_wall(a, b, at, y0)
		var H := y1 - y0
		var e := minf(0.035, H * 0.12)
		for q: Array in [[0.0, 0.0, L, e], [0.0, H - e, L, H], [0.0, e, e, H - e], [L - e, e, L, H - e]]:
			p.bx(G, q[0], q[1], -0.002, q[2], q[3], 0.014, 0.004, "n")
		var n := bays if f < 2 else side_bays
		if n <= 0:
			p.panel(fill, Vector3(e, e, 0.003), Vector3(L - e, e, 0.003), Vector3(L - e, H - e, 0.003), Vector3(e, H - e, 0.003), Vector3.BACK) if fill != "" else null
		else:
			var w := (L - e * 2.0) / n
			for j in n:
				var c := e + w * (j + 0.5)
				var o := Cd.moved(Cd.outline("persian", w * 0.72, H - e * 2.0 - 0.03, 6), v2(c, e + 0.012))
				p.plate(fill, o, 0.004, {"pic": false})
				p.mould(G, o, Cd.prof_rope(0.014, 0.010, 4), true)
				if j > 0:
					p.bx(G, e + w * j - 0.008, e, -0.002, e + w * j + 0.008, H - e, 0.012, 0.0, "ntb")
		p.pop()


## a tube whose picture is feathers: `n` of them round it wherever it is, smaller where it is thinner
static func feathered(p: Cd, key: String, pts: PackedVector3Array, r: Array, seg: int, n: int) -> void:
	var b := p.buf(key)
	var base := b.v.size()
	p.tube(key, pts, r, seg)
	var acc := 0.0
	for j in pts.size():
		if j > 0:
			acc += pts[j].distance_to(pts[j - 1]) / (TAU * 0.5 * (float(r[j]) + float(r[j - 1]))) * n
		for q in seg + 1:
			b.u[base + j * (seg + 1) + q] = Vector2(float(n) * q / seg, -acc)


## a peacock at rest, 1.65 m to its crest: cast in bronze, its train folded and laid out behind it (toward -z) 1.6 m
static func peacock(k: Cd, neck := "bron", wing := "bron.d") -> String:
	var nm := "peacock_%s_%s" % [neck, wing]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rim := "brass" if neck.begins_with("bron") else "gilt"      # (a casting, its edges rubbed bright)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, -0.41, 0)))
	# body, breast and neck are one line; the gold of the back runs into the blue of the breast behind a collar
	p.tube(neck, PackedVector3Array([Vector3(0, 0.98, -0.46), Vector3(0, 1.00, -0.36), Vector3(0, 1.03, -0.22), Vector3(0, 1.06, -0.08), Vector3(0, 1.09, 0.05), Vector3(0, 1.14, 0.16)]), [0.07, 0.14, 0.190, 0.212, 0.214, 0.204], 28, true)
	var line := PackedVector3Array()
	var rad: Array = []
	var key := [[1.14, 0.155, 0.206], [1.20, 0.250, 0.192], [1.28, 0.322, 0.168], [1.37, 0.358, 0.136], [1.46, 0.362, 0.106], [1.56, 0.338, 0.080], [1.67, 0.300, 0.062], [1.78, 0.280, 0.053], [1.88, 0.294, 0.050], [1.945, 0.330, 0.056], [1.978, 0.385, 0.064], [1.984, 0.435, 0.060], [1.974, 0.478, 0.044], [1.962, 0.505, 0.026]]
	for j in key.size() - 1:
		for t in 3:
			var f := t / 3.0
			line.append(Vector3(0, lerpf(key[j][0], key[j + 1][0], f), lerpf(key[j][1], key[j + 1][1], f)))
			rad.append(lerpf(key[j][2], key[j + 1][2], f))
	for pass_ in 2:      # (rounded off)
		var l2 := line.duplicate()
		for j in range(1, line.size() - 1):
			l2[j] = (line[j - 1] + line[j] * 2.0 + line[j + 1]) * 0.25
		line = l2
	line.append(Vector3(0, key[-1][0], key[-1][1]))
	rad.append(key[-1][2])
	feathered(p, neck, line, rad, 28, 20)
	p.tube(rim, PackedVector3Array([Vector3(0, 1.965, 0.495), Vector3(0, 1.955, 0.545), Vector3(0, 1.935, 0.585), Vector3(0, 1.915, 0.605)]), [0.030, 0.019, 0.009, 0.002], 12, true)
	for q: Array in [[1.150, 0.165, 0.214, 0.55], [1.60, 0.324, 0.080, 1.25], [1.645, 0.309, 0.074, 1.25]]:      # (collars)
		var ring_ := PackedVector3Array()
		for j in 33:
			var a := TAU * j / 32.0
			ring_.append(Vector3(cos(a) * q[2], q[0] + sin(a) * q[2] * cos(q[3]), q[1] - sin(a) * q[2] * sin(q[3])))
		p.tube(rim, ring_, 0.013, 8)
	for s: float in [-1.0, 1.0]:
		p.ball("obs", Vector3(s * 0.0545, 1.993, 0.434), 0.0095, 10)
		# a wing: three rows of feathers, gilt round enamel, laid on the flank
		for r in 3:
			for j in 5 - r:
				var t := (j + 0.5 * r) / 4.0
				var c := Vector3(s * (0.218 - 0.055 * absf(t - 0.42) - 0.012 * r), 1.20 - 0.085 * r - 0.05 * t, 0.17 - 0.50 * t)
				var bas := Basis(Vector3(0, -0.32, -0.95).normalized(), Vector3(s * 0.96, 0.24, -0.06).normalized(), Vector3.ZERO)
				bas.z = bas.x.cross(bas.y).normalized()
				bas.y = bas.z.cross(bas.x).normalized()
				p.push(Transform3D(bas * Basis.from_scale(Vector3(1.0, 0.24, 0.52)), c))
				p.ball(rim, Vector3.ZERO, 0.115, 14)
				p.ball(wing, Vector3(-0.01, 0.045, 0.0), 0.088, 14)
				p.pop()
		p.tube(rim, PackedVector3Array([Vector3(s * 0.10, 0.93, 0.0), Vector3(s * 0.115, 0.74, -0.05), Vector3(s * 0.115, 0.44, 0.02)]), [0.055, 0.028, 0.022], 10)
		for a: float in [-0.45, 0.0, 0.45, PI]:
			p.tube(rim, PackedVector3Array([Vector3(s * 0.115, 0.455, 0.02), Vector3(s * 0.115 + sin(a) * 0.06, 0.435, 0.02 + cos(a) * 0.06), Vector3(s * 0.115 + sin(a) * 0.12, 0.415, 0.02 + cos(a) * 0.12)]), [0.018, 0.014, 0.005], 8)
	for j in 7:      # the crest
		var a := (j - 3.0) * 0.21
		var tip := Vector3(sin(a) * 0.15, 2.045 + cos(a) * 0.115, 0.375 - 0.02 * absf(j - 3.0))
		p.tube(rim, PackedVector3Array([Vector3(0, 2.025, 0.385), tip]), 0.0045, 6)
		p.ball(wing, tip, 0.019, 10, 1.3)
	# the train: a fall of feathers, wide and flat, an eye at every tip
	var rows: Array = []
	for j in 13:
		var t := j / 12.0
		var row := PackedVector3Array()
		var w := lerpf(0.13, 0.40, pow(sin(minf(1.0, t * 1.18) * PI * 0.5), 1.3)) * (1.0 - 0.55 * smoothstep(0.84, 1.0, t))
		var y := lerpf(1.10, 0.60, smoothstep(0.0, 1.0, t)) + 0.03 * sin(t * PI)
		for i in 9:
			var u := i / 4.0 - 1.0
			row.append(Vector3(u * w, y - 0.16 * u * u * (0.5 + t * 0.5), -0.36 - 1.56 * t + 0.10 * u * u * t))
		rows.append(row)
	p.sheet(wing, rows, false, 1.0, true)
	for r in 7:
		var t := 0.16 + 0.80 * r / 6.0
		var n := 3 + (r % 2) if r < 2 else 5 - (r % 2)
		for i in n:
			var u := ((i + 0.5) / n * 2.0 - 1.0) * 0.86
			var fj := t * 12.0
			var ra: PackedVector3Array = rows[int(fj)]
			var rb: PackedVector3Array = rows[mini(12, int(fj) + 1)]
			var fi := (u + 1.0) * 4.0
			var pa := ra[int(fi)].lerp(ra[mini(8, int(fi) + 1)], fi - floorf(fi))
			var pb := rb[int(fi)].lerp(rb[mini(8, int(fi) + 1)], fi - floorf(fi))
			var c := pa.lerp(pb, fj - floorf(fj))
			var along := (pb - pa).normalized()
			var up := along.cross(Vector3(1, -0.45 * u, 0).normalized()).normalized()
			if up.y < 0.0:
				up = -up
			var sz := lerpf(0.055, 0.088, t)
			var bb := Basis(up.cross(along).normalized(), up, along)
			p.push(Transform3D(bb, c + up * 0.004))
			for q: Array in [[1.0, rim, 0.010], [0.80, wing, 0.016], [0.58, rim, 0.021], [0.34, "obs", 0.026]]:
				var out := PackedVector2Array()
				for a in 16:
					var th := TAU * a / 16.0
					out.append(v2(cos(th) * sz * q[0], sin(th) * sz * 1.35 * q[0] - sz * 0.25 * (1.0 - float(q[0]))))
				p.prism(q[1], out, 0.0, q[2], {"bot": false, "smooth": true})
			p.pop()
	p.pop()
	return nm


## where the thread runs over the crook at the throne's side
const GUIDE := Vector3(1.665, 1.76, 0.76)


## the throne: 4.3 wide, 3 deep, its seat at 1.0
static func throne(k: Cd) -> String:
	var nm := "throne"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var oct := PackedVector2Array([v2(-2.15, -1.55), v2(2.15, -1.55), v2(2.15, 0.75), v2(1.45, 1.45), v2(-1.45, 1.45), v2(-2.15, 0.75)])
	p.prism("laid.laz", Cd.inset(oct, 0.03), 0.0, 0.34, {"bot": false, "top": false})
	p.prism("cal", oct, 0.34, 0.40, {"bot": true})
	for j in 2:      # two low steps before it
		p.bx("cal", -0.95, 0.0, 1.40, 0.95, 0.27 - 0.13 * j, 1.72 + 0.30 * j, 0.0, "b")
	# the seat: a low broad box laid with mother of pearl, and round it an arcade cut out of a sheet of gold: eighteen arches in front, twelve at either end
	p.bx("nacre", -1.44, 0.40, -1.08, 1.44, 0.80, 0.84, 0.010, "b")
	for q: Array in [[Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.86)), 1.46, 18], [Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(1.46, 0, -0.12)), 0.98, 12], [Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-1.46, 0, -0.12)), 0.98, 12]]:
		var wide: float = q[1]
		var many: int = q[2]
		var step := wide * 2.0 / many
		p.push(q[0])
		var holes: Array = []
		for j in many:
			var arch := Cd.moved(Cd.outline("persian", step - 0.036, 0.262, 6), v2(-wide + step * (j + 0.5), 0.452))
			holes.append(arch)
			p.rule("goldm", Cd.up3(arch, 0.0), Cd.up3(arch, -0.019), -1.0, true)
		p.skin("goldm", -wide, wide, 0.40, 0.80, holes, 0.0)
		p.pop()
	for x: float in [-1.46, 1.46]:      # (at each of its corners a bud of jade in a cup of gold)
		for z: float in [-1.10, 0.86]:
			p.lathe_at(G, v2(x, z), PackedVector2Array([v2(0.040, 0.40), v2(0.040, 0.80), v2(0.058, 0.815), v2(0.058, 0.830), v2(0.030, 0.842), v2(0.036, 0.875), v2(0.052, 0.905), v2(0.044, 0.912)]), 14)
			p.lathe_at("giv.j", v2(x, z), PackedVector2Array([v2(0.044, 0.906), v2(0.056, 0.945), v2(0.046, 0.990), v2(0.018, 1.035), v2(0.0, 1.052)]), 14)
	p.sweep(G, Cd.rect2(-1.46, -1.10, 1.46, 0.86), PackedVector2Array([v2(0.0, -0.012), v2(0.010, -0.008), v2(0.010, 0.004), v2(0.0, 0.008)]), 0.80, {"closed": true})
	# on it plain white felt, as they sat on the high plain, and a bank of cushions in every silk but the red one
	p.put_flat(Parts.cushion(k, "felt.w", 2.80, 1.86, 0.20, "felt.w"), Transform3D(Basis.IDENTITY, Vector3(0, 0.80, -0.12)), k)
	p.put_flat(Parts.bolster(k, "br.gold", 0.20, 2.5, "br.gold"), Transform3D(Basis.IDENTITY, Vector3(0, 1.17, -0.80)), k)
	for q: Array in [["da.#0f5c68", -0.60, 0.86, -0.56, 0.10], ["br.purp", 0.50, 0.92, -0.58, -0.08], ["da.#a8741f", -0.04, 0.56, -0.36, 0.22]]:
		p.put_flat(Parts.cushion(k, q[0], q[2], q[2] * 0.80, 0.22, "wo.#3a2c1c"), Transform3D(Basis(Vector3.UP, q[4]) * Basis(Vector3.RIGHT, 1.08), Vector3(q[1], 0.98 + 0.28 * float(q[2]), q[3])), k)
	# THE BACK: the floor's strings go on here as rods of gold. They stand out from a hoop round the head of whoever sits there, in three ranks, each with a drop
	# of black glass at its end: the train on the wall behind, once more, and in the round. Under the hoop there is room for one who comes from behind
	var hub := Vector3(0.0, 1.90, -1.30)
	var hoop := PackedVector3Array()
	for j in 41:
		var a := lerpf(-0.34, PI + 0.34, j / 40.0)
		hoop.append(hub + Vector3(cos(a), sin(a), 0.0) * 1.02)
	p.tube(G, hoop, 0.022, 12, true)
	for s: float in [-1.0, 1.0]:
		p.tube(G, PackedVector3Array([hoop[0 if s > 0.0 else 40], Vector3(s * 1.02, 1.10, -1.30), Vector3(s * 1.02, 0.40, -1.30)]), 0.022, 12, true)
		p.lathe_at(G, v2(s * 1.02, -1.30), PackedVector2Array([v2(0.075, 0.40), v2(0.075, 0.415), v2(0.030, 0.45), v2(0.024, 0.50)]), 18)
	const RODS := 73
	for j in RODS:
		var a := lerpf(0.06, PI - 0.06, j / float(RODS - 1))
		var far: float = [2.86, 2.30, 2.60, 2.30][j % 4]
		var d := Vector3(cos(a), sin(a), 0.0)
		var z: float = [0.0, 0.045, 0.022, 0.045][j % 4]
		var tip := hub + d * far + Vector3(0, 0, z)
		p.tube(G, PackedVector3Array([hub + d * 1.02, hub + d * 1.30 + Vector3(0, 0, z), tip]), [0.0105, 0.0090, 0.0060], 7)
		p.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), tip + d * 0.075))
		p.push(Transform3D(Basis.from_scale(Vector3(0.042, 0.080, 0.014)), Vector3.ZERO))
		p.ball("obs", Vector3.ZERO, 1.0, 14)
		p.pop()
		var rim := PackedVector3Array()
		for i in 21:
			rim.append(Vector3(sin(TAU * i / 20.0) * 0.043, cos(TAU * i / 20.0) * 0.081, 0.0))
		p.tube(G, rim, 0.0050, 6)
		p.pop()
	# the crook the thread runs over, by the right hand
	p.tube("bron", PackedVector3Array([Vector3(1.74, 0.40, 0.62), Vector3(1.74, 1.40, 0.62), Vector3(1.735, 1.62, 0.64), Vector3(1.70, 1.74, 0.69), GUIDE + Vector3(0, 0.03, 0)]), [0.020, 0.016, 0.014, 0.012, 0.009], 10, true)
	p.lathe_at("bron", v2(1.74, 0.62), PackedVector2Array([v2(0.09, 0.40), v2(0.09, 0.42), v2(0.03, 0.46), v2(0.022, 0.52)]), 18)
	var ring_ := PackedVector3Array()
	for i in 17:
		ring_.append(GUIDE + Vector3(0.0, cos(TAU * i / 16.0) * 0.028, sin(TAU * i / 16.0) * 0.028))
	p.tube("bron", ring_, 0.0055, 6)
	p.sol_box(-2.15, 0.0, -1.55, 2.15, 0.40, 1.42)
	p.sol_box(-1.5, 0.40, -1.15, 1.5, 0.95, 0.90)
	for s: float in [-1.0, 1.0]:
		p.sol_cyl(Vector3(s * 1.02, 0.40, -1.30), 0.06, 1.5)
	return nm


## the umbrella: hung from above by its gilt finial (at y = 0; its rim is 2.3 m under that), sixteen gores of silk, a valance and tassels
static func umbrella(k: Cd, r := 1.55, a := "sk.cr", b := "sk.go") -> String:
	var nm := "umbrella_%d_%s" % [int(r * 100), a]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var y0 := -2.3
	var h := 1.55
	var prof := Cd.dome_prof("onion", r, h, 16)
	p.dome([a, b], Vector3(0, y0, 0), prof, 16, {"per": 5, "lobe": 0.035})
	p.dome([b, a], Vector3(0, y0, 0), prof, 16, {"per": 4, "inward": true})
	for t in 2:
		var rr := r * (1.0 if t == 0 else 0.99)
		p.lathe(G, PackedVector2Array([v2(rr - 0.02, y0 - 0.05), v2(rr + 0.03, y0 - 0.045), v2(rr + 0.045, y0 - 0.01), v2(rr + 0.03, y0 + 0.03), v2(rr - 0.02, y0 + 0.035)]), 64)
	var n := 48      # the valance: tongues in two colours, a tassel between
	for j in n:
		var a0 := TAU * j / n
		var a1 := TAU * (j + 1) / n
		var am := (a0 + a1) * 0.5
		var out := func(an: float, y: float) -> Vector3: return Vector3(cos(an) * r, y, sin(an) * r)
		for s: float in [1.0, -1.0]:
			var nn := Vector3(cos(am), 0, sin(am)) * s
			var key: String = a if j % 2 == 0 else b
			p.quad(key, out.call(a0, y0 - 0.20), out.call(a1, y0 - 0.20), out.call(a1, y0 - 0.03), out.call(a0, y0 - 0.03), nn)
			p.quad(key, out.call(am, y0 - 0.32), out.call(am, y0 - 0.32), out.call(a1, y0 - 0.20), out.call(a0, y0 - 0.20), nn)
		if j % 2 == 0:
			Parts.tassel(p, "vt.nv", out.call(a0, y0 - 0.17), 1.5)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, y0 + h, 0)))
	p.lathe(G, PackedVector2Array([v2(0.16, -0.06), v2(0.19, 0.0), v2(0.10, 0.06), v2(0.05, 0.14), v2(0.12, 0.24), v2(0.13, 0.30), v2(0.05, 0.40), v2(0.03, 0.50), v2(0.0, 0.75)]), 24)
	p.pop()
	return nm


## a litter for a very heavy man: a couch 2.6 by 1.6 on two poles, a canopy on four posts, curtains tied back; 5.4 m from pole end to pole end (z)
static func litter(k: Cd) -> String:
	var nm := "litter"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for x: float in [-0.95, 0.95]:
		p.tube("wal", PackedVector3Array([Vector3(x, 0.52, -2.55), Vector3(x, 0.52, 2.55)]), 0.052, 14, true)
		for z: float in [-2.6, 2.6]:
			p.lathe_z("bron", Vector3(x, 0.52, z - 0.05), 0.066, 0.10, 16)
		for z: float in [-1.75, -1.35, 1.35, 1.75]:
			p.lathe_z("bron", Vector3(x, 0.52, z), 0.060, 0.05, 16)
	chest(p, -0.92, 0.30, -1.25, 0.92, 0.66, 1.25, "lq.#0f0c0b", "lq.#0f0c0b", 0, 0)
	for x: float in [-0.86, 0.86]:
		for z: float in [-1.19, 1.19]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0.0, z)))
			p.lathe(G, PackedVector2Array([v2(0.0, 0.0), v2(0.055, 0.0), v2(0.065, 0.04), v2(0.04, 0.10), v2(0.035, 0.24), v2(0.05, 0.30)]), 14)
			p.pop()
			p.tube("wal", PackedVector3Array([Vector3(x, 0.64, z), Vector3(x, 2.22, z)]), 0.026, 12)
			for y: float in [0.80, 1.5, 2.12]:
				p.ball("bron", Vector3(x, y, z), 0.036, 12, 0.7)
	p.put_flat(Parts.cushion(k, "felt.w", 1.76, 2.42, 0.22, "felt.w"), Transform3D(Basis.IDENTITY, Vector3(0, 0.65, 0)), k)
	for q: Array in [["vt.#141a1c", 0.0, 0.80, -0.90, 0.0], ["da.#262220", -0.5, 0.58, -0.80, 0.3], ["da.#14302f", 0.5, 0.58, -0.80, -0.3]]:
		p.put_flat(Parts.cushion(k, q[0], q[2], q[2] * 0.86, 0.22, "wo.#1d1a17"), Transform3D(Basis(Vector3.UP, q[4]) * Basis(Vector3.RIGHT, 1.05), Vector3(q[1], 0.84 + 0.30 * float(q[2]), q[3])), k)
	# the canopy: a hipped roof with a lift at its eaves, silk above, a fringe
	var eave := PackedVector2Array([v2(-1.08, -1.42), v2(1.08, -1.42), v2(1.08, 1.42), v2(-1.08, 1.42)])
	p.loft("le.#1d1611", [[eave, 2.26], [Cd.scaled(eave, 0.80), 2.36], [Cd.scaled(eave, 0.52), 2.54], [Cd.scaled(eave, 0.26), 2.80], [Cd.scaled(eave, 0.10), 2.98]], false, {"top": true})
	p.flat("sk.#8f7b55", eave, 2.258, false)
	p.sweep(G, eave, PackedVector2Array([v2(0.0, -0.05), v2(0.03, -0.04), v2(0.03, 0.02), v2(0.0, 0.03)]), 2.26, {"closed": true})
	for q in 4:
		p.tube(G, PackedVector3Array([Vector3(eave[q].x, 2.27, eave[q].y), Vector3(eave[q].x * 0.80, 2.37, eave[q].y * 0.80), Vector3(eave[q].x * 0.52, 2.55, eave[q].y * 0.52), Vector3(eave[q].x * 0.26, 2.81, eave[q].y * 0.26), Vector3(0, 3.0, 0)]), 0.020, 8)
		Parts.tassel(p, "vt.#2b241c", Vector3(eave[q].x, 2.22, eave[q].y), 1.8)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 2.96, 0)))
	p.lathe(G, PackedVector2Array([v2(0.13, 0.0), v2(0.14, 0.02), v2(0.05, 0.06), v2(0.022, 0.14), v2(0.015, 0.34), v2(0.0, 0.40)]), 20)
	p.pop()
	for x: float in [-0.86, 0.86]:      # (its curtains, gathered at the posts)
		for z: float in [-1.19, 1.19]:
			var pts := PackedVector3Array()
			var rr := []
			for j in 9:
				var t := j / 8.0
				pts.append(Vector3(x - signf(x) * 0.04, 2.24 - 1.40 * t, z - signf(z) * (0.10 + 0.05 * sin(t * PI))))
				rr.append(0.10 - 0.055 * exp(-pow((t - 0.66) * 6.0, 2.0)) + 0.012 * sin(t * 9.0))
			p.tube("sk.#a08f6c", pts, rr, 14, true)
			p.ball(G, pts[5], 0.052, 12, 0.5)
	p.sol_box(-1.0, 0.0, -1.35, 1.0, 1.05, 1.35)
	return nm


## THE CHAIR HE IS CARRIED IN ALL THE WEEK: a broad low seat of black walnut between two poles, its back a lattice, open in front, so that he steps out between the poles' ends.
## As it stands on the floor: its seat .48 high, the poles .78 (POLE) over the floor at x -.62 and .62, 1.47 to either side; on four men's shoulders it hangs .80 (cd_sim_chair.gd LIFT) higher
const POLE := Vector2(0.62, 0.78)
static func chair(k: Cd) -> String:
	var nm := "carried_chair"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	const W := "wal"
	const LEATHER := "le.#2a1713"
	for s: float in [-1.0, 1.0]:
		var x := s * POLE.x
		p.tube(W, PackedVector3Array([Vector3(x, POLE.y, -1.44), Vector3(x, POLE.y, 1.44)]), 0.034, 14)
		for z: float in [-1.0, 1.0]:
			p.lathe_z("bron", Vector3(x, POLE.y, z * 1.455), 0.040, 0.05, 16, true)
			p.lathe_z("bron", Vector3(x, POLE.y, z * 1.40), 0.038, 0.012, 16)
			p.lathe_z("bron", Vector3(x, POLE.y, z * 0.66), 0.041, 0.035, 16)
			# what holds the seat to them: a flat iron down from the pole, and a stay
			p.bx("iron", x - 0.008 - s * 0.02, 0.33, z * 0.44 - 0.024, x + 0.008 - s * 0.02, POLE.y, z * 0.44 + 0.024, 0.0, "tb")
			p.lathe_z("iron", Vector3(x, POLE.y, z * 0.44), 0.043, 0.048, 16)
			p.tube("iron", PackedVector3Array([Vector3(x - s * 0.02, 0.40, z * 0.40), Vector3(x - s * 0.01, 0.62, z * 0.52), Vector3(x, POLE.y - 0.03, z * 0.62)]), 0.009, 6)
			p.push(Transform3D(Basis.IDENTITY, Vector3(s * 0.49, 0.0, z * 0.42)))
			p.lathe("bron", PackedVector2Array([v2(0.0, 0.0), v2(0.036, 0.0), v2(0.040, 0.012), v2(0.030, 0.05)]), 14)
			p.lathe(W, PackedVector2Array([v2(0.027, 0.045), v2(0.024, 0.10), v2(0.036, 0.16), v2(0.040, 0.21), v2(0.030, 0.25), v2(0.044, 0.31)]), 14)
			p.pop()
		# where his arm lies: leather rolled round the pole, sewn beneath
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, POLE.y + 0.012, 0.0)))
		p.lathe(LEATHER, PackedVector2Array([v2(0.036, -0.36), v2(0.056, -0.345), v2(0.061, -0.20), v2(0.059, 0.05), v2(0.062, 0.24), v2(0.056, 0.345), v2(0.036, 0.36)]), 16)
		p.pop()
	# the seat: a frame with a worn line of gold, boards under it (from the street that is what one sees of him)
	chest(p, -0.56, 0.30, -0.50, 0.56, 0.405, 0.50, W, "", 0, 0)
	p.put_flat(Parts.cushion(k, "vt.#3f1a17", 1.02, 0.92, 0.13, "wo.#1d1a17"), Transform3D(Basis.IDENTITY, Vector3(0, 0.40, 0.02)), k)
	# its back: a pointed arch of lattice in a frame, leaning a little, taller than his head; felt behind his shoulders
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.13), Vector3(0, 0.40, -0.47)))
	var hole := Cd.moved(Cd.outline("persian", 0.88, 0.99, 14), v2(0.0, 0.055))
	p.plate("ja.k", hole, 0.0, {"back": true})
	p.mould(W, hole, PackedVector2Array([v2(-0.004, -0.022), v2(-0.004, 0.022), v2(0.012, 0.028), v2(0.060, 0.028), v2(0.080, 0.014), v2(0.080, -0.014), v2(0.060, -0.028), v2(0.012, -0.028), v2(-0.004, -0.022)]), true)
	p.mould(G, hole, PackedVector2Array([v2(0.030, 0.026), v2(0.034, 0.031), v2(0.042, 0.031), v2(0.046, 0.026)]), true)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.12, 0)))
	p.lathe("bron", PackedVector2Array([v2(0.030, -0.02), v2(0.034, 0.01), v2(0.014, 0.03), v2(0.012, 0.06), v2(0.020, 0.075), v2(0.0, 0.11)]), 14)
	p.pop()
	p.pop()
	p.put_flat(Parts.cushion(k, "vt.#3f1a17", 0.78, 0.52, 0.17, "wo.#1d1a17"), Transform3D(Basis(Vector3.RIGHT, 1.42), Vector3(0.0, 0.86, -0.42)), k)
	# where his feet rest: a sloping board with a lip, on two irons
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.20), Vector3(0, 0.125, 0.72)))
	p.bx(W, -0.40, -0.016, -0.17, 0.40, 0.012, 0.17, 0.005)
	p.bx(LEATHER, -0.36, 0.010, -0.14, 0.36, 0.020, 0.13, 0.004, "b")
	p.bx(G, -0.40, 0.010, 0.155, 0.40, 0.030, 0.170, 0.003, "b")
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.tube("iron", PackedVector3Array([Vector3(s * 0.34, 0.335, 0.47), Vector3(s * 0.35, 0.30, 0.56), Vector3(s * 0.35, 0.17, 0.62), Vector3(s * 0.35, 0.095, 0.80)]), 0.011, 8, true)
	# a cloth round the seat's foot, as deep as a hand, so that nobody below looks at the boards
	for q: Array in [[Vector3(-0.565, 0.315, -0.505), Vector3(-0.565, 0.315, 0.505)], [Vector3(0.565, 0.315, 0.505), Vector3(0.565, 0.315, -0.505)], [Vector3(0.565, 0.315, -0.505), Vector3(-0.565, 0.315, -0.505)]]:
		var a: Vector3 = q[0]
		var b: Vector3 = q[1]
		var n := Vector3(b.z - a.z, 0, a.x - b.x).normalized()
		n = n if n.dot(Vector3((a.x + b.x), 0, (a.z + b.z))) > 0.0 else -n
		Parts.cloth(p, "wo.#3a1815", a.distance_to(b), 0.13, 26, 3, func(u: float, v: float) -> Vector3:
			return a.lerp(b, u) + n * (0.006 + 0.012 * v * sin(u * 40.0)) - Vector3(0, v * (0.125 + 0.006 * sin(u * 23.0)), 0), true, true)
	p.settle()
	return nm


## a standard: a wheel on a pole 3.7 m high in a stone foot, a long tongue of silk in one of the eight colours, a horse's tail under the wheel
## (`silk`: what its tongue is of)
static func standard(k: Cd, hue: String, h := 3.7, silk := "da.#2a211c") -> String:
	var nm := "standard_%s_%d" % [hue, int(h * 10)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("noir", PackedVector2Array([v2(0.24, 0.0), v2(0.25, 0.04), v2(0.20, 0.10), v2(0.19, 0.24), v2(0.12, 0.30)]), 24)
	p.lathe(G, PackedVector2Array([v2(0.13, 0.27), v2(0.14, 0.31), v2(0.06, 0.36), v2(0.045, 0.42)]), 20)
	p.lathe("lq.bk", PackedVector2Array([v2(0.030, 0.38), v2(0.030, h - 0.72)]), 14)
	p.lathe("lq." + hue, PackedVector2Array([v2(0.0305, h - 0.86), v2(0.034, h - 0.855), v2(0.034, h - 0.765), v2(0.0305, h - 0.76)]), 14)      # (which of the eight it is: a ring a hand high)
	for t in 5:
		p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.62 + (h - 1.7) * t / 4.0, 0)))
		p.lathe(G, PackedVector2Array([v2(0.030, -0.03), v2(0.045, -0.015), v2(0.045, 0.015), v2(0.030, 0.03)]), 14)
		p.pop()
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, h - 0.72, 0)))
	p.lathe(G, PackedVector2Array([v2(0.030, 0.0), v2(0.085, 0.03), v2(0.10, 0.07), v2(0.04, 0.12), v2(0.028, 0.34)]), 18)
	p.pop()
	p.put_flat(k.wheel_part(G, 8, 0.16), Transform3D(Basis.from_scale(Vector3(0.24, 0.24, 0.20)), Vector3(0, h - 0.22, -0.016)), k)
	p.put_flat(k.wheel_part(G, 8, 0.16), Transform3D(Basis.from_scale(Vector3(-0.24, 0.24, -0.20)), Vector3(0, h - 0.22, 0.016)), k)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, h + 0.01, 0)))
	p.lathe(G, PackedVector2Array([v2(0.0, 0.0), v2(0.03, 0.02), v2(0.045, 0.07), v2(0.015, 0.14), v2(0.0, 0.22)]), 14)
	p.pop()
	for j in 44:      # (the tail: a horse's, black)
		var a := TAU * j / 44.0 + 0.3 * sin(j * 2.7)
		var o := 0.60 + 0.40 * absf(sin(j * 1.9))
		var foot := h - 1.20 - 0.10 * absf(sin(j * 3.3))
		p.tube("hair", PackedVector3Array([Vector3(cos(a) * 0.050, h - 0.655, sin(a) * 0.050), Vector3(cos(a) * 0.092 * o, h - 0.74, sin(a) * 0.092 * o), Vector3(cos(a) * 0.082 * o, h - 0.96, sin(a) * 0.082 * o), Vector3(cos(a + 0.2) * 0.060 * o, foot, sin(a + 0.2) * 0.060 * o)]), [0.006, 0.010, 0.009, 0.002], 5)
	# the tongue: hung from a short yard, split at its foot
	p.tube("bron", PackedVector3Array([Vector3(-0.30, h - 1.22, 0.05), Vector3(0.30, h - 1.22, 0.05)]), 0.010, 8, true)
	for s: float in [-1.0, 1.0]:
		p.ball("bron", Vector3(s * 0.31, h - 1.22, 0.05), 0.018, 10)
		Parts.cloth(p, silk, 0.27, h - 2.35, 4, 14, func(u: float, v: float) -> Vector3:
			var x := (u if s > 0.0 else u - 1.0) * 0.27 * (1.0 - 0.75 * maxf(0.0, v - 0.72) / 0.28 * (1.0 - u if s < 0.0 else u))
			return Vector3(x, h - 1.23 - v * (h - 2.35), 0.056 + 0.026 * (1.0 + sin(v * 7.0 + x * 9.0)) * v), true, true)      # (never nearer to the pole than its rings are thick)
	p.sol_cyl(Vector3.ZERO, 0.22, h)
	return nm


## one plate of a lamellar coat, 4.6 by 7 cm, hung by its head at the origin, facing +z
static func _plate(k: Cd, key: String) -> String:
	var nm := "lam_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var l := PackedVector2Array([Vector2(-0.022, -0.052), Vector2(-0.022, 0.0), Vector2(0.022, 0.0), Vector2(0.022, -0.052), Vector2(0.012, -0.068), Vector2(-0.012, -0.068)])
	p.plate(key, l, 0.006)
	for j in l.size():
		var a := l[j]
		var b := l[(j + 1) % l.size()]
		var n := Vector2(-(b - a).y, (b - a).x).normalized()
		p.quad(key, Vector3(a.x, a.y, -0.002), Vector3(b.x, b.y, -0.002), Vector3(b.x, b.y, 0.006), Vector3(a.x, a.y, 0.006), Vector3(n.x, n.y, 0))
	p.bx("vt.go", -0.004, -0.024, 0.006, 0.004, -0.008, 0.009, 0.0, "n")      # (its lacing)
	return nm


## a coat of lacquered plates on its stand, a round mirror on the breast, a steel cap with a mail curtain and a horsetail: 1.95 m
static func armour(k: Cd, hue := "cr", trim := "gilt") -> String:
	var nm := "armour_%s_%s" % [hue, trim]
	if k.has_part(nm):
		return nm
	var pl := _plate(k, "lq." + hue)
	var pg := _plate(k, trim)
	var p := k.piece(nm)
	p.bx("maho", -0.30, 0.0, -0.045, 0.30, 0.07, 0.045, 0.01)
	p.bx("maho", -0.045, 0.0, -0.26, 0.045, 0.06, 0.26, 0.01)
	p.bx("maho", -0.032, 0.05, -0.032, 0.032, 1.60, 0.032, 0.004)
	p.tube("maho", PackedVector3Array([Vector3(-0.25, 1.40, 0), Vector3(0, 1.45, 0), Vector3(0.25, 1.40, 0)]), 0.024, 8, true)
	# the body under it, in quilted silk
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.66)), Vector3.ZERO))
	p.lathe("vt.bk", PackedVector2Array([Vector2(0.285, 0.50), Vector2(0.255, 0.74), Vector2(0.185, 0.96), Vector2(0.205, 1.18), Vector2(0.215, 1.34), Vector2(0.15, 1.45), Vector2(0.075, 1.50), Vector2(0.075, 1.56)]), 28)
	p.pop()
	var ring := func(y: float, rx: float, key: String, lean: float, from: float, to: float) -> void:
		var n := maxi(4, roundi(rx * (to - from) * 0.86 / 0.043))
		for j in n:
			var a := from + (to - from) * (j + 0.5) / n
			var c := Vector3(cos(a) * rx, y, sin(a) * rx * 0.66)
			var o := Vector3(cos(a) * 0.66, 0, sin(a)).normalized()
			p.put_flat(key, Transform3D(Basis(Vector3.UP.cross(o).normalized(), Vector3.UP, o) * Basis(Vector3.RIGHT, -lean), c), k)
	for j in 7:      # the skirt, split before and behind
		var t := j / 6.0
		for s2: float in [0.0, PI]:
			ring.call(0.92 - 0.058 * j, lerpf(0.205, 0.31, t), pg if j == 6 else pl, 0.20, s2 - PI * 0.5 + 0.13, s2 + PI * 0.5 - 0.13)
	for j in 7:      # the coat, cut away under the arms from the fourth row up
		var y := 0.985 + 0.056 * j
		var rx := lerpf(0.198, 0.228, minf(1.0, j / 5.0))
		if j < 4:
			ring.call(y, rx, pl, 0.05, 0.0, TAU)
		else:
			for s2: float in [PI * 0.5, PI * 1.5]:
				ring.call(y, rx, pl, 0.03, s2 - 0.86, s2 + 0.86)
	p.push(Transform3D(Basis.from_scale(Vector3(1, 1, 0.68)), Vector3.ZERO))
	p.lathe("vt.go", PackedVector2Array([Vector2(0.200, 0.905), Vector2(0.222, 0.915), Vector2(0.222, 0.955), Vector2(0.200, 0.965)]), 28)
	p.pop()
	for s: float in [-1.0, 1.0]:      # the shoulders
		for j in 5:
			var t := j / 4.0
			for q in 6:
				var v := (q - 2.5) * 0.043
				var a := lerpf(0.35, 1.35, t)
				var c := Vector3(s * (0.13 + 0.17 * sin(a)), 1.33 + 0.15 * cos(a), v)
				var out := Vector3(s * sin(a), cos(a), 0).normalized()
				var up := Vector3(-s * cos(a), sin(a), 0)
				p.put_flat(pg if j == 4 else pl, Transform3D(Basis(up.cross(out), up, out), c + out * 0.018), k)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.18, 0.172)))
	p.lathe_z(trim, Vector3.ZERO, 0.098, 0.016, 32)
	p.lathe_z("silv", Vector3(0, 0, 0.010), 0.082, 0.012, 32)
	p.pop()
	# the cap
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.62, 0)))
	p.lathe("iron", PackedVector2Array([Vector2(0.125, 0.0), Vector2(0.128, 0.05), Vector2(0.112, 0.11), Vector2(0.070, 0.165), Vector2(0.026, 0.20), Vector2(0.012, 0.235), Vector2(0.0, 0.24)]), 28)
	p.lathe(trim, PackedVector2Array([Vector2(0.126, -0.012), Vector2(0.136, 0.0), Vector2(0.136, 0.026), Vector2(0.127, 0.036)]), 28)
	for j in 8:
		var a := TAU * j / 8.0
		p.tube(trim, PackedVector3Array([Vector3(cos(a) * 0.128, 0.035, sin(a) * 0.128), Vector3(cos(a) * 0.113, 0.11, sin(a) * 0.113), Vector3(cos(a) * 0.071, 0.166, sin(a) * 0.071), Vector3(cos(a) * 0.026, 0.201, sin(a) * 0.026)]), 0.0045, 5)
	p.lathe("mail", PackedVector2Array([Vector2(0.118, -0.005), Vector2(0.132, -0.07), Vector2(0.158, -0.15)]), 28, 0.0 - PI * 1.5 + 0.55, PI * 0.5 - 0.55 + 0.0, false)
	p.lathe(trim, PackedVector2Array([Vector2(0.0, 0.235), Vector2(0.016, 0.24), Vector2(0.016, 0.275), Vector2(0.0, 0.28)]), 12)
	p.tube("vt." + hue, PackedVector3Array([Vector3(0, 0.27, 0), Vector3(0, 0.33, -0.02), Vector3(0, 0.31, -0.09), Vector3(0, 0.20, -0.15), Vector3(0, 0.07, -0.17)]), [0.008, 0.026, 0.034, 0.026, 0.005], 10, true)
	p.pop()
	return nm


## a sword 0.92 m long, its point at the origin's far end (+y), flat to z
static func sword(k: Cd) -> String:
	var nm := "sword"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var edge := PackedVector2Array([Vector2(-0.021, 0.16), Vector2(-0.024, 0.50), Vector2(-0.006, 0.80), Vector2(0.030, 0.92), Vector2(0.028, 0.74), Vector2(0.018, 0.50), Vector2(0.017, 0.16)])
	for s: float in [-1.0, 1.0]:
		var mid := PackedVector3Array([Vector3(-0.002, 0.16, s * 0.004), Vector3(-0.003, 0.50, s * 0.004), Vector3(0.011, 0.77, s * 0.003), Vector3(0.030, 0.92, 0)])
		p.face("silv", PackedVector3Array([Vector3(edge[0].x, edge[0].y, 0), Vector3(edge[1].x, edge[1].y, 0), mid[1], mid[0]]), Vector3(-0.2, 0, s))
		p.face("silv", PackedVector3Array([Vector3(edge[1].x, edge[1].y, 0), Vector3(edge[2].x, edge[2].y, 0), mid[2], mid[1]]), Vector3(-0.2, 0, s))
		p.face("silv", PackedVector3Array([Vector3(edge[2].x, edge[2].y, 0), mid[3], mid[2]]), Vector3(-0.2, 0, s))
		p.face("silv", PackedVector3Array([mid[0], mid[1], Vector3(edge[5].x, edge[5].y, 0), Vector3(edge[6].x, edge[6].y, 0)]), Vector3(0.2, 0, s))
		p.face("silv", PackedVector3Array([mid[1], mid[2], Vector3(edge[4].x, edge[4].y, 0), Vector3(edge[5].x, edge[5].y, 0)]), Vector3(0.2, 0, s))
		p.face("silv", PackedVector3Array([mid[2], mid[3], Vector3(edge[4].x, edge[4].y, 0)]), Vector3(0.2, 0, s))
	p.tube("gilt", PackedVector3Array([Vector3(-0.065, 0.165, 0), Vector3(0, 0.155, 0), Vector3(0.065, 0.165, 0)]), [0.007, 0.012, 0.007], 8, true)
	p.tube("lq.bk", PackedVector3Array([Vector3(0, 0.15, 0), Vector3(-0.006, 0.09, 0), Vector3(0.004, 0.03, 0)]), 0.013, 8, true)
	p.ball("gilt", Vector3(0.006, 0.018, 0), 0.020, 10, 0.8)
	return nm


## a rose of swords on a wall, points out, round a boss: n of them, r from the middle to their hilts' ends... the origin its middle
static func rose(k: Cd, n: int, r := 1.0) -> String:
	var nm := "rose_%d_%d" % [n, roundi(r * 100)]
	if k.has_part(nm):
		return nm
	var sw := sword(k)
	var p := k.piece(nm)
	p.lathe_z("vt.bk", Vector3(0, 0, 0.006), r * 1.05, 0.02, 48)
	for j in n:
		var a := TAU * j / n
		var s := r * 0.80 / 0.92
		p.put_flat(sw, Transform3D(Basis(Vector3.BACK, a).scaled(Vector3.ONE * s), Vector3(-sin(a) * r * 0.24, cos(a) * r * 0.24, 0.035 + 0.010 * (j % 2))), k)
	p.lathe_z("gilt", Vector3(0, 0, 0.045), r * 0.27, 0.05, 36)
	p.lathe_z("lq.cr", Vector3(0, 0, 0.072), r * 0.21, 0.03, 32)
	p.push(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * r * 0.19), Vector3(0, 0, 0.09)))
	p.pop()
	p.put_flat(k.wheel_part("gilt", 8, 0.10), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * r * 0.19), Vector3(0, 0, 0.095)), k)
	return nm
