shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE YEARS, ON EDGE (ls_z_garden.gd): a pane of glass laid slantwise through the sand, so that a year, which is a quarter of a millimetre deep, is five times as wide. UV.x runs
// along it in metres, UV.y from now (0) down to the year in which the garden was laid (1). Each line is the crust of one winter. One is black and has a white thread in it; one
// can hardly be found; and the uppermost is as thick as eleven, and has no line in it at all.
// `lens` over 0: this is what a glass of so many times shows of it, round `at` (as UV.y); its own UV goes from 0 to 1 over a square of `wide` metres.
uniform float years = 797.0;
uniform vec3 tint = vec3(0.560, 0.505, 0.420);
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_a = vec3(0.5);
uniform float lens = 0.0;
uniform float at = 0.5;
uniform float wide = 0.176;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float x = UV.x;
	float v = UV.y;
	float rim = 0.0;
	if (lens > 0.0) {
		vec2 q = vec2(fract(UV.x), UV.y) * 2.0 - 1.0;      // (a panel counts its pictures in front of the point)
		float r = length(q);
		if (r > 1.0) { discard; }
		q *= (1.0 + 0.35 * r * r * r) / lens * 0.5 * wide;
		x = 1.85 + q.x;
		v = at + q.y;
		rim = smoothstep(0.72, 1.0, r);
	}
	// no year lies quite flat, and those above one that did not do not either
	float y = v * years;
	float bend = (vn(vec2(x * 1.3, y * 0.012)) - 0.5) * 9.0 + (vn(vec2(x * 5.0, y * 0.05 + 7.0)) - 0.5) * 2.2;
	float ends = smoothstep(0.0, 22.0, y) * smoothstep(0.0, 14.0, years - y);
	float t = y + bend * ends;
	float i = floor(t);
	float f = t - i;
	float w = max(fwidth(y) * 1.05, 1e-4);
	float in_ = years - i;                            // which year it is, from the first
	float h = h1(vec2(i, 3.0));
	float runs = vn(vec2(t * 0.031, 1.0)) * 0.50 + vn(vec2(t * 0.11, 5.0)) * 0.30 + vn(vec2(t * 0.37, 9.0)) * 0.20;       // (good years and bad ones come in runs)
	vec3 c = tint * mix(0.52, 1.18, smoothstep(0.22, 0.78, runs));
	c = mix(c, c * vec3(1.10, 0.97, 0.80), smoothstep(0.35, 0.8, vn(vec2(t * 0.053, 19.0))));
	float seen = 1.0 - smoothstep(0.26, 0.62, w);      // (one can tell one year from the next)
	c *= mix(1.0, mix(0.90, 1.10, h), seen);
	// the crusts; and a few winters that nobody has forgotten
	float line = 0.20 + 0.16 * h1(vec2(i, 21.0));
	float dark = 0.42 + 0.34 * h1(vec2(i, 33.0));
	if (abs(in_ - 203.0) < 0.5) { dark *= 0.10; }
	float edge = smoothstep(line + w, line - w * 0.3, f) * smoothstep(-0.2, 0.05, f);
	c *= mix(1.0 - dark * 0.30, 1.0 - dark * edge, seen);
	float hard = step(0.952, h1(vec2(i, 77.0)));
	c *= 1.0 - 0.52 * hard * smoothstep(0.86, 0.70, f) * smoothstep(0.0, 0.10, f + w) * clamp(0.62 / w, 0.0, 1.0);
	// the grain of it
	float gz = lens > 0.0 ? 2600.0 : 900.0;
	float gn = h1(floor(vec2(x, v) * gz));
	c *= 1.0 + (gn - 0.5) * (lens > 0.0 ? 0.42 : 0.18);
	c *= mix(vec3(1.0), texture(alb, vec2(x, v) / 0.9).rgb / mean_a, 0.30);
	// the black one, low down; and what runs through the middle of it
	float b = abs(t - (years - 5.5));
	float ragged = 1.05 + 0.5 * vn(vec2(x * 14.0, 2.0));
	float bk = smoothstep(ragged + w, ragged - 0.2, b);
	c = mix(c, vec3(0.020, 0.018, 0.017) * (0.7 + 0.6 * gn), bk);
	c = mix(c, vec3(0.62, 0.58, 0.50), smoothstep(0.16 + w * 0.5, 0.05, b) * 0.85 * clamp(0.5 / w, 0.0, 1.0));
	// the last: pale, and nothing in it
	float top = smoothstep(11.0 + w, 11.0 - w, t);
	c = mix(c, vec3(0.70, 0.665, 0.600) * (1.0 + (gn - 0.5) * 0.14), top);
	c *= 1.0 - 0.35 * smoothstep(0.7, 0.0, abs(t - 11.3)) * clamp(0.8 / w, 0.0, 1.0);
	c = mix(c, vec3(0.52, 0.50, 0.44), smoothstep(0.3, -0.3, t) * step(0.5, lens));      // (over it is the air)
	ALBEDO = clamp(c, 0.0, 1.0) * mix(0.92, 0.35, rim * rim);
	ROUGHNESS = 0.045 + 0.05 * vn(UV * vec2(9.0, 7.0));      // (one sees it through glass)
	SPECULAR = 0.42;
}
