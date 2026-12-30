shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
// THE POOL'S FLOOR FROM BELOW: a ring of glass with a lit room over the water, round a black stone. The light runs over it in nets, is strongest against the
// stone (a corona) and greener toward the rim. The mesh's own metres from the middle.
uniform vec3 col = vec3(0.72, 0.93, 1.0);
uniform float energy = 1.9;
uniform float r0 = 1.0;
uniform float r1 = 2.62;
varying vec3 lp;
void vertex() { lp = VERTEX; }
float net(vec2 p, float t) {
	float a = 1.0;
	vec2 q = p;
	for (int i = 0; i < 3; i++) {
		float k = float(i) * 1.9 + 1.0;
		q = p + vec2(cos(t * 0.9 * k - q.x) + sin(t + q.y), sin(t * 0.8 - q.y) + cos(t * 0.7 * k + q.x)) * 0.62;
		a = min(a, abs(sin(q.x * 1.3 + q.y * 0.4) * cos(q.y * 1.2 - q.x * 0.5)));
	}
	return pow(1.0 - a, 7.0);
}
void fragment() {
	float r = length(lp.xz);
	float f = clamp((r - r0) / (r1 - r0), 0.0, 1.0);
	float an = atan(lp.z, lp.x);
	float ray = 0.5 + 0.5 * sin(an * 23.0 + 2.0 * sin(an * 7.0 + TIME * 0.11)) * sin(an * 9.0 - TIME * 0.07);
	vec3 c = mix(vec3(1.0, 0.98, 0.94), col, smoothstep(0.0, 0.35, f));
	c = mix(c, col * vec3(0.55, 0.95, 0.92), smoothstep(0.5, 1.0, f));
	float e = energy * (0.42 + 0.75 * net(lp.xz * 2.1, TIME * 0.8) + 1.5 * exp(-f * 9.0) + 0.5 * ray * exp(-f * 3.0));
	ALBEDO = c * e;
}
