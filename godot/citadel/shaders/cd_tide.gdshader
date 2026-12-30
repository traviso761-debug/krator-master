shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT THE SEA UNDER THE PALACE HAS WRITTEN (cd_z_court_rooms.gd, the Keeper of Waters): a pen on a float, day and night, on strips of paper pasted one under the other round
// all four walls of a room; each goes on where the one above it ended. Two breaths to a day; every fourteen days they swell and shrink. The giant has not moved in the sky
// since the world was made, and a tide needs something that moves. The strips are as old as the ninth reign, and there are others under them.
// VERTEX is in the zone's axes.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 0.9;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.50, 0.44, 0.32);          // linear: the paper
uniform vec3 ink = vec3(0.008, 0.036, 0.120);          // this winter's, and as it goes when it is old: indigo turns black, and what was made of iron turns brown
uniform vec4 room = vec4(-68.0, 13.4, 9.0, 10.0);    // its north-west corner (x, z), how wide (x), how deep (z)
uniform float top = 4.50;
uniform float high = 0.17;                            // a strip
uniform float beat = 0.060;                           // a breath, in metres of paper
uniform float fat = 0.0036;                           // half the line's thickness
uniform vec2 now = vec2(9.0, 22.3);                   // the strip and the metre to which it has got: past it the paper is the last round's
uniform vec3 quiet = vec3(17.0, 24.17, 24.65);        // the strip, and from where to where on it, the sea did not breathe: eight breaths, which is four days
// IN A ROUND ROOM (cd_court_keeper.gd) it is one strip from beginning to end: it goes round and up, on a wall and then on the dome over it
uniform vec4 round_ = vec4(0.0);                      // the middle (x, z), the wall's radius, the radius with which the dome bends in; 0: four straight walls
uniform vec2 rise_ = vec2(0.12, 2.90);                // where it begins, and where the wall ends
uniform float seam = 0.0;                             // the angle at which it began
uniform float upto = 0.0;                             // so many times it has gone round; beyond there is lime
uniform float calm = -99.0;                           // the breath with which the four level days begin
uniform vec3 lime = vec3(0.68, 0.66, 0.60);
varying vec3 p;
varying vec3 nn;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
float h1(vec2 q0) { vec3 q = fract(vec3(q0.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	p = VERTEX;
	nn = NORMAL;
}

void fragment() {
	vec3 px = dFdx(p), py = dFdy(p);
	float around = 2.0 * (room.z + room.w);
	float s;
	vec2 ds;
	bool turning = round_.z > 0.0;
	float q = 0.0, age = 0.0, t0 = 0.0, row0 = 0.0, y0 = 0.0, hem = 1.0;
	if (turning) {
		vec2 e = p.xz - round_.xy;
		float rr = max(length(e), 0.001);
		float phi = fract((atan(e.y, e.x) - seam) / TAU);
		float l0 = rise_.y - rise_.x;
		float l = p.y - rise_.x;
		if (p.y > rise_.y) { l = l0 + round_.w * atan(p.y - rise_.y, rr - (round_.z - round_.w)); }
		row0 = floor(l / high - phi);
		y0 = (l / high - phi - row0 - 0.5) * high;
		hem = 0.5 * high - 0.012 - 0.004 * sin(phi * 190.0 + row0 * 2.1) - 0.002 * sin(phi * 731.0 + row0);
		if (y0 > hem) {      // (each turn is pasted a finger's breadth over the one below it)
			row0 += 1.0;
			y0 -= high;
			hem = 1.0;
		}
		q = row0 + phi;
		float lc = (q + 0.5) * high;
		float over = max(0.0, lc - l0);
		t0 = TAU / (beat * high) * (round_.z * min(lc, l0) + (round_.z - round_.w) * over + round_.w * round_.w * sin(over / round_.w));
		age = clamp(1.0 - q / max(upto, 1.0), 0.0, 1.0);
		vec2 along = vec2(-e.y, e.x) / rr;
		s = phi * TAU * rr;
		ds = vec2(dot(px.xz, along), dot(py.xz, along));
	}
	else if (nn.z > 0.5) { s = p.x - room.x; ds = vec2(px.x, py.x); }                                             // north, east, south, west: read from the left to the right
	else if (nn.x < -0.5) { s = room.z + p.z - room.y; ds = vec2(px.z, py.z); }
	else if (nn.z < -0.5) { s = room.z + room.w + room.x + room.z - p.x; ds = vec2(px.x, py.x); }
	else { s = 2.0 * room.z + room.w + room.y + room.w - p.z; ds = vec2(px.z, py.z); }
	float down = top - p.y;
	float row = floor(down / high);
	float y = (row + 0.5) * high - down;
	bool young = row < now.x || (row < now.x + 0.5 && s < now.y);
	float t = (row * around + s) / beat + (young ? 0.0 : 4711.3);
	if (turning) {
		row = row0;
		y = y0;
		young = true;
		t = t0;
	}
	// the moon that is not there, the other moon that is not there, and one breath a little deeper than the next
	float a1 = TAU * fract(t), a2 = TAU * fract(t * 1.0345 + 0.19), a3 = TAU * fract(t * 0.5 + 0.06);
	float weather = 0.90 + 0.20 * sin(t * 0.0071 + row) + 0.10 * sin(t * 0.0233 + 2.0);
	float size = 0.0440 * weather;
	if (turning) { size *= mix(1.0, 0.012, smoothstep(calm - 0.10, calm, t) * (1.0 - smoothstep(calm + 8.0, calm + 8.1, t))); }
	else if (abs(row - quiet.x) < 0.5) { size *= smoothstep(0.0, 0.05, max(quiet.y - s, s - quiet.z) + 0.02) * 0.985 + 0.015; }
	float f = size * (sin(a1) + 0.42 * sin(a2) + 0.20 * sin(a3));
	float g = size * TAU / beat * (cos(a1) + 0.4345 * cos(a2) + 0.10 * cos(a3));
	float pix = max(length(px), length(py));
	float d = abs(y - f) / sqrt(1.0 + g * g);
	float half_ = max(fat, pix * 0.5);
	float line = (1.0 - smoothstep(half_ - pix * 0.5, half_ + pix * 0.5, d)) * min(1.0, fat / (pix * 0.5));
	// from far off it is a grey, as wide as the breaths are deep
	float swell = size * (sqrt(1.0 + 0.1764 + 0.84 * cos(TAU * fract(t * 0.0345 + 0.19))) + 0.10);
	float grey = min(8.5 * fat / beat, 0.72) * (1.0 - smoothstep(swell - 0.012, swell + 0.010, abs(y)));
	float i0 = mix(line, grey, smoothstep(0.16, 0.42, length(ds) / beat));
	i0 *= 0.80 + 0.20 * h1(vec2(floor(t * 0.31), row));
	// the paper: sheets end to end, each a little another age
	float sj = turning ? t * beat : s + row * 0.37 + h1(vec2(row, 5.0)) * 1.1;
	float sheet = floor(sj / 1.12);
	vec2 uv = turning ? vec2(sj, y + row * 0.31) / tile : vec2(s, p.y) / tile;
	float l = dot(texture(alb, uv + h1(vec2(sheet, row)) * 7.0).rgb, L) / mean_l;
	vec3 c = tint * mix(1.0, clamp(l, 0.4, 1.6), 0.55) * (turning ? 0.95 + 0.10 * h1(vec2(sheet, 40.0)) : 0.86 + 0.28 * h1(vec2(sheet, row + 40.0)));
	if (turning) { c *= mix(vec3(1.14, 1.26, 1.52), vec3(0.62, 0.60, 0.56), smoothstep(0.0, 0.95, age)); }      // (new paper is nearly white; nineteen years old it is tea)
	c *= young ? vec3(1.0) : vec3(0.74, 0.70, 0.62);
	float e1 = abs(fract(sj / 1.12 + 0.5) - 0.5) * 1.12, e2 = high * 0.5 - abs(y);
	float cockle = 0.0;
	if (turning) {      // paper that was wet when it was pasted: it lies in creases, and its edges throw a little shade
		float lean = sj * 5.3 + y * 9.0 * (h1(vec2(sheet, 3.0)) - 0.5) + 0.8 * sin(y * 23.0 + sheet);
		cockle = sin(lean * 1.9 + 1.4 * sin(sj * 1.7)) * sin(sj * 2.3 + row * 1.3) + 0.6 * sin(lean * 5.3 + 2.0 * sin(sj * 3.1 + y * 11.0)) * h1(vec2(sheet, 9.0));
		c *= 1.0 - 0.40 * exp(-max(0.0, hem - y) * 170.0) * (1.0 - smoothstep(0.004, 0.02, pix));      // (just under the next turn's edge)
		float lap_ = fract(sj / 1.12) * 1.12;
		c *= 1.0 - 0.26 * exp(-lap_ * 150.0) * (1.0 - smoothstep(0.004, 0.02, pix));
		c *= 1.0 + 0.055 * cockle * (1.0 - smoothstep(0.02, 0.08, pix));
		e1 = 1.0;
		e2 = 1.0;
	}
	float fine = max(0.0011, pix * 0.5);
	c *= 1.0 - 0.42 * (1.0 - smoothstep(fine - pix * 0.5, fine + pix * 0.5, e1)) * min(1.0, 0.0022 / pix);
	c *= 1.0 - 0.55 * (1.0 - smoothstep(fine - pix * 0.5, fine + pix * 0.5, e2)) * min(1.0, 0.0022 / pix);
	if (!turning) { c *= mix(vec3(1.0), vec3(0.80, 0.76, 0.69), smoothstep(3.3, 4.6, p.y + 0.5 * (l - 1.0)) * 0.8); }      // (lamp smoke)
	float batch = floor((turning ? sj : row * around + s) / 23.0);      // (a pot lasts for so many metres)
	float hb = h1(vec2(batch, young ? 3.0 : 8.0));
	vec3 k = mix(ink * mix(0.6, 1.7, h1(vec2(batch, 21.0))), hb < 0.5 ? vec3(0.105, 0.040, 0.016) : vec3(0.014, 0.015, 0.020), smoothstep(6.0, 15.0, row) * step(0.30, hb) + (young ? 0.0 : 0.35));
	if (turning) {      // three inks: iron's, that is black and rusts; indigo; and the green one of copper
		vec3 pot = hb < 0.42 ? mix(vec3(0.012, 0.013, 0.020), vec3(0.120, 0.046, 0.018), smoothstep(0.10, 0.70, age)) : (hb < 0.76 ? vec3(0.010, 0.040, 0.150) * mix(1.4, 0.7, age) : vec3(0.008, 0.075, 0.062));
		k = pot * mix(0.7, 1.4, h1(vec2(batch, 21.0)));
		if (q > upto) {
			float l1 = dot(texture(alb, p.xz * 1.3).rgb, L) / mean_l, l2 = dot(texture(alb, p.xz * 0.31 + 0.4).rgb, L) / mean_l;
			c = lime * (0.80 + 0.22 * clamp(l1, 0.4, 1.6)) * (0.86 + 0.16 * clamp(l2, 0.3, 1.7));
			i0 = 0.0;
		}
	}
	ALBEDO = mix(c, clamp(k, vec3(0.0), vec3(1.0)), clamp(i0, 0.0, 1.0));
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.35;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
