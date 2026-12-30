shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
// TRANSLUCENT COLOURED GLASS (Lobby sand & teal patchwork front + Hall of the Device bronze-ribbed dome).
// Replaces opaque boards with true sun-lit stained panes (deeper at grazing angles, subtle lead-mullion grid).

uniform vec3 tint_a : source_color = vec3(0.86, 0.72, 0.44);     // warm desert sand amber
uniform vec3 tint_b : source_color = vec3(0.18, 0.62, 0.60);     // glazed Xanadu teal
uniform float mix_b = 0.5;                                       // 0 = sand, 1 = teal, 0.5 = patchwork
uniform float alpha_base = 0.34;
uniform float sun_glow = 0.35;                                   // modulated by hour!
uniform float day_lit = 1.0;                                     // darkens glass cleanly at night!
uniform vec2 pane_size = vec2(1.1, 1.4);

varying vec3 lp;

float h21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec2 gp = vec2(lp.x + lp.z, lp.y) / pane_size;
	vec2 cell = floor(gp);
	vec2 f = fract(gp);
	float bar = 1.0 - smoothstep(0.025, 0.055, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y)));
	float pick = step(1.0 - mix_b, h21(cell));
	vec3 glass_col = mix(tint_a, tint_b, pick) * (0.86 + 0.24 * h21(cell + 17.3));
	float ndv = clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0);
	float fres = (1.0 - ndv) * (1.0 - ndv);

	vec3 bronze_bar = vec3(0.18, 0.14, 0.09);
	ALBEDO = mix(glass_col * clamp(day_lit, 0.10, 1.0), bronze_bar, bar);
	ALPHA = mix(clamp(alpha_base + fres * 0.36, 0.14, 0.88), 1.0, bar);
	ROUGHNESS = mix(0.08, 0.42, bar);
	METALLIC = mix(0.05, 0.72, bar);
	SPECULAR = 0.7;
	EMISSION = glass_col * max(sun_glow, 0.0) * (1.0 - bar) * (0.65 + 0.35 * ndv);
}
