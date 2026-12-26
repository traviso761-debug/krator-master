// THE WILDFLOWERS AS PLANTS (krator/wildflowers: flower_plants.gd makes the meshes and says what lies in their vertices, wildflowers.gd stands
// them). A plant is one instance: where it stands, how tall it is, how broad its heads, how many of its stems it has, its colour and a number.
// All the rest is worked out here from that number, the same for the mesh in the round (shaders/wildflower_plant) and the one of cards
// (shaders/wildflower_card, which defines FLOWER_CARD), so the two stand alike and one can take the other's place.
//   the instance's basis   x its yaw, its length a head's radius (m); y the plant's height (m); z as long as x and up to twice, by how
//                          many of its stems stand
//   INSTANCE_CUSTOM.rgb    its flowers' colour (linear); .a the style times 4 and the form (0 daisy, 1 poppy, 2 star, 3 spike), and its number
#include "res://shaders/lib/klight.gdshaderinc"
#define NG_TUFTS
#include "res://shaders/lib/near_ground.gdshaderinc"

uniform vec3 stream_origin = vec3(0.0);          // the local frame's zero in the scene's
uniform vec2 reach = vec2(0.0, 10.0);            // metres from the eye this mesh is drawn from and to, a plant here and a plant there
uniform vec2 fade = vec2(46.0, 58.0);            // and where the ring thins out
uniform float ng_on = 0.0;                       // 1: the near ground (krator/near_ground.gd lend) says how high the ground stands
uniform vec3 ng_eye = vec3(0.0);
uniform vec3 sun_w = vec3(0.0, 1.0, 0.0);
uniform float px_angle = 0.0013;                 // radians a pixel covers
uniform float thread = 0.36;                     // half of what a stem is drawn at least, in pixels
uniform vec3 leaf_col = vec3(0.075, 0.125, 0.034);      // linear, as those below: its stems and leaves where no biome says (ng_on)
uniform sampler2D bs_map_id : filter_nearest, repeat_disable;      // the biomes' map and their table (krator/biome_soils.gd): the grass's green there
uniform sampler2D bs_rules : filter_nearest, repeat_disable;
uniform vec4 bs_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform int bs_pairs = 0;
uniform vec2 noise_off = vec2(0.0);              // the local frame's zero in the scene's, as the grass is told it
uniform vec3 eye_daisy = vec3(0.82, 0.42, 0.012);
uniform vec3 eye_poppy = vec3(0.010, 0.007, 0.010);
uniform vec3 eye_pastel_daisy = vec3(0.86, 0.66, 0.20);
uniform vec3 eye_pastel_poppy = vec3(0.12, 0.055, 0.085);
uniform vec3 eye_opal_daisy = vec3(0.86, 0.60, 0.22);
uniform vec3 eye_opal_poppy = vec3(0.012, 0.030, 0.055);
uniform float hue_drift = 0.0;                   // the psychedelic carpets' slow turn of every hue
uniform float irid = 0.0;                        // the iridescent flowers' sheen (the opalescent have it always)

varying vec3 v_col;                              // its flowers' colour, on a stem or a leaf the plant's green
varying vec4 v_at;                               // the part, in quarters; metres over the ground; how open to the sky; the sun that reaches it past its neighbours
varying vec4 v_uv;                               // UV, UV2
varying vec4 v_id;                               // the form, the style, the plant's number, the stem's
varying vec3 v_side;                             // (view) the way across a head's square or a spike's ribbon
varying vec2 v_reg;

float fw_h(float a, float b) {
	return fract((a * 57.31 + b * 0.7548777 + 0.37) * (a * 13.71 + b * 1.324718 + 2.9));
}

vec3 fw_turn(vec3 v, vec3 x, vec3 y, vec3 z) { return x * v.x + y * v.y + z * v.z; }

void vertex() {
	int part = int(COLOR.r * 4.0 + 0.5);
	float t = COLOR.g;
	float k = floor(COLOR.b * 8.0 + 0.5);
	float code = floor(INSTANCE_CUSTOM.a + 0.001);
	float style = floor(code * 0.25 + 0.001);
	float form = code - style * 4.0;
	float num = fract(INSTANCE_CUSTOM.a);
	float hr = length(MODEL_MATRIX[0].xyz);
	float H = length(MODEL_MATRIX[1].xyz);
	float many = clamp(length(MODEL_MATRIX[2].xyz) / max(hr, 1.0e-5) - 1.0, 0.0, 1.0);
	vec3 toe = MODEL_MATRIX[3].xyz;
	vec3 cam = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
	float d = distance(toe, cam);
	bool spike = form > 2.5;
	bool low = part == 1 && t < 0.01;            // a leaf at its foot
	float stems = spike ? 3.0 : 5.0;
	// which of the two meshes it is drawn with, how far out the ring still has it, how many stems it has
	float at = d * (1.0 + 0.16 * (fw_h(num, 31.0) - 0.5));
	bool here = at >= reach.x && at < reach.y && (low ? k < 3.5 + 4.0 * many : k < 0.5 + stems * many);
	float stalk = spike ? 0.0034 : 0.0019 + 0.0010 * fw_h(num, k + 21.0);
	float least = d * px_angle * thread;
#ifdef FLOWER_CARD
	// (a stalk thinner than a pixel is drawn a pixel wide: the fewer of them, or a drift is a hedge from forty steps off)
	here = here && (part != 0 || spike || fw_h(num * 1.7 + 0.3, k + 41.0) < 1.9 * stalk / least + 0.40 * smoothstep(24.0, 11.0, d));
#endif
	float size = 1.0 - smoothstep(fade.x, fade.y, d * (0.90 + 0.20 * fw_h(num, 7.0)));
	if (!here || size <= 0.01) {
		VERTEX = vec3(0.0, 0.0, 1.0);
		NORMAL = vec3(0.0, 1.0, 0.0);
	} else {
		hr *= size;
		H *= size;
		vec2 s = toe.xz + mod(stream_origin.xz, 256.0);
		float a1 = fw_h(num, k + 1.0);
		float a2 = fw_h(num, k + 11.0);
		float a3 = fw_h(num, k + 21.0);
		float first = step(k, 0.5);
		// the ground it stands on, with the lumps the near ground lays there
		vec3 gn = vec3(0.0, 1.0, 0.0);
		vec4 shade = vec4(1.0);
		float y = toe.y;
		if (ng_on > 0.5 && ng_reach.z > 0.0 && d < 0.94 * ng_reach.y) {
			float leave;
			vec4 w4;
			float land = ng_land(s, gn, leave, w4) + ng_relief(s, toe.xz, d);
			y = mix(land, y, smoothstep(0.80, 0.94, d / ng_reach.y));
			shade = textureLod(ng_wide_shade, s / NG_WIDE, 0.0);
			k_sun_shade = shade.b;
		} else {
			k_sun_shade = klight_sun(toe);
		}
		// the wind's gusts walk over the flowers as over the grass (near_grass)
		vec2 blow = normalize(atm_wind + vec2(1.0e-3, 0.0));
		float gust = ng_vn(s - blow * atm_time * 2.6, 12, 91) * 0.65 + ng_vn(s - blow * atm_time * 2.6, 34, 4) * 0.35;
		float push = 0.05 + (0.16 + 0.30 * clamp(atm_gust_amp, 0.0, 1.5)) * gust * gust + 0.018 * sin(atm_time * (2.4 + 2.2 * a1) + a2 * 40.0);
		// its stem: out from the root, up and over
		float ang = num * 43.98 + k * 2.39996 + (a1 - 0.5) * 0.9;
		vec3 dir = vec3(cos(ang), 0.0, sin(ang));
		float lean = mix(0.16 + 0.36 * a2, 0.04 + 0.13 * a2, first) * (spike ? 0.55 : 1.0);
		float tall = H * mix(spike ? mix(0.48, 0.86, a3) : mix(0.55, 0.97, a3), 1.0, first);
		vec3 over = vec3(blow.x, 0.0, blow.y) * push;
		vec3 root = dir * (0.008 + 0.030 * a1) * (1.0 - 0.7 * first);
		root.y = -dot(gn.xz, root.xz) / max(gn.y, 0.3) - 0.012;
		float tt = t * (0.35 + 0.65 * t);
		vec3 p = root + (dir * lean + over) * tall * tt + vec3(0.0, tall * t * (1.0 - 0.16 * lean * t - 0.5 * push * push * t), 0.0);
		vec3 up = normalize((dir * lean + over) * (0.35 + 1.30 * t) + vec3(0.0, 1.0 - 0.32 * lean * t, 0.0));
		// the eye that looks (the sun's, when it is its shadow that is drawn)
		vec3 eye = PROJECTION_MATRIX[3][3] > 0.5 ? INV_VIEW_MATRIX[2].xyz : normalize(INV_VIEW_MATRIX[3].xyz - toe - p);
		vec3 x = normalize(cross(up, abs(up.z) > 0.9 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0)));
		vec3 z = cross(x, up);
		vec3 n = NORMAL;
		vec3 v = VERTEX;
		float open = COLOR.a;
		v_side = vec3(1.0, 0.0, 0.0);
		if (part == 0) {
			float r = max(stalk * size, least);
#ifdef FLOWER_CARD
			vec3 w = normalize(cross(up, eye) + vec3(1.0e-5));
			p += w * v.x * r;
			n = normalize(eye * 0.6 + sun_w + vec3(0.0, 0.25, 0.0));      // (what a round one shows of its lit side)
			v_side = w;
#else
			p += fw_turn(v, x, up, z) * r;
			n = fw_turn(n, x, up, z);
#endif
		} else if (part == 1) {
			float b = low ? num * 91.3 + k * 2.39996 + (a2 - 0.5) * 1.1 : ang + 2.1 * (a3 - 0.5) + 1.2;
			vec3 out_ = vec3(cos(b), 0.0, sin(b));
			vec3 side = vec3(-out_.z, 0.0, out_.x);
			float l = clamp(H * (spike ? 0.24 : 0.34), 0.045, 0.19) * UV2.y * (0.62 + 0.38 * many) * size;
			if (part == 1 && t > 0.98) {         // (the green cup of a bud)
				p += fw_turn(v, x, up, z) * hr * 0.55;
				n = fw_turn(n, x, up, z);
			} else {
				if (low) {
					p = root * 0.4 + vec3(0.0, 0.010, 0.0);
				}
				vec3 q = (side * v.x + out_ * v.z) * l;
				q.y = v.y * l - (low ? dot(gn.xz, q.xz) / max(gn.y, 0.3) : 0.0);
				p += q;
				n = side * n.x + vec3(0.0, n.y, 0.0) + out_ * n.z;
				v_side = side;
			}
		} else if (part == 4) {
			float r = hr;
#ifdef FLOWER_CARD
			vec3 w = normalize(cross(up, eye) + vec3(1.0e-5));
			p += w * v.x * max(r, d * px_angle);
			n = normalize(eye + up * 0.35);
			v_side = w;
#else
			p += fw_turn(v, x, up, z) * r;
			n = fw_turn(n, x, up, z);
#endif
		} else {
			// a head: it looks up, out from the others and half toward the sun, no two the same way
			vec3 sun = normalize(vec3(sun_w.x, max(sun_w.y, 0.30), sun_w.z));
			vec3 ax = normalize(up * 0.55 + vec3(0.0, 0.42, 0.0) + dir * (0.10 + 0.50 * a3) * (1.0 - 0.6 * first) + sun * 0.50 + vec3(a1 - 0.5, 0.0, a2 - 0.5) * 0.55);
			// (far off a little to the eye, or a drift seen flat along the ground loses its colour)
			ax = normalize(mix(ax, eye, 0.40 * smoothstep(9.0, 34.0, d)));
			x = normalize(cross(ax, vec3(cos(ang * 1.7), 0.02, sin(ang * 1.7))));
			z = cross(x, ax);
			float r = hr * mix(mix(0.70, 1.0, a1), 1.0, first);
#ifdef FLOWER_CARD
			r *= UV2.y;
#endif
			r = max(r, d * px_angle * 0.9);
			p += fw_turn(v, x, ax, z) * r;
			n = fw_turn(n, x, ax, z);
			v_side = x;
		}
		vec3 w = vec3(toe.x, y, toe.z) + p;
		float over_ = max(p.y + dot(gn.xz, p.xz) / max(gn.y, 0.3), 0.0);
		// low down it stands among the grass and its own leaves
		open *= mix(0.40, 1.0, smoothstep(0.0, 0.26, over_)) * mix(shade.g, 1.0, smoothstep(0.0, 0.3, over_));
		float sun_in = mix(0.42, 1.0, smoothstep(0.01, 0.24, over_)) * mix(mix(0.45, 1.0, shade.r), 1.0, smoothstep(0.02, 0.22, over_));
		v_at = vec4(COLOR.r, over_, open, sun_in * mix(0.55, 1.0, COLOR.a));
		v_col = INSTANCE_CUSTOM.rgb * (0.90 + 0.20 * a2);
		if (part < 2) {
			v_col = leaf_col;
			if (ng_on > 0.5) {
				vec2 pair = textureLod(bs_map_id, (toe.xz + noise_off - bs_box.xy) * bs_box.zw, 0.0).rg * 255.0;
				vec4 pr = texelFetch(bs_rules, ivec2(0, bs_pairs + int(pair.x + 0.5)), 0);
				vec3 g = texelFetch(bs_rules, ivec2(38, int((pair.y < 128.0 ? pr.x : pr.y) + 0.5)), 0).rgb;
				// (fresher than the blades round it, and never the straw or the rust some biomes' grass is)
				v_col = mix(g * 1.7, leaf_col * dot(g, vec3(0.3, 0.6, 0.1)) / 0.098 * 1.7, 0.45);
			}
			v_col *= 0.86 + 0.28 * a2;
		}
		v_uv = vec4(UV, UV2);
		v_id = vec4(form, style, num, a1);
		v_reg = s;
		v_side = (VIEW_MATRIX * vec4(v_side, 0.0)).xyz;
		VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
	}
}

// a hue turned by a (radians) in YIQ: its brightness stays
vec3 hue_turn(vec3 c, float a) {
	mat3 to_yiq = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));
	mat3 to_rgb = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));
	vec3 yiq = to_yiq * c;
	yiq.yz = vec2(yiq.y * cos(a) - yiq.z * sin(a), yiq.y * sin(a) + yiq.z * cos(a));
	return max(to_rgb * yiq, vec3(0.0));
}

// a petal's own colour: f from its throat to its tip, c across it (-1 to 1), own its number
vec3 fw_petal(vec3 col, float form, float style, float f, float c, float own) {
	col *= 0.88 + 0.22 * own;
	float vein = 0.5 + 0.5 * sin(c * (form < 0.5 ? 7.0 : 19.0) + sin(f * 5.0 + own * 6.0) * 0.8);
	if (form < 0.5) {              // a ray: two furrows along it, greenish at its foot
		col *= mix(0.86, 1.04, vein) * mix(0.80, 1.05, smoothstep(0.0, 0.55, f));
		return mix(col * vec3(0.80, 0.86, 0.50), col, smoothstep(0.02, 0.28, f));
	}
	if (form < 1.5) {              // a poppy's: veined like silk, a dark blotch at its foot, paler where it is thinnest
		vec3 dark = style > 1.5 ? eye_opal_poppy : (style > 0.5 ? eye_pastel_poppy : eye_poppy);
		col *= mix(0.91, 1.03, vein) * mix(0.72, 1.10, smoothstep(0.10, 0.95, f));
		return mix(mix(dark, col, 0.25), col, smoothstep(0.14, 0.34, f + 0.06 * vein));
	}
	// a star's: glossy, deeper toward its foot
	col *= mix(0.92, 1.03, vein);
	return mix(col * vec3(1.0, 0.72, 0.42), col, smoothstep(0.05, 0.50, f));
}

// the eye: r from its middle out
vec3 fw_eye(vec3 col, float form, float style, float r, float a) {
	vec3 e;
	if (form < 0.5) {
		e = style > 1.5 ? eye_opal_daisy : (style > 0.5 ? eye_pastel_daisy : eye_daisy);
		e = mix(e * vec3(0.72, 0.86, 0.60), e, smoothstep(0.1, 0.7, r));
	} else if (form < 1.5) {
		e = style > 1.5 ? eye_opal_poppy : (style > 0.5 ? eye_pastel_poppy : eye_poppy);
		e = mix(vec3(0.075, 0.105, 0.040), e, smoothstep(0.30, 0.60, r));
	} else {
		e = mix(vec3(0.20, 0.24, 0.03), col * vec3(1.0, 0.66, 0.30), smoothstep(0.0, 0.8, r));
	}
	return e * (0.78 + 0.34 * step(0.5, fract(a * 9.0 + r * 5.0)) * step(0.2, r));
}

void fragment() {
	int part = int(v_at.x * 4.0 + 0.5);
	float form = floor(v_id.x + 0.5);
	float style = floor(v_id.y + 0.5);
	vec3 col = vec3(0.0);
	float f = v_uv.y;
	float c = v_uv.x * 2.0 - 1.0;
	float thru = 0.0;              // how much light comes through it
	float gloss = 0.0;
	bool bloom = part == 2 || part == 4;
	NORMAL = normalize(NORMAL);
	if (part == 0) {
		col = v_col * mix(vec3(0.80, 0.78, 0.70), vec3(1.25, 1.15, 0.95), smoothstep(0.0, 0.8, f));
	} else if (part == 1) {
		col = v_col * mix(vec3(0.72, 0.80, 0.70), vec3(1.30, 1.18, 0.85), f) * (0.82 + 0.36 * v_uv.z);
		col *= mix(1.30, 1.0, smoothstep(0.02, 0.16, abs(c)));
		thru = 0.55;
	} else if (part == 3) {
		col = fw_eye(v_col, form, style, f, v_uv.x);
	} else if (part == 2) {
		thru = 0.85;
		gloss = form > 1.5 ? 0.35 : 0.0;
#ifdef FLOWER_CARD
		// the head drawn on its square: which petal, how far along it, how far across
		vec2 q = v_uv.xy * 2.0 - 1.0;
		float r = length(q);
		float a = atan(q.y, q.x) / 6.2831853;
		if (v_uv.w < 0.6) {        // a bud
			if (r > 0.80) {
				discard;
			}
			col = mix(leaf_col * 1.2, v_col, smoothstep(0.10, 0.45, 0.6 - r));
		} else {
			float n = form < 0.5 ? 13.0 + floor(v_id.w * 5.0) : (form < 1.5 ? 4.0 : 5.0);
			float g = a * n + v_id.w * 7.0;
			float own = fract(floor(g) * 0.618 + v_id.w * 3.7);
			c = fract(g) * 2.0 - 1.0;
			float eye_r = form < 0.5 ? 0.25 : (form < 1.5 ? 0.15 : 0.19);
			float edge = form < 0.5 ? 0.80 - 0.55 * smoothstep(0.80, 1.0, r / (0.90 + 0.10 * own)) - 0.25 * smoothstep(0.45, 0.20, r)
				: (form < 1.5 ? 3.0 * (1.0 - smoothstep(0.86, 1.0, r + 0.10 * abs(c) * abs(c))) : 1.02 - 0.85 * smoothstep(0.62, 1.0, r) - 0.12 * smoothstep(0.5, 0.2, r));
			if (r > eye_r && (abs(c) > edge || r > 1.0)) {
				discard;
			}
			f = clamp((r - eye_r) / (1.0 - eye_r), 0.0, 1.0);
			col = r < eye_r ? fw_eye(v_col, form, style, r / eye_r, a) : fw_petal(v_col, form, style, f, c, own);
			bloom = r >= eye_r;
			thru *= step(eye_r, r);
			// a cup, or a shield: each petal leans its own way
			vec3 across = normalize(cross(NORMAL, v_side));
			vec3 out_ = (v_side * q.x + across * q.y) / max(r, 0.05);
			NORMAL = normalize(NORMAL - out_ * (form < 0.5 ? 0.18 * (own - 0.4) : 0.55 * r) + across * 0.0);
		}
#else
		col = fw_petal(v_col, form, style, f, c, v_uv.z);
#endif
	} else {
		thru = 0.45;
#ifdef FLOWER_CARD
		// florets on their stalk, in rows that lean, smaller and closed toward the tip
		float w = mix(0.98, 0.20, pow(f, 1.15));
		float g = f * 11.0 + 0.35 * c;
		float row = floor(g);
		vec2 q = vec2(fract(c / max(w, 0.05) * 1.35 + 0.5 * mod(row, 2.0)) - 0.5, fract(g) - 0.5);
		if (abs(c) > w * (0.82 + 0.18 * cos(q.y * 6.0)) || length(q * vec2(1.05, 1.0)) > 0.52) {
			discard;
		}
		float own = fract(row * 0.618 + floor(c * 2.0) * 0.37);
		NORMAL = normalize(NORMAL * sqrt(max(1.0 - 0.8 * c * c / (w * w), 0.05)) + v_side * c / w * 0.9);
		col = v_col * mix(0.62, 1.05, smoothstep(0.45, -0.35, q.y)) * (0.84 + 0.3 * own);
		float up = f;
#else
		float up = v_uv.w;
		col = v_col * mix(0.58, 1.08, smoothstep(0.0, 0.75, f)) * (0.84 + 0.3 * v_uv.z);
		col = mix(col, col * 0.55, smoothstep(0.80, 1.0, f) * step(up, 0.7));      // (into its mouth)
#endif
		col = mix(col, mix(leaf_col * 1.5, v_col, 0.35), smoothstep(0.72, 1.0, up));
	}
	if (bloom && hue_drift > 0.0) {
		float w = sin(atm_time * 0.12 + dot(v_reg, vec2(0.031, 0.023))) + 0.5 * sin(atm_time * 0.07 - dot(v_reg, vec2(0.017, -0.029)));
		col = hue_turn(col, hue_drift * 6.2831853 * w);
	}
	float sheen_k = style > 1.5 ? 1.0 : (style > 0.5 ? 0.0 : irid);
	if (bloom && sheen_k > 0.0) {
		// a thin film: a second hue slides over the petal as the eye moves round it, never a green (wildflower.gdshader's own)
		vec3 sun_v = normalize((VIEW_MATRIX * vec4(sun_w + vec3(0.0, 1.0e-4, 0.0), 0.0)).xyz);
		vec3 view_w = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
		float sf = dot(VIEW, sun_v) * 0.5 + 0.5;
		float film = sin(f * 7.0 + view_w.y * 9.0 + v_id.z * 6.2831853 + atm_time * 0.6 + dot(v_reg, vec2(0.21, 0.17)));
		float k = smoothstep(0.15, 0.85, 0.55 * sf + 0.45 * (film * 0.5 + 0.5));
		float turn = 6.2831853 * (0.33 + 0.2 * fract(v_id.z * 7.31));
		vec3 ca = hue_turn(col, turn);
		vec3 cb = hue_turn(col, -turn);
		vec3 c2 = (ca.g - max(ca.r, ca.b)) < (cb.g - max(cb.r, cb.b)) ? ca : cb;
		if (style > 1.5) {
			float ph = fract(film * 0.22 + sf * 0.35 + v_id.z * 1.37 + atm_time * 0.04) * 4.0;
			vec3 op_t = mix(mix(mix(vec3(0.38, 0.84, 0.94), vec3(0.68, 0.48, 0.96), clamp(ph, 0.0, 1.0)), vec3(0.96, 0.62, 0.80), clamp(ph - 1.0, 0.0, 1.0)), vec3(0.98, 0.60, 0.32), clamp(ph - 2.0, 0.0, 1.0));
			op_t = mix(op_t, vec3(0.38, 0.84, 0.94), clamp(ph - 3.0, 0.0, 1.0));
			c2 = mix(c2, op_t * max(max(col.r, col.g), max(col.b, 0.01)), 0.62);
		}
		c2.g = min(c2.g, max(c2.r, c2.b) * 0.92);
		col = mix(col, c2, k * sheen_k);
		gloss += 0.5 * sheen_k * (1.0 - abs(film));
	}
	ALBEDO = clamp(col, vec3(0.0), vec3(0.96));
	ROUGHNESS = 0.9;
	SPECULAR = 0.0;
	METALLIC = 0.0;
	AO = clamp(v_at.z, 0.0, 1.0);
	k_specular = gloss;            // (light() reads both of these, and no light but its own reads the engine's)
	BACKLIGHT = vec3(thru, 0.0, 0.0);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp(nl * 0.84 + 0.16, 0.0, 1.0);
	// a petal is a thin window: the light that comes through it has its colour twice
	float b = max(dot(-VIEW, LIGHT), 0.0);
	vec3 tint = ALBEDO / max(max(ALBEDO.r, max(ALBEDO.g, ALBEDO.b)), 0.04);
	float thru = BACKLIGHT.r * (0.50 * clamp(-nl * 0.85 + 0.25, 0.0, 1.0) + 0.60 * b * b * b);
	float h = max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0);
	h *= h;
	h *= h;
	h *= h;
	float att = klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade) * clamp(v_at.w, 0.0, 1.0);
	DIFFUSE_LIGHT += (vec3(d) + mix(vec3(1.0), tint, 0.85) * thru + k_specular * h * h * h) * att * LIGHT_COLOR / PI;
}
