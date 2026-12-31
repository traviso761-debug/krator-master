class_name KratorImpostor
extends RefCounted
## Phase 5 Production Hemisphere Octahedral Impostor Baker & Cook Cache (`godot/krator/kimpostor.gd`).
## Bakes any multi-part 3D tree or landmark (`[{mesh, image, tint, alpha_cut, dome_center, dome_k}]`) or streamed
## `KratorWorldStream` flora prototype into an NxN Hemisphere Octahedral G-Buffer Atlas (`albedo_atlas` +
## `normal_depth_atlas`) + `2`-triangle quad `ArrayMesh` bound to `res://shaders/octahedral_impostor.gdshader`:
##   - Deterministic software z-buffer baker works identically in `--headless` tests and windowed Vulkan Forward+ (`0` frame delays).
##   - Integrates with `KratorCook` (`user://krator-cook/impostors/` or `KRATOR_COOK_DIR`) when `KratorCook.enabled()` is true.

const IMPOSTOR_SHADER := preload("res://shaders/octahedral_impostor.gdshader")
const TREE_SHADER := preload("res://shaders/tree_card.gdshader")
const CACHE_VER := 1
const KRand := preload("res://tests/rand/krand.gd")

static var _mem_cache := {}


static func clear_cache() -> void:
	_mem_cache.clear()


static func oct_hemi_decode(e01: Vector2) -> Vector3:
	var e := e01 * 2.0 - Vector2.ONE
	var v := Vector3(e.x - e.y, 0.0, e.x + e.y) * 0.5
	v.y = maxf(0.0, 1.0 - absf(v.x) - absf(v.z))
	return v.normalized()


static func oct_cell_basis(view_dir: Vector3) -> Array[Vector3]:
	var up_ref := Vector3.UP if absf(view_dir.y) < 0.985 else Vector3(0.0, 0.0, -1.0)
	var r_axis := up_ref.cross(view_dir).normalized()
	var u_axis := view_dir.cross(r_axis).normalized()
	return [r_axis, u_axis]


## Extracts bake-ready part records from a `KratorWorldStream` `_flora_protos[pkey]["parts"]` array and returns
## a memory- and `KratorCook`-cached `2`-triangle octahedral impostor Dictionary.
static func for_flora_proto(pkey: String, stream_parts: Array, grid_n := 8, tile_px := 48) -> Dictionary:
	var ckey := "flora|%s|%d|%d" % [pkey, grid_n, tile_px]
	if _mem_cache.has(ckey):
		return _mem_cache[ckey]

	if KratorCook.enabled():
		var loaded := _try_load_cooked(ckey)
		if not loaded.is_empty():
			_mem_cache[ckey] = loaded
			return loaded

	var bake_parts := []
	for sp_v in stream_parts:
		if not (sp_v is Dictionary):
			continue
		var sp: Dictionary = sp_v
		var m = sp.get("mesh")
		if not (m is ArrayMesh) or (m as ArrayMesh).get_surface_count() == 0:
			continue
		var am := m as ArrayMesh
		var mat: Material = sp.get("material")
		if mat == null:
			mat = am.surface_get_material(0)
		var rec := extract_material_bake_spec(am, mat)
		bake_parts.append(rec)

	if bake_parts.is_empty():
		return {}

	var baked := bake_octahedral(bake_parts, grid_n, tile_px)
	if KratorCook.enabled() and not baked.is_empty():
		_save_cooked(ckey, baked)
	_mem_cache[ckey] = baked
	return baked


static func extract_material_bake_spec(mesh: ArrayMesh, mat: Material) -> Dictionary:
	var img: Image = null
	var tint := Color.WHITE
	var acut := 0.0
	var dome_c := Vector3.ZERO
	var dome_k := 0.0

	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		var spath := sm.shader.resource_path if sm.shader != null else ""
		for tname in ["tex", "albedo_tex", "albedo_texture", "map_albedo"]:
			var tv = sm.get_shader_parameter(tname)
			if tv is Texture2D:
				img = (tv as Texture2D).get_image()
				if img != null:
					break
		var col_v = sm.get_shader_parameter("colour")
		if col_v is Vector3:
			var cv := col_v as Vector3
			tint = Color(cv.x, cv.y, cv.z, 1.0).linear_to_srgb()
		elif col_v is Color:
			tint = col_v as Color
		if spath.ends_with("foliage.gdshader"):
			acut = 0.36
			var cc = sm.get_shader_parameter("crown_c")
			if cc is Vector4 and (cc as Vector4).w > 0.01:
				var c4 := cc as Vector4
				dome_c = Vector3(c4.x, c4.y, c4.z)
				dome_k = c4.w
			else:
				var cp := KratorFlora.compute_crown_dome_params(mesh)
				var c4b: Vector4 = cp["crown_c"]
				dome_c = Vector3(c4b.x, c4b.y, c4b.z)
				dome_k = c4b.w
	elif mat is BaseMaterial3D:
		var bm := mat as BaseMaterial3D
		tint = bm.albedo_color
		if bm.albedo_texture != null:
			img = bm.albedo_texture.get_image()
		if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
			acut = bm.alpha_scissor_threshold

	return {
		"mesh": mesh,
		"image": img,
		"tint": tint,
		"alpha_cut": acut,
		"dome_center": dome_c,
		"dome_k": dome_k,
	}


## trees: the pictures shaders/tree_card.gdshader reads (its header says what they hold): each part's "leaf" (1 a leaf, 0 wood and fruit) and the
## normal on the seen side of the card in the view's own axes, every value times the texel's cover, so nothing has to be spread into the empty
## ground; the leaf's picture read at the size it is drawn and cut as realistic_tree cuts it there ("cells": its sheet's cells each way,
## "cut_far": KLPlantLib.leaf_cut_far)
static func bake_octahedral(parts: Array, grid_n := 8, tile_px := 56, trees := false) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var n_grid := maxi(4, grid_n)
	var t_px := maxi(24, tile_px)
	var atlas_px := n_grid * t_px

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
	var part_leaf := PackedByteArray()
	var part_lods := PackedInt32Array()      # trees: the last mip a part's picture may be read at
	var part_cap := PackedFloat32Array()     # ... the shader's own cap, a fraction of a level
	var root_of := PackedFloat32Array()      # ... a picture's byte as the root of the light it gives back
	if trees:
		root_of.resize(256)
		for bi in 256:
			root_of[bi] = sqrt(Color(bi / 255.0, 0.0, 0.0).srgb_to_linear().r)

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
			if trees and not img.has_mipmaps():
				img = img.duplicate()
				img.generate_mipmaps()
		part_imgs.append(img)
		part_leaf.append(255 if float(pd.get("leaf", 0.0)) > 0.5 else 0)
		var cap := 0.0 if img == null else maxf(0.0, log(float(mini(img.get_width(), img.get_height())) / maxf(1.0, float(pd.get("cells", 1.0)))) / log(2.0) - 2.0)
		part_cap.append(cap)
		part_lods.append(int(cap) if trees else 0)
		part_w.append(img.get_width() if img != null else 1)
		part_h.append(img.get_height() if img != null else 1)
		part_cut.append(float(pd.get("alpha_cut", 0.0)))
		var tint: Color = pd.get("tint", Color.WHITE)
		var dome_c: Vector3 = pd.get("dome_center", Vector3.ZERO)
		var dome_k := float(pd.get("dome_k", 0.0))

		for si in range(mesh.get_surface_count()):
			var arr := mesh.surface_get_arrays(si)
			if arr.size() <= Mesh.ARRAY_VERTEX or arr[Mesh.ARRAY_VERTEX] == null:
				continue
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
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
				var fn := (p2 - p0).cross(p1 - p0).normalized()
				if fn.length_squared() < 1e-6:
					fn = Vector3.UP
				var n0 := norms[i0] if i0 < norms.size() else fn
				var n1 := norms[i1] if i1 < norms.size() else fn
				var n2 := norms[i2] if i2 < norms.size() else fn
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
				var ct := Color(vc.r * tint.r, vc.g * tint.g, vc.b * tint.b, 1.0)
				if trees:
					ct = ct.srgb_to_linear()
					ct = Color(sqrt(ct.r), sqrt(ct.g), sqrt(ct.b), 1.0)
				tri_col.append(ct)
				tri_part.append(pi)

	if tri_p0.is_empty():
		return {}

	var b_center := (bmin + bmax) * 0.5
	var max_r2 := 0.25
	var total_tris := tri_p0.size()
	for ti in range(total_tris):
		max_r2 = maxf(max_r2, (tri_p0[ti] - b_center).length_squared())
		max_r2 = maxf(max_r2, (tri_p1[ti] - b_center).length_squared())
		max_r2 = maxf(max_r2, (tri_p2[ti] - b_center).length_squared())
	var b_radius := sqrt(max_r2) * 1.04

	var alb_bytes := PackedByteArray()
	var nd_bytes := PackedByteArray()
	alb_bytes.resize(atlas_px * atlas_px * 4)
	nd_bytes.resize(atlas_px * atlas_px * 4)
	for i in range(atlas_px * atlas_px):
		var o := i * 4
		nd_bytes[o] = 128
		nd_bytes[o + 1] = 128 if trees else 255
		nd_bytes[o + 2] = 0 if trees else 128
		nd_bytes[o + 3] = 128 if trees else 255

	var part_raw: Array[PackedByteArray] = []
	for img: Image in part_imgs:
		part_raw.append(img.get_data() if img != null else PackedByteArray())
	var mip_at: Array[PackedInt32Array] = []   # trees: where each part's mips start in its bytes
	for pi in part_imgs.size():
		var at := PackedInt32Array([0])
		if trees and part_imgs[pi] != null:
			for li in range(1, part_lods[pi] + 1):
				at.append(part_imgs[pi].get_mipmap_offset(li))
		mip_at.append(at)

	var zbuf := PackedFloat32Array()
	zbuf.resize(t_px * t_px)
	var nm1 := float(n_grid - 1)
	var inv_r := 1.0 / maxf(b_radius, 1e-3)
	var occupied_views := 0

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
				var tex0 := 0
				if trees and has_raw and part_lods[pi] > 0:
					# the picture's texels to one of the card's: the mip the near tree would be read at from here
					var uva := absf((uv1.x - uv0.x) * (uv2.y - uv0.y) - (uv1.y - uv0.y) * (uv2.x - uv0.x)) * float(pw) * float(ph)
					var lvl := clampi(roundi(0.5 * log(maxf(1.0, uva / absf(area))) / log(2.0)), 0, part_lods[pi])
					tex0 = mip_at[pi][lvl]
					if acut > 0.0:
						acut = cut_at(acut, (parts[pi] as Dictionary).get("cut_far", Vector4(-1.0, -1.0, -1.0, -1.0)), float(lvl) - part_cap[pi])
					pw = maxi(1, pw >> lvl)
					ph = maxi(1, ph >> lvl)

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
						if has_raw:
							var u := fposmod(uv0.x * w0 + uv1.x * w1 + uv2.x * w2, 1.0)
							var v := fposmod(uv0.y * w0 + uv1.y * w1 + uv2.y * w2, 1.0)
							var tx_i := clampi(int(u * float(pw)), 0, pw - 1)
							var ty_i := clampi(int(v * float(ph)), 0, ph - 1)
							var to := tex0 + (ty_i * pw + tx_i) * 4
							var a_c := float(p_raw[to + 3]) / 255.0
							if acut > 0.0 and a_c < acut:
								continue
							if trees:
								r_c *= root_of[p_raw[to]]
								g_c *= root_of[p_raw[to + 1]]
								b_c *= root_of[p_raw[to + 2]]
							else:
								r_c *= float(p_raw[to]) / 255.0
								g_c *= float(p_raw[to + 1]) / 255.0
								b_c *= float(p_raw[to + 2]) / 255.0

						zbuf[z_idx] = z_val
						tile_hits += 1
						var n_interp := (n0 * w0 + n1 * w1 + n2 * w2).normalized()
						if trees:
							# the engine turns a face's normal over when it is seen from behind (cull_disabled); area > 0: its front
							if area < 0.0:
								n_interp = -n_interp
						elif acut <= 0.0 and n_interp.dot(view_dir) < 0.0:
							n_interp = -n_interp

						var ao := ((tile_y0 + py) * atlas_px + (tile_x0 + px)) * 4
						alb_bytes[ao] = clampi(int(round(r_c * 255.0)), 0, 255)
						alb_bytes[ao + 1] = clampi(int(round(g_c * 255.0)), 0, 255)
						alb_bytes[ao + 2] = clampi(int(round(b_c * 255.0)), 0, 255)
						alb_bytes[ao + 3] = 255

						if trees:
							nd_bytes[ao] = clampi(int(round((n_interp.dot(r_ax) * 0.5 + 0.5) * 255.0)), 0, 255)
							nd_bytes[ao + 1] = clampi(int(round((n_interp.dot(u_ax) * 0.5 + 0.5) * 255.0)), 0, 255)
							nd_bytes[ao + 2] = part_leaf[pi]
						else:
							nd_bytes[ao] = clampi(int(round((n_interp.x * 0.5 + 0.5) * 255.0)), 0, 255)
							nd_bytes[ao + 1] = clampi(int(round((n_interp.y * 0.5 + 0.5) * 255.0)), 0, 255)
							nd_bytes[ao + 2] = clampi(int(round((n_interp.z * 0.5 + 0.5) * 255.0)), 0, 255)
						nd_bytes[ao + 3] = clampi(int(round(z_val * 255.0)), 0, 255)

			if tile_hits > 0:
				occupied_views += 1

	if not trees:
		_dilate_atlas_rgb(alb_bytes, nd_bytes, atlas_px, t_px)

	var alb_img := Image.create_from_data(atlas_px, atlas_px, false, Image.FORMAT_RGBA8, alb_bytes)
	var nd_img := Image.create_from_data(atlas_px, atlas_px, false, Image.FORMAT_RGBA8, nd_bytes)
	var out := _assemble_impostor_resources(alb_img, nd_img, n_grid, t_px, b_center, b_radius, occupied_views, trees)
	out["bake_ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return out


## where a leaf picture's alpha is cut, k levels off the shader's cap (realistic_tree.gdshader, KRATOR 15)
static func cut_at(base: float, far: Vector4, k: float) -> float:
	if far.x < 0.0:
		return base
	var c := lerpf(base, far.x, clampf(k + 4.4, 0.0, 1.0))
	c = lerpf(c, far.y, clampf(k + 3.4, 0.0, 1.0))
	c = lerpf(c, far.z, clampf(k + 2.4, 0.0, 1.0))
	return lerpf(c, far.w, clampf((k + 1.4) / 1.4, 0.0, 1.0))


## LEAVES ON A CARD THAT IS BLOWN UP. A view of a tree is 48 pixels across, and a tall tree 320 m off covers a hundred of the screen's and more: its
## crown was a handful of soft blobs beside the crisp trees before it. Views as large as the screen asks would be seven times the pixels to bake and to
## hold. What is missing is only what every crown has, clumps of leaves half a metre to a metre across: one small picture of them, shared by all the
## cards (tree_card.gdshader card_grain), breaks the outline and gives the inside its lights and darks. r, g: which way a clump looks, 0.5 + half of it;
## b: how high it stands, the gaps between them 0. --no-card-grain: the cards without it
const GRAIN_PX := 128
const GRAIN_M := 9.2                 # metres a side of it: 8 clumps of 1.15 m, and 18 of half a metre over them
static var _grain: ImageTexture = null
static var _grain_lock := Mutex.new()


static func leaf_grain() -> ImageTexture:
	_grain_lock.lock()
	if _grain == null:
		var img := Image.create_from_data(GRAIN_PX, GRAIN_PX, false, Image.FORMAT_RGBA8, _grain_bytes())
		img.generate_mipmaps()
		_grain = ImageTexture.create_from_image(img)
	_grain_lock.unlock()
	return _grain


static func _grain_bytes() -> PackedByteArray:
	const LAYERS := [[8, 0.7, 0.55], [18, 0.5, 0.45]]        # [clumps a side, how much it leans, how much of the height is its]
	var n := GRAIN_PX
	var high := PackedFloat32Array()
	high.resize(n * n)
	var lean := PackedVector2Array()
	lean.resize(n * n)
	for l in LAYERS.size():
		var c: int = LAYERS[l][0]
		var top := PackedFloat32Array()
		top.resize(n * n)
		var way := PackedVector2Array()
		way.resize(n * n)
		var px := float(n) / c
		for j in c:
			for i in c:
				var u := PackedFloat32Array()
				for s in 5:
					u.append(KRand.unit(KRand.hash_ints(4107, [l, i, j, s])))
				var at := Vector2(i + u[0], j + u[1]) * px
				var r := lerpf(0.45, 0.95, u[2]) * px
				var turn := Vector2.from_angle(u[3] * TAU)
				var thin := lerpf(1.0, 1.7, u[1])
				var tall := lerpf(0.55, 1.0, u[4])
				for y in range(floori(at.y - r), ceili(at.y + r) + 1):
					for x in range(floori(at.x - r), ceili(at.x + r) + 1):
						var d := Vector2(x, y) - at
						var e := Vector2(d.dot(turn), d.cross(turn) * thin)
						var h := 1.0 - e.length_squared() / (r * r)
						if h <= 0.0:
							continue
						h = sqrt(h) * tall
						var k := posmod(y, n) * n + posmod(x, n)
						if h > top[k]:
							top[k] = h
							way[k] = d / r
		for k in n * n:
			high[k] += top[k] * float(LAYERS[l][2])
			lean[k] += way[k] * float(LAYERS[l][1])
	var out := PackedByteArray()
	out.resize(n * n * 4)
	for k in n * n:
		out[k * 4] = clampi(roundi((0.5 + 0.5 * lean[k].x) * 255.0), 0, 255)
		out[k * 4 + 1] = clampi(roundi((0.5 + 0.5 * lean[k].y) * 255.0), 0, 255)
		out[k * 4 + 2] = clampi(roundi(high[k] * 255.0), 0, 255)
		out[k * 4 + 3] = 255
	return out


static var _imp_pack_mx := Mutex.new()
static var _imp_first_packed := false


static func _pack_for_gpu(img: Image, role: String) -> Image:
	if img == null or img.is_compressed() or OS.get_environment("KRATOR_IMPOSTOR_PACK") == "0" or KratorKmat.vram_mode() == "none":
		return img
	var gpu := img.duplicate() as Image
	if not _imp_first_packed:
		_imp_pack_mx.lock()
		if not _imp_first_packed:
			KratorKmat.vram(gpu, role)
			_imp_first_packed = true
			_imp_pack_mx.unlock()
			return gpu
		_imp_pack_mx.unlock()
	KratorKmat.vram(gpu, role)
	return gpu


static func _assemble_impostor_resources(alb_img: Image, nd_img: Image, n_grid: int, t_px: int, b_center: Vector3, b_radius: float, occupied_views: int, trees := false) -> Dictionary:
	if not alb_img.is_compressed() and not alb_img.has_mipmaps():
		alb_img.generate_mipmaps()
	if not nd_img.is_compressed() and not nd_img.has_mipmaps():
		nd_img.generate_mipmaps()
	var alb_tex := ImageTexture.create_from_image(_pack_for_gpu(alb_img, "data" if trees else "albedo"))
	var nd_tex := ImageTexture.create_from_image(_pack_for_gpu(nd_img, "data"))

	var mat := ShaderMaterial.new()
	mat.shader = TREE_SHADER if trees else IMPOSTOR_SHADER
	mat.set_shader_parameter("card_colour" if trees else "albedo_atlas", alb_tex)
	mat.set_shader_parameter("card_form" if trees else "normal_depth_atlas", nd_tex)
	mat.set_shader_parameter("grid_n", float(n_grid))
	mat.set_shader_parameter("bound_radius", b_radius)
	mat.set_shader_parameter("bound_center", b_center)
	if trees and not OS.get_cmdline_user_args().has("--no-card-grain"):
		mat.set_shader_parameter("card_grain", leaf_grain())
		mat.set_shader_parameter("grain_px", float(t_px))
		mat.set_shader_parameter("grain_m", GRAIN_M)

	var quad_mesh := _build_impostor_quad_mesh(mat, b_center, b_radius)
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
		"bake_ms": 0.0,
	}


static func _build_impostor_quad_mesh(mat: Material, b_center: Vector3, b_radius: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(mat)
	var p0 := b_center + Vector3(-b_radius, -b_radius, 0.0)
	var p1 := b_center + Vector3(b_radius, -b_radius, 0.0)
	var p2 := b_center + Vector3(b_radius, b_radius, 0.0)
	var p3 := b_center + Vector3(-b_radius, b_radius, 0.0)
	var uv0 := Vector2(0.0, 1.0)
	var uv1 := Vector2(1.0, 1.0)
	var uv2 := Vector2(1.0, 0.0)
	var uv3 := Vector2(0.0, 0.0)
	var n := Vector3.BACK
	# Vulkan CW front-facing triangles: (p0, p3, p2) and (p0, p2, p1)
	for tri in [[p0, uv0, p3, uv3, p2, uv2], [p0, uv0, p2, uv2, p1, uv1]]:
		st.set_normal(n); st.set_color(Color.WHITE); st.set_uv(tri[1]); st.add_vertex(tri[0])
		st.set_normal(n); st.set_color(Color.WHITE); st.set_uv(tri[3]); st.add_vertex(tri[2])
		st.set_normal(n); st.set_color(Color.WHITE); st.set_uv(tri[5]); st.add_vertex(tri[4])
	var mesh := st.commit()
	mesh.custom_aabb = AABB(b_center - Vector3.ONE * (b_radius * 1.25), Vector3.ONE * (b_radius * 2.5))
	return mesh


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


static func _cook_base_path(ckey: String) -> String:
	var dir_p := KratorCook.root() + "/impostors"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_p))
	return dir_p + "/" + ckey.md5_text()


static func _save_cooked(ckey: String, d: Dictionary) -> void:
	var bp := _cook_base_path(ckey)
	var alb_img: Image = d["albedo_image"]
	var nd_img: Image = d["normal_depth_image"]
	if alb_img == null or nd_img == null:
		return
	var alb_copy := alb_img.duplicate() as Image
	var nd_copy := nd_img.duplicate() as Image
	alb_copy.clear_mipmaps()
	nd_copy.clear_mipmaps()
	if alb_copy.save_png(bp + ".alb.png") != OK:
		return
	if nd_copy.save_png(bp + ".nd.png") != OK:
		return
	var bc: Vector3 = d["bound_center"]
	var meta := {
		"v": CACHE_VER,
		"key": ckey,
		"grid_n": int(d["grid_n"]),
		"tile_px": int(d["tile_px"]),
		"bound_center": [bc.x, bc.y, bc.z],
		"bound_radius": float(d["bound_radius"]),
		"occupied_views": int(d["occupied_views"]),
	}
	var f := FileAccess.open(bp + ".json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(meta))


static func _try_load_cooked(ckey: String) -> Dictionary:
	var bp := KratorCook.root() + "/impostors/" + ckey.md5_text()
	if not FileAccess.file_exists(bp + ".json") or not FileAccess.file_exists(bp + ".alb.png") or not FileAccess.file_exists(bp + ".nd.png"):
		return {}
	var meta = JSON.parse_string(FileAccess.get_file_as_string(bp + ".json"))
	if not (meta is Dictionary) or int(meta.get("v", 0)) != CACHE_VER:
		return {}
	var want_cook := OS.get_environment("KRATOR_IMPOSTOR_PACK") != "0" and KratorKmat.vram_mode() != "none"
	var alb_img: Image = KratorCook.image_file(ProjectSettings.globalize_path(bp + ".alb.png"), "albedo") if want_cook else null
	var nd_img: Image = KratorCook.image_file(ProjectSettings.globalize_path(bp + ".nd.png"), "data") if want_cook else null
	if alb_img == null or nd_img == null:
		alb_img = Image.new()
		nd_img = Image.new()
		if alb_img.load(bp + ".alb.png") != OK or nd_img.load(bp + ".nd.png") != OK:
			return {}
	var bc_a: Array = meta.get("bound_center", [0.0, 3.0, 0.0])
	var bc := Vector3(float(bc_a[0]), float(bc_a[1]), float(bc_a[2]))
	var out := _assemble_impostor_resources(
		alb_img,
		nd_img,
		int(meta.get("grid_n", 8)),
		int(meta.get("tile_px", 48)),
		bc,
		float(meta.get("bound_radius", 3.5)),
		int(meta.get("occupied_views", 64))
	)
	out["cached"] = true
	return out
