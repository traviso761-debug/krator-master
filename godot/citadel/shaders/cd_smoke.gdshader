shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert_wrap;
// INCENSE: a thread of smoke that climbs, wavers and comes apart, on a card that turns to whoever looks (about the upright only). UV.y: 0 at its foot.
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
	own = h1(floor(o.x * 3.0) + floor(o.z * 5.0));
	vec3 to = CAMERA_POSITION_WORLD - o;
	vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	float s = length(MODEL_MATRIX[1].xyz);
	vec3 w = o + (r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0)) * s;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
}
void fragment() {
	float y = UV.y, t = TIME * 0.16 + own * 40.0;
	float mid = 0.5 + 0.30 * y * gn(vec2(y * 1.8 - t * 1.6, own * 17.0)) + 0.16 * y * gn(vec2(y * 5.0 - t * 3.0, own * 5.0 + 9.0));
	float w = mix(0.022, 0.20, y * y) ;
	float x = (UV.x - mid) / w;
	float body = exp(-x * x) * (0.55 + 0.75 * smoothstep(-0.4, 0.5, gn(vec2(UV.x * 5.0 + own * 9.0, y * 4.0 - t * 4.0))));
	float two = exp(-pow((UV.x - mid - 0.10 * y * sin(y * 9.0 - t * 9.0)) / (w * 0.45), 2.0));
	ALBEDO = vec3(0.86, 0.88, 0.92);
	ALPHA = clamp((body * 0.24 + two * 0.22) * smoothstep(0.0, 0.05, y) * pow(1.0 - y, 1.3), 0.0, 0.6);
}
