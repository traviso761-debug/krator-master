shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE CARDS OF THE HALL OF HOURS: forty, one to a clock. A number; what is to be said about it; and under that, in as many hands as there have been, who has set it right, and by what.
// UV.x: the card's number (its whole part) and how far across; UV.y down it, 0..1. The Order's own signs and figures (LsMats `signs`, `digits`).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D digits : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 size = vec2(0.110, 0.160);
uniform float names[41];
uniform vec3 tint = vec3(0.80, 0.735, 0.60);

float h3(float a, float b, float c) {
	uvec3 q = uvec3(ivec3(int(a), int(b), int(c))) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float sign_at(int id, vec2 q, vec2 gx, vec2 gy) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 0.0; }
	id = id == 3 ? 14 : id;
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	return textureGrad(signs, at, gx * 52.0 / 512.0, gy * 52.0 / 512.0).r;
}

float digit_at(int id, vec2 q, vec2 gx, vec2 gy) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 0.0; }
	vec2 k = vec2(320.0, 128.0);
	vec2 at = (vec2(float(id % 5), float(id / 5)) * 64.0 + 6.0 + q * 52.0) / k;
	return textureGrad(digits, at, gx * 52.0 / k, gy * 52.0 / k).r;
}

void fragment() {
	float id = floor(UV.x + 1e-4);
	vec2 p = vec2(UV.x - id, UV.y) * size;
	vec2 gx = dFdx(vec2(UV.x, UV.y)) * size;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) * size;
	float ink = 0.0;
	float hand = 0.0;
	// the number: large, in red
	float H = 0.036;
	vec2 q = (p - vec2(0.012, 0.012)) / H;
	float tens = floor(id / 10.0);
	float red = 0.0;
	if (tens > 0.0) {
		red = max(digit_at(int(tens), q, gx / H, gy / H), digit_at(int(mod(id, 10.0)), q - vec2(0.92, 0.0), gx / H, gy / H));
	} else {
		red = digit_at(int(id), q, gx / H, gy / H);
	}
	// what there is to be said: a line or two in a clerk's hand
	float y = p.y - 0.056;
	float h = 0.0068;
	float ln = floor(y / 0.0092);
	float many = 1.0 + floor(h3(id, 1.0, 5.0) * 2.6);
	if (y > 0.0 && ln < many) {
		float n = floor((p.x - 0.012) / (h * 1.05));
		float len = mix(5.0, 12.0, h3(id, ln, 7.0));
		vec2 s = vec2((p.x - 0.012) / (h * 1.05) - n, (y - ln * 0.0092) / h);
		if (n >= 0.0 && n < len) {
			ink = sign_at(int(h3(n, ln, id) * 40.0), s, gx / h, gy / h) * step(0.14, h3(n, ln, id + 90.0));
		}
	}
	// a rule, and under it whoever has set it right: each in a hand of their own, larger and smaller, straight and not
	float y0 = 0.056 + many * 0.0092 + 0.006;
	float who = names[int(clamp(id, 0.0, 40.0))];
	float w = fwidth(p.y);
	ink = max(ink, (1.0 - smoothstep(0.0003, 0.0003 + w, abs(p.y - y0))) * 0.55 * step(0.012, p.x) * step(p.x, size.x - 0.012));
	float rows = floor((size.y - 0.010 - y0) / 0.0074);
	float r = floor((p.y - y0 - 0.0028) / 0.0074);
	for (float j = max(r - 1.0, 0.0); j <= r + 1.0; j += 1.0) {
		if (j >= min(who, rows)) { continue; }
		float hh = mix(0.0042, 0.0070, h3(id, j, 21.0));
		float slope = (h3(id, j, 22.0) - 0.5) * 0.10;
		float x0 = 0.013 + 0.010 * h3(id, j, 23.0);
		vec2 v = vec2(p.x - x0, p.y - y0 - 0.0034 - j * 0.0074 - slope * (p.x - x0));
		float n = floor(v.x / (hh * 1.02));
		float len = 3.0 + floor(h3(id, j, 24.0) * 9.0);
		if (n >= 0.0 && n < len) {
			hand = max(hand, sign_at(int(h3(n, j, id + 40.0) * 40.0), vec2(v.x / (hh * 1.02) - n, v.y / hh), gx / hh, gy / hh) * mix(0.45, 0.95, h3(id, j, 25.0)));
		}
	}
	vec3 t = texture(alb, p * 3.0 + vec2(h3(id, 1.0, 1.0), h3(id, 2.0, 1.0))).rgb;
	float l = dot(t, vec3(0.3333));
	vec3 c = tint * mix(0.72, 1.12, l) * mix(0.86, 1.05, h3(id, 3.0, 1.0));
	vec2 e = min(p, size - p);
	c *= mix(0.74, 1.0, smoothstep(0.0, 0.010, min(e.x, e.y)));      // (its edges have been held)
	float hole = length(p - vec2(size.x * 0.5, 0.0065));
	c = mix(vec3(0.02), c, smoothstep(0.0022, 0.0030, hole));
	c = mix(c, vec3(0.050, 0.036, 0.028), clamp(ink, 0.0, 1.0) * 0.88);
	c = mix(c, mix(vec3(0.055, 0.040, 0.030), vec3(0.090, 0.045, 0.022), step(0.55, h3(id, r, 26.0))), clamp(hand, 0.0, 1.0));
	c = mix(c, vec3(0.30, 0.030, 0.018), clamp(red, 0.0, 1.0) * 0.92);
	ALBEDO = c;
	ROUGHNESS = 0.82;
	SPECULAR = 0.25;
}
