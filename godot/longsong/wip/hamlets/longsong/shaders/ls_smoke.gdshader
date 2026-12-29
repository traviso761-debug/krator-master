shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert;
// THE SMOKE OF ONE HEARTH: a ribbon that always shows its breadth to whoever looks, wider and thinner the higher it is; it goes with the wind, and the wind is the same for every
// chimney in the valley. UV: x across it, y from the chimney (0) up (1). `much`: how thick it is.
uniform float much = 0.42;
uniform float wide = 0.17;             // how broad it leaves the chimney (half), metres
uniform float grows = 1.25;            // ... and by how much more at its end
uniform vec2 wind = vec2(2.6, 0.9);    // how far its head is carried
uniform vec3 tone = vec3(0.60, 0.61, 0.64);
varying float own;
varying float high;

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	vec3 foot = MODEL_MATRIX[3].xyz;
	own = fract(foot.x * 0.137 + foot.z * 0.071) * 40.0;
	float t = UV.y;
	high = t;
	float l = length(MODEL_MATRIX[1].xyz);
	vec3 w = foot + vec3(0.0, VERTEX.y * l, 0.0);
	w.xz += wind * pow(t, 1.5) * l + vec2(sin(TIME * 0.9 + own + t * 5.0), cos(TIME * 0.7 + own * 1.7 + t * 4.0)) * 0.30 * t * l;
	vec3 to = CAMERA_POSITION_WORLD - w;
	vec3 side = normalize(vec3(to.z, 0.0, -to.x) + vec3(1e-4, 0.0, 0.0));
	w += side * (UV.x * 2.0 - 1.0) * (wide + grows * pow(t, 0.8)) * l;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(0.0, 1.0, 0.0) + 0.6 * normalize(to)), 0.0)).xyz);
}

void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float r = 0.4 + 1.9 * high;
	vec2 p = vec2(x * (0.9 + 1.6 * high) + own, high * 7.0 / r - TIME * 0.62 + own);
	float n = vn(p * 1.3) * 0.6 + vn(p * 3.1 + 7.0) * 0.4;
	float a = smoothstep(1.0, 0.15, abs(x) + 0.35 * (n - 0.5));
	a *= smoothstep(0.22, 0.75, n + 0.30 * (1.0 - high));
	a *= smoothstep(0.0, 0.05, high) * pow(1.0 - high, 1.35);
	ALBEDO = tone;
	ALPHA = clamp(a * much, 0.0, 1.0);
	ROUGHNESS = 1.0;
}
