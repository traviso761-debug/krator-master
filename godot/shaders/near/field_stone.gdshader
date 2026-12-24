// THE REPO'S OWN STONES in the rock stream (krator/rocks/krock_stream.gd, the class "field"): scanned shapes seated by its planner, in the
// biome's rubble and its soil's dust, looking as the near ground's do (near_stone), which end some 50 m out.
//   COLOR.rgb the stone's colour (linear), COLOR.a the least height of the ground under it; INSTANCE_CUSTOM.rgb the soil's colour, .a the
//   planner's packed signal (krock_scatter pack_signal), of which only the stone's own number is read
shader_type spatial;
render_mode cull_back, skip_vertex_transform;

#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/loose_stone.gdshaderinc"

varying vec3 v_w;
varying vec3 v_n;
varying flat vec3 v_rock;
varying flat vec3 v_dust;
varying flat float v_id;
varying float v_low;

void vertex() {
	mat3 m = mat3(MODEL_MATRIX);
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 s = vec3(dot(m[0], m[0]), dot(m[1], m[1]), dot(m[2], m[2]));      // (its three axes stand square to each other: krock_scatter scales it first)
	float r = sqrt(max(s.x, s.z));
	vec3 v = VERTEX;
	if (!IN_SHADOW_PASS) {
		// (under three pixels across a stone only glitters: it goes down into the ground by one and a half)
		v *= smoothstep(1.5, 3.0, r * abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y / max(distance(at, CAMERA_POSITION_WORLD), 0.1));
	}
	v_w = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	v_n = normalize(m * (NORMAL / s));
	v_rock = COLOR.rgb;
	v_dust = INSTANCE_CUSTOM.rgb;
	v_id = (floor(INSTANCE_CUSTOM.a / 262144.0) + 0.5) / 64.0;
	v_low = (v_w.y - COLOR.a) / r;
	VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
}

void fragment() {
	k_sun_shade = klight_sun(v_w);      // (here and not at the corners: far off a stone has more of those than pixels)
	vec3 n = normalize(v_n);
	float open;
	ALBEDO = loose_stone(v_w, UV, v_rock, v_dust, v_id, v_low, n, open);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 0.90;
	SPECULAR = 0.30;
	k_specular = SPECULAR;
	AO = open;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
