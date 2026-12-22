// THE ROCKS' CONTACT SHADE (2026-12-22; ADDON-EVAL-SIERRA-WATER.md T2, shortlist 8; after Sierra Water's rock AO, MIT:
// godot/THIRD_PARTY_NOTICES.md). A rock or boulder sat ON the ground: SSAO's 2 m half-resolution radius gives a little of its
// contact shade near and none past a few tens of metres. Sierra bakes a horizon AO under its rocks; Krator's rocks and
// boulders are instanced and streamed, so here each one carries a box round it (krator/rock_contact_ao.gd) and this pass
// darkens what the frame drew inside the box by the rock's occlusion of the sky over it: the analytic sphere occlusion
// cos(theta) (r / d)^2, worked in the rock's own ellipsoid (so a long rock shades along its length), faded out by 3 radii
// and by the eye's distance. A pixel on the rock itself faces away from its centre and takes none.
// Drawn after the opaque pass and before the water (render_priority -2), multiplied into the frame (blend_mul): the shade
// falls on the ground, the grass and the bed seen through a river alike. ao_k 0 is off.
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, depth_test_disabled, cull_front, fog_disabled, shadows_disabled;

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 ell_c = vec3(0.0, 0.5, 0.0);   // the rock's ellipsoid in the mesh's own frame: its centre
uniform vec3 ell_r = vec3(0.5);             // and its radii
uniform float ao_k = 0.0;                   // 0: off; 1: the full shade (at most ao_max)
uniform float ao_max = 0.55;
uniform vec2 ao_far = vec2(45.0, 70.0);     // metres: the shade fades out between these

varying vec3 v_c;
varying vec3 v_ax;
varying vec3 v_ay;
varying vec3 v_az;

void vertex() {
	v_c = (MODEL_MATRIX * vec4(ell_c, 1.0)).xyz;
	v_ax = (MODEL_MATRIX * vec4(ell_r.x, 0.0, 0.0, 0.0)).xyz;
	v_ay = (MODEL_MATRIX * vec4(0.0, ell_r.y, 0.0, 0.0)).xyz;
	v_az = (MODEL_MATRIX * vec4(0.0, 0.0, ell_r.z, 0.0)).xyz;
}

void fragment() {
	float shade = 0.0;
	float depth = texture(depth_tex, SCREEN_UV).x;
	if (ao_k > 0.0 && depth > 0.000001) {
		vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
		vec3 view_p = vp.xyz / vp.w;
		float eye_d = length(view_p);
		vec3 p = (INV_VIEW_MATRIX * vec4(view_p, 1.0)).xyz;
		vec3 cam = INV_VIEW_MATRIX[3].xyz;
		// the surface's normal from the depth (turned toward the eye)
		vec3 n = normalize(cross(dFdy(p), dFdx(p)));
		if (dot(n, cam - p) < 0.0) {
			n = -n;
		}
		mat3 A = mat3(v_ax, v_ay, v_az);
		vec3 q = inverse(A) * (p - v_c);
		float dq = length(q);   // 1 on the ellipsoid
		if (dq > 0.85) {
			vec3 to_c = normalize(v_c - p);
			float occ = clamp(dot(n, to_c), 0.0, 1.0) / (dq * dq);
			occ *= 1.0 - smoothstep(2.0, 3.0, dq);
			occ *= 1.0 - smoothstep(ao_far.x, ao_far.y, eye_d);
			shade = clamp(occ, 0.0, 1.0) * ao_max * ao_k;
		}
	}
	ALBEDO = vec3(1.0 - shade);
}
