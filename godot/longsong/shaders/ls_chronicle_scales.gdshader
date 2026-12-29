shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE ASSEMBLY'S ROOF, SCALE OVER SCALE, as the Council's window has it before it, three strides off. Not a picture of tiles: every scale is worked out from where it hangs.
// Rows as far apart as a hand is long, and in each row as many as go round at that height, each over the joint of two below it; some have been renewed and are paler, some hang
// near a flue. Snow stays to the lee of the ribs and in the rows' own shade, as long as the sun does not come round to this side.
uniform vec3 mid = vec3(0.0, 0.0, 92.0);      // the roof's axis, in the world
uniform float eave = 26.1;                    // how far from it the lowest row hangs
uniform float slope = 1.3588;                 // metres of roof for each metre nearer to the axis
uniform float row = 0.20;                     // how much of a scale one sees
uniform float wide = 0.235;
uniform float round_ = 0.085;                 // how far its foot is rounded
uniform float lip = 0.017;
uniform float ribs = 24.0;
uniform float snow = 0.55;
uniform vec3 clay = vec3(0.285, 0.118, 0.072);
uniform vec3 pale = vec3(0.420, 0.215, 0.135);
uniform vec3 soot = vec3(0.075, 0.048, 0.040);
varying vec3 wp;

float h2(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

// the foot of the scale of row j that hangs over a: how high up the roof it is there; id: which scale; x: how far from its middle, in halves of its width
float foot_of(float j, float a, out float id, out float x) {
	float n = floor(TAU * (eave - j * row / slope) / wide + 0.5);
	float u = a / TAU * n + 0.5 * mod(j, 2.0);
	id = floor(u);
	x = (fract(u) - 0.5) * 2.0;
	return j * row + round_ * (1.0 - sqrt(max(1.0 - 0.97 * x * x, 0.0)));
}

// how high the roof stands at (a, s), whose scale that is (row, number), and how far it is up to the foot of what lies on it
float lies(float a, float s, out vec2 who, out float under) {
	float j = floor(s / row);
	float id;
	float x;
	float e = foot_of(j, a, id, x);
	if (s < e) {
		j -= 1.0;
		under = e - s;
		e = foot_of(j, a, id, x);
	} else {
		float i2;
		float x2;
		under = foot_of(j + 1.0, a, i2, x2) - s;
	}
	who = vec2(j, id);
	float t = (s - e) / (row + round_);
	return lip * (1.0 - t) + 0.006 * (1.0 - x * x) + 0.004 * (h2(who + 3.0) - 0.5);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 q = wp.xz - mid.xz;
	float r = length(q);
	float a = atan(q.x, q.y);                 // (from the south, where one stands, so that its seam lies in the north)
	float s = (eave - r) * slope;
	float px = max(fwidth(s), fwidth(a) * r);
	float fine = 1.0 - smoothstep(0.30 * row, 0.75 * row, px);
	vec2 who;
	float under;
	float e = max(0.005, px * 0.6);
	float h = lies(a, s, who, under);
	vec2 w1;
	float u1;
	float ha = lies(a + e / r, s, w1, u1);
	float hs = lies(a, s + e, w1, u1);
	vec2 g = clamp(vec2(ha - h, hs - h) / e, vec2(-1.6), vec2(1.6)) * fine;
	float c = h2(who);
	vec3 col = clay * mix(0.62, 1.32, c * c * 0.6 + 0.4 * h2(who + 7.0));
	col = mix(col, pale * mix(0.8, 1.15, h2(who + 2.0)), step(0.945, h2(who + 11.0)) * 0.9);
	col = mix(col, soot * 1.7, step(0.955, h2(who + 19.0)) * 0.75);
	col = mix(clay * 0.95, col, mix(0.35, 1.0, fine));
	// what weather does to it: darker in long tongues that run down; greyer where it never dries
	float run = vn(vec2(a * r * 0.9, s * 0.10)) * 0.6 + vn(vec2(a * r * 2.7, s * 0.28 + 9.0)) * 0.4;
	col *= mix(0.58, 1.12, smoothstep(0.25, 0.75, run));
	float old = smoothstep(0.52, 0.78, vn(wp.xz * 0.55 + wp.y * 0.3) * 0.65 + vn(wp.xz * 2.3 - wp.y) * 0.35);
	col = mix(col, vec3(0.150, 0.130, 0.100), old * 0.45);
	float shade = mix(1.0, mix(0.30, 1.0, smoothstep(0.0, 0.050, under)), fine);
	// snow: behind each rib, thinning out; and in the rows' own shade
	float along = fract(a / TAU * ribs) * TAU / ribs * r;
	float edge = vn(vec2(s * 1.3, floor(a / TAU * ribs))) * 0.55 + vn(vec2(s * 4.1, along * 3.0)) * 0.25;
	float drift = 1.0 - smoothstep(0.20, 0.42, along - edge * snow * 1.7);
	drift *= smoothstep(0.18, 0.55, vn(vec2(s * 0.33 + 4.0 * floor(a / TAU * ribs), 3.0)) + snow * 0.35);
	float seam = (1.0 - smoothstep(0.012, 0.055, under)) * smoothstep(0.42, 0.66, vn(vec2(a * r * 0.7, s * 0.5 + 20.0))) * fine;
	float white = clamp(max(drift, seam * 0.9), 0.0, 1.0);
	white = smoothstep(0.35, 0.65, white + 0.35 * (vn(vec2(a * r, s) * 9.0) - 0.5) - 9.0 * max(h - 0.013, 0.0) * fine);
	float wet = smoothstep(0.30, 0.0, abs(along - edge * snow * 1.7 - 0.55)) * (1.0 - white);
	col = mix(col * shade * mix(1.0, 0.62, wet), vec3(0.80, 0.84, 0.90) * mix(0.86, 1.0, vn(vec2(a * r, s) * 3.0)), white);
	g *= 1.0 - 0.85 * white;
	vec3 ta = normalize(vec3(q.y, 0.0, -q.x));
	vec3 ts = normalize(vec3(-q.x / r, sqrt(max(slope * slope - 1.0, 0.0)), -q.y / r));
	NORMAL = normalize(NORMAL - mat3(VIEW_MATRIX) * (ta * g.x + ts * g.y) * 0.9);
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.78, 0.42, wet), 0.62, white);
	SPECULAR = 0.35;
	AO = mix(shade, 1.0, white);
	AO_LIGHT_AFFECT = 0.4;
}
