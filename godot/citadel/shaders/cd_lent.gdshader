shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE ROBES THAT ARE LENT (cd_ushers.gd): silk damask on a rod, high up under a roof of glass. The day comes down through it: most where it is thin (the ground of the
// pattern), less where it is thick (the figure), and less the further down the robe one looks. Each swings on its rod by itself, a finger's breadth at the hem.
// VERTEX: the rod at y 0, the robe under it. UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform vec3 tint = vec3(0.5);
uniform float tile = 0.86;
uniform float thru = 0.55;          // how much of a lamp behind it comes through
uniform float glow = 0.42;          // ... and of the day over it
uniform vec3 day = vec3(1.0);
uniform float swing = 0.012;
uniform float rough = 0.52;
varying flat float own;
varying float down;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	own = h1(floor(MODEL_MATRIX[3].xz * 7.0 + 0.5));
	down = max(-VERTEX.y, 0.0);
	float d = down * down * swing;
	VERTEX.z += d * sin(TIME * (0.46 + 0.22 * own) + own * 41.0);
	VERTEX.x += d * 0.45 * sin(TIME * (0.33 + 0.19 * own) + own * 17.0);
}

void fragment() {
	vec2 uv = UV / tile + own * vec2(0.37, 0.61);
	vec3 a = texture(alb, uv).rgb;
	float l = dot(a, vec3(0.3333)) / max(mean_l, 0.02);
	float fig = smoothstep(0.80, 1.22, l);
	vec3 c = tint * mix(0.80, 1.20, fig) * (0.90 + 0.20 * own);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	vec3 t = tint * tint * 0.35 + tint * 0.75;
	float thin = mix(1.0, 0.52, fig);
	float fall = exp(-down * 0.85);
	ALBEDO = c * (1.0 + 0.6 * rim);
	ROUGHNESS = mix(rough + 0.12, rough - 0.10, fig);
	SPECULAR = 0.34;
	BACKLIGHT = t * thru * thin;
	EMISSION = t * day * glow * thin * fall;
}
