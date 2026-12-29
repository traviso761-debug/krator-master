shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// WET CLOTH, straight out of its vat and over a line. UV 0..1 over the cloth (x across, y from the rope down), `size` its metres. What it was dipped into is still
// on its way down in it: the upper part has drained and shows its own colour; lower down it is soaked, darker, and shines; and along the hem all of it comes
// together and is black. The sky shines through it.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(1.5, 2.05);
uniform float tile = 0.55;
uniform vec3 dye = vec3(0.20, 0.01, 0.01);
uniform vec3 pale = vec3(0.30, 0.26, 0.22);     // the wool under it
uniform float back = 0.75;
uniform float sway = 0.030;
varying flat float own;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

// (through a function: bn_leaf.gdshader says why)
float clock() { return TIME; }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	own = floor(dye.r * 91.0 + dye.g * 57.0 + dye.b * 33.0);
	float k = UV.y * UV.y;
	float t = clock();
	float a = sin(t * 0.9 + w.x * 0.8 + UV.y * 1.7) + 0.4 * sin(t * 1.9 + w.x * 1.9 + UV.y * 3.9);
	VERTEX += NORMAL * a * sway * k;
}

void fragment() {
	vec2 m = UV * size;
	vec3 t = texture(alb, m / tile).rgb;
	float l = dot(t, vec3(0.3333));
	// the runs: long, narrow, each as far down as it has come
	float run = 0.6 * vn(vec2(m.x * 11.0 + own, m.y * 0.55)) + 0.4 * vn(vec2(m.x * 27.0 + own * 3.0, m.y * 0.9 + 4.0));
	float y = UV.y + 0.34 * (run - 0.5);
	float wet = smoothstep(0.05, 0.80, y);
	float foot = smoothstep(0.78, 0.99, UV.y + 0.13 * (run - 0.5));
	float side = 1.0 - smoothstep(0.0, 0.035, min(m.x, size.x - m.x));       // (it creeps into the selvedges)
	vec3 dry = mix(dye * 1.15, pale, 0.10 + 0.10 * (1.0 - run));
	vec3 c = mix(dry, dye * 0.50, wet);
	c *= 0.55 + 0.9 * l;
	c = mix(c, dye * 0.22, 0.55 * side);
	c = mix(c, vec3(0.006, 0.0055, 0.006), foot);
	ALBEDO = c;
	ROUGHNESS = mix(0.80, 0.26, max(wet * (0.65 + 0.35 * run), foot));
	SPECULAR = 0.45;
	METALLIC = 0.0;
	BACKLIGHT = mix(dye * back, vec3(0.0), max(foot, 0.35 * wet));
	NORMAL_MAP = texture(nrm, m / tile).rgb;
	NORMAL_MAP_DEPTH = 0.7 - 0.4 * wet;
}
