shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE WALL OF BROKEN PLATES in the scullery (cd_scullery.gd): whatever breaks in this house is set into the wall by whoever broke it, next to the last one. So the wall also says what
// they have eaten from: white, sea green, cobalt, a reign of oxblood, a short yellow, four steps of black with gold. The walls are full. They have begun on the vaults.
// Every sherd is cut out of a plate of its own, whose middle lies somewhere beside it: therefore the rings and leaves run in arcs, and the pieces of the rim end in a curve.
// UV: metres along the wall, and minus the height over the floor. Overhead it goes by the place itself, in the zone's own metres (VERTEX), so that it runs on from bay to bay.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the lime they sit in
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.4;
uniform float cell = 0.082;
uniform float age = 2.9;      // so much of the wall to one set of plates
uniform float first = 0.0;
uniform vec3 mortar = vec3(0.30, 0.265, 0.215);
uniform vec2 upto = vec2(0.0);      // on a vault: the height (in the zone) up to which it is full of them, and the one beyond which there are none yet
uniform vec3 bare = vec3(0.50, 0.46, 0.38);      // the lime there
varying vec3 where_;

void vertex() {
	where_ = VERTEX;
}

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
const int AGES[9] = {0, 5, 3, 1, 6, 4, 3, 7, 6};

#include "cd_plate.gdshaderinc"

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 h2(vec2 p) { return vec2(h1(p), h1(p + vec2(41.7, 17.3))); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	bool roof = upto.y > 0.0;
	vec2 at = roof ? where_.xz : vec2(UV.x, -UV.y);
	float px = max(length(dFdx(at)), length(dFdy(at))) + 1e-5;
	vec2 w = at + 0.030 * vec2(n2(at * 5.0), n2(at * 5.0 + 9.0));
	vec2 x = w / cell;
	vec2 n = floor(x), f = fract(x);
	vec2 mg = vec2(0.0), mr = vec2(0.0);
	float md = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + 0.06 + 0.88 * h2(n + g) - f;
			float d = dot(r, r);
			if (d < md) {
				md = d;
				mr = r;
				mg = g;
			}
		}
	}
	md = 8.0;
	vec2 away = vec2(0.0);
	for (int j = -2; j <= 2; j++) {
		for (int i = -2; i <= 2; i++) {
			vec2 g = mg + vec2(float(i), float(j));
			vec2 r = g + 0.06 + 0.88 * h2(n + g) - f;
			vec2 e = r - mr;
			if (dot(e, e) > 1e-4) {
				float d = dot(0.5 * (mr + r), normalize(e));
				if (d < md) {
					md = d;
					away = normalize(e);
				}
			}
		}
	}
	vec2 id = n + mg;
	float edge = md * cell;      // metres to where the next sherd's half begins
	float a = h1(id + 3.1), b = h1(id + 7.7), c = h1(id + 13.9), e = h1(id + 23.3);
	// what it is of
	vec2 mid = (id + 0.5) * cell;
	float when = mid.x / age + first + 0.34 * n2(mid * vec2(1.1, 0.8)) + 0.10 * (c - 0.5);
	int era = int(mod(floor(when) + 900.0, 9.0));
	int ware = AGES[era];
	if (era == 5 && fract(when) > 0.42) {      // (the yellow did not last)
		ware = 5;
	}
	if (a < 0.08) {
		ware = 0;
	} else if (a < 0.17) {
		ware = int(floor(b * 7.999));
	}
	if (roof && (ware == 4 || ware == 7)) {      // (nobody eats from these any more)
		ware = era % 2 == 0 ? 1 : 0;
	}
	vec3 ground = WARE[ware];
	vec3 line = LINE[ware];
	// where on its plate it was
	float R = 0.105 + 0.105 * b;
	float far = (R - 0.012) * sqrt(c);
	float dir = e * 6.2832;
	vec2 q = -mr * cell + far * vec2(cos(dir), sin(dir));
	float rho = length(q) / R;
	float phi = atan(q.y, q.x);
	float p = px / R;
	float m = painted(rho, phi, p, b, fract(a * 17.0), ware);
	float under = step(0.93, h1(id + 31.0));      // one in a dozen lies on its face: clay, and the ring it stood on
	float shade = 0.80 + 0.32 * h1(id + 5.5);
	vec3 col = mix(ground * shade, line * mix(shade, 1.0, 0.5), m);
	vec3 clay = vec3(0.40, 0.315, 0.225) * shade;
	col = mix(col, clay * (1.0 - 0.35 * ink(rho - 0.55, 0.030, p)), under);
	float gilt = (ware == 7 ? m : 0.0) * (1.0 - under);
	// its broken edge, its rim, and the lime between
	float gap = 0.0030 + 0.0028 * n2(at * 60.0);
	float cut = min(edge - gap, (1.0 - rho) * R);
	float on = clamp(0.5 + cut / px, 0.0, 1.0);
	on = mix(on, 0.86, smoothstep(0.25, 0.70, px / cell));
	float raw = clamp(1.0 - (cut - 0.0016) / max(px, 0.0008), 0.0, 1.0) * (1.0 - smoothstep(0.0012, 0.004, px));
	col = mix(col, vec3(0.46, 0.40, 0.32) * shade, raw * 0.75);
	vec2 uv = (roof ? at : UV) / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float low = roof ? 0.0 : smoothstep(1.7, 0.4, at.y + 0.5 * n2(at * 1.7));      // where it splashes
	float empty = 0.0;
	if (roof) {      // (they have got so far: at the edge one here and one there)
		float t = (where_.y - upto.x) / (upto.y - upto.x);
		empty = step(1.0, t + 0.85 * n2(mid * 0.55) + 0.45 * n2(mid * 1.9) + 0.30 * h1(id + 77.0) - 0.62);
		on *= 1.0 - empty;
	}
	vec3 lime = mix(mortar, bare, empty) * mix(1.0, l, 0.8) * mix(1.0, 0.50, low);
	col *= mix(1.0, 0.86, low * n2(at * 9.0));
	ALBEDO = mix(lime, col, on);
	METALLIC = gilt * on * 0.85;
	ROUGHNESS = mix(0.92 - 0.35 * low, mix(0.13 + 0.10 * h1(id + 9.0), 0.72, max(under, raw * 0.7)), on);
	SPECULAR = mix(0.25, 0.55, on * (1.0 - under));
	// none of them lies quite flat, and each falls away at its edge
	vec2 lean = (h2(id + 50.0) - 0.5) * 0.17;
	lean += away * 0.42 * (1.0 - smoothstep(0.0, 0.0055, edge - gap)) * (1.0 - smoothstep(0.002, 0.006, px));
	vec3 rough_ = texture(nrm, uv).rgb * 2.0 - 1.0;
	lean = mix(rough_.xy * 0.5, lean, on);
	lean.y = -lean.y * on + lean.y * (1.0 - on);
	NORMAL = normalize(NORMAL + TANGENT * lean.x + BINORMAL * lean.y);
	AO = mix(0.62, 1.0, on);
	AO_LIGHT_AFFECT = 0.35;
}
