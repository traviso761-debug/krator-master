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
	// Machined Ancient pale-titanium casing with dark vertical panel flutes & horizontal instrument grooves!
	float flute = smoothstep(0.86, 0.96, abs(sin(atan(lp.z, lp.x) * 8.0)));
	float band = smoothstep(0.90, 0.98, abs(sin(lp.y * 9.5)));
	float seam = max(flute * 0.45, band * 0.55);
	vec3 metal_base = texture(alb, uv).rgb * mix(vec3(0.54, 0.60, 0.66), vec3(0.26, 0.30, 0.35), seam);
	// Thick rime crust thicker on horizontal ledges & lower belly, thinner along crisp vertical seams (never blows out!)
	float rime_n = n3(lp * 4.2) * 0.62 + n3(lp * 13.0) * 0.38;
	float up_bias = clamp(ln.y * 0.5 + 0.5, 0.0, 1.0);
	float lower_k = smoothstep(2.1, 0.15, lp.y) * 0.25;
	float frost = clamp(smoothstep(0.34, 0.76, rime_n + up_bias * 0.22 + lower_k) * (1.0 - seam * 0.65), 0.18, 0.78);
	float cryst = smoothstep(0.82, 0.96, n3(lp * 30.0));

	vec3 rime_col = mix(vec3(0.62, 0.72, 0.80), vec3(0.80, 0.88, 0.94), cryst * 0.45 + up_bias * 0.25);
	ALBEDO = mix(metal_base, rime_col, frost);
	METALLIC = mix(0.68, 0.08, frost);
	ROUGHNESS = mix(mix(0.28, 0.55, seam), mix(0.52, 0.26, cryst), frost);
	SPECULAR = 0.48;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.45, 0.26, frost);
}
