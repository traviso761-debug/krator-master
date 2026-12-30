shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
// THE STRIPE OF HANDS (Lobby white core): from across the rotunda a maroon band round the Ancient white core;
// up close, thousands of overlapping ochre-maroon palm prints left by everyone who came up during the refuge and since.

uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float band_y0 = 1.05;
uniform float band_y1 = 2.05;

varying vec3 lp;

float h21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Single stylized handprint silhouette (palm ellipse + 5 splayed finger ovals — zero text/symbols!)
float handprint(vec2 p, float tilt) {
	float c = cos(tilt);
	float s = sin(tilt);
	vec2 q = vec2(c * p.x - s * p.y, s * p.x + c * p.y);
	// Palm
	float palm = 1.0 - smoothstep(0.042, 0.058, length(vec2(q.x * 1.15, (q.y + 0.025) * 1.05)));
	// 4 fingers
	float fig = 0.0;
	for (int i = 0; i < 4; i++) {
		float fi = float(i) - 1.5;
		vec2 fp = q - vec2(fi * 0.022, 0.048 + (1.0 - abs(fi) * 0.25) * 0.015);
		fig = max(fig, 1.0 - smoothstep(0.008, 0.013, length(vec2(fp.x * 1.7, fp.y * 0.45))));
	}
	// Thumb
	vec2 tp = q - vec2(-0.046, 0.002);
	float thumb = 1.0 - smoothstep(0.009, 0.014, length(vec2((tp.x + tp.y * 0.5) * 1.3, (tp.y - tp.x * 0.5) * 0.55)));
	return clamp(max(palm, max(fig, thumb)), 0.0, 1.0);
}

void vertex() {
	lp = VERTEX;
}

void fragment() {
	float ang = atan(lp.z, lp.x);
	vec2 uv = vec2(ang * 3.0, lp.y / 2.8);
	vec3 base = texture(alb, uv).rgb * vec3(0.88, 0.86, 0.82);

	float in_band = smoothstep(band_y0 - 0.14, band_y0 + 0.08, lp.y) * (1.0 - smoothstep(band_y1 - 0.08, band_y1 + 0.14, lp.y));
	float print_k = 0.0;
	vec3 pigment = vec3(0.36, 0.08, 0.06);
	if (in_band > 0.01) {
		vec2 sc = vec2(ang * 9.7, lp.y);
		for (int layer = 0; layer < 2; layer++) {
			vec2 g = (sc + vec2(float(layer) * 0.09, float(layer) * 0.07)) / 0.18;
			vec2 cid = floor(g);
			vec2 f = (fract(g) - 0.5) * 0.18;
			vec2 off = (vec2(h21(cid + float(layer) * 13.0), h21(cid + 41.0 + float(layer) * 7.0)) - 0.5) * 0.06;
			float tilt = (h21(cid + 73.0) - 0.5) * 0.65;
			float hp = handprint(f - off, tilt);
			float age = 0.45 + 0.55 * h21(cid + 99.0 + float(layer) * 5.0);
			print_k = max(print_k, hp * age);
		}
		print_k *= in_band;
		// Subtle warm ochre-maroon pigment variation across 800 years of hands
		float tone = h21(floor(sc * 4.0));
		pigment = mix(vec3(0.28, 0.06, 0.05), vec3(0.46, 0.13, 0.08), tone);
	}

	ALBEDO = mix(base, pigment, print_k * 0.88);
	ROUGHNESS = mix(0.62, 0.86, print_k);
	METALLIC = 0.06 * (1.0 - print_k);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.25;
}
