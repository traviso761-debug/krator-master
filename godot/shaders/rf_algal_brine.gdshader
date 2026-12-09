shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// RIFT BIOME WATER SHADER (`godot/shaders/rf_algal_brine.gdshader`).
// Mode 0 (`water_mode = 0`): Abyssal Terminal Algal Sea & Hyperjungle Brine (`RIFT_LAKE.hue` yellow-chartreuse
//   sulfurous algal swirls over deep emerald-amber brine, warm specular ripples, and nocturnal cyan-violet
//   bioluminescent dinoflagellate shimmer!).
// Mode 1 (`water_mode = 1`): Cool Crystalline Sky-Island Cloud-Forest Cascade & Gully Stream (`highland`),
//   aerated silver-cerulean mountain water with white frothy cascade ribbons.

uniform int water_mode = 0;
uniform vec3 deep_col = vec3(0.05, 0.14, 0.10);
uniform vec3 mid_col = vec3(0.24, 0.38, 0.12);
uniform vec3 algal_col = vec3(0.62, 0.68, 0.16);
uniform vec3 biolum_col = vec3(0.18, 0.92, 0.78);
uniform float night_glow = 0.0;
uniform sampler2D mat_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_mat_tex = false;

varying vec3 v_wp;
varying vec3 v_wn;

float rf_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float rf_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(rf_hash(i + vec2(0.0, 0.0)), rf_hash(i + vec2(1.0, 0.0)), u.x),
		mix(rf_hash(i + vec2(0.0, 1.0)), rf_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float rf_fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		s += a * rf_noise(p);
		p = rot * p * 2.03 + vec2(7.3, 3.1);
		a *= 0.5;
	}
	return s;
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float t = TIME;
	vec2 p = v_wp.xz;
	vec3 to_cam = CAMERA_POSITION_WORLD - v_wp;
	float dist = length(to_cam);
	vec3 V = dist > 1e-4 ? to_cam / dist : vec3(0.0, 1.0, 0.0);
	float fres = pow(1.0 - clamp(dot(normalize(v_wn), V), 0.0, 1.0), 3.2);

	if (water_mode == 0) {
		// Swirling convective & drift eddies of canonical yellow-emerald Rift algae (`NOTES.md` "yellow with algae")
		vec2 warp = vec2(
			rf_fbm(p * 0.022 + vec2(t * 0.018, -t * 0.012)),
			rf_fbm(p * 0.022 + vec2(-t * 0.014, t * 0.016) + vec2(11.4, 5.7))
		);
		float swirl = rf_fbm(p * 0.045 + warp * 2.4 - vec2(t * 0.022, t * 0.010));
		float ribbon = smoothstep(0.50, 0.76, swirl);
		float scum_fil = smoothstep(0.66, 0.86, rf_fbm(p * 0.13 + warp * 3.1 + vec2(t * 0.03, 0.0)));

		vec3 tex_tint = vec3(1.0);
		if (has_mat_tex) {
			tex_tint = mix(vec3(1.0), texture(mat_albedo, p * 0.055 + warp * 0.18).rgb * 1.35, 0.38);
		}

		vec3 col = mix(deep_col, mid_col, smoothstep(0.24, 0.62, swirl));
		col = mix(col, algal_col * tex_tint, ribbon * 0.72 + scum_fil * 0.34);
		// Iridescent violet-teal sky reflection complement at grazing angles (`NOTES.md`: yellow lake <-> blue-violet complement!)
		col = mix(col, vec3(0.22, 0.28, 0.44), fres * 0.42 * (1.0 - scum_fil * 0.65));

		// Ripple normal perturbation
		float e = 0.24;
		float h0 = rf_noise(p * 1.15 + vec2(t * 0.55, t * 0.38)) + 0.5 * rf_noise(p * 2.7 - vec2(t * 0.72, t * 0.41));
		float hx = rf_noise((p + vec2(e, 0.0)) * 1.15 + vec2(t * 0.55, t * 0.38)) + 0.5 * rf_noise((p + vec2(e, 0.0)) * 2.7 - vec2(t * 0.72, t * 0.41));
		float hz = rf_noise((p + vec2(0.0, e)) * 1.15 + vec2(t * 0.55, t * 0.38)) + 0.5 * rf_noise((p + vec2(0.0, e)) * 2.7 - vec2(t * 0.72, t * 0.41));
		float rip_fade = (1.0 - smoothstep(45.0, 260.0, dist)) * (1.0 - scum_fil * 0.55);
		vec3 n_ws = normalize(vec3((h0 - hx) * 0.26 * rip_fade, 1.0, (h0 - hz) * 0.26 * rip_fade));

		// Nocturnal bioluminescent swirl ribbons along algal eddy fronts
		float bio_front = smoothstep(0.56, 0.72, swirl) * (1.0 - smoothstep(0.74, 0.88, swirl));
		vec3 em = biolum_col * (bio_front * (0.12 + 1.55 * night_glow) + scum_fil * 0.32 * night_glow);

		ALBEDO = col;
		NORMAL = normalize((VIEW_MATRIX * vec4(n_ws, 0.0)).xyz);
		ROUGHNESS = mix(0.07, 0.46, clamp(ribbon * 0.45 + scum_fil * 0.65, 0.0, 1.0));
		SPECULAR = mix(0.68, 0.24, scum_fil);
		EMISSION = em;
	} else {
		// Cool Sky-Island Cloud-Forest Cascade & Mountain Stream (`highland`)
		float slope_k = clamp(1.0 - abs(v_wn.y), 0.0, 1.0);
		vec2 flow_uv = vec2(p.x * 0.32, p.y * 0.32 - t * 1.45);
		float streak = rf_fbm(flow_uv * vec2(2.4, 0.85));
		float foam = smoothstep(0.54 - slope_k * 0.32, 0.82 - slope_k * 0.25, streak);
		vec3 water_c = mix(vec3(0.08, 0.22, 0.28), vec3(0.24, 0.48, 0.54), smoothstep(0.25, 0.75, streak));
		water_c = mix(water_c, vec3(0.84, 0.92, 0.95), clamp(foam + slope_k * 0.55, 0.0, 0.92));
		water_c = mix(water_c, vec3(0.52, 0.68, 0.78), fres * 0.35);

		float h0 = rf_noise(flow_uv * 4.2);
		float hx = rf_noise((flow_uv + vec2(0.15, 0.0)) * 4.2);
		float hz = rf_noise((flow_uv + vec2(0.0, 0.15)) * 4.2);
		vec3 n_ws = normalize(v_wn + vec3((h0 - hx) * 0.25, 0.0, (h0 - hz) * 0.25));

		ALBEDO = water_c;
		NORMAL = normalize((VIEW_MATRIX * vec4(n_ws, 0.0)).xyz);
		ROUGHNESS = mix(0.08, 0.44, foam);
		SPECULAR = 0.64;
		EMISSION = vec3(0.04, 0.08, 0.10) * foam;
	}
}
