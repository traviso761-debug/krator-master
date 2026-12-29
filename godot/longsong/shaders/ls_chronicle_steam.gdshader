shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
// WARM AIR THAT COMES OUT AT THE LITTLE DORMERS OF THE ASSEMBLY'S ROOF: a thousand people have breathed under it. A veil, laid with k.panel, foot at the opening: it rises, leans with
// the wind, frays, and is gone before it reaches the ribs' end. `up`: the day; `cold`: how much there is of it (the host's hour says so).
uniform float up = 1.0;
uniform float cold = 0.6;
uniform vec3 by_day = vec3(0.72, 0.78, 0.86);
uniform vec3 by_night = vec3(0.030, 0.030, 0.038);
varying flat float own;

float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	own = fract(floor(UV.x) * 0.37 + 0.11) * 40.0;
}

void fragment() {
	vec2 p = vec2(fract(UV.x), 1.0 - UV.y);
	float t = TIME * 0.16 + own;
	float lean = 0.22 * p.y * p.y + 0.07 * sin(p.y * 5.0 - t * 5.0) * p.y;
	float x = (p.x - 0.26 - lean) / mix(0.09, 0.30, pow(p.y, 0.8));
	float body = exp(-x * x * 1.4) * smoothstep(0.0, 0.10, p.y) * pow(1.0 - p.y, 1.3);
	float n = vn(vec2(x * 1.1 + own, p.y * 3.2 - t * 2.6)) * 0.6 + vn(vec2(x * 2.6 - own, p.y * 7.5 - t * 4.4)) * 0.4;
	float a = body * smoothstep(0.28, 0.80, n) * smoothstep(0.0, 0.06, p.x) * smoothstep(1.0, 0.92, p.x);
	ALBEDO = mix(by_night, by_day, up);
	ALPHA = clamp(a * cold, 0.0, 0.85);
}
