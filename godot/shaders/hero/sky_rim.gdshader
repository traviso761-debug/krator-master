// The hero rim's sky: Krator's own (atmos_sky: air, Giant, ring, moons, stars, one composite), with its clouds drawn here:
// heaped clouds marched through a slab of baked billows (tools/hero_ground/bake_sky.py), lit by the low sun through
// themselves, a rippled sheet above them and a combed veil above that. The half-size pass draws the clouds, the radiance
// map takes a short march of the same. krator/hero/hero_light.gd puts it on the sky's material; krator/sky.gd sets the rest.
shader_type sky;
render_mode use_half_res_pass;
#include "res://shaders/atmos_sky.gdshaderinc"

uniform sampler3D cl_shape : repeat_enable, filter_linear;
uniform sampler3D cl_detail : repeat_enable, filter_linear;
uniform sampler2D cl_weather : repeat_enable, filter_linear;     // where cloud stands, how high it rises, the veil
uniform vec4 cl_size = vec4(1900.0, 7000.0, 1000.0, 70000.0);    // metres: the slab's depth, a tile of billows, of frays, of weather
uniform vec4 cl_at = vec4(0.13, 0.83, 0.50, 0.10);                 // the weather's place (share of its tile), the veil's
uniform vec2 cl_clear = vec2(8500.0, 17000.0);                   // the heaps melt away over the rim's dry air, metres out
uniform float cl_thick = 0.030;                                  // light lost in a metre of full cloud
uniform vec2 cl_fray = vec2(0.95, 0.30);                             // how far their edges are eaten away, and how much less so afar
uniform float cl_least = 0.32;                                      // columns that hold less cloud than this stay clear
uniform vec2 cl_lone = vec2(0.18, 0.34);                          // and so do those with little cloud round them: no lone puffs
uniform float cl_wisp = 1.0;                                    // small ones, and a heap's outliers, are thin and torn, not balls of wool
uniform vec2 cl_lid = vec2(0.62, 0.92);                              // where in its height a crown closes. Open to the top, the slab's lid cuts billows off and they hang there as balls
uniform float cl_full = 0.90;                                    // how solid the heart of a heap may get: less, and it breaks into billows
uniform vec4 cl_gain = vec4(1.7, 1.05, 0.55, 0.60);               // sun on the clouds, sky on them, the sheet, the veil
uniform vec4 cl_tone = vec4(0.66, 0.66, 0.66, 1.06);             // the finished sky overhead: a tint, then its saturation
uniform vec4 cl_low = vec4(1.00, 0.92, 0.84, 0.26);                 // its tint at the horizon, and how high that reaches
uniform float cl_glow = 1.0;                                     // the low sun's light in the haze round it

float cl_hg(float c, float g) { float q = g * g; return (1.0 - q) / pow(max(1.0 + q - 2.0 * g * c, 1e-3), 1.5); }
vec2 cl_wind() { return uWind * uTime * uCloudH.w * uCloudH.z; }

// how much of a column holds cloud, and how high it stands
vec2 cl_column(vec2 p) {
	vec4 w = textureLod(cl_weather, (p - cl_wind()) / cl_size.w + cl_at.xy, 0.0);
	float c = clamp((w.r - (1.0 - uCloud.x)) / max(uCloud.x, 0.05) * 1.25, 0.0, 1.0);
	c *= smoothstep(cl_clear.x, cl_clear.y, length(p)) * smoothstep(cl_least * 0.5, cl_least * 1.5 + 1e-4, c) * smoothstep(cl_lone.x, cl_lone.y, w.a + (uCloud.x - 0.5) * 0.6);
	return vec2(c, mix(0.20, 1.0, w.g * c) * cl_size.x);
}
// density 0..1 at a point of a column; h its place in the cloud's own height
float cl_den(vec3 p, vec2 col, float fray, out float h) {
	h = (p.y - uCloudH.x) / col.y;
	if (col.x <= 0.01 || h <= 0.0 || h >= 1.0) return 0.0;
	// a flat foot, swelling shoulders, a crown that narrows
	float prof = smoothstep(0.0, 0.10, h) * (1.0 - smoothstep(0.30, 1.0, h));
	float keep = cl_full * col.x * (0.30 * (1.0 - smoothstep(cl_lid.x, cl_lid.y, h)) + 0.70 * prof) * smoothstep(0.0, 0.05, h);
	vec3 w = vec3(cl_wind(), 0.0).xzy;
	float s = textureLod(cl_shape, (p - w) / cl_size.y, 0.0).r;
	float d = clamp((s - (1.0 - keep)) / max(keep, 0.05), 0.0, 1.0);
	// a crown stands on a heap: what has nothing under it is no cloud
	if (d > 0.0 && h > 0.26) {
		float b = textureLod(cl_shape, (vec3(p.x, uCloudH.x + 0.20 * col.y, p.z) - w) / cl_size.y, 0.0).r;
		d *= mix(1.0, smoothstep(-0.10, 0.10, b - 1.0 + cl_full * col.x), smoothstep(0.26, 0.42, h));
	}
	float thin = cl_wisp * (1.0 - smoothstep(0.38, 0.85, col.x));
	if (fray > 0.0 && d > 0.0) {
		float q = textureLod(cl_detail, (p - w * 1.3) / cl_size.z, 0.0).r;
		q = 0.68 * q + 0.32 * textureLod(cl_detail, (p - w * 1.5) / (cl_size.z * 0.31) + 0.4, 0.0).r;
		// wisps at the foot, billows at the crown
		float e = min(fray * (1.0 + 0.7 * thin) * mix(q, 1.0 - q, smoothstep(0.05, 0.35, h)) * (1.0 - smoothstep(0.25, 0.85, d) * (1.0 - 0.7 * thin)), 0.97);
		d = clamp((d - e) / (1.0 - e), 0.0, 1.0);
	}
	return d * (1.0 - 0.70 * thin);
}

// rgb linear and premultiplied, a covered; z the mean distance
vec4 cl_heaps(vec3 o, vec3 d, float jit, int steps, bool fine, vec3 sun, vec3 up, vec3 low, out float z) {
	z = 0.0;
	float t0 = (uCloudH.x - o.y) / d.y, t1 = min((uCloudH.x + cl_size.x - o.y) / d.y, 78000.0);
	if (d.y < 0.012 || t0 > 70000.0) return vec4(0.0);
	float ct = dot(d, uSunDir), T = 1.0;
	float ph0 = 0.68 * min(cl_hg(ct, 0.80), 9.0) + 0.32 * cl_hg(ct, -0.22), ph1 = cl_hg(ct, 0.35);
	vec3 c = vec3(0.0);
	// long strides over open sky, short ones once a column holds cloud
	float big = max((t1 - t0) / float(steps) * 2.2, 90.0), t = t0 + big * jit * 0.5;
	bool in_ = false; int gap = 0;
	for (int i = 0; i < steps * 2; i++) {
		if (t > t1 || T < 0.02) break;
		vec3 p = o + d * t;
		float small = max(t * (fine ? 0.0042 : 0.02), 34.0);
		float fray = fine ? cl_fray.x * (1.0 - cl_fray.y * smoothstep(12000.0, 42000.0, t)) : 0.0;
		vec2 col = cl_column(p.xz);
		bool may = col.x > 0.01 && p.y - uCloudH.x < col.y;
		if (!in_) {
			if (!may) { t += big; continue; }
			in_ = true; gap = 0;
			t = max(t - big * 0.9, t0) + small * jit;
			continue;
		}
		if (!may) { gap++; if (gap > 9) { in_ = false; t += big * 0.5; continue; } }
		else gap = 0;
		float h, s = may ? cl_den(p, col, fray, h) : 0.0;
		if (s > 0.0) {
			// toward the sun, in lengthening strides
			float tau = 0.0, q = 60.0, r = 0.0;
			for (int k = 0; k < 5; k++) {
				if (!fine && k > 2) break;
				r += q; float hh; vec3 g = p + uSunDir * r;
				tau += cl_den(g, cl_column(g.xz), k < 2 ? fray : 0.0, hh) * q; q *= 1.95;
			}
			tau *= cl_thick;
			float lit = ph0 * exp(-tau) * 0.52 + ph1 * exp(-tau * 0.30) * 0.42 + 0.30 * exp(-tau * 0.09);
			lit *= 1.0 - 0.45 * exp(-s * cl_thick * 300.0);               // thin new edges scatter little back
			vec3 a = mix(low, up, smoothstep(0.0, 0.9, h)) * (0.55 + 0.45 * h);
			float k = exp(-s * cl_thick * small), w = T * (1.0 - k);
			c += w * (sun * lit + a);
			z += w * t;
			T *= k;
		}
		t += small;
	}
	float a = 1.0 - T;
	z /= max(a, 1e-3);
	return vec4(c, a);
}

vec4 cl_all(vec3 d, vec3 o, float jit, bool full) {
	if (d.y < 0.004) return vec4(0.0);
	vec3 sun = pow(max(uSunC, vec3(0.0)), vec3(2.2)) * uSunI * (1.0 - uEclipse) * cl_gain.x;
	vec3 zen = pow(max(uZen, vec3(0.0)), vec3(2.2)), hor = pow(max(uHor, vec3(0.0)), vec3(2.2)), air = pow(max(atmSkyAir(d), vec3(0.0)), vec3(2.2));
	vec3 up = mix(zen, hor, 0.45) * 1.15 * cl_gain.y, low = mix(hor, zen, 0.35) * 0.62 * cl_gain.y;
	float cs = dot(d, uSunDir);
	vec4 r = vec4(0.0);                                                  // premultiplied, linear
	// the veil, combed out along the wind
	float v = (uCloudH.y - o.y) / d.y;
	if (v > 0.0 && v < 200000.0) {
		vec2 p = (o.xz + d.xz * v - cl_wind() * 1.6) / 52000.0 + cl_at.zw;
		float a = textureLod(cl_weather, p, 0.0).b, b = textureLod(cl_weather, p * vec2(2.7, 3.3) + 0.31, 0.0).b, m = textureLod(cl_weather, p * 0.41 + 0.6, 0.0).r;
		float n = smoothstep(0.42, 0.95, a * 0.62 + b * 0.38 + 0.30 * (m - 0.5));
		float k = n * cl_gain.w * smoothstep(0.02, 0.16, d.y);
		vec3 c = sun * (0.16 + 0.10 * cl_hg(cs, 0.72)) + mix(zen, hor, 0.5) * 0.65;
		c = mix(c, air, 1.0 - exp(-v / 90000.0));
		r = vec4(c * k, k);
	}
	// the sheet: small cells in patches, each shaded by the ones between it and the sun
	float u = (uCloudH.x + 2900.0 - o.y) / d.y;
	if (u > 0.0 && u < 90000.0 && cl_gain.z > 0.0) {
		vec2 p = o.xz + d.xz * u - cl_wind() * 1.3, s2 = normalize(uSunDir.xz + 1e-5);
		float m = textureLod(cl_weather, p / 71000.0 + cl_at.wz + 0.17, 0.0).g;
		float n = textureLod(cl_shape, vec3(p / 5200.0, 0.37).xzy, 0.0).r * 0.62 + textureLod(cl_shape, vec3(p / 2100.0, 0.71).xzy, 0.0).r * 0.38;
		float n2 = textureLod(cl_shape, vec3((p + s2 * 260.0) / 5200.0, 0.37).xzy, 0.0).r * 0.62 + textureLod(cl_shape, vec3((p + s2 * 190.0) / 2100.0, 0.71).xzy, 0.0).r * 0.38;
		float k = smoothstep(0.50, 0.86, n * 0.75 + 0.55 * (m - 0.32)) * cl_gain.z * smoothstep(0.03, 0.14, d.y);
		float sh = clamp(0.55 + (n - n2) * 2.4, 0.0, 1.0);
		vec3 c = sun * (0.10 + 0.34 * sh + 0.07 * cl_hg(cs, 0.70)) + mix(zen, hor, 0.55) * 0.60;
		c = mix(c, air, 1.0 - exp(-u / 42000.0));
		r = vec4(c * k, k) + r * (1.0 - k);
	}
	float z;
	vec4 h = cl_heaps(o, d, jit, full ? 64 : 18, full, sun, up, low, z);
	if (h.a > 0.002) {
		float f = 1.0 - exp(-z / 46000.0);
		h.rgb = mix(h.rgb, air * h.a, f);
		h *= smoothstep(0.012, 0.045, d.y) * (1.0 - smoothstep(36000.0, 66000.0, z));
		r = h + r * (1.0 - h.a);
	}
	return r;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	if (AT_HALF_RES_PASS) {
		float j = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		vec4 c = cl_all(d, uCamPos, j, !AT_CUBEMAP_PASS);
		// the composite mixes colours as shown, not as light; times its cover here, so the small picture enlarges without a rim
		COLOR = pow(max(c.rgb / max(c.a, 1e-3), vec3(0.0)), vec3(1.0 / 2.2)) * c.a;
		ALPHA = c.a;
	} else {
		vec4 h = HALF_RES_COLOR;
		h.rgb /= max(h.a, 1e-4);
		vec3 c = vec3(0.0);
		if (!AT_CUBEMAP_PASS && dot(d, uGiantDir) > 0.84) {
			// the ring stands nearly edge-on, thinner than a pixel, and its shadow on the Giant likewise: four looks across it
			vec3 u = normalize(uRingN - d * dot(d, uRingN)) * uPixAng * 0.30;
			for (int i = 0; i < 4; i++) c += pow(max(atmSkyC(d + u * (float(i) - 1.5), h, true), vec3(0.0)), vec3(2.2)) * 0.25;
		} else {
			c = pow(max(atmSkyC(d, h, true), vec3(0.0)), vec3(2.2));
		}
		// a low sun lights the dust between us and it: a broad warm bloom, brightest where no cloud stands before it
		float cs = max(dot(d, uSunDir), 0.0);
		vec3 sun = pow(max(uSunC, vec3(0.0)), vec3(2.2)) * uSunI * (1.0 - uEclipse) * cl_glow;
		float low = smoothstep(0.55, 0.10, uSunDir.y) * smoothstep(-0.06, 0.03, uSunDir.y);
		float flat_ = pow(max(dot(normalize(d.xz + 1e-5), normalize(uSunDir.xz + 1e-5)), 0.0), 5.0) * exp(-max(d.y, 0.0) / 0.055);
		c += sun * low * (0.10 * flat_ + 0.075 * pow(cs, 7.0) + 0.24 * pow(cs, 36.0) + (0.75 * pow(cs, 240.0) + 2.6 * pow(cs, 2600.0)) * (1.0 - 0.8 * h.a)) * smoothstep(-0.10, 0.02, d.y);
		float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
		COLOR = max(mix(vec3(l), c, cl_tone.w), vec3(0.0)) * mix(cl_low.rgb, cl_tone.rgb, smoothstep(0.0, cl_low.w, d.y));
	}
}
