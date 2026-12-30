shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;
// LINEN as the bath has it: never dyed, washed for years, thin enough for the day to come through it. UV in metres (across, down); pat: how its weaver has signed it.
uniform int pat = 0;                    // 0: a thread of indigo at either end; 1: three of them; 2: a broad one between two thin; 3: nothing; 4: nothing, and mended;
                                        // 5: dyed, with three broad bars at its ends; 6: dyed, a bar and pairs of thin lines the whole way down
uniform vec3 day = vec3(0.6);           // the light in the lantern over them (cd_mats.gd)
uniform float thin = 0.30;
uniform vec3 white = vec3(0.60, 0.56, 0.475);
uniform vec3 dye = vec3(0.055, 0.080, 0.150);
uniform float len = 2.1;                // how long one is
uniform float sway = 0.010;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX += NORMAL * sway * smoothstep(0.0, 1.2, UV.y) * sin(TIME * 0.7 + p.x * 1.3 + p.z * 1.9 + UV.y * 2.2);
}
// a line `half_` to either side of nought, as much of it as falls into a pixel w wide
float line(float d, float half_, float w) { return clamp((half_ + w * 0.5 - abs(d)) / w, 0.0, 1.0) * min(1.0, half_ * 2.0 / w); }
void fragment() {
	float wx = fwidth(UV.x) + 1e-5, wy = fwidth(UV.y) + 1e-5;
	float e = min(UV.y, len - UV.y);      // (from its nearer end)
	float r = 0.0;
	if (pat == 0) { r = line(e - 0.115, 0.0050, wy); }
	else if (pat == 1) { r = max(line(e - 0.100, 0.0035, wy), max(line(e - 0.118, 0.0035, wy), line(e - 0.136, 0.0035, wy))); }
	else if (pat == 2) { r = max(line(e - 0.150, 0.0160, wy), max(line(e - 0.112, 0.0025, wy), line(e - 0.188, 0.0025, wy))); }
	else if (pat == 5) { r = max(line(e - 0.110, 0.0300, wy), max(line(e - 0.200, 0.0180, wy), line(e - 0.258, 0.0080, wy))); }
	else if (pat == 6) {
		float t_ = abs(fract(UV.x / 0.183) - 0.5) * 0.183;
		r = max(line(e - 0.130, 0.0260, wy), max(line(t_ - 0.010, 0.0022, wx), line(t_ - 0.020, 0.0010, wx)) * 0.8);
	}
	// its threads: none as thick as the next, and here and there a knot in one
	float near = 1.0 - smoothstep(0.0009, 0.0040, max(wx, wy));
	float warp_ = vn(vec2(UV.x * 620.0, UV.y * 9.0)), weft = vn(vec2(UV.x * 9.0 + 40.0, UV.y * 560.0));
	float t = 1.0 + near * (0.20 * (warp_ - 0.5) + 0.24 * (weft - 0.5));
	t *= 0.94 + 0.12 * vn(vec2(UV.x * 2.0, UV.y * 46.0) + 7.0) * (1.0 - smoothstep(0.004, 0.02, wy));
	// it has lain folded: in eight, always along the same lines
	float fold = max(line(UV.y - len * 0.25, 0.0035, wy), max(line(UV.y - len * 0.5, 0.0035, wy), line(UV.y - len * 0.75, 0.0035, wy)));
	t *= 1.0 - 0.09 * fold;
	vec3 c = mix(white, dye, r * 0.86);
	if (pat == 4) {      // a square let in by somebody with good eyes
		vec2 q = abs(UV - vec2(0.66, 1.31)) - vec2(0.13, 0.095);
		float in_ = max(q.x, q.y);
		c *= mix(1.0, 0.83, 1.0 - smoothstep(-0.002, 0.002 + wx, in_));
		float run = abs(q.x) < abs(q.y) ? UV.y : UV.x;
		c *= 1.0 - 0.35 * line(in_ - 0.010, 0.0012, max(wx, wy)) * step(0.45, fract(run * 90.0));
		c *= 1.0 - 0.14 * line(in_ - 0.018, 0.004, max(wx, wy));
	}
	c *= t;
	ALBEDO = c;
	ROUGHNESS = 0.95;
	BACKLIGHT = c * 0.45;
	EMISSION = c * day * thin;
}
