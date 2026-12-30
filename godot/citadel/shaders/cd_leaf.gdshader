shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// LEAVES AND FLOWERS ON CARDS, as godot/sanctum/shaders/sn_leaf.gdshader, for a house that loves red: each card's own cell by its number, two tints
// between which it takes its own. pin: 0 the whole card moves, 1 rooted at its foot, 2 hung from its head, 3 as its green says (a whip of several lengths of the picture). up: lit as the bed it grows in is.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 grid = vec2(1.0, 1.0);
uniform vec3 tint = vec3(1.0);
uniform vec3 tint2 = vec3(1.0);
uniform float sat = 1.0;
uniform float pin = 1.0;
uniform float sway = 0.03;
uniform float back = 0.5;
uniform float cut = 0.36;
uniform float up = 0.0;
uniform vec4 pick = vec4(-1.0);      // the cells it may take, if not any
uniform float petal = 0.0;      // how pale a point of the picture must be to be a petal and take the dye; twigs, buds and the eye of a flower keep their own colour (0: all of it takes the dye)
uniform float among = 0.0;      // the share of cards that are leaf and not flower
uniform float edge = 0.0;       // a card seen edge on is a streak: how far it must be turned towards the eye to be there at all (0: always)
uniform float thru = 0.0;       // how much of the sun comes down through the crown from leaf to leaf (the shadows know only of what goes straight): some have it on them and glow, most do not
uniform float turns = 0.0;      // its colour goes by the bough and not by the leaf (COLOR.b: how far this one has turned)
global uniform vec3 cd_sun;
uniform vec4 leafy = vec4(0.0);      // rgb: the leaves under a plume of flowers; w: from which height of the picture they begin (0: it has none)
varying flat float own;      // (flat: on its way over the card it picks up the last digit, and the hash below makes another flower of that at every point of the picture)

float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453); }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 o = MODEL_MATRIX[3].xyz;
	own = h1(floor(UV.x) + floor(o.x * 7.0) + floor(o.z * 13.0));
	float k = pin > 2.5 ? COLOR.g * COLOR.g : pin > 1.5 ? UV.y * UV.y : (pin > 0.5 ? (1.0 - UV.y) * (1.0 - UV.y) : 1.0);
	float ph = w.x * 0.7 + w.z * 0.9 + w.y * 0.35;
	VERTEX += vec3(sin(TIME * 1.1 + ph), 0.35 * sin(TIME * 1.7 + ph * 1.7), cos(TIME * 0.9 + ph * 1.3)) * sway * k;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), up));
}

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(clamp(fract(UV.x), 0.012, 0.988), clamp(UV.y, 0.012, 0.988));
	vec2 c = floor(vec2(h1(id + own * 91.0) * grid.x, h1(id + 17.0 + own * 57.0) * grid.y));
	if (pick.x >= 0.0) {
		float one = pick[int(floor(h1(id + own * 91.0) * 3.999))];
		c = vec2(mod(one, grid.x), floor(one / grid.x));
	}
	vec2 gx = dFdx(vec2(UV.x, UV.y)) / grid;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) / grid;
	vec4 t = textureGrad(alb, (c + u) / grid, gx, gy);
	float lod = log2(max(length(gx), length(gy)) * 1024.0 + 1.0);
	float l = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 raw = mix(vec3(l), t.rgb, sat);
	vec3 c3 = raw * mix(tint, tint2, turns > 0.0 ? clamp(COLOR.b + (own - 0.5) * 0.36, 0.0, 1.0) : own);
	if (petal > 0.0) {
		vec3 dye = h1(id + 23.0) < among ? mix(vec3(0.070, 0.135, 0.030), vec3(0.150, 0.215, 0.055), h1(id + 3.0)) : mix(tint, tint2, own);
		c3 = mix(t.rgb * vec3(0.92, 1.02, 0.70), raw * dye, smoothstep(petal * 0.33, petal, l));
	}
	if (leafy.w > 0.0) c3 = mix(c3, raw * leafy.rgb * mix(0.80, 1.25, h1(id + 3.0)), smoothstep(leafy.w - 0.05, leafy.w + 0.08, u.y));
	float far_l = smoothstep(1.2, 3.8, lod);
	ALBEDO = c3 * mix(0.80 + 0.40 * h1(id + 5.0), 0.94 + 0.12 * h1(id + 5.0), far_l) * COLOR.r;      // (COLOR: a shrub is dark inside; whatever has none is white)
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = ALBEDO * back;
	if (thru > 0.0) {
		float g = h1(id + 41.0);
		EMISSION = ALBEDO * vec3(1.10, 1.16, 0.55) * cd_sun * thru * mix(0.22 + 1.30 * g * g * g, 0.45, far_l);
	}
	ROUGHNESS = mix(0.70, 0.88, far_l);
	SPECULAR = 0.05;      // (more, and a leaf seen edge on against the sun shines like a plate: cypresses had a white fringe)
	float seen = abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX)) + vec3(1e-9)), VIEW));
	ALPHA = t.a * (1.0 + 0.11 * min(lod, 3.2)) * (edge > 0.0 ? smoothstep(edge * 0.4, edge, seen) : 1.0);
	ALPHA_SCISSOR_THRESHOLD = cut;
}
