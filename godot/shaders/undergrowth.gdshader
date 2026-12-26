// THE LOW PLANTS (xanadu/xa_undergrowth.gd): fronds, tussocks, sprigs and small flowers on cards cut from one picture (xanadu/undergrowth/leaves.res), a
// cluster of plants one mesh. CUSTOM0 is the foot of the plant a corner belongs to and how freely it moves in the wind; COLOR (linear) a tone on the picture's
// own colour, darker toward the foot; UV2.x how open to the sky the place is, UV2.y 1 on a round body (a chalice, a cap, a stalk) and not a card.
shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/lib/land_green.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/near_lift.gdshaderinc"

uniform sampler2D leaves : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 gone = vec2(120.0, 170.0);      // a plant sinks into its foot between these, metres off
uniform float green_most = 0.75;             // how far a green leaf goes to the land's own green (a plant keeps some of its own)

const float TONE = 2.5;      // (the mesh holds the tone by this much less, so one can be over 1: xa_undergrowth.gd Sheet)

varying vec3 v_w;
varying float v_open;
varying float v_round;

void vertex() {
	vec3 foot = (MODEL_MATRIX * vec4(CUSTOM0.xyz, 1.0)).xyz;
	float h = fract(sin(dot(floor(foot.xz * 4.0), vec2(12.9898, 78.233))) * 43758.5453);
	float away = distance(foot, MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
	float lift = near_lift(foot.xz, away);
	foot.y += lift;
	VERTEX.y += lift;
	VERTEX = mix(foot, VERTEX, 1.0 - smoothstep(gone.x, gone.y, away + 26.0 * h));
	// the wind: the whole plant leans with the gust, and what is thin trembles in it
	vec2 k = atm_wind_at(foot.xz);
	float s = length(k), t = atm_time * (1.6 + 1.1 * h) + 40.0 * h;
	vec3 sway = vec3(k.x, 0.0, k.y) * (0.55 + 0.25 * sin(t)) + vec3(sin(t * 2.3 + VERTEX.y * 9.0), 0.3 * cos(t * 2.9), cos(t * 2.0 + VERTEX.x * 7.0)) * (0.10 + 0.22 * s);
	VERTEX += sway * CUSTOM0.w * 0.16;
	VERTEX.y -= dot(sway.xz, sway.xz) * CUSTOM0.w * 0.03;
	v_w = VERTEX;
	v_open = UV2.x;
	v_round = UV2.y;
}

void fragment() {
	k_sun_shade = klight_sun(v_w);
	vec4 t = texture(leaves, UV);
	vec3 tone = clamp(COLOR.rgb, vec3(0.0), vec3(1.0)) * TONE;               // (a leaf narrower than a pixel is shaded outside itself, where its tone runs on below nothing)
	vec3 c = t.rgb * tone;
	ALBEDO = mix(c, land_greened_in(c, textureLod(leaves, UV, 5.0).rgb * tone), green_most * (1.0 - 0.6 * v_round));      // (a garden's horn is no leaf)
	// (a card seen on its edge is a stick: it goes. A round body has an edge all round it)
	ALPHA = t.a * max(v_round, smoothstep(0.05, 0.20, abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), normalize(VERTEX)))));
	ALPHA_SCISSOR_THRESHOLD = 0.38;      // (bake_undergrowth_leaves.py CUT)
	ALPHA_ANTIALIASING_EDGE = 0.25;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(leaves, 0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;      // (each corner's is the plant's, not the card's: it is lit alike from either side)
	BACKLIGHT = mix(vec3(0.30, 0.34, 0.16), vec3(0.16, 0.13, 0.12), v_round);
	ROUGHNESS = mix(0.80, 0.52, v_round);      // (waxy)
	SPECULAR = mix(0.25, 0.35, v_round);
	k_specular = SPECULAR;
	AO = v_open;
	AO_LIGHT_AFFECT = 0.30;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
