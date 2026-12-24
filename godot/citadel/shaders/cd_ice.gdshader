shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ICE IN BLOCKS, sawn from a pond: its face as cut (the library's ice), and under it, moved by the eye, two sheets of cracks and one of bubbles. What light there
// is behind it (`glow`, a lamp, the day through the pile) comes out where the block is clear and stops at the cracks. The mesh's own axes, so it may stand anywhere; metres.
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D face_n : filter_linear_mipmap_anisotropic, repeat_enable, hint_normal;
uniform float tile = 1.7;
uniform vec3 tint : source_color = vec3(0.74, 0.90, 0.98);
uniform vec3 deep = vec3(0.010, 0.085, 0.150);
uniform vec3 glow = vec3(0.10, 0.46, 0.80);
uniform float energy = 0.35;
uniform float top_y = 0.0;          // the glow is strongest below this height and fades over `fade` metres above it (fade 0: the same all over)
uniform float fade = 0.0;
varying vec3 wp;
varying vec3 wn;
varying flat vec3 eye;

void vertex() {
	wp = VERTEX;
	wn = NORMAL;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
// the walls between cells: 0 on a crack
float cracks(vec2 p) {
	vec2 b = floor(p), f = fract(p);
	float d1 = 9.0, d2 = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j));
		vec2 r = g + h2(b + g) - f;
		float d = dot(r, r);
		if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
	}
	return sqrt(d2) - sqrt(d1);
}
void fragment() {
	vec3 an = abs(wn);
	vec3 V = normalize(eye - wp);
	// the face's own axes
	vec3 ax = an.y > 0.6 ? vec3(1.0, 0.0, 0.0) : normalize(cross(vec3(0.0, 1.0, 0.0), wn));
	vec3 ay = an.y > 0.6 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	vec2 p = vec2(dot(wp, ax), dot(wp, ay));
	vec3 R = refract(-V, normalize(wn), 1.0 / 1.31);
	vec2 par = vec2(dot(R, ax), dot(R, ay)) / max(0.25, abs(dot(R, wn)));
	vec4 t = texture(face, p / tile);
	float px = length(fwidth(p));
	float c1 = smoothstep(0.0, 0.05 + px * 3.0, cracks((p + par * 0.05) * 2.6 + 3.0));
	float c2 = smoothstep(0.0, 0.07 + px * 2.0, cracks((p + par * 0.16) * 1.4 + 11.0));
	vec2 bq = (p + par * 0.09) * 17.0;
	vec2 bi = floor(bq);
	vec2 bh = h2(bi + 5.0);
	float bub = (1.0 - smoothstep(0.08, 0.14, length(fract(bq) - 0.25 - 0.5 * bh))) * step(0.72, bh.x) * clamp(1.0 - px * 20.0, 0.0, 1.0);
	float clear = 0.45 + 0.55 * c2 * (0.6 + 0.4 * c1);
	vec3 under = mix(deep, tint * 0.42, clamp((1.0 - c1) * 0.55 + (1.0 - c2) * 0.45 + bub * 0.6, 0.0, 1.0));
	float frost = smoothstep(0.42, 0.86, t.g);      // (rime on the cut)
	ALBEDO = mix(under, t.rgb * tint, 0.30 + 0.62 * frost);
	NORMAL_MAP = texture(face_n, p / tile).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	ROUGHNESS = mix(0.07, 0.62, frost);
	SPECULAR = 0.35;
	float k = fade > 0.0 ? clamp(1.0 - (wp.y - top_y) / fade, 0.0, 1.0) : 1.0;
	float edge = pow(1.0 - clamp(dot(V, normalize(wn)), 0.0, 1.0), 2.0);
	EMISSION = glow * energy * k * k * clear * (1.0 - 0.55 * frost) * (0.75 + 0.6 * edge);
}
