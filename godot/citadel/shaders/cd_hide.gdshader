shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A SKIN stretched before a window: what comes through it is strongest where the window is, and dies away toward the legs and the neck, where it is thick. From the front
// it is a pale matt thing like any other. `day` is the light on its other side, set by the hour in cd_mats.gd.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 day = vec3(1.0);
uniform vec4 pane = vec4(0.18, 0.14, 0.82, 0.90);      // the window, in the skin's own measure: left, top, right, bottom
uniform float soft = 0.13;
uniform float through = 1.0;
uniform vec3 body = vec3(0.60, 0.56, 0.47);

void fragment() {
	vec2 uv = vec2(fract(UV.x), UV.y);      // (its back is written from right to left)
	vec3 c = textureGrad(alb, uv, dFdx(UV), dFdy(UV)).rgb;
	vec2 a = smoothstep(pane.xy - soft, pane.xy + soft, uv) * (1.0 - smoothstep(pane.zw - soft, pane.zw + soft, uv));
	EMISSION = pow(c, vec3(1.75, 1.85, 2.0)) * 1.7 * day * through * mix(0.09, 1.0, a.x * a.y);
	ALBEDO = c * body;
	ROUGHNESS = 0.52;
	SPECULAR = 0.35;
}
