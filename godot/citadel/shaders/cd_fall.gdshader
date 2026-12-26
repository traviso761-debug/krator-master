shader_type particles;
// LEAVES COMING DOWN out of a crown, one here and one there, each swinging on its way and turning over, and then it lies there for a while.
// CUSTOM: x z w where it lets go (0..1), y its age.
uniform vec3 wide = vec3(4.0, 2.0, 4.0);      // half the box they let go in
uniform float deep = 6.0;                     // the ground, so far under the middle of it
uniform float fall = 0.5;                     // metres a second
uniform vec3 one : source_color = vec3(0.8, 0.6, 0.1);
uniform vec3 two : source_color = vec3(0.9, 0.7, 0.2);

float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453); }

mat3 turn(vec3 a, float r) {
	float c = cos(r);
	float s = sin(r);
	float t = 1.0 - c;
	return mat3(vec3(t * a.x * a.x + c, t * a.x * a.y + s * a.z, t * a.x * a.z - s * a.y), vec3(t * a.x * a.y - s * a.z, t * a.y * a.y + c, t * a.y * a.z + s * a.x),
		vec3(t * a.x * a.z + s * a.y, t * a.y * a.z - s * a.x, t * a.z * a.z + c));
}

mat4 lies(vec4 c, float life) {
	float own = h1(c.x * 311.0 + c.w * 77.0);
	float f = fall * (0.75 + 0.5 * own);
	float top = (c.z * 2.0 - 1.0) * wide.y;
	float down = (top + deep) / f;                    // when it is there
	float a = min(c.y, down);
	float ph = own * 40.0;
	float slow = smoothstep(down, down - 1.2, c.y);
	vec3 p = vec3((c.x * 2.0 - 1.0) * wide.x, top - f * a, (c.w * 2.0 - 1.0) * wide.z);
	p += vec3(sin(a * 1.9 + ph), 0.22 * sin(a * 3.8 + ph * 2.0) * slow, cos(a * 1.5 + ph * 1.3)) * 0.30 * min(a, 1.0);
	p.y = max(p.y, -deep + 0.012);
	vec3 ax = normalize(vec3(cos(ph), 0.35, sin(ph)));
	mat3 r = turn(ax, (0.9 * sin(a * 1.9 + ph + 0.6) + a * (own - 0.5) * 2.2) * slow) * turn(vec3(0.0, 1.0, 0.0), ph * 3.0 + a * (own - 0.5));
	float s = (0.75 + 0.5 * h1(own * 19.0)) * smoothstep(0.0, 0.25, c.y) * smoothstep(life, life - 1.5, c.y);
	return mat4(vec4(r[0] * s, 0.0), vec4(r[1] * s, 0.0), vec4(r[2] * s, 0.0), vec4(p, 1.0));
}

void start() {
	float n = float(INDEX) * 7.0 + float(NUMBER % uint(977)) * 3.0;
	CUSTOM = vec4(h1(n + 1.0), 0.0, h1(n + 2.0), h1(n + 3.0));
	COLOR = vec4(mix(one, two, h1(n + 5.0)), 1.0);
	TRANSFORM = lies(CUSTOM, LIFETIME);
}

void process() {
	CUSTOM.y += DELTA;
	TRANSFORM = lies(CUSTOM, LIFETIME);
}
