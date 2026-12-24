// How the ground's own shader takes part in THE NEAR GROUND (krator/near_ground.gd, lib/near_ground). es_ground.gdshader calls the two
// functions here wherever the biomes' soils are on. Drawn as a chunk of the land they change nothing but a step down where the near
// ground lies over it; built with NEAR_GROUND, the same shader draws the rings that follow the walker, so the two cannot differ.
#ifdef NEAR_GROUND
#include "res://shaders/lib/near_ground.gdshaderinc"
uniform vec3 ng_eye = vec3(0.0);      // the eye the rings were laid round (local)
const float NG_HALF = 64.0;           // half a ring, in its own cells
const float NG_SHARP = 0.62;          // a finer mip than the pixel asks for: at one's feet a picture may be crisp

// p: a ring's own grid; m: its place and its cell. Out: the land there as a chunk has it (w its place, n its normal, c wet, a rain and warmth,
// t terrace); returned, the vertex with the relief on it
vec3 ng_vertex(vec3 p, mat4 m, inout vec3 w, inout vec4 c, inout vec3 n, inout vec4 a, inout vec4 t) {
	vec2 o = m[3].xz;
	float cell = m[0][0];
	vec2 g = p.xz;
	// (a ring's outer cells slide onto the posts of the next, twice as wide, so the two meet without a crack)
	vec2 e = abs(o + g * cell - ng_eye.xz) / cell;
	g -= fract(g * 0.5) * 2.0 * clamp((max(e.x, e.y) / NG_HALF - 0.8125) / 0.156, 0.0, 1.0);
	vec2 at = o + g * cell;
	float leave;
	vec4 k;
	float y = ng_land(at + ng_shift, n, leave, k);
	vec4 air = ng_air(at + ng_shift, k);
	w = vec3(at.x, y, at.y);
	c = vec4(air.x, 0.0, 0.0, 1.0);
	a = vec4(air.y, air.z, 0.0, 0.0);
	t = vec4(air.w, 0.0, 0.0, 0.0);
	float d = distance(w, ng_eye);
	// (its last few metres lie a finger over the chunk they end on)
	return vec3(g.x, y + ng_relief(at + ng_shift, at, d) + 0.02 * step(1.0, cell) * smoothstep(48.0, 56.0, max(e.x, e.y) * cell) - m[3].y, g.y);
}

// the relief's own lean (x, z), and how much of the sun (z) and of the sky (w) it and the stones let in
vec4 ng_light(vec3 w, vec3 eye) {
	float d = distance(w, eye);
	float k = ng_stands(d);
	if (k <= 0.0) {
		return vec4(0.0, 0.0, 1.0, 1.0);
	}
	vec2 s = w.xz + ng_shift;
	float f = ng_is_fine(d);
	vec4 o = vec4(0.0);
	if (f < 1.0) {
		const float WIDE = 0.125;      // a texel
		vec2 q = s / NG_WIDE;
		float x = textureLod(ng_wide, q - vec2(WIDE / NG_WIDE, 0.0), 0.0).g - textureLod(ng_wide, q + vec2(WIDE / NG_WIDE, 0.0), 0.0).g;
		float z = textureLod(ng_wide, q - vec2(0.0, WIDE / NG_WIDE), 0.0).g - textureLod(ng_wide, q + vec2(0.0, WIDE / NG_WIDE), 0.0).g;
		o = vec4(vec2(x, z) / (2.0 * WIDE), textureLod(ng_wide_shade, q, 0.0).rg) * (1.0 - f);
	}
	if (f > 0.0) {
		const float FINE = 0.03125;
		vec2 q = s / NG_FINE;
		float x = textureLod(ng_fine, q - vec2(FINE / NG_FINE, 0.0), 0.0).g - textureLod(ng_fine, q + vec2(FINE / NG_FINE, 0.0), 0.0).g;
		float z = textureLod(ng_fine, q - vec2(0.0, FINE / NG_FINE), 0.0).g - textureLod(ng_fine, q + vec2(0.0, FINE / NG_FINE), 0.0).g;
		o += vec4(vec2(x, z) / (2.0 * FINE), textureLod(ng_fine_shade, q, 0.0).rg) * f;
	}
	return mix(vec4(0.0, 0.0, 1.0, 1.0), o, k);
}
#else
uniform vec4 ng_sink = vec4(0.0);      // the middle (local x, z) and half the width of what the near ground covers, and how far the land steps down under it
const float NG_SHARP = 1.0;

vec3 ng_vertex(vec3 p, mat4 m, inout vec3 w, inout vec4 c, inout vec3 n, inout vec4 a, inout vec4 t) {
	p.y -= ng_sink.w * step(max(abs(w.x - ng_sink.x), abs(w.z - ng_sink.y)), ng_sink.z);
	return p;
}

vec4 ng_light(vec3 w, vec3 eye) { return vec4(0.0, 0.0, 1.0, 1.0); }
#endif
