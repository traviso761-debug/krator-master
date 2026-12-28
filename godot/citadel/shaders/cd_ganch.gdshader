shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// CARVED GANCH, PAINTED, as in the old houses of the plain: straps that stand out, left nearly the colour of the plaster; leaves between them in the colour one calls the
// room by; and the ground behind the leaves, with its small holes, a deep one. (tools/make_ganch.py has parted the three.) From across the room it is one colour, and
// at an arm's length it is three. With `day` the ground takes the hour of the vault over it (cd_net.gdshader): morning by the door, night by the throne.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pat : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.6;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.8);
uniform vec3 plaster = vec3(0.78, 0.70, 0.56);
uniform float straps = 0.66;                   // how much of the paint has never been on them
uniform float nscale = 1.1;
uniform float gild = 0.0;                      // the straps in gold leaf instead (the upper walls of that hall)
uniform float beaten = 0.0;                    // sheet metal beaten into the same carved board: `tint` is the metal
uniform float day = 0.0;
uniform float start = -22.0;
uniform float length_ = 44.0;
uniform vec3 hours[9];
varying vec3 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { at = VERTEX; }

void fragment() {
	vec2 uv = UV / tile;
	float l = clamp(dot(texture(alb, uv).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.0, 1.5);
	vec2 m = texture(pat, uv).rg;
	vec2 w = vec2(at.x + at.z * 0.7, at.y + at.z * 0.3);
	float cloud = 0.6 * n2(w * 0.7 + 7.0) + 0.4 * n2(w * 2.6 + 31.0);
	vec3 leaf = tint;
	vec3 ground = tint * mix(vec3(0.40), tint / max(max(tint.r, tint.g), max(tint.b, 0.02)), 0.5) * 0.62;
	if (day > 0.0) {
		float s = clamp((at.z - start) / length_, 0.0, 0.9999) * 8.0;
		int i = int(s);
		vec3 h = mix(hours[i], hours[i + 1], s - float(i));
		ground = mix(ground, h * 0.80, day);
		leaf = mix(leaf, leaf * (h / max(max(h.r, h.g), h.b)), 0.30 * day);
	}
	float rub = smoothstep(0.55, 0.95, l) * smoothstep(0.42, 0.80, cloud) * 0.35;      // (where sleeves go by, the leaves have lost some of it)
	leaf = mix(leaf, plaster, rub);
	vec3 strap = mix(tint, plaster, straps);
	vec3 c = mix(leaf, ground, m.r);
	c = mix(c, strap, m.g);
	float leafed = gild * m.g * (1.0 - 0.55 * smoothstep(0.62, 0.90, 0.6 * n2(w * 3.7 + 50.0) + 0.4 * n2(w * 14.0 + 5.0)));      // (thin in places: the bole shows)
	c = mix(c, vec3(0.30, 0.075, 0.035), gild * m.g * 0.9);
	c = mix(c, vec3(0.60, 0.385, 0.125), leafed);
	c *= mix(1.0, l, 0.80) * mix(0.84, 1.14, cloud);
	ALBEDO = c;
	METALLIC = 0.80 * leafed;
	ROUGHNESS = mix(mix(0.80, 0.70, m.g), 0.42, leafed);
	SPECULAR = 0.3;
	if (beaten > 0.5) {
		float high = clamp(1.0 - m.r + 0.4 * m.g, 0.0, 1.0);
		c = tint * mix(0.34, 1.0, high) * mix(1.0, l, 0.30) * mix(0.84, 1.10, cloud);
		c = mix(c, vec3(0.045, 0.030, 0.018), (1.0 - high) * 0.62);      // (where no cloth gets to it is brown)
		ALBEDO = c;
		METALLIC = mix(0.50, 1.0, high);
		ROUGHNESS = mix(0.66, 0.27 + 0.16 * cloud, high);
		SPECULAR = 0.5;
	}
	NORMAL_MAP = texture(nrm, uv).xyz;
	NORMAL_MAP_DEPTH = nscale;
}
