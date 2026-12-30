shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_back, shadows_disabled, fog_disabled, ambient_light_disabled;
// WHAT IS LEFT ON A WALL: it takes light away from what is behind it and adds none (so the wall's own light and shadow stay). UV in metres, v downwards.
// kind 2: people have put their foreheads, their breath and their hands here, round (0, 0), for a very long time.
// kind 3: strokes of a pencil, one over the other along (x, 0), tens of thousands of them, `wide` their scatter: from across the room a dusk, close to it every one by itself.
// kind 0: something has run down from (0, 0), drop by drop, for a very long time.   kind 1: two sleeves have hung here every night, black to the elbow, at x -reach and reach.
uniform int kind = 0;
uniform vec3 tint = vec3(0.40, 0.17, 0.12);      // what is left of the light where it is thickest
uniform float wide = 0.16;
uniform float tall = 1.3;
uniform float reach = 0.24;
varying float own;

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void vertex() { own = float(INSTANCE_ID % 512) * 7.31; }
void fragment() {
	vec2 q = UV;
	float a = 0.0;
	if (kind == 0) {
		float t = clamp(q.y / tall, 0.0, 1.0);
		float w = wide * (0.10 + 0.90 * pow(t, 0.55));
		float x = (q.x - 0.03 * gn(vec2(q.y * 2.3, own))) / w;
		float thread = 0.55 + 1.1 * gn(vec2(q.x * 46.0 + own, q.y * 1.1)) + 0.5 * gn(vec2(q.x * 120.0, q.y * 2.3 + own));
		float body = exp(-x * x * 1.6);
		a = body * mix(1.0, clamp(thread, 0.0, 1.0), smoothstep(0.03, 0.35, t)) * smoothstep(-0.01, 0.02, q.y) * mix(1.0, 0.55, t) * smoothstep(1.0, 0.86, t);
		a = max(a, exp(-pow(q.x / (0.012 + 0.012 * t), 2.0)) * smoothstep(-0.004, 0.01, q.y) * smoothstep(1.0, 0.94, t));
	} else if (kind == 3) {
		float mid = 0.012 * sin(q.x * 0.9 + 1.0) + 0.010 * gn(vec2(q.x * 0.7, 3.0));
		float px = max(length(dFdx(q)), length(dFdy(q)));
		float left = 1.0;
		float mean = 1.0;
		for (int i = 0; i < 7; i++) {
			vec2 cell = vec2(0.088, 0.0125) * (0.86 + 0.07 * float(i));
			vec2 p = q / cell + vec2(float(i) * 3.37, float(i) * 5.71);
			vec2 id = floor(p);
			vec2 r = h2(id + float(i) * 17.0), r2 = h2(id + float(i) * 17.0 + 71.0);
			float y0 = (id.y + 0.5 - float(i) * 5.71) * cell.y - mid;
			float many = 0.92 * exp(-0.5 * y0 * y0 / (wide * wide)) + 0.035 * exp(-0.5 * pow((y0 - 0.38) / 0.17, 2.0));
			vec2 e = (p - id - 0.5) * cell - r * cell * vec2(0.16, 0.22);
			e.y -= e.x * 0.085 * r2.x;
			float half_ = cell.x * (0.24 + 0.08 * r2.y);
			float thick = 0.0016 + 0.0007 * abs(r.x);
			float on = step(0.5 + 0.5 * r2.x, many) * (0.62 + 0.35 * abs(r.y));
			left *= 1.0 - on * clamp((thick - abs(e.y)) / px + 0.5, 0.0, min(1.0, 2.0 * thick / px)) * clamp((half_ - abs(e.x)) / px + 0.5, 0.0, 1.0);
			mean *= 1.0 - many * 0.79 * 4.0 * half_ * thick / (cell.x * cell.y);
		}
		float smudge = 0.30 * exp(-0.5 * pow((q.y - mid) / (wide * 1.25), 2.0)) * (0.8 + 0.7 * gn(q * vec2(3.0, 9.0)));      // (sleeves have gone along it)
		a = 1.0 - mix(left, mean, smoothstep(0.0022, 0.0060, px)) * (1.0 - smudge);
		a *= smoothstep(0.0, 0.25, q.x + reach) * smoothstep(0.0, 0.25, reach - q.x);
	} else if (kind == 2) {
		float r = length(q * vec2(1.0, q.y < 0.0 ? 0.82 : 0.92)) / wide;
		float g = 0.80 + 0.60 * gn(q * 8.0 + 3.0) + 0.45 * gn(q * 27.0 + 9.0) + 0.25 * gn(q * vec2(70.0, 22.0));
		a = exp(-r * r) * clamp(g, 0.25, 1.15);
		a = max(a, 0.5 * exp(-pow(q.x / (wide * 0.7), 2.0)) * smoothstep(0.0, 0.2, q.y) * (1.0 - smoothstep(0.3, tall, q.y)) * clamp(0.5 + 1.3 * gn(vec2(q.x * 41.0, q.y * 1.7)), 0.0, 1.0));
	} else {
		// (the whole robe has left its print; at the cuffs it is black, and has run)
		float soft_ = 0.75 + 0.55 * gn(q * 13.0 + own) + 0.35 * gn(q * vec2(47.0, 8.0) + own);
		float side = 0.165 + 0.130 * smoothstep(-0.62, 0.45, q.y);
		a = 0.46 * (1.0 - smoothstep(side - 0.05, side + 0.05, abs(q.x))) * smoothstep(-0.74, -0.60, q.y) * (1.0 - smoothstep(0.62, 0.84, q.y));
		for (int i = 0; i < 2; i++) {
			float s = i == 0 ? -1.0 : 1.0;
			vec2 e = q;
			e.x += 0.022 * gn(vec2(q.y * 5.0, own + s * 9.0));
			vec2 from = vec2(s * 0.13, -0.60), way = vec2(s * reach, 0.0) - from;
			float t = clamp(dot(e - from, way) / dot(way, way), 0.0, 1.0);
			float d = length(e - from - way * t);
			float sleeve = (1.0 - smoothstep(0.060 + 0.040 * t, 0.150 + 0.050 * t, d)) * (0.40 + 0.75 * t * t);
			float below = e.y / 0.80;
			float thread = 0.62 + 1.5 * gn(vec2(e.x * 44.0 + own, e.y * 1.3)) + 0.5 * gn(vec2(e.x * 118.0, e.y * 2.4 + own));
			float run = exp(-pow((e.x - s * reach) / 0.095, 2.0)) * smoothstep(-0.04, 0.02, e.y) * (1.0 - smoothstep(0.45, 1.0, below)) * clamp(thread, 0.0, 1.0) * mix(1.0, 0.45, clamp(below, 0.0, 1.0));
			a = max(a, max(sleeve, run));
		}
		a *= clamp(soft_, 0.35, 1.15) * 0.92;
	}
	ALBEDO = mix(vec3(1.0), tint, clamp(a, 0.0, 1.0));
}
