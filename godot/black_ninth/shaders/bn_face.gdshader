shader_type spatial;
render_mode cull_back;
// A LOOKING-GLASS THAT STANDS OUT (bn_glass.gd, dome()): the giant's face. Where a line of sight goes after it has struck the dome is looked up in the wide picture
// of a camera that sits in the glass's own middle. Lines start beside that middle, so they are led to a sphere of `reach` metres round it, which is about where
// the things stand that one sees in it (the table, the floor, whoever is looking), and from there back into the picture.
// UV: across and up the oval, the rim at 1. It is polished every week with chalk and a thumb: clear in the middle, clouded toward the rim.
uniform sampler2D seen : repeat_disable, filter_linear;
uniform vec3 eye;                  // where that camera sits, in the world
uniform mat3 turned;               // the world as it sees it
uniform float half_tan = 1.0;      // how wide it sees: the tangent of half its angle
uniform float reach = 7.5;
uniform float on = 1.0;
uniform vec3 tint = vec3(0.74, 0.70, 0.62);
uniform float bend = 0.012;
uniform float chalk = 0.05;
uniform vec4 glint[24];            // the lamps before it (the world's metres; w: how wide each is, radians): drawn by themselves, never less than a pixel and a half wide.
uniform int glints = 0;            // In the picture each is a speck, and from across the water a speck is nothing: but they are his eyes and his teeth
uniform vec3 fire = vec3(2.1, 1.35, 0.62);
varying vec3 wp;
varying vec3 wn;

float hash(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + ivec2(4096)) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	return float(n) * (1.0 / float(0xffffffffu));
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = mat3(MODEL_MATRIX) * NORMAL;
}

void fragment() {
	vec3 n = normalize(wn + (vec3(noise(UV * 2.1), noise(UV * 2.1 + 9.0), noise(UV * 2.1 + 23.0)) - 0.5) * bend);
	vec3 r = reflect(normalize(wp - CAMERA_POSITION_WORLD), n);
	vec3 o = wp - eye;
	float b = dot(o, r);
	vec3 h = o + r * (sqrt(max(b * b - dot(o, o) + reach * reach, 0.0)) - b);
	vec3 l = turned * h;
	vec2 u = vec2(l.x, -l.y) / (max(-l.z, 0.05) * half_tan) * 0.5 + 0.5;
	float inside = step(0.05, -l.z) * smoothstep(0.0, 0.02, min(min(u.x, 1.0 - u.x), min(u.y, 1.0 - u.y)));
	vec3 c = textureLod(seen, u, 0.0).rgb * inside;
	float px = 0.80 * max(length(dFdx(r)), length(dFdy(r)));
	float gl = 0.0;
	for (int j = 0; j < glints; j++) {
		float a2 = acos(clamp(dot(r, normalize(glint[j].xyz - wp)), -1.0, 1.0));
		float w = max(glint[j].w, px);
		float wave = 0.86 + 0.14 * sin(TIME * (5.1 + 0.37 * float(j)) + 2.3 * float(j)) * sin(TIME * 1.9 + float(j));
		gl = max(gl, exp(-a2 * a2 / (w * w)) * wave);
	}
	c += fire * gl;
	// the chalk: rings of the thumb, thicker where it did not get into the corner
	float d = length(UV);
	float a = atan(UV.y, UV.x);
	float swirl = noise(vec2(d * 26.0 + noise(vec2(a * 2.0, d * 3.0)) * 5.0, a * 1.4));
	float veil = smoothstep(0.62, 1.0, d + (noise(UV * 3.7 + 5.0) - 0.5) * 0.30) * mix(0.45, 1.0, swirl) + 0.10 * swirl;
	ALBEDO = mix(vec3(0.006, 0.006, 0.008), vec3(0.55, 0.53, 0.50), veil * chalk);
	ROUGHNESS = mix(0.10, 0.7, clamp(veil, 0.0, 1.0));
	SPECULAR = mix(0.5, 0.0, on);
	EMISSION = min(c, vec3(9.0)) * tint * on * (1.0 - 0.55 * clamp(veil, 0.0, 1.0));
}
