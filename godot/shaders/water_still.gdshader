// Still water from core/export's water section (a pool, a trough, a fountain basin: krator/water_import.gd builds its
// flat mesh at the level), drawn as WATER.drawStill draws it (core/water/51-core-water-kinds.js): the sky in it (the
// WorldEnvironment's), a faint ripple and a fountain's rings (wk_still_n; twin WATER.stillNormal).
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/water_kinds.gdshaderinc"
#include "res://shaders/lib/water_breakup.gdshaderinc"   // the breakup (core/water ext/56): off unless bk_on

uniform vec3 colour = vec3(0.018, 0.058, 0.05);   // linear
uniform float roughness = 0.06;
uniform float metal = 0.15;
uniform float opacity = 1.0;
uniform int thermal_mode = 0;                     // 0=normal still, 1=hot mineral pool, 2=Grand Prismatic spring
uniform vec4 thermal_center = vec4(0.0, 0.0, 10.0, 0.7); // (cx, cz, radius, temp)
uniform bool fountain_local = false;              // true when wk_fountain.xy is in local mesh space (kit fountains)

varying vec2 v_w;
varying vec2 v_p;
varying vec2 v_local_xz;

void vertex() {
	v_local_xz = VERTEX.xz;
	vec2 w_abs = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	v_w = w_abs;
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 512.0) * 512.0;
	v_p = w_abs - cam_tile;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec4 n4 = wk_still_n_aa(fountain_local ? v_local_xz : v_p);
	vec3 n = n4.xyz;
	if (bk_on) n = wb_breakup(n, v_p);
	vec3 vn = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (!FRONT_FACING) vn = -vn;
	NORMAL = vn;
	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	float fresnel = 0.02 + 0.98 * pow(1.0 - ndv, 5.0);
	vec3 c_lin = colour;
	vec3 em_lin = vec3(0.0);
	if (thermal_mode > 0) {
		vec2 dv = v_local_xz - thermal_center.xy;
		float ang = atan(dv.y, dv.x);
		float n_wob = (wk_noise(v_p * 0.18 + 3.7) - 0.5) * 0.14 + 0.05 * sin(ang * 7.0) + 0.035 * cos(ang * 11.0);
		float rn = clamp((length(dv) / max(thermal_center.z, 1.0)) * (1.0 + n_wob), 0.0, 1.25);
		if (thermal_mode == 2) {
			// Grand Prismatic Spring: royal cobalt-sapphire deep vent -> turquoise -> emerald -> golden yellow -> fiery orange rim!
			vec3 c_vent = vec3(0.005, 0.042, 0.28);
			vec3 c_turq = vec3(0.012, 0.25, 0.36);
			vec3 c_emer = vec3(0.11, 0.36, 0.10);
			vec3 c_gold = vec3(0.58, 0.44, 0.035);
			vec3 c_oran = vec3(0.68, 0.19, 0.020);
			c_lin = mix(c_vent, c_turq, smoothstep(0.14, 0.46, rn));
			c_lin = mix(c_lin, c_emer, smoothstep(0.46, 0.70, rn));
			c_lin = mix(c_lin, c_gold, smoothstep(0.70, 0.85, rn));
			c_lin = mix(c_lin, c_oran, smoothstep(0.84, 0.98, rn));
			em_lin = c_lin * (0.20 * (1.0 - 0.65 * fresnel));
		} else {
			// Hot opaline sinter / travertine pool: luminous turquoise-jade center to warm mineral rim
			float temp = thermal_center.w;
			vec3 c_hot = mix(vec3(0.018, 0.14, 0.16), vec3(0.012, 0.22, 0.30), temp);
			vec3 c_rim = mix(vec3(0.18, 0.24, 0.12), vec3(0.06, 0.28, 0.26), temp);
			c_lin = mix(c_hot, c_rim, smoothstep(0.45, 0.96, rn));
			em_lin = c_lin * 0.12;
		}
	}
	ALBEDO = k_albedo(c_lin);
	EMISSION = k_albedo(em_lin);
	ALPHA = opacity;
	ROUGHNESS = sqrt(roughness * roughness + clamp(n4.w * 1.35, 0.0, 0.14));
	METALLIC = metal;
	SPECULAR = mix(0.50, 0.92, fresnel);
}
