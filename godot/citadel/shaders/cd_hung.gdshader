shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// WHAT HANGS IN THE HALL OF SEALS: silk (kind 0), wax (1), parchment (2), gold (3). All of it hangs from the ceiling by a thread, so all of it moves as a
// thread does: not at all at its head, a finger's breadth at its end; and it goes aside for whoever walks through, from the ceiling to the head and from
// there straight down. A ribbon is a part one metre long, stretched by its instance; its seal and its letter are parts of their own with the same place
// (x, z) as the ribbon, and are moved by the same reckoning. cd_z_seals.gd keeps `top`, `who` and `eye`.
uniform int kind = 0;
uniform vec3 tint : source_color = vec3(0.62, 0.03, 0.05);
uniform float rough = 0.42;
uniform float vary = 0.22;
uniform float through = 0.55;
uniform float top = -1000.0;                        // the ceiling's height in the world
uniform vec3 who = vec3(0.0, -1000.0, 0.0);         // the head of whoever walks here, and the eye that looks on
uniform vec3 eye = vec3(0.0, -1000.0, 0.0);
varying float h;
varying float len;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
vec2 aside(vec2 a, vec3 p, float d, float s) {
	vec2 q = a - p.xz + 0.02 * vec2(s - 0.5, 0.31 - s);
	float r = length(q);
	float m = max(0.88 - r, 0.0);
	m *= smoothstep(0.0, 0.30, m);
	return q / max(r, 1e-3) * m * clamp(d / max(top - p.y, 0.6), 0.0, 1.0) * step(-900.0, p.y);
}
void vertex() {
	vec2 a = MODEL_MATRIX[3].xz;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float d = max(top - w.y, 0.0);
	h = h1(floor(a * 9.0 + 0.5));
	vec2 m = 0.0010 * d * d * vec2(sin(TIME * (0.42 + 0.22 * h) + a.x * 0.8 + a.y * 0.5 + h * 2.0), cos(TIME * (0.37 + 0.20 * h) + a.y * 0.7 - a.x * 0.3 + h * 3.0));
	m += aside(a, who, d, h) + aside(a, eye, d, h);
	VERTEX += inverse(mat3(MODEL_MATRIX)) * vec3(m.x, 0.0, m.y);
	len = length(MODEL_MATRIX[1].xyz);
}
void fragment() {
	vec3 c = tint * (1.0 + vary * (h - 0.5) * 2.0);
	SPECULAR = 0.4;
	ROUGHNESS = rough;
	if (kind == 0) {      // silk: a selvedge down each side, light through it
		float e = smoothstep(0.30, 0.47, abs(UV.x - 0.5));
		c *= mix(1.0, 0.62, e);
		RIM = 0.55;
		RIM_TINT = 0.75;
		BACKLIGHT = tint * through;
	} else if (kind == 1) {      // wax: a thumb has been over it
		float n = vn(UV * 46.0) + 0.5 * vn(UV * 110.0);
		ROUGHNESS = rough + 0.16 * n;
		c *= 0.86 + 0.16 * n;
		BACKLIGHT = tint * through * 0.4;
	} else if (kind == 2) {      // a letter: what it says is between two people
		vec2 p = UV;
		float row = p.y / 0.0105;
		float f = fract(row);
		float ink = smoothstep(0.34, 0.52, vn(vec2(p.x * 330.0, floor(row) * 7.3 + h * 40.0))) * smoothstep(0.24, 0.34, f) * (1.0 - smoothstep(0.62, 0.74, f));
		ink *= smoothstep(0.010, 0.014, p.x) * (1.0 - smoothstep(0.126, 0.132, p.x + 0.03 * h1(vec2(floor(row), h * 90.0))));
		float far = 1.0 - smoothstep(0.35, 0.9, fwidth(row));
		c = mix(c, vec3(0.05, 0.03, 0.03), ink * 0.85 * far + 0.12 * (1.0 - far));
		c *= 0.92 + 0.12 * vn(p * 70.0);
		BACKLIGHT = tint * through;
	} else {
		METALLIC = 0.96;
		c *= 0.9 + 0.2 * vn(UV * 60.0);
	}
	ALBEDO = c;
}
