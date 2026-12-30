shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A TREE THAT HAS BEEN DEAD FOR A LONG TIME (tools/make_mulberry.py, cd_mulberry.gd): bark in plates, and where it has come off the bare wood, silver, with its grain along the bough;
// as high as hands go it has been stroked smooth. UV: round the bough and along it, in metres. The tangent holds no direction but two numbers (x/z how open the point lies, y/z how much of
// the bark is gone); `plain`: what is drawn as a tube, and has none of that.
uniform sampler2D bark_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bark_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float bark_l = 0.30;
uniform float wood_l = 0.34;
uniform vec3 bark : source_color = vec3(0.38, 0.35, 0.33);
uniform vec3 wood : source_color = vec3(0.60, 0.57, 0.53);
uniform vec3 low : source_color = vec3(0.07, 0.06, 0.055);
uniform bool plain = false;
uniform float tall = 1.95;
uniform vec2 foot = vec2(13.0, 17.9);          // where it stands (the zone's metres): the roots have been trodden bare as far as they go
varying vec3 at;
varying vec3 nl;
varying vec2 two;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	at = VERTEX;
	nl = NORMAL;
	two = plain ? vec2(0.86, 0.40) : TANGENT.xy / max(TANGENT.z, 0.05);
}

void fragment() {
	vec2 ub = UV / vec2(0.95, 0.95);
	vec2 uw = UV.yx / vec2(1.55, 1.05);
	vec3 cb = texture(bark_a, ub).rgb;
	vec3 cw = texture(wood_a, uw).rgb;
	float lb = dot(cb, L) / bark_l;
	float lw = dot(cw, L) / wood_l;
	float open = two.x;
	float hands = plain ? 0.0 : 1.0 - smoothstep(1.35, tall, at.y + 0.16 * sin(at.x * 7.0 + at.z * 5.0));
	float trod = plain ? 0.0 : smoothstep(0.85, 1.30, length(at.xz - foot)) * smoothstep(0.60, 0.30, at.y);
	float gone = two.y + trod * 0.6 + 0.16 * (0.9 - clamp(lb, 0.0, 1.8)) + 0.05 * sin(UV.y * 9.0 + UV.x * 3.0);
	float m = smoothstep(0.525, 0.555, gone);
	float brim = smoothstep(0.43, 0.525, gone) * (1.0 - m);
	vec3 b = bark * mix(vec3(1.0), cb / max(dot(cb, L), 1e-3) * dot(vec3(1.0), L), 0.28) * mix(1.0, clamp(lb, 0.1, 2.2), 0.95);
	vec3 w = wood * mix(vec3(1.0), cw / max(dot(cw, L), 1e-3) * dot(vec3(1.0), L), 0.22) * mix(1.0, clamp(lw, 0.15, 1.9), 0.80);
	w = mix(w, w * vec3(0.66, 0.54, 0.44), max(hands, trod) * 0.75);
	vec3 col = mix(b * (1.0 + 0.25 * brim), w, m);
	col *= mix(1.0, 0.55, smoothstep(0.555, 0.535, gone) * m);                      // (the edge of the bark throws a little shade)
	col = mix(low, col, smoothstep(0.12, 0.74, open));
	float dust = smoothstep(0.55, 0.95, normalize(nl).y) * (1.0 - hands) * 0.32;
	col = mix(col, vec3(0.30, 0.28, 0.25), dust);
	ALBEDO = col;
	// the frame of the picture, out of how it lies on the screen
	vec3 N = normalize(NORMAL);
	vec3 p1 = dFdx(VERTEX), p2 = dFdy(VERTEX);
	vec2 u1 = dFdx(UV), u2 = dFdy(UV);
	vec3 q2 = cross(p2, N), q1 = cross(N, p1);
	vec3 T = q2 * u1.x + q1 * u2.x;
	vec3 B = q2 * u1.y + q1 * u2.y;
	float s = inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-12));
	vec3 nb = texture(bark_n, ub).xyz * 2.0 - 1.0;
	vec3 nw = texture(wood_n, uw).xyz * 2.0 - 1.0;
	vec2 t = mix(nb.xy * 1.05, nw.yx * mix(0.55, 0.16, hands), m);
	NORMAL = normalize(N + (T * t.x + B * t.y) * s);
	ROUGHNESS = mix(0.94, mix(0.74, 0.36, hands), m) + 0.1 * dust;
	SPECULAR = mix(0.22, 0.42, m);
	AO = mix(0.35, 1.0, smoothstep(0.2, 0.9, open));
	AO_LIGHT_AFFECT = 0.35;
}
