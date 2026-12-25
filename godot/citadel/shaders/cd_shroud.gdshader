shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A SHEET OVER A THING (cd_yard_shed.gd `shroud`). UV.x: which fold one is in, a whole number in each valley; UV.y: how far the cloth has fallen since anything last bore it,
// in metres. From that: the valleys' shade, which no lamp here would find by itself, and the small creases that run between the big folds. Dust on what lies level, damp
// at the hem. The weave is laid on by where the cloth is, so that it does not stretch with the folds.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(0.60, 0.55, 0.46);
uniform float mean_l = 0.5;
uniform float tile = 0.42;
uniform float hem = 1.0;                // 1: it stands on a floor (its own y = 0)
varying vec3 lp;
varying vec3 ln;

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void vertex() { lp = VERTEX; ln = NORMAL; }

float crease(vec2 q) { return gn(vec2(q.x * 2.7 + 0.7 * gn(vec2(q.x * 0.9, q.y * 1.1)), q.y * 0.9)) + 0.5 * gn(vec2(q.x * 6.1 + 3.0, q.y * 1.7)); }

void fragment() {
	float w = abs(sin(3.14159 * UV.x));
	float open = smoothstep(0.03, 0.85, UV.y);
	vec2 q = UV;
	float ex = 0.03;
	float ey = 0.03;
	float c0 = crease(q);
	vec2 g = vec2(crease(q + vec2(ex, 0.0)) - c0, crease(q + vec2(0.0, ey)) - c0) / vec2(ex, ey);
	// where it lies it is not smooth either: it has been folded in eight
	vec3 an = abs(ln);
	vec2 lie = lp.xz;
	float cr = gn(lie * 3.3 + 7.0) + 0.5 * gn(lie * 7.0);
	vec2 gl = vec2(gn((lie + vec2(0.03, 0.0)) * 3.3 + 7.0) - gn(lie * 3.3 + 7.0), gn((lie + vec2(0.0, 0.03)) * 3.3 + 7.0) - gn(lie * 3.3 + 7.0)) / 0.03;
	vec2 pw = (an.y > 0.72 ? lp.xz : (an.x > an.z ? lp.zy : lp.xy)) / tile;
	float l = dot(texture(alb, pw).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 fine = texture(nrm, pw).rgb;
	float shade = mix(1.0, 0.34 + 0.66 * smoothstep(0.0, 0.80, w), open);
	shade *= 1.0 - 0.30 * open * exp(-w * w / 0.012);
	shade *= mix(1.0, 0.80 + 0.34 * clamp(0.5 + c0, 0.0, 1.0), 0.35 + 0.65 * open);
	shade *= mix(1.0, 0.72 + 0.28 * smoothstep(0.0, 0.55, lp.y), hem);
	vec3 c = tint * mix(1.0, clamp(l, 0.5, 1.4), 0.55) * shade;
	c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(0.98, 0.95, 0.90) * 0.86, 0.45 * smoothstep(0.55, 0.95, ln.y));      // (dust)
	c *= mix(vec3(1.0), vec3(0.62, 0.54, 0.44), hem * smoothstep(0.14, 0.0, lp.y + 0.05 * c0));                      // (and damp)
	c *= vec3(1.0, 0.985 - 0.02 * c0, 0.96 - 0.05 * c0);
	vec2 n = vec2(-g.x * 0.075 * open * (0.35 + 0.65 * w), g.y * 0.02 * open) + vec2(-gl.x, gl.y) * 0.030 * (1.0 - open) * smoothstep(0.4, 0.8, an.y) + (fine.xy - 0.5) * 0.5;
	NORMAL_MAP = vec3(clamp(0.5 + n, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c;
	AO = mix(1.0, 0.45 + 0.55 * w, open * 0.8);
	ROUGHNESS = 0.94;
	SPECULAR = 0.12;
	if (!FRONT_FACING) { ALBEDO = c * 0.45; }
}
