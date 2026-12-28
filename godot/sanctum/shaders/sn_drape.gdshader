shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// CLOTH THAT HANGS IN A DOORWAY: velvet in long folds, a band at its hem, stirred a little by whoever goes through (UV in metres,
// v falling from its hem).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(0.10, 0.14, 0.11);
uniform vec3 hem = vec3(0.42, 0.29, 0.10);
uniform float sway = 0.015;
uniform float tile = 1.3;

void vertex() {
	float k = exp(UV.y * 0.8);
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float t = TIME * 0.6 + w.x * 0.7 + w.z * 0.9;
	VERTEX += NORMAL * (sin(t + UV.x * 1.7) + 0.4 * sin(t * 2.3 + UV.x * 4.0)) * sway * k;
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.3333));
	float d = -UV.y;                                                  // metres above the hem
	float w = fwidth(UV.y) + 1e-4;
	float b = smoothstep(0.10 - w, 0.10 + w, d) * (1.0 - smoothstep(0.17 - w, 0.17 + w, d)) + smoothstep(0.20 - w, 0.20 + w, d) * (1.0 - smoothstep(0.215 - w, 0.215 + w, d));
	b = clamp(b, 0.0, 1.0);
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);        // (the nap catches light edge on)
	ALBEDO = mix(tint * (0.45 + 1.5 * l) * (1.0 + 1.1 * rim), hem * (0.6 + 0.8 * l), b);
	METALLIC = b * 0.7;
	ROUGHNESS = mix(0.95, 0.46, b);
	SPECULAR = 0.25;
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = 0.6;
}
