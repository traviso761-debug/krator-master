// Esper's ground (godot/esper/es_ground.gd): the Catch-Bowl ground-layer pack (godot/data/ground_layers/catch-bowl), projected
// from above in world metres. Gravelly reg is the base; dune sand settles on the gentle dry ground (COLOR.g); slickrock and
// scree take the slopes; the ground darkens and greens a little where the river or the leat wets it (COLOR.r). COLOR.b is the
// ring (0 near, .5 mid, 1 far): the detail normals fade out with it. nr textures: rg = tangent normal xy, b = roughness.
// No pow() on possibly-zero bases (pitfalls 14): every weight is products and clamps.
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;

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
// the strata (the climate pass): beds of strata_m, in packets, drawn per pixel from the world position on each block's own
// bedding (CUSTOM1: its gradient), so they run straight and unbroken across the triangles
uniform float strata_m = 7.0;
uniform float strata_k = 0.0;
// the desert's variety (Esper's pavement, drifts and rust patches: 1); a site whose ground is not a desert turns it down
uniform float desert_variety = 1.0;
// the puna (the climate pass): its tussock gold and straw, the dark soil and rubble between the clumps, linear
uniform vec3 puna_gold = vec3(0.46, 0.27, 0.035);
uniform vec3 puna_straw = vec3(0.60, 0.46, 0.11);
uniform vec3 puna_olive = vec3(0.22, 0.19, 0.06);
uniform vec3 puna_soil = vec3(0.12, 0.075, 0.045);
// the green of a wetter country over the cover: the rain (mm) where it starts and where it is full, and its share; a humid
// lowland (Xanadu's valley, 1,150 mm and warm) sets a lower range than the puna's default
uniform vec2 green_rain = vec2(1000.0, 2400.0);
uniform float green_k = 0.75;
uniform float meadow_var = 0.0;   // 0 off (every scene but the Xanadu sphere's); 1 the green in soft patches and flower drifts
// THE FAR FOREST (the Xanadu sphere's; 0 off, every other scene): past the tree lattice's reach the woods as the ground's own
// canopy, up to the tree line and thinning through a ragged band under it (the climate pass)
uniform float forest_far = 0.0;
uniform float tree_line = 99999.0;                // metres above sea level (the site's climate by the lapse rate: xanadu_open.gd)
uniform float tree_line_soft = 160.0;            // the krummholz band under it
uniform vec2 forest_fade = vec2(900.0, 1700.0);  // the eye distance it comes in over (the lattice's trees thin out to 1.5 km)
uniform vec2 forest_low = vec2(-512.0, -470.0);  // the parkland on the lake's flats: none at .x, the woods' full share by .y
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
varying vec4 v_terr;
uniform float terrace_rise = 2.5;
uniform float terrace_riser = 0.3;
uniform vec3 terrace_tread = vec3(0.085, 0.185, 0.026);   // linear: the paddy's young green, brighter than the sward
uniform vec3 terrace_wall = vec3(0.060, 0.052, 0.040);    // linear: the dry-stone riser, mostly in its own shade

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_c = COLOR;
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_clim = vec4(UV, UV2);
	v_lith = CUSTOM0;
	v_bed = CUSTOM1;
	v_terr = CUSTOM2;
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
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hsh(i);
	float b = hsh(i + vec2(1.0, 0.0));
	float c = hsh(i + vec2(0.0, 1.0));
	float d = hsh(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	if (skylight_hole.z > 0.0 && length(v_w.xz - skylight_hole.xy) < skylight_hole.z) {
		discard;
	}
	// camera-tiled coordinates keep the texture lookups precise far from the origin (pitfalls 14)
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 1024.0) * 1024.0;
	vec2 p = v_w.xz - cam_tile;
	float up = clamp(v_n.y, 0.0, 1.0);
	float soft = slope_soft * mix(1.0, slope_soft_far, smoothstep(slope_far.x, slope_far.y, length(v_w - INV_VIEW_MATRIX[3].xyz)));
	float steep = clamp((0.93 - slope_shift - up) / (0.12 * soft), 0.0, 1.0);
	float rocky = clamp((0.80 - slope_shift - up) / (0.15 * soft), 0.0, 1.0);
	float macro = vn(v_w.xz * macro_scale) * 0.6 + vn(v_w.xz * macro_scale * 3.7) * 0.4;
	float sand = smoothstep(0.35, 0.75, macro * (0.55 + 0.45 * v_c.g)) * (1.0 - steep);
	vec3 a_base = texture(tex_base_albedo, p / tex_base_tile).rgb;
	vec3 a_sand = texture(tex_sand_albedo, p / tex_sand_tile).rgb;
	vec3 a_rock = texture(tex_rock_albedo, p / tex_rock_tile).rgb;
	vec3 a_scree = texture(tex_scree_albedo, p / tex_scree_tile).rgb;
	vec4 n_base = texture(tex_base_nr, p / tex_base_tile);
	vec4 n_sand = texture(tex_sand_nr, p / tex_sand_tile);
	vec4 n_rock = texture(tex_rock_nr, p / tex_rock_tile);
	vec4 n_scree = texture(tex_scree_nr, p / tex_scree_tile);
	// THE WIDER DESERT'S VARIETY (the owner, 2026-11-30: "it's very montonous"). Two coarser fields (about 900 m and 160 m)
	// make the flats read as country, not one sheet: dark desert pavement where the wind took the sand off the gravel
	// (varnished stone, browner), pale drifted sand in the low lee ground, ruddy iron-stained patches. And the textures'
	// repeat is broken at distance by blending each with itself at 6.3x its scale (anti-tiling).
	float eye_d0 = length(v_w - INV_VIEW_MATRIX[3].xyz);
	float far_k = smoothstep(40.0, 260.0, eye_d0) * 0.55;
	a_base = mix(a_base, texture(tex_base_albedo, p / (tex_base_tile * 6.3)).rgb, far_k);
	a_sand = mix(a_sand, texture(tex_sand_albedo, p / (tex_sand_tile * 6.3)).rgb, far_k);
	float m2 = vn(v_w.xz * 0.0011 + vec2(17.0, 5.0)) * 0.6 + vn(v_w.xz * 0.0062 + vec2(3.0, 41.0)) * 0.4;
	float pave = smoothstep(0.56, 0.80, m2) * (1.0 - steep) * desert_variety;
	float drift = smoothstep(0.34, 0.12, m2) * (1.0 - steep) * desert_variety;
	float ruddy = smoothstep(0.62, 0.86, vn(v_w.xz * 0.0021 + vec2(31.0, 9.0))) * desert_variety;
	sand = clamp(sand + drift * 0.55 - pave * 0.6, 0.0, 1.0);
	vec3 alb = mix(a_base, a_sand, sand);
	vec4 nr = mix(n_base, n_sand, sand);
	alb = mix(alb, alb * vec3(0.62, 0.53, 0.45), pave * 0.62);
	alb = mix(alb, alb * vec3(1.10, 1.06, 0.98), drift * 0.45);
	alb = mix(alb, alb * vec3(1.13, 0.91, 0.76), ruddy * 0.40);
	alb = mix(alb, a_scree, steep * (1.0 - rocky));
	nr = mix(nr, n_scree, steep * (1.0 - rocky));
	alb = mix(alb, a_rock, rocky);
	nr = mix(nr, n_rock, rocky);
	float wet = clamp(v_c.r, 0.0, 1.0) * (1.0 - rocky) * (climate_on > 0.5 ? smoothstep(0.86, 0.96, up) : 1.0);
	float snow = 0.0;
	float forest_k = 0.0;
	vec3 forest_dbg = vec3(0.0);   // debug_mode 10: the far forest's share, under the line, the fade
	if (climate_on > 0.5) {
		float rain = site_rain;
		float temp = site_temp - lapse * (v_w.y - site_h);
		float lit = vn(v_w.xz * 0.00045 + vec2(41.0, 17.0));
		if (v_clim.x >= 0.0) {
			rain = v_clim.x * 4080.0;
			temp = v_clim.y * 63.75 - 40.0;
			lit = v_clim.z;
		}
		float lum = dot(alb, vec3(0.3, 0.5, 0.2));
		float grain = clamp(lum / 0.30, 0.55, 1.6);
		float rgrain = grain;
		if (rock_triplanar > 0.5) {
			// the rock texture's grain on a face from the side: x-y and z-y projections weighted by the normal
			vec3 bw = pow(abs(v_n), vec3(4.0));
			bw /= (bw.x + bw.y + bw.z);
			vec3 tx = texture(tex_rock_albedo, vec2(v_w.z, v_w.y) / tex_rock_tile).rgb;
			vec3 tz = texture(tex_rock_albedo, vec2(v_w.x, v_w.y) / tex_rock_tile).rgb;
			vec3 ty = texture(tex_rock_albedo, p / tex_rock_tile).rgb;
			float tl = dot(tx * bw.x + ty * bw.y + tz * bw.z, vec3(0.3, 0.5, 0.2));
			rgrain = mix(grain, clamp(tl / 0.30, 0.45, 1.7), max(rocky, steep));
		}
		vec3 rockc = (v_lith.a > 0.5 ? v_lith.rgb : (far_rock_a.x >= 0.0 ? mix(far_rock_a, far_rock_b, smoothstep(0.25, 0.75, lit)) : litho_colour(lit))) * rgrain;
		if (strata_k > 0.001) {
			// THE STRATA: the bed's place along its block's bedding (y + g . xz), wavering a little; each bed its own shade, a
			// packet of beds its own, a dark parting between beds
			vec2 g = v_bed.a > 0.5 ? v_bed.xy : vec2(0.0);
			// on the faces only (a bed's rings on a gentle dome read as a contour map), and its partings fading with the distance
			float ph = (v_w.y + dot(g, v_w.xz)) / strata_m + 0.25 * vn(v_w.xz * 0.012 + vec2(3.0, 7.0));
			float bi = floor(ph);
			float bf = ph - bi;
			float ed = length(v_w - INV_VIEW_MATRIX[3].xyz);
			float shade = 0.82 + 0.32 * hsh(vec2(bi, 17.0));
			shade *= 0.84 + 0.30 * hsh(vec2(floor(ph / 4.2), 5.0));
			float part = smoothstep(0.0, 0.06, bf) * smoothstep(1.0, 0.94, bf);
			shade *= mix(0.80 + 0.20 * part, 1.0, smoothstep(250.0, 900.0, ed));
			rockc *= mix(1.0, shade, strata_k * smoothstep(0.15, 0.6, max(rocky, steep)));
		}
		float cover = smoothstep(-4.0, 5.0, temp) * smoothstep(250.0, 700.0, rain);
		float bare = 1.0 - cover;
		// THE PUNA: the tussocks' gold and straw in patches (a 125 m and a 20 m field), the dark soil and rubble between the
		// clumps in their own patches (a 290 m field), the texture's grain kept; where the cover is
		float pg = vn(v_w.xz * 0.008 + vec2(7.0, 2.0)) * 0.6 + vn(v_w.xz * 0.05 + vec2(1.0, 8.0)) * 0.4;
		vec3 puna = mix(puna_gold, puna_straw, smoothstep(0.30, 0.80, pg));
		// the olive of the greener swales and the cold slopes, the dark soil and rubble in patches, and the tussocks' own mottle
		// (a 60 m and a 14 m field: their shadows and the bare ground between, which a far pixel averages into a darker gold)
		puna = mix(puna, puna_olive, smoothstep(0.55, 0.85, vn(v_w.xz * 0.0021 + vec2(11.0, 4.0))) * 0.55);
		puna = mix(puna, puna_soil, smoothstep(0.60, 0.86, vn(v_w.xz * 0.0035 + vec2(19.0, 23.0))) * 0.75);
		float mott = vn(v_w.xz * 0.017 + vec2(2.0, 13.0)) * 0.6 + vn(v_w.xz * 0.07 + vec2(9.0, 1.0)) * 0.4;
		puna *= 0.62 + 0.55 * smoothstep(0.25, 0.75, mott);
		float grass = cover * (1.0 - rocky) * (1.0 - steep * 0.6);
		alb = mix(alb, puna * grain, grass * 0.88);
		alb = mix(alb, rockc, clamp(max(rocky, steep * 0.85) + bare * 0.55 * (1.0 - wet), 0.0, 1.0));
		float green = smoothstep(green_rain.x, green_rain.y, rain) * smoothstep(1.0, 9.0, temp) * (1.0 - rocky);
		vec3 gm = vec3(0.055, 0.12, 0.032);
		float mlit = 1.0;
		if (meadow_var > 0.001) {
			// THE MEADOW SEEN FROM AFAR (the Xanadu sphere's look, 01-FLORA-AIR-PLAN.md P4): past the sward's 200 m the flat
			// green read as baize on every hill; here a 250 m and a 50 m field between a deep blue-green and a light
			// yellow-green, and drifts of gold flowers, painterly and soft
			float mv = vn(v_w.xz * 0.004 + vec2(41.0, 17.0)) * 0.6 + vn(v_w.xz * 0.019 + vec2(3.0, 57.0)) * 0.4;
			vec3 mvc = mix(vec3(0.034, 0.088, 0.036), vec3(0.090, 0.160, 0.038), smoothstep(0.25, 0.75, mv));
			float fl = smoothstep(0.70, 0.88, vn(v_w.xz * 0.011 + vec2(13.0, 71.0)));
			mvc = mix(mvc, vec3(0.15, 0.14, 0.035), fl * 0.45);
			gm = mix(gm, mvc, meadow_var);
			// and the patches' light and shade on the whole sward (the green alone moved too little under green_k to read)
			mlit = mix(1.0, mix(0.78, 1.18, smoothstep(0.2, 0.8, mv)), meadow_var * grass);
		}
		alb = mix(alb, gm * (0.6 + lum * 2.0), green * green_k);
		alb *= mlit;
		if (forest_far > 0.001) {
			// THE FAR FOREST (01-FLORA-AIR-PLAN.md P4): woods with meadow clearings, fuller on the valley walls than on the flats,
			// none on rock, scree or the wet channels (COLOR.b is the ring's coarseness, not a mask: it held the forest off every far ring); a ragged tree line by the climate, the trees thinning in a band
			// under it. Its fields are keyed to the scene frame (noise_off) so they hold still through a rebase
			vec2 q = v_w.xz + noise_off;
			float jag = (vn(q * 0.0031 + vec2(5.0, 23.0)) - 0.5) * 2.4 * tree_line_soft;
			float below = 1.0 - smoothstep(tree_line - tree_line_soft + jag, tree_line + 0.25 * tree_line_soft + jag, v_w.y);
			float krumm = smoothstep(tree_line - 2.2 * tree_line_soft + jag, tree_line - 0.4 * tree_line_soft + jag, v_w.y);
			float dens = mix(0.64, 0.92, smoothstep(0.985, 0.90, up)) * smoothstep(forest_low.x, forest_low.y, v_w.y);
			dens *= 1.0 - 0.55 * krumm;
			if (forest_thin.z > 0.0) {
				dens *= mix(0.22, 1.0, smoothstep(forest_thin.z * 0.8, forest_thin.z * 1.2, length(q - forest_thin.xy)));
			}
			float gv = vn(q * 0.0031 + vec2(19.0, 3.0)) * 0.5 + vn(q * 0.0123 + vec2(7.0, 41.0)) * 0.32 + vn(q * 0.047 + vec2(2.0, 17.0)) * 0.18;
			// a soft, ragged woods edge (a hard one drew camouflage blobs on the 2026-12-07 shots)
			float fm = smoothstep(1.0 - dens - 0.17, 1.0 - dens + 0.13, gv);
			fm *= below * (1.0 - rocky) * (1.0 - steep * 0.55) * (1.0 - smoothstep(0.25, 0.6, clamp(v_c.r, 0.0, 1.0)));
			fm *= smoothstep(forest_fade.x, forest_fade.y, eye_d0) * forest_far;
			forest_dbg = vec3(fm, below, smoothstep(forest_fade.x, forest_fade.y, eye_d0) * (1.0 - rocky));
			if (fm > 0.001) {
				// the crowns: a 9 m and a 3 m field, lit tops and dark gaps, faded to their mean where a pixel spans a crown
				vec2 cq = q * 0.11;
				float aa = 1.0 - smoothstep(0.35, 1.2, length(fwidth(cq)));
				float cr = smoothstep(0.22, 0.78, vn(cq) * 0.65 + vn(q * 0.37 + vec2(3.0, 9.0)) * 0.35);
				cr = mix(0.5, cr, aa);
				// the stands: deep blue-green, mid green, olive, and the dark conifers near the line
				float st = vn(q * 0.0058 + vec2(29.0, 11.0));
				vec3 fc = mix(vec3(0.020, 0.050, 0.032), vec3(0.042, 0.088, 0.030), smoothstep(0.2, 0.6, st));
				fc = mix(fc, vec3(0.074, 0.094, 0.028), smoothstep(0.62, 0.9, st) * 0.8);
				fc = mix(fc, vec3(0.017, 0.038, 0.030), krumm * 0.85);
				// the sphere's blossoming crowns: a few in pink and in amber, a 12 m cell each
				vec2 bc = floor(q / 12.0);
				float bl = hsh(bc + vec2(311.0, 7.0));
				vec3 bloom = hsh(bc + vec2(5.0, 917.0)) < 0.5 ? vec3(0.20, 0.075, 0.085) : vec3(0.20, 0.090, 0.020);
				fc = mix(fc, bloom, step(0.965, bl) * (1.0 - krumm) * mix(0.25, 0.6, aa));
				alb = mix(alb, fc * mix(0.58, 1.18, cr), fm);
				forest_k = fm;
			}
		}
		// THE SNOW: patches, not a coat: above the line a 160 m field and a 40 m one decide where it lies, thickening with the
		// height (all of it 500 m up); the gentler ground only (a face steeper than ~35 degrees sheds it)
		float sn = (vn(v_w.xz * 0.004 + vec2(3.0, 9.0)) + 0.5 * vn(v_w.xz * 0.019 + vec2(13.0, 5.0)) - 0.75) * snow_soft * 1.8;
		float above = smoothstep(snow_line - snow_soft, snow_line + snow_soft, v_w.y + sn);
		float patchy = vn(v_w.xz * 0.0062 + vec2(29.0, 3.0)) * 0.65 + vn(v_w.xz * 0.025 + vec2(5.0, 31.0)) * 0.35;
		float deep = clamp((v_w.y - snow_line) / 500.0, 0.0, 1.0);
		// the slope's share as a wide ramp (a narrow one draws a sawtooth contour across a cliff's long triangles)
		snow = above * smoothstep(0.62 - deep * 0.5, 0.74 - deep * 0.4, patchy) * pow(smoothstep(0.30, 0.97, up), 1.6);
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
	if (wet_mix > 0.001) {
		// the bog in patches (a 20 m field), the cushions' own mottle (a 5 m one) and the darker water-filled hollows, not a lawn
		float wl = dot(alb, vec3(0.3, 0.5, 0.2));
		float pw = 0.55 + 0.45 * vn(v_w.xz * 0.05 + vec2(17.0, 3.0));
		float cm = vn(v_w.xz * 0.21 + vec2(4.0, 19.0));
		vec3 bog = wet_color * (0.55 + wl * 2.2) * (0.70 + 0.55 * cm);
		bog = mix(bog, bog * vec3(0.55, 0.62, 0.70), smoothstep(0.62, 0.82, vn(v_w.xz * 0.09 + vec2(23.0, 11.0))) * 0.6);
		alb = mix(alb, bog, smoothstep(0.15, 0.75, wet) * wet_mix * pw);
	}
	alb *= 0.86 + 0.28 * macro;
	if (verdure > 0.001) {
		float gk = verdure * (1.0 - rocky) * (1.0 - steep * 0.7);
		float patchy = smoothstep(0.30, 0.72, vn(v_w.xz * 0.021 + vec2(5.0, 61.0)) * 0.55 + vn(v_w.xz * 0.11 + vec2(23.0, 7.0)) * 0.45);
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
		float damp = smoothstep(0.55, 0.85, vn(v_w.xz * 0.012 + vec2(7.0, 3.0)));
		vec3 salt = a_salt * vec3(1.32, 1.30, 1.24);
		salt = mix(salt, salt * vec3(1.12, 1.12, 1.10), ridge * 0.6);
		salt = mix(salt, salt * vec3(0.62, 0.60, 0.58), damp * 0.55);
		alb = mix(alb, salt, crust);
		nr = mix(nr, n_salt, crust);
	}
	if (snow > 0.001) {
		alb = mix(alb, snow_color * (0.92 + 0.12 * vn(v_w.xz * 0.05)), snow);
		nr = mix(nr, vec4(0.5, 0.5, 0.42, nr.a), snow * 0.8);
	}
	ALBEDO = alb;
	// the detail normal only near the eye: at distance its mip-averaged bias would light the ground in blocks by layer mix
	float eye_d = length(v_w - INV_VIEW_MATRIX[3].xyz);
	float detail = (1.0 - clamp(v_c.b * 1.4, 0.0, 1.0)) * (1.0 - smoothstep(25.0, 140.0, eye_d));
	vec2 tn = clamp(nr.rg * 2.0 - 1.0, vec2(-1.0), vec2(1.0)) * detail;
	// top-projected detail: tilt the world normal by the texture's xy (the mesh has no tangents), then into view space
	vec3 nw = normalize(v_n + vec3(tn.x, 0.0, tn.y) * 0.55);
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	ROUGHNESS = mix(clamp(mix(0.92, nr.b, 0.6) - wet * wet_gloss, 0.3, 1.0), 1.0, forest_k);
	SPECULAR = mix(0.35, 0.15, forest_k);
	if (debug_mode == 1) { ALBEDO = vec3(macro); }
	if (debug_mode == 9) { ALBEDO = vec3(pave, drift, ruddy); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 2) { ALBEDO = vec3(sand); }
	if (debug_mode == 3) { ALBEDO = vec3(wet); }
	if (debug_mode == 4) { ALBEDO = a_base; NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 5) { ALBEDO = nw * 0.5 + 0.5; }
	if (debug_mode == 6) { ALBEDO = vec3(macro); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 8) { ALBEDO = vec3(0.8); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 10) { ALBEDO = forest_dbg; NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
	if (debug_mode == 7) { ALBEDO = vec3(fract(v_w.xz * macro_scale * 3.7), 0.0); NORMAL = normalize((VIEW_MATRIX * vec4(v_n, 0.0)).xyz); }
}
