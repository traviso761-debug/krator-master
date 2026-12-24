shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled;
// WHAT A TURNING THING OF POLISHED PLATES THROWS ABOUT A ROOM: flecks of light, each on its own ray out of `eye`, laid on whatever wall, floor or ceiling of the box it
// meets and drawn out where it grazes. CUSTOM0 holds a fleck's angle, height and size; UV the corner.
uniform vec3 eye = vec3(0.0, 1.8, 0.0);
uniform vec3 mid = vec3(0.0);
uniform vec3 reach = vec3(5.0);      // the room's half sizes, less a hand's breadth
uniform float turn = 0.0;
uniform float energy = 0.5;
uniform vec3 col = vec3(1.0, 0.93, 0.80);
varying vec2 q;
varying float k;
varying vec3 hue;

void vertex() {
	float a = CUSTOM0.x + turn;
	float e = CUSTOM0.y + 0.02 * sin(turn * 1.7 + CUSTOM0.x * 9.0);
	vec3 d = vec3(cos(a) * cos(e), sin(e), sin(a) * cos(e));
	vec3 s = mix(vec3(-1.0), vec3(1.0), step(vec3(0.0), d));
	vec3 t3 = (reach * s - (eye - mid)) / (d + s * 1e-5);
	float t = min(t3.x, min(t3.y, t3.z));
	vec3 n = t == t3.x ? vec3(-s.x, 0.0, 0.0) : (t == t3.y ? vec3(0.0, -s.y, 0.0) : vec3(0.0, 0.0, -s.z));
	float c = max(-dot(d, n), 0.30);
	vec3 u = d - n * dot(d, n);
	u = length(u) > 0.02 ? normalize(u) : normalize(cross(n, vec3(0.31, 0.7, 0.64)));
	vec3 w = cross(n, u);
	q = UV * 2.0 - 1.0;
	float big = CUSTOM0.z * t;
	VERTEX = eye + d * t + (u * q.y / c + w * q.x) * big;
	k = COLOR.a * c * smoothstep(1.0, 4.0, t);
	hue = COLOR.rgb;
	NORMAL = n;
}

void fragment() {
	float r = max(abs(q.x), abs(q.y) * 0.9 + abs(q.x) * 0.25);
	ALBEDO = hue * col * energy * k * pow(smoothstep(1.0, 0.0, r), 1.6);
}
