shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// bn_hang.gdshader, for a script one stands beside: from near, its ink has the edge of a brush and not of the picture it is kept in (`inked`).
// WHAT HANGS IN THIS HOUSE: a banner, a script, a veil. UV 0..1 over the cloth (x across, y from its rod down), `size` its metres. A figure may
// be woven in (`fig`, the pattern set's picture, `figs` how often it repeats), and the script may be written on it (`song`: one of eight strips).
// It moves with the draught, most at the hem; `held` is the share of its length, from the foot, that lies still (a sitting mat it turns into).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fig : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D song : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;
uniform vec2 size = vec2(0.8, 6.0);
uniform float tile = 0.9;
uniform vec3 tint = vec3(0.03);
uniform vec3 ink = vec3(0.004);
uniform float ink_metal = 0.0;
uniform vec2 figs = vec2(0.0);          // 0: no figure
uniform float fig_k = 1.0;
uniform float fig_sat = 1.0;
uniform float strip = -1.0;             // which strip of the Song, or none; an instance may have its own
uniform vec3 edge = vec3(0.35, 0.22, 0.07);
uniform float edge_w = 0.022;           // the hem's line, metres in from the sides
uniform float sway = 0.05;
uniform float held = 0.0;
uniform float back = 0.12;
uniform float sheen = 0.8;
uniform float gusts = 0.0;
uniform bool hem_all = false;           // the line runs round the foot as well (a tab of cloth, cut to a point)
instance uniform float stir = 1.0;
varying flat float own;                 // which one of its kind it is, by where it hangs

// The strips are 256 pixels wide, and a letter on a wall is as tall as a man: nearer than a pixel to a pixel the ink is drawn again from its outline, which is
// where the softened picture is half dark
float inked(vec2 q, vec2 dx, vec2 dy) {
	vec2 px = 1.0 / vec2(textureSize(song, 0));
	float per = max(length(dx / px), length(dy / px));
	float plain = textureGrad(song, q, dx, dy).r;
	if (per > 1.3) { return plain; }
	float v = 0.0;
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 o = vec2(float(x), float(y));
			v += exp(-dot(o, o) * 0.42) * textureLod(song, q + o * px, 0.0).r;
		}
	}
	v /= 7.2191;
	float w = clamp(per * 0.35, 0.035, 0.5);
	return mix(smoothstep(0.5 - w, 0.5 + w, v), plain, smoothstep(0.8, 1.3, per));
}

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

void vertex() {
	float k = smoothstep(0.0, 1.0, UV.y);
	k *= k;
	if (held > 0.0) { k *= smoothstep(1.0 - held, 1.0 - held - 0.25, UV.y); }
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = floor(h1(floor(w.x * 4.0) * 1.7 + floor(w.z * 4.0) * 3.1 + floor(w.y) * 0.7) * 7.999);
	float ph = w.x * 0.9 + w.z * 1.3;
	float t = TIME;
	float g = 1.0 + gusts * (0.6 + 0.6 * sin(t * 0.31 + ph * 0.2) * sin(t * 0.83 + 1.7));
	float a = sin(t * 0.7 + ph + UV.y * 2.6) + 0.45 * sin(t * 1.43 + ph * 1.7 + UV.y * 5.1 + UV.x * 1.5) + 0.18 * sin(t * 2.9 + UV.y * 11.0 + UV.x * 5.0);
	VERTEX += NORMAL * a * sway * k * g * stir;
	VERTEX.x += 0.35 * sin(t * 0.53 + ph * 1.3) * sway * k * g * stir;
}

void fragment() {
	vec2 m = UV * size;
	vec3 t = texture(alb, m / tile).rgb;
	float l = dot(t, vec3(0.3333));
	vec3 c = tint * (0.5 + 1.0 * l);
	float metal = 0.0;
	if (figs.x > 0.0) {
		vec3 f = texture(fig, UV * figs).rgb;
		float fl = dot(f, vec3(0.2126, 0.7152, 0.0722));
		c = mix(c, mix(vec3(fl), f, fig_sat) * (0.6 + 0.8 * l), fig_k);
	}
	float st = strip >= 0.0 ? strip : -1.0;
	if (st >= 0.0) {
		float s = mod(st + own, 8.0);
		if (abs(s - 3.0) < 0.5) { s = 7.0; }      // (strip 3 reads vertically like Latin letters on hanging banners)
		vec2 q = vec2((s + clamp(0.5 + (UV.x - 0.5) * 0.62, 0.02, 0.98)) / 8.0, UV.y);
		float i = inked(q, vec2(dFdx(UV.x) * 0.62 / 8.0, dFdx(UV.y)), vec2(dFdy(UV.x) * 0.62 / 8.0, dFdy(UV.y)));
		c = mix(c, ink * (0.7 + 0.6 * l), i);
		metal = i * ink_metal;
	}
	float ex = min(m.x, size.x - m.x);
	if (hem_all) { ex = min(ex, size.y - m.y); }
	float wx = max(fwidth(m.x), fwidth(m.y)) + 1e-4;
	float line = edge_w > 0.0 ? smoothstep(wx, -wx, abs(ex - edge_w * 1.6) - edge_w * 0.25) : 0.0;
	c = mix(c, edge * (0.6 + 0.8 * l), line);
	metal = max(metal, line * 0.7);
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + sheen * rim);
	METALLIC = metal;
	ROUGHNESS = mix(0.86, 0.45, metal);
	SPECULAR = 0.25;
	BACKLIGHT = c * back;
	NORMAL_MAP = texture(nrm, m / tile).rgb;
	NORMAL_MAP_DEPTH = 0.6;
}
