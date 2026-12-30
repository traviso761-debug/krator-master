shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A WHOLE PLATE, bowl or cup of the house's eight sets (cd_scullery.gd ware()). UV: where on it one is, in shares of its radius from its middle; on its underside the same with 4 added
// to x: there it is glazed plain, with a ring round it, and stands on bare clay.
#include "res://citadel/shaders/cd_plate.gdshaderinc"
uniform int ware = 0;
uniform float kind = 0.2;                   // which wreath
uniform float seed = 0.4;
uniform float wet = 0.0;

void fragment() {
	bool under = UV.x > 2.3;
	vec2 q = under ? UV - vec2(4.0, 0.0) : UV;
	float rho = length(q);
	float p = clamp(max(length(dFdx(q)), length(dFdy(q))), 1e-5, 2.0);
	float phi = atan(q.y, q.x);
	vec3 ground = WARE[ware];
	vec3 line = LINE[ware];
	float m;
	float clay = 0.0;
	if (under) {
		m = max(ink(rho - 0.80, 0.011, p), ink(rho - 0.985, 0.030, p));
		clay = 1.0 - smoothstep(0.012, 0.012 + p, abs(rho - 0.60) - 0.022);
	} else {
		m = max(painted(rho, phi, p, seed, kind, ware), ink(rho - 0.985, 0.030, p));
	}
	vec3 col = mix(ground, line, m);
	col = mix(col, vec3(0.40, 0.315, 0.225), clay);
	ALBEDO = col;
	METALLIC = ware == 7 ? m * 0.85 * (1.0 - clay) : 0.0;
	ROUGHNESS = mix(mix(0.15, 0.24, m), 0.80, clay) * mix(1.0, 0.5, wet);
	SPECULAR = 0.55;
}
