shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// COPPER THAT LIES OUT OF DOORS AND IS LAIN UPON. It was beaten out in sheets, folded one into the next: along both edges and in the seams the rain has turned it green;
// where feet go it has browned; and down the middle, over the hot pipe, thirteen cats a day keep it bright. The strip runs along the part's own z: `mid` is its middle,
// `wide` half of its breadth, and the first seam lies at `from`.
uniform float mid = 38.0;
uniform float wide = 0.35;
uniform float from = 24.45;
uniform float sheet = 1.87;
varying vec3 p;
varying vec3 n;
float h1(vec2 q) { q = fract(mod(q, 4096.0) * vec2(0.1031, 0.1030)); q += dot(q, q.yx + 33.33); return fract((q.x + q.y) * q.x * 43.7); }
float vn(vec2 q) {
	vec2 i = floor(q);
	vec2 f = q - i;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), u.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 q) { return vn(q) * 0.52 + vn(q * 2.07 + 13.1) * 0.30 + vn(q * 4.21 + 5.7) * 0.18; }
void vertex() {
	p = VERTEX;
	n = NORMAL;
}
void fragment() {
	float x = (p.x - mid) / wide;
	float s = (p.z - from) / sheet;
	float id = floor(s);
	float r = h1(vec2(id + 40.0, 3.0));
	float seam = min(fract(s), 1.0 - fract(s)) * sheet;
	float fw = max(fwidth(p.x), fwidth(p.z));
	float a = fbm(p.xz * vec2(9.0, 4.0));
	float b = mix(fbm(p.xz * 38.0 + 7.0), 0.5, smoothstep(0.006, 0.030, fw));
	float green = smoothstep(0.50, 0.94, abs(x) + (a - 0.5) * 0.85 + (r - 0.5) * 0.24);
	green = max(green, (1.0 - smoothstep(0.012, 0.055 + 0.13 * a, seam)) * 0.95);
	green *= smoothstep(0.30, 0.62, b * 0.55 + green * 0.55);
	float bright = (1.0 - smoothstep(0.20, 0.70, abs(x) + (a - 0.5) * 0.7)) * mix(0.35, 1.0, smoothstep(0.30, 0.62, fbm(vec2(p.x * 2.6, p.z * 1.1) + 11.0)));
	vec3 copper = vec3(0.830, 0.395, 0.245) * mix(0.84, 1.08, r);
	vec3 brown = mix(vec3(0.150, 0.064, 0.038), vec3(0.270, 0.115, 0.066), b);
	vec3 verd = mix(vec3(0.045, 0.215, 0.180), vec3(0.210, 0.445, 0.365), b);
	ALBEDO = mix(mix(brown, copper, bright), verd, green);
	METALLIC = mix(mix(0.70, 1.0, bright), 0.0, green);
	ROUGHNESS = mix(mix(0.52, 0.27, bright) + 0.10 * (b - 0.5), 0.90, green);
	SPECULAR = 0.4;
	if (n.y > 0.5) {                                                                     // (it was beaten by hand, and has been stood on since)
		const float E1 = 0.02;
		vec2 q = p.xz * 5.5 + id * 3.7;
		float h0 = vn(q);
		vec2 d = vec2(vn(q + vec2(E1 * 5.5, 0.0)) - h0, vn(q + vec2(0.0, E1 * 5.5)) - h0) / E1 * 0.0040;
		vec2 q2 = p.xz * 23.0;
		float h2 = vn(q2);
		d += vec2(vn(q2 + vec2(0.23, 0.0)) - h2, vn(q2 + vec2(0.0, 0.23)) - h2) / 0.01 * 0.0006 * (1.0 - smoothstep(0.01, 0.04, fw));
		NORMAL = normalize((VIEW_MATRIX * (MODEL_MATRIX * vec4(normalize(vec3(-d.x, 1.0, -d.y)), 0.0))).xyz);
	}
}
