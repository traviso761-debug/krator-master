shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE LEAF FROM UNDERNEATH: the roof of the winter garden (cd_harem_winter.gd). Opal glass, cast a pane at a time, and no two panes came out of the oven
// alike. It is coloured as the lily's own leaf is for whoever dives and looks up: gold where the stalk holds it, green over most of it, amber where it grows
// old, and towards the rim the red of wine. Which pane one is looking at is reckoned as the ribs were bent (way, WEBS in that file), so that every pane keeps
// its colour as far as its own bronze. In the panes lies the fine net of veins that a leaf has. Daylight only: `day` is set by the hour (cd_mats.gd daylight).
uniform vec2 mid = vec2(-9.0, -36.0);      // the stalk, in the zone's metres
uniform vec3 day = vec3(1.0);
uniform float gain = 1.0;
varying vec3 at;

const float WEBS[12] = {1.45, 2.20, 2.95, 3.85, 4.80, 5.85, 7.0, 8.25, 9.6, 11.05, 12.6, 14.2};
const vec3 GOLD = vec3(0.86, 0.56, 0.13);
const vec3 LIME = vec3(0.34, 0.50, 0.055);
const vec3 GREEN = vec3(0.022, 0.235, 0.080);
const vec3 AMBER = vec3(0.40, 0.155, 0.022);
const vec3 WINE = vec3(0.250, 0.0085, 0.034);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { at = VERTEX; }

void fragment() {
	vec2 p = at.xz - mid;
	float px = max(length(dFdx(p)), length(dFdy(p))) + 1e-5;
	float r = length(p);
	float a = atan(p.y, p.x);
	// between which ribs
	float s = a / TAU * 14.0 - 0.5;
	float m = floor(s + 0.5);
	float u = s - m;
	float k1 = 0.25 * smoothstep(3.4, 5.7, r);
	float k2 = 0.125 * smoothstep(7.0, 9.6, r);
	vec4 rib = vec4(-k1 - k2, -k1 + k2, k1 - k2, k1 + k2);
	vec4 over = step(rib, vec4(u));
	float n = over.x + over.y + over.z + over.w;
	vec4 off = abs(vec4(u) - rib);
	float near = min(min(min(off.x, off.y), min(off.z, off.w)), min(abs(u - 1.0 - rib.x), abs(u + 1.0 - rib.w))) * r * TAU / 14.0;
	if (n > 3.5) {
		m += 1.0;
		n = 0.0;
	}
	// and which webs
	vec3 lobe = abs(sin(a * vec3(7.0, 14.0, 28.0))) - 0.5;
	float ring = 0.0;
	for (int i = 0; i < 12; i++) {
		float r0 = WEBS[i];
		float w = r0 + (r0 < 3.4 ? 0.30 * lobe.x : (r0 < 7.0 ? 0.26 * lobe.y : 0.20 * lobe.z));
		ring += step(w, r);
		near = min(near, abs(r - w));
	}
	vec2 id = vec2(mod(m + 14.0, 14.0) * 4.0 + n, ring);
	float one = h1(id * 1.7 + 3.0);
	float two = h1(id * 2.3 + 17.0);
	float t = r / 14.0 + 0.075 * (one - 0.5) + 0.07 * (n2(p * 0.42 + 9.0) - 0.5);
	vec3 c = mix(GOLD, LIME, smoothstep(0.09, 0.26, t));
	c = mix(c, GREEN, smoothstep(0.24, 0.46, t));
	c = mix(c, AMBER, smoothstep(0.54, 0.68, t) * 0.85);
	c = mix(c, WINE, smoothstep(0.64, 0.80, t));
	c *= 0.72 + 0.56 * two;
	// milk in it, drawn out as it ran into the mould
	vec2 q = p * 2.1 + id * 3.7;
	float milk = n2(q + 1.6 * vec2(n2(q * 0.7), n2(q * 0.7 + 5.0)));
	c = mix(c, vec3(dot(c, vec3(0.3, 0.6, 0.1))) * vec3(1.18, 1.10, 0.92), 0.10 + 0.22 * milk);
	c *= 0.82 + 0.36 * milk;
	// the leaf's own net
	float seen = smoothstep(0.075, 0.020, px);
	if (seen > 0.0) {
		vec2 g = p / 0.19 + 0.35 * vec2(n2(p * 3.0), n2(p * 3.0 + 7.0));
		vec2 i = floor(g);
		float d1 = 9.0;
		float d2 = 9.0;
		for (int y = -1; y <= 1; y++) {
			for (int x = -1; x <= 1; x++) {
				vec2 e = i + vec2(float(x), float(y));
				float d = length(e + 0.15 + 0.70 * h2(e) - g);
				d2 = d < d1 ? d1 : min(d2, d);
				d1 = min(d1, d);
			}
		}
		float w = max(0.045, px / 0.19);
		c *= 1.0 - 0.42 * seen * (1.0 - smoothstep(w * 0.4, w * 1.8, d2 - d1));
	}
	// the dust of all the years lies along the bronze
	c *= mix(0.40, 1.0, smoothstep(0.015, 0.20 + px, near));
	EMISSION = c * day * gain;
	ALBEDO = c * 0.05;
	METALLIC = 0.0;
	ROUGHNESS = 0.16;
	SPECULAR = 0.5;
}
