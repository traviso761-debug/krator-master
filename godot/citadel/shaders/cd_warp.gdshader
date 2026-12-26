shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE THREADS in the aisles of the Hall of the Decree (cd_z_decree.gd): red silk, one for every petition that was heard (one a week, on Manday), strung from
// a beam to a bar before a dark wall, four rows deep, forty-five to the metre; after fifty-two of them there is a gap: a year. Nothing of it is modelled: behind one flat pane the place is found where the eye's line meets
// each row, and there every thread is as wide as it is; so they stand in front of one another as one walks along. Far off they run together into
// their own average, and what is seen is where they hang close and where thin.
// UV: metres along the whole wall, left to right for whoever looks at it (it begins by the throne, goes round by the door and comes back), and minus
// the height over the floor. REIGN and BAY are the script's too: a test holds them against each other.
uniform vec2 high = vec2(0.36, 7.95);      // the kerb's top and the beam's underside
uniform float wrist = 2.02;                // where one is cut: over a raised hand
uniform float pitch = 0.022;
uniform float thick = 0.0027;              // half a thread
uniform float year = 0.286;                // thirteen of them in each of four rows
uniform vec3 fresh = vec3(0.285, 0.0050, 0.0190);
uniform vec3 old = vec3(0.135, 0.0175, 0.0140);
uniform vec3 wall = vec3(0.0085, 0.0052, 0.0048);
uniform vec3 wood = vec3(0.030, 0.020, 0.013);
uniform vec3 kerb = vec3(0.016);
uniform vec3 flank = vec3(0.11, 0.095, 0.085);
uniform vec4 touch = vec4(-99.0, 1.3, 99.0, 1.0);      // a finger drawn along them: where it began, how high, how many seconds ago, which way

const int REIGNS = 17;
// where a reign begins, how close its threads hang, what share of them was cut
const vec3 REIGN[18] = {vec3(0.0, 1.0, 0.0), vec3(5.0, 0.12, 0.1), vec3(5.8, 0.80, 0.42), vec3(8.8, 0.86, 0.72), vec3(12.4, 0.62, 0.20), vec3(14.4, 0.92, 0.60),
	vec3(18.8, 0.72, 0.10), vec3(21.4, 0.84, 0.50), vec3(25.0, 0.97, 0.975), vec3(30.6, 0.46, 0.20), vec3(31.6, 0.80, 0.66), vec3(34.8, 0.90, 0.28),
	vec3(38.6, 0.66, 0.78), vec3(41.0, 0.86, 0.16), vec3(44.4, 0.58, 0.55), vec3(45.8, 0.90, 0.36), vec3(50.0, 1.0, 0.0), vec3(56.4, 0.0, 0.0)};
const float BAY[9] = {0.0, 7.9, 15.8, 23.7, 32.05, 37.0, 44.9, 52.8, 60.7};
const float WHITE = 37.9;                  // one of them is white
const float CHALK[7] = {56.78, 57.20, 57.67, 58.20, 58.81, 59.52, 60.35};      // on the bare wall somebody has worked out how long there is still room
const float ROW[5] = {0.0, 0.075, 0.165, 0.28, 0.46};

float h1(float p) { p = fract(p * 0.1031); p *= p + 33.33; p *= p + p; return fract(p); }
float n1(float x) { float i = floor(x); float f = x - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(h1(i), h1(i + 1.0), f); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i.x + 57.0 * i.y), h1(i.x + 1.0 + 57.0 * i.y), f.x), mix(h1(i.x + 57.0 * (i.y + 1.0)), h1(i.x + 1.0 + 57.0 * (i.y + 1.0)), f.x), f.y); }

int reign(float m) {
	int k = 0;
	for (int j = 1; j < REIGNS; j++) {
		k += m >= REIGN[j].x ? 1 : 0;
	}
	return k;
}

// one row where the eye's line meets it: its colour times its cover, and its cover. w: a pixel's width there; lean: which side of a thread is seen
vec4 row_(float m, float y, float w, float wy, float l, inout float lean) {
	if (m < REIGN[0].x || m > REIGN[REIGNS].x) {
		return vec4(0.0);
	}
	int k = reign(m);
	vec3 R = REIGN[k];
	float gap = smoothstep(0.030, 0.040, min(m - R.x, REIGN[k + 1].x - m));
	float yr = (m - R.x) / year;      // (a thread's breadth of nothing between one year and the next, wider than between two weeks)
	float slit = abs(yr - floor(yr + 0.5)) * year;
	float open_ = yr > 0.5 ? clamp((slit - 0.0135) / w + 0.5, 0.0, 1.0) : 1.0;
	gap *= mix(open_, 1.0 - 0.027 / year, smoothstep(0.10, 0.22, w));
	float age = float(k) / float(REIGNS - 1);
	vec3 dye = mix(old, fresh, age * age * (1.6 - 0.6 * age)) * (0.86 + 0.28 * h1(float(k) * 3.7 + 1.0));      // (no two reigns bought it of the same dyer)
	dye.g *= 0.7 + 1.0 * h1(float(k) * 5.1);
	float slow = (0.90 + 0.20 * n1(m * 1.9 + 31.0)) * mix(0.70 + 0.60 * n1(m * 23.0 + 3.0 * l), 1.0, smoothstep(0.012, 0.045, w));
	float dens = R.y * clamp(1.0 - 0.20 * (1.0 - n1(m * 4.7 + 13.0 * l)), 0.0, 1.0);
	float tall = (y - high.x) / (high.y - high.x);
	float tau = touch.z - abs(m - touch.x) / 1.2;      // (they shiver one after the other)
	float shiver = tau > 0.0 && (m - touch.x) * touch.w > 0.0 && abs(m - touch.x) < 1.5 ? 0.012 * sin(3.14159 * tall) * exp(-1.5 * tau) * sin(tau * 34.0) / (1.0 + l) : 0.0;
	float off = l * 0.37 + 3.0;
	float x = (m + shiver) / pitch + off;
	float at = floor(x);
	vec3 c = vec3(0.0);
	float a = 0.0;
	for (int j = -1; j <= 1; j++) {
		float i = at + float(j);
		float key = i + l * 5077.0;
		bool white = l == 0.0 && i == floor(WHITE / pitch + off);
		if (h1(key + 0.3) > dens && !white) {
			continue;
		}
		float cut = h1(key + 1000.7) < R.z && !white ? 1.0 : 0.0;      // (nobody ever cut the white one)
		float foot = mix(high.x, wrist + (h1(key + 2000.1) - 0.5) * 0.46, cut);
		float mid = (i + 0.5 + (h1(key + 3000.9) - 0.5) * 0.55 - off) * pitch;
		float free = clamp((high.y - y) / (high.y - wrist), 0.0, 1.0);
		mid += cut * free * free * 0.0065 * sin(TIME * (1.02 + 0.12 * h1(key + 77.0)) + m * 1.7);      // (nothing holds their lower ends)
		float d = (m + shiver) - mid;
		float r = thick * (0.80 + 0.45 * h1(key + 4000.2)) * (white ? 1.25 : 1.0);
		float cov = clamp((r - abs(d)) / w + 0.5, 0.0, min(1.0, 2.0 * r / w)) * clamp((y - foot) / wy + 0.5, 0.0, 1.0);
		vec3 t = white ? vec3(0.62, 0.58, 0.50) : dye * slow * (0.62 + 0.76 * h1(key + 5000.3));
		float twist = 0.5 + 0.5 * sin((y * 520.0 + d / r * 1.8) + key);
		t *= mix(0.80 + 0.36 * twist, 1.0, smoothstep(0.0006, 0.0022, w));
		lean += (1.0 - a) * cov * clamp(d / r, -1.0, 1.0);
		c += (1.0 - a) * cov * t;
		a += (1.0 - a) * cov;
	}
	float whole = clamp((y - (wrist - 0.23)) / 0.46, 0.0, 1.0);
	float avg = dens * min(1.0, 2.1 * thick / pitch) * mix(1.0 - R.z, 1.0, whole);
	float far = smoothstep(0.55 * pitch, 1.6 * pitch, w);
	c = mix(c, dye * slow * avg, far) * gap;
	a = mix(a, avg, far) * gap;
	return vec4(c, a);
}

void fragment() {
	vec3 to = -VIEW;
	float dn = max(dot(to, -NORMAL), 0.02);
	float dm = dot(to, TANGENT) / dn;
	float dy = dot(to, normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz)) / dn;
	float m0 = UV.x;
	float y0 = -UV.y;
	float b0 = 0.0;
	float b1 = 0.0;
	for (int j = 0; j < 8; j++) {
		if (m0 >= BAY[j] - 0.001 && m0 <= BAY[j + 1] + 0.001) {
			b0 = BAY[j];
			b1 = BAY[j + 1];
		}
	}
	float m[5];
	float y[5];
	float w[5];
	float v[5];
	for (int l = 0; l < 5; l++) {
		m[l] = m0 + dm * ROW[l];
		y[l] = y0 + dy * ROW[l];
		w[l] = length(vec2(dFdx(m[l]), dFdy(m[l]))) * 0.85 + 1e-5;
		v[l] = length(vec2(dFdx(y[l]), dFdy(y[l]))) + 1e-5;
	}
	vec3 sum = vec3(0.0);
	float left = 1.0;
	float lean = 0.0;
	float dark = 1.0;
	bool done = false;
	for (int l = 0; l < 5; l++) {
		if (done) {
			continue;
		}
		if (y[l] > high.y || y[l] < high.x || m[l] < b0 || m[l] > b1) {      // (the line has left between two rows: at the beam, at the kerb, at a pier)
			vec3 q = y[l] > high.y ? wood : (y[l] < high.x ? kerb : flank);
			sum += left * q * dark;
			left = 0.0;
			done = true;
			continue;
		}
		if (l == 4) {
			vec3 q = wall * (0.55 + 0.9 * n2(vec2(m[4], y[4]) * vec2(1.7, 0.9)) * (0.7 + 0.6 * n2(vec2(m[4], y[4]) * 9.0)));
			float ch = 0.0;
			for (int j = 0; j < 7; j++) {
				ch += clamp((0.0055 - abs(m[4] - CHALK[j] - 0.007 * (n1(y[4] * 2.1 + float(j) * 9.0) - 0.5))) / w[4] + 0.5, 0.0, min(1.0, 0.011 / w[4])) * smoothstep(0.62, 0.70, y[4] + 0.1 * h1(float(j))) * smoothstep(3.05, 2.9, y[4] + 0.3 * h1(float(j) + 4.0));
				vec2 dt = vec2(m[4] - CHALK[j] + 0.075, y[4] - 1.52);
				float row = floor(dt.y / 0.055 + 0.5);
				if (abs(dt.x) < 0.04 && row >= 0.0 && row <= float(j)) {
					ch += clamp((0.0085 - length(vec2(dt.x + 0.006 * (h1(row + float(j) * 11.0) - 0.5), dt.y - row * 0.055))) / w[4] + 0.5, 0.0, 1.0);
				}
			}
			ch = clamp(ch, 0.0, 1.0) * mix(smoothstep(0.22, 0.55, n2(vec2(m[4] * 330.0, y[4] * 210.0))), 0.6, smoothstep(0.002, 0.006, w[4]));
			sum += left * mix(q, vec3(0.34, 0.32, 0.29), ch * 0.75) * mix(1.0, dark, 0.5);
			left = 0.0;
			continue;
		}
		float s = 0.0;
		vec4 c = row_(m[l], y[l], w[l], v[l], float(l), s);
		sum += left * c.rgb * dark;
		lean += left * s;
		left *= 1.0 - c.a;
		dark *= 0.66;
	}
	float near = 1.0 - smoothstep(0.0012, 0.0045, w[0]);
	lean = clamp(lean, -1.0, 1.0) * 0.80 * near;
	NORMAL = normalize(TANGENT * lean + NORMAL * sqrt(1.0 - lean * lean));
	ALBEDO = sum;
	ROUGHNESS = 0.52;
	SPECULAR = 0.35;
}
