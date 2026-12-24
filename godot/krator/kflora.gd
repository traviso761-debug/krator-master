class_name KratorFlora
extends RefCounted
## Phase 4 Production Flora Canopy Dome Normals, Rim-SSS & Sliding Viscoelastic TrampleField
## (`godot/krator/kflora.gd`).
##   1. `compute_crown_dome_params` & `apply_crown_dome_uniforms`: Auto-measures any tree leaf-crown mesh
##      to bind `crown_c` (centroid + dome blend), `crown_b` (foot_y, top_y, radius, inner_shade), and
##      `dream_k` (sun-facing grazing Rim-SSS sheen) on `res://shaders/foliage.gdshader` without asset re-export.
##   2. `TrampleField`: Sliding world/region-space `64x64` viscoelastic depression + radial push field
##      (`R = depression`, `G/B = push_xz * 0.5 + 0.5`) that bends 3D meadow grass & understory plumes away
##      from moving walkers, mounts, and beasts with cell-shift persistence and gradual spring recovery.


static func compute_crown_dome_params(crown_mesh: Mesh, dome_blend := 0.72, shade_depth := 0.44) -> Dictionary:
	if crown_mesh == null or crown_mesh.get_surface_count() == 0:
		return {
			"crown_c": Vector4(0.0, 3.0, 0.0, dome_blend),
			"crown_b": Vector4(1.2, 5.2, 2.2, shade_depth),
		}
	var sum := Vector3.ZERO
	var count := 0
	var y_min := INF
	var y_max := -INF
	var pts := PackedVector3Array()
	for si in range(crown_mesh.get_surface_count()):
		var arr := crown_mesh.surface_get_arrays(si)
		if arr.size() <= Mesh.ARRAY_VERTEX or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var step_i := maxi(1, v.size() / 512)
		var vi := 0
		while vi < v.size():
			var p: Vector3 = v[vi]
			sum += p
			count += 1
			y_min = minf(y_min, p.y)
			y_max = maxf(y_max, p.y)
			pts.append(p)
			vi += step_i
	if count == 0:
		return {
			"crown_c": Vector4(0.0, 3.0, 0.0, dome_blend),
			"crown_b": Vector4(1.2, 5.2, 2.2, shade_depth),
		}
	var ctr := sum / float(count)
	var max_r2 := 0.25
	for p2: Vector3 in pts:
		var dx := p2.x - ctr.x
		var dz := p2.z - ctr.z
		max_r2 = maxf(max_r2, dx * dx + dz * dz)
	var rad := sqrt(max_r2)
	return {
		"crown_c": Vector4(ctr.x, ctr.y, ctr.z, dome_blend),
		"crown_b": Vector4(y_min, maxf(y_max, y_min + 0.25), maxf(rad, 0.35), shade_depth),
	}


static func is_foliage_crown_material(mat: Material) -> bool:
	if not (mat is ShaderMaterial):
		return false
	var sm := mat as ShaderMaterial
	if sm.shader == null:
		return false
	return sm.shader.resource_path.ends_with("foliage.gdshader")


static func apply_crown_dome_uniforms(crown_mesh: Mesh, mat: ShaderMaterial, dome_blend := 0.72, shade_depth := 0.44, rim_dream_k := 0.28) -> Dictionary:
	var cp := compute_crown_dome_params(crown_mesh, dome_blend, shade_depth)
	if mat != null:
		mat.set_shader_parameter("crown_c", cp["crown_c"])
		mat.set_shader_parameter("crown_b", cp["crown_b"])
		var cur_dk = mat.get_shader_parameter("dream_k")
		if cur_dk == null or float(cur_dk) <= 0.001:
			mat.set_shader_parameter("dream_k", rim_dream_k)
	return cp


## The feeder (krator/ktrample_feed.gd): the nodes of group `k_trampler` handed to a field a few times a second.
const TrampleFeed := preload("res://krator/ktrample_feed.gd")
const TRAMPLE_FEED_NAME := "KTrampleFeed"


## the feeder under `host` (one a host; made on first asking). The host must be, or come to be, in the tree.
static func trample_feed(host: Node) -> Node:
	var f := host.get_node_or_null(TRAMPLE_FEED_NAME)
	if f == null:
		f = TrampleFeed.new()
		f.name = TRAMPLE_FEED_NAME
		host.add_child(f)
	return f


## One line for a lawn builder that draws `grass_sward.gdshader` on its own materials: a field `size_m` to a side bound to
## `mats`, fed from the group `k_trampler` by a feeder under `host`. null (and nothing made) where the look has trampling
## off (KratorWorldGrass.trample_enabled: the legacy tier, --no-trample). `offset_fn`: a Callable returning the Vector3 to
## add to a world point to reach the frame the materials' `reg_pos` is in (a floating origin); none: world metres.
static func attach_trample(host: Node, mats: Array, size_m := 24.0, offset_fn := Callable()) -> TrampleField:
	if host == null or not KratorWorldGrass.trample_enabled:
		return null
	var field := TrampleField.new(Vector2.ZERO, size_m, 64)
	for m in mats:
		if m is ShaderMaterial:
			field.bind_material(m as ShaderMaterial)
	trample_feed(host).call("add_field", field, offset_fn)
	return field


## Sliding `64x64` viscoelastic grass/understory trampling field (`FORMAT_RGBA8`).
class TrampleField extends RefCounted:
	var res: int = 64
	var world_size_m: float = 24.0
	var center_xz: Vector2 = Vector2.ZERO
	var bend_dist_m: float = 0.56
	var recovery_rate: float = 0.38
	var _has_center: bool = false
	var _dep := PackedFloat32Array()
	var _dx := PackedFloat32Array()
	var _dz := PackedFloat32Array()
	var _tmp_dep := PackedFloat32Array()
	var _tmp_dx := PackedFloat32Array()
	var _tmp_dz := PackedFloat32Array()
	var image: Image = null
	var texture: ImageTexture = null
	var bound_materials: Array[ShaderMaterial] = []

	func _init(p_center := Vector2.ZERO, p_size_m := 24.0, p_res := 64) -> void:
		res = maxi(16, p_res)
		world_size_m = maxf(4.0, p_size_m)
		center_xz = p_center
		var n := res * res
		_dep.resize(n)
		_dx.resize(n)
		_dz.resize(n)
		_tmp_dep.resize(n)
		_tmp_dx.resize(n)
		_tmp_dz.resize(n)
		image = Image.create(res, res, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.0, 0.5, 0.5, 1.0))
		texture = ImageTexture.create_from_image(image)

	func bind_material(mat: ShaderMaterial) -> void:
		if mat == null:
			return
		if not bound_materials.has(mat):
			bound_materials.append(mat)
		mat.set_shader_parameter("trample_tex", texture)
		mat.set_shader_parameter("trample_box", box_uniform(true))

	func box_uniform(active := true) -> Vector4:
		return Vector4(center_xz.x, center_xz.y, 1.0 / world_size_m, bend_dist_m if active else 0.0)

	func recenter(new_center_xz: Vector2) -> void:
		if not _has_center:
			center_xz = new_center_xz
			_has_center = true
			return
		var cell_m := world_size_m / float(res)
		var shift_x := int(round((new_center_xz.x - center_xz.x) / cell_m))
		var shift_z := int(round((new_center_xz.y - center_xz.y) / cell_m))
		if shift_x == 0 and shift_z == 0:
			return
		center_xz += Vector2(float(shift_x) * cell_m, float(shift_z) * cell_m)
		if abs(shift_x) >= res or abs(shift_z) >= res:
			_dep.fill(0.0)
			_dx.fill(0.0)
			_dz.fill(0.0)
			return
		_tmp_dep.fill(0.0)
		_tmp_dx.fill(0.0)
		_tmp_dz.fill(0.0)
		for iz in range(res):
			var sz := iz + shift_z
			if sz < 0 or sz >= res:
				continue
			for ix in range(res):
				var sx := ix + shift_x
				if sx < 0 or sx >= res:
					continue
				var dst_i := iz * res + ix
				var src_i := sz * res + sx
				_tmp_dep[dst_i] = _dep[src_i]
				_tmp_dx[dst_i] = _dx[src_i]
				_tmp_dz[dst_i] = _dz[src_i]
		for k in range(res * res):
			_dep[k] = _tmp_dep[k]
			_dx[k] = _tmp_dx[k]
			_dz[k] = _tmp_dz[k]

	func stamp_agent(pos_xz: Vector2, move_dir_xz := Vector2.ZERO, radius_m := 0.80, strength := 0.95) -> int:
		if not _has_center:
			center_xz = pos_xz
			_has_center = true
		var cell_m := world_size_m / float(res)
		var uv := (pos_xz - center_xz) / world_size_m + Vector2(0.5, 0.5)
		var cx := int(round(uv.x * float(res - 1)))
		var cz := int(round(uv.y * float(res - 1)))
		var r_px := maxi(1, int(ceil(radius_m / cell_m)))
		var mv_n := move_dir_xz.normalized() if move_dir_xz.length_squared() > 1e-5 else Vector2.ZERO
		var touched := 0
		for dz_i in range(-r_px, r_px + 1):
			var iz := cz + dz_i
			if iz < 0 or iz >= res:
				continue
			for dx_i in range(-r_px, r_px + 1):
				var ix := cx + dx_i
				if ix < 0 or ix >= res:
					continue
				var off := Vector2(float(dx_i), float(dz_i)) * cell_m
				var d := off.length()
				if d > radius_m:
					continue
				var falloff := 1.0 - (d / maxf(radius_m, 1e-3))
				var imp := clampf(falloff * falloff * (3.0 - 2.0 * falloff) * strength, 0.0, 1.0)
				var idx := iz * res + ix
				if imp > _dep[idx] * 0.65:
					var radial := off.normalized() if d > 1e-3 else (mv_n if mv_n.length_squared() > 0.1 else Vector2(1.0, 0.0))
					var push := (radial * 0.74 + mv_n * 0.42).normalized()
					var blend := clampf(imp / maxf(_dep[idx] + imp, 1e-4), 0.15, 1.0)
					_dep[idx] = clampf(maxf(_dep[idx], imp), 0.0, 1.0)
					_dx[idx] = lerpf(_dx[idx], push.x, blend)
					_dz[idx] = lerpf(_dz[idx], push.y, blend)
					touched += 1
		return touched

	func step(p_center_xz: Vector2, agents: Array, dt: float) -> Vector4:
		recenter(p_center_xz)
		for a in agents:
			if a is Dictionary:
				var p: Vector2 = a.get("pos_xz", p_center_xz)
				var v: Vector2 = a.get("vel_xz", Vector2.ZERO)
				var r := float(a.get("radius", 0.80))
				var s := float(a.get("strength", 0.95))
				stamp_agent(p, v, r, s)
			elif a is Vector2:
				stamp_agent(a as Vector2)
			elif a is Vector3:
				var v3 := a as Vector3
				stamp_agent(Vector2(v3.x, v3.z))
		step_and_upload(dt)
		return box_uniform(true)

	func step_and_upload(dt: float) -> void:
		var keep := exp(-maxf(dt, 0.0) * recovery_rate)
		var raw := PackedByteArray()
		raw.resize(res * res * 4)
		for i in range(res * res):
			var d := _dep[i] * keep
			if d < 0.003:
				d = 0.0
			_dep[i] = d
			var o := i * 4
			raw[o] = clampi(int(round(d * 255.0)), 0, 255)
			raw[o + 1] = clampi(int(round((_dx[i] * 0.5 + 0.5) * 255.0)), 0, 255)
			raw[o + 2] = clampi(int(round((_dz[i] * 0.5 + 0.5) * 255.0)), 0, 255)
			raw[o + 3] = 255
		image.set_data(res, res, false, Image.FORMAT_RGBA8, raw)
		texture.update(image)
		var box := box_uniform(true)
		for m: ShaderMaterial in bound_materials:
			if m != null:
				m.set_shader_parameter("trample_tex", texture)
				m.set_shader_parameter("trample_box", box)

	func max_depression() -> float:
		var m := 0.0
		for v: float in _dep:
			m = maxf(m, v)
		return m
