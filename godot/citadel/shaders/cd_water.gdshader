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
uniform vec2 torrent = vec2(0.0);       // ... so steep that it comes down in rolling fronts, throws waves across itself and is white along its walls: how white, and how broad the chute is
global uniform vec3 cd_sun;             // the sun's light as it lies on the grounds (0 at night)
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
// what light the ripples gather on the bed: seven waves cross; a point of the bed is looked up on the surface (two steps), and there the light is drawn together or spread by
// the surface's own bend. 1 on the whole; where crests lean on it, up to five
const vec4 WAVE[7] = vec4[7](vec4(0.955, 0.296, 2.9, 0.9), vec4(0.315, 0.949, 3.7, -1.1), vec4(-0.588, 0.809, 4.6, 1.3), vec4(-0.978, 0.208, 5.9, -1.5), vec4(0.707, -0.707, 7.3, 1.8), vec4(-0.407, -0.914, 9.1, 2.1), vec4(0.867, 0.498, 12.3, -2.6));
const float BEND = 0.30;
float gathered(vec2 q) {
	q += 0.45 * vec2(gn(q * 0.31 + 3.1), gn(q * 0.31 + 17.7));      // (seven waves alone would be a woven pattern)
	vec2 s = q;
	for (int n = 0; n < 2; n++) {
		vec2 g = vec2(0.0);
		for (int i = 0; i < 7; i++) g += WAVE[i].xy * (BEND / WAVE[i].z) * sin(dot(WAVE[i].xy, s) * WAVE[i].z + WAVE[i].w * TIME);
		s = q + g;
	}
	float a = 1.0, d = 1.0, b = 0.0;
	for (int i = 0; i < 7; i++) {
		float c = BEND * cos(dot(WAVE[i].xy, s) * WAVE[i].z + WAVE[i].w * TIME);
		a -= c * WAVE[i].x * WAVE[i].x;
		d -= c * WAVE[i].y * WAVE[i].y;
		b -= c * WAVE[i].x * WAVE[i].y;
	}
	return 1.0 / max(abs(a * d - b * b), 0.20);
}
// the slope of the same seven waves, where one looks at them: their crests are what one sees run over a pool
vec2 crest(vec2 q) {
	q += 0.45 * vec2(gn(q * 0.31 + 3.1), gn(q * 0.31 + 17.7));
	vec2 g = vec2(0.0);
	for (int i = 0; i < 7; i++) g += WAVE[i].xy * cos(dot(WAVE[i].xy, q) * WAVE[i].z + WAVE[i].w * TIME);
	return g * 0.46;
}
// how high the water stands. x: its long waves only, y: with the shorter on them
vec2 field(vec2 p, vec2 dir, float run) {
	float t = TIME;
	vec2 a = vec2(dot(p, vec2(-dir.y, dir.x)), dot(p, dir));      // across, along
	vec2 s = mix(vec2(1.0), vec2(1.7, 0.55), min(run, 1.0));      // (running water is drawn out)
	vec2 q = a * scale * s;
	float v = run * scale * s.y;
	float long_ = gn(q - vec2(-0.06, v * 0.9) * t) + (1.0 - min(run, 1.0)) * 0.4 * gn(p.yx * scale * 1.3 + vec2(0.11, -0.07) * t);
	float mid = 0.5 * gn(q * 2.3 + 7.0 - vec2(0.10, v * 2.3) * t);
	return vec2(long_ + 0.25 * mid, long_ + mid);
}
// ... and the small ones on their backs, a hand and a finger long: they break the light of the sky into sparks
float small_(vec2 p, vec2 dir, float run) {
	vec2 q = p * scale - dir * run * scale * TIME * 1.15;
	return (0.35 + 0.65 * min(run, 1.0)) * (0.085 * gn(q * 10.7 + vec2(0.23, -0.31) * TIME) + 0.034 * gn(q.yx * 23.9 + vec2(-0.47, 0.38) * TIME));
}

void fragment() {
	float run = length(flow);
	vec2 dir = run > 0.001 ? flow / run : vec2(0.0, 1.0);
	vec2 p = UV;
	float e = 0.03;
	vec2 h0 = field(p, dir, run);
	vec2 hx = (field(p + vec2(e, 0.0), dir, run) - h0) / e;
	vec2 hz = (field(p + vec2(0.0, e), dir, run) - h0) / e;
	float h = h0.y;
	vec2 g = vec2(hx.x, hz.x);      // (what lies on the bed is moved by the long waves only: by all of them a pattern would come apart into camouflage)
	vec2 across = vec2(-dir.y, dir.x);
	vec2 draw = mix(vec2(1.0), vec2(1.35, 0.70), min(run, 1.0));
	float net = 2.4 + 1.1 * scale;      // (the meshes of the light on the bed are a hand to two hands wide)
	vec2 lane = p - dir * run * TIME * 0.8;
	lane = vec2(dot(lane, across), dot(lane, dir)) * draw * net;
	float far = clamp(length(CAMERA_POSITION_WORLD - wp) / 70.0, 0.0, 1.0);
	float blur = max(length(dFdx(p)), length(dFdy(p))) * scale;      // (ripples smaller than a dot of the picture are only a sheen and a mean white)
	float fine = 1.0 - smoothstep(0.30, 1.10, blur);
	float finest = 1.0 - smoothstep(0.010, 0.040, blur);
	vec2 c = crest(lane) * draw;
	vec2 gs = 0.55 * vec2(hx.y, hz.y) + 0.60 * scale * (across * c.x + dir * c.y);      // (the light of the sky breaks on all of them, and on the small ones)
	if (finest > 0.0) {
		float e2 = 0.006;
		float s0 = small_(p, dir, run);
		gs += finest * vec2(small_(p + vec2(e2, 0.0), dir, run) - s0, small_(p + vec2(0.0, e2), dir, run) - s0) / e2;
	}
	NORMAL_MAP = vec3(clamp(0.5 - gs * rip * (1.0 - 0.7 * far) * mix(0.12, 1.0, fine), 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	vec2 b = p + g * rip * 0.75;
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
	if (caustic > 0.0) {
		float lit = mix(1.0, gathered(lane), 1.0 - smoothstep(0.10, 0.42, blur * net / scale));
		under *= 0.72 * (1.0 + caustic * 1.15 * clamp(dot(cd_sun, vec3(0.4)), 0.0, 1.0) * (lit - 1.0));
	} else {
		under *= 0.62;
	}
	under *= min(1.0, 0.92 / max(max(under.r, under.g), max(under.b, 1e-4)));      // (a white bed under gathered light is white, and no more)
	float white = 0.0;
	if (foam > 0.0) {      // broken water: close where it is thick, lace along its edges
		white = smoothstep(0.62 - foam * 0.9, 0.95 - foam * 0.35, 0.5 + 0.7 * h + 0.25 * gn(p * vec2(14.0, 9.0) - dir * run * TIME * 9.0));
		vec2 r = (p - dir * run * TIME) * 27.0;
		float lace = 1.0 - smoothstep(0.02, 0.24, abs(gn(r) + 0.55 * gn(r * 2.1 + 5.3)));
		white = mix(white, white * mix(lace, 1.0, smoothstep(0.45, 1.0, white)), 1.0 - smoothstep(0.004, 0.018, blur / scale));
	}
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
	if (torrent.x > 0.0) {
		float t = TIME * run;
		float wide = 0.5 * length(fwidth(p));
		// one front behind the other, three or four metres apart, each bent as it will: clear and dark behind, and whiter the nearer to its brow
		float s = (p.y - 1.25 * t) / 3.5 + 0.75 * gn(vec2(p.x * 0.62, p.y * 0.085 - t * 0.02)) + 0.16 * gn(vec2(p.x * 2.6, p.y * 0.55 - t * 0.55) + 9.0);
		float f = fract(s);
		float strong = 0.45 + 0.55 * fract(sin(mod(floor(s), 512.0) * 91.7) * 473.5);
		float roll = strong * smoothstep(0.10, 0.92, f) * smoothstep(0.10, 0.92, f) * (1.0 - smoothstep(0.93, 0.995, f));
		// what the scales throw across: two sets of ridges that stand still, broken where a front goes over them
		vec2 d = vec2(p.x / 1.48, p.y / 4.4) + 0.10 * vec2(gn(p * vec2(1.1, 0.4) + 3.0), gn(p * vec2(0.9, 0.35) + 8.0));
		float ridge = max(smoothstep(0.80, 0.98, abs(sin(PI * (d.x + d.y)))), smoothstep(0.80, 0.98, abs(sin(PI * (d.x - d.y))))) * (0.45 + 0.55 * smoothstep(-0.35, 0.35, gn(vec2(p.x * 1.6, p.y * 0.5 - t * 0.9))));
		float side = min(p.x, torrent.y - p.x);
		float wall = 1.0 - smoothstep(0.05, 0.34 + 0.22 * gn(vec2(side > 0.5 * torrent.y ? 3.0 : 11.0, p.y * 0.9 - t * 0.8)), side);
		float w = max(max(0.95 * roll, 0.62 * ridge), 0.90 * wall);
		// (and all of it is made of threads that run down)
		float thread = 0.5 + 0.9 * gn(vec2(p.x * 10.0, p.y * 0.8 - t * 1.6)) + 0.5 * gn(vec2(p.x * 23.0, p.y * 2.1 - t * 2.6));
		w *= mix(1.0, 0.55 + 0.75 * clamp(thread, 0.0, 1.0), 1.0 - smoothstep(0.03, 0.12, wide));
		w = mix(w, 0.40, smoothstep(0.9, 2.4, wide));
		white = clamp(max(white * 0.42, torrent.x * w), 0.0, 1.0);
	}
	ALBEDO = mix(mix(body, under, see), vec3(0.78, 0.84, 0.84), white);
	ROUGHNESS = mix(rough + 0.05 * (1.0 - finest) * step(0.004, rip), 0.55, white);
	SPECULAR = 0.26;      // (water gives back two parts in a hundred, looked at squarely)
	METALLIC = 0.0;
}
