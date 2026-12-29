shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FLOOR OF OPEN AND SHUT (ls_z_debate.gd): granite in courses, and let into it two rings two hands broad: OPEN's of white stone, with a gap in it toward the other; SHUT's
// black, and whole. What has been worn out of it in eight hundred years is `dip` (the builder has the same sum for the sheet it draws): OPEN's rim, by those who pace it; the
// middle of SHUT, by those who stand; the granite to either side of the line, by those who have changed their minds, so that the line, which is harder, is a step by now; and
// the channel under the eaves, by the rain. It is washed at five. What is left standing in the hollows is gone by the time anybody comes to argue.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb_p : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb_d : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_f = vec3(0.4);
uniform vec3 mean_p = vec3(0.6);
uniform vec3 mean_d = vec3(0.1);
uniform vec3 tint_f = vec3(0.40, 0.372, 0.325);
uniform vec3 tint_p = vec3(0.80, 0.770, 0.700);
uniform vec3 tint_d = vec3(0.036, 0.036, 0.040);
uniform vec3 org = vec3(0.0);
uniform vec2 court = vec2(12.4, 8.4);   // half of it
uniform float wet = 0.0;                // 1: just washed
varying vec3 lp;

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
}

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
vec3 piece(float x, float k, float salt) {      // which piece of a line x lies in, and how far from either end of it (ls_lay.gdshader)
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

// how much is gone, in metres
float dip(vec2 p) {
	vec2 a = p - vec2(6.4, 0.0);
	float r = length(a);
	float w = atan(a.y, -a.x);
	float q = (r - 3.27) / 0.25;
	float d = 0.034 * exp(-q * q) * (0.80 + 0.20 * cos(w * 2.0 + 0.7));
	vec2 b = p + vec2(6.4, 0.0);
	float s = dot(b, b);
	d += 0.036 * exp(-s / 0.62) + 0.010 * exp(-s / 3.6);
	float l = abs(p.x) - 0.12;
	if (l > 0.0) {
		float u = (l - 0.20) / 0.36;
		d += 0.034 * exp(-u * u) * exp(-p.y * p.y / 13.0) * (0.86 + 0.14 * sin(p.y * 1.9 + sign(p.x)));
	}
	float e = abs(max(abs(p.x) - court.x + 0.7, abs(p.y) - court.y + 0.7));
	d += 0.026 * smoothstep(0.14, 0.05, e);
	return d;
}

void fragment() {
	vec2 p = lp.xz;
	float w = max(fwidth(p.x), fwidth(p.y)) + 1e-5;
	vec2 a = p - vec2(6.4, 0.0);
	vec2 b = p + vec2(6.4, 0.0);
	float ro = length(a);
	float rs = length(b);
	float g = max(abs(p.x) - court.x + 0.7, abs(p.y) - court.y + 0.7);
	int kind = 0;                       // 0 the court's, 1 white, 2 black
	vec2 id;
	float e;
	vec2 to;
	float turn = 0.0;                   // which way the stone lies
	if (abs(p.x) < 0.12 && g < 0.24) {
		vec3 q = piece(p.y / 1.7, 0.5, 91.0);
		id = vec2(q.x, 401.0);
		float ey = min(q.y, q.z) * 1.7;
		e = ey;
		to = vec2(0.0, q.y < q.z ? -1.0 : 1.0);
		float ex = 0.12 - abs(p.x);
		if (ex < e) { e = ex; to = vec2(sign(p.x), 0.0); }
		kind = 2;
	} else if (abs(g) < 0.24) {
		bool side = abs(p.x) - court.x > abs(p.y) - court.y;
		float along = side ? p.y : p.x;
		vec3 q = piece(along / 1.35, 0.5, side ? 77.0 + sign(p.x) : 71.0 + sign(p.y));
		id = vec2(q.x, side ? 411.0 + sign(p.x) : 421.0 + sign(p.y));
		e = min(q.y, q.z) * 1.35;
		float s = q.y < q.z ? -1.0 : 1.0;
		to = side ? vec2(0.0, s) : vec2(s, 0.0);
		float ex = 0.24 - abs(g);
		if (ex < e) { e = ex; to = (side ? vec2(sign(p.x), 0.0) : vec2(0.0, sign(p.y))) * sign(g); }
	} else if (min(ro, rs) < 3.6) {
		bool op = ro < rs;
		vec2 c = op ? a : b;
		float r = min(ro, rs);
		float i = floor(r / 0.6);
		float n = i < 0.5 ? 1.0 : 2.0 + 4.0 * i;
		float th = atan(c.y, c.x);
		float t = fract(th / 6.2831853 + h1(vec2(i, op ? 5.0 : 9.0))) * n;
		id = vec2(floor(t) + i * 31.0, op ? 501.0 : 502.0);
		float f = fract(t);
		float el = (n < 1.5) ? 9.0 : min(f, 1.0 - f) * 6.2831853 * r / n;
		float er = min(r - i * 0.6, (i + 1.0) * 0.6 - r);
		if (i < 0.5) { er = 0.6 - r; }
		vec2 u = c / max(r, 1e-3);
		e = min(er, el);
		to = er < el ? u * ((r - i * 0.6) < 0.3 ? -1.0 : 1.0) : vec2(-u.y, u.x) * (f < 0.5 ? -1.0 : 1.0);
		turn = th;
		if (i > 4.5) {
			kind = op ? (abs(atan(a.y, -a.x)) < 0.42 ? 0 : 1) : 2;
		}
	} else {
		vec3 r = piece(p.y / 0.86 + 0.5, 0.42, 3.0);
		float l = 1.45 * mix(0.75, 1.3, h1(vec2(r.x, 17.0)));
		vec3 q = piece(p.x / l + h1(vec2(r.x, 29.0)) * 9.0, 0.5, r.x * 1.7 + 5.0);
		id = vec2(q.x, r.x);
		float ex = min(q.y, q.z) * l;
		float ey = min(r.y, r.z) * 0.86;
		e = min(ex, ey);
		to = ex < ey ? vec2(q.y < q.z ? -1.0 : 1.0, 0.0) : vec2(0.0, r.y < r.z ? -1.0 : 1.0);
		float ec = min(ro, rs) - 3.6;      // (where a ring has been let into it)
		if (ec < e) { e = ec; to = -(ro < rs ? a / ro : b / rs); }
		float eg = -0.24 - g;
		if (g < 0.0 && eg < e) { e = eg; to = abs(p.x) - court.x > abs(p.y) - court.y ? vec2(sign(p.x), 0.0) : vec2(0.0, sign(p.y)); }
		float el = abs(p.x) - 0.12;
		if (el < e) { e = el; to = vec2(-sign(p.x), 0.0); }
	}
	float d = dip(p);
	const float D = 0.02;
	vec2 gr = vec2(dip(p + vec2(D, 0.0)) - dip(p - vec2(D, 0.0)), dip(p + vec2(0.0, D)) - dip(p - vec2(0.0, D))) / (2.0 * D);
	float worn = smoothstep(0.004, 0.026, d) * step(abs(g), 9.0);
	// where one comes in, and where one goes up
	float way = 0.0;
	way = max(way, 1.0 - length(p - vec2(clamp(p.x, 9.6, 12.4), mix(1.2, 4.6, clamp((p.x - 9.6) / 2.8, 0.0, 1.0)))) / 1.3);
	way = max(way, 1.0 - length(p - vec2(clamp(p.x, -2.8, 2.8), 0.0)) / 1.5);
	way = smoothstep(0.0, 0.9, way + (vn(p * 1.1) - 0.5) * 0.5);
	worn = max(worn, way * 0.75);
	// the stone
	float h = h1(id + 3.7);
	float an = turn + floor(h * 4.0) * 1.5707963 + (h1(id + 7.0) - 0.5) * 0.3;
	mat2 R = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an)));
	float tile = kind == 1 ? 2.2 : 1.8;
	vec2 uv = R * (p / tile) + vec2(h1(id + 11.0), h1(id + 23.0));
	vec2 gx = R * dFdx(p) / tile;
	vec2 gy = R * dFdy(p) / tile;
	vec3 c;
	if (kind == 1) {
		c = mix(vec3(1.0), textureGrad(alb_p, uv, gx, gy).rgb / mean_p, 0.75) * tint_p;
	} else if (kind == 2) {
		c = mix(vec3(1.0), textureGrad(alb_d, uv, gx, gy).rgb / mean_d, 0.7) * tint_d;
	} else {
		c = mix(vec3(1.0), textureGrad(alb, uv, gx, gy).rgb / mean_f, 0.72) * tint_f;
	}
	vec3 nt = textureGrad(nrm, uv, gx, gy).rgb * 2.0 - 1.0;
	float ro_ = textureGrad(rgh, uv, gx, gy).r;
	float nk = kind == 0 ? 0.42 : 0.14;
	vec2 sl = transpose(R) * vec2(nt.x, -nt.y) * nk * (1.0 - 0.72 * worn);
	float r = kind == 0 ? ro_ * 0.62 + 0.20 : (kind == 1 ? 0.42 : 0.26);
	c *= 1.0 + (h1(id + 41.0) - 0.5) * (kind == 0 ? 0.26 : 0.14);
	c *= mix(vec3(1.0), vec3(1.05, 1.0, 0.93), h1(id + 61.0));
	float big = vn(p * 0.23) * 0.6 + vn(p * 0.81 + 9.0) * 0.4;
	c *= mix(0.86, 1.10, big);
	c = mix(c, mix(c, vec3(dot(c, vec3(0.333))), 0.25) * (kind == 2 ? 1.7 : 1.14), worn);
	r -= 0.17 * worn;
	// its edges, and the joint
	float rag = (vn(p * 7.0) - 0.5) * 0.016 + (vn(p * 23.0 + 4.0) - 0.5) * 0.007;
	float ea = e + rag * smoothstep(0.03, 0.0, w);
	float pil = 0.020 * (1.0 + 1.2 * worn);
	float fall = smoothstep(pil + 0.008, 0.003, ea);
	sl += to * fall * mix(0.85, 0.35, worn) * smoothstep(0.05, 0.004, w);
	sl += (vec2(h1(id + 81.0), h1(id + 83.0)) - 0.5) * 0.020;
	float ln = (1.0 - smoothstep(0.0045, 0.0045 + max(w, 0.003), ea)) * clamp(0.010 / max(w, 0.006), 0.0, 1.0);
	c *= 1.0 - 0.26 * fall * smoothstep(0.03, 0.0, w);
	c = mix(c, vec3(0.075, 0.066, 0.052), ln * mix(0.9, 0.6, worn));
	r = mix(r, 0.95, ln);
	// what the washing has left
	float low = mix(0.050, 0.0095, wet) + (vn(p * 2.6) - 0.5) * 0.0045 + (vn(p * 9.0) - 0.5) * 0.0016;
	float wd = d - low;
	float water = smoothstep(0.0, 0.0016, wd) * step(0.001, wet);
	float damp = max(smoothstep(-0.011, 0.0, wd) * smoothstep(0.0, 0.2, wet), 0.55 * wet * smoothstep(0.35, 0.65, vn(p * 0.7 + 3.0) * 0.6 + vn(p * 3.1) * 0.4));
	c *= 1.0 - 0.42 * max(damp, water);
	r = mix(r, min(r, 0.26), damp * 0.8);
	r = mix(r, 0.028, water);
	vec2 n2 = gr + sl;
	vec2 rip = vec2(vn(p * 9.0 + vec2(TIME * 0.35, 0.0)) - 0.5, vn(p * 9.0 + vec2(7.0, TIME * 0.31)) - 0.5) * 0.006;
	n2 = mix(n2, rip, water);
	ALBEDO = clamp(c, 0.0, 1.0);
	ROUGHNESS = clamp(r, 0.028, 1.0);
	SPECULAR = 0.5;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(n2.x, 1.0, n2.y)), 0.0)).xyz);
}
