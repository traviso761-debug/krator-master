shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE THORNS of the nightmare urchin, one MultiMesh a tier. Every instance stands at the origin; where it grows, how long it is and which way it is hooked
// are its data, and the shader makes it: so they can tremble, bristle, lie down, lean toward whoever comes near, and make way for the face.
//   the mesh       y 0 (root) to 1 (tip), x and z its outline, 1 wide at the root
//   custom         the way it grows from the middle (x y z), its length in balls
//   colour         its own time, its thickness in balls, the way its hook turns, how hooked it is
#include "nu_lib.gdshaderinc"
uniform float R = 1.0;
uniform float t = 0.0;
uniform vec3 face_dir = vec3(0.0, 0.0, 1.0);
uniform vec3 face_up = vec3(0.0, 1.0, 0.0);
uniform vec2 face_w = vec2(1.08, 1.16);
uniform vec3 who = vec3(0.0, 0.0, 9.0);       // where somebody stands
uniform float lean = 0.0;                     // and how far they lean toward it, 0..1
uniform float spread = 1.0;                   // 1 bristling, 0 laid back
uniform float quake = 1.0;
uniform float grow = 1.0;                     // 0: none are left
uniform float glow = 1.0;
uniform vec3 hide = vec3(0.0036, 0.0030, 0.0038);
uniform vec3 blood = vec3(0.50, 0.012, 0.016);
uniform vec3 edge = vec3(0.060, 0.016, 0.026);
uniform float gloss = 0.30;
uniform float take = 1.0;
varying float along;
varying float own;
varying vec3 at;

void vertex() {
	vec3 d = normalize(INSTANCE_CUSTOM.xyz);
	float L = INSTANCE_CUSTOM.w * R * grow;
	float ph = COLOR.r * 6.2831853;
	float w = COLOR.g * R * mix(0.4, 1.0, grow);
	float turn = COLOR.b * 6.2831853;
	float hk = COLOR.a;
	float ruff;
	vec3 away;
	d = nu_part(d, face_dir, face_up, face_w, ruff, away);
	vec3 h = abs(d.y) < 0.92 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 s = normalize(cross(d, h));
	vec3 b = cross(s, d);
	vec3 side = cos(turn) * s + sin(turn) * b;
	// the way it points
	float jit = 0.45 + 0.55 * COLOR.r;
	vec3 ax = normalize(d + side * 0.20 * jit + away * ruff * 0.42);
	ax = normalize(mix(normalize(ax * 0.30 + (vec3(0.0, -0.55, 0.0) - face_dir * 0.75) * 0.85), ax, clamp(spread, 0.0, 1.0)));
	vec3 root = d * R * 0.955;
	if (lean > 0.0) {
		vec3 to = normalize(who - root);
		float k = lean * smoothstep(0.05, 0.95, dot(d, normalize(who))) * (0.30 + 0.70 * fract(COLOR.r * 7.31));
		ax = normalize(mix(ax, to, k * 0.72));
	}
	// a tremor in all of them, and now and then one that cannot keep still
	float tw = pow(max(0.0, sin(t * 0.55 + ph * 3.0)), 18.0);
	float q = quake * (0.007 + 0.050 * tw);
	ax = normalize(ax + s * q * sin(t * 9.0 + ph * 5.0) + b * q * sin(t * 11.3 + ph * 9.0) + s * 0.018 * sin(t * 0.8 + ph) + b * 0.018 * sin(t * 0.63 + ph * 2.0));
	vec3 hook = normalize(side - ax * dot(side, ax));
	float y = VERTEX.y;
	float y3 = y * y * y;
	vec3 c = root + ax * L * y + hook * L * hk * (0.09 * y * y + 0.17 * y3 * y) + vec3(0.0, -1.0, 0.0) * L * L / R * 0.018 * y * y;
	vec3 T = normalize(ax + hook * hk * (0.18 * y + 0.68 * y3) + vec3(0.0, -1.0, 0.0) * L / R * 0.036 * y);
	vec3 A = normalize(hook - T * dot(hook, T));
	vec3 B = cross(T, A);
	VERTEX = c + (A * VERTEX.x + B * VERTEX.z) * w;
	NORMAL = normalize(A * NORMAL.x + B * NORMAL.z + T * NORMAL.y);
	along = y;
	own = COLOR.r;
	at = vec3(UV.x, y * INSTANCE_CUSTOM.w, own);
}

void fragment() {
	float ring = 0.5 + 0.5 * sin(at.y * 70.0 + own * 40.0 + 3.0 * nu_vn(vec3(at.x * 6.0, at.y * 14.0, own * 30.0)));
	float grain = nu_vn(vec3(at.x * 22.0, at.y * 7.0, own * 50.0));
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = hide * (0.6 + 0.9 * grain) * mix(0.75, 1.15, ring);
	ROUGHNESS = clamp(gloss + 0.20 * grain + 0.10 * ring, 0.08, 1.0);
	SPECULAR = 0.24 * take;
	ALBEDO *= take;
	// (four samples a pixel: this is asked for points beside its triangle too, and where a thorn is seen from its end that is far beside. There `along` is under 0, the
	// glow at its root has no bound, and one such point is a white sun as wide as an eye)
	EMISSION = blood * glow * (0.55 + 0.45 * sin(t * 0.9 + own * 4.0)) * exp(-clamp(along, 0.0, 1.0) * 15.0) * 0.34 + edge * f * 0.30;
}
