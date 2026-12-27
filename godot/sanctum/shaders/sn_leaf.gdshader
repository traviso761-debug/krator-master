shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// LEAVES ON CARDS: a card.* set of the library (one plant, or a sheet of nine), each card its own cell by its number (the whole part
// of UV.x, sn_kit.panel). pin: 0 the whole card moves (a tree's sprig), 1 rooted at its foot, 2 hung from its head.
// Cut hard, a hanging plant across the well ended in a pepper of single pixels and every leaf near by had teeth. Its edge is blended now, as in the
// rest of the game (godot/shaders/foliage.gdshader); drawn with the glass because of that, and before it (sn_mats.gd). Off: --fx-off=sn_edges
#define SMOOTH 1
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 grid = vec2(3.0, 3.0);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform float pin = 0.0;
uniform float sway = 0.03;
uniform float back = 0.5;
uniform float cut = 0.36;

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = pin > 1.5 ? UV.y * UV.y : (pin > 0.5 ? (1.0 - UV.y) : 1.0);
	float ph = w.x * 0.7 + w.z * 0.9 + w.y * 0.35;
	VERTEX += vec3(sin(TIME * 1.1 + ph), 0.35 * sin(TIME * 1.7 + ph * 1.7), cos(TIME * 0.9 + ph * 1.3)) * sway * k;
}

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(clamp(fract(UV.x), 0.012, 0.988), clamp(UV.y, 0.012, 0.988));
	vec2 c = floor(vec2(h1(id) * grid.x, h1(id + 17.0) * grid.y));
	vec2 gx = dFdx(vec2(UV.x, UV.y)) / grid;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) / grid;
	float far = max(length(gx), length(gy)) * 1024.0;
	float hold = min(1.0, 14.0 / max(far, 1e-3));          // (a card seen on edge asked for a picture so small that the whole of it was one pale leaf)
	vec4 t = textureGrad(alb, (c + u) / grid, gx * hold, gy * hold);
	float lod = log2(min(far, 14.0) + 1.0);
	float rd = max(0.0, t.r - max(t.g, t.b) * 1.12);      // no red in this house, and its gardens know it: a red vein turns to straw
	t.rgb += vec3(-0.35, 0.42, 0.05) * rd;
	float l = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(l), t.rgb, sat) * tint * (0.78 + 0.44 * h1(id + 5.0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;      // undoes the engine's own turn: a card keeps its crown's normal from both sides
	BACKLIGHT = ALBEDO * back;
	ROUGHNESS = 0.62;
	SPECULAR = 0.28;
#if SMOOTH == 1
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = max(cut - 0.25, 0.02);      // (the engine adds the two: the leaf ends where it did)
	ALPHA_ANTIALIASING_EDGE = 0.25;
	ALPHA_TEXTURE_COORDINATE = UV / grid * vec2(textureSize(alb, 0)) * hold;
#else
	ALPHA = t.a * (1.0 + 0.18 * lod);
	ALPHA_SCISSOR_THRESHOLD = cut;
#endif
}
