extends RefCounted
## THE GROUND the citadel stands on (2026-12-24): the town's own heights (godot/data/erehwon-city/town-ground.bin, a cell every four metres) in the citadel's frame,
## and what turns them into something to look at. Only the standalone scene draws them (cd_z_land.gd); in the open world the region's ground is there already.
const DATA := "res://data/erehwon-city/town-ground.bin"
const N := 801
const STEP := 4.0
const X0 := -1600.0
const Z0 := -2004.0            # (the town's z is the citadel's and 404 more)
const LAKE := -170.0

static var _b := PackedByteArray()


static func _at(i: int, j: int) -> float:
	return _b.decode_s16((clampi(j, 0, N - 1) * N + clampi(i, 0, N - 1)) * 2) * 0.1 + LAKE


## the drawn height outside the walls, straight between the cells' corners
static func town(x: float, z: float) -> float:
	if _b.is_empty():
		_b = FileAccess.get_file_as_bytes(DATA)
		if _b.size() < N * N * 2:
			push_error("cd_ground: %s is not there" % DATA)
			_b.resize(N * N * 2)
	var u := clampf((x - X0) / STEP, 0.0, N - 1.001)
	var v := clampf((z - Z0) / STEP, 0.0, N - 1.001)
	var i := int(u)
	var j := int(v)
	return lerpf(lerpf(_at(i, j), _at(i + 1, j), u - i), lerpf(_at(i, j + 1), _at(i + 1, j + 1), u - i), v - j)


# ------------------------------------------------------------------ farther off
const FAR_CELL := 260.0          # what two kilometres of the scale model are here: the open world, too, is drawn smaller than it is
static var _f: Array = []
static var _fn := 0
static var _nz: FastNoiseLite = null


## the mountains over the lake: the scale model's own heights about Erehwon (data/far.json) with ridges upon them; the town's ground where it is known
static func far(x: float, z: float) -> float:
	if _f.is_empty():
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/far.json"))
		_f = d["h"]
		_fn = int(d["n"])
		_nz = FastNoiseLite.new()
		_nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_nz.fractal_type = FastNoiseLite.FRACTAL_RIDGED
		_nz.fractal_octaves = 5
		_nz.frequency = 1.0 / 1400.0
		_nz.seed = 7
	var u := clampf(x / FAR_CELL + (_fn - 1) * 0.5, 1.0, _fn - 2.001)
	var v := clampf((z + 404.0) / FAR_CELL + (_fn - 1) * 0.5, 1.0, _fn - 2.001)
	var i := int(u)
	var j := int(v)
	var fu := u - i
	var fv := v - j
	var h := 0.0
	for b in 4:      # (a cubic spline over sixteen of them)
		var row := 0.0
		for a in 4:
			row += _bs(a, fu) * float(_f[(j + b - 1) * _fn + i + a - 1])
		h += _bs(b, fv) * row
	h *= lerpf(0.30, 0.60, smoothstep(-500.0, 1500.0, z))
	h += clampf(h, 0.0, 420.0) * 0.55 * _nz.get_noise_2d(x, z)
	h = (h if h > 0.0 else h * 0.4 - 4.0) + LAKE
	var t := smoothstep(1340.0, 1590.0, maxf(absf(x), absf(z + 404.0)))
	return h if t >= 1.0 else lerpf(town(x, z), h, t)


static func _bs(k: int, t: float) -> float:
	match k:
		0: return (1.0 - t) * (1.0 - t) * (1.0 - t) / 6.0
		1: return (3.0 * t * t * t - 6.0 * t * t + 4.0) / 6.0
		2: return (-3.0 * t * t * t + 3.0 * t * t + 3.0 * t + 1.0) / 6.0
	return t * t * t / 6.0


# ------------------------------------------------------------------ inside the walls
## [x0, z0, x1, z1, its ground]: what stands or grows there (what is built, not the box round it: under each of these the ground is sunk, and a corner of the box in which
## nothing stands is a pit. tools/hidden.py looks for those). Between them the ground runs from one to the next
const INNER := [[-70, 5, 70, 96, -1.5], [-155, 6, -69.4, 104.6, -1.2], [-155, 110.4, -64, 163, -0.4], [-155, 169, -64, 234, 0.8], [-202, 26, -160, 103, 0.9], [-202, 122.6, -157, 166, 0.4], [-186.4, 111, -157, 126, 0.4], [-204.7, 195, -161.3, 224, 1.2], [-199.9, 176, -160, 199, 1.2],
	[69.6, 60.4, 138, 72, -1.2], [74, 20, 92, 58, -1.1], [74, 34, 104, 46.2, -1.1], [74, 47.4, 116, 58, -1.1], [89, 73, 206, 97, -0.9], [102, 104, 132, 140, -0.3], [99, 143, 162, 149, 0.0], [133.6, 98, 143, 142, -0.3], [144, 98, 188.8, 128.2, 0.0], [187.9, 111.8, 202.8, 128.2, 0.0],
	[100, 160, 127, 230, 1.0], [100, 173.6, 137, 230, 1.0], [100, 152, 144, 158.4, 0.4], [144, 146, 203, 246, 0.4], [177, 128.9, 203, 146, 0.4], [145, 130, 177.5, 141.8, 0.4], [89, 100, 98, 104, -0.8], [89, 109.5, 98, 111.5, 0.2], [89, 119, 98, 232, 1.0], [-62, 217, 62, 244, 4.4], [140, 15, 196, 71, -1.2]]


## the ground's height inside the walls, and how far inside one of those places the point lies (metres; less than 0: between them)
static func inner(x: float, z: float) -> Vector2:
	var sw := 0.0
	var sh := 0.0
	var deep := -1e9
	for q: Array in INNER:
		var dx := maxf(float(q[0]) - x, x - float(q[2]))
		var dz := maxf(float(q[1]) - z, z - float(q[3]))
		deep = maxf(deep, -maxf(dx, dz))
		var d := v2(maxf(dx, 0.0), maxf(dz, 0.0)).length()
		var w := 1.0 / (d * d + 0.02)
		w *= w
		sw += w
		sh += w * float(q[4])
	return v2(sh / sw, deep)


## [x0, z0, x1, z1, y]: a floor that lies deeper than what is beside it. The ground between the houses keeps under it: whichever of its corners (every two metres) are less than two
## metres from such a floor lie at y, or lower. (tools/hidden.py finds the floors it still lies on.)
const LOW := [[95, 20.6, 115, 44.5, -1.36], [-154, 105.5, -62.5, 140, -1.5], [117, 5, 139, 57.9, -1.28], [104.5, 98, 141.9, 99.9, -1.15], [136, 104, 141.9, 140, -0.5], [144, 144, 160, 148, -0.1], [-160, 197, -157, 199, 0.7], [-158.5, 90.5, -156, 93.5, -1.35]]


static func low(x: float, z: float) -> float:
	var y := INF
	for q: Array in LOW:
		if x > float(q[0]) - 2.0 and x < float(q[2]) + 2.0 and z > float(q[1]) - 2.0 and z < float(q[3]) + 2.0:
			y = minf(y, q[4])
	return y


## how high that ground lies, as it is drawn: straight between its corners (what is sunk under the places is not reckoned)
static func lies(x: float, z: float) -> float:
	var i := floorf(x * 0.5) * 2.0
	var j := floorf(z * 0.5) * 2.0
	var u := (x - i) * 0.5
	var v := (z - j) * 0.5
	var h := func(a: float, b: float) -> float: return minf(inner(a, b).x - 0.07, low(a, b))
	return lerpf(lerpf(h.call(i, j), h.call(i + 2.0, j), u), lerpf(h.call(i, j + 2.0), h.call(i + 2.0, j + 2.0), u), v)


## a sheet of `key` over that ground between two corners, its own corners where the ground's are (every two metres), g over it. In the axes of a place at `at`; k: a kit
static func sheet(k: RefCounted, at: Vector3, key: String, x0: float, z0: float, x1: float, z1: float, g: float) -> void:
	var xs: Array = [x0]
	var zs: Array = [z0]
	var c := ceilf((x0 + at.x) / 2.0 + 0.001) * 2.0 - at.x
	while c < x1 - 0.01:
		xs.append(c)
		c += 2.0
	xs.append(x1)
	c = ceilf((z0 + at.z) / 2.0 + 0.001) * 2.0 - at.z
	while c < z1 - 0.01:
		zs.append(c)
		c += 2.0
	zs.append(z1)
	var rows: Array = []
	for w: float in zs:
		var row := PackedVector3Array()
		for x: float in xs:
			row.append(Vector3(x, inner(x + at.x, w + at.z).x - at.y - 0.07 + g, w))
		rows.append(row)
	k.call("sheet", key, rows, false, -1.0)


## under what one may go down into, the ground is not drawn at all
static func dug(x: float, z: float) -> bool:
	if absf(x) < 62.0 and z > 6.0 and z < 243.0 or absf(x) < 68.0 and z > 14.0 and z < 96.0 or absf(x) < 26.0 and z < 14.0:      # (up to within the walls, no further: a slot beside a wall is a pit)
		return true
	if x > 62.0 and x < 97.9 and z > 98.0 and z < 242.0 or v2(x - 168.0, z - 43.0).length() < 29.5:
		return true
	if x > 97.0 and x < 99.0 and z > 143.0 and z < 149.0:      # (the arch where the soup comes into Smoke Lane: it lies a metre lower than the hill)
		return true
	if x > 189.0 and x < 193.0 and z > 127.0 and z < 136.0 or x > 188.1 and x < 201.9 and z > 112.1 and z < 127.9:      # (the furnace's room, and the ramp from the fuel court down to it)
		return true
	if x > -200.5 and x < -179.5 and z > 27.5 and z < 44.5 or x > 158.5 and x < 185.9 and z > 98.5 and z < 111.4:      # (still water shows its room upside down: the winter garden, the bath's two pools)
		return true
	var d := v2(x + 126.0, z - 70.0)
	var a := (d.x + d.y) * 0.70711
	var b := (d.y - d.x) * 0.70711
	return absf(a) < 22.0 and absf(b) < 23.0 and (b < 22.5 or a > -19.0) or v2(a - 37.5, b).length() < 8.5 or absf(a) < 7.5 and b > 20.0 and b < 33.5      # (the house, its door house, the back stair with the lift)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## a mesh over a rectangle, a corner every `cell` metres; `f(x, z)` gives each its place, `c(x, z)` its colour; cells whose middle lies in one of `holes` are left out
static func patch(x0: float, z0: float, x1: float, z1: float, cell: float, holes: Array, f: Callable, c: Callable) -> ArrayMesh:
	var nx := roundi((x1 - x0) / cell) + 1
	var nz := roundi((z1 - z0) / cell) + 1
	var V := PackedVector3Array()
	var C := PackedColorArray()
	V.resize(nx * nz)
	C.resize(nx * nz)
	for j in nz:
		for i in nx:
			var x := x0 + i * cell
			var z := z0 + j * cell
			V[j * nx + i] = f.call(x, z)
			C[j * nx + i] = c.call(x, z)
	var M := PackedVector3Array()
	M.resize(nx * nz)
	for j in nz:
		for i in nx:
			var a := V[j * nx + maxi(0, i - 1)]
			var b := V[j * nx + mini(nx - 1, i + 1)]
			var p := V[maxi(0, j - 1) * nx + i]
			var q := V[mini(nz - 1, j + 1) * nx + i]
			# (where it breaks off on one side only, a place belongs to its level side: or the edge of a path is painted like the wall under it)
			var o := V[j * nx + i]
			var steep := 3.0 * cell
			if absf(a.y - o.y) > steep and absf(b.y - o.y) < cell:
				a = o
			elif absf(b.y - o.y) > steep and absf(a.y - o.y) < cell:
				b = o
			if absf(p.y - o.y) > steep and absf(q.y - o.y) < cell:
				p = o
			elif absf(q.y - o.y) > steep and absf(p.y - o.y) < cell:
				q = o
			M[j * nx + i] = (q - p).cross(b - a).normalized()
	var I := PackedInt32Array()
	for j in nz - 1:
		for i in nx - 1:
			var m := Vector2(x0 + (i + 0.5) * cell, z0 + (j + 0.5) * cell)
			var out := false
			for h: Rect2 in holes:
				if h.has_point(m):
					out = true
			if out:
				continue
			var a := j * nx + i
			if V[a].y < -900.0 or V[a + 1].y < -900.0 or V[a + nx].y < -900.0 or V[a + nx + 1].y < -900.0:      # (f says: nothing here)
				continue
			# (cut along the shorter way, or a cliff shows its teeth)
			if V[a].distance_squared_to(V[a + nx + 1]) < V[a + 1].distance_squared_to(V[a + nx]):
				I.append_array(PackedInt32Array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx]))
			else:
				I.append_array(PackedInt32Array([a, a + 1, a + nx, a + 1, a + nx + 1, a + nx]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = M
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	if I.size() > 0:
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh
