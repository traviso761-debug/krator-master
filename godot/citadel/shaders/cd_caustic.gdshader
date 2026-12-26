shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// LIGHT THROWN UP OFF WATER onto a vault or a wall: laid a finger's breadth in front of it. UV in metres.
uniform vec3 col = vec3(1.0, 0.86, 0.62);
uniform float energy = 0.35;
uniform float scale = 0.9;               // 1: its meshes are about a metre and a half wide
uniform float speed = 0.22;
uniform float soft = 0.05;              // how large the light is that makes it: a flame's folds have no sharp edge
uniform float bent = 0.50;               // how far the light has come: under .4 it only gathers, over .5 it is folded, and every fold has two edges
uniform vec3 at = vec3(0.0);            // the water's middle, in the plan's metres; reach: how far from it the light gets
uniform float reach = 9.0;
uniform float by_sun = 0.0;             // 1: it is the sun's own light and goes with it
uniform vec2 fade = vec2(1000.0, 1001.0);      // between these heights it dies away
uniform vec3 stands = vec3(0.0);        // where the citadel itself is, in a larger world (cd_mounted.gd)
global uniform vec3 cd_sun;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - stands; }
// The water is ten small swells. Each bit of light leaves where they send it, and it is bright where many arrive at one place: there the map from the water to the wall
// is folded (its determinant goes through nought). x, y: which way a swell runs and how short it is; z: how much it bends
const vec3 SWELL[10] = { vec3(1.00, 0.00, 1.00), vec3(-0.31, 1.12, 0.94), vec3(0.83, -0.92, 0.80), vec3(-1.37, -0.55, 0.74), vec3(0.42, 1.71, 0.62),
	vec3(1.93, 0.71, 0.55), vec3(-1.66, 1.49, 0.47), vec3(0.66, -2.45, 0.42), vec3(2.60, -1.12, 0.36), vec3(-2.37, -2.06, 0.30) };
float web(vec2 p, float t, float px) {
	vec2 q = p;
	vec3 h = vec3(0.0);                   // how the water is curved: along x, across, along y
	for (int k = 0; k < 3; k++) {
		vec2 g = vec2(0.0);
		h = vec3(0.0);
		for (int j = 0; j < 10; j++) {
			vec3 w = SWELL[j];
			float k2 = dot(w.xy, w.xy);
			float ph = dot(w.xy, q) + t * sqrt(sqrt(k2)) * 1.3 + float(j) * 2.399;
			float s = sin(ph) * w.z / k2, c = cos(ph) * w.z / k2;
			g += w.xy * c;
			h -= vec3(w.x * w.x, w.x * w.y, w.y * w.y) * s;
		}
		if (k < 2) { q = p - bent * g; }      // (whence it came)
	}
	float det = (1.0 + bent * h.x) * (1.0 + bent * h.z) - bent * bent * h.y * h.y;
	float v = max(1.0 / (abs(det) + soft + px * 0.6) - 0.55, 0.0) * 0.10;
	return v / (1.0 + v * 0.55);
}
void fragment() {
	float d = distance(wp, at);
	float up = 1.0 - smoothstep(fade.x, fade.y, wp.y);
	vec2 p = UV * scale * 3.0;
	ALBEDO = col * energy * mix(vec3(1.0), cd_sun, by_sun) * web(p, TIME * speed * 6.0, length(fwidth(p))) * smoothstep(reach, reach * 0.25, d) * up * up;
}
