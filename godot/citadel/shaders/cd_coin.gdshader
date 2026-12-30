shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ONE COIN, as large as one likes: a rim, a ring of beads, a line of the Song round it, and what was struck in the middle.
// face: UV -1..1, the rim at 1. what 0 the wheel with one spoke gone, 1 the dome over its waves, 2 the open eye; 3 is the edge of a coin (UV in metres round it), milled.
uniform int what = 0;
uniform vec3 tint : source_color = vec3(1.0, 0.76, 0.34);
uniform float rough = 0.30;
uniform float metal = 0.94;
uniform float worn = 0.35;                                // how many hands it has been through
uniform sampler2D song : filter_linear_mipmap, repeat_disable;
uniform vec4 line = vec4(0.0, 0.0, 1.0, 0.03);            // the line's place in the atlas
uniform float turns = 1.0;
uniform float mill = 26.0;                                // ribs to a metre, on the edge

float seg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }

float emblem(vec2 p) {
	float r = length(p);
	if (what == 0) {      // eight spokes, and one that is not there
		float a = atan(p.x, p.y);
		float k = 6.2831853 / 8.0;
		float id = floor(a / k + 0.5);
		float b = a - id * k;
		float d = abs(sin(b) * r) - 0.030;
		float sp = (r > 0.10 && r < 0.50 && cos(b) > 0.0 && id != 1.0) ? smoothstep(0.014, -0.014, d) : 0.0;
		float rim = smoothstep(0.020, 0.0, abs(r - 0.52) - 0.042);
		rim *= 1.0 - smoothstep(0.16, 0.10, abs(a - k)) * step(0.4, r);
		float hub = smoothstep(0.13, 0.10, r) * (0.7 + 0.5 * smoothstep(0.06, 0.03, r));
		return max(max(sp, rim), hub);
	}
	if (what == 1) {      // a dome on its drum, a sun over it, three waves under it
		vec2 q = p - vec2(0.0, 0.02);
		float o = length(q * vec2(1.0, 0.92)) - 0.30;
		float h = smoothstep(0.012, -0.05, o) * step(0.0, q.y) * (0.75 + 0.25 * cos(asin(clamp(q.x / 0.31, -1.0, 1.0)) * 12.0));
		h = max(h, smoothstep(0.012, -0.012, max(abs(q.x) - 0.34, abs(q.y + 0.05) - 0.05)));
		h = max(h, smoothstep(0.012, -0.012, seg(p, vec2(0.0, 0.34), vec2(0.0, 0.46)) - 0.016));
		h = max(h, smoothstep(0.012, -0.03, length(p - vec2(0.0, 0.52)) - 0.050));
		for (int j = 0; j < 3; j++) {
			float y = -0.20 - 0.115 * float(j);
			float w = 0.44 - 0.09 * float(j);
			h = max(h, smoothstep(0.012, -0.012, abs(p.y - y - 0.030 * sin(p.x * 26.0 + float(j) * 2.0)) - 0.018) * smoothstep(w, w - 0.05, abs(p.x)));
		}
		return h;
	}
	// the eye that is open, rays round it
	vec2 e = vec2(abs(p.x), abs(p.y));
	float lid = length(vec2(e.x, e.y + 0.30)) - 0.54;
	float h = smoothstep(0.018, 0.0, abs(lid) - 0.020) * step(e.x, 0.46);
	h = max(h, smoothstep(0.018, 0.0, abs(r - 0.155) - 0.022));
	h = max(h, smoothstep(0.09, 0.05, r));
	float a = atan(p.y, p.x);
	float ray = smoothstep(0.25, 0.75, cos(a * 24.0) * 0.5 + 0.5) * smoothstep(0.0, 0.04, lid) * smoothstep(0.56, 0.50, r);
	return max(h, ray * 0.7);
}

float relief(vec2 p) {
	float r = length(p);
	float h = smoothstep(0.90, 0.93, r) * (1.0 - 0.35 * smoothstep(0.975, 1.0, r));
	float a = atan(p.x, p.y);
	float n = 72.0;
	float b = (fract(a / 6.2831853 * n) - 0.5) * 6.2831853 / n * r;
	float bead = length(vec2(b, r - 0.865));
	h = max(h, 0.75 * sqrt(max(0.0, 1.0 - bead * bead / 0.00090)));
	h = max(h, 0.8 * smoothstep(0.010, 0.0, abs(r - 0.600) - 0.008));
	// the line, along the ring between
	float v = (0.815 - r) / (0.815 - 0.640);
	if (v > 0.0 && v < 1.0) {
		float u = fract(a / 6.2831853 + 0.5) * turns;
		h = max(h, 0.8 * textureLod(song, line.xy + vec2(fract(u), v) * line.zw, 1.0).r);
	}
	if (r < 0.59) h = max(h, emblem(p));
	return h;
}

void fragment() {
	vec3 n = vec3(0.0, 0.0, 1.0);
	float high = 1.0;
	if (what < 3) {
		vec2 e = vec2(max(0.004, length(fwidth(UV)) * 0.6), 0.0);
		float h0 = relief(UV);
		n = normalize(vec3(-(relief(UV + e.xy) - h0) / e.x * 0.040, -(relief(UV + e.yx) - h0) / e.x * 0.040, 1.0));
		high = h0;
	} else {
		float f = fwidth(UV.x * mill);
		n = normalize(vec3(sin(UV.x * mill * 6.2831853) * 0.55 * (1.0 - smoothstep(0.25, 0.7, f)), 0.0, 1.0));
		high = 0.5 + 0.5 * cos(UV.x * mill * 6.2831853) * (1.0 - smoothstep(0.25, 0.7, f));
	}
	NORMAL = normalize(TANGENT * n.x + BINORMAL * n.y + NORMAL * n.z);
	float bright = mix(1.0 - 0.55 * worn, 1.0, smoothstep(0.0, 0.7, high));
	ALBEDO = tint * bright;
	METALLIC = metal;
	ROUGHNESS = rough + 0.22 * worn * (1.0 - high);
	AO = mix(0.6, 1.0, high);
	SPECULAR = 0.5;
}
