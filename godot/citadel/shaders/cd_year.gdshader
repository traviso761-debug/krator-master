shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// THE COATS OF THE YEAR (cd_z_sultan.gd): one for every day but one, hung edge on in the order of the days. At midsummer it is raw silk; for every day that the light is less it has
// been through the walnut once more, down to a brown in which one cannot see the weave any longer; and the darker the cloth, the more gold there is worked on it.
// UV: x the day's number, and 0..1 round the coat; y metres down from the hanger.
uniform float days = 364.0;
uniform float round_ = 0.42;            // metres round the coat, of what is drawn of it
uniform float figure = 0.36;            // the pattern's repeat
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
const vec3 SILK = vec3(0.560, 0.485, 0.360);
const vec3 WALNUT = vec3(0.0300, 0.0130, 0.0088);      // what the whole of the walnut leaves of the light

float h1(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }

void fragment() {
	float id = floor(UV.x);
	float dark = 0.5 - 0.5 * cos(6.2831853 * id / days);
	vec2 p = vec2(fract(UV.x) * round_, UV.y);
	vec2 q = p / figure + vec2(h1(id + 3.0), h1(id + 11.0));
	float f = texture(alb, q).g;                                                      // (the figure is pale on its ground)
	float up = smoothstep(0.17, 0.27, f);
	vec3 c = SILK * pow(WALNUT, vec3(1.16 * pow(dark, 0.95) * (0.97 + 0.06 * h1(id + 29.0))));
	c *= mix(0.86, 1.12, up);
	// gold: first a line here and there, at last the whole figure and a net over the ground of it
	float much = smoothstep(0.30, 0.97, dark);
	float g = smoothstep(0.02, 0.10, f - mix(0.46, 0.185, much)) * smoothstep(0.02, 0.14, much);
	float hem = max(smoothstep(0.052, 0.046, abs(p.y - 0.665)), smoothstep(0.044, 0.038, abs(p.y - 1.365)));      // the cuff's band and the hem's
	g = max(g, hem * smoothstep(0.16, 0.30, dark) * smoothstep(0.10, 0.20, f + 0.05));
	c *= 1.0 - 0.30 * hem * (1.0 - smoothstep(0.16, 0.30, dark));                     // (on the pale ones it is only a darker silk)
	float near = 1.0 - smoothstep(0.0005, 0.0016, fwidth(p.y));
	float thread = mix(1.0, 0.72 + 0.28 * sin(p.y * 5200.0), near);
	ALBEDO = mix(c, vec3(0.560, 0.345, 0.115) * thread, g);
	METALLIC = 0.90 * g;
	ROUGHNESS = mix(mix(0.62, 0.50, up), 0.40, g);
	SPECULAR = 0.35;
	NORMAL_MAP = texture(nrm, q).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
