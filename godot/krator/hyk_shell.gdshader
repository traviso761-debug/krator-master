// Krator Hykkousoi Organic Calcareous Shell, Coral, Barnacle & Nacre Shader (Godot 4.7.2 Forward+)
// World-metre triplanar PBR (zero untextured surfaces, zero ALPHA so opaque early-Z prepass & SSAO stay active,
// zero pow(0, k) Vulkan NaN traps).
// Supports:
//  - Smooth SDF host-to-coral biological fusion via UV.x (0 = weathered sea concrete -> 0.5 = calcified barnacle root collar -> 1 = coral/shell)
//  - Cavity / pore ambient occlusion & recessed lip darkening via UV.y (0 = deep cavity -> 1 = exposed ridge)
//  - Domain-warped accretion growth rings + 3D Worley (F2 - F1) barnacle plate borders & porous calice pits
//  - Calcareous Subsurface Scattering (SSS_STRENGTH, SSS_TRANSMITTANCE_COLOR, BACKLIGHT)
//  - View-angle thin-film mother-of-pearl iridescence + Clearcoat (nacre_amount, clearcoat_amount)
//  - Intertidal barnacle/algae tideline crust around sea_level_y, splash-zone wet sheen, and subsea turquoise caustics
//  - MultiMesh INSTANCE_CUSTOM variation (.x = hue/warmth shift, .y = crust/age, .z = nacre boost, .w = enabled)
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D crust_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crust_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D crust_rough : filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D host_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D host_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D host_rough : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 tile_m = vec2(3.2, 3.2);
uniform vec2 crust_tile_m = vec2(2.0, 2.0);
uniform vec2 host_tile_m = vec2(6.4, 6.4);

uniform vec3 base_tint = vec3(0.93, 0.88, 0.79);
uniform vec3 warm_accent = vec3(0.88, 0.56, 0.45);
uniform vec3 teal_shadow = vec3(0.18, 0.44, 0.43);
uniform vec3 crust_tint = vec3(0.26, 0.25, 0.21);
uniform vec3 weed_tint = vec3(0.12, 0.24, 0.13);
uniform vec3 host_tint = vec3(0.64, 0.63, 0.60);

uniform float source_mean = 0.74;
uniform float tint_keep = 0.24;
uniform float use_host_blend = 0.0;
uniform float use_cavity_uv = 1.0;
uniform float vcol_max_luma = 2.0;

uniform float rough_base = 0.56;
uniform float rough_lift = 0.10;
uniform float metallic_base = 0.02;
uniform float specular_base = 0.46;
uniform float normal_scale = 0.92;

uniform float growth_ring_amp = 0.24;
uniform float growth_ring_freq = 2.4;
uniform float barnacle_relief = 0.30;
uniform float barnacle_freq = 3.2;

uniform float sss_amount = 0.45;
uniform vec3 sss_color = vec3(0.95, 0.54, 0.38);
uniform float backlight_amount = 0.20;

uniform float nacre_amount = 0.0;
uniform float clearcoat_amount = 0.0;
uniform float clearcoat_rough = 0.16;

uniform float sea_level_y = 0.0;
uniform float tide_enable = 1.0;
uniform float splash_encrust_m = 2.5;
uniform float caustics_strength = 0.40;
uniform float night_pearl_glow = 0.0;
uniform vec3 night_glow_col = vec3(1.0, 0.72, 0.38);

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_custom;
varying vec4 v_vcol;

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

vec3 hash33(vec3 p3) {
	p3 = fract(p3 * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yxz + 33.33);
	return fract((p3.xxy + p3.yxx) * p3.zyx);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash13(i), hash13(i + vec3(1.0, 0.0, 0.0)), f.x),
		    mix(hash13(i + vec3(0.0, 1.0, 0.0)), hash13(i + vec3(1.0, 1.0, 0.0)), f.x), f.y),
		mix(mix(hash13(i + vec3(0.0, 0.0, 1.0)), hash13(i + vec3(1.0, 0.0, 1.0)), f.x),
		    mix(hash13(i + vec3(0.0, 1.0, 1.0)), hash13(i + vec3(1.0, 1.0, 1.0)), f.x), f.y),
		f.z
	);
}

float fbm3(vec3 p) {
	float v = 0.0;
	float a = 0.52;
	for (int k = 0; k < 3; k++) {
		v += a * noise3(p);
		p = p * 2.07 + vec3(13.7, 7.3, 19.1);
		a *= 0.5;
	}
	return v;
}

// 3D Worley cellular distances: returns vec2(F1, F2 - F1)
// F1 = distance to cell center (sponge pores / calice cups)
// F2 - F1 = 0 on irregular polygonal plate seams (barnacle plates & coral trabeculae)
vec2 worley3(vec3 p) {
	vec3 ip = floor(p);
	vec3 fp = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int z = -1; z <= 1; z++) {
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec3 g = vec3(float(x), float(y), float(z));
				vec3 o = hash33(ip + g);
				vec3 r = g + o - fp;
				float d = dot(r, r);
				if (d < d1) {
					d2 = d1;
					d1 = d;
				} else if (d < d2) {
					d2 = d;
				}
			}
		}
	}
	float s1 = sqrt(max(d1, 1e-6));
	float s2 = sqrt(max(d2, 1e-6));
	return vec2(s1, s2 - s1);
}

vec3 triplanar_rgb(sampler2D tex, vec3 wp, vec3 bw, vec2 tm) {
	vec2 inv_t = 1.0 / max(tm, vec2(0.05));
	vec2 ux = vec2(wp.z, -wp.y) * inv_t;
	vec2 uy = wp.xz * inv_t;
	vec2 uz = vec2(wp.x, -wp.y) * inv_t;
	return texture(tex, ux).rgb * bw.x + texture(tex, uy).rgb * bw.y + texture(tex, uz).rgb * bw.z;
}

float triplanar_r(sampler2D tex, vec3 wp, vec3 bw, vec2 tm) {
	vec2 inv_t = 1.0 / max(tm, vec2(0.05));
	vec2 ux = vec2(wp.z, -wp.y) * inv_t;
	vec2 uy = wp.xz * inv_t;
	vec2 uz = vec2(wp.x, -wp.y) * inv_t;
	return texture(tex, ux).r * bw.x + texture(tex, uy).r * bw.y + texture(tex, uz).r * bw.z;
}

vec3 triplanar_nrm_delta(sampler2D tex, vec3 wp, vec3 wn, vec3 bw, vec2 tm) {
	vec2 inv_t = 1.0 / max(tm, vec2(0.05));
	vec2 nx = texture(tex, vec2(wp.z, -wp.y) * inv_t).rg * 2.0 - 1.0;
	vec2 ny = texture(tex, wp.xz * inv_t).rg * 2.0 - 1.0;
	vec2 nz = texture(tex, vec2(wp.x, -wp.y) * inv_t).rg * 2.0 - 1.0;
	float sx = wn.x >= 0.0 ? 1.0 : -1.0;
	float sz = wn.z >= 0.0 ? 1.0 : -1.0;
	return vec3(0.0, -nx.y, nx.x * sx) * bw.x
	     + vec3(ny.x, 0.0, ny.y) * bw.y
	     + vec3(nz.x * sz, -nz.y, 0.0) * bw.z;
}

// Dual-layer animated underwater sun caustics below sea_level_y
float water_caustics(vec3 wp, float t) {
	vec2 p1 = wp.xz * 0.42 + vec2(wp.y * 0.14, -wp.y * 0.11) + vec2(t * 0.16, -t * 0.11);
	vec2 p2 = wp.xz * 0.61 - vec2(wp.y * 0.09, wp.y * 0.15) + vec2(-t * 0.13, t * 0.18);
	vec2 w1 = worley3(vec3(p1.x, wp.y * 0.22 + t * 0.08, p1.y));
	vec2 w2 = worley3(vec3(p2.x, wp.y * 0.18 - t * 0.07, p2.y));
	float c1 = 1.0 - smoothstep(0.0, 0.18, w1.y);
	float c2 = 1.0 - smoothstep(0.0, 0.20, w2.y);
	return clamp(c1 * 0.65 + c2 * 0.55 + c1 * c2 * 0.85, 0.0, 1.8);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_custom = INSTANCE_CUSTOM;
	v_vcol = COLOR;
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 an = abs(wn);
	// Pure multiplication for 4th-power triplanar weights (zero pow(0, k) NaN risk on Vulkan)
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	// Domain-warped 3D coordinates for organic accretion bands & cellular relief
	vec3 warp = vec3(
		fbm3(v_wp * 0.35 + vec3(3.1, 7.7, 1.9)),
		fbm3(v_wp * 0.35 + vec3(11.3, 2.5, 8.4)),
		fbm3(v_wp * 0.35 + vec3(5.9, 14.1, 4.2))
	) - 0.5;
	vec3 wp_org = v_wp + warp * 0.85;

	// Sample primary calcareous shell / coral PBR maps
	vec3 tex_alb = triplanar_rgb(albedo_tex, v_wp, bw, tile_m);
	float tex_rgh = triplanar_r(rough_tex, v_wp, bw, tile_m);
	vec3 tex_nrm = triplanar_nrm_delta(normal_tex, v_wp, wn, bw, tile_m);

	// Gain normalization matching Krator materials.json tint.keep & source_mean
	float gain = 1.0 / max(source_mean, 0.08);
	vec3 detail_grey = clamp(tex_alb * gain, vec3(0.15), vec3(2.2));
	vec3 vcol_rgb = v_vcol.rgb;
	float v_luma = dot(vcol_rgb, vec3(0.299, 0.587, 0.114));
	if (v_luma > vcol_max_luma) {
		vcol_rgb *= (vcol_max_luma / max(v_luma, 1e-4));
	}
	vec3 tint = base_tint * vcol_rgb;
	if (v_custom.w > 0.5) {
		tint = mix(tint, warm_accent, clamp(v_custom.x * 0.55, 0.0, 0.65));
		tint *= 0.84 + 0.32 * fract(v_custom.x * 3.17 + 0.3);
	}
	vec3 shell_col = mix(detail_grey * tint, tex_alb * tint * 1.15, clamp(tint_keep, 0.0, 1.0));

	// Organic growth rings & coral blush variations
	float g_phase = wp_org.y * growth_ring_freq + fbm3(wp_org * 0.85) * 3.2;
	float g_ring = 0.5 + 0.5 * sin(g_phase * 6.2831853);
	float g_ridge = smoothstep(0.15, 0.88, g_ring);
	float blush_noise = smoothstep(0.42, 0.78, fbm3(wp_org * 0.28 + 19.3));
	shell_col = mix(shell_col, shell_col * (0.86 + 0.24 * g_ridge), growth_ring_amp);
	shell_col = mix(shell_col, mix(shell_col, warm_accent * detail_grey, 0.38), blush_noise * 0.55);

	// 3D Worley cellular barnacle plates & coral calice micro-pits
	vec2 cell_w = worley3(wp_org * barnacle_freq);
	float plate_seam = 1.0 - smoothstep(0.0, 0.14, cell_w.y);
	float pore_pit = 1.0 - smoothstep(0.04, 0.24, cell_w.x);
	float rel_k = barnacle_relief + (v_custom.w > 0.5 ? v_custom.y * 0.35 : 0.0);
	shell_col *= 1.0 - rel_k * (0.26 * plate_seam + 0.32 * pore_pit);
	shell_col = mix(shell_col, teal_shadow * detail_grey, pore_pit * rel_k * 0.22);

	float rough = clamp(tex_rgh + rough_lift + (rough_base - 0.55) * 0.5 + rel_k * 0.16 * plate_seam - 0.08 * g_ridge, 0.08, 0.98);
	float metal = metallic_base;
	float spec = specular_base;
	float sss_k = sss_amount;
	float nacre_k = clamp(nacre_amount + (v_custom.w > 0.5 ? v_custom.z : 0.0), 0.0, 1.0);
	float ccoat = clearcoat_amount;

	// Analytic 3D gradient of cellular + growth-ring relief for crisp biological micro-normals
	float eps = 0.035;
	float h0 = g_ridge * growth_ring_amp * 0.35 - (plate_seam * 0.5 + pore_pit * 0.6) * rel_k;
	float hx = (0.5 + 0.5 * sin(((wp_org.y) * growth_ring_freq + fbm3((wp_org + vec3(eps, 0.0, 0.0)) * 0.85) * 3.2) * 6.2831853)) * growth_ring_amp * 0.35
	         - (1.0 - smoothstep(0.0, 0.14, worley3((wp_org + vec3(eps, 0.0, 0.0)) * barnacle_freq).y)) * 0.5 * rel_k;
	float hy = (0.5 + 0.5 * sin(((wp_org.y + eps) * growth_ring_freq + fbm3((wp_org + vec3(0.0, eps, 0.0)) * 0.85) * 3.2) * 6.2831853)) * growth_ring_amp * 0.35
	         - (1.0 - smoothstep(0.0, 0.14, worley3((wp_org + vec3(0.0, eps, 0.0)) * barnacle_freq).y)) * 0.5 * rel_k;
	vec3 bio_nrm = vec3(h0 - hx, h0 - hy, (h0 - hx) * 0.5) * 2.4;
	vec3 nrm_delta = tex_nrm + bio_nrm;

	// Optional SDF host-to-coral biological fusion (UV.x: 0 = Ancient sea-concrete, 0.5 = calcified barnacle collar, 1 = Hykkousoi coral shell)
	float cavity_ao = (use_cavity_uv > 0.5 && UV.y > 0.001) ? clamp(UV.y, 0.15, 1.0) : 1.0;
	if (use_host_blend > 0.5) {
		float cb = clamp(UV.x, 0.0, 1.0);
		float n_edge = fbm3(v_wp * 1.45 + 5.7) * 0.34 - 0.17;
		float coral_w = smoothstep(0.32, 0.72, cb + n_edge);
		// Calcified root-collar band peaks right along the smooth-boolean fusion fillet!
		float root_collar = smoothstep(0.12, 0.46, cb + n_edge * 0.7) * (1.0 - smoothstep(0.52, 0.86, cb + n_edge * 0.7));

		vec3 h_alb = triplanar_rgb(host_albedo, v_wp, bw, host_tile_m) * host_tint;
		float h_rgh = clamp(triplanar_r(host_rough, v_wp, bw, host_tile_m) + 0.14, 0.25, 0.98);
		vec3 h_nrm = triplanar_nrm_delta(host_normal, v_wp, wn, bw, host_tile_m);

		vec3 c_alb = triplanar_rgb(crust_albedo, v_wp, bw, crust_tile_m) * mix(crust_tint, base_tint * 0.72, 0.55);
		float c_rgh = clamp(triplanar_r(crust_rough, v_wp, bw, crust_tile_m) + 0.18, 0.40, 0.98);
		vec3 c_nrm = triplanar_nrm_delta(crust_normal, v_wp, wn, bw, crust_tile_m);

		shell_col = mix(h_alb, shell_col, coral_w);
		shell_col = mix(shell_col, c_alb, root_collar * 0.78);
		rough = mix(h_rgh, rough, coral_w);
		rough = mix(rough, c_rgh, root_collar * 0.75);
		nrm_delta = mix(h_nrm, nrm_delta, coral_w);
		nrm_delta = mix(nrm_delta, c_nrm * 1.35, root_collar * 0.75);
		sss_k *= coral_w * (1.0 - root_collar * 0.65);
		nacre_k *= coral_w;
		ccoat *= coral_w;
	}

	// Cavity / pore reveal darkening & mossy shelf patina on upward-facing crevices
	shell_col *= mix(0.52, 1.0, cavity_ao);
	float up_moss = smoothstep(0.55, 0.95, wn.y) * smoothstep(0.46, 0.78, fbm3(v_wp * 0.45 + 31.0)) * smoothstep(1.0, 6.0, v_wp.y - sea_level_y);
	shell_col = mix(shell_col, weed_tint * (0.75 + 0.5 * fbm3(v_wp * 3.1)), up_moss * 0.48);
	rough = mix(rough, 0.92, up_moss * 0.50);

	// Intertidal barnacle/algae tideline crust, high-climb barnacle colonies, splash-zone wet sheen & subsea caustics
	vec3 emission_col = vec3(0.0);
	if (tide_enable > 0.5) {
		float dy = v_wp.y - sea_level_y;
		float tide_n = (fbm3(vec3(v_wp.x * 0.7, v_wp.y * 1.3, v_wp.z * 0.7)) - 0.5) * 0.95;
		float dy_w = dy + tide_n;

		// Dark barnacle & mussel tideline band [-2.4 m .. +2.2 m] + patchy barnacle colonies climbing up to splash_encrust_m!
		float tide_band = smoothstep(-3.2, -0.75, dy_w) * (1.0 - smoothstep(0.65, 2.35, dy_w));
		float high_colonies = (1.0 - smoothstep(1.5, max(2.5, splash_encrust_m), dy + tide_n * 2.5))
		                    * smoothstep(-4.0, 0.2, dy)
		                    * smoothstep(0.46, 0.72, fbm3(v_wp * 0.24 + vec3(7.1, 3.4, 11.9)));
		float crust_k = clamp(tide_band * 0.82 + high_colonies * 0.74, 0.0, 0.92);

		vec3 t_alb = triplanar_rgb(crust_albedo, v_wp, bw, crust_tile_m) * mix(crust_tint, warm_accent * 0.62, high_colonies * 0.45);
		vec3 t_nrm = triplanar_nrm_delta(crust_normal, v_wp, wn, bw, crust_tile_m);
		float algae = smoothstep(-1.8, -0.1, dy_w) * (1.0 - smoothstep(0.25, 1.45, dy_w)) * smoothstep(0.38, 0.72, fbm3(v_wp * 1.7 + 12.0));

		shell_col = mix(shell_col, t_alb, crust_k);
		shell_col = mix(shell_col, weed_tint * 0.85, algae * 0.68);
		nrm_delta = mix(nrm_delta, t_nrm * 1.45, crust_k * 0.85);
		rough = mix(rough, 0.90, crust_k * 0.72);

		// Wet wave-wash sheen [-0.2 m .. +0.95 m]
		float wet = (1.0 - smoothstep(-0.1, 1.05, dy + tide_n * 0.35)) * smoothstep(-1.2, -0.05, dy);
		shell_col *= mix(1.0, 0.76, wet);
		rough = mix(rough, 0.14, wet * 0.78);
		ccoat = max(ccoat, wet * 0.55);

		// Underwater reef absorption & sun caustics below sea_level_y
		if (dy < 0.05) {
			float sub = smoothstep(0.05, -0.35, dy);
			float depth = max(0.0, -dy);
			float absorb = clamp(1.0 - exp(-depth * 0.085), 0.0, 0.82);
			vec3 water_tint = vec3(0.04, 0.30, 0.34);
			shell_col = mix(shell_col, mix(shell_col * vec3(0.55, 0.88, 0.92), water_tint, absorb), sub);
			float caust = water_caustics(v_wp, TIME) * exp(-depth * 0.09) * max(0.15, wn.y * 0.65 + 0.35);
			emission_col += vec3(0.12, 0.46, 0.48) * caust * caustics_strength * sub;
			sss_k *= (1.0 - absorb * 0.5);
		}
	}

	// Apply perturbed world normal into view space before Fresnel iridescence (NaN-safe guard)
	vec3 cand_n = NORMAL + (mat3(VIEW_MATRIX) * nrm_delta) * normal_scale;
	vec3 view_nrm = dot(cand_n, cand_n) > 1e-6 ? normalize(cand_n) : NORMAL;
	NORMAL = view_nrm;

	// Mother-of-pearl / nacre thin-film spectral iridescence at grazing angles
	if (nacre_k > 0.005) {
		float ndv = clamp(abs(dot(view_nrm, VIEW)), 0.0, 1.0);
		float om = 1.0 - ndv;
		float om2 = om * om;
		float fres = om2 * om;
		float film_phase = fres * 1.75 + g_ring * 0.42 + fbm3(wp_org * 1.4) * 0.35;
		vec3 irid = 0.5 + 0.5 * cos(6.2831853 * (vec3(0.00, 0.33, 0.67) + film_phase));
		// Pearl-rose -> emerald-seafoam -> kingfisher-teal play of colour
		vec3 pearl_tint = mix(vec3(1.02, 0.82, 0.88), vec3(0.68, 1.04, 0.96), irid.g);
		pearl_tint = mix(pearl_tint, irid * 1.28 + vec3(0.32), 0.62);
		shell_col = mix(shell_col, shell_col * pearl_tint, nacre_k * (0.24 + 0.66 * fres));
		rough = mix(rough, 0.16 + 0.08 * tex_rgh, nacre_k * 0.82);
		metal = mix(metal, 0.18, nacre_k);
		spec = mix(spec, 0.72, nacre_k);
		ccoat = max(ccoat, nacre_k * 0.78);
	}

	if (night_pearl_glow > 0.001) {
		emission_col += night_glow_col * night_pearl_glow * (0.65 + 0.35 * g_ridge);
	}

	if (any(isnan(shell_col)) || any(isinf(shell_col))) {
		shell_col = base_tint;
	}
	if (any(isnan(emission_col)) || any(isinf(emission_col))) {
		emission_col = vec3(0.0);
	}

	float sss_clamped = clamp(sss_k, 0.0, 1.0);
	float cc_clamped = clamp(ccoat, 0.0, 1.0);

	ALBEDO = clamp(shell_col, vec3(0.0), vec3(1.4));
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	METALLIC = clamp(metal, 0.0, 1.0);
	SPECULAR = clamp(spec, 0.0, 1.0);
	AO = clamp(cavity_ao * (1.0 - 0.35 * pore_pit * rel_k), 0.1, 1.0);
	AO_LIGHT_AFFECT = 0.55;

	// Always write optional ubershader outputs unconditionally so SPIR-V never leaves uninitialized NaNs when sss_k == 0 or ccoat == 0!
	BACKLIGHT = sss_color * (backlight_amount * sss_clamped);
	CLEARCOAT = cc_clamped;
	CLEARCOAT_ROUGHNESS = clamp(clearcoat_rough, 0.05, 1.0);
	EMISSION = clamp(emission_col, vec3(0.0), vec3(4.0));
}
