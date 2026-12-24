extends RefCounted
## ANCIENT'S VALLEY 14-SPECIES x 5-STAGE (`seedling..veteran`) FERAL BOTANICAL PUNCH-UP,
## `stilled.hold` CONCENTRIC ECOLOGICAL CLOCK, NON-EUCLIDEAN HOUSE, PHYSICS ANOMALIES (`KHazard`),
## RIGGED ANCIENT KEEPERS, EXTRAPLANAR HUNTERS & YUSAR/CARCOSA/HENGE SALVAGE CORDONS
## (`godot/ancientsvalley/av_flora_and_anomalies.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KHazard := preload("res://krator/hazard/khazard.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const AvLodMetropolis := preload("res://ancientsvalley/av_lod_metropolis.gd")

const ALL_SPECIES: Array[String] = [
	# Guild A — Perched Rooftop, Penthouse & Viaduct Trees (4)
	"av_rooftop_banyan",
	"av_ledge_strangler",
	"av_viaduct_paperbark",
	"av_terrace_orchard_fig",
	# Guild B — 3D Rebar-Climbing Lianas, Facade Creepers & Geodesic Dome Vine Blankets (3)
	"av_rebar_liana",
	"av_facade_creeper_3d",
	"av_dome_vine_blanket",
	# Guild C — Lowland Rainforest, Escaped Crops, Anomaly-Bleached & Stilled-Clock Guild (7)
	"av_emergent_rainforest",
	"av_buttress_hypertree",
	"av_bluegum_shelf",
	"av_escaped_crop",
	"av_rad_glass_snag",
	"av_foul_slag_fern",
	"av_plaza_ginkgo",
]

const FERAL_SPECIES: Array[String] = [
	"av_rooftop_banyan", "av_ledge_strangler", "av_viaduct_paperbark", "av_terrace_orchard_fig",
	"av_rebar_liana", "av_facade_creeper_3d", "av_dome_vine_blanket",
	"av_emergent_rainforest", "av_buttress_hypertree", "av_bluegum_shelf",
	"av_escaped_crop", "av_rad_glass_snag", "av_foul_slag_fern",
]

const STAGE_SCALES: Array[float] = [0.20, 0.38, 0.62, 0.88, 1.15]

const YARDS_ACID_POOLS: Array[Vector3] = [
	Vector3(-145.0, 88.0, 26.0),
	Vector3(190.0, 104.0, 28.0),
	Vector3(-360.0, 96.0, 24.0),
	Vector3(390.0, -185.0, 25.0),
	Vector3(-45.0, -198.0, 22.0),
]


static func kanom_rate_at(station_id: String, x: float, z: float) -> float:
	if station_id != "stilled":
		return 1.0
	var r := Vector2(x, z).distance_to(AvLodMetropolis.STILLED_CORE)
	if r <= AvLodMetropolis.STILLED_CORE_R:
		return 0.0
	return clampf((r - AvLodMetropolis.STILLED_CORE_R) / 980.0, 0.02, 1.0)


static func build_all_flora_prototypes(mats: Dictionary, dims_map: Dictionary = {}, allow_lplant: bool = true) -> Dictionary:
	var pod_d: Vector3 = dims_map.get("pod", Vector3(16.5, 11.5, 16.5))
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(_build_species_stage_mesh(sp, st_i, mats, pod_d))
		out[sp] = stages
	out["far_canopy_crown"] = _build_far_canopy_crown_mesh(mats.get("leaf_rainforest", null))
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "av")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", out, lp_spec, "av", 7)
	return out


static func _build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary, pod_dims: Vector3 = Vector3(16.5, 11.5, 16.5)) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. Geodesic Hex-Dome Vine Blanket (`av_dome_vine_blanket` — lifted `+0.48 m` proud OUTSIDE `terraces` hex pods!)
	#    Stages 0..4 climb progressively higher up the OUTSIDE of the fixed `(pod_r, pod_h)` dome envelope (`35% -> 100%`)!
	if sp == "av_dome_vine_blanket":
		var st_w := SurfaceTool.new(); st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_f := SurfaceTool.new(); st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var dome_r := maxf(pod_dims.x, pod_dims.z) * 0.88 + 0.52
		var dome_h := pod_dims.y * 0.88 - 0.65 + 0.48
		var climb_top := lerpf(0.38, 1.0, float(stage_idx) / 4.0)
		var n_ribs := 8 + stage_idx * 3
		for ri: int in range(n_ribs):
			var a := float(ri) / float(n_ribs) * TAU + float(stage_idx) * 0.13
			var dir := Vector3(cos(a), 0.0, sin(a))
			var pts_rib: Array[Vector3] = []
			var rad_rib: Array[float] = []
			var col_rib: Array[Color] = []
			for k_s: int in range(5):
				var u := (float(k_s) / 4.0) * climb_top
				var r_here := dome_r * cos(u * PI * 0.46)
				var y_here := 0.25 + dome_h * sin(u * PI * 0.50)
				var tang := Vector3(-sin(a), 0.0, cos(a)) * (sin(u * 7.0 + float(ri)) * 0.55)
				pts_rib.append(dir * r_here + Vector3(0.0, y_here, 0.0) + tang)
				rad_rib.append(lerpf(0.22, 0.08, float(k_s) / 4.0))
				col_rib.append(Color(0.28, 0.23, 0.17).lerp(Color(0.24, 0.38, 0.19), float(k_s) / 4.0))
			OrganicLoft.append_tube_to_st(st_w, pts_rib, rad_rib, col_rib, 6, 1)
			var n_pads := 3 + stage_idx * 2
			for pi: int in range(n_pads):
				var u_p := (float(pi + 0.5) / float(n_pads)) * climb_top
				var r_p := (dome_r + 0.22) * cos(u_p * PI * 0.46)
				var y_p := 0.35 + (dome_h + 0.22) * sin(u_p * PI * 0.50)
				var lp := dir * r_p + Vector3(0.0, y_p, 0.0)
				_append_leaf_rosette(st_f, lp, 6, 1.85 + 0.45 * sin(float(ri + pi)), Color(0.14, 0.38, 0.15), Color(0.28, 0.54, 0.20), false)
		st_w.generate_tangents(); st_f.generate_tangents()
		var md := st_w.commit()
		if mats.has("bark_strangler") and md.get_surface_count() > 0:
			md.surface_set_material(0, mats["bark_strangler"])
		var s1 := md.get_surface_count(); st_f.commit(md)
		if mats.has("leaf_creeper") and md.get_surface_count() > s1:
			md.surface_set_material(s1, mats["leaf_creeper"])
		return md

	# 2. 3D Facade Creeper & Rebar-Climbing Liana (`av_facade_creeper_3d`, `av_rebar_liana`)
	if sp in ["av_facade_creeper_3d", "av_rebar_liana"]:
		var is_fac := (sp == "av_facade_creeper_3d")
		var st_w := SurfaceTool.new(); st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_f := SurfaceTool.new(); st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var v_h := (12.5 if is_fac else 7.8) * sc
		var n_stems := 3 + mini(stage_idx, 3)
		for si: int in range(n_stems):
			var x_off := (float(si) - float(n_stems - 1) * 0.5) * 0.95 * sc
			var pts: Array[Vector3] = [
				Vector3(x_off, -0.25, 0.0),
				Vector3(x_off + sin(float(si) * 1.7) * 0.45 * sc, v_h * 0.35, 0.14 * sc),
				Vector3(x_off - cos(float(si) * 2.1) * 0.52 * sc, v_h * 0.72, 0.20 * sc),
				Vector3(x_off * 0.6, v_h, 0.12 * sc),
			]
			OrganicLoft.append_tube_to_st(
				st_w, pts, [0.10 * sc, 0.08 * sc, 0.06 * sc, 0.035 * sc],
				[Color(0.32, 0.25, 0.18), Color(0.36, 0.29, 0.20), Color(0.30, 0.34, 0.20), Color(0.28, 0.40, 0.20)], 6, 2
			)
			var n_cl := 4 + stage_idx * 2
			for ci: int in range(n_cl):
				var t := float(ci + 1) / float(n_cl + 1)
				var cp := pts[0].lerp(pts[3], t) + Vector3(sin(t * 9.0 + float(si)) * 0.32 * sc, 0.0, 0.18 * sc)
				OrganicLoft.append_blade_or_petal_to_st(
					st_f, cp, Vector3(sin(float(ci + si) * 1.4) * 0.65, 0.25, 0.75).normalized(),
					0.92 * sc, 0.34 * sc, 0.18 * sc, 0.22 * sc,
					Color(0.15, 0.36, 0.16), Color(0.30, 0.52, 0.22)
				)
		st_w.generate_tangents(); st_f.generate_tangents()
		var mv := st_w.commit()
		if mats.has("bark_strangler") and mv.get_surface_count() > 0:
			mv.surface_set_material(0, mats["bark_strangler"])
		var sv1 := mv.get_surface_count(); st_f.commit(mv)
		if mats.has("leaf_creeper") and mv.get_surface_count() > sv1:
			mv.surface_set_material(sv1, mats["leaf_creeper"])
		return mv

	# 3. Escaped Soleri Crops & Foul Slag Ferns (`av_escaped_crop`, `av_foul_slag_fern`)
	if sp in ["av_escaped_crop", "av_foul_slag_fern"]:
		var is_foul := (sp == "av_foul_slag_fern")
		var st_f := SurfaceTool.new(); st_f.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_bl := 6 + stage_idx * 2
		var bl_len := (1.15 if is_foul else 2.25) * sc
		var c_in := Color(0.28, 0.26, 0.13) if is_foul else Color(0.18, 0.42, 0.17)
		var c_out := Color(0.46, 0.36, 0.16) if is_foul else Color(0.34, 0.58, 0.22)
		for bi: int in range(n_bl):
			var ba := float(bi) / float(n_bl) * TAU + float(stage_idx) * 0.25
			var fdir := Vector3(cos(ba), 0.0, sin(ba))
			OrganicLoft.append_blade_or_petal_to_st(
				st_f, Vector3(0.0, -0.08, 0.0), fdir, bl_len, (0.28 if is_foul else 0.48) * sc,
				bl_len * 0.46, bl_len * 0.28, c_in, c_out
			)
		st_f.generate_tangents()
		var mc := st_f.commit()
		var m_key := "leaf_fern" if is_foul else "leaf_rainforest"
		if mats.has(m_key) and mc.get_surface_count() > 0:
			mc.surface_set_material(0, mats[m_key])
		return mc

	# 4. Radiation / Melt-Glass Bleached Snag (`av_rad_glass_snag` — bone-white/charred deadwood, 0 foliage!)
	if sp == "av_rad_glass_snag":
		var st_s := SurfaceTool.new(); st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
		var h_s := 11.5 * sc
		var r_s := 0.42 * sc
		OrganicLoft.append_tube_to_st(
			st_s,
			[Vector3(0.0, -0.45, 0.0), Vector3(0.24 * sc, h_s * 0.45, -0.14 * sc), Vector3(-0.32 * sc, h_s, 0.22 * sc)],
			[r_s * 1.4, r_s * 0.85, r_s * 0.18],
			[Color(0.24, 0.23, 0.22), Color(0.58, 0.56, 0.53), Color(0.76, 0.74, 0.70)], 10, 2
		)
		for bi: int in range(2 + mini(stage_idx, 3)):
			var ba := float(bi) * 2.25 + 0.4
			var yb := h_s * lerpf(0.45, 0.86, float(bi) / 4.0)
			OrganicLoft.append_tube_to_st(
				st_s,
				[Vector3(0.0, yb, 0.0), Vector3(cos(ba) * 2.1 * sc, yb + 1.4 * sc, sin(ba) * 2.1 * sc)],
				[r_s * 0.42, r_s * 0.08],
				[Color(0.52, 0.50, 0.48), Color(0.74, 0.72, 0.68)], 7, 1
			)
		st_s.generate_tangents()
		var ms := st_s.commit()
		if mats.has("bark_ghostwood") and ms.get_surface_count() > 0:
			ms.surface_set_material(0, mats["bark_ghostwood"])
		return ms

	# 5. Trees: Perched Rooftop Banyans/Stranglers/Paperbarks, Buttress Hypertrees, Bluegums, Orchard Figs & Stilled Core Ginkgos!
	var st_tw := SurfaceTool.new(); st_tw.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_tl := SurfaceTool.new(); st_tl.begin(Mesh.PRIMITIVE_TRIANGLES)

	var is_perched := sp in ["av_rooftop_banyan", "av_ledge_strangler", "av_viaduct_paperbark"]
	var is_giant := sp in ["av_emergent_rainforest", "av_buttress_hypertree", "av_bluegum_shelf"]
	var is_ginkgo := (sp == "av_plaza_ginkgo")

	var h_t := (26.0 if sp == "av_buttress_hypertree" else (21.5 if is_giant else (9.5 if is_ginkgo else 11.2))) * sc
	var r_t := (0.95 if sp == "av_buttress_hypertree" else (0.62 if is_giant else 0.36)) * sc
	var c_bk := Color(0.46, 0.42, 0.36)
	var bark_key := "bark_strangler"
	var leaf_key := "leaf_rainforest"
	var c_leaf_in := Color(0.13, 0.32, 0.15)
	var c_leaf_out := Color(0.26, 0.48, 0.22)

	if sp == "av_viaduct_paperbark":
		bark_key = "bark_paperbark"
		c_bk = Color(0.72, 0.69, 0.63)
		c_leaf_out = Color(0.32, 0.48, 0.28)
	elif sp == "av_bluegum_shelf":
		bark_key = "bark_bluegum"
		c_bk = Color(0.62, 0.65, 0.67)
		c_leaf_in = Color(0.14, 0.30, 0.26)
		c_leaf_out = Color(0.26, 0.46, 0.40)
	elif is_ginkgo:
		bark_key = "bark_paperbark"
		leaf_key = "leaf_ginkgo"
		c_leaf_in = Color(0.42, 0.48, 0.16)
		c_leaf_out = Color(0.76, 0.66, 0.20)
		# Carved Ancient stone planter kerb around manicured Stilled Core plaza ginkgos!
		AvLodMetropolis._append_frustum_oct(st_tw, -0.15, 0.52, 1.45, 1.38, 8)

	var lean_x := (0.85 * sc) if is_perched else (0.22 * sc)
	var top_p := Vector3(lean_x, h_t * 0.88, 0.18 * sc)
	OrganicLoft.append_tube_to_st(
		st_tw,
		[Vector3(0.0, -0.45, 0.0), Vector3(lean_x * 0.32, h_t * 0.36, 0.0), Vector3(lean_x * 0.72, h_t * 0.66, 0.10 * sc), top_p],
		[r_t * 1.42, r_t * 0.92, r_t * 0.60, r_t * 0.26],
		[c_bk * 0.84, c_bk, c_bk, c_bk * 1.04], 10, 2
	)

	# 3D Grasping Root Talons (for rooftop/perched trees) OR Flanged Rainforest Buttress Roots (for hypertrees)!
	if is_perched and stage_idx >= 1:
		var n_talons := 3 + mini(stage_idx, 3)
		for ti: int in range(n_talons):
			var ta := float(ti) / float(n_talons) * TAU + 0.35
			var reach := (1.15 + 0.35 * float(stage_idx)) * sc
			var drop := -minf(1.35 * sc, 0.95)
			OrganicLoft.append_tube_to_st(
				st_tw,
				[
					Vector3(0.0, h_t * 0.14, 0.0),
					Vector3(cos(ta) * reach * 0.65, 0.08, sin(ta) * reach * 0.65),
					Vector3(cos(ta) * reach, drop, sin(ta) * reach),
				],
				[r_t * 0.45, r_t * 0.24, r_t * 0.08],
				[c_bk, c_bk * 0.9, c_bk * 0.78], 6, 2
			)
	elif sp in ["av_buttress_hypertree", "av_emergent_rainforest"] and stage_idx >= 2:
		for bi_r: int in range(5):
			var ra := float(bi_r) / 5.0 * TAU + 0.2
			var rr := r_t * 3.1
			OrganicLoft.append_tube_to_st(
				st_tw,
				[Vector3(0.0, h_t * 0.22, 0.0), Vector3(cos(ra) * rr * 0.55, h_t * 0.08, sin(ra) * rr * 0.55), Vector3(cos(ra) * rr, -0.55, sin(ra) * rr)],
				[r_t * 0.38, r_t * 0.32, r_t * 0.16],
				[c_bk, c_bk * 0.88, c_bk * 0.75], 6, 2
			)

	# Primary scaffold boughs, sub-twigs & lush multi-tier 3D volumetric leaf sub-crowns (`0` twiggy sticks or flat crosses!)
	var n_boughs := 5 + stage_idx
	var crown_r := (7.6 if is_giant else (3.8 if is_ginkgo else 5.2)) * sc
	for bi: int in range(n_boughs):
		var ba := float(bi) * 2.39996
		var yb := h_t * lerpf(0.48, 0.88, float(bi) / float(maxi(1, n_boughs - 1)))
		var br_len := crown_r * lerpf(1.08, 0.68, float(bi) / float(maxi(1, n_boughs)))
		var p_start := Vector3(lean_x * (yb / h_t), yb, 0.0)
		var p_end := p_start + Vector3(cos(ba) * br_len, br_len * 0.24, sin(ba) * br_len)
		OrganicLoft.append_tube_to_st(
			st_tw, [p_start, (p_start + p_end) * 0.5 + Vector3(0.0, 0.28 * sc, 0.0), p_end],
			[r_t * 0.38, r_t * 0.22, r_t * 0.09], [c_bk, c_bk, c_bk * 0.92], 6, 1
		)
		_append_leaf_rosette(st_tl, p_end, 8, (3.25 if is_giant else 2.25) * sc, c_leaf_in, c_leaf_out, true)
		if stage_idx >= 1:
			var p_mid := p_start.lerp(p_end, 0.54) + Vector3(0.0, 0.55 * sc, 0.0)
			_append_leaf_rosette(st_tl, p_mid, 7, (2.65 if is_giant else 1.85) * sc, c_leaf_in, c_leaf_out, true)
		# Hanging aerial roots on mature/veteran banyans & hypertrees
		if (sp in ["av_rooftop_banyan", "av_ledge_strangler", "av_buttress_hypertree"]) and stage_idx >= 3 and (bi % 2 == 0):
			var drop_l := minf(yb - 0.5, 4.4 * sc)
			if drop_l > 1.0:
				OrganicLoft.append_tube_to_st(
					st_tw, [p_end, p_end - Vector3(0.0, drop_l, 0.0)],
					[0.05 * sc, 0.024 * sc], [c_bk * 0.85, Color(0.28, 0.34, 0.22)], 4, 1
				)
	_append_leaf_rosette(st_tl, top_p + Vector3(0.0, 0.55 * sc, 0.0), 10, (3.85 if is_giant else 2.65) * sc, c_leaf_in, c_leaf_out, true)

	st_tw.generate_tangents(); st_tl.generate_tangents()
	var mt := st_tw.commit()
	if mats.has(bark_key) and mt.get_surface_count() > 0:
		mt.surface_set_material(0, mats[bark_key])
	var st_idx := mt.get_surface_count(); st_tl.commit(mt)
	if mats.has(leaf_key) and mt.get_surface_count() > st_idx:
		mt.surface_set_material(st_idx, mats[leaf_key])
	return mt


static func _append_leaf_rosette(
	st: SurfaceTool,
	center: Vector3,
	n_blades: int,
	blade_len: float,
	col_in: Color,
	col_out: Color,
	add_core_clump: bool = false
) -> void:
	if add_core_clump and blade_len >= 0.45:
		OrganicLoft._append_organic_spheroid(
			st, center + Vector3(0.0, blade_len * 0.08, 0.0),
			blade_len * 0.72, blade_len * 0.36,
			col_in, col_out, 9, 5, int(absf(center.x * 13.0 + center.y * 29.0 + center.z * 17.0)) + 101
		)
	for i: int in range(n_blades):
		var a := float(i) / float(n_blades) * TAU + center.y * 0.37
		var pitch := 0.22 * sin(float(i) * 1.9) - 0.08
		var dir := Vector3(cos(a), pitch, sin(a)).normalized()
		OrganicLoft.append_blade_or_petal_to_st(
			st, center, dir, blade_len, blade_len * 0.56,
			blade_len * 0.28, blade_len * 0.26, col_in, col_out
		)


static func _build_far_canopy_crown_mesh(leaf_mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	AvLodMetropolis._append_frustum_oct(st, 0.0, 14.0, 11.5, 4.2, 7)
	var m := st.commit()
	if leaf_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, leaf_mat)
	return m


static func populate_station_flora(
	root: Node3D,
	station_id: String,
	sampler: RefCounted,
	flora_protos: Dictionary,
	rooftop_perches: Array[Dictionary],
	facade_anchors: Array[Dictionary],
	hex_pod_centers: Array[Vector3],
	placed_records: Array[Dictionary]
) -> Dictionary:
	var fl_root := Node3D.new()
	fl_root.name = "AvFiveStageFeralFlora"
	root.add_child(fl_root)

	var buckets: Dictionary = {} # "sp|stage" -> Array[Transform3D]
	var stage_counts: Array[int] = [0, 0, 0, 0, 0]
	var species_seen: Dictionary = {}

	var add_inst := func(sp: String, stg: int, pos: Vector3, yaw: float, sc_j: float) -> void:
		var c_stg := clampi(stg, 0, 4)
		var bkey := "%s|%d" % [sp, c_stg]
		if not buckets.has(bkey):
			buckets[bkey] = []
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc_j), pos)
		(buckets[bkey] as Array).append(xf)
		stage_counts[c_stg] += 1
		species_seen[sp] = int(species_seen.get(sp, 0)) + 1
		placed_records.append({
			"species": sp,
			"stage": c_stg,
			"pos": pos,
			"is_feral": sp in FERAL_SPECIES,
		})

	# 1. Geodesic Hex-Dome Vine Blankets (`+0.35 m` proud of `terraces` hex pods!)
	if station_id == "terraces":
		for hi: int in range(hex_pod_centers.size()):
			var hp := hex_pod_centers[hi]
			var stg_d := 2 + (hi % 3)
			add_inst.call("av_dome_vine_blanket", stg_d, hp, float(hi) * 0.77, 1.0)

	# 2. Perched Rooftop / Viaduct Trees (`5-ray` verified flat slabs, `0` inside Stilled Held Core!)
	var perched_pool: Array[String] = ["av_rooftop_banyan", "av_ledge_strangler", "av_viaduct_paperbark"]
	for pi: int in range(rooftop_perches.size()):
		var pr: Dictionary = rooftop_perches[pi]
		var p_pos: Vector3 = pr["pos"]
		if station_id == "stilled" and Vector2(p_pos.x, p_pos.z).distance_to(AvLodMetropolis.STILLED_CORE) <= AvLodMetropolis.STILLED_CORE_R + 6.0:
			continue
		var wk := float(pr.get("weather_k", 0.6))
		var stg_p := clampi(int(floor(wk * 5.0)), 0, 4)
		if station_id == "stilled":
			stg_p = _stilled_stage_for_dist(Vector2(p_pos.x, p_pos.z).distance_to(AvLodMetropolis.STILLED_CORE), pi)
		var sp_p := perched_pool[pi % perched_pool.size()]
		add_inst.call(sp_p, stg_p, p_pos, float(pr.get("seed", 0.0)), lerpf(0.85, 1.12, AvLodMetropolis.hash2(pi, 3, 7101)))

	# 3. `+0.35 m` 3D Facade Creepers & Rebar-Climbing Lianas (`0` inside Stilled Held Core!)
	for fi: int in range(facade_anchors.size()):
		var fa: Dictionary = facade_anchors[fi]
		var f_pos: Vector3 = fa["pos"]
		if station_id == "stilled" and Vector2(f_pos.x, f_pos.z).distance_to(AvLodMetropolis.STILLED_CORE) <= AvLodMetropolis.STILLED_CORE_R + 6.0:
			continue
		var stg_f := (fi % 5)
		if station_id == "stilled":
			stg_f = _stilled_stage_for_dist(Vector2(f_pos.x, f_pos.z).distance_to(AvLodMetropolis.STILLED_CORE), fi)
		var sp_f := "av_facade_creeper_3d" if (fi % 2 == 0) else "av_rebar_liana"
		add_inst.call(sp_f, stg_f, f_pos, float(fa["yaw"]), 0.95)

	# 4. Manicured Frozen Ancient Plaza Planters INSIDE Stilled Held Core (`av_plaza_ginkgo` ONLY!)
	if station_id == "stilled":
		for gi: int in range(18):
			var ga := float(gi) / 18.0 * TAU
			var gr := 58.0 + float(gi % 3) * 48.0
			var gx := AvLodMetropolis.STILLED_CORE.x + cos(ga) * gr
			var gz := AvLodMetropolis.STILLED_CORE.y + sin(ga) * gr
			var gy := float(sampler.call("terrain_h", gx, gz))
			add_inst.call("av_plaza_ginkgo", 3, Vector3(gx, gy, gz), ga, 1.0)

	# 5. Ground Rainforest, Escaped Soleri Crops, Dead-Lobe Snags & Yards Slag Ferns across `±1,080 m`
	var step_m := 24.0 if station_id == "terraces" else 28.0
	var n_grid := int(floor(1060.0 / step_m))
	for ix: int in range(-n_grid, n_grid + 1):
		for iz: int in range(-n_grid, n_grid + 1):
			var h0 := AvLodMetropolis.hash2(ix * 29 + 7, iz * 43 + 13, 7301)
			if h0 < 0.44:
				continue
			var x := float(ix) * step_m + (AvLodMetropolis.hash2(ix, iz, 7307) - 0.5) * (step_m * 0.76)
			var z := float(iz) * step_m + (AvLodMetropolis.hash2(ix, iz, 7313) - 0.5) * (step_m * 0.76)
			var ty := float(sampler.call("terrain_h", x, z))
			var wy := float(sampler.call("water_h", x, z))
			if wy > ty - 0.25:
				continue

			var sp_g := "av_emergent_rainforest"
			var stg_g := int(floor(AvLodMetropolis.hash2(ix, iz, 7321) * 5.0)) % 5

			if station_id == "stilled":
				var r_c := Vector2(x, z).distance_to(AvLodMetropolis.STILLED_CORE)
				# STRICT INVARIANT: 0 feral plants inside Stilled Held Core (`r <= 220 m`)!
				if r_c <= AvLodMetropolis.STILLED_CORE_R + 4.0:
					continue
				stg_g = _stilled_stage_for_dist(r_c, ix * 31 + iz)
				if r_c > 1950.0 and h0 > 0.72:
					sp_g = "av_rad_glass_snag"
				else:
					var pool_s: Array[String] = ["av_emergent_rainforest", "av_buttress_hypertree", "av_bluegum_shelf", "av_rebar_liana"]
					sp_g = pool_s[absi(ix * 7 + iz * 11) % pool_s.size()]
			elif station_id == "overlook":
				var dl_d := Vector2((x - 540.0) / 285.0, (z + 140.0) / 190.0).length()
				if dl_d < 0.45:
					continue
				elif dl_d < 1.12:
					sp_g = "av_rad_glass_snag"
				else:
					var pool_o: Array[String] = [
						"av_emergent_rainforest", "av_buttress_hypertree", "av_bluegum_shelf",
						"av_terrace_orchard_fig", "av_escaped_crop",
					]
					sp_g = pool_o[absi(ix * 13 + iz * 5) % pool_o.size()]
			elif station_id == "yards":
				# Sparse, stunted foul-tolerant slag ferns & peripheral pioneers avoiding active rail tracks & acid pools!
				if absf(z + 75.0) < 62.0 and absf(x) < 620.0:
					continue
				var in_pool := false
				for ap: Vector3 in YARDS_ACID_POOLS:
					if Vector2(x - ap.x, z - ap.y).length() < ap.z + 4.0:
						in_pool = true
						break
				if in_pool:
					continue
				if absf(z + 30.0) < 340.0:
					if h0 < 0.74:
						continue
					sp_g = "av_foul_slag_fern" if (absi(ix + iz) % 3 != 0) else "av_rad_glass_snag"
					stg_g = mini(stg_g, 2) # Stunted `seedling..juvenile` in foul industrial zone!
				else:
					sp_g = "av_bluegum_shelf" if (ix % 2 == 0) else "av_emergent_rainforest"
			else:
				# `terraces`: Soleri escaped crops, feral orchard figs & upslope bluegums (keep Civic Hub plaza `(0,-36)` open!)
				if Vector2(x, z + 36.0).length() < 72.0:
					continue
				var pool_t: Array[String] = ["av_escaped_crop", "av_escaped_crop", "av_terrace_orchard_fig", "av_bluegum_shelf", "av_emergent_rainforest"]
				sp_g = pool_t[absi(ix * 9 + iz * 17) % pool_t.size()]

			add_inst.call(sp_g, stg_g, Vector3(x, ty - 0.12, z), AvLodMetropolis.hash2(ix, iz, 7331) * TAU, lerpf(0.88, 1.14, AvLodMetropolis.hash2(ix, iz, 7333)))

	# Emit flora MultiMeshInstance3Ds with distance culling & near-only tree shadows!
	for bkey: String in buckets.keys():
		var parts := bkey.split("|")
		var sp_nm := parts[0]
		var stg_i := int(parts[1])
		var stages_arr: Array = flora_protos.get(sp_nm, [])
		if stg_i >= stages_arr.size():
			continue
		var mesh := stages_arr[stg_i] as Mesh
		var xfs: Array = buckets[bkey]
		if mesh == null or xfs.is_empty():
			continue
		var typed_xfs: Array[Transform3D] = []
		for x_v: Variant in xfs:
			typed_xfs.append(x_v as Transform3D)
		var is_small := sp_nm in ["av_escaped_crop", "av_foul_slag_fern", "av_rebar_liana", "av_facade_creeper_3d"]
		var vis_end := 520.0 if is_small else 1160.0
		var mmi := AvLodMetropolis._spawn_simple_multimesh(fl_root, "Flora_%s_S%d" % [sp_nm, stg_i], mesh, typed_xfs, 0.0, vis_end)
		if mmi != null:
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 6. `AV_FAR_CANOPY` (`1,080 .. 3,340 m` distant forest crown MultiMesh, `SHADOW_CASTING_SETTING_OFF`)
	var far_xfs: Array[Transform3D] = []
	for fx_i: int in range(-26, 27):
		for fz_i: int in range(-26, 27):
			var fx := float(fx_i) * 124.0 + (AvLodMetropolis.hash2(fx_i, fz_i, 7501) - 0.5) * 48.0
			var fz := float(fz_i) * 124.0 + (AvLodMetropolis.hash2(fx_i, fz_i, 7507) - 0.5) * 48.0
			var fd := Vector2(fx, fz).length()
			if fd < 1040.0 or fd > 3320.0:
				continue
			if station_id == "stilled" and Vector2(fx, fz).distance_to(AvLodMetropolis.STILLED_CORE) < 760.0:
				continue
			if AvLodMetropolis.hash2(fx_i, fz_i, 7517) < 0.42:
				continue
			var fy := float(sampler.call("terrain_h", fx, fz))
			var fwy := float(sampler.call("water_h", fx, fz))
			if fwy > fy - 0.3:
				continue
			var fsc := lerpf(0.85, 1.45, AvLodMetropolis.hash2(fx_i, fz_i, 7523))
			far_xfs.append(Transform3D(Basis.from_scale(Vector3(fsc, fsc, fsc)), Vector3(fx, fy - 0.5, fz)))
	var far_crown := flora_protos.get("far_canopy_crown", null) as Mesh
	if far_crown != null and not far_xfs.is_empty():
		var mmi_fc := AvLodMetropolis._spawn_simple_multimesh(fl_root, "AV_FarCanopy_1080_3340m", far_crown, far_xfs, 1060.0, 3360.0)
		if mmi_fc != null:
			mmi_fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	return {
		"species_count": species_seen.size(),
		"stage_counts": stage_counts,
		"total_flora": placed_records.size(),
		"far_canopy": far_xfs.size(),
	}


static func _stilled_stage_for_dist(r_core: float, salt: int) -> int:
	# Deterministic concentric ecological clock outward from `STILLED_CORE` (`r_core > 220 m`):
	#   `220..650 m`:   stages `0..1` (`seedling` / `sapling`)
	#   `650..1350 m`:  stages `1..2` (`sapling` / `juvenile`)
	#   `1350..2050 m`: stages `2..3` (`juvenile` / `mature`)
	#   `> 2050 m`:     stages `3..4` (`mature` / `veteran` 45 m hypertrees!)
	var j := 1 if (AvLodMetropolis.hash2(salt, 19, 7411) > 0.52) else 0
	if r_core < 650.0:
		return 0 + j
	if r_core < 1350.0:
		return 1 + j
	if r_core < 2050.0:
		return 2 + j
	return 3 + j


static func build_anomalies_keepers_and_cordons(
	root: Node3D,
	station_id: String,
	sampler: RefCounted,
	keeper_protos: Dictionary,
	xp_protos: Dictionary,
	yusar_protos: Dictionary,
	trade_loader: Callable,
	mats: Dictionary,
	hazard_world: Variant,
	hazard_ids: Array[String],
	patrol_agents: Array[Dictionary]
) -> Dictionary:
	var an_root := Node3D.new()
	an_root.name = "AvAnomaliesKeepersAndCordons"
	root.add_child(an_root)

	var hz_set: Variant = hazard_world.get("hazards") if hazard_world != null else null
	var can_hz: bool = (hz_set != null and hz_set.has_method("add"))
	var hz_start := hazard_ids.size()
	var keeper_n := 0
	var xp_n := 0
	var trade_n := 0
	var cordon_n := 0

	var conc_mat: Material = mats.get("ancient_concrete", null)
	var steel_mat: Material = mats.get("rusted_steel", null)
	var dark_mat: Material = mats.get("dark_machinery", null)

	var add_hz := func(hid: String, pos: Vector3, spec: Dictionary) -> void:
		if not can_hz:
			return
		var rec := KHazard.record(hid, [pos.x, pos.y, pos.z], spec)
		hz_set.call("add", rec)
		hazard_ids.append(hid)

	# 1. Station Physics Anomalies & `KHazard`s (`PLAN-ANOMALIES.md`)
	if station_id == "stilled":
		var cy := float(sampler.call("terrain_h", AvLodMetropolis.STILLED_CORE.x, AvLodMetropolis.STILLED_CORE.y))
		add_hz.call("av:stilled:hold", Vector3(AvLodMetropolis.STILLED_CORE.x, cy, AvLodMetropolis.STILLED_CORE.y), {
			"kind": "time",
			"effect": "stasis",
			"danger": 0.80,
			"falloff": "smooth",
			"time": {"scale": 0.0001},
			"shape": {"type": "cyl", "r": AvLodMetropolis.STILLED_HOLD_R, "h": 420.0},
		})
		_spawn_stilled_hold_setpieces(an_root, sampler, mats)

	elif station_id == "overlook":
		# 1a. Non-Euclidean House concrete hut at `(146, -72)` plaza corner + Underground Infinite-Column Vault (`y = -180 m`)
		var hx := 146.0; var hz := -72.0
		var hy := float(sampler.call("terrain_h", hx, hz))
		_spawn_non_euclidean_house(an_root, Vector3(hx, hy, hz), conc_mat, dark_mat)
		add_hz.call("av:overlook:house_threshold", Vector3(hx, hy + 1.2, hz), {
			"kind": "phase", "effect": "phase", "danger": 0.35, "dose": 0.25,
			"shape": {"type": "cyl", "r": 4.5, "h": 4.0},
		})

		# 1b. Dead Lobe `(540, -140)` & War Crater Cherenkov Refraction Domes (`KHazard` `rad`, `0` night emission!)
		for rad_spec: Array in [
			["dead_lobe", Vector2(540.0, -140.0), 185.0, 0.65],
			["crater_east", Vector2(195.0, -95.0), 54.0, 0.52],
			["crater_sw", Vector2(-220.0, 185.0), 66.0, 0.52],
		]:
			var rp: Vector2 = rad_spec[1]
			var rr := float(rad_spec[2])
			var ry := float(sampler.call("terrain_h", rp.x, rp.y))
			_spawn_refraction_dome(an_root, "CherenkovDome_" + str(rad_spec[0]), Vector3(rp.x, ry, rp.y), rr, mats.get("cherenkov_dome", null))
			add_hz.call("av:overlook:rad_" + str(rad_spec[0]), Vector3(rp.x, ry, rp.y), {
				"kind": "rad", "effect": "rad", "danger": float(rad_spec[3]), "dose": 1.2, "falloff": "smooth",
				"shape": {"type": "sphere", "r": rr},
			})

		# 1c. Strider Gravitational Lens Sphere (`250 m` above `(960, 880)`) & Climbable Weak-Floor Ruin
		var st_y := float(sampler.call("terrain_h", 960.0, 880.0))
		var lens_mi := MeshInstance3D.new()
		lens_mi.name = "StriderGravitationalLensSphere"
		var sph := SphereMesh.new(); sph.radius = 10.5; sph.height = 21.0
		lens_mi.mesh = sph
		lens_mi.material_override = mats.get("grav_lens", dark_mat)
		lens_mi.position = Vector3(960.0, st_y + 248.0, 880.0)
		lens_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		an_root.add_child(lens_mi)
		add_hz.call("av:overlook:strider_grav_well", Vector3(960.0, st_y, 880.0), {
			"kind": "gravity", "effect": "crushing", "danger": 0.70, "dose": 4.0, "falloff": "smooth",
			"shape": {"type": "cyl", "r": 120.0, "h": 280.0},
		})
		add_hz.call("av:overlook:weak_lobby_floor", Vector3(62.0, float(sampler.call("terrain_h", 62.0, -38.0)) + 4.0, -38.0), {
			"kind": "collapse", "danger": 0.70, "shape": {"type": "cyl", "r": 9.0, "h": 6.0},
		})

		# 1d. 3 Drowned-Shore Extraplanar Stone-Arch Portals (`NW inlet` & `SW lake shore`)
		for pi: int in range(3):
			var p2: Vector2 = [Vector2(-285.0, -495.0), Vector2(-115.0, -520.0), Vector2(-460.0, 390.0)][pi]
			var py := maxf(float(sampler.call("terrain_h", p2.x, p2.y)), 16.8)
			_spawn_drowned_shore_portal(an_root, "DrownedShorePortal_%d" % pi, Vector3(p2.x, py, p2.y), float(pi) * 0.9, conc_mat, mats.get("portal_veil", dark_mat))
			add_hz.call("av:overlook:shore_portal_%d" % pi, Vector3(p2.x, py + 2.0, p2.y), {
				"kind": "phase", "effect": "phase", "danger": 0.45, "dose": 0.6,
				"shape": {"type": "cyl", "r": 6.0, "h": 8.0},
			})

	elif station_id == "yards":
		# 5 Sunken Corrosive Oily-Acid Pools (`KHazard` `acid`) + Corridor Industrial Taint (`KHazard` `taint`)
		for ai: int in range(YARDS_ACID_POOLS.size()):
			var ap := YARDS_ACID_POOLS[ai]
			var disc := MeshInstance3D.new()
			disc.name = "YardsCorrosiveAcidPool_%d" % ai
			var cm := CylinderMesh.new()
			cm.top_radius = ap.z * 0.92; cm.bottom_radius = ap.z * 0.88; cm.height = 0.16; cm.radial_segments = 24
			disc.mesh = cm
			disc.material_override = mats.get("oily_acid_pool", dark_mat)
			disc.position = Vector3(ap.x, 209.46, ap.y)
			disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			an_root.add_child(disc)
			add_hz.call("av:yards:acid_pool_%d" % ai, Vector3(ap.x, 209.45, ap.y), {
				"kind": "acid", "effect": "corrode", "danger": 0.78, "dose": 1.4,
				"shape": {"type": "cyl", "r": ap.z, "h": 4.0},
			})
		add_hz.call("av:yards:oily_acid_rain_corridor", Vector3(0.0, 210.0, -20.0), {
			"kind": "taint", "effect": "taint", "danger": 0.45, "dose": 0.35, "falloff": "smooth",
			"shape": {"type": "cyl", "r": 620.0, "h": 180.0},
		})
	else:
		# `terraces`: Broken Aqueduct Fall Hazard
		var aqy := float(sampler.call("terrain_h", -312.0, -238.0))
		add_hz.call("av:terraces:broken_aqueduct_drop", Vector3(-312.0, aqy + 12.0, -238.0), {
			"kind": "fall", "danger": 0.75, "shape": {"type": "cyl", "r": 18.0, "h": 24.0},
		})

	# 2. Rigged Ancient Keeper Automatons (`ancient_keeper_walkers_rigged.glb`, frozen when `kanom_rate == 0`!)
	var keeper_keys: Array[String] = ["anc_watcher", "anc_trooper", "anc_tripod", "anc_lifter", "anc_mender"]
	var keeper_pts: Array[Vector2] = _keeper_waypoints_for_station(station_id)
	for ki: int in range(keeper_pts.size()):
		var kp := keeper_pts[ki]
		var kk := keeper_keys[ki % keeper_keys.size()]
		if not keeper_protos.has(kk):
			continue
		var src_k := keeper_protos[kk] as Node3D
		if src_k == null:
			continue
		var k_inst := src_k.duplicate() as Node3D
		var ky := float(sampler.call("terrain_h", kp.x, kp.y))
		var rate := kanom_rate_at(station_id, kp.x, kp.y)
		k_inst.name = "AncientKeeper_%d_%s" % [ki, kk]
		k_inst.position = Vector3(kp.x, ky, kp.y)
		k_inst.rotation.y = float(ki) * 1.15
		an_root.add_child(k_inst)
		var ap_k := _find_anim_player(k_inst)
		if ap_k != null:
			for anim_nm: String in ["walk_cycle", "walk", "patrol_scan", "idle_breathe"]:
				if ap_k.has_animation(anim_nm):
					var anim_res := ap_k.get_animation(anim_nm)
					if anim_res != null:
						anim_res.loop_mode = Animation.LOOP_LINEAR
					ap_k.play(anim_nm)
					if rate <= 0.001:
						# Freeze mid-stride inside Stilled Held Core (`t = 0.35 s`, `speed_scale = 0.0`)!
						ap_k.seek(0.35, true)
						ap_k.speed_scale = 0.0
					else:
						ap_k.speed_scale = rate
					break
		patrol_agents.append({
			"node": k_inst,
			"home": kp,
			"rate": rate,
			"phase": float(ki) * 1.37,
			"radius": 14.0,
		})
		keeper_n += 1

	# 3. Extraplanar Hunters (`extraplanar.glb`: `xp_stilter#0`, `xp_haloed#0`, `xp_crawler#0`, `xp_sunhead#0`)
	var xp_specs := _extraplanar_sites_for_station(station_id)
	for xpi: int in range(xp_specs.size()):
		var row_x: Array = xp_specs[xpi]
		var xpk := str(row_x[0])
		var xpp: Vector2 = row_x[1]
		var ek_x := xpk if xp_protos.has(xpk) else xpk.split("#")[0]
		if not xp_protos.has(ek_x):
			continue
		var src_xp := xp_protos[ek_x] as Node3D
		if src_xp == null:
			continue
		var xp_inst := src_xp.duplicate() as Node3D
		var xpy := maxf(float(sampler.call("terrain_h", xpp.x, xpp.y)), float(sampler.call("water_h", xpp.x, xpp.y)) - 0.6)
		xp_inst.name = "Extraplanar_%d_%s" % [xpi, ek_x.replace("#", "_")]
		xp_inst.position = Vector3(xpp.x, xpy, xpp.y)
		xp_inst.rotation.y = float(xpi) * 1.7
		an_root.add_child(xp_inst)
		xp_n += 1

	# 4. Yusar / Carcosa / Henge Cultural Salvage & Watch Cordons (`yusar.glb` + `KScript` plaques + 6 `ancient_*` trade crates)
	# Strictly sited OUTSIDE the Stilled Held Core (`z = -385` north rim on `stilled`) and outside lethal rad/acid cores!
	var camp_anchor := Vector2(318.0, -108.0)
	var camp_protos: Array[Array] = [
		["ysu-mod-cordon#0", Vector2(318.0, -108.0), -0.6],
		["ysu-henge-pylon-shrine#0", Vector2(332.0, -98.0), -0.9],
	]
	if station_id == "stilled":
		camp_anchor = Vector2(54.0, -365.0) # North rim survey cordon (`785 m` outside Held Core!)
		camp_protos = [
			["ysu-henge-pylon-shrine#0", Vector2(54.0, -365.0), 0.15],
			["ysu-mod-cordon#1", Vector2(68.0, -356.0), -0.25],
		]
	elif station_id == "yards":
		camp_anchor = Vector2(-78.0, 26.0) # Dry elevated salvage apron overlooking rail bench & spill pool
		camp_protos = [
			["ysu-stil-wok-decon-gate#0", Vector2(-78.0, 26.0), 0.4],
			["ysu-mod-cordon#2", Vector2(-62.0, 18.0), 0.1],
		]
	elif station_id == "terraces":
		camp_anchor = Vector2(-28.0, -54.0) # Civic Hub vault salvage exchange
		camp_protos = [
			["ysu-carcosa-vat-hall#0", Vector2(-78.0, -88.0), 0.3],
			["ysu-mod-cordon#0", Vector2(-28.0, -54.0), 0.5],
		]

	for ci_p: int in range(camp_protos.size()):
		var cp_row: Array = camp_protos[ci_p]
		var cpk := str(cp_row[0])
		var cpp: Vector2 = cp_row[1]
		var cek := cpk if yusar_protos.has(cpk) else cpk.split("#")[0]
		if yusar_protos.has(cek):
			var c_node := KitPbrHydrator.spawn_seated_kit_proto(
				an_root, yusar_protos, cek, "ValleyCordon_%d_%s" % [ci_p, cek.replace("#", "_")],
				cpp.x, cpp.y, float(cp_row[2]), 1.0, sampler, conc_mat
			)
			if c_node != null:
				cordon_n += 1

	# Non-ASCII `KScript` Cordon Warning Stele (`0` English `Label3D`s!)
	var stele := MeshInstance3D.new()
	stele.name = "ValleyKScriptWarningStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 2.05, 0.44), 0.08, conc_mat, 1409)
	var sty := float(sampler.call("terrain_h", camp_anchor.x + 5.2, camp_anchor.y + 3.4))
	stele.position = Vector3(camp_anchor.x + 5.2, sty - 0.18, camp_anchor.y + 3.4)
	an_root.add_child(stele)
	var plaque := MeshInstance3D.new()
	var qm := QuadMesh.new(); qm.size = Vector2(0.46, 0.68)
	plaque.mesh = qm
	plaque.material_override = KScript.qori_plaque_mat("yusar cordon carcosa")
	plaque.position = Vector3(camp_anchor.x + 5.2, sty + 0.95, camp_anchor.y + 3.65)
	an_root.add_child(plaque)

	# 6 Canonical Ancient Relic & Cybernetic Trade Crates (`godot/data/props/trade/`)
	var relic_specs: Array[Array] = [
		["res://data/props/trade/ancient_ic_wafer_cassette_box.glb", Vector2(2.4, 1.5), "ancient_ic_wafers"],
		["res://data/props/trade/ancient_lidar_sensor_head_case.glb", Vector2(-2.2, 1.7), "ancient_lidar_optics"],
		["res://data/props/trade/ancient_memory_alloy_bar_case.glb", Vector2(1.8, -1.9), "ancient_memory_alloy"],
		["res://data/props/trade/ancient_relic_numbered_crate.glb", Vector2(-1.9, -1.6), "numbered_ancient_relic"],
		["res://data/props/trade/ancient_salvage_crate.glb", Vector2(3.4, -0.3), "metropolis_salvage"],
		["res://data/props/trade/cryo_vault_ancient_biogel_crate.glb", Vector2(-3.1, 0.4), "ancient_cryo_biogel"],
		["res://data/props/trade/yusar_cybernetics_energy_cell_rack.glb", Vector2(0.4, 2.8), "yusar_energy_cells"],
	]
	for rs: Array in relic_specs:
		var t_node: Node3D = trade_loader.call(str(rs[0])) as Node3D
		if t_node != null:
			var roff: Vector2 = rs[1]
			var rx := camp_anchor.x + roff.x
			var rz := camp_anchor.y + roff.y
			t_node.position = Vector3(rx, float(sampler.call("terrain_h", rx, rz)), rz)
			t_node.set_meta("trade_good", str(rs[2]))
			an_root.add_child(t_node)
			trade_n += 1

	return {
		"hazards": hazard_ids.size() - hz_start,
		"keepers": keeper_n,
		"extraplanars": xp_n,
		"cordons": cordon_n,
		"trade": trade_n,
	}


static func _spawn_stilled_hold_setpieces(parent: Node3D, sampler: RefCounted, mats: Dictionary) -> void:
	var core := AvLodMetropolis.STILLED_CORE
	var cy := float(sampler.call("terrain_h", core.x, core.y))

	# 1. Translucent non-emissive Stasis Boundary Veil Ring at `r = 220 m`
	var ring_mi := MeshInstance3D.new()
	ring_mi.name = "StilledHoldBoundaryVeil"
	var st_r := SurfaceTool.new(); st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 64
	var r_b := AvLodMetropolis.STILLED_CORE_R
	for i: int in range(segs):
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var p0 := Vector3(cos(a0) * r_b, 0.0, sin(a0) * r_b)
		var p1 := Vector3(cos(a1) * r_b, 0.0, sin(a1) * r_b)
		var t0 := p0 + Vector3(0.0, 28.0, 0.0)
		var t1 := p1 + Vector3(0.0, 28.0, 0.0)
		var n := Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5))
		for vp_r: Vector3 in [p0, t1, p1, p0, t0, t1]:
			st_r.set_normal(n); st_r.set_uv(Vector2(vp_r.x, vp_r.y) * 0.1); st_r.set_color(Color.WHITE); st_r.add_vertex(vp_r)
	ring_mi.mesh = st_r.commit()
	ring_mi.material_override = mats.get("stasis_veil", null)
	ring_mi.position = Vector3(core.x, cy - 0.5, core.y)
	ring_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(ring_mi)

	# 2. Motionless Frozen Mid-Wingbeat Flyers & Suspended Raindrops inside the Held Core (`0` motion!)
	var st_b := SurfaceTool.new(); st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft.append_tube_to_st(
		st_b, [Vector3(0.0, 0.0, -0.42), Vector3(0.0, 0.04, 0.0), Vector3(0.0, 0.0, 0.45)],
		[0.04, 0.11, 0.03], [Color(0.75, 0.76, 0.80), Color(0.85, 0.86, 0.90), Color(0.70, 0.72, 0.76)], 6, 1
	)
	OrganicLoft.append_blade_or_petal_to_st(st_b, Vector3(0.0, 0.04, 0.04), Vector3(0.92, 0.38, -0.08).normalized(), 0.78, 0.24, 0.14, 0.08, Color(0.78, 0.80, 0.84), Color(0.92, 0.94, 0.96))
	OrganicLoft.append_blade_or_petal_to_st(st_b, Vector3(0.0, 0.04, 0.04), Vector3(-0.92, 0.38, -0.08).normalized(), 0.78, 0.24, 0.14, 0.08, Color(0.78, 0.80, 0.84), Color(0.92, 0.94, 0.96))
	st_b.generate_tangents()
	var bird_mesh := st_b.commit()
	if mats.has("frozen_bird") and bird_mesh.get_surface_count() > 0:
		bird_mesh.surface_set_material(0, mats["frozen_bird"])

	var bird_xfs: Array[Transform3D] = []
	for bi: int in range(28):
		var ba := float(bi) * 2.39996
		var br := 12.0 + float(bi) * 5.8
		var bx := core.x + cos(ba) * br
		var bz := core.y + sin(ba) * br
		var by := cy + 4.2 + 8.5 * AvLodMetropolis.hash2(bi, 7, 7901)
		var b_rot := Basis.from_euler(Vector3(0.12 * sin(float(bi)), ba + PI * 0.5, 0.22 * cos(float(bi))))
		bird_xfs.append(Transform3D(b_rot, Vector3(bx, by, bz)))
	var mmi_birds := AvLodMetropolis._spawn_simple_multimesh(parent, "StilledCoreFrozenFlyers", bird_mesh, bird_xfs, 0.0, 520.0)
	if mmi_birds != null:
		mmi_birds.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _spawn_non_euclidean_house(parent: Node3D, pos: Vector3, conc_mat: Material, dark_mat: Material) -> void:
	# Exterior `3.4 x 3.4 x 3.0 m` brutalist concrete hut + isolated underground non-Euclidean columned foyer (`y - 180 m`)!
	var h_root := Node3D.new()
	h_root.name = "NonEuclideanHouse_Babel"
	h_root.position = pos
	parent.add_child(h_root)

	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_d := SurfaceTool.new(); st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Exterior walls & roof slab leaving a `1.2 x 2.3 m` north doorway aperture
	AvLodMetropolis._append_box(st_c, Vector3(-1.45, 1.4, 0.0), Vector3(0.28, 1.55, 1.75))
	AvLodMetropolis._append_box(st_c, Vector3(1.45, 1.4, 0.0), Vector3(0.28, 1.55, 1.75))
	AvLodMetropolis._append_box(st_c, Vector3(0.0, 1.4, 1.45), Vector3(1.75, 1.55, 0.28))
	AvLodMetropolis._append_box(st_c, Vector3(-1.15, 1.4, -1.45), Vector3(0.55, 1.55, 0.28))
	AvLodMetropolis._append_box(st_c, Vector3(1.15, 1.4, -1.45), Vector3(0.55, 1.55, 0.28))
	AvLodMetropolis._append_box(st_c, Vector3(0.0, 2.65, -1.45), Vector3(0.65, 0.32, 0.28))
	AvLodMetropolis._append_box(st_c, Vector3(0.0, 3.05, 0.0), Vector3(1.90, 0.22, 1.90))
	# Recessed dark portal plane inside threshold
	AvLodMetropolis._append_box(st_d, Vector3(0.0, 1.18, -0.35), Vector3(0.62, 1.18, 0.08))

	# Non-Euclidean Underground Foyer (`60 m` long impossible columned hall at `local y = -180 m`)
	var vy := -180.0
	AvLodMetropolis._append_box(st_c, Vector3(0.0, vy, 0.0), Vector3(12.0, 0.4, 32.0))
	AvLodMetropolis._append_box(st_c, Vector3(0.0, vy + 14.0, 0.0), Vector3(12.0, 0.4, 32.0))
	for ci: int in range(-5, 6):
		AvLodMetropolis._append_box(st_c, Vector3(-7.5, vy + 7.0, float(ci) * 5.5), Vector3(0.65, 7.0, 0.65))
		AvLodMetropolis._append_box(st_c, Vector3(7.5, vy + 7.0, float(ci) * 5.5), Vector3(0.65, 7.0, 0.65))

	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_d.commit(m)
	if dark_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, dark_mat)
	var mi := MeshInstance3D.new()
	mi.name = "HouseExteriorAndImpossibleVault"
	mi.mesh = m
	h_root.add_child(mi)


static func _spawn_refraction_dome(parent: Node3D, nm: String, pos: Vector3, radius: float, mat: Material) -> void:
	# Ground-hugging vitrified crater-floor Cherenkov shimmer disc (`0.28 m` thick, `0` giant air-bubble silhouette!)
	var mi := MeshInstance3D.new()
	mi.name = nm
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 0.72
	cm.bottom_radius = radius * 0.68
	cm.height = 0.28
	cm.radial_segments = 32
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos + Vector3(0.0, 0.16, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_drowned_shore_portal(
	parent: Node3D,
	nm: String,
	pos: Vector3,
	yaw: float,
	stone_mat: Material,
	veil_mat: Material
) -> void:
	var st_s := SurfaceTool.new(); st_s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_v := SurfaceTool.new(); st_v.begin(Mesh.PRIMITIVE_TRIANGLES)
	AvLodMetropolis._append_box(st_s, Vector3(-2.4, 2.8, 0.0), Vector3(0.62, 3.6, 0.62))
	AvLodMetropolis._append_box(st_s, Vector3(2.4, 2.8, 0.0), Vector3(0.62, 3.6, 0.62))
	AvLodMetropolis._append_box(st_s, Vector3(0.0, 6.2, 0.0), Vector3(3.35, 0.58, 0.72))
	AvLodMetropolis._append_box(st_v, Vector3(0.0, 2.9, 0.0), Vector3(1.78, 2.8, 0.06))
	var m := st_s.commit()
	if stone_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, stone_mat)
	var s1 := m.get_surface_count(); st_v.commit(m)
	if veil_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, veil_mat)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = m
	mi.position = pos
	mi.rotation.y = yaw
	parent.add_child(mi)


static func _keeper_waypoints_for_station(station_id: String) -> Array[Vector2]:
	if station_id == "stilled":
		return [
			Vector2(6.0, 412.0),    # Frozen inside Held Core (`rate = 0.0`)!
			Vector2(-18.0, 446.0),  # Frozen inside Held Core (`rate = 0.0`)!
			Vector2(14.0, 368.0),   # Frozen inside Held Core (`rate = 0.0`)!
			Vector2(12.0, 145.0),   # Slow-ring boundary (`rate ~ 0.06`)
			Vector2(-28.0, -240.0), # Outer decay ring (`rate ~ 0.45`)
		]
	if station_id == "yards":
		return [
			Vector2(18.0, -28.0),
			Vector2(92.0, -56.0),
			Vector2(-110.0, -58.0),
			Vector2(145.0, 32.0),
			Vector2(-210.0, -72.0),
		]
	if station_id == "terraces":
		return [
			Vector2(16.0, -28.0),
			Vector2(-132.0, 58.0),
			Vector2(-92.0, -198.0),
		]
	return [
		Vector2(34.0, -44.0),
		Vector2(182.0, -148.0),
		Vector2(-95.0, -185.0),
		Vector2(290.0, -125.0),
		Vector2(-185.0, 92.0),
	]


static func _extraplanar_sites_for_station(station_id: String) -> Array[Array]:
	if station_id == "overlook":
		return [
			["xp_stilter#0", Vector2(-380.0, 320.0)],
			["xp_haloed#0", Vector2(-240.0, -480.0)],
			["xp_crawler#0", Vector2(465.0, -118.0)],
		]
	if station_id == "stilled":
		return [
			["xp_sunhead#0", Vector2(185.0, -295.0)],
			["xp_crawler#0", Vector2(-240.0, -180.0)],
		]
	if station_id == "yards":
		return [
			["xp_crawler#0", Vector2(-185.0, 118.0)],
		]
	return [
		["xp_stilter#0", Vector2(165.0, 195.0)],
	]


static func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var found := _find_anim_player(c)
		if found != null:
			return found
	return null
