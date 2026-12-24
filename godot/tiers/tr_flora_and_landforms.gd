extends RefCounted
## The Tiers 25-Species Horizontally-Tiered 5-Stage Terrestrial Flora (`0` Bioluminescence,
## `0` Umbrella Trunks Poking Above Top Whorls!), Cream `stepmoss` Travertine Rimstone Pools,
## 5 Basalt Shore Stacks, 911 m Great Lip Cataract Waterfall, King's Tufa Spring & Cyclic Flash-Flood
## Creek, Hydrated `coyote.glb` Kingdom Villages/Capital/Fold, 5 Trade Goods & `KScript` Steles
## (`godot/tiers/tr_flora_and_landforms.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

const SPECIES_LIST: Array[String] = [
	# 7 Horizontally-Tiered Woody Trees & Tall Succulents
	"shelfoak", "whorlpine", "pagodacornel", "steppalm", "candelabra", "stepjuniper", "terracesumac",
	# 18 Tiered Shrubs, Travertine/Cliff Lithophytes, Saffron & High-Tread Perennials
	"ladderreed", "stepmoss", "ledgeheath", "tiersage", "tiergrass", "bandlichen",
	"stairlily", "pagodabush", "stackcushion", "collaredagave", "whorlferula",
	"miststepfern", "tufarosette", "beddinghouseleek", "saffroniris", "stepastragalus",
	"pagodarhubarb", "treadbistort",
]

const STAGE_SCALES: Array[float] = [0.24, 0.46, 0.72, 1.00, 1.28]


static func _grounded_xform(px: float, py: float, pz: float, nrm: Vector3, yaw: float, sc: float, align_w: float = 0.25) -> Transform3D:
	var up := Vector3.UP.lerp(nrm, align_w).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-5 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * sc, up * sc, fwd * sc), Vector3(px, py, pz))


static func build_flora_prototypes(flora_mat: Material, allow_lplant: bool = true) -> Dictionary:
	var protos: Dictionary = {}
	for sp: String in SPECIES_LIST:
		var stages: Array[ArrayMesh] = []
		for stg: int in range(5):
			stages.append(_build_species_stage_mesh(sp, stg, flora_mat))
		protos[sp] = stages
	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "tr")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", protos, lp_spec, "tr", 7)
	return protos


static func _build_species_stage_mesh(sp: String, stg: int, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sc := STAGE_SCALES[stg]
	var salt := sp.hash() + stg * 31

	if sp in ["shelfoak", "whorlpine", "pagodacornel", "stepjuniper", "terracesumac"]:
		# Horizontally-tiered pagoda/whorl canopy trees: trunk ALWAYS terminates BELOW top crown whorl (`0` poking umbrella sticks!)
		var is_pine := (sp == "whorlpine")
		var is_juni := (sp == "stepjuniper")
		var is_corn := (sp == "pagodacornel")
		var is_sum := (sp == "terracesumac")
		var h_tr := (10.5 if is_pine else (8.8 if sp == "shelfoak" else (6.4 if is_corn else (3.8 if is_juni else 4.2)))) * sc
		var r_tr := (0.36 if sp == "shelfoak" else 0.28) * sc
		var c_bk := OrganicLoft.srgb(0.32, 0.24, 0.18) if not is_pine else OrganicLoft.srgb(0.38, 0.25, 0.17)
		# South-shade tropism (`+Z` lean) on `whorlpine` & `stepjuniper`!
		var lean_z := (0.48 if (is_pine or is_juni) else 0.10) * sc
		var top_p := Vector3(0.08 * sc, h_tr * 0.90, lean_z)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.35, 0.0),
			Vector3(0.04 * sc, h_tr * 0.45, lean_z * 0.45),
			top_p,
		], [r_tr * 1.32, r_tr * 0.78, r_tr * 0.28], [c_bk, c_bk, c_bk], 11, 2)

		var c_lo := OrganicLoft.srgb(0.14, 0.32, 0.16) if (is_pine or is_juni) else (
			OrganicLoft.srgb(0.42, 0.16, 0.10) if is_sum else OrganicLoft.srgb(0.18, 0.36, 0.15))
		var c_hi := OrganicLoft.srgb(0.24, 0.48, 0.24) if (is_pine or is_juni) else (
			OrganicLoft.srgb(0.76, 0.28, 0.14) if is_sum else (
			OrganicLoft.srgb(0.82, 0.78, 0.68) if (is_corn and stg >= 3) else OrganicLoft.srgb(0.36, 0.56, 0.22)))

		# 3..5 crisp horizontal table-tiers stepping up the bole, with top tier completely enveloping `top_p`!
		var n_tiers := 2 + mini(stg, 3)
		for ti: int in range(n_tiers):
			var u_t := float(ti) / float(maxi(1, n_tiers - 1))
			var ty := lerpf(h_tr * 0.42, h_tr * 0.94, u_t)
			var tz := lean_z * lerpf(0.42, 1.02, u_t)
			var tier_r := lerpf(2.35, 1.18, u_t) * (0.68 if (is_juni or is_sum) else 1.0) * sc
			var tier_h := (0.34 if is_corn else 0.44) * sc
			var center_t := Vector3(0.06 * sc * u_t, ty, tz)
			if ti < n_tiers - 1:
				for bi: int in range(3):
					var ba := float(bi) * TAU / 3.0 + float(ti) * 0.8
					var btip := center_t + Vector3(cos(ba) * tier_r * 0.65, -0.05 * sc, sin(ba) * tier_r * 0.65)
					OrganicLoft.append_tube_to_st(st, [center_t - Vector3(0.0, 0.18 * sc, 0.0), btip], [r_tr * 0.30, r_tr * 0.11], [c_bk, c_bk], 6, 1)
			OrganicLoft.append_foliage_cluster_to_st(st, center_t, tier_r, tier_h, c_lo, c_hi, salt + ti * 23, 8)

	elif sp == "steppalm":
		# Ring-scarred step-palm with 2 horizontal frond whorls in dense spray air
		var hp := 7.6 * sc
		var cb := OrganicLoft.srgb(0.36, 0.30, 0.23)
		var tp := Vector3(0.18 * sc, hp, 0.12 * sc)
		OrganicLoft.append_tube_to_st(st, [
			Vector3(0.0, -0.25, 0.0), Vector3(0.09 * sc, hp * 0.5, 0.06 * sc), tp
		], [0.25 * sc, 0.19 * sc, 0.14 * sc], [cb, cb, cb], 10, 2)
		var cf0 := OrganicLoft.srgb(0.16, 0.40, 0.15)
		var cf1 := OrganicLoft.srgb(0.38, 0.62, 0.22)
		for wi: int in range(2 if stg >= 2 else 1):
			var wp := tp - Vector3(0.0, float(wi) * 0.65 * sc, 0.0)
			var nf := 9 + stg * 2 - wi * 3
			for fi: int in range(nf):
				var fa := float(fi) / float(nf) * TAU + float(wi) * 0.35
				OrganicLoft.append_blade_or_petal_to_st(st, wp, Vector3(cos(fa), 0.0, sin(fa)), (2.2 - float(wi) * 0.4) * sc, 0.52 * sc, 0.55 * sc, 0.45 * sc, cf0, cf1)

	elif sp == "candelabra":
		# Tiered candelabra spurge succulent on dry canyon redbed ledges
		var hc := 4.4 * sc
		var cs := OrganicLoft.srgb(0.24, 0.44, 0.20)
		OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.2, 0.0), Vector3(0.0, hc, 0.0)], [0.20 * sc, 0.13 * sc], [cs * 0.8, cs], 9, 2)
		var narms := 3 + stg
		for ai: int in range(narms):
			var aa := float(ai) / float(narms) * TAU + 0.2
			var d := Vector3(cos(aa), 0.0, sin(aa))
			var y0 := hc * (0.34 + 0.14 * float(ai % 3))
			var arm_r := (0.55 + 0.18 * float(ai % 2)) * sc
			OrganicLoft.append_tube_to_st(st, [
				Vector3(0.0, y0, 0.0), d * arm_r + Vector3(0.0, y0 + 0.12 * sc, 0.0), d * arm_r + Vector3(0.0, hc * 0.96, 0.0)
			], [0.11 * sc, 0.10 * sc, 0.08 * sc], [cs * 0.85, cs, cs * 1.1], 8, 2)

	elif sp in ["saffroniris", "stairlily", "whorlferula", "pagodarhubarb", "treadbistort"]:
		# Whorled flowering spikes & prized purple-and-gold `saffroniris` crocus clumps!
		var is_saf := (sp == "saffroniris")
		var is_rhu := (sp == "pagodarhubarb")
		var h_st := (0.48 if is_saf else (1.55 if is_rhu else 1.25)) * sc
		var c_lf := OrganicLoft.srgb(0.20, 0.42, 0.16)
		var c_fl := OrganicLoft.srgb(0.54, 0.18, 0.72) if is_saf else (
			OrganicLoft.srgb(0.84, 0.68, 0.16) if sp == "whorlferula" else (
			OrganicLoft.srgb(0.82, 0.78, 0.64) if is_rhu else OrganicLoft.srgb(0.82, 0.36, 0.44)))
		for li: int in range(7 + stg * 2):
			var la := float(li) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3.ZERO, Vector3(cos(la), 0.0, sin(la)), (0.34 if is_saf else 0.58) * sc, (0.06 if is_saf else 0.22) * sc, 0.32 * sc, 0.12 * sc, c_lf * 0.8, c_lf)
		if stg >= 1:
			OrganicLoft.append_tube_to_st(st, [Vector3(0.0, -0.04, 0.0), Vector3(0.0, h_st, 0.0)], [0.05 * sc, 0.025 * sc], [c_lf, c_fl], 7, 1)
			var nw := 1 if is_saf else (2 + mini(stg, 2))
			for wi2: int in range(nw):
				var wy2 := h_st * lerpf(0.52, 0.96, float(wi2) / float(maxi(1, nw - 1)))
				OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, wy2, 0.0), (0.18 if is_saf else 0.32) * sc, 0.12 * sc, c_fl * 0.8, c_fl, salt + wi2 * 13, 6)
			if is_saf:
				# Vivid scarlet-gold saffron stigma threads inside the purple crocus cup!
				var c_stig := OrganicLoft.srgb(0.92, 0.24, 0.06)
				for si2: int in range(3):
					var sa := float(si2) * TAU / 3.0
					OrganicLoft.append_blade_or_petal_to_st(st, Vector3(0.0, h_st * 0.92, 0.0), Vector3(cos(sa), 0.0, sin(sa)), 0.13 * sc, 0.025 * sc, 0.08 * sc, 0.02 * sc, c_stig, c_stig)

	elif sp in ["stepmoss", "stackcushion", "bandlichen", "tufarosette", "beddinghouseleek", "stepastragalus"]:
		var is_lich := (sp == "bandlichen")
		var is_moss := (sp == "stepmoss")
		var c0 := OrganicLoft.srgb(0.42, 0.16, 0.36) if is_lich else (
			OrganicLoft.srgb(0.24, 0.46, 0.20) if is_moss else OrganicLoft.srgb(0.28, 0.38, 0.22))
		var c1 := OrganicLoft.srgb(0.64, 0.26, 0.54) if is_lich else (
			OrganicLoft.srgb(0.46, 0.64, 0.30) if is_moss else OrganicLoft.srgb(0.48, 0.56, 0.34))
		OrganicLoft.append_foliage_cluster_to_st(st, Vector3(0.0, 0.07 * sc, 0.0), 0.52 * sc, (0.08 if is_lich else 0.22) * sc, c0, c1, salt, 7)

	else:
		# `ladderreed`, `ledgeheath`, `tiersage`, `tiergrass`, `pagodabush`, `collaredagave`, `miststepfern`
		var is_ag := (sp == "collaredagave")
		var is_rd := (sp == "ladderreed")
		var nb := 10 + stg * 3
		var ca := OrganicLoft.srgb(0.22, 0.38, 0.24) if is_ag else (OrganicLoft.srgb(0.24, 0.44, 0.18) if is_rd else OrganicLoft.srgb(0.32, 0.40, 0.22))
		var cb2 := OrganicLoft.srgb(0.44, 0.60, 0.42) if is_ag else (OrganicLoft.srgb(0.48, 0.64, 0.26) if is_rd else OrganicLoft.srgb(0.56, 0.58, 0.32))
		var bl_l := (1.35 if is_rd else (0.85 if is_ag else 0.56)) * sc
		var bl_w := (0.20 if is_ag else 0.09) * sc
		for bi2: int in range(nb):
			var a2 := float(bi2) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(st, Vector3.ZERO, Vector3(cos(a2), 0.0, sin(a2)), bl_l * 0.62, bl_w, bl_l * 0.75, 0.18 * sc, ca, cb2)

	st.generate_tangents()
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
	return mesh


static func build_landforms_culture_and_trade(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	coyote_kit: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "TiersLandformsAndCoyoteSites"
	parent.add_child(grp)

	var travertine_pools := 0
	var shore_stacks := 0
	var waterfall_built := 0
	var buildings_placed := 0
	var trade_placed := 0
	var flood_stream_mi: MeshInstance3D = null
	var flood_base_y := 1589.45

	if station_id == "lake":
		# 1a. 7 Smooth 48-seg Cream `stepmoss` Travertine Rimstone Terrace Pools stepping down to Lake of the Tiers!
		var pool_specs := [
			[-26.0, -52.0, 7.6], [-12.0, -44.0, 8.8], [-32.0, -36.0, 6.8], [-16.0, -28.0, 9.4],
			[-4.0, -38.0, 6.2], [-24.0, -20.0, 8.2], [-8.0, -20.0, 7.0],
		]
		for ps: Array in pool_specs:
			_build_travertine_rimstone_pool(grp, sampler, float(ps[0]), float(ps[1]), float(ps[2]), mats["travertine_rim"] as Material, mats["water_clear"] as Material)
			travertine_pools += 1
			avoid_2d.append(Vector3(float(ps[0]), float(ps[1]), float(ps[2]) + 2.5))

		# 1b. 5 Columnar-Basalt Shore Stacks rising proudly from the sapphire lake (`-6 m` embedded bases!)
		for st_rec: Array in [[-74.0, 12.0, 6.5, 19.0], [-28.0, 34.0, 7.8, 24.0], [22.0, 26.0, 6.2, 17.5], [56.0, -4.0, 5.4, 15.0], [116.0, 32.0, 7.0, 21.0]]:
			var sx := float(st_rec[0])
			var sz := float(st_rec[1])
			var sr := float(st_rec[2])
			var sh := float(st_rec[3])
			var bed_y := float(sampler.call("terrain_h", sx, sz))
			var smi := MeshInstance3D.new()
			smi.name = "BlackStepShoreStack_%d" % shore_stacks
			smi.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(sr * 1.4, sh + (1150.0 - bed_y) + 6.0, sr * 1.25), 0.14, mats["black_basalt"] as Material, 811 + shore_stacks)
			smi.position = Vector3(sx, bed_y - 5.5, sz)
			smi.rotation.y = float(shore_stacks) * 0.9
			grp.add_child(smi)
			shore_stacks += 1
			avoid_2d.append(Vector3(sx, sz, sr + 3.0))

	elif station_id == "canyon":
		# King's Tufa Spring Grotto & Cyclic Flash-Flood Creek Ribbon (`TIERS_FLOOD`)!
		flood_stream_mi = _build_canyon_stream_ribbon(grp, flood_base_y, mats.get("flood_water", mats["water_clear"]) as Material)
		var grotto := MeshInstance3D.new()
		grotto.name = "KingsTufaSpringGrotto"
		grotto.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(11.0, 7.5, 9.5), 0.18, mats["travertine_rim"] as Material, 841)
		var gy := float(sampler.call("terrain_h", -22.0, 14.0))
		grotto.position = Vector3(-22.0, gy - 4.5, 14.0)
		grp.add_child(grotto)
		avoid_2d.append(Vector3(-22.0, 14.0, 8.5))

	elif station_id == "lip":
		# Monumental 911 m Great Lip Curtain Waterfall plunging from `+1,180 m` Black-Step Sill into `+269 m` `Am` Rainforest Plunge Pool!
		_build_911m_great_lip_waterfall(grp, sampler, -8.0, -24.0, 198.0, mats["waterfall_sheet"] as Material, mats["water_clear"] as Material, mats["black_basalt"] as Material, mats["steam_mist"] as Material)
		waterfall_built = 1
		avoid_2d.append(Vector3(-8.0, -22.0, 22.0))
		avoid_2d.append(Vector3(-8.0, 198.0, 38.0))

	# 2. Hydrated `coyote.glb` Kingdom Architecture (`0` untextured white surfaces!)
	var b_specs: Array = []
	if station_id == "lake":
		b_specs = [
			["cy_lake_house#0", 78.0, 8.0, -0.85],
			["cy_lake_house#0", 92.0, 16.0, -1.20],
			["cy_fish_weir#0", 66.0, 14.0, -0.45],
			["cy_reed_boat#0", 60.0, 4.0, 0.35],
			["cy_terrace_wall#0", 84.0, -4.0, 0.15],
		]
	elif station_id == "canyon":
		b_specs = [
			["cy_spring_hall#0", -18.0, 24.0, 0.08],
			["cy_council#0", 4.0, 26.0, -0.10],
			["cy_treasury#0", 24.0, 28.0, -0.18],
			["cy_ledge_rich#0", -8.0, 46.0, 0.05],
			["cy_ledge_mid#0", 16.0, 48.0, -0.05],
			["cy_stair_lane#0", 4.0, 36.0, 0.0],
			["cy_rock_facade#0", -32.0, 44.0, 0.12],
			["cy_carved_band#0", 34.0, 46.0, -0.15],
		]
	elif station_id == "lip":
		b_specs = [
			["cy_runner_shrine#0", 34.0, -46.0, -0.65],
			["cy_runners_post#0", 48.0, -54.0, -0.45],
			["cy_milestone#0", 24.0, -38.0, -0.80],
		]
	elif station_id == "tread":
		b_specs = [
			["cy_tipi_m#0", 28.0, -34.0, 0.45],
			["cy_tipi_s#0", 40.0, -28.0, -0.35],
			["cy_fold#0", 16.0, -44.0, 0.15],
			["cy_ostrich_pen#0", 18.0, -26.0, -0.20],
		]

	var camp_anchor := Vector2(36.0, -28.0)
	for bi: int in range(b_specs.size()):
		var br: Array = b_specs[bi]
		var pid := str(br[0])
		var bx := float(br[1])
		var bz := float(br[2])
		var byaw := float(br[3])
		var inst := KitPbrHydrator.spawn_seated_kit_proto(grp, coyote_kit, pid, "TiersCoyote_%s_%d" % [station_id, bi], bx, bz, byaw, 1.0, sampler, mats["red_sandstone"] as Material)
		if inst != null:
			buildings_placed += 1
			avoid_2d.append(Vector3(bx, bz, 9.0))
			if buildings_placed == 1:
				camp_anchor = Vector2(bx, bz)

	# 3. 5 Canonical Tiers 1K-PBR Trade Goods + Non-ASCII `KScript` Stone Stele (`0` English Label3Ds!)
	trade_placed = _spawn_trade_goods_and_plaque(grp, sampler, camp_anchor, station_id, mats)
	avoid_2d.append(Vector3(camp_anchor.x - 7.5, camp_anchor.y - 6.5, 7.5))

	return {
		"travertine_pools": travertine_pools,
		"shore_stacks": shore_stacks,
		"waterfall_built": waterfall_built,
		"buildings_placed": buildings_placed,
		"trade_cargo_placed": trade_placed,
		"flood_stream_mi": flood_stream_mi,
		"flood_base_y": flood_base_y,
	}


static func _build_travertine_rimstone_pool(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	cz: float,
	rad: float,
	rim_mat: Material,
	water_mat: Material
) -> void:
	var gy := float(sampler.call("terrain_h", cx, cz))
	var lo_y := gy
	for ki: int in range(8):
		var ka := float(ki) * TAU / 8.0
		lo_y = minf(lo_y, float(sampler.call("terrain_h", cx + cos(ka) * rad, cz + sin(ka) * rad)))
	var rim_top := gy + 0.42

	# Smooth 48-seg cream travertine rimstone dam wall deeply seated `-1.8 m` below `lo_y` (`0` floating pool lips!)
	var rim_cyl := CylinderMesh.new()
	rim_cyl.top_radius = rad + 0.55
	rim_cyl.bottom_radius = rad + 1.35
	var h_cyl := (rim_top - (lo_y - 1.8))
	rim_cyl.height = h_cyl
	rim_cyl.radial_segments = 48
	var r_mi := MeshInstance3D.new()
	r_mi.name = "TravertineRimstoneDam"
	r_mi.mesh = rim_cyl
	r_mi.material_override = rim_mat
	r_mi.position = Vector3(cx, rim_top - h_cyl * 0.5, cz)
	parent.add_child(r_mi)

	# Smooth 48-seg turquoise mineral water mirror recessed `0.07 m` inside rimstone lip (`0` Z-fight!)
	var w_cyl := CylinderMesh.new()
	w_cyl.top_radius = rad - 0.15
	w_cyl.bottom_radius = rad - 0.15
	w_cyl.height = 0.08
	w_cyl.radial_segments = 48
	var w_mi := MeshInstance3D.new()
	w_mi.name = "TravertinePoolMirror"
	w_mi.mesh = w_cyl
	w_mi.material_override = water_mat
	w_mi.position = Vector3(cx, rim_top + 0.03, cz)
	parent.add_child(w_mi)


static func _build_canyon_stream_ribbon(parent: Node3D, wy: float, flood_mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ns := 120
	var nw := 12
	var grid: Array = []
	var uvs: Array = []
	for i: int in range(ns + 1):
		var t := float(i) / float(ns)
		var px := lerpf(-314.0, 314.0, t)
		var cz := 14.0 * sin(px * 0.010)
		var sy := wy
		var row: Array[Vector3] = []
		var urow: Array[Vector2] = []
		for j: int in range(nw + 1):
			var v := float(j) / float(nw)
			var u := (v - 0.5) * 2.0
			row.append(Vector3(px, sy, cz + u * 22.0))
			urow.append(Vector2(t * 28.0, v))
		grid.append(row)
		uvs.append(urow)
	for i2: int in range(ns):
		for j2: int in range(nw):
			var pts: Array[Vector3] = [
				grid[i2][j2], grid[i2][j2 + 1], grid[i2 + 1][j2],
				grid[i2 + 1][j2], grid[i2][j2 + 1], grid[i2 + 1][j2 + 1],
			]
			var uvp: Array[Vector2] = [
				uvs[i2][j2], uvs[i2][j2 + 1], uvs[i2 + 1][j2],
				uvs[i2 + 1][j2], uvs[i2][j2 + 1], uvs[i2 + 1][j2 + 1],
			]
			for k: int in range(6):
				st.set_normal(Vector3.UP)
				st.set_uv(uvp[k])
				st.add_vertex(pts[k])
	var mi := MeshInstance3D.new()
	mi.name = "CoyoteCanyonFlashFloodStream"
	mi.mesh = st.commit()
	mi.material_override = flood_mat
	mi.visible = false
	parent.add_child(mi)
	return mi


static func _build_911m_great_lip_waterfall(
	parent: Node3D,
	sampler: RefCounted,
	cx: float,
	lip_z: float,
	pool_z: float,
	fall_mat: Material,
	pool_mat: Material,
	basalt_mat: Material,
	mist_mat: Material
) -> void:
	var top_y := float(sampler.call("water_h", cx, lip_z - 12.0))
	if top_y < -5000.0:
		top_y = float(sampler.call("terrain_h", cx, lip_z - 12.0)) - 1.2
	var bot_y := 268.2

	# Columnar-basalt sill notch jaws anchoring the river takeoff (`0` waterfall from thin air!)
	for sgn: float in [-1.0, 1.0]:
		var jaw := MeshInstance3D.new()
		jaw.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(11.0, 22.0, 20.0), 0.15, basalt_mat, 861 + int(sgn + 2.0))
		jaw.position = Vector3(cx + sgn * 10.5, top_y - 14.0, lip_z)
		parent.add_child(jaw)

	# Continuous 56-row parabolic 911 m waterfall curtain draped proud (`+Z`) of the stepped basalt escarpment!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ny := 56
	var nx := 12
	var grid: Array = []
	var cw := Color.WHITE
	var prev_z := lip_z
	for iy: int in range(ny + 1):
		var v := float(iy) / float(ny)
		var py := lerpf(top_y, bot_y - 2.0, v)
		var para_z := lerpf(lip_z, pool_z - 4.0, pow(v, 0.62))
		var cliff_z := lip_z
		for si: int in range(28):
			var zs := lerpf(lip_z - 4.0, pool_z, float(si) / 27.0)
			var th_s := maxf(
				float(sampler.call("terrain_h", cx, zs)),
				maxf(float(sampler.call("terrain_h", cx - 7.0, zs)), float(sampler.call("terrain_h", cx + 7.0, zs)))
			)
			if th_s >= py - 2.5:
				cliff_z = maxf(cliff_z, zs + 3.2)
		var pz := maxf(prev_z, maxf(para_z, cliff_z))
		prev_z = pz
		var half_w := lerpf(6.5, 13.5, v)
		var row: Array = []
		for ix: int in range(nx + 1):
			var u := float(ix) / float(nx)
			var px := cx + (u - 0.5) * 2.0 * half_w
			var billow := sin(u * PI) * (1.8 + 2.4 * sin(v * PI))
			var nrm := Vector3((u - 0.5) * 0.35, 0.22, 0.91).normalized()
			row.append([Vector3(px, py, pz + billow), nrm, Vector2(u * 2.5, v * 22.0), cw])
		grid.append(row)
	for iy2: int in range(ny):
		for ix2: int in range(nx):
			OrganicLoft._tri(st, grid[iy2][ix2], grid[iy2 + 1][ix2], grid[iy2][ix2 + 1])
			OrganicLoft._tri(st, grid[iy2][ix2 + 1], grid[iy2 + 1][ix2], grid[iy2 + 1][ix2 + 1])
	st.generate_tangents()
	var f_mi := MeshInstance3D.new()
	f_mi.name = "GreatLip911mWaterfallCurtain"
	f_mi.mesh = st.commit()
	f_mi.material_override = fall_mat
	parent.add_child(f_mi)

	# Smooth 48-seg rainforest plunge pool disc + soft radial spray-mist plumes at +269 m!
	var cyl := CylinderMesh.new()
	cyl.top_radius = 32.0
	cyl.bottom_radius = 32.0
	cyl.height = 0.12
	cyl.radial_segments = 48
	var p_mi := MeshInstance3D.new()
	p_mi.name = "GreatLipPlungePoolDisc"
	p_mi.mesh = cyl
	p_mi.material_override = pool_mat
	p_mi.position = Vector3(cx, bot_y + 0.06, pool_z)
	parent.add_child(p_mi)

	var gp := GPUParticles3D.new()
	gp.position = Vector3(cx, bot_y + 4.5, pool_z - 4.0)
	gp.amount = 36
	gp.lifetime = 4.2
	gp.preprocess = 2.0
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 12.0
	pm.direction = Vector3(0.08, 1.0, 0.42)
	pm.spread = 36.0
	pm.initial_velocity_min = 2.2
	pm.initial_velocity_max = 4.8
	pm.gravity = Vector3(0.0, 0.30, 0.35)
	pm.scale_min = 7.0
	pm.scale_max = 15.0
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.75, 1.0])
	grad.colors = PackedColorArray([
		Color(0.90, 0.93, 0.96, 0.0),
		Color(0.92, 0.95, 0.97, 0.30),
		Color(0.90, 0.93, 0.96, 0.14),
		Color(0.88, 0.91, 0.95, 0.0),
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


static func _spawn_trade_goods_and_plaque(
	parent: Node3D,
	sampler: RefCounted,
	anchor: Vector2,
	station_id: String,
	mats: Dictionary
) -> int:
	## 5 Canonical Coyote Kingdom Tiers Trade Goods:
	##   1. `saffron_stigma_bales`       2. `bandlichen_orchil_dye_vats`
	##   3. `ostrich_plume_bundles`      4. `red_step_copper_ingots`
	##   5. `tier_floor_salt_blocks`
	var specs := [
		["saffron_stigma_bales", Vector3(0.86, 0.56, 0.68), "trade_saffron"],
		["bandlichen_orchil_dye_vats", Vector3(0.68, 0.82, 0.68), "trade_orchil"],
		["ostrich_plume_bundles", Vector3(1.12, 0.48, 0.64), "travertine_rim"],
		["red_step_copper_ingots", Vector3(0.82, 0.44, 0.58), "trade_copper"],
		["tier_floor_salt_blocks", Vector3(0.76, 0.64, 0.76), "travertine_rim"],
	]
	var placed := 0
	var cx := anchor.x - 8.0
	var cz := anchor.y - 6.5
	for ti: int in range(specs.size()):
		var ts: Array = specs[ti]
		var px := cx + float(ti % 3) * 1.75
		var pz := cz + float(ti / 3) * 1.65
		var py := float(sampler.call("terrain_h", px, pz))
		if float(sampler.call("water_h", px, pz)) > py - 0.2:
			pz -= 12.0
			py = float(sampler.call("terrain_h", px, pz))
		var mi := MeshInstance3D.new()
		mi.name = "TiersTradeGood_" + str(ts[0])
		mi.mesh = OrganicLoft.build_bevelled_rock_mesh(ts[1] as Vector3, 0.06, mats[str(ts[2])] as Material, 881 + ti)
		mi.position = Vector3(px, py - 0.06, pz)
		mi.rotation.y = float(ti) * 0.55
		parent.add_child(mi)
		placed += 1

	var sx := cx - 2.2
	var sz := cz + 0.8
	var sy := float(sampler.call("terrain_h", sx, sz))
	var stele := MeshInstance3D.new()
	stele.name = "CoyoteTiersKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.72, 1.56, 0.34), 0.05, mats["red_sandstone"] as Material, 899)
	stele.position = Vector3(sx, sy - 0.16, sz)
	parent.add_child(stele)
	if KScript != null:
		var qm_p := QuadMesh.new()
		qm_p.size = Vector2(0.54, 0.30)
		var pmi := MeshInstance3D.new()
		pmi.mesh = qm_p
		pmi.material_override = KScript.qori_plaque_mat("kura pata " + station_id)
		pmi.position = Vector3(sx, sy + 0.98, sz + 0.19)
		parent.add_child(pmi)
	return placed


static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	protos: Dictionary,
	avoid_2d: Array
) -> Dictionary:
	var grp := Node3D.new()
	grp.name = "TiersFloraGuilds"
	parent.add_child(grp)

	var rng := KRand.Stream.new(0x54494552 + station_id.hash())
	var xforms_by_sp: Dictionary = {}
	for sp: String in SPECIES_LIST:
		xforms_by_sp[sp] = [[], [], [], [], []]

	var stage_totals: Array[int] = [0, 0, 0, 0, 0]
	var total_flora := 0
	var saffron_count := 0

	var allowed: Array[String] = []
	if station_id == "lake":
		allowed = [
			"shelfoak", "pagodacornel", "whorlpine", "terracesumac", "ladderreed",
			"stepmoss", "saffroniris", "stairlily", "tiergrass", "tiersage",
			"tufarosette", "whorlferula", "pagodabush", "bandlichen",
		]
	elif station_id == "canyon":
		allowed = [
			"shelfoak", "whorlpine", "candelabra", "stepjuniper", "terracesumac",
			"collaredagave", "tufarosette", "beddinghouseleek", "saffroniris",
			"tiersage", "tiergrass", "bandlichen", "ledgeheath", "stairlily",
		]
	elif station_id == "lip":
		allowed = [
			"steppalm", "shelfoak", "pagodacornel", "whorlpine", "miststepfern",
			"ladderreed", "stepmoss", "stairlily", "tufarosette", "tiergrass",
			"pagodabush", "ledgeheath",
		]
	else:
		# `tread` (+4,637 m Dsc cold desert): hardy high-step cushions, junipers, pagoda-rhubarb & bistort (`0` palms/tree-ferns!)
		allowed = [
			"stepjuniper", "stackcushion", "pagodarhubarb", "treadbistort",
			"stepastragalus", "beddinghouseleek", "bandlichen", "ledgeheath",
			"tiersage", "tiergrass",
		]

	var n_Attempts := 1650 if station_id != "tread" else 1180
	for _i: int in range(n_Attempts):
		var px := (rng.next() * 2.0 - 1.0) * 276.0
		var pz := (rng.next() * 2.0 - 1.0) * 276.0
		var bad := false
		for av: Vector3 in avoid_2d:
			if Vector2(px - av.x, pz - av.y).length() < av.z:
				bad = true
				break
		if bad:
			continue

		var py := float(sampler.call("terrain_h", px, pz))
		var wy := float(sampler.call("water_h", px, pz))
		if wy > py - 0.08:
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", px, pz, 2.0)
		if nrm.y < 0.56:
			continue

		var sp := allowed[int(rng.next() * float(allowed.size())) % allowed.size()]
		# Elevation-zone fidelity on `lip`: `steppalm` & `miststepfern` thrive in the +269 m spray rainforest (`py < 360 m`)!
		if station_id == "lip":
			if py < 360.0 and rng.next() < 0.72:
				sp = ["steppalm", "miststepfern", "ladderreed", "stepmoss", "stairlily"][int(rng.next() * 5.0) % 5]
			elif py > 1100.0 and sp == "steppalm":
				sp = "shelfoak"

		var stg := mini(4, int(floor(pow(rng.next(), 0.84) * 5.0)))
		var sc := 0.86 + 0.30 * rng.next()
		var yaw := rng.next() * TAU
		var align_w := 0.08 if sp in ["shelfoak", "whorlpine", "pagodacornel", "steppalm", "candelabra"] else 0.30
		((xforms_by_sp[sp] as Array)[stg] as Array).append(_grounded_xform(px, py - 0.05, pz, nrm, yaw, sc, align_w))
		stage_totals[stg] += 1
		total_flora += 1
		if sp == "saffroniris":
			saffron_count += 1

	var species_present := 0
	for sp2: String in SPECIES_LIST:
		var any_sp := false
		var st_arr: Array = xforms_by_sp[sp2]
		var meshes: Array = protos[sp2]
		for stg2: int in range(5):
			var xf_list: Array = st_arr[stg2]
			if xf_list.is_empty():
				continue
			any_sp = true
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = meshes[stg2] as Mesh
			mm.instance_count = xf_list.size()
			for idx: int in range(xf_list.size()):
				mm.set_instance_transform(idx, xf_list[idx] as Transform3D)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "TrFlora_%s_s%d" % [sp2, stg2]
			mmi.multimesh = mm
			grp.add_child(mmi)
		if any_sp:
			species_present += 1

	return {
		"total_flora": total_flora,
		"species_present": species_present,
		"stage_totals": stage_totals,
		"saffron_count": saffron_count,
	}
