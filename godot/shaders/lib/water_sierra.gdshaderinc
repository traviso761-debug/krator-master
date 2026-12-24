// THE SIERRA PASS (2026-12-21, the owner: "do 1-3" of godot/ADDON-EVAL-SIERRA-WATER.md): three opt-in layers for water_still and
// water_flow, each off at its zero default, so a material that never sets them draws as before.
// Formulas and constants after "Sierra Water" by Rehan (MIT licence, https://patch.gg/rehan/sierra-water, src/optics.js,
// src/spectrum.js, src/caustics.js); the notice is in godot/THIRD_PARTY_NOTICES.md. Written for Godot; not Sierra's code.
//   ssr_k   (W1) the land, trees and towns mirrored in the water: a ray marched from the surface against the depth buffer,
//           its colour read from the screen behind the water, faded by Fresnel, the screen's edge and how sure the hit is;
//           where it hits, the sky's reflection (the radiance map, through SPECULAR) gives way to it. Where it finds nothing
//           (off screen, the sky, behind the camera) the sky stays.
//   glint_k (W2) the sun's glitter: the lobe widened with distance (Sierra's alpha .028 by 8-50 m) and by how much the normal
//           turns across a pixel (Toksvig), stretched along the wind (Sierra's 1.21:1), and the old 0.15 metal let go.
//   waves_k (W3) a lake's wind waves from Sierra's two-band spectrum, baked to a looping slope array (tools/bake_lake_waves.py),
//           turned to Atmos's wind; waves_caustic_k: caustics on the bed from the same waves' curvature (the Jacobian of the
//           refracted sun's map, 1/|det(I - c d H)|, regularised), in place of the tiled caustic texture.
#ifndef K_WATER_SIERRA
#define K_WATER_SIERRA
#include "res://shaders/atmos_waves.gdshaderinc"

global uniform vec2 atm_wind;   // (water shaders do not include atmos.gdshaderinc, which declares it too)

uniform float ssr_k = 0.0;
uniform float ssr_far = 320.0;        // m: the march's reach
uniform float ssr_gain = 1.0;
uniform vec2 ssr_edge = vec2(0.06, 0.05);   // the share of the screen the mirror fades over at its sides, at its top
uniform float ssr_distort = 0.06;     // screen UV per unit of the wave normal's lean (Sierra's reflection distortion)
uniform float glint_k = 0.0;
uniform float waves_k = 0.0;
uniform float waves_gain = 1.0;
uniform float waves_caustic_k = 0.0;
uniform float waves_caustic_h = 1.0;  // the curvature's gain (art)
uniform sampler2DArray wave_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2DArray wave_curv : filter_linear_mipmap, repeat_enable;
uniform vec4 wave_scale = vec4(32.0, 6.4, 0.324, 0.204);   // the bands' tiles (m) and slope ranges (lake_waves.json)
uniform float wave_hmax = 4.556;                           // the short band's curvature range (1/m)
uniform float wave_loop = 8.0;                             // s

// Sierra's filmFresnel (optics.js:201-221): the unpolarised dielectric reflectance of water (n = 1.333), not Schlick's
float ws_fresnel(float v) {
	v = clamp(v, 0.0, 1.0);
	float t = sqrt(0.43722 + 0.56278 * v * v);
	float rs = (v - 1.333 * t) / (v + 1.333 * t);
	float rp = (t - 1.333 * v) / (t + 1.333 * v);
	return 0.5 * (rs * rs + rp * rp);
}

// W1: the reflected ray from a surface point `pos` (view space), marched in up to 32 growing steps against the depth
// buffer, then halved 5 times onto the crossing. Returns the colour behind the hit and how far to trust it (0: no hit).
// As Sierra's planar mirror: the ray leaves about the water's flat plane `fn` (view space), so neighbouring pixels agree
// on what they hit (the first cut marched about the wave normal and broke the banks' image into blotches), and the wave
// normal `vn` only moves where the hit is read on screen (ssr_distort). P / IP the projection and its inverse, IV the
// inverse view (for the world's up)
vec4 ws_ssr(sampler2D dtex, sampler2D stex, mat4 P, mat4 IP, mat4 IV, vec3 pos, vec3 vn, vec3 fn, float rough) {
	vec3 V = normalize(pos);
	vec3 R = reflect(V, fn);
	float up = (IV * vec4(R, 0.0)).y;
	// a ray toward the camera leaves the screen at once; one bent down into the water finds the bed, not a reflection
	float trust = (1.0 - smoothstep(-0.05, 0.35, R.z)) * smoothstep(-0.02, 0.04, up);
	if (trust <= 0.0) {
		return vec4(0.0);
	}
	float dist = length(pos);
	float t0 = 0.35 + 0.012 * dist;
	float grow = pow(max(ssr_far / t0, 2.0), 1.0 / 32.0);
	float t = t0;
	float t_prev = 0.0;
	bool hit = false;
	bool last = false;
	vec2 uv = vec2(0.0);
	for (int i = 0; i < 32; i++) {
		vec3 p = pos + R * t;
		vec4 c = P * vec4(p, 1.0);
		if (c.w <= 0.0) {
			break;
		}
		uv = c.xy / c.w * 0.5 + 0.5;
		if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) {
			// the step has left the screen: go back to the last of it that is on the screen and try there. (Given up here, a
			// hit just inside the edge was lost by a whole step, tens of metres far out, and the mirrored cliff ended on the
			// water in a hard curved line, before the fade at the screen's edge below could take it out)
			float on = t_prev;
			float off = t;
			for (int j = 0; j < 6; j++) {
				float m = 0.5 * (on + off);
				vec4 cm = P * vec4(pos + R * m, 1.0);
				vec2 um = cm.xy / max(cm.w, 1e-5) * 0.5 + 0.5;
				if (cm.w > 0.0 && um.x >= 0.0 && um.x <= 1.0 && um.y >= 0.0 && um.y <= 1.0) {
					on = m;
					uv = um;
				} else {
					off = m;
				}
			}
			if (on <= t_prev) {
				break;
			}
			t = on;
			p = pos + R * t;
			last = true;
		}
		float d = textureLod(dtex, uv, 0.0).r;
		if (d > 0.0) {
			vec4 s = IP * vec4(uv * 2.0 - 1.0, d, 1.0);
			float behind = s.z / s.w - p.z;   // > 0: the ray has passed behind what the screen shows there
			if (behind > 0.0 && behind < max(1.2, (t - t_prev) * 2.5)) {
				hit = true;
				break;
			}
		}
		if (last) {
			break;
		}
		t_prev = t;
		t *= grow;
	}
	if (!hit) {
		return vec4(0.0);
	}
	float a = t_prev;
	float b = t;
	for (int j = 0; j < 5; j++) {
		float m = 0.5 * (a + b);
		vec3 p = pos + R * m;
		vec4 c = P * vec4(p, 1.0);
		vec2 u2 = c.xy / c.w * 0.5 + 0.5;
		float d = textureLod(dtex, u2, 0.0).r;
		vec4 s = IP * vec4(u2 * 2.0 - 1.0, d, 1.0);
		if (d > 0.0 && s.z / s.w - p.z > 0.0) {
			b = m;
			uv = u2;
		} else {
			a = m;
		}
	}
	// the waves' wobble: read the hit a little aside, by the wave normal's lean off the plane; kept only where the moved
	// read still lands behind the water (not on the near bank or the sky)
	vec2 uw = uv + (vn.xy - fn.xy) * ssr_distort;
	float dw = textureLod(dtex, uw, 0.0).r;
	vec4 sw = IP * vec4(uw * 2.0 - 1.0, dw, 1.0);
	if (dw > 0.0 && sw.z / sw.w < pos.z - 0.5 && all(greaterThan(uw, vec2(0.0))) && all(lessThan(uw, vec2(1.0)))) {
		uv = uw;
	}
	vec2 e = min(uv, 1.0 - uv);
	trust *= smoothstep(0.0, ssr_edge.x, e.x) * smoothstep(0.0, ssr_edge.y, uv.y) * smoothstep(0.0, 0.05, 1.0 - uv.y);
	trust *= 1.0 - smoothstep(ssr_far * 0.7, ssr_far, b);
	// a rough surface and a long ray blur what is mirrored (the screen's mipmaps, as Sierra's footprint mip)
	float lod = clamp(rough * 10.0 + log2(1.0 + b * 0.005), 0.0, 4.0);
	return vec4(textureLod(stex, uv, lod).rgb, trust);
}

// W2: the roughness for the sun's glitter: Sierra's alpha = .009 + .014 rough + .028 smoothstep(8, 50, d) on top of the
// material's, plus the normal's turn across the pixel (Toksvig; dn = fwidth(vn), taken in fragment()). In and out as
// perceptual roughness (Godot's ROUGHNESS)
float ws_glint_rough(float rough, vec3 dn, float dist) {
	float a = rough * rough + glint_k * (0.028 * smoothstep(8.0, 50.0, dist) + 0.35 * dot(dn, dn));
	return clamp(sqrt(a), 0.0, 0.6);
}

// the wind's direction on the water (unit, world xz)
vec2 ws_wind_dir() {
	return length(atm_wind) > 1e-3 ? normalize(atm_wind) : vec2(1.0, 0.0);
}

// W3: the baked field read with its heading along +x (sx, sz signs for the wind's quadrant) or along +z (axes swapped),
// the two blended so their variance holds, between the loop's two frames about now. Tiles of 32 / 6.4 m divide the
// floating origin's 64 m, so a rebase leaves the pattern where it was
float ws_frame(out float f0, out float f1) {
	float L = float(textureSize(wave_tex, 0).z);
	float f = fract(atm_wave_t / wave_loop) * L;
	f0 = floor(f);
	f1 = mod(f0 + 1.0, L);
	return f - f0;
}

vec4 ws_read(sampler2DArray tx, vec2 q, float f0, float f1, float fa) {
	return mix(texture(tx, vec3(q, f0)), texture(tx, vec3(q, f1)), fa);
}

// the waves' slope (dh/dx, dh/dz) at world xz p
vec2 ws_wave_slope(vec2 p) {
	float f0;
	float f1;
	float fa = ws_frame(f0, f1);
	vec2 w = ws_wind_dir();
	float sx = w.x < 0.0 ? -1.0 : 1.0;
	float sz = w.y < 0.0 ? -1.0 : 1.0;
	float wx = w.x * w.x;
	// heading +-x: read at (sx x, z), the slope back (sx s.x, s.y); heading +-z: read at (sz z, x), back (s.y, sz s.x)
	vec2 qa = vec2(sx * p.x, p.y);
	vec2 qb = vec2(sz * p.y, p.x);
	vec2 s = vec2(0.0);
	if (wx > 0.02) {
		vec4 l = ws_read(wave_tex, qa / wave_scale.x, f0, f1, fa);
		vec4 h = ws_read(wave_tex, qa / wave_scale.y, f0, f1, fa);
		vec2 sa = (l.rg * 2.0 - 1.0) * wave_scale.z + (h.ba * 2.0 - 1.0) * wave_scale.w;
		s += sqrt(wx) * vec2(sx * sa.x, sa.y);
	}
	if (wx < 0.98) {
		vec4 l = ws_read(wave_tex, qb / wave_scale.x, f0, f1, fa);
		vec4 h = ws_read(wave_tex, qb / wave_scale.y, f0, f1, fa);
		vec2 sb = (l.rg * 2.0 - 1.0) * wave_scale.z + (h.ba * 2.0 - 1.0) * wave_scale.w;
		s += sqrt(1.0 - wx) * vec2(sb.y, sz * sb.x);
	}
	return s * waves_gain;
}

// the short band's curvature (hxx, hzz, hxz) at world xz p, turned as ws_wave_slope turns the slope
vec3 ws_wave_hess(vec2 p) {
	float f0;
	float f1;
	float fa = ws_frame(f0, f1);
	vec2 w = ws_wind_dir();
	float sx = w.x < 0.0 ? -1.0 : 1.0;
	float sz = w.y < 0.0 ? -1.0 : 1.0;
	float wx = w.x * w.x;
	vec3 H = vec3(0.0);
	if (wx > 0.02) {
		vec3 a = (ws_read(wave_curv, vec2(sx * p.x, p.y) / wave_scale.y, f0, f1, fa).rgb * 2.0 - 1.0) * wave_hmax;
		H += sqrt(wx) * vec3(a.x, a.y, sx * a.z);
	}
	if (wx < 0.98) {
		vec3 b = (ws_read(wave_curv, vec2(sz * p.y, p.x) / wave_scale.y, f0, f1, fa).rgb * 2.0 - 1.0) * wave_hmax;
		H += sqrt(1.0 - wx) * vec3(b.y, b.x, sz * b.z);
	}
	return H * waves_gain;
}

// the caustic's brightening of the bed at world xz p under `depth` m of water: the sun's rays bent by the waves converge
// and spread as 1 / |det(I - c d H)|, c = 1 - 1/n; regularised (Sierra's det(A'A + s^2 I)) and kept to [0.25, 4]
float ws_caustic(vec2 p, float depth) {
	vec3 H = ws_wave_hess(p) * waves_caustic_h;
	float cd = 0.25 * depth;
	float a = 1.0 - cd * H.x;
	float d = 1.0 - cd * H.y;
	float b = -cd * H.z;
	float det = a * d - b * b;
	return clamp(1.0 / sqrt(det * det + 0.04), 0.25, 4.0);
}
#endif
