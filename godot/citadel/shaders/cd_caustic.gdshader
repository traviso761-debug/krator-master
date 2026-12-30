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
#include "res://citadel/shaders/cd_web.gdshaderinc"
void fragment() {
	float d = distance(wp, at);
	float up = 1.0 - smoothstep(fade.x, fade.y, wp.y);
	vec2 p = UV * scale * 3.0;
	ALBEDO = col * energy * mix(vec3(1.0), cd_sun, by_sun) * web(p, TIME * speed * 6.0, length(fwidth(p))) * smoothstep(reach, reach * 0.25, d) * up * up;
}
