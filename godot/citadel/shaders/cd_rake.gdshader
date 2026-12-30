shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// SAND, RAKED: a gardener has drawn a comb round each thing that stands in it, ring outside ring, until the rings meet, and beyond them in long waves.
// at: the middles (x, z in the zone's metres, as UV) and how broad what stands there is; n of them.
uniform sampler2D lib : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D lib_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 at[24];
uniform int n = 0;
uniform vec3 dye = vec3(0.034, 0.036, 0.042);
uniform float gap = 0.17;
varying vec2 p;
void vertex() { p = UV; }
void fragment() {
	float d = 1e6;
	vec2 g = vec2(0.0, 1.0);
	float d2 = 1e6;
	for (int i = 0; i < n; i++) {
		vec2 v = p - at[i].xy;
		float l = length(v) - at[i].z;
		if (l < d) { d2 = d; d = l; g = v / max(length(v), 1e-3); } else if (l < d2) { d2 = l; }
	}
	float far = smoothstep(2.9, 3.0, d);      // (three metres of rings; then the waves)
	vec2 w = normalize(vec2(0.35 * cos(p.x * 0.55), 1.0));
	float along = p.y + 0.62 * sin(p.x * 0.55);
	float t = mix(d, along, far);
	g = mix(g, w, far);
	float px = fwidth(t) / gap;
	float soft = 1.0 - smoothstep(0.18, 0.62, px);
	float a = t / gap * 6.28318;
	float s = cos(a) * soft;
	float edge = smoothstep(0.0, 0.05, abs(d - 2.95)) * smoothstep(0.0, 0.06, d);
	vec3 c = texture(lib, p / 1.3).rgb;
	float l = dot(c, vec3(0.3, 0.6, 0.1));
	ALBEDO = dye * (0.55 + 3.0 * l) * (0.80 + 0.28 * sin(a) * soft);
	vec3 nm = texture(lib_n, p / 1.3).xyz * 2.0 - 1.0;
	float grain = mix(0.24, 0.35, soft);
	vec3 N = normalize(vec3(-g.x * s * 0.62 * edge + nm.x * grain, 1.0, -g.y * s * 0.62 * edge + nm.y * grain));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(N, 0.0)).xyz);
	ROUGHNESS = mix(0.93, 0.88, soft);
	SPECULAR = 0.12;
}
