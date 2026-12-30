extends RefCounted
## WHAT THE HOUSE OF KOLARIJI KEEPS IN ITS HALL (LORE.md 6.13, "History"; PLAN.md, "The house of Kolariji"). Nothing here is explained by anybody.
## The STONE in the dais' floor, older than the hall, with its nine holes: in eight stand the poles of the eight Orders, and the ninth, in the middle, has been stopped with lead.
## The CHAIR of the kings of Gihon, at the foot of the steps, on the throne's right hand, at which the usher asks three times every Mandē. The six KINGS of Gihon, or what was found of them, in the six golden niches beside
## the throne. By the threads a TAG of horn at the head of every reign, with as many nails in it as reigns there have been. And the last book of the ninth.
## In the hall's axes (cd_z_decree.gd).
const Cd := preload("res://citadel/cd_kit.gd")

const DAIS := 0.9
const DZ := 13.2
const POLES := DZ + 0.72       # the row the standards stand in
const CHAIR := Vector3(1.78, 0.0, 10.62)      # on the throne's right hand, beside the water


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


# ------------------------------------------------------------------ the stone with the nine holes
## a long sill of old basalt let into the black floor, its edges hollowed, a ring worn round every hole; `places`: where the eight poles stand (x)
static func stone(k: Cd, places: Array) -> void:
	var y := DAIS
	var rim := PackedVector2Array()      # (nobody has cut its edges anew: they run a finger's breadth in and out)
	for j in 41:
		var x := lerpf(-9.62, 9.62, j / 40.0)
		rim.append(v2(x, POLES - 0.40 + 0.013 * sin(x * 2.3) + 0.008 * sin(x * 6.1 + 1.0)))
	for j in 41:
		var x := lerpf(9.62, -9.62, j / 40.0)
		rim.append(v2(x, POLES + 0.40 + 0.012 * sin(x * 1.9 + 2.0) + 0.009 * sin(x * 5.3)))
	k.flat("old.p", rim, y + 0.005)
	for j in rim.size():
		var a := rim[j]
		var b := rim[(j + 1) % rim.size()]
		var n := v2(b.y - a.y, a.x - b.x).normalized()
		k.quad("old.p", Vector3(a.x, y, a.y) + Vector3(n.x, 0, n.y) * 0.006, Vector3(b.x, y, b.y) + Vector3(n.x, 0, n.y) * 0.006, Vector3(b.x, y + 0.005, b.y), Vector3(a.x, y + 0.005, a.y), Vector3(n.x, 1.0, n.y).normalized())
	for x: float in places + [0.0]:      # (what eight hundred years of being turned a little, every Mandē, have done to a stone)
		k.band("old.k", Cd.ring(40, 0.200, v2(x, POLES)), Cd.ring(40, 0.158, v2(x, POLES)), y + 0.0058)
	# and the ninth: lead, run in hot and beaten down, and rubbed with the rest ever since
	k.band("old.k", Cd.ring(40, 0.108, v2(0.0, POLES)), Cd.ring(40, 0.092, v2(0.0, POLES)), y + 0.0060)
	k.lathe_at("lead.p", v2(0.0, POLES), PackedVector2Array([v2(0.099, y + 0.004), v2(0.095, y + 0.011), v2(0.078, y + 0.0155), v2(0.045, y + 0.0135), v2(0.0, y + 0.0142)]), 36)


# ------------------------------------------------------------------ the chair of Gihon
## a folding chair of bronze that nobody folds: seven pairs of crossed bars, two rails, arms worn bright, a low pierced back; seven straps for a seat, and two of them have gone.
## Its foot at the origin, whoever sat in it looked along -z
static func chair(k: Cd) -> String:
	if k.has_part("gihon"):
		return "gihon"
	var p := k.piece("gihon", 60.0)
	var W := 0.33
	var D := 0.235
	var S := 0.455      # the seat's height
	for j in 7:
		var zz := lerpf(-D, D, j / 6.0)
		for s: float in [-1.0, 1.0]:
			var line := PackedVector3Array()
			for i in 11:
				var t := i / 10.0
				line.append(Vector3(s * W * (cos(PI * t) * 0.97 - 0.05 * sin(TAU * t)), 0.022 + (S - 0.022) * t, zz + 0.006 * s))
			p.tube("bron.d", line, 0.0105, 8, true)
	p.tube("bron", PackedVector3Array([Vector3(0, 0.022 + (S - 0.022) * 0.5, -D - 0.03), Vector3(0, 0.022 + (S - 0.022) * 0.5, D + 0.03)]), 0.012, 12, true)      # (the pin they turn on)
	for e: float in [-1.0, 1.0]:
		p.ball("bron.m", Vector3(0, 0.022 + (S - 0.022) * 0.5, e * (D + 0.034)), 0.019, 12)
	for s: float in [-1.0, 1.0]:
		p.tube("bron.d", PackedVector3Array([Vector3(s * W * 0.97, 0.018, -D - 0.045), Vector3(s * W * 0.97, 0.018, D + 0.045)]), 0.018, 10, true)      # a rail on the floor
		p.tube("bron", PackedVector3Array([Vector3(s * W * 0.97, S, -D - 0.03), Vector3(s * W * 0.97, S, D + 0.03)]), 0.016, 10, true)      # and one that carries the straps
		# the arms: up from the rail before and behind, and over; where hands lay the bronze is still bright
		p.tube("bron.d", PackedVector3Array([Vector3(s * W * 0.97, S, -D), Vector3(s * (W + 0.018), S + 0.10, -D - 0.005), Vector3(s * (W + 0.024), S + 0.19, -D - 0.012), Vector3(s * (W + 0.022), S + 0.245, -D + 0.01)]), [0.013, 0.012, 0.012, 0.014], 10)
		var arm := PackedVector3Array()
		var fat := []
		for i in 13:
			var t := i / 12.0
			arm.append(Vector3(s * (W + 0.022 - 0.006 * t), S + 0.250 + 0.012 * sin(PI * t) - 0.028 * pow(1.0 - t, 6.0), lerpf(-D - 0.055, D + 0.012, t)))
			fat.append(0.0165 + 0.0045 * exp(-pow((t - 0.12) * 7.0, 2.0)))
		p.tube("bron.m", arm, fat, 12, true)
		p.ball("bron.m", Vector3(s * (W + 0.022), S + 0.220, -D - 0.058), 0.026, 14)
		p.tube("bron.d", PackedVector3Array([Vector3(s * W * 0.97, S, D), Vector3(s * (W + 0.012), S + 0.14, D + 0.012), Vector3(s * (W + 0.016), S + 0.27, D + 0.030), Vector3(s * (W + 0.004), S + 0.50, D + 0.075)]), 0.0135, 10)
		p.ball("bron", Vector3(s * (W + 0.004), S + 0.520, D + 0.078), 0.024, 12, 1.25)
	# the back: two bars, and between them the lake, three rows of it, one behind the other
	var back := func(x: float, y: float) -> Vector3: return Vector3(x, S + y, D + lerpf(0.030, 0.075, (y - 0.27) / 0.23) + 0.030 * (1.0 - pow(x / W, 2.0)))
	for y: float in [0.285, 0.480]:
		var bar := PackedVector3Array()
		for i in 13:
			bar.append(back.call(lerpf(-W, W, i / 12.0), y))
		p.tube("bron" if y > 0.4 else "bron.d", bar, 0.0115, 8)
	for r in 3:
		var n := 6 + r % 2
		for q in n:
			var w := 2.0 * W / 6.5
			var x0 := (q - (n - 1) * 0.5) * w
			var bow := PackedVector3Array()
			for i in 9:
				var t := i / 8.0
				bow.append(back.call(clampf(x0 + w * (t - 0.5), -W, W), 0.292 + 0.060 * r + 0.054 * sin(PI * t)))
			p.tube("bron.d", bow, 0.0052, 6)
	for q in 7:
		if q == 2 or q == 5:
			continue
		var zz := lerpf(-D + 0.01, D - 0.01, q / 6.0)
		for f: float in [-1.0, 1.0]:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for i in 13:
				var t := i / 12.0
				var m := Vector3(lerpf(-W * 0.97, W * 0.97, t), S + 0.018 - (0.050 + 0.008 * sin(q * 2.1)) * sin(PI * t) + 0.0022 * f, zz)
				A.append(m - Vector3(0, 0, 0.023))
				B.append(m + Vector3(0, 0, 0.023))
			p.ribbon("le.#3b2a1f", A, B, Vector3.UP * f, 0.7)
	p.sol_box(-W, 0.0, -D - 0.05, W, S, D + 0.05)
	p.sol_box(-W, S, D, W, S + 0.52, D + 0.11)
	return "gihon"


# ------------------------------------------------------------------ the six kings
const KINGS := 6

## what was found of the king j, on a post: a coat of mail, four plates over it, a helmet with a king's ring of points. The first five have come to grief, each in his own way; the sixth
## (he is three quarters of the others' size) has not a scratch
static func king(k: Cd, j: int) -> String:
	var nm := "gihon_king_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 140.0)
	var whole := j == 5
	var mail := "mail"
	var plate := ["bron.d", "bron.v", "iron", "bron.v", "bron.d", "bron"][j] as String
	var gold := "goldk" if not whole else "goldm"
	# the post: a round foot, a stem, a yoke
	p.lathe("blkw", PackedVector2Array([v2(0.0, 0.0), v2(0.24, 0.0), v2(0.25, 0.02), v2(0.22, 0.05), v2(0.07, 0.09), v2(0.030, 0.16), v2(0.026, 1.50), v2(0.034, 1.53), v2(0.034, 1.62), v2(0.0, 1.62)]), 20)
	p.tube("blkw", PackedVector3Array([Vector3(-0.23, 1.395, 0), Vector3(0, 1.44, 0), Vector3(0.23, 1.395, 0)]), 0.024, 8, true)
	if j != 4:      # (of the fifth there was only the helmet)
		var wedge := 0.0 if j != 0 else 0.16      # the first has been opened from the neck to the belt
		var low: float = [0.62, 0.58, 0.84, 0.64, 0.0, 0.60][j]      # and the third burnt off above the thigh
		var prof := [[0.075, 1.505], [0.150, 1.476], [0.226, 1.418], [0.236, 1.320], [0.224, 1.190], [0.200, 1.070], [0.184, 0.990], [0.196, 0.930], [0.210, 0.850], [0.222, 0.760], [0.232, 0.670], [0.238, 0.580]]
		var rows: Array = []
		for q: Array in prof:
			if float(q[1]) < low - 0.10:
				continue
			var row := PackedVector3Array()
			for i in 33:
				var a := lerpf(-PI * 0.5 + wedge * smoothstep(0.95, 1.30, float(q[1])), PI * 1.5 - wedge * smoothstep(0.95, 1.30, float(q[1])), i / 32.0)
				var hem := maxf(low, float(q[1])) + (0.055 * sin(a * 5.0 + j) + 0.035 * sin(a * 11.0) if float(q[1]) <= low + 0.02 and not whole else 0.0)
				var hang := smoothstep(0.98, 0.70, float(q[1]))      # (mail is heavy: under the belt it falls in deep folds)
				var r: float = float(q[0]) * (1.0 + 0.085 * hang * sin(a * 9.0 + j * 1.3 + 0.5 * sin(a * 2.0)) + 0.018 * sin(a * 5.0 + float(q[1]) * 11.0 + j))
				row.append(Vector3(cos(a) * r, hem, sin(a) * r * 0.62))
			rows.append(row)
		p.sheet(mail, rows, false, 1.0, true)
		for s: float in [-1.0, 1.0]:      # the sleeves hang
			if j == 1 and s < 0.0:
				continue
			p.tube(mail, PackedVector3Array([Vector3(s * 0.165, 1.430, 0), Vector3(s * 0.262, 1.378, 0.004), Vector3(s * 0.300, 1.28, 0.010), Vector3(s * 0.312, 1.17, 0.018), Vector3(s * 0.314, 1.07, 0.024)]), [0.060, 0.078, 0.068, 0.062, 0.070], 14)
			p.push(Transform3D(Basis(Vector3.BACK, -s * 0.55), Vector3(s * 0.235, 1.440, 0)))      # a cap of bronze on each shoulder
			p.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.52, 0.88)), Vector3.ZERO))
			p.lathe(plate, PackedVector2Array([v2(0.112, -0.02), v2(0.108, 0.03), v2(0.080, 0.075), v2(0.040, 0.100), v2(0.0, 0.108)]), 18)
			p.pop()
			p.pop()
		p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.64)), Vector3.ZERO))      # the belt
		p.lathe("le.#33241b", PackedVector2Array([v2(0.196, 0.965), v2(0.206, 0.970), v2(0.206, 1.010), v2(0.196, 1.015)]), 28)
		p.pop()
		p.lathe_z(gold, Vector3(0, 0.99, -0.150), 0.036, 0.020, 18)
		if j != 3:      # the four plates (the fourth king's straps have been cut, and there are none)
			for q: Array in [[0.0, 0.205, 0.255, 0.146], [PI, 0.205, 0.255, 0.146], [PI * 0.5, 0.150, 0.205, 0.224], [-PI * 0.5, 0.150, 0.205, 0.224]]:
				var turn := Basis(Vector3.UP, float(q[0]))
				var tip := 0.0
				if j == 0 and q[0] == 0.0:      # (one of them hangs by a buckle)
					tip = 0.42
				p.push(Transform3D(turn, turn * Vector3(0, 1.205, -float(q[3]))) * Transform3D(Basis(Vector3.BACK, tip), Vector3(0.03 * tip, -0.10 * tip, -0.012 * tip)))
				p.bx(plate, -float(q[1]) * 0.5, -float(q[2]) * 0.5, -0.011, float(q[1]) * 0.5, float(q[2]) * 0.5, 0.004, 0.006, "s")
				for e: float in [-1.0, 1.0]:
					p.bx(gold, -float(q[1]) * 0.5 + 0.008, e * (float(q[2]) * 0.5 - 0.016) - 0.004, -0.0135, float(q[1]) * 0.5 - 0.008, e * (float(q[2]) * 0.5 - 0.016) + 0.004, -0.010, 0.0, "s")
				p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0, -0.010)))
				p.lathe_z(gold, Vector3.ZERO, 0.040, 0.012, 18)
				p.pop()
				p.pop()
	if j == 2:      # the third has a rag of his cloak
		var rows: Array = []
		for r in 9:
			var t := r / 8.0
			var row := PackedVector3Array()
			for i in 17:
				var u := i / 16.0
				var w := lerpf(0.21, 0.30, t)
				row.append(Vector3(lerpf(-w, w, u), 1.445 - 0.06 * absf(u - 0.5) - (0.70 + 0.16 * sin(u * 9.0) + 0.09 * sin(u * 23.0)) * t, 0.150 + 0.020 * sin(u * 17.0 + t * 2.0) * (0.3 + t)))
			rows.append(row)
		p.sheet("wo.#26403f", rows, false, 1.0, true)
	_helmet(p, j, plate, gold, whole)
	return nm


## the helmet: a pointed cap of eight plates, a ring with eight points round its foot, mail for the neck
static func _helmet(p: Cd, j: int, plate: String, gold: String, whole: bool) -> void:
	var y0 := 1.585
	var lean := Basis.IDENTITY if whole or j == 2 else Basis(Vector3.BACK, [0.10, -0.07, 0.0, 0.16, -0.05][j]) * Basis(Vector3.RIGHT, [-0.05, 0.08, 0.0, -0.10, 0.04][j])
	p.push(Transform3D(lean, Vector3(0, y0, 0)))
	var prof := [[0.128, 0.0], [0.132, 0.045], [0.127, 0.095], [0.111, 0.142], [0.083, 0.178], [0.048, 0.202], [0.017, 0.212], [0.013, 0.232], [0.004, 0.246]]
	var gash := j == 3
	var rows: Array = []
	for q: Array in prof:
		var row := PackedVector3Array()
		var t := float(q[1]) / 0.246
		for i in 41:
			var a := TAU * i / 40.0 if not gash else lerpf(-0.9 + 0.13 * (1.0 - t), TAU - 0.9 - 0.13 * (1.0 - t), i / 40.0)      # (the fourth's is open on one side, from the rim to the point)
			var r := float(q[0]) * (1.0 + 0.030 * absf(sin(a * 4.0)) * (1.0 - t))
			if not whole and not gash:      # where it was struck
				var d := wrapf(a - [2.1, 4.4, 5.3, 0.0, 3.4][j], -PI, PI)
				r *= 1.0 - [0.30, 0.22, 0.12, 0.0, 0.42][j] * exp(-pow(d / 0.55, 2.0) - pow((float(q[1]) - 0.10) / 0.055, 2.0))
			row.append(Vector3(cos(a) * r, q[1], sin(a) * r))
		rows.append(row)
	p.sheet(plate, rows, not gash, -1.0, true)
	p.lathe(gold, PackedVector2Array([v2(0.129, -0.014), v2(0.138, -0.006), v2(0.139, 0.026), v2(0.131, 0.034)]), 36)
	for i in 8:      # the points: a king's. The second has lost three of his
		if j == 1 and i in [1, 2, 5]:
			continue
		var a := TAU * (i + 0.5) / 8.0
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(cos(a) * 0.138, 0.028, sin(a) * 0.138)))
		var bent := 0.0 if whole else 0.022 * sin(i * 2.7 + j)
		p.face(gold, PackedVector3Array([Vector3(-0.024, 0, 0), Vector3(0.024, 0, 0), Vector3(0.012 + bent, 0.040, 0.004), Vector3(bent, 0.066, 0.008), Vector3(-0.012 + bent, 0.040, 0.004)]), Vector3(0, 0, 1))
		p.face(gold, PackedVector3Array([Vector3(-0.012 + bent, 0.040, 0.002), Vector3(bent, 0.066, 0.006), Vector3(0.012 + bent, 0.040, 0.002), Vector3(0.024, 0, -0.002), Vector3(-0.024, 0, -0.002)]), Vector3(0, 0, -1))
		p.pop()
	p.tube(gold, PackedVector3Array([Vector3(0, 0.05, -0.133), Vector3(0, -0.01, -0.141), Vector3(0, -0.075, -0.140)]), [0.008, 0.007, 0.010], 8, true)      # the bar before the nose
	p.lathe("mail", PackedVector2Array([v2(0.122, -0.008), v2(0.127, -0.075), v2(0.146, -0.150), v2(0.176, -0.190)]), 28, PI * 1.5 + 0.55, PI * 3.5 - 0.55)
	p.lathe("inkf", PackedVector2Array([v2(0.0, -0.18), v2(0.105, -0.17), v2(0.118, -0.05), v2(0.110, 0.02), v2(0.0, 0.03)]), 20)      # (and in it the dark)
	p.pop()


# ------------------------------------------------------------------ the tags of horn
## a small plate of horn on a cord, with n bronze nails in it: which reign it is. They are all of one size, and the seventeenth has no room left. Hung by its upper edge at the origin, facing +z
static func tag(k: Cd, n: int) -> String:
	var nm := "reign_tag_%d" % n
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 24.0)
	var w := 0.052
	var h := 0.146
	var line := PackedVector2Array([v2(-w, -h), v2(w, -h), v2(w, -0.016), v2(w * 0.55, 0.0), v2(-w * 0.55, 0.0), v2(-w, -0.016)])
	p.plate("horn", line, 0.006)
	p.plate("horn", line, 0.0, {"back": true})
	p.rule("horn", Cd.up3(line, 0.006), Cd.up3(line, 0.0), -1.0, true)
	p.tube("thread.d", PackedVector3Array([Vector3(0, -0.012, 0.010), Vector3(0.004, 0.05, 0.004), Vector3(0, 0.11, -0.004)]), 0.0022, 5)
	for i in n:
		var row := i / 4
		var many := mini(4, n - row * 4)
		p.push(Transform3D(Basis.IDENTITY, Vector3((i % 4 - (many - 1) * 0.5) * 0.0235 + 0.0012 * sin(i * 5.1), -0.034 - (0.0265 * row if row < 4 else 0.1045) + 0.0010 * sin(i * 3.7), 0.006)))
		p.lathe_z("bron.m", Vector3.ZERO, 0.0062, 0.0036, 10)
		p.pop()
	return nm


# ------------------------------------------------------------------ the ninth's last book
## a block of black stone with a sloping head; on it a record, open at its last leaf: the hand of the ninth reign, line under line, and half of the page is empty. Whoever reads looks
## along -z
static func record(k: Cd) -> String:
	if k.has_part("ninth_book"):
		return "ninth_book"
	var p := k.piece("ninth_book", 40.0)
	p.bx("noir", -0.30, 0.0, -0.20, 0.30, 0.90, 0.17, 0.010, "tb")
	p.quad("noir", Vector3(-0.34, 0.92, 0.23), Vector3(0.34, 0.92, 0.23), Vector3(0.34, 1.08, -0.23), Vector3(-0.34, 1.08, -0.23), Vector3(0, 0.46, 0.16).normalized())
	p.quad("noir", Vector3(-0.34, 0.86, 0.23), Vector3(0.34, 0.86, 0.23), Vector3(0.34, 0.92, 0.23), Vector3(-0.34, 0.92, 0.23), Vector3.BACK)
	p.quad("noir", Vector3(0.34, 0.86, -0.23), Vector3(-0.34, 0.86, -0.23), Vector3(-0.34, 1.08, -0.23), Vector3(0.34, 1.08, -0.23), Vector3.FORWARD)
	p.quad("noir", Vector3(-0.34, 0.86, -0.23), Vector3(0.34, 0.86, -0.23), Vector3(0.34, 0.86, 0.23), Vector3(-0.34, 0.86, 0.23), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:
		p.face("noir", PackedVector3Array([Vector3(s * 0.34, 0.86, 0.23), Vector3(s * 0.34, 0.92, 0.23), Vector3(s * 0.34, 1.08, -0.23), Vector3(s * 0.34, 0.86, -0.23)]), Vector3(s, 0, 0))
	p.bx("bron", -0.30, 0.918, 0.196, 0.30, 0.950, 0.212, 0.004)
	p.push(Transform3D(Basis(Vector3.RIGHT, atan2(0.16, 0.46)), Vector3(0, 1.006, -0.012)))
	p.bx("le.#2f2119", -0.295, 0.0, -0.195, 0.295, 0.008, 0.195, 0.002)
	for s: float in [-1.0, 1.0]:      # the leaves on either hand: many on the left; on the right there is only the board under the last
		var fat := 0.034 if s < 0.0 else 0.012
		var top := func(t: float) -> float: return 0.008 + fat * (0.55 + 0.45 * sin(PI * pow(t, 0.5))) * (1.0 - 0.35 * t)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		var C := PackedVector3Array()
		for i in 13:
			var t := i / 12.0
			A.append(Vector3(s * 0.275 * t, top.call(t), 0.182))
			B.append(Vector3(s * 0.275 * t, top.call(t), -0.182))
			C.append(Vector3(s * 0.275 * t, 0.008, 0.182))
		for i in 12:
			var u0 := i / 12.0
			var u1 := (i + 1) / 12.0
			var q := [A[i], A[i + 1], B[i + 1], B[i]]
			var r := Rect2(u0, 0.0, u1 - u0, 1.0)
			if s < 0.0:      # (a picture runs from left to right: the left leaf from its outer edge)
				q = [A[i + 1], A[i], B[i], B[i + 1]]
				r = Rect2(1.0 - u1, 0.0, u1 - u0, 1.0)
			p.piece_of("ninth.a" if s < 0.0 else "ninth.b", q[0], q[1], q[2], q[3], r)
		p.rule("pp.wh", A, C, 1.0 if s > 0.0 else -1.0)
		p.quad("pp.wh", C[12], Vector3(s * 0.275, 0.008, -0.182), B[12], A[12], Vector3(s, 0, 0))
	p.pop()
	p.sol_box(-0.34, 0.0, -0.23, 0.34, 1.08, 0.23)
	return "ninth_book"
