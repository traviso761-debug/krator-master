shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE LAMP THAT IS CARRIED BY behind the household's bays (cd_shell_harem.gd). What is drawn is the paper behind their lattices: a hand in front of the lamp it is lit,
// where the one who carries it goes there is the shadow of a body, and behind them it is dark again. lamp: where it is now, way: where it is being taken (the world's axes, both).
uniform vec3 lamp = vec3(0.0, -1000.0, 0.0);
uniform vec3 way = vec3(0.0, 0.0, -1.0);
uniform float on = 0.0;
uniform vec3 paper = vec3(0.105, 0.082, 0.056);
uniform vec3 warm = vec3(1.0, 0.53, 0.20);
varying vec3 w;
float h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float fibre(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 d = w - lamp;
	float s = dot(d, way);
	float grain = 0.86 + 0.20 * fibre(vec2(s, d.y) * 31.0) + 0.10 * fibre(vec2(s * 9.0, d.y * 140.0));
	float g = pow(0.36 / (s * s + d.y * d.y + 0.36), 1.35);
	float u = s + 0.40;                                             // (from the middle of whoever it is)
	float body = smoothstep(0.045, -0.045, abs(u) - mix(0.17, 0.23, smoothstep(0.24, -0.10, d.y)) - 0.10 * smoothstep(-0.2, -1.1, d.y)) * smoothstep(0.34, 0.25, d.y + 0.30 * u * u);
	float head = smoothstep(0.022, -0.022, length(vec2(u * 1.12, d.y - 0.475)) - 0.125);
	float neck = smoothstep(0.03, -0.02, abs(u) - 0.055) * smoothstep(0.42, 0.36, d.y) * step(0.2, d.y);
	float dark = max(max(body, head), neck);
	dark = max(dark, 0.86 * smoothstep(0.02, -0.55, u) * smoothstep(1.15, 0.25, d.y + 0.35 * u));      // the shadow goes on behind them
	ALBEDO = paper * grain;
	ROUGHNESS = 0.85;
	SPECULAR = 0.15;
	EMISSION = warm * (g * grain * (1.0 - 0.96 * dark) * on * 1.5);
}
