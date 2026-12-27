shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A LIT WINDOW OF FROSTED GLASS WITH SOMEONE BEHIND IT: the clerks, the neighbours, the ones still in. Each panel has its own
// number (the whole part of UV.x), and by it its own lamp, its own person and their own pace; some are dark.
uniform vec2 size = vec2(2.4, 3.0);
uniform vec3 glow = vec3(1.0, 0.78, 0.50);
uniform vec3 glow2 = vec3(0.70, 1.0, 0.78);
uniform float energy = 1.2;
uniform float lit_share = 0.8;
uniform float mixk = 0.35;
uniform vec2 grid = vec2(3.0, 4.0);
uniform vec3 bar = vec3(0.06, 0.045, 0.03);

float h1(float n) { return fract(sin(n * 91.3458 + 1.7) * 47453.5453); }
float cap(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a, d = b - a; float t = clamp(dot(q, d) / dot(d, d), 0.0, 1.0); return length(q - d * t) - r; }

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(fract(UV.x), 1.0 - UV.y);
	vec2 p = vec2((u.x - 0.5) * size.x, u.y * size.y);
	float a = h1(id), b = h1(id + 13.0), c = h1(id + 29.0);
	float on = step(a, lit_share);
	float lx = (b - 0.5) * size.x * 0.7;
	float pool = 1.0 / (1.0 + dot(p - vec2(lx, size.y * (0.5 + 0.3 * c)), p - vec2(lx, size.y * (0.5 + 0.3 * c))) * 0.55);
	float walk = sin(TIME * (0.10 + 0.16 * b) + a * 6.28);
	float x = walk * size.x * 0.6 * step(0.4, c) + (b - 0.5) * size.x * 0.5 * (1.0 - step(0.4, c));
	float bob = abs(sin(TIME * 2.4 * (0.6 + b) + a * 5.0)) * 0.02 * step(0.4, c);
	float seat = 0.42 * (1.0 - step(0.4, c));
	vec2 q = p - vec2(x, bob - seat);
	float d = min(length(q - vec2(0.0, 1.60)) - 0.105, min(cap(q, vec2(0.0, 0.95), vec2(0.0, 1.32), 0.17), cap(q, vec2(0.0, 0.0), vec2(0.0, 0.9), 0.15)));
	d = min(d, cap(q, vec2(0.0, 1.70), vec2(0.0, 1.78), 0.07));
	float near = 0.035 + 0.10 * h1(id + 41.0);
	float sh = mix(1.0, smoothstep(-near, near * 1.6, d), step(h1(id + 3.0), 0.55));
	vec2 g = abs(fract(u * grid) - 0.5);
	vec2 w = fwidth(u * grid) + 1e-4;
	vec2 bw = vec2(0.045 * grid.x / size.x, 0.045 * grid.y / size.y);
	float bars = max(smoothstep(0.5 - bw.x - w.x, 0.5 - bw.x, g.x), smoothstep(0.5 - bw.y - w.y, 0.5 - bw.y, g.y));
	vec3 col = mix(glow, glow2, step(1.0 - mixk, h1(id + 57.0)));
	ALBEDO = mix(vec3(0.16, 0.17, 0.165), bar, bars);
	EMISSION = col * energy * (0.35 + 0.9 * pool) * mix(0.18, 1.0, sh) * (1.0 - bars) * mix(0.02, 1.0, on);
	ROUGHNESS = mix(0.35, 0.5, bars);
	METALLIC = bars * 0.7;
}
