class_name KProtoImpostor
extends RefCounted
## Prototype Module 4: Runtime / Cook Hemisphere Octahedral Impostor Baker (`godot/krator/proto/kproto_impostor.gd`).
## Bakes any multi-part 3D tree or landmark (`[{mesh, image, tint_srgb, alpha_scissor, use_dome_normals, crown_c}]`)
## into an NxN Hemisphere Octahedral G-Buffer Atlas (`albedo_atlas` + `normal_depth_atlas`) + `2`-triangle quad `ArrayMesh`
## bound to `octahedral_impostor.gdshader`:
##   - Works identically in `--headless` unit tests and windowed Vulkan Forward+ (`0` frame delays, deterministic z-buffer
##     baker + 2-pass alpha edge colour dilation so mipmaps never halo).
##   - Compatible with `MultiMeshInstance3D` for rendering hundreds of distant 3D-relit trees in 1 draw call (2 tris/tree).

const IMPOSTOR_SHADER := preload("res://shaders/proto/octahedral_impostor.gdshader")


## Reconstructs unit upper-hemisphere view direction from [0..1]^2 hemi-octahedron coordinates (exact match to shader).
static func oct_hemi_decode(e01: Vector2) -> Vector3:
	var e := e01 * 2.0 - Vector2.ONE
	var v := Vector3(e.x - e.y, 0.0, e.x + e.y) * 0.5
	v.y = maxf(0.0, 1.0 - absf(v.x) - absf(v.z))
	return v.normalized()


## Exact orthonormal basis `(r_axis, u_axis)` for orthographic projection along `view_dir` (exact match to shader).
static func oct_cell_basis(view_dir: Vector3) -> Array[Vector3]:
	var up_ref := Vector3.UP if absf(view_dir.y) < 0.985 else Vector3(0.0, 0.0, -1.0)
	var r_axis := up_ref.cross(view_dir).normalized()
	var u_axis := view_dir.cross(r_axis).normalized()
	return [r_axis, u_axis]


## Bakes an `NxN` hemisphere octahedral impostor atlas from `parts`:
##   each part Dictionary: `{mesh: ArrayMesh, image: Image, tint: Color, alpha_cut: float, dome_center: Vector3, dome_k: float}`
## Returns `{albedo_tex, normal_depth_tex, quad_mesh, material, bound_center, bound_radius, bake_ms, occupied_views}`.
static func bake_octahedral(parts: Array, grid_n := 8, tile_px := 56) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var n_grid := maxi(4, grid_n)
	var t_px := maxi(24, tile_px)
	var atlas_px := n_grid * t_px

	# 1. Unpack triangles & compute tight bounding sphere over all parts
	var bmin := Vector3(INF, INF, INF)
	var bmax := Vector3(-INF, -INF, -INF)
	var tri_p0 := PackedVector3Array()
	var tri_p1 := PackedVector3Array()
	var tri_p2 := PackedVector3Array()
	var tri_n0 := PackedVector3Array()
	var tri_n1 := PackedVector3Array()
	var tri_n2 := PackedVector3Array()
	var tri_uv0 := PackedVector2Array()
	var tri_uv1 := PackedVector2Array()
	var tri_uv2 := PackedVector2Array()
	var tri_col := PackedColorArray()
	var tri_part := PackedInt32Array()

	var part_imgs: Array[Image] = []
	var part_w := PackedInt32Array()
	var part_h := PackedInt32Array()
	var part_cut := PackedFloat32Array()

	for pi in range(parts.size()):
		var pd: Dictionary = parts[pi]
		var mesh: ArrayMesh = pd["mesh"]
		var img: Image = pd.get("image")
		if img != null:
			if img.is_compressed():
				img = img.duplicate()
				img.decompress()
			if img.get_format() != Image.FORMAT_RGBA8:
				img = img.duplicate()
				img.convert(Image.FORMAT_RGBA8)
		part_imgs.append(img)
		part_w.append(img.get_width() if img != null else 1)
		part_h.append(img.get_height() if img != null else 1)
		part_cut.append(float(pd.get("alpha_cut", 0.0)))
		var tint: Color = pd.get("tint", Color.WHITE)
		var dome_c: Vector3 = pd.get("dome_center", Vector3.ZERO)
		var dome_k := float(pd.get("dome_k", 0.0))

		for si in range(mesh.get_surface_count()):
			var arr := mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			var indices: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()

			for v_p: Vector3 in verts:
				bmin = bmin.min(v_p)
				bmax = bmax.max(v_p)

			var n_tris := (indices.size() / 3) if not indices.is_empty() else (verts.size() / 3)
			for ti in range(n_tris):
				var i0 := indices[ti * 3] if not indices.is_empty() else (ti * 3)
				var i1 := indices[ti * 3 + 1] if not indices.is_empty() else (ti * 3 + 1)
				var i2 := indices[ti * 3 + 2] if not indices.is_empty() else (ti * 3 + 2)
				var p0 := verts[i0]; var p1 := verts[i1]; var p2 := verts[i2]
				var n0 := norms[i0]; var n1 := norms[i1]; var n2 := norms[i2]
				if dome_k > 0.01:
					var dn0 := (p0 - dome_c); dn0.y *= 1.25; dn0 = dn0.normalized()
					var dn1 := (p1 - dome_c); dn1.y *= 1.25; dn1 = dn1.normalized()
					var dn2 := (p2 - dome_c); dn2.y *= 1.25; dn2 = dn2.normalized()
					n0 = n0.lerp(dn0, dome_k).normalized()
					n1 = n1.lerp(dn1, dome_k).normalized()
					n2 = n2.lerp(dn2, dome_k).normalized()
				tri_p0.append(p0); tri_p1.append(p1); tri_p2.append(p2)
				tri_n0.append(n0); tri_n1.append(n1); tri_n2.append(n2)
				tri_uv0.append(uvs[i0] if i0 < uvs.size() else Vector2.ZERO)
				tri_uv1.append(uvs[i1] if i1 < uvs.size() else Vector2.ZERO)
				tri_uv2.append(uvs[i2] if i2 < uvs.size() else Vector2.ZERO)
				var vc := cols[i0] if i0 < cols.size() else Color.WHITE
				tri_col.append(Color(vc.r * tint.r, vc.g * tint.g, vc.b * tint.b, 1.0))
				tri_part.append(pi)

	var b_center := (bmin + bmax) * 0.5
	var max_r2 := 0.25
	var total_tris := tri_p0.size()
	for ti in range(total_tris):
		max_r2 = maxf(max_r2, (tri_p0[ti] - b_center).length_squared())
		max_r2 = maxf(max_r2, (tri_p1[ti] - b_center).length_squared())
		max_r2 = maxf(max_r2, (tri_p2[ti] - b_center).length_squared())
	var b_radius := sqrt(max_r2) * 1.04

	# Raw RGBA8 buffers for albedo+alpha and normal+depth atlases
	var alb_bytes := PackedByteArray()
	var nd_bytes := PackedByteArray()
	alb_bytes.resize(atlas_px * atlas_px * 4)
	nd_bytes.resize(atlas_px * atlas_px * 4)
	# Default normal_depth background: upward normal (0.5, 1.0, 0.5), far depth (1.0)
	for i in range(atlas_px * atlas_px):
		var o := i * 4
		nd_bytes[o] = 128
		nd_bytes[o + 1] = 255
		nd_bytes[o + 2] = 128
		nd_bytes[o + 3] = 255

	# Pre-extract raw bytes of part images for fast inner-loop texel fetch
	var part_raw: Array[PackedByteArray] = []
	for img: Image in part_imgs:
		part_raw.append(img.get_data() if img != null else PackedByteArray())

	var zbuf := PackedFloat32Array()
	zbuf.resize(t_px * t_px)
	var nm1 := float(n_grid - 1)
	var inv_r := 1.0 / maxf(b_radius, 1e-3)
	var half_px := float(t_px) * 0.5
	var occupied_views := 0

	# 2. Rasterize all NxN hemisphere octahedral views
	for cy in range(n_grid):
		for cx in range(n_grid):
			zbuf.fill(2.0)
			var view_dir := oct_hemi_decode(Vector2(float(cx) / nm1, float(cy) / nm1))
			var basis_ru := oct_cell_basis(view_dir)
			var r_ax := basis_ru[0]
			var u_ax := basis_ru[1]
			var tile_x0 := cx * t_px
			var tile_y0 := cy * t_px
			var tile_hits := 0

			for ti in range(total_tris):
				var q0 := tri_p0[ti] - b_center
				var q1 := tri_p1[ti] - b_center
				var q2 := tri_p2[ti] - b_center

				# Orthographic screen coordinates in [0..t_px], depth in [0..1] (0 = front towards view_dir, 1 = back)
				var sx0 := (q0.dot(r_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sy0 := (-q0.dot(u_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sz0 := clampf(0.5 - q0.dot(view_dir) * inv_r * 0.5, 0.0, 1.0)

				var sx1 := (q1.dot(r_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sy1 := (-q1.dot(u_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sz1 := clampf(0.5 - q1.dot(view_dir) * inv_r * 0.5, 0.0, 1.0)

				var sx2 := (q2.dot(r_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sy2 := (-q2.dot(u_ax) * inv_r * 0.5 + 0.5) * float(t_px)
				var sz2 := clampf(0.5 - q2.dot(view_dir) * inv_r * 0.5, 0.0, 1.0)

				var area := (sx1 - sx0) * (sy2 - sy0) - (sy1 - sy0) * (sx2 - sx0)
				if absf(area) < 1e-4:
					continue
				var inv_area := 1.0 / area

				var min_x := clampi(int(floor(minf(sx0, minf(sx1, sx2)))), 0, t_px - 1)
				var max_x := clampi(int(ceil(maxf(sx0, maxf(sx1, sx2)))), 0, t_px - 1)
				var min_y := clampi(int(floor(minf(sy0, minf(sy1, sy2)))), 0, t_px - 1)
				var max_y := clampi(int(ceil(maxf(sy0, maxf(sy1, sy2)))), 0, t_px - 1)
				if min_x > max_x or min_y > max_y:
					continue

				var pi := tri_part[ti]
				var p_raw := part_raw[pi]
				var has_raw := not p_raw.is_empty()
				var pw := part_w[pi]
				var ph := part_h[pi]
				var acut := part_cut[pi]
				var tc := tri_col[ti]
				var uv0 := tri_uv0[ti]; var uv1 := tri_uv1[ti]; var uv2 := tri_uv2[ti]
				var n0 := tri_n0[ti]; var n1 := tri_n1[ti]; var n2 := tri_n2[ti]

				for py in range(min_y, max_y + 1):
					var fy := float(py) + 0.5
					for px in range(min_x, max_x + 1):
						var fx := float(px) + 0.5
						var w0 := ((sx1 - fx) * (sy2 - fy) - (sy1 - fy) * (sx2 - fx)) * inv_area
						var w1 := ((sx2 - fx) * (sy0 - fy) - (sy2 - fy) * (sx0 - fx)) * inv_area
						var w2 := 1.0 - w0 - w1
						if w0 < -1e-4 or w1 < -1e-4 or w2 < -1e-4:
							continue
						var z_val := sz0 * w0 + sz1 * w1 + sz2 * w2
						var z_idx := py * t_px + px
						if z_val >= zbuf[z_idx]:
							continue

						var r_c := tc.r
						var g_c := tc.g
						var b_c := tc.b
						var a_c := 1.0
						if has_raw:
							var u := fposmod(uv0.x * w0 + uv1.x * w1 + uv2.x * w2, 1.0)
							var v := fposmod(uv0.y * w0 + uv1.y * w1 + uv2.y * w2, 1.0)
							var tx_i := clampi(int(u * float(pw)), 0, pw - 1)
							var ty_i := clampi(int(v * float(ph)), 0, ph - 1)
							var to := (ty_i * pw + tx_i) * 4
							a_c = float(p_raw[to + 3]) / 255.0
							if acut > 0.0 and a_c < acut:
								continue
							r_c *= float(p_raw[to]) / 255.0
							g_c *= float(p_raw[to + 1]) / 255.0
							b_c *= float(p_raw[to + 2]) / 255.0

						zbuf[z_idx] = z_val
						tile_hits += 1
						var n_interp := (n0 * w0 + n1 * w1 + n2 * w2).normalized()
						if acut <= 0.0 and n_interp.dot(view_dir) < 0.0:
							n_interp = -n_interp

						var ao := ((tile_y0 + py) * atlas_px + (tile_x0 + px)) * 4
						alb_bytes[ao] = clampi(int(round(r_c * 255.0)), 0, 255)
						alb_bytes[ao + 1] = clampi(int(round(g_c * 255.0)), 0, 255)
						alb_bytes[ao + 2] = clampi(int(round(b_c * 255.0)), 0, 255)
						alb_bytes[ao + 3] = 255

						nd_bytes[ao] = clampi(int(round((n_interp.x * 0.5 + 0.5) * 255.0)), 0, 255)
						nd_bytes[ao + 1] = clampi(int(round((n_interp.y * 0.5 + 0.5) * 255.0)), 0, 255)
						nd_bytes[ao + 2] = clampi(int(round((n_interp.z * 0.5 + 0.5) * 255.0)), 0, 255)
						nd_bytes[ao + 3] = clampi(int(round(z_val * 255.0)), 0, 255)

			if tile_hits > 0:
				occupied_views += 1

	_dilate_atlas_rgb(alb_bytes, nd_bytes, atlas_px, t_px)

	var alb_img := Image.create_from_data(atlas_px, atlas_px, false, Image.FORMAT_RGBA8, alb_bytes)
	var nd_img := Image.create_from_data(atlas_px, atlas_px, false, Image.FORMAT_RGBA8, nd_bytes)
	alb_img.generate_mipmaps()
	nd_img.generate_mipmaps()

	var alb_tex := ImageTexture.create_from_image(alb_img)
	var nd_tex := ImageTexture.create_from_image(nd_img)

	var mat := ShaderMaterial.new()
	mat.shader = IMPOSTOR_SHADER
	mat.set_shader_parameter("albedo_atlas", alb_tex)
	mat.set_shader_parameter("normal_depth_atlas", nd_tex)
	mat.set_shader_parameter("grid_n", float(n_grid))
	mat.set_shader_parameter("bound_radius", b_radius)
	mat.set_shader_parameter("bound_center", b_center)

	var quad_mesh := _build_impostor_quad_mesh(mat, b_center, b_radius)
	var bake_ms := float(Time.get_ticks_usec() - t0) / 1000.0

	return {
		"albedo_tex": alb_tex,
		"normal_depth_tex": nd_tex,
		"albedo_image": alb_img,
		"normal_depth_image": nd_img,
		"quad_mesh": quad_mesh,
		"material": mat,
		"bound_center": b_center,
		"bound_radius": b_radius,
		"grid_n": n_grid,
		"tile_px": t_px,
		"occupied_views": occupied_views,
		"bake_ms": bake_ms,
	}


## Single-copy tile-clamped 4-neighbour RGB + Normal/Depth dilation into transparent silhouette border texels.
static func _dilate_atlas_rgb(alb: PackedByteArray, nd: PackedByteArray, atlas_px: int, t_px: int) -> void:
	var src_alb := alb.duplicate()
	var src_nd := nd.duplicate()
	for y in range(atlas_px):
		var ty0 := (y / t_px) * t_px
		var ty1 := ty0 + t_px - 1
		var row_o := y * atlas_px
		for x in range(atlas_px):
			var o := (row_o + x) * 4
			if src_alb[o + 3] > 0:
				continue
			var tx0 := (x / t_px) * t_px
			var tx1 := tx0 + t_px - 1
			var sr := 0; var sg := 0; var sb := 0
			var snx := 0; var sny := 0; var snz := 0; var snd := 0
			var cnt := 0
			if x > tx0 and src_alb[o - 4 + 3] > 0:
				var no := o - 4
				sr += src_alb[no]; sg += src_alb[no + 1]; sb += src_alb[no + 2]
				snx += src_nd[no]; sny += src_nd[no + 1]; snz += src_nd[no + 2]; snd += src_nd[no + 3]
				cnt += 1
			if x < tx1 and src_alb[o + 4 + 3] > 0:
				var no2 := o + 4
				sr += src_alb[no2]; sg += src_alb[no2 + 1]; sb += src_alb[no2 + 2]
				snx += src_nd[no2]; sny += src_nd[no2 + 1]; snz += src_nd[no2 + 2]; snd += src_nd[no2 + 3]
				cnt += 1
			if y > ty0:
				var up_o := o - atlas_px * 4
				if src_alb[up_o + 3] > 0:
					sr += src_alb[up_o]; sg += src_alb[up_o + 1]; sb += src_alb[up_o + 2]
					snx += src_nd[up_o]; sny += src_nd[up_o + 1]; snz += src_nd[up_o + 2]; snd += src_nd[up_o + 3]
					cnt += 1
			if y < ty1:
				var dn_o := o + atlas_px * 4
				if src_alb[dn_o + 3] > 0:
					sr += src_alb[dn_o]; sg += src_alb[dn_o + 1]; sb += src_alb[dn_o + 2]
					snx += src_nd[dn_o]; sny += src_nd[dn_o + 1]; snz += src_nd[dn_o + 2]; snd += src_nd[dn_o + 3]
					cnt += 1
			if cnt > 0:
				alb[o] = sr / cnt; alb[o + 1] = sg / cnt; alb[o + 2] = sb / cnt
				nd[o] = snx / cnt; nd[o + 1] = sny / cnt; nd[o + 2] = snz / cnt; nd[o + 3] = snd / cnt


static func _build_impostor_quad_mesh(mat: Material, b_center: Vector3, b_radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	# Store true local bounding extents on the 4 quad vertices so Godot frustum culling AABB encloses the whole tree!
	var p0 := b_center + Vector3(-b_radius, -b_radius, 0.0)
	var p1 := b_center + Vector3(b_radius, -b_radius, 0.0)
	var p2 := b_center + Vector3(b_radius, b_radius, 0.0)
	var p3 := b_center + Vector3(-b_radius, b_radius, 0.0)
	var n := Vector3.BACK
	KProtoArch._emit_cw_quad(st, p0, p1, p2, p3, n, n, n, n,
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), Color.WHITE)
	var mesh := st.commit()
	mesh.custom_aabb = AABB(b_center - Vector3.ONE * (b_radius * 1.25), Vector3.ONE * (b_radius * 2.5))
	return mesh


## Builds a naive 2-crossed-card flat billboard `ArrayMesh` (4 triangles, using only the single front-elevation slice of
## the baked atlas) for direct visual A/B comparison from high 45° cliff/mesa camera angles!
static func build_naive_crossed_billboard(impostor_data: Dictionary) -> ArrayMesh:
	var alb_img: Image = impostor_data["albedo_image"]
	var n_grid := int(impostor_data["grid_n"])
	var t_px := int(impostor_data["tile_px"])
	# Extract single horizontal side-view tile (cell (n_grid - 1, n_grid / 2))
	var slice_img := alb_img.get_region(Rect2i((n_grid - 1) * t_px, (n_grid / 2) * t_px, t_px, t_px))
	slice_img.generate_mipmaps()
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = ImageTexture.create_from_image(slice_img)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.36
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.72

	var c: Vector3 = impostor_data["bound_center"]
	var r := float(impostor_data["bound_radius"])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	# Plane 1 (XY) and Plane 2 (ZY) — classic crossed billboard that collapses to an 'X' when viewed from above!
	KProtoArch._emit_cw_quad(st,
		c + Vector3(-r, -r, 0.0), c + Vector3(r, -r, 0.0), c + Vector3(r, r, 0.0), c + Vector3(-r, r, 0.0),
		Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK,
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), Color.WHITE)
	KProtoArch._emit_cw_quad(st,
		c + Vector3(0.0, -r, -r), c + Vector3(0.0, -r, r), c + Vector3(0.0, r, r), c + Vector3(0.0, r, -r),
		Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT, Vector3.RIGHT,
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0), Color.WHITE)
	return st.commit()
