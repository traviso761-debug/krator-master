shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// TWENTY ROUND WINDOWS IN A SAW-TOOTHED ROOF, AND WHAT COMES IN BY THEM (ls_z_restore.gd). Each stands upright in the glass of its tooth and has the Order's wheel in it, so the
// day hangs in the hall as twenty slanting shafts, each with eight thin walls of shadow. Worked out and not marched: seen from a point, the sun is in window (i, j) if the line to it
// goes through that circle, and along a line of sight that is what lies between the two roots of a square. Then a few looks at the dust, at the spokes, and at whether the tooth
// before stands in the sun's way.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 roof = vec4(6.05, 2.72, 4.35, -16.4);      // the eaves, how high a shell stands over them, from tooth to tooth, where the first one stands (z)
uniform vec4 bays = vec4(-27.0, 6.0, 2.85, 5.0);        // the first bay's middle (x), from bay to bay, half a shell's breadth, how many
uniform vec2 eye_at = vec2(1.16, 0.74);                 // a window's middle over the eaves, its radius
uniform int teeth = 4;
uniform vec3 lo = vec3(-1.0);
uniform vec3 hi = vec3(1.0);
uniform vec3 sun = vec3(0.0, 60.0, -130.0);
uniform vec3 col = vec3(1.0, 0.80, 0.50);
uniform float k = 0.003;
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

vec2 roots(float a, float b, float c) {
	a = abs(a) < 1e-12 ? 1e-12 : a;
	float d = b * b - 4.0 * a * c;
	if (d <= 0.0) { return vec2(1e6, -1e6); }
	float q = -0.5 * (b + (b < 0.0 ? -1.0 : 1.0) * sqrt(d));
	vec2 r = clamp(vec2(q / a, c / (abs(q) < 1e-12 ? 1e-12 : q)), vec2(-1e6), vec2(1e6));
	return r.x < r.y ? r : r.yx;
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
	vec3 s = normalize(sun - vec3(0.5 * (lo.x + hi.x), roof.x, 0.5 * (lo.z + hi.z)));
	float mu = dot(d, s);
	float lobe = (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
	if (t1 > t0 && s.z < -0.03 && s.y > 0.01) {
		float g = 1.0 / s.z;
		for (int j = 0; j < teeth; j++) {
			float zj = roof.w + roof.z * float(j);
			float u0 = (zj - eye.z) * g;
			float u1 = -d.z * g;
			vec2 q0 = eye.xy + s.xy * u0;
			vec2 q1 = d.xy + s.xy * u1;
			// only to the south of it
			float at = (zj - eye.z) / d.z;
			float a0 = d.z > 0.0 ? max(t0, at) : t0;
			float a1 = d.z > 0.0 ? t1 : min(t1, at);
			if (a1 <= a0) { continue; }
			for (int i = 0; i < int(bays.w); i++) {
				vec2 c = vec2(bays.x + bays.y * float(i), roof.x + eye_at.x);
				vec2 p0 = q0 - c;
				vec2 r = roots(dot(q1, q1), 2.0 * dot(p0, q1), dot(p0, p0) - eye_at.y * eye_at.y);
				float b0 = max(a0, r.x);
				float b1 = min(a1, r.y);
				if (b1 <= b0 + 1e-3) { continue; }
				float dt = (b1 - b0) / 6.0;
				float got = 0.0;
				for (int n = 0; n < 6; n++) {
					float t = b0 + (float(n) + 0.5) * dt;
					vec3 p = eye + d * t;
					vec2 q = p0 + q1 * t;
					float w = max(p.z - zj, 0.0) * -g;
					float soft = 0.02 + 0.0047 * w;
					float ql = length(q);
					float an = atan(q.y, q.x) / 6.2831853 * 8.0;
					float sp = abs(fract(an + 0.5) - 0.5) / 8.0 * 6.2831853 * ql;
					float m = smoothstep(0.045 - soft, 0.045 + soft, sp) * smoothstep(0.15 - soft, 0.15 + soft, ql) * (1.0 - smoothstep(eye_at.y - soft, eye_at.y + soft, ql));
					if (j > 0) {      // (the back of the tooth before, whose ridge stands one tooth to the north)
						vec2 o = c + q + s.xy * (-roof.z * g);
						float x = (fract((o.x - bays.x) / bays.y + 0.5) - 0.5) * bays.y / bays.z;
						m *= smoothstep(-0.05, 0.05, o.y - (roof.x + 0.12 + roof.y * max(1.0 - x * x, 0.0)));
					}
					got += m * (1.0 - dust + 2.0 * dust * vn(p * 1.1 + vec3(0.05, -0.03, 0.04) * TIME));
				}
				sum += got * dt * lobe;
			}
		}
	}
	ALBEDO = col * k * sum * (drawn ? 1.5 : 1.0);
}
