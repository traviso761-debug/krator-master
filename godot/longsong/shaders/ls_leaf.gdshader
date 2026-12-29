shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// LEAVES, BLOSSOM, BLADES: cut out of a picture (UV: the picture's own), lit as the crown is and not as each leaf lies, and let through what falls on their other side.
// They stir: the higher over their own root, the more.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint = vec3(1.0);
uniform vec3 tint2 = vec3(1.0);         // ... and this, for whatever stands somewhere else
uniform float sat = 1.0;
uniform float through = 0.45;
uniform float cut = 0.38;
uniform float sway = 0.05;
uniform float high = 4.5;
uniform float rough = 0.82;
uniform float under = 0.62;             // how dark it is inside the crown, low down
uniform float hold = 0.0;               // 1: not a leaf of it moves
varying float vary_k;
varying float low_k;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float up = clamp(VERTEX.y / high, 0.0, 1.2);
	float t = TIME * (1.0 - hold);
	float gust = 0.55 + 0.45 * sin(t * 0.31 + o.x * 0.05 + o.z * 0.04);
	vec3 d = vec3(sin(t * 1.1 + w.x * 0.6 + w.z * 0.5) + 0.5 * sin(t * 2.7 + w.z * 2.1), 0.25 * sin(t * 1.9 + w.x * 1.7), cos(t * 0.9 + w.z * 0.7 - w.x * 0.4) + 0.5 * sin(t * 3.1 + w.x * 2.4));
	VERTEX += (inverse(mat3(MODEL_MATRIX)) * d) * sway * up * up * gust * (1.0 - hold);
	vary_k = h1(floor(o.xz * 3.0) + 5.0);
	low_k = up;
}

void fragment() {
	vec4 a = texture(alb, UV);
	vec2 px = fwidth(UV) * vec2(textureSize(alb, 0));
	float mip = max(0.0, 0.5 * log2(max(dot(px, px), 1e-6)));
	float al = a.a * (1.0 + mip * 0.28);      // (small on the picture, a crown would go bald)
	if (al < cut) { discard; }
	vec3 c = a.rgb;
	c = mix(vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), c, sat) * mix(tint, tint2, vary_k);
	c *= mix(under, 1.0, smoothstep(0.25, 0.95, low_k));
	ALBEDO = c;
	BACKLIGHT = c * through;
	ROUGHNESS = rough;
	SPECULAR = 0.25;
	NORMAL = normalize(FRONT_FACING ? NORMAL : -NORMAL);      // (the way the crown looks, on both of its sides)
}
