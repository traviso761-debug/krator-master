shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A CAT'S COAT (cd_cats.gd, tools/make_cat.py). The picture is that of the fauna's one tabby; how light or dark it is at a point says where the stripes run, and every other cat of the
// house has its own two colours between them. `mask`: red, what keeps its colour (half: nose and ears, full: the eyes); green, how soon a point turns white; blue, the patches of
// those that are of two colours. Whoever sleeps breathes.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;      // as it is awake, or with its eyes shut
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 dark = vec3(0.020, 0.016, 0.013);
uniform vec3 light = vec3(0.30, 0.22, 0.145);
uniform vec3 dark2 = vec3(0.016, 0.014, 0.014);
uniform vec3 light2 = vec3(0.045, 0.038, 0.034);
uniform float patches = 2.0;      // from here on the second pair
uniform float white = 2.0;        // from here on white
uniform float own = 0.0;          // 1: the colours of the picture
uniform float asleep = 1.0;

void vertex() {
	if (asleep > 0.5) {      // thirty breaths a minute; the flank goes up by two millimetres
		float t = TIME * 2.05 + MODEL_MATRIX[3].x * 7.0 + MODEL_MATRIX[3].z * 3.0;
		VERTEX += NORMAL * smoothstep(0.035, 0.13, VERTEX.y) * 0.0011 * (1.0 + sin(t + 0.6 * sin(t)));
	}
}

void fragment() {
	vec3 c = texture(alb, UV).rgb;
	vec3 m = texture(mask, UV).rgb;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float t = smoothstep(0.012, 0.34, l);
	float hair = clamp(l / 0.16, 0.55, 1.5);
	vec3 f = mix(dark, light, t);
	f = mix(f, mix(dark2, light2, t), smoothstep(patches - 0.030, patches + 0.030, m.b));
	f = mix(f, vec3(0.60, 0.56, 0.50) * mix(0.80, 1.0, t), smoothstep(white - 0.035, white + 0.035, m.g));
	f *= mix(1.0, hair, 0.18);
	float eye = smoothstep(0.62, 0.90, m.r);
	float keep = max(min(m.r * 2.0, 1.0) * (1.0 - eye), eye);
	ALBEDO = mix(f, c, max(own, keep));
	eye *= 1.0 - asleep;
	NORMAL_MAP = texture(nrm, UV).rgb;
	NORMAL_MAP_DEPTH = 0.8 * (1.0 - eye);
	ROUGHNESS = mix(0.80, 0.08, eye);
	SPECULAR = mix(0.22, 0.6, eye);
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
