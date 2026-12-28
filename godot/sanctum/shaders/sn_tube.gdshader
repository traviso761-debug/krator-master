shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PNEUMATIC MAIN: brushed brass, a glass length every few metres, and the petitions going by inside as sparks of lamp light. The
// glass is a dark hollow with a bright rim, not a pale pipe: what one sees is the edge of it, a line of the room on it, and the spark.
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

// (a main has a start of its own from sn_kit.tube; the drops over the desks are one mesh drawn sixteen times, and sixteen capsules fell in
// step: each copy starts as many whole glass lengths on as where it stands says)
varying flat float own;

float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void vertex() { own = every * floor(97.0 * h1(dot(MODEL_MATRIX[3].xyz, vec3(0.37, 0.11, 0.73)))); }

void fragment() {
	float s = own - UV.y;
	float m = mod(s, every);
	float w = fwidth(s) + 1e-4;
	float g = smoothstep(0.0, w, m - ring) * (1.0 - smoothstep(0.0, w, m - glass + ring));
	float collar = smoothstep(0.0, w, m + 1e-3) * (1.0 - smoothstep(0.0, w, m - ring)) + smoothstep(0.0, w, m - glass + ring) * (1.0 - smoothstep(0.0, w, m - glass));
	// (brushed, along the pipe, by somebody who does it every week: the sheet's own stains read as rust, and nothing rusts in this house)
	vec3 a = mix(textureLod(alb, vec2(0.5), 12.0).rgb, texture(alb, UV / tile).rgb, 0.22) * vec3(1.22, 1.24, 1.30);
	float br = h1(floor(UV.x * 900.0)) - 0.5;
	float bw = smoothstep(0.55, 0.12, fwidth(UV.x) * 900.0);
	a *= 1.0 + 0.10 * br * bw;
	float r = mix(0.36, texture(rgh, UV / tile).r, 0.25) + 0.06 * br * bw;
	float t = TIME * speed;
	float k = floor((s - t) / gap);
	float at = (s - t) - (k + 0.2 + 0.6 * h1(k)) * gap;
	float cap = smoothstep(0.34, 0.10, abs(at)) * step(0.35, h1(k + 7.0));
	float trail = exp(-max(-at, 0.0) * 1.1) * step(at, 0.0) * step(0.35, h1(k + 7.0)) * 0.10;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - nv, 2.6);
	float inner = smoothstep(0.34, 0.62, nv);          // (the way inside is narrower than the glass)
	ALBEDO = mix(a * mix(1.0, 0.62, collar), mix(vec3(0.030, 0.042, 0.038), vec3(0.006, 0.008, 0.007), inner), g);
	METALLIC = 1.0 - g;
	ROUGHNESS = mix(clamp(r * 0.72 + 0.04, 0.10, 1.0), 0.06, g);
	EMISSION = glow * energy * g * (cap * inner + trail * mix(0.5, 1.0, inner)) + vec3(0.62, 0.74, 0.66) * 0.030 * rim * g;
	SPECULAR = mix(0.6, 0.8, g);
}
