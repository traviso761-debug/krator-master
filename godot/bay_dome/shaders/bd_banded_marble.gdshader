shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// World-Y aligned 2:1 white-over-black veined marble banding with razor-thin spun-gold mortar fillets.
// Wraps circular drums, arches, soffits, and piers continuously without texture sliding (STYLE.md rule 2).

uniform sampler2D alb_w : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_w : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_w : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D alb_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float course_h = 0.56;       // total cycle height in metres (white + black)
uniform float white_frac = 0.667;    // ~2:1 white over black (Bay Dome canonical balance)
uniform float gold_w = 0.018;        // spun-gold fillet width in metres
uniform float y_offset = 0.0;
uniform float tile_m = 2.8;
uniform float rough_mul = 0.42;
uniform float nscale = 0.20;
uniform float spec = 0.55;
uniform vec3 gold_col = vec3(0.86, 0.66, 0.24);
uniform float band_mode = 0.0;       // 0.0 = horizontal world-Y, 1.0 = radial concentric rings in XZ

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	// Triplanar-blended vein UVs from world coordinates so curved surfaces never stretch
	vec3 an = abs(wnrm);
	vec2 wuv = (an.y > 0.7) ? wpos.xz : ((an.x > an.z) ? wpos.zy : wpos.xy);
	vec2 uv = wuv / tile_m;

	float coord = (band_mode > 0.5) ? length(wpos.xz) : (wpos.y + y_offset);
	float ph = fract(coord / course_h);
	float d_edge0 = min(ph, 1.0 - ph) * course_h;
	float d_edge1 = abs(ph - white_frac) * course_h;
	float d_joint = min(d_edge0, d_edge1);

	float fw = max(fwidth(coord), 0.0015);
	float is_black = smoothstep(white_frac - fw / course_h, white_frac + fw / course_h, ph)
		* (1.0 - smoothstep(1.0 - fw / course_h, 1.0, ph));
	float is_gold = 1.0 - smoothstep(gold_w * 0.5 - fw * 0.6, gold_w * 0.5 + fw * 0.6, d_joint);

	// Slight per-course vein shift so adjacent courses read as individually cut slabs
	float cid = floor(coord / course_h);
	vec2 shift = vec2(fract(sin(cid * 12.9898) * 43758.5453), fract(sin(cid * 78.233) * 23421.631)) * 0.73;

	vec3 aw = texture(alb_w, uv + shift).rgb;
	vec3 nw = texture(nrm_w, uv + shift).rgb;
	float rw = texture(rgh_w, uv + shift).r;

	vec3 ab = texture(alb_b, uv * 1.08 + shift.yx).rgb;
	vec3 nb = texture(nrm_b, uv * 1.08 + shift.yx).rgb;
	float rb = texture(rgh_b, uv * 1.08 + shift.yx).r;

	// Lift Calacatta cleanly sun-bleached cool ivory-white; keep Nero deep rich obsidian-veined black
	aw = mix(vec3(dot(aw, vec3(0.3, 0.59, 0.11))), aw, 0.48) * vec3(1.01, 1.01, 1.02);
	ab = ab * vec3(0.70, 0.72, 0.76);

	vec3 stone_a = mix(aw, ab, is_black);
	vec3 stone_n = mix(nw, nb, is_black);
	float stone_r = clamp(mix(rw, rb, is_black) * rough_mul, 0.10, 0.65);

	ALBEDO = mix(stone_a, gold_col, is_gold);
	NORMAL_MAP = mix(stone_n, vec3(0.5, 0.5, 1.0), is_gold);
	NORMAL_MAP_DEPTH = nscale;
	ROUGHNESS = mix(stone_r, 0.22, is_gold);
	METALLIC = is_gold * 0.94;
	SPECULAR = mix(spec, 0.85, is_gold);
}
