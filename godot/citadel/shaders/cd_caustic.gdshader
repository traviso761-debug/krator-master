shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// LIGHT THROWN UP OFF WATER onto a vault or a wall: laid a finger's breadth in front of it. UV in metres.
uniform vec3 col = vec3(1.0, 0.86, 0.62);
uniform float energy = 0.35;
uniform float scale = 0.9;
uniform float speed = 0.22;
uniform vec3 at = vec3(0.0);            // the water's middle, in the world; reach: how far from it the light gets
uniform float reach = 9.0;
uniform float by_sun = 0.0;             // 1: it is the sun's own light and goes with it
global uniform vec3 cd_sun;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float net(vec2 p, float t) {
	float a = 1.0;
	vec2 q = p;
	for (int i = 0; i < 3; i++) {
		float k = float(i) * 1.9 + 1.0;
		q = p + vec2(cos(t * 0.9 * k - q.x) + sin(t + q.y), sin(t * 0.8 - q.y) + cos(t * 0.7 * k + q.x)) * 0.62;
		a = min(a, abs(sin(q.x * 1.3 + q.y * 0.4) * cos(q.y * 1.2 - q.x * 0.5)));
	}
	return pow(1.0 - a, 9.0);
}
void fragment() {
	float d = distance(wp, at);
	ALBEDO = col * energy * mix(vec3(1.0), cd_sun, by_sun) * net(UV * scale * 3.0, TIME * speed * 6.0) * smoothstep(reach, reach * 0.25, d);
}
