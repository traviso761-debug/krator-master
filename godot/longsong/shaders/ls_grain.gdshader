shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;
// GRAIN LAID OUT TO AIR (ls_wayside.gd): a hand's breadth of barley on a cloth, raked. The rake has eleven teeth and is drawn along the cloth, a little crooked each time;
// or, where `ring` says so, round and round about one place. Every grain is drawn, as far as one can tell them apart; farther off only the furrows are.
uniform vec3 pale = vec3(0.86, 0.665, 0.345);
uniform vec3 dark = vec3(0.50, 0.325, 0.125);
uniform vec3 ring = vec3(0.0);            // x, z, 1: raked round this place
uniform vec2 along = vec2(0.0, 1.0);      // else: the way the rake went
uniform float tooth = 0.135;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 h22(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.xx + q.yz) * q.zy);
}

float furrow(vec2 p) {
	vec2 d = p - ring.xy;
	float s = dot(p, vec2(along.y, -along.x)) + 0.030 * sin(dot(p, along) * 1.9 + floor(dot(p, vec2(along.y, -along.x)) / 0.94) * 2.4);
	float r = length(d);
	float straight = 0.5 + 0.5 * cos(6.2831853 * s / tooth);
	float round_ = 0.5 + 0.5 * cos(6.2831853 * (r + 0.007 * sin(atan(d.y, d.x) * 5.0)) / 0.165);
	return mix(straight, round_, ring.z * (1.0 - smoothstep(1.52, 1.60, r)));
}

void fragment() {
	vec2 p = wp.xz;
	float px = length(fwidth(p));
	float e = max(0.006, px);
	float f = furrow(p);
	vec2 g = vec2(furrow(p + vec2(e, 0.0)) - furrow(p - vec2(e, 0.0)), furrow(p + vec2(0.0, e)) - furrow(p - vec2(0.0, e))) / (2.0 * e) * 0.0170;
	g *= 1.0 - smoothstep(0.02, 0.06, px);
	// the grains: cells 6 mm across, each lying its own way
	vec2 c = p / 0.0062;
	vec2 i = floor(c);
	float best = 9.0;
	vec2 who = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = i + vec2(float(x), float(y));
			vec2 r = h22(o);
			vec2 d = o + 0.2 + 0.6 * r - c;
			float a = r.x * 6.2831853;
			d = vec2(d.x * cos(a) - d.y * sin(a), d.x * sin(a) + d.y * cos(a)) * vec2(0.75, 1.5);
			float l = dot(d, d);
			if (l < best) {
				best = l;
				who = r;
			}
		}
	}
	float near = 1.0 - smoothstep(0.0016, 0.0060, px);
	float grain = mix(0.62, 1.0 - 0.75 * smoothstep(0.12, 0.75, best), near);
	vec3 col = mix(dark, pale, clamp(0.26 + 0.62 * f + 0.55 * (grain - 0.5), 0.0, 1.0));
	col *= mix(1.0, 0.78 + 0.44 * who.y, near);
	col *= 0.90 + 0.10 * sin(p.x * 1.7 + sin(p.y * 2.3));
	ALBEDO = col;
	ROUGHNESS = 0.62;
	SPECULAR = 0.25;
	vec3 n = normalize(vec3(-g.x + near * 0.35 * (who.x - 0.5), 1.0, -g.y + near * 0.35 * (who.y - 0.5)));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = 0.50 + 0.50 * f;
}
