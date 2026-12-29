shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE STEPS THE LAMPS STAND ON (ls_z_chapels.gd): black with old butter, and about the foot of every lamp a pool of its own light. UV: x counts lamps (each whole number is one), y is
// how far in front of their line this is, in metres, along the step's face (behind them: less than 0). UV2 is not used: the tier's number stands in the whole thousands of x
uniform vec3 stone = vec3(0.016, 0.0115, 0.0085);
uniform vec3 fat = vec3(0.122, 0.060, 0.020);
uniform vec3 glow = vec3(1.0, 0.43, 0.10);
uniform float energy = 1.5;
uniform float each = 0.19;                // from one lamp to the next
varying vec3 wp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float tier = floor(UV.x / 1000.0);
	float x = UV.x - tier * 1000.0;
	float i = floor(x + 0.5);
	float e = 0.0;
	for (int j = -1; j <= 1; j++) {
		float n = i + float(j);
		float own = h1(vec2(n, tier + 3.0));
		float fl = 0.82 + 0.10 * sin(TIME * (4.1 + 3.0 * own) + own * 60.0) + 0.08 * sin(TIME * (9.3 + own) + own * 23.0);
		vec2 d = vec2((x - n) * each, UV.y);
		// (a lamp's own foot shades the ring next to it)
		float r = length(d);
		e += fl * (0.6 + 0.7 * own) * smoothstep(0.012, 0.055, r) / (1.0 + pow(r / 0.052, 2.3) * 1.35);
	}
	// butter that has gone over the edge
	float u = x * 3.0;
	float id = floor(u);
	float run = step(h1(vec2(id, tier)), 0.5) * (1.0 - smoothstep(0.10, 0.34, abs(fract(u) - 0.5))) * smoothstep(0.42 * h1(vec2(id, tier + 9.0)) + 0.16, 0.10, UV.y) * smoothstep(0.0, 0.10, UV.y);
	float spill = smoothstep(0.52, 0.80, vn(vec2(x * 0.9, UV.y * 9.0 + tier * 3.0)) * 0.7 + vn(vec2(x * 3.1, UV.y * 31.0)) * 0.3);
	float f = clamp(max(run, spill * 0.7), 0.0, 1.0);
	vec3 c = mix(stone * (0.7 + 0.6 * vn(wp.xz * 11.0 + wp.y * 7.0)), fat, f);
	ALBEDO = c;
	EMISSION = glow * energy * e * mix(0.45, 1.0, f);
	ROUGHNESS = mix(0.55, 0.20, f);
	SPECULAR = 0.5;
}
