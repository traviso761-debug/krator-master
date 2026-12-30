shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Angular white-over-black chevron marble banding with spun-gold joints (refs 03 & 05).
// Wraps cylindrical drums and vaulted ribs by azimuth angle around Y.

uniform sampler2D alb_w : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_w : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_w : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D alb_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_b : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_b : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float chev_count = 16.0;    // zigzag peaks around 360 deg
uniform float chev_amp = 0.85;      // vertical peak-to-trough amplitude in metres
uniform float course_h = 0.54;      // cycle height in metres
uniform float white_frac = 0.66;
uniform float gold_w = 0.018;
uniform float tile_m = 2.6;
uniform vec3 gold_col = vec3(0.86, 0.66, 0.24);

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float ang = atan(wpos.z, wpos.x);
	float u_ang = (ang / 6.2831853 + 0.5) * chev_count;
	float zig = abs(fract(u_ang) * 2.0 - 1.0) * chev_amp;
	float coord = wpos.y + zig;

	float ph = fract(coord / course_h);
	float d_joint = min(min(ph, 1.0 - ph), abs(ph - white_frac)) * course_h;
	float fw = max(fwidth(coord), 0.002);

	float is_black = smoothstep(white_frac - fw / course_h, white_frac + fw / course_h, ph)
		* (1.0 - smoothstep(1.0 - fw / course_h, 1.0, ph));
	float is_gold = 1.0 - smoothstep(gold_w * 0.5 - fw * 0.6, gold_w * 0.5 + fw * 0.6, d_joint);

	vec3 an = abs(wnrm);
	vec2 wuv = (an.x > an.z) ? wpos.zy : wpos.xy;
	vec2 uv = wuv / tile_m;

	vec3 aw = texture(alb_w, uv).rgb * vec3(1.04, 1.02, 0.98);
	vec3 ab = texture(alb_b, uv * 1.1).rgb * vec3(0.72, 0.74, 0.78);
	vec3 nw = texture(nrm_w, uv).rgb;
	vec3 nb = texture(nrm_b, uv * 1.1).rgb;
	float rw = texture(rgh_w, uv).r;
	float rb = texture(rgh_b, uv * 1.1).r;

	ALBEDO = mix(mix(aw, ab, is_black), gold_col, is_gold);
	NORMAL_MAP = mix(mix(nw, nb, is_black), vec3(0.5, 0.5, 1.0), is_gold);
	NORMAL_MAP_DEPTH = 0.22;
	ROUGHNESS = mix(clamp(mix(rw, rb, is_black) * 0.40, 0.10, 0.60), 0.22, is_gold);
	METALLIC = is_gold * 0.94;
	SPECULAR = mix(0.55, 0.85, is_gold);
}
