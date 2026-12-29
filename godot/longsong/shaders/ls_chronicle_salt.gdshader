shader_type spatial;
render_mode cull_back;
// SALT, IN PLATES (the Treasury of the Chronicle). A lamp stands behind them, and is let through: near the lamp the colour of apricots, further off of blood oranges. The
// bands are iron, laid down a year at a time. In one of the plates there is a stone. `lamp`, `stone`: where they are in the world.
uniform vec3 lamp = vec3(29.10, 49.72, 137.87);
uniform vec3 stone = vec3(28.78, 49.80, 138.13);
uniform float power = 1.5;
uniform float reach = 2.1;
varying vec3 wp;
varying vec3 wn;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 q = wp + 0.05 * vec3(n3(wp * 6.0), n3(wp * 6.0 + 7.0), n3(wp * 6.0 + 13.0));
	float band = n3(vec3(q.x * 3.0, q.y * 13.0, q.z * 3.0)) * 0.65 + n3(vec3(q.x * 7.0, q.y * 37.0, q.z * 7.0)) * 0.35;
	float iron = smoothstep(0.50, 0.78, band);
	float crumb = n3(wp * 46.0);
	float cloud = n3(wp * 17.0);
	ALBEDO = mix(vec3(0.74, 0.60, 0.52), vec3(0.50, 0.22, 0.14), iron) * mix(0.80, 1.06, crumb);
	float d = distance(wp, lamp);
	float t = exp(-d * reach);
	vec3 through = mix(vec3(1.0, 0.20, 0.055), vec3(1.0, 0.60, 0.30), smoothstep(0.03, 0.42, t)) * power * t;
	through *= mix(1.0, 0.38, iron) * mix(0.72, 1.22, cloud) * mix(0.92, 1.08, crumb);
	vec3 s = (wp - stone) * vec3(1.0, 1.25, 0.92);
	float hard = smoothstep(0.050, 0.068, length(s) + (n3(wp * 34.0) - 0.5) * 0.034);
	EMISSION = through * mix(0.05, 1.0, hard);
	ROUGHNESS = mix(0.24, 0.50, cloud);
	SPECULAR = 0.5;
	vec3 g = vec3(n3(wp * 24.0 + 3.0), n3(wp * 24.0 + 11.0), n3(wp * 24.0 + 29.0)) - 0.5;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(wn + g * 0.22), 0.0)).xyz);
}
