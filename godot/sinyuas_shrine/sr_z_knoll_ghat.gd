extends RefCounted
## ZONE I: knoll_ghat — WEAVERS' KNOLL OVERLOOK, TOWN GHAT PIER (BERTH A), BELL TOWER & PUNT FERRY!
## Also constructs the continuous shallow Lake Erehwon turquoise bay (y = 0.0 m), sculpted silt bed
## (y = -2.20 m) with submerged ancient stone pier footings & gliding koi, shoreline totora reed-beds,
## marsh willows, distant lakeside hills, and the articulated Berth A Mooring Gate!

const SrPlan := preload("res://sinyuas_shrine/sr_plan.gd")
const Parts := preload("res://sinyuas_shrine/sr_parts.gd")


static func _make_gate(z: Node3D, name_s: String, pos: Vector3, yaw: float, lmask: int) -> AnimatableBody3D:
	var ab := AnimatableBody3D.new()
	ab.name = name_s
	ab.position = pos
	ab.rotation.y = yaw
	ab.sync_to_physics = false
	z.add_child(ab)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = Vector3(3.10, 1.40, 0.36)
	cs.shape = bs; cs.position = Vector3(0.0, 0.70, 0.0)
	ab.add_child(cs)
	var m_cedar := StandardMaterial3D.new(); m_cedar.albedo_color = Color(0.50, 0.30, 0.16); m_cedar.roughness = 0.74
	var m_rope := StandardMaterial3D.new(); m_rope.albedo_color = Color(0.16, 0.30, 0.62); m_rope.roughness = 0.80
	for ry: float in [0.46, 0.88]:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new(); bm.size = Vector3(2.90, 0.10, 0.12)
		mi.mesh = bm; mi.material_override = m_cedar if ry > 0.7 else m_rope
		mi.position = Vector3(0.0, ry, 0.0); mi.layers = lmask; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		ab.add_child(mi)
	return ab


static func build(z: Node3D) -> void:
	var k: RefCounted = z.get("kit")
	var host: Node = z.get("host")
	var lmask := int(z.call("layers"))
	var py := SrPlan.PIER_Y
	var ky := SrPlan.KNOLL_Y

	# ---- 1. Continuous Shallow Lake Erehwon Lagoon Water, Split Silt Bed, Deep Section Poché & Submerged Ancient Footings!
	# Silt bed (y = -2.90..-2.20 m) AND deep architectural section poché bedrock (y = -24.0..-2.92 m)
	# BOTH cleanly split into 4 quadrants at x = 0.0 AND z = 11.70 -> airtight solid earth in Shots 19 & 20 (ZERO bottom edge gap!)
	for qx: Array in [[-42.0, 84.0], [42.0, 84.0]]:
		for qz: Array in [[-26.65, 76.70], [38.35, 53.30]]:
			k.call("bx", "sr.silt",  Vector3(float(qx[0]), -2.55, float(qz[0])), Vector3(float(qx[1]),  0.70, float(qz[1])), false)
			k.call("bx", "sr.poche", Vector3(float(qx[0]), -13.46, float(qz[0])), Vector3(float(qx[1]), 21.08, float(qz[1])), false)
	# Grounded mossy basalt pier-footing collars seated cleanly around Berth A's waterfront stilt bases (ZERO isolated lakebed blocks!)
	for px_c: float in [-13.2, -8.4, -3.6, 3.6, 8.4, 13.2]:
		k.call("cyl", "sr.stone.anc", Vector3(px_c, -2.02, 26.4), 0.44, 0.40, 8, false)
	# Swimming golden & pearl lotus_koi_carp across the shallow turquoise lagoon (100% outside all 4 berths' dry bilge cavities!)
	for koi_d: Array in [
		[Vector3(-4.2, -0.32, 23.6), 0.6, true],  [Vector3(3.8, -0.28, 24.0), -0.9, false],
		[Vector3(-12.5, -0.30, 14.0), 1.4, true], [Vector3(13.0, -0.32, 12.0), -1.8, true],
		[Vector3(-16.5, -0.28, -8.0), 0.3, false],[Vector3(15.5, -0.30, -9.0), 2.1, true],
		[Vector3(-16.5, -0.32, 19.5), 0.4, true], [Vector3(16.0, -0.30, 18.5), -2.4, false],
		[Vector3(-19.5, -0.34, 4.0), 1.8, true],  [Vector3(19.0, -0.30, 5.0), -0.7, true],
	]:
		Parts.koi_fish(k, koi_d[0] as Vector3, float(koi_d[1]), bool(koi_d[2]))

	# Shimmering Lake Erehwon water surface (y = 0.0 m) using dynamic hull-cutout organic ripple shader:
	# Deep jade-emerald to muted coastal-teal depth absorption, soft sky reflection, capillary ripples & gentle hull waterline foam!
	var w_sh := Shader.new()
	w_sh.code = """shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;
uniform mat4 vessel_inv = mat4(1.0);
uniform float time_s = 0.0;
varying vec3 wpos;
float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 lp = (vessel_inv * vec4(wpos, 1.0)).xyz;
	if (lp.x > -5.75 && lp.x < 7.45 && lp.z > -6.15 && lp.z < 9.15) {
		discard;
	}
	vec2 uv = wpos.xz;
	float n1 = vnoise(uv * 0.18 + vec2(time_s * 0.14, -time_s * 0.11));
	float n2 = vnoise(uv * 0.52 + vec2(-time_s * 0.18, time_s * 0.16));
	float n3 = vnoise(uv * 1.40 + vec2(time_s * 0.28, time_s * 0.22));
	float n4 = vnoise(uv * 3.10 + vec2(-time_s * 0.36, -time_s * 0.20));
	float rip = n1 * 0.40 + n2 * 0.32 + n3 * 0.18 + n4 * 0.10;
	float r = length(uv);
	float lagoon_k = clamp(1.0 - smoothstep(14.0, 48.0, r), 0.0, 1.0);
	float pier_edge = clamp((max(abs(uv.x), abs(uv.y)) - 19.5) / 6.5, 0.0, 1.0);
	vec3 deep_c = vec3(0.012, 0.088, 0.145);
	vec3 mid_c  = vec3(0.022, 0.155, 0.205);
	vec3 edge_c = vec3(0.016, 0.098, 0.110);
	vec3 col = mix(deep_c, mid_c, lagoon_k);
	col = mix(col, edge_c, pier_edge * 0.68);
	col += vec3(0.018, 0.042, 0.046) * (rip - 0.48);
	// Subtle narrow waterline lapping ring hugging the floating Shrine hull (zero bright cyan mist pool at night vigil!)
	float hx = max(abs(lp.x) - 7.75, 0.0);
	float hz = max(abs(lp.z - 0.2) - 13.05, 0.0);
	float hd = length(vec2(hx, hz));
	float hull_foam = smoothstep(0.58, 0.04, hd) * smoothstep(0.42, 0.78, n2 * 0.55 + n3 * 0.45);
	col = mix(col, vec3(0.20, 0.36, 0.42), hull_foam * 0.26);
	float fres = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.4);
	col = mix(col, vec3(0.11, 0.24, 0.32), fres * 0.34);
	ALBEDO = col;
	ROUGHNESS = 0.22 + 0.12 * n2 + hull_foam * 0.20;
	METALLIC = 0.08;
	SPECULAR = 0.38;
	NORMAL_MAP = vec3(0.5 + (n2 - 0.5) * 0.14, 0.5 + (n3 - 0.5) * 0.14, 1.0);
}
"""
	var wmat := ShaderMaterial.new()
	wmat.shader = w_sh
	var wmi := MeshInstance3D.new()
	wmi.name = "LagoonWater"
	var wpm := PlaneMesh.new()
	wpm.size = Vector2(360.0, 360.0)
	wpm.subdivide_width = 4
	wpm.subdivide_depth = 4
	wmi.mesh = wpm
	wmi.material_override = wmat
	wmi.position = Vector3(0.0, 0.0, 0.0)
	wmi.layers = lmask
	wmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(wmi)
	z.set_meta("lagoon_water_mat", wmat)

	# Seamless Single-Layer Translucent Architectural Section Water (toggled individually per cut during Shots 19 & 20!)
	# Built as TWO independently toggled single-sided flat cut-plane sheets (SectionWaterNS at x=0.00, SectionWaterEW at z=11.70) ->
	# ZERO overlapping alpha layers, ZERO perpendicular edge-on seam, crisp jade waterline contrast!
	var sw_node := Node3D.new()
	sw_node.name = "SectionWaterPoche"
	sw_node.visible = false
	z.add_child(sw_node)
	var m_sw := StandardMaterial3D.new()
	m_sw.albedo_color = Color(0.04, 0.36, 0.50, 0.58)
	m_sw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_sw.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_sw.roughness = 0.25
	m_sw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var m_sw_top := StandardMaterial3D.new()
	m_sw_top.albedo_color = Color(0.24, 0.72, 0.80, 0.82)
	m_sw_top.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_sw_top.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_sw_top.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	# Sheet 1 (Shot 19 N-S Longitudinal Cut at x = 0.00): 3 flush edge-to-edge water spans notched cleanly under hull keel!
	var st_ns := SurfaceTool.new()
	st_ns.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_ns_top := SurfaceTool.new()
	st_ns_top.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ns_r: Array in [
		[18.65, 34.40, -2.18,  0.00],   # South of Shrine pontoon right up to Knoll seawall (z=34.4)
		[ 3.35, 18.65, -2.18, -1.04],   # Continuous water directly beneath Shrine keel (1.14 m buoyant draft!)
		[-54.0,  3.35, -2.18,  0.00],   # North of Shrine pontoon across lagoon & Berth D
	]:
		var z0 := float(ns_r[0]); var z1 := float(ns_r[1]); var y0 := float(ns_r[2]); var y1 := float(ns_r[3])
		st_ns.set_normal(Vector3(1, 0, 0))
		st_ns.add_vertex(Vector3(0.00, y0, z1)); st_ns.add_vertex(Vector3(0.00, y0, z0)); st_ns.add_vertex(Vector3(0.00, y1, z0))
		st_ns.add_vertex(Vector3(0.00, y0, z1)); st_ns.add_vertex(Vector3(0.00, y1, z0)); st_ns.add_vertex(Vector3(0.00, y1, z1))
		if y1 > -0.1:
			st_ns_top.set_normal(Vector3(1, 0, 0))
			st_ns_top.add_vertex(Vector3(0.005, -0.05, z1)); st_ns_top.add_vertex(Vector3(0.005, -0.05, z0)); st_ns_top.add_vertex(Vector3(0.005, 0.05, z0))
			st_ns_top.add_vertex(Vector3(0.005, -0.05, z1)); st_ns_top.add_vertex(Vector3(0.005, 0.05, z0)); st_ns_top.add_vertex(Vector3(0.005, 0.05, z1))
	var ns_grp := Node3D.new(); ns_grp.name = "SectionWaterNS"; sw_node.add_child(ns_grp)
	var mi_ns := MeshInstance3D.new()
	mi_ns.mesh = st_ns.commit(); mi_ns.material_override = m_sw
	mi_ns.layers = lmask; mi_ns.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi_ns.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ns_grp.add_child(mi_ns)
	var mi_nst := MeshInstance3D.new()
	mi_nst.mesh = st_ns_top.commit(); mi_nst.material_override = m_sw_top
	mi_nst.layers = lmask; mi_nst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi_nst.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ns_grp.add_child(mi_nst)
	# Sheet 2 (Shot 20 E-W Transverse Cut at z = 11.70): 3 flush edge-to-edge water spans notched cleanly under hull keel!
	var st_ew := SurfaceTool.new()
	st_ew.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_ew_top := SurfaceTool.new()
	st_ew_top.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ew_r: Array in [
		[-58.0, -5.75, -2.18,  0.00],   # West bay under Dye Workshop & Boardwalk pilings
		[-5.75,  7.45, -2.18, -1.04],   # Continuous water directly beneath Shrine pontoon keel
		[ 7.45, 58.00, -2.18,  0.00],   # East bay under East Boardwalk pilings
	]:
		var x0 := float(ew_r[0]); var x1 := float(ew_r[1]); var y0 := float(ew_r[2]); var y1 := float(ew_r[3])
		st_ew.set_normal(Vector3(0, 0, 1))
		st_ew.add_vertex(Vector3(x0, y0, 11.70)); st_ew.add_vertex(Vector3(x1, y0, 11.70)); st_ew.add_vertex(Vector3(x1, y1, 11.70))
		st_ew.add_vertex(Vector3(x0, y0, 11.70)); st_ew.add_vertex(Vector3(x1, y1, 11.70)); st_ew.add_vertex(Vector3(x0, y1, 11.70))
		if y1 > -0.1:
			st_ew_top.set_normal(Vector3(0, 0, 1))
			st_ew_top.add_vertex(Vector3(x0, -0.05, 11.71)); st_ew_top.add_vertex(Vector3(x1, -0.05, 11.71)); st_ew_top.add_vertex(Vector3(x1, 0.05, 11.71))
			st_ew_top.add_vertex(Vector3(x0, -0.05, 11.71)); st_ew_top.add_vertex(Vector3(x1, 0.05, 11.71)); st_ew_top.add_vertex(Vector3(x0, 0.05, 11.71))
	var ew_grp := Node3D.new(); ew_grp.name = "SectionWaterEW"; sw_node.add_child(ew_grp)
	var mi_ew := MeshInstance3D.new()
	mi_ew.mesh = st_ew.commit(); mi_ew.material_override = m_sw
	mi_ew.layers = lmask; mi_ew.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi_ew.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ew_grp.add_child(mi_ew)
	var mi_ewt := MeshInstance3D.new()
	mi_ewt.mesh = st_ew_top.commit(); mi_ewt.material_override = m_sw_top
	mi_ewt.layers = lmask; mi_ewt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi_ewt.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ew_grp.add_child(mi_ewt)
	z.set_meta("section_water", sw_node)

	# ---- 2. Exterior Scenery Node (procedural textured lakeside hills, wetland reed-shoals, shoreline tree silhouettes & Erehwon dome!)
	var sc_node := Node3D.new()
	sc_node.name = "ExteriorScenery"
	z.add_child(sc_node)
	z.set_meta("exterior_scenery", sc_node)
	var ridge_sh := Shader.new()
	ridge_sh.code = """shader_type spatial;
render_mode cull_disabled, fog_disabled;
uniform vec3 col_low  = vec3(0.045, 0.135, 0.070);
uniform vec3 col_mid  = vec3(0.105, 0.195, 0.115);
uniform vec3 col_rock = vec3(0.210, 0.225, 0.245);
uniform vec3 col_peak = vec3(0.420, 0.455, 0.500);
uniform vec3 col_haze = vec3(0.210, 0.335, 0.450);
uniform float haze_k  = 0.12;
varying vec3 wp;
varying vec3 wn;
float h21(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float n1 = vn(wp.xz * 0.048 + vec2(wp.y * 0.16));
	float n2 = vn(wp.xz * 0.185 + vec2(wp.y * 0.42));
	float n3 = vn(wp.xz * 0.520 - vec2(wp.y * 0.68));
	float ridge_fold = abs(sin(wp.x * 0.068 + wp.z * 0.056 + n1 * 4.4));
	float strata = sin(wp.y * 1.55 + n1 * 4.5 + n2 * 2.4) * 0.5 + 0.5;
	float elev = clamp((wp.y + 0.4) / 28.0, 0.0, 1.0);
	float steep = clamp(1.0 - abs(wn.y), 0.0, 1.0);
	// Deep conifer foothills -> dark olive timberline -> striated blue-slate alpine rock -> crisp crest highlights!
	vec3 c = mix(col_low, col_mid, smoothstep(0.06, 0.44, elev + (n1 - 0.5) * 0.34));
	float rock_k = smoothstep(0.20, 0.52, steep * 0.78 + elev * 0.50 + n2 * 0.30 + strata * 0.28);
	c = mix(c, col_rock, rock_k * 0.86);
	c = mix(c, col_peak, smoothstep(0.72, 0.98, elev + (n2 - 0.5) * 0.20) * 0.52);
	c *= (0.54 + 0.34 * ridge_fold + 0.26 * n3);
	c = mix(c, col_haze, clamp(haze_k + elev * 0.10, 0.0, 0.36));
	ALBEDO = c;
	ROUGHNESS = 0.96;
}
"""
	var m_near_ridge := ShaderMaterial.new(); m_near_ridge.shader = ridge_sh
	m_near_ridge.set_shader_parameter("haze_k", 0.10)
	var m_far_ridge := ShaderMaterial.new(); m_far_ridge.shader = ridge_sh
	m_far_ridge.set_shader_parameter("col_low",  Vector3(0.065, 0.145, 0.175))
	m_far_ridge.set_shader_parameter("col_mid",  Vector3(0.115, 0.195, 0.245))
	m_far_ridge.set_shader_parameter("col_rock", Vector3(0.205, 0.245, 0.310))
	m_far_ridge.set_shader_parameter("col_peak", Vector3(0.410, 0.475, 0.555))
	m_far_ridge.set_shader_parameter("haze_k",   0.22)
	var shoal_sh := Shader.new()
	shoal_sh.code = """shader_type spatial;
render_mode fog_disabled;
varying vec3 wp;
float h21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n1 = vn(wp.xz * 0.45);
	float n2 = vn(wp.xz * 1.40);
	float wet = smoothstep(0.45, -0.05, wp.y);
	vec3 grass = mix(vec3(0.14, 0.26, 0.12), vec3(0.26, 0.36, 0.17), n1 * 0.65 + n2 * 0.35);
	vec3 bank  = vec3(0.18, 0.17, 0.13);
	vec3 c = mix(grass, bank, wet * 0.75);
	float dist_k = clamp((length(wp.xz) - 65.0) / 140.0, 0.0, 0.30);
	c = mix(c, vec3(0.36, 0.50, 0.60), dist_k);
	ALBEDO = c;
	ROUGHNESS = 0.94;
}
"""
	var m_shoal      := ShaderMaterial.new(); m_shoal.shader = shoal_sh
	var m_dome       := StandardMaterial3D.new(); m_dome.albedo_color       = Color(0.92, 0.74, 0.30); m_dome.metallic = 0.78; m_dome.roughness = 0.28
	var m_cit        := StandardMaterial3D.new(); m_cit.albedo_color        = Color(0.76, 0.68, 0.54); m_cit.roughness  = 0.84
	# Continuous 360-degree 4-ring sculpted forested foothills & alpine mountain ridges encircling Lake Erehwon!
	for tier: Array in [
		[152.0, 198.0, 18.5, 0.25, m_near_ridge],
		[212.0, 268.0, 36.0, 1.55, m_far_ridge],
	]:
		var r_in := float(tier[0])
		var r_out := float(tier[1])
		var h_max := float(tier[2])
		var ph := float(tier[3])
		var st_m := SurfaceTool.new()
		st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
		var segs := 180
		var ring_b := PackedVector3Array()
		var ring_f := PackedVector3Array()
		var ring_c := PackedVector3Array()
		var ring_o := PackedVector3Array()
		for i in segs + 1:
			var ang := float(i) * TAU / float(segs)
			var ca := cos(ang); var sa := sin(ang)
			# Gentle saddle behind East Erehwon Golden Pleasure-Dome (ang ~ -0.105) so golden skyline reads cleanly!
			var e_dip := 1.0 - 0.44 * exp(-pow(wrapf(ang + 0.105, -PI, PI) / 0.42, 2.0))
			var w := 0.44 + 0.24 * sin(ang * 3.0 + ph) + 0.17 * sin(ang * 7.0 - ph * 1.4) + 0.11 * cos(ang * 15.0 + ph * 0.7) + 0.08 * sin(ang * 31.0) + 0.05 * cos(ang * 53.0 - ph)
			var hh := maxf(2.6, h_max * clampf(w, 0.16, 1.15) * e_dip)
			var fh := hh * (0.38 + 0.14 * sin(ang * 19.0 + ph * 2.1))
			var r_foot := lerpf(r_in, r_out, 0.24 + 0.06 * cos(ang * 11.0 - ph))
			var r_mid  := lerpf(r_in, r_out, 0.52 + 0.12 * sin(ang * 5.0 + ph))
			ring_b.append(Vector3(ca * r_in, -2.2, sa * r_in))
			ring_f.append(Vector3(ca * r_foot, fh, sa * r_foot))
			ring_c.append(Vector3(ca * r_mid, hh, sa * r_mid))
			ring_o.append(Vector3(ca * r_out, -2.2, sa * r_out))
		for i in segs:
			st_m.add_vertex(ring_b[i]); st_m.add_vertex(ring_f[i]); st_m.add_vertex(ring_f[i + 1])
			st_m.add_vertex(ring_b[i]); st_m.add_vertex(ring_f[i + 1]); st_m.add_vertex(ring_b[i + 1])
			st_m.add_vertex(ring_f[i]); st_m.add_vertex(ring_c[i]); st_m.add_vertex(ring_c[i + 1])
			st_m.add_vertex(ring_f[i]); st_m.add_vertex(ring_c[i + 1]); st_m.add_vertex(ring_f[i + 1])
			st_m.add_vertex(ring_c[i]); st_m.add_vertex(ring_o[i]); st_m.add_vertex(ring_o[i + 1])
			st_m.add_vertex(ring_c[i]); st_m.add_vertex(ring_o[i + 1]); st_m.add_vertex(ring_c[i + 1])
		st_m.generate_normals()
		var rmi := MeshInstance3D.new()
		rmi.mesh = st_m.commit()
		rmi.material_override = tier[4] as Material
		rmi.layers = lmask; rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		sc_node.add_child(rmi)
	# Lush outer reed-shoal islets & varied lakeside cypress, weeping-willow & alder groves framing Lake Erehwon!
	# Western sandbars sit well clear of the Steward's Scales Pavilion 4-pane window sightline (Shot 09)!
	var grove_sh := Shader.new()
	grove_sh.code = """shader_type spatial;
render_mode fog_disabled;
varying vec3 wp;
varying vec3 wn;
float h21(vec2 p) { p = fract(p * vec2(127.1, 311.7)); p += dot(p, p + 34.5); return fract(p.x * p.y); }
float vn(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	float n1 = vn(wp.xz * 0.85 + vec2(wp.y * 1.4));
	float n2 = vn(wp.xz * 2.60 - vec2(wp.y * 2.1));
	float dapple = n1 * 0.55 + n2 * 0.45;
	vec3 deep_leaf = vec3(0.07, 0.16, 0.08);
	vec3 mid_leaf  = vec3(0.15, 0.28, 0.13);
	vec3 sun_leaf  = vec3(0.28, 0.40, 0.17);
	vec3 c = mix(deep_leaf, mid_leaf, smoothstep(0.20, 0.62, dapple));
	c = mix(c, sun_leaf, smoothstep(0.56, 0.86, dapple) * clamp(wn.y * 0.6 + 0.5, 0.0, 1.0));
	c *= (0.68 + 0.36 * clamp(wn.y * 0.5 + 0.5, 0.0, 1.0));
	float dist_k = clamp((length(wp.xz) - 70.0) / 150.0, 0.0, 0.26);
	c = mix(c, vec3(0.36, 0.52, 0.62), dist_k);
	ALBEDO = c;
	ROUGHNESS = 0.92;
}
"""
	var m_grove_leaf := ShaderMaterial.new(); m_grove_leaf.shader = grove_sh
	var m_trunk_d := StandardMaterial3D.new(); m_trunk_d.albedo_color = Color(0.22, 0.15, 0.10); m_trunk_d.roughness = 0.94
	var m_shore_reed := StandardMaterial3D.new(); m_shore_reed.albedo_color = Color(0.34, 0.44, 0.20); m_shore_reed.roughness = 0.90
	for ish: Array in [
		[Vector3(-76.0, -0.55, -62.0), 17.0, 1.6, Vector3(1.3, 1.0, 0.72), 0.4],
		[Vector3( 74.0, -0.55, -68.0), 19.0, 1.7, Vector3(1.2, 1.0, 0.78), 1.1],
		[Vector3( 82.0, -0.55,  24.0), 17.0, 1.5, Vector3(0.8, 1.0, 1.35), 0.2],
		[Vector3(-78.0, -0.55,  38.0), 15.0, 1.5, Vector3(1.1, 1.0, 0.80), 0.9],
		[Vector3( 18.0, -0.55, -88.0), 22.0, 1.8, Vector3(1.4, 1.0, 0.65), -0.3],
		[Vector3(-26.0, -0.55, -86.0), 19.0, 1.6, Vector3(1.2, 1.0, 0.70), 0.5],
		[Vector3(-112.0, -0.55, -36.0), 18.0, 1.6, Vector3(0.95, 1.0, 1.25), 0.3],
		[Vector3(-108.0, -0.55,  24.0), 16.0, 1.5, Vector3(0.85, 1.0, 1.20), -0.2],
		[Vector3( 56.0, -0.55, -96.0), 18.0, 1.7, Vector3(1.3, 1.0, 0.72), -0.8],
		[Vector3(-56.0, -0.55, -92.0), 17.0, 1.6, Vector3(1.2, 1.0, 0.76), 0.7],
	]:
		var sp_c: Vector3 = ish[0] as Vector3
		var sp_r := float(ish[1])
		var sm := MeshInstance3D.new()
		var scm := SphereMesh.new(); scm.radius = sp_r; scm.height = float(ish[2]) * 2.0; scm.radial_segments = 16; scm.rings = 6
		sm.mesh = scm; sm.material_override = m_shoal; sm.position = sp_c; sm.scale = ish[3] as Vector3; sm.rotation.y = float(ish[4])
		sm.layers = lmask; sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		sc_node.add_child(sm)
		# Varied multi-species shoreline groves: tall tiered cypresses + weeping willow bough crowns + low lakeside alder shrubs + reed fringes!
		for gi in 8:
			var ga := float(gi) * (TAU / 8.0) + float(ish[4]) * 1.3 + float(gi % 3) * 0.22
			var rad_t := sp_r * (0.22 + float((gi * 3) % 5) * 0.13)
			var tx := sp_c.x + cos(ga) * rad_t
			var tz := sp_c.z + sin(ga) * rad_t * 0.75
			var is_cypress := (gi % 3 == 0)
			var is_shrub := (gi >= 6)
			if is_shrub:
				var sb := MeshInstance3D.new(); var sbm := SphereMesh.new(); sbm.radius = 1.9 + float(gi % 2) * 0.6; sbm.height = 2.4; sbm.radial_segments = 7; sbm.rings = 4
				sb.mesh = sbm; sb.material_override = m_grove_leaf; sb.position = Vector3(tx, 1.15, tz); sb.scale = Vector3(1.2, 0.85, 0.95); sb.rotation.y = ga
				sb.layers = lmask; sb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sb.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				sc_node.add_child(sb)
				continue
			var th := (5.8 + float(gi % 3) * 1.6) if is_cypress else (3.8 + float(gi % 3) * 1.1)
			var tr := MeshInstance3D.new(); var trm := CylinderMesh.new(); trm.top_radius = 0.18; trm.bottom_radius = 0.42; trm.height = th; trm.radial_segments = 6
			tr.mesh = trm; tr.material_override = m_trunk_d; tr.position = Vector3(tx, th * 0.5 - 0.1, tz)
			tr.layers = lmask; tr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tr.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			sc_node.add_child(tr)
			if is_cypress:
				# Multi-tiered organic lakeside cypress / cedar silhouette (4 staggered tapered bough tiers!)
				for ti_c in 4:
					var tf := float(ti_c) / 3.0
					var c_r := lerpf(2.3, 0.72, tf) + float((gi + ti_c) % 2) * 0.25
					var c_h := lerpf(2.6, 1.9, tf)
					var cy_m := MeshInstance3D.new(); var cym := CylinderMesh.new()
					cym.top_radius = c_r * 0.18; cym.bottom_radius = c_r; cym.height = c_h; cym.radial_segments = 7
					cy_m.mesh = cym; cy_m.material_override = m_grove_leaf
					cy_m.position = Vector3(tx + cos(ga + tf * 2.0) * 0.22, th * 0.45 + tf * (th * 0.72), tz + sin(ga + tf * 2.0) * 0.22)
					cy_m.rotation.y = ga + tf * 1.1
					cy_m.layers = lmask; cy_m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cy_m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
					sc_node.add_child(cy_m)
			else:
				# Irregular weeping-willow crown with drooping vine fronds (ZERO flat mushroom caps!)
				for ci_g in 5:
					var ca := ga + float(ci_g) * 1.26
					var cr := 1.45 + float((gi + ci_g) % 3) * 0.42
					var ch := 1.35 + float((gi + ci_g) % 2) * 0.48
					var off_r := 0.25 if ci_g == 0 else (1.10 + float(ci_g % 2) * 0.55)
					var off_y := 1.10 if ci_g == 0 else (-0.30 + float(ci_g % 3) * 0.58)
					var cm := MeshInstance3D.new(); var csm := SphereMesh.new(); csm.radius = cr; csm.height = ch * 2.0; csm.radial_segments = 7; csm.rings = 4
					cm.mesh = csm; cm.material_override = m_grove_leaf
					cm.position = Vector3(tx + cos(ca) * off_r, th + off_y, tz + sin(ca) * off_r)
					cm.scale = Vector3(0.95, 1.15, 0.90); cm.rotation.y = ca
					cm.layers = lmask; cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
					sc_node.add_child(cm)
				for dr_i in 5:
					var da := ga + float(dr_i) * TAU / 5.0
					var dm := MeshInstance3D.new(); var dcm := CylinderMesh.new(); dcm.top_radius = 0.24; dcm.bottom_radius = 0.06; dcm.height = 2.4; dcm.radial_segments = 5
					dm.mesh = dcm; dm.material_override = m_grove_leaf
					dm.position = Vector3(tx + cos(da) * 1.65, th - 0.85, tz + sin(da) * 1.65)
					dm.layers = lmask; dm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
					sc_node.add_child(dm)
		# Shoreline reed-fringe tufts edging each sandbar water margin!
		for rf_i in 6:
			var rfa := float(rf_i) * TAU / 6.0 + float(ish[4])
			var rfx := sp_c.x + cos(rfa) * sp_r * 0.82
			var rfz := sp_c.z + sin(rfa) * sp_r * 0.62
			var rfm := MeshInstance3D.new(); var rfcm := CylinderMesh.new(); rfcm.top_radius = 0.75; rfcm.bottom_radius = 1.15; rfcm.height = 1.8; rfcm.radial_segments = 6
			rfm.mesh = rfcm; rfm.material_override = m_shore_reed; rfm.position = Vector3(rfx, 0.65, rfz)
			rfm.layers = lmask; rfm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rfm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			sc_node.add_child(rfm)
	# Distant sunlit silhouette of Erehwon's Golden Pleasure-Dome & lakeside terraces far to the East (+X)!
	var ep := MeshInstance3D.new(); var epb := BoxMesh.new(); epb.size = Vector3(14.0, 5.0, 22.0)
	ep.mesh = epb; ep.material_override = m_cit; ep.position = Vector3(170.0, 1.5, -18.0); ep.layers = lmask; ep.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sc_node.add_child(ep)
	var ed := MeshInstance3D.new()
	var es := SphereMesh.new(); es.radius = 6.2; es.height = 10.5
	ed.mesh = es; ed.material_override = m_dome; ed.position = Vector3(170.0, 6.2, -18.0)
	ed.layers = lmask; ed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sc_node.add_child(ed)
	for mz: float in [-26.5, -9.5]:
		var mt := MeshInstance3D.new(); var mtc := CylinderMesh.new(); mtc.top_radius = 0.9; mtc.bottom_radius = 1.4; mtc.height = 13.0; mtc.radial_segments = 8
		mt.mesh = mtc; mt.material_override = m_cit; mt.position = Vector3(168.0, 6.2, mz); mt.layers = lmask; mt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sc_node.add_child(mt)

	# ---- 3. Weavers' Knoll Panoramic Overlook (+4.50 m, X in [-18, +18], Z in [44, 53])
	# Split cleanly at x = 0.0 for airtight N-S longitudinal section cut with dark poché core grounded into silt bed!
	k.call("bx", "sr.stone.ghat", Vector3(-9.0, ky - 0.16, 48.5), Vector3(18.0, 0.32, 9.0), true)
	k.call("bx", "sr.stone.ghat", Vector3( 9.0, ky - 0.16, 48.5), Vector3(18.0, 0.32, 9.0), true)
	# Solid earth & wet-stone bluff foundation extending cleanly down to y = -2.40 m into lakebed (ZERO floating foundation!)
	k.call("bx", "sr.turf",      Vector3(-9.0, 0.88, 48.5), Vector3(18.2, 6.56, 9.2), false)
	k.call("bx", "sr.turf",      Vector3( 9.0, 0.88, 48.5), Vector3(18.2, 6.56, 9.2), false)
	k.call("bx", "sr.stone.wet", Vector3(-9.0, 0.89, 43.9), Vector3(18.0, 6.50, 0.55), true)
	k.call("bx", "sr.stone.wet", Vector3( 9.0, 0.89, 43.9), Vector3(18.0, 6.50, 0.55), true)
	k.call("bx", "sr.poche",     Vector3(-0.08, 0.89, 48.5), Vector3(0.12, 6.46, 8.80), false)
	# Knoll reed-pergola timber columns, diagonal knee-braces, eaves, benches & sleek open nautical guardrails!
	for kx: float in [-16.8, -11.2, -5.2, 5.2, 11.2, 16.8]:
		k.call("cyl", "sr.cedar", Vector3(kx, ky + 1.85, 52.0), 0.16, 3.70, 10, true)
		k.call("cyl", "sr.cedar", Vector3(kx, ky + 1.85, 45.2), 0.14, 3.70, 10, true)
		k.call("rod", "sr.cedar.carv", Vector3(kx, ky + 2.95, 45.2), Vector3(kx, ky + 3.55, 45.9), 0.06, 0.055, 6, true)
	k.call("bx", "sr.cedar.carv", Vector3(-11.0, ky + 3.65, 48.6), Vector3(13.2, 0.24, 7.6), false)
	k.call("bx", "sr.reed.thatch", Vector3(-11.0, ky + 3.92, 48.6), Vector3(13.8, 0.24, 8.2), false)
	k.call("bx", "sr.cedar.carv", Vector3( 11.0, ky + 3.65, 48.6), Vector3(13.2, 0.24, 7.6), false)
	k.call("bx", "sr.reed.thatch", Vector3( 11.0, ky + 3.92, 48.6), Vector3(13.8, 0.24, 8.2), false)
	# Knoll overlook sleek cedar post-and-rail guardrails (leaving x in [-3.4, +3.4] open to stair!)
	k.call("pier_rail", Vector3(-17.8, ky, 44.2), Vector3(-3.4, ky, 44.2), 1.06)
	k.call("pier_rail", Vector3(  3.4, ky, 44.2), Vector3(17.8, ky, 44.2), 1.06)
	k.call("pier_rail", Vector3(-17.8, ky, 52.8), Vector3(17.8, ky, 52.8), 1.06)
	k.call("pier_rail", Vector3(-17.8, ky, 44.2), Vector3(-17.8, ky, 52.8), 1.06)
	k.call("pier_rail", Vector3( 17.8, ky, 44.2), Vector3( 17.8, ky, 52.8), 1.06)
	# Twin carved stone oil-lamp gate pedestals framing the head of the Ghat Stair (x = ±3.8, z = 44.4)!
	for sx_g: float in [-3.85, 3.85]:
		k.call("bx",  "sr.stone.ghat", Vector3(sx_g, ky + 0.56, 44.4), Vector3(0.62, 1.12, 0.62), true)
		k.call("bx",  "sr.lacq.teal",  Vector3(sx_g, ky + 1.16, 44.4), Vector3(0.70, 0.08, 0.70), false)
		k.call("cyl", "sr.brass",      Vector3(sx_g, ky + 1.32, 44.4), 0.16, 0.24, 10, false)
		k.call("cyl", "sr.glow.lantern", Vector3(sx_g, ky + 1.54, 44.4), 0.13, 0.22, 10, false)
		k.call("cyl", "sr.bronze",     Vector3(sx_g, ky + 1.70, 44.4), 0.20, 0.08, 10, false)
	# Knoll carved cedar overlook benches + low woven-mat pilgrim offering trays!
	for bx_c: float in [-7.65, 7.65]:
		k.call("bx", "sr.cedar", Vector3(bx_c, ky + 0.26, 47.95), Vector3(3.6, 0.52, 0.56), true)
		k.call("bx", "sr.cedar.carv", Vector3(bx_c, ky + 0.68, 48.20), Vector3(3.6, 0.42, 0.12), true)
		# Woven tea-tray & rolled prayer mats beside each knoll bench
		var sx_t := bx_c + (2.6 if bx_c > 0.0 else -2.6)
		k.call("bx", "sr.cedar.carv", Vector3(sx_t, ky + 0.24, 48.1), Vector3(0.92, 0.48, 0.74), true)
		k.call("lathe_at", "sr.celadon", Vector2(sx_t - 0.18, 48.1), [Vector2(0.06, 0.0), Vector2(0.11, 0.14), Vector2(0.08, 0.26)], 10, ky + 0.48)
		k.call("lathe_at", "sr.brass",   Vector2(sx_t + 0.20, 48.1), [Vector2(0.08, 0.0), Vector2(0.12, 0.10), Vector2(0.10, 0.16)], 10, ky + 0.48)
	# Fluttering indigo & saffron woven banners framing the overlook (widened to x=±5.8 for clean Shot 01 framing!)
	for bnx: float in [-5.8, 5.8]:
		k.call("cyl", "sr.cedar", Vector3(bnx, ky + 2.95, 44.4), 0.09, 5.90, 10, true)
		k.call("bx", "sr.curt.ind" if bnx < 0.0 else "sr.curt.ochre", Vector3(bnx, ky + 4.45, 44.15), Vector3(0.95, 2.25, 0.06), false)
		k.call("bx", "sr.gilt", Vector3(bnx, ky + 5.95, 44.4), Vector3(0.24, 0.24, 0.24), false)

	# ---- 4. Stepped Ghat Ascent Stair (24 risers @ 15.0 cm from y=+0.90 at z=35.4 up to y=+4.50 at z=42.6!)
	# Lower & upper stair court landings strictly inside x in [-3.18, +3.18] (0 coplanar with cheek walls!)
	k.call("bx", "sr.stone.ghat", Vector3(-1.59, py - 0.18, 35.0), Vector3(3.18, 0.36, 2.0), true)
	k.call("bx", "sr.stone.ghat", Vector3( 1.59, py - 0.18, 35.0), Vector3(3.18, 0.36, 2.0), true)
	k.call("bx", "sr.stone.ghat", Vector3(-1.59, ky - 0.18, 43.3), Vector3(3.18, 0.36, 1.8), true)
	k.call("bx", "sr.stone.ghat", Vector3( 1.59, ky - 0.18, 43.3), Vector3(3.18, 0.36, 1.8), true)
	k.call("stair_flight", "sr.stone.ghat", Vector3(0.0, py, 35.4), Vector3(0.0, ky, 42.6), 6.2, 24)
	# Solid masonry cheek terraces grounded down to -2.36 m, dressed with dry-knoll ornamental marigold shrubs & INNER handrails!
	for sx: float in [-1.0, 1.0]:
		k.call("bx", "sr.stone.wet",  Vector3(sx * 5.6, 0.89, 39.04), Vector3(4.8, 6.50, 9.84), true)
		k.call("bx", "sr.stone.ghat", Vector3(sx * 5.6, 4.26, 39.04), Vector3(4.92, 0.16, 9.92), false)
		k.call("bx", "sr.turf",       Vector3(sx * 5.8, 4.38, 39.04), Vector3(3.6, 0.14, 8.6), false)
		Parts.knoll_shrub(k, Vector3(sx * 5.6, 4.44, 36.2), 1.05, 90 if sx < 0.0 else 91)
		Parts.knoll_shrub(k, Vector3(sx * 5.6, 4.44, 41.2), 1.15, 92 if sx < 0.0 else 93)
		# Handrails mounted cleanly on the INNER stair faces (x = ±2.90) with vertical newel posts (ZERO parapet clipping!)
		k.call("rod", "sr.cedar.carv", Vector3(sx * 2.90, py + 0.90, 35.4), Vector3(sx * 2.90, ky + 0.90, 42.6), 0.068, 0.068, 8, true)
		k.call("rod", "sr.lash.ind",   Vector3(sx * 2.90, py + 0.50, 35.4), Vector3(sx * 2.90, ky + 0.50, 42.6), 0.032, 0.032, 6, true)
		for ni in 4:
			var tu := float(ni) / 3.0
			var pz_n := lerpf(35.4, 42.6, tu)
			var py_n := lerpf(py, ky, tu)
			k.call("cyl", "sr.cedar", Vector3(sx * 2.90, py_n + 0.45, pz_n), 0.065, 0.92, 8, false)
		k.call("bx", "sr.turf",       Vector3(sx * 14.0, 0.97, 39.0), Vector3(12.0, 6.70, 10.0), true)
		# Carved travertine retaining wall & dressed coping curb capping the lagoon-overlook turf drop-off cleanly in Shot 01!
		k.call("bx", "sr.stone.wet",  Vector3(sx * 14.0, 0.90, 33.92), Vector3(11.88, 6.48, 0.44), false)
		k.call("bx", "sr.stone.ghat", Vector3(sx * 11.4, 4.44, 34.04), Vector3(16.6, 0.24, 0.52), false)
		Parts.marsh_willow(k, Vector3(sx * 13.0, 4.35, 39.2), 1.15)
	# Section poché core under the stair grounded down into the lakebed (y = -2.36..+0.72 -> NEVER pokes through stairs!)
	k.call("bx", "sr.poche", Vector3(-0.08, -0.82, 39.0), Vector3(0.12, 3.08, 9.40), false)

	# ---- 5. Berth A — Town Ghat Pier (+0.90 m, X in [-14, +16], Z in [26, 34]) & Channel Bell Tower!
	# Split cleanly at x = 0.0 for airtight N-S section cut!
	k.call("bx", "sr.timber", Vector3(-7.0, py - 0.14, 30.0), Vector3(14.0, 0.28, 8.0), true)
	k.call("bx", "sr.timber", Vector3( 8.0, py - 0.14, 30.0), Vector3(16.0, 0.28, 8.0), true)
	# Submerged cedar stilt pilings + dark mossy waterline wear collars descending solidly into the silt bed (-2.35 m)!
	for px: float in [-13.2, -8.4, -3.6, 3.6, 8.4, 13.2, 15.6]:
		for pz: float in [26.4, 30.0, 33.4]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.22, 3.04, 8, false)
			if pz == 26.4:
				k.call("cyl", "sr.moss", Vector3(px, 0.06, pz), 0.245, 0.34, 8, false)
	# Open nautical post-and-rail cedar balustrades along Berth A water edge (leaving exact 3.2 m docking bay!)
	k.call("pier_rail", Vector3(-14.0, py, 26.15), Vector3(-1.6, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(  1.6, py, 26.15), Vector3(16.0, py, 26.15), 1.02)
	# Twin carved mooring bollards flanking Berth A docking apron + coiled hawsers + live articulated Berth A Mooring Gate!
	for bx_m: float in [-1.85, 1.85]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bx_m, py + 0.56, 26.25), 0.22, 1.20, 12, true)
		k.call("cyl", "sr.rope",        Vector3(bx_m, py + 0.72, 26.25), 0.25, 0.28, 12, false)
	Parts.coiled_hawser(k, Vector3(-2.85, py, 27.15), 0.36)
	Parts.coiled_hawser(k, Vector3( 2.60, py, 27.05), 0.32)
	# Live Berth A Mooring Hawsers tying dock bollards (+/-1.85, 26.25) tautly to the Shrine's bow mooring bollards (+/-2.40, 22.38)!
	var hawsers_a := Node3D.new()
	hawsers_a.name = "BerthAMooringLines"
	z.add_child(hawsers_a)
	var m_haw := StandardMaterial3D.new(); m_haw.albedo_color = Color(0.66, 0.52, 0.30); m_haw.roughness = 0.88
	for hpair: Array in [
		[Vector3(-1.85, py + 0.74, 26.25), Vector3(-2.40, 2.08, 22.38)],
		[Vector3( 1.85, py + 0.74, 26.25), Vector3( 2.40, 2.08, 22.38)],
	]:
		var p0: Vector3 = hpair[0] as Vector3; var p1: Vector3 = hpair[1] as Vector3
		var seg_n := 8
		for si in seg_n:
			var u0 := float(si) / float(seg_n); var u1 := float(si + 1) / float(seg_n)
			var q0 := p0.lerp(p1, u0) - Vector3(0.0, sin(u0 * PI) * 0.20, 0.0)
			var q1 := p0.lerp(p1, u1) - Vector3(0.0, sin(u1 * PI) * 0.20, 0.0)
			var dv := q1 - q0
			var hm := MeshInstance3D.new()
			var hcm := CylinderMesh.new(); hcm.top_radius = 0.034; hcm.bottom_radius = 0.034; hcm.height = dv.length(); hcm.radial_segments = 6
			hm.mesh = hcm; hm.material_override = m_haw; hm.position = (q0 + q1) * 0.5
			hm.basis = Basis(Quaternion(Vector3.UP, dv.normalized())); hm.layers = lmask; hm.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			hawsers_a.add_child(hm)
	z.set_meta("berth_a_hawsers", hawsers_a)
	var gate_a := _make_gate(z, "BerthGate_A", Vector3(0.0, py, 26.20), 0.0, lmask)
	z.set_meta("berth_gate_A", gate_a)

	# Carved-Timber Channel-Signalling Bell Tower on Berth A east wing (x = 12.2, z = 31.8) — knee-braced belfry + real signal bell!
	for sx: float in [-1.45, 1.45]:
		for sz: float in [-1.45, 1.45]:
			k.call("cyl", "sr.cedar", Vector3(12.2 + sx, py + 3.40, 31.8 + sz), 0.16, 6.80, 10, true)
			k.call("rod", "sr.cedar.carv", Vector3(12.2 + sx, py + 5.75, 31.8 + sz), Vector3(12.2 + sx * 0.45, py + 6.65, 31.8 + sz * 0.45), 0.065, 0.060, 6, true)
	# Elevated belfry timber ringer's platform & perimeter rail halfway up the Bell Tower
	k.call("bx", "sr.cedar", Vector3(12.2, py + 3.45, 31.8), Vector3(3.15, 0.16, 3.15), false)
	for br_y: float in [py + 4.25, py + 3.85]:
		k.call("rod", "sr.cedar.carv", Vector3(10.75, br_y, 30.35), Vector3(13.65, br_y, 30.35), 0.045, 0.045, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(10.75, br_y, 33.25), Vector3(13.65, br_y, 33.25), 0.045, 0.045, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(10.75, br_y, 30.35), Vector3(10.75, br_y, 33.25), 0.045, 0.045, 6, true)
		k.call("rod", "sr.cedar.carv", Vector3(13.65, br_y, 30.35), Vector3(13.65, br_y, 33.25), 0.045, 0.045, 6, true)
	# Suspended bronze signal bell hanging visibly inside the belfry + pull-rope down to ringer deck!
	k.call("lathe_at", "sr.bronze", Vector2(12.2, 31.8), [Vector2(0.48, 0.0), Vector2(0.42, 0.14), Vector2(0.28, 0.56), Vector2(0.18, 0.78)], 14, py + 5.38)
	k.call("cyl", "sr.rope", Vector3(12.2, py + 4.65, 31.8), 0.025, 1.45, 8, false)
	k.call("bx", "sr.cedar.carv", Vector3(12.2, py + 6.75, 31.8), Vector3(3.6, 0.28, 3.6), false)
	k.call("pitched_thatch_roof", "sr.reed.thatch", "sr.cedar", Vector3(12.2, py + 6.88, 31.8), 4.6, 4.6, 1.48, true)
	# Seated lacquered-teal ridge saddle & sculpted bronze-and-gilt lotus spire finial (ZERO stray tan stick!)
	k.call("bx", "sr.lacq.teal", Vector3(12.2, py + 8.32, 31.8), Vector3(4.5, 0.24, 0.64), false)
	k.call("lathe_at", "sr.bronze", Vector2(12.2, 31.8), [
		Vector2(0.38, 0.0), Vector2(0.30, 0.14), Vector2(0.34, 0.28),
		Vector2(0.18, 0.48), Vector2(0.22, 0.62), Vector2(0.06, 0.96), Vector2(0.02, 1.12),
	], 12, py + 8.42)
	k.call("cyl", "sr.gilt", Vector3(12.2, py + 8.68, 31.8), 0.35, 0.08, 12, false)
	# Rich Lived-In Berth A Ghat Apron Clutter: pilgrim cedar benches, rolled prayer mats, cargo crates, lotus baskets, hooped casks & tripod brazier!
	for b_sx: float in [-4.8, 4.8]:
		k.call("bx", "sr.cedar.carv", Vector3(b_sx, py + 0.24, 32.35), Vector3(2.10, 0.46, 0.58), true)
		k.call("bx", "sr.reed.check", Vector3(b_sx, py + 0.49, 32.35), Vector3(1.94, 0.06, 0.48), false)
	Parts.mat_roll_stack(k, Vector3(-5.2, py, 28.4), 0.0)
	Parts.mat_roll_stack(k, Vector3( 7.4, py, 30.2), PI * 0.5)
	Parts.wooden_crate(k, Vector3(-4.6, py, 27.05), Vector3(0.78, 0.52, 0.60), 0.0)
	Parts.wooden_crate(k, Vector3( 5.4, py, 29.65), Vector3(0.82, 0.54, 0.58), 0.0)
	Parts.lotus_bouquet_basket(k, Vector3(-3.55, py, 27.05))
	Parts.barrel_cask(k, Vector3(-6.8, py, 28.6), 0.34, 0.78)
	Parts.barrel_cask(k, Vector3(-7.4, py, 29.4), 0.32, 0.72)
	Parts.barrel_cask(k, Vector3( 6.6, py, 28.8), 0.34, 0.78)
	# Chased bronze tripod arrival incense brazier flanking the stair landing!
	Parts.brazier_tripod(k, Vector3(-3.35, py, 30.8), false)
	k.call("bx", "sr.cedar.pitch", Vector3(-9.5, py + 0.05, 31.8), Vector3(1.10, 0.14, 2.30), true)
	Parts.reed_truss_bundle(k, Vector3(-9.5, py + 0.42, 31.8), 0.08, 2.4, 0.32)
	Parts.reed_truss_bundle(k, Vector3(-9.5, py + 0.96, 31.8), -0.05, 2.3, 0.30)
	Parts.pole_rack(k, Vector3(8.2, py, 32.8), 0.0)
	Parts.wooden_bucket(k, Vector3(6.6, py, 32.6), 1.1)
	Parts.wooden_bucket(k, Vector3(-11.4, py, 32.2), 1.0)
	# Berth A Reed-Ring Bell positioned cleanly 2.15 m inboard off the dock railing (ZERO rail clipping or visual overlap in Shot 02!)
	var bell_a := Parts.berth_bell_stand(k, z, Vector3(4.15, py, 28.35), -0.34, 1, lmask)
	# Berth A 1-ring indigo channel buoy moored on the East (+X) approach flank (clear of Shot 19's x=0.02 longitudinal bow section!)
	Parts.channel_buoy(k, z, Vector3(7.4, 0.0, 22.4), 1, lmask)

	# ---- 6. Boatman's Punt Ferry Dock (+0.90 m, X in [-28, -14], Z in [26, 34]) with Open Boarding Gangplank!
	k.call("bx", "sr.timber", Vector3(-21.0, py - 0.14, 30.0), Vector3(14.0, 0.28, 8.0), true)
	for px: float in [-27.2, -22.4, -17.6]:
		for pz: float in [26.4, 33.4]:
			k.call("cyl", "sr.timber.wet", Vector3(px, -0.84, pz), 0.20, 3.04, 8, false)
			if pz == 26.4:
				k.call("cyl", "sr.moss", Vector3(px, 0.06, pz), 0.23, 0.34, 8, false)
	# Split Punt Dock lagoon-edge railing to leave a clean UNOBSTRUCTED 2.8 m passenger boarding gap (x in [-21.6, -18.8])!
	k.call("pier_rail", Vector3(-27.8, py, 26.15), Vector3(-21.6, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(-18.8, py, 26.15), Vector3(-14.2, py, 26.15), 1.02)
	k.call("pier_rail", Vector3(-27.8, py, 33.85), Vector3(-14.2, py, 33.85), 1.02)
	# Twin boarding bollards, coiled lines, mat cargo, crates, casks & boatman's bench!
	for bxp: float in [-21.6, -18.8]:
		k.call("cyl", "sr.cedar.pitch", Vector3(bxp, py + 0.54, 26.18), 0.18, 1.16, 10, true)
		k.call("cyl", "sr.rope",        Vector3(bxp, py + 0.70, 26.18), 0.21, 0.24, 10, false)
	Parts.coiled_hawser(k, Vector3(-22.5, py, 27.15), 0.34)
	Parts.wooden_crate(k, Vector3(-23.2, py, 27.4), Vector3(0.76, 0.52, 0.56), 0.0)
	Parts.mat_roll_stack(k, Vector3(-24.2, py, 29.8), PI * 0.5)
	Parts.barrel_cask(k, Vector3(-15.6, py, 32.4), 0.34, 0.76)
	Parts.barrel_cask(k, Vector3(-16.4, py, 32.5), 0.30, 0.68)
	k.call("bx", "sr.cedar.carv", Vector3(-20.2, py + 0.23, 32.9), Vector3(2.20, 0.46, 0.56), true)
	k.call("bx", "sr.reed.check", Vector3(-20.2, py + 0.48, 32.9), Vector3(2.04, 0.06, 0.46), false)
	Parts.pole_rack(k, Vector3(-25.4, py, 32.6), 0.0)
	Parts.wooden_bucket(k, Vector3(-16.2, py, 27.1), 1.05)
	# Wide unobstructed cleated cedar embarkation gangplank descending onto a floating cedar boarding stage flush with the Punt Ferry!
	k.call("sloped_ramp", "sr.cedar", Vector3(-20.2, py + 0.01, 26.12), Vector3(-20.2, 0.52, 24.36), 2.10, 0.14, 6)
	for gsx: float in [-1.03, 1.03]:
		k.call("rod", "sr.cedar.carv", Vector3(-20.2 + gsx, py + 0.08, 26.08), Vector3(-20.2 + gsx, 0.58, 24.38), 0.055, 0.055, 6, true)
	# Floating cedar pontoon boarding stage at the foot of the ramp (y = 0.50 m, z in [23.04, 24.34]) grounded on twin flotation logs!
	k.call("bx", "sr.cedar", Vector3(-20.2, 0.43, 23.69), Vector3(2.90, 0.14, 1.30), false)
	for flx: float in [-21.45, -20.20, -18.95]:
		k.call("rod", "sr.cedar.pitch", Vector3(flx, 0.20, 23.02), Vector3(flx, 0.20, 24.36), 0.15, 0.15, 8, true)
	for clx: float in [-21.40, -19.00]:
		k.call("bx", "sr.iron", Vector3(clx, 0.53, 23.22), Vector3(0.24, 0.07, 0.09), false)
	# Invisible safety boundary keeping WalkAudit cleanly on the pier deck (ZERO visual obstruction in Shot 04!)
	k.k.call("sol_box", -21.65, py, 25.98, -18.75, py + 1.06, 26.26)
	# Iconic Reed-Canopied Lotus-Punt Ferry moored BROADSIDE & dead-center flush against the floating boarding stage,
	# tied cleanly down onto the stage's iron mooring cleats (ZERO line crossing between dock bollards in Shot 04!)
	var punt := Parts.lotus_punt_ferry(k, z, Vector3(-20.55, 0.0, 22.02), PI * 0.48, lmask)
	k.call("tube", "sr.rope", PackedVector3Array([Vector3(-22.55, 0.56, 22.58), Vector3(-21.98, 0.48, 22.90), Vector3(-21.40, 0.54, 23.22)]), 0.026, 6, true)
	k.call("tube", "sr.rope", PackedVector3Array([Vector3(-18.18, 0.56, 22.74), Vector3(-18.60, 0.48, 22.98), Vector3(-19.00, 0.54, 23.22)]), 0.026, 6, true)
	z.set_meta("punt_ferry", punt)

	# ---- 7. Lush Shoreline Totora Reed-Beds framing all four bay corners (clear of Punt Ferry, Berth A bow section & Berth D vigil!)
	var reed_spots := [
		Vector3(-26.2, -0.2, 23.8), Vector3(-25.8, -0.2, 16.0), Vector3(-24.6, -0.2, 11.2),
		Vector3( 23.8, -0.2, 23.5), Vector3( 24.2, -0.2, 15.8), Vector3( 23.8, -0.2, 10.5),
		Vector3(-24.0, -0.2, -11.5),Vector3(-24.2, -0.2, -18.5),Vector3(-22.5, -0.2, -23.8),
		Vector3( 24.0, -0.2, -11.5),Vector3( 24.2, -0.2, -18.5),Vector3( 22.8, -0.2, -23.8),
		Vector3(-20.4, -0.2, 15.8), Vector3( 12.8, -0.2, 24.2), Vector3(-19.2, -0.2, -24.4), Vector3(13.5, -0.2, -24.2),
		Vector3(-25.0, -0.2, 13.6), Vector3( 17.5, -0.2, 24.4), Vector3( 24.8, -0.2, 19.5),
	]
	for ri in reed_spots.size():
		Parts.reed_clump(k, reed_spots[ri], 1.15 + float(ri % 3) * 0.10, ri + 1, 14)
	Parts.lotus_cluster(k, Vector3(-19.6, 0.0, 19.8), 6, 2.3, 1)
	Parts.lotus_cluster(k, Vector3( 15.5, 0.0, 21.5), 6, 2.3, 2)
	Parts.lotus_cluster(k, Vector3(-22.0, 0.0, 14.5), 5, 2.0, 3)

	# ---- 8. Zone I Lighting (3 warm beeswax pier & knoll lanterns — ALL mounted on solid carved posts or pergola beams!)
	Parts.pier_lantern_post(k, z, Vector3( 5.4, py, 26.6), Vector3(0.0, 0.0, -1.0), false, lmask, 3.65)
	Parts.pier_lantern_post(k, z, Vector3(-17.8, py, 26.6), Vector3(0.0, 0.0, -1.0), false, lmask, 3.65)
	Parts.hanging_wax_lantern(k, z, Vector3(-5.2, ky + 3.05, 45.2), false, lmask, 0.56)
	Parts.hanging_wax_lantern(k, z, Vector3( 5.2, ky + 3.05, 45.2), false, lmask, 0.56)
	var l1: OmniLight3D = z.call("lamp", Vector3( 4.6, py + 3.2, 27.6), Color(1.0, 0.78, 0.42), 2.5, 22.0, false)
	var l2: OmniLight3D = z.call("lamp", Vector3(-18.0, py + 3.2, 27.6), Color(1.0, 0.76, 0.40), 2.2, 20.0, false)
	var l3: OmniLight3D = z.call("lamp", Vector3( 0.0, ky + 3.6, 46.0), Color(1.0, 0.80, 0.46), 2.2, 24.0, false)
	z.call("lights_too", l1, ["shrine_mudhif_nave", "shrine_rudder_deck", "rill_mouth_berths"])
	z.call("lights_too", l2, ["mat_weaving_sheds"])

	# ---- 9. Interactive Prompts ([E] & [Alt])
	z.call("u", "weavers_knoll", Vector3(0.0, ky + 1.2, 45.0), "Survey the Sinuous Rills Bay from Weavers' Knoll", func() -> void:
		host.call("note", "weavers_knoll")
	, "look", {"reach": 4.2})
	z.call("u", "berth_bell_a", Vector3(4.15, py + 1.6, 28.35), "Ring the Town Ghat Reed-Ring Bell", func() -> void:
		host.call("action_ring_berth_bell", "A")
	, "use", {"shapes": [bell_a]})
	z.call("u", "punt_ferry", Vector3(-20.2, py + 1.0, 26.8), "Board the Poling Lotus-Punt Ferry", func() -> void:
		host.call("action_board_punt_ferry")
	, "use", {"reach": 4.5, "shapes": [punt]})
