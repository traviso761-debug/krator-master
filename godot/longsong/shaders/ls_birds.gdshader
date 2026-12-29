shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled, shadows_disabled;
// BIRDS. Each goes its own round, and nobody has to think of it: INSTANCE_CUSTOM is where in the round it is, how wide the round is, how fast, how high.
// Mesh: x along its wings, z the way it looks, one metre from tip to tip.
uniform int kind = 0;                   // 0: round and round a high place; 1: a long eight through a gate
uniform float span = 0.8;
uniform float flaps = 2.4;
uniform vec3 back = vec3(0.010, 0.011, 0.016);
uniform vec3 belly = vec3(0.016, 0.016, 0.018);
varying float up_k;

vec3 way(float t, vec4 c) {
	float a = t * c.z + c.x * 6.2832;
	if (kind == 0) {
		float r = c.y * (1.0 + 0.34 * sin(a * 0.37 + c.x * 20.0) + 0.13 * sin(a * 1.31 + c.x * 9.0));
		return vec3(cos(a) * r, c.w + 2.8 * sin(a * 0.71 + c.x * 13.0) + 0.9 * sin(a * 2.3 + c.x * 5.0), sin(a) * r * 0.8);
	}
	float s = sin(a);
	return vec3(1.15 * sin(2.0 * a + c.x * 3.0) + (5.5 + 4.0 * sin(c.x * 40.0)) * s * s * s * sin(a * 0.31 + c.x * 7.0), c.w + 2.6 * s * s + 0.45 * sin(a * 5.0 + c.x * 9.0), c.y * s);
}

void vertex() {
	vec4 c = INSTANCE_CUSTOM;
	float t = TIME;
	vec3 p0 = way(t, c);
	vec3 p1 = way(t + 0.06, c);
	vec3 p2 = way(t + 0.12, c);
	vec3 f = normalize(p1 - p0 + vec3(1e-5));
	vec3 s = normalize(cross(vec3(0.0, 1.0, 0.0), f));
	float turn = dot(s, (p2 - p1) - (p1 - p0)) * 90.0;
	vec3 u = normalize(cross(f, s) + s * clamp(turn, -0.9, 0.9));
	s = normalize(cross(u, f));
	float beat = sin(TIME * flaps * (5.4 + 1.6 * fract(c.x * 17.0)) + c.x * 40.0);
	float glide = smoothstep(-0.2, 0.5, sin(TIME * 0.7 + c.x * 31.0));      // (now and then they only lie on the air)
	float w = abs(VERTEX.x);
	vec3 v = VERTEX;
	v.y += w * mix(0.16, 0.75 * beat, glide * 0.9) - w * w * 0.25;
	v.x *= 1.0 - 0.18 * abs(beat) * glide;
	VERTEX = p0 + (s * v.x + u * v.y + f * v.z) * span;
	NORMAL = u;
	up_k = 1.0;
}

void fragment() {
	bool over = dot(NORMAL, VIEW) > 0.0;
	ALBEDO = over ? back : belly;
	ROUGHNESS = 0.8;
	NORMAL = over ? NORMAL : -NORMAL;
}
