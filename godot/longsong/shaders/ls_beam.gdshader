shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// (sanctum/shaders/sn_shaft.gdshader, and one thing more: a head of no steps is a parabola, which is what this house's windows have, and `net` is what a lattice in
// the opening leaves of the light.)
// THE SUN IN THE AIR OF A ROOM: what one sees of the light between the windows and the floor. It is worked out, not marched through a
// shadow map: a point of the air is lit if the line from it to the sun goes out through one of the windows, on both faces of the wall,
// so each line of sight is followed only where it is inside a window's own prism of light. No grain, no steps; it ends at the first
// solid thing, at the room's walls, and (keep) at a screen that stands across the room.
// The mesh is the room's box; its axes are the windows' own: x along their wall, y up, z out toward the sun, 0 on the wall's inner face.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform int count = 1;
uniform vec4 win[8];       // where its middle is, half its width, its sill, its crown
uniform vec4 more[8];      // how much of its height is the stepped head, in how many steps; between which x its light is let be
uniform vec3 sun = vec3(0.0, 60.0, 130.0);
uniform vec3 lo = vec3(-1.0);
uniform vec3 hi = vec3(1.0);
uniform float thick = 1.0;      // the wall
uniform float net = 1.0;
uniform float open = 1.0;       // how far its shutters are
uniform vec3 col = vec3(1.0, 0.80, 0.50);
uniform float k = 0.1;          // light a metre of it sends one's way
uniform float fwd = 0.35;       // how much more of it when one looks toward the sun
uniform float dust = 0.55;
uniform float glass = 1.0;      // how much of it is left in front of what lies outside the windows
varying vec3 lp;
varying flat vec3 cam;
varying flat vec3 way;          // where the camera looks

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// how much of the sun's disc comes through window i at p of its wall, for a point that sees the disc `soft` wide there
float through(int i, vec2 p, float soft) {
	float r = (p.y - win[i].w + more[i].x) / max(more[i].x, 0.001);
	float h = win[i].y * open * (r <= 0.0 ? 1.0 : (more[i].y > 0.0 ? 1.0 - (floor(min(r, 0.999) * more[i].y) + 1.0) / (more[i].y + 1.0) : sqrt(max(1.0 - r, 0.0))));
	float a = abs(p.x - win[i].x);
	return smoothstep(-soft, soft, h - a) * min(1.0, h / soft) * smoothstep(-soft, soft, p.y - win[i].z) * smoothstep(-soft, soft, win[i].w - p.y);
}

void vertex() {
	lp = VERTEX;
	mat4 inv = inverse(MODEL_MATRIX);
	cam = (inv * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	way = mat3(inv) * (-INV_VIEW_MATRIX[2].xyz);
}

void fragment() {
	// a drawing's camera stands kilometres off and looks through a gap: there the light counts from the plane of the cut on, and half as much
	// again, for in a section it is part of the drawing. (abs: the engine turns the picture over for Vulkan, and the number is negative)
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
	if (t1 > t0) {
		for (int i = 0; i < count; i++) {
			vec3 s = normalize(sun - vec3(win[i].x, 0.5 * (win[i].z + win[i].w), 0.0));
			vec2 lean = s.xy / s.z;
			// where the light of the point eye + d t comes through the wall's inner face: a line in the wall
			vec2 p0 = eye.xy - lean * eye.z;
			vec2 dp = d.xy - lean * d.z;
			dp += vec2(lessThan(abs(dp), vec2(1e-5))) * 1e-5;
			const float M = 0.12;
			vec2 q0 = (vec2(win[i].x - win[i].y * open - M, win[i].z - M) - p0) / dp;
			vec2 q1 = (vec2(win[i].x + win[i].y * open + M, win[i].w + M) - p0) / dp;
			vec2 e0 = min(q0, q1);
			vec2 e1 = max(q0, q1);
			float k0 = (more[i].z - eye.x) / d.x;
			float k1 = (more[i].w - eye.x) / d.x;
			float ta = max(max(t0, min(k0, k1)), max(e0.x, e0.y));
			float tb = min(min(t1, max(k0, k1)), min(e1.x, e1.y));
			if (tb <= ta) {
				continue;
			}
			float dt = (tb - ta) / 10.0;
			float mu = dot(d, s);
			float lobe = (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
			float got = 0.0;
			for (int j = 0; j < 10; j++) {
				vec3 q = eye + d * (ta + (float(j) + 0.5) * dt);
				float w = max(-q.z, 0.0) / s.z;
				vec2 p = q.xy + s.xy * w;
				float soft = 0.006 + 0.0047 * w;
				float m = through(i, p, soft) * through(i, p + lean * thick, soft + 0.0047 * thick);
				got += m * (1.0 - dust + 2.0 * dust * vn(q * 1.1 + vec3(0.05, -0.03, 0.04) * TIME));
			}
			sum += got * dt * lobe;
		}
	}
	// The sky behind a window is drawn darker than an eye used to the room would see it, or it would be white. The haze in front of it has to
	// be as much darker, or it lies over the blue like milk
	sum *= (eye + d * stop).z > thick + 0.5 ? glass : 1.0;
	ALBEDO = col * k * net * sum * (drawn ? 1.5 : 1.0);
}
