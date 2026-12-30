shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// NE STONE GARDEN RAKED MINERAL GRAVEL:
// Seamless concentric raked gravel rings around suiseki boulders gliding smoothly into serene long garden waves.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 rocks[12];
uniform int rock_n = 0;
uniform vec3 dye = vec3(0.62, 0.58, 0.50);
uniform float gap = 0.24;
varying vec2 p;

void vertex() {
	p = UV;
}

void fragment() {
	float d = 1e6;
	vec2 g = vec2(0.0, 1.0);
	for (int i = 0; i < rock_n; i++) {
		vec2 v = p - rocks[i].xy;
		float l = length(v) - rocks[i].z;
		if (l < d) {
			d = l;
			g = v / max(length(v), 1e-3);
		}
	}
	// Wide smooth blending zone around each boulder's 4-ring halo so zero harsh ring cut line appears!
	float ring_zone = 1.0 - smoothstep(1.35, 2.55, d);
	vec2 w = normalize(vec2(0.24 * cos(p.x * 0.36), 1.0));
	float along = p.y + 0.65 * sin(p.x * 0.36);

	float px_r = fwidth(d) / gap;
	float px_w = fwidth(along) / gap;
	// Aggressive screen-space antialiasing kills distant gravel moiré shimmering cleanly (`12`, `28`)!
	float soft_r = 1.0 - smoothstep(0.12, 0.42, px_r);
	float soft_w = 1.0 - smoothstep(0.12, 0.42, px_w);

	float ar = d / gap * 6.2831853;
	float aw = along / gap * 6.2831853;
	float ridge_r = sin(ar) * soft_r * smoothstep(-0.08, 0.14, d);
	float ridge_w = sin(aw) * soft_w;
	float slope_r = cos(ar) * soft_r * smoothstep(-0.08, 0.14, d);
	float slope_w = cos(aw) * soft_w;

	float ridge = mix(ridge_w, ridge_r, ring_zone);
	vec2 grad = mix(w * slope_w, g * slope_r, ring_zone);

	vec3 c = texture(alb, p / 1.6).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	ALBEDO = dye * (0.62 + 0.85 * l) * (0.90 + 0.14 * ridge);
	vec3 nm = texture(nrm, p / 1.6).xyz * 2.0 - 1.0;
	vec3 N = normalize(vec3(-grad.x * 0.36 + nm.x * 0.24, 1.0, -grad.y * 0.36 + nm.y * 0.24));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(N, 0.0)).xyz);
	ROUGHNESS = 0.96;
	SPECULAR = 0.02;
}
