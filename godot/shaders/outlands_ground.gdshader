shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// Unified 1K-PBR Outlands & Outland Gate Ground Shader (`godot/shaders/outlands_ground.gdshader`)
//   biome_mode == 0 (`outlands`):
//     0 = `fog-wall` (Z8/Z3 violet-teal fog-pelt -> Z2 mossy mast slope -> Z5 red-bed & malachite copper shoulder + wadis)
//     1 = `river`    (Valley-tribe irrigated green bronze-age terraces, cobble river banks & mast slopes)
//     2 = `gems`     (Muzo dark schist & altered tuff quarry benches banded vivid malachite-emerald & chrysocolla turquoise)
//     3 = `plains`   (Cracked Power-Voronoi cold-steppe mosaic + 2-8 m dark `#2a2026` zone-line seams + rose-pink `brinefilm` salt pan)
//     4 = `nursery`  (Desert-varnished BWk pebble pavement, N22W Outland-Bore yardang ribs & 2.2 km red-basalt scarp)
//     5 = `house`    (Half-cave alcove shelf, copper-laced cliff wall, cyclopean stone quay & God's Road)
//     6 = `mires`    (Arcuate aapa string-bog sphagnum ridges, dark iron-tannin flark aprons & frost-heaved peat/ice palsas)
//   biome_mode == 1 (`outland-gate`):
//     0 = `narrows`    (Braided Hau-Gel gravel bars, compacted God's Road & en-echelon Outer Wall fault scarps)
//     1 = `west-bench` (Cream-and-ochre stepped travertine skarn seeps & dark Arachnoid columnar basalt dike ribs)
//     2 = `tarn`       (Jokulhlaup giant current ripple cobble bars & red-basalt Nursery headwall scarp)
//     3 = `threshold`  (Spider Lake humid Cfa estuary mud/shingle & lush gallery forest humus)
// Strictly `0.0` EMISSION, matte rock/soil roughness `0.78..0.95`.

#include "res://shaders/kcolour.gdshaderinc"

uniform int biome_mode = 0;
uniform int station_mode = 0;
uniform bool use_vc = true;
uniform bool has_far_col_tex = false;
uniform sampler2D far_col_tex : filter_linear, repeat_disable;
uniform vec4 far_col_box = vec4(-2240.0, -2240.0, 0.03125, 141.0);

uniform bool has_nc_tex = false;
uniform sampler2D normal_cav_tex : filter_linear, repeat_disable;
uniform vec4 nc_box = vec4(-320.0, -320.0, 0.5, 0.0);
uniform vec2 nc_dims = vec2(321.0, 321.0);

// Baked 256x256 Power-Voronoi colonial territory cast (RGB) + 2-8 m dark `#2a2026` zone-line seam mask (A)
uniform bool has_colony_tex = false;
uniform sampler2D colony_seam_tex : filter_linear, repeat_disable;
uniform vec4 colony_box = vec4(-320.0, -320.0, 640.0, 640.0);

// Slot 0: Fog biocrust / mossy loam (`outlands/tex/ground.fogcrust`)
uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 1: Wadi & jokulhlaup cobble / river shingle (`outlands/tex/ground.cobble`)
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 2: Steppe & desert-pavement gravelly sand (`outlands/tex/ground.gravel`)
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 3: Copper-malachite & red-bed basalt cliff rock (`rock.malachite`)
uniform sampler2D s3_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s3_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

// Slot 4: Evaporite salt crust & travertine (`outlands/tex/efflorescence`)
uniform sampler2D s4_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s4_rgh : filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn_mesh;

vec3 ol_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec2 ol_rot37(vec2 p) {
	return vec2(0.7986355 * p.x - 0.6018150 * p.y, 0.6018150 * p.x + 0.7986355 * p.y);
}

vec2 ol_hash22(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 p3 = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float ol_vn(vec2 p, float salt) {
	vec2 q = mod(p, 4096.0) + vec2(salt * 1.73, salt * 2.91);
	vec2 i = floor(q);
	vec2 f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = ol_hash22(i).x;
	float b = ol_hash22(i + vec2(1.0, 0.0)).x;
	float c = ol_hash22(i + vec2(0.0, 1.0)).x;
	float d = ol_hash22(i + vec2(1.0, 1.0)).x;
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float ol_fbm(vec2 p, float salt) {
	return 0.65 * ol_vn(p, salt) + 0.35 * ol_vn(ol_rot37(p) * 2.13 + 3.4, salt + 7.0);
}

vec2 ol_voronoi_poly(vec2 xz, float cell_m) {
	vec2 p = mod(xz / max(cell_m, 0.2), 4096.0);
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	float cid = 0.5;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 h = ol_hash22(ip + o);
			vec2 r = o + 0.16 + 0.68 * h - fp;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				cid = h.y;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec2(sqrt(d2) - sqrt(d1), cid);
}

void ol_sample_dual(
	sampler2D t_a, sampler2D t_n, sampler2D t_r,
	vec3 wp, vec2 dpdx_xz, vec2 dpdy_xz, vec3 dpdx_3, vec3 dpdy_3,
	float inv_tile, float blend_w, float cliff_k,
	out vec3 out_a, out vec2 out_n, out float out_r
) {
	vec2 uv1 = wp.xz * inv_tile;
	float sc2 = inv_tile * 0.62;
	vec2 p_cliff = vec2((wp.x - wp.z) * 0.7071 + wp.y * 0.18, wp.y * 1.05 + (wp.x + wp.z) * 0.15);
	vec2 uv2 = mix(ol_rot37(wp.xz), p_cliff, cliff_k) * sc2 + vec2(0.35, 0.69);
	vec2 duv2_dx = mix(ol_rot37(dpdx_xz), vec2((dpdx_3.x - dpdx_3.z) * 0.7071 + dpdx_3.y * 0.18, dpdx_3.y * 1.05 + (dpdx_3.x + dpdx_3.z) * 0.15), cliff_k) * sc2;
	vec2 duv2_dy = mix(ol_rot37(dpdy_xz), vec2((dpdy_3.x - dpdy_3.z) * 0.7071 + dpdy_3.y * 0.18, dpdy_3.y * 1.05 + (dpdy_3.x + dpdy_3.z) * 0.15), cliff_k) * sc2;
	vec3 a1 = k_tex(max(textureGrad(t_a, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rgb, vec3(0.0)));
	vec3 a2 = k_tex(max(textureGrad(t_a, uv2, duv2_dx, duv2_dy).rgb, vec3(0.0)));
	vec2 n1 = textureGrad(t_n, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).rg * 2.0 - 1.0;
	vec2 n2 = textureGrad(t_n, uv2, duv2_dx, duv2_dy).rg * 2.0 - 1.0;
	float r1 = textureGrad(t_r, uv1, dpdx_xz * inv_tile, dpdy_xz * inv_tile).r;
	float r2 = textureGrad(t_r, uv2, duv2_dx, duv2_dy).r;
	float w = max(blend_w * 0.45, cliff_k * 0.92);
	out_a = mix(a1, a2, w);
	out_n = mix(n1, n2, w);
	out_r = mix(r1, r2, w);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn_mesh = ol_safe_n((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz, vec3(0.0, 1.0, 0.0));
}

void fragment() {
	vec3 wp = v_wp;
	vec3 wn = ol_safe_n(v_wn_mesh, vec3(0.0, 1.0, 0.0));
	float cav = 0.0;
	if (has_nc_tex) {
		vec2 gf = (wp.xz - nc_box.xy) * nc_box.z;
		if (gf.x >= 0.0 && gf.y >= 0.0 && gf.x <= nc_dims.x - 1.0 && gf.y <= nc_dims.y - 1.0) {
			vec4 nc = textureLod(normal_cav_tex, (gf + vec2(0.5)) / nc_dims, 0.0);
			vec2 nxz = nc.xy * 2.0 - 1.0;
			wn = normalize(vec3(nxz.x, sqrt(max(1.0 - dot(nxz, nxz), 0.02)), nxz.y));
			cav = nc.z;
		}
	}

	vec3 vc = vec3(0.32, 0.28, 0.22);
	if (use_vc) {
		vc = COLOR.rgb;
	} else if (has_far_col_tex) {
		vec2 fuv = clamp(((wp.xz - far_col_box.xy) * far_col_box.z + vec2(0.5)) / max(far_col_box.w, 1.0), vec2(0.0), vec2(1.0));
		vc = textureLod(far_col_tex, fuv, 0.0).rgb;
	}

	vec3 cam_wp = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_d = length(wp - cam_wp);
	float detail_fade = 1.0 - smoothstep(260.0, 1450.0, cam_d);

	vec3 dpdx_3 = dFdx(wp);
	vec3 dpdy_3 = dFdy(wp);
	vec2 dpdx_xz = dpdx_3.xz;
	vec2 dpdy_xz = dpdy_3.xz;
	float macro_n = ol_fbm(wp.xz * 0.016, 11.0);
	float fine_n = mix(0.5, ol_fbm(wp.xz * 0.13, 29.0), detail_fade);
	float dual_w = smoothstep(0.28, 0.72, macro_n);

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float steep_k = use_vc ? smoothstep(0.14, 0.42, slope) : smoothstep(0.035, 0.18, slope + 0.06 * macro_n);
	float cliff_uv_k = use_vc ? smoothstep(0.20, 0.52, slope) : smoothstep(0.05, 0.24, slope + 0.06 * macro_n);

	vec3 a0, a1, a2, a3, a4;
	vec2 n0, n1, n2, n3, n4;
	float r0, r1, r2, r3, r4;
	ol_sample_dual(s0_alb, s0_nrm, s0_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.14, dual_w, cliff_uv_k, a0, n0, r0);
	ol_sample_dual(s1_alb, s1_nrm, s1_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.18, dual_w, cliff_uv_k, a1, n1, r1);
	ol_sample_dual(s2_alb, s2_nrm, s2_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.15, dual_w, cliff_uv_k, a2, n2, r2);
	ol_sample_dual(s3_alb, s3_nrm, s3_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.13, dual_w, cliff_uv_k, a3, n3, r3);
	ol_sample_dual(s4_alb, s4_nrm, s4_rgh, wp, dpdx_xz, dpdy_xz, dpdx_3, dpdy_3, 0.16, dual_w, cliff_uv_k, a4, n4, r4);

	// KSTRATA `outland` stratigraphic beds: red arkose beds -> pale altered tuffs -> red-oxidised basalt -> thin malachite/chrysocolla copper seams!
	float dip_y = wp.y + 0.008 * (0.62 * wp.x + 0.78 * wp.z) + (macro_n - 0.5) * 11.0 + (fine_n - 0.5) * 2.2;
	float bed_u = fract(dip_y * 0.068);
	vec3 red_bed = a2 * vec3(0.62, 0.31, 0.21);
	vec3 pale_tuff = a4 * vec3(0.74, 0.68, 0.56);
	vec3 red_basalt = a2 * vec3(0.36, 0.18, 0.15);
	vec3 copper_band = a3 * vec3(0.24, 0.78, 0.64);
	vec3 turq_band = mix(a3 * vec3(0.26, 0.76, 0.74), a4 * vec3(0.52, 0.84, 0.82), 0.38);

	vec3 outland_cliff = mix(red_bed, pale_tuff, smoothstep(0.22, 0.42, bed_u) * (1.0 - smoothstep(0.56, 0.72, bed_u)));
	outland_cliff = mix(outland_cliff, red_basalt, smoothstep(0.74, 0.90, bed_u));
	float cu_seam1 = 1.0 - smoothstep(0.014, 0.065, abs(bed_u - 0.34));
	float cu_seam2 = 1.0 - smoothstep(0.012, 0.055, abs(bed_u - 0.66));
	float cu_boost = (biome_mode == 0 && (station_mode == 0 || station_mode == 2 || station_mode == 5)) ? 0.88 : 0.38;
	outland_cliff = mix(outland_cliff, copper_band, cu_seam1 * cu_boost);
	outland_cliff = mix(outland_cliff, turq_band, cu_seam2 * cu_boost);

	// Modulate base soil/cobble/turf texture by synthesized regional vertex colors (`vc` is linear-ready `[0..1]` color)
	float green_k = smoothstep(0.03, 0.15, vc.g - vc.r);
	float salt_pink_k = smoothstep(0.56, 0.78, vc.r) * smoothstep(0.50, 0.72, vc.b);
	float copper_vc_k = smoothstep(0.10, 0.24, vc.g - vc.r) * smoothstep(0.06, 0.20, vc.b - vc.r);
	float cobble_vc_k = (1.0 - smoothstep(0.02, 0.09, abs(vc.r - vc.g) + abs(vc.g - vc.b))) * smoothstep(0.28, 0.48, vc.r);
	float fog_violet_k = smoothstep(0.02, 0.12, vc.b - vc.g) * smoothstep(0.20, 0.42, vc.b);

	vec3 soil_base = mix(a2 * vc * 1.48, a0 * vc * 1.52, max(green_k, fog_violet_k));
	soil_base = mix(soil_base, a1 * vc * 1.45, cobble_vc_k * 0.80);
	soil_base = mix(soil_base, mix(copper_band, a3 * vec3(0.32, 0.72, 0.62), 0.5), copper_vc_k * 0.82);

	// Polygonal evaporite salt-pan & rose-pink `brinefilm` collector crust (`outlands/plains` SE pan, `west-bench` travertine)
	if (salt_pink_k > 0.02) {
		vec2 poly = ol_voronoi_poly(wp.xz + vec2(macro_n * 1.6), 3.4);
		float ridge_salt = (1.0 - smoothstep(0.015, 0.075, poly.x)) * detail_fade;
		vec3 salt_col = mix(a4 * vc * 1.12, a4 * vec3(0.92, 0.88, 0.90), ridge_salt * 0.65);
		soil_base = mix(soil_base, salt_col, salt_pink_k * 0.92);
	}

	// `outlands/nursery` (`station_mode == 4`): desert-varnished manganese pebble sheen on N22W yardang crests
	if (biome_mode == 0 && station_mode == 4 && wp.z > -72.0) {
		float varn = smoothstep(3965.5, 3970.2, wp.y);
		soil_base = mix(soil_base, a1 * vec3(0.26, 0.20, 0.18), varn * 0.52);
	}

	// `outlands/mires` (`station_mode == 6`): sphagnum string-bog patterning & dark cut-peat faces on palsas
	if (biome_mode == 0 && station_mode == 6) {
		vec2 bog_p = ol_voronoi_poly(wp.xz, 4.8);
		float peat_seam = (1.0 - smoothstep(0.018, 0.085, bog_p.x)) * detail_fade;
		soil_base = mix(soil_base, a0 * vec3(0.18, 0.13, 0.09), max(peat_seam * 0.45, steep_k * 0.72));
	}

	// `outland-gate` (`biome_mode == 1`): en-echelon dark fault-wall gneiss/basalt & Arachnoid columnar dike ribs
	if (biome_mode == 1) {
		float col_flute = 0.5 + 0.5 * cos((wp.x - wp.z) * 1.65);
		vec3 gate_wall = mix(a2 * vec3(0.32, 0.30, 0.29), a1 * vec3(0.16, 0.17, 0.20) * (0.84 + 0.26 * col_flute), smoothstep(0.28, 0.62, slope));
		outland_cliff = mix(outland_cliff, gate_wall, 0.72);
	}

	vec3 alb = mix(soil_base, outland_cliff, clamp(steep_k * 1.08, 0.0, 1.0));
	vec2 nxy = mix(mix(n2, n0, max(green_k, fog_violet_k)), n3, steep_k);
	float rgh = mix(0.88, 0.81, max(steep_k, salt_pink_k * 0.5));

	// Apply Outlands Power-Voronoi Colonial Territory Cast & 2-8 m Dark `#2a2026` Zone-Line Seam Crust (`biome_mode == 0` ONLY!)
	if (biome_mode == 0 && has_colony_tex) {
		vec2 cuv = (wp.xz - colony_box.xy) / max(colony_box.zw, vec2(1.0));
		if (cuv.x >= 0.0 && cuv.x <= 1.0 && cuv.y >= 0.0 && cuv.y <= 1.0) {
			float edge_fade = smoothstep(0.0, 0.04, min(min(cuv.x, 1.0 - cuv.x), min(cuv.y, 1.0 - cuv.y)));
			vec4 c_samp = textureLod(colony_seam_tex, cuv, 0.0);
			float rock_guard = 1.0 - steep_k * 0.75;
			// Territory mycelial cast (`c_samp.rgb`, centered at 0.5 = neutral)
			vec3 terr_tint = clamp(c_samp.rgb * 2.0, vec3(0.55), vec3(1.45));
			alb = mix(alb, alb * terr_tint, 0.34 * edge_fade * rock_guard);
			// Bare dark `#2a2026` spalted-zone-line `seam` strip (`c_samp.a` in `0..1`)!
			float seam_w = smoothstep(0.12, 0.62, c_samp.a) * edge_fade * (1.0 - steep_k * 0.45);
			vec3 seam_crust = mix(a0 * vec3(0.085, 0.062, 0.078), a2 * vec3(0.115, 0.088, 0.102), fine_n);
			alb = mix(alb, seam_crust, seam_w * 0.84);
			nxy = mix(nxy, n0 * 1.15, seam_w * 0.70);
			rgh = mix(rgh, 0.92, seam_w);
		}
	}

	alb *= (1.0 - clamp(cav, 0.0, 0.55) * 0.24) * (0.94 + 0.12 * fine_n);
	nxy *= (0.88 * detail_fade);

	vec3 t_world = ol_safe_n(vec3(1.0, 0.0, 0.0) - wn * wn.x, vec3(0.0, 0.0, 1.0));
	vec3 b_world = ol_safe_n(cross(wn, t_world), vec3(0.0, 0.0, 1.0));
	vec3 pert_w = ol_safe_n(wn + t_world * nxy.x + b_world * nxy.y, wn);

	ALBEDO = clamp(alb, vec3(0.02), vec3(0.95));
	ROUGHNESS = clamp(rgh, 0.78, 0.95);
	METALLIC = 0.0;
	SPECULAR = 0.13;
	EMISSION = vec3(0.0);
	NORMAL = normalize((VIEW_MATRIX * vec4(pert_w, 0.0)).xyz);
}
