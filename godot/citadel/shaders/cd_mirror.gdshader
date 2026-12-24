shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// MIRROR WORK: glass cut small and set in plaster, no two pieces quite level, so one lamp is a thousand. UV in metres; cell: a piece's size.
uniform float cell = 0.07;
uniform float tilt = 0.22;
uniform vec3 tint = vec3(0.86, 0.88, 0.90);
uniform vec3 plaster = vec3(0.72, 0.66, 0.56);
uniform float seam = 0.06;
uniform int cut = 0;                    // 0 lozenges in halves, 1 hexagons

float h1(vec2 p) { vec3 q = fract(vec3(mod(p, 1024.0).xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void fragment() {
	vec2 q = UV / cell;
	float w = max(fwidth(q.x), fwidth(q.y));
	vec2 id;
	float e;
	if (cut == 0) {
		vec2 s = vec2(q.x + q.y * 0.6, q.x - q.y * 0.6) * 0.7071;
		id = floor(s);
		vec2 f = fract(s);
		float t = step(1.0, f.x + f.y);
		id += t * 0.5;
		e = min(min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)), abs(f.x + f.y - 1.0) * 0.7071);
	} else {
		vec2 r = vec2(1.0, 1.7320508);
		vec2 a = mod(q, r) - r * 0.5;
		vec2 b = mod(q - r * 0.5, r) - r * 0.5;
		vec2 g = dot(a, a) < dot(b, b) ? a : b;
		id = q - g;
		g = abs(g);
		e = 0.5 - max(g.x, dot(g, r * 0.5));
	}
	float far = smoothstep(0.25, 0.8, w);
	vec2 n = vec2(h1(id * 2.0 + 1.0), h1(id * 2.0 + 7.0)) - 0.5;
	float ln = (1.0 - smoothstep(seam * 0.5, seam * 0.5 + w, e)) * (1.0 - far);
	NORMAL_MAP = vec3(0.5 + n * tilt * (1.0 - 0.6 * far) * (1.0 - ln), 1.0);
	ALBEDO = mix(tint * (0.86 + 0.14 * h1(id + 3.0)), plaster, max(ln, far * seam * 2.0));
	METALLIC = 1.0 - max(ln, far * seam * 2.0);
	ROUGHNESS = mix(mix(0.05, 0.22, far), 0.8, ln);
}
