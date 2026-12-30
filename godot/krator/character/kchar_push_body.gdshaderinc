// Shared character garment & armor surface body (`GODOT-LOOK-PLAN` C5, M2, M7, M9, M10 + Phase 1 UV2 Edge Beveling):
//   kchar_push.gdshader         — opaque (NEVER writes ALPHA -> stays in Forward+ depth prepass, SSAO/SSIL, TAA/FSR2)
//   kchar_push_cutout.gdshader  — alpha-scissor + alpha-to-coverage AA (#define K_CHAR_CUTOUT, only when alpha_cut > 0.001)
#include "res://shaders/lib/weather.gdshaderinc"
#include "res://shaders/lib/detail.gdshaderinc"
#include "res://krator/character/kchar_push.gdshaderinc"

uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 albedo : source_color = vec4(1.0);
uniform bool dye2_on = false;                                  // two-tone dye (a preset's "dye2"): see the albedo pass
uniform vec3 dye2_ground : source_color = vec3(1.0);
uniform vec3 dye2_accent : source_color = vec3(1.0);
uniform bool dye2_solid = false;                               // the whole piece in dye2_ground (a cloak dyed through: no accents read)
uniform float dye2_norm = 0.72;                                // the texture's mean luminance (its shading is read against it)
uniform float alpha_cut : hint_range(0.0, 1.0) = 0.0;
uniform sampler2D ntex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.85;
uniform float metal = 0.0;
uniform bool has_orm = false;
uniform sampler2D orm_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float ao_strength = 0.85;
uniform bool has_emissive = false;
uniform sampler2D etex : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 emissive_col = vec3(0.0);

// Zero-triangle UV2 procedural edge beveling & arris wear (ported from library_body.gdshaderinc:124-158)
uniform bool crease_uv2 = false;
uniform float edge_bevel : hint_range(0.0, 0.08) = 0.006;

// Engine TANGENT frame (M10) & Mip-variance specular AA (M2)
uniform bool mesh_tangents = false;
uniform vec4 mip_var_lo = vec4(0.0);
uniform vec4 mip_var_hi = vec4(0.0);

// Arm's-length micro-detail normals (M9 k_detail_arr, fading cleanly over 2.5..5.0 m)
uniform float detail_layer = -1.0;
uniform vec2 detail_scale = vec2(10.0);
uniform float detail_strength : hint_range(0.0, 1.5) = 0.42;

// Forward+ Material Lobes: Urushi/Carapace Clearcoat, Shot-Silk/Brushed-Metal Anisotropy, Thin-Cloth Backlight
uniform float clearcoat_k : hint_range(0.0, 1.0) = 0.0;
uniform float clearcoat_rough : hint_range(0.01, 1.0) = 0.10;
uniform float anisotropy_k : hint_range(0.0, 1.0) = 0.0;
uniform vec2 anisotropy_flow = vec2(1.0, 0.0);
uniform vec3 backlight_col = vec3(0.0);

// Live world-synchronized character weathering multiplier (gated on global k_weather.x > 0.0)
uniform float weather_mul : hint_range(0.0, 2.0) = 1.0;

// Interactive debug view modes (0=PBR, 1=RGB Layer Audit, 2=Normals, 3=ORM, 4=Edge Bevel/Crease)
uniform int debug_mode = 0;
uniform vec3 debug_rgb = vec3(1.0);

varying vec2 v_crease;
varying float v_rest_y;
varying vec3 v_wp;
varying vec3 v_wn;

float kc_rough_aa(float base_r, vec2 dx_uv, vec2 dy_uv, float tex_sz) {
	float px = max(dot(dx_uv, dx_uv), dot(dy_uv, dy_uv)) * (tex_sz * tex_sz);
	float mip = clamp(0.5 * log2(max(px, 1.0)), 0.0, 7.0);
	int i0 = int(floor(mip));
	float f = mip - float(i0);
	float v0 = i0 < 4 ? mip_var_lo[i0] : mip_var_hi[i0 - 4];
	int i1 = min(i0 + 1, 7);
	float v1 = i1 < 4 ? mip_var_lo[i1] : mip_var_hi[i1 - 4];
	float vr = mix(v0, v1, f);
	return sqrt(clamp(base_r * base_r + min(vr * 1.5, 0.45), 0.0004, 1.0));
}

vec2 kc_detail(vec2 d_uv, float layer, float dist) {
	vec2 d = texture(k_detail_arr, vec3(d_uv, layer)).rg * 2.0 - 1.0;
	return d * (1.0 - smoothstep(2.5, 5.0, dist));
}

// A cape as a simulated sheet (krator/character/kchar_cape.gd): the sheet's particles' displacement from the skinned pose
// and their normals' change, in the skeleton's space, read at the cape's own UV (u across, v down the back).
// kcape_wh: the grid's columns and rows, and 1 when it is on (0: the cape as it is skinned)
uniform sampler2D kcape_d : filter_linear, repeat_disable;
uniform sampler2D kcape_n : filter_linear, repeat_disable;
uniform vec3 kcape_wh = vec3(0.0);
uniform vec4 kcape_air = vec4(0.0, 0.0, 0.0, 1.0);   // the air in the skeleton's space, m/s; w the sign of the sheet's way out along NORMAL
uniform float kcape_ph = 0.0;
uniform float kskirt_pad = 0.008;      // over the capsules' own 1 cm (_leg_caps)
// the feet under a robe or a cloak that hangs to the heels (a kit item's `feet_out`: _feet_to in kchar_figure.gd): lines a to b, a.w the
// radius its vertices stay out of, 0 on every other sheet and skirt; b.w 1 for a sheet down the back, whose vertices all go straight back
// off the foot (each its own way, as a robe's round it do, they pushed a hem up into a spike over the raised heel). Between two rows the cloth
// lies flat and cut a corner off a heel that comes up fast: over a foot it is drawn FOOT_OVER nearer a viewer who sees its outside (along his
// own line of sight, so nothing moves in the picture), a cloak twice as much, over its robe
uniform vec4 kfeet_a[4];
uniform vec4 kfeet_b[4];
const float FOOT_OVER = 0.025;
// a cloak over a long robe, on a figure whose cloth does not run (a crowd's): how much nearer a viewer behind it the sheet is drawn, m (a kit
// item's `over_robe`; 0: not at all). A robe skinned to a striding leg swings out a hand and more through the sheet that hangs over it. Each
// vertex slides along its own line of sight, so the picture stays as it is and only which of the two is in front changes; nothing from in
// front or from the side, nothing at the collar, and nothing in the shadow's pass
uniform float kcape_over = 0.0;
// the inside of a garment shaded as what it is (a kit item's `true_inside`). Godot has already turned NORMAL to the viewer on a back face, and
// fragment() turns it once more: away again, so an inside is lit by whatever shines on the outside. Where the ORM holds some metal that glows,
// a pale speckled sheet (seen on the Black Ninth's black cloth, painted a third to two thirds metal so that it throws back no white light)
uniform bool true_inside = false;
// wool and felt (a kit item's `matt`, 0 to 1): what is rougher than about 0.7 loses its mirror, its share of metal with it, where it stands edge-on to
// the viewer (the diffuse colour stays). A glancing reflection is whole on any surface here, so with a light behind it black wool had a pale line
// along every edge. Seen squarely it keeps what little it throws back: that alone shows the folds of a black cloak.
// Over a lifted foot, where a hem to the heels is bent hardest, every cloth goes so (v_foot): silk turned pale there.
// `matt` also squares the tangents to the normal (fragment(), below ANISOTROPY)
uniform float matt_k = 0.0;
varying float v_foot;

void vertex() {
	float foot_over = 0.0;
	if (kcape_wh.z > 2.5) {
		// a cape at a distance (z 3: KCharCape.sway, a figure stepped as a crowd figure): no simulation. The sheet leans
		// out along its own normal by the air onto it, more toward the hem (UV.y, squared), rises as it leans (its
		// length kept, nearly), and ripples with the air's speed. Air from behind does nothing: it never leans inward
		float cdn = UV.y * UV.y;
		float con = max(dot(kcape_air.xyz, NORMAL) * kcape_air.w, 0.0);
		float csp = min(length(kcape_air.xyz), 6.0);
		float clean = cdn * min(con * 0.075, 0.42);
		clean += cdn * 0.0012 * csp * csp * sin(TIME * 11.0 - UV.y * 5.0 + UV.x * 4.0 + kcape_ph) * step(0.01, con);
		clean = max(clean, 0.0);
		VERTEX += NORMAL * (kcape_air.w * clean) + vec3(0.0, 0.9 * clean * clean, 0.0);
	} else if (kcape_wh.z > 0.5) {
		// a cape's grid is its UV (z 1); a skirt's is in CUSTOM2, +1, and 0 on the rest of the piece (z 2: kchar_skirt.gd)
		vec2 cg = kcape_wh.z > 1.5 ? CUSTOM2.xy - 1.0 : UV;
		if (cg.x > -0.5) {
			vec2 cuv = (cg * (kcape_wh.xy - 1.0) + 0.5) / kcape_wh.xy;
			VERTEX += textureLod(kcape_d, cuv, 0.0).xyz;
			NORMAL = normalize(NORMAL + textureLod(kcape_n, cuv, 0.0).xyz);
			if (kcape_wh.z > 1.5) {
				// a skirt's ring is a particle every few columns: each vertex is kept out of the thighs and shins itself
				// (their tapered capsules, kcA / kcB / kcR, and a bent knee's corner), so no leg shows between two particles
				for (int i = 0; i < 4; i++) {
					if (kcA[i].w <= 0.0) {
						continue;
					}
					vec3 sa = kcA[i].xyz;
					vec3 sab = kcB[i].xyz - sa;
					float st = clamp(dot(VERTEX - sa, sab) / max(dot(sab, sab), 1e-8), 0.0, 1.0);
					int sth = i < 2 ? i : i - 2;
					float sbend = clamp(1.0 - dot(normalize(kcB[sth].xyz - kcA[sth].xyz), normalize(kcB[sth + 2].xyz - kcA[sth + 2].xyz)), 0.0, 1.0);
					float sr = mix(kcA[i].w, kcR[i] > 0.0 ? kcR[i] : kcA[i].w, st) + kskirt_pad
						+ 0.04 * sbend * (i < 2 ? smoothstep(0.7, 1.0, st) : 1.0 - smoothstep(0.0, 0.3, st));
					vec3 sd = VERTEX - (sa + sab * st);
					float sl = length(sd);
					if (sl < sr && sl > 1e-5) {
						VERTEX += sd * ((sr - sl) / sl);
					}
				}
			}
			for (int i = 0; i < 4; i++) {
				if (kfeet_a[i].w <= 0.0) {
					continue;
				}
				vec3 fa = kfeet_a[i].xyz;
				vec3 fab = kfeet_b[i].xyz - fa;
				float fr = kfeet_a[i].w;
				for (int k = 0; k < 2; k++) {                       // (twice: the nearest point of a slanting foot moves as the vertex does)
					vec3 fd = VERTEX - (fa + fab * clamp(dot(VERTEX - fa, fab) / max(dot(fab, fab), 1e-8), 0.0, 1.0));
					float fl = length(fd);
					if (fl >= fr || fl < 1e-5) {
						break;
					}
					if (kfeet_b[i].w > 0.5) {
						VERTEX.z -= sqrt(fr * fr - fl * fl + fd.z * fd.z) + fd.z;       // the figure looks along +z
					} else {
						VERTEX += fd * ((fr - fl) / fl);
					}
				}
				float foff = length(VERTEX - (fa + fab * clamp(dot(VERTEX - fa, fab) / max(dot(fab, fab), 1e-8), 0.0, 1.0)));
				foot_over = max(foot_over, FOOT_OVER * (1.0 + step(0.5, kfeet_b[i].w)) * (1.0 - smoothstep(fr, fr + 0.05, foff)));
			}
		}
	}
	kc_push(VERTEX, NORMAL, CUSTOM1.x, CUSTOM1.y);
	v_crease = crease_uv2 ? UV2 : vec2(0.0);
	v_rest_y = CUSTOM1.x;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_foot = clamp(foot_over / FOOT_OVER, 0.0, 1.0);
	if (!IN_SHADOW_PASS && (foot_over > 0.0 || (kcape_over > 0.0 && abs(kcape_wh.z - 1.0) > 0.5))) {
		vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
		vec3 to = eye - VERTEX;
		float away = max(length(to), 1e-4);
		to /= away;
		if (foot_over > 0.0) {
			VERTEX += to * foot_over * smoothstep(0.0, 0.35, dot(NORMAL, to));
		} else {
			float behind = smoothstep(0.05, 0.45, -eye.z / max(length(eye.xz), 1e-4));  // the figure looks along +z
			VERTEX += to * min(kcape_over, 0.3 * away) * behind * smoothstep(0.12, 0.55, UV.y);
		}
	}
}

void fragment() {
	vec2 uv = UV;
	vec2 dx_uv = dFdx(uv);
	vec2 dy_uv = dFdy(uv);
	vec3 q0 = dFdx(VERTEX);
	vec3 q1 = dFdy(VERTEX);
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	if (!FRONT_FACING && !true_inside) {
		N_geom = -N_geom;
	}
	vec3 q1perp = cross(q1, N_geom);
	vec3 q0perp = cross(N_geom, q0);
	vec3 T_vs = q1perp * dx_uv.x + q0perp * dy_uv.x;
	vec3 B_vs = q1perp * dx_uv.y + q0perp * dy_uv.y;
	float det = max(dot(T_vs, T_vs), dot(B_vs, B_vs));
	float sc = det == 0.0 ? 0.0 : sign(dot(cross(q0, q1), N_geom)) * inversesqrt(det);

	// 1. Zero-triangle UV2 procedural edge beveling & arris wear (with gentle dFdx/dFdy fallback when crease_uv2 == false)
	float edge_wear = 0.0;
	float edge_curv = 0.0;
	if (crease_uv2 && edge_bevel > 0.0005) {
		float area2 = dot(cross(q0, q1), N_geom);
		if (abs(area2) > 1e-10) {
			float inv_a = 1.0 / area2;
			vec2 dc_dx = dFdx(v_crease);
			vec2 dc_dy = dFdy(v_crease);
			vec3 gu = q1perp * (dc_dx.x * inv_a) + q0perp * (dc_dy.x * inv_a);
			vec3 gv = q1perp * (dc_dx.y * inv_a) + q0perp * (dc_dy.y * inv_a);
			float lu = length(gu);
			float lv = length(gv);
			float px_m = sqrt(max(dot(q0, q0), dot(q1, q1)));
			float aa_fade = 1.0 - smoothstep(edge_bevel * 0.70, edge_bevel * 2.40, px_m);
			if (aa_fade > 0.001 && (lu + lv) > 1e-4) {
				vec3 tilt = vec3(0.0);
				if (lu > 1e-4) {
					float r_u = min(edge_bevel, 0.34 / lu);
					float d_u = max(0.0, 1.0 - abs(v_crease.x)) / lu;
					float w_u = smoothstep(r_u, 0.0, d_u);
					tilt += (gu / lu) * (sign(v_crease.x) * w_u * 0.72);
					edge_wear = max(edge_wear, w_u);
				}
				if (lv > 1e-4) {
					float r_v = min(edge_bevel, 0.34 / lv);
					float d_v = max(0.0, 1.0 - abs(v_crease.y)) / lv;
					float w_v = smoothstep(r_v, 0.0, d_v);
					tilt += (gv / lv) * (sign(v_crease.y) * w_v * 0.72);
					edge_wear = max(edge_wear, w_v);
				}
				edge_wear *= aa_fade;
				N_geom = normalize(N_geom + tilt * aa_fade);
			}
		}
		edge_curv = edge_wear;
	} else {
		vec3 dnx = dFdx(N_geom);
		vec3 dny = dFdy(N_geom);
		edge_curv = clamp(length(dnx) + length(dny), 0.0, 1.0);
		N_geom = normalize(N_geom - 0.14 * (dnx + dny));
	}
	NORMAL = N_geom;

	// 2. Albedo & Tangent-space Normal + Arm's-Length Micro-Detail (M9/M10)
	vec4 c_samp = texture(tex, uv) * albedo;
	vec3 c = c_samp.rgb;
	// The inside is a lining: the cloth's own colour there (a high mip: the texture's colour round this spot), not the
	// outside's print. Drawn with the outside's stars and trim, the Bus Wizard's bell sleeves showed the far wall's
	// pattern through the cuff and read as see-through (the hero outfit audit, 2026-12-07). Alpha stays the texel's
	if (!FRONT_FACING) {
		c = textureLod(tex, uv, 7.0).rgb * albedo.rgb;
	}

	vec3 n_ts = vec3(0.0, 0.0, 1.0);
	bool has_n = false;
	if (abs(nscale) > 0.001) {
		n_ts = texture(ntex, uv).rgb * 2.0 - 1.0;
		n_ts.xy *= nscale;
		has_n = true;
	}
	float det_k = k_surface.x > 0.001 ? k_surface.x : detail_strength;
	if (detail_layer >= 0.0 && det_k > 0.001) {
		vec2 d_xy = kc_detail(uv * detail_scale, detail_layer, length(VERTEX)) * det_k;
		n_ts = normalize(vec3(n_ts.xy + d_xy, max(n_ts.z, 0.15)));
		has_n = true;
	}
	if (has_n) {
		n_ts = normalize(n_ts);
		if (mesh_tangents && length(TANGENT) > 1e-4) {
			float f_sgn = FRONT_FACING ? 1.0 : -1.0;
			vec3 n_comb = (TANGENT * f_sgn) * n_ts.x + (BINORMAL * f_sgn) * n_ts.y + N_geom * n_ts.z;
			NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_geom;
		} else if (det > 0.0) {
			vec3 n_comb = T_vs * (n_ts.x * sc) - B_vs * (n_ts.y * sc) + N_geom * n_ts.z;
			NORMAL = length(n_comb) > 1e-5 ? normalize(n_comb) : N_geom;
		}
	}

	// 3. ORM, Mip-Variance Specular AA (M2), Arris Edge Wear & Velvet Rim
	float ao_v = 1.0;
	float r_w = rough;
	float p_metal = clamp(metal, 0.0, 1.0);
	float spec_v = 0.50;
	float rim_v = 0.0;
	float rim_tint_v = 0.70;

	if (has_orm) {
		vec3 orm = texture(orm_tex, uv).rgb;
		ao_v = mix(1.0, orm.r, ao_strength);
		float p_rough = orm.g * rough;
		p_metal = clamp(orm.b * metal, 0.0, 1.0);
		float tsz = float(max(textureSize(ntex, 0).x, 512));
		if (dot(mip_var_lo, vec4(1.0)) + dot(mip_var_hi, vec4(1.0)) > 1e-6) {
			p_rough = kc_rough_aa(p_rough, dx_uv, dy_uv, tsz);
		}
		r_w = clamp(p_rough + (crease_uv2 ? 0.0 : edge_curv * mix(0.12, 0.03, p_metal)), 0.05, 1.0);
		float cloth_w = 1.0 - p_metal;
		rim_v = cloth_w * mix(0.12, 0.32, smoothstep(0.04, 0.30, edge_curv) * smoothstep(0.45, 0.90, p_rough));
		rim_tint_v = 0.72;
		spec_v = mix(0.45, 0.68, smoothstep(0.65, 0.18, p_rough));
	} else {
		if (dot(mip_var_lo, vec4(1.0)) + dot(mip_var_hi, vec4(1.0)) > 1e-6) {
			r_w = kc_rough_aa(r_w, dx_uv, dy_uv, 512.0);
		}
		r_w = clamp(r_w + (crease_uv2 ? 0.0 : edge_curv * 0.14), 0.06, 1.0);
		rim_v = (1.0 - p_metal) * mix(0.12, 0.26, smoothstep(0.05, 0.32, edge_curv));
		rim_tint_v = 0.68;
	}

	// Two-tone dye (a preset's "dye2", KCharFigure._garment): the cloth's light ground becomes dye2_ground, its blue
	// accents dye2_accent, each keeping the texture's own shading; metal (the ORM's metallic) is left as it is. Off: as before.
	if (dye2_on) {
		float lum = dot(c, vec3(0.299, 0.587, 0.114));
		float blue_w = dye2_solid ? 0.0 : smoothstep(0.03, 0.12, c.b - max(c.r, c.g));      // a blue accent (the cloth's trim, its sash)
		float cloth_k = 1.0 - smoothstep(0.35, 0.65, p_metal);
		vec3 ground = dye2_ground * clamp(lum / max(dye2_norm, 0.04), 0.0, 1.35);
		vec3 accent = dye2_accent * clamp((lum + 0.18) / 0.40, 0.0, 1.25);
		c = mix(c, mix(ground, accent, blue_w), cloth_k);
	}

	// Physically plausible arris edge wear: polished glint on metal/leather vs soft fuzzy highlight on matte cloth
	if (edge_wear > 0.001) {
		float cloth_w = (1.0 - p_metal) * smoothstep(0.56, 0.84, r_w);
		float hard_w = 1.0 - cloth_w;
		c *= 1.0 + (0.06 * hard_w + 0.035 * cloth_w) * edge_wear;
		r_w = clamp(r_w - 0.05 * edge_wear * hard_w + 0.03 * edge_wear * cloth_w, 0.05, 1.0);
		rim_v += 0.14 * edge_wear * cloth_w;
	}

	// 4. Live World-Synchronized Character Weathering (M7 k_weather; strict zero-op when k_weather.x <= 0.0)
	float kw_str = k_weather.x * weather_mul;
	if (kw_str > 0.0001) {
		float wet = clamp(k_weather.y, 0.0, 1.0) * min(kw_str, 1.25);
		float arid = clamp(k_weather.z, 0.0, 1.0);
		vec3 wn_safe = length(v_wn) > 1e-5 ? normalize(v_wn) : normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
		vec3 wp_n = v_wp + k_world_origin;
		float w_noise = texture(k_weather_noise, vec2(dot(wp_n, KW_A), dot(wp_n, KW_B)) / 3.5).g;

		// Rain: darkens porous cloth/leather & glosses exposed upper surfaces (hats, pauldrons, shoulders)
		if (wet > 0.001) {
			float up_exp = clamp(0.35 + 0.65 * smoothstep(-0.20, 0.65, wn_safe.y) * smoothstep(0.35, 1.45, v_rest_y), 0.0, 1.0);
			float w_hit = wet * up_exp * (0.82 + 0.36 * w_noise);
			float porous = (1.0 - p_metal) * smoothstep(0.22, 0.65, r_w);
			c *= 1.0 - (0.34 * porous + 0.06 * p_metal) * clamp(w_hit, 0.0, 1.0);
			r_w = mix(r_w, max(0.09, r_w * 0.38), clamp(w_hit * (0.60 + 0.40 * up_exp), 0.0, 0.88));
		}

		// Lower-hem & boot weathering from rest height CUSTOM1.x (0.00..0.38 m arid dust; 0.00..0.24 m temperate mire)
		float dust_top = (0.30 + 0.14 * w_noise) * (0.65 + 0.35 * arid);
		if (arid > 0.02 && v_rest_y < dust_top) {
			float hem_band = (1.0 - smoothstep(0.02, dust_top, max(v_rest_y, 0.0))) * arid * min(kw_str, 1.15);
			vec3 trail_dust = mix(vec3(0.33, 0.245, 0.145), vec3(0.46, 0.355, 0.215), w_noise);
			c = mix(c, mix(c * 0.88, trail_dust, 0.72), clamp(hem_band * 0.82, 0.0, 0.78));
			r_w = mix(r_w, 0.94, clamp(hem_band * 0.88, 0.0, 0.92));
		}
		float mire_str = (1.0 - arid) * min(kw_str, 1.1) * (0.35 + 0.65 * clamp(k_weather.y, 0.0, 1.0));
		float mud_top = 0.18 + 0.09 * w_noise;
		if (mire_str > 0.04 && v_rest_y < mud_top) {
			float mud_band = (1.0 - smoothstep(0.015, mud_top, max(v_rest_y, 0.0))) * mire_str * smoothstep(0.25, 0.62, w_noise + 0.22);
			vec3 mire_col = vec3(0.088, 0.068, 0.048);
			c = mix(c, c * 0.55 + mire_col * 0.45, clamp(mud_band * 0.75, 0.0, 0.72));
			r_w = mix(r_w, mix(0.91, 0.34, clamp(k_weather.y, 0.0, 1.0)), clamp(mud_band * 0.80, 0.0, 0.85));
		}
	}

	// 5. Commit PBR or Debug Mode Outputs
	if (debug_mode == 0) {
		ALBEDO = max(c, vec3(0.0));
		AO = ao_v;
		AO_LIGHT_AFFECT = 0.62;
		ROUGHNESS = clamp(r_w, 0.05, 1.0);
		METALLIC = p_metal;
		SPECULAR = spec_v;
		RIM = rim_v;
		RIM_TINT = rim_tint_v;

		if (clearcoat_k > 0.001) {
			float cc_zone = has_orm
				? (1.0 - smoothstep(0.35, 0.75, p_metal)) * (1.0 - smoothstep(0.36, 0.60, r_w))
				: (1.0 - smoothstep(0.35, 0.75, p_metal));
			CLEARCOAT = clearcoat_k * cc_zone;
			CLEARCOAT_ROUGHNESS = clearcoat_rough;
		}
		if (anisotropy_k > 0.001) {
			float an_zone = max(smoothstep(0.35, 0.70, p_metal), 1.0 - smoothstep(0.58, 0.82, r_w));
			ANISOTROPY = anisotropy_k * an_zone;
			ANISOTROPY_FLOW = anisotropy_flow;
		}
		// This shader writes ANISOTROPY, so Godot reckons every garment's highlight with TANGENT and BINORMAL, at an anisotropy of 0 too, and that is
		// right only while they stand square to NORMAL. A normal map, and above all the cloth step's bending, tilt NORMAL away from them: then a weak
		// light drew a white streak, many times too bright, down a fold of rough wool. Squared for silk (anisotropy) and for `matt` cloth. A garment
		// with neither is open to the same (milky spots on the Yonni champion's cape; it hardly shows on a coat the cloth step does not move), and is
		// left as it is only because its looks were judged so
		if ((anisotropy_k > 0.001 || matt_k > 0.0) && length(TANGENT) > 1e-4) {
			TANGENT = normalize(TANGENT - NORMAL * dot(NORMAL, TANGENT));
			BINORMAL = normalize(cross(NORMAL, TANGENT));
		}
		if (dot(backlight_col, vec3(1.0)) > 0.001) {
			BACKLIGHT = backlight_col * (1.0 - p_metal);
		}
		if (has_emissive) {
			EMISSION = texture(etex, uv).rgb * emissive_col;
		}
	} else {
		ALBEDO = vec3(0.0);
		ROUGHNESS = 1.0;
		METALLIC = 0.0;
		SPECULAR = 0.0;
		AO = 1.0;
		RIM = 0.0;
		float h_lam = 0.34 + 0.66 * (0.5 + 0.5 * dot(NORMAL, normalize(vec3(0.32, 0.74, 0.58))));
		if (debug_mode == 1) {
			// Mode 1: Unshaded/Half-Lambert RGB Layer-Segmentation Audit
			EMISSION = debug_rgb * h_lam;
		} else if (debug_mode == 2) {
			// Mode 2: World-space Normal + Bevel + Micro-Detail Visualization
			vec3 wn_v = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz) * 0.5 + 0.5;
			EMISSION = pow(clamp(wn_v, vec3(0.0), vec3(1.0)), vec3(2.2));
		} else if (debug_mode == 3) {
			// Mode 3: Packed ORM Visualization (R=Baked 3D AO, G=Roughness, B=Metallic)
			vec3 orm_v = vec3(ao_v, clamp(r_w, 0.0, 1.0), p_metal);
			EMISSION = pow(clamp(orm_v, vec3(0.0), vec3(1.0)), vec3(2.2));
		} else {
			// Mode 4: UV2 Edge Bevel & Crease Proximity Visualization
			float cr_u = crease_uv2 ? smoothstep(0.62, 1.0, abs(v_crease.x)) : 0.0;
			float cr_v = crease_uv2 ? smoothstep(0.62, 1.0, abs(v_crease.y)) : 0.0;
			float cr_m = crease_uv2 ? max(cr_u, cr_v) : edge_curv;
			vec3 base_d = vec3(0.07, 0.09, 0.13) * h_lam;
			vec3 bev_c = mix(vec3(0.08, 0.80, 0.98), vec3(1.0, 0.84, 0.22), clamp(edge_wear * 1.35, 0.0, 1.0));
			vec3 vis4 = mix(base_d, bev_c, clamp(max(cr_m * 0.58, edge_wear), 0.0, 1.0));
			EMISSION = pow(clamp(vis4, vec3(0.0), vec3(1.0)), vec3(2.2));
		}
	}

#ifdef K_CHAR_CUTOUT
	if (alpha_cut > 0.0) {
		ALPHA = c_samp.a;
		ALPHA_SCISSOR_THRESHOLD = alpha_cut;
		ALPHA_ANTIALIASING_EDGE = 0.2;
		ALPHA_TEXTURE_COORDINATE = uv * vec2(textureSize(tex, 0));
	} else {
		ALPHA = 1.0;
		ALPHA_SCISSOR_THRESHOLD = 0.0;
	}
#endif

	float dull = max(matt_k * smoothstep(0.66, 0.78, r_w), v_foot);
	if (dull > 0.0) {
		dull = min(dull * (1.0 - smoothstep(0.10, 0.65, dot(normalize(NORMAL), VIEW))), 0.85);   // (all of it gone, the crest was a black line)
		ALBEDO *= (1.0 - METALLIC) / max(1.0 - METALLIC * (1.0 - dull), 0.01);
		METALLIC *= 1.0 - dull;
		SPECULAR *= 1.0 - dull;
	}

	// The INSIDE of a garment (a robe's seen up a lifted hem, a sleeve's at the cuff) is in its own shade. Lit as the
	// outside is, with the outside's gloss, back light and rim, a robe lifted by a kick showed its inside as pale sheets
	// that read as see-through (the owner's frames, 2026-11-30): darkening the colour alone did nothing, the pale was
	// the light added on top. Matte, self-shadowed, half the colour
	if (!FRONT_FACING) {
		ALBEDO *= 0.5;
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
		AO = 0.3;
		AO_LIGHT_AFFECT = 1.0;
		BACKLIGHT = vec3(0.0);
		RIM = 0.0;
		if (true_inside) {
			// a lining, under its own light: 0.8 of the outside's diffuse colour (the 0.5 and 0.3 above make up for the outside's light, and
			// drew the inside of a raw-wool shawl black), with neither its metal nor its lacquer
			ALBEDO *= 1.6 * (1.0 - METALLIC);
			AO = 0.55;
			METALLIC = 0.0;
			CLEARCOAT = 0.0;
			ANISOTROPY = 0.0;
		}
	}
	// Push back-faces slightly deeper so folded two-sided cloth/skirts never Z-fight their own outer wall
	vec4 bc = PROJECTION_MATRIX * vec4(VERTEX.xy, VERTEX.z - BACK_DEPTH, 1.0);
	DEPTH = FRONT_FACING ? FRAGCOORD.z : bc.z / bc.w;
}
