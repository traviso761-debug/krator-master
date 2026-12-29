shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE ONE WHO COUNTS: limewash, and on it strokes of charcoal in fives, a turn of the wheel to a stroke. Three lines to a day and thirty-two fives to a line: 480. UV in
// metres. Under the whitewash stands what was there before the last whitewashing. `short_`: from which day down (counted from the top) the last stroke is missing.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.9;
uniform vec3 tint = vec3(0.80, 0.70, 0.55);
uniform float line_h = 0.112;
uniform float five = 0.094;
uniform float head = 2.2;            // how high the writing goes
uniform float foot = 0.184;
uniform float short_ = 400.0;

float h1(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 d = b - a;
	return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0));
}

// how much of a stroke there is at m (metres; y up)
float strokes(vec2 m, float seed, float soft) {
	float row = floor(-m.y / line_h);
	float day_ = floor(row / 3.0);
	float y = -m.y - row * line_h - (row - day_ * 3.0 < 1.5 ? 0.0 : -0.006);
	float col = floor(m.x / five);
	vec2 g = vec2(m.x - col * five, y);
	float w = 0.0;
	float day_col = floor(col / 32.0);
	float in_day = col - day_col * 32.0 + (row - day_ * 3.0) * 32.0;
	for (int i = 0; i < 5; i++) {
		vec2 id = vec2(col * 5.0 + float(i) + seed, row + day_ * 0.37);
		if (i == 4 && in_day > 94.5 && day_ >= short_) {
			continue;
		}
		float r = h1(id);
		float r2 = h1(id + 17.3);
		vec2 a = vec2(0.012 + 0.0155 * float(i) + 0.0034 * (r - 0.5), 0.016 + 0.009 * r2);
		vec2 b = a + vec2(0.0070 * (r2 - 0.5), 0.066 + 0.012 * r);
		if (i == 4) {
			a = vec2(0.073 + 0.004 * r, 0.026 + 0.008 * r2);
			b = vec2(0.001 + 0.005 * r2, 0.078 + 0.006 * r);
		}
		float d = seg(g, a, b) - 0.0019 - 0.0012 * r;
		w = max(w, (1.0 - smoothstep(-soft * 0.5, soft + 0.0006, d)) * mix(0.55, 1.0, r2));
	}
	return w;
}

void fragment() {
	vec2 m = vec2(UV.x, -UV.y);
	vec3 a = texture(alb, UV / tile).rgb;
	float l = dot(a, vec3(0.3333));
	float px = max(length(fwidth(m)), 1e-5);
	float far = smoothstep(0.006, 0.022, px);
	float within = smoothstep(foot, foot + 0.02, m.y) * (1.0 - smoothstep(head - 0.02, head, m.y));
	float s = mix(strokes(m - vec2(0.0, head), 0.0, px), 0.21, far) * within;
	float old = mix(strokes(vec2(m.x * 0.83 + 0.7, (m.y - head) * 0.83 + 0.031), 91.0, px * 0.83), 0.21, far) * within;
	float grain = smoothstep(0.25, 0.75, l + 0.25 * (h1(floor(m * 900.0)) - 0.5));
	vec3 c = a * tint * 1.5;
	c *= 1.0 - 0.16 * old;
	c = mix(c, vec3(0.030, 0.027, 0.025), s * mix(0.60, 0.95, grain));
	c *= mix(0.82, 1.0, smoothstep(0.0, 0.5, m.y));      // (where one leans, sits, and sleeps)
	ALBEDO = c;
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = 0.5;
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
}
