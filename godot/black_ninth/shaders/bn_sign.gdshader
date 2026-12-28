shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// SOMETHING WRITTEN ON SOMETHING (UV 0..1 over the piece, which is `size` metres): a sign on a board or a stone (`at`: its piece of the sheet of signs), or,
// with `lines`, a page: that many lines of the Song in a small hand, a margin round them, a red word here and there. The script is the house's: Xanadui.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform vec2 size = vec2(1.0, 0.4);
uniform float tile = 1.0;
uniform vec3 tint = vec3(1.0);
uniform vec4 at = vec4(0.0, 0.0, 1.0, 1.0);
uniform float margin = 0.12;            // of the height, round the sign
uniform float aspect = 3.0;             // of the piece of the sheet: how much wider than high
uniform float lines = 0.0;
uniform float seed = 0.0;
uniform vec3 col = vec3(0.55, 0.36, 0.12);
uniform vec3 red = vec3(0.30, 0.02, 0.015);
uniform float metal = 0.5;
uniform float rough = 0.35;
uniform float cut = 0.0;                // 1: cut into it, not laid on
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float nscale = 0.6;
uniform float edge = 0.0;               // metres: a drawn line round it, that far in
uniform float age = 0.0;                // 0..1: made old: tea and smoke

float h1(float x) { return fract(sin(x * 12.9898) * 43758.5453); }

float written(vec2 uv, float sd) {      // (how much ink is here, the sheet's own grey)
	if (lines > 0.0) {
		vec2 m = vec2(margin * size.y / size.x, margin);
		vec2 q = (uv - m) / (1.0 - 2.0 * m);
		float lh = size.y * (1.0 - 2.0 * margin) / lines;
		float su = size.x * (1.0 - 2.0 * m.x) / (lh * 0.78 * 16.0);
		vec2 g = vec2(q.x * su, q.y * lines / 0.76 / 8.0);      // (without the jump from line to line, for the mipmaps)
		vec2 gx = dFdx(g);
		vec2 gy = dFdy(g);
		if (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) return 0.0;
		float l = floor(q.y * lines);
		float v = fract(q.y * lines);
		float w = 1.0 - 0.35 * step(0.86, h1(l + sd * 7.1)) - 0.12 * h1(l * 1.7 + sd);
		if (q.x > w) return 0.0;
		float row = floor(h1(l * 3.3 + sd) * 8.0);
		float u = h1(l * 5.7 + sd) + q.x * su;
		return textureGrad(ink, vec2(u, (row + clamp((v - 0.12) / 0.76, 0.02, 0.98)) / 8.0), gx, gy).r * step(0.12, v) * step(v, 0.88);
	}
	float h = 1.0 - 2.0 * margin;
	float w = min(h * size.y * aspect / size.x, 0.94);
	h = w * size.x / (size.y * aspect);
	vec2 q = vec2((uv.x - 0.5) / w + 0.5, (uv.y - 0.5) / h + 0.5);
	vec2 g = mix(at.xy, at.zw, q);
	vec2 gx = dFdx(g);
	vec2 gy = dFdy(g);
	if (q.x < 0.0 || q.x > 1.0 || q.y < 0.0 || q.y > 1.0) return 0.0;
	return textureGrad(ink, g, gx, gy).r;
}

void fragment() {
	vec2 uv = vec2(fract(UV.x), UV.y);      // (Kit.panel gives every panel a whole number of its own in UV.x)
	float own = floor(UV.x);
	float sd = seed + own * 0.37;
	vec2 m = uv * size / tile + vec2(own * 0.31, own * 0.17);
	vec3 t = texture(alb, m).rgb;
	vec3 a = t * tint;
	float r = texture(rgh, m).r * rough_mul + rough_add;
	float w = written(uv, sd);
	// (too small to be read: the grey of it. A page begins that at twenty strokes of the eye to a line: its letters are thin, and from two metres it was blank)
	float far = lines > 0.0 ? smoothstep(0.045, 0.15, fwidth(uv.y) * lines) : smoothstep(0.25, 0.8, fwidth(uv.y) * 7.0);
	float k = mix(smoothstep(0.25, 0.65, w), min(w * 1.7, 1.0), far);
	vec2 d = min(uv, 1.0 - uv) * size;
	float e = min(d.x, d.y);
	if (edge > 0.0) {
		k = max(k, smoothstep(0.0035, 0.0015, abs(e - edge)));
	}
	if (age > 0.0) {      // (dipped in tea, and hung in smoke)
		float g = dot(t, vec3(0.333));
		a *= mix(vec3(1.0), vec3(0.62, 0.40, 0.22) * (0.75 + 0.5 * g), age * (0.72 + 0.28 * smoothstep(0.05, 0.0, e)));
	}
	vec3 c = col;
	if (lines > 0.0) {
		float l = floor((uv.y - margin) / (1.0 - 2.0 * margin) * lines);
		c = mix(col, red, step(0.90, h1(l * 9.1 + sd)) * step(uv.x, 0.4));
	}
	ALBEDO = mix(a, mix(c, a * 0.18, cut), k);
	METALLIC = metal * k * (1.0 - cut);
	ROUGHNESS = mix(clamp(r, 0.04, 1.0), rough, k);
	SPECULAR = 0.45;
	NORMAL_MAP = texture(nrm, m).rgb;
	NORMAL_MAP_DEPTH = nscale;
}
