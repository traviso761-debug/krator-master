// Hill Talei whitewashed drystone with asymmetric hand-painted pre-Indo-European & Megalith-inspired linear murals.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray mural_array : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mural_layers = 8.0;
uniform sampler2DArray hero_array : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float hero_layers = 4.0;

uniform vec2 tile_m = vec2(2.0, 2.0);
uniform vec2 pattern_tile_m = vec2(5.2, 5.0);
uniform vec3 wash_col = vec3(0.85, 0.82, 0.76);
uniform vec3 stone_tint = vec3(0.76, 0.74, 0.72);
uniform vec3 paint_col = vec3(0.02, 0.34, 0.31);
uniform vec3 third_col = vec3(0.68, 0.38, 0.045);
uniform vec3 accent_col = vec3(0.028, 0.033, 0.040);
uniform float paint_strength = 0.96;
uniform float normal_scale = 0.55;
uniform float macro_var = 0.08;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec3 v_wn;
varying vec2 v_ioff;
varying vec2 v_hero_uv;
varying vec2 v_code;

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

vec3 sample_mural(vec2 puv, vec2 region_seed, vec2 gx, vec2 gy) {
	vec2 tid = floor(puv);
	float layer = floor(hash21(tid + region_seed) * max(mural_layers, 1.0));
	layer = clamp(layer, 0.0, max(mural_layers - 1.0, 0.0));
	float flip = step(0.5, hash21(tid + region_seed + vec2(17.3, 9.1)));
	vec2 fuv = fract(puv);
	fuv.x = mix(fuv.x, 1.0 - fuv.x, flip);
	return textureGrad(mural_array, vec3(fuv, layer), gx, gy).rgb;
}

// Perimeter-wrapped mural (HtArch._make_mural_uv_fn): the tile column index is taken modulo the building's n columns, so the
// mural runs unbroken round all four walls and every corner (the u coordinate itself never wraps: its derivatives stay smooth)
vec3 sample_mural_wrap(vec2 puv, float n_cols, vec2 region_seed, vec2 gx, vec2 gy) {
	vec2 tid = vec2(mod(floor(puv.x), n_cols), floor(puv.y));
	float layer = floor(hash21(tid + region_seed) * max(mural_layers, 1.0));
	layer = clamp(layer, 0.0, max(mural_layers - 1.0, 0.0));
	float flip = step(0.5, hash21(tid + region_seed + vec2(17.3, 9.1)));
	vec2 fuv = fract(puv);
	fuv.x = mix(fuv.x, 1.0 - fuv.x, flip);
	return textureGrad(mural_array, vec3(fuv, layer), gx, gy).rgb;
}

vec4 sample_hero(vec2 h_local, vec2 h_dx, vec2 h_dy, vec2 seed2) {
	vec2 huv = h_local * 0.21875 + vec2(0.5);
	float h_layer = floor(hash21(seed2) * max(hero_layers, 1.0));
	h_layer = clamp(h_layer, 0.0, max(hero_layers - 1.0, 0.0));
	vec4 h_sample = textureGrad(hero_array, vec3(huv, h_layer), h_dx * 0.21875, h_dy * 0.21875);
	float in_box = step(0.008, huv.x) * step(huv.x, 0.992) * step(0.008, huv.y) * step(huv.y, 0.992);
	return h_sample * in_box;
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_ioff = vec2(dot(MODEL_MATRIX[3].xz, vec2(0.618, 0.382)), dot(MODEL_MATRIX[3].xz, vec2(0.382, 0.854)));
	v_hero_uv = UV;
	v_code = UV2;
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 an = abs(ln);
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	vec2 uv_x = vec2(v_pm.z + v_ioff.x, -v_wp.y) * inv_t;
	vec2 uv_y = (v_pm.xz + v_ioff) * inv_t;
	vec2 uv_z = vec2(v_pm.x + v_ioff.y, -v_wp.y) * inv_t;

	vec3 stone = (texture(albedo_tex, uv_x).rgb * bw.x
	            + texture(albedo_tex, uv_y).rgb * bw.y
	            + texture(albedo_tex, uv_z).rgb * bw.z) * stone_tint;
	float rgh = texture(rough_tex, uv_x).r * bw.x
	          + texture(rough_tex, uv_y).r * bw.y
	          + texture(rough_tex, uv_z).r * bw.z;

	// Warm lime-whitewash over coursed rubble masonry (subtler mortar shadow + lime trowel mottle)
	float dlum = dot(stone, vec3(0.299, 0.587, 0.114));
	float mottle = 0.94 + 0.10 * vnoise(v_wp.xz * 0.65 + vec2(v_wp.y * 0.55));
	float mac = 1.0 + (vnoise(v_wp.xz * 0.22 + vec2(v_wp.y * 0.19)) - 0.5) * (macro_var * 2.0);
	float crevice = smoothstep(0.06, 0.24, dlum);
	vec3 plaster = wash_col * mix(0.84, 1.04, smoothstep(0.06, 0.78, dlum)) * mottle * mac;
	plaster = mix(stone * 1.15, plaster, mix(0.55, 0.98, crevice));

	// Two mural coordinates, both computed outside any branch (their screen derivatives must be uniform across a pixel quad):
	//  * the perimeter mural (HtArch._make_mural_uv_fn): UV = (u, v), UV2 = (n + 64 seed, hcode), with u the tile column
	//    measured round the building (continuous over every corner), n the columns round it, v the height in tiles above
	//    the floor and hcode the hero roundels' centre height (1/32 tile); UV2 is flat over a building, UV stays small;
	//  * the fallback wall-tangent planar projection for painted faces drawn without one (UV = 0)
	vec2 n2 = length(v_wn.xz) > 0.01 ? normalize(v_wn.xz) : vec2(1.0, 0.0);
	vec2 t2 = vec2(-n2.y, n2.x);
	vec2 wall_seed = vec2(floor(dot(v_wp.xz, n2) * 0.5 + 0.5), floor(atan(n2.y, n2.x) * 3.0));
	vec2 puv_w = vec2(dot(v_wp.xz, t2), -v_wp.y) / max(pattern_tile_m, vec2(0.1));
	float hi = floor(v_code.x + 0.5);
	float u = v_hero_uv.x;
	float n_cols = max(mod(hi, 64.0), 1.0);
	float bseed = floor(hi / 64.0);
	float hc = floor(v_code.y + 0.5);
	float v = v_hero_uv.y;
	vec2 puv_p = vec2(u, -v);
	float hy = hc / 32.0;
	float hr = clamp(hy * 0.8, 0.10, 0.75);
	vec2 g_h = vec2(u, v) / hr;
	vec2 dpw_x = dFdx(puv_w);
	vec2 dpw_y = dFdy(puv_w);
	vec2 dpp_x = dFdx(puv_p);
	vec2 dpp_y = dFdy(puv_p);
	vec2 dgh_x = dFdx(g_h);
	vec2 dgh_y = dFdy(g_h);
	vec3 pat;
	if (v_code.x > 0.5) {
		vec2 bs = vec2(bseed * 13.7 + 3.1, bseed * 5.3 + 7.7);
		pat = sample_mural_wrap(puv_p, n_cols, bs, dpp_x, dpp_y);
		if (hc > 0.5) {
			// the hero Megalith roundels, H of them evenly round the walls: free to fall across a corner like the rest
			float H = clamp(floor(n_cols / 3.0 + 0.5), 1.0, 6.0);
			float per = n_cols / H;
			float q = u / per - 0.5;
			float j = floor(q + 0.5);
			vec2 h_local = vec2((q - j) * per, v - hy) / hr;
			vec4 h_s = sample_hero(h_local, dgh_x, dgh_y, vec2(mod(j, H) * 7.1 + bseed * 3.3 + 19.3, 41.7));
			pat = max(pat * (1.0 - h_s.a), h_s.rgb);
		}
	} else if (v_hero_uv.x > 0.5) {
		// PLAIN_UV (HtArch): an inner face of a painted building, bare limewash: no mural inside the Ausari houses
		pat = vec3(0.0);
	} else {
		pat = sample_mural(puv_w, wall_seed + vec2(3.1, 7.7), dpw_x, dpw_y);
	}

	vec3 wwn = abs(normalize(v_wn));
	float c_mask = smoothstep(0.16, 0.54, pat.r);
	float t_mask = smoothstep(0.16, 0.54, pat.g);
	float d_mask = smoothstep(0.16, 0.54, pat.b);
	float halo_m = smoothstep(0.02, 0.28, max(pat.r, max(pat.g, pat.b)));
	float wall_only = 1.0 - smoothstep(0.35, 0.65, wwn.y);
	float mortar_break = smoothstep(0.02, 0.11, dlum);
	float weather = mix(0.88, 1.0, vnoise(v_wp.xz * 0.50 + vec2(v_wp.y * 0.40)));
	float ink_c = clamp(c_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);
	float ink_t = clamp(t_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);
	float ink_d = clamp(d_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);

	vec3 soft_wash = mix(plaster, mix(plaster, paint_col, 0.14), halo_m * wall_only * 0.36);
	vec3 painted = mix(soft_wash, paint_col * mix(0.86, 1.08, dlum), ink_c);
	painted = mix(painted, third_col * mix(0.86, 1.08, dlum), ink_t);
	ALBEDO = mix(painted, accent_col * mix(0.85, 1.05, dlum), ink_d);
	METALLIC = 0.0;
	SPECULAR = 0.35;
	ROUGHNESS = clamp(mix(0.88, 0.78, max(max(ink_c, ink_t), ink_d)) + (rgh - 0.5) * 0.12, 0.12, 0.98);

	vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
	vec2 ny = (texture(normal_tex, uv_y).rg * 2.0 - 1.0) * normal_scale;
	vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * 0.42);
}
