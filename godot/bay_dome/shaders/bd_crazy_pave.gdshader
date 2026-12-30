shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Voronoi crazy paving of irregular veined white & black marble slabs with gleaming gold joints (ref 04).
// White-over-black ~65% Calacatta white, ~35% Nero black, world-XZ aligned.

uniform sampler2D alb_w : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_w : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_w : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D alb_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float cell_m = 1.55;         // average marble slab size in metres
uniform float white_share = 0.65;    // 65% white over black
uniform float gold_joint = 0.036;    // gold joint width in Voronoi distance units
uniform float tile_m = 2.8;
uniform float rough_mul = 0.34;
uniform vec3 gold_col = vec3(0.86, 0.66, 0.23);

varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 hash2(vec2 p) {
	p = mod(p, 512.0);
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

void fragment() {
	vec2 p = wpos.xz / cell_m;
	vec2 ip = floor(p);
	vec2 fp = fract(p);

	float md = 8.0;
	vec2 mr = vec2(0.0);
	vec2 mg = vec2(0.0);
	vec2 best_id = vec2(0.0);

	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = 0.15 + 0.70 * hash2(ip + g);
			vec2 r = g + o - fp;
			float d = dot(r, r);
			if (d < md) {
				md = d;
				mr = r;
				mg = g;
				best_id = ip + g;
			}
		}
	}

	// True perpendicular distance to nearest Voronoi cell border
	float edge_d = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = mg + vec2(float(x), float(y));
			vec2 o = 0.15 + 0.70 * hash2(ip + g);
			vec2 r = g + o - fp;
			if (dot(mr - r, mr - r) > 0.0001) {
				edge_d = min(edge_d, dot(0.5 * (mr + r), normalize(r - mr)));
			}
		}
	}

	vec2 h = hash2(best_id + vec2(17.3, 5.1));
	float is_black = step(white_share, h.x);

	float fw = max(length(fwidth(p)), 0.002);
	float is_gold = 1.0 - smoothstep(gold_joint - fw, gold_joint + fw, edge_d);
	float bevel = smoothstep(gold_joint, gold_joint + 0.045, edge_d);

	// Per-slab rotated vein UV so each irregular stone looks uniquely cut
	float ang = h.y * 6.283185;
	mat2 rot = mat2(vec2(cos(ang), -sin(ang)), vec2(sin(ang), cos(ang)));
	vec2 suv = (rot * (wpos.xz / tile_m)) + h;

	vec3 aw = texture(alb_w, suv).rgb * vec3(1.02, 1.00, 0.96) * mix(0.92, 1.04, fract(h.x * 7.1));
	vec3 ab = texture(alb_b, suv * 1.1).rgb * vec3(0.68, 0.70, 0.74) * mix(0.86, 1.12, fract(h.y * 5.3));
	vec3 nw = texture(nrm_w, suv).rgb;
	vec3 nb = texture(nrm_b, suv * 1.1).rgb;
	float rw = texture(rgh_w, suv).r;
	float rb = texture(rgh_b, suv * 1.1).r;

	vec3 stone_a = mix(aw, ab, is_black) * mix(0.88, 1.0, bevel);
	float stone_r = clamp(mix(rw, rb, is_black) * rough_mul, 0.09, 0.50);

	ALBEDO = mix(stone_a, gold_col, is_gold);
	NORMAL_MAP = mix(mix(nw, nb, is_black), vec3(0.5, 0.5, 1.0), is_gold);
	NORMAL_MAP_DEPTH = 0.22;
	ROUGHNESS = mix(stone_r, 0.20, is_gold);
	METALLIC = is_gold * 0.95;
	SPECULAR = mix(0.62, 0.88, is_gold);
}
