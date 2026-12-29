shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_test_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// THE SPOKES IN THE AIR. A flame stands behind a great wheel, and the wheel turns: what one sees of its light in the air of the hall is eight wedges with nine
// bars of dark between them, going round. The fog's cells are a metre wide at such a distance and would show brown soup; so it is worked out here, as sn_shaft
// does it for windows. A point of the air is lit if the line from it to the flame passes through the wheel's plane where there is no wood: hub, eight spokes,
// the sword, the rim. The line of sight is walked in steps that lie closer the nearer they come to the flame.
// The mesh is the hall's box, in the hall's axes; the wheel stands in a plane of equal z, and the hall is on its +z side.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 fire;
uniform vec3 hub;
uniform float rad = 2.7;
uniform float turn = 0.0;          // how far it has turned: the wheel's own `up` leans to the left of it, as seen from the hall
uniform float flame = 0.05;        // how wide the flame is: how soft the edges
uniform float nave = 0.125;        // the wheel, in measures of its rim: the hub, half a spoke, half the sword and how far out it reaches, where the rim begins
uniform float spoke = 0.045;
uniform float iron = 0.040;
uniform float point = 1.27;
uniform float rim = 0.80;
uniform vec3 lo = vec3(-1.0);
uniform vec3 hi = vec3(1.0);
uniform vec3 col = vec3(1.0, 0.80, 0.50);
uniform float k = 0.01;            // light a metre of it sends one's way, at `ref` metres from the flame
uniform float ref = 8.0;
uniform float fall = 1.15;         // how fast it gets less with the way from the flame
uniform float fwd = 0.40;
uniform float dust = 0.45;
uniform vec4 post[4];              // columns, on both sides alike: x, z, half their width
const int N = 40;
varying vec3 lp;
varying flat vec3 cam;
varying flat vec3 way;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// how much of the flame one sees through the wheel at p (its own axes, the rim at 1), a flame that looks s wide there
float open(vec2 p, float s) {
	float r = length(p);
	float m = smoothstep(-s, s, r - nave);
	m *= 1.0 - smoothstep(-s, s, r - rim) * (1.0 - smoothstep(-s, s, r - 1.0));
	// the eight, each at the middle of its eighth
	float a = atan(p.y, p.x) / 0.7853982;
	float f = (fract(a) - 0.5) * 0.7853982;
	float blade = smoothstep(-s, s, abs(r * sin(f)) - spoke);
	m *= mix(blade, 1.0, step(rim, r));
	// the ninth, along its own upright
	float sw = smoothstep(-s, s, abs(p.x) - iron);
	return m * mix(sw, 1.0, smoothstep(point - 0.03, point + 0.03, abs(p.y)));
}

void vertex() {
	lp = VERTEX;
	mat4 inv = inverse(MODEL_MATRIX);
	cam = (inv * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	way = mat3(inv) * (-INV_VIEW_MATRIX[2].xyz);
}

void fragment() {
	bool drawn = abs(PROJECTION_MATRIX[1][1]) > 40.0;      // (a drawing's camera, kilometres off: from the plane of the cut on. See sn_shaft)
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
		float c = cos(turn);
		float s = sin(turn);
		// steps of equal angle as the flame sees them
		float mid = dot(fire - eye, d);
		float off = max(length(eye + d * mid - fire), 0.6);
		float g0 = atan((t0 - mid) / off);
		float g1 = atan((t1 - mid) / off);
		float dg = (g1 - g0) / float(N);
		float jit = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
		for (int j = 0; j < N; j++) {
			float t = off * tan(g0 + (float(j) + 0.15 + 0.7 * jit) * dg);
			vec3 p = eye + d * (mid + t);
			vec3 l = p - fire;
			float w = (hub.z - fire.z) / l.z;
			if (w <= 0.0 || w >= 1.0) {
				continue;
			}
			vec2 q = (fire.xy + l.xy * w - hub.xy) / rad;
			q = vec2(c * q.x + s * q.y, -s * q.x + c * q.y);
			float r = length(l);
			float m = open(q, flame * (1.0 - w) / rad + 0.002);
			for (int i = 0; i < 4; i++) {      // what the columns keep from it
				vec2 u = vec2(post[i].x, post[i].y) - vec2(fire.x, fire.z);
				vec2 e = vec2(abs(l.x), l.z);
				float al = dot(u, e) / dot(e, e);
				float side = abs(u.x * e.y - u.y * e.x) / length(e);
				m *= al < 1.0 && al > 0.0 ? smoothstep(post[i].z - 0.06, post[i].z + 0.06, side) : 1.0;
			}
			float mu = -dot(l, d) / r;
			float lobe = (1.0 - fwd * fwd) / pow(1.0 + fwd * fwd - 2.0 * fwd * mu, 1.5);
			float air = 1.0 - dust + 2.0 * dust * vn(p * 0.8 + vec3(0.05, -0.04, 0.09) * TIME);
			sum += m * lobe * air * pow(ref / r, fall) * (off * off + t * t) / off * dg;
		}
	}
	ALBEDO = col * k * sum * (drawn ? 1.5 : 1.0);
}
