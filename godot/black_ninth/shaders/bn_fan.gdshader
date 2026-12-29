shader_type spatial;
render_mode blend_add, unshaded, cull_front, depth_draw_never, shadows_disabled, fog_disabled;
// WHAT THE NINTH LENS DOES WITH THE MORNING (bn_z_s9.gd, _prism): eight colours, one above the other, thrown down to the west. One function says what light there is at a place;
// `air` 1: the box they go through, seen by its dust, added up along the eye's ray; `air` 0: the black board they fall on.
// Axes: the crystal's middle is the origin, -x the way they go, y up, z along the crystal.
uniform float air = 1.0;
uniform vec3 lo = vec3(-2.7, -1.5, -0.7);         // the box, in those axes
uniform vec3 hi = vec3(-0.07, 0.05, 0.7);
uniform float turn = 0.0;                         // how far the crystal has been turned
uniform vec3 hue[8];
uniform float first = 0.145;                      // how steeply the first goes down (so much for each metre), and all eight
uniform float all = 0.397;
uniform float half_l = 0.48;
uniform float k = 1.0;
varying vec3 p;

vec3 light_at(vec3 q) {
	float x = -q.x;
	float s = (-q.y / max(x, 0.02) - first) / all * 8.0;
	float i = floor(s);
	if (x < 0.02 || i < 0.0 || i > 7.0) { return vec3(0.0); }
	float f = s - i;
	float soft = 0.05 + 0.10 / max(x, 0.2);
	float band = smoothstep(0.0, soft, f) * smoothstep(1.0, 1.0 - soft, f);
	float w = half_l + 0.03 * x;
	return hue[int(i)] * band * smoothstep(w, w - 0.05 - 0.02 * x, abs(q.z));
}

vec3 turned(vec3 q) { float c = cos(turn); float s = sin(turn); return vec3(c * q.x - s * q.z, q.y, s * q.x + c * q.z); }

void vertex() {
	p = VERTEX;
}

void fragment() {
	vec3 c = vec3(0.0);
	if (air > 0.5) {
		vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
		vec3 d = normalize(p - eye);
		vec3 a = (lo - eye) / d;
		vec3 b = (hi - eye) / d;
		vec3 mn = min(a, b);
		vec3 mx = max(a, b);
		float t0 = max(max(mn.x, max(mn.y, mn.z)), 0.0);
		float t1 = min(mx.x, min(mx.y, mx.z));
		float st = max(t1 - t0, 0.0) / 28.0;
		float j = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		for (int i = 0; i < 28; i++) {
			vec3 q = eye + d * (t0 + st * (float(i) + j));
			c += light_at(q) * (0.35 / max(-q.x, 0.25)) * st;
		}
	} else {
		c = light_at(turned(p));
	}
	ALBEDO = c * k;
}
