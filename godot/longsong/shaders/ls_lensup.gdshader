shader_type spatial;
render_mode cull_back, depth_draw_never, blend_mix, diffuse_burley, specular_schlick_ggx;
// THE SAME LENS FROM ABOVE: clear, its steps as hairs of light round a middle (world x, z); one looks through it at whatever is under it.
uniform vec2 mid = vec2(0.0, 92.0);
uniform float ring = 0.085;
uniform float up = 1.0;                  // how much of the day there is
uniform vec3 glint = vec3(1.0, 0.95, 0.85);
uniform float body = 0.10;
varying vec3 wp;
float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float r = length(wp.xz - mid);
	float w = fwidth(r) + 1e-5;
	float g = r / ring;
	float e = min(fract(g), 1.0 - fract(g)) * ring;
	float ln = (1.0 - smoothstep(0.003, 0.003 + w, e)) * clamp(0.010 / w, 0.0, 1.0);
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = vec3(0.12, 0.14, 0.14);
	EMISSION = glint * up * (ln * 0.55 * (0.5 + h1(floor(g + 0.5))) + 0.035);
	ALPHA = clamp(body + 0.55 * ln + 0.5 * pow(f, 3.0), 0.0, 0.9);
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
}
