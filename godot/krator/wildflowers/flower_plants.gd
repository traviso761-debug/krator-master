extends RefCounted
## THE WILDFLOWERS AS PLANTS (2026-12-25): what one flower of krator/wildflowers/wildflowers.gd is made of. A plant is up to STEMS stems
## from one root, each with a head of its own size, height and bearing, a bud or two, and leaves at its foot. Two meshes a form, one pose:
##   near(form)   the head in the round: rays, cupped petals, a domed eye, florets round a stalk. For the first ten steps
##   card(form)   the same heads as one square each, its petals cut out by the shader, the stems ribbons. For the rest of the ring
## Neither holds a pose. The vertices lie in the frame of their own part and shaders/lib/wildflower_plant puts the part on its stem, bent by the
## plant's own numbers, so a mesh serves every plant and the two meshes stand alike:
##   VERTEX, NORMAL   stem: round it (x, z a circle of 1); leaf: x across, z outward, y up, in leaves; petal and eye: in head radii, y the way
##                    the head looks; floret: in spike radii, y along the stem
##   COLOR            r the part (0 stem, 0.25 leaf, 0.5 petal, 0.75 eye, 1 floret), g how far up its stem it sits (0 to 1; a leaf at the foot 0),
##                    b which stem or leaf, in eighths, a how open to the light it lies
##   UV               across the part and along it, 0 to 1     UV2  x a number of its own, y its size beside the others'

const STEMS := 6
enum { DAISY, POPPY, STAR, SPIKE }

static var _made := {}


static func near(form: int) -> ArrayMesh:
	return _of(form, true)


static func card(form: int) -> ArrayMesh:
	return _of(form, false)


static func _of(form: int, full: bool) -> ArrayMesh:
	var k := form * 2 + int(full)
	if not _made.has(k):
		_made[k] = _build(form, full)
	return _made[k]


class Build:
	var st := SurfaceTool.new()
	var col := Color()
	var own := Vector2(0.5, 1.0)

	func _init() -> void:
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

	func part(p: float, up: float, which: int) -> void:
		col = Color(p, up, which / 8.0, 1.0)

	func v(p: Vector3, n: Vector3, uv: Vector2, open := 1.0, up := -1.0) -> void:
		st.set_color(Color(col.r, col.g if up < 0.0 else up, col.b, open))
		st.set_normal(n)
		st.set_uv(uv)
		st.set_uv2(own)
		st.add_vertex(p)

	# a strip or a patch of rows of points: [position, normal, uv, open, up] each
	func patch(rows: Array) -> void:
		for j in rows.size() - 1:
			var a: Array = rows[j]
			var b: Array = rows[j + 1]
			for i in a.size() - 1:
				for q: Array in [a[i], b[i], a[i + 1], a[i + 1], b[i], b[i + 1]]:
					v(q[0], q[1], q[2], q[3], q[4] if q.size() > 4 else -1.0)


static func _build(form: int, full: bool) -> ArrayMesh:
	var b := Build.new()
	var r := RandomNumberGenerator.new()
	r.seed = 90210 + form
	var stems := STEMS if form != SPIKE else 4
	for k in stems:
		var bud := form != SPIKE and k == stems - 2        # (one of them has not opened yet)
		_stem(b, k, full, form)
		if form == SPIKE:
			_spike(b, r, k, full)
		elif full:
			_head(b, r, k, form, bud)
		else:
			b.part(0.5, 1.0, k)
			b.own = Vector2(r.randf(), 0.42 if bud else 1.0)
			var q := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
			for i: int in [0, 1, 2, 0, 2, 3]:
				b.v(Vector3(q[i].x, 0.0, q[i].y), Vector3.UP, q[i] * 0.5 + Vector2(0.5, 0.5))
	_leaves(b, r, form, full)
	b.st.index()
	return b.st.commit()


# a stem: a three-sided reed near by, a ribbon the shader turns to the eye further off
static func _stem(b: Build, k: int, full: bool, form: int) -> void:
	b.part(0.0, 0.0, k)
	b.own = Vector2(fposmod(k * 0.618, 1.0), 1.0)
	var to := 1.0 if form != SPIKE else 0.98
	var rows: Array = []
	var n := 5 if full else 2
	for j in n + 1:
		var t := to * j / n
		var row: Array = []
		if full:
			for i in 4:
				var a := TAU * i / 3.0
				var d := Vector3(cos(a), 0.0, sin(a))
				row.append([d * lerpf(1.15, 0.80, t), d, Vector2(i / 3.0, t), 1.0, t])
		else:
			for s: float in [-1.0, 1.0]:
				row.append([Vector3(s, 0.0, 0.0), Vector3.UP, Vector2(s * 0.5 + 0.5, t), 1.0, t])
		rows.append(row)
	b.patch(rows)


# one petal or ray: rows from its throat to its tip, each three points across (two when thin)
#   shape: [[how far out, how high, half its width], ...] in head radii; ang: which way it lies; cup: its edges stand up by this
static func _petal(b: Build, ang: float, shape: Array, cup: float, thin: bool, wob: float) -> void:
	var out := Vector3(cos(ang), 0.0, sin(ang))
	var side := Vector3(-out.z, 0.0, out.x)
	var rows: Array = []
	for j in shape.size():
		var q: Array = shape[j]
		var w: float = q[2]
		var p := out * float(q[0]) + Vector3.UP * float(q[1])
		var j0 := maxi(j - 1, 0)
		var j1 := mini(j + 1, shape.size() - 1)
		var along := (out * (float(shape[j1][0]) - float(shape[j0][0])) + Vector3.UP * (float(shape[j1][1]) - float(shape[j0][1]))).normalized()
		var row: Array = []
		var f := float(j) / (shape.size() - 1)
		for i: int in ([-1, 1] if thin else [-1, 0, 1]):
			var lift := cup * w * absf(i) + wob * w * i * sin(ang * 5.0 + f * 4.0)
			var n := side.cross(along).normalized()
			if n.y < 0.0:
				n = -n
			n = (n - side * i * (cup * 1.4 + 0.22) + Vector3.UP * 0.12).normalized()
			row.append([p + side * w * i + Vector3.UP * lift, n, Vector2(i * 0.5 + 0.5, f), lerpf(0.55, 1.0, minf(f * 1.6, 1.0))])
		rows.append(row)
	b.patch(rows)


static func _head(b: Build, r: RandomNumberGenerator, k: int, form: int, bud: bool) -> void:
	b.part(0.5, 1.0, k)
	if bud:
		# closed yet: a drop of its petals' colour, in a green cup
		for part in 2:
			b.part(0.5 if part == 0 else 0.25, 1.0, k)
			b.own = Vector2(0.5, 1.0)
			var rows: Array = []
			var prof: Array = [[0.10, -0.30], [0.34, 0.0], [0.30, 0.42], [0.06, 0.78]] if part == 0 else [[0.08, -0.36], [0.38, -0.04], [0.33, 0.28]]
			for j in prof.size():
				var row: Array = []
				for i in 6:
					var a := TAU * i / 5.0
					var d := Vector3(cos(a), 0.0, sin(a))
					row.append([d * float(prof[j][0]) + Vector3.UP * float(prof[j][1]), (d + Vector3.UP * (0.2 + 0.5 * j / prof.size())).normalized(), Vector2(i / 5.0, float(j) / prof.size()), 0.9])
				rows.append(row)
			b.patch(rows)
		return
	if form == DAISY:
		var n := 13 + (k * 5) % 5
		for i in n:
			var a := TAU * (i + r.randf_range(-0.18, 0.18)) / n
			var l := r.randf_range(0.88, 1.04)
			var dip := r.randf_range(-0.16, 0.10)
			b.own = Vector2(r.randf(), 1.0)
			_petal(b, a, [[0.20, 0.02, 0.045], [0.52 * l, 0.10 + dip * 0.3, 0.125], [0.86 * l, 0.06 + dip * 0.8, 0.115], [1.0 * l, 0.01 + dip, 0.045]], 0.10, true, 0.0)
		_eye(b, k, 0.27, 0.16, 7)
	elif form == POPPY:
		for i in 4:                                        # two inner petals, two outer ones, broad and creased
			var a := PI * 0.5 * i + r.randf_range(-0.12, 0.12)
			var inner := i % 2
			var up := 0.10 * inner
			b.own = Vector2(r.randf(), 1.0)
			_petal(b, a, [[0.04, 0.02, 0.05], [0.36, 0.10 + up, 0.42], [0.74, 0.30 + up, 0.66], [0.98, 0.52 + up + r.randf_range(-0.08, 0.05), 0.40]], 0.16, false, 0.10)
		_eye(b, k, 0.15, 0.24, 6)
	else:
		for i in 5:
			var a := TAU * (i + r.randf_range(-0.08, 0.08)) / 5.0
			b.own = Vector2(r.randf(), 1.0)
			_petal(b, a, [[0.08, 0.02, 0.06], [0.46, 0.13, 0.30], [0.82, 0.26, 0.34], [1.0, 0.30 + r.randf_range(-0.06, 0.04), 0.17]], 0.18, false, 0.0)
		_eye(b, k, 0.20, 0.13, 6)


# its eye: a dome
static func _eye(b: Build, k: int, wide: float, high: float, n: int) -> void:
	b.part(0.75, 1.0, k)
	b.own = Vector2(0.5, 1.0)
	var rows: Array = []
	for q: Array in [[1.0, 0.10, 1.0], [0.72, 0.72, 0.72], [0.0, 1.0, 0.0]]:
		var row: Array = []
		for i in n + 1:
			var a := TAU * i / n
			var d := Vector3(cos(a), 0.0, sin(a))
			row.append([d * wide * float(q[0]) + Vector3.UP * (0.03 + high * float(q[1])), (d * float(q[0]) + Vector3.UP * (1.15 - float(q[0]))).normalized(), Vector2(float(i) / n, float(q[2])), lerpf(1.0, 0.7, float(q[0]))])
		rows.append(row)
	b.patch(rows)


# a spike: florets round the stalk in a spiral, opening from below, buds at its tip; as a card: a ribbon that turns to the eye, which the shader
# cuts florets out of
static func _spike(b: Build, r: RandomNumberGenerator, k: int, full: bool) -> void:
	const FOOT := 0.46
	if not full:
		b.part(1.0, 1.0, k)
		b.own = Vector2(r.randf(), 0.5)
		var rows: Array = []
		for j in 3:
			var f := j / 2.0
			var row: Array = []
			for s: float in [-1.0, 1.0]:
				row.append([Vector3(s, 0.0, 0.0), Vector3.UP, Vector2(s * 0.5 + 0.5, f), lerpf(0.75, 1.0, f), lerpf(FOOT, 1.0, f)])
			rows.append(row)
		b.patch(rows)
		return
	const N := 46
	for i in N:
		var f := float(i) / (N - 1)
		var t := lerpf(FOOT, 0.995, pow(f, 0.92))
		var a := i * 2.39996 + r.randf_range(-0.25, 0.25)
		var out := Vector3(cos(a), 0.0, sin(a))
		var side := Vector3(-out.z, 0.0, out.x)
		var big := lerpf(1.0, 0.22, pow(f, 1.25)) * r.randf_range(0.85, 1.1)     # (their length outward, in spike radii)
		var w := big * lerpf(0.46, 0.60, r.randf())
		b.part(1.0, t, k)
		b.own = Vector2(r.randf(), f)
		var hang := lerpf(-0.42, 0.55, f)                                       # the open ones look out and a little down, the buds up
		var tip := out * big + Vector3.UP * hang * big
		var n := (out + Vector3.UP * 0.45).normalized()
		# a bell: its back a ridge, its two cheeks falling to the sides
		var back := Vector3.UP * 0.24 * big
		for s: float in [-1.0, 1.0]:
			var ns := (n + side * s * 0.75).normalized()
			b.v(out * 0.06 + back * 0.4, n, Vector2(0.5, 0.0), 0.55)
			b.v(tip * 0.62 + back + side * 0.0, n, Vector2(0.5, 0.55), 0.95)
			b.v(tip * 0.80 + side * s * w - Vector3.UP * 0.10 * big, ns, Vector2(0.5 + 0.5 * s, 0.80), 0.95)
			b.v(tip * 0.62 + back, n, Vector2(0.5, 0.55), 0.95)
			b.v(tip * 1.02 + back * 0.15, n, Vector2(0.5, 1.0), 1.0)
			b.v(tip * 0.80 + side * s * w - Vector3.UP * 0.10 * big, ns, Vector2(0.5 + 0.5 * s, 0.80), 0.95)


# the leaves: a rosette at the foot, a few up the stems
static func _leaves(b: Build, r: RandomNumberGenerator, form: int, full: bool) -> void:
	var list: Array = []                                    # [its number, up its stem, length beside the others', half its width in lengths, how high it arches]
	var rosette: int = [7, 6, 6, 7][form]
	for i in (rosette if full else 4):
		list.append([i, 0.0, r.randf_range(0.62, 1.12), [0.13, 0.17, 0.20, 0.12][form], r.randf_range(0.30, 0.72)])
	for k in ((3 if form != SPIKE else 4) if full else 1):
		list.append([k, r.randf_range(0.20, 0.44), r.randf_range(0.34, 0.55), [0.12, 0.16, 0.18, 0.15][form], r.randf_range(0.35, 0.8)])
	for q: Array in list:
		b.part(0.25, q[1], q[0])
		b.own = Vector2(r.randf(), q[2])
		var rows: Array = []
		var n := 4 if full else 2
		for j in n + 1:
			var f := float(j) / n
			# narrow at its foot, broadest past the middle, pointed; up and over
			var w := float(q[3]) * (0.22 + 1.0 * sin(PI * pow(f, 1.35)) if f < 1.0 else 0.0)
			var y := float(q[4]) * (f - 0.92 * f * f)
			var row: Array = []
			var dy := float(q[4]) * (1.0 - 1.84 * f)
			var nn := Vector3(0.0, 1.0, -dy).normalized()
			for i: int in ([-1, 0, 1] if full else [-1, 1]):
				row.append([Vector3(w * i, y + absf(i) * w * 0.35, f), (nn - Vector3(i * 0.35, 0.0, 0.0)).normalized(), Vector2(i * 0.5 + 0.5, f), lerpf(0.55, 1.0, f)])
			rows.append(row)
		b.patch(rows)
