shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// SOMEBODY: a robe that hangs, breathes, bows and walks, and what is worn on it. One mesh a dress; the figures of a crowd differ by
// INSTANCE_CUSTOM (x: how much one walks, y: where in the stride, radians, z: how deep the bow, w: 1 sat, -1 knelt) and by COLOR,
// whose alpha is the mesh's own: what the folds keep from the light.
// CUSTOM0 / CUSTOM2 the place and the normal of the same thread on one who sits, CUSTOM1 / CUSTOM3 on one who kneels. A mesh or an
// instance without them stands still, which is what a figure does that is only built (sn_parts.gd folk()).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 0.5;
uniform vec3 tint = vec3(1.0);
uniform float fuzz = 0.5;
uniform float sat = 0.4;
uniform float hem = 0.012;
uniform float metal = 0.0;
uniform float rough = 0.9;
uniform float depth = 0.18;
varying vec4 tone;

#include "res://sanctum/shaders/sn_pose.gdshaderinc"

void vertex() {
	float walk = INSTANCE_CUSTOM.x;
	vec3 o = MODEL_MATRIX[3].xyz;
	float ph = o.x * 1.7 + o.z * 2.3;
	if (walk > 0.001) {
		ph = 0.0;
	}
	float h0 = VERTEX.y;
	float x0 = VERTEX.x;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	pose(v, n, INSTANCE_CUSTOM, CUSTOM0.xyz, CUSTOM1.xyz, CUSTOM2.xyz, CUSTOM3.xyz);
	// it hangs, and there is somebody breathing in it
	float hang = clamp(1.0 - h0, 0.0, 1.0);
	v.xz += vec2(sin(TIME * 0.9 + ph + VERTEX.z * 5.0), cos(TIME * 0.7 + ph * 1.3 + x0 * 5.0)) * hem * hang * hang * (1.0 + walk);
	v.xz += vec2(sin(TIME * 0.33 + ph), cos(TIME * 0.27 + ph)) * 0.006 * h0 * (1.0 - walk);
	v.z += 0.004 * sin(TIME * 1.35 + ph) * smoothstep(1.05, 1.3, h0) * smoothstep(1.5, 1.35, h0);
	VERTEX = v;
	NORMAL = normalize(n);
	tone = COLOR;
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722));
	float lit = FRONT_FACING ? tone.a : 0.12;
	ALBEDO = mix(vec3(l), t, sat) * tint * tone.rgb * mix(0.30, 1.0, lit);
	AO = lit;
	AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = depth;
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = mix(0.2, 0.5, step(rough, 0.5));
	RIM = fuzz;
	RIM_TINT = 0.6;
}
