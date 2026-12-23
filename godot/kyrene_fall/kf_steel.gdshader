shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Kyrene's steel at every range: rust in patches from 400 m down to 1 m, rain streaks, rust-through holes in thin plate.
// COLOR.b: a house wall. COLOR.r: 1 thin plate (may hold holes), 0.4 plate too small to, 0 a frame. Close up: the library's surfaces (tools/textures.py). COLOR.g: soil lying on it. COLOR.a 0: a floor indoors. Krator's curve and haze as kf_ground.
// The palette is shaders/rusted_hulk_pbr.gdshader's, whose patches (4.5 m and down) go flat at these ranges.
uniform float haze = 75000.0;
uniform vec3 haze_col = vec3(0.60, 0.67, 0.72);
varying vec3 wp;
varying vec3 wn;
varying flat vec3 eye;
varying flat float own;                                                       // each piece's own shade of rust
uniform sampler2D plate_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plate_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paint_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D paint_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rust_n : filter_linear_mipmap_anisotropic, repeat_enable;

float h31(vec3 p) {
	vec3 q = fract(mod(p, 4096.0) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yxz + 33.33);
	return fract((q.x + q.y) * q.z);
}
float n3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h31(i), h31(i + vec3(1, 0, 0)), u.x), mix(h31(i + vec3(0, 1, 0)), h31(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(h31(i + vec3(0, 0, 1)), h31(i + vec3(1, 0, 1)), u.x), mix(h31(i + vec3(0, 1, 1)), h31(i + vec3(1, 1, 1)), u.x), u.y), u.z);
}
vec3 tri3(sampler2D t, vec3 p, vec3 w) {
	return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z;
}
// the relief of a tangent-space map laid on three sides, as a push on the world normal
vec3 tri_push(sampler2D t, vec3 p, vec3 w) {
	vec2 x = texture(t, p.zy).rg * 2.0 - 1.0;
	vec2 y = texture(t, p.xz).rg * 2.0 - 1.0;
	vec2 z = texture(t, p.xy).rg * 2.0 - 1.0;
	return vec3(0.0, x.y, x.x) * w.x + vec3(y.x, 0.0, y.y) * w.y + vec3(z.x, z.y, 0.0) * w.z;
}
void vertex() {
	own = h31(floor(MODEL_MATRIX[3].xyz * 4.0));
	vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.0);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	wp = w.xyz;
	eye = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;                                     // the player's eye in the shadow passes too
	vec2 d = w.xz - eye.xz;
	w.y -= dot(d, d) / 9600000.0;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * w;
	VERTEX = (inverse(MODEL_MATRIX) * w).xyz;
}
void fragment() {
	float dist = distance(wp, eye);
	float big = n3(wp / 210.0) * 0.6 + n3(wp / 71.0 + 7.0) * 0.4;
	float mid = n3(wp / 19.0 + 3.0);
	float fine = mix(n3(wp / 1.3), 0.5, smoothstep(300.0, 2500.0, dist));
	float grit = mix(n3(wp * 9.0), 0.5, smoothstep(12.0, 90.0, dist));
	float streak = n3(vec3(wp.x / 7.0, wp.y / 95.0, wp.z / 7.0));
	if (COLOR.r > 0.5) {                                                       // small holes near, only the big ones far off, where small ones would speckle
		float far = smoothstep(700.0, 3500.0, dist);
		float small = n3(wp / 13.0 + 31.0) * 0.72 + n3(wp / 4.1) * 0.28;
		float large = n3(wp / 88.0 + 11.0) * 0.8 + mid * 0.2;
		if (small - 0.4 * far > 0.735 - 0.09 * big || large > 0.76) discard;
	}
	float red = smoothstep(0.30, 0.72, big * 0.62 + mid * 0.28 + streak * 0.16);
	vec3 c = mix(vec3(0.105, 0.050, 0.031), vec3(0.235, 0.105, 0.052), smoothstep(0.25, 0.75, streak * 0.6 + fine * 0.4));
	vec3 r = mix(vec3(0.205, 0.070, 0.036), vec3(0.310, 0.122, 0.058), smoothstep(0.45, 0.85, mid * 0.6 + fine * 0.4));
	c = mix(c, r, red * 0.85);
	// a few scabs of the old white enamel, only on plate
	float paint = COLOR.r * smoothstep(0.70, 0.78, n3(wp / 47.0 + 90.0) * 0.7 + n3(wp / 8.0) * 0.3);
	c = mix(c, vec3(0.42, 0.385, 0.33), paint * 0.75);
	c *= 0.62 + 0.52 * (fine * 0.55 + grit * 0.45);
	vec3 n = normalize(wn);
	n *= dot(n, eye - wp) < 0.0 ? -1.0 : 1.0;                                   // plate shows the side that is looked at
	// the library's surfaces, by their light and dark, so the colour above still rules from afar
	vec3 push = vec3(0.0);
	float close = 1.0 - smoothstep(60.0, 260.0, dist);
	if (close > 0.0) {
		vec3 tw = pow(abs(n), vec3(4.0));
		tw /= tw.x + tw.y + tw.z;
		float sheet = step(0.2, COLOR.r);
		float flake = sheet * smoothstep(0.52, 0.62, n3(wp / 6.0 + own * 40.0) * 0.6 + own * 0.45);
		vec3 q = wp / 2.6;
		vec3 a = tri3(rust_a, q, tw) / 0.272;
		vec3 g = tri_push(rust_n, q, tw);
		if (sheet > 0.5) {
			a = mix(tri3(plate_a, q * 0.8, tw) / vec3(0.177, 0.076, 0.043), tri3(paint_a, q, tw) / vec3(0.110, 0.055, 0.034), flake);
			g = mix(tri_push(plate_n, q * 0.8, tw), tri_push(paint_n, q, tw), flake);
		}
		c *= mix(vec3(1.0), clamp(a, 0.2, 2.2), close * 0.85 * (1.0 - COLOR.b));
		push = g * close * (1.0 - 0.6 * COLOR.b);
	}
	c *= mix(vec3(0.50, 0.52, 0.58), vec3(1.12, 1.06, 1.02), own);
	float dust = smoothstep(0.55, 0.95, n.y) * smoothstep(0.30, 0.60, mid * 0.5 + big * 0.5);
	if (COLOR.a < 0.5) dust = smoothstep(0.55, 0.95, n.y) * (0.12 + 0.85 * smoothstep(0.52, 0.74, n3(wp / 3.7 + 17.0) * 0.6 + n3(wp / 1.1) * 0.25 + grit * 0.15));      // indoors: in patches a stride or two across
	c = mix(c, vec3(0.37, 0.33, 0.27) * (0.65 + 0.6 * n3(wp / 5.0)), COLOR.b);     // COLOR.b: plaster and concrete, not steel
	c = mix(c, vec3(0.44, 0.30, 0.205), clamp(dust * mix(0.35, 0.8, step(0.5, COLOR.r)) + COLOR.g * step(-0.3, n.y), 0.0, 1.0));
	float t = exp(-dist / haze);
	ALBEDO = c * t;
	EMISSION = haze_col * (1.0 - t);
	NORMAL = normalize((VIEW_MATRIX * vec4(n + push + (vec3(mid, fine, streak) - 0.5) * 0.35, 0.0)).xyz);
	ROUGHNESS = 0.9;
	SPECULAR = 0.15 * t;
}
