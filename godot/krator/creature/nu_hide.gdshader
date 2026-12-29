shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HIDE of the nightmare urchin: its ball, its face with lids and lips and gums, its arms.
//   colour      red: how much of it is wet flesh; green: how deep it lies (black there); blue: how wrinkled it is; alpha: horn (a claw)
//   custom0     x: goes with the jaw (1) or with the upper lip (below 0); y: a lid's edge (1 upper, -1 lower), which turns about its eye; z: which eye (-1, 1);
//               w: a corner of the mouth, which the grin draws up
#include "nu_lib.gdshaderinc"
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hgt : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float R = 1.0;
uniform float t = 0.0;
uniform float tile = 0.9;                 // in balls
uniform float nscale = 1.0;
uniform float gape = 0.0;                 // 0: teeth set; 1: as wide as it goes
uniform float grin = 0.0;
uniform float lid = 0.5;                  // 0 shut, 1 wide
uniform vec3 eye = vec3(0.45, 0.28, 0.72);      // the right eye's middle, in balls (the other is its mirror image)
uniform float brow = 0.12;                // how the lids' axes lean
uniform float gaze = 0.0;                 // how far up it looks, radians: the lids go with it
uniform float glow = 1.0;
uniform vec3 hide = vec3(0.0030, 0.0024, 0.0032);
uniform vec3 flesh = vec3(0.030, 0.0020, 0.0026);
uniform vec3 face_dir = vec3(0.0, 0.0, 1.0);      // the ball alone: it is hollow where the face is
uniform vec3 face_up = vec3(0.0, 1.0, 0.0);
uniform vec2 face_w = vec2(0.0);
uniform vec3 blood = vec3(0.50, 0.012, 0.016);
uniform vec3 edge = vec3(0.060, 0.016, 0.026);
uniform float take = 1.0;                 // how much of the light that falls on it it gives back
varying vec3 at;
varying vec3 an;
varying vec4 what;
varying float lids;

vec3 turnx(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z); }
vec3 turnz(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(c * p.x - s * p.y, s * p.x + c * p.y, p.z); }

void vertex() {
	at = VERTEX / R;
	an = NORMAL;
	what = COLOR;
	vec4 w = CUSTOM0;
	lids = abs(w.y);
	if (face_w.x > 0.0) {
		vec3 d = normalize(VERTEX);
		float c = clamp(dot(d, face_dir), -1.0, 1.0);
		vec3 g = d - face_dir * c;
		float up = dot(g, face_up) / max(length(g), 1e-4);
		float ed = 1.0 / sqrt(up * up / (face_w.x * face_w.x) + (1.0 - up * up) / (face_w.y * face_w.y));
		VERTEX *= mix(0.25, 1.0, smoothstep(0.86, 0.98, acos(c) / ed));
	}
	if (w.y != 0.0) {
		vec3 e = vec3(eye.x * w.z, eye.y, eye.z);
		float lean_ = brow * w.z;
		// looking out along the way from the middle: the lid turns about the line from one corner of its eye to the other
		float el = asin(clamp(e.y / length(e), -1.0, 1.0));
		float az = atan(e.x, e.z);
		vec3 p = VERTEX / R - e;
		vec3 n = NORMAL;
		// into the eye's own axes
		float ca = cos(-az), sa = sin(-az);
		p = vec3(ca * p.x + sa * p.z, p.y, -sa * p.x + ca * p.z);
		n = vec3(ca * n.x + sa * n.z, n.y, -sa * n.x + ca * n.z);
		p = turnx(p, el);
		n = turnx(n, el);
		p = turnz(p, -lean_);
		n = turnz(n, -lean_);
		float a = w.y > 0.0 ? -1.25 * lid : 0.50 * smoothstep(0.0, 0.30, lid) + 0.28 * lid;
		a -= gaze * 0.75 * smoothstep(0.0, 0.25, lid);
		p = turnx(p, a);
		n = turnx(n, a);
		p = turnz(p, lean_);
		n = turnz(n, lean_);
		p = turnx(p, -el);
		n = turnx(n, -el);
		p = vec3(ca * p.x - sa * p.z, p.y, sa * p.x + ca * p.z);
		n = vec3(ca * n.x - sa * n.z, n.y, sa * n.x + ca * n.z);
		VERTEX = (p + e) * R;
		NORMAL = n;
	}
	if (w.x != 0.0) {
		float a = w.x > 0.0 ? w.x * gape * 0.44 : w.x * gape * 0.20;
		VERTEX = turnx(VERTEX, a);
		NORMAL = turnx(NORMAL, a);
	}
	VERTEX.y += w.w * grin * 0.10 * R;
}

void fragment() {
	vec3 b = pow(abs(normalize(an)), vec3(4.0));
	b /= b.x + b.y + b.z;
	vec3 q = at / tile;
	float hh = nu_tri(hgt, q, b).r;
	vec3 m = nu_tri(nrm, q, b) * 2.0 - 1.0;
	// (four samples a pixel: this is asked for points beside its triangle too, and where a surface is seen upon its edge that is far beside. So what the corners say is kept
	// inside what a corner can say)
	vec4 is_ = clamp(what, 0.0, 1.0);
	float folds = clamp(lids, 0.0, 1.0);
	float k = nscale * mix(0.35, 1.0, is_.b);
	// (the hide's little normal is laid over the drawn one by the surface's own two ways)
	vec3 n = normalize(NORMAL);
	vec3 u = dFdx(VERTEX);
	u -= n * dot(u, n);
	// (where the hide is seen upon its edge there may be no way across it, and nothing has no direction)
	float ul = dot(u, u);
	u = ul > 1e-14 && ul < 1e14 ? u * inversesqrt(ul) : normalize(cross(n, abs(n.y) < 0.9 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	vec3 v = cross(n, u);
	NORMAL = normalize(n + (u * m.x + v * m.y) * k);
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	float wet = is_.r;
	float deep = is_.g;
	vec3 c = mix(hide * (0.45 + 1.1 * hh), flesh * (0.55 + 0.7 * hh), wet);
	ALBEDO = mix(c, vec3(0.0015, 0.0008, 0.0010), deep);
	float ro = mix(mix(0.24, 0.50, hh), 0.14 + 0.14 * hh, wet);
	ROUGHNESS = mix(ro, 0.22, is_.a * 0.7);
	SPECULAR = mix(0.24, 0.34, wet) * (1.0 - 0.95 * deep) * sqrt(take);
	ALBEDO *= take;
	float crack = smoothstep(0.30, 0.02, hh) * (1.0 - wet) * (1.0 - is_.a);
	EMISSION = (blood * glow * crack * (0.10 + 0.05 * sin(t * 0.9)) * (0.25 + 0.75 * is_.b) + edge * f * mix(0.42, 1.0, wet)) * (1.0 - deep) * (1.0 - 0.85 * folds);
	SPECULAR *= 1.0 - 0.6 * folds;      // (its lids are folds in the dark, not brows)
}
