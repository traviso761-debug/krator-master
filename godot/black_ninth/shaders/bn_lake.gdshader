shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BLACK ICE (bn_z_course.gd, the pool under the fall): four inches of it over deep water, so that it is dark, and as smooth as somebody's broom has left it. What one sees of it is what
// hangs over it, upside down; long cracks that have run and healed, white where they catch, each a sheet standing in the ice (its foot lies deeper, and moves against its head);
// a scatter of bubbles; and thin snow that the wind has left in lanes.
uniform vec3 deep = vec3(0.0065, 0.0100, 0.0120);
uniform vec3 pale = vec3(0.36, 0.40, 0.42);
uniform float rough = 0.055;
uniform float frost = 0.0;       // how much more of the thin snow there is on it (a floe, whose waves have washed it and left it to freeze, is all but white)
varying vec3 wp;

vec2 h2(vec2 p) { p = mod(p, 512.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h2(i).x, h2(i + vec2(1, 0)).x, f.x), mix(h2(i + vec2(0, 1)).x, h2(i + vec2(1, 1)).x, f.x), f.y);
}
const mat2 T = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));      // (each octave turned, or its cells lie square to the room)
float fb(vec2 p) {
	float s = 0.52 * vn(p);
	p = T * p * 2.03 + 7.1; s += 0.27 * vn(p);
	p = T * p * 2.03 + 3.3; s += 0.14 * vn(p);
	p = T * p * 2.03 + 1.7;
	return s + 0.07 * vn(p);
}

// how far it is to the nearest edge of a net of cells, and which edge that is
vec2 net(vec2 p) {
	vec2 n = floor(p), f = fract(p), mr = vec2(0.0), mg = vec2(0.0);
	float d = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j)), r = g + h2(n + g) - f;
		float e = dot(r, r);
		if (e < d) { d = e; mr = r; mg = g; }
	}
	d = 8.0;
	float id = 0.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
		vec2 g = mg + vec2(float(i), float(j)), r = g + h2(n + g) - f;
		if (dot(mr - r, mr - r) > 0.00001) {
			float e = dot(0.5 * (mr + r), normalize(r - mr));
			if (e < d) { d = e; id = h2(n + g).x + h2(n + mg).x; }
		}
	}
	return vec2(d, fract(id * 7.3));
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz + 200.0;
}

void fragment() {
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec2 par = -v.xz / max(v.y, 0.25) * 0.045;
	vec2 p = wp.xz;
	vec2 bend = 0.34 * (vec2(vn(p * 0.9), vn(p * 0.9 + 9.0)) - 0.5) + 0.05 * (vec2(vn(p * 5.0), vn(p * 5.0 + 4.0)) - 0.5);
	float px = max(length(fwidth(p)), 0.0008);
	float w = 0.0;
	for (int s = 0; s < 3; s++) {      // (head, middle and foot of the same crack)
		vec2 q = p + bend + par * float(s) * 0.5;
		vec2 a = net(q * 0.42);
		vec2 b = net(q * 1.35 + 5.0);
		float some = step(0.30, a.y), few = step(0.62, b.y) * smoothstep(0.42, 0.62, vn(p * 0.55 + 21.0));
		float la = some * (1.0 - smoothstep(0.0, 0.0065 + px * 0.6, a.x / 0.42)) / (1.0 + 26.0 * px);
		float lb = few * (1.0 - smoothstep(0.0, 0.0030 + px * 0.6, b.x / 1.35)) / (1.0 + 60.0 * px);
		w = max(w, (la * 0.80 + lb * 0.45) * (s == 0 ? 1.0 : s == 1 ? 0.36 : 0.20) * (0.45 + 0.75 * vn(p * 2.3 + 31.0)));
	}
	float bub = smoothstep(0.86, 0.95, vn((p + par * 0.7) * 23.0)) * smoothstep(0.52, 0.72, vn(p * 1.1 + 61.0));
	float cloud = smoothstep(0.50, 0.80, fb((p + par) * 1.1 + 13.0));
	float lane = fb(vec2(p.x * 0.55 + 0.30 * p.y, p.y * 1.9) + 41.0);
	lane = mix(lane, fb(p * 5.0 + 71.0), step(0.001, frost));
	float snow = smoothstep(0.56, 0.74, lane + frost + 0.22 * (fb(p * 13.0 + 3.0) - 0.5));
	vec3 c = mix(deep, pale, clamp(w + 0.35 * bub, 0.0, 1.0));
	c += vec3(0.022, 0.030, 0.034) * cloud;
	ALBEDO = mix(c, vec3(0.33, 0.355, 0.385), 0.72 * snow);
	ROUGHNESS = clamp(mix(rough + 0.05 * vn(p * 3.1) + 0.30 * w, 0.92, snow), 0.0, 1.0);
	SPECULAR = 0.5 * (1.0 - 0.6 * snow);
}
