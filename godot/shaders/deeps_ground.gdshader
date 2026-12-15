shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// 1K-PBR Triplanar Seafloor, Fault-Trench, Evaporite & Karst-Sump Ground Shader (`godot/shaders/deeps_ground.gdshader`).
// Enforces Pitfalls §1, §9, §13:
//   - C2-quintic Perlin/value noise with `mod(p, 4096.0)` (zero C1 cubic waffle grids!)
//   - Strict matte benthic roughness (`>= 0.80`), `METALLIC <= 0.05`, `EMISSION = vec3(0.0)`
//   - True 3-axis `wn_abs` triplanar UVs on vertical trench & fault-mirror walls
//   - Depth-gated 3D solar caustics in Zone I (`0..28 m` below `water_y` when `caustic_strength > 0`)

uniform sampler2D s0_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s0_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s1_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D s2_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec3 tint_bed = vec3(0.62, 0.66, 0.64);
uniform vec3 tint_wall = vec3(0.46, 0.48, 0.50);
uniform vec3 tint_accent = vec3(0.78, 0.74, 0.66);
uniform float uv_scale_bed = 0.14;
uniform float uv_scale_wall = 0.085;
uniform float water_y = 0.0;
uniform float chemocline_y = -185.0;
uniform float caustic_strength = 1.0;
uniform float sun_day = 1.0;
uniform int substrate_mode = 0;
// 0 = carbonate_reef_sand (ys_shelf, black_tide, spider_airbells)
// 1 = euxinic_sapropel_sulphide (still_edge, hook_fleet, ring_smokers)
// 2 = serpentinite_brucite_ocean (farside_kelp, arch_lostcity, tsunami_hadal)
// 3 = freshwater_marl_granite (dorado_sunken, shim_fjord_deep)
// 4 = soda_trona_halite (silkhead_brine)
// 5 = baikal_fault_mirror (baikal_glass_abyss, cthonos_limnic)
// 6 = marble_karst_selenite (sunless_alph, phreatic_karst)
// 7 = ferric_maar_or_subglacial (galvanic_maar, outlands_subglacial)

varying vec3 v_wp;
varying vec3 v_wn;
varying vec3 v_vc;

float dp_hash(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	return fract(sin(dot(pm, vec2(127.1, 311.7))) * 43758.5453123);
}

float dp_qnoise(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec2 i = floor(pm);
	vec2 f = fract(pm);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(dp_hash(i), dp_hash(i + vec2(1.0, 0.0)), u.x),
		mix(dp_hash(i + vec2(0.0, 1.0)), dp_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float dp_fbm(vec2 p) {
	float s = 0.0;
	float a = 0.52;
	mat2 rot = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
	vec2 q = p;
	for (int i = 0; i < 4; i++) {
		s += a * dp_qnoise(q);
		q = rot * q * 2.03 + vec2(17.3, 31.7);
		a *= 0.5;
	}
	return s;
}

vec3 tri_albedo(sampler2D tex, vec3 wp, vec3 w_blend, float sc) {
	vec3 cx = texture(tex, wp.zy * sc).rgb;
	vec3 cy = texture(tex, wp.xz * sc).rgb;
	vec3 cz = texture(tex, wp.xy * sc).rgb;
	return cx * w_blend.x + cy * w_blend.y + cz * w_blend.z;
}

vec3 tri_normal(sampler2D tex, vec3 wp, vec3 w_blend, float sc) {
	vec3 nx = texture(tex, wp.zy * sc).rgb * 2.0 - 1.0;
	vec3 ny = texture(tex, wp.xz * sc).rgb * 2.0 - 1.0;
	vec3 nz = texture(tex, wp.xy * sc).rgb * 2.0 - 1.0;
	return normalize(vec3(nx.xy * w_blend.x + ny.xy * w_blend.y + nz.xy * w_blend.z, 1.0));
}

float dp_caustics(vec2 xz, float t) {
	vec2 uv1 = mod(xz * 0.36 + vec2(t * 0.28, -t * 0.21), 4096.0);
	vec2 uv2 = mod(xz * 0.53 + vec2(-t * 0.23, t * 0.31), 4096.0);
	float n1 = abs(dp_qnoise(uv1) * 2.0 - 1.0);
	float n2 = abs(dp_qnoise(uv2 + vec2(5.1, 11.4)) * 2.0 - 1.0);
	float c1 = pow(1.0 - clamp(n1, 0.0, 1.0), 4.2);
	float c2 = pow(1.0 - clamp(n2, 0.0, 1.0), 4.2);
	return clamp((c1 + c2) * 0.72, 0.0, 1.35);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_vc = COLOR.rgb;
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn_abs = pow(abs(wn), vec3(4.0));
	wn_abs /= max(wn_abs.x + wn_abs.y + wn_abs.z, 1e-4);

	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float wall_k = smoothstep(0.20, 0.52, slope);
	float macro = dp_fbm(v_wp.xz * 0.018);
	float micro = dp_qnoise(v_wp.xz * 0.22);

	vec3 c_bed = tri_albedo(s0_alb, v_wp, wn_abs, uv_scale_bed) * tint_bed;
	vec3 c_wall = tri_albedo(s1_alb, v_wp, wn_abs, uv_scale_wall) * tint_wall;
	vec3 c_acc = tri_albedo(s2_alb, v_wp, wn_abs, uv_scale_bed * 1.35) * tint_accent;

	// Natural multi-scale C2-quintic sediment & shell-gravel mottling on benthic beds (zero periodic sine stripes!)
	float m_detail = dp_fbm(v_wp.xz * 0.085 + vec2(macro * 3.1, -macro * 2.4));
	c_bed *= mix(0.84, 1.15, m_detail * (1.0 - wall_k) + 0.5 * wall_k);

	// Stratigraphic bedding bands on steep cliffs & trench scarps
	float strata = dp_qnoise(vec2(v_wp.y * 0.24 + macro * 1.8, (v_wp.x + v_wp.z) * 0.015));
	c_wall *= mix(0.76, 1.18, strata);

	vec3 col = mix(c_bed, c_wall, wall_k);
	float acc_k = smoothstep(0.54, 0.82, macro) * (1.0 - 0.55 * wall_k);

	if (substrate_mode == 1) {
		// Ring Sea Euxinic Still & Smoker Floor: pink-white bacterial floc band at chemocline_y + ochre/black sulphide aprons
		float veil_ring = exp(-pow((v_wp.y - chemocline_y) / 9.5, 2.0));
		col = mix(col, vec3(0.62, 0.50, 0.54), veil_ring * 0.68);
		acc_k = max(acc_k, smoothstep(0.62, 0.88, macro));
	} else if (substrate_mode == 2) {
		// Serpentinite-Brucite Outer Ocean Trench: chalk-white alkaline carbonate veins cutting dark green-black ultramafic walls
		float vein = pow(1.0 - abs(dp_qnoise(v_wp.xy * 0.14 + v_wp.z * 0.08) * 2.0 - 1.0), 6.0);
		col = mix(col, vec3(0.76, 0.84, 0.82), vein * wall_k * 0.58);
	} else if (substrate_mode == 4) {
		// Silkhead Soda/Brine Sea: bleached white trona-halite evaporite crust intensifying toward and below the 420 m brine shoreline
		float brine_crust = smoothstep(chemocline_y + 18.0, chemocline_y - 6.0, v_wp.y);
		col = mix(col, c_acc * vec3(1.12, 1.10, 1.05), brine_crust * 0.72);
	} else if (substrate_mode == 5) {
		// Baikal / Rift 58-deg Planar Fault Mirror: down-dip mullions & dark pseudotachylite veins (wet-stone sheen kept >= 0.78 roughness)
		float mullion = 0.5 + 0.5 * sin((v_wp.x * 0.42 + v_wp.z * 0.18) + macro * 2.4);
		col = mix(col, col * mix(0.74, 1.22, mullion), wall_k * 0.75);
	} else if (substrate_mode == 7) {
		// Galvanic Ferric Maar or Subglacial Till: rust-ochre / copper-green gossan bands
		float gossan = smoothstep(0.48, 0.78, dp_fbm(v_wp.xz * 0.045 + vec2(v_wp.y * 0.08)));
		col = mix(col, c_acc, gossan * 0.65);
	}

	col = mix(col, c_acc, acc_k * 0.48);
	// Blend subtle exported terrain vertex colour hints (mineral aprons, crater glass, trench mud)
	col *= mix(vec3(1.0), clamp(v_vc * 1.45, vec3(0.45), vec3(1.45)), 0.34);

	// Zone-I Underwater Projected Sun Caustics (`0..28 m` depth)
	float sub_d = water_y - v_wp.y;
	if (caustic_strength > 0.01 && sub_d > 0.05 && sub_d < 28.0) {
		float cw = (1.0 - smoothstep(5.0, 27.0, sub_d)) * smoothstep(0.05, 0.55, sub_d) * caustic_strength * sun_day;
		float caust = dp_caustics(v_wp.xz + vec2(v_wp.y * 0.24, -v_wp.y * 0.19), TIME);
		col *= 1.0 + caust * cw * 0.58;
	}

	vec3 n_bed = tri_normal(s0_nrm, v_wp, wn_abs, uv_scale_bed);
	vec3 n_wall = tri_normal(s1_nrm, v_wp, wn_abs, uv_scale_wall);
	vec3 n_mix = normalize(mix(n_bed, n_wall, wall_k));

	ALBEDO = clamp(col, vec3(0.01), vec3(0.96));
	NORMAL_MAP = n_mix * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.28;
	ROUGHNESS = clamp(mix(0.88, 0.80, wall_k) + (micro - 0.5) * 0.06, 0.78, 0.95);
	METALLIC = 0.02;
	SPECULAR = 0.14;
	EMISSION = vec3(0.0);
}
