shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// WHAT COMES DOWN THROUGH A CEILING OF WATER (cd_lake_porch.gd): laid a finger's breadth before the walls and the floor under it. From every point one looks back up: to the sun, through the water and
// out at the front, over the water's edge; and to where the vault over the water is brightest. Where such a look goes through the water there is a net of light, and where a hull or a rib is in its way
// there is none. So the net and the shadows that the lamps throw (they stand in the same places) are of one piece.
uniform vec3 mid = vec3(0.0, -24.1, -32.0);      // the water's middle, in the zone's metres
uniform vec2 half_ = vec2(3.55, 4.3);
uniform vec2 gate = vec2(2.2, 2.0);      // the front's opening over the water's edge: half its width, its height
uniform float sill = 1.15;               // how thick the wall is that the opening is in
uniform vec3 to_sun = vec3(0.0, 0.45, -0.89);
uniform vec3 from = vec3(0.35, 2.7, -1.3);       // the vault's brightest place, from the water's middle
uniform vec4 boat[38];                   // x, z from the middle; which way; how long (under nought: a round one)
uniform float ribs = 1.088;              // one to the next
uniform float first = 0.1;
uniform float energy = 1.5;              // the sun's
uniform float dim = 0.30;                // the vault's
uniform float scale = 1.0;
uniform float bent = 0.50;
uniform float soft = 0.05;
global uniform vec3 cd_sun;
varying vec3 at;
#include "res://citadel/shaders/cd_web.gdshaderinc"
void vertex() { at = VERTEX - mid; }
float free_(vec2 p, float wide) {
	float f = 1.0;
	for (int j = 0; j < 38; j++) {
		vec2 d = p - boat[j].xy;
		if (dot(d, d) > 0.5) continue;
		float c = cos(boat[j].z), s = sin(boat[j].z);
		vec2 q = vec2(c * d.x - s * d.y, s * d.x + c * d.y);
		float e = length(q / (boat[j].w < 0.0 ? vec2(-0.46 * boat[j].w) : vec2(0.14, 0.49) * max(boat[j].w, 0.05)));
		f *= smoothstep(1.0 - wide, 1.0 + wide, e);
	}
	float r = abs(fract((p.y + half_.y - first) / ribs + 0.5) - 0.5) * ribs;
	return f * smoothstep(0.022, 0.034 + wide * 0.05, r);
}
void fragment() {
	float t = TIME * 0.5;
	vec3 c = vec3(0.0);
	// the sun
	if (to_sun.z < -0.05 && to_sun.y > 0.03 && cd_sun.g > 0.001) {
		vec3 q = at - to_sun * (at.y / to_sun.y);
		vec3 g = q - to_sun * ((q.z + half_.y) / to_sun.z);
		vec3 f = q - to_sun * ((q.z + half_.y + sill) / to_sun.z);
		vec2 e = half_ - abs(q.xz);
		float w = gate.x * sqrt(max(1.0 - pow(clamp(f.y / gate.y, 0.0, 1.0), 2.4), 0.0));
		float in_ = smoothstep(0.0, 0.05, e.x) * smoothstep(0.0, 0.05, e.y) * smoothstep(0.0, 0.06, min(w, gate.x) - max(abs(f.x), abs(g.x) - 0.05)) * (1.0 - smoothstep(gate.y - 0.05, gate.y, f.y)) * smoothstep(0.08, 0.14, g.y);
		vec2 p = q.xz * scale * 15.0;
		if (in_ > 0.001) c += cd_sun * energy * in_ * free_(q.xz, 0.10) * web(p, t, length(fwidth(p)));
	}
	// the vault
	vec3 d = from - at;
	vec3 q = at - d * (at.y / d.y);
	vec2 e = half_ - abs(q.xz);
	vec2 p = q.xz * scale * 9.5 + 7.0;
	c += cd_sun * vec3(0.78, 1.0, 0.92) * dim * smoothstep(0.0, 0.3, e.x) * smoothstep(0.0, 0.3, e.y) * free_(q.xz, 0.35) * web(p, t * 0.8 + 40.0, length(fwidth(p)) + 0.10) * (1.0 / (1.0 + dot(at, at) * 0.03));
	ALBEDO = c;
}
