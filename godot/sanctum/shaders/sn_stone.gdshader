shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE SANCTUM'S MASONRY AND METAL: a library set on UVs in metres (sn_kit.gd), its tone drifting over metres so a wall of one
// stone never reads as one tile. tile: the set's size in metres; mean_l: its mean luminance (sn_mats.gd reads it off the image).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;
uniform vec3 tint = vec3(1.0);          // linear
uniform float mean_l = 0.5;
uniform float macro_k = 0.35;
uniform float sat = 1.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float metal = 0.0;
uniform float nscale = 0.7;
uniform float spec = 0.5;
uniform float calm = 0.0;               // a loud stone hushed: how far it is drawn to its own mean
uniform vec3 mean_c = vec3(0.5);
uniform float turn_k = 0.0;             // stones without courses: a second sample, turned and larger, mixed in by patches

void fragment() {
	vec2 uv = UV / tile;
	vec3 a = texture(alb, uv).rgb;
	vec3 n = texture(nrm, uv).rgb;
	float r = texture(rgh, uv).r;
	if (turn_k > 0.0) {
		vec2 uv2 = vec2(uv.y, -uv.x) * 0.61 + vec2(0.37, 0.19);
		float m = smoothstep(0.42, 0.58, textureLod(rgh, uv * 0.13, 5.0).r + 0.5 - 0.5 * r) * turn_k;
		a = mix(a, texture(alb, uv2).rgb, m);
		r = mix(r, texture(rgh, uv2).r, m);
	}
	float slow = dot(textureLod(alb, uv * 0.093 + 0.31, 4.0).rgb, vec3(0.333)) + dot(textureLod(alb, uv.yx * 0.031 + 0.67, 5.0).rgb, vec3(0.333));
	a *= mix(1.0, clamp(slow * 0.5 / max(mean_l, 0.02), 0.55, 1.6), macro_k);
	a = mix(a, mean_c, calm);
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	ALBEDO = mix(vec3(l), a, sat) * tint;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = nscale;
	ROUGHNESS = clamp(r * rough_mul + rough_add, 0.04, 1.0);
	METALLIC = metal;
	SPECULAR = spec;
}
