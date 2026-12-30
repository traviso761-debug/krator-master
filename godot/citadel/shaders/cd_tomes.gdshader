shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BOOKS, as they are kept here: lying one on the other with the title written along the edge of the leaves, and between them the long ones out of the monasteries, each in its silk
// against the damp and between two boards, with a tongue of another silk hanging out to say which it is. One box to a book (cd_craft.gd _tome): what is board and what is leaf is
// drawn here. UV.x: 128 * its breadth in steps of 2 cm + which one it is, and then how far along its face; UV.y: 16 * (4 * kind + face) + its thickness, and how far down its face.
// kinds: 0 lying, the leaves outward; 1 lying, the back outward; 2 in silk between boards; 3 standing, the back outward. faces: 0 the front, 1 what lies uppermost, 2 a side.
uniform vec3 wash[8];                        // hides
uniform vec3 pay[8];                         // silks
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D song : filter_linear_mipmap, repeat_disable;
uniform float mean_l = 0.2;
uniform vec3 leafy = vec3(0.335, 0.235, 0.122);
uniform vec3 wood = vec3(0.075, 0.026, 0.014);
uniform vec3 gilt = vec3(0.62, 0.36, 0.10);
uniform float dust = 0.22;
varying vec2 q;
varying flat vec2 id;

float h1(vec2 v) { v = mod(v, 4096.0); vec3 a = fract(vec3(v.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float line(float d, float w, float px) { float pw = max(px, 1e-5); return (1.0 - smoothstep(w, w + pw * 1.25, d)) * clamp(w * 2.0 / max(pw, w * 2.0), 0.0, 1.0); }

void vertex() {
	id = floor(UV);
	q = UV - floor(UV);
}

void fragment() {
	float sz = floor(id.x / 128.0 + 0.0001);
	float nr = id.x - sz * 128.0;
	float fk = floor(id.y / 16.0 + 0.0001);
	float hh = id.y - fk * 16.0;
	int kind = int(floor(fk / 4.0 + 0.0001));
	int face = int(fk + 0.5) - kind * 4;
	float W = sz * 0.02;
	float H = hh * (kind == 3 ? 0.025 : 0.01);
	if (face == 1) { H = 0.30; }
	if (face == 2) { W = 0.28; }
	vec2 p = vec2((q.x - 0.5) * W, (1.0 - q.y) * H);        // metres: from the middle, and up from the foot
	vec2 px = max(fwidth(p), vec2(1e-6));
	float far_damp = 1.0 - smoothstep(0.004, 0.018, max(px.x, px.y));
	float r1 = h1(vec2(nr, 3.0) + sz), r2 = h1(vec2(nr, 17.0) + hh), r3 = h1(vec2(nr, 41.0) + sz * 3.0), r4 = h1(vec2(nr, 59.0));
	float edge = min(0.5 * W - abs(p.x), min(p.y, H - p.y));
	vec2 guv = p / 0.24 + vec2(r1, r2) * 7.0;
	float grain = dot(texture(alb, guv).rgb, vec3(0.2126, 0.7152, 0.0722)) / max(mean_l, 0.02);
	vec3 gn = texture(nrm, guv).xyz * 2.0 - 1.0;
	vec3 hide = wash[int(r1 * 7.999)] * (0.72 + 0.62 * r2) * mix(1.0, grain, 0.75);
	vec3 col = hide;
	vec2 n = gn.xy * 0.35;
	float rough = 0.52 + 0.16 * r3;
	float metal = 0.0;

	if (kind == 2) {                             // ---- in silk
		vec3 silk = pay[int(r1 * 7.999)] * (0.78 + 0.45 * r2);
		vec3 other = pay[int(fract(r1 * 8.0 + 0.36 + 0.5 * r3) * 7.999)];
		vec3 board = wood * (0.6 + 1.1 * r4) * mix(1.0, grain, 0.5);
		if (face == 1) {                         // the upper board, a gilt line round it, two straps over it
			col = board;
			float g = line(abs(edge - 0.011), 0.0011, px.x);
			col = mix(col, gilt, g * 0.8);
			metal = g * 0.6;
			float s = line(abs(abs(p.y - 0.15) - 0.07), 0.008, px.y);
			col = mix(col, other * 0.8, s);
			rough = 0.42;
		} else {
			float lo = 0.011, up = H - 0.013;
			float hs = up - lo;
			vec2 s = vec2(p.x / (0.5 * W), (p.y - lo) / hs * 2.0 - 1.0);       // the cloth between the boards, -1..1
			if (p.y < lo || p.y > up) {
				col = board * (p.y > up ? 1.0 : 0.72);
				float g = line(abs(p.y - (up + 0.0065)), 0.0010, px.y);
				col = mix(col, gilt, g * 0.75);
				metal = g * 0.6;
				n = vec2(0.0);
				rough = 0.40;
			} else {
				if (face == 0) {                     // folded in at the end like a parcel: the sides first, then the flap from above
					float lies = (r2 - 0.5) * 0.30;                          // (no two are folded alike, and none with a ruler)
					float cut = 0.22 + lies + abs(s.x + 0.12 * (r3 - 0.5)) * (0.95 + lies) - s.y + 0.05 * sin(s.x * 5.0 + r1 * 9.0);      // (below 0: the flap)
					float side = abs(s.x) - (0.62 + 0.2 * s.y + 0.04 * sin(s.y * 6.0 + r4 * 8.0));
					vec2 f = cut < 0.0 ? vec2(s.x * 0.10, -0.20 + 0.10 * sin(s.x * 9.0 + r2 * 6.0)) : (side > 0.0 ? vec2(-sign(s.x) * 0.34, 0.05) : vec2(s.x * 0.12, 0.28));
					col = silk * (cut < 0.0 ? 1.0 : (side > 0.0 ? 0.80 : 0.90));
					col *= mix(0.62, 1.0, smoothstep(0.0, 0.10, cut < 0.0 ? -cut * 3.0 : cut));
					float roll = pow(abs(s.x), 6.0);      // (it is a soft thing, and goes round its corners)
					col *= 1.0 - 0.55 * roll;
					n = f + vec2(sign(s.x) * roll * 0.9, -0.5 * pow(abs(s.y), 5.0) * sign(s.y)) + 0.05 * vec2(sin(p.y * 900.0 + s.x * 3.0), sin(p.x * 700.0));
				} else {
					col = silk * (0.92 + 0.08 * sin(p.x * 160.0 + r1 * 9.0));
					float st = line(abs(abs(p.x) - 0.075), 0.007, px.x);
					col = mix(col, other * 0.8, st);
				}
				float fig = smoothstep(0.55, 0.80, sin(p.x * 392.0 + r3 * 6.0) * sin(p.y * 392.0 + r4 * 6.0)) * (1.0 - smoothstep(0.002, 0.005, max(px.x, px.y)));
				col = mix(col, mix(col * 1.7, gilt * 0.8, step(0.5, r4)), fig * 0.55 * step(0.35, r3));
				col *= mix(0.40, 1.0, smoothstep(0.0, 0.012, up - p.y));       // (under the board's edge)
				rough = 0.44;
				if (face == 0) {                     // the tongue
					float wide = clamp(W * 0.15, 0.012, 0.020);
					float x = p.x - (r2 - 0.5) * W * 0.16;
					float foot = lo + hs * (0.10 + 0.22 * r4) + abs(x) * 0.55;
					if (abs(x) < wide && p.y > foot) {
						float e2 = min(wide - abs(x), p.y - foot);
						vec3 tongue = pay[int(fract(r3 * 5.0 + r1) * 7.999)];
						float rim = 1.0 - smoothstep(0.0028, 0.0028 + px.x, e2);
						col = mix(tongue * 1.05, mix(tongue, other, 0.5) * 0.9, rim);
						vec2 lq = vec2(x / (wide * 1.35) + 0.5, 1.0 - (p.y - foot - 0.010) / (wide * 1.35 * 0.75));
						if (lq.x > 0.02 && lq.x < 0.98 && lq.y > 0.02 && lq.y < 0.98) {
							float ink = texture(song, vec2(0.012 + 0.045 * floor(r2 * 4.99) + lq.x * 0.030, (floor(r4 * 19.99) + 0.06 + 0.88 * lq.y) * 0.05)).r;
							col = mix(col, vec3(0.02, 0.014, 0.012), smoothstep(0.35, 0.65, ink) * 0.85);
						}
						n = vec2(0.0, 0.05);
						col *= 0.92 + 0.08 * sin(p.y * 1500.0) * (1.0 - smoothstep(0.0008, 0.002, px.y));
					} else {
						col *= mix(0.55, 1.0, smoothstep(0.0, 0.007, max(abs(x) - wide, foot - p.y)));
					}
				}
			}
		}
	} else if (face == 1) {                      // ---- a cover: a frame, an almond in the middle, both pressed in with gold and most of the gold gone again
		vec2 m = vec2(p.x, p.y - 0.5 * H);
		float al = length(vec2(m.x * 1.0, m.y * 0.62)) + abs(m.x) * 0.25;
		float frame = max(line(abs(edge - 0.012), 0.0010, px.x), line(abs(edge - 0.018), 0.0006, px.x));
		float orn = max(line(abs(al - W * 0.23), 0.0012, px.x), smoothstep(0.2, 0.7, sin(atan(m.x, m.y) * 8.0) * sin(al * 260.0)) * step(al, W * 0.21) * 0.7);
		float g = max(frame, orn) * smoothstep(0.35, 0.75, grain * 0.5 + 0.4 * r3);
		col = mix(col * (1.0 - 0.35 * max(frame, orn)), gilt * 0.8, g);
		metal = g * 0.8;
		col = mix(col, vec3(0.20, 0.17, 0.13), dust * smoothstep(0.3, 1.1, grain));
	} else if (kind == 0 && face == 0 || kind < 2 && face == 2) {      // ---- the edge of the leaves between two boards
		float bt = 0.0042;
		float lh = H - 2.0 * bt;
		if (p.y > bt && p.y < H - bt) {
			float t = (p.y - bt) / 0.0013 + 0.7 * sin(p.x * 21.0 + r1 * 40.0);
			float fine = 1.0 - smoothstep(0.10, 0.40, fwidth(t));
			col = leafy * (0.62 + 0.55 * r2) * (1.0 + 0.40 * (h1(vec2(floor(t), nr)) - 0.5) * fine);
			col *= mix(0.62, 1.0, smoothstep(0.0, 0.010, min(p.y - bt, H - bt - p.y)));
			col = mix(col, col * vec3(0.72, 0.55, 0.40), smoothstep(0.02, 0.0, 0.5 * W - abs(p.x)) * 0.8);
			if (r3 > 0.72) { col = mix(col, wash[int(r2 * 7.999)] * 1.4 + 0.02, 0.55); }        // (some have their edges dyed)
			if (face == 0) {
				float th = min(0.024, lh * 0.72);
				vec2 lq = vec2((p.x + W * 0.36) / (th * 5.2), 1.0 - (p.y - bt - 0.5 * (lh - th)) / th);
				if (lq.x > 0.0 && lq.x < 1.0 && lq.y > 0.02 && lq.y < 0.98) {
					float ink = texture(song, vec2(0.008 + 0.05 * floor(r1 * 1.99) + lq.x * 0.175, (floor(r4 * 19.99) + 0.05 + 0.9 * lq.y) * 0.05)).r;
					col = mix(col, vec3(0.03, 0.018, 0.012), smoothstep(0.30, 0.62, ink) * (0.55 + 0.4 * r2));
				}
			}
			n = vec2(0.0, (h1(vec2(floor(t), nr + 9.0)) - 0.5) * 0.35 * fine);
			rough = 0.92;
		} else {
			n = vec2(0.0);
			col *= 0.85;
		}
	} else {                                     // ---- a back
		bool up_ = kind == 3;
		float a = up_ ? q.x - 0.5 : 0.5 - q.y;     // across it
		float l = up_ ? p.y : p.x + 0.5 * W;       // along it
		float L = up_ ? H : W;
		float pl = up_ ? px.y : px.x;
		float bow = a * 1.25;
		n += up_ ? vec2(bow, 0.0) : vec2(0.0, bow);
		col *= 1.0 - 0.75 * smoothstep(0.36, 0.5, abs(a));
		float g = 0.0;
		for (int i = 0; i < 4; i++) {              // the cords it is sewn on
			float at = L * (0.17 + 0.22 * float(i));
			float d = l - at;
			float on = (1.0 - smoothstep(0.0030, 0.0045 + pl * 1.3, abs(d))) * far_damp;
			col *= mix(1.0, 1.18, on);
			col *= 1.0 - 0.45 * (1.0 - smoothstep(0.0, 0.0020 + pl * 1.3, abs(abs(d) - 0.0048))) * far_damp;
			if (up_) { n.y += on * clamp(d / 0.004, -1.0, 1.0) * 0.7; } else { n.x += on * clamp(d / 0.004, -1.0, 1.0) * 0.7; }
			g = max(g, line(abs(abs(d) - 0.0072), 0.0005, pl) * far_damp);
		}
		if (r3 > 0.45) {
			col = mix(col, gilt * 0.75, g * 0.75);
			metal = g * 0.7;
		}
		col = mix(col, col * 0.5 + vec3(0.17, 0.10, 0.055) * 0.55, smoothstep(0.020, 0.0, min(l, L - l)) * smoothstep(0.7, 1.3, grain) * 0.8);
	}
	col *= mix(0.55, 1.0, smoothstep(0.0, 0.006, p.y));
	float grey = dot(col, vec3(0.2126, 0.7152, 0.0722));
	col = mix(col, vec3(grey) * vec3(1.12, 1.0, 0.84), 0.16 + 0.22 * r4);        // (lamp smoke, and years)
	ALBEDO = max(col, vec3(0.0));
	METALLIC = metal * far_damp;
	ROUGHNESS = clamp(mix(max(rough, 0.78), rough, far_damp) + 0.12 * (1.0 - grain), 0.2, 1.0);
	SPECULAR = mix(0.22, 0.35, far_damp);
	NORMAL = normalize(NORMAL + (TANGENT * n.x + BINORMAL * n.y) * mix(0.35, 1.0, far_damp));
}
