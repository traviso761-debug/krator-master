// THE LIGHT ON A TREE'S CROWN, one law for the grown trees (realistic_tree.gdshader) and for the flat cards they turn into past 320 m
// (tree_card.gdshader), so a tree keeps its colour when it changes (the owner, 2026-12-25: "the medium distance plants here seem too
// pastel-colored and contrast with the darker foreground green").
//
// What was wrong with the page's leaf light as it stood in the open world (all of it still there behind old_crown_light, the run's
// --old-crown-light):
//  1. it SET the leaf's light instead of adding to it, so only the last lamp counted: the sky (krator/sky.gd) keeps the giant's lamp in the scene
//     all day at no strength, after the sun, and every leaf of every grown tree stood in the sky's shade alone by day;
//  2. its light gradient ("dark inside the crown, warm at its rim") was read the wrong way round: dark on the sun's side, bright at the heart;
//  3. it left out the 1 / PI the engine's lamps are made for, so a leaf that did get the sun gave back three times what fell on it.
//
// The law: a crown is a body of leaves of one thickness. A light thins on its way in, so the side toward it is bright, the heart dim and the far
// side dark, near the eye (with the leaves' own cast shadows) and far (past the shadows' reach) alike; a leaf is bright face on, and glows in its
// own colour, deeper, with the light behind it; the sky's light thins toward the heart too.
#ifndef K_CROWN_LIGHT_INC
#define K_CROWN_LIGHT_INC

group_uniforms leaf_scattering;

uniform sampler2D light_gradient : repeat_disable;

// the crown's measure: a point p of the tree stands at (p * scale + offset) / factor of it, 0 its heart, 1 long its rim
uniform float distance_from_center_factor = 1.0;
uniform vec3 distance_from_center_factor_offset = vec3(0.0);
uniform vec3 distance_from_center_factor_scale = vec3(1.0);

uniform float directional_shadows_power : hint_range(0.0, 1.0, 0.01) = 0.15;
uniform float edge_scattering_power = 1.1;
uniform float edge_scattering_minimum_power = 0.15;
uniform float distance_from_center_power = 1.4;
uniform float back_scattering_minimum_power = 0.25;
uniform float back_scattering_power = 0.6;
uniform float back_scattering_curve = 7.0;
uniform vec3 leaf_center_position = vec3(0.0);
uniform float scattering_exposure = 1.0;
uniform vec3 scatter_tint : source_color = vec3(1.0);
// KRATOR 2: the sky's light on a leaf
uniform float ambient_k : hint_range(0.0, 1.0, 0.01) = 0.55;
// how thick a crown is with leaves: what a light loses from the rim to the heart (in e-folds)
uniform float crown_thick = 1.6;
uniform bool old_crown_light = false;

group_uniforms;

// the leaf's strength: with a green leaf's presets (scattering_exposure 1.65) a crown in the sun gives back as much as the kit's own foliage of
// the same leaf (tests/lplant/far_card_look.gd measures both)
const float CROWN_LEAF_K = 0.40;

// a point of the tree in its crown's measure
vec3 crown_place(vec3 p) {
	return (p * distance_from_center_factor_scale + distance_from_center_factor_offset) / distance_from_center_factor;
}

// 1 at the crown's heart, 0 from its rim out
float crown_heart(vec3 c) {
	return 1.0 - clamp(length(c), 0.0, 1.0);
}

// how much of a light comes through the crown to the leaf at c, 0 to 1. c and the way to the light l in the same axes (the crown is as wide one
// way as the other, so the tree's turn about its foot does not matter)
float crown_through(vec3 c, vec3 l) {
	vec3 d = l * distance_from_center_factor_scale;
	float a = max(dot(d, d), 1e-4);
	float b = dot(c, d);
	float k = 1.0 - min(dot(c, c), 1.0);
	return exp(-crown_thick * (sqrt(b * b + a * k) - b) / a);
}

// ... and to the wood in it. The cast shadows end at 320 m, and past them a stem stood sunlit at the heart of its own dark crown (a spruce's was one
// light line up the middle of it, 2026-12-26). A bole that stands clear of the crown, or whose way to the light misses it, has all of the light
float crown_inside(vec3 c, vec3 l) {
	vec3 d = l * distance_from_center_factor_scale;
	float a = max(dot(d, d), 1e-4);
	float b = dot(c, d);
	float k = 1.0 - dot(c, c);
	float q = sqrt(max(b * b + a * k, 0.0));
	return max(exp(-crown_thick * (k > 0.0 ? q - b : (b < 0.0 ? 2.0 * q : 0.0)) / a), 0.15);
}

// the share of the sky's light that reaches a leaf
float crown_sky(float heart) {
	return clamp(ambient_k * mix(1.30, 0.50, heart), 0.0, 1.0);
}

// how much of a light falls on a face (x the way it faces, by the light: n . l). soft: how far the faces of one far texel lie about their mean
// (0: one face; the mean of many never turns wholly away)
float crown_face(float x, float soft) {
	return soft > 0.0 ? 0.5 * (x + sqrt(x * x + soft * soft)) : max(x, 0.0);
}

// ONE LIGHT ON A LEAF, to be ADDED to the others: n toward the eye's side of the leaf, own the leaf's colour (linear), flutter its thinness
// (COLOR.g), through what crown_through gives. lc the engine's lamp colour (its strength times PI). att the shadow cast there, open what the land,
// the clouds or a lamp's distance leave of the light: a crown's own shade keeps some of the sun, which comes in from leaf to leaf, but under a
// mountain's shadow there is none to come in (2026-12-26: whole woods stood sunlit on the dark floor of a valley)
vec3 crown_leaf(vec3 n, vec3 v, vec3 l, vec3 lc, float att, float open, float through, vec3 own, float flutter, float soft) {
	float ndl = dot(n, l);
	// the crown's own shade by its shape, or the shadow that is cast there: whichever is the darker, never the two together (they are the same leaves)
	vec3 shade = texture(light_gradient, vec2(through, 0.5)).rgb;
	shade *= min(1.0, clamp(att, directional_shadows_power, 1.0) / max(shade.g, 1e-3));
	float face = mix(edge_scattering_minimum_power, 1.0, crown_face(ndl, soft)) * edge_scattering_power;
	// lit from behind: the leaf's own hue, deeper; most of all looking into the light
	float ahead = clamp(-dot(v, l) * (1.0 + back_scattering_curve) - back_scattering_curve, back_scattering_minimum_power, 1.0);
	vec3 deep = sqrt(own / max(max(own.r, max(own.g, own.b)), 1e-3));
	vec3 glow = deep * (crown_face(-ndl, soft) * flutter * back_scattering_power * 2.0 * mix(0.6, 1.6, ahead));
	return lc * ((1.0 / PI) * distance_from_center_power * scattering_exposure * CROWN_LEAF_K * open) * shade * (vec3(face) + glow);
}

// one light on the wood under the crown (Burley, as bark.gdshader / lib/klight have it)
vec3 crown_wood(vec3 n, vec3 v, vec3 l, vec3 lc, float att, float open, float heart, float rough, float soft) {
	float cNdotL = min(crown_face(dot(n, l), soft), 1.0);
	float cNdotV = max(dot(n, v), 1e-4);
	float cLdotH = clamp(dot(l, normalize(v + l)), 0.0, 1.0);
	float fd90_m1 = 2.0 * cLdotH * cLdotH * rough - 0.5;
	float mv = 1.0 - cNdotV;
	float ml = 1.0 - cNdotL;
	float FdV = 1.0 + fd90_m1 * mv * mv * mv * mv * mv;
	float FdL = 1.0 + fd90_m1 * ml * ml * ml * ml * ml;
	float crown_sh = mix(0.80, 1.0, clamp(heart * 0.55 + 0.45, 0.0, 1.0));
	return lc * ((1.0 / PI) * FdV * FdL * cNdotL * clamp(att, 0.08, 1.0) * open * crown_sh);
}

// one light on the snow that lies on either
vec3 crown_snow(float ndl, vec3 lc, float att, float open) {
	return lc * ((1.0 / PI) * (clamp(ndl, 0.0, 1.0) * 0.85 + 0.15) * clamp(att, 0.15, 1.0) * open);
}

// one light's shine on either (GGX; f0 from the surface's own SPECULAR, which light() cannot read)
vec3 crown_shine(vec3 n, vec3 v, vec3 l, vec3 lc, float att, float rough, float spec) {
	vec3 h = normalize(v + l);
	float ndl = max(dot(n, l), 0.0);
	float ndv = max(dot(n, v), 1e-4);
	float ndh = max(dot(n, h), 0.0);
	float ldh = max(dot(l, h), 0.0);
	float al = rough * rough;
	float al2 = al * al;
	float dd = 1.0 + (al2 - 1.0) * ndh * ndh;
	float D = al2 / (PI * dd * dd);
	float G = 0.5 / max(mix(2.0 * ndl * ndv, ndl + ndv, al), 1e-4);
	float f0 = 0.16 * spec * spec;
	float m = 1.0 - ldh;
	float F = f0 + (clamp(50.0 * f0, 0.0, 1.0) - f0) * m * m * m * m * m;
	return lc * (max(ndl * D * G * F, 0.0) * att);
}

#endif
