// Poly Haven's scanned rocks (krator/rocks/kph_rocks.gd): the scan's own maps, a tint for the place's stone, snow lying on
// what faces up (the cold sites) and dust settled in the hollows (the badlands).
shader_type spatial;
// cull_disabled: the cliff scans are a face with an open back, seen from behind on a crown or a far flank
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ao_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_normal = false;
uniform bool has_rough = false;
uniform bool has_ao = false;
uniform int rough_channel = 1;
uniform vec3 tint = vec3(1.0);
uniform float snow = 0.0;
uniform float dust = 0.0;
uniform vec3 snow_col : source_color = vec3(0.86, 0.88, 0.92);
uniform vec3 dust_col : source_color = vec3(0.55, 0.45, 0.36);

varying vec3 v_wn;
varying vec3 v_wp;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 alb = texture(albedo_tex, UV).rgb * tint;
	float rgh = 0.85;
	if (has_rough) {
		vec4 r = texture(rough_tex, UV);
		rgh = rough_channel == 1 ? r.g : r.r;
	}
	float ao = 1.0;
	if (has_ao) {
		ao = texture(ao_tex, UV).r;
	}
	float n = vnoise(v_wp.xz * 0.35) * 0.6 + vnoise(v_wp.xz * 1.7) * 0.4;
	// snow on what faces up, more of it on the flatter ledges, broken by noise
	float up = clamp((v_wn.y - 0.45) / 0.35, 0.0, 1.0);
	float s = clamp(up * snow * 1.6 - (1.0 - n) * 0.6, 0.0, 1.0);
	// dust in the hollows (where the scan's occlusion is low) and on the gentle slopes
	float d = clamp(dust * ((1.0 - ao) * 1.8 + up * 0.5) * (0.6 + n * 0.6), 0.0, 1.0);
	alb = mix(alb, dust_col, d);
	alb = mix(alb, snow_col, s);
	ALBEDO = alb;
	ROUGHNESS = mix(rgh, 0.75, s);
	METALLIC = 0.0;
	SPECULAR = 0.35;
	AO = ao;
	AO_LIGHT_AFFECT = 0.3;
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
		NORMAL_MAP_DEPTH = mix(1.0, 0.3, s);
	}
}
