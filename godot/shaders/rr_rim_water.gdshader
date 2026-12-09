shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, diffuse_burley, specular_schlick_ggx;

// RIFT RIM STAIRCASE-OF-LAKES, GEOTHERMAL POOLS, FROZEN TARNS & CATARACT WATER (`godot/shaders/rr_rim_water.gdshader`).
// Implements the 5 canonical Rift Rim water regimes (`biomes/riftrim/PLAN.md` §3 "The lakes' colours"):
//   water_mode == 0 : NORTH RIM — Cold Algal & Peat Paternoster Lake (`lakes`: deep emerald-teal mirror with submerged
//                     cold teal & violet stromatolite mat eddies and glass-cane wind ripples)
//   water_mode == 1 : NORTH RIM — Steaming Winter Geothermal Hearth Pools (`hearths`: opaline turquoise sinter,
//                     amber-chartreuse sulfur, or rust-iron thermal convection pools)
//   water_mode == 2 : SOUTH RIM — Frozen & Glacial Rock-Flour Tarn (`barrens`, `pass`: translucent cobalt-turquoise
//                     ice & milky rock-flour meltwater with pressure-fracture veins)
//   water_mode == 3 : WEST RIM  — Great Deep Lake & Copper Moor-Sponge Bog Mirrors (`escarpment`: deep sapphire-slate
//                     to green-blue shallows & tea-dark sphagnum bog pools catching copper fog light)
//   water_mode == 4 : WEST RIM  — Chimes Cataract Gorge & Hanging-Valley Whitewater (`gorge` & `lakes` lip fall:
//                     fast aerated cerulean-jade rapids churning with white spray streaks)

uniform int water_mode = 0;
uniform int mineral_kind = 0; // for mode 1: 0=sinter turquoise, 1=sulfur gold-lime, 2=iron ochre
uniform sampler2D mat_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D mat_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_mat_tex = false;
uniform vec2 flow_dir = vec2(1.0, 0.0);
uniform float night_glow = 0.0;

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float s = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		s += a * vnoise(p);
		p = rot * p * 2.03;
		a *= 0.5;
	}
	return s;
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (water_mode == 4) {
		float chop = sin(v_world_pos.x * 1.15 + TIME * 4.6) * cos(v_world_pos.z * 1.05 - TIME * 3.8);
		VERTEX.y += chop * 0.065;
	} else if (water_mode != 2) {
		float swell = sin(v_world_pos.x * 0.28 + TIME * 1.15) * cos(v_world_pos.z * 0.24 - TIME * 0.95);
		VERTEX.y += swell * 0.022;
	}
}

void fragment() {
	vec2 wp = v_world_pos.xz;
	float t = TIME;
	float fres = pow(clamp(1.0 - dot(NORMAL, VIEW), 0.0, 1.0), 3.1);

	if (water_mode == 0) {
		// NORTH RIM — Cold Algal & Peat Paternoster Lake (`PLAN.md` L309: teal & violet mats in cold clear water)
		vec2 w1 = wp * 0.055 + vec2(t * 0.012, -t * 0.009);
		float n1 = fbm(w1);
		float n2 = fbm(wp * 0.14 - vec2(n1 * 1.1, t * 0.015));
		float algal_band = smoothstep(0.42, 0.74, n2);
		float violet_patch = smoothstep(0.58, 0.84, fbm(wp * 0.09 + vec2(3.7, -2.1)));

		vec3 deep_teal = vec3(0.05, 0.18, 0.22);
		vec3 cold_emerald = vec3(0.12, 0.42, 0.40);
		vec3 violet_mat = vec3(0.32, 0.18, 0.48);
		if (has_mat_tex) {
			vec3 tex_c = texture(mat_albedo, wp * 0.11 + vec2(n1 * 0.12)).rgb;
			cold_emerald = mix(cold_emerald, tex_c * vec3(0.45, 1.05, 0.98), 0.42);
		}
		vec3 col = mix(deep_teal, cold_emerald, algal_band);
		col = mix(col, violet_mat, violet_patch * 0.46);
		// Crisp glass-forest sky mirror at grazing angles
		col = mix(col, vec3(0.44, 0.68, 0.76), fres * 0.64);

		float e = 0.22;
		float h0 = fbm(wp * 0.42 + vec2(t * 0.18, t * 0.11));
		float hx = fbm((wp + vec2(e, 0.0)) * 0.42 + vec2(t * 0.18, t * 0.11));
		float hz = fbm((wp + vec2(0.0, e)) * 0.42 + vec2(t * 0.18, t * 0.11));
		NORMAL = normalize(NORMAL + vec3((h0 - hx) * 1.15, 0.0, (h0 - hz) * 1.15));

		ALBEDO = col;
		ROUGHNESS = mix(0.05, 0.18, algal_band * 0.45);
		METALLIC = 0.04;
		SPECULAR = 0.72;
		EMISSION = vec3(0.04, 0.24, 0.26) * algal_band * (0.06 + 0.42 * night_glow);
		ALPHA = 0.93;
	} else if (water_mode == 1) {
		// NORTH RIM — Steaming Winter Geothermal Hearth Pools (`hearths`: sinter / sulfur / iron)
		float conv = fbm(wp * 0.36 + vec2(t * 0.08, -t * 0.06));
		float boil = smoothstep(0.56, 0.86, fbm(wp * 0.95 - vec2(t * 0.24, t * 0.19)));
		vec3 core_c = vec3(0.08, 0.56, 0.62);
		vec3 rim_c = vec3(0.32, 0.82, 0.76);
		if (mineral_kind == 1) {
			core_c = vec3(0.34, 0.54, 0.14);
			rim_c = vec3(0.78, 0.72, 0.18);
		} else if (mineral_kind == 2) {
			core_c = vec3(0.28, 0.18, 0.12);
			rim_c = vec3(0.66, 0.32, 0.14);
		}
		vec3 col = mix(core_c, rim_c, smoothstep(0.32, 0.76, conv));
		col = mix(col, vec3(0.88, 0.96, 0.98), boil * 0.35 + fres * 0.34);
		ALBEDO = col;
		ROUGHNESS = mix(0.06, 0.22, boil);
		SPECULAR = 0.68;
		EMISSION = col * (0.14 + 0.32 * night_glow);
		ALPHA = 0.95;
	} else if (water_mode == 2) {
		// SOUTH RIM — Frozen & Glacial Rock-Flour Tarn (`PLAN.md` L308, L311: milky turquoise & blue ice cracks)
		float ice_n = fbm(wp * 0.16);
		float crack = 1.0 - abs(2.0 * vnoise(wp * 0.45 + vec2(ice_n * 1.4)) - 1.0);
		crack = pow(clamp(crack, 0.0, 1.0), 7.0);
		float snow_drift = smoothstep(0.58, 0.82, fbm(wp * 0.08 + vec2(5.2, 1.7)));
		vec3 blue_ice = vec3(0.20, 0.52, 0.66);
		vec3 flour_turq = vec3(0.42, 0.74, 0.78);
		vec3 col = mix(blue_ice, flour_turq, smoothstep(0.30, 0.75, ice_n));
		col = mix(col, vec3(0.78, 0.92, 0.98), crack * 0.65);
		col = mix(col, vec3(0.86, 0.88, 0.92), snow_drift * 0.58);
		if (has_mat_tex) {
			vec3 nrm_t = texture(mat_normal, wp * 0.18).rgb * 2.0 - 1.0;
			NORMAL = normalize(NORMAL + vec3(nrm_t.x, 0.0, nrm_t.y) * 0.38);
		}
		ALBEDO = col;
		ROUGHNESS = mix(0.10, 0.62, snow_drift);
		METALLIC = 0.02;
		SPECULAR = 0.74;
		EMISSION = vec3(0.06, 0.18, 0.26) * night_glow * (1.0 - snow_drift * 0.6);
		ALPHA = 0.97;
	} else if (water_mode == 3) {
		// WEST RIM — Deep Great Lake & Moor-Sponge Peat Mirrors (`escarpment`: sapphire-slate & copper fog reflection)
		float rip = fbm(wp * 0.24 + vec2(t * 0.05, t * 0.03));
		vec3 peat_deep = vec3(0.06, 0.15, 0.22);
		vec3 shallows = vec3(0.16, 0.38, 0.40);
		vec3 fog_refl = vec3(0.62, 0.58, 0.50); // veiled-rim copper-silver cloud sheen
		vec3 col = mix(peat_deep, shallows, smoothstep(0.32, 0.74, rip));
		col = mix(col, fog_refl, fres * 0.62);
		ALBEDO = col;
		ROUGHNESS = 0.06;
		SPECULAR = 0.72;
		ALPHA = 0.92;
	} else {
		// WEST RIM — Chimes Cataract Gorge & Hanging-Valley Whitewater (`gorge` & waterfall aprons)
		vec2 fdir = normalize(length(flow_dir) > 0.01 ? flow_dir : vec2(1.0, 0.0));
		vec2 fperp = vec2(-fdir.y, fdir.x);
		vec2 uv_flow = vec2(dot(wp, fdir) * 0.18 - t * 1.45, dot(wp, fperp) * 0.36);
		float streak = fbm(uv_flow);
		float foam = smoothstep(0.50, 0.80, streak + 0.22 * fbm(uv_flow * 2.4 - vec2(t * 0.9, 0.0)));
		vec3 gorge_jade = vec3(0.12, 0.38, 0.40);
		vec3 spray_cerul = vec3(0.34, 0.66, 0.70);
		vec3 col = mix(gorge_jade, spray_cerul, smoothstep(0.25, 0.70, streak));
		col = mix(col, vec3(0.92, 0.97, 0.99), foam * 0.82 + fres * 0.25);

		float e2 = 0.18;
		float h0 = fbm(uv_flow * 1.8);
		float hx = fbm((uv_flow + vec2(e2, 0.0)) * 1.8);
		float hz = fbm((uv_flow + vec2(0.0, e2)) * 1.8);
		NORMAL = normalize(NORMAL + vec3((h0 - hx) * 1.6, 0.0, (h0 - hz) * 1.6));

		ALBEDO = col;
		ROUGHNESS = mix(0.07, 0.42, foam);
		SPECULAR = 0.68;
		ALPHA = mix(0.88, 0.98, foam);
	}
}
