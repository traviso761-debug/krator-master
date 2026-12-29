shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, shadows_disabled, cull_back;
// WHAT A RIVER THROWS ON A CEILING on a bright day: a net of light that never lies still. UV in metres; it fades out toward `far` metres from the window (UV.y 0).
uniform float energy = 0.0;
uniform float reach = 5.5;
uniform vec3 tone = vec3(1.0, 0.97, 0.88);

vec2 h22(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

float web(vec2 p, float t) {
	vec2 i = floor(p);
	vec2 f = p - i;
	float a = 8.0;
	float b = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = vec2(float(x), float(y));
			vec2 o = h22(mod(i + c, 512.0));
			o = 0.5 + 0.42 * sin(t + 6.2831 * o);
			float d = length(c + o - f);
			if (d < a) {
				b = a;
				a = d;
			} else if (d < b) {
				b = d;
			}
		}
	}
	return smoothstep(0.16, 0.0, b - a);
}

void fragment() {
	vec2 p = UV * vec2(1.7, 1.15);
	p += 0.18 * vec2(sin(p.y * 2.1 + TIME * 0.7), cos(p.x * 1.7 - TIME * 0.5));
	float n = web(p, TIME * 0.9) * 0.7 + web(p * 1.9 + 7.0, TIME * 1.3) * 0.35;
	float k = smoothstep(reach, 0.3, UV.y) * smoothstep(0.0, 0.25, UV.y);
	ALBEDO = tone * n * k * energy;
	ALPHA = 1.0;
}
