shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A WALL OF FEATHERS, each two fingers broad, tied by its quill to a net and laid over the next as shingles are. The ground is the black of a bird that is not black: its colour is no
// dye but lies on it as oil does on water, blue where one stands before it, green where one looks along it, violet in the hollows. They lie in stepped lozenges, and every one
// of these has been combed another way: so one of them lights up as one goes by, and its neighbour goes out. Along the lower and the upper edge runs a border of scarlet and
// yellow, and each of its steps is two feathers high.
// UV in metres, v = minus the height.
uniform vec2 one = vec2(0.040, 0.040);       // a feather's breadth, and how much of its length is seen
uniform vec2 from_to = vec2(1.03, 7.40);     // the lower and the upper edge of the whole
uniform float border = 0.64;
uniform float cell = 0.080;                  // one step of a pattern
uniform vec3 scarlet = vec3(0.255, 0.020, 0.013);
uniform vec3 yellow = vec3(0.56, 0.270, 0.030);
uniform float strength = 0.74;
uniform float lean = 0.46;                   // how far aside a lozenge is combed

float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

// which lozenge a point lies in, as a number of its own
float lot(vec2 at) {
	vec2 g = vec2(floor(at.x / cell), floor((at.y - 0.5 * (from_to.x + from_to.y)) / cell) + 14.0);
	vec2 d = abs(mod(g, 28.0) - 14.0);
	bool one_ = floor(d.x * 0.5) + floor(d.y * 0.5) < 7.0;
	return h1(one_ ? floor(g / 28.0) + 11.0 : floor((g + 14.0) / 28.0) + 57.0);
}

// which feather belongs here (metres along, height): x, y, z = how much of the one black, of the other, of the blue between them; w = 1 scarlet, 2 yellow
vec4 kind(vec2 at) {
	float b = min(at.y - from_to.x, from_to.y - at.y);
	float gx = floor(at.x / cell);
	if (b < border) {
		float gy = floor(b / cell);
		if (gy < 1.0 || gy > border / cell - 1.5) {
			return vec4(0.0, 0.0, 0.0, 2.0);
		}
		float up = 6.0 - abs(mod(gx, 14.0) - 7.0);
		if (gy <= up) {
			return gy <= up - 3.0 ? vec4(1.0, 0.0, 0.0, 0.0) : vec4(0.0, 0.0, 0.0, 2.0);
		}
		return vec4(0.0, 0.0, 0.0, 1.0);
	}
	float gy = floor((at.y - 0.5 * (from_to.x + from_to.y)) / cell);
	vec2 d = abs(mod(vec2(gx, gy + 14.0), 28.0) - 14.0);
	float q = floor(d.x * 0.5) + floor(d.y * 0.5);
	return q == 7.0 ? vec4(0.0, 0.0, 1.0, 0.0) : (q < 7.0 ? vec4(1.0, 0.0, 0.0, 0.0) : vec4(0.0, 1.0, 0.0, 0.0));
}

vec3 film(float t) {
	t = clamp(t, 0.0, 3.999);
	vec3 a = vec3(0.085, 0.030, 0.330), b = vec3(0.008, 0.125, 0.460), c = vec3(0.004, 0.300, 0.330), d = vec3(0.040, 0.330, 0.105), e = vec3(0.230, 0.110, 0.090);
	float f = smoothstep(0.0, 1.0, fract(t));
	return t < 1.0 ? mix(a, b, f) : t < 2.0 ? mix(b, c, f) : t < 3.0 ? mix(c, d, f) : mix(d, e, f);
}

void fragment() {
	const float LEN = 2.5;                       // how many rows one of them is long
	vec2 p = UV / one;
	vec2 w = fwidth(p);
	float px = max(w.x, w.y);
	float near = 1.0 - smoothstep(0.30, 1.1, px);
	float row0 = floor(p.y);
	vec2 id = vec2(floor(p.x), row0);
	vec2 q = vec2(0.0, 0.5);
	float cover = 1.0;
	bool got = false;
	for (int i = 2; i >= 0; i--) {               // the uppermost first: it lies over the others
		float r = row0 - float(i);
		float off = 0.5 * mod(r, 2.0);
		float c = floor(p.x - off + 0.5);
		float dx = p.x - off - c;
		float t = (p.y - r) / LEN;               // 0 at its root, 1 at its tip
		float along = t * LEN * one.y + abs(dx) * one.x * 0.9;
		float hw = 0.60 * sqrt(max(0.0, 1.0 - pow(max(t - 0.28, 0.0) / 0.72, 2.2)));
		hw += (h1(vec2(floor(along / 0.0031) + sign(dx) * 91.0, c + r * 7.0)) - 0.5) * 0.11 * near * smoothstep(0.3, 0.8, t);
		float e = abs(dx) - hw;
		if (!got && e < 0.0 && t < 1.0) {
			got = true;
			id = vec2(c + off, r);
			q = vec2(dx, t);
		} else if (!got) {
			cover = min(cover, max(e, (t - 1.0) * 0.6));
		}
	}
	float a = h1(id + 3.0), b = h1(id + 71.0);
	// what lies here: by the feather near by, by the point (and its neighbours) from afar
	vec2 m = near > 0.02 ? vec2(id.x, -(id.y + LEN * 0.72)) * one : vec2(UV.x, -UV.y);
	vec4 k = kind(m);
	float yel = k.w > 1.5 ? 1.0 : 0.0, red = k.w > 0.5 && k.w < 1.5 ? 1.0 : 0.0;
	if (near < 0.5) {
		vec2 u = dFdx(UV) * 0.25, v = dFdy(UV) * 0.25;
		for (int j = 0; j < 4; j++) {
			vec2 o = (j < 2 ? u : -u) + (j % 2 == 0 ? v : -v);
			vec4 kk = kind(vec2(UV.x + o.x, -(UV.y + o.y)));
			k.xyz += kk.xyz;
			yel += kk.w > 1.5 ? 1.0 : 0.0;
			red += kk.w > 0.5 && kk.w < 1.5 ? 1.0 : 0.0;
		}
		k.xyz /= 5.0;
		yel /= 5.0;
		red /= 5.0;
	}
	// how they lie: a hand has gone over it now and then
	float lie = vn(UV * vec2(0.62, 0.45)) + 0.55 * vn(UV * vec2(1.7, 1.2) + 9.0) - 0.78;
	float tip = max(q.y - 0.45, 0.0);
	vec2 n = vec2(q.x * 0.75 * near + lie * 0.34 + (a - 0.5) * 0.20 * near, -(0.08 + (b - 0.5) * 0.16 * near + tip * 0.55 * near) + lie * 0.12);
	float barb = (q.y * LEN * one.y + abs(q.x) * one.x * 0.9) / 0.0024;
	float fine = 1.0 - smoothstep(0.18, 0.55, fwidth(barb));
	n += vec2(sign(q.x) * 0.66, 0.75) * sin(barb * 6.2831853) * 0.13 * fine;
	vec3 N = normalize(NORMAL + TANGENT * n.x - BINORMAL * n.y);
	float along = 1.0 - clamp(dot(N, VIEW), 0.0, 1.0);
	float f = along * 2.5 + lie * 1.15 + (a - 0.5) * 0.45 * near;
	float way = lot(m) * 6.2831853;              // it shows its colour to whoever it looks at, and its black to everybody else
	vec3 L = normalize(NORMAL + (TANGENT * cos(way) - BINORMAL * sin(way) * 0.7) * lean + (N - NORMAL) * 0.8);
	float flash = smoothstep(0.60, 0.985, dot(L, VIEW));
	flash *= flash;
	float seam = smoothstep(0.55, 1.0, dot(N, VIEW));
	vec3 col = (film(f + 0.12) * k.x + film(f + 1.30) * k.y) * strength * mix(0.05, 1.0, flash) + film(f * 0.6 + 1.05) * k.z * mix(0.08, 0.50, seam);
	float tone = mix(1.0, 0.72 + 0.56 * b, near);
	col += (scarlet * red + yellow * yel) * tone * (0.80 + 0.35 * vn(UV * 2.3));
	float quill = (1.0 - smoothstep(0.018, 0.050 + px * 0.4, abs(q.x))) * near * (1.0 - smoothstep(0.55, 0.9, q.y));
	col = mix(col, col * 0.45 + vec3(0.022, 0.017, 0.013), quill * 0.7);
	col *= mix(1.0, 0.30, (1.0 - smoothstep(0.0, 0.13, cover)) * near);        // in the shade of the one above
	ALBEDO = col;
	float dyed = clamp(red + yel, 0.0, 1.0);
	METALLIC = 1.0 - dyed;
	ROUGHNESS = mix(0.40, 0.66, dyed) + 0.10 * (b - 0.5) * near;
	SPECULAR = mix(0.5, 0.30, dyed);
	NORMAL = N;
}
