// THE LOOK OF A LOOSE STONE (data/hero/ground/rocks.bin's scanned shapes), one for those the near ground lays at a walker's feet
// (near/near_stone) and those the rock stream lays past them (near/field_stone), so the two cannot be told apart.
uniform sampler2D scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scan_n : filter_linear_mipmap_anisotropic, repeat_enable;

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
	float up = clamp(n.y, 0.0, 1.0);
	float low = smoothstep(-0.05, 0.50, over);
	vec3 c = rock * (0.80 + 0.45 * fract(id * 17.3));
	c = mix(c, dust, 0.30 + 0.25 * up * up + 0.25 * (1.0 - low));      // (dust on top, and more of it at the foot)
	c *= 0.40 + 0.60 * tone;
	open = mix(0.35, 1.0, low) * sn.a;
	return c * mix(0.62, 1.0, low);
}
