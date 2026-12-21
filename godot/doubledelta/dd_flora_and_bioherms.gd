extends RefCounted
## DOUBLE DELTA 40-SPECIES x 5-STAGE HYDRO-ELASTIC SPONGE-BIOHERM, 3D PENNATULACEAN SEA-PEN,
## GOLDEN `SEA-BYSSUS` PEN-SHELL, TETHERED FLOATING PEAT-RAFT, NON-GLOWING `RIA-AMBER`,
## `+38.0 m` RIA SOUND BLUFF TRIMLINE & WESTERN `LIP` ULTRAMAFIC FAULT-CONTACT FLORA
## (`godot/doubledelta/dd_flora_and_bioherms.gd`).
##
## Uses true 3D non-card geometry for hydro-elastic sponges (`chimneysponge`, `brainsponge`, `glassbasket`),
## `seapen`/`whippen`, `penshell` (+ golden *Sea-Byssus*), and `riaamber`, paired with 1K alpha-scissored
## botanical leaf-card atlases (`WrSharedFlora._add_atlas_spray`) on all chenier palms, bamboo, tupelo,
## `+38.0 m` Ria Sound bluff trees/tea/citrus, marsh reeds, and west-bank ultramafic metallophytes!

const KDDeltaPhys := preload("res://krator/biome/ddelta_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")

const ALL_SPECIES: Array[String] = [
	# 3D Volumetric Hydro-Elastic Sponge Bioherms (4 — zero flat card hacks!)
	"chimneysponge", "brainsponge", "glassbasket", "tarfelt",
	# 3D Flexible Mudflat Sea-Pens & Hydroids (3 — bend 85 deg flush in tsunami bores!)
	"seapen", "whippen", "snaphydroid",
	# 3D Bivalves & Golden Sea-Byssus Holdfasts (2)
	"penshell", "visoroyster",
	# Flexible Graminoids, Tethered Peat-Mat Rafts & Aquatics (11)
	"bellowsreed", "bamboorice", "tetherpad", "deltalotus", "redwaterfern",
	"wildrice", "bayoucattail", "silicarush", "brimreed", "fensedge", "bayoulily",
	# Wrack, Non-Emissive Golden `riaamber` Lag & Elevated Chenier Strand (8)
	"driftwrack", "riaamber", "coconut", "bayoufanpalm", "chenierpandan",
	"bayouhibiscus", "chenierglory", "bayoutupelo",
	# `throat` >= +38.0 m Tsunami-Safe Ria Sound Bluff Forest & Terraced Crops (7 — `0` below `+38.0 m`!)
	"bluffoak", "bluffcedar", "bluffcypress", "bluffpine", "bluffbamboo", "tea", "citrus",
	# `lip` West-Bank (`X <= 514`) Arch Ultramafic Metallophytes & `>= +25 m` Araucaria (5 — `0` in sedimentary bowl!)
	"pycnandra", "verdigris", "gymnostoma", "limeshelf", "araucaria",
]

const RIGID_BLUFF_TREES: Array[String] = [
	"bluffoak", "bluffcedar", "bluffcypress", "bluffpine", "bluffbamboo", "tea", "citrus",
]
const ULTRAMAFIC_LIP_SPECIES: Array[String] = [
	"pycnandra", "verdigris", "gymnostoma", "limeshelf", "araucaria",
]
const BORE_BEND_85_SPECIES: Array[String] = [
	"seapen", "whippen", "snaphydroid", "bellowsreed", "wildrice", "bayoucattail", "silicarush", "brimreed", "fensedge",
]
const SPONGE_COMPRESS_SPECIES: Array[String] = ["chimneysponge", "brainsponge", "glassbasket"]
const RAFT_FLOATING_SPECIES: Array[String] = ["bamboorice", "tetherpad", "deltalotus", "redwaterfern"]

const STAGE_SCALES: Array[float] = [0.28, 0.50, 0.74, 0.96, 1.18]


static func build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. `chimneysponge`: True 3D Multi-Tube Fluted Organ-Pipe & Mound Demosponge with Recessed Dark-Plum Oscular Atria!
	if sp == "chimneysponge":
		var st_s := SurfaceTool.new()
		st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_pipes := 2 + mini(stage_idx, 3)
		var c_base := Color(0.62, 0.42, 0.26)
		var c_top := Color(0.84, 0.64, 0.40)
		var c_atrium := Color(0.16, 0.07, 0.14)
		OrganicLoft.append_foliage_cluster_to_st(
			st_s, Vector3(0.0, 0.22 * sc, 0.0), 0.74 * sc, 0.32 * sc, c_base * 0.82, c_base, 19 + stage_idx, 5
		)
		for pi: int in range(n_pipes):
			var pa := float(pi) / float(n_pipes) * TAU + 0.35
			var off_r := (0.0 if pi == 0 else 0.32) * sc
			var px := cos(pa) * off_r
			var pz := sin(pa) * off_r
			var ph := (2.45 if pi == 0 else (1.65 + 0.28 * float(pi % 2))) * sc
			var pr := (0.36 if pi == 0 else 0.26) * sc
			OrganicLoft.append_tube_to_st(
				st_s,
				[
					Vector3(px, -0.12, pz),
					Vector3(px * 1.12, ph * 0.42, pz * 1.12),
					Vector3(px * 1.20, ph * 0.92, pz * 1.20),
					Vector3(px * 1.20, ph, pz * 1.20),
					Vector3(px * 1.20, ph * 0.68, pz * 1.20),
				],
				[pr * 1.28, pr * 1.05, pr * 0.92, pr * 0.66, pr * 0.24],
				[c_base * 0.85, c_base, c_top, c_top * 0.88, c_atrium],
				14, 2
			)
		st_s.generate_tangents()
		var ms := st_s.commit()
		if mats.has("sponge_chimney") and ms.get_surface_count() > 0:
			ms.surface_set_material(0, mats["sponge_chimney"])
		return ms

	# 2. `brainsponge`, `glassbasket` & `tarfelt`
	if sp in ["brainsponge", "glassbasket", "tarfelt"]:
		var st_b := SurfaceTool.new()
		st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
		if sp == "glassbasket":
			var gh := 1.45 * sc
			var gr := 0.38 * sc
			for ri: int in range(8):
				var ra := float(ri) / 8.0 * TAU
				var ra2 := ra + 0.55
				OrganicLoft.append_tube_to_st(
					st_b,
					[Vector3(cos(ra) * gr * 0.55, -0.06, sin(ra) * gr * 0.55), Vector3(cos((ra + ra2) * 0.5) * gr * 0.95, gh * 0.55, sin((ra + ra2) * 0.5) * gr * 0.95), Vector3(cos(ra2) * gr * 1.18, gh, sin(ra2) * gr * 1.18)],
					[0.034 * sc, 0.028 * sc, 0.024 * sc],
					[Color(0.76, 0.82, 0.78), Color(0.88, 0.92, 0.90), Color(0.94, 0.96, 0.94)], 6, 1
				)
		elif sp == "brainsponge":
			OrganicLoft.append_foliage_cluster_to_st(
				st_b, Vector3(0.0, 0.36 * sc, 0.0), 0.72 * sc, 0.48 * sc,
				Color(0.52, 0.44, 0.26), Color(0.80, 0.68, 0.42), 31 + stage_idx, 6
			)
		else:
			OrganicLoft.append_foliage_cluster_to_st(
				st_b, Vector3(0.0, 0.06 * sc, 0.0), 0.74 * sc, 0.11 * sc,
				Color(0.42, 0.16, 0.08), Color(0.82, 0.38, 0.12), 47 + stage_idx, 5
			)
		st_b.generate_tangents()
		var mb := st_b.commit()
		var b_key := "sponge_brain" if sp == "brainsponge" else "sponge_chimney"
		if mats.has(b_key) and mb.get_surface_count() > 0:
			mb.surface_set_material(0, mats[b_key])
		return mb

	# 3. True 3D `seapen`, `whippen` & `snaphydroid` (fleshy rachis + paired 3D plumose pinnules — zero flat cards!)
	if sp in ["seapen", "whippen", "snaphydroid"]:
		var st_p := SurfaceTool.new()
		st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
		var ph2 := (1.75 if sp == "seapen" else (2.35 if sp == "whippen" else 1.0)) * sc
		var c_stalk := Color(0.74, 0.30, 0.26) if sp == "seapen" else (Color(0.82, 0.52, 0.24) if sp == "whippen" else Color(0.62, 0.50, 0.42))
		var c_pin := Color(0.92, 0.48, 0.40) if sp == "seapen" else Color(0.94, 0.70, 0.36)
		OrganicLoft.append_tube_to_st(
			st_p,
			[Vector3(0.0, -0.14, 0.0), Vector3(0.03 * sc, ph2 * 0.45, 0.0), Vector3(0.08 * sc, ph2, 0.02 * sc)],
			[0.09 * sc if sp == "seapen" else 0.045 * sc, 0.058 * sc if sp == "seapen" else 0.030 * sc, 0.015 * sc],
			[c_stalk * 0.78, c_stalk, c_pin], 10, 2
		)
		if sp == "seapen":
			var n_pairs := 9 + stage_idx * 2
			for qi: int in range(n_pairs):
				var uq := float(qi) / float(maxi(1, n_pairs - 1))
				var yq := lerpf(ph2 * 0.22, ph2 * 0.95, uq)
				var plen := 0.42 * sc * sin(clampf(uq * 0.88 + 0.08, 0.1, 0.96) * PI)
				for side_q: float in [-1.0, 1.0]:
					OrganicLoft.append_blade_or_petal_to_st(
						st_p, Vector3(0.04 * sc * uq, yq, 0.0), Vector3(side_q, 0.0, 0.18),
						plen, 0.12 * sc, plen * 0.28, plen * 0.16, c_stalk, c_pin
					)
		elif sp == "snaphydroid":
			for hi: int in range(5):
				var ha := float(hi) / 5.0 * TAU
				OrganicLoft.append_tube_to_st(
					st_p, [Vector3(0.0, ph2 * 0.45, 0.0), Vector3(cos(ha) * 0.28 * sc, ph2 * 0.92, sin(ha) * 0.28 * sc)],
					[0.024 * sc, 0.008 * sc], [c_stalk, c_pin], 6, 1
				)
		st_p.generate_tangents()
		var mpen := st_p.commit()
		if mats.has("seapen_flesh") and mpen.get_surface_count() > 0:
			mpen.surface_set_material(0, mats["seapen_flesh"])
		return mpen

	# 4. `penshell` (3D upright *Pinna* bivalve + golden *Sea-Byssus* anchor cables!) & `visoroyster`
	if sp == "penshell":
		var st_sh := SurfaceTool.new()
		st_sh.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_by := SurfaceTool.new()
		st_by.begin(Mesh.PRIMITIVE_TRIANGLES)
		var sh_h := 0.76 * sc
		for v_side: float in [-1.0, 1.0]:
			OrganicLoft.append_blade_or_petal_to_st(
				st_sh, Vector3(0.0, -0.10, v_side * 0.02 * sc), Vector3(0.15 * v_side, 0.0, v_side),
				0.28 * sc, 0.32 * sc, sh_h, 0.02, Color(0.34, 0.26, 0.20), Color(0.58, 0.46, 0.34)
			)
		for bi: int in range(7):
			var ba := float(bi) / 7.0 * TAU + 0.2
			OrganicLoft.append_tube_to_st(
				st_by,
				[Vector3(0.0, 0.08 * sc, 0.0), Vector3(cos(ba) * 0.38 * sc, -0.05, sin(ba) * 0.38 * sc)],
				[0.012 * sc, 0.006 * sc],
				[Color(0.84, 0.64, 0.20), Color(0.96, 0.80, 0.30)], 5, 1
			)
		st_sh.generate_tangents()
		st_by.generate_tangents()
		var mps := st_sh.commit()
		st_by.commit(mps)
		if mats.has("shell") and mps.get_surface_count() > 0:
			mps.surface_set_material(0, mats["shell"])
		if mats.has("byssus_gold") and mps.get_surface_count() > 1:
			mps.surface_set_material(1, mats["byssus_gold"])
		return mps

	if sp == "visoroyster":
		var st_oy := SurfaceTool.new()
		st_oy.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_foliage_cluster_to_st(
			st_oy, Vector3(0.0, 0.10 * sc, 0.0), 0.52 * sc, 0.18 * sc,
			Color(0.56, 0.55, 0.52), Color(0.84, 0.82, 0.78), 67 + stage_idx, 5
		)
		st_oy.generate_tangents()
		var moy := st_oy.commit()
		if mats.has("shell") and moy.get_surface_count() > 0:
			moy.surface_set_material(0, mats["shell"])
		return moy

	# 5. Non-Emissive Golden `riaamber` Nodules (`roughness = 0.18`, `emission_enabled = false`!)
	if sp == "riaamber":
		var st_am := SurfaceTool.new()
		st_am.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_foliage_cluster_to_st(
			st_am, Vector3(0.0, 0.09 * sc, 0.0), 0.24 * sc, 0.14 * sc,
			Color(0.68, 0.36, 0.06), Color(0.94, 0.64, 0.14), 101 + stage_idx, 3
		)
		st_am.generate_tangents()
		var mam := st_am.commit()
		if mats.has("ria_amber") and mam.get_surface_count() > 0:
			mam.surface_set_material(0, mats["ria_amber"])
		return mam

	# 6. Chenier Palms (`coconut`, `bayoufanpalm`, `chenierpandan`) & `bluffbamboo` (1K alpha-scissor fronds!)
	if sp in ["coconut", "bayoufanpalm", "chenierpandan", "bluffbamboo"]:
		var is_coco := (sp == "coconut")
		var is_bamb := (sp == "bluffbamboo")
		var hp := (9.4 if is_coco else (7.4 if sp == "bayoufanpalm" else (6.2 if is_bamb else 4.4))) * sc
		var rp := (0.23 if is_coco else (0.09 if is_bamb else 0.17)) * sc
		var st_pw := SurfaceTool.new()
		st_pw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_pf := SurfaceTool.new()
		st_pf.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_culms := 4 if is_bamb else 1
		var lf_mat := "leaf_bamboo" if is_bamb else "leaf_palm"
		var lf_grid := 3 if is_bamb else 1
		var lf_top := is_bamb
		for ci: int in range(n_culms):
			var ox := (cos(float(ci) * 1.6) * 0.28 * sc) if is_bamb else 0.0
			var oz := (sin(float(ci) * 1.6) * 0.28 * sc) if is_bamb else 0.0
			var lean := Vector3(1.1 * sc, 0.0, 0.2 * sc) if is_coco else Vector3(ox * 1.4, 0.0, oz * 1.4)
			var top_p := Vector3(ox + lean.x, hp, oz + lean.z)
			OrganicLoft.append_tube_to_st(
				st_pw, [Vector3(ox, -0.32, oz), Vector3(ox + lean.x * 0.4, hp * 0.48, oz + lean.z * 0.4), top_p],
				[rp * 1.2, rp * 0.9, rp * 0.68],
				[Color(0.44, 0.52, 0.28) if is_bamb else Color(0.50, 0.44, 0.34), Color(0.54, 0.52, 0.36), Color(0.50, 0.54, 0.34)],
				9, 2
			)
			var n_fr := 6 if is_bamb else (11 + stage_idx * 2)
			for fi: int in range(n_fr):
				var fa := float(fi) / float(n_fr) * TAU + float(fi % 2) * 0.10
				var fl := (1.35 if is_bamb else (2.65 if is_coco else 1.80)) * sc
				var fw := (0.78 if is_bamb else (1.05 if is_coco else 0.78)) * sc
				WrSharedFlora._add_atlas_spray(
					st_pf, top_p + Vector3(0.0, -0.08 * sc, 0.0),
					Vector3(cos(fa), 0.34 if (fi % 2 == 0) else 0.14, sin(fa)).normalized(),
					fw, fl, 1, 0.0, 0.14 if (fi % 2 == 0) else 0.26,
					Color(0.32, 0.62, 0.28), Color(0.56, 0.84, 0.34),
					lf_grid, fi, lf_top, 401 + ci * 19 + fi, 0.34
				)
		var mp2 := st_pw.commit()
		st_pf.commit(mp2)
		if mats.has("bamboo" if is_bamb else "bark") and mp2.get_surface_count() > 0:
			mp2.surface_set_material(0, mats["bamboo" if is_bamb else "bark"])
		if mats.has(lf_mat) and mp2.get_surface_count() > 1:
			mp2.surface_set_material(1, mats[lf_mat])
		return mp2

	# 7. `bayoutupelo`, `+38 m` Ria Sound Bluff Trees & West-Bank `lip` Ultramafic Trees (1K alpha-scissor leaf cards!)
	if sp in [
		"bayoutupelo", "bluffoak", "bluffcedar", "bluffcypress", "bluffpine", "citrus",
		"pycnandra", "verdigris", "gymnostoma", "araucaria",
	]:
		var is_shrub := sp in ["verdigris", "citrus"]
		var is_conifer := sp in ["bluffcedar", "bluffcypress", "bluffpine", "gymnostoma", "araucaria"]
		var is_col := sp in ["araucaria", "bluffcypress"]
		var ht := (3.5 if is_shrub else (14.5 if is_col else 10.6)) * sc
		var rb := (0.16 if is_shrub else 0.36) * sc
		var st_tw := SurfaceTool.new()
		st_tw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_tf := SurfaceTool.new()
		st_tf.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cbk := Color(0.32, 0.48, 0.44) if sp in ["pycnandra", "verdigris"] else Color(0.50, 0.42, 0.34)
		OrganicLoft.append_tube_to_st(
			st_tw, [Vector3(0.0, -0.40, 0.0), Vector3(0.04 * sc, ht * 0.48, 0.0), Vector3(0.0, ht * 0.92, 0.0)],
			[rb * 1.48, rb * 0.90, rb * 0.22], [cbk * 0.8, cbk, cbk], 11, 2
		)
		if sp == "bayoutupelo" and stage_idx >= 2:
			for ki: int in range(5):
				var ka := float(ki) * 1.25
				var kp := Vector3(cos(ka) * rb * 2.8, 0.0, sin(ka) * rb * 2.8)
				OrganicLoft.append_tube_to_st(st_tw, [kp + Vector3(0.0, -0.28, 0.0), kp + Vector3(0.0, 0.62 * sc, 0.0)], [0.09 * sc, 0.03 * sc], [cbk * 0.75, cbk], 6, 1)

		var cin := Color(0.30, 0.58, 0.32)
		var cout := Color(0.50, 0.80, 0.38)
		if sp in ["pycnandra", "verdigris"]:
			cin = Color(0.24, 0.58, 0.50)
			cout = Color(0.38, 0.82, 0.68) # electric-teal nickel-hyperaccumulator sap & foliage!
		elif sp == "citrus":
			cout = Color(0.62, 0.84, 0.32)
		elif is_conifer:
			cin = Color(0.28, 0.54, 0.36)
			cout = Color(0.44, 0.72, 0.44)

		var t_leaf_key := "leaf_podocarp" if is_conifer else ("leaf_maple" if is_shrub else "leaf_broad")
		var n_tiers := (9 if is_col else (6 if is_shrub else 8)) + stage_idx * 2
		for ti: int in range(n_tiers):
			var tu := float(ti) / float(maxi(1, n_tiers - 1))
			var yt := lerpf(ht * (0.28 if is_shrub else 0.36), ht * 0.90, tu)
			var ba3 := float(ti) * 2.399963 + 0.25
			var rad_t := (1.45 * lerpf(1.15, 0.45, tu) if is_col else (2.10 if not is_shrub else 0.95) * lerpf(1.05, 0.55, tu)) * sc
			var bmid := Vector3(cos(ba3) * rad_t * 0.52, yt + 0.22 * sc, sin(ba3) * rad_t * 0.52)
			var btip := Vector3(cos(ba3) * rad_t, yt + (0.38 if not is_conifer else 0.14) * sc, sin(ba3) * rad_t)
			var r_br := rb * lerpf(0.36, 0.14, tu)
			OrganicLoft.append_tube_to_st(st_tw, [Vector3(0.0, yt, 0.0), bmid, btip], [r_br, r_br * 0.62, r_br * 0.16], [cbk, cbk, cbk * 0.9], 6, 1)
			var cw := (1.38 if not is_shrub else 0.76) * sc
			var ch := (1.32 if not is_shrub else 0.72) * sc
			var dir_t := Vector3(cos(ba3), 0.18 + 0.14 * tu, sin(ba3)).normalized()
			WrSharedFlora._add_atlas_spray(st_tf, bmid, dir_t, cw * 0.88, ch * 0.85, 2, 0.40, 0.14, cin * 0.92, cout, 3, ti * 2, is_conifer, 501 + ti * 13, 0.20)
			WrSharedFlora._add_atlas_spray(st_tf, btip, dir_t, cw, ch, 2, 0.44, 0.16, cin, cout * 1.06, 3, ti * 2 + 1, is_conifer, 577 + ti * 17, 0.22)
		for ai3: int in range(5):
			var aa3 := float(ai3) * TAU / 5.0 + 0.2
			WrSharedFlora._add_atlas_spray(
				st_tf, Vector3(0.0, ht * 0.90, 0.0), Vector3(cos(aa3) * 0.50, 0.86, sin(aa3) * 0.50).normalized(),
				(1.25 if not is_shrub else 0.72) * sc, (1.25 if not is_shrub else 0.72) * sc,
				2, 0.36, 0.08, cin, cout * 1.08, 3, ai3, is_conifer, 641 + ai3, 0.14
			)
		var mtr := st_tw.commit()
		st_tf.commit(mtr)
		if mats.has("bark") and mtr.get_surface_count() > 0:
			mtr.surface_set_material(0, mats["bark"])
		if mats.has(t_leaf_key) and mtr.get_surface_count() > 1:
			mtr.surface_set_material(1, mats[t_leaf_key])
		return mtr

	# 8. Clipped Bluff `tea` Hedges, Floating Pads (`tetherpad`, `deltalotus`, `redwaterfern`), Graminoids & Shrubs!
	if sp == "tea":
		var st_tea := SurfaceTool.new()
		st_tea.begin(Mesh.PRIMITIVE_TRIANGLES)
		for thi: int in range(8):
			var tha := float(thi) / 8.0 * TAU + 0.2
			WrSharedFlora._add_atlas_spray(
				st_tea, Vector3(cos(tha) * 0.22 * sc, 0.10 * sc, sin(tha) * 0.22 * sc),
				Vector3(cos(tha) * 0.65, 0.76, sin(tha) * 0.65).normalized(),
				0.72 * sc, 0.68 * sc, 2, 0.42, 0.14,
				Color(0.32, 0.62, 0.26), Color(0.54, 0.84, 0.34), 3, thi, false, 701 + thi, 0.18
			)
		var mtea := st_tea.commit()
		if mats.has("leaf_maple") and mtea.get_surface_count() > 0:
			mtea.surface_set_material(0, mats["leaf_maple"])
		return mtea

	var st_g := SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	var g_mat := "foliage"
	if sp in ["tetherpad", "deltalotus", "redwaterfern", "limeshelf"]:
		var pc0 := Color(0.24, 0.48, 0.24)
		var pc1 := Color(0.42, 0.66, 0.32)
		if sp == "redwaterfern":
			pc0 = Color(0.56, 0.16, 0.14)
			pc1 = Color(0.84, 0.26, 0.20)
		elif sp == "deltalotus":
			pc1 = Color(0.92, 0.60, 0.72)
		elif sp == "limeshelf":
			pc0 = Color(0.76, 0.78, 0.76)
			pc1 = Color(0.90, 0.92, 0.90)
		for pi2: int in range(6):
			var pa4 := float(pi2) / 6.0 * TAU
			OrganicLoft.append_blade_or_petal_to_st(
				st_g, Vector3(0.0, 0.03, 0.0), Vector3(cos(pa4), 0.0, sin(pa4)),
				0.52 * sc, 0.34 * sc, 0.05 * sc, 0.02 * sc, pc0, pc1
			)
		if sp == "tetherpad":
			var h_pts: Array[Vector3] = []
			var h_rads: Array[float] = []
			var h_cols: Array[Color] = []
			for hi2: int in range(9):
				var uh := float(hi2) / 8.0
				h_pts.append(Vector3(cos(uh * TAU * 2.0) * 0.12 * sc, -uh * 1.15 * sc, sin(uh * TAU * 2.0) * 0.12 * sc))
				h_rads.append(0.022 * sc)
				h_cols.append(Color(0.28, 0.34, 0.18))
			OrganicLoft.append_tube_to_st(st_g, h_pts, h_rads, h_cols, 6, 1)
		st_g.generate_tangents()
	elif sp in ["bayouhibiscus", "chenierglory", "bayoulily"]:
		g_mat = "leaf_maple"
		var fc1_b := Color(0.92, 0.32, 0.36) if sp == "bayouhibiscus" else (Color(0.68, 0.44, 0.88) if sp == "chenierglory" else Color(0.92, 0.90, 0.78))
		for bhi: int in range(6):
			var bha := float(bhi) / 6.0 * TAU
			WrSharedFlora._add_atlas_spray(
				st_g, Vector3(0.0, -0.03, 0.0), Vector3(cos(bha) * 0.78, 0.62, sin(bha) * 0.78).normalized(),
				0.58 * sc, 0.72 * sc, 2, 0.38, 0.18, Color(0.32, 0.60, 0.28), fc1_b, 3, bhi, false, 801 + bhi, 0.24
			)
	else:
		# 1K `leaf_horsetail` sprays for flexible reeds, wildrice, bamboorice, cattails, rush, sedge & driftwrack!
		g_mat = "leaf_horsetail"
		var bl2 := (1.55 if sp in ["bellowsreed", "bamboorice", "wildrice", "bayoucattail"] else 0.88) * sc
		var gc0 := Color(0.32, 0.58, 0.28)
		var gc1 := Color(0.56, 0.80, 0.36)
		if sp in ["bamboorice", "wildrice"]:
			gc1 = Color(0.82, 0.74, 0.34)
		elif sp == "driftwrack":
			gc0 = Color(0.42, 0.36, 0.20)
			gc1 = Color(0.58, 0.50, 0.26)
		var n_sp := 6 + stage_idx
		for bi5: int in range(n_sp):
			var a5 := float(bi5) / float(n_sp) * TAU
			var lift := 0.35 if sp == "driftwrack" else 0.90
			WrSharedFlora._add_atlas_spray(
				st_g, Vector3(0.0, -0.04, 0.0), Vector3(cos(a5) * (1.0 - lift * 0.6), lift, sin(a5) * (1.0 - lift * 0.6)).normalized(),
				0.48 * sc, bl2, 2, 0.32, 0.10 if sp != "driftwrack" else 0.28,
				gc0, gc1, 3, bi5, false, 881 + bi5, 0.16 if sp != "driftwrack" else 0.32
			)
	var mg := st_g.commit()
	if mats.has(g_mat) and mg.get_surface_count() > 0:
		mg.surface_set_material(0, mats[g_mat])
	return mg


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(build_species_stage_mesh(sp, st_i, mats))
		out[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "dd")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "dd", 7)
	return out
