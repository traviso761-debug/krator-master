shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Greek-key marble runner: double gold fret border framing alternating black & white veined marble panels (ref 06).
// Expects UV.x in [0..1] across runner width (via kit.panel or custom UV), UV.y in metres along runner length!

uniform sampler2D alb_w : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_w : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float runner_w = 3.6;
uniform vec3 gold_col = vec3(0.90, 0.70, 0.25);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

// 1-unit square Greek-key meander SDF mask in [0,1]x[0,1]
float greek_key_cell(vec2 p) {
	// Grid 5x5 sub-cells forming a classic interlocking meander fret
	vec2 q = clamp(floor(p * 5.0), vec2(0.0), vec2(4.0));
	int x = int(q.x);
	int y = int(q.y);
	// Outer border + spiral inward hook
	if (y == 0) return 1.0;
	if (x == 0 && y >= 1 && y <= 4) return 1.0;
	if (y == 4 && x <= 3) return 1.0;
	if (x == 3 && y >= 2 && y <= 4) return 1.0;
	if (y == 2 && x >= 2 && x <= 3) return 1.0;
	return 0.0;
}

void fragment() {
	float u = clamp(fract(UV.x), 0.0, 1.0);
	float v_m = UV.y;                     // metres along runner
	float edge = min(u, 1.0 - u);         // 0 at outer runner edge, 0.5 at centerline

	// Layout across half-width [0..0.5]:
	// 0.00..0.025: outer black frame
	// 0.025..0.042: outer gold fillet
	// 0.042..0.145: Greek-key fret band (gold on black)
	// 0.145..0.162: inner gold fillet
	// 0.162..0.220: veined white Calacatta border
	// 0.220..0.236: inner panel gold frame
	// 0.236..0.500: central coffered panels alternating veined black & white marble every 2.4 m!

	float is_gold = 0.0;
	float is_white = 0.0;

	if (edge < 0.025) {
		is_white = 0.0;
	} else if (edge < 0.042) {
		is_gold = 1.0;
	} else if (edge < 0.145) {
		float ku = (edge - 0.042) / (0.145 - 0.042);
		float kv = fract(v_m / (runner_w * 0.115));
		is_gold = greek_key_cell(vec2(ku, kv));
		is_white = 0.0;
	} else if (edge < 0.162) {
		is_gold = 1.0;
	} else if (edge < 0.220) {
		is_white = 1.0;
	} else if (edge < 0.236) {
		is_gold = 1.0;
	} else {
		float cell_v = fract(v_m / 2.6);
		float panel_edge = min(cell_v, 1.0 - cell_v);
		if (panel_edge < 0.026) {
			is_gold = 1.0;
		} else if (panel_edge < 0.16) {
			is_white = 1.0;
		} else if (panel_edge < 0.184) {
			is_gold = 1.0;
		} else {
			is_white = 0.0;
		}
	}

	vec2 wuv = wpos.xz / 2.4;
	vec3 aw = texture(alb_w, wuv).rgb * vec3(1.04, 1.02, 0.98);
	vec3 ab = texture(alb_b, wuv * 1.15).rgb * vec3(0.68, 0.70, 0.74);
	float rw = texture(rgh_w, wuv).r;
	float rb = texture(rgh_b, wuv * 1.15).r;

	vec3 stone_a = mix(ab, aw, is_white);
	float stone_r = clamp(mix(rb, rw, is_white) * 0.30, 0.08, 0.42);

	ALBEDO = mix(stone_a, gold_col, is_gold);
	ROUGHNESS = mix(stone_r, 0.18, is_gold);
	METALLIC = is_gold * 0.95;
	SPECULAR = mix(0.65, 0.90, is_gold);
}
