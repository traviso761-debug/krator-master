// THE SHRUBS ONE WALKS AMONG (xanadu/xa_bushes.gd): boughs of real leaves (xanadu/scrub/leaves.res) that stand out of a dark body, which is this same shader
// with BODY. A bough is as large as its leaves ask whatever the shrub's proportions: VERTEX is where it springs from, CUSTOM0 the way from there to its
// corner. COLOR the shrub's own colour (linear) and, on the mesh, how deep in it the place lies. The far ones: far_scrub.gdshader.
shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

#include "res://shaders/lib/land_green.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"

uniform sampler2D leaves : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

varying vec3 v_w;
varying vec3 v_n;
varying float v_deep;

void vertex() {
	VERTEX += CUSTOM0.xyz * min(pow(abs(determinant(mat3(MODEL_MATRIX))), 1.0 / 3.0), 2.0);
	v_w = VERTEX;
	v_n = NORMAL;
	v_deep = UV2.x;
}

void fragment() {
	k_sun_shade = klight_sun(v_w);
	vec3 c = land_greened(COLOR.rgb);
#ifdef BODY
	// (what shows of it between the boughs is more leaves, in their shade)
	vec2 p = abs(v_n.y) > 0.6 ? v_w.xz : vec2(v_w.x + v_w.z, -v_w.y);
	vec4 t = textureLod(leaves, (vec2(0.10, 0.24) + 0.62 * abs(fract(p * 0.55) * 2.0 - 1.0)) * vec2(0.5, 0.25) + vec2(0.0, 0.5),
		log2(max(length(fwidth(p)) * 0.55 * 1.24 * 0.5 * float(textureSize(leaves, 0).x), 1.0)));
	ALBEDO = c * mix(0.15, 0.62, t.r * t.a);      // (darker, a shrub two steps off had black holes in it)
#else
	vec4 t = texture(leaves, UV);
	ALBEDO = c * t.rgb * 0.94;
	// (a bough seen on its edge is a stick: it goes)
	ALPHA = t.a * smoothstep(0.06, 0.24, abs(dot(normalize(cross(dFdx(VERTEX), dFdy(VERTEX))), normalize(VERTEX))));
	ALPHA_SCISSOR_THRESHOLD = 0.38;      // (the clusters thin out in the picture's smaller copies)
	ALPHA_ANTIALIASING_EDGE = 0.25;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(leaves, 0));
	BACKLIGHT = vec3(0.28, 0.34, 0.14);
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;      // (lit as the crown it is part of, from whichever side it is seen)
#endif
	ROUGHNESS = 0.85;
	SPECULAR = 0.22;
	k_specular = SPECULAR;
#ifdef BODY
	AO = mix(0.35, 1.0, v_deep);
#else
	AO = v_deep;
#endif
	AO_LIGHT_AFFECT = 0.35;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
