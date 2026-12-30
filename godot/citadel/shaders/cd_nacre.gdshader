shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// MOTHER OF PEARL, cut into scales no larger than a nail and laid in black lacquer, no two of them quite level, and over all of it a lacquer that one looks into (cd_thrones.gd).
// It has next to no colour of its own: what it shows belongs to the angle. Where a wave goes through it the scales become threads, and there is more black. UV.x: how open a point lies.
uniform float cell = 0.0135;
uniform float tilt = 0.10;
varying vec3 at;
varying vec3 nl;
varying vec3 ax;
varying vec3 ay;
varying vec3 az;
void vertex() {
	at = VERTEX;
	nl = NORMAL;
	ax = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
	ay = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	az = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
}
vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
void fragment() {
	vec3 n = normalize(nl);
	vec3 m = abs(n);
	vec2 p = (m.y > m.x && m.y > m.z) ? at.xz : (m.x > m.z ? at.zy : at.xy);
	vec2 q = p / vec2(cell, cell * 0.62);
	float px = max(max(length(dFdx(at)), length(dFdy(at))), 1e-5);
	float r0 = floor(q.y);
	vec2 id = vec2(0.0);
	float d = 0.0;
	bool got = false;
	for (int j = 0; j < 3; j++) {      // scales lie over one another like a fish's
		float r = r0 + float(j);
		float o = 0.5 * mod(r, 2.0);
		float c = floor(q.x + o);
		float g = length(vec2(q.x + o - c - 0.5, (q.y - r) * 0.62));
		if (!got && g < 0.62) { got = true; id = vec2(c, r); d = (0.62 - g) * cell; }
	}
	vec3 h = h3(id + 11.0);
	float fine = clamp(cell * 0.22 / px, 0.0, 1.0);
	// a long wave
	float w = at.y * 5.2 + 0.75 * sin(at.x * 4.3 + at.z * 2.4) + 0.32 * sin(at.z * 9.0 - at.x * 5.0 + at.y * 3.0);
	float f1 = abs(fract(w) - 0.5) * 2.0;
	float wave = smoothstep(0.62, 0.92, f1);
	float th = abs(fract(w * 14.0) - 0.5) * 2.0;
	float ew = fwidth(w * 14.0);
	float thread = mix(smoothstep(0.42 - ew, 0.42 + ew, th), 0.5, smoothstep(0.4, 1.2, ew));
	float joint = smoothstep(0.0003, 0.0003 + max(0.0004, px), d);
	joint = mix(0.88, joint, fine);
	float shell = mix(joint, thread, wave);
	vec3 nn = normalize(n + (h - 0.5) * 2.0 * tilt * fine * (1.0 - wave));
	vec3 vn = normalize(normalize(ax) * nn.x + normalize(ay) * nn.y + normalize(az) * nn.z);
	float f = clamp(dot(vn, normalize(VIEW)), 0.0, 1.0);
	float ph = f * 1.25 + (h.x - 0.5) * 0.16 * fine + 0.30 * sin(at.y * 3.1 + at.x * 2.3 + 1.7 * sin(at.z * 2.0 + at.x));
	vec3 sheen = 0.5 + 0.5 * cos(6.2831853 * (ph + vec3(0.02, 0.34, 0.60)));
	float s = dot(sheen, vec3(0.3, 0.5, 0.2));
	sheen = mix(vec3(s), sheen, 0.62);
	vec3 c = vec3(0.50, 0.54, 0.52) * (0.35 + 0.95 * sheen) * (0.80 + 0.35 * h.y * fine);
	c = mix(vec3(0.0060, 0.0055, 0.0075), c, shell);
	ALBEDO = c * mix(0.30, 1.0, smoothstep(0.15, 0.70, UV.x));
	NORMAL = vn;
	METALLIC = 0.72 * shell;
	ROUGHNESS = mix(0.07, 0.20, shell);
	SPECULAR = 0.6;
	CLEARCOAT = 0.7;
	CLEARCOAT_ROUGHNESS = 0.05;
}
