shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PANE WITH A FLAME BEHIND IT: horn scraped until light comes through, talc split thin, waxed linen drawn over hoops. UV: 0..1 across it (a round shade: once round), 1 at its foot.
// One sees the flame through it, blurred, where it stands, and it moves behind the pane as one walks past; the pane itself takes up the rest, most where it is nearest. By day it is
// what it is made of.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.26, 0.16, 0.06);
uniform vec3 glow = vec3(1.0, 0.56, 0.20);
uniform float energy = 1.0;
uniform float deep = 0.87;            // how far behind the pane the flame stands, in widths of the pane (a round shade: 1)
uniform float tall = 2.46;            // how high the pane is, in the same measure (a round shade: in half its width)
uniform float foot = 0.34;            // how far up it the flame stands
uniform float spread = 0.40;          // how far it blurs the flame
uniform float veil = 0.50;            // the share of the light the whole pane takes up
uniform float streak = 0.0;           // 1: horn, whose clouds are drawn out up the pane and brown at the heart
uniform float cloudy = 3.0;
uniform float hoops = 0.0;            // > 0: a round shade over so many wires
uniform float flick = 0.35;
uniform float gloss = 0.40;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}

void fragment() {
	float fr = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 v = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), max(fr, 0.10));
	float up = (1.0 - UV.y) * tall;
	float y = up - foot * tall;
	vec2 g;
	float fall;
	if (hoops > 0.5) {
		float f = max(length(v.xz), 0.12);
		g = vec2(v.x / f, y - v.y / f * v.z / f);
		fall = pow(1.0 + y * y, -1.0);
	} else {
		vec2 p = vec2(fract(UV.x) - 0.5, y);
		g = p - v.xy / v.z * deep;
		fall = pow(1.0 + dot(p, p) / (deep * deep), -1.5);
	}
	float hot = exp(-(g.x * g.x + g.y * g.y * 0.32) / (spread * spread));
	vec2 u = vec2(UV.x, UV.y * tall * (hoops > 0.5 ? 0.159 : 1.0)) * (hoops > 0.5 ? 2.7 : 0.43);
	float cloud = clamp(pow(max(dot(texture(alb, u).rgb, L) / mean_l, 0.05), cloudy), 0.25, 1.6);
	vec3 thick = vec3(1.0);
	if (streak > 0.0) {
		vec2 q = vec2(UV.x * 1.7, up * 0.62);
		float w = gn(q * vec2(0.8, 1.1) + 5.0);
		float line = gn(vec2(q.x * 5.0 + 2.2 * w + 0.5 * q.y, q.y * 0.8 + 11.0));
		float heart = gn(vec2(q.x * 1.5 + 0.9 * w, q.y * 0.9) + 31.0) + 0.28 * line;
		cloud = mix(1.0, cloud, 0.25) * (1.0 + streak * (0.42 * line + 0.35 * w));
		thick = mix(vec3(1.0), vec3(0.50, 0.27, 0.11), streak * smoothstep(0.02, 0.46, heart));
	}
	float wire = 0.0;
	if (hoops > 0.5) {
		float h = (1.0 - UV.y) * hoops;
		float d = abs(fract(h + 0.5) - 0.5) / hoops * tall;
		float px = fwidth(up);
		wire = (1.0 - smoothstep(0.016, 0.022 + px, d)) * (1.0 - smoothstep(0.05, 0.25, px));
		cloud *= 1.0 + 0.10 * sin(TAU * (UV.x * 31.0 + 0.3 * sin(UV.x * 44.0))) * (1.0 - smoothstep(0.004, 0.016, fwidth(UV.x)));
	}
	float soot = 1.0 - 0.55 * smoothstep(0.70, 1.0, 1.0 - UV.y);
	float fl = 1.0 + flick * (0.06 * sin(TIME * 9.1 + NODE_POSITION_WORLD.x * 3.0) + 0.05 * sin(TIME * 5.3 + NODE_POSITION_WORLD.z * 2.0));
	float e = (veil * fall + (1.0 - veil) * 1.9 * hot) * soot * (1.0 - 0.72 * wire);
	ALBEDO = tint * mix(1.0, cloud, 0.6) * thick * (1.0 - 0.45 * wire) * mix(0.72, 1.0, soot);
	EMISSION = glow * mix(vec3(1.0, 0.78, 0.55), vec3(1.0, 1.12, 1.35), hot) * thick * energy * fl * e * cloud;
	ROUGHNESS = gloss;
	SPECULAR = 0.42;
}
