shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// LIGHT THROWN DOWN A WELL, as one sees it in the air: a column as wide at its foot and at its head as it is told, worked out along each line of
// sight as sn_shaft does it for a window. Its light is not even across: it comes off many mirrors, each with a streak of its own, and the
// streaks run the whole way down. The mesh is the column; y is up, its axis x = z = 0.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 foot = vec2(0.0, 7.0);       // how high it ends, and its half width there
uniform vec2 head = vec2(100.0, 14.0);    // ... and begins
uniform float edge = 0.45;       // how much of its half width is edge
uniform vec3 col = vec3(1.0, 0.95, 0.86);
uniform float k = 0.01;          // light a metre of it sends one's way
uniform float fwd = 0.35;        // how much more of it when one looks up it
uniform float dust = 0.35;
uniform float streak = 0.5;
uniform float inside = 0.4;      // how much of it is left for an eye that stands in it: what is a beam from without is milk from within, and an eye would stop down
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

void fragment() {
	// (a drawing's camera stands kilometres off and looks through a gap: the light counts from the plane of the cut on; see sn_shaft)
	bool drawn = abs(PROJECTION_MATRIX[1][1]) > 40.0;
	vec3 d = normalize(lp - cam);
	vec4 cut = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 1.0, 1.0);
	float skip = drawn ? -cut.z / cut.w / max(dot(d, way), 0.001) : 0.0;
	vec3 eye = cam + d * skip;
	d += vec3(lessThan(abs(d), vec3(1e-5))) * 1e-5;
	float z = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float stop = z <= 1e-9 ? 1e5 : length(v.xyz / v.w) - skip;
	// between its foot and its head
	float y0 = (foot.x - eye.y) / d.y;
	float y1 = (head.x - eye.y) / d.y;
	float t0 = max(min(y0, y1), 0.0);
	float t1 = min(max(y0, y1), stop);
	// ... and inside it: x2 + z2 < (its half width there)2
	float g = (head.y - foot.y) / (head.x - foot.x);
	float r0 = foot.y + g * (eye.y - foot.x);
	float within = drawn ? 0.0 : (1.0 - smoothstep(1.0, 1.5, length(eye.xz) / max(r0, 0.05))) * (1.0 - smoothstep(head.x - 4.0, head.x, eye.y));
	float qa = dot(d.xz, d.xz) - g * g * d.y * d.y;
	float qb = dot(eye.xz, d.xz) - r0 * g * d.y;
	float qc = dot(eye.xz, eye.xz) - r0 * r0;
	if (qa > 1e-6) {
		float di = qb * qb - qa * qc;
		if (di <= 0.0) {
			discard;
		}
		di = sqrt(di);
		t0 = max(t0, (-qb - di) / qa);
		t1 = min(t1, (-qb + di) / qa);
	}      // (a line steeper than its own side: from foot and head alone)
	float sum = 0.0;
	if (t1 > t0) {
		const int N = 16;
		float dt = (t1 - t0) / float(N);
		for (int j = 0; j < N; j++) {
			vec3 q = eye + d * (t0 + (float(j) + 0.5) * dt);
			float r = max(foot.y + g * (q.y - foot.x), 0.05);
			vec2 u = q.xz / r;                                             // where in the beam: the same all the way down one ray of it
			float m = smoothstep(1.0, 1.0 - edge, length(u));
			m *= 1.0 - streak + 2.0 * streak * vn(vec3(u * 5.0, 3.0));
			m *= 1.0 - dust + 2.0 * dust * vn(q * vec3(0.23, 0.11, 0.23) + vec3(0.02, 0.05, -0.015) * TIME);
			sum += m * foot.y / r;                                         // (as much light, whatever its width)
		}
		float mu = d.y;                                                    // looking up, one looks toward where it comes from
		sum *= dt * (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
	}
	ALBEDO = col * (1.0 - exp(-k * sum * (drawn ? 1.6 : mix(1.0, inside, within))));
}
