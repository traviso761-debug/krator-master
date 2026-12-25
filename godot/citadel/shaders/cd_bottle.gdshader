shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE YEAR'S RED INK in the study's window, laid in at new year: the day comes through it. UV.y: how high in the bottle (0 its foot, 1 its neck); it is full to `full`, each a
// little differently. They are taken from the top shelf's left on, one after the other (`used`: how much of the year's is gone), and the empty ones are put back.
uniform vec3 stuff = vec3(0.30, 0.0075, 0.0085);      // (linear: against the day it is all but black, and ruby where the glass is thin)
uniform vec3 glass = vec3(0.115, 0.120, 0.100);
uniform float full = 0.62;
uniform vec3 day = vec3(0.0);
uniform float power = 1.0;
uniform float used = 0.0;
uniform vec4 rack = vec4(176.8, 183.2, 1.80, 0.48);      // in the world: from, to (z), the lowest shelf, from shelf to shelf (it does not move with the origin: PLAN.md 2)
varying float id;
varying float left;

float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void vertex() {
	id = h1(vec2(float(INSTANCE_ID % 4096), 3.0));
	vec3 w = MODEL_MATRIX[3].xyz;
	float row = clamp(floor((w.y - rack.z) / rack.w + 0.5), 0.0, 6.0);
	left = step(used, (6.0 - row + clamp((w.z - rack.x) / (rack.y - rack.x), 0.0, 0.999)) / 7.0);
}
void fragment() {
	float nv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float top = mix(0.035, full * (0.55 + 0.45 * pow(id, 0.4)), left);
	float in_ = 1.0 - smoothstep(top - 0.008, top + 0.008, UV.y);
	float lens = pow(nv, 1.7);
	float rim = pow(1.0 - nv, 1.6) * smoothstep(1.0, 0.80, 1.0 - nv);
	vec3 c = mix(glass * (0.10 + 0.90 * lens), stuff * (0.16 + 0.30 * lens + 1.9 * rim), in_);
	c += stuff * 1.5 * (1.0 - smoothstep(0.0, 0.022, abs(UV.y - top))) * lens;
	ALBEDO = mix(vec3(0.02), stuff * 0.10, in_);
	EMISSION = c * day * power;
	ROUGHNESS = 0.05;
	SPECULAR = 0.55;
}
