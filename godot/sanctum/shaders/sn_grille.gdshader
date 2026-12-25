shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
#define SMOOTH 1
#if SMOOTH == 1
render_mode depth_prepass_alpha;      // (a bar covers as much of a pixel as it covers: sn_leaf.gdshader has why. Off: --fx-off=sn_edges)
#endif
// AN OPENWORK PARAPET on one flat plate: upright bars, and in each panel the stepped lozenge with a shut eye in it that every rail in
// the house has (sn_parts.gd rail): it is there where the bars change direction, and every slat of it ends on an upright. (It was drawn
// over the uprights once, four bars across seven, and nobody could read it.) UV is metres along it and up it. Cut out near by; from across the well, where a bar would be less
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
	vec2 p = vec2(abs((fract(uv.x / panel) - 0.5) * panel), abs(uv.y));      // (a quad's v runs down)
	float g = panel * 0.1;
	float dy = abs(p.y - high * 0.5);
	float d = bar(p, vec2(panel * 0.5, high * 0.5), vec2(0.026, high));
	d = min(d, bar(p, vec2(0.0, 0.035), vec2(panel, 0.022)));
	d = min(d, bar(p, vec2(0.0, high - 0.03), vec2(panel, 0.018)));
	for (int j = 1; j < 5; j++) {      // the uprights, each cut where the figure is wider than it
		d = min(d, max(abs(p.x - g * float(j)) - 0.0075, (j < 4 ? 0.09 * float(4 - j) : -1.0) - dy));
	}
	for (int q = 0; q < 9; q++) {      // the slats, two to a step
		float y = 0.045 * float(q);
		float hw = g * clamp(floor(5.001 - y / 0.09), 1.0, 4.0);
		d = min(d, max(p.x - hw - 0.0075, abs(dy - y) - (q == 0 ? 0.014 : 0.006)));
	}
	return d;
}

void fragment() {
	float w = max(fwidth(UV.x), fwidth(UV.y));
	float d = figure(UV);
	float far = max(1.0 - open, smoothstep(shut.x, shut.y, w));
	ALPHA = max(smoothstep(0.5 * w, -0.5 * w, d), far);
#if SMOOTH == 0
	ALPHA_SCISSOR_THRESHOLD = 0.5;
#endif
	vec3 a = texture(alb, UV / tile).rgb;
	ALBEDO = a * tint * mix(1.0, 0.55, far);
	// the bars are drawn round: their edges turn away
	float e = 0.004;
	vec2 g = vec2(figure(UV + vec2(e, 0.0)) - d, figure(UV + vec2(0.0, e)) - d) / e;
	NORMAL_MAP = vec3(0.5 + 0.5 * g * smoothstep(-0.010, 0.0, d) * (1.0 - far) * 0.7, 1.0);
	ROUGHNESS = clamp(texture(rgh, UV / tile).r * rough_mul + rough_add, 0.05, 1.0);
	METALLIC = metal;
}
