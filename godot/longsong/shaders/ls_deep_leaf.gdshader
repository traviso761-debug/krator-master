shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE THIRTY-ONE (ls_z_deep.gd): leaves that were in a fire and were carried out of it. UV 0..1 over the sheet, `size` metres; which leaf it is it knows from where it lies: what the
// fire has eaten, how brown the rest is, how many lines there were, and where somebody has stopped being able to read them.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(0.20, 0.29);
varying flat float seed;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return 0.55 * vn(p) + 0.28 * vn(p * 2.1 + 3.7) + 0.17 * vn(p * 4.7 + 9.1); }
float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }

void vertex() { seed = floor(fract(MODEL_MATRIX[3].x * 0.317 + MODEL_MATRIX[3].z * 0.231) * 113.0) + 1.0; }

void fragment() {
	vec2 m = (UV - 0.5) * size;
	vec2 e = size * 0.5 - abs(m);
	float edge = min(e.x, e.y);
	// what is gone: a hand's breadth at one end, a corner, a hole
	float a = h1(vec2(seed, 1.0)) * 6.2832;
	vec2 dir = vec2(cos(a), sin(a));
	float n = fb(m * 21.0 + seed * 3.1);
	float gone = 0.012 * n + 0.004;
	float bite = 0.055 * h1(vec2(seed, 2.0)) + 0.012;
	float d = edge - gone;
	d = min(d, (length(size) * 0.36 - bite) - dot(m, dir) + 0.050 * (n - 0.5));
	vec2 hole = (vec2(h1(vec2(seed, 3.0)), h1(vec2(seed, 4.0))) - 0.5) * size * 0.6;
	float hr = 0.022 * h1(vec2(seed, 5.0)) - 0.008;
	d = min(d, length(m - hole) - hr - 0.012 * (n - 0.4));
	ALPHA = step(0.0, d);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 p = texture(alb, m * 1.6 + seed * 0.37).rgb;
	float heat = smoothstep(0.075, 0.0, d + 0.020 * (fb(m * 34.0 + seed) - 0.5));
	float char_ = smoothstep(0.011, 0.002, d + 0.006 * (fb(m * 90.0) - 0.5));
	vec3 col = p * mix(vec3(0.98, 0.86, 0.64), vec3(0.80, 0.64, 0.42), h1(vec2(seed, 6.0)));
	col *= mix(vec3(1.0), vec3(0.42, 0.24, 0.11), heat);
	// lines
	float px = max(length(vec2(dFdx(m.x), dFdy(m.x))), length(vec2(dFdx(m.y), dFdy(m.y)))) + 1e-5;
	float row = 0.0118;
	float li = floor(m.y / row);
	float ly = m.y - (li + 0.5) * row;
	float in_ = step(abs(m.x), size.x * 0.5 - 0.022) * step(abs(m.y), size.y * 0.5 - 0.026);
	float gw = 0.0068;
	float gi = floor(m.x / gw);
	float g = h1(vec2(gi, li) + seed);
	float s = bar(m.x - (gi + 0.5) * gw, 0.0007 + 0.0004 * g, px) * bar(ly + 0.001 * (g - 0.5), 0.0022 + 0.0017 * h1(vec2(gi, li + 40.0) + seed), px);
	s = max(s, bar(ly + 0.0022 - 0.0040 * step(0.5, g), 0.0006, px) * step(0.22, g));
	s = max(s, bar(ly - 0.0008, 0.0005, px) * step(0.62, h1(vec2(gi + 9.0, li) + seed)));
	s = mix(s, 0.24, smoothstep(0.0012, 0.0040, px));
	s *= in_ * step(0.12, h1(vec2(floor(gi / 7.0), li) + seed * 2.0));
	s *= 1.0 - 0.75 * smoothstep(0.35, 0.8, fb(m * 9.0 + seed * 1.7));         // (it has faded unevenly)
	col = mix(col, vec3(0.060, 0.034, 0.022), clamp(s, 0.0, 1.0) * 0.80);
	col = mix(col, vec3(0.012, 0.010, 0.009), char_);
	ALBEDO = col;
	ROUGHNESS = mix(0.86, 0.55, char_);
	SPECULAR = 0.2;
	NORMAL = normalize(NORMAL + (TANGENT * (vn(m * 30.0 + seed) - 0.5) + BINORMAL * (vn(m * 27.0 + seed + 5.0) - 0.5)) * 0.30);
}
