shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// (sanctum/shaders/sn_fall.gdshader, and two things more: `hollow`, how much of its middle is dark, since what stands there is the glass; and `spokes`, the bars
// of the wheel the light has come through.)
// THE LIGHT ON THE UPPER GLASS, as one sees it in the air: it leaves a ring of lenses as wide as a room and is bent to go down a hole one could step across, so that
// it grows denser as it falls. An hourglass's upper half, of light. Worked out along each line of sight; the mesh is the cone, y up, its axis x = z = 0.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec2 foot = vec2(0.0, 0.7);       // how high it ends, and its half width there
uniform vec2 head = vec2(26.0, 3.3);      // ... and begins
uniform float edge = 0.10;
uniform float hollow = 0.40;
uniform float spokes = 8.0;
uniform float bar = 0.030;                // half a spoke, as a part of the half width
uniform float bars = 1.0;                 // how dark their shadow is
uniform float pw = 1.4;                   // how much denser it grows
uniform vec3 col = vec3(1.0, 0.95, 0.86);
uniform float k = 0.01;
uniform float fwd = 0.35;
uniform float dust = 0.35;
uniform float streak = 0.35;
uniform float inside = 0.4;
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
	bool drawn = abs(PROJECTION_MATRIX[1][1]) > 40.0;      // (a drawing's camera: see sn_shaft)
	vec3 d = normalize(lp - cam);
	vec4 cut = INV_PROJECTION_MATRIX * vec4(0.0, 0.0, 1.0, 1.0);
	float skip = drawn ? -cut.z / cut.w / max(dot(d, way), 0.001) : 0.0;
	vec3 eye = cam + d * skip;
	d += vec3(lessThan(abs(d), vec3(1e-5))) * 1e-5;
	float z = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float stop = z <= 1e-9 ? 1e5 : length(v.xyz / v.w) - skip;
	float y0 = (foot.x - eye.y) / d.y;
	float y1 = (head.x - eye.y) / d.y;
	float t0 = max(min(y0, y1), 0.0);
	float t1 = min(max(y0, y1), stop);
	float g = (head.y - foot.y) / (head.x - foot.x);
	float r0 = foot.y + g * (eye.y - foot.x);
	float within = drawn ? 0.0 : (1.0 - smoothstep(1.0, 1.5, length(eye.xz) / max(r0, 0.05))) * (1.0 - smoothstep(head.x - 4.0, head.x, eye.y));
	float qa = dot(d.xz, d.xz) - g * g * d.y * d.y;
	float qb = dot(eye.xz, d.xz) - r0 * g * d.y;
	float qc = dot(eye.xz, eye.xz) - r0 * r0;
	float di = qb * qb - qa * qc;
	if (qa > 1e-6) {
		if (di <= 0.0) {
			discard;
		}
		di = sqrt(di);
		t0 = max(t0, (-qb - di) / qa);
		t1 = min(t1, (-qb + di) / qa);
	} else if (qa < -1e-6 && di > 0.0) {      // (steeper than its side: it goes in by the side and out by an end, or the other way about)
		di = sqrt(di);
		float a = (-qb + di) / qa;
		float b = (-qb - di) / qa;
		if (d.y > 0.0) { t0 = max(t0, max(a, b)); } else { t1 = min(t1, min(a, b) > 0.0 ? min(a, b) : max(a, b)); }
	}
	float sum = 0.0;
	if (t1 > t0) {
		const int N = 24;
		float dt = (t1 - t0) / float(N);
		for (int j = 0; j < N; j++) {
			vec3 q = eye + d * (t0 + (float(j) + 0.5) * dt);
			float r = max(foot.y + g * (q.y - foot.x), 0.05);
			vec2 u = q.xz / r;
			float l = length(u);
			float up = clamp((q.y - foot.x) / (head.x - foot.x), 0.0, 1.0);
			float soft = edge * (1.6 - up);                                 // (the sun is no point: its light has softer edges the farther it has come)
			float m = smoothstep(1.0, 1.0 - soft, l) * mix(1.0, smoothstep(hollow - soft * 0.5, hollow + soft * 0.5, l), 0.35 + 0.65 * up);
			float a = atan(u.x, u.y) / 6.2831853 * spokes;
			float s = l * sin(abs(fract(a + 0.5) - 0.5) * 6.2831853 / spokes);
			m *= 1.0 - bars * (0.35 + 0.65 * up) * (1.0 - smoothstep(bar * (1.0 - 0.6 * (1.0 - up)), bar * 1.4 + soft * 0.45, s));
			m *= 1.0 - streak + 2.0 * streak * vn(vec3(u * 6.0, 3.0));
			m *= 1.0 - dust + 2.0 * dust * vn(q * vec3(0.33, 0.16, 0.33) + vec3(0.02, 0.06, -0.015) * TIME);
			sum += m * pow(foot.y / r, pw);
		}
		float mu = d.y;
		sum *= dt * (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
	}
	ALBEDO = col * (1.0 - exp(-k * sum * (drawn ? 1.6 : mix(1.0, inside, within))));
}
