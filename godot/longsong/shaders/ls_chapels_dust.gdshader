shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled, depth_draw_opaque;
// MARBLE DUST round the ninth stone (ls_z_chapels.gd): thick at the skid, thin toward the walls, and somebody has walked round in it. Object space: the stone stands at 0
varying vec2 q;

float h1(vec2 p) { vec3 a = fract(vec3(p.xyx) * 0.1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() { q = VERTEX.xz; }

float foot(vec2 p) {      // a sandal, 0.27 long, pointing along y
	float s = length((p - vec2(0.0, 0.045)) / vec2(0.047, 0.088));
	float h = length((p + vec2(0.0, 0.085)) / vec2(0.034, 0.048));
	return 1.0 - smoothstep(0.86, 1.06, min(s, h));
}

void fragment() {
	float r = length(q);
	float n = vn(q * 3.1) * 0.55 + vn(q * 9.7 + 4.0) * 0.30 + vn(q * 41.0) * 0.15;
	float a = smoothstep(2.55, 0.95, r + (n - 0.5) * 1.1) * mix(0.55, 1.0, n);
	float t = atan(q.y, q.x);
	float st = 0.36;                     // from one step to the next, as an angle
	float tread = 0.0;
	for (int j = -1; j <= 1; j++) {
		float i = floor(t / st) + float(j);
		float c = (i + 0.5 + 0.16 * (h1(vec2(i, 2.0)) - 0.5)) * st;
		float side = mod(i, 2.0) < 0.5 ? -1.0 : 1.0;
		float R = 1.36 + 0.10 * side + 0.09 * (h1(vec2(i, 5.0)) - 0.5);
		vec2 u = vec2(cos(c), sin(c));
		vec2 w = vec2(-u.y, u.x);
		vec2 d = q - u * R;
		vec2 l = vec2(dot(d, u), dot(d, w));
		float tw = 0.16 * side + 0.2 * (h1(vec2(i, 8.0)) - 0.5);
		l = mat2(vec2(cos(tw), sin(tw)), vec2(-sin(tw), cos(tw))) * l;
		tread = max(tread, foot(l) * step(0.18, h1(vec2(i, 11.0))));
	}
	a *= 1.0 - 0.80 * tread;
	ALBEDO = vec3(0.80, 0.79, 0.765) * mix(0.90, 1.05, vn(q * 23.0));
	ALPHA = clamp(a, 0.0, 1.0) * 0.94;
	ROUGHNESS = 1.0;
}
