// Cracked ground over a terrain: dry lakebeds, playa, sun-baked mud, cracked basalt. A `next_pass` material for any
// terrain mesh (KGroundCrack.overlay(mat) sets it), drawing the crack pattern of crack.gdshaderinc in world metres so
// it tiles without seams across chunks. A mask keeps it to flat ground in a band of heights, so it can cover a whole
// region's mesh and only show on the lakebed floor.
// The pattern is adapted from gennai's Ground Crack Decal (MIT; licence text in crack.gdshaderinc).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, specular_disabled, shadows_disabled;

#include "res://krator/fx/crack.gdshaderinc"

group_uniforms pattern;
// Size of a slab (polygon of dried mud) in metres.
uniform float cell_m : hint_range(0.1, 20.0) = 1.4;
// Thickness of a crack, as a share of a slab.
uniform float width : hint_range(0.005, 0.3) = 0.07;
// How much the cracks wander. 0 = straight lines.
uniform float wobble : hint_range(0.0, 1.0) = 0.35;
// Second, finer set of cracks inside the slabs (0 = none).
uniform float fine : hint_range(0.0, 1.0) = 0.5;
uniform float seed : hint_range(0.0, 100.0) = 0.0;

group_uniforms mask;
// The cracks show between these world heights (m), fading over `height_fade` m at each end.
uniform float height_min = -100000.0;
uniform float height_max = 100000.0;
uniform float height_fade = 2.0;
// And only where the ground is this flat (the normal's y): 1 = level only, 0 = everywhere.
uniform float flat_min : hint_range(0.0, 1.0) = 0.93;
// Patchiness: noise over this many metres thins the cracks out (0 = even cover).
uniform float patch_m = 40.0;
uniform float patch_amount : hint_range(0.0, 1.0) = 0.45;
uniform float strength : hint_range(0.0, 1.0) = 1.0;
// A host whose ground mesh carries a crust mask in its vertex colour as 1 - alpha (esper/es_ground.gd: Solta's sabkha):
// 1 = the cracks only where that crust is, 0 = ignore the vertex colour.
uniform float mask_vertex_crust : hint_range(0.0, 1.0) = 0.0;

group_uniforms look;
uniform vec4 crack_color : source_color = vec4(0.05, 0.04, 0.035, 1.0);
// Slabs lighter than the cracks, curled at the rim: the pale crust of a dried lakebed.
uniform vec4 crust_color : source_color = vec4(0.82, 0.77, 0.68, 1.0);
uniform float crust_amount : hint_range(0.0, 1.0) = 0.0;
uniform float shadow : hint_range(0.0, 1.0) = 0.5;
uniform float lift : hint_range(0.0, 0.2) = 0.02;

varying vec3 w_pos;
varying vec3 w_nrm;
varying float v_crust;

void vertex() {
	VERTEX += NORMAL * lift;
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_crust = 1.0 - COLOR.a;
}

void fragment() {
	vec2 p = w_pos.xz / cell_m;
	vec2 w = vec2(kfx_crack_noise(p * 0.7 + seed), kfx_crack_noise(p * 0.7 + 31.0 + seed)) - 0.5;
	vec2 q = p + w * wobble;
	float big = kfx_crack_cells(q, seed);
	float small = kfx_crack_cells(q * 2.3 + 7.0, seed);
	float line_big = 1.0 - smoothstep(width * 0.5, width, big);
	float line_small = (1.0 - smoothstep(width * 0.15, width * 0.35, small)) * fine;
	float crack = max(line_big, line_small * 0.8);
	float halo = (1.0 - smoothstep(0.0, width * 3.0, big)) * shadow;
	float m = smoothstep(height_min - height_fade, height_min, w_pos.y) * (1.0 - smoothstep(height_max, height_max + height_fade, w_pos.y));
	m *= smoothstep(flat_min - 0.04, flat_min + 0.02, w_nrm.y);
	if (patch_m > 0.0) {
		float pn = kfx_crack_noise(w_pos.xz / patch_m + seed * 3.1) * 0.65 + kfx_crack_noise(w_pos.xz / (patch_m * 0.37) - seed) * 0.35;
		m *= smoothstep(patch_amount - 0.15, patch_amount + 0.15, pn + 0.5 * (1.0 - patch_amount));
	}
	m *= mix(1.0, smoothstep(0.3, 0.65, v_crust), mask_vertex_crust);
	m *= strength;
	float dark = clamp(max(crack, halo * 0.6), 0.0, 1.0);
	float a = max(dark, crust_amount);
	ALBEDO = mix(crust_color.rgb, crack_color.rgb, dark / max(a, 1e-4));
	ROUGHNESS = 1.0;
	// (fades by distance so far ground does not shimmer with sub-pixel cracks)
	float far = 1.0 - smoothstep(cell_m * 60.0, cell_m * 140.0, length(VERTEX));
	ALPHA = a * m * far;
}
