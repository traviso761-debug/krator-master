// The foliage card (biomes/GODOT.md, material kind 'leaf'; library hook 'foliage': shaders/lib/foliage.gdshaderinc holds
// the maths, the twin of BIO.foliageHook, core/biome/30-core-foliage.js).
// Instance data from the MultiMesh, packed by krator/biome_import.gd:
//   COLOR           = (r, g, b, c2.r)          instance colour (linear) times the vertex colour; alpha carries c2.r
//   INSTANCE_CUSTOM = (oct(aN).x, oct(aN).y, c2.g, c2.b)
// Colours are linear: read COLOR as it is (no source_color on it). The texture is sRGB: source_color.
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, skip_vertex_transform;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/foliage.gdshaderinc"
#include "res://shaders/lib/lod.gdshaderinc"
#include "res://shaders/lib/season.gdshaderinc"
#include "res://shaders/lib/fire.gdshaderinc"
#include "res://shaders/lib/lampglow.gdshaderinc"   // the street lamps' map at night (krator/lamp_glow.gd)
#include "res://shaders/lib/frost.gdshaderinc"
#include "res://shaders/lib/land_green.gdshaderinc"   // a green leaf of a piece with the grass it stands in (0 outside the open world)
#include "res://shaders/lib/klight.gdshaderinc"   // the sun under the sky's clouds (SHADER-PARITY.md row 1)
// (1: a plant the fire cycle itself drew, the bloom: krator/fire/kburn_cycle.gd; the burn does not touch it)
instance uniform float fire_skip = 0.0;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_tex = true;
uniform vec3 colour = vec3(1.0);         // the material colour (linear)
uniform vec2 uv_repeat = vec2(1.0);         // texture.repeat
uniform vec2 uv_offset = vec2(0.0);         // texture.offset (a card that shows one cell of a library sheet)
uniform bool flip_v = true;                // the texture's flipY: a canvas (true) is uploaded flipped, a DataTexture (false) is not
uniform float alpha_test = 0.42;
uniform float sway_a = 0.06;             // o.swayA
uniform float sway_c = 1.0;              // o.swayW as c + dot(sway_w, position): '1.0' -> c=1; '(-position.y)' -> w=(0,-1,0)
uniform vec3 sway_w = vec3(0.0);
uniform int sway_axis = 0;               // o.axis: which basis column sets the amplitude
uniform bool use_an = false;             // o.aN: the clump's own lighting normal (world space)
uniform bool irid = false;               // o.irid: the prism gum's two colours
uniform float back_light = 0.30;
uniform bool srgb_vcol = false;          // true when GLTFDocument converted glTF COLOR_0 from linear to sRGB
uniform bool coupled_tree = false;       // true on 5-stage/understory trees: locks carrier sway 1:1 with bark.gdshader!
uniform float root_anchor = 0.0;         // >0 on exported crowns over static bark: anchors stem center, flexes outer tips
uniform bool uv2_sway_weight = false;    // true on wood-anchored merged crowns: scales sway by UV2.x (0 at branch, 1 at leaf tip)
uniform float edge_fade_k = 0.0;         // >0 only on flat intersecting cards to soften < 6 deg razor edges (0 on 3D fronds/palms!)
uniform vec2 dist_fade = vec2(0.0);      // (fade_start, fade_end) smooth staggered distance taper (0 = off)
uniform bool thin_turf = false;          // true on fine blade cards (gturf) so far mipmaps never bloat > close-up blades
uniform vec4 sn_k = vec4(0.0);          // o.season: (drop, k, stagger, 0); 0: no season (lib/season.gdshaderinc)
uniform vec3 sn_c = vec3(1.0);          // the dry colour (linear)
uniform vec2 fl_k = vec2(0.0);          // o.season.flush: (k, stagger); 0: no flush
uniform vec3 fl_c = vec3(1.0);          // the flush colour (linear)
// A WHOLE CROWN in one mesh (the Xanadu library's trees, godot/xanadu/xa_flora.gd sets these per part from the mesh's box;
// the defaults leave every other card as it was). crown_c: the crown's centre in the mesh's own frame and, in w, how far a
// card's lighting normal turns toward the outward one from that centre (the crown shaded as a mass, as a painter would);
// crown_b: (the crown's foot, its top, its radius, the depth of its inner shade): the leaves low and deep in the crown, which
// see less sky, darken, the outer shell stays lit
uniform vec4 crown_c = vec4(0.0);
uniform vec4 crown_b = vec4(0.0, 1.0, 1.0, 0.0);
// Merged flower parts carry no per-instance v_c2 in world.glb: petal_irid (xyz: second sheen tint, w: blend strength; 0 off)
// restores two-tone grazing/sun shimmer and a warm nectar throat on tree & meadow flower cards without touching core/export.
uniform vec4 petal_irid = vec4(0.0);
// Raw colour library leaf sheets (such as card.shelfoak / card.beech.southern) normalised on the fly to greyscale luminance so
// every species' vertex tint (forest green, autumn copper-crimson, enchanted purple) colours its crown faithfully (0 = off).
uniform float desat_gain = 0.0;
// Painterly silk-rim grazing sheen and soft distant valley aerial opalescence (0 = off; enabled on Xanadu's dressed flora).
uniform float dream_k = 0.0;
// THE DISTANCE TERMS (Sierra Water's forest.js, MIT; THIRD_PARTY_NOTICES; 0 = off, 1 = Sierra's). Between 33 and 120 m:
// - the texture's mip bias goes from -0.26 (sharper lobes near) to +0.19 on a whole crown, +0.1 on other cards (a calmer
//   silhouette far off). Fine turf (thin_turf) keeps its own.
// - a whole crown (crown_b.w > 0) loses up to 37 % of the sun's direct diffuse, its back-light with it: far off, the shaded
//   interior is most of what a crown shows, and the shadow map no longer resolves it. Near, the cascades and fol_crown_shade
//   already shade it, so the dimming starts at 0 there (Sierra's 9 % floor is left out).
// Sierra's radiance restore (rgb / sqrt(alpha)) is left out: Krator's leaf maps carry the leaf's grey in their clear texels
// (BIO.alphaTex's fill; xanadu/tex: clear 171-198 grey against solid 166-199), so their mips do not darken at the edge
uniform float fol_dist_k = 0.0;
varying float v_fol_int;   // fragment -> light: the share of the sun's direct diffuse a far crown keeps

varying vec3 v_wp;
varying vec3 v_c2;
varying float v_depth;
varying float v_lod;
varying vec3 v_sn_p;
varying float v_sn_h;
varying vec3 v_bn;                        // B1: the leaf's normal in the world, for the back-light's gate
varying vec3 v_gn;                        // True unbent geometric card normal in world space (for front/back mass normal & edge-on fade)
varying vec3 v_nc;                        // Outward dome normal from crown_c in world space (never negated on back faces)
varying float v_dist_alpha;

// B1 (GRAPHICS-TERRAIN-PROPOSAL 12d, 2026-11-23), the twin of BIO.foliageHook's back-light gate (core/biome/30-core-foliage.js;
// core/biome/test-graphics-b.js reads both): d = dot(the leaf's normal, the sun). A face turned from the sun glows (0.65), one
// edge-on to it a little (0.35), one that sees the sun is lit from the front and does not (0)
float fol_back_gate(float d) {
	return clamp(-d * 0.65 + 0.35 * (1.0 - abs(d)), 0.0, 1.0);
}

vec3 fol_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-6 ? v * inversesqrt(l2) : fb;
}

void vertex() {
	// MODEL_MATRIX already holds the instance's transform for a MultiMesh
	vec3 origin = MODEL_MATRIX[3].xyz;
	v_sn_p = VERTEX;                          // the season: the unswayed card, and the instance's hash at its root
	v_sn_h = sn_hash(origin);
	v_dist_alpha = 1.0;

	vec3 local_v = VERTEX;
	if (dist_fade.y > 0.0) {
		float cd = distance(origin, CAMERA_POSITION_WORLD);
		// Per-instance stagger (+- 24 m) breaks up concentric ring boundaries across all biomes!
		float stag = (v_sn_h - 0.5) * 48.0;
		float df = 1.0 - smoothstep(dist_fade.x + stag * 0.6, dist_fade.y + stag, cd);
		v_dist_alpha = df;
		local_v *= mix(0.28, 1.0, df);
		if (df <= 0.002) {
			local_v = vec3(0.0);
		}
	}

	vec3 wp = (MODEL_MATRIX * vec4(local_v, 1.0)).xyz;
	float sc = length(MODEL_MATRIX[sway_axis].xyz);
	// the wind with its gusts at this plant (atmos atm_wind_at: fronts cross the land at 12 m/s; SHADER-PARITY.md row 6)
	vec2 k_w = atm_wind_at(origin.xz);
	if (coupled_tree) {
		// Exact deterministic carrier match to bark.gdshader's UV2.y < -0.5 mode -> 0.000 m branch/foliage drift!
		float root_ph = dot(origin, vec3(0.131, 0.073, 0.117));
		float on = step(1e-4, length(k_w));
		float wk = mix(1.0, max(0.3, length(k_w)), on);
		float h_u = clamp(VERTEX.y, 0.0, 1.0);
		float wg_tree = smoothstep(0.14, 0.72, h_u) * (0.35 + 0.65 * h_u);
		vec3 lean = on * vec3(k_w.x, 0.0, k_w.y) * (0.9 + 0.6 * sin(atm_time * 0.45 + root_ph * 2.1));
		vec3 carrier = vec3(
			sin(atm_time * 0.9 + root_ph),
			0.14 * sin(atm_time * 1.6 + root_ph * 0.6),
			cos(atm_time * 0.7 + root_ph * 1.3)
		) * wk + lean;
		float tip_f = smoothstep(0.10, 0.90, clamp(UV.y, 0.0, 1.0));
		vec3 flutter = vec3(
			sin(atm_time * 3.1 + root_ph * 2.3 + VERTEX.x * 6.0),
			0.45 * cos(atm_time * 2.7 + root_ph * 1.7 + VERTEX.z * 6.0),
			cos(atm_time * 3.4 + root_ph * 1.9 + VERTEX.y * 6.0)
		) * (tip_f * 0.14 * wk);
		wp += sc * (wg_tree * carrier + flutter) * sway_a;
	} else {
		float wg = sway_c + dot(sway_w, VERTEX);
		if (uv2_sway_weight) {
			// Anchor leaf bases directly onto static/bark boughs (UV2.x ~ 0.06) while allowing outer leaf tips to flutter
			wg *= clamp(UV2.x, 0.0, 1.0);
		} else if (root_anchor > 0.0) {
			// Anchor leaf-clump center to branch tip while allowing outer card tips to flutter gently in wind!
			float rad_tip = smoothstep(0.08, 0.52, length(VERTEX));
			wg *= mix(1.0, rad_tip * 0.24, clamp(root_anchor, 0.0, 1.0));
		}
		wp += fol_sway(VERTEX, origin, sc, wg, atm_time, k_w, sway_a);
	}
	v_wp = wp;
	vec3 n;
	vec3 nw_geom = fol_safe_n(mat3(MODEL_MATRIX) * NORMAL, vec3(0.0, 1.0, 0.0));
	v_gn = nw_geom;
	v_nc = vec3(0.0, 1.0, 0.0);
	if (use_an) {
		n = fol_safe_n(oct_decode(INSTANCE_CUSTOM.xy), vec3(0.0, 1.0, 0.0));
	} else {
		n = fol_safe_n(mix(nw_geom, vec3(0.0, 1.0, 0.0), 0.45), vec3(0.0, 1.0, 0.0));
		if (crown_c.w > 0.0) {
			// the crown's outward normal (its centre's, the foot flattened a little so the underside reads as a dome's)
			vec3 off = v_sn_p - crown_c.xyz;
			off.y *= 1.35;
			vec3 nc = fol_safe_n(mat3(MODEL_MATRIX) * off, n);
			v_nc = nc;
			n = fol_safe_n(mix(n, nc, crown_c.w), n);
		}
	}
	v_bn = n;
	v_c2 = vec3(COLOR.a, INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.w);
	v_lod = klod(origin, CAMERA_POSITION_WORLD, INSTANCE_ID);
	if (v_lod > 1.5 || v_dist_alpha <= 0.002) {
		wp = origin;   // past its range: every vertex at the origin, nothing rasterized (lib/lod.gdshaderinc)
	}
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = fol_safe_n((VIEW_MATRIX * vec4(n, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	v_depth = -VERTEX.z;
}

void fragment() {
	vec2 tuv = UV * uv_repeat + uv_offset;   // three's uv transform (repeat, then offset), then its flipY
	vec2 dtx = dFdx(tuv);
	vec2 dty = dFdy(tuv);
	if (klod_drop(v_lod, FRAGCOORD.xy)) {
		discard;
	}
	if (v_dist_alpha < 0.999 && klod_drop(1.0 - v_dist_alpha, FRAGCOORD.xy)) {
		discard;
	}
	// THE SHADOW PASS: only the cut-out decides which texels a leaf darkens. The colour, iridescence, vein normal, AO,
	// back-light and alpha-to-coverage are not read there; drawn anyway they cost the Xanadu meadow's sun ~2.7 ms once
	// the crowns were whole (2026-12-07). The same discards (season, fire) and the same alpha keep the shade where it was
	if (IN_SHADOW_PASS) {
		float sa = has_tex ? texture(albedo_tex, vec2(tuv.x, flip_v ? 1.0 - tuv.y : tuv.y)).a : 1.0;
		if (sn_k.x > 0.0 && sn_discard(v_sn_p, v_sn_h, sn_gone(season_dry, sn_k, v_sn_h))) {
			discard;
		}
		vec3 sc0 = vec3(1.0);
		if (fire_skip < 0.5 && fire_leaf(v_wp, sc0)) {
			discard;
		}
		if (thin_turf) {
			ALPHA = sa * mix(1.48, 0.92, smoothstep(10.0, 85.0, v_depth));
			ALPHA_SCISSOR_THRESHOLD = mix(0.24, alpha_test, smoothstep(12.0, 75.0, v_depth));
		} else {
			ALPHA = fol_far_alpha(sa, v_depth);
			ALPHA_SCISSOR_THRESHOLD = alpha_test;
		}
	} else {
		float fd_k = (fol_dist_k > 0.0 && !thin_turf) ? fol_dist_k : 0.0;
		float fd_d = smoothstep(33.0, 120.0, v_depth);
		float fd_bias = fd_k * mix(-0.26, crown_b.w > 0.0 ? 0.19 : 0.1, fd_d);
		v_fol_int = 1.0 - (crown_b.w > 0.0 ? 0.37 * fd_d * fd_k : 0.0);
		vec4 tx = has_tex ? texture(albedo_tex, vec2(tuv.x, flip_v ? 1.0 - tuv.y : tuv.y), fd_bias) : vec4(1.0);
		vec3 V_dir = fol_safe_n(CAMERA_POSITION_WORLD - v_wp, vec3(0.0, 0.0, 1.0));
		vec3 sdir_w = fol_safe_n(atm_sun_dir, vec3(0.0, 1.0, 0.0));
		vec3 gn_raw = fol_safe_n(v_gn, vec3(0.0, 1.0, 0.0));
		vec3 gn_face = FRONT_FACING ? gn_raw : -gn_raw;
		vec3 N_world;
		if (use_an) {
			// Keep the clump's outward crown normal un-inverted on !FRONT_FACING so back-facing cards never flip upside-down
			vec3 an_w = fol_safe_n(v_bn, vec3(0.0, 1.0, 0.0));
			N_world = fol_safe_n(mix(gn_face, an_w, FRONT_FACING ? 0.78 : 0.62), an_w);
		} else {
			float up_k = petal_irid.w > 0.0 ? (FRONT_FACING ? 0.56 : 0.78) : (FRONT_FACING ? 0.44 : 0.22);
			N_world = fol_safe_n(mix(gn_face, vec3(0.0, 1.0, 0.0), up_k), vec3(0.0, 1.0, 0.0));
			if (crown_c.w > 0.0) {
				vec3 nc_w = fol_safe_n(v_nc, N_world);
				N_world = fol_safe_n(mix(N_world, nc_w, crown_c.w * (FRONT_FACING ? 1.0 : 0.65)), N_world);
			}
		}
		float card_alpha = tx.a;
		float ef_k = max(edge_fade_k, (use_an && dream_k > 0.0) ? 0.5 : 0.0);
		if (ef_k > 0.0 && has_tex) {
			// Only soften extreme < 5.5 deg razor-thin edge-on planes within 55 m (never 14..44% which dissolved palm fronds & lower bough pads!)
			float edge_dot = abs(dot(gn_raw, V_dir));
			card_alpha *= mix(1.0, smoothstep(0.015, 0.095, edge_dot), ef_k * (1.0 - smoothstep(26.0, 62.0, v_depth)));
		}
		vec3 col_raw = max(COLOR.rgb, vec3(0.0));
		vec3 vcol = srgb_vcol ? k_s2l(col_raw) : col_raw;
		vec3 c = vcol * colour;
		if (irid) {
			c = mix(max(v_c2, vec3(0.0)) * colour, c, fol_irid(N_world, V_dir, sdir_w, v_wp, atm_time));
		} else if (petal_irid.w > 0.0) {
			float ir_k = 1.0 - fol_irid(N_world, V_dir, sdir_w, v_wp, atm_time);
			vec3 c_alt = mix(c * vec3(1.18, 1.04, 1.24), petal_irid.xyz, 0.42);
			c = mix(c, c_alt, clamp(ir_k * petal_irid.w, 0.0, 0.85));
		}
		// the season (three: after the ground tint, before the alpha test): the dry colour, the flush colour, the cards gone
		float dry_k = 0.0;
		if (sn_k.y > 0.0) {
			dry_k = sn_dry_k(season_dry, sn_k, v_sn_h);
			c = sn_tint(c, vcol, sn_c, v_sn_h, dry_k);
		}
		if (fl_k.x > 0.0) {
			c = sn_tint(c, vcol, fl_c, v_sn_h, sn_flush_k(season_flush, fl_k, v_sn_h));
		}
		if (sn_k.x > 0.0 && sn_discard(v_sn_p, v_sn_h, sn_gone(season_dry, sn_k, v_sn_h))) {
			discard;
		}
		// a live fire and its burn-regrowth cycle (lib/fire.gdshaderinc; off while fire_on is 0)
		if (fire_skip < 0.5 && fire_leaf(v_wp, c)) {
			discard;
		}
		vec3 tx_lin_f = k_tex(max(tx.rgb, vec3(0.0)));
		float tx_lum = dot(tx_lin_f, vec3(0.2126, 0.7152, 0.0722));
		if (desat_gain > 0.0) {
			tx_lum = clamp(tx_lum * desat_gain, 0.0, 1.15);
			tx_lin_f = vec3(tx_lum);
		}
		// (the leaves about it: the picture sixteen texels across)
		vec3 tx_all = tx_lin_f;
		if (has_tex && land_green.w > 0.0) {
			ivec2 tsz = textureSize(albedo_tex, 0);
			tx_all = k_tex(max(textureLod(albedo_tex, vec2(tuv.x, flip_v ? 1.0 - tuv.y : tuv.y), max(log2(float(max(tsz.x, tsz.y))) - 4.0, 0.0)).rgb, vec3(0.0)));
			if (desat_gain > 0.0) {
				tx_all = vec3(clamp(dot(tx_all, vec3(0.2126, 0.7152, 0.0722)) * desat_gain, 0.0, 1.15));
			}
		}
		vec3 lin_leaf = land_greened_in(clamp(tx_lin_f * c, vec3(0.0), vec3(8.0)), tx_all * c);
		if (dream_k > 0.0) {
			float fr_d = pow(clamp(1.0 - abs(dot(N_world, V_dir)), 0.0, 1.0), 2.1);
			float sun_fw = smoothstep(-0.25, 0.85, dot(-V_dir, sdir_w));
			float day_d = clamp(sdir_w.y * 2.4, 0.0, 1.0);
			vec3 rim_tint = mix(vec3(0.24, 0.35, 0.50), vec3(0.96, 0.72, 0.44), sun_fw);
			lin_leaf += rim_tint * (fr_d * 0.052 * day_d * dream_k * (petal_irid.w > 0.0 ? 1.35 : 1.0));
			float air_t = smoothstep(95.0, 1250.0, v_depth) * dream_k * day_d;
			if (air_t > 0.001) {
				vec3 haze_col = mix(vec3(0.18, 0.27, 0.40), vec3(0.40, 0.34, 0.27), sun_fw * 0.65) * day_d;
				lin_leaf = mix(lin_leaf, haze_col, air_t * 0.15);
			}
		}
		lin_leaf = mix(lin_leaf, FROST_C, frost_k(N_world, v_wp));
		ALBEDO = k_albedo(lin_leaf);
		EMISSION = (fire_skip < 0.5 ? fire_leaf_glow(v_wp) : vec3(0.0)) + lamp_glow(v_wp, N_world, ALBEDO);
		vec3 vn_safe = fol_safe_n((VIEW_MATRIX * vec4(N_world, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
		NORMAL = fol_safe_n(fol_vein_normal(vn_safe, fract(tuv), v_depth), vn_safe);
		ROUGHNESS = mix(0.76, 0.88, dry_k);
		SPECULAR = mix(0.14, 0.08, dry_k);
		if (petal_irid.w > 0.0) {
			ROUGHNESS = 0.62;
			SPECULAR = 0.16;
		} else if (crown_b.w > 0.0) {
			ROUGHNESS = mix(mix(0.80, 0.68, smoothstep(0.08, 0.48, tx_lum)), 0.88, dry_k);
			SPECULAR = mix(0.15, 0.09, dry_k);
		}
		AO = fol_crown_ao(v_sn_p);
		AO_LIGHT_AFFECT = 0.48;
		if (crown_b.w > 0.0) {
			// the crown's own shade: by height in it and by reach from its axis (lib/foliage.gdshaderinc fol_crown_shade), on the
			// ambient light only. Darkening the albedo too, and lighting a card's back face by the crown's outward normal, read
			// muddy in the RTX shots (2026-12-08, xa-look/c6 against c6-nocrown): the leaves lost their edges
			float cs = fol_crown_shade(v_sn_p, crown_c.xyz, crown_b);
			float leaf_cav = mix(0.86, 1.0, smoothstep(0.06, 0.36, tx_lum));
			AO = min(AO, cs) * leaf_cav;
		}
		// far cards keep more of their cut-out (three: diffuseColor.a *= 1 + clamp(d/650, 0, 1.1))
		if (thin_turf) {
			// Prevent reverse-LOD on fine-stroke turf tufts: boost close-up thin blades while capping distant mipmap bloat!
			float near_boost = mix(1.48, 0.92, smoothstep(10.0, 85.0, v_depth));
			ALPHA = card_alpha * near_boost;
			ALPHA_SCISSOR_THRESHOLD = mix(0.24, alpha_test, smoothstep(12.0, 75.0, v_depth));
		} else {
			ALPHA = fol_far_alpha(card_alpha, v_depth);
			ALPHA_SCISSOR_THRESHOLD = alpha_test;
		}
		// alpha to coverage under the project's MSAA: guard untextured / constant-UV solid twigs & petals so calc_mip_level never evaluates log2(0.0) -> NaN
		bool flat_uv = !has_tex || (dot(dtx, dtx) + dot(dty, dty) < 1e-10);
		ALPHA_ANTIALIASING_EDGE = flat_uv ? 0.0 : 0.25;
		ALPHA_TEXTURE_COORDINATE = flat_uv ? (v_wp.xz * 16.0 + vec2(v_wp.y * 8.0)) : tuv * vec2(textureSize(albedo_tex, 0));
		// B1: gated by the leaf's normal: the clump's own (use_an), else the card's turned to the face drawn (as the page does)
		vec3 bn = use_an ? fol_safe_n(v_bn, vec3(0.0, 1.0, 0.0)) : N_world;
		BACKLIGHT = fol_transmittance(lin_leaf, back_light) * fol_back_gate(dot(bn, sdir_w));
		// snow above the ground's snow line, on the crown's upper side (lib/ksnow): a crown holds less than a roof
		float k_sn = ksnow(v_wp, bn.y * 0.5 + 0.5, 0.6);
		ALBEDO = mix(ALBEDO, KSNOW_COLOR, k_sn);
		BACKLIGHT *= 1.0 - k_sn;
		k_specular = SPECULAR;
		k_sun_shade = klight_sun(v_wp);
	}
}

// the engine's light written out (lib/klight), so the sun alone takes the clouds' shade (three: BIO.cloudShade)
void light() {
	vec3 d0 = DIFFUSE_LIGHT;
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
	if (LIGHT_IS_DIRECTIONAL && v_fol_int < 1.0) {
		DIFFUSE_LIGHT = d0 + (DIFFUSE_LIGHT - d0) * v_fol_int;   // the sun's share only (THE DISTANCE TERMS above)
	}
}
