shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

// Chemocline Cloud Deck (`The Still`), Abyssal Brine-Lake Shoreline (`420 m` Halocline), & Subglacial Blue-Ice Ceiling
// (`godot/shaders/deeps_chemocline.gdshader`).
// Uses C2-quintic noise (`mod(p, 4096.0)`) + soft depth-buffer intersection (`depth_tex`) and strictly `EMISSION = vec3(0.0)` at night!

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;

uniform int layer_mode = 0;
// 0 = Ring Sea `The Still` pink-milky purple-sulphur bacterial chemocline / Cthonos limnic gas horizon
// 1 = Silkhead Soda Sea `420 m` specular hypersaline underwater brine-lake shoreline (`1.28 g/cm^3`)
// 2 = Outlands `+6,116 m` sculpted translucent sapphire subglacial glacier ceiling (`35 m` thick)

uniform vec3 primary_col : source_color = vec3(0.74, 0.54, 0.60);
uniform vec3 secondary_col : source_color = vec3(0.42, 0.28, 0.36);
uniform float wave_amp = 1.65;
uniform float wave_freq = 0.024;
uniform float wave_speed = 0.22;
uniform float opacity_max = 0.86;
uniform float soft_depth_m = 7.5;
uniform float day_sky_k = 1.0;

varying vec3 v_wp;

float ch_hash(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	return fract(sin(dot(pm, vec2(127.1, 311.7))) * 43758.5453123);
}

float ch_qnoise(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec2 i = floor(pm);
	vec2 f = fract(pm);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(ch_hash(i), ch_hash(i + vec2(1.0, 0.0)), u.x),
		mix(ch_hash(i + vec2(0.0, 1.0)), ch_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float ch_fbm(vec2 p) {
	float s = 0.0;
	float a = 0.54;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	vec2 q = p;
	for (int i = 0; i < 4; i++) {
		s += a * ch_qnoise(q);
		q = rot * q * 2.04 + vec2(13.1, 29.3);
		a *= 0.5;
	}
	return s;
}

float eval_height(vec2 xz, float t) {
	if (layer_mode == 1) {
		// Slow heavy density-jump ripples on `1.28 g/cm^3` hypersaline brine pool
		float n1 = ch_fbm(xz * wave_freq + vec2(t * wave_speed, -t * wave_speed * 0.7));
		float n2 = ch_fbm(xz * (wave_freq * 2.3) - vec2(t * wave_speed * 0.6, t * wave_speed * 0.8));
		return ((n1 - 0.5) * 0.7 + (n2 - 0.5) * 0.3) * wave_amp;
	} else if (layer_mode == 2) {
		// Inverted subglacial ice-keel pressure ridges & ablation scallops
		float ridge = pow(abs(ch_fbm(xz * 0.011) * 2.0 - 1.0), 1.35) * -wave_amp * 3.4;
		float scallop = (ch_fbm(xz * 0.065) - 0.5) * wave_amp * 0.85;
		return ridge + scallop;
	}
	// Mode 0: Billowing internal chemocline cloud deck (`The Still`)
	float b1 = ch_fbm(xz * wave_freq + vec2(t * wave_speed, t * wave_speed * 0.45));
	float b2 = ch_fbm(xz * (wave_freq * 2.15) - vec2(t * wave_speed * 0.55, -t * wave_speed * 0.35));
	return ((b1 - 0.5) * 1.25 + (b2 - 0.5) * 0.65) * wave_amp;
}

void vertex() {
	vec3 wp0 = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float dy = eval_height(wp0.xz, TIME);
	VERTEX.y += dy;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float eps = (layer_mode == 2) ? 0.85 : 0.45;
	float h_c = eval_height(v_wp.xz, TIME);
	float h_x = eval_height(v_wp.xz + vec2(eps, 0.0), TIME);
	float h_z = eval_height(v_wp.xz + vec2(0.0, eps), TIME);
	vec3 wn = normalize(vec3(-(h_x - h_c) / eps, 1.0, -(h_z - h_c) / eps));
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	NORMAL = FRONT_FACING ? vn : -vn;

	// Soft intersection against submerged cliffs, nacre ledges, megadam towers & ice walls
	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 up_v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	float scene_z = -up_v.z / max(1e-5, up_v.w);
	float frag_z = -VERTEX.z;
	float dz = max(0.0, scene_z - frag_z);
	if (raw_d <= 1e-6) {
		dz = soft_depth_m * 4.0;
	}
	float soft_k = clamp(dz / max(0.25, soft_depth_m), 0.0, 1.0);

	float tex_f = ch_fbm(v_wp.xz * 0.055 + vec2(TIME * 0.04, -TIME * 0.03));

	if (layer_mode == 1) {
		// Underwater Brine-Lake Shoreline: white salt/trona foam collar where `dz < 2.4 m` against canyon walls!
		float shore_ring = (1.0 - smoothstep(0.15, 2.6, dz)) * smoothstep(0.02, 0.22, dz);
		float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		float fres = 0.14 + 0.84 * pow(1.0 - ndv, 4.0);
		vec3 brine_c = mix(secondary_col, primary_col, clamp(fres * 0.75 + tex_f * 0.35, 0.0, 1.0));
		brine_c = mix(brine_c, vec3(0.90, 0.92, 0.88), shore_ring * 0.82);
		ALBEDO = brine_c;
		ROUGHNESS = mix(0.07, 0.82, shore_ring);
		METALLIC = 0.12 * (1.0 - shore_ring);
		SPECULAR = 0.88;
		ALPHA = clamp(mix(opacity_max, 0.96, max(fres * 0.5, shore_ring)) * smoothstep(0.0, 0.18, dz), 0.0, 0.98);
		EMISSION = vec3(0.0);
	} else if (layer_mode == 2) {
		// Translucent 35 m Subglacial Blue-Ice Cathedral Roof: thin fractures transmit filtered daytime sapphire sky (`0.0` at night!)
		float thick_k = clamp((-h_c) / max(1.0, wave_amp * 2.8), 0.0, 1.0);
		float crack = pow(1.0 - abs(ch_qnoise(v_wp.xz * 0.042) * 2.0 - 1.0), 5.0);
		vec3 ice_alb = mix(primary_col, secondary_col, thick_k);
		ice_alb = mix(ice_alb, vec3(0.72, 0.90, 0.98), crack * 0.45);
		ALBEDO = ice_alb;
		ROUGHNESS = 0.24 + 0.32 * thick_k;
		METALLIC = 0.02;
		SPECULAR = 0.65;
		ALPHA = 0.96 * smoothstep(0.0, 0.45, dz);
		// Solar transmission strictly proportional to `day_sky_k` (zero night self-glow!)
		EMISSION = vec3(0.04, 0.20, 0.32) * ((1.0 - 0.68 * thick_k) + crack * 0.55) * clamp(day_sky_k, 0.0, 1.0);
	} else {
		// Billowing Pink-Milky Purple-Sulphur Bacterial Cloud (`The Still`)
		float floc = smoothstep(0.28, 0.78, tex_f);
		vec3 veil_c = mix(secondary_col, primary_col, floc);
		ALBEDO = veil_c;
		ROUGHNESS = 0.92;
		METALLIC = 0.0;
		SPECULAR = 0.08;
		ALPHA = clamp(opacity_max * soft_k * (0.68 + 0.32 * floc), 0.0, 0.95);
		EMISSION = vec3(0.0);
	}
}
