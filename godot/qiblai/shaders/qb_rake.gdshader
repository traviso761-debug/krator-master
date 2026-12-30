shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// NE STONE GARDEN RAKED MINERAL GRAVEL: concentric raked rings around standing sculptural rocks transitioning into long waves.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 rocks[12];
uniform int rock_n = 0;
uniform vec3 dye = vec3(0.58, 0.54, 0.46);
uniform float gap = 0.22;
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
	float far_k = smoothstep(2.6, 3.1, d);
	vec2 w = normalize(vec2(0.28 * cos(p.x * 0.45), 1.0));
	float along = p.y + 0.55 * sin(p.x * 0.45);
	float t = mix(d, along, far_k);
	g = mix(g, w, far_k);
	float px = fwidth(t) / gap;
	float soft = 1.0 - smoothstep(0.22, 0.68, px);
	float a = t / gap * 6.2831853;
	float s = cos(a) * soft;
	float edge = smoothstep(0.0, 0.08, abs(d - 2.85)) * smoothstep(-0.05, 0.08, d);
	vec3 c = texture(alb, p / 1.5).rgb;
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	ALBEDO = dye * (0.58 + 0.95 * l) * (0.86 + 0.18 * sin(a) * soft);
	vec3 nm = texture(nrm, p / 1.5).xyz * 2.0 - 1.0;
	vec3 N = normalize(vec3(-g.x * s * 0.58 * edge + nm.x * 0.35, 1.0, -g.y * s * 0.58 * edge + nm.y * 0.35));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(N, 0.0)).xyz);
	ROUGHNESS = 0.84;
	SPECULAR = 0.20;
}
