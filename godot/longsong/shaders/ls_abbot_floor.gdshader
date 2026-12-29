shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FLOOR OF THE ANTECHAMBER (ls_z_abbot.gd): burnished lime. Whenever it was worn through it has been laid anew, each time in the colour of whoever was Abbot. Where people cross
// it every coat lies open inside the next one, as the heights of a hill do on a map, and in the middle is the stone. Nothing else in the room is drawn.
// `worn`: a line of points in the world: x, z, how deep (less than 0: as deep, and the line ends here), half its width.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 worn[24];
uniform int worn_n = 0;
uniform vec3 mean_c = vec3(0.5);
uniform vec3 mean_s = vec3(0.4);
uniform vec3 top = vec3(0.112, 0.040, 0.027);
uniform float shine = 1.0;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

float deep(vec2 m) {
	float k = 0.0;
	for (int i = 0; i < worn_n - 1; i++) {
		if (worn[i].z < 0.0) { continue; }
		vec2 a = worn[i].xy;
		vec2 d = worn[i + 1].xy - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		float w = mix(worn[i].w, worn[i + 1].w, t);
		float q = clamp(1.0 - length(m - a - d * t) / w, 0.0, 1.0);
		q = q * q * (3.0 - 2.0 * q) * mix(abs(worn[i].z), abs(worn[i + 1].z), t);
		k = k + q - k * q * 0.72;      // (where two ways lie on each other it is a little deeper)
	}
	return k;
}

float field(vec2 m) {
	float d = deep(m);
	float n = (vn(m * 1.9) - 0.5) * 0.30 + (vn(m * 5.3 + 7.0) - 0.5) * 0.16 + (vn(m * 17.0 + 3.0) - 0.5) * 0.055 + (vn(m * 61.0) - 0.5) * 0.016;
	return d + n * smoothstep(0.0, 0.22, d) * (0.55 + 0.45 * d);
}

const int COATS = 9;
const float AT[9] = {0.0, 0.105, 0.20, 0.275, 0.375, 0.445, 0.55, 0.64, 0.76};      // (how far down each begins)

vec3 coat(int i) {
	if (i == 0) { return top; }
	if (i == 1) { return vec3(0.205, 0.070, 0.040); }
	if (i == 2) { return vec3(0.300, 0.158, 0.064); }
	if (i == 3) { return vec3(0.155, 0.128, 0.104); }
	if (i == 4) { return vec3(0.360, 0.300, 0.222); }
	if (i == 5) { return vec3(0.245, 0.096, 0.058); }
	if (i == 6) { return vec3(0.420, 0.360, 0.275); }
	if (i == 7) { return vec3(0.545, 0.490, 0.400); }
	return vec3(0.250, 0.243, 0.235);
}

void fragment() {
	vec2 m = wp.xz;
	float w = max(length(dFdx(m)), length(dFdy(m))) + 1e-5;
	float f = field(m);
	float e = max(0.006, w);
	vec2 g = vec2(field(m + vec2(e, 0.0)) - f, field(m + vec2(0.0, e)) - f) / e;
	int i = 0;
	for (int j = 1; j < COATS; j++) { if (f > AT[j]) { i = j; } }
	vec3 c = coat(i);
	// (from far off a coat is thinner than a pixel: they run into each other, as they should)
	float soft = clamp(length(g) * w * 1.2, 0.0, 0.09);
	if (i > 0) { c = mix(c, coat(i - 1), 0.5 * (1.0 - smoothstep(0.0, soft + 1e-4, f - AT[i]))); }
	if (i < COATS - 1) { c = mix(c, coat(i + 1), 0.5 * smoothstep(AT[i + 1] - soft - 1e-4, AT[i + 1], f)); }
	vec3 t = texture(alb, m / 2.3).rgb / mean_c;
	vec3 s = texture(stone, m / 1.7).rgb / mean_s;
	bool rock = i == COATS - 1;
	c *= mix(vec3(1.0), rock ? s : t, rock ? 0.9 : 0.55);
	// the trowel: arcs as long as an arm, one beside the other
	vec2 cell = floor(m / 0.62);
	float arc = 0.0;
	for (int q = 0; q < 2; q++) {
		vec2 cc = (cell + vec2(h1(cell + float(q) * 7.1), h1(cell + 3.3 + float(q) * 5.0)) * 1.6 - 0.3) * 0.62;
		float r = length(m - cc);
		arc += sin(r * 74.0 + h1(cell + float(q)) * 6.0) * smoothstep(0.9, 0.2, r);
	}
	float big = vn(m * 0.42 + 11.0) * 0.6 + vn(m * 1.35) * 0.4;
	c *= mix(0.80, 1.16, big);
	c *= 1.0 + 0.030 * arc * smoothstep(0.02, 0.004, w) * (rock ? 0.0 : 1.0);
	// a crack here and there in the top coat, which is hard and has nothing under it that gives
	float cr = abs(vn(m * 1.15 + 40.0) - 0.5) + 0.35 * abs(vn(m * 4.1 + 9.0) - 0.5);
	float line = (1.0 - smoothstep(0.0, 0.0065 + w * 0.8, cr)) * smoothstep(0.012, 0.003, w) * (i == 0 ? 1.0 : 0.0);
	c *= 1.0 - 0.45 * line;
	// the lip of a coat catches the light on one side and has a little dust on the other
	float lip = 0.0;
	for (int j = 1; j < COATS; j++) { lip = max(lip, 1.0 - smoothstep(0.0, 0.010 + soft, abs(f - AT[j]))); }
	c *= 1.0 - 0.20 * lip;
	vec3 nt = texture(nrm, m / 2.3).rgb * 2.0 - 1.0;
	vec3 n = vec3(-g.x * 0.030 - g.x * lip * 0.050, 1.0, -g.y * 0.030 - g.y * lip * 0.050);
	n += vec3(nt.x, 0.0, -nt.y) * 0.050;
	n += vec3((vn(m * 2.1) - 0.5), 0.0, (vn(m * 2.1 + 60.0) - 0.5)) * 0.016;      // (it was laid by eye)
	ALBEDO = c;
	ROUGHNESS = clamp(mix(0.30, 0.20, smoothstep(0.3, 0.8, f)) + 0.16 * (big - 0.4) + 0.05 * arc * 0.3 + 0.10 * lip + 0.35 * line, 0.14, 0.9) / shine;
	SPECULAR = 0.42;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n), 0.0)).xyz);
}
