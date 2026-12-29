shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE BACKS OF THE BOOKS: the Order's picture of them (core/materials/patterns/order/book-spines), laid by the metre as ls_stuff.gdshader lays it. The house keeps its blue for
// glass and mosaic, so what is blue in the picture is black calf here. ls_stuff's own switch (`noblue`) asks how much blue there is, and a navy as dark as these has too little to be
// found; here it is asked how much bluer a colour is than the rest of itself.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile = vec2(1.6);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform float nscale = 0.7;
uniform float spec = 0.45;

void fragment() {
	vec2 uv = UV / tile;
	vec3 a = texture(alb, uv).rgb;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(a, vec3(1.16, 0.98, 0.78) * l, smoothstep(0.96, 1.22, a.b / max(max(a.r, a.g), 1e-4)));
	ALBEDO = mix(vec3(dot(a, vec3(0.2126, 0.7152, 0.0722))), a, sat) * tint;
	ROUGHNESS = clamp(texture(rgh, uv).r, 0.05, 1.0);
	SPECULAR = spec;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
}
