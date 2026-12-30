shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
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
uniform float own_k = 1.0;              // 0: the strip it was given, wherever it hangs (what is merged into one mesh takes it for one place, and four banners said the same)
uniform float cols = 0.0;               // a flag printed from a block: so many short columns of it, side by side, a margin round them
uniform vec3 edge = vec3(0.35, 0.22, 0.07);
uniform float edge_w = 0.022;           // the hem's line, metres in from the sides
uniform float sway = 0.05;
uniform float held = 0.0;
uniform float back = 0.12;
uniform float sheen = 0.8;
uniform float thrown = 1.0;             // how much it takes of the light the room throws back: next to none, where somebody's shadow is to be seen on it
uniform float gusts = 0.0;
uniform bool hem_all = false;           // the line runs round the foot as well (a tab of cloth, cut to a point)
instance uniform float stir = 1.0;
varying flat float own;                 // which one of its kind it is, by where it hangs

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

// (through a function, so that a hanging which casts a shadow does not have it drawn anew in every frame: bn_leaf.gdshader says why)
float clock() { return TIME; }

void vertex() {
	float k = smoothstep(0.0, 1.0, UV.y);
	k *= k;
	if (held > 0.0) { k *= smoothstep(1.0 - held, 1.0 - held - 0.25, UV.y); }
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = floor(h1(floor(w.x * 4.0) * 1.7 + floor(w.z * 4.0) * 3.1 + floor(w.y) * 0.7) * 7.999);
	float ph = w.x * 0.9 + w.z * 1.3;
	float t = clock();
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
		float s = mod(st + own * own_k, 8.0);
		if (abs(s - 3.0) < 0.5) { s = 7.0; }      // (strip 3's j-xi-j reads vertically like Latin letters on banners and flags)
		vec2 q = vec2((s + clamp(0.5 + (UV.x - 0.5) * 0.62, 0.02, 0.98)) / 8.0, UV.y);
		if (cols > 0.5) {
			vec2 p = (m - 0.03) / (size - 0.06);
			float cc = clamp(floor(p.x * cols), 0.0, cols - 1.0);
			float cw = (size.x - 0.06) / cols;
			float stc = mod(s + cc * 3.0, 8.0);
			if (abs(stc - 3.0) < 0.5) { stc = 7.0; }
			q = vec2((stc + clamp(0.5 + (fract(p.x * cols) - 0.5) * 0.74, 0.02, 0.98)) / 8.0, 0.02 + fract(own * 0.137 + cc * 0.29) * 0.4 + p.y * (size.y - 0.06) / (cw * 7.0));
			if (min(p.x, p.y) < 0.0 || max(p.x, p.y) > 1.0) { q = vec2(0.0); }
		}
		float i = texture(song, q).r;
		if (cols > 0.5) { i *= step(0.0001, q.x) * (0.35 + 0.9 * smoothstep(0.25, 0.6, l)); }      // (the ink has not taken everywhere)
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
	AO = thrown;
	AO_LIGHT_AFFECT = 0.0;
	NORMAL_MAP = texture(nrm, m / tile).rgb;
	NORMAL_MAP_DEPTH = 0.6;
}
