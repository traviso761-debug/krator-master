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
	if (nn.z > 0.5) { s = p.x - room.x; ds = vec2(px.x, py.x); }                                             // north, east, south, west: read from the left to the right
	else if (nn.x < -0.5) { s = room.z + p.z - room.y; ds = vec2(px.z, py.z); }
	else if (nn.z < -0.5) { s = room.z + room.w + room.x + room.z - p.x; ds = vec2(px.x, py.x); }
	else { s = 2.0 * room.z + room.w + room.y + room.w - p.z; ds = vec2(px.z, py.z); }
	float down = top - p.y;
	float row = floor(down / high);
	float y = (row + 0.5) * high - down;
	bool young = row < now.x || (row < now.x + 0.5 && s < now.y);
	float t = (row * around + s) / beat + (young ? 0.0 : 4711.3);
	// the moon that is not there, the other moon that is not there, and one breath a little deeper than the next
	float a1 = TAU * fract(t), a2 = TAU * fract(t * 1.0345 + 0.19), a3 = TAU * fract(t * 0.5 + 0.06);
	float weather = 0.90 + 0.20 * sin(t * 0.0071 + row) + 0.10 * sin(t * 0.0233 + 2.0);
	float size = 0.0440 * weather;
	if (abs(row - quiet.x) < 0.5) { size *= smoothstep(0.0, 0.05, max(quiet.y - s, s - quiet.z) + 0.02) * 0.985 + 0.015; }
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
	float sj = s + row * 0.37 + h1(vec2(row, 5.0)) * 1.1;
	float sheet = floor(sj / 1.12);
	vec2 uv = vec2(s, p.y) / tile;
	float l = dot(texture(alb, uv + h1(vec2(sheet, row)) * 7.0).rgb, L) / mean_l;
	vec3 c = tint * mix(1.0, clamp(l, 0.4, 1.6), 0.55) * (0.86 + 0.28 * h1(vec2(sheet, row + 40.0)));
	c *= young ? vec3(1.0) : vec3(0.74, 0.70, 0.62);
	float e1 = abs(fract(sj / 1.12 + 0.5) - 0.5) * 1.12, e2 = high * 0.5 - abs(y);
	float fine = max(0.0011, pix * 0.5);
	c *= 1.0 - 0.42 * (1.0 - smoothstep(fine - pix * 0.5, fine + pix * 0.5, e1)) * min(1.0, 0.0022 / pix);
	c *= 1.0 - 0.55 * (1.0 - smoothstep(fine - pix * 0.5, fine + pix * 0.5, e2)) * min(1.0, 0.0022 / pix);
	c *= mix(vec3(1.0), vec3(0.80, 0.76, 0.69), smoothstep(3.3, 4.6, p.y + 0.5 * (l - 1.0)) * 0.8);      // (lamp smoke)
	float batch = floor((row * around + s) / 23.0);      // (a pot lasts for so many metres)
	float hb = h1(vec2(batch, young ? 3.0 : 8.0));
	vec3 k = mix(ink * mix(0.6, 1.7, h1(vec2(batch, 21.0))), hb < 0.5 ? vec3(0.105, 0.040, 0.016) : vec3(0.014, 0.015, 0.020), smoothstep(6.0, 15.0, row) * step(0.30, hb) + (young ? 0.0 : 0.35));
	ALBEDO = mix(c, clamp(k, vec3(0.0), vec3(1.0)), clamp(i0, 0.0, 1.0));
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.35;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
