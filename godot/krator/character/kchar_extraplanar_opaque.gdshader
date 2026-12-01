// Godot 4.7 Forward+ Opaque & Alpha-Erosion Spatial Shader for Extraplanar Entities (`75-extraplanar.js` twin + Forward+ Quality Pass).
// Keeps all solid, cosmic-portal, erosion-dissolve, accretion-ring, blaze, psychedelic, eclipse-void, solar-vein, and 3D-tesseract
// surfaces in Forward+'s opaque depth-writing pipeline (exact Z-sorting, SSAO/SSIL contact shadows, zero alpha-sorting artifacts):
//   mode 0  (`standard_ornate`):   upgraded ornate solid/kinetic zones (auto gold/brass/porcelain/alabaster/obsidian PBR + relief bevels)
//   mode 1  (`nebula_rift`):       3-layer 3D view-parallax spiral galaxy, dust lanes, star clusters & Fresnel star-mirror
//   mode 3  (`alpha_erosion`):     3D FBM + vortex hem-tatter dissolve (`discard` in opaque pass + blazing dual-band ember rim)
//   mode 4  (`accretion_disc`):    Keplerian relativistic Doppler-beamed black-hole plasma & photon-ring orbital disc
//   mode 5  (`emissive_blaze`):    ocular gaze, Cyclopean star-core, lantern spirit-flame & solar filament blaze
//   mode 24 (`psychedelic_surface`): sub 0 thin-film gold filigree, sub 1 neon hex-cell endoskeleton, sub 2 UV mandala tapestry
//   mode 31 (`eclipse_void`):      total-eclipse light-swallowing umbral void with chromosphere limb & Baily's bead shimmer
//   mode 32 (`solar_veins`):       beveled volcanic obsidian tectonic armor split by surging white-gold magma fissures
//   mode 33 (`tesseract_4d_solid`): 3D tubular SO(4)-inverting Schlegel hypercubes with sapphire-opal prismatic dispersion
shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/lib/detail.gdshaderinc"
#include "res://krator/character/kchar_push.gdshaderinc"

uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D ntex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.75;
uniform float metal = 0.0;
uniform bool has_orm = false;
uniform sampler2D orm_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float detail_layer = 4.0;
uniform vec2 detail_scale = vec2(10.0);
uniform int debug_mode = 0;
uniform vec3 debug_rgb = vec3(1.0);

uniform int kx_mode = 0;
uniform float kx_time = 0.0;
uniform float kx_power_use = 0.0;
uniform float kx_phase_fade = 1.0;
uniform float kx_no_push = 0.0;

// Linear RGB colors passed from KCharExtraplanar
uniform vec3 kx_col_a = vec3(1.0, 0.96, 0.85);
uniform vec3 kx_col_b = vec3(0.48, 0.95, 1.0);
uniform vec3 kx_col_c = vec3(0.36, 0.17, 1.0);
uniform vec3 kx_col_d = vec3(1.0, 0.72, 0.29);
uniform vec3 kx_void  = vec3(0.006, 0.003, 0.025);

uniform float kx_center_y = 1.02;
uniform float kx_scale = 2.8;
uniform float kx_mirror = 0.0;
uniform float kx_gain = 1.65;
uniform float kx_pulse = 0.16;
uniform float kx_sub_mode = 0.0;
uniform float kx_y_top = 0.62;
uniform float kx_y_bot = 0.04;
uniform float kx_swirl = 0.0;
uniform float kx_unlit = 0.0;
uniform float kx_z_bias = -0.08;

varying vec3 v_kx_fig;
varying vec3 v_kx_world;
varying vec3 v_kx_wnrm;
varying float v_kx_w4;
varying float v_kx_hue;

float kx_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float kx_hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float kx_ign(vec2 pix) {
	return fract(52.9829189 * fract(dot(pix, vec2(0.06711056, 0.00583715))));
}

float kx_noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(kx_hash12(i), kx_hash12(i + vec2(1.0, 0.0)), f.x),
		mix(kx_hash12(i + vec2(0.0, 1.0)), kx_hash12(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float kx_noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(kx_hash13(i), kx_hash13(i + vec3(1.0, 0.0, 0.0)), f.x),
		    mix(kx_hash13(i + vec3(0.0, 1.0, 0.0)), kx_hash13(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(kx_hash13(i + vec3(0.0, 0.0, 1.0)), kx_hash13(i + vec3(1.0, 0.0, 1.0)), f.x),
		    mix(kx_hash13(i + vec3(0.0, 1.0, 1.0)), kx_hash13(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z
	);
}

float kx_fbm2(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += a * kx_noise2(p);
		p = rot * p * 2.03 + vec2(17.1, 31.7);
		a *= 0.5;
	}
	return v;
}

float kx_fbm3(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 3; i++) {
		v += a * kx_noise3(p);
		p = p * 2.07 + vec3(13.7, 29.3, 7.9);
		a *= 0.5;
	}
	return v;
}

float kx_star_layer(vec2 p, float scale, float density, float t) {
	vec2 gv = fract(p * scale) - 0.5;
	vec2 id = floor(p * scale);
	float h = kx_hash12(id);
	if (h < 1.0 - density) {
		return 0.0;
	}
	vec2 off = vec2(fract(h * 19.31), fract(h * 47.73)) - 0.5;
	vec2 d2 = gv - off * 0.68;
	float d = length(d2);
	float tw = 0.68 + 0.32 * sin(t * (2.2 + 4.0 * fract(h * 11.7)) + h * 62.8);
	float core = exp(-d * 28.0) * tw;
	float cross_flare = (max(0.0, 1.0 - abs(d2.x) * 40.0) * max(0.0, 1.0 - abs(d2.y) * 9.5)
		+ max(0.0, 1.0 - abs(d2.y) * 40.0) * max(0.0, 1.0 - abs(d2.x) * 9.5));
	return core + (h > 0.982 ? cross_flare * 0.60 * tw : 0.0);
}

vec3 kx_spectrum(float h) {
	return clamp(0.54 + 0.46 * cos(6.2831853 * (h + vec3(0.0, 0.33333, 0.66667))), 0.0, 1.0);
}

vec3 kx_soft_hdr(vec3 e, float ceiling) {
	float pk = max(e.r, max(e.g, e.b));
	if (pk <= ceiling * 0.65) {
		return e;
	}
	float mapped = ceiling * (1.0 - exp(-pk / max(ceiling * 0.72, 0.1)));
	return e * (mapped / max(pk, 1e-5));
}

vec3 kx_proj_4d(vec4 v, float t, vec4 ib, out float w_out) {
	float a_xw = t * ib.x + ib.y;
	float a_zw = t * (ib.x * 0.68) + ib.y * 1.73;
	float a_yw = sin(t * 0.52 + ib.y) * 0.58;
	float c1 = cos(a_xw), s1 = sin(a_xw);
	v.xw = mat2(vec2(c1, -s1), vec2(s1, c1)) * v.xw;
	float c2 = cos(a_zw), s2 = sin(a_zw);
	v.zw = mat2(vec2(c2, -s2), vec2(s2, c2)) * v.zw;
	float c3 = cos(a_yw), s3 = sin(a_yw);
	v.yw = mat2(vec2(c3, -s3), vec2(s3, c3)) * v.yw;
	float r_y = t * 0.36 * (ib.z >= 0.0 ? 1.0 : -1.0) + ib.w * 6.2831853;
	float r_x = 0.44 + 0.24 * sin(t * 0.43 + ib.y);
	float cy = cos(r_y), sy = sin(r_y), cx = cos(r_x), sx = sin(r_x);
	v.xz = mat2(vec2(cy, -sy), vec2(sy, cy)) * v.xz;
	v.yz = mat2(vec2(cx, -sx), vec2(sx, cx)) * v.yz;
	w_out = v.w;
	return v.xyz * (1.58 / (2.58 - v.w));
}

void vertex() {
	v_kx_w4 = 0.0;
	v_kx_hue = 0.0;
	if (kx_mode == 33) {
		// 4D Schlegel Prismatic Tesseract 3D Struts & Octa-Caps
		vec4 ib = vec4(UV.x, UV.y, UV2.x, UV2.y);
		float w_a = 0.0, w_b = 0.0, w_mid = 0.0;
		vec3 p_a = kx_proj_4d(CUSTOM0, kx_time, ib, w_a);
		vec3 local_pos = vec3(0.0);
		vec3 local_nrm = vec3(0.0, 1.0, 0.0);
		if (CUSTOM2.w > 0.0) {
			vec3 p_b = kx_proj_4d(CUSTOM1, kx_time, ib, w_b);
			w_mid = mix(w_a, w_b, CUSTOM2.x);
			float persp_r = CUSTOM2.w * (1.58 / (2.58 - w_mid));
			vec3 seg = p_b - p_a;
			float seg_l = length(seg);
			vec3 t_ax = seg_l > 1e-5 ? (seg / seg_l) : vec3(0.0, 1.0, 0.0);
			vec3 up_r = abs(t_ax.y) < 0.88 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
			vec3 n_ax = normalize(cross(up_r, t_ax));
			vec3 b_ax = cross(t_ax, n_ax);
			local_nrm = normalize(n_ax * CUSTOM2.y + b_ax * CUSTOM2.z);
			local_pos = (mix(p_a, p_b, CUSTOM2.x) + local_nrm * persp_r) * CUSTOM3.w;
		} else {
			w_mid = w_a;
			float persp_r = (-CUSTOM2.w) * (1.58 / (2.58 - w_a));
			local_nrm = normalize(CUSTOM2.xyz);
			local_pos = (p_a + local_nrm * persp_r) * CUSTOM3.w;
		}
		float orb_ang = CUSTOM3.x + kx_time * ib.z;
		float bob_y = CUSTOM3.z + sin(kx_time * 1.45 + ib.y * 2.0) * 0.045;
		vec3 center3 = vec3(cos(orb_ang) * CUSTOM3.y, bob_y, sin(orb_ang) * CUSTOM3.y * 0.78 + kx_z_bias);
		VERTEX = center3 + local_pos;
		NORMAL = local_nrm;
		v_kx_w4 = w_mid;
		v_kx_hue = fract(ib.w + kx_time * 0.09);
	} else {
		if (kx_no_push < 0.5) {
			kc_push(VERTEX, NORMAL, CUSTOM1.x, CUSTOM1.y);
		}
		if (kx_mode == 3 && abs(kx_swirl) > 0.001) {
			float prog_v = clamp((kx_y_top - VERTEX.y) / max(kx_y_top - kx_y_bot, 0.05), 0.0, 1.0);
			if (prog_v > 0.0) {
				float ang_s = kx_swirl * pow(prog_v, 1.35) + sin(kx_time * 2.4 - prog_v * 4.2) * 0.34 * prog_v;
				float cs = cos(ang_s);
				float sn = sin(ang_s);
				vec2 xz = mat2(vec2(cs, sn), vec2(-sn, cs)) * VERTEX.xz;
				VERTEX.x = xz.x + sin(kx_time * 2.1 + VERTEX.y * 5.0) * 0.042 * prog_v;
				VERTEX.z = xz.y + cos(kx_time * 1.7 + VERTEX.y * 4.5) * 0.036 * prog_v;
			}
		}
	}
	v_kx_fig = VERTEX;
	v_kx_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_kx_wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// Vox Solus stochastic phase-fade support with shimmering holographic phase-edge!
	float phase_edge = 0.0;
	if (kx_phase_fade < 0.995) {
		float d_thr = kx_ign(FRAGCOORD.xy);
		if (d_thr > kx_phase_fade) {
			discard;
		}
		phase_edge = smoothstep(kx_phase_fade, max(0.0, kx_phase_fade - 0.16), d_thr) * (1.0 - kx_phase_fade);
	}

	vec2 uv = UV;
	vec3 q0 = dFdx(VERTEX);
	vec3 q1 = dFdy(VERTEX);
	vec3 n_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	if (!FRONT_FACING && kx_mode != 33) {
		n_geom = -n_geom;
	}

	// Subtle geometric edge beveling on faceted crystal/plate/ring geometry
	vec3 dnx = dFdx(n_geom);
	vec3 dny = dFdy(n_geom);
	float edge_curv = clamp(length(dnx) + length(dny), 0.0, 1.0);
	if (kx_mode != 33) {
		n_geom = normalize(n_geom - 0.14 * (dnx + dny));
	}
	NORMAL = n_geom;

	vec4 c_samp = texture(tex, uv) * albedo;
	vec3 base_tex = c_samp.rgb;
	float ndv = clamp(abs(dot(NORMAL, normalize(VIEW))), 0.0, 1.0);

	float ao_out = 1.0;
	float rough_out = rough;
	float metal_out = metal;

	if (kx_mode == 0) {
		// Upgraded Ornate Solid / Kinetic Zone PBR (`standard_ornate`)
		vec2 dx_uv = dFdx(uv);
		vec2 dy_uv = dFdy(uv);
		vec3 q1p = cross(q1, n_geom);
		vec3 q0p = cross(n_geom, q0);
		vec3 t_vs = q1p * dx_uv.x + q0p * dy_uv.x;
		vec3 b_vs = q1p * dx_uv.y + q0p * dy_uv.y;
		float det = max(dot(t_vs, t_vs), dot(b_vs, b_vs));
		float sc = det == 0.0 ? 0.0 : sign(dot(cross(q0, q1), n_geom)) * inversesqrt(det);

		float lum = dot(base_tex, vec3(0.2126, 0.7152, 0.0722));
		float max_c = max(base_tex.r, max(base_tex.g, base_tex.b));
		float min_c = min(base_tex.r, min(base_tex.g, base_tex.b));
		float sat = (max_c - min_c) / max(max_c, 0.001);

		vec3 n_ts = vec3(0.0, 0.0, 1.0);
		bool has_n = false;
		if (abs(nscale) > 0.001) {
			n_ts = texture(ntex, uv).rgb * 2.0 - 1.0;
			n_ts.xy *= nscale;
			has_n = true;
		} else {
			// Synthesize crisp embossed filigree / mask / armor relief normals from 1K albedo luminance gradients
			float dl_x = dFdx(lum);
			float dl_y = dFdy(lum);
			n_ts = normalize(vec3(-dl_x * 3.4, -dl_y * 3.4, 1.0));
			has_n = true;
		}
		if (detail_layer >= 0.0) {
			vec2 d_xy = (texture(k_detail_arr, vec3(uv * detail_scale, detail_layer)).rg * 2.0 - 1.0) * 0.24 * (1.0 - smoothstep(2.5, 5.5, length(VERTEX)));
			n_ts = normalize(vec3(n_ts.xy + d_xy, max(n_ts.z, 0.2)));
		}
		if (has_n && det > 0.0) {
			vec3 n_comb = t_vs * (n_ts.x * sc) - b_vs * (n_ts.y * sc) + n_geom * n_ts.z;
			NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : n_geom;
		}
		ndv = clamp(abs(dot(NORMAL, normalize(VIEW))), 0.0, 1.0);

		float cc_out = 0.0;
		float cc_rough = 0.10;
		float aniso_out = 0.0;
		float rim_out = 0.16;
		vec3 em_out = vec3(0.0);

		if (has_orm) {
			vec3 orm = texture(orm_tex, uv).rgb;
			ao_out = mix(1.0, orm.r, 0.90);
			rough_out = clamp(orm.g * rough - edge_curv * 0.05, 0.07, 0.94);
			metal_out = clamp(orm.b * metal, 0.0, 1.0);
			float is_ash_stone = (1.0 - smoothstep(0.06, 0.16, sat)) * smoothstep(0.08, 0.22, lum) * (1.0 - smoothstep(0.42, 0.62, lum)) * (1.0 - metal_out);
			base_tex *= mix(1.0, 0.62 + 0.45 * edge_curv, is_ash_stone);
			rough_out = mix(rough_out, 0.56, is_ash_stone * 0.65);
			cc_out = (1.0 - smoothstep(0.35, 0.72, metal_out)) * (1.0 - smoothstep(0.28, 0.52, rough_out)) * 0.58;
			aniso_out = smoothstep(0.45, 0.85, metal_out) * 0.36;
			rim_out = (1.0 - metal_out) * mix(0.22, 0.32, is_ash_stone);
		} else {
			// Auto-classify ornate Extraplanar materials (gilded brass/gold, glazed Noh porcelain/alabaster, obsidian lacquer, rich silk/enamel)
			float is_gold = smoothstep(0.10, 0.26, lum) * smoothstep(0.22, 0.48, sat)
				* smoothstep(1.18, 1.48, base_tex.r / max(base_tex.b, 0.015))
				* smoothstep(0.95, 1.22, base_tex.g / max(base_tex.b, 0.015));
			float is_silver_metal = smoothstep(0.38, 0.65, lum) * (1.0 - smoothstep(0.05, 0.14, sat)) * smoothstep(0.10, 0.35, edge_curv);
			float is_porcelain = smoothstep(0.42, 0.70, lum) * (1.0 - smoothstep(0.10, 0.28, sat)) * (1.0 - is_gold);
			float is_obsidian = 1.0 - smoothstep(0.025, 0.11, lum);

			metal_out = clamp(max(metal, max(is_gold * 0.88, is_silver_metal * 0.72)), 0.0, 1.0);
			rough_out = mix(0.48, 0.21, is_gold);
			rough_out = mix(rough_out, 0.22, is_porcelain);
			rough_out = mix(rough_out, 0.27, is_obsidian);
			rough_out = clamp(rough_out - edge_curv * 0.05, 0.08, 0.88);
			cc_out = max(is_porcelain * 0.72, is_obsidian * 0.46);
			cc_rough = mix(0.12, 0.08, is_porcelain);
			aniso_out = is_gold * 0.38;
			rim_out = (1.0 - metal_out) * mix(0.20, 0.34, is_porcelain + is_obsidian * 0.5);
			// Subtle arris catchlight & warm gilded bounce
			base_tex *= 1.0 + edge_curv * mix(0.06, 0.14, metal_out);
			em_out = base_tex * (is_gold * pow(1.0 - ndv, 3.2) * 0.18 + is_porcelain * pow(1.0 - ndv, 3.6) * 0.08);
		}

		ALBEDO = max(base_tex, vec3(0.0));
		AO = ao_out;
		AO_LIGHT_AFFECT = 0.62;
		ROUGHNESS = rough_out;
		METALLIC = metal_out;
		SPECULAR = mix(0.52, 0.72, 1.0 - rough_out);
		RIM = rim_out;
		RIM_TINT = 0.72;
		CLEARCOAT = cc_out;
		CLEARCOAT_ROUGHNESS = cc_rough;
		ANISOTROPY = aniso_out;
		EMISSION = em_out;
	} else if (kx_mode == 1) {
		// Deep 3D view-parallax spiral galaxy, dust filaments & Fresnel star-mirror (`nebula_rift`)
		vec3 vw = normalize(CAMERA_POSITION_WORLD - v_kx_world);
		vec3 nw = normalize(v_kx_wnrm) * (FRONT_FACING ? 1.0 : -1.0);
		vec2 base_p = kx_mirror > 0.5 ? (uv - 0.5) * 0.34 : vec2(v_kx_fig.x, v_kx_fig.y - kx_center_y);
		vec2 par = -vw.xy / max(0.38, abs(vw.z) + 0.35);
		vec2 p_near = base_p + par * 0.055;
		vec2 p_mid  = base_p + par * 0.135;
		vec2 p_deep = base_p + par * 0.245;

		float pwr = clamp(kx_power_use, 0.0, 1.5);
		float ca = cos(0.32), sa = sin(0.32);
		vec2 gp = mat2(vec2(ca, sa), vec2(-sa, ca)) * (p_deep * kx_scale * (1.0 - 0.16 * pwr));
		gp.y *= 1.32;
		float r = length(gp);
		float th = atan(gp.y, gp.x) - kx_time * (0.38 + 0.65 * pwr);
		float log_r = log(max(r, 0.018));
		float fbm_a = kx_fbm2(gp * 2.8 + kx_time * 0.08);
		float fbm_b = kx_fbm2(gp * 4.6 - kx_time * 0.11);
		float sw1 = cos(th * 2.0 - log_r * 4.4 + fbm_a * 2.5);
		float sw2 = cos(th * 2.0 - log_r * 4.4 + 1.92 + fbm_b * 2.2);
		float arm1 = pow(max(0.0, sw1 * 0.5 + 0.5), 3.1) * exp(-r * 1.42) * smoothstep(0.02, 0.16, r);
		float arm2 = pow(max(0.0, sw2 * 0.5 + 0.5), 3.9) * exp(-r * 1.82) * smoothstep(0.04, 0.22, r);
		// Dark interstellar dust lane carving contrast inside spiral arms
		float dust_lane = smoothstep(0.36, 0.72, kx_fbm2(gp * 6.4 - vec2(kx_time * 0.05, 1.7)));
		float bulge = exp(-r * 7.8) + 0.52 * exp(-r * 2.8);
		float neb1 = kx_fbm2(p_mid * 6.2 + vec2(0.0, -kx_time * 0.06));
		float neb2 = kx_fbm2(p_deep * 3.8 + vec2(kx_time * 0.04, 2.3));

		vec3 col = kx_void;
		col += kx_col_c * pow(neb1, 2.15) * 0.92;
		col += kx_col_d * pow(neb2, 2.75) * 0.56 * exp(-r * 1.05);
		col += kx_col_b * arm1 * (1.42 + 0.72 * neb1) * (1.0 - 0.38 * dust_lane) * (1.0 + 0.50 * pwr);
		col += mix(kx_col_d, kx_col_b, 0.52) * arm2 * 1.08 * (1.0 + 0.42 * pwr);
		col += mix(kx_col_d, kx_col_a, smoothstep(0.25, 0.95, bulge)) * bulge * (1.48 + 0.85 * pwr);

		// 3-depth parallax starfields + spiral-arm H-II star clusters + subtle constellation filaments
		float st1 = kx_star_layer(p_deep + vec2(1.7, 3.1), 35.0, 0.21, kx_time);
		float st2 = kx_star_layer(p_mid  + vec2(5.3, 8.9), 21.0, 0.14, kx_time * 1.25);
		float st3 = kx_star_layer(p_near + vec2(9.1, 2.4), 13.0, 0.085, kx_time * 1.6);
		float arm_st = kx_star_layer(gp * 0.46, 28.0, 0.36, kx_time * 0.9) * (arm1 + bulge * 0.55);
		col += kx_col_a * (st1 * 0.95 + st2 * 1.32 + arm_st * 1.35) + kx_col_b * (st3 * 1.65);

		float w_ndv = clamp(abs(dot(nw, vw)), 0.0, 1.0);
		if (kx_mirror > 0.5) {
			float fres_m = pow(1.0 - w_ndv, 2.35);
			col = mix(col * 1.18 + kx_col_b * 0.18, kx_col_a * 1.55, fres_m * 0.76);
			ROUGHNESS = 0.08;
			CLEARCOAT = 0.85;
			CLEARCOAT_ROUGHNESS = 0.06;
		} else {
			col *= mix(0.32, 1.0, smoothstep(0.0, 0.30, w_ndv));
			col += kx_col_b * pow(1.0 - w_ndv, 3.8) * 0.26;
			ROUGHNESS = 0.92;
		}
		ALBEDO = vec3(0.004, 0.003, 0.012);
		EMISSION = kx_soft_hdr(col, 2.85);
	} else if (kx_mode == 3) {
		// Scrolling 3D FBM vertical-tatter & vortex smoke-dissolve (`alpha_erosion`)
		vec3 start_rgb = kx_unlit > 0.5 ? kx_void : base_tex;
		float prog = clamp((kx_y_top - v_kx_fig.y) / max(kx_y_top - kx_y_bot, 0.05), 0.0, 1.0);
		vec3 em = vec3(0.0);
		if (prog > 0.008) {
			float az = atan(v_kx_fig.x, v_kx_fig.z);
			float streak = 0.5 + 0.5 * sin(az * 13.0 + kx_noise2(vec2(az * 3.0, v_kx_fig.y * 6.0 - kx_time * 1.4)) * 5.0);
			float n3 = kx_fbm3(vec3(v_kx_fig.x * 8.5, v_kx_fig.y * 5.0 - kx_time * 1.35, v_kx_fig.z * 8.5));
			float er = mix(n3, streak, 0.42) - pow(prog, 1.10) * 0.95;
			// Soft stochastic feather at the very tip of tatters while keeping crisp depth buffer!
			if (er < -0.015 || (prog > 0.55 && er < 0.08 && kx_ign(FRAGCOORD.xy) > clamp((er + 0.015) / 0.095, 0.0, 1.0) * (1.15 - 0.55 * prog))) {
				discard;
			}
			float hot_core = 1.0 - smoothstep(-0.015, 0.055, er);
			float outer_band = 1.0 - smoothstep(0.0, 0.19, er);
			start_rgb = mix(start_rgb, kx_void, smoothstep(0.12, 0.82, prog) * 0.82);
			em = (kx_col_c * outer_band * 2.15 + mix(kx_col_c, vec3(1.0, 0.94, 0.84), 0.58) * hot_core * 1.48) * smoothstep(0.03, 0.28, prog);
		}
		ALBEDO = kx_unlit > 0.5 ? vec3(0.0) : start_rgb;
		ROUGHNESS = 0.84;
		METALLIC = 0.06;
		RIM = 0.22;
		EMISSION = kx_soft_hdr((kx_unlit > 0.5 ? start_rgb : vec3(0.0)) + em, 2.75);
	} else if (kx_mode == 4) {
		// Relativistic Doppler-beamed black-hole accretion disc & stardust ring (`accretion_disc`)
		float fres = pow(1.0 - ndv, 2.2);
		float track = exp(-pow((uv.y - 0.5) * 6.2, 2.0));
		float fbm_d = kx_fbm2(vec2(uv.x * 12.0 - kx_time * 0.55, uv.y * 8.0));
		float band = sin(uv.x * 37.699 - kx_time * 3.2 + fbm_d * 4.6);
		float plasma = pow(max(0.0, band * 0.5 + 0.5), 2.3) * (0.26 + 0.74 * track);
		float photon_ring = exp(-pow((uv.y - 0.5) * 20.0, 2.0)) * (0.72 + 0.28 * sin(uv.x * 18.85 - kx_time * 5.0));
		// Relativistic Doppler beaming: approaching limb blueshifted & boosted, receding limb warm amber
		vec3 tang_w = normalize(cross(vec3(0.0, 1.0, 0.0), v_kx_world - (MODEL_MATRIX * vec4(0.0, v_kx_fig.y, 0.0, 1.0)).xyz + vec3(1e-5)));
		vec3 view_w = normalize(CAMERA_POSITION_WORLD - v_kx_world);
		float doppler = clamp(dot(tang_w, view_w), -1.0, 1.0);
		float beam = 1.0 + 0.38 * doppler;
		float sparks = kx_star_layer(vec2(uv.x * 6.0 - kx_time * 0.18, uv.y * 2.0), 14.0, 0.26, kx_time * 2.0);
		vec3 mid_shift = mix(kx_col_d, kx_col_c, clamp(fres + 0.28 * doppler, 0.0, 1.0));
		vec3 glow = (mid_shift * (0.24 + 0.95 * plasma + 0.35 * fres)
			+ kx_col_a * (sparks * 1.35 + pow(plasma, 3.0) * 0.82 * track + photon_ring * 0.68)) * beam;
		ALBEDO = base_tex * 0.52;
		METALLIC = 0.76;
		ROUGHNESS = 0.20;
		ANISOTROPY = 0.45;
		EMISSION = kx_soft_hdr(glow, 2.90);
	} else if (kx_mode == 24) {
		// Thin-film iridescent baroque filigree (0), neon hex endoskeleton (1), UV blacklight mandala (2) (`psychedelic_surface`)
		float sc = max(kx_scale, 0.1);
		vec3 out_a = base_tex * 0.35;
		vec3 out_e = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			float swirl = kx_fbm2(uv * (6.5 * sc) + vec2(kx_time * 0.12, -kx_time * 0.09));
			float hue = fract((1.0 - ndv) * 1.65 + v_kx_fig.y * 2.2 + swirl * 1.35 - kx_time * 0.22);
			vec3 film = kx_spectrum(hue);
			float fil_fn = abs(sin((uv.x * 18.0 + swirl * 5.0) * sc) * cos((uv.y * 18.0 - swirl * 4.0) * sc));
			float filigree = smoothstep(0.085, 0.015, fil_fn);
			float fres = pow(1.0 - ndv, 1.85);
			out_a = mix(film * 0.28, kx_col_d * 0.85, filigree * 0.88);
			out_e = mix(film * (0.62 + 0.58 * fres) * kx_gain, kx_col_d * (0.95 + 0.45 * fres), filigree * 0.86);
			METALLIC = mix(0.35, 0.90, filigree);
			ROUGHNESS = mix(0.16, 0.22, filigree);
			CLEARCOAT = 0.72 * (1.0 - filigree);
			CLEARCOAT_ROUGHNESS = 0.08;
		} else if (kx_sub_mode < 1.5) {
			// Sub 1: Neon Rainbow Hex-Cell Endoskeleton under beveled dark carbon-obsidian struts
			vec2 hp = vec2(atan(v_kx_fig.x, v_kx_fig.z) * 5.5, v_kx_fig.y * 26.0) * sc;
			vec2 row_off = mod(floor(hp.y), 2.0) > 0.5 ? vec2(0.5, 0.0) : vec2(0.0);
			vec2 gv = fract(hp + row_off) - 0.5;
			vec2 cid = floor(hp + row_off);
			float d_cell = length(gv);
			float cell_mask = smoothstep(0.44, 0.27, d_cell);
			float h_cell = kx_hash12(cid);
			float hue_c = fract(h_cell + v_kx_fig.y * 1.4 - kx_time * 0.32);
			vec3 neon = kx_spectrum(hue_c) * (1.05 + 0.32 * sin(kx_time * 3.8 + h_cell * 12.0)) * kx_gain;
			out_a = mix(vec3(0.018, 0.015, 0.028), neon * 0.22, cell_mask);
			out_e = neon * cell_mask;
			METALLIC = mix(0.55, 0.15, cell_mask);
			ROUGHNESS = mix(0.24, 0.16, cell_mask);
			CLEARCOAT = 0.55 * (1.0 - cell_mask);
		} else {
			// Sub 2: UV Blacklight Kaleidoscope Mandala Tapestry
			float w1 = sin(uv.x * 37.7 * sc + sin(uv.y * 24.0 - kx_time * 1.8) * 2.5);
			float w2 = cos(uv.y * 31.4 * sc - cos(uv.x * 18.0 + kx_time * 1.4) * 2.5);
			float hue_m = fract((w1 * w2) * 0.45 + v_kx_fig.y * 1.6 - kx_time * 0.25);
			vec3 uv_col = kx_spectrum(hue_m) * kx_gain;
			out_a = base_tex * 0.42;
			out_e = mix(uv_col * 0.58, uv_col * 1.15, pow(1.0 - ndv, 1.6));
			METALLIC = 0.18;
			ROUGHNESS = 0.32;
		}
		ALBEDO = out_a;
		EMISSION = kx_soft_hdr(out_e, 2.70);
	} else if (kx_mode == 31) {
		// Total-eclipse light-swallowing umbral void with razor chromosphere limb & Baily's bead shimmer (`eclipse_void`)
		float f_ndv = clamp(dot(NORMAL, normalize(VIEW)), 0.0, 1.0);
		float limb = pow(1.0 - f_ndv, 5.0) * (0.88 + 0.12 * sin(kx_time * 4.2));
		float baily = pow(1.0 - f_ndv, 11.0) * (0.65 + 0.35 * sin(atan(NORMAL.y, NORMAL.x) * 9.0 - kx_time * 2.6));
		vec3 limb_c = mix(vec3(1.0, 0.36, 0.05), kx_col_b, pow(1.0 - f_ndv, 2.0)) * limb * kx_gain
			+ vec3(1.0, 0.96, 0.84) * baily * (kx_gain * 0.75);
		ALBEDO = vec3(0.002, 0.0015, 0.003);
		ROUGHNESS = 0.95;
		SPECULAR = 0.05;
		EMISSION = kx_soft_hdr(limb_c, 2.95);
	} else if (kx_mode == 32) {
		// Volcanic obsidian tectonic armor split by surging white-gold solar magma fissures (`solar_veins`)
		vec3 raw_t = texture(tex, uv).rgb;
		float vein_lum = max(raw_t.r, max(raw_t.g, raw_t.b));
		float is_crack = smoothstep(0.08, 0.38, vein_lum);
		float hot_core = smoothstep(0.42, 0.92, vein_lum);
		float surge = 0.80 + 0.26 * sin(kx_time * 3.2 - v_kx_fig.y * 9.5 + kx_noise2(uv * 10.0 - vec2(0.0, kx_time * 0.7)) * 4.5);
		vec3 basalt = base_tex * 0.48 + vec3(0.025, 0.016, 0.014) * edge_curv;
		vec3 rim_heat = vec3(0.48, 0.14, 0.02) * pow(1.0 - ndv, 3.0) * 0.42;
		vec3 magma = mix(vec3(0.92, 0.26, 0.03), vec3(1.0, 0.84, 0.32), hot_core) * (kx_gain * 0.96 * surge);
		magma += vec3(1.0, 0.97, 0.86) * pow(hot_core, 2.4) * 0.55 * surge;
		ALBEDO = mix(basalt, vec3(0.12, 0.04, 0.01), is_crack);
		ROUGHNESS = mix(0.32, 0.18, is_crack);
		METALLIC = mix(0.28, 0.05, is_crack);
		CLEARCOAT = 0.42 * (1.0 - is_crack);
		CLEARCOAT_ROUGHNESS = 0.14;
		EMISSION = kx_soft_hdr(rim_heat * (1.0 - is_crack) + magma * is_crack, 2.85);
	} else if (kx_mode == 33) {
		// 3D-Projected 4D Schlegel Prismatic Tesseracts (`tesseract_weaver` satellites)
		float t_h = fract(v_kx_hue + v_kx_w4 * 0.20 + (1.0 - ndv) * 0.36);
		vec3 c0 = vec3(0.20, 0.48, 0.98);
		vec3 c1 = vec3(0.28, 0.88, 1.00);
		vec3 c2 = vec3(0.56, 0.30, 0.98);
		vec3 c3 = vec3(0.92, 0.42, 0.96);
		vec3 prism_s = t_h < 0.25 ? mix(c0, c1, t_h * 4.0)
			: (t_h < 0.50 ? mix(c1, c2, (t_h - 0.25) * 4.0)
			: (t_h < 0.75 ? mix(c2, c3, (t_h - 0.50) * 4.0) : mix(c3, c0, (t_h - 0.75) * 4.0)));
		float fres = pow(1.0 - ndv, 2.15);
		ALBEDO = mix(vec3(0.16, 0.36, 0.78), prism_s, 0.52);
		METALLIC = 0.62;
		ROUGHNESS = 0.14;
		CLEARCOAT = 0.82;
		CLEARCOAT_ROUGHNESS = 0.06;
		EMISSION = kx_soft_hdr(prism_s * (0.38 + 0.95 * fres), 2.40);
	} else {
		// Mode 5: Upgraded Ocular Gaze / Cyclopean Core / Solar-Plasma Spirit-Flame (`emissive_blaze`)
		float p = 1.0 + kx_pulse * sin(kx_time * 3.6 + uv.x * 6.2831853);
		float core_focus = pow(ndv, 1.35);
		float n_pl = kx_fbm2(uv * 11.0 + vec2(kx_time * 0.24, -kx_time * 0.52));
		float plasma_vein = 0.76 + 0.42 * smoothstep(0.32, 0.76, n_pl);
		float iris_tex = 0.92 + 0.12 * sin(atan(NORMAL.y, NORMAL.x) * 16.0 + n_pl * 3.2);
		vec3 blaze_base = mix(base_tex, kx_col_a, 0.80);
		vec3 hot_center = mix(blaze_base * 0.88, mix(blaze_base, vec3(1.0, 0.99, 0.94), 0.48), clamp(core_focus * 0.72 + (plasma_vein - 0.76) * 0.95, 0.0, 1.0));
		vec3 col = hot_center * (kx_gain * 0.86 * p * iris_tex * plasma_vein);
		ALBEDO = blaze_base * 0.12;
		ROUGHNESS = 0.11;
		CLEARCOAT = 0.72;
		CLEARCOAT_ROUGHNESS = 0.05;
		EMISSION = kx_soft_hdr(col, 2.75);
	}

	if (phase_edge > 0.001) {
		EMISSION += kx_spectrum(fract(v_kx_fig.y * 1.8 - kx_time * 0.6)) * phase_edge * 2.2;
	}

	// Interactive Character Lab debug mode parity (1=RGB Layer Audit, 2=Normals, 3=ORM, 4=Curvature Bevel)
	if (debug_mode != 0) {
		ALBEDO = vec3(0.0);
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		SPECULAR = 0.0;
		CLEARCOAT = 0.0;
		ANISOTROPY = 0.0;
		RIM = 0.0;
		float h_lam = 0.34 + 0.66 * (0.5 + 0.5 * dot(NORMAL, normalize(vec3(0.32, 0.74, 0.58))));
		if (debug_mode == 1) {
			EMISSION = debug_rgb * h_lam;
		} else if (debug_mode == 2) {
			vec3 wn_v = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz) * 0.5 + 0.5;
			EMISSION = pow(clamp(wn_v, vec3(0.0), vec3(1.0)), vec3(2.2));
		} else if (debug_mode == 3) {
			EMISSION = pow(clamp(vec3(ao_out, rough_out, metal_out), vec3(0.0), vec3(1.0)), vec3(2.2));
		} else {
			vec3 bev_c = mix(vec3(0.07, 0.09, 0.13) * h_lam, vec3(0.12, 0.82, 0.98), clamp(edge_curv * 1.4, 0.0, 1.0));
			EMISSION = pow(clamp(bev_c, vec3(0.0), vec3(1.0)), vec3(2.2));
		}
	}

	if (kx_mode != 33) {
		vec4 bc = PROJECTION_MATRIX * vec4(VERTEX.xy, VERTEX.z - BACK_DEPTH, 1.0);
		DEPTH = FRONT_FACING ? FRAGCOORD.z : bc.z / bc.w;
	}
}
