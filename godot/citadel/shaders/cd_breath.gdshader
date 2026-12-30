shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// WHAT COMES OUT OF A PIPE'S MOUTH WHEN THE TANK GOES OVER: the tower is cold and what is pressed out of it is not. A card before every mouth, its foot at the lip; it
// comes out, rises and is gone. `go`: how hard it blows (0..1); it runs round the room, so no two pipes breathe in the same moment. `t`: seconds since it began
uniform float go = 0.0;
uniform float t = 0.0;
uniform vec3 col = vec3(0.62, 0.66, 0.70);
varying float ph;
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	ph = float(INSTANCE_ID % 4096);
	vec3 to = CAMERA_POSITION_WORLD - o;      // it turns about the upright towards whoever looks
	vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), to));
	vec3 way = normalize(vec3(MODEL_MATRIX[2].x, 0.0, MODEL_MATRIX[2].z));
	vec3 w = o + r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0) + way * (0.06 + 0.34 * UV.y);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
}
void fragment() {
	float u = UV.y;
	float wave = pow(0.5 + 0.5 * sin(t * 1.1 - ph * 0.21), 3.0);
	float a = smoothstep(0.0, 0.10, u) * pow(1.0 - u, 1.4);
	a *= smoothstep(0.5, 0.12, abs(UV.x - 0.5) / mix(0.35, 1.0, u));
	a *= 0.35 + 0.9 * vn(vec2(UV.x * 3.0 + ph, u * 3.2 - t * 1.5));
	ALBEDO = col;
	ALPHA = clamp(a * go * wave * 0.34, 0.0, 1.0);
}
