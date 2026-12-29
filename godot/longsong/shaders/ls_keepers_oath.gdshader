shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE OATH (ls_z_keepers.gd): one line of brass let into black stone. It begins inside the door and goes sunwise, nine times round, a little nearer to the middle each time, and what
// hangs from it are the Order's letters, their heads outward. UV in metres from the middle of the room, +y toward the door. `walked`: how far somebody has gone along it (in
// radians): as far as that it shines. Where the line ends there is a ring, and in the ring the stone is worn by two feet.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float from = 4.95;
uniform float pitch = 0.51;
uniform float turns = 9.0;
uniform float walked = 0.0;
uniform float tile = 2.2;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; float t = clamp(dot(p - a, d) / max(dot(d, d), 1e-6), 0.0, 1.0); return length(p - a - d * t); }
float arc(vec2 p, vec2 c, float r) { return abs(length(p - c) - r); }

// (the same letters as on the Catalogue's south wall: ls_catalogue_script.gdshader. There they hang each from a line of its own, here all from one)
float letter(vec2 p, float n) {
	float a = h1(vec2(n, 1.0)); float b = h1(vec2(n, 2.0)); float c = h1(vec2(n, 3.0)); float e = h1(vec2(n, 4.0)); float f = h1(vec2(n, 5.0));
	float x = a < 0.33 ? -0.45 : (a < 0.66 ? 0.45 : 0.0);
	float d = seg(p, vec2(x, 0.46), vec2(x, b < 0.5 ? -0.62 : -0.30));
	vec2 at = vec2(x == 0.0 ? (c < 0.5 ? -0.42 : 0.42) : -x * (c < 0.5 ? 1.0 : 0.1), c < 0.5 ? -0.05 : -0.46);
	d = min(d, seg(p, vec2(x, b < 0.5 ? 0.12 : -0.30), at));
	if (e < 0.40) { d = min(d, seg(p, at, at + vec2(0.0, e < 0.2 ? 0.51 : -0.40))); }
	else if (e < 0.72) { d = min(d, arc(p, at + vec2(0.0, -0.17), 0.17)); }
	else { d = min(d, seg(p, at, vec2(-at.x * 0.6, -0.62))); }
	if (f < 0.36) { d = min(d, seg(p, vec2(-0.45, 0.10), vec2(0.40, 0.18))); }
	return d;
}
float vowel(vec2 p, float n) {
	if (n < 0.5) return 9.0;
	if (n < 1.5) return min(seg(p, vec2(-0.05, 0.62), vec2(0.18, 0.80)), seg(p, vec2(0.18, 0.80), vec2(0.42, 0.62)));
	if (n < 2.5) return min(seg(p, vec2(-0.30, -0.80), vec2(0.12, -0.80)), seg(p, vec2(0.12, -0.80), vec2(0.28, -0.66)));
	return arc(p, vec2(0.0, 0.76), 0.12);
}

void fragment() {
	vec2 p = UV;
	float px = max(length(vec2(dFdx(p.x), dFdy(p.x))), length(vec2(dFdx(p.y), dFdy(p.y))));
	float r = length(p);
	float a = mod(atan(p.x, -p.y) - PI, TAU);
	float n = (from - r) / pitch - a / TAU;
	float k = round(n);
	float d = (n - k) * pitch;                       // how far inside the line one is
	float th = TAU * k + a;
	float on = step(0.0, th) * step(th, TAU * turns);
	float s = from * th - pitch * th * th / (2.0 * TAU);      // how far along it, in metres
	const float U = 0.098;                           // half a letter's height
	const float W = 0.128;                           // and what it has of the line
	float id = floor(s / W);
	vec2 q = vec2((s / W - id - 0.5) * W, -d) / U;
	float gap = step(h1(vec2(id, 7.0)), 0.17);
	float ln = abs(q.y - 0.46);
	float at = 9.0;
	if (gap < 0.5) { at = min(letter(q, floor(h1(vec2(id, 3.0)) * 29.0)), vowel(q, floor(h1(vec2(id, 5.0)) * 4.0))); }
	float w = px / U;
	float head = 1.0 - smoothstep(0.052 - w * 0.5, 0.052 + w * 0.8, ln);
	float let_ = 1.0 - smoothstep(0.046 - w * 0.5, 0.046 + w * 0.8, at);
	let_ *= mix(1.0, 0.72, smoothstep(0.02, 0.10, w));
	float ring = 1.0 - smoothstep(0.007 - px * 0.5, 0.007 + px, abs(r - (from - pitch * turns + 0.005)));
	float brass = max(max(head, let_) * on * step(from - pitch * turns, r + 0.02), ring);
	float done = on * step(th, walked) * step(0.01, walked);
	done = max(done, ring * step(TAU * turns - 0.1, walked));

	vec2 u = p / tile;
	vec3 c = texture(alb, u).rgb;
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, 0.35) * vec3(0.44, 0.45, 0.47);
	// slabs, a fan of them to a turn
	float ringd = abs(fract(n + 0.5 + a / TAU) - 0.5) * pitch;
	float feet = exp(-pow((d - 0.0) / 0.13, 2.0)) * on;                 // everybody walks on the line
	vec2 f = vec2(abs(p.x) - 0.10, p.y * 0.52);
	float sole = 1.0 - smoothstep(0.045, 0.075, length(f));
	feet = max(feet, sole * 1.6);
	c *= 1.0 + 0.55 * feet;
	float ro = mix(0.36, 0.55, texture(rgh, u).r) - 0.16 * min(feet, 1.0);

	vec3 dull = vec3(0.42, 0.285, 0.125) * mix(0.75, 1.15, h1(vec2(id, 11.0)));
	vec3 bright = vec3(1.0, 0.70, 0.30);
	vec3 br = mix(dull, bright, done);
	ALBEDO = mix(c, br, brass);
	METALLIC = brass * mix(0.72, 0.85, done);
	ROUGHNESS = mix(ro, mix(0.40, 0.20, done), brass);
	SPECULAR = 0.5;
	NORMAL_MAP = mix(texture(nrm, u).rgb, vec3(0.5, 0.5, 1.0), brass);
	NORMAL_MAP_DEPTH = 0.35;
	EMISSION = br * brass * mix(0.012, 0.30, done);
}
