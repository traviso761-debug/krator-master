shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A WINDOW OF PAPER (the House of Forms, 2026-12-28). Sheets pasted one over the edge of the next, here and there one that has been mended. Behind it is the sky, of which one
// sees more through the top than through the bottom and least along the edge; and when the sun stands where it can look in, as much of it as the depth of the wall lets by:
// then the window's own arch lies on its paper, askew, and goes across it with the hours.
// UV: metres from the window's middle, and (upwards, negative) from the floor. `open`: how wide it is, how high, how much of that is arch, where its sill is.
// `sun`: how far its light has gone sideways and down by the time it gets to the paper, and how strong it is (ls_z_school.gd, _suns).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec4 open = vec4(2.0, 3.0, 2.0, 0.5);
uniform vec3 sky = vec3(0.98, 0.955, 0.90);
uniform vec3 low = vec3(0.86, 0.73, 0.55);
uniform vec3 hot = vec3(1.0, 0.86, 0.62);
uniform float energy = 0.80;
uniform float up = 1.0;
uniform vec3 sun = vec3(0.3, 0.4, 0.0);

float h1(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float inside(vec2 q) {
	float hw = open.x * 0.5;
	float x = q.x / hw;
	float crown = (open.y - open.z * x * x - q.y) / sqrt(1.0 + pow(2.0 * open.z * x / hw, 2.0));
	return min(hw - abs(q.x), crown);
}

void fragment() {
	vec2 q = vec2(UV.x, -UV.y - open.w);
	vec2 w = fwidth(UV) + 1e-5;
	const vec2 sheet = vec2(0.66, 0.47);
	float col = floor(q.x / sheet.x + 0.5);
	vec2 g = vec2(q.x / sheet.x + 0.5, q.y / sheet.y + 0.37 * h1(vec2(col, 3.0)));
	vec2 cell = floor(g);
	vec2 f = (g - cell) * sheet;
	vec2 lap = (1.0 - smoothstep(vec2(0.018), vec2(0.018) + w, f)) * clamp(0.018 / w, vec2(0.0), vec2(1.0));
	float two = max(lap.x, lap.y);
	float own = h1(cell + open.xy);
	if (own > 0.86) {      // (a hole, and what was put over it)
		vec2 m = f - sheet * (0.3 + 0.4 * vec2(h1(cell + 1.7), h1(cell + 4.1)));
		float r = 0.035 + 0.05 * h1(cell + 9.3);
		two = max(two, (1.0 - smoothstep(r, r + w.x, max(abs(m.x) * 0.8, abs(m.y)))) * clamp(r / w.x, 0.0, 1.0) * 0.8);
	}
	vec3 t = texture(alb, UV / 0.8 + cell * 0.37).rgb;
	float l = dot(t, vec3(0.3333)) / mean_l;
	float v = clamp(q.y / open.y, 0.0, 1.0);
	vec3 L = mix(low, sky, smoothstep(0.0, 0.7, v)) * mix(0.50, 0.92, v);
	L *= 0.62 + 0.38 * smoothstep(0.0, 0.16 * open.x, inside(q));
	L += hot * sun.z * smoothstep(-0.022, 0.022, inside(q + sun.xy)) * 1.05;
	float fr = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 0.5);
	ALBEDO = vec3(0.64, 0.58, 0.47) * mix(0.6, 1.0, clamp(l, 0.0, 1.4)) * (1.0 - 0.10 * two);
	EMISSION = L * energy * up * (0.90 + 0.18 * own) * (1.0 - 0.24 * two) * mix(1.0, l, 0.55) * mix(0.62, 1.0, fr);
	ROUGHNESS = 0.75;
	SPECULAR = 0.25;
}
