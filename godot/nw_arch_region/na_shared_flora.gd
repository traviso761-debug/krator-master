extends RefCounted
## Unified NW Ultramafic-Serpentinite-Surtseyan-Foredeep Region 5-Stage Botanical Builder & Scatterer
## (`godot/nw_arch_region/na_shared_flora.gd`).
##
## Knits The Arch (`arch`), Steaming Seamounts (`steaming-seamounts`), The Drownlands (`drownlands`),
## and Arcflow / Kulaneva (`arcflow`) into one coherent biogeological region via:
##   - 18 shared regional species across 5 clades (serpentinite/Lost-City brucite, 16-25% Ni electric
##     `tealsap` hyperaccumulators, New Caledonian Gondwanan refuge canopy, Surtseyan/macrotidal strand
##     & subtidal `shoalkelp`, and `Mere-Upe` watershed fen species)
##   - 26 biome-endemic & two-biosphere specialist species (including two-faced Nernst `curtain_frond`,
##     thermotropic `steamfan`, mineralized coal-measure associates, and Arcflow's Earth vs `Mg/Ca > 8`
##     ruby-crimson Carnelian *Erythrophyll* radiation)
##   - 44 total species x 5 growth stages = 220 dual-surface 1K-PBR bark/tealsap/brucite/carnelian-chitin
##     + `(cols_n, rows_n)` 3D cupped alpha-cutout botanical atlas prototypes (`roughness >= 0.84`,
##     `clearcoat_enabled = false`, strictly `0` ecological bioluminescence day or night!).

const KRand := preload("res://tests/rand/krand.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGE_SCALES: Array[float] = [0.25, 0.48, 0.76, 1.05, 1.25]
const DROWN_TRIMLINE_Y: float = 48.0
const AUGER_CENTER: Vector2 = Vector2(64.0, -28.0)
const AUGER_OASIS_R: float = 45.0
const BLEACH_SWATH_HALF_W: float = 34.0

# 1. 18 Shared Biogeological Species Knitting the 4 NW Biomes
const SHARED_REGIONAL_SPECIES: Array[String] = [
	# Clade A — Ultramafic Serpentinite & Lost-City pH 11.5 Seep Matrix (`arch` + `steaming-seamounts` + `drownlands` + `arcflow`)
	"brucitecushion", "serpentinescrub", "spleensword", "seepcomb",
	# Clade B — 16-25% Ni Electric-Teal-Sap (`tealsap`) Hyperaccumulators (`arch` + `drownlands`, `0` on `drownlands/drowned`!)
	"verdigrismangrove", "pycnandra", "tealcoppice", "verdigris",
	# Clade C — New Caledonian Gondwanan Ultramafic Refuge Canopy (`arch` + `steaming-seamounts/caldera` + `drownlands/skerry >= +48 m`)
	"araucaria", "kauri", "gymnostoma", "nepenthes",
	# Clade D — Surtseyan / Macrotidal Tsunami-Coast & Subtidal Kelp (`arch/{sound,cove}` + `steaming-seamounts` + `drownlands`)
	"tsunamipandan", "strandcasuarina", "shoalkelp", "stormwrack",
	# Clade E — Arch-to-Arcflow `Mere-Upe` Watershed & Fen Matrix (`arch/lakes` + `drownlands/drowned` + `arcflow`)
	"fenreed", "bogwillow",
]

# 2. Biome-Endemic & Two-Biosphere Specialist Species
const ARCH_SS_ENDEMIC_SPECIES: Array[String] = [
	"curtain_frond", "steamfan", "spraymat", "lavaleaf", "scoriafern", "paperbark_arch", "limeshelf",
]

const DROWN_ENDEMIC_SPECIES: Array[String] = [
	"coalfern", "seagrass_meadow", "trenchsponge", "scurvygrass", "paperbark_arch",
]

const ARCFLOW_EARTH_SPECIES: Array[String] = [
	"klint_spruce", "silver_birch", "black_alder", "small_linden", "alvar_juniper",
	"sweetgale", "bog_sundew", "blue_hepatica", "dyers_woad",
]

const ARCFLOW_CARNELIAN_SPECIES: Array[String] = [
	"carnelian_organpipe", "erythra_veil", "bladder_tether", "agate_window", "blood_strangler",
]

# Tall rigid trees barred below `+48.0 m` megatsunami trimline on `drownlands`!
const RIGID_REFUGE_TREES: Array[String] = [
	"araucaria", "kauri", "pycnandra", "gymnostoma", "nepenthes",
]

# Ultramafic-obligate Ni-hyperaccumulators & brucite species barred on sedimentary `drownlands/drowned` (`ultramafic == 0`)!
const ULTRAMAFIC_OBLIGATE_SPECIES: Array[String] = [
	"verdigrismangrove", "pycnandra", "tealcoppice", "verdigris", "brucitecushion", "serpentinescrub",
]

const TREE_SPECIES: Array[String] = [
	"verdigrismangrove", "pycnandra", "araucaria", "kauri", "gymnostoma",
	"tsunamipandan", "strandcasuarina", "bogwillow", "paperbark_arch",
	"klint_spruce", "silver_birch", "black_alder", "small_linden", "alvar_juniper",
	"carnelian_organpipe", "erythra_veil",
]


static func species_for_biome(biome_id: String) -> Array[String]:
	var out: Array[String] = []
	out.append_array(SHARED_REGIONAL_SPECIES)
	match biome_id:
		"arch", "steaming-seamounts":
			for sp: String in ARCH_SS_ENDEMIC_SPECIES:
				if not out.has(sp):
					out.append(sp)
		"drownlands":
			for sp: String in DROWN_ENDEMIC_SPECIES:
				if not out.has(sp):
					out.append(sp)
		"arcflow":
			out.append_array(ARCFLOW_EARTH_SPECIES)
			out.append_array(ARCFLOW_CARNELIAN_SPECIES)
			if not out.has("limeshelf"):
				out.append("limeshelf")
	return out


static func bleach_swath_dist(x: float, z: float) -> float:
	return absf(-0.4695 * x + 0.8829 * (z + 6.0))


static func is_carnelian_zone(station_id: String, x: float, py: float, z: float) -> bool:
	match station_id:
		"klint":
			return false
		"koski":
			return z > 35.0
		"seep":
			return z < -19.0 and not (-31.0 < x and x < 33.0 and -23.0 < z and z < 43.0)
		"neva":
			return py > 51.4
		"auger":
			var d_aug := Vector2(x, z).distance_to(AUGER_CENTER)
			var d_sw := bleach_swath_dist(x, z)
			return d_aug > (AUGER_OASIS_R + 0.8) and d_sw > (BLEACH_SWATH_HALF_W + 0.8)
	return false


static func grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_k: float = 0.20) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, clampf(align_k, 0.0, 1.0)).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := fwd.cross(up)
	if right.length_squared() < 1e-6:
		right = Vector3.RIGHT
	else:
		right = right.normalized()
	fwd = up.cross(right).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func add_tube(st: SurfaceTool, pts: Array[Vector3], rads: Array[float], cols: Array[Color], segs: int = 8, uv_tile_y: float = 0.65) -> void:
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	var nrms: Array = []
	var cum_y: Array[float] = [0.0]
	var prev_up := Vector3.RIGHT
	for i: int in range(n):
		if i > 0:
			cum_y.append(cum_y[i - 1] + pts[i].distance_to(pts[i - 1]) * uv_tile_y)
		var t_dir: Vector3
		if i == 0:
			t_dir = (pts[1] - pts[0]).normalized()
		elif i == n - 1:
			t_dir = (pts[n - 1] - pts[n - 2]).normalized()
		else:
			t_dir = (pts[i + 1] - pts[i - 1]).normalized()
		if t_dir.length_squared() < 1e-6:
			t_dir = Vector3.UP
		var side := t_dir.cross(prev_up)
		if side.length_squared() < 1e-5:
			side = t_dir.cross(Vector3.FORWARD if absf(t_dir.y) > 0.9 else Vector3.UP)
		side = side.normalized()
		var up_v := side.cross(t_dir).normalized()
		prev_up = up_v
		var rp: Array[Vector3] = []
		var rn: Array[Vector3] = []
		for j: int in range(segs):
			var a := float(j) * TAU / float(segs)
			var nrm := (side * cos(a) + up_v * sin(a)).normalized()
			rp.append(pts[i] + nrm * rads[i])
			rn.append(nrm)
		rings.append(rp)
		nrms.append(rn)
	for i2: int in range(n - 1):
		var c0 := cols[i2]
		var c1 := cols[i2 + 1]
		var r0: Array = rings[i2]
		var r1: Array = rings[i2 + 1]
		var n0: Array = nrms[i2]
		var n1: Array = nrms[i2 + 1]
		var v0 := cum_y[i2]
		var v1 := cum_y[i2 + 1]
		for j2: int in range(segs):
			var jn := (j2 + 1) % segs
			var u0 := float(j2) / float(segs) * 2.0
			var u1 := float(j2 + 1) / float(segs) * 2.0
			var tp: Array[Vector3] = [r0[j2], r1[j2], r0[jn], r0[jn], r1[j2], r1[jn]]
			var tn: Array[Vector3] = [n0[j2], n1[j2], n0[jn], n0[jn], n1[j2], n1[jn]]
			var tc: Array[Color] = [c0, c1, c0, c0, c1, c1]
			var tuv: Array[Vector2] = [Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v0), Vector2(u1, v0), Vector2(u0, v1), Vector2(u1, v1)]
			for k: int in range(6):
				st.set_color(tc[k])
				st.set_normal(tn[k])
				st.set_uv(tuv[k])
				st.add_vertex(tp[k])


static func _add_mound_dome(st: SurfaceTool, center: Vector3, rx: float, ry: float, rz: float, col_bot: Color, col_top: Color, r_segs: int = 12, v_rings: int = 6) -> void:
	for iv: int in range(v_rings):
		var v0 := float(iv) / float(v_rings)
		var v1 := float(iv + 1) / float(v_rings)
		var p0 := v0 * PI * 0.5
		var p1 := v1 * PI * 0.5
		var c0 := col_bot.lerp(col_top, v0)
		var c1 := col_bot.lerp(col_top, v1)
		for ir: int in range(r_segs):
			var a0 := float(ir) * TAU / float(r_segs)
			var a1 := float(ir + 1) * TAU / float(r_segs)
			var wob0 := 1.0 + 0.09 * sin(a0 * 3.0 + v0 * 4.0)
			var wob1 := 1.0 + 0.09 * sin(a1 * 3.0 + v1 * 4.0)
			var q00 := center + Vector3(cos(a0) * cos(p0) * rx * wob0, sin(p0) * ry, sin(a0) * cos(p0) * rz * wob0)
			var q10 := center + Vector3(cos(a1) * cos(p0) * rx * wob1, sin(p0) * ry, sin(a1) * cos(p0) * rz * wob1)
			var q01 := center + Vector3(cos(a0) * cos(p1) * rx * wob0, sin(p1) * ry, sin(a0) * cos(p1) * rz * wob0)
			var q11 := center + Vector3(cos(a1) * cos(p1) * rx * wob1, sin(p1) * ry, sin(a1) * cos(p1) * rz * wob1)
			var n00 := (q00 - center + Vector3(0.0, 0.28, 0.0)).normalized()
			var n11 := (q11 - center + Vector3(0.0, 0.28, 0.0)).normalized()
			var uv00 := Vector2(float(ir) / float(r_segs) * 2.0, v0 * 1.5)
			var uv10 := Vector2(float(ir + 1) / float(r_segs) * 2.0, v0 * 1.5)
			var uv01 := Vector2(float(ir) / float(r_segs) * 2.0, v1 * 1.5)
			var uv11 := Vector2(float(ir + 1) / float(r_segs) * 2.0, v1 * 1.5)
			for tv: Array in [
				[q00, q01, q10, c0, c1, c0, n00, uv00, uv01, uv10],
				[q10, q01, q11, c0, c1, c1, n11, uv10, uv01, uv11],
			]:
				for k: int in range(3):
					st.set_color(tv[3 + k] as Color)
					st.set_normal(tv[6] as Vector3)
					st.set_uv(tv[7 + k] as Vector2)
					st.add_vertex(tv[k] as Vector3)


static func _add_atlas_spray(
	st: SurfaceTool,
	pivot: Vector3,
	out_dir: Vector3,
	card_w: float,
	card_h: float,
	n_cards: int,
	spread_rad: float,
	droop: float,
	col_root: Color,
	col_tip: Color,
	cols_n: int,
	rows_n: int,
	cell_idx: int,
	stem_at_top: bool,
	seed_i: int,
	arch_down: float = 0.22
) -> Vector3:
	## Emits 3D cupped, arched alpha-scissor botanical sprays mapped cleanly to an individual cell
	## of any `(cols_n x rows_n)` texture atlas (`1x1`, `3x1` `spleenwort`, `3x2` `sweetgale`, `3x3`,
	## `0` neighbor-cell bleed, `0` upside-down stems, upward-biased 3D dome normals!).
	var dir := (out_dir.normalized() + Vector3(0.0, -droop, 0.0)).normalized()
	var face_n := Vector3.UP - dir * Vector3.UP.dot(dir)
	if face_n.length_squared() < 1e-5:
		face_n = Vector3.RIGHT - dir * dir.x
	face_n = face_n.normalized()
	var side_x := dir.cross(face_n).normalized()
	var basis := Basis(side_x, dir, face_n)

	var cn := maxi(1, cols_n)
	var rn := maxi(1, rows_n)
	var step_u := 1.0 / float(cn)
	var step_v := 1.0 / float(rn)
	var pad_u := (0.024 if cn > 1 else 0.008) * step_u
	var pad_v := (0.024 if rn > 1 else 0.008) * step_v
	var tip_world := pivot + dir * card_h

	for k: int in range(n_cards):
		var c_pick := posmod(cell_idx + k, cn * rn)
		var cx := c_pick % cn
		var cy := int(c_pick / cn)
		var u0 := float(cx) * step_u + pad_u
		var u1 := float(cx + 1) * step_u - pad_u
		var v_root := (float(cy) * step_v + pad_v) if stem_at_top else (float(cy + 1) * step_v - pad_v)
		var v_tip := (float(cy + 1) * step_v - pad_v) if stem_at_top else (float(cy) * step_v + pad_v)
		var v_mid := 0.5 * (v_root + v_tip)

		var f := 0.0 if n_cards == 1 else (float(k) / float(n_cards - 1) - 0.5) * 2.0
		var fan_a := -f * spread_rad
		var cup_a := 0.25 * (-1.0 if (k % 2 == 1) else 1.0) * (0.0 if n_cards == 1 else 1.0)
		var roll_a := (fmod(float(seed_i * 19 + k * 37) * 0.137, 1.0) - 0.5) * 0.40
		var c_bas := basis * Basis(Vector3.FORWARD, fan_a) * Basis(Vector3.RIGHT, cup_a) * Basis(Vector3.UP, roll_a)

		var hw := card_w * 0.5
		var bend := -card_h * arch_down
		var p_b0 := pivot + c_bas * Vector3(-hw * 0.76, -0.03 * card_h, 0.0)
		var p_b1 := pivot + c_bas * Vector3( hw * 0.76, -0.03 * card_h, 0.0)
		var p_m0 := pivot + c_bas * Vector3(-hw, card_h * 0.50, bend * 0.34)
		var p_m1 := pivot + c_bas * Vector3( hw, card_h * 0.50, bend * 0.34)
		var p_t0 := pivot + c_bas * Vector3(-hw * 0.80, card_h * 0.98, bend)
		var p_t1 := pivot + c_bas * Vector3( hw * 0.80, card_h * 0.98, bend)

		var c_mid := col_root.lerp(col_tip, 0.52)
		var n_base := ((c_bas * Vector3(0.0, 0.24, 0.97)) + Vector3(0.0, 0.52, 0.0)).normalized()
		var n_tip_v := ((c_bas * Vector3(0.0, 0.42, 0.90)) + Vector3(0.0, 0.62, 0.0)).normalized()

		for quad: Array in [
			[p_b0, p_m0, p_m1, p_b1, col_root, c_mid, Vector2(u0, v_root), Vector2(u0, v_mid), Vector2(u1, v_mid), Vector2(u1, v_root), n_base],
			[p_m0, p_t0, p_t1, p_m1, c_mid, col_tip, Vector2(u0, v_mid), Vector2(u0, v_tip), Vector2(u1, v_tip), Vector2(u1, v_mid), n_tip_v],
		]:
			var q0 := quad[0] as Vector3
			var q1 := quad[1] as Vector3
			var q2 := quad[2] as Vector3
			var q3 := quad[3] as Vector3
			var ca := quad[4] as Color
			var cb := quad[5] as Color
			var uv0 := quad[6] as Vector2
			var uv1 := quad[7] as Vector2
			var uv2 := quad[8] as Vector2
			var uv3 := quad[9] as Vector2
			var qn := quad[10] as Vector3
			for tv: Array in [
				[q0, q1, q2, ca, cb, cb, uv0, uv1, uv2],
				[q0, q2, q3, ca, cb, ca, uv0, uv2, uv3],
			]:
				for vi: int in range(3):
					st.set_color(tv[3 + vi] as Color)
					st.set_normal(qn)
					st.set_uv(tv[6 + vi] as Vector2)
					st.add_vertex(tv[vi] as Vector3)

	return tip_world


static func _commit_dual(st_bark: SurfaceTool, bark_mat: Material, has_bark: bool, st_leaf: SurfaceTool, leaf_mat: Material, has_leaf: bool) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var s_idx := 0
	if has_bark:
		st_bark.commit(mesh)
		if bark_mat != null and mesh.get_surface_count() > s_idx:
			mesh.surface_set_material(s_idx, bark_mat)
		s_idx = mesh.get_surface_count()
	if has_leaf:
		st_leaf.commit(mesh)
		if leaf_mat != null and mesh.get_surface_count() > s_idx:
			mesh.surface_set_material(s_idx, leaf_mat)
	return mesh


static func _mat(mats: Dictionary, key: String, fallback_key: String = "bark_araucaria") -> Material:
	if mats.has(key) and mats[key] != null:
		return mats[key] as Material
	if mats.has(fallback_key) and mats[fallback_key] != null:
		return mats[fallback_key] as Material
	return null


static func build_species_stage_mesh(species: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]
	var st_b := SurfaceTool.new()
	st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_l := SurfaceTool.new()
	st_l.begin(Mesh.PRIMITIVE_TRIANGLES)
	var has_b := false
	var has_l := false

	var bark_mat: Material = _mat(mats, "bark_araucaria")
	var leaf_mat: Material = _mat(mats, "leaf_coppice", "bark_araucaria")

	match species:
		"araucaria":
			# New Caledonian *Araucaria columnaris* — towering narrow columnar conifer with candelabra branch tiers!
			bark_mat = _mat(mats, "bark_araucaria")
			leaf_mat = _mat(mats, "leaf_juniper")
			var h := 23.0 * sc
			var r0 := 0.56 * sc
			var lean := 0.75 * sc
			add_tube(
				st_b,
				[Vector3(0, -0.35, 0), Vector3(lean * 0.2, h * 0.30, 0), Vector3(lean * 0.6, h * 0.68, 0.1 * sc), Vector3(lean, h, 0.2 * sc)],
				[r0 * 1.38, r0 * 0.90, r0 * 0.56, r0 * 0.18],
				[Color(0.62, 0.56, 0.50), Color(0.68, 0.62, 0.56), Color(0.72, 0.66, 0.58), Color(0.64, 0.60, 0.54)],
				9
			)
			has_b = true
			var tiers := 6 + stage_idx * 2
			for t: int in range(tiers):
				var tf := float(t) / float(maxi(1, tiers - 1))
				var ty := h * (0.18 + 0.80 * tf)
				var tx := lean * (0.12 + 0.86 * tf)
				# Narrow column profile characteristic of *Araucaria columnaris*
				var col_env := sin(clampf(tf * 0.85 + 0.15, 0.1, 1.0) * PI * 0.85)
				var bl := (1.45 + 1.15 * col_env) * sc
				var n_arm := 5 if stage_idx >= 2 else 4
				for j: int in range(n_arm):
					var ang := float(j) * TAU / float(n_arm) + float(t) * 0.64
					var dir := Vector3(cos(ang), 0.26, sin(ang)).normalized()
					var p0 := Vector3(tx, ty, 0.15 * tf * sc)
					var p1 := p0 + dir * (bl * 0.72) + Vector3(0, 0.24 * sc, 0)
					add_tube(st_b, [p0, p1], [r0 * 0.20, r0 * 0.07], [Color(0.58, 0.52, 0.46), Color(0.46, 0.54, 0.40)], 5)
					_add_atlas_spray(
						st_l, p0 + dir * (bl * 0.24), Vector3(cos(ang), 0.34, sin(ang)),
						1.45 * sc, bl * 0.92, 2, 0.34, -0.10,
						Color(0.32, 0.58, 0.30), Color(0.46, 0.76, 0.38),
						3, 3, t * 3 + j, false, t * 11 + j, 0.10
					)
					has_l = true
			_add_atlas_spray(
				st_l, Vector3(lean, h * 0.94, 0.2 * sc), Vector3(0.05, 1.0, 0.0),
				1.3 * sc, 1.8 * sc, 3, 0.44, 0.0,
				Color(0.36, 0.64, 0.32), Color(0.52, 0.82, 0.42),
				3, 3, 2, false, stage_idx + 17, 0.08
			)

		"kauri":
			# Gondwanan *Agathis* emergent — massive clean cylindrical bole with spreading high crown!
			bark_mat = _mat(mats, "bark_araucaria")
			leaf_mat = _mat(mats, "leaf_mangrove")
			var h2 := 24.0 * sc
			var rk := 0.88 * sc
			add_tube(
				st_b,
				[Vector3(0, -0.40, 0), Vector3(0.05 * sc, h2 * 0.35, 0), Vector3(-0.06 * sc, h2 * 0.68, 0.05 * sc), Vector3(0, h2 * 0.84, 0)],
				[rk * 1.42, rk * 1.04, rk * 0.88, rk * 0.52],
				[Color(0.72, 0.68, 0.64), Color(0.78, 0.74, 0.70), Color(0.80, 0.76, 0.72), Color(0.72, 0.68, 0.64)],
				10
			)
			has_b = true
			var n_limb := 5 + stage_idx
			for b_i: int in range(n_limb):
				var ba := float(b_i) * TAU / float(n_limb) + 0.35
				var by := h2 * (0.64 + 0.20 * (float(b_i) / float(n_limb)))
				var bl2 := (3.6 + 1.4 * float(b_i % 2)) * sc
				var p0 := Vector3(0, by, 0)
				var p1 := p0 + Vector3(cos(ba) * bl2 * 0.55, bl2 * 0.34, sin(ba) * bl2 * 0.55)
				var p2 := p0 + Vector3(cos(ba) * bl2, bl2 * 0.52, sin(ba) * bl2)
				add_tube(st_b, [p0, p1, p2], [rk * 0.40, rk * 0.22, rk * 0.09], [Color(0.74, 0.70, 0.66), Color(0.68, 0.64, 0.58), Color(0.58, 0.56, 0.50)], 6)
				_add_atlas_spray(
					st_l, p1, Vector3(cos(ba), 0.46, sin(ba)),
					3.4 * sc, 3.2 * sc, 3, 0.62, 0.08,
					Color(0.30, 0.56, 0.26), Color(0.48, 0.76, 0.36),
					3, 3, b_i, false, b_i * 19 + stage_idx, 0.16
				)
				_add_atlas_spray(
					st_l, p2 * 0.92 + p0 * 0.08, Vector3(cos(ba), 0.28, sin(ba)),
					3.2 * sc, 3.0 * sc, 3, 0.58, 0.14,
					Color(0.32, 0.58, 0.28), Color(0.52, 0.80, 0.38),
					3, 3, b_i + 4, false, b_i * 29 + 5, 0.18
				)
				has_l = true

		"pycnandra":
			# *Pycnandra acuminata* (`25% Ni` latex tree) — dark tropical bark slashed with electric-turquoise sap!
			bark_mat = _mat(mats, "bark_tealsap")
			leaf_mat = _mat(mats, "leaf_mangrove")
			var hp := 16.5 * sc
			var rp := 0.54 * sc
			add_tube(
				st_b,
				[Vector3(0, -0.45, 0), Vector3(0.14 * sc, hp * 0.32, -0.06 * sc), Vector3(-0.08 * sc, hp * 0.66, 0.10 * sc), Vector3(0.06 * sc, hp * 0.88, 0)],
				[rp * 1.45, rp * 0.96, rp * 0.68, rp * 0.30],
				[Color(0.54, 0.68, 0.65), Color(0.68, 0.84, 0.80), Color(0.66, 0.82, 0.78), Color(0.58, 0.74, 0.70)],
				9
			)
			has_b = true
			var nb_p := 5 + stage_idx
			for i_p: int in range(nb_p):
				var ap := float(i_p) * TAU / float(nb_p) + 0.5
				var yp := hp * (0.48 + 0.38 * (float(i_p) / float(nb_p)))
				var lp := (2.6 + 0.9 * float(i_p % 2)) * sc
				var p0 := Vector3(0, yp, 0)
				var p1 := p0 + Vector3(cos(ap) * lp, lp * 0.42, sin(ap) * lp)
				add_tube(st_b, [p0, p1], [rp * 0.32, rp * 0.10], [Color(0.64, 0.80, 0.76), Color(0.56, 0.72, 0.68)], 6)
				_add_atlas_spray(
					st_l, p0.lerp(p1, 0.45), Vector3(cos(ap), 0.38, sin(ap)),
					3.0 * sc, 2.8 * sc, 3, 0.58, 0.12,
					Color(0.24, 0.58, 0.44), Color(0.38, 0.82, 0.62),
					3, 3, i_p, false, i_p * 17 + stage_idx, 0.18
				)
				_add_atlas_spray(
					st_l, p1 * 0.88 + p0 * 0.12, Vector3(cos(ap), 0.24, sin(ap)),
					2.6 * sc, 2.5 * sc, 3, 0.52, 0.16,
					Color(0.26, 0.62, 0.46), Color(0.42, 0.84, 0.64),
					3, 3, i_p + 3, false, i_p * 23 + 5, 0.20
				)
				has_l = true

		"verdigrismangrove":
			# Arching tidal/lacustrine prop-rooted mangrove with `bark.mangrove.tealsap` & deep `-1.45 m` prop-roots!
			bark_mat = _mat(mats, "bark_tealsap")
			leaf_mat = _mat(mats, "leaf_mangrove")
			var hm := 8.8 * sc
			var rm := 0.34 * sc
			var trunk_base := 1.45 * sc
			add_tube(
				st_b,
				[Vector3(0, trunk_base - 0.25 * sc, 0), Vector3(0.18 * sc, hm * 0.52, -0.10 * sc), Vector3(-0.12 * sc, hm * 0.84, 0.14 * sc)],
				[rm * 1.15, rm * 0.82, rm * 0.38],
				[Color(0.58, 0.74, 0.70), Color(0.68, 0.84, 0.80), Color(0.64, 0.80, 0.76)],
				8
			)
			var n_roots := 6 + mini(stage_idx, 3)
			for r_i: int in range(n_roots):
				var ra := float(r_i) * TAU / float(n_roots) + 0.22
				var r_span := (1.25 + 0.42 * float(r_i % 2)) * sc
				var ry0 := trunk_base + (0.35 * float(r_i % 3)) * sc
				add_tube(
					st_b,
					[
						Vector3(cos(ra) * rm * 0.5, ry0, sin(ra) * rm * 0.5),
						Vector3(cos(ra) * r_span * 0.68, ry0 * 0.52, sin(ra) * r_span * 0.68),
						Vector3(cos(ra) * r_span, -1.45, sin(ra) * r_span),
					],
					[rm * 0.42, rm * 0.30, rm * 0.22],
					[Color(0.62, 0.78, 0.74), Color(0.52, 0.68, 0.64), Color(0.40, 0.54, 0.50)],
					6
				)
			has_b = true
			var n_cr := 5 + stage_idx
			for c_i: int in range(n_cr):
				var ca := float(c_i) * TAU / float(n_cr) + 0.4
				var cy := hm * (0.54 + 0.32 * (float(c_i) / float(n_cr)))
				var cl := (2.0 + 0.7 * float(c_i % 2)) * sc
				var p0 := Vector3(0.05 * sc, cy, 0)
				var p1 := p0 + Vector3(cos(ca) * cl, cl * 0.36, sin(ca) * cl)
				add_tube(st_b, [p0, p1], [rm * 0.34, rm * 0.11], [Color(0.64, 0.80, 0.76), Color(0.56, 0.72, 0.68)], 5)
				_add_atlas_spray(
					st_l, p0.lerp(p1, 0.40), Vector3(cos(ca), 0.36, sin(ca)),
					2.55 * sc, 2.35 * sc, 3, 0.58, 0.12,
					Color(0.24, 0.58, 0.42), Color(0.40, 0.80, 0.56),
					3, 3, c_i, false, c_i * 13 + 7, 0.18
				)
				has_l = true

		"tealcoppice", "serpentinescrub", "lavaleaf":
			var is_teal := (species == "tealcoppice")
			var is_lava := (species == "lavaleaf")
			bark_mat = _mat(mats, "bark_tealsap" if is_teal else "bark_mangrove")
			leaf_mat = _mat(mats, "leaf_coppice" if not is_lava else "leaf_mangrove")
			var hs := (3.6 if is_teal else (2.4 if is_lava else 2.9)) * sc
			var n_stems := 4 + mini(stage_idx, 3)
			has_b = true
			has_l = true
			for s_i: int in range(n_stems):
				var sa := float(s_i) * TAU / float(n_stems) + 0.31
				var sp := (0.65 + 0.35 * float(s_i % 2)) * sc
				var top_p := Vector3(cos(sa) * sp, hs * (0.76 + 0.18 * float(s_i % 2)), sin(sa) * sp)
				var bcol := Color(0.76, 0.98, 0.94) if is_teal else Color(0.56, 0.48, 0.42)
				add_tube(st_b, [Vector3(0, -0.22, 0), top_p * 0.52 + Vector3(0, hs * 0.24, 0), top_p], [0.11 * sc, 0.07 * sc, 0.03 * sc], [bcol, bcol, bcol], 5)
				var lc0 := Color(0.22, 0.62, 0.52) if is_teal else (Color(0.32, 0.62, 0.24) if is_lava else Color(0.30, 0.52, 0.30))
				var lc1 := Color(0.38, 0.88, 0.72) if is_teal else (Color(0.50, 0.82, 0.32) if is_lava else Color(0.46, 0.70, 0.40))
				_add_atlas_spray(
					st_l, top_p * 0.68, Vector3(cos(sa), 0.52, sin(sa)),
					1.45 * sc, 1.45 * sc, 3, 0.56, 0.10,
					lc0, lc1, 3, 3, s_i, false, s_i * 23 + stage_idx, 0.18
				)

		"gymnostoma", "strandcasuarina":
			# Needle-droop *Gymnostoma / Casuarina* ironwood
			bark_mat = _mat(mats, "bark_mangrove")
			leaf_mat = _mat(mats, "leaf_willow")
			var hg := (12.5 if species == "gymnostoma" else 11.0) * sc
			var rg := 0.36 * sc
			add_tube(
				st_b,
				[Vector3(0, -0.32, 0), Vector3(0.15 * sc, hg * 0.38, 0), Vector3(-0.10 * sc, hg * 0.74, 0.12 * sc), Vector3(0, hg * 0.94, 0)],
				[rg * 1.32, rg * 0.86, rg * 0.50, rg * 0.18],
				[Color(0.54, 0.48, 0.44), Color(0.60, 0.54, 0.50), Color(0.62, 0.56, 0.52), Color(0.56, 0.52, 0.48)],
				8
			)
			has_b = true
			var nb_g := 6 + stage_idx
			for ig: int in range(nb_g):
				var ag := float(ig) * TAU / float(nb_g) + 0.45
				var yg := hg * (0.40 + 0.50 * (float(ig) / float(nb_g)))
				var lg := (2.2 + 0.8 * float(ig % 2)) * sc
				var p0 := Vector3(0, yg, 0)
				var p1 := p0 + Vector3(cos(ag) * lg, lg * 0.32, sin(ag) * lg)
				add_tube(st_b, [p0, p1], [rg * 0.26, rg * 0.08], [Color(0.56, 0.50, 0.46), Color(0.48, 0.46, 0.40)], 5)
				_add_atlas_spray(
					st_l, p1, Vector3(cos(ag) * 0.65, -0.45, sin(ag) * 0.65),
					2.1 * sc, 2.4 * sc, 3, 0.48, 0.22,
					Color(0.28, 0.52, 0.32), Color(0.42, 0.68, 0.44),
					3, 3, ig, true, ig * 19 + 3, 0.16
				)
				has_l = true

		"tsunamipandan":
			# Stilt-rooted screwpine with `arch/tex/pandanStrap.albedo.webp` `3x3` spiral strap rosettes!
			bark_mat = _mat(mats, "bark_paperbark")
			leaf_mat = _mat(mats, "leaf_pandan")
			var hpd := 7.2 * sc
			var rpd := 0.24 * sc
			var stilt_y := 1.45 * sc
			add_tube(
				st_b,
				[Vector3(0, stilt_y - 0.2 * sc, 0), Vector3(0.14 * sc, hpd * 0.56, 0), Vector3(0.05 * sc, hpd * 0.84, 0.10 * sc)],
				[rpd * 1.15, rpd * 0.85, rpd * 0.55],
				[Color(0.76, 0.72, 0.64), Color(0.82, 0.78, 0.70), Color(0.78, 0.74, 0.66)],
				7
			)
			for sr_i: int in range(5):
				var sa2 := float(sr_i) * TAU / 5.0 + 0.3
				add_tube(
					st_b,
					[Vector3(0, stilt_y + 0.2 * float(sr_i % 2) * sc, 0), Vector3(cos(sa2) * 0.95 * sc, -0.45, sin(sa2) * 0.95 * sc)],
					[rpd * 0.38, rpd * 0.22],
					[Color(0.76, 0.72, 0.62), Color(0.58, 0.54, 0.46)],
					5
				)
			has_b = true
			var heads := 3 + mini(stage_idx, 2)
			for hd: int in range(heads):
				var ha := float(hd) * TAU / float(heads) + 0.5
				var hp0 := Vector3(0.08 * sc, hpd * (0.64 + 0.12 * float(hd % 2)), 0.05 * sc)
				var hp1 := hp0 + Vector3(cos(ha) * 1.15 * sc, 0.95 * sc, sin(ha) * 1.15 * sc)
				add_tube(st_b, [hp0, hp1], [rpd * 0.48, rpd * 0.26], [Color(0.80, 0.76, 0.68), Color(0.74, 0.72, 0.62)], 5)
				for w_i: int in range(5):
					var wa := float(w_i) * TAU / 5.0 + float(hd) * 0.7
					_add_atlas_spray(
						st_l, hp1, Vector3(cos(wa), 0.32, sin(wa)),
						1.45 * sc, 2.05 * sc, 2, 0.42, 0.18,
						Color(0.34, 0.62, 0.26), Color(0.54, 0.80, 0.34),
						3, 3, hd * 2 + w_i, false, hd * 17 + w_i, 0.34
					)
				has_l = true

		"nepenthes":
			# Ultramafic carnivorous pitcher-bush (`card.carnivore.monkeycup` `1x1` + strap leaves)
			bark_mat = _mat(mats, "bark_mangrove")
			leaf_mat = _mat(mats, "leaf_monkeycup")
			has_b = true
			has_l = true
			var hn := 1.65 * sc
			add_tube(st_b, [Vector3(0, -0.18, 0), Vector3(0.06 * sc, hn * 0.75, 0)], [0.09 * sc, 0.04 * sc], [Color(0.46, 0.36, 0.28), Color(0.42, 0.48, 0.30)], 5)
			for np_i: int in range(6):
				var na := float(np_i) * TAU / 6.0 + 0.2
				_add_atlas_spray(
					st_l, Vector3(0, hn * (0.35 + 0.10 * float(np_i % 3)), 0), Vector3(cos(na), 0.28, sin(na)),
					0.92 * sc, 1.18 * sc, 1, 0.18, 0.14,
					Color(0.56, 0.68, 0.36), Color(0.84, 0.48, 0.34),
					1, 1, 0, true, np_i * 13 + stage_idx, 0.24
				)

		"shoalkelp":
			# Subtidal buoyant kelp (`drownlands/tex/kelpBlade.albedo.webp` `1x1, stem_at_top=true`!):
			# bends into a trailing subsurface canopy (`<= 2.2 m` height) so it stays submerged at Mean Tide
			# and stands dramatically revealed across the drained seabed during Tsunami Drawdown!
			bark_mat = _mat(mats, "bark_kelp")
			leaf_mat = _mat(mats, "leaf_kelp")
			var hkl := 2.15 * sc
			has_b = true
			has_l = true
			_add_mound_dome(st_b, Vector3(0, -0.10, 0), 0.36 * sc, 0.24 * sc, 0.36 * sc, Color(0.32, 0.28, 0.18), Color(0.44, 0.38, 0.22), 8, 4)
			var n_stipes := 3 + mini(stage_idx, 2)
			for ks: int in range(n_stipes):
				var ka := float(ks) * TAU / float(n_stipes) + 0.4
				var mid_k := Vector3(cos(ka) * 0.52 * sc, hkl * 0.72, sin(ka) * 0.52 * sc)
				var top_k := Vector3(cos(ka) * 1.65 * sc, hkl * (0.86 + 0.08 * float(ks % 2)), sin(ka) * 1.65 * sc)
				add_tube(
					st_b,
					[Vector3(0, 0.0, 0), mid_k, top_k],
					[0.075 * sc, 0.05 * sc, 0.028 * sc],
					[Color(0.46, 0.40, 0.20), Color(0.56, 0.50, 0.24), Color(0.62, 0.56, 0.26)],
					6
				)
				for bf: int in range(4):
					var fy := 0.30 + 0.20 * float(bf)
					var bp := mid_k.lerp(top_k, fy)
					var b_ang := ka + (float(bf) - 1.5) * 0.55
					_add_atlas_spray(
						st_l, bp, Vector3(cos(b_ang), 0.04, sin(b_ang)),
						0.95 * sc, 1.95 * sc, 1, 0.22, 0.12,
						Color(0.56, 0.52, 0.22), Color(0.72, 0.66, 0.28),
						1, 1, 0, true, ks * 17 + bf, 0.18
					)

		"brucitecushion", "spraymat", "trenchsponge":
			# Mineral-crusted Lost-City brucite cushion / fumarole spray-mat / siliceous goblet sponge!
			var is_sponge := (species == "trenchsponge")
			var is_spray := (species == "spraymat")
			bark_mat = _mat(mats, "bark_sponge" if is_sponge else ("bark_mangrove" if is_spray else "bark_brucite"))
			has_b = true
			var lobes := 4 + mini(stage_idx, 3)
			for lb: int in range(lobes):
				var la := float(lb) * TAU / float(lobes) + 0.35
				var lr := (0.0 if lb == 0 else 0.42 * sc)
				var c_b := Color(0.74, 0.64, 0.48) if is_sponge else (Color(0.22, 0.30, 0.20) if is_spray else Color(0.80, 0.90, 0.88))
				var c_t := Color(0.92, 0.82, 0.62) if is_sponge else (Color(0.34, 0.48, 0.28) if is_spray else Color(0.94, 0.98, 0.96))
				_add_mound_dome(
					st_b,
					Vector3(cos(la) * lr, -0.08, sin(la) * lr),
					(0.62 if lb == 0 else 0.44) * sc,
					(0.68 if is_sponge else (0.28 if is_spray else 0.42)) * sc,
					(0.58 if lb == 0 else 0.42) * sc,
					c_b, c_t, 10, 5
				)

		"seepcomb", "limeshelf":
			# Native two-ribbed alkaline-seep mineral comb / white travertine shelf
			var is_shelf := (species == "limeshelf")
			bark_mat = _mat(mats, "bark_brucite")
			leaf_mat = _mat(mats, "leaf_fan")
			has_b = true
			has_l = not is_shelf
			var n_pl := 3 + mini(stage_idx, 2)
			for pl: int in range(n_pl):
				var py_off := float(pl) * 0.24 * sc
				_add_mound_dome(
					st_b, Vector3(0.08 * float(pl % 2) * sc, py_off - 0.08, 0),
					(0.75 - 0.10 * float(pl)) * sc, 0.16 * sc, (0.55 - 0.08 * float(pl)) * sc,
					Color(0.78, 0.84, 0.84), Color(0.94, 0.96, 0.98), 10, 4
				)
				if not is_shelf:
					var fa := float(pl) * 1.25
					_add_atlas_spray(
						st_l, Vector3(0, py_off + 0.08 * sc, 0), Vector3(cos(fa), 0.72, sin(fa)),
						0.95 * sc, 1.15 * sc, 2, 0.42, 0.04,
						Color(0.32, 0.66, 0.62), Color(0.58, 0.88, 0.84),
						3, 3, pl, false, pl * 11 + 5, 0.12
					)

		"curtain_frond", "steamfan":
			# Two-faced Nernst proton-gradient bank ribbon (`curtain_frond`) or `55-62 C` thermotropic radiator (`steamfan`)!
			var is_curtain := (species == "curtain_frond")
			bark_mat = _mat(mats, "bark_tealsap" if is_curtain else "bark_mangrove")
			leaf_mat = _mat(mats, "leaf_fan")
			has_b = true
			has_l = true
			_add_mound_dome(st_b, Vector3(0, -0.10, 0), 0.36 * sc, 0.24 * sc, 0.36 * sc, Color(0.34, 0.44, 0.40), Color(0.48, 0.62, 0.56), 8, 4)
			var n_fans := 6 + mini(stage_idx, 3)
			for fn_i: int in range(n_fans):
				var fa2 := float(fn_i) * TAU / float(n_fans) + 0.18
				# `curtain_frond` alternates alkaline teal-violet (`pH 11.5`) vs acid rust-crimson (`pH 2.5`) faces!
				var c_r := (Color(0.22, 0.68, 0.66) if (fn_i % 2 == 0) else Color(0.72, 0.32, 0.20)) if is_curtain else Color(0.24, 0.22, 0.22)
				var c_t := (Color(0.44, 0.88, 0.84) if (fn_i % 2 == 0) else Color(0.90, 0.48, 0.26)) if is_curtain else Color(0.46, 0.36, 0.30)
				_add_atlas_spray(
					st_l, Vector3(0, 0.10 * sc, 0), Vector3(cos(fa2), 0.58, sin(fa2)),
					1.15 * sc, (1.85 if is_curtain else 1.45) * sc, 2, 0.34, 0.06,
					c_r, c_t, 3, 3, fn_i, false, fn_i * 19 + stage_idx, 0.14
				)

		"spleensword", "scoriafern", "coalfern":
			# `spleensword` uses `arcflow/tex/spleenwort.albedo.webp` (`cols=3, rows=1, stem_at_top=false`)!
			var use_spleen := (species == "spleensword")
			leaf_mat = _mat(mats, "leaf_spleenwort" if use_spleen else "leaf_fern")
			has_l = true
			var n_fr := 7 + stage_idx
			for fr_i: int in range(n_fr):
				var fra := float(fr_i) * TAU / float(n_fr) + 0.25
				var cr0 := Color(0.26, 0.54, 0.26) if species != "scoriafern" else Color(0.34, 0.50, 0.22)
				var ct0 := Color(0.44, 0.76, 0.36) if species != "scoriafern" else Color(0.54, 0.72, 0.30)
				_add_atlas_spray(
					st_l, Vector3(0, 0.04 * sc, 0), Vector3(cos(fra), 0.48, sin(fra)),
					0.88 * sc, 1.38 * sc, 1, 0.20, 0.14,
					cr0, ct0, 3, 1 if use_spleen else 3, fr_i, false, fr_i * 13 + stage_idx, 0.28
				)

		"verdigris", "seagrass_meadow", "stormwrack", "fenreed":
			var is_reed := (species == "fenreed")
			var is_wrack := (species == "stormwrack")
			leaf_mat = _mat(mats, "leaf_reed" if is_reed else ("leaf_wrack" if is_wrack else "leaf_seagrass"))
			has_l = true
			var h_bl := (2.25 if is_reed else (0.85 if is_wrack else 1.25)) * sc
			var c_a := Color(0.24, 0.66, 0.58) if species == "verdigris" else (Color(0.48, 0.40, 0.18) if is_wrack else (Color(0.46, 0.58, 0.30) if is_reed else Color(0.22, 0.58, 0.34)))
			var c_b2 := Color(0.42, 0.88, 0.76) if species == "verdigris" else (Color(0.64, 0.54, 0.24) if is_wrack else (Color(0.68, 0.74, 0.44) if is_reed else Color(0.38, 0.78, 0.48)))
			for cl_i: int in range(5):
				var cla := float(cl_i) * TAU / 5.0 + 0.3
				_add_atlas_spray(
					st_l, Vector3(cos(cla) * 0.12 * sc, -0.04, sin(cla) * 0.12 * sc), Vector3(cos(cla) * 0.42, 0.90, sin(cla) * 0.42),
					1.05 * sc, h_bl, 2, 0.38, 0.06,
					c_a, c_b2, 3, 3, cl_i, false, cl_i * 17 + stage_idx, 0.18
				)

		"paperbark_arch", "silver_birch", "black_alder", "small_linden", "bogwillow":
			var is_birch := (species == "silver_birch")
			var is_paper := (species == "paperbark_arch")
			var is_alder := (species == "black_alder")
			var is_willow := (species == "bogwillow")
			bark_mat = _mat(mats, "bark_birch" if is_birch else ("bark_paperbark" if is_paper else ("bark_alder" if is_alder else "bark_araucaria")))
			leaf_mat = _mat(mats, "leaf_birch" if is_birch else ("leaf_alder" if is_alder else ("leaf_willow" if is_willow else ("leaf_mangrove" if is_paper else "leaf_linden"))))
			var ht := (15.0 if is_birch or is_linden_sp(species) else (12.5 if is_alder or is_paper else 9.5)) * sc
			var rt := (0.34 if is_birch else 0.42) * sc
			var bc := Color(0.92, 0.90, 0.88) if (is_birch or is_paper) else Color(0.56, 0.52, 0.48)
			add_tube(
				st_b,
				[Vector3(0, -0.32, 0), Vector3(0.16 * sc, ht * 0.34, -0.08 * sc), Vector3(-0.10 * sc, ht * 0.68, 0.12 * sc), Vector3(0.06 * sc, ht * 0.92, 0)],
				[rt * 1.34, rt * 0.88, rt * 0.54, rt * 0.20],
				[bc * 0.86, bc, bc, bc * 0.92],
				8
			)
			has_b = true
			var nb_t := 7 + stage_idx
			var cols_l := 1 if is_alder else 3
			var stem_top_l := (is_birch or is_willow)
			for it: int in range(nb_t):
				var at := float(it) * TAU / float(nb_t) + 0.42
				var yt := ht * (0.38 + 0.50 * (float(it) / float(nb_t)))
				var lt := (2.5 + 0.90 * float(it % 2)) * sc
				var p0 := Vector3(0, yt, 0)
				var p1 := p0 + Vector3(cos(at) * lt, lt * (0.22 if is_willow else 0.42), sin(at) * lt)
				add_tube(st_b, [p0, p1], [rt * 0.30, rt * 0.09], [bc, bc * 0.85], 5)
				_add_atlas_spray(
					st_l, p0.lerp(p1, 0.42), Vector3(cos(at), -0.14 if is_willow else 0.38, sin(at)),
					3.25 * sc, 3.10 * sc, 4, 0.64, 0.18 if is_willow else 0.08,
					Color(0.32, 0.58, 0.26), Color(0.52, 0.80, 0.36),
					cols_l, cols_l, it, stem_top_l, it * 19 + stage_idx, 0.18
				)
				_add_atlas_spray(
					st_l, p0.lerp(p1, 0.86), Vector3(cos(at), -0.22 if is_willow else 0.22, sin(at)),
					3.05 * sc, 2.95 * sc, 4, 0.60, 0.22 if is_willow else 0.12,
					Color(0.34, 0.62, 0.28), Color(0.56, 0.84, 0.38),
					cols_l, cols_l, it + 4, stem_top_l, it * 29 + 7, 0.20
				)
				has_l = true
			_add_atlas_spray(
				st_l, Vector3(0.06 * sc, ht * 0.88, 0), Vector3(0.05, 1.0, 0.05),
				3.15 * sc, 3.05 * sc, 4, 0.68, 0.05,
				Color(0.34, 0.62, 0.28), Color(0.56, 0.84, 0.38),
				cols_l, cols_l, 2, stem_top_l, stage_idx + 41, 0.14
			)

		"klint_spruce", "alvar_juniper":
			# Boreal/foredeep conifer (`spruce.albedo.webp` `3x3, stem_at_top=true` vs `juniper.albedo.webp` `3x3, stem_at_top=false`)
			var is_spruce := (species == "klint_spruce")
			bark_mat = _mat(mats, "bark_spruce")
			leaf_mat = _mat(mats, "leaf_spruce" if is_spruce else "leaf_juniper")
			var hc := (19.5 if is_spruce else 5.8) * sc
			var rc := (0.44 if is_spruce else 0.20) * sc
			add_tube(
				st_b,
				[Vector3(0, -0.32, 0), Vector3(0.04 * sc, hc * 0.45, 0), Vector3(0, hc, 0)],
				[rc * 1.35, rc * 0.78, rc * 0.12],
				[Color(0.54, 0.44, 0.38), Color(0.58, 0.48, 0.40), Color(0.50, 0.44, 0.38)],
				8
			)
			has_b = true
			var n_wh := (7 + stage_idx * 2) if is_spruce else (5 + stage_idx)
			for wh: int in range(n_wh):
				var wf := float(wh) / float(maxi(1, n_wh - 1))
				var wy := hc * (0.14 + 0.82 * wf)
				var wl := ((2.8 * (1.0 - 0.72 * wf)) if is_spruce else (1.05 * sin(clampf(wf * 0.9 + 0.1, 0.1, 1.0) * PI * 0.88))) * sc
				var n_br := 5 if is_spruce else 4
				for bj: int in range(n_br):
					var ba2 := float(bj) * TAU / float(n_br) + float(wh) * 0.68
					_add_atlas_spray(
						st_l, Vector3(0, wy, 0), Vector3(cos(ba2), -0.14 if is_spruce else 0.42, sin(ba2)),
						(1.85 if is_spruce else 1.15) * sc, wl + 0.55 * sc, 2, 0.40, 0.12 if is_spruce else -0.08,
						Color(0.24, 0.46, 0.24), Color(0.38, 0.66, 0.34),
						3, 3, wh * 2 + bj, is_spruce, wh * 13 + bj, 0.14
					)
				has_l = true

		"sweetgale":
			# Bog *Myrica gale* (`arcflow/tex/sweetgale.albedo.webp` `cols=3, rows=2, stem_at_top=false`!)
			bark_mat = _mat(mats, "bark_alder")
			leaf_mat = _mat(mats, "leaf_sweetgale")
			has_b = true
			has_l = true
			var hsg := 1.45 * sc
			for sg_i: int in range(5):
				var sga := float(sg_i) * TAU / 5.0 + 0.25
				var sgp := Vector3(cos(sga) * 0.42 * sc, hsg, sin(sga) * 0.42 * sc)
				add_tube(st_b, [Vector3(0, -0.14, 0), sgp], [0.06 * sc, 0.025 * sc], [Color(0.46, 0.36, 0.30), Color(0.52, 0.42, 0.34)], 5)
				_add_atlas_spray(
					st_l, sgp * 0.55, Vector3(cos(sga), 0.58, sin(sga)),
					0.98 * sc, 1.05 * sc, 2, 0.48, 0.08,
					Color(0.32, 0.54, 0.30), Color(0.48, 0.72, 0.42),
					3, 2, sg_i, false, sg_i * 19 + stage_idx, 0.16
				)

		"bog_sundew", "blue_hepatica", "dyers_woad", "scurvygrass":
			var lkey := "leaf_sundew" if species == "bog_sundew" else ("leaf_hepatica" if species == "blue_hepatica" else ("leaf_woad" if species == "dyers_woad" else "leaf_coppice"))
			leaf_mat = _mat(mats, lkey)
			has_l = true
			var hh := (1.15 if species == "dyers_woad" else 0.58) * sc
			var cr_h := Color(0.76, 0.24, 0.22) if species == "bog_sundew" else (Color(0.44, 0.48, 0.88) if species == "blue_hepatica" else (Color(0.68, 0.76, 0.24) if species == "dyers_woad" else Color(0.34, 0.66, 0.38)))
			var ct_h := Color(0.94, 0.38, 0.30) if species == "bog_sundew" else (Color(0.64, 0.66, 0.98) if species == "blue_hepatica" else (Color(0.96, 0.88, 0.26) if species == "dyers_woad" else Color(0.52, 0.84, 0.52)))
			for hi: int in range(5):
				var ha2 := float(hi) * TAU / 5.0 + 0.2
				_add_atlas_spray(
					st_l, Vector3(0, 0.02 * sc, 0), Vector3(cos(ha2), 0.64, sin(ha2)),
					0.74 * sc, hh, 2, 0.40, 0.08,
					cr_h, ct_h, 3, 3, hi, false, hi * 17 + stage_idx, 0.16
				)

		"carnelian_organpipe":
			# Native `Mg/Ca > 8` Crimson Carnelian *Erythrophyll* fluted chitinous organ-pipe cluster (`0` glow, pure ruby-chitin PBR)!
			bark_mat = _mat(mats, "bark_carnelian_chitin")
			leaf_mat = _mat(mats, "leaf_carnelian_fan")
			has_b = true
			has_l = true
			var n_pipes := 4 + mini(stage_idx, 3)
			for p_i: int in range(n_pipes):
				var pa := float(p_i) * TAU / float(n_pipes) + 0.28
				var p_off := (0.0 if p_i == 0 else (0.48 + 0.18 * float(p_i % 2)) * sc)
				var ph := (7.4 if p_i == 0 else (4.2 + 1.4 * float(p_i % 3))) * sc
				var pr := (0.34 if p_i == 0 else 0.23) * sc
				var bx := cos(pa) * p_off
				var bz := sin(pa) * p_off
				var tx := bx * 1.35
				var tz := bz * 1.35
				add_tube(
					st_b,
					[
						Vector3(bx * 0.7, -0.30, bz * 0.7),
						Vector3(bx, ph * 0.42, bz),
						Vector3(tx * 0.92, ph * 0.88, tz * 0.92),
						Vector3(tx, ph, tz),
					],
					[pr * 1.28, pr * 0.92, pr * 0.76, pr * 1.18],
					[Color(0.46, 0.16, 0.20), Color(0.72, 0.20, 0.26), Color(0.88, 0.24, 0.30), Color(0.96, 0.44, 0.48)],
					9
				)
				for fv: int in range(3):
					var fva := pa + float(fv) * TAU / 3.0
					_add_atlas_spray(
						st_l, Vector3(bx, ph * (0.48 + 0.15 * float(fv)), bz), Vector3(cos(fva), 0.36, sin(fva)),
						1.25 * sc, 1.55 * sc, 2, 0.36, 0.06,
						Color(0.72, 0.14, 0.22), Color(0.96, 0.28, 0.34),
						3, 3, p_i + fv, false, p_i * 19 + fv, 0.12
					)

		"erythra_veil":
			# Branching dark-chitin Carnelian tree draping pleated ruby-scarlet *Erythrophyll* fan curtains!
			bark_mat = _mat(mats, "bark_carnelian_chitin")
			leaf_mat = _mat(mats, "leaf_carnelian_fan")
			has_b = true
			has_l = true
			var hv := 6.2 * sc
			var rv := 0.28 * sc
			add_tube(
				st_b,
				[Vector3(0, -0.28, 0), Vector3(0.12 * sc, hv * 0.45, 0), Vector3(-0.08 * sc, hv * 0.85, 0.08 * sc)],
				[rv * 1.32, rv * 0.82, rv * 0.36],
				[Color(0.38, 0.14, 0.18), Color(0.56, 0.18, 0.22), Color(0.72, 0.22, 0.28)],
				8
			)
			var n_arms := 5 + mini(stage_idx, 3)
			for ai: int in range(n_arms):
				var aa := float(ai) * TAU / float(n_arms) + 0.38
				var ay := hv * (0.45 + 0.42 * (float(ai) / float(n_arms)))
				var al := (1.85 + 0.65 * float(ai % 2)) * sc
				var p0 := Vector3(0, ay, 0)
				var p1 := p0 + Vector3(cos(aa) * al, al * 0.32, sin(aa) * al)
				add_tube(st_b, [p0, p1], [rv * 0.34, rv * 0.10], [Color(0.54, 0.18, 0.22), Color(0.76, 0.24, 0.30)], 5)
				_add_atlas_spray(
					st_l, p0.lerp(p1, 0.55), Vector3(cos(aa), 0.18, sin(aa)),
					2.05 * sc, 2.15 * sc, 3, 0.54, 0.18,
					Color(0.70, 0.12, 0.20), Color(0.98, 0.26, 0.32),
					3, 3, ai, false, ai * 23 + stage_idx, 0.22
				)

		"bladder_tether":
			# Buoyant ruby-chalcedony gas-bladder bulbs tethered by dark chitin stalks (nurse stage of `belldrifter`!)
			bark_mat = _mat(mats, "bark_carnelian_ruby")
			leaf_mat = _mat(mats, "leaf_carnelian_fan")
			has_b = true
			has_l = true
			var n_bl := 3 + mini(stage_idx, 2)
			for bi: int in range(n_bl):
				var bla := float(bi) * TAU / float(n_bl) + 0.5
				var bl_h := (2.2 + 0.8 * float(bi % 2)) * sc
				var bx2 := cos(bla) * 0.55 * sc
				var bz2 := sin(bla) * 0.55 * sc
				add_tube(
					st_b,
					[Vector3(0, -0.20, 0), Vector3(bx2 * 0.6, bl_h * 0.52, bz2 * 0.6), Vector3(bx2, bl_h, bz2)],
					[0.07 * sc, 0.035 * sc, 0.05 * sc],
					[Color(0.42, 0.14, 0.18), Color(0.66, 0.18, 0.24), Color(0.86, 0.24, 0.30)],
					5
				)
				_add_mound_dome(st_b, Vector3(bx2, bl_h - 0.12 * sc, bz2), 0.44 * sc, 0.56 * sc, 0.44 * sc, Color(0.74, 0.16, 0.24), Color(0.98, 0.38, 0.44), 10, 5)
				_add_atlas_spray(
					st_l, Vector3(bx2, bl_h - 0.10 * sc, bz2), Vector3(cos(bla), -0.55, sin(bla)),
					0.85 * sc, 1.10 * sc, 2, 0.38, 0.20,
					Color(0.76, 0.16, 0.24), Color(0.96, 0.32, 0.38),
					3, 3, bi, false, bi * 17 + 9, 0.16
				)

		"agate_window", "blood_strangler":
			var is_agate := (species == "agate_window")
			bark_mat = _mat(mats, "bark_carnelian_chalcedony" if is_agate else "bark_carnelian_ruby")
			leaf_mat = _mat(mats, "leaf_carnelian_fan")
			has_b = true
			has_l = true
			var n_lb := 5
			for li: int in range(n_lb):
				var la2 := float(li) * TAU / float(n_lb) + 0.3
				var lr2 := (0.28 if is_agate else 0.52) * sc
				_add_mound_dome(
					st_b, Vector3(cos(la2) * lr2, -0.06, sin(la2) * lr2),
					0.36 * sc, (0.26 if is_agate else 0.16) * sc, 0.32 * sc,
					Color(0.68, 0.18, 0.24), Color(0.94, 0.46, 0.50) if is_agate else Color(0.86, 0.22, 0.28), 8, 4
				)
				_add_atlas_spray(
					st_l, Vector3(cos(la2) * lr2 * 0.5, 0.06 * sc, sin(la2) * lr2 * 0.5), Vector3(cos(la2), 0.52, sin(la2)),
					0.82 * sc, 0.92 * sc, 1, 0.24, 0.10,
					Color(0.72, 0.14, 0.22), Color(0.96, 0.30, 0.36),
					3, 3, li, false, li * 13 + stage_idx, 0.18
				)

	return _commit_dual(st_b, bark_mat, has_b, st_l, leaf_mat, has_l)


static func is_linden_sp(sp: String) -> bool:
	return sp == "small_linden"


static func build_all_species_prototypes(biome_id: String, mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in species_for_biome(biome_id):
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(build_species_stage_mesh(sp, st_i, mats))
		out[sp] = stages
	if allow_lplant:
		var want := KLPlantSwap.wanted("na")
		if not want.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(out, want, "na", 7)
	return out


static func _station_target_count(biome_id: String, station_id: String) -> int:
	match biome_id + "/" + station_id:
		"arch/confluence": return 2600
		"arch/dome": return 1950
		"arch/barrens": return 2750
		"arch/sound": return 2350
		"arch/cove": return 2650
		"arch/lakes": return 2950
		"steaming-seamounts/coast": return 1950
		"steaming-seamounts/caldera": return 2050
		"steaming-seamounts/laze-shoal": return 1650
		"drownlands/shoal": return 2250
		"drownlands/bar": return 1950
		"drownlands/drowned": return 2350
		"drownlands/skerry": return 3100
		"arcflow/klint": return 3150
		"arcflow/koski": return 2850
		"arcflow/seep": return 2850
		"arcflow/neva": return 3050
		"arcflow/auger": return 2750
	return 2400


static func _pick_species_at(
	biome_id: String,
	station_id: String,
	x: float,
	py: float,
	z: float,
	wy: float,
	slope: float,
	r_pick: float
) -> String:
	var submerged := (wy > -1e8 and py < wy - 0.12)
	var depth := (wy - py) if wy > -1e8 else -99.0
	var above_w := (py - wy) if wy > -1e8 else 99.0

	if biome_id == "arch":
		match station_id:
			"confluence":
				# Bare `>= 62 C` acid mud-pot scald around `(-42, 46)` (`r < 13.5 m`)!
				var mud_d := Vector2(x + 42.0, z - 46.0).length()
				if mud_d < 13.5 or submerged:
					return ""
				if mud_d < 23.0:
					return "steamfan" if r_pick < 0.55 else "spraymat"
				# Nernst proton-gradient bank ribbon along the side-by-side tongue (`x in [6, 96], |z| in [5, 16]`)
				if x >= 4.0 and x <= 98.0 and absf(z) < 16.5:
					return "curtain_frond" if r_pick < 0.62 else ("seepcomb" if z < 0.0 else "verdigris")
				if z < -1.5:
					# North alkaline serpentinite side
					if above_w < 3.5:
						return "seepcomb" if r_pick < 0.45 else "brucitecushion"
					if r_pick < 0.24: return "pycnandra"
					elif r_pick < 0.44: return "gymnostoma"
					elif r_pick < 0.64: return "serpentinescrub"
					elif r_pick < 0.82: return "spleensword"
					else: return "brucitecushion"
				else:
					# South acid gossan-laterite side
					if r_pick < 0.22: return "paperbark_arch"
					elif r_pick < 0.44: return "pycnandra"
					elif r_pick < 0.66: return "verdigris"
					elif r_pick < 0.84: return "serpentinescrub"
					else: return "spleensword"

			"dome":
				if submerged:
					return ""
				if -50.0 < x and x < 36.0 and -3.0 < z and z < 39.0:
					return "limeshelf" if r_pick < 0.52 else ("seepcomb" if r_pick < 0.78 else "brucitecushion")
				if r_pick < 0.28: return "brucitecushion"
				elif r_pick < 0.52: return "tealcoppice"
				elif r_pick < 0.72: return "serpentinescrub"
				elif r_pick < 0.88: return "verdigris"
				else: return "spleensword"

			"barrens":
				if submerged or slope > 0.52:
					return "spleensword" if (not submerged and slope <= 0.68 and r_pick < 0.45) else ""
				# Uncollapsed plateau spurs (`py > 420 m`) carry rich New Caledonian `araucaria` + `pycnandra` refuge canopy!
				if py > 421.0:
					if r_pick < 0.24: return "araucaria"
					elif r_pick < 0.42: return "kauri"
					elif r_pick < 0.60: return "pycnandra"
					elif r_pick < 0.74: return "gymnostoma"
					elif r_pick < 0.88: return "nepenthes"
					else: return "tealcoppice"
				if r_pick < 0.30: return "tealcoppice"
				elif r_pick < 0.56: return "verdigris"
				elif r_pick < 0.78: return "serpentinescrub"
				else: return "spleensword"

			"sound":
				# Bare CO2 mofette bone-drift center at `(56, 38)` (`r < 11.5 m`)!
				var co2_d := Vector2(x - 56.0, z - 38.0).length()
				if co2_d < 11.5:
					return ""
				if submerged:
					if depth >= 0.55 and depth <= 9.5:
						return "shoalkelp"
					return ""
				if co2_d < 20.0:
					return "fenreed" if r_pick < 0.58 else "verdigris"
				if py < 2.4:
					return "verdigrismangrove" if r_pick < 0.42 else ("stormwrack" if r_pick < 0.74 else "tsunamipandan")
				if x < -6.0:
					# Segment-9 ropy pahoehoe basalt bench
					if r_pick < 0.38: return "lavaleaf"
					elif r_pick < 0.68: return "scoriafern"
					else: return "tsunamipandan"
				if r_pick < 0.28: return "tsunamipandan"
				elif r_pick < 0.54: return "serpentinescrub"
				elif r_pick < 0.78: return "brucitecushion"
				else: return "spleensword"

			"cove":
				if submerged:
					if depth >= 0.55 and depth <= 9.8:
						return "shoalkelp"
					return ""
				# Keep Arcoforte summit pad `(82, -18)` (`r < 22 m`) and Shore-Kin village core clear of random trunks
				if Vector2(x - 82.0, z + 18.0).length() < 21.0:
					return ""
				if py < 2.5:
					return "stormwrack" if r_pick < 0.52 else ("verdigrismangrove" if r_pick < 0.84 else "seepcomb")
				if py < 8.0:
					return "verdigrismangrove" if r_pick < 0.44 else ("tealcoppice" if r_pick < 0.74 else "brucitecushion")
				if z < -48.0 and absf(x) < 42.0:
					return "limeshelf" if r_pick < 0.48 else ("spleensword" if r_pick < 0.78 else "seepcomb")
				if r_pick < 0.22: return "araucaria"
				elif r_pick < 0.38: return "kauri"
				elif r_pick < 0.54: return "pycnandra"
				elif r_pick < 0.70: return "tsunamipandan"
				elif r_pick < 0.84: return "strandcasuarina"
				else: return "tealcoppice"

			"lakes":
				if submerged:
					return ""
				if -31.0 <= x and x <= 31.0 and absf(z) < 34.0:
					return "limeshelf" if r_pick < 0.48 else ("seepcomb" if r_pick < 0.78 else "brucitecushion")
				if above_w < 2.2:
					if r_pick < 0.36: return "verdigrismangrove"
					elif r_pick < 0.64: return "fenreed"
					elif r_pick < 0.84: return "bogwillow"
					else: return "paperbark_arch"
				if r_pick < 0.24: return "araucaria"
				elif r_pick < 0.42: return "kauri"
				elif r_pick < 0.58: return "pycnandra"
				elif r_pick < 0.72: return "gymnostoma"
				elif r_pick < 0.86: return "nepenthes"
				else: return "spleensword"

	elif biome_id == "steaming-seamounts":
		match station_id:
			"coast":
				if submerged:
					if depth >= 0.55 and depth <= 8.8:
						return "shoalkelp"
					return ""
				var warm_d := Vector2(x + 46.0, z - 28.0).length()
				if warm_d < 24.0:
					return "steamfan" if r_pick < 0.68 else "spraymat"
				if py < 2.6:
					return "stormwrack" if r_pick < 0.62 else "spraymat"
				if z > 24.0:
					if r_pick < 0.34: return "tsunamipandan"
					elif r_pick < 0.60: return "strandcasuarina"
					elif r_pick < 0.80: return "lavaleaf"
					else: return "scoriafern"
				return "lavaleaf" if r_pick < 0.52 else "scoriafern"

			"caldera":
				if submerged:
					return ""
				var cr := Vector2(x, z).length()
				var blist_d := Vector2(x, z + 8.0).length()
				# Bare `>= 62 C` yellow native-sulphur fumarole blister center (`blist_d < 14 m`)!
				if blist_d < 14.0:
					return ""
				if blist_d < 24.0 or cr < 96.0:
					return "steamfan" if r_pick < 0.56 else ("spraymat" if r_pick < 0.84 else "scoriafern")
				if cr > 122.0:
					if r_pick < 0.28: return "araucaria"
					elif r_pick < 0.56: return "tsunamipandan"
					elif r_pick < 0.78: return "lavaleaf"
					else: return "scoriafern"
				return "scoriafern" if r_pick < 0.55 else "spraymat"

			"laze-shoal":
				if submerged:
					if depth >= 0.55 and depth <= 8.2 and x > 20.0:
						return "shoalkelp"
					return ""
				var z_front := -14.0 + 11.0 * sin(x * 0.042)
				# Bare scalding HCl `laze` sea-entry bench (`|z - z_front| < 12 m`)!
				if absf(z - z_front) < 12.0:
					return ""
				if Vector2(x - 72.0, z - 24.0).length() < 34.0:
					return "brucitecushion" if r_pick < 0.58 else "seepcomb"
				if z < -54.0:
					return "lavaleaf" if r_pick < 0.56 else "scoriafern"
				return "spraymat" if r_pick < 0.55 else "scoriafern"

	elif biome_id == "drownlands":
		match station_id:
			"shoal":
				if submerged:
					if depth >= 0.55 and depth <= 11.0:
						return "shoalkelp" if r_pick < 0.68 else ("seagrass_meadow" if depth < 4.5 else "trenchsponge")
					return ""
				# All 7 skerries are `< +36 m` (`< +48.0 m` trimline) -> ZERO tall rigid refuge trees!
				if py < 2.8:
					if r_pick < 0.42: return "verdigrismangrove"
					elif r_pick < 0.68: return "stormwrack"
					elif r_pick < 0.86: return "brucitecushion"
					else: return "seepcomb"
				if r_pick < 0.30: return "tealcoppice"
				elif r_pick < 0.52: return "tsunamipandan"
				elif r_pick < 0.70: return "serpentinescrub"
				elif r_pick < 0.84: return "strandcasuarina"
				else: return "scurvygrass"

			"bar":
				if submerged:
					if depth >= 0.55 and depth <= 9.0:
						return "seagrass_meadow" if (x > 8.0 and depth < 4.8) else "shoalkelp"
					return ""
				if py < 3.0:
					return "verdigrismangrove" if (x > 0.0 and r_pick < 0.52) else ("stormwrack" if r_pick < 0.78 else "brucitecushion")
				if r_pick < 0.32: return "tealcoppice"
				elif r_pick < 0.56: return "strandcasuarina"
				elif r_pick < 0.76: return "tsunamipandan"
				elif r_pick < 0.90: return "verdigris"
				else: return "scurvygrass"

			"drowned":
				# Sedimentary `drown-coal-measure` lagoon (`ultramafic == 0` -> strictly ZERO `ULTRAMAFIC_OBLIGATE_SPECIES`!)
				if submerged:
					if depth >= 0.35 and depth <= 3.8:
						return "seagrass_meadow"
					return ""
				if py < 1.8:
					if r_pick < 0.40: return "fenreed"
					elif r_pick < 0.72: return "stormwrack"
					else: return "bogwillow"
				if r_pick < 0.28: return "paperbark_arch"
				elif r_pick < 0.52: return "strandcasuarina"
				elif r_pick < 0.76: return "coalfern"
				else: return "bogwillow"

			"skerry":
				if submerged:
					if depth >= 0.55 and depth <= 10.5:
						return "shoalkelp" if r_pick < 0.74 else "trenchsponge"
					return ""
				# STRICT `+48.0 m` MEGATSUNAMI TRIMLINE: zero `RIGID_REFUGE_TREES` below `+48.4 m`!
				if py < DROWN_TRIMLINE_Y + 0.4:
					if py < 3.0:
						return "verdigrismangrove" if r_pick < 0.38 else ("stormwrack" if r_pick < 0.72 else "brucitecushion")
					if r_pick < 0.32: return "tealcoppice"
					elif r_pick < 0.56: return "serpentinescrub"
					elif r_pick < 0.74: return "tsunamipandan"
					elif r_pick < 0.88: return "brucitecushion"
					else: return "scurvygrass"
				else:
					# Virgin New Caledonian ultramafic refuge cloud-forest above `+48.4 m`!
					if r_pick < 0.26: return "araucaria"
					elif r_pick < 0.46: return "kauri"
					elif r_pick < 0.66: return "pycnandra"
					elif r_pick < 0.80: return "gymnostoma"
					elif r_pick < 0.92: return "nepenthes"
					else: return "spleensword"

	elif biome_id == "arcflow":
		if submerged:
			return ""
		# `auger` 3-zone rule: sterile `68 m` Orbital Bleach-Swath outside `45 m` Auger oasis holds ZERO living flora!
		if station_id == "auger":
			var d_aug := Vector2(x, z).distance_to(AUGER_CENTER)
			var d_sw := bleach_swath_dist(x, z)
			if d_aug <= AUGER_OASIS_R - 0.6:
				# Circular `45.0 m` Ca-limed green Earth oasis (`0` Carnelian flora)!
				if d_aug < 7.5:
					return "" # Keep immediate 3-legged Ancient Soil-Auger drill pad clear
				if r_pick < 0.28: return "silver_birch"
				elif r_pick < 0.46: return "small_linden"
				elif r_pick < 0.62: return "alvar_juniper"
				elif r_pick < 0.82: return "dyers_woad"
				else: return "blue_hepatica"
			if d_sw <= BLEACH_SWATH_HALF_W + 0.6 or (d_aug <= AUGER_OASIS_R + 1.0):
				return "" # Sterile bone-white Orbital Bleach-Swath!

		# Two-biosphere `Mg/Ca > 8` check across all Arcflow stations
		if is_carnelian_zone(station_id, x, py, z):
			if r_pick < 0.28: return "carnelian_organpipe"
			elif r_pick < 0.54: return "erythra_veil"
			elif r_pick < 0.72: return "bladder_tether"
			elif r_pick < 0.88: return "agate_window"
			else: return "blood_strangler"

		match station_id:
			"klint":
				var z_lip := -22.0 - 16.0 * exp(-pow(x / 26.0, 2.0))
				if absf(z - z_lip) < 6.5:
					return "spleensword" if (slope < 0.68 and r_pick < 0.45) else ""
				if z < z_lip:
					# Upper alvar limestone rim
					if r_pick < 0.26: return "klint_spruce"
					elif r_pick < 0.48: return "silver_birch"
					elif r_pick < 0.68: return "alvar_juniper"
					elif r_pick < 0.86: return "blue_hepatica"
					else: return "dyers_woad"
				if above_w < 2.4:
					return "fenreed" if r_pick < 0.48 else ("black_alder" if r_pick < 0.78 else "bogwillow")
				if r_pick < 0.24: return "klint_spruce"
				elif r_pick < 0.46: return "silver_birch"
				elif r_pick < 0.64: return "small_linden"
				elif r_pick < 0.80: return "black_alder"
				else: return "blue_hepatica"

			"koski":
				if absf(z) < 19.0:
					return "spleensword" if (above_w > 1.2 and r_pick < 0.42) else ("verdigris" if above_w > 1.0 else "")
				if r_pick < 0.26: return "klint_spruce"
				elif r_pick < 0.48: return "silver_birch"
				elif r_pick < 0.66: return "black_alder"
				elif r_pick < 0.82: return "bogwillow"
				else: return "spleensword"

			"seep":
				if -30.0 < x and x < 32.0 and -22.0 < z and z < 42.0:
					return "limeshelf" if r_pick < 0.48 else ("seepcomb" if r_pick < 0.78 else "brucitecushion")
				if r_pick < 0.24: return "silver_birch"
				elif r_pick < 0.46: return "small_linden"
				elif r_pick < 0.64: return "klint_spruce"
				elif r_pick < 0.82: return "blue_hepatica"
				else: return "dyers_woad"

			"neva":
				if r_pick < 0.24: return "sweetgale"
				elif r_pick < 0.46: return "bog_sundew"
				elif r_pick < 0.64: return "fenreed"
				elif r_pick < 0.80: return "silver_birch"
				elif r_pick < 0.92: return "bogwillow"
				else: return "black_alder"

	return ""


static func populate_station_flora(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array,
	far_canopy_mat: Material = null
) -> Dictionary:
	var root := Node3D.new()
	root.name = "NaRegionalFlora"
	parent.add_child(root)

	var rng := KRand.Stream.new(0x4E41464C + (biome_id + "/" + station_id).hash())
	var target_n := _station_target_count(biome_id, station_id)
	var buckets: Dictionary = {}
	var species_counts: Dictionary = {}
	var stage_seen: Array[int] = [0, 0, 0, 0, 0]

	var cell_sz := 8.0
	var tree_grid: Dictionary = {}
	var total_placed := 0
	var attempts := 0
	var max_attempts := target_n * 7

	while total_placed < target_n and attempts < max_attempts:
		attempts += 1
		var u1: float = float(rng.next())
		var u2: float = float(rng.next())
		var px := (u1 * 2.0 - 1.0) * 218.0
		var pz := (u2 * 2.0 - 1.0) * 218.0

		var blocked := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length_squared() < av.z * av.z:
				blocked = true
				break
		if blocked:
			continue

		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz)
		var slope := 1.0 - clampf(nrm.y, 0.0, 1.0)
		if slope > 0.68:
			continue

		var sp := _pick_species_at(biome_id, station_id, px, py, pz, wy, slope, float(rng.next()))
		if sp == "" or not protos.has(sp):
			continue

		# Hard negative-paired & shoreline-slope guardrails:
		if biome_id == "drownlands" and station_id == "drowned" and ULTRAMAFIC_OBLIGATE_SPECIES.has(sp):
			continue
		if biome_id == "drownlands" and RIGID_REFUGE_TREES.has(sp) and py < DROWN_TRIMLINE_Y + 0.35:
			continue
		if sp == "shoalkelp" and (wy <= -1e8 or py > wy - 2.35):
			continue
		if sp == "verdigrismangrove" and (slope > 0.24 or (wy > -1e8 and py > wy + 2.4)):
			sp = "tealcoppice" if protos.has("tealcoppice") else "serpentinescrub"
		elif sp == "tsunamipandan" and slope > 0.30:
			sp = "serpentinescrub" if protos.has("serpentinescrub") else sp

		var is_tree := TREE_SPECIES.has(sp)
		if is_tree:
			var gx := int(floor(px / cell_sz))
			var gz := int(floor(pz / cell_sz))
			var min_d2 := 7.84 # 2.8 m minimum tree spacing
			var crowd := false
			for dx: int in range(-1, 2):
				for dz: int in range(-1, 2):
					var gk := "%d_%d" % [gx + dx, gz + dz]
					if tree_grid.has(gk):
						for pt: Vector2 in tree_grid[gk]:
							if Vector2(px - pt.x, pz - pt.y).length_squared() < min_d2:
								crowd = true
								break
					if crowd:
						break
				if crowd:
					break
			if crowd:
				continue
			var gk_cur := "%d_%d" % [gx, gz]
			if not tree_grid.has(gk_cur):
				tree_grid[gk_cur] = []
			(tree_grid[gk_cur] as Array).append(Vector2(px, pz))

		var st_roll: float = float(rng.next())
		var st_idx := 3
		if st_roll < 0.12: st_idx = 0
		elif st_roll < 0.28: st_idx = 1
		elif st_roll < 0.52: st_idx = 2
		elif st_roll < 0.80: st_idx = 3
		else: st_idx = 4

		var yaw: float = float(rng.next()) * TAU
		var sc_j: float = 0.88 + 0.28 * float(rng.next())
		var sink := 0.18 if is_tree else 0.08
		var xf := grounded_xform(px, py - sink, pz, nrm, yaw, sc_j, 0.14 if is_tree else 0.30)

		var bkey := "%s|%d" % [sp, st_idx]
		if not buckets.has(bkey):
			buckets[bkey] = []
		(buckets[bkey] as Array).append(xf)
		species_counts[sp] = int(species_counts.get(sp, 0)) + 1
		stage_seen[st_idx] += 1
		total_placed += 1

	var mmi_count := 0
	for bkey_v: Variant in buckets.keys():
		var bkey_s := str(bkey_v)
		var parts := bkey_s.split("|")
		var sp_k := parts[0]
		var st_k := int(parts[1])
		var xfs: Array = buckets[bkey_s]
		if xfs.is_empty():
			continue
		var stages_arr: Array = protos[sp_k]
		var mesh: ArrayMesh = stages_arr[st_k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xfs.size()
		for i_x: int in range(xfs.size()):
			mm.set_instance_transform(i_x, xfs[i_x] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "MM_%s_s%d" % [sp_k, st_k]
		mmi.multimesh = mm
		mmi.set_meta("species", sp_k)
		mmi.set_meta("stage", st_k)
		mmi.set_meta("rest_xforms", xfs)
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if TREE_SPECIES.has(sp_k) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mmi)
		mmi_count += 1

	# FarTerrain (`246..670 m`) canopy continuation using actual alpha-cutout veteran tree meshes (0 solid horizon domes!)
	var far_placed := 0
	var skip_far := (biome_id == "arch" and station_id == "dome") or (biome_id == "steaming-seamounts" and station_id in ["coast", "laze-shoal"])
	if not skip_far:
		var far_earth_sp := "klint_spruce" if biome_id == "arcflow" else ("paperbark_arch" if (biome_id == "drownlands" and station_id == "drowned") else "araucaria")
		var far_carn_sp := "carnelian_organpipe"
		var far_buckets: Dictionary = {}
		for f_i: int in range(380):
			var fa: float = float(rng.next()) * TAU
			var fr: float = 248.0 + 410.0 * float(rng.next())
			var fx := cos(fa) * fr
			var fz := sin(fa) * fr
			var fy := float(sampler.call("terrain_h", fx, fz))
			var fwy := float(sampler.call("water_h", fx, fz))
			if fwy > -1e8 and fy < fwy + 1.5:
				continue
			if biome_id == "drownlands" and station_id != "drowned" and fy < DROWN_TRIMLINE_Y + 1.5:
				continue
			if biome_id == "arcflow" and station_id == "auger" and bleach_swath_dist(fx, fz) <= BLEACH_SWATH_HALF_W + 2.5:
				continue
			var fsp := far_carn_sp if (biome_id == "arcflow" and is_carnelian_zone(station_id, fx, fy, fz)) else far_earth_sp
			if not protos.has(fsp):
				continue
			var fsc: float = 0.85 + 0.45 * float(rng.next())
			var fyaw: float = float(rng.next()) * TAU
			if not far_buckets.has(fsp):
				far_buckets[fsp] = []
			(far_buckets[fsp] as Array).append(Transform3D(Basis.IDENTITY.rotated(Vector3.UP, fyaw).scaled(Vector3.ONE * fsc), Vector3(fx, fy - 0.45, fz)))
		for fsp_k: Variant in far_buckets.keys():
			var fxfs: Array = far_buckets[fsp_k]
			if fxfs.is_empty():
				continue
			var fmesh: ArrayMesh = (protos[str(fsp_k)] as Array)[4]
			var fmm := MultiMesh.new()
			fmm.transform_format = MultiMesh.TRANSFORM_3D
			fmm.mesh = fmesh
			fmm.instance_count = fxfs.size()
			for fi2: int in range(fxfs.size()):
				fmm.set_instance_transform(fi2, fxfs[fi2] as Transform3D)
			var fmmi := MultiMeshInstance3D.new()
			fmmi.name = "NaFarCanopy_" + str(fsp_k)
			fmmi.multimesh = fmm
			fmmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(fmmi)
			far_placed += fxfs.size()

	var stages_present := 0
	for sc_n: int in stage_seen:
		if sc_n > 0:
			stages_present += 1

	return {
		"total_instances": total_placed,
		"species_count": species_counts.size(),
		"species_counts": species_counts,
		"stages_present": stages_present,
		"stage_histogram": stage_seen,
		"multimeshes": mmi_count,
		"far_canopy_count": far_placed,
	}
