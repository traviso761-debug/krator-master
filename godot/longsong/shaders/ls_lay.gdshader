shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// GRANITE AS IT IS LAID: in courses, each as wide as the bed it was split from, of stones as long as they came. No two courses are alike and no joint runs on into the next.
// Where people walk it is paler, its joints are full and its edges are gone; where nobody does there is moss; beside water it is dark. UV: metres (x along the courses; `turned`: across).
// `flight`: a stair. One stone high, and the stones begin somewhere else on every step (which step it is, is told by how high it lies).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.4);
uniform vec3 tint = vec3(0.34, 0.328, 0.305);
uniform float two = 0.14;               // so many of them are from the darker bed
uniform float tile = 1.9;
uniform float nscale = 0.55;
uniform float course = 0.82;
uniform float len = 1.45;
uniform float jag = 0.5;
uniform bool turned = false;
uniform float flight = 0.0;
uniform float foot = 0.0;
uniform float joint = 0.012;
uniform float vary = 0.09;
uniform float pillow = 0.022;           // how far in from its edge a stone begins to fall away
uniform float moss = 0.55;
uniform float lichen = 0.0;
uniform float rough_mul = 0.95;
uniform float rough_add = 0.06;
uniform float spec = 0.42;
uniform vec4 worn[36];                  // as in sanctum/shaders/sn_floor.gdshader
uniform int worn_n = 0;
uniform float worn_k = 0.8;
uniform vec4 wet[8];                    // x0, z0, x1, z1 of what is water
uniform int wet_n = 0;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
// which piece of a line x lies in, and how far from either end of it
vec3 piece(float x, float k, float salt) {
	float i = floor(x);
	float a = i + (h1(vec2(i, salt)) - 0.5) * k;
	float b = i + 1.0 + (h1(vec2(i + 1.0, salt)) - 0.5) * k;
	if (x < a) {
		b = a;
		i -= 1.0;
		a = i + (h1(vec2(i, salt)) - 0.5) * k;
	} else if (x >= b) {
		a = b;
		i += 1.0;
		b = i + 1.0 + (h1(vec2(i + 1.0, salt)) - 0.5) * k;
	}
	return vec3(i, x - a, b - x);
}
float wear_at(vec2 m) {
	float k = 0.0;
	for (int i = 0; i < worn_n - 1; i++) {
		if (worn[i].z > 0.5) { continue; }
		vec2 a = worn[i].xy;
		vec2 d = worn[i + 1].xy - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		k = max(k, 1.0 - length(m - a - d * t) / (1.7 * mix(worn[i].w, worn[i + 1].w, t)));
	}
	return k;
}

void fragment() {
	vec2 m = turned ? UV.yx : UV;
	float w = max(fwidth(m.x), fwidth(m.y)) + 1e-5;
	float row;
	vec2 dy;
	if (flight > 0.0) {
		row = floor((wp.y - foot - 0.004) / flight);
		dy = vec2(9.0);
	} else {
		vec3 r = piece(m.y / course, jag * 0.8, 3.0);
		row = r.x;
		dy = r.yz * course;
	}
	float rl = len * mix(0.75, 1.3, h1(vec2(row, 17.0)));
	vec3 q = piece(m.x / rl + h1(vec2(row, 29.0)) * 9.0, jag, row * 1.7 + 5.0);
	vec2 dx = q.yz * rl;
	vec2 id = vec2(q.x, row);
	float h = h1(id + 3.7);
	// its edges: broken a little here and there
	float rag = (vn(m * 7.0) - 0.5) * 0.020 + (vn(m * 23.0 + 4.0) - 0.5) * 0.008;
	float ex = min(dx.x, dx.y);
	float ey = min(dy.x, dy.y);
	float e = min(ex, ey) + rag * smoothstep(0.03, 0.0, w);
	vec2 to = ex < ey ? vec2(dx.x < dx.y ? -1.0 : 1.0, 0.0) : vec2(0.0, dy.x < dy.y ? -1.0 : 1.0);
	float wk = 0.0;
	if (worn_n > 1) {
		wk = wear_at(wp.xz) * (0.75 + 0.5 * h1(id + 71.0)) + (vn(wp.xz * 0.8) - 0.5) * 0.35;
		wk = smoothstep(0.05, 0.65, wk) * worn_k;
	}
	// the stone: every piece turned and shifted, so that no two show the same grain
	float a = floor(h * 4.0) * 1.5707963 + (h1(id + 7.0) - 0.5) * 0.5;
	mat2 R = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 uv = R * (m / tile) + vec2(h1(id + 11.0), h1(id + 23.0));
	vec2 gx = R * dFdx(m) / tile;
	vec2 gy = R * dFdy(m) / tile;
	vec3 c = textureGrad(alb, uv, gx, gy).rgb / mean_c;
	c = mix(vec3(1.0), c, 0.8) * tint;
	vec3 nt = textureGrad(nrm, uv, gx, gy).rgb * 2.0 - 1.0;
	vec2 sl = transpose(R) * vec2(-nt.x, nt.y) * nscale * (1.0 - 0.6 * wk);
	float r = textureGrad(rgh, uv, gx, gy).r * rough_mul + rough_add;
	// what granite is made of, when one stands near enough
	float near = smoothstep(0.0035, 0.0008, w);
	if (near > 0.0) {
		float g1 = vn(m * 170.0 + h * 40.0);
		float g2 = vn(m * 120.0 + 60.0 + h * 40.0);
		c *= 1.0 + near * (0.30 * smoothstep(0.62, 0.80, g2) - 0.42 * smoothstep(0.68, 0.82, g1));
	}
	float other = step(1.0 - two, h1(id + 53.0));
	c *= 1.0 + (h1(id + 41.0) - 0.5) * 2.0 * vary;
	c = mix(c, c * vec3(0.72, 0.745, 0.79), other);
	c *= mix(vec3(1.0), vec3(1.05, 1.0, 0.93), h1(id + 61.0));
	// eight hundred years: rain stains by the metre
	float big = vn(wp.xz * 0.21 + wp.y * 0.13) * 0.6 + vn(wp.xz * 0.77 + wp.y * 0.5 + 9.0) * 0.4;
	c *= mix(0.84, 1.10, big);
	if (lichen > 0.0) {
		float l = smoothstep(0.62, 0.70, vn(m * 5.3 + 31.0) * 0.55 + vn(m * 17.0) * 0.30 + big * 0.15) * lichen;
		c = mix(c, mix(vec3(0.42, 0.42, 0.35), vec3(0.40, 0.24, 0.07), step(0.62, vn(m * 1.3 + 77.0))), l * 0.7);
		r = mix(r, 0.95, l);
	}
	c = mix(c, mix(c, vec3(dot(c, vec3(0.3333))), 0.3) * 1.24, wk);
	r -= 0.20 * wk;
	// the joint, and the way down into it
	float pw = pillow * (1.0 + 1.3 * wk);
	float fall = smoothstep(pw + joint, joint * 0.5, e);
	sl += to * fall * mix(0.9, 0.45, wk) * smoothstep(0.05, 0.004, w);
	sl += (vec2(h1(id + 81.0), h1(id + 83.0)) - 0.5) * 0.030;
	float ln = (1.0 - smoothstep(joint * 0.5, joint * 0.5 + max(w, 0.003), e)) * clamp(joint / max(w, joint * 0.5), 0.0, 1.0);
	c *= 1.0 - 0.30 * fall * smoothstep(0.03, 0.0, w);
	vec3 grit = mix(vec3(0.060, 0.054, 0.043), vec3(0.21, 0.19, 0.155), wk);
	c = mix(c, grit, ln * mix(1.0, 0.7, wk));
	r = mix(r, 0.95, ln);
	// moss: in the joints first, then over the edges, never where anybody walks
	float mk = moss * smoothstep(0.40, 0.72, vn(wp.xz * 0.33 + 50.0) * 0.6 + vn(wp.xz * 1.7 + 20.0) * 0.4) * (1.0 - smoothstep(0.05, 0.35, wk));
	float ms = mk * smoothstep(0.055, 0.0, e - 0.05 * vn(m * 11.0) * mk) * (0.55 + 0.45 * vn(m * 60.0));
	c = mix(c, mix(vec3(0.050, 0.062, 0.020), vec3(0.105, 0.115, 0.035), vn(m * 31.0)), clamp(ms * 1.25, 0.0, 1.0));
	r = mix(r, 1.0, ms);
	for (int i = 0; i < wet_n; i++) {
		vec2 o = max(max(wet[i].xy - wp.xz, wp.xz - wet[i].zw), vec2(0.0));
		float k = smoothstep(0.42, 0.02, length(o) + (vn(wp.xz * 5.0) - 0.5) * 0.22);
		c *= 1.0 - 0.45 * k;
		r = mix(r, 0.16, k * 0.85);
	}
	ALBEDO = c;
	ROUGHNESS = clamp(r, 0.08, 1.0);
	SPECULAR = spec;
	// which way it looks: from how high it is, so that it does not matter how the builder has laid its UV
	vec2 g = turned ? sl.yx : sl;
	vec3 px = dFdx(VERTEX);
	vec3 py = dFdy(VERTEX);
	vec2 ux = dFdx(UV);
	vec2 uy = dFdy(UV);
	vec3 n = normalize(NORMAL);
	vec3 cy = cross(py, n);
	vec3 cx = cross(n, px);
	vec3 T = cy * ux.x + cx * uy.x;
	vec3 B = cy * ux.y + cx * uy.y;
	float k = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-20));
	NORMAL = normalize(n + (T * g.x + B * g.y) * k);
}
