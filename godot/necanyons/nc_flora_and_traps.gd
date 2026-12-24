extends RefCounted
## NE Canyons ("ne rim") 20-Species 5-Stage Flora (17 Native incl. 7 Sub-Lethal 1.9 atm `KTRAPS`
## Carnivores + 3 Canyon-Floor Emergent Hypertrees), Nocturnal Cold Blue-Green `[0.45, 1.0, 0.62]`
## `monkeycup` Peristome Lures + Localized `OmniLight3D` Pools & Fireflies, Ontogenetic `turncoat`
## Switch, Clonal Hollow `ringgrass` Rings, Cliff-Lacing `stackfig` Roots, 285 m Headwall-Seated
## Waterfall, Sculpted 30-38 m Sandstone Arches, Hydrated Kits & 5 Trade Goods
## (`godot/necanyons/nc_flora_and_traps.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KCombatBestiary := preload("res://krator/combat/kcombat_bestiary.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const SPECIES_LIST: Array[String] = [
	# 10 Native Woody & Ground Guilds
	"fanpalm", "stackfig", "flametip", "emberplum", "treelily",
	"rockbottle", "fonio", "ringgrass", "seepfern", "carnmoss",
	# 7 Sub-Lethal 1.9 atm `KTRAPS` Carnivores
	"rimdew", "sunpitcher", "monkeycup", "clapjaw", "yellowtube",
	"turncoat", "potholewort",
	# 3 Emergent Canyon-Floor Hypertrees (`canyons`, `benches`, `savanna` creek)
	"prismgum", "mahogany", "kapok",
]

const CARNIVORE_SPECIES: Array[String] = [
	"rimdew", "sunpitcher", "monkeycup", "clapjaw", "yellowtube", "turncoat", "potholewort",
]

const STAGE_SCALES: Array[float] = [0.24, 0.46, 0.72, 1.00, 1.28]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_w: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-5 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func build_all_species_prototypes(flora_mat: Material, monkeycup_lure_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in SPECIES_LIST:
		var stages: Array[ArrayMesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat, monkeycup_lure_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("nc")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(protos, KLPlantSwap.keys_for(lp_keys, "nc."), "nc", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material, lure_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var salt := sp.hash() + stg * 29

	if sp == "ringgrass":
		# Clonal spinifex ring senescence: solid green dome in stages 0-1 -> HOLLOW open clonal ring around dead straw center in stages 2-4!
		var c_grn0 := OrganicLoft.srgb(0.28, 0.44, 0.16)
		var c_grn1 := OrganicLoft.srgb(0.56, 0.64, 0.26)
		var c_strw := OrganicLoft.srgb(0.52, 0.44, 0.26)
		if stg <= 1:
			var nb := 12 + stg * 4
			for bi: int in range(nb):
				var a := float(bi) * 2.39996
				var d := Vector3(cos(a), 0.0, sin(a))
				OrganicLoft.append_blade_or_petal_to_st(st, d * (0.06 * sc), d, 0.42 * sc, 0.08 * sc, 0.48 * sc, 0.14 * sc, c_grn0, c_grn1)
		else:
			var ring_r := (0.62 + float(stg - 2) * 0.34)
			var n_clumps := 14 + (stg - 2) * 5
			for ci: int in range(n_clumps):
				var ca := float(ci) / float(n_clumps) * TAU
				var cpos := Vector3(cos(ca) * ring_r, 0.0, sin(ca) * ring_r)
				for bi2: int in range(4):
					var ba := ca + (float(bi2) - 1.5) * 0.48
					var bd := Vector3(cos(ba), 0.0, sin(ba))
					OrganicLoft.append_blade_or_petal_to_st(st, cpos, bd, 0.46, 0.09, 0.54, 0.18, c_grn0, c_grn1)
			# Low dead straw mulch ring remnant inside center (`y < 0.09 m`, leaving hollow center clearly legible!)
			OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.03, 0.0), ring_r * 0.48, 0.05, c_strw * 0.8, c_strw, salt, 4)

	elif sp == "turncoat":
		# ONTOGENETIC SWITCH (`PLAN.md` §6):
		#   Stages 0-1: Rust-crimson sticky glandular `flypaper` carnivore ground rosette!
		#   Stages 2-4: Non-carnivorous 10-22 m emerald-green hooked canopy liana!
		if stg <= 1:
			var n_lvs := 9 + stg * 3
			var c_b := OrganicLoft.srgb(0.46, 0.10, 0.08)
			var c_t := OrganicLoft.srgb(0.78, 0.22, 0.14)
			for li: int in range(n_lvs):
				var a := float(li) / float(n_lvs) * TAU + float(stg) * 0.4
				var d := Vector3(cos(a), 0.0, sin(a))
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.02, 0.0), d, 0.65 * (0.7 + 0.3 * float(stg)), 0.16, 0.22, 0.12, c_b, c_t)
		else:
			var lh := 7.5 + float(stg - 2) * 5.2
			var c_st := OrganicLoft.srgb(0.26, 0.22, 0.14)
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			var cols: Array[Color] = []
			for si: int in range(6):
				var u := float(si) / 5.0
				pts.append(Vector3(sin(u * 5.2) * 0.45, -0.15 + u * lh, cos(u * 5.2) * 0.45))
				rads.append(lerpf(0.11, 0.045, u))
				cols.append(c_st)
			OrganicLoft.append_tube_to_st(st, pts, rads, cols, 9, 2)
			var c_in := OrganicLoft.srgb(0.16, 0.40, 0.15)
			var c_out := OrganicLoft.srgb(0.32, 0.60, 0.22)
			for ki: int in range(1, 6):
				OrganicLoft.append_foliage_cluster_to_st(st, pts[ki], 0.85, 0.52, c_in, c_out, salt + ki * 11, 5)

	elif sp == "clapjaw":
		# 35 cm hinged crimson-interior snap-trap rosettes with marginal teeth CONTINUOUSLY ROOTED inside jaw lips (`0` floating hairs!)
		var n_traps := 3 + stg
		var c_leaf := OrganicLoft.srgb(0.24, 0.44, 0.14)
		var c_jaw := OrganicLoft.srgb(0.72, 0.12, 0.14)
		var c_tooth := OrganicLoft.srgb(0.84, 0.72, 0.44)
		for ti: int in range(n_traps):
			var a := float(ti) / float(n_traps) * TAU + float(stg) * 0.3
			var d := Vector3(cos(a), 0.0, sin(a))
			var side := Vector3(-d.z, 0.0, d.x)
			var pet_len := 0.32 * sc
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.02, 0.0), d, pet_len, 0.12 * sc, 0.08 * sc, 0.02 * sc, c_leaf * 0.8, c_leaf)
			var hinge_p := d * pet_len + Vector3(0.0, 0.07 * sc, 0.0)
			# Two hinged clam-shell lobes + 5 rooted marginal cilia teeth welded deep inside each lobe rim!
			for sgn: float in [-1.0, 1.0]:
				var lobe_dir := (d * 0.35 + side * (sgn * 0.85) + Vector3(0.0, 0.52, 0.0)).normalized()
				var lobe_l := 0.24 * sc
				OrganicLoft.append_blade_or_petal_to_st(st, hinge_p, Vector3(lobe_dir.x, 0.0, lobe_dir.z).normalized(), lobe_l, 0.22 * sc, 0.19 * sc, 0.0, c_leaf, c_jaw)
				for ci2: int in range(4):
					var u_c := (float(ci2) / 3.0 - 0.5) * 0.16 * sc
					var root_p := hinge_p + side * (sgn * lobe_l * 0.76) + d * (lobe_l * 0.28 + u_c) + Vector3(0.0, 0.13 * sc, 0.0)
					var tip_p := root_p + Vector3(-side.x * sgn * 0.07 * sc, 0.09 * sc, -side.z * sgn * 0.07 * sc)
					OrganicLoft.append_tube_to_st(st, [root_p - Vector3(0.0, 0.03 * sc, 0.0), tip_p], [0.014 * sc, 0.003 * sc], [c_jaw, c_tooth], 6, 1)

	elif sp == "monkeycup":
		# Surface 0: Matte leafy vine + hanging pitcher bodies (`mat`).
		# Surface 1: Ribbed peristome lure collars (`lure_mat`, emits cold blue-green `[0.45, 1.0, 0.62]` strictly at night!).
		var vh := 3.4 * sc
		var c_vn := OrganicLoft.srgb(0.20, 0.36, 0.14)
		var c_lf := OrganicLoft.srgb(0.28, 0.52, 0.18)
		var c_cup := OrganicLoft.srgb(0.42, 0.20, 0.18)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.15, 0.0),
			Vector3(0.18 * sc, vh * 0.5, 0.12 * sc),
			Vector3(-0.10 * sc, vh, -0.08 * sc),
		], [0.08 * sc, 0.06 * sc, 0.04 * sc], [c_vn, c_vn, c_lf], 8, 2)

		var lure_st := SurfaceTool.new()
		lure_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c_lure := Color.WHITE
		var n_cups := 2 + stg
		for ci3: int in range(n_cups):
			var u3 := float(ci3 + 1) / float(n_cups + 1)
			var ca3 := float(ci3) * 2.25 + float(stg) * 0.5
			var br_base := Vector3(0.08 * sc * sin(u3 * 3.0), vh * (0.28 + 0.62 * u3), 0.08 * sc * cos(u3 * 3.0))
			var cup_top := br_base + Vector3(cos(ca3) * 0.52 * sc, -0.14 * sc, sin(ca3) * 0.52 * sc)
			# Leaf blade & tendril welded directly into pitcher base
			OrganicLoft.append_blade_or_petal_to_st(st, br_base, Vector3(cos(ca3), 0.0, sin(ca3)), 0.46 * sc, 0.18 * sc, 0.10 * sc, 0.14 * sc, c_vn, c_lf)
			OrganicLoft.append_tube_to_st(st, [
				cup_top - Vector3(0.0, 0.34 * sc, 0.0),
				cup_top - Vector3(0.0, 0.18 * sc, 0.0),
				cup_top,
			], [0.04 * sc, 0.13 * sc, 0.10 * sc], [c_vn, c_cup, c_cup], 10, 2)
			# Hood lid welded to back of peristome
			OrganicLoft.append_blade_or_petal_to_st(st, cup_top - Vector3(cos(ca3), 0.0, sin(ca3)) * (0.08 * sc), Vector3(cos(ca3), 0.0, sin(ca3)), 0.19 * sc, 0.17 * sc, 0.11 * sc, 0.02 * sc, c_cup, c_lf)
			# Ribbed nocturnal lure peristome torus ring on Surface 1 (`lure_mat`)!
			var ring_pts: Array[Vector3] = []
			var ring_rads: Array[float] = []
			var ring_cols: Array[Color] = []
			for ri: int in range(11):
				var ra := float(ri) / 10.0 * TAU
				ring_pts.append(cup_top + Vector3(cos(ra) * 0.105 * sc, 0.01 * sc, sin(ra) * 0.105 * sc))
				ring_rads.append(0.026 * sc)
				ring_cols.append(c_lure)
			OrganicLoft.append_tube_to_st(lure_st, ring_pts, ring_rads, ring_cols, 7, 1)

		st.generate_tangents()
		var mesh_mc := st.commit()
		mesh_mc.surface_set_material(0, mat)
		lure_st.generate_tangents()
		var mesh_lr := lure_st.commit(mesh_mc)
		if mesh_lr.get_surface_count() > 1:
			mesh_lr.surface_set_material(1, lure_mat)
		return mesh_lr

	elif sp in ["sunpitcher", "yellowtube"]:
		var is_yt := (sp == "yellowtube")
		var n_tb := 4 + stg
		var c0 := OrganicLoft.srgb(0.44, 0.56, 0.12) if is_yt else OrganicLoft.srgb(0.24, 0.42, 0.16)
		var c1 := OrganicLoft.srgb(0.76, 0.78, 0.16) if is_yt else OrganicLoft.srgb(0.68, 0.22, 0.16)
		for ti2: int in range(n_tb):
			var a2 := float(ti2) / float(n_tb) * TAU + 0.3
			var off := Vector3(cos(a2), 0.0, sin(a2)) * (0.10 * sc * float(ti2 > 0))
			var th_t := (0.72 if is_yt else 0.58) * sc * (0.82 + 0.25 * float(ti2 % 3))
			OrganicLoft.append_tube_to_st(st, [
				Vector3(0.0, -0.05, 0.0), off + Vector3(0.0, th_t * 0.5, 0.0), off * 1.45 + Vector3(0.0, th_t, 0.0),
			], [0.05 * sc, 0.09 * sc, 0.12 * sc], [c0, c0.lerp(c1, 0.5), c1], 9, 1)

	elif sp in ["rimdew", "potholewort", "carnmoss"]:
		var is_pw := (sp == "potholewort")
		var is_rd := (sp == "rimdew")
		var c_in := OrganicLoft.srgb(0.56, 0.08, 0.12) if is_rd else (OrganicLoft.srgb(0.18, 0.38, 0.20) if is_pw else OrganicLoft.srgb(0.36, 0.24, 0.16))
		var c_out := OrganicLoft.srgb(0.86, 0.18, 0.22) if is_rd else (OrganicLoft.srgb(0.86, 0.72, 0.14) if is_pw else OrganicLoft.srgb(0.56, 0.32, 0.20))
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.06 * sc, 0.0), 0.42 * sc, 0.14 * sc, c_in, c_out, salt, 6)
		if is_rd:
			for di: int in range(8 + stg * 2):
				var da := float(di) * 2.39996
				var dd := Vector3(cos(da), 0.0, sin(da))
				OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, 0.03 * sc, 0.0), dd, 0.36 * sc, 0.07 * sc, 0.14 * sc, 0.04 * sc, c_in, c_out)

	elif sp == "rockbottle":
		# Swollen silver-ochre caudex bottle-plant with cardiac-poison sap & terminal rose blossoms!
		var bh := 1.85 * sc
		var c_cx := OrganicLoft.srgb(0.58, 0.50, 0.38)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.15, 0.0), Vector3(0.0, bh * 0.34, 0.0), Vector3(0.04 * sc, bh * 0.75, 0.0), Vector3(0.06 * sc, bh, 0.0)
		], [0.24 * sc, 0.48 * sc, 0.26 * sc, 0.11 * sc], [c_cx, c_cx, c_cx, c_cx], 12, 2)
		var c_fl := OrganicLoft.srgb(0.82, 0.22, 0.34) if stg >= 2 else OrganicLoft.srgb(0.32, 0.50, 0.22)
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.06 * sc, bh + 0.16 * sc, 0.0), 0.56 * sc, 0.32 * sc, OrganicLoft.srgb(0.24, 0.42, 0.18), c_fl, salt, 6)

	elif sp in ["fanpalm", "treelily"]:
		var is_palm := (sp == "fanpalm")
		var th_p := (7.8 if is_palm else 3.4) * sc
		var c_st2 := OrganicLoft.srgb(0.36, 0.30, 0.22) if is_palm else OrganicLoft.srgb(0.28, 0.24, 0.18)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.2, 0.0), Vector3(0.14 * sc, th_p * 0.52, 0.06 * sc), Vector3(0.22 * sc, th_p, 0.10 * sc)
		], [0.26 * sc, 0.19 * sc, 0.15 * sc], [c_st2, c_st2, c_st2], 10, 2)
		var top_p2 := Vector3(0.22 * sc, th_p * 0.97, 0.10 * sc)
		var nf := 9 + stg * 2
		var cf0 := OrganicLoft.srgb(0.20, 0.42, 0.16)
		var cf1 := OrganicLoft.srgb(0.44, 0.62, 0.24) if is_palm else OrganicLoft.srgb(0.58, 0.64, 0.26)
		for fi: int in range(nf):
			var fa := float(fi) / float(nf) * TAU + float(stg) * 0.25
			OrganicLoft.append_blade_or_petal_to_st(st, top_p2, Vector3(cos(fa), 0.0, sin(fa)), (2.2 if is_palm else 1.1) * sc, (0.58 if is_palm else 0.18) * sc, 0.65 * sc, 0.55 * sc, cf0, cf1)

	elif sp in ["flametip", "emberplum", "stackfig", "prismgum", "mahogany", "kapok"]:
		var is_hyper := sp in ["prismgum", "mahogany", "kapok"]
		var is_flame := (sp == "flametip")
		var is_fig := (sp == "stackfig")
		var h_tr := (34.0 if sp == "prismgum" else (28.0 if is_hyper else (4.2 if is_flame else (6.4 if is_fig else 5.6)))) * sc
		var r_tr := (1.15 if is_hyper else 0.34) * sc
		var c_bk0 := OrganicLoft.srgb(0.38, 0.31, 0.23) if sp in ["emberplum", "stackfig"] else (
			OrganicLoft.srgb(0.50, 0.32, 0.24) if sp == "prismgum" else OrganicLoft.srgb(0.28, 0.20, 0.14))
		var c_bk1 := OrganicLoft.srgb(0.50, 0.43, 0.33) if sp in ["emberplum", "stackfig"] else (
			OrganicLoft.srgb(0.58, 0.38, 0.28) if sp == "prismgum" else OrganicLoft.srgb(0.34, 0.25, 0.18))
		var top_tr := Vector3(0.16 * sc, h_tr * 0.88, -0.08 * sc)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.45, 0.0), Vector3(0.08 * sc, h_tr * 0.46, 0.0), top_tr
		], [r_tr * 1.35, r_tr * 0.82, r_tr * 0.42], [c_bk0, c_bk0.lerp(c_bk1, 0.5), c_bk1], 12, 2)

		if is_fig and stg >= 2:
			# Warm ochre-tan lithophytic aerial/cliff roots descending cleanly into the substrate (`0` floating tips!)
			for ri2: int in range(4):
				var ra2 := float(ri2) * TAU / 4.0 + 0.4
				var rd2 := Vector3(cos(ra2), 0.0, sin(ra2))
				OrganicLoft.append_tube_to_st(st, [
					Vector3(0.0, h_tr * 0.52, 0.0) + rd2 * (r_tr * 0.5),
					rd2 * (0.95 * sc) + Vector3(0.0, h_tr * 0.22, 0.0),
					rd2 * (1.25 * sc) + Vector3(0.0, -0.65, 0.0),
				], [0.10 * sc, 0.08 * sc, 0.06 * sc], [c_bk1, c_bk0, c_bk0], 7, 2)

		var c_low := OrganicLoft.srgb(0.18, 0.38, 0.15)
		var c_hi := OrganicLoft.srgb(0.84, 0.16, 0.10) if is_flame else (
			OrganicLoft.srgb(0.34, 0.56, 0.24) if not (sp == "emberplum" and stg >= 3) else OrganicLoft.srgb(0.52, 0.58, 0.24))
		var cr_rx := (5.8 if is_hyper else (1.75 if is_flame else 2.25)) * sc
		var cr_ry := (2.6 if is_hyper else 1.05) * sc
		for bi3: int in range(4):
			var ba3 := float(bi3) * 1.57 + float(stg) * 0.4
			var btip3 := top_tr + Vector3(cos(ba3) * cr_rx * 0.58, (-0.12 + 0.10 * float(bi3 % 2)) * h_tr, sin(ba3) * cr_rx * 0.58)
			OrganicLoft.append_tube_to_st(st, [top_tr - Vector3(0.0, h_tr * 0.14, 0.0), btip3], [r_tr * 0.36, r_tr * 0.14], [c_bk1, c_bk0], 8, 1)
			OrganicLoft.append_foliage_cluster_to_st(st, btip3, cr_rx * 0.68, cr_ry * 0.72, c_low, c_hi if (not is_flame or bi3 >= 2) else c_low.lerp(c_hi, 0.45), salt + bi3 * 19, 8)
		# Sunward upper crown flushes vivid scarlet on `flametip`!
		OrganicLoft.append_foliage_cluster_to_st(st, top_tr + Vector3(0.0, cr_ry * 0.45, 0.0), cr_rx * 0.80, cr_ry * 0.75, c_low.lerp(c_hi, 0.55 if is_flame else 0.2), c_hi, salt + 91, 9)

	else:
		# `fonio`, `seepfern`
		var is_fn := (sp == "fonio")
		var nb2 := 10 + stg * 3
		var c_a := OrganicLoft.srgb(0.36, 0.44, 0.18) if is_fn else OrganicLoft.srgb(0.16, 0.42, 0.16)
		var c_b2 := OrganicLoft.srgb(0.74, 0.64, 0.28) if is_fn else OrganicLoft.srgb(0.34, 0.62, 0.24)
		for bi4: int in range(nb2):
			var a4 := float(bi4) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3.ZERO, Vector3(cos(a4), 0.0, sin(a4)), 0.58 * sc, (0.07 if is_fn else 0.16) * sc, 0.52 * sc, 0.24 * sc, c_a, c_b2)

	st.generate_tangents()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_arches_waterfall_streams_and_kits(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	kits: Dictionary
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "NeCanyonsLandformsAndSites"
	parent.add_child(grp)

	var avoid_2d: Array = []
	var arches_built := 0
	var waterfall_built := 0
	var potholes_built := 0
	var cliff_roots_built := 0
	var buildings_placed := 0
	var trade_placed := 0

	# 1. Sculpted Continuous Natural Red-Sandstone Arches & Wadi Bridge (deeply seated -6.5 m into both abutments!)
	if station_id == "canyons":
		_build_natural_sandstone_arch(grp, sampler, Vector2(50.0, -34.0), Vector2(86.0, -22.0), 19.5, 4.6, mats["red_sandstone"] as Material)
		arches_built += 1
		avoid_2d.append(Vector3(50.0, -34.0, 9.0))
		avoid_2d.append(Vector3(86.0, -22.0, 9.0))

		# Headwall-seated free-falling spring waterfall plunging from Bench cliff brow `(-34, -104)` proud of the rock face straight into plunge pool `(-34, -74)`!
		_build_headwall_seated_waterfall(grp, sampler, -34.0, -104.0, -74.0, mats["waterfall_sheet"] as Material, mats["water_clear"] as Material, mats["red_sandstone"] as Material, mats["steam_mist"] as Material)
		waterfall_built = 1
		avoid_2d.append(Vector3(-34.0, -76.0, 26.0))

		# Smooth meandering gallery creek ribbon originating directly from the waterfall plunge pool!
		_build_creek_ribbon(grp, station_id, mats["water_clear"] as Material)

		# Gnarled ochre lithophytic `stackfig` root buttresses lacing down the lower red-sandstone cliffs into the talus floor!
		cliff_roots_built = _build_cliff_lacing_stackfig_roots(grp, sampler, mats["flora_vcol"] as Material)

	elif station_id == "benches":
		_build_natural_sandstone_arch(grp, sampler, Vector2(44.0, -52.0), Vector2(74.0, -51.0), 14.5, 3.8, mats["red_sandstone"] as Material)
		arches_built += 1
		avoid_2d.append(Vector3(44.0, -52.0, 7.5))
		avoid_2d.append(Vector3(74.0, -51.0, 7.5))

		_build_creek_ribbon(grp, station_id, mats["water_clear"] as Material)

		# 4 Smooth 48-seg Caprock Rain Potholes (`WATER.pan`) on the +366 m sandstone bench
		for ph_rec: Array in [[-22.0, -52.0, 5.0], [-6.0, -48.0, 4.2], [18.0, -54.0, 5.4], [38.0, -50.0, 4.4]]:
			_build_smooth_rain_pothole(grp, float(ph_rec[0]), float(ph_rec[1]), float(ph_rec[2]), 365.68, mats["water_clear"] as Material, mats["red_sandstone"] as Material)
			potholes_built += 1

	elif station_id == "savanna":
		# 34 m red-sandstone natural bridge spanning the dry braided cobble wadi at `(16, -16)`!
		_build_natural_sandstone_arch(grp, sampler, Vector2(2.0, -33.0), Vector2(30.0, 1.0), 12.5, 4.4, mats["red_sandstone"] as Material)
		arches_built += 1
		avoid_2d.append(Vector3(2.0, -33.0, 7.5))
		avoid_2d.append(Vector3(30.0, 1.0, 7.5))

		# Smooth eastern perennial gallery creek ribbon (`x ~ 136`)
		_build_creek_ribbon(grp, station_id, mats["water_clear"] as Material)

	# 2. Hydrated Cultural Kit Architecture (`beast-riders`, `painted-men`, `iziz-vernacular`, `locus`, `korona`)
	var br_kit: Dictionary = kits["beast_riders"]
	var pm_kit: Dictionary = kits["painted_men"]
	var iz_kit: Dictionary = kits["iziz_vernacular"]
	var lc_kit: Dictionary = kits["locus"]
	var kr_kit: Dictionary = kits["korona"]

	var b_specs: Array = []
	if station_id == "canyons":
		# Beast Rider Pinnacle Rock cliff-foot terrace chambers, stairs & flyer rookery tower along eastern mesa toe!
		b_specs = [
			[br_kit, "br_bldg_rookery_tower#0", 98.0, -14.0, -1.45],
			[br_kit, "br_bldg_rock_facade#0", 104.0, -32.0, -1.55],
			[br_kit, "br_bldg_rock_balcony#0", 102.0, 4.0, -1.50],
			[br_kit, "br_bldg_rock_stair#0", 92.0, -24.0, -1.40],
			[br_kit, "br_bldg_terrace_row#0", 88.0, 18.0, -1.30],
		]
	elif station_id == "benches":
		# Painted Men rarrk border barter overhang & truce pavilion on the +366 m bench
		b_specs = [
			[pm_kit, "pm_songline_gallery#0", -46.0, -44.0, 0.25],
			[pm_kit, "pm_truce_ring_pavilion#0", -62.0, -34.0, 0.60],
			[pm_kit, "pm_alcove_house_mid#0", -32.0, -60.0, 0.10],
		]
	elif station_id == "savanna":
		# Korona silk-winch barter post & Beast-Rider trader halt beside the wadi bridge
		b_specs = [
			[kr_kit, "kor_silk_span_anchor#0", -24.0, -52.0, 0.45],
			[br_kit, "br_tent_trader#0", -38.0, -44.0, 0.85],
			[br_kit, "br_tent_hitch_line#0", -14.0, -40.0, 0.15],
		]
	elif station_id == "fort-kreia":
		# Breached Imperial Izani Fort Kreia masonry re-occupied by seasonal Beast Rider KCAMP + Yuni Geomancer oil pumpjack!
		b_specs = [
			[iz_kit, "vern_guard_tower#0", -28.0, 26.0, 0.18],
			[iz_kit, "vern_palisade_gate#0", -14.0, 22.0, 0.08],
			[iz_kit, "vern_barracks#0", -38.0, 14.0, 0.45],
			[br_kit, "br_tent_chief#0", 24.0, 18.0, -0.35],
			[br_kit, "br_tent_dome_family#0", 38.0, 12.0, -0.70],
			[br_kit, "br_tent_perch_frame#0", 28.0, 34.0, 0.10],
			[br_kit, "br_tent_crawler_shed#0", 44.0, 26.0, -0.45],
			[lc_kit, "ind_pumpjack#0", -78.0, -32.0, 0.62],
			[lc_kit, "ind_oil_tank#0", -66.0, -38.0, 0.15],
			[lc_kit, "prop_drum_stack#0", -72.0, -22.0, 0.40],
		]

	var camp_anchor := Vector2(78.0, 6.0)
	for bi_p: int in range(b_specs.size()):
		var br: Array = b_specs[bi_p]
		var kd: Dictionary = br[0]
		var pid := str(br[1])
		var bx := float(br[2])
		var bz := float(br[3])
		var byaw := float(br[4])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, kd, pid, "NcKit_%s_%d" % [station_id, bi_p], bx, bz, byaw, 1.0, sampler, mats["red_sandstone"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 9.5))
			if buildings_placed == 1:
				camp_anchor = Vector2(bx, bz)

	# 3. 5 Canonical NE Canyons 1K-PBR Trade Goods + Non-ASCII `KScript` Stone Plaque (`0` English Label3Ds!)
	trade_placed = _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x - 8.0, camp_anchor.y + 7.0, 7.5))

	return {
		"avoid_2d": avoid_2d,
		"arches_built": arches_built,
		"waterfall_built": waterfall_built,
		"potholes_built": potholes_built,
		"cliff_roots_built": cliff_roots_built,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
	}


static func _build_natural_sandstone_arch(
	parent: Node3D,
	sampler: RefCounted,
	p_a: Vector2,
	p_b: Vector2,
	arch_rise: float,
	beam_rad: float,
	rock_mat: Material
) -> void:
	var ga := float(sampler.call("terrain_h", p_a.x, p_a.y))
	var gb := float(sampler.call("terrain_h", p_b.x, p_b.y))
	var ya := minf(ga, gb) - 10.5
	var yb := minf(ga, gb) - 10.5
	var y_top := maxf(ga, gb) + arch_rise
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	var cols: Array[Color] = []
	var cw := Color.WHITE
	var n_ctrl := 11
	for i: int in range(n_ctrl):
		var u := float(i) / float(n_ctrl - 1)
		var xy := p_a.lerp(p_b, u)
		var base_l := lerpf(ya, yb, u)
		var arc := sin(u * PI)
		var py := lerpf(base_l, y_top, pow(arc, 0.76))
		var wob := sin(u * PI * 3.0) * 0.85
		pts.append(Vector3(xy.x + wob * 0.4, py, xy.y - wob * 0.3))
		rads.append(beam_rad * lerpf(1.55, 0.72, sin(u * PI)))
		cols.append(cw)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(st, pts, rads, cols, 16, 3)
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "NaturalRedSandstoneArch"
	mi.mesh = st.commit()
	mi.material_override = rock_mat
	parent.add_child(mi)


static func _build_headwall_seated_waterfall(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	lip_z: float,
	pool_z: float,
	fall_mat: Material,
	pool_mat: Material,
	rock_mat: Material,
	mist_mat: Material
) -> void:
	# Ray-seat top lip directly onto the sandstone bench brow AND drape every row proud (+Z) of the cliff profile!
	var top_y := float(sampler.call("terrain_h", cx, lip_z)) - 2.0
	var bot_y := -951.18
	var wy_p := float(sampler.call("water_h", cx, pool_z))
	if wy_p > -5000.0:
		bot_y = wy_p

	# Notched red-sandstone spring chute lip embedded into the upper cliff brow
	for sgn: float in [-1.0, 1.0]:
		var jaw := MeshInstance3D.new()
		jaw.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(9.5, 18.0, 18.0), 0.16, rock_mat, 1101 + int(sgn + 2.0))
		jaw.position = Vector3(cx + sgn * 8.4, top_y - 11.0, lip_z + 1.5)
		parent.add_child(jaw)

	# Pre-scan cliff face Z profile from `lip_z` to `pool_z` so the waterfall curtain NEVER clips inside the rock face!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ny := 42
	var nx := 12
	var grid: Array = []
	var cw := Color.WHITE
	var prev_z := lip_z + 1.0
	for iy: int in range(ny + 1):
		var v := float(iy) / float(ny)
		var py := lerpf(top_y, bot_y - 1.2, v)
		var para_z := lerpf(lip_z + 1.0, pool_z - 1.5, pow(v, 0.56))
		# Find outermost cliff Z where `terrain_h(cx, z_scan) >= py - 1.5`
		var cliff_z := lip_z
		for si: int in range(26):
			var zs := lerpf(lip_z, pool_z + 4.0, float(si) / 25.0)
			var th_s := maxf(
				float(sampler.call("terrain_h", cx, zs)),
				maxf(float(sampler.call("terrain_h", cx - 5.5, zs)), float(sampler.call("terrain_h", cx + 5.5, zs)))
			)
			if th_s >= py - 1.8:
				cliff_z = maxf(cliff_z, zs + 2.4)
		var pz := maxf(prev_z, maxf(para_z, cliff_z))
		prev_z = pz
		var half_w := lerpf(4.8, 9.6, v)
		var row: Array = []
		for ix: int in range(nx + 1):
			var u := float(ix) / float(nx)
			var px := cx + (u - 0.5) * 2.0 * half_w
			var billow := sin(u * PI) * (1.4 + 1.8 * sin(v * PI))
			var nrm := Vector3((u - 0.5) * 0.4, 0.20, 0.91).normalized()
			row.append([Vector3(px, py, pz + billow), nrm, Vector2(u * 2.0, v * 14.0), cw])
		grid.append(row)
	for iy2: int in range(ny):
		for ix2: int in range(nx):
			OrganicLoft._tri(st, grid[iy2][ix2], grid[iy2 + 1][ix2], grid[iy2][ix2 + 1])
			OrganicLoft._tri(st, grid[iy2][ix2 + 1], grid[iy2 + 1][ix2], grid[iy2 + 1][ix2 + 1])
	st.generate_tangents()
	var fall_mi := MeshInstance3D.new()
	fall_mi.name = "PinnacleRock285mSpringWaterfall"
	fall_mi.mesh = st.commit()
	fall_mi.material_override = fall_mat
	parent.add_child(fall_mi)

	# Smooth 48-seg turquoise plunge pool disc + shaded mist emitter at waterfall base
	var cyl := CylinderMesh.new()
	cyl.top_radius = 23.5
	cyl.bottom_radius = 23.5
	cyl.height = 0.10
	cyl.radial_segments = 48
	var p_mi := MeshInstance3D.new()
	p_mi.name = "WaterfallPlungePoolDisc"
	p_mi.mesh = cyl
	p_mi.material_override = pool_mat
	p_mi.position = Vector3(cx, bot_y + 0.06, pool_z)
	parent.add_child(p_mi)

	var gp := GPUParticles3D.new()
	gp.position = Vector3(cx, bot_y + 2.2, pool_z + 1.5)
	gp.amount = 32
	gp.lifetime = 3.8
	gp.preprocess = 2.0
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 8.5
	pm.direction = Vector3(0.1, 1.0, 0.45)
	pm.spread = 34.0
	pm.initial_velocity_min = 1.6
	pm.initial_velocity_max = 3.6
	pm.gravity = Vector3(0.0, 0.25, 0.35)
	pm.scale_min = 5.5
	pm.scale_max = 11.5
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(0.90, 0.93, 0.95, 0.0),
		Color(0.92, 0.94, 0.96, 0.30),
		Color(0.90, 0.93, 0.95, 0.15),
		Color(0.88, 0.91, 0.94, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	qm.material = mist_mat
	gp.draw_pass_1 = qm
	parent.add_child(gp)


static func _build_creek_ribbon(parent: Node3D, station_id: String, water_mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ns := 112
	var nw := 8
	var grid: Array = []
	for i: int in range(ns + 1):
		var t := float(i) / float(ns)
		var row: Array[Vector3] = []
		if station_id == "canyons":
			var pz := lerpf(-80.0, 316.0, t)
			var cx := -22.0 + 20.0 * sin((pz + 40.0) * 0.013)
			for j: int in range(nw + 1):
				var u := (float(j) / float(nw) - 0.5) * 2.0
				row.append(Vector3(cx + u * 8.5, -951.14, pz))
		elif station_id == "benches":
			var px := lerpf(-316.0, 316.0, t)
			var cz := 16.0 - 11.0 * sin(px * 0.012)
			for j2: int in range(nw + 1):
				var u2 := (float(j2) / float(nw) - 0.5) * 2.0
				row.append(Vector3(px, 346.94, cz + u2 * 6.8))
		else:
			var pz2 := lerpf(-308.0, 308.0, t)
			var cx2 := 136.0 + 14.0 * sin(pz2 * 0.013)
			for j3: int in range(nw + 1):
				var u3 := (float(j3) / float(nw) - 0.5) * 2.0
				row.append(Vector3(cx2 + u3 * 7.2, -1151.34, pz2))
		grid.append(row)

	for i2: int in range(ns):
		for j4: int in range(nw):
			for p: Vector3 in [
				grid[i2][j4], grid[i2 + 1][j4], grid[i2][j4 + 1],
				grid[i2][j4 + 1], grid[i2 + 1][j4], grid[i2 + 1][j4 + 1],
			]:
				st.set_normal(Vector3.UP)
				st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.name = "NeCanyonsSmoothCreekRibbon"
	mi.mesh = st.commit()
	mi.material_override = water_mat
	parent.add_child(mi)


static func _build_smooth_rain_pothole(
	parent: Node3D,
	cx: float,
	cz: float,
	rad: float,
	wy: float,
	water_mat: Material,
	_rock_mat: Material
) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius = rad
	cyl.bottom_radius = rad
	cyl.height = 0.06
	cyl.radial_segments = 40
	var mi := MeshInstance3D.new()
	mi.mesh = cyl
	mi.material_override = water_mat
	mi.position = Vector3(cx, wy, cz)
	parent.add_child(mi)


static func _build_cliff_lacing_stackfig_roots(parent: Node3D, sampler: RefCounted, mat: Material) -> int:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_rt0 := OrganicLoft.srgb(0.42, 0.34, 0.24)
	var c_rt1 := OrganicLoft.srgb(0.32, 0.25, 0.17)
	var c_cr := OrganicLoft.srgb(0.20, 0.44, 0.16)
	var built := 0
	for ri: int in range(8):
		var rx := -92.0 + float(ri) * 26.0
		if absf(rx + 34.0) < 20.0:
			continue
		# Locate the exact lower cliff ledge (`y ~ -928 m`, ~22 m above floor) and talus toe (`y ~ -949.5 m`)!
		var z_ledge := -88.0
		var z_toe := -70.0
		for si_z: int in range(30):
			var zs := lerpf(-106.0, -64.0, float(si_z) / 29.0)
			var th_z := float(sampler.call("terrain_h", rx, zs))
			if th_z > -928.0:
				z_ledge = zs
			if th_z > -948.5:
				z_toe = zs + 2.5
		var y_top := float(sampler.call("terrain_h", rx, z_ledge))
		if y_top < -942.0:
			continue
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(rx, y_top + 1.4, z_ledge + 1.2), 3.2, 1.8, c_cr * 0.72, c_cr, 1200 + ri, 8)
		for strand: int in range(3):
			var pts: Array[Vector3] = []
			var rads: Array[float] = []
			var cols: Array[Color] = []
			for si: int in range(8):
				var u := float(si) / 7.0
				var sz := lerpf(z_ledge + 0.6, z_toe + 1.8, u)
				var sx := rx + float(strand - 1) * (0.9 + 1.1 * u) + sin(u * 5.2 + float(strand) * 1.7) * 0.75
				var sy := float(sampler.call("terrain_h", sx, sz)) + 0.55 * sin(u * PI)
				if si == 7:
					sy -= 1.8  # Sink bottom root toe -1.8 m deep into the talus floor (`0` floating root tips!)
				pts.append(Vector3(sx, sy, sz))
				rads.append(lerpf(0.38, 0.16, u))
				cols.append(c_rt0.lerp(c_rt1, u))
			OrganicLoft.append_tube_to_st(st, pts, rads, cols, 9, 2)
			built += 1
	if built > 0:
		st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.name = "CliffLacingStackfigRoots"
		mi.mesh = st.commit()
		mi.material_override = mat
		parent.add_child(mi)
	return built


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	## 5 Canonical NE Canyons Trade Goods:
	##   1. `sandpan_fonio_sacks`            2. `rimdew_medicine_jars`
	##   3. `rockbottle_arrow_poison_vials`  4. `stiltlily_resin_torches`
	##   5. `geomancer_lamp_oil_drums`
	var trade_specs := [
		["sandpan_fonio_sacks", Vector3(0.95, 0.62, 0.72), "trade_grain"],
		["rimdew_medicine_jars", Vector3(0.62, 0.78, 0.62), "trade_crimson"],
		["rockbottle_arrow_poison_vials", Vector3(0.58, 0.66, 0.58), "trade_dark"],
		["stiltlily_resin_torches", Vector3(1.18, 0.44, 0.56), "trade_grain"],
		["geomancer_lamp_oil_drums", Vector3(0.74, 0.96, 0.74), "trade_dark"],
	]
	var placed := 0
	var cx := anchor.x - 8.5
	var cz := anchor.y + 6.5
	for ti: int in range(trade_specs.size()):
		var ts: Array = trade_specs[ti]
		var px := cx + float(ti % 3) * 1.75
		var pz := cz + float(ti / 3) * 1.65
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.15:
			px -= 9.0
			py = float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "NcTradeGood_" + str(ts[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(ts[1] as Vector3, 0.06, mats[str(ts[2])] as Material, 1301 + ti)
		mi.position = Vector3(px, py - 0.06, pz)
		mi.rotation.y = float(ti) * 0.52
		parent.add_child(mi)
		placed += 1

	var sx := cx - 2.0
	var sz := cz - 1.2
	var sy := float(sampler.call("terrain_h", sx, sz))
	var stele := MeshInstance3D.new()
	stele.name = "NcBorderWayStele_" + station_id
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.74, 1.70, 0.36), 0.05, mats["red_sandstone"] as Material, 1355)
	stele.position = Vector3(sx, sy - 0.12, sz)
	parent.add_child(stele)
	if KScript != null:
		var qm_p := QuadMesh.new()
		qm_p.size = Vector2(0.52, 0.30)
		var pmi := MeshInstance3D.new()
		pmi.mesh = qm_p
		pmi.material_override = KScript.qori_plaque_mat("pata kura " + station_id)
		pmi.position = Vector3(sx, sy + 1.02, sz + 0.20)
		parent.add_child(pmi)
	return placed


static func scatter_station_flora_and_lures(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "NeCanyons5StageFlora"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x4E43464C + station_id.hash())
	var xforms_by_sp_stg: Dictionary = {}
	for sp: String in SPECIES_LIST:
		xforms_by_sp_stg[sp] = [[], [], [], [], []]

	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var monkeycup_positions: Array[Vector3] = []
	var clapjaw_positions: Array[Vector3] = []
	var potholewort_count := 0

	# 1. Explicit caprock pothole aquatic carnivore seeding on `benches` (`0` potholewort on `savanna`!)
	if station_id == "benches":
		for ph_rec: Array in [[-22.0, -52.0, 4.2], [-6.0, -48.0, 3.5], [18.0, -54.0, 4.6], [38.0, -50.0, 3.6]]:
			var pcx := float(ph_rec[0])
			var pcz := float(ph_rec[1])
			var pr := float(ph_rec[2])
			for pi: int in range(6):
				var pa := float(pi) * 2.39996
				var pd := pr * (0.25 + 0.55 * rng.next())
				var stg_p := pi % 5
				(xforms_by_sp_stg["potholewort"][stg_p] as Array).append(
					_grounded_xform(pcx + cos(pa) * pd, 365.66, pcz + sin(pa) * pd, Vector3.UP, rng.next() * TAU, 0.95, 0.0)
				)
				stage_totals[stg_p] += 1
				potholewort_count += 1
			for ri: int in range(7):
				var ra := float(ri) / 7.0 * TAU
				var rx := pcx + cos(ra) * (pr + 1.1)
				var rz := pcz + sin(ra) * (pr + 1.1)
				var ry := float(sampler.call("terrain_h", rx, rz))
				var r_sp := "sunpitcher" if (ri % 3 == 0) else ("yellowtube" if (ri % 3 == 1) else "clapjaw")
				var rstg := (ri + 2) % 5
				(xforms_by_sp_stg[r_sp][rstg] as Array).append(_grounded_xform(rx, ry - 0.03, rz, Vector3.UP, ra, 1.0, 0.2))
				stage_totals[rstg] += 1
				if r_sp == "clapjaw":
					clapjaw_positions.append(Vector3(rx, ry, rz))

	var allowed: Array[String] = []
	if station_id == "canyons":
		allowed = [
			"fanpalm", "stackfig", "flametip", "emberplum", "treelily", "rockbottle",
			"fonio", "seepfern", "carnmoss", "rimdew", "sunpitcher", "monkeycup",
			"clapjaw", "yellowtube", "turncoat", "potholewort", "prismgum", "mahogany", "kapok",
		]
	elif station_id == "benches":
		allowed = [
			"flametip", "fanpalm", "stackfig", "treelily", "rockbottle", "seepfern",
			"carnmoss", "rimdew", "sunpitcher", "monkeycup", "clapjaw", "yellowtube",
			"turncoat", "mahogany",
		]
	elif station_id == "savanna":
		# Strictly ZERO `potholewort` on `savanna` (`PLAN.md` §6)!
		allowed = [
			"ringgrass", "emberplum", "rockbottle", "fonio", "treelily", "fanpalm",
			"monkeycup", "clapjaw", "rimdew", "turncoat", "kapok",
		]
	else:
		# `fort-kreia` (+1,059 m Csa rim): drought-hardy sandstone scrub & rim carnivores
		allowed = [
			"flametip", "emberplum", "rockbottle", "treelily", "ringgrass",
			"fonio", "stackfig", "rimdew", "clapjaw", "yellowtube",
		]

	for _i: int in range(1850):
		var px := (rng.next() * 2.0 - 1.0) * 286.0
		var pz := (rng.next() * 2.0 - 1.0) * 286.0
		var skip := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				skip = true
				break
		if skip:
			continue

		# Keep dry polygonal white salt-pan interiors bare on `savanna`!
		if station_id == "savanna":
			if Vector2(px + 62.0, pz - 46.0).length() < 35.0 or Vector2(px - 52.0, pz + 72.0).length() < 29.0:
				continue

		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py + 0.08:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 1.6)
		if nrm.y < 0.48:
			continue

		# Check riparian proximity for `monkeycup`, `fanpalm`, `rimdew`, and hypertrees
		var near_creek := false
		if station_id == "canyons":
			var crk_x := -22.0 + 20.0 * sin((pz + 40.0) * 0.013)
			near_creek = (absf(px - crk_x) < 26.0 and pz > -108.0 and py < -938.0) or (Vector2(px + 52.0, pz + 104.0).length() < 38.0)
		elif station_id == "benches":
			var crk_z := 16.0 - 11.0 * sin(px * 0.012)
			near_creek = (absf(pz - crk_z) < 22.0 and py < 354.0)
		elif station_id == "savanna":
			var crk_xs := 136.0 + 14.0 * sin(pz * 0.013)
			near_creek = (absf(px - crk_xs) < 22.0)

		# Avoid blocking hero waterfall sightline on `canyons` with 40 m hypertrees!
		var in_hero_lane := (station_id == "canyons" and px > -42.0 and px < 26.0 and pz > -92.0 and pz < 72.0)

		var sp_pick := ""
		if near_creek and "monkeycup" in allowed and rng.next() < 0.30:
			sp_pick = "monkeycup"
		elif near_creek and rng.next() < 0.38:
			var rip_p := ["fanpalm", "rimdew", "clapjaw", "turncoat", "seepfern", "carnmoss"]
			sp_pick = str(rip_p[int(rng.next() * float(rip_p.size())) % rip_p.size()])
			if not (sp_pick in allowed):
				sp_pick = "fanpalm"
		elif station_id == "savanna" and not near_creek and rng.next() < 0.56:
			sp_pick = "ringgrass" if rng.next() < 0.72 else ("fonio" if rng.next() < 0.55 else "emberplum")
		elif station_id == "benches" and py > 358.0 and rng.next() < 0.52:
			sp_pick = "flametip"
		else:
			sp_pick = allowed[int(rng.next() * float(allowed.size())) % allowed.size()]

		if sp_pick == "potholewort" and (station_id == "savanna" or not near_creek):
			sp_pick = allowed[0]
		if sp_pick == "monkeycup" and not near_creek:
			sp_pick = "rockbottle" if "rockbottle" in allowed else allowed[0]
		if sp_pick in ["prismgum", "mahogany", "kapok"] and (not near_creek or in_hero_lane or rng.next() < 0.72):
			sp_pick = "flametip" if "flametip" in allowed else "emberplum"

		var r_st := rng.next()
		var stg := 0
		if r_st < 0.14:
			stg = 0
		elif r_st < 0.30:
			stg = 1
		elif r_st < 0.54:
			stg = 2
		elif r_st < 0.82:
			stg = 3
		else:
			stg = 4

		var sc_j := 0.86 + 0.28 * rng.next()
		var xf := _grounded_xform(px, py - 0.04, pz, nrm, rng.next() * TAU, sc_j, 0.18 if sp_pick in ["prismgum", "mahogany", "kapok", "fanpalm"] else 0.45)
		(xforms_by_sp_stg[sp_pick][stg] as Array).append(xf)
		stage_totals[stg] += 1
		if sp_pick == "potholewort":
			potholewort_count += 1
		elif sp_pick == "monkeycup" and stg >= 2:
			monkeycup_positions.append(Vector3(px, py + 1.45 * STAGE_SCALES[stg], pz))
		elif sp_pick == "clapjaw" and stg >= 2 and clapjaw_positions.size() < 18:
			clapjaw_positions.append(Vector3(px, py, pz))

	var total_flora := 0
	var sp_present := 0
	var carnivore_instances := 0
	for sp2: String in SPECIES_LIST:
		var any_sp := false
		for stg2: int in range(5):
			var arr: Array = xforms_by_sp_stg[sp2][stg2]
			if arr.is_empty():
				continue
			any_sp = true
			total_flora += arr.size()
			if sp2 in CARNIVORE_SPECIES:
				carnivore_instances += arr.size()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = (protos[sp2] as Array)[stg2] as Mesh
			mm.instance_count = arr.size()
			for ii: int in range(arr.size()):
				mm.set_instance_transform(ii, arr[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "NcFlora_%s_s%d" % [sp2, stg2]
			mmi.multimesh = mm
			grp.add_child(mmi)
		if any_sp:
			sp_present += 1

	# Register stationary `KCombatBestiary` `"flora"` snap-trap proxies for mature `clapjaw` clusters!
	var trap_grp := Node3D.new()
	trap_grp.name = "NeCanyonsClapjawTrapNodes"
	parent.add_child(trap_grp)
	for ti: int in range(clapjaw_positions.size()):
		var tnode := Node3D.new()
		tnode.name = "ClapjawSnapTrap_%d" % ti
		tnode.position = clapjaw_positions[ti]
		tnode.set_meta("combat_spec", KCombatBestiary._spec("clapjaw", "flora", "ambush_flora", [0.85, 0.38, 0.85]))
		trap_grp.add_child(tnode)

	# Build localized nocturnal `OmniLight3D` lure pools & hovering firefly motes at `monkeycup` stands (`89g-host-nightlife.js`)!
	var lure_lights: Array[OmniLight3D] = []
	var max_lights := mini(14, monkeycup_positions.size())
	var step_l := maxi(1, monkeycup_positions.size() / maxi(1, max_lights))
	var light_grp := Node3D.new()
	light_grp.name = "MonkeycupNocturnalLureLights"
	parent.add_child(light_grp)
	for li: int in range(max_lights):
		var lpos := monkeycup_positions[mini(li * step_l, monkeycup_positions.size() - 1)]
		var lt := OmniLight3D.new()
		lt.name = "MonkeycupLureLight_%d" % li
		lt.position = lpos
		lt.light_color = Color(0.45, 1.0, 0.62)
		lt.light_energy = 0.0  # Ramped smoothly by `night_k` in `nc_region_look.gd`!
		lt.omni_range = 10.5
		lt.omni_attenuation = 1.25
		lt.shadow_enabled = false
		lt.distance_fade_enabled = true
		lt.distance_fade_begin = 95.0
		lt.distance_fade_length = 45.0
		light_grp.add_child(lt)
		lure_lights.append(lt)

	return {
		"total_flora": total_flora,
		"species_present": sp_present,
		"stage_totals": stage_totals,
		"carnivore_instances": carnivore_instances,
		"potholewort_count": potholewort_count,
		"monkeycup_lure_lights": lure_lights,
		"monkeycup_positions": monkeycup_positions,
		"clapjaw_positions": clapjaw_positions,
	}
