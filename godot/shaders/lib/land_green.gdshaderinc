// THE LAND'S OWN GREEN. What grows in one light, one rain and one soil is of a piece: the trees of a dry hill are not the green of a lawn (the
// owner, 2026-12-25: "the medium distance plants here seem too pastel-colored and contrast with the darker foreground green"). The kit's leaves
// were each coloured by themselves, most of them some thirty degrees nearer pure green than the turf they stand in and half as deep again. So a
// leaf that is plainly green goes part of the way to the green of the grass where the eye stands; whatever is not green (a purple, an orange or a
// white crown, a blossom, straw, bark) is left as it is.
//
// And none is lit from within. A leaf gives back a tenth of the light that falls on it, a pale one a quarter; the kits' tints, made to be read on
// a page, run to eight tenths and past one, so in a mountain's shade, where the turf is dark, the rosettes and the maples behind them shone. A green
// or a yellow-green leaf comes to no more than LEAF_MOST of the grass's own lightness, softly from LEAF_FROM of it on: the pale ones stay the pale
// ones, the dark ones stay as they are. (Under the grass, not over it: leaves stand up to a low sun that the turf lies flat to, so at one lightness
// a crown is twice as bright as the meadow before it. Until 2026-12-26 they had up to 1.9 times the grass's, and the woods behind a meadow were lime.)
// And whatever its colour, a crown gives back no more than PALE_MOST of the light (2026-12-26): the white ones, tinted to nine tenths and more, burnt out
// to one flat shape in the sun, and the grade, which holds a frame down by its brightest hundredth, darkened the land round them for it. What is over
// PALE_FROM is pressed together under that, in its own hue: a white crown is the whitest thing in the wood still, with a lit side and a shaded one.
// A coloured one less again (2026-12-26): what makes a leaf orange or purple is that it swallows the rest of the light, and at a white crown's lightness the
// tone curve, which lets go of a colour as it nears white, washed the maples out to apricot and the violet trees to lilac. The strongest part of a
// plain colour comes to no more than HUED_MOST; a pale blossom, a pink or a cream, is a white with a breath of colour and stays one.
//
// Both hold the LEAVES, by their mean (`all`: the picture's own, some levels down), and a leaf keeps its own lights and darks against that. Asked of
// each texel by itself, as at first, the bright ones were all pressed onto one lightness: petals, veins and the gaps between leaves went, and a
// blossom or a willow stood there cut out of paper (2026-12-26).
//
// land_green is set as the walker goes (xanadu/xa_flora.gd, from krator/biome_lie.gd leaf_green): the grass's colour (linear), and in w how far
// a leaf goes to it. 0, as it is in every other scene and with --no-land-green: nothing changes.
#ifndef K_LAND_GREEN_INC
#define K_LAND_GREEN_INC

global uniform vec4 land_green;

// c: a leaf's colour, all: the mean of the leaves about it (both linear, and tinted alike)
vec3 land_greened_in(vec3 c, vec3 all) {
	const vec3 LUM = vec3(0.2126, 0.7152, 0.0722);
	const float LEAF_FROM = 0.35;
	const float LEAF_MOST = 0.90;
	const float PALE_FROM = 0.22;
	const float PALE_MOST = 0.40;
	const float HUED_MOST = 0.24;
	const float LEAF_KEEP = 0.8;         // how much of what a leaf has over that mean it keeps (a power)
	float g = max(c.g, 1e-4);
	float own = max(dot(land_green.rgb, LUM), 1e-4);
	float l = max(dot(c, LUM), 1e-4);
	// (never far under the leaf itself: some pictures are black where they are clear)
	float m = max(dot(all, LUM), 0.45 * l);
	float span = own * (LEAF_MOST - LEAF_FROM);
	float held = min(m, own * LEAF_FROM) + span * (1.0 - exp(-max(m - own * LEAF_FROM, 0.0) / span));
	// (a yellow-green one as much as a green one; not a yellow petal, nor what is nearly white)
	float leaf = smoothstep(-0.10, 0.10, (c.g - c.r) / g) * smoothstep(0.05, 0.30, (c.g - c.b) / g) * smoothstep(0.0, 0.2, land_green.w);
	float to = mix(m, held, leaf);
	vec3 of = max(max(all, 0.45 * c), vec3(1e-4));
	float top = max(max(of.r, of.g), of.b);
	float hued = smoothstep(0.35, 0.75, 1.0 - min(min(of.r, of.g), of.b) / top);
	float most = mix(PALE_MOST, HUED_MOST * dot(of, LUM) / top, hued);
	float from = most * (PALE_FROM / PALE_MOST);
	float pale = min(to, from) + (most - from) * (1.0 - exp(-max(to - from, 0.0) / (most - from)));
	to = mix(to, pale, smoothstep(0.0, 0.2, land_green.w));
	to *= l > m ? mix(l / m, pow(l / m, LEAF_KEEP), smoothstep(0.0, 0.2, land_green.w)) : l / m;
	return mix(c * (to / l), land_green.rgb * (to / own), smoothstep(0.02, 0.30, (c.g - max(c.r, c.b)) / g) * land_green.w);
}

// one colour for the whole leaf (a vertex's)
vec3 land_greened(vec3 c) {
	return land_greened_in(c, c);
}

#endif
