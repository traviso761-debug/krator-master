extends RefCounted
## Mycelia's ground: the Rift maze station's height grid (`mycelia/data/ground.json`, 111 x 111 at 4 m) resampled to
## 2 m by Catmull-Rom so the slot-canyon walls are smooth, drawn as one mesh, and sampled on its own triangles
## (`height_at` reads the drawn surface, never the source grid: plants and cameras stand on what is drawn).
##
##   var g := MyGround.new()   g.load_grid()   var mesh := g.build_mesh()   g.height_at(x, z)   g.normal_at(x, z)
##   g.kind_at(x, z) -> "top", "floor", "mid", "wall"       g.rim_at(x, z) -> {rim, dir, edge}

const STEP := 2.0
## The Rift's maze is a 4 m grid of straight slots. Mycelia draws the middle of it stretched SPREAD times over the
## same 440 m (wider canyons, wider mesas between them) and bends it by a smooth domain warp (WARP source cells over
## WARP_L metres, kept below folding: the warp's slope stays under one) so the slots meander instead of turning square.
const SPREAD := 1.6
const WARP := 2.2
const WARP_L := 90.0
const KRand := preload("res://tests/rand/krand.gd")

var x0 := 0.0
var z0 := 0.0
var nx := 0
var nz := 0
var pool_y := -1.0e9
var h := PackedFloat32Array()   # the drawn grid at STEP
var lo := 0.0
var hi := 0.0


func load_grid(path := "res://mycelia/data/ground.json") -> bool:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary:
		push_error("mycelia: no ground at %s" % path)
		return false
	var snx := int(d["nx"])
	var snz := int(d["nz"])
	var src: Array = _soften_tops(d["heights"] as Array, snx, snz)
	var sstep := float(d["step"])
	pool_y = float(d.get("pool_y", -1.0e9))
	var f := int(round(sstep / STEP))
	x0 = float(d["x0"])
	z0 = float(d["z0"])
	nx = (snx - 1) * f + 1
	nz = (snz - 1) * f + 1
	h.resize(nx * nz)
	lo = INF
	hi = -INF
	var cx := float(snx - 1) * 0.5
	var cz := float(snz - 1) * 0.5
	for j in nz:
		for i in nx:
			var wx0 := x0 + float(i) * STEP
			var wz0 := z0 + float(j) * STEP
			var sx := cx + (float(i) / float(f) - cx) / SPREAD + WARP * 2.0 * KRand.gfbm(wx0 / WARP_L, wz0 / WARP_L, 2, 0x5E1A)
			var sz := cz + (float(j) / float(f) - cz) / SPREAD + WARP * 2.0 * KRand.gfbm(wx0 / WARP_L + 31.7, wz0 / WARP_L - 12.9, 2, 0x5E1B)
			var v := _cr2(src, snx, snz, sx, sz)
			# a little relief on the mesa tops (lumps of mycelium mat 1 to 3 m across, up to 25 cm): never on the walls
			var top := smoothstep(-7.0, -3.0, v)
			if top > 0.0:
				var wx := x0 + float(i) * STEP
				var wz := z0 + float(j) * STEP
				v += top * 0.25 * KRand.gfbm(wx / 6.0, wz / 6.0, 2, 0x4D47)
			h[j * nx + i] = v
			lo = minf(lo, v)
			hi = maxf(hi, v)
	return true


## The Rift maze's mesa tops carry single-cell spikes (up to 2.7 m on a 0.4 m top), which Catmull-Rom draws as sharp
## pyramids. A cell whose eight neighbours are all mesa top (above -6 m) is averaged with them, twice; the walls and
## canyon edges are left as they are.
static func _soften_tops(src: Array, snx: int, snz: int) -> Array:
	var a := src.duplicate()
	for pass_i in 2:
		var b := a.duplicate()
		for jz in range(1, snz - 1):
			for ix in range(1, snx - 1):
				var s := 0.0
				var all_top := true
				for dz in range(-1, 2):
					for dx in range(-1, 2):
						var v: float = a[(jz + dz) * snx + ix + dx]
						if v < -6.0:
							all_top = false
						s += v
				if all_top:
					b[jz * snx + ix] = s / 9.0
		a = b
	# Lone summits: a cell standing above all eight neighbours resamples into a pointed cone (the maze grid's
	# single-cell peaks). Lower each to its highest neighbour so every summit is a level crown of two cells or more.
	for pass_i in 2:
		var b := a.duplicate()
		for jz in range(1, snz - 1):
			for ix in range(1, snx - 1):
				var v: float = a[jz * snx + ix]
				if v < -20.0:
					continue
				var hi := -INF
				for dz in range(-1, 2):
					for dx in range(-1, 2):
						if dx != 0 or dz != 0:
							hi = maxf(hi, a[(jz + dz) * snx + ix + dx])
				if v > hi:
					b[jz * snx + ix] = hi
		a = b
	return a


static func _cr(p0: float, p1: float, p2: float, p3: float, t: float) -> float:
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t)


static func _cr2(src: Array, snx: int, snz: int, fx: float, fz: float) -> float:
	var ix := clampi(int(floor(fx)), 0, snx - 1)
	var iz := clampi(int(floor(fz)), 0, snz - 1)
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var rows: Array[float] = []
	for dj in range(-1, 3):
		var jj := clampi(iz + dj, 0, snz - 1)
		var p: Array[float] = []
		for di in range(-1, 3):
			p.append(float(src[jj * snx + clampi(ix + di, 0, snx - 1)]))
		rows.append(_cr(p[0], p[1], p[2], p[3], tx))
	return _cr(rows[0], rows[1], rows[2], rows[3], tz)


func size() -> Vector2:
	return Vector2(float(nx - 1) * STEP, float(nz - 1) * STEP)


func inside(x: float, z: float, margin := 0.0) -> bool:
	return x >= x0 + margin and z >= z0 + margin and x <= x0 + size().x - margin and z <= z0 + size().y - margin


func _at(i: int, j: int) -> float:
	return h[clampi(j, 0, nz - 1) * nx + clampi(i, 0, nx - 1)]


## The height of the drawn surface: each grid square is two triangles split along the same diagonal as the mesh.
func height_at(x: float, z: float) -> float:
	var fx := clampf((x - x0) / STEP, 0.0, float(nx - 1) - 1e-4)
	var fz := clampf((z - z0) / STEP, 0.0, float(nz - 1) - 1e-4)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - float(i)
	var tz := fz - float(j)
	var a := _at(i, j)
	var b := _at(i + 1, j)
	var c := _at(i, j + 1)
	var d := _at(i + 1, j + 1)
	if tx + tz <= 1.0:
		return a + (b - a) * tx + (c - a) * tz
	return d + (c - d) * (1.0 - tx) + (b - d) * (1.0 - tz)


func normal_at(x: float, z: float) -> Vector3:
	var e := STEP * 0.5
	var dx := height_at(x + e, z) - height_at(x - e, z)
	var dz := height_at(x, z + e) - height_at(x, z - e)
	return Vector3(-dx, 2.0 * e, -dz).normalized()


## "wall" where the ground is steeper than 50 degrees, else "top" above -8 m, "floor" below -20 m, "mid" between.
func kind_at(x: float, z: float) -> String:
	var n := normal_at(x, z)
	if n.y < 0.64:
		return "wall"
	var y := height_at(x, z)
	if y > -8.0:
		return "top"
	if y < -20.0:
		return "floor"
	return "mid"


## A rim: a top point with a drop of 8 m or more within 6 m. dir is the way down; edge the last point before it.
func rim_at(x: float, z: float) -> Dictionary:
	var y := height_at(x, z)
	if y < -8.0 or normal_at(x, z).y < 0.8:
		return {"rim": false}
	var best := 0.0
	var dir := Vector3.ZERO
	for k in 8:
		var a := TAU * float(k) / 8.0
		var d := Vector3(cos(a), 0.0, sin(a))
		var drop := y - height_at(x + d.x * 6.0, z + d.z * 6.0)
		if drop > best:
			best = drop
			dir = d
	if best < 8.0:
		return {"rim": false}
	# walk out to the edge: the last point no more than 1 m below the start
	var edge := Vector3(x, y, z)
	for s in 12:
		var p := Vector3(x, 0.0, z) + dir * (0.5 * float(s + 1))
		var py := height_at(p.x, p.z)
		if py < y - 1.0:
			break
		edge = Vector3(p.x, py, p.z)
	return {"rim": true, "dir": dir, "edge": edge, "drop": best}


## The ground mesh with vertex colours: strata bands on the walls (by height), the mycelium's pale on the flats and a
## darker damp colour toward the canyon floors. The shader (my_ground.gdshader) multiplies its images by these.
func build_mesh() -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	V.resize(nx * nz)
	N.resize(nx * nz)
	C.resize(nx * nz)
	UV.resize(nx * nz)
	var band := [Color("#c9a77c").srgb_to_linear(), Color("#a7825c").srgb_to_linear(),
			Color("#d8c3a0").srgb_to_linear(), Color("#8c6f55").srgb_to_linear(), Color("#bfa58a").srgb_to_linear()]
	for j in nz:
		for i in nx:
			var x := x0 + float(i) * STEP
			var z := z0 + float(j) * STEP
			var y := _at(i, j)
			var dx := _at(i + 1, j) - _at(i - 1, j)
			var dz := _at(i, j + 1) - _at(i, j - 1)
			var n := Vector3(-dx, 2.0 * STEP, -dz).normalized()
			var k := j * nx + i
			V[k] = Vector3(x, y, z)
			N[k] = n
			UV[k] = Vector2(x, z) * 0.25
			var b := int(floor((y + 40.0) / 2.6 + 0.6 * sin(x * 0.05) + 0.4 * sin(z * 0.07))) % band.size()
			var wall: Color = band[b]
			var depth := clampf((-y - 6.0) / 26.0, 0.0, 1.0)
			var flat := Color("#ece6da").srgb_to_linear().lerp(Color("#8e8a80").srgb_to_linear(), depth * 0.7)
			C[k] = wall.lerp(flat, smoothstep(0.6, 0.85, n.y))
	for j in (nz - 1):
		for i in (nx - 1):
			var a := j * nx + i
			var b := a + 1
			var c := a + nx
			var d := c + 1
			# the same diagonal as height_at (b-c), clockwise seen from above
			I.append(a); I.append(b); I.append(c)
			I.append(d); I.append(c); I.append(b)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## The still water in the deepest slots: a quad over every grid square that dips below the pool level.
func build_pool_mesh() -> ArrayMesh:
	if pool_y < -1.0e8:
		return null
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	for j in (nz - 1):
		for i in (nx - 1):
			if minf(minf(_at(i, j), _at(i + 1, j)), minf(_at(i, j + 1), _at(i + 1, j + 1))) >= pool_y:
				continue
			var x := x0 + float(i) * STEP
			var z := z0 + float(j) * STEP
			var k := V.size()
			V.append(Vector3(x, pool_y, z))
			V.append(Vector3(x + STEP, pool_y, z))
			V.append(Vector3(x, pool_y, z + STEP))
			V.append(Vector3(x + STEP, pool_y, z + STEP))
			I.append(k); I.append(k + 1); I.append(k + 2)
			I.append(k + 3); I.append(k + 2); I.append(k + 1)
	if V.is_empty():
		return null
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	var Nn := PackedVector3Array()
	Nn.resize(V.size())
	Nn.fill(Vector3.UP)
	arr[Mesh.ARRAY_NORMAL] = Nn
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh
