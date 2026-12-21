// A crack that spreads out from one point on the ground: the impact of an ability (a slam, a quake, a lava burst).
// Adapted from "Ground Crack Decal for Godot 4", MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
// https://godotshaders.com/shader/ground-crack-shader-spreading-decal/ ; the licence text is in crack.gdshaderinc.
// Krator's changes: the pattern moved to crack.gdshaderinc (the terrain overlay shares it); `spread` is driven by
// KGroundCrack (ground_crack.gd), which also fades it out (`fade`); the plane is a PlaneMesh at the impact, the
// centre of the plane where the cracks start. Unchanged otherwise.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_disabled, shadows_disabled;

#include "res://krator/fx/crack.gdshaderinc"

group_uniforms crack;
// 0 = no cracks yet, 1 = the cracks have reached the edge of the plane. Animate this.
uniform float spread : hint_range(0.0, 1.0) = 1.0;
// Size of the slabs between the cracks. Higher = more cracks.
uniform float scale : hint_range(1.0, 12.0) = 3.5;
// Thickness of the main cracks.
uniform float width : hint_range(0.005, 0.3) = 0.12;
// How much the cracks wander. 0 = straight lines.
uniform float wobble : hint_range(0.0, 1.0) = 0.4;
// How much thinner the cracks get towards the edge.
uniform float taper : hint_range(0.0, 1.0) = 0.7;
// Changes the pattern.
uniform float seed : hint_range(0.0, 100.0) = 0.0;
// 1 = drawn, 0 = gone (KGroundCrack fades it out after the hit).
uniform float fade : hint_range(0.0, 1.0) = 1.0;

group_uniforms look;
uniform vec4 crack_color : source_color = vec4(0.015, 0.012, 0.01, 1.0);
// Light inside the cracks, such as lava. Black = none.
uniform vec4 glow_color : source_color = vec4(1.0, 0.35, 0.05, 1.0);
uniform float glow_energy : hint_range(0.0, 8.0) = 0.9;
// Darkening around the cracks.
uniform float shadow : hint_range(0.0, 1.0) = 0.55;
// How far the plane is pushed up along its normal, in metres.
uniform float lift : hint_range(0.0, 0.05) = 0.004;

void vertex() {
	VERTEX += NORMAL * lift;
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	vec2 w = vec2(kfx_crack_noise(p * 4.0 + seed), kfx_crack_noise(p * 4.0 + 31.0 + seed)) - 0.5;
	vec2 q = p + w * wobble * 0.5;
	float rn = r + (kfx_crack_noise(p * 3.0 + seed * 1.7) - 0.5) * 0.3;
	float reach = spread * 1.25;
	float grow = smoothstep(reach, reach - 0.18, rn);
	float tp = 1.0 - taper * clamp(r, 0.0, 1.0);
	float big = kfx_crack_cells(q * scale, seed);
	float small = kfx_crack_cells(q * scale * 2.3 + 7.0, seed);
	float wd = width * tp;
	float line_big = 1.0 - smoothstep(wd * 0.5, wd, big);
	float line_small = (1.0 - smoothstep(wd * 0.15, wd * 0.35, small)) * smoothstep(0.4, 0.05, r) * 0.8;
	float crack = max(line_big, line_small * 0.9) * grow;
	float halo = (1.0 - smoothstep(0.0, wd * 3.0, big)) * grow * shadow;
	float edge_fade = smoothstep(1.0, 0.82, r);
	float a = max(crack, halo * 0.6) * edge_fade;
	float inner = crack * (1.0 - smoothstep(0.0, wd * 0.6, big)) * edge_fade;
	ALBEDO = crack_color.rgb;
	ROUGHNESS = 1.0;
	EMISSION = glow_color.rgb * glow_energy * inner * (1.0 - r * 0.6) * fade;
	ALPHA = clamp(a, 0.0, 1.0) * fade;
}
