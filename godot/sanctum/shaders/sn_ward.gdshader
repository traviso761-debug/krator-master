shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE WARDS: the back wall of one storey of a well's galleries, a door every four metres and whether anybody is in. Drawn, not built
// (there are three hundred storeys of it); its recess, floor, columns and parapet are real. kind 0 a house: a tall door and a window;
// 1 a public floor: one wide lit window with people behind it; 2 the Refuge: white, a low window, a line of cyan; 3 sealed doors;
// 4 a garden's: one window two storeys high, stepped at its head.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;
uniform vec3 tint = vec3(1.0);
uniform float lit = 0.1;
uniform vec3 glow = vec3(1.0, 0.74, 0.44);
uniform float energy = 1.2;
uniform int kind = 0;
uniform vec3 trim = vec3(0.24, 0.15, 0.06);
varying flat float inst;

float h1(float n) { return fract(sin(n * 91.3458 + 1.7) * 47453.5453); }
float bx(vec2 p, vec2 c, vec2 h) { vec2 q = abs(p - c) - h; return max(q.x, q.y); }
float cap(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a, d = b - a; float t = clamp(dot(q, d) / dot(d, d), 0.0, 1.0); return length(q - d * t) - r; }

void vertex() { inst = fract(sin(dot(MODEL_MATRIX[3].xyz, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }

void fragment() {
	vec2 m = vec2(UV.x + 2.0, -UV.y);
	float bay = floor(m.x / 4.0);
	vec2 p = vec2(mod(m.x, 4.0) - 2.0, m.y);
	float id = bay * 7.31 + inst * 911.0;
	float w = fwidth(m.x) + fwidth(m.y) + 1e-5;
	vec3 st = texture(alb, UV / tile).rgb * tint;
	float r = texture(rgh, UV / tile).r;
	float on = step(h1(id), lit);
	float win = 1e3, door = 1e3;
	if (kind == 0) { door = bx(p, vec2(-0.85, 1.35), vec2(0.62, 1.35)); win = bx(p, vec2(0.80, 1.95), vec2(0.62, 1.15)); }
	else if (kind == 1) { win = bx(p, vec2(0.0, 1.95), vec2(1.62, 1.65)); }
	else if (kind == 2) { win = length(max(abs(p - vec2(0.0, 1.75)) - vec2(1.05, 0.45), 0.0)) - 0.28; }
	else if (kind == 4) { win = min(bx(p, vec2(0.0, 3.35), vec2(1.16, 3.25)), min(bx(p, vec2(0.0, 7.0), vec2(0.84, 0.44)), bx(p, vec2(0.0, 7.8), vec2(0.48, 0.42)))); }
	else { door = bx(p, vec2(0.0, 1.9), vec2(1.05, 1.9)); }
	float iw = 1.0 - smoothstep(-w, w, win);
	float id2 = 1.0 - smoothstep(-w, w, door);
	float fr = (1.0 - smoothstep(-w, w, min(win, door) - 0.11)) * (1.0 - max(iw, id2));
	// glazing bars, a lamp, somebody
	vec2 g = abs(fract(p * vec2(1.0 / 0.62, 1.0 / 0.72) + vec2(0.24, 0.0)) - 0.5);
	float bars = kind == 2 ? 0.0 : smoothstep(0.5 - 0.045 - w, 0.5 - 0.045 + w, max(g.x, g.y));
	float c = h1(id + 29.0), b = h1(id + 13.0);
	float x = sin(TIME * (0.12 + 0.2 * b) + c * 6.28) * 1.4 * step(0.35, c) + (b - 0.5) * 1.6;
	vec2 q = p - vec2(x, 0.0);
	float d = min(length(q - vec2(0.0, 1.6)) - 0.12, min(cap(q, vec2(0.0, 0.9), vec2(0.0, 1.3), 0.19), cap(q, vec2(0.0, 0.0), vec2(0.0, 0.9), 0.17)));
	float who = mix(1.0, smoothstep(-0.05, 0.12, d), step(h1(id + 3.0), kind == 1 ? 0.8 : 0.3));
	float pool = 1.0 / (1.0 + (kind == 4 ? 0.13 : 0.5) * dot(p - vec2(0.7 * (b - 0.5), 2.6), p - vec2(0.7 * (b - 0.5), 2.6)));
	vec3 lamp = glow * energy * (0.3 + 0.9 * pool) * mix(0.25, 1.0, who) * (1.0 - 0.85 * bars);
	float leaf = smoothstep(0.0, w * 2.0, abs(p.x - (kind == 3 ? 0.0 : -0.85)) - 0.012);
	vec3 dcol = trim * mix(0.35, 0.9, leaf) * (0.8 + 0.4 * step(0.09, abs(fract(p.y / 0.62) - 0.5)));
	vec3 col = st;
	col = mix(col, trim * 1.5, fr);
	col = mix(col, dcol, id2);
	col = mix(col, vec3(0.012, 0.016, 0.018), iw);
	ALBEDO = col;
	METALLIC = max(fr, id2) * 0.75;
	ROUGHNESS = mix(mix(r, 0.4, max(fr, id2)), 0.10, iw);
	EMISSION = lamp * iw * on;
	if (kind == 2) EMISSION += vec3(0.08, 0.62, 0.75) * 1.6 * (1.0 - smoothstep(0.0, w, abs(p.y - 3.5) - 0.02)) * step(h1(floor(m.x / 12.0) + inst * 77.0), 0.3);
	float hi = kind == 4 ? 10.0 : 5.0;
	AO = mix(0.45, 1.0, smoothstep(0.0, 0.8, p.y) * smoothstep(hi, hi - 1.4, p.y));
	AO_LIGHT_AFFECT = 0.5;
}
