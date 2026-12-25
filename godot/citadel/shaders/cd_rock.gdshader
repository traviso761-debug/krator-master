shader_type spatial;
render_mode cull_back;
// THE VALE'S SANDSTONE, AS IT LIES: beds of red and cream with ochre veins through them, nearly level, the same bed at the same height on both sides of the
// Chasm and right through whatever has been carved out of it. What lies flat gathers moss, by the water it is shingle; near a fall it is dark and wet.
// cd_z_chasm.gd cuts its ledges by the same beds (`bed_y`): keep the two alike.
uniform sampler2D band_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D band_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D top_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D top_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D low_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 7.5;
uniform vec2 water = vec2(-1000.0, 0.0);     // the stream's height at z 0, and how much it rises a metre of z
uniform vec4 fall = vec4(0.0, 0.0, 0.0, 1000.0);     // where water falls (x, z), how far round it all is wet, up to what height
uniform float moss = 1.0;
uniform float rough_k = 1.0;                 // how deep the stone's own roughness goes: 1 as it broke, 0.2 dressed, 0 polished
uniform float shine = 0.0;                   // polished
uniform float gain = 0.86;
uniform float calm = 0.0;                    // how far its beds are rubbed into one another
uniform float creased = 0.0;                 // (cloth cut in stone: UV.x is how much of the sky a place sees between its folds)
uniform float varnish = 0.62;                // how dark the rain has written on it
uniform float dust = 0.0;                    // what has settled on every slope that faces up
uniform float even = 0.88;                   // how far it is one red all through: its beds then differ in how dark they are, no longer in colour
uniform vec3 mean = vec3(0.172, 0.098, 0.074);
varying vec3 lp;
varying vec3 ln;

float h3(ivec3 p) {
	uvec3 q = uvec3(p) * uvec3(1597334673u, 3812015801u, 2798796415u);
	uint n = (q.x ^ q.y ^ q.z) * 1597334673u;
	return float(n >> 8u) / 16777215.0;
}
float vn(vec3 p) {
	vec3 f = floor(p);
	vec3 t = p - f;
	t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
	ivec3 i = ivec3(f);
	return mix(mix(mix(h3(i), h3(i + ivec3(1, 0, 0)), t.x), mix(h3(i + ivec3(0, 1, 0)), h3(i + ivec3(1, 1, 0)), t.x), t.y),
		mix(mix(h3(i + ivec3(0, 0, 1)), h3(i + ivec3(1, 0, 1)), t.x), mix(h3(i + ivec3(0, 1, 1)), h3(i + ivec3(1, 1, 1)), t.x), t.y), t.z);
}
float bed_y(vec3 p) { return p.y + 0.45 * sin(p.z * 0.045 + 0.6) + 0.25 * sin(p.x * 0.11); }

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
}

void fragment() {
	vec3 n = normalize(ln);
	float m1 = vn(lp * vec3(0.12, 0.06, 0.12));
	float m2 = vn(lp * 0.85 + 5.0);
	float m3 = vn(lp * 3.1 + 11.0);
	float yy = -bed_y(lp) / tile;
	// two layings of the same beds, so that it does not come round again every few metres
	float k = smoothstep(0.38, 0.62, vn(vec3((lp.x + lp.z) * 0.09, lp.y * 0.03, 2.0)));
	vec2 ux = vec2(lp.z / tile, yy);
	vec2 uz = vec2(lp.x / tile, yy);
	vec2 o = vec2(0.43, 0.0);
	float b = clamp((abs(n.x) - abs(n.z)) * 2.4 + 0.5, 0.0, 1.0);
	vec3 a = mix(mix(texture(band_a, uz).rgb, texture(band_a, uz * vec2(0.81, 1.0) + o).rgb, k), mix(texture(band_a, ux).rgb, texture(band_a, ux * vec2(0.81, 1.0) + o).rgb, k), b);
	vec3 tx = texture(band_n, ux * 1.0).xyz * 2.0 - 1.0;
	vec3 tz = texture(band_n, uz * 1.0).xyz * 2.0 - 1.0;
	vec3 fx = texture(band_n, ux * 5.3 + 0.17).xyz * 2.0 - 1.0;
	vec3 fz = texture(band_n, uz * 5.3 + 0.17).xyz * 2.0 - 1.0;
	tx.xy = tx.xy * 0.9 + fx.xy * 0.55;
	tz.xy = tz.xy * 0.9 + fz.xy * 0.55;
	vec3 dn = mix(vec3(tz.x, -tz.y, 0.0), vec3(0.0, -tx.y, tx.x), b) * rough_k;
	float lie = smoothstep(0.62, 0.86, abs(n.y));      // (seen from over it or from under it the beds are not lines but maps)
	vec2 uy = lp.xz / tile + 0.35 * vec2(m1, m2);
	a = mix(a, texture(band_a, uy).rgb, lie);
	vec3 ty = texture(band_n, uy).xyz * 2.0 - 1.0;
	dn = mix(dn, vec3(ty.x, 0.0, -ty.y) * rough_k * 0.7, lie);
	a = mix(a, mean * (0.72 + 0.90 * dot(a, vec3(0.30, 0.60, 0.10))), even);
	a = mix(a, mean * 1.15, calm);
	a = pow(a, vec3(1.10, 1.22, 1.30)) * gain * (0.82 + 0.36 * m1) * (0.90 + 0.20 * m3);
	// what the rain has written down it: black varnish, white where lime has run
	float st = vn(vec3((lp.x + lp.z) * 1.15, lp.y * 0.10, 3.0)) * 0.65 + 0.35 * vn(vec3((lp.x + lp.z) * 3.7, lp.y * 0.16, 9.0));
	a = mix(a, a * vec3(0.30, 0.26, 0.27), smoothstep(mix(0.60, 0.50, creased), mix(0.80, 0.72, creased), st) * varnish * (1.0 - shine) * (1.0 - lie));
	a = mix(a, vec3(0.200, 0.172, 0.140) * (0.80 + 0.40 * m3), dust * smoothstep(0.05, 0.62, n.y + (m2 - 0.5) * 0.5));
	float open_ = mix(1.0, clamp(UV.x, 0.0, 1.0), creased);
	a *= mix(0.42, 1.0, open_);
	float ro = mix(0.90, 0.34, shine);
	// flat: moss; by the water: stones
	float flat_ = smoothstep(0.52, 0.80, n.y + (m2 - 0.5) * 0.36);
	float over = lp.y - (water.x + water.y * lp.z);
	float damp = smoothstep(2.6, 0.5, over + (m2 - 0.5) * 1.6);
	float wet = smoothstep(1.05, 0.10, over + (m2 - 0.5) * 0.8);
	if (fall.z > 0.0) {
		float r = length(lp.xz - fall.xy) + (m1 - 0.5) * 5.0 + max(lp.y - fall.w, 0.0) * 1.5;
		wet = max(wet, smoothstep(fall.z, fall.z * 0.45, r));
		damp = max(damp, smoothstep(fall.z * 1.7, fall.z * 0.8, r));
	}
	vec3 ta = texture(top_a, lp.xz / 2.2).rgb;
	vec3 tn = texture(top_n, lp.xz / 2.2).xyz * 2.0 - 1.0;
	float gr = moss * max(flat_, smoothstep(0.50, 0.74, m2 * 0.6 + m1 * 0.4) * damp * smoothstep(-0.35, 0.25, n.y) * 0.85);
	vec3 mc = ta * mix(vec3(0.72, 0.62, 0.70), vec3(0.95, 0.90, 0.80), m1);
	a = mix(a, mc, gr);
	dn = mix(dn, vec3(tn.x, 0.0, -tn.y) * 0.8, gr);
	ro = mix(ro, 0.96, gr);
	vec3 la = texture(low_a, lp.xz / 1.5).rgb;
	la = mix(la * vec3(0.62, 0.42, 0.33), la * vec3(0.72, 0.66, 0.58), m3);
	float lo = smoothstep(0.75, 0.30, over + (m2 - 0.5) * 0.7) * smoothstep(0.45, 0.70, n.y);
	a = mix(a, la, lo);
	ro = mix(ro, 0.80, lo);
	a *= mix(1.0, 0.46, wet);
	ro = mix(ro, 0.16 + 0.12 * m3, wet * (1.0 - gr * 0.6));
	ALBEDO = a;
	AO = open_;
	AO_LIGHT_AFFECT = 0.35;
	ROUGHNESS = ro;
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(n + dn), 0.0)).xyz);
}
