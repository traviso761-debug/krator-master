// Skywatch Observatory Custom Sky Shader (`godot/skywatch/sw_sky.gdshader`):
// Extends Krator's shared `atmos_sky.gdshaderinc` + `atmos_volclouds.gdshaderinc` (without modifying shared files!) with:
// 1. Dynamic Day-to-Day Multi-Layer Vitriolic Cloud & Thiogen Rift Shader for `Four-Day` (`Fōr-Ḍē`, `uMoonK == 6`):
//    - Specular sulfuric-acid oceans + deep crimson thiogen continents visible through evolving cyclonic rifts
//    - Differential zonal super-rotation + Rossby waves + migrating storm vortices driven by `uDayCount` so cloud belts
//      and cyclones visibly shift, shear, and reorganize from day to day (`LORE.md` §2)
//    - Bump-mapped 3D terminator cloud relief + luminous pale-green Rayleigh atmospheric limb haze
// 2. Live Keplerian Rendering of Krator's Sister Planets (`LORE.md` §2, `SKY-PLAN.md` §11.2, `gallery/krator-system/planets.py`):
//    - `0: Ash`, `1: Rust`, `2: Cinder` (14-day binary partner of Rust!), `3: Veil`, `4: Crown`, `5: Frost` (ringed!), `6: Wanderer`
//    - Naked-eye star sparks in wide FOV + crisp ray-traced sunlit globes & rings under telescopic magnification (`uPlanetMag`)!
shader_type sky;
render_mode use_quarter_res_pass;
#include "res://shaders/atmos_sky.gdshaderinc"
#include "res://shaders/atmos_volclouds.gdshaderinc"

uniform vec4 uDustMurk = vec4(0.0);
uniform vec3 uDustCol = vec3(0.54, 0.39, 0.22);

uniform float uDayCount = 0.0;          // Continuous day count (`day + hour / 24.0`) driving Four-Day's day-to-day cloud evolution!
uniform float uPlanetMag = 1.0;         // 1.0 naked-eye; >1.5 optical Barlow disk resolution in telescope eyepiece!
uniform vec3 uPlanetDir[7];             // World sky directions: 0 Ash, 1 Rust, 2 Cinder, 3 Veil, 4 Crown, 5 Frost, 6 Wanderer
uniform vec3 uPlanetL[7];               // Sun illumination unit vector at each planet in world frame
uniform float uPlanetR[7];              // Apparent angular radius in radians (physical or telescopic Barlow-resolved)
uniform float uPlanetMagV[7];           // Naked-eye visual brightness weight

vec3 apply_dust_sky(vec3 c, vec3 dir) {
	float m = clamp(uDustMurk.x, 0.0, 1.0);
	if (m <= 0.0001) {
		return c;
	}
	vec3 d = normalize(dir);
	float wall = exp(-max(d.y, 0.0) / mix(0.14, 0.85, m));
	float veil = clamp(m * (0.55 + 0.55 * wall), 0.0, 0.96);
	vec3 dc = uDustCol * max(uDustMurk.w, 0.55);
	c = mix(c, dc, veil * 0.52);
	float cs = dot(d, normalize(uSunDir));
	float g = 0.74;
	float hg = (1.0 - g * g) / (4.0 * 3.14159265 * pow(max(1.0 + g * g - 2.0 * g * cs, 1e-4), 1.5));
	c += uSunC * mix(vec3(1.0), uDustCol * 1.4, 0.65) * clamp(hg * 0.14, 0.0, 0.75) * uDustMurk.y * smoothstep(-0.08, 0.18, uSunDir.y);
	return c;
}

// High-precision angular separation `sin(theta)` safe down to arcsecond telescope FOVs in float32!
float swAngSin(vec3 a, vec3 b) {
	float dt = dot(a, b);
	if (dt <= 0.0) {
		return 2.0;
	}
	return length(a - b * dt);
}

// ---------------------------------------------------------------------------
// True 32-Bit C^2 Quintic 3D Gradient Noise (avoids 8-bit `uNoise` sampler3D quantization at 36x telescope zoom!)
// ---------------------------------------------------------------------------
float swGradNoise3(vec3 p, uint s) {
	ivec3 i = ivec3(floor(p));
	vec3 f = p - vec3(i);
	vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float n000 = dot(atmSkyGrad(i + ivec3(0, 0, 0), s), f - vec3(0.0, 0.0, 0.0));
	float n100 = dot(atmSkyGrad(i + ivec3(1, 0, 0), s), f - vec3(1.0, 0.0, 0.0));
	float n010 = dot(atmSkyGrad(i + ivec3(0, 1, 0), s), f - vec3(0.0, 1.0, 0.0));
	float n110 = dot(atmSkyGrad(i + ivec3(1, 1, 0), s), f - vec3(1.0, 1.0, 0.0));
	float n001 = dot(atmSkyGrad(i + ivec3(0, 0, 1), s), f - vec3(0.0, 0.0, 1.0));
	float n101 = dot(atmSkyGrad(i + ivec3(1, 0, 1), s), f - vec3(1.0, 0.0, 1.0));
	float n011 = dot(atmSkyGrad(i + ivec3(0, 1, 1), s), f - vec3(0.0, 1.0, 1.0));
	float n111 = dot(atmSkyGrad(i + ivec3(1, 1, 1), s), f - vec3(1.0, 1.0, 1.0));
	return mix(mix(mix(n000, n100, u.x), mix(n010, n110, u.x), u.y),
	           mix(mix(n001, n101, u.x), mix(n011, n111, u.x), u.y), u.z) * 1.42;
}

float swSmoothFbm(vec3 p, int oct, uint s) {
	float v = 0.0;
	float a = 0.5;
	float n = 0.0;
	for (int i = 0; i < 6; i++) {
		if (i >= oct) break;
		v += a * swGradNoise3(p, s + uint(i) * 17u);
		n += a;
		p = p * 2.03 + vec3(1.7, 9.2, 3.1);
		a *= 0.5;
	}
	return clamp(v / max(n, 1e-4), -1.0, 1.0);
}

float swBillowFbm(vec3 p, int oct, uint s) {
	// Fluffy cauliflower cumulus puffs (`1.0 - abs(noise)` billow octaves)
	float v = 0.0;
	float a = 0.5;
	float n = 0.0;
	for (int i = 0; i < 5; i++) {
		if (i >= oct) break;
		float g = swGradNoise3(p, s + uint(i) * 23u);
		float puff = 1.0 - abs(g);
		v += a * (puff * puff);
		n += a;
		p = p * 2.07 + vec3(3.1, 5.7, 1.9);
		a *= 0.5;
	}
	return clamp(v / max(n, 1e-4), 0.0, 1.0);
}

vec3 swRotateAxis(vec3 v, vec3 axis, float ang) {
	float c = cos(ang);
	float s = sin(ang);
	return v * c + cross(axis, v) * s + axis * dot(axis, v) * (1.0 - c);
}

// ---------------------------------------------------------------------------
// Thinner Sulfur-Tinged Earth-Like Synoptic Cloud Shader for `Four-Day` (`Fōr-Ḍē`)
// Sparse (~26-32% cover), wispy-edged comma arcs, cumulus streets & translucent sulfur-yellow wisps
// 100% isotropic 3D coordinates & zero unbounded differential shear at ANY `day_t`!
// ---------------------------------------------------------------------------
float swFourDayCloudField(vec3 P, float day_t, out float upper_deck, out float cloud_thick) {
	float lat = asin(clamp(P.z, -1.0, 1.0));
	float cl = max(cos(lat), 0.02);
	float lon = atan(P.y, P.x);

	// 1. Pure rigid rotation (`0.72 rad/day`) + bounded planetary Rossby wave — ZERO secular shear wind-up!
	float lon_rot = lon + mod(day_t * 0.72, 6.2831853);
	float rossby = 0.16 * sin(mod(day_t * 0.43, 6.2831853) + lon_rot * 2.0) * cos(lat * 1.6);
	float lon_w = lon_rot + rossby;
	vec3 Q = vec3(cos(lon_w) * cl, sin(lon_w) * cl, sin(lat));

	// Bounded 3D weather evolution vectors so synoptic systems form, drift, and reorganize day-to-day!
	vec3 t_evol = vec3(cos(day_t * 0.31), sin(day_t * 0.31), sin(day_t * 0.19)) * 1.35;
	vec3 Q_det = swRotateAxis(Q, normalize(vec3(0.35, 0.48, 0.80)), mod(day_t * 0.23, 6.2831853));

	// Fine ragged vapor-shred FBM to give every cloud patch feathery, wispy Earth-like edges
	vec3 w_syn = vec3(
		swSmoothFbm(Q * 1.85 + t_evol, 3, 411u),
		swSmoothFbm(Q * 1.85 - t_evol.yzx + vec3(3.7, 1.2, 0.0), 3, 413u),
		swSmoothFbm(Q * 1.85 + t_evol.zxy + vec3(0.0, 4.4, 2.6), 3, 415u)
	);
	vec3 P_syn = Q + w_syn * 0.36;
	float puffs_mid = swBillowFbm(P_syn * 4.8 + Q_det * 0.85, 4, 418u);
	float puffs_fine = swBillowFbm(P_syn * 10.5 - t_evol * 0.5, 3, 425u);
	float shred_f = swSmoothFbm(P_syn * 7.2 + t_evol * 0.4, 3, 427u) * 0.5 + 0.5;
	float puffs = puffs_mid * 0.62 + puffs_fine * 0.38;

	// 2. Compact Migrating Comma/Hook Storm Arcs & Narrow Frontal Streaks (thinner & crisp, leaving ~72% open surface!)
	float cyclone_cov = 0.0;
	float cirrus_outflow = 0.0;
	for (int vi = 0; vi < 4; vi++) {
		float vf = float(vi);
		float hemi = (vi < 2) ? 1.0 : -1.0; // +1 Northern CCW, -1 Southern CW Coriolis curl!
		float base_lat = hemi * (0.38 + 0.30 * float(vi % 2));
		float v_lat = base_lat + 0.12 * sin(day_t * 0.39 + vf * 1.85);
		float v_lon = mod(vf * 1.62 + day_t * (0.66 + 0.12 * vf), 6.2831853);
		float life = 0.72 + 0.28 * sin(day_t * 0.51 + vf * 2.2);

		vec3 v_ctr = vec3(cos(v_lon) * cos(v_lat), sin(v_lon) * cos(v_lat), sin(v_lat));
		float dist3 = length(Q - v_ctr);
		if (dist3 < 0.78) {
			vec3 e_east = vec3(-sin(v_lon), cos(v_lon), 0.0);
			vec3 e_north = cross(v_ctr, e_east);
			float du = dot(Q - v_ctr, e_east);
			float dv = dot(Q - v_ctr, e_north) * hemi;
			float rv = length(vec2(du, dv));
			float ang_v = atan(dv, du);

			// Compact comma-hook cloud head (`rv < 0.36`) with wide clear dry-slot & feathery shredded edges!
			if (rv < 0.36) {
				float sp_ph = ang_v + 3.2 * log(max(rv, 0.035)) - 0.55;
				float arm = smoothstep(-0.05, 0.85, sin(sp_ph));
				float comma_head = smoothstep(0.35, 0.06, rv) * (0.45 + 0.55 * smoothstep(-0.10, 0.24, dv));
				float eye_clear = smoothstep(0.025, 0.075, rv);
				float dry_slot = smoothstep(0.34, 0.07, rv) * smoothstep(0.05, 0.72, -sin(sp_ph - 0.45));
				float cyc_m = comma_head * (0.30 + 0.70 * arm) * eye_clear * (1.0 - 0.88 * dry_slot) * life;
				cyc_m *= smoothstep(0.24, 0.72, puffs * 0.68 + shred_f * 0.45);
				cyclone_cov = max(cyclone_cov, cyc_m);
				cirrus_outflow = max(cirrus_outflow, smoothstep(0.36, 0.09, rv) * arm * 0.65 * life);
			}

			// Slender broken cold-front cumulus arc trailing equatorward from the comma head
			if (dv < 0.06 && dv > -0.56) {
				float s_f = clamp(-dv + 0.04, 0.0, 0.60);
				float front_x = -0.58 * s_f - 0.48 * s_f * s_f;
				float wig = 0.042 * swSmoothFbm(Q_det * 5.8 + vec3(vf * 3.1), 3, 431u);
				float d_front = abs(du - (front_x + wig));
				float front_w = mix(0.055, 0.024, s_f / 0.60);
				float band_f = (1.0 - smoothstep(front_w * 0.25, front_w, d_front)) * (1.0 - smoothstep(0.38, 0.58, s_f)) * life;
				band_f *= smoothstep(0.30, 0.74, puffs_fine * 0.65 + shred_f * 0.50);
				cyclone_cov = max(cyclone_cov, band_f * 0.90);
			}
		}
	}

	// 3. Sparse Scattered Cumulus Patches, Trade-Wind Streaks & Polar Fringes (~26-30% global cover!)
	float syn_moist = swSmoothFbm(P_syn * 2.15 - t_evol * 0.45, 4, 410u) * 0.5 + 0.5;

	// Discrete narrow equatorial trade-wind cumulus streaks (like the small horizontal wisps over the sea in the reference!)
	float itcz_lat = 0.10 * sin(lon_rot * 1.5 + day_t * 0.34) - 0.12;
	float itcz_env = exp(-pow((lat - itcz_lat) / 0.11, 2.0));
	vec3 P_trade = vec3(P_syn.xy * 3.2, P_syn.z * 7.5);
	float trade_streak = swSmoothFbm(P_trade + t_evol * 0.55, 3, 421u) * 0.5 + 0.5;
	float itcz_cov = itcz_env * smoothstep(0.62, 0.84, trade_streak * 0.72 + puffs_fine * 0.35);

	// Subpolar / polar scattered sulfur cloud arcs (`|lat| > 0.85`)
	float polar_env = smoothstep(0.82, 1.28, abs(lat));
	float polar_cov = polar_env * smoothstep(0.54, 0.78, syn_moist * 0.65 + puffs_mid * 0.45);

	// Sparse mid-latitude & coastal cumulus patches (higher threshold `0.60..0.80` -> wide-open clear ocean & continents!)
	float airmass_cov = smoothstep(0.60, 0.80, syn_moist * 0.64 + puffs * 0.46);
	float base_cov = max(max(airmass_cov, max(itcz_cov, polar_cov)), cyclone_cov);
	float crisp_cov = smoothstep(0.18, 0.78, base_cov * (0.72 + 0.42 * puffs_fine));

	// 4. Translucent Feathered Sulfur-Cirrus Wisps (`upper_deck`)
	vec3 w_cir = Q_det * 3.1 + vec3(w_syn.yz * 0.50, w_syn.x * 0.50);
	float cir_f = swSmoothFbm(w_cir + t_evol * 0.4, 4, 429u) * 0.5 + 0.5;
	float cir_streaks = smoothstep(0.68, 0.90, cir_f) * (0.25 + 0.75 * max(cirrus_outflow, smoothstep(0.55, 0.85, syn_moist)));

	upper_deck = clamp(max(cir_streaks * 0.60, smoothstep(0.42, 0.86, crisp_cov) * (0.50 + 0.50 * puffs_mid)), 0.0, 1.0);
	cloud_thick = clamp(crisp_cov * (0.60 + 0.40 * puffs), 0.0, 1.0);
	return clamp(max(crisp_cov * 0.92, cir_streaks * 0.38), 0.0, 0.94);
}

vec4 swFourDayMoon(vec3 d, int i) {
	vec3 m = normalize(uMoonDir[i]);
	float r = uMoonR[i];
	float sin_r = sin(r);
	float s_ang = swAngSin(d, m);
	// Warm pale sulfur-olive atmospheric Rayleigh limb aureole just beyond the solid disc!
	float haz_outer = sin_r * 1.065 + uPixAng * 1.2;
	if (s_ang > haz_outer) {
		return vec4(0.0);
	}

	vec3 L = normalize(uMoonL[i]);
	vec3 nN = normalize(uRingN);
	vec3 fG = uMoonG[i];
	vec3 fP = normalize(fG - nN * dot(fG, nN));
	vec3 lV = uMoonV[i];
	vec3 lP = normalize(lV - fP * dot(lV, fP) - nN * dot(lV, nN) + 1e-5);

	vec3 ax_u = normalize(cross(m, abs(dot(m, nN)) < 0.92 ? nN : vec3(0.0, 1.0, 0.0)));
	vec3 ax_v = cross(ax_u, m);

	// High-atmosphere warm sulfur-chartreuse limb glow outside solid disc
	if (s_ang > sin_r) {
		vec3 rim_dir = normalize(ax_u * dot(d, ax_u) + ax_v * dot(d, ax_v));
		float limb_lit = smoothstep(-0.26, 0.45, dot(rim_dir, L));
		float h_fall = exp(-pow((s_ang - sin_r) / max(sin_r * 0.038, 1e-5), 1.65));
		return vec4(vec3(0.82, 0.80, 0.48) * (0.10 + 0.90 * limb_lit), h_fall * 0.48);
	}

	vec2 xy = vec2(dot(d, ax_u), dot(d, ax_v)) / max(sin_r, 1e-6);
	float xx = min(dot(xy, xy), 1.0);
	float zz = sqrt(max(0.0, 1.0 - xx));
	vec3 N = normalize(ax_u * xy.x + ax_v * xy.y - m * zz);

	vec3 P = normalize(vec3(dot(N, fP), -dot(N, lP), dot(N, nN)));
	float ndl = dot(N, L);
	float ndv = clamp(zz, 0.0, 1.0);

	// 1. Surface Beneath the Thinner Clouds: Dark Oxblood-Maroon Vitriolic Seas + Ragged Archipelagos,
	//    Sulfur-Moss/Olive Biomes & Bump-Lit Craggy Highland Ridges (matching reference globe + `LORE.md` §2!)
	float cont_f = swSmoothFbm(P * 2.15 + vec3(5.0, 1.4, 3.2), 4, 380u);
	float coast_det = swSmoothFbm(P * 5.8 + vec3(1.3, 4.1, 0.7), 4, 382u) * 0.11
	                + swSmoothFbm(P * 12.5 + vec3(2.9, 0.5, 4.4), 3, 383u) * 0.045;
	float elev = cont_f + coast_det;
	float is_land = smoothstep(0.01, 0.055, elev);

	float bio_var = swSmoothFbm(P * 4.6 + vec3(2.1), 4, 384u) * 0.5 + 0.5;
	float mtn_ridge = atmSkyPow(1.0 - abs(swSmoothFbm(P * 7.8 + vec3(3.4, 1.1, 2.2), 3, 386u)), 2.8);
	// Lowland sulfur-moss / olive-green plains -> ochre-amber foothills -> rusty-mauve craggy mountain ranges!
	vec3 lowland_col = mix(vec3(0.18, 0.27, 0.10), vec3(0.30, 0.37, 0.14), smoothstep(0.25, 0.78, bio_var));
	lowland_col = mix(lowland_col, vec3(0.40, 0.15, 0.09), smoothstep(0.62, 0.88, 1.0 - bio_var) * 0.55); // Crimson thiogen marshes
	vec3 foothill_col = mix(vec3(0.36, 0.34, 0.17), vec3(0.46, 0.38, 0.22), bio_var);
	vec3 peak_col = mix(vec3(0.44, 0.32, 0.30), vec3(0.56, 0.48, 0.44), mtn_ridge);
	vec3 land_col = mix(lowland_col, foothill_col, smoothstep(0.08, 0.26, elev));
	land_col = mix(land_col, peak_col, smoothstep(0.22, 0.44, elev + mtn_ridge * 0.14));

	// Deep dark oxblood / wine-maroon vitriolic ocean
	vec3 sea_col = mix(vec3(0.145, 0.032, 0.024), vec3(0.215, 0.052, 0.034), smoothstep(-0.12, 0.01, elev));
	vec3 surf_alb = mix(sea_col, land_col, is_land);

	// 2. Thinner Sulfur-Tinged Synoptic Cloud Deck + Subtle Terrain Bump + Real Cast Cloud Drop-Shadows!
	float up_c = 0.0;
	float c_thick = 0.0;
	float cov = swFourDayCloudField(P, uDayCount, up_c, c_thick);

	vec3 l_tan = L - N * ndl;
	float lt_len = length(l_tan);
	float cloud_bump = 0.0;
	float cov_shadow = 0.0;
	float land_bump = 0.0;
	if (lt_len > 1e-4) {
		vec3 sun_step_dir = normalize(vec3(dot(l_tan, fP), -dot(l_tan, lP), dot(l_tan, nN)));
		float shadow_dist = clamp(0.024 / max(ndl + 0.28, 0.22), 0.020, 0.048);
		vec3 p_sun = normalize(P + sun_step_dir * shadow_dist);
		float up_s = 0.0;
		float th_s = 0.0;
		cov_shadow = swFourDayCloudField(p_sun, uDayCount, up_s, th_s);
		cloud_bump = clamp((c_thick + up_c * 0.35) - (th_s + up_s * 0.35), -0.32, 0.32);
		if (is_land > 0.05) {
			float elev_sun = swSmoothFbm(p_sun * 2.15 + vec3(5.0, 1.4, 3.2), 4, 380u)
			               + swSmoothFbm(p_sun * 5.8 + vec3(1.3, 4.1, 0.7), 4, 382u) * 0.11;
			land_bump = clamp((elev - elev_sun) * 3.8, -0.22, 0.22);
		}
	}

	// Apply topographic hillshading on continents + crisp dark cloud drop-shadows on sea & land!
	surf_alb *= (1.0 + land_bump * is_land);
	surf_alb *= mix(1.0, 0.24, clamp(cov_shadow * 1.15, 0.0, 1.0) * smoothstep(-0.05, 0.25, ndl));

	// Warm Yellowish Sulfur Tinge on Clouds (creamy golden sulfur-butter tops `1.00, 0.90, 0.54`, warm amber-ochre self-shadows!)
	vec3 shadow_cloud_col = vec3(0.62, 0.53, 0.28);
	vec3 sunlit_cloud_col = mix(vec3(0.95, 0.82, 0.46), vec3(1.00, 0.91, 0.58), up_c);
	float term_band = smoothstep(0.68, 0.0, abs(ndl));
	float bump_shade = clamp(0.66 + 0.34 * up_c + cloud_bump * (1.20 + 1.50 * term_band), 0.0, 1.14);
	vec3 cloud_col = mix(shadow_cloud_col, sunlit_cloud_col, clamp(bump_shade, 0.0, 1.0)) * max(1.0, bump_shade);

	vec3 alb = mix(surf_alb, cloud_col, cov);

	// Soft atmospheric scattering + broad silky specular sunglint across the dark maroon vitriolic sea!
	float diff_lit = smoothstep(-0.14, 0.45, ndl) * 0.50 + max(ndl, 0.0) * 0.64;
	vec3 col = alb * uMoonC[i] * (diff_lit + 0.012) + uShineC * uShineI * 0.032;
	float sea_open = (1.0 - is_land) * (1.0 - cov * 0.92) * (1.0 - cov_shadow * 0.80);
	if (sea_open > 0.01 && ndl > 0.0) {
		float spec_cos = max(dot(reflect(-L, N), -d), 0.0);
		float broad_sheen = atmSkyPow(spec_cos, 13.0) * 0.36;
		float tight_glint = atmSkyPow(spec_cos, 56.0) * 0.32;
		col += vec3(0.84, 0.81, 0.78) * (broad_sheen + tight_glint) * sea_open;
	}
	// Warm pale sulfur-olive atmospheric Rayleigh limb glow (`LORE.md` §2 + reference rim)!
	float fres = atmSkyPow(1.0 - ndv, 2.6);
	col += vec3(0.80, 0.78, 0.46) * fres * 0.40 * smoothstep(-0.30, 0.30, ndl);

	float edge_aa = 1.0 - smoothstep(sin_r - uPixAng * 1.1, sin_r + uPixAng * 0.4, s_ang);
	return vec4(col, edge_aa);
}

// ---------------------------------------------------------------------------
// Krator's 7 Canonical Sister Worlds (`Ash`, `Rust`, `Cinder`, `Veil`, `Crown`, `Frost`, `Wanderer`)
// ---------------------------------------------------------------------------
vec3 swPlanetTone(int pi) {
	if (pi == 0) return vec3(0.58, 0.55, 0.52); // Ash
	if (pi == 1) return vec3(0.95, 0.52, 0.32); // Rust
	if (pi == 2) return vec3(0.68, 0.54, 0.50); // Cinder
	if (pi == 3) return vec3(0.98, 0.96, 0.88); // Veil (brightest white star!)
	if (pi == 4) return vec3(0.98, 0.86, 0.58); // Crown (bright yellow-cream Jovian)
	if (pi == 5) return vec3(0.56, 0.88, 0.95); // Frost (cyan ice giant)
	return vec3(0.66, 0.62, 0.56);              // Wanderer
}

vec4 swPlanetGlobe(vec3 d, int pi) {
	vec3 pdir = normalize(uPlanetDir[pi]);
	float r = uPlanetR[pi];
	if (r <= 1e-6) {
		return vec4(0.0);
	}
	float sin_r = sin(r);
	float max_reach = (pi == 5) ? sin_r * 2.35 : sin_r * 1.12;
	float s_ang = swAngSin(d, pdir);
	if (s_ang > max_reach + uPixAng * 2.0) {
		return vec4(0.0);
	}

	vec3 up_ref = abs(pdir.y) < 0.92 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
	vec3 p_east = normalize(cross(pdir, up_ref));
	vec3 p_north = cross(p_east, pdir);
	// Tilt Frost (`pi == 5`) and Crown (`pi == 4`) slightly for dramatic telescopic presentation
	float tilt_a = (pi == 5) ? 0.42 : ((pi == 4) ? 0.14 : 0.08);
	vec3 ax_u = p_east * cos(tilt_a) + p_north * sin(tilt_a);
	vec3 ax_v = -p_east * sin(tilt_a) + p_north * cos(tilt_a);

	vec3 delta = d - pdir * dot(d, pdir);
	vec2 xy = vec2(dot(delta, ax_u), dot(delta, ax_v)) / max(sin_r, 1e-6);
	float r2 = dot(xy, xy);
	vec3 L = normalize(uPlanetL[pi]);

	// Faint tilted icy ring around `Frost` (`pi == 5`, `SKY-PLAN.md` §11.2: "Frost: a small ice giant, a faint ring")!
	vec4 ring_col = vec4(0.0);
	float ring_front = 0.0;
	if (pi == 5) {
		float ring_inc = 0.34; // ~19.5° open ring plane
		vec2 r_plane = vec2(xy.x, xy.y / ring_inc);
		float rr = length(r_plane);
		if (rr > 1.36 && rr < 2.18) {
			float band1 = smoothstep(1.36, 1.48, rr) * (1.0 - smoothstep(1.76, 1.82, rr));
			float band2 = smoothstep(1.86, 1.92, rr) * (1.0 - smoothstep(2.12, 2.18, rr));
			float fine_r = 0.75 + 0.25 * sin(rr * 65.0);
			float r_alpha = (band1 * 0.48 + band2 * 0.32) * fine_r;
			// Shadow of Frost's globe on back half of its ring (`xy.y > 0` behind)
			if (xy.y > 0.0 && abs(xy.x) < 0.96) {
				r_alpha *= 0.22;
			}
			ring_col = vec4(vec3(0.72, 0.92, 0.98) * 0.92, r_alpha);
			ring_front = (xy.y < 0.0) ? 1.0 : 0.0;
		}
	}

	if (r2 > 1.0) {
		return ring_col;
	}

	float zz = sqrt(max(0.0, 1.0 - r2));
	vec3 N = normalize(ax_u * xy.x + ax_v * xy.y - pdir * zz);
	float lat = asin(clamp(xy.y, -1.0, 1.0));
	float lon = atan(xy.x, zz) + uDayCount * (pi == 4 ? 1.65 : (pi == 3 ? 0.95 : 0.35));
	vec3 P = vec3(cos(lon) * cos(lat), sin(lon) * cos(lat), sin(lat));

	vec3 alb = vec3(0.5);
	vec3 rim_tint = vec3(0.0);
	float rim_str = 0.0;

	if (pi == 0) {
		// ASH (`0.32 AU`): Near-black scorched rock saturated with craters
		float n = atmSkyFbm(P * 3.2, 4, 511u) * 0.5 + 0.5;
		float cm = atmSkyCraterMask(P, 515u);
		alb = mix(vec3(0.11, 0.10, 0.095), vec3(0.24, 0.22, 0.20), n * 0.65 + cm * 0.55);
	} else if (pi == 1) {
		// RUST (`0.55 AU`): Super-Earth Mars-like rust deserts, dark dry sea basins, canyons & white polar CO2 caps!
		float cont = atmSkyFbm(P * 2.1 + vec3(2.0), 5, 521u);
		float det = atmSkyFbm(P * 6.5, 4, 525u) * 0.5 + 0.5;
		float basin = clamp((-0.05 - cont) * 4.5, 0.0, 1.0);
		float canyon = atmSkyPow(1.0 - abs(atmSkyNoise(P * vec3(4.5, 9.0, 4.5), 527u)), 14.0);
		alb = vec3(0.68, 0.31, 0.15) + vec3(0.18, 0.11, 0.05) * det - vec3(0.26, 0.14, 0.06) * basin;
		alb *= (1.0 - 0.38 * clamp(canyon, 0.0, 1.0));
		float cap = smoothstep(1.16, 1.38, abs(lat) + 0.08 * det);
		alb = mix(alb, vec3(0.90, 0.88, 0.86), cap);
		rim_tint = vec3(0.94, 0.58, 0.40);
		rim_str = 0.22;
	} else if (pi == 2) {
		// CINDER (`Rust's 14-day locked partner`): Grey-red iron-stained basalt & ancient craters
		float n = atmSkyFbm(P * 2.8, 4, 531u) * 0.5 + 0.5;
		float cm = atmSkyCraterMask(P * 1.15, 535u);
		alb = mix(vec3(0.32, 0.24, 0.22), vec3(0.52, 0.41, 0.38), n * 0.7 + cm * 0.45);
	} else if (pi == 3) {
		// VEIL (`0.763 AU`): Luminous pearl-white swirling synoptic cloud deck (isotropic 3D — zero stripe banding!) with faint Tohul green-forest breaks!
		vec3 t_veil = vec3(cos(uDayCount * 0.33), sin(uDayCount * 0.33), sin(uDayCount * 0.21)) * 0.95;
		vec3 w = vec3(swSmoothFbm(P * 1.9 + t_veil, 4, 541u), swSmoothFbm(P * 1.9 + vec3(4.2) - t_veil.yzx, 4, 543u), swSmoothFbm(P * 1.9 + vec3(1.8), 3, 547u));
		float cl = swSmoothFbm(P * 2.5 + w * 0.95, 4, 545u) * 0.5 + 0.5;
		float puffs_v = swBillowFbm(P * 5.2 + w * 0.6, 3, 549u);
		alb = mix(vec3(0.86, 0.86, 0.80), vec3(0.99, 0.98, 0.93), smoothstep(0.28, 0.80, cl * 0.72 + puffs_v * 0.35));
		// Subtle warm green Tohul twilight hinting beneath thin equatorial cloud rifts
		float green_rift = (1.0 - smoothstep(0.22, 0.42, cl)) * exp(-lat * lat * 3.2);
		alb = mix(alb, vec3(0.38, 0.60, 0.44), green_rift * 0.38);
		rim_tint = vec3(0.96, 0.95, 0.88);
		rim_str = 0.36;
	} else if (pi == 4) {
		// CROWN (`3.4 AU`, 2.6 Jupiters): Cream & ochre storm belts + Great Red Storm oval!
		float w = atmSkyFbm(vec3(P.xy * 2.4, P.z * 5.0), 4, 551u);
		float belt = sin(lat * 14.0 + w * 1.9);
		alb = mix(vec3(0.68, 0.50, 0.32), vec3(0.94, 0.84, 0.64), smoothstep(-0.65, 0.65, belt));
		float fest = atmSkyFbm(P * 7.5 + vec3(w), 3, 553u) * 0.5 + 0.5;
		alb = mix(alb, vec3(0.54, 0.36, 0.22), smoothstep(0.62, 0.85, fest) * 0.35);
		// Long-lived Great Red Storm in southern tropical belt (`lat ~ -0.36`)
		float d_lon = mod(lon - 0.5 + 3.14159, 6.28318) - 3.14159;
		float spot_d = length(vec2(d_lon / 0.36, (lat + 0.36) / 0.16));
		float spot = 1.0 - smoothstep(0.65, 1.0, spot_d);
		alb = mix(alb, mix(vec3(0.78, 0.28, 0.18), vec3(0.92, 0.48, 0.30), smoothstep(0.0, 0.8, spot_d)), spot * 0.92);
		rim_tint = vec3(0.95, 0.84, 0.62);
		rim_str = 0.26;
	} else if (pi == 5) {
		// FROST (`9.0 AU` Ice Giant): Smooth cyan-aquamarine methane haze + ring shadow!
		float band = atmSkyFbm(vec3(P.xy * 1.4, P.z * 6.5), 3, 561u) * 0.5 + 0.5;
		alb = mix(vec3(0.46, 0.78, 0.86), vec3(0.62, 0.90, 0.95), band);
		rim_tint = vec3(0.60, 0.90, 0.98);
		rim_str = 0.34;
	} else {
		// WANDERER (`11.8 AU`, `e = 0.5`, `i = 17°`): Cold mottled stone & nitrogen-frost dwarf world!
		float n = atmSkyFbm(P * 3.4, 5, 571u) * 0.5 + 0.5;
		float frost_patch = smoothstep(0.58, 0.82, atmSkyFbm(P * 2.1 + vec3(4.0), 4, 573u) * 0.5 + 0.5);
		alb = mix(vec3(0.38, 0.34, 0.30), vec3(0.78, 0.75, 0.70), frost_patch * 0.75 + n * 0.25);
	}

	float ndl = dot(N, L);
	float ndv = clamp(zz, 0.0, 1.0);
	float phase_lit = (pi == 3 || pi == 4 || pi == 5) ? smoothstep(-0.14, 0.32, ndl) * (0.35 + 0.75 * max(ndl, 0.0)) : max(ndl, 0.0) * 1.12;
	vec3 col = alb * (phase_lit + 0.018);
	if (rim_str > 0.0) {
		col += rim_tint * atmSkyPow(1.0 - ndv, 2.8) * rim_str * smoothstep(-0.28, 0.35, ndl);
	}
	float globe_a = 1.0 - smoothstep(1.0 - max(uPixAng / max(sin_r, 1e-5), 0.025), 1.0, sqrt(r2));
	vec4 out_c = vec4(col, globe_a);
	if (ring_col.a > 0.0) {
		if (ring_front > 0.5) {
			out_c.rgb = mix(out_c.rgb, ring_col.rgb * (0.35 + 0.65 * max(dot(ax_v, L), 0.2)), ring_col.a);
		} else {
			out_c.rgb = mix(ring_col.rgb * 0.75, out_c.rgb, globe_a);
			out_c.a = max(globe_a, ring_col.a);
		}
	}
	return out_c;
}

vec3 swPlanetsNakedEye(vec3 d, float sky_lum) {
	vec3 add_c = vec3(0.0);
	for (int pi = 0; pi < 7; pi++) {
		float w_mag = uPlanetMagV[pi];
		if (w_mag <= 0.001) continue;
		vec3 pdir = uPlanetDir[pi];
		if (pdir.y < -0.02) continue;
		float s_ang = swAngSin(d, pdir);
		float psf = max(uPixAng * 1.55, 0.0009);
		if (s_ang > psf * 6.0) continue;
		// Bright Veil (`pi == 3`) shines even in twilight; faint Frost/Wanderer need dark skies!
		float vis_p = clamp(1.0 - smoothstep(0.015, 0.14 + (pi == 3 ? 0.22 : 0.0), sky_lum), 0.0, 1.0);
		if (vis_p <= 0.002) continue;
		float core = exp(-(s_ang * s_ang) / (psf * psf * 0.85));
		float halo = exp(-(s_ang * s_ang) / (psf * psf * 7.5)) * 0.22;
		add_c += swPlanetTone(pi) * w_mag * (core * 2.4 + halo) * vis_p;
	}
	return add_c;
}

vec3 swSkyComposite(vec3 d) {
	d = normalize(d);
	vec3 air = atmSkyAir(d);
	vec3 T = atmSkyT(d);
	float skyL = dot(air, vec3(0.3, 0.55, 0.15));
	float vis = clamp(1.0 - smoothstep(0.012, 0.20, skyL) * (1.0 - uDayStars * 0.8), 0.0, 1.0);
	vec3 col = air;
	float lanes;
	if (vis > 0.003 && d.y > -0.05) {
		vec3 e = uEq * d;
		col += atmSkyDeep(e, lanes) * T * vis;
	}
	if (d.y > -0.02) {
		if (uPlanetMag <= 1.5) {
			col += swPlanetsNakedEye(d, skyL) * T;
		}
	}

	float rs = 0.0046251225177849735;
	float sd = 1.0 - smoothstep(rs * 0.92, rs * 1.08, atmSkyAng(d, uSunDir));
	col += uSunC * sd * 6.0 * T * (0.25 + 0.75 * min(uSunI, 1.0));

	vec3 bc = vec3(0.0);
	float op = 0.0;

	// Under telescopic magnification (`uPlanetMag > 1.5`), resolve the 7 sister planets as sunlit globes behind the Giant & Moons!
	if (uPlanetMag > 1.5 && d.y > -0.04) {
		// Draw Cinder (`2`) & Rust (`1`) ordered by distance (`uPlanetMagV` encodes front/back tie-break cleanly)
		for (int pi = 6; pi >= 0; pi--) {
			vec4 pg = swPlanetGlobe(d, pi);
			if (pg.a > 0.0) {
				bc = mix(bc, pg.rgb, pg.a);
				op = max(op, pg.a);
			}
		}
	}

	int mi = -1;
	for (int i = 0; i < 6; i++) {
		float is_fd = (uMoonK[i] > 5.5 && uMoonK[i] < 6.5) ? 1.08 : 1.0;
		float rr = uMoonR[i] * (uMoonK[i] < 0.5 ? 1.16 : is_fd + uMoonLump[i]) + uPixAng * 1.5;
		if (swAngSin(d, normalize(uMoonDir[i])) < sin(rr) && (mi < 0 || uMoonF[i] > 0.5)) {
			mi = i;
		}
	}
	vec4 mo = vec4(0.0);
	if (mi >= 0) {
		if (uMoonK[mi] > 5.5 && uMoonK[mi] < 6.5) {
			mo = swFourDayMoon(d, mi);
		} else {
			mo = atmSkyMoon(d, mi);
		}
	}
	bool mf = (mi >= 0 && uMoonF[mi] > 0.5);
	if (!mf && mo.a > 0.0) { bc = mix(bc, mo.rgb, mo.a); op = max(op, mo.a); }
	float tG;
	vec4 g = atmSkyGiant(d, tG);
	if (g.a > 0.0) { bc = mix(bc, g.rgb, g.a); op = max(op, g.a); }
	vec4 r = atmSkyRing(d, tG, g.a > 0.5);
	if (r.a > 0.0) { bc = op > 0.0 ? mix(bc, r.rgb, r.a) : r.rgb; op = op > 0.0 ? op : r.a; }
	if (mf && mo.a > 0.0) { bc = op > 0.0 ? mix(bc, mo.rgb, mo.a) : mo.rgb; op = max(op, mo.a); }
	vec3 deb;
	vec4 sta = atmSkyStation(d, deb);
	if (sta.a > 0.0) { bc = op > 0.0 ? mix(bc, sta.rgb, sta.a) : sta.rgb; op = max(op, sta.a); }

	if (op > 0.0) {
		float tm = dot(T, vec3(0.33));
		float hz = clamp(uHazeFloor * 0.55 + (1.0 - tm) * 0.6 + 0.35 * exp(-max(d.y, 0.0) / 0.10) * uHazeFloor, 0.0, 0.94);
		vec3 ob = air * (1.0 - 0.85 * uEclipse) + bc * T * (1.0 - hz * 0.55);
		col = mix(col, ob, op);
	}
	col += deb * T * (1.0 - 0.9 * uHazeFloor);
	col += atmSkyMeteors(d) * T * clamp(1.0 - smoothstep(0.03, 0.30, skyL), 0.0, 1.0);
	vec4 lm = uLmN > 0 ? atmSkyLandmarks(d, air, false) : vec4(0.0); col = mix(col, lm.rgb, lm.a);
	if (uPlanetMag <= 1.5) {
		vec4 cl = atmSkyClouds(d, air); col = mix(col, cl.rgb, cl.a);
	}
	vec4 rd = atmSkyRidges(d, air); col = mix(col, rd.rgb, rd.a);
	vec4 lo = uLmN > 0 ? atmSkyLandmarks(d, air, true) : vec4(0.0); col = mix(col, lo.rgb, lo.a);
	if (d.y < 0.0) col = mix(col, uFogC, (1.0 - smoothstep(-0.12, 0.0, d.y)) * (1.0 - rd.a) * (1.0 - lm.a) * (1.0 - lo.a));
	return col;
}

void sky() {
	if (AT_QUARTER_RES_PASS) {
		vec4 v = vec4(0.0);
		if (uVolOn > 0.5 && uPlanetMag <= 1.5) {
			v = atmVolSky(EYEDIR, uCamPos, fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))) + uVolP.y));
		}
		COLOR = v.rgb;
		ALPHA = v.a;
	} else {
		vec3 c = swSkyComposite(EYEDIR);
		if (uVolOn > 0.5 && uPlanetMag <= 1.5 && !AT_CUBEMAP_PASS) {
			c = c * (1.0 - QUARTER_RES_COLOR.a) + QUARTER_RES_COLOR.rgb;
		}
		c = apply_dust_sky(c, EYEDIR);
		COLOR = pow(max(c, vec3(0.0)), vec3(2.2));
	}
}
