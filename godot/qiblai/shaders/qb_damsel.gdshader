shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI SULTAN'S HONOR APSE MURAL (`qb_damsel.gdshader` — Pass 8 canonical Broken Wheel restoration).
// Samples `damsel-mural` thangka painting and seamlessly paints the canonical Eight-Spoked BROKEN Wheel
// upper-right rim fracture (ang 24°..72°), filling the gap with the painting's own lapis-sky brushwork
// and dark antique-bronze fracture end-caps so the mural matches the 3D Broken Wheel altar in front of it!
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float normal_scale = 0.55;

void fragment() {
	// NOTE: SnKit.panel() encodes UV.x = pid + [0..1], so fract(UV.x) recovers [0..1] cleanly!
	vec2 uv = vec2(fract(UV.x), clamp(UV.y, 0.001, 0.999));
	vec3 col = texture(alb, uv).rgb;
	vec3 nm = texture(nrm, uv).rgb;

	// Exact measured pixel geometry of the golden wheel in 768x1024 `damsel-mural/albedo.jpg` (aspect = 0.75):
	// Center = (0.500, 0.2734); outer rim band sits at r_norm = 0.194..0.282 (normalized to height).
	vec2 d = vec2((uv.x - 0.500) * 0.75, 0.2734 - uv.y);
	float r = length(d);
	float ang = atan(d.y, d.x);  // 0 = 3 o'clock, PI/4 = 1:30 upper-right, PI/2 = 12 o'clock

	// Canonical fractured upper-right rim gap between 12 o'clock and 3 o'clock (spanning ~44 deg around 1:30!)
	// Leaves the inner 1:30 golden lotus spoke intact reaching gracefully into the open blue sky gap!
	float a0 = 0.42;
	float a1 = 1.24;
	float in_ang = smoothstep(a0 - 0.035, a0 + 0.035, ang) * (1.0 - smoothstep(a1 - 0.035, a1 + 0.035, ang));
	float in_rim = smoothstep(0.184, 0.198, r) * (1.0 - smoothstep(0.276, 0.292, r));
	// Only overpaint the golden wheel & jewel boss pixels inside the gap (preserving white swirling clouds outside!)
	float gap_mask = in_ang * in_rim;

	if (gap_mask > 0.005) {
		// Sample clean hand-painted lapis sky texture from the painting's own clear upper-left sky field (mirrored subtly)
		vec2 sky_uv = clamp(vec2(0.14 + fract(uv.x * 2.1) * 0.11, 0.08 + fract(uv.y * 2.3) * 0.12), vec2(0.02), vec2(0.98));
		vec3 lapis_sky = texture(alb, sky_uv).rgb;
		// Keep subtle aged canvas pigment variation matching local sky surround
		vec3 sky_patch = mix(lapis_sky, vec3(0.07, 0.14, 0.30), 0.28);
		col = mix(col, sky_patch, gap_mask);
		nm = mix(nm, vec3(0.5, 0.5, 1.0), gap_mask * 0.7);
	}

	// Hand-painted antique bronze-gold fracture collar caps sealing the two severed rim ends (`a0` and `a1`)!
	float cap_r = smoothstep(0.190, 0.202, r) * (1.0 - smoothstep(0.256, 0.268, r));
	float cap_a0 = exp(-pow((ang - a0) / 0.026, 2.0));
	float cap_a1 = exp(-pow((ang - a1) / 0.026, 2.0));
	float cap = clamp((cap_a0 + cap_a1) * cap_r, 0.0, 1.0);
	col = mix(col, vec3(0.28, 0.18, 0.06), cap * 0.85);

	ALBEDO = col;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = 0.68;
	METALLIC = 0.06;
	SPECULAR = 0.18;
}
