shader_type spatial;
render_mode cull_back, unshaded;
// A LENS CUT IN STEPS, with the sun behind it: rings of prisms round a middle (world x, z). Each ring is brighter at its inner edge, and every ground step shows as a hair of dark.
uniform vec2 mid = vec2(0.0, 92.0);
uniform vec3 glow = vec3(1.0, 0.93, 0.80);
uniform float energy = 3.6;
uniform float up = 1.0;                  // how much of the day there is
uniform float ring = 0.085;
uniform vec3 night = vec3(0.020, 0.024, 0.030);
instance uniform float dim = 1.0;
varying vec3 wp;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 m = wp.xz - mid;
	float r = length(m);
	float w = fwidth(r) + 1e-5;
	float g = r / ring;
	float f = fract(g);
	float e = min(f, 1.0 - f) * ring;
	float ln = (1.0 - smoothstep(0.004, 0.004 + w, e)) * clamp(0.012 / w, 0.0, 1.0);
	float b = 1.12 - 0.42 * f;
	b = mix(b, 0.91, clamp(w / ring, 0.0, 1.0));
	b *= 0.92 + 0.16 * h1(floor(g));
	vec3 v = normalize(mat3(INV_VIEW_MATRIX) * VIEW);      // toward the eye
	float down = pow(clamp(abs(v.y), 0.0, 1.0), 0.8);      // (it sends its light one way)
	ALBEDO = glow * energy * dim * up * b * (1.0 - 0.75 * ln) * mix(0.25, 1.0, down) + night;
	FOG = vec4(0.0);
}
