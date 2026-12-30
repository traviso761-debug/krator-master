shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, shadows_disabled;
// WATER ONE STANDS UNDER (cd_lake_porch.gd): a hand of it over panes of glass, seen from below. What one sees in it is what is over it, bent by its small swells: a white vault,
// brightest toward the front, where the daylight comes in over the water's edge; the sky itself, low in the north; and by night a flame in every boat. The room over it is not drawn
// a second time, it is reckoned: a vault this wide and this high, a front with an arch in it. In the zone's axes, y up; the plane lies level.
uniform vec3 mid = vec3(0.0, -24.1, -32.0);      // the water's middle
uniform vec2 half_ = vec2(3.6, 4.4);
uniform float high = 3.0;                // the vault's crown, over the water
uniform vec2 gate = vec2(2.2, 2.0);      // the front's opening over the water's edge: half its width, its height
uniform vec3 sky = vec3(0.45, 0.66, 1.0);
uniform vec3 lime = vec3(0.80, 0.86, 0.84);      // the vault, where the day is on it
uniform vec3 through = vec3(0.47, 0.90, 0.83);   // what glass and water leave of white
uniform float flames = 0.0;              // 1: they are lit
uniform vec4 boat[38];                   // x, z from the middle; which way (radians); its length
uniform float drift = 0.045;             // how fast the water goes north, metres a second
uniform float strong = 1.0;
uniform float glass = 0.19;             // how far under the water its panes are
uniform vec3 to_sun = vec3(0.0, 0.45, -0.89);
uniform float bent = 0.50;
uniform float soft = 0.06;
global uniform vec3 cd_sun;
varying vec3 at;
#include "res://citadel/shaders/cd_web.gdshaderinc"

float h1(vec2 p) { vec3 q = fract(vec3(mod(p, 4096.0).xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
const vec3 SLOPE[9] = { vec3(5.1, 1.2, 0.30), vec3(-2.3, 6.4, 0.27), vec3(8.7, -4.9, 0.20), vec3(-10.2, -5.8, 0.15), vec3(3.9, 13.6, 0.13),
	vec3(17.5, 6.1, 0.085), vec3(-13.4, 15.2, 0.072), vec3(6.6, -24.0, 0.050), vec3(27.0, -11.0, 0.036) };

void vertex() { at = VERTEX - mid; }

// how the water leans here
vec2 lean(vec2 p, float t, float px) {
	vec2 g = vec2(0.0);
	for (int j = 0; j < 9; j++) {
		vec3 w = SLOPE[j];
		float k = length(w.xy);
		g += w.xy / k * w.z * cos(dot(w.xy, p + vec2(0.0, t * drift)) + t * sqrt(k) * 0.85 + float(j) * 2.4) * clamp(1.6 - k * px * 0.9, 0.0, 1.0);
	}
	return g;
}

void fragment() {
	vec2 p = at.xz;
	float t = mod(TIME, 3600.0);
	float px = length(fwidth(p)) + 1e-5;
	vec2 g = lean(p, t, px);
	// about every hull the water is drawn up a little, and small rings go out from it when it stirs
	float near_ = 9.0;
	for (int j = 0; j < 38; j++) {
		vec2 d = p - boat[j].xy;
		if (dot(d, d) > 0.60) continue;
		float c = cos(boat[j].z), s = sin(boat[j].z);
		vec2 q = vec2(c * d.x - s * d.y, s * d.x + c * d.y);
		float e = length(q / (boat[j].w < 0.0 ? vec2(-0.46 * boat[j].w) : vec2(0.125, 0.45) * max(boat[j].w, 0.05))) - 1.0;      // (over nought: outside its waterline; a length under nought: a round one)
		near_ = min(near_, max(e, 0.0) * abs(boat[j].w) * 0.20);
		float r = length(d) + 1e-4;
		g += d / r * (0.10 * exp(-max(e, 0.0) * 7.0) + 0.05 * sin(r * 62.0 - t * 5.0) * smoothstep(0.7, 0.2, r) * smoothstep(0.35, 1.0, sin(t * 0.7 + float(j) * 2.1)));
	}
	vec3 v = normalize(transpose(mat3(MODEL_MATRIX)) * (INV_VIEW_MATRIX * vec4(VERTEX, 0.0)).xyz);      // from the eye up into it
	v.y = max(v.y, 0.02);
	vec3 d = normalize(v + vec3(-g.x, 0.0, -g.y) * 0.62);
	d.y = max(d.y, 0.03);
	vec2 u = p * 15.0;
	float net = web(u, t * 0.42, length(fwidth(u)));
	// what that ray meets: the front, or the vault
	float tz = d.z < 0.0 ? (-half_.y - p.y) / d.z : 1e5;
	vec2 f = vec2(p.x + d.x * tz, d.y * tz);
	float out_ = tz < 1e4 ? (1.0 - smoothstep(-0.10, 0.10, abs(f.x) - gate.x * sqrt(max(1.0 - pow(clamp(f.y / gate.y, 0.0, 1.0), 2.4), 0.0)))) * step(f.y, gate.y) : 0.0;
	float a = dot(d.xy / vec2(half_.x, high), d.xy / vec2(half_.x, high));      // (its section taken for half an oval)
	float b = dot(vec2(p.x, 0.0) / vec2(half_.x, high), d.xy / vec2(half_.x, high));
	float c0 = p.x * p.x / (half_.x * half_.x) - 1.0;
	float tv = (-b + sqrt(max(b * b - a * c0, 0.0))) / max(a, 1e-4);
	vec3 w = vec3(p.x, 0.0, p.y) + d * tv;
	float deep = clamp((w.z + half_.y) / (2.0 * half_.y), 0.0, 1.0);
	float lit = (0.13 + 1.05 * exp(-deep * 2.5)) * (0.58 + 0.42 * smoothstep(0.0, high, w.y));
	float rib = abs(fract((w.z + half_.y) / (half_.y / 3.0)) - 0.5) * half_.y / 3.0;
	vec3 l = mix(lime * lit, lime * lit * vec3(0.90, 0.62, 0.30), 0.55 - 0.55 * smoothstep(0.02, 0.24, rib));      // (its ribs are gilt)
	l = mix(l, sky * (1.15 - 0.35 * clamp(f.y / gate.y, 0.0, 1.0)), out_);
	// the sun itself, broken up; and the piece of the water that it reaches over the edge
	float shone = 0.0;
	if (to_sun.z < -0.05 && to_sun.y > 0.03) {
		float x = max(dot(d, to_sun), 0.0);
		l += cd_sun * out_ * (pow(x, 700.0) * 26.0 + pow(x, 30.0) * 0.8);
		vec3 q = vec3(p.x, 0.0, p.y) - to_sun * ((p.y + half_.y) / to_sun.z);
		shone = smoothstep(0.0, 0.10, gate.x * sqrt(max(1.0 - pow(clamp(q.y / gate.y, 0.0, 1.0), 2.4), 0.0)) - abs(q.x)) * (1.0 - smoothstep(gate.y - 0.12, gate.y, q.y));
	}
	l *= 0.80 + 1.3 * net;
	l += cd_sun * vec3(0.13, 0.25, 0.20) * shone * (0.35 + 1.9 * net);
	// by night: a flame over every hull, and the way it lies broken in the swell
	vec3 fire = vec3(0.0);
	if (flames > 0.001) {
		vec3 o = vec3(p.x, 0.0, p.y);
		for (int j = 0; j < 38; j++) {
			vec3 q = vec3(boat[j].x, 0.20 + 0.05 * h1(vec2(float(j), 3.0)), boat[j].y) - o;
			float r2 = dot(q, q);
			if (r2 > 5.0) continue;
			float r = sqrt(r2);
			float flick = 0.84 + 0.16 * sin(t * (7.0 + 3.0 * h1(vec2(float(j), 8.0))) + float(j) * 1.7) * sin(t * 2.3 + float(j));
			float x = 1.0 - dot(q / r, d);
			fire += vec3(1.0, 0.47, 0.15) * flames * flick * (exp(-x * 190.0) * 2.6 + exp(-x * 22.0) * 0.13 + 0.0075 / (0.045 + r2));
		}
	}
	float cosv = clamp(v.y, 0.0, 1.0);
	float back = 0.02 + 0.98 * pow(1.0 - cosv, 5.0);
	float thick = 1.0 / max(sqrt(1.0 - (1.0 - cosv * cosv) / 1.77), 0.4);      // (the way through it, slantwise)
	vec3 c = (l * pow(through, vec3(thick)) + fire * (0.75 + 1.6 * net) * pow(through, vec3(0.30))) * (1.0 - back);      // (the flames are close over it: a hand of water hardly tints them)
	c *= 1.0 - 0.66 * smoothstep(0.055, 0.0, near_);      // (the hull's own shade in the water round it)
	// the glass a hand below it: no two panes are of one melt, some have gone violet with the sun, and weed sits along the bronze
	vec2 pg = p - v.xz / max(v.y, 0.2) * glass;
	vec2 cell = vec2((pg.x + 3.6) / 0.9, (pg.y + half_.y - 0.10) / ((2.0 * half_.y - 0.10) / 8.0));
	vec2 id = floor(cell);
	vec2 e = min(fract(cell), 1.0 - fract(cell)) * vec2(0.9, 1.09);
	float edge = min(min(e.x, e.y), 1.0);
	c *= mix(vec3(0.94, 1.0, 0.96), vec3(1.0, 1.0, 1.0), h1(id + 3.0)) * (0.90 + 0.16 * h1(id * 1.7 + 11.0));
	c *= mix(vec3(1.0), vec3(1.02, 0.80, 1.10), step(0.84, h1(id + 29.0)));
	float weed = smoothstep(0.10, 0.0, edge + 0.055 * (lean(pg * 2.3, 0.0, px).x + 0.4)) * 0.62 + smoothstep(0.30, 0.0, half_.x - abs(pg.x) + 0.10 * lean(pg * 1.7, 0.0, px).y) * 0.5;
	c = mix(c, vec3(0.10, 0.15, 0.055) * (0.15 + dot(c, vec3(0.4))), clamp(weed, 0.0, 0.85));
	ALBEDO = vec3(0.012, 0.020, 0.020);
	EMISSION = c * strong;
	ROUGHNESS = 0.05;
	SPECULAR = 0.5;
	METALLIC = 0.0;
	vec3 n = normalize(vec3(g.x * 0.05, FRONT_FACING ? -1.0 : 1.0, g.y * 0.05));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(n, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
}
