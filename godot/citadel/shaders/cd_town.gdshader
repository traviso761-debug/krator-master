shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A TOWN THAT PAINTS ITS HOUSES (cd_town.gd). One stuff for all of it, so that fifteen hundred houses, every one in colours of its own, are drawn like one: a vertex says what it
// belongs to (COLOR.r: wall, band, window, door ...) and, if need be, in which paint (COLOR.g); an instance says which paints its house has (INSTANCE_CUSTOM).
// The paint itself is lime with a pigment in it, put on again every year before the rains and never quite over last year's: clouds, runs, a dusty foot.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // limewash
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D stone : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float energy = 0.0;      // the lamps behind the windows (cd_mats.gd daylight)
uniform float early = 0.0;       // and behind those where one is lit before it is night

const int N = 20;
const vec3 PAL[20] = {
	vec3(0.690, 0.625, 0.515), vec3(0.036, 0.112, 0.430), vec3(0.010, 0.032, 0.290), vec3(0.008, 0.205, 0.230), vec3(0.400, 0.062, 0.088),      // white blue cobalt turquoise rose
	vec3(0.285, 0.009, 0.075), vec3(0.490, 0.180, 0.010), vec3(0.620, 0.335, 0.012), vec3(0.450, 0.070, 0.005), vec3(0.205, 0.018, 0.008),      // cochineal ochre orpiment orange madder
	vec3(0.086, 0.162, 0.034), vec3(0.120, 0.285, 0.130), vec3(0.082, 0.034, 0.185), vec3(0.260, 0.125, 0.060), vec3(0.115, 0.310, 0.520),      // leaf pistachio violet earth sky
	vec3(0.540, 0.195, 0.070), vec3(0.012, 0.011, 0.012), vec3(0.080, 0.080, 0.095), vec3(0.006, 0.115, 0.044), vec3(0.440, 0.036, 0.008) };    // peach black slate malachite vermilion
const vec3 GOODS[12] = {      // turmeric, paprika, cumin, coriander, sumac, salt, chickpeas, lentils, black beans, aubergines, greens, onions
	vec3(0.400, 0.205, 0.022), vec3(0.215, 0.040, 0.014), vec3(0.150, 0.086, 0.040), vec3(0.265, 0.180, 0.092), vec3(0.086, 0.014, 0.020), vec3(0.480, 0.440, 0.390),
	vec3(0.370, 0.240, 0.120), vec3(0.120, 0.118, 0.052), vec3(0.022, 0.019, 0.021), vec3(0.032, 0.012, 0.036), vec3(0.052, 0.098, 0.024), vec3(0.245, 0.108, 0.046) };
const int AWN[8] = { 6, 9, 2, 13, 7, 5, 18, 1 };      // (what an awning is dyed with)
varying flat vec3 c_body;
varying flat vec3 c_band;
varying flat vec3 c_round;
varying flat vec3 c_door;
varying flat vec3 c_wood;
varying flat float mural;
varying flat float seed;
varying flat vec2 tag;      // (what it belongs to, in which paint)
varying float tall;
varying vec3 wp_;

vec3 pal(float f) { return PAL[clamp(int(f + 0.5), 0, N - 1)]; }

void vertex() {
	vec3 q = floor(INSTANCE_CUSTOM.xyz + 0.5);
	c_body = pal(mod(q.x, 32.0));
	c_band = pal(floor(q.x / 32.0));
	c_round = pal(mod(q.y, 32.0));
	c_door = pal(floor(q.y / 32.0));
	c_wood = pal(mod(q.z, 32.0));
	mural = floor(q.z / 32.0);
	seed = INSTANCE_CUSTOM.w;
	tag = floor(COLOR.rg * 255.0 / 12.0) + 0.5;
	tall = VERTEX.y;
	wp_ = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 78.233) * 43758.5453); }
float h2(vec2 p) { uvec2 q = uvec2(ivec2(p)) * uvec2(1597334673u, 3812015801u); uint n = (q.x ^ q.y) * 1597334673u; return float(n >> 8u) / 16777215.0; }
float vn(vec2 p) {
	vec2 f = floor(p);
	vec2 t = p - f;
	t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	return mix(mix(h2(f), h2(f + vec2(1.0, 0.0)), t.x), mix(h2(f + vec2(0.0, 1.0)), h2(f + vec2(1.0, 1.0)), t.x), t.y);
}
// a line drawn at a signed distance d, as sharp as the picture allows
float ink(float d) { float w = fwidth(d) * 0.7 + 1e-5; return 1.0 - smoothstep(-w, w, d); }

void fragment() {
	int code = int(tag.x);
	int own = int(tag.y);
	vec2 uv = UV;
	vec3 t = texture(alb, uv / 2.6).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float slow = clamp((dot(textureLod(alb, uv * 0.045 + seed * 7.0, 3.2).rgb, vec3(0.3333)) / mean_l - 1.0) * 2.8, -0.7, 0.7);
	vec3 c = vec3(0.5);
	float ro = 0.86;
	float me = 0.0;
	float sp = 0.28;
	float paint = 1.0;      // how much of this is lime paint
	vec3 em = vec3(0.0);
	vec2 tip = vec2(0.0);      // (how a pane of glass leans)
	float panes = 0.0;
	vec3 o = own > 0 ? PAL[min(own - 1, N - 1)] : vec3(0.0);
	float far = fwidth(uv.x) + fwidth(uv.y);
	if (code == 0) {      // the foot: stone
		c = texture(stone, uv / 3.6).rgb * 1.15;
		paint = 0.0;
	} else if (code == 1) {      // the wall
		c = own > 0 ? o : c_body;
		if (mural > 0.5) {      // a house that has done well, and says so from the street to the roof
			vec3 a = c_band;
			vec3 b = c_round;
			vec3 e = c_door;
			vec3 m = c;
			if (mural < 1.5) {      // stepped lozenges, one in the other
				vec2 p = vec2(mod(uv.x + 1.6, 3.2) - 1.6, mod(uv.y + 1.475, 2.95) - 1.475);
				float s = 0.20;
				vec2 g = (floor(abs(p) / s) + 0.5) * s;
				float d = g.x + g.y * 1.08;
				m = d < 0.45 ? e : d < 0.85 ? b : d < 1.25 ? a : c;
				float k = smoothstep(0.10, 0.45, far);
				m = mix(m, 0.10 * e + 0.17 * b + 0.23 * a + 0.50 * c, k);
			} else if (mural < 2.5) {      // zigzags in three colours, a flight to each storey
				float z = abs(mod(uv.x, 1.6) - 0.8);
				float y = mod(uv.y + z * 0.9, 2.95);
				float w = fwidth(y) * 0.7 + 1e-4;
				m = mix(m, a, smoothstep(0.30 - w, 0.30 + w, y) - smoothstep(0.62 - w, 0.62 + w, y));
				m = mix(m, b, smoothstep(0.62 - w, 0.62 + w, y) - smoothstep(0.78 - w, 0.78 + w, y));
				m = mix(m, e, smoothstep(0.78 - w, 0.78 + w, y) - smoothstep(1.10 - w, 1.10 + w, y));
			} else {      // glazed bricks laid slantwise: a net over the whole wall
				vec2 p = vec2(uv.x + uv.y, uv.x - uv.y) / 1.9;
				vec2 f = abs(fract(p) - 0.5);
				float d = min(0.5 - f.x, 0.5 - f.y);
				m = mix(m, a, ink(d - 0.085));
				m = mix(m, b, ink(max(f.x, f.y) - 0.13));
			}
			c = m;
		} else if (own == 0) {      // few houses are one colour from the street to the roof: the ground floor gets the mud and the carts, and is limed for itself
			float how = h1(floor(seed * 389.0) + 5.0);
			bool pale = dot(c, vec3(0.333)) > 0.4;
			float w = fwidth(tall) * 0.7 + 1e-4;
			if (how < 0.42) {
				vec3 low = pale ? mix(c_band, PAL[13], 0.35) : mix(PAL[0], PAL[13], 0.10 + 0.25 * h1(floor(seed * 173.0)));
				float line = 4.27 + 0.05 * vn(vec2(uv.x * 0.7, seed * 90.0));
				c = mix(low, c, smoothstep(line - w, line + w, tall));
				c = mix(c, pale ? PAL[17] : c_band, (1.0 - smoothstep(0.07 - w, 0.07 + w, abs(tall - line - 0.09))) * 0.85);
			} else if (how < 0.64) {
				float line = 2.42 + 0.06 * vn(vec2(uv.x * 0.8, seed * 90.0));
				c = mix(pale ? mix(c_band, PAL[13], 0.5) : c * vec3(0.42, 0.40, 0.42), c, smoothstep(line - w, line + w, tall));
			}
		}
	} else if (code == 2) {      // the band under the roof: discs of white in a strong colour, a line over and a line under them
		c = own > 0 ? o : c_band;
		vec2 p = vec2(mod(uv.x, 0.92) - 0.46, 0.0);
		float k = 1.0 - smoothstep(0.05, 0.22, far);
		vec3 w = dot(c, vec3(0.333)) > 0.4 ? PAL[9] : PAL[0];
		c = mix(c, w, k * ink(abs(p.x) - 0.12) * 0.9);
	} else if (code == 3) {      // the coping
		c = own > 0 ? o : PAL[17];
	} else if (code == 4) {      // round a window
		c = own > 0 ? o : c_round;
	} else if (code == 5 || code == 6) {
		// small panes in a wooden grating, none quite in line with the next: in one sheet the whole sky stood in it, and it looked like a hole through the house
		vec2 gp = uv / vec2(0.205, 0.265);
		vec2 ge = abs(fract(gp) - 0.5);
		float see = 1.0 - smoothstep(0.03, 0.10, far);
		float bars = mix(0.24, smoothstep(0.425, 0.452, max(ge.x, ge.y)), see);
		c = mix(vec3(0.016, 0.021, 0.026), vec3(0.120, 0.074, 0.043), bars);
		tip = (vec2(h1(dot(floor(gp), vec2(1.0, 37.0)) + floor(seed * 901.0)), h1(dot(floor(gp), vec2(53.0, 1.0)) + floor(seed * 677.0) + 5.0)) - 0.5) * 0.16 * see * (1.0 - bars);
		ro = mix(mix(0.30, 0.16, see), 0.75, bars);
		sp = mix(0.42, 0.25, bars);
		paint = 0.0;
		panes = 1.0;
		if (code == 6) em = vec3(1.0, 0.56, 0.24) * max(energy, early * 1.5 * step(0.70, h1(seed * 577.0 + floor(uv.x * 0.7) * 3.1 + 17.0 * floor(uv.y * 0.4)))) * (0.6 + 0.8 * h1(seed * 911.0 + floor(uv.x * 0.7) + 31.0 * floor(uv.y * 0.4))) * (1.0 - bars);
	} else if (code == 7) {      // the pleated cloth over it: white, with the door's colour along its hem
		float how = h1(floor(seed * 353.0) + 11.0);
		vec3 dye = own > 0 ? o : c_door;
		vec3 raw = vec3(0.76, 0.74, 0.68);
		float fold = 1.0 - 0.22 * (0.5 + 0.5 * sin(uv.x * 34.0)) * (1.0 - smoothstep(0.03, 0.10, fwidth(uv.x)));
		c = how < 0.38 ? mix(raw, dye, step(0.55, fract(uv.x * 2.1)) * 0.92) : how < 0.62 ? raw : how < 0.80 ? mix(raw, dye, 0.90) : mix(raw, dye, step(0.80, fract(uv.x * 3.6)) * 0.92);
		c *= fold;
		ro = 1.0;
	} else if (code == 8) {
		c = (own > 0 ? o : c_door) * mix(1.0, 0.62, smoothstep(0.40, 0.48, abs(fract(uv.x / 0.24) - 0.5)) * (1.0 - smoothstep(0.02, 0.10, far)));
		ro = 0.45;
	} else if (code == 9) {      // painted timber
		c = own > 0 ? o : c_wood;
		ro = 0.5;
	} else if (code == 10) {      // a roof of beaten clay
		c = vec3(0.400, 0.275, 0.175) * mix(0.82, 1.16, h1(floor(seed * 97.0)));
	} else if (code == 11) {      // cloth
		c = o;
		ro = 1.0;
		paint = 0.35;
	} else if (code == 16) {      // an awning, as each could get it: one dye, broad stripes, narrow ones, reeds tied side by side, or patched with what there was
		float how = h1(floor(seed * 761.0) + 3.0);
		vec3 raw = mix(PAL[0], PAL[13], 0.28);
		vec3 one = PAL[AWN[int(h1(floor(seed * 457.0) + 8.0) * 7.99)]];
		one = mix(one, vec3(dot(one, vec3(0.333)) * 1.5), 0.16);      // (the sun has had some of it)
		float w = fwidth(uv.x) * 0.7 + 1e-5;
		if (how < 0.28) {
			c = one;
		} else if (how < 0.50) {
			c = mix(raw, one, smoothstep(0.31 - w, 0.31 + w, abs(fract(uv.x / 1.24) - 0.5) * 1.24));
		} else if (how < 0.60) {
			c = mix(raw, one, 1.0 - smoothstep(0.05 - w, 0.05 + w, abs(fract(uv.x / 0.34) - 0.5) * 0.34));
		} else if (how < 0.82) {
			float k = 1.0 - smoothstep(0.004, 0.014, w);
			c = vec3(0.330, 0.225, 0.100) * mix(0.78, 1.20, h2(floor(vec2(uv.x / 0.022, uv.y / 0.9)) * vec2(1.0, 7.0)) * k + 0.5 * (1.0 - k));
			c *= 1.0 - 0.45 * k * (1.0 - smoothstep(0.012, 0.020, abs(fract(uv.y / 0.42) - 0.5) * 0.42));
		} else {
			vec2 g = vec2(uv.x / 0.86 + 0.37 * floor(uv.y / 0.62), uv.y / 0.62);
			float r = h2(floor(g) + floor(seed * 91.0));
			c = r < 0.45 ? raw : r < 0.70 ? one : r < 0.86 ? mix(raw, one, 0.45) : PAL[13] * 0.8;
			vec2 f = abs(fract(g) - 0.5);
			c *= 1.0 - 0.22 * smoothstep(0.46, 0.49, max(f.x, f.y)) * (1.0 - smoothstep(0.02, 0.08, w));
		}
		c *= mix(0.80, 1.12, vn(uv * 1.3 + seed * 60.0));
		ro = 1.0;
		paint = 0.0;
	} else if (code == 12) {      // glazed tiles
		c = own > 0 ? o : c_body;
		vec2 g = uv / 0.34;
		g.x += 0.5 * mod(floor(g.y), 2.0);
		float k = 1.0 - smoothstep(0.06, 0.22, far);
		c *= mix(1.0, 0.72 + 0.56 * h1(floor(g.x) + 57.0 * floor(g.y)), 0.55 * k);
		vec2 f = abs(fract(g) - 0.5);
		c = mix(c, vec3(0.30, 0.27, 0.22), smoothstep(0.44, 0.49, max(f.x, f.y)) * k * 0.7);
		ro = 0.20;
		sp = 0.6;
		paint = 0.0;
	} else if (code == 13) {
		c = vec3(0.830, 0.470, 0.090);
		me = 0.55;
		ro = 0.34;
		paint = 0.0;
	} else if (code == 17) {      // loose goods in a basket: grains near by, one colour from the lane
		float which = h1(floor(seed * 911.0) + float(own) * 7.0);
		c = GOODS[int(which * 11.99)];
		float gr = 1.0 - smoothstep(0.004, 0.016, far);
		c *= mix(1.0, 0.62 + 0.76 * h1(floor(uv.x / 0.013) + 71.0 * floor(uv.y / 0.013)), gr);
		ro = 0.95;
		paint = 0.0;
	} else if (code == 15) {      // a ribbed dome: one glaze, and on every rib a string of lozenges in another, white between the two; a band of them round the foot
		c = own > 0 ? o : c_body;
		vec3 two = own == 4 || own == 0 && c.g > c.b * 0.7 ? PAL[2] : PAL[3];
		vec3 white = vec3(0.60, 0.57, 0.50);
		float x = abs(fract(uv.x) - 0.5);
		float n = fract(uv.x * 0.5) < 0.5 ? 0.0 : 0.5;
		float y = uv.y;
		vec2 g = vec2(uv.x * 9.0, y * 46.0);
		g.x += 0.5 * mod(floor(g.y), 2.0);
		float k = 1.0 - smoothstep(0.10, 0.55, fwidth(g.x) + fwidth(g.y));
		float lz = x * 1.25 + abs(fract(y * 3.4 + n) - 0.5);
		float up_ = 1.0 - smoothstep(1.45, 1.70, y);
		vec3 base = c;
		c = mix(c, white, ink(lz - 0.335) * up_);
		c = mix(c, two, ink(lz - 0.270) * up_);
		c = mix(c, white, ink(lz - 0.115) * up_);
		c = mix(c, vec3(0.62, 0.36, 0.05), ink(lz - 0.060) * up_);
		if (y < 0.30) {      // the foot
			float b = abs(fract(uv.x * 1.5) - 0.5) * 1.5 + abs(y - 0.135) * 5.2;
			vec3 f_ = mix(two, white, ink(b - 0.56));
			f_ = mix(f_, base, ink(b - 0.34));
			c = mix(c, f_, 1.0 - smoothstep(0.255, 0.262, y));
			c = mix(c, white, ink(abs(y - 0.262) - 0.012));
		}
		c *= mix(1.0, 0.70 + 0.60 * h1(floor(g.x) + 57.0 * floor(g.y)), 0.60 * k);      // (no two tiles have come out of the kiln alike)
		vec2 e = abs(fract(g) - 0.5);
		c = mix(c, vec3(0.20, 0.18, 0.15), smoothstep(0.43, 0.49, max(e.x, e.y)) * k * 0.65);
		c *= mix(0.42, 1.0, smoothstep(0.0, 0.060, 0.5 - x));      // (the furrow: soot, and what the pigeons leave)
		c = mix(c, vec3(0.200, 0.170, 0.130), 0.34 * smoothstep(0.50, 0.85, vn(vec2(uv.x * 3.1, y * 0.9) + seed * 71.0)));
		ro = mix(0.26, 0.52, vn(vec2(uv.x * 5.0, y * 7.0)));
		sp = 0.5;
		paint = 0.0;
	} else {      // what lies drying on a roof
		c = o * mix(0.55, 1.35, h1(floor(uv.x * 11.0) + 91.0 * floor(uv.y * 11.0)));
		paint = 0.0;
	}
	if (paint > 0.0) {
		float thin = smoothstep(1.12, 1.70, l + slow * 0.5);
		vec2 at = uv + vec2(seed * 613.0, seed * 211.0);
		float a1 = vn(at * 0.42);
		float a2 = vn(at * vec2(1.7, 1.1) + 9.0);
		c *= mix(1.0, clamp(l, 0.45, 1.6), 0.72) * (1.0 + slow * 0.42) * mix(0.76, 1.22, h1(floor(seed * 251.0)));
		c *= mix(vec3(0.95, 0.98, 1.04), vec3(1.06, 1.00, 0.93), h1(floor(seed * 389.0)));
		c = mix(c, c * 0.55 + vec3(0.30, 0.26, 0.20), thin * 0.40 * paint);
		if (code == 1 || code == 2) {
			c *= mix(0.76, 1.18, a1 * 0.55 + a2 * 0.45);      // (coat over coat, one man's bucket thinner than the next one's)
			vec3 under = mix(vec3(0.420, 0.330, 0.235), vec3(0.270, 0.155, 0.090), a2);      // (where it has come off: old lime, and the earth the house is made of)
			// it breaks where damp and rain get at it (low down and along thin seams), in fine plaster flakes rather than cowhide blotches
			float near = 1.0 - smoothstep(0.02, 0.11, far);
			float damp = smoothstep(2.4, 0.25, tall);
			float fine_a = vn(at * vec2(1.35, 1.15) + 17.0);
			float loss = a1 * 0.34 + fine_a * 0.34 + a2 * 0.32 + 0.19 * damp + 0.14 * (vn(at * vec2(3.1, 2.7)) - 0.5) + 0.12 * (vn(at * vec2(6.3, 5.3)) - 0.5) * (1.0 - smoothstep(0.12, 0.40, far)) + 0.08 * (vn(at * vec2(13.0, 11.0)) - 0.5) * (1.0 - smoothstep(0.05, 0.17, far)) + near * (0.055 * (vn(at * vec2(37.0, 31.0)) - 0.5) + 0.09 * clamp(1.0 - l, -0.6, 0.6));
			float wl = fwidth(loss) * 0.7 + mix(0.012, 0.005, near);
			float gone = smoothstep(0.805 - wl, 0.805 + wl, loss);
			vec3 rough = texture(alb, uv.yx / 0.83 + 0.37).rgb;
			float lr = dot(rough, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
			c = mix(c, c * 1.14 + vec3(0.06, 0.055, 0.048), smoothstep(0.755, 0.795, loss) * near * 0.42);
			// first the coat before this one shows, sun-chalked and paler, not stark beige; bare earth shows only in the middle of a damp low hole
			vec3 before = mix(c * 1.16 + vec3(0.045, 0.048, 0.044), vec3(0.460, 0.435, 0.385) * clamp(l, 0.65, 1.15), 0.18 + 0.24 * a2);
			float core = smoothstep(0.915 - wl, 0.915 + wl, loss + 0.14 * smoothstep(1.5, 0.15, tall));
			c = mix(c, before, gone * 0.62);
			c = mix(c, mix(under * mix(1.0, clamp(lr * lr, 0.45, 1.7), near), before, 0.32 * near * smoothstep(1.02, 1.25, lr)), core * 0.78);
			// where the rain runs off a sill and off the roof's edge: a hand wide, darkest at the top and gone before the next storey; from afar only the storeys are left of it
			float drip = fract((tall - 1.62) / 2.95);
			float run = smoothstep(0.50, 0.86, vn(vec2(at.x * 6.1, at.y * 0.12)) * 0.55 + vn(vec2(at.x * 15.0, at.y * 0.20)) * 0.45);
			float here = smoothstep(0.30, 0.72, vn(vec2(at.x * 0.45, floor((tall - 1.62) / 2.95) * 3.7 + seed * 31.0)));
			run = mix(run, 0.16, smoothstep(0.05, 0.16, far));
			c = mix(c, c * vec3(0.40, 0.37, 0.34), run * here * smoothstep(0.45, 1.0, drip) * 0.75);
			// a man's reach, and a day's: limed from one ladder, then from the next
			vec2 lad = vec2(at.x / 2.7 + 0.35 * (vn(at * 0.9) - 0.5), at.y / 1.9 + 0.35 * (vn(at * 0.8 + 40.0) - 0.5));
			c *= 0.90 + 0.20 * h2(floor(lad) + floor(seed * 777.0));
			float fresh = smoothstep(0.0, 0.62, h1(floor(seed * 541.0) + 2.0));      // (this year's coat, or the one from five years ago)
			c = mix(dot(c, vec3(0.30, 0.55, 0.15)) * vec3(1.10, 1.0, 0.86), c, mix(0.50, 1.0, fresh));
			c = mix(c, vec3(0.240, 0.150, 0.090) * l, smoothstep(2.8, 0.7, tall + a2 * 1.6) * 0.60);      // (dust and mud, as high as a cart throws it)
		}
		if (code == 10) c *= mix(0.72, 1.22, vn(wp_.xz * 0.35)) * mix(0.8, 1.1, vn(wp_.xz * 1.7));
	}
	ALBEDO = c;
	METALLIC = me;
	NORMAL_MAP = panes > 0.5 ? vec3(0.5 + tip, 1.0) : texture(nrm, uv / 2.6).rgb;
	NORMAL_MAP_DEPTH = panes > 0.5 ? 1.0 : 0.55 * max(paint, 0.15);
	ROUGHNESS = ro;
	SPECULAR = sp;
	EMISSION = em;
}
