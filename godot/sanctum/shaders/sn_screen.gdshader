shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PAPER SCREEN with a lamp behind it, and whoever is at home: the shadow of somebody in a robe, the softer the farther he is from the paper.
// One material does a whole storey: which window this is comes from the way its wall faces and from the bay it is in (UV in metres along the
// wall and minus the height: sn_kit.gd, wall, "metres"). Nothing moves in vertex(), so no lamp redraws its shadows for it.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 glow = vec3(1.0, 0.76, 0.48);
uniform float energy = 1.0;
uniform float lit = 0.72;            // the share of them where somebody is in
uniform float foot = 0.0;            // the floor's height
uniform float pitch = 4.0;           // from bay to bay
uniform float tile = 0.9;
varying flat float side;

float h1(float n) { return fract(sin(n * 91.3458 + 1.7) * 47453.5453); }

void vertex() {
	vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
	side = mod(floor(fract(atan(n.z, n.x) / 6.2831853 + 1.0) * 6.0 + 0.25), 6.0);
}

// how much of the lamp somebody takes away at p, who stands at x and so far behind the paper
float somebody(vec2 p, float x, float far) {
	p.x -= x;
	float b = 0.025 + 0.17 * far;
	float head = length(p - vec2(0.0, 1.59)) - 0.118;
	float robe = max(abs(p.x) - mix(0.36, 0.19, smoothstep(0.0, 1.34, p.y)), p.y - 1.47 + 2.4 * p.x * p.x);
	return (1.0 - smoothstep(-b, b, min(head, robe))) * mix(0.92, 0.5, far);
}

// from one place to the next, and a while at each
float place(float id, float every) {
	float t = TIME / every + h1(id) * 40.0;
	float n = floor(t);
	return (mix(h1(n + id * 3.1), h1(n + 1.0 + id * 3.1), smoothstep(0.0, 0.3, t - n)) - 0.5) * 3.7;
}

void fragment() {
	float bay = floor(UV.x / pitch + 0.5);
	vec2 p = vec2(UV.x - bay * pitch, -UV.y - foot);
	float id = bay * 7.31 + side * 53.7;
	vec3 t = texture(alb, UV / tile).rgb;
	float on = step(h1(id), lit);
	vec2 c = p - vec2((h1(id + 5.0) - 0.5) * 1.0, 1.75 + 0.5 * h1(id + 9.0));
	float light = 0.20 + 1.0 / (1.0 + 0.62 * dot(c, c));
	float who = 1.0 - somebody(p, place(id + 11.0, 23.0 + 9.0 * h1(id + 2.0)), 0.12 + 0.5 * h1(id + 3.0));
	who *= 1.0 - step(h1(id + 17.0), 0.4) * somebody(p, place(id + 31.0, 31.0), 0.45 + 0.5 * h1(id + 4.0));
	ALBEDO = t * 0.62;
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
	EMISSION = glow * energy * on * light * who * mix(0.70, 1.22, dot(t, vec3(0.333)));
}
