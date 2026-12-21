// Street lamps' glow from one map of the town (asset-pack study M3; the idea from the World Menagerie's town lamps,
// rewritten for Godot): krator/lamp_glow.gd paints every street lamp as a soft disc into a map in the town's own frame
// (R: the glow, G: the glow times the lamp head's height there), and each surface reads it at night for one texture
// lookup. It ignores walls and casts no shadow, so it fades out above the lamps' heads and far below them, and real
// OmniLights stay with the lamps nearest the player. Off while lamp_on is 0 (by day, or where no town has a map), so a
// world without lamps draws as before.
#ifndef K_LAMPGLOW
#define K_LAMPGLOW

global uniform sampler2D lamp_map : filter_linear, repeat_disable;
global uniform vec4 lamp_grid;   // x0, z0 (the map's corner in the town frame), the cell (m), N (cells a side)
global uniform vec4 lamp_xf;     // the town frame in the scene: its origin (x, y, z) and its turn about y (radians)
global uniform float lamp_on;    // the glow's strength now: 0 by day, rising with the night
global uniform vec4 lamp_col;    // the flame's colour (linear) and, in a, how far above the lamp heads the glow fades (m)

// wp: the world position; n: the world normal (lit from above: a road takes it all, a wall about a third); alb: the
// surface's linear albedo. Returns the light to add to EMISSION.
vec3 lamp_glow(vec3 wp, vec3 n, vec3 alb) {
	if (lamp_on <= 0.001 || lamp_grid.w < 1.0) {
		return vec3(0.0);
	}
	vec3 d = wp - lamp_xf.xyz;
	float c = cos(lamp_xf.w);
	float s = sin(lamp_xf.w);
	// the scene's point in the town frame (the inverse of a turn by lamp_xf.w about y)
	vec2 p = vec2(c * d.x - s * d.z, s * d.x + c * d.z);
	vec2 q = (p - lamp_grid.xy) / (lamp_grid.z * lamp_grid.w);
	if (q.x <= 0.0 || q.y <= 0.0 || q.x >= 1.0 || q.y >= 1.0) {
		return vec3(0.0);
	}
	vec2 t = textureLod(lamp_map, q, 0.0).rg;
	if (t.r < 1e-4) {
		return vec3(0.0);
	}
	float dh = d.y - t.g / t.r;    // above (+) or below (-) the lamp heads that light this spot
	float fade = (1.0 - smoothstep(0.0, max(lamp_col.a, 0.5), dh)) * (1.0 - smoothstep(6.0, 14.0, -dh));
	float face = clamp(0.32 + 0.68 * n.y, 0.12, 1.0);
	return alb * lamp_col.rgb * (min(t.r, 2.0) * fade * face * lamp_on);
}

#endif
