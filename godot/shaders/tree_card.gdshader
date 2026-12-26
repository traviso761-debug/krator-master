// A GROWN TREE FAR OFF (krator/lplant/lplant_swap.gd's far tier): the tree's eight by eight pictures (krator/kimpostor.gd, tree mode) on two
// triangles, lit by the tree's own law. The owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the
// darker foreground green". The general card (octahedral_impostor.gdshader, still the world stream's) lights a crown as one smooth surface;
// this one keeps what lib/crown_light asks of a leaf (where it stands in the crown, which way it faces, whether it is leaf or wood), so sun,
// shade, back light, snow, the clouds' shadow and each tree's own tint and size are the near tree's, and nothing changes at the 320 m line.
//
// The two pictures hold every value times the texel's cover (0 where the tree is not), so a blend or a smaller mip never takes in the empty
// ground's black (the far pictures went dark with distance): the root of the colour (linear, leaf and wood in their tints), cover; and the form:
// 0.5 + cover * (normal along the view's right / 2, along its up / 2), cover * leaf, 0.5 + cover * (depth - 0.5).
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;

#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/frost.gdshaderinc"
#include "res://shaders/lib/land_green.gdshaderinc"
#include "res://shaders/lib/crown_light.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform sampler2D card_colour : filter_linear_mipmap, repeat_disable;
uniform sampler2D card_form : filter_linear_mipmap, repeat_disable;
// leaves for a card that is blown up (krator/kimpostor.gd leaf_grain): r, g which way a clump of them looks, b how high it stands
uniform sampler2D card_grain : filter_linear_mipmap, repeat_enable;
uniform float grain_px = 0.0;                      // the pixels a view was painted with; 0: no grain
uniform float grain_m = 9.2;                       // the metres a side of the grain covers
uniform float grid_n = 8.0;                        // the views each way, over the upper half of the sky
uniform float bound_radius = 4.2;                  // the ball round the tree the views were painted in (the tree's own metres)
uniform vec3 bound_center = vec3(0.0, 3.6, 0.0);
uniform float alpha_test : hint_range(0.05, 0.85) = 0.45;
uniform float parallax_k : hint_range(0.0, 1.0) = 1.0;
uniform float soft_leaf : hint_range(0.0, 1.0) = 0.3;   // how far one texel's leaves, and its wood, face about their mean
uniform float soft_wood : hint_range(0.0, 1.0) = 0.45;
uniform float lean_back : hint_range(0.0, 1.0) = 0.3;    // the mean of ways that all look at the eye leans to the eye

// the near tree's own
uniform sampler2D random_gradient : source_color;
uniform float random_scale_power = 0.16;
uniform float leaf_roughness = 0.8;
uniform float leaf_specular = 1.0;
uniform float trunk_specular = 0.16;
// a palm's crown is a few fronds, half of them seen from below: lit here as one with a thousand leaves it was up to twice as bright as the plant itself
uniform float leaf_far = 1.0;

varying vec2 v_uv;                 // 0..1 over the card
varying flat vec4 v_cell;          // the view's cell in the eight by eight, and where between its corners the eye stands
varying flat vec3 v_eye;           // the way to the eye in the tree's own frame
varying flat vec3 v_rand;          // the tree's own tint
varying flat vec3 v_all;           // the mean colour of its leaves (linear)
varying flat mat3 v_turn;          // the tree's turn
varying flat vec4 v_seat;          // the ball's centre in the world, its radius there
varying vec3 v_crown;              // the point's place in the crown, turned to the world's axes
varying float v_leaf;
varying flat float v_own;          // the tree's own number, 0 to 1
varying float v_snow;
varying float v_spec;

// realistic_tree.gdshader's KRATOR 1, bit for bit: the same tree draws the same tint and size near and far
float random(vec2 p) {
	uvec2 q = uvec2(floor(p * 10.0) + 8388608.0);
	uint h = (q.x * 2654435761u) ^ (q.y * 2246822507u);
	h = h ^ (h >> 16u);
	h = h * 3266489909u;
	h = h ^ (h >> 13u);
	return float(h & 16777215u) / 16777216.0;
}

vec2 oct_hemi_encode(vec3 d) {
	vec3 n = d;
	n.y = max(n.y, 0.001);
	n /= (abs(n.x) + n.y + abs(n.z));
	return vec2(n.x + n.z, n.z - n.x) * 0.5 + vec2(0.5);
}

vec3 oct_hemi_decode(vec2 e01) {
	vec2 e = e01 * 2.0 - vec2(1.0);
	vec3 v = vec3(e.x - e.y, 0.0, e.x + e.y) * 0.5;
	v.y = max(0.0, 1.0 - abs(v.x) - abs(v.z));
	return normalize(v);
}

void oct_cell_basis(vec3 view_dir, out vec3 r_axis, out vec3 u_axis) {
	vec3 up_ref = abs(view_dir.y) < 0.985 ? vec3(0.0, 1.0, 0.0) : vec3(0.0, 0.0, -1.0);
	r_axis = normalize(cross(up_ref, view_dir));
	u_axis = normalize(cross(view_dir, r_axis));
}

void vertex() {
	float sc = max(length(MODEL_MATRIX[1].xyz), 1e-4);
	v_turn = mat3(MODEL_MATRIX) * (1.0 / sc);
	float r01 = random(MODEL_MATRIX[3].xz);
	v_rand = texture(random_gradient, vec2(r01, 0.5)).rgb;
	v_own = r01;
	float own = (r01 - 0.5) * random_scale_power + 1.0;    // the near tree grows about its foot by this
	vec3 center_w = (MODEL_MATRIX * vec4(bound_center * own, 1.0)).xyz;
	v_seat = vec4(center_w, bound_radius * sc * own);
	vec3 to_eye = CAMERA_POSITION_WORLD - center_w;
	float dist = length(to_eye);
	vec3 dir_w = IN_SHADOW_PASS ? normalize(INV_VIEW_MATRIX[2].xyz) : (dist > 1e-3 ? to_eye / dist : vec3(0.0, 0.0, 1.0));
	vec3 dir_loc = normalize(transpose(v_turn) * dir_w);
	dir_loc.y = max(dir_loc.y, 0.01);
	dir_loc = normalize(dir_loc);
	v_eye = dir_loc;

	float nm1 = max(grid_n - 1.0, 1.0);
	vec2 at = clamp(oct_hemi_encode(dir_loc), vec2(0.0), vec2(1.0)) * nm1;
	vec2 base = min(floor(at), vec2(nm1 - 1.0));
	vec2 f = clamp(at - base, vec2(0.0), vec2(1.0));
	v_cell = vec4(base, f);

	// the mean colour of the crown's leaves, by the nearest view (lib/land_green holds them by it): the view's own mean, its limbs taken out of it at a
	// bark's usual colour, and before the tree's own chance tint, as the near tree's is, so that a light one of its kind stays the lighter
	vec2 mid = (base + round(f) + vec2(0.5)) / grid_n;
	vec4 all = textureLod(card_colour, mid, 5.0);
	float leafy = clamp(textureLod(card_form, mid, 5.0).b / max(all.a, 1e-3), 0.3, 1.0);
	v_all = all.rgb / max(all.a, 1e-3);
	v_all = max((v_all - (1.0 - leafy) * vec3(0.45, 0.39, 0.32)) / leafy, v_all * 0.7);
	v_all *= v_all;

	vec3 r_loc, u_loc;
	oct_cell_basis(dir_loc, r_loc, u_loc);
	v_uv = UV;
	vec2 q = (UV - vec2(0.5)) * 2.0;
	vec3 wp = center_w + v_turn * (r_loc * q.x - u_loc * q.y) * v_seat.w;
	if (IN_SHADOW_PASS) {
		wp -= dir_w * (v_seat.w * 1.28);
	}
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(dir_w, 0.0)).xyz);
}

// one view of the tree at this place of the card: its colour and its form, and the point drawn there in the tree's own frame (the ball's
// radius long). What stands before or behind the ball's middle is met further along the eye's ray, so its picture is read shifted
void one_view(vec2 cell, vec2 uv, vec3 eye, vec3 cur_r, vec3 cur_u, out vec4 col, out vec4 form, out vec3 nrm, out vec3 place) {
	float inv_n = 1.0 / grid_n;
	vec3 d = oct_hemi_decode(cell / max(grid_n - 1.0, 1.0));
	vec3 r, u;
	oct_cell_basis(d, r, u);
	vec2 q = uv - vec2(0.5);
	vec3 p3 = cur_r * q.x - cur_u * q.y;
	vec2 at = vec2(dot(p3, r), -dot(p3, u)) + vec2(0.5);
	vec2 lo = vec2(0.012);
	vec2 hi = vec2(0.988);
	float dz = texture(card_form, (cell + clamp(at, lo, hi)) * inv_n).a - 0.5;
	// how far along the eye's ray the surface painted there lies (depth grows away from this view's own eye)
	float along = (-dz - dot(p3, d)) / max(dot(eye, d), 0.5) * parallax_k;
	vec2 t = clamp(at + vec2(dot(eye, r), -dot(eye, u)) * along, lo, hi);
	vec2 a_uv = (cell + t) * inv_n;
	col = texture(card_colour, a_uv);
	form = texture(card_form, a_uv);
	float cover = max(col.a, 1e-3);
	vec2 n2 = (form.rg * 2.0 - 1.0) / cover;
	float n3 = sqrt(max(0.0, 1.0 - min(dot(n2, n2), 1.0)));
	nrm = r * n2.x + u * n2.y + d * n3;
	float deep = (form.a - 0.5) / cover;
	place = r * (2.0 * t.x - 1.0) - u * (2.0 * t.y - 1.0) - d * (2.0 * deep);
}

void fragment() {
	vec3 cur_r, cur_u;
	oct_cell_basis(v_eye, cur_r, cur_u);
	vec4 c0, c1, c2, f0, f1, f2;
	vec3 n0, n1, n2, p0, p1, p2;
	// the three views nearest the eye's, by how near
	vec2 f = v_cell.zw;
	bool right = f.x >= f.y;
	vec3 near = right ? vec3(1.0 - f.x, f.x - f.y, f.y) : vec3(1.0 - f.y, f.y - f.x, f.x);
	one_view(v_cell.xy, v_uv, v_eye, cur_r, cur_u, c0, f0, n0, p0);
	one_view(v_cell.xy + (right ? vec2(1.0, 0.0) : vec2(0.0, 1.0)), v_uv, v_eye, cur_r, cur_u, c1, f1, n1, p1);
	one_view(v_cell.xy + vec2(1.0), v_uv, v_eye, cur_r, cur_u, c2, f2, n2, p2);
	vec3 w = near * vec3(c0.a, c1.a, c2.a);
	float cover = w.x + w.y + w.z;
	float inv = 1.0 / max(cover, 1e-3);
	v_leaf = clamp((f0.b * near.x + f1.b * near.y + f2.b * near.z) * inv, 0.0, 1.0);
	// THE LEAVES' GRAIN, where one of the card's pixels is spread over more than one of the screen's: it breaks the outline, opens a gap here and there
	// and gives the crown its lights and darks. A card seen at its own size, and wood, have none
	float much = IN_SHADOW_PASS ? 0.0 : (1.0 - smoothstep(0.45, 0.95, fwidth(v_uv.x) * grain_px)) * v_leaf * step(0.5, grain_px);
	vec3 grain = texture(card_grain, (v_uv - vec2(0.5)) * (2.0 / grain_m) * v_seat.w + v_own * vec2(7.0, 19.0)).rgb;
	ALPHA = cover + (grain.b - 0.47) * 1.25 * much;
	ALPHA_SCISSOR_THRESHOLD = alpha_test;
	if (!IN_SHADOW_PASS) {
		// each view's colour out of its root before they are mixed: bright limbs among dark leaves keep their light
		vec3 r0 = c0.rgb / max(c0.a, 1e-3);
		vec3 r1 = c1.rgb / max(c1.a, 1e-3);
		vec3 r2 = c2.rgb / max(c2.a, 1e-3);
		w *= inv;
		vec3 n_loc = n0 * w.x + n1 * w.y + n2 * w.z;
		// many leaves are one texel here, and the mean of ways that all look at the eye leans to the eye: lean it back
		n_loc = normalize(n_loc - v_eye * lean_back * dot(n_loc, v_eye) + v_eye * 1e-3);
		n_loc = normalize(n_loc + (cur_r * (grain.r * 2.0 - 1.0) - cur_u * (grain.g * 2.0 - 1.0)) * 0.9 * much);
		vec3 p_loc = p0 * w.x + p1 * w.y + p2 * w.z;
		vec3 n_w = v_turn * n_loc;
		vec3 wp = v_seat.xyz + v_turn * p_loc * v_seat.w;
		vec3 c = crown_place(p_loc * bound_radius + bound_center);
		v_crown = v_turn * c;
		k_sun_shade = klight_sun_crown(wp);

		vec3 lin = (r0 * r0 * w.x + r1 * r1 * w.y + r2 * r2 * w.z) * mix(vec3(1.0), v_rand, v_leaf);
		// (a texel is part leaf, part bark: of what is light in it the leaf's part is the larger, the paler the leaves; a ginkgo's unheld fourth was
		// as bright as all the rest)
		float dull = min(0.10 / max(dot(v_all, vec3(0.2126, 0.7152, 0.0722)), 1e-3), 1.0);
		lin = mix(lin, land_greened_in(lin, v_all), v_leaf / (v_leaf + (1.0 - v_leaf) * dull)) * (1.0 + (grain.b - 0.47) * 1.1 * much) * mix(1.0, leaf_far, v_leaf);
		float luma = dot(lin, vec3(0.2126, 0.7152, 0.0722));
		float bark_ao = clamp(mix(0.56, 1.0, smoothstep(0.03, 0.34, luma)), 0.45, 1.0);
		v_snow = frost_k(n_w, wp);
		ALBEDO = k_albedo(mix(lin, FROST_C, v_snow));
		NORMAL = normalize((VIEW_MATRIX * vec4(n_w, 0.0)).xyz);
		ROUGHNESS = mix(clamp(mix(0.90, 0.64, smoothstep(0.04, 0.42, luma)), 0.5, 1.0), leaf_roughness, v_leaf);
		v_spec = mix(trunk_specular, clamp(leaf_specular * 0.5, 0.0, 1.0), v_leaf);
		SPECULAR = v_spec;
		AO = mix(bark_ao, crown_sky(crown_heart(c)), v_leaf);
		AO_LIGHT_AFFECT = 0.52 * (1.0 - v_leaf);
	}
}

void light() {
	float att = LIGHT_IS_DIRECTIONAL ? ATTENUATION : 1.0;
	float open = LIGHT_IS_DIRECTIONAL ? k_sun_shade : ATTENUATION;
	vec3 to_light = (INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz;
	vec3 d = mix(crown_wood(NORMAL, VIEW, LIGHT, LIGHT_COLOR, att, open, crown_heart(v_crown), ROUGHNESS, soft_wood) * crown_inside(v_crown, to_light),
		crown_leaf(NORMAL, VIEW, LIGHT, LIGHT_COLOR, att, open, crown_through(v_crown, to_light), ALBEDO, 0.90, soft_leaf), v_leaf);
	DIFFUSE_LIGHT += mix(d, crown_snow(dot(NORMAL, LIGHT), LIGHT_COLOR, att, open), v_snow);
	SPECULAR_LIGHT += crown_shine(NORMAL, VIEW, LIGHT, LIGHT_COLOR, att * open, ROUGHNESS, v_spec);
}
