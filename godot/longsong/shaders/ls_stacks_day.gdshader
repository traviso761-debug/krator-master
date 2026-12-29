shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE DAY IT ENDED (ls_z_stacks.gd): a table of black stone, two centimetres to the minute, let in with brass. UV.x metres along it from the day's beginning, UV.y metres in from the
// edge one stands at. Minutes, fives, quarters; the hours go right across, and each has its count beside it: a bar is five, a dot is one.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float minute = 0.02;
uniform float deep = 0.90;
uniform vec3 stone = vec3(0.050, 0.052, 0.056);
uniform vec3 brass = vec3(0.62, 0.42, 0.16);

float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }
float near(float x, float each) { return x - floor(x / each + 0.5) * each; }

void fragment() {
	vec2 m = UV;
	float wx = max(length(vec2(dFdx(m.x), dFdy(m.x))), 1e-5);
	float wy = max(length(vec2(dFdx(m.y), dFdy(m.y))), 1e-5);
	vec3 s = texture(alb, m / 1.9).rgb;
	float l = dot(s, vec3(0.2126, 0.7152, 0.0722));
	vec3 col = stone * clamp(0.55 + l * 6.0, 0.6, 2.2);
	float r = 0.13 + 0.25 * texture(rgh, m / 1.9).r;
	float in_ = step(0.0, m.y) * step(m.y, deep);
	float b = 0.0;
	b = max(b, bar(near(m.x, minute), 0.0007, wx) * bar(m.y - 0.034, 0.010, wy));
	b = max(b, bar(near(m.x, minute * 5.0), 0.0009, wx) * bar(m.y - 0.042, 0.018, wy));
	b = max(b, bar(near(m.x, minute * 15.0), 0.0012, wx) * bar(m.y - 0.058, 0.034, wy));
	b = max(b, bar(near(m.x, minute * 60.0), 0.0018, wx) * bar(m.y - deep * 0.5, deep * 0.5 - 0.024, wy));
	b = max(b, bar(m.y - 0.024, 0.0011, wy));
	b = max(b, bar(m.y - deep + 0.024, 0.0011, wy));
	// which hour: bars, and dots over them
	float h = floor(m.x / (minute * 60.0) + 0.0001);
	vec2 q = vec2(m.x - h * minute * 60.0 - 0.060, m.y - 0.135);
	float fives = floor(h / 5.0);
	float ones = h - fives * 5.0;
	for (float i = 0.0; i < 4.0; i++) {
		if (i < fives) { b = max(b, bar(q.x, 0.030, wx) * bar(q.y - i * 0.017, 0.0040, wy)); }
	}
	for (float i = 0.0; i < 4.0; i++) {
		if (i < ones) {
			vec2 d = q - vec2((i - (ones - 1.0) * 0.5) * 0.0165, fives * 0.017 + 0.003);
			b = max(b, clamp((0.0055 - length(d)) / max(wx, wy) + 0.5, 0.0, 1.0));
		}
	}
	b *= in_;
	float worn = 0.75 + 0.25 * sin(m.x * 1.7 + 0.4);
	ALBEDO = mix(col, brass * worn, b);
	METALLIC = 0.75 * b;
	ROUGHNESS = mix(r, 0.34, b);
	SPECULAR = 0.5;
}
