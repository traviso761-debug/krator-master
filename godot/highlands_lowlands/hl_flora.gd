extends RefCounted
## 5-STAGE (`seedling`..`veteran`) 1K-PBR BOTANICAL GUILDS FOR ALL 5 HIGHLANDS & LOWLANDS BIOMES
## (`godot/highlands_lowlands/hl_flora.gd`).
##
## Authors 25 distinct canonical terrestrial & xeno species across all 5 growth stages
## (`seedling`, `sapling`, `juvenile`, `mature`, `veteran` = 125 multi-surface 1K-PBR prototypes):
##   - `swhighlands` (~100% Xeno-Fungoid Lichen-Tree & Xerophyte Guild):
##       `swh_lattice_oak`, `swh_pillar_cap`, `swh_bead_cone`, `swh_anemone_tree`,
##       `swh_whorl_column`, `swh_star_caudex_glowwisp`
##   - `swlowlands` (~85% Ultra-Wide / Red-Barked Terrestrial + ~15% Xeno):
##       `swl_sprawl_oak`, `swl_knee_spring_cypress`, `swl_crimson_ghost_madrone`,
##       `swl_lantern_mangrove_canepalm`, `swl_cork_oak_chaparral`
##   - `nwlowlands` (~85% Hyper-Vertical Pale/Blue Asian-Australian + ~15% Xeno):
##       `nwl_tower_ash_bluegum`, `nwl_sky_bamboo_clump`, `nwl_glow_willow`,
##       `nwl_ediacaran_sea_pen`, `nwl_caranda_flood_palm`
##   - `nhighlands` (~85% Old-Growth Conifer/Broadleaf + ~15% Xeno Trumpet):
##       `nh_great_spruce_cedar`, `nh_ember_giant_sequoia`, `nh_hoh_moss_maple`,
##       `nh_great_trumpet_xeno`, `nh_bog_krummholz_cottongrass`
##   - `shighlands` (100% Right-Handed `+1` Spiral Guild):
##       `sh_spiral_frill_xeno`, `sh_volute_groundsel`, `sh_rope_pine_helix_fir`,
##       `sh_helix_poplar_cushion`

const KRand := preload("res://tests/rand/krand.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const STAGE_HEIGHT_MULT := {
	"seedling": 0.15,
	"sapling": 0.32,
	"juvenile": 0.56,
	"mature": 0.85,
	"veteran": 1.15,
}

const ALL_SPECIES := [
	"swh_lattice_oak",
	"swh_pillar_cap",
	"swh_bead_cone",
	"swh_anemone_tree",
	"swh_whorl_column",
	"swh_star_caudex_glowwisp",
	"swl_sprawl_oak",
	"swl_knee_spring_cypress",
	"swl_crimson_ghost_madrone",
	"swl_lantern_mangrove_canepalm",
	"swl_cork_oak_chaparral",
	"nwl_tower_ash_bluegum",
	"nwl_sky_bamboo_clump",
	"nwl_glow_willow",
	"nwl_ediacaran_sea_pen",
	"nwl_caranda_flood_palm",
	"nh_great_spruce_cedar",
	"nh_ember_giant_sequoia",
	"nh_hoh_moss_maple",
	"nh_great_trumpet_xeno",
	"nh_bog_krummholz_cottongrass",
	"sh_spiral_frill_xeno",
	"sh_volute_groundsel",
	"sh_rope_pine_helix_fir",
	"sh_helix_poplar_cushion",
]


static func build_all_prototypes(protos: Dictionary, mats: Dictionary) -> void:
	protos.clear()
	for sp: String in ALL_SPECIES:
		var stage_map: Dictionary = {}
		for st_idx: int in STAGES.size():
			var st_name: String = STAGES[st_idx]
			stage_map[st_name] = _build_species_stage_mesh(sp, st_name, st_idx, mats)
		protos[sp] = stage_map


static func _commit_buf(am: ArrayMesh, B: Dictionary, mat: Material) -> void:
	var V: PackedVector3Array = B["v"]
	if V.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = B["n"]
	arr[Mesh.ARRAY_TEX_UV] = B["uv"]
	arr[Mesh.ARRAY_COLOR] = B["c"]
	arr[Mesh.ARRAY_INDEX] = B["i"]
	var si := am.get_surface_count()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if mat != null:
		am.surface_set_material(si, mat)


static func _add_mushroom_umbrella(B: Dictionary, center: Vector3, rad_m: float, height_m: float, cup_dir: float, col: Color) -> void:
	## 3D scalloped fungoid umbrella cap (`cup_dir > 0` = domed parasol; `cup_dir < 0` = water-catching funnel pad).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var rings := 5
	var segs := 14
	var base := V.size()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var r_here := rad_m * v
		var y_off := cup_dir * height_m * (1.0 - v * v) if cup_dir > 0.0 else (-cup_dir * height_m * v * v * 0.65)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var scallop := 1.0 + 0.06 * sin(ang * 7.0) * v
			var p := center + Vector3(cos(ang) * r_here * scallop, y_off, sin(ang) * r_here * scallop)
			var nrm := Vector3(cos(ang) * 0.32 * cup_dir, 1.0, sin(ang) * 0.32 * cup_dir).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(0.5 + cos(ang) * v * 0.48, 0.5 + sin(ang) * v * 0.48))
			C.append(col.lerp(col * 0.80, v))
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base + r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])


static func _build_species_stage_mesh(sp: String, stage: String, st_idx: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var rng := KRand.Stream.new(((sp + ":" + stage).hash() & 0x7FFFFFFF) + 2311)
	var is_elder := st_idx >= 3
	var is_vet := st_idx == 4
	var hm: float = float(STAGE_HEIGHT_MULT[stage])

	var B_bark := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()
	var B_acc := TbFlora._new_buf()
	var bark_mat: Material = null
	var leaf_mat: Material = null
	var acc_mat: Material = null

	# --------------------------------------------------------------------------
	# 1. SW HIGHLANDS (~100% Xeno-Fungoid Lichen-Tree & Xerophyte Guild)
	# --------------------------------------------------------------------------
	if sp == "swh_lattice_oak":
		bark_mat = mats["swh_cord_bark"]
		leaf_mat = mats["swh_cup_pad"]
		acc_mat = mats["swh_parasol_blue"]
		var H := 15.5 * hm
		var n_cords := 3 if is_elder else 2
		for ci: int in range(n_cords):
			var ph := float(ci) / float(n_cords) * TAU
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(8):
				var u := float(k) / 7.0
				var braid_r := H * 0.045 * (1.0 - u * 0.5)
				var ang := ph + u * 1.6 * TAU
				pts.append(Vector3(cos(ang) * braid_r, -0.25 + u * H * 0.72, sin(ang) * braid_r))
				rads.append(maxf(0.03, H * 0.034 * (1.1 - 0.55 * u)))
			TbFlora._add_tube(B_bark, pts, rads, 7, Color.WHITE, Color.WHITE, 0, 0.0, false)
		var n_arms := 5 if is_elder else 3
		for ai: int in range(n_arms):
			var aa := float(ai) / float(n_arms) * TAU + 0.3
			var reach := H * (0.28 + 0.10 * float(ai % 2))
			var tip := Vector3(cos(aa) * reach, H * (0.76 + 0.07 * float(ai % 3)), sin(aa) * reach)
			TbFlora._add_tube(B_bark, [Vector3(0.0, H * 0.62, 0.0), tip * 0.55 + Vector3(0.0, H * 0.34, 0.0), tip], [H * 0.03, H * 0.022, H * 0.015], 6, Color.WHITE, Color.WHITE, 0, 0.0, false)
			_add_mushroom_umbrella(B_leaf, tip, H * 0.19, H * 0.06, -1.0, Color.WHITE)
			if is_elder and (ai % 2 == 0):
				_add_mushroom_umbrella(B_acc, tip + Vector3(0.0, H * 0.11, 0.0), H * 0.16, H * 0.07, 1.0, Color.WHITE)

	elif sp in ["swh_pillar_cap", "swh_bead_cone"]:
		var is_cone := (sp == "swh_bead_cone")
		bark_mat = mats["swh_anemone_stem" if is_cone else "swh_pillar_stem"]
		leaf_mat = mats["swh_cone_cap" if is_cone else "swh_pillar_cap_magenta"]
		acc_mat = mats["swh_gold_eggs" if is_cone else "swh_wisp_violet"]
		var H := (12.5 if is_cone else 17.5) * hm
		var n_stems := (2 if is_elder else 1) if not is_cone else 1
		for si: int in range(n_stems):
			var lean := Vector2(cos(float(si) * 2.4), sin(float(si) * 2.4)) * (H * 0.08 * float(si + 1))
			var h_s := H * (1.0 if si == 0 else 0.74)
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(7):
				var u := float(k) / 6.0
				pts.append(Vector3(lean.x * u * u, -0.25 + u * h_s, lean.y * u * u))
				rads.append(maxf(0.035, h_s * 0.055 * (1.25 - 0.55 * u)))
			TbFlora._add_tube(B_bark, pts, rads, 9, Color.WHITE, Color.WHITE, 6, 0.14, false)
			var top_p := pts[pts.size() - 1]
			var cap_r := h_s * (0.24 if is_cone else 0.34)
			_add_mushroom_umbrella(B_leaf, top_p, cap_r, h_s * (0.22 if is_cone else 0.13), 1.0, Color.WHITE)
			if is_elder:
				for gi: int in range(5):
					var ga := float(gi) / 5.0 * TAU
					var gp := top_p + Vector3(cos(ga) * cap_r * 0.72, -0.05, sin(ga) * cap_r * 0.72)
					RsFlora._add_hanging_curtain(B_acc, gp, cap_r * 0.24, h_s * 0.22, ga, Color.WHITE)

	elif sp == "swh_anemone_tree":
		bark_mat = mats["swh_anemone_stem"]
		leaf_mat = mats["swh_anemone_teal"]
		acc_mat = mats["swh_glow_orange"]
		var H := 11.5 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(8):
			var u := float(k) / 7.0
			pts.append(Vector3(sin(u * PI * 1.2) * H * 0.11, -0.25 + u * H * 0.68, cos(u * PI) * H * 0.06))
			rads.append(maxf(0.04, H * 0.068 * (1.2 - 0.48 * u)))
		TbFlora._add_tube(B_bark, pts, rads, 8, Color.WHITE, Color.WHITE, 5, 0.12, true)
		var crown_p := pts[pts.size() - 1]
		var n_tent := 12 if is_elder else 7
		for ti: int in range(n_tent):
			var ta := float(ti) / float(n_tent) * TAU
			var pitch := 0.28 + 0.22 * float(ti % 3)
			RsFlora._add_vfolded_frond(B_leaf, crown_p, ta, pitch, H * 0.38, H * 0.085, 0.45, Color.WHITE)
		if is_elder:
			_add_mushroom_umbrella(B_acc, crown_p + Vector3(0.0, 0.08, 0.0), H * 0.10, H * 0.05, 1.0, Color.WHITE)

	elif sp == "swh_whorl_column":
		bark_mat = mats["swh_whorl_stem"]
		leaf_mat = mats["swh_whorl_bristle"]
		var H := 13.0 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, H * 0.5, 0.0), Vector3(0.0, H, 0.0)], [H * 0.065, H * 0.048, H * 0.022], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var n_whorls := 7 if is_elder else 4
		for wi: int in range(n_whorls):
			var wu := float(wi + 1) / float(n_whorls + 1)
			var wy := H * (0.22 + 0.74 * wu)
			var wr := H * 0.19 * (1.12 - 0.58 * wu)
			for bi: int in range(6):
				var ba := float(bi) / 6.0 * TAU + float(wi) * 0.52
				RsFlora._add_vfolded_frond(B_leaf, Vector3(0.0, wy, 0.0), ba, 0.14, wr, wr * 0.36, 0.24, Color.WHITE)

	elif sp == "swh_star_caudex_glowwisp":
		bark_mat = mats["swh_bottle_bark"]
		leaf_mat = mats["swh_glass_leaf"]
		acc_mat = mats["swh_glow_orange"]
		var H := 4.2 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(6):
			var u := float(k) / 5.0
			var bottle := 1.0 + 0.75 * sin(u * PI)
			pts.append(Vector3(0.0, -0.18 + u * H * 0.58, 0.0))
			rads.append(maxf(0.04, H * 0.11 * bottle * (1.1 - 0.45 * u)))
		TbFlora._add_tube(B_bark, pts, rads, 8, Color.WHITE, Color.WHITE, 5, 0.16, true)
		var top_c := pts[pts.size() - 1]
		for fi: int in range(7):
			var fa := float(fi) / 7.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_c, fa, 0.38, H * 0.42, H * 0.12, 0.28, Color.WHITE)
		_add_mushroom_umbrella(B_acc, top_c + Vector3(0.0, H * 0.12, 0.0), H * 0.12, H * 0.08, 1.0, Color.WHITE)

	# --------------------------------------------------------------------------
	# 2. SW LOWLANDS (~85% Ultra-Wide / Red-Barked Terrestrial + ~15% Xeno)
	# --------------------------------------------------------------------------
	elif sp == "swl_sprawl_oak":
		bark_mat = mats["swl_furrow_oak"]
		leaf_mat = mats["swl_oak_leaf"]
		var H := 17.5 * hm
		var fork_y := H * 0.26
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, fork_y * 0.5, 0.0), Vector3(0.0, fork_y, 0.0)], [H * 0.11, H * 0.085, H * 0.072], 9, Color.WHITE, Color.WHITE, 6, 0.22, false)
		var n_boughs := 5 if is_elder else 3
		for bi: int in range(n_boughs):
			var ba := float(bi) / float(n_boughs) * TAU + rng.next() * 0.35
			var reach := H * (0.72 if is_elder else 0.48)
			var mid_b := Vector3(cos(ba) * reach * 0.48, fork_y * 0.72, sin(ba) * reach * 0.48) # arches low toward ground!
			var tip_b := Vector3(cos(ba) * reach, H * (0.58 + 0.10 * float(bi % 2)), sin(ba) * reach)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fork_y, 0.0), mid_b, tip_b], [H * 0.048, H * 0.032, H * 0.016], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip_b, H * 0.28, H * 0.18, Color.WHITE, bi * 7 + 3)
			RsFlora._add_dome_leaf_cluster(B_leaf, mid_b.lerp(tip_b, 0.55) + Vector3(0.0, H * 0.14, 0.0), H * 0.24, H * 0.16, Color.WHITE, bi * 11 + 5)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.74, 0.0), H * 0.34, H * 0.22, Color.WHITE, 19)

	elif sp == "swl_knee_spring_cypress":
		bark_mat = mats["swl_mottle_cypress"]
		leaf_mat = mats["swl_cypress_feather"]
		acc_mat = mats["swl_beard_moss"]
		var H := 24.0 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(8):
			var u := float(k) / 7.0
			var butt := 1.0 + 0.95 * pow(1.0 - u, 3.4)
			pts.append(Vector3(0.0, -0.35 + u * H * 0.88, 0.0))
			rads.append(maxf(0.04, H * 0.048 * (1.0 - 0.55 * u) * butt))
		TbFlora._add_tube(B_bark, pts, rads, 9, Color.WHITE, Color.WHITE, 7, 0.28, true)
		if is_elder:
			for ki: int in range(5):
				var ka := float(ki) / 5.0 * TAU + 0.4
				var kp := Vector3(cos(ka) * H * 0.12, -0.25, sin(ka) * H * 0.12)
				TbFlora._add_tube(B_bark, [kp, kp + Vector3(0.0, H * 0.075, 0.0)], [H * 0.022, H * 0.008], 5, Color.WHITE, Color.WHITE, 0, 0.0, true)
		for ti: int in range(5):
			var tu := float(ti) / 4.0
			var ty := H * (0.44 + 0.48 * tu)
			var ta := float(ti) * 1.7
			var arm := Vector3(cos(ta) * H * 0.20 * (1.1 - 0.5 * tu), ty, sin(ta) * H * 0.20 * (1.1 - 0.5 * tu))
			TbFlora._add_tube(B_bark, [Vector3(0.0, ty - H * 0.04, 0.0), arm], [H * 0.022, H * 0.010], 5, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, arm, H * 0.22 * (1.1 - 0.35 * tu), H * 0.12, Color.WHITE, ti * 5)
			if is_elder:
				RsFlora._add_hanging_curtain(B_acc, arm - Vector3(0.0, 0.1, 0.0), H * 0.06, H * 0.16, ta, Color.WHITE)

	elif sp in ["swl_crimson_ghost_madrone", "swl_cork_oak_chaparral"]:
		var is_cork := (sp == "swl_cork_oak_chaparral")
		bark_mat = mats["swl_cork_oak" if is_cork else "swl_flay_madrone"]
		leaf_mat = mats["swl_chaparral_leaf" if is_cork else "swl_crimson_crown"]
		var H := (11.5 if is_cork else 15.5) * hm
		var fy := H * 0.42
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.3, 0.0), Vector3(H * 0.04, fy * 0.5, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.065, H * 0.050, H * 0.040], 8, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(4):
			var ba := float(bi) / 4.0 * TAU + 0.5
			var tip := Vector3(cos(ba) * H * 0.28, H * (0.76 + 0.08 * float(bi % 2)), sin(ba) * H * 0.28)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), tip], [H * 0.030, H * 0.014], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip, H * 0.25, H * 0.17, Color.WHITE, bi * 9)

	elif sp == "swl_lantern_mangrove_canepalm":
		bark_mat = mats["swl_lacquer_red"]
		leaf_mat = mats["swl_palm_frond"]
		var H := 12.0 * hm
		var prop_y := H * 0.28
		TbFlora._add_tube(B_bark, [Vector3(0.0, prop_y * 0.5, 0.0), Vector3(0.0, H * 0.86, 0.0)], [H * 0.046, H * 0.028], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
		for ri: int in range(4):
			var ra := float(ri) / 4.0 * TAU
			TbFlora._add_tube(B_bark, [Vector3(0.0, prop_y, 0.0), Vector3(cos(ra) * H * 0.14, prop_y * 0.5, sin(ra) * H * 0.14), Vector3(cos(ra) * H * 0.20, -0.25, sin(ra) * H * 0.20)], [H * 0.024, H * 0.020, H * 0.016], 5, Color.WHITE, Color.WHITE, 0, 0.0, false)
		var top_m := Vector3(0.0, H * 0.86, 0.0)
		for fi: int in range(9):
			var fa := float(fi) / 9.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_m, fa, 0.34 + 0.16 * float(fi % 2), H * 0.36, H * 0.09, 0.42, Color.WHITE)

	# --------------------------------------------------------------------------
	# 3. NW LOWLANDS (~85% Hyper-Vertical Pale/Blue Asian-Australian + ~15% Xeno)
	# --------------------------------------------------------------------------
	elif sp == "nwl_tower_ash_bluegum":
		bark_mat = mats["nwl_bluegum_bark" if (st_idx % 2 == 0) else "nwl_ghost_bark"]
		leaf_mat = mats["nwl_glossy_crown"]
		var H := 32.0 * hm
		var fy := H * 0.68
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, fy * 0.45, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.044, H * 0.032, H * 0.024], 9, Color.WHITE, Color.WHITE, 5, 0.16, false)
		for bi: int in range(4):
			var ba := float(bi) / 4.0 * TAU + 0.2
			var tip := Vector3(cos(ba) * H * 0.19, H * (0.88 + 0.06 * float(bi % 2)), sin(ba) * H * 0.19)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), tip], [H * 0.020, H * 0.010], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip, H * 0.19, H * 0.14, Color.WHITE, bi * 7)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.96, 0.0), H * 0.22, H * 0.15, Color.WHITE, 31)

	elif sp == "nwl_sky_bamboo_clump":
		bark_mat = mats["nwl_sky_culm"]
		leaf_mat = mats["nwl_sky_bamboo_leaf"]
		var H := 14.5 * hm
		var n_culms := 5 if is_elder else 3
		for ci: int in range(n_culms):
			var ca := float(ci) / float(n_culms) * TAU
			var base_p := Vector3(cos(ca) * 0.35, -0.2, sin(ca) * 0.35)
			var tip_p := Vector3(cos(ca) * H * 0.14, H * (0.84 + 0.12 * float(ci % 2)), sin(ca) * H * 0.14)
			TbFlora._add_tube(B_bark, [base_p, base_p.lerp(tip_p, 0.5) + Vector3(0.0, H * 0.06, 0.0), tip_p], [H * 0.016, H * 0.012, H * 0.006], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip_p, H * 0.16, H * 0.12, Color.WHITE, ci * 5)
			RsFlora._add_dome_leaf_cluster(B_leaf, base_p.lerp(tip_p, 0.72), H * 0.14, H * 0.10, Color.WHITE, ci * 9 + 1)

	elif sp == "nwl_glow_willow":
		bark_mat = mats["nwl_silver_bark"]
		leaf_mat = mats["nwl_glossy_crown"]
		acc_mat = mats["nwl_glow_willow_violet"]
		var H := 13.0 * hm
		var fy := H * 0.44
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.3, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.058, H * 0.038], 8, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(5):
			var ba := float(bi) / 5.0 * TAU
			var tip := Vector3(cos(ba) * H * 0.28, H * 0.78, sin(ba) * H * 0.28)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), tip], [H * 0.026, H * 0.012], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip, H * 0.22, H * 0.15, Color.WHITE, bi * 3)
			RsFlora._add_hanging_curtain(B_acc, tip - Vector3(0.0, 0.08, 0.0), H * 0.10, H * 0.26, ba, Color.WHITE)

	elif sp == "nwl_ediacaran_sea_pen":
		bark_mat = mats["nwl_paper_bark"]
		leaf_mat = mats["nwl_seapen_lilac"]
		var H := 2.6 * hm
		for fi: int in range(5 if is_elder else 3):
			var fa := float(fi) / 5.0 * TAU
			var orig := Vector3(cos(fa) * 0.12, -0.1, sin(fa) * 0.12)
			TbFlora._add_tube(B_bark, [orig, orig + Vector3(cos(fa) * 0.15, H * 0.32, sin(fa) * 0.15)], [0.06 * hm + 0.02, 0.03 * hm + 0.01], 5, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_vfolded_frond(B_leaf, orig + Vector3(0.0, H * 0.12, 0.0), fa, 1.05, H * 0.88, H * 0.34, 0.16, Color.WHITE)

	elif sp == "nwl_caranda_flood_palm":
		bark_mat = mats["nwl_paper_bark"]
		leaf_mat = mats["nwl_palm_frond"]
		var H := 13.5 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.3, 0.0), Vector3(H * 0.04, H * 0.45, 0.0), Vector3(H * 0.06, H * 0.88, 0.0)], [H * 0.042, H * 0.030, H * 0.024], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var top_p2 := Vector3(H * 0.06, H * 0.88, 0.0)
		for fi: int in range(10):
			var fa := float(fi) / 10.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_p2, fa, 0.28 + 0.22 * float(fi % 2), H * 0.32, H * 0.10, 0.38, Color.WHITE)

	# --------------------------------------------------------------------------
	# 4. N HIGHLANDS (~85% Old-Growth Conifer/Broadleaf + ~15% Xeno Trumpet)
	# --------------------------------------------------------------------------
	elif sp in ["nh_great_spruce_cedar", "nh_ember_giant_sequoia"]:
		var is_seq := (sp == "nh_ember_giant_sequoia")
		bark_mat = mats["nh_ember_sequoia" if is_seq else "nh_spruce_bark"]
		leaf_mat = mats["nh_cedar_spray" if is_seq else "nh_conifer_needle"]
		var H := (30.0 if is_seq else 28.0) * hm
		var r_base := H * (0.066 if is_seq else 0.046) * (1.2 if is_vet else 1.0)
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.4, 0.0), Vector3(0.0, H * 0.45, 0.0), Vector3(0.0, H * 0.96, 0.0)], [r_base * 1.35, r_base * 0.62, r_base * 0.14], 9, Color.WHITE, Color.WHITE, 7, 0.22, true)
		var start_u := 0.46 if is_seq else 0.24
		var tiers := 7 if is_elder else 5
		for ti: int in range(tiers):
			var tu := float(ti) / float(tiers - 1)
			var ty := H * lerpf(start_u, 0.94, tu)
			var tr := H * (0.20 if is_seq else 0.22) * (1.08 - 0.66 * tu)
			for bi: int in range(4):
				var ba := float(bi) / 4.0 * TAU + float(ti) * 0.75
				var btip := Vector3(cos(ba) * tr, ty - tr * 0.16, sin(ba) * tr)
				RsFlora._add_dome_leaf_cluster(B_leaf, btip, tr * 0.68, H * 0.065, Color.WHITE, ti * 7 + bi)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.98, 0.0), H * 0.09, H * 0.08, Color.WHITE, 41)

	elif sp == "nh_hoh_moss_maple":
		bark_mat = mats["nh_maple_bark"]
		leaf_mat = mats["nh_maple_leaf"]
		acc_mat = mats["nh_moss_drape"]
		var H := 15.0 * hm
		var fy := H * 0.36
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.3, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.068, H * 0.048], 8, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(5):
			var ba := float(bi) / 5.0 * TAU + 0.3
			var mid := Vector3(cos(ba) * H * 0.18, fy + H * 0.18, sin(ba) * H * 0.18)
			var tip := Vector3(cos(ba) * H * 0.34, H * (0.74 + 0.08 * float(bi % 2)), sin(ba) * H * 0.34)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), mid, tip], [H * 0.034, H * 0.022, H * 0.012], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip, H * 0.24, H * 0.16, Color.WHITE, bi * 5)
			if is_elder:
				RsFlora._add_hanging_curtain(B_acc, mid, H * 0.09, H * 0.24, ba, Color.WHITE)

	elif sp == "nh_great_trumpet_xeno":
		bark_mat = mats["nh_trumpet_arm"]
		leaf_mat = mats["nh_trumpet_irid"]
		acc_mat = mats["nh_bell_amber"]
		var H := 16.5 * hm
		var n_arms := 4 if is_elder else 2
		for ai: int in range(n_arms):
			var aa := float(ai) / float(n_arms) * TAU + 0.4
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(7):
				var u := float(k) / 6.0
				var flare := (1.0 + 1.8 * pow(maxf(0.0, u - 0.65) / 0.35, 2.0))
				var r_w := u * H * 0.24
				pts.append(Vector3(cos(aa + u * 0.8) * r_w, -0.25 + u * H * (0.86 + 0.08 * float(ai % 2)), sin(aa + u * 0.8) * r_w))
				rads.append(maxf(0.035, H * 0.036 * (1.1 - 0.35 * u) * flare))
			TbFlora._add_tube(B_bark, pts, rads, 8, Color.WHITE, Color.WHITE, 6, 0.16, false)
			var mouth := pts[pts.size() - 1]
			_add_mushroom_umbrella(B_leaf, mouth, H * 0.17, H * 0.11, -1.0, Color.WHITE)
			if is_elder:
				RsFlora._add_hanging_curtain(B_acc, pts[4] - Vector3(0.0, 0.06, 0.0), H * 0.07, H * 0.15, aa, Color.WHITE)

	elif sp == "nh_bog_krummholz_cottongrass":
		bark_mat = mats["nh_whitebark"]
		leaf_mat = mats["nh_larch_gold"]
		acc_mat = mats["nh_cottongrass"]
		var H := 4.6 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.2, 0.0), Vector3(H * 0.18, H * 0.45, 0.0), Vector3(H * 0.38, H * 0.78, H * 0.08)], [H * 0.065, H * 0.042, H * 0.018], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(H * 0.26, H * 0.56, 0.0), H * 0.28, H * 0.16, Color.WHITE, 7)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(H * 0.42, H * 0.80, H * 0.08), H * 0.24, H * 0.14, Color.WHITE, 13)
		for ci: int in range(4):
			var ca := float(ci) / 4.0 * TAU
			RsFlora._add_vfolded_frond(B_acc, Vector3(cos(ca) * 0.35, 0.0, sin(ca) * 0.35), ca, 0.85, H * 0.22, H * 0.08, 0.2, Color.WHITE)

	# --------------------------------------------------------------------------
	# 5. S HIGHLANDS (100% Right-Handed `+1` Spiral Guild!)
	# --------------------------------------------------------------------------
	elif sp == "sh_spiral_frill_xeno":
		bark_mat = mats["sh_wrung_xeno"]
		leaf_mat = mats["sh_frill_irid"]
		var H := 14.5 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, H * 0.5, 0.0), Vector3(0.0, H, 0.0)], [H * 0.062, H * 0.045, H * 0.018], 8, Color.WHITE, Color.WHITE, 5, 0.18, true)
		# Right-handed (+1) +137.5 deg golden-angle helical fin staircase!
		var n_fins := 18 if is_elder else 11
		for fi: int in range(n_fins):
			var fu := float(fi) / float(n_fins - 1)
			var fy := H * (0.16 + 0.80 * fu)
			var fang := float(fi) * 2.39996 # +137.508 deg right-handed phyllotaxis!
			var flen := H * 0.23 * sin(clampf(0.18 + fu * 0.78, 0.0, 1.0) * PI)
			RsFlora._add_vfolded_frond(B_leaf, Vector3(0.0, fy, 0.0), fang, 0.22, flen, flen * 0.42, 0.18, Color.WHITE)

	elif sp == "sh_volute_groundsel":
		bark_mat = mats["sh_skirt_groundsel"]
		leaf_mat = mats["sh_volute_scroll"]
		acc_mat = mats["sh_groundsel_rosette"]
		var H := 7.2 * hm
		var n_br := 3 if is_elder else 1
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.2, 0.0), Vector3(0.0, H * 0.52, 0.0)], [H * 0.085, H * 0.065], 8, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(n_br):
			var ba := float(bi) / float(n_br) * TAU + 0.3
			var r_off := (H * 0.18) if n_br > 1 else 0.0
			var head := Vector3(cos(ba) * r_off, H * (0.86 + 0.07 * float(bi % 2)), sin(ba) * r_off)
			if n_br > 1:
				TbFlora._add_tube(B_bark, [Vector3(0.0, H * 0.48, 0.0), head], [H * 0.055, H * 0.042], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			for ri: int in range(10):
				var ra := float(ri) * 2.39996
				var ru := float(ri) / 10.0
				RsFlora._add_vfolded_frond(B_leaf if (ri % 2 == 0) else B_acc, head, ra, 0.24 + 0.45 * ru, H * 0.22 * (1.1 - 0.35 * ru), H * 0.08, 0.32, Color.WHITE)

	elif sp == "sh_rope_pine_helix_fir":
		bark_mat = mats["sh_rope_bark"]
		leaf_mat = mats["sh_pine_needle" if (st_idx % 2 == 0) else "sh_fir_needle"]
		var H := 21.0 * hm
		# 3-strand right-handed (+1) twisted rope bole!
		var n_strands := 3 if is_elder else 2
		for si: int in range(n_strands):
			var ph := float(si) / float(n_strands) * TAU
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(9):
				var u := float(k) / 8.0
				var ang := ph + u * 1.8 * TAU # right-handed (+theta with +y)
				var rr := H * 0.022 * (1.0 - 0.65 * u)
				pts.append(Vector3(cos(ang) * rr, -0.3 + u * H * 0.94, sin(ang) * rr))
				rads.append(maxf(0.025, H * 0.032 * (1.15 - 0.72 * u)))
			TbFlora._add_tube(B_bark, pts, rads, 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
		# Right-handed ascending helical branch staircase!
		var steps := 11 if is_elder else 7
		for ki: int in range(steps):
			var ku := float(ki) / float(steps - 1)
			var ky := H * (0.24 + 0.70 * ku)
			var kang := float(ki) * 1.15 # right-handed (+1) helix
			var kr := H * 0.20 * (1.1 - 0.65 * ku)
			var btip := Vector3(cos(kang) * kr, ky - kr * 0.12, sin(kang) * kr)
			TbFlora._add_tube(B_bark, [Vector3(0.0, ky, 0.0), btip], [H * 0.018, H * 0.008], 5, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, btip, kr * 0.64, H * 0.065, Color.WHITE, ki * 3)

	else: # `sh_helix_poplar_cushion`
		bark_mat = mats["sh_poplar_bark"]
		leaf_mat = mats["sh_cushion_dome"]
		acc_mat = mats["sh_apricot_blossom"]
		var R := 1.15 * hm + 0.22
		_add_mushroom_umbrella(B_leaf, Vector3(0.0, 0.02, 0.0), R, R * 0.52, 1.0, Color.WHITE)
		# Right-handed Fibonacci flower/thorn spiral across the cushion dome!
		for fi: int in range(7):
			var fu := float(fi + 1) / 8.0
			var fa := float(fi) * 2.39996
			var fp := Vector3(cos(fa) * R * 0.65 * fu, R * 0.42 * (1.0 - fu * fu * 0.5), sin(fa) * R * 0.65 * fu)
			RsFlora._add_dome_leaf_cluster(B_acc, fp, R * 0.22, R * 0.14, Color.WHITE, fi)

	_commit_buf(am, B_bark, bark_mat)
	_commit_buf(am, B_leaf, leaf_mat)
	_commit_buf(am, B_acc, acc_mat)
	return am
