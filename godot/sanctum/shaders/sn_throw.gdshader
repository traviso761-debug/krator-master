shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A SHADOW THEATRE'S LIGHT, as one sees it in the air: from a point of fire to the stone it falls on, with the figure that stands in it cut out
// of it, so that the lamp, the doll and the giant are one thing from wherever one comes in. The figure is the stone's own (sn_onyx.gdshader
// `giant`, line for line), and it bows with it. The mesh is the pyramid from the lamp (0, 0, 0) to the opening in the wall at z = deep.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float deep = 5.35;              // from the lamp to the stone
uniform vec2 size = vec2(18.0, 17.4);   // the stone: how wide and how high ...
uniform float sill = 0.34;              // ... and how far over the lamp its foot is
uniform float rise = 5.6;               // how much of its height is the arch
uniform float fig_h = 17.2;
uniform float fig_z = 0.40;             // where the figure stands, from the lamp
uniform float mag = 3.25;
uniform float nod = 0.0;
uniform vec3 col = vec3(1.0, 0.68, 0.33);
uniform float k = 0.42;                 // how much of it a metre of this air sends one's way, a metre from the lamp
uniform float dust = 0.45;
varying vec3 lp;
varying flat vec3 cam;
varying flat vec3 way;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
float box(vec2 p, vec2 b, float r) { vec2 d = abs(p) - b + r; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r; }
float ell(vec2 p, vec2 r) { float q = length(p / r); return (q - 1.0) * min(r.x, r.y); }
float smin(float a, float b, float q) { float h = clamp(0.5 + 0.5 * (b - a) / q, 0.0, 1.0); return mix(b, a, h) - q * h * (1.0 - h); }
float giant(vec2 p) {
	vec2 q = vec2(abs(p.x), p.y);
	float d = ell(q - vec2(0.0, 0.700), vec2(0.082, 0.112));
	d = min(d, box(q - vec2(0.0, 0.822), vec2(0.092, 0.030), 0.003));
	d = min(d, box(q - vec2(0.0, 0.876), vec2(0.066, 0.030), 0.003));
	d = min(d, box(q - vec2(0.0, 0.940), vec2(0.036, 0.042), 0.003));
	d = min(d, box(q - vec2(0.108, 0.725), vec2(0.016, 0.105), 0.005));
	d = min(d, box(q - vec2(0.0, 0.548), vec2(0.088, 0.018), 0.004));
	d = smin(d, ell(q - vec2(0.135, 0.455), vec2(0.125, 0.075)), 0.045);
	d = smin(d, box(q - vec2(0.0, 0.33), vec2(0.150, 0.17), 0.04), 0.05);
	d = smin(d, box(q - vec2(0.232, 0.345), vec2(0.040, 0.125), 0.03), 0.03);
	d = min(d, box(q - vec2(0.262, 0.105), vec2(0.040, 0.118), 0.003));
	d = min(d, box(q - vec2(0.262, 0.236), vec2(0.052, 0.016), 0.003));
	d = min(d, box(q - vec2(0.0, 0.085), vec2(0.190, 0.13), 0.02));
	return d;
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
	// between the lamp's plane and the stone, and inside the four sides of the pyramid
	float a = (0.02 - eye.z) / d.z;
	float b = (deep - eye.z) / d.z;
	float t0 = max(min(a, b), 0.0);
	float t1 = min(max(a, b), stop);
	vec4 n0 = vec4(-1.0, 0.0, size.x * 0.5 / deep, 0.0);
	for (int j = 0; j < 4; j++) {
		vec3 n = j == 0 ? vec3(-1.0, 0.0, n0.z) : (j == 1 ? vec3(1.0, 0.0, n0.z) : (j == 2 ? vec3(0.0, -1.0, (sill + size.y) / deep) : vec3(0.0, 1.0, -sill / deep)));
		float e = dot(eye, n);
		float s = dot(d, n);
		if (abs(s) < 1e-6) {
			if (e < 0.0) t1 = -1.0;
		} else if (s > 0.0) {
			t0 = max(t0, -e / s);
		} else {
			t1 = min(t1, -e / s);
		}
	}
	float sum = 0.0;
	if (t1 > t0) {
		// most of it lies near the lamp: the steps are even in the angle one turns there, and not along the line
		const int N = 22;
		float tc = -dot(eye, d);
		float h = max(length(eye + d * tc), 0.012);
		float a0 = atan((t0 - tc) / h);
		float a1 = atan((t1 - tc) / h);
		float sway = sin(TIME * 0.31) * 0.006 + sin(TIME * 0.83) * 0.002;
		for (int j = 0; j < N; j++) {
			float t = tc + h * tan(mix(a0, a1, (float(j) + 0.5) / float(N)));
			vec3 q = eye + d * t;
			vec2 p = q.xy * deep / max(q.z, 0.001);
			p.y -= sill;                                                                       // where on the stone this light is going
			float u = clamp((p.y - (size.y - rise)) / rise, 0.0, 1.0);
			float hw = size.x * 0.5 * sqrt(max(0.0, 1.0 - pow(u, 1.35)));
			float m = smoothstep(-0.02, 0.5, min(hw - abs(p.x), min(p.y, size.y - p.y)));
			if (q.z > fig_z) {
				vec2 g = p / fig_h;
				g.x -= sway * smoothstep(0.1, 0.9, g.y);
				if (nod > 0.0) {
					float y = g.y / max(0.2, cos(nod) - g.y * mag * sin(nod));
					g = vec2(g.x * (1.0 + y * mag * sin(nod)), y);
				}
				m *= mix(0.05, 1.0, smoothstep(-0.008, 0.008, giant(g)));
			}
			m *= 1.0 - dust + 2.0 * dust * vn(q * 1.7 + vec3(0.05, 0.09, -0.04) * TIME);
			float mu = dot(d, normalize(q));                                                   // looking along it one sees little of it: from the side, more
			m *= mix(1.0, 0.10, smoothstep(0.35, 0.95, mu));
			m *= sqrt(1.0 + length(q));                                                        // (a little is lost of what it loses by going)
			sum += m;
		}
		sum *= (a1 - a0) / float(N) / h;
	}
	float fire = 1.0 + 0.035 * sin(TIME * 1.7) + 0.02 * sin(TIME * 4.3 + 1.0);
	ALBEDO = col * (1.0 - exp(-k * fire * sum * (drawn ? 2.0 : 1.0)));
}
