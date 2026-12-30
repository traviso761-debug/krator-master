shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
// THE UN-THAWING ANCIENT VESSEL: machined pale Ancient alloy ribs beneath thick white-blue crystalline rime frost.
// Even under the 9-mirror sunbeam it stays visibly frozen — never glowing neon, never melting.

uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;

varying vec3 lp;
varying vec3 ln;

float h31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(h31(i), h31(i + vec3(1,0,0)), u.x), mix(h31(i + vec3(0,1,0)), h31(i + vec3(1,1,0)), u.x), u.y);
	float b = mix(mix(h31(i + vec3(0,0,1)), h31(i + vec3(1,0,1)), u.x), mix(h31(i + vec3(0,1,1)), h31(i + vec3(1,1,1)), u.x), u.y);
	return mix(a, b, u.z);
}

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
}

void fragment() {
	vec2 uv = UV * 1.4;
	vec3 metal_base = texture(alb, uv).rgb * vec3(0.76, 0.80, 0.84);
	// Thick rime crust thicker on horizontal ledges & lower belly, thinner along crisp vertical seams
	float rime_n = n3(lp * 3.8) * 0.65 + n3(lp * 11.5) * 0.35;
	float up_bias = clamp(ln.y * 0.5 + 0.5, 0.0, 1.0);
	float frost = clamp(smoothstep(0.24, 0.68, rime_n + up_bias * 0.28 + 0.22), 0.38, 0.96);
	float cryst = smoothstep(0.80, 0.96, n3(lp * 28.0));

	vec3 rime_col = mix(vec3(0.78, 0.86, 0.92), vec3(0.95, 0.98, 1.0), cryst * 0.5 + up_bias * 0.3);
	ALBEDO = mix(metal_base, rime_col, frost);
	METALLIC = mix(0.55, 0.04, frost);
	ROUGHNESS = mix(0.32, mix(0.46, 0.22, cryst), frost);
	SPECULAR = 0.52;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.35, 0.20, frost);
}
