shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// THE DAYLIGHT OF THE CREASES, IN THE AIR (ls_z_catalogue.gd). Between two waves of the roof there is a crescent of glass, upright, looking north; what comes in by one lies
// in the air as a thin sheet that falls to the south, and the hill of drawers stands in all of them. Worked out and not marched: a point is lit by crescent i if the line
// from it to the sun goes out between its two parabolas, so along a line of sight each sheet is what lies between the roots of two quadratics. Six looks at the dust in each,
// and at whether the hill stands in the way. kind 1: one round window in a wall of x, a wheel of eight in it.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform int kind = 0;
uniform int count = 8;
uniform vec4 pane[9];                 // where it stands (z), the sill's height at its middle and how much of that is curve, the head's
uniform vec2 head[9];                 // the head's height at the middle, how much of that is curve
uniform vec3 crest = vec3(4.175, 13.96, 5.4);      // the wave before it: how far off its ridge is, how high, how much of that is curve (a low sun does not come over it)
uniform float half_w = 16.3;
uniform vec3 hill = vec3(0.0, 0.0, 13.6);      // its middle (x, z), its foot
uniform vec2 slope = vec2(1.3889, 7.5);          // what it draws in for every metre up; its top
uniform vec4 round_w = vec4(-44.0, 5.8, 0.0, 3.6);
uniform vec3 lo = vec3(-1.0);
uniform vec3 hi = vec3(1.0);
uniform vec3 sun = vec3(0.0, 60.0, -130.0);
uniform vec3 col = vec3(1.0, 0.80, 0.50);
uniform float k = 0.001;
uniform float fwd = 0.35;
uniform float dust = 0.55;
varying vec3 lp;
varying flat vec3 cam;
varying flat vec3 way;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	lp = VERTEX;
	mat4 inv = inverse(MODEL_MATRIX);
	cam = (inv * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	way = mat3(inv) * (-INV_VIEW_MATRIX[2].xyz);
}

// the roots of a t^2 + b t + c, the lower first; none: an empty stretch. (By way of the larger of the two: where the curve has next to no bend left, the other formula takes one
// number from another just like it, and a line of sparks stands in the air wherever one looks straight up the sun's own plane.)
vec2 roots(float a, float b, float c) {
	a = abs(a) < 1e-12 ? 1e-12 : a;
	float d = b * b - 4.0 * a * c;
	if (d <= 0.0) { return vec2(1e6, -1e6); }
	float q = -0.5 * (b + (b < 0.0 ? -1.0 : 1.0) * sqrt(d));
	vec2 r = clamp(vec2(q / a, c / (abs(q) < 1e-12 ? 1e-12 : q)), vec2(-1e6), vec2(1e6));
	return r.x < r.y ? r : r.yx;
}

float past_the_hill(vec3 q, vec3 s) {
	vec2 a = q.xz - hill.xy;
	float R = hill.z - slope.x * q.y;
	// |a + s.xz u| = R - slope s.y u
	vec2 r = roots(dot(s.xz, s.xz) - slope.x * slope.x * s.y * s.y, 2.0 * (dot(a, s.xz) + R * slope.x * s.y), dot(a, a) - R * R);
	float top = (slope.y - q.y) / max(s.y, 1e-4);      // (over its top there is none of it)
	float in0 = max(r.x, 0.0);
	float in1 = min(r.y, top);
	return in1 > in0 + 0.05 && top > 0.0 ? 0.0 : 1.0;
}

void fragment() {
	bool drawn = abs(PROJECTION_MATRIX[1][1]) > 40.0;
	vec3 d = normalize(lp - cam);
	vec4 cut = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 1.0, 1.0);
	float skip = drawn ? -cut.z / cut.w / max(dot(d, way), 0.001) : 0.0;
	vec3 eye = cam + d * skip;
	d += vec3(lessThan(abs(d), vec3(1e-5))) * 1e-5;
	float z = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float stop = z <= 1e-9 ? 1e5 : length(v.xyz / v.w) - skip;
	vec3 a = (lo - eye) / d;
	vec3 b = (hi - eye) / d;
	vec3 near = min(a, b);
	vec3 far = max(a, b);
	float t0 = max(max(near.x, near.y), max(near.z, 0.0));
	float t1 = min(min(far.x, far.y), min(far.z, stop));
	float sum = 0.0;
	vec3 s = normalize(sun - (kind == 0 ? vec3(0.0, 11.0, 0.0) : round_w.xyz));
	float mu = dot(d, s);
	float lobe = (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
	if (t1 > t0 && kind == 0 && s.z < -0.02) {
		for (int i = 0; i < count; i++) {
			// where the light of eye + d t comes through the plane z = pane.x: x and y go straight with t
			float g = 1.0 / s.z;
			float u0 = (pane[i].x - eye.z) * g;
			float u1 = -d.z * g;
			float x0 = eye.x + s.x * u0;
			float x1 = d.x + s.x * u1;
			float y0 = eye.y + s.y * u0;
			float y1 = d.y + s.y * u1;
			// only on this side of it
			float at = (pane[i].x - eye.z) / d.z;
			float a0 = d.z > 0.0 ? max(t0, at) : t0;
			float a1 = d.z > 0.0 ? t1 : min(t1, at);
			float W2 = half_w * half_w;
			// under its head: head.x - head.y x^2 / W2 - y >= 0, between the roots
			vec2 h = roots(head[i].y / W2 * x1 * x1, y1 + 2.0 * head[i].y / W2 * x0 * x1, y0 + head[i].y / W2 * x0 * x0 - head[i].x);
			a0 = max(a0, h.x);
			a1 = min(a1, h.y);
			if (a1 <= a0) { continue; }
			// and over its sill: outside the roots
			vec2 q = vec2(1e6, -1e6);
			vec2 sl = pane[i].yz;
			if (sl.y > 0.01) {
				float over = crest.y - s.y / -s.z * crest.x;
				sl = over > sl.x ? vec2(over, crest.z) : sl;
			}
			if (sl.y > 0.01) {
				q = roots(sl.y / W2 * x1 * x1, y1 + 2.0 * sl.y / W2 * x0 * x1, y0 + sl.y / W2 * x0 * x0 - sl.x);
			} else {
				float ty = (sl.x - y0) / (abs(y1) < 1e-6 ? 1e-6 : y1);
				q = y1 > 0.0 ? vec2(-1e6, ty) : vec2(ty, 1e6);
			}
			float c0 = clamp(q.x, a0, a1);
			float c1 = clamp(q.y, a0, a1);
			bool none = q.x > q.y;
			for (int e = 0; e < 2; e++) {
				float b0 = e == 0 ? a0 : (none ? a1 : c1);
				float b1 = e == 0 ? (none ? a1 : c0) : a1;
				if (b1 <= b0 + 1e-3) { continue; }
				float dt = (b1 - b0) / 5.0;
				float got = 0.0;
				for (int j = 0; j < 5; j++) {
					vec3 p = eye + d * (b0 + (float(j) + 0.5) * dt);
					got += (1.0 - dust + 2.0 * dust * vn(p * 0.9 + vec3(0.05, -0.03, 0.04) * TIME)) * past_the_hill(p, s);
				}
				sum += got * dt * lobe;
			}
		}
	}
	if (t1 > t0 && kind == 1 && s.x < -0.02) {
		float g = 1.0 / s.x;
		float u0 = (round_w.x - eye.x) * g;
		float u1 = -d.x * g;
		vec2 p0 = eye.zy + s.zy * u0 - round_w.zy;
		vec2 p1 = d.zy + s.zy * u1;
		vec2 r = roots(dot(p1, p1), 2.0 * dot(p0, p1), dot(p0, p0) - round_w.w * round_w.w);
		float at = (round_w.x - eye.x) / d.x;
		float a0 = max(d.x > 0.0 ? max(t0, at) : t0, r.x);
		float a1 = min(d.x > 0.0 ? t1 : min(t1, at), r.y);
		if (a1 > a0) {
			float dt = (a1 - a0) / 18.0;
			float got = 0.0;
			for (int j = 0; j < 18; j++) {
				float t = a0 + (float(j) + 0.5) * dt;
				vec3 p = eye + d * t;
				vec2 q = p0 + p1 * t;
				float w = max((p.x - round_w.x), 0.0) * -g;
				float soft = 0.02 + 0.0047 * w;
				float ql = length(q);
				float an = atan(q.y, q.x) / 6.2831853 * 8.0;
				float sp = abs(fract(an + 0.5) - 0.5) / 8.0 * 6.2831853 * ql;
				float m = smoothstep(0.17 - soft, 0.17 + soft, sp) * smoothstep(1.02 - soft, 1.02 + soft, ql) * (1.0 - smoothstep(round_w.w - soft, round_w.w + soft, ql));
				got += m * (1.0 - dust + 2.0 * dust * vn(p * 1.0 + vec3(0.05, -0.03, 0.04) * TIME));
			}
			sum += got * dt * lobe;
		}
	}
	ALBEDO = col * k * sum * (drawn ? 1.5 : 1.0);
}
