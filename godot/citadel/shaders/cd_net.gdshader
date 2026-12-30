shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE VAULT of the Hall of the Decree between its ribs: lime, a little smoked toward the crown, and on it lines of soot-black that follow the ribs inward, one
// inside the other, until there is no room for another. The ribs go in plan from springing to springing, one bay on or two, either way (cd_z_decree.gd
// _vault draws them by the same rule); how far a point is from the nearest of them is measured on the vault, not on the plan, so a line is as wide
// at the foot as at the crown.
// With `day` the webs are painted, and all of them together are one day: it is early over the door, noon over the middle, and night over the throne. Every web is one
// person's work, a little lighter or darker than its neighbour, in lime, with the brush in it; toward evening the lines are gold, and where it is night there are stars.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 tint = vec3(0.80, 0.775, 0.72);
uniform float half_ = 9.65;
uniform float bay = 8.8;
uniform float start = -22.0;
uniform float gap = 0.24;
uniform float wide = 0.017;
uniform vec3 pen = vec3(0.060, 0.052, 0.046);
uniform float day = 0.0;                       // how far the paint covers
uniform float length_ = 44.0;
uniform vec3 hours[9];                         // linear: from the first light to the stars
uniform vec3 gold = vec3(0.62, 0.36, 0.09);
varying vec3 at;
varying vec3 up;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { at = VERTEX; up = NORMAL; }

void fragment() {
	float cy = max(abs(normalize(up).y), 0.06);
	vec3 gx = dFdx(at);
	vec3 gy = dFdy(at);
	float d = 1e3;
	vec4 web = vec4(0.0);
	float px = 1.0;      // (how much farther from the rib the next pixel is: along a line hardly at all)
	for (int i = 0; i < 4; i++) {
		float m = i == 0 ? -2.0 : (i == 1 ? -1.0 : (i == 2 ? 1.0 : 2.0));
		float ph = (at.z - start) / bay - m * (at.x + half_) / (2.0 * half_);
		vec2 way = vec2(-m / (2.0 * half_), 1.0 / bay);
		float g = length(vec2(way.x * cy, way.y));
		web[i] = floor(ph);
		float q = abs(ph - floor(ph + 0.5)) / g;
		if (q < d) {
			d = q;
			px = length(vec2(dot(gx.xz, way), dot(gy.xz, way))) / g + 1e-5;
		}
	}
	float e = d - 0.20;      // (from the rib's edge)
	float n = max(floor(e / gap + 0.5), 1.0);
	float wd = wide * (1.0 + 0.5 * step(n, 1.0));
	float ln = clamp((wd * 0.5 - abs(e - n * gap)) / px + 0.5, 0.0, min(1.0, wd / px));
	ln = mix(ln, wide / gap, smoothstep(0.45, 1.0, px / gap)) * step(0.0, e);
	vec2 uv = at.xz / 2.8;
	vec3 t = texture(alb, uv).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float cloud = 0.90 + 0.20 * n2(at.xz * 0.55) * (0.6 + 0.8 * n2(at.xz * 2.3 + 5.0));
	float smoke = 0.24 * smoothstep(17.5, 24.0, at.y) * (0.7 + 0.6 * n2(at.xz * 0.8 + 21.0));
	vec3 c = tint * mix(1.0, l, 0.5) * cloud * mix(vec3(1.0), vec3(0.62, 0.52, 0.40), smoke);
	vec3 line_ = pen * (0.8 + 0.4 * n2(at.xz * 3.1));
	float metal = 0.0;
	float ro = 0.80;
	if (day > 0.0) {
		float who = h1(vec2(web.x * 7.0 + web.y * 3.0, web.z * 5.0 + web.w * 11.0) + 17.0);
		float t = clamp((at.z - start) / length_, 0.0, 1.0);
		float tw = ((web.x + web.y + web.z + web.w) * 0.25 + 0.5) * bay / length_;      // (the middle of the web: each is one hour, and its neighbour another)
		float s = clamp(mix(tw, t, 0.30) + (who - 0.5) * 0.085 + 0.055 * mod(n, 2.0) - 0.0275, 0.0, 0.9999) * 8.0;      // (and between its lines two that lie side by side take turns)
		int i = int(s);
		vec3 h = mix(hours[i], hours[i + 1], s - float(i));
		float wash = n2(at.xz * 0.55 + 3.0) * 0.6 + n2(at.xz * vec2(1.7, 2.6) + 40.0) * 0.4;
		h *= mix(0.72, 1.30, wash) * mix(0.90, 1.10, who) * mix(1.0, clamp(l, 0.5, 1.5), 0.55);
		h = mix(h, h * vec3(0.55, 0.47, 0.40), smoke * 1.3);
		h *= mix(0.62, 1.0, smoothstep(0.0, 0.34, e));      // (along the ribs the soot lies that nobody gets out)
		float bare = smoothstep(0.60, 0.92, n2(at.xz * 0.9 + 60.0) * 0.55 + n2(at.xz * 4.1) * 0.30 + l * 0.12) * 0.34;      // (and in places it has gone thin)
		c = mix(c, h, day * (1.0 - bare));
		float eve = smoothstep(0.50, 0.66, t);
		float gild = eve * day * (0.55 + 0.45 * n2(at.xz * 2.7 + 11.0));
		line_ = mix(line_, gold, gild);
		metal = ln * gild * 0.9;
		ro = mix(ro, 0.36, metal);
		// the stars: a few to begin with, then all of them
		vec2 sv = vec2(at.x / cy, at.z) * 1.25;
		vec2 si = floor(sv);
		vec2 sp_ = vec2(h1(si + 3.1), h1(si + 71.7)) * 0.62 + 0.19;
		vec2 sd = sv - si - sp_;
		float an = atan(sd.y, sd.x);
		float big = mix(0.030, 0.088, pow(h1(si + 29.0), 3.0));
		float ray = big * (0.62 + 0.38 * cos(an * 8.0));
		float fw = max(length(vec2(dFdx(sv.x), dFdy(sv.x))), length(vec2(dFdx(sv.y), dFdy(sv.y)))) + 1e-5;
		float st = clamp((ray - length(sd)) / fw + 0.5, 0.0, 1.0) * min(1.0, big / fw) * step(h1(si + 7.0), smoothstep(0.60, 0.92, t) * 0.85) * smoothstep(0.03, 0.10, e);
		c = mix(c, gold, st);
		metal = max(metal, st * 0.95);
		ro = mix(ro, 0.30, st);
	}
	c = mix(c, line_, ln * 0.92);
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = ro;
	SPECULAR = 0.3;
	NORMAL_MAP = texture(nrm, uv).xyz;
	NORMAL_MAP_DEPTH = 0.18;
}
