shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
// THE RIM OF THE HOLLOW, three kilometres off (tools/make_rim.py made its shape and two pictures of it, ten metres to a dot): what is finer than ten metres is
// done here: the joints that run down the hard beds, the thin beds that run along them, the runnels in the broken stone.
// Its light is reckoned here as well (bn_land.gd, `far_light`): the engine's fogs are made for ninety metres of courtyard, and laid over four kilometres they took
// three quarters of it away and put the red of the yard's lanterns in its place: by day these mountains were brick, and by night a flat sheet of slate

#include "bn_air.gdshaderinc"

uniform sampler2D rim_a : filter_linear_mipmap_anisotropic, repeat_enable;      // the normal's x and z, how open it lies, how much is bare face
uniform sampler2D rim_b : filter_linear_mipmap_anisotropic, repeat_enable;      // broken stone, snow, the bed's tone, where water runs
uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scree_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D near_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_a : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 grass_t = vec3(0.86, 0.80, 0.70);
uniform vec3 scree_t = vec3(1.02, 0.95, 0.88);
uniform vec3 dark_c = vec3(0.104, 0.101, 0.100);      // the hard beds, and the soft ones between
uniform vec3 pale_c = vec3(0.315, 0.302, 0.284);
uniform float round_m = 21677.0;      // once round, in metres
uniform vec3 all_col = vec3(0.3);      // what falls on it from the whole sky, from the sun and from the planet
uniform vec3 day_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 day_col = vec3(0.0);
uniform vec3 night_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 night_col = vec3(0.0);
uniform float veil = 1.0;      // what the lamps' own fog lets through (it is ninety metres deep and lies over the land before these mountains as well)
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec4 a = texture(rim_a, UV);
	vec4 b = texture(rim_b, UV);
	vec3 n = vec3(a.x * 2.0 - 1.0, 0.0, a.y * 2.0 - 1.0);
	n.y = sqrt(max(1.0 - dot(n, n), 0.0));
	n = normalize(n);
	float steep = 1.0 - n.y;
	float u = UV.x * round_m;
	vec3 side = normalize(vec3(-wp.z, 0.0, wp.x));      // (along the wall)
	float px = fwidth(u);

	// rock: dark hard beds, paler ones; each of the pipes the joints cut out of it has its own tone, and rounds itself from groove to groove
	float lv = wp.y + 0.016 * wp.x - 0.011 * wp.z + 14.0 * (vn(vec2(u / 420.0, 1.5)) - 0.5);
	float q = u / 23.0 + 1.7 * vn(vec2(u / 97.0, wp.y / 420.0)) + 0.22 * vn(vec2(u / 9.0, wp.y / 60.0));
	float f = fract(q) - 0.5;
	float show = smoothstep(0.55, 0.14, px / 23.0) * a.w;
	float groove = smoothstep(0.34, 0.50, abs(f));
	float thin = mix(0.5, vn(vec2(lv / 5.2, u / 260.0)), smoothstep(0.7, 0.2, fwidth(lv) / 5.2));
	float bed = vn(vec2(lv / 31.0, u / 900.0)) * 0.6 + thin * 0.4;
	float tone = clamp(b.z + 0.55 * (bed - 0.5) + 0.22 * (h21(vec2(floor(q), floor(lv / 140.0))) - 0.5) * show, 0.0, 1.0);
	vec2 at = vec2(u, wp.y);
	float grain = dot(texture(near_a, at / 64.0).rgb, vec3(0.333)) * 0.6 + dot(texture(near_a, at / 19.0 + 0.3).rgb, vec3(0.333)) * 0.4;
	vec3 rock = mix(pale_c, dark_c, smoothstep(0.28, 0.78, tone)) * mix(0.55, 1.75, grain * 1.35);
	rock *= 1.0 - 0.55 * groove * show;
	rock *= mix(vec3(1.0), vec3(0.72, 0.70, 0.72), 0.6 * b.w * a.w);      // (where water comes down it, it is black)
	vec3 bump = side * f * 1.5 * show * (1.0 - groove);
	bump.y += (thin - 0.5) * 0.5 * a.w;

	// broken stone, with the runnels the wet years left in it
	float run = vn(vec2(u / 13.0, wp.y / 170.0)) * 0.6 + vn(vec2(u / 37.0, wp.y / 260.0)) * 0.4;
	vec3 stone = mix(texture(scree_a, wp.xz / 71.0).rgb, texture(scree_a, wp.xz / 23.0).rgb, 0.45) * scree_t * mix(0.72, 1.22, run);
	bump += side * (run - 0.5) * 0.5 * b.x;
	// (grey rock: under this sun, and with this house's grade over it, a warm one is a red one, and the only thing out here that may be red is hung on a string)
	stone = mix(vec3(dot(stone, vec3(0.30, 0.55, 0.15))), stone, 0.40);
	rock = mix(vec3(dot(rock, vec3(0.30, 0.55, 0.15))), rock, 0.60);

	// and what grows on the floor and on the aprons, as the land near by has it
	float big = vn(wp.xz / 310.0 + 3.0) * 0.6 + vn(wp.xz / 97.0) * 0.4;
	vec3 grass = texture(grass_a, wp.xz / 88.0 * 1.7).rgb * grass_t * mix(0.86, 1.14, big);

	float wr = smoothstep(0.20, 0.34, steep + 0.12 * (a.w - 0.5)) * (1.0 - 0.85 * b.x);
	float wg = smoothstep(0.070, 0.035, steep + 0.030 * (big - 0.5)) * (1.0 - 0.75 * b.x) * smoothstep(260.0, 60.0, wp.y);
	vec3 col = mix(stone, grass, wg);
	col = mix(col, rock, wr);
	n = normalize(n + bump * mix(0.6, 1.0, wr));

	// old snow: on the benches, in the gullies, along the beds that stand out
	float ledge = smoothstep(0.52, 0.72, thin) * smoothstep(0.55, 0.25, steep);
	float sn = smoothstep(0.34, 0.50, b.y + 0.24 * (vn(vec2(u / 31.0, wp.y / 17.0)) - 0.5) + 0.16 * ledge) * smoothstep(0.52, 0.34, steep);
	col = mix(col, texture(snow_a, wp.xz / 67.0).rgb * vec3(0.90, 0.93, 1.0), sn);
	n = normalize(mix(n, vec3(n.x, 1.2 * n.y, n.z), 0.4 * sn));

	float open = mix(0.42, 1.0, a.z);
	vec3 light = all_col * open + day_col * max(dot(n, day_dir), 0.0) + night_col * max(dot(n, night_dir), 0.0);
	col *= mix(0.75, 1.0, a.z) * light + open * last_sun(wp, n);
	ALBEDO = veil * mix(col, air_colour(CAMERA_POSITION_WORLD, wp), air(CAMERA_POSITION_WORLD, wp));
}
