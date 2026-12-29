shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE RIDGE OF OILED PAPER: sheets on battens, the day behind them; at night what little there is. UV in metres: x along the ridge, y up its slope. What has fallen on it from
// above is seen from below as shadows, until somebody goes up in the spring.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 day = vec3(0.90, 0.93, 1.0);
uniform vec3 night = vec3(0.016, 0.027, 0.058);
uniform float energy = 2.1;
uniform float up = 1.0;
uniform float sheet = 0.80;
uniform vec3 skin = vec3(0.44, 0.36, 0.24);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float leaf(vec2 p, float cell, float some) {
	vec2 c = floor(p / cell);
	float k = 1.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = c + vec2(float(i), float(j));
			if (hash(g + 7.0) > some) {
				continue;
			}
			vec2 o = (g + 0.2 + 0.6 * vec2(hash(g + 1.3), hash(g + 5.9))) * cell;
			float a = hash(g + 3.1) * 6.2832;
			vec2 q = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a))) * (p - o);
			float l = 0.055 + 0.045 * hash(g + 9.7);
			float w = l * 0.38 * (1.0 - pow(abs(q.x) / l, 1.7));
			k *= 1.0 - 0.55 * (1.0 - smoothstep(-0.006, 0.010, abs(q.y) - w)) * step(abs(q.x), l);
		}
	}
	return k;
}

void fragment() {
	vec3 t = texture(alb, UV / 0.9).rgb;
	float l = dot(t, vec3(0.3333));
	float s = hash(vec2(floor(UV.x / sheet), 3.0 * sign(UV.y)));
	vec2 fw = fwidth(UV) + 1e-5;
	float b = abs(fract(UV.x / sheet + 0.5) - 0.5) * sheet;
	float bars = 1.0 - smoothstep(0.016, 0.016 + fw.x, b);
	float lap = 1.0 - 0.18 * (1.0 - smoothstep(0.035, 0.035 + fw.x, abs(b - 0.02)));
	float k = mix(0.72, 1.06, s) * lap * leaf(UV, 0.42, 0.34);
	k *= mix(0.80, 1.0, smoothstep(0.0, 0.22, abs(UV.y)));      // (dust, along its foot)
	ALBEDO = mix(skin * (0.4 + 0.9 * l), vec3(0.05, 0.032, 0.02), bars);
	EMISSION = (day * energy * up + night) * k * mix(0.75, 1.15, l) * (1.0 - 0.93 * bars) * mix(vec3(1.0), vec3(1.0, 0.86, 0.62), 0.55 * (1.0 - s));
	ROUGHNESS = 0.6;
	SPECULAR = 0.3;
}
