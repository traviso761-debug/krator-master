shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI BOTANICAL CARDS: smooth alpha-antialiased 3x3 leaf/blossom/lotus cards preserving full crimson/gold/white/violet botanical hues.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 grid = vec2(3.0, 3.0);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform float pin = 1.0;
uniform float sway = 0.025;
uniform float back = 0.45;
uniform float cut = 0.38;

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = pin > 1.5 ? UV.y * UV.y : (pin > 0.5 ? (1.0 - UV.y) : 1.0);
	float ph = w.x * 0.6 + w.z * 0.8 + w.y * 0.3;
	VERTEX += vec3(sin(TIME * 1.15 + ph), 0.25 * sin(TIME * 1.7 + ph * 1.4), cos(TIME * 0.95 + ph * 1.2)) * sway * k;
}

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(clamp(fract(UV.x), 0.014, 0.986), clamp(UV.y, 0.014, 0.986));
	vec2 c = floor(vec2(h1(id) * grid.x, h1(id + 17.0) * grid.y));
	vec2 gx = dFdx(vec2(UV.x, UV.y)) / grid;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) / grid;
	float far = max(length(gx), length(gy)) * 1024.0;
	float hold = min(1.0, 14.0 / max(far, 1e-3));
	vec4 t = textureGrad(alb, (c + u) / grid, gx * hold, gy * hold);
	float l = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(l), t.rgb, sat) * tint * (0.82 + 0.32 * h1(id + 5.0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = ALBEDO * back;
	ROUGHNESS = 0.82;
	SPECULAR = 0.16;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = max(cut - 0.22, 0.04);
	ALPHA_ANTIALIASING_EDGE = 0.22;
	ALPHA_TEXTURE_COORDINATE = UV / grid * vec2(textureSize(alb, 0)) * hold;
}
