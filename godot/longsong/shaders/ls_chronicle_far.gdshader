shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// THE VALLEY'S OWN RIDGES, as they stand over the parapet north of the Council: three rows of them, one behind the other, each as much of the air's colour as there is air before it.
// (Their outline is the valley's real one: `_ridges` asks the land for it.) `air`: the sky's own haze, by the hour; `sun`: how much of the day there is, and from which side.
uniform vec3 air = vec3(0.60, 0.68, 0.78);
uniform float up = 1.0;
uniform float band = 0.5;                 // 0 near, 1 far
uniform float snowline = 700.0;           // metres over the house, at the distance the row stands for
uniform vec3 sun = vec3(0.5, 0.5, -0.5);
uniform vec3 mid = vec3(0.0, 62.0, 118.0);
varying vec3 wp;

float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}
float ridged(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	for (int j = 0; j < 5; j++) {
		s += a * (1.0 - abs(2.0 * vn(p) - 1.0));
		p = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)) * p * 2.1 + 7.0;
		a *= 0.5;
	}
	return s;
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 q = wp.xz - mid.xz;
	float az = atan(q.x, -q.y);
	// UV.y runs from the crest (0) down, in parts of the row's own height; UV.x is how high the crest stands there
	float el = (wp.y - mid.y) / length(q);
	vec2 p = vec2(az * 14.0, el * 26.0 + band * 31.0);
	float r = ridged(p + 0.4 * vn(p * 0.7));
	float r2 = ridged(p + vec2(0.05, 0.03) + 0.4 * vn(p * 0.7 + vec2(0.035, 0.021)));
	float side = clamp(0.5 + (r2 - r) * 7.0 * sign(sun.x), 0.0, 1.0);
	float white = smoothstep(0.42, 0.60, r + el * 1.6 - (1.0 - band) * 0.18);
	vec3 rock = mix(vec3(0.055, 0.060, 0.070), vec3(0.120, 0.112, 0.105), vn(p * 2.0));
	vec3 col = mix(rock, vec3(0.62, 0.67, 0.75), white) * mix(0.42, 1.15, side);
	float veil = mix(0.38, 0.80, band) + 0.16 * (1.0 - smoothstep(0.0, 0.10, el));
	col = mix(col * mix(0.010, 1.0, up), air * mix(0.75, 1.0, band), clamp(veil, 0.0, 0.96));
	ALBEDO = col;
}
