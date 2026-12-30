shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BLACK LACQUER CUT AT A SLANT: the two flanks of a groove as broad as a hand, in the panels of the ninth storey. The eight coats under the black lie open in it, each as
// thick as a coin; at the bottom is the wood. (The floor of this room is worn through them by feet, tools/make_coats.py; here somebody has done it with a knife, once.)
// The strips are laid with Kit.panel: UV.x a whole number a strip and 0..1 along it, UV.y 1 at the lip and 0 at the bottom.
uniform sampler2D lac_r : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 coat[8];                                // from under the black downward: white, violet, blue, turquoise, green, gold, saffron, crimson
uniform vec3 black = vec3(0.024, 0.022, 0.022);
uniform vec3 wood = vec3(0.090, 0.050, 0.028);
uniform float lip = 0.13;                            // how much of the slope the black takes
uniform float foot = 0.05;                           // ... and the wood

vec3 stuff(float i) { return i < 0.5 ? black : (i < 8.5 ? coat[int(i) - 1] : wood); }

void fragment() {
	float down = 1.0 - UV.y;
	float id = floor(UV.x);
	// laid on by hand, eight times over: no coat is as thick here as it is an arm further on
	float wav = texture(lac_r, vec2(UV.x * 0.9 + id * 0.37, down * 0.11 + id * 0.21)).r - 0.5;
	float d = down + wav * 0.045;
	float t = d < lip ? d / lip : (d > 1.0 - foot ? 9.0 + (d - 1.0 + foot) / foot : 1.0 + 8.0 * (d - lip) / (1.0 - lip - foot));
	float fw = max(fwidth(down) * 8.0 / (1.0 - lip - foot), 1e-3);
	// what of each coat lies in this pixel: from afar they run together into one dim warm line, and do not flicker
	float a = t - fw * 0.5;
	float b = t + fw * 0.5;
	vec3 col = vec3(0.0);
	float sum = 0.0;
	for (int i = 0; i < 10; i++) {
		float k = max(0.0, min(b, i == 9 ? 99.0 : float(i) + 1.0) - max(a, i == 0 ? -99.0 : float(i)));
		col += stuff(float(i)) * k;
		sum += k;
	}
	col /= max(sum, 1e-4);
	ALBEDO = col * (0.86 + 0.28 * texture(lac_r, vec2(UV.x * 2.3 + id * 0.61, down * 0.3)).r);
	ROUGHNESS = 0.26 + 0.20 * texture(lac_r, vec2(UV.x * 1.7, down * 0.4 + id * 0.13)).r;
	SPECULAR = 0.5;
}
