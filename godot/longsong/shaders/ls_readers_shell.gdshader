shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE READING ROOM'S CEILING (ls_z_readers.gd): thin tile under eight hundred years of limewash. Its courses go in rings round whichever of the nine moons they are nearest to, as the
// rake goes round them in the sand overhead; where two rings meet they make a ridge. On the four stems they lie level. All of it is reckoned from where a place is, so no two
// pieces of the shell have to agree about anything
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 org = vec3(0.0);            // where the zone's own middle is
uniform vec3 tint = vec3(0.74, 0.735, 0.71);
uniform float mean_l = 0.5;
uniform float tile = 2.6;
uniform float course = 0.125;
uniform float brick = 0.31;
uniform float joint = 0.017;
uniform float relief = 0.62;
uniform float hush = 0.0;                // how far the joints are drowned in lime
varying vec3 lp;
varying vec3 ln;

const vec2 STEP = vec2(10.0, 6.6);
const float S0 = 0.19;
const float SA = 0.062;

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
	ln = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 N = normalize(ln);
	vec2 q = lp.xz;
	vec2 c = clamp(round(q / STEP), vec2(-1.0), vec2(1.0)) * STEP;
	vec2 d = q - c;
	vec2 e = q - vec2(q.x < 0.0 ? -5.0 : 5.0, q.y < 0.0 ? -3.3 : 3.3);
	bool stem = dot(e, e) < 1.7 * 1.7;
	float r = length(stem ? e : d);
	float th = stem ? atan(e.y, e.x) : atan(d.y, d.x);
	float v;
	float slope;                         // how fast the radius grows along the courses' way
	if (stem) {
		float t = 2.0 * SA * lp.y;
		v = lp.y * (1.0 + 0.6667 * SA * SA * lp.y * lp.y) + 40.0;
		slope = t / sqrt(1.0 + t * t);
	} else {
		float R = min(r, 3.1);
		v = R * 0.25 * sqrt(4.0 + R * R) + asinh(R * 0.5) + (r - R) * 1.04;
		slope = r < 3.1 ? 1.0 / sqrt(1.0 + r * r * 0.25) : 1.0 / 1.04;
	}
	float i = floor(v / course);
	float f = v / course - i;
	float rm = r + ((i + 0.5) * course - v) * slope;      // (the ring's own radius: the same for all of it, so its tiles are as many everywhere)
	float n = max(4.0, floor(TAU * floor(rm / 0.02 + 0.5) * 0.02 / brick + 0.5));
	float a = (th / TAU + 0.5) * n + 0.5 * mod(i, 2.0) + 0.22 * h11(i * 1.7 + c.x + c.y * 3.0);
	float ia = floor(a);
	float fa = a - ia;
	float own = h11(mod(ia, n) * 7.13 + i * 31.7 + c.x * 1.3 + c.y);
	float own2 = h11(mod(ia, n) * 3.77 + i * 17.9 + 5.0);
	vec3 fw = fwidth(lp);
	float pw = max(length(fw), 1e-4);
	float dv = min(f, 1.0 - f) * course;
	float du = min(fa, 1.0 - fa) * TAU * r / n;
	float wide = joint + pw * 0.6;
	float seen = clamp(1.6 - pw / (course * 0.42), 0.0, 1.0);      // (farther off than that a joint is less than a pixel)
	// the lime lies thicker here than there
	vec2 uv = abs(N.y) > 0.55 ? q / tile : vec2(th * max(r, 0.3), lp.y) / tile;
	vec3 t0 = texture(alb, uv).rgb;
	float slow = dot(textureLod(alb, q * 0.043 + vec2(0.31, lp.y * 0.05), 4.0).rgb, vec3(0.333)) / max(mean_l, 0.02);
	float deep = clamp(1.25 - 1.35 * smoothstep(0.86, 1.14, slow) - hush, 0.25, 1.0);
	float gv = 1.0 - smoothstep(joint * 0.25, wide, dv);
	float gu = (1.0 - smoothstep(joint * 0.25, wide, du)) * 0.85;
	float g = max(gv, gu) * deep * seen;
	vec3 tu = vec3(-sin(th), 0.0, cos(th));
	vec3 tv = normalize(cross(tu, N));
	vec3 out3 = vec3(cos(th), 0.0, sin(th));
	if (dot(tv, stem ? vec3(0.0, 1.0, 0.0) : out3) < 0.0) {
		tv = -tv;
	}
	float edge_v = gv * (1.0 - gv) * 4.0 * (f < 0.5 ? 1.0 : -1.0);
	float edge_u = gu * (1.0 - gu) * 4.0 * (fa < 0.5 ? 1.0 : -1.0);
	vec3 nn = N - (tv * edge_v + tu * edge_u) * relief * deep * seen;
	nn += (tv * (own - 0.5) + tu * (own2 - 0.5)) * 0.085 * seen * deep;      // (no two tiles lie quite alike)
	vec3 tn = texture(nrm, uv).xyz * 2.0 - 1.0;
	nn += (tu * tn.x + tv * tn.y) * 0.16;
	// what hands and shoulders have done to the stems
	float worn = stem ? smoothstep(0.55, 0.9, lp.y) * (1.0 - smoothstep(1.35, 1.75, lp.y)) : 0.0;
	vec3 col = tint * mix(vec3(1.0), t0 / max(mean_l, 0.02), 0.45) * mix(1.0, clamp(slow, 0.8, 1.2), 0.5);
	col *= mix(1.0, mix(0.93, 1.05, own), seen);
	col *= mix(vec3(1.0), vec3(0.70, 0.67, 0.62), g);
	col *= mix(vec3(1.0), vec3(0.86, 0.80, 0.72), worn * 0.7);
	ALBEDO = col;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(nn), 0.0)).xyz);
	ROUGHNESS = mix(0.86, 0.52, worn);
	SPECULAR = 0.3;
}
