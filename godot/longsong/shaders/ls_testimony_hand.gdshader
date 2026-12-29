shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// THE THIRD CLERK'S SCREEN (ls_z_testimony.gd): paper round a desk, with a lamp inside it, and on the paper whatever stands between the lamp and it. Nothing here is painted: every
// place on the paper looks back at the lamp, past a hand, a pen, a slope and somebody's back, and is as dark as they make it; so each side of the screen shows what that side would.
// Measures are the desk's own: x to the clerk's left, z the way the clerk looks, y from the floor
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 org = vec3(0.0);            // the desk's middle on the floor, in the world
uniform float turn = 0.0;                // which way the clerk looks (as a yaw)
uniform vec3 lamp = vec3(0.26, 1.122, -0.30);
uniform float size = 0.0085;             // the flame
uniform vec3 tint = vec3(1.0, 0.60, 0.27);
uniform float energy = 1.75;
uniform float pen = 0.0;                 // how long it has been writing (seconds)
uniform float hold = 0.0;                // 1: the pen is off the paper, and waits
uniform float up = 1.0;                  // whether the lamp is lit
uniform float mean_l = 0.5;
varying vec3 lp;
varying vec3 ln;

const float SLOPE = 0.08;                // of the desk, away from whoever writes

float hash(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float wob(float t) {
	float i = floor(t);
	float f = fract(t);
	return mix(hash(i), hash(i + 1.0), f * f * (3.0 - 2.0 * f)) * 2.0 - 1.0;
}

// how much of the lamp a rod from a to b, r thick, hides from p
float rod(vec3 p, vec3 a, vec3 b, float r) {
	vec3 d = p - lamp;
	vec3 e = b - a;
	vec3 w = lamp - a;
	float dd = dot(d, d);
	float de = dot(d, e);
	float ee = max(dot(e, e), 1e-6);
	float dw = dot(d, w);
	float ew = dot(e, w);
	float k = dd * ee - de * de;
	float s = k < 1e-7 ? 0.0 : clamp((de * ew - ee * dw) / k, 0.0, 1.0);
	float t = clamp((de * s + ew) / ee, 0.0, 1.0);
	s = clamp((de * t - dw) / dd, 0.0, 1.0);
	float m = length(lamp + d * s - a - e * t);
	float soft = size * (1.0 - s) + 0.0012 + 0.004 * s;
	return (1.0 - smoothstep(r - soft, r + soft, m)) * step(0.001, s) * step(s, 0.999);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
	vec3 n = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float s = sin(turn);
	float c = cos(turn);
	lp = vec3(w.x * c - w.z * s, w.y, w.x * s + w.z * c);
	ln = vec3(n.x * c - n.z * s, n.y, n.x * s + n.z * c);
}

void fragment() {
	// where the hand is: along a line, and back by way of the ink
	float u = fract(pen / 9.0);
	float line = mod(floor(pen / 9.0), 5.0);
	float w = clamp(u / 0.84, 0.0, 1.0);
	float ink = smoothstep(0.84, 0.90, u) * (1.0 - smoothstep(0.94, 1.0, u));
	vec3 o = vec3(0.085 - 0.17 * w, 0.0, 0.03 - 0.016 * line);
	o.x += 0.17 * smoothstep(0.90, 1.0, u);
	float busy = 1.0 - smoothstep(0.82, 0.86, u);
	float lift = smoothstep(0.55, 0.85, wob(pen * 0.9 + 7.0)) * busy;
	o += vec3(0.0065 * wob(pen * 5.1), 0.004 * wob(pen * 6.3 + 3.0) + 0.010 * lift, 0.0055 * wob(pen * 4.7 + 9.0)) * busy;
	o = mix(o, vec3(0.135, 0.050, 0.10), ink);
	o.y += o.z * SLOPE;
	o += vec3(0.004, 0.030, -0.006) * hold;
	vec3 KN = vec3(-0.036, 1.152, 0.040) + o;
	vec3 WR = vec3(-0.112, 1.118, -0.030) + o * 0.92;
	vec3 EL = vec3(-0.345, 1.122, -0.330) + o * 0.45;
	vec3 TP = vec3(0.022, 1.128, 0.082) + o;
	float k = 0.0;
	k = max(k, rod(lp, EL, mix(EL, WR, 0.62), 0.062));      // the sleeve, which is wide, and hangs
	k = max(k, rod(lp, mix(EL, WR, 0.30) - vec3(0.0, 0.020, 0.0), mix(EL, WR, 0.70) - vec3(0.0, 0.020, 0.0), 0.048));
	k = max(k, rod(lp, mix(EL, WR, 0.5), WR, 0.026));
	k = max(k, rod(lp, WR, KN, 0.031));
	k = max(k, rod(lp, WR + vec3(0.018, -0.010, 0.004), KN + vec3(0.010, -0.022, 0.006), 0.026));
	k = max(k, rod(lp, KN + vec3(0.002, 0.010, 0.0), vec3(0.004, 1.172, 0.070) + o, 0.0105));      // the first finger
	k = max(k, rod(lp, vec3(0.004, 1.172, 0.070) + o, TP, 0.0092));
	k = max(k, rod(lp, WR + vec3(0.040, 0.008, 0.030), vec3(-0.014, 1.140, 0.048) + o, 0.0125));      // the thumb
	k = max(k, rod(lp, vec3(-0.014, 1.140, 0.048) + o, TP + vec3(-0.004, -0.004, -0.006), 0.0100));
	k = max(k, rod(lp, KN + vec3(-0.004, -0.014, 0.010), vec3(0.004, 1.118, 0.076) + o, 0.0115));      // the others, folded
	k = max(k, rod(lp, KN + vec3(-0.012, -0.034, 0.010), vec3(-0.012, 1.104, 0.068) + o, 0.0125));
	k = max(k, rod(lp, vec3(0.040, 1.092, 0.096) + o, vec3(-0.066, 1.330, 0.030) + o, 0.0038));      // the pen
	k = max(k, rod(lp, vec3(0.180, 1.09, 0.170), vec3(0.180, 1.135, 0.170), 0.022));      // the ink
	// the slope it lies on: a plane, and where on it the light goes through
	{
		vec3 d = lp - lamp;
		float dn = d.y - SLOPE * d.z;
		float hn = lamp.y - 1.082 - SLOPE * lamp.z;
		float s = dn < -1e-5 ? clamp(-hn / dn, 0.0, 1.0) : 1.0;
		vec3 h = lamp + d * s;
		float soft = size * (1.0 - s) * 1.6 + 0.004;
		float inside = smoothstep(-soft, soft, 0.52 - abs(h.x)) * smoothstep(-soft, soft, 0.32 - h.z) * smoothstep(-soft, soft, h.z + 0.34);
		k = max(k, s < 0.999 ? inside : 0.0);
	}
	// and whoever it is
	k = max(k, rod(lp, vec3(0.0, 0.70, -0.60), vec3(0.0, 1.22, -0.57), 0.175));
	k = max(k, rod(lp, vec3(-0.17, 1.28, -0.58), vec3(0.17, 1.28, -0.58), 0.075));
	k = max(k, rod(lp, vec3(0.0, 1.50, -0.52), vec3(0.0, 1.56, -0.50), 0.092));
	k = max(k, rod(lp, vec3(-0.20, 1.24, -0.56), EL, 0.060));
	k = max(k, rod(lp, vec3(0.20, 1.24, -0.56), vec3(0.26, 1.02, -0.36), 0.055));
	k = max(k, rod(lp, vec3(0.26, 1.02, -0.36), vec3(0.17, 1.075, -0.12), 0.042));
	vec3 to = lamp - lp;
	float dd = dot(to, to);
	float cs = abs(dot(normalize(ln), to)) / sqrt(dd);
	float e = (0.35 + 0.65 * cs) / (0.12 + dd);
	vec2 uv = vec2(atan(lp.x, lp.z) * 1.25, lp.y) / 0.9;
	float t0 = dot(texture(alb, uv).rgb, vec3(0.333)) / max(mean_l, 0.02);
	float laid = 0.965 + 0.035 * sin(lp.y * TAU / 0.021);      // (the mould's wires)
	vec3 lit = tint * energy * up * e * mix(1.0, t0, 0.55) * laid;
	vec3 through = lit * (1.0 - 0.955 * k);
	// what the paper itself hands on, from the lit places to the dark ones
	through += tint * vec3(1.0, 0.62, 0.42) * energy * up * 0.030;
	EMISSION = through;
	ALBEDO = vec3(0.62, 0.55, 0.45) * mix(1.0, t0, 0.5) * 0.6;
	ROUGHNESS = 0.85;
	SPECULAR = 0.2;
}
