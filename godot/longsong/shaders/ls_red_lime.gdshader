shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE RED STAIR'S WALLS (ls_z_red.gd): lime with iron earth in it, laid on by the storey and never renewed. As high as a shoulder a dark, burnished stripe goes up it beside the steps:
// nobody painted that. It follows whatever one walks on: along the east wall the flight, on the others a landing. Under each window rain has come in and gone down it, pale.
// `o`: the stair's own origin in the world; the flight goes up north (-z) from `z0` to `z1`, `half` high, twice to a storey.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.6;
uniform vec3 tint = vec3(1.0);
uniform float sat = 0.6;
uniform float nscale = 0.6;
uniform float knee = 0.20;      // what is paler than this (the ground showing through the wash) is held back
uniform vec3 o = vec3(0.0, 40.0, 118.0);
uniform vec4 flight = vec4(9.9, 2.7, 4.5, 0.0);      // z0, z1, half, (w 1: there is no stair: only the shoulder over the floor)
uniform float shoulders = 1.0;
uniform float east = 20.5;
uniform vec3 stone = vec3(0.30, 0.26, 0.22);
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 q = wp / tile;
	vec3 a = texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy).rgb * w.z;
	float r0 = texture(rgh, q.zy).r * w.x + texture(rgh, q.xz).r * w.y + texture(rgh, q.xy).r * w.z;
	vec2 bx = texture(nrm, q.zy).xy * 2.0 - 1.0;
	vec2 by = texture(nrm, q.xz).xy * 2.0 - 1.0;
	vec2 bz = texture(nrm, q.xy).xy * 2.0 - 1.0;
	vec3 bend = vec3(0.0, bx.y, bx.x) * w.x + vec3(by.x, 0.0, by.y) * w.y + vec3(bz.x, bz.y, 0.0) * w.z;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(vec3(l), a, sat) * tint * mix(1.0, min(1.0, knee / max(l, 1e-3)), 0.55);
	vec3 p = wp - o;
	float along = abs(n.x) > abs(n.z) ? p.z : p.x;
	// a day's work of the plasterer's stands beside the next: each a shade of its own
	float lift = floor(p.y / 1.5 + 0.35 * vn(vec2(along * 0.5, 3.0)));
	a *= 0.88 + 0.24 * h1(vec2(lift, floor(along / 2.6 + 0.5 * h1(vec2(lift, 7.0)))));
	a *= 0.80 + 0.40 * vn(vec2(along * 0.45, p.y * 0.3)) + 0.12 * (vn(vec2(along * 2.4, p.y * 1.7)) - 0.5);
	float ro = clamp(r0 * 0.7 + 0.28, 0.3, 1.0);
	// how high over what one walks on
	float s = flight.z * 2.0;
	float under = flight.w > 0.5 ? 0.0 : floor((p.y + 0.02) / s) * s;
	float y = p.y - under;
	if (flight.w < 0.5) {
		if (abs(n.x) > 0.7 && p.x > east - 0.4) {
			float e = clamp((flight.x - p.z) / (flight.x - flight.y), 0.0, 1.0) * flight.z;
			y = p.y - (floor((p.y - e) / s) * s + e);
		} else if (n.z > 0.7) {
			y = mod(p.y - flight.z, s);
		}
	}
	float wob = 0.05 * sin(along * 1.7) + 0.05 * (vn(vec2(along * 1.3, 5.0)) - 0.5);
	float sh = smoothstep(1.02, 1.20, y + wob) * smoothstep(1.62, 1.40, y + wob) * (0.62 + 0.38 * vn(vec2(along * 3.1, p.y * 2.3))) * shoulders * (1.0 - w.y);
	a = mix(a, a * vec3(0.40, 0.36, 0.36), sh * 0.85);
	ro = mix(ro, 0.34, sh * 0.85);
	float foot = smoothstep(0.30, 0.02, y) * 0.5;
	a = mix(a, a * 0.55, foot);
	ALBEDO = a;
	ROUGHNESS = ro;
	SPECULAR = 0.35;
	vec3 N = normalize(n + bend * nscale * mix(1.0, 0.35, sh) * vec3(1.0, -1.0, 1.0));
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
