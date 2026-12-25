shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled, ambient_light_disabled, fog_disabled;
// THE RIFT BY NIGHT, FROM AFAR (the owner, 2026-12-24: "the rift flora is bioluminescent, so we may want some distant bioluminescent
// LOD at night"). The Rift's plants light themselves, but a plant is drawn no farther than 1,500 m from the eye. Past that the woods
// are painted on the ground, and at night they were black. This is their light and nothing else, laid over the ground's own pieces in
// the Rift, only by night (xanadu/xa_rift_glow.gd sets it as their overlay): by day, and everywhere else, it does not exist.
//
// EACH LIGHT IS A TREE. Which cell of the plants' lattice holds a tree, where in the cell it stands, of which kind it is and how large, are
// dice thrown from the cell's place alone (xanadu/xa_flora.gd _compute, _tree_species, _west_tree). They are thrown here again, to the
// bit, so the light one walks up to is the tree that stands there, and a tree that is drawn already is not lit twice.
// KEEP IN STEP with those three and with KRand and Smp.vnoise2: tests/xanadu_rift_glow_test.gd compares them.

uniform vec2 noise_off = vec2(0.0);      // the ground's: the floating origin, scene metres
uniform float morph_on = 1.0;            // the ground's: the rings' heights run into each other
uniform sampler2D codes : filter_nearest, repeat_disable;      // the west's regions (xanadu/xa_west.gd): 1 the Rift's rim, 2 the Rift
uniform vec4 codes_box = vec4(0.0, 0.0, 1.0, 1.0);             // their box, scene metres
uniform float gill = 0.0;                // the energy of the plants' two lights at this hour (rift/rf_station_look.gd): the gills'
uniform float lamp = 0.0;                // and the lanterns'
uniform vec3 stood = vec3(0.0);          // the lattice of plants that stands now: its middle (scene metres) and its reach (0: none stands)
uniform float haze = 0.0;                // the air's fog, 1/m: light is dimmed by it as all else is

const uint SEED = 20261201u;             // ov_flora.gd SEED
const float CELL = 12.0;                 // TREE_CELL
const float NEAR = 260.0;                // HERO_R: from here on out the lattice leaves trees out
const float CROWN = 11.0;                // how high a tree's light hangs, m
const vec3 GILL_C = vec3(0.071, 1.290, 0.842);     // the two lights' colours at a brightness of one
const vec3 LAMP_C = vec3(2.070, 0.775, 0.062);

varying vec3 v_w;
varying vec3 v_n;
varying vec2 v_clim;
varying float v_wet;

void vertex() {
	// (the ground's own lines, esper/es_ground.gdshader)
	if (morph_on > 0.5 && CUSTOM3.y > 0.0) {
		vec3 wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 ce = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
		float ring_e = 256.0 * CUSTOM3.y;
		float dc = max(abs(wv.x - ce.x), abs(wv.z - ce.z));
		VERTEX.y += CUSTOM3.x * smoothstep(0.655 * ring_e, 0.725 * ring_e, dc);
	}
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// (a hair nearer the eye than the ground it lies on, so the two never fight: the pieces are laid without a turn or a scale)
	VERTEX += (CAMERA_POSITION_WORLD - v_w) * 1.0e-4;
	v_n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_clim = UV;
	v_wet = COLOR.r;
}

// KRand (tests/rand/krand.gd)
uint mix32(uint h) {
	h ^= h >> 16u;
	h *= 0x85EBCA6Bu;
	h ^= h >> 13u;
	h *= 0xC2B2AE35u;
	return h ^ (h >> 16u);
}
uint kstep(uint h, uint v) {
	h = (h ^ v) * 0x9E3779B1u;
	return (h << 13u) | (h >> 19u);
}
uint kcell(uint sd, vec2 c) {
	return mix32(kstep(kstep(kstep(sd ^ 0x2545F491u, uint(int(c.x))), uint(int(c.y))), 0x51EDu) ^ 3u);
}
float unit(uint u) {
	return float(u) * (1.0 / 4294967296.0);
}

// Smp.vnoise2 (krator/biome_testbed_sampler.gd)
float h01(uint n) {
	n &= 0x7FFFFFFFu;
	n = ((n ^ (n >> 13u)) * 1274126177u) & 0x7FFFFFFFu;
	return float((n ^ (n >> 16u)) & 0xFFFFFFu) * (1.0 / 16777216.0);
}
float field(vec2 p, uint salt) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint n = uint(int(i.x)) * 374761393u + uint(int(i.y)) * 668265263u + salt * 1442695041u;
	return mix(mix(h01(n), h01(n + 374761393u), u.x), mix(h01(n + 668265263u), h01(n + 374761393u + 668265263u), u.x), u.y);
}

// the share of a ground cell that bears a tree, by its stand (_west_tree)
float grove(vec2 at) {
	return mix(0.04, 0.30, smoothstep(0.30, 0.72, field(at / 120.0, 1327u)));
}

// one tree's light towards an eye whose ray meets the ground at a sine of s: square metres at an energy of one. Measured on the plants'
// own meshes (their grown form, which the lattice scales), a fit for each: lacecap, frill, maw and reef by their gills, the lantern tree
// and the hood palm by their pods; the comb and the table pine have none
float light_of(int kind, bool hot, float s) {
	if (hot) {
		if (kind == 0) return 0.35 * exp(-7.2 * s);
		if (kind == 1) return 0.278 + s * (0.256 - 0.379 * s);
		if (kind == 2) return 0.274 + s * (0.233 - 0.074 * s);
		return 0.353 + s * (0.870 - 0.708 * s);
	}
	if (kind == 0) return max(0.97 - s * (0.41 + 0.53 * s), 0.0);      // (its crown hides the pods from above)
	if (kind == 1) return max(0.254 - s * (0.513 - 0.272 * s), 0.0);
	return 0.0;
}

void fragment() {
	ALBEDO = vec3(0.0);
	float eye = length(VERTEX);
	float t = v_clim.y * 63.75 - 40.0;
	// (the plants that stand at the eye have their own light, and none grows in the cold: _west_tree)
	if (eye < 150.0 || v_clim.x < 0.0 || t <= -6.0) {
		discard;
	}
	float far = exp(-haze * eye);
	vec2 q = v_w.xz + noise_off;
	vec3 n = normalize(v_n);
	float s = max(dot(normalize(CAMERA_POSITION_WORLD - v_w), n), 0.0);
	float open = n.y / max(s, 0.05);         // a square metre of the map in the pixel's own plane
	// (a light hangs in the crown: the ray meets it before it meets the ground)
	vec2 g = q - normalize(v_w - CAMERA_POSITION_WORLD).xz * (CROWN * min(open, 8.0));
	vec2 ax = dFdx(g);
	vec2 ay = dFdy(g);
	// WHERE THE RIFT'S PLANTS GROW: its country and a third of its rim, whose edge wavers (_rift_w)
	vec2 w = g + (vec2(field(g / 90.0, 4513u), field(g / 90.0, 4517u)) - 0.5) * 400.0;
	w = (w - codes_box.xy) / (codes_box.zw - codes_box.xy);
	float code = clamp(w, 0.0, 1.0) == w ? floor(textureLod(codes, w, 0.0).r * 255.0 + 0.5) : 0.0;
	float share = code == 2.0 ? 1.0 : (code == 1.0 ? 0.34 : 0.0);
	float mm = v_clim.x * 4080.0;
	if (share <= 0.0) {
		discard;
	}
	float hot = clamp(0.5 * (t - 18.0), 0.0, 1.0);
	float dry = 1.0 - smoothstep(0.90, 0.985, v_wet);
	vec3 sum = vec3(0.0);
	// THE TREES, where the lattice does not draw them
	float live = smoothstep(3.0, 8.0, t) * mix(0.45, 1.0, smoothstep(350.0, 900.0, mm)) * step(0.922, n.y) * dry;
	if (live > 0.0 && eye > 700.0) {
		// the pixel's foot on the ground is long where the ground runs away from the eye: up to four looks along it
		bool across = dot(ax, ax) > dot(ay, ay);
		vec2 la = across ? ax : ay;
		float lng = length(la);
		float dt = ax.x * ay.y - ax.y * ay.x;
		dt = abs(dt) > 1.0e-6 ? dt : 1.0e-6;
		float looks = clamp(ceil(lng / 8.0), 1.0, 4.0);
		float dots = 1.0 - smoothstep(0.45, 1.10, lng / looks / CELL);        // each tree its own light, until a look holds a tree and more
		float px = 2.0 * VERTEX.z / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
		float spot = looks / (1.78 * px * px);
		vec3 one = vec3(0.0);
		for (float i = 0.5; dots > 0.0 && i < looks; i += 1.0) {
			vec2 p = g + la * (i / looks - 0.5);
			vec2 c = floor(p / CELL);
			uint h = kcell(SEED + 3u, c);
			vec2 at = (c + 0.1 + 0.8 * vec2(unit(h), unit(mix32(h + 1u)))) * CELL;
			vec2 d = at - p;
			vec2 dp = vec2(ay.y * d.x - ay.x * d.y, ax.x * d.y - ax.y * d.x) / dt;
			dp *= across ? vec2(looks, 1.0) : vec2(1.0, looks);
			float k = max(1.0 - dot(dp, dp) / 1.7, 0.0);
			float u = unit(mix32(h + 3u));
			if (k <= 0.0 || u > 0.30) {
				continue;
			}
			float r = distance(at, stood.xy);
			if (r <= stood.z && unit(mix32(h + 2u)) <= 1.0 - 0.66 * smoothstep(NEAR, stood.z, r)) {
				continue;      // (it stands there)
			}
			uint hw = kcell(SEED + 1321u, floor(at / 3.0));
			float pt = grove(at);
			if (unit(hw) >= share || u > pt * live) {
				continue;
			}
			bool warm = t + (unit(mix32(hw + 3u)) - 0.5) * 2.0 > 19.0;
			float kf = unit(mix32(h + 4u)) < 0.65 ? field(at / 160.0, 1361u) : unit(mix32(hw + 2u));
			float stage = unit(mix32(h + 11u));
			float uz = unit(mix32(h + 6u));
			float size = stage < 0.18 ? 0.519 + 0.149 * uz : (stage > 0.78 ? 1.217 + 0.256 * uz : 0.86 + 0.28 * uz);      // (_append_staged_tree)
			float l = light_of(clamp(int(kf * 4.0), 0, 3), warm, s) * size * size / (1.0 + 0.57 * pt / max(s, 0.05));
			one += (warm ? gill * GILL_C : lamp * LAMP_C) * (l * k * k);
		}
		// and past that their mean, stand by stand
		float r0 = distance(g, stood.xy);
		float left = r0 <= stood.z ? 0.66 * smoothstep(NEAR, stood.z, r0) : 1.0;
		float m = grove(g) * live;
		vec3 all = hot * gill * GILL_C * (0.06 * exp(-7.2 * s) + 0.242 + s * (0.31 - 0.27 * s)) + (1.0 - hot) * lamp * LAMP_C * (0.17 * max(0.97 - s * (0.41 + 0.53 * s), 0.0) + 0.33 * max(0.254 - s * (0.513 - 0.272 * s), 0.0));
		all *= share * m * left * 1.066 / (CELL * CELL) * open / (1.0 + 0.57 * m / max(s, 0.05));
		sum += mix(all, one * spot / looks, dots) * smoothstep(700.0, 1000.0, eye);
	}
	// WHAT LIES ON THE GROUND, past the 190 m it is drawn to: the slime mats and the thornwhips, in patches (_west_cluster)
	float low = hot * step(550.0, mm) * step(0.857, n.y) * dry * smoothstep(150.0, 240.0, eye);
	if (low > 0.0) {
		low *= share * mix(0.05, 0.30, smoothstep(0.34, 0.70, field(q / 38.0, 1367u))) * 0.00114 * n.y / (s + 0.35);
		sum += gill * GILL_C * low;
	}
	ALBEDO = sum * far;
}
