shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE HAIR OF SHADOW under the nightmare urchin: it hangs, whatever way it grows, and it is never quite still.
//   the mesh    y 0 (root) to 1 (end), x and z its outline
//   custom      the way it grows from the middle, its length in balls
//   colour      its own time, its thickness in balls, how far it stands out before it falls, how it curls
// It grows from the far side of the ball, away from the face (under a chin it would be a beard). With `column` it is not a strand but the dark they hang round: a
// tube, 1 wide and 1 long, drawn in toward its torn end.
#include "nu_lib.gdshaderinc"
uniform float R = 1.0;
uniform float t = 0.0;
uniform float grow = 1.0;
uniform float gather = 0.45;                  // how much they draw together toward their ends
uniform float sway = 1.0;
uniform vec3 face_dir = vec3(0.0, 0.0, 1.0);
uniform float behind = 0.30;                  // how far behind the middle those begin that would hang under the face
uniform float column = 0.0;                   // how long it is, in balls (0: a strand)
uniform vec3 hide = vec3(0.0022, 0.0018, 0.0026);
uniform vec3 edge = vec3(0.050, 0.014, 0.024);
uniform float take = 1.0;
varying float along;
varying float own;
varying vec2 round_;

vec3 line(vec3 d, float y, float L, float out_, float curl, float ph) {
	float e = 1.0 - exp(-y * 5.0);
	vec3 c = d * R * 0.95 + d * R * out_ * e;
	c.y -= L * pow(max(y, 0.0), 1.12);
	c.xz *= mix(1.0, 1.0 - gather, smoothstep(0.05, 1.0, y));
	float a = sway * R * 0.16 * y * y;
	float s1 = sin(t * 0.63 - y * 4.2 + ph), s2 = sin(t * 0.47 - y * 3.1 + ph * 1.7 + 1.3), s3 = sin(t * 1.55 - y * 11.0 + ph * 3.1);
	c.x += a * (s1 + 0.35 * s3) + R * curl * 0.10 * sin(y * 9.0 + ph) * y;
	c.z += a * (s2 + 0.30 * s3) + R * curl * 0.10 * cos(y * 8.0 + ph * 2.0) * y;
	return c;
}

// whatever would hang before the face goes round behind it
vec3 back(vec3 d) {
	float f = dot(d, normalize(vec3(face_dir.x, 0.0, face_dir.z) + vec3(0.0, 0.0, 1e-5)));
	return normalize(d - normalize(vec3(face_dir.x, 0.0, face_dir.z) + vec3(0.0, 0.0, 1e-5)) * max(0.0, f + behind) * 1.25);
}

vec3 tube(vec2 c, float y) {
	vec3 d = back(normalize(vec3(c.x * 0.74, -0.66, c.y * 0.74)));
	vec3 mid = line(back(vec3(0.0, -1.0, 0.0)), y, column * R * grow, 0.0, 0.0, 0.7);
	float w = mix(1.0, 0.16, pow(smoothstep(0.0, 1.0, y), 0.8)) * (1.0 + 0.10 * sin(atan(c.y, c.x) * 5.0 + y * 3.0) + 0.07 * sin(atan(c.y, c.x) * 11.0 - y * 5.0));
	vec3 at = line(d, y, column * R * grow, 0.0, 0.0, 0.7);
	return vec3(mid.x + (at.x - mid.x) * w, at.y, mid.z + (at.z - mid.z) * w);
}

void vertex() {
	round_ = vec2(0.0);
	if (column > 0.0) {
		vec2 c = VERTEX.xz;
		float y = VERTEX.y;
		vec2 c2 = vec2(c.x * 0.9994 - c.y * 0.0349, c.y * 0.9994 + c.x * 0.0349);
		vec3 p = tube(c, y);
		VERTEX = p;
		NORMAL = normalize(cross(tube(c, y + 0.02) - tube(c, y - 0.02), tube(c2, y) - p));
		if (dot(NORMAL, vec3(c.x, 0.0, c.y)) < 0.0) {
			NORMAL = -NORMAL;
		}
		along = y;
		own = 0.5;
		round_ = vec2(atan(c.y, c.x), y);
	} else {
		vec3 d = back(normalize(INSTANCE_CUSTOM.xyz));
		float L = INSTANCE_CUSTOM.w * R * grow;
		float ph = COLOR.r * 6.2831853;
		float w = COLOR.g * R * smoothstep(0.0, 0.2, grow);
		float y = VERTEX.y;
		vec3 c = line(d, y, L, COLOR.b, COLOR.a, ph);
		vec3 T = normalize(line(d, y + 0.02, L, COLOR.b, COLOR.a, ph) - line(d, y - 0.02, L, COLOR.b, COLOR.a, ph));
		vec3 h = abs(T.x) < 0.8 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
		vec3 A = normalize(cross(T, h));
		vec3 B = cross(T, A);
		VERTEX = c + (A * VERTEX.x + B * VERTEX.z) * w;
		NORMAL = normalize(A * NORMAL.x + B * NORMAL.z);
		along = y;
		own = COLOR.r;
	}
}

void fragment() {
	if (column > 0.0) {      // torn into strips toward its end
		float s = abs(sin(round_.x * 17.0 + 1.7 * sin(round_.x * 3.0) + round_.y * 2.0));
		if (round_.y > 0.42 + 0.55 * s + 0.10 * nu_vn(vec3(round_.x * 9.0, round_.y * 14.0, 0.0))) {
			discard;
		}
	}
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL = n;
	float f = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = hide * (0.7 + 0.6 * own);
	ROUGHNESS = 0.42 + 0.2 * own;
	SPECULAR = 0.35 * take;
	ALBEDO *= take;
	EMISSION = edge * f * (column > 0.0 ? 0.05 : 0.12) * (1.0 - 0.6 * clamp(along, 0.0, 1.0));
}
