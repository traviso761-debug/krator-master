shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
// HANDS ON A WALL: many of them, one draw call. Each is a card with its own colour (COLOR) and, in its custom data, which of the four prints it is (x), how
// wet the hand was (y) and a number of its own (z). The pictures are tex/hands.png (tools/make_hands.py), four in a row; or tex/wheels.png, eight.
uniform sampler2D prints : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float cells = 4.0;
uniform float k = 0.92;
uniform float whole = 0.0;              // 1: it is a drawing. What of a line is too fine for the eye is grey there, and not gone: a hand may lose a finger to the wall, and a wheel no spoke
varying flat vec4 own;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

void vertex() { own = INSTANCE_CUSTOM; }

void fragment() {
	float q = floor(own.x * cells);
	float ink = texture(prints, vec2((q + clamp(UV.x, 0.01, 0.99)) / cells, UV.y)).r;
	float dry = vn(UV * 22.0 + own.z * 91.0) * 0.6 + vn(UV * 60.0 + own.z * 37.0) * 0.4;
	float a = smoothstep(0.30, 0.44, ink * mix(0.72 + 0.55 * dry, 1.0, own.y));
	float much = mix(0.55, 1.0, own.y);
	if (whole > 0.0) {
		float far = smoothstep(0.004, 0.016, fwidth(UV.y));      // (a line is a thirtieth of the card)
		float d = ink * mix(0.86 + 0.28 * dry, 1.0, own.y);
		a = mix(smoothstep(0.10, 0.42, d), min(d * 2.1, 1.0), far);
		much = mix(0.80, 1.0, own.y);
	}
	ALBEDO = COLOR.rgb;
	ALPHA = a * k * much;
	ROUGHNESS = mix(0.75, 0.45, own.y);
	SPECULAR = 0.35;
}
