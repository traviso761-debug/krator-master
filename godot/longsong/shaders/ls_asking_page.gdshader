shader_type spatial;
render_mode cull_back;
// A PAGE THAT IS BEING WRITTEN (the Register, in the Asking). Line under line: a number, and what somebody said they had come to remember.
//   upto   how many lines are written, and how much of the next: 10.5 is ten and a half
//   nums   how many lines have their number. It is put there before anything has been said
//   lens   how many signs were wanted for each
// The last few signs are wet, and shine. Laid with `strip`: v runs along the line and u down the page (a page bends along its lines).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D digits : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 size = vec2(0.56, 0.74);
uniform vec4 edge = vec4(0.055, 0.075, 0.040, 0.055);
uniform float pitch = 0.043;
uniform float high = 0.0285;
uniform float upto = 14.0;
uniform float nums = 14.0;
uniform float first = 0.0;
uniform int lens[14];
uniform float seed = 3.0;
uniform float wet = 0.0;
uniform vec3 tint = vec3(0.86, 0.80, 0.65);
uniform float tile = 0.9;

float h3(float a, float b, float c) {
	uvec3 q = uvec3(ivec3(int(a), int(b), int(c))) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float sign_at(int id, vec2 q, vec2 g0, vec2 g1) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	id = id == 3 ? 14 : id;
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	return textureGrad(signs, at, g0 * 52.0 / 512.0, g1 * 52.0 / 512.0).r;
}

float digit_at(int id, vec2 q, vec2 g0, vec2 g1) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) {
		return 0.0;
	}
	vec2 k = vec2(320.0, 128.0);
	vec2 at = (vec2(float(id % 5), float(id / 5)) * 64.0 + 6.0 + q * 52.0) / k;
	return textureGrad(digits, at, g0 * 52.0 / k, g1 * 52.0 / k).r;
}

void fragment() {
	float pid = floor(UV.x);
	vec2 p = vec2(UV.y, UV.x - pid) * size;
	vec2 gx = dFdx(UV.yx) * size;
	vec2 gy = dFdy(UV.yx) * size;
	float a_px = max(length(vec2(gx.x, gy.x)), length(vec2(gx.y, gy.y)));
	float x = p.x - edge.x;
	float y = p.y - edge.y;
	float adv = high * 1.07;
	float ln = floor(y / pitch);
	float n = floor(x / adv);
	float w = size.x - edge.x - edge.z;
	bool in_it = x > 0.0 && x < w && ln >= 0.0 && ln < 14.0;
	float ink = 0.0;
	float mean = 0.0;
	float shine = 0.0;
	if (in_it) {
		vec2 off = (vec2(h3(n, ln, seed + 31.0), h3(n, ln, seed + 32.0)) - 0.5) * 0.16;
		vec2 q = vec2(x / adv - n, (y / pitch - ln) * pitch / high - (pitch / high - 1.0) * 0.45) * vec2(1.07, 1.0) + off;
		float many = float(lens[int(ln)]);
		float t = n - 3.0;
		float done = floor(many * clamp(upto - ln, 0.0, 1.0) + 0.001);
		if (n < 2.0 && ln < nums) {
			float num = first + ln;
			ink = digit_at(int(mod(floor(num / (n < 1.0 ? 10.0 : 1.0)), 10.0)), q, gx / high, gy / high) * 0.8;
			mean = 0.22;
		} else if (t >= 0.0 && t < done) {
			bool gap = t > 0.5 && t < many - 1.5 && h3(t, ln, seed + 3.0) < 0.22;
			ink = gap ? 0.0 : sign_at(int(h3(t, ln, seed) * 63.99), q, gx / high, gy / high);
			mean = 0.26;
			shine = ln > upto - 1.01 ? wet * smoothstep(6.0, 1.0, done - t) : 0.0;
		}
	}
	float near = clamp(high / a_px / 3.0 - 0.15, 0.0, 1.0);
	ink = mix(mean * 0.7, ink, near);
	float d = abs(y - (ln + 0.95) * pitch);
	float line = in_it ? clamp((0.0004 + 0.5 * a_px - d) / a_px, 0.0, 1.0) * min(1.0, 0.0008 / a_px) : 0.0;
	vec3 sheet = texture(alb, (p + vec2(h3(seed, 1.0, 1.0), h3(seed, 2.0, 1.0))) / tile).rgb * tint;
	vec3 c = mix(sheet, mix(vec3(0.050, 0.036, 0.026), vec3(0.006, 0.006, 0.008), shine), clamp(ink, 0.0, 1.0) * mix(0.82, 0.96, shine));
	c = mix(c, vec3(0.10, 0.065, 0.040), line * 0.45);
	ALBEDO = c;
	ROUGHNESS = mix(0.86, 0.16, clamp(ink, 0.0, 1.0) * shine);
	SPECULAR = mix(0.18, 0.7, clamp(ink, 0.0, 1.0) * shine);
}
