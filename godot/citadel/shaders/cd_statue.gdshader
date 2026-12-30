shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A STATUE THAT HAS STOOD OUT OF DOORS FOR AS LONG AS ANYBODY KNOWS: its marble washed pale where the rain gets at it, a dark crust in every hollow it does not (COLOR.r: how deep in a
// hollow a place lies, tools/make_cast.py), and water running down it along the ways it is given (`wa`, `wb`: from, to, in the mesh's own metres; w the way's half width there).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.9;
uniform float mean_l = 0.45;
uniform vec3 stone = vec3(0.70, 0.665, 0.595);      // linear
uniform float own = 0.55;                      // how much one sees of the stone's own veins and stains
uniform vec3 crust = vec3(0.060, 0.054, 0.046);
uniform float dirt = 1.0;
uniform vec3 green = vec3(0.060, 0.085, 0.036);
uniform int ways = 0;
uniform vec4 wa[16];
uniform vec4 wb[16];
uniform float pace = 1.7;                      // how fast it runs, in metres a second
varying vec3 lp;
varying vec3 ln;
varying vec2 how;

float h3(ivec3 p) {
	uvec3 q = uvec3(p) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	return float(n >> 8u) / 16777215.0;
}
float vn(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	ivec3 i = ivec3(mod(f, 4096.0));
	return mix(mix(mix(h3(i), h3(i + ivec3(1, 0, 0)), t.x), mix(h3(i + ivec3(0, 1, 0)), h3(i + ivec3(1, 1, 0)), t.x), t.y),
		mix(mix(h3(i + ivec3(0, 0, 1)), h3(i + ivec3(1, 0, 1)), t.x), mix(h3(i + ivec3(0, 1, 1)), h3(i + ivec3(1, 1, 1)), t.x), t.y), t.z);
}
// the skin of the water: long ropes of it, that wander as they go down
float rope(vec3 p) {
	float s = p.y * 1.5 + TIME * pace;
	float w = vn(vec3(p.x * 13.0, s, p.z * 13.0)) + 0.5 * vn(vec3(p.x * 31.0 + 7.0, s * 2.3, p.z * 31.0));
	return w;
}

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
	how = COLOR.rg;
}

void fragment() {
	vec3 n = normalize(ln);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 q = lp / tile;
	vec3 a = texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy).rgb * w.z;
	vec3 tx = texture(nrm, q.zy).xyz * 2.0 - 1.0;
	vec3 ty = texture(nrm, q.xz).xyz * 2.0 - 1.0;
	vec3 tz = texture(nrm, q.xy).xyz * 2.0 - 1.0;
	vec3 dn = vec3(0.0, -tx.y, tx.x) * w.x + vec3(ty.x, 0.0, ty.y) * w.y + vec3(tz.x, -tz.y, 0.0) * w.z;
	float m1 = vn(lp * 1.1 + 3.0);
	float m2 = vn(lp * 5.7 + 11.0);
	float m3 = vn(lp * 23.0);
	vec3 col = stone * mix(vec3(1.0), a / mean_l, own) * (0.88 + 0.24 * m1);
	float broken = smoothstep(0.3, 0.8, how.g);
	// the crust: in the hollows, under whatever overhangs, and in long tears below it
	float deep = smoothstep(0.52, 0.98, how.r + 0.30 * (m2 - 0.5) + 0.12 * (m3 - 0.5));
	float under_ = smoothstep(0.35, -0.55, n.y + 0.4 * (m1 - 0.5));
	float tear = smoothstep(0.58, 0.80, vn(vec3(lp.x * 4.3, lp.y * 0.55, lp.z * 4.3) + 21.0));
	float dark = clamp(deep * mix(0.92, 0.55, smoothstep(0.0, 0.8, n.y)) + under_ * 0.45 * m2 + tear * 0.34, 0.0, 1.0) * dirt * (1.0 - 0.5 * broken);
	col = mix(col, crust, dark * 0.90);
	float ro = mix(0.58, 0.92, dark) + 0.10 * broken;
	dn *= mix(0.55, 1.3, max(dark, broken));
	// the water
	float d = 9.0;
	for (int i = 0; i < ways; i++) {
		vec3 e = wb[i].xyz - wa[i].xyz;
		float t = clamp(dot(lp - wa[i].xyz, e) / max(dot(e, e), 1e-6), 0.0, 1.0);
		d = min(d, length(lp - wa[i].xyz - e * t) - mix(wa[i].w, wb[i].w, t));
	}
	d += 0.10 * (m1 - 0.5) + 0.05 * (m2 - 0.5) + 0.02 * (m3 - 0.5);
	float wet = smoothstep(0.012, -0.030, d);
	float edge = smoothstep(-0.02, 0.05, d) * smoothstep(0.34, 0.05, d) * step(0.5, float(ways));
	col = mix(col, green * (0.7 + 0.8 * m3), edge * 0.62 * smoothstep(0.30, 0.65, m2 * 0.6 + m1 * 0.4));
	if (wet > 0.001) {
		col = mix(col, col * vec3(0.66, 0.64, 0.60), wet);
		const float dd = 0.012;
		float r0 = rope(lp);
		vec3 g = vec3(rope(lp + vec3(dd, 0, 0)), rope(lp + vec3(0, dd, 0)), rope(lp + vec3(0, 0, dd))) - r0;
		g -= n * dot(g, n);
		dn = mix(dn, dn * 0.25 - g / dd * 0.030, wet);
		ro = mix(ro, 0.07 + 0.10 * smoothstep(1.0, 0.6, r0), wet);
	}
	ALBEDO = col;
	ROUGHNESS = clamp(ro, 0.05, 1.0);
	SPECULAR = mix(0.42, 0.55, wet);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(n + dn * 0.6), 0.0)).xyz);
}
