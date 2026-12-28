shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A MOTH'S WING WITH AN EYE ON EVERY SCALE (LS-004). UV: across the wing from its root to its tip, and from its front edge to its back, in metres. The eyes are a
// moth's: rings of brown and grey and one thin pale one, and none of them looks at anybody.
uniform float energy = 0.0;
uniform vec2 size = vec2(2.6, 1.9);
uniform vec3 big = vec3(1.5, 0.95, 0.30);      // the one everybody describes: where, how large
varying vec2 uv;
float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
vec3 eye(float r, vec3 under, float t) {      // r: 1 at its rim
	vec3 c = under;
	c = mix(c, vec3(0.075, 0.040, 0.026), 1.0 - smoothstep(0.90, 1.0, r));
	c = mix(c, mix(vec3(0.46, 0.31, 0.17), vec3(0.36, 0.15, 0.09), t), 1.0 - smoothstep(0.72, 0.80, r));
	c = mix(c, vec3(0.72, 0.65, 0.52), (1.0 - smoothstep(0.56, 0.60, r)));
	c = mix(c, vec3(0.020, 0.014, 0.014), 1.0 - smoothstep(0.47, 0.52, r));
	return c;
}
void vertex() { uv = UV; }
void fragment() {
	vec2 p = uv;
	float w = length(fwidth(p));
	// the wing's own colours: bars that follow its edge
	float e = p.y / size.y + 0.10 * vn(p * 3.0);
	vec3 c = mix(vec3(0.20, 0.155, 0.125), vec3(0.42, 0.35, 0.28), vn(p * vec2(1.6, 9.0)));
	c = mix(c, vec3(0.11, 0.070, 0.060), smoothstep(0.05, 0.0, abs(e - 0.30)) + smoothstep(0.03, 0.0, abs(e - 0.66)));
	c = mix(c, vec3(0.52, 0.40, 0.27), smoothstep(0.07, 0.0, abs(e - 0.86)));
	float vein = abs(fract(atan(p.y + 0.12, p.x + 0.25) * 5.2) - 0.5);
	c *= 1.0 - 0.35 * smoothstep(0.42, 0.49, vein);
	// the scales, row over row like slates, larger toward the edge
	float s = mix(0.085, 0.165, smoothstep(0.0, size.x, p.x));
	vec2 g = p / vec2(s, s * 0.86);
	g.x += 0.5 * mod(floor(g.y), 2.0);
	vec2 id = floor(g);
	vec2 f = fract(g) - vec2(0.5, 0.55);
	float r = length(f * vec2(1.0, 0.9)) / 0.44;
	float far = smoothstep(0.02, 0.09, w);
	vec3 sc = eye(r / (0.82 + 0.18 * h1(id)), c * (0.80 + 0.4 * h1(id + 3.0)), h1(id + 7.0));
	c = mix(mix(c, sc, 0.86), c * 0.86, far);
	float br = length(p - big.xy) / big.z;
	if (br < 1.0) {
		c = mix(c, eye(br, c, 0.3), 0.92);
	}
	ALBEDO = c;
	ROUGHNESS = 0.62;
	SPECULAR = 0.45;
	SSS_STRENGTH = 0.0;
	BACKLIGHT = c * 0.7;
	EMISSION = c * energy;
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
}
