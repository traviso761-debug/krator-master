extends RefCounted
## WHAT STANDS ABOUT in the House of the Ninth Spoke, in more than one room: seats, tables, drums, coils of incense, shoes, brooms, chests that do not open,
## the tags of the Keeper, and the fittings that do something (a panel that turns, a hook that is paid). Takes the mason's kit; "part" gives a name to put.

const Kit := preload("res://sanctum/sn_kit.gd")
const O := preload("res://black_ninth/bn_orn.gd")
const S := preload("res://black_ninth/bn_sculpt.gd")


static func V(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func W(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func h1(i: int, s := 0) -> float:
	var x := (i * 374761393 + s * 668265263) & 0x7fffffff
	x = ((x ^ (x >> 13)) * 1274126177) & 0x7fffffff
	return float((x ^ (x >> 16)) & 0xffff) / 65535.0


# ------------------------------------------------------------------ the Keeper's
## her tag: a slip of bone on a thread, hung from the origin, its face to +z (part)
static func tag(k: Kit) -> String:
	if not k.has_part("tag"):
		var p := k.part("tag", 14.0)
		p.tube("n.rope", PackedVector3Array([W(0, 0, 0), W(0.004, -0.03, 0.004), W(0, -0.062, 0.006)]), 0.0014, 4)
		O.slab(p, "parch", PackedVector2Array([V(-0.021, -0.135), V(0.021, -0.135), V(0.021, -0.072), V(0.012, -0.060), V(-0.012, -0.060), V(-0.021, -0.072)]), 0.004, 0.0062)
		for j in 3:
			p.bx("n.lac", -0.012, -0.090 - 0.013 * j, 0.0061, 0.012 - 0.006 * (j % 2), -0.086 - 0.013 * j, 0.0066, 0.0, "n")
	return "tag"


static func tags(k: Kit, notes: Array) -> void:
	for q: Dictionary in notes:
		if q.has("tag"):
			var t: Array = q["tag"]
			k.put(tag(k), Transform3D(Basis(Vector3.UP, deg_to_rad(float(t[3]))), W(t[0], t[1], t[2])))


# ------------------------------------------------------------------ seats
## a monk's winter cloak on his seat with nobody in it (part): it stands as he left it, knees, shoulders and hood; 1.0 m high, it looks to +z. One sees that the
## hood is empty when one stands before it, and not sooner. kind: 0 upright, 1 the head bowed low, 2 leaning to his neighbour
static func cloak(k: Kit, kind := 0, key := "c.wool") -> String:
	var nm := "cloak%d_%s" % [kind, key]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var bow: float = [0.05, 0.17, 0.08][kind % 3]
	var lean: float = [0.0, -0.02, 0.10][kind % 3]
	# [height, half width, half depth, how far forward]
	var prof: Array = [[0.0, 0.44, 0.40, 0.05], [0.06, 0.435, 0.40, 0.05], [0.15, 0.40, 0.385, 0.06], [0.25, 0.345, 0.32, 0.045], [0.36, 0.285, 0.225, 0.0], [0.48, 0.265, 0.180, -0.02], [0.58, 0.275, 0.160, -0.02], [0.66, 0.245, 0.140, -0.01], [0.715, 0.165, 0.120, 0.005], [0.745, 0.125, 0.115, 0.012]]
	var n := 61
	var rows: Array = []
	for q: Array in prof:
		var t: float = float(q[0]) / 0.745
		var row := PackedVector3Array()
		for c in n:
			var a := TAU * c / (n - 1.0)
			var f := 0.030 * sin(13.0 * a + 2.2 * sin(t * 3.0 + kind)) * pow(1.0 - t, 0.8) + 0.012 * sin(27.0 * a + kind) * (1.0 - t)
			var kn := 0.045 * exp(-pow((t - 0.24) / 0.10, 2.0)) * (exp(-pow(wrapf(a - 0.62, -PI, PI) / 0.42, 2.0)) + exp(-pow(wrapf(a + 0.62, -PI, PI) / 0.42, 2.0)))
			row.append(W(sin(a) * (float(q[1]) + f + kn) + lean * t * t, q[0], cos(a) * (float(q[2]) + f + kn) + float(q[3]) + bow * t * t * 0.8))
		rows.append(row)
	p.sheet(key, rows, true, 1.0, true)
	# where it closes in front
	var seam := PackedVector3Array()
	for q: Array in prof.slice(1):
		var t: float = float(q[0]) / 0.745
		seam.append(W(lean * t * t + 0.012, q[0], float(q[2]) + float(q[3]) + bow * t * t * 0.8 + 0.022))
	p.tube(key, seam, 0.013, 6)
	# the hood: round nothing
	var hood: Array = []
	var top := W(lean, 0.735, 0.012 + bow * 0.8)
	var tip := Basis(Vector3.RIGHT, bow * 2.4) * Basis(Vector3.BACK, -lean * 1.2)
	for r in 10:
		var t := r / 9.0
		var y := 0.262 * t
		var R := 0.128 + 0.032 * sin(minf(t * 1.9, 1.0) * PI * 0.5) - 0.150 * pow(maxf(0.0, t - 0.52) / 0.48, 2.2)
		var row := PackedVector3Array()
		var gap := 0.62 + 0.34 * sin(minf(t * 1.35, 1.0) * PI) if t < 0.80 else lerpf(0.90, 0.34, (t - 0.80) / 0.20)
		for c in 27:
			var a := gap + (TAU - 2.0 * gap) * c / 26.0
			var v := W(sin(a) * R, y, cos(a) * R * 1.14 + 0.040 * t + 0.030 * pow(maxf(0.0, cos(a)), 2.0))
			row.append(top + tip * v)
		hood.append(row)
	p.sheet(key, hood, false, 1.0, true)
	var rim := PackedVector3Array()      # its edge, and the bit of cloth that hangs in it
	for r in 10:
		rim.append((hood[r] as PackedVector3Array)[0])
	for r in 10:
		rim.append((hood[9 - r] as PackedVector3Array)[26])
	p.tube(key, rim, 0.011, 6)
	return nm


## a square sitting mat with a thin cushion on it (part)
static func seat(k: Kit, key := "c.black") -> String:
	var nm := "seat_" + key
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.bx("n.reed", -0.40, 0.0, -0.40, 0.40, 0.022, 0.40, 0.005)
		p.bx(key, -0.31, 0.022, -0.30, 0.31, 0.105, 0.30, 0.036)
		p.tube("n.giltb", PackedVector3Array([W(-0.31, 0.064, 0.302), W(0.31, 0.064, 0.302)]), 0.004, 5)
	return nm


## a fat square cushion with tassels at its corners (not a part), its foot at y 0
static func cushion(k: Kit, w: float, h: float, key: String, trim := "n.gilt") -> void:
	var hw := w * 0.5
	var rows: Array = []
	for r in 7:
		var t := r / 6.0
		var a := PI * t
		var ro := hw - (1.0 - sin(a)) * h * 0.42
		var y := h * (0.5 - 0.5 * cos(a))
		var row := PackedVector3Array()
		for c in 33:
			var u := TAU * c / 32.0
			var q := maxf(absf(cos(u)), absf(sin(u)))
			var rr := ro / pow(q, 0.80) * (1.0 - 0.03 * absf(sin(2.0 * u)))
			row.append(W(cos(u) * rr, y + 0.02 * (1.0 if r == 6 else 0.0), -sin(u) * rr))
		rows.append(row)
	k.sheet(key, rows, true, 1.0)
	var top := PackedVector3Array()
	var n := 5
	for i in n:      # its top: hollow in the middle, where knees go
		pass
	var last: PackedVector3Array = rows[6]
	var inn := PackedVector3Array()
	for v: Vector3 in last:
		inn.append(W(v.x * 0.45, h * 0.86, v.z * 0.45))
	var mid := PackedVector3Array()
	for v: Vector3 in last:
		mid.append(W(0, h * 0.82, 0))
	k.sheet(key, [last, inn, mid], true, 1.0)
	var s2 := hw * 1.02
	k.tube(trim, PackedVector3Array([W(-s2, h * 0.5, s2), W(s2, h * 0.5, s2), W(s2, h * 0.5, -s2), W(-s2, h * 0.5, -s2), W(-s2, h * 0.5, s2)]), 0.011, 6)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			k.push(k.at(W(x * (s2 + 0.015), h * 0.5, z * (s2 + 0.015))))
			k.lathe(trim, PackedVector2Array([V(0.0, -0.13), V(0.022, -0.125), V(0.014, -0.05), V(0.020, -0.035), V(0.020, 0.0), V(0.0, 0.016)]), 9)
			k.pop()


## a long low table (part), w wide, its long side along x: black lacquer, gilt feet
static func lowtable(k: Kit, w: float, d := 0.34, h := 0.34, key := "n.lac") -> String:
	var nm := "lowt_%d_%d_%d_%s" % [roundi(w * 100), roundi(d * 100), roundi(h * 100), key]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.sb(key, -w * 0.5, h - 0.045, -d * 0.5, w * 0.5, h, d * 0.5, 0.008)
		p.bx("n.giltb", -w * 0.5 + 0.01, h - 0.062, -d * 0.5 + 0.01, w * 0.5 - 0.01, h - 0.045, d * 0.5 - 0.01, 0.0, "tb")
		var n := maxi(2, int(w / 0.9) + 1)
		for j in n:
			var x := lerpf(-w * 0.5 + 0.06, w * 0.5 - 0.06, float(j) / (n - 1))
			for s: float in [-1.0, 1.0]:
				p.bx(key, x - 0.03, 0.0, s * (d * 0.5 - 0.055) - 0.025, x + 0.03, h - 0.06, s * (d * 0.5 - 0.055) + 0.025, 0.006, "tb")
				p.bx("n.gilt2", x - 0.034, 0.0, s * (d * 0.5 - 0.055) - 0.029, x + 0.034, 0.05, s * (d * 0.5 - 0.055) + 0.029, 0.004, "tb")
	return nm


## a stool of black wood, one leg mended with cord (part; h: its seat. A man at a table sits 0.43 high, and the residents' plan counts on it: whoever sat on the low
## ones, 0.26, hung seventeen centimetres over them)
static func stool(k: Kit, h := 0.43) -> String:
	var nm := "stoolb%d" % roundi(h * 100.0)
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var t := h / 0.26
		p.bx("n.tar", -0.19, h - 0.035, -0.13, 0.19, h, 0.13, 0.012)
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				p.tube("n.tar", PackedVector3Array([W(x * 0.13, h - 0.025, z * 0.085), W(x * 0.175, 0.0, z * 0.115)]), 0.017, 7, true)
		p.tube("n.rope", _wind(W(-0.148, 0.15 * t, 0.098), W(-0.162, 0.15 * t - 0.08, 0.108), 0.021, 6), 0.005, 5)
		p.tube("n.tar", PackedVector3Array([W(-0.152, 0.10 * t, 0.10), W(0.152, 0.10 * t, -0.10)]), 0.010, 6, true)
		if h > 0.35:
			for x: float in [-1.0, 1.0]:
				p.tube("n.tar", PackedVector3Array([W(x * 0.158, 0.13, -0.103), W(x * 0.158, 0.13, 0.103)]), 0.009, 6, true)
		p.sol_box(-0.19, 0.0, -0.13, 0.19, h, 0.13)
	return nm


static func _wind(a: Vector3, b: Vector3, r: float, turns: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var d := (b - a).normalized()
	var x := d.cross(Vector3.RIGHT).normalized()
	var y := d.cross(x)
	for j in turns * 8 + 1:
		var t := float(j) / (turns * 8)
		var an := TAU * turns * t
		out.append(a.lerp(b, t) + (x * cos(an) + y * sin(an)) * r)
	return out


# ------------------------------------------------------------------ what is burned, beaten and blown
## a coil of incense as wide as a cart's wheel, hung by its middle from the origin, growing down into a cone; its end glows (part)
static func coil(k: Kit, r := 0.46, turns := 6, burnt := false) -> String:
	var nm := "coil_%d_%d_%s" % [roundi(r * 100), turns, burnt]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var pts := PackedVector3Array()
		var n := turns * 18
		var from := 0 if not burnt else 0
		for j in range(from, n + 1):
			var t := float(j) / n
			var a := TAU * turns * t
			var rr := r * (0.06 + 0.94 * t)
			pts.append(W(cos(a) * rr, -0.34 - 0.62 * r * 2.0 * pow(t, 1.15), sin(a) * rr))
		if burnt:
			pts = pts.slice(0, int(n * 0.22))
		p.tube("n.cinder" if burnt else "c.saf" if false else "n.dung", pts, 0.010, 5, true)
		p.ball("g.ember", pts[pts.size() - 1], 0.013, 7)
		for j in 3:
			var a := TAU * j / 3.0
			var q := pts[mini(pts.size() - 1, int(pts.size() * 0.86) + j * 6)]
			p.tube("n.iron", PackedVector3Array([W(0, 0, 0), q]), 0.0022, 4)
		p.tube("n.iron", PackedVector3Array([W(0, 0.0, 0), W(0, -0.34, 0)]), 0.0025, 4)
		if not burnt:      # a paper strip with somebody's wish on it
			p.quad("parch", W(-0.03, -0.62 - r * 1.24, 0.0), W(0.03, -0.62 - r * 1.24, 0.0), W(0.03, -0.36, 0.0), W(-0.03, -0.36, 0.0), Vector3.BACK)
			p.quad("parch", W(0.03, -0.62 - r * 1.24, 0.0), W(-0.03, -0.62 - r * 1.24, 0.0), W(-0.03, -0.36, 0.0), W(0.03, -0.36, 0.0), Vector3.FORWARD)
	return nm


## the great drum, on edge in its stand, skin to +z and to -z (part): 1.5 m across
static func drum(k: Kit) -> String:
	if not k.has_part("bigdrum"):
		var p := k.part("bigdrum", 0.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), W(0, 1.42, 0)))
		p.lathe("n.lacr", PackedVector2Array([V(0.66, -0.36), V(0.76, -0.20), V(0.79, 0.0), V(0.76, 0.20), V(0.66, 0.36)]), 36)
		p.lathe("n.hide", PackedVector2Array([V(0.0, -0.375), V(0.62, -0.372), V(0.675, -0.355), V(0.685, -0.30)]), 36)
		p.lathe("n.hide", PackedVector2Array([V(0.685, 0.30), V(0.675, 0.355), V(0.62, 0.372), V(0.0, 0.375)]), 36)
		p.pop()
		for z: float in [-1.0, 1.0]:
			for j in 40:
				var a := TAU * j / 40.0
				p.put(O._stud(p), Transform3D(Basis(Vector3(cos(a), sin(a), 0).cross(Vector3.BACK), 0.0) * Basis(Quaternion(Vector3.BACK, Vector3(cos(a), sin(a), z * 0.25).normalized())), W(cos(a) * 0.690, 1.42 + sin(a) * 0.690, z * 0.318)))
		for x: float in [-1.0, 1.0]:
			p.bx("n.lac", x * 0.86 - 0.06, 0.0, -0.08, x * 0.86 + 0.06, 2.50, 0.08, 0.012)
			p.bx("n.lac", x * 0.86 - 0.09, 0.0, -0.46, x * 0.86 + 0.09, 0.14, 0.46, 0.02)
			p.bx("n.giltb", x * 0.86 - 0.065, 2.36, -0.085, x * 0.86 + 0.065, 2.40, 0.085)
		p.bx("n.lac", -1.06, 2.44, -0.09, 1.06, 2.58, 0.09, 0.014)
		p.bx("n.lacr", -1.18, 2.58, -0.13, 1.18, 2.66, 0.13, 0.014)
		p.bx("n.lac", -0.86, 0.34, -0.05, 0.86, 0.46, 0.05, 0.01)
		for x: float in [-0.5, 0.5]:
			p.tube("n.rope", PackedVector3Array([W(x, 2.46, 0), W(x * 0.92, 2.12, 0)]), 0.016, 6)
	return "bigdrum"


## a long horn on its rest, 3.4 m, blown from the origin's end, its bell toward +z (part)
static func horn(k: Kit) -> String:
	if not k.has_part("longhorn"):
		var p := k.part("longhorn", 0.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.17), W(0, 0.92, 0.0)))
		p.lathe("n.brz", PackedVector2Array([V(0.030, -0.02), V(0.012, 0.03), V(0.016, 0.10), V(0.030, 1.10), V(0.052, 2.20), V(0.085, 3.00), V(0.150, 3.34), V(0.200, 3.42), V(0.200, 3.42), V(0.185, 3.42), V(0.130, 3.32), V(0.06, 3.0)]), 18)
		for y: float in [0.12, 1.10, 1.14, 2.20, 2.25, 3.02]:
			var r := 0.020 + 0.018 * y + 0.006 * maxf(0.0, y - 2.0) * 4.0
			p.lathe("n.gilt", PackedVector2Array([V(r, y - 0.03), V(r + 0.012, y), V(r, y + 0.03)]), 14)
		p.pop()
		for q: Array in [[0.55, 0.84], [2.75, 0.44]]:
			for x: float in [-1.0, 1.0]:
				p.tube("n.lac", PackedVector3Array([W(x * 0.22, 0.0, q[0]), W(-x * 0.045, float(q[1]) + 0.12, q[0])]), 0.020, 7, true)
			p.bx("n.lac", -0.20, 0.10, float(q[0]) - 0.015, 0.20, 0.14, float(q[0]) + 0.015, 0.004)
	return "longhorn"


## a cake of dyed butter and barley, as they are set before a god: kind 0..3 (part)
static func torma(k: Kit, kind := 0) -> String:
	var nm := "torma%d" % kind
	if not k.has_part(nm):
		var p := k.part(nm, 24.0)
		var key: String = ["n.white", "c.crimson", "n.wax", "n.lacr"][kind % 4]
		var h: float = [0.46, 0.34, 0.26, 0.40][kind % 4]
		p.lathe(key, PackedVector2Array([V(0, 0), V(0.085, 0), V(0.095, 0.03), V(0.060, h * 0.45), V(0.042, h * 0.62), V(0.050, h * 0.72), V(0.018, h * 0.93), V(0, h)]), 14)
		for j in 3 - kind % 2:
			var y := h * (0.28 + 0.22 * j)
			var r := lerpf(0.074, 0.044, float(j) / 2.0)
			p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.22), W(0, y, r)))
			p.lathe("n.white" if kind % 2 else "l.crimson", PackedVector2Array([V(0.040, 0.0), V(0.038, 0.010), V(0, 0.014)]), 14)
			p.lathe("n.gilt", PackedVector2Array([V(0.016, 0.012), V(0.014, 0.020), V(0, 0.024)]), 10)
			p.pop()
	return nm


## a water bowl, full to the brim (part)
static func bowl(k: Kit, key := "n.gilt2", r := 0.07) -> String:
	var nm := "bowl_%s_%d" % [key, roundi(r * 1000)]
	if not k.has_part(nm):
		var p := k.part(nm, 20.0)
		p.lathe(key, PackedVector2Array([V(0, 0), V(r * 0.45, 0), V(r * 0.45, r * 0.10), V(r * 0.80, r * 0.34), V(r, r * 0.80), V(r, r * 0.80), V(r * 0.93, r * 0.80), V(r * 0.90, r * 0.70)]), 18)
		p.lathe("obs", PackedVector2Array([V(r * 0.91, r * 0.70), V(0, r * 0.70)]), 18)
	return nm


# ------------------------------------------------------------------ the broom, the shoes
## the broom: a besom, standing on its twigs at the origin, 1.55 m (part)
static func broom(k: Kit) -> String:
	if not k.has_part("broom"):
		var p := k.part("broom", 0.0)
		p.tube("n.pale", PackedVector3Array([W(0, 0.40, 0), W(0.006, 0.95, 0), W(0, 1.55, 0)]), 0.0145, 8, true)
		for j in 46:
			var a := j * 2.39996
			var r := sqrt(float(j) / 46.0)
			var s := 1.0 + 0.10 * (h1(j, 3) - 0.5)
			p.tube("n.tar" if j % 3 else "n.straw", PackedVector3Array([W(cos(a) * r * 0.020, 0.52, sin(a) * r * 0.020), W(cos(a) * r * 0.032, 0.30, sin(a) * r * 0.026), W(cos(a) * r * 0.085 * s, 0.02 * h1(j, 5), sin(a) * r * 0.050 * s)]), PackedFloat32Array([0.0032, 0.0028, 0.0012]), 4)
		for y: float in [0.47, 0.41, 0.35]:
			p.lathe("n.rope", PackedVector2Array([V(0.024 + (0.47 - y) * 0.06, y - 0.012), V(0.031 + (0.47 - y) * 0.06, y), V(0.024 + (0.47 - y) * 0.06, y + 0.012)]), 12)
	return "broom"


## one shoe, its heel at the origin, its toe to +z, 0.26 m: 0 a slipper with its toe turned up, 1 a boot, 2 a sandal, 3 a child's
static func shoe(k: Kit, kind: int, key: String, trim := "n.gilt") -> void:
	var L: float = [0.255, 0.27, 0.25, 0.165][kind]
	var rows: Array = []
	var inn: Array = []
	for r in 11:
		var t := r / 10.0
		var w := L * 0.155 * (0.62 + 0.55 * sin(PI * clampf(t * 0.92 + 0.10, 0, 1)) - 0.55 * smoothstep(0.80, 1.0, t)) + 0.002
		var h := L * lerpf(0.26, 0.10, smoothstep(0.15, 0.95, t))
		var y0 := (0.045 * L * 4.0 * pow(maxf(0.0, t - 0.82) / 0.18, 2.0)) if kind in [0, 3] else 0.0
		var z := L * t - (0.03 * L if kind == 0 and t > 0.97 else 0.0)
		if kind == 2:
			h = L * 0.045
		var open := (1.0 - smoothstep(0.40, 0.56, t)) if kind != 2 else 0.0
		var row := PackedVector3Array()
		for c in 11:
			var a := PI * c / 10.0
			var lim := lerpf(PI * 0.5, PI * 0.30, open)
			var a2 := minf(a, lim) if a < PI * 0.5 else maxf(a, PI - lim)
			var y := sin(a2) * h
			row.append(W(-cos(a2) * w * (1.0 if open > 0.5 else 1.0), y0 + y + 0.006, z))
		rows.append(row)
	k.sheet(key, rows, false, 1.0, true)
	var sole := PackedVector2Array()
	for r in 11:
		sole.append(V((rows[r] as PackedVector3Array)[0].x - 0.004, (rows[r] as PackedVector3Array)[0].z))
	for r in range(10, -1, -1):
		sole.append(V((rows[r] as PackedVector3Array)[10].x + 0.004, (rows[r] as PackedVector3Array)[10].z))
	k.prism("n.tar", sole, 0.0, 0.009, {"bot": false})
	if kind == 0:
		k.ball(trim, W(0, L * 0.20, L * 0.97), 0.010, 7)
	elif kind == 1:
		k.push(k.at(W(0, 0.0, L * 0.21)))
		k.lathe(key, PackedVector2Array([V(L * 0.205, 0.05), V(L * 0.200, 0.12), V(L * 0.215, 0.24), V(L * 0.235, 0.31), V(L * 0.235, 0.31), V(L * 0.215, 0.31), V(L * 0.19, 0.20)]), 14)
		k.lathe(trim, PackedVector2Array([V(L * 0.238, 0.285), V(L * 0.246, 0.298), V(L * 0.238, 0.312)]), 14)
		k.pop()
	elif kind == 2:
		for q: Array in [[0.32, 0.055], [0.62, 0.050]]:
			k.tube(key, PackedVector3Array([W(-L * 0.15, 0.012, L * float(q[0])), W(0, float(q[1]), L * float(q[0])), W(L * 0.15, 0.012, L * float(q[0]))]), 0.007, 5)


## a pair, side by side (part). i: which
const FEET := ["n.hide", "c.sack", "c.crimson", "n.tar", "c.saf", "c.green", "n.hide", "c.wool", "c.blue", "n.hide", "c.gold", "c.violet"]
static func pair(k: Kit, i: int) -> String:
	var nm := "pair%d" % (i % 12)
	if not k.has_part(nm):
		var p := k.part(nm, 18.0)
		var kind: int = [0, 1, 2, 1, 0, 0, 1, 3, 0, 2, 0, 3][i % 12]
		for s: float in [-1.0, 1.0]:
			p.push(p.at(W(s * 0.058, 0, 0.01 * s), s * 0.06 + 0.05 * (h1(i, 2) - 0.5)))
			p.push(Transform3D(Basis.IDENTITY.scaled(W(s, 1, 1)), Vector3.ZERO))
			shoe(p, kind, FEET[i % 12])
			p.pop()
			p.pop()
	return nm


# ------------------------------------------------------------------ boxes that stay shut
## a travelling chest, iron-bound (part): w by d by h, its front to +z
static func chest(k: Kit, w := 0.9, d := 0.5, h := 0.5, key := "n.lacr") -> String:
	var nm := "chest_%d_%d_%d_%s" % [roundi(w * 100), roundi(d * 100), roundi(h * 100), key]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.sb(key, -w * 0.5, 0.03, -d * 0.5, w * 0.5, h * 0.72, d * 0.5, 0.008)
		p.bx(key, -w * 0.5 - 0.008, h * 0.725, -d * 0.5 - 0.008, w * 0.5 + 0.008, h, d * 0.5 + 0.008, 0.03)
		for x: float in [-0.38, 0.0, 0.38]:
			p.bx("n.iron", w * x - 0.022, 0.02, -d * 0.5 - 0.010, w * x + 0.022, h + 0.006, d * 0.5 + 0.012, 0.005)
		for x: float in [-1.0, 1.0]:
			for z: float in [-1.0, 1.0]:
				p.bx("n.iron", x * (w * 0.5 - 0.03) - 0.034, 0.0, z * (d * 0.5 - 0.03) - 0.034, x * (w * 0.5 - 0.03) + 0.034, 0.08, z * (d * 0.5 - 0.03) + 0.034, 0.006)
		p.bx("n.gilt2", -0.05, h * 0.56, d * 0.5 + 0.010, 0.05, h * 0.80, d * 0.5 + 0.026, 0.006)
		p.bx("n.iron", -0.006, h * 0.60, d * 0.5 + 0.024, 0.006, h * 0.65, d * 0.5 + 0.0275)
	return nm


## a heap of coins that has been let fall: so wide, so high (part)
static func coins(k: Kit, r := 0.30, h := 0.07, key := "n.coin") -> String:
	var nm := "coins_%d_%d%s" % [roundi(r * 100), roundi(h * 100), "" if key == "n.coin" else "_" + key.replace(".", "")]
	if not k.has_part(nm):
		var p := k.part(nm, 26.0)
		# the mound: its skin is a picture of coins (gilt leaf on a mound is sand from four metres), and it did not fall in a ring
		var rows: Array = []
		for q: Array in [[0.0, 0.94], [0.22, 0.86], [0.46, 0.70], [0.68, 0.50], [0.84, 0.29], [0.94, 0.10]]:
			var row := PackedVector3Array()
			for c in 25:
				var a := TAU * c / 24.0
				var out_ := 1.0 + (0.07 * sin(a * 3.0 + r * 40.0) + 0.045 * sin(a * 5.0 + 1.3)) * float(q[1])
				row.append(W(cos(a) * r * float(q[1]) * out_, h * float(q[0]), sin(a) * r * float(q[1]) * out_))
			rows.append(row)
		var tip_ := PackedVector3Array()
		for c in 25:
			tip_.append(W(cos(TAU * c / 24.0) * 0.001, h * 0.955, sin(TAU * c / 24.0) * 0.001))
		rows.append(tip_)
		var skin := "n.hoard" if key == "n.coin" else key
		p.sheet(skin, rows, true, -1.0)
		from_above(p, skin, rows.size() * 25)
		for j in int(100.0 * clampf(pow(r / 0.3, 1.4), 0.36, 2.6)):
			var a := j * 2.39996
			var t := sqrt(h1(j, 7)) * 1.06 if h1(j, 9) > 0.30 else 0.90 + 0.20 * h1(j, 7)      # (a third of them where the mound ends: it has no edge)
			var y := h * 0.92 * maxf(0.0, 1.0 - t * t) + 0.002
			var tip := Basis(Vector3(cos(a * 1.7), 0, sin(a * 1.7)), 0.5 * h1(j, 8) + 0.35 * t)
			p.push(Transform3D(tip, W(cos(a) * t * r, y, sin(a) * t * r)))
			p.lathe(key, PackedVector2Array([V(0.0175, 0), V(0.0175, 0.003), V(0.0, 0.0034)]), 8)
			p.pop()
	return nm


## A SACK, full (part). kind 0, 1, 2: lying on its side, 0.78 long, its two ears at one end, each a little differently slumped; 3: standing, 0.62 high, its neck tied
static func sack(k: Kit, kind := 0, key := "c.sack") -> String:
	var nm := "sack%d_%s" % [kind, key.replace(".", "")]
	if k.has_part(nm):
		return nm
	var p := k.part(nm, 0.0)
	var n := 28
	var rows: Array = []
	if kind < 3:
		var L := 0.39
		for r in 19:
			var t := r / 9.0 - 1.0
			var e := pow(maxf(0.0, 1.0 - pow(absf(t), 3.2)), 0.42)
			var hw := 0.235 * e * (1.0 + 0.07 * sin(t * 3.0 + kind * 2.1)) + 0.035 * pow(absf(t), 6.0) + 0.02
			var hh := 0.132 * e * (1.0 + 0.10 * sin(t * 2.2 + kind * 1.7 + 0.6)) + 0.008
			var row := PackedVector3Array()
			for c in n + 1:
				var a := TAU * c / n
				var q := V(signf(cos(a)) * pow(absf(cos(a)), 0.74), signf(sin(a)) * pow(absf(sin(a)), 0.80))
				var fold := 0.012 * sin(5.0 * a + 4.0 * t + kind) * e + 0.010 * sin(11.0 * a + 9.0 * t) * pow(absf(t), 2.0)
				var y := hh * (1.0 + q.y) + fold * maxf(0.0, q.y)
				row.append(W(t * L + 0.015 * sin(a * 2.0 + kind), maxf(0.0, y - 0.012 * (1.0 - absf(q.y))), q.x * (hw + fold)))
			rows.append(row)
		p.sheet(key, rows, true, 1.0, true)
		for s: float in [-1.0, 1.0]:      # its ears, and the string round each
			p.push(p.at(W(L * 0.955, 0.05, s * 0.165)))
			p.ball(key, W(0.045, 0.004, s * 0.030), 0.040, 8, 0.75)
			p.tube("n.rope", PackedVector3Array([W(-0.012, 0.034, s * 0.006), W(0.022, 0.028, s * -0.026), W(0.020, -0.018, s * -0.020), W(-0.006, -0.028, s * 0.018), W(0.004, 0.030, s * 0.030)]), 0.005, 5)
			p.pop()
	else:
		var prof: Array = [[0.0, 0.10], [0.004, 0.19], [0.05, 0.232], [0.16, 0.242], [0.29, 0.226], [0.40, 0.186], [0.47, 0.120], [0.505, 0.058], [0.525, 0.044], [0.55, 0.066], [0.60, 0.098], [0.612, 0.088], [0.56, 0.050], [0.53, 0.0]]
		for r in prof.size():
			var y: float = prof[r][0]
			var R: float = prof[r][1]
			var row := PackedVector3Array()
			for c in n + 1:
				var a := TAU * c / n
				var f := 0.010 * sin(6.0 * a + y * 7.0) * smoothstep(0.0, 0.2, y) + 0.016 * sin(9.0 * a) * smoothstep(0.34, 0.5, y) * (R / 0.12)
				row.append(W(cos(a) * (R + f), y, sin(a) * (R + f) * 0.86))
			rows.append(row)
		p.sheet(key, rows, true, 1.0, true)
		var ring := PackedVector3Array()
		for c in 13:
			ring.append(W(cos(TAU * c / 12.0) * 0.052, 0.522 + 0.004 * sin(c * 2.0), sin(TAU * c / 12.0) * 0.045))
		p.tube("n.rope", ring, 0.007, 6)
	return nm


## A WIDTH OF CLOTH with a lamp behind it (part, throws no shadow: what stands behind it throws one on it). key: a variant of h.veil with this size; it hangs from
## the origin, w wide and h long, in so many folds
static func width(k: Kit, nm: String, key: String, w: float, h: float, folds: float, deep := 1.0) -> String:
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var rows: Array = []
		for r in 25:
			var t := r / 24.0
			var row := PackedVector3Array()
			for c in 17:
				var u := c / 16.0
				row.append(W(w * (u - 0.5), -h * t, deep * ((0.018 + 0.040 * t) * sin(u * TAU * folds + 0.7 * sin(t * 2.0)) + 0.03 * t * sin(u * 5.0 + 1.0))))
			rows.append(row)
		O.cloth(p, key, rows)
		k.shadeless(nm)
	return nm


## a coil of rope as it is hung up (part, on a peg at the origin, flat against z 0)
static func rope(k: Kit, r := 0.22, key := "n.ropek") -> String:
	var nm := "ropecoil_%d_%s" % [roundi(r * 100), key]
	if not k.has_part(nm):
		var p := k.part(nm, 30.0)
		for j in 6:
			var pts := PackedVector3Array()
			for q in 19:
				var a := TAU * q / 18.0
				pts.append(W(sin(a) * r * (0.62 + 0.03 * j), -r * 1.05 + cos(a) * r * (1.02 + 0.035 * sin(j * 2.0)), 0.035 + 0.016 * (j % 3) + 0.004 * sin(a * 3.0 + j)))
			p.tube(key, pts, 0.0105, 5)
		p.tube(key, _wind(W(0, -r * 0.35, 0.05), W(0, -r * 1.55, 0.05), 0.040, 5), 0.0095, 5)
		p.tube("n.iron", PackedVector3Array([W(0, 0.0, 0.0), W(0, 0.0, 0.10), W(0, 0.04, 0.12)]), 0.011, 6, true)
	return nm


# ------------------------------------------------------------------ what does something
## black water (a material of one's own on the key `water`) that is water again once No. 1 has gone (flag guest.gone): it clears while one looks, in `secs`
static func clears(z: Node3D, key: String, deep: Vector3, secs := 6.0, mat: ShaderMaterial = null) -> void:
	var host: Node = z.get("host")
	if host == null:
		return
	var m := mat if mat != null else (z.get("mats") as Object).call("mat", key) as ShaderMaterial
	var was: Vector3 = m.get_shader_parameter("deep")
	var st := {"k": 0.0}
	z.call("tick", func(dt: float) -> void:
		var want := 1.0 if bool(host.call("has", "guest.gone")) else 0.0
		if float(st["k"]) == want:
			return
		st["k"] = move_toward(float(st["k"]), want, dt / secs)
		m.set_shader_parameter("deep", was.lerp(deep, smoothstep(0.0, 1.0, float(st["k"])))))


## the box of a thing that stands at xf, as a use's "box" wants it (in the zone's axes)
static func boxed(xf: Transform3D, b: AABB) -> Array:
	var q := xf * b
	return [q.position.x, q.position.y, q.position.z, q.end.x, q.end.y, q.end.z]


## what lies in rings round a middle has its scan drawn out into ribs, for one ring is longer than the next: the last n corners of a stuff get theirs from straight above
static func from_above(k: Kit, key: String, n: int) -> void:
	var b: Variant = k.buf(key)
	for i in range(b.v.size() - n, b.v.size()):
		var p: Vector3 = b.v[i]
		var u: Vector3 = b.n[i]
		var t := (Vector3.RIGHT - u * u.x).normalized()
		b.u[i] = Vector2(p.x, p.z)
		b.t[i * 4] = t.x
		b.t[i * 4 + 1] = t.y
		b.t[i * 4 + 2] = t.z
		b.t[i * 4 + 3] = 1.0


## a body for a pole that leans: from a to b, r round it
static func pole(k: Kit, a: Vector3, b: Vector3, r: float) -> void:
	var u := (b - a).normalized()
	var s := (u.cross(Vector3.UP) if absf(u.y) < 0.95 else u.cross(Vector3.RIGHT)).normalized()
	var t := u.cross(s)
	var h := PackedVector3Array()
	for p: Vector3 in [a, b]:
		for q: Vector2 in [Vector2(r, r), Vector2(-r, r), Vector2(-r, -r), Vector2(r, -r)]:
			h.append(p + s * q.x + t * q.y)
	k.sol_hull(h)


## A PANEL THAT TURNS, a wall on both sides: xf stands on its foot, x along the wall. face: Callable(kit, side) draws each side of it on the plane z 0
## looking to +z (side 0 the room's, 1 the other). It turns a quarter for whoever pushes it, away from him, by [E] from either side, and shuts itself. Its pin is a
## hand's breadth from one edge (o.hinge -1 the left as the room sees it, 1 the right): about its middle it would leave two gaps, and nobody goes through either
static func pivot(z: Node3D, name: String, xf: Transform3D, w: float, h: float, face: Callable, o := {}) -> Dictionary:
	var k := Kit.new()
	var t: float = o.get("t", 0.16)
	for s in 2:
		k.push(Transform3D(Basis(Vector3.UP, PI * s), Vector3(0, 0, 0)))
		k.push(k.at(W(0, 0, t * 0.5)))
		face.call(k, s)
		k.pop()
		k.pop()
	for x: float in [-1.0, 1.0]:
		k.bx("n.tar", x * w * 0.5 - 0.02, 0.0, 0.003 - t * 0.5, x * w * 0.5 + 0.02, h, t * 0.5 - 0.003, 0.0, "tb")
	k.sol_box(-w * 0.5, 0.0, -t * 0.5, w * 0.5, h, t * 0.5)
	var n: Node3D = z.call("mover", name, k, xf, true)
	if bool(o.get("stands", false)):      # (there is a lamp before it whose shadow knows only what stands: without this it lights the passage behind)
		for c: Node in n.get_children():
			if c is VisualInstance3D:
				(c as VisualInstance3D).layers |= Kit.STANDS
	var d := {"name": name, "open": 0.0, "held": 0.0, "xf": xf, "node": n, "w": w, "h": h, "dir": 1.0, "when": o.get("when", Callable()), "uses": []}
	z.set_meta("pivots", (z.get_meta("pivots", []) as Array) + [d])      # (the walk test sends a body through each of them)
	(d["node"] as Node).set_meta("leaf", true)
	var pin := W((w * 0.5 - 0.045) * float(o.get("hinge", -1.0)), 0, 0)
	var host: Node = z.get("host")
	z.call("tick", func(dt: float) -> void:
		d["look"] = float(d.get("look", 0.0)) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.2
			if host.call("someone_near", z.transform * xf, w * 0.5 + 0.4, 1.3):
				d["held"] = 1.2
		if d.has("force") and bool(d["force"]):
			d["held"] = 1.0
		if float(d["open"]) > 0.0:      # (it does not shut on whoever stands in it)
			var lp: Vector3 = (z.transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
			if absf(lp.x) < w * 0.5 + 0.35 and absf(lp.z) < 1.15 and absf(lp.y) < 2.2:
				d["held"] = maxf(0.6, float(d["held"]))
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = d["open"]
		var now := move_toward(was, 1.0 if float(d["held"]) > 0.0 else 0.0, dt * 0.9)
		if now == was:
			return
		if was == 0.0:
			host.call("sound", "door", z.transform * xf.origin, 0.5)
		d["open"] = now
		var b := Basis(Vector3.UP, -signf(pin.x) * float(d["dir"]) * PI * 0.5 * smoothstep(0.0, 1.0, now) * float(o.get("turn", 0.97)))
		n.transform = xf * Transform3D(b, pin - b * pin))
	for s: float in [-1.0, 1.0]:      # (the other side's first, then the room's)
		(d["uses"] as Array).append(z.call("use", xf * W(0, minf(1.25, h * 0.6), s * (t * 0.5 + 0.05)), str(o.get("prompt", "Push the panel")) if s > 0.0 else str(o.get("back", "Push the panel")), func(_c: Dictionary) -> bool:
			if (o.get("when", Callable()) as Callable).is_valid() and not bool((o["when"] as Callable).call()):
				host.call("toast", o.get("no", ["The panel", "It does not move."])[0], o.get("no", ["", "It does not move."])[1], 4.0)
				if o.has("tried"):
					(o["tried"] as Callable).call()
				return true
			if float(d["open"]) == 0.0:
				d["dir"] = s      # (from the room it goes into the wall, from the wall into the room)
			d["held"] = 6.0
			if o.has("then"):
				(o["then"] as Callable).call()
			return true, {"kind": "use", "reach": 1.9, "wide": 0.06, "front": xf.basis * W(0, 0, s), "name": o.get("name", "A panel that gives"), "sub": str(o.get("sub", "")) if s > 0.0 else "", "hidden": s > 0.0 and o.get("hidden", true)}))      # (wide: the other side's prompt is not offered through the leaf)
	return d


## THE HOOK BY A STAIR, for one thread of the cord (part of the manners: PLAN.md, section 5): a small iron hand out of the wall, palm up, its hue's silk
## round the wrist. Paid, the storey's stair is only a stair
static func hook(z: Node3D, k: Kit, p: Vector3, yaw: float, hue: String, said := "") -> void:
	k.push(k.at(p, yaw))
	O.slab(k, "n.lac", PackedVector2Array([V(-0.16, -0.24), V(0.16, -0.24), V(0.13, 0.26), V(-0.13, 0.26)]), 0.0, 0.03)
	O.slab(k, "l." + hue, PackedVector2Array([V(-0.12, -0.20), V(0.12, -0.20), V(0.10, 0.22), V(-0.10, 0.22)]), 0.03, 0.036)
	k.tube("n.iron", Kit.bend(PackedVector3Array([W(0, 0.10, 0.03), W(0, 0.09, 0.13), W(0, -0.02, 0.15), W(0, 0.0, 0.21), W(0, 0.05, 0.225)]), 0.03, 4), 0.011, 7, true)
	k.pop()
	var host: Node = z.get("host")
	var at := Transform3D(Basis(Vector3.UP, yaw), p)
	var q := Kit.new()
	for j in 5:
		var a := j * 1.2566
		q.tube("c." + hue, PackedVector3Array([W(0.004 * cos(a), 0.0, 0.004 * sin(a)), W(0.012 * cos(a), -0.10, 0.010 * sin(a)), W(0.020 * cos(a), -0.26 - 0.02 * j, 0.012 * sin(a))]), 0.0030, 5)
	var n: Node3D = z.call("mover", "Thread_" + hue, q, at * Transform3D(Basis.IDENTITY, W(0, 0.0, 0.152)))
	n.visible = false
	z.call("use", at * W(0, 0.0, 0.12), "Pay the storey its thread", func(_c: Dictionary) -> bool:
		if not bool(host.call("pay", hue)):
			host.call("toast", "The hook", "It has its thread.", 4.0)
			return true
		n.visible = true
		host.call("sound", "cloth", (z.transform * at).origin, 0.8)
		host.call("toast", "One thread, " + hue, said if said != "" else "The hook takes it. Somewhere under the floor a weight goes down, and stays down.", 7.0)
		return true, {"kind": "use", "reach": 1.8, "hook": hue, "name": "The hook", "sub": "One colour out of the cord", "until": func() -> bool: return bool(host.call("paid", hue))})


## A DOUBLE DOOR on hinges (black lacquer, bn_orn.gd leaf): it opens for whoever comes and shuts itself; it stops nobody. xf: its foot, its middle; it opens to its
## own -z. o: hue, near, rest [left, right] (how far it stands open anyway, radians), full, speed, one (a single leaf, hinged on the left), when (Callable -> bool)
static func gates(z: Node3D, name: String, xf: Transform3D, w: float, h: float, o := {}) -> Dictionary:
	var host: Node = z.get("host")
	var one: bool = o.get("one", false)
	var rest: Array = o.get("rest", [0.0, 0.0])
	var lw := (w if one else w * 0.5) - 0.006
	var hinge: Array = []
	var leaf: Array = []
	for s in (1 if one else 2):
		var q := Kit.new()
		q.push(Transform3D(Basis(Vector3.UP, PI * s), Vector3.ZERO))
		if o.has("leaf"):      # (somebody else's work)
			(o["leaf"] as Callable).call(q, lw, h - 0.012)
		else:
			O.leaf(q, lw, h - 0.012, o.get("hue", "crimson"))
		q.pop()
		var hx := xf * Transform3D(Basis.IDENTITY, Vector3((float(s) - 0.5) * w, 0.006, 0))
		hinge.append(hx)
		leaf.append(z.call("mover", "%s%s" % [name, "LR"[s]], q, hx))
		(leaf.back() as Node).set_meta("leaf", true)      # (for tools/dump_tris.gd: what is out of the way when somebody goes through)
	var d := {"name": name, "open": -1.0, "held": 0.0, "look": 0.0, "folk": false, "xf": xf, "w": w, "h": h}
	var set_at := func(e: float) -> void:
		for s in leaf.size():
			(leaf[s] as Node3D).transform = (hinge[s] as Transform3D) * Transform3D(Basis(Vector3.UP, (1.0 - 2.0 * s) * lerpf(float(rest[s]), float(o.get("full", 1.5)), e)), Vector3.ZERO)
	set_at.call(0.0)
	z.call("tick", func(dt: float) -> void:
		var lp: Vector3 = (z.transform * xf).affine_inverse() * (host.call("eye_feet") as Vector3)
		var near: float = o.get("near", 2.6)
		d["look"] = float(d["look"]) - dt
		if float(d["look"]) <= 0.0:
			d["look"] = 0.2
			d["folk"] = host.call("someone_near", z.transform * xf, w * 0.5 + 0.5, near)
		var may: bool = not (o.get("when", Callable()) as Callable).is_valid() or bool((o["when"] as Callable).call())
		if may and (d["folk"] or absf(lp.x) < w * 0.5 + 0.8 and absf(lp.z) < near and absf(lp.y) < 3.0):
			d["held"] = 1.1
		if d.has("force") and bool(d["force"]):
			d["held"] = 1.0
		d["held"] = maxf(0.0, float(d["held"]) - dt)
		var was: float = maxf(0.0, d["open"])
		var now := move_toward(was, 1.0 if float(d["held"]) > 0.0 else 0.0, dt * float(o.get("speed", 1.0)))
		if now == float(d["open"]):
			return
		if was == 0.0 and now > 0.0:
			host.call("sound", "door", z.transform * xf.origin, o.get("sound", 0.6))
		d["open"] = now
		set_at.call(now * now * (3.0 - 2.0 * now)))
	(z.get("doors") as Array).append(d)
	return d


## a lamp's visible flame in a hanging bowl of iron on three chains (part): the bowl at the origin, the chains `up` metres long to one ring
static func hanglamp(k: Kit, r := 0.34, up := 3.0) -> String:
	var nm := "hanglamp_%d_%d" % [roundi(r * 100), roundi(up * 10)]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		p.lathe("n.iron2", PackedVector2Array([V(0.0, -r * 0.55), V(r * 0.40, -r * 0.50), V(r * 0.82, -r * 0.20), V(r, 0.0), V(r, 0.0), V(r * 1.10, 0.02), V(r * 1.10, 0.02), V(r * 1.05, 0.045), V(r * 0.90, 0.0), V(r * 0.5, -r * 0.30)]), 22)
		p.lathe("n.gilt", PackedVector2Array([V(0.0, -r * 0.92), V(r * 0.10, -r * 0.84), V(r * 0.16, -r * 0.70), V(r * 0.06, -r * 0.56)]), 10)
		p.lathe("g.ember", PackedVector2Array([V(r * 0.88, -0.02), V(r * 0.4, 0.01), V(0.0, 0.02)]), 16)
		p.put(O.flame(p, r * 0.22, r * 0.65), p.at(W(0, 0.02, 0)))
		for j in 3:
			var a := TAU * j / 3.0 + 0.4
			p.tube("n.iron", PackedVector3Array([W(cos(a) * r * 1.05, 0.03, sin(a) * r * 1.05), W(0, up, 0)]), 0.012, 5)
	return nm


## a blank porcelain face, life size, on its tie: what the wardrobe has two hundred of, and one of them goes along in the bag. Middle at the origin
static func blank_face(k: Kit, s := 1.0) -> void:
	k.put(S.part(k, "face", {"skin": "s.porc", "tie": "s.black"}), S.at(Vector3.ZERO, 0.0, s))


# ------------------------------------------------------------------ many alike that turn, each by itself
## WHEELS IN A ROW: one kit drawn at many places, each turning about its own upright; one draw call a stuff. They go one way only (against the hand: seen from
## above, against the clock) and have a pawl in them for whoever comes the other way. at: Array of Transform3D (in order of the walk); o: near (metres: whoever
## passes that near, going the right way, sets them off), way (Vector3: the right way along the row), slow (seconds to come to rest)
## Returns {v: PackedFloat32Array of speeds, run: Callable(from: int)}: `run` sends a wave along the row from there
static func spinners(z: Node3D, name: String, kit: Kit, at: Array, o := {}) -> Dictionary:
	var host: Node = z.get("host")
	var one: Node3D = z.call("mover", name, kit)
	var mms: Array = []
	for c: Node in one.get_children():
		if not c is MeshInstance3D:
			continue
		var mi := c as MeshInstance3D
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		mm.instance_count = at.size()
		var n := MultiMeshInstance3D.new()
		n.name = "%s_%s" % [name, mi.name]
		n.multimesh = mm
		n.layers = mi.layers
		n.material_override = mi.material_override
		n.cast_shadow = mi.cast_shadow
		n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		n.set_meta("moves", true)
		z.add_child(n)
		for j in at.size():
			mm.set_instance_transform(j, at[j])
		mms.append(mm)
		mi.queue_free()
	var v := PackedFloat32Array()
	var a := PackedFloat32Array()
	var go := PackedFloat32Array()      # seconds until the wave is there; below nothing: it is not coming
	for j in at.size():
		v.append(0.0)
		a.append(h1(j, 40) * TAU)
		go.append(-1.0)
	var st := {"v": v, "a": a, "go": go, "live": true, "clack": 0.0}
	var near: float = o.get("near", 1.05)
	var way: Vector3 = o.get("way", Vector3.FORWARD)
	var slow: float = o.get("slow", 7.0)
	z.call("tick", func(dt: float) -> void:
		var vs: PackedFloat32Array = st["v"]
		var an: PackedFloat32Array = st["a"]
		var gs: PackedFloat32Array = st["go"]
		var w: CharacterBody3D = host.get("walker")
		var by := Vector3.INF
		var fast := 0.0
		if w != null and bool(host.get("walk_mode")):
			by = z.transform.affine_inverse() * w.global_position
			fast = (z.transform.basis.inverse() * w.velocity).dot(way)
		st["clack"] = maxf(0.0, float(st["clack"]) - dt)
		var any := false
		for j in vs.size():
			if gs[j] >= 0.0:
				gs[j] -= dt
				any = true
				if gs[j] < 0.0:
					vs[j] = 5.5 + 2.0 * h1(j, 41)
					if j % 4 == 0:
						host.call("sound", "wheel", z.transform * (at[j] as Transform3D).origin, 0.4)
			if by != Vector3.INF and absf(fast) > 0.4:
				var p: Vector3 = (at[j] as Transform3D).origin
				if Vector2(p.x - by.x, p.z - by.z).length() < near and absf(p.y - by.y) < 1.8:
					if fast > 0.0:
						if vs[j] < fast * 3.0:
							if vs[j] < 0.6:
								host.call("sound", "wheel", z.transform * p, 0.35)
							vs[j] = lerpf(vs[j], fast * 3.6, clampf(dt * 6.0, 0.0, 1.0))
					elif float(st["clack"]) <= 0.0:
						st["clack"] = 0.55
						host.call("sound", "clack", z.transform * p, 0.5)
			if vs[j] > 0.0:
				any = true
				vs[j] = maxf(0.0, vs[j] - dt * (0.25 + vs[j]) * 3.0 / slow)
				an[j] = fposmod(an[j] + vs[j] * dt, TAU)
				var xf: Transform3D = (at[j] as Transform3D) * Transform3D(Basis(Vector3.UP, an[j]), Vector3.ZERO)
				for mm: MultiMesh in mms:
					mm.set_instance_transform(j, xf)
		st["v"] = vs
		st["a"] = an
		st["go"] = gs
		st["live"] = any)
	st["run"] = func(from: int) -> void:
		var gs: PackedFloat32Array = st["go"]
		var p0: Vector3 = (at[clampi(from, 0, at.size() - 1)] as Transform3D).origin
		for j in range(maxi(from, 0), at.size()):
			gs[j] = p0.distance_to((at[j] as Transform3D).origin) / 5.5
		st["go"] = gs
	return st

## STEAM off a kettle, smoke off a cone: three crossed ribbons, w across and h high, in the shader the monasteries use. o: tint, under, energy, opacity, speed, curl, drift
static func steam(z: Node3D, name: String, p: Vector3, w := 0.16, h := 0.8, o := {}) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 14
	for j in 3:
		var a := PI * j / 3.0
		var u := W(cos(a), 0, sin(a))
		for r in n:
			for q: Array in [[0.0, r], [1.0, r], [1.0, r + 1], [0.0, r], [1.0, r + 1], [0.0, r + 1]]:
				var t := float(q[1]) / n
				st.set_normal(W(-u.z, 0, u.x))
				st.set_uv(V(q[0], t))
				st.add_vertex(u * (float(q[0]) - 0.5) * w * (0.35 + 0.65 * t) + W(0, h * t, 0))
	var s := ShaderMaterial.new()
	s.shader = load("res://shaders/longsong_incense_smoke.gdshader")
	for q: Array in [["smoke_tint", o.get("tint", W(0.62, 0.66, 0.72))], ["underglow_color", o.get("under", W(1.0, 0.62, 0.30))], ["underglow_strength", o.get("energy", 0.25)], ["opacity", o.get("opacity", 0.30)], ["rise_speed", o.get("speed", 0.42)],
			["curl_amp", o.get("curl", w * 0.35)], ["wind_drift", o.get("drift", V(0.015, 0.008))]]:
		s.set_shader_parameter(q[0], q[1])
	var mi := MeshInstance3D.new()
	mi.name = name
	mi.mesh = st.commit()
	mi.material_override = s
	mi.position = p
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	return mi
