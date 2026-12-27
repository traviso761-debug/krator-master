shader_type canvas_item;
// WHAT THE EYE IS UNDER: the mask's inside (two level slits, the porcelain dim round them; k 1 as it goes on, then a faint rim one
// forgets), and the dark a lift goes through (fade).
uniform float k = 0.0;
uniform float fade = 0.0;
uniform float aspect = 1.7778;

float slit(vec2 p, vec2 c, vec2 h) {
	vec2 q = (p - c) / h;
	return pow(abs(q.x), 2.4) + pow(abs(q.y), 2.4);
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(aspect, 1.0);
	float open = mix(1.6, 0.34, k);
	float d = min(slit(p, vec2(-0.30, 0.0), vec2(0.62, open)), slit(p, vec2(0.30, 0.0), vec2(0.62, open)));
	float m = smoothstep(0.75, 1.5, d) * clamp(k * 1.6, 0.0, 1.0);
	float rim = smoothstep(0.55, 1.25, length(p * vec2(0.82, 1.15))) * 0.42 * smoothstep(0.0, 0.2, k);
	vec3 porcelain = vec3(0.030, 0.027, 0.024) * (1.0 - 0.6 * smoothstep(1.0, 3.0, d));
	float a = max(m, rim);
	COLOR = vec4(mix(porcelain, vec3(0.0), fade), max(a, fade));
}
