shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// A MOUNTAIN CUT OUT OF BOARD AND PAINTED, one of a row that stand before each other: dark along its edge and paler the further down, as painters of holy
// pictures do them, so that the next one's edge stands out against it; line follows line under the edge, and the edge itself is gilt.
// UV.x: along (metres); UV.y: how far under the ridge.
uniform vec3 deep : source_color = vec3(0.05, 0.30, 0.24);
uniform vec3 pale : source_color = vec3(0.50, 0.74, 0.58);
uniform vec3 edge : source_color = vec3(1.0, 0.72, 0.30);
uniform float reach = 1.5;
uniform float snow = 0.0;              // how far down it is white
uniform float seed = 0.0;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float x = UV.x + seed * 7.0, y = UV.y;
	float wob = 0.10 * (vn(vec2(x * 1.3, y * 0.6)) - 0.5) + 0.04 * (vn(vec2(x * 4.7, y * 2.0)) - 0.5);
	float t = clamp((y + wob * smoothstep(0.02, 0.5, y)) / reach, 0.0, 1.0);
	vec3 c = mix(deep, pale, pow(t, 0.72));
	// line under line, further apart the lower
	float k = 7.5 * sqrt(t + 0.012);
	float w = fwidth(k);
	float band = smoothstep(0.80, 0.97, fract(k)) * (1.0 - smoothstep(0.35, 0.9, w));
	c = mix(c, mix(deep, pale, clamp(t - 0.22, 0.0, 1.0)) * 0.86, band * (1.0 - t) * 0.75);
	if (snow > 0.0) {
		float s = 1.0 - smoothstep(-0.03, 0.03, y - snow * (0.62 + 0.76 * vn(vec2(x * 3.1, 2.0 + seed))) - 0.16 * (vn(vec2(x * 9.0, y * 3.0)) - 0.5));
		c = mix(c, vec3(0.92, 0.91, 0.87) * (0.90 + 0.10 * smoothstep(0.0, snow, y)), s);
	}
	float rim = 1.0 - smoothstep(0.014, 0.017, y);
	c = mix(c, edge, rim);
	// it is board: where one meets the next, and the brush
	float seam = (1.0 - smoothstep(0.0010, 0.0026, 0.31 - abs(fract(x / 0.62) - 0.5) * 0.62)) * (1.0 - smoothstep(0.002, 0.012, fwidth(x)));
	c *= (0.93 + 0.11 * vn(vec2(x * 90.0, y * 9.0))) * (1.0 - 0.55 * seam);
	ALBEDO = c;
	METALLIC = rim * 0.95;
	ROUGHNESS = mix(0.62, 0.30, rim);
	SPECULAR = 0.35;
}
