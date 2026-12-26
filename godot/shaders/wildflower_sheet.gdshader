// THE WILDFLOWERS' FAR DRIFTS (krator/wildflowers/wildflowers.gd _sheet, 2026-12-25): one thin sheet laid over the land where they stand, drawn as so
// much colour as their heads would hide of the grass from where the eye is: looked at along the ground they close to a band of colour, from
// above they are a scatter in the green. In place of a stipple of dots on thousands of turned squares (wildflower_far, --old-flowers), which
// stood on the far hills as spilled paint.
//   COLOR.rgb     the drift's leading flower (linear); .a  how thick they stand (0 to 1)
//   CUSTOM0.rgb   its other flowers; .a  their share, negative: the opalescent
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, skip_vertex_transform, specular_disabled;
#include "res://shaders/lib/klight.gdshaderinc"

uniform vec3 stream_origin = vec3(0.0);
uniform vec2 near_out = vec2(40.0, 57.0);        // metres from the eye over which it takes over from the plants
uniform vec2 far_out = vec2(650.0, 830.0);       // and over which it is gone
uniform float px_angle = 0.0013;                 // radians a pixel covers
uniform float legible = 1.35;                    // how much more colour than the heads alone would hide (the owner, 2026-12-17: "legible flower patches at this distance")
uniform sampler2D drift : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;      // clumps (wildflowers.gd _clumps): the card's own filter says what is left of them along the look
uniform vec3 leaf_col = vec3(0.075, 0.125, 0.034);
uniform float hue_drift = 0.0;

varying vec3 v_col;
varying vec4 v_more;
varying float v_thick;
varying vec2 v_reg;                              // the place, whole 1024 m left out
varying vec3 v_n;                                // (the scene's frame)

// the clumps, laid |(a, b)| times in 1024 m on a turned lattice, about 0
float fs_clump(vec2 s, vec2 ab) {
	return texture(drift, vec2(dot(s, ab), dot(s, vec2(-ab.y, ab.x))) / 1024.0).r - 0.5;
}

vec3 fs_turn(vec3 c, float a) {
	mat3 to_yiq = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));
	mat3 to_rgb = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));
	vec3 yiq = to_yiq * c;
	yiq.yz = vec2(yiq.y * cos(a) - yiq.z * sin(a), yiq.y * sin(a) + yiq.z * cos(a));
	return max(to_rgb * yiq, vec3(0.0));
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_reg = w.xz + mod(stream_origin.xz, 1024.0);
	v_col = COLOR.rgb;
	v_thick = COLOR.a;
	v_more = CUSTOM0;
	v_n = NORMAL;
	k_sun_shade = klight_sun(w);
	vec3 p = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	// (drawn a little nearer than it lies, or the ground's own small shapes would come through it)
	VERTEX = p * (1.0 - 0.0015 - 0.35 / max(length(p), 2.0));
	NORMAL = (VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	float d = length(VERTEX);
	float shown = smoothstep(near_out.x, near_out.y, d) * (1.0 - smoothstep(far_out.x, far_out.y, d));
	vec3 gn = normalize(v_n);
	vec3 to_eye = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	float up = max(dot(to_eye, gn), 0.012);      // the sine of the angle the look makes with the ground
	// its tufts and the grass between
	float big = fs_clump(v_reg, vec2(8.0, 5.0));
	float tuft = fs_clump(v_reg, vec2(29.0, -18.0));
	float fine = fs_clump(v_reg, vec2(71.0, 96.0));
	float t = big * 1.5 + tuft * 2.0 + fine * 1.3;
	// thinning out at its rim by whole tufts, not by a line
	float thick = v_thick * clamp(1.0 + 1.7 * t, 0.04, 2.6);
	thick *= smoothstep(-0.20, 0.16, v_thick - 0.24 + 0.55 * t);
	float a = 1.0 - exp(-0.075 * legible * thick / (up + 0.02));
	// one kind here, another there
	float other = clamp(abs(v_more.a) + 3.4 * fs_clump(v_reg + 300.0, vec2(17.0, 9.0)) * (0.35 + abs(v_more.a)), 0.0, 1.0);
	vec3 col = mix(v_col, v_more.rgb, other);
	if (hue_drift > 0.0) {
		float w = sin(atm_time * 0.12 + dot(v_reg, vec2(0.031, 0.023))) + 0.5 * sin(atm_time * 0.07 - dot(v_reg, vec2(0.017, -0.029)));
		col = fs_turn(col, hue_drift * 6.2831853 * w);
	}
	if (v_more.a < 0.0) {
		// the opalescent: a slow turn of the hue as the eye goes by
		vec3 oc = fs_turn(col, 0.55 * sin(dot(to_eye, vec3(0.6, 0.5, 0.6)) * 5.0 + dot(v_reg, vec2(0.05, 0.04))));
		oc.g = min(oc.g, max(oc.r, oc.b) * 0.94);
		col = mix(col, oc, 0.35);
	}
	// (heads shade each other, and the light that comes through them is theirs)
	ALBEDO = mix(leaf_col * 1.3, col, 0.74) * (0.88 + 0.5 * tuft);
	ALPHA = clamp(a * shown, 0.0, 0.90);
	ROUGHNESS = 0.9;
	SPECULAR = 0.0;
	NORMAL = normalize(NORMAL);
}

void light() {
	// heads look every way and are lit through: the ground's own slope counts for half
	float nl = clamp(0.5 * dot(NORMAL, LIGHT) + 0.5 * clamp(dot(VIEW_MATRIX[1].xyz, LIGHT) + 0.35, 0.0, 1.0), 0.0, 1.0);
	float b = max(dot(-VIEW, LIGHT), 0.0);
	float att = klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade);
	DIFFUSE_LIGHT += (nl + 0.35 * b * b * b) * att * LIGHT_COLOR / PI;
}
