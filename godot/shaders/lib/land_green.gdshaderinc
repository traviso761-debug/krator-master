// THE LAND'S OWN GREEN. What grows in one light, one rain and one soil is of a piece: the trees of a dry hill are not the green of a lawn (the
// owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the darker foreground green"). The kit's leaves
// were each coloured by themselves, most of them some thirty degrees nearer pure green than the turf they stand in and half as deep again. So a
// leaf that is plainly green goes part of the way to the green of the grass where the eye stands; whatever is not green (a purple, an orange or a
// white crown, a blossom, straw, bark) is left as it is.
//
// And none is lit from within. A leaf gives back a tenth of the light that falls on it, a pale one a quarter; the kits' tints, made to be read on
// a page, run to eight tenths and past one, so in a mountain's shade, where the turf is dark, the rosettes and the maples behind them shone. What a
// green or a yellow-green leaf has over the grass's own lightness is held under LEAF_MOST times it, softly: the pale ones stay the pale ones.
// And whatever its colour, a crown gives back no more than PALE_MOST of the light (2026-12-26): the white ones, tinted to nine tenths and more, burnt out
// to one flat shape in the sun, and the grade, which holds a frame down by its brightest hundredth, darkened the land round them for it. What is over
// PALE_FROM is pressed together under that, in its own hue: a white crown is the whitest thing in the wood still, with a lit side and a shaded one.
//
// land_green is set as the walker goes (xanadu/xa_flora.gd, from krator/biome_lie.gd leaf_green): the grass's colour (linear), and in w how far
// a leaf goes to it. 0, as it is in every other scene and with --no-land-green: nothing changes.
#ifndef K_LAND_GREEN_INC
#define K_LAND_GREEN_INC

global uniform vec4 land_green;

// c: a leaf's colour (linear)
vec3 land_greened(vec3 c) {
	const vec3 LUM = vec3(0.2126, 0.7152, 0.0722);
	const float LEAF_MOST = 1.9;
	const float PALE_FROM = 0.24;
	const float PALE_MOST = 0.50;
	float g = max(c.g, 1e-4);
	float own = max(dot(land_green.rgb, LUM), 1e-4);
	float l = dot(c, LUM);
	float over = max(l - own, 0.0) / (own * (LEAF_MOST - 1.0));
	float held = min(l, own) + own * (LEAF_MOST - 1.0) * over / (1.0 + over);
	// (a yellow-green one as much as a green one; not a yellow petal, nor what is nearly white)
	float leaf = smoothstep(-0.10, 0.10, (c.g - c.r) / g) * smoothstep(0.05, 0.30, (c.g - c.b) / g) * smoothstep(0.0, 0.2, land_green.w);
	float to = mix(l, held, leaf);
	float pale = min(to, PALE_FROM) + (PALE_MOST - PALE_FROM) * (1.0 - exp(-max(to - PALE_FROM, 0.0) / (PALE_MOST - PALE_FROM)));
	to = mix(to, pale, smoothstep(0.0, 0.2, land_green.w));
	return mix(c * (to / max(l, 1e-4)), land_green.rgb * (to / own), smoothstep(0.02, 0.30, (c.g - max(c.r, c.b)) / g) * land_green.w);
}

#endif
