extends RefCounted
## MATRON'S COAST 25-SPECIES x 5-STAGE 100%-TERRESTRIAL FLORA, RAZOR 2.20 m RADULA BROWSE-LINE CATHEDRAL,
## CAULIFLOROUS NACRE-PLUM CORDS, BIOGENIC COQUINA CONCH-MIDDENS (26 EMBEDDED FOSSIL SHELLS EACH),
## SOUTHERN RADULA-RASPED LAND-KELP STUBS & 16-POOL SHELL-TUFA CATARACT (`godot/matronscoast/mc_flora_and_landforms.gd`).
##
## Uses 1K alpha-scissored botanical leaf-card atlases (`WrSharedFlora._add_atlas_spray` / `_add_hanging_curtain`)
## across all trees, palms, tree-ferns, ferns, shrubs, bromeliads, and bryophytes (`0` solid polygon-ball crowns!).

const KRand := preload("res://tests/rand/krand.gd")
const KSnailPhys := preload("res://krator/biome/snail_phys.gd")
const KShroudhillsPhys := preload("res://krator/biome/shroudhills_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const WrSharedFlora := preload("res://western_region/wr_shared_flora.gd")

const ALL_SPECIES: Array[String] = [
	# 2.20 m Browse-Line Cathedral Canopy & Montane Cloud Trees (6)
	"nacretree", "shroud_kohekohe", "shroud_amber_kauri", "chalkfig", "saltmyrtle", "cloudpodocarp",
	# Anti-Radula Spine / Alkaloid Refugia & Tree-Ferns (4)
	"radulathorn", "opalthorn_briar", "misttreefern", "bitterfern",
	# Coquina Midden Calciphiles & Mucus Highway Specialists (6)
	"conchorchid", "shellginger", "slimecup", "mucusmoss", "shellreed", "tufalily",
	# Southern Kelp-Grazing Front & Intertidal Spray Guild (5)
	"velvetkelp_stub", "stormwrack", "wineweed", "spraycoral", "wracksamphire",
	# Epiphyte Sky-Ponds & Radula-Scrape Crusts (4 — strictly 0 `shroud_drum_gall`s!)
	"shroud_sister_cups", "nacrebracket", "scrapelichen", "murexwort",
]

const BROWSE_CANOPY_TREES: Array[String] = [
	"nacretree", "shroud_kohekohe", "shroud_amber_kauri", "chalkfig", "saltmyrtle",
]
const MIDDEN_CALCIPHILES: Array[String] = ["conchorchid", "shellginger"]
const HIGHWAY_SHOULDER_SPECIES: Array[String] = ["slimecup", "mucusmoss"]
const KELPFRONT_BENCH_SPECIES: Array[String] = ["velvetkelp_stub", "stormwrack", "wineweed", "spraycoral"]

const STAGE_SCALES: Array[float] = [0.28, 0.50, 0.74, 0.96, 1.18]


static func _min_footprint_terrain_y(sampler: RefCounted, cx: float, cz: float, radius_m: float) -> float:
	if sampler == null:
		return 0.0
	var ymin := float(sampler.call("terrain_h", cx, cz))
	if radius_m <= 0.15:
		return ymin
	for i8: int in range(8):
		var a8 := float(i8) * TAU / 8.0
		var r8 := radius_m * 0.58
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a8) * r8, cz + sin(a8) * r8)))
	for i12: int in range(12):
		var a12 := float(i12) * TAU / 12.0
		var r12 := radius_m * 1.04
		ymin = minf(ymin, float(sampler.call("terrain_h", cx + cos(a12) * r12, cz + sin(a12) * r12)))
	return ymin


static func append_raup_shell_to_st(
	st: SurfaceTool,
	origin: Vector3,
	basis_xf: Basis,
	shell_len: float,
	spiral_sign: int,
	high_spired: bool,
	c_apex: Color,
	c_lip: Color,
	n_turns: float = 3.5,
	steps_turn: int = 10,
	ring_segs: int = 10
) -> void:
	## Appends a watertight 3D Raup logarithmic helicospiral conch/cone shell (`spiral_sign = +1` dextral, `-1` sinistral).
	var total_steps := maxi(12, int(round(n_turns * float(steps_turn))))
	var rings_p: Array = []
	var rings_c: Array = []
	for i: int in range(total_steps + 1):
		var u := float(i) / float(total_steps)
		var theta := u * n_turns * TAU * float(spiral_sign)
		var g := pow(u * 0.92 + 0.08, 1.45)
		var r_tube := shell_len * (0.20 if high_spired else 0.25) * g
		var r_coil := shell_len * (0.14 if high_spired else 0.19) * g
		var y_spire := shell_len * (0.86 if high_spired else 0.64) * (1.0 - g)
		var ctr_local := Vector3(cos(theta) * r_coil, y_spire + r_tube * 0.62, sin(theta) * r_coil)
		var rad_dir := Vector3(cos(theta), 0.0, sin(theta))
		var tang_dir := Vector3(-sin(theta) * float(spiral_sign), -0.32, cos(theta) * float(spiral_sign)).normalized()
		var up_dir := tang_dir.cross(rad_dir).normalized()
		var flare := 1.0 + 0.22 * smoothstep(0.86, 1.0, u)
		var band := 0.5 + 0.5 * sin(u * 34.0)
		var col := c_apex.lerp(c_lip, u).lerp(c_apex * 0.72, 0.24 * band)
		var prow: Array[Vector3] = []
		for k: int in range(ring_segs + 1):
			var a := float(k % ring_segs) / float(ring_segs) * TAU
			var p_l := ctr_local + (rad_dir * cos(a) + up_dir * (sin(a) * 1.12)) * (r_tube * flare)
			prow.append(origin + basis_xf * p_l)
		rings_p.append(prow)
		rings_c.append(col)

	for i2: int in range(total_steps):
		var c0: Color = rings_c[i2]
		var c1: Color = rings_c[i2 + 1]
		var u0 := float(i2) / float(total_steps)
		var u1 := float(i2 + 1) / float(total_steps)
		for k2: int in range(ring_segs):
			var p00: Vector3 = rings_p[i2][k2]
			var p01: Vector3 = rings_p[i2][k2 + 1]
			var p10: Vector3 = rings_p[i2 + 1][k2]
			var p11: Vector3 = rings_p[i2 + 1][k2 + 1]
			var nrm := ((p10 - p00).cross(p01 - p00)).normalized()
			if nrm.length_squared() < 1e-6:
				nrm = Vector3.UP
			var v0 := float(k2) / float(ring_segs)
			var v1 := float(k2 + 1) / float(ring_segs)
			for tri_v: Array in [
				[p00, Vector2(u0, v0), c0], [p10, Vector2(u1, v0), c1], [p01, Vector2(u0, v1), c0],
				[p01, Vector2(u0, v1), c0], [p10, Vector2(u1, v0), c1], [p11, Vector2(u1, v1), c1],
			]:
				st.set_normal(nrm)
				st.set_uv(tri_v[1] as Vector2)
				st.set_color(tri_v[2] as Color)
				st.add_vertex(tri_v[0] as Vector3)


static func build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. Lowland 2.20 m Browse-Line Cathedral Trees & Cloudslope Podocarp (1K alpha-scissor leaf cards!)
	if sp in ["nacretree", "shroud_kohekohe", "shroud_amber_kauri", "chalkfig", "saltmyrtle", "cloudpodocarp"]:
		var is_cloud := (sp == "cloudpodocarp")
		var is_kauri := (sp == "shroud_amber_kauri")
		var is_nacre := (sp == "nacretree")
		var is_small := (sp == "saltmyrtle")
		var is_conifer := is_cloud or is_kauri
		var h_tot := (16.5 if is_kauri else (13.4 if sp in ["shroud_kohekohe", "chalkfig"] else (11.2 if is_nacre else (10.8 if is_cloud else 7.2)))) * sc
		# Mature/veteran lowland trees strictly clear the 2.20 m radula browse-skirt (`min_fol_y >= 2.55 m`)!
		var min_fol_y := (1.35 if is_cloud else 2.58) if stage_idx >= 2 else maxf(1.35 if not is_cloud else 0.85, h_tot * 0.56)
		h_tot = maxf(h_tot, min_fol_y + 1.85)
		var r_base := (0.50 if is_kauri else (0.38 if not is_small else 0.24)) * sc

		var st_w := SurfaceTool.new()
		st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_f := SurfaceTool.new()
		st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_x := SurfaceTool.new()
		st_x.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_d := SurfaceTool.new()
		st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
		var has_extra := false
		var has_drape := false

		var c_bk := Color(0.52, 0.43, 0.35)
		if is_nacre:
			c_bk = Color(0.62, 0.58, 0.53)
		elif is_kauri:
			c_bk = Color(0.58, 0.44, 0.32)
		elif sp == "chalkfig":
			c_bk = Color(0.68, 0.66, 0.60)

		var fork_y := maxf(min_fol_y + 0.42, h_tot * (0.48 if is_cloud else 0.54))
		OrganicLoft.append_tube_to_st(
			st_w,
			[Vector3(0.0, -0.45, 0.0), Vector3(0.05 * sc, fork_y * 0.45, -0.04 * sc), Vector3(-0.05 * sc, fork_y, 0.04 * sc), Vector3(0.0, h_tot * 0.90, 0.0)],
			[r_base * 1.45, r_base * 0.95, r_base * 0.72, r_base * 0.24],
			[c_bk * 0.80, c_bk, c_bk, c_bk * 1.04],
			12, 2
		)
		# Fluted buttress roots on kohekohe, chalkfig, kauri & cloudpodocarp
		if sp in ["shroud_kohekohe", "chalkfig", "shroud_amber_kauri", "cloudpodocarp"] and stage_idx >= 2:
			for bi: int in range(5):
				var ba := float(bi) * TAU / 5.0 + 0.32
				OrganicLoft.append_tube_to_st(
					st_w,
					[Vector3(cos(ba) * r_base * 0.48, 1.50 * sc, sin(ba) * r_base * 0.48), Vector3(cos(ba) * r_base * 2.15, -0.42, sin(ba) * r_base * 2.15)],
					[r_base * 0.30, r_base * 0.16],
					[c_bk, c_bk * 0.78],
					7, 1
				)

		# Welded cauliflorous calcium-bribe pearl-plum trunk cords on `nacretree` at `1.38..1.84 m`!
		if is_nacre and stage_idx >= 2:
			has_extra = true
			for ci: int in range(5):
				var ca := float(ci) / 5.0 * TAU + 0.2
				var r_tr := r_base * 0.92
				var p_root := Vector3(cos(ca) * r_tr, 1.84, sin(ca) * r_tr)
				var p_tip := Vector3(cos(ca) * (r_tr + 0.16), 1.38, sin(ca) * (r_tr + 0.16))
				OrganicLoft.append_tube_to_st(
					st_w, [p_root, p_tip], [0.025, 0.018], [c_bk * 0.85, Color(0.36, 0.42, 0.26)], 6, 1
				)
				for pi: int in range(3):
					var tp := float(pi + 1) / 3.2
					var pp := p_root.lerp(p_tip, tp) + Vector3(cos(ca + float(pi)) * 0.04, 0.0, sin(ca + float(pi)) * 0.04)
					OrganicLoft.append_foliage_cluster_to_st(
						st_x, pp, 0.082, 0.092, Color(0.84, 0.78, 0.82), Color(0.95, 0.92, 0.90), 31 + ci * 7 + pi, 2
					)

		# Weeping golden amber resin stalactites on `shroud_amber_kauri` (`emission_enabled = false`!)
		if is_kauri and stage_idx >= 2:
			has_extra = true
			for ai: int in range(4):
				var aa := float(ai) * 1.57 + 0.6
				var r_ak := r_base * 0.86
				var p_a0 := Vector3(cos(aa) * r_ak, fork_y * 0.72, sin(aa) * r_ak)
				OrganicLoft.append_tube_to_st(
					st_x,
					[p_a0, p_a0 + Vector3(cos(aa) * 0.06, -0.52 * sc, sin(aa) * 0.06)],
					[0.065 * sc, 0.018 * sc],
					[Color(0.76, 0.46, 0.10), Color(0.92, 0.64, 0.16)],
					7, 1
				)

		# 1K alpha-cutout botanical leaf-card hues (textures average ~0.64 luminance, so 0.34..0.82 sRGB gives rich natural canopy!)
		var c_root := Color(0.32, 0.60, 0.30)
		var c_tip := Color(0.50, 0.80, 0.36)
		if is_conifer:
			c_root = Color(0.28, 0.54, 0.34)
			c_tip = Color(0.44, 0.72, 0.42)
		elif is_nacre:
			c_root = Color(0.34, 0.64, 0.36)
			c_tip = Color(0.54, 0.84, 0.44)
		elif is_small:
			c_root = Color(0.36, 0.62, 0.38)
			c_tip = Color(0.56, 0.78, 0.48)

		var leaf_key := "leaf_podocarp" if is_conifer else ("leaf_maple" if is_small else "leaf_broad")
		var stem_top := is_conifer
		var n_br := (10 if is_conifer else 8) + stage_idx * 2
		for bri: int in range(n_br):
			var tu := float(bri) / float(maxi(1, n_br - 1))
			var ba2 := float(bri) * 2.399963 + 0.25
			var yb := lerpf(fork_y, h_tot * 0.90, tu)
			var span_r := (2.65 if is_kauri else (2.15 if not is_small else 1.45)) * sc * lerpf(1.06, 0.56, pow(tu, 0.85))
			var b_start := Vector3(0.0, yb, 0.0)
			var b_mid := Vector3(cos(ba2) * span_r * 0.52, maxf(min_fol_y + 0.55, yb + 0.38 * sc), sin(ba2) * span_r * 0.52)
			var b_end := Vector3(cos(ba2) * span_r, maxf(min_fol_y + 0.68, yb + (0.44 if not is_conifer else 0.22) * sc), sin(ba2) * span_r)
			var r_br := r_base * lerpf(0.38, 0.15, tu)
			OrganicLoft.append_tube_to_st(
				st_w, [b_start, b_mid, b_end],
				[r_br, r_br * 0.62, r_br * 0.18], [c_bk, c_bk, c_bk * 0.92], 7, 1
			)
			# Grafted secondary sub-twig fork so boughs never terminate bare
			var sub_a := ba2 + (0.52 if bri % 2 == 0 else -0.52)
			var sub_end := b_mid + Vector3(cos(sub_a) * span_r * 0.48, 0.24 * sc, sin(sub_a) * span_r * 0.48)
			sub_end.y = maxf(min_fol_y + 0.62, sub_end.y)
			OrganicLoft.append_tube_to_st(st_w, [b_mid, sub_end], [r_br * 0.48, r_br * 0.14], [c_bk, c_bk * 0.9], 5, 1)

			# Low-droop browse-trimmed leaf-card sprays on lowest boughs (`yb - min_fol_y < 1.1 m`) so tips never dip below 2.20 m!
			var is_low_tier := (not is_cloud) and (yb < min_fol_y + 1.15)
			var drp := 0.05 if is_low_tier else (0.16 if is_conifer else 0.12)
			var arch_d := 0.08 if is_low_tier else 0.18
			var cw := (1.55 if not is_small else 1.12) * sc
			var ch := (1.42 if not is_small else 1.05) * sc
			var dir_xz := Vector3(cos(ba2), 0.16 + 0.14 * tu, sin(ba2)).normalized()
			WrSharedFlora._add_atlas_spray(
				st_f, b_mid, (dir_xz + Vector3(0.0, 0.18, 0.0)).normalized(),
				cw * 0.92, ch * 0.88, 2, 0.42, drp, c_root * 0.92, c_tip,
				3, bri * 3, stem_top, 41 + bri * 13, arch_d
			)
			WrSharedFlora._add_atlas_spray(
				st_f, b_end, dir_xz,
				cw, ch, 3, 0.50, drp, c_root, c_tip * 1.06,
				3, bri * 3 + 1, stem_top, 73 + bri * 17, arch_d
			)
			WrSharedFlora._add_atlas_spray(
				st_f, sub_end, Vector3(cos(sub_a), 0.22, sin(sub_a)).normalized(),
				cw * 0.84, ch * 0.82, 2, 0.40, drp, c_root * 0.95, c_tip,
				3, bri * 3 + 2, stem_top, 97 + bri * 19, arch_d
			)

			# High cloud-epiphyte `leaf_drape` beard-moss curtains above 3.4 m (`0` encroachment on 2.20 m browse gallery!)
			if stage_idx >= 3 and (bri % 3 == 1) and b_mid.y >= 3.8:
				has_drape = true
				WrSharedFlora._add_hanging_curtain(
					st_d, b_mid, 1.05 * sc, minf(1.35 * sc, b_mid.y - 2.55),
					Color(0.52, 0.72, 0.48), Color(0.66, 0.84, 0.58), bri, ba2
				)

		# Dense 6-spray apical crown dome
		for ai2: int in range(6):
			var aa2 := float(ai2) * TAU / 6.0 + 0.2
			var ad2 := Vector3(cos(aa2) * 0.54, 0.84, sin(aa2) * 0.54).normalized()
			WrSharedFlora._add_atlas_spray(
				st_f, Vector3(0.0, h_tot * 0.89, 0.0), ad2,
				(1.55 if not is_small else 1.10) * sc, (1.50 if not is_small else 1.08) * sc,
				2, 0.38, 0.08, c_root, c_tip * 1.08, 3, ai2, stem_top, 211 + ai2, 0.14
			)

		var mt := st_w.commit()
		st_f.commit(mt)
		if mats.has("bark") and mt.get_surface_count() > 0:
			mt.surface_set_material(0, mats["bark"])
		if mats.has(leaf_key) and mt.get_surface_count() > 1:
			mt.surface_set_material(1, mats[leaf_key])
		if has_extra:
			st_x.generate_tangents()
			st_x.commit(mt)
			var x_mat_key := "amber_resin" if is_kauri else "nacre_plum"
			if mats.has(x_mat_key):
				mt.surface_set_material(mt.get_surface_count() - 1, mats[x_mat_key])
		if has_drape and mats.has("leaf_drape"):
			st_d.commit(mt)
			mt.surface_set_material(mt.get_surface_count() - 1, mats["leaf_drape"])
		return mt

	# 2. `radulathorn` (Glass-Collar Palm with biogenic opal spine whorls) & `misttreefern` (1K pinnate fronds!)
	if sp in ["radulathorn", "misttreefern"]:
		var is_thorn := (sp == "radulathorn")
		var h_p := (6.6 if is_thorn else 4.8) * sc
		var r_p := (0.20 if is_thorn else 0.16) * sc
		var st_pw := SurfaceTool.new()
		st_pw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_pf := SurfaceTool.new()
		st_pf.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_ps := SurfaceTool.new()
		st_ps.begin(Mesh.PRIMITIVE_TRIANGLES)

		var c_p := Color(0.50, 0.45, 0.38) if is_thorn else Color(0.38, 0.28, 0.22)
		var crown := Vector3(0.12 * sc, h_p, 0.04 * sc)
		OrganicLoft.append_tube_to_st(
			st_pw,
			[Vector3(0.0, -0.35, 0.0), Vector3(0.06 * sc, h_p * 0.48, 0.0), crown],
			[r_p * 1.28, r_p * 0.92, r_p * 0.72],
			[c_p * 0.85, c_p, c_p],
			10, 2
		)
		if is_thorn:
			var n_rings := 3 + mini(stage_idx, 3)
			for ri: int in range(n_rings):
				var yr := lerpf(0.35, minf(2.05, h_p * 0.72), float(ri) / float(maxi(1, n_rings - 1)))
				for si: int in range(8):
					var sa := float(si) / 8.0 * TAU + float(ri) * 0.39
					var sdir := Vector3(cos(sa), -0.18, sin(sa)).normalized()
					var p0 := Vector3(0.05 * sc * (yr / h_p), yr, 0.0) + Vector3(cos(sa), 0.0, sin(sa)) * (r_p * 0.85)
					OrganicLoft.append_tube_to_st(
						st_ps, [p0, p0 + sdir * (0.34 * sc)], [0.026 * sc, 0.004],
						[Color(0.82, 0.90, 0.94), Color(0.95, 0.98, 1.0)], 5, 1
					)
		var n_fr := 11 + stage_idx * 2
		var f_mat_key := "leaf_palm" if is_thorn else "leaf_fern"
		var f_grid := 1 if is_thorn else 3
		for fi: int in range(n_fr):
			var fa := float(fi) / float(n_fr) * TAU + float(fi % 2) * 0.12
			var tier_lift := 0.36 if (fi % 2 == 0) else 0.14
			var fl := (2.35 if is_thorn else 1.85) * sc
			var fw := (0.95 if is_thorn else 0.78) * sc
			WrSharedFlora._add_atlas_spray(
				st_pf, crown + Vector3(0.0, -0.06 * sc, 0.0),
				Vector3(cos(fa), tier_lift, sin(fa)).normalized(),
				fw, fl, 1, 0.0, 0.10 if (fi % 2 == 0) else 0.24,
				Color(0.30, 0.58, 0.28), Color(0.52, 0.82, 0.34),
				f_grid, fi, false, 301 + fi, 0.34
			)
		var mp := st_pw.commit()
		st_pf.commit(mp)
		if mats.has("bark") and mp.get_surface_count() > 0:
			mp.surface_set_material(0, mats["bark"])
		if mats.has(f_mat_key) and mp.get_surface_count() > 1:
			mp.surface_set_material(1, mats[f_mat_key])
		if is_thorn:
			st_ps.generate_tangents()
			st_ps.commit(mp)
			if mats.has("opaline") and mp.get_surface_count() > 2:
				mp.surface_set_material(2, mats["opaline"])
		return mp

	# 3. `velvetkelp_stub` (`kelpfront` ONLY): Radula-rasped 0.35..1.05 m Farside land-kelp holdfast stub!
	if sp == "velvetkelp_stub":
		var st_k := SurfaceTool.new()
		st_k.begin(Mesh.PRIMITIVE_TRIANGLES)
		var stub_h := clampf((0.42 + 0.14 * float(stage_idx)), 0.36, 1.02)
		var r_k := 0.11 + 0.025 * float(stage_idx)
		for hi: int in range(6):
			var ha := float(hi) / 6.0 * TAU + 0.25
			OrganicLoft.append_tube_to_st(
				st_k,
				[Vector3(0.0, 0.14, 0.0), Vector3(cos(ha) * r_k * 2.2, 0.04, sin(ha) * r_k * 2.2), Vector3(cos(ha) * r_k * 3.1, -0.14, sin(ha) * r_k * 3.1)],
				[r_k * 0.46, r_k * 0.30, r_k * 0.12],
				[Color(0.32, 0.28, 0.14), Color(0.28, 0.24, 0.12), Color(0.22, 0.19, 0.10)],
				7, 1
			)
		OrganicLoft.append_tube_to_st(
			st_k,
			[Vector3(0.0, -0.12, 0.0), Vector3(0.04, stub_h * 0.55, 0.02), Vector3(0.07, stub_h, -0.02)],
			[r_k * 1.15, r_k * 0.92, r_k * 0.84],
			[Color(0.34, 0.30, 0.14), Color(0.46, 0.42, 0.18), Color(0.64, 0.60, 0.30)],
			10, 2
		)
		for bi2: int in range(2 + mini(stage_idx, 2)):
			var ba3 := float(bi2) * 2.2 + 0.5
			OrganicLoft.append_blade_or_petal_to_st(
				st_k, Vector3(0.04, stub_h * 0.65, 0.0), Vector3(cos(ba3), 0.0, sin(ba3)),
				0.32, 0.12, 0.06, 0.10, Color(0.38, 0.40, 0.16), Color(0.54, 0.56, 0.22)
			)
		st_k.generate_tangents()
		var mk := st_k.commit()
		if mats.has("kelp") and mk.get_surface_count() > 0:
			mk.surface_set_material(0, mats["kelp"])
		return mk

	# 4. Paired `shroud_sister_cups` Cistern Sky-Pond (figure-8 twin bromeliad tanks welded to trunk forks!)
	if sp == "shroud_sister_cups":
		var st_cw := SurfaceTool.new()
		st_cw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_cl := SurfaceTool.new()
		st_cl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var cup_r := 0.42 * sc
		var cup_h := 0.36 * sc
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
					cup_r * 0.72, cup_r * 1.35, 1, 0.0, 0.16,
					Color(0.38, 0.62, 0.26), Color(0.76, 0.36, 0.24),
					1, 0, false, 401 + li, 0.32
				)
		var mc := st_cw.commit()
		st_cl.commit(mc)
		if mats.has("bark") and mc.get_surface_count() > 0:
			mc.surface_set_material(0, mats["bark"])
		if mats.has("leaf_strap") and mc.get_surface_count() > 1:
			mc.surface_set_material(1, mats["leaf_strap"])
		return mc

	# 5. `slimecup` (Mucus-Highway Shoulder Pitcher) & `spraycoral` (Emergent Terrestrial Coral Bush)
	if sp == "slimecup":
		var st_p := SurfaceTool.new()
		st_p.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_pl := SurfaceTool.new()
		st_pl.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_cups := 2 + mini(stage_idx, 3)
		for pi2: int in range(n_cups):
			var pa := float(pi2) * 2.2
			var ox := cos(pa) * 0.16 * sc
			var oz := sin(pa) * 0.16 * sc
			var ph := (0.48 + 0.08 * float(pi2 % 2)) * sc
			OrganicLoft.append_tube_to_st(
				st_p,
				[Vector3(ox, -0.06, oz), Vector3(ox * 1.3, ph * 0.45, oz * 1.3), Vector3(ox * 1.45, ph, oz * 1.45)],
				[0.05 * sc, 0.13 * sc, 0.11 * sc],
				[Color(0.24, 0.42, 0.24), Color(0.36, 0.56, 0.32), Color(0.62, 0.28, 0.48)],
				10, 2
			)
			WrSharedFlora._add_atlas_spray(
				st_pl, Vector3(ox, 0.02, oz), Vector3(cos(pa + 0.6), 0.35, sin(pa + 0.6)).normalized(),
				0.28 * sc, 0.42 * sc, 1, 0.0, 0.18,
				Color(0.32, 0.56, 0.28), Color(0.54, 0.36, 0.46), 1, 0, false, 501 + pi2, 0.26
			)
		st_p.generate_tangents()
		var msl := st_p.commit()
		st_pl.commit(msl)
		if mats.has("foliage") and msl.get_surface_count() > 0:
			msl.surface_set_material(0, mats["foliage"])
		if mats.has("leaf_strap") and msl.get_surface_count() > 1:
			msl.surface_set_material(1, mats["leaf_strap"])
		return msl

	if sp == "spraycoral":
		var st_sc := SurfaceTool.new()
		st_sc.begin(Mesh.PRIMITIVE_TRIANGLES)
		for ci3: int in range(6):
			var ca3 := float(ci3) / 6.0 * TAU + 0.25
			WrSharedFlora._add_atlas_spray(
				st_sc, Vector3(0.0, -0.04, 0.0), Vector3(cos(ca3) * 0.72, 0.68, sin(ca3) * 0.72).normalized(),
				0.54 * sc, 0.62 * sc, 2, 0.36, 0.08,
				Color(0.76, 0.64, 0.68), Color(0.94, 0.82, 0.86), 3, ci3, false, 601 + ci3, 0.14
			)
		var msc := st_sc.commit()
		if mats.has("leaf_coral") and msc.get_surface_count() > 0:
			msc.surface_set_material(0, mats["leaf_coral"])
		return msc

	# 6. Remaining Understorey Calciphiles, Briars, Ferns, Dark-Emerald Bryophytes, Crusts & Brackets
	if sp == "nacrebracket":
		var st_nb := SurfaceTool.new()
		st_nb.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_foliage_cluster_to_st(
			st_nb, Vector3(0.0, 0.04 * sc, 0.0), 0.36 * sc, 0.08 * sc,
			Color(0.64, 0.58, 0.54), Color(0.84, 0.80, 0.76), 77 + stage_idx, 4
		)
		st_nb.generate_tangents()
		var mnb := st_nb.commit()
		if mats.has("coquina") and mnb.get_surface_count() > 0:
			mnb.surface_set_material(0, mats["coquina"])
		return mnb

	var st_u := SurfaceTool.new()
	st_u.begin(Mesh.PRIMITIVE_TRIANGLES)
	var u_mat_key := "leaf_rosette"
	var u_grid := 3
	var u_stem_top := false

	if sp in ["mucusmoss", "scrapelichen", "murexwort"]:
		# Lush low botanical bryophyte / lichen / murexwort tufts (`0` pale cyan confetti blobs!)
		var c0 := Color(0.22, 0.48, 0.22)
		var c1 := Color(0.36, 0.66, 0.30)
		if sp == "murexwort":
			c0 = Color(0.44, 0.18, 0.46)
			c1 = Color(0.68, 0.30, 0.64)
		elif sp == "scrapelichen":
			c0 = Color(0.46, 0.54, 0.44)
			c1 = Color(0.66, 0.72, 0.60)
		for mi2: int in range(5):
			var ma := float(mi2) / 5.0 * TAU + 0.3
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(cos(ma) * 0.10 * sc, -0.03, sin(ma) * 0.10 * sc),
				Vector3(cos(ma) * 0.82, 0.58, sin(ma) * 0.82).normalized(),
				0.38 * sc, 0.34 * sc, 2, 0.40, 0.18, c0, c1, 3, mi2, false, 701 + mi2, 0.24
			)
	elif sp == "bitterfern":
		u_mat_key = "leaf_fern"
		var n_bf := 7 + stage_idx * 2
		for bfi: int in range(n_bf):
			var bfa := float(bfi) / float(n_bf) * TAU
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.04, 0.0), Vector3(cos(bfa) * 0.78, 0.62, sin(bfa) * 0.78).normalized(),
				0.48 * sc, 0.82 * sc, 1, 0.0, 0.18,
				Color(0.28, 0.56, 0.26), Color(0.48, 0.78, 0.34), 3, bfi, false, 741 + bfi, 0.30
			)
	elif sp == "opalthorn_briar":
		u_mat_key = "leaf_maple"
		for obi: int in range(6 + stage_idx):
			var oba := float(obi) * 2.399963
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, 0.08 * sc, 0.0), Vector3(cos(oba) * 0.74, 0.66, sin(oba) * 0.74).normalized(),
				0.64 * sc, 0.88 * sc, 2, 0.38, 0.16,
				Color(0.32, 0.58, 0.30), Color(0.52, 0.78, 0.38), 3, obi, false, 781 + obi, 0.22
			)
	elif sp in ["shellreed", "wracksamphire"]:
		u_mat_key = "leaf_horsetail"
		var r_h := (1.05 if sp == "shellreed" else 0.52) * sc
		for sri: int in range(6 + stage_idx):
			var sra := float(sri) / float(6 + stage_idx) * TAU
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.04, 0.0), Vector3(cos(sra) * 0.35, 0.94, sin(sra) * 0.35).normalized(),
				0.34 * sc, r_h, 2, 0.28, 0.08,
				Color(0.32, 0.58, 0.30), Color(0.54, 0.78, 0.40), 3, sri, false, 811 + sri, 0.14
			)
	elif sp in ["wineweed", "stormwrack"]:
		u_mat_key = "leaf_wineweed"
		u_stem_top = true
		var wc0 := Color(0.68, 0.22, 0.28) if sp == "wineweed" else Color(0.46, 0.40, 0.20)
		var wc1 := Color(0.92, 0.34, 0.38) if sp == "wineweed" else Color(0.64, 0.56, 0.28)
		for wwi: int in range(6):
			var wwa := float(wwi) / 6.0 * TAU
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.03, 0.0), Vector3(cos(wwa) * 0.86, 0.48, sin(wwa) * 0.86).normalized(),
				0.52 * sc, 0.68 * sc, 2, 0.36, 0.22, wc0, wc1, 3, wwi, u_stem_top, 841 + wwi, 0.28
			)
	else:
		# `conchorchid`, `shellginger`, `tufalily`: lush strap-leaf rosette + bright floral plume sprays!
		u_mat_key = "leaf_strap"
		u_grid = 1
		var fc1 := Color(0.88, 0.52, 0.76) if sp == "conchorchid" else (Color(0.92, 0.56, 0.58) if sp == "shellginger" else Color(0.94, 0.92, 0.80))
		for lsi: int in range(8):
			var lsa := float(lsi) / 8.0 * TAU
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, -0.03, 0.0), Vector3(cos(lsa) * 0.76, 0.64, sin(lsa) * 0.76).normalized(),
				0.34 * sc, 0.74 * sc, 1, 0.0, 0.18,
				Color(0.32, 0.60, 0.28), Color(0.48, 0.76, 0.34), u_grid, 0, false, 881 + lsi, 0.28
			)
		for fli: int in range(3):
			var fla := float(fli) * TAU / 3.0 + 0.4
			WrSharedFlora._add_atlas_spray(
				st_u, Vector3(0.0, 0.28 * sc, 0.0), Vector3(cos(fla) * 0.32, 0.94, sin(fla) * 0.32).normalized(),
				0.26 * sc, 0.48 * sc, 1, 0.0, 0.06,
				fc1 * 0.82, fc1, u_grid, 0, false, 911 + fli, 0.12
			)

	var mu := st_u.commit()
	if mats.has(u_mat_key) and mu.get_surface_count() > 0:
		mu.surface_set_material(0, mats[u_mat_key])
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
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "mc")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "mc", 7, {
				"nacretree": {"surface": 2, "min_stage": 2},
				"shroud_amber_kauri": {"surface": 2, "min_stage": 2},
			})
	return out


static func build_coquina_midden_node(
	m_rec: Dictionary,
	sampler: RefCounted,
	coquina_mat: Material,
	shell_mat: Material,
	crevice_mat: Material
) -> Node3D:
	## Builds a slope-grounded biogenic cemented Coquina Conch-Midden carbonate bank with 26 embedded 3D spiral fossil shells
	## and recessed `harpoonHollow` ambush crevices (`pH 7.8-8.35`, `0` undercut downslope edges!).
	var root_n := Node3D.new()
	root_n.name = "CoquinaMidden_" + str(m_rec.get("id", "bank"))
	var mx := float(m_rec.get("x", 0.0))
	var mz := float(m_rec.get("z", 0.0))
	var rx := float(m_rec.get("rx", 22.0))
	var rz := float(m_rec.get("rz", 16.0))
	var mh := float(m_rec.get("h", 4.0))
	var myaw := float(m_rec.get("yaw", 0.2))
	var cy := float(sampler.call("terrain_h", mx, mz)) if sampler != null else 0.0
	var ymin := _min_footprint_terrain_y(sampler, mx, mz, maxf(rx, rz) * 0.72)
	var slope_drop := clampf(cy - ymin, 0.0, 6.5)
	var total_h := mh + slope_drop + 0.65
	root_n.position = Vector3(mx, ymin - 0.65, mz)
	root_n.rotation.y = myaw

	# Main bevelled shell-cemented coquina mound extending below the lowest downhill perimeter toe!
	var mound_mi := MeshInstance3D.new()
	mound_mi.name = "CementedCoquinaBank"
	mound_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(rx * 0.72, total_h, rz * 0.72), 0.16, coquina_mat, int(abs(mx * 13.0 + mz * 7.0)) + 19, 22, 12)
	root_n.add_child(mound_mi)

	# 26 embedded fossilized giant conch shells (`98%` dextral, `2%` sinistral) along the upper crest
	var st_sh := SurfaceTool.new()
	st_sh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base_seed := int(abs(mx * 31.0 + mz * 17.0)) + 9200
	for si: int in range(26):
		var st_r := KRand.Stream.new(KRand.hash_ints(base_seed, [si, 401]))
		var ang := st_r.next() * TAU
		var rad_u := lerpf(0.24, 0.80, st_r.next())
		var lx := cos(ang) * rx * 0.64 * rad_u
		var lz := sin(ang) * rz * 0.64 * rad_u
		var ly := slope_drop + 0.55 + mh * (1.0 - rad_u * rad_u * 0.78) * 0.84
		var ch := KSnailPhys.chirality_of(base_seed + si * 37, 0x51A1)
		var b_xf := Basis(Vector3.UP, st_r.next() * TAU) * Basis(Vector3.RIGHT, lerpf(0.35, 1.25, st_r.next()))
		append_raup_shell_to_st(
			st_sh, Vector3(lx, ly, lz), b_xf, lerpf(0.62, 1.04, st_r.next()),
			int(ch["spiralSign"]), true, Color(0.78, 0.75, 0.68), Color(0.90, 0.87, 0.80), 3.1, 8, 8
		)
	st_sh.generate_tangents()
	var sh_mi := MeshInstance3D.new()
	sh_mi.name = "EmbeddedFossilConchShells"
	var sh_mesh := st_sh.commit()
	if sh_mesh.get_surface_count() > 0 and shell_mat != null:
		sh_mesh.surface_set_material(0, shell_mat)
	sh_mi.mesh = sh_mesh
	root_n.add_child(sh_mi)

	# Dark recessed `harpoonHollow` ambush pockets at the midden toe
	if bool(m_rec.get("harpoonHollow", false)) and crevice_mat != null:
		for hi: int in range(3):
			var ha := float(hi) * 2.1 + 0.4
			var c_mi := MeshInstance3D.new()
			c_mi.name = "HarpoonAmbushHollow_%d" % hi
			c_mi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(1.4, 0.95, 0.95), 0.12, crevice_mat, 71 + hi, 12, 8)
			c_mi.position = Vector3(cos(ha) * rx * 0.62, slope_drop * 0.55 + 0.35, sin(ha) * rz * 0.62)
			c_mi.rotation.y = -ha
			root_n.add_child(c_mi)

	return root_n
