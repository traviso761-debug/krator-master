// The near ground's second pass (krator/near_ground.gd): how much of the sun and of the sky each place sees past the relief round it and
// past the loose stones, so a lump, a crack and a stone's foot are dark where they should be, at one read a pixel. It is drawn over again a
// tile at a time, all the way round every few seconds, for the sun moves.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/lib/klight.gdshaderinc"
#define NG_TUFTS
#include "res://shaders/lib/near_ground.gdshaderinc"

uniform ivec3 ng_window = ivec3(0, 0, 4);      // as in near_lie
uniform sampler2D ng_here : filter_linear, repeat_enable;      // the map this one shades
uniform vec3 sun_w = vec3(0.0, 1.0, 0.0);
uniform vec2 noise_off = vec2(0.0);      // the local frame's zero in the scene's
uniform sampler2D bs_map_id : filter_nearest, repeat_disable;      // whose grass it is, as in near_grass
uniform sampler2D bs_rules : filter_nearest, repeat_disable;
uniform sampler2D ng_soils : filter_nearest, repeat_disable;
uniform vec4 bs_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform int bs_pairs = 0;
uniform float ng_tufts = 1.0;            // 0: no grass is drawn

void fragment() {
	ivec2 px = ivec2(floor(FRAGCOORD.xy));
	ivec2 t = ng_window.xy + ((px / 128 - ng_window.xy) & ivec2(7));
	float tx = float(ng_window.z) / 128.0;
	float span = float(ng_window.z) * 8.0;
	vec2 s = vec2((t * ng_window.z) & ivec2(255)) + (vec2(px & ivec2(127)) + 0.5) * tx;
	vec3 n;
	float leave;
	vec4 w;
	float y = ng_land(s, n, leave, w);
	float h0 = textureLod(ng_here, s / span, 0.0).r;
	vec2 dir = normalize(sun_w.xz + vec2(1.0e-5, 0.0));
	float climb = max(sun_w.y, 0.02) / max(length(sun_w.xz), 1.0e-3) + dot(n.xz, dir) / max(n.y, 0.3);      // how fast a ray to the sun rises off this slope
	float over = 0.0;
	for (int i = 1; i <= 14; i++) {
		float x = tx * (0.85 * float(i) + 0.11 * float(i * i));
		float h = textureLod(ng_here, (s + dir * x) / span, 0.0).r;
		over = max(over, (h - h0 - climb * x) / (0.35 * tx * climb + 0.0015 + 0.045 * x));
	}
	float sun = 1.0 - clamp(over, 0.0, 1.0);
	// the sky, from how far the ground stands up round it, near and a little wider
	float shut = 0.0;
	for (int i = 0; i < 12; i++) {
		float a = 6.2831853 * (float(i) + (i < 6 ? 0.0 : 0.5)) / 6.0;
		float x = i < 6 ? 2.0 * tx : 5.5 * tx;
		float h = textureLod(ng_here, (s + x * vec2(cos(a), sin(a))) / span, 0.0).r;
		float e = max(h - h0, 0.0) / x;
		shut += e / sqrt(1.0 + e * e) * (i < 6 ? 0.55 : 0.45);
	}
	float sky = clamp(1.0 - 0.95 * shut / 6.0, 0.25, 1.0);
	// the stones: the boulders and the large on both maps, the middling on the fine one alone
	for (int l = 0; l < (tx < 0.05 ? 3 : 2); l++) {
		int o = l == 0 ? 3 : l - 1;
		int far = l == 0 ? 1 : 2;
		vec2 c = s / ng_cell(o);
		ivec2 i = ivec2(floor(c));
		for (int k = 0; k < (2 * far + 1) * (2 * far + 1); k++) {
			ivec2 j = i + ivec2(k % (2 * far + 1) - far, k / (2 * far + 1) - far);
			vec2 mid = (vec2(j) + 0.5) * ng_cell(o);
			vec4 q = ng_stone(j, o, textureLod(ng_wide, mid / NG_WIDE, 0.0).b);
			if (q.z <= 0.0) {
				continue;
			}
			vec2 e = s - (vec2(j) + q.xy) * ng_cell(o);
			float r = q.z;
			float high = r * 0.80;      // (what of it stands out of the soil)
			float along = -dot(e, dir);
			float side = abs(dot(e, vec2(-dir.y, dir.x)));
			float run = clamp(along * climb / high, 0.0, 1.0);      // its shadow narrows out to where the ray clears its top
			float edge = 0.5 * tx + 0.10 * r;
			float dark = (1.0 - smoothstep(r * (0.90 - 0.45 * run) - edge, r * (0.90 - 0.45 * run) + edge, side)) * step(-0.6 * r, along) * (1.0 - smoothstep(0.70, 1.0, run));
			sun *= 1.0 - 0.92 * dark * min(r / tx, 1.0);
			sky *= 1.0 - 0.38 * exp(-max(length(e) - 0.85 * r, 0.0) / (0.38 * r)) * min(r / tx, 1.0);      // (the crease itself is SSAO's: with 0.62 the two of them were soot)
		}
	}
	// the tussocks: each a ball of blades that lets some of the sun through. (Seven cells a way: a clump draws its own in by more than one)
	if (ng_tufts > 0.5) {
		vec2 at = vec2(t * ng_window.z) + (vec2(px & ivec2(127)) + 0.5) * tx;
		vec2 pair = textureLod(bs_map_id, (at - bs_box.xy) * bs_box.zw, 0.0).rg * 255.0;
		vec4 pr = texelFetch(bs_rules, ivec2(0, bs_pairs + int(pair.x + 0.5)), 0);
		int soil = int(texelFetch(bs_rules, ivec2(24, int((pair.y < 128.0 ? pr.x : pr.y) + 0.5)), 0).x + 0.5);
		vec4 kind = texelFetch(ng_soils, ivec2(soil, 2), 0);
		float rank = ng_rank(s);
		ivec2 c = ivec2(floor(s / NEAR_TUFT));
		float through = 1.0;
		for (int k = 0; k < 49; k++) {
			vec2 b;
			vec3 q = ng_tuft(c + ivec2(k % 7 - 3, k / 7 - 3), b);
			vec2 e = s - q.xy;
			if (dot(e, e) > 1.44) {
				continue;
			}
			vec3 g = ng_grass(texelFetch(ng_wide, ivec2(floor(q.xy * 8.0)) & ivec2(1023), 0).a);
			float H = ng_tall(b, g.x, rank, g.z > 0.5 ? NG_BUNCH : kind);
			if (H < 0.05) {
				continue;
			}
			// its middle 0.36 up; its shadow is that ball's, drawn out along the ground by the sun's slant
			float r = 0.50 * H;
			float slant = min(1.0 / max(climb, 0.05), 3.0);
			float along = (-dot(e, dir) - 0.36 * H * slant) / (r * sqrt(1.0 + slant * slant * 0.7));
			float side = dot(e, vec2(-dir.y, dir.x)) / r;
			through *= 1.0 - 0.55 * exp(-1.6 * (along * along + side * side)) * min(H / 0.25, 1.0);
			sky *= 1.0 - 0.42 * exp(-dot(e, e) / (0.20 * H * H)) * min(H / 0.25, 1.0);
		}
		// and the short growth between them: the thicker and the taller, the less comes down to the soil it stands on. (Lit as if it lay bare, that soil
		// outshone the blades. Half as much past the fine map, where a blade is drawn broader and in the whole field's colour)
		vec3 here = ng_grass(texelFetch(ng_wide, ivec2(floor(s * 8.0)) & ivec2(1023), 0).a);
		vec2 grown = ng_short(s, here.x, rank, here.z > 0.5 ? NG_BUNCH : kind);
		float gap = ng_gap(s);
		float high = ng_high(gap);
		grown.x /= high;
		float deep = grown.x * grown.y * (tx < 0.05 ? 1.0 : 0.5) * (0.6 + 0.8 * ng_vn(s, 4200, 19));
		sun *= max(through * exp(-3.5 * deep * min(1.0 / max(climb, 0.05), 3.0)), 0.25);
		sky *= 1.0 - min(3.0 * deep, 0.45);
		// (and it stands in tufts with old thatch in them: the side the sun is on is bright, the other and the gap behind it dark, and between the mats one
		// looks down on the soil. From ten steps off a blade is thinner than a pixel, and what one sees of a turf are these; with nothing between a blade and
		// a hummock it was green felt)
		float body = smoothstep(0.015, 0.07, grown.x) * grown.y * ng_meadow;
		float fall = 0.55 * grown.x * grown.y * (high - ng_high(ng_gap(s + dir * 0.10))) / 0.10;
		sun *= clamp(1.0 + fall / max(climb, 0.12), 0.30, 1.5);
		vec2 u = s + 0.10 * (vec2(ng_vn(s, 900, 201), ng_vn(s, 900, 203)) - 0.5);
		float mats = tx < 0.05 ? 0.55 * ng_vn(u, 1900, 71) + 0.45 * ng_vn(u, 4700, 73) : ng_vn(u, 1300, 71);
		float dark = smoothstep(0.42, 0.68, 0.45 * gap + 0.55 * mats) * body;
		sun *= 1.0 - 0.62 * dark;
		sky *= 1.0 - 0.38 * dark;
	}
	// (by night the light comes from the moons and the giant, any way: only the sky counts. The ranges' and the clouds' shade is here for the
	// blades and the stones, which would each ask for it a hundred times over)
	vec2 at = vec2(t * ng_window.z) + (vec2(px & ivec2(127)) + 0.5) * tx - noise_off;
	// and a: how a lump's side here faces the sun beside the land it lies on, halved. The grass on it stands every way: by its own blades alone a field
	// of hummocks was as flat as a lawn
	float e = max(tx, 0.10) * 1.6;
	vec2 lean = vec2(textureLod(ng_here, (s - vec2(e, 0.0)) / span, 0.0).g - textureLod(ng_here, (s + vec2(e, 0.0)) / span, 0.0).g,
		textureLod(ng_here, (s - vec2(0.0, e)) / span, 0.0).g - textureLod(ng_here, (s + vec2(0.0, e)) / span, 0.0).g) / (2.0 * e);
	float faced = clamp(dot(normalize(n / max(n.y, 0.3) + vec3(lean.x, 0.0, lean.y)), sun_w) / max(dot(n, sun_w), 0.14), 0.0, 2.0);
	float day = smoothstep(0.0, 0.05, sun_w.y);
	COLOR = vec4(mix(1.0, sun, day), sky, klight_sun(vec3(at.x, y + h0, at.y)), 0.5 * mix(1.0, faced, day * ng_meadow));
}
