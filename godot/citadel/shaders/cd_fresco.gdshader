shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// PAINTED LIME: a ground of one colour, laid on with a wide brush while the wall was wet, and on it what a finer hand has painted (`pic`: where that has no paint, alpha 0, the ground
// is seen). What is gold in the picture is leaf. The great arches of the Hall of the Decree are painted so, each pair in the colour of the hour that the vault has over it (cd_z_decree.gd):
// a scroll of vines (tr_scroll), and in it the cypress with the almond tree wound round it (tr_almond). It has been there for six generations: in places it has come off, and the lime
// shows; and where sleeves go by, between `rub.x` and `rub.y`, it is thin.
// The same for the lacquer of the doors (cd_doors.gd): there the ground lies smooth under oil varnish (`gloss`, `spec`, `cloudy`), and what is under it is wood.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform float tile = 2.6;
uniform vec3 tint = vec3(0.3);
uniform vec3 lime = vec3(0.66, 0.60, 0.49);
uniform vec2 size = vec2(0.64, 1.12);          // how large the picture is laid, in metres; 0: once over the whole face (UV from 0 to 1)
uniform float turn = 0.0;                      // 1: what is up in the picture goes along UV.x (a vine that climbs an arch, whose face is unrolled along its line)
uniform float age = 0.5;
uniform vec2 rub = vec2(0.0);
uniform float nscale = 0.45;
uniform float gloss = 0.80;                    // how rough it is: lime .80, varnish .3
uniform float spec = 0.28;
uniform float cloudy = 1.0;                    // how unevenly the ground was laid on
uniform vec3 leafc = vec3(0.60, 0.37, 0.115);  // what is laid on where the picture has gold (in the Grand Vizier's house it is tin)
uniform float leafm = 0.85;                    // and how much of a metal that is
uniform float gilded = 0.0;                    // 1: the ground itself is leaf, sheet by sheet, and the plants stand on it
varying vec3 at;

const vec3 GOLD = vec3(0.578, 0.352, 0.089);   // (what the pictures paint for it: c8a054)

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { at = VERTEX; }

void fragment() {
	vec2 q = vec2(at.x + at.z * 0.93, at.y + 40.0);
	vec2 uv = size.x > 0.0 ? (turn > 0.5 ? vec2(UV.y, -UV.x) : UV) / size : UV;
	vec4 p = texture(pic, uv);
	float l = clamp(dot(texture(alb, q / tile).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.0, 1.6);
	float cloud = 0.50 * n2(q * 0.7 + 5.0) + 0.30 * n2(q * vec2(1.3, 3.9) + 17.0) + 0.20 * n2(q * vec2(4.0, 21.0) + 3.0);
	vec3 ground = tint * mix(1.0, mix(0.70, 1.30, cloud), cloudy) * mix(1.0, l, 0.55 * cloudy);
	ground = mix(ground, ground * vec3(1.10, 1.0, 0.88), n2(q * 0.31 + 70.0) * cloudy);
	if (gilded > 0.0) {      // (a sheet is a hand's breadth; each lies a hair over the one before it, and where two lie it is a little deeper in colour)
		vec2 sh = q / 0.094 + vec2(0.0, 0.37 * floor(q.x / 0.094));
		vec2 fs = abs(fract(sh) - 0.5);
		float lap = smoothstep(0.455, 0.480, max(fs.x, fs.y));
		ground = mix(ground, tint * mix(0.90, 1.10, h1(floor(sh) + 9.0)) * mix(0.86, 1.12, n2(q * vec2(7.0, 9.0))) * (1.0 - 0.20 * lap), gilded);
	}
	float leaf = smoothstep(0.20, 0.07, distance(p.rgb, GOLD));
	vec3 paint = p.rgb * mix(0.80, 1.14, n2(q * 13.0 + 9.0)) * mix(1.0, l, 0.35);
	paint = mix(paint, leafc * mix(0.75, 1.1, n2(q * 31.0)), leaf);
	float on = p.a * (1.0 - 0.30 * smoothstep(0.55, 0.85, n2(q * 5.0 + 90.0)));
	vec3 c = mix(ground, paint, on);
	float metal = mix(gilded * 0.88, leaf * leafm, on);
	// what has come off, in flakes with an edge; and what has been rubbed off
	float flake = 0.50 * n2(q * 2.3 + 60.0) + 0.32 * n2(q * 9.0 + 8.0) + 0.18 * n2(q * 37.0 + 2.0);
	float gone = smoothstep(0.735, 0.765, flake) * age;
	float worn = rub.y > rub.x ? smoothstep(rub.x - 0.25, rub.x + 0.05, at.y) * smoothstep(rub.y + 0.30, rub.y - 0.05, at.y) * (0.25 + 0.75 * n2(q * vec2(1.7, 3.0) + 33.0)) * 0.34 * age : 0.0;
	float bare = clamp(gone + worn, 0.0, 1.0);
	c = mix(c, lime * mix(0.80, 1.08, cloud) * mix(1.0, l, 0.7), bare);
	metal *= 1.0 - bare;
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = mix(mix(gloss, 0.80, bare), min(gloss, 0.40), metal);
	SPECULAR = mix(spec, 0.28, bare);
	NORMAL_MAP = texture(nrm, q / tile).xyz;
	NORMAL_MAP_DEPTH = nscale;
}
