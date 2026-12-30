shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
// THE WHITE RANGE BEYOND THE RIM, ten to fourteen kilometres off (bn_land.gd, `far`): snow, and rock where it is too steep for snow. Its light is reckoned here, as that of
// the rim is (bn_rim.gdshader says why): under the engine's fog it was the one black thing on the horizon

#include "bn_air.gdshaderinc"

uniform vec3 all_col = vec3(0.3);      // what falls on it from the whole sky, from the sun and from the planet
uniform vec3 day_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 day_col = vec3(0.0);
uniform vec3 night_dir = vec3(0.0, 1.0, 0.0);
uniform vec3 night_col = vec3(0.0);
uniform float veil = 1.0;      // what the lamps' own fog lets through (it is ninety metres deep and lies over the land before these mountains as well)
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	// (its corners stand a hundred metres apart: the ribs between them are done here)
	vec2 at = vec2(atan(wp.x, -wp.z) * 12000.0, wp.y);
	float rib = vn(vec2(at.x / 210.0 + 1.6 * vn(at / 700.0), at.y / 900.0));
	float fine = vn(vec2(at.x / 74.0 + 1.1 * vn(at / 310.0 + 9.0), at.y / 330.0));
	vec3 side = normalize(vec3(-wp.z, 0.0, wp.x));
	vec3 n = normalize(normalize(wn) + side * ((rib - 0.5) * 1.3 + (fine - 0.5) * 0.7));
	float bare = smoothstep(0.24, 0.40, 1.0 - n.y + 0.16 * (fine - 0.5));
	vec3 col = mix(vec3(0.80, 0.84, 0.90), vec3(0.155, 0.152, 0.148), 0.75 * bare);
	vec3 low = last_sun(wp, n);      // (the last light on it is rose, and not the red that belongs to the lanterns)
	low = mix(vec3(dot(low, vec3(0.333))), low, 0.5) * 0.6;
	vec3 light = all_col + low + day_col * max(dot(n, day_dir), 0.0) + night_col * max(dot(n, night_dir), 0.0);
	ALBEDO = veil * mix(col * light, air_colour(CAMERA_POSITION_WORLD, wp), air(CAMERA_POSITION_WORLD, wp));
}
