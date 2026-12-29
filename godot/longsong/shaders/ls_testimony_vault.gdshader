shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HALL OF TESTIMONY'S CEILING (ls_z_testimony.gd): smoked brick on the flat, laid in rings round the places where something is said, as rings go out from where something has
// dropped; where two sets of them meet there is a ridge. Over each desk the rings go down a throat and out again round a bell. The fourth throat was taken away and bricked up, with
// bricks from another year. All of it is reckoned from where a place is
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 org = vec3(0.0);
uniform vec2 site[4];                    // the desks, and the one that was given up
uniform float mean_l = 0.5;
uniform vec3 pale = vec3(0.250, 0.176, 0.134);
uniform vec3 dark = vec3(0.105, 0.076, 0.062);
uniform vec3 mortar = vec3(0.205, 0.180, 0.155);
uniform float course = 0.098;
uniform float brick = 0.255;
uniform float joint = 0.013;
varying vec3 lp;
varying vec3 ln;

const float WY = 4.05;                   // the throat: how high, how wide; how fast it opens above and below
const float WR = 0.60;
const float SB = 0.15;
const float SC = 0.3413;

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float path(float t, float s) {
	return 0.5 * t * sqrt(1.0 + 4.0 * s * s * t * t) + asinh(2.0 * s * t) / (4.0 * s);
}

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
	ln = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 N = normalize(ln);
	vec2 q = lp.xz;
	int b = 0;
	float r = 1e9;
	for (int i = 0; i < 4; i++) {
		float d = distance(q, site[i]);
		if (d < r) {
			r = d;
			b = i;
		}
	}
	vec2 d = q - site[b];
	float th = atan(d.y, d.x);
	float v;
	float slope;                         // how fast the radius grows along the courses' way
	bool bell = b < 3 && lp.y < WY;
	if (bell) {
		float t = WY - lp.y;
		v = -path(t, SC);
		slope = -2.0 * SC * t / sqrt(1.0 + 4.0 * SC * SC * t * t);
	} else if (b < 3) {
		float R1 = WR + SB * 5.76;
		if (r < R1) {
			float t = sqrt(max(0.0, (r - WR) / SB));
			v = path(t, SB);
			slope = 2.0 * SB * t / sqrt(1.0 + 4.0 * SB * SB * t * t);
		} else {
			v = path(2.4, SB) + (r - R1) * 1.05;
			slope = 1.0 / 1.05;
		}
	} else {
		v = r * 1.05;
		slope = 1.0 / 1.05;
	}
	v += 40.0;
	bool shut = b == 3 && r < WR;
	float cs = shut ? 0.075 : course;
	float i = floor(v / cs);
	float f = v / cs - i;
	float rm = max(0.05, r + ((i + 0.5) * cs - v) * slope);
	float n = max(3.0, floor(TAU * floor(rm / 0.02 + 0.5) * 0.02 / brick + 0.5));
	float a = (th / TAU + 0.5) * n + 0.5 * mod(i, 2.0) + 0.25 * h11(i * 1.7 + float(b) * 9.0);
	float ia = floor(a);
	float fa = a - ia;
	float own = h11(mod(ia, n) * 7.13 + i * 31.7 + float(b) * 3.0);
	float own2 = h11(mod(ia, n) * 3.77 + i * 17.9 + 5.0);
	float pw = max(length(fwidth(lp)), 1e-4);
	float dv = min(f, 1.0 - f) * cs;
	float du = min(fa, 1.0 - fa) * TAU * r / n;
	float wide = joint + pw * 0.6;
	float seen = clamp(1.6 - pw / (cs * 0.42), 0.0, 1.0);
	float g = max(1.0 - smoothstep(joint * 0.3, wide, dv), (1.0 - smoothstep(joint * 0.3, wide, du)) * 0.9) * seen;
	vec3 tu = vec3(-sin(th), 0.0, cos(th));
	vec3 out3 = vec3(cos(th), 0.0, sin(th));
	vec3 tv = normalize(cross(tu, N));
	if (dot(tv, abs(N.y) < 0.5 ? vec3(0.0, 1.0, 0.0) : out3) < 0.0) {
		tv = -tv;
	}
	vec2 uv = vec2(th * max(r, 0.4), v) / 1.7;
	vec3 t0 = texture(alb, uv).rgb;
	vec3 tn = texture(nrm, uv).xyz * 2.0 - 1.0;
	float grain = dot(t0, vec3(0.333)) / max(mean_l, 0.02);
	vec3 nn = N - (tv * g * (1.0 - g) * 4.0 * (f < 0.5 ? 1.0 : -1.0) + tu * g * (1.0 - g) * 2.4 * (fa < 0.5 ? 1.0 : -1.0)) * 0.55;
	nn += (tv * (own - 0.5) + tu * (own2 - 0.5)) * 0.13 * seen;
	nn += (tu * tn.x + tv * tn.y) * 0.30;
	vec3 col = mix(dark, pale, clamp(0.12 + 0.9 * own * own + 0.25 * (grain - 1.0), 0.0, 1.0));
	col = mix(mix(dark, pale, 0.42), col, seen);
	if (shut) {
		col = mix(vec3(0.34, 0.235, 0.165), vec3(0.42, 0.30, 0.21), own) * mix(0.8, 1.1, grain);
	}
	col *= mix(0.80, 1.10, clamp(grain, 0.0, 1.6) * 0.6);
	col = mix(col, mortar * mix(0.7, 1.1, grain * 0.6), g * 0.85);
	// eight hundred years of lamps: the smoke goes up round the outside of each bell
	float soot = b < 3 ? 1.0 - 0.45 * smoothstep(2.2, 0.2, r - WR) * smoothstep(2.6, 4.6, lp.y) : 1.0;
	ALBEDO = col * soot;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(nn), 0.0)).xyz);
	ROUGHNESS = mix(0.80, 0.95, g);
	SPECULAR = 0.28;
}
