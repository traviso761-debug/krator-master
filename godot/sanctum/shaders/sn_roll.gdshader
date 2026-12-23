shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE ROLL: five thousand plates of alabaster in a bronze grid, a name of three signs cut in each. A lit one is at home; a dark one
// is not, or is asleep; a barred one has withdrawn. Now and then, somewhere, one goes out and another comes on. They hang by houses, four
// wide and five high, and some houses are at home and some are not, as in any wall of windows at night. And in every bay there is one, at
// the height of the eyes, that goes out when somebody comes near to read it.
//   signs: an atlas of 8 x 8 Eternian signs (sn_mats.gd draws it from core/script/eternian-signs.json). UV in metres.
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 cell = vec2(0.48, 0.36);
uniform float lit_share = 0.29;
uniform float gone_share = 0.07;
uniform float energy = 0.92;
uniform vec3 glow = vec3(1.0, 0.62, 0.29);
uniform float seed = 0.0;
varying vec3 wp;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	vec2 g = m / cell;
	vec2 id = floor(g) + vec2(seed * 211.0, 0.0);
	vec2 p = (fract(g) - 0.5) * cell;
	vec2 hs = cell * 0.5 - vec2(0.030, 0.034);
	vec2 q = abs(p) - hs;
	float w = fwidth(m.x) + fwidth(m.y) + 1e-5;
	float d = max(q.x, q.y);                                 // < 0: on the plate
	float on = 1.0 - smoothstep(-w * 0.5, w * 0.5, d);
	float a = h2(id), b = h2(id + 31.7), c = h2(id + 67.1);
	float gone = step(a, gone_share);
	float home = h2(floor(id / vec2(4.0, 5.0)) + 3.7);
	float lit = step(b, lit_share * (0.14 + 2.5 * pow(home, 1.9)));
	float rest = step(c, 0.012);                             // the few that change while one stands there
	float per = 9.0 + 14.0 * h2(id + 5.5);
	lit = mix(lit, step(h2(id + floor(TIME / per + c * 7.0) * 3.1), 0.5), rest) * (1.0 - gone);
	float shy = step(h2(id + 12.3), 0.10) * step(abs(id.y - 4.0), 0.5) * (1.0 - gone);
	lit = mix(lit, smoothstep(1.7, 2.5, distance(wp, CAMERA_POSITION_WORLD)), shy);
	// the name: three signs in a row, and under it a line as long as the rank
	vec2 s = vec2((p.x + hs.x * 0.86) / (hs.x * 1.72 / 3.0), 0.5 - (p.y - 0.018) / (hs.x * 1.72 / 3.0));
	float n = floor(s.x);
	float ink = 0.0;
	if (n >= 0.0 && n < 3.0 && s.y > 0.0 && s.y < 1.0) {
		vec2 t = vec2(fract(s.x), s.y);
		float k = floor(h2(id * 1.7 + n * 9.3) * 64.0);
		vec2 at = (vec2(mod(k, 8.0), floor(k / 8.0)) + clamp(t, 0.02, 0.98)) / 8.0;
		vec2 fx = dFdx(m) / (hs.x * 1.72 / 3.0) / 8.0;
		vec2 fy = dFdy(m) / (hs.x * 1.72 / 3.0) / 8.0;
		ink = textureGrad(signs, at, vec2(fx.x, -fx.y), vec2(fy.x, -fy.y)).r;
	}
	float rank = 1.0 - smoothstep(0.0, w, max(abs(p.x) - hs.x * (0.25 + 0.55 * floor(h2(id + 3.0) * 4.0) / 3.0), abs(p.y + hs.y * 0.74) - 0.0045));
	ink = max(ink, rank);
	float bar = 1.0 - smoothstep(-w * 0.5, w * 0.5, max(abs(p.x) - hs.x - 0.012, abs(p.y - 0.018) - 0.026));
	bar *= gone;
	// the plate's bevel and the grid it sits in
	vec2 nm = vec2(0.0);
	float bev = smoothstep(-0.016, -0.002, d) * on;
	nm += (q.x > q.y ? vec2(sign(p.x), 0.0) : vec2(0.0, sign(p.y))) * bev * 0.75;
	float groove = smoothstep(0.0, 0.008, d) * (1.0 - smoothstep(0.010, 0.018, d));
	vec3 st = texture(alb, (m + vec2(a, b) * 3.0) / 1.2).rgb;
	float lum = dot(st, vec3(0.333));
	vec3 plate = mix(vec3(lum), st, 0.4) * mix(vec3(0.42, 0.40, 0.37), vec3(0.75, 0.70, 0.62), lit) * (1.0 - 0.55 * gone);
	plate *= 1.0 - 0.82 * ink;
	vec3 brz = vec3(0.20, 0.125, 0.055) * (0.7 + 0.5 * lum);
	float met = max(1.0 - on, bar);
	ALBEDO = mix(plate, brz * (1.0 + bar * 1.4), met) * (1.0 - 0.7 * groove);
	METALLIC = met * 0.95;
	ROUGHNESS = mix(0.30, 0.38, met);
	SPECULAR = 0.5;
	NORMAL_MAP = vec3(nm * 0.5 + 0.5, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	float br = 0.55 + 0.75 * h2(id + 90.0);
	EMISSION = glow * energy * lit * on * br * (1.0 - 0.93 * ink) * (1.0 - bev * 0.6) * (0.55 + 0.6 * lum) * (1.0 - 0.45 * dot(p / hs, p / hs) * 0.5);
}
