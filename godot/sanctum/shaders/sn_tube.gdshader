shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PNEUMATIC MAIN: burnished brass, a glass length every few metres, and the petitions going by inside as sparks of lamp light.
// UV from sn_kit.tube: y is metres along the pipe (falling), x metres round it.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.4;
uniform float every = 5.0;
uniform float glass = 0.9;
uniform float speed = 9.0;
uniform float gap = 23.0;
uniform float energy = 5.0;
uniform vec3 glow = vec3(1.0, 0.66, 0.30);
uniform float ring = 0.09;

float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void fragment() {
	float s = -UV.y;
	float m = mod(s, every);
	float w = fwidth(s) + 1e-4;
	float g = smoothstep(0.0, w, m - ring) * (1.0 - smoothstep(0.0, w, m - glass + ring));
	float collar = smoothstep(0.0, w, m + 1e-3) * (1.0 - smoothstep(0.0, w, m - ring)) + smoothstep(0.0, w, m - glass + ring) * (1.0 - smoothstep(0.0, w, m - glass));
	vec3 a = texture(alb, UV / tile).rgb;
	float r = texture(rgh, UV / tile).r;
	float t = TIME * speed;
	float k = floor((s - t) / gap);
	float at = (s - t) - (k + 0.2 + 0.6 * h1(k)) * gap;
	float cap = smoothstep(0.34, 0.10, abs(at)) * step(0.35, h1(k + 7.0));
	float trail = exp(-max(-at, 0.0) * 1.1) * step(at, 0.0) * step(0.35, h1(k + 7.0)) * 0.10;
	ALBEDO = mix(a * mix(1.0, 0.7, collar), vec3(0.03, 0.035, 0.03), g);
	METALLIC = 1.0 - g;
	ROUGHNESS = mix(clamp(r * 0.7, 0.08, 1.0), 0.05, g);
	EMISSION = glow * energy * g * (cap + trail) + glow * 0.05 * g;
	SPECULAR = 0.6;
}
