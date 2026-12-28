shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// WHAT HANGS IN THE HOUSE: a valance, a banner, a painted scroll, a sheet on the drying ground. UV 0..1 over the cloth (x across, y from its rod down), `size` its
// metres. A figure may be woven in or painted on (`fig`: a pattern set's picture, `figs`: how often it repeats, `win`: which piece of it). It moves with the
// draught, most at the hem. (After the house of the Black Ninth's, black_ninth/shaders/bn_hang.gdshader.)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D fig : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec2 size = vec2(0.8, 6.0);
uniform float tile = 0.9;
uniform vec3 tint = vec3(0.03);
uniform vec2 figs = vec2(0.0);          // 0: no figure
uniform vec4 win = vec4(0.0, 0.0, 1.0, 1.0);
uniform float fig_k = 1.0;
uniform float fig_sat = 1.0;
uniform float noblue = 0.0;             // what is blue in it is oxblood here: the house's blue is glass
uniform vec3 edge = vec3(0.42, 0.27, 0.08);
uniform float edge_w = 0.0;             // a line, metres in from the sides
uniform float hem = 0.0;                // a broad border of the tint round a painting (metres)
uniform float sway = 0.03;
uniform float back = 0.12;
uniform float sheen = 0.5;
uniform float gusts = 0.0;
uniform float pleat = 0.0;              // pleats that are only drawn: one every so many metres
uniform float worn = 0.0;
instance uniform float stir = 1.0;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	float k = smoothstep(0.0, 1.0, UV.y);
	k *= k;
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float ph = w.x * 0.9 + w.z * 1.3;
	float t = TIME;
	float g = 1.0 + gusts * (0.6 + 0.6 * sin(t * 0.31 + ph * 0.2) * sin(t * 0.83 + 1.7));
	float a = sin(t * 0.7 + ph + UV.y * 2.6) + 0.45 * sin(t * 1.43 + ph * 1.7 + UV.y * 5.1 + UV.x * size.x * 1.5) + 0.18 * sin(t * 2.9 + UV.y * 11.0 + UV.x * size.x * 5.0);
	VERTEX += NORMAL * a * sway * k * g * stir;
}

void fragment() {
	vec2 m = UV * size;
	float l = dot(texture(alb, m / tile).rgb, vec3(0.3333));
	vec3 c = tint * (0.5 + 1.0 * l);
	float inside = hem > 0.0 ? step(hem, min(min(m.x, size.x - m.x), min(m.y, size.y - m.y))) : 1.0;
	if (figs.x > 0.0) {
		vec2 u = hem > 0.0 ? (m - hem) / (size - 2.0 * hem) : UV;
		vec3 f = texture(fig, mix(win.xy, win.zw, u * figs)).rgb;
		float fl = dot(f, vec3(0.2126, 0.7152, 0.0722));
		float b = smoothstep(0.0, 0.10, f.b - max(f.r, f.g * 1.05)) * noblue;
		f = mix(f, vec3(0.42, 0.045, 0.035) * (fl * 2.2 + 0.05), b);
		c = mix(c, mix(vec3(fl), f, fig_sat) * (0.6 + 0.8 * l), fig_k * inside);
	}
	float wx = max(fwidth(m.x), fwidth(m.y)) + 1e-4;
	float ex = min(m.x, size.x - m.x);
	if (hem > 0.0) { ex = min(ex, min(m.y, size.y - m.y)); }
	float line = edge_w > 0.0 ? smoothstep(wx, -wx, abs(ex - edge_w * 1.6) - edge_w * 0.25) : 0.0;
	c = mix(c, edge * (0.6 + 0.8 * l), line);
	if (pleat > 0.0) {
		float p = sin(m.x / pleat * 6.2831853);
		c *= mix(0.62, 1.08, smoothstep(-1.0, 0.7, p));
	}
	if (worn > 0.0) {
		c = mix(c, vec3(dot(c, vec3(0.3333))) * 1.15, worn * 0.5 * vn(m * 0.7));
		c *= 1.0 - 0.35 * worn * smoothstep(0.72, 1.0, UV.y) * vn(m * 3.0);
	}
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = c * (1.0 + sheen * rim);
	METALLIC = line * 0.6;
	ROUGHNESS = mix(0.86, 0.45, line);
	SPECULAR = 0.25;
	BACKLIGHT = c * back;
	NORMAL_MAP = texture(nrm, m / tile).rgb;
	NORMAL_MAP_DEPTH = 0.5;
}
