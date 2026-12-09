// God's Hearth Hydrothermal Boiling Spring, Grand Prismatic Bacterial Shelf & Rimstone Gour Shader (`gh_prismatic_spring.gdshader`).
// Renders radial convective geothermal pools (`mode == 0`: Grand Prismatic boiling cobalt-sapphire throat -> electric cyan ->
// emerald -> saffron-gold -> blazing carotene-orange scalloped bacterial mat rim; `mode == 1`: steaming turquoise-jade
// travertine rimstone pool; `mode == 2`: roiling hot sulfur/acid mud-cauldron).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform int spring_mode = 0;
uniform sampler2D mat_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_mat_tex = false;
uniform vec3 core_col : source_color = vec3(0.015, 0.12, 0.48);
uniform vec3 mid_col : source_color = vec3(0.03, 0.68, 0.80);
uniform vec3 rim_col : source_color = vec3(0.96, 0.36, 0.05);
uniform float boil_speed = 1.0;

varying vec3 v_wp;
varying vec2 v_uv;

float gh_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float gh_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(gh_hash(i), gh_hash(i + vec2(1.0, 0.0)), u.x),
		mix(gh_hash(i + vec2(0.0, 1.0)), gh_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float gh_fbm(vec2 p) {
	float v = 0.0;
	float a = 0.52;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	for (int k = 0; k < 4; k++) {
		v += a * gh_vn(p);
		p = rot * p * 2.07 + vec2(3.1, 1.7);
		a *= 0.48;
	}
	return v;
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_uv = UV;
	if (spring_mode == 2) {
		// Roiling mud-cauldron bubble domes
		vec2 q = UV * 2.0 - 1.0;
		float r = length(q);
		float t = TIME * boil_speed;
		float b1 = exp(-dot(q - vec2(0.25 * sin(t * 1.1), 0.22 * cos(t * 0.9)), q - vec2(0.25 * sin(t * 1.1), 0.22 * cos(t * 0.9))) * 18.0) * fract(t * 0.65);
		float b2 = exp(-dot(q + vec2(0.28 * cos(t * 1.3), 0.24 * sin(t * 0.8)), q + vec2(0.28 * cos(t * 1.3), 0.24 * sin(t * 0.8))) * 22.0) * fract(t * 0.82 + 0.45);
		VERTEX.y += (b1 + b2) * 0.24 * (1.0 - smoothstep(0.68, 0.96, r));
	}
}

void fragment() {
	vec2 q = v_uv * 2.0 - 1.0;
	float r = length(q);
	if (r > 1.0) {
		discard;
	}
	float ang = atan(q.y, q.x);
	float t = TIME * boil_speed;
	float dend = gh_fbm(vec2(ang * 3.2, r * 5.5 - t * 0.04)) * 0.16 + gh_vn(v_wp.xz * 0.35) * 0.08;
	float rr = clamp(r + (dend - 0.11) * smoothstep(0.18, 0.85, r), 0.0, 1.0);

	vec3 col;
	float rough = 0.05;
	float spec = 0.68;
	float alpha = 1.0;

	if (spring_mode == 0) {
		// Grand Prismatic Spring: cobalt-sapphire throat -> electric cyan -> emerald -> saffron-gold -> carotene-tangerine -> iron-cinnabar apron
		vec3 c_sapph  = core_col;
		vec3 c_cyan   = mid_col;
		vec3 c_emer   = vec3(0.06, 0.72, 0.34);
		vec3 c_saff   = vec3(0.95, 0.74, 0.08);
		vec3 c_tanger = rim_col;
		vec3 c_cinn   = vec3(0.46, 0.12, 0.04);

		col = mix(c_sapph,  c_cyan,   smoothstep(0.14, 0.36, rr));
		col = mix(col,      c_emer,   smoothstep(0.38, 0.54, rr));
		col = mix(col,      c_saff,   smoothstep(0.55, 0.69, rr));
		col = mix(col,      c_tanger, smoothstep(0.70, 0.86, rr));
		col = mix(col,      c_cinn,   smoothstep(0.87, 0.98, rr));

		if (has_mat_tex && rr > 0.42) {
			vec3 mtx = texture(mat_albedo, v_wp.xz * 0.16).rgb;
			float mat_w = smoothstep(0.42, 0.74, rr);
			col = mix(col, col * (0.62 + 0.82 * mtx), mat_w * 0.65);
			rough = mix(0.04, 0.24, mat_w * 0.75);
		}
		// Convective boiling shimmer & rising micro-bubble rings in the deep sapphire throat
		float rip = sin(r * 34.0 - t * 3.6 + dend * 12.0) * 0.5 + 0.5;
		float boil = (1.0 - smoothstep(0.0, 0.48, rr)) * smoothstep(0.62, 0.96, rip);
		col += vec3(0.12, 0.28, 0.36) * boil * 0.45;
		alpha = 1.0 - smoothstep(0.91, 1.0, r);
	} else if (spring_mode == 1) {
		// Steaming opaline-turquoise travertine rimstone pool
		col = mix(core_col, mid_col, smoothstep(0.15, 0.68, rr));
		col = mix(col, vec3(0.82, 0.78, 0.68), smoothstep(0.74, 0.98, rr));
		rough = 0.045;
		alpha = 1.0 - smoothstep(0.93, 1.0, r);
	} else {
		// Acid mud-cauldron: warm sulfur-grey & iron-ochre bubbling clay
		float swirl = gh_fbm(v_wp.xz * 0.55 + vec2(t * 0.08, -t * 0.06));
		col = mix(vec3(0.24, 0.22, 0.20), vec3(0.48, 0.42, 0.32), swirl);
		col = mix(col, vec3(0.72, 0.58, 0.14), smoothstep(0.72, 0.96, rr) * 0.55);
		rough = 0.34;
		spec = 0.38;
		alpha = 1.0 - smoothstep(0.90, 1.0, r);
	}

	// Water surface normal ripple
	float w1 = gh_vn(v_wp.xz * 1.35 + vec2(t * 0.55, -t * 0.42)) - 0.5;
	float w2 = gh_vn(v_wp.xz * 3.10 - vec2(t * 0.72, t * 0.51)) - 0.5;
	vec3 wn = normalize(vec3((w1 + w2 * 0.5) * 0.11, 1.0, (w2 - w1 * 0.5) * 0.11));
	if (has_mat_tex && spring_mode == 0 && rr > 0.62) {
		vec3 mn = texture(mat_normal, v_wp.xz * 0.18).rgb * 2.0 - 1.0;
		wn = normalize(mix(wn, vec3(mn.x * 0.45, 1.0, mn.y * 0.45), smoothstep(0.62, 0.90, rr) * 0.65));
	}

	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = spec;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALPHA = alpha;
}
