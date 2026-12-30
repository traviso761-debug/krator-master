shader_type spatial;
render_mode blend_premul_alpha, depth_draw_never, cull_disabled, unshaded, shadows_disabled, fog_disabled;
// A COOKING FIRE, on a card that turns to whoever looks (about the upright only). The flames are cut out of one field that is pulled upwards; the higher, the more it
// is torn. It is palest where it is thickest, near its foot. UV: x across, y up from the foot, both 0..1.
uniform float hot = 2.6;
uniform float wild = 1.0;
uniform float veil = 0.62;
varying float own;

float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453); }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	own = h1(floor(o.x * 11.0) + floor(o.z * 17.0) + floor(o.y * 5.0));
	vec3 to = CAMERA_POSITION_WORLD - o;
	vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	float s = length(MODEL_MATRIX[1].xyz);
	vec3 w = o + (r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * s;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	float y = UV.y, t = mod(TIME, 1024.0) + own * 61.0;
	float x = (UV.x - 0.5) * 2.0 + 0.26 * y * gn(vec2(t * 0.6, own * 9.0));
	vec2 p = vec2(x * 2.0 + own * 13.0, y * 1.45 - t * 1.5);
	vec2 bend = vec2(gn(p * 1.2 + vec2(0.0, -t * 0.5)), gn(p * 1.2 + 17.0)) * (0.20 + 0.90 * y) * wild;
	float a = gn(p * vec2(1.1, 0.60) + bend * 0.7);
	float b = gn(p * vec2(2.6, 1.25) + bend * 1.2 + vec2(3.0, -t * 0.9));
	float n = a * 0.85 + b * 0.42;
	float f = (1.0 - x * x * (1.0 + 1.9 * y)) * (1.08 - y * 1.16) + n * (0.32 + 1.35 * y) - 0.26;
	f = clamp(f, 0.0, 1.0);
	float edge = smoothstep(0.0, 0.14, f);
	float core = smoothstep(0.08, 0.72, f);
	vec3 c = mix(vec3(1.0, 0.145, 0.014), vec3(1.0, 0.46, 0.085), core);
	c = mix(c, vec3(1.0, 0.76, 0.36), smoothstep(0.50, 1.0, f) * (1.0 - 0.7 * y));
	float m = edge * smoothstep(0.0, 0.05, y) * smoothstep(1.0, 0.82, y) * smoothstep(1.0, 0.86, abs(UV.x - 0.5) * 2.0);
	ALBEDO = c * hot * (0.45 + 0.85 * core) * m;
	ALPHA = m * veil;      // (light alone is lost before a bright sky: it hides part of what is behind it)
}
