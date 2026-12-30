shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Photorealistic turquoise mirror-pool & submerged grotto water with fine-scale dual-layer Voronoi
// refractive caustic filigree over crystalline turquoise tiled marble, mirroring the dome overhead!

uniform sampler2D bed_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 deep_col = vec3(0.012, 0.145, 0.195);
uniform vec3 bed_tint = vec3(0.26, 0.76, 0.82);
uniform vec3 caustic_col = vec3(0.42, 0.96, 0.98);
uniform float night_w = 0.0;
uniform float night_caustic = 0.85;    // underwater turquoise illumination at night
uniform float ripple_k = 0.016;
uniform float bed_tile = 1.6;
uniform float caustic_scale = 2.6;     // fine filigree cell scale (higher = finer)

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 hash2(vec2 p) {
	p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)));
	return fract(sin(p) * 43758.5453);
}

// Fine-scale cellular Voronoi ridge distance for delicate optical water caustics (zero cartoon ovals!)
float voronoi_ridge(vec2 x, float t) {
	vec2 n = floor(x);
	vec2 f = fract(x);
	float md1 = 8.0;
	float md2 = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 o = hash2(n + g);
			o = 0.5 + 0.42 * sin(t * 1.15 + 6.2831 * o);
			vec2 r = g + o - f;
			float d = dot(r, r);
			if (d < md1) {
				md2 = md1;
				md1 = d;
			} else if (d < md2) {
				md2 = d;
			}
		}
	}
	float edge = sqrt(md2) - sqrt(md1);
	return 1.0 - smoothstep(0.0, 0.16, edge);
}

float wave_h(vec2 p, float t) {
	float a = sin(p.x * 3.1 + t * 1.05) * cos(p.y * 2.8 - t * 0.85) * 0.55;
	float b = sin((p.x * 1.4 + p.y * 1.2) * 4.2 - t * 1.4) * 0.35;
	float c = cos((p.x * 1.9 - p.y * 2.5) * 3.4 + t * 1.65) * 0.25;
	// Delicate concentric fountain ripples radiating from central lotus fountain
	float r = length(wpos.xz);
	float ring = sin(r * 9.5 - t * 3.0) * exp(-r * 0.24) * 0.32;
	return a + b + c + ring;
}

void fragment() {
	vec2 p = wpos.xz;
	float t = TIME;
	float e = 0.035;
	float h0 = wave_h(p, t);
	float hx = (wave_h(p + vec2(e, 0.0), t) - h0) / e;
	float hz = (wave_h(p + vec2(0.0, e), t) - h0) / e;

	NORMAL_MAP = vec3(clamp(0.5 - vec2(hx, hz) * ripple_k, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 0.85;

	vec2 refr = p + vec2(hx, hz) * 0.045;
	vec3 bed = texture(bed_tex, refr / bed_tile).rgb * bed_tint;

	// Dual-layer fine refractive Voronoi caustic filigree (counter-drifting optical interference!)
	float c_a = voronoi_ridge(refr * caustic_scale + vec2(t * 0.12, -t * 0.09), t * 0.9);
	float c_b = voronoi_ridge(refr * (caustic_scale * 1.48) + vec2(-t * 0.08, t * 0.11) + vec2(17.3, 9.1), t * 1.15);
	float caust = clamp(c_a * 0.58 + c_b * 0.42 + c_a * c_b * 0.65, 0.0, 1.35);

	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 3.6);

	vec3 water_body = mix(deep_col, bed, 0.56);
	vec3 col = mix(water_body, deep_col * 0.32, fres * 0.82);
	col += caustic_col * caust * mix(0.24, 0.38, night_w) * (1.0 - fres * 0.65);

	ALBEDO = col;
	// Subtle underwater turquoise glow at night (clean reflective crystal mirror by day!)
	EMISSION = (bed * 0.22 + caustic_col * (0.14 + caust * 0.72)) * night_w * night_caustic * (1.0 - fres * 0.62);
	ROUGHNESS = 0.018;
	METALLIC = 0.04;
	SPECULAR = 0.88;
}
