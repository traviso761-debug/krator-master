# Stage 7 (GRAPHICS-TERRAIN-PROPOSAL.md section 8, I1-I4): GDScript twin of core/interiors/10-core-roomlight.js
# and Monastery indoor shell / furniture setup. Loaded via preload("res://krator/kinteriors_light.gd").
#   setup_monastery(mon, imeta) -> Dictionary (splits indoor room triangles from exterior facade buckets, bakes I4
#                                  per-vertex corner AO into COLOR.a and room_u into UV2.x / INSTANCE_CUSTOM.x,
#                                  builds non-interpolated room_light_tex, and assigns library_interior.gdshader)
#   update_uniforms(mon, sun_day_factor, lamp_amb_scale, mask_sun, use_corner_ao)
#   pick_pool(imeta, M, lp, room_id, sun_up, max_lights, hero_shadows) -> Array of Dictionary
extends RefCounted

const INTERIOR_SHADER := preload("res://shaders/library_interior.gdshader")
const HELD_WATER_SHADER := preload("res://shaders/held_water.gdshader")
# L4 (GODOT-LOOK-PLAN.md 6.4): the line the ambient variant is made without (ambient_shader)
const AMBIENT_OFF_LINE := "render_mode ambient_light_disabled, cull_disabled;"
static var _ambient_shader: Shader = null
static var _twosided_shader: Shader = null
static var _twosided_ambient_shader: Shader = null
const CELL_M := 16.0
const INDOOR_LAYER := 2
# a skylight's pool light this far over the eye at most (KROOMLIGHT.pickPool's o.skyFill default)
const SKY_FILL := 6.0


## how far the day is up, 0 (night) to 1, for the rooms' light, from a scene's sun: the light shines along -z, so its +z
## points at the sun and z.y is the sine of its height (krator/sky.gd). Read as -z.y, the rooms had day and night swapped
static func sun_up(sun: Node3D) -> float:
	if sun == null:
		return 1.0
	return clampf((sun.global_transform.basis.z.y + 0.06) / 0.28, 0.0, 1.0)


static func _smooth(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / maxf(1e-5, b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


# Exact GDScript twin of KROOMLIGHT.vertexCornerAO (core/interiors/10-core-roomlight.js)
static func vertex_corner_ao(p: Vector3, n: Vector3, b: PackedFloat32Array, reach := 0.85) -> float:
	if b.size() < 6 or reach <= 0.0:
		return 1.0
	var df := maxf(0.0, p.y - b[1])
	var dc := maxf(0.0, b[4] - p.y)
	var dw := maxf(0.0, p.x - b[0])
	var de := maxf(0.0, b[3] - p.x)
	var dn := maxf(0.0, p.z - b[2])
	var ds := maxf(0.0, b[5] - p.z)
	var f_floor := 1.0 if n.y > 0.65 else (0.62 + 0.38 * _smooth(0.0, reach, df))
	var f_ceil := 1.0 if n.y < -0.65 else (0.68 + 0.32 * _smooth(0.0, reach, dc))
	var f_w := 1.0 if n.x > 0.65 else (0.68 + 0.32 * _smooth(0.0, reach, dw))
	var f_e := 1.0 if n.x < -0.65 else (0.68 + 0.32 * _smooth(0.0, reach, de))
	var f_n := 1.0 if n.z > 0.65 else (0.68 + 0.32 * _smooth(0.0, reach, dn))
	var f_s := 1.0 if n.z < -0.65 else (0.68 + 0.32 * _smooth(0.0, reach, ds))
	return clampf(f_floor * f_ceil * minf(f_w, f_e) * minf(f_n, f_s), 0.44, 1.0)


static func _build_room_light_tex(rtab: Dictionary) -> Dictionary:
	var order: Array = rtab.get("order", [])
	var by_id: Dictionary = rtab.get("byId", {})
	var w := maxi(1, order.size()) + 1
	var img := Image.create_empty(w, 2, false, Image.FORMAT_RGBAF)
	var u_by_id := {}
	for i in order.size():
		var rid := str(order[i])
		var row: Dictionary = by_id.get(rid, {})
		var dl := float(row.get("daylight", 0.0))
		var dt: Array = row.get("daylightTint", [0.85, 0.91, 1.0])
		var la := float(row.get("lampAmbience", 0.06))
		var lc: Array = row.get("lampColor", [1.0, 0.75, 0.43])
		var is_v := 1.0 if bool(row.get("vault", false)) else 0.0
		img.set_pixel(i, 0, Color(dl * float(dt[0]), dl * float(dt[1]), dl * float(dt[2]), la))
		img.set_pixel(i, 1, Color(float(lc[0]), float(lc[1]), float(lc[2]), is_v))
		u_by_id[rid] = (float(i) + 0.5) / float(w)
	# Fallback column at w - 1 for any unassigned indoor piece
	var fb_i := w - 1
	img.set_pixel(fb_i, 0, Color(0.20, 0.22, 0.25, 0.07))
	img.set_pixel(fb_i, 1, Color(1.0, 0.75, 0.43, 0.0))
	var fb_u := (float(fb_i) + 0.5) / float(w)
	return {
		"tex": ImageTexture.create_from_image(img),
		"u_by_id": u_by_id,
		"width": w,
		"fallback_u": fb_u,
	}


static func twosided_shader(ambient := false) -> Shader:
	if not ambient:
		if _twosided_shader == null:
			_twosided_shader = Shader.new()
			_twosided_shader.code = INTERIOR_SHADER.code.replace(AMBIENT_OFF_LINE, "render_mode ambient_light_disabled, cull_disabled;\n#define K_INTERIOR_TWOSIDED")
		return _twosided_shader
	if _twosided_ambient_shader == null:
		_twosided_ambient_shader = Shader.new()
		_twosided_ambient_shader.code = INTERIOR_SHADER.code.replace(AMBIENT_OFF_LINE, "render_mode cull_disabled;\n#define K_ROOM_AMBIENT\n#define K_INTERIOR_TWOSIDED")
	return _twosided_ambient_shader


static func _is_twosided_source(src: Material) -> bool:
	if src is ShaderMaterial:
		var sh := (src as ShaderMaterial).shader
		if sh != null:
			var rp := sh.resource_path
			if rp.contains("twosided") or rp.contains("double") or rp.contains("cutout") or sh.code.contains("cull_disabled"):
				return true
	elif src is BaseMaterial3D:
		return (src as BaseMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED
	return false


static func _make_interior_material(src: Material, room_tex: Texture2D, instanced: bool, mat_list: Array) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	var is_two := _is_twosided_source(src)
	sm.shader = twosided_shader(false) if is_two else INTERIOR_SHADER
	sm.set_meta("krator_twosided", is_two)
	sm.set_shader_parameter("room_light_tex", room_tex)
	sm.set_shader_parameter("use_instancing_room", instanced)
	sm.set_shader_parameter("use_corner_ao", true)
	sm.set_shader_parameter("sun_day_factor", 1.0)
	sm.set_shader_parameter("lamp_amb_scale", 1.0)
	if src is ShaderMaterial:
		var s := src as ShaderMaterial
		for p in [
			"albedo_tex", "normal_tex", "rough_tex", "nrc_tex",
			"has_albedo", "has_normal", "has_rough", "use_nrc", "normal_enc",
			"cavity_k", "mip_var_lo", "mip_var_hi", "tint",
			"uv_scale", "uv_offset", "normal_scale", "roughness_k", "metal", "specular_k",
			"bu_mix", "bu_macro", "bu_cell", "world_uv", "tile_m", "world_uv_offset",
			"colour", "flip_v", "emission", "unlit", "alpha_test",
			"triplanar", "tri_per_m", "tri_gain"
		]:
			var val = s.get_shader_parameter(p)
			if val != null:
				sm.set_shader_parameter(p, val)
	elif src is StandardMaterial3D:
		var st := src as StandardMaterial3D
		sm.set_shader_parameter("colour", Vector3(st.albedo_color.r, st.albedo_color.g, st.albedo_color.b))
		sm.set_shader_parameter("tint", st.vertex_color_use_as_albedo)
		sm.set_shader_parameter("roughness_k", st.roughness)
		sm.set_shader_parameter("metal", st.metallic)
		sm.set_shader_parameter("specular_k", st.metallic_specular)
		sm.set_shader_parameter("uv_scale", st.uv1_scale)
		sm.set_shader_parameter("uv_offset", st.uv1_offset)
		if st.albedo_texture != null:
			sm.set_shader_parameter("albedo_tex", st.albedo_texture)
			sm.set_shader_parameter("has_albedo", true)
		if st.normal_enabled and st.normal_texture != null:
			sm.set_shader_parameter("normal_tex", st.normal_texture)
			sm.set_shader_parameter("has_normal", true)
			sm.set_shader_parameter("normal_scale", st.normal_scale)
		if st.roughness_texture != null:
			sm.set_shader_parameter("rough_tex", st.roughness_texture)
			sm.set_shader_parameter("has_rough", true)
		if st.emission_enabled:
			var em := st.emission * st.emission_energy_multiplier
			sm.set_shader_parameter("emission", Vector3(em.r, em.g, em.b))
		if st.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED:
			sm.set_shader_parameter("unlit", true)
	mat_list.append(sm)
	return sm


static func _build_room_index(imeta: Dictionary, u_by_id: Dictionary, fb_u: float) -> Dictionary:
	var entries := []
	var grid := {}
	var raw_rooms: Array = imeta.get("rooms", [])
	for r in raw_rooms:
		if not (r is Dictionary) or not (r.get("box") is Array):
			continue
		var bx: Array = r["box"]
		if bx.size() < 6:
			continue
		var rid := str(r.get("id", ""))
		var b := PackedFloat32Array([float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]), float(bx[4]), float(bx[5])])
		var has_c := r.get("circle") is Array and (r["circle"] as Array).size() >= 3
		var c_x := float(r["circle"][0]) if has_c else 0.0
		var c_z := float(r["circle"][1]) if has_c else 0.0
		var c_r := float(r["circle"][2]) if has_c else 0.0
		var idx := entries.size()
		entries.append({
			"id": rid,
			"vault": bool(r.get("vault", false)),
			"b": b,
			"u": float(u_by_id.get(rid, fb_u)),
			"has_c": has_c,
			"cx": c_x,
			"cz": c_z,
			"cr": c_r,
		})
		var gx0 := int(floor((b[0] - 4.0) / CELL_M))
		var gx1 := int(floor((b[3] + 4.0) / CELL_M))
		var gz0 := int(floor((b[2] - 4.0) / CELL_M))
		var gz1 := int(floor((b[5] + 4.0) / CELL_M))
		for gz in range(gz0, gz1 + 1):
			for gx in range(gx0, gx1 + 1):
				var key := Vector2i(gx, gz)
				if not grid.has(key):
					grid[key] = PackedInt32Array()
				var arr: PackedInt32Array = grid[key]
				arr.append(idx)
				grid[key] = arr
	return {"entries": entries, "grid": grid}


static func _match_room(ridx: Dictionary, p: Vector3, n: Vector3, force_indoor: bool) -> int:
	var grid: Dictionary = ridx["grid"]
	var entries: Array = ridx["entries"]
	var key := Vector2i(int(floor(p.x / CELL_M)), int(floor(p.z / CELL_M)))
	if not grid.has(key):
		return -1
	var cand: PackedInt32Array = grid[key]
	for ri in cand:
		var e: Dictionary = entries[ri]
		var b: PackedFloat32Array = e["b"]
		if p.y < b[1] - 0.08 or p.y > b[4] + 0.12:
			continue
		if p.x < b[0] - 0.25 or p.x > b[3] + 0.25 or p.z < b[2] - 0.25 or p.z > b[5] + 0.25:
			continue
		if bool(e["has_c"]):
			var dx_c := p.x - float(e["cx"])
			var dz_c := p.z - float(e["cz"])
			var cr := float(e["cr"]) + 0.35
			if dx_c * dx_c + dz_c * dz_c > cr * cr:
				continue
		if not force_indoor:
			# Reject exterior upward-facing roof slabs at top of room box
			if n.y > 0.60 and p.y > b[4] - 0.15:
				continue
			# Reject outward-facing exterior walls along room boundary
			var on_edge := absf(p.x - b[0]) < 0.25 or absf(p.x - b[3]) < 0.25 or absf(p.z - b[2]) < 0.25 or absf(p.z - b[5]) < 0.25
			if on_edge and absf(n.y) < 0.50:
				var rcx := 0.5 * (b[0] + b[3])
				var rcz := 0.5 * (b[2] + b[5])
				if (rcx - p.x) * n.x + (rcz - p.z) * n.z < -0.20:
					continue
		return ri
	if force_indoor:
		var best := -1
		var best_d2 := 18.0
		for ri in cand:
			var e2: Dictionary = entries[ri]
			var b2: PackedFloat32Array = e2["b"]
			if p.y < b2[1] - 0.8 or p.y > b2[4] + 0.8:
				continue
			var dx := maxf(0.0, maxf(b2[0] - p.x, p.x - b2[3]))
			var dz := maxf(0.0, maxf(b2[2] - p.z, p.z - b2[5]))
			var d2 := dx * dx + dz * dz
			if d2 < best_d2:
				best_d2 = d2
				best = ri
		return best
	return -1


static func _append_shell_tri(
	va: Vector3, vb: Vector3, vc: Vector3,
	na: Vector3, nb: Vector3, nc: Vector3,
	uva: Vector2, uvb: Vector2, uvc: Vector2,
	ca: Color, cb: Color, cc: Color,
	org_v: Vector3, room_b: PackedFloat32Array, room_u: float,
	subdiv_depth: int,
	out_v: PackedVector3Array, out_n: PackedVector3Array,
	out_uv: PackedVector2Array, out_uv2: PackedVector2Array,
	out_col: PackedColorArray
) -> void:
	if subdiv_depth > 0:
		var lab2 := va.distance_squared_to(vb)
		var lbc2 := vb.distance_squared_to(vc)
		var lca2 := vc.distance_squared_to(va)
		var mx2 := maxf(lab2, maxf(lbc2, lca2))
		if mx2 > 3.4 * 3.4:
			var mab := (va + vb) * 0.5
			var mbc := (vb + vc) * 0.5
			var mca := (vc + va) * 0.5
			var nab := (na + nb).normalized()
			var nbc := (nb + nc).normalized()
			var nca := (nc + na).normalized()
			var uvab := (uva + uvb) * 0.5
			var uvbc := (uvb + uvc) * 0.5
			var uvca := (uvc + uva) * 0.5
			var cab := (ca + cb) * 0.5
			var cbc := (cb + cc) * 0.5
			var cca := (cc + ca) * 0.5
			var nx_d := subdiv_depth - 1
			_append_shell_tri(va, mab, mca, na, nab, nca, uva, uvab, uvca, ca, cab, cca, org_v, room_b, room_u, nx_d, out_v, out_n, out_uv, out_uv2, out_col)
			_append_shell_tri(mab, vb, mbc, nab, nb, nbc, uvab, uvb, uvbc, cab, cb, cbc, org_v, room_b, room_u, nx_d, out_v, out_n, out_uv, out_uv2, out_col)
			_append_shell_tri(mca, mbc, vc, nca, nbc, nc, uvca, uvbc, uvc, cca, cbc, cc, org_v, room_b, room_u, nx_d, out_v, out_n, out_uv, out_uv2, out_col)
			_append_shell_tri(mab, mbc, mca, nab, nbc, nca, uvab, uvbc, uvca, cab, cbc, cca, org_v, room_b, room_u, nx_d, out_v, out_n, out_uv, out_uv2, out_col)
			return
	var ao_a := vertex_corner_ao(va + org_v, na, room_b, 0.85)
	var ao_b := vertex_corner_ao(vb + org_v, nb, room_b, 0.85)
	var ao_c := vertex_corner_ao(vc + org_v, nc, room_b, 0.85)
	out_v.append(va); out_v.append(vb); out_v.append(vc)
	out_n.append(na); out_n.append(nb); out_n.append(nc)
	out_uv.append(uva); out_uv.append(uvb); out_uv.append(uvc)
	out_uv2.append(Vector2(room_u, ao_a)); out_uv2.append(Vector2(room_u, ao_b)); out_uv2.append(Vector2(room_u, ao_c))
	out_col.append(Color(ca.r, ca.g, ca.b, ao_a))
	out_col.append(Color(cb.r, cb.g, cb.b, ao_b))
	out_col.append(Color(cc.r, cc.g, cc.b, ao_c))


static func _is_trim_overlay_bucket(bname: String) -> bool:
	return (
		bname.begins_with("v-gilt")
		or bname.begins_with("gilt")
		or bname.begins_with("v-mandala")
		or bname.begins_with("mandala")
		or bname.begins_with("rug")
		or bname.begins_with("mosaic")
		or bname.begins_with("mural")
		or bname.begins_with("glyph")
		or bname.begins_with("v-glyphband")
		or bname.begins_with("valance")
		or bname.begins_with("sign:")
		or bname.begins_with("ban:")
		or bname.begins_with("MeshBasicMaterial")
	)


static func _nudge_mesh_along_normals(mi: MeshInstance3D, eps: float) -> void:
	if mi == null or mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return
	var arr := mi.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	if V.is_empty() or N.size() != V.size():
		return
	var nv := PackedVector3Array()
	nv.resize(V.size())
	for i in V.size():
		var nrm := N[i]
		var nlen := nrm.length()
		nv[i] = V[i] + (nrm / nlen if nlen > 1e-4 else Vector3.UP) * eps
	var earr := arr.duplicate()
	earr[Mesh.ARRAY_VERTEX] = nv
	var nm := ArrayMesh.new()
	var smat := mi.mesh.surface_get_material(0)
	nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
	if smat != null:
		nm.surface_set_material(0, smat)
	mi.mesh = nm


static var _bath_water_shader: Shader = null
static var _flame_halo_shader: Shader = null
static var _flame_halo_quad: QuadMesh = null


static func _ensure_flame_halo_assets() -> void:
	if _flame_halo_shader == null:
		_flame_halo_shader = Shader.new()
		_flame_halo_shader.code = """
shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded, ambient_light_disabled;

void vertex() {
	vec3 world_o = MODEL_MATRIX[3].xyz;
	vec3 cam_r = normalize(INV_VIEW_MATRIX[0].xyz);
	vec3 cam_u = normalize(INV_VIEW_MATRIX[1].xyz);
	float r = length(MODEL_MATRIX[0].xyz);
	vec3 wp = world_o + (cam_r * VERTEX.x + cam_u * VERTEX.y) * r;
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(wp, 1.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float d = length(p);
	if (d >= 1.0) {
		discard;
	}
	float core = exp(-d * d * 9.5);
	float soft = pow(max(0.0, 1.0 - d), 2.8) * 0.42;
	vec3 col = mix(vec3(1.0, 0.56, 0.16), vec3(1.0, 0.92, 0.68), core);
	ALBEDO = col * (core * 1.15 + soft);
	ALPHA = clamp(core * 0.85 + soft, 0.0, 1.0);
}
"""
	if _flame_halo_quad == null:
		_flame_halo_quad = QuadMesh.new()
		_flame_halo_quad.size = Vector2(2.0, 2.0)


static func _get_bath_water_shader() -> Shader:
	if _bath_water_shader == null:
		_bath_water_shader = Shader.new()
		_bath_water_shader.code = """shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 water_tint = vec3(0.36, 0.62, 0.60);

varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * 0.45;
	vec2 p1 = v_wp.xz * 4.2 + vec2(t * 0.35, -t * 0.28);
	vec2 p2 = v_wp.xz * 7.8 + vec2(-t * 0.24, t * 0.41);
	vec2 grad = vec2(
		sin(p1.x) * cos(p1.y) + 0.55 * cos(p2.x + p2.y),
		cos(p1.x) * sin(p1.y) - 0.55 * sin(p2.x - p2.y)
	) * 0.022;
	vec3 wn = normalize(vec3(grad.x, 1.0, grad.y));
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	NORMAL = vn;

	vec2 refr_uv = clamp(SCREEN_UV + vn.xy * 0.018, vec2(0.002), vec2(0.998));
	float raw_d = texture(depth_tex, refr_uv).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(refr_uv * 2.0 - 1.0, raw_d, 1.0);
	float scene_z = -upos.z / max(1e-5, upos.w);
	float frag_z = -VERTEX.z;
	if (scene_z < frag_z - 0.02) {
		refr_uv = SCREEN_UV;
		raw_d = texture(depth_tex, SCREEN_UV).r;
		upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
		scene_z = -upos.z / max(1e-5, upos.w);
	}
	float depth_m = clamp(scene_z - frag_z, 0.02, 0.85);
	vec3 bg = textureLod(screen_tex, refr_uv, 0.4).rgb;
	vec3 body = mix(bg * vec3(0.84, 0.95, 0.94), bg * water_tint, clamp(depth_m * 1.45, 0.12, 0.68));
	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	float fresnel = 0.02 + 0.22 * pow(1.0 - ndv, 4.0);
	ALBEDO = mix(body, water_tint * 0.55, fresnel);
	ROUGHNESS = 0.20;
	METALLIC = 0.0;
	SPECULAR = 0.22;
	ALPHA = 0.92;
}
"""
	return _bath_water_shader


# Trim coplanar vertical overlap & stagger Z on 3-rail drying rack cloth panels so upper/lower cloths never Z-fight
static func _fix_drying_rack_cloth_mesh(src_mesh: Mesh) -> ArrayMesh:
	if src_mesh == null or src_mesh.get_surface_count() == 0:
		return null
	var arr := src_mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if V.is_empty() or (V.size() % 24) != 0:
		return null
	var nv := V.duplicate()
	var n_boxes := nv.size() / 24
	for bi in n_boxes:
		var b0 := bi * 24
		var ymin := INF
		var ymax := -INF
		for k in 24:
			ymin = minf(ymin, nv[b0 + k].y)
			ymax = maxf(ymax, nv[b0 + k].y)
		if ymax - ymin < 0.45:
			continue
		var tier := 0 if ymax < 0.92 else (1 if ymax < 1.45 else 2)
		var dz := float(tier - 1) * 0.012
		for k in 24:
			var p := nv[b0 + k]
			if p.y < ymin + 0.04:
				p.y += 0.065
			p.z += dz
			nv[b0 + k] = p
	var earr := arr.duplicate()
	earr[Mesh.ARRAY_VERTEX] = nv
	var out_m := ArrayMesh.new()
	var smat := src_mesh.surface_get_material(0)
	out_m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
	if smat != null:
		out_m.surface_set_material(0, smat)
	return out_m


static func setup_monastery(mon: Node3D, imeta: Dictionary) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var rtab: Dictionary = imeta.get("room_table", {})
	if rtab.is_empty():
		return {}
	var tex_d := _build_room_light_tex(rtab)
	var room_tex: ImageTexture = tex_d["tex"]
	var u_by_id: Dictionary = tex_d["u_by_id"]
	var fb_u := float(tex_d["fallback_u"])
	var ridx := _build_room_index(imeta, u_by_id, fb_u)
	var entries: Array = ridx["entries"]
	var mo: Array = mon.get_meta("origin", [0.0, 0.0, 0.0])
	var org_v := Vector3(float(mo[0]), float(mo[1]), float(mo[2]))

	var mat_list: Array = []
	var shell_mat_cache := {}
	var furn_mat_cache := {}

	var shells_root := Node3D.new()
	shells_root.name = "IndoorShells"
	mon.add_child(shells_root)

	var indoor_tris := 0
	var ext_kept_tris := 0
	var split_buckets := 0
	var corner_ao_min := 1.0
	var corner_ao_max := 0.0

	var buckets := mon.get_node_or_null("Buckets")
	var has_explicit_interiors := false
	if buckets != null:
		for ch0 in buckets.get_children():
			if ch0 is MeshInstance3D and (ch0 as Node).has_meta("krator"):
				var km0: Dictionary = (ch0 as Node).get_meta("krator", {})
				if str(km0.get("name", "")).begins_with("interiors:"):
					has_explicit_interiors = true
					break
	if buckets != null:
		for ch in buckets.get_children():
			if not (ch is MeshInstance3D):
				continue
			var mi := ch as MeshInstance3D
			if mi.mesh == null or mi.mesh.get_surface_count() == 0:
				continue
			var km: Dictionary = mi.get_meta("krator", {}) if mi.has_meta("krator") else {}
			var bname := str(km.get("name", ""))
			var bclean := bname.trim_prefix("interiors:")
			var blabel := str(km.get("label", ""))
			if bclean.begins_with("glass"):
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				continue
			if bclean.begins_with("still"):
				var hw_mat := ShaderMaterial.new()
				hw_mat.shader = HELD_WATER_SHADER
				mi.material_override = hw_mat
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.layers = 1 | INDOOR_LAYER
				continue
			# Skip unlit, additive, or signage buckets (nudge flush plaques/glyphbands off walls;
			# boost glow flame cores so real wicks/lanterns visibly outshine their reflections)
			if bclean.begins_with("pane") or bclean.begins_with("glow") or bclean.begins_with("v-glyphband") or bclean.begins_with("v-field") or bclean.begins_with("MeshBasicMaterial") or bclean.begins_with("awn:") or bclean.begins_with("ban:") or bclean.begins_with("sign:") or bclean.begins_with("em:"):
				if _is_trim_overlay_bucket(bclean):
					_nudge_mesh_along_normals(mi, 0.008)
				if bclean.begins_with("glow"):
					var gm_src: Material = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
					if gm_src is ShaderMaterial:
						var gm := (gm_src as ShaderMaterial).duplicate() as ShaderMaterial
						gm.set_shader_parameter("colour", Vector3(2.1, 1.75, 1.05))
						gm.set_shader_parameter("unlit", true)
						mi.material_override = gm
					elif gm_src is StandardMaterial3D:
						var sm_g := (gm_src as StandardMaterial3D).duplicate() as StandardMaterial3D
						sm_g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
						sm_g.albedo_color = Color(2.1, 1.75, 1.05)
						mi.material_override = sm_g
				continue
			var pure_indoor := bname.begins_with("interiors:") or blabel.begins_with("interiors:") or bname.begins_with("v-") or bname.begins_with("furniture:")
			# Never steal exterior architecture triangles into IndoorShells when explicit `interiors:*` buckets exist!
			var mixed_indoor := (not has_explicit_interiors) and (not pure_indoor) and blabel.find("interiors:") >= 0
			if not pure_indoor and not mixed_indoor:
				continue

			var arr := mi.mesh.surface_get_arrays(0)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			if V.is_empty():
				continue
			var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
			var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array else PackedVector2Array()
			var COL: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] is PackedColorArray else PackedColorArray()
			var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] is PackedInt32Array else PackedInt32Array()
			var has_n := N.size() == V.size()
			var has_uv := UV0.size() == V.size()
			var has_col := COL.size() == V.size()
			var tri_cnt := (IDX.size() if not IDX.is_empty() else V.size()) / 3

			var ind_v := PackedVector3Array()
			var ind_n := PackedVector3Array()
			var ind_uv := PackedVector2Array()
			var ind_uv2 := PackedVector2Array()
			var ind_col := PackedColorArray()
			var ext_idx := PackedInt32Array()

			# Subdivide large planar room shell tris 1 pass so corner creases stay crisp and fast (<1.5 s)
			var subdiv_d := 1 if (bclean.begins_with("wall") or bclean.begins_with("paving") or bclean.begins_with("wood") or bclean.begins_with("v-stone") or bclean.begins_with("v-paving")) else 0
			var trim_eps := 0.008 if _is_trim_overlay_bucket(bclean) else 0.0
			var empty_b := PackedFloat32Array()

			for t in tri_cnt:
				var i0 := IDX[t * 3] if not IDX.is_empty() else (t * 3)
				var i1 := IDX[t * 3 + 1] if not IDX.is_empty() else (t * 3 + 1)
				var i2 := IDX[t * 3 + 2] if not IDX.is_empty() else (t * 3 + 2)
				var va := V[i0]; var vb := V[i1]; var vc := V[i2]
				var na := N[i0] if has_n else Vector3.UP
				var nb := N[i1] if has_n else Vector3.UP
				var nc := N[i2] if has_n else Vector3.UP
				var fn_raw := na + nb + nc
				var fn := fn_raw / fn_raw.length() if fn_raw.length() > 1e-4 else (vb - va).cross(vc - va).normalized()
				var ctr := (va + vb + vc) * (1.0 / 3.0) + org_v
				var ri := _match_room(ridx, ctr, fn, pure_indoor)
				if ri >= 0 or pure_indoor:
					if trim_eps > 0.0:
						var dn := fn * trim_eps
						va += dn; vb += dn; vc += dn
					var rm_b: PackedFloat32Array = entries[ri]["b"] if ri >= 0 else empty_b
					var rm_u: float = float(entries[ri]["u"]) if ri >= 0 else fb_u
					var uva := UV0[i0] if has_uv else Vector2.ZERO
					var uvb := UV0[i1] if has_uv else Vector2.ZERO
					var uvc := UV0[i2] if has_uv else Vector2.ZERO
					var ca := COL[i0] if has_col else Color.WHITE
					var cb := COL[i1] if has_col else Color.WHITE
					var cc := COL[i2] if has_col else Color.WHITE
					_append_shell_tri(va, vb, vc, na, nb, nc, uva, uvb, uvc, ca, cb, cc, org_v, rm_b, rm_u, subdiv_d if ri >= 0 else 0, ind_v, ind_n, ind_uv, ind_uv2, ind_col)
				else:
					ext_idx.append(i0); ext_idx.append(i1); ext_idx.append(i2)

			if ind_v.is_empty():
				continue
			split_buckets += 1
			indoor_tris += ind_v.size() / 3
			for c_chk in ind_col:
				corner_ao_min = minf(corner_ao_min, c_chk.a)
				corner_ao_max = maxf(corner_ao_max, c_chk.a)

			var src_mat: Material = mi.material_override if mi.material_override != null else mi.mesh.surface_get_material(0)
			var imat: ShaderMaterial
			if shell_mat_cache.has(src_mat):
				imat = shell_mat_cache[src_mat]
			else:
				imat = _make_interior_material(src_mat, room_tex, false, mat_list)
				shell_mat_cache[src_mat] = imat

			# Group indoor shell triangles into 36m x 10m x 36m spatial cells so frustum culling and
			# local OmniLight3D dual-paraboloid shadows only process the active room's local ~6k-tri slice.
			var tri_out := ind_v.size() / 3
			var cell_map := {}
			for ti in tri_out:
				var base_v := ti * 3
				var mc := (ind_v[base_v] + ind_v[base_v + 1] + ind_v[base_v + 2]) * (1.0 / 3.0)
				var ckey := Vector3i.ZERO if tri_out <= 1500 else Vector3i(int(floor(mc.x / 36.0)), int(floor(mc.y / 10.0)), int(floor(mc.z / 36.0)))
				if not cell_map.has(ckey):
					cell_map[ckey] = []
				(cell_map[ckey] as Array).append(ti)

			var can_cast := not (bname.begins_with("paving") or bname.begins_with("rug"))
			var ci_idx := 0
			for ckey in cell_map:
				var tris_in_cell: Array = cell_map[ckey]
				var nv_cell := tris_in_cell.size() * 3
				var cv := PackedVector3Array(); cv.resize(nv_cell)
				var cn := PackedVector3Array(); cn.resize(nv_cell)
				var cuv := PackedVector2Array(); cuv.resize(nv_cell)
				var cuv2 := PackedVector2Array(); cuv2.resize(nv_cell)
				var ccol := PackedColorArray(); ccol.resize(nv_cell)
				for k_t in tris_in_cell.size():
					var src_b: int = int(tris_in_cell[k_t]) * 3
					var dst_b := k_t * 3
					for s_k in 3:
						cv[dst_b + s_k] = ind_v[src_b + s_k]
						cn[dst_b + s_k] = ind_n[src_b + s_k]
						cuv[dst_b + s_k] = ind_uv[src_b + s_k]
						cuv2[dst_b + s_k] = ind_uv2[src_b + s_k]
						ccol[dst_b + s_k] = ind_col[src_b + s_k]
				var s_arr := []
				s_arr.resize(Mesh.ARRAY_MAX)
				s_arr[Mesh.ARRAY_VERTEX] = cv
				s_arr[Mesh.ARRAY_NORMAL] = cn
				s_arr[Mesh.ARRAY_TEX_UV] = cuv
				s_arr[Mesh.ARRAY_TEX_UV2] = cuv2
				s_arr[Mesh.ARRAY_COLOR] = ccol
				var imesh := ArrayMesh.new()
				imesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s_arr)

				var imi := MeshInstance3D.new()
				imi.name = "indoor_%s_%d" % [mi.name, ci_idx]
				ci_idx += 1
				imi.mesh = imesh
				imi.material_override = imat
				imi.layers = INDOOR_LAYER
				imi.visibility_range_end = 240.0
				imi.visibility_range_end_margin = 24.0
				imi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if can_cast else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				imi.set_meta("krator", km)
				if mi.has_meta("krator_record_ids"):
					imi.set_meta("krator_record_ids", mi.get_meta("krator_record_ids"))
				shells_root.add_child(imi)

			if ext_idx.is_empty():
				mi.visible = false
				mi.set_meta("krator_indoor_consumed", true)
			elif mixed_indoor:
				ext_kept_tris += ext_idx.size() / 3
				var earr := arr.duplicate()
				earr[Mesh.ARRAY_INDEX] = ext_idx
				earr[Mesh.ARRAY_TANGENT] = null
				var emesh := ArrayMesh.new()
				emesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, earr)
				mi.mesh = emesh

	var indoor_nodes: Array = []
	for sc in shells_root.get_children():
		indoor_nodes.append(sc)

	# Pre-index room windows so horizontal pennants/banners mount cleanly OVER window lintels instead of across the glass
	var room_wins := {}
	var L_init: Dictionary = imeta.get("lights", {})
	for wl_r in L_init.get("windows", []):
		if wl_r is Array and (wl_r as Array).size() >= 4:
			var wr_id := str(wl_r[3])
			if not room_wins.has(wr_id):
				room_wins[wr_id] = []
			(room_wins[wr_id] as Array).append(Vector3(float(wl_r[0]), float(wl_r[1]), float(wl_r[2])))
	var glow_tips_by_room := {}
	var flame_halo_tips: Array[Vector4] = []

	# Upgrade indoor furniture MultiMeshes directly via fmm.buffer (works identically in headless & GPU servers)
	var furn_indoor_inst := 0
	var furn_outdoor_inst := 0
	var m_items := mon.get_node_or_null("Items")
	if m_items != null:
		var item_children := m_items.get_children()
		for ch in item_children:
			if not (ch is MultiMeshInstance3D):
				continue
			var km_i: Dictionary = (ch as Node).get_meta("krator", {}) if (ch as Node).has_meta("krator") else {}
			if str(km_i.get("kit", "")) != "furniture":
				continue
			var fmmi := ch as MultiMeshInstance3D
			var fmm := fmmi.multimesh
			if fmm == null or fmm.instance_count <= 0:
				continue
			var id_i := str(km_i.get("id", ""))
			if id_i.contains("xanadu_common_drying_rack|1|") and (id_i.ends_with(":1") or id_i.ends_with(":2")) and fmm.mesh != null:
				var fixed_rack := _fix_drying_rack_cloth_mesh(fmm.mesh)
				if fixed_rack != null:
					fmm.mesh = fixed_rack
			var is_bath_water := (id_i.contains("xanadu_court_bath_pool|") or id_i.contains("xanadu_common_bath_basin|")) and id_i.ends_with(":1")
			var is_pennant_item := id_i.contains("xanadu_common_pennants|")
			var is_wall_hang_item := (not is_pennant_item) and (id_i.contains("_banner|") or id_i.contains("_scroll|") or id_i.contains("_art|"))
			var is_glow_item := str(km_i.get("material", "")).contains(":glow") or str(km_i.get("name", "")).contains("flame") or str(km_i.get("name", "")).contains("wick")
			var glow_local_tip := Vector3.ZERO
			var glow_y_lift := 0.0
			if is_glow_item and fmm.mesh != null and not id_i.contains("tea_copper"):
				var gab := fmm.mesh.get_aabb()
				glow_local_tip = Vector3(gab.position.x + gab.size.x * 0.5, gab.position.y + gab.size.y * 0.88, gab.position.z + gab.size.z * 0.5)
				if id_i.contains("candle") or id_i.contains("_lamp|") or id_i.contains("poor_lamp"):
					glow_y_lift = 0.035

			var n_inst := fmm.instance_count
			var had_col := fmm.use_colors
			var had_cus := fmm.use_custom_data
			var fstride := 12 + (4 if had_col else 0) + (4 if had_cus else 0)
			var fbuf := fmm.buffer.duplicate()
			if fbuf.size() < n_inst * fstride:
				continue

			var in_rows := PackedInt32Array()
			var in_ru := PackedFloat32Array()
			var in_fao := PackedFloat32Array()
			var out_rows := PackedInt32Array()
			var buf_mutated := false
			for i in n_inst:
				var fo := i * fstride
				var pos := Vector3(fbuf[fo + 3], fbuf[fo + 7], fbuf[fo + 11])
				# Probe at +0.20 m (and -0.25 m fallback for ceiling-hung lamps) with zero normal so ceiling fixtures match
				var ri_f := _match_room(ridx, pos + org_v + Vector3(0.0, 0.20, 0.0), Vector3.ZERO, false)
				if ri_f < 0:
					ri_f = _match_room(ridx, pos + org_v - Vector3(0.0, 0.25, 0.0), Vector3.ZERO, false)
				if ri_f >= 0:
					var r_ent: Dictionary = entries[ri_f]
					var rb: PackedFloat32Array = r_ent["b"]
					var rid_s := str(r_ent["id"])
					var wpos := pos + org_v
					if is_pennant_item:
						# Mount horizontal 7-pennant valances right along the upper ceiling frieze, cleanly ABOVE window lintels & proud of wall plaster
						var target_wy := maxf(rb[1] + 3.32, rb[4] - 0.26)
						var rwins: Array = room_wins.get(rid_s, [])
						var best_w := Vector3(INF, INF, INF)
						var best_wd := 2.25
						for wv_raw in rwins:
							var wv: Vector3 = wv_raw
							var on_ns := (absf(wpos.z - rb[2]) < 0.45 and absf(wv.z - rb[2]) < 1.75) or (absf(wpos.z - rb[5]) < 0.45 and absf(wv.z - rb[5]) < 1.75)
							var on_ew := (absf(wpos.x - rb[0]) < 0.45 and absf(wv.x - rb[0]) < 1.75) or (absf(wpos.x - rb[3]) < 0.45 and absf(wv.x - rb[3]) < 1.75)
							if on_ns:
								var d_tan := absf(wv.x - wpos.x)
								if d_tan < best_wd:
									best_wd = d_tan
									best_w = Vector3(clampf(wv.x, rb[0] + 1.28, rb[3] - 1.28), wv.y, wpos.z)
							elif on_ew:
								var d_tan2 := absf(wv.z - wpos.z)
								if d_tan2 < best_wd:
									best_wd = d_tan2
									best_w = Vector3(wpos.x, wv.y, clampf(wv.z, rb[2] + 1.28, rb[5] - 1.28))
						if is_finite(best_w.x):
							wpos.x = best_w.x
							wpos.z = best_w.z
							target_wy = clampf(maxf(target_wy, best_w.y + 1.32), rb[1] + 3.15, rb[4] - 0.22)
						if absf(wpos.z - rb[2]) < 0.35:
							wpos.z = maxf(wpos.z, rb[2] + 0.06)
						elif absf(wpos.z - rb[5]) < 0.35:
							wpos.z = minf(wpos.z, rb[5] - 0.06)
						if absf(wpos.x - rb[0]) < 0.35:
							wpos.x = maxf(wpos.x, rb[0] + 0.06)
						elif absf(wpos.x - rb[3]) < 0.35:
							wpos.x = minf(wpos.x, rb[3] - 0.06)
						wpos.y = target_wy
						pos = wpos - org_v
						fbuf[fo + 3] = pos.x; fbuf[fo + 7] = pos.y; fbuf[fo + 11] = pos.z
						buf_mutated = true
					elif is_wall_hang_item and room_wins.has(rid_s):
						# Keep vertical banners/scrolls/paintings clear of cut-through window openings
						for wv_raw2 in room_wins[rid_s]:
							var wv2: Vector3 = wv_raw2
							if absf(wpos.z - wv2.z) < 1.55 and (absf(wpos.z - rb[2]) < 0.45 or absf(wpos.z - rb[5]) < 0.45) and absf(wpos.x - wv2.x) < 0.95:
								var dir_s := 1.0 if (wpos.x >= wv2.x and wv2.x + 1.25 <= rb[3] - 0.55) else (-1.0 if wv2.x - 1.25 >= rb[0] + 0.55 else 1.0)
								wpos.x = clampf(wv2.x + dir_s * 1.25, rb[0] + 0.55, rb[3] - 0.55)
								pos = wpos - org_v
								fbuf[fo + 3] = pos.x
								buf_mutated = true
								break
							elif absf(wpos.x - wv2.x) < 1.55 and (absf(wpos.x - rb[0]) < 0.45 or absf(wpos.x - rb[3]) < 0.45) and absf(wpos.z - wv2.z) < 0.95:
								var dir_z := 1.0 if (wpos.z >= wv2.z and wv2.z + 1.25 <= rb[5] - 0.55) else (-1.0 if wv2.z - 1.25 >= rb[2] + 0.55 else 1.0)
								wpos.z = clampf(wv2.z + dir_z * 1.25, rb[2] + 0.55, rb[5] - 0.55)
								pos = wpos - org_v
								fbuf[fo + 11] = pos.z
								buf_mutated = true
								break
					if rid_s.begins_with("ward.servants.k0.home-"):
						# Clear the central z=-128 doorway passage in servants' homes by grouping the dining table/seats/candle in the north hearth bay
						if (id_i.contains("xanadu_common_table|") or id_i.contains("xanadu_common_chair|") or id_i.contains("xanadu_common_stool|") or id_i.contains("xanadu_common_candle|")) and absf(wpos.z - (-128.0)) < 1.25:
							wpos.z -= 3.10
							pos = wpos - org_v
							fbuf[fo + 11] = pos.z
							buf_mutated = true
						elif id_i.contains("armour_stand"):
							for q_z in 12:
								if q_z != 3 and q_z != 7 and q_z != 11:
									fbuf[fo + q_z] = 0.0
							buf_mutated = true
					if is_glow_item and not id_i.contains("tea_copper"):
						var tip_m := Vector3(
							fbuf[fo] * glow_local_tip.x + fbuf[fo + 1] * glow_local_tip.y + fbuf[fo + 2] * glow_local_tip.z + fbuf[fo + 3],
							fbuf[fo + 4] * glow_local_tip.x + fbuf[fo + 5] * glow_local_tip.y + fbuf[fo + 6] * glow_local_tip.z + fbuf[fo + 7],
							fbuf[fo + 8] * glow_local_tip.x + fbuf[fo + 9] * glow_local_tip.y + fbuf[fo + 10] * glow_local_tip.z + fbuf[fo + 11]
						) + org_v + Vector3(0.0, glow_y_lift, 0.0)
						if not glow_tips_by_room.has(rid_s):
							glow_tips_by_room[rid_s] = []
						(glow_tips_by_room[rid_s] as Array).append(tip_m)
						if id_i.contains("candle") or id_i.contains("_lamp|") or id_i.contains("poor_lamp"):
							var halo_r := 0.13 if id_i.contains("candle") else 0.17
							flame_halo_tips.append(Vector4(tip_m.x - org_v.x, tip_m.y - org_v.y - glow_y_lift * 0.45, tip_m.z - org_v.z, halo_r))
					var ru := float(r_ent["u"])
					var fao := vertex_corner_ao(pos + org_v + Vector3(0.0, 0.25, 0.0), Vector3(0.0, 0.4, 0.0), rb, 0.85)
					in_rows.append(i)
					in_ru.append(ru)
					in_fao.append(clampf(fao + 0.12, 0.65, 1.0))
				else:
					out_rows.append(i)

			if in_rows.is_empty():
				furn_outdoor_inst += out_rows.size()
				continue
			furn_indoor_inst += in_rows.size()
			furn_outdoor_inst += out_rows.size()

			if is_bath_water:
				if buf_mutated:
					fmm.buffer = fbuf
				var bw_mat := ShaderMaterial.new()
				bw_mat.shader = _get_bath_water_shader()
				fmmi.material_override = bw_mat
				fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				fmmi.layers = INDOOR_LAYER
				indoor_nodes.append(fmmi)
				continue

			var fsrc: Material = fmmi.material_override
			if fsrc == null and fmm.mesh != null and fmm.mesh.get_surface_count() > 0:
				fsrc = fmm.mesh.surface_get_material(0)
			if fsrc is StandardMaterial3D and (fsrc as StandardMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				if buf_mutated:
					fmm.buffer = fbuf
				var gst := (fsrc as StandardMaterial3D).duplicate() as StandardMaterial3D
				gst.albedo_color = Color(gst.albedo_color.r, gst.albedo_color.g, gst.albedo_color.b, clampf(gst.albedo_color.a, 0.16, 0.28))
				gst.roughness = minf(gst.roughness, 0.07)
				gst.metallic = clampf(gst.metallic, 0.08, 0.18)
				gst.metallic_specular = 0.85
				gst.cull_mode = BaseMaterial3D.CULL_DISABLED
				gst.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				fmmi.material_override = gst
				fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				fmmi.layers = INDOOR_LAYER
				indoor_nodes.append(fmmi)
				continue
			var is_glow_furn := str(km_i.get("material", "")).contains(":glow") or str(km_i.get("name", "")).contains("flame") or str(km_i.get("name", "")).contains("wick")
			var cache_key = str(fsrc.get_instance_id()) + ("|glow" if is_glow_furn else "") if fsrc != null else ("null|glow" if is_glow_furn else "null")
			var fmat: ShaderMaterial
			if furn_mat_cache.has(cache_key):
				fmat = furn_mat_cache[cache_key]
			else:
				fmat = _make_interior_material(fsrc, room_tex, true, mat_list)
				if is_glow_furn:
					fmat.set_shader_parameter("unlit", true)
					fmat.set_shader_parameter("colour", Vector3(1.0, 0.92, 0.68))
					fmat.set_shader_parameter("emission", Vector3(3.6, 2.2, 0.82))
				furn_mat_cache[cache_key] = fmat

			# Split out any outdoor Debate Court instances onto a small outdoor sibling MultiMesh
			if not out_rows.is_empty():
				var omm := MultiMesh.new()
				omm.transform_format = MultiMesh.TRANSFORM_3D
				omm.use_colors = had_col
				omm.use_custom_data = had_cus
				omm.mesh = fmm.mesh
				omm.instance_count = out_rows.size()
				var obuf := PackedFloat32Array()
				obuf.resize(out_rows.size() * fstride)
				var opts := PackedVector3Array()
				opts.resize(out_rows.size())
				for oi in out_rows.size():
					var s0 := out_rows[oi] * fstride
					var d0 := oi * fstride
					for q in fstride:
						obuf[d0 + q] = fbuf[s0 + q]
					opts[oi] = Vector3(fbuf[s0 + 3], fbuf[s0 + 7], fbuf[s0 + 11])
				omm.buffer = obuf
				var ommi := MultiMeshInstance3D.new()
				ommi.name = fmmi.name + "_outdoor"
				ommi.multimesh = omm
				ommi.material_override = fmmi.material_override
				ommi.layers = 1
				ommi.visibility_range_end = fmmi.visibility_range_end
				ommi.visibility_range_end_margin = fmmi.visibility_range_end_margin
				ommi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				ommi.set_meta("furn_pts", opts)
				ommi.set_meta("krator", km_i)
				m_items.add_child(ommi)

			var dst_stride := 12 + (4 if had_col else 0) + 4
			var c_off := 12 + (4 if had_col else 0)
			var f_cells := {}
			for ii in in_rows.size():
				var s0 := in_rows[ii] * fstride
				var fp_v := Vector3(fbuf[s0 + 3], fbuf[s0 + 7], fbuf[s0 + 11])
				var fck := Vector3i.ZERO if in_rows.size() <= 16 else Vector3i(int(floor(fp_v.x / 36.0)), int(floor(fp_v.y / 12.0)), int(floor(fp_v.z / 36.0)))
				if not f_cells.has(fck):
					f_cells[fck] = []
				(f_cells[fck] as Array).append(ii)

			var fci := 0
			for fck in f_cells:
				var idxs_f: Array = f_cells[fck]
				var cnt_f := idxs_f.size()
				var ibuf := PackedFloat32Array()
				ibuf.resize(cnt_f * dst_stride)
				var ipts := PackedVector3Array()
				ipts.resize(cnt_f)
				var lo_f := Vector3(INF, INF, INF)
				var hi_f := Vector3(-INF, -INF, -INF)
				for k_f in cnt_f:
					var ii_f: int = int(idxs_f[k_f])
					var s0 := in_rows[ii_f] * fstride
					var d0 := k_f * dst_stride
					for q in c_off:
						ibuf[d0 + q] = fbuf[s0 + q]
					ibuf[d0 + c_off] = in_ru[ii_f]
					ibuf[d0 + c_off + 1] = in_fao[ii_f]
					ibuf[d0 + c_off + 2] = 0.0
					ibuf[d0 + c_off + 3] = 0.0
					var ipv := Vector3(fbuf[s0 + 3], fbuf[s0 + 7], fbuf[s0 + 11])
					ipts[k_f] = ipv
					lo_f = lo_f.min(ipv)
					hi_f = hi_f.max(ipv)
				var half_f := (hi_f - lo_f).length() * 0.5
				var t_mmi: MultiMeshInstance3D
				var t_mm: MultiMesh
				if fci == 0:
					t_mmi = fmmi
					t_mm = fmm
					t_mm.instance_count = 0
					t_mm.use_colors = had_col
					t_mm.use_custom_data = true
					t_mm.instance_count = cnt_f
				else:
					t_mm = MultiMesh.new()
					t_mm.transform_format = MultiMesh.TRANSFORM_3D
					t_mm.use_colors = had_col
					t_mm.use_custom_data = true
					t_mm.mesh = fmm.mesh
					t_mm.instance_count = cnt_f
					t_mmi = MultiMeshInstance3D.new()
					t_mmi.name = "%s_cell_%d" % [fmmi.name, fci]
					t_mmi.multimesh = t_mm
					t_mmi.set_meta("krator", km_i)
					m_items.add_child(t_mmi)
				t_mm.buffer = ibuf
				t_mmi.material_override = fmat
				t_mmi.layers = INDOOR_LAYER
				t_mmi.visibility_range_end = 185.0 + half_f
				t_mmi.visibility_range_end_margin = 20.0
				t_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				t_mmi.set_meta("furn_pts", ipts)
				indoor_nodes.append(t_mmi)
				fci += 1

	# Snap exported lamp positions in imeta["lights"]["lamps"] to exact 3D flame tips of candles, floor lamps & hanging lanterns
	var lamps_arr: Array = L_init.get("lamps", [])
	var snapped_lamps := 0
	for li in lamps_arr.size():
		var rl_e = lamps_arr[li]
		if not (rl_e is Array) or (rl_e as Array).size() < 6:
			continue
		var l_arr := rl_e as Array
		var l_room := str(l_arr[5])
		if l_room.begins_with("ward.servants.k0.home-") and absf(float(l_arr[2]) - (-128.0)) < 1.25:
			l_arr[2] = float(l_arr[2]) - 3.10
		if not glow_tips_by_room.has(l_room):
			continue
		var lp_cur := Vector3(float(l_arr[0]), float(l_arr[1]), float(l_arr[2]))
		var tips: Array = glow_tips_by_room[l_room]
		var best_tip := lp_cur
		var best_d2 := 1.35 * 1.35
		for tv_raw in tips:
			var tv: Vector3 = tv_raw
			var dx_t := tv.x - lp_cur.x
			var dz_t := tv.z - lp_cur.z
			var dy_t := tv.y - lp_cur.y
			if absf(dy_t) > 2.2:
				continue
			var d2_xz := dx_t * dx_t + dz_t * dz_t + (dy_t * 0.25) * (dy_t * 0.25)
			if d2_xz < best_d2:
				best_d2 = d2_xz
				best_tip = tv
		if best_tip != lp_cur:
			l_arr[0] = snappedf(best_tip.x, 0.001)
			l_arr[1] = snappedf(best_tip.y, 0.001)
			l_arr[2] = snappedf(best_tip.z, 0.001)
			snapped_lamps += 1

	if not flame_halo_tips.is_empty() and m_items != null:
		_ensure_flame_halo_assets()
		var hmm := MultiMesh.new()
		hmm.transform_format = MultiMesh.TRANSFORM_3D
		hmm.mesh = _flame_halo_quad
		hmm.instance_count = flame_halo_tips.size()
		var hbuf := PackedFloat32Array()
		hbuf.resize(flame_halo_tips.size() * 12)
		var hpts := PackedVector3Array()
		hpts.resize(flame_halo_tips.size())
		var h_lo := Vector3(INF, INF, INF)
		var h_hi := Vector3(-INF, -INF, -INF)
		for hi_f in flame_halo_tips.size():
			var hv: Vector4 = flame_halo_tips[hi_f]
			var ho := hi_f * 12
			var hr := hv.w
			hbuf[ho + 0] = hr; hbuf[ho + 3] = hv.x
			hbuf[ho + 5] = hr; hbuf[ho + 7] = hv.y
			hbuf[ho + 10] = hr; hbuf[ho + 11] = hv.z
			var hpv := Vector3(hv.x, hv.y, hv.z)
			hpts[hi_f] = hpv
			h_lo = h_lo.min(hpv)
			h_hi = h_hi.max(hpv)
		hmm.buffer = hbuf
		var hmmi := MultiMeshInstance3D.new()
		hmmi.name = "FlameTipHalos"
		hmmi.multimesh = hmm
		var hmat := ShaderMaterial.new()
		hmat.shader = _flame_halo_shader
		hmmi.material_override = hmat
		hmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hmmi.layers = INDOOR_LAYER
		hmmi.visibility_range_end = 55.0
		hmmi.visibility_range_end_margin = 10.0
		hmmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		hmmi.set_meta("furn_pts", hpts)
		hmmi.set_meta("furn_aabb", AABB(h_lo, h_hi - h_lo))
		m_items.add_child(hmmi)
		indoor_nodes.append(hmmi)

	var room_ceil_map := {}
	for e_c in entries:
		var bc_arr: PackedFloat32Array = e_c["b"]
		room_ceil_map[str(e_c["id"])] = bc_arr[4]
	imeta["_room_ceil_by_id"] = room_ceil_map

	var ms := (Time.get_ticks_usec() - t0) / 1000.0
	var st := {
		"materials": mat_list,
		"nodes": indoor_nodes,
		"room_tex": room_tex,
		"u_by_id": u_by_id,
		"mask_sun": true,
		"stats": {
			"setup_ms": snappedf(ms, 0.1),
			"rooms": entries.size(),
			"split_buckets": split_buckets,
			"indoor_tris": indoor_tris,
			"exterior_kept_tris": ext_kept_tris,
			"furn_indoor_inst": furn_indoor_inst,
			"furn_outdoor_inst": furn_outdoor_inst,
			"corner_ao_min": snappedf(corner_ao_min, 0.001),
			"corner_ao_max": snappedf(corner_ao_max, 0.001),
		}
	}
	mon.set_meta("stage7_interiors", st)
	return st


# L4: the indoor shader with the room's light as the surface's own ambient (IRRADIANCE and RADIANCE) in place of
# emission: the same text with its ambient_light_disabled line replaced by the define its fragment() reads. Made once.
static func ambient_shader() -> Shader:
	if _ambient_shader == null:
		var code := INTERIOR_SHADER.code
		if code.contains(AMBIENT_OFF_LINE) and code.contains("#ifdef K_ROOM_AMBIENT"):
			_ambient_shader = Shader.new()
			_ambient_shader.code = code.replace(AMBIENT_OFF_LINE, "render_mode cull_disabled;\n#define K_ROOM_AMBIENT")
		else:
			_ambient_shader = INTERIOR_SHADER
	return _ambient_shader


# every indoor material of a monastery onto the ambient variant, or back (krator/look.gd's room_ambient, through the
# stream). Returns how many it set
static func set_room_ambient(mon: Node3D, on: bool) -> int:
	if mon == null or not mon.has_meta("stage7_interiors"):
		return 0
	var st: Dictionary = mon.get_meta("stage7_interiors")
	var n := 0
	for m in st.get("materials", []):
		var sm := m as ShaderMaterial
		if sm != null:
			var is_two := bool(sm.get_meta("krator_twosided", false))
			if sm.shader == INTERIOR_SHADER or sm.shader == _ambient_shader or sm.shader == _twosided_shader or sm.shader == _twosided_ambient_shader:
				sm.shader = twosided_shader(on) if is_two else (ambient_shader() if on else INTERIOR_SHADER)
				n += 1
	st["room_ambient"] = on
	return n


static func update_uniforms(mon: Node3D, sun_day_factor: float, lamp_amb_scale: float, mask_sun := true, use_corner_ao := true) -> void:
	if mon == null or not mon.has_meta("stage7_interiors"):
		return
	var st: Dictionary = mon.get_meta("stage7_interiors")
	var mats: Array = st.get("materials", [])
	for m in mats:
		var sm := m as ShaderMaterial
		if sm != null:
			sm.set_shader_parameter("sun_day_factor", sun_day_factor)
			sm.set_shader_parameter("lamp_amb_scale", lamp_amb_scale)
			sm.set_shader_parameter("use_corner_ao", use_corner_ao)
	if bool(st.get("mask_sun", true)) != mask_sun:
		st["mask_sun"] = mask_sun
		var want_layer := INDOOR_LAYER if mask_sun else (1 | INDOOR_LAYER)
		for nd in st.get("nodes", []):
			if nd is VisualInstance3D:
				(nd as VisualInstance3D).layers = want_layer


# Exact GDScript twin of KROOMLIGHT.pickPool (Stage 7 I3: room-gated near-light pool + 2 shadowed hero lamps)
static func pick_pool(
	imeta: Dictionary,
	M: Dictionary,
	lp: Vector3,
	room_id: String,
	sun_up: float,
	max_lights: int,
	hero_shadows := 2
) -> Array:
	var rtab: Dictionary = imeta.get("room_table", {})
	var by_id: Dictionary = rtab.get("byId", {})
	if room_id == "" or not by_id.has(room_id):
		return []
	var wide_pool := max_lights > 12
	var row: Dictionary = by_id[room_id]
	var allowed := {room_id: 1}
	for p in row.get("portals", []):
		var pid := str(p)
		if not allowed.has(pid):
			allowed[pid] = 2
	if wide_pool:
		for p in row.get("portals", []):
			var prow: Dictionary = by_id.get(str(p), {})
			for p2 in prow.get("portals", []):
				var pid2 := str(p2)
				if not allowed.has(pid2):
					allowed[pid2] = 3

	var mat_at: Array = M.get("at", [0.0, 0.0, 0.0])
	var m_orig := Vector3(float(mat_at[0]), float(mat_at[1]), float(mat_at[2]))
	var ry := float(M.get("ry", 0.0))
	var m_rot := Basis(Vector3.UP, ry)
	var Ldict: Dictionary = imeta.get("lights", {})
	var night_k := 1.0 - clampf(sun_up, 0.0, 1.0)
	var win_reach := 110.0 if wide_pool else 26.0

	var w_cand := []
	if sun_up > 0.06 and not bool(row.get("vault", false)):
		for wl in Ldict.get("windows", []):
			if not (wl is Array) or (wl as Array).size() < 4:
				continue
			var wr := str(wl[3])
			if not allowed.has(wr):
				continue
			var tier: int = int(allowed[wr])
			var wp := Vector3(float(wl[0]), float(wl[1]), float(wl[2]))
			# optional [4] aperture (the open share: a jali), [5] sky (1: a skylight, a column of light down from wp):
			# as core/interiors/10-core-roomlight.js pickPool; a 4-element window is what it was
			var ap := float(wl[4]) if (wl as Array).size() > 4 else 1.0
			var sky := (wl as Array).size() > 5 and int(wl[5]) == 1
			var d2 := wp.distance_squared_to(lp)
			if sky:
				var up := maxf(0.0, lp.y - wp.y)
				if up > 26.0:
					continue
				d2 = (wp.x - lp.x) * (wp.x - lp.x) + up * up + (wp.z - lp.z) * (wp.z - lp.z)
				wp.y = minf(wp.y, lp.y + SKY_FILL)
			if d2 > win_reach * win_reach:
				continue
			var wd := sqrt(d2)
			var wfade := (1.0 - smoothstep(85.0, 110.0, wd)) if wide_pool else 1.0
			var pen := 1.0 if tier == 1 else (3.2 if tier == 2 else 6.0)
			w_cand.append({
				"score": d2 * pen,
				"reg_pos": m_orig + m_rot * wp,
				"color": Color(0.88, 0.93, 1.0),
				"energy": 1.25 * sun_up * (1.0 if tier == 1 else (0.55 if tier == 2 else 0.35)) * ap * wfade,
				"range": 15.0,
				"shadow": false,
				"specular": 0.0,
				"kind": "window",
				"room": wr,
			})
		w_cand.sort_custom(func(a, b): return float(a["score"]) < float(b["score"]))

	var chosen := []
	var max_w := mini(12 if wide_pool else 4, max_lights / 2)
	for wi in mini(max_w, w_cand.size()):
		chosen.append(w_cand[wi])

	var eff_night := maxf(night_k, clampf(1.0 - float(row.get("daylight", 0.0)) * 4.0, 0.0, 1.0))
	var crowd_k := 1.0
	if wide_pool:
		var room_lamp_n := 0
		for rl_cnt in Ldict.get("lamps", []):
			if rl_cnt is Array and (rl_cnt as Array).size() >= 6 and str(rl_cnt[5]) == room_id:
				room_lamp_n += 1
		# Normalize per-lamp intensity when 20..71 votive/ceiling lamps in one room are all active together
		crowd_k = clampf(pow(8.0 / float(maxi(room_lamp_n, 8)), 0.44), 0.36, 1.0)
	var l_cand := []
	for rl in Ldict.get("lamps", []):
		if not (rl is Array) or (rl as Array).size() < 6:
			continue
		var lr := str(rl[5])
		if not allowed.has(lr):
			continue
		var ltier: int = int(allowed[lr])
		var rp := Vector3(float(rl[0]), float(rl[1]), float(rl[2]))
		var ld2 := rp.distance_squared_to(lp)
		if not wide_pool:
			if ld2 > 28.0 * 28.0:
				continue
		else:
			# Whole-room invariant: ALL lamps in the eye's room stay lit together regardless of distance across the hall;
			# portal-linked adjacent rooms stay visible out to 125 m with a smooth fade past 95 m.
			if ltier > 1 and ld2 > 125.0 * 125.0:
				continue
		var ld := sqrt(ld2)
		var lfade := 1.0
		if wide_pool and ltier > 1:
			lfade = 1.0 - smoothstep(95.0, 125.0, ld)
		var amp := float(rl[3])
		var lrng := maxf(7.5, float(rl[4]) * (1.06 if wide_pool else 1.18))
		var lpen := (0.02 if wide_pool else 0.5) if ltier == 1 else (2.8 if ltier == 2 else 5.5)
		var e_base := (0.54 + 0.82 * eff_night) * (crowd_k if ltier == 1 else 0.65) if wide_pool else (0.78 + 1.15 * eff_night)
		l_cand.append({
			"score": ld2 * lpen / maxf(0.35, amp),
			"in_eye_room": ltier == 1,
			"local_y": rp.y,
			"reg_pos": m_orig + m_rot * rp,
			"color": Color(1.0, 0.76, 0.44),
			"energy": amp * e_base * (1.0 if ltier == 1 else (0.60 if ltier == 2 else 0.38)) * lfade,
			"range": lrng,
			"shadow": false,
			"specular": 0.03 if ltier == 1 else 0.0,
			"kind": "lamp",
			"room": lr,
		})
	l_cand.sort_custom(func(a, b): return float(a["score"]) < float(b["score"]))

	var ceil_map: Dictionary = imeta.get("_room_ceil_by_id", {})
	var rem := maxi(0, max_lights - chosen.size())
	var shad_left := hero_shadows
	for qi in mini(rem, l_cand.size()):
		var pick: Dictionary = l_cand[qi]
		if bool(pick["in_eye_room"]) and shad_left > 0:
			pick["shadow"] = true
			var r_ceil := float(ceil_map.get(str(pick["room"]), 1e9))
			if float(pick.get("local_y", -1e9)) > r_ceil - 0.28:
				var drop := float(pick["local_y"]) - (r_ceil - 0.30)
				pick["reg_pos"] = (pick["reg_pos"] as Vector3) - Vector3(0.0, drop, 0.0)
			shad_left -= 1
		chosen.append(pick)
	return chosen
