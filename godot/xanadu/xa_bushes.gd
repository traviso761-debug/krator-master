extends Node3D
## THE SWARD'S BUSHES, NEAR (the owner, 2026-12-08: "we better have some up-close bushes so they don't disappear when you get
## close"). esper/es_ground.gdshader paints the far sward's bushes (its 8 m cells, about one in five holding a dark rounded
## shrub) from 120 m out; inside 210 m this draws them as meshes, ONE FOR EACH PAINTED BUSH: the same cells, the same lattice hash
## (hsh() and vn(), bit for bit), the same offsets, radii and density field, so the painted bush becomes the real one as the eye
## comes near, where it was. Under the scene's anchor, in its frame (as the sward and the plants), rebuilt as the eye moves 24 m.
## Kept off what the sward keeps off: water, a town's core, slopes too steep for it; and clear of a trail by its own radius and
## the tread (the plants' test: xa_flora.gd _in_house).

const XaFlora := preload("res://xanadu/xa_flora.gd")

const CELL := 8.0                     # es_ground.gdshader's sward layer 1
const OFF := Vector2(3.7, 11.9)       # its lattice offset (vec2(3.7, 11.9) * lay, lay 1)
const NEAR := 210.0                   # drawn within this of the eye (the paint comes in at 120-220 m)
const MOVE := 24.0
const HEIGHT := 2.4                   # the painted shadow's bush height
const LIFT := 1.5                     # es_ground's bc is a ground albedo before its lighting lift; a leaf's own albedo, matched by eye on the RTX shots

var sampler: RefCounted = null        # xanadu/xa_sampler.gd: terrain_h, slope, water_h, kept_out (scene frame)
var cam: Camera3D = null
var _mms: Array[MultiMesh] = []         # one a shape (SHAPES): the cell's hash picks it
var _last := Vector2(INF, INF)
var count := 0
var placed: Array[Transform3D] = []   # the last build's transforms (a headless renderer keeps no MultiMesh data to read back)


## es_ground.gdshader hsh(): GLSL's 32-bit signed products, as GDScript's 64-bit ones masked
static func hsh(px: float, pz: float) -> float:
	var a := (int(px) * 73856093) & 0xFFFFFFFF
	var b := (int(pz) * 19349663) & 0xFFFFFFFF
	var h := a ^ b
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = h ^ (h >> 16)
	return float(h & 16777215) / 16777215.0


static func vn(px: float, pz: float) -> float:
	var ix := floorf(px)
	var iz := floorf(pz)
	var fx := px - ix
	var fz := pz - iz
	var ux := fx * fx * (3.0 - 2.0 * fx)
	var uz := fz * fz * (3.0 - 2.0 * fz)
	var a := hsh(ix, iz)
	var b := hsh(ix + 1.0, iz)
	var c := hsh(ix, iz + 1.0)
	var d := hsh(ix + 1.0, iz + 1.0)
	return lerpf(lerpf(a, b, ux), lerpf(c, d, ux), uz)


## the painted bush of a cell (cell indices in the shader's lattice), or an empty array: [x, z, radius m, colour mix, family]
static func bush_of(ci: float, cj: float) -> Array:
	var ox := hsh(ci + 5.0, cj + 74.0) * 0.7 + 0.15
	var oz := hsh(ci + 83.0, cj + 9.0) * 0.7 + 0.15
	var sq := (Vector2(ci + ox, cj + oz) - OFF) * CELL      # the bush's centre in the shader's sq (v_w + noise_off: the scene frame)
	var bden := 0.04 + 0.18 * smoothstep(0.45, 0.85, vn(sq.x * 0.006 + 7.0, sq.y * 0.006 + 3.0))
	if hsh(ci + 47.0, cj + 29.0) >= bden:
		return []
	var rad := (0.14 + 0.38 * pow(hsh(ci + 19.0, cj + 3.0), 1.6)) * CELL
	return [sq.x, sq.y, rad, hsh(ci + 9.0, cj + 9.0), hsh(ci + 13.0, cj + 57.0)]


## THE COLOUR (es_ground.gdshader's bc, the same function): three families of shrub, a deep olive (half of them), a blue-green
## and a yellow-green, k a bush's own shade within its family; linear albedo before the near meshes' LIFT
static func bush_colour(k: float, fam: float) -> Color:
	var a := Vector3(0.040, 0.072, 0.028)
	var b := Vector3(0.066, 0.084, 0.034)
	if fam > 0.8:
		a = Vector3(0.060, 0.080, 0.022)
		b = Vector3(0.090, 0.098, 0.030)
	elif fam > 0.5:
		a = Vector3(0.030, 0.066, 0.046)
		b = Vector3(0.046, 0.080, 0.058)
	var c := a.lerp(b, k) * 1.5
	return Color(c.x, c.y, c.z)


func _ready() -> void:
	for q in range(SHAPES.size()):
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = _bush_mesh(q)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "NearBushes%d" % q
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visibility_range_end = NEAR + 10.0
		mmi.visibility_range_end_margin = 20.0
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		add_child(mmi)
		_mms.append(mm)


## THE REBUILD ON A WORKER (2026-12-14): the bushes round the eye were placed here on the main thread as it moved 24 m,
## 100-300 ms a time (the sampler's keep-outs, slope, water and the plants' footprints for ~3,000 cells): a stall twice a
## second at the host's 1x fly. They are placed on a worker now and the MultiMeshes filled when it lands
var _task := -1
var _res: Array = []
var _mutex := Mutex.new()


func _exit_tree() -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1


## over this smoothed speed (m/s) no rebuild starts (as the sward's pause_speed: at 160 m/s one ran every 0.15 s, a worker
## busy all the flight and the main thread's scripts slowed with it); the painted bushes stand in until the eye slows
var pause_speed := 110.0
var _spd := 0.0
var _prev := Vector2.INF


func _process(dt: float) -> void:
	if sampler == null or cam == null or not is_inside_tree():
		return
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_mutex.lock()
		var r := _res
		_res = []
		_mutex.unlock()
		if not r.is_empty():
			_apply(r)
	var e := (get_parent() as Node3D).to_local(cam.global_position) if get_parent() is Node3D else cam.global_position
	var e2 := Vector2(e.x, e.z)
	if _prev != Vector2.INF and dt > 0.0:
		var d := e2.distance_to(_prev)
		_spd = 0.0 if d > 60.0 else lerpf(_spd, d / dt, clampf(dt * 6.0, 0.05, 1.0))
	_prev = e2
	if e2.distance_to(_last) < MOVE or _spd > pause_speed:
		return
	_last = e2
	_task = WorkerThreadPool.add_task(func() -> void:
		var r := _place(e2)
		_mutex.lock()
		_res = r
		_mutex.unlock()
	)


## true while a rebuild is in flight (a test waits for it)
func is_busy() -> bool:
	return _task >= 0


## the bushes round a scene-frame point, placed and drawn now (a test, a jump)
func rebuild(at: Vector2) -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
		_res = []
	_last = at
	_apply(_place(at))


## the bushes round a scene-frame point: [transforms, per shape [transforms, colours]]. Reads the sampler and the plants'
## footprints only (a worker)
func _place(at: Vector2) -> Array:
	var xs: Array[Transform3D] = []
	var per: Array = []
	for q in range(SHAPES.size()):
		per.append([[], []])
	var s0 := at / CELL + OFF
	var n := int(ceil(NEAR / CELL)) + 1
	var gmax: float = sampler.get("grass_slope_max") if sampler.get("grass_slope_max") != null else 0.42
	var fl: Variant = sampler.get("flora")
	var lie: Variant = sampler.get("lie")
	var ways: Variant = (sampler.get("ground") as Object).get("land_ways") if sampler.get("ground") != null else null
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var ci := floorf(s0.x) + i
			var cj := floorf(s0.y) + j
			var b := bush_of(ci, cj)
			if b.is_empty():
				continue
			var x: float = b[0]
			var z: float = b[1]
			if Vector2(x, z).distance_to(at) > NEAR:
				continue
			var r: float = b[2]
			var b_out := bool(sampler.call("kept_out_bush", x, z)) if sampler.has_method("kept_out_bush") else bool(sampler.call("kept_out", x, z))
			if b_out or float(sampler.call("slope", x, z)) > gmax:
				continue
			if fl != null and bool((fl as Object).call("_in_house", x, z, r + 1.5 - XaFlora.TRAIL_CLEAR)):
				continue
			if ways != null and absf(float(ways.call("near", x, z, r + 1.3))) < r + 1.3:
				continue
			var y: float = sampler.call("terrain_h", x, z)
			if float(sampler.call("water_h", x, z)) > y - 0.2:
				continue
			if lie != null:
				# where the ground is drawn by the biomes' rules it paints a bush as strongly as grass stands there and is green
				var q: PackedFloat32Array = lie.call("grass", x, z, y, 1.0 - float(sampler.call("slope", x, z)), float(sampler.call("shore_moisture", x, z)))
				if q[0] * q[4] < 0.12 + 0.60 * hsh(ci + 101.0, cj + 211.0):
					continue
			var shape := int(hsh(ci + 23.0, cj + 37.0) * SHAPES.size()) % SHAPES.size()
			var sh: Vector2 = SHAPES[shape]
			var yaw := hsh(ci + 61.0, cj + 17.0) * TAU
			var hgt := HEIGHT * sh.y * (0.8 + 0.4 * hsh(ci + 3.0, cj + 41.0))
			var rw := r * sh.x
			var basis := Basis(Vector3.UP, yaw).scaled(Vector3(rw, hgt, rw * (0.8 + 0.25 * hsh(ci + 71.0, cj + 2.0))))
			var tf := Transform3D(basis, Vector3(x, y - 0.25, z))
			xs.append(tf)
			(per[shape][0] as Array).append(tf)
			(per[shape][1] as Array).append(bush_colour(float(b[3]), float(b[4])) * LIFT)
	return [xs, per]


func _apply(r: Array) -> void:
	var xs: Array[Transform3D] = r[0]
	var per: Array = r[1]
	for q in range(SHAPES.size()):
		var tl: Array = per[q][0]
		var cl: Array = per[q][1]
		_mms[q].instance_count = tl.size()
		for m in range(tl.size()):
			_mms[q].set_instance_transform(m, tl[m])
			_mms[q].set_instance_color(m, cl[m])
	count = xs.size()
	placed = xs


## the shapes: (width, height) against the painted bush's radius and HEIGHT. A domed mound, an upright shrub, a low spreading one
const SHAPES: Array[Vector2] = [Vector2(1.0, 1.0), Vector2(0.78, 1.35), Vector2(1.08, 0.86)]
## each shape's lumps (x, y, z, radius) in a unit bush
const LUMPS := [
	[Vector4(0.0, 0.55, 0.0, 0.62), Vector4(0.42, 0.42, 0.18, 0.46), Vector4(-0.36, 0.40, 0.30, 0.44),
		Vector4(0.10, 0.38, -0.45, 0.44), Vector4(-0.25, 0.70, -0.15, 0.40)],
	[Vector4(0.0, 0.45, 0.0, 0.52), Vector4(0.12, 0.78, 0.05, 0.42), Vector4(-0.22, 0.62, -0.10, 0.38),
		Vector4(0.30, 0.40, -0.20, 0.36), Vector4(-0.05, 1.00, -0.08, 0.30), Vector4(-0.28, 0.32, 0.26, 0.34)],
	[Vector4(0.0, 0.35, 0.0, 0.55), Vector4(0.55, 0.28, 0.10, 0.42), Vector4(-0.50, 0.30, -0.12, 0.44),
		Vector4(0.15, 0.30, 0.52, 0.38), Vector4(-0.12, 0.28, -0.55, 0.40), Vector4(0.30, 0.50, -0.30, 0.34)],
]
const CARDS_PER_LUMP := 26


## a shrub of unit radius and height: its lumps merged into a mound of foliage (shaded darker toward the base and the inside,
## where the leaves shade each other), and round it a fringe of leaf-cluster cards cut out of a leaf texture, so its edge is
## leaves against the sky and the sward, not the smooth rim of a ball. Both lit by the mound's own normals (a crown lit as one)
static func _bush_mesh(shape: int) -> Mesh:
	var lumps: Array = LUMPS[shape]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for L_v: Variant in lumps:
		var L: Vector4 = L_v
		var sph := SphereMesh.new()
		sph.radius = 1.0
		sph.height = 2.0
		sph.radial_segments = 12
		sph.rings = 7
		var arr := sph.get_mesh_arrays()
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in range(0, I.size(), 3):
			for m in [0, 1, 2]:
				var v: Vector3 = V[I[t + m]]
				var nn: Vector3 = N[I[t + m]]
				var w := 1.0 + 0.16 * sin(v.x * 7.0 + v.z * 5.0) * cos(v.y * 6.0) + 0.06 * sin(v.x * 17.0 - v.y * 13.0)
				var p := Vector3(L.x, maxf(L.y + v.y * L.w * w, 0.0), L.z) + Vector3(v.x, 0.0, v.z) * L.w * w
				st.set_color(_shade(p, v.y))
				st.set_normal(nn)
				st.add_vertex(p)
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, _mound_mat())
	# the fringe
	var sc := SurfaceTool.new()
	sc.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741 + shape * 131
	for L_v: Variant in lumps:
		var L: Vector4 = L_v
		for q in range(CARDS_PER_LUMP):
			# a point on the lump's upper three quarters (a Fibonacci sphere), pushed a little out of the mound
			var fy := 1.0 - (float(q) + 0.5) / float(CARDS_PER_LUMP) * 1.55
			var fr := sqrt(maxf(1.0 - fy * fy, 0.0))
			var fa := float(q) * 2.39996 + rng.randf() * 0.6
			var d := Vector3(cos(fa) * fr, fy, sin(fa) * fr)
			var c := Vector3(L.x, L.y, L.z) + d * L.w * rng.randf_range(0.92, 1.08)
			if c.y < 0.06:
				continue
			var sz := L.w * rng.randf_range(0.55, 0.8)
			# the card's plane: random about the outward direction, half of it toward the sky
			var ax := d.cross(Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))).normalized()
			if ax.length_squared() < 0.5:
				ax = Vector3.RIGHT
			var ay := ax.cross(d).normalized().lerp(Vector3.UP, 0.35).normalized()
			var corners := [c - ax * sz - ay * sz, c + ax * sz - ay * sz, c + ax * sz + ay * sz, c - ax * sz + ay * sz]
			var uvs := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
			for tri in [[0, 1, 2], [0, 2, 3]]:
				for m: int in tri:
					var pc: Vector3 = corners[m]
					pc.y = maxf(pc.y, 0.0)
					st_add(sc, pc, (pc - Vector3(L.x, L.y * 0.6, L.z)).normalized(), uvs[m], _shade(pc, d.y) * rng.randf_range(0.9, 1.12))
	sc.commit(mesh)
	mesh.surface_set_material(1, _leaf_mat())
	return mesh


static func st_add(st: SurfaceTool, p: Vector3, n: Vector3, uv: Vector2, c: Color) -> void:
	st.set_color(c)
	st.set_normal(n)
	st.set_uv(uv)
	st.add_vertex(p)


## the leaves' self-shading: darker at the foot and on the underside (multiplies the bush's own colour, MultiMesh instance colour)
static func _shade(p: Vector3, up: float) -> Color:
	var k := lerpf(0.5, 1.12, smoothstep(0.0, 0.9, p.y)) * lerpf(0.8, 1.0, clampf(up * 0.5 + 0.5, 0.0, 1.0))
	return Color(k, k, k)


static func _mound_mat() -> Material:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	var nt := NoiseTexture2D.new()
	nt.as_normal_map = true
	nt.bump_strength = 12.0
	nt.seamless = true
	var nz := FastNoiseLite.new()
	nz.frequency = 0.09
	nt.noise = nz
	mat.normal_enabled = true
	mat.normal_texture = nt
	mat.normal_scale = 1.4
	# the leaves' clusters and the dark gaps between them (a lumpy mound read as a rock without them)
	var at := NoiseTexture2D.new()
	at.seamless = true
	var an := FastNoiseLite.new()
	an.frequency = 0.11
	an.fractal_octaves = 3
	at.noise = an
	var ramp := Gradient.new()
	ramp.set_color(0, Color(0.34, 0.36, 0.30))
	ramp.set_color(1, Color(1.0, 1.0, 1.0))
	at.color_ramp = ramp
	mat.albedo_texture = at
	mat.backlight_enabled = true
	mat.backlight = Color(0.10, 0.16, 0.05)
	mat.uv1_triplanar = true
	mat.uv1_scale = Vector3(3.2, 3.2, 3.2)
	return mat


static var _leaf_cache: Material = null


## the fringe's cards: a cluster of small pointed leaves, each lighter along its midrib, cut out at alpha 0.5; two-sided
static func _leaf_mat() -> Material:
	if _leaf_cache != null:
		return _leaf_cache
	var S := 128
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210
	for q in range(46):
		var cx := rng.randf_range(14.0, S - 14.0)
		var cy := rng.randf_range(14.0, S - 14.0)
		# a round cluster: leaves further from the middle are fewer
		if Vector2(cx, cy).distance_to(Vector2(S, S) * 0.5) > S * 0.46:
			continue
		var ang := rng.randf() * TAU
		var ln := rng.randf_range(9.0, 16.0)
		var wd := ln * rng.randf_range(0.32, 0.45)
		var tone := rng.randf_range(0.72, 1.0)
		var dx := Vector2(cos(ang), sin(ang))
		var dy := Vector2(-dx.y, dx.x)
		for py in range(int(cy - ln - 1), int(cy + ln + 2)):
			for px in range(int(cx - ln - 1), int(cx + ln + 2)):
				if px < 0 or py < 0 or px >= S or py >= S:
					continue
				var rel := Vector2(px - cx, py - cy)
				var u := rel.dot(dx) / ln            # -1 at the stalk, 1 at the tip
				var v := rel.dot(dy) / wd
				var half := sqrt(maxf(1.0 - u * u, 0.0)) * (1.0 - 0.25 * u)   # a pointed leaf
				if absf(v) > half or absf(u) > 1.0:
					continue
				var rib := 1.0 + 0.18 * (1.0 - smoothstep(0.0, 0.18, absf(v)))
				var edge := 0.82 + 0.18 * (1.0 - absf(v) / maxf(half, 0.01))
				var k := tone * rib * edge
				img.set_pixel(px, py, Color(k, k, k, 1.0))
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = tex
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.5
	mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.9
	mat.backlight_enabled = true
	mat.backlight = Color(0.12, 0.18, 0.05)
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_leaf_cache = mat
	return mat
