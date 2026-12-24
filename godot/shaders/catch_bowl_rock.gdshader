// Catch & Bowl Firefly-Safe Stratigraphic Outcrop, Boulder, Landform & White-Gills Pipe Shader (`catch_bowl_rock.gdshader`).
// Fixes all rock artifacts reported by user:
//   1. Strict opaque `cull_back` + NaN-proof vector math (replaces `pow(abs(wn), vec3(4.0))` which evaluated `log2(0)=NaN`
//      on axis-aligned/horizontal faces and caused bright white HDR bloom fireflies on hoodoo silhouettes!).
//   2. Samples float32 `cb_height_tex` at every pixel's `wp.xz` so the basal talus/sand collar (`skirt_height`) hugs
//      sloped mountain terrain all 360 degrees around large mesas, hoodoos, and boulders (zero floating/transparent skirt!).
//   3. Supports `family_mode`:
//        0 = fractured boulder / breccia / tor / frost-shattered titanium-basalt
//        1 = stratified sandstone & banded tuff (mesas, pedestals, hoodoos)
//        2 = fluted limestone karst & halite evaporite pillars
//        3 = White Gills (`Phlu`) brucite-aragonite daily lamina couplets + manganese bands & botryoidal lime collar
shader_type spatial;
render_mode cull_back, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/breakup.gdshaderinc"
#include "res://shaders/lib/hextile.gdshaderinc"
#include "res://shaders/lib/weather.gdshaderinc"
#include "res://shaders/lib/cb_relief.gdshaderinc"

uniform sampler2DArray gl_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray gl_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cb_height_tex : filter_nearest, repeat_disable;
uniform sampler2D lamina_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_layers = false;
uniform bool has_height_tex = false;
uniform bool has_lamina_tex = false;
uniform vec2 cb_world_span = vec2(1282000.0, 1056000.0);
uniform vec2 cb_grid_dims = vec2(642.0, 529.0);

uniform float rock_tile_m = 4.2;
uniform float skirt_tile_m = 2.2;
uniform int family_mode = 0;
uniform float skirt_height = 1.6;
uniform float varnish_strength = 0.60;
uniform vec4 weather_amt = vec4(1.0, 0.85, 0.65, 0.55);
uniform bool crease_uv2 = false;
uniform float edge_bevel = 0.11;
uniform float opal_vein_mode = 0.0; // 0 = off, 1 = Opal-Rhyolite, 2 = Fire-Opal Canyon Tuff, 3 = God's Hearth Obsidian-Pancake & Pele's-Amber Tibasalt

varying vec3 v_wpos;
varying vec3 v_cam_rel;
varying vec3 v_wnorm;
varying vec4 v_ground;   // rgb: local terrain sRGB tint; a: fallback center terrain height y
varying vec2 v_crease;

vec3 rk_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-7 ? v * inversesqrt(l2) : fb;
}

vec3 rk_tame(vec3 d) {
	float l = dot(d, vec3(0.3333));
	return clamp(mix(vec3(l), d, 0.40), vec3(0.58), vec3(1.48));
}

float sample_terr_height(vec2 wp_xz) {
	vec2 g = clamp(wp_xz / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0)) * (cb_grid_dims - 1.0);
	ivec2 i0 = ivec2(floor(g));
	vec2 f = g - vec2(i0);
	ivec2 mx = ivec2(cb_grid_dims) - ivec2(1);
	ivec2 p00 = clamp(i0, ivec2(0), mx);
	ivec2 p10 = clamp(i0 + ivec2(1, 0), ivec2(0), mx);
	ivec2 p01 = clamp(i0 + ivec2(0, 1), ivec2(0), mx);
	ivec2 p11 = clamp(i0 + ivec2(1, 1), ivec2(0), mx);
	float h00 = texelFetch(cb_height_tex, p00, 0).r;
	float h10 = texelFetch(cb_height_tex, p10, 0).r;
	float h01 = texelFetch(cb_height_tex, p01, 0).r;
	float h11 = texelFetch(cb_height_tex, p11, 0).r;
	return ((f.x + f.y <= 1.0)
		? (h00 + f.x * (h10 - h00) + f.y * (h01 - h00))
		: (h11 + (1.0 - f.x) * (h01 - h11) + (1.0 - f.y) * (h10 - h11))) + cb_relief_tri(wp_xz);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wpos = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	vec3 raw_n = mat3(MODEL_MATRIX) * NORMAL;
	v_wnorm = rk_safe_n(raw_n, vec3(0.0, 1.0, 0.0));
	v_ground = INSTANCE_CUSTOM;
	v_crease = crease_uv2 ? UV2 : vec2(0.0);
}

void fragment() {
	float dist = length(v_cam_rel);
	vec2 near_org = floor(CAMERA_POSITION_WORLD.xz / 8192.0) * 8192.0;
	vec2 lp_xz = (CAMERA_POSITION_WORLD.xz - near_org) + v_cam_rel.xz;
	vec3 lp = vec3(lp_xz.x, v_wpos.y, lp_xz.y);
	vec2 wp_exact = near_org + lp_xz;

	vec3 wn = rk_safe_n(v_wnorm, vec3(0.0, 1.0, 0.0));
	vec3 d_lp_dx = dFdx(v_cam_rel);
	vec3 d_lp_dy = dFdy(v_cam_rel);
	float px_3d = max(max(length(d_lp_dx), length(d_lp_dy)), dist * 0.0018);

	vec3 c = k_s2l(max(COLOR.rgb, vec3(0.0))) * 0.88;
	float rough = 0.86;
	float spec = 0.22;
	float ao = 1.0;

	// Procedural zero-triangle edge beveling across sharp rock cleavage planes, basalt column arrises & block corners
	if (crease_uv2 && edge_bevel > 0.001) {
		vec3 cr_w = cross(d_lp_dx, d_lp_dy);
		float area2_w = dot(cr_w, wn);
		if (abs(area2_w) > 1e-9) {
			float inv_aw = 1.0 / area2_w;
			vec3 q1p = cross(d_lp_dy, wn);
			vec3 q0p = cross(wn, d_lp_dx);
			vec2 dc_dx = dFdx(v_crease);
			vec2 dc_dy = dFdy(v_crease);
			vec3 gu = q1p * (dc_dx.x * inv_aw) + q0p * (dc_dy.x * inv_aw);
			vec3 gv = q1p * (dc_dx.y * inv_aw) + q0p * (dc_dy.y * inv_aw);
			float lu = length(gu);
			float lv = length(gv);
			float aa_bev = 1.0 - smoothstep(edge_bevel * 0.85, edge_bevel * 3.20, px_3d);
			if (aa_bev > 0.002 && (lu + lv) > 1e-4) {
				vec3 w_tilt = vec3(0.0);
				float bev_wear = 0.0;
				if (lu > 1e-4) {
					float r_u = min(edge_bevel, 0.36 / lu);
					float w_u = smoothstep(r_u, 0.0, max(0.0, 1.0 - abs(v_crease.x)) / lu);
					w_tilt += (gu / lu) * (sign(v_crease.x) * w_u * 0.76);
					bev_wear = max(bev_wear, w_u);
				}
				if (lv > 1e-4) {
					float r_v = min(edge_bevel, 0.36 / lv);
					float w_v = smoothstep(r_v, 0.0, max(0.0, 1.0 - abs(v_crease.y)) / lv);
					w_tilt += (gv / lv) * (sign(v_crease.y) * w_v * 0.76);
					bev_wear = max(bev_wear, w_v);
				}
				wn = rk_safe_n(wn + w_tilt * aa_bev, wn);
				c *= 1.0 + 0.12 * bev_wear * aa_bev;
				rough = mix(rough, 0.72, bev_wear * aa_bev * 0.35);
			}
		}
	}

	float steep = 1.0 - clamp(abs(wn.y), 0.0, 1.0);
	float near_str = 1.0 - smoothstep(450.0, 3600.0, dist);
	float mid_str = 1.0 - smoothstep(1400.0, 9500.0, dist);

	// --- 1. STRATIGRAPHY, JOINTS, FLUTING & WHITE-GILLS LAMINAE (zero pow(0) NaNs!)
	if (mid_str > 0.01) {
		float warp = (km_n(vec3(wp_exact / 240.0, 7.0)) - 0.5) * 14.0 + (km_n(vec3(lp.xz / 48.0, 11.0)) - 0.5) * 3.2;
		float yy = lp.y + 0.036 * lp.x - 0.026 * lp.z + warp;

		if (family_mode == 1) {
			// Stratified sandstone & banded volcanic tuff (mesas, pedestals, hoodoos)
			float bed_maj = km_n(vec3(yy * 0.085, 2.3, 19.0));
			float bed_min = km_n(vec3(yy * 0.36, 6.1, 23.0));
			float parting = (1.0 - smoothstep(0.0, 0.13, abs(fract(yy * 0.115 + bed_maj * 0.22) - 0.5)))
				* (1.0 - smoothstep(0.6, 2.6, px_3d));
			float xb = km_n(vec3((abs(wn.x) > abs(wn.z) ? lp.z : lp.x) * 0.28 + yy * 0.45, yy * 1.6, 29.0));
			vec3 warm_b = c * vec3(1.22, 1.03, 0.84);
			vec3 cool_b = c * vec3(0.75, 0.77, 0.82);
			vec3 sc = mix(cool_b, warm_b, smoothstep(0.20, 0.80, bed_maj * 0.68 + bed_min * 0.32));
			sc *= 0.93 + 0.15 * xb * near_str;
			sc *= 1.0 - 0.30 * parting * steep;
			c = mix(c, sc, mid_str * 0.84);
			ao *= 1.0 - 0.32 * parting * steep * mid_str;
			wn = rk_safe_n(wn + vec3(0.0, -parting * 0.22 * steep * near_str, 0.0), wn);
			rough = mix(rough, 0.78 + 0.16 * parting, mid_str * 0.6);
		} else if (family_mode == 2) {
			// Fluted limestone karst & halite evaporite pillars
			float flute_u = (abs(wn.x) > abs(wn.z) ? lp.z : lp.x) * 0.55 + (km_n(vec3(lp.xz / 9.0, 31.0)) - 0.5) * 1.4;
			float flute = abs(fract(flute_u) * 2.0 - 1.0);
			float groove = (1.0 - smoothstep(0.0, 0.35, flute)) * steep * (1.0 - smoothstep(0.25, 1.1, px_3d));
			c *= 1.0 - 0.20 * groove * near_str;
			ao *= 1.0 - 0.28 * groove * near_str;
			vec2 lat_raw = vec2(-wn.z, wn.x);
			float lat_l2 = dot(lat_raw, lat_raw);
			vec2 lat = lat_l2 > 1e-6 ? lat_raw * inversesqrt(lat_l2) : vec2(1.0, 0.0);
			float f_side = sin(flute_u * 6.2831853) * groove * 0.24 * near_str;
			wn = rk_safe_n(wn + vec3(lat.x * f_side, 0.0, lat.y * f_side), wn);
			rough = mix(rough, 0.70, mid_str * 0.5);
		} else if (family_mode == 3) {
			// White Gills (`Phlu`) brucite-carbonate breath-pipe laminae + grey-green manganese rings
			float ring_y = lp.y * 2.4 + (km_n(vec3(lp.xz * 0.35, 41.0)) - 0.5) * 0.65;
			float day_band = km_n(vec3(ring_y * 1.8, 3.7, 53.0));
			float mn_band = smoothstep(0.66, 0.88, km_n(vec3(ring_y * 0.42, 9.1, 59.0)));
			vec3 mn_tint = k_s2l(vec3(0.48, 0.55, 0.45));
			c = mix(c, mn_tint, mn_band * 0.42 * mid_str);
			c *= 0.90 + 0.18 * day_band * near_str;
			if (has_lamina_tex && near_str > 0.02) {
				vec2 luv = vec2((lp.x + lp.z) * 0.45, lp.y * 0.65);
				vec3 ltx = k_tex(max(texture(lamina_tex, luv).rgb, vec3(0.0)));
				c *= mix(vec3(1.0), clamp(ltx * 3.8, vec3(0.62), vec3(1.38)), 0.48 * near_str);
			}
			float ledge = (1.0 - smoothstep(0.0, 0.16, abs(fract(ring_y * 0.55) - 0.5))) * (1.0 - smoothstep(0.25, 1.4, px_3d));
			ao *= 1.0 - 0.24 * ledge * steep * near_str;
			wn = rk_safe_n(wn + vec3(0.0, -ledge * 0.18 * steep * near_str, 0.0), wn);
			rough = mix(0.76, 0.88, mn_band);
		} else {
			// Boulders, tors, shocked breccia & frost-shattered titanium-basalt: crisp fracture planes & clast mottling
			float clast = km_n(vec3(lp / 4.2)) * 0.65 + km_n(vec3(lp / 1.35 + 7.3)) * 0.35;
			float j_u = (lp.x * 0.12 + lp.y * 0.08 - lp.z * 0.10) + (clast - 0.5) * 0.52;
			float crack = (1.0 - smoothstep(0.0, 0.065, abs(fract(j_u) - 0.5))) * (1.0 - smoothstep(0.35, 1.8, px_3d));
			c *= 0.86 + 0.28 * clast * mid_str;
			c *= 1.0 - 0.32 * crack * near_str;
			ao *= 1.0 - 0.34 * crack * near_str;
		}
	}

	// --- 2. NA-PROOF TRIPLANAR HEX-TILED ROCK GRAIN & NORMALS (pure multiplication `w2*w2`, NEVER `pow(0, 4)`!)
	float tex_w = 1.0 - smoothstep(550.0, 2100.0, dist);
	if (has_layers && tex_w > 0.01 && family_mode != 3) {
		vec3 w2 = wn * wn;
		vec3 tw = w2 * w2;
		tw /= max(tw.x + tw.y + tw.z, 1e-5);
		float r_fl = family_mode == 2 ? 1.0 : 4.0;
		float t_sc = 1.0 / max(rock_tile_m, 0.5);

		vec2 uv_side = (tw.x > tw.z ? lp.zy : lp.xy) * t_sc;
		vec2 dx_side = (tw.x > tw.z ? d_lp_dx.zy : d_lp_dx.xy) * t_sc;
		vec2 dy_side = (tw.x > tw.z ? d_lp_dy.zy : d_lp_dy.xy) * t_sc;
		vec3 a_side; vec4 nr_side;
		kh_sample(gl_albedo, gl_nr, r_fl, uv_side, dx_side, dy_side, a_side, nr_side);

		vec3 a_top; vec4 nr_top;
		float top_sc = 1.0 / max(skirt_tile_m, 0.5);
		kh_sample(gl_albedo, gl_nr, 2.0, lp.xz * top_sc, d_lp_dx.xz * top_sc, d_lp_dy.xz * top_sc, a_top, nr_top);

		vec3 m_side = k_tex(max(textureLod(gl_albedo, vec3(0.5, 0.5, r_fl), 9.0).rgb, vec3(0.0)));
		vec3 m_top = k_tex(max(textureLod(gl_albedo, vec3(0.5, 0.5, 2.0), 9.0).rgb, vec3(0.0)));
		vec3 g_side = rk_tame(k_tex(max(a_side, vec3(0.0))) / max(m_side, vec3(0.03)));
		vec3 g_top = rk_tame(k_tex(max(a_top, vec3(0.0))) / max(m_top, vec3(0.03)));

		float top_share = clamp(tw.y, 0.0, 1.0);
		vec3 grain = mix(g_side, g_top, top_share);
		vec4 nr_mix = mix(nr_side, nr_top, top_share);

		c = mix(c, c * grain, tex_w * 0.80);
		vec2 tn = clamp(nr_mix.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * (0.68 * tex_w);
		vec3 n_pert = mix(
			tw.x > tw.z ? vec3(0.0, tn.y, tn.x) : vec3(tn.x, tn.y, 0.0),
			vec3(tn.x, 0.0, tn.y),
			top_share
		);
		wn = rk_safe_n(wn + n_pert, wn);
		rough = mix(rough, clamp(0.68 + 0.26 * nr_mix.b, 0.54, 0.96), tex_w * 0.70);
	}

	// --- 3. ARID WEATHERING & TAME DESERT VARNISH (clamped roughness >= 0.42 so rocks NEVER produce specular fireflies!)
	if (family_mode != 3) {
		kw_weather(lp, wn, weather_amt, c, rough);
	}
	if (varnish_strength > 0.01 && family_mode != 2 && family_mode != 3) {
		float varn = steep * steep * smoothstep(0.45, 0.80, km_n(vec3(lp.xz / 18.0, lp.y / 32.0 + 5.0))) * varnish_strength * mid_str;
		c = mix(c, c * vec3(0.56, 0.40, 0.32), varn * 0.44);
		rough = mix(rough, 0.52, varn * 0.50);
		spec = mix(spec, 0.34, varn * 0.55);
	}

	// --- 4. OPAL VALLEY (`1..2`), GOD'S HEARTH (`3`), GODTHRONE (`4`), COPPER GLACIER SKARN (`5`) & FIREBLISS OBSIDIAN (`6`)
	float opal_gem_w = 0.0;
	if (opal_vein_mode > 3.5 && mid_str > 0.02) {
		float host_m = km_n(vec3(wp_exact / 7.8, 101.0));
		float dip_m = lp.y + 0.020 * lp.x - 0.016 * lp.z + (km_n(vec3(lp.xz / 11.0, 107.0)) - 0.5) * 2.1;
		if (opal_vein_mode < 4.5) {
			// Mode 4: Godthrone ilmenite-sheen titanium basalt + Apollo-17 orange glass-bead pockets & megabreccia clasts
			vec3 ilmen = vec3(0.042, 0.045, 0.060);
			c = mix(c, mix(c, ilmen, 0.52), mid_str);
			float bead_v = smoothstep(0.62, 0.86, km_n(vec3(lp / 1.45 + 17.3))) * (1.0 - steep * 0.5);
			c = mix(c, vec3(0.86, 0.34, 0.05), bead_v * 0.55 * near_str);
			rough = mix(rough, 0.36, 0.45 * mid_str);
			spec = mix(spec, 0.42, 0.45 * mid_str);
		} else if (opal_vein_mode < 5.5) {
			// Mode 5: Copper Glacier banded gneiss & Cu-porphyry-skarn threaded with malachite-green & azurite-blue veins!
			float sk_band = abs(fract(dip_m * 0.42 + host_m * 0.85) - 0.5) * 2.0;
			float mal_w = (1.0 - smoothstep(0.04, 0.20, sk_band)) * smoothstep(0.32, 0.66, host_m);
			float azu_w = (1.0 - smoothstep(0.03, 0.15, abs(fract(dip_m * 0.68 - host_m * 0.6) - 0.5) * 2.0)) * smoothstep(0.46, 0.78, host_m);
			c = mix(c, vec3(0.05, 0.44, 0.29), mal_w * 0.86 * mid_str);
			c = mix(c, vec3(0.04, 0.19, 0.58), azu_w * 0.88 * mid_str);
			opal_gem_w = clamp(max(mal_w, azu_w) * 0.72 * mid_str, 0.0, 1.0);
			rough = mix(rough, 0.24, opal_gem_w);
			spec = mix(spec, 0.62, opal_gem_w);
		} else {
			// Mode 6: Firebliss vitreous peacock-iridescent flow-banded `obsidian-pancake` & canary-sulfur fumarole crusts
			if (host_m > 0.34) {
				float fl_n = km_n(vec3(lp.xz / 2.0, lp.y / 0.80 + 23.1));
				float bm = smoothstep(0.40, 0.78, sin(dip_m * 2.8 + fl_n * 5.4) * 0.5 + 0.5);
				vec3 ob_c = mix(vec3(0.018, 0.018, 0.024), vec3(0.24, 0.082, 0.034), bm * 0.66);
				vec3 vd = rk_safe_n(-v_cam_rel, wn);
				float fr = pow(1.0 - clamp(dot(wn, vd), 0.0, 1.0), 3.0);
				ob_c += mix(vec3(0.04, 0.22, 0.26), vec3(0.20, 0.10, 0.28), bm) * fr * 0.85;
				c = mix(c, ob_c, 0.88 * mid_str);
				opal_gem_w = 0.86 * mid_str;
				rough = mix(rough, 0.14, opal_gem_w);
				spec = mix(spec, 0.74, opal_gem_w);
			} else {
				float sf = smoothstep(0.50, 0.82, km_n(vec3(lp / 1.10 + 47.3)));
				c = mix(c, vec3(0.86, 0.76, 0.14), sf * 0.62 * near_str);
			}
		}
	} else if (opal_vein_mode > 2.5 && mid_str > 0.02) {
		float host_sel = km_n(vec3(wp_exact / 8.5, 83.0));
		float dip_gh = lp.y + 0.018 * lp.x + 0.015 * lp.z + (km_n(vec3(lp.xz / 12.0, 89.0)) - 0.5) * 1.9;
		if (family_mode == 1 || family_mode == 2) {
			// Stratified tibasalt cliff ribs interleaved with blazing Pele's-Amber orange glass-bead horizons
			c = mix(c, vec3(0.045, 0.046, 0.058), 0.62 * mid_str);
			float cyc_a = abs(fract(dip_gh * 0.36 + 0.21) - 0.5) * 2.0;
			float lens_a = smoothstep(0.20, 0.64, km_n(vec3(lp.xz / 10.0, floor(dip_gh * 0.36 + 0.21) * 2.7 + 97.0)));
			float amb_w = (1.0 - smoothstep(0.05 * lens_a, 0.19 * lens_a + 0.015, cyc_a)) * step(0.05, lens_a) * steep;
			vec3 amb_col = mix(vec3(0.76, 0.24, 0.03), vec3(1.02, 0.56, 0.09), km_n(vec3(lp * 2.4 + 13.0)));
			c = mix(c, amb_col, amb_w * 0.90);
			opal_gem_w = amb_w * 0.82;
		} else if (family_mode == 0) {
			if (host_sel > 0.36) {
				// Vitreous flow-banded `obsidian-pancake` coulee crags (conchoidal black volcanic glass + mahogany flow swirls)
				float flow_n = km_n(vec3(lp.xz / 2.2, lp.y / 0.85 + 19.3)) * 0.65 + km_n(vec3(lp / 0.65 + 31.1)) * 0.35;
				float band_m = smoothstep(0.42, 0.76, sin(dip_gh * 2.6 + flow_n * 5.2) * 0.5 + 0.5);
				vec3 obs_c = mix(vec3(0.022, 0.020, 0.026), vec3(0.26, 0.090, 0.038), band_m * 0.68);
				vec3 v_dir_g = rk_safe_n(-v_cam_rel, wn);
				float fres_g = pow(1.0 - clamp(dot(wn, v_dir_g), 0.0, 1.0), 3.0);
				obs_c += vec3(0.10, 0.12, 0.15) * fres_g;
				c = mix(c, obs_c, 0.88 * mid_str);
				opal_gem_w = 0.86 * mid_str;
			} else {
				// Hydrothermal sulfur-and-iron encrusted solfatara boulder
				float sulf_n = smoothstep(0.48, 0.80, km_n(vec3(lp / 1.15 + 41.7)));
				c = mix(c, vec3(0.84, 0.72, 0.14), sulf_n * 0.65 * near_str);
			}
		}
		rough = mix(rough, 0.16, opal_gem_w);
		spec = mix(spec, 0.72, opal_gem_w);
	} else if (opal_vein_mode > 0.5 && mid_str > 0.02) {
		bool is_fire_op = (opal_vein_mode > 1.5);
		float host_sel = km_n(vec3(wp_exact / 7.5, 71.0));
		float dip_op = lp.y + 0.022 * lp.x - 0.018 * lp.z + (km_n(vec3(lp.xz / 14.0, 73.0)) - 0.5) * 2.2;
		float opal_rind = 0.0;

		if (family_mode == 1 || family_mode == 2) {
			// 3D Stratified Cliff Ribs, Canyon Buttresses & Sinter Benches: horizontal pinching-and-swelling opal seams in ironstone selvages
			float cyc_s = abs(fract(dip_op * 0.34 + 0.22) - 0.5) * 2.0;
			float lens_s = smoothstep(0.24, 0.66, km_n(vec3(lp.xz / 11.0, floor(dip_op * 0.34 + 0.22) * 3.1 + 79.0)));
			opal_rind = (1.0 - smoothstep(0.14 * lens_s, 0.34 * lens_s + 0.03, cyc_s)) * step(0.05, lens_s) * steep;
			opal_gem_w = (1.0 - smoothstep(0.05 * lens_s, 0.17 * lens_s + 0.015, cyc_s)) * step(0.05, lens_s) * steep;
		} else if (family_mode == 0 && host_sel > 0.34) {
			// Split Queensland Boulder-Opal Nodules & Crags: concentric Liesegang chocolate-ironstone shells + crackle opal veins!
			float nod_f = km_n(vec3(lp / 1.85 + 11.3)) * 0.68 + km_n(vec3(lp / 0.72 + 23.7)) * 0.32;
			float lies_shell = abs(fract(nod_f * 4.4) - 0.5) * 2.0;
			float lies_iron = (1.0 - smoothstep(0.08, 0.32, lies_shell)) * smoothstep(0.34, 0.55, host_sel);
			c = mix(c, vec3(0.11, 0.052, 0.030), lies_iron * 0.68 * near_str);

			float vein_u = abs(fract(dip_op * 0.58 + (nod_f - 0.5) * 1.15) - 0.5) * 2.0;
			float crackle = abs(fract((lp.x * 0.38 - lp.z * 0.34 + lp.y * 0.26) + nod_f * 1.4) - 0.5) * 2.0;
			float v_pocket = smoothstep(0.46, 0.76, host_sel) * (1.0 - smoothstep(0.05, 0.19, min(vein_u, crackle * 1.25)));
			opal_rind = smoothstep(0.40, 0.68, host_sel) * (1.0 - smoothstep(0.14, 0.36, min(vein_u, crackle * 1.15)));
			opal_gem_w = clamp(v_pocket * near_str, 0.0, 1.0);
		}

		if (opal_rind > 0.01) {
			c = mix(c, vec3(0.050, 0.032, 0.026), clamp(opal_rind * mid_str, 0.0, 1.0) * 0.78);
		}
		if (opal_gem_w > 0.005) {
			vec3 v_dir_o = rk_safe_n(-v_cam_rel, wn);
			float fres_r = 1.0 - clamp(dot(wn, v_dir_o), 0.0, 1.0);
			float dom1 = km_n(vec3(lp * 0.85 + 5.1));
			float dom2 = km_n(vec3(lp * 3.20 + 17.9));
			float ph_r = fres_r * 1.75 + dom1 * 1.40 + dom2 * 0.75 + dip_op * 0.15;
			vec3 oa = is_fire_op ? vec3(0.04, 0.84, 0.74) : vec3(0.03, 0.80, 0.97);
			vec3 ob = is_fire_op ? vec3(0.98, 0.34, 0.06) : vec3(0.03, 0.26, 0.95);
			vec3 oc = is_fire_op ? vec3(0.98, 0.76, 0.10) : vec3(0.04, 0.88, 0.50);
			vec3 od = is_fire_op ? vec3(0.06, 0.42, 0.94) : vec3(0.38, 0.18, 0.92);
			float cp = fract(ph_r);
			vec3 pl = mix(oa, ob, smoothstep(0.05, 0.30, cp));
			pl = mix(pl, oc, smoothstep(0.34, 0.58, cp));
			pl = mix(pl, od, smoothstep(0.62, 0.84, cp));
			pl = mix(pl, oa, smoothstep(0.86, 0.99, cp));
			float fl = 0.74 + 0.55 * smoothstep(0.30, 0.82, dom2 * 0.6 + dom1 * 0.4) + 0.30 * fres_r;
			vec3 core_p = is_fire_op ? vec3(0.16, 0.09, 0.07) : vec3(0.10, 0.28, 0.44);
			c = mix(c, mix(core_p, pl * fl, 0.85), opal_gem_w * 0.94);
			rough = mix(rough, 0.15, opal_gem_w);
			spec = mix(spec, 0.74, opal_gem_w);
		}
	}

	// --- 5. TIGHT SLOPE-AWARE BASAL TALUS COLLAR (queries exact pixel ground height so slopes match 360 deg,
	//         and keeps small boulders crisp & opaque instead of washing them out!)
	float g_y = has_height_tex ? sample_terr_height(wp_exact) : v_ground.a;
	if (g_y > -90000.0 && skirt_height > 0.05) {
		float n_rag = 0.65 + 0.60 * km_n(vec3(lp.xz / max(skirt_height * 2.0, 1.5), 37.0));
		float h_above = v_wpos.y - g_y;
		float skirt = (1.0 - smoothstep(-skirt_height * 0.20, skirt_height * n_rag, h_above))
			* (1.0 - smoothstep(0.85, 0.98, -wn.y));
		if (skirt > 0.005) {
			vec3 g_lin = k_s2l(max(v_ground.rgb, vec3(0.0)));
			c = mix(c, g_lin, skirt * 0.72 * (1.0 - opal_gem_w * 0.65));
			wn = rk_safe_n(mix(wn, vec3(0.0, 1.0, 0.0), skirt * 0.35), wn);
			rough = mix(rough, 0.93, skirt * 0.80 * (1.0 - opal_gem_w * 0.75));
			spec = mix(spec, 0.16, skirt * (1.0 - opal_gem_w * 0.75));
		}
	}

	c = clamp(c, vec3(0.0), vec3(2.5));
	ALBEDO = k_albedo(c);
	NORMAL = rk_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = clamp(rough, mix(0.42, 0.14, opal_gem_w), 1.0);
	SPECULAR = clamp(spec, 0.05, mix(0.42, 0.76, opal_gem_w));
	AO = clamp(ao, 0.28, 1.0);
	AO_LIGHT_AFFECT = 0.42;
}
