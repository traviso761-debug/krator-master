extends RefCounted
## THE CABINET-MAKER'S SHOP (2026-12-29), next door to the joiner's (cd_joiner.gd), whose tools it borrows: what a house has one or two of. The divan one lies on, the chair of somebody
## who reads all day, a wall of niches each cut to the shape of the flask that stands in it, the seat that is kept for him. cd_zone.gd's prop() asks here when the joiner has shaken
## his head. Every piece keeps the footprint the catalogue's had, faces +z and has its back to the wall at -z; where somebody sits on it, the height is in MAKE's first box.
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Joiner := preload("res://citadel/cd_joiner.gd")

## what is made here: [how, what one bumps into: boxes]
const MAKE := {
	"xanadu_court_great_divan": ["divan", [[-1.62, 0.0, -0.96, 1.62, 0.50, 0.32], [-1.62, 0.50, -0.96, 1.62, 0.96, -0.86], [-0.62, 0.0, 0.50, 0.62, 0.19, 0.84]]],
	"xanadu_court_milk_altar": ["altar", [[-1.05, 0.0, -0.43, 1.05, 0.81, 0.43]]],
	"xanadu_court_empty_seat": ["kept_seat", [[-0.96, 0.0, -0.88, 0.96, 0.598, 0.63], [-0.96, 0.598, -0.90, 0.96, 2.80, -0.80]]],
	"xanadu_common_relic_case": ["case", [[-0.45, 0.0, -0.31, 0.45, 1.54, 0.31]]],
	"xanadu_common_reader_seat": ["reader", [[-0.34, 0.0, -0.34, 0.34, 0.50, 0.32], [-0.34, 0.50, -0.36, 0.34, 1.40, -0.28]]],
	"xanadu_court_lulling_dais": ["takht", [[-1.36, 0.0, -0.66, 0.60, 0.47, 0.40], [-1.36, 0.47, -0.72, 0.60, 0.86, -0.62], [0.74, 0.0, -0.10, 1.42, 0.58, 0.62]]],
	"xanadu_court_pallet": ["cot", [[-0.47, 0.0, -1.04, 0.47, 0.31, 1.04]]],
	"xanadu_common_dream_cot": ["cot", [[-0.44, 0.0, -0.97, 0.44, 0.34, 0.97]]],
	"xanadu_court_nard_table": ["nard", [[-0.40, 0.0, -0.30, 0.40, 0.32, 0.30], [-0.27, 0.0, -0.92, 0.27, 0.16, -0.40], [-0.27, 0.0, 0.40, 0.27, 0.16, 0.92]]],
	"xanadu_common_creel": ["creel", [[-0.50, 0.0, -0.29, 0.50, 0.66, 0.29]]],
	"xanadu_common_weapon_rack": ["arms", [[-0.88, 0.0, -0.18, 0.88, 2.20, 0.18]]],
	"xanadu_arms_bow_rack": ["bows", [[-0.85, 0.0, -0.16, 0.85, 1.85, 0.16]]],
	"xanadu_works_herb_bench": ["herbs", [[-0.76, 0.0, -0.35, 0.76, 0.88, 0.35]]],
	"xanadu_bath_lacquer_privy": ["privy", [[-0.33, 0.0, -0.34, 0.33, 0.48, 0.29], [-0.33, 0.48, -0.355, 0.33, 1.06, -0.24]]],
	"xanadu_court_reliquary_wall": ["flasks", [[-1.40, 0.0, -0.26, 1.40, 2.52, 0.26]]],
	"xanadu_court_protector_pillar": ["pillar", [[-0.32, 0.0, -0.32, 0.32, 3.30, 0.32]]],
	"xanadu_common_books": ["books", []],
	"xanadu_mint_blank_sorting_table": ["sorting", [[-0.90, 0.0, -0.45, 0.90, 0.80, 0.45]]],
	"xanadu_court_map_table": ["charts", [[-1.52, 0.0, -1.02, 1.52, 0.945, 1.02]]],
	"xanadu_common_scroll_rack": ["rolls", [[-0.80, 0.0, -0.225, 0.80, 2.10, 0.225]]],
}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func make(z: Node3D, k: Cd, key: String, p: Vector3, yaw: float, s: float, pal: Dictionary) -> bool:
	if not MAKE.has(key) or k == null:
		return false
	var c: Dictionary = Joiner.told(z, key, p, pal)
	var nm := ""
	match str(MAKE[key][0]):
		"divan": nm = divan(k, c)
		"altar": nm = altar(k, c)
		"kept_seat": nm = kept_seat(k, c)
		"case": nm = case(k, c)
		"reader": nm = reader(k, c)
		"takht": nm = takht(k, c)
		"cot": nm = cot(k, c)
		"nard": nm = nard(k, c)
		"creel": nm = creel(k, c)
		"arms": nm = arms(k, c)
		"bows": nm = bows(k, c)
		"herbs": nm = herbs(k, c)
		"privy": nm = privy(k, c)
		"flasks": nm = flasks(k, c)
		"pillar": nm = pillar(k, c)
		"books": nm = books(k, c)
		"sorting": nm = sorting(k, c)
		"charts": nm = charts(k, c)
		"rolls": nm = rolls(k, c)
	if nm == "":
		return false
	Joiner.stand(k, nm, MAKE[key][1], p, yaw, s)
	return true


# ------------------------------------------------------------------ what several of them have
## a row of little turned pillars between two rails, from a to b (along x or along z), h high
static func balustrade(p: Cd, w: String, a: Vector3, b: Vector3, h: float, n: int, r := 0.013) -> void:
	var on_x := absf(b.x - a.x) > absf(b.z - a.z)
	for y: float in [0.0, h - 0.036]:
		if on_x:
			Joiner.board(p, w, minf(a.x, b.x), a.y + y, a.z - 0.017, maxf(a.x, b.x), a.y + y + 0.036, a.z + 0.017, 0.006)
		else:
			Joiner.board(p, w, a.x - 0.017, a.y + y, minf(a.z, b.z), a.x + 0.017, a.y + y + 0.036, maxf(a.z, b.z), 0.006)
	for j in n:
		var q := a.lerp(b, (j + 0.5) / n)
		Joiner.post(p, w, Vector3(q.x, a.y + 0.034, q.z), h - 0.068, r, "vase", 8)


## what one lies on: stuffed with wool, and lain on
static func mattress(p: Cd, key: String, x0: float, z0: float, x1: float, z1: float, y0: float, y1: float, seed_ := 1.0, welt := "") -> void:
	var rows: Array = []
	for j in 17:
		var v := sin((j / 16.0 - 0.5) * PI)
		v = signf(v) * pow(absf(v), 0.72)
		var row := PackedVector3Array()
		for i in 25:
			var u := sin((i / 24.0 - 0.5) * PI)
			u = signf(u) * pow(absf(u), 0.72)
			var e := sqrt(maxf(0.0, 1.0 - pow(absf(u), 16.0))) * sqrt(maxf(0.0, 1.0 - pow(absf(v), 16.0)))
			var x := lerpf(x0, x1, u * 0.5 + 0.5)
			var zz := lerpf(z0, z1, v * 0.5 + 0.5)
			row.append(Vector3(x, y0 + (y1 - y0) * e + 0.006 * e * (sin(x * 5.1 + seed_) * cos(zz * 6.3 - seed_) + 0.6 * sin(x * 11.0 - zz * 7.0 + seed_)), zz))
		rows.append(row)
	p.sheet(key, rows, false, -1.0)
	if welt != "":
		var l := PackedVector3Array()
		var ym := y0 + 0.012
		for q: Array in [[x0, z0], [x1, z0], [x1, z1], [x0, z1], [x0, z0]]:
			l.append(Vector3(q[0], ym, q[1]))
		p.tube(welt, l, 0.0075, 6)


## boards in a frame, on the plane z 0, looking at +z: n fields side by side, in each a lozenge laid out in metal
static func panelled(p: Cd, w: String, inner: String, x0: float, y0: float, x1: float, y1: float, n: int, t := "", wide := 0.045) -> void:
	p.bx(inner, x0 + 0.004, y0 + 0.004, -0.020, x1 - 0.004, y1 - 0.004, -0.012, 0.0, "newtb")
	Joiner.board(p, w, x0, y0, -0.022, x1, y0 + wide, 0.0, 0.004)
	Joiner.board(p, w, x0, y1 - wide, -0.022, x1, y1, 0.0, 0.004)
	for j in n + 1:
		var x := lerpf(x0, x1 - wide, float(j) / n)
		Joiner.board(p, w, x, y0 + wide, -0.022, x + wide, y1 - wide, 0.0, 0.004, "tb")
	if t == "":
		return
	for j in n:
		var a := lerpf(x0, x1 - wide, float(j) / n) + wide
		var b := lerpf(x0, x1 - wide, float(j + 1) / n)
		var m := v2((a + b) * 0.5, (y0 + y1) * 0.5)
		var rx := (b - a) * 0.5 - 0.018
		var ry := (y1 - y0) * 0.5 - wide - 0.018
		var l := PackedVector3Array()
		for i in 5:
			var g := PI * 0.5 * i
			l.append(Vector3(m.x + cos(g) * rx, m.y + sin(g) * ry, -0.0112))
		p.tube(t, l, 0.0022, 4)
		p.lathe_z(t, Vector3(m.x, m.y, -0.012), 0.011, 0.005, 10)


## a cushion that leans on what is behind it: its lower edge at (x, y, z), turned a little
static func leaning(p: Cd, k: Cd, nm: String, x: float, y: float, zback: float, d: float, turn_ := 0.0, lean := 1.18) -> void:
	p.put_flat(nm, Transform3D(Basis(Vector3.UP, turn_) * Basis(Vector3.RIGHT, lean), Vector3(x, y + sin(lean) * d * 0.5 - 0.012, zback + cos(lean) * d * 0.5 + 0.012)), k)


## how rolls come to lie between two boards that lean apart: each goes down as far as it can. side: how long the boards are, r0..r1 how thick a roll is; gives [where (how far
## from the one board, how far from the other), how thick]
static func piled(rng: RandomNumberGenerator, side: float, n: int, r0: float, r1: float) -> Array:
	var out: Array = []
	for j in n:
		var r := rng.randf_range(r0, r1)
		var cand: Array = [v2(r, r)]
		for i in out.size():
			var c: Vector2 = out[i][0]
			var s: float = float(out[i][1]) + r
			var hu := s * s - (r - c.x) * (r - c.x)
			if hu > 0.0:
				cand.append(v2(r, c.y + sqrt(hu)))
			var hv := s * s - (r - c.y) * (r - c.y)
			if hv > 0.0:
				cand.append(v2(c.x + sqrt(hv), r))
			for q in i:
				var o: Vector2 = out[q][0]
				var t: float = float(out[q][1]) + r
				var d := c.distance_to(o)
				if d > s + t or d < 0.001:
					continue
				var a := (s * s - t * t + d * d) / (2.0 * d)
				var h := sqrt(maxf(0.0, s * s - a * a))
				var m := c + (o - c) / d * a
				var side_ := (o - c).orthogonal() / d * h
				cand.append(m + side_)
				cand.append(m - side_)
		var best := v2(INF, INF)
		for c: Vector2 in cand:
			if c.x < r - 0.0005 or c.y < r - 0.0005 or c.x > side - r or c.y > side - r or c.x + c.y >= best.x + best.y:
				continue
			var free := true
			for q: Array in out:
				free = free and c.distance_to(q[0]) > float(q[1]) + r - 0.0005
			if free:
				best = c
		if best.x < INF:
			out.append([best, r])
	return out


## a jar with a cloth tied over it
static func _covered(p: Cd, at: Vector3, r: float, h: float, key: String, cloth: String) -> void:
	Joiner.pot(p, at, r, h, key)
	Parts.turn(p, cloth, [[r * 0.92, h * 0.80], [r * 0.80, h * 0.88], [r * 0.70, h * 0.93], [r * 0.74, h * 1.01], [r * 0.52, h * 1.05], [0.0, h * 1.055]], 18, at)
	p.tube("rope", Cd.lay3(Cd.ring(12, r * 0.725, v2(at.x, at.z)), at.y + h * 0.935), 0.0035, 5)


# ------------------------------------------------------------------ to lie on, to sit on
## as wide as a boat, on eight turned feet, a railing on three sides of it
static func divan(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_divan_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var a := str(c["a"])
	var b := str(c["b"])
	var t: String = c["t"]
	var roll := Parts.bolster(k, "da.#" + b, 0.120, 0.98, "wo.#" + a)
	var heap: Array = []
	for q: String in ["da.#" + b, "wo.#" + a, "ab.red", "da.#" + a]:
		heap.append(Parts.cushion(k, q, 0.52, 0.50, 0.15, "wo.#" + a))
	var p := k.piece(nm, 70.0)
	for x: float in [-1.50, -0.50, 0.50, 1.50]:
		for zz: float in [-0.88, 0.24]:
			Joiner.post(p, w, Vector3(x, 0, zz), 0.205, 0.050, "vase", 14)
	for s: float in [-1.0, 1.0]:
		var zz := -0.94 if s < 0.0 else 0.30
		Joiner.board(p, w, -1.62, 0.200, zz - 0.020, 1.62, 0.330, zz + 0.020, 0.008)
		Joiner.board(p, w, s * 1.60 - 0.020, 0.200, -0.920, s * 1.60 + 0.020, 0.330, 0.280, 0.008, "ns")
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.306)))
	Joiner.cut(p, w, Joiner.apron(3.16, 0.202, 0.026, 0.046, 15), -0.012, 0.010, Vector3.RIGHT)
	p.pop()
	for y: float in [0.222, 0.308]:
		p.tube(t, PackedVector3Array([Vector3(-1.612, y, 0.3205), Vector3(1.612, y, 0.3205)]), 0.0028, 4)
	for j in 21:
		p.lathe_z(t, Vector3(-1.50 + 0.15 * j, 0.265, 0.3195), 0.012, 0.005, 10)
	Joiner.board(p, w, -1.60, 0.300, -0.92, 1.60, 0.324, 0.28, 0.0, "ewns")
	# the railing
	for x: float in [-1.60, 1.60]:
		Joiner.post(p, w, Vector3(x, 0.330, -0.94), 0.640, 0.030, "bead", 12)
		Joiner.post(p, w, Vector3(x, 0.330, 0.22), 0.470, 0.030, "bead", 12)
		p.ball(t, Vector3(x, 0.988, -0.94), 0.026, 12, 1.1)
		p.ball(t, Vector3(x, 0.818, 0.22), 0.026, 12, 1.1)
		balustrade(p, w, Vector3(x, 0.500, -0.90), Vector3(x, 0.500, 0.18), 0.270, 9)
	balustrade(p, w, Vector3(-1.56, 0.500, -0.94), Vector3(1.56, 0.500, -0.94), 0.420, 27)
	mattress(p, "vt.#" + a, -1.555, -0.905, 1.555, 0.300, 0.326, 0.500, 2.0, "wo.#" + b)
	# a kilim thrown over its left end, and down before it
	var rows: Array = []
	for q: Array in [[0.340, 0.145], [0.336, 0.26], [0.331, 0.40], [0.312, 0.482], [0.262, 0.510], [0.10, 0.514], [-0.20, 0.512], [-0.50, 0.514], [-0.80, 0.510]]:
		var row := PackedVector3Array()
		for i in 9:
			var x := -1.34 + 0.098 * i
			row.append(Vector3(x + 0.05 * (float(q[0]) - 0.3) * 0.4, float(q[1]) + 0.004 * sin(i * 1.7 + float(q[0]) * 9.0), float(q[0]) + (0.008 * sin(i * 1.3) if q[1] < 0.45 else 0.0)))
		rows.append(row)
	p.sheet("kl.brown", rows, false, 1.0, true)
	for i in 15:
		p.tube("wo.#cdbfa0", PackedVector3Array([Vector3(-1.335 + 0.056 * i, 0.148, 0.341), Vector3(-1.337 + 0.056 * i, 0.100, 0.345)]), [0.0035, 0.0015], 4)
	for s: float in [-1.0, 1.0]:
		p.put_flat(roll, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 1.42, 0.490, -0.33)), k)
	for q: Array in [[-1.02, 0, 0.05], [-0.50, 1, -0.07], [-0.04, 2, 0.04], [0.48, 3, -0.03], [1.00, 0, 0.08]]:
		leaning(p, k, heap[q[1]], q[0], 0.500, -0.920, 0.50, q[2])
	p.put_flat(heap[2], Transform3D(Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.10), Vector3(0.78, 0.500, -0.24)), k)
	# the step one leaves one's shoes on
	for x: float in [-0.56, 0.56]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0.67)))
		Joiner.cut(p, w, Joiner.stepped(0.32, 0.160, 0.70, 0.40, 0.50), -0.016, 0.016)
		p.pop()
	Joiner.board(p, w, -0.62, 0.158, 0.500, 0.62, 0.186, 0.840, 0.008)
	return nm


## the seat that is kept: black wood and a green roof, a white cloth on it; nobody has ever left a hollow in it
static func kept_seat(k: Cd, _c: Dictionary) -> String:
	var nm := "jc_kept"
	if k.has_part(nm):
		return nm
	var w := "blkw"
	var t := "brass"
	var roll := Parts.bolster(k, "da.#7c6a3c", 0.115, 0.86, "wo.#143a2c")
	var fold := Parts.folded(k, "mu.#d9d0bc", 0.60, 0.42, 4)
	var p := k.piece(nm, 90.0)
	for x: float in [-0.92, 0.92]:
		for zz: float in [-0.84, 0.58]:
			Joiner.board(p, w, x - 0.040, 0.0, zz - 0.040, x + 0.040, 0.420, zz + 0.040, 0.008)
	for q: Array in [[0.0, Vector3(0, 0, 0.60), 1.76, 5], [PI * 0.5, Vector3(0.94, 0, -0.13), 1.34, 4], [-PI * 0.5, Vector3(-0.94, 0, -0.13), 1.34, 4], [PI, Vector3(0, 0, -0.86), 1.76, 5]]:
		p.push(Transform3D(Basis(Vector3.UP, q[0]), q[1]))
		panelled(p, w, "wd.#3d2a1c", -float(q[2]) * 0.5, 0.030, float(q[2]) * 0.5, 0.405, q[3], t)
		p.pop()
	Joiner.board(p, w, -0.96, 0.400, -0.88, 0.96, 0.428, 0.62, 0.006)
	# four posts, and what they carry
	for x: float in [-0.87, 0.87]:
		for zz: float in [-0.79, 0.53]:
			Parts.turn(p, t, [[0.052, 0.0], [0.056, 0.010], [0.050, 0.030], [0.042, 0.040]], 16, Vector3(x, 0.428, zz))
			Joiner.post(p, w, Vector3(x, 0.462, zz), 2.150, 0.038, "vase", 14)
	for s: float in [-1.0, 1.0]:
		var zz := -0.79 if s < 0.0 else 0.53
		Joiner.board(p, w, -0.955, 2.610, zz - 0.030, 0.955, 2.740, zz + 0.030, 0.008)
		Joiner.board(p, w, s * 0.87 - 0.030, 2.610, -0.760, s * 0.87 + 0.030, 2.740, 0.500, 0.008, "ns")
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, zz)))
		Joiner.cut(p, w, Joiner.apron(1.660, 2.612, 0.030, 0.100, 7), -0.010, 0.010, Vector3.RIGHT)
		for y: float in [2.632, 2.718]:
			p.tube(t, PackedVector3Array([Vector3(-0.945, y, 0.031), Vector3(0.945, y, 0.031)]), 0.0032, 4)
		for j in 13:
			p.lathe_z(t, Vector3(-0.84 + 0.14 * j, 2.675, 0.029), 0.015, 0.006, 12)
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.87, 0, -0.13)))
		Joiner.cut(p, w, Joiner.apron(1.240, 2.612, 0.030, 0.100, 5), -0.010, 0.010, Vector3.RIGHT)
		p.pop()
	var rings: Array = []
	for j in 9:
		var u := j / 8.0
		var g := pow(1.0 - u, 1.75)
		var hx := 0.055 + 0.925 * g
		var hz := 0.055 + 0.715 * g
		var y := 2.740 + 0.640 * u
		rings.append([Cd.moved(Cd.rect2(-hx, -hz, hx, hz), v2(0, -0.13)), y])
	p.loft("sk.#1c4433", rings, true)
	for q in 4:
		var l := PackedVector3Array()
		for j in 9:
			var u := j / 8.0
			var g := pow(1.0 - u, 1.75)
			l.append(Vector3((0.059 + 0.925 * g) * [-1.0, 1.0, 1.0, -1.0][q], 2.743 + 0.640 * u, -0.13 + (0.059 + 0.715 * g) * [-1.0, -1.0, 1.0, 1.0][q]))
		p.tube(t, l, 0.0085, 6)
	Parts.turn(p, t, [[0.070, 0.0], [0.074, 0.012], [0.040, 0.030], [0.028, 0.060], [0.052, 0.085], [0.060, 0.110], [0.040, 0.140], [0.014, 0.165], [0.010, 0.230], [0.0, 0.250]], 18, Vector3(0, 3.372, -0.13))
	# green silk behind it
	Parts.cloth(p, "da.#16392b", 1.64, 2.15, 56, 8, func(u: float, v: float) -> Vector3:
		var f := 0.020 * sin(u * TAU * 9.0 + 0.6 * sin(v * 2.0)) * (0.55 + 0.45 * v)
		return Vector3(lerpf(-0.82, 0.82, u), lerpf(2.612, 0.440, v), -0.800 + f), true, true)
	mattress(p, "vt.#12362a", -0.900, -0.800, 0.900, 0.600, 0.426, 0.598, 0.0, "br.gold")
	for s: float in [-1.0, 1.0]:
		p.put_flat(roll, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.70, 0.586, -0.20)), k)
	p.put_flat(fold, Transform3D(Basis(Vector3.UP, 0.02), Vector3(0.0, 0.594, 0.10)), k)
	# the whisk it is dusted with, on its hook
	var o := Vector3(0.87, 1.42, 0.590)
	p.tube(t, PackedVector3Array([o + Vector3(0, 0.05, -0.030), o + Vector3(0, 0.040, 0.004), o + Vector3(0, 0.058, 0.010)]), 0.0035, 6, true)
	p.tube("horn.k", PackedVector3Array([o + Vector3(0, 0.040, 0.004), o + Vector3(0, -0.150, 0.006)]), [0.007, 0.011], 10, true)
	for j in 16:
		var g := j * 2.399
		var r := 0.004 + 0.020 * sqrt(j / 16.0)
		var d := Vector3(cos(g) * r, 0, sin(g) * r)
		p.tube("hairw", PackedVector3Array([o + Vector3(0, -0.148, 0.006) + d * 0.35, o + Vector3(0, -0.26, 0.008) + d * 1.25, o + Vector3(0, -0.40 - 0.02 * sin(j * 1.9), 0.004) + d]), [0.0042, 0.0050, 0.0012], 5)
	return nm


## for people who read all day: a high back, a fleece, a board at the elbow with room for a book and a cup
static func reader(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_reader_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var t: String = c["t"]
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		Joiner.post(p, w, Vector3(s * 0.300, 0, 0.270), 0.690, 0.026, "bead", 12)
		Joiner.post(p, w, Vector3(s * 0.300, 0, -0.310), 1.360, 0.027, "bead", 12)
		p.ball(w, Vector3(s * 0.300, 1.380, -0.310), 0.028, 12, 1.2)
		Joiner.board(p, w, s * 0.300 - 0.016, 0.392, -0.290, s * 0.300 + 0.016, 0.452, 0.250, 0.005)
		Joiner.rung(p, w, Vector3(s * 0.300, 0.170, -0.30), Vector3(s * 0.300, 0.170, 0.26), 0.013)
		Joiner.board(p, w, s * 0.302 - 0.036, 0.690, -0.300, s * 0.302 + 0.036, 0.716, 0.312, 0.009)
		for j in 4:
			Joiner.post(p, w, Vector3(s * 0.300, 0.450, -0.190 + 0.115 * j), 0.242, 0.010, "vase", 8)
	for zz: float in [-0.310, 0.270]:
		Joiner.board(p, w, -0.290, 0.392, zz - 0.016, 0.290, 0.452, zz + 0.016, 0.005)
	Joiner.rung(p, w, Vector3(-0.30, 0.125, -0.31), Vector3(0.30, 0.125, -0.31), 0.013)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.274)))
	Joiner.cut(p, w, Joiner.apron(0.548, 0.394, 0.016, 0.034, 5), -0.010, 0.010, Vector3.RIGHT)
	p.pop()
	balustrade(p, w, Vector3(-0.285, 0.760, -0.310), Vector3(0.285, 0.760, -0.310), 0.500, 7, 0.0115)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 1.250, -0.310)))      # its crest: three steps up
	Joiner.cut(p, w, PackedVector2Array([v2(-0.280, 0.0), v2(-0.280, 0.045), v2(-0.190, 0.045), v2(-0.190, 0.085), v2(-0.100, 0.085), v2(-0.100, 0.125), v2(0.100, 0.125), v2(0.100, 0.085), v2(0.190, 0.085), v2(0.190, 0.045), v2(0.280, 0.045), v2(0.280, 0.0)]), -0.013, 0.013, Vector3.RIGHT)
	for q: Array in [[-0.235, 0.022], [-0.145, 0.055], [0.0, 0.078], [0.145, 0.055], [0.235, 0.022]]:
		p.lathe_z(t, Vector3(q[0], q[1], 0.0125), 0.011, 0.004, 10)
	p.pop()
	Joiner.board(p, w, -0.285, 0.430, -0.295, 0.285, 0.450, 0.255, 0.0, "ewns")
	mattress(p, "felt.w", -0.275, -0.285, 0.275, 0.275, 0.450, 0.500, 4.0)
	# the board at the right hand, on a strut, and what is on it
	var l := PackedVector2Array()
	for q: Array in [[-0.13, 0.27], [-0.13, -0.10], [-0.07, -0.20], [0.03, -0.24], [0.14, -0.20], [0.20, -0.10], [0.20, 0.16], [0.14, 0.25], [0.04, 0.28]]:
		l.append(v2(0.395 + float(q[0]), 0.110 + float(q[1])))
	p.prism(w, l, 0.718, 0.738, {"bot": true})
	p.tube(w, PackedVector3Array([Vector3(0.312, 0.460, 0.180), Vector3(0.420, 0.620, 0.150), Vector3(0.470, 0.718, 0.130)]), 0.011, 8)
	for e: float in [-1.0, 1.0]:      # a small book, open
		p.push(Transform3D(Basis(Vector3.UP, 0.35) * Basis(Vector3.BACK, -e * 0.10), Vector3(0.40, 0.741, 0.16)))
		p.bx("pp.#c9ba97", minf(0.0, e * 0.100), 0.0, -0.070, maxf(0.0, e * 0.100), 0.011, 0.070, 0.002, "b")
		p.bx("le.#" + str(c["b"]), minf(0.0, e * 0.104), -0.003, -0.074, maxf(0.0, e * 0.104), 0.0, 0.074, 0.0)
		p.pop()
	Parts.turn(p, "gz.#1d4a4c", [[0.022, 0.0], [0.030, 0.008], [0.036, 0.040], [0.035, 0.046], [0.031, 0.040], [0.020, 0.012], [0.0, 0.010]], 16, Vector3(0.52, 0.738, -0.02))
	p.flat("li.tea", Cd.ring(12, 0.029, v2(0.52, -0.02)), 0.770)
	# where the feet go; and under the seat the next three
	for x: float in [-0.20, 0.20]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0.440)))
		Joiner.cut(p, w, Joiner.stepped(0.20, 0.085, 0.72, 0.36, 0.45), -0.011, 0.011)
		p.pop()
	Joiner.board(p, w, -0.255, 0.084, 0.335, 0.255, 0.104, 0.545, 0.006)
	Joiner.board(p, w, -0.290, 0.150, -0.290, 0.290, 0.166, 0.250, 0.003)
	for j in 3:
		Joiner.tome(p, Vector3(-0.09 + 0.02 * j, 0.166 + 0.043 * j, -0.02), 0.3 - 0.25 * j, 0.20, 0.27, 0.042, "le.#" + ["5c2a22", "2c3d4c", "4a4030"][j])
	return nm


## where he sits in the forenoon and is played to: a bench as deep as a bed with a rail round it, and the dulcimer before it with a cushion for whoever plays
static func takht(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_takht_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var a := str(c["a"])
	var b := str(c["b"])
	var t: String = c["t"]
	var roll := Parts.bolster(k, "da.#" + b, 0.105, 0.74, "wo.#" + a)
	var one := Parts.cushion(k, "da.#" + b, 0.48, 0.46, 0.14, "wo.#" + a)
	var two := Parts.cushion(k, "ab.blue", 0.48, 0.46, 0.14, "wo.#" + a)
	var harp := Joiner.dulcimer(k, c)
	var p := k.piece(nm, 70.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.38, 0, 0)))
	for x: float in [-0.93, 0.93]:
		Joiner.post(p, w, Vector3(x, 0, 0.350), 0.270, 0.042, "vase", 14)
		Joiner.post(p, w, Vector3(x, 0, -0.660), 0.270, 0.042, "vase", 14)
		Joiner.post(p, w, Vector3(x, 0.385, -0.660), 0.450, 0.026, "bead", 12)
		Joiner.post(p, w, Vector3(x, 0.385, 0.330), 0.330, 0.026, "bead", 12)
		p.ball(t, Vector3(x, 0.852, -0.660), 0.022, 12, 1.1)
		p.ball(t, Vector3(x, 0.732, 0.330), 0.022, 12, 1.1)
		balustrade(p, w, Vector3(x, 0.485, -0.630), Vector3(x, 0.485, 0.300), 0.210, 9, 0.011)
		Joiner.board(p, w, x - 0.020, 0.268, -0.640, x + 0.020, 0.388, 0.340, 0.007)
	for zz: float in [-0.660, 0.360]:
		Joiner.board(p, w, -0.970, 0.268, zz - 0.020, 0.970, 0.388, zz + 0.020, 0.007)
	balustrade(p, w, Vector3(-0.900, 0.485, -0.660), Vector3(0.900, 0.485, -0.660), 0.330, 17, 0.0115)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.364)))
	Joiner.cut(p, w, Joiner.apron(1.820, 0.270, 0.022, 0.044, 10), -0.012, 0.010, Vector3.RIGHT)
	p.pop()
	for y: float in [0.286, 0.370]:
		p.tube(t, PackedVector3Array([Vector3(-0.965, y, 0.3805), Vector3(0.965, y, 0.3805)]), 0.0026, 4)
	for j in 13:
		p.lathe_z(t, Vector3(-0.90 + 0.15 * j, 0.328, 0.3795), 0.011, 0.005, 10)
	Joiner.board(p, w, -0.910, 0.360, -0.640, 0.910, 0.380, 0.340, 0.0, "ewns")
	mattress(p, "vt.#" + a, -0.900, -0.635, 0.900, 0.375, 0.380, 0.472, 1.0, "br.gold")
	for s: float in [-1.0, 1.0]:
		p.put_flat(roll, Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.785, 0.462, -0.21)), k)
	leaning(p, k, one, -0.36, 0.470, -0.640, 0.46, 0.06)
	leaning(p, k, two, 0.30, 0.470, -0.640, 0.46, -0.08)
	p.pop()
	p.put_flat(harp, Transform3D(Basis(Vector3.UP, 0.55), Vector3(1.10, 0, 0.30)), k)
	return nm


## a frame of poplar and a net of bands, and a mattress that is rolled up by day. Three of them stand in a row and no two are made the same way
static func cot(k: Cd, c: Dictionary) -> String:
	var n: int = 0 if c["z"] == "street" else 1 + int(c["n"]) % 3
	var w: String = "elm.g" if c["z"] == "street" else c["w"]
	var nm := "jc_cot%d_%s_%s" % [n, w, c["a"]]
	if k.has_part(nm):
		return nm
	var a := str(c["a"])
	var b := str(c["b"])
	var head := Parts.pillow(k, "mu.#c9bea4", 0.50, 0.30, 0.095)
	var fold := Parts.folded(k, "wo.#" + b, 0.52, 0.36, 4)
	var bol := Parts.bolster(k, "mu.#a89a7c", 0.125, 0.84, "rope")
	var p := k.piece(nm, 60.0)
	for x: float in [-0.405, 0.405]:
		for zz: float in [-0.965, 0.965]:
			Joiner.post(p, w, Vector3(x, 0, zz), 0.335, 0.034, "vase", 12)
			p.ball(w, Vector3(x, 0.350, zz), 0.026, 10, 0.9)
			for y: float in [0.085, 0.262]:      # two rings of lac on every foot
				p.lathe_at("lq.#" + a, v2(x, zz), PackedVector2Array([v2(0.030, y - 0.008), v2(0.0345, y), v2(0.030, y + 0.008)]), 12)
		p.tube(w, PackedVector3Array([Vector3(x, 0.262, -0.965), Vector3(x, 0.262, 0.965)]), 0.024, 10)
	for zz: float in [-0.965, 0.965]:
		p.tube(w, PackedVector3Array([Vector3(-0.405, 0.262, zz), Vector3(0.405, 0.262, zz)]), 0.024, 10)
	# the net: bands across over bands along
	const NX := 9
	const NZ := 20
	for i in NX + NZ:
		var long := i < NX
		var j := i if long else i - NX
		var l := PackedVector3Array()
		var r := PackedVector3Array()
		var at := -0.350 + 0.0875 * j if long else -0.905 + 0.0953 * j
		for m in (NZ if long else NX) + 2:      # (from the frame, over one and under the next, to the frame)
			var s := (-0.905 + 0.0953 * (m - 1)) if long else (-0.350 + 0.0875 * (m - 1))
			var up := 0.0045 * (1.0 if (m + j) % 2 == 0 else -1.0) * (1.0 if long else -1.0)
			if m == 0 or m == (NZ if long else NX) + 1:
				s = signf(s) * (0.955 if long else 0.395)
				up = -0.004
			var q := Vector3(at, 0.284 + up, s) if long else Vector3(s, 0.284 + up, at)
			var side := Vector3(0.034, 0, 0) if long else Vector3(0, 0, -0.034)
			l.append(q - side)
			r.append(q + side)
		var key := "wo.#a3977c"
		if j % (4 if long else 5) == 2:
			key = "wo.#" + (a if long else b)
		p.sheet(key, [l, r], false, 1.0, true)
	match n:
		0, 1:      # made up, the blanket turned back
			mattress(p, "mu.#b3a68a", -0.385, -0.930, 0.385, 0.930, 0.286, 0.338, 3.0)
			var rows: Array = []
			for q: Array in [[-0.42, 0.352], [-0.40, 0.362], [-0.26, 0.362], [-0.24, 0.352], [0.10, 0.350], [0.45, 0.352], [0.80, 0.350], [0.935, 0.342], [0.960, 0.300], [0.968, 0.215]]:
				var row := PackedVector3Array()
				for i in 15:
					var u := i / 7.0 - 1.0
					var x := u * 0.53
					var y := float(q[1]) + 0.004 * sin(u * 5.0 + float(q[0]) * 6.0)
					if absf(x) > 0.395:
						y -= (absf(x) - 0.395) * 1.05
						x = signf(x) * (0.418 + 0.005 * sin(float(q[0]) * 13.0 + signf(u)))
					row.append(Vector3(x, y, q[0]))
				rows.append(row)
			p.sheet("wo.#" + (a if n == 1 else b), rows, false, -1.0, true)
			p.put_flat(head, Transform3D(Basis(Vector3.UP, -0.05), Vector3(0.0, 0.334, -0.70)), k)
		2:      # rolled up at the head, the blanket on the net
			p.put_flat(bol, Transform3D(Basis.IDENTITY, Vector3(0, 0.288, -0.80)), k)
			for x: float in [-0.24, 0.24]:
				p.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(x + 0.012, 0.413, -0.80)))
				p.lathe("le.#3a2416", PackedVector2Array([v2(0.128, 0.0), v2(0.1295, 0.004), v2(0.1295, 0.020), v2(0.128, 0.024)]), 20)
				p.pop()
			p.put_flat(fold, Transform3D(Basis(Vector3.UP, 0.12), Vector3(-0.04, 0.288, 0.52)), k)
		_:      # got out of, an hour ago
			mattress(p, "mu.#b3a68a", -0.385, -0.930, 0.385, 0.930, 0.286, 0.338, 5.0)
			var rows: Array = []
			for j in 13:
				var v := j / 12.0
				var row := PackedVector3Array()
				for i in 17:
					var u := i / 16.0
					var x := lerpf(-0.30, 0.60, u) - 0.12 * v
					var y := 0.352 + 0.030 * absf(sin(u * 6.0 + v * 5.0)) * (0.4 + 0.6 * sin(v * PI)) + 0.012 * sin(u * 17.0 - v * 9.0) + 0.014
					if x > 0.395:
						y = 0.350 - (x - 0.395) * 1.2
						x = 0.418 + 0.012 * sin(v * 14.0)
					row.append(Vector3(x, y, lerpf(-0.10, 0.90, v) + 0.03 * sin(u * 7.0)))
				rows.append(row)
			p.sheet("wo.#" + b, rows, false, -1.0, true)
			p.put_flat(head, Transform3D(Basis(Vector3.UP, 0.42), Vector3(0.06, 0.334, -0.70)), k)
	return nm


# ------------------------------------------------------------------ to play at, to work at
## nard: a board one opens like a book, twenty-four points in it, thirty men, two dice; somebody has been called away in the middle of a game
static func nard(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_nard_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var die := Craft.die(k, 0.013, "cal")
	var one := Parts.cushion(k, "wo.#" + str(c["a"]), 0.50, 0.48, 0.15, "wo.#" + str(c["b"]))
	var two := Parts.cushion(k, "wo.#" + str(c["b"]), 0.50, 0.48, 0.15, "wo.#" + str(c["a"]))
	var t: String = c["t"]
	var p := k.piece(nm, 60.0)
	for x: float in [-0.350, 0.350]:
		for zz: float in [-0.250, 0.250]:
			Joiner.post(p, w, Vector3(x, 0, zz), 0.225, 0.030, "vase", 12)
	Joiner.board(p, w, -0.400, 0.222, -0.300, 0.400, 0.262, 0.300, 0.006)
	for s: float in [-1.0, 1.0]:      # its frame, and the bar where the two halves meet
		Joiner.board(p, w, -0.400, 0.262, s * 0.288 - 0.012, 0.400, 0.302, s * 0.288 + 0.012, 0.004)
		Joiner.board(p, w, s * 0.388 - 0.012, 0.262, -0.276, s * 0.388 + 0.012, 0.302, 0.276, 0.004, "ns")
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.300)))
		Joiner.cut(p, w, Joiner.apron(0.640, 0.224, 0.016, 0.028, 6), -0.018, -0.002, Vector3.RIGHT)
		p.pop()
	Joiner.board(p, w, -0.018, 0.262, -0.276, 0.018, 0.300, 0.276, 0.003, "ns")
	for zz: float in [-0.18, 0.18]:
		p.bx(t, -0.024, 0.2995, zz - 0.028, 0.024, 0.3015, zz + 0.028, 0.0005)
	p.flat("wd.#2b201a", Cd.rect2(-0.376, -0.276, 0.376, 0.276), 0.2625)
	var X := func(j: int) -> float: return -0.376 + 0.0298 + 0.0596 * j + (0.0 if j < 6 else 0.0364)      # (six points, the bar, six points)
	for j in 12:
		for s: float in [-1.0, 1.0]:
			var x: float = X.call(j)
			var light := (j + (0 if s < 0.0 else 1)) % 2 == 0
			p.flat("horn.w" if light else "wd.#6e2a20", PackedVector2Array([v2(x - 0.0275, s * 0.275), v2(x, s * 0.060), v2(x + 0.0275, s * 0.275)]), 0.2630)
	var men := func(j: int, s: float, many: int, pale: bool) -> void:
		for i in many:
			var at := Vector3(float(X.call(j)) + 0.0018 * sin(i * 2.9 + j), 0.2632, s * (0.2515 - 0.0445 * i) + 0.0015 * cos(i * 4.1))
			Parts.turn(p, "horn.w" if pale else "blk", [[0.0195, 0.0], [0.0212, 0.003], [0.0205, 0.0085], [0.0150, 0.0092], [0.0140, 0.0078], [0.0, 0.0078]], 14, at)
	for q: Array in [[0, -1.0, 2, true], [5, -1.0, 4, false], [7, -1.0, 3, false], [11, -1.0, 5, true], [0, 1.0, 1, false], [4, 1.0, 2, true], [5, 1.0, 3, true], [7, 1.0, 3, true], [10, 1.0, 2, false], [11, 1.0, 4, false], [2, -1.0, 1, false]]:
		men.call(q[0], q[1], q[2], q[3])
	p.put_flat(die, Transform3D(Basis(Vector3.UP, 0.5), Vector3(0.17, 0.2696, 0.01)), k)
	p.put_flat(die, Transform3D(Basis(Vector3.UP, 1.2) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.215, 0.2696, -0.022)), k)
	for q: Array in [[0.30, 0.0, 0.0], [-0.10, 0.02, 1.0]]:      # two cups of leather, one on its side
		p.push(Transform3D(Basis(Vector3.UP, 0.7) * Basis(Vector3.RIGHT, PI * 0.5 * float(q[2])), Vector3(q[0], 0.263 + 0.026 * float(q[2]), q[1])))
		Parts.turn(p, "le.#3f2616", [[0.0, 0.004], [0.022, 0.0], [0.024, 0.004], [0.0275, 0.066], [0.0245, 0.066], [0.021, 0.008], [0.0, 0.007]], 16)
		p.pop()
	p.put_flat(one, Transform3D(Basis(Vector3.UP, 0.06), Vector3(0.02, 0, -0.66)), k)
	p.put_flat(two, Transform3D(Basis(Vector3.UP, -0.16), Vector3(-0.03, 0, 0.67)), k)
	return nm


## a table for one thing only: seven bowls, five of them full; the churn at the end of it, a folded cloth, a runner of linen
static func altar(k: Cd, c: Dictionary) -> String:
	var nm := "jc_altar_%s" % c["a"]
	if k.has_part(nm):
		return nm
	var w := "lq.#171210"
	var t := "silv"
	var fold := Parts.folded(k, "mu.#d2c8b2", 0.30, 0.22, 3)
	var p := k.piece(nm, 70.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.800, 0, 0)))
		Joiner.cut(p, w, Joiner.stepped(0.76, 0.758, 0.70, 0.44, 0.60), -0.024, 0.024)
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.330)))
		Joiner.cut(p, w, Joiner.apron(1.55, 0.760, 0.036, 0.080, 9), -0.011, 0.011, Vector3.RIGHT)
		p.tube(t, PackedVector3Array([Vector3(-0.775, 0.735, 0.0118), Vector3(0.775, 0.735, 0.0118)]), 0.0024, 4)
		for j in 10:
			p.lathe_z(t, Vector3(-0.775 + 0.1722 * j, 0.700, 0.0100), 0.009, 0.005, 10)
		p.pop()
		Joiner.board(p, w, -1.03, 0.758, minf(s * 0.41, s * 0.40), 1.03, 0.800, maxf(s * 0.41, s * 0.40), 0.004)
		p.tube(w, PackedVector3Array([Vector3(s * 1.040, 0.812, -0.415), Vector3(s * 1.040, 0.812, 0.415)]), 0.026, 14, true)      # (its ends roll up)
		p.tube(t, PackedVector3Array([Vector3(s * 1.028, 0.8375, -0.412), Vector3(s * 1.028, 0.8375, 0.412)]), 0.0022, 4)
	Joiner.board(p, w, -1.03, 0.758, -0.405, 1.03, 0.800, 0.405, 0.003, "ns")
	Joiner.board(p, w, -0.780, 0.180, -0.020, 0.780, 0.240, 0.020, 0.005)
	# the runner, over the edge before and behind
	var over := func(key: String, x0: float, x1: float, up: float, path: Array) -> void:
		var rows: Array = []
		for q: Array in path:
			var row := PackedVector3Array()
			for i in 13:
				var x := lerpf(x0, x1, i / 12.0)
				var hang := clampf((0.80 - float(q[1])) / 0.3, 0.0, 1.0)
				var out := signf(float(q[0])) * (up + 0.007 * hang * sin(x * 17.0 + float(q[0])))
				row.append(Vector3(x, float(q[1]) + (up if hang <= 0.0 else 0.0), float(q[0]) + (out if hang > 0.0 else 0.0)))
			rows.append(row)
		p.sheet(key, rows, false, 1.0, true)
	var way: Array = [[0.420, 0.470], [0.420, 0.58], [0.420, 0.70], [0.418, 0.790], [0.405, 0.8015], [0.20, 0.8015], [0.0, 0.8015], [-0.20, 0.8015], [-0.405, 0.8015], [-0.418, 0.790], [-0.420, 0.62], [-0.420, 0.470]]
	over.call("mu.#cfc6b0", -0.62, 0.44, 0.001, way)
	over.call("da.#5a1a1c", -0.62, 0.44, 0.0035, [[0.420, 0.478], [0.420, 0.505], [0.420, 0.535]])
	for i in 27:
		p.tube("wo.#cfc6b0", PackedVector3Array([Vector3(-0.612 + 0.0402 * i, 0.472, 0.4225), Vector3(-0.613 + 0.0402 * i, 0.430, 0.4245)]), [0.0030, 0.0013], 4)
	for j in 7:
		var at := Vector3(-0.60 + 0.166 * j, 0.8035, 0.06 + 0.012 * sin(j * 2.3))
		if j < 5:
			Parts.turn(p, t, [[0.026, 0.0], [0.031, 0.006], [0.022, 0.014], [0.040, 0.026], [0.056, 0.046], [0.061, 0.064], [0.058, 0.064], [0.052, 0.046], [0.030, 0.027], [0.0, 0.022]], 22, at)
			p.flat("li.milk", Cd.ring(20, 0.0552, v2(at.x, at.z)), at.y + 0.0555)
		else:      # (and two that have been drunk, turned over)
			Parts.turn(p, t, [[0.058, 0.0], [0.061, 0.0], [0.056, 0.018], [0.040, 0.038], [0.022, 0.050], [0.031, 0.058], [0.026, 0.064], [0.0, 0.062]], 22, at)
	# the churn
	var q := Vector3(0.80, 0.800, -0.05)
	Parts.turn(p, "wd.#3d2519", [[0.066, 0.0], [0.076, 0.006], [0.074, 0.24], [0.067, 0.47], [0.069, 0.480], [0.058, 0.480], [0.056, 0.462], [0.0, 0.462]], 22, q)
	for y: float in [0.020, 0.150, 0.300, 0.455]:
		var r := lerpf(0.0762, 0.0676, y / 0.47)
		Parts.turn(p, t, [[r, y - 0.010], [r + 0.0022, y - 0.007], [r + 0.0022, y + 0.007], [r - 0.0006, y + 0.010]], 22, q)
	Parts.turn(p, t, [[0.060, 0.478], [0.062, 0.488], [0.030, 0.498], [0.012, 0.500]], 20, q)
	p.tube("wd.#5a4028", PackedVector3Array([q + Vector3(0, 0.46, 0), q + Vector3(0, 0.625, 0)]), 0.0095, 8, true)
	Parts.turn(p, "wd.#5a4028", [[0.010, 0.622], [0.022, 0.630], [0.024, 0.642], [0.014, 0.654], [0.0, 0.656]], 12, q)
	p.put_flat(fold, Transform3D(Basis(Vector3.UP, 0.1), Vector3(-0.82, 0.800, 0.02)), k)
	return nm


## leaves and roots: a bench of thick boards, a mortar as heavy as a child, and over it, heads down, what was cut in the autumn
static func herbs(k: Cd, c: Dictionary) -> String:
	var nm := "jc_herbs_%s" % c["a"]
	if k.has_part(nm):
		return nm
	var w := "wal.o"
	var p := k.piece(nm, 60.0)
	for j in 3:
		Joiner.board(p, w, -0.750 + 0.006 * (j % 2), 0.815, -0.340 + 0.227 * j, 0.750 - 0.004 * ((j + 1) % 2), 0.860, -0.340 + 0.227 * j + 0.2255, 0.005)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.620, 0, 0)))
		Joiner.cut(p, w, Joiner.stepped(0.62, 0.815, 0.66, 0.34, 0.30), -0.024, 0.024)
		p.pop()
		Joiner.board(p, w, s * 0.690 - 0.024, 0.860, -0.335, s * 0.690 + 0.024, 1.860, -0.290, 0.005)
	Joiner.board(p, w, -0.720, 0.415, -0.260, 0.720, 0.440, 0.250, 0.004)
	for y: float in [1.480, 1.800]:
		p.tube(w, PackedVector3Array([Vector3(-0.74, y, -0.312), Vector3(0.74, y, -0.312)]), 0.013, 8, true)
	Joiner.board(p, w, -0.690, 1.180, -0.330, 0.690, 1.200, -0.190, 0.004)
	# in bunches, tied with whatever there was
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	const DRY := [["ta.#4c5236", "ta.#5d6140"], ["ta.#57502f", "ta.#8a7432"], ["ta.#3f4a38", "ta.#5b4a63"], ["ta.#5a5038", "ta.#7d4a30"], ["ta.#464c34", "ta.#a39472"], ["ta.#4e5638", "ta.#6d3f45"]]
	for j in 8:
		var o := Vector3(-0.62 + 0.177 * j, 1.800 if j % 2 == 0 else 1.480, -0.300)
		var long := 0.24 + 0.05 * sin(j * 2.1)
		var pick: Array = DRY[j % 6]
		p.tube("rope", PackedVector3Array([o + Vector3(0, 0.012, -0.012), o + Vector3(0, -0.02, 0.006), o + Vector3(0, -0.060, 0.006)]), 0.0028, 4)
		p.lathe_at("rope", v2(o.x, o.z + 0.006), PackedVector2Array([v2(0.011, o.y - 0.078), v2(0.014, o.y - 0.070), v2(0.014, o.y - 0.060), v2(0.010, o.y - 0.052)]), 9)
		for i in 15:
			var a := i * 2.399
			var r := 0.012 + 0.052 * sqrt(i / 15.0)
			var d := Vector3(cos(a) * r, 0, sin(a) * r * 0.62 + 0.012)
			var e := o + Vector3(0, -0.065 - long * rng.randf_range(0.78, 1.0), 0) + d
			p.tube(pick[0], PackedVector3Array([o + Vector3(0, -0.02, 0.006) + d * 0.12, o + Vector3(0, -0.065, 0.006) + d * 0.10, (o + e) * 0.5 + d * 0.30 + Vector3(0, -0.02, 0), e]), [0.0014, 0.0016, 0.0014, 0.0010], 4)
			for u in 4:
				var at := e.lerp(o + Vector3(0, -0.065, 0.006), 0.13 * u + 0.02) + Vector3(rng.randf_range(-0.008, 0.008), 0, rng.randf_range(-0.006, 0.006))
				p.ball(pick[1] if u < 2 else pick[0], at, rng.randf_range(0.0055, 0.0100), 5, 1.5)
	# on the shelf and under it: jars with cloth tied over them
	for q: Array in [[-0.56, 0.052, 0.105, "ad.#54402f"], [-0.42, 0.044, 0.085, "ware.3"], [-0.29, 0.050, 0.110, "ad.#5f4a37"], [0.10, 0.040, 0.080, "ware.1"], [0.24, 0.052, 0.100, "ad.#54402f"], [0.42, 0.046, 0.120, "ware.5"], [0.57, 0.050, 0.095, "ad.#5f4a37"]]:
		_covered(p, Vector3(q[0], 1.200, -0.262), q[1], q[2], q[3], "mu.#b5a98d")
	for q: Array in [[-0.46, 0.115, 0.27, "ad.#5f4a37"], [-0.16, 0.095, 0.24, "ad.#54402f"], [0.34, 0.125, 0.29, "ad.#54402f"]]:
		_covered(p, Vector3(q[0], 0.440, 0.0), q[1], q[2], q[3], "mu.#a39779")
	# the mortar, the board and its two-handed knife, what lies on it
	var m := Vector3(-0.44, 0.860, 0.06)
	Parts.turn(p, "basp", [[0.070, 0.0], [0.082, 0.010], [0.064, 0.030], [0.088, 0.090], [0.106, 0.150], [0.108, 0.162], [0.092, 0.162], [0.074, 0.090], [0.030, 0.050], [0.0, 0.046]], 26, m)
	p.flat("ta.#3f4a30", Cd.ring(18, 0.074, v2(m.x, m.z)), m.y + 0.093)
	p.tube("basp", PackedVector3Array([m + Vector3(0.018, 0.065, 0.0), m + Vector3(0.080, 0.180, 0.018), m + Vector3(0.150, 0.300, 0.036)]), [0.032, 0.019, 0.022], 12, true)
	Joiner.board(p, "oak", 0.02, 0.860, -0.14, 0.46, 0.884, 0.18, 0.006)
	for i in 40:
		var a := i * 2.399
		var r := 0.075 * sqrt(i / 40.0)
		p.ball("ta.#5d6a3c" if i % 3 else "ta.#46502f", Vector3(0.16 + cos(a) * r * 1.2, 0.886 + 0.010 * (1.0 - r / 0.075), 0.03 + sin(a) * r), 0.0075, 5, 0.5)
	p.push(Transform3D(Basis(Vector3.UP, -0.5), Vector3(0.335, 0.886, 0.02)))
	var blade := PackedVector2Array()
	for i in 13:
		var a := PI + PI * i / 12.0
		blade.append(v2(cos(a) * 0.088, 0.058 + sin(a) * 0.056))
	for i in 13:
		var a := TAU - PI * i / 12.0
		blade.append(v2(cos(a) * 0.084, 0.064 + sin(a) * 0.026))
	Joiner.cut(p, "steel", blade, -0.0012, 0.0012, Vector3.RIGHT)
	for s: float in [-1.0, 1.0]:
		Parts.turn(p, "wd.#4a3423", [[0.008, 0.0], [0.011, 0.012], [0.012, 0.038], [0.008, 0.056], [0.0, 0.060]], 10, Vector3(s * 0.086, 0.058, 0))
	p.pop()
	Parts.turn(p, "copp", [[0.040, 0.0], [0.060, 0.010], [0.074, 0.030], [0.071, 0.030], [0.056, 0.013], [0.0, 0.006]], 20, Vector3(0.60, 0.860, 0.10))
	for i in 18:
		var a := i * 2.399
		p.ball("ta.#64502c", Vector3(0.60 + cos(a) * 0.010 * sqrt(i), 0.876 + 0.004 * (i % 3), 0.10 + sin(a) * 0.010 * sqrt(i)), 0.0085, 6, 0.7)
	return nm


## where blanks are looked over: a tray as large as a table, a rake of horn, a sieve; two pails under it, one for what is good and one for what is not
static func sorting(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_sorting_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(s * 0.700, 0, 0)))
		Joiner.cut(p, w, Joiner.stepped(0.80, 0.722, 0.60, 0.30, 0.28), -0.026, 0.026)
		p.pop()
		Joiner.board(p, w, -0.900, 0.722, s * 0.432 - 0.018, 0.900, 0.800, s * 0.432 + 0.018, 0.005)
		Joiner.board(p, w, s * 0.882 - 0.018, 0.722, -0.414, s * 0.882 + 0.018, 0.800, 0.414, 0.005, "ns")
	Joiner.board(p, w, -0.700, 0.300, -0.022, 0.700, 0.380, 0.022, 0.006)
	p.bx("le.#4a3222", -0.866, 0.745, -0.416, 0.866, 0.770, 0.416, 0.0, "nsew")
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for q: Array in [[-0.52, 0.02, 0.19, 120, "goldn"], [0.02, -0.12, 0.13, 46, "goldn"], [0.50, 0.10, 0.15, 60, "silv.d"]]:
		for i in int(q[3]):
			var r := float(q[2]) * sqrt(rng.randf())
			var a := rng.randf() * TAU
			var up := 0.034 * (1.0 - r / float(q[2])) * rng.randf()
			p.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, rng.randfn(0.0, 0.10 + 6.0 * up)), Vector3(float(q[0]) + cos(a) * r, 0.7705 + up, float(q[1]) + sin(a) * r * 0.8)))
			p.lathe(q[4], PackedVector2Array([v2(0.0128, 0.0), v2(0.0132, 0.0010), v2(0.0128, 0.0022), v2(0.0, 0.0022)]), 9)
			p.pop()
	p.tube(w, PackedVector3Array([Vector3(-0.30, 0.782, 0.30), Vector3(0.06, 0.800, 0.02)]), 0.008, 8, true)      # the rake
	p.push(Transform3D(Basis(Vector3.UP, 0.91), Vector3(0.065, 0.785, 0.015)))
	Joiner.board(p, "horn.k", -0.075, -0.014, -0.004, 0.075, 0.022, 0.004, 0.002)
	p.pop()
	Parts.turn(p, "elm.g", [[0.115, 0.0], [0.118, 0.002], [0.118, 0.062], [0.112, 0.062], [0.110, 0.012]], 30, Vector3(0.62, 0.7705, -0.22))
	p.flat("mail", Cd.ring(26, 0.111, v2(0.62, -0.22)), 0.783)
	for q: Array in [[-0.36, 0.12, "goldn"], [0.30, 0.14, "fe"]]:      # staves, two hoops
		var at := Vector3(q[0], 0.0, q[1])
		Parts.turn(p, "oak", [[0.112, 0.0], [0.118, 0.004], [0.142, 0.250], [0.130, 0.250], [0.108, 0.020], [0.0, 0.020]], 22, at)
		for y: float in [0.045, 0.190]:
			var r := lerpf(0.118, 0.142, y / 0.25)
			Parts.turn(p, "fe", [[r - 0.001, y - 0.011], [r + 0.0022, y - 0.010], [r + 0.0032, y + 0.010], [r, y + 0.011]], 22, at)
		for i in 26:
			var a := i * 2.399
			p.push(Transform3D(Basis(Vector3.RIGHT, 0.35 * sin(i * 1.7)) * Basis(Vector3.BACK, 0.35 * cos(i * 2.3)), at + Vector3(cos(a) * 0.017 * sqrt(i), 0.092 + 0.006 * (i % 4), sin(a) * 0.017 * sqrt(i))))
			p.lathe(q[2], PackedVector2Array([v2(0.0128, 0.0), v2(0.0132, 0.0012), v2(0.0, 0.0022)]), 8)
			p.pop()
		p.tube("fe", PackedVector3Array([at + Vector3(-0.142, 0.235, 0), at + Vector3(-0.125, 0.300, 0.03), at + Vector3(0, 0.345, 0.05), at + Vector3(0.125, 0.300, 0.03), at + Vector3(0.142, 0.235, 0)]), 0.0045, 6)
	return nm


## a table for the whole country: six legs like bottles, a frame with a line in it, and the chart (tools/make_chart.py) under its four weights
static func charts(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var bare: bool = c["z"] == "wheel"      # (the Room of Maps has laid its own there)
	var nm := "jc_charts_%s_%s" % [w, c["a"] + ("b" if bare else "")]
	if k.has_part(nm):
		return nm
	var t: String = c["t"]
	var p := k.piece(nm, 90.0)
	for x: float in [-1.34, 0.0, 1.34]:
		for s: float in [-1.0, 1.0]:
			Joiner.post(p, w, Vector3(x, 0, s * 0.86), 0.780, 0.056, "vase", 16)
			Joiner.board(p, w, x - 0.052, 0.780, s * 0.86 - 0.052, x + 0.052, 0.890, s * 0.86 + 0.052, 0.006)
			Parts.turn(p, t, [[0.036, 0.0], [0.047, 0.004], [0.047, 0.020], [0.037, 0.025]], 16, Vector3(x, 0, s * 0.86))
		Joiner.rung(p, w, Vector3(x, 0.135, -0.86), Vector3(x, 0.135, 0.86), 0.020)
	Joiner.rung(p, w, Vector3(-1.34, 0.135, 0), Vector3(0, 0.135, 0), 0.020)
	Joiner.rung(p, w, Vector3(0, 0.135, 0), Vector3(1.34, 0.135, 0), 0.020)
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.890)))
		for x: float in [-0.67, 0.67]:
			p.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, 0)))
			Joiner.cut(p, w, Joiner.apron(1.236, 0.890, 0.045, 0.085, 5), -0.013, 0.013, Vector3.RIGHT)
			p.pop()
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 1.372, 0, 0)))
		Joiner.cut(p, w, Joiner.apron(1.616, 0.890, 0.045, 0.085, 6), -0.013, 0.013, Vector3.RIGHT)
		p.pop()
	Joiner._inlaid(p, c, 3.04, 2.04, 0.890, 0.945, 0.085)
	if bare:
		return nm
	p.push(Transform3D(Basis(Vector3.UP, 0.025), Vector3(-0.06, 0.9425, 0.02)))
	p.piece_of("pi.realm", Vector3(-1.02, 0.0, 0.701), Vector3(1.02, 0.0, 0.701), Vector3(1.02, 0.0, -0.701), Vector3(-1.02, 0.0, -0.701), Rect2(0, 0, 1, 1))
	p.sheet("parch", [PackedVector3Array([Vector3(1.02, 0.0004, 0.701), Vector3(1.02, 0.0004, -0.701)]), PackedVector3Array([Vector3(1.055, 0.010, 0.700), Vector3(1.055, 0.010, -0.702)]), PackedVector3Array([Vector3(1.066, 0.036, 0.699), Vector3(1.066, 0.036, -0.703)]),
		PackedVector3Array([Vector3(1.044, 0.052, 0.698), Vector3(1.044, 0.052, -0.704)]), PackedVector3Array([Vector3(1.024, 0.040, 0.698), Vector3(1.024, 0.040, -0.704)])], false, 1.0, true)      # (its right edge rolls up again)
	for q: Array in [[-0.96, -0.64, 0], [-0.95, 0.63, 1], [0.93, 0.62, 2], [0.92, -0.62, 0]]:      # a stone, a lion that is a lump by now, a lump that was never a lion
		match int(q[2]):
			0: Parts.turn(p, "bron", [[0.034, 0.0], [0.038, 0.006], [0.034, 0.020], [0.014, 0.026], [0.014, 0.038], [0.020, 0.046], [0.014, 0.056], [0.0, 0.058]], 18, Vector3(q[0], 0.001, q[1]))
			1: p.ball("basp", Vector3(q[0], 0.022, q[1]), 0.044, 14, 0.52)
			_: p.ball("serp", Vector3(q[0], 0.024, q[1]), 0.040, 12, 0.62)
	for s: float in [-1.0, 1.0]:      # a pair of dividers, standing where the stair is
		p.tube(t, PackedVector3Array([Vector3(-0.650, 0.088, -0.400), Vector3(-0.650 + s * 0.012, 0.060, -0.396), Vector3(-0.650 + s * 0.040, 0.001, -0.380 + 0.02 * s)]), [0.0042, 0.0034, 0.0010], 6)
	p.ball(t, Vector3(-0.650, 0.090, -0.400), 0.0068, 8)
	Joiner.board(p, "horn.w", 0.10, 0.0012, 0.40, 0.62, 0.0052, 0.436, 0.001)
	p.pop()
	Joiner.pens(p, Vector3(1.30, 0.942, -0.70), "gz.#1f4a52", 5)
	Joiner.ink(p, Vector3(1.20, 0.942, -0.80))
	for j in 3:
		Joiner.roll(p, Vector3(1.24, 0.965 + 0.040 * float(j == 2), 0.30 + 0.05 * j - 0.075 * float(j == 2)), PI * 0.5 + 0.06 * j, 0.80, 0.023, 3, "wo.#" + str(c["b"]))
	return nm


# ------------------------------------------------------------------ to keep things in, to hang them on
## a pane on four sides and a lid. In the library a book is kept in it, in the ushers' room a glove
static func case(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var glove: bool = c["z"] != "divan"
	var nm := "jc_case_%s_%s_%s" % [w, c["a"], glove]
	if k.has_part(nm):
		return nm
	var pad := Parts.cushion(k, "vt.#" + str(c["a"]), 0.56, 0.38, 0.060, "wo.#" + str(c["a"]))
	var p := k.piece(nm, 60.0)
	var t := "bron"
	for x: float in [-0.390, 0.390]:
		for zz: float in [-0.250, 0.250]:
			Joiner.post(p, w, Vector3(x, 0, zz), 0.795, 0.024, "bead", 12)
			p.bx(t, x + signf(x) * 0.018 - 0.006, 0.885, zz + signf(zz) * 0.018 - 0.006, x + signf(x) * 0.018 + 0.006, 1.470, zz + signf(zz) * 0.018 + 0.006, 0.0015)
	for s: float in [-1.0, 1.0]:
		Joiner.rung(p, w, Vector3(-0.39, 0.150, s * 0.25), Vector3(0.39, 0.150, s * 0.25), 0.012)
		Joiner.rung(p, w, Vector3(s * 0.39, 0.190, -0.25), Vector3(s * 0.39, 0.190, 0.25), 0.012)
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.262)))
		Joiner.cut(p, w, Joiner.apron(0.750, 0.845, 0.050, 0.055, 5), -0.010, 0.010, Vector3.RIGHT)
		p.pop()
		p.push(Transform3D(Basis(Vector3.UP, s * PI * 0.5), Vector3(s * 0.402, 0, 0)))
		Joiner.cut(p, w, Joiner.apron(0.470, 0.845, 0.050, 0.055, 3), -0.010, 0.010, Vector3.RIGHT)
		p.pop()
		p.quad("glass", Vector3(-0.402, 0.886, s * 0.2665), Vector3(0.402, 0.886, s * 0.2665), Vector3(0.402, 1.462, s * 0.2665), Vector3(-0.402, 1.462, s * 0.2665), Vector3(0, 0, s))
		p.quad("glass", Vector3(s * 0.4065, 0.886, -0.262), Vector3(s * 0.4065, 0.886, 0.262), Vector3(s * 0.4065, 1.462, 0.262), Vector3(s * 0.4065, 1.462, -0.262), Vector3(s, 0, 0))
		for y: float in [0.8875, 1.464]:
			p.bx(t, -0.402, y - 0.005, s * 0.268 - 0.006, 0.402, y + 0.005, s * 0.268 + 0.006, 0.001)
			p.bx(t, s * 0.408 - 0.006, y - 0.005, -0.262, s * 0.408 + 0.006, y + 0.005, 0.262, 0.001)
	Joiner.board(p, w, -0.440, 0.845, -0.300, 0.440, 0.885, 0.300, 0.007)
	Joiner.board(p, w, -0.436, 1.470, -0.296, 0.436, 1.498, 0.296, 0.006)
	Joiner.board(p, w, -0.380, 1.498, -0.240, 0.380, 1.518, 0.240, 0.006)
	Joiner.board(p, w, -0.310, 1.518, -0.170, 0.310, 1.536, 0.170, 0.005)
	p.put_flat(pad, Transform3D(Basis.IDENTITY, Vector3(0, 0.885, 0)), k)
	if not glove:      # the copy that came back, open where they differ
		for e: float in [-1.0, 1.0]:
			p.push(Transform3D(Basis(Vector3.BACK, -e * 0.12), Vector3(0, 0.948, 0.0)))
			p.bx("le.#4a1f1a", minf(0.0, e * 0.166), -0.005, -0.126, maxf(0.0, e * 0.166), 0.0, 0.126, 0.001)
			p.bx("pp.#c4b490", minf(0.0, e * 0.158), 0.0, -0.118, maxf(0.0, e * 0.158), 0.024, 0.118, 0.002, "b")
			Joiner.leaf(p, Vector3(e * 0.079, 0.0246, 0.0), 0.0, 0.150, 0.226, 3 if e < 0.0 else 4)
			p.pop()
		p.tube("wo.#7d1f1c", PackedVector3Array([Vector3(0.012, 0.976, -0.120), Vector3(0.016, 0.980, 0.05), Vector3(0.034, 0.974, 0.128), Vector3(0.052, 0.930, 0.168)]), 0.0022, 4)
		return nm
	# a lady's glove, the left one, laid flat and quite empty: thin, limp, its cuff open and stitched with gold
	var skin_ := "le.#5d5268"
	p.push(Transform3D(Basis(Vector3.UP, 0.42), Vector3(0.0, 0.945, 0.02)))
	var rows: Array = []
	for q: Array in [[0.205, 0.066, 0.0100], [0.198, 0.060, 0.0075], [0.150, 0.046, 0.0060], [0.105, 0.035, 0.0055], [0.075, 0.030, 0.0058], [0.040, 0.034, 0.0066], [0.010, 0.039, 0.0068], [-0.018, 0.040, 0.0060]]:      # [how far from the knuckles, half as wide, half as thick]
		var row := PackedVector3Array()
		for i in 25:
			var a := TAU * i / 24.0
			row.append(Vector3(cos(a) * float(q[1]), float(q[2]) * (1.0 + signf(sin(a)) * pow(absf(sin(a)), 0.7)) + 0.0016 * sin(cos(a) * 7.0 + float(q[0]) * 30.0) * maxf(0.0, sin(a)), q[0]))
		rows.append(row)
	p.sheet(skin_, rows, true, 1.0, true)
	var hem: Array = []
	for j in 3:
		var row := PackedVector3Array()
		for i in 25:
			row.append((rows[0] as PackedVector3Array)[i].lerp((rows[2] as PackedVector3Array)[i], 0.05 + 0.13 * j) * Vector3(1.012, 1.0, 1.0) + Vector3(0, 0.0007, 0))
		hem.append(row)
	p.sheet("br.gold", hem, true, 1.0, true)
	for q: Array in [[-0.0295, -0.16, 0.066, 0.0098, 0.10], [-0.0100, -0.05, 0.080, 0.0102, -0.06], [0.0100, 0.02, 0.076, 0.0100, 0.05], [0.0290, 0.13, 0.058, 0.0090, 0.22]]:      # [where it springs, which way it lies, how long, half as wide, how it bends]
		var fr: Array = []
		for j in 7:
			var far := j / 6.0
			var g: float = float(q[1]) + float(q[4]) * far
			var at := Vector3(float(q[0]) + sin(g) * float(q[2]) * far, 0.0, -0.012 - cos(g) * float(q[2]) * far)
			var half: float = float(q[3]) * (1.0 if far < 0.8 else sqrt(maxf(0.02, 1.0 - pow((far - 0.8) / 0.2, 2.0))))
			var row := PackedVector3Array()
			for i in 13:
				var a := TAU * i / 12.0
				row.append(at + Vector3(cos(g) * cos(a) * half, 0.0048 * minf(1.0, half / 0.006) * (1.0 + sin(a)) + 0.001, sin(g) * cos(a) * half))
			fr.append(row)
		p.sheet(skin_, fr, true, 1.0, true)
	var th: Array = []
	for q: Array in [[0.026, 0.066, 0.0130], [0.040, 0.046, 0.0125], [0.053, 0.022, 0.0112], [0.060, -0.004, 0.0100], [0.0615, -0.016, 0.0070], [0.0618, -0.021, 0.0020]]:
		var row := PackedVector3Array()
		for i in 13:
			var a := TAU * i / 12.0
			row.append(Vector3(float(q[0]) + cos(a) * float(q[2]) * 0.92, 0.0046 * minf(1.0, float(q[2]) / 0.006) * (1.0 + sin(a)) + 0.0012, float(q[1]) + cos(a) * float(q[2]) * 0.38))
		th.append(row)
	p.sheet(skin_, th, true, 1.0, true)
	for x: float in [-0.0195, 0.0, 0.0195]:      # the three seams on its back
		p.tube("wo.#a8914e", PackedVector3Array([Vector3(x, 0.0128, -0.006), Vector3(x * 0.96, 0.0142, 0.020), Vector3(x * 0.84, 0.0130, 0.052)]), [0.0010, 0.0012, 0.0004], 4)
	for j in 3:
		p.ball("pearl", Vector3(0.012, 0.0128 + 0.001 * j, 0.092 + 0.022 * j), 0.0040, 8)
	p.pop()
	return nm


## the linen: a hamper with its lid awry, a flat basket with what has been folded
static func creel(k: Cd, c: Dictionary) -> String:
	var nm := "jc_creel_%s" % c["b"]
	if k.has_part(nm):
		return nm
	var one := Parts.folded(k, "mu.#cdc3aa", 0.29, 0.21, 5)
	var two := Parts.folded(k, "wo.#" + str(c["b"]), 0.31, 0.23, 3)
	var p := k.piece(nm, 50.0)
	p.push(Transform3D(Basis.IDENTITY, Vector3(-0.235, 0, -0.02)))
	Parts.turn(p, "wick", [[0.0, 0.010], [0.190, 0.010], [0.200, 0.020], [0.228, 0.260], [0.236, 0.480], [0.232, 0.540], [0.222, 0.540], [0.214, 0.440], [0.0, 0.430]], 34)
	for q: Array in [[0.202, 0.020, 0.012], [0.231, 0.300, 0.009], [0.232, 0.540, 0.014]]:
		var l := Cd.lay3(Cd.ring(34, q[0]), q[1])
		l.append(l[0])
		p.tube("cane", l, q[2], 7)
	for s: float in [-1.0, 1.0]:      # its ears
		p.tube("cane", PackedVector3Array([Vector3(s * 0.228, 0.400, -0.060), Vector3(s * 0.262, 0.430, -0.040), Vector3(s * 0.272, 0.442, 0.0), Vector3(s * 0.262, 0.430, 0.040), Vector3(s * 0.228, 0.400, 0.060)]), 0.0085, 7)
	Parts.cloth(p, "mu.#c9bfa6", 0.34, 0.42, 20, 12, func(u: float, v: float) -> Vector3:      # (a sheet that would not go in: over the rim, and down)
		var a := lerpf(0.95, 1.75, u) + 0.03 * sin(v * 5.0)
		var r := 0.262 + 0.010 * sin(u * 19.0 + 0.8) * (0.3 + v)
		if v < 0.25:
			var q := v * 4.0
			return Vector3(cos(a) * lerpf(0.14, r, q), 0.546 + 0.022 * sin(q * PI) + 0.012 * (1.0 - q) + 0.004 * sin(u * 11.0) * q, sin(a) * lerpf(0.14, r, q))
		return Vector3(cos(a) * r, 0.546 - (v - 0.25) * 0.33 - 0.03 * u * v, sin(a) * r), true, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.13) * Basis(Vector3.UP, 0.4), Vector3(0.0, 0.586, 0.004)))      # the lid, awry
	Parts.turn(p, "wick", [[0.240, -0.006], [0.246, 0.004], [0.200, 0.030], [0.090, 0.052], [0.0, 0.056]], 34)
	var rim := Cd.lay3(Cd.ring(34, 0.242), 0.0)
	rim.append(rim[0])
	p.tube("cane", rim, 0.010, 7)
	p.tube("cane", PackedVector3Array([Vector3(-0.040, 0.050, 0), Vector3(-0.026, 0.080, 0), Vector3(0.026, 0.080, 0), Vector3(0.040, 0.050, 0)]), 0.0070, 7)
	p.pop()
	p.pop()
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.245, 0, 0.02)))
	p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.88)), Vector3.ZERO))
	Parts.turn(p, "wick", [[0.0, 0.008], [0.190, 0.008], [0.200, 0.016], [0.246, 0.170], [0.250, 0.186], [0.238, 0.186], [0.230, 0.166], [0.196, 0.040], [0.0, 0.036]], 34)
	var l := Cd.lay3(Cd.ring(34, 0.245), 0.186)
	l.append(l[0])
	p.tube("cane", l, 0.012, 7)
	p.pop()
	for s: float in [-1.0, 1.0]:
		p.tube("cane", PackedVector3Array([Vector3(s * 0.240, 0.180, -0.055), Vector3(s * 0.262, 0.226, -0.034), Vector3(s * 0.268, 0.240, 0.0), Vector3(s * 0.262, 0.226, 0.034), Vector3(s * 0.240, 0.180, 0.055)]), 0.0080, 7)
	p.put_flat(one, Transform3D(Basis(Vector3.UP, 0.08), Vector3(0, 0.060, 0)), k)
	p.put_flat(two, Transform3D(Basis(Vector3.UP, -0.10), Vector3(0.01, 0.200, 0.01)), k)
	p.pop()
	return nm


## a line of blade, in the plane z 0, its socket at the origin and its point up: half of it as [x, y], the other half is the same or, for an axe, its own
static func _blade(p: Cd, right: Array, left: Array, t := 0.006) -> void:
	var l := PackedVector2Array()
	for q: Array in left:
		l.append(v2(-float(q[0]), q[1]))
	for j in range(right.size() - 1, -1, -1):
		l.append(v2(right[j][0], right[j][1]))
	Joiner.cut(p, "steel", l, -t * 0.5, t * 0.5)


## what a gate company has at hand: spears, two axes with a beard, a fork for riders; a shield of hide. The shafts are black where they are held
static func arms(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_arms_" + w
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 70.0)
	for x: float in [-0.820, 0.820]:
		Joiner.board(p, w, x - 0.048, 0.0, -0.130, x + 0.048, 1.740, -0.040, 0.010)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))
		Joiner.cut(p, w, PackedVector2Array([v2(-0.170, 0.0), v2(-0.170, 0.050), v2(-0.110, 0.050), v2(-0.110, 0.095), v2(0.130, 0.095), v2(0.130, 0.0)]), -0.030, 0.030, Vector3.RIGHT)
		p.pop()
	Joiner.board(p, w, -0.880, 0.050, -0.110, 0.880, 0.135, 0.120, 0.008)
	for y: float in [0.800, 1.520]:      # two rails with a mouth for every shaft
		var l := PackedVector2Array([v2(-0.860, -0.130), v2(-0.860, 0.060)])
		for j in 6:
			var x := -0.62 + 0.248 * j
			for i in 7:
				var a := PI - PI * i / 6.0
				l.append(v2(x + cos(a) * 0.024, 0.032 - sin(a) * 0.024 * 1.2))
			l.append(v2(x + 0.024, 0.060))
		l.append_array([v2(0.860, 0.060), v2(0.860, -0.130)])
		p.prism(w, l, y, y + 0.040, {"bot": true})
	for j in 6:
		var x := -0.62 + 0.248 * j
		var h: float = [2.02, 1.86, 2.10, 1.98, 1.84, 2.06][j]
		var o := Vector3(x, 0.135, 0.022)
		p.tube("wd.#5a4430", PackedVector3Array([o, o + Vector3(0, h * 0.5, 0), o + Vector3(0, h, 0)]), [0.0165, 0.0180, 0.0150], 10, true)
		for i in 9:      # the hold, wound with hide
			p.lathe_at("le.#2c1d14", v2(o.x, o.z), PackedVector2Array([v2(0.0182, 1.02 + 0.020 * i), v2(0.0204, 1.030 + 0.020 * i), v2(0.0182, 1.040 + 0.020 * i)]), 10)
		Parts.turn(p, "steel", [[0.0170, -0.09], [0.0195, -0.085], [0.0170, -0.03], [0.0130, 0.012], [0.0, 0.016]], 10, o + Vector3(0, h, 0))
		p.push(Transform3D(Basis(Vector3.UP, 0.20 * sin(j * 2.6)), o + Vector3(0, h, 0)))
		match j:
			1, 4:      # an axe with a beard
				_blade(p, [[0.012, -0.075], [0.020, -0.030], [0.030, 0.0], [0.022, 0.020], [0.0, 0.140]], [[0.012, -0.075], [0.050, -0.110], [0.098, -0.165], [0.128, -0.070], [0.128, 0.030], [0.104, 0.125], [0.062, 0.060], [0.024, 0.036]], 0.008)
			3:      # a fork
				for s: float in [-1.0, 1.0]:
					p.tube("steel", PackedVector3Array([Vector3(0, -0.02, 0), Vector3(s * 0.045, 0.020, 0), Vector3(s * 0.066, 0.080, 0), Vector3(s * 0.058, 0.215, 0)]), [0.010, 0.0085, 0.0070, 0.0015], 7)
			_:      # a leaf with a rib
				var leaf_: Array = [[0.009, 0.0], [0.016, 0.026], [0.029, 0.070], [0.028, 0.115], [0.016, 0.185], [0.0, 0.250]]
				_blade(p, leaf_, leaf_.slice(0, 5))
				p.tube("steel", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 0.11, 0), Vector3(0, 0.235, 0)]), [0.0075, 0.0052, 0.0014], 6)
		p.pop()
		if j % 2 == 0:      # horsehair under the head, to keep the hands dry
			for i in 30:
				var a := i * 2.399
				var d := Vector3(cos(a), 0, sin(a))
				var out := 0.018 + 0.014 * fposmod(i * 0.618, 1.0)
				var down := 0.215 + 0.050 * sin(i * 1.9)
				p.tube("wo.#5a1c15" if i % 3 else "wo.#33100d", PackedVector3Array([o + Vector3(0, h - 0.084, 0) + d * 0.014, o + Vector3(0, h - 0.098, 0) + d * (out + 0.004), o + Vector3(0, h - 0.150, 0) + d * out, o + Vector3(0, h - down, 0) + d * (out * 0.72) + Vector3(0.004 * sin(i * 1.3), 0, 0.004 * cos(i * 2.2))]), [0.0040, 0.0052, 0.0044, 0.0010], 5)
			p.lathe_at("le.#2c1d14", v2(o.x, o.z), PackedVector2Array([v2(0.0170, o.y + h - 0.096), v2(0.0215, o.y + h - 0.090), v2(0.0215, o.y + h - 0.078), v2(0.0170, o.y + h - 0.072)]), 12)
	# the shield, on its peg
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.05), Vector3(0.18, 0.455, 0.105)))
	p.lathe_z("hide.#3d2a1b", Vector3(0, 0, -0.012), 0.295, 0.030, 34, true)
	p.lathe_z("iron", Vector3(0, 0, 0.004), 0.068, 0.052, 22)
	var l2 := Cd.up3(Cd.ring(34, 0.292), -0.008)
	l2.append(l2[0])
	p.tube("iron", l2, 0.0085, 6)
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		p.ball("iron", Vector3(cos(a) * 0.205, sin(a) * 0.205, 0.0095), 0.011, 8, 0.6)
	p.pop()
	return nm


## bows: five of them on pegs, horn and sinew, three strung and two resting; under them the arrows
static func bows(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_bows_%s_%s" % [w, c["a"]]
	if k.has_part(nm):
		return nm
	var t: String = c["t"]
	var p := k.piece(nm, 70.0)
	for x: float in [-0.810, 0.810]:
		Joiner.post(p, w, Vector3(x, 0.050, -0.060), 1.760, 0.030, "bead", 12)
		Joiner.board(p, w, x - 0.036, 0.0, -0.155, x + 0.036, 0.052, 0.150, 0.010)
	p.bx("wo.#" + str(c["a"]), -0.785, 0.640, -0.084, 0.785, 1.720, -0.072, 0.004)
	Joiner.board(p, w, -0.780, 0.026, -0.105, 0.780, 0.052, 0.115, 0.006)
	Joiner.board(p, w, -0.780, 0.300, 0.060, 0.780, 0.330, 0.084, 0.006)
	for x: float in [-0.700, -0.230, 0.230, 0.700]:
		Joiner.rung(p, w, Vector3(x, 0.315, -0.060), Vector3(x, 0.315, 0.066), 0.010)
	Joiner.rung(p, w, Vector3(-0.800, 0.315, -0.060), Vector3(0.800, 0.315, -0.060), 0.012)
	for y: float in [0.600, 1.690]:
		Joiner.board(p, w, -0.790, y, -0.092, 0.790, y + 0.060, -0.046, 0.006)
	for j in 5:
		var y := 1.560 - 0.195 * j
		var strung := j % 2 == 0
		var line: Array = []
		var radii: Array = []
		for i in 25:
			var u := i / 12.0 - 1.0
			var a := absf(u)
			var up := 0.105 * (1.0 - a * a * 1.25) + 0.085 * smoothstep(0.72, 1.0, a)      # (the ears bend back)
			if not strung:
				up = -0.055 * (1.0 - a * a * 1.9) + 0.030 * smoothstep(0.80, 1.0, a)
			line.append(Vector3(u * (0.640 if strung else 0.600), y - 0.055 + up, -0.030))
			radii.append(lerpf(0.0125, 0.0055, a) + (0.004 if a < 0.10 else 0.0))
		p.tube("horn.k" if j % 2 == 0 else "wd.#4a2f1d", PackedVector3Array(line), radii, 8, true)
		p.tube("le.#" + str(c["b"]), PackedVector3Array([line[11], line[12], line[13]]), 0.0185, 9)
		for s: int in [0, 24]:
			p.ball("horn.w", line[s], 0.0082, 8)
		var a0: Vector3 = line[1]
		var b0: Vector3 = line[23]
		if strung:
			p.tube("mu.#c9bfa6", PackedVector3Array([a0, b0]), 0.0013, 4)
		else:
			p.tube("mu.#c9bfa6", PackedVector3Array([a0, a0.lerp(b0, 0.25) + Vector3(0, -0.085, 0.004), a0.lerp(b0, 0.5) + Vector3(0, -0.115, 0.004), a0.lerp(b0, 0.75) + Vector3(0, -0.085, 0.004), b0]), 0.0013, 4)
		for x: float in [-0.30, 0.30]:
			p.tube(t, PackedVector3Array([Vector3(x, y - 0.010 if strung else y - 0.108, -0.070), Vector3(x, y - 0.006 if strung else y - 0.104, -0.012)]), 0.0050, 6, true)
	# three quivers, of three animals
	for j in 3:
		var x := -0.46 + 0.46 * j
		p.push(Transform3D(Basis(Vector3.RIGHT, 0.06) * Basis(Vector3.BACK, 0.05 * (j - 1)), Vector3(x, 0.052, 0.010)))
		p.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.62)), Vector3.ZERO))
		Parts.turn(p, ["le.#3a2416", "le.#4f2a1e", "hide.#5a4a36"][j], [[0.0, 0.004], [0.066, 0.0], [0.072, 0.010], [0.082, 0.260], [0.094, 0.460], [0.088, 0.462], [0.074, 0.200], [0.0, 0.19]], 22)
		for y: float in [0.040, 0.420]:
			var r := lerpf(0.073, 0.0925, y / 0.46)
			Parts.turn(p, t, [[r, y - 0.012], [r + 0.0024, y - 0.010], [r + 0.0034, y + 0.010], [r + 0.001, y + 0.012]], 22)
		p.pop()
		for i in 9:
			var a := i * 2.399
			var q := Vector3(cos(a) * 0.020 * sqrt(i), 0.20, sin(a) * 0.012 * sqrt(i))
			var e := q * Vector3(1.35, 0, 1.35) + Vector3(0, 0.600 + 0.018 * sin(i * 2.2), 0)
			p.tube("wd.#8a6f4c", PackedVector3Array([q, e]), 0.0030, 5)
			p.ball("horn.k", e + Vector3(0, 0.003, 0), 0.0042, 6)
			for f in 3:
				var g := TAU * f / 3.0 + i
				var d := Vector3(cos(g), 0, sin(g))
				var key: String = ["wo.#b9ad92", "wo.#5c5344", "wo.#" + str(c["a"])][(i + (1 if f > 0 else 0)) % 3]
				for flip: float in [1.0, -1.0]:
					p.quad(key, e + d * 0.0028 + Vector3(0, -0.016, 0), e + d * 0.0130 + Vector3(0, -0.026, 0), e + d * 0.0105 + Vector3(0, -0.082, 0), e + d * 0.0028 + Vector3(0, -0.090, 0), d.cross(Vector3.UP) * flip)
		p.pop()
	return nm


## a box with a lid, in a corner behind a screen; whoever does not know what it is asks
static func privy(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var nm := "jc_privy_" + w
	if k.has_part(nm):
		return nm
	var t: String = c["t"]
	var fold := Parts.folded(k, "mu.#cdc3aa", 0.20, 0.15, 4)
	var p := k.piece(nm, 40.0)
	for q: Array in [[0.0, Vector3(0, 0, 0.270), 0.620, 2], [PI * 0.5, Vector3(0.310, 0, -0.030), 0.600, 2], [-PI * 0.5, Vector3(-0.310, 0, -0.030), 0.600, 2]]:
		p.push(Transform3D(Basis(Vector3.UP, q[0]), q[1]))
		panelled(p, w, "wd.#4a2f1d", -float(q[2]) * 0.5, 0.0, float(q[2]) * 0.5, 0.425, q[3], t, 0.050)
		p.pop()
	Joiner.board(p, w, -0.330, 0.425, -0.340, 0.330, 0.447, 0.292, 0.006)
	Joiner.board(p, w, -0.270, 0.447, -0.215, 0.270, 0.470, 0.262, 0.009)      # the lid
	Parts.turn(p, t, [[0.010, 0.0], [0.007, 0.008], [0.016, 0.020], [0.014, 0.030], [0.0, 0.034]], 14, Vector3(0, 0.470, 0.215))
	for x: float in [-0.17, 0.17]:
		p.bx(t, x - 0.030, 0.4695, -0.228, x + 0.030, 0.4725, -0.170, 0.0008)
		p.tube(t, PackedVector3Array([Vector3(x - 0.030, 0.4735, -0.218), Vector3(x + 0.030, 0.4735, -0.218)]), 0.0045, 7, true)
	# its back: two niches
	var holes: Array = []
	for x: float in [-0.150, 0.150]:
		holes.append(Cd.moved(Cd.outline("ogee", 0.215, 0.300, 7), v2(x, 0.640)))
	p.skin(w, -0.330, 0.330, 0.447, 1.020, holes, -0.236)
	for l: PackedVector2Array in holes:
		p.rule(w, Cd.up3(l, -0.236), Cd.up3(l, -0.330), -1.0, true, 0.8)
		var line := Cd.up3(Cd.grow(l, 0.008, true), -0.2348)
		line.append(line[0])
		p.tube(t, line, 0.0020, 4)
	p.bx("wd.#3a2416", -0.328, 0.450, -0.352, 0.328, 1.020, -0.330, 0.0, "tb")
	for x: float in [-0.326, 0.326]:
		Joiner.board(p, w, x - 0.004, 0.447, -0.352, x + 0.004, 1.020, -0.238, 0.0)
	Joiner.board(p, w, -0.345, 1.020, -0.356, 0.345, 1.046, -0.222, 0.006)
	p.put_flat(fold, Transform3D(Basis(Vector3.UP, 0.05) * Basis.from_scale(Vector3(0.92, 1.0, 0.55)), Vector3(-0.150, 0.641, -0.283)), k)
	Joiner.pot(p, Vector3(0.112, 0.640, -0.285), 0.034, 0.120, "gz.#1f4a52")
	Joiner.pot(p, Vector3(0.186, 0.640, -0.280), 0.028, 0.085, "ware.2")
	return nm


## the outline of a vessel, foot at y 0: half of it as [r, y] from the foot up; the way round that Cd.outline goes
static func vessel(prof: Array, s := 1.0) -> PackedVector2Array:
	var l := PackedVector2Array()
	for q: Array in prof:
		l.append(v2(float(q[0]) * s, float(q[1]) * s))
	for j in range(prof.size() - 1, -1, -1):
		l.append(v2(-float(prof[j][0]) * s, float(prof[j][1]) * s))
	if signf(Cd.area2(l)) != signf(Cd.area2(Cd.outline("round", 1.0, 1.0, 6))):
		l.reverse()
	return l


## THE WALL OF FLASKS: fifteen niches, and no two of one shape: each is the outline of what stands in it, a thumb's breadth larger. If anything is ever put back in the wrong place, one sees it
static func flasks(k: Cd, c: Dictionary) -> String:
	var nm := "jc_flasks_%s" % c["z"]
	if k.has_part(nm):
		return nm
	var w := "wal"
	var t := "gilt"
	var face := "lq.#2c1210"
	var back := "lw.#a8842e"
	var p := k.piece(nm, 80.0)
	# below, five doors; above, the board with the niches
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.235)))
	panelled(p, w, "wd.#4a2f1d", -1.385, 0.060, 1.385, 0.500, 5, t, 0.055)
	for j in 5:
		p.lathe_z(t, Vector3(-1.385 + 0.543 * j + 0.075, 0.280, 0.0), 0.014, 0.016, 12)
	p.pop()
	Joiner.board(p, w, -1.400, 0.0, -0.250, 1.400, 0.062, 0.255, 0.010)
	for s: float in [-1.0, 1.0]:
		Joiner.board(p, w, s * 1.385 - 0.014, 0.062, -0.250, s * 1.385 + 0.014, 2.442, 0.236, 0.005)
	Joiner.board(p, w, -1.400, 0.498, -0.250, 1.400, 0.536, 0.258, 0.008)
	Joiner.board(p, w, -1.430, 2.440, -0.250, 1.430, 2.480, 0.262, 0.010)
	Joiner.board(p, w, -1.410, 2.480, -0.250, 1.410, 2.510, 0.240, 0.008)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.228)))
	Joiner.cut(p, w, Joiner.apron(2.780, 2.440, 0.030, 0.075, 15), -0.012, 0.012, Vector3.RIGHT)
	p.pop()
	const SHAPES := [
		[[0.060, 0.0], [0.064, 0.018], [0.036, 0.034], [0.080, 0.080], [0.112, 0.150], [0.100, 0.215], [0.050, 0.262], [0.026, 0.310], [0.024, 0.400], [0.040, 0.420], [0.040, 0.440]],      # a bottle with a long neck
		[[0.070, 0.0], [0.074, 0.020], [0.050, 0.036], [0.110, 0.120], [0.142, 0.220], [0.128, 0.300], [0.082, 0.352], [0.086, 0.390], [0.104, 0.405]],      # a jar
		[[0.080, 0.0], [0.084, 0.018], [0.034, 0.040], [0.026, 0.110], [0.050, 0.140], [0.130, 0.180], [0.156, 0.250], [0.162, 0.290]],      # a bowl on a foot
		[[0.052, 0.0], [0.056, 0.016], [0.030, 0.034], [0.092, 0.110], [0.086, 0.175], [0.034, 0.215], [0.066, 0.262], [0.062, 0.300], [0.022, 0.335], [0.018, 0.430], [0.030, 0.445]],      # a gourd in two storeys
		[[0.090, 0.0], [0.096, 0.020], [0.088, 0.034], [0.118, 0.100], [0.120, 0.180], [0.074, 0.252], [0.060, 0.330], [0.090, 0.400], [0.098, 0.420]],      # a vase with a wide mouth
	]
	const WARE := ["gz.#1d5a5c", "ware.2", "jad", "gz.#27406b", "al.o", "copp", "ware.5", "gz.#5a2030", "silv.d", "al.r", "ware.1", "gz.#2c4a30", "bron.v", "ware.6", "gz.#8a6a24"]
	var holes: Array = []
	var stand_: Array = []
	for j in 3:
		for i in 5:
			var n := (i + j * 2) % 5
			var at := v2(-1.100 + 0.550 * i, 0.620 + 0.590 * j)
			holes.append(Cd.moved(vessel(SHAPES[n], 1.02), at))
			stand_.append([n, at])
	p.skin(face, -1.372, 1.372, 0.536, 2.442, holes, 0.170)
	for l: PackedVector2Array in holes:
		p.rule(back, Cd.up3(l, 0.170), Cd.up3(l, -0.060), -1.0, true, 0.9)
		var line := Cd.up3(Cd.grow(l, 0.010, true), 0.1712)
		line.append(line[0])
		p.tube(t, line, 0.0032, 5)
	p.bx(back, -1.372, 0.540, -0.080, 1.372, 2.440, -0.060, 0.0, "tbewn")
	for j in 4:      # gilt lines between the rows, and a small star where they are crossed
		var y := 0.572 + 0.590 * j
		p.tube(t, PackedVector3Array([Vector3(-1.360, y, 0.1712), Vector3(1.360, y, 0.1712)]), 0.0022, 4)
		for i in 6:
			p.lathe_z(t, Vector3(-1.375 + 0.550 * i, y, 0.1700), 0.012, 0.005, 8)
	for i in 6:
		p.tube(t, PackedVector3Array([Vector3(-1.375 + 0.550 * i, 0.572, 0.1712), Vector3(-1.375 + 0.550 * i, 2.342, 0.1712)]), 0.0022, 4)
	for j in 15:
		var n: int = stand_[j][0]
		var at: Vector2 = stand_[j][1]
		var prof: Array = []
		for q: Array in SHAPES[n]:
			prof.append([float(q[0]) * 0.78, float(q[1]) * 0.88 + 0.002])
		var last: Array = prof[-1]
		prof.append([float(last[0]) - 0.006, float(last[1])])
		prof.append([maxf(0.004, float(last[0]) - 0.014), float(last[1]) - 0.035])
		Parts.turn(p, WARE[j], prof, 22, Vector3(at.x, at.y, 0.055))
	return nm


## THE PROTECTOR: a post older than the room, bound about with scarves by everybody who ever had to say something aloud in here; and on it, for whoever needs them, a helmet, a shield, a bow
static func pillar(k: Cd, _c: Dictionary) -> String:
	var nm := "jc_pillar"
	if k.has_part(nm):
		return nm
	var w := "blkw"
	var t := "brass"
	var p := k.piece(nm, 90.0)
	p.prism("basp", Cd.rect2(-0.32, -0.32, 0.32, 0.32), 0.0, 0.110, {})
	Parts.turn(p, "basp", [[0.300, 0.110], [0.300, 0.140], [0.250, 0.175], [0.220, 0.190], [0.235, 0.215], [0.215, 0.240], [0.0, 0.240]], 32)
	# reeded, and thinner towards the top
	var ring := func(r: float) -> PackedVector2Array:
		var l := PackedVector2Array()
		for i in 64:
			var a := TAU * i / 64.0
			l.append(v2(cos(a), sin(a)) * r * (1.0 - 0.055 * pow(absf(sin(a * 8.0)), 0.6)))
		return l
	p.loft(w, [[ring.call(0.196), 0.240], [ring.call(0.186), 1.2], [ring.call(0.168), 2.2], [ring.call(0.150), 2.72]], true)
	for q: Array in [[0.200, 0.30], [0.158, 2.66]]:
		Parts.turn(p, t, [[float(q[0]) - 0.004, float(q[1]) - 0.030], [float(q[0]) + 0.006, float(q[1]) - 0.024], [float(q[0]) + 0.006, float(q[1]) + 0.024], [float(q[0]) - 0.004, float(q[1]) + 0.030]], 32)
	# the head: three pairs of arms, one across the other, stepped
	for j in 3:
		var a := 0.23 + 0.11 * j
		var y := 2.72 + 0.150 * j
		for s in 2:
			p.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * s), Vector3(0, y, 0)))
			Joiner.cut(p, w, PackedVector2Array([v2(-a, 0.075), v2(-a, 0.150), v2(a, 0.150), v2(a, 0.075), v2(a - 0.06, 0.030), v2(a - 0.13, 0.0), v2(-a + 0.13, 0.0), v2(-a + 0.06, 0.030)]), -0.050, 0.050, Vector3.RIGHT)
			p.pop()
	Joiner.board(p, w, -0.48, 3.170, -0.48, 0.48, 3.215, 0.48, 0.010)
	Joiner.board(p, w, -0.52, 3.215, -0.52, 0.52, 3.270, 0.52, 0.010)
	# scarves: tied one over the other, the oldest have no colour left
	const DYES := ["mu.#b9b09a", "mu.#8f8570", "mu.#6d7c80", "mu.#a89f8a", "mu.#5a6b58", "mu.#8a5a44", "mu.#c4bba4", "mu.#4f6372", "mu.#9a8a5c", "mu.#b9b09a", "mu.#74483c"]
	for j in 22:
		var a := j * 2.399 + 0.4
		var y := 1.92 - 0.024 * j
		var r := 0.178 + 0.0011 * (22 - j) + 0.004
		var key: String = DYES[j % 11]
		if j % 2 == 0:
			Parts.turn(p, key, [[r, y - 0.034], [r + 0.012, y - 0.022], [r + 0.010, y + 0.004], [r + 0.014, y + 0.020], [r + 0.002, y + 0.034]], 26)
		var long := 0.42 + 0.36 * absf(sin(j * 1.7))
		for e: float in [-1.0, 1.0]:
			var g := a + e * 0.09
			Parts.cloth(p, key, 0.11, long, 5, 7, func(u: float, v: float) -> Vector3:
				var gg := g + (u - 0.5) * lerpf(0.16, 0.42, sqrt(v)) + e * 0.05 * v
				var rr := r + 0.012 + 0.030 * sin(minf(1.0, v * 3.0) * PI * 0.5) + 0.010 * sin(u * 9.0 + j) * v
				return Vector3(cos(gg) * rr, y - v * long * (1.0 if e > 0.0 else 0.86), sin(gg) * rr), true, true)
		p.ball(key, Vector3(cos(a) * (r + 0.024), y, sin(a) * (r + 0.024)), 0.026, 8, 0.8)
	# the shield, in front, over the ends of the scarves; the helmet over it on a peg
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0.0, 1.50, 0.262)))
	p.lathe_z("hide.#3a2a1c", Vector3(0, 0, -0.012), 0.270, 0.040, 36, true)
	p.lathe_z(t, Vector3(0, 0, 0.018), 0.060, 0.040, 24)
	for j in 4:
		var a := PI * 0.25 + PI * 0.5 * j
		p.lathe_z(t, Vector3(cos(a) * 0.140, sin(a) * 0.140, 0.012), 0.026, 0.018, 16)
	var l2 := Cd.up3(Cd.ring(36, 0.268), -0.006)
	l2.append(l2[0])
	p.tube(t, l2, 0.0075, 6)
	p.pop()
	p.tube("iron", PackedVector3Array([Vector3(0, 2.06, 0.16), Vector3(0, 2.09, 0.30)]), 0.010, 8, true)
	p.push(Transform3D(Basis(Vector3.RIGHT, 0.10), Vector3(0, 2.015, 0.262)))
	Parts.turn(p, "iron", [[0.122, 0.0], [0.126, 0.040], [0.112, 0.105], [0.072, 0.160], [0.028, 0.198], [0.012, 0.236], [0.0, 0.290]], 28)
	Parts.turn(p, t, [[0.123, -0.012], [0.134, 0.0], [0.134, 0.022], [0.125, 0.034]], 28)
	p.lathe("mail", PackedVector2Array([v2(0.118, -0.002), v2(0.130, -0.060), v2(0.148, -0.150)]), 28, PI * 0.80, PI * 2.20)
	p.pop()
	# the bow in its case on the one side, a sword in its sheath on the other
	p.push(Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, 0.16), Vector3(0.222, 1.20, 0.02)))
	Joiner.cut(p, "le.#3a1f17", PackedVector2Array([v2(-0.045, -0.36), v2(-0.100, 0.05), v2(-0.115, 0.36), v2(0.075, 0.36), v2(0.085, 0.10), v2(0.045, -0.36)]), 0.0, 0.030)
	p.tube(t, PackedVector3Array([Vector3(-0.112, 0.345, 0.031), Vector3(0.075, 0.345, 0.031)]), 0.005, 5)
	var arc := PackedVector3Array()
	for i in 9:
		var u := i / 8.0
		arc.append(Vector3(-0.03 - 0.075 * sin(u * PI * 0.9), 0.30 + 0.50 * u, 0.015))
	p.tube("horn.k", arc, [0.012, 0.012, 0.011, 0.010, 0.009, 0.008, 0.007, 0.0065, 0.006], 8, true)
	p.pop()
	p.push(Transform3D(Basis(Vector3.UP, -PI * 0.5) * Basis(Vector3.BACK, -0.12), Vector3(-0.222, 1.26, 0.02)))
	p.tube("le.#1f1512", PackedVector3Array([Vector3(0, 0.30, 0.016), Vector3(0.012, -0.05, 0.016), Vector3(0.045, -0.44, 0.016)]), [0.024, 0.023, 0.017], 10, true)
	for y: float in [0.26, 0.02, -0.40]:
		p.ball(t, Vector3(0.002 if y > 0.1 else (0.010 if y > -0.1 else 0.042), y, 0.016), 0.028 if y > -0.1 else 0.022, 10, 0.8)
	p.tube("le.#5a2a20", PackedVector3Array([Vector3(0, 0.315, 0.016), Vector3(-0.006, 0.445, 0.016)]), 0.0135, 9, true)
	p.tube(t, PackedVector3Array([Vector3(-0.075, 0.312, 0.016), Vector3(0.075, 0.318, 0.016)]), 0.0095, 8, true)
	p.ball(t, Vector3(-0.007, 0.462, 0.016), 0.021, 10)
	p.pop()
	return nm


## five books, lying as they were put down
static func books(k: Cd, _c: Dictionary) -> String:
	var nm := "jc_books"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 30.0)
	var y := 0.0
	for j in 5:
		var h: float = [0.046, 0.034, 0.052, 0.030, 0.040][j]
		Joiner.tome(p, Vector3(0.006 * sin(j * 2.2), y, 0.008 * cos(j * 1.6)), 0.16 * sin(j * 2.9 + 0.4), [0.215, 0.200, 0.210, 0.175, 0.185][j], [0.285, 0.260, 0.270, 0.235, 0.240][j], h, "le.#" + ["4a2018", "2a3a45", "5a4426", "33402e", "5c2430"][j])
		y += h + 0.0006
	return nm


## where rolls are kept: boards that cross and make lozenges, so that whatever is laid in goes down to the middle and does not come out by itself. Under them four drawers
static func rolls(k: Cd, c: Dictionary) -> String:
	var w: String = c["w"]
	var n: int = int(c["n"]) % 3
	var nm := "jc_rolls_%s_%s_%d" % [w, c["a"], n]
	if k.has_part(nm):
		return nm
	var t: String = c["t"]
	const D := 0.385          # a lozenge, from point to point
	const Y0 := 0.2525
	const Y1 := 1.985
	const X := 0.77
	const TH := 0.012
	var p := k.piece(nm, 64.0)
	Joiner.board(p, w, -0.800, 0.0, -0.220, 0.800, 0.100, 0.222, 0.010)
	for s: float in [-1.0, 1.0]:
		Joiner.board(p, w, s * 0.785 - 0.015, 0.100, -0.220, s * 0.785 + 0.015, 2.000, 0.215, 0.005)
	Joiner.board(p, w, -0.770, 0.100, -0.215, 0.770, 0.118, 0.210, 0.003, "ew")
	Joiner.board(p, w, -0.770, Y0 - 0.022, -0.215, 0.770, Y0, 0.212, 0.003, "ew")
	Joiner.board(p, w, -0.815, Y1, -0.222, 0.815, Y1 + 0.030, 0.232, 0.008)
	Joiner.board(p, w, -0.790, Y1 + 0.030, -0.222, 0.790, Y1 + 0.060, 0.214, 0.006)
	p.tube(t, PackedVector3Array([Vector3(-0.806, Y1 + 0.015, 0.2335), Vector3(0.806, Y1 + 0.015, 0.2335)]), 0.0026, 4)
	p.bx("wd.#241610", -X, 0.118, -0.215, X, Y1, -0.200, 0.0, "tbewn")
	for j in 4:
		var x0 := -X + 0.385 * j
		Joiner.board(p, w, x0 + 0.006, 0.122, 0.180, x0 + 0.379, Y0 - 0.026, 0.208, 0.004)
		p.lathe_z(t, Vector3(x0 + 0.1925, 0.176, 0.208), 0.013, 0.004, 12)
		p.tube(t, Cd.up3(Cd.ring(12, 0.016, v2(x0 + 0.1925, 0.158)), 0.2145), 0.0024, 5, true)
	# the boards, one way and the other
	var W := X * 2.0
	var H := Y1 - Y0
	for way in 2:
		for i in range(-4, 9):
			var q := D * i      # (y = x + q, or y = q - x)
			var a: float = maxf(0.0, -q) if way == 0 else maxf(0.0, q - H)
			var b: float = minf(W, H - q) if way == 0 else minf(W, q)
			if b - a < 0.05:
				continue
			var from := Vector3(a - X, Y0 + (a + q if way == 0 else q - a), 0.0)
			p.push(Transform3D(Basis(Vector3.BACK, PI * 0.25 if way == 0 else -PI * 0.25), from))
			Joiner.board(p, w, 0.0, -TH * 0.5, -0.200, (b - a) * sqrt(2.0), TH * 0.5, 0.200 - 0.0015 * way, 0.002, "ew")
			p.pop()
	# what is in them
	var rng := RandomNumberGenerator.new()
	rng.seed = 71 + n * 13
	const COVER := ["da.#", "wo.#"]
	var side := D / sqrt(2.0) - TH
	for b in 8:
		for a in range(1, 8):
			if (a + b) % 2 != 0:
				continue
			var many: int = [0, 2, 3, 4, 5, 6, 3, 4, 7, 5][rng.randi() % 10]
			var foot := v2(-X + D * 0.5 * a, Y0 + D * 0.5 * b)
			for q: Array in piled(rng, side, many, 0.017, 0.036):
				var at: Vector2 = (q[0] as Vector2) + v2(TH, TH) * 0.5
				var r: float = q[1]
				var x := foot.x + (at.x - at.y) / sqrt(2.0)
				var y := foot.y + (at.x + at.y) / sqrt(2.0)
				var z1 := rng.randf_range(0.120, 0.196)
				Joiner.scroll(p, Vector3(x, y, -0.19), Vector3(x, y, z1), r, [2, 3, 3, 4, 1][rng.randi() % 5], 12)
				var kind := rng.randi() % 7
				if kind < 2:      # (in a sleeve of cloth, the end of the paper looks out of it)
					var hue := str(COVER[kind]) + str(c["a"] if rng.randf() < 0.55 else c["b"])
					p.tube(hue, PackedVector3Array([Vector3(x, y, -0.19), Vector3(x, y, z1 - 0.022)]), r + 0.0016, 12, true)
				elif kind == 2:   # (on a stick, with a knob)
					p.tube(w, PackedVector3Array([Vector3(x, y, 0.0), Vector3(x, y, z1 + 0.022)]), 0.0055, 7, true)
					p.ball("horn", Vector3(x, y, z1 + 0.026), 0.0095, 8, 0.9)
				elif kind == 3:   # (a slip of paper on a thread says what it is)
					p.tube("mu.wh", PackedVector3Array([Vector3(x, y - r + 0.001, z1 - 0.010), Vector3(x, y - r - 0.004, z1 + 0.0035), Vector3(x + 0.002, y - r - 0.014, z1 + 0.0045)]), 0.0007, 4)
					p.quad("pp.#b9ab87", Vector3(x - 0.009, y - r - 0.014, z1 + 0.0045), Vector3(x + 0.013, y - r - 0.014, z1 + 0.0045), Vector3(x + 0.013, y - r - 0.058, z1 + 0.0065), Vector3(x - 0.009, y - r - 0.058, z1 + 0.0065), Vector3.BACK)
				if kind == 4:     # (tied)
					p.tube("sk.#" + str(c["b"]), PackedVector3Array([Vector3(x, y, z1 - 0.050), Vector3(x, y, z1 - 0.042)]), r + 0.0014, 12, true)
	return nm
