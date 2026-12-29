shader_type spatial;
render_mode blend_mix, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// WET FEET (ls_z_school.gd): a print on stone, and it is drying. UV: in the print's own lengths from its middle, the toes up, and 20 more in x for each step since the water; 1000 more where somebody ran,
// and only the front of the foot came down. 2000: the puddle they stepped out of, in metres
uniform float wetness = 0.86;

float h1(float a, float b) {
	uvec2 q = uvec2(ivec2(int(a), int(b)) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i.x, i.y), h1(i.x + 1.0, i.y), f.x), mix(h1(i.x, i.y + 1.0), h1(i.x + 1.0, i.y + 1.0), f.x), f.y);
}

// (outside an egg that leans by t; outside a rod that grows from ra to rb)
float egg(vec2 p, vec2 c, vec2 r, float t) {
	p -= c;
	p = vec2(cos(t) * p.x + sin(t) * p.y, -sin(t) * p.x + cos(t) * p.y);
	return (length(p / r) - 1.0) * min(r.x, r.y);
}

float rod(vec2 p, vec2 a, vec2 b, float ra, float rb) {
	vec2 d = b - a;
	float t = clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0);
	return length(p - a - d * t) - mix(ra, rb, t);
}

float both(float a, float b, float k) {
	float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0);
	return mix(b, a, h) - k * h * (1.0 - h);
}

void fragment() {
	float d;
	float left = 1.0;
	if (UV.x > 1700.0) {
		vec2 p = vec2(UV.x - 2000.0, UV.y);
		float a = atan(p.y, p.x);
		d = length(p * vec2(1.0, 1.35)) - 0.27 - 0.075 * sin(a * 2.0 + 0.6) - 0.045 * sin(a * 3.0 + 2.1) - 0.05 * (vn(p * 9.0) - 0.5);
		d = min(d, length(p - vec2(0.40, 0.20)) - 0.035);
		d = min(d, length(p - vec2(0.33, -0.28)) - 0.022);
		d = min(d, length(p - vec2(-0.40, 0.16)) - 0.028);
	} else {
		float ran = step(500.0, UV.x);
		float u = UV.x - ran * 1000.0;
		float i = floor(u / 20.0 + 0.5);
		vec2 p = vec2(u - i * 20.0, UV.y);
		float dry = i * mix(0.0026, 0.0040, ran);      // (the hollow of it goes first)
		left = clamp(1.0 - i * mix(0.040, 0.055, ran), 0.0, 1.0);
		d = both(egg(p, vec2(0.0, -0.352), vec2(0.118, 0.146), 0.0) + ran * 0.5, rod(p, vec2(-0.030, -0.30), vec2(-0.082, 0.08), 0.080, 0.092) + dry * 0.8 + ran * 0.4, 0.12);
		d = both(d, egg(p, vec2(-0.022, 0.160), vec2(0.186, 0.112), 0.30), 0.12);
		float toes = egg(p, vec2(0.112, 0.392), vec2(0.062, 0.082), -0.10);
		toes = min(toes, egg(p, vec2(0.020, 0.418), vec2(0.040, 0.054), -0.02));
		toes = min(toes, egg(p, vec2(-0.056, 0.392), vec2(0.036, 0.047), 0.10));
		toes = min(toes, egg(p, vec2(-0.120, 0.346), vec2(0.033, 0.042), 0.25));
		toes = min(toes, egg(p, vec2(-0.176, 0.284), vec2(0.031, 0.038), 0.40));
		d = min(d, toes - dry * 0.6);
		d += dry + (vn(p * 16.0 + i * 5.0) - 0.5) * (0.020 + dry * 0.9);
	}
	float aa = fwidth(d) + 0.006;
	ALBEDO = vec3(0.012, 0.010, 0.008);
	ROUGHNESS = mix(0.45, 0.07, left);
	SPECULAR = 0.22;      // (more, and it gives back so much of a pale wall that nobody sees it)
	ALPHA = smoothstep(aa, -aa, d) * wetness * left;
}
