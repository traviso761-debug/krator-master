shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WOOD AS A LUTHIER CHOOSES IT: maple whose fibres run in waves, so that it stands in stripes of light and shade across the grain, and the stripes change places as one walks past
// (a fibre that leans toward the lamp is bright, one that leans away is dark: where one was, the other will be); or, with `flame` at 0, spruce, split and straight, with a fine dark
// line for every winter. Two hundred years old, never varnished within, and gone the colour of honey. UV in metres; the grain runs along UV.y, or along UV.x with `turn` 1.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform float tile = 1.6;
uniform vec3 tint = vec3(0.5, 0.26, 0.09);
uniform vec3 deep = vec3(0.22, 0.09, 0.025);      // where a fibre leans away
uniform float flame = 0.75;
uniform float wide = 0.165;                         // from one wave to the next
uniform float winters = 0.0;                       // lines along the grain: how strong
uniform float ring = 0.030;                         // ... and how far apart
uniform float turn = 0.0;
uniform float board = 0.0;                          // boards so wide, joined at their edges and matched like the pages of a book: the waves of each lean against its neighbour's
uniform float gloss = 0.42;
uniform float spec = 0.30;
uniform float nscale = 0.18;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 g = turn > 0.5 ? UV.yx : UV;      // x across the grain, y along it
	float l = clamp(dot(texture(alb, g / tile).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.35, 1.45);
	float far = 1.0 - smoothstep(0.30, 0.75, max(fwidth(g.x), fwidth(g.y)) / wide * 2.0);
	float one = 0.0;      // which board
	float sgn = 1.0;
	float gap = 0.0;
	if (board > 0.0) {
		float q = g.x / board;
		one = floor(q);
		float f = fract(q);
		float e = min(f, 1.0 - f) * board;
		float px = max(fwidth(g.x), 1e-5);
		gap = (1.0 - smoothstep(0.0011, 0.0011 + px * 1.2, e)) * min(1.0, 0.0030 / px);
		sgn = mod(one, 2.0) < 0.5 ? 1.0 : -1.0;
	}
	float hb = h1(vec2(one, 17.0));
	float hc = h1(vec2(one, 43.0));
	// the waves: they lean, they run into one another, and here and there they give out
	float lean = sgn * g.x * mix(0.35, 1.5, hb) + 0.75 * (n2(vec2(g.x * 0.9 + hc * 40.0, g.y * 0.35)) - 0.5);
	float w = g.y + hb * 3.0 + lean * 0.22 + 0.050 * (n2(vec2(g.x * 6.0, g.y * 3.1 + 9.0 + hc * 20.0)) - 0.5);
	float ph = 6.2832 * (w / (wide * mix(0.8, 1.3, hc)) + 1.1 * n2(vec2(g.x * 0.5 + 3.0 + hb * 30.0, g.y * 1.7)));
	float amp = flame * far * mix(0.15, 1.0, smoothstep(0.25, 0.75, n2(vec2(g.x * 1.6 + 31.0 + hc * 50.0, g.y * 0.75)))) * mix(0.55, 1.0, hb);
	// the light on them: it follows the eye
	vec3 V = normalize(VIEW);
	vec3 along = normalize(turn > 0.5 ? TANGENT : BINORMAL);
	float s = sin(ph + 2.6 * dot(V, along));
	float up = 0.5 + 0.5 * s * (0.75 + 0.25 * abs(s));
	vec3 c = mix(mix(deep, tint, 0.62), tint * 1.22, up);
	c = mix(tint, c, clamp(amp, 0.0, 1.0));
	// every winter a line
	float r = g.x / ring + 0.8 * n2(vec2(g.x * 2.0, g.y * 0.22)) + 0.12 * n2(g * vec2(9.0, 1.3));
	float line = pow(0.5 + 0.5 * sin(6.2832 * r), 5.0) * (1.0 - smoothstep(0.25, 0.6, fwidth(r)));
	c = mix(c, deep, line * winters * mix(0.5, 1.0, h1(vec2(floor(r), 7.0))));
	// the wood's own grain, long and fine, under the waves
	float fine = n2(vec2(g.x * 210.0, g.y * 2.6 + hb * 9.0)) - 0.5;
	c *= 1.0 + 0.16 * fine * (1.0 - smoothstep(0.35, 0.9, fwidth(g.x) * 210.0));
	c *= mix(1.0, l, 0.62) * mix(0.80, 1.14, n2(g * vec2(0.8, 0.23) + 51.0)) * mix(0.86, 1.12, hc);
	c = mix(c, deep * 0.45, gap);
	ALBEDO = c;
	ROUGHNESS = clamp(gloss + 0.10 * (1.0 - l) - 0.10 * amp * (up - 0.5), 0.20, 0.95);
	SPECULAR = spec;
	NORMAL_MAP = texture(nrm, g / tile).xyz;
	NORMAL_MAP_DEPTH = nscale;
}
