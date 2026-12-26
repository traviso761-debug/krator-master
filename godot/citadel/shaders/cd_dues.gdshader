shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE PAINTED ACCOUNTS (the Treasury's counting hall). Everything that ever came in, once round the walls: a year is a foot of wall, and each of the eight dues is a band in a
// colour of its own, as thick as what it brought that year, one lying on the other. It begins beside the street's door and goes round by the west, the north and the east as far
// as today; the last years are drawn and not yet painted, and after them the lime is bare. Each new year is painted by somebody else out of a new pot, so no two are quite alike;
// the colours are earths and glass on lime, laid on with a brush as wide as a hand, and ruled over in lamp-black.
// Zone's own axes (VERTEX), UV in metres for the lime under it. `dues`: a row to a due, a column to a year: how high it reaches over the foot (metres), and how the paint came out.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dues : filter_nearest, repeat_disable;
uniform float mean_l = 0.5;
uniform float tile = 2.6;
uniform vec3 tint = vec3(0.60, 0.56, 0.46);
uniform vec4 room = vec4(-20.0, -6.2, -2.0, 18.2);      // west, north, east, south
uniform float begin = -13.2;           // where on the south wall it begins (x)
uniform float foot = 1.14;
uniform float year = 0.31;             // metres
uniform float years = 194.0;
uniform float bare = 4.0;              // how many of them are only drawn yet
uniform vec3 pay[8];
uniform vec3 ink = vec3(0.020, 0.016, 0.014);
uniform vec3 chalk = vec3(0.30, 0.060, 0.030);
uniform float brush = 0.42;
uniform float nscale = 0.5;
uniform float rough = 0.84;
uniform float spec = 0.26;
varying vec3 p;
varying vec3 n0;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

float h1(vec2 q) { vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q);
	vec2 f = q - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(mod(i, 4096.0)), h1(mod(i + vec2(1, 0), 4096.0)), f.x), mix(h1(mod(i + vec2(0, 1), 4096.0)), h1(mod(i + vec2(1, 1), 4096.0)), f.x), f.y);
}
void vertex() {
	p = VERTEX;
	n0 = NORMAL;
}
// how far along the painting: from the door west along the south wall, up the west one, along the north, and down the east
float along() {
	float d = room.w - room.y;
	float w = room.z - room.x;
	if (abs(n0.z) > abs(n0.x)) {
		return n0.z < 0.0 ? (p.x <= begin ? begin - p.x : -1.0) : begin - room.x + d + p.x - room.x;
	}
	return n0.x > 0.0 ? begin - room.x + room.w - p.z : begin - room.x + d + w + p.z - room.y;
}
void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float slow = clamp((dot(textureLod(alb, uv * 0.117 + 0.31, 3.2).rgb, L) / mean_l - 1.0) * 2.6 + (dot(textureLod(alb, uv.yx * 0.041 + 0.67, 3.6).rgb, L) / mean_l - 1.0) * 2.2, -0.75, 0.75);
	vec3 lime = tint * mix(1.0, clamp(l, 0.35, 1.7), 0.35) * (1.0 + slow * 0.22);
	vec3 c = lime;
	float s = along();
	float y = p.y - foot;
	float u = s / year;
	if (abs(n0.y) < 0.5 && s > 0.0 && u < years && y > 0.0) {
		float k = u - 0.5;
		int a = clamp(int(floor(k)), 0, int(years) - 1);
		int b = clamp(a + 1, 0, int(years) - 1);
		float f = clamp(k - floor(k), 0.0, 1.0);
		float hand = 0.012 * (vn(vec2(s * 5.0, 3.0)) - 0.5);      // (a hand's, not a machine's)
		float px = fwidth(y) + 1e-5;
		float done = 1.0 - smoothstep(years - bare - 0.02, years - bare + 0.02, u);
		float under = 0.0;
		float line = 0.0;
		vec3 paint = lime;
		float laid = 0.0;
		for (int j = 0; j < 8; j++) {
			vec2 q0 = texelFetch(dues, ivec2(a, j), 0).rg;
			vec2 q1 = texelFetch(dues, ivec2(b, j), 0).rg;
			float top = mix(q0.x, q1.x, f) + hand * (1.0 + 0.4 * float(j));
			float in_ = smoothstep(under - px * 0.5, under + px * 0.5, y) * (1.0 - smoothstep(top - px * 0.5, top + px * 0.5, y));
			float shade = f < 0.5 ? q0.y : q1.y;                       // the pot of that year
			paint = mix(paint, pay[j] * (0.80 + 0.40 * shade), in_);
			laid = max(laid, in_);
			line = max(line, (1.0 - smoothstep(max(0.007 - px, 0.0) * 0.5, (0.007 + px) * 0.5, abs(y - top))) * min(1.0, 0.007 / px) * step(0.02, top - under));
			under = top;
		}
		// the brush went to and fro; where the wall stands out it has worn through, first the thin places
		float strokes = vn(vec2(s * 1.7, y * 46.0)) * 0.6 + vn(vec2(s * 5.1, y * 118.0)) * 0.4;
		paint *= mix(1.0, clamp(l, 0.4, 1.6), brush) * (0.90 + 0.20 * strokes) * (1.0 + 0.30 * slow);
		float worn = smoothstep(1.44, 1.78, l + 0.34 * slow + 0.10 * strokes + 0.20 * (1.0 - smoothstep(0.0, 0.9, y)));
		laid *= done * (1.0 - 0.55 * worn);
		c = mix(c, paint, laid);
		// ruled in black where it is done, in red chalk where it is not; every tenth year a line from top to bottom, and at its foot as many dots as there have been tens
		float ten = abs(u / 10.0 - floor(u / 10.0 + 0.5)) * 10.0 * year;
		float pu = fwidth(s) + 1e-5;
		float rule = (1.0 - smoothstep(max(0.004 - pu, 0.0) * 0.5, (0.004 + pu) * 0.5, ten)) * min(1.0, 0.004 / pu) * step(y, under + 0.10) * step(0.4, u);
		float black = max(line * (0.55 + 0.35 * done), rule * 0.45) * clamp(0.85 + 0.5 * (l - 1.0), 0.3, 1.0);
		c = mix(c, mix(chalk, ink, done), black);
	}
	ALBEDO = c;
	ROUGHNESS = clamp(rough + 0.12 * (l - 1.0), 0.4, 1.0);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	SPECULAR = spec;
}
