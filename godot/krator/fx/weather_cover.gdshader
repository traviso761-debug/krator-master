shader_type spatial;
render_mode blend_mix, depth_draw_never, depth_test_disabled, cull_front, shadows_disabled;
// What the weather leaves on the ground inside a box: wet ground with puddles and rain rings, powder (snow, sand, ash)
// or frost. A box drawn from inside (cull_front) reads the depth buffer back to the surface behind each pixel and lays
// the cover on it, so it needs no change to any material and works on every opaque mesh in the box: terrain chunks,
// kit buildings, rocks. Transparent surfaces (water, glass) do not write depth and are skipped.
//
// From QZVFX Weather 1.1.0 (weather_smooth/core/weather_cover.gdshader), CC0 (godot/krator/fx/LICENSES.md). Krator's
// changes: tabs, Forward+ only (the Compatibility depth branch dropped), its textures made by KWeatherCover
// (weather_cover.gd) instead of the pack's, `col_yellow` renamed `col_lit`.

#include "res://krator/fx/weather_shelter.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
// four independent tiling noises in r, g, b, a (KWeatherCover.noise_tex)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
// rain cells: r = distance to the cell's drop, g = the cell's random, ba = the way to the drop (KWeatherCover.cells_tex)
uniform sampler2D cells_tex : filter_linear_mipmap, repeat_enable;
// frost: r = the crystals, g = when each grows (KWeatherCover.frost_tex)
uniform sampler2D frost_tex : filter_linear_mipmap, repeat_enable;
// 0 water, 1 powder (snow, sand, ash), 2 frost
uniform int mode : hint_range(0, 2) = 0;
// the box (the mesh's size) and how far it reaches below and above its node, metres
uniform vec3 box = vec3(30.0, 8.0, 30.0);
uniform vec2 reach = vec2(2.0, 8.0);
// how much is covered when fully built up
uniform float coverage : hint_range(0.0, 1.0) = 0.8;
// only surfaces at least this level are covered (1 = flat floors only, -1 = everything)
uniform float min_up : hint_range(-1.0, 1.0) = 0.55;
uniform float puddles : hint_range(0.0, 1.0) = 0.5;
// how many rings falling drops make
uniform float ripples : hint_range(0.0, 1.0) = 1.0;
// loose powder blown along the ground
uniform float streaks : hint_range(0.0, 1.0) = 0.0;
uniform float sparkle : hint_range(0.0, 4.0) = 0.0;
// patch size (higher = smaller)
uniform float patch_scale = 0.11;
uniform vec3 col_core : source_color = vec3(0.9, 0.95, 1.0);
uniform vec3 col_lit : source_color = vec3(0.68, 0.76, 0.88);
uniform vec3 col_deep : source_color = vec3(0.07, 0.09, 0.13);
// set by KWeatherCover: fade 0..1 builds the cover up and takes it away; drift moves blown powder
uniform float fade = 1.0;
uniform vec2 drift = vec2(0.0);

void vertex() {
	VERTEX.y = mix(-reach.x, reach.y, VERTEX.y / box.y + 0.5);
}

void fragment() {
	float zs = texture(depth_tex, SCREEN_UV).r;
	vec4 sv = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, zs, 1.0);
	vec3 view = sv.xyz / sv.w;
	// the surface's own facing, from the depth (taken before any discard, so the derivatives hold)
	vec3 flat_n = normalize(cross(dFdx(view), dFdy(view)));
	flat_n = dot(flat_n, view) > 0.0 ? -flat_n : flat_n;
	vec3 world = (INV_VIEW_MATRIX * vec4(view, 1.0)).xyz;
	vec2 gx = dFdx(world.xz);
	vec2 gy = dFdy(world.xz);
	vec3 local = (inverse(MODEL_MATRIX) * vec4(world, 1.0)).xyz;
	local.y -= (reach.y - reach.x) * 0.5;
	vec3 e = abs(local) / (box * 0.5);
	if (zs <= 0.00001 || e.x > 1.0 || e.y > 1.0 || e.z > 1.0 || fade <= 0.001) {
		discard;
	}
	float inside = (1.0 - smoothstep(0.75, 1.0, max(e.x, e.z))) * (1.0 - smoothstep(0.85, 1.0, e.y));
	vec3 n = normalize(mat3(INV_VIEW_MATRIX) * flat_n);
	float blur = 1.0 - smoothstep(0.03, 0.2, length(gx) + length(gy));
	float big = textureGrad(noise_tex, world.xz * patch_scale, gx * patch_scale, gy * patch_scale).r;
	// (Krator: two scales of the fine noise mixed, so its 1.4 m tile does not show as a repeating print)
	float fine = 0.5 * (textureGrad(noise_tex, world.xz * 0.73, gx * 0.73, gy * 0.73).g
			+ textureGrad(noise_tex, world.xz * 0.29 + 0.5, gx * 0.29, gy * 0.29).b);
	float level = smoothstep(min_up - 0.15, min_up + 0.15, n.y);
	float open = open_sky(world, (big - 0.5) * 0.9 + (fine - 0.5) * 0.6);
	float built = fade * open;

	vec3 colour = col_core;
	float alpha = 0.0;
	float rough = 0.8;
	float spec = 0.5;
	vec3 lit = vec3(0.0);
	if (mode == 0) {
		float flat_floor = smoothstep(0.92, 0.99, n.y);
		float water = (1.0 - smoothstep(puddles * 0.55 - 0.04, puddles * 0.55 + 0.04, big)) * flat_floor * smoothstep(0.3, 1.0, built);
		vec2 push = vec2(0.0);
		float ring = 0.0;
		if (ripples > 0.0 && n.y > 0.7) {
			for (int i = 0; i < 2; i++) {
				float s = i == 0 ? 0.38 : 0.57;
				vec4 cell = textureGrad(cells_tex, world.xz * s + float(i) * 0.37, gx * s, gy * s);
				float turn = TIME * (0.9 + 0.3 * float(i)) + cell.g;
				float age = fract(turn);
				// another cell is picked every turn
				float live = step(fract(cell.g * 7.31 + floor(turn) * 0.618), ripples * 0.2);
				float x = cell.r - age;
				float w = exp(-x * x * 260.0) * (1.0 - age) * (1.0 - smoothstep(0.8, 0.97, cell.r)) * live;
				ring += w;
				push += (cell.ba * 2.0 - 1.0) * w * -x * 14.0;
			}
			ring *= blur * mix(0.2, 1.0, water);
			push *= blur * mix(0.4, 1.0, water);
		}
		vec2 swell = (textureGrad(noise_tex, world.xz * 0.31 + TIME * 0.02, gx * 0.31, gy * 0.31).rg - 0.5) * 0.08;
		n = normalize(mix(n, vec3(0.0, 1.0, 0.0), water) + vec3(push.x + swell.x, 0.0, push.y + swell.y) * (0.35 + 0.65 * water));
		float soak = built * coverage * mix(0.55, 1.0, clamp(n.y, 0.0, 1.0)) * (0.75 + 0.5 * fine);
		colour = mix(col_deep * 0.35, col_core, clamp(ring * (0.3 + 0.7 * water), 0.0, 1.0));
		alpha = clamp(soak * 0.5 + water * 0.3 + ring * 0.25 * built * level, 0.0, 0.92);
		rough = mix(0.22, 0.03, water);
		spec = 0.9;
		lit = col_lit * ring * water * 0.12;
	} else if (mode == 1) {
		float want = built * coverage * 1.35 - 0.15;
		float t = big * 0.65 + fine * 0.35;
		float cover = (1.0 - smoothstep(want - 0.14, want + 0.14, t)) * level;
		float blown = 0.0;
		if (streaks > 0.0) {
			vec2 at = (world.xz + drift) * vec2(0.05, 0.32);
			float s = texture(noise_tex, at + vec2(0.0, fine * 0.08)).r;
			blown = smoothstep(0.55, 0.85, s) * streaks * level * built;
		}
		vec2 bump = (textureGrad(noise_tex, world.xz * 0.4, gx * 0.4, gy * 0.4).rg - 0.5) * 0.45;
		n = normalize(n + vec3(bump.x, 0.0, bump.y) * cover);
		colour = mix(col_lit, col_core, clamp(fine * 0.7 + blown + cover * 0.35, 0.0, 1.0));
		alpha = clamp(cover * 0.96 + blown * 0.6, 0.0, 0.97);
		if (sparkle > 0.0) {
			vec3 eye = normalize((INV_VIEW_MATRIX * vec4(view, 0.0)).xyz);
			float g = textureLod(noise_tex, world.xz * 2.7, 0.0).a * textureLod(noise_tex, world.xz * 1.9 + eye.xz * 0.6, 0.0).a;
			lit = col_core * smoothstep(0.72, 0.85, g) * sparkle * cover * blur;
		}
	} else {
		vec2 at = world.xz * 0.45 + vec2(world.y * 0.45);
		vec4 ice = textureGrad(frost_tex, at, gx * 0.45, gy * 0.45);
		float want = built * coverage * 1.4;
		float grown = smoothstep(0.0, 0.25, want - (1.0 - ice.g) * 0.7 - big * 0.5) * smoothstep(min_up - 0.3, min_up + 0.3, n.y);
		colour = mix(col_lit, col_core, ice.r);
		alpha = grown * clamp(0.35 + ice.r * 0.55 + ice.g * 0.2, 0.0, 0.92);
		rough = 0.25;
		spec = 0.8;
		lit = col_core * ice.r * grown * 0.06;
	}
	vec3 view_n = normalize(mat3(VIEW_MATRIX) * n);
	LIGHT_VERTEX = view;
	NORMAL = view_n;
	ALBEDO = colour;
	ROUGHNESS = rough;
	SPECULAR = spec;
	EMISSION = lit;
	ALPHA = alpha * inside * smoothstep(0.0, 0.4, open);
}
