shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A THIN RAY OF LIGHT along its own y, 0 to 1: a ribbon that always faces one. (x of a vertex: which side, -1 or 1.) Dust goes along it.
uniform vec3 hue = vec3(1.0, 0.1, 0.05);
uniform float on = 1.0;
uniform float wide = 0.16;            // metres, the glow's
uniform float core = 0.022;           // and the ray's own
uniform float t = 0.0;
uniform float own = 0.0;
uniform float drunk = 0.0;            // 1: what it falls on takes it in before it gets there
varying float side;
varying float along;
varying float metres;

float h(float x) { return fract(sin(x * 127.1 + own * 31.7) * 4375.5453); }
float n1(float x) { float i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(h(i), h(i + 1.0), f); }

void vertex() {
	vec3 a = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 b = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 1.0)).xyz;
	vec3 p = mix(a, b, VERTEX.y);
	vec3 s = cross(b - a, p);
	s = normalize(length(s) > 1e-5 ? s : vec3(1.0, 0.0, 0.0));
	side = VERTEX.x;
	along = VERTEX.y;
	metres = length(b - a) * VERTEX.y;
	p += s * VERTEX.x * wide;
	POSITION = PROJECTION_MATRIX * vec4(p, 1.0);
}

void fragment() {
	float r = abs(side) * wide;
	float px = fwidth(side) * wide;
	float c = core + px * 0.5;
	float line = exp(-pow(r / c, 2.0)) * core / c;
	float glow = exp(-r / (wide * 0.24)) * 0.055;
	float dust = 0.55 + 0.45 * n1(metres * 2.6 - t * 0.7) + 0.7 * pow(n1(metres * 9.0 - t * 1.1 + 40.0), 6.0);
	float ends = mix(smoothstep(1.0, 0.97, along), 1.0 - smoothstep(0.50, 0.96, along), drunk);
	ALBEDO = (hue * (line * 0.62 + glow * 0.8) + vec3(1.0) * line * 0.018) * dust * ends * on;
}
