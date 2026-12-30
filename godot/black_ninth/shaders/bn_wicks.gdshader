shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
// WHAT NINE WICKS IN THE FLOOR DO TO A WHITE WALL (bn_z_deep.gd, _still). Each stands at the wall's foot under a coat: its light goes straight up the lime and is soon
// spent, and over every coat stands a second one, half as large again as the first. Nine lamps with nine shadows for that would be a dear way to light one wall that
// nothing ever moves before. UV: metres, z along the wall and up it.
//   coat  the outline of one of them (white where it is), z from -0.5 to 0.5 of its own middle, up from 0.2 to 2.2 m
uniform sampler2D coat : filter_linear_mipmap, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float tile = 2.6;
uniform vec3 col = vec3(1.0, 0.60, 0.27);
uniform float e = 1.1;
uniform float z0 = -3.45;
uniform float dz = 0.86;
uniform float up = 1.6;               // how much taller than the coat its shadow is
uniform float dark = 0.80;

void fragment() {
	float y = max(UV.y - 0.02, 0.0);
	float f = (UV.x - z0) / dz;
	float n = clamp(floor(f + 0.5), 0.0, 8.0);
	float sum = 0.0;
	for (float i = -2.0; i <= 2.0; i += 1.0) {
		float j = n + i;
		if (j < 0.0 || j > 8.0) {
			continue;
		}
		float d = UV.x - (z0 + dz * j);
		float w = 0.20 + 0.33 * y;
		float live = 1.0 + 0.055 * sin(TIME * 5.3 + j * 2.4) + 0.045 * sin(TIME * 8.9 + j * 4.1) + 0.05 * sin(TIME * 1.3 + j);
		sum += live * exp(-d * d / (w * w)) * 0.20 / w;
	}
	sum *= mix(1.0, 2.0, clamp(y / 1.2, 0.0, 1.0)) * pow(1.0 + y / 0.62, -0.75);
	// the coat's own shadow
	float d = UV.x - (z0 + dz * n);
	float sway = 0.012 * y * sin(TIME * 5.3 + n * 2.4);
	vec2 q = vec2((d + sway) / mix(1.03, 1.30, clamp(y / 3.4, 0.0, 1.0)), y / up);
	float s = textureLod(coat, vec2(q.x + 0.5, 1.0 - (q.y - 0.2) / 2.0), mix(0.5, 3.6, clamp(y / 3.4, 0.0, 1.0))).r;
	sum *= 1.0 - dark * mix(1.0, 0.72, clamp((y - 1.6) / 1.8, 0.0, 1.0)) * s;
	// (light that comes from below shows every stone of it)
	vec3 a = texture(alb, UV / tile).rgb;
	vec2 m = texture(nrm, UV / tile).rg * 2.0 - 1.0;
	float rel = clamp(1.0 + m.y * 1.5, 0.45, 1.8);
	ALBEDO = col * e * sum * rel * mix(vec3(0.62), a, 0.75);
}
