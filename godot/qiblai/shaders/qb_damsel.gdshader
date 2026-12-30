shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI SULTAN'S HONOR APSE MURAL (`qb_damsel.gdshader` — Pass 10 canonical Broken Wheel restoration).
// Samples `damsel-mural` thangka painting (768x1024, aspect 0.75) and cleanly carves an unmistakable 60-degree
// fractured upper-right rim gap matching the 3D Broken Wheel finials & Council Altar right in front of it!
// Overpaints the broken arc with hand-painted deep lapis indigo sky pigment + aged canvas weave + subtle
// celestial starlight wisps + antique bronze-and-gold severed rim caps.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float normal_scale = 0.55;

float h21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 43.2);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x),
		mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	// NOTE: SnKit.panel() encodes UV.x = pid + [0..1], so fract(UV.x) recovers [0..1] cleanly!
	vec2 uv = vec2(fract(UV.x), clamp(UV.y, 0.001, 0.999));
	vec3 col = texture(alb, uv).rgb;
	vec3 nm = texture(nrm, uv).rgb;

	// Exact measured geometry of the golden wheel in 768x1024 `damsel-mural/albedo.jpg` (aspect = 0.75):
	// Hub center = (0.500, 0.273); outer golden rim + protruding 1:30 jewel finial sits at r = 0.174..0.326.
	vec2 d = vec2((uv.x - 0.500) * 0.75, 0.273 - uv.y);
	float r = length(d);
	float ang = atan(d.y, d.x);  // 0 = 3:00, PI/4 (0.785) = 1:30 upper-right, PI/2 (1.571) = 12:00

	// Bold, unmistakable ~62-degree canonical upper-right fracture arc (from 13 deg above 3:00 to 75 deg right of 12:00)!
	// Removes the entire outer rim arc + 1:30 rim finial, leaving the inner 1:30 golden spoke reaching cleanly into open lapis sky!
	float a0 = 0.22;
	float a1 = 1.32;
	float in_ang = smoothstep(a0 - 0.028, a0 + 0.028, ang) * (1.0 - smoothstep(a1 - 0.028, a1 + 0.028, ang));
	// Cut outer rim + protruding 1:30 outer jewel cleanly (`r = 0.172..0.328`) while keeping hub & inner spoke intact!
	float in_rim = smoothstep(0.168, 0.184, r) * (1.0 - smoothstep(0.312, 0.332, r));
	// Also slightly shorten the 1:30 spoke tip (`r > 0.155` around `ang = 0.785 ± 0.16`) so it terminates gracefully before the void!
	float spoke_tip = smoothstep(0.150, 0.168, r) * smoothstep(0.58, 0.70, ang) * (1.0 - smoothstep(0.88, 1.00, ang));
	float gap_mask = clamp(max(in_ang * in_rim, spoke_tip * (1.0 - smoothstep(0.22, 0.26, r))), 0.0, 1.0);

	if (gap_mask > 0.005) {
		// Authentic hand-painted deep cobalt-lapis indigo thangka sky + aged mineral pigment mottling & fine linen canvas grain!
		float n_pig = vn(uv * 28.0) * 0.6 + vn(uv * 64.0 + 4.7) * 0.4;
		float weave = 0.94 + 0.06 * sin(uv.x * 420.0) * sin(uv.y * 560.0);
		vec3 lapis_base = mix(vec3(0.015, 0.048, 0.165), vec3(0.036, 0.095, 0.255), n_pig) * weave;
		// Delicate distant starlight & faint indigo-silver cosmic wisp drifting through the broken station gap!
		float wisp = smoothstep(0.58, 0.92, vn(uv * 16.0 + vec2(2.3, -1.7))) * smoothstep(0.30, 0.21, r) * smoothstep(0.17, 0.22, r);
		vec3 sky_patch = lapis_base + vec3(0.045, 0.075, 0.135) * wisp;
		col = mix(col, sky_patch, gap_mask);
		nm = mix(nm, vec3(0.5, 0.5, 1.0), gap_mask * 0.85);
	}

	// Crisp hand-painted dark bronze-and-gold fractured end-caps sealing BOTH severed rim ends (`a0` and `a1`)!
	float cap_r = smoothstep(0.184, 0.198, r) * (1.0 - smoothstep(0.258, 0.272, r));
	float cap_a0 = exp(-pow((ang - a0) / 0.024, 2.0));
	float cap_a1 = exp(-pow((ang - a1) / 0.024, 2.0));
	float cap = clamp((cap_a0 + cap_a1) * cap_r, 0.0, 1.0);
	col = mix(col, vec3(0.24, 0.14, 0.04), cap * 0.92);

	ALBEDO = col;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = normal_scale;
	ROUGHNESS = 0.68;
	METALLIC = 0.06;
	SPECULAR = 0.18;
}
