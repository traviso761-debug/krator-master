// THE SHRUBS ONE WALKS AMONG (xanadu/xa_bushes.gd): boughs of real leaves (xanadu/scrub/leaves.res) that stand out of a dark body, which is this same shader
// with BODY. A bough is as large as its leaves ask whatever the shrub's proportions: VERTEX is where it springs from, CUSTOM0 the way from there to its
// corner. COLOR the shrub's own colour (linear) and, on the mesh, how deep in it the place lies. The far ones: far_scrub.gdshader.
// Each leaf leans its own way (the picture's green and blue, tools/bake_scrub_leaves.py), so of a bough in the sun some leaves shine and some are dark.
shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

#include "res://shaders/lib/land_green.gdshaderinc"
#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/near_lift.gdshaderinc"

uniform sampler2D leaves : source_color, filter_linear_mipmap_anisotropic, repeat_disable;

varying vec3 v_w;
varying vec2 v_deep;      // how open to the sky a place is; on the body which wall of leaves

void vertex() {
	// (a bough turns with its shrub: until 2026-12-26 it did not, and half of a turned shrub's grew back into it, their edges to the eye)
	mat3 m = mat3(MODEL_MATRIX);
	VERTEX += mat3(normalize(m[0]), normalize(m[1]), normalize(m[2])) * CUSTOM0.xyz * min(pow(abs(determinant(m)), 1.0 / 3.0), 2.0);
#ifdef BODY
	// (the body draws in toward its foot: between the lowest boughs one saw the straight edge it ends on)
	VERTEX.xz = mix(MODEL_MATRIX[3].xz, VERTEX.xz, mix(0.68, 1.0, smoothstep(0.05, 0.50, (VERTEX.y - MODEL_MATRIX[3].y) / max(length(m[1]), 0.01))));
#endif
	VERTEX.y += near_lift(MODEL_MATRIX[3].xz, distance(MODEL_MATRIX[3].xyz, MAIN_CAM_INV_VIEW_MATRIX[3].xyz));
	v_w = VERTEX;
	v_deep = UV2;
}

// (the side of a body a place lies on, as a picture's two axes: right and down. Its leaves as large as the boughs': a cell of these is .34 to .60 m across, and at
// .8 m a cell the wall's were twice theirs, seen from a few metres through a gap)
vec2 side(vec3 p, vec3 n) {
	return 2.4 * (abs(n.y) > 0.6 ? p.xz : abs(n.x) > abs(n.z) ? vec2(p.z, -p.y) : vec2(p.x, -p.y));
}

void fragment() {
	k_sun_shade = klight_sun(v_w);
	vec3 c = land_greened(max(COLOR.rgb, vec3(0.0)));
#ifdef BODY
	// (what shows of it between the boughs, a third of a shrub, is a close wall of the same leaves in their shade)
	// (laid on by the way the wall itself faces: by the lump's, which its draught at the foot leaves behind, they were drawn out into straw)
	vec3 wx = dFdx(v_w), wy = dFdy(v_w), wall = normalize(cross(wx, wy));
	vec2 ux = side(wx, wall), uy = side(wy, wall);
	vec4 t = textureLod(leaves, (vec2(v_deep.y, 4.0) + (16.0 + 480.0 * fract(side(v_w, wall))) / 512.0) * vec2(0.5, 0.2),
		clamp(log2(max(max(length(ux), length(uy)) * 480.0, 1.0)), 0.0, 4.0));
	ALBEDO = c * t.r * 0.66 * mix(vec3(0.90, 0.99, 1.12), vec3(1.08, 1.0, 0.80), t.r);
#else
	vec2 ux = dFdx(UV), uy = dFdy(UV);
	vec4 t = texture(leaves, UV, -0.9);      // (a finer copy than the pixel asks for: in the coarse ones a bough of leaves was a smooth lobe from thirty metres)
	// (a leaf in the open is warmer than one in the others' shade)
	ALBEDO = c * t.r * 1.06 * mix(vec3(0.90, 0.99, 1.12), vec3(1.08, 1.0, 0.80), t.r);
#endif
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 flat_n = normalize(cross(dx, dy));
#ifndef BODY
	// a bough is a flat picture: as it turns its edge to the eye it comes apart into its leaves, the lightest last
	float faces = abs(dot(flat_n, PROJECTION_MATRIX[3][3] > 0.5 ? vec3(0.0, 0.0, 1.0) : normalize(VERTEX)));
	ALPHA = t.a * smoothstep(0.0, 0.2, faces - 0.5 * (1.0 - t.r));
	ALPHA_SCISSOR_THRESHOLD = 0.38;      // (the clusters thin out in the picture's smaller copies)
	ALPHA_ANTIALIASING_EDGE = 0.25;
	ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(leaves, 0));
	BACKLIGHT = vec3(0.28, 0.34, 0.14);
#endif
	// lit as the crown it is part of, from whichever side it is seen, and by its own lean: along the picture's sides
	vec3 along = cross(dy, flat_n) * ux.x + cross(flat_n, dx) * uy.x;
	vec3 down = cross(dy, flat_n) * ux.y + cross(flat_n, dx) * uy.y;
	float k = inversesqrt(max(max(dot(along, along), dot(down, down)), 1e-20));
	NORMAL = normalize((FRONT_FACING ? NORMAL : -NORMAL) + (along * (t.g * 2.0 - 1.0) - down * (t.b * 2.0 - 1.0)) * k);
	ROUGHNESS = 0.85;
	SPECULAR = 0.08;      // (more, and against a low sun its rim was white: a rough leaf seen along its face)
	k_specular = SPECULAR;
	AO = mix(0.35, 1.0, v_deep.x);
	AO_LIGHT_AFFECT = 0.35;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	// (a shrub's own shade keeps some of the sun, which comes in from leaf to leaf, as a tree's does: lib/crown_light. Its side away from the sun was black)
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += LIGHT_COLOR * vec3(1.0, 1.0, 0.55) * (0.075 / PI) * k_sun_shade * (1.0 - clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION);
	}
}
