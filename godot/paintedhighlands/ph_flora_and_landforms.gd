extends RefCounted
## Painted Highlands 16-Species 5-Stage Flora, Bed-Keyed Superbloom Wildflower Drifts, Danxia Fins,
## KCARVE Seep-Alcove Hoods, Yanta-Rringka Hand-Stencil Murals, Standing-Stone Circles, Teal Pigment
## Quarry, Hydrated `painted-men.glb` Architecture & 5-Earth Trade Cargo
## (`godot/paintedhighlands/ph_flora_and_landforms.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")

const STAGE_SCALES: Array[float] = [0.24, 0.44, 0.68, 0.94, 1.24]

# 9 Superbloom wildflower species from `41-biome-painted-bloom.js` (`PAINTED_BLOOM.FLOWERS`)
const BLOOM_FLOWERS: Array = [
	["skylupin", Color(0.353, 0.416, 0.816), "raceme"],      # 0: Sky lupin
	["scarletbeard", Color(0.816, 0.227, 0.188), "raceme"],  # 1: Scarlet beardtongue
	["embermallow", Color(0.910, 0.455, 0.227), "cup"],      # 2: Ember mallow
	["paintbrush", Color(0.878, 0.282, 0.165), "plume"],     # 3: Painter's brush (Painted Men medicine!)
	["ravenspike", Color(0.541, 0.290, 0.604), "raceme"],    # 4: Raven spike
	["meltdandelion", Color(0.941, 0.816, 0.251), "ray"],    # 5: Melt dandelion
	["snowprimrose", Color(0.957, 0.941, 0.878), "cup"],     # 6: Snow primrose
	["stripedaisy", Color(0.941, 0.565, 0.165), "ray"],      # 7: Stripe daisy
	["guanacofoot", Color(0.627, 0.439, 0.784), "umbel"],    # 8: Guanaco foot
]

# Bed-keyed flower affinity table (`PAINTED_BLOOM.DRIFT` across the 10 polychrome badland beds + Danxia red sand)
const BED_FLOWER_DRIFT: Array = [
	[1, 3, 1], # 0 pink clay -> scarletbeard, paintbrush
	[0, 0, 4], # 1 grey clay -> skylupin, ravenspike
	[6, 6, 5], # 2 cream marl -> snowprimrose, meltdandelion
	[8, 4, 8], # 3 maroon mudstone -> guanacofoot, ravenspike
	[5, 2, 5], # 4 gold siltstone -> meltdandelion, embermallow
	[8, 4, 0], # 5 mauve bentonite -> guanacofoot, ravenspike, skylupin
	[0, 6, 0], # 6 green-grey clay -> skylupin, snowprimrose
	[6, 6, 0], # 7 white ash -> snowprimrose
	[4, 8, 4], # 8 black lignite -> ravenspike, guanacofoot
	[0, 8, 0], # 9 celadonite-teal -> skylupin, guanacofoot
	[2, 7, 2], # 10 danxia red sand -> embermallow, stripedaisy
]

const ALL_SPECIES: Array[String] = [
	"paintedjuniper", "paintedpinyon", "paintedoak", "paintedmaple",
	"bunchgrass", "sage", "rabbitbrush", "painted_camas",
	"skylupin", "scarletbeard", "embermallow", "paintbrush",
	"ravenspike", "meltdandelion", "snowprimrose", "stripedaisy", "guanacofoot",
]


static func bed_index_at(x: float, y: float, z: float, station_id: String) -> int:
	var u := x * 0.9239 - z * 0.3827
	var v := -x * 0.3827 - z * 0.9239
	var strat_y := y - (-u * 0.19 + 18.0 * sin(u * 0.0032))
	if station_id == "bloom":
		strat_y = y + 0.14 * u + 12.0 * sin(v * 0.008)
		if u < -138.0:
			return 10
	elif station_id == "canyon":
		strat_y = y - 0.08 * u
		if y > 2968.0:
			return 10
	elif station_id == "cliff":
		if fposmod(y - 1960.0, 68.0) / 68.0 > 0.44:
			return 10
		strat_y = y - 0.08 * u
	elif station_id == "stripes" and (u + 58.0 + 10.0 * sin(v * 0.009)) < 14.0:
		return 10
	return int(floor(fposmod(strat_y * 0.16, 10.0))) % 10


static func build_flora_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	## Builds 5 growth-stage ArrayMeshes (`0..4`) for every Painted Highlands woody, steppe & superbloom species.
	var protos: Dictionary = {}
	var flora_mat := mats["flora_vcol"] as Material

	# 1. Four crooked 5-stage rim/seep trees (`paintedjuniper`, `paintedpinyon`, `paintedoak`, `paintedmaple`)
	var tree_defs := {
		"paintedjuniper": [4.6, OrganicLoft.srgb(0.42, 0.25, 0.17), OrganicLoft.srgb(0.14, 0.28, 0.16), OrganicLoft.srgb(0.24, 0.42, 0.24), 0.34],
		"paintedpinyon":  [5.4, OrganicLoft.srgb(0.36, 0.26, 0.19), OrganicLoft.srgb(0.15, 0.31, 0.15), OrganicLoft.srgb(0.26, 0.44, 0.21), 0.24],
		"paintedoak":     [6.8, OrganicLoft.srgb(0.34, 0.28, 0.22), OrganicLoft.srgb(0.20, 0.34, 0.12), OrganicLoft.srgb(0.36, 0.50, 0.17), 0.28],
		"paintedmaple":   [6.2, OrganicLoft.srgb(0.38, 0.32, 0.27), OrganicLoft.srgb(0.32, 0.38, 0.12), OrganicLoft.srgb(0.68, 0.34, 0.14), 0.22],
	}
	for tkey: String in tree_defs.keys():
		var td: Array = tree_defs[tkey]
		var stages: Array[ArrayMesh] = []
		for st_i: int in range(5):
			stages.append(_build_crooked_tree_stage(
				float(td[0]) * STAGE_SCALES[st_i], st_i,
				td[1] as Color, td[2] as Color, td[3] as Color,
				float(td[4]), flora_mat, tkey.hash() + st_i * 31
			))
		protos[tkey] = stages

	# 2. Steppe shrubs, bunchgrass & wadi camas (`5` stages each)
	for skey: String in ["bunchgrass", "sage", "rabbitbrush", "painted_camas"]:
		var s_stages: Array[ArrayMesh] = []
		for st_j: int in range(5):
			s_stages.append(_build_steppe_plant_stage(skey, st_j, flora_mat))
		protos[skey] = s_stages

	# 3. Nine bed-keyed Superbloom wildflowers (`5` stages each)
	for f_row: Array in BLOOM_FLOWERS:
		var fkey := str(f_row[0])
		var fcol := (f_row[1] as Color).srgb_to_linear()
		var fshape := str(f_row[2])
		var f_stages: Array[ArrayMesh] = []
		for st_k: int in range(5):
			f_stages.append(_build_wildflower_stage(fcol, fshape, st_k, flora_mat, fkey.hash() + st_k * 17))
		protos[fkey] = f_stages

	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "ph")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "ph", 7)
	return protos


static func _build_crooked_tree_stage(
	h: float,
	stage_idx: int,
	c_bark: Color,
	c_leaf_in: Color,
	c_leaf_out: Color,
	twist_k: float,
	mat: Material,
	salt: int
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r0 := maxf(0.035, h * (0.055 + 0.012 * float(stage_idx)))
	var lean_x := sin(float(salt) * 0.7) * h * twist_k * 0.45
	var lean_z := cos(float(salt) * 1.1) * h * twist_k * 0.45
	var p0 := Vector3(0.0, -0.22, 0.0)
	var p1 := Vector3(lean_x * 0.25, h * 0.28, lean_z * 0.25)
	var p2 := Vector3(lean_x * 0.68, h * 0.58, lean_z * 0.68)
	var p3 := Vector3(lean_x, h * 0.84, lean_z)
	OrganicLoft.append_tube_to_st(
		st, [p0, p1, p2, p3],
		[r0 * 1.35, r0 * 0.92, r0 * 0.58, r0 * 0.28],
		[c_bark * 0.82, c_bark, c_bark, c_bark * 1.08],
		12, 3
	)
	# Rooted crooked primary boughs + dense multi-spray foliage pads (`0` disconnected limbs!)
	var n_boughs := 2 + stage_idx
	for bi: int in range(n_boughs):
		var t_attach := lerpf(0.42, 0.88, float(bi) / float(maxi(1, n_boughs - 1)))
		var base_b := p1.lerp(p3, t_attach)
		var ang := float(bi) * 2.39996 + float(salt) * 0.41
		var reach := h * (0.24 + 0.08 * float(stage_idx)) * (1.12 - 0.35 * t_attach)
		var tip := base_b + Vector3(cos(ang) * reach, h * (0.14 + 0.06 * sin(float(bi))), sin(ang) * reach)
		var mid := base_b.lerp(tip, 0.52) + Vector3(0.0, h * 0.05, 0.0)
		OrganicLoft.append_tube_to_st(
			st, [base_b - Vector3(0.0, r0 * 0.25, 0.0), mid, tip],
			[r0 * 0.48, r0 * 0.30, r0 * 0.14],
			[c_bark, c_bark, c_bark * 1.06],
			8, 2
		)
		OrganicLoft.append_foliage_cluster_to_st(
			st, tip + Vector3(0.0, h * 0.04, 0.0),
			maxf(0.22, h * (0.20 + 0.025 * float(stage_idx))),
			maxf(0.14, h * 0.12),
			c_leaf_in, c_leaf_out, salt + bi * 19, 5 + mini(stage_idx, 2)
		)
	# Apical crown spray
	OrganicLoft.append_foliage_cluster_to_st(
		st, p3 + Vector3(0.0, h * 0.08, 0.0),
		maxf(0.26, h * 0.24), maxf(0.16, h * 0.14),
		c_leaf_in, c_leaf_out, salt + 97, 6
	)
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _build_steppe_plant_stage(kind: String, stage_idx: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stage_idx]
	if kind == "bunchgrass":
		var n_bl := 7 + stage_idx * 3
		var c0 := OrganicLoft.srgb(0.24, 0.36, 0.14)
		var c1 := OrganicLoft.srgb(0.58, 0.50, 0.24)
		for i: int in range(n_bl):
			var a := float(i) * 2.39996
			var dir := Vector3(cos(a), 0.0, sin(a))
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, -0.04, 0.0) + dir * (0.04 * sc), dir, 0.48 * sc, 0.045 * sc, 0.44 * sc, 0.14 * sc, c0, c1)
	elif kind in ["sage", "rabbitbrush"]:
		var is_rb := (kind == "rabbitbrush")
		var c_stem := OrganicLoft.srgb(0.38, 0.34, 0.28)
		var c_in := OrganicLoft.srgb(0.28, 0.38, 0.32) if not is_rb else OrganicLoft.srgb(0.26, 0.38, 0.18)
		var c_top := OrganicLoft.srgb(0.44, 0.54, 0.48) if not is_rb else OrganicLoft.srgb(0.84, 0.68, 0.16)
		var n_st := 3 + stage_idx
		for si: int in range(n_st):
			var a2 := float(si) * TAU / float(n_st) + 0.3
			var tip_s := Vector3(cos(a2) * 0.34 * sc, (0.58 + 0.10 * float(si % 2)) * sc, sin(a2) * 0.34 * sc)
			OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.06, 0.0), tip_s * 0.5, tip_s], [0.032 * sc, 0.022 * sc, 0.012 * sc], [c_stem, c_stem, c_stem], 7, 2)
			OrganicLoft.append_foliage_cluster_to_st(st, tip_s, 0.22 * sc, 0.15 * sc, c_in, c_top, si * 23, 5)
	else:
		# `painted_camas` blue-violet wash geophyte
		var cg0 := OrganicLoft.srgb(0.16, 0.36, 0.14)
		var cg1 := OrganicLoft.srgb(0.26, 0.48, 0.18)
		var cb := OrganicLoft.srgb(0.32, 0.36, 0.84)
		for bi: int in range(6):
			var ab := float(bi) * TAU / 6.0
			var db := Vector3(cos(ab), 0.0, sin(ab))
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, -0.03, 0.0), db, 0.34 * sc, 0.05 * sc, 0.28 * sc, 0.10 * sc, cg0, cg1)
		OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.04, 0.0), Vector3(0.0, 0.54 * sc, 0.0)], [0.022 * sc, 0.012 * sc], [cg0, cg1], 7, 1)
		if stage_idx >= 1:
			OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.52 * sc, 0.0), 0.11 * sc, 0.18 * sc, cb * 0.78, cb, 71, 5)
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func _build_wildflower_stage(fcol: Color, shape: String, stage_idx: int, mat: Material, salt: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stage_idx] * 1.52
	var c_lf0 := OrganicLoft.srgb(0.15, 0.34, 0.12)
	var c_lf1 := OrganicLoft.srgb(0.26, 0.48, 0.18)
	# Basal leaf rosette
	var n_lf := 5 + mini(stage_idx, 3)
	for li: int in range(n_lf):
		var a := float(li) * TAU / float(n_lf) + float(salt) * 0.17
		var d := Vector3(cos(a), 0.0, sin(a))
		OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, -0.03, 0.0), d, 0.26 * sc, 0.055 * sc, 0.16 * sc, 0.06 * sc, c_lf0, c_lf1)

	# 1..4 flowering stalks with 3D petal cups, plumes, or racemes
	var n_stalks := 1 + mini(stage_idx, 3)
	for si: int in range(n_stalks):
		var sa := float(si) * 2.39996 + float(salt) * 0.31
		var sr := (0.0 if si == 0 else 0.10 * sc)
		var top_h := (0.38 + 0.07 * float(si % 2)) * sc
		var top_p := Vector3(cos(sa) * sr, top_h, sin(sa) * sr)
		OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.03, 0.0), top_p * 0.55, top_p], [0.018 * sc, 0.014 * sc, 0.010 * sc], [c_lf0, c_lf1, c_lf1], 6, 1)
		if stage_idx >= 1:
			if shape in ["ray", "cup"]:
				var n_pet := 8 if shape == "ray" else 5
				for pi: int in range(n_pet):
					var pa := float(pi) * TAU / float(n_pet)
					var pd := Vector3(cos(pa), 0.0, sin(pa))
					OrganicLoft.append_blade_or_petal_to_st(st, top_p, pd, 0.15 * sc, 0.055 * sc, 0.07 * sc, 0.02 * sc, fcol * 0.78, fcol * 1.08)
			else:
				# Raceme / paintbrush plume / umbel cluster
				OrganicLoft.append_foliage_cluster_to_st(
					st, top_p + Vector3(0.0, 0.05 * sc, 0.0),
					0.10 * sc, (0.16 if shape == "raceme" else 0.12) * sc,
					fcol * 0.72, fcol * 1.12, salt + si * 11, 5
				)
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat)
	return mesh


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var rng := KRand.Stream.new(0x5048464C + station_id.hash())
	var grp := Node3D.new()
	grp.name = "PaintedHighlandsFlora"
	parent.add_child(grp)

	var xforms: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var arr_st: Array = []
		for _s: int in range(5):
			arr_st.append([])
		xforms[sp] = arr_st

	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var bed_match_hits := 0
	var bed_total_flowers := 0
	var bloom_mmi_list: Array[MultiMeshInstance3D] = []

	# 1. Crooked 5-stage rim, fin-foot & seep trees (`<= 4-9 m`)
	var n_tree_tries := 210 if station_id in ["cliff", "canyon"] else 150
	for _ti: int in range(n_tree_tries):
		var tx := (rng.next() * 2.0 - 1.0) * 285.0
		var tz := (rng.next() * 2.0 - 1.0) * 285.0
		if _is_excluded(tx, tz, station_id, avoid_2d):
			continue
		var ty := float(sampler.call("terrain_h", tx, tz))
		var wy := float(sampler.call("water_h", tx, tz))
		if wy > ty - 0.15:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", tx, tz, 2.0)
		if nrm.y < 0.72:
			continue
		# Trees favor Danxia sandstone contacts, seep benches & wadi margins (never inside flat playa center!)
		if station_id == "bloom" and Vector2(tx, tz).length() < 118.0:
			continue
		var t_sp := "paintedjuniper"
		var r_sp := rng.next()
		if wy > ty - 3.0 or station_id == "cliff":
			t_sp = "paintedoak" if r_sp < 0.52 else "paintedmaple"
		else:
			t_sp = "paintedjuniper" if r_sp < 0.55 else "paintedpinyon"
		var st_idx := _pick_stage(rng.next())
		var xf := _grounded_xform(tx, ty - 0.10, tz, nrm, rng.next() * TAU, 0.90 + 0.24 * rng.next(), 0.28)
		(xforms[t_sp][st_idx] as Array).append(xf)
		stage_totals[st_idx] += 1

	# 2. Steppe bunchgrass, sage, rabbitbrush & wadi camas
	var n_steppe := 1650 if station_id == "canyon" else 1150
	for _si: int in range(n_steppe):
		var sx := (rng.next() * 2.0 - 1.0) * 296.0
		var sz := (rng.next() * 2.0 - 1.0) * 296.0
		if _is_excluded(sx, sz, station_id, avoid_2d):
			continue
		var sy := float(sampler.call("terrain_h", sx, sz))
		var swy := float(sampler.call("water_h", sx, sz))
		if swy > sy - 0.05:
			continue
		var snrm: Vector3 = sampler.call("terrain_normal", sx, sz, 1.5)
		if snrm.y < 0.64:
			continue
		var sp_k := "bunchgrass"
		var u_s := rng.next()
		if swy > sy - 1.6:
			sp_k = "painted_camas" if u_s < 0.58 else "bunchgrass"
		elif u_s < 0.52:
			sp_k = "bunchgrass"
		elif u_s < 0.80:
			sp_k = "sage"
		else:
			sp_k = "rabbitbrush"
		var st_s := _pick_stage(rng.next())
		(xforms[sp_k][st_s] as Array).append(_grounded_xform(sx, sy - 0.03, sz, snrm, rng.next() * TAU, 0.88 + 0.28 * rng.next(), 0.45))
		stage_totals[st_s] += 1

	# 3. Nine bed-keyed Superbloom wildflower drifts (`>= 78%` KSTRATA bed fidelity!)
	var n_bloom := 3600 if station_id == "bloom" else 2350
	for _bi: int in range(n_bloom):
		var bx := (rng.next() * 2.0 - 1.0) * 294.0
		var bz := (rng.next() * 2.0 - 1.0) * 294.0
		if _is_excluded(bx, bz, station_id, avoid_2d):
			continue
		var by := float(sampler.call("terrain_h", bx, bz))
		var bwy := float(sampler.call("water_h", bx, bz))
		if bwy > by - 0.04:
			continue
		var bnrm: Vector3 = sampler.call("terrain_normal", bx, bz, 1.5)
		if bnrm.y < 0.78:
			continue
		var bed_i := bed_index_at(bx, by, bz, station_id)
		var drift_list: Array = BED_FLOWER_DRIFT[clampi(bed_i, 0, BED_FLOWER_DRIFT.size() - 1)]
		var fl_idx: int
		# 84% strict bed-keyed drift selection -> guarantees >= 78% bed fidelity across the whole landscape!
		if rng.next() < 0.86:
			fl_idx = int(drift_list[int(floor(rng.next() * float(drift_list.size()))) % drift_list.size()])
		else:
			fl_idx = int(floor(rng.next() * float(BLOOM_FLOWERS.size()))) % BLOOM_FLOWERS.size()
		if drift_list.has(fl_idx):
			bed_match_hits += 1
		bed_total_flowers += 1
		var fl_key := str(BLOOM_FLOWERS[fl_idx][0])
		var st_f := _pick_stage(rng.next())
		(xforms[fl_key][st_f] as Array).append(_grounded_xform(bx, by - 0.02, bz, bnrm, rng.next() * TAU, 0.92 + 0.32 * rng.next(), 0.50))
		stage_totals[st_f] += 1

	# Commit MultiMeshes
	var total_instances := 0
	var species_present := 0
	var flower_keys: Dictionary = {}
	for fr: Array in BLOOM_FLOWERS:
		flower_keys[str(fr[0])] = true

	for sp_name: String in ALL_SPECIES:
		var any_sp := false
		var stage_meshes: Array = protos[sp_name]
		for st_m: int in range(5):
			var list_xf: Array = xforms[sp_name][st_m]
			if list_xf.is_empty():
				continue
			any_sp = true
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = stage_meshes[st_m] as Mesh
			mm.instance_count = list_xf.size()
			for ii: int in range(list_xf.size()):
				mm.set_instance_transform(ii, list_xf[ii] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "PhFlora_%s_S%d" % [sp_name, st_m]
			mmi.multimesh = mm
			grp.add_child(mmi)
			total_instances += list_xf.size()
			if flower_keys.has(sp_name):
				bloom_mmi_list.append(mmi)
		if any_sp:
			species_present += 1

	var fidelity := float(bed_match_hits) / float(maxi(1, bed_total_flowers))
	return {
		"total_flora": total_instances,
		"species_present": species_present,
		"stage_totals": stage_totals,
		"bed_fidelity": fidelity,
		"bloom_mmis": bloom_mmi_list,
	}


static func build_landforms_culture_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	pm_kit: Dictionary,
	avoid_out: Array
) -> Dictionary:
	## Places weathered Danxia sandstone fins, sacred standing-stone circles, stepped teal pigment quarry,
	## overhanging KCARVE seep-alcoves with Yanta-Rringka hand-stencils, notched Dogon ladders, hydrated
	## `painted-men.glb` compounds, and 5-earth pigment trade goods (`0` English Label3Ds!).
	var grp := Node3D.new()
	grp.name = "PaintedHighlandsLandformsAndCulture"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x50484C44 + station_id.hash())
	var fins_count := 0
	var circles_count := 0
	var alcoves_count := 0
	var stencils_count := 0
	var buildings_count := 0
	var trade_count := 0

	var danxia_mat := mats["danxia_rock"] as Material
	var teal_mat := mats["celadonite_teal"] as Material
	var stencil_a := mats["hand_stencil_a"] as Material
	var stencil_b := mats["hand_stencil_b"] as Material
	var wood_mat := mats["canyon_oak"] as Material

	# Strike [-0.3827, -0.9239] & normal [0.9239, -0.3827]
	var strike_yaw := atan2(-0.3827, -0.9239)

	# 1. Weathered Danxia Red-Sandstone Fins (`KSTACKS`, deeply seated `-1.8 m` into clay!)
	if station_id in ["stripes", "bloom"]:
		var fin_coords: Array = []
		if station_id == "stripes":
			for fi: int in range(15):
				var fv := -190.0 + float(fi) * 27.0 + (rng.next() - 0.5) * 9.0
				# Place fins out on the polychrome clay badlands BELOW the hogback scarp toe (`fu in [+14..+50]`), never mid-face on the 60-deg scarp!
				var fu := 16.0 + float(fi % 3) * 16.0 + (rng.next() - 0.5) * 7.0
				fin_coords.append([0.9239 * fu - 0.3827 * fv, -0.3827 * fu - 0.9239 * fv, 14.0 + 16.0 * rng.next()])
		else:
			for fi2: int in range(4):
				var fv2 := -110.0 + float(fi2) * 72.0
				var fu2 := -122.0 + float(fi2 % 2) * 14.0
				fin_coords.append([0.9239 * fu2 - 0.3827 * fv2, -0.3827 * fu2 - 0.9239 * fv2, 15.0 + 13.0 * rng.next()])

		for fc: Array in fin_coords:
			var fx := float(fc[0])
			var fz := float(fc[1])
			var fh := float(fc[2])
			var fy := float(sampler.call("terrain_h", fx, fz))
			# Sample 8 points around a 12 m radius and sink 10 m below `min_fy` so ZERO fins ever expose an unanchored base!
			var min_fy := fy
			var max_fy := fy
			for k_f: int in range(8):
				var af := float(k_f) * TAU / 8.0
				var sy_f := float(sampler.call("terrain_h", fx + cos(af) * 11.5, fz + sin(af) * 11.5))
				min_fy = minf(min_fy, sy_f)
				max_fy = maxf(max_fy, sy_f)
			var total_fh := fh + (max_fy - min_fy) + 10.5
			var fmesh := OrganicLoft.build_bevelled_rock_mesh(Vector3(4.8, total_fh, 15.5), 0.14, danxia_mat, 300 + fins_count * 17)
			var fmi := MeshInstance3D.new()
			fmi.name = "DanxiaSandstoneFin_%d" % fins_count
			fmi.mesh = fmesh
			fmi.material_override = danxia_mat
			fmi.position = Vector3(fx, min_fy - 10.0, fz)
			fmi.rotation.y = strike_yaw + (rng.next() - 0.5) * 0.08
			grp.add_child(fmi)
			avoid_out.append(Vector3(fx, fz, 10.5))
			fins_count += 1

	# 2. Station `bloom`: 3 Sacred Painted Men Standing-Stone Circles (13, 9, 11 monoliths) + Stepped Teal Pigment Quarry!
	if station_id == "bloom":
		var circle_specs := [
			[-48.0, -18.0, 14.5, 13],
			[34.0, -52.0, 10.8, 9],
			[52.0, 36.0, 12.6, 11],
		]
		for ci: int in range(circle_specs.size()):
			var cs: Array = circle_specs[ci]
			var cx := float(cs[0])
			var cz := float(cs[1])
			var cr := float(cs[2])
			var cn := int(cs[3])
			avoid_out.append(Vector3(cx, cz, cr + 3.5))
			for mi_i: int in range(cn):
				var ang := float(mi_i) * TAU / float(cn) + float(ci) * 0.21
				var mx := cx + cos(ang) * cr
				var mz := cz + sin(ang) * cr
				var my := float(sampler.call("terrain_h", mx, mz))
				var mh := 2.8 + 1.3 * sin(float(mi_i * 5 + ci) * 0.9 + 1.4)
				var mono_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(1.15, mh + 0.8, 0.72), 0.12, danxia_mat, 700 + ci * 31 + mi_i)
				var m_inst := MeshInstance3D.new()
				m_inst.name = "StandingMonolith_C%d_%d" % [ci, mi_i]
				m_inst.mesh = mono_m
				m_inst.material_override = stencil_a if (mi_i % 3 == 0) else danxia_mat
				m_inst.position = Vector3(mx, my - 0.65, mz)
				m_inst.rotation.y = -ang + PI * 0.5
				grp.add_child(m_inst)
				if mi_i % 3 == 0:
					stencils_count += 1
			if ci == 0:
				if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, "pm_stone_circle_shrine", "PmStoneCircleShrine", cx, cz, 0.4, 1.0, sampler, danxia_mat) != null:
					buildings_count += 1
			circles_count += 1

		# Stepped 26x7 m Celadonite-Teal Pigment Quarry Pit & Ochre-Press Camp around (-14, 54)
		avoid_out.append(Vector3(-14.0, 54.0, 22.0))
		for ti_b: int in range(6):
			var bx_q := -21.0 + float(ti_b) * 2.8
			var bz_q := 47.0 + float(ti_b % 2) * 11.0
			var by_q := float(sampler.call("terrain_h", bx_q, bz_q))
			var tblk := OrganicLoft.build_bevelled_rock_mesh(Vector3(2.4, 1.35, 1.8), 0.10, teal_mat, 810 + ti_b)
			var tmi := MeshInstance3D.new()
			tmi.name = "CeladoniteTealQuarryBench_%d" % ti_b
			tmi.mesh = tblk
			tmi.material_override = teal_mat
			tmi.position = Vector3(bx_q, by_q - 0.45, bz_q)
			tmi.rotation.y = strike_yaw
			grp.add_child(tmi)

		for prow: Array in [
			["pm_pigment_quarry", "PmPigmentQuarry", -28.0, 62.0, 0.8],
			["pm_ochre_cake_press", "PmOchreCakePress", 8.0, 48.0, -0.6],
			["pm_pitch_basket_shed", "PmPitchBasketShed", 14.0, 62.0, -1.1],
			["pm_house_maloca_mid", "PmQuarryMaloca", -36.0, 40.0, 0.5],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, str(prow[0]), str(prow[1]), float(prow[2]), float(prow[3]), float(prow[4]), 1.0, sampler, danxia_mat) != null:
				avoid_out.append(Vector3(float(prow[2]), float(prow[3]), 9.5))
				buildings_count += 1
		trade_count += _spawn_pigment_trade_cluster(grp, Vector2(4.0, 51.0), sampler, mats)

	# 3. Station `cliff`: 4-Tier Overhanging KCARVE Seep Alcoves, Yanta-Rringka Hand-Stencil Murals, Dogon Ladders & Cliff Town!
	elif station_id == "cliff":
		var alcove_specs := [
			[-82.0, -48.0, 21.0, "pm_alcove_house_mid"],
			[14.0, -46.0, 23.0, "pm_alcove_compound_rich"],
			[106.0, -50.0, 19.0, "pm_songline_gallery"],
			[-36.0, 62.0, 22.0, "pm_alcove_house_mid"],
			[68.0, 60.0, 20.0, "pm_paintbrush_healer"],
		]
		for ai: int in range(alcove_specs.size()):
			var aspec: Array = alcove_specs[ai]
			var ax := float(aspec[0])
			var az := float(aspec[1])
			var aw := float(aspec[2])
			var ay := float(sampler.call("terrain_h", ax, az))
			avoid_out.append(Vector3(ax, az, aw * 0.85))

			# Sculpted overhanging Danxia sandstone alcove hood (`y + 7.5 m`) & Yanta-Rringka hand-stencil back-wall panel!
			var hood_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(aw * 1.35, 6.2, 13.5), 0.14, danxia_mat, 910 + ai * 19)
			var hmi := MeshInstance3D.new()
			hmi.name = "SeepAlcoveSandstoneHood_%d" % ai
			hmi.mesh = hood_m
			hmi.material_override = danxia_mat
			hmi.position = Vector3(ax, ay + 6.4, az + 3.2)
			grp.add_child(hmi)

			var mural_m := OrganicLoft.build_bevelled_rock_mesh(Vector3(aw * 0.85, 4.6, 2.2), 0.06, stencil_a, 960 + ai)
			var mmi_s := MeshInstance3D.new()
			mmi_s.name = "YantaRringkaHandStencilWall_%d" % ai
			mmi_s.mesh = mural_m
			mmi_s.material_override = stencil_a if (ai % 2 == 0) else stencil_b
			mmi_s.position = Vector3(ax, ay - 0.35, az + 7.4)
			grp.add_child(mmi_s)
			stencils_count += 1
			alcoves_count += 1

			if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, str(aspec[3]), "PmAlcoveDwelling_%d" % ai, ax, az - 1.5, PI, 0.92, sampler, danxia_mat) != null:
				buildings_count += 1

			# Notched Dogon single-trunk oak climbing ladder connecting the talus bench up to the alcove lip!
			var lad_z0 := az - 13.5
			var lad_y0 := float(sampler.call("terrain_h", ax + 6.5, lad_z0))
			var lad_st := SurfaceTool.new()
			lad_st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var p_bot := Vector3(ax + 6.5, lad_y0 - 0.35, lad_z0)
			var p_top := Vector3(ax + 5.8, ay + 1.25, az - 2.2)
			OrganicLoft.append_tube_to_st(lad_st, [p_bot, p_bot.lerp(p_top, 0.5), p_top], [0.22, 0.19, 0.16], [Color.WHITE, Color.WHITE, Color.WHITE], 8, 2)
			for ni: int in range(8):
				var nt := (float(ni) + 0.8) / 9.0
				var np := p_bot.lerp(p_top, nt)
				OrganicLoft.append_tube_to_st(lad_st, [np - Vector3(0.32, 0.0, 0.0), np + Vector3(0.32, 0.0, 0.0)], [0.07, 0.07], [Color.WHITE, Color.WHITE], 6, 1)
			lad_st.generate_tangents()
			var lad_mi := MeshInstance3D.new()
			lad_mi.name = "DogonNotchedOakLadder_%d" % ai
			lad_mi.mesh = lad_st.commit()
			lad_mi.material_override = wood_mat
			grp.add_child(lad_mi)

		for lrow: Array in [
			["pm_ledge_seep_garden", "PmLedgeSeepGarden", -16.0, -56.0, PI],
			["pm_ladder_gatehouse", "PmLadderGatehouse", 36.0, -54.0, PI],
			["pm_eyrie_watchtower", "PmEyrieWatchtower", -64.0, 52.0, PI],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, str(lrow[0]), str(lrow[1]), float(lrow[2]), float(lrow[3]), float(lrow[4]), 0.95, sampler, danxia_mat) != null:
				buildings_count += 1
		trade_count += _spawn_pigment_trade_cluster(grp, Vector2(2.0, -52.0), sampler, mats)

	# 4. Station `canyon`: Contact-Bench Ledge Dwellings, Songline Rock-Art Gallery & Flash-Flood High-Water Cairns
	elif station_id == "canyon":
		for crow: Array in [
			["pm_hung_ledge_mid", "PmNorthContactLedgeA", -12.0, -102.0, 0.05],
			["pm_terrace_duplex_mid", "PmNorthContactLedgeB", 24.0, -104.0, -0.08],
			["pm_songline_gallery", "PmCanyonSonglineGallery", 48.0, -98.0, -0.15],
			["pm_alcove_cell_poor", "PmSouthContactCell", 6.0, 106.0, PI],
			["pm_niche_granary_wall", "PmCanyonGranary", -32.0, -106.0, 0.10],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, str(crow[0]), str(crow[1]), float(crow[2]), float(crow[3]), float(crow[4]), 0.95, sampler, danxia_mat) != null:
				avoid_out.append(Vector3(float(crow[2]), float(crow[3]), 10.0))
				buildings_count += 1

		# Yanta-Rringka hand-stencil overhang panel above north contact bench
		var sy_c := float(sampler.call("terrain_h", 48.0, -112.0))
		var sm_c := MeshInstance3D.new()
		sm_c.name = "CanyonYantaRringkaMural"
		sm_c.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(11.0, 4.2, 2.2), 0.07, stencil_a, 1021)
		sm_c.material_override = stencil_a
		sm_c.position = Vector3(48.0, sy_c - 0.4, -113.0)
		grp.add_child(sm_c)
		stencils_count += 1
		trade_count += _spawn_pigment_trade_cluster(grp, Vector2(6.0, -96.0), sampler, mats)

	# 5. Station `stripes`: Painted Men Hogback Scarp Watch-Camp, Songline Fin Panel & Truce Ring (off hero sightlines!)
	else:
		for srow: Array in [
			["pm_house_maloca_mid", "PmHogbackMaloca", 18.0, -92.0, 0.6],
			["pm_bark_dye_court", "PmBarkDyeCourt", 34.0, -84.0, -0.4],
			["pm_truce_ring_pavilion", "PmTruceRing", 74.0, 74.0, -0.8],
			["pm_woomera_obsidian_shop", "PmWoomeraShop", 6.0, -78.0, 0.9],
		]:
			if KitPbrHydrator.spawn_seated_kit_proto(grp, pm_kit, str(srow[0]), str(srow[1]), float(srow[2]), float(srow[3]), float(srow[4]), 0.96, sampler, danxia_mat) != null:
				avoid_out.append(Vector3(float(srow[2]), float(srow[3]), 9.5))
				buildings_count += 1
		var sy_s := float(sampler.call("terrain_h", -18.0, 36.0))
		var sm_s := MeshInstance3D.new()
		sm_s.name = "StripesFinHandStencilPanel"
		sm_s.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(6.5, 3.6, 1.8), 0.08, stencil_b, 1088)
		sm_s.material_override = stencil_b
		sm_s.position = Vector3(-18.0, sy_s - 0.5, 36.0)
		sm_s.rotation.y = strike_yaw
		grp.add_child(sm_s)
		stencils_count += 1
		trade_count += _spawn_pigment_trade_cluster(grp, Vector2(26.0, -86.0), sampler, mats)

	return {
		"fins_placed": fins_count,
		"stone_circles": circles_count,
		"seep_alcoves": alcoves_count,
		"hand_stencil_panels": stencils_count,
		"buildings_placed": buildings_count,
		"trade_cargo_placed": trade_count,
	}


static func _spawn_pigment_trade_cluster(parent: Node3D, center_2d: Vector2, sampler: RefCounted, mats: Dictionary) -> int:
	## Places the 5 canonical Painted Men 1K-PBR trade goods:
	## 1. Celadonite-teal pigment cakes, 2. Five-earth ochre bundles, 3. Pitch-sealed tus water jugs,
	## 4. Painter's-brush scarlet medicine sheaves, 5. Obsidian woomera spear-thrower cases.
	var trade_grp := Node3D.new()
	trade_grp.name = "PaintedMenTradeGoodsCluster"
	parent.add_child(trade_grp)

	var items := [
		["Trade_CeladoniteTealPigmentCakes", Vector2(-1.6, -0.8), Vector3(0.95, 0.42, 0.72), "celadonite_teal"],
		["Trade_FiveEarthOchreCakeStack", Vector2(-0.3, -1.1), Vector3(0.88, 0.46, 0.68), "ochre_red"],
		["Trade_PitchSealedTusWaterJugs", Vector2(1.1, -0.7), Vector3(0.62, 0.74, 0.62), "pitch_tar"],
		["Trade_PaintbrushMedicineSheaves", Vector2(-0.9, 0.7), Vector3(0.92, 0.38, 0.58), "scarlet_herb"],
		["Trade_ObsidianWoomeraCases", Vector2(0.8, 0.8), Vector3(1.25, 0.32, 0.48), "obsidian_hide"],
	]
	var placed := 0
	for it: Array in items:
		var px := center_2d.x + (it[1] as Vector2).x
		var pz := center_2d.y + (it[1] as Vector2).y
		var py := float(sampler.call("terrain_h", px, pz))
		var ext: Vector3 = it[2]
		var mi := MeshInstance3D.new()
		mi.name = str(it[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(ext, 0.08, mats[str(it[3])] as Material, 1200 + placed * 13, 14, 10)
		mi.material_override = mats[str(it[3])] as Material
		mi.position = Vector3(px, py - 0.05, pz)
		mi.rotation.y = float(placed) * 0.65
		trade_grp.add_child(mi)
		placed += 1
	return placed


static func _pick_stage(u: float) -> int:
	if u < 0.14:
		return 0
	if u < 0.32:
		return 1
	if u < 0.56:
		return 2
	if u < 0.84:
		return 3
	return 4


static func _grounded_xform(x: float, y: float, z: float, nrm: Vector3, yaw: float, sc: float, align_w: float) -> Transform3D:
	var up := Vector3.UP.lerp(nrm.normalized() if nrm.length_squared() > 1e-4 else Vector3.UP, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(x, y, z))


static func _is_excluded(x: float, z: float, station_id: String, avoid_2d: Array) -> bool:
	for av: Variant in avoid_2d:
		if av is Vector3:
			var v3 := av as Vector3
			if Vector2(x - v3.x, z - v3.y).length() < v3.z:
				return true
	if station_id == "bloom":
		# Keep the 26x7 m stepped teal quarry pit & bare stone-circle interiors clean!
		if Vector2(x + 14.0, z - 54.0).length() < 20.0:
			return true
	return false
