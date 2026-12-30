shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_opaque;
// A LID OF BLACK LACQUER OVER A WHOLE ROOM (cd_twin.gd lid()): `twin` is the room seen from above it, and lies in it upside down, as in any polish: a little soft, a little
// bent where the boards under it have moved, dark overhead and brighter the flatter one looks along it.
uniform sampler2D twin : repeat_disable, filter_linear;
uniform vec3 deep = vec3(0.0035, 0.0028, 0.0034);
uniform float seen = 0.17;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	float e = 0.10;
	vec2 q = UV * vec2(0.9, 0.55);
	vec2 g = vec2(gn(q + vec2(e, 0.0)) - gn(q - vec2(e, 0.0)), gn(q + vec2(0.0, e)) - gn(q - vec2(0.0, e))) / (2.0 * e) * 0.0045;
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec4 a = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
	vec4 b = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp + vec3(g.x, 0.0, g.y) * 4.0, 1.0);
	vec2 o = (b.xy / b.w - a.xy / a.w) * 0.5;
	float fr = seen + (1.0 - seen) * pow(1.0 - clamp(-v.y, 0.0, 1.0), 2.7);
	vec2 at = vec2(SCREEN_UV.x + o.x, 1.0 - SCREEN_UV.y - o.y);
	// (softened by nine looks weighed so that what is as fine as a point of the picture goes: it is seen through a coat of lacquer, not in glass)
	vec2 t = 1.15 / vec2(textureSize(twin, 0));
	vec3 c = vec3(0.0);
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			float w = (i == 0 ? 2.0 : 1.0) * (j == 0 ? 2.0 : 1.0) / 16.0;
			c += texture(twin, clamp(at + vec2(float(i), float(j)) * t, vec2(0.002), vec2(0.998))).rgb * w;
		}
	}
	ALBEDO = min(c, vec3(4.0)) * fr + deep;
}
