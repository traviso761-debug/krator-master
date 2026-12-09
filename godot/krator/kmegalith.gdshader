// Krator Ancient Megalith shader: dark cyclopean stone fused with oxidized bronze / verdigris circuit inlays
// and rare faint glowing trace lines. Used across Krator; concentrated in the Hill Talei upland.
// The same shader draws the megalith's metals. Weathering is read from UV (kmega_solids.emit): x the height over the ground
// in metres, y the wear 0..1, plus 2 on a fresh break, plus 4 x the inlay code (kmega_inlay.code_of). Geometry with no UV
// (precinct stones) stays unweathered and wears the spirals.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray inlay_set : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 rock_tile_m = vec2(2.6, 2.6);
uniform vec2 inlay_tile_m = vec2(4.4, 4.4);
uniform vec3 stone_tint = vec3(0.20, 0.21, 0.23);
uniform vec3 metal_bronze = vec3(0.24, 0.19, 0.11);
uniform vec3 metal_verdigris = vec3(0.05, 0.23, 0.19);
uniform float inlay_strength = 0.55;
uniform float metallic_base = 0.08;
uniform vec3 glow_col = vec3(0.18, 0.90, 0.84);
uniform float glow_strength = 0.0;
uniform float activity_duty = 0.24;
uniform float cycle_rate = 0.09;
uniform float flicker_amt = 0.36;
uniform float lunar_mode = 0.0;
uniform float lunar_phase = 0.65;
uniform sampler2D rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float has_rough = 0.0;
uniform sampler2D fresh_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 fresh_tint = vec3(0.52, 0.49, 0.44);
uniform float normal_k = 0.65;
uniform float crack_k = 1.0;
uniform float joint_k = 1.0;   // block joints: courses 1.25 m high, whatever the stone's size
uniform vec3 oxide_col = vec3(0.10, 0.26, 0.20);
uniform float oxide_amt = 0.0;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec3 v_ln;
varying vec3 v_pm;
varying flat float v_code;
varying flat float v_rest;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float megalith_activity(vec3 wp, float t) {
	vec2 cell = floor(wp.xz / 14.0);
	float r0 = hash21(cell + vec2(3.1, 7.3));
	float r1 = hash21(cell + vec2(19.7, 41.3));
	float r2 = hash21(cell + vec2(53.9, 11.1));
	if (lunar_mode > 0.5) {
		float moon_level = smoothstep(0.04, 0.96, clamp(lunar_phase, 0.0, 1.0));
		float shimmer = 0.90 + 0.10 * sin(t * 0.65 + r0 * 6.2831853 - wp.y * 0.25);
		float n_l = vnoise(vec2(t * 1.4 + r1 * 19.0, r2 * 13.0));
		return moon_level * shimmer * mix(1.0, 0.72 + 0.28 * n_l, clamp(flicker_amt, 0.0, 1.0));
	}
	float spd1 = cycle_rate * (0.55 + 0.90 * r0);
	float spd2 = cycle_rate * (0.31 + 0.77 * r1);
	float w1 = 0.5 + 0.5 * sin(t * spd1 + r0 * 6.2831853);
	float w2 = 0.5 + 0.5 * sin(t * spd2 + r1 * 6.2831853 + 1.7);
	float env = 0.62 * w1 + 0.38 * w2;
	float lo = clamp(activity_duty, 0.0, 0.92);
	float hi = clamp(lo + 0.36, lo + 0.05, 0.99);
	float macro = smoothstep(lo, hi, env);
	float n_slow = vnoise(vec2(t * 1.15 + r1 * 23.0, r0 * 37.0));
	float n_fast = vnoise(vec2(t * 8.40 + r2 * 41.0, r1 * 29.0));
	float drop = smoothstep(0.18 * flicker_amt, 0.34 * flicker_amt + 0.02, n_fast + macro * 0.45);
	float sputter = mix(1.0, (0.35 + 0.65 * n_slow) * (0.40 + 0.60 * n_fast) * drop, clamp(flicker_amt, 0.0, 1.0));
	float trace_wave = 0.86 + 0.14 * sin(t * 1.8 - wp.y * 0.45 + r0 * 6.2831853);
	return macro * sputter * trace_wave;
}

float hash13(vec3 p3) {
	p3 = fract(p3 * 0.1031);
	p3 += dot(p3, p3.zyx + 31.32);
	return fract((p3.x + p3.y) * p3.z);
}

float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash13(i), hash13(i + vec3(1, 0, 0)), f.x), mix(hash13(i + vec3(0, 1, 0)), hash13(i + vec3(1, 1, 0)), f.x), f.y),
	           mix(mix(hash13(i + vec3(0, 0, 1)), hash13(i + vec3(1, 0, 1)), f.x), mix(hash13(i + vec3(0, 1, 1)), hash13(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// how far a point is from the borders of an irregular cell net: 0 on a border
float cell_edge(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(hash13(vec3(i + g, 1.7)), hash13(vec3(i + g, 9.2)));
			float d = length(g + o - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return d2 - d1;
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_code = floor((UV.y + 0.5) / 4.0);
	v_rest = UV.y - 4.0 * v_code;
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 an = abs(ln);
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	float fresh = step(1.5, v_rest);
	float wear = clamp(v_rest - 2.0 * fresh, 0.0, 1.0);
	float above = UV.x;

	vec2 inv_r = 1.0 / max(rock_tile_m, vec2(0.1));
	vec2 uv_x = vec2(v_wp.z, -v_wp.y) * inv_r;
	vec2 uv_y = v_wp.xz * inv_r;
	vec2 uv_z = vec2(v_wp.x, -v_wp.y) * inv_r;

	vec3 rcol = (texture(rock_albedo, uv_x).rgb * bw.x
	           + texture(rock_albedo, uv_y).rgb * bw.y
	           + texture(rock_albedo, uv_z).rgb * bw.z) * stone_tint;
	if (fresh > 0.5) {
		// the raw inside of the stone, where it broke
		rcol = (texture(fresh_tex, vec2(v_wp.z, -v_wp.y) * 0.62).rgb * bw.x
		      + texture(fresh_tex, v_wp.xz * 0.62).rgb * bw.y
		      + texture(fresh_tex, vec2(v_wp.x, -v_wp.y) * 0.62).rgb * bw.z) * fresh_tint;
	}

	// which inlay this megalith wears
	float code = floor(v_code + 0.5);
	float layer = mod(code, 8.0);
	float size_i = mod(floor(code / 8.0), 3.0);
	float layout = mod(floor(code / 24.0), 3.0);
	float tone = floor(code / 72.0);
	float size = size_i < 0.5 ? 1.0 : (size_i < 1.5 ? 0.65 : 1.6);
	vec2 inv_i = 1.0 / max(inlay_tile_m * size, vec2(0.1));
	vec2 in_x = vec2(v_wp.z, -v_wp.y) * inv_i;
	vec2 in_y = v_wp.xz * inv_i;
	vec2 in_z = vec2(v_wp.x, -v_wp.y) * inv_i;
	vec2 inlay = texture(inlay_set, vec3(in_x, layer)).rg * bw.x
	           + texture(inlay_set, vec3(in_y, layer)).rg * bw.y
	           + texture(inlay_set, vec3(in_z, layer)).rg * bw.z;
	if (layout > 0.5 && abs(normalize(v_wn).y) < 0.7) {
		float cover = 1.0;
		float rim = 0.0;
		if (layout < 1.5) {
			// registers: carved bands with plain stone between, a rule along each edge
			float f = fract(above / (3.4 + 2.6 * size));
			float rule = 0.07 / (3.4 + 2.6 * size);
			cover = step(f, 0.52);
			rim = max(1.0 - step(rule, f), step(0.52, f) * step(f, 0.52 + rule));
		} else {
			// panels: some framed, the rest left plain
			float along = an.x > an.z ? v_wp.z : v_wp.x;
			vec2 cell = vec2(2.4, 3.6) * (0.6 + 0.4 * size);
			vec2 pc = vec2(along, above) / cell;
			vec2 pf = fract(pc);
			cover = step(0.45, hash13(vec3(floor(pc), an.x > an.z ? 3.0 : 8.0)));
			vec2 edge = min(pf, 1.0 - pf) * cell;
			rim = cover * (1.0 - step(0.07, min(edge.x, edge.y)));
		}
		inlay = vec2(max(inlay.r * cover, rim), inlay.g * cover);
	}

	float up = smoothstep(0.55, 0.88, normalize(v_wn).y);
	float side = 1.0 - smoothstep(0.30, 0.70, abs(normalize(v_wn).y));
	float n_big = noise3(v_wp * 0.23);
	float n_mid = noise3(v_wp * 0.80 + 17.0);
	float n_fine = noise3(v_wp * 4.5 + 5.0);

	// the inlay wears away in patches and tarnishes where it stays
	float gone = smoothstep(0.34, 0.54, 0.70 * noise3(v_wp * 0.30 + 13.0) + 0.30 * n_mid) * min(1.0, wear * 1.35);
	float metal_m = smoothstep(0.25, 0.72, inlay.r) * inlay_strength * (1.0 - gone) * (1.0 - fresh);
	float trace_m = smoothstep(0.30, 0.80, inlay.g) * (1.0 - 0.45 * gone) * (1.0 - fresh);
	float patina = vnoise(v_wp.xz * 0.35 + vec2(v_wp.y * 0.28));
	vec3 bright = tone < 0.5 ? metal_bronze : (tone < 1.5 ? vec3(0.34, 0.115, 0.055) : vec3(0.36, 0.36, 0.33));
	vec3 aged = tone < 1.5 ? metal_verdigris : vec3(0.13, 0.16, 0.19);
	vec3 mcol = mix(bright, aged, smoothstep(0.28, 0.72, patina)) * mix(1.0, 0.45 + 0.8 * n_mid, wear);

	vec3 col = rcol;
	float rough = 0.84;
	float metal = metallic_base;
	float rough_map = 1.0;
	if (has_rough > 0.5) {
		rough_map = texture(rough_tex, uv_x).r * bw.x + texture(rough_tex, uv_y).r * bw.y + texture(rough_tex, uv_z).r * bw.z;
		rough = clamp(rough_map + 0.08, 0.0, 1.0);
	}
	float keep = 1.0 - 0.7 * fresh;   // a break is younger than the faces round it

	float joint = 0.0;
	if (joint_k > 0.0 && fresh < 0.5 && abs(normalize(v_wn).y) < 0.7) {
		float course = floor(v_wp.y / 1.25);
		float along = an.x > an.z ? v_wp.z : v_wp.x;
		float bx = along / 2.8 + hash13(vec3(course, 3.0, 11.0));
		float dy = abs(fract(v_wp.y / 1.25 + 0.5) - 0.5) * 1.25;
		float dx = abs(fract(bx + 0.5) - 0.5) * 2.8;
		float px = max(fwidth(v_wp.y), 0.001);
		float half_w = max(0.028, px * 0.7);
		joint = (1.0 - smoothstep(half_w * 0.5, half_w, min(dx, dy))) * min(1.0, 0.045 / half_w) * joint_k;
		col *= 1.0 + (hash13(vec3(floor(bx), course, 7.0)) - 0.5) * 0.34 * joint_k;   // no two blocks alike
		col *= 1.0 - 0.65 * joint;
	}

	// large patches: bleached here, dark there
	col *= mix(1.0, 0.55 + 0.90 * n_big, wear * 0.85);

	// rain runs down the faces: dark streaks, and fewer pale ones
	float run = noise3(vec3(v_wp.x * 1.9, v_wp.y * 0.13, v_wp.z * 1.9));
	float dark_run = smoothstep(0.52, 0.80, run) * side * wear * keep;
	col *= 1.0 - 0.55 * dark_run;
	float pale_run = smoothstep(0.62, 0.86, noise3(vec3(v_wp.x * 2.7, v_wp.y * 0.09, v_wp.z * 2.7) + 31.0)) * side * wear * keep;
	col = mix(col, vec3(0.27, 0.26, 0.22), pale_run * (0.10 + 0.22 * n_fine));

	// the metals' own corrosion: verdigris, rust or tarnish, in blotches and runs
	float ox = clamp(smoothstep(0.46, 0.68, 0.55 * n_mid + 0.30 * n_big + 0.15 * n_fine) + 0.7 * dark_run, 0.0, 1.0) * oxide_amt * wear;
	col = mix(col, oxide_col * (0.7 + 0.6 * n_fine), ox);
	metal = mix(metal, 0.10, ox);
	rough = mix(rough, 0.90, ox);

	// lichen in rough round blotches, grey-green or ochre
	float spot = 0.55 * noise3(v_wp * 3.6 + 41.0) + 0.30 * noise3(v_wp * 11.0) + 0.15 * noise3(v_wp * 29.0);
	float colony = smoothstep(0.40, 0.66, noise3(v_wp * 0.55 + 71.0));
	float lichen = smoothstep(0.58, 0.64, spot) * colony * wear * keep;
	vec3 lcol = mix(vec3(0.21, 0.24, 0.17), vec3(0.28, 0.18, 0.05), smoothstep(0.58, 0.66, noise3(v_wp * 0.9 + 3.0)));
	col = mix(col, lcol * (0.55 + 0.9 * noise3(v_wp * 17.0)), lichen * 0.75);

	// damp earth splashed up from the ground, with growth in it
	float hb = above + (n_mid - 0.5) * 2.6;
	float damp = (1.0 - smoothstep(0.1, 2.8, hb)) * wear;
	col = mix(col, col * 0.45 + vec3(0.040, 0.028, 0.012), damp * (1.0 - 0.5 * fresh));
	float creep = damp * smoothstep(0.48, 0.70, noise3(v_wp * 2.1 + 9.0)) * (1.0 - 0.7 * fresh);
	col = mix(col, vec3(0.045, 0.085, 0.028) * (0.7 + 0.7 * n_fine), creep);

	// cracks, in the stretches that have split
	float crack = 0.0;
	if (wear * crack_k > 0.01) {
		vec2 cp = an.x > an.z && an.x > an.y ? v_wp.zy : (an.y > an.z ? v_wp.xz : v_wp.xy);
		cp += vec2(noise3(v_wp * 1.3), noise3(v_wp * 1.3 + 23.0)) * 0.50 - 0.25;
		cp += vec2(noise3(v_wp * 6.0), noise3(v_wp * 6.0 + 11.0)) * 0.20 - 0.10;
		cp += vec2(noise3(v_wp * 17.0), noise3(v_wp * 17.0 + 41.0)) * 0.07 - 0.035;
		float where_split = smoothstep(0.40, 0.56, noise3(v_wp * 0.27 + 57.0));
		float wide = 0.045 * smoothstep(0.30, 0.70, noise3(v_wp * 0.9 + 87.0)) * (0.5 + wear);
		crack = (1.0 - smoothstep(wide * 0.4, wide + 0.001, cell_edge(cp * vec2(0.55, 0.33)))) * where_split
				* smoothstep(0.004, 0.012, wide) * min(1.0, wear * 1.5) * crack_k;
		col *= 1.0 - 0.80 * crack;
	}

	// moss and blown soil on the shelves
	float moss = up * smoothstep(0.45, 0.78, vnoise(v_wp.xz * 0.9)) * (0.55 + 0.35 * wear) * (1.0 - 0.85 * fresh);
	col = mix(col, vec3(0.08, 0.13, 0.05), moss);
	col = mix(col, vec3(0.17, 0.13, 0.075), up * smoothstep(0.40, 0.72, n_mid) * 0.55 * wear);

	float covered = clamp(moss + lichen + creep, 0.0, 1.0);
	float m = metal_m * (1.0 - covered * 0.7) * (1.0 - crack) * (1.0 - joint);
	ALBEDO = mix(col, mcol, m);
	METALLIC = mix(metal * (1.0 - covered), 0.78 - 0.35 * wear, m);
	ROUGHNESS = mix(mix(rough, 0.95, max(covered, damp * 0.5)), 0.34 + 0.30 * wear, m);
	SPECULAR = mix(0.42, 0.65, m);

	if (glow_strength > 0.001) {
		float act = megalith_activity(v_wp, TIME);
		EMISSION = glow_col * trace_m * glow_strength * act * (1.0 - 0.7 * covered);
	}

	vec2 nx = (texture(rock_normal, uv_x).rg * 2.0 - 1.0);
	vec2 ny = (texture(rock_normal, uv_y).rg * 2.0 - 1.0);
	vec2 nz = (texture(rock_normal, uv_z).rg * 2.0 - 1.0);
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	// pitting
	vec3 pit = vec3(noise3(v_wp * 3.1 + 1.0), noise3(v_wp * 3.1 + 2.0), noise3(v_wp * 3.1 + 3.0)) - 0.5;
	dp_loc += pit * (0.55 * wear + 0.9 * fresh);
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * normal_k);
}
