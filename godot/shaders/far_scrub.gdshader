// THE SCRUB OF THE FAR SLOPES (xanadu/xa_bushes.gd): the shrubs that stand as leafy meshes round the walker, from there to a kilometre and more. One mesh
// of six lumps does for every shape of shrub: where its lumps sit and how large they are is in `lumps`, six a shape and a seventh that is the whole of it,
// which is all that is drawn of one past half a kilometre.
//   VERTEX a direction on a lump, UV.x which lump; COLOR the shrub's own colour (linear); INSTANCE_CUSTOM.x its shape, .y its own number, .zw how the
//   ground climbs there (metres a metre along x and z)
shader_type spatial;
render_mode cull_back;

#include "res://shaders/lib/land_green.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"

uniform vec4 lumps[21];
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;      // clumps of leaves (krator/kimpostor.gd leaf_grain): r, g the way one looks, b how high it stands
uniform float grain_m = 9.2;                    // the metres a side of it covers
uniform vec3 hole = vec3(0.0, 0.0, -1.0);       // a place (x, z) and the metres round it where the near ones stand instead
uniform vec2 ends = vec2(940.0, 1150.0);        // the metres from the eye over which they sink into the ground

varying vec3 v_w;
varying vec3 v_right;
varying vec2 v_uv;
varying float v_shade;
varying flat float v_lee;

void vertex() {
	vec4 L = lumps[clamp(int(INSTANCE_CUSTOM.x + 0.5), 0, 2) * 7 + int(UV.x + 0.5)];
	float own = INSTANCE_CUSTOM.y;
	vec3 d = VERTEX;
	vec3 p = L.xyz + d * L.w * (1.0 + 0.16 * sin(d.x * 7.0 + d.z * 5.0 + own * 40.0) * cos(d.y * 6.0 + own * 17.0));
	p.y = max(p.y, 0.0);
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 eye = CAMERA_POSITION_WORLD - at;
	float stand = (1.0 - smoothstep(ends.x, ends.y, length(eye) + (own - 0.5) * 140.0)) * step(hole.z, distance(at.xz, hole.xy));
	VERTEX = p * stand;
	// (the engine lays the model's own scale on a normal as on a place: taken out here twice, so that once is left)
	vec3 s2 = vec3(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), dot(MODEL_MATRIX[1].xyz, MODEL_MATRIX[1].xyz), dot(MODEL_MATRIX[2].xyz, MODEL_MATRIX[2].xyz));
	NORMAL = normalize(mix(d, normalize(p - vec3(0.0, 0.25, 0.0)), 0.45) / s2);
	// darker at the foot and on the underside, where the leaves shade each other (xa_bushes.gd _shade)
	v_shade = mix(0.5, 1.12, smoothstep(0.0, 0.9, p.y)) * mix(0.8, 1.0, clamp(d.y * 0.5 + 0.5, 0.0, 1.0));
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_lee = mix(1.0, klight_lee(INSTANCE_CUSTOM.zw), smoothstep(200.0, 320.0, length(eye)));      // (nearer than that the sun's shadow map has it)
	v_right = normalize(vec3(eye.z, 0.0, -eye.x) + vec3(1.0e-4, 0.0, 0.0));
	v_uv = vec2(dot(v_w - at, v_right), at.y - v_w.y) / grain_m + own * vec2(7.0, 19.0);
}

void fragment() {
	k_sun_shade = klight_sun(v_w) * v_lee;
	vec3 g = texture(grain, v_uv).rgb;
	ALBEDO = land_greened(COLOR.rgb) * (0.44 * v_shade * clamp(1.0 + (g.b - 0.47) * 2.4, 0.2, 1.7));
	NORMAL = normalize(NORMAL + ((VIEW_MATRIX * vec4(v_right, 0.0)).xyz * (g.r * 2.0 - 1.0) - (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz * (g.g * 2.0 - 1.0)) * 0.9);
	ROUGHNESS = 0.85;      // (these as near_scrub.gdshader has them)
	SPECULAR = 0.08;
	k_specular = SPECULAR;
	BACKLIGHT = vec3(0.28, 0.34, 0.14);
	AO = clamp(v_shade, 0.0, 1.0);
	AO_LIGHT_AFFECT = 0.35;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	// (as near_scrub.gdshader)
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR * vec3(1.0, 1.0, 0.55) * (0.075 / PI) * k_sun_shade * (1.0 - clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION);
	}
}
