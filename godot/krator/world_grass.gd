# Stage 4 GPU-Instanced 3D Grass Blade Sward & Seed-Plume Layer (godot/krator/world_grass.gd)
# Renders two concentric rings of curved 3D grass blade clumps (Near 0..36 m, Mid 34..82 m) plus flowering seed-plume
# tufts (0..46 m) around the camera on outdoor terrain and Longsong's meadows/terraces:
#   - Root color matched to underlying terrain albedo_rock_tex via MultiMesh CUSTOM_DATA (zero pop-in seam at 82 m)
#   - Grounded on exact drawn triangle height (tri_height_at) and tilted gently toward surface normal
#   - Masks out water, steep cliffs, roads, building footprints, and paved courts
class_name KratorWorldGrass
extends Node3D

const GRASS_SHADER := preload("res://shaders/grass_sward.gdshader")
const UNDER_SHADER := preload("res://shaders/underfoot.gdshader")
const KRand := preload("res://tests/rand/krand.gd")

# The dressing (GODOT-LOOK-PLAN.md P7, P8; KratorLook's `dress`). Off, the sward is placed as it was before step 7.
#   P8  the sward leaves bare patches a metre or two across, a few per cent of the ground (a first try that also
#       thinned it between the patches left the lawn barer than before: withdrawn)
#   P7  what lies underfoot: stones, twigs, leaf litter and flowers within UNDER_R of the camera
static var dress := false
static var trample_enabled := true
const UNDER_R := 28.0
const UNDER_STEP := 0.72
const UNDER_KINDS := ["stone", "twig", "litter", "flower"]

const NEAR_R := 44.0
const NEAR_STEP := 0.48
const MID_R0 := 27.0
const MID_R1 := 90.0
const MID_STEP := 1.24
const PLUME_R := 52.0
const PLUME_STEP := 2.40
const REBUILD_STEP_SQ := 4.0   # 2.0 m (<< 6.0 m zero-scale shader margin -> zero popping even when sprinting!)

var near_mmi: MultiMeshInstance3D
var mid_mmi: MultiMeshInstance3D
var plume_mmi: MultiMeshInstance3D
var _near_mat: ShaderMaterial
var _mid_mat: ShaderMaterial
var _plume_mat: ShaderMaterial
var trample_field: KratorFlora.TrampleField = null

var under := {}              # kind -> MultiMeshInstance3D (P7)
var _last_cam := Vector3(1e9, 1e9, 1e9)
var _last_origin := Vector3(1e9, 1e9, 1e9)
var enabled := true
var last_build_ms := 0.0
var last_counts := {"near": 0, "mid": 0, "plume": 0}


func _init() -> void:
	name = "StreamGrass"
	KratorGroundLayers.ensure_s4()

	_near_mat = ShaderMaterial.new()
	_near_mat.shader = GRASS_SHADER
	_near_mat.set_shader_parameter("fade_in_start", 0.0)
	_near_mat.set_shader_parameter("fade_in_end", 0.0)
	_near_mat.set_shader_parameter("fade_start", 30.0)
	_near_mat.set_shader_parameter("fade_end", NEAR_R - 4.5)
	_near_mat.set_shader_parameter("is_plume_card", false)

	_mid_mat = ShaderMaterial.new()
	_mid_mat.shader = GRASS_SHADER
	_mid_mat.set_shader_parameter("fade_in_start", MID_R0 + 4.5)
	_mid_mat.set_shader_parameter("fade_in_end", 40.5)
	_mid_mat.set_shader_parameter("fade_start", 63.0)
	_mid_mat.set_shader_parameter("fade_end", MID_R1 - 5.0)
	_mid_mat.set_shader_parameter("is_plume_card", false)

	_plume_mat = ShaderMaterial.new()
	_plume_mat.shader = GRASS_SHADER
	_plume_mat.set_shader_parameter("fade_in_start", 0.0)
	_plume_mat.set_shader_parameter("fade_in_end", 0.0)
	_plume_mat.set_shader_parameter("fade_start", 36.5)
	_plume_mat.set_shader_parameter("fade_end", PLUME_R - 4.5)
	_plume_mat.set_shader_parameter("is_plume_card", true)
	if KratorGroundLayers.plume_tex != null:
		_plume_mat.set_shader_parameter("plume_tex", KratorGroundLayers.plume_tex)

	near_mmi = _make_mmi("GrassNear", _build_clump_mesh(12, 0.46, 0.035, 0.24), _near_mat)
	mid_mmi = _make_mmi("GrassMid", _build_clump_mesh(6, 0.54, 0.052, 0.34), _mid_mat)
	plume_mmi = _make_mmi("GrassPlume", _build_plume_mesh(0.62, 0.72), _plume_mat)
	add_child(near_mmi)
	add_child(mid_mmi)
	add_child(plume_mmi)
	for kind in UNDER_KINDS:
		var um := ShaderMaterial.new()
		um.shader = UNDER_SHADER
		um.set_shader_parameter("fade_start", UNDER_R - 12.5)
		um.set_shader_parameter("fade_end", UNDER_R - 6.5)
		um.set_shader_parameter("rough", 0.78 if kind == "stone" else 0.9)
		under[kind] = _make_mmi("Under_" + kind, under_mesh(kind), um)
		add_child(under[kind])


# The trample field's caller (krator/ktrample_feed.gd): the sward makes its own feeder when it enters the tree, so a host
# edits nothing and whatever is in the group `k_trampler` bends the grass. The feeder asks trample_on() each tick, so the
# look's switch (trample_enabled, set after this node is made) and a cleared ring cost nothing.
func _ready() -> void:
	if get_node_or_null("TrampleFeed") != null:
		return
	var feed: Node = KratorFlora.TrampleFeed.new()
	feed.name = "TrampleFeed"
	feed.call("add_grass", self)
	add_child(feed)


# whether the field is wanted now: the look's switch, the sward on, and blades drawn near the camera
func trample_on() -> bool:
	return trample_enabled and enabled and near_mmi != null and near_mmi.visible


# what to add to a world point to reach the region's metres the blades' reg_pos is in (the stream's origin; zero before
# the first sync)
func trample_offset() -> Vector3:
	return _last_origin if absf(_last_origin.x) < 1e8 else Vector3.ZERO


func update_trample(center_reg_xz: Vector2, agents_reg: Array, dt: float) -> Vector4:
	if not trample_enabled or not enabled:
		var off := Vector4(center_reg_xz.x, center_reg_xz.y, 1.0 / 24.0, 0.0)
		_near_mat.set_shader_parameter("trample_box", off)
		_mid_mat.set_shader_parameter("trample_box", off)
		_plume_mat.set_shader_parameter("trample_box", off)
		return off
	if trample_field == null:
		trample_field = KratorFlora.TrampleField.new(center_reg_xz, 24.0, 64)
		trample_field.bind_material(_near_mat)
		trample_field.bind_material(_mid_mat)
		trample_field.bind_material(_plume_mat)
	return trample_field.step(center_reg_xz, agents_reg, dt)


# every ring this draws (the stream shifts their rows on a rebase)
func rings() -> Array:
	return [near_mmi, mid_mmi, plume_mmi] + under.values()


# the small meshes of P7: a stone (a squashed, faceted lump), a twig (a bent three-sided stick), leaf litter (three
# leaves lying nearly flat) and a flower (a stem and five petals; COLOR.r marks the petals)
static func under_mesh(kind: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	if kind == "stone":
		var ring := 6
		var top := Vector3(0.02, 0.07, -0.01)
		var pts := []
		for i in ring:
			var a := TAU * i / ring
			var r := 0.085 + 0.03 * sin(a * 2.0 + 0.7)
			pts.append([Vector3(cos(a) * r, 0.035 + 0.012 * cos(a * 3.0), sin(a) * r), Vector3(cos(a) * r * 1.08, -0.02, sin(a) * r * 1.08)])
		for i in ring:
			var j := (i + 1) % ring
			_tri(st, top, pts[j][0], pts[i][0], 0.0)
			_tri(st, pts[i][0], pts[j][0], pts[j][1], 0.0)
			_tri(st, pts[i][0], pts[j][1], pts[i][1], 0.0)
	elif kind == "twig":
		var path := [Vector3(-0.16, 0.012, 0.0), Vector3(-0.03, 0.022, 0.02), Vector3(0.09, 0.014, -0.015), Vector3(0.18, 0.02, 0.03)]
		for i in path.size() - 1:
			var a: Vector3 = path[i]
			var b: Vector3 = path[i + 1]
			var w := 0.009 * (1.0 - 0.2 * i)
			var offs := [Vector3(0, w, 0), Vector3(0, -w * 0.5, w), Vector3(0, -w * 0.5, -w)]
			for k in 3:
				var o0: Vector3 = offs[k]
				var o1: Vector3 = offs[(k + 1) % 3]
				_tri(st, a + o0, b + o0, b + o1, 0.0)
				_tri(st, a + o0, b + o1, a + o1, 0.0)
	elif kind == "litter":
		for l in 3:
			var a := TAU * l / 3.0 + 0.5
			var c := Vector3(cos(a) * 0.07, 0.006 + 0.004 * l, sin(a) * 0.07)
			var d := Vector3(cos(a + 1.1), 0.0, sin(a + 1.1))
			var sdir := Vector3(-d.z, 0.0, d.x)
			var tip := c + d * 0.06 + Vector3(0, 0.012, 0)
			var tail := c - d * 0.06
			_tri(st, tail, c + sdir * 0.028, tip, 0.0)
			_tri(st, tail, tip, c - sdir * 0.028, 0.0)
	else:
		var top := Vector3(0.01, 0.2, 0.0)
		for k in 3:
			var a := TAU * k / 3.0
			var a2 := TAU * (k + 1) / 3.0
			var p0 := Vector3(cos(a) * 0.004, 0.0, sin(a) * 0.004)
			var p1 := Vector3(cos(a2) * 0.004, 0.0, sin(a2) * 0.004)
			_tri(st, p0, p1, top, 0.0)
		for k in 5:
			var a := TAU * k / 5.0
			var d := Vector3(cos(a), 0.25, sin(a)).normalized()
			var sdir := Vector3(-d.z, 0.0, d.x).normalized()
			_tri(st, top, top + d * 0.035 + sdir * 0.014, top + d * 0.05, 1.0)
			_tri(st, top, top + d * 0.05, top + d * 0.035 - sdir * 0.014, 1.0)
	st.generate_normals()
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, petal: float) -> void:
	for v in [a, b, c]:
		st.set_color(Color(petal, 0.0, 0.0))
		st.add_vertex(v)


static func _make_mmi(nm: String, mesh: ArrayMesh, mat: ShaderMaterial) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = false
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 0
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visible = false
	return mmi


# Builds an arched 3D multi-blade grass tuft (n_blades * 3 triangles) with proper ribbon cross-normals and UV.y = 0..1
static func _build_clump_mesh(n_blades: int, base_h: float, half_w: float, spread_r: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	for b in n_blades:
		var ang := (float(b) + 0.37 * float((b * 5) % 7)) / float(n_blades) * TAU
		var ca := cos(ang)
		var sa := sin(ang)
		var dir := Vector3(ca, 0.0, sa)
		var side := Vector3(-sa, 0.0, ca)

		var r0 := spread_r * (0.25 + 0.75 * fmod(float(b) * 0.618034, 1.0))
		var h := base_h * (0.74 + 0.52 * fmod(float(b) * 0.381966 + 0.21, 1.0))
		var arch := h * (0.26 + 0.24 * fmod(float(b) * 0.754877, 1.0))
		var hw0 := half_w * (0.85 + 0.30 * float(b & 1))
		var hw1 := hw0 * 0.58

		var base_p := dir * r0 + Vector3(0.0, -0.025, 0.0)
		var mid_p := base_p + dir * (arch * 0.38) + Vector3(0.0, h * 0.54, 0.0)
		var tip_p := base_p + dir * arch + Vector3(0.0, h, 0.0)

		var t0 := (mid_p - base_p).normalized()
		var t1 := (tip_p - mid_p).normalized()
		var n0 := side.cross(t0).normalized()
		var n1 := side.cross(t1).normalized()
		if n0.y < 0.0:
			n0 = -n0
		if n1.y < 0.0:
			n1 = -n1

		var v0 := verts.size()
		verts.append(base_p - side * hw0)
		verts.append(base_p + side * hw0)
		verts.append(mid_p - side * hw1)
		verts.append(mid_p + side * hw1)
		verts.append(tip_p)

		norms.append((n0 - side * 0.22).normalized())
		norms.append((n0 + side * 0.22).normalized())
		norms.append((n1 - side * 0.18).normalized())
		norms.append((n1 + side * 0.18).normalized())
		norms.append((n1 + Vector3(0.0, 0.35, 0.0)).normalized())

		uvs.append(Vector2(0.0, 0.0))
		uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.15, 0.54))
		uvs.append(Vector2(0.85, 0.54))
		uvs.append(Vector2(0.5, 1.0))

		indices.append_array([
			v0, v0 + 1, v0 + 2,
			v0 + 1, v0 + 3, v0 + 2,
			v0 + 2, v0 + 3, v0 + 4,
		])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _build_plume_mesh(w: float, h: float) -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var hw := w * 0.5
	for q in 2:
		var ang := float(q) * (PI * 0.5) + 0.32
		var side := Vector3(cos(ang), 0.0, sin(ang)) * hw
		var nrm := Vector3(-sin(ang), 0.35, cos(ang)).normalized()
		var v0 := verts.size()
		verts.append(Vector3(-side.x, -0.03, -side.z))
		verts.append(Vector3(side.x, -0.03, side.z))
		verts.append(Vector3(-side.x, h, -side.z))
		verts.append(Vector3(side.x, h, side.z))
		for _k in 4:
			norms.append(nrm)
		uvs.append(Vector2(0.0, 0.0))
		uvs.append(Vector2(1.0, 0.0))
		uvs.append(Vector2(0.0, 1.0))
		uvs.append(Vector2(1.0, 1.0))
		indices.append_array([v0, v0 + 1, v0 + 2, v0 + 1, v0 + 3, v0 + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = indices
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _ghash(ix: int, iz: int, salt: int) -> int:
	var h := (ix * 374761393 + iz * 668265263 + salt * 1442695041) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return h ^ (h >> 16)


static func _gu01(h: int) -> float:
	return float(h & 0xffffff) / 16777216.0


static func _gpatch(x: float, z: float, cell_m: float, salt: int) -> float:
	var gx := x / cell_m
	var gz := z / cell_m
	var ix := int(floor(gx))
	var iz := int(floor(gz))
	var fx := gx - float(ix)
	var fz := gz - float(iz)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var a := _gu01(_ghash(ix, iz, salt))
	var b := _gu01(_ghash(ix + 1, iz, salt))
	var c := _gu01(_ghash(ix, iz + 1, salt))
	var d := _gu01(_ghash(ix + 1, iz + 1, salt))
	return lerpf(lerpf(a, b, fx), lerpf(c, d, fx), fz)


func sync_origin(org: Array) -> void:
	var ov := Vector3(float(org[0]), float(org[1]), float(org[2]))
	_last_origin = ov
	_near_mat.set_shader_parameter("stream_origin", ov)
	_mid_mat.set_shader_parameter("stream_origin", ov)
	_plume_mat.set_shader_parameter("stream_origin", ov)


func clear_all() -> void:
	for mmi in rings():
		if mmi != null and mmi.multimesh != null:
			mmi.multimesh.instance_count = 0
			mmi.visible = false
	last_counts = {"near": 0, "mid": 0, "plume": 0}


func update_at(stream: Node, cam_reg: Vector3, force := false) -> Dictionary:
	sync_origin(stream.origin)
	if not enabled or not stream.flora_enabled:
		clear_all()
		return last_counts
	if not force and cam_reg.distance_squared_to(_last_cam) < REBUILD_STEP_SQ:
		return last_counts

	# Skip grass when flying high (> 88 m above ground) or subterranean/indoors
	var cam_gh: float = stream.height_at(cam_reg.x, cam_reg.z)
	if is_finite(cam_gh) and (cam_reg.y - cam_gh > 88.0 or cam_reg.y - cam_gh < -2.2):
		_last_cam = cam_reg
		clear_all()
		return last_counts
	var mrm: Dictionary = stream.monastery_room_at(cam_reg, 0.35)
	if not mrm.is_empty():
		_last_cam = cam_reg
		clear_all()
		return last_counts

	var t0 := Time.get_ticks_usec()
	_last_cam = cam_reg
	var snap: Dictionary = stream.capture_flora_snapshot(Vector2(cam_reg.x, cam_reg.z), MID_R1 + 8.0, false)
	var ox := float(stream.origin[0])
	var oy := float(stream.origin[1])
	var oz := float(stream.origin[2])
	var res := build_buffers_from_snapshot(snap, cam_reg, ox, oy, oz, KratorGroundLayers.plume_tex != null, dress)
	if not dress:
		res["under_bufs"] = {}
	elif dress:
		res["under_bufs"] = _populate_under(stream, cam_reg, ox, oy, oz) if dress else {}
	res["build_ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return apply_built_result(res, stream.origin)


func _populate_under(stream: KratorWorldStream, cam_reg: Vector3, ox: float, oy: float, oz: float) -> Dictionary:
	var snap: Dictionary = stream.capture_flora_snapshot(Vector2(cam_reg.x, cam_reg.z), UNDER_R + 4.0, false)
	var gs_u := PackedFloat32Array(); gs_u.resize(11)
	return _populate_under_snap(snap, cam_reg, ox, oy, oz, gs_u)


# Thread-safe off-main-thread builder: reads only immutable/CoW arrays inside `snap` and returns PackedFloat32Arrays.
static func build_buffers_from_snapshot(snap: Dictionary, cam_reg: Vector3, ox: float, oy: float, oz: float, want_plume: bool, want_dress: bool) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var gs_scratch := PackedFloat32Array()
	gs_scratch.resize(11)
	var near_buf := PackedFloat32Array()
	var mid_buf := PackedFloat32Array()
	var plume_buf := PackedFloat32Array()
	var near_n := _populate_ring_snap(snap, cam_reg, ox, oy, oz, 0.0, NEAR_R, NEAR_STEP, 7103, 1.0, false, want_dress, gs_scratch, near_buf)
	var mid_n := _populate_ring_snap(snap, cam_reg, ox, oy, oz, MID_R0, MID_R1, MID_STEP, 7309, 1.15, false, want_dress, gs_scratch, mid_buf)
	var plume_n := 0
	if want_plume:
		plume_n = _populate_ring_snap(snap, cam_reg, ox, oy, oz, 1.5, PLUME_R, PLUME_STEP, 7517, 1.0, true, want_dress, gs_scratch, plume_buf)
	var under_bufs := _populate_under_snap(snap, cam_reg, ox, oy, oz, gs_scratch) if want_dress else {}
	return {
		"origin": [ox, oy, oz],
		"near_buf": near_buf,
		"near_n": near_n,
		"mid_buf": mid_buf,
		"mid_n": mid_n,
		"plume_buf": plume_buf,
		"plume_n": plume_n,
		"under_bufs": under_bufs,
		"build_ms": float(Time.get_ticks_usec() - t0) / 1000.0,
	}


static func _shift_buf16(buf: PackedFloat32Array, cnt: int, delta: Vector3) -> PackedFloat32Array:
	if cnt <= 0 or delta.length_squared() < 1e-5:
		return buf
	var out := buf
	for i in cnt:
		var o := i * 16
		out[o + 3] += delta.x
		out[o + 7] += delta.y
		out[o + 11] += delta.z
	return out


func apply_built_result(res: Dictionary, cur_origin: Array) -> Dictionary:
	sync_origin(cur_origin)
	if not enabled:
		clear_all()
		return last_counts
	var ro: Array = res.get("origin", cur_origin)
	var delta := Vector3(float(ro[0]) - float(cur_origin[0]), float(ro[1]) - float(cur_origin[1]), float(ro[2]) - float(cur_origin[2]))
	var near_n := int(res.get("near_n", 0))
	var mid_n := int(res.get("mid_n", 0))
	var plume_n := int(res.get("plume_n", 0))
	var near_b: PackedFloat32Array = _shift_buf16(res.get("near_buf", PackedFloat32Array()), near_n, delta)
	var mid_b: PackedFloat32Array = _shift_buf16(res.get("mid_buf", PackedFloat32Array()), mid_n, delta)
	var plume_b: PackedFloat32Array = _shift_buf16(res.get("plume_buf", PackedFloat32Array()), plume_n, delta)
	_apply_buf(near_mmi, near_b, near_n)
	_apply_buf(mid_mmi, mid_b, mid_n)
	_apply_buf(plume_mmi, plume_b, plume_n)
	var ubufs: Dictionary = res.get("under_bufs", {})
	var under_n := {}
	for kind in UNDER_KINDS:
		if ubufs.has(kind):
			var ub: PackedFloat32Array = ubufs[kind]
			var un := int(ub.size() / 16)
			_apply_buf(under[kind], _shift_buf16(ub, un, delta), un)
			under_n[kind] = un
		else:
			_apply_buf(under[kind], PackedFloat32Array(), 0)
	last_build_ms = float(res.get("build_ms", 0.0))
	last_counts = {"near": near_n, "mid": mid_n, "plume": plume_n, "ms": snappedf(last_build_ms, 0.01)}
	for kind in under_n:
		last_counts["under_" + kind] = under_n[kind]
	return last_counts


static func _apply_buf(mmi: MultiMeshInstance3D, buf: PackedFloat32Array, cnt: int) -> void:
	mmi.multimesh.instance_count = cnt
	if cnt > 0:
		mmi.multimesh.buffer = buf
	mmi.visible = cnt > 0


static func _populate_ring_snap(snap: Dictionary, cam_reg: Vector3, ox: float, oy: float, oz: float,
		r_min: float, r_max: float, step: float, salt: int, sc_mul: float, is_plume: bool, want_dress: bool,
		gs: PackedFloat32Array, out: PackedFloat32Array) -> int:
	var surfs: Array = snap["surfaces"]
	var mon_specs: Array = snap["mon_specs"]
	var built_hash: Dictionary = snap["built_hash"]
	var road_hash: Dictionary = snap["road_hash"]
	var srgb_lut: PackedFloat32Array = snap["srgb_lut"]
	var r_min2 := r_min * r_min
	var r_max2 := r_max * r_max
	var ix0 := int(floor((cam_reg.x - r_max) / step))
	var ix1 := int(floor((cam_reg.x + r_max) / step))
	var iz0 := int(floor((cam_reg.z - r_max) / step))
	var iz1 := int(floor((cam_reg.z + r_max) / step))
	var cnt := 0

	for iz in range(iz0, iz1 + 1):
		for ix in range(ix0, ix1 + 1):
			var h0 := _ghash(ix, iz, salt)
			var rx := (float(ix) + 0.12 + 0.76 * _gu01(h0)) * step
			var rz := (float(iz) + 0.12 + 0.76 * _gu01(_ghash(ix, iz, salt + 11))) * step
			var dx := rx - cam_reg.x
			var dz := rz - cam_reg.z
			var d2 := dx * dx + dz * dz
			if d2 < r_min2 or d2 > r_max2:
				continue

			if not KratorWorldStream.sample_grass_in_snap(surfs, srgb_lut, rx, rz, gs):
				continue
			var gy := gs[0]
			if d2 + (gy - cam_reg.y) * (gy - cam_reg.y) > r_max2:
				continue
			var rock_w := gs[7]
			var wet_w := gs[8]
			var slope := gs[9]
			var pave_w := gs[10]
			if wet_w >= 0.95 or pave_w > 0.25 or rock_w > 0.52 or slope > 0.36 or gy > 4150.0:
				continue

			# Natural clumping + ecological density fade toward rock, scree, and high snowline (seeded cell hash, never sin)
			var patch := _gpatch(rx, rz, 12.5, salt + 17)
			var dens := (1.0 - smoothstep(0.22, 0.52, rock_w)) * (1.0 - smoothstep(0.18, 0.36, slope)) * (1.0 - pave_w * 3.5)
			if gy > 3450.0:
				dens *= 1.0 - smoothstep(3450.0, 4150.0, gy)
			if is_plume:
				dens *= 0.42 * smoothstep(0.32, 0.78, patch)
			elif want_dress:   # P8: clumps, and bare patches a couple of metres across where nothing grows
				var bare := _gpatch(rx, rz, 3.4, salt + 71) * 0.65 + _gpatch(rx, rz, 1.1, salt + 73) * 0.35
				dens *= (0.72 + 0.28 * patch) * smoothstep(0.17, 0.25, bare)
			else:
				dens *= 0.72 + 0.28 * patch
			if _gu01(_ghash(ix, iz, salt + 23)) > dens:
				continue
			if not KratorWorldStream.is_clear_in_caches(rx, rz, 0.0, mon_specs, built_hash, road_hash):
				continue

			var nrm := Vector3(gs[1], gs[2], gs[3])
			var col_x := gs[4]; var col_y := gs[5]; var col_z := gs[6]
			var yaw := _gu01(_ghash(ix, iz, salt + 37)) * TAU
			var u_sc := _gu01(_ghash(ix, iz, salt + 43))
			var lush_k := (1.0 + 0.26 * clampf(wet_w, 0.0, 0.7)) * (1.0 - 0.30 * smoothstep(2600.0, 3600.0, gy))
			var sc := (0.74 + 0.58 * u_sc) * sc_mul * lush_k * (0.65 + 0.45 * patch)

			var up := Vector3.UP.lerp(nrm, 0.48).normalized()
			var fwd0 := Vector3(sin(yaw), 0.0, cos(yaw))
			var rgt := up.cross(fwd0)
			rgt = Vector3.RIGHT if rgt.length_squared() < 1e-5 else rgt.normalized()
			var fwd := rgt.cross(up).normalized()
			rgt *= sc
			up *= sc
			fwd *= sc

			# Ecological mode: 0=valley lush, 1=moist sedge, 2=High Rift steppe tussock, 3=alpine turf
			var eco := 0
			if gy > 3120.0:
				eco = 3
			elif rx > -45000.0:
				eco = 2
			elif wet_w > 0.32:
				eco = 1
			var phase := clampf(_gu01(_ghash(ix, iz, salt + 59)), 0.002, 0.996)
			var packed_a := float(eco) * 4.0 + phase

			var px := rx - ox
			var py := gy - oy
			var pz := rz - oz
			out.append(rgt.x); out.append(up.x); out.append(fwd.x); out.append(px)
			out.append(rgt.y); out.append(up.y); out.append(fwd.y); out.append(py)
			out.append(rgt.z); out.append(up.z); out.append(fwd.z); out.append(pz)
			out.append(col_x); out.append(col_y); out.append(col_z); out.append(packed_a)
			cnt += 1
	return cnt


# P7: what lies underfoot within UNDER_R of the camera (off-thread safe, O(1) Array append per item).
static func _populate_under_snap(snap: Dictionary, cam_reg: Vector3, ox: float, oy: float, oz: float, gs: PackedFloat32Array) -> Dictionary:
	var surfs: Array = snap["surfaces"]
	var mon_specs: Array = snap["mon_specs"]
	var built_hash: Dictionary = snap["built_hash"]
	var road_hash: Dictionary = snap["road_hash"]
	var srgb_lut: PackedFloat32Array = snap["srgb_lut"]
	var lists := {}   # kind -> Array (reference type, converted once to PackedFloat32Array)
	var r2 := UNDER_R * UNDER_R
	var ix0 := int(floor((cam_reg.x - UNDER_R) / UNDER_STEP))
	var ix1 := int(floor((cam_reg.x + UNDER_R) / UNDER_STEP))
	var iz0 := int(floor((cam_reg.z - UNDER_R) / UNDER_STEP))
	var iz1 := int(floor((cam_reg.z + UNDER_R) / UNDER_STEP))
	const PAL := [Vector3(0.85, 0.80, 0.30), Vector3(0.80, 0.82, 0.86), Vector3(0.62, 0.30, 0.62), Vector3(0.85, 0.42, 0.36)]
	for iz in range(iz0, iz1 + 1):
		for ix in range(ix0, ix1 + 1):
			var h := KRand.cell(5311, ix, iz)
			var u0 := KRand.unit(h)
			if u0 > 0.5:
				continue
			var u1 := KRand.unit(KRand.mix32(h + 1))
			var u2 := KRand.unit(KRand.mix32(h + 2))
			var u3 := KRand.unit(KRand.mix32(h + 3))
			var rx := (float(ix) + 0.1 + 0.8 * u1) * UNDER_STEP
			var rz := (float(iz) + 0.1 + 0.8 * u2) * UNDER_STEP
			var dx := rx - cam_reg.x
			var dz := rz - cam_reg.z
			if dx * dx + dz * dz > r2:
				continue
			if not KratorWorldStream.sample_grass_in_snap(surfs, srgb_lut, rx, rz, gs):
				continue
			if gs[8] >= 0.92 or gs[10] > 0.25 or gs[9] > 0.45:
				continue
			var rock := gs[7]
			if gs[8] > 0.35 and rock < 0.25:
				continue
			if not KratorWorldStream.is_clear_in_caches(rx, rz, 0.15, mon_specs, built_hash, road_hash):
				continue
			var lush := _gpatch(rx, rz, 12.5, 7103 + 17)
			var kind := "litter"
			if u3 < 0.12 + 0.55 * rock:
				kind = "stone"
			elif u3 > 0.86 and lush > 0.55 and rock < 0.3:
				kind = "flower"
			elif u3 > 0.62:
				kind = "twig"
			var col := Vector3(gs[4], gs[5], gs[6])
			var tint := col * (0.80 + 0.28 * u1)
			if kind == "twig":
				tint = Vector3(0.20, 0.15, 0.10) * (0.7 + 0.5 * u1)
			elif kind == "litter":
				tint = Vector3(0.30, 0.22, 0.10).lerp(Vector3(0.20, 0.24, 0.08), u1)
			elif kind == "flower":
				tint = PAL[int(u1 * 3.999)]
			var nrm := Vector3(gs[1], gs[2], gs[3])
			var yaw := u2 * TAU
			var sc := (0.44 + 0.52 * u1 * u1) if kind == "stone" else (0.85 + 0.95 * u1 * u1)
			var y_sink := -0.016 * sc if kind == "stone" else 0.0
			var up := Vector3.UP.lerp(nrm, 0.92 if kind != "flower" else 0.3).normalized()
			var fwd0 := Vector3(sin(yaw), 0.0, cos(yaw))
			var rgt := up.cross(fwd0)
			rgt = Vector3.RIGHT if rgt.length_squared() < 1e-5 else rgt.normalized()
			var fwd := rgt.cross(up).normalized()
			var arr: Array
			if lists.has(kind):
				arr = lists[kind]
			else:
				arr = []
				lists[kind] = arr
			arr.append(rgt.x * sc); arr.append(up.x * sc); arr.append(fwd.x * sc); arr.append(rx - ox)
			arr.append(rgt.y * sc); arr.append(up.y * sc); arr.append(fwd.y * sc); arr.append(gs[0] + y_sink - oy)
			arr.append(rgt.z * sc); arr.append(up.z * sc); arr.append(fwd.z * sc); arr.append(rz - oz)
			arr.append(tint.x); arr.append(tint.y); arr.append(tint.z); arr.append(u3)
	var out := {}
	for kind in lists:
		out[kind] = PackedFloat32Array(lists[kind] as Array)
	return out
