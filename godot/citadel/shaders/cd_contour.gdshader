shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE SURVEY. One field of heights fills a room, and wherever a wall, the floor or the ceiling cuts through it its level lines are drawn: lamp-black on lime, brass let
// into slate, ink on a sheet. They go round every corner, since it is all one country; and here and there they stop, where nobody has been.
// Zone's own axes (VERTEX); UV in metres for the ground they are drawn on.
// `washes`: and between the heavy lines it is tinted, as a surveyor tints his sheet, from the bottom of the sea to where the snow lies: one coat of earth in thin size on the lime,
// dark along the edge where it has run together. The snow is the lime itself, and so is what nobody has seen.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.6;
uniform vec3 tint = vec3(0.55, 0.52, 0.45);
uniform float cloud = 0.25;
uniform float brush = 0.35;
uniform float nscale = 0.5;
uniform vec3 ink = vec3(0.016, 0.013, 0.011);
uniform float metal = 0.0;             // the lines are wire
uniform float every = 0.045;           // from line to line
uniform float wide = 0.0034;           // a line's width in metres; every fifth is twice that
uniform float grain = 0.17;            // how large the country is drawn
uniform float gone = 0.60;             // where nobody has been (1: nowhere)
uniform float dark = 0.86;
uniform float rough = 0.82;
uniform float spec = 0.28;
uniform float fifth = 5.0;             // every how many lines there is a heavy one
uniform float washes = 0.0;
uniform float mid = 0.7875;            // the height that lies in the middle of the ten tints
uniform vec3 wash[10];
varying vec3 p;
varying vec3 tu;
varying vec3 tv;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

// (a number for each corner of the lattice, by whole numbers: a hash of fractions rounds differently each time it is written into the program, and the lines swell)
float h1(ivec3 q) {
	uvec3 v = uvec3(q + ivec3(32768));
	v = v * uvec3(1664525u) + uvec3(1013904223u);
	v.x += v.y * v.z;
	v.y += v.z * v.x;
	v.z += v.x * v.y;
	v ^= v >> uvec3(16u);
	v.x += v.y * v.z;
	return float(v.x >> 8u) * (1.0 / 16777216.0);
}
// the noise (x) and which way it rises (yzw)
vec4 vn(vec3 q) {
	vec3 fl = floor(q);
	ivec3 i = ivec3(fl);
	vec3 f = q - fl;
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec3 du = 30.0 * f * f * (f * (f - 2.0) + 1.0);
	float a = h1(i);
	float b = h1(i + ivec3(1, 0, 0));
	float c = h1(i + ivec3(0, 1, 0));
	float d = h1(i + ivec3(1, 1, 0));
	float e = h1(i + ivec3(0, 0, 1));
	float g = h1(i + ivec3(1, 0, 1));
	float h = h1(i + ivec3(0, 1, 1));
	float o = h1(i + ivec3(1, 1, 1));
	vec3 k = vec3(b - a, c - a, e - a);
	vec3 m = vec3(a - b - c + d, a - c - e + h, a - b - e + g);      // xy, yz, zx
	float t = -a + b + c - d + e - g - h + o;
	return vec4(a + dot(k, u) + m.x * u.x * u.y + m.y * u.y * u.z + m.z * u.z * u.x + t * u.x * u.y * u.z,
		du * (k + vec3(m.x * u.y + m.z * u.z, m.x * u.x + m.y * u.z, m.y * u.y + m.z * u.x) + t * u.yzx * u.zxy));
}
// the country: how high (x), and how steep each way, to a metre (yzw)
vec4 height(vec3 q) {
	q = q * grain + vec3(40.0, 40.37, 40.0);
	vec4 a = vn(q);
	vec4 b = vn(q * 2.17 + 7.3);
	vec4 c = vn(q * 4.9 + 3.1);
	return vec4(a.x + 0.42 * b.x + 0.15 * c.x, grain * (a.yzw + 0.42 * 2.17 * b.yzw + 0.15 * 4.9 * c.yzw));
}
void vertex() {
	p = VERTEX;
	tu = TANGENT;
	tv = BINORMAL;
}
void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float slow = clamp((dot(textureLod(alb, uv * 0.117 + 0.31, 3.2).rgb, L) / mean_l - 1.0) * 2.6 + (dot(textureLod(alb, uv.yx * 0.041 + 0.67, 3.6).rgb, L) / mean_l - 1.0) * 2.2, -0.75, 0.75);
	vec3 c = tint * mix(1.0, clamp(l, 0.35, 1.7), brush) * (1.0 + slow * cloud);
	vec4 at = height(p);
	vec2 g = vec2(dot(at.yzw, normalize(tu)), dot(at.yzw, normalize(tv))) / every;      // lines to a metre
	float k = at.x / every;
	float steep = max(length(g), 0.02);
	float q = floor(k + 0.5);
	float d = abs(k - q) / steep;                                    // metres to the nearest
	float px = clamp(fwidth(k) / steep, 1e-5, 10.0);                 // ... and how many of them a pixel covers
	float w = wide * (mod(q, fifth) < 0.5 ? 2.1 : 1.0);
	float line = (1.0 - smoothstep(max(w - px, 0.0) * 0.5, (w + px) * 0.5, d)) * min(1.0, w / px);
	line = mix(line, min(wide * 1.22 * steep, 0.6), smoothstep(0.35, 0.8, px * steep));
	float been = 1.0 - smoothstep(gone, gone + 0.012, vn(p * grain * 1.7 + 11.0).x * 0.8 + 0.2 * vn(p * grain * 7.0 + 5.0).x);
	if (washes > 0.0) {
		float b = k / fifth;
		float base = floor(mid / every / fifth) - 4.0;
		float fb = fwidth(b) + 1e-5;
		int i0 = clamp(int(floor(b) - base), 0, 9);
		int i1 = clamp(i0 + 1, 0, 9);
		float to = smoothstep(1.0 - fb, 1.0, fract(b)) * step(-1.0, floor(b) - base);      // (one pixel's breadth from the one to the next)
		vec3 t = mix(wash[i0], wash[i1], to * 0.5);
		float in_ = fract(b) * fifth / steep;                         // metres from the line it has run down to
		float hand = vn(p * vec3(2.3, 9.0, 2.3)).x;                   // the brush
		float strong = washes * clamp(0.84 + 0.42 * slow + 0.22 * (hand - 0.5) + 0.16 * exp(-in_ / 0.06), 0.30, 1.0);
		strong *= 1.0 - 0.55 * smoothstep(1.22, 1.55, l + 0.25 * slow);      // (worn off where the lime stands out)
		strong *= i0 == 9 ? 0.0 : 1.0;
		c = mix(c, t * mix(1.0, clamp(l, 0.4, 1.6), 0.45) * (1.0 + 0.30 * slow) * (0.93 + 0.14 * hand), strong * been);
	}
	line *= been * dark * clamp(0.90 + slow * 0.5 + 0.25 * (l - 1.0), 0.45, 1.0);
	ALBEDO = mix(c, ink, line);
	METALLIC = line * metal;
	ROUGHNESS = mix(rough + 0.12 * (l - 1.0), 0.36, line * metal);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	SPECULAR = spec;
}
