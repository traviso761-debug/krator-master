shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// SOMEBODY (cd_folk.gd; everything measured is made by tools/make_folk.py). A mesh is a costume, a head or a thing in a hand, in the pose the skeleton was
// bound in; `moves` is every movement of the men (of the women, of the Sultan) as a picture, a row a moment: 22 joints of two texels (how it is turned; where it
// is, less a metre), then the net of 16 x 10 knots the skirts hang by. `people` has a row a person: what is worn in every slot, its dye and its stuff.
//   UV cloth in metres, or the place in the donors' skins; UV2 slot, leaf; COLOR a colour of its own (a face from afar; on a head .r how much of it is hair, 1 - .g how much hair is dyed on), .a
//   what the folds keep from the light; CUSTOM0 four joints, CUSTOM1 their shares; CUSTOM2 place in the net (u, v), how much of it, CUSTOM3 the offsets in the net's
//   own axes (the normal in both .w, folded into two numbers)
#include "res://citadel/shaders/cd_folk_pose.gdshaderinc"
uniform sampler2D people : filter_nearest, repeat_disable;
uniform sampler2DArray cloth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray skins : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 stuff[48];           // metres of the picture, how rough, metal, how much light catches in the nap
uniform vec4 stuff2[48];          // how deep the weave, 0 dyed / 1 its own colours / 2 its figure is gold, how it creases
uniform float creased = 26.0;     // where in `weave` the creases are: of a trunk's sheet, of a sleeve
uniform vec3 tone = vec3(0.679, 0.423, 0.246);      // the skin every picture was brought to
uniform vec3 gold = vec3(0.56, 0.36, 0.12);
uniform vec4 eyes[18];             // where the eyes are in each of the donors' faces (`bound`): the middle, half the width, half the height; two to a layer of `skins`
instance uniform vec4 now = vec4(0.0);              // the row one is at, the row one comes from, how much of that is left, who (and a quarter: asleep)

const int GLOW = 34;
// What is worn over something else is drawn so many metres nearer the eye than it hangs, along the line of sight: so it covers the same spot of the picture, and a
// shirt that comes a finger's breadth through a coat in some turn of a walk is not seen. (By slot: skin face hair robe trim under shirt lining sash coat fur ...)
const float OVER[36] = float[](0.0, 0.0, 0.0, 0.007, 0.009, 0.0, 0.0, 0.0, 0.013, 0.018, 0.019, 0.018, 0.019, 0.019, 0.018, 0.014, 0.0, 0.0, 0.021, 0.022, 0.017, 0.018, 0.032,
		0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
const float BEARD = 0.021;                          // ... and of the hair what hangs below the chin
varying flat vec4 dye;
varying flat vec4 hair;
varying flat vec2 what;
varying flat float who;
varying float low;
varying vec3 bound;                                 // the place in the pose it was made in

void vertex() {
	who = now.w;
	int one = int(now.w + 0.5);
	int slot = int(UV2.x + 0.5);
	what = UV2;
	dye = texelFetch(people, ivec2(slot, one), 0);
	hair = texelFetch(people, ivec2(2, one), 0);
	low = VERTEX.y;
	bound = VERTEX;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	posed(v, n, now, CUSTOM0, CUSTOM1, CUSTOM2, CUSTOM3);
	if (!IN_SHADOW_PASS) {
		float over = slot == 2 ? BEARD * smoothstep(bind[5].y + 0.01, bind[5].y - 0.05, low) : OVER[min(slot, 35)];
		vec3 to = transpose(mat3(MODEL_MATRIX)) * (INV_VIEW_MATRIX[3].xyz - MODEL_MATRIX[3].xyz) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 1e-6) - v;
		to /= max(length(to), 1e-4);
		v += to * over * smoothstep(0.0, 0.30, dot(n, to) / max(length(n), 1e-4));
	}
	VERTEX = v;
	NORMAL = n;
}

float grain(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	vec4 h = fract(sin(vec4(dot(i, vec2(127.1, 311.7)), dot(i + vec2(1.0, 0.0), vec2(127.1, 311.7)), dot(i + vec2(0.0, 1.0), vec2(127.1, 311.7)), dot(i + vec2(1.0), vec2(127.1, 311.7)))) * 4375.85);
	return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y);
}

// a weave without tangents: the axes of the cloth on the screen
vec3 woven(vec3 n, vec3 p, vec2 uv, vec3 w) {
	vec3 px = dFdx(p);
	vec3 py = dFdy(p);
	vec2 ux = dFdx(uv);
	vec2 uy = dFdy(uv);
	vec3 a = cross(py, n);
	vec3 b = cross(n, px);
	float s = sign(dot(px, a));
	vec3 t = (a * ux.x + b * uy.x) * s;
	vec3 u = (a * ux.y + b * uy.y) * s;
	float m = inversesqrt(max(dot(t, t), dot(u, u)) + 1e-14);
	return normalize(t * m * w.x + u * m * w.y + n * w.z);
}

void fragment() {
	int slot = int(what.x + 0.5);
	float lit = COLOR.a;
	SPECULAR = 0.4;
	if (!(dot(NORMAL, NORMAL) > 0.25)) {
		NORMAL = vec3(0.0, 0.0, 1.0);
	}
	// how far a surface turns away: what the nap of wool and the down of a skin gather there. (Not RIM: that is added once for every lamp of a room, in shade as
	// in light, and off the creases as well: it made lace of linen)
	float away = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.5);
	// (seen by the lamps a little proud of itself: else the flat of each triangle throws a shadow on itself where the light goes past)
	LIGHT_VERTEX = VERTEX + normalize(NORMAL) * 0.030;
	if (slot == 0 || slot == 1) {
		// skin, and the hair that is in its picture (`max`: at the rim of a head the colours run on past the last corner, below nought)
		vec3 c = slot == 0 ? texture(skins, vec3(UV, what.y)).rgb : pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2));
		if (slot == 0 && fract(who + 0.01) > 0.2 && bound.z > bind[5].z) {      // (asleep: the lids come down over the eyes that are painted there)
			for (int e = 0; e < 2; e++) {
				vec4 y = eyes[int(what.y + 0.5) * 2 + e];
				vec2 d = (bound.xy - y.xy) / y.zw;
				float r = dot(d, d);
				if (r < 1.0) {
					float at = d.y + 0.40 * (1.0 - d.x * d.x);      // (where the lashes lie: the upper lid's edge, let down on the lower one)
					vec3 lid = tone * (0.93 - 0.10 * smoothstep(0.75, 0.15, d.y) * step(0.0, at) + 0.04 * step(at, 0.0));
					float lash = smoothstep(0.20, 0.06, abs(at)) * (1.0 - smoothstep(0.62, 0.90, abs(d.x)));
					c = mix(c, mix(lid, vec3(0.045, 0.026, 0.018), lash * 0.85), 1.0 - smoothstep(0.62, 1.0, r));
				}
			}
		}
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		float is_hair = slot == 0 ? COLOR.r * (1.0 - smoothstep(0.05, 0.13, l)) : 1.0 - smoothstep(0.03, 0.08, l);
		float is_skin = smoothstep(0.03, 0.10, l) * smoothstep(1.10, 1.45, c.r / max(c.b, 0.001)) * (1.0 - is_hair);
		if (slot == 0) {      // (a child's lips and brows are as its skin is: tools/make_folk.py children)
			float bare = clamp(1.0 - COLOR.b, 0.0, 1.0);
			c = mix(c, vec3(tone.r, tone.g * 0.90, tone.b * 0.86) * pow(clamp(l / dot(tone, vec3(0.2126, 0.7152, 0.0722)), 0.05, 1.3), 0.42) * 0.92, bare);
			is_skin = mix(is_skin, 1.0, bare);
			is_hair *= 1.0 - bare;
		}
		c *= mix(vec3(1.0), dye.rgb / tone, is_skin);
		// (strands, near to: along the head and a little down it)
		float strand = mix(grain(vec2(atan(bound.x, bound.z) * 95.0 + bound.y * 22.0, bound.y * 26.0)), 0.5, smoothstep(0.7, 2.4, -VERTEX.z));
		c = mix(c, hair.rgb * (0.55 + 9.0 * l) * (0.62 + 0.76 * strand), is_hair);
		if (slot == 0 && COLOR.g < 0.999) {      // cropped close at the nape and behind the ears: short strokes, and the line of it is no line
			float g = mix(grain(vec2(atan(bound.x, bound.z) * 70.0, bound.y * 190.0)), 0.5, smoothstep(0.8, 2.6, -VERTEX.z));
			float crop = smoothstep(0.32, 0.68, clamp(1.0 - COLOR.g, 0.0, 1.0) + (g - 0.5) * 0.55) * (1.0 - is_hair);
			c = mix(c, hair.rgb * (0.50 + 0.45 * g), crop);
			is_hair += crop;
		}
		ALBEDO = c * mix(0.55, 1.0, lit);
		ROUGHNESS = mix(0.52, 0.70 + 0.16 * strand, is_hair);
		ALBEDO *= 1.0 + 0.25 * away;
		SPECULAR = mix(0.36, 0.22, is_hair);
		AO = lit;
	} else {
		int s = int(dye.a + 0.5);
		vec4 q = stuff[s];
		vec4 r = stuff2[s];
		vec2 uv = UV / q.x;
		vec3 c = texture(cloth, vec3(uv, float(s))).rgb;
		float met = q.z;
		float rough = q.y;
		if (r.y > 1.5) {
			float f = smoothstep(0.50, 0.78, c.g);
			ALBEDO = mix(dye.rgb * c * 2.2, gold * (0.35 + c.g), f);
			met = f * 0.70;
			rough = mix(rough + 0.15, 0.42, f);
		} else {
			ALBEDO = c * dye.rgb * (r.y > 0.5 ? 1.0 : 2.0);
		}
		// what a day at a hearth does to an apron: hands wiped down it, what has boiled over, and flour
		float soiled = clamp((dye.a - float(s)) * 2.5, 0.0, 1.0);
		if (soiled > 0.02) {
			vec2 p = UV + vec2(who * 3.71, who * 5.33);
			float a = grain(p * 7.0);
			float b = grain(p * 19.0 + 7.0);
			float f = grain(p * 58.0 + 3.0);
			float fine = 1.0 - smoothstep(3.0, 9.0, -VERTEX.z);
			float wiped = smoothstep(0.50, 0.82, grain(vec2(p.x * 9.0 + 3.0, p.y * 3.4)) * 0.72 + b * 0.28) * smoothstep(0.62, 0.74, low) * smoothstep(1.16, 1.00, low);
			float spots = smoothstep(0.62, 0.72, a * 0.56 + b * 0.36 + (f - 0.5) * 0.10 * fine + 0.04);
			float rim = spots * (1.0 - smoothstep(0.70, 0.78, a * 0.56 + b * 0.36 + 0.04));
			vec3 pot = mix(vec3(0.62, 0.27, 0.10), vec3(0.74, 0.50, 0.12), step(0.5, fract(who * 0.37 + floor(p.x * 3.0) * 0.61 + floor(p.y * 3.0) * 0.29)));
			ALBEDO *= mix(vec3(1.0), vec3(0.50, 0.42, 0.33), wiped * 0.75 * soiled);
			ALBEDO *= mix(vec3(1.0), pot * (1.0 - 0.35 * rim), spots * 0.66 * soiled);
			rough = mix(rough, rough * 0.72, spots * soiled);
			ALBEDO = mix(ALBEDO, vec3(0.62, 0.57, 0.47), smoothstep(0.50, 0.92, grain(p * 6.0 + 31.0) * 0.75 + f * 0.25) * 0.34 * soiled);
		}
		// what a day and a floor do to a hem
		float dust = slot > 21 ? 0.0 : smoothstep(0.42, 0.06, low) * 0.22;
		ALBEDO = mix(ALBEDO, vec3(0.20, 0.17, 0.135), dust);
		lit *= FRONT_FACING ? 1.0 : 0.55;
		ALBEDO *= mix(0.40, 1.0, lit);
		AO = lit;
		AO_LIGHT_AFFECT = 0.30;
		METALLIC = met;
		ROUGHNESS = rough;
		ALBEDO *= 1.0 + 1.3 * q.w * away;
		vec3 w = vec3(0.0, 0.0, 1.0);
		if (r.x > 0.0) {
			w = texture(weave, vec3(uv, float(s))).rgb * 2.0 - 1.0;
			w.xy *= r.x * smoothstep(9.0, 2.0, -VERTEX.z);
		}
		if (what.y < 1.5 && r.z > 0.0) {
			// (nobody has another's creases)
			vec3 k = texture(weave, vec3(UV / (what.y < 0.5 ? 1.0 : 0.5) + vec2(who * 0.37, who * 0.61), creased + what.y)).rgb;
			float much = r.z * (what.y < 0.5 ? mix(0.45, 1.0, smoothstep(0.75, 1.05, low)) : 1.0) * mix(0.85, 0.40, smoothstep(2.0, 9.0, -VERTEX.z));
			w.xy += (k.xy * 2.0 - 1.0) * much;
			ALBEDO *= mix(1.0, 0.62 + 0.38 * k.z, much);
		}
		NORMAL = woven(NORMAL, VERTEX, UV, vec3(w.x, -w.y, max(w.z, 0.25)));
		if (slot == GLOW) {
			EMISSION = dye.rgb * 1.6;
		}
	}
}
