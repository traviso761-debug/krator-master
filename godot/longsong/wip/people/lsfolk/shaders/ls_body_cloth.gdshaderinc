// THE HOUSE'S CLOTH: robe, neck band, girdle, sash and apron as one mesh, each part dyed by its person's row in `people`. What is finer than the mesh is drawn here: the
// weave (the hero's wool), the small wrinkles where the simulation found the weave squeezed, hems turned under and stitched, woven bands, the dust of a day's floors.
//   UV       metres on the cut cloth;   UV2 the point in the recorded pictures, which part (0 robe 1 band 2 girdle 3 4 its ends 5 sash 6 apron 7 cape 8 plates 9 flaps of plates 10 mirror)
//   CUSTOM0  four joints, CUSTOM1 their shares;   CUSTOM2 metres to one edge, along it, to another, along that (robe: hem, cuff; band: fold, lower edge; the rest: sides, ends)
//   CUSTOM3  how high it hangs on one who stands, how far out on the arm it is, front or back
// After the hero slice's cloth (hero_cloth.gdshader), with the engine's own shade and air, for rooms with many lamps.
#include "res://longsong/shaders/ls_body.gdshaderinc"
#include "res://longsong/shaders/ls_body_lain.gdshaderinc"
uniform sampler2D weave : filter_linear_mipmap_anisotropic, repeat_enable;                         // slope, light and dark, roughness
uniform sampler2DArray bands : filter_linear_mipmap_anisotropic, repeat_enable;                    // eight woven bands: which yarn, how high, gold
uniform sampler2DArray cloth : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // figured stuffs (the palace's)
uniform vec4 stuff[48];              // metres of the picture, how rough, metal, nap
uniform vec4 stuff2[48];             // how deep the weave, 0 dyed / 1 its own colours / 2 its figure is gold, creases
uniform float belt = 1.0;            // where the girdle holds it, metres up the cut cloth
uniform float weave_m = 0.14;
uniform float weave_k = 0.42;
uniform float wave = 0.026;          // the finest wrinkles' length, metres
uniform float wave_k = 0.20;         // their steepest slope
uniform vec2 gate = vec2(0.17, 0.55);
uniform float proud = 1.0;           // the coarser the mesh the further what lies on top is held off what lies under it
uniform float fine = 1.0;            // nought: so far off that nothing of all this is seen

varying flat vec4 d_up;
varying flat vec4 d_low;
varying flat vec4 d_trim;
varying flat vec4 d_fig;
varying flat vec4 d_how;             // how wide the bands are at hem and cuff, where a sleeve is cut off, how dusty
varying flat vec2 d_part;            // which part, whose
varying vec4 v_edge;
varying vec3 v_rest;
varying vec3 v_sq;
varying vec3 v_n;
varying vec3 v_mat;                  // for light(): how open, how thick the outline's fuzz, how much of it is thin

const vec3 GOLD = vec3(0.56, 0.36, 0.12);
const float OVER[12] = float[](0.0, 0.0030, 0.0045, 0.0060, 0.0065, 0.0050, 0.0140, 0.0240, 0.0040, 0.0050, 0.0055, 0.0);

void vertex() {
	int pt = int(UV2.x + 0.5);
	int part = int(UV2.y + 0.5);
	int one = int(INSTANCE_CUSTOM.w + 0.5);
	float row = row_of(INSTANCE_CUSTOM);
	float left = left_of(COLOR);
	vec3 p;
	vec3 n;
	vec3 sq;
	lain_now(pt, row, COLOR.x, left, p, n, sq);
	carried(p, n, CUSTOM0, CUSTOM1, row, COLOR.x, left);
	int slot = part == 0 ? 36 : (part == 1 ? 38 : (part < 5 ? 41 : (part < 8 ? part + 37 : 45)));
	d_up = texelFetch(people, ivec2(slot, one), 0);
	d_low = part == 0 ? texelFetch(people, ivec2(37, one), 0) : d_up;
	d_trim = texelFetch(people, ivec2(38, one), 0);
	d_fig = texelFetch(people, ivec2(39, one), 0);
	d_how = texelFetch(people, ivec2(40, one), 0);
	d_part = vec2(float(part), float(one));
	v_edge = CUSTOM2;
	v_rest = CUSTOM3.xyz;
	v_sq = sq;
	if (!IN_SHADOW_PASS) {
		vec3 to = transpose(mat3(MODEL_MATRIX)) * (INV_VIEW_MATRIX[3].xyz - MODEL_MATRIX[3].xyz) / max(dot(MODEL_MATRIX[0].xyz, MODEL_MATRIX[0].xyz), 1e-6) - p;
		to /= max(length(to), 1e-4);
		p += to * OVER[part] * proud * smoothstep(0.0, 0.30, dot(n, to));
	}
	VERTEX = p;
	NORMAL = n;
}

uint h2(ivec2 p) {
	uvec2 q = uvec2(p & ivec2(4095)) * uvec2(1597334677u, 3812015801u);
	uint h = (q.x ^ q.y) * 1597334677u;
	return h ^ (h >> 16u);
}

float hash(ivec2 p) {
	return float(h2(p)) * (1.0 / 4294967295.0);
}

vec2 hash2(ivec2 p) {
	uint h = h2(p);
	return vec2(float(h & 0xffffu), float((h * 2654435761u) >> 16u)) / 65535.0;
}

float vn(vec2 p) {
	vec2 f = floor(p);
	ivec2 i = ivec2(f);
	f = p - f;
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + ivec2(1, 0)), u.x), mix(hash(i + ivec2(0, 1)), hash(i + ivec2(1, 1)), u.x), u.y);
}

float fbm(vec2 p, int n) {
	float a = 0.5;
	float t = 0.0;
	float s = 0.0;
	for (int k = 0; k < n; k++) {
		t += a * vn(p);
		s += a;
		p = mat2(vec2(1.62, 1.18), vec2(-1.18, 1.62)) * p + 17.3;
		a *= 0.5;
	}
	return t / s;
}

// waves across the way the weave is squeezed, each cell's own phase, summed as turning arrows so the ridges join up: height and its slope for a wave one unit high
vec3 wrinkles(vec2 uv, vec2 dir, float len, float seed) {
	float cell = len * 1.7;
	vec2 p = uv / cell + seed * vec2(3.7, 9.1);
	ivec2 i0 = ivec2(floor(p));
	vec2 g = vec2(0.0);
	vec4 dg = vec4(0.0);
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			ivec2 c = i0 + ivec2(i, j);
			vec2 o = p - vec2(c) - hash2(c);
			float w = exp(-2.4 * dot(o, o));
			float f = TAU / len * (0.82 + 0.36 * hash(c + ivec2(91, 7)));
			float ph = f * cell * dot(o, dir) + TAU * hash(c + ivec2(13, 57));
			vec2 e = vec2(cos(ph), sin(ph)) * w;
			g += e;
			vec2 dw = -4.8 * o / cell;
			dg += vec4(e.x * dw - e.y * f * dir, e.y * dw + e.x * f * dir);
		}
	}
	float m = max(dot(g, g), 1e-4);
	vec2 dp = (g.x * dg.zw - g.y * dg.xy) / m;
	float a = smoothstep(0.02, 0.35, sqrt(m));
	float c = g.x / sqrt(m);
	float s = g.y / sqrt(m);
	float r = 0.5 + 0.5 * c;
	return vec3(r * r, -r * s * dp) * a;
}

// a slope in the surface (metres of height a metre, along the screen's x and y pixel steps) as a bent normal: Mikkelsen 2010
vec3 bent(vec3 n, vec3 px, vec3 py, vec2 dh) {
	vec3 r1 = cross(py, n);
	vec3 r2 = cross(n, px);
	float d = dot(px, r1);
	vec3 b = abs(d) * n - sign(d) * (dh.x * r1 + dh.y * r2);
	return dot(b, b) > 1e-24 ? normalize(b) : n;
}

float dash(float x, float step_, float duty) {
	float t = abs(fract(x / step_) - 0.5) * 2.0;
	return smoothstep(1.0 - duty - 0.25, 1.0 - duty + 0.25, 1.0 - t);
}

float sq_(float x) {
	return x * x;
}

// a woven band `wide` metres across that begins `from` metres off an edge: how much of it is here, and what it shows
float strip(float d, float along, float from, float wide, float which, float mpp, vec2 gx, vec2 gy, out vec4 t) {
	t = vec4(0.0);
	if (wide < 0.004) {
		return 0.0;
	}
	float v = (d - from) / wide;
	float in_ = clamp(min(v, 1.0 - v) * wide / mpp + 0.5, 0.0, 1.0);
	if (in_ > 0.0) {
		float s = 1.0 / (wide * 4.0);
		t = textureGrad(bands, vec3(along * s, clamp(v, 0.02, 0.98), which), vec2(gx.x * s, gx.y / wide), vec2(gy.x * s, gy.y / wide));
	}
	return in_;
}

// lacquered iron laced in rows, each row standing out over the one below it: (how high, how much of it is lace, how much is the dark between two)
vec3 lamellae(vec2 p) {
	const vec2 ONE = vec2(0.0185, 0.043);
	float row = floor(p.y / ONE.y);
	vec2 q = vec2(p.x / ONE.x + mod(row, 2.0) * 0.5, p.y / ONE.y - row);
	float col = floor(q.x);
	float x = fract(q.x) * 2.0 - 1.0;
	float worn_ = hash(ivec2(int(col), int(row)));
	float top = 0.90 - 0.10 * x * x * x * x - 0.035 * worn_;      // (rounded at the head)
	float gone = smoothstep(top, top + 0.035, q.y);
	float h = (0.0022 * q.y + 0.0011 * (1.0 - x * x) + 0.0003 * worn_) * (1.0 - gone) + (0.0010 * (q.y - 0.9)) * gone;
	float slit = smoothstep(0.90, 1.0, abs(x)) * (1.0 - gone);
	h -= slit * 0.0008;
	float lace = 0.0;
	for (int i = 0; i < 2; i++) {
		float at = i == 0 ? 0.30 : 0.66;
		lace = max(lace, smoothstep(0.050, 0.030, abs(q.y - at)) * smoothstep(0.62, 0.52, abs(x)));
	}
	h += lace * 0.0007;
	return vec3(h, lace, max(gone * 0.8, slit * 0.6));
}

void fragment() {
	int part = int(d_part.x + 0.5);
	vec3 n0 = dot(NORMAL, NORMAL) > 0.25 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	vec3 px = dFdx(VERTEX);
	vec3 py = dFdy(VERTEX);
	vec2 ux = dFdx(UV);
	vec2 uy = dFdy(UV);
	vec4 ex = dFdx(v_edge);
	vec4 ey = dFdy(v_edge);
	float mpp = max(max(length(ux), length(uy)), 1e-6);      // metres a pixel on the cloth
	float near = fine * smoothstep(0.0045, 0.0012, mpp);
	float cuff = v_edge.z;
#ifdef CUT
	if (part == 0 && d_how.z > 0.0) {
		cuff = d_how.z - abs(UV.x);
		if (cuff < 0.0) {
			discard;
		}
	}
#endif
	vec4 dy = part == 0 && UV.y < belt ? d_low : d_up;
	int s = part == 1 || part > 7 ? 0 : int(dy.a + 0.02);      // (in a band's row the last number is its pattern)
	vec2 dh = vec2(0.0);
	float h = 0.0;
	float hollow = 1.0;
	float r = 0.86;
	float ridge = 0.0;
	// ---- wrinkles finer than the mesh
	vec2 pressed = v_sq.xy * vec2(1.0, 0.32);      // (a weave pulled askew gives way before it creases: else a hanging skirt is hatched from side to side)
	float sq = fine * smoothstep(gate.x, gate.y, length(pressed));
	if (sq > 0.01 && mpp < wave * 0.7) {
		float ang = 0.5 * atan(pressed.y, pressed.x + 1e-6);
		vec2 dir = vec2(-sin(ang), cos(ang));
		vec3 a1 = wrinkles(UV, dir, wave, d_part.y);
		vec3 a2 = wrinkles(UV, dir, wave * 0.47, d_part.y + 1.0);
		float k1 = wave_k * wave / TAU * 1.6 * sq * smoothstep(0.7, 0.2, mpp / wave);
		float k2 = wave_k * 0.6 * wave * 0.47 / TAU * 1.6 * sq * smoothstep(0.7, 0.2, mpp / (wave * 0.47));
		vec2 sl = a1.yz * k1 + a2.yz * k2;
		dh += vec2(dot(sl, ux), dot(sl, uy));
		hollow = 1.0 - sq * (0.20 * (1.0 - a1.x) + 0.12 * (1.0 - a2.x));
		ridge = (a1.x - 0.35) * sq;
	}
	// ---- a cloth wound or folded lengthwise keeps its pleats
	if (part >= 2 && part <= 5) {
		float across = part == 5 ? v_edge.w : (part == 2 ? UV.y : UV.x);
		float along = part == 5 ? v_edge.y : (part == 2 ? UV.x : UV.y);
		float q = across * (part == 5 ? 115.0 : 210.0) + (vn(vec2(along * 5.0, across * 9.0 + d_part.y)) - 0.5) * 7.0;
		float w = 0.5 + 0.5 * sin(q);
		h += w * w * 0.0011 * near;
		hollow *= mix(1.0, 0.72 + 0.28 * w, near);
	}
	// ---- the weave
	vec4 w = vec4(0.5, 0.5, 0.5, 0.8);
	if (near > 0.0) {
		w = texture(weave, vec2(UV.x, -UV.y) / weave_m + d_part.x * vec2(0.37, 0.61));
		vec2 nx = (w.xy * 2.0 - 1.0) * weave_k * near;
		dh -= vec2(dot(nx, ux), dot(nx, uy));
	}
	float thread = mix(1.0, w.z * 2.0, near);
	// ---- colour: dyed in the wool, so no two yarns quite match; bleached where the light lies on it, year after year
	float old = d_how.w;
	float mott = fine > 0.5 ? fbm(UV * 7.0 + d_part.y * 5.31, 3) : 0.5;
	float up = smoothstep(1.02, 1.50, v_rest.x);
	vec3 dye = dy.rgb;
	float met = 0.0;
	if (s > 0) {
		vec4 a = stuff[s];
		vec4 b = stuff2[s];
		vec3 c = texture(cloth, vec3(vec2(UV.x, -UV.y) / a.x, float(s))).rgb;
		if (b.y > 1.5) {
			float f = smoothstep(0.50, 0.78, c.g);
			dye = mix(dye * c * 2.2, GOLD * (0.35 + c.g), f);
			met = f * 0.62;
			r = mix(a.y + 0.12, 0.44, f);
		} else {
			dye = c * dye * (b.y > 0.5 ? 1.0 : 2.0);
			r = a.y;
		}
	}
	vec3 grey = vec3(dot(dye, vec3(0.2126, 0.7152, 0.0722)));
	vec3 faded = mix(dye, grey, 0.22) * 1.32 + 0.012;
	vec3 c = mix(dye * 0.94, faded, clamp((0.06 + 0.40 * up) * (0.5 + mott) * (0.45 + 1.1 * old) + 0.55 * (mott - 0.5) + 0.12 * ridge, 0.0, 1.0));
	c *= mix(0.94, clamp(thread, 0.35, 1.7), 0.72 * near);
	r *= 0.80 + 0.25 * w.a;
	// ---- bands, hems, stitches
	float edge = 9.0;
	float orn = 0.0;
	vec4 t;
	float which = floor(d_trim.a + 0.02);
	if (part == 0) {
		edge = min(v_edge.x, cuff);
		vec4 t1;
		vec2 cx = vec2(ex.w, dFdx(cuff));
		vec2 cy = vec2(ey.w, dFdy(cuff));
		float a = strip(v_edge.x, v_edge.y, 0.010, d_how.x, which, mpp, ex.yx, ey.yx, t);
		float b = strip(cuff, v_edge.w, 0.010, d_how.y, which, mpp, cx, cy, t1);
		orn = max(a, b);
		t = b > a ? t1 : t;
		float e = min(d_how.x > 0.004 ? min(abs(v_edge.x - 0.010), abs(v_edge.x - 0.010 - d_how.x)) : 1.0, d_how.y > 0.004 ? min(abs(cuff - 0.010), abs(cuff - 0.010 - d_how.y)) : 1.0);
		float sew = exp(-e * e / 6e-7) * near;
		h -= sew * 0.0006;
		c *= 1.0 - 0.40 * sew;
		float st = (exp(-sq_((v_edge.x - 0.0185) / 0.0007)) * dash(v_edge.y, 0.0062, 0.62) + exp(-sq_((cuff - 0.0185) / 0.0007)) * dash(v_edge.w, 0.0062, 0.62)) * near * (1.0 - orn);
		h -= st * 0.0005;
		c = mix(c, c * 0.55, st * 0.6);
	} else if (part == 1) {
		// the neck band: doubled over, a woven strip down the middle of it
		edge = v_edge.z;
		orn = strip(v_edge.x, v_edge.y, 0.007, 0.032, which, mpp, ex.yx, ey.yx, t);
		float e = min(abs(v_edge.x - 0.007), abs(v_edge.x - 0.039));
		float sew = exp(-e * e / 6e-7) * near;
		h -= sew * 0.0006;
		c *= 1.0 - 0.40 * sew;
	} else if (part == 5) {
		edge = min(v_edge.x, v_edge.z);
		orn = strip(v_edge.x, v_edge.y, 0.006, d_how.y > 0.004 ? 0.016 : 0.0, 0.0, mpp, ex.yx, ey.yx, t);
	} else if (part == 7) {
		edge = v_edge.x;
		orn = strip(v_edge.x, v_edge.y, 0.012, d_how.x > 0.004 ? 0.034 : 0.0, which, mpp, ex.yx, ey.yx, t);
		float st = exp(-sq_((v_edge.x - 0.0095) / 0.0007)) * dash(v_edge.y, 0.0078, 0.62) * near;
		h -= st * 0.0006;
		c *= 1.0 - 0.45 * st;
	} else if (part == 8 || part == 9) {
		edge = min(v_edge.x, v_edge.z);
		vec3 l = lamellae(vec2(v_edge.w, v_edge.y));
		float rim = smoothstep(0.0135, 0.0115, edge);      // (bound all round in leather)
		float see = near * (1.0 - rim);
		float ir = 0.75 + 0.5 * mott;
		c = mix(mix(d_up.rgb * ir, d_fig.rgb, l.y * see), vec3(0.006), l.z * see * 0.85);
		c = mix(c, vec3(0.052, 0.027, 0.015), rim);
		met = 0.78 * (1.0 - rim) * (1.0 - l.y * see) * (1.0 - l.z * see);
		r = mix(mix(0.44 + 0.18 * mott, 0.85, l.y * see), 0.62, rim);
		h = l.x * see * 1.4 + rim * 0.0020 * near;
		dh = vec2(0.0);
		hollow = 1.0 - 0.45 * l.z * see;
	} else if (part == 10) {
		float q = v_edge.x / v_edge.w;
		float an = atan(v_edge.y, v_edge.z);
		float ring_ = smoothstep(0.72, 0.75, q) * smoothstep(0.92, 0.89, q);
		float bead = ring_ * smoothstep(0.35, 0.65, 0.5 + 0.5 * cos(an * 16.0)) * near;
		c = GOLD * (0.85 + 0.5 * mott) * (1.0 - 0.45 * ring_ * (1.0 - bead));
		met = 0.95;
		r = mix(0.20 + 0.16 * mott, 0.42, smoothstep(0.60, 0.66, q));
		h = bead * 0.0012;
		dh = vec2(0.0);
		edge = 9.0;
	} else if (part == 6) {
		edge = min(v_edge.x, v_edge.z);
		orn = strip(v_edge.x, v_edge.y, 0.008, 0.038, which, mpp, ex.yx, ey.yx, t);
		vec4 t1;
		float b = strip(v_edge.z, v_edge.w, 0.008, 0.038, which, mpp, ex.wz, ey.wz, t1);
		t = v_edge.z < v_edge.x ? t1 : t;
		orn = max(orn, b);
	} else {
		edge = min(v_edge.x, v_edge.z);
	}
	if (orn > 0.0) {
		vec3 oc = mix(d_trim.rgb, d_fig.rgb, t.r);
		oc = mix(oc, GOLD, t.b * d_fig.a) * mix(0.92, 0.55 + 0.75 * t.g, near);
		c = mix(c, oc, orn);
		met = max(met, orn * t.b * d_fig.a * 0.6);
		h += (0.0009 + t.g * 0.0005) * orn * near;
		r = mix(r, 0.78, orn);
	}
	h -= 0.0016 * exp(-max(edge, 0.0) / 0.0018) * near;      // the edge itself is a fold two layers thick, not the end of a sheet
	dh += clamp(vec2(dFdx(h), dFdy(h)), -mpp, mpp) * near;
	vec3 n = near > 0.0 || sq > 0.01 ? bent(n0, px, py, dh) : n0;
	// ---- dust, from the ground up
	float low = smoothstep(0.62, 0.05, v_rest.x) * d_how.w;
	float du = clamp(low * (0.30 + 1.0 * mott) * (0.7 + 0.3 * thread), 0.0, 0.8);
	c = mix(c, vec3(0.27, 0.225, 0.17) * (0.7 + 0.3 * thread), du * 0.55);
	float open = clamp(v_sq.z, 0.10, 1.0) * hollow;
	if (!FRONT_FACING) {
		open = 0.10 + 0.40 * open;
	}
	LIGHT_VERTEX = VERTEX + n0 * 0.014;
	ALBEDO = c;
	ROUGHNESS = clamp(r, 0.3, 1.0);
	METALLIC = met;
	SPECULAR = 0.22 * open;
	NORMAL = n;
	AO = open;
	AO_LIGHT_AFFECT = 0.30;
	v_n = n0;
	float nv = clamp(dot(n0, VIEW), 0.0, 1.0);
	float line = nv / max(length(vec2(dFdx(nv), dFdy(nv))), 1e-4) * length(VERTEX) * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	v_mat = vec3(open, exp(-sq_(line / 0.0034)) * (1.0 - 0.5 * orn) * near, part == 0 ? 1.0 : 0.4);
}

// fibres standing off a cloth (Estevez and Kulla 2017), with Neubelt's visibility
float sheen(float nh, float nl, float nv, float r) {
	float s = sqrt(max(1.0 - nh * nh, 0.0));
	float i = 1.0 / r;
	return (2.0 + i) * pow(s, i) / (2.0 * PI) / (4.0 * max(nl + nv - nl * nv, 0.02));
}

// (lamps that are a glowing surface the engine lights by its own rule: this is asked for the sun, for beams and for points)
void light() {
	float nl = dot(NORMAL, LIGHT);
	float g = dot(v_n, LIGHT);
	float nv = max(dot(NORMAL, VIEW), 0.03);
	float nh = clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0);
	vec3 lc = LIGHT_COLOR * ATTENUATION;
	float x = clamp((nl + 0.12) / 1.12, 0.0, 1.0);
	float d = pow(x, 1.4) * 1.12 * 0.93;
	float thru = 0.045 * smoothstep(-0.05, 0.75, -g) * v_mat.x * v_mat.z;
	DIFFUSE_LIGHT += (vec3(d) + vec3(1.0, 0.9, 0.7) * thru * 3.0) * lc / PI;
	float back = pow(clamp(0.5 - 0.5 * dot(LIGHT, VIEW), 0.0, 1.0), 3.0);
	float up = clamp(nl * 0.6 + 0.5, 0.0, 1.0);
	vec3 nap = mix(vec3(0.016), ALBEDO, 0.5) * 0.10;
	SPECULAR_LIGHT += lc * (nap * sheen(nh, clamp(nl, 0.0, 1.0), nv, 0.42) * clamp(nl + 0.1, 0.0, 1.0) + ALBEDO * v_mat.y * up * (0.05 + 0.55 * back) * 0.42 + METALLIC * GOLD * pow(nh, 38.0) * 1.6 * clamp(nl, 0.0, 1.0));
}
