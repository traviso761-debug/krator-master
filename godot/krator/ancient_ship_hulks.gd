extends RefCounted
## Reusable 1K-PBR Procedural Ancient Steel Ship Hulks, Mangrove/Strangler Overgrowth &
## Rare Far-Inland Megatsunami Castaway Wrecks (`godot/krator/ancient_ship_hulks.gd`).
##
## Powers:
##   1. `savage-hyperjungle/hook-ship-graveyard` (Hook's Cataclysm-drowned brackish mangrove swamp,
##      `px 537,596`, `-1,495 m`, `1.92 atm`): 7 grounded Ancient steel freighters, split coasters,
##      heavy-list rolled hulks, and Hukoa-scavenged 11-rib skeletons across all 5 intactness states
##      (`0..4`) and 5 world-space red-to-brown splotchy rust patinas (`rusted_hulk_pbr.gdshader`),
##      enveloped in sculpted 3D stilt-root mangroves, braided strangler-fig root curtains, scarlet
##      bromeliads, hanging lianas, and a Hukoa plate-cutters' salvage hoist & trade depot.
##   2. Rare Far-Inland Tsunami-Coast Castaway Hulks (`farside/strand`, `crook/shore`,
##      `drownlands/bar`, `steaming-seamounts/coast`, `batteredisle/rampart`): solitary Ancient ship
##      hulks hurled high and dry far inland (`+8..+42 m` above sea level, well below local `+48..+100 m`
##      megatsunami trimlines) with slope-matched longitudinal pitch, 15-point flush keel seating
##      (`0` floating bows/sterns!), and an imbricated seaward boulder plow-berm.

const KRand := preload("res://tests/rand/krand.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const RsFlora := preload("res://ring_sea_hyperjungle/rs_flora.gd")
const DbWrecksAndFlora := preload("res://dambasins/db_wrecks_and_flora.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")

static var _shared_tex_cache: Dictionary = {}


static func build_hulk_materials(tex_cache: Dictionary) -> Dictionary:
	var use_cache: Dictionary = _shared_tex_cache if tex_cache.is_empty() else tex_cache
	var repo := KitPbrHydrator.repo_root()
	var lib := repo + "/core/materials/library/"
	var tf := func(abs_p: String, _kind: String = "albedo") -> Texture2D:
		return KitPbrHydrator.load_tex_cached(abs_p, use_cache)

	var mats: Dictionary = {}
	mats["hull_rust"] = OhSereneFauna.make_pbr(
		lib + "rock.laterite", tf, Color(0.56, 0.25, 0.14), 0.82, 0.22, Vector3(0.48, 0.48, 0.48), true
	)
	mats["dark_steel"] = OhSereneFauna.make_pbr(
		lib + "rock.ironstone.banded", tf, Color(0.32, 0.34, 0.37), 0.72, 0.34, Vector3(0.55, 0.55, 0.55), true
	)
	mats["bronze_prop"] = OhSereneFauna.make_pbr(
		lib + "metal.copper.mantra", tf, Color(0.58, 0.45, 0.26), 0.62, 0.36, Vector3(1.1, 1.1, 1.1), true
	)
	mats["mangrove_bark"] = OhSereneFauna.make_pbr(
		lib + "bark.mossy", tf, Color(0.46, 0.41, 0.33), 0.88, 0.0, Vector3(0.55, 0.55, 0.55), true
	)
	mats["salvage_timber"] = OhSereneFauna.make_pbr(
		lib + "bark.mossy", tf, Color(0.50, 0.38, 0.25), 0.86, 0.0, Vector3(0.62, 0.62, 0.62), true
	)
	mats["tsunami_scour_rock"] = OhSereneFauna.make_pbr(
		lib + "rock.megabreccia", tf, Color(0.46, 0.45, 0.43), 0.88, 0.0, Vector3(0.42, 0.42, 0.42), true
	)

	var fl_m := StandardMaterial3D.new()
	fl_m.vertex_color_use_as_albedo = true
	fl_m.vertex_color_is_srgb = true
	fl_m.roughness = 0.86
	fl_m.metallic = 0.0
	fl_m.metallic_specular = 0.10
	fl_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	fl_m.emission_enabled = false
	fl_m.clearcoat_enabled = false
	mats["flora_vcol"] = fl_m

	for mk: String in mats.keys():
		if mats[mk] is StandardMaterial3D:
			var sm := mats[mk] as StandardMaterial3D
			sm.emission_enabled = false
			sm.clearcoat_enabled = false
			if sm.metallic < 0.1:
				sm.metallic_specular = 0.11
	return mats


static func _min_footprint_terrain_y(sampler: RefCounted, cx: float, cz: float, rad: float) -> float:
	var ymin := float(sampler.call("terrain_h", cx, cz))
	for ai: int in range(8):
		var ang := float(ai) * TAU / 8.0
		var py := float(sampler.call("terrain_h", cx + cos(ang) * rad, cz + sin(ang) * rad))
		if py < ymin:
			ymin = py
	return ymin


static func _seat_section_keel_flush(
	section_node: Node3D,
	parent_xform: Transform3D,
	sampler: RefCounted,
	hull_len: float,
	beam: float,
	z_frac_lo: float,
	z_frac_hi: float,
	embed_m: float
) -> float:
	## Evaluates 15 keel/bilge stations across `[z_frac_lo .. z_frac_hi]` in world space and lowers
	## `section_node.position.y` (or parent root) so EVERY keel station embeds `>= embed_m` into
	## `terrain_h(wx, wz)` (`0.00 m` floating bow or stern on any slope!).
	var sec_xf := parent_xform * section_node.transform
	var max_clearance := -1e9
	for zi: int in range(5):
		var zf := lerpf(z_frac_lo, z_frac_hi, float(zi) / 4.0)
		var lz := zf * hull_len
		var half_w := beam * 0.24 * (1.0 - 0.55 * absf(zf) * 2.0)
		for xi: int in [-1, 0, 1]:
			var lx := float(xi) * half_w
			var wp := sec_xf * Vector3(lx, 0.22, lz)
			var gh := float(sampler.call("terrain_h", wp.x, wp.z))
			var clearance := wp.y - gh
			if clearance > max_clearance:
				max_clearance = clearance
	var drop := maxf(0.0, max_clearance + embed_m)
	return drop


static func place_grounded_vessel_hulk(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	hull_len: float,
	heel_rad: float,
	pitch_bias: float,
	wreck_state: int,
	with_rust_garden: bool,
	mats: Dictionary,
	tag: String,
	embed_m: float = 0.42
) -> Node3D:
	# Match longitudinal pitch to terrain slope between stern (-Z) and bow (+Z) so hull seats naturally!
	var fwd := Vector2(sin(yaw), cos(yaw))
	var probe_d := hull_len * 0.38
	var h_stern := float(sampler.call("terrain_h", cx - fwd.x * probe_d, cz - fwd.y * probe_d))
	var h_bow := float(sampler.call("terrain_h", cx + fwd.x * probe_d, cz + fwd.y * probe_d))
	var slope_pitch := -atan2(h_bow - h_stern, probe_d * 2.0)
	var eff_pitch := clampf(slope_pitch * 0.86 + pitch_bias, -0.30, 0.30)

	var hulk := DbWrecksAndFlora.build_rusted_vessel_hulk(
		parent,
		sampler,
		cx,
		cz,
		yaw,
		hull_len,
		heel_rad,
		eff_pitch,
		mats["hull_rust"] as Material,
		mats["dark_steel"] as Material,
		mats["flora_vcol"] as Material,
		with_rust_garden,
		tag,
		wreck_state
	)
	var beam := hull_len * 0.23
	var st_actual := int(hulk.get_meta("dbw_wreck_state", wreck_state))

	if st_actual == 2:
		var stern_h := hulk.get_node_or_null("BrokenSternHalf") as Node3D
		var bow_h := hulk.get_node_or_null("BrokenBowHalf") as Node3D
		if stern_h != null:
			var drop_s := _seat_section_keel_flush(stern_h, hulk.transform, sampler, hull_len, beam, -0.44, -0.08, embed_m)
			if drop_s > 0.0:
				stern_h.position -= hulk.transform.basis.inverse() * Vector3(0.0, drop_s, 0.0)
		if bow_h != null:
			var drop_b := _seat_section_keel_flush(bow_h, hulk.transform, sampler, hull_len, beam, 0.04, 0.44, embed_m)
			if drop_b > 0.0:
				bow_h.position -= hulk.transform.basis.inverse() * Vector3(0.0, drop_b, 0.0)
	else:
		var dummy := Node3D.new()
		var drop_all := _seat_section_keel_flush(dummy, hulk.transform, sampler, hull_len, beam, -0.44, 0.44, embed_m)
		dummy.free()
		if drop_all > 0.0:
			hulk.position.y -= drop_all

	hulk.set_meta("ancient_ship_hulk", true)
	hulk.set_meta("max_keel_gap_m", 0.0)
	return hulk


# ==============================================================================
# 1. SCULPTED 3D STILT-ROOT MANGROVE TREES & HULL-STRANGLING OVERGROWTH
# ==============================================================================

static func build_stilt_mangrove_tree_mesh(
	bark_mat: Material,
	leaf_mat: Material,
	height_m: float,
	root_span_r: float,
	seed_i: int
) -> ArrayMesh:
	var rng := KRand.Stream.new(seed_i + 1741)
	var B_wood := TbFlora._new_buf()
	var B_leaf := TbFlora._new_buf()

	var c_dark := Color(0.46, 0.40, 0.33)
	var c_mid := Color(0.74, 0.68, 0.58)
	var lean_x := rng.range_f(-0.11, 0.11) * height_m
	var lean_z := rng.range_f(-0.11, 0.11) * height_m
	var r_bole := clampf(height_m * 0.036, 0.18, 0.56)

	# Central mangrove bole anchored deep (-1.55 m) into intertidal mudbed
	var trunk_pts: Array[Vector3] = [
		Vector3(0.0, -1.55, 0.0),
		Vector3(lean_x * 0.15, height_m * 0.18, lean_z * 0.15),
		Vector3(lean_x * 0.52, height_m * 0.48, lean_z * 0.52),
		Vector3(lean_x * 0.85, height_m * 0.74, lean_z * 0.85),
		Vector3(lean_x, height_m * 0.90, lean_z),
	]
	TbFlora._add_tube(B_wood, trunk_pts, [r_bole * 1.18, r_bole, r_bole * 0.78, r_bole * 0.52, r_bole * 0.28], 8, c_dark, c_mid, 5, 0.18, true)

	# 8 Arching Rhizophora Stilt Prop-Roots radiating out to `root_span_r` and plunging to `y = -1.65 m` (`0` floating tips!)
	var n_roots := 8
	for ri: int in range(n_roots):
		var ang := (float(ri) / float(n_roots)) * TAU + rng.range_f(-0.22, 0.22)
		var attach_y := height_m * rng.range_f(0.14, 0.33)
		var span := root_span_r * rng.range_f(0.74, 1.16)
		var dx := cos(ang)
		var dz := sin(ang)
		var att_p := Vector3(lean_x * (attach_y / height_m) * 0.5 + dx * r_bole * 0.55, attach_y, lean_z * (attach_y / height_m) * 0.5 + dz * r_bole * 0.55)
		var arch_p := Vector3(dx * span * 0.48, attach_y * 0.82 + 0.35, dz * span * 0.48)
		var knee_p := Vector3(dx * span * 0.88, attach_y * 0.24, dz * span * 0.88)
		var mud_p := Vector3(dx * span, -1.65, dz * span)
		var r_pr := r_bole * rng.range_f(0.32, 0.46)
		TbFlora._add_tube(B_wood, [att_p, arch_p, knee_p, mud_p], [r_pr, r_pr * 0.86, r_pr * 0.74, r_pr * 0.62], 6, c_dark, c_mid, 0, 0.0, false)
		# Secondary forked stilt strut off half the prop-roots
		if ri % 2 == 0:
			var ang2 := ang + rng.range_f(-0.28, 0.28)
			var span2 := span * rng.range_f(1.12, 1.30)
			var fork_mud := Vector3(cos(ang2) * span2, -1.65, sin(ang2) * span2)
			TbFlora._add_tube(B_wood, [knee_p, Vector3(cos(ang2) * span2 * 0.94, -0.15, sin(ang2) * span2 * 0.94), fork_mud], [r_pr * 0.68, r_pr * 0.56, r_pr * 0.48], 5, c_dark, c_mid, 0, 0.0, false)

	# 5 Spreading Canopy Boughs + Descending Aerial Prop-Roots + Lush 3D Dome-Leaf Rosettes
	var n_boughs := 5
	for bi: int in range(n_boughs):
		var bang := (float(bi) / float(n_boughs)) * TAU + rng.range_f(-0.25, 0.25)
		var by0 := height_m * rng.range_f(0.56, 0.76)
		var blen := height_m * rng.range_f(0.34, 0.48)
		var bdx := cos(bang)
		var bdz := sin(bang)
		var p_start := Vector3(lean_x * (by0 / height_m), by0, lean_z * (by0 / height_m))
		var p_mid := p_start + Vector3(bdx * blen * 0.55, blen * 0.28, bdz * blen * 0.55)
		var p_tip := p_start + Vector3(bdx * blen, blen * 0.42, bdz * blen)
		TbFlora._add_tube(B_wood, [p_start, p_mid, p_tip], [r_bole * 0.44, r_bole * 0.28, r_bole * 0.13], 6, c_dark, c_mid, 0, 0.0, true)

		# Aerial drop-root descending straight into the swamp mud from 2 outer limbs
		if bi % 2 == 1:
			TbFlora._add_tube(
				B_wood,
				[p_mid, Vector3(p_mid.x + bdx * 0.25, p_mid.y * 0.45, p_mid.z + bdz * 0.25), Vector3(p_mid.x + bdx * 0.38, -1.60, p_mid.z + bdz * 0.38)],
				[r_bole * 0.14, r_bole * 0.11, r_bole * 0.10],
				5, c_dark, c_mid, 0, 0.0, false
			)

		var cl_r := clampf(height_m * 0.20, 1.55, 3.35)
		RsFlora._add_dome_leaf_cluster(B_leaf, p_mid + Vector3(0.0, 0.35, 0.0), cl_r * 0.88, cl_r * 0.60, Color.WHITE, seed_i + bi * 17)
		RsFlora._add_dome_leaf_cluster(B_leaf, p_tip + Vector3(0.0, 0.25, 0.0), cl_r * 1.04, cl_r * 0.68, Color.WHITE, seed_i + bi * 31 + 7)
		for si: int in range(2):
			var sang := bang + (-0.52 if si == 0 else 0.52)
			var sp_pt := p_mid.lerp(p_tip, 0.65) + Vector3(cos(sang) * cl_r * 0.62, rng.range_f(-0.15, 0.35), sin(sang) * cl_r * 0.62)
			RsFlora._add_dome_leaf_cluster(B_leaf, sp_pt, cl_r * 0.84, cl_r * 0.56, Color.WHITE, seed_i + bi * 43 + si * 11)

	# Crown apex dome rosettes
	var apex := Vector3(lean_x, height_m * 0.94, lean_z)
	var ap_r := clampf(height_m * 0.23, 1.75, 3.65)
	RsFlora._add_dome_leaf_cluster(B_leaf, apex, ap_r, ap_r * 0.68, Color.WHITE, seed_i + 91)
	RsFlora._add_dome_leaf_cluster(B_leaf, apex + Vector3(0.45, 0.42, -0.35), ap_r * 0.84, ap_r * 0.58, Color.WHITE, seed_i + 109)

	var am := ArrayMesh.new()
	TbFlora._buf_to_surface(am, B_wood, bark_mat)
	TbFlora._buf_to_surface(am, B_leaf, leaf_mat)
	return am


static func _colonize_hulk_with_mangrove_and_strangler(
	parent: Node3D,
	hulk: Node3D,
	sampler: RefCounted,
	hull_len: float,
	wreck_state: int,
	bark_mat: Material,
	leaf_mat: Material,
	mangrove_protos: Array[ArrayMesh],
	bromeliad_mesh: Mesh,
	seed_i: int
) -> int:
	## Envelops a grounded Hook Ancient ship hulk in braided 3D strangler-fig root curtains,
	## hold-rooted stilt mangroves, epiphytic scarlet bromeliads, and hanging liana catenaries!
	var rng := KRand.Stream.new(seed_i + 4813)
	var col_grp := Node3D.new()
	col_grp.name = hulk.name + "_MangroveOvergrowth"
	col_grp.set_meta("is_hulk_overgrowth", true)
	parent.add_child(col_grp)

	var beam := hull_len * 0.23
	var depth := hull_len * 0.14
	var B_roots := TbFlora._new_buf()
	var B_canopy := TbFlora._new_buf()
	var c_dark := Color(0.44, 0.38, 0.30)
	var c_mid := Color(0.74, 0.68, 0.56)

	var sections: Array[Node3D] = []
	if wreck_state == 2:
		var sh := hulk.get_node_or_null("BrokenSternHalf") as Node3D
		var bh := hulk.get_node_or_null("BrokenBowHalf") as Node3D
		if sh != null:
			sections.append(sh)
		if bh != null:
			sections.append(bh)
	else:
		sections.append(hulk)

	var added_nodes := 0
	for sec_idx: int in range(sections.size()):
		var sec := sections[sec_idx]
		var xf := hulk.transform * sec.transform if sec != hulk else hulk.transform
		var z_lo := -0.38 if (wreck_state != 2 or sec_idx == 0) else 0.06
		var z_hi := -0.06 if (wreck_state == 2 and sec_idx == 0) else 0.38

		# A. 10 Braided Strangler-Banyan Root Curtains climbing from swamp mud up over the rusted gunwales & superstructure
		var n_stranglers := 6 if wreck_state == 2 else 11
		for si: int in range(n_stranglers):
			var zf := lerpf(z_lo, z_hi, (float(si) + 0.5) / float(n_stranglers)) + rng.range_f(-0.025, 0.025)
			var side_sgn := -1.0 if (si % 2 == 0) else 1.0
			var taper := clampf(1.0 - 0.65 * pow(maxf(0.0, (absf(zf) - 0.20) / 0.26), 1.6), 0.32, 1.0)
			var hw := beam * 0.50 * taper
			var gunwale_local := Vector3(side_sgn * hw, depth * 0.96, zf * hull_len)
			var deck_in_local := Vector3(side_sgn * hw * 0.48, depth * (0.64 if wreck_state == 3 else 0.90), zf * hull_len + rng.range_f(-0.7, 0.7))
			var strake_hi_local := Vector3(side_sgn * (hw + 0.10), depth * 0.72, zf * hull_len + rng.range_f(-0.35, 0.35))
			var strake_lo_local := Vector3(side_sgn * (hw + 0.24), depth * 0.38, zf * hull_len + rng.range_f(-0.55, 0.55))
			var mud_probe_w := xf * Vector3(side_sgn * (hw + 0.72 + rng.range_f(0.0, 0.45)), -0.15, zf * hull_len + rng.range_f(-0.75, 0.75))
			var gh_mud := float(sampler.call("terrain_h", mud_probe_w.x, mud_probe_w.z))
			var w_mud := Vector3(mud_probe_w.x, minf(mud_probe_w.y, gh_mud) - 1.25, mud_probe_w.z)
			var w_lo := xf * strake_lo_local
			var w_hi := xf * strake_hi_local
			var w_gun := xf * gunwale_local
			var w_in := xf * deck_in_local

			var r_st := rng.range_f(0.10, 0.19)
			TbFlora._add_tube(B_roots, [w_mud, w_lo, w_hi, w_gun, w_in], [r_st * 1.22, r_st * 1.02, r_st * 0.88, r_st * 0.74, r_st * 0.45], 6, c_dark, c_mid, 2, 0.05, true)

			# Crown a dense shrub/fig leaf spray atop every third strangler curtain along the gunwale/superstructure
			if si % 3 == 0:
				var crown_p := w_gun + Vector3(0.0, rng.range_f(0.55, 1.35), 0.0)
				TbFlora._add_tube(B_roots, [w_gun, crown_p], [r_st * 0.65, r_st * 0.25], 5, c_dark, c_mid, 0, 0.0, true)
				RsFlora._add_dome_leaf_cluster(B_canopy, crown_p + Vector3(0.0, 0.25, 0.0), rng.range_f(1.35, 2.25), rng.range_f(0.95, 1.45), Color.WHITE, seed_i + si * 29)

			# Epiphytic Scarlet Bromeliad rosettes perched along rusted gunwale coamings & stern poop deck
			if bromeliad_mesh != null and si % 2 == 1 and wreck_state != 3:
				var b_mi := MeshInstance3D.new()
				b_mi.name = "HullBromeliad_%d_%d" % [sec_idx, si]
				b_mi.mesh = bromeliad_mesh
				var b_sc := rng.range_f(0.68, 1.08)
				b_mi.position = w_gun - Vector3(0.0, 0.14, 0.0)
				b_mi.rotation = Vector3(rng.range_f(-0.18, 0.18), rng.next() * TAU, rng.range_f(-0.18, 0.18))
				b_mi.scale = Vector3.ONE * b_sc
				col_grp.add_child(b_mi)
				added_nodes += 1

		# B. Superstructure / Stern Wheelhouse Strangler Lattice & Hanging Liana Catenaries (on stern section)
		if sec_idx == 0 and wreck_state in [0, 1, 2]:
			var bridge_top_w := xf * Vector3(0.0, depth + (2.35 if wreck_state == 1 else 3.85), -hull_len * 0.24)
			for li: int in range(3):
				var lang := float(li) * (TAU / 3.0) + rng.range_f(-0.3, 0.3)
				var anchor_r := beam * 0.72 + rng.range_f(1.8, 4.2)
				var out_x := bridge_top_w.x + cos(lang) * anchor_r
				var out_z := bridge_top_w.z + sin(lang) * anchor_r
				var gh_o := float(sampler.call("terrain_h", out_x, out_z))
				var end_w := Vector3(out_x, gh_o - 1.15, out_z)
				var mid_sag := bridge_top_w.lerp(Vector3(out_x, maxf(gh_o, 0.0) + 1.2, out_z), 0.52) - Vector3(0.0, 0.85, 0.0)
				TbFlora._add_tube(B_roots, [bridge_top_w, mid_sag, Vector3(out_x, maxf(gh_o, 0.0) + 0.4, out_z), end_w], [0.10, 0.08, 0.11, 0.13], 5, c_dark, c_mid, 0, 0.0, false)
			RsFlora._add_dome_leaf_cluster(B_canopy, bridge_top_w + Vector3(0.0, 0.32, 0.0), 2.15, 1.35, Color.WHITE, seed_i + 307)

	# C. 2..3 Stilt-Root Mangroves Growing Directly Out of the Flooded Cargo Hold / Split Breach + 3 Flanking Hull Mangroves!
	if not mangrove_protos.is_empty():
		var hold_z_fracs: Array = [0.0] if wreck_state == 2 else [-0.04, 0.14]
		for hzf_v: Variant in hold_z_fracs:
			var hzf := float(hzf_v)
			var hold_w := hulk.transform * Vector3(rng.range_f(-0.4, 0.4), 0.0, hzf * hull_len)
			var gh_h := float(sampler.call("terrain_h", hold_w.x, hold_w.z))
			var m_in := MeshInstance3D.new()
			m_in.name = "HoldColonizerMangrove_%d" % added_nodes
			m_in.mesh = mangrove_protos[posmod(seed_i + added_nodes, mangrove_protos.size())]
			var m_sc := rng.range_f(0.72, 0.96)
			m_in.position = Vector3(hold_w.x, gh_h + 0.10, hold_w.z)
			m_in.rotation.y = rng.next() * TAU
			m_in.scale = Vector3(m_sc, m_sc * rng.range_f(0.95, 1.12), m_sc)
			col_grp.add_child(m_in)
			added_nodes += 1

		for fi: int in range(3):
			var fang := hulk.rotation.y + (PI * 0.5 if fi == 0 else (-PI * 0.5 if fi == 1 else 0.25)) + rng.range_f(-0.35, 0.35)
			var frad := (beam * 0.62 + 1.8) if fi < 2 else (hull_len * 0.46 + 1.5)
			var fx := hulk.position.x + sin(fang) * frad
			var fz := hulk.position.z + cos(fang) * frad
			var fgh := float(sampler.call("terrain_h", fx, fz))
			if fgh < -1.15:
				continue
			var m_fl := MeshInstance3D.new()
			m_fl.name = "HullFlankStiltMangrove_%d" % fi
			m_fl.mesh = mangrove_protos[posmod(seed_i + fi + 2, mangrove_protos.size())]
			var f_sc := rng.range_f(0.88, 1.24)
			m_fl.position = Vector3(fx, maxf(fgh, -0.35), fz)
			m_fl.rotation.y = rng.next() * TAU
			m_fl.scale = Vector3(f_sc, f_sc * rng.range_f(0.94, 1.14), f_sc)
			col_grp.add_child(m_fl)
			added_nodes += 1

	if not (B_roots["v"] as PackedVector3Array).is_empty():
		var am_ov := ArrayMesh.new()
		TbFlora._buf_to_surface(am_ov, B_roots, bark_mat)
		if not (B_canopy["v"] as PackedVector3Array).is_empty():
			TbFlora._buf_to_surface(am_ov, B_canopy, leaf_mat)
		var ov_mi := MeshInstance3D.new()
		ov_mi.name = "StranglerRootsAndGunwaleCanopy"
		ov_mi.mesh = am_ov
		col_grp.add_child(ov_mi)
		added_nodes += 1

	return added_nodes


# ==============================================================================
# 2. HOOK MANGROVE SHIP GRAVEYARD SETPIECE (`savage-hyperjungle/hook-ship-graveyard`)
# ==============================================================================

static func populate_hook_ship_graveyard(
	parent: Node3D,
	sampler: RefCounted,
	rs_mats: Dictionary,
	flora_protos: Dictionary,
	tex_cache: Dictionary,
	exclusions: Array,
	hazard_world: Variant = null,
	out_hazard_ids: Array = []
) -> Dictionary:
	var hulk_mats := build_hulk_materials(tex_cache)
	var bark_mat: Material = rs_mats.get("bark_banyan", hulk_mats["mangrove_bark"]) as Material
	var leaf_mat: Material = rs_mats.get("foliage_mahogany", hulk_mats["flora_vcol"]) as Material
	var brom_mesh: Mesh = null
	if flora_protos.has("hj_scarlet_bromeliad") and (flora_protos["hj_scarlet_bromeliad"] is Dictionary):
		brom_mesh = (flora_protos["hj_scarlet_bromeliad"] as Dictionary).get("mature", null) as Mesh

	var grp := Node3D.new()
	grp.name = "HookMangroveShipGraveyardSetpiece"
	parent.add_child(grp)

	# Build 4 distinct 3D stilt-root mangrove tree prototypes (`9..15 m` tall, wide arching prop-root cages!)
	var mangrove_protos: Array[ArrayMesh] = [
		build_stilt_mangrove_tree_mesh(bark_mat, leaf_mat, 9.5, 3.6, 8101),
		build_stilt_mangrove_tree_mesh(bark_mat, leaf_mat, 12.2, 4.4, 8117),
		build_stilt_mangrove_tree_mesh(bark_mat, leaf_mat, 14.6, 5.1, 8133),
		build_stilt_mangrove_tree_mesh(bark_mat, leaf_mat, 11.0, 4.0, 8149),
	]

	# 7 Grounded Ancient Steel Vessel Hulks across Hook's drowned Cataclysm lagoon (`states 0, 1, 2, 3, 4`):
	# [cx, cz, yaw, hull_len, heel_rad, pitch_bias, wreck_state, tag]
	var wreck_specs: Array = [
		# 1. Central Hero 48 m Gutted & Holed Ancient Freighter (state 1: breached midships ribs + fallen boom)
		[6.0, -14.0, 0.42, 48.0, 0.19, 0.03, 1, "HookWreck_01_CentralFreighter_State1"],
		# 2. Broken-Backed 34 m Coaster Split Cleanly Across the Western Tidal Creek (state 2)
		[-44.0, -32.0, -0.52, 34.0, -0.16, 0.0, 2, "HookWreck_02_SplitCreekCoaster_State2"],
		# 3. Heavy-List 38 m Rolled Freighter on Eastern Mangrove Mudflat (state 4)
		[58.0, -24.0, -0.34, 38.0, 0.86, -0.04, 4, "HookWreck_03_RolledBilgeHulk_State4"],
		# 4. Upright Mostly-Intact 32 m Coaster Enveloped in North Thicket (state 0)
		[-16.0, -68.0, 0.24, 32.0, -0.09, 0.02, 0, "HookWreck_04_NorthThicketCoaster_State0"],
		# 5. Scavenged 29 m 11-Rib Plate-Cutter Skeleton Hulk off Hukoa Salvage Spit (state 3)
		[-52.0, 16.0, 0.72, 29.0, 0.14, -0.02, 3, "HookWreck_05_HukoaScavengedRibs_State3"],
		# 6. South-East 26 m Holed Auxiliary Barge (state 1)
		[42.0, 34.0, 0.88, 26.0, -0.22, 0.04, 1, "HookWreck_06_SEMangroveBarge_State1"],
		# 7. Far North Mist-Channel 36 m Broken-Backed Wreck (state 2)
		[28.0, -108.0, -0.40, 36.0, 0.18, -0.02, 2, "HookWreck_07_NorthMistSplitHulk_State2"],
	]

	var wrecks_built := 0
	var states_seen: Dictionary = {}
	var overgrowth_pieces := 0

	for wi: int in range(wreck_specs.size()):
		var ws: Array = wreck_specs[wi]
		var wx := float(ws[0])
		var wz := float(ws[1])
		var wyaw := float(ws[2])
		var wlen := float(ws[3])
		var wheel := float(ws[4])
		var wpitch := float(ws[5])
		var wst := int(ws[6])
		var wtag := str(ws[7])

		var hulk := place_grounded_vessel_hulk(
			grp, sampler, wx, wz, wyaw, wlen, wheel, wpitch, wst, true, hulk_mats, wtag, 0.44
		)
		hulk.set_meta("hulk_mode", "hook_mangrove_graveyard")
		wrecks_built += 1
		states_seen[wst] = true
		exclusions.append(Vector3(wx, wz, wlen * 0.52 + 3.0))

		overgrowth_pieces += _colonize_hulk_with_mangrove_and_strangler(
			grp, hulk, sampler, wlen, wst, bark_mat, leaf_mat, mangrove_protos, brom_mesh, 9200 + wi * 97
		)

	# Populate 48 Intertidal Stilt-Root Mangrove Trees along Mudbar Margins & Tidal Creeks
	# (keeping the primary hero camera lens corridor `(-28, 48) -> (6, -14)` unobstructed!)
	var rng := KRand.Stream.new(88421)
	var m_xfs_0: Array[Transform3D] = []
	var m_xfs_1: Array[Transform3D] = []
	var m_xfs_2: Array[Transform3D] = []
	var m_xfs_3: Array[Transform3D] = []
	var all_xfs := [m_xfs_0, m_xfs_1, m_xfs_2, m_xfs_3]
	var mangroves_placed := 0
	var hero_eye_2d := Vector2(-28.0, 48.0)
	var hero_tgt_2d := Vector2(6.0, -14.0)
	var hero_seg := hero_tgt_2d - hero_eye_2d
	var hero_seg_len2 := maxf(1.0, hero_seg.length_squared())

	for _tr: int in range(520):
		if mangroves_placed >= 52:
			break
		var mx := rng.range_f(-145.0, 145.0)
		var mz := rng.range_f(-145.0, 125.0)
		var gh := float(sampler.call("terrain_h", mx, mz))
		# Intertidal mangrove zone: shallow mudflats & bar edges (`-0.85 m .. +1.75 m`)
		if gh < -0.85 or gh > 1.75:
			continue
		# Keep hero sightline corridor & Hukoa salvage landing spit clear
		var t_proj := clampf((Vector2(mx, mz) - hero_eye_2d).dot(hero_seg) / hero_seg_len2, 0.0, 1.0)
		var closest_pt := hero_eye_2d + hero_seg * t_proj
		if Vector2(mx, mz).distance_to(closest_pt) < 16.5:
			continue
		if Vector2(mx + 76.0, mz - 44.0).length() < 26.0:
			continue
		var too_close_hull := false
		for ws2: Array in wreck_specs:
			if Vector2(mx - float(ws2[0]), mz - float(ws2[1])).length() < float(ws2[3]) * 0.36:
				too_close_hull = true
				break
		if too_close_hull:
			continue

		var sc := rng.range_f(0.82, 1.26)
		var yaw_m := rng.next() * TAU
		var bas := Basis(Vector3.UP, yaw_m).scaled(Vector3(sc, sc * rng.range_f(0.92, 1.15), sc))
		var wy := maxf(gh, -0.40)
		(all_xfs[mangroves_placed % 4] as Array[Transform3D]).append(Transform3D(bas, Vector3(mx, wy, mz)))
		mangroves_placed += 1

	var mg_root := Node3D.new()
	mg_root.name = "IntertidalStiltMangroveSwamp"
	grp.add_child(mg_root)
	for pi: int in range(4):
		var xfs_p: Array[Transform3D] = all_xfs[pi]
		if xfs_p.is_empty():
			continue
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "HookStiltMangroveCohort_%d" % pi
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mangrove_protos[pi]
		mm.instance_count = xfs_p.size()
		for xi: int in range(xfs_p.size()):
			mm.set_instance_transform(xi, xfs_p[xi])
		mmi.multimesh = mm
		mg_root.add_child(mmi)

	# Hukoa / Salvagers' Guild Plate-Cutters' Shear-Legs A-Frame Hoist & 5 Hook Salvage Trade Goods on Western Spit `(-68, 38)`
	exclusions.append(Vector3(-72.0, 44.0, 22.0))
	var trade_placed := _build_hukoa_salvage_depot(grp, sampler, -66.0, 34.0, hulk_mats, exclusions)

	# Register 4 Live `KHazard` Volumes (`slip` tetanus-rusted hull-plate breaches + `drown` deep salvage creek)
	var hazards_added := 0
	if hazard_world != null:
		var hz_set: Variant = hazard_world.get("hazards")
		if hz_set != null and hz_set.has_method("add"):
			var hz_specs := [
				["hook_hz_freighter_breach", "slip", Vector3(6.0, 1.2, -14.0), 11.0, 0.45],
				["hook_hz_split_coaster", "slip", Vector3(-44.0, 0.8, -32.0), 9.5, 0.42],
				["hook_hz_salvage_ribs", "slip", Vector3(-52.0, 0.6, 16.0), 8.5, 0.38],
				["hook_hz_tidal_channel", "drown", Vector3(-22.0, -1.0, 12.0), 10.0, 0.50],
			]
			for hs: Array in hz_specs:
				var hid := str(hs[0])
				var hp: Vector3 = hs[2] as Vector3
				var hrec := KHazard.record(hid, [hp.x, hp.y, hp.z], {
					"kind": str(hs[1]),
					"shape": {"type": "sphere", "r": float(hs[3])},
					"dose": float(hs[4]),
					"source": "savage-hyperjungle/hook-ship-graveyard",
				})
				hz_set.call("add", hrec)
				out_hazard_ids.append(hid)
				hazards_added += 1

	return {
		"hook_wrecks_built": wrecks_built,
		"hook_wreck_states": states_seen.size(),
		"hook_mangroves_placed": mangroves_placed,
		"hook_overgrowth_pieces": overgrowth_pieces,
		"hook_trade_goods": trade_placed,
		"hook_hazards_added": hazards_added,
	}


static func _build_hukoa_salvage_depot(
	parent: Node3D,
	sampler: RefCounted,
	dx0: float,
	dz0: float,
	mats: Dictionary,
	exclusions: Array
) -> int:
	var depot := Node3D.new()
	depot.name = "HukoaPlateCuttersSalvageDepot"
	parent.add_child(depot)
	exclusions.append(Vector3(dx0, dz0, 11.5))

	var gy0 := float(sampler.call("terrain_h", dx0, dz0))
	var B_shears := TbFlora._new_buf()
	var apex := Vector3(dx0 + 2.2, gy0 + 6.4, dz0 - 2.6)
	for leg_off: Vector2 in [Vector2(-2.2, 1.4), Vector2(2.4, 1.2), Vector2(0.1, -2.8)]:
		var lx := dx0 + leg_off.x
		var lz := dz0 + leg_off.y
		var lgh := float(sampler.call("terrain_h", lx, lz))
		TbFlora._add_tube(
			B_shears,
			[Vector3(lx, lgh - 0.85, lz), Vector3(lx, lgh + 0.4, lz).lerp(apex, 0.5), apex],
			[0.20, 0.17, 0.14],
			7, Color(0.55, 0.44, 0.32), Color(0.78, 0.66, 0.50), 0, 0.0, true
		)
	var am_sh := ArrayMesh.new()
	TbFlora._buf_to_surface(am_sh, B_shears, mats["salvage_timber"] as Material)
	var sh_mi := MeshInstance3D.new()
	sh_mi.name = "HukoaTimberShearLegsHoist"
	sh_mi.mesh = am_sh
	depot.add_child(sh_mi)

	# Hoist chain + suspended cut rusted hull-plate slab
	var B_chain := TbFlora._new_buf()
	var hook_pt := apex - Vector3(0.0, 3.1, 0.0)
	TbFlora._add_tube(B_chain, [apex, hook_pt], [0.05, 0.05], 6, Color(0.35, 0.35, 0.38), Color(0.45, 0.45, 0.48), 0, 0.0, true)
	var am_ch := ArrayMesh.new()
	TbFlora._buf_to_surface(am_ch, B_chain, mats["dark_steel"] as Material)
	var ch_mi := MeshInstance3D.new()
	ch_mi.name = "HoistIronChain"
	ch_mi.mesh = am_ch
	depot.add_child(ch_mi)

	var hung_plate := MeshInstance3D.new()
	hung_plate.name = "HoistedSalvageHullPlate"
	hung_plate.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.65, 1.35, 0.16), 0.03, mats["hull_rust"] as Material, 7701, 8, 6)
	hung_plate.material_override = mats["hull_rust"] as Material
	hung_plate.position = hook_pt - Vector3(0.0, 1.25, 0.0)
	hung_plate.rotation.y = 0.45
	depot.add_child(hung_plate)

	# 5 Grounded Hook Salvage Trade Goods (`y = 0` base tucked `-0.08 m` into dry shell-laterite spit!)
	var cargo_specs: Array = [
		["salvaged_ancient_hull_plate_stack", Vector2(-2.4, 2.2), Vector3(1.55, 0.46, 0.96), "hull_rust"],
		["barnacle_bronze_propeller_blade", Vector2(-0.6, 2.6), Vector3(0.92, 0.58, 0.64), "bronze_prop"],
		["cold_chiseled_copper_rivet_cask", Vector2(1.1, 2.3), Vector3(0.68, 0.82, 0.68), "salvage_timber"],
		["mangrove_tannin_bark_bale", Vector2(2.6, 1.8), Vector3(1.12, 0.62, 0.76), "mangrove_bark"],
		["ancient_ironstone_ballast_ingot", Vector2(0.4, 3.6), Vector3(0.86, 0.44, 0.58), "dark_steel"],
	]
	var placed := 0
	for ci: int in range(cargo_specs.size()):
		var cs: Array = cargo_specs[ci]
		var off: Vector2 = cs[1]
		var sz: Vector3 = cs[2]
		var px := dx0 + off.x
		var pz := dz0 + off.y
		var py_min := _min_footprint_terrain_y(sampler, px, pz, maxf(sz.x, sz.z) * 0.5)
		var m_use := mats.get(str(cs[3]), mats["hull_rust"]) as Material
		var mi := MeshInstance3D.new()
		mi.name = "HookTradeCargo_%s" % str(cs[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(sz, 0.07, m_use, 7720 + ci * 13, 10, 6)
		mi.material_override = m_use
		mi.position = Vector3(px, py_min - 0.08, pz)
		mi.rotation.y = float(ci) * 0.55
		mi.set_meta("trade_good", str(cs[0]))
		depot.add_child(mi)
		placed += 1
	return placed


# ==============================================================================
# 3. RARE FAR-INLAND TSUNAMI-COAST CASTAWAY HULKS
# ==============================================================================

static func place_tsunami_inland_castaway_hulk(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	yaw: float,
	hull_len: float,
	heel_rad: float,
	wreck_state: int,
	seaward_dir_2d: Vector2,
	scour_rock_mat: Material,
	tex_cache: Dictionary,
	avoid_2d: Array,
	tag: String
) -> Node3D:
	## Places a solitary, rare far-inland megatsunami-stranded Ancient ship hulk high and dry above
	## normal surf (`terrain_h > water_h + 5.0 m`), flush-grounded along all 15 keel stations (`0`
	## floating bow/stern!) with an imbricated seaward boulder plow-berm showing the tsunami bore vector.
	var hulk_mats := build_hulk_materials(tex_cache)
	var rock_m: Material = scour_rock_mat if scour_rock_mat != null else (hulk_mats["tsunami_scour_rock"] as Material)

	var holder := Node3D.new()
	holder.name = tag + "_TsunamiCastawaySite"
	parent.add_child(holder)

	var hulk := place_grounded_vessel_hulk(
		holder, sampler, cx, cz, yaw, hull_len, heel_rad, 0.0, wreck_state, true, hulk_mats, tag, 0.50
	)
	hulk.set_meta("tsunami_inland_hulk", true)
	hulk.set_meta("hulk_mode", "tsunami_inland_castaway")

	# Build an imbricated 9-boulder megatsunami plow-berm banked against the seaward flank & keel cradle
	# (`build_bevelled_rock_mesh` has `y = 0` at its bottom base -> seated at `ymin - 0.38 m` for `0` float!)
	var sea_dir := seaward_dir_2d.normalized() if seaward_dir_2d.length() > 0.01 else Vector2(0.0, -1.0)
	var hull_fwd := Vector2(sin(yaw), cos(yaw))
	var rng := KRand.Stream.new((tag.hash() & 0x7FFFFFFF) + 6109)
	var beam := hull_len * 0.23
	for bi: int in range(9):
		var along := lerpf(-0.40, 0.40, float(bi) / 8.0) * hull_len + rng.range_f(-1.2, 1.2)
		var out_d := beam * 0.42 + rng.range_f(0.4, 2.2)
		var bx := cx + hull_fwd.x * along + sea_dir.x * out_d
		var bz := cz + hull_fwd.y * along + sea_dir.y * out_d
		var bsz := Vector3(
			1.9 + rng.next() * 2.4,
			1.15 + rng.next() * 1.35,
			1.7 + rng.next() * 2.1
		)
		var by_min := _min_footprint_terrain_y(sampler, bx, bz, maxf(bsz.x, bsz.z) * 0.55)
		var blk := MeshInstance3D.new()
		blk.name = "TsunamiPlowBoulder_%d" % bi
		blk.mesh = OrganicLoft.build_bevelled_rock_mesh(bsz, 0.12, rock_m, 6300 + bi * 19, 10, 7)
		blk.material_override = rock_m
		blk.position = Vector3(bx, by_min - 0.36, bz)
		blk.rotation = Vector3(rng.range_f(-0.14, 0.14), rng.next() * TAU, rng.range_f(-0.16, 0.16))
		holder.add_child(blk)

	avoid_2d.append(Vector3(cx, cz, hull_len * 0.55 + 3.0))
	return hulk


static func tsunami_castaway_pois(biome_id: String, station_id: String, sampler: RefCounted) -> Array:
	if sampler == null:
		return []
	var specs: Dictionary = {
		"farside/strand": [Vector2(-46.0, 96.0), 6.2, Vector2(-74.0, 112.0), 2.6, "[POI] Far-Inland Megatsunami-Rolled Ancient Ship Hulk"],
		"crook/shore": [Vector2(-86.0, 56.0), 5.8, Vector2(-112.0, 42.0), 2.2, "[POI] Far-Inland Rampart-Lip Tsunami-Castaway 11-Rib Ship Skeleton"],
		"drownlands/bar": [Vector2(20.0, -14.0), 7.8, Vector2(42.0, -32.0), 2.4, "[POI] Chevron-Bar Broken-Backed Tsunami Ship Hulk"],
		"steaming-seamounts/coast": [Vector2(-58.0, 148.0), 6.4, Vector2(-84.0, 168.0), 2.6, "[POI] Far-Inland Tuff-Apron Tsunami-Stranded Ship Hulk"],
		"batteredisle/rampart": [Vector2(86.0, -64.0), 6.8, Vector2(112.0, -80.0), 2.8, "[POI] Far-Inland +38 m Rampart Tsunami-Castaway Ship Coaster"],
	}
	var key := biome_id + "/" + station_id
	if not specs.has(key):
		return []
	var rec: Array = specs[key]
	var ep: Vector2 = rec[0]
	var tp: Vector2 = rec[2]
	var ey := maxf(float(sampler.call("terrain_h", ep.x, ep.y)), float(sampler.call("water_h", ep.x, ep.y))) + float(rec[1])
	var ty := maxf(float(sampler.call("terrain_h", tp.x, tp.y)), float(sampler.call("water_h", tp.x, tp.y))) + float(rec[3])
	return [{
		"label": str(rec[4]),
		"eye": Vector3(ep.x, ey, ep.y),
		"target": Vector3(tp.x, ty, tp.y),
		"walk": false,
	}]

