shader_type spatial;
render_mode blend_mix, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// WHERE IT FELL (ls_z_school.gd): a star of wet on black stone, and it draws in as one looks. UV: from the middle, 1 at the edge
uniform float wet = 0.0;                 // 1 when it falls, and nought in two breaths
uniform float ring = 1.0;                // how far the splash has gone out

void fragment() {
	vec2 p = UV;
	float a = atan(p.y, p.x);
	float r = length(p);
	float star = 0.42 + 0.10 * sin(a * 7.0 + 1.0) + 0.07 * sin(a * 11.0 + 2.6) + 0.04 * sin(a * 17.0);
	float here = 1.0 - smoothstep(star * wet - 0.03, star * wet + 0.01, r);
	float arm = (1.0 - smoothstep(0.02, 0.05, abs(r - ring))) * (1.0 - ring) * step(0.05, wet);
	ALBEDO = vec3(0.012);
	ROUGHNESS = 0.03;
	SPECULAR = 0.8;
	ALPHA = clamp(max(here, arm * 0.8), 0.0, 1.0) * smoothstep(0.0, 0.12, wet);
}
