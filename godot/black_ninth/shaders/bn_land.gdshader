shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// THE LAND ROUND THE HOUSE: the hill near by and the walls of the hollow kilometres off, one shader laid on by the world's own axes. Dry grass, broken
// stone and rock by the slope and by what the builder wrote into the corners (COLOR: r gravel, g snow, b how much grows there, a how open it lies), each
// at two scales; the small one is gone at a distance. When the sun stands behind the rim, as seen from the house, the engine's sun is put out
// (black_ninth.gd) and what it still reaches, high on the other side, is worked out here: whatever is above the line that the rim's shadow draws.

#include "bn_air.gdshaderinc"

uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D near_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the same rock at arm's length: grain and cracks, no beds
uniform sampler2D near_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_a : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 grass_t = vec3(0.86, 0.80, 0.70);
uniform vec3 scree_t = vec3(0.72, 0.66, 0.62);
uniform vec3 rock_t = vec3(0.95, 0.88, 0.82);
uniform vec3 near_t = vec3(0.56, 0.56, 0.58);
uniform float tile = 4.2;
uniform float wide = 88.0;
// what is written on it: r how near the road, g how near a path, b ashes (bn_land.gd, `marks`); two pictures, x0 z0 and one over their sizes
uniform sampler2D marks_a : filter_linear_mipmap, repeat_disable;
uniform sampler2D marks_b : filter_linear_mipmap, repeat_disable;
uniform vec4 at_a = vec4(0.0);
uniform vec4 at_b = vec4(0.0);
uniform vec4 pan = vec4(286.0, 246.0, 66.0, 40.0);      // where the last of the water stands (bn_land.gd, PAN)
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

// rock on what stands up: two sheets, one along x and one along z
void rock(sampler2D sa, sampler2D sn, vec3 p, vec3 n, float t, float k, inout vec3 col, inout vec3 bump) {
	float a = abs(n.x);
	float b = abs(n.z);
	float wx = a * a / max(a * a + b * b, 1e-4);
	vec3 c = vec3(0.0);
	vec3 m = vec3(0.0);
	if (wx > 0.04) {
		vec2 uv = vec2(p.z, -p.y) / t;
		vec3 q = texture(sn, uv).xyz * 2.0 - 1.0;
		c += texture(sa, uv).rgb * wx;
		m += vec3(0.0, q.y, q.x) * wx;
	}
	if (wx < 0.96) {
		vec2 uv = vec2(p.x, -p.y) / t + 0.37;
		vec3 q = texture(sn, uv).xyz * 2.0 - 1.0;
		c += texture(sa, uv).rgb * (1.0 - wx);
		m += vec3(q.x, q.y, 0.0) * (1.0 - wx);
	}
	col = c;
	bump = m * k;
}

void fragment() {
	float d = length(VERTEX);
	float close = 1.0 - smoothstep(110.0, 420.0, d);
	vec3 n = normalize(wn);
	float big = vn(wp.xz / 41.0) * 0.55 + vn(wp.xz / 13.0 + 7.0) * 0.45;
	float far_big = vn(wp.xz / 310.0 + 3.0) * 0.6 + vn(wp.xz / 97.0) * 0.4;
	big = mix(far_big, big, close * 0.8 + 0.2);
	float steep = 1.0 - n.y;
	float wr = smoothstep(0.17, 0.36, steep + (big - 0.5) * 0.20);
	// the dry river (the same line as in bn_land.gd, `river`: the corners of the far floor are too far apart to say where it is)
	float low = 1.0 - smoothstep(-33.4, -31.6, wp.y);
	float rv = low > 0.0 ? abs(wp.x - (142.0 + 34.0 * sin(wp.z / 96.0) + 13.0 * sin(wp.z / 39.0 + 1.0) + 0.10 * wp.z)) : 1000.0;
	float ws = (1.0 - wr) * clamp(max(max(COLOR.r, low * (1.0 - smoothstep(7.0, 12.0, rv))), smoothstep(0.05, 0.19, steep + (big - 0.5) * 0.16)) + (1.0 - COLOR.b) * 0.8, 0.0, 1.0);
	float wg = max(0.0, 1.0 - wr - ws);

	vec3 col = vec3(0.0);
	vec3 bump = vec3(0.0);
	// what lies: the wide sheet always, the small one near by
	vec2 uw = wp.xz / wide;
	vec2 us = wp.xz / tile;
	if (wg > 0.01) {
		vec2 uwr = vec2(uw.x * 0.7986 - uw.y * 0.6018, uw.x * 0.6018 + uw.y * 0.7986);
		vec3 c = mix(texture(grass_a, uw * 1.7).rgb, texture(grass_a, uwr * 2.61 + vec2(0.37, 0.71)).rgb, smoothstep(0.25, 0.75, far_big));
		if (close > 0.0) {
			vec2 usr = vec2(us.x * 0.7986 - us.y * 0.6018, us.x * 0.6018 + us.y * 0.7986);
			vec3 q = texture(grass_n, us).xyz * 2.0 - 1.0;
			vec3 f = mix(texture(grass_a, us).rgb, texture(grass_a, usr * 1.53 + vec2(0.19, 0.63)).rgb, smoothstep(0.30, 0.70, big));
			c = mix(c, f * mix(0.72, 1.28, big), close);
			bump += vec3(q.x, 0.0, -q.y) * 1.0 * close * wg;
			// (the tufts, from where they are no longer drawn: darker on the side of them that is their shade)
			float cl = smoothstep(0.46, 0.70, vn(wp.xz / 2.3 + 11.0)) * smoothstep(0.38, 0.62, vn(wp.xz / 14.0 + 7.0)) * smoothstep(58.0, 84.0, d) * close;
			c *= 1.0 - 0.20 * cl;
		}
		col += c * grass_t * wg;
	}
	if (ws > 0.01) {
		vec3 c = texture(scree_a, uw * 2.3).rgb;
		if (close > 0.0) {
			vec3 q = texture(scree_n, us * 0.8).xyz * 2.0 - 1.0;
			c = mix(c, texture(scree_a, us * 0.8).rgb * mix(0.78, 1.18, big), close);
			bump += vec3(q.x, 0.0, -q.y) * 1.1 * close * ws;
		}
		col += c * scree_t * ws;
	}
	if (wr > 0.01) {
		vec3 c;
		vec3 b;
		// (its beds are never level for long: laid straight, a hillside of them was a sheet of corrugated iron)
		float fold = 26.0 * (vn(wp.xz / 173.0 + 5.0) - 0.5) + 9.0 * (vn(wp.xz / 47.0 + 1.0) - 0.5) + 3.0 * (vn(wp.xz / 14.0) - 0.5);
		// (nor do they go on in step: a wall three kilometres long shows one sheet twenty times side by side, and was a cloth with a wave printed on it)
		vec2 shift = vec2(vn(wp.xz / 270.0 + 11.0), vn(wp.zx / 330.0 + 4.0)) - 0.5;
		rock(rock_a, rock_n, wp + vec3(105.0 * shift.x, fold + 0.10 * wp.x + 46.0 * shift.y, 105.0 * shift.y), n, wide * 1.9, 0.40, c, b);
		c = mix(vec3(dot(c, vec3(0.333))), c, 0.6) * 0.75 + 0.022;
		if (close < 1.0) {
			vec3 c2;
			vec3 b2;
			rock(near_a, near_n, wp + vec3(0.0, 0.5 * fold, 0.0), n, 71.0, 0.55, c2, b2);
			float other = (1.0 - close) * mix(0.35, 0.95, smoothstep(0.35, 0.68, vn(wp.xz / 215.0 + 9.0) * 0.65 + vn(vec2(wp.y / 60.0, dot(wp.xz, vec2(0.0021)))) * 0.35));
			c = mix(c, vec3(dot(c2, vec3(0.333))) * vec3(0.62, 0.59, 0.57) * mix(0.70, 1.25, far_big), other);
			b = mix(b, b2, other);
		}
		vec3 c1 = c;
		vec3 b1 = b;
		if (close > 0.0) {
			rock(near_a, near_n, wp + vec3(0.0, 0.16 * fold, 0.0), n, tile * 1.1, 1.0, c1, b1);
			c1 = mix(vec3(dot(c1, vec3(0.333))), c1, 0.55) * near_t * mix(0.55, 1.45, clamp(dot(c, vec3(2.4)), 0.0, 1.0)) * mix(0.72, 1.28, big);
			c1 = mix(c, c1, close);
			b1 = b * 0.5 + b1 * close;
		}
		col += c1 * rock_t * wr;
		bump += b1 * wr;
	}
	// what feet have made of it: the road, four metres of it, bare and pale, with a dark line of dung and drip where the beasts go one behind the other; the goats' ways
	vec2 ma = (wp.xz - at_a.xy) * at_a.zw;
	vec2 mb = (wp.xz - at_b.xy) * at_b.zw;
	vec3 mark = vec3(0.0);
	if (all(greaterThan(ma, vec2(0.0))) && all(lessThan(ma, vec2(1.0)))) {
		mark = texture(marks_a, ma).rgb;
	} else if (all(greaterThan(mb, vec2(0.0))) && all(lessThan(mb, vec2(1.0)))) {
		mark = texture(marks_b, mb).rgb;
	}
	float trod = 0.0;
	if (mark.r + mark.g + mark.b > 0.01) {
		float worn = 0.5 * big + 0.5 * vn(wp.xz / 2.3);
		float road = smoothstep(0.58, 0.74, mark.r + 0.10 * (worn - 0.5));
		float path = smoothstep(0.80, 0.94, mark.g + 0.10 * (worn - 0.5));
		trod = max(road, 0.8 * path);
		vec3 bare = mix(vec3(0.33, 0.295, 0.25), vec3(0.42, 0.385, 0.335), worn) * (0.72 + 0.7 * dot(texture(scree_a, wp.xz / 3.1).rgb, vec3(0.333)));
		float rut = smoothstep(0.10, 0.0, abs(mark.r - 0.88)) * road;
		bare *= 1.0 - 0.30 * rut * (0.6 + 0.8 * worn);
		col = mix(col, bare, trod);
		// the verge: what a road throws to its sides
		col *= 1.0 - 0.22 * smoothstep(0.36, 0.54, mark.r) * (1.0 - road);
		bump *= 1.0 - 0.55 * trod;
		// ashes: grey, with the black of what did not burn and the white of what was bone or bowl
		float ash = smoothstep(0.10, 0.65, mark.b + 0.30 * (worn - 0.5));
		vec3 g = mix(vec3(0.21, 0.205, 0.20), vec3(0.50, 0.49, 0.475), smoothstep(0.35, 0.75, vn(wp.xz / 1.1 + 4.0)));
		vec2 sp = floor(wp.xz / 0.11);
		float bit = h21(sp);
		g = mix(g, vec3(0.045), step(0.80, bit) * close);
		g = mix(g, vec3(0.78, 0.74, 0.66), step(0.965, bit) * close);
		col = mix(col, g, ash);
		bump *= 1.0 - 0.5 * ash;
		trod = max(trod, ash);
	}
	// old snow in what is shaded, and high up
	// (on what is steep it only lies where a bed of the rock stands out: without that it ran down the walls like icing)
	float lv = wp.y + 17.0 * vn(wp.xz / 190.0) + 0.04 * (wp.x - wp.z);
	float fine = smoothstep(7.0, 2.5, fwidth(wp.y));
	float bed = mix(vn(vec2(lv / 19.0, (wp.x + wp.z) / 260.0)), vn(vec2(lv / 6.5, (wp.x + wp.z) / 120.0)), 0.5 * fine);
	float hold = mix(1.0, smoothstep(0.50, 0.66, bed), smoothstep(0.14, 0.30, steep)) * smoothstep(0.70, 0.46, steep + (h21(floor(wp.xz * 0.7)) - 0.5) * 0.04);
	// (and never to a line: along the foot of a terrace it lay as a strip five metres wide with two straight sides, a path somebody had cast in concrete)
	float torn = close * (0.62 * (vn(wp.xz / 4.3 + 2.0) - 0.5) + 0.26 * (vn(wp.xz / 1.6 + 21.0) - 0.5));
	// (nothing has run in the river for nine hundred years but what the wind sweeps off the plain: that comes to rest in it)
	float lee = 0.60 * low * (1.0 - smoothstep(0.8, 5.0, rv + 8.0 * (vn(wp.xz / 27.0 + 3.0) - 0.42) + 2.6 * (vn(wp.xz / 6.0 + 8.0) - 0.5)));
	float sn = smoothstep(0.42, 0.62, max(min(COLOR.g, 0.62), lee) + (big - 0.5) * 0.7 + torn) * hold * (1.0 - trod);
	if (sn > 0.0) {
		col = mix(col, texture(snow_a, mix(uw * 1.3, us * 0.5, close)).rgb * vec3(0.90, 0.93, 1.0), sn);
		bump *= 1.0 - 0.75 * sn;
	}
	// the pan: ice as black as what stands over it, and on it, in streaks the way the wind goes, what the wind has left; round it a rim of frost
	float ice = 0.0;
	float bare_ice = 0.0;
	if (low > 0.0) {
		float pr = length((wp.xz - pan.xy) / pan.zw) + 0.42 * (vn(wp.xz / 34.0 + 5.0) - 0.5) + 0.10 * (vn(wp.xz / 7.0) - 0.5);
		if (pr < 1.12) {
			ice = low * (1.0 - smoothstep(0.95, 0.98, pr));
			vec2 lw = vec2(dot(wp.xz, vec2(0.83, 0.56)), dot(wp.xz, vec2(-0.56, 0.83)));
			float lies = 0.80 * smoothstep(0.52, 0.72, 0.50 * vn(vec2(lw.x / 41.0, lw.y / 6.5)) + 0.30 * vn(vec2(lw.x / 13.0, lw.y / 1.9) + 9.0) + 0.20 * vn(vec2(lw.x / 4.0, lw.y / 0.8) + 2.0));
			bare_ice = ice * (1.0 - lies);
			vec3 white = texture(snow_a, uw * 1.3).rgb * vec3(0.84, 0.88, 0.96);
			col = mix(col, mix(vec3(0.060, 0.076, 0.086), white, lies), ice);
			col = mix(col, white * 0.80, low * smoothstep(1.10, 0.99, pr) * (1.0 - ice) * smoothstep(0.35, 0.60, vn(wp.xz / 5.0 + 1.0)));
			bump *= 1.0 - ice;
			n = normalize(mix(n, vec3(0.0, 1.0, 0.0), ice));
			sn = max(sn * (1.0 - ice), ice * lies);
		}
	}
	n = normalize(n + bump);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = col * mix(0.62, 1.0, COLOR.a);
	AO = COLOR.a;
	ROUGHNESS = mix(mix(0.94, 0.70, sn), 0.17, bare_ice);
	SPECULAR = mix(0.16, 0.5, bare_ice);
	// the last of the sun, above the shadow of the rim; and the air between (by hand: a shader that writes FOG is left out of the glow round the lamps as well)
	float k = air(CAMERA_POSITION_WORLD, wp);
	EMISSION = mix(ALBEDO * last_sun(wp, n), air_colour(CAMERA_POSITION_WORLD, wp), k);
	ALBEDO *= 1.0 - k;
	SPECULAR *= 1.0 - k;
}
