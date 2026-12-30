shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// PAPER MONEY, PASTED UP (2026-12-28, cd_mint_rooms.gd `office`). Note over note, in the order in which it was issued: the first issue at one's feet, the last over one's
// head, and each new issue on a larger sheet. Nothing here repeats and nothing lies in a row: every issue goes up in three coats, each coat hung a little out of true, and in
// a coat each note has a place to itself, somewhere in which it lies; so a point of the wall need only be asked for at twelve places, and the uppermost note there has it.
// Under all of them the first issue, edge to edge, in case a gap was left. A few have let go at a corner, and there one sees their backs.
// UV in metres: u along the wall, -v the way up from the floor (and on over the cove and the ceiling).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // pi_notes: eight notes across, four issues down, each 0.15 by 0.30
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform vec4 from = vec4(-50.0, 1.75, 4.30, 6.90);         // where each issue begins
uniform vec4 big = vec4(0.66, 0.84, 1.04, 1.40);           // how large its sheets are
uniform float stray = 1.25;                                // how far they go beyond that, to both sides
uniform vec3 tone0 = vec3(0.95, 1.00, 1.08);              // (each issue is on a paper of its own colour already: this only sets one against the other)
uniform vec3 tone1 = vec3(1.00, 0.88, 0.88);
uniform vec3 tone2 = vec3(1.00, 0.95, 1.06);
uniform vec3 tone3 = vec3(1.04, 0.98, 1.02);
uniform float age = 0.30;

float h4(float a, float b, float c, float d) {
	uvec4 q = uvec4(ivec4(int(a), int(b), int(c), int(d))) * uvec4(1597334673u, 3812015801u, 2798796415u, 1979697957u);
	uint n = (q.x ^ q.y ^ q.z ^ q.w) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	i = mod(i, 4096.0);
	return mix(mix(h4(i.x, i.y, 0.0, 77.0), h4(i.x + 1.0, i.y, 0.0, 77.0), f.x), mix(h4(i.x, i.y + 1.0, 0.0, 77.0), h4(i.x + 1.0, i.y + 1.0, 0.0, 77.0), f.x), f.y);
}

void fragment() {
	vec2 p = vec2(UV.x, -UV.y);
	vec2 gx = dFdx(p);
	vec2 gy = dFdy(p);
	float px = max(length(gx), length(gy));
	const vec3 ROOM[3] = vec3[3](vec3(1.32, 1.08, 0.30), vec3(1.78, 1.15, 0.84), vec3(2.26, 1.14, 1.84));      // how much room a note has in each coat, and how far it may be turned in it: the last coat was put up by people who were tired of it
	const float TILT[12] = float[12](-0.21, 0.09, 1.49, 0.17, -0.11, -1.66, -0.06, 0.24, 1.72, 0.12, -0.19, -0.03);
	float shade = 1.0;
	float back = 0.0;
	float who = 0.5;
	int sort = 0;
	bool found = false;
	vec2 at = vec2(0.0);                                     // where on the note, 0..1, y down from its head
	vec2 ax = gx;
	vec2 ay = gy;
	vec2 lie = vec2(0.0);
	float rim = 1.0;                                         // to its nearest edge, metres
	for (int d = 3; d >= 0 && !found; d--) {
		vec2 w = vec2(0.150, 0.300) * big[d];
		float next = d < 3 ? from[d + 1] : 1e3;
		if (p.y > next + stray + 0.5 || p.y < from[d] - stray - 0.5) {
			continue;
		}
		for (int l = 2; l >= 0 && !found; l--) {
			float a = TILT[d * 3 + l];
			mat2 m = mat2(vec2(cos(a), -sin(a)), vec2(sin(a), cos(a)));
			vec2 cell = w * ROOM[l].xy;
			vec2 q = m * p + vec2(float(l) * 0.71 + 40.0, float(d) * 0.37 + 40.0);
			vec2 i = floor(q / cell);
			float id = float(d * 3 + l) + 1.0;
			vec2 mid = (i + 0.5) * cell + (vec2(h4(i.x, i.y, id, 1.0), h4(i.x, i.y, id, 2.0)) - 0.5) * w * vec2(0.03, 0.03);
			vec2 home = transpose(m) * (mid - vec2(float(l) * 0.71 + 40.0, float(d) * 0.37 + 40.0));
			float lev = home.y + (h4(i.x, i.y, id, 3.0) - 0.5) * 2.0 * stray * (0.35 + 0.65 * h4(i.x, i.y, id, 9.0));
			if (lev < from[d] || lev >= next) {
				continue;
			}
			float t = (h4(i.x, i.y, id, 4.0) - 0.5) * ROOM[l].z;
			mat2 r = mat2(vec2(cos(t), -sin(t)), vec2(sin(t), cos(t)));
			vec2 o = r * (q - mid);
			vec2 e = abs(o) - w * 0.5;
			float sd = length(max(e, vec2(0.0))) + min(max(e.x, e.y), 0.0);
			float ear = 0.0;                                   // a corner that has let go: folded over by so much
			if (h4(i.x, i.y, id, 5.0) < 0.20) {
				vec2 s = vec2(h4(i.x, i.y, id, 6.0) < 0.5 ? -1.0 : 1.0, h4(i.x, i.y, id, 7.0) < 0.7 ? -1.0 : 1.0);
				ear = mix(0.030, 0.085, h4(i.x, i.y, id, 8.0)) * big[d];
				float c = (w.x * 0.5 - o.x * s.x) + (w.y * 0.5 - o.y * s.y);
				if (sd < 0.0 && c < ear) {
					sd = (ear - c) * 0.707;
				} else if (sd < 0.0 && c < ear * 2.0 && (w.x * 0.5 - o.x * s.x) < ear && (w.y * 0.5 - o.y * s.y) < ear) {
					back = 1.0;
				}
			}
			if (sd < 0.0) {
				found = true;
				sort = d;
				who = h4(i.x, i.y, id, 10.0);
				rim = -sd;
				at = vec2(0.5 + o.x / w.x, 0.5 - o.y / w.y);
				mat2 g = r * m;
				ax = (g * gx) / w * vec2(1.0, -1.0);
				ay = (g * gy) / w * vec2(1.0, -1.0);
				lie = vec2(h4(i.x, i.y, id, 11.0), h4(i.x, i.y, id, 12.0)) - 0.5;
			} else {
				back = 0.0;
				shade = min(shade, mix(0.56, 1.0, smoothstep(-px * 0.5, 0.011 + px, sd)));      // (the shadow of whatever lies over it)
			}
		}
	}
	vec3 c;
	if (found) {
		float n = floor(who * 7.999);
		vec2 u = (vec2(n, float(sort)) + clamp(at, vec2(0.022), vec2(0.978))) / vec2(8.0, 4.0);
		c = textureGrad(alb, u, ax / vec2(8.0, 4.0), ay / vec2(8.0, 4.0)).rgb;
	} else {
		vec2 u = vec2(p.x, -p.y) / 0.80;
		u.y = mod(u.y, 0.375) * 0.6667;                       // (of the picture only the first issue)
		c = textureGrad(alb, u, gx / 0.80, gy / 0.80).rgb;
	}
	vec3 tone = sort == 0 ? tone0 : (sort == 1 ? tone1 : (sort == 2 ? tone2 : tone3));
	c *= tone * mix(0.84, 1.10, fract(who * 53.0));
	c = mix(c, vec3(0.50, 0.41, 0.28) * (0.8 + 0.3 * fract(who * 17.0)), back);
	c *= mix(0.80, 1.0, smoothstep(0.0, 0.0035 + px, rim));  // an edge is brown before anything else is
	float cloud = vn(p * 0.9) * 0.6 + vn(p * 2.7 + 9.0) * 0.4;
	c *= 1.0 - age * smoothstep(0.35, 0.95, cloud) * vec3(0.62, 0.78, 1.0);
	float ring = vn(p * 0.55 + 31.0) * 0.75 + vn(p * 2.1 + 5.0) * 0.25;      // where the damp came to and went no further
	c *= 1.0 - 0.30 * smoothstep(0.014 + px, 0.0, abs(ring - 0.66)) * vec3(0.55, 0.75, 1.0) * smoothstep(0.02, 0.0, px);
	ALBEDO = clamp(c * shade, 0.0, 1.0);
	float g = texture(grain, p / 0.9).r;
	ROUGHNESS = 0.80 + 0.12 * g;
	SPECULAR = 0.16;
	vec2 s = p * 9.0;                                          // paste cockles paper
	float near = smoothstep(0.012, 0.002, px);
	vec2 dn = vec2(vn(s + vec2(0.07, 0.0)) - vn(s - vec2(0.07, 0.0)), vn(s + vec2(0.0, 0.07)) - vn(s - vec2(0.0, 0.07))) * 1.1 * near + lie * 0.10;
	NORMAL = normalize(NORMAL + TANGENT * dn.x + BINORMAL * dn.y);
}
