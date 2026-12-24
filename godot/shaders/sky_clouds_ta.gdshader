// The volumetric clouds with a history (Godot only, 2026-12-17): krator/sky_screen_clouds.gd draws this into one of two
// SubViewports a quarter of the screen's size each frame, reading the other as last frame's clouds, and sky.gdshader lays
// it over the sky where it drew its own quarter-res march (uTaOn). The march is the sky's (atmVolSkyZ, generated from
// core/atmos), with its dither moved on a golden-ratio step every frame, so the fixed pattern of the sky's march (held still
// where nothing gathered frames: the owner's "pixelated fizzing", 2026-12-01) averages away, and it takes fewer steps
// (sky_screen_clouds.gd ta_steps). Each pixel finds where its clouds were last frame (the march's mean depth, the
// camera's move and last frame's projection) and blends into the history there (uTa.x the new frame's share); a pixel
// whose clouds were off the last frame's screen, the first frame, a resize or a jump of the camera (the floating origin's
// rebase) start fresh (uTa.z).
// The idea is SunshineClouds2's temporal accumulation (MIT, (c) 2025 David House; THIRD_PARTY_NOTICES.md): no code of it
// is here.
shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/atmos_sky.gdshaderinc"
#include "res://shaders/atmos_volclouds.gdshaderinc"

uniform sampler2D uHist : filter_linear, repeat_disable;
uniform mat4 uInvVP;          // this frame's clip space to the camera-relative world (the view's rotation and projection)
uniform mat4 uPrevVP;         // last frame's camera-relative world to its clip space
uniform vec3 uCamDelta;       // the camera's move since last frame
uniform vec4 uTa = vec4(1.0, 0.0, 1.0, 0.0);   // x: the new frame's share, y: the dither's offset, z: 1 = no history

void fragment() {
	vec2 ndc = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y * 2.0);
	vec4 w = uInvVP * vec4(ndc, 0.5, 1.0);
	vec3 d = normalize(w.xyz / w.w);
	float jit = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))) + uTa.y);
	float z;
	vec4 cur = atmVolSkyZ(d, uCamPos, jit, false, uVolP.x, z);
	vec4 o = cur;
	if (uTa.z < 0.5) {
		// where these clouds were last frame: at their mean depth, or (clear air) far off, which a turn of the head moves
		float zr = cur.a > 0.002 ? z : uVolP.x;
		vec4 pc = uPrevVP * vec4(d * zr + uCamDelta, 1.0);
		if (pc.w > 0.0) {
			vec2 puv = vec2(pc.x / pc.w * 0.5 + 0.5, 0.5 - pc.y / pc.w * 0.5);
			if (puv.x >= 0.0 && puv.x <= 1.0 && puv.y >= 0.0 && puv.y <= 1.0) {
				o = mix(textureLod(uHist, puv, 0.0), cur, uTa.x);
			}
		}
	}
	COLOR = o;
}
