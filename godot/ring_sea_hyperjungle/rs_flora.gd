extends RefCounted
## MAV'S-REFUGE-STANDARD 5-STAGE (`seedling`..`veteran`) 1K-PBR HYPERJUNGLE, KARST, THRONE,
## RING SEA ISLES & GEOTHERMAL GEYSER FLORA (`godot/ring_sea_hyperjungle/rs_flora.gd`).
##
## Authors 30 distinct botanical & xeno-geothermal species across all 5 canonical growth stages
## (`seedling`, `sapling`, `juvenile`, `mature`, `veteran` = 150 multi-surface 1K-PBR prototypes):
##   - Climax Hyperjungle Emergent & Sub-Canopy Guild (`hj_ironbark`, `hj_ghostwood`, `hj_prism_gum`,
##     `hj_gate_baobab`, `hj_cathedral_comb_fig`, `hj_strangler_banyan`, `hj_candelabra_cecropia`,
##     `hj_vfolded_palm_fern`, `hj_travellers_fan_banana`, `hj_scarlet_bromeliad`,
##     `hj_nurse_log_glowfungi`, `hj_sky_pitcher_carrion_arum`)
##   - Northern Hyperjungle & Screamer Frontier (`nhj_bone_giant_widowhair`, `nhj_howl_bamboo`,
##     `nhj_watcher_handflower`, `nhj_blind_grass_ghostpipe`)
##   - Karst Guilin, NW Bay & SW Bay (`kg_camphor_osmanthus`, `kg_sacred_lotus_rice`,
##     `nw_spinewand_pachypodium`, `sw_giant_captree_parasol`, `sw_weeping_wisp_coral`)
##   - Throne Vertical Transect & Ring Sea Isles (`th_ranj_spice_tree`, `th_pink_veil_tree`,
##     `th_pagoda_lacefan_xeno`, `ri_coconut_pandanus`, `ri_breadfruit_clove_coral`)
##   - Geyser Geothermal & Altiplano Guild (`gy_still_tree_black_sail`, `gy_opaline_glass_cane`,
##     `gy_bobby_sock_lodgepole`, `gy_puna_yareta_ichu`).

const KRand := preload("res://tests/rand/krand.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]

const ALL_SPECIES := [
	"hj_ironbark",
	"hj_ghostwood",
	"hj_prism_gum",
	"hj_gate_baobab",
	"hj_cathedral_comb_fig",
	"hj_strangler_banyan",
	"hj_candelabra_cecropia",
	"hj_vfolded_palm_fern",
	"hj_travellers_fan_banana",
	"hj_scarlet_bromeliad",
	"hj_nurse_log_glowfungi",
	"hj_sky_pitcher_carrion_arum",
	"nhj_bone_giant_widowhair",
	"nhj_howl_bamboo",
	"nhj_watcher_handflower",
	"nhj_blind_grass_ghostpipe",
	"kg_camphor_osmanthus",
	"kg_sacred_lotus_rice",
	"nw_spinewand_pachypodium",
	"sw_giant_captree_parasol",
	"sw_weeping_wisp_coral",
	"th_ranj_spice_tree",
	"th_pink_veil_tree",
	"th_pagoda_lacefan_xeno",
	"ri_coconut_pandanus",
	"ri_breadfruit_clove_coral",
	"gy_still_tree_black_sail",
	"gy_opaline_glass_cane",
	"gy_bobby_sock_lodgepole",
	"gy_puna_yareta_ichu",
]

const STAGE_HEIGHT_MULT := {
	"seedling": 0.14,
	"sapling": 0.30,
	"juvenile": 0.54,
	"mature": 0.84,
	"veteran": 1.15,
}


static func build_all_prototypes(protos: Dictionary, mats: Dictionary, allow_lplant: bool = true) -> void:
	protos.clear()
	for sp: String in ALL_SPECIES:
		var stage_map: Dictionary = {}
		for st_idx: int in STAGES.size():
			var st_name: String = STAGES[st_idx]
			stage_map[st_name] = _build_species_stage_mesh(sp, st_name, st_idx, mats)
		protos[sp] = stage_map
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("rs")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, KLPlantSwap.keys_for(lp_keys, "rs."), "rs", 7)


# ==============================================================================
# GEOMETRY HELPERS (3D Crossed-Rosette Dome Foliage, V-Folded Fronds, Hang Cards)
# ==============================================================================

static func _add_dome_leaf_cluster(B: Dictionary, center: Vector3, rxz: float, ry: float, col: Color, seed_i: int) -> void:
	## Mav's-Refuge 3-tier non-plastic 3D leaf spray rosette (`5` pitched cards with outward dome normals -> zero flat X-cross look!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var n_cards := 5
	for ci: int in n_cards:
		var ang := float(ci) / float(n_cards) * TAU + float(seed_i % 13) * 0.41
		var pitch := 0.36 + 0.16 * float(ci % 3)
		var dir := Vector3(cos(ang), pitch, sin(ang)).normalized()
		var side := Vector3(-sin(ang), 0.0, cos(ang))
		var up_c := side.cross(dir).normalized()
		var c_off := center + Vector3(cos(ang) * rxz * 0.18, (float(ci % 3) - 1.0) * ry * 0.22, sin(ang) * rxz * 0.18)
		var hw := rxz * 0.78
		var hl := rxz * 0.84
		var p0 := c_off - side * hw - dir * (hl * 0.32)
		var p1 := c_off + side * hw - dir * (hl * 0.32)
		var p2 := c_off + side * (hw * 0.86) + dir * (hl * 0.88) - Vector3(0.0, ry * 0.18, 0.0)
		var p3 := c_off - side * (hw * 0.86) + dir * (hl * 0.88) - Vector3(0.0, ry * 0.18, 0.0)
		var base := V.size()
		var n0 := (up_c + Vector3.UP * 0.65).normalized()
		var n2 := (up_c + dir * 0.45 + Vector3.UP * 0.35).normalized()
		V.append_array([p0, p1, p2, p3])
		N.append_array([n0, n0, n2, n2])
		UV0.append_array([Vector2(0.04, 0.94), Vector2(0.96, 0.94), Vector2(0.96, 0.06), Vector2(0.04, 0.06)])
		var c_sh := col * (0.86 + 0.18 * float(ci % 3) * 0.5)
		C.append_array([c_sh * 0.85, c_sh * 0.85, c_sh, c_sh])
		IDX.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


static func _add_pendulous_lance_cluster(B: Dictionary, center: Vector3, rxz: float, ry: float, col: Color, seed_i: int) -> void:
	## Gravity-draped pendulous eucalyptus lance-leaf sprays (`HJ Prism Gum`):
	## Top attachment (`p0, p1`) sits along the upper bough crown while outer lance tips (`p2, p3`) hang naturally
	## outward-and-DOWNWARD (`0` upside-down upward-clawing leaf cards!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var n_cards := 10
	for ci: int in n_cards:
		var ang := float(ci) / float(n_cards) * TAU + float(seed_i % 13) * 0.47
		var rad_dir := Vector3(cos(ang), 0.0, sin(ang))
		var side := Vector3(-sin(ang), 0.0, cos(ang))
		var tier_y := (1.0 - float(ci % 3) * 0.42) * ry * 0.36
		var top_c := center + rad_dir * (rxz * (0.24 + 0.18 * float(ci % 2))) + Vector3(0.0, tier_y, 0.0)
		var hw := rxz * 0.54
		var drop_h := ry * (1.18 + 0.16 * float(ci % 3))
		var flare_r := rxz * 0.38
		var p0 := top_c - side * hw
		var p1 := top_c + side * hw
		var p2 := top_c + side * (hw * 0.92) + rad_dir * flare_r - Vector3(0.0, drop_h, 0.0)
		var p3 := top_c - side * (hw * 0.92) + rad_dir * flare_r - Vector3(0.0, drop_h, 0.0)
		var base := V.size()
		var n_out := (rad_dir * 0.72 + Vector3.UP * 0.69).normalized()
		V.append_array([p0, p1, p2, p3])
		N.append_array([Vector3.UP, Vector3.UP, n_out, n_out])
		# `leaf2` has `anchor: "top"` (`flip_v = true` in shader), so `UV.y = 0.96` maps to `v = 0.04` (petiole stem at top)
		# and `UV.y = 0.04` maps to `v = 0.96` (pendulous leaf tips hanging down at `p2, p3`)!
		UV0.append_array([Vector2(0.04, 0.96), Vector2(0.96, 0.96), Vector2(0.96, 0.04), Vector2(0.04, 0.04)])
		var c_sh := col * (0.88 + 0.16 * float(ci % 3) * 0.5)
		C.append_array([c_sh * 0.86, c_sh * 0.86, c_sh, c_sh])
		IDX.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


static func _add_vfolded_frond(B: Dictionary, origin: Vector3, yaw: float, pitch: float, len_m: float, wid_m: float, droop: float, col: Color) -> void:
	## True 3D V-folded pinnate palm/fern/banana frond (`2` longitudinal dihedral wing strips along an arching midrib -> never a flat ribbon!).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var fwd := Vector3(cos(yaw) * cos(pitch), sin(pitch), sin(yaw) * cos(pitch)).normalized()
	var side := Vector3(-sin(yaw), 0.0, cos(yaw))
	var segs := 5
	var spine: Array[Vector3] = []
	for s: int in range(segs + 1):
		var u := float(s) / float(segs)
		var p := origin + fwd * (u * len_m) - Vector3(0.0, u * u * droop * len_m, 0.0)
		spine.append(p)
	for wing: float in [-1.0, 1.0]:
		var base := V.size()
		for s2: int in range(segs + 1):
			var u2 := float(s2) / float(segs)
			var env := sin(clampf(0.12 + u2 * 0.86, 0.02, 0.99) * PI)
			var w_here := wid_m * env * 0.5
			var v_lift := w_here * 0.28 # 3D V-trough dihedral!
			var p_mid := spine[s2]
			var p_out := p_mid + side * (wing * w_here) + Vector3(0.0, v_lift, 0.0)
			var nrm := (Vector3.UP + side * (wing * 0.32)).normalized()
			V.append_array([p_mid, p_out])
			N.append_array([Vector3.UP, nrm])
			UV0.append_array([Vector2(0.5, 1.0 - u2), Vector2(0.5 + wing * 0.48, 1.0 - u2)])
			var c_u := col.lerp(col * 1.16, u2)
			C.append_array([c_u * 0.88, c_u])
		for s3: int in segs:
			var a := base + s3 * 2
			if wing > 0.0:
				IDX.append_array([a, a + 1, a + 2, a + 2, a + 1, a + 3])
			else:
				IDX.append_array([a, a + 2, a + 1, a + 2, a + 3, a + 1])


static func _add_hanging_curtain(B: Dictionary, top_pt: Vector3, wid_m: float, len_m: float, yaw: float, col: Color) -> void:
	## Crossed 2-plane hanging raceme / widow's-hair / liana / weeping-wisp curtain (`UV.y = 1` at attachment -> `0` at swaying tip).
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	for k: int in range(2):
		var a := yaw + float(k) * PI * 0.5
		var side := Vector3(cos(a), 0.0, sin(a)) * (wid_m * 0.5)
		var nrm := Vector3(-sin(a), 0.15, cos(a)).normalized()
		var base := V.size()
		V.append_array([
			top_pt - side,
			top_pt + side,
			top_pt + side - Vector3(0.0, len_m, 0.0),
			top_pt - side - Vector3(0.0, len_m, 0.0),
		])
		N.append_array([nrm, nrm, nrm, nrm])
		UV0.append_array([Vector2(0.05, 0.96), Vector2(0.95, 0.96), Vector2(0.95, 0.04), Vector2(0.05, 0.04)])
		C.append_array([col * 0.9, col * 0.9, col, col])
		IDX.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


# ==============================================================================
# SPECIES x 5-STAGE MESH GENERATOR
# ==============================================================================

static func _build_species_stage_mesh(sp: String, stage: String, st_idx: int, mats: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var rng := KRand.Stream.new(((sp + ":" + stage).hash() & 0x7FFFFFFF) + 1701)
	var is_young := st_idx <= 1 # seedling, sapling
	var is_elder := st_idx >= 3 # mature, veteran
	var is_vet := st_idx == 4
	var hm: float = float(STAGE_HEIGHT_MULT[stage])

	# --------------------------------------------------------------------------
	# GROUP A: MAV'S-REFUGE EMERGENT & SUB-CANOPY HYPERTREES
	# --------------------------------------------------------------------------
	if sp in ["hj_ironbark", "hj_ghostwood", "hj_prism_gum", "hj_gate_baobab", "hj_cathedral_comb_fig", "hj_strangler_banyan", "th_ranj_spice_tree", "th_pink_veil_tree", "kg_camphor_osmanthus", "ri_breadfruit_clove_coral"]:
		var B_bark := TbFlora._new_buf()
		var B_leaf := TbFlora._new_buf()
		var B_acc := TbFlora._new_buf()

		var base_h := 28.0
		var bark_mat: Material = mats["bark_ironbark"]
		var leaf_mat: Material = mats["foliage_ironbark"]
		var acc_mat: Material = null
		var flute_n := 6
		var flute_a := 0.22
		var bottle_k := 0.0
		var bough_up := 0.22

		match sp:
			"hj_ironbark":
				base_h = 34.0; bark_mat = mats["bark_ironbark"]; leaf_mat = mats["foliage_ironbark"]; bough_up = 0.14
			"hj_ghostwood":
				base_h = 33.0; bark_mat = mats["bark_ghostwood"]; leaf_mat = mats["foliage_ghostwood"]; acc_mat = mats["foliage_raceme"]; bough_up = 0.34
			"hj_prism_gum":
				base_h = 35.0; bark_mat = mats["bark_prismgum"]; leaf_mat = mats["foliage_prismgum"]; bough_up = 0.24
			"hj_gate_baobab":
				base_h = 27.0; bark_mat = mats["bark_baobab"]; leaf_mat = mats["foliage_baobab"]; acc_mat = mats["baobab_pod"]; bottle_k = 0.55; flute_a = 0.10; bough_up = 0.16
			"hj_cathedral_comb_fig":
				base_h = 36.0; bark_mat = mats["bark_banyan"]; leaf_mat = mats["foliage_mahogany"]; acc_mat = mats["baobab_pod"]; flute_n = 8; flute_a = 0.30
			"hj_strangler_banyan":
				base_h = 24.0; bark_mat = mats["bark_banyan"]; leaf_mat = mats["foliage_mahogany"]; flute_n = 7; flute_a = 0.26; bough_up = 0.16
			"th_ranj_spice_tree":
				base_h = 19.0; bark_mat = mats["bark_ranj"]; leaf_mat = mats["foliage_mahogany"]; acc_mat = mats["baobab_pod"]; flute_a = 0.14
			"th_pink_veil_tree":
				base_h = 16.5; bark_mat = mats["bark_banyan"]; leaf_mat = mats["foliage_pink_veil"]; acc_mat = mats["foliage_raceme"]; bough_up = 0.18
			"kg_camphor_osmanthus":
				base_h = 17.5; bark_mat = mats["bark_banyan"]; leaf_mat = mats["foliage_osmanthus"]; flute_a = 0.15
			"ri_breadfruit_clove_coral":
				base_h = 18.0; bark_mat = mats["bark_mahogany"]; leaf_mat = mats["foliage_cecropia"]; flute_a = 0.12

		var H := base_h * hm
		var r0 := H * (0.085 if bottle_k > 0.1 else 0.052) * (1.22 if is_vet else 1.0)
		var fork_y := H * (0.48 if sp in ["hj_strangler_banyan", "kg_camphor_osmanthus"] else 0.58)
		var lean_x := rng.range_f(-0.04, 0.04) * H
		var lean_z := rng.range_f(-0.04, 0.04) * H

		# Trunk with buttress flare (or Baobab bottle swell)
		var t_pts: Array[Vector3] = []
		var t_rads: Array[float] = []
		for ti: int in range(8):
			var u := float(ti) / 7.0
			var y := -0.35 + u * (fork_y + 0.35)
			var butt := (1.0 + 0.65 * pow(1.0 - u, 3.2)) if is_elder else (1.0 + 0.25 * (1.0 - u))
			var swell := 1.0 + bottle_k * sin(clampf(u * 1.05, 0.0, 1.0) * PI)
			t_pts.append(Vector3(lean_x * u, y, lean_z * u))
			t_rads.append(maxf(0.03, r0 * lerpf(1.0, 0.58, u) * butt * swell))
		TbFlora._add_tube(B_bark, t_pts, t_rads, 10 if is_elder else 7, Color(0.65, 0.58, 0.52), Color(0.95, 0.92, 0.88), flute_n if is_elder else 0, flute_a, false)

		# Snaking surface buttress roots on mature/veteran hypertrees!
		if is_elder:
			var n_roots := 5 if is_vet else 3
			for ri: int in n_roots:
				var ra := float(ri) / float(n_roots) * TAU + 0.25
				var r_len := r0 * rng.range_f(2.6, 4.2)
				var r_pts: Array[Vector3] = [
					Vector3(cos(ra) * r0 * 0.55, H * 0.07, sin(ra) * r0 * 0.55),
					Vector3(cos(ra + 0.12) * r_len * 0.55, H * 0.02, sin(ra + 0.12) * r_len * 0.55),
					Vector3(cos(ra - 0.08) * r_len, -0.32, sin(ra - 0.08) * r_len),
				]
				TbFlora._add_tube(B_bark, r_pts, [r0 * 0.42, r0 * 0.24, r0 * 0.10], 6, Color(0.58, 0.52, 0.46), Color(0.78, 0.72, 0.66), 0, 0.0, false)

		# Spreading primary boughs (tucked strictly inside enveloping 3D dome foliage pads -> 0 bare tips!)
		var n_boughs := 2 if st_idx == 0 else (3 if st_idx == 1 else (5 if st_idx == 2 else (7 if st_idx == 3 else 9)))
		for bi: int in n_boughs:
			var ba := float(bi) * 2.39996 + 0.2
			var tier_u := 0.78 if (bi < 2 and is_elder) else 1.0
			var p_start := Vector3(lean_x * tier_u, fork_y * tier_u, lean_z * tier_u)
			var reach := H * rng.range_f(0.24, 0.38) * (1.15 if is_vet else 0.92)
			var p_tip := p_start + Vector3(cos(ba) * reach, reach * bough_up + H * 0.14, sin(ba) * reach)
			var p_mid := p_start.lerp(p_tip, 0.52) + Vector3(0.0, reach * 0.08, 0.0)
			TbFlora._add_tube(B_bark, [p_start, p_mid, p_tip], [r0 * 0.42, r0 * 0.24, r0 * 0.08], 6, Color(0.76, 0.72, 0.66), Color(0.95, 0.92, 0.88), 0, 0.0, false)

			# Descending aerial prop-roots on Strangler Banyan & Cathedral Comb-Fig (`mature`/`veteran`)!
			if is_elder and sp in ["hj_strangler_banyan", "hj_cathedral_comb_fig"] and bi < 4:
				var pr_top := p_start.lerp(p_tip, 0.58)
				var pr_bot := Vector3(pr_top.x * 0.92, -0.35, pr_top.z * 0.92)
				TbFlora._add_tube(B_bark, [pr_top, pr_top.lerp(pr_bot, 0.5), pr_bot], [r0 * 0.11, r0 * 0.10, r0 * 0.14], 5, Color(0.70, 0.64, 0.56), Color(0.86, 0.80, 0.72), 0, 0.0, false)

			var pad_r := maxf(0.42, reach * 0.62)
			if sp == "hj_prism_gum":
				_add_pendulous_lance_cluster(B_leaf, p_tip, pad_r, pad_r * 0.64, Color.WHITE, bi * 19 + st_idx)
				if is_elder:
					_add_pendulous_lance_cluster(B_leaf, p_mid.lerp(p_tip, 0.45), pad_r * 0.78, pad_r * 0.54, Color(0.92, 0.96, 0.90), bi * 31 + 7)
			else:
				_add_dome_leaf_cluster(B_leaf, p_tip, pad_r, pad_r * 0.56, Color.WHITE, bi * 19 + st_idx)
				if is_elder:
					_add_dome_leaf_cluster(B_leaf, p_mid.lerp(p_tip, 0.45), pad_r * 0.78, pad_r * 0.48, Color(0.92, 0.95, 0.90), bi * 31 + 7)

			# Species signature accents on `juvenile`..`veteran`:
			if acc_mat != null and st_idx >= 2 and bi % 2 == 0:
				var hang_p := p_mid.lerp(p_tip, 0.65) - Vector3(0.0, pad_r * 0.18, 0.0)
				if sp in ["hj_ghostwood", "th_pink_veil_tree"]:
					_add_hanging_curtain(B_acc, hang_p, pad_r * 0.48, pad_r * 0.95, ba, Color.WHITE)
				elif sp in ["hj_gate_baobab", "hj_cathedral_comb_fig", "th_ranj_spice_tree"]:
					var pod_r := clampf(H * 0.022, 0.08, 0.48)
					var pod_l := pod_r * (1.5 if sp == "hj_cathedral_comb_fig" else 2.4)
					TbFlora._add_tube(B_acc, [hang_p, hang_p - Vector3(0, pod_l * 0.5, 0), hang_p - Vector3(0, pod_l, 0)], [pod_r * 0.35, pod_r, pod_r * 0.4], 7, Color(0.92, 0.78, 0.42), Color(1.0, 0.86, 0.48), 0, 0.0, false)

		# Apex crown dome
		if sp == "hj_prism_gum":
			_add_pendulous_lance_cluster(B_leaf, Vector3(lean_x, fork_y + H * 0.28, lean_z), maxf(0.48, H * 0.24), maxf(0.34, H * 0.17), Color.WHITE, 503)
		else:
			_add_dome_leaf_cluster(B_leaf, Vector3(lean_x, fork_y + H * 0.28, lean_z), maxf(0.48, H * 0.24), maxf(0.30, H * 0.15), Color.WHITE, 503)

		TbFlora._buf_to_surface(am, B_bark, bark_mat)
		TbFlora._buf_to_surface(am, B_leaf, leaf_mat)
		if acc_mat != null and not (B_acc["v"] as PackedVector3Array).is_empty():
			TbFlora._buf_to_surface(am, B_acc, acc_mat)
		return am

	# --------------------------------------------------------------------------
	# GROUP B: CANDELABRA CECROPIA & BONE-GIANT WIDOW'S-HAIR
	# --------------------------------------------------------------------------
	elif sp in ["hj_candelabra_cecropia", "nhj_bone_giant_widowhair", "nhj_watcher_handflower"]:
		var B_b := TbFlora._new_buf()
		var B_l := TbFlora._new_buf()
		var B_h := TbFlora._new_buf()
		var is_bone := sp == "nhj_bone_giant_widowhair"
		var is_watch := sp == "nhj_watcher_handflower"
		var H2 := (28.0 if is_bone else 18.5) * hm
		var r_b := H2 * 0.038
		var fork2 := H2 * 0.56
		TbFlora._add_tube(B_b, [Vector3(0, -0.25, 0), Vector3(0, fork2 * 0.5, 0), Vector3(0, fork2, 0)], [r_b * 1.25, r_b * 0.92, r_b * 0.74], 8, Color(0.82, 0.80, 0.76), Color.WHITE, 5 if is_bone else 0, 0.16, false)
		var n_arms := 2 if is_young else (4 if st_idx == 2 else (6 if st_idx == 3 else 8))
		for ai: int in n_arms:
			var aa := float(ai) / float(n_arms) * TAU + 0.35
			var arm_r := H2 * rng.range_f(0.18, 0.28)
			var p0 := Vector3(0.0, fork2 * (0.86 if ai % 2 == 1 else 1.0), 0.0)
			var p_elbow := p0 + Vector3(cos(aa) * arm_r * 0.75, H2 * 0.10, sin(aa) * arm_r * 0.75)
			var p_top := p0 + Vector3(cos(aa) * arm_r, H2 * 0.32, sin(aa) * arm_r)
			TbFlora._add_tube(B_b, [p0, p_elbow, p_top], [r_b * 0.52, r_b * 0.34, r_b * 0.14], 6, Color(0.85, 0.83, 0.78), Color.WHITE, 0, 0.0, false)
			if is_bone:
				_add_dome_leaf_cluster(B_l, p_top, maxf(0.35, arm_r * 0.58), maxf(0.24, arm_r * 0.36), Color(0.82, 0.90, 0.78), ai * 17)
				if st_idx >= 2:
					_add_hanging_curtain(B_h, p_elbow, arm_r * 0.45, H2 * 0.28, aa, Color(0.76, 0.84, 0.72))
			elif is_watch:
				_add_dome_leaf_cluster(B_l, p_top, maxf(0.38, arm_r * 0.65), maxf(0.26, arm_r * 0.42), Color.WHITE, ai * 13)
				# 5-fingered crimson Hand-Flower clusters (`foliage_bromeliad`)!
				for fg: int in range(5):
					var fa := aa + (float(fg) - 2.0) * 0.28
					_add_vfolded_frond(B_h, p_top, fa, 0.55, maxf(0.22, arm_r * 0.36), maxf(0.08, arm_r * 0.12), 0.15, Color(1.0, 0.2, 0.2))
			else:
				# Palmate Cecropia umbrella rosette shrouding branch tip completely (`0` bare cylinders!)
				for fr: int in range(6):
					var fra := aa + float(fr) / 6.0 * TAU
					_add_vfolded_frond(B_l, p_top - Vector3(0, 0.06, 0), fra, 0.24, maxf(0.32, arm_r * 0.62), maxf(0.16, arm_r * 0.30), 0.32, Color.WHITE)
		TbFlora._buf_to_surface(am, B_b, mats["bark_bonewood"] if (is_bone or is_watch) else mats["bark_cecropia"])
		TbFlora._buf_to_surface(am, B_l, mats["foliage_cecropia"])
		if not (B_h["v"] as PackedVector3Array).is_empty():
			TbFlora._buf_to_surface(am, B_h, mats["foliage_bromeliad"] if is_watch else mats["foliage_palm"])
		return am

	# --------------------------------------------------------------------------
	# GROUP C: V-FOLDED PALMS, COCONUT/PANDANUS, FAN-BANANA & HOWL-BAMBOO
	# --------------------------------------------------------------------------
	elif sp in ["hj_vfolded_palm_fern", "ri_coconut_pandanus", "hj_travellers_fan_banana", "nhj_howl_bamboo"]:
		var B_s := TbFlora._new_buf()
		var B_f := TbFlora._new_buf()
		if sp == "nhj_howl_bamboo":
			var H_bm := 22.0 * hm
			var n_culms := 2 if st_idx == 0 else (3 if st_idx == 1 else (5 if st_idx == 2 else (7 if st_idx == 3 else 9)))
			for ci: int in n_culms:
				var ca := float(ci) / float(n_culms) * TAU + 0.2
				var cr := (0.06 + float(ci) * 0.05) * (1.4 if is_elder else 0.7)
				var ch := H_bm * rng.range_f(0.76, 1.05)
				var lean_b := cr * 1.65
				var p0 := Vector3(cos(ca) * cr, -0.2, sin(ca) * cr)
				var pm := Vector3(cos(ca) * (cr + lean_b * 0.4), ch * 0.52, sin(ca) * (cr + lean_b * 0.4))
				var pt := Vector3(cos(ca) * (cr + lean_b), ch, sin(ca) * (cr + lean_b))
				var rc := maxf(0.025, H_bm * 0.012)
				# Dark wind-aperture band via vertex color contrast at mid-culm!
				TbFlora._add_tube(B_s, [p0, pm, pt], [rc, rc * 0.86, rc * 0.42], 6, Color(0.75, 0.88, 0.68), Color(0.92, 1.0, 0.82), 0, 0.0, false)
				for lf: int in range(4):
					var lfa := ca + float(lf - 1.5) * 0.75
					_add_vfolded_frond(B_f, pm.lerp(pt, 0.45 + 0.18 * float(lf)), lfa, 0.28, maxf(0.35, ch * 0.16), maxf(0.10, ch * 0.045), 0.38, Color.WHITE)
			TbFlora._buf_to_surface(am, B_s, mats["bark_bamboo"])
			TbFlora._buf_to_surface(am, B_f, mats["foliage_bamboo"])
			return am

		var H_p := (15.5 if sp == "ri_coconut_pandanus" else (9.5 if sp == "hj_vfolded_palm_fern" else 7.8)) * hm
		var curve_x := (H_p * 0.18) if sp == "ri_coconut_pandanus" else 0.0
		var r_st := maxf(0.04, H_p * 0.036)
		var crown_p := Vector3(curve_x, H_p, 0.0)
		TbFlora._add_tube(B_s, [Vector3(0, -0.22, 0), Vector3(curve_x * 0.38, H_p * 0.5, 0), crown_p], [r_st * 1.25, r_st * 0.92, r_st * 0.72], 7, Color(0.72, 0.66, 0.56), Color(0.92, 0.88, 0.78), 0, 0.0, false)
		# Stilt roots on coastal Pandanus (`mature`/`veteran`)!
		if sp == "ri_coconut_pandanus" and st_idx >= 2:
			for sr_i: int in range(5):
				var sra := float(sr_i) / 5.0 * TAU + 0.4
				var p_hi := Vector3(curve_x * 0.12, H_p * 0.22, 0.0)
				var p_lo := Vector3(cos(sra) * r_st * 4.5, -0.25, sin(sra) * r_st * 4.5)
				TbFlora._add_tube(B_s, [p_hi, p_lo], [r_st * 0.34, r_st * 0.26], 5, Color(0.68, 0.62, 0.52), Color(0.82, 0.76, 0.66), 0, 0.0, false)

		if sp == "hj_travellers_fan_banana":
			var n_fan := 5 if is_young else (7 if st_idx <= 3 else 9)
			for fi: int in n_fan:
				var u_f := float(fi) / float(n_fan - 1) - 0.5
				var pitch_f := 1.25 - absf(u_f) * 1.55
				var yaw_f := 0.0 if u_f >= 0.0 else PI
				_add_vfolded_frond(B_f, crown_p, yaw_f, pitch_f, maxf(0.45, H_p * 0.62), maxf(0.18, H_p * 0.22), 0.26, Color.WHITE)
		else:
			var n_fr := 6 if is_young else (9 if st_idx == 2 else 12)
			for fi2: int in n_fr:
				var fa2 := float(fi2) / float(n_fr) * TAU + (0.22 if (fi2 & 1) == 1 else 0.0)
				var fp2 := 0.52 if fi2 < 4 else 0.18
				_add_vfolded_frond(B_f, crown_p, fa2, fp2, maxf(0.45, H_p * 0.48), maxf(0.18, H_p * 0.17), 0.46, Color.WHITE)
		TbFlora._buf_to_surface(am, B_s, mats["bark_cecropia"])
		TbFlora._buf_to_surface(am, B_f, mats["foliage_ghostwood"] if sp == "hj_travellers_fan_banana" else mats["foliage_palm"])
		return am

	# --------------------------------------------------------------------------
	# GROUP D: SW BAY FUNGOID CAP-TREES, WEEPING-WISPS & NURSE-LOG GLOW-FUNGI
	# --------------------------------------------------------------------------
	elif sp in ["sw_giant_captree_parasol", "sw_weeping_wisp_coral", "hj_nurse_log_glowfungi", "th_pagoda_lacefan_xeno"]:
		var B_st := TbFlora._new_buf()
		var B_cap := TbFlora._new_buf()
		var B_glw := TbFlora._new_buf()

		if sp == "hj_nurse_log_glowfungi":
			var L := 5.8 * hm + 0.6
			var rl := 0.36 * hm + 0.06
			TbFlora._add_tube(B_st, [Vector3(-L * 0.5, rl * 0.55, 0), Vector3(0, rl * 0.62, 0.08), Vector3(L * 0.5, rl * 0.45, -0.06)], [rl, rl * 0.92, rl * 0.72], 8, Color(0.56, 0.48, 0.38), Color(0.42, 0.54, 0.34), 5, 0.12, false)
			var n_fg := 3 + st_idx * 2
			for gi: int in n_fg:
				var gx := lerpf(-L * 0.38, L * 0.38, float(gi) / float(maxi(n_fg - 1, 1)))
				var gz := (0.18 if gi % 2 == 0 else -0.18) * (rl * 2.2)
				var gh_f := 0.18 + 0.26 * hm
				var gr_f := 0.10 + 0.15 * hm
				TbFlora._add_tube(B_glw, [Vector3(gx, rl * 0.7, gz), Vector3(gx, rl * 0.7 + gh_f, gz), Vector3(gx, rl * 0.7 + gh_f * 1.18, gz)], [gr_f * 0.25, gr_f, gr_f * 0.15], 8, Color(0.6, 0.9, 0.9, 0.3), Color(0.8, 1.0, 1.0, 1.0), 0, 0.0, false)
			TbFlora._buf_to_surface(am, B_st, mats["bark_ironbark"])
			TbFlora._buf_to_surface(am, B_glw, mats["glow_fungus"])
			return am

		var H_f := (21.0 if sp == "sw_giant_captree_parasol" else (14.0 if sp == "sw_weeping_wisp_coral" else 6.5)) * hm
		var rf := maxf(0.05, H_f * 0.055)
		TbFlora._add_tube(B_st, [Vector3(0, -0.25, 0), Vector3(0.04 * H_f, H_f * 0.55, 0), Vector3(0, H_f * 0.92, 0)], [rf * 1.4, rf * 0.85, rf * 0.58], 9, Color(0.55, 0.52, 0.58), Color(0.84, 0.82, 0.88), 6, 0.14, false)
		var n_tiers := 1 if is_young else (2 if st_idx == 2 else (3 if st_idx == 3 else 4))
		for ti2: int in n_tiers:
			var ty := H_f * lerpf(0.56, 0.96, float(ti2) / float(maxi(n_tiers - 1, 1))) if n_tiers > 1 else H_f * 0.92
			var cr_w := H_f * lerpf(0.36, 0.22, float(ti2) / float(maxi(n_tiers, 1)))
			# Slate-indigo dorsal cap (`captree_cap`) + glowing turquoise-cyan ventral gill cone (`glow_fungus`)!
			TbFlora._add_tube(B_cap, [Vector3(0, ty, 0), Vector3(0, ty + cr_w * 0.24, 0), Vector3(0, ty + cr_w * 0.38, 0)], [cr_w, cr_w * 0.72, cr_w * 0.08], 14, Color(0.68, 0.74, 0.86), Color(0.90, 0.94, 1.0), 8, 0.06, false)
			if sp != "th_pagoda_lacefan_xeno":
				TbFlora._add_tube(B_glw, [Vector3(0, ty - cr_w * 0.12, 0), Vector3(0, ty - 0.01, 0)], [rf * 0.7, cr_w * 0.94], 14, Color(0.5, 0.95, 0.9, 0.85), Color(0.7, 1.0, 0.96, 1.0), 12, 0.05, false)
				if sp == "sw_weeping_wisp_coral" and st_idx >= 1:
					for wi: int in range(6):
						var wa := float(wi) / 6.0 * TAU + float(ti2) * 0.5
						_add_hanging_curtain(B_glw, Vector3(cos(wa) * cr_w * 0.75, ty, sin(wa) * cr_w * 0.75), cr_w * 0.28, H_f * 0.24, wa, Color(0.75, 1.0, 0.95, 1.0))

		TbFlora._buf_to_surface(am, B_st, mats["bark_banyan"])
		TbFlora._buf_to_surface(am, B_cap, mats["travertine_sinter"] if sp == "th_pagoda_lacefan_xeno" else mats["captree_cap"])
		if not (B_glw["v"] as PackedVector3Array).is_empty():
			TbFlora._buf_to_surface(am, B_glw, mats["weeping_wisp"] if sp == "sw_weeping_wisp_coral" else mats["glow_fungus"])
		return am

	# --------------------------------------------------------------------------
	# GROUP E: GEYSER GEOTHERMAL GUILD (`Still-Tree Black Sails`, `Glass Cane`, `Bobby-Sock Lodgepole`, `Yareta/Ichu`)
	# --------------------------------------------------------------------------
	elif sp == "gy_still_tree_black_sail":
		var B_pipe := TbFlora._new_buf()
		var B_sail := TbFlora._new_buf()
		var H_st := 21.0 * hm
		var rp := maxf(0.04, H_st * 0.032)
		# Basal machine-wax / silica collar + tall vertical heat-pipe stalk
		TbFlora._add_tube(B_pipe, [Vector3(0, -0.25, 0), Vector3(0, H_st * 0.08, 0), Vector3(0, H_st, 0)], [rp * 2.4, rp * 1.15, rp * 0.45], 9, Color(0.86, 0.78, 0.58), Color(0.62, 0.60, 0.58), 6, 0.10, false)
		# 3 to 6 tiers of planar 3-fan charcoal-black thermal sails held across the sea wind (`~4.8%` linear black so ribs show!)
		var n_sails := 2 if is_young else (3 if st_idx == 2 else (5 if st_idx == 3 else 6))
		for si3: int in n_sails:
			var sy := H_st * lerpf(0.34, 0.92, float(si3) / float(maxi(n_sails - 1, 1)))
			var s_span := H_st * lerpf(0.24, 0.15, float(si3) / float(maxi(n_sails, 1)))
			for side_s: float in [-1.0, 1.0]:
				for fan_k: int in range(3):
					var pitch_s := (float(fan_k) - 1.0) * 0.28
					_add_vfolded_frond(B_sail, Vector3(0, sy, 0), 0.0 if side_s > 0.0 else PI, pitch_s, s_span, s_span * 0.36, 0.04, Color.WHITE)
		TbFlora._buf_to_surface(am, B_pipe, mats["travertine_sinter"])
		TbFlora._buf_to_surface(am, B_sail, mats["still_black_sail"])
		return am

	elif sp == "gy_opaline_glass_cane":
		var B_cane := TbFlora._new_buf()
		var H_gc := 4.4 * hm + 0.35
		var n_stalks := 3 + st_idx * 2
		for ci4: int in n_stalks:
			var ca4 := float(ci4) / float(n_stalks) * TAU + 0.3
			var cr4 := 0.08 + float(ci4 % 3) * 0.12 * hm
			var sh4 := H_gc * rng.range_f(0.70, 1.06)
			var lean4 := 0.22 * sh4
			var p_b := Vector3(cos(ca4) * cr4, -0.15, sin(ca4) * cr4)
			var p_m := Vector3(cos(ca4) * (cr4 + lean4 * 0.4), sh4 * 0.55, sin(ca4) * (cr4 + lean4 * 0.4))
			var p_t := Vector3(cos(ca4) * (cr4 + lean4), sh4, sin(ca4) * (cr4 + lean4))
			var rg := maxf(0.02, sh4 * 0.022)
			# Beaded opaline silica tip!
			TbFlora._add_tube(B_cane, [p_b, p_m, p_t, p_t + Vector3(0, rg * 2.2, 0)], [rg * 1.2, rg * 0.85, rg * 1.45, rg * 0.2], 7, Color(0.82, 0.94, 0.96), Color.WHITE, 0, 0.0, false)
		TbFlora._buf_to_surface(am, B_cane, mats["opaline_glass_cane"])
		return am

	elif sp == "gy_bobby_sock_lodgepole":
		var B_sock := TbFlora._new_buf()
		var B_up := TbFlora._new_buf()
		var B_nd := TbFlora._new_buf()
		var H_lp := 19.5 * hm
		var r_lp := maxf(0.035, H_lp * 0.030)
		var sock_y := H_lp * 0.24
		# White silica-mineralized "bobby-sock" lower bole (`bark_bonewood`) + natural lodgepole upper bole (`bark_pine`)!
		TbFlora._add_tube(B_sock, [Vector3(0, -0.22, 0), Vector3(0, sock_y, 0)], [r_lp * 1.25, r_lp * 0.95], 7, Color(0.96, 0.95, 0.92), Color(0.90, 0.88, 0.84), 0, 0.0, false)
		TbFlora._add_tube(B_up, [Vector3(0, sock_y * 0.94, 0), Vector3(0, H_lp * 0.96, 0)], [r_lp * 0.94, r_lp * 0.16], 7, Color(0.76, 0.68, 0.60), Color(0.92, 0.84, 0.76), 0, 0.0, false)
		var n_whorls := 3 + st_idx * 2
		for wi2: int in n_whorls:
			var wy := H_lp * lerpf(0.36, 0.94, float(wi2) / float(maxi(n_whorls - 1, 1)))
			var wr := H_lp * lerpf(0.17, 0.06, float(wi2) / float(maxi(n_whorls, 1)))
			_add_dome_leaf_cluster(B_nd, Vector3(0, wy, 0), maxf(0.24, wr), maxf(0.18, wr * 0.65), Color.WHITE, wi2 * 13)
		TbFlora._buf_to_surface(am, B_sock, mats["bark_bonewood"])
		TbFlora._buf_to_surface(am, B_up, mats["bark_pine"])
		TbFlora._buf_to_surface(am, B_nd, mats["foliage_pine"])
		return am

	# --------------------------------------------------------------------------
	# GROUP F: ROSETTES, LOTUSES, PACHYPODIUM, CARRION ARUMS & PUNA YARETA/ICHU
	# --------------------------------------------------------------------------
	else:
		# Covers `hj_scarlet_bromeliad`, `hj_sky_pitcher_carrion_arum`, `nhj_blind_grass_ghostpipe`,
		# `kg_sacred_lotus_rice`, `nw_spinewand_pachypodium`, `gy_puna_yareta_ichu`
		var B_body := TbFlora._new_buf()
		var B_flw := TbFlora._new_buf()
		var sc := 0.45 + 1.15 * hm

		if sp == "nw_spinewand_pachypodium":
			var hp := 4.8 * hm + 0.35
			var rp2 := maxf(0.06, hp * 0.11)
			TbFlora._add_tube(B_body, [Vector3(0, -0.15, 0), Vector3(0, hp * 0.38, 0), Vector3(0, hp, 0)], [rp2 * 0.9, rp2 * 1.35, rp2 * 0.38], 9, Color(0.74, 0.72, 0.66), Color(0.88, 0.86, 0.80), 8, 0.14, false)
			for lf2: int in range(8):
				_add_vfolded_frond(B_flw, Vector3(0, hp, 0), float(lf2) / 8.0 * TAU, 0.35, maxf(0.22, hp * 0.24), maxf(0.08, hp * 0.08), 0.22, Color.WHITE)
			TbFlora._buf_to_surface(am, B_body, mats["bark_bonewood"])
			TbFlora._buf_to_surface(am, B_flw, mats["foliage_osmanthus"])
			return am

		elif sp == "kg_sacred_lotus_rice":
			# Floating circular lotus pad + tall emerald stem + multi-petal pink-magenta Sacred Lotus bloom!
			for pd: int in range(2 + st_idx):
				var pa := float(pd) * 2.1
				var px := cos(pa) * 0.42 * sc
				var pz := sin(pa) * 0.42 * sc
				_add_vfolded_frond(B_body, Vector3(px, 0.05, pz), pa, 0.06, 0.52 * sc, 0.48 * sc, 0.02, Color.WHITE)
			if st_idx >= 1:
				for pt_i: int in range(8):
					_add_vfolded_frond(B_flw, Vector3(0, 0.45 * sc, 0), float(pt_i) / 8.0 * TAU, 0.68, 0.32 * sc, 0.16 * sc, 0.08, Color.WHITE)
			TbFlora._buf_to_surface(am, B_body, mats["foliage_palm"])
			if not (B_flw["v"] as PackedVector3Array).is_empty():
				TbFlora._buf_to_surface(am, B_flw, mats["foliage_pink_veil"])
			return am

		elif sp == "gy_puna_yareta_ichu":
			# Velvet-emerald domed Azorella Yareta boulder cushion + golden Ichu tussock plumes!
			var ry_c := 0.45 * sc
			var rx_c := 0.85 * sc
			TbFlora._add_tube(B_body, [Vector3(0, -0.15, 0), Vector3(0, ry_c * 0.55, 0), Vector3(0, ry_c, 0)], [rx_c, rx_c * 0.86, rx_c * 0.18], 12, Color(0.55, 0.78, 0.38), Color(0.75, 0.98, 0.50), 7, 0.12, false)
			for ic: int in range(7):
				var ia := float(ic) / 7.0 * TAU + 0.2
				_add_vfolded_frond(B_flw, Vector3(cos(ia) * rx_c * 0.85, 0.0, sin(ia) * rx_c * 0.85), ia, 0.82, 0.72 * sc, 0.10 * sc, 0.34, Color.WHITE)
			TbFlora._buf_to_surface(am, B_body, mats["karst_moss_cap"])
			TbFlora._buf_to_surface(am, B_flw, mats["foliage_osmanthus"])
			return am

		else:
			# Scarlet Bromeliad, Carrion Arum + Sky-Pitcher, and Blind-Grass + Ghost-Pipe rosettes!
			var n_bl := 7 + st_idx * 2
			for bi2: int in n_bl:
				var ba2 := float(bi2) / float(n_bl) * TAU
				var is_core := bi2 >= int(n_bl * 0.6)
				var pitch_b := 0.78 if is_core else 0.32
				var col_b := Color(1.0, 0.3, 0.3) if is_core else Color(0.15, 0.85, 0.25)
				_add_vfolded_frond(B_flw, Vector3(0, 0.04, 0), ba2, pitch_b, (0.58 if is_core else 0.82) * sc, (0.18 if is_core else 0.24) * sc, 0.22, col_b)
			if sp == "hj_sky_pitcher_carrion_arum" and st_idx >= 2:
				# Towering central burgundy Carrion-Arum spadix!
				TbFlora._add_tube(B_body, [Vector3(0, 0, 0), Vector3(0, 0.85 * sc, 0), Vector3(0, 1.45 * sc, 0)], [0.14 * sc, 0.18 * sc, 0.05 * sc], 8, Color(0.55, 0.22, 0.28), Color(0.92, 0.76, 0.38), 0, 0.0, false)
				TbFlora._buf_to_surface(am, B_body, mats["bark_ranj"])
			TbFlora._buf_to_surface(am, B_flw, mats["foliage_ghostwood"] if sp == "nhj_blind_grass_ghostpipe" else mats["foliage_bromeliad"])
			return am


# ==============================================================================
# STATION 5-STAGE FLORA POPULATOR (STRICT ECOLOGICAL & SCALD/DEATH-ZONE GATING)
# ==============================================================================

static func species_for_station(biome_id: String, station_id: String) -> Array[String]:
	match biome_id:
		"savage-hyperjungle":
			match station_id:
				"cathedral-canopy", "central-canopy":
					return ["hj_cathedral_comb_fig", "hj_prism_gum", "hj_ghostwood", "hj_sky_pitcher_carrion_arum", "hj_nurse_log_glowfungi", "hj_scarlet_bromeliad"]
				"flooded-varzea":
					return ["hj_strangler_banyan", "hj_candelabra_cecropia", "hj_vfolded_palm_fern", "hj_travellers_fan_banana", "kg_sacred_lotus_rice", "hj_nurse_log_glowfungi"]
				"great-bai":
					return ["hj_gate_baobab", "hj_ironbark", "hj_prism_gum", "hj_travellers_fan_banana", "hj_scarlet_bromeliad", "hj_vfolded_palm_fern"]
				"hook-ship-graveyard":
					return ["hj_strangler_banyan", "hj_cathedral_comb_fig", "hj_ironbark", "hj_prism_gum", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad", "kg_sacred_lotus_rice"]
				_: # "talon-bluff"
					return ["hj_prism_gum", "hj_ironbark", "hj_strangler_banyan", "ri_coconut_pandanus", "hj_travellers_fan_banana", "hj_scarlet_bromeliad"]
		"northern-hyperjungle":
			match station_id:
				"blind-grass-lanes", "savanna-edge":
					return ["nhj_bone_giant_widowhair", "hj_gate_baobab", "nhj_blind_grass_ghostpipe", "hj_candelabra_cecropia", "hj_vfolded_palm_fern"]
				"howl-bamboo-stream":
					return ["nhj_howl_bamboo", "hj_ghostwood", "hj_ironbark", "nhj_blind_grass_ghostpipe", "hj_nurse_log_glowfungi", "hj_vfolded_palm_fern"]
				_: # "screamer-wood-edge"
					return ["nhj_bone_giant_widowhair", "nhj_watcher_handflower", "hj_ghostwood", "nhj_howl_bamboo", "hj_nurse_log_glowfungi", "hj_sky_pitcher_carrion_arum"]
		"nwbay":
			match station_id:
				"caverns":
					return ["hj_strangler_banyan", "hj_nurse_log_glowfungi", "sw_weeping_wisp_coral", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
				"stacks-jetty":
					return ["ri_coconut_pandanus", "hj_strangler_banyan", "kg_camphor_osmanthus", "hj_travellers_fan_banana", "hj_scarlet_bromeliad"]
				"tsingy-tiankeng":
					return ["nw_spinewand_pachypodium", "hj_prism_gum", "hj_candelabra_cecropia", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
				_: # "travertine-falls"
					return ["hj_prism_gum", "hj_ghostwood", "hj_strangler_banyan", "hj_travellers_fan_banana", "hj_scarlet_bromeliad", "hj_vfolded_palm_fern"]
		"k-guilin":
			match station_id:
				"stone-forest", "lakeshore-fenglin", "wadi-paddies":
					return ["kg_camphor_osmanthus", "hj_strangler_banyan", "nhj_howl_bamboo", "kg_sacred_lotus_rice", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
				_: # "fengcong-peaks"
					return ["kg_camphor_osmanthus", "hj_ghostwood", "hj_strangler_banyan", "nhj_howl_bamboo", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
		"swbay":
			match station_id:
				"fungoid-shore":
					return ["sw_giant_captree_parasol", "sw_weeping_wisp_coral", "hj_strangler_banyan", "hj_nurse_log_glowfungi", "hj_vfolded_palm_fern"]
				"parasol-savanna":
					return ["sw_giant_captree_parasol", "hj_gate_baobab", "hj_candelabra_cecropia", "nhj_blind_grass_ghostpipe", "hj_scarlet_bromeliad"]
				"skarn-quarry":
					return ["kg_camphor_osmanthus", "hj_candelabra_cecropia", "nw_spinewand_pachypodium", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
				_: # "cataract-springs"
					return ["hj_strangler_banyan", "sw_giant_captree_parasol", "hj_prism_gum", "hj_travellers_fan_banana", "hj_nurse_log_glowfungi", "hj_scarlet_bromeliad"]
		"ringisles":
			match station_id:
				"atoll-pass-motu":
					return ["ri_coconut_pandanus", "ri_breadfruit_clove_coral", "hj_travellers_fan_banana", "hj_scarlet_bromeliad", "hj_vfolded_palm_fern"]
				"geyser-salt-isle":
					return ["ri_coconut_pandanus", "gy_opaline_glass_cane", "nw_spinewand_pachypodium", "hj_vfolded_palm_fern"]
				"high-valley-falls":
					return ["hj_prism_gum", "hj_strangler_banyan", "ri_breadfruit_clove_coral", "hj_travellers_fan_banana", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
				_: # "windward-spice-bay"
					return ["ri_coconut_pandanus", "ri_breadfruit_clove_coral", "th_ranj_spice_tree", "hj_strangler_banyan", "hj_travellers_fan_banana", "hj_scarlet_bromeliad"]
		"throne":
			match station_id:
				"caldera-rim", "penitentes", "glacier":
					return [] # Stratospheric Death Zone / thin-air ice penitentes / high glacier: strictly zero macro-trees!
				"ash-plume", "blast":
					return ["th_pagoda_lacefan_xeno", "gy_opaline_glass_cane"]
				"lava-tube":
					return ["hj_nurse_log_glowfungi", "hj_vfolded_palm_fern", "th_pagoda_lacefan_xeno"]
				"shoulder-flows":
					return ["th_pagoda_lacefan_xeno", "gy_opaline_glass_cane", "nw_spinewand_pachypodium", "hj_vfolded_palm_fern"]
				"savanna":
					return ["hj_gate_baobab", "nw_spinewand_pachypodium", "nhj_blind_grass_ghostpipe", "hj_vfolded_palm_fern"]
				"elfin-cloud":
					return ["th_pink_veil_tree", "hj_vfolded_palm_fern", "hj_nurse_log_glowfungi", "hj_scarlet_bromeliad", "kg_camphor_osmanthus"]
				"geyser-spice-isle":
					return ["th_ranj_spice_tree", "ri_coconut_pandanus", "gy_opaline_glass_cane", "hj_travellers_fan_banana", "hj_scarlet_bromeliad"]
				"lava-delta":
					return ["ri_coconut_pandanus", "hj_vfolded_palm_fern", "gy_opaline_glass_cane"]
				"rift-vents":
					return ["th_pagoda_lacefan_xeno", "gy_opaline_glass_cane", "nw_spinewand_pachypodium"]
				_: # "kipuka-frontier", "spice-frontier"
					return ["th_ranj_spice_tree", "hj_ironbark", "hj_prism_gum", "hj_travellers_fan_banana", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]
		"geyser":
			match station_id:
				"ice":
					return [] # +7,385 m, -21 degC HF glacier vent field: microbial films only, strictly 0 plants (`PLAN-STATIONS.md:97`)!
				"puna":
					return ["gy_puna_yareta_ichu", "gy_opaline_glass_cane"]
				"basin":
					return ["gy_bobby_sock_lodgepole", "gy_opaline_glass_cane", "hj_nurse_log_glowfungi"]
				"stills":
					return ["gy_still_tree_black_sail", "gy_opaline_glass_cane", "ri_coconut_pandanus", "hj_strangler_banyan", "hj_vfolded_palm_fern"]
				_: # "steampits", "cove", "corona"
					return ["ri_coconut_pandanus", "gy_opaline_glass_cane", "hj_strangler_banyan", "hj_prism_gum", "hj_travellers_fan_banana", "hj_scarlet_bromeliad"]
	return ["hj_strangler_banyan", "hj_vfolded_palm_fern", "hj_scarlet_bromeliad"]


static func populate_station_flora(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	protos: Dictionary,
	exclusions: Array,
	geyser_recs: Dictionary,
	stats: Dictionary
) -> void:
	var roster := species_for_station(biome_id, station_id)
	if roster.is_empty():
		return

	var bx: Vector4 = sampler.get("core_box")
	var cx0 := bx.x + 18.0
	var cx1 := bx.z - 18.0
	var cz0 := bx.y + 18.0
	var cz1 := bx.w - 18.0

	# Build scald exclusions around boiling springs & geysers (`PLAN-STATIONS.md`: nothing roots inside boiling water or scald aprons!)
	var scald_zones: Array[Vector3] = []
	for s_v: Variant in (geyser_recs.get("springs", []) if geyser_recs.get("springs") is Array else []):
		if s_v is Dictionary:
			var sd: Dictionary = s_v
			scald_zones.append(Vector3(float(sd.get("x", 0.0)), float(sd.get("z", 0.0)), float(sd.get("r", 4.0)) * 1.25 + 2.5))
	for g_v: Variant in (geyser_recs.get("geysers", []) if geyser_recs.get("geysers") is Array else []):
		if g_v is Dictionary:
			var gd: Dictionary = g_v
			scald_zones.append(Vector3(float(gd.get("x", 0.0)), float(gd.get("z", 0.0)), float(gd.get("r", 3.5)) * 1.35 + 3.0))

	var rng := KRand.Stream.new(((biome_id + ":" + station_id + ":flora").hash() & 0x7FFFFFFF) + 6203)
	var is_sparse := biome_id in ["throne", "geyser"] and station_id in ["ash-plume", "lava-delta", "rift-vents", "puna"]
	var per_sp_target := 18 if is_sparse else 34
	var stage_weights := [0.18, 0.22, 0.24, 0.22, 0.14]

	var root := Node3D.new()
	root.name = "FiveStageBiomeFlora"
	parent.add_child(root)

	var stages_tally: Dictionary = stats["stages"]
	var trees_n := 0
	var under_n := 0

	for sp: String in roster:
		if not protos.has(sp):
			continue
		var st_meshes: Dictionary = protos[sp]
		var is_aquatic := sp == "kg_sacred_lotus_rice"
		var is_under := sp in ["hj_scarlet_bromeliad", "hj_nurse_log_glowfungi", "hj_sky_pitcher_carrion_arum", "nhj_blind_grass_ghostpipe", "kg_sacred_lotus_rice", "gy_opaline_glass_cane", "gy_puna_yareta_ichu"]
		var is_still := sp == "gy_still_tree_black_sail"

		var xforms_by_stage := {
			"seedling": [] as Array[Transform3D],
			"sapling": [] as Array[Transform3D],
			"juvenile": [] as Array[Transform3D],
			"mature": [] as Array[Transform3D],
			"veteran": [] as Array[Transform3D],
		}

		var placed_sp := 0
		var max_tries := per_sp_target * 9
		for _tr: int in max_tries:
			if placed_sp >= per_sp_target:
				break
			var wx := rng.range_f(cx0, cx1)
			var wz := rng.range_f(cz0, cz1)
			# Still Trees ring the rims of hot springs & geyser spray lines!
			if is_still and not scald_zones.is_empty():
				var sz_pick: Vector3 = scald_zones[placed_sp % scald_zones.size()]
				var sa := rng.next() * TAU
				var sr_ring := sz_pick.z + rng.range_f(1.2, 4.8)
				wx = clampf(sz_pick.x + cos(sa) * sr_ring, cx0, cx1)
				wz = clampf(sz_pick.y + sin(sa) * sr_ring, cz0, cz1)

			var blocked := false
			for ex_v: Variant in exclusions:
				if ex_v is Vector3:
					var ev: Vector3 = ex_v
					if Vector2(wx - ev.x, wz - ev.y).length() < ev.z:
						blocked = true
						break
			if blocked:
				continue
			if not is_still and sp != "gy_opaline_glass_cane":
				for sc_z: Vector3 in scald_zones:
					if Vector2(wx - sc_z.x, wz - sc_z.y).length() < sc_z.z:
						blocked = true
						break
			if blocked:
				continue

			var gh := float(sampler.call("terrain_h", wx, wz))
			var wh := float(sampler.call("water_h", wx, wz))
			if is_aquatic:
				if wh <= gh + 0.06 or (wh - gh) > 2.6:
					continue
			else:
				if wh > gh + 0.04:
					continue
			# Slope check: cliff figs & tsingy spinewands tolerate steeper walls; giant trees prefer benches
			var sl_dx := absf(float(sampler.call("terrain_h", wx + 2.0, wz)) - float(sampler.call("terrain_h", wx - 2.0, wz))) * 0.25
			var sl_dz := absf(float(sampler.call("terrain_h", wx, wz + 2.0)) - float(sampler.call("terrain_h", wx, wz - 2.0))) * 0.25
			var slope := sqrt(sl_dx * sl_dx + sl_dz * sl_dz)
			var max_sl := 1.45 if sp in ["kg_camphor_osmanthus", "nw_spinewand_pachypodium", "hj_strangler_banyan"] else 0.85
			if slope > max_sl:
				continue

			# Guarantee all 5 stages appear on every populated station (`placed_sp < 5` seeds 1 of each stage first!)
			var st_pick := ""
			if placed_sp < 5:
				st_pick = STAGES[placed_sp]
			else:
				var rw := rng.next()
				var acc_w := 0.0
				st_pick = "mature"
				for sw_i: int in STAGES.size():
					acc_w += float(stage_weights[sw_i])
					if rw <= acc_w:
						st_pick = STAGES[sw_i]
						break

			var wy := (wh - 0.02) if is_aquatic else (gh - 0.08)
			var sc := rng.range_f(0.86, 1.18)
			var yaw := rng.next() * TAU
			var basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, rng.range_f(0.90, 1.16), sc))
			(xforms_by_stage[st_pick] as Array[Transform3D]).append(Transform3D(basis, Vector3(wx, wy, wz)))
			stages_tally[st_pick] = int(stages_tally.get(st_pick, 0)) + 1
			placed_sp += 1
			if is_under:
				under_n += 1
			else:
				trees_n += 1

		for st_nm: String in STAGES:
			var xfs: Array[Transform3D] = xforms_by_stage[st_nm]
			if xfs.is_empty():
				continue
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_%s" % [sp, st_nm]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = st_meshes[st_nm] as Mesh
			mm.instance_count = xfs.size()
			var bmin := Vector3(1e9, 1e9, 1e9)
			var bmax := Vector3(-1e9, -1e9, -1e9)
			for xi: int in xfs.size():
				mm.set_instance_transform(xi, xfs[xi])
				var p := xfs[xi].origin
				bmin = bmin.min(p)
				bmax = bmax.max(p)
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if (is_under and st_nm in ["seedling", "sapling"]) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			var pad := Vector3(45.0, 45.0, 45.0)
			mmi.custom_aabb = AABB(bmin - pad, (bmax - bmin) + pad * 2.0)
			root.add_child(mmi)

	stats["trees_placed"] = int(stats.get("trees_placed", 0)) + trees_n
	stats["understory_placed"] = int(stats.get("understory_placed", 0)) + under_n
