shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// GLAZED TILES (ls_z_cells.gd): the warm wall, the passage, the baths, and (small) the bottom of the pool. Square, made by hand: each has its own depth of glaze, its own
// tilt, a rim where the glaze ran thin, and lime between. UV in metres. From across the room the joints go into the mean.
uniform vec3 pale = vec3(0.60, 0.50, 0.34);
uniform vec3 deep = vec3(0.42, 0.27, 0.12);
uniform vec3 odd = vec3(0.30, 0.10, 0.04);      // one in `few` is this
uniform float few = 23.0;
uniform vec3 rim = vec3(0.50, 0.30, 0.16);      // the clay under the glaze
uniform vec3 lime = vec3(0.52, 0.47, 0.38);
uniform float s = 0.105;
uniform float jw = 0.0055;
uniform float bond = 0.0;                       // 0.5: each course is set off by half a tile
uniform float lift = 0.035;
uniform float gloss = 0.16;
uniform float run_ = 0.35;                      // how unevenly a glaze has pooled
uniform float worn = 0.0;                       // how much of it has been rubbed off
varying vec3 vp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 q = UV / s;
	float row = floor(q.y);
	q.x += bond * mod(row, 2.0);
	vec2 id = floor(q);
	vec2 f = q - id - 0.5;
	float px = max(length(fwidth(UV)) / s, 1e-5);
	float far = clamp(px * 2.2 - 0.15, 0.0, 1.0);
	float r = h1(id + 3.7);
	float r2 = h1(id * 1.7 + 19.1);
	float r3 = h1(id * 2.3 + 71.3);
	float d = max(abs(f.x), abs(f.y)) - 0.03 * pow(max(abs(f.x * f.y) * 4.0, 0.0), 2.0);
	float half_ = 0.5 - jw / s * 0.5;
	float in_ = 1.0 - smoothstep(half_ - 0.018 - px * 0.6, half_ + px * 0.6, d + 0.012 * (vn(UV * 90.0) - 0.5));
	float edge = smoothstep(half_ - 0.13, half_ - 0.01, d + 0.05 * (vn(UV * 60.0 + r * 9.0) - 0.5));
	float pool_ = vn(UV * 26.0 + r * 31.0) * 0.6 + vn(UV * 70.0 + r2 * 17.0) * 0.4;
	vec3 c = mix(pale, deep, clamp(r * r * 0.9 + run_ * (pool_ - 0.5), 0.0, 1.0));
	c = mix(c, odd, step(few - 1.0, floor(r3 * few)) * 0.9);
	c = mix(c, rim, edge * 0.55);
	float w = worn * smoothstep(0.45, 0.8, vn(UV * 3.1) * 0.6 + pool_ * 0.4);
	c = mix(c, rim * 1.1, w);
	float jm = 1.0 - pow(1.0 - jw / s, 2.0);
	vec3 mean_ = mix(mix(mix(pale, deep, 0.30), odd, 0.9 / few), rim, 0.14);
	c = mix(mix(lime * (0.75 + 0.4 * vn(UV * 140.0)), c, in_), mix(mean_ * (0.93 + 0.14 * r), lime, jm), far);
	ALBEDO = c;
	vec2 tilt = (vec2(r2, r3) - 0.5) * 2.0 * lift * (1.0 - far * 0.6);
	vec2 bow = f * abs(f) * 0.55 * in_ * (1.0 - far);
	vec2 n = tilt + bow + (vec2(vn(UV * 48.0 + 5.0), vn(UV * 48.0 + 37.0)) - 0.5) * 0.10 * (1.0 - far);
	NORMAL = normalize(NORMAL + (TANGENT * n.x - BINORMAL * n.y));
	ROUGHNESS = mix(mix(0.85, gloss + 0.14 * r2 + 0.45 * w, in_), gloss + 0.22, far);
	SPECULAR = mix(0.2, 0.55, in_);
}
