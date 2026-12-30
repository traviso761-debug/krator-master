shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Ceremonial court paving: rounded white Calacatta stone cushions set in black marble with inlaid gold coins (ref 08).

uniform sampler2D alb_w : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_w : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_w : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D alb_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float tile_size = 1.15;
uniform float tile_m = 2.6;
uniform vec3 gold_col = vec3(0.88, 0.68, 0.24);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float sd_rounded_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
}

void fragment() {
	vec2 g = wpos.xz / tile_size;
	vec2 id = floor(g);
	vec2 f = fract(g) - 0.5;

	float fw = max(length(fwidth(g)), 0.002);
	// Rounded white stone slab occupying the interior of each cell
	float d_slab = sd_rounded_box(f, vec2(0.405, 0.405), 0.105);
	float is_white = 1.0 - smoothstep(-fw, fw, d_slab);

	// Gold coins inlaid at the four cell corners (centered on grid vertices)
	vec2 cf = fract(g + 0.5) - 0.5;
	float d_coin = length(cf) - 0.088;
	float is_coin = 1.0 - smoothstep(-fw, fw, d_coin);
	float coin_rim = (1.0 - smoothstep(-fw, fw, abs(d_coin + 0.014) - 0.008)) * is_coin;

	vec2 uv = wpos.xz / tile_m;
	vec2 shift = fract(sin(id * vec2(12.989, 78.233)) * 43758.5) * 0.6;
	vec3 aw = texture(alb_w, uv + shift).rgb * vec3(1.03, 1.01, 0.98);
	vec3 nw = texture(nrm_w, uv + shift).rgb;
	float rw = texture(rgh_w, uv + shift).r;

	vec3 ab = texture(alb_b, uv * 1.2).rgb * vec3(0.55, 0.58, 0.62);
	float rb = texture(rgh_b, uv * 1.2).r;

	vec3 base_a = mix(ab, aw, is_white);
	float base_r = clamp(mix(rb * 0.65, rw * 0.36, is_white), 0.12, 0.72);

	vec3 final_coin = gold_col * mix(1.0, 0.75, coin_rim);
	ALBEDO = mix(base_a, final_coin, is_coin);
	NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), nw, is_white * (1.0 - is_coin));
	NORMAL_MAP_DEPTH = 0.22;
	ROUGHNESS = mix(base_r, 0.22, is_coin);
	METALLIC = is_coin * 0.95;
	SPECULAR = mix(0.55, 0.88, is_coin);
}
