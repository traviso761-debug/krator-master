shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_opaque;
// STILL WATER UNDER THE SKY: `twin` is the same world seen from under it (cd_twin.gd), and lies in it upside down. Rings run from where something falls in
// (`fall`: x, z in the zone's metres, how hard) and the wind goes over it now and then in a patch as cats' paws do. UV: the zone's metres.
uniform sampler2D twin : repeat_disable, filter_linear;
uniform vec3 deep = vec3(0.004, 0.007, 0.009);
uniform vec4 fall[6];
uniform int n = 0;
uniform float seen = 0.10;
uniform vec4 cut = vec4(0.0, 0.0, 1.0, 1.0);      // which part of the screen the second eye draws: cd_twin.gd _crop()
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
void fragment() {
	vec2 g = vec2(0.0);
	for (int i = 0; i < n; i++) {
		vec2 d = UV - fall[i].xy;
		float r = max(length(d), 0.25);
		float e = fwidth(r);
		g += d / r * fall[i].z * 0.040 / (1.0 + r * 0.9) * cos(r * 9.0 - TIME * 6.0) * (1.0 - smoothstep(0.05, 0.25, e));
	}
	float paw = smoothstep(0.10, 0.45, gn(UV * 0.09 + vec2(TIME * 0.05, -TIME * 0.03)));
	vec2 q = UV * 1.7 + vec2(TIME * 0.35, TIME * 0.22);
	float e = 0.12;
	g += vec2(gn(q + vec2(e, 0.0)) - gn(q - vec2(e, 0.0)), gn(q + vec2(0.0, e)) - gn(q - vec2(0.0, e))) / (2.0 * e) * (0.0035 + 0.016 * paw);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float dist = length(CAMERA_POSITION_WORLD - wp);
	vec4 a = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
	vec4 b = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp + vec3(g.x, 0.0, g.y) * (1.0 + 0.5 * dist), 1.0);
	vec2 o = (b.xy / b.w - a.xy / a.w) * 0.5;
	float fr = seen + (1.0 - seen) * pow(1.0 - clamp(v.y, 0.0, 1.0), 2.4);
	vec2 at = clamp(vec2(SCREEN_UV.x + o.x, 1.0 - SCREEN_UV.y - o.y), vec2(0.002), vec2(0.998));
	ALBEDO = textureLod(twin, clamp((at - cut.xy) / cut.zw, vec2(0.002), vec2(0.998)), 0.0).rgb * fr + deep;
}
