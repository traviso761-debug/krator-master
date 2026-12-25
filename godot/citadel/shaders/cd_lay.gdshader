shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE SONG LAID IN A FLOOR: brass let into black stone, and everybody's feet over it for some centuries. UV: the sheet of letters (cd_ink), its tops toward the
// middle of the house. The stone lies in the zone's own metres. An eight-sided way goes round the zone's middle, `mid` metres from it: there the brass is bright and
// worn below the stone; beside it, where nobody treads, it is brown and butter and dust lie in it.
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.1;
uniform vec2 sheet = vec2(3960.0, 2664.0);
uniform float tile = 2.1;
uniform vec3 stone = vec3(0.020, 0.0185, 0.017);
uniform vec3 brass = vec3(0.66, 0.44, 0.17);
uniform vec3 brown = vec3(0.105, 0.066, 0.030);
uniform float mid = 11.2;
uniform float half_ = 1.10;
varying vec3 at;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float ch(vec2 u) { return texture(ink, u).r; }

void vertex() {
	at = VERTEX;
}

void fragment() {
	float oct = 0.0;
	vec2 dir = vec2(0.0, 1.0);
	for (int i = 0; i < 4; i++) {
		float t = float(i) * 0.78539816;
		vec2 n = vec2(cos(t), sin(t));
		float d = abs(dot(at.xz, n));
		if (d > oct) { oct = d; dir = vec2(-n.y, n.x); }
	}
	float slow = gn(at.xz * 0.9) + 0.5 * gn(at.xz * 2.3 + 7.0);
	float fine = gn(at.xz * 13.0) * 0.6 + gn(at.xz * 41.0 + 3.0) * 0.4;
	float feet = clamp(1.0 - smoothstep(0.10, half_ * 0.98, abs(oct - mid)) + slow * 0.35, 0.0, 1.0);
	vec2 e = vec2(2.0) / sheet;
	float a = ch(UV);
	float w = max(fwidth(UV.x) * sheet.x, 1.0);
	vec2 g = vec2(ch(UV + vec2(e.x, 0.0)) - ch(UV - vec2(e.x, 0.0)), ch(UV + vec2(0.0, e.y)) - ch(UV - vec2(0.0, e.y)));
	float soft = clamp(0.10 * w, 0.03, 0.30);
	float k = smoothstep(0.42 - soft, 0.42 + soft, a);
	float joint = smoothstep(0.25 - soft, 0.25, a) * (1.0 - k);      // the hair's breadth between the two
	vec3 s = texture(alb, at.xz / tile).rgb;
	float l = dot(s, L) / mean_l;
	// slabs, an arm long, each cut from another place
	float along = dot(at.xz, dir);
	float jw = max(fwidth(along), 0.0015);
	float slab = floor(along / 1.13);
	float seam = 1.0 - smoothstep(0.0025, 0.0025 + jw * 1.4, abs(fract(along / 1.13) - 0.0) * 1.13 < 0.5 ? fract(along / 1.13) * 1.13 : (1.0 - fract(along / 1.13)) * 1.13);
	float own = 0.86 + 0.28 * fract(sin((slab + floor(dir.x * 7.0)) * 43.7) * 913.1);
	vec3 st = stone * mix(1.0, l, 0.55) * own * (1.0 + 0.5 * slow);
	st = mix(st, st * 0.75 + vec3(0.021, 0.017, 0.013), (1.0 - feet) * clamp(0.55 + slow + fine * 0.5, 0.0, 1.0));      // (dust and butter where nobody walks)
	vec3 br = mix(brown * (0.8 + 0.5 * fine), brass, clamp(feet * 1.05 - 0.12 + 0.35 * fine, 0.0, 1.0));
	vec3 c = mix(st, br, k);
	c *= 1.0 - 0.75 * joint;
	c *= 1.0 - 0.7 * seam * (1.0 - 0.55 * k);
	ALBEDO = c;
	METALLIC = k * mix(0.55, 1.0, feet);
	ROUGHNESS = clamp(mix(mix(0.62, 0.25, feet) + 0.10 * fine, mix(0.60, 0.27, feet) + 0.12 * fine, k), 0.12, 1.0);
	vec3 nm = texture(nrm, at.xz / tile).rgb;
	vec2 dn = (nm.xy - 0.5) * 0.30 * (1.0 - k) - g * 0.42 / max(1.0, w * 0.6) + vec2(fine, -fine) * 0.02;
	NORMAL_MAP = vec3(clamp(0.5 + dn, 0.0, 1.0), 1.0);
	SPECULAR = 0.45;
}
