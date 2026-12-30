// Fourteen choughs, one mesh, one draw: each goes its own round of the tower, against the hand as everything here does, flaps in bursts and glides between them.
// UV: the corner in the bird's own axes (x to its right, y the way it flies, metres); UV2.x: which bird. VERTEX is only where it stands in the lists of what is drawn.
shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;

uniform vec3 coat : source_color = vec3(0.05, 0.05, 0.06);
uniform float speed = 8.5;                 // metres a second
uniform vec3 mid = vec3(0.0, 47.0, 0.0);   // the middle of their rounds
uniform vec2 far = vec2(17.0, 31.0);       // the least and the greatest round
uniform vec2 up = vec2(-13.0, 19.0);       // the lowest and the highest

float h1(float n) { return fract(sin(n * 91.345 + 3.1) * 47453.5453); }

vec3 place(float id, float t) {
	float r0 = mix(far.x, far.y, h1(id + 1.0));
	float a = t * speed / r0 + 6.2831853 * h1(id + 2.0);
	float r = r0 + 2.6 * sin(t * 0.21 + id * 2.3) + 1.3 * sin(t * 0.53 + id * 4.1);
	float y = mix(up.x, up.y, h1(id + 3.0)) + 3.2 * sin(t * 0.17 + id * 1.7) + 1.1 * sin(t * 0.61 + id * 0.9);
	return mid + vec3(cos(a) * r, y, -sin(a) * r);
}

void vertex() {
	float id = floor(UV2.x + 0.5);
	float t = TIME + 40.0 * h1(id + 7.0);
	vec3 p = place(id, t);
	vec3 f = normalize(place(id, t + 0.05) - p);
	vec3 inward = normalize(vec3(mid.x - p.x, 0.0, mid.z - p.z));
	vec3 u = normalize(vec3(0.0, 1.0, 0.0) + inward * 0.42);      // (it leans into the round)
	vec3 r = normalize(cross(f, u));
	u = cross(r, f);
	float wing = clamp((abs(UV.x) - 0.04) / 0.37, 0.0, 1.0);
	float burst = smoothstep(0.15, 0.6, sin(t * 0.43 + id * 1.9));
	float beat = sin(t * 17.0 + id * 2.0 - wing * 0.9);
	float lift = pow(wing, 1.25) * mix(0.075 + 0.012 * sin(t * 2.1 + id), 0.20 * beat, burst);
	VERTEX = p + r * (UV.x * (1.0 - 0.10 * wing * burst * abs(beat))) + f * UV.y + u * lift;
	NORMAL = u;
}

void fragment() {
	ALBEDO = coat;
	ROUGHNESS = 0.9;
	SPECULAR = 0.1;
}
