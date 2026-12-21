extends RefCounted
## SHROUDED HILLS (*SHRUDA-KHILTAE*) 23-SPECIES x 5-STAGE SUPER-EPIPHYTE CLOUD-FOREST & CLOAK-TOR FLORA,
## 3D PARABOLIC-CATENARY `ROOT-HAMMOCK` SUSPENDED PEAT BRIDGES, ELEVATED `SISTER-CUP` SKY-PONDS,
## SALTPETER-CRUSTED `DRUM-GALL` BOLE TUBERS, COAL-SEAM LEDGES & 16 km `KFAR` BATTERED ISLE HORIZON
## (`godot/shroudhills/sh_flora_and_epiphytes.gd`).
##
## Uses 1K alpha-scissored botanical leaf-card atlases (`WrSharedFlora._add_atlas_spray` / `_add_hanging_curtain`)
## across all host trees, palms, pandans, tree-ferns, shrubs, hanging beard-lichens, ferns, and Cloak-Tor lithophytes!

const KRand := preload("res://tests/rand/krand.gd")
const KShroudhillsPhys := preload("res://krator/biome/shroudhills_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")

const ALL_SPECIES: Array[String] = [
	# Cloud-Forest Emergent & Mid-Storey Host Trees (4)
	"shroud_kohekohe", "shroud_amber_kauri", "amberpodocarp", "shroudnikau",
	# `cove`-Only Littoral Strand Guild (`> 0` on `cove`, `== 0` on `canopy` & `cloaktor`!) (3)
	"coconut", "covepandan", "covehibiscus",
	# Twist A & B: Super-Epiphytes & Suspended Root-Hammock "Second Ground" (5)
	"shroud_rata_bridge", "crimsonorchid", "canopyberry", "shroudlichen", "shroud_sister_cups",
	# Twist C: Myrmecophyte Shroud-Ant Bole Tubers & Yonni Pacification Smudge-Myrtle (2)
	"shroud_drum_gall", "shroud_myrtle_smudge",
	# Ravine & Forest-Floor Ferns, Climbers & Giant-Leaf Herbs (4)
	"kiekievine", "shroud_tree_fern", "ravineblechnum", "giantleaf",
	# `cloaktor` Treeless Granite Dome Lithophyte Cloaks (`tor > 0.45`: `0` host trees, `0` Drum-Galls!) (5)
	"shroud_cloak_bromeliad", "saffroncloak", "torcushion", "torbutterwort", "shroud_dew_strand",
]

const HOST_TREES: Array[String] = ["shroud_kohekohe", "shroud_amber_kauri", "amberpodocarp", "shroudnikau"]
const COVE_ONLY_LITTORAL: Array[String] = ["coconut", "covepandan", "covehibiscus"]
const CLOAKTOR_LITHOPHYTES: Array[String] = [
	"shroud_cloak_bromeliad", "saffroncloak", "torcushion", "torbutterwort", "shroud_dew_strand",
]
const STAGE_SCALES: Array[float] = [0.28, 0.50, 0.74, 0.96, 1.18]


static func build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. Host Cloud-Forest Trees (`shroud_kohekohe`, `shroud_amber_kauri`, `amberpodocarp`) — 1K alpha-scissor leaf cards + hanging drapes!
	if sp in ["shroud_kohekohe", "shroud_amber_kauri", "amberpodocarp"]:
		var is_kauri := (sp == "shroud_amber_kauri")
		var is_podo := (sp == "amberpodocarp")
		var is_conifer := is_kauri or is_podo
		var h_t := (18.0 if is_kauri else (14.6 if not is_podo else 13.4)) * sc
		var r_b := (0.54 if is_kauri else 0.40) * sc
		var st_w := SurfaceTool.new()
		st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_f := SurfaceTool.new()
		st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_a := SurfaceTool.new()
		st_a.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_d := SurfaceTool.new()
		st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
		var has_drape := false

		var c_bk := Color(0.50, 0.42, 0.34) if not is_kauri else Color(0.58, 0.44, 0.32)
		var fork_y := h_t * 0.48
		OrganicLoft.append_tube_to_st(
			st_w,
			[Vector3(0.0, -0.45, 0.0), Vector3(0.05 * sc, fork_y * 0.5, -0.04 * sc), Vector3(-0.04 * sc, fork_y, 0.05 * sc), Vector3(0.0, h_t * 0.90, 0.0)],
			[r_b * 1.48, r_b * 0.96, r_b * 0.76, r_b * 0.24],
			[c_bk * 0.78, c_bk, c_bk, c_bk * 1.04], 12, 2
		)
		if stage_idx >= 2:
			for bi: int in range(5):
				var ba := float(bi) * TAU / 5.0 + 0.4
				OrganicLoft.append_tube_to_st(
					st_w,
					[Vector3(cos(ba) * r_b * 0.48, 1.55 * sc, sin(ba) * r_b * 0.48), Vector3(cos(ba) * r_b * 2.25, -0.42, sin(ba) * r_b * 2.25)],
					[r_b * 0.30, r_b * 0.16], [c_bk, c_bk * 0.76], 7, 1
				)
		if is_kauri and stage_idx >= 2:
			for ai: int in range(4):
				var aa := float(ai) * 1.57 + 0.3
				var pa := Vector3(cos(aa) * r_b * 0.88, fork_y * 0.74, sin(aa) * r_b * 0.88)
				OrganicLoft.append_tube_to_st(
					st_a, [pa, pa + Vector3(cos(aa) * 0.05, -0.58 * sc, sin(aa) * 0.05)],
					[0.068 * sc, 0.018 * sc], [Color(0.76, 0.45, 0.10), Color(0.92, 0.64, 0.16)], 7, 1
				)

		var c_root := Color(0.28, 0.56, 0.34) if is_conifer else Color(0.32, 0.62, 0.30)
		var c_tip := Color(0.46, 0.74, 0.42) if is_conifer else Color(0.52, 0.82, 0.38)
		var leaf_key := "leaf_podocarp" if is_conifer else "leaf_broad"
		var n_br := 9 + stage_idx * 2
		for bri: int in range(n_br):
			var tu := float(bri) / float(maxi(1, n_br - 1))
			var ba2 := float(bri) * 2.399963 + 0.3
			var yb := lerpf(fork_y, h_t * 0.90, tu)
			var span_r := (2.85 if is_kauri else 2.35) * sc * lerpf(1.06, 0.55, pow(tu, 0.84))
			var b_mid := Vector3(cos(ba2) * span_r * 0.52, yb + 0.42 * sc, sin(ba2) * span_r * 0.52)
			var b_end := Vector3(cos(ba2) * span_r, yb + (0.65 if not is_conifer else 0.32) * sc, sin(ba2) * span_r)
			var r_br := r_b * lerpf(0.40, 0.15, tu)
			OrganicLoft.append_tube_to_st(
				st_w, [Vector3(0.0, yb, 0.0), b_mid, b_end],
				[r_br, r_br * 0.62, r_br * 0.16], [c_bk, c_bk, c_bk * 0.92], 7, 1
			)
			var sub_a := ba2 + (0.55 if bri % 2 == 0 else -0.55)
			var sub_end := b_mid + Vector3(cos(sub_a) * span_r * 0.48, 0.28 * sc, sin(sub_a) * span_r * 0.48)
			OrganicLoft.append_tube_to_st(st_w, [b_mid, sub_end], [r_br * 0.48, r_br * 0.14], [c_bk, c_bk * 0.9], 5, 1)

			var dir_b := Vector3(cos(ba2), 0.18 + 0.14 * tu, sin(ba2)).normalized()
			WrSharedFlora._add_atlas_spray(
				st_f, b_mid, (dir_b + Vector3(0.0, 0.18, 0.0)).normalized(),
				1.65 * sc, 1.50 * sc, 2, 0.42, 0.14, c_root * 0.92, c_tip,
				3, bri * 3, is_conifer, 41 + bri * 13, 0.20
			)
			WrSharedFlora._add_atlas_spray(
				st_f, b_end, dir_b,
				1.75 * sc, 1.62 * sc, 3, 0.48, 0.16, c_root, c_tip * 1.06,
				3, bri * 3 + 1, is_conifer, 79 + bri * 17, 0.22
			)
			WrSharedFlora._add_atlas_spray(
				st_f, sub_end, Vector3(cos(sub_a), 0.24, sin(sub_a)).normalized(),
				1.45 * sc, 1.38 * sc, 2, 0.40, 0.14, c_root * 0.95, c_tip,
				3, bri * 3 + 2, is_conifer, 107 + bri * 19, 0.20
			)

			if stage_idx >= 2 and (bri % 3 == 1) and tu < 0.76:
				has_drape = true
				WrSharedFlora._add_hanging_curtain(
					st_d, b_mid, 1.25 * sc, (1.8 + 0.6 * float(bri % 2)) * sc,
					Color(0.52, 0.72, 0.48), Color(0.68, 0.86, 0.60), bri, ba2
				)

		for ai2: int in range(6):
			var aa2 := float(ai2) * TAU / 6.0 + 0.25
			WrSharedFlora._add_atlas_spray(
				st_f, Vector3(0.0, h_t * 0.90, 0.0), Vector3(cos(aa2) * 0.52, 0.85, sin(aa2) * 0.52).normalized(),
				1.70 * sc, 1.65 * sc, 2, 0.38, 0.08, c_root, c_tip * 1.08, 3, ai2, is_conifer, 241 + ai2, 0.14
			)

		var mt := st_w.commit()
		st_f.commit(mt)
		if mats.has("bark") and mt.get_surface_count() > 0:
			mt.surface_set_material(0, mats["bark"])
		if mats.has(leaf_key) and mt.get_surface_count() > 1:
			mt.surface_set_material(1, mats[leaf_key])
		if is_kauri and stage_idx >= 2:
			st_a.generate_tangents()
			st_a.commit(mt)
			if mats.has("amber_resin"):
				mt.surface_set_material(mt.get_surface_count() - 1, mats["amber_resin"])
		if has_drape and mats.has("leaf_drape"):
			st_d.commit(mt)
			mt.surface_set_material(mt.get_surface_count() - 1, mats["leaf_drape"])
		return mt

	# 2. Palms, Pandans & Tree-Ferns (`shroudnikau`, `coconut`, `covepandan`, `shroud_tree_fern`) — 1K pinnate fronds!
	if sp in ["shroudnikau", "coconut", "covepandan", "shroud_tree_fern"]:
		var is_coco := (sp == "coconut")
		var is_pand := (sp == "covepandan")
		var is_fern := (sp == "shroud_tree_fern")
		var h_p := (9.6 if is_coco else (6.8 if sp == "shroudnikau" else (4.4 if is_pand else 5.0))) * sc
		var r_p := (0.24 if is_coco else 0.17) * sc
		var st_pw := SurfaceTool.new()
		st_pw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_pf := SurfaceTool.new()
		st_pf.begin(Mesh.PRIMITIVE_TRIANGLES)
		var lean := Vector3(1.15 * sc, 0.0, 0.25 * sc) if is_coco else Vector3(0.12 * sc, 0.0, 0.0)
		var crown := Vector3(lean.x, h_p, lean.z)
		OrganicLoft.append_tube_to_st(
			st_pw,
			[Vector3(0.0, -0.35, 0.0), Vector3(lean.x * 0.35, h_p * 0.45, lean.z * 0.35), crown],
			[r_p * 1.25, r_p * 0.90, r_p * 0.72],
			[Color(0.46, 0.40, 0.32), Color(0.54, 0.48, 0.40), Color(0.40, 0.58, 0.32) if sp == "shroudnikau" else Color(0.52, 0.46, 0.38)],
			10, 2
		)
		if is_pand and stage_idx >= 1:
			for pri: int in range(4):
				var pa2 := float(pri) * PI * 0.5 + 0.3
				OrganicLoft.append_tube_to_st(
					st_pw, [Vector3(0.0, h_p * 0.28, 0.0), Vector3(cos(pa2) * 0.56 * sc, -0.28, sin(pa2) * 0.56 * sc)],
					[0.05 * sc, 0.038 * sc], [Color(0.50, 0.44, 0.34), Color(0.42, 0.36, 0.28)], 6, 1
				)
		var n_fr := 11 + stage_idx * 2
		var p_mat_key := "leaf_fern" if is_fern else "leaf_palm"
		var p_grid := 3 if is_fern else 1
		for fi: int in range(n_fr):
			var fa := float(fi) / float(n_fr) * TAU + float(fi % 2) * 0.10
			var fl := (2.65 if is_coco else 1.85) * sc
			var fw := (1.05 if is_coco else 0.80) * sc
			WrSharedFlora._add_atlas_spray(
				st_pf, crown + Vector3(0.0, -0.06 * sc, 0.0),
				Vector3(cos(fa), 0.36 if (fi % 2 == 0) else 0.14, sin(fa)).normalized(),
				fw, fl, 1, 0.0, 0.12 if (fi % 2 == 0) else 0.26,
				Color(0.30, 0.60, 0.28), Color(0.54, 0.84, 0.34),
				p_grid, fi, false, 311 + fi, 0.36
			)
		var mp := st_pw.commit()
		st_pf.commit(mp)
		if mats.has("bark") and mp.get_surface_count() > 0:
			mp.surface_set_material(0, mats["bark"])
		if mats.has(p_mat_key) and mp.get_surface_count() > 1:
			mp.surface_set_material(1, mats[p_mat_key])
		return mp

	# 3. `shroud_drum_gall`: Chambered Bole Myrmecophyte Tuber (`1.3-2.6 m`) with dark entry oscula & basal white saltpeter crust!
	if sp == "shroud_drum_gall":
		var st_g := SurfaceTool.new()
		st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_s := SurfaceTool.new()
		st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var gd := 0.92 * sc
		var gh := 1.12 * sc
		OrganicLoft.append_foliage_cluster_to_st(
			st_g, Vector3(0.0, gh * 0.52, 0.0), gd * 0.62, gh * 0.54,
			Color(0.34, 0.25, 0.18), Color(0.54, 0.40, 0.28), 71 + stage_idx, 5
		)
		for oi: int in range(4):
			var oa := float(oi) * PI * 0.5 + 0.4
			var op := Vector3(cos(oa) * gd * 0.50, gh * (0.38 + 0.12 * float(oi % 2)), sin(oa) * gd * 0.50)
			OrganicLoft.append_tube_to_st(
				st_g, [op * 0.85, op * 1.06], [0.09 * sc, 0.07 * sc],
				[Color(0.06, 0.05, 0.05), Color(0.18, 0.12, 0.09)], 8, 1
			)
		OrganicLoft.append_foliage_cluster_to_st(
			st_s, Vector3(0.0, -0.65 * sc, 0.0), gd * 0.82, 0.12 * sc,
			Color(0.78, 0.80, 0.82), Color(0.93, 0.94, 0.95), 113 + stage_idx, 4
		)
		st_g.generate_tangents()
		st_s.generate_tangents()
		var mg := st_g.commit()
		st_s.commit(mg)
		if mats.has("bark") and mg.get_surface_count() > 0:
			mg.surface_set_material(0, mats["bark"])
		if mats.has("saltpeter") and mg.get_surface_count() > 1:
			mg.surface_set_material(1, mats["saltpeter"])
		return mg

	# 4. Paired `shroud_sister_cups` Cistern Sky-Pond (figure-8 twin bromeliad tanks welded snug to trunk forks!)
	if sp == "shroud_sister_cups":
		var st_cw := SurfaceTool.new()
		st_cw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_cl := SurfaceTool.new()
		st_cl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cup_r := 0.44 * sc
		var cup_h := 0.38 * sc
		var sep := cup_r * 1.08
		for side_s: float in [-1.0, 1.0]:
			var cx := side_s * sep
			OrganicLoft.append_tube_to_st(
				st_cw,
				[Vector3(cx, -0.08 * sc, 0.0), Vector3(cx, cup_h * 0.88, 0.0)],
				[cup_r * 0.58, cup_r * 0.92],
				[Color(0.28, 0.38, 0.22), Color(0.46, 0.58, 0.28)], 12, 1
			)
			for li: int in range(10):
				var la := float(li) / 10.0 * TAU
				var p_rim := Vector3(cx + cos(la) * cup_r * 0.82, cup_h * 0.72, sin(la) * cup_r * 0.82)
				WrSharedFlora._add_atlas_spray(
					st_cl, p_rim, Vector3(cos(la), 0.34, sin(la)).normalized(),
					cup_r * 0.74, cup_r * 1.38, 1, 0.0, 0.16,
					Color(0.38, 0.62, 0.26), Color(0.78, 0.34, 0.22),
					1, 0, false, 411 + li, 0.32
				)
		var mc := st_cw.commit()
		st_cl.commit(mc)
		if mats.has("bark") and mc.get_surface_count() > 0:
			mc.surface_set_material(0, mats["bark"])
		if mats.has("leaf_strap") and mc.get_surface_count() > 1:
			mc.surface_set_material(1, mats["leaf_strap"])
		return mc

	# 5. Prototype fallback for `shroud_rata_bridge`
	if sp == "shroud_rata_bridge":
		var st_rb := SurfaceTool.new()
		st_rb.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_tube_to_st(
			st_rb, [Vector3(-1.5 * sc, 0.3 * sc, 0.0), Vector3(0.0, 0.0, 0.0), Vector3(1.5 * sc, 0.3 * sc, 0.0)],
			[0.24 * sc, 0.32 * sc, 0.24 * sc], [Color(0.44, 0.32, 0.22), Color(0.30, 0.46, 0.26), Color(0.44, 0.32, 0.22)], 8, 2
		)
		st_rb.generate_tangents()
		var mrb := st_rb.commit()
		if mats.has("bark") and mrb.get_surface_count() > 0:
			mrb.surface_set_material(0, mats["bark"])
		return mrb

	# 6. Shrubs (`covehibiscus`, `shroud_myrtle_smudge`, `canopyberry`), Hanging `shroudlichen`, Ferns & `cloaktor` Lithophytes!
	if sp in ["shroud_myrtle_smudge", "covehibiscus", "canopyberry"]:
		var sh_h := (1.65 if sp != "canopyberry" else 0.85) * sc
		var st_sw := SurfaceTool.new()
		st_sw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_sl := SurfaceTool.new()
		st_sl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var c0_s := Color(0.36, 0.60, 0.44)
		var c1_s := Color(0.62, 0.80, 0.64) # silver-green aromatic smudge-myrtle!
		if sp == "covehibiscus":
			c0_s = Color(0.34, 0.62, 0.28)
			c1_s = Color(0.88, 0.72, 0.26)
		elif sp == "canopyberry":
			c0_s = Color(0.32, 0.56, 0.28)
			c1_s = Color(0.84, 0.32, 0.32)
		for sbi: int in range(5 + stage_idx):
			var sba := float(sbi) * 2.399963
			var tip_s := Vector3(cos(sba) * sh_h * 0.46, sh_h * (0.55 + 0.32 * float(sbi % 2)), sin(sba) * sh_h * 0.46)
			OrganicLoft.append_tube_to_st(st_sw, [Vector3(0.0, -0.08, 0.0), tip_s], [0.05 * sc, 0.018 * sc], [Color(0.46, 0.38, 0.30), Color(0.42, 0.36, 0.28)], 5, 1)
			WrSharedFlora._add_atlas_spray(
				st_sl, tip_s * 0.78, Vector3(cos(sba) * 0.65, 0.75, sin(sba) * 0.65).normalized(),
				sh_h * 0.68, sh_h * 0.72, 2, 0.42, 0.14, c0_s, c1_s, 3, sbi, false, 511 + sbi, 0.20
			)
		var msh := st_sw.commit()
		st_sl.commit(msh)
		if mats.has("bark") and msh.get_surface_count() > 0:
			msh.surface_set_material(0, mats["bark"])
		if mats.has("leaf_maple") and msh.get_surface_count() > 1:
			msh.surface_set_material(1, mats["leaf_maple"])
		return msh

	if sp == "shroudlichen":
		var st_dr := SurfaceTool.new()
		st_dr.begin(Mesh.PRIMITIVE_TRIANGLES)
		WrSharedFlora._add_hanging_curtain(
			st_dr, Vector3.ZERO, 0.95 * sc, 1.55 * sc,
			Color(0.58, 0.74, 0.54), Color(0.74, 0.86, 0.66), stage_idx * 2, float(stage_idx) * 0.6
		)
		var mdr := st_dr.commit()
		if mats.has("leaf_drape") and mdr.get_surface_count() > 0:
			mdr.surface_set_material(0, mats["leaf_drape"])
		return mdr

	var st_u := SurfaceTool.new()
	st_u.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_mat := "leaf_rosette"

	if sp in ["torcushion", "saffroncloak", "shroud_dew_strand"]:
		var c_a := Color(0.28, 0.54, 0.36)
		var c_b := Color(0.52, 0.74, 0.56)
		if sp == "saffroncloak":
			c_a = Color(0.78, 0.44, 0.10)
			c_b = Color(0.98, 0.68, 0.16)
		elif sp == "shroud_dew_strand":
			c_a = Color(0.56, 0.70, 0.68)
			c_b = Color(0.86, 0.94, 0.94)
		for tci: int in range(6):
			var tca := float(tci) / 6.0 * TAU + 0.2
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(cos(tca) * 0.16 * sc, -0.03, sin(tca) * 0.16 * sc),
				Vector3(cos(tca) * 0.84, 0.54, sin(tca) * 0.84).normalized(),
				0.54 * sc, 0.48 * sc, 2, 0.42, 0.20, c_a, c_b, 3, tci, false, 611 + tci, 0.26
			)
	elif sp in ["ravineblechnum", "kiekievine"]:
		u_mat = "leaf_fern"
		var n_rf := 8 + stage_idx * 2
		for rfi: int in range(n_rf):
			var rfa := float(rfi) / float(n_rf) * TAU
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.04, 0.0), Vector3(cos(rfa) * 0.76, 0.64, sin(rfa) * 0.76).normalized(),
				0.48 * sc, 0.88 * sc, 1, 0.0, 0.18,
				Color(0.28, 0.58, 0.26), Color(0.50, 0.80, 0.34), 3, rfi, false, 711 + rfi, 0.30
			)
	else:
		# `shroud_cloak_bromeliad`, `torbutterwort`, `crimsonorchid`, `giantleaf`: 1K botanical strap rosettes!
		u_mat = "leaf_strap"
		var nb := 9 + stage_idx * 2
		var bl := (1.15 if sp == "giantleaf" else 0.68) * sc
		var bw := (0.62 if sp == "giantleaf" else 0.34) * sc
		var cb0 := Color(0.28, 0.58, 0.26)
		var cb1 := Color(0.48, 0.78, 0.34)
		if sp == "shroud_cloak_bromeliad":
			cb0 = Color(0.68, 0.14, 0.12)
			cb1 = Color(0.96, 0.24, 0.18)
		elif sp == "torbutterwort":
			cb0 = Color(0.44, 0.62, 0.28)
			cb1 = Color(0.72, 0.42, 0.82)
		elif sp == "crimsonorchid":
			cb1 = Color(0.94, 0.24, 0.38)
		for bi4: int in range(nb):
			var a4 := float(bi4) / float(nb) * TAU + float(stage_idx) * 0.2
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.03, 0.0), Vector3(cos(a4) * 0.78, 0.62, sin(a4) * 0.78).normalized(),
				bw, bl, 1, 0.0, 0.18, cb0, cb1, 1, 0, false, 811 + bi4, 0.30
			)
	var mu := st_u.commit()
	if mats.has(u_mat) and mu.get_surface_count() > 0:
		mu.surface_set_material(0, mats[u_mat])
	return mu


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(build_species_stage_mesh(sp, st_i, mats))
		out[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "sh")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "sh", 7, {
				"shroud_amber_kauri": {"surface": 2, "min_stage": 2},
			})
	return out


static func build_catenary_hammock_mesh(spans: Array[Dictionary], mats: Dictionary) -> ArrayMesh:
	## Builds a single combined 2-surface `ArrayMesh` for all paired 3D `Root-Hammock` parabolic-catenary spans:
	##   Surface 0 (`bark`): Flared root-collar cuffs at boughs `a` & `b` + twisted braided rata root cables
	##   Surface 1 (`foliage`): `50 cm`-thick suspended canopy peat sky-turf mattress crowning each span!
	var st_root := SurfaceTool.new()
	st_root.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_turf := SurfaceTool.new()
	st_turf.begin(Mesh.PRIMITIVE_TRIANGLES)

	for sp: Dictionary in spans:
		var pts: Array = sp["pts"]
		if pts.size() < 2:
			continue
		var c_cable := Color(0.46, 0.33, 0.23)
		for lane: int in [-1, 0, 1]:
			var path_v: Array[Vector3] = []
			var rad_v: Array[float] = []
			var col_v: Array[Color] = []
			for i: int in range(pts.size()):
				var rec := pts[i] as Dictionary
				var p: Vector3 = rec["pos"]
				var w := float(rec["w"])
				var th := float(rec["thick"])
				var t := float(rec["t"])
				var i_next := mini(pts.size() - 1, i + 1)
				var i_prev := maxi(0, i - 1)
				var tang := ((pts[i_next] as Dictionary)["pos"] as Vector3) - ((pts[i_prev] as Dictionary)["pos"] as Vector3)
				var side := Vector3.UP.cross(tang).normalized() if tang.length_squared() > 1e-5 else Vector3.RIGHT
				var flare := 1.0 + 0.75 * (pow(1.0 - t, 4.0) + pow(t, 4.0))
				var off := side * (float(lane) * w * 0.34) + Vector3(0.0, -th * (0.45 if lane == 0 else 0.20), 0.0)
				path_v.append(p + off)
				rad_v.append((0.16 if lane == 0 else 0.13) * flare)
				col_v.append(c_cable * (0.85 + 0.15 * flare))
			OrganicLoft.append_tube_to_st(st_root, path_v, rad_v, col_v, 8, 1)

		var turf_pts: Array[Vector3] = []
		var turf_rads: Array[float] = []
		var turf_cols: Array[Color] = []
		for i2: int in range(pts.size()):
			var rec2 := pts[i2] as Dictionary
			turf_pts.append((rec2["pos"] as Vector3) + Vector3(0.0, float(rec2["thick"]) * 0.18, 0.0))
			turf_rads.append(float(rec2["w"]) * 0.38)
			turf_cols.append(Color(0.24, 0.44, 0.22).lerp(Color(0.34, 0.56, 0.26), float(rec2["t"])))
		OrganicLoft.append_tube_to_st(st_turf, turf_pts, turf_rads, turf_cols, 10, 1)

	st_root.generate_tangents()
	st_turf.generate_tangents()
	var m := st_root.commit()
	st_turf.commit(m)
	if mats.has("bark") and m.get_surface_count() > 0:
		m.surface_set_material(0, mats["bark"])
	if mats.has("foliage") and m.get_surface_count() > 1:
		m.surface_set_material(1, mats["foliage"])
	return m


static func build_battered_isle_kfar_horizon(parent: Node3D, far_mat: Material) -> Node3D:
	## Reciprocal `~16 km` NW ocean horizon silhouette on `shroudhills/cove`: Battered Isle's worn cinder cone & `+779 m` olivine plug!
	var hz := Node3D.new()
	hz.name = "KFAR_BatteredIsleVolcanicPlugHorizon"
	hz.position = Vector3(-1380.0, -3.5, -1340.0)
	hz.rotation.y = 0.78

	var cone_mi := MeshInstance3D.new()
	cone_mi.name = "BatteredIsleBreachedCone"
	cone_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(310.0, 74.0, 240.0), 0.16, far_mat, 901, 22, 10)
	hz.add_child(cone_mi)

	var plug_mi := MeshInstance3D.new()
	plug_mi.name = "BatteredIsleOlivinePlugNeck"
	plug_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(92.0, 148.0, 84.0), 0.18, far_mat, 907, 18, 12)
	plug_mi.position = Vector3(24.0, 12.0, -18.0)
	hz.add_child(plug_mi)

	parent.add_child(hz)
	return hz
