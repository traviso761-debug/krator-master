shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// SOMEBODY (cd_folk.gd; everything measured is made by tools/make_folk.py). A mesh is a costume, a head or a thing in a hand, in the pose the skeleton was
// bound in; `moves` is every movement of the men (of the women, of the Sultan) as a picture, a row a moment: 22 joints of two texels (how it is turned; where it
// is, less a metre), then the net of 16 x 10 knots the skirts hang by. `people` has a row a person: what is worn in every slot, its dye and its stuff.
//   UV cloth in metres, or the place in the donors' skins; UV2 slot, leaf; COLOR a colour of its own (a face from afar; .r on a head: how much of it is hair), .a
//   what the folds keep from the light; CUSTOM0 four joints, CUSTOM1 their shares; CUSTOM2 place in the net (u, v), how much of it, CUSTOM3 the offsets in the net's
//   own axes (the normal in both .w, folded into two numbers)
uniform sampler2D moves : filter_nearest, repeat_disable;
uniform sampler2D people : filter_nearest, repeat_disable;
uniform sampler2DArray cloth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray weave : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray skins : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 bind[22];
uniform vec4 stuff[32];           // metres of the picture, how rough, metal, how much light catches in the nap
uniform vec4 stuff2[32];          // how deep the weave, 0 dyed / 1 its own colours / 2 its figure is gold, how it creases
uniform float creased = 26.0;     // where in `weave` the creases are: of a trunk's sheet, of a sleeve
uniform vec3 tone = vec3(0.679, 0.423, 0.246);      // the skin every picture was brought to
uniform vec3 gold = vec3(0.56, 0.36, 0.12);
instance uniform vec4 now = vec4(0.0);              // the row one is at, the row one comes from, how much of that is left, who

const int GLOW = 34;
varying flat vec4 dye;
varying flat vec4 hair;
varying flat vec2 what;
varying flat float who;
varying float low;

vec3 turn(vec4 q, vec3 v) {
	return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

void joint(int j, float row, out vec4 q, out vec3 o) {
	int r = int(row);
	float f = row - float(r);
	q = normalize(mix(texelFetch(moves, ivec2(j * 2, r), 0), texelFetch(moves, ivec2(j * 2, r + 1), 0), f));
	o = mix(texelFetch(moves, ivec2(j * 2 + 1, r), 0).xyz, texelFetch(moves, ivec2(j * 2 + 1, r + 1), 0).xyz, f);
}

vec4 even(float f) {
	float g = 1.0 - f;
	return vec4(g * g * g, 3.0 * f * f * f - 6.0 * f * f + 4.0, -3.0 * f * f * f + 3.0 * f * f + 3.0 * f + 1.0, f * f * f) / 6.0;
}

vec4 slope(float f) {
	float g = 1.0 - f;
	return vec4(-g * g, 3.0 * f * f - 4.0 * f, -3.0 * f * f + 2.0 * f + 1.0, f * f) * 0.5;
}

vec3 knot(int x, float row) {
	int r = int(row);
	return mix(texelFetch(moves, ivec2(x, r), 0).xyz, texelFetch(moves, ivec2(x, r + 1), 0).xyz, row - float(r));
}

void vertex() {
	who = now.w;
	int one = int(now.w + 0.5);
	int slot = int(UV2.x + 0.5);
	what = UV2;
	dye = texelFetch(people, ivec2(slot, one), 0);
	hair = texelFetch(people, ivec2(2, one), 0);
	low = VERTEX.y;
	ivec4 b = ivec4(CUSTOM0 * 255.0 + 0.5);
	vec3 p = vec3(0.0);
	vec3 n = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (CUSTOM1[i] < 0.002) {
			continue;
		}
		vec4 q;
		vec3 o;
		joint(b[i], now.x, q, o);
		if (now.z > 0.0) {
			vec4 q1;
			vec3 o1;
			joint(b[i], now.y, q1, o1);
			q = normalize(mix(q, dot(q, q1) < 0.0 ? -q1 : q1, now.z));
			o = mix(o, o1, now.z);
		}
		p += (turn(q, VERTEX - bind[b[i]]) + o) * CUSTOM1[i];
		n += turn(q, NORMAL) * CUSTOM1[i];
	}
	float k = CUSTOM2.z;
	if (k > 0.0) {
		float iu = floor(CUSTOM2.x);
		float iv = clamp(floor(CUSTOM2.y), 0.0, 6.0);
		vec4 bu = even(CUSTOM2.x - iu);
		vec4 du = slope(CUSTOM2.x - iu);
		vec4 bv = even(CUSTOM2.y - iv);
		vec4 dv = slope(CUSTOM2.y - iv);
		vec3 c = vec3(0.0);
		vec3 u = vec3(0.0);
		vec3 v = vec3(0.0);
		for (int j = 0; j < 4; j++) {
			for (int i = 0; i < 4; i++) {
				int x = 44 + (int(iv) + j) * 16 + ((int(iu) + i + 15) & 15);
				vec3 g = knot(x, now.x);
				if (now.z > 0.0) {
					g = mix(g, knot(x, now.y), now.z);
				}
				c += g * (bv[j] * bu[i]);
				u += g * (bv[j] * du[i]);
				v += g * (dv[j] * bu[i]);
			}
		}
		vec3 f = normalize(cross(v, u));
		vec3 a = normalize(u);
		vec3 d = cross(f, a);
		vec3 m = vec3(CUSTOM2.w, CUSTOM3.w, 1.0 - abs(CUSTOM2.w) - abs(CUSTOM3.w));
		if (m.z < 0.0) {
			m.xy = (1.0 - abs(m.yx)) * vec2(m.x >= 0.0 ? 1.0 : -1.0, m.y >= 0.0 ? 1.0 : -1.0);
		}
		m = normalize(m);
		p = mix(p, c + a * CUSTOM3.x + d * CUSTOM3.y + f * CUSTOM3.z, k);
		n = mix(n, a * m.x + d * m.y + f * m.z, k);
	}
	VERTEX = p + vec3(0.0, 1.0, 0.0);
	NORMAL = normalize(n);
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
	if (slot == 0 || slot == 1) {
		// skin, and the hair that is in its picture
		vec3 c = slot == 0 ? texture(skins, vec3(UV, what.y)).rgb : pow(COLOR.rgb, vec3(2.2));
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		float is_hair = slot == 0 ? COLOR.r * (1.0 - smoothstep(0.05, 0.13, l)) : 1.0 - smoothstep(0.03, 0.08, l);
		float is_skin = smoothstep(0.03, 0.10, l) * smoothstep(1.10, 1.45, c.r / max(c.b, 0.001)) * (1.0 - is_hair);
		c *= mix(vec3(1.0), dye.rgb / tone, is_skin);
		c = mix(c, hair.rgb * (0.55 + 9.0 * l), is_hair);
		ALBEDO = c * mix(0.55, 1.0, lit);
		ROUGHNESS = mix(0.52, 0.62, is_hair);
		SPECULAR = 0.36;
		RIM = 0.10;
		RIM_TINT = 0.7;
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
		// what a day and a floor do to a hem
		float dust = slot > 21 ? 0.0 : smoothstep(0.42, 0.06, low) * 0.22;
		ALBEDO = mix(ALBEDO, vec3(0.20, 0.17, 0.135), dust);
		lit *= FRONT_FACING ? 1.0 : 0.55;
		ALBEDO *= mix(0.40, 1.0, lit);
		AO = lit;
		AO_LIGHT_AFFECT = 0.30;
		METALLIC = met;
		ROUGHNESS = rough;
		RIM = q.w;
		RIM_TINT = 0.65;
		vec3 w = vec3(0.0, 0.0, 1.0);
		if (r.x > 0.0) {
			w = texture(weave, vec3(uv, float(s))).rgb * 2.0 - 1.0;
			w.xy *= r.x * smoothstep(9.0, 2.0, -VERTEX.z);
		}
		if (what.y < 1.5 && r.z > 0.0) {
			// (nobody has another's creases)
			vec3 k = texture(weave, vec3(UV / (what.y < 0.5 ? 1.0 : 0.5) + vec2(who * 0.37, who * 0.61), creased + what.y)).rgb;
			float much = r.z * (what.y < 0.5 ? mix(0.45, 1.0, smoothstep(0.75, 1.05, low)) : 1.0);
			w.xy += (k.xy * 2.0 - 1.0) * much;
			ALBEDO *= mix(1.0, 0.62 + 0.38 * k.z, much);
		}
		NORMAL = woven(NORMAL, VERTEX, UV, vec3(w.x, -w.y, max(w.z, 0.25)));
		if (slot == GLOW) {
			EMISSION = dye.rgb * 1.6;
		}
	}
}
