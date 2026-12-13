class_name KProtoFlora
extends RefCounted
## Prototype Module 3: Flora Canopy Dome Normals, Chlorophyll BACKLIGHT & Viscoelastic Trampling
## (`godot/krator/proto/kproto_flora.gd`).
## Provides:
##   1. `compute_crown_params(crown_mesh)` & `apply_crown_params(mat, crown_mesh)`: Auto-measures any tree crown mesh
##      to bind `crown_c` (centroid + dome blend) and `crown_b` (foot_y, top_y, radius, inner_shade) on `foliage.gdshader`
##      or `foliage_trample.gdshader` without manual species tuning.
##   2. `TrampleField`: World-space 128x128 viscoelastic depression + push-vector field (`R = depression`, `G/B = dir`)
##      that bends 3D meadow grass & understory ferns away from moving walkers, carts, and beasts with gradual recovery.
##   3. `build_hero_tree` & `build_meadow_sward`: Coupled 3D bark trunk + botanical leaf-spray crown (`biomes/xanadu/tex`)
##      and 3-segment curved grass blade `MultiMeshInstance3D` builders for A/B testing & impostor baking.

const FOLIAGE_TRAMPLE_SHADER := preload("res://shaders/proto/foliage_trample.gdshader")


## Auto-measures `crown_mesh` vertices across all surfaces to compute `crown_c` and `crown_b` uniforms.
static func compute_crown_params(crown_mesh: Mesh, dome_blend := 0.82, shade_depth := 0.46) -> Dictionary:
	if crown_mesh == null or crown_mesh.get_surface_count() == 0:
		return {"crown_c": Vector4(0.0, 3.0, 0.0, dome_blend), "crown_b": Vector4(1.2, 5.2, 2.2, shade_depth)}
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
		for p: Vector3 in v:
			sum += p
			count += 1
			y_min = minf(y_min, p.y)
			y_max = maxf(y_max, p.y)
			pts.append(p)
	if count == 0:
		return {"crown_c": Vector4(0.0, 3.0, 0.0, dome_blend), "crown_b": Vector4(1.2, 5.2, 2.2, shade_depth)}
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


static func apply_crown_params(mat: ShaderMaterial, crown_mesh: Mesh, dome_blend := 0.82, shade_depth := 0.46) -> Dictionary:
	var cp := compute_crown_params(crown_mesh, dome_blend, shade_depth)
	if mat != null:
		mat.set_shader_parameter("crown_c", cp["crown_c"])
		mat.set_shader_parameter("crown_b", cp["crown_b"])
	return cp


## Viscoelastic world-space foliage trampling ring buffer (`128x128`, `FORMAT_RGBA8`).
class TrampleField extends RefCounted:
	var res: int = 128
	var world_size_m: float = 24.0
	var center_xz: Vector2 = Vector2.ZERO
	var bend_dist_m: float = 0.58
	var recovery_rate: float = 0.22
	var _dep := PackedFloat32Array()
	var _dx := PackedFloat32Array()
	var _dz := PackedFloat32Array()
	var image: Image = null
	var texture: ImageTexture = null
	var bound_materials: Array[ShaderMaterial] = []

	func _init(p_center := Vector2.ZERO, p_size_m := 24.0, p_res := 128) -> void:
		res = maxi(32, p_res)
		world_size_m = maxf(4.0, p_size_m)
		center_xz = p_center
		var n := res * res
		_dep.resize(n)
		_dx.resize(n)
		_dz.resize(n)
		image = Image.create(res, res, false, Image.FORMAT_RGBA8)
		image.fill(Color(0.0, 0.5, 0.5, 1.0))
		texture = ImageTexture.create_from_image(image)

	func bind_material(mat: ShaderMaterial) -> void:
		if mat == null:
			return
		if not bound_materials.has(mat):
			bound_materials.append(mat)
		mat.set_shader_parameter("trample_tex", texture)
		mat.set_shader_parameter("trample_box", Vector4(center_xz.x, center_xz.y, 1.0 / world_size_m, bend_dist_m))

	func stamp_agent(pos_xz: Vector2, move_dir_xz: Vector2, radius_m := 0.78, strength := 0.95) -> int:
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
					var push := (radial * 0.72 + mv_n * 0.45).normalized()
					var blend := clampf(imp / maxf(_dep[idx] + imp, 1e-4), 0.15, 1.0)
					_dep[idx] = clampf(maxf(_dep[idx], imp), 0.0, 1.0)
					_dx[idx] = lerpf(_dx[idx], push.x, blend)
					_dz[idx] = lerpf(_dz[idx], push.y, blend)
					touched += 1
		return touched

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
		var box := Vector4(center_xz.x, center_xz.y, 1.0 / world_size_m, bend_dist_m)
		for m: ShaderMaterial in bound_materials:
			if m != null:
				m.set_shader_parameter("trample_box", box)

	func max_depression() -> float:
		var m := 0.0
		for v: float in _dep:
			m = maxf(m, v)
		return m


## Builds a rich procedural coupled 3D tree (`trunk_mesh` + `crown_mesh` + `bark_image` + `leaf_image`) using Xanadu's
## real botanical bark & broadleaf PBR textures (`biomes/xanadu/tex/bark0.albedo.webp`, `broad.albedo.webp`), with
## root buttresses, tapered primary/secondary boughs, and multi-angle botanical leaf-spray clusters.
static func build_hero_tree_assets(repo_root: String, seed_val := 42, height_m := 6.8) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val

	var xa_tex := repo_root + "/biomes/xanadu/tex/"
	var bark_img := KProtoArch._load_img_safe(xa_tex + "bark0.albedo.webp", Color(0.36, 0.27, 0.19), 256)
	var leaf_img := _load_or_build_leaf_card(xa_tex + "broad.albedo.webp", 256)

	# Derive bark normal map from bark luminance relief so trunk has real PBR bark fissures
	var bark_nrm := _height_to_normal_image(bark_img, 2.4)
	bark_img.generate_mipmaps()
	bark_nrm.generate_mipmaps()
	leaf_img.generate_mipmaps()

	var bark_mat := StandardMaterial3D.new()
	bark_mat.albedo_texture = ImageTexture.create_from_image(bark_img)
	bark_mat.albedo_color = Color(0.76, 0.66, 0.54)
	bark_mat.normal_enabled = true
	bark_mat.normal_texture = ImageTexture.create_from_image(bark_nrm)
	bark_mat.normal_scale = 1.15
	bark_mat.roughness = 0.88
	bark_mat.uv1_scale = Vector3(1.0, 2.2, 1.0)

	# 1. Multi-limb Trunk & Boughs (`trunk_mesh`, strict Vulkan CW winding)
	var st_bark := SurfaceTool.new()
	st_bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_bark.set_material(bark_mat)

	var trunk_top := Vector3(rng.randf_range(-0.18, 0.18), height_m * 0.46, rng.randf_range(-0.18, 0.18))
	_emit_tapered_limb(st_bark, Vector3.ZERO, trunk_top, 0.36, 0.21, 10, 5, true)

	var branch_tips: Array[Vector3] = []
	var n_boughs := 7
	for bi in range(n_boughs):
		var az := (TAU * float(bi) / float(n_boughs)) + rng.randf_range(-0.22, 0.22)
		var t_fork := lerpf(0.62, 0.98, float(bi % 3) / 2.0)
		var fork_p := trunk_top * t_fork
		var reach := height_m * rng.randf_range(0.32, 0.44)
		var rise := height_m * rng.randf_range(0.24, 0.42)
		var b_end := fork_p + Vector3(cos(az) * reach, rise, sin(az) * reach)
		_emit_tapered_limb(st_bark, fork_p - Vector3(0.0, 0.12, 0.0), b_end, 0.16, 0.065, 7, 3, false)
		branch_tips.append(b_end)

		# Secondary sub-branches
		for s in range(2):
			var saz := az + (-0.52 if s == 0 else 0.52) + rng.randf_range(-0.14, 0.14)
			var mid_p := fork_p.lerp(b_end, 0.58)
			var sub_end := mid_p + Vector3(cos(saz) * reach * 0.55, rise * rng.randf_range(0.35, 0.65), sin(saz) * reach * 0.55)
			_emit_tapered_limb(st_bark, mid_p, sub_end, 0.085, 0.032, 5, 2, false)
			branch_tips.append(sub_end)

	# Upper leader bough to crown apex
	var apex_tip := trunk_top + Vector3(0.0, height_m * 0.44, 0.0)
	_emit_tapered_limb(st_bark, trunk_top - Vector3(0.0, 0.1, 0.0), apex_tip, 0.15, 0.045, 6, 3, false)
	branch_tips.append(apex_tip)

	st_bark.generate_tangents()
	var trunk_mesh := st_bark.commit()

	# 2. Botanical Leaf-Spray Crown (`crown_mesh`: crossed + umbrella-pitched cards round each branch tip)
	var st_crown := SurfaceTool.new()
	st_crown.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crown_center_est := Vector3(0.0, height_m * 0.66, 0.0)

	for tip: Vector3 in branch_tips:
		var cards_per_tip := 9
		for ci in range(cards_per_tip):
			var ang := TAU * float(ci) / float(cards_per_tip) + rng.randf_range(-0.25, 0.25)
			var rad_off := rng.randf_range(0.22, 0.88)
			var dy := rng.randf_range(-0.28, 0.62)
			var c_pos := tip + Vector3(cos(ang) * rad_off, dy, sin(ang) * rad_off)
			var out_dir := (c_pos - crown_center_est).normalized()
			var card_sz := rng.randf_range(1.05, 1.52)
			# Vary leaf hue slightly per cluster (young yellow-green shoots at top/outer shell, deeper green inside)
			var shell_t := clampf((c_pos.y - height_m * 0.35) / (height_m * 0.62), 0.0, 1.0)
			var tint := Color(
				lerpf(0.72, 1.06, shell_t) * rng.randf_range(0.92, 1.08),
				lerpf(0.80, 1.08, shell_t) * rng.randf_range(0.94, 1.06),
				lerpf(0.66, 0.92, shell_t),
				1.0
			)
			_emit_pitched_leaf_card(st_crown, c_pos, out_dir, card_sz, rng.randf_range(0.0, TAU), tint)

	var crown_mesh := st_crown.commit()
	var leaf_tex := ImageTexture.create_from_image(leaf_img)

	return {
		"trunk_mesh": trunk_mesh,
		"crown_mesh": crown_mesh,
		"bark_material": bark_mat,
		"bark_image": bark_img,
		"leaf_image": leaf_img,
		"leaf_texture": leaf_tex,
		"crown_params": compute_crown_params(crown_mesh),
	}


static func make_foliage_material(leaf_tex: Texture2D, crown_mesh: Mesh, flat_baseline := false, is_ground := false) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = FOLIAGE_TRAMPLE_SHADER
	sm.set_shader_parameter("albedo_tex", leaf_tex)
	sm.set_shader_parameter("colour", Vector3(0.30, 0.44, 0.16) if is_ground else Vector3(0.34, 0.48, 0.18))
	sm.set_shader_parameter("alpha_test", 0.34)
	sm.set_shader_parameter("sway_a", 0.09 if is_ground else 0.065)
	sm.set_shader_parameter("back_light", 0.0 if flat_baseline else 0.52)
	sm.set_shader_parameter("is_ground_foliage", is_ground)
	sm.set_shader_parameter("flat_baseline", flat_baseline)
	if crown_mesh != null and not is_ground:
		apply_crown_params(sm, crown_mesh, 0.82, 0.46)
	return sm


## Builds a 3D curved grass/meadow tuft `MultiMeshInstance3D` (3 intersecting arched 3-segment blade ribbons per tuft,
## textured with real PBR grass/blade veins + alpha cutout, zero flat untextured triangles).
static func build_meadow_sward(
	parent: Node3D,
	repo_root: String,
	origin: Vector3,
	half_extents: Vector2,
	count: int,
	flat_baseline: bool,
	seed_val := 108
) -> Dictionary:
	var blade_img := _build_grass_blade_image(128, 256)
	blade_img.generate_mipmaps()
	var blade_tex := ImageTexture.create_from_image(blade_img)
	var mat := make_foliage_material(blade_tex, null, flat_baseline, true)
	mat.set_shader_parameter("colour", Vector3(0.36, 0.50, 0.17))

	var tuft_mesh := _build_curved_tuft_mesh(mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = tuft_mesh
	mm.instance_count = count

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val
	for i in range(count):
		var px := rng.randf_range(-half_extents.x, half_extents.x)
		var pz := rng.randf_range(-half_extents.y, half_extents.y)
		var ry := rng.randf_range(0.0, TAU)
		var sc := rng.randf_range(0.78, 1.32)
		var sc_y := sc * rng.randf_range(0.85, 1.25)
		var b := Basis.from_euler(Vector3(0.0, ry, 0.0)).scaled(Vector3(sc, sc_y, sc))
		mm.set_instance_transform(i, Transform3D(b, Vector3(px, 0.0, pz)))
		var g_var := rng.randf_range(0.82, 1.18)
		var dry_var := rng.randf_range(0.0, 0.25)
		mm.set_instance_color(i, Color(lerpf(0.88, 1.20, dry_var) * g_var, g_var, lerpf(0.85, 0.68, dry_var), 1.0))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "MeadowBaseline" if flat_baseline else "MeadowTrampleProto"
	mmi.position = origin
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return {"mmi": mmi, "material": mat, "mesh": tuft_mesh, "blade_image": blade_img}


static func _emit_tapered_limb(
	st: SurfaceTool,
	p0: Vector3,
	p1: Vector3,
	r0: float,
	r1: float,
	sides: int,
	rings: int,
	flare_root: bool
) -> void:
	var axis := p1 - p0
	var len_l := axis.length()
	if len_l < 1e-3:
		return
	var fwd := axis / len_l
	var ref := Vector3.FORWARD if absf(fwd.dot(Vector3.UP)) > 0.92 else Vector3.UP
	var right := ref.cross(fwd).normalized()
	var perp := fwd.cross(right).normalized()

	for ri in range(rings):
		var t0 := float(ri) / float(rings)
		var t1 := float(ri + 1) / float(rings)
		var c0 := p0.lerp(p1, t0)
		var c1 := p0.lerp(p1, t1)
		var rad0 := lerpf(r0, r1, t0)
		var rad1 := lerpf(r0, r1, t1)
		for si in range(sides):
			var a0 := TAU * float(si) / float(sides)
			var a1 := TAU * float(si + 1) / float(sides)
			var fl00 := 1.0 + (0.32 * maxf(0.0, cos(a0 * 4.0)) * (1.0 - t0 * 3.0) if (flare_root and t0 < 0.33) else 0.0)
			var fl01 := 1.0 + (0.32 * maxf(0.0, cos(a1 * 4.0)) * (1.0 - t0 * 3.0) if (flare_root and t0 < 0.33) else 0.0)
			var fl10 := 1.0 + (0.32 * maxf(0.0, cos(a0 * 4.0)) * (1.0 - t1 * 3.0) if (flare_root and t1 < 0.33) else 0.0)
			var fl11 := 1.0 + (0.32 * maxf(0.0, cos(a1 * 4.0)) * (1.0 - t1 * 3.0) if (flare_root and t1 < 0.33) else 0.0)
			var d0 := right * cos(a0) + perp * sin(a0)
			var d1 := right * cos(a1) + perp * sin(a1)
			var v00 := c0 + d0 * (rad0 * fl00)
			var v01 := c0 + d1 * (rad0 * fl01)
			var v10 := c1 + d0 * (rad1 * fl10)
			var v11 := c1 + d1 * (rad1 * fl11)
			var u0 := float(si) / float(sides)
			var u1 := float(si + 1) / float(sides)
			KProtoArch._emit_cw_quad(st, v00, v10, v11, v01, d0, d0, d1, d1,
				Vector2(u0, t0 * len_l * 0.5), Vector2(u0, t1 * len_l * 0.5),
				Vector2(u1, t1 * len_l * 0.5), Vector2(u1, t0 * len_l * 0.5),
				Color.WHITE)


static func _emit_pitched_leaf_card(st: SurfaceTool, center: Vector3, out_dir: Vector3, sz: float, roll: float, col: Color) -> void:
	var n := (out_dir * 0.75 + Vector3.UP * 0.45).normalized()
	var ref := Vector3.RIGHT if absf(n.y) > 0.92 else Vector3.UP
	var t_ax := ref.cross(n).normalized().rotated(n, roll)
	var b_ax := n.cross(t_ax).normalized()
	var hs := sz * 0.5
	# Slight umbrella dish camber (`-n * 0.10 * hs`) so leaf clusters have 3D curvature even in silhouette
	var dish := -n * (hs * 0.14)
	var p0 := center - t_ax * hs - b_ax * hs + dish
	var p1 := center + t_ax * hs - b_ax * hs + dish
	var p2 := center + t_ax * hs + b_ax * hs + dish
	var p3 := center - t_ax * hs + b_ax * hs + dish
	KProtoArch._emit_cw_quad(st, p0, p1, p2, p3, n, n, n, n,
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), col)


static func _build_curved_tuft_mesh(mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var blades := 5
	for b in range(blades):
		var az := TAU * float(b) / float(blades) + float(b) * 0.37
		var dir := Vector3(cos(az), 0.0, sin(az))
		var side := Vector3(-dir.z, 0.0, dir.x)
		var h := 0.72 + float(b % 3) * 0.11
		var w := 0.16
		var segs := 3
		for s in range(segs):
			var t0 := float(s) / float(segs)
			var t1 := float(s + 1) / float(segs)
			var c0 := dir * (t0 * t0 * 0.26) + Vector3(0.0, t0 * h * (1.0 - t0 * 0.14), 0.0)
			var c1 := dir * (t1 * t1 * 0.26) + Vector3(0.0, t1 * h * (1.0 - t1 * 0.14), 0.0)
			var w0 := w * (1.0 - t0 * 0.45)
			var w1 := w * (1.0 - t1 * 0.45)
			var n := (-dir * 0.35 + Vector3.UP * 0.94).normalized()
			var p00 := c0 - side * w0
			var p01 := c0 + side * w0
			var p11 := c1 + side * w1
			var p10 := c1 - side * w1
			KProtoArch._emit_cw_quad(st, p00, p01, p11, p10, n, n, n, n,
				Vector2(0.0, 1.0 - t0), Vector2(1.0, 1.0 - t0), Vector2(1.0, 1.0 - t1), Vector2(0.0, 1.0 - t1),
				Color.WHITE)
	return st.commit()


static func _load_or_build_leaf_card(path: String, sz := 256) -> Image:
	if FileAccess.file_exists(path):
		var raw := FileAccess.get_file_as_bytes(path)
		if raw.size() > 256:
			var img := Image.new()
			if img.load_webp_from_buffer(raw) == OK and not img.is_empty():
				img.convert(Image.FORMAT_RGBA8)
				img.resize(sz, sz, Image.INTERPOLATE_BILINEAR)
				# Verify alpha mask exists; some `.albedo.webp` sheets store cutout by black background or alpha
				var min_a := 1.0
				for y in range(0, sz, 8):
					for x in range(0, sz, 8):
						min_a = minf(min_a, img.get_pixel(x, y).a)
				if min_a < 0.5:
					return img
	# Build crisp botanical 7-leaf twig spray with midrib veins & serrated alpha silhouette
	var out := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.35, 0.48, 0.20, 0.0))
	var leaves := [
		[Vector2(0.50, 0.86), Vector2(0.50, 0.12), 0.17],
		[Vector2(0.50, 0.72), Vector2(0.16, 0.44), 0.15],
		[Vector2(0.50, 0.72), Vector2(0.84, 0.44), 0.15],
		[Vector2(0.50, 0.52), Vector2(0.18, 0.20), 0.14],
		[Vector2(0.50, 0.52), Vector2(0.82, 0.20), 0.14],
		[Vector2(0.50, 0.82), Vector2(0.24, 0.72), 0.12],
		[Vector2(0.50, 0.82), Vector2(0.76, 0.72), 0.12],
	]
	for y in range(sz):
		var v := float(y) / float(sz)
		for x in range(sz):
			var p := Vector2(float(x) / float(sz), v)
			var best_a := 0.0
			var best_col := Color(0.55, 0.72, 0.32, 0.0)
			for lf: Array in leaves:
				var a0: Vector2 = lf[0]
				var a1: Vector2 = lf[1]
				var wid: float = lf[2]
				var ab := a1 - a0
				var len2 := maxf(ab.length_squared(), 1e-5)
				var t := clampf((p - a0).dot(ab) / len2, 0.0, 1.0)
				var perp := absf((p - (a0 + ab * t)).length())
				var prof := sin(pow(t, 0.72) * PI) * wid * (1.0 + 0.06 * sin(t * 36.0))
				if perp < prof and t > 0.02 and t < 0.99:
					var edge := clampf((prof - perp) / maxf(wid * 0.14, 0.008), 0.0, 1.0)
					var vein := exp(-perp * 55.0) * 0.22 + 0.10 * maxf(0.0, cos((t * 16.0 - perp * 22.0) * TAU))
					var lum := 0.62 + 0.24 * t + vein
					best_a = maxf(best_a, edge)
					best_col = Color(lum * 0.86, lum * 1.04, lum * 0.58, best_a)
			if best_a > 0.01:
				out.set_pixel(x, y, best_col)
	return out


static func _build_grass_blade_image(w := 128, h := 256) -> Image:
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.45, 0.62, 0.25, 0.0))
	var blades := [
		[0.20, 0.16, 0.11, 0.92],
		[0.38, 0.33, 0.13, 0.98],
		[0.54, 0.58, 0.13, 0.95],
		[0.72, 0.78, 0.12, 0.88],
		[0.86, 0.90, 0.09, 0.76],
	]
	for y in range(h):
		var v := 1.0 - float(y) / float(h) # 0 at root (bottom), 1 at tip (top)
		for x in range(w):
			var u := float(x) / float(w)
			var a_max := 0.0
			var c_out := Color(0.5, 0.68, 0.28, 0.0)
			for bl: Array in blades:
				var u_root: float = bl[0]
				var u_tip: float = bl[1]
				var bw: float = bl[2]
				var bh: float = bl[3]
				if v > bh:
					continue
				var tv := v / bh
				var cx := lerpf(u_root, u_tip, tv * tv)
				var hw := bw * 0.5 * (1.0 - pow(tv, 1.45))
				var d := absf(u - cx)
				if d < hw:
					var aa := clampf((hw - d) / 0.014, 0.0, 1.0)
					var rib := 0.82 + 0.22 * (1.0 - d / maxf(hw, 1e-4))
					var grad := lerpf(0.48, 1.12, tv) * rib
					if aa > a_max:
						a_max = aa
						c_out = Color(grad * 0.84, grad * 1.04, grad * 0.52, a_max)
			if a_max > 0.01:
				img.set_pixel(x, y, c_out)
	return img


static func _height_to_normal_image(src: Image, strength := 2.2) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var ym := (y - 1 + h) % h
		var yp := (y + 1) % h
		for x in range(w):
			var xm := (x - 1 + w) % w
			var xp := (x + 1) % w
			var lx0 := src.get_pixel(xm, y).g
			var lx1 := src.get_pixel(xp, y).g
			var ly0 := src.get_pixel(x, ym).g
			var ly1 := src.get_pixel(x, yp).g
			var n := Vector3((lx0 - lx1) * strength, (ly0 - ly1) * strength, 1.0).normalized()
			out.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	return out
