shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// A DROP OF WATER as long as an arm, hanging: whatever is behind it stands in it on its head and very small, as in any drop. Its part is drawn one metre long from the
// place it hangs by and scaled where it is put, so its middle is found from there.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float small = 2.7;
varying vec2 mid;
void vertex() {
	vec4 p = PROJECTION_MATRIX * (VIEW_MATRIX * (MODEL_MATRIX * vec4(0.0, -0.66, 0.0, 1.0)));
	mid = p.xy / max(p.w, 0.01) * 0.5 + 0.5;
}
void fragment() {
	float f = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec2 d = SCREEN_UV - mid;
	vec2 uv = clamp(mid - d * (small + 2.2 * f * f), vec2(0.004), vec2(0.996));
	vec3 v = textureLod(screen, uv, 1.2).rgb;
	v *= mix(1.0, 0.30, smoothstep(0.45, 0.90, f));
	v += textureLod(screen, SCREEN_UV, 3.0).rgb * 0.9 * smoothstep(0.86, 1.0, f);
	ALBEDO = vec3(0.0);
	EMISSION = v;
	ROUGHNESS = 0.03;
	SPECULAR = 0.7;
}
