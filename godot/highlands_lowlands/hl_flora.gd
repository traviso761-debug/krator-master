extends RefCounted
## 5-STAGE (`seedling`..`veteran`) 1K-PBR BOTANICAL GUILDS FOR ALL 5 HIGHLANDS & LOWLANDS BIOMES
## (`godot/highlands_lowlands/hl_flora.gd`).
##
## Authors 32 distinct canonical terrestrial & xeno species across all 5 growth stages
## (`seedling`, `sapling`, `juvenile`, `mature`, `veteran` = 160 multi-surface 1K-PBR prototypes):
##   - `swhighlands` (100% Xeno Old-Growth Solitary Fungoid Forest):
##       `swh_lattice_oak`, `swh_pillar_cap`, `swh_bead_cone`, `swh_stilt_pod_pioneer`,
##       `swh_anemone_tree`, `swh_whorl_column`, `swh_star_caudex_glowwisp`
##   - `swlowlands` (Reddish / Multi-Branched / Ultra-Wide Sprawling Forest, `0` night glow):
##       `swl_sprawl_oak`, `swl_crimson_ghost_parasol`, `swl_crimson_ghost_madrone`,
##       `swl_knee_spring_cypress`, `swl_lantern_mangrove_canepalm`, `swl_cork_oak_chaparral`
##   - `nwlowlands` (Tall / Blue / Lanky Ghost-Gum, Spire-Cypress & Fastigiate Guild):
##       `nwl_tower_ash_bluegum`, `nwl_blue_spire_cypress`, `nwl_golden_fastigiate_ginkgo`,
##       `nwl_sky_bamboo_clump`, `nwl_glow_willow`, `nwl_ediacaran_sea_pen`, `nwl_caranda_flood_palm`
##   - `nhighlands` (Old-Growth Mostly-Earth Conifer/Broadleaf Forest + Radial Green-Ribbed Trumpet Colonies):
##       `nh_great_spruce_cedar`, `nh_ember_giant_sequoia`, `nh_hoh_moss_maple`, `nh_silver_birch_clump`,
##       `nh_great_trumpet_xeno`, `nh_sword_lace_fern_colony`, `nh_bog_krummholz_cottongrass`
##   - `shighlands` (100% Right-Handed `+1` Spiral Cloud-Forest & Alpine Guild, `0` night glow):
##       `sh_volute_crozier_tree`, `sh_spiral_trumpet_tree`, `sh_spiral_frill_xeno`,
##       `sh_volute_groundsel`, `sh_rope_pine_helix_fir`, `sh_helix_poplar_cushion`

const KRand := preload("res://tests/rand/krand.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const STAGE_HEIGHT_MULT := {
	"seedling": 0.16,
	"sapling": 0.34,
	"juvenile": 0.58,
	"mature": 0.86,
	"veteran": 1.15,
}

const ALL_SPECIES := [
	"swh_lattice_oak",
	"swh_pillar_cap",
	"swh_bead_cone",
	"swh_stilt_pod_pioneer",
	"swh_anemone_tree",
	"swh_whorl_column",
	"swh_star_caudex_glowwisp",
	"swl_sprawl_oak",
	"swl_crimson_ghost_parasol",
	"swl_crimson_ghost_madrone",
	"swl_knee_spring_cypress",
	"swl_lantern_mangrove_canepalm",
	"swl_cork_oak_chaparral",
	"nwl_tower_ash_bluegum",
	"nwl_blue_spire_cypress",
	"nwl_golden_fastigiate_ginkgo",
	"nwl_sky_bamboo_clump",
	"nwl_glow_willow",
	"nwl_ediacaran_sea_pen",
	"nwl_caranda_flood_palm",
	"nh_great_spruce_cedar",
	"nh_ember_giant_sequoia",
	"nh_hoh_moss_maple",
	"nh_silver_birch_clump",
	"nh_great_trumpet_xeno",
	"nh_sword_lace_fern_colony",
	"nh_bog_krummholz_cottongrass",
	"sh_volute_crozier_tree",
	"sh_spiral_trumpet_tree",
	"sh_spiral_frill_xeno",
	"sh_volute_groundsel",
	"sh_rope_pine_helix_fir",
	"sh_helix_poplar_cushion",
]


static func build_all_prototypes(protos: Dictionary, mats: Dictionary, allow_lplant: bool = true) -> void:
	protos.clear()
	for sp: String in ALL_SPECIES:
		var stage_map: Dictionary = {}
		for st_idx: int in STAGES.size():
			var st_name: String = STAGES[st_idx]
			stage_map[st_name] = _build_species_stage_mesh(sp, st_name, st_idx, mats)
		protos[sp] = stage_map
	if allow_lplant:
		var want := KLPlantSwap.wanted("hl")
		if not want.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, want, "hl", 7, {
				"nwl_glow_willow": {"surface": 2},
				"nh_bog_krummholz_cottongrass": {"surface": 2},
			})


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


static func _add_mushroom_umbrella(B: Dictionary, center: Vector3, rad_m: float, height_m: float, cup_dir: float, col: Color, n_ribs: int = 16) -> void:
	## High-resolution 3D scalloped & radially ribbed fungoid umbrella cap / water-catching cup-pad.
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var rings := 7
	var segs := 24
	var base := V.size()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var r_here := rad_m * v
		var y_off := cup_dir * height_m * (1.0 - v * v) if cup_dir > 0.0 else (-cup_dir * height_m * pow(v, 1.45) * 0.72)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var rib_wave := cos(ang * float(n_ribs))
			var scallop := 1.0 + 0.055 * rib_wave * v
			var rib_y := 0.045 * height_m * rib_wave * sin(v * PI)
			var p := center + Vector3(cos(ang) * r_here * scallop, y_off + rib_y, sin(ang) * r_here * scallop)
			var nrm := Vector3(cos(ang) * 0.28 * cup_dir, 1.0, sin(ang) * 0.28 * cup_dir).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(0.5 + cos(ang) * v * 0.48, 0.5 + sin(ang) * v * 0.48))
			var rib_sh := 0.86 + 0.22 * (0.5 + 0.5 * rib_wave)
			C.append(col * rib_sh * lerpf(0.78, 1.04, v))
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base + r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])


static func _add_ribbed_trumpet_funnel(
	B_pleat: Dictionary,
	B_throat: Dictionary,
	B_fringe: Dictionary,
	mouth_center: Vector3,
	rad_m: float,
	depth_m: float,
	tilt_axis: Vector3,
	tilt_ang: float
) -> void:
	## Canonical Northern Highlands Radial Green-Ribbed Trumpet Funnel (`NOTES.md:77-82`, `media_1796984122443_0ad54a9d.jpg`):
	##   - Wide 20-ribbed pleated olive-emerald shallow radial funnel (`B_pleat`)
	##   - Deep velvety indigo-violet central throat cone offset +3.5 cm cleanly inside the center (`B_throat`, `0` Z-fighting!)
	##   - Scalloped cyan-cerulean marginal fin-fringe ring flaring around the outer rim (`B_fringe`)
	var xform_b := Basis(tilt_axis.normalized(), tilt_ang) if tilt_ang > 0.001 else Basis.IDENTITY
	var n_ribs := 18
	var segs := 36
	var rings := 7

	# 1. Outer & upper 18-ribbed pleated emerald radial funnel (`v = 0.16 .. 1.0`, rising smoothly upward & outward from `mouth_center`!)
	var Vp: PackedVector3Array = B_pleat["v"]
	var Np: PackedVector3Array = B_pleat["n"]
	var UVp: PackedVector2Array = B_pleat["uv"]
	var Cp: PackedColorArray = B_pleat["c"]
	var IDXp: PackedInt32Array = B_pleat["i"]
	var base_p := Vp.size()
	for ri: int in range(rings + 1):
		var v := lerpf(0.16, 1.0, float(ri) / float(rings))
		var r_here := rad_m * v
		var bowl_y := depth_m * pow(v, 1.28)
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var pleat := cos(ang * float(n_ribs))
			var scallop := 1.0 + 0.058 * pleat * smoothstep(0.32, 1.0, v)
			var ridge_y := 0.082 * depth_m * pleat * smoothstep(0.20, 0.94, v)
			var lp := Vector3(cos(ang) * r_here * scallop, bowl_y + ridge_y, sin(ang) * r_here * scallop)
			var ln := Vector3(-cos(ang) * 0.34, 0.94, -sin(ang) * 0.34).normalized()
			Vp.append(mouth_center + xform_b * lp)
			Np.append((xform_b * ln).normalized())
			UVp.append(Vector2(u * 3.0, v * 1.6))
			# Crisp celadon-highlighted radial ribs alternating with deep olive-emerald pleats!
			var c_rib := Color(0.68, 0.78, 0.60).lerp(Color(1.22, 1.28, 0.94), 0.5 + 0.5 * pleat)
			Cp.append(c_rib * lerpf(0.68, 1.06, v))
	var str_p := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base_p + r2 * str_p + s2
			var b := a + 1
			var c := a + str_p
			var d := c + 1
			IDXp.append_array([a, b, c, b, d, c])

	# 2. Sunken velvety indigo-violet throat pit seated INSIDE the upper funnel bowl (`v = 0.0 .. 0.24`, completely enclosed from below by stem socket!)
	var Vt: PackedVector3Array = B_throat["v"]
	var Nt: PackedVector3Array = B_throat["n"]
	var UVt: PackedVector2Array = B_throat["uv"]
	var Ct: PackedColorArray = B_throat["c"]
	var IDXt: PackedInt32Array = B_throat["i"]
	var base_t := Vt.size()
	var t_rings := 4
	var t_segs := 18
	for tri: int in range(t_rings + 1):
		var tv := float(tri) / float(t_rings) * 0.24
		var tr_h := rad_m * tv
		var ty := depth_m * pow(maxf(tv, 0.08), 1.28) + 0.024
		for tsi: int in range(t_segs + 1):
			var tu := float(tsi) / float(t_segs)
			var tang := tu * TAU
			var tlp := Vector3(cos(tang) * tr_h, ty, sin(tang) * tr_h)
			Vt.append(mouth_center + xform_b * tlp)
			Nt.append((xform_b * Vector3.UP).normalized())
			UVt.append(Vector2(tu, tv * 3.0))
			var t_sh := lerpf(0.46, 1.08, float(tri) / float(t_rings))
			Ct.append(Color(t_sh, t_sh * 0.90, t_sh * 1.16, 1.0))
	var str_t := t_segs + 1
	for tr2: int in range(t_rings):
		for ts2: int in range(t_segs):
			var a2 := base_t + tr2 * str_t + ts2
			var b2 := a2 + 1
			var c2 := a2 + str_t
			var d2 := c2 + 1
			IDXt.append_array([a2, b2, c2, b2, d2, c2])

	# 3. Scalloped cyan-turquoise marginal fin-fringe ring around the funnel lip!
	var rim_y := depth_m
	for fi: int in range(n_ribs):
		var fang := (float(fi) + 0.5) / float(n_ribs) * TAU
		var r_org := mouth_center + xform_b * Vector3(cos(fang) * rad_m * 0.94, rim_y, sin(fang) * rad_m * 0.94)
		RsFlora._add_vfolded_frond(B_fringe, r_org, fang, 0.14, rad_m * 0.30, rad_m * 0.16, 0.14, Color.WHITE)


static func _add_spiral_fiddlehead_crozier(
	B_bark: Dictionary,
	B_pinna: Dictionary,
	start_p: Vector3,
	dir_xz: Vector2,
	crozier_r: float,
	base_thick: float
) -> void:
	## 3D Right-Handed (`+1`) Logarithmic-Spiral Fiddlehead Fern Crozier (`shighlands` Volute / Crozier Tree, `media_1796984386817_0f6489b6.jpg`):
	## Coils `1.35` turns inward while climbing slightly in right-handed torsion, emitting paired saw-toothed emerald pinnae!
	var fwd := Vector3(dir_xz.x, 0.0, dir_xz.y).normalized()
	var side := Vector3(-fwd.z, 0.0, fwd.x) # right-handed (+theta CCW from +Y)
	var n_pts := 15
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var spiral_center := start_p + fwd * (crozier_r * 0.92) + Vector3(0.0, crozier_r * 0.78, 0.0)
	for i: int in range(n_pts):
		var u := float(i) / float(n_pts - 1)
		var theta := -PI * 0.58 + u * 1.38 * TAU
		var rr := crozier_r * exp(-1.38 * u)
		# Right-handed (+1) out-of-plane helical torsion along `side`
		var p := spiral_center + fwd * (cos(theta) * rr) + Vector3(0.0, sin(theta) * rr, 0.0) + side * (u * crozier_r * 0.34)
		if i == 0:
			p = start_p
		pts.append(p)
		rads.append(maxf(0.016, base_thick * (1.0 - 0.78 * u)))
	TbFlora._add_tube(B_bark, pts, rads, 7, Color.WHITE, Color.WHITE, 0, 0.0, true)

	# Saw-toothed emerald pinna blades radiating outward along the coiling crozier spine!
	for pi: int in range(1, n_pts - 1):
		var pu := float(pi) / float(n_pts - 1)
		var p_here := pts[pi]
		var tang := (pts[min(pi + 1, n_pts - 1)] - pts[max(pi - 1, 0)]).normalized()
		var out_dir := (p_here - spiral_center).normalized()
		var yaw := atan2(out_dir.z, out_dir.x)
		var pitch := clampf(asin(clampf(out_dir.y, -0.85, 0.85)), -0.55, 0.75)
		var plen := crozier_r * 0.54 * (1.08 - 0.68 * pu)
		RsFlora._add_vfolded_frond(B_pinna, p_here, yaw, pitch, plen, plen * 0.44, 0.14, Color.WHITE)
		# Paired lateral pinnae tilted +-38 deg for rich 3D fern volume from all angles
		var lat_yaw := atan2(tang.z, tang.x) + PI * 0.5
		RsFlora._add_vfolded_frond(B_pinna, p_here, lat_yaw, 0.22, plen * 0.78, plen * 0.38, 0.16, Color.WHITE)
		RsFlora._add_vfolded_frond(B_pinna, p_here, lat_yaw + PI, 0.22, plen * 0.78, plen * 0.38, 0.16, Color.WHITE)


static func _add_helical_fluted_trumpet_bell(
	B_bell: Dictionary,
	base_p: Vector3,
	axis_dir: Vector3,
	len_m: float,
	mouth_r: float
) -> void:
	## Right-Handed (`+1`) Helically Fluted White-to-Ice-Cyan Calla Trumpet Bell (`shighlands` Spiral Trumpet, `media_1796984386817_0f6489b6.jpg`).
	var up_a := axis_dir.normalized()
	var ref := Vector3.RIGHT if absf(up_a.x) < 0.85 else Vector3.FORWARD
	var ax1 := up_a.cross(ref).normalized()
	var ax2 := up_a.cross(ax1).normalized()
	var V: PackedVector3Array = B_bell["v"]
	var N: PackedVector3Array = B_bell["n"]
	var UV0: PackedVector2Array = B_bell["uv"]
	var C: PackedColorArray = B_bell["c"]
	var IDX: PackedInt32Array = B_bell["i"]
	var rings := 8
	var segs := 18
	var base := V.size()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var flare := 0.08 + 0.92 * pow(v, 1.85)
		var r0 := mouth_r * flare
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			# Right-handed (+1) helical twist along the trumpet bell (`ang - v * 0.85 * TAU`)
			var ang := u * TAU
			var flute := 1.0 + 0.11 * cos((ang - v * 0.85 * TAU) * 8.0) * smoothstep(0.15, 1.0, v)
			var lip_wave := 0.08 * len_m * sin((ang - 0.85 * TAU) * 5.0) * pow(v, 3.0)
			var radial := (ax1 * cos(ang) + ax2 * sin(ang))
			var p := base_p + up_a * (v * len_m + lip_wave) + radial * (r0 * flute)
			var nrm := (radial + up_a * 0.25).normalized()
			V.append(p)
			N.append(nrm)
			UV0.append(Vector2(u * 2.0, v * 1.5))
			# Ice-cyan throat grading smoothly to luminous snow-white flared calla rim!
			var tint := Color(0.58, 0.82, 0.92).lerp(Color(1.04, 1.05, 1.06), smoothstep(0.18, 0.92, v))
			C.append(tint)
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
	var B_acc2 := TbFlora._new_buf()
	var B_glow := TbFlora._new_buf()
	var bark_mat: Material = null
	var leaf_mat: Material = null
	var acc_mat: Material = null
	var acc2_mat: Material = null
	var glow_mat: Material = null

	# --------------------------------------------------------------------------
	# 1. SW HIGHLANDS (100% Xeno Old-Growth Solitary Fungoid Forest)
	# --------------------------------------------------------------------------
	if sp == "swh_lattice_oak":
		bark_mat = mats["swh_cord_bark"]
		leaf_mat = mats["swh_cup_pad"]
		acc_mat = mats["swh_parasol_blue"]
		var H := 18.5 * hm
		var n_cords := 4 if is_elder else (3 if st_idx >= 1 else 2)
		for ci: int in range(n_cords):
			var ph := float(ci) / float(n_cords) * TAU
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(9):
				var u := float(k) / 8.0
				var braid_r := H * 0.052 * (1.15 - u * 0.52)
				var ang := ph + u * 1.55 * TAU
				pts.append(Vector3(cos(ang) * braid_r, -0.28 + u * H * 0.70, sin(ang) * braid_r))
				rads.append(maxf(0.032, H * 0.032 * (1.18 - 0.52 * u)))
			TbFlora._add_tube(B_bark, pts, rads, 8, Color.WHITE, Color.WHITE, 0, 0.0, false)
		var n_arms := 7 if is_vet else (6 if is_elder else (4 if st_idx >= 1 else 2))
		for ai: int in range(n_arms):
			var aa := float(ai) / float(n_arms) * TAU + 0.3
			var reach := H * (0.30 + 0.11 * float(ai % 3))
			var mid_a := Vector3(cos(aa) * reach * 0.52, H * 0.72, sin(aa) * reach * 0.52)
			var tip := Vector3(cos(aa) * reach, H * (0.78 + 0.07 * float(ai % 3)), sin(aa) * reach)
			TbFlora._add_tube(B_bark, [Vector3(0.0, H * 0.62, 0.0), mid_a, tip], [H * 0.032, H * 0.023, H * 0.016], 7, Color.WHITE, Color.WHITE, 0, 0.0, false)
			_add_mushroom_umbrella(B_leaf, tip, H * 0.21, H * 0.065, -1.0, Color.WHITE, 16)
			if is_elder and (ai % 2 == 0):
				_add_mushroom_umbrella(B_acc, tip + Vector3(0.0, H * 0.10, 0.0), H * 0.15, H * 0.068, 1.0, Color.WHITE, 14)

	elif sp in ["swh_pillar_cap", "swh_bead_cone"]:
		var is_cone := (sp == "swh_bead_cone")
		bark_mat = mats["swh_anemone_stem" if is_cone else "swh_pillar_stem"]
		leaf_mat = mats["swh_cone_cap" if is_cone else "swh_pillar_cap_magenta"]
		acc_mat = mats["swh_gold_eggs" if is_cone else "swh_wisp_violet"]
		var H := (14.5 if is_cone else 19.5) * hm
		if not is_cone:
			# Multi-stem leaning fungal pillars converging under a wide tiered magenta-violet parasol cap!
			var n_pillars := 4 if is_vet else (3 if is_elder else (2 if st_idx >= 2 else 1))
			var crown_top := Vector3(0.0, H, 0.0)
			for pi: int in range(n_pillars):
				var pa := float(pi) / float(n_pillars) * TAU + 0.4
				var base_spread := (H * 0.15) if n_pillars > 1 else 0.0
				var p0 := Vector3(cos(pa) * base_spread, -0.28, sin(pa) * base_spread)
				var p1 := Vector3(cos(pa) * base_spread * 0.55, H * 0.48, sin(pa) * base_spread * 0.55)
				var p2 := Vector3(cos(pa) * base_spread * 0.14, H * 0.96, sin(pa) * base_spread * 0.14)
				TbFlora._add_tube(B_bark, [p0, p1, p2], [H * 0.052, H * 0.038, H * 0.032], 9, Color.WHITE, Color.WHITE, 6, 0.14, false)
			var cap_r := H * 0.38
			_add_mushroom_umbrella(B_leaf, crown_top, cap_r, H * 0.13, 1.0, Color.WHITE, 20)
			if is_elder:
				_add_mushroom_umbrella(B_leaf, crown_top + Vector3(0.0, H * 0.09, 0.0), cap_r * 0.58, H * 0.08, 1.0, Color(1.08, 0.94, 1.06), 16)
				var n_wisps := 11 if is_vet else 8
				for gi: int in range(n_wisps):
					var ga := float(gi) / float(n_wisps) * TAU + 0.18
					var gr := cap_r * (0.64 + 0.16 * float(gi % 2))
					var gp := crown_top + Vector3(cos(ga) * gr, 0.05, sin(ga) * gr)
					var w_len := H * (0.16 + 0.06 * float(gi % 3))
					var sway := Vector3(cos(ga + 0.5) * 0.22, 0.0, sin(ga + 0.5) * 0.22)
					TbFlora._add_tube(
						B_acc,
						[gp, gp + Vector3(0.0, -w_len * 0.48, 0.0) + sway * 0.5, gp + Vector3(0.0, -w_len, 0.0) + sway],
						[maxf(0.04, cap_r * 0.032), maxf(0.025, cap_r * 0.019), 0.008],
						6, Color.WHITE, Color(0.85, 0.78, 1.0, 1.0), 0, 0.0, true
					)
		else:
			# Spongy russet conical morel-tree with stacked porous skirts & hanging strings of golden sphere-eggs!
			TbFlora._add_tube(B_bark, [Vector3(0.0, -0.28, 0.0), Vector3(0.0, H * 0.46, 0.0), Vector3(0.0, H * 0.92, 0.0)], [H * 0.085, H * 0.062, H * 0.025], 10, Color.WHITE, Color.WHITE, 7, 0.16, true)
			var n_tiers := 3 if is_elder else 2
			for ti: int in range(n_tiers):
				var tu := float(ti) / float(n_tiers)
				var ty := H * (0.48 + 0.36 * tu)
				var cr := H * 0.24 * (1.0 - 0.34 * tu)
				_add_mushroom_umbrella(B_leaf, Vector3(0.0, ty, 0.0), cr, H * 0.22 * (1.0 - 0.25 * tu), 1.0, Color.WHITE, 14)
				if is_elder and ti == 0:
					for ei: int in range(7):
						var ea := float(ei) / 7.0 * TAU + 0.25
						var ep := Vector3(cos(ea) * cr * 0.72, ty + 0.04, sin(ea) * cr * 0.72)
						var e_pts: Array[Vector3] = []
						var e_rads: Array[float] = []
						for ek: int in range(7):
							var eu := float(ek) / 6.0
							e_pts.append(ep - Vector3(0.0, eu * H * 0.17, 0.0))
							var bead_b := 0.45 + 0.55 * absf(sin(eu * PI * 3.0))
							e_rads.append(maxf(0.012, cr * 0.042 * bead_b * (1.05 - 0.45 * eu)))
						TbFlora._add_tube(B_acc, e_pts, e_rads, 6, Color.WHITE, Color.WHITE, 0, 0.0, true)

	elif sp == "swh_stilt_pod_pioneer":
		bark_mat = mats["swh_cord_bark"]
		leaf_mat = mats["swh_stilt_pod_green"]
		acc_mat = mats["swh_anemone_teal"]
		var H := 13.5 * hm
		var hub_y := H * 0.42
		var n_legs := 6 if is_elder else 4
		for li: int in range(n_legs):
			var la := float(li) / float(n_legs) * TAU + 0.2
			var foot := Vector3(cos(la) * H * 0.24, -0.28, sin(la) * H * 0.24)
			var knee := Vector3(cos(la) * H * 0.17, hub_y * 0.64, sin(la) * H * 0.17)
			TbFlora._add_tube(B_bark, [foot, knee, Vector3(0.0, hub_y, 0.0)], [H * 0.028, H * 0.032, H * 0.042], 7, Color.WHITE, Color.WHITE, 0, 0.0, false)
		# Swollen honeycombed spore-pod body + teal tentacle crown!
		var pod_pts: Array[Vector3] = []
		var pod_rads: Array[float] = []
		for pk: int in range(7):
			var pu := float(pk) / 6.0
			pod_pts.append(Vector3(0.0, hub_y - 0.08 + pu * H * 0.44, 0.0))
			pod_rads.append(maxf(0.04, H * 0.14 * sin(clampf(0.12 + pu * 0.82, 0.05, 0.96) * PI)))
		TbFlora._add_tube(B_leaf, pod_pts, pod_rads, 10, Color.WHITE, Color.WHITE, 6, 0.12, true)
		var pod_top := pod_pts[pod_pts.size() - 1]
		var n_t := 14 if is_elder else 8
		for ti2: int in range(n_t):
			var ta2 := float(ti2) / float(n_t) * TAU
			RsFlora._add_vfolded_frond(B_acc, pod_top, ta2, 0.32 + 0.20 * float(ti2 % 3), H * 0.30, H * 0.075, 0.42, Color.WHITE)

	elif sp == "swh_anemone_tree":
		bark_mat = mats["swh_anemone_stem"]
		leaf_mat = mats["swh_anemone_teal"]
		acc_mat = mats["swh_glow_orange"]
		var H := 12.5 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(8):
			var u := float(k) / 7.0
			pts.append(Vector3(sin(u * PI * 1.2) * H * 0.10, -0.25 + u * H * 0.68, cos(u * PI) * H * 0.06))
			rads.append(maxf(0.04, H * 0.068 * (1.2 - 0.48 * u)))
		TbFlora._add_tube(B_bark, pts, rads, 9, Color.WHITE, Color.WHITE, 5, 0.12, true)
		var crown_p := pts[pts.size() - 1]
		var n_tent := 18 if is_elder else 10
		for ti: int in range(n_tent):
			var ta := float(ti) / float(n_tent) * TAU
			var pitch := 0.24 + 0.22 * float(ti % 3)
			RsFlora._add_vfolded_frond(B_leaf, crown_p, ta, pitch, H * 0.38, H * 0.088, 0.44, Color.WHITE)
		if is_elder:
			_add_mushroom_umbrella(B_acc, crown_p + Vector3(0.0, 0.08, 0.0), H * 0.11, H * 0.055, 1.0, Color.WHITE, 12)

	elif sp == "swh_whorl_column":
		bark_mat = mats["swh_whorl_stem"]
		leaf_mat = mats["swh_whorl_bristle"]
		var H := 14.5 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, H * 0.5, 0.0), Vector3(0.0, H, 0.0)], [H * 0.068, H * 0.050, H * 0.022], 9, Color.WHITE, Color.WHITE, 6, 0.10, true)
		var n_whorls := 9 if is_elder else 5
		for wi: int in range(n_whorls):
			var wu := float(wi + 1) / float(n_whorls + 1)
			var wy := H * (0.18 + 0.78 * wu)
			var wr := H * 0.21 * (1.14 - 0.58 * wu)
			for bi: int in range(8):
				var ba := float(bi) / 8.0 * TAU + float(wi) * 0.42
				RsFlora._add_vfolded_frond(B_leaf, Vector3(0.0, wy, 0.0), ba, 0.12, wr, wr * 0.38, 0.22, Color.WHITE)

	elif sp == "swh_star_caudex_glowwisp":
		bark_mat = mats["swh_bottle_bark"]
		leaf_mat = mats["swh_glass_leaf"]
		acc_mat = mats["swh_shelf_orange"]
		glow_mat = mats["swh_glow_orange"]
		var H := 4.4 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(6):
			var u := float(k) / 5.0
			var bottle := 1.0 + 0.78 * sin(u * PI)
			pts.append(Vector3(0.0, -0.18 + u * H * 0.56, 0.0))
			rads.append(maxf(0.04, H * 0.11 * bottle * (1.1 - 0.45 * u)))
		TbFlora._add_tube(B_bark, pts, rads, 9, Color.WHITE, Color.WHITE, 5, 0.16, true)
		var top_c := pts[pts.size() - 1]
		for fi: int in range(9):
			var fa := float(fi) / 9.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_c, fa, 0.36, H * 0.42, H * 0.13, 0.26, Color.WHITE)
		# Stacked orange Shelf Coral brackets along caudex flank + night-lit orange glow-tube cluster!
		for si2: int in range(3):
			var sa2 := float(si2) * 2.1
			var sy2 := H * (0.18 + 0.12 * float(si2))
			_add_mushroom_umbrella(B_acc, Vector3(cos(sa2) * H * 0.14, sy2, sin(sa2) * H * 0.14), H * 0.14, H * 0.04, 1.0, Color.WHITE, 10)
		_add_mushroom_umbrella(B_glow, top_c + Vector3(0.0, H * 0.12, 0.0), H * 0.11, H * 0.08, 1.0, Color.WHITE, 10)

	# --------------------------------------------------------------------------
	# 2. SW LOWLANDS (Reddish / Multi-Branched / Ultra-Wide Sprawling Forest, `0` night glow)
	# --------------------------------------------------------------------------
	elif sp == "swl_sprawl_oak":
		bark_mat = mats["swl_furrow_oak"]
		leaf_mat = mats["swl_oak_leaf"]
		acc_mat = mats["swl_beard_moss"]
		var H := 19.0 * hm
		var fork_y := H * 0.21
		TbFlora._add_tube(
			B_bark,
			[Vector3(0.0, -0.40, 0.0), Vector3(0.0, fork_y * 0.48, 0.0), Vector3(0.0, fork_y, 0.0)],
			[H * 0.14, H * 0.105, H * 0.088],
			11, Color.WHITE, Color.WHITE, 7, 0.26, false
		)
		var n_boughs := 7 if is_vet else (6 if is_elder else (4 if st_idx >= 1 else 3))
		for bi: int in range(n_boughs):
			var ba := float(bi) / float(n_boughs) * TAU + rng.next() * 0.28
			var reach := H * (1.08 if is_vet else (0.94 if is_elder else 0.62))
			# Smooth 6-point sinuous live-oak vaulting limb: rises out of fork, sweeps wide, dips low toward grass, and lifts at outer crown!
			var b_pts: Array[Vector3] = []
			var b_rads: Array[float] = []
			for bk: int in range(6):
				var bu := float(bk) / 5.0
				var lat_sw := sin(bu * PI * 1.4 + float(bi)) * reach * 0.09
				var dir_x := cos(ba) * reach * bu - sin(ba) * lat_sw
				var dir_z := sin(ba) * reach * bu + cos(ba) * lat_sw
				var arch_y := fork_y + sin(bu * PI * 0.85) * H * 0.22 - sin(clampf((bu - 0.28) * 1.5, 0.0, 1.0) * PI) * H * 0.14 + bu * H * 0.34
				b_pts.append(Vector3(dir_x, maxf(0.45 * hm, arch_y), dir_z))
				b_rads.append(maxf(0.022, H * 0.054 * pow(1.0 - 0.72 * bu, 1.15)))
			TbFlora._add_tube(B_bark, b_pts, b_rads, 9, Color.WHITE, Color.WHITE, 0, 0.0, true)
			var mid_p := b_pts[3]
			var tip_p := b_pts[5]
			RsFlora._add_dome_leaf_cluster(B_leaf, mid_p + Vector3(0.0, H * 0.12, 0.0), H * 0.30, H * 0.17, Color.WHITE, bi * 7 + 1)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip_p + Vector3(0.0, H * 0.05, 0.0), H * 0.34, H * 0.18, Color.WHITE, bi * 11 + 3)
			# Forked secondary lateral sub-boughs for lush overarching live-oak avenue canopy!
			if st_idx >= 1:
				for s_sign: float in [-1.0, 1.0]:
					var s_ang := ba + s_sign * 0.52
					var s_org := b_pts[2 if s_sign < 0.0 else 3]
					var s_tip := s_org + Vector3(cos(s_ang) * reach * 0.36, H * 0.16, sin(s_ang) * reach * 0.36)
					TbFlora._add_tube(B_bark, [s_org, s_org.lerp(s_tip, 0.5) + Vector3(0.0, H * 0.04, 0.0), s_tip], [H * 0.028, H * 0.019, H * 0.011], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
					RsFlora._add_dome_leaf_cluster(B_leaf, s_tip, H * 0.27, H * 0.15, Color.WHITE, bi * 13 + int(s_sign + 2.0))
					if is_elder:
						RsFlora._add_hanging_curtain(B_acc, s_org + Vector3(0.0, 0.04, 0.0), H * 0.055, H * 0.16, s_ang, Color.WHITE)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.72, 0.0), H * 0.40, H * 0.22, Color.WHITE, 19)

	elif sp == "swl_crimson_ghost_parasol":
		# Vivid Royal-Poinciana / Crimson-Ghost sprawling red-lacquer & amber-barked tree with flat scarlet cloud-pad tiers!
		bark_mat = mats["swl_lacquer_red" if (st_idx % 2 == 0) else "swl_amber_bark"]
		leaf_mat = mats["swl_flame_scarlet"]
		acc_mat = mats["swl_crimson_crown"]
		var H := 16.5 * hm
		var fy := H * 0.28
		TbFlora._add_tube(
			B_bark,
			[Vector3(0.0, -0.32, 0.0), Vector3(H * 0.03, fy * 0.52, 0.0), Vector3(0.0, fy, 0.0)],
			[H * 0.088, H * 0.068, H * 0.056],
			9, Color.WHITE, Color.WHITE, 5, 0.18, false
		)
		var n_limbs := 6 if is_elder else 4
		for li2: int in range(n_limbs):
			var la2 := float(li2) / float(n_limbs) * TAU + 0.35
			var reach2 := H * (0.76 if is_elder else 0.54)
			var mid2 := Vector3(cos(la2) * reach2 * 0.52, fy + H * 0.24, sin(la2) * reach2 * 0.52)
			var tip2 := Vector3(cos(la2) * reach2, H * (0.68 + 0.09 * float(li2 % 3)), sin(la2) * reach2)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), mid2, tip2], [H * 0.040, H * 0.025, H * 0.012], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			# Wide horizontal flat-topped scarlet flame-parasol pads!
			RsFlora._add_dome_leaf_cluster(B_leaf, tip2, H * 0.34, H * 0.12, Color.WHITE, li2 * 7 + 2)
			RsFlora._add_dome_leaf_cluster(B_acc, mid2 + Vector3(0.0, H * 0.12, 0.0), H * 0.28, H * 0.11, Color.WHITE, li2 * 9 + 4)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.82, 0.0), H * 0.38, H * 0.13, Color.WHITE, 29)

	elif sp in ["swl_crimson_ghost_madrone", "swl_cork_oak_chaparral"]:
		# Crooked terracotta-red flayed-bark sprawling Madrone & Banyan/Pillar-Fig with vertical aerial prop-roots!
		var is_cork := (sp == "swl_cork_oak_chaparral")
		bark_mat = mats["swl_cork_oak" if is_cork else "swl_flay_madrone"]
		leaf_mat = mats["swl_chaparral_leaf" if is_cork else "swl_madrone_copper"]
		acc_mat = mats["swl_banyan_leaf"]
		var H := (12.0 if is_cork else 17.0) * hm
		var fy := H * 0.30
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.32, 0.0), Vector3(H * 0.05, fy * 0.52, -H * 0.02), Vector3(0.0, fy, 0.0)], [H * 0.082, H * 0.062, H * 0.048], 9, Color.WHITE, Color.WHITE, 5, 0.16, false)
		var n_mb := 5 if is_elder else 4
		for bi: int in range(n_mb):
			var ba := float(bi) / float(n_mb) * TAU + 0.45
			var reach_m := H * (0.68 if not is_cork else 0.48)
			var mid_m := Vector3(cos(ba) * reach_m * 0.54, fy + H * 0.20, sin(ba) * reach_m * 0.54)
			var tip_m := Vector3(cos(ba) * reach_m, H * (0.72 + 0.08 * float(bi % 2)), sin(ba) * reach_m)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), mid_m, tip_m], [H * 0.036, H * 0.024, H * 0.013], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			# Vertical banyan/pillar-fig prop roots dropping straight into the ground on mature/veteran madrones!
			if (not is_cork) and is_elder and (bi % 2 == 0):
				TbFlora._add_tube(B_bark, [mid_m, Vector3(mid_m.x, -0.35, mid_m.z)], [H * 0.016, H * 0.022], 6, Color.WHITE, Color.WHITE, 0, 0.0, false)
			RsFlora._add_dome_leaf_cluster(B_leaf if (bi % 2 == 0) else B_acc, tip_m, H * 0.29, H * 0.16, Color.WHITE, bi * 9)
			RsFlora._add_dome_leaf_cluster(B_leaf, mid_m + Vector3(0.0, H * 0.12, 0.0), H * 0.24, H * 0.14, Color.WHITE, bi * 5 + 3)

	elif sp == "swl_knee_spring_cypress":
		bark_mat = mats["swl_mottle_cypress"]
		leaf_mat = mats["swl_cypress_feather"]
		acc_mat = mats["swl_beard_moss"]
		var H := 25.0 * hm
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(8):
			var u := float(k) / 7.0
			var butt := 1.0 + 1.05 * pow(1.0 - u, 3.2)
			pts.append(Vector3(0.0, -0.35 + u * H * 0.90, 0.0))
			rads.append(maxf(0.04, H * 0.048 * (1.0 - 0.55 * u) * butt))
		TbFlora._add_tube(B_bark, pts, rads, 10, Color.WHITE, Color.WHITE, 7, 0.28, true)
		if is_elder:
			for ki: int in range(7):
				var ka := float(ki) / 7.0 * TAU + 0.4
				var kr := H * (0.11 + 0.04 * float(ki % 2))
				var kp := Vector3(cos(ka) * kr, -0.28, sin(ka) * kr)
				TbFlora._add_tube(B_bark, [kp, kp + Vector3(0.0, H * 0.08, 0.0)], [H * 0.024, H * 0.008], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
		for ti: int in range(7):
			var tu := float(ti) / 6.0
			var ty := H * (0.40 + 0.52 * tu)
			var ta := float(ti) * 1.55
			var arm := Vector3(cos(ta) * H * 0.24 * (1.12 - 0.48 * tu), ty, sin(ta) * H * 0.24 * (1.12 - 0.48 * tu))
			TbFlora._add_tube(B_bark, [Vector3(0.0, ty - H * 0.04, 0.0), arm], [H * 0.024, H * 0.010], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, arm, H * 0.24 * (1.12 - 0.35 * tu), H * 0.11, Color.WHITE, ti * 5)
			if is_elder and (ti % 2 == 0):
				RsFlora._add_hanging_curtain(B_acc, arm + Vector3(0.0, 0.04, 0.0), H * 0.05, H * 0.15, ta, Color.WHITE)

	elif sp == "swl_lantern_mangrove_canepalm":
		bark_mat = mats["swl_lacquer_red"]
		leaf_mat = mats["swl_palm_frond"]
		var H := 12.5 * hm
		var prop_y := H * 0.28
		TbFlora._add_tube(B_bark, [Vector3(0.0, prop_y * 0.5, 0.0), Vector3(0.0, H * 0.86, 0.0)], [H * 0.046, H * 0.028], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		for ri: int in range(5):
			var ra := float(ri) / 5.0 * TAU
			TbFlora._add_tube(B_bark, [Vector3(0.0, prop_y, 0.0), Vector3(cos(ra) * H * 0.15, prop_y * 0.52, sin(ra) * H * 0.15), Vector3(cos(ra) * H * 0.22, -0.32, sin(ra) * H * 0.22)], [H * 0.024, H * 0.020, H * 0.016], 6, Color.WHITE, Color.WHITE, 0, 0.0, false)
		var top_m := Vector3(0.0, H * 0.86, 0.0)
		for fi: int in range(11):
			var fa := float(fi) / 11.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_m, fa, 0.28 + 0.20 * float(fi % 3), H * 0.36, H * 0.095, 0.42, Color.WHITE)

	# --------------------------------------------------------------------------
	# 3. NW LOWLANDS (Tall / Blue / Lanky Ghost-Gum, Spire-Cypress & Fastigiate Guild)
	# --------------------------------------------------------------------------
	elif sp == "nwl_tower_ash_bluegum":
		# Stately silver-white & powder-blue Ghost-Gum / Blue-Gum (`36–46 m`), high vase forks & weeping seafoam-blue lance sprays!
		bark_mat = mats["nwl_ghost_bark" if (st_idx % 2 == 1) else "nwl_bluegum_bark"]
		leaf_mat = mats["nwl_bluegum_lance"]
		var H := 36.0 * hm
		var fy := H * 0.70
		TbFlora._add_tube(
			B_bark,
			[Vector3(0.0, -0.40, 0.0), Vector3(H * 0.012, fy * 0.48, 0.0), Vector3(0.0, fy, 0.0)],
			[H * 0.035, H * 0.024, H * 0.018],
			11, Color.WHITE, Color.WHITE, 5, 0.14, false
		)
		var n_forks := 6 if is_elder else 4
		for bi: int in range(n_forks):
			var ba := float(bi) / float(n_forks) * TAU + 0.25
			var spread := H * (0.14 + 0.04 * float(bi % 2))
			var mid_g := Vector3(cos(ba) * spread * 0.48, fy + (H - fy) * 0.48, sin(ba) * spread * 0.48)
			var tip_g := Vector3(cos(ba) * spread, H * (0.90 + 0.07 * float(bi % 3)), sin(ba) * spread)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), mid_g, tip_g], [H * 0.016, H * 0.011, H * 0.006], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_pendulous_lance_cluster(B_leaf, tip_g, H * 0.13, H * 0.12, Color.WHITE, bi * 7 + 3)
			RsFlora._add_pendulous_lance_cluster(B_leaf, mid_g + Vector3(0.0, H * 0.03, 0.0), H * 0.10, H * 0.10, Color.WHITE, bi * 11 + 5)
		RsFlora._add_pendulous_lance_cluster(B_leaf, Vector3(0.0, H * 0.98, 0.0), H * 0.14, H * 0.12, Color.WHITE, 31)

	elif sp == "nwl_blue_spire_cypress":
		# Razor-narrow fastigiate slate-blue-teal needle-cypress / spire-cedar (`28–36 m`, aspect ~7.5:1)!
		bark_mat = mats["nwl_bluegum_bark"]
		leaf_mat = mats["nwl_spire_needle"]
		var H := 29.0 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, H * 0.5, 0.0), Vector3(0.0, H * 0.97, 0.0)], [H * 0.028, H * 0.019, H * 0.006], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var n_tiers := 13 if is_elder else 9
		for ti: int in range(n_tiers):
			var tu := float(ti) / float(n_tiers - 1)
			var ty := H * (0.14 + 0.82 * tu)
			var env := sin(clampf(0.16 + tu * 0.82, 0.04, 0.98) * PI)
			var tr := H * 0.068 * env
			RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, ty, 0.0), maxf(0.18, tr * 1.15), H * 0.065, Color.WHITE, ti * 5 + 1)

	elif sp == "nwl_golden_fastigiate_ginkgo":
		# Tall, steep-limbed fastigiate golden-chartreuse ginkgo/poplar accent (`media_1796984247511_8a602449.jpg` right)!
		bark_mat = mats["nwl_silver_bark"]
		leaf_mat = mats["nwl_ginkgo_gold"]
		var H := 25.5 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, H * 0.55, 0.0), Vector3(0.0, H * 0.95, 0.0)], [H * 0.032, H * 0.022, H * 0.008], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var n_br := 8 if is_elder else 5
		for bi2: int in range(n_br):
			var bu2 := float(bi2) / float(n_br - 1)
			var by0 := H * (0.24 + 0.56 * bu2)
			var bang := float(bi2) * 2.15
			var rad_g := H * 0.11 * (1.05 - 0.55 * bu2)
			var btip2 := Vector3(cos(bang) * rad_g, by0 + H * 0.16, sin(bang) * rad_g)
			TbFlora._add_tube(B_bark, [Vector3(0.0, by0, 0.0), btip2], [H * 0.015, H * 0.007], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, btip2, H * 0.13 * (1.08 - 0.35 * bu2), H * 0.10, Color.WHITE, bi2 * 7)

	elif sp == "nwl_sky_bamboo_clump":
		bark_mat = mats["nwl_sky_culm"]
		leaf_mat = mats["nwl_sky_bamboo_leaf"]
		var H := 17.5 * hm
		var n_culms := 8 if is_elder else 5
		for ci: int in range(n_culms):
			var ca := float(ci) / float(n_culms) * TAU + 0.18
			var base_p := Vector3(cos(ca) * 0.42 * hm, -0.22, sin(ca) * 0.42 * hm)
			var mid_c := Vector3(cos(ca) * H * 0.06, H * 0.56, sin(ca) * H * 0.06)
			var tip_p := Vector3(cos(ca) * H * 0.16, H * (0.86 + 0.11 * float(ci % 3) * 0.5), sin(ca) * H * 0.16)
			TbFlora._add_tube(B_bark, [base_p, mid_c, tip_p], [H * 0.014, H * 0.011, H * 0.005], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_pendulous_lance_cluster(B_leaf, tip_p, H * 0.13, H * 0.11, Color.WHITE, ci * 5)
			RsFlora._add_dome_leaf_cluster(B_leaf, mid_c.lerp(tip_p, 0.55), H * 0.12, H * 0.08, Color.WHITE, ci * 9 + 1)

	elif sp == "nwl_glow_willow":
		bark_mat = mats["nwl_silver_bark"]
		leaf_mat = mats["nwl_willow_tress"]
		acc_mat = mats["nwl_glow_willow_violet"]
		var H := 16.0 * hm
		var fy := H * 0.48
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.32, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.048, H * 0.032], 9, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(6):
			var ba := float(bi) / 6.0 * TAU
			var tip := Vector3(cos(ba) * H * 0.25, H * (0.82 + 0.05 * float(bi % 2)), sin(ba) * H * 0.25)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), Vector3(cos(ba) * H * 0.14, fy + H * 0.22, sin(ba) * H * 0.14), tip], [H * 0.022, H * 0.015, H * 0.008], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_pendulous_lance_cluster(B_leaf, tip, H * 0.18, H * 0.20, Color.WHITE, bi * 3)
			RsFlora._add_hanging_curtain(B_acc, tip - Vector3(0.0, 0.08, 0.0), H * 0.09, H * 0.26, ba, Color.WHITE)

	elif sp == "nwl_ediacaran_sea_pen":
		# Upright lilac/cyan Ediacaran sea-pens + vivid cyan agave rosettes & feathery white Cortaderia plume-grasses!
		bark_mat = mats["nwl_paper_bark"]
		leaf_mat = mats["nwl_seapen_lilac"]
		acc_mat = mats["nwl_cyan_rosette"]
		acc2_mat = mats["nwl_plume_white"]
		var H := 2.9 * hm
		var n_pens := 5 if is_elder else 3
		for fi: int in range(n_pens):
			var fa := float(fi) / float(n_pens) * TAU
			var orig := Vector3(cos(fa) * 0.14, -0.1, sin(fa) * 0.14)
			TbFlora._add_tube(B_bark, [orig, orig + Vector3(cos(fa) * 0.12, H * 0.34, sin(fa) * 0.12)], [0.05 * hm + 0.018, 0.025 * hm + 0.01], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_vfolded_frond(B_leaf, orig + Vector3(0.0, H * 0.10, 0.0), fa, 1.12, H * 0.90, H * 0.32, 0.14, Color.WHITE)
		# Basal cyan rosette + tall white plume-grass blades!
		for ri2: int in range(8):
			var ra2 := float(ri2) / 8.0 * TAU + 0.2
			RsFlora._add_vfolded_frond(B_acc, Vector3(0.0, 0.02, 0.0), ra2, 0.48, H * 0.44, H * 0.15, 0.18, Color.WHITE)
		for pi2: int in range(4):
			var pa2 := float(pi2) / 4.0 * TAU + 0.45
			RsFlora._add_vfolded_frond(B_acc2, Vector3(cos(pa2) * 0.22, 0.02, sin(pa2) * 0.22), pa2, 1.24, H * 0.96, H * 0.20, 0.18, Color.WHITE)

	elif sp == "nwl_caranda_flood_palm":
		bark_mat = mats["nwl_paper_bark"]
		leaf_mat = mats["nwl_palm_frond"]
		var H := 18.0 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(H * 0.03, H * 0.48, 0.0), Vector3(H * 0.05, H * 0.90, 0.0)], [H * 0.034, H * 0.024, H * 0.019], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var top_p2 := Vector3(H * 0.05, H * 0.90, 0.0)
		for fi: int in range(14):
			var fa := float(fi) / 14.0 * TAU
			RsFlora._add_vfolded_frond(B_leaf, top_p2, fa, 0.20 + 0.24 * float(fi % 3), H * 0.27, H * 0.088, 0.38, Color.WHITE)

	# --------------------------------------------------------------------------
	# 4. N HIGHLANDS (Old-Growth Mostly-Earth Conifer/Broadleaf + Radial Green-Ribbed Trumpet Colonies)
	# --------------------------------------------------------------------------
	elif sp in ["nh_great_spruce_cedar", "nh_ember_giant_sequoia"]:
		var is_seq := (sp == "nh_ember_giant_sequoia")
		bark_mat = mats["nh_ember_sequoia" if is_seq else "nh_spruce_bark"]
		leaf_mat = mats["nh_cedar_spray" if is_seq else "nh_conifer_needle"]
		acc_mat = mats["nh_moss_drape"]
		var H := (32.0 if is_seq else 30.0) * hm
		var r_base := H * (0.068 if is_seq else 0.046) * (1.22 if is_vet else 1.0)
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.45, 0.0), Vector3(0.0, H * 0.45, 0.0), Vector3(0.0, H * 0.97, 0.0)], [r_base * 1.38, r_base * 0.62, r_base * 0.12], 10, Color.WHITE, Color.WHITE, 7, 0.24, true)
		var start_u := 0.36 if is_seq else 0.18
		var tiers := 11 if is_elder else 7
		for ti: int in range(tiers):
			var tu := float(ti) / float(tiers - 1)
			var ty := H * lerpf(start_u, 0.95, tu)
			var tr := H * (0.21 if is_seq else 0.24) * (1.10 - 0.72 * pow(tu, 0.92))
			var n_wh := 5 if ti < tiers - 2 else 4
			for bi: int in range(n_wh):
				var ba := float(bi) / float(n_wh) * TAU + float(ti) * 0.68
				var bmid := Vector3(cos(ba) * tr * 0.52, ty - tr * 0.08, sin(ba) * tr * 0.52)
				var btip := Vector3(cos(ba) * tr, ty - tr * 0.20, sin(ba) * tr)
				TbFlora._add_tube(B_bark, [Vector3(0.0, ty, 0.0), btip], [maxf(0.018, r_base * 0.26 * (1.0 - 0.6 * tu)), 0.012], 5, Color.WHITE, Color.WHITE, 0, 0.0, true)
				RsFlora._add_dome_leaf_cluster(B_leaf, bmid, tr * 0.58, H * 0.062, Color.WHITE, ti * 9 + bi)
				RsFlora._add_dome_leaf_cluster(B_leaf, btip, tr * 0.68, H * 0.068, Color.WHITE, ti * 7 + bi + 3)
				if is_vet and (ti % 3 == 0) and (bi % 2 == 0):
					RsFlora._add_hanging_curtain(B_acc, bmid, tr * 0.22, H * 0.11, ba, Color.WHITE)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.98, 0.0), H * 0.09, H * 0.09, Color.WHITE, 41)

	elif sp == "nh_hoh_moss_maple":
		bark_mat = mats["nh_maple_bark"]
		leaf_mat = mats["nh_maple_leaf"]
		acc_mat = mats["nh_moss_drape"]
		var H := 17.5 * hm
		var fy := H * 0.32
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.35, 0.0), Vector3(0.0, fy, 0.0)], [H * 0.072, H * 0.052], 9, Color.WHITE, Color.WHITE, 5, 0.16, false)
		var n_bm := 6 if is_elder else 4
		for bi: int in range(n_bm):
			var ba := float(bi) / float(n_bm) * TAU + 0.3
			var mid := Vector3(cos(ba) * H * 0.22, fy + H * 0.20, sin(ba) * H * 0.22)
			var tip := Vector3(cos(ba) * H * 0.40, H * (0.76 + 0.09 * float(bi % 3)), sin(ba) * H * 0.40)
			TbFlora._add_tube(B_bark, [Vector3(0.0, fy, 0.0), mid, tip], [H * 0.036, H * 0.023, H * 0.012], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, mid + Vector3(0.0, H * 0.10, 0.0), H * 0.24, H * 0.15, Color.WHITE, bi * 3 + 1)
			RsFlora._add_dome_leaf_cluster(B_leaf, tip, H * 0.28, H * 0.17, Color.WHITE, bi * 5)
			if is_elder:
				RsFlora._add_hanging_curtain(B_acc, mid, H * 0.10, H * 0.26, ba, Color.WHITE)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.88, 0.0), H * 0.30, H * 0.18, Color.WHITE, 23)

	elif sp == "nh_silver_birch_clump":
		bark_mat = mats["nh_birch_bark"]
		leaf_mat = mats["nh_birch_leaf"]
		var H := 19.5 * hm
		var n_st := 4 if is_elder else 2
		for si3: int in range(n_st):
			var sa3 := float(si3) / float(n_st) * TAU + 0.4
			var b0 := Vector3(cos(sa3) * 0.32 * hm, -0.30, sin(sa3) * 0.32 * hm)
			var lean_r := H * (0.10 + 0.05 * float(si3 % 2))
			var b_top := Vector3(cos(sa3) * lean_r, H * (0.86 + 0.08 * float(si3 % 2)), sin(sa3) * lean_r)
			TbFlora._add_tube(B_bark, [b0, b0.lerp(b_top, 0.5) + Vector3(0.0, H * 0.03, 0.0), b_top], [H * 0.028, H * 0.020, H * 0.008], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
			for ti3: int in range(3):
				var u3 := 0.56 + 0.22 * float(ti3)
				var cp := b0.lerp(b_top, u3)
				RsFlora._add_dome_leaf_cluster(B_leaf, cp, H * 0.19 * (1.1 - 0.2 * float(ti3)), H * 0.13, Color.WHITE, si3 * 7 + ti3)

	elif sp == "nh_great_trumpet_xeno":
		# Canonical Northern Highlands Radial Green-Ribbed Trumpet Tree (`media_1796984122443_0ad54a9d.jpg`)!
		bark_mat = mats["nh_trumpet_arm"]
		leaf_mat = mats["nh_trumpet_pleat"]
		acc_mat = mats["nh_trumpet_throat"]
		acc2_mat = mats["nh_trumpet_irid"]
		glow_mat = mats["nh_bell_amber" if (st_idx % 2 == 0) else "nh_pod_violet"]
		var H := 14.0 * hm
		var bole_h := H * 0.26
		TbFlora._add_tube(
			B_bark,
			[Vector3(0.0, -0.32, 0.0), Vector3(0.0, bole_h * 0.5, 0.0), Vector3(0.0, bole_h, 0.0)],
			[H * 0.11, H * 0.082, H * 0.068],
			9, Color.WHITE, Color.WHITE, 6, 0.22, false
		)
		var n_arms := 6 if is_vet else (5 if is_elder else (3 if st_idx == 2 else (2 if st_idx == 1 else 1)))
		for ai: int in range(n_arms):
			var aa := float(ai) / float(max(n_arms, 1)) * TAU + 0.38
			var reach_t := (H * (0.28 + 0.12 * float(ai % 3))) if n_arms > 1 else (H * 0.06)
			var top_y := H * (0.76 + 0.14 * float(ai % 3) * 0.5)
			var fun_r := H * (0.25 if n_arms > 1 else 0.30) * (0.90 + 0.12 * float(ai % 2))
			var fun_d := fun_r * 0.32
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(7):
				var u := float(k) / 6.0
				var rw := sin(u * PI * 0.58) * reach_t
				var ang_w := aa + sin(u * PI) * 0.32
				pts.append(Vector3(cos(ang_w) * rw, bole_h * 0.75 + u * (top_y - bole_h * 0.75), sin(ang_w) * rw))
				var base_r_arm := maxf(0.032, H * 0.036 * (1.08 - 0.30 * u))
				if k == 6:
					base_r_arm = maxf(base_r_arm, fun_r * 0.21)
				elif k == 5:
					base_r_arm = maxf(base_r_arm, fun_r * 0.13)
				rads.append(base_r_arm)
			TbFlora._add_tube(B_bark, pts, rads, 10, Color.WHITE, Color.WHITE, 6, 0.14, false)
			var mouth := pts[pts.size() - 1] - Vector3(0.0, fun_d * 0.12, 0.0)
			var tilt_ax := Vector3(-sin(aa), 0.0, cos(aa))
			var tilt_a := 0.10 if n_arms > 1 else 0.03
			_add_ribbed_trumpet_funnel(B_leaf, B_acc, B_acc2, mouth, fun_r, fun_d, tilt_ax, tilt_a)
			# Night-coupled delicate teardrop amber bell-bulbs / violet lantern-pods suspended on slender pedicels under the funnel ribs (`0` gap!)
			if st_idx >= 2:
				var xform_g := Basis(tilt_ax.normalized(), tilt_a) if tilt_a > 0.001 else Basis.IDENTITY
				var n_bells := 4 if is_elder else 3
				for bi_g: int in range(n_bells):
					var bang_g := float(bi_g) / float(n_bells) * TAU + aa
					var attach_local := Vector3(cos(bang_g) * fun_r * 0.52, fun_d * pow(0.52, 1.28) + 0.03, sin(bang_g) * fun_r * 0.52)
					var attach_w := mouth + xform_g * attach_local
					var pod_r := clampf(fun_r * 0.062, 0.11, 0.22)
					var pod_h := pod_r * 2.1
					TbFlora._add_tube(B_bark, [attach_w, attach_w - Vector3(0.0, pod_h * 0.55, 0.0)], [0.022, 0.015], 5, Color.WHITE, Color.WHITE, 0, 0.0, false)
					var pod_top := attach_w - Vector3(0.0, pod_h * 0.45, 0.0)
					TbFlora._add_tube(
						B_glow,
						[pod_top, pod_top - Vector3(0.0, pod_h * 0.36, 0.0), pod_top - Vector3(0.0, pod_h * 0.78, 0.0), pod_top - Vector3(0.0, pod_h, 0.0)],
						[pod_r * 0.28, pod_r * 0.96, pod_r * 0.78, pod_r * 0.14],
						8, Color.WHITE, Color.WHITE, 0, 0.0, true
					)

	elif sp == "nh_sword_lace_fern_colony":
		bark_mat = mats["nh_spruce_bark"]
		leaf_mat = mats["nh_fern_frond"]
		var R := 1.85 * hm + 0.25
		# Mossy nurse-log chunk + lush 14-frond arching sword & lace fern rosette!
		if is_elder:
			TbFlora._add_tube(B_bark, [Vector3(-R * 0.65, 0.12, -0.25), Vector3(R * 0.65, 0.08, 0.22)], [0.22 * hm, 0.17 * hm], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var n_fr := 14 if is_elder else 9
		for fi2: int in range(n_fr):
			var fa2 := float(fi2) / float(n_fr) * TAU + 0.15
			var pitch_f := 0.30 + 0.28 * float(fi2 % 3)
			RsFlora._add_vfolded_frond(B_leaf, Vector3(0.0, 0.06, 0.0), fa2, pitch_f, R * (0.85 + 0.22 * float(fi2 % 2)), R * 0.28, 0.34, Color.WHITE)

	elif sp == "nh_bog_krummholz_cottongrass":
		bark_mat = mats["nh_whitebark"]
		leaf_mat = mats["nh_larch_gold"]
		acc_mat = mats["nh_cottongrass"]
		var H := 4.8 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.2, 0.0), Vector3(H * 0.18, H * 0.45, 0.0), Vector3(H * 0.38, H * 0.78, H * 0.08)], [H * 0.065, H * 0.042, H * 0.018], 7, Color.WHITE, Color.WHITE, 0, 0.0, true)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(H * 0.26, H * 0.56, 0.0), H * 0.28, H * 0.16, Color.WHITE, 7)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(H * 0.42, H * 0.80, H * 0.08), H * 0.24, H * 0.14, Color.WHITE, 13)
		for ci: int in range(5):
			var ca := float(ci) / 5.0 * TAU
			RsFlora._add_vfolded_frond(B_acc, Vector3(cos(ca) * 0.35, 0.0, sin(ca) * 0.35), ca, 0.85, H * 0.24, H * 0.09, 0.2, Color.WHITE)

	# --------------------------------------------------------------------------
	# 5. S HIGHLANDS (100% Right-Handed `+1` Spiral Cloud-Forest & Alpine Guild, `0` night glow!)
	# --------------------------------------------------------------------------
	elif sp == "sh_volute_crozier_tree":
		# Hero Right-Handed Volute / Fiddlehead Crozier Cloud-Forest Tree (`media_1796984386817_0f6489b6.jpg`)!
		bark_mat = mats["sh_volute_dark_bark"]
		leaf_mat = mats["sh_crozier_pinna"]
		acc_mat = mats["sh_volute_scroll"]
		var H := 14.5 * hm
		var fy := H * 0.38
		# Right-handed (+1) gently twisting dark ribbed trunk
		var t_pts: Array[Vector3] = []
		var t_rads: Array[float] = []
		for tk: int in range(7):
			var tu := float(tk) / 6.0
			var tang := tu * 0.85 * TAU
			t_pts.append(Vector3(cos(tang) * H * 0.025 * tu, -0.30 + tu * fy, sin(tang) * H * 0.025 * tu))
			t_rads.append(maxf(0.035, H * 0.064 * (1.12 - 0.38 * tu)))
		TbFlora._add_tube(B_bark, t_pts, t_rads, 9, Color.WHITE, Color.WHITE, 5, 0.14, false)
		var fork_top := t_pts[t_pts.size() - 1]
		var n_arms := 6 if is_vet else (5 if is_elder else (3 if st_idx >= 1 else 2))
		for ai2: int in range(n_arms):
			var aa2 := float(ai2) / float(n_arms) * TAU + 0.32
			var reach_c := H * (0.34 + 0.08 * float(ai2 % 2))
			var mid_c := fork_top + Vector3(cos(aa2) * reach_c * 0.55, H * 0.22, sin(aa2) * reach_c * 0.55)
			var arm_end := fork_top + Vector3(cos(aa2) * reach_c, H * (0.36 + 0.08 * float(ai2 % 3)), sin(aa2) * reach_c)
			TbFlora._add_tube(B_bark, [fork_top, mid_c, arm_end], [H * 0.040, H * 0.028, H * 0.020], 7, Color.WHITE, Color.WHITE, 0, 0.0, false)
			_add_spiral_fiddlehead_crozier(B_bark, B_leaf, arm_end, Vector2(cos(aa2), sin(aa2)), H * 0.14, H * 0.019)
			RsFlora._add_dome_leaf_cluster(B_acc, mid_c + Vector3(0.0, H * 0.05, 0.0), H * 0.17, H * 0.11, Color.WHITE, ai2 * 7)
			if is_elder and (ai2 % 2 == 0):
				var sub_a := aa2 + 0.62 # right-handed (+1) lateral offshoot!
				var sub_end := mid_c + Vector3(cos(sub_a) * reach_c * 0.48, H * 0.16, sin(sub_a) * reach_c * 0.48)
				TbFlora._add_tube(B_bark, [mid_c, sub_end], [H * 0.022, H * 0.015], 6, Color.WHITE, Color.WHITE, 0, 0.0, false)
				_add_spiral_fiddlehead_crozier(B_bark, B_leaf, sub_end, Vector2(cos(sub_a), sin(sub_a)), H * 0.10, H * 0.014)

	elif sp == "sh_spiral_trumpet_tree":
		# Cluster of long helically fluted white-to-ice-cyan Spiral Calla Trumpets (`media_1796984386817_0f6489b6.jpg`)!
		bark_mat = mats["sh_volute_dark_bark"]
		leaf_mat = mats["sh_spiral_bell_white"]
		acc_mat = mats["sh_crozier_pinna"]
		var H := 8.8 * hm
		var n_stems := 7 if is_vet else (5 if is_elder else (3 if st_idx >= 1 else 2))
		for si4: int in range(n_stems):
			var sa4 := float(si4) * 2.39996 # right-handed (+137.5 deg) stem phyllotaxis!
			var h_s := H * (0.72 + 0.28 * float((si4 + 1) % 3) * 0.5)
			var spread_s := H * (0.14 + 0.08 * float(si4) / float(max(n_stems, 1)))
			var s_pts: Array[Vector3] = []
			var s_rads: Array[float] = []
			for sk: int in range(7):
				var su := float(sk) / 6.0
				var hel_a := sa4 + su * 0.65 * TAU # right-handed (+1) climbing helix!
				var sr := spread_s * pow(su, 1.15)
				s_pts.append(Vector3(cos(hel_a) * sr, -0.22 + su * h_s * 0.72, sin(hel_a) * sr))
				s_rads.append(maxf(0.018, H * 0.022 * (1.15 - 0.45 * su)))
			TbFlora._add_tube(B_bark, s_pts, s_rads, 7, Color.WHITE, Color.WHITE, 0, 0.0, false)
			var bell_base := s_pts[s_pts.size() - 1]
			var bell_dir := (s_pts[6] - s_pts[4]).normalized()
			_add_helical_fluted_trumpet_bell(B_leaf, bell_base, bell_dir, h_s * 0.32, h_s * 0.13)
			RsFlora._add_vfolded_frond(B_acc, s_pts[2], sa4, 0.45, H * 0.24, H * 0.09, 0.28, Color.WHITE)

	elif sp == "sh_spiral_frill_xeno":
		bark_mat = mats["sh_wrung_xeno"]
		leaf_mat = mats["sh_frill_irid"]
		var H := 15.5 * hm
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.25, 0.0), Vector3(0.0, H * 0.5, 0.0), Vector3(0.0, H, 0.0)], [H * 0.064, H * 0.046, H * 0.018], 9, Color.WHITE, Color.WHITE, 6, 0.18, true)
		var n_fins := 26 if is_elder else 15
		for fi: int in range(n_fins):
			var fu := float(fi) / float(n_fins - 1)
			var fy := H * (0.14 + 0.82 * fu)
			var fang := float(fi) * 2.39996 # +137.508 deg right-handed phyllotaxis!
			var flen := H * 0.25 * sin(clampf(0.16 + fu * 0.80, 0.04, 0.98) * PI)
			RsFlora._add_vfolded_frond(B_leaf, Vector3(0.0, fy, 0.0), fang, 0.20, flen, flen * 0.46, 0.16, Color.WHITE)

	elif sp == "sh_volute_groundsel":
		bark_mat = mats["sh_skirt_groundsel"]
		leaf_mat = mats["sh_volute_scroll"]
		acc_mat = mats["sh_groundsel_rosette"]
		var H := 8.4 * hm
		var n_br := 4 if is_vet else (3 if is_elder else 1)
		TbFlora._add_tube(B_bark, [Vector3(0.0, -0.24, 0.0), Vector3(0.0, H * 0.50, 0.0)], [H * 0.088, H * 0.068], 9, Color.WHITE, Color.WHITE, 0, 0.0, false)
		for bi: int in range(n_br):
			var ba := float(bi) / float(n_br) * TAU + 0.3
			var r_off := (H * 0.20) if n_br > 1 else 0.0
			var head := Vector3(cos(ba) * r_off, H * (0.86 + 0.07 * float(bi % 2)), sin(ba) * r_off)
			if n_br > 1:
				TbFlora._add_tube(B_bark, [Vector3(0.0, H * 0.46, 0.0), head], [H * 0.056, H * 0.044], 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
			for ri: int in range(16):
				var ra := float(ri) * 2.39996
				var ru := float(ri) / 16.0
				RsFlora._add_vfolded_frond(B_leaf if (ri % 2 == 0) else B_acc, head, ra, 0.18 + 0.52 * ru, H * 0.25 * (1.12 - 0.36 * ru), H * 0.095, 0.30, Color.WHITE)

	elif sp == "sh_rope_pine_helix_fir":
		# Full-crowned, dense right-handed (+1) 3-strand Rope-Pine & Helix-Fir (replaces sparse 4-twig poles!)
		bark_mat = mats["sh_rope_bark"]
		leaf_mat = mats["sh_pine_needle" if (st_idx % 2 == 0) else "sh_fir_needle"]
		var H := 22.0 * hm
		var n_strands := 3 if is_elder else 2
		for si: int in range(n_strands):
			var ph := float(si) / float(n_strands) * TAU
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			for k: int in range(10):
				var u := float(k) / 9.0
				var ang := ph + u * 1.85 * TAU # right-handed (+theta with +y)
				var rr := H * 0.022 * (1.0 - 0.65 * u)
				pts.append(Vector3(cos(ang) * rr, -0.32 + u * H * 0.96, sin(ang) * rr))
				rads.append(maxf(0.025, H * 0.034 * (1.18 - 0.74 * u)))
			TbFlora._add_tube(B_bark, pts, rads, 8, Color.WHITE, Color.WHITE, 0, 0.0, true)
		var steps := 20 if is_elder else 13
		for ki: int in range(steps):
			var ku := float(ki) / float(steps - 1)
			var ky := H * (0.18 + 0.78 * ku)
			var kang := float(ki) * 1.08 # right-handed (+1) continuous climbing spiral!
			var kr := H * 0.23 * (1.12 - 0.72 * pow(ku, 0.9))
			var bmid2 := Vector3(cos(kang - 0.22) * kr * 0.52, ky - kr * 0.05, sin(kang - 0.22) * kr * 0.52)
			var btip := Vector3(cos(kang) * kr, ky - kr * 0.14, sin(kang) * kr)
			TbFlora._add_tube(B_bark, [Vector3(0.0, ky, 0.0), bmid2, btip], [H * 0.020, H * 0.013, H * 0.008], 6, Color.WHITE, Color.WHITE, 0, 0.0, true)
			RsFlora._add_dome_leaf_cluster(B_leaf, bmid2, kr * 0.62, H * 0.068, Color.WHITE, ki * 5 + 1)
			RsFlora._add_dome_leaf_cluster(B_leaf, btip, kr * 0.74, H * 0.072, Color.WHITE, ki * 3)
		RsFlora._add_dome_leaf_cluster(B_leaf, Vector3(0.0, H * 0.98, 0.0), H * 0.08, H * 0.08, Color.WHITE, 37)

	else: # `sh_helix_poplar_cushion` — 5-Rank Right-Handed Fibonacci Spiral Aloe (`Aloe polyphylla`) + Alpine Flower Cushion!
		bark_mat = mats["sh_poplar_bark"]
		leaf_mat = mats["sh_cushion_dome"]
		acc_mat = mats["sh_crozier_pinna"]
		acc2_mat = mats["sh_apricot_blossom"]
		var R := 1.15 * hm + 0.24
		_add_mushroom_umbrella(B_leaf, Vector3(0.0, 0.02, 0.0), R, R * 0.44, 1.0, Color.WHITE, 15)
		# 5-rank right-handed (+1) spiral aloe rosette (`20` spiraled succulent leaves in 5 parastichy arms!)
		for arm_i: int in range(5):
			for rk_i: int in range(4):
				var u_a := float(rk_i) / 3.0
				var ang_a := float(arm_i) / 5.0 * TAU + u_a * 0.72 # right-handed (+theta outward!)
				var org_a := Vector3(cos(ang_a) * R * 0.18 * u_a, R * 0.34 * (1.0 - 0.45 * u_a), sin(ang_a) * R * 0.18 * u_a)
				RsFlora._add_vfolded_frond(B_acc, org_a, ang_a, 0.68 - 0.42 * u_a, R * (0.42 + 0.34 * u_a), R * 0.22, 0.16, Color.WHITE)
		for fi: int in range(6):
			var fu := float(fi + 1) / 7.0
			var fa := float(fi) * 2.39996
			var fp := Vector3(cos(fa) * R * 0.62 * fu, R * 0.38 * (1.0 - fu * fu * 0.5), sin(fa) * R * 0.62 * fu)
			RsFlora._add_dome_leaf_cluster(B_acc2, fp, R * 0.18, R * 0.12, Color.WHITE, fi)

	_commit_buf(am, B_bark, bark_mat)
	_commit_buf(am, B_leaf, leaf_mat)
	_commit_buf(am, B_acc, acc_mat)
	_commit_buf(am, B_acc2, acc2_mat)
	_commit_buf(am, B_glow, glow_mat)
	return am
