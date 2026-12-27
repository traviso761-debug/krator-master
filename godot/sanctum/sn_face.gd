extends RefCounted
## THE FACE. Every mask, every head in a niche, the giant in the Undercroft and the leaf-gilt one in the solar are this one face: long,
## level, the eyes shut. It is a height over a plan (x -0.86..0.86, y -1.30 chin..1.26 brow), sculpted in the order a carver goes: the
## egg, the brow that runs down into the nose, the ball of the eye and the lid lying over it, the nose with an underside that slopes
## back (a flat triangle there reads as a skull's), the lips with an edge, the chin, and last the cheeks, full. `z` is the height, and
## `draw` lays a net on it whose rows run along the lids and the mouth, so that few of them are enough for a clean line.

const ROWS := [-1.30, -1.27, -1.21, -1.13, -1.05, -0.97, -0.89, -0.83, -0.785, -0.752, -0.725, -0.695, -0.665, -0.646, -0.632, -0.618, -0.600, -0.575, -0.550, -0.530, -0.512, -0.480, -0.445, -0.410, -0.375, -0.340, -0.300, -0.250,
	-0.190, -0.120, -0.050, 0.010, 0.050, 0.072, 0.082, 0.092, 0.115, 0.150, 0.190, 0.222, 0.240, 0.262, 0.295, 0.330, 0.360, 0.390, 0.420, 0.460, 0.520, 0.620, 0.740, 0.860, 0.980, 1.09, 1.18, 1.235, 1.26]
const COLS := [0.0, 0.028, 0.056, 0.084, 0.112, 0.140, 0.172, 0.205, 0.240, 0.280, 0.325, 0.375, 0.430, 0.485, 0.540, 0.590, 0.640, 0.690, 0.740, 0.785, 0.822, 0.846, 0.860]
const LASH_ROW := 0.082
const LIP_ROW := -0.632


static func _g(x: float, s: float) -> float:
	return exp(-(x / s) * (x / s))


static func outline(y: float) -> float:
	return 0.86 * pow(maxf(1.0 - pow(absf(y + 0.02) / 1.30, 2.6), 0.0), 1.0 / 2.3)


## the line of the shut lids at ax, and of the mouth
static func lash(ax: float) -> float:
	var u := (ax - 0.385) / 0.245
	return 0.075 + 0.030 * u * u + 0.012 * u


static func lip(ax: float) -> float:
	return -0.632 + 0.050 * pow(minf(ax / 0.28, 1.25), 2.4) - 0.010 * _g(ax, 0.045)


static func brow(ax: float) -> float:
	return 0.405 + 0.085 * sin(clampf((ax - 0.085) / 0.70, 0.0, 1.0) * PI * 0.86) - 0.08 * pow(maxf(1.0 - ax / 0.17, 0.0), 1.6)


## how far the face stands out at (x, y), in units of its own relief; -1 outside it
static func z(x: float, y: float) -> float:
	var ax := absf(x)
	var r := 1.0 - pow(ax / 0.86, 2.3) - pow(absf(y + 0.02) / 1.30, 2.6)
	if r < 0.0:
		return -1.0
	var h := pow(r, 0.42) * 0.60
	h += -0.05 * smoothstep(0.45, 1.15, y) + 0.040 * _g(y + 0.66, 0.36) * _g(ax, 0.40)
	# the brow: one line from the temple, over the eye, into the side of the nose; under it the socket
	var d := brow(ax) - y
	h -= 0.112 * smoothstep(-0.004, 0.085, d) * smoothstep(-0.42, 0.06, y) * smoothstep(0.070, 0.215, ax + 0.05 * clampf(0.1 - y, 0.0, 1.0)) * (1.0 - smoothstep(0.56, 0.84, ax)) * (1.0 - 0.40 * smoothstep(0.28, 0.66, ax))
	h += 0.026 * _g(d + 0.020, 0.040) * smoothstep(0.03, 0.16, ax) * (1.0 - smoothstep(0.56, 0.82, ax))
	# the ball of the eye, its lower edge lost in the cheek; the lid over it, a ledge; the lid's fold
	var u := (ax - 0.385) / 0.285
	var v := (y - 0.125) / (0.170 if y > 0.125 else 0.215)
	var q := maxf(1.0 - u * u - v * v, 0.0)
	h += 0.108 * pow(q, 1.55 - 0.70 * smoothstep(0.02, 0.20, y))
	var l := y - lash(ax)
	var near := 1.0 - smoothstep(0.170, 0.262, absf(ax - 0.385))
	if near > 0.0:
		h -= near * 0.036 * (1.0 - smoothstep(-0.010, 0.006, l)) * exp(-maxf(-l, 0.0) / 0.085)
		h += near * (0.010 * _g(l - 0.020, 0.020) - 0.016 * _g(y - 0.238 - 0.026 * (1.0 - u * u), 0.017))
	# the nose
	var t := clampf((0.42 - y) / 0.72, 0.0, 1.0)
	var e := clampf((ax - 0.020 - 0.030 * t) / (0.090 + 0.075 * t), 0.0, 1.0)
	h += (0.080 + 0.215 * pow(t, 1.10)) * maxf(1.0 - e * e * (3.0 - 2.0 * e) * 0.55 - 0.45 * e, 0.0) * smoothstep(-0.450, -0.300, y + 0.35 * ax * ax) * (1.0 - smoothstep(0.30, 0.56, y))
	h += 0.034 * _g(ax, 0.080) * _g(y + 0.262, 0.085)
	h += 0.070 * _g(ax - 0.128, 0.056) * _g(y + 0.318, 0.072) - 0.018 * _g(ax - 0.205, 0.026) * _g(y + 0.300, 0.080)
	h -= 0.016 * _g(ax, 0.028) * smoothstep(-0.550, -0.510, y) * (1.0 - smoothstep(-0.46, -0.41, y))
	# the lips
	if ax < 0.36 and y < -0.45 and y > -0.95:
		var m := lip(ax)
		e = clampf(ax / 0.285, 0.0, 1.0)
		var on := 1.0 - smoothstep(0.42, 1.0, e)      # (they sink into the corners: a thin ridge there tears on any net)
		if y >= m:
			var a := clampf((-0.528 - 0.014 * _g(ax, 0.030) - 0.074 * pow(e, 2.4) + 0.012 * _g(ax - 0.075, 0.05) - y) / maxf(-0.528 - 0.074 * pow(e, 2.4) - m, 0.01), 0.0, 1.0)
			h += on * 0.058 * smoothstep(0.0, 0.30, a) * (1.0 - 0.55 * a * a)
		else:
			var a := clampf((m - y) / maxf(m + 0.752 - 0.158 * pow(e, 2.6), 0.01), 0.0, 1.0)
			h += on * (0.066 * smoothstep(0.0, 0.45, a) * (1.0 - smoothstep(0.62, 1.0, a)) + 0.026 * (1.0 - smoothstep(0.0, 0.45, a)))
		h -= 0.022 * _g(y - m, 0.016) * (1.0 - smoothstep(0.20, 0.32, ax))
	h -= 0.020 * _g(ax - 0.302, 0.032) * _g(y + 0.592, 0.040)
	h += -0.040 * _g(ax, 0.22) * _g(y + 0.835, 0.055) + 0.072 * _g(ax, 0.22) * _g(y + 1.02, 0.135)
	h += 0.050 * _g(ax - 0.50, 0.24) * _g(y + 0.14, 0.30)
	return maxf(h, 0.0)


## the stations of a net: a list thinned to n steps or, for a giant, split until there are as many
static func _stations(full: Array, n: int, keep: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if n >= full.size() - 1:
		var parts := ceili(float(n) / (full.size() - 1))
		for i in full.size() - 1:
			for j in parts:
				out.append(lerpf(full[i], full[i + 1], float(j) / parts))
		out.append(full[full.size() - 1])
		return out
	var last := -1
	for i in n + 1:
		var j := roundi(float(i) * (full.size() - 1) / n)
		for q: float in keep:      # (a coarse net keeps the lids and the mouth)
			var w := full.find(q)
			if absi(w - j) * n * 2 <= full.size() - 1:
				j = w
		if j != last:
			out.append(full[j])
			last = j
	return out


## the face as a surface: hw its half width, depth its relief, facing +z, its middle at the origin; about nx by ny cells.
## facets: every triangle flat, as roughed out in stone. x0..x1 (of -1..1): a part of it (a door's leaf)
static func draw(p: RefCounted, key: String, hw: float, depth: float, nx := 28, ny := 40, facets := false, x0 := -0.86, x1 := 0.86) -> void:
	var ys := _stations(ROWS, ny, [LASH_ROW, LIP_ROW])
	var half := _stations(COLS, maxi(int(nx * 0.5), 3), [0.0])
	var xs := PackedFloat32Array()
	for i in range(half.size() - 1, 0, -1):
		xs.append(-half[i])
	xs.append_array(half)
	var rows: Array = []
	for y0: float in ys:
		var row := PackedVector3Array()
		for c in xs.size():
			var x := xs[c]
			if (x < x0 and c + 1 < xs.size() and xs[c + 1] <= x0) or (x > x1 and xs[c - 1] >= x1):
				continue
			x = clampf(x, x0, x1)
			var ax := absf(x)
			# the rows near the lids and the mouth bend with them
			var y := y0 + (lash(ax) - LASH_ROW) * exp(-pow((y0 - LASH_ROW) / 0.09, 2.0)) * (1.0 - smoothstep(0.26, 0.42, absf(ax - 0.385)))
			y += (lip(ax) - LIP_ROW) * exp(-pow((y0 - LIP_ROW) / 0.08, 2.0)) * (1.0 - smoothstep(0.30, 0.44, ax))
			# and the outer columns draw in to the outline
			var o := outline(y)
			var w := 0.62 * o / 0.86
			if ax > w:
				ax = w + (o - w) * (ax - w) / (0.86 - w)
			x = signf(x) * ax
			row.append(Vector3(x * hw, y * hw, maxf(z(x * 0.9999, y), 0.0) * depth))
		rows.append(row)
	if not facets:
		p.call("sheet", key, rows, false, 1.0)
		return
	for j in rows.size() - 1:
		for i in (rows[0] as PackedVector3Array).size() - 1:
			var a: Vector3 = rows[j][i]
			var b: Vector3 = rows[j][i + 1]
			var c: Vector3 = rows[j + 1][i + 1]
			var d: Vector3 = rows[j + 1][i]
			for t: Array in [[a, b, c], [a, c, d]]:
				var n: Vector3 = ((t[1] as Vector3) - t[0]).cross((t[2] as Vector3) - t[0])
				if n.length_squared() < 1e-12:
					continue
				p.call("face", key, PackedVector3Array(t), n if n.z > 0.0 else -n)


## a whole head, the face's middle at the origin, in units of hw: the face, the jaw carried back, two ears, the back of the skull and a
## neck that leans forward to the shoulders. What it wears is `wear`.
static func head(p: RefCounted, key: String, hw: float, nx := 26, ny := 40, ears := true, facets := false) -> void:
	draw(p, key, hw, hw * 1.40, nx, ny, facets)
	# the side of the head: the face's own outline taken back, a little narrower behind
	var ys := PackedFloat32Array()
	for i in 23:
		ys.append(-0.02 - cos(PI * i / 22.0) * 1.2995)
	var side: Array = []
	for q: Array in [[0.10, 0.978], [0.0, 0.998], [-0.10, 1.004], [-0.45, 1.0], [-0.80, 0.955], [-1.10, 0.84], [-1.32, 0.62], [-1.44, 0.32], [-1.47, 0.0]]:
		var row := PackedVector3Array()
		for s: float in [1.0, -1.0]:
			for i in ys.size():
				var y: float = ys[i] if s > 0.0 else ys[ys.size() - 1 - i]
				var lift := 0.0 if y > -0.3 else (-0.3 - y) * 0.42 * smoothstep(0.1, 1.0, -float(q[0]))      # (the jaw rises toward the ear)
				var c: float = 1.0 if q[1] == 1.0 else float(q[1])
				row.append(Vector3(s * outline(y) * c, (y + 0.02) * (c * 0.5 + 0.5 if y > 0.0 else c * 0.5 + 0.5) - 0.02 + lift, q[0]) * hw)
		side.append(row)
	p.call("sheet", key, side, false, -1.0)
	# the neck
	var neck: Array = []
	for q: Array in [[-2.05, 0.66, 0.60, -0.52], [-1.90, 0.55, 0.55, -0.50], [-1.72, 0.49, 0.52, -0.46], [-1.40, 0.47, 0.52, -0.40], [-1.00, 0.48, 0.52, -0.34], [-0.70, 0.50, 0.52, -0.32]]:
		var row := PackedVector3Array()
		for i in 19:
			var a := TAU * i / 18.0
			row.append(Vector3(cos(a) * float(q[1]), q[0], -sin(a) * float(q[2]) + float(q[3])) * hw)
		neck.append(row)
	p.call("sheet", key, neck, true, 1.0)
	if not ears:
		return
	for s: float in [-1.0, 1.0]:
		var at := func(z: float, y: float, o: float) -> Vector3: return Vector3(s * (0.835 + o - 0.10 * z), y, z - 0.20) * hw
		var rim := PackedVector3Array()
		for q: Array in [[0.13, 0.02, 0.00], [0.17, 0.16, 0.05], [0.10, 0.30, 0.10], [-0.04, 0.355, 0.14], [-0.18, 0.30, 0.17], [-0.235, 0.14, 0.18], [-0.20, -0.04, 0.15], [-0.10, -0.20, 0.10], [0.02, -0.315, 0.06], [0.12, -0.325, 0.03],
				[0.165, -0.22, 0.01]]:
			rim.append(at.call(q[0], q[1], q[2]))
		p.call("tube", key, _smooth(rim), 0.040 * hw, 6, true)
		var fold := PackedVector3Array()
		for q: Array in [[0.08, 0.17, 0.05], [-0.02, 0.23, 0.09], [-0.11, 0.17, 0.115], [-0.115, 0.02, 0.105], [-0.04, -0.12, 0.07], [0.05, -0.16, 0.045]]:
			fold.append(at.call(q[0], q[1], q[2]))
		p.call("tube", key, _smooth(fold), 0.030 * hw, 5, true)
		var hub: Vector3 = at.call(0.0, 0.0, 0.045)
		for i in rim.size():
			p.call("face", key, PackedVector3Array([hub, rim[i], rim[(i + 1) % rim.size()]]), Vector3(s, 0, 0.12))


static func _smooth(pts: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for i in pts.size() - 1:
		var a := pts[maxi(i - 1, 0)]
		var d := pts[mini(i + 2, pts.size() - 1)]
		for j in 2:
			out.append(pts[i].cubic_interpolate(pts[i + 1], a, d, j * 0.5))
	out.append(pts[pts.size() - 1])
	return out
