shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE DYERS' LIME (cd_squares.gd): a low platform with vats let into it. It is whitewashed at every new year, and by the second week one can read off it what was dyed here: round each vat
// a rim of its colour, deepest where the cloth is lifted out over the edge; from there drops and trails, down over the side of the platform as well; and where two vats stand near one
// another the third colour. A dye takes light away and lime gives it back, so the stains multiply. VERTEX is in the zone's axes.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.2;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.62, 0.59, 0.52);
uniform vec4 vat[4];             // the middle (x, z), the radius, how much it has been spilled
uniform vec3 dye[4];             // what the lime gives back where it has drunk its fill
uniform float low = -99.0;       // the ground before it
varying vec3 p;
varying vec3 nn;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
float h1(vec3 q) { q = fract(q * 0.1031); q += dot(q, q.zyx + 31.32); return fract((q.x + q.y) * q.z); }
float vn(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	p = VERTEX;
	nn = NORMAL;
}

void fragment() {
	vec3 n = normalize(nn);
	float flat_ = smoothstep(0.5, 0.8, abs(n.y));
	vec2 uv = (flat_ > 0.5 ? p.xz : vec2(abs(n.x) > abs(n.z) ? p.z : p.x, -p.y)) / tile;
	vec3 t = texture(alb, uv).rgb;
	float l = dot(t, L) / max(mean_l, 0.02);
	vec3 c = tint * mix(1.0, l, 0.75) * mix(0.86, 1.06, vn(p * 1.7));
	float a = vn(p * 3.1 + 7.0) * 0.55 + vn(p * 9.0) * 0.30 + vn(p * 23.0) * 0.15;
	// on the side of the platform it has run: narrow and long
	vec3 q = vec3(p.x, p.y * 0.10, p.z);
	float run = vn(q * 13.0 + 3.0) * 0.65 + vn(q * 31.0) * 0.35;
	float wet = 0.0;
	for (int i = 0; i < 4; i++) {
		float d = length(p.xz - vat[i].xy) - vat[i].z;
		float deep = smoothstep(0.30, 0.0, d - 0.16 * (a - 0.5) - 0.02);                // the rim: always, as far as a dripping arm's length
		float splash = smoothstep(0.50, 0.64, a + 0.40 * exp(-max(d, 0.0) * 1.5) - 0.12) * exp(-max(d, 0.0) * 0.55);
		float drops = smoothstep(0.77, 0.82, vn(p * 14.0 + float(i) * 19.0)) * exp(-max(d - 0.1, 0.0) * 1.1);
		float side = (smoothstep(0.50, 0.60, run) * 0.92 + 0.22) * exp(-max(d - 0.82, 0.0) * 1.9);
		float w = clamp(mix(side, max(deep, max(splash * 0.86, drops * 0.75)), flat_) * vat[i].w, 0.0, 1.0);
		c *= mix(vec3(1.0), dye[i], w);
		wet = max(wet, max(deep, splash * 0.6) * flat_);
	}
	c *= mix(vec3(1.0), vec3(0.62, 0.56, 0.48), flat_ * smoothstep(0.38, 0.70, vn(p * 1.3 + 40.0) * 0.7 + vn(p * 6.0) * 0.3) * 0.75);      // (and feet)
	c *= mix(vec3(0.52, 0.45, 0.37), vec3(1.0), max(flat_, smoothstep(0.02, 0.30, p.y - low + 0.10 * (vn(p * 4.0) - 0.5))));      // (and what the rain throws up along its foot)
	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.7;
	ROUGHNESS = mix(0.86, 0.34, wet * 0.8);
	SPECULAR = 0.30;
}
