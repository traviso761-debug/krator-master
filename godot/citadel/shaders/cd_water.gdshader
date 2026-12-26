shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WATER IN STONE: still in a pool, running in a channel, breaking over a carved chute. Opaque, so that the screen's reflections are drawn on it;
// what one sees through it (the bed, `see`) is drawn in it, bent by its ripples and lit by them. UV in metres (a level face: the plan's x and z);
// flow: metres a second along those axes. foam: how much of it is broken.
uniform sampler2D bed : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 bed_size = vec2(1.2);
uniform vec3 bed_tint = vec3(1.0);
uniform vec3 body = vec3(0.004, 0.030, 0.032);
uniform float see = 0.55;
uniform vec2 flow = vec2(0.0);
uniform float rip = 0.05;
uniform float scale = 1.6;
uniform float foam = 0.0;
uniform float rough = 0.03;
uniform float caustic = 0.6;
uniform float depth = 0.0;              // how far down the bed is seen to lie; then `bed` is one picture of bed_size from UV 0, and what is past its edge is the pool's side
uniform float scales = 0.0;             // a chute carved in scales, a hand wide: how white the water breaks on their lips (it runs along +V)
global uniform vec3 cd_sun;             // the sun's light as it lies on the grounds (0 at night)
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float field(vec2 p, vec2 dir, float run) {
	float t = TIME;
	vec2 a = vec2(dot(p, vec2(-dir.y, dir.x)), dot(p, dir));      // across, along
	vec2 s = mix(vec2(1.0), vec2(1.7, 0.55), min(run, 1.0));      // (running water is drawn out)
	vec2 q = a * scale * s;
	float v = run * scale * s.y;
	float h = gn(q - vec2(-0.06, v * 0.9) * t) + 0.5 * gn(q * 2.3 + 7.0 - vec2(0.10, v * 2.3) * t) + 0.25 * gn(q * 5.1 + 3.0 - vec2(-0.14, v * 5.1 * 1.1) * t);
	return h + (1.0 - min(run, 1.0)) * 0.4 * gn(p.yx * scale * 1.3 + vec2(0.11, -0.07) * t);
}

void fragment() {
	float run = length(flow);
	vec2 dir = run > 0.001 ? flow / run : vec2(0.0, 1.0);
	vec2 p = UV;
	float e = 0.03;
	float h = field(p, dir, run);
	vec2 g = vec2(field(p + vec2(e, 0.0), dir, run) - h, field(p + vec2(0.0, e), dir, run) - h) / e;
	float far = clamp(length(CAMERA_POSITION_WORLD - wp) / 70.0, 0.0, 1.0);
	float blur = max(length(dFdx(p)), length(dFdy(p))) * scale;      // (ripples smaller than a dot of the picture are only a sheen and a mean white)
	float fine = 1.0 - smoothstep(0.30, 1.10, blur);
	NORMAL_MAP = vec3(clamp(0.5 - g * rip * (1.0 - 0.7 * far) * mix(0.12, 1.0, fine), 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	vec2 b = p + g * rip * 0.9;
	if (depth > 0.0) {
		vec3 r = refract(normalize(wp - CAMERA_POSITION_WORLD), vec3(0.0, 1.0, 0.0), 0.75);
		b += r.xz / max(-r.y, 0.2) * depth + g * rip * depth;
	}
	b /= bed_size;
	vec3 under = (depth > 0.0 ? texture(bed, clamp(b, 0.0, 1.0)).rgb : texture(bed, b).rgb) * bed_tint;
	if (depth > 0.0) {
		vec2 o = max(abs(b - 0.5) - 0.5, 0.0) * bed_size;
		under = mix(under, vec3(0.006, 0.040, 0.075), smoothstep(0.0, 0.03, max(o.x, o.y)));
	}
	float c1 = gn(p * 3.1 + g * 0.25 + vec2(TIME * 0.31, -TIME * 0.23) - dir * run * TIME * 1.2);
	float c2 = gn(p * 3.7 - g * 0.22 - vec2(TIME * 0.27, TIME * 0.19) - dir * run * TIME * 1.2);
	float ca = pow(1.0 - min(1.0, abs(c1 + c2) * 1.9), 5.0);
	under *= 0.55 + caustic * ca * 2.4 * clamp(dot(cd_sun, vec3(0.4)), 0.0, 1.0);
	float white = foam > 0.0 ? smoothstep(0.62 - foam * 0.9, 0.95 - foam * 0.35, 0.5 + 0.7 * h + 0.25 * gn(p * vec2(14.0, 9.0) - dir * run * TIME * 9.0)) : 0.0;
	white = mix(foam * 0.42, white, fine);
	if (scales > 0.0) {
		vec2 q = p / vec2(0.40, 0.29) + g * rip * 0.35;
		float lip = 0.0;
		for (int j = 0; j < 2; j++) {      // (each scale hangs from the row above it: an arc whose foot is its lip)
			float row = floor(q.y) - float(j);
			vec2 f = vec2(fract(q.x + 0.5 * mod(row, 2.0)) - 0.5, (q.y - row) * 0.60);
			float r = length(f);
			lip = max(lip, smoothstep(0.36, 0.49, r) * (1.0 - smoothstep(0.50, 0.60, r)) * step(0.0, 0.56 - r));
		}
		white = max(white, scales * lip * smoothstep(-0.75, 0.35, h + 0.35 * gn(p * vec2(6.0, 3.0) - dir * run * TIME * 4.0)));
		white = mix(white, 0.42 * scales, smoothstep(0.35, 0.9, far));
	}
	ALBEDO = mix(mix(body, under, see), vec3(0.78, 0.84, 0.84), white);
	ROUGHNESS = mix(rough, 0.55, white);
	SPECULAR = 0.26;      // (water gives back two parts in a hundred, looked at squarely)
	METALLIC = 0.0;
}
