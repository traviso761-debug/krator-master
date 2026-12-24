shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, ambient_light_disabled, depth_draw_never;
// THE UNDERSIDE OF THE CLOUD, seen from the gate: a lid of grey light, a paler place in it where the sun is behind the building, and
// slow folds. Drawn on a dome round the eye's court; it takes no fog, being what the fog is made of.
uniform vec3 low = vec3(0.30, 0.36, 0.43);          // at the horizon: the fog's own colour
uniform vec3 high = vec3(0.20, 0.245, 0.31);
uniform vec3 glow = vec3(0.62, 0.62, 0.58);
uniform vec3 sun = vec3(0.45, 0.30, -0.84);         // toward the sun
uniform float k = 1.0;
varying vec3 dir;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { dir = VERTEX; }
void fragment() {
	vec3 d = normalize(dir);
	float up = clamp(d.y, 0.0, 1.0);
	vec2 q = d.xz / (up + 0.16);
	float t = TIME * 0.006;
	float n = vn(vec3(q * 1.3 + vec2(t, 0.4 * t), t * 1.5)) * 0.55 + vn(vec3(q * 3.1 - vec2(t * 1.6, 0.0), t * 2.0 + 7.0)) * 0.3 + vn(vec3(q * 7.3 + vec2(0.0, t * 2.2), 3.0)) * 0.15;
	vec3 c = mix(low, high, pow(up, 0.55));
	float s = max(dot(d, normalize(sun)), 0.0);
	c += glow * (0.30 * pow(s, 5.0) + 0.45 * pow(s, 24.0));
	c *= mix(1.0, 0.72 + 0.56 * n, smoothstep(0.02, 0.30, up));
	ALBEDO = c * k;
}
