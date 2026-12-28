// Esper's ground (godot/esper/es_ground.gd): the Catch-Bowl ground-layer pack (godot/data/ground_layers/catch-bowl), projected
// from above in world metres. Gravelly reg is the base; dune sand settles on the gentle dry ground (COLOR.g); slickrock and
// scree take the slopes; the ground darkens and greens a little where the river or the leat wets it (COLOR.r). COLOR.b is the
// ring (0 near, .5 mid, 1 far): the detail normals fade out with it. nr textures: rg = tangent normal xy, b = roughness.
// No pow() on possibly-zero bases (pitfalls 14): every weight is products and clamps.
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;
#include "res://shaders/lib/lampglow.gdshaderinc"   // the street lamps' map at night (krator/lamp_glow.gd)
#include "res://shaders/lib/klight.gdshaderinc"   // the sun under the sky's clouds (SHADER-PARITY.md row 1; three: core/world 81-world-terrain.js, ATMOS.cloudShade)

uniform sampler2D tex_base_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_base_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_base_tile = 1.9;
uniform sampler2D tex_sand_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_sand_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_sand_tile = 2.4;
uniform sampler2D tex_rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_rock_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_rock_tile = 4.2;
uniform sampler2D tex_scree_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_scree_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_scree_tile = 1.4;
uniform vec3 wet_tint = vec3(0.55, 0.60, 0.42);   // linear: damp silt with a green cast
// A SITE'S OWN GROUND (Guari's puna: godot/guari.gd): a tint over the whole ground, and a colour the wet ground is drawn
// toward (the bofedales' green, which a multiply on pale turf cannot reach). The defaults change nothing (Esper, Solta, Mantis).
uniform vec3 ground_tint = vec3(1.0, 1.0, 1.0);
uniform vec3 wet_color = vec3(0.10, 0.20, 0.06);   // linear
uniform float wet_mix = 0.0;
// the lakes' beds under the water (see THE LAKES' BEDS below; Greater Xanadu sets 1)
uniform float bed_silt = 0.0;
uniform vec3 bed_silt_color = vec3(0.105, 0.088, 0.062);   // linear: grey-brown silt
uniform vec3 bed_gravel_color = vec3(0.16, 0.15, 0.13);    // linear: pale gravel
// how much the wet ground shines (Esper's damp silt: 0.25); a meadow's wet ground is grass, not a sheet (the valley: 0.05)
uniform float wet_gloss = 0.25;
// THE CLIMATE PASS (Guari's megabreccia, godot/guari.gd; off by default, so Esper, Solta and Mantis are unchanged). The bake's
// three bytes a cell arrive in UV (rain / 4080 mm, (mean temperature + 40) / 63.75) and UV2.x (the block's lithology); past
// the baked rings UV is -1 and the far land's climate is the site's, carried by the lapse rate to the vertex's height.
//   the rock      each block its own: blue-grey basalt and andesite, white limestone and evaporite, rust iron-stained breccia,
//                 the tan matrix, dark basalt (the owner's megabreccia references), on the cliffs, the scree and bare ground
//   the cover     the puna thins where it is cold or dry, and the rock shows through
//   the green     where it is wet and warm (the escarpment's cloud forest edge)
//   the snow      above snow_line (the site's, from the model's cold month), its edge broken by two fields, off the steep faces
uniform float climate_on = 0.0;
uniform float snow_line = 99999.0;
uniform float snow_soft = 140.0;
uniform vec3 snow_color = vec3(0.80, 0.82, 0.88);   // linear
uniform float site_rain = 800.0;
uniform float site_temp = 7.0;
uniform float site_h = 3500.0;
uniform float lapse = 0.0065;
// THE TEMPERATURE OVERLAY (xanadu/xa_climate_hud.gd): every fragment tinted by its air temperature now, the site's mean by the
// lapse rate plus temp_shift (the hour's and the season's warmth, set every frame), banded every 5 degC
uniform float temp_overlay = 0.0;
uniform float temp_shift = 0.0;
vec3 temp_ramp(float t) {
	// the stops of xa_climate_hud.gd temp_colour (sRGB there, linear here)
	vec3 c0 = vec3(0.35, 0.15, 0.55); vec3 c1 = vec3(0.15, 0.30, 0.85); vec3 c2 = vec3(0.20, 0.75, 0.85);
	vec3 c3 = vec3(0.30, 0.75, 0.25); vec3 c4 = vec3(0.95, 0.85, 0.20); vec3 c5 = vec3(0.90, 0.25, 0.10); vec3 c6 = vec3(0.55, 0.05, 0.10);
	vec3 c = c0;
	c = mix(c, c1, smoothstep(-20.0, -5.0, t));
	c = mix(c, c2, smoothstep(-5.0, 5.0, t));
	c = mix(c, c3, smoothstep(5.0, 15.0, t));
	c = mix(c, c4, smoothstep(15.0, 25.0, t));
	c = mix(c, c5, smoothstep(25.0, 35.0, t));
	c = mix(c, c6, smoothstep(35.0, 45.0, t));
	return pow(c, vec3(2.2));
}
// how widely the ground turns to scree and rock with the slope (1: Esper's); a heightfield's cliff is long thin triangles, and a
// sharp threshold on their blended normals draws a sawtooth, so a site of cliffs widens it (the contour then has no edge to kink)
uniform float slope_soft = 1.0;
// the same, widened with distance (a multiple of slope_soft reached between slope_far's two distances, metres; 1: off): the far
// levels' triangles are hundreds of metres across, and their blended normals drew a sawtooth stripe where the threshold's contour
// crossed them (the strip's far skirt took slope_soft 6 in its own material; the regions' levels share one)
uniform float slope_soft_far = 1.0;
uniform vec2 slope_far = vec2(3000.0, 12000.0);
// the scree and rock thresholds moved to steeper ground (in the normal's up): a compressed world's drawn slopes are steeper than
// the real ones they stand for (the Xanadu corridor: about three times), and its grassed hills would draw as rock
uniform float slope_shift = 0.0;
// THE LUMINANCE-KEYED BLEND (Sierra Water, MIT): 0 is off (the plain mix); 1 pushes a transition's weight up to half a band
// toward the brighter texel and squeezes the band to a third, faded out between 60 and 180 m (the mips are flat there)
uniform float lum_blend_k = 0.0;
float lum_blend(float w, vec3 a, vec3 b, float d) {
	float kk = lum_blend_k * (1.0 - smoothstep(60.0, 180.0, d));
	if (kk <= 0.0 || w <= 0.0 || w >= 1.0) {
		return w;
	}
	float la = dot(a, vec3(0.3, 0.5, 0.2));
	float lb = dot(b, vec3(0.3, 0.5, 0.2));
	float dl = clamp((lb - la) / (0.5 * (la + lb) + 0.04), -1.0, 1.0);
	float x = w + kk * 0.5 * dl * 4.0 * w * (1.0 - w);
	float h = 0.5 / (1.0 + 2.0 * kk);
	return smoothstep(0.5 - h, 0.5 + h, x);
}
// the strata (the climate pass): beds of strata_m, in packets, drawn per pixel from the world position on each block's own
// bedding (CUSTOM1: its gradient), so they run straight and unbroken across the triangles
uniform float strata_m = 7.0;
uniform float strata_k = 0.0;
// THE OPAL VALLEY'S CLIFFS (xanadu/xa_opal.gd; the station's strata_palette 2 and 3, shaders/biome_testbed_ground.gdshader):
// inside the valley's mask (L8: 128 + signed distance / 16 m, negative inside; its box in the scene frame) the rock is the
// valley's banded rhyolite, perlitic tuff, Liesegang ironstone and basalt sills, the fire-opal tuff downstream of opal_fire
// (scene x, upper to lower), with pinch-and-swell opal lenses playing colour. Off unless opal_on
uniform float opal_on = 0.0;
uniform sampler2D opal_mask : filter_linear, repeat_disable;
uniform vec4 opal_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform float opal_band = 150.0;
uniform vec2 opal_fire = vec2(13800.0, 12800.0);
// THE TWINS' RANGE (xanadu/xa_twins.gd offset_texture): the relief's height on a grid over twr_box (scene, un-rebased: compared
// with v_w + noise_off), twr_n its nodes; its faces banded basalt. Off unless twr_on
uniform float twr_on = 0.0;
uniform sampler2D twr_tex : filter_linear, repeat_disable;
uniform vec4 twr_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 twr_n = vec2(2.0, 2.0);
uniform float twr_band = 7.6;   // the flows' banding, 34 m on the station / sqrt(20) on the drawn world
uniform vec4 twins_ice_a = vec4(0.0);   // (scene_x, scene_z, inner_r, outer_r): Erebus glacier snow & volcanic basalt
uniform vec4 twins_ice_b = vec4(0.0);   // (scene_x, scene_z, inner_r, outer_r): Shroud-Vale -34 C blue glacier ice
// THE WEST EXPANSION'S GROUND (xanadu/xa_west.gd bind, from the bake's surface_mask and lava; PLAN-WEST-EXPANSION.md): over
// west_box (scene, un-rebased) west_mask r is the bare-rock country (the Rift and its rims: rock and scree show from gentler
// slopes), g the ice (the model's EF climate), b the copper country, whose ice is veined; over west_lava_box west_lava r is
// the Copper-Fissure Vent's lava, g how far it has crusted. Off unless west_on
uniform float west_on = 0.0;
uniform sampler2D west_mask : filter_linear, repeat_disable;
uniform vec4 west_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform sampler2D west_lava : filter_linear, repeat_disable;
uniform vec4 west_lava_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec4 west_vent = vec4(1.0e9, 1.0e9, 1.0, 2.0);   // the open vent: x, z (scene, un-rebased), its cinders to .z, no ice inside .w
uniform float opal_scale = 3.0;   // the bedding's scale against the station's (the drawn world's walls are ~3x its)
uniform float opal_far = 1.0;     // the seams lie uneven and go to their mean under a pixel (--no-opal-far, 0: even, and as hard at any distance)
// THE SE BASINS' VOLCANIC GROUND (openworld/se-basins, the owner 2026-12-22): off unless sbv_on (se_basins_open.gd sets it).
// The maars: sbv_pits (scene x, z, floor radius, rim radius), sbv_pit_h (floor height, the plain's height round it)
uniform float sbv_on = 0.0;
uniform int sbv_pit_count = 0;
uniform vec4 sbv_pits[24];
uniform vec4 sbv_pit_h[24];
// the desert's variety (Esper's pavement, drifts and rust patches: 1); a site whose ground is not a desert turns it down
uniform float desert_variety = 1.0;
// ... and by the climate (the Greater Xanadu SE expansion, 2026-12-21): where the baked rain (v_clim.x, rain / 4080 mm) is under
// desert_arid_mm.x, the variety rises toward desert_arid by desert_arid_mm.y, so the Bowl's and the Catch's floors read as
// desert pavement, drifts and rust while the wet Vale keeps the site's own (0: off, every scene but Greater Xanadu)
uniform float desert_arid = 0.0;
uniform vec2 desert_arid_mm = vec2(420.0, 160.0);
// DESERT VARNISH (2026-12-21, the SE wall's and the Gate's faces drew as smooth pale strata): a dry land's rock faces darken
// under the manganese and iron skin they grow, in streaks down the face. On the faces only, by desert_arid's own dryness
// (never desert_variety's), so a wet region's faces are as they were. The bake's lithology is on a 1 km grid whose slopes never
// reach its dark-face class
uniform vec3 desert_varnish = vec3(0.07, 0.05, 0.04);
uniform float desert_varnish_k = 0.72;
// the puna (the climate pass): its tussock gold and straw, the dark soil and rubble between the clumps, linear
uniform vec3 puna_gold = vec3(0.46, 0.27, 0.035);
uniform vec3 puna_straw = vec3(0.60, 0.46, 0.11);
uniform vec3 puna_olive = vec3(0.22, 0.19, 0.06);
uniform vec3 puna_soil = vec3(0.12, 0.075, 0.045);
// the green of a wetter country over the cover: the rain (mm) where it starts and where it is full, and its share; a humid
// lowland (Xanadu's valley, 1,150 mm and warm) sets a lower range than the puna's default
uniform vec2 green_rain = vec2(1000.0, 2400.0);
uniform float green_k = 0.75;
uniform int perf_off = 0;
// THE FAR RINGS' LIGHTER GROUND (a trial, 2026-12-14; krator/xa_region_ground.gd --far-lite=<lv>): past this eye distance the sward's
// body, the canopy's cells and the relief are left to their means (their own shading gone, their mean darkening kept); the near
// rings fade them out over its last 30 %, the far rings draw a build of this shader with them compiled out. 0: off
uniform float far_lite_d = 0.0;   // the perf gate's ablation (tests/xanadu_open_perf.gd): bit 1 the sward's body, 2 the canopy's cells, 4 the relief, 8 the gullies, 16 the opal
// THE BAKED CELLS (the owner's ruling, 2026-12-11; godot/tools/bake_ground_cells.py, esper/cells/ground_cells.json): the
// sward's and the canopy's nearest cell read from a tile of 128 cells instead of searched per pixel. Layers: 0 the tussocks,
// 1 the bushes (and their shadows), 2 the clumps, 3 the canopy. Unset (every scene but the Xanadu sphere's), the far detail
// does not run
uniform sampler2DArray ground_cells : filter_linear, repeat_enable;
uniform sampler2DArray ground_cells_n : filter_nearest, repeat_enable;
uniform float cells_on = 0.0;
uniform float meadow_var = 0.0;   // 0 off (every scene but the Xanadu sphere's); 1 the green in soft patches and flower drifts
// THE FAR FOREST (the Xanadu sphere's; 0 off, every other scene): past the tree lattice's reach the woods as the ground's own
// canopy, up to the tree line and thinning through a ragged band under it (the climate pass)
uniform float forest_far = 0.0;
uniform vec3 sun_w = vec3(0.0, 1.0, 0.0);   // the way to the sun, world space (xanadu_open.gd sets it each frame): the far sward's bush shadows
uniform float tree_line = 99999.0;                // metres above sea level (the site's climate by the lapse rate: xanadu_open.gd)
uniform float tree_line_soft = 160.0;            // the krummholz band under it
uniform vec2 forest_fade = vec2(900.0, 1700.0);  // the eye distance it comes in over (the lattice's trees thin out to 1.5 km)
uniform float woods_turn = 1.0;     // 0: the ground's patches, the far slopes' gullies and the far woods all squared to the map, the woods' lower line level, and the far sward in even tussocks, as they were to 2026-12-24 (--no-woods-turn)
// THE NEAR BUILD (the perf gate, 2026-12-17; krator/xa_region_ground.gd NEAR_LITE): a chunk wholly nearer the eye than
// forest_fade.x draws a build of this shader with this true, the far forest compiled out. There its share is 0 to the pixel
// (smoothstep of a distance under forest_fade.x), so nothing drawn changes; the compiler no longer sizes the shader for that
// block (1.6-2.0 ms of GPU at Erehwon's city_block, measured against a baseline beside each)
const bool NEAR_BUILD = false;
uniform vec2 forest_low = vec2(-512.0, -470.0);  // the parkland on the lake's flats: none at .x, the woods' full share by .y
uniform float gully_r = 0.0;   // Abora's gullies' reach (krator/xa_region_ground.gd carve_r; centre forest_thin.xy): their floors' colour
uniform vec3 forest_thin = vec3(0.0, 0.0, -1.0); // x, z (scene frame), radius: a ground of scattered trees (Abora's flanks)
// the scene frame's offset from the local one (the floating origin: xanadu_open.gd sets it on a rebase), so the noise fields
// keyed on it stay put when the origin moves
uniform vec2 noise_off = vec2(0.0);
// the rock seen from the side on a face (the climate pass): the rock texture projected three ways, not smeared down the face
uniform float rock_triplanar = 0.0;
// the rock of the land past the baked rings (the climate pass; it carries no rock of its own there): the megabreccia's five
// by a 2 km field unless a site names its own two (far_rock_a.x >= 0: mixed by the same field; the valley's basalt and gneiss)
uniform vec3 far_rock_a = vec3(-1.0);
uniform vec3 far_rock_b = vec3(0.3);
// optional circular skylight hole (x, z, radius_m; radius 0 = disabled; used by Tiguantin Viejo V3)
uniform vec3 skylight_hole = vec3(0.0, 0.0, 0.0);
// optional list of circular skylight holes in scene frame (v_w.xz + noise_off; count 0 = disabled, zero change elsewhere)
uniform int skylight_hole_count = 0;
uniform vec3 skylight_holes[32];
// ROOMS IN A HILLSIDE (krator/xa_region_ground.gd set_house_mask): where houses stand level in a slope the ground is not drawn
// inside their walls. One picture over a town: the distance to the nearest plot's edge, under half inside. box: its corner and
// size in its own axes (size 0: none, no cost elsewhere); o: its origin in the scene frame, whole metres
uniform sampler2D house_mask : filter_linear, repeat_disable, hint_default_white;
uniform vec4 house_mask_box = vec4(0.0);
uniform vec4 house_mask_ax = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 house_mask_o = vec2(0.0);
// THE SALT CRUST (Solta's sabkha; settlements/solta/PLAN.md): 1 - COLOR.a. Esper writes alpha 1, so none of this shows there.
// The crust is the salt_crust layer, whitened and broken into the polygonal ridges a drying sabkha makes (an integer-hash
// Voronoi edge), with damp dark patches where the brine is near the surface
uniform sampler2D tex_salt_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tex_salt_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tex_salt_tile = 3.0;
// THE GREEN POCKET (Mantis; settlements/mantis/PLAN.md section 9): `verdure` 0..1 turns the desert floor toward red-brown loam
// under grass, in patches, where the ground is not rock. A STAND-IN for a savanna-loam layer the region does not have yet
// (core/materials/PROMPTS-NEEDED.md 75). 0 by default: Esper's and Solta's ground is unchanged.
uniform float verdure = 0.0;
uniform float macro_scale = 0.0035;
// THE GROUND'S PICTURES WITHOUT ROWS (2026-12-25). The base's and the sand's are 1.5 to 2.4 m across and repeat square to the map: from
// 40 m up a floor reads as woven cloth, from the ground as rows to the horizon (openworld/se-basins/PLAN.md); and their far copies, 6.3 times
// as large, as rows of 10 m on a long slope. At 1 the ground is cut into bent, ragged cells about as large as the picture, and each begins in
// a corner of its own (own_corner; the near ones out to near_detile_d metres): as many reads as before. No picture is turned, so its bumps
// keep their light. Turf and soil show no border; the sand's picture is stones, and a stone cut in two shows at a walker's feet, where no row
// does: within WHOLE.x metres of the eye it lies whole, and it goes over into its cells by WHOLE.y.
// At 0 (Esper and every scene that does not ask) they repeat. (Until then a second copy, turned and larger, was mixed in by a 9 m noise: half
// of the ground still lay in rows, for two reads more)
uniform float near_detile = 0.0;
uniform float near_detile_d = 260.0;
const vec2 WHOLE = vec2(7.0, 14.0);
uniform float near_mottle = 0.0;      // lighter and darker drifts on the flats, 3 m and 22 m across (the basins' floors ask for them)
uniform int debug_mode = 0;   // 1 macro, 2 sand, 3 wet, 4 base albedo only, 5 normal

varying vec3 v_w;
varying vec4 v_c;
varying vec3 v_n;
varying vec4 v_clim;
varying vec4 v_lith;
varying vec4 v_bed;
// THE TERRACES (the Xanadu corridor, bake_corridor.py): CUSTOM2.x is a vertex's terrace weight; a mesh with no CUSTOM2 reads 0
// and draws none. Their ground is steeper than a cell can step, so the steps are drawn by height: a green tread, then a
// dry-stone riser for the top terrace_riser of every terrace_rise metres, a shadow line at its foot
varying vec4 v_terr;     // y, z, w: the slope's gullies that stand in the land itself (vertex())
uniform float terrace_rise = 2.5;
uniform float terrace_riser = 0.3;
uniform vec3 terrace_tread = vec3(0.085, 0.185, 0.026);   // linear: the paddy's young green, brighter than the sward
uniform vec3 terrace_wall = vec3(0.060, 0.052, 0.040);    // linear: the dry-stone riser, mostly in its own shade

// the geomorph (krator/eh_region_ground.gd geomorph): CUSTOM3.x the parent ring's surface less this one, .y the cell. A ring
// reaches 256 cells from its centre, which stands within a quarter ring (and the 24 m re-plan step) of the eye: by the main
// camera's distance, nothing moves up to 0.655 of the ring (its inner edge, the hole, lies inside that) and every vertex is on
// the parent's surface from 0.725 (its outer edge lies past that). The main camera's, so the shadow pass draws the same ground
uniform float morph_on = 0.0;

#ifdef BIOME_SOILS
#include "res://shaders/lib/near_ground_at.gdshaderinc"      // the ground at a walker's feet (krator/near_ground.gd)
#endif
void vertex() {
	float morph = 0.0;
	if (morph_on > 0.5 && CUSTOM3.y > 0.0) {
		vec3 wv = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		vec3 ce = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
		float ring_e = 256.0 * CUSTOM3.y;
		float dc = max(abs(wv.x - ce.x), abs(wv.z - ce.z));
		morph = smoothstep(0.655 * ring_e, 0.725 * ring_e, dc);
		VERTEX.y += CUSTOM3.x * morph;
	}
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_c = COLOR;
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_clim = vec4(UV, UV2);
	v_lith = CUSTOM0;
	v_bed = CUSTOM1;
	v_terr = CUSTOM2;
#ifdef BIOME_SOILS
	// the gullies that stand here (krator/land_shape.gd; CUSTOM3.z how far, .w how deep in one): the widest to the 16 m ring's end, the small ones
	// to the 8 m ring's; past that they are painted
	v_terr.yzw = CUSTOM3.zwz * (CUSTOM3.y > 12.0 ? vec3(1.0 - morph, 1.0 - morph, 0.0) : vec3(1.0, 1.0, CUSTOM3.y > 6.0 ? 1.0 - morph : 1.0));
	vec3 ng_w = v_w;
	vec4 ng_c = v_c;
	vec3 ng_n = v_n;
	vec4 ng_a = v_clim;
	vec4 ng_t = v_terr;
	VERTEX = ng_vertex(VERTEX, MODEL_MATRIX, ng_w, ng_c, ng_n, ng_a, ng_t);
	v_w = ng_w;
	v_c = ng_c;
	v_n = ng_n;
	v_clim = ng_a;
	v_terr = ng_t;
#endif
}

// the megabreccia's rocks (linear albedo at a mid luminance; the texture's own luminance scales them)
vec3 litho_colour(float u) {
	if (u < 0.28) return vec3(0.16, 0.19, 0.25);   // blue-grey basalt and andesite
	if (u < 0.45) return vec3(0.62, 0.60, 0.56);   // white limestone and evaporite
	if (u < 0.62) return vec3(0.44, 0.17, 0.065);  // rust: iron-stained breccia
	if (u < 0.86) return vec3(0.42, 0.32, 0.21);   // the tan matrix
	return vec3(0.085, 0.085, 0.10);               // dark basalt
}

// an integer hash of the lattice cell: exact, so two cells agree on the corner they share (the fract(sin(x) * 43758) hash
// does not: the compiler forms a neighbour's corner as dot(i, k) + k.x, a few ulps off the neighbour's own dot(i', k), and
// the sine's 43758x gain turns that into a different value, so the noise breaks into hard squares at its lattice)
float hsh(vec2 p) {
	uint h = uint(int(p.x) * 73856093) ^ uint(int(p.y) * 19349663);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}
// ABORA'S GULLIES as the ground cuts them (krator/xa_region_ground.gd gully_cut, on eh_region_ground.gd vnoise and _vh): the same
// lattice hash bit for bit (GDScript's 64-bit products masked to 32 bits are uint's wrap) and the same constants, so the colour
// below finds the floors the mesh has. KEEP IN STEP with gully_cut (xanadu_gully_test.gd compares them)
float gvh(int a, int b, int seed) {
	uint v = uint(a) * 374761393u + uint(b) * 668265263u + uint(seed) * 2147483647u;
	v = (v ^ (v >> 13u)) * 1274126177u;
	return float((v ^ (v >> 16u)) & 16777215u) / 16777215.0;
}
float gvn(float x, float z, int seed) {
	float fx0 = floor(x);
	float fz0 = floor(z);
	int ix = int(fx0);
	int iz = int(fz0);
	float fx = x - fx0;
	float fz = z - fz0;
	float sx = fx * fx * (3.0 - 2.0 * fx);
	float sz = fz * fz * (3.0 - 2.0 * fz);
	float a = gvh(ix, iz, seed);
	float b = gvh(ix + 1, iz, seed);
	float c = gvh(ix, iz + 1, seed);
	float d = gvh(ix + 1, iz + 1, seed);
	return (a + (b - a) * sx) * (1.0 - sz) + (c + (d - c) * sx) * sz;
}
// x: the depth cut (metres), y: how much of it is the floor of a gully (0 on the spurs, 1 on a gully's line)
vec2 gully(vec2 rel, float r) {
	float rd = length(rel);
	if (rd >= r * 1.35 || rd < 80.0) {
		return vec2(0.0);
	}
	float w = (1.0 - smoothstep(r, r * 1.35, rd)) * smoothstep(80.0, 420.0, rd);
	vec2 u = rel / rd;
	float cut = 0.0;
	float flo = 0.0;
	for (int oc = 0; oc < 3; oc++) {
		float nn = oc == 0 ? 24.0 : (oc == 1 ? 60.0 : 150.0);
		float gl = oc == 0 ? 650.0 : (oc == 1 ? 240.0 : 90.0);
		float gd = oc == 0 ? 15.0 : (oc == 1 ? 5.0 : 1.5);
		float k = nn / 6.283185307179586 + rd / gl;
		float tw = (gvn(rd / 300.0, float(oc) * 7.0, 20261130 + 50 + oc) - 0.5) * 0.9 / k;
		float cx = u.x * cos(tw) - u.y * sin(tw);
		float cz = u.x * sin(tw) + u.y * cos(tw);
		float n = gvn(cx * k + 13.0 * float(oc + 1), cz * k + 7.0 * float(oc + 1), 20261130 + 40 + oc);
		float v = abs(n * 2.0 - 1.0);
		float prof = 1.0 - smoothstep(0.0, 0.62, v);
		cut += min(gd, 6.283185307179586 * rd / (2.0 * nn) * 0.055) * prof * prof;   // GULLY_STEEP
		flo = max(flo, prof * (oc == 0 ? 1.0 : (oc == 1 ? 0.7 : 0.35)));
	}
	return vec2(cut * w, flo * w);
}
// the nearest cell of a baked layer at cell coordinates cg: (dv.x, dv.y) its centre's vector over its radius, z |dv|, w its draw
vec4 cell_at(vec2 cg, float layer) {
	vec3 uv = vec3(cg * (1.0 / 128.0), layer);
	vec4 t = textureLod(ground_cells, uv, 0.0);
	return vec4((t.rg - 0.5) * 4.0, t.a * 2.0, textureLod(ground_cells_n, uv, 0.0).b);
}

// hsh's finish on a lattice product (the same bits as hsh)
float hsh_fin(uint h) {
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}
// (GPU, 2026-12-15, godot/krator/GROUND-SHADER-PERF.md: the value noise was a quarter of the ground's time) the four corners'
// products from one each way: int(i + 1) * k is int(i) * k + k in the wrapping arithmetic, so every corner is hsh's to the bit
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint x0 = uint(int(i.x) * 73856093);
	uint x1 = x0 + 73856093u;
	uint z0 = uint(int(i.y) * 19349663);
	uint z1 = z0 + 19349663u;
	float a = hsh_fin(x0 ^ z0);
	float b = hsh_fin(x1 ^ z0);
	float c = hsh_fin(x0 ^ z1);
	float d = hsh_fin(x1 ^ z1);
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// vn and its slope (x: vn, yz: how it climbs along p)
vec3 vnd(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	uint x0 = uint(int(i.x) * 73856093);
	uint x1 = x0 + 73856093u;
	uint z0 = uint(int(i.y) * 19349663);
	uint z1 = z0 + 19349663u;
	float a = hsh_fin(x0 ^ z0);
	float b = hsh_fin(x1 ^ z0) - a;
	float c = hsh_fin(x0 ^ z1) - a;
	float e = hsh_fin(x1 ^ z1) - a - b - c;
	return vec3(a + b * u.x + (c + e * u.x) * u.y, 6.0 * f * (1.0 - f) * (vec2(b, c) + e * u.yx));
}

// THE PATCHES (woods_turn). A noise of values cut at a level shows its lattice, and the plain look's all lay square to the map: bare soil in
// squares of 290 and 77 m, turf and snow in a soldier's camouflage, the far slopes' gullies like a circuit board (2026-12-25). Now the large
// sizes' lattice is turned one way and the small ones' another, each bent by a third of its cell, and they are read at the scene's own place,
// so they lie still when the origin moves. a: the place in cells as it was read; f: cells to the metre, for the origin's own way (0 where a
// has it); t: the turn. (Nothing of it is kept from one noise to the next: the shader is at its bar of registers)
const vec2 PATCH_A = vec2(0.8572, 0.5150);     // the large sizes' turn, 31 degrees (cosine, sine)
const vec2 PATCH_B = vec2(0.9063, -0.4226);    // the small ones', -25
vec2 patch_at(vec2 a, float f, vec2 t) {
	if (woods_turn > 0.5) {
		a += noise_off * f;
		a = vec2(a.x * t.x - a.y * t.y, a.x * t.y + a.y * t.x);
		a += 0.30 * sin(a.yx * 2.0 + vec2(0.7, 2.1));
	}
	return a;
}
float patch(vec2 a, float f, vec2 t) {
	return vn(patch_at(a, f, t));
}

// One size of the far sward's swells (THE SWARD'S BODY, below) at q, px the metres a pixel covers. s: how wide in metres, how much it
// lights and darkens the grass, from which level of its noise, how far it leans it to the sun; t: which way it lies (cosine, sine),
// turned against the map and the others. x: the tone, yz: the lean. (No loop over an array of them: an index that is not a constant
// keeps Godot from shortening the whole shader before the driver has it)
vec3 swell(vec2 q, float px, vec4 s, vec2 t) {
	vec2 r = vec2(-t.y, t.x);
	vec3 n = vnd(vec2(dot(q, t), dot(q, r)) / s.x + vec2(3.1, 1.7) * s.x);
	return vec3((n.x - s.z) * s.y, -(t * n.y + r * n.z) * s.w) * (1.0 - smoothstep(0.25, 0.9, px / s.x));
}
// tests/xanadu_terrain_rules_test.gd reads them here
const vec4 SWELL_A = vec4(1.0, 0.34, 0.34, 0.22);
const vec4 SWELL_B = vec4(2.4, 0.26, 0.50, 0.20);
const vec4 SWELL_C = vec4(5.3, 0.18, 0.50, 0.16);
const vec4 SWELL_D = vec4(12.0, 0.12, 0.50, 0.10);
const vec2 SWELL_A_TO = vec2(0.8525, 0.5227);
const vec2 SWELL_B_TO = vec2(0.9131, -0.4078);
const vec2 SWELL_C_TO = vec2(0.4976, 0.8674);
const vec2 SWELL_D_TO = vec2(0.9877, 0.1564);

#ifdef BIOME_SOILS
// THE BIOMES' SOILS: krator/biome_soils.gd draws the ground with a build of this file that defines BIOME_SOILS. Without it every
// #else below is the ground as it was (tests/xanadu_terrain_rules_test.gd) but for the marks of a grid, which are cured with and without it:
// Opal's seams (opal_far), the patches, the far slopes' gullies, the far woods and the far sward (woods_turn)
#include "res://shaders/lib/biome_soils.gdshaderinc"

#endif
// (near_detile) the corner of its picture a place begins in, 0 to 1 each way: one for each cell of 1 / f metres
vec2 own_corner(vec2 w, float f) {
	vec2 a = (w + noise_off) * f;
	a = vec2(a.x * PATCH_A.x - a.y * PATCH_A.y, a.x * PATCH_A.y + a.y * PATCH_A.x);
	a += 0.30 * sin(a.yx * 2.0 + vec2(0.7, 2.1));
	a += 0.07 * sin(a.yx * 14.0);
	a = floor(a + 0.03 * sin(a.yx * 41.0 + vec2(1.0, 2.0)));
	float h = hsh_fin(uint(int(a.x) * 73856093) ^ uint(int(a.y) * 19349663));
	return vec2(h, fract(h * 4096.0));
}

// a normal-roughness tap that moves to the set's mean by far (0 near, 1 far); the mean is the last mip
vec4 nr_tap(sampler2D s, vec2 uv, vec2 dx, vec2 dy, float far) {
	vec4 m = far > 0.0 ? textureLod(s, uv, 16.0) : vec4(0.0);
	return far < 1.0 ? mix(textureGrad(s, uv, dx, dy), m, far) : m;
}

// THE WEST'S MASKS at a place (scene, un-rebased; 0 beyond their boxes and wherever there is no west). Each is read where it is wanted
// and not carried through the shader: the card holds so many registers a pixel, and past a line it draws the whole ground a quarter slower
vec3 west_at(vec2 q) {
	vec2 u = (q - west_box.xy) / (west_box.zw - west_box.xy);
	if (u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) {
		return textureLod(west_mask, u, 0.0).rgb;
	}
	return vec3(0.0);
}

// the lava bed there, and how far it has crusted
vec2 west_lava_at(vec2 q) {
	vec2 w = (q - west_box.xy) / (west_box.zw - west_box.xy);
	vec2 u = (q - west_lava_box.xy) / (west_lava_box.zw - west_lava_box.xy);
	if (w.x > 0.0 && w.x < 1.0 && w.y > 0.0 && w.y < 1.0 && u.x > 0.0 && u.x < 1.0 && u.y > 0.0 && u.y < 1.0) {
		return textureLod(west_lava, u, 0.0).rg;
	}
	return vec2(0.0, 1.0);
}

float west_cracks(vec2 q) { return vn(q * 0.09 + vec2(4.0, 9.0)) * 0.6 + vn(q * 0.31 + vec2(6.0, 2.0)) * 0.4; }

// past the lava mesh's reach the cracks' glow, so the flow still reads from the next valley
vec3 west_glow_at(vec2 q, float eye) {
	vec2 l = west_lava_at(q);
	if (l.x <= 0.02) {
		return vec3(0.0);
	}
	float heat = (1.0 - l.y) * smoothstep(0.55, 0.95, l.x);
	vec3 g = mix(vec3(0.42, 0.030, 0.002), vec3(1.0, 0.26, 0.03), heat) * heat * mix(smoothstep(0.50, 0.72, west_cracks(q)), 0.35, smoothstep(300.0, 1800.0, eye)) * 2.2;
	// (by the crater the lake's mesh stands in its rampart: the floor round it is cold cinder up close)
	return g * mix(1.0, smoothstep(700.0, 2200.0, eye), step(distance(q, west_vent.xy), 330.0));
}

void fragment() {
	if (skylight_hole.z > 0.0 && length(v_w.xz - skylight_hole.xy) < skylight_hole.z) {
		discard;
	}
	if (skylight_hole_count > 0) {
		vec2 sh_xz = v_w.xz + noise_off;
		int sh_n = min(skylight_hole_count, 32);
		for (int sh_i = 0; sh_i < sh_n; sh_i++) {
			if (length(sh_xz - skylight_holes[sh_i].xy) < skylight_holes[sh_i].z) {
				discard;
			}
		}
	}
	if (house_mask_box.z > 0.0) {
		vec2 hm_d = v_w.xz + (noise_off - house_mask_o);
		vec2 hm_p = vec2(dot(hm_d, house_mask_ax.xy), dot(hm_d, house_mask_ax.zw)) - house_mask_box.xy;
		if (hm_p.x > 0.0 && hm_p.y > 0.0 && hm_p.x < house_mask_box.z && hm_p.y < house_mask_box.w
				&& textureLod(house_mask, hm_p / house_mask_box.zw, 0.0).r < 0.5) {
			discard;
		}
	}
	// camera-tiled coordinates keep the texture lookups precise far from the origin (pitfalls 14)
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 1024.0) * 1024.0;
	vec2 p = v_w.xz - cam_tile;
	float up = clamp(v_n.y, 0.0, 1.0);
	// A SHEER TRIANGLE IS ROCK (2026-12-16, the owner: "texture smearing up/down the cliffside" at the dam): a wall standing
	// sheer in one cell of the grid is drawn by tall triangles from a grassed vertex at its brink or foot (whose normal saw half
	// the step) down the face, and the grass ran down them in spikes, its colour interpolated 300 m. Where the triangle itself
	// stands steeper than about 55 degrees, its own face's slope classes it (the vertices' only where they are steeper still)
	vec3 fn3 = cross(dFdx(v_w), dFdy(v_w));
	float face_up = abs(fn3.y) / max(length(fn3), 1.0e-6);
	if (rock_triplanar > 0.5) {
		up = min(up, mix(up, face_up, smoothstep(0.58, 0.40, face_up)));
	}
	float eye_d0 = length(v_w - INV_VIEW_MATRIX[3].xyz);
#ifdef BIOME_SOILS
	// THE BIOMES' OWN GROUND, first of all: what is worked out before it is held all through it, and past 95 registers a pixel the card
	// runs fewer of them at once and draws the ground a quarter slower. (The 4 mm: a place on a texel's very edge is on one side of it)
	vec3 broad = bs_vng((v_w.xz + noise_off) * macro_scale, 0.0) * 0.6;      // (the scene's place, so the bounds it moves stay put through a rebase)
	vec3 broad2 = bs_vng((v_w.xz + noise_off) * macro_scale * 3.7, 0.0) * 0.4;
	broad = vec3(broad.x + broad2.x, (broad.yz + 3.7 * broad2.yz) * macro_scale);
	float macro = broad.x;
	BsGround bs = bs_ground(vec3(p.x, v_w.y, p.y), vec3(v_w.x + (noise_off.x + 0.004), v_w.y, v_w.z + (noise_off.y + 0.004)), dFdx(v_w) * NG_SHARP, dFdy(v_w) * NG_SHARP, v_n, up,
		clamp(v_c.r, 0.0, 1.0), eye_d0, (1.0 - clamp(v_c.b * 1.4, 0.0, 1.0)) * (1.0 - smoothstep(25.0, 140.0, eye_d0)), broad, v_clim.w);
#endif
	k_sun_shade = klight_sun(v_w);
#ifdef BIOME_SOILS
	// (where the sun only grazes a wall the shadow map cannot tell lit from dark, and drew it in dots; the light is all but gone there)
	k_sun_shade *= mix(smoothstep(0.0, 0.17, dot(v_n, sun_w)), 1.0, smoothstep(0.60, 0.80, v_n.y));
	vec4 ng = ng_light(v_w, INV_VIEW_MATRIX[3].xyz);
	k_sun_shade *= ng.z;
#endif
	float soft = slope_soft * mix(1.0, slope_soft_far, smoothstep(slope_far.x, slope_far.y, length(v_w - INV_VIEW_MATRIX[3].xyz)));
	// the west expansion's masks (0 everywhere else): in the bare-rock country the drawn world's slope shift (which keeps its
	// hills grassed) is taken back and the far softening halved, so the Rift's walls stand as rock over scree
	float s_shift = slope_shift;
	if (west_on > 0.5) {
		float bare = west_at(v_w.xz + noise_off).r;
		s_shift -= 0.115 * bare;
		soft = mix(soft, min(soft, slope_soft), bare * 0.7);
	}
	float steep = clamp((0.93 - s_shift - up) / (0.12 * soft), 0.0, 1.0);
	float rocky = clamp((0.80 - s_shift - up) / (0.15 * soft), 0.0, 1.0);
#ifdef BIOME_SOILS
	float sand = 0.0;
#else
	float macro = patch(v_w.xz * macro_scale, macro_scale, PATCH_A) * 0.6 + patch(v_w.xz * macro_scale * 3.7, macro_scale * 3.7, PATCH_B) * 0.4;
	float sand = smoothstep(0.35, 0.75, macro * (0.55 + 0.45 * v_c.g)) * (1.0 - steep);
#endif
	// THE WIDER DESERT'S VARIETY (the owner, 2026-11-30: "it's very montonous"). Two coarser fields (about 900 m and 160 m)
	// make the flats read as country, not one sheet: dark desert pavement where the wind took the sand off the gravel
	// (varnished stone, browner), pale drifted sand in the low lee ground, ruddy iron-stained patches. And the textures'
	// repeat is broken at distance by blending each with itself at 6.3x its scale (anti-tiling).
	float far_k = smoothstep(40.0, 260.0, eye_d0) * 0.55;
#ifdef BIOME_SOILS
	float lf = far_lite_d > 0.0 ? 1.0 - smoothstep(0.7 * far_lite_d, far_lite_d, eye_d0) : 1.0;
	vec3 alb = bs.alb;
	vec4 nr = vec4(0.5, 0.5, bs.rough, 1.0);
#ifdef BIOME_SOILS_MAPS
	vec3 a_base = bs.dbg;
#else
	vec3 a_base = vec3(0.0);
#endif
	float pave = 0.0;
	float drift = 0.0;
	float ruddy = 0.0;
#else
	float lf = far_lite_d > 0.0 ? 1.0 - smoothstep(0.7 * far_lite_d, far_lite_d, eye_d0) : 1.0;
	float pave = 0.0;
	float drift = 0.0;
	float ruddy = 0.0;
	float dvar = desert_variety;
	float arid_k = 0.0;
	if (desert_arid > 0.0 && v_clim.x > 0.0005) {   // a cell with no climate (rain byte 0, or -1 past the rings) is not a desert
		arid_k = desert_arid * smoothstep(desert_arid_mm.x / 4080.0, desert_arid_mm.y / 4080.0, v_clim.x);
		dvar = max(dvar, arid_k);
	}
	if (dvar != 0.0) {
		float m2 = patch(v_w.xz * 0.0011 + vec2(17.0, 5.0), 0.0011, PATCH_A) * 0.6 + patch(v_w.xz * 0.0062 + vec2(3.0, 41.0), 0.0062, PATCH_B) * 0.4;
		pave = smoothstep(0.56, 0.80, m2) * (1.0 - steep) * dvar;
		drift = smoothstep(0.34, 0.12, m2) * (1.0 - steep) * dvar;
		ruddy = smoothstep(0.62, 0.86, patch(v_w.xz * 0.0021 + vec2(31.0, 9.0), 0.0021, PATCH_A)) * dvar;
	}
	sand = clamp(sand + drift * 0.55 - pave * 0.6, 0.0, 1.0);
	// THE TAPS BY WEIGHT (GPU, 2026-12-15, godot/krator/GROUND-SHADER-PERF.md): a set is read only where its weight in the mix
	// below is above zero (a skipped set's mix weight is exactly 0, so nothing changes). Explicit gradients, so a tap inside a
	// branch filters as it did outside it (implicit derivatives are undefined in non-uniform control flow)
	vec2 pdx = dFdx(p);
	vec2 pdy = dFdy(p);
	float w_scree = steep * (1.0 - rocky);
	bool need_rock = rocky > 0.0;
	bool need_low = rocky < 1.0;
	bool need_scree = need_low && w_scree > 0.0;
	bool need_flat = need_low && w_scree < 1.0;
	bool need_sand = need_flat && sand > 0.0;
	bool need_base = (need_flat && sand < 1.0) || debug_mode == 4;
	// past the detail normal's reach (140 m) a normal-roughness tap gives only its roughness: from 150 to 220 m it moves to the
	// set's mean (its last mip, one texel), so the far ground pays no anisotropic tap for a channel it shows only as gloss
	float nr_far = smoothstep(150.0, 220.0, eye_d0);
	vec2 own = near_detile > 0.5 && eye_d0 < near_detile_d ? own_corner(v_w.xz, 0.625) : vec2(0.0);
	vec3 a_base = vec3(0.0);
	vec3 a_sand = vec3(0.0);
	vec3 a_rock = vec3(0.0);
	vec3 a_scree = vec3(0.0);
	vec4 n_base = vec4(0.0);
	vec4 n_sand = vec4(0.0);
	vec4 n_rock = vec4(0.0);
	vec4 n_scree = vec4(0.0);
	if (need_base) {
		float it = 1.0 / tex_base_tile;
		a_base = textureGrad(tex_base_albedo, p * it + own, pdx * it, pdy * it).rgb;
		n_base = nr_tap(tex_base_nr, p * it + own, pdx * it, pdy * it, nr_far);
		if (far_k > 0.0) {
			float itf = it / 6.3;
			vec2 u = p * itf + (near_detile > 0.5 ? own_corner(v_w.xz, 0.1) : vec2(0.0));
			a_base = mix(a_base, textureGrad(tex_base_albedo, u, pdx * itf, pdy * itf).rgb, far_k);
		}
	}
	if (need_sand) {
		float it = 1.0 / tex_sand_tile;
		own = eye_d0 < WHOLE.x ? vec2(0.0) : own;
		a_sand = textureGrad(tex_sand_albedo, p * it + own, pdx * it, pdy * it).rgb;
		n_sand = nr_tap(tex_sand_nr, p * it + own, pdx * it, pdy * it, nr_far);
		if (near_detile > 0.5 && eye_d0 > WHOLE.x && eye_d0 < WHOLE.y) {
			float k = smoothstep(WHOLE.y, WHOLE.x, eye_d0);
			a_sand = mix(a_sand, textureGrad(tex_sand_albedo, p * it, pdx * it, pdy * it).rgb, k);
			n_sand = mix(n_sand, textureGrad(tex_sand_nr, p * it, pdx * it, pdy * it), k);
		}
		if (far_k > 0.0) {
			float itf = it / 6.3;
			vec2 u = p * itf + (near_detile > 0.5 ? own_corner(v_w.xz, 0.1) : vec2(0.0));
			a_sand = mix(a_sand, textureGrad(tex_sand_albedo, u, pdx * itf, pdy * itf).rgb, far_k);
		}
	}
	if (need_scree) {
		float it = 1.0 / tex_scree_tile;
		a_scree = textureGrad(tex_scree_albedo, p * it, pdx * it, pdy * it).rgb;
		n_scree = nr_tap(tex_scree_nr, p * it, pdx * it, pdy * it, nr_far);
	}
	if (need_rock) {
		float it = 1.0 / tex_rock_tile;
		a_rock = textureGrad(tex_rock_albedo, p * it, pdx * it, pdy * it).rgb;
		n_rock = nr_tap(tex_rock_nr, p * it, pdx * it, pdy * it, nr_far);
	}
	// THE EDGES BY THE TEXTURES' LIGHT (Sierra Water's pebble blend, MIT; THIRD_PARTY_NOTICES): with lum_blend_k > 0 each
	// set's weight is pushed toward the set whose texel is brighter (the stones' tops, the tufts) and sharpened, so grass meets
	// shingle and rock along the textures' own light and dark, not as a soft gradient. A weight of 0 or 1 stays 0 or 1, so the
	// taps skipped by weight above are still never read. lum_blend_k = 0 is the plain mix
	float w_sand = lum_blend(sand, a_base, a_sand, eye_d0);
	vec3 alb = mix(a_base, a_sand, w_sand);
	if (near_mottle > 0.5) {
		float mot = 0.6 * patch(v_w.xz * 0.31 + vec2(5.0, 17.0), 0.31, PATCH_A) + 0.4 * patch(v_w.xz * 0.045 + vec2(29.0, 7.0), 0.045, PATCH_B);
		alb *= mix(1.0, 0.84 + 0.32 * mot, 1.0 - steep);
	}
	vec4 nr = mix(n_base, n_sand, w_sand);
	alb = mix(alb, alb * vec3(0.62, 0.53, 0.45), pave * 0.62);
	alb = mix(alb, alb * vec3(1.10, 1.06, 0.98), drift * 0.45);
	alb = mix(alb, alb * vec3(1.13, 0.91, 0.76), ruddy * 0.40);
	float w_scr = lum_blend(steep * (1.0 - rocky), alb, a_scree, eye_d0);
	alb = mix(alb, a_scree, w_scr);
	nr = mix(nr, n_scree, w_scr);
	float w_rk = lum_blend(rocky, alb, a_rock, eye_d0);
	alb = mix(alb, a_rock, w_rk);
	nr = mix(nr, n_rock, w_rk);
#endif
	float wet = clamp(v_c.r, 0.0, 1.0) * (1.0 - rocky) * (climate_on > 0.5 ? smoothstep(0.86, 0.96, up) : 1.0);
#ifdef BIOME_SOILS
	wet = smoothstep(0.30, 0.55, wet * (1.0 + 3.0 * bs.slow));      // (its edge as ragged as the soils': from vertex to vertex it is a smear)
	float hollow = 0.0;      // the rills' floors, where snow stays longest
#endif
	float snow = 0.0;
	float forest_k = 0.0;
vec2 forest_tilt = vec2(0.0);
	vec2 relief_t = vec2(0.0);   // the far slopes' gullies and spurs tilting the normal (world xz)
	float relief_dbg = 0.0;
	vec2 sward_t = vec2(0.0);    // the far sward's tussocks and bushes tilting the normal (world xz)   // the far canopy's crowns and groves tilting the normal (world xz), scaled by forest_k at the end
	vec3 forest_dbg = vec3(0.0);   // debug_mode 10: the far forest's share, under the line, the fade
	float twr_k = 0.0;             // the Twins' relief's share (twr_*)
	if (climate_on > 0.5) {
		float rain = site_rain;
		float temp = site_temp - lapse * (v_w.y - site_h);
		float lit = 0.0;
		if (v_clim.x >= 0.0) {
			rain = v_clim.x * 4080.0;
			temp = v_clim.y * 63.75 - 40.0;
			lit = v_clim.z;
		} else {
			lit = vn(v_w.xz * 0.00045 + vec2(41.0, 17.0));
		}
#ifdef BIOME_SOILS
		vec3 rockc = bs.rockc;
		float rgrain = bs.grain;
		alb -= rockc * bs.rock;      // (the opal seams below are laid on the rock the soils drew, and it goes back on after them)
#else
		float lum = dot(alb, vec3(0.3, 0.5, 0.2));
		float grain = clamp(lum / 0.30, 0.55, 1.6);
		float rgrain = grain;
		float face_w = max(rocky, steep);
		vec3 wdx = dFdx(v_w);   // (outside the branch: derivatives only in uniform control flow)
		vec3 wdy = dFdy(v_w);
		if (rock_triplanar > 0.5 && face_w > 0.0) {
			// the rock texture's grain on a face from the side: x-y and z-y projections weighted by the normal (only on a face:
			// its weight is max(rocky, steep), so on the flats the grain is the plain one)
			vec3 bw = pow(abs(v_n), vec3(4.0));
			bw /= (bw.x + bw.y + bw.z);
			float it = 1.0 / tex_rock_tile;
			wdx *= it;
			wdy *= it;
			vec3 tx = textureGrad(tex_rock_albedo, v_w.zy * it, wdx.zy, wdy.zy).rgb;
			vec3 tz = textureGrad(tex_rock_albedo, v_w.xy * it, wdx.xy, wdy.xy).rgb;
			// past ~120 m the tile (tex_rock_tile, a few metres) spans a few pixels and its grain repeated as even stripes up a
			// tall face (the owner, 2026-12-15: the dam gorge's wall "repetitive at a certain distance"): there it moves to a
			// grain seven times larger, offset, so nothing repeats at the pixel's scale
			float gfar = smoothstep(120.0, 420.0, length(v_w - INV_VIEW_MATRIX[3].xyz));
			if (gfar > 0.0) {
				float i7 = 1.0 / 7.0;
				vec2 o7 = vec2(0.37, 0.61);
				tx = mix(tx, textureGrad(tex_rock_albedo, v_w.zy * it * i7 + o7, wdx.zy * i7, wdy.zy * i7).rgb, gfar);
				tz = mix(tz, textureGrad(tex_rock_albedo, v_w.xy * it * i7 + o7, wdx.xy * i7, wdy.xy * i7).rgb, gfar);
			}
			vec3 ty = need_rock ? a_rock : textureGrad(tex_rock_albedo, p * it, pdx * it, pdy * it).rgb;
			float tl = dot(tx * bw.x + ty * bw.y + tz * bw.z, vec3(0.3, 0.5, 0.2));
			rgrain = mix(grain, clamp(tl / 0.30, 0.45, 1.7), face_w);
		}
		vec3 rockc = (v_lith.a > 0.5 ? v_lith.rgb : (far_rock_a.x >= 0.0 ? mix(far_rock_a, far_rock_b, smoothstep(0.25, 0.75, lit)) : litho_colour(lit))) * rgrain;
		if (rock_triplanar > 0.5 && face_w > 0.3) {
			// A FACE'S OWN MOTTLE (2026-12-15, the owner: a gorge's 300 m wall read as rippled water): every field above is laid
			// from above (xz), constant down a sheer face, so its colour ran in vertical streaks; a two-scale mottle laid on the
			// face itself (across it, and up it) breaks them
			vec2 hn = v_n.xz;
			float hl = length(hn);
			vec2 ht = hl > 1.0e-3 ? vec2(-hn.y, hn.x) / hl : vec2(1.0, 0.0);
			vec2 fq = vec2(dot(v_w.xz, ht), v_w.y);
			float fm = 0.6 * vn(fq * vec2(0.017, 0.026) + vec2(3.1, 8.3)) + 0.4 * vn(fq * vec2(0.07, 0.11) + vec2(9.7, 1.9));
			rockc *= mix(1.0, 0.76 + 0.48 * fm, smoothstep(0.3, 0.8, face_w));
		}
		if (arid_k > 0.0 && desert_varnish_k > 0.0) {
			// the varnish's streaks: narrow across the face, long down it, broken into runs. Laid on the fixed world axes
			// (blended by the normal), never on a tangent from the pixel's own normal: v_w is kilometres from the origin, so
			// a tangent that wobbles with the normal swings dot(v_w, t) by hundreds of metres and drew wood-grain swirls
			vec2 aw = pow(abs(v_n.xz) + vec2(1.0e-4), vec2(6.0));
			aw /= (aw.x + aw.y);
			float sx = 0.7 * vn(vec2(v_w.z * 0.21, v_w.y * 0.012) + vec2(7.0, 13.0)) + 0.3 * vn(vec2(v_w.z * 0.05, v_w.y * 0.02) + vec2(2.0, 5.0));
			float sz = 0.7 * vn(vec2(v_w.x * 0.21, v_w.y * 0.012) + vec2(11.0, 3.0)) + 0.3 * vn(vec2(v_w.x * 0.05, v_w.y * 0.02) + vec2(4.0, 9.0));
			float st = aw.x * sx + aw.y * sz;
			float vk = arid_k * desert_varnish_k * smoothstep(0.2, 0.7, face_w) * smoothstep(0.48, 0.72, st);
			rockc = mix(rockc, desert_varnish * rgrain, vk);
		}
		if (strata_k > 0.001 && strata_k * smoothstep(0.15, 0.6, face_w) > 0.0) {
			// THE STRATA: the bed's place along its block's bedding (y + g . xz), wavering a little; each bed its own shade, a
			// packet of beds its own, a dark parting between beds
			vec2 g = v_bed.a > 0.5 ? v_bed.xy : vec2(0.0);
			// on the faces only (a bed's rings on a gentle dome read as a contour map), and its partings fading with the distance
			// beds of uneven thickness (0.6 to 1.7 strata_m; the warp of the height stays rising, so no bed doubles back) whose
			// lines waver along the face, so a tall face is not ruled in even lines (the owner, 2026-12-15)
			float yv = v_w.y + strata_m * (1.2 * vn(vec2(v_w.y / (strata_m * 3.1), 11.0)) + 3.0 * vn(vec2(v_w.y / (strata_m * 13.0), 23.0)));
			float ph = (yv + dot(g, v_w.xz)) / strata_m + 0.25 * vn(v_w.xz * 0.012 + vec2(3.0, 7.0))
				+ 0.45 * vn(v_w.xz * 0.043 + vec2(17.0, 5.0));
			// units of strata_m, a unit merged with the one under it at random, so a bed is one, two or three units thick and
			// the partings fall only between beds (2026-12-15, the owner: even beds up the dam gorge's wall read as ripples)
			float ui = floor(ph);
			float bf = ph - ui;
			bool m0 = hsh(vec2(ui, 29.0)) < 0.45;          // this unit joins the one under it
			bool m1 = hsh(vec2(ui + 1.0, 29.0)) < 0.45;    // the one over joins this
			bool mm = hsh(vec2(ui - 1.0, 29.0)) < 0.45;    // the one under joined its own lower one
			float bi = ui - (m0 ? (mm ? 2.0 : 1.0) : 0.0);
			float ed = length(v_w - INV_VIEW_MATRIX[3].xyz);
			float shade = 0.82 + 0.32 * hsh(vec2(bi, 17.0));
			// a bed's own shade softer far off (past 300 m a bed is a few pixels: its packets carry the face)
			shade = mix(shade, 0.98, 0.55 * smoothstep(300.0, 1200.0, ed));
			shade *= 0.84 + 0.30 * hsh(vec2(floor(bi / 4.2), 5.0));
			float part = (m0 ? 1.0 : smoothstep(0.0, 0.06, bf)) * (m1 ? 1.0 : smoothstep(1.0, 0.94, bf));
			shade *= mix(0.80 + 0.20 * part, 1.0, smoothstep(150.0, 500.0, ed));
			rockc *= mix(1.0, shade, strata_k * smoothstep(0.15, 0.6, max(rocky, steep)));
		}
#endif
		if (opal_on > 0.5 && (perf_off & 16) == 0) {
			vec3 ps0 = vec3(v_w.x + noise_off.x, v_w.y, v_w.z + noise_off.y);
			vec2 muv = (ps0.xz - opal_box.xy) / (opal_box.zw - opal_box.xy);
			vec3 ps = ps0 / opal_scale;
			float ow = 0.0;
			if (muv.x > 0.0 && muv.x < 1.0 && muv.y > 0.0 && muv.y < 1.0) {
				float od = (texture(opal_mask, muv).r * 255.0 - 128.0) * 16.0;
				ow = 1.0 - smoothstep(-opal_band, opal_band, od);
			}
			float face = smoothstep(0.15, 0.6, max(rocky, steep));
			if (ow * face > 0.002) {
				float fire = smoothstep(opal_fire.x, opal_fire.y, ps0.x);
				float dip_y = ps.y + 0.014 * (0.56 * ps.x - 0.82 * ps.z)
					+ (vn(ps.xz * 0.0075 + vec2(7.9, 1.3)) - 0.5) * 14.0
					+ (vn(ps.xz * 0.034 + vec2(3.3, 8.3)) - 0.5) * 2.8;
				// (what is thinner than a pixel at this distance fades into its mean: from 4 km on the lenses stood on the walls in ruled rows of dots)
				float ed_o = length(v_w - INV_VIEW_MATRIX[3].xyz);
				float px_o = opal_far * 2.0 * ed_o / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * opal_scale);
				float b_idx = fract(dip_y * 0.046 + vn(vec2(dip_y * 0.085, 4.3)) * 0.38);
				float fine_lam = 0.84 + 0.32 * mix(vn(vec2(dip_y * 0.74, 8.1)), 0.5, smoothstep(0.24, 0.64, px_o));
				vec3 c_ignim = mix(vec3(0.45, 0.35, 0.24), vec3(0.48, 0.19, 0.095), fire);
				vec3 c_tuff = mix(vec3(0.63, 0.56, 0.45), vec3(0.62, 0.43, 0.23), fire);
				vec3 c_ochre = mix(vec3(0.44, 0.24, 0.11), vec3(0.54, 0.27, 0.13), fire);
				vec3 c_iron = vec3(0.15, 0.078, 0.048);
				vec3 c_bas = vec3(0.062, 0.066, 0.082);
				vec3 c_potch = mix(vec3(0.56, 0.62, 0.68), vec3(0.66, 0.58, 0.50), fire);
				vec3 sc_o = mix(c_ignim, c_tuff, smoothstep(0.06, 0.22, b_idx));
				sc_o = mix(sc_o, c_ochre, smoothstep(0.24, 0.40, b_idx));
				sc_o = mix(sc_o, c_bas, smoothstep(0.42, 0.53, b_idx));
				sc_o = mix(sc_o, c_potch, smoothstep(0.55, 0.63, b_idx));
				sc_o = mix(sc_o, c_iron, smoothstep(0.66, 0.78, b_idx));
				sc_o = mix(sc_o, c_ignim, smoothstep(0.82, 0.96, b_idx));
				sc_o = mix(sc_o, mix(vec3(0.400, 0.327, 0.264), vec3(0.434, 0.263, 0.168), fire), smoothstep(1.0, 2.8, px_o));
				float lies_phase = dip_y * 0.52 + vn(ps.xz * 0.055 + dip_y * 0.04) * 3.4;
				float lies_ring = smoothstep(0.58, 0.92, sin(lies_phase * 3.14159) * 0.5 + 0.5) * smoothstep(0.32, 0.72, steep)
					* (1.0 - smoothstep(400.0, 1400.0, ed_o));
				sc_o = mix(sc_o * fine_lam, c_iron * 0.85, lies_ring * 0.38);
				// the texture's grain kept (its luminance about the library's mid grey)
				float gl = clamp(rgrain, 0.6, 1.4);
				vec3 oc = sc_o * gl;
				// the lenses: two scales of paleo-water-table horizons, each a seam in a dark selvage; their play of colour by
				// the view and a broad and a pin field
				// (the horizons lie uneven, a quarter of them bare: evenly spaced they ruled a wall)
				float hy = dip_y * 0.062 + 0.25 + 0.55 * opal_far * vn(vec2(dip_y * 0.047, 13.0));
				float h1 = floor(hy);
				float cy1 = abs(fract(hy) - 0.5) * 2.0;
				float l1 = smoothstep(0.28, 0.68, patch(ps.xz * 0.015 + vec2(h1 * 4.1, h1 * 1.7), 0.0, PATCH_A)) * step(0.25 * opal_far, hsh(vec2(h1, 53.0)));
				float s1 = mix(1.0 - smoothstep(0.035 * l1, 0.135 * l1 + 0.012, cy1), 0.085 * l1, smoothstep(0.5, 1.4, px_o)) * step(0.04, l1);
				float r1 = mix(1.0 - smoothstep(0.11 * l1, 0.26 * l1 + 0.02, cy1), 0.185 * l1, smoothstep(1.0, 2.9, px_o)) * step(0.04, l1);
				float h2 = floor(dip_y * 0.175 + 0.61);
				float cy2 = abs(fract(dip_y * 0.175 + 0.61) - 0.5) * 2.0;
				float l2 = smoothstep(0.40, 0.76, patch(ps.xz * 0.038 + vec2(h2 * 2.9, -h2 * 3.3), 0.0, PATCH_B));
				float nearf = 1.0 - smoothstep(220.0, 680.0, ed_o);
				float s2 = (1.0 - smoothstep(0.03 * l2, 0.12 * l2 + 0.01, cy2)) * step(0.05, l2) * nearf;
				float r2 = (1.0 - smoothstep(0.10 * l2, 0.24 * l2 + 0.02, cy2)) * step(0.05, l2) * nearf;
				float snowk = clamp(snow, 0.0, 1.0);
				oc = mix(oc, vec3(0.052, 0.034, 0.028), clamp(max(r1, r2), 0.0, 1.0) * 0.76 * (1.0 - snowk));
				float opw = clamp(max(s1, s2) * smoothstep(0.14, 0.36, steep) * (1.0 - snowk), 0.0, 1.0);
				if (opw > 0.005) {
					vec3 ve = normalize(INV_VIEW_MATRIX[3].xyz - v_w);
					float fres = 1.0 - clamp(dot(normalize(v_n), ve), 0.0, 1.0);
					float db = mix(vn(ps.xz * 0.28 + vec2(ps.y * 0.35, 2.7)), 0.5, smoothstep(0.8, 2.4, px_o));
					float dp = mix(vn(ps.xz * 1.45 + vec2(-ps.y * 1.15, 6.3)), 0.5, smoothstep(0.15, 0.5, px_o));
					float cyc = fract(fres * 1.65 + db * 1.45 + dp * 0.72 + dip_y * 0.09);
					vec3 oa = mix(vec3(0.03, 0.80, 0.96), vec3(0.04, 0.84, 0.74), fire);
					vec3 ob = mix(vec3(0.03, 0.26, 0.94), vec3(0.98, 0.34, 0.06), fire);
					vec3 occ = mix(vec3(0.04, 0.88, 0.50), vec3(0.98, 0.76, 0.10), fire);
					vec3 od2 = mix(vec3(0.38, 0.18, 0.92), vec3(0.06, 0.42, 0.94), fire);
					vec3 play = mix(oa, ob, smoothstep(0.05, 0.30, cyc));
					play = mix(play, occ, smoothstep(0.34, 0.58, cyc));
					play = mix(play, od2, smoothstep(0.62, 0.84, cyc));
					play = mix(play, oa, smoothstep(0.86, 0.99, cyc));
					float flash = 0.72 + 0.52 * smoothstep(0.32, 0.82, dp * 0.6 + db * 0.4) + 0.28 * fres;
					vec3 potch = mix(vec3(0.14, 0.34, 0.48), vec3(0.18, 0.10, 0.08), fire);
					oc = mix(oc, mix(potch, play * flash, 0.82), opw * 0.92);
				}
				rockc = mix(rockc, oc, ow * face);
			}
		}
#ifdef BIOME_SOILS
		alb += rockc * bs.rock;
		float grass = bs.sward;
		float green = bs.lush;
#else
		if (twr_on > 0.5 && (perf_off & 16) == 0) {
			// THE TWINS' RANGE (xanadu/xa_twins.gd: catch_bowl_relief.gd carried through the world map): where the relief stands,
			// its faces bare black basalt banded where the flows stack (catch_bowl_ground.gdshader's range faces), its gentler
			// ground dark scoria and ash
			vec2 tq = vec2(v_w.x + noise_off.x, v_w.z + noise_off.y);
			vec2 tuv = (tq - twr_box.xy) / (twr_box.zw - twr_box.xy);
			if (tuv.x > 0.0 && tuv.x < 1.0 && tuv.y > 0.0 && tuv.y < 1.0) {
				float tr = texture(twr_tex, tuv * (twr_n - 1.0) / twr_n + 0.5 / twr_n).r;
				twr_k = smoothstep(1.5, 18.0, tr);
				if (twr_k > 0.002) {
					// the flows' bands, their phase broken at 2 km and at 60 m and their weight varied at 25 m, so a face shows
					// stacked lobes, not contour lines (the first GPU shots, 2026-12-15: a 2 km phase alone drew every 100 m hill
					// in even stripes)
					float tm = vn(tq * 0.0021 + vec2(5.0, 29.0)) * 0.8 + vn(tq * 0.017 + vec2(3.0, 11.0)) * 0.9;
					float flow_band = smoothstep(0.25, 0.75, fract(v_w.y / twr_band + tm));
					float band_w = smoothstep(0.35, 0.8, patch(tq * 0.04 + vec2(17.0, 6.0), 0.0, PATCH_B));
					vec3 c_basalt = vec3(0.052, 0.050, 0.050);
					vec3 c_scree = vec3(0.12, 0.105, 0.092);
					vec3 tw_rock = mix(c_scree, c_basalt * mix(1.0, mix(0.84, 1.07, flow_band), band_w), smoothstep(0.15, 0.6, max(rocky, steep)));
					rockc = mix(rockc, tw_rock * clamp(rgrain, 0.6, 1.4), twr_k);
				}
			}
		}
		float cover = smoothstep(-4.0, 5.0, temp) * smoothstep(250.0, 700.0, rain);
		float bare = 1.0 - cover;
		// THE PUNA: the tussocks' gold and straw in patches (a 125 m and a 20 m field), the dark soil and rubble between the
		// clumps in their own patches (a 290 m field), the texture's grain kept; where the cover is
		float grass = cover * (1.0 - rocky) * (1.0 - steep * 0.6);
		if (grass > 0.0) {   // (its only use is the mix below, at weight grass)
			float pg = patch(v_w.xz * 0.008 + vec2(7.0, 2.0), 0.008, PATCH_A) * 0.6 + patch(v_w.xz * 0.05 + vec2(1.0, 8.0), 0.05, PATCH_B) * 0.4;
			vec3 puna = mix(puna_gold, puna_straw, smoothstep(0.30, 0.80, pg));
			// the olive of the greener swales and the cold slopes, the dark soil and rubble in patches, and the tussocks' own mottle
			// (a 60 m and a 14 m field: their shadows and the bare ground between, which a far pixel averages into a darker gold)
			puna = mix(puna, puna_olive, smoothstep(0.55, 0.85, patch(v_w.xz * 0.0021 + vec2(11.0, 4.0), 0.0021, PATCH_A)) * 0.55);
			puna = mix(puna, puna_soil, smoothstep(0.60, 0.86, patch(v_w.xz * 0.0035 + vec2(19.0, 23.0), 0.0035, PATCH_A)) * 0.75);
			float mott = patch(v_w.xz * 0.017 + vec2(2.0, 13.0), 0.017, PATCH_B) * 0.6 + patch(v_w.xz * 0.07 + vec2(9.0, 1.0), 0.07, PATCH_A) * 0.4;
			puna *= 0.62 + 0.55 * smoothstep(0.25, 0.75, mott);
			alb = mix(alb, puna * grain, grass * 0.88);
		}
		alb = mix(alb, rockc, clamp(max(rocky, steep * 0.85) + bare * 0.55 * (1.0 - wet), 0.0, 1.0));
		alb = mix(alb, rockc, twr_k * 0.55 * (1.0 - grass));   // the range's ash and scoria between its tussocks
		float green = smoothstep(green_rain.x, green_rain.y, rain) * smoothstep(1.0, 9.0, temp) * (1.0 - rocky);
		vec3 gm = vec3(0.055, 0.12, 0.032);
		float mlit = 1.0;
		if (meadow_var > 0.001 && (green * green_k > 0.0 || grass > 0.0)) {   // (gm's weight is green * green_k, mlit's grass)
			// THE MEADOW SEEN FROM AFAR (the Xanadu sphere's look, 01-FLORA-AIR-PLAN.md P4): past the sward's 200 m the flat
			// green read as baize on every hill; here a 250 m and a 50 m field between a deep blue-green and a light
			// yellow-green, and drifts of gold flowers, painterly and soft
			float mv = patch(v_w.xz * 0.004 + vec2(41.0, 17.0), 0.004, PATCH_A) * 0.6 + patch(v_w.xz * 0.019 + vec2(3.0, 57.0), 0.019, PATCH_B) * 0.4;
			vec3 mvc = mix(vec3(0.034, 0.088, 0.036), vec3(0.090, 0.160, 0.038), smoothstep(0.25, 0.75, mv));
			float fl = smoothstep(0.70, 0.88, patch(v_w.xz * 0.011 + vec2(13.0, 71.0), 0.011, PATCH_A));
			mvc = mix(mvc, vec3(0.15, 0.14, 0.035), fl * 0.45);
			gm = mix(gm, mvc, meadow_var);
			// and the patches' light and shade on the whole sward (the green alone moved too little under green_k to read)
			mlit = mix(1.0, mix(0.78, 1.18, smoothstep(0.2, 0.8, mv)), meadow_var * grass);
		}
		alb = mix(alb, gm * (0.6 + lum * 2.0), green * green_k);
		alb *= mlit;
#endif
		if (meadow_var > 0.001 && forest_far > 0.001) {
			// THE SWARD'S BODY (the owner, 2026-12-08: past the drawn grass the meadow read flat). From where the blades end
			// (about 200 m) the ground itself carries the sward: the swells of its uneven grass, and scattered bushes (8 m cells,
			// about one in five holding a dark rounded shrub that leans its normal to the sun on one side). Each fades to its mean
			// where it falls under a pixel
			float sw0 = grass * green * smoothstep(120.0, 220.0, eye_d0);
			float lf_s = (perf_off & 1) == 0 ? lf : 0.0;
			float sw = sw0 * lf_s;
			if (cells_on > 0.5) {
				alb *= mix(1.0, 0.87, sw0 * (1.0 - lf_s));   // past far_lite_d: the tussocks', bushes' and clumps' mean darkening
			}
			if (sw > 0.001 && cells_on > 0.5 && (perf_off & 1) == 0) {
				vec2 sq = v_w.xz + noise_off;
				float s_sh = 1.0;
				for (int lay = 0; lay < 3; lay++) {
					if (lay == 0 && woods_turn > 0.5) {
						// (to 2026-12-24 tussocks: a low dome with a dark seam round it in every cell of a 2.2 m grid. From a hill a whole
						// meadow lay in scales, like a reptile's skin. The swells run into one another; their mean is the domes', near and far)
						float px_m = length(fwidth(sq));
						vec3 uneven = swell(sq, px_m, SWELL_A, SWELL_A_TO) + swell(sq, px_m, SWELL_B, SWELL_B_TO)
							+ swell(sq, px_m, SWELL_C, SWELL_C_TO) + swell(sq, px_m, SWELL_D, SWELL_D_TO);
						s_sh *= 0.91 + uneven.x;
						sward_t += uneven.yz;
						continue;
					}
					float csz = lay == 0 ? 2.2 : (lay == 1 ? 8.0 : 30.0);   // 30 m: the scrub's clumps, which still read where a bush is under a pixel (Abora's flanks from the valley)
					vec2 cg = sq / csz + vec2(3.7, 11.9) * float(lay);
					vec2 ci = floor(cg);
					float caa = 1.0 - smoothstep(0.25, 0.9, length(fwidth(cg)));
					float far_k = smoothstep(500.0, 1500.0, eye_d0);
					// (GPU, the perf gate 2026-12-11: this block was 5 ms of city_block's 21, most of it by its searches sitting in
					// the shader) a layer whose cells are under a pixel gives only its mean, and the clumps nothing nearer than 500 m;
					// the nearest cell is read from the baked layer, not searched
					if (lay == 0 && caa <= 0.0) {
						s_sh *= 0.91;
						continue;
					}
					if (lay == 2 && (caa <= 0.0 || far_k <= 0.0)) {
						continue;
					}
					vec4 cl = cell_at(cg, float(lay));
					float cd = cl.z;
					vec2 cv = cl.xy;
					float ch = cl.w;
					float dome = clamp(1.0 - cd * cd, 0.0, 1.0);
					if (lay == 0) {
						s_sh *= mix(0.91, mix(0.80, 1.05, sqrt(dome)), caa);
						sward_t += cv * 0.35 * caa * step(cd, 1.0);
					} else if (lay == 2) {
						// the clumps: a third of the cells a dark rounded mass of scrub, lit on its sun side by the normal; only where the
						// bushes have gone under a pixel (their own mean darkening stands in nearer)
						float clump = step(ch, 0.2) * caa * far_k;
#ifdef BIOME_SOILS
						vec3 kc = alb * vec3(0.92, 1.06, 0.92) * mix(0.40, 0.66, sqrt(dome));      // (as the bushes, below)
#else
						vec3 kc = mix(vec3(0.028, 0.050, 0.022), vec3(0.046, 0.060, 0.024), hsh(ci + vec2(31.0, 5.0))) * 1.6 * mix(0.6, 1.2, sqrt(dome));
#endif
						alb = mix(alb, kc, clump * smoothstep(1.0, 0.7, cd) * sw * 0.7);
						alb *= 1.0 - 0.12 * smoothstep(0.8, 1.0, cd) * smoothstep(1.45, 1.05, cd) * clump * sw;   // the dark seam round a clump
						sward_t += cv * 0.6 * clump * step(cd, 1.0);
					} else {
						// (the owner, 2026-12-09: the middle distance's bushes "look almost like skin tags all over the landscape": one cell in
						// two to five, every one a hard dark disc of one size. Now fewer, in drifts, of many sizes, near the sward's tone, soft-edged)
#ifdef BIOME_SOILS
						// (as many, but in drifts a few hundred metres long and open country between them, and in thickets some thirty across: with one cell in
						// twenty-five the least anywhere, a plain was sprinkled with them to the horizon)
						vec2 aslant = vec2(0.8 * sq.x - 0.6 * sq.y, 0.6 * sq.x + 0.8 * sq.y);
						float bden = 0.012 + 0.20 * smoothstep(0.50, 0.72, vn(aslant * vec2(0.0055, 0.0085) + vec2(7.0, 3.0)));
						bden += 0.55 * smoothstep(0.70, 0.80, vn(aslant * 0.031 + vec2(19.0, 43.0)));
#else
						float bden = 0.04 + 0.18 * smoothstep(0.45, 0.85, vn(sq * 0.006 + vec2(7.0, 3.0)));
#endif
						if (caa <= 0.0) {
							alb = mix(alb, alb * (1.0 - 0.3 * bden), sw);   // a far pixel: the bushes' and their shadows' mean
							continue;
						}
						float bush = step(ch, bden) * smoothstep(1.0, 0.72, cd);
						// the shadow: a bush about 2.4 m tall throws it away from the sun; the cell is looked up where the sun's ray
						// from this point meets that height (a dark patch beside each bush, which is what makes it stand up from the sward)
						vec2 sxz = sun_w.xz;
						float off = 2.4 * length(sxz) / max(sun_w.y, 0.25);
						vec2 sg = (sq + normalize(sxz + vec2(1e-5, 0.0)) * off) / csz + vec2(3.7, 11.9);
						vec4 scl = cell_at(sg, 1.0);   // the bushes' layer, where the sun's ray meets a bush's height (its nearest bush)
						float shd = step(scl.w, bden) * smoothstep(1.1, 0.8, scl.z);
#ifdef BIOME_SOILS
						// (2026-12-26: as many as stand there, and those very ones: xanadu/xa_bushes.gd bush_of, its share. Each was drawn as
						// strongly as grass grew: on a thin slope a crowd of faint flat ovals with no shrub on them)
						bush *= step(0.12 + 0.60 * fract(floor(ch * 255.0 + 0.5) * 0.618034), grass * green);
						shd *= step(0.12 + 0.60 * fract(floor(scl.w * 255.0 + 0.5) * 0.618034), grass * green);
						bush /= max(grass * green, 0.12);
						shd /= max(grass * green, 0.12);
#endif
						alb = mix(alb, alb * 0.74, shd * (1.0 - bush) * caa * sw);
#ifdef BIOME_SOILS
						// (2026-12-26: to a kilometre the shrub itself stands here, xanadu/xa_bushes.gd, and this is the shade under it; farther off it is
						// the shrub, a darker spot in the country's own green. In a colour of its own it lay beside each of them as a pale blue stain)
						vec3 bc = alb * vec3(0.92, 1.06, 0.92) * mix(0.40, 0.66, sqrt(dome));
#else
						// three families of shrub (xanadu/xa_bushes.gd bush_colour, the same): deep olive, blue-green, yellow-green
						float bfam = hsh(ci + vec2(13.0, 57.0));
						vec3 bca = bfam > 0.8 ? vec3(0.060, 0.080, 0.022) : (bfam > 0.5 ? vec3(0.030, 0.066, 0.046) : vec3(0.040, 0.072, 0.028));
						vec3 bcb = bfam > 0.8 ? vec3(0.090, 0.098, 0.030) : (bfam > 0.5 ? vec3(0.046, 0.080, 0.058) : vec3(0.066, 0.084, 0.034));
						vec3 bc = mix(bca, bcb, hsh(ci + vec2(9.0, 9.0))) * 1.5 * mix(0.7, 1.3, sqrt(dome));
#endif
						alb = mix(alb, bc, bush * caa * sw);
						alb = mix(alb, alb * (1.0 - 0.3 * bden), (1.0 - caa) * sw);   // a far pixel: the bushes' and their shadows' mean
						sward_t += cv * 0.9 * bush * caa;
					}
				}
				alb *= mix(1.0, s_sh, sw);
				sward_t *= sw;
			}
		}
		if (forest_far > 0.001) {
			// THE FAR FOREST (01-FLORA-AIR-PLAN.md P4): woods with meadow clearings, fuller on the valley walls than on the flats,
			// none on rock, scree or the wet channels (COLOR.b is the ring's coarseness, not a mask: it held the forest off every far ring); a ragged tree line by the climate, the trees thinning in a band
			// under it. Its fields are keyed to the scene frame (noise_off) so they hold still through a rebase
			vec2 q = v_w.xz + noise_off;
			// (near the eye, inside forest_fade.x, the woods' share is 0: their fields are not worked out there)
			float f_fade = smoothstep(forest_fade.x, forest_fade.y, eye_d0);
			if (!NEAR_BUILD && (f_fade * forest_far > 0.0 || debug_mode == 10)) {
				float jn = patch(q * 0.0031 + vec2(5.0, 23.0), 0.0, PATCH_B);
				float jag = (jn - 0.5) * 2.4 * tree_line_soft;
				// (the lake flats' line rises and falls too, only up from the flats: level, it ran round every valley as if ruled)
				float low_y = v_w.y - 130.0 * woods_turn * jn;
				float below = 1.0 - smoothstep(tree_line - tree_line_soft + jag, tree_line + 0.25 * tree_line_soft + jag, v_w.y);
				float krumm = smoothstep(tree_line - 2.2 * tree_line_soft + jag, tree_line - 0.4 * tree_line_soft + jag, v_w.y);
				// the Rift's floor lies under the lake flats' line (forest_low is Erehwon's): its woods run on down it, in groves
				float west_r = west_on > 0.5 ? west_at(q).r : 0.0;
				float rift_f = west_r * (1.0 - smoothstep(-470.0, 0.0, v_w.y));
#ifdef BIOME_SOILS
				float dens = mix(0.64, 0.92, smoothstep(0.985, 0.90, up)) * mix(1.0, smoothstep(forest_low.x, forest_low.y, low_y), bs_flats(q));
#else
				float dens = mix(0.64, 0.92, smoothstep(0.985, 0.90, up)) * mix(smoothstep(forest_low.x, forest_low.y, low_y), 1.0, west_r);
#endif
				dens *= 1.0 - 0.26 * rift_f;
				dens *= 1.0 - 0.55 * krumm;
				// far off, the clearings close (2026-12-08): a 300 m meadow at 15 km drew a pale blotch, and the walls read as lichen, not woods
				dens = mix(dens, max(dens, 1.0 - 0.3 * krumm), smoothstep(3000.0, 9000.0, eye_d0) * 0.9 * (1.0 - 0.7 * rift_f));
#ifdef BIOME_SOILS
				// each biome's own share of woods, near and far (gv's own spread makes it the share of the ground)
				dens = bs.woods > 0.995 ? dens : clamp(0.48 + BS_SPREAD * log(max(bs.woods, 1.0e-5) / (1.0 - bs.woods)), 0.0, dens);
				dens *= 1.0 - bs.rock;
#endif
				if (forest_thin.z > 0.0) {
					// scattered groves, not none (2026-12-08, the owner: Abora read untextured): at .22 the woods' threshold drew nothing
					dens *= mix(0.5, 1.0, smoothstep(forest_thin.z * 0.8, forest_thin.z * 1.2, length(q - forest_thin.xy)));
				}
				// (its three sizes lie turned against each other: all squared to the map, the woods of a whole country stood in columns and rows.
				// And a size thinner than a pixel is its mean: where a slope runs away from the eye their edge was rows of dots)
				float px_q = length(fwidth(q));
				mat2 w1 = woods_turn > 0.5 ? mat2(vec2(0.0026572, 0.0015966), vec2(-0.0015966, 0.0026572)) : mat2(0.0031);
				mat2 w2 = woods_turn > 0.5 ? mat2(vec2(0.0112366, -0.0050029), vec2(0.0050029, 0.0112366)) : mat2(0.0123);
				mat2 w3 = woods_turn > 0.5 ? mat2(vec2(0.0459729, 0.0097719), vec2(-0.0097719, 0.0459729)) : mat2(0.047);
				float gv = vn(w1 * q + vec2(19.0, 3.0)) * 0.5 + mix(vn(w2 * q + vec2(7.0, 41.0)), 0.5, woods_turn * smoothstep(0.30, 0.70, px_q * 0.0123)) * 0.32
					+ mix(vn(w3 * q + vec2(2.0, 17.0)), 0.5, woods_turn * smoothstep(0.30, 0.70, px_q * 0.047)) * 0.18;
				// a soft, ragged woods edge (a hard one drew camouflage blobs on the 2026-12-07 shots)
				float fm = smoothstep(1.0 - dens - 0.17, 1.0 - dens + 0.13, gv);
				fm *= below * (1.0 - rocky) * (1.0 - steep * 0.55) * (1.0 - smoothstep(0.25, 0.6, clamp(v_c.r, 0.0, 1.0)));
				fm *= smoothstep(forest_fade.x, forest_fade.y, eye_d0) * forest_far;
				if (sbv_on > 0.5) {
					// (the SE basins only, 2026-12-23: the far woods drew a canopy of crowns over the arid Siphon basin, "nubby") woods need
					// water: Koppen's dry line is P = 20 T + 140 mm; none under 1.3 times it, full woods past twice it (boreal craters keep theirs)
					float dry_p = 20.0 * max(temp, 0.0) + 140.0;
					fm *= smoothstep(1.3 * dry_p, 2.0 * dry_p, rain);
				}
				forest_dbg = vec3(fm, below, smoothstep(forest_fade.x, forest_fade.y, eye_d0) * (1.0 - rocky));
				if (fm > 0.001) {
					// the crowns: a 9 m and a 3 m field, lit tops and dark gaps, faded to their mean where a pixel spans a crown
					vec2 cq = q * 0.11;
					float aa = 1.0 - smoothstep(0.35, 1.2, px_q * 0.11);
					float cr = 0.5;   // (under a pixel, aa 0: the crowns' mean, their fields not worked out)
					if (aa > 0.0) {
						cr = smoothstep(0.22, 0.78, vn(cq) * 0.65 + vn(q * 0.37 + vec2(3.0, 9.0)) * 0.35);
						cr = mix(0.5, cr, aa);
					}
					// the stands: deep blue-green, mid green, olive, and the dark conifers near the line. Matched to the drawn native crowns
					// (the owner, 2026-12-07: the far green read lighter than the trees; their crowns render about sRGB 48,57,61 in shade, a
					// blue cast): about half the earlier albedo, the blue raised toward the green
					float st = vn(w1 * q * 1.870968 + vec2(29.0, 11.0));
					vec3 fc = mix(vec3(0.011, 0.024, 0.024), vec3(0.020, 0.040, 0.032), smoothstep(0.2, 0.6, st));
					fc = mix(fc, vec3(0.036, 0.046, 0.024), smoothstep(0.62, 0.9, st) * 0.8);
					fc = mix(fc, vec3(0.009, 0.020, 0.022), krumm * 0.85);
					// the sphere's blossoming crowns: a few in pink and in amber, a 12 m cell each
					vec2 bc = floor(q / 12.0);
					float bl = hsh(bc + vec2(311.0, 7.0));
					vec3 bloom = hsh(bc + vec2(5.0, 917.0)) < 0.5 ? vec3(0.20, 0.075, 0.085) : vec3(0.20, 0.090, 0.020);
					if (rift_f > 0.001) {
						// the Rift's own crowns: teal columns, violet tiers, the red trumpets among them
						vec3 fr = mix(vec3(0.014, 0.034, 0.040), vec3(0.044, 0.026, 0.060), smoothstep(0.35, 0.70, st));
						fc = mix(fc, fr, rift_f * 0.85);
						bloom = mix(bloom, hsh(bc + vec2(5.0, 917.0)) < 0.5 ? vec3(0.17, 0.060, 0.15) : vec3(0.15, 0.022, 0.040), step(0.5, rift_f));
					}
					// (a crown in flower is a whole crown of the canopy's, below: a cell of the map, it was a pink tile lying square to the north)
					float crown = -1.0;
					fc = mix(fc, bloom, woods_turn > 0.5 ? 0.0 : step(0.965, bl) * (1.0 - krumm) * mix(0.25, 0.6, aa));
					// THE CANOPY (the owner, 2026-12-08: the far woods read as a flat wash, not as forest). Crowns as cells (11 m, each a dome
					// of its own size with a dark gap round it) and groves (42 m: the clumps and the shaded gaps between them that still read
					// where a crown is under a pixel). Each darkens its gaps and tilts the normal outward on its flanks, so the sun lights one
					// side of a crown and not the other; each fades to its mean as it falls under a pixel (no shimmer)
					vec2 can_t = vec2(0.0);
					float can_sh = 1.0;
					float lf_c = (perf_off & 2) == 0 ? lf : 0.0;
					for (int lay = 0; lay < (lf_c > 0.0 ? 3 : 0); lay++) {
						float csz = lay == 0 ? 11.0 : (lay == 1 ? 42.0 : 150.0);   // 150 m: the stands, the one that still reads at 10 to 30 km
						vec2 cg = q / csz + vec2(17.3, 5.1) * float(lay);
						vec2 ci = floor(cg);
						float caa = 1.0 - smoothstep(0.22, 0.85, px_q / csz);
						float shade_lo = lay == 0 ? 0.34 : (lay == 1 ? 0.58 : 0.70);
						if (caa <= 0.0 || cells_on < 0.5) {
							can_sh *= mix(shade_lo, 1.0, 0.44);   // under a pixel (or no baked cells): the cell's mean, no lookup
							continue;
						}
						vec4 cl = cell_at(cg, 3.0);   // the baked canopy cells (its three scales read the one layer)
						crown = lay == 0 ? fract(cl.w + hsh(floor(cg / 128.0) + vec2(23.0, 61.0))) : crown;      // (the baked cells come round again every 1,400 m, in other colours)
						float cd = cl.z;
						vec2 cv = cl.xy;
						float dome = clamp(1.0 - cd * cd, 0.0, 1.0);
						float sh = mix(shade_lo, 1.0, sqrt(dome));
						can_sh *= mix(mix(shade_lo, 1.0, 0.44), sh, caa);   // faded to the cell's area mean (a gap a third of it)
						can_t += cv * (lay == 0 ? 0.85 : (lay == 1 ? 0.40 : 0.28)) * caa * step(cd, 1.0);
					}
					if (woods_turn > 0.5) {
						// (one in thirty; where a crown is under a pixel, all of them a thirtieth as much)
						float seen = crown < 0.0 ? 0.0 : lf_c * (1.0 - smoothstep(0.22, 0.85, px_q / 11.0));
						vec3 pink = rift_f > 0.5 ? vec3(0.17, 0.060, 0.15) : vec3(0.20, 0.075, 0.085);
						vec3 amber = rift_f > 0.5 ? vec3(0.15, 0.022, 0.040) : vec3(0.20, 0.090, 0.020);
						fc = mix(fc, mix(0.5 * (pink + amber), crown > 0.9825 ? pink : amber, seen), 0.6 * (1.0 - krumm) * mix(0.035, step(0.965, crown), seen));
					}
					can_sh = mix(0.401, can_sh, lf_c);   // past far_lite_d: the three layers' mean shade (.63 x .765 x .832)
					can_t *= lf_c;
					forest_tilt = can_t * (1.0 - 0.5 * krumm);
					alb = mix(alb, fc * mix(0.58, 1.18, cr) * can_sh * 2.4, fm);   // 2.4: the canopy's mean (about .42) back to the woods' approved colour
					forest_k = fm;
				}
			}
			// THE RELIEF (the owner, 2026-12-08, Atitlan for reference: the far mountains read as smooth felt). A real slope is cut
			// by gullies and spurs running straight down it, lit on one flank and dark on the other; the far rings' mesh is too coarse
			// to carry them. A ridged noise (three octaves, 160, 60 and 24 m: sharp spurs, rounded gullies) is read as a height: its
			// slope tilts the normal, the part across the fall line full and the part along it at a third, so the spurs read as
			// running down the slope (a coordinate across the fall line would wrap round a cone by where it stands in the world);
			// the gully floors darken. It grows with the slope, reaches the eye, and fades to its mean where a
			// spur falls under a pixel
			float rs = smoothstep(0.97, 0.80, up);   /* to the eye (the owner, 2026-12-08: standing on Abora, its slopes should carry the gullies its far view shows) */
			// and off a sheer face (steeper than ~60 degrees): its gullies are laid from above, so down a cut wall (the dam's
			// gorge, 300 m) they ran as straight streaks that read as falling water (the owner, 2026-12-15)
			rs *= smoothstep(0.30, 0.55, up);
#ifdef BIOME_SOILS
			// (a wall of bare rock has its scanned face's joints and buttresses instead, lib/biome_soils bs_wide: gullies on it were the folds of a curtain)
			rs *= bs_wide_at < 0 ? 1.0 : 1.0 - 0.6 * bs.rock * smoothstep(0.84, 0.66, up);
#endif
			relief_dbg = rs;
			float lf_r = (perf_off & 4) == 0 ? lf : 0.0;
			if (rs > 0.001 && lf_r < 1.0) {
				// past far_lite_d: the gullies' mean darkening where the 160 m spurs still span a pixel
				float raa0 = 1.0 - smoothstep(0.12, 0.4, length(fwidth(q / 160.0)));
				alb *= 1.0 - 0.30 * rs * 0.25 * raa0 * (1.0 - lf_r) * (0.5 + 0.5 * forest_k);
			}
			if (rs > 0.001 && gully_r > 0.0 && (perf_off & 8) == 0) {
				vec2 gf = gully(q - forest_thin.xy, gully_r);
				float gk = gf.y * (1.0 - smoothstep(1800.0, 3200.0, eye_d0));
				alb = mix(alb, alb * vec3(0.55, 0.62, 0.50), gk * 0.85);
			}
			if (rs > 0.001 && lf_r > 0.0) {
#ifdef BIOME_SOILS
				vec3 cut = bs_gullies(q, v_n, macro, length(fwidth(q)), v_terr.yzw);      // (which way they tilt the slope, and how far down one the place lies)
				float cav = cut.z;
				relief_t = cut.xy * rs * lf_r;
#else
				vec2 fall = normalize(v_n.xz + vec2(1e-5, 0.0));
				vec2 across = vec2(-fall.y, fall.x);
				float cav = 0.0;
				vec2 g = vec2(0.0);
				for (int oc = 0; oc < 3; oc++) {
					float wl = oc == 0 ? 160.0 : (oc == 1 ? 60.0 : 24.0);   // 24 m: the rills a walker crosses
					vec2 p = q / wl + vec2(41.0, 3.0) * float(oc + 1);
					float raa = 1.0 - smoothstep(0.12, 0.4, length(fwidth(p)));
					vec2 pt = oc == 1 ? PATCH_B : PATCH_A;
					p = patch_at(p, 0.0, pt);
					if (raa <= 0.0) {
						continue;   // (an octave under a pixel adds nothing: both its terms are scaled by raa)
					}
					float e = 0.07;
					float r0 = 1.0 - abs(vn(p) * 2.0 - 1.0);
					float rx = 1.0 - abs(vn(p + vec2(e, 0.0)) * 2.0 - 1.0);
					float rz = 1.0 - abs(vn(p + vec2(0.0, e)) * 2.0 - 1.0);
					float amp = oc == 0 ? 1.6 : (oc == 1 ? 0.9 : 0.5);
					vec2 gp = vec2(rx - r0, rz - r0) / e * amp * raa;   // the height's slope per wavelength
					g += woods_turn > 0.5 ? vec2(gp.x * pt.x + gp.y * pt.y, gp.y * pt.x - gp.x * pt.y) : gp;
					cav += (1.0 - r0) * (oc == 0 ? 0.6 : (oc == 1 ? 0.4 : 0.2)) * raa;
				}
				g *= 0.22;
				relief_t = -(across * dot(g, across) + fall * dot(g, fall) * 0.33) * rs * lf_r;
#endif
				// on Abora the ground's own gullies (krator/xa_region_ground.gd gully_cut) light it near the eye: the painted
				// relief at a third there, full again where the drawn rings are too coarse to hold them
				if (forest_thin.z > 0.0) {
					float ab_in = 1.0 - smoothstep(forest_thin.z * 0.8, forest_thin.z * 1.0, length(q - forest_thin.xy));
					relief_t *= 1.0 - 0.67 * ab_in * (1.0 - smoothstep(1500.0, 3500.0, eye_d0));
				}
				// (the gullies' floors, Abora's own cuts found again (gully(), bit for bit), are drawn above, outside the relief, so
				// the far rings' lighter build keeps them)
				alb *= 1.0 - 0.30 * rs * smoothstep(0.25, 0.75, cav) * lf_r * (0.5 + 0.5 * forest_k);
#ifdef BIOME_SOILS
				hollow = rs * lf_r * (0.50 * cav - 0.22);
#endif
			}
		}
		// THE SNOW: patches, not a coat: above the line a 160 m field and a 40 m one decide where it lies, thickening with the
		// height (all of it 500 m up); the gentler ground only (a face steeper than ~35 degrees sheds it)
		// (sn reaches at most 1.35 snow_soft, so 2.4 snow_soft under the line no patch lies: its fields are not worked out there)
#ifdef BIOME_SOILS
		// (here it is cut by the rules' own fields, biome_soils bs_snow, and near the eye its drifts have a thickness: shaders/near/near_lie)
		float px_w = 0.5 * max(length(dFdx(v_w.xz * 2.0)), length(dFdy(v_w.xz * 2.0)));      // the metres of ground in a pixel (outside the branch, as px_m below)
		if (v_w.y > bs.snow_y - 2.4 * snow_soft) {
			// (on a swell seen edge-on a pixel lies sixty metres long and more, and one look into it drew the drifts there as salt and pepper: it is
			// the mean of three along it, its length by the land's smooth slope and not the triangle's. For the registers: no square of eye_d0, which
			// the compiler makes the sum it came from and holds from the top; and px_w a hair apart from look to look, so that what is made from it
			// is worked out in each and not held through all three)
			float away = max(eye_d0, 1.0);
			float run = min(2.0 * away * away / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * max(abs(dot(v_n, v_w) - dot(v_n, INV_VIEW_MATRIX[3].xyz)), 0.004 * away)), 120.0);
			bool flat_on = run > 8.0;
			px_w = flat_on ? run / 3.0 : px_w;
			float damp = 0.0;
			for (int i = 0; i < 3; i++) {
				float st = (i == 0 ? 0.0 : (i == 1 ? -1.0 : 1.0)) * px_w / away;
				vec2 at = v_w.xz * (1.0 + st) - INV_VIEW_MATRIX[3].xz * st + noise_off;
				vec2 sw = bs_snow(vec3(at.x, v_w.y, at.y), v_n, up, px_w * (i == 0 ? 1.0 : 0.999), eye_d0, bs.snow_y, snow_soft, bs.snow_k, bs.slow, bs.shelf, hollow);
				// (whatever share of the ground is its own, it covers that in drifts, whole or bare: a share laid on as it is, is a veil. At one's
				// feet a drift ends within a hand's breadth, and at its edge it is thin and the ground shows through)
				float drift = (1.0 - 0.20 * exp(-max(sw.x, 0.0) / 6.0)) / (1.0 + exp(-sw.x * (1.0 + 6.0 * (1.0 - smoothstep(0.03, 0.70, px_w)))));
				snow += drift;
				damp += sw.y;
				if (!flat_on) {
					break;
				}
			}
			snow /= flat_on ? 3.0 : 1.0;
			alb *= 1.0 - 0.22 * smoothstep(0.0, flat_on ? 1.20 : 0.40, damp) * (1.0 - snow);      // (the ground it has just left is wet)
		}
#else
		if (v_w.y > snow_line - 2.4 * snow_soft) {
			float sn = (patch(v_w.xz * 0.004 + vec2(3.0, 9.0), 0.004, PATCH_A) + 0.5 * patch(v_w.xz * 0.019 + vec2(13.0, 5.0), 0.019, PATCH_B) - 0.75) * snow_soft * 1.8;
			float above = smoothstep(snow_line - snow_soft, snow_line + snow_soft, v_w.y + sn);
			float patchy = patch(v_w.xz * 0.0062 + vec2(29.0, 3.0), 0.0062, PATCH_A) * 0.65 + patch(v_w.xz * 0.025 + vec2(5.0, 31.0), 0.025, PATCH_B) * 0.35;
			float deep = clamp((v_w.y - snow_line) / 500.0, 0.0, 1.0);
			// the slope's share as a wide ramp (a narrow one draws a sawtooth contour across a cliff's long triangles)
			snow = above * smoothstep(0.62 - deep * 0.5, 0.74 - deep * 0.4, patchy) * pow(smoothstep(0.30, 0.97, up), 1.6);
		}
#endif
	}
	alb *= mix(ground_tint, vec3(1.0), climate_on > 0.5 ? max(rocky, steep * 0.85) : 0.0);
	float tw = clamp(v_terr.x, 0.0, 1.0);
	if (tw > 0.004) {
		float tph = v_w.y / terrace_rise + 0.12 * vn(v_w.xz * 0.02 + vec2(7.0, 3.0));
		float tf = fract(tph);
		// filtered by the terraces a pixel spans (fwidth): where they bunch on steep ground seen from afar the risers shimmered
		// (the drawn world's shots, 2026-12-06); there the riser and its foot fade to their share of a terrace
		float fw = fwidth(tph);
		float riser = smoothstep(1.0 - terrace_riser - 0.5 * fw, 1.0 - terrace_riser + 0.06 + 0.5 * fw, tf);
		float foot = 1.0 - smoothstep(0.0, 0.07 + fw, tf);
		float aa = smoothstep(0.15, 0.5, fw);
		riser = mix(riser, terrace_riser, aa);
		foot = mix(foot, 0.035, aa);
		float tl = dot(alb, vec3(0.3, 0.5, 0.2));
		vec3 tread = terrace_tread * (0.75 + 0.5 * vn(v_w.xz * 0.09 + vec2(floor(tph), 2.0))) * clamp(tl / 0.12, 0.7, 1.3);
		vec3 wall = terrace_wall * (0.8 + 0.4 * vn(v_w.xz * 0.6 + vec2(3.0, floor(tph))));
		vec3 tc = mix(tread, wall, riser) * (1.0 - 0.45 * foot);
		alb = mix(alb, tc, tw);
		snow *= 1.0 - tw;
	}
	alb = mix(alb, alb * wet_tint, wet * 0.85);
	if (wet_mix > 0.001 && wet > 0.15) {   // (the bog's weight is smoothstep(0.15, 0.75, wet))
		// the bog in patches (a 20 m field), the cushions' own mottle (a 5 m one) and the darker water-filled hollows, not a lawn
		float wl = dot(alb, vec3(0.3, 0.5, 0.2));
		float pw = 0.55 + 0.45 * vn(v_w.xz * 0.05 + vec2(17.0, 3.0));
		float cm = vn(v_w.xz * 0.21 + vec2(4.0, 19.0));
		vec3 bog = wet_color * (0.55 + wl * 2.2) * (0.70 + 0.55 * cm);
		bog = mix(bog, bog * vec3(0.55, 0.62, 0.70), smoothstep(0.62, 0.82, patch(v_w.xz * 0.09 + vec2(23.0, 11.0), 0.09, PATCH_B)) * 0.6);
		alb = mix(alb, bog, smoothstep(0.15, 0.75, wet) * wet_mix * pw);
	}
	alb *= 0.86 + 0.28 * macro;
	if (verdure > 0.001) {
		float gk = verdure * (1.0 - rocky) * (1.0 - steep * 0.7);
		float patchy = smoothstep(0.30, 0.72, patch(v_w.xz * 0.021 + vec2(5.0, 61.0), 0.021, PATCH_A) * 0.55 + patch(v_w.xz * 0.11 + vec2(23.0, 7.0), 0.11, PATCH_B) * 0.45);
		float lum = dot(alb, vec3(0.3, 0.5, 0.2));
		vec3 loam = vec3(0.170, 0.092, 0.055) * (0.55 + lum * 1.9);
		vec3 grass = vec3(0.085, 0.150, 0.040) * (0.55 + lum * 1.9);
		alb = mix(alb, mix(loam, grass, patchy * (0.78 + 0.22 * wet)), gk);
	}
	float crust = clamp(1.0 - v_c.a, 0.0, 1.0);
	if (crust > 0.001) {
		vec3 a_salt = texture(tex_salt_albedo, p / tex_salt_tile).rgb;
		// its repeat broken as the others' are: blended with itself at 5.7x and 23x by distance, and toned by a 40 m field
		a_salt = mix(a_salt, texture(tex_salt_albedo, p / (tex_salt_tile * 5.7)).rgb, far_k * 1.4);
		a_salt = mix(a_salt, texture(tex_salt_albedo, p / (tex_salt_tile * 23.0)).rgb, smoothstep(120.0, 600.0, eye_d0) * 0.6);
		a_salt *= 0.90 + 0.20 * vn(v_w.xz * 0.025 + vec2(11.0, 29.0));
		vec4 n_salt = texture(tex_salt_nr, p / tex_salt_tile);
		// the polygons: distance to the nearest cell edge of a 2.6 m jittered lattice (pressure ridges of the crust)
		vec2 g = p / 2.6;
		vec2 gi = floor(g);
		float d1 = 9.0;
		float d2 = 9.0;
		for (int j = -1; j <= 1; j++) {
			for (int i = -1; i <= 1; i++) {
				vec2 c = gi + vec2(float(i), float(j));
				vec2 o = vec2(hsh(c), hsh(c + vec2(57.0, 113.0)));
				float dd = length(c + o - g);
				if (dd < d1) { d2 = d1; d1 = dd; } else if (dd < d2) { d2 = dd; }
			}
		}
		float ridge = 1.0 - smoothstep(0.0, 0.09, d2 - d1);
		float damp = smoothstep(0.55, 0.85, patch(v_w.xz * 0.012 + vec2(7.0, 3.0), 0.012, PATCH_A));
		vec3 salt = a_salt * vec3(1.32, 1.30, 1.24);
		salt = mix(salt, salt * vec3(1.12, 1.12, 1.10), ridge * 0.6);
		salt = mix(salt, salt * vec3(0.62, 0.60, 0.58), damp * 0.55);
		alb = mix(alb, salt, crust);
		nr = mix(nr, n_salt, crust);
	}
	if (twr_on > 0.5 && (twins_ice_a.z > 0.0 || twins_ice_b.z > 0.0)) {
		vec2 tq_i = vec2(v_w.x + noise_off.x, v_w.z + noise_off.y);
		float n_edge = vn(tq_i * 0.007 + vec2(3.7, 9.1)) * 0.65 + vn(tq_i * 0.024 + vec2(11.3, 4.9)) * 0.35 - 0.5;
		if (twins_ice_a.z > 0.0) {
			float de = length(tq_i - twins_ice_a.xy) + n_edge * 0.70 * (twins_ice_a.w - twins_ice_a.z);
			float e_k = 1.0 - smoothstep(twins_ice_a.z, twins_ice_a.w, de);
			if (e_k > 0.002) {
				float rime_n = patch(tq_i * 0.032 + vec2(5.1, 14.3), 0.0, PATCH_A) * 0.6 + patch(tq_i * 0.11 + vec2(19.0, 2.7), 0.0, PATCH_B) * 0.4;
				vec3 e_basalt = vec3(0.075, 0.072, 0.080) * (0.82 + 0.38 * rime_n);
				vec3 e_rime = vec3(0.76, 0.80, 0.87) * (0.90 + 0.14 * rime_n);
				float e_snow = smoothstep(0.55, 0.84, up);
				vec3 e_base = mix(e_basalt, e_rime, e_snow * smoothstep(0.28, 0.76, rime_n + 0.22));
				alb = mix(alb, e_base, e_k);
				snow = max(snow, e_k * e_snow);
				nr.b = mix(nr.b, 0.46, e_k * e_snow * 0.65);
			}
		}
		if (twins_ice_b.z > 0.0) {
			float ds = length(tq_i - twins_ice_b.xy) + n_edge * 0.70 * (twins_ice_b.w - twins_ice_b.z);
			float s_k = 1.0 - smoothstep(twins_ice_b.z, twins_ice_b.w, ds);
			if (s_k > 0.002) {
				float drift_n = patch(tq_i * 0.018 + vec2(8.4, 21.6), 0.0, PATCH_A) * 0.65 + patch(tq_i * 0.065 + vec2(2.3, 13.7), 0.0, PATCH_B) * 0.35;
				vec3 blue_ice = vec3(0.20, 0.42, 0.64) * (0.82 + 0.34 * drift_n);
				vec3 rime_drift = vec3(0.70, 0.78, 0.86) * (0.92 + 0.12 * drift_n);
				vec3 wall_frost = vec3(0.11, 0.15, 0.20) * (0.85 + 0.30 * drift_n);
				vec3 s_flat = mix(blue_ice, rime_drift, smoothstep(0.48, 0.84, drift_n));
				vec3 s_col = mix(wall_frost, s_flat, smoothstep(0.52, 0.74, up));
				alb = mix(alb, s_col, s_k);
				nr.b = mix(nr.b, 0.34, s_k * 0.75);
			}
		}
	}
	// THE LAKES' BEDS (2026-12-22, the SE quality pass: Gate Tarn, 3.5 m deep at its median under the clear water, showed its
	// bed as a bright green lawn): where the bake marks the ground under water (wet near 1) the bed is silt and gravel, toned by
	// a 14 m field, the damp shore (wet below 0.6) as it was. 0: off (every scene but Greater Xanadu)
	if (bed_silt > 0.001) {
#ifdef BIOME_SOILS
		float bed_k = smoothstep(0.6, 0.95, clamp(v_c.r, 0.0, 1.0) * (1.0 - rocky)) * bed_silt;      // (the bake's own mark: `wet` is the soils' ragged edge of it)
#else
		float bed_k = smoothstep(0.6, 0.95, wet) * bed_silt;
#endif
		if (bed_k > 0.001) {
			float bl = dot(alb, vec3(0.3, 0.5, 0.2));
			float bn = vn(v_w.xz * 0.07 + vec2(31.0, 5.0));
			vec3 silt = mix(bed_silt_color, bed_gravel_color, smoothstep(0.45, 0.75, bn)) * (0.75 + 0.9 * clamp(bl, 0.0, 0.5));
			alb = mix(alb, silt, bed_k);
		}
	}
	if (west_on > 0.5) {
		vec2 wi = v_w.xz + noise_off;
		float vent_d = distance(wi, west_vent.xy);
		vec2 westl = west_lava_at(wi);
		vec3 west = vec3(0.0);
#ifndef BIOME_SOILS      // (the rules bring their own glacier)
		west = west_at(wi);
#endif
	if (west.g > 0.02 || westl.x > 0.02 || vent_d < west_vent.w) {
		// THE OPEN VENT'S CONE: bare cinder, dark and rust, its foot ragged; no ice lies on the hot ground
		float vn_e = vn(wi * 0.0125 + vec2(9.0, 4.0)) * 0.6 + vn(wi * 0.061 + vec2(1.0, 7.0)) * 0.4 - 0.5;
		float cinder = 1.0 - smoothstep(west_vent.z * 0.92, west_vent.z * 1.10, vent_d + vn_e * 260.0);
		if (cinder > 0.002) {
			float cn = patch(wi * 0.019 + vec2(31.0, 2.0), 0.0, PATCH_A) * 0.55 + patch(wi * 0.13 + vec2(6.0, 27.0), 0.0, PATCH_B) * 0.45;
			vec3 cc = mix(vec3(0.040, 0.034, 0.033), vec3(0.135, 0.052, 0.032), smoothstep(0.45, 0.78, cn)) * (0.75 + 0.5 * vn(wi * 0.55));
			alb = mix(alb, cc, cinder);
			nr = mix(nr, vec4(0.5, 0.5, 0.92, nr.a), cinder * 0.6);
			forest_k *= 1.0 - cinder;
			sward_t *= 1.0 - cinder;
			snow *= 1.0 - cinder;
		}
#ifndef BIOME_SOILS      // (the rules bring their own glacier)
		// THE ICE: firn on the gentle ground, blue ice where it steepens and breaks (crevasses across the slope, faded to their
		// mean under a pixel), bare dark rock where a wall is too steep to hold any; its edge ragged by three fields
		float ie = patch(wi * 0.0042 + vec2(3.0, 17.0), 0.0, PATCH_A) * 0.42 + patch(wi * 0.021 + vec2(8.0, 5.0), 0.0, PATCH_B) * 0.33 + patch(wi * 0.093 + vec2(14.0, 2.0), 0.0, PATCH_A) * 0.25 - 0.5;
		// (a gully holds it lower down, a spur sheds it: the slope moves the line)
		float ice = smoothstep(0.465, 0.535, west.g + ie * 0.62 - 0.35 * smoothstep(0.97, 0.80, up) * (1.0 - west.g)) * smoothstep(0.50, 0.66, up) * (1.0 - smoothstep(0.02, 0.3, westl.x));
		ice *= smoothstep(west_vent.w * 0.80, west_vent.w * 0.86, vent_d + vn_e * 260.0);
		if (ice > 0.002) {
			float drift_i = patch(wi * 0.011 + vec2(8.4, 21.6), 0.0, PATCH_A) * 0.65 + patch(wi * 0.057 + vec2(2.3, 13.7), 0.0, PATCH_B) * 0.35;
			float bluek = clamp(smoothstep(0.965, 0.80, up) * 0.85 + smoothstep(0.62, 0.86, drift_i) * 0.35, 0.0, 1.0);
			vec3 firn = vec3(0.66, 0.72, 0.79) * (0.88 + 0.18 * drift_i);
			vec3 blue_i = vec3(0.23, 0.43, 0.58) * (0.78 + 0.42 * drift_i);
			vec3 ic = mix(firn, blue_i, bluek);
			// malachite and azurite in the copper country's ice: thin wandering bands, only where the blue ice is bared
			float vb = abs(patch(wi * vec2(0.0031, 0.0052) + vec2(41.0, 7.0), 0.0, PATCH_B) - 0.5);
			vec3 veinc = mix(vec3(0.05, 0.36, 0.24), vec3(0.05, 0.17, 0.46), smoothstep(0.35, 0.65, patch(wi * 0.0017 + vec2(5.0, 29.0), 0.0, PATCH_A)));
			ic = mix(ic, veinc, (1.0 - smoothstep(0.010, 0.045, vb)) * west.b * bluek * 0.6);
			vec2 fall_i = length(v_n.xz) > 0.02 ? normalize(v_n.xz) : vec2(1.0, 0.0);
			float cph = dot(wi, fall_i) / 19.0 + 2.2 * vn(wi * 0.013 + vec2(1.0, 31.0));
			float caa_i = 1.0 - smoothstep(0.12, 0.5, fwidth(cph));
			float crev = (1.0 - smoothstep(0.03, 0.11, abs(fract(cph) - 0.5))) * smoothstep(0.55, 0.75, patch(wi * 0.0083 + vec2(12.0, 3.0), 0.0, PATCH_B));
			ic = mix(ic, vec3(0.045, 0.12, 0.20), mix(0.10, crev, caa_i) * smoothstep(0.985, 0.93, up) * 0.8);
			// the dirty margin: till melting out at the edge
			ic = mix(mix(alb, ic, 0.55), ic, smoothstep(0.0, 0.9, ice));
			alb = mix(alb, ic, ice);
			nr = mix(nr, vec4(0.5, 0.5, mix(0.62, 0.30, bluek), nr.a), ice * 0.85);
			forest_k *= 1.0 - ice;
			sward_t *= 1.0 - ice;
			relief_t *= 1.0 - 0.6 * ice;
		}
#endif
		// THE LAVA'S BED (the melt itself is krator_lava.gdshader's, on its own mesh: xanadu/xa_west_lava.gd): fresh basalt under
		// and beside it, and past the mesh's reach the cracks' glow, so the flow still reads from the next valley
		if (westl.x > 0.02) {
			float bed = smoothstep(0.04, 0.45, westl.x) * step(330.0, vent_d);   // (the crater's floor is its cinders: the lake is a mesh)
			alb = mix(alb, vec3(0.020, 0.018, 0.018) * (0.7 + 0.7 * west_cracks(wi)), bed);
			nr = mix(nr, vec4(0.5, 0.5, 0.88, nr.a), bed * 0.8);
			forest_k *= 1.0 - bed;
			sward_t *= 1.0 - bed;
			snow *= 1.0 - bed;
		}
	}
	}
#ifdef BIOME_SOILS
	float px_m = 0.5 * max(length(dFdx(v_w * 2.0)), length(dFdy(v_w * 2.0)));      // (outside the branch: derivatives only in uniform control flow)
#endif
	// THE SE BASINS' VOLCANIC GROUND (the owner, 2026-12-22, with references: the open ground "rockier and less monotonously
	// grey/brown", the pits' floors "a lusher yellow/green ... a unique microclimate"). Off unless sbv_on. On the open ground:
	// mauve-pink and ochre flats, red scoria and black cinder in drifts, a speckle of dark and red clasts near the eye, the
	// rock faces' weathered red banding. Round each maar (sbv_pits): its rim oxidised orange, its floor a damp yellow-green
	// sward fading up the walls. The texture's own light and dark are kept (the palette is scaled by its luminance)
	if (sbv_on > 0.5) {
		vec2 tq = v_w.xz + noise_off;
		float det = clamp(dot(alb, vec3(0.2126, 0.7152, 0.0722)) / 0.16, 0.6, 1.45);
#ifndef BIOME_SOILS      // (the rules have a row for each of the basins' grounds)
		float flat_k = (1.0 - steep) * (1.0 - snow);
		float f1 = patch(tq * 0.0013 + vec2(5.3, 1.7), 0.0, PATCH_A) * 0.6 + patch(tq * 0.0058 + vec2(2.9, 8.1), 0.0, PATCH_B) * 0.4;
		float f2 = patch(tq * 0.0021 + vec2(13.1, 4.4), 0.0, PATCH_A) * 0.55 + patch(tq * 0.011 + vec2(1.2, 17.9), 0.0, PATCH_B) * 0.45;
		vec3 c_scoria = vec3(0.26, 0.062, 0.030);
		vec3 c_cinder = vec3(0.060, 0.056, 0.060);
		vec3 pal = mix(vec3(0.30, 0.19, 0.20), vec3(0.32, 0.17, 0.07), smoothstep(0.35, 0.70, f2));
		pal = mix(pal, c_scoria, smoothstep(0.58, 0.78, f1));
		pal = mix(pal, c_cinder, smoothstep(0.40, 0.22, f1) * 0.85);
		alb = mix(alb, pal * det, flat_k * 0.62);
		float band = vn(vec2(v_w.y * 0.05, tq.x * 0.0007 + tq.y * 0.0005));
		alb = mix(alb, alb * vec3(1.5, 0.82, 0.70), smoothstep(0.55, 0.80, band) * rocky * 0.7 * (1.0 - snow));
		// the clasts near the eye: grains of a few decimetres, thicker in the drifts (f1), not a camouflage of metre blotches
		float near_k = (1.0 - smoothstep(35.0, 150.0, eye_d0)) * flat_k;
		if (near_k > 0.0) {
			float drift = 0.35 + 0.65 * smoothstep(0.30, 0.75, patch(tq * 0.045 + vec2(3.0, 11.0), 0.0, PATCH_B));
			float g1 = vn(tq * 6.5) * 0.7 + vn(tq * 17.0 + vec2(7.0, 3.0)) * 0.3;
			float g2 = vn(tq * 5.3 + vec2(19.0, 5.0)) * 0.7 + vn(tq * 13.0 + vec2(2.0, 9.0)) * 0.3;
			float clast = smoothstep(0.75 - 0.10 * drift, 0.81 - 0.10 * drift, g1);
			float redc = smoothstep(0.77 - 0.08 * drift, 0.83 - 0.08 * drift, g2);
			alb = mix(alb, c_cinder * 1.3, clast * near_k * 0.75);
			alb = mix(alb, c_scoria * 1.3, redc * (1.0 - clast) * near_k * 0.5);
		}
#endif
		int pn = min(sbv_pit_count, 24);
		for (int pk = 0; pk < pn; pk++) {
			vec4 P = sbv_pits[pk];
			float d = length(tq - P.xy);
			if (d > P.w * 1.35) {
				continue;
			}
			vec4 PH = sbv_pit_h[pk];
			float wall = max(PH.y - PH.x, 1.0);
			float ne = vn(tq * 0.006 + vec2(float(pk) * 3.1, 2.0)) - 0.5;
			// the rim: oxidised scoria, orange-red, broken by the gullies' darker ash
			float kr = (1.0 - smoothstep(0.0, (P.w - P.z) * 0.32, abs(d - P.w * 0.98 + ne * (P.w - P.z) * 0.3)))
				* smoothstep(PH.x + 0.45 * wall, PH.x + 0.85 * wall, v_w.y) * (1.0 - snow);
			alb = mix(alb, vec3(0.34, 0.085, 0.028) * det, kr * 0.62);
#ifndef BIOME_SOILS      // (and one for the pits' floors)
			// the floor: the sheltered, damp microclimate's sward, yellow-green to deep green in drifts
			float kf = (1.0 - smoothstep(P.z * 0.92, P.z * 1.18, d + ne * P.z * 0.3))
				* (1.0 - smoothstep(PH.x + 0.16 * wall, PH.x + 0.42 * wall, v_w.y)) * smoothstep(0.55, 0.82, up) * (1.0 - snow);
			if (kf > 0.0) {
				// not a lawn: olive and deep green in drifts, gold where it dries, mottled at the tussocks' scale near the eye,
				// and the cinder showing through in bare patches
				float gn = patch(tq * 0.021 + vec2(float(pk), 9.0), 0.0, PATCH_A) * 0.5 + patch(tq * 0.07 + vec2(4.0, float(pk)), 0.0, PATCH_B) * 0.3
					+ vn(tq * 0.33 + vec2(float(pk), 1.0)) * 0.2;
				float tus = vn(tq * 1.7 + vec2(3.0, float(pk))) * (1.0 - smoothstep(30.0, 140.0, eye_d0));
				vec3 lush = mix(vec3(0.15, 0.19, 0.030), vec3(0.035, 0.090, 0.020), smoothstep(0.38, 0.66, gn));
				lush = mix(lush, vec3(0.27, 0.22, 0.045), smoothstep(0.70, 0.86, gn) * 0.8);
				lush *= 0.80 + 0.45 * tus;
				float bare = smoothstep(0.66, 0.80, patch(tq * 0.045 + vec2(float(pk) * 7.0, 31.0), 0.0, PATCH_A));
				alb = mix(alb, lush * clamp(det, 0.75, 1.25), kf * 0.85 * (1.0 - 0.75 * bare));
			}
#endif
			// the lower walls: moss and lichen in the gullies, thinning up the slope
			float kw = (1.0 - smoothstep(P.z * 0.95, P.w * 0.9, d)) * (1.0 - smoothstep(PH.x + 0.10 * wall, PH.x + 0.55 * wall, v_w.y))
				* smoothstep(0.35, 0.75, patch(tq * 0.03 + vec2(float(pk) * 5.0, 3.0), 0.0, PATCH_B)) * (1.0 - snow);
			alb = mix(alb, vec3(0.08, 0.12, 0.03) * det, kw * 0.45);
		}
	}
	if (snow > 0.001) {
#ifdef BIOME_SOILS
		vec4 lies = vec4(snow_color * (0.87 + 0.18 * vn(mat2(vec2(0.0180, -0.0466), vec2(0.0080, 0.1047)) * (v_w.xz + noise_off) + bs.slow)), 0.42);
		vec3 ice = bs_glacier_at(v_w.xz + noise_off);
		if (ice.x > 0.0) {
			lies = mix(lies, bs_glacier(vec3(v_w.x + noise_off.x, v_w.y, v_w.z + noise_off.y), v_n, up, ice.y, px_m), ice.x);
			sward_t *= 1.0 - snow * ice.x;
			relief_t *= 1.0 - 0.6 * snow * ice.x;
		}
		alb = mix(alb, lies.rgb, snow);
		nr = mix(nr, vec4(0.5, 0.5, lies.a, nr.a), snow * 0.8);
#else
		alb = mix(alb, snow_color * (0.92 + 0.12 * vn(v_w.xz * 0.05)), snow);
		nr = mix(nr, vec4(0.5, 0.5, 0.42, nr.a), snow * 0.8);
#endif
	}
	ALBEDO = alb;
	// the detail normal only near the eye: at distance its mip-averaged bias would light the ground in blocks by layer mix
	float eye_d = length(v_w - INV_VIEW_MATRIX[3].xyz);
	float detail = (1.0 - clamp(v_c.b * 1.4, 0.0, 1.0)) * (1.0 - smoothstep(25.0, 140.0, eye_d));
	// (top-projected: off a sheer face, where it would run in streaks down the wall)
	vec2 tn = clamp(nr.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * detail * smoothstep(0.25, 0.5, up);
	// top-projected detail: tilt the world normal by the texture's xy (the mesh has no tangents), then into view space
#ifdef BIOME_SOILS
	AO = mix(bs.occ, 1.0, snow) * ng.w;
	vec3 nw = normalize(v_n + bs.lean * (1.0 - 0.6 * snow) + vec3(ng.x, 0.0, ng.y) + vec3(forest_tilt.x, 0.0, forest_tilt.y) * forest_k + vec3(relief_t.x, 0.0, relief_t.y) + vec3(sward_t.x, 0.0, sward_t.y));
#else
	vec3 nw = normalize(v_n + vec3(tn.x, 0.0, tn.y) * 0.55 + vec3(forest_tilt.x, 0.0, forest_tilt.y) * forest_k + vec3(relief_t.x, 0.0, relief_t.y) + vec3(sward_t.x, 0.0, sward_t.y));
#endif
	// A SHEER FACE'S OWN RELIEF (2026-12-15, the owner: the dam gorge's 300 m wall read as falling water): a heightfield's
	// wall is long thin triangles whose normals step from one 4 m column to the next, so its light ran in vertical stripes.
	// A bump laid on the face itself (across it and up it, longer along the beds than up them) tilts it in blocks and
	// ledges, the way a bedded cliff takes the light
#ifdef BIOME_SOILS
	float sheer = 0.0;      // (each rock's own ledges and blocks do it here: bs.lean)
#else
	float sheer = rock_triplanar > 0.5 ? smoothstep(0.55, 0.25, up) * (1.0 - smoothstep(1500.0, 4000.0, eye_d)) : 0.0;
#endif
	if (sheer > 0.0) {
		vec2 hn2 = v_n.xz;
		float hl2 = length(hn2);
		vec2 ht2 = hl2 > 1.0e-3 ? vec2(-hn2.y, hn2.x) / hl2 : vec2(1.0, 0.0);
		vec2 fq2 = vec2(dot(v_w.xz, ht2), v_w.y);
		vec2 s1 = vec2(1.0 / 46.0, 1.0 / 17.0);
		vec2 s2 = vec2(1.0 / 13.0, 1.0 / 5.5);
		float h0 = 9.0 * vn(fq2 * s1 + vec2(4.1, 2.7)) + 2.6 * vn(fq2 * s2 + vec2(8.3, 6.1));
		float ht_ = 9.0 * vn((fq2 + vec2(1.0, 0.0)) * s1 + vec2(4.1, 2.7)) + 2.6 * vn((fq2 + vec2(1.0, 0.0)) * s2 + vec2(8.3, 6.1));
		float hy_ = 9.0 * vn((fq2 + vec2(0.0, 1.0)) * s1 + vec2(4.1, 2.7)) + 2.6 * vn((fq2 + vec2(0.0, 1.0)) * s2 + vec2(8.3, 6.1));
		vec3 tw3 = vec3(ht2.x, 0.0, ht2.y);
		nw = normalize(nw - (tw3 * (ht_ - h0) + vec3(0.0, 1.0, 0.0) * (hy_ - h0)) * 0.9 * sheer);
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	ROUGHNESS = mix(clamp(mix(0.92, nr.b, 0.6) - wet * wet_gloss, 0.3, 1.0), 1.0, forest_k);
	SPECULAR = mix(0.35, 0.15, forest_k);
#ifdef BIOME_SOILS
	SPECULAR *= mix(bs_sheen, 1.0, smoothstep(0.80, 0.62, ROUGHNESS));      // (light(), below; what is smooth, wet or frozen keeps its own)
#endif
	k_specular = SPECULAR;
	if (temp_overlay > 0.5) {
		float t_air = site_temp - lapse * (v_w.y - site_h) + temp_shift;
		float d5 = abs(fract(t_air / 5.0 + 0.5) - 0.5) * 5.0;          // degC from the nearest 5
		float w5 = max(fwidth(t_air), 1e-4);
		float band = 1.0 - 0.45 * (1.0 - smoothstep(0.5 * w5, 1.5 * w5, d5));
		ALBEDO = mix(ALBEDO, temp_ramp(t_air) * band * 0.6, 0.75);
	}
	// the street lamps' glow (off by day and where no town has a lamp map)
	EMISSION = lamp_glow(v_w, normalize(v_n), ALBEDO);
	if (west_on > 0.5) {
		EMISSION += west_glow_at(v_w.xz + noise_off, eye_d0);
	}
	if (debug_mode == 1) { ALBEDO = vec3(macro); }
	if (debug_mode == 9) { ALBEDO = vec3(pave, drift, ruddy); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 2) { ALBEDO = vec3(sand); }
	if (debug_mode == 3) { ALBEDO = vec3(wet); }
	if (debug_mode == 4) { ALBEDO = a_base; NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 5) { ALBEDO = nw * 0.5 + 0.5; }
	if (debug_mode == 6) { ALBEDO = vec3(macro); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 8) { ALBEDO = vec3(0.8); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 11) { ALBEDO = vec3(clamp(v_c.r, 0.0, 1.0), clamp((0.93 - slope_shift - up) / (0.12 * soft), 0.0, 1.0), relief_dbg); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 10) { ALBEDO = forest_dbg; NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 7) { ALBEDO = vec3(fract(v_w.xz * macro_scale * 3.7), 0.0); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
}

// the engine's light written out (lib/klight), so the sun alone takes the clouds' shade
void light() {
#ifdef BIOME_SOILS
	// The gloss of a face turned from the eye (a gully's lee, seen along its slope) is whole up to the edge of the light and gone past it.
	// Black rock is all gloss, and the Godthrone's tip had hard-edged holes and rows of dots in it. There it comes in with the light
	float lit = max(dot(NORMAL, LIGHT), 0.0);
	// A ROUGH GROUND SEEN ALONG ITS FACE (2026-12-26). The engine's light is a sheet's. From a walker's eye level ground lies edge on from some twenty
	// metres off, and a sheet seen so throws the sun back along itself: toward the sun close on half of the ground's light was a white sheen, against an
	// eighth at one's feet, and with the sun behind one it stood over twice as bright as there. So each meadow turned pale and even past the near grass.
	// Turf and rubble hide that in their own hollows (tussocks and stones do it near by): a dry soil keeps bs_sheen of its sheen, and brightens by
	// bs_back at the most as it turns its edge to the eye
	float edge_on = klight_schlick(dot(NORMAL, VIEW));
	float back = (1.0 + dot(LIGHT, VIEW)) * ROUGHNESS - 0.5;      // (klight_std's own, there fd90_m1)
	float held = (1.0 + min(back, bs_back) * edge_on) / (1.0 + back * edge_on);
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, held * klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade), ROUGHNESS, METALLIC,
		SPECULAR_AMOUNT / held * lit / (lit + max(0.1 - dot(NORMAL, VIEW), 1.0e-5)), k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
#else
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
#endif
}
