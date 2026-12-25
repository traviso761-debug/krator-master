shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE QUILT OVER FORTY BEDS (cd_under_rooms.gd). UV in metres: x along the two rows of beds, y across them. A bed's width is a square, and a square has one maker: her
// patches, how large she cuts them, how close she sews and which way. All of it is what others have worn out, dyed again and again in the yard's one colour; the
// thread is white. In one square it is red.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 0.34;
uniform vec2 square = vec2(1.02, 2.0);
uniform vec2 red_one = vec2(13.0, 1.0);
varying vec2 at;

float h1(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec3 dye(float t, float f) {
	vec3 c;
	if (t < 0.34) { c = mix(vec3(0.0075, 0.0105, 0.0235), vec3(0.018, 0.028, 0.062), t / 0.34); }
	else if (t < 0.64) { c = mix(vec3(0.020, 0.032, 0.070), vec3(0.055, 0.085, 0.150), (t - 0.34) / 0.30); }
	else if (t < 0.82) { c = mix(vec3(0.075, 0.108, 0.170), vec3(0.150, 0.190, 0.245), (t - 0.64) / 0.18); }
	else if (t < 0.93) { c = mix(vec3(0.215, 0.215, 0.200), vec3(0.345, 0.320, 0.265), (t - 0.82) / 0.11); }
	else { c = mix(vec3(0.060, 0.042, 0.028), vec3(0.110, 0.078, 0.050), (t - 0.93) / 0.07); }
	return c * (0.86 + 0.28 * f);
}
void vertex() { at = UV; }

void fragment() {
	vec2 s = floor(at / square);
	vec2 q = at - s * square;
	float who = h1(s + 5.0);
	float big = mix(0.16, 0.34, h1(s + 11.0));
	// her patches: rows of her own height, cut where she liked
	float ny = floor(square.y / big);
	float ry = q.y / square.y * ny;
	float jr = floor(ry);
	float y0 = (jr + (jr > 0.0 ? 0.34 * (h1(vec2(jr, who * 91.0)) - 0.5) : 0.0));
	float y1 = (jr + 1.0 + (jr + 1.0 < ny ? 0.34 * (h1(vec2(jr + 1.0, who * 91.0)) - 0.5) : 0.0));
	if (ry < y0) { jr -= 1.0; } else if (ry > y1) { jr += 1.0; }
	y0 = (jr + (jr > 0.0 ? 0.34 * (h1(vec2(jr, who * 91.0)) - 0.5) : 0.0)) / ny * square.y;
	y1 = (jr + 1.0 + (jr + 1.0 < ny ? 0.34 * (h1(vec2(jr + 1.0, who * 91.0)) - 0.5) : 0.0)) / ny * square.y;
	float nx = floor(square.x / (big * mix(0.8, 1.7, h1(vec2(jr, who * 37.0)))) + 0.5);
	nx = max(nx, 2.0);
	float rx = q.x / square.x * nx;
	float jc = floor(rx);
	float sx = who * 53.0 + jr * 7.0;
	float x0 = jc + (jc > 0.0 ? 0.5 * (h1(vec2(jc, sx)) - 0.5) : 0.0);
	float x1 = jc + 1.0 + (jc + 1.0 < nx ? 0.5 * (h1(vec2(jc + 1.0, sx)) - 0.5) : 0.0);
	if (rx < x0) { jc -= 1.0; } else if (rx > x1) { jc += 1.0; }
	x0 = (jc + (jc > 0.0 ? 0.5 * (h1(vec2(jc, sx)) - 0.5) : 0.0)) / nx * square.x;
	x1 = (jc + 1.0 + (jc + 1.0 < nx ? 0.5 * (h1(vec2(jc + 1.0, sx)) - 0.5) : 0.0)) / nx * square.x;
	vec4 box = vec4(x0, y0, x1, y1);
	float id = h1(vec2(jc + jr * 17.0, who * 71.0));
	// and three that were sewn on later, over a hole
	for (int j = 0; j < 3; j++) {
		vec2 h = vec2(h1(s * 3.0 + float(j) * 7.7), h1(s * 5.0 + float(j) * 3.3 + 9.0));
		vec2 sz = vec2(0.07, 0.06) + vec2(0.10, 0.11) * h.yx;
		vec2 c = sz + (square - 2.0 * sz) * h;
		vec2 d = abs(q - c) - sz;
		if (max(d.x, d.y) < 0.0) { box = vec4(c - sz, c + sz); id = h1(h * 97.0 + float(j)); }
	}
	vec2 in_ = q - box.xy;
	vec2 sz = box.zw - box.xy;
	float edge = min(min(in_.x, sz.x - in_.x), min(in_.y, sz.y - in_.y));
	bool turn = fract(id * 13.0) > 0.5;
	vec2 w = turn ? at.yx : at;
	vec3 c = dye(fract(id * 7.31), fract(id * 3.7));
	float strip = fract(id * 23.0);
	float px = max(length(fwidth(at)), 1e-5);
	if (strip > 0.80) {      // (a striped one)
		float per = mix(0.010, 0.026, fract(id * 41.0));
		float a = 0.5 + 0.5 * sin(6.2832 * w.y / per);
		a = mix(smoothstep(0.35, 0.65, a), 0.5, smoothstep(0.25, 0.7, px / per));
		c = mix(c, c * 2.4 + vec3(0.02, 0.025, 0.035), a * 0.6);
	}
	vec2 tuv = w / tile;
	float l = dot(texture(alb, tuv).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	vec3 fine = texture(nrm, tuv).rgb;
	c *= mix(1.0, clamp(l, 0.4, 1.6), 0.7);
	// her stitches: lines of short white ones, one line a finger's breadth from the next, or two
	float gap = mix(0.011, 0.024, h1(s + 23.0));
	float dash = mix(0.008, 0.013, h1(s + 29.0));
	vec2 t = h1(s + 31.0) > 0.45 ? q : q.yx;
	float ln = t.y / gap;
	float row = floor(ln);
	float away = abs(fract(ln) - 0.5) * gap;
	float on = smoothstep(0.62, 0.50, abs(fract(t.x / dash * 0.5 + 0.5 * mod(row, 2.0)) - 0.5) * 2.0);
	float thick = 0.0011;
	float seen = clamp(smoothstep(thick + px * 0.7, thick - px * 0.7, away), 0.0, 1.0) * on;
	float mean_ = 2.0 * thick / gap * 0.56;
	float far = smoothstep(0.25, 0.75, px / gap);
	seen = mix(seen, mean_, far);
	vec3 thread = all(lessThan(abs(s - red_one), vec2(0.5))) ? vec3(0.300, 0.028, 0.020) : vec3(0.46, 0.44, 0.38);
	c = mix(c, thread, seen * 0.92);
	c *= 1.0 - 0.45 * smoothstep(0.0032 + px, 0.0, edge);
	// worn pale along whatever stands up
	c *= 0.94 + 0.16 * fract(who * 19.0);
	float pucker = cos(6.2832 * ln) * (1.0 - far);
	vec2 n = (turn ? fine.yx : fine.xy) * 2.0 - 1.0;
	n *= 0.6;
	n += (h1(s + 31.0) > 0.45 ? vec2(0.0, 1.0) : vec2(1.0, 0.0)) * pucker * 0.20;
	NORMAL_MAP = vec3(clamp(0.5 + 0.5 * n, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	ALBEDO = c;
	ROUGHNESS = 0.93;
	SPECULAR = 0.16;
}
