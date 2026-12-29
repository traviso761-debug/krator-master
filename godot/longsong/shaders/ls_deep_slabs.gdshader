shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FLOOR OF THE STRANGE (ls_z_deep.gd): a hundred and twelve slabs in four rings, and in every one of them, at its inner edge, its number. The Order counts by eights: a ring is a
// place, and what stands on the ring, sunwise from the top, is how many. The slabs go to a hundred and eleven; one number has been given twice.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float tile = 2.2;
uniform int twice = 61;
uniform int after = 88;                    // the slab that has it again: from there on everybody is one behind
varying vec3 lp;

const float TAU_ = 6.2831853;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() { lp = VERTEX; }

// one place of a number round c: a ring as wide as a palm, and n of its eight seats taken. How deep the chisel went, 0..1
float place(vec2 p, int n) {
	float r = length(p);
	float d = abs(r - 0.090) - 0.0055;
	float g = 1.0 - smoothstep(-0.0016, 0.0030, d);
	for (int i = 0; i < 7; i++) {
		if (i < n) {
			float a = float(i) / 8.0 * TAU_;
			vec2 c = vec2(sin(a), cos(a)) * 0.090;
			g = max(g, 1.0 - smoothstep(0.0165, 0.0215, length(p - c)));
		}
	}
	return g;
}

float number(vec2 p, int n) {
	int a = n / 64;
	int b = (n / 8) % 8;
	int c = n % 8;
	int k = a > 0 ? 3 : (b > 0 ? 2 : 1);
	float w = 0.255;
	float x0 = -0.5 * w * float(k - 1);
	float g = 0.0;
	if (abs(p.y) > 0.125 || abs(p.x) > 0.42) { return 0.0; }
	if (k == 3) { g = max(g, place(p - vec2(x0, 0.0), a)); }
	if (k >= 2) { g = max(g, place(p - vec2(x0 + w * float(k - 2), 0.0), b)); }
	g = max(g, place(p - vec2(x0 + w * float(k - 1), 0.0), c));
	return g;
}

void fragment() {
	float r = length(lp.xz);
	float az = atan(lp.x, -lp.z);
	if (az < 0.0) { az += TAU_; }
	float r0 = 4.6; float r1 = 7.55; float n = 16.0; int from = 0;
	if (r > 12.70) { r0 = 12.70; r1 = 17.0; n = 40.0; from = 72; }
	else if (r > 10.10) { r0 = 10.10; r1 = 12.70; n = 32.0; from = 40; }
	else if (r > 7.55) { r0 = 7.55; r1 = 10.10; n = 24.0; from = 16; }
	float s = az / TAU_ * n;
	float id = floor(s);
	float along = (s - id - 0.5) / n * TAU_ * r;                        // metres from the slab's middle, sunwise
	float half_ = 0.5 / n * TAU_ * r;
	int no = from + int(id) + 1;
	if (no == after) { no = twice; } else if (no > after) { no -= 1; }
	float e = min(min(r - r0, r1 - r), half_ - abs(along));
	float px = max(fwidth(lp.x), fwidth(lp.z)) + 1e-5;
	float joint = 1.0 - smoothstep(0.004, 0.004 + max(px, 0.003), e);
	float lip = smoothstep(0.022, 0.004, e);
	vec2 k = vec2(float(from) + id, n);
	float g1 = h1(k + 0.5);
	vec2 at = vec2(h1(k), h1(k + 9.0)) * 7.0;
	float tn = g1 * 6.28;
	mat2 rot = mat2(vec2(cos(tn), sin(tn)), vec2(-sin(tn), cos(tn)));
	vec2 uv = rot * lp.xz / tile + at;
	vec3 a = texture(alb, uv).rgb;
	float rough = texture(rgh, uv).r;
	vec3 t = texture(nrm, uv).xyz * 2.0 - 1.0;
	// the number, at the edge that is nearer the shaft; read from there
	float foot = max(r0, 5.3);
	vec2 q = vec2(along, (foot + 0.34) - r);
	float near = 1.0 - smoothstep(0.006, 0.030, px);
	float c0 = number(q, no);
	float d = 0.0024;
	vec2 gr = vec2(number(q + vec2(d, 0.0), no) - c0, number(q + vec2(0.0, d), no) - c0) / d * 0.0052 * near;
	vec3 col = a * tint * (0.74 + 0.46 * g1);
	col *= 1.0 - 0.62 * c0 * mix(0.6, 1.0, near);
	col = mix(col, vec3(0.012, 0.012, 0.013), joint * 0.92);
	col *= 1.0 - 0.18 * lip;
	// a slab lies as it was laid: none is quite level, and its edges have gone round
	vec3 T = normalize(vec3(cos(az), 0.0, sin(az)));
	vec3 B = normalize(vec3(sin(az), 0.0, -cos(az)));
	vec2 sl = (vec2(h1(k + 3.0), h1(k + 5.0)) - 0.5) * 0.030;
	vec2 edge = vec2(sign(along) * step(half_ - abs(along), min(r - r0, r1 - r)), (r1 - r < r - r0 ? 1.0 : -1.0) * step(min(r - r0, r1 - r), half_ - abs(along))) * lip * 0.30;
	vec3 nn = vec3(0.0, 1.0, 0.0) + T * (sl.x + edge.x - gr.x) + B * (sl.y + edge.y + gr.y);
	nn += (vec3(1.0, 0.0, 0.0) * t.x + vec3(0.0, 0.0, 1.0) * t.y) * 0.24;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(nn), 0.0)).xyz);
	ALBEDO = col;
	ROUGHNESS = clamp(rough * 0.70 + 0.10 + 0.25 * c0, 0.2, 1.0);
	SPECULAR = 0.45;
	AO = 1.0 - 0.6 * joint - 0.4 * c0;
	AO_LIGHT_AFFECT = 0.25;
}
