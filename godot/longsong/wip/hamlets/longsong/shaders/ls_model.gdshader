shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE VALLEY UNDERFOOT (ls_roads.gd): sixteen kinds of stone in one sheet. Which one a corner is of is told by its colour's red (0..15 of 255); its green is how much it has been walked
// on; its blue is one on the ground and nothing on a standing stone; its alpha how much of the sky it sees. Everything is measured in the model's own metres: a metre is a kilometre.
// Every twenty-five metres of height somebody has cut a line.
uniform sampler2DArray alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.45;
uniform float nscale = 0.7;
uniform float rough[16];
uniform float seat = 0.0;               // how high the model stands (its y 0), metres
uniform float south = 0.261;            // ... and how high that is in the valley, thousandths
uniform float lines = 0.45;
varying vec3 at;
varying vec3 nn;
varying flat int which;
varying vec3 told;

void vertex() {
	at = VERTEX;
	nn = NORMAL;
	which = int(COLOR.r * 255.0 + 0.5);
	told = COLOR.gba;
}

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec3 n = normalize(nn);
	// laid on from whichever side it looks to: u and v run along two of the axes
	vec3 a = abs(n);
	vec3 T;
	vec3 B;
	vec2 q;
	if (a.y > 0.62) {
		q = at.xz;
		T = vec3(1.0, 0.0, 0.0);
		B = vec3(0.0, 0.0, -1.0);
	} else if (a.x > a.z) {
		q = vec2(at.z, -at.y);
		T = vec3(0.0, 0.0, 1.0);
		B = vec3(0.0, 1.0, 0.0);
	} else {
		q = vec2(at.x, -at.y);
		T = vec3(1.0, 0.0, 0.0);
		B = vec3(0.0, 1.0, 0.0);
	}
	q = q / tile + float(which) * vec2(0.37, 0.61);
	vec3 c = texture(alb, vec3(q, float(which))).rgb;
	vec3 g = texture(grain, vec3(q, float(which))).xyz * 2.0 - 1.0;
	float walked = told.x;
	g.xy *= nscale * mix(1.0, 0.45, walked);
	vec3 m = normalize(n * max(g.z, 0.2) + T * g.x + B * g.y);
	float ground = told.y;
	// the lines: a finger's breadth of shadow, no wider than that from near and never narrower than the eye can hold
	float l = (at.y + south) * 40.0;
	float w = max(fwidth(l), 1e-5);
	float f = abs(fract(l - 0.5) - 0.5);
	float steep = length(n.xz);
	float half_w = 0.0022 * 40.0 * max(steep, 0.004);       // (2 mm on the ground, whatever the slope)
	float cut = clamp((max(half_w, w * 0.6) - f) / w + 0.5, 0.0, 1.0) * min(1.0, half_w / (w * 0.6)) * smoothstep(0.006, 0.03, steep) * ground;
	// what people's soles and what rain does
	float big = vn(at.xz * 1.7) * 0.6 + vn(at.xz * 5.1 + 7.0) * 0.4;
	c *= mix(0.86, 1.10, big);
	c = mix(c, c * 1.10 + 0.012, walked * 0.8);
	c *= 1.0 - lines * cut;
	c *= mix(0.55, 1.0, told.z);
	ALBEDO = c;
	ROUGHNESS = clamp(rough[which] + 0.10 * (big - 0.5) - 0.16 * walked, 0.12, 0.98);
	SPECULAR = 0.45;
	AO = mix(0.5, 1.0, told.z);
	NORMAL = normalize((VIEW_MATRIX * vec4(MODEL_NORMAL_MATRIX * m, 0.0)).xyz);
}
