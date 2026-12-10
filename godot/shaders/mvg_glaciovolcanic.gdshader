// Glaciovolcanic Ice-Cave, Verdigris Serac, Bloodfalls Brine, Meltwater Tarn & Obsidian-Pancake Shader
// (`godot/shaders/mvg_glaciovolcanic.gdshader`).
// Powers 3D geological/glaciological landmarks across `godthrone`, `copperglacier`, and `firebliss`:
//   surf_mode == 0 : Verdigris-Banded Glacial Blue-Ice, Calving Snout Wall & Scalloped Subglacial Ice-Cave Vault
//   surf_mode == 1 : Bloodfalls Ferric-Iron Stained Glacier Cliff & Animated Crimson Brine Waterfall (`godthrone/blood`)
//   surf_mode == 2 : Proglacial Copper-Flour Meltwater Tarn (0), Bloodfalls Crimson Plunge Pool (1), Solfatara Acid Pool (2)
//   surf_mode == 3 : Vitreous Conchoidal Flow-Banded `obsidian-pancake` Lava-Dome Coulee & Extrusion Spines (`firebliss`)
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"

uniform int surf_mode = 0;
uniform int mineral_mode = 0;
uniform vec2 flow_dir = vec2(0.0, 1.0);
uniform sampler2D tex_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D norm_a : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_b : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_tex_a = false;
uniform bool has_norm_a = false;
uniform bool has_tex_b = false;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_col;
varying vec3 v_cam_rel;
varying vec2 v_uv0;

float mvg_hash(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec3 q = fract(vec3(pm.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float mvg_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	// C2-continuous quintic interpolation so finite-differenced water/ice normals NEVER show axis-aligned integer lattice kinks!
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(mvg_hash(i), mvg_hash(i + vec2(1.0, 0.0)), u.x),
		mix(mvg_hash(i + vec2(0.0, 1.0)), mvg_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float mvg_fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int k = 0; k < 4; k++) {
		v += a * mvg_noise(p);
		p = rot * p * 2.03 + vec2(7.1, 3.7);
		a *= 0.5;
	}
	return v;
}

vec3 mvg_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (surf_mode == 2) {
		float w1 = sin(wp.x * 1.25 + wp.z * 0.95 + TIME * 1.45) * 0.014;
		float w2 = cos(wp.x * 2.10 - wp.z * 1.70 - TIME * 1.85) * 0.009;
		wp.y += w1 + w2;
	}
	v_wp = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_wn = mvg_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
	v_col = COLOR;
	v_uv0 = UV;
}

void fragment() {
	vec3 wn = mvg_safe_n(FRONT_FACING ? v_wn : -v_wn, vec3(0.0, 1.0, 0.0));
	vec3 v_dir = mvg_safe_n(-v_cam_rel, vec3(0.0, 1.0, 0.0));
	float fres = pow(1.0 - clamp(dot(wn, v_dir), 0.0, 1.0), 3.0);
	vec3 tw = pow(abs(wn), vec3(4.0));
	tw /= max(tw.x + tw.y + tw.z, 1e-4);
	vec2 uv_x = v_wp.zy * 0.16;
	vec2 uv_y = v_wp.xz * 0.16;
	vec2 uv_z = v_wp.xy * 0.16;
	vec2 tri_uv = uv_x * tw.x + uv_y * tw.y + uv_z * tw.z;

	vec3 tx_lin = vec3(0.5);
	if (has_tex_a) {
		vec3 s_a = texture(tex_a, uv_x).rgb * tw.x + texture(tex_a, uv_y).rgb * tw.y + texture(tex_a, uv_z).rgb * tw.z;
		tx_lin = k_tex(max(s_a, vec3(0.0)));
	}
	vec3 tx2_lin = tx_lin;
	if (has_tex_b) {
		vec3 s_b = texture(tex_b, uv_x * 0.72).rgb * tw.x + texture(tex_b, uv_y * 0.72).rgb * tw.y + texture(tex_b, uv_z * 0.72).rgb * tw.z;
		tx2_lin = k_tex(max(s_b, vec3(0.0)));
	}

	vec3 col = vec3(0.5);
	float rough = 0.35;
	float spec = 0.50;
	float ao = 1.0;

	if (surf_mode == 0) {
		// Verdigris-Banded Glacial Blue-Ice & Spoon-Scalloped Meltwater Ice-Cave Vault
		// Continuous 3D-projected spoon-scalloped subglacial melt facets (~0.75 m wavelength) with zero UV-axis seams!
		vec2 sc_p = vec2(v_wp.x * 0.92 + v_wp.z * 0.88, v_wp.y * 1.18 + (v_wp.x - v_wp.z) * 0.26);
		float n1 = mvg_noise(sc_p);
		float n2 = mvg_noise(sc_p * 2.15 + vec2(4.2, 8.7));
		float scallop = 1.0 - abs(n1 * 2.0 - 1.0);
		float scallop2 = 1.0 - abs(n2 * 2.0 - 1.0);
		float facet = smoothstep(0.08, 0.92, scallop * 0.65 + scallop2 * 0.35);

		// Glacial foliation & malachite-verdigris copper-flour shear bands (`mineral_mode == 1` boosts verdigris!)
		float band_y = v_wp.y * 0.42 + mvg_fbm(v_wp.xz * 0.055) * 2.6;
		float ogive = 0.5 + 0.5 * sin(band_y * 3.2);
		float verd_band = smoothstep(0.54, 0.88, mvg_fbm(vec2(band_y * 0.85, (v_wp.x + v_wp.z) * 0.045))) * (mineral_mode == 1 ? 1.0 : 0.22);

		vec3 deep_sapphire = vec3(0.026, 0.145, 0.320);
		vec3 clear_cyan    = vec3(0.140, 0.455, 0.660);
		vec3 verdigris_ice = vec3(0.058, 0.375, 0.305);
		vec3 firn_crest    = vec3(0.780, 0.835, 0.900);

		vec3 ice_c = mix(deep_sapphire, clear_cyan, clamp(0.26 + 0.46 * facet + 0.28 * ogive, 0.0, 1.0));
		ice_c = mix(ice_c, verdigris_ice, verd_band * 0.68);
		if (has_tex_a) {
			ice_c = mix(ice_c, ice_c * clamp(tx_lin * 2.3, vec3(0.58), vec3(1.50)), 0.52);
		}
		// Vertex color modulates cave-throat Beer-Lambert depth darkening vs sunlit cornice!
		ice_c *= clamp(v_col.rgb * 1.16, vec3(0.04), vec3(1.22));
		ice_c += vec3(0.08, 0.20, 0.28) * fres * clamp(v_col.r, 0.12, 1.0);

		// Organic wind-drifted snow-and-firn cap strictly on upper glacier roof & cornice crest (never inside cave arch!)
		float firn_n = mvg_fbm(v_wp.xz * 0.16 + vec2(v_wp.y * 0.08, 2.3));
		float roof_gate = smoothstep(0.56, 0.78, v_col.r) * smoothstep(0.82, 0.96, v_col.b);
		float snow_cap = smoothstep(0.46, 0.78, wn.y + (firn_n - 0.5) * 0.24) * roof_gate;
		if (has_tex_b && snow_cap > 0.01) {
			firn_crest = mix(firn_crest, tx2_lin * 1.22, 0.55);
		}
		col = mix(ice_c, firn_crest, snow_cap);
		rough = mix(0.16 + 0.14 * (1.0 - facet), 0.80, snow_cap);
		spec = mix(0.64, 0.24, snow_cap);
		ao = clamp(0.68 + 0.32 * facet, 0.40, 1.0);

		// Perturb normal for crisp spoon-scalloped glacial ice facets
		float eps = 0.09;
		float sx = (1.0 - abs(mvg_noise(sc_p + vec2(eps, 0.0)) * 2.0 - 1.0)) - scallop;
		float sy = (1.0 - abs(mvg_noise(sc_p + vec2(0.0, eps)) * 2.0 - 1.0)) - scallop;
		vec3 lat = mvg_safe_n(cross(wn, vec3(0.0, 1.0, 0.1)), vec3(1.0, 0.0, 0.0));
		vec3 bit = cross(wn, lat);
		wn = mvg_safe_n(wn - (lat * sx + bit * sy) * (1.85 * (1.0 - snow_cap)), wn);
		if (has_norm_a) {
			vec2 nm = ((texture(norm_a, uv_x * 1.4).rg * tw.x + texture(norm_a, uv_y * 1.4).rg * tw.y + texture(norm_a, uv_z * 1.4).rg * tw.z) * 2.0 - 1.0) * (0.45 * (1.0 - snow_cap));
			wn = mvg_safe_n(wn + lat * nm.x + bit * nm.y, wn);
		}

	} else if (surf_mode == 1) {
		// Bloodfalls Ferric-Iron Rust-Stained Glacier Cliff (`mineral_mode == 0`) &
		// Animated Frothy Crimson-Brine Waterfall Sheet (`mineral_mode == 1`, `godthrone/blood`)
		float is_fall = step(0.5, float(mineral_mode));
		if (is_fall > 0.5) {
			// High-velocity UV-aligned cascading ferruginous brine waterfall + aerated rust-whitewater spray crests!
			float u_across = v_uv0.x;
			float v_down = v_uv0.y;
			vec2 flow1 = vec2(u_across * 5.5, v_down * 3.4 - TIME * 2.35);
			vec2 flow2 = vec2(u_across * 13.0 + 1.7, v_down * 6.8 - TIME * 3.65);
			vec2 flow3 = vec2(u_across * 24.0 - 2.3, v_down * 11.5 - TIME * 4.80);
			float chute = mvg_fbm(flow1);
			float turb = mvg_fbm(flow2);
			float spray_fine = mvg_noise(flow3);

			// Edge & plunge-boil aeration (`v_col.g` encodes inverse foam; keep foam concentrated in crisp turbulent chutes!)
			float edge_foam = smoothstep(0.40, 0.50, abs(u_across - 0.5));
			float boil_boost = clamp(1.0 - v_col.g, 0.0, 1.0);
			float foam_k = clamp(
				smoothstep(0.56, 0.88, chute * 0.45 + turb * 0.38 + spray_fine * 0.25) * 0.62
				+ pow(boil_boost, 1.65) * 0.55
				+ edge_foam * 0.22,
				0.0, 1.0
			);

			vec3 deep_arterial = vec3(0.26, 0.012, 0.005);
			vec3 ferric_orange = vec3(0.54, 0.058, 0.012);
			vec3 aerated_froth = vec3(0.72, 0.140, 0.036);
			vec3 crest_mist    = vec3(0.86, 0.300, 0.105);

			vec3 brine_body = mix(deep_arterial, ferric_orange, smoothstep(0.20, 0.78, chute * 0.6 + turb * 0.4));
			col = mix(brine_body, aerated_froth, smoothstep(0.32, 0.80, foam_k));
			col = mix(col, crest_mist, smoothstep(0.76, 0.98, foam_k) * 0.55);

			// Perturb surface normal with fast downward-rushing chute waves
			float nx_w = mvg_noise(flow2 + vec2(0.08, 0.0)) - mvg_noise(flow2 - vec2(0.08, 0.0));
			float ny_w = mvg_noise(flow2 + vec2(0.0, 0.08)) - mvg_noise(flow2 - vec2(0.0, 0.08));
			vec3 lat = mvg_safe_n(cross(wn, vec3(0.0, 1.0, 0.05)), vec3(1.0, 0.0, 0.0));
			vec3 bit = cross(wn, lat);
			wn = mvg_safe_n(wn + (lat * nx_w + bit * ny_w) * 1.35, wn);
			rough = mix(0.07, 0.28, foam_k);
			spec = mix(0.78, 0.42, foam_k);
		} else {
			vec2 f_uv = vec2(v_wp.x * 0.28 + v_wp.z * 0.18, v_wp.y * 0.34);
			float streak = mvg_fbm(vec2(f_uv.x * 2.4, f_uv.y * 0.55));
			float fine_s = mvg_fbm(vec2(f_uv.x * 6.5, f_uv.y * 1.8));
			float brine_mask = smoothstep(0.26, 0.74, streak * 0.68 + fine_s * 0.32);
			vec3 glacier_dirty = mix(vec3(0.24, 0.34, 0.42), tx_lin, has_tex_a ? 0.55 : 0.0);
			vec3 blood_crimson = vec3(0.38, 0.042, 0.018);
			vec3 rust_ochre    = vec3(0.56, 0.145, 0.032);
			vec3 rust_c = mix(blood_crimson, rust_ochre, smoothstep(0.28, 0.78, fine_s));
			if (has_tex_b) {
				rust_c = mix(rust_c, tx2_lin * vec3(1.15, 0.55, 0.35), 0.38);
			}
			col = mix(glacier_dirty, rust_c, brine_mask * 0.86) * clamp(v_col.rgb * 1.15, vec3(0.15), vec3(1.25));
			rough = mix(0.32, 0.20, brine_mask);
			spec = 0.58;
			if (has_norm_a) {
				vec2 nm = (texture(norm_a, f_uv).rg * 2.0 - 1.0) * 0.55;
				wn = mvg_safe_n(wn + vec3(nm.x, 0.0, nm.y), wn);
			}
		}

	} else if (surf_mode == 2) {
		// Glaciovolcanic Water Surfaces:
		//   mineral_mode == 0 : Milky-Turquoise Copper-Flour Proglacial Tarn & Braided Outwash (`copperglacier`)
		//   mineral_mode == 1 : Bloodfalls Ferruginous Crimson-Ochre Brine Plunge Pool & Stream (`godthrone/blood`)
		//   mineral_mode == 2 : Solfatara Milky-Jade & Sulfur Geothermal Acid Pool (`firebliss`)
		vec2 fdir = length(flow_dir) > 1e-3 ? normalize(flow_dir) : vec2(0.0, 1.0);
		vec2 wuv1 = v_wp.xz * 0.24 - fdir * (TIME * 0.34);
		vec2 wuv2 = v_wp.xz * 0.62 - fdir * (TIME * 0.58) + vec2(3.4, 1.9);
		float r1 = mvg_fbm(wuv1);
		float r2 = mvg_fbm(wuv2);

		vec3 c_deep;
		vec3 c_shal;
		vec3 c_foam;
		if (mineral_mode == 1) {
			c_deep = vec3(0.24, 0.014, 0.006);
			c_shal = vec3(0.56, 0.068, 0.015);
			c_foam = vec3(0.84, 0.220, 0.065);
		} else if (mineral_mode == 2) {
			c_deep = vec3(0.055, 0.260, 0.240);
			c_shal = vec3(0.340, 0.520, 0.320);
			c_foam = vec3(0.760, 0.720, 0.340);
		} else {
			c_deep = vec3(0.035, 0.240, 0.320);
			c_shal = vec3(0.140, 0.520, 0.540);
			c_foam = vec3(0.680, 0.840, 0.860);
		}
		col = mix(c_deep, c_shal, clamp(0.26 + 0.52 * r1 + 0.30 * (1.0 - v_col.r), 0.0, 1.0));
		float riffle = smoothstep(0.56, 0.86, r1 * 0.52 + r2 * 0.48);
		if (mineral_mode == 1) {
			// Concentric plunge-impact wave rings & churning turbid crimson-rust froth across Bloodfalls pool (`0` grid kinks, `0` pale sky-mirror washout!)
			float boil_prox = pow(clamp(1.0 - v_col.g, 0.0, 1.0), 1.35);
			float ring_phase = v_uv0.x * 34.0 - TIME * 4.2 + r2 * 3.8;
			float ring_wave = smoothstep(0.52, 0.95, 0.5 + 0.5 * sin(ring_phase));
			float foam_amt = clamp(riffle * 0.26 + boil_prox * (0.30 + 0.48 * ring_wave), 0.0, 0.88);
			col = mix(col, c_foam, foam_amt);
			col += vec3(0.18, 0.024, 0.008) * fres;
			mat2 rot_w = mat2(vec2(0.78, 0.62), vec2(-0.62, 0.78));
			vec2 rw_p = rot_w * (wuv2 * 1.35);
			float rx_b = mvg_fbm(rw_p + vec2(0.14, 0.0)) - mvg_fbm(rw_p - vec2(0.14, 0.0));
			float rz_b = mvg_fbm(rw_p + vec2(0.0, 0.14)) - mvg_fbm(rw_p - vec2(0.0, 0.14));
			float rad_ang = (v_uv0.y - 0.5) * 6.2831853;
			vec2 rad_dir = vec2(cos(rad_ang), sin(rad_ang)) * (cos(ring_phase) * 0.18 * boil_prox);
			wn = mvg_safe_n(vec3(-rx_b * 0.55 - rad_dir.x, 1.0, -rz_b * 0.55 - rad_dir.y), vec3(0.0, 1.0, 0.0));
			rough = mix(0.24, 0.45, foam_amt);
			spec = 0.26;
		} else {
			col = mix(col, c_foam, riffle * 0.32);
			col += vec3(0.10, 0.14, 0.16) * fres;
			float rx = mvg_noise(wuv2 + vec2(0.12, 0.0)) - mvg_noise(wuv2 - vec2(0.12, 0.0));
			float rz = mvg_noise(wuv2 + vec2(0.0, 0.12)) - mvg_noise(wuv2 - vec2(0.0, 0.12));
			wn = mvg_safe_n(vec3(-rx * 0.45, 1.0, -rz * 0.45), vec3(0.0, 1.0, 0.0));
			rough = 0.10 + 0.12 * riffle;
			spec = 0.72;
		}

	} else {
		// surf_mode == 3: Vitreous Conchoidal Flow-Banded `obsidian-pancake` Lava-Dome Wall & Spines (`firebliss`)
		float dip = v_wp.y * 0.65 + (v_wp.x * 0.14 - v_wp.z * 0.11) + mvg_fbm(v_wp.xz * 0.18) * 3.2;
		float band = 0.5 + 0.5 * sin(dip * 3.4);
		float conch = 1.0 - abs(mvg_noise(tri_uv * 9.5 + vec2(dip * 0.3, 1.7)) * 2.0 - 1.0);

		vec3 glass_black = vec3(0.016, 0.015, 0.020);
		vec3 mahog_swirl = vec3(0.220, 0.072, 0.030);
		vec3 pumice_rind = vec3(0.380, 0.350, 0.310);

		// Thin-film magnetite nanoparticle peacock iridescence along grazing conchoidal glass fractures!
		float ir_ph = fres * 2.4 + band * 1.6 + conch * 0.8;
		vec3 peacock = mix(vec3(0.04, 0.24, 0.28), vec3(0.22, 0.10, 0.30), 0.5 + 0.5 * sin(ir_ph * 6.28318));

		vec3 obs = mix(glass_black, mahog_swirl, smoothstep(0.55, 0.88, band) * 0.62);
		if (has_tex_a) {
			obs = mix(obs, obs * clamp(tx_lin * 3.2, vec3(0.5), vec3(1.7)), 0.50);
		}
		obs += peacock * (fres * 0.55 + 0.12 * smoothstep(0.65, 0.95, conch));

		// Upward carapace shelves carry frothy grey pumice-breccia crust (`PLAN.md`: glassy brecciated carapace)
		float carapace = smoothstep(0.64, 0.90, wn.y) * smoothstep(0.42, 0.78, mvg_fbm(v_wp.xz * 0.24));
		if (has_tex_b && carapace > 0.01) {
			pumice_rind = mix(pumice_rind, tx2_lin, 0.60);
		}
		col = mix(obs * clamp(v_col.rgb * 1.15, vec3(0.3), vec3(1.3)), pumice_rind, carapace * 0.78);
		rough = mix(0.13 + 0.10 * (1.0 - conch), 0.86, carapace);
		spec = mix(0.76, 0.22, carapace);

		if (has_norm_a) {
			vec2 nm = (texture(norm_a, tri_uv * 1.8).rg * 2.0 - 1.0) * (0.65 * (1.0 - carapace * 0.6));
			vec3 lat = mvg_safe_n(cross(wn, vec3(0.0, 1.0, 0.1)), vec3(1.0, 0.0, 0.0));
			vec3 bit = cross(wn, lat);
			wn = mvg_safe_n(wn + lat * nm.x + bit * nm.y, wn);
		}
	}

	ALBEDO = k_albedo(clamp(col, vec3(0.0), vec3(2.2)));
	NORMAL = mvg_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, 0.09, 1.0);
	SPECULAR = clamp(spec, 0.08, 0.80);
	AO = clamp(ao, 0.25, 1.0);
	AO_LIGHT_AFFECT = 0.45;
}
