extends RefCounted
## LIVING ROCK for the house of the Ninth: walls of a cave or a cleft, a vault over it, a boulder; rough because its surface is pushed out of a plain one by a
## field that depends on the place alone, so that two pieces that meet do meet. Static functions that take the kit; the stuff is `n.rock` out of doors, `n.rockd`
## in a wet cave (shaders/bn_rock.gdshader: it is laid on by the world's own axes and needs no UVs).
##   wall(k, key, path, y0, y1, o)    a face over a line on the ground, seen from the side `o.at`
##   vault(k, key, poly, y, o)        a roof seen from below, that comes down at its edges
##   boulder(k, r, seed)              a part, its foot at the origin
##   out(p, o)                        how far the rock stands out of its plain wall at a place, metres

const Kit := preload("res://sanctum/sn_kit.gd")

static var _fn := {}


static func field(seed: int, size: float) -> FastNoiseLite:
	var key := "%d_%d" % [seed, roundi(size * 100.0)]
	if not _fn.has(key):
		var f := FastNoiseLite.new()
		f.seed = seed
		f.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		f.frequency = 1.0 / size
		f.fractal_type = FastNoiseLite.FRACTAL_RIDGED
		f.fractal_octaves = 4
		f.fractal_gain = 0.45
		_fn[key] = f
	return _fn[key]


## o: amp (how much, metres), size (of its masses), seed, ledges [y, ..] (below each it stands out by `shelf` like a shelf), shelf, calm (Callable(p) -> 0..1: how much
## of the roughness there is there), strata (metres between its beds; 0 none)
static func out(p: Vector3, o: Dictionary) -> float:
	var amp: float = o.get("amp", 0.9)
	var size: float = o.get("size", 5.0)
	var seed: int = o.get("seed", 1)
	var a := field(seed, size).get_noise_3dv(p) * 0.5 + 0.5
	var b := field(seed + 7, size * 0.27).get_noise_3dv(Vector3(p.x, p.y * 1.7, p.z)) * 0.5 + 0.5
	var v := a * 0.72 + b * 0.28
	var st: float = o.get("strata", 1.15)
	if st > 0.0:      # beds, each a little farther out at its foot than the next one's head
		var h := p.y + 0.5 * a + 0.12 * p.x - 0.07 * p.z
		var q := fposmod(h / st, 1.0)
		v = v * 0.80 + 0.20 * (1.0 - q) * (0.4 + 0.6 * fposmod(floorf(h / st) * 0.618, 1.0))
	if o.has("calm"):
		v *= float((o["calm"] as Callable).call(p))
	v *= amp
	var ledges: Array = o.get("ledges", [])
	var shelf: float = o.get("shelf", 0.30)
	var on: float = 1.0 if not o.has("shelved") else float((o["shelved"] as Callable).call(p))
	for y: float in ledges:
		var d := y - p.y
		if d >= 0.0 and d < 0.75:
			v += shelf * on * (1.0 - smoothstep(0.10, 0.75, d))
	return v


## round the corners of a line on the ground
static func rounded(path: PackedVector2Array, r: float, n := 6) -> PackedVector2Array:
	var out_ := PackedVector2Array()
	for j in path.size():
		if j == 0 or j == path.size() - 1:
			out_.append(path[j])
			continue
		var a := path[j - 1]
		var b := path[j]
		var c := path[j + 1]
		var q := minf(r, minf(a.distance_to(b), b.distance_to(c)) * 0.49)
		var p0 := b + (a - b).normalized() * q
		var p1 := b + (c - b).normalized() * q
		for i in n + 1:
			var t := float(i) / n
			out_.append(p0.lerp(b, t).lerp(b.lerp(p1, t), t))
	return out_


static func _even(path: PackedVector2Array, step: float) -> PackedVector2Array:
	var L := 0.0
	for j in path.size() - 1:
		L += path[j].distance_to(path[j + 1])
	var n := maxi(1, int(ceilf(L / step)))
	var res := PackedVector2Array([path[0]])
	var j := 0
	var done := 0.0
	for i in range(1, n):
		var want := L * i / n
		while done + path[j].distance_to(path[j + 1]) < want:
			done += path[j].distance_to(path[j + 1])
			j += 1
		var s := path[j].distance_to(path[j + 1])
		res.append(path[j].lerp(path[j + 1], (want - done) / s))
	res.append(path[path.size() - 1])
	return res


## o (besides out's own): at (Vector2: the side it is seen from), step (metres between its points), lean (how far each metre of height comes toward one; below
## nothing: away), holes [[middle Vector3, half sizes Vector3], ..] (nothing is drawn there), body (a collider, on unless false), high (how far up the collider goes),
## foot (how much farther out it stands at its foot, a scree of it, over the first 1.5 m), lid (its top is closed back to the path, .25 m or as many as it says:
## for a face that stands under the edge of a floor and out from it, or whoever stands at the edge looks down behind it), head (Callable(Vector2 of the path) -> y:
## its top is not the same height everywhere), outside (the path is closed, a rock that stands by itself, seen from all round), brow (Callable(Vector3 of its head)
## -> Array of Vector3, always as many: over its head it goes on to these, back to the land it is cut into and down under that land's edge)
static func wall(k: Kit, key: String, path: PackedVector2Array, y0: float, y1: float, o := {}) -> Array:
	var step: float = o.get("step", 0.5)
	var line := _even(path, step)
	var m := line.size()
	var at: Vector2 = o.get("at", Vector2.ZERO)
	var ys := PackedFloat32Array()
	var nr := maxi(1, int(ceilf((y1 - y0) / step)))
	for r in nr + 1:
		ys.append(lerpf(y0, y1, float(r) / nr))
	for y: float in o.get("ledges", []):
		for d: float in [-0.012, 0.012]:
			if y + d > y0 and y + d < y1:
				ys.append(y + d)
	ys.sort()
	var mid := Vector2.ZERO
	for p: Vector2 in line:
		mid += p / m
	var ns := PackedVector2Array()
	for c in m:
		var u := (line[mini(c + 1, m - 1)] - line[maxi(c - 1, 0)]).normalized()
		var n := Vector2(-u.y, u.x)
		if n.dot(line[c] - mid if bool(o.get("outside", false)) else at - line[c]) < 0.0:
			n = -n
		ns.append(n)
	var head: Variant = o.get("head")
	var rows: Array = []
	for r in ys.size():
		var row := PackedVector3Array()
		for c in m:
			var y := ys[r]
			if head != null:
				y = y0 + (y - y0) * (float((head as Callable).call(line[c])) - y0) / (y1 - y0)
			var p := Vector3(line[c].x, y, line[c].y)
			var d := out(p, o) + float(o.get("lean", 0.0)) * (y - y0) + float(o.get("foot", 0.0)) * pow(1.0 - clampf((y - y0) / 1.5, 0.0, 1.0), 2.0)
			row.append(p + Vector3(ns[c].x, 0, ns[c].y) * d)
		rows.append(row)
	var over: Array = _brow(rows[rows.size() - 1], o) if o.has("brow") else []
	_grid(k, key, rows + over, Vector3(ns[m >> 1].x, 0, ns[m >> 1].y), rows[ys.size() >> 1][m >> 1], o.get("holes", []))
	var lid: Variant = o.get("lid", false)
	if lid is float or bool(lid):
		var w: float = lid if lid is float else 0.25
		var back := PackedVector3Array()
		var edge: PackedVector3Array = rows[rows.size() - 1]
		for c in m:
			back.append(Vector3(line[c].x - ns[c].x * w, edge[c].y, line[c].y - ns[c].y * w))
		_grid(k, key, [back, edge], Vector3.UP, Vector3.ZERO, [])
	if bool(o.get("body", true)):
		var top: float = o.get("high", 3.2)
		var c := 0
		while c < m - 1:
			var e := mini(c + 3, m - 1)
			var pts := PackedVector3Array()
			var skip := false
			for q in range(c, e + 1):
				var far := 0.0
				var y_lo := 1e9
				for r in ys.size():
					if ys[r] <= y0 + top:
						var p: Vector3 = rows[r][q]
						far = maxf(far, (Vector2(p.x, p.z) - line[q]).dot(ns[q]))
						y_lo = minf(y_lo, p.y)
						for h: Array in o.get("holes", []):
							var dd := (p - (h[0] as Vector3)).abs()
							var hs: Vector3 = h[1]
							if dd.x < hs.x and dd.z < hs.z + 2.0 and dd.y < hs.y:
								skip = true
				var f := line[q] + ns[q] * maxf(0.0, far - 0.06)
				var b := line[q] - ns[q] * 0.8
				for y: float in [y0, minf(y1, y0 + top)]:
					pts.append(Vector3(f.x, y, f.y))
					pts.append(Vector3(b.x, y, b.y))
			if not skip:
				k.sol_hull(pts)
			c = e
	return rows


## over the head of a wall, back to the land: two rows of rock that rise to it, and then the places `brow` names
static func _brow(head: PackedVector3Array, o: Dictionary) -> Array:
	var lines: Array = []
	for p: Vector3 in head:
		var to: Array = (o["brow"] as Callable).call(p)
		var line: Array = []
		for t: float in [0.30, 0.65]:
			var q := p.lerp(to[0], t)
			line.append(q + Vector3(0, 0.35 * sin(PI * t) + 0.5 * (out(q, o) / maxf(0.1, o.get("amp", 0.9)) - 0.4), 0))
		line.append_array(to)
		lines.append(line)
	var rows: Array = []
	for r in (lines[0] as Array).size():
		var row := PackedVector3Array()
		for line: Array in lines:
			row.append(line[r])
		rows.append(row)
	return rows


## A BODY FOR ROCK THAT IS DRAWN ALREADY (rows as wall() gives them back), where one walks beside it at different heights: for every two or three of its columns a hull
## as far out as the rock comes between the heights `band` gives for that place (Callable(Vector3) -> Vector2; Vector2.ZERO: none), and two metres back. toward: the side
## one is on
static func lining(k: Kit, rows: Array, toward: Vector2, band: Callable) -> void:
	var m := (rows[0] as PackedVector3Array).size()
	var c := 0
	while c < m - 1:
		var e := mini(c + 2, m - 1)
		var y: Vector2 = band.call((rows[0] as PackedVector3Array)[(c + e) >> 1])
		var pts := PackedVector3Array()
		for q in range(c, e + 1):
			var far := -1e9
			var at := Vector2.ZERO
			for row: PackedVector3Array in rows:
				var p := row[q]
				if p.y > y.x - 0.35 and p.y < y.y + 0.35 and Vector2(p.x, p.z).dot(toward) > far:
					far = Vector2(p.x, p.z).dot(toward)
					at = Vector2(p.x, p.z)
			if far > -1e8 and y != Vector2.ZERO:
				for b: Vector2 in [at - toward * 0.05, at - toward * 2.0]:
					pts.append(Vector3(b.x, y.x, b.y))
					pts.append(Vector3(b.x, y.y, b.y))
		if pts.size() >= 8:
			k.sol_hull(pts)
		c = e


## a roof: over a rectangle, y at its highest; it hangs down by its own roughness and comes down round its edges over the last `brim` metres by `drop`
static func vault(k: Kit, key: String, x0: float, z0: float, x1: float, z1: float, y: float, o := {}) -> void:
	var step: float = o.get("step", 0.55)
	var nx := maxi(2, int(ceilf((x1 - x0) / step)))
	var nz := maxi(2, int(ceilf((z1 - z0) / step)))
	var brim: float = o.get("brim", 3.5)
	var drop: float = o.get("drop", 4.0)
	var rows: Array = []
	for r in nz + 1:
		var row := PackedVector3Array()
		for c in nx + 1:
			var p := Vector3(lerpf(x0, x1, float(c) / nx), y, lerpf(z0, z1, float(r) / nz))
			var e := minf(minf(p.x - x0, x1 - p.x), minf(p.z - z0, z1 - p.z))
			if o.has("open") and str(o["open"]).contains("s"):
				e = minf(minf(p.x - x0, x1 - p.x), p.z - z0)
			var q := 1.0 - clampf(e / brim, 0.0, 1.0)
			row.append(p - Vector3(0, drop * (1.0 - sqrt(maxf(0.0, 1.0 - q * q))) + out(p, o), 0))
		rows.append(row)
	_grid(k, key, rows, Vector3.DOWN, rows[nz >> 1][nx >> 1], o.get("holes", []))


static func _grid(k: Kit, key: String, rows: Array, toward: Vector3, _p: Vector3, holes: Array) -> void:
	var nr := rows.size()
	var m := (rows[0] as PackedVector3Array).size()
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	var mid_r := nr >> 1
	var mid_c := m >> 1
	var tst := (rows[mid_r][mini(mid_c + 1, m - 1)] - rows[mid_r][maxi(mid_c - 1, 0)] as Vector3).cross(rows[mini(mid_r + 1, nr - 1)][mid_c] - rows[maxi(mid_r - 1, 0)][mid_c])
	var sg := 1.0 if tst.dot(toward) > 0.0 else -1.0
	for r in nr:
		var row: PackedVector3Array = rows[r]
		var up: PackedVector3Array = rows[mini(r + 1, nr - 1)]
		var dn: PackedVector3Array = rows[maxi(r - 1, 0)]
		for c in m:
			var du := row[mini(c + 1, m - 1)] - row[maxi(c - 1, 0)]
			var dv := up[c] - dn[c]
			var n := (k.xf.basis * du.cross(dv)).normalized() * sg
			var T := (k.xf.basis * du).normalized()
			b.v.append(k.xf * row[c])
			b.n.append(n)
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(Vector2(row[c].x + row[c].z, -row[c].y))
	var turned := sg * k.xf.basis.determinant() < 0.0
	for r in nr - 1:
		for c in m - 1:
			if not holes.is_empty():
				var q: Vector3 = (rows[r][c] + rows[r + 1][c + 1]) * 0.5
				var hit := false
				for h: Array in holes:
					if h[0] is int:      # (or by number: from row, from column, to row, to column)
						hit = hit or (r >= int(h[0]) and c >= int(h[1]) and r < int(h[2]) and c < int(h[3]))
						continue
					var d := (q - (h[0] as Vector3)).abs()
					var hs: Vector3 = h[1]
					if d.x < hs.x and d.y < hs.y and d.z < hs.z:
						hit = true
				if hit:
					continue
			var i0 := base + r * m + c
			if turned:
				b.i.append_array(PackedInt32Array([i0, i0 + 1, i0 + m, i0 + 1, i0 + m + 1, i0 + m]))
			else:
				b.i.append_array(PackedInt32Array([i0, i0 + m, i0 + 1, i0 + 1, i0 + m, i0 + m + 1]))


## A PIECE OF SUCH A SHEET LAID AGAIN, `fine` times as close, and moved: what was left out of `rows` by [r0, c0, r1, c1]; shift(p) -> where p goes (it must leave the edge
## where it is). It meets the rest without a crack, and without a line: along its edge it has the other's normals
static func inset(k: Kit, key: String, rows: Array, at: Array, fine: int, toward: Vector3, shift: Callable) -> void:
	var r0 := int(at[0])
	var c0 := int(at[1])
	var nr := (int(at[2]) - r0) * fine + 1
	var nc := (int(at[3]) - c0) * fine + 1
	var lie := func(a: Callable, i: int, j: int) -> Vector3:
		var r := mini(i / fine, int(at[2]) - r0 - 1)
		var c := mini(j / fine, int(at[3]) - c0 - 1)
		var u := float(i - r * fine) / fine
		var w := float(j - c * fine) / fine
		return (a.call(r0 + r, c0 + c) as Vector3).lerp(a.call(r0 + r, c0 + c + 1), w).lerp((a.call(r0 + r + 1, c0 + c) as Vector3).lerp(a.call(r0 + r + 1, c0 + c + 1), w), u)
	var here := func(r: int, c: int) -> Vector3: return (rows[r] as PackedVector3Array)[c]
	var last := rows.size() - 1
	var side := (rows[0] as PackedVector3Array).size() - 1
	var nrm := func(r: int, c: int) -> Vector3:
		var row: PackedVector3Array = rows[r]
		return (row[mini(c + 1, side)] - row[maxi(c - 1, 0)]).cross((rows[mini(r + 1, last)] as PackedVector3Array)[c] - (rows[maxi(r - 1, 0)] as PackedVector3Array)[c]).normalized()
	var sg := 1.0 if (nrm.call((last + 1) >> 1, (side + 1) >> 1) as Vector3).dot(toward) > 0.0 else -1.0      # (one way round for the whole sheet, as in _grid: asked corner by corner, those of a face that stands square to `toward` turned round for a hair, and each was a black square in the lamplight)
	var p := PackedVector3Array()
	p.resize(nr * nc)
	for i in nr:
		for j in nc:
			p[i * nc + j] = shift.call(lie.call(here, i, j))
	var b: Variant = k.buf(key)
	var base: int = b.v.size()
	for i in nr:
		for j in nc:
			var du := p[i * nc + mini(j + 1, nc - 1)] - p[i * nc + maxi(j - 1, 0)]
			var dv := p[mini(i + 1, nr - 1) * nc + j] - p[maxi(i - 1, 0) * nc + j]
			var n := du.cross(dv).normalized() * sg
			if i == 0 or j == 0 or i == nr - 1 or j == nc - 1:
				n = (lie.call(nrm, i, j) as Vector3).normalized() * sg
			var T := (k.xf.basis * du).normalized()
			var q := p[i * nc + j]
			b.v.append(k.xf * q)
			b.n.append((k.xf.basis * n).normalized())
			b.t.append_array(PackedFloat32Array([T.x, T.y, T.z, 1.0]))
			b.u.append(Vector2(q.x + q.z, -q.y))
	var turned := sg * k.xf.basis.determinant() < 0.0
	for i in nr - 1:
		for j in nc - 1:
			var i0 := base + i * nc + j
			if turned:
				b.i.append_array(PackedInt32Array([i0, i0 + 1, i0 + nc, i0 + 1, i0 + nc + 1, i0 + nc]))
			else:
				b.i.append_array(PackedInt32Array([i0, i0 + nc, i0 + 1, i0 + 1, i0 + nc, i0 + nc + 1]))


## a stone, about r across, lying (part). One that comes up to a man's hip has a body: the hull of the twenty points of it that stand out farthest
static func boulder(k: Kit, r: float, seed := 1, key := "n.rockd", flat := 0.84) -> String:
	var nm := "boulder_%d_%d_%d_%s" % [roundi(r * 100.0), seed, roundi(flat * 100.0), key]
	if not k.has_part(nm):
		var p := k.part(nm, 0.0)
		var f := field(seed + 50, r * 1.6)
		var rows: Array = []
		var n := 20 if r > 0.5 else 10
		# (a block that broke off along its joints, and then lay in the weather: a dozen planes through a ball, their edges gone round)
		var g := RandomNumberGenerator.new()
		g.seed = 7919 * seed + 13
		var cuts: Array = []
		for i in 11:
			var y := 1.0 - 2.0 * (i + 0.5) / 11.0
			var b := 2.39996 * i + g.randf_range(-0.6, 0.6)
			cuts.append([Vector3(sqrt(1.0 - y * y) * cos(b), y, sqrt(1.0 - y * y) * sin(b)), g.randf_range(0.56, 1.0)])
		for i in n + 1:
			var a := PI * i / n
			var row := PackedVector3Array()
			for j in n * 2 + 1:
				var b := TAU * (j % (n * 2)) / (n * 2)
				var d := Vector3(sin(a) * cos(b), -cos(a), sin(a) * sin(b))
				var sum := 0.0
				for c: Array in cuts:
					sum += pow(maxf(d.dot(c[0]), 0.0) / float(c[1]), 22.0)
				var q := d * r * (pow(sum, -1.0 / 22.0) * 1.01 + 0.10 * f.get_noise_3dv(d * r + Vector3(seed * 3.1, 0, 0)))
				q.y = maxf(q.y * flat, -r * flat * 0.55)
				row.append(q + Vector3(0, r * flat * 0.50, 0))
			rows.append(row)
		p.sheet(key, rows, true, -1.0)
		if r > 0.5:
			var body := PackedVector3Array()
			for i in 20:
				var y := 1.0 - 2.0 * (i + 0.5) / 20.0
				var d := Vector3(sqrt(1.0 - y * y) * cos(2.39996 * i), y, sqrt(1.0 - y * y) * sin(2.39996 * i))
				var best := Vector3.ZERO
				var far := -1e9
				for row: PackedVector3Array in rows:
					for q: Vector3 in row:
						if q.dot(d) > far:
							far = q.dot(d)
							best = q
				if not body.has(best):
					body.append(best)
			p.sol_hull(body)
	return nm


static func sample(k: Kit) -> void:
	wall(k, "n.rockd", rounded(PackedVector2Array([Vector2(-6, 4), Vector2(-6, -5), Vector2(6, -5), Vector2(6, 4)]), 3.0), 0.0, 8.0, {"at": Vector2(0, 2), "ledges": [1.0, 1.9, 2.8], "amp": 1.4, "foot": 0.5})
	vault(k, "n.rockd", -6.6, -5.6, 6.6, 4.0, 9.6, {"amp": 1.6, "open": "s"})
	for j in 4:
		k.put(boulder(k, 0.35 + 0.2 * j, j), k.at(Vector3(-3 + 2.0 * j, 0, 0.5)))


# ------------------------------------------------------------------ iron out of doors
## an iron face (`nm`: a part with one in it, bn_masks.gd) that has hung in the rain: brown in its hollows and grey where the wind files it, as the faces of the eight are. Black
## iron on a black wall was a hole with a lamp in it. Gives the part's name back
static func weathered(k: Kit, m: RefCounted, nm: String) -> String:
	var bufs: Dictionary = (k.parts[nm] as Kit).bufs
	var masks: Script = load("res://black_ninth/bn_masks.gd")
	for key: String in bufs.keys():
		if not key.begins_with("mi."):
			continue
		var who := key.substr(3)
		var to := "wx." + who
		if (m.get("added") as Dictionary).has(to):
			(load("res://black_ninth/bn_mats.gd") as Script).call("again", m, to)
		else:
			var s := ShaderMaterial.new()
			s.shader = load("res://black_ninth/shaders/bn_visage.gdshader")
			s.set_shader_parameter("alb", m.call("tex", "metal.iron.pitted", "albedo"))
			s.set_shader_parameter("nrm", masks.call("tex", who + "_n"))
			s.set_shader_parameter("orm", masks.call("tex", who + "_o"))
			m.call("add", to, {"mat": s, "gi": Color(0.22, 0.17, 0.14)})
		bufs[to] = bufs[key]
		bufs.erase(key)
	return nm
