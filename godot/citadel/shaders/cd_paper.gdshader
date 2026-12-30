shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// MULBERRY PAPER WITH THE SHADOW OF LEAVES ON IT: bamboo stands between the paper and the garden wall and moves a little. UV in metres. `day`: the light behind it
// (cd_mats.gd sets it by the hour).
uniform vec3 day = vec3(1.0);
uniform vec3 paper = vec3(0.86, 0.84, 0.74);
uniform vec3 leaf_light = vec3(0.30, 0.46, 0.20);
uniform float energy = 0.55;
uniform float sway = 1.0;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
// one storey of leaves: blades a hand long hanging from their twigs, soft: they stand a little way behind the paper
float blades(vec2 p, float cell, float soft, float seed) {
	float s = 0.0;
	vec2 c = floor(p / cell);
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 g = c + vec2(float(i), float(j));
			float r = h1(g + seed), r2 = h1(g.yx + seed * 1.7 + 3.1), r3 = h1(g + seed * 2.3 + 7.7);
			if (r3 < 0.30) { continue; }
			vec2 at = (g + vec2(0.2 + 0.6 * r, 0.2 + 0.6 * r2)) * cell;
			float a = 1.15 + (r - 0.5) * 2.3 + 0.09 * sway * sin(TIME * (0.7 + 0.6 * r2) + r * 6.28 + at.x * 0.8);
			at += vec2(0.035, 0.012) * sway * sin(TIME * 0.6 + at.x * 1.1 + seed);
			vec2 d = vec2(cos(a), sin(a)), q = p - at;
			float l = dot(q, d) / (cell * 0.70), w = dot(q, vec2(-d.y, d.x)) / (cell * 0.115);
			float e = abs(w) - (1.0 - l * l) * (1.0 - 0.35 * l);
			s = max(s, (1.0 - smoothstep(-soft, soft, e)) * step(abs(l), 1.0));
		}
	}
	return s;
}
void fragment() {
	vec2 p = UV;
	float where = smoothstep(0.32, 0.62, vn(p * vec2(0.55, 0.42) + 3.0));      // it grows in clumps: between them the paper is only bright
	float near = blades(p, 0.62, 0.34, 1.0) * where;
	float mid_ = blades(p + vec2(0.21, 0.11), 0.50, 0.80, 5.0) * where;
	float far = blades(p * 0.8 + vec2(0.5, 0.33), 0.60, 1.5, 9.0) * (0.35 + 0.65 * where);
	// the canes
	float x = p.x + 0.02 * sway * sin(TIME * 0.5 + p.y);
	float c = floor(x / 1.15);
	float cane = 1.0 - smoothstep(0.020, 0.044, abs(x - (c + 0.2 + 0.6 * h1(vec2(c, 2.0))) * 1.15 - 0.03 * sin(p.y * 0.8 + c)));
	float node = smoothstep(0.02, 0.0, abs(fract(p.y / 0.38 + h1(vec2(c, 4.0))) - 0.5) - 0.48);
	cane *= 1.0 - 0.35 * node;
	float dark = 1.0 - (1.0 - 0.86 * near) * (1.0 - 0.56 * mid_) * (1.0 - 0.34 * far) * (1.0 - 0.78 * cane);
	float fib = 0.90 + 0.12 * vn(p * vec2(60.0, 9.0)) + 0.08 * vn(p * vec2(8.0, 70.0) + 4.0);
	EMISSION = mix(paper, leaf_light, dark * 0.75) * (1.0 - 0.80 * dark) * day * energy * fib;
	ALBEDO = paper * 0.80 * fib;
	ROUGHNESS = 0.95;
}
