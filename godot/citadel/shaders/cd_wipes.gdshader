shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHERE THEY WIPE THEIR BRUSHES (cd_z_temple.gd, the works): since there has been a block press in the temple its people have wiped off on the wall behind them what was left in the
// brush. Black, mostly; red for the feast days; blue in some years. The oldest have sunk into the lime. Thickest by the press, as high as an arm reaches and, lately, a ladder.
// VERTEX is in the zone's axes.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 tint = vec3(0.64, 0.605, 0.525);
uniform vec3 press = vec3(9.35, 1.75, 19.0);
uniform float wide = 3.9;
uniform float low = 1.12;
uniform float upto = 3.0;
varying vec3 at;
varying vec3 nn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

// one layer of them: rgb the ink, a how much of it is there
vec4 wipes(vec2 q, vec2 cell, float seed, float some, float px, float big) {
	vec2 g = q / cell;
	vec4 o = vec4(0.0);
	for (int e = 0; e < 9; e++) {
		vec2 id = floor(g) + vec2(float(e % 3) - 1.0, float(e / 3) - 1.0);
		vec2 s = id + seed * 17.0 + 500.0;
		float who = h1(s + 0.5);
		if (who > some) { continue; }
		vec2 m = (g - id - 0.5 - (vec2(h1(s + 11.0), h1(s + 13.0)) - 0.5) * 0.9) * cell;
		float a = 0.42 + (h1(s + 7.7) - 0.5) * 1.5;                // (most of them are right-handed)
		m = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * m;
		float len = mix(0.075, 0.185, h1(s + 3.1)) * big;
		float w = mix(0.015, 0.038, h1(s + 19.0)) * big;
		float t = m.y / len;                                        // from 1, where the brush is put on, to -1
		m.x += (h1(s + 23.0) - 0.5) * 0.10 * t * t * len * 3.0;
		float x = m.x / w;
		if (abs(x) > 1.0 || abs(t) > 1.0) { continue; }
		float hair = 0.62 * n2(vec2(x * 6.5 + who * 91.0, t * 1.3)) + 0.38 * n2(vec2(x * 17.0 + who * 37.0, t * 2.6 + 9.0));
		float dry = 0.5 - 0.5 * t;                                  // (it runs out on the way)
		float body = smoothstep(1.0, 0.72, abs(x) + 0.16 * n2(vec2(t * 7.0, who * 50.0))) * smoothstep(1.0, 0.86, abs(t));
		float k = body * mix(smoothstep(mix(0.10, 0.66, dry), mix(0.30, 0.86, dry), hair), 1.0 - 0.75 * dry, smoothstep(0.0025, 0.008, px));
		float hue = h1(s + 29.0);
		vec3 ink = hue < 0.60 ? vec3(0.013, 0.012, 0.012) : (hue < 0.83 ? vec3(0.330, 0.036, 0.020) : (hue < 0.94 ? vec3(0.018, 0.050, 0.150) : vec3(0.340, 0.190, 0.030)));
		o.rgb = mix(o.rgb, ink, o.a > 0.0 ? k : 1.0);
		o.a = max(o.a, k * mix(0.55, 1.0, h1(s + 31.0)));
	}
	return o;
}

void vertex() {
	at = VERTEX;
	nn = NORMAL;
}

void fragment() {
	float s = abs(nn.x) > 0.5 ? at.z * -sign(nn.x) + at.x * 7.0 : at.x * sign(nn.z);
	vec2 q = vec2(s, at.y);
	float px = max(length(fwidth(q)) * 0.7, 1e-5);
	float l = clamp(dot(texture(alb, q / 2.4).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.35, 1.6);
	float cloud = 0.6 * n2(q * 0.7) + 0.4 * n2(q * 2.6 + 11.0);
	vec3 c = tint * mix(1.0, l, 0.45) * mix(0.84, 1.10, cloud);
	float near = exp(-0.5 * dot(at.xz - press.xz, at.xz - press.xz) / (wide * wide));
	float high = at.y + 0.45 * (cloud - 0.5);
	float some = mix(0.045, 0.98, near) * smoothstep(low, low + 0.10, at.y) * (1.0 - smoothstep(mix(1.7, 2.35, near), mix(2.3, upto + 0.5, near), high));
	float ink_ = 0.0;
	if (some > 0.004) {
		for (int j = 0; j < 6; j++) {
			float f = float(j);
			float big = j < 3 ? 1.75 : 1.0;
			vec4 w = wipes(q + vec2(f * 1.91, f * 0.071), vec2(0.112 + 0.012 * f, 0.19 + 0.014 * f) * mix(1.0, big, 0.7), f + 1.0, some * (j == 5 ? 0.62 : 0.97), px, big);
			float old = mix(0.42, 1.0, f / 5.0);
			c = mix(c, mix(c * 0.75 + w.rgb * 0.25, w.rgb, old), w.a * mix(0.66, 1.0, f / 5.0));
			ink_ = max(ink_, w.a * old);
		}
	}
	c = mix(c, c * vec3(0.62, 0.55, 0.47), 0.5 * near * smoothstep(1.9, 1.2, at.y));      // (and what a hundred and ninety years of sleeves have left)
	ALBEDO = c;
	ROUGHNESS = mix(0.88, 0.52, ink_);
	SPECULAR = 0.25;
	METALLIC = 0.0;
	NORMAL_MAP = texture(nrm, q / 2.4).xyz;
	NORMAL_MAP_DEPTH = 0.6;
}
