shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// The evening itself (cd_evening.gd). mode 0, the ground: from the garden's dusk over a burning line into lapis, laid on wet, in long strokes from side to side; bars of cloud whose lower
// edges are leaf; two rows of trees far off; stars of leaf. mode 1, the trees near by: UV.x runs across a limb (-1..1), UV.y along it in metres, TANGENT.x over TANGENT.z five times half its breadth; dark, with
// its ridges and its lichen, and along either side a thread of the light that comes round it.
#include "res://citadel/shaders/cd_evening.gdshaderinc"
uniform int mode = 0;
varying float half_;

const int N = 9;
const float HIGH[9] = float[9](1.42, 2.24, 2.30, 2.62, 3.05, 3.65, 4.45, 5.70, 7.60);
// 1b2723 263531 c98a41 b9602f 97413d 6d3150 473262 2c3f76 1d3068
const vec3 SKY[9] = vec3[9](vec3(0.0110, 0.0203, 0.0168), vec3(0.0194, 0.0356, 0.0307), vec3(0.5840, 0.2540, 0.0529), vec3(0.4851, 0.1170, 0.0284), vec3(0.3095, 0.0529, 0.0467),
	vec3(0.1529, 0.0307, 0.0802), vec3(0.0630, 0.0319, 0.1221), vec3(0.0252, 0.0497, 0.1812), vec3(0.0123, 0.0296, 0.1384));

vec3 sky(float y) {
	vec3 c = SKY[0];
	for (int i = 0; i < N - 1; i++)
		c = mix(c, SKY[i + 1], smoothstep(HIGH[i], HIGH[i + 1], y));
	return c;
}

float cloud(vec2 q) {
	return 0.52 * n2(vec2(q.x * 0.15 + 4.0, q.y * 2.3)) + 0.31 * n2(vec2(q.x * 0.46 + 19.0, q.y * 5.2 + 3.0)) + 0.17 * n2(vec2(q.x * 1.7, q.y * 13.0));
}

// a row of trees far off: how deep inside one of their crowns (over 0)
float row(vec2 q, float foot, float cell, float r, float seed) {
	float i = floor(q.x / cell);
	float best = -1.0;
	for (float j = -1.0; j <= 1.0; j++) {
		vec2 h = vec2(h1(vec2(i + j, seed)), h1(vec2(i + j, seed + 7.0)));
		float slim = step(0.74, h1(vec2(i + j, seed + 13.0)));      // (a poplar among them)
		vec2 s = r * mix(vec2(1.30 + 0.6 * h.x, 0.86 + 0.40 * h.y), vec2(0.36, 1.75 + 0.6 * h.y), slim);
		vec2 c = vec2((i + j + 0.5 + 0.46 * (h.x - 0.5)) * cell, foot + s.y * 0.62);
		vec2 d = (q - c) / s;
		best = max(best, 1.0 - length(d));
	}
	return best;
}

void vertex() {
	at = VERTEX;
	half_ = TANGENT.x / max(TANGENT.z, 0.05) * 0.2;      // (a tangent keeps only its direction)
	TANGENT = normalize(cross(vec3(0.0, 1.0, 0.0), NORMAL));
	BINORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec2 q = laid(at);
	float px = max(length(vec2(length(dFdx(q)), length(dFdy(q)))) * 0.7, 1e-5);
	float lap = clamp(dot(texture(alb, q / 2.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.4, 1.5);
	float leaf = 0.0;
	vec3 c;
	float rough = 0.80;
	if (mode == 0) {
		float hand = 0.60 * n2(q * vec2(1.3, 21.0)) + 0.40 * n2(q * vec2(5.0, 74.0) + 9.0);
		float y = q.y + (0.20 * n2(vec2(q.x * 0.35, q.y * 1.1)) - 0.10) * smoothstep(2.3, 3.0, q.y);
		c = sky(y + (hand - 0.5) * 0.12) * mix(0.82, 1.16, hand);
		// the clouds: in bars, dark above, and lit from below along one line
		float bar = cloud(q);
		float up = cloud(q + vec2(0.0, 0.012));
		float edge = 0.585 + 0.045 * smoothstep(4.0, 5.6, q.y) + 0.25 * smoothstep(2.62, 2.45, q.y);
		float w = max(fwidth(bar), 0.004);
		float in_ = smoothstep(edge - w, edge + w, bar);
		vec3 dusk = mix(vec3(0.118, 0.030, 0.046), vec3(0.030, 0.026, 0.086), smoothstep(2.7, 4.8, q.y)) * mix(0.85, 1.25, hand);
		c = mix(c, dusk, in_ * 0.86);
		float steep = (up - bar) / 0.012;
		float deep = (bar - edge) / max(steep, 0.05);
		float line = step(0.20, steep) * smoothstep(-px, 0.0, deep) * (1.0 - smoothstep(0.0075, 0.0075 + px, deep)) * clamp(0.011 / px, 0.0, 1.0);
		leaf = max(leaf, line * smoothstep(0.20, 0.42, n2(q * vec2(3.0, 9.0) + 5.0)));
		// two rows of trees far off, the farther the redder, and here and there something still shines in them
		float b1 = row(q, 2.19, 0.55, 0.19, 3.0) + 0.42 * (n2(q * 10.0) - 0.5) + 0.20 * (n2(q * 29.0) - 0.5);
		float b2 = row(q + vec2(0.3, 0.0), 1.98, 0.86, 0.28, 9.0) + 0.44 * (n2(q * 7.0 + 4.0) - 0.5) + 0.20 * (n2(q * 23.0 + 4.0) - 0.5);
		c = mix(c, vec3(0.170, 0.040, 0.052) * mix(0.9, 1.15, hand), smoothstep(-0.02, 0.05, b1) * 0.90);
		float lost = smoothstep(0.62, 0.72, n2(q * 23.0 + 70.0)) * clamp(0.02 / px, 0.0, 1.0);
		c = mix(c, vec3(0.042, 0.020, 0.052) * mix(0.8, 1.3, hand), smoothstep(-0.02, 0.05, b2) * (0.96 - 0.35 * lost));
		vec2 g = q / 0.085;
		vec2 gi = floor(g);
		float fr = length(g - gi - 0.5 - 0.5 * (vec2(h1(gi), h1(gi + 5.0)) - 0.5)) * 0.085;
		leaf = max(leaf, step(0.62, h1(gi + 21.0)) * step(0.10, b2) * (1.0 - smoothstep(0.0075, 0.0085 + px, fr)) * clamp(0.013 / px, 0.0, 1.0));
		// the ground, and a channel in it that has the sky
		float wet = smoothstep(0.0, 0.012, q.y - 1.795 - 0.008 * n2(vec2(q.x * 2.0, 1.0))) * smoothstep(0.0, 0.012, 1.855 + 0.008 * n2(vec2(q.x * 2.4, 9.0)) - q.y);
		c = mix(c, vec3(0.40, 0.135, 0.036) * mix(0.6, 1.2, hand), wet * 0.85);
		// stars
		vec2 s = q / 0.47;
		vec2 si = floor(s);
		vec2 sp = (s - si - 0.5 - 0.62 * (vec2(h1(si + 2.0), h1(si + 9.0)) - 0.5)) * 0.47;
		float size = mix(0.0065, 0.0135, h1(si + 31.0));
		float star = max(abs(sp.x) + abs(sp.y) - size * 1.25, min(abs(sp.x), abs(sp.y)) * 2.2 + max(abs(sp.x), abs(sp.y)) - size * 1.9);
		leaf = max(leaf, step(0.55 - 0.25 * smoothstep(4.6, 7.0, q.y), h1(si + 44.0)) * smoothstep(4.3, 5.4, q.y) * (1.0 - in_) * (1.0 - smoothstep(0.0, max(px, 0.0008), star)) * clamp(size * 1.4 / px, 0.0, 1.0));
	} else {
		float u = UV.x;
		float r = max(half_, 0.002);
		float mm = clamp(1.0 - px / 0.010, 0.0, 1.0);
		vec2 b = vec2(asin(clamp(u, -0.999, 0.999)) * r, UV.y);
		float ridge = 0.6 * n2(b * vec2(74.0, 9.0) + 1.5 * n2(b * vec2(12.0, 5.0))) + 0.4 * n2(b * vec2(190.0, 26.0) + 7.0);
		float big = smoothstep(0.02, 0.07, r);
		c = vec3(0.0165, 0.0100, 0.0200);
		c = mix(c, vec3(0.052, 0.030, 0.045), smoothstep(0.52, 0.74, ridge) * mm * big * (1.0 - abs(u) * 0.5));
		float moss = smoothstep(0.60, 0.72, n2(b * vec2(16.0, 7.0) + 21.0)) * big * mm * smoothstep(0.25, 0.7, n2(b * 95.0));
		c = mix(c, vec3(0.062, 0.115, 0.098), moss * 0.62);
		// the light comes round it: warm low down, violet higher up (smoothed by pixel width so far limbs never break into bright dots)
		vec3 round_ = mix(vec3(0.50, 0.150, 0.040), vec3(0.150, 0.080, 0.180), smoothstep(2.4, 4.6, q.y));
		float side = (1.0 - abs(u)) * r;
		float rim_w = 0.0068 + 0.05 * r;
		float rim_a = (1.0 - smoothstep(0.0030, rim_w + px * 1.6, side)) * clamp(rim_w / max(px, rim_w), 0.0, 1.0);
		c = mix(c, round_, rim_a * (0.45 + 0.55 * n2(vec2(UV.y * 7.0, sign(u) * 3.0))) * smoothstep(0.008, 0.020, r) * 0.85);
		rough = 0.70;
	}
	c = mix(c, gold * mix(1.0, 0.66, smoothstep(0.35, 0.85, n2(q * 17.0))), leaf);
	vec3 br = broken(q, px);
	float lean = leant(q);
	vec3 bare = vec3(0.335, 0.285, 0.205) * mix(0.75, 1.10, n2(q * 40.0));
	c = mix(c, bare * 0.72, max(br.x, 0.0));
	c = mix(c, vec3(0.62, 0.57, 0.47), max(br.y * 0.85, lean * 0.42));
	c *= 1.0 - 0.75 * br.z;
	// what heads and shoulders leave on a wall
	c *= mix(1.0, 0.72, smoothstep(1.95, 1.45, q.y) * 0.8);
	leaf *= (1.0 - br.x) * (1.0 - br.y);
	float leaf_glint = leaf * (1.0 - smoothstep(0.006, 0.022, px));
	ALBEDO = c * mix(0.80, 1.10, lap);
	METALLIC = leaf_glint * 0.86;
	ROUGHNESS = mix(rough, 0.34, leaf_glint);
	SPECULAR = 0.26;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = mix(0.40, 0.15, leaf);
}
