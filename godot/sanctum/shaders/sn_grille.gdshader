shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// AN OPENWORK PARAPET on one flat plate: upright bars, and in each panel the stepped lozenge with a shut eye in it that every rail in
// the house has (sn_parts.gd rail). UV is metres along it and up it. Cut out near by; from across the well, where a bar would be less
// than a pixel, it closes to the dark band it is seen as, so nothing crawls. Off: the plate is solid (--fx-off=sn_grille).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.6;
uniform vec3 tint = vec3(1.0);
uniform float mean_l = 0.5;
uniform float metal = 0.5;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float panel = 1.3333;           // a panel's width
uniform float high = 0.94;
uniform float open = 1.0;
uniform vec2 shut = vec2(0.020, 0.060); // the size of a pixel, in metres, from which it begins to close, and has closed

float bar(vec2 p, vec2 c, vec2 h) { vec2 d = abs(p - c) - h; return max(d.x, d.y); }

float figure(vec2 uv) {
	vec2 p = vec2((fract(uv.x / panel) - 0.5) * panel, abs(uv.y));      // (a quad's v runs down)
	float w = panel;
	float d = bar(p, vec2(sign(p.x) * w * 0.5, high * 0.5), vec2(0.026, high));
	d = min(d, bar(p, vec2(0.0, 0.035), vec2(w, 0.022)));
	d = min(d, bar(p, vec2(0.0, high - 0.03), vec2(w, 0.018)));
	for (int i = 0; i < 7; i++) {      // the uprights, close at the posts and wider toward the middle, none behind the eye
		float x = w * (0.462 - 0.052 * float(i) - 0.0052 * float(i * i));
		d = min(d, abs(abs(p.x) - x) - 0.0075);
	}
	for (int i = 0; i < 4; i++) {
		float hw = w * 0.5 * (0.24 + 0.19 * float(i));
		float dy = 0.355 - 0.088 * float(i);
		d = min(d, bar(vec2(p.x, abs(p.y - high * 0.5)), vec2(0.0, dy), vec2(hw, 0.0125)));
	}
	d = min(d, bar(p, vec2(0.0, high * 0.5), vec2(w * 0.13, 0.016)));
	return d;
}

void fragment() {
	float w = max(fwidth(UV.x), fwidth(UV.y));
	float d = figure(UV);
	float far = max(1.0 - open, smoothstep(shut.x, shut.y, w));
	ALPHA = max(smoothstep(0.5 * w, -0.5 * w, d), far);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	vec3 a = texture(alb, UV / tile).rgb;
	ALBEDO = a * tint * mix(1.0, 0.55, far);
	// the bars are drawn round: their edges turn away
	float e = 0.004;
	vec2 g = vec2(figure(UV + vec2(e, 0.0)) - d, figure(UV + vec2(0.0, e)) - d) / e;
	NORMAL_MAP = vec3(0.5 + 0.5 * g * smoothstep(-0.010, 0.0, d) * (1.0 - far) * 0.7, 1.0);
	ROUGHNESS = clamp(texture(rgh, UV / tile).r * rough_mul + rough_add, 0.05, 1.0);
	METALLIC = metal;
}
