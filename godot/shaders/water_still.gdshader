// Still water from core/export's water section (a pool, a trough, a fountain basin: krator/water_import.gd builds its
// flat mesh at the level), drawn as WATER.drawStill draws it (core/water/51-core-water-kinds.js): the sky in it (the
// WorldEnvironment's), a faint ripple and a fountain's rings (wk_still_n; twin WATER.stillNormal).
// SHORE (2026-12-14, the owner: better open-world water, after the asset library's SSR-water and Boujie shaders): opt-in `shore`
// (xanadu_open's wind pass sets it on its lakes) sees into the shallows (the bed refracted through the surface, Beer-Lambert
// absorption by the water's depth), lays a broken foam line along the shore, and softens the contact so the bank meets the water
// without a hard edge. Depth is the water's height over the bed under each pixel (vertical, from the depth buffer), not the view
// ray's length, so it holds at a glance; the effects fade past shore_far (the far depth buffer cannot tell 0.5 m apart).
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_opaque;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/water_kinds.gdshaderinc"
#include "res://shaders/lib/water_rain.gdshaderinc"
#include "res://shaders/lib/water_breakup.gdshaderinc"   // the breakup (core/water ext/56): off unless bk_on
// THE SIERRA PASS (2026-12-21; after Sierra Water by Rehan, MIT: godot/THIRD_PARTY_NOTICES.md): ssr_k the shore mirrored, glint_k
// the sun's glitter, waves_k the lake's baked wind waves and waves_caustic_k their caustics. All 0 here: KWaterBake.sierra_material
#include "res://shaders/lib/water_sierra.gdshaderinc"

uniform vec3 colour = vec3(0.018, 0.058, 0.05);   // linear
uniform float roughness = 0.06;
uniform float metal = 0.15;
uniform float opacity = 1.0;
uniform int thermal_mode = 0;                     // 0=normal still, 1=hot mineral pool, 2=Grand Prismatic spring
uniform vec4 thermal_center = vec4(0.0, 0.0, 10.0, 0.7); // (cx, cz, radius, temp)
uniform bool fountain_local = false;              // true when wk_fountain.xy is in local mesh space (kit fountains)
uniform bool shore = false;
// edge_fade (2026-12-14): the vertex colour's alpha fades a sheet's open edges (where it ends over ground under its level: a box's
// side across a gorge, a flood's reach), so the water thins out there instead of standing as a straight cut wall of glass
uniform bool edge_fade = false;
uniform vec3 sigma = vec3(0.9, 0.36, 0.30);         // absorption a metre of water (red goes first)
uniform float shore_foam = 1.0;
uniform float shore_far = 520.0;
// clear_look (2026-12-15, after QZVFX water3d, CC0; with `shore`): the bed through the shallows as the light that left it
// (EMISSION, dimmed by the water along the view ray, `clarity` m; not lit again as ALBEDO), caustics on it
// (shaders/tex/water_caustics.png), the lake's colour scattered back where it is thick. Set by KWaterBake.clear_material
uniform bool clear_look = false;
uniform float clarity = 3.0;
uniform vec3 clear_sigma = vec3(1.6, 0.8, 0.7);
uniform float glow = 0.35;
uniform sampler2D caustic_tex : filter_linear_mipmap, repeat_enable;
uniform float caustic_k = 0.6;
uniform float caustic_scale = 0.35;
// THE VARIED RIPPLE (2026-12-16, the owner: the dam's water "repetitive at a certain distance"): the ripple is a few cosines, so
// on a straight sheet its glints stood in an even lattice. vary_k (KWaterBake.vary_material) bends the field through a still
// warp (48 m and 15 m) and lets its strength come and go in patches (80 m); 0: as it was
uniform float vary_k = 0.0;
vec2 wv_warp(vec2 p) {
	return (vec2(wk_noise(p * 0.021 + vec2(1.7, 0.0)), wk_noise(p * 0.021 + vec2(8.3, 4.4))) - 0.5) * 10.0
		+ (vec2(wk_noise(p * 0.067 + vec2(5.1, 0.0)), wk_noise(p * 0.067 + vec2(2.2, 9.9))) - 0.5) * 3.0;
}
float wv_env(vec2 p) { return 0.35 + 1.3 * wk_noise(p * 0.012 + vec2(3.3, 7.7)); }
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;

varying vec2 v_w;
varying vec2 v_p;
varying vec2 v_local_xz;
varying float v_wy;

void vertex() {
	v_local_xz = VERTEX.xz;
	vec2 w_abs = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	v_w = w_abs;
	v_wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 512.0) * 512.0;
	v_p = w_abs - cam_tile;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec4 n4 = wk_still_n_aa(fountain_local ? v_local_xz : (vary_k > 0.0 ? v_p + wv_warp(v_p) * vary_k : v_p));
	vec3 n = n4.xyz;
	if (vary_k > 0.0 && !fountain_local) {
		n = normalize(vec3(n.x * mix(1.0, wv_env(v_p), vary_k), n.y, n.z * mix(1.0, wv_env(v_p), vary_k)));
	}
	// W3: the baked wind waves in place of the cosines (v_p is world xz less a 512 m tile, which the waves' tiles divide)
	if (waves_k > 0.0 && !fountain_local && thermal_mode == 0) {
		vec2 so = -n.xz / max(n.y, 0.2);
		vec2 s = mix(so, ws_wave_slope(v_p), waves_k);
		n = normalize(vec3(-s.x, 1.0, -s.y));
		// the slope the mipmaps average away past ~10 m comes back as roughness (Toksvig), not as a mirror
		n4.w = mix(n4.w, 0.0092 * waves_gain * waves_gain * smoothstep(10.0, 150.0, -VERTEX.z), waves_k);
	}
	if (bk_on) n = wb_breakup(n, v_p);
	n = wk_rain_n(n, v_p);   // rain rings (lib/water_rain): the normal as it came when dry
	vec3 vn = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	if (!FRONT_FACING) vn = -vn;
	NORMAL = vn;
	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	float fresnel = 0.02 + 0.98 * pow(1.0 - ndv, 5.0);
	vec3 c_lin = colour;
	vec3 em_lin = vec3(0.0);
	vec3 em_clear = vec3(0.0);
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
			c_lin *= 1.18;
		} else {
			// Hot opaline sinter / travertine pool: luminous turquoise-jade center to warm mineral rim
			float temp = thermal_center.w;
			vec3 c_hot = mix(vec3(0.018, 0.14, 0.16), vec3(0.012, 0.22, 0.30), temp);
			vec3 c_rim = mix(vec3(0.18, 0.24, 0.12), vec3(0.06, 0.28, 0.26), temp);
			c_lin = mix(c_hot, c_rim, smoothstep(0.45, 0.96, rn)) * 1.12;
		}
	}
	float alpha = opacity;
	float foam = 0.0;
	if (shore && FRONT_FACING) {
		float dist = -VERTEX.z;
		float near_k = 1.0 - smoothstep(shore_far * 0.6, shore_far, dist);
		float raw_d = texture(depth_tex, SCREEN_UV).r;
		vec4 up = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
		vec3 bg_v = up.xyz / (abs(up.w) > 1e-6 ? up.w : 1e-6);
		float bg_wy = (INV_VIEW_MATRIX * vec4(bg_v, 1.0)).y;
		float depth_v = (raw_d <= 0.0) ? 1e3 : max(0.0, v_wy - bg_wy);
		// the bed seen through the shallows, bent by the ripple (kept off what stands in front of the water)
		vec2 ro = vn.xz * 0.028 * clamp(depth_v * 0.35, 0.0, 1.0) / max(1.0, dist * 0.05);
		vec2 ruv = clamp(SCREEN_UV + ro, vec2(0.002), vec2(0.998));
		float raw_r = texture(depth_tex, ruv).r;
		vec4 upr = INV_PROJECTION_MATRIX * vec4(ruv * 2.0 - 1.0, raw_r, 1.0);
		if (-upr.z / max(1e-5, upr.w) < dist) {
			ruv = SCREEN_UV;
		}
		vec3 bed = textureLod(screen_tex, ruv, clamp(depth_v * 0.2, 0.0, 1.5)).rgb;
		vec3 trans = exp(-sigma * depth_v);
		if (clear_look) {
			float rd2 = texture(depth_tex, ruv).r;
			vec4 u2 = INV_PROJECTION_MATRIX * vec4(ruv * 2.0 - 1.0, rd2, 1.0);
			vec3 bv2 = u2.xyz / (abs(u2.w) > 1e-6 ? u2.w : 1e-6);
			bool sky2 = rd2 <= 0.0;
			float thick = sky2 ? 60.0 : clamp(-bv2.z - dist, 0.0, 60.0);
			vec3 bed_c = bed;
			if (!sky2) {
				vec3 bw2 = (INV_VIEW_MATRIX * vec4(bv2, 1.0)).xyz;
				vec2 ctile = floor(INV_VIEW_MATRIX[3].xz / 512.0) * 512.0;
				vec2 cu = (bw2.xz - ctile) * caustic_scale;
				float ct = atm_wave_t;
				float c1 = texture(caustic_tex, cu + vec2(ct * 0.02, ct * 0.013)).r;
				float c2 = texture(caustic_tex, cu * 1.31 - vec2(ct * 0.017, -ct * 0.021)).r;
				float reach = clamp(depth_v * 3.0, 0.0, 1.0) * clamp(1.0 - depth_v / (clarity * 2.0), 0.0, 1.0) * (1.0 - smoothstep(60.0, 160.0, dist));
				// W3: the waves' own caustics (their curvature at the bed point) take the tiled pattern's place
				float wck = waves_caustic_k * waves_k;
				if (wck > 0.0) {
					vec2 bp = bw2.xz - ctile;
					bed_c *= mix(1.0 + min(c1, c2) * caustic_k * reach * 1.5, mix(1.0, ws_caustic(bp, depth_v), reach), wck);
				} else {
					bed_c *= 1.0 + min(c1, c2) * caustic_k * reach * 1.5;
				}
			}
			vec3 tr3 = exp(-clear_sigma * (thick / clarity));
			float tr = dot(tr3, vec3(1.0 / 3.0));
			// (a lake's floor is the ground's own grass and stone: its shallows only a little paler than the lake)
			vec3 tint = mix(colour * 1.5, colour, 1.0 - exp(-thick / (clarity * 2.5)));
			// (past shore_far the lake's own colour, as before)
			c_lin = mix(c_lin, tint * (1.0 - tr) * (1.0 - fresnel), near_k);
			em_clear = (bed_c * tr3 + tint * (1.0 - tr3) * glow * 0.5) * (1.0 - fresnel) * near_k;
		} else {
			c_lin = mix(c_lin, bed * mix(vec3(1.0), c_lin * 6.0 + vec3(0.4), 0.45), trans * (1.0 - fresnel) * 0.85 * near_k);
		}
		// the foam line (tuned 2026-12-14: it was a band down to 0.55 m deep, which on a gentle beach is many metres wide and
		// read as a thick blotchy collar): its width is set across the ground, not in depth. The bed's slope under the
		// water (the depth's change a metre along the surface, from the pixel derivatives) turns a width in metres into the
		// depth it reaches; a waterline laps up and back (swash), with a thin lace left behind it on the shallows.
		float px_m = max(length(fwidth(v_w)), 1e-4);
		float slope_b = clamp(fwidth(depth_v) / px_m, 0.03, 1.5);
		float t = atm_wave_t * 0.07;
		float n_a = wk_noise(v_p * 0.42 + vec2(t, -t * 0.7));
		float n_b = wk_noise(v_p * 1.3 - vec2(t * 1.6, t));
		float n_c = wk_noise(v_p * 3.1 + vec2(-t * 2.3, t * 1.9));
		float n_d = wk_noise(v_p * 6.7 + vec2(t * 3.1, -t * 2.2));
		// (the fine grains fade to their mean where a pixel spans them: no shimmer on a far shore)
		n_c = mix(n_c, 0.5, smoothstep(0.08, 0.30, px_m));
		n_d = mix(n_d, 0.5, smoothstep(0.04, 0.14, px_m));
		float swash = 0.5 + 0.5 * sin(atm_wave_t * 0.55 + n_a * 5.0);
		float line_d = slope_b * mix(0.5, 1.6, swash);               // the line: 0.5 to 1.6 m of shallows across the ground
		float lace_d = slope_b * 4.0;                                  // the lace: out to about 4 m
		float line = 1.0 - smoothstep(line_d * 0.35, line_d, depth_v);
		float lace = (1.0 - smoothstep(lace_d * 0.4, lace_d, depth_v)) * (1.0 - line);
		// a solid thin line at the contact, bubbly (fine-grained) foam behind it, a sparse lace further out
		float core = 1.0 - smoothstep(0.0, line_d * 0.3, depth_v);
		float f_line = max(core * (0.55 + 0.45 * n_b), line * smoothstep(0.48, 0.76, n_c * 0.55 + n_d * 0.45) * (0.6 + 0.4 * n_a));
		float f_lace = lace * smoothstep(0.62, 0.74, n_c * 0.5 + n_d * 0.5) * 0.45;
		foam = shore_foam * clamp(f_line + f_lace, 0.0, 1.0) * near_k * 0.85;
		c_lin = mix(c_lin, vec3(0.74, 0.79, 0.80), foam);
		em_lin += em_clear * (1.0 - foam);
		// the contact softened (scaled with distance: a far bank's last centimetres are one depth-buffer step)
		alpha *= mix(1.0, smoothstep(0.0, 0.10 + 0.0018 * dist, depth_v), near_k);
	}
	if (edge_fade) {
		alpha *= smoothstep(0.0, 1.0, COLOR.a);
	}
	ALBEDO = k_albedo(c_lin);
	EMISSION = k_albedo(em_lin);
	ALPHA = alpha;
	float rough_o = mix(sqrt(roughness * roughness + clamp(n4.w * 1.35, 0.0, 0.14)), 0.8, foam);
	float metal_o = metal;
	float spec_o = mix(0.50, 0.92, fresnel);
	// W2: the sun's glitter: the lobe widened with distance and the normal's turn across the pixel, stretched along the wind
	// (Sierra's 1.21:1 is Godot's anisotropy ~0.2), the 0.15 metal let go
	if (glint_k > 0.0 && FRONT_FACING) {
		rough_o = mix(rough_o, ws_glint_rough(rough_o, fwidth(vn), -VERTEX.z), (1.0 - foam));
		vec2 wd = ws_wind_dir();
		vec3 tw = (VIEW_MATRIX * vec4(wd.x, 0.0, wd.y, 0.0)).xyz;
		TANGENT = normalize(tw - vn * dot(tw, vn) + vec3(1e-5));
		BINORMAL = cross(vn, TANGENT);
		ANISOTROPY = 0.2 * glint_k * (1.0 - foam);
		metal_o *= 1.0 - glint_k;
	}
	// W1: the land mirrored: where the march hits, its colour by water's own Fresnel, and the sky's reflection (and the sun's,
	// which the hit stands in front of) let go
	if (ssr_k > 0.0 && FRONT_FACING) {
		vec4 rf = ws_ssr(depth_tex, screen_tex, PROJECTION_MATRIX, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX, VERTEX, vn, normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz), rough_o);
		float h = rf.a * ssr_k * (1.0 - foam);
		EMISSION += rf.rgb * ws_fresnel(ndv) * h * ssr_gain;
		spec_o *= pow(1.0 - h, 4.0);
		metal_o *= 1.0 - h;
	}
	ROUGHNESS = rough_o;
	METALLIC = metal_o;
	SPECULAR = spec_o;
}
