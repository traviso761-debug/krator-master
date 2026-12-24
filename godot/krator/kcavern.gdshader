// Shared KCAVERN surface shader (godot/krator/kcavern.gd).
// Reads KCAVERN Surface-Nets baked vertex attributes:
//   COLOR   = (occ, is_ground, hue, mat_id / 8.0)
//   CUSTOM0 = (lining, breakdown, rare, crust)
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;

uniform vec3 skylight_hole = vec3(0.0, 0.0, 0.0);
uniform vec4 open_well = vec4(140.0, 2758.7, -152.0, 8.0);
uniform int open_well_count = 0;
uniform vec4 open_wells[8];
uniform float local_space = 0.0;
uniform float ambient_min = 0.032;
uniform float lichen_twilight = 0.0;
uniform vec4 lava_glow = vec4(0.0, -1e6, 0.0, 0.0);
uniform float suppress_fog = 0.0;
uniform vec3 sun_dir = vec3(0.4, 0.8, 0.3);
uniform vec3 sun_col = vec3(1.0, 0.96, 0.90);
uniform vec3 sky_col = vec3(0.50, 0.56, 0.65);
uniform vec3 eye_pos = vec3(0.0, 0.0, 0.0);
uniform float headlamp = 0.0;
uniform int lamp_count = 0;
uniform vec3 lamps[12];
uniform float datum_shift_m = 235.83;
uniform sampler2D rock_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float has_rock_tex = 0.0;

varying vec3 v_w;
varying vec3 v_loc;
varying vec3 v_n;
varying vec4 v_c;
varying vec4 v_wgt;

void vertex() {
	v_loc = VERTEX;
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_c = COLOR;
	v_wgt = CUSTOM0;
}

float hsh3(vec3 p) {
	uint h = uint(int(p.x) * 73856093) ^ uint(int(p.y) * 19349663) ^ uint(int(p.z) * 83492791);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}

float vn3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = p - i;
	vec3 u = f * f * (3.0 - 2.0 * f);
	float a = hsh3(i);
	float b = hsh3(i + vec3(1.0, 0.0, 0.0));
	float c = hsh3(i + vec3(0.0, 1.0, 0.0));
	float d = hsh3(i + vec3(1.0, 1.0, 0.0));
	float e = hsh3(i + vec3(0.0, 0.0, 1.0));
	float g = hsh3(i + vec3(1.0, 0.0, 1.0));
	float k = hsh3(i + vec3(0.0, 1.0, 1.0));
	float m = hsh3(i + vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(a, b, u.x), mix(c, d, u.x), u.y), mix(mix(e, g, u.x), mix(k, m, u.x), u.y), u.z);
}

vec3 triplanar_rock(vec3 w, vec3 n) {
	vec3 an = abs(n);
	vec3 bw = an / max(an.x + an.y + an.z, 1e-4);
	float s = 0.22;
	vec3 tx = texture(rock_tex, w.zy * s).rgb;
	vec3 ty = texture(rock_tex, w.xz * s).rgb;
	vec3 tz = texture(rock_tex, w.xy * s).rgb;
	return tx * bw.x + ty * bw.y + tz * bw.z;
}

void fragment() {
	// Evaluate coordinates in model-local space when local_space > 0.5 (immune to floating-origin rebases)
	vec3 pw = local_space > 0.5 ? v_loc : v_w;
	// Seam contract (89zt line 149): discard cavern rim ground outside hole_r + 1.35 m so near ground meets it cleanly.
	if (v_c.g > 0.5 && skylight_hole.z > 0.0 && length(pw.xz - skylight_hole.xy) >= skylight_hole.z + 1.35) {
		discard;
	}

	vec3 n = normalize(v_n);
	float gnd = clamp(v_c.g, 0.0, 1.0);
	float occ = mix(0.45, 1.0, clamp(v_c.r, 0.0, 1.0));
	float lining = clamp(v_wgt.x, 0.0, 1.0);
	float brk = clamp(v_wgt.y, 0.0, 1.0);
	float rare = clamp(v_wgt.z, 0.0, 1.0);
	// Soft per-fragment carbonate seepage mottling (avoids iso-contour rings and vertex aliasing)
	float drip_f = vn3(vec3(pw.x * 0.38, pw.y * 0.06, pw.z * 0.38)) * 0.65
		+ vn3(vec3(pw.x * 1.15, pw.y * 0.18, pw.z * 1.15)) * 0.35;
	float drip = smoothstep(0.56, 0.86, drip_f) * mix(0.35, 1.0, 1.0 - abs(n.y)) * smoothstep(0.45, -0.25, n.y) * 0.20;

	float grain = vn3(pw * 0.45) * 0.6 + vn3(pw * 1.9) * 0.4;
	vec3 tex_mod = vec3(0.84 + 0.32 * grain);
	if (has_rock_tex > 0.5) {
		float rt_scale = suppress_fog > 0.5 ? 1.75 : 1.0;
		vec3 rt = triplanar_rock(pw * rt_scale, n);
		float rlum = max(dot(rt, vec3(0.299, 0.587, 0.114)), 0.05);
		float rt_mix = suppress_fog > 0.5 ? 0.80 : 0.65;
		float rt_gain = suppress_fog > 0.5 ? 0.96 : 0.92;
		tex_mod = mix(tex_mod, rt / rlum * rt_gain, rt_mix);
	}

	// Station 7 dipping column (yy = y - datum_shift_m - 0.055 * x; C0 = 2480 - 18.5 = 2461.5)
	float yy = pw.y - datum_shift_m - 0.055 * pw.x;
	float c0 = 2461.5;
	float w_basalt = smoothstep(c0 + 22.0, c0 + 25.0, yy);
	float w_paleosol = smoothstep(c0 - 0.4, c0 + 0.5, yy) * (1.0 - smoothstep(c0 + 1.3, c0 + 2.2, yy));
	float w_tuff = smoothstep(c0 + 1.2, c0 + 2.4, yy) * (1.0 - w_basalt);

	vec3 c_carb = vec3(0.36, 0.33, 0.29);
	vec3 c_paleo = vec3(0.28, 0.095, 0.048);
	vec3 c_tuff = vec3(0.20, 0.16, 0.125);
	vec3 c_bas = vec3(0.068, 0.065, 0.072);

	vec3 base = c_carb;
	base = mix(base, c_tuff, w_tuff);
	base = mix(base, c_paleo, w_paleosol);
	base = mix(base, c_bas, w_basalt);

	// Lava-tube zones: glazed dark lining on lower walls, oxidised iron breakdown above ledge, rare ochre/copper stain
	base = mix(base, vec3(0.042, 0.042, 0.048), lining * 0.72 * (1.0 - gnd));
	base = mix(base, vec3(0.145, 0.088, 0.062), brk * 0.55 * w_basalt * (1.0 - gnd));
	vec3 rare_col = mix(vec3(0.26, 0.14, 0.06), vec3(0.08, 0.19, 0.16), v_c.b);
	base = mix(base, rare_col, rare * 0.42 * (1.0 - gnd));
	base = mix(base, vec3(0.44, 0.40, 0.34), drip * (1.0 - gnd));

	// Well rim ground: trodden expedition earth + moss
	vec3 rim_earth = mix(vec3(0.11, 0.088, 0.056), vec3(0.08, 0.13, 0.045), smoothstep(0.65, 0.95, n.y) * grain);
	base = mix(base, rim_earth, gnd);
	base *= tex_mod;

	// Underground light rig (lanterns + skylight/portal solid angles + sunbeam + lava sump + headlamp)
	vec3 cave_l = vec3(ambient_min, ambient_min * 0.94, ambient_min * 1.06);
	int nl = min(lamp_count, 12);
	for (int i = 0; i < nl; i++) {
		vec3 dvec = lamps[i] - pw;
		float d = length(dvec);
		vec3 ld = dvec / max(d, 0.01);
		float att = 85.0 / (d * d + 24.0);
		cave_l += vec3(1.0, 0.68, 0.34) * max(dot(n, ld) * 0.75 + 0.25, 0.0) * att;
	}
	float d_open_min = 1e9;
	if (open_well_count > 0) {
		int nw = min(open_well_count, 8);
		for (int k = 0; k < nw; k++) {
			vec4 ow_k = open_wells[k];
			vec3 ow = ow_k.xyz - pw;
			float d = length(ow);
			d_open_min = min(d_open_min, d);
			float r = ow_k.w;
			vec3 od = ow / max(d, 0.01);
			float solid_a = (r * r) / (d * d + r * r);
			cave_l += sky_col * max(dot(n, od) * 0.8 + 0.2, 0.0) * solid_a * 6.5;
		}
	} else {
		vec3 ow = open_well.xyz - pw;
		float d = length(ow);
		d_open_min = d;
		float r = open_well.w;
		vec3 od = ow / max(d, 0.01);
		float solid_a = (r * r) / (d * d + r * r);
		cave_l += sky_col * max(dot(n, od) * 0.8 + 0.2, 0.0) * solid_a * 6.5;
	}
	if (sun_dir.y > 0.05 && (open_well_count == 0 || skylight_hole.z > 0.0)) {
		float t = (open_well.y - pw.y) / max(sun_dir.y, 0.05);
		vec2 hit_xz = pw.xz + sun_dir.xz * t - open_well.xz;
		float lit = (1.0 - smoothstep(open_well.w * 0.82, open_well.w * 1.05, length(hit_xz))) * step(0.0, t);
		cave_l += sun_col * max(dot(n, sun_dir), 0.0) * lit * 2.2;
	}
	if (lava_glow.w > 0.01) {
		vec3 lv = lava_glow.xyz - pw;
		float dl = length(lv);
		vec3 ld2 = lv / max(dl, 0.01);
		cave_l += vec3(1.0, 0.34, 0.07) * lava_glow.w * (0.25 + 0.75 * max(dot(n, ld2), 0.0)) * 5200.0 / (dl * dl + 900.0);
	}
	if (lichen_twilight > 0.01) {
		float tw = (1.0 - smoothstep(12.0, 65.0, d_open_min)) * lichen_twilight * (1.0 - gnd);
		float l_noise = vn3(pw * 0.65) * 0.6 + vn3(pw * 2.3) * 0.4;
		float l_patch = smoothstep(0.42, 0.78, l_noise) * smoothstep(0.25, 0.85, v_wgt.w + 0.35 * v_wgt.x);
		vec3 lich_col = mix(vec3(0.24, 0.19, 0.06), vec3(0.09, 0.17, 0.14), clamp(v_c.b * 1.6, 0.0, 1.0)) * tex_mod;
		base = mix(base, lich_col, clamp(l_patch * 0.65, 0.0, 0.65) * tw);
	}
	if (headlamp > 0.5) {
		vec3 ev = eye_pos - v_w;
		float de = length(ev);
		vec3 ed = ev / max(de, 0.01);
		cave_l += vec3(0.95, 0.94, 1.0) * max(dot(n, ed), 0.0) * 65.0 / (de * de + 28.0);
	}

	ALBEDO = suppress_fog > 0.5 ? (base * gnd) : (base * mix(occ, 1.0, gnd));
	ROUGHNESS = mix(0.88, 0.46, lining * (1.0 - gnd));
	SPECULAR = mix(0.32, 0.68, lining * (1.0 - gnd));
	EMISSION = base * cave_l * occ * (1.0 - gnd);
	if (suppress_fog > 0.5) {
		FOG = vec4(0.0);
	}
}
