shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// CLOTH FROM THE DYE PITS, HUNG OUT TO DRY: every length its own colour, one step on from the last; dry and pale at its head, wet and deep at its foot, where what is
// left in it runs down. UV (cd_parts.gd `cloth`, as a picture): x the length's number, and 0..1 across it; y 0..1 from its head.
uniform float n = 60.0;
uniform float first = 0.0;
uniform vec2 size = vec2(1.02, 7.6);
uniform float sway = 0.34;
uniform float thin = 0.85;              // how much of the sun comes through
const vec3 KEY[8] = vec3[](vec3(0.80, 0.52, 0.03), vec3(0.80, 0.22, 0.01), vec3(0.62, 0.03, 0.015), vec3(0.52, 0.012, 0.15), vec3(0.20, 0.020, 0.26), vec3(0.03, 0.04, 0.26), vec3(0.008, 0.22, 0.34), vec3(0.03, 0.40, 0.24));

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float blow(vec3 w, float v) { return (sin(TIME * 0.62 + w.x * 0.42 + w.z * 0.6 - v * 1.9) + 0.35 * sin(TIME * 1.37 + w.x * 1.1 - v * 4.2)) * v * v; }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float v = UV.y;
	float a = blow(w, v), b = blow(w, v + 0.02);
	VERTEX += NORMAL * a * sway;
	NORMAL = normalize(NORMAL + vec3(0.0, 1.0, 0.0) * (b - a) * sway / (0.02 * size.y));
}

void fragment() {
	float id = floor(UV.x) - first;
	float t = clamp(id / max(n - 1.0, 1.0), 0.0, 1.0) * 7.0;
	int i = min(int(t), 6);
	vec3 c = mix(sqrt(KEY[i]), sqrt(KEY[i + 1]), smoothstep(0.0, 1.0, fract(min(t, 6.999))));
	c *= c;
	vec2 p = vec2(fract(UV.x), UV.y) * size;
	float runs = gn(vec2(p.x * 7.0 + id * 3.0, p.y * 0.35)) + 0.5 * gn(vec2(p.x * 19.0, p.y * 0.8 + id));
	float wet = smoothstep(0.42, 1.0, UV.y + 0.22 * runs);
	float uneven = gn(p * vec2(1.6, 0.9) + id * 7.0);
	c = pow(c, vec3(1.0 + 0.55 * wet)) * (1.0 + 0.16 * uneven);
	c = mix(c, vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))) * 0.5 + c * 0.7 + 0.03, 0.30 * (1.0 - wet));
	float far = fwidth(p.x);
	c *= 1.0 - 0.10 * (1.0 - smoothstep(0.0006, 0.003, far)) * (0.5 + 0.5 * sin(p.x * 1900.0) * sin(p.y * 1900.0));
	ALBEDO = c;
	ROUGHNESS = mix(0.85, 0.40, wet);
	SPECULAR = 0.25;
	BACKLIGHT = c * thin * (1.0 - 0.45 * wet);
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
