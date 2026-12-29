shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// SIX HUNDRED SEALS, THEIR FACES TO THE ROOM (ls_z_restore.gd). UV: the number of the seal along the wall and up it, and where on its face one is. What is cut away is dark and has the
// red of the last impression in it; what is left stands up pale and rubbed. No two are the same: a frame, a sign in the middle, what lies about it. One has nothing on it.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 blank = vec2(23.0, 6.0);
varying flat vec2 id;
varying vec2 at;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float bar(vec2 p, vec2 b) { vec2 d = abs(p) - b; return length(max(d, vec2(0.0))) + min(max(d.x, d.y), 0.0); }
mat2 rot(float a) { float s = sin(a); float c = cos(a); return mat2(vec2(c, s), vec2(-s, c)); }
vec2 fold(vec2 p, float n) { float a = 6.2831853 / n; float t = atan(p.x, p.y); t = mod(t + a * 0.5, a) - a * 0.5; return vec2(sin(t), cos(t)) * length(p); }

void vertex() {
	id = floor(UV + 1e-4);
	at = UV - id;
}

// what stands up on the face: below nought is stone, above it is cut away
float sign_(int w, vec2 p, float a, float b) {
	float r = length(p);
	if (w == 0) { return min(abs(r - 0.24) - 0.035, min(r - 0.07, bar(fold(p, 4.0 + floor(b * 3.0) * 2.0) - vec2(0.0, 0.15), vec2(0.022, 0.09)))); }                    // a wheel
	if (w == 1) { return min(r - 0.13, bar(fold(p, 8.0 + floor(b * 5.0)) - vec2(0.0, 0.225), vec2(0.022, 0.05))); }                                                // a sun
	if (w == 2) { vec2 q = p; q.y += 0.035 * sin(q.x * 24.0 + a * 6.0); return abs(mod(q.y + 0.055, 0.11) - 0.055) - 0.024 + step(0.27, abs(p.x)) * 0.1; }            // water
	if (w == 3) { float m = abs(p.x) * (1.1 + b * 0.6) + p.y; return max(min(abs(m - 0.16) - 0.030, m - 0.03), -p.y - 0.22); }                                   // a mountain
	if (w == 4) { vec2 q = vec2(abs(p.x), p.y + 0.24); float s = bar(p, vec2(0.016, 0.26)); for (int i = 0; i < 4; i++) { s = min(s, bar(rot(-0.75) * (q - vec2(0.075, 0.16 + 0.10 * float(i))), vec2(0.024, 0.060))); } return s; }      // barley
	if (w == 5) { float s = 1.0; for (int i = 0; i < 4; i++) { s = min(s, bar(p - vec2(0.0, -0.21 + 0.115 * float(i)), vec2(0.25 - 0.062 * float(i), 0.040))); } return s; }      // steps
	if (w == 6) { vec2 q = abs(p); return max(max(q.x - 0.05 - q.y * 0.75, q.y - 0.25), -(max(q.x - 0.01 - q.y * 0.55, q.y - 0.20))); }                          // an hourglass
	if (w == 7) { vec2 q = fold(p, 5.0 + floor(b * 3.0)); return max(q.y * 0.86 + abs(q.x) * (1.3 + a) - 0.24, -(r - 0.05)); }                                     // a star
	if (w == 8) { return min(bar(p - vec2(0.0, 0.06), vec2(0.23, 0.030)), min(bar(p - vec2(0.0, 0.17), vec2(0.27, 0.030)), min(bar(vec2(abs(p.x) - 0.15, p.y + 0.08), vec2(0.030, 0.17)), 1.0))); }      // a gate
	if (w == 9) { vec2 q = fold(p, 4.0 + floor(b * 5.0)) - vec2(0.0, 0.13); return min(length(q * vec2(1.7, 1.0)) - 0.095, r - 0.045); }                           // a flower
	if (w == 10) { return min(abs(abs(p.x) + abs(p.y) - 0.24) * 0.707 - 0.028, min(abs(abs(p.x) + abs(p.y) - 0.12) * 0.707 - 0.024, 1.0)); }                     // a lozenge
	if (w == 11) { float t = atan(p.y, p.x); return abs(mod(r - t / 6.2831853 * 0.115 * (a > 0.5 ? 1.0 : -1.0), 0.115) - 0.057) - 0.028 + step(0.27, r); }        // a coil
	if (w == 12) { vec2 q = vec2(abs(p.x), p.y); return min(bar(rot(0.5) * (q - vec2(0.07, 0.02)), vec2(0.026, 0.20)), min(length(p - vec2(0.0, 0.215)) - 0.055, bar(p - vec2(0.0, -0.03), vec2(0.13, 0.022)))); }      // somebody
	if (w == 13) { return max(r - 0.25, -(length(p - vec2(0.10 * (a > 0.5 ? 1.0 : -1.0), 0.04)) - 0.20)); }                                                      // a moon
	if (w == 14) { vec2 q = abs(p); return min(bar(q - vec2(0.12), vec2(0.085)), 1.0) * (b > 0.5 ? 1.0 : -1.0) + (b > 0.5 ? 0.0 : step(0.24, max(q.x, q.y)) * 0.4); }      // four fields
	vec2 q = vec2(p.x, abs(p.y) - 0.10); return min(abs(length(q * vec2(0.62, 1.0)) - 0.105) - 0.026, 1.0);                                                    // two links
}

void fragment() {
	vec2 p = at - 0.5;
	p.x = -p.x;      // (a seal is cut the wrong way round)
	float a = h2(id * 1.37 + 3.1);
	float b = h2(id * 2.11 + 17.0);
	float c = h2(id * 3.73 + 41.0);
	bool none = distance(id, blank) < 0.5;
	int shape = int(floor(c * 4.0));
	float r = length(p);
	float out_ = shape == 0 ? r - 0.455 : shape == 1 ? bar(p, vec2(0.40)) - 0.045 : shape == 2 ? max(max(abs(p.x), abs(p.y)) - 0.45, (abs(p.x) + abs(p.y)) * 0.707 - 0.45) : bar(p, vec2(0.33, 0.43)) - 0.02;
	float rim = abs(out_ + 0.045 + 0.02 * b) - (0.012 + 0.020 * a);
	float s = sign_(int(floor(a * 15.999)), rot(b > 0.93 ? 0.785 : 0.0) * p * (1.02 + 0.12 * b), c, b);
	float dots = length(fold(p, 12.0 + floor(b * 3.0) * 4.0) - vec2(0.0, 0.345)) - 0.018;
	float up = min(rim, s);
	up = c > 0.45 && shape != 3 ? min(up, dots) : up;
	up = none ? -0.1 : max(up, out_ + 0.02);
	float w = fwidth(p.x) * 0.9 + 0.004;
	float top = 1.0 - smoothstep(-w, w, up);
	float worn = vn(at * 9.0 + id * 5.0);
	float g = (textureGrad(alb, at * 0.35 + id * 0.17, dFdx(at) * 0.35, dFdy(at) * 0.35).g - 0.3);
	vec3 stone = mix(vec3(0.40, 0.33, 0.26), mix(vec3(0.34, 0.37, 0.31), vec3(0.44, 0.40, 0.36), a), step(0.4, c)) * (0.62 + 0.5 * b);
	stone = c > 0.88 ? vec3(0.085, 0.080, 0.078) : stone;
	vec3 face = stone * (0.86 + 0.5 * g + 0.22 * worn);
	vec3 deep = mix(vec3(0.185, 0.034, 0.018), vec3(0.070, 0.020, 0.013), worn) * (0.7 + 0.5 * a);
	vec3 col = mix(deep, mix(face, vec3(0.30, 0.05, 0.03), 0.22 * smoothstep(0.45, 0.8, worn) * (none ? 0.4 : 1.0)), top);
	col = none ? mix(face * 1.25, vec3(0.40, 0.10, 0.06), 0.30 * smoothstep(0.30, 0.0, r)) : col;
	col = out_ > 0.0 ? stone * 0.7 : col;
	ALBEDO = col;
	ROUGHNESS = mix(0.85, none ? 0.28 : 0.46, top);
	SPECULAR = 0.4;
	AO = mix(0.6, 1.0, top);
}
