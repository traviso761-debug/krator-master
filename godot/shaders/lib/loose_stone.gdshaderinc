// THE LOOK OF A LOOSE STONE (data/hero/ground/rocks.bin's scanned shapes), one for those the near ground lays at a walker's feet
// (near/near_stone) and those the rock stream lays past them (near/field_stone), so the two cannot be told apart.
uniform sampler2D scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scan_n : filter_linear_mipmap_anisotropic, repeat_enable;

float ls_h(ivec2 i) {
	uint h = uint(i.x) * 1597334677u ^ uint(i.y) * 3812015801u;
	h = (h ^ (h >> 15u)) * 2246822519u;
	return float((h ^ (h >> 13u)) >> 8u) / 16777216.0;
}

float ls_vn(vec2 p) {
	vec2 f = fract(p);
	ivec2 i = ivec2(floor(p));
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ls_h(i), ls_h(i + ivec2(1, 0)), f.x), mix(ls_h(i + ivec2(0, 1)), ls_h(i + ivec2(1, 1)), f.x), f.y);
}

// its colour; n comes in as the shape's normal (world) and goes out with the scan's own bumps on it, open is how much light its place lets in.
// w: the pixel's place (world), rock and dust: its own colour and its soil's, id: a number of its own (0 to 1), over: how high over the
// ground this is, in stones
vec3 loose_stone(vec3 w, vec2 uv, vec3 rock, vec3 dust, float id, float over, inout vec3 n, out float open) {
	vec4 sc = texture(scan_c, uv);
	vec4 sn = texture(scan_n, uv);
	// (the shapes carry no tangents: the picture's own way round, from the pixel's neighbours)
	vec3 dxw = dFdx(w);
	vec3 dyw = dFdy(w);
	vec2 du = dFdx(uv);
	vec2 dv = dFdy(uv);
	vec3 pa = cross(dyw, n);
	vec3 pb = cross(n, dxw);
	float det = dot(dxw, pa);
	vec3 T = (pa * du.x + pb * dv.x) * sign(det);
	vec3 B = (pa * du.y + pb * dv.y) * sign(det);
	float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1.0e-20));
	vec2 t = sn.xy * 2.0 - 1.0;
	n = normalize(n + (T * t.x - B * t.y) * inv);
	float tone = dot(sc.rgb, vec3(0.333)) / 0.29;
	// (a scan of ten stones on one sheet has none of a stone's own grain at a step's distance, and they were of clay: lichen and dirt in blotches of
	// a fifth of the stone and in spots, and the grains themselves, each as long as it is wider than two pixels)
	float px = max(length(du), length(dv));
	float grain = (ls_vn(uv * 15.0 + id * 23.0) - 0.5) * (1.0 - smoothstep(0.25, 0.55, px * 15.0))
		+ (ls_vn(uv.yx * 47.0 + id * 31.0) - 0.5) * (1.0 - smoothstep(0.25, 0.55, px * 47.0))
		+ 0.8 * (ls_vn(uv * 139.0 + id * 17.0) - 0.5) * (1.0 - smoothstep(0.25, 0.55, px * 139.0));
	tone *= 1.0 + 0.75 * grain;
	float up = clamp(n.y, 0.0, 1.0);
	float low = smoothstep(-0.05, 0.50, over);
	// (no stone that has lain in the open is paler than weathered limestone: a piece of a white bed as it broke, lighter than snow, was a scrap of
	// paper on a desert's gravel)
	const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);
	float lies = max(dot(dust, LUMA), 0.001);
	float pale = max(dot(rock, LUMA), 0.001);
	rock *= min(1.0, 0.45 / pale);
	// (and in a dry land it wears the dust it lies in, of which one sees the more the paler the stone is; a meadow's dark soil the rain washes off)
	float coat = 0.28 * smoothstep(0.07, 0.13, lies) * smoothstep(1.5, 3.5, min(pale, 0.45) / lies);
	vec3 c = rock * (0.80 + 0.45 * fract(id * 17.3));
	c = mix(c, dust, min(0.30 + coat + 0.25 * up * up + 0.25 * (1.0 - low), 1.0));      // (dust on top, and more of it at the foot)
	c *= max(0.28 + 0.72 * tone, 0.12);
	open = mix(0.35, 1.0, low) * max(sn.a, 0.25);      // (never none: near/crag.gdshader says why)
	return c * mix(0.62, 1.0, low);
}
