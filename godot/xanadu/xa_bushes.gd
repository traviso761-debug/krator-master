extends Node3D
## THE SWARD'S BUSHES, NEAR (the owner, 2026-12-08: "we better have some up-close bushes so they don't disappear when you get
## close"). esper/es_ground.gdshader paints the far sward's bushes (its 8 m cells, about one in five holding a dark rounded
## shrub) from 120 m out; inside 210 m this draws them as meshes, ONE FOR EACH PAINTED BUSH: the same cells, the same lattice hash
## (hsh() and vn(), bit for bit), the same offsets, radii and density field, so the painted bush becomes the real one as the eye
## comes near, where it was. Under the scene's anchor, in its frame (as the sward and the plants), rebuilt as the eye moves 24 m.
## Kept off what the sward keeps off: water, a town's core, slopes too steep for it; and clear of a trail by its own radius and
## the tread (the plants' test: xa_flora.gd _in_house).
##
## AND FAR (2026-12-26, the owner: "wanting to get every place up to the quality of the hero slice"): past those the paint alone was left, and on a
## hillside seen along its valley, at some ten degrees, a painted shrub is a flat oval and a whole slope is brush strokes. So the same shrubs stand out to
## FAR as well, as plain lumps of leaves (shaders/far_scrub.gdshader): blocks of 256 m, each worked out once on a worker and kept while it is in reach.
## Where the near ones stand they give way to them. Off: --no-far-scrub

const XaFlora := preload("res://xanadu/xa_flora.gd")

const CELL := 8.0                     # es_ground.gdshader's sward layer 1
const OFF := Vector2(3.7, 11.9)       # its lattice offset (vec2(3.7, 11.9) * lay, lay 1)
const TILE := 128.0                   # the cells a side of the tile it reads them from
const NEAR := 210.0                   # drawn within this of the eye (the paint comes in at 120-220 m)
const MOVE := 24.0
const HEIGHT := 2.4                   # the painted shadow's bush height
const SEVERAL := 1.5                   # a shrub wider than this (metres from its middle to its edge) is several,
const CLOSE := 170.0                  # as far as this from the eye
const FULL := 115.0                   # and as far as this it has all its boughs: past it, and in the sun's shadow maps, one in three, larger (scrub_mesh `thin`)
const FAR := 1150.0                   # metres from the eye as far as the plain ones stand, and with the plainest look
const FAR_LOW := 650.0
const FC := 32                        # cells a side of a block of them
const FAR_LOOK := preload("res://shaders/far_scrub.gdshader")
const NEAR_LOOK := preload("res://shaders/near_scrub.gdshader")
const LIFT := 1.5                     # es_ground's bc is a ground albedo before its lighting lift; a leaf's own albedo, matched by eye on the RTX shots

var sampler: RefCounted = null        # xanadu/xa_sampler.gd: terrain_h, slope, water_h, kept_out (scene frame)
var cam: Camera3D = null
var _mms: Array[MultiMesh] = []         # one a shape (SHAPES): the cell's hash picks it; then the thin ones past FULL, then what casts the shadow of those within it
var _old := OS.get_cmdline_user_args().has("--old-scrub")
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


## the painted bush of a cell (cell indices in the shader's lattice), or an empty array: [x, z, radius m, colour mix, family, its share]. The paint reads
## its cells from a tile of 128 of them (esper/cells/ground_cells.res, godot/tools/bake_ground_cells.py, since 2026-12-11), so where a bush sits, how
## wide it is and whether it is one go by the cell in that tile, the draw as the byte it is there (to 2026-12-26 they went by the cell itself: no shrub
## stood on its own paint). share: the least grass it grows in, 0 to 1 (_stands; es_ground.gdshader asks the same). thickets: most of them in drifts a
## few hundred metres long, and closed thickets some thirty across, as the ground paints them with the biomes' soils
static func bush_of(ci: float, cj: float, thickets := false) -> Array:
	var ti := fposmod(ci, TILE)
	var tj := fposmod(cj, TILE)
	var ox := hsh(ti + 5.0, tj + 74.0) * 0.7 + 0.15
	var oz := hsh(ti + 83.0, tj + 9.0) * 0.7 + 0.15
	var sq := (Vector2(ci + ox, cj + oz) - OFF) * CELL      # the bush's centre in the shader's sq (v_w + noise_off: the scene frame)
	var bden := 0.0
	if thickets:
		var ax := 0.8 * sq.x - 0.6 * sq.y
		var az := 0.6 * sq.x + 0.8 * sq.y
		bden = 0.012 + 0.20 * smoothstep(0.50, 0.72, vn(ax * 0.0055 + 7.0, az * 0.0085 + 3.0))
		bden += 0.55 * smoothstep(0.70, 0.80, vn(ax * 0.031 + 19.0, az * 0.031 + 43.0))
	else:
		bden = 0.04 + 0.18 * smoothstep(0.45, 0.85, vn(sq.x * 0.006 + 7.0, sq.y * 0.006 + 3.0))
	var drawn := roundf(hsh(ti + 47.0, tj + 29.0) * 255.0)
	if drawn > bden * 255.0:
		return []
	var rad := (0.14 + 0.38 * pow(hsh(ti + 19.0, tj + 3.0), 1.6)) * CELL
	return [sq.x, sq.y, rad, hsh(ci + 9.0, cj + 9.0), hsh(ci + 13.0, cj + 57.0), 0.12 + 0.60 * fposmod(drawn * 0.618034, 1.0)]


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
	const CAST := [GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY]
	for m in range(SHAPES.size() * (1 if _old else 3)):
		var q := m % SHAPES.size()
		var g := m / SHAPES.size()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = g < 2
		mm.mesh = near_mesh(q) if g == 0 else scrub_mesh(q, true)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "NearBushes%s%d" % [["", "Thin", "Shade"][g], q]
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _old else CAST[g]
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
	if _far_task >= 0:
		preload("res://krator/kworkers.gd").join(_far_task)
		_far_task = -1


## over this smoothed speed (m/s) no rebuild starts (as the sward's pause_speed: at 160 m/s one ran every 0.15 s, a worker
## busy all the flight and the main thread's scripts slowed with it); the painted bushes stand in until the eye slows
var pause_speed := 110.0
var _spd := 0.0
var _prev := Vector2.INF


func _process(dt: float) -> void:
	if sampler == null or cam == null or not is_inside_tree():
		return
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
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
	_far_step(e2)
	if _task >= 0 or e2.distance_to(_last) < MOVE or _spd > pause_speed:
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
	return _task >= 0 or _far_task >= 0


## the bushes round a scene-frame point, placed and drawn now (a test, a jump)
func rebuild(at: Vector2) -> void:
	if _task >= 0:
		preload("res://krator/kworkers.gd").join(_task)
		_task = -1
		_res = []
	_last = at
	_apply(_place(at))


## and the far ones round it
func rebuild_far(at: Vector2) -> void:
	_far_step(at, true)


## the bushes round a scene-frame point: [transforms, per MultiMesh (_mms) [transforms, colours]]. Reads the sampler and the plants'
## footprints only (a worker)
func _place(at: Vector2) -> Array:
	var xs: Array[Transform3D] = []
	var per: Array = []
	for q in range(SHAPES.size() * (1 if _old else 3)):
		per.append([[], []])
	var s0 := at / CELL + OFF
	var n := int(ceil(NEAR / CELL)) + 1
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var b := _stands(floorf(s0.x) + i, floorf(s0.y) + j, at, NEAR)
			if b.is_empty():
				continue
			xs.append(b[0])
			var o: Vector3 = (b[0] as Transform3D).origin
			for p: Array in (parts_of(b, func(px: float, pz: float) -> float: return sampler.call("terrain_h", px, pz)) if at.distance_to(Vector2(o.x, o.z)) < CLOSE else [b]):
				var po: Vector3 = (p[0] as Transform3D).origin
				var full := _old or at.distance_to(Vector2(po.x, po.z)) < FULL
				var to: Array = per[int(p[1]) + (0 if full else SHAPES.size())]
				(to[0] as Array).append(p[0])
				(to[1] as Array).append(p[2])
				if full and not _old:
					(per[int(p[1]) + 2 * SHAPES.size()][0] as Array).append(p[0])
	return [xs, per, at]


## a shrub as it is seen from near by (as _stands gives it, and each of these too): a wide one is several that have grown into one another, on the same
## ground, as wide and as high together. (One shape drawn four metres wide had boughs the size of blankets.) high: the ground's height at a place
static func parts_of(b: Array, high: Callable) -> Array:
	var T: Transform3D = b[0]
	var rx := T.basis.x.length()
	if rx < SEVERAL or OS.get_cmdline_user_args().has("--old-scrub"):
		return [b]
	var rz := T.basis.z.length()
	var sunk := T.origin.y - float(high.call(T.origin.x, T.origin.z))
	var n := clampi(roundi(rx * rx * 0.62), 3, 8)
	var out: Array = []
	for k in n:
		var u := PackedFloat32Array()
		for j in 6:
			u.append(hsh(floorf(T.origin.x * 8.0) + k * 31.0, floorf(T.origin.z * 8.0) + j * 57.0))
		var d := sqrt((k + 0.25) / n)
		var a := k * 2.39996 + 0.8 * u[0]
		var at := T.origin + T.basis.x * (0.70 * d * cos(a)) + T.basis.z * (0.70 * d * sin(a))
		at.y = float(high.call(at.x, at.z)) + sunk
		# (a mound: young growth low and small round the old. With the outer ones nearly as high as the middle its sides stood straight, like a box hedge's)
		var r := lerpf(1.18, 0.78, d) * (0.80 + 0.40 * u[1]) / sqrt(n)
		var tall := (1.0 - 0.52 * d * d) * (0.80 + 0.32 * u[3])
		var basis := Basis(Vector3.UP, u[2] * TAU).scaled(Vector3(rx * r, T.basis.y.length() * tall, rz * r))
		var c: Color = b[2]
		var tone := 0.88 + 0.24 * u[4]
		var shape := 2 if u[5] > (0.5 if k > 0 else 0.8) else 0      # (never the upright one: among the others it stood up like a chimney)
		out.append([Transform3D(basis, at), shape, Color(c.r * tone, c.g * tone, c.b * tone, c.a)])
	return out


## the bush of a cell as it stands: [its place and size, its shape, its colour]; an empty array where the cell has none, or something keeps it off, or it is
## more than `reach` metres from `from`. far: by the ground's own heights, not those of the lattice the sward lays round the walker
func _stands(ci: float, cj: float, from := Vector2.ZERO, reach := INF, far := false) -> Array:
	var lie: Variant = sampler.get("lie")
	var b := bush_of(ci, cj, lie != null)
	if b.is_empty():
		return []
	var x: float = b[0]
	var z: float = b[1]
	if is_finite(reach) and Vector2(x, z).distance_to(from) > reach:
		return []
	var gmax: float = sampler.get("grass_slope_max") if sampler.get("grass_slope_max") != null else 0.42
	var fl: Variant = sampler.get("flora")
	var ways: Variant = (sampler.get("ground") as Object).get("land_ways") if sampler.get("ground") != null else null
	var r: float = b[2]
	var b_out := bool(sampler.call("kept_out_bush", x, z)) if sampler.has_method("kept_out_bush") else bool(sampler.call("kept_out", x, z))
	if b_out:
		return []
	var hgt_at := "terrain_h_quick" if far and sampler.has_method("terrain_h_quick") else "terrain_h"
	var steep := 0.0
	var climb := Vector2.ZERO
	if far:
		var gx := float(sampler.call(hgt_at, x + 2.5, z)) - float(sampler.call(hgt_at, x - 2.5, z))
		var gz := float(sampler.call(hgt_at, x, z + 2.5)) - float(sampler.call(hgt_at, x, z - 2.5))
		steep = 1.0 - 5.0 / sqrt(gx * gx + 25.0 + gz * gz)
		climb = Vector2(gx, gz) / 5.0
	else:
		steep = sampler.call("slope", x, z)
	if steep > gmax:
		return []
	if fl != null and bool((fl as Object).call("_in_house", x, z, r + 1.5 - XaFlora.TRAIL_CLEAR)):
		return []
	if ways != null and absf(float(ways.call("near", x, z, r + 1.3))) < r + 1.3:
		return []
	var y: float = sampler.call(hgt_at, x, z)
	if float(sampler.call("water_h", x, z)) > y - 0.2:
		return []
	if lie != null:
		# where the ground is drawn by the biomes' rules it paints a bush as strongly as grass stands there and is green
		var q: PackedFloat32Array = lie.call("grass", x, z, y, 1.0 - steep, float(sampler.call("shore_moisture", x, z)))
		if q[0] * q[4] < float(b[5]):
			return []
	var shape := int(hsh(ci + 23.0, cj + 37.0) * SHAPES.size()) % SHAPES.size()
	var sh: Vector2 = SHAPES[shape]
	var yaw := hsh(ci + 61.0, cj + 17.0) * TAU
	var hgt := HEIGHT * sh.y * (0.8 + 0.4 * hsh(ci + 3.0, cj + 41.0))
	var rw := r * sh.x
	if not _old:
		hgt = minf(hgt, rw * (1.25 + 0.5 * hsh(ci + 3.0, cj + 41.0)))      # (a narrow one is a low one: each was as high as the widest, and stood there like a pillar)
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3(rw, hgt, rw * (0.8 + 0.25 * hsh(ci + 71.0, cj + 2.0))))
	return [Transform3D(basis, Vector3(x, y - 0.25, z)), shape, bush_colour(float(b[3]), float(b[4])) * LIFT, climb]


func _apply(r: Array) -> void:
	var xs: Array[Transform3D] = r[0]
	var per: Array = r[1]
	for q in range(per.size()):
		var tl: Array = per[q][0]
		var cl: Array = per[q][1]
		_mms[q].instance_count = tl.size()
		for m in range(tl.size()):
			_mms[q].set_instance_transform(m, tl[m])
			if m < cl.size():
				_mms[q].set_instance_color(m, cl[m])
	count = xs.size()
	placed = xs
	if r.size() > 2:
		_near_at = r[2]


# ------------------------------------------------------------------------------------------------------------------- the far ones
var far_to := FAR
var far_count := 0
var _far := {}                          # a block (Vector2i) -> its MultiMeshInstance3D, null where nothing stands on it
var _far_at := Vector2(INF, INF)        # where they were last asked for
var _far_task := -1
var _far_res: Array = []                # [block, its buffer], from the worker
var _far_mat: ShaderMaterial = null
var _far_body: ArrayMesh = null
var _near_at := Vector2(INF, INF)       # the middle of the near ones that are drawn
var _hole := Vector3.INF


static func far_wanted() -> bool:
	return not OS.get_cmdline_user_args().has("--no-far-scrub")


## the blocks within reach of a scene-frame point, the nearest first
func _far_blocks(e: Vector2) -> Array:
	var bm := CELL * FC
	var out: Array = []
	var c := Vector2i(((e / CELL + OFF) / FC).floor())
	var n := int(ceil(far_to / bm)) + 1
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var k := c + Vector2i(i, j)
			var mid := (Vector2(k) * FC + Vector2.ONE * (0.5 * FC) - OFF) * CELL
			var d := (mid - e).abs() - Vector2.ONE * (0.5 * bm)
			if Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length() < far_to + 60.0:
				out.append([mid.distance_squared_to(e), k])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	return out.map(func(a: Array) -> Vector2i: return a[1])


## a block's shrubs as a MultiMesh's buffer, their places from the block's own middle (a worker)
func _far_plan(k: Vector2i) -> PackedFloat32Array:
	var mid := (Vector2(k) * FC + Vector2.ONE * (0.5 * FC) - OFF) * CELL
	var buf := PackedFloat32Array()
	for j in FC:
		for i in FC:
			var ci := float(k.x * FC + i)
			var cj := float(k.y * FC + j)
			var b := _stands(ci, cj, Vector2.ZERO, INF, true)
			if b.is_empty():
				continue
			var t: Transform3D = b[0]
			var u := t.basis
			var c: Color = b[2]
			buf.append_array(PackedFloat32Array([u.x.x, u.y.x, u.z.x, t.origin.x - mid.x, u.x.y, u.y.y, u.z.y, t.origin.y, u.x.z, u.y.z, u.z.z, t.origin.z - mid.y,
				c.r, c.g, c.b, 1.0, float(b[1]), hsh(ci + 7.0, cj + 53.0), (b[3] as Vector2).x, (b[3] as Vector2).y]))
	return buf


func _far_apply(k: Vector2i, buf: PackedFloat32Array) -> void:
	if _far.has(k):
		return
	var n := buf.size() / 20
	if n == 0:
		_far[k] = null
		return
	var mid := (Vector2(k) * FC + Vector2.ONE * (0.5 * FC) - OFF) * CELL
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _far_body
	mm.instance_count = n
	mm.buffer = buf
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "FarScrub_%d_%d" % [k.x, k.y]
	mmi.multimesh = mm
	mmi.material_override = _far_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (the ground paints it: es_ground.gdshader)
	mmi.position = Vector3(mid.x, 0.0, mid.y)
	add_child(mmi)
	_far[k] = mmi
	far_count += n


## the far ones, a frame (e the eye in the scene's frame); all: every block now (a test, a shot)
func _far_step(e: Vector2, all := false) -> void:
	if not far_wanted():
		return
	if _far_mat == null:
		_far_mat = far_material()
		_far_mat.set_shader_parameter("ends", Vector2(far_to * 0.82, far_to))
		_far_body = far_mesh()
	if _far_task >= 0 and (all or WorkerThreadPool.is_task_completed(_far_task)):
		preload("res://krator/kworkers.gd").join(_far_task)
		_far_task = -1
	_mutex.lock()
	var got := _far_res
	_far_res = []
	_mutex.unlock()
	for q: Array in got:
		_far_apply(q[0], q[1])
	if all or _far_task < 0 and e.distance_to(_far_at) > 64.0 and _spd <= pause_speed:
		_far_at = e
		var want := _far_blocks(e)
		var keep := {}
		for k: Vector2i in want:
			keep[k] = true
		for k: Vector2i in _far.keys():
			if not keep.has(k):
				if _far[k] != null:
					far_count -= (_far[k] as MultiMeshInstance3D).multimesh.instance_count
					(_far[k] as Node).queue_free()
				_far.erase(k)
		var todo := want.filter(func(k: Vector2i) -> bool: return not _far.has(k))
		if all:
			for k: Vector2i in todo:
				_far_apply(k, _far_plan(k))
		elif not todo.is_empty():
			_far_task = WorkerThreadPool.add_task(func() -> void:
				for k: Vector2i in todo:
					var buf := _far_plan(k)
					_mutex.lock()
					_far_res.append([k, buf])
					_mutex.unlock())
	# (where the near ones stand, as the world lies now)
	var h := Vector3(0.0, 0.0, -1.0)
	if is_finite(_near_at.x):
		var w := global_transform * Vector3(_near_at.x, 0.0, _near_at.y)
		h = Vector3(w.x, w.z, NEAR)
	if h != _hole:
		_hole = h
		_far_mat.set_shader_parameter("hole", h)


## what the far ones are lit and coloured by
static func far_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = FAR_LOOK
	var L: Array = []
	for q in SHAPES.size():
		for k in 6:
			L.append(LUMPS[q][k] if k < (LUMPS[q] as Array).size() else Vector4(0.0, 0.3, 0.0, 0.0))
		L.append(WHOLE[q])
	m.set_shader_parameter("lumps", PackedVector4Array(L))
	m.set_shader_parameter("grain", preload("res://krator/kimpostor.gd").leaf_grain())
	m.set_shader_parameter("grain_m", preload("res://krator/kimpostor.gd").GRAIN_M)
	return m


## one of them: six lumps of 18 triangles and, past half a kilometre, the whole as one lump of 24 (the engine changes over by itself: a stage of the mesh)
static func far_mesh() -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var near_i := PackedInt32Array()
	var far_i := PackedInt32Array()
	for k in 7:
		var sides := 6 if k < 6 else 8
		var top := v.size()
		v.append(Vector3.UP)
		uv.append(Vector2(k, 0.0))
		for ring: Vector2 in [Vector2(0.80, 0.60), Vector2(0.97, -0.24)]:
			for q in sides:
				var a := TAU * (q + (0.5 if ring.y < 0.0 else 0.0) + 0.37 * k) / sides
				v.append(Vector3(cos(a) * ring.x, ring.y, sin(a) * ring.x))
				uv.append(Vector2(k, 0.0))
		var to := near_i if k < 6 else far_i
		for q in sides:
			var a0 := top + 1 + q
			var a1 := top + 1 + (q + 1) % sides
			var b0 := top + 1 + sides + q
			var b1 := top + 1 + sides + (q + 1) % sides
			to.append_array(PackedInt32Array([top, a0, a1, a0, b0, a1, a1, b0, b1]))
		if k < 6:
			near_i = to
		else:
			far_i = to
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = near_i
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {0.5: far_i})
	m.custom_aabb = AABB(Vector3(-1.3, 0.0, -1.3), Vector3(2.6, 1.6, 2.6))
	return m


## the shapes: (width, height) against the painted bush's radius and HEIGHT. A domed mound, an upright shrub, a low spreading one
## (the upright one was .78 wide and 1.35 high until 2026-12-26: beside a path a clipped column. Its lumps stand 1.3 high as they are)
static var SHAPES: Array[Vector2] = [Vector2(1.0, 1.0), Vector2(0.78, 1.35) if OS.get_cmdline_user_args().has("--old-scrub") else Vector2(1.0, 0.86), Vector2(1.08, 0.86)]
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
const BOUGHS := 84                    # tried on a lump (those that would spring from inside another are left out)
const WHOLE := [Vector4(0.0, 0.40, 0.0, 0.82), Vector4(0.0, 0.62, 0.0, 0.66), Vector4(0.0, 0.22, 0.0, 0.92)]      # and each as one lump


## a shape as it is seen close to (Theodiga's walls grow them too: xa_theodiga_town.gd)
static func near_mesh(shape: int) -> ArrayMesh:
	return _bush_mesh(shape) if OS.get_cmdline_user_args().has("--old-scrub") else scrub_mesh(shape)


## how far a lump reaches on a side, as a share of its radius: no shrub grows as a ball, and where all its boughs ended at one distance it was a clipped one.
## Broad swellings and hollows, .6 to 1.4, a lump's own by its salt
static func _reach(d: Vector3, salt: float) -> float:
	return 1.0 + 0.135 * (sin(3.3 * d.x + salt) + sin(3.9 * d.z + 2.1 * d.y + 1.7 * salt) + sin(4.3 * d.y - 2.9 * d.x + 2.9 * salt))


## A SHRUB OF REAL LEAVES, of unit radius and height (2026-12-26; --old-scrub the one below, whose leaves were ovals a hand's length and more, drawn by the
## script on cards that lay flat on the lumps: ten metres off a heap of straw). Round a dark body boughs of juniper or of close small leaves
## (godot/tools/bake_scrub_leaves.py): two of three stand out of it, the third lies on it like a shingle, and one in seven of the upper ones is a shoot, half
## as long again, that stands clear of the rest. thin: the same shrub with every third of its
## boughs, half as large again: what is drawn of it farther off, and what casts its shadow, four times over in the sun's maps
static func scrub_mesh(shape: int, thin := false) -> ArrayMesh:
	var lumps: Array = LUMPS[shape]
	var rng := RandomNumberGenerator.new()
	rng.seed = 7741 + shape * 131
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in lumps.size():
		var L: Vector4 = lumps[a]
		var sph := SphereMesh.new()
		sph.radius = 1.0
		sph.height = 2.0
		sph.radial_segments = 6 if thin else 8
		sph.rings = 3 if thin else 4
		var arr := sph.get_mesh_arrays()
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for t in I:
			var v := V[t]
			var far_out := _reach(v, shape * 5.0 + a)
			var p := Vector3(L.x, L.y, L.z) + v * L.w * 0.76 * (far_out if v.y > 0.1 else minf(far_out, 0.92))      # (below it no boughs cover it)
			p.y = maxf(p.y, 0.0)
			var k := _shade(p, v.y).r
			st.set_color(Color(k, k, k))
			st.set_uv2(Vector2(clampf(k, 0.0, 1.0), 0.0 if shape == 1 else 1.0))      # (and which of the two walls of leaves it wears)
			st.set_normal(v)
			st.add_vertex(p)
	st.index()
	var mesh := st.commit()
	mesh.surface_set_material(0, scrub_material(true))
	var pi := PackedInt32Array()
	var pv := PackedVector3Array()
	var pn := PackedVector3Array()
	var pu := PackedVector2Array()
	var pd := PackedVector2Array()
	var pc := PackedColorArray()
	var po := PackedFloat32Array()
	for a in lumps.size():
		var L: Vector4 = lumps[a]
		var mid := Vector3(L.x, L.y, L.z)
		for q in BOUGHS:
			var fy := 1.0 - (q + 0.5) / BOUGHS * 1.5
			var fr := sqrt(maxf(1.0 - fy * fy, 0.0))
			var fa := q * 2.39996 + rng.randf() * 0.6
			var d := Vector3(cos(fa) * fr, fy, sin(fa) * fr)
			var shoot := q % 7 == 3 and fy > -0.15
			var root := mid + d * L.w * _reach(d, shape * 5.0 + a) * (0.92 if shoot else (0.80 if q % 3 < 2 else 0.95))
			var hidden := root.y < 0.04
			for e in lumps.size():
				var E: Vector4 = lumps[e]
				var to := root - Vector3(E.x, E.y, E.z)
				hidden = hidden or e != a and to.length() < 0.72 * E.w * _reach(to.normalized(), shape * 5.0 + e)
			var r3 := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
			var sz := rng.randf_range(0.17, 0.30)
			var own := Vector2(rng.randi() % 2, rng.randi() % 2 + (0 if shape == 1 else 2))
			var turned := rng.randf() < 0.5
			var tone := rng.randf_range(0.86, 1.14)
			if hidden or thin and not (q % 9) in [0, 4, 8]:
				continue
			if thin:
				sz *= 1.5
			var ay := (d + Vector3.UP * 0.55 + r3 * 0.25).normalized()
			var ax := ay.cross(r3).normalized()
			var low := -0.75 if thin else -0.55
			if shoot:
				ay = (d * 0.8 + Vector3.UP + r3 * 0.45).normalized() * 1.55
				ax = ay.cross(r3).normalized()
				low = -0.60
			elif q % 3 == 2:
				ax = d.cross(r3).normalized()
				ay = (ax.cross(d).normalized().lerp(Vector3.UP, 0.35) + d * 0.35).normalized()
				ax = ax * 1.35
				ay = ay * 1.2
				low = -1.0
			if ax.length_squared() < 0.5:
				ax = ay.cross(Vector3.RIGHT).normalized()
			var n := (root - Vector3(L.x, L.y * 0.6, L.z)).normalized()
			# (lit as the crown it is part of, and a little as the bough it is: or a lump in the sun was as smooth as a stone)
			var own_n := ax.cross(ay).normalized()
			n = (n + own_n * (0.55 * signf(own_n.dot(n) + 1.0e-4)) + ay * 0.20).normalized()
			var deep := clampf(_shade(root, d.y).r * 0.95, 0.0, 1.0)
			for c: int in [0, 1, 2, 0, 2, 3]:
				pi.append(pv.size() + c)
			for m: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(1, 1), Vector2(-1, 1)]:
				var o := ax * (m.x * sz) + ay * (sz * (low + 2.0 * m.y))
				pv.append(root)
				pn.append(n)
				pu.append((own + Vector2(0.5 + 0.5 * m.x * (-1.0 if turned else 1.0), 1.0 - m.y)) * Vector2(0.5, 0.2))
				pd.append(Vector2(lerpf(deep * 0.8, minf(deep * 1.15, 1.0), m.y), 0.0))
				var k := _shade(root, d.y).r * tone * lerpf(0.50, 1.22, m.y)      # (its foot is in the shade of the others: so each stands out from them)
				pc.append(Color(k, k, k))
				po.append_array(PackedFloat32Array([o.x, o.y, o.z]))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pv
	arr[Mesh.ARRAY_NORMAL] = pn
	arr[Mesh.ARRAY_TEX_UV] = pu
	arr[Mesh.ARRAY_TEX_UV2] = pd
	arr[Mesh.ARRAY_COLOR] = pc
	arr[Mesh.ARRAY_CUSTOM0] = po
	arr[Mesh.ARRAY_INDEX] = pi
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	mesh.surface_set_material(1, scrub_material(false))
	mesh.custom_aabb = AABB(Vector3(-1.5, -0.3, -1.5), Vector3(3.0, 2.4, 3.0))
	return mesh


static var _scrub_mats := {}


static func scrub_material(body: bool) -> ShaderMaterial:
	if not _scrub_mats.has(body):
		var m := ShaderMaterial.new()
		m.shader = NEAR_LOOK
		if body:
			m.shader = Shader.new()
			m.shader.code = NEAR_LOOK.code.replace("shader_type spatial;", "shader_type spatial;\n#define BODY")
			m.set_shader_parameter("leaves", scrub_material(false).get_shader_parameter("leaves"))
		else:
			m.set_shader_parameter("leaves", ImageTexture.create_from_image(load("res://xanadu/scrub/leaves.res") as Image))
		_scrub_mats[body] = m
	return _scrub_mats[body]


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
