// The volumetric clouds in front of the scene (Godot only, 2026-12-17): a Sky shader draws only where nothing stands, so the
// sky's clouds sat behind every mountain and a flyer never entered one. This full-screen pass (krator/sky_screen_clouds.gd)
// marches the same clouds (atmVolSkyZ, generated from core/atmos) from the eye to the scene's depth, on the pixels whose
// line of sight crosses the clouds' layer before it meets the scene, and lays them over it; the sky's pixels (depth 0,
// reverse z) and every pixel whose segment stays below or above the layer leave at once, so a street-level view pays a depth
// read and a compare. The colour is the sky's: display space decoded to linear as sky.gdshader does (pow 2.2), then
// premultiplied; Godot's fog does not touch it (the march lays its own haze by depth).
// The idea is SunshineClouds2's depth-aware composite (MIT, (c) 2025 David House; THIRD_PARTY_NOTICES.md): no code of it
// is here.
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
#include "res://shaders/atmos_sky.gdshaderinc"
#include "res://shaders/atmos_volclouds.gdshaderinc"

uniform sampler2D uDepth : hint_depth_texture, filter_nearest;
uniform vec4 uFront = vec4(0.0);   // x: the dither's offset, y: 1 = the cheap march (no detail, no refinement)

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);   // a 2 x 2 quad: the whole screen at the near plane
}

void fragment() {
	float dz = textureLod(uDepth, SCREEN_UV, 0.0).r;
	if (dz <= 0.0) {
		discard;   // the sky's own pixels: sky.gdshader draws their clouds
	}
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz, 1.0);
	vp.xyz /= vp.w;
	float dist = length(vp.xyz);
	vec3 d = normalize((INV_VIEW_MATRIX * vec4(vp.xyz, 0.0)).xyz);
	float hb = uCloudH.x, ht = hb + uVolT.y + uVolT.z;
	float y1 = uCamPos.y + d.y * dist;
	if (max(uCamPos.y, y1) < hb || min(uCamPos.y, y1) > ht) {
		discard;   // the line of sight never enters the layer before it meets the scene
	}
	float jit = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))) + uFront.x);
	float z;
	vec4 c = atmVolSkyZ(d, uCamPos, jit, uFront.y > 0.5, min(dist, uVolP.x), z);
	if (c.a < 0.003) {
		discard;
	}
	ALBEDO = pow(max(c.rgb / c.a, vec3(0.0)), vec3(2.2)) * c.a;
	ALPHA = c.a;
}
