shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT PEOPLE HAVE BEEN WRONG ABOUT (ls_z_red.gd): small boards on nails, some thousands, each with a line down it in the house's script. They hang by one hole, so whoever goes
// by sets them going: `walk` holds the last places somebody walked (x, z in the world, how fast, how long ago), and what is near them swings, each in its own time, and comes to
// rest. A board's own nail is its origin; it hangs down from there. The low ones are new and pale, the high ones have been smoked for centuries.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 walk[10];
uniform float feet = 40.0;                // how high whoever it is stands
uniform float floor_y = 40.0;
uniform vec3 young = vec3(0.50, 0.345, 0.205);
uniform vec3 aged = vec3(0.135, 0.080, 0.048);
uniform vec3 ink = vec3(0.013, 0.010, 0.010);
varying flat vec3 id;                     // its nail, in the world
varying vec3 lp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; float t = clamp(dot(p - a, d) / max(dot(d, d), 1e-6), 0.0, 1.0); return length(p - a - d * t); }
float arc(vec2 p, vec2 c, float r) { return abs(length(p - c) - r); }
// a letter's strokes (the script of the catalogue's wall: ls_catalogue_script.gdshader)
float letter(vec2 p, float n) {
	float a = h1(vec2(n, 1.0)); float b = h1(vec2(n, 2.0)); float c = h1(vec2(n, 3.0)); float e = h1(vec2(n, 4.0));
	float d = seg(p, vec2(-0.55, 0.46), vec2(0.55, 0.46));
	float x = a < 0.33 ? -0.45 : (a < 0.66 ? 0.45 : 0.0);
	d = min(d, seg(p, vec2(x, 0.46), vec2(x, b < 0.5 ? -0.62 : -0.30)));
	vec2 at = vec2(x == 0.0 ? (c < 0.5 ? -0.42 : 0.42) : -x * (c < 0.5 ? 1.0 : 0.1), c < 0.5 ? -0.05 : -0.46);
	d = min(d, seg(p, vec2(x, b < 0.5 ? 0.12 : -0.30), at));
	if (e < 0.40) { d = min(d, seg(p, at, at + vec2(0.0, e < 0.2 ? 0.51 : -0.40))); }
	else if (e < 0.72) { d = min(d, arc(p, at + vec2(0.0, -0.17), 0.17)); }
	else { d = min(d, seg(p, at, vec2(-at.x * 0.6, -0.62))); }
	return d;
}

void vertex() {
	id = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	lp = VERTEX;
	float own = h1(id.xz * 7.3 + id.y * 3.1);
	float a = 0.0;
	for (int i = 0; i < 10; i++) {
		vec2 d = id.xz - walk[i].xy;
		float up = max(0.0, id.y - feet - 1.7);
		a += walk[i].z * exp(-dot(d, d) * 0.42 - up * up * 0.9) * smoothstep(0.0, 0.25, walk[i].w) * exp(-walk[i].w * 0.85);
	}
	a = 0.62 * a / (1.0 + a);
	float t = TIME * (7.6 + 1.6 * own) + own * 40.0;
	float side = a * sin(t) + 0.05 * (own - 0.5);
	float out_ = a * 0.55 * (0.5 + 0.5 * sin(t * 0.83 + 2.0));      // (off the wall, and never into it)
	float c = cos(side);
	float s = sin(side);
	VERTEX.xy = mat2(vec2(c, s), vec2(-s, c)) * VERTEX.xy;
	NORMAL.xy = mat2(vec2(c, s), vec2(-s, c)) * NORMAL.xy;
	float c2 = cos(out_);
	float s2 = sin(out_);
	VERTEX.yz = vec2(VERTEX.y * c2 + VERTEX.z * s2, -VERTEX.y * s2 + VERTEX.z * c2);
	NORMAL.yz = vec2(NORMAL.y * c2 + NORMAL.z * s2, -NORMAL.y * s2 + NORMAL.z * c2);
}

void fragment() {
	float a = h1(id.xy * 5.1 + id.z * 3.7);
	float b = h1(id.zy * 9.7 + id.x * 1.9);
	float high = clamp((id.y - floor_y - 0.4) / 4.2, 0.0, 1.0);
	float old = clamp(high * 1.05 + (a - 0.5) * 0.55, 0.0, 1.0);
	old = mix(old, 0.06, step(0.985, b));                             // (a new one, where an old one has come down)
	vec3 t = texture(alb, vec2(lp.x * 2.6 + a * 7.0, lp.y * 1.3 + b * 5.0)).rgb;
	float l = clamp(dot(t, vec3(0.2126, 0.7152, 0.0722)) / 0.20, 0.45, 1.6);
	vec3 c = mix(young, aged, smoothstep(0.0, 0.9, old)) * l * (0.78 + 0.44 * b);
	float ro = 0.62 + 0.2 * old;
	float front = smoothstep(0.5, 0.9, lp.z / 0.0045);
	// a line down it, of four or five; what was written first can hardly be read
	vec2 p = vec2(lp.x, lp.y + 0.026);
	float cell = 0.0165;
	float n = floor(-p.y / cell);
	float many = 3.0 + floor(b * 2.99);
	vec2 q = vec2(p.x, p.y + (n + 0.5) * cell) / (cell * 0.62);
	float px = max(length(dFdx(lp.xy)), length(dFdy(lp.xy))) / (cell * 0.62);
	float w = 0.10 + 0.05 * h1(vec2(n, a * 40.0));
	float d = letter(q, floor(a * 400.0) + n * 3.0);
	float on = (1.0 - smoothstep(w - px * 0.5, w + px * 0.9 + 0.05, d)) * step(0.0, n) * step(n, many - 0.5) * front;
	on *= clamp(1.4 - px * 0.7, 0.18, 1.0);
	c = mix(c, ink, on * mix(0.94, 0.45, old));
	// the nail, and what has run from it
	float r = length(lp.xy);
	float rust = exp(-abs(lp.x) * 420.0) * smoothstep(0.0, -0.004, lp.y) * smoothstep(-0.05, -0.004, lp.y) * old;
	c = mix(c, vec3(0.055, 0.022, 0.012), rust * 0.7);
	c = mix(c, vec3(0.030, 0.028, 0.030), (1.0 - smoothstep(0.0024, 0.0034, r)) * front);
	c *= mix(0.55, 1.0, front) * mix(0.72, 1.0, smoothstep(-0.10, -0.02, lp.y) * 0.4 + 0.6);
	ALBEDO = c;
	ROUGHNESS = ro;
	SPECULAR = 0.28;
}
