extends RefCounted
## GODSTEP 5-STAGE FLORA (`27` SPECIES INCL. 3-GUY-ROOTED `redstalk`, STEPPE/HALOPHYTE/METALLOPHYTE
## GUILDS, DARK-GROWN `alecap` CAVE BEDS & MIRROR-CHIRALITY `shighlands` SPIRAL FOREST) + GEOLOGICAL
## LANDFORMS (SPARKLING TITANIUM-FILMED AURA GEODES, INFLATED TUMULI, `tube_god_07` LAVA-TUBE CAVE
## MOUTH & HORNITOS, AND 22 m WESTERN-AUSTRALIA RED IRONSTONE/KAOLIN BREAKAWAY MESAS)
## (`godot/godstep/gp_flora_and_landforms.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KLPlantSwap := preload("res://krator/lplant/lplant_swap.gd")

const ALL_SPECIES: Array[String] = [
	# Iconic farmed & seep native crop (strictly `wet >= 0.55`!) (1)
	"redstalk",
	# 17 Steppe, metallophyte, scoria, north-aspect & halophyte species
	"endolith", "ilmenitecup", "mossmat", "scoriacushion", "steppegrass",
	"tibasaltfern", "dunereed", "tumulusthorn", "geodewort", "partingsedge",
	"playasaltbush", "glasswort", "alkaligrass", "breakawaymulga", "lateriteheath",
	"desertspinifex", "kaolincrust",
	# `rille` dark-grown cave fungus (1)
	"alecap",
	# `wall` 5-stage `shighlands` spiral cloud-forest guild (with right `+1` & mirror `-1` chirality!) (8)
	"coilbark_r", "coilbark_l", "volute_r", "volute_l",
	"trumpet_spiral", "frill_spiral", "crozier_fern", "screwpine_spiral",
]

const SPIRAL_WALL_SPECIES: Array[String] = [
	"coilbark_r", "coilbark_l", "volute_r", "volute_l",
	"trumpet_spiral", "frill_spiral", "crozier_fern", "screwpine_spiral",
]
const HALOPHYTE_SPECIES: Array[String] = ["playasaltbush", "glasswort", "alkaligrass"]
const REDLANDS_SCRUB_SPECIES: Array[String] = ["breakawaymulga", "lateriteheath", "desertspinifex", "kaolincrust"]
const STAGE_SCALES: Array[float] = [0.24, 0.45, 0.68, 0.92, 1.18]


static func build_species_stage_mesh(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var sc := STAGE_SCALES[clampi(stage_idx, 0, 4)]

	# 1. `redstalk` (*Redostalcos*): 3-guy-rooted crimson native funnel stalk (`wet >= 0.55` ONLY!)
	if sp == "redstalk":
		var st_r := SurfaceTool.new()
		st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
		var h_r := 2.35 * sc
		var r_s := 0.085 * sc
		var c_base := Color(0.42, 0.09, 0.10)
		var c_crimson := Color(0.82, 0.16, 0.16)
		var c_lip := Color(0.94, 0.28, 0.22)
		# Central fleshy heat/water stalk
		OrganicLoft.append_tube_to_st(
			st_r,
			[Vector3(0.0, -0.25, 0.0), Vector3(0.0, h_r * 0.48, 0.0), Vector3(0.0, h_r * 0.88, 0.0)],
			[r_s * 1.15, r_s * 0.92, r_s * 1.35],
			[c_base, c_crimson, c_lip],
			12, 2
		)
		# Canonical 3 radial guy-roots anchoring the stalk at 120 deg intervals!
		for gi: int in range(3):
			var ga := float(gi) * TAU / 3.0 + 0.35
			OrganicLoft.append_tube_to_st(
				st_r,
				[
					Vector3(0.0, h_r * 0.36, 0.0),
					Vector3(cos(ga) * 0.28 * sc, h_r * 0.14, sin(ga) * 0.28 * sc),
					Vector3(cos(ga) * 0.48 * sc, -0.22, sin(ga) * 0.48 * sc),
				],
				[r_s * 0.52, r_s * 0.42, r_s * 0.30],
				[c_crimson, c_base, c_base * 0.8],
				8, 2
			)
		# Pleated crimson funnel crown
		var n_pleats := 10 + stage_idx * 2
		for pi: int in range(n_pleats):
			var pa := float(pi) / float(n_pleats) * TAU
			OrganicLoft.append_blade_or_petal_to_st(
				st_r,
				Vector3(cos(pa) * r_s * 0.8, h_r * 0.84, sin(pa) * r_s * 0.8),
				Vector3(cos(pa), 0.0, sin(pa)),
				0.52 * sc, 0.15 * sc, 0.32 * sc, 0.08 * sc,
				c_crimson, c_lip
			)
		st_r.generate_tangents()
		var mr := st_r.commit()
		if mats.has("xeno_flesh") and mr.get_surface_count() > 0:
			mr.surface_set_material(0, mats["xeno_flesh"])
		return mr

	# 2. `alecap`: Pale ivory-amber ribbed lava-tube fermentation fungus clusters (`rille` `tube_god_07` cave!)
	if sp == "alecap":
		var st_a := SurfaceTool.new()
		st_a.begin(Mesh.PRIMITIVE_TRIANGLES)
		var n_caps := 2 + stage_idx
		for ci: int in range(n_caps):
			var ca := float(ci) * 2.2
			var off := Vector3(cos(ca) * 0.16 * float(ci > 0) * sc, 0.0, sin(ca) * 0.16 * float(ci > 0) * sc)
			var ch := (0.48 - 0.06 * float(ci % 3)) * sc
			var cr := (0.24 - 0.03 * float(ci % 2)) * sc
			OrganicLoft.append_tube_to_st(
				st_a,
				[off + Vector3(0.0, -0.14, 0.0), off + Vector3(0.0, ch * 0.72, 0.0), off + Vector3(0.0, ch, 0.0)],
				[cr * 0.38, cr * 0.32, cr * 1.05],
				[Color(0.68, 0.62, 0.50), Color(0.82, 0.75, 0.60), Color(0.76, 0.56, 0.32)],
				12, 2
			)
			OrganicLoft.append_foliage_cluster_to_st(
				st_a, off + Vector3(0.0, ch, 0.0), cr * 1.15, cr * 0.42,
				Color(0.72, 0.58, 0.36), Color(0.88, 0.78, 0.58), 53 + ci, 4
			)
		st_a.generate_tangents()
		var ma := st_a.commit()
		if mats.has("xeno_flesh") and ma.get_surface_count() > 0:
			ma.surface_set_material(0, mats["xeno_flesh"])
		return ma

	# 3. `wall` 5-Stage Spiral Cloud-Forest Guild (`coilbark_r/l`, `volute_r/l`, `trumpet_spiral`, `frill_spiral`, `crozier_fern`, `screwpine_spiral`)
	if sp in SPIRAL_WALL_SPECIES:
		var chir := -1.0 if sp.ends_with("_l") else 1.0
		var is_tall := sp in ["coilbark_r", "coilbark_l", "volute_r", "volute_l", "trumpet_spiral", "screwpine_spiral"]
		var h_sp := (7.6 if is_tall else 2.8) * sc
		var r_sp := (0.26 if is_tall else 0.12) * sc
		var st_sw := SurfaceTool.new()
		st_sw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_sl := SurfaceTool.new()
		st_sl.begin(Mesh.PRIMITIVE_TRIANGLES)

		# Helical spiral trunk (`chir = +1.0` right-handed vs `chir = -1.0` mirror-handed on Godstep wall!)
		var pts_h: Array[Vector3] = []
		var rads_h: Array[float] = []
		var cols_h: Array[Color] = []
		var n_pts := 8
		for hi: int in range(n_pts):
			var u := float(hi) / float(n_pts - 1)
			var ang_h := chir * u * TAU * 1.35
			var helix_r := (0.28 if is_tall else 0.18) * sc * sin(u * PI)
			pts_h.append(Vector3(cos(ang_h) * helix_r, -0.35 + (h_sp + 0.35) * u, sin(ang_h) * helix_r))
			rads_h.append(r_sp * lerpf(1.32, 0.28, u))
			cols_h.append(Color(0.38, 0.28, 0.22).lerp(Color(0.48, 0.36, 0.28), u))
		OrganicLoft.append_tube_to_st(st_sw, pts_h, rads_h, cols_h, 12, 2)

		# Spiral-whorled foliage / crozier / trumpet arms ascending with exact `chir` handedness!
		var n_arms := 4 + stage_idx * 2
		for ai: int in range(n_arms):
			var ua := lerpf(0.35, 0.98, float(ai) / float(maxi(1, n_arms - 1)))
			var aa := chir * float(ai) * 1.18
			var y_a := h_sp * ua
			var arm_len := (1.85 if is_tall else 0.95) * sc * (1.15 - 0.45 * ua)
			var mid_a := Vector3(cos(aa) * arm_len * 0.55, y_a + arm_len * 0.22, sin(aa) * arm_len * 0.55)
			var tip_a := Vector3(cos(aa + chir * 0.55) * arm_len, y_a + arm_len * 0.38, sin(aa + chir * 0.55) * arm_len)
			OrganicLoft.append_tube_to_st(
				st_sw,
				[Vector3(0.0, y_a, 0.0), mid_a, tip_a],
				[r_sp * 0.42, r_sp * 0.25, r_sp * 0.12],
				[Color(0.40, 0.30, 0.24), Color(0.44, 0.34, 0.26), Color(0.44, 0.34, 0.26)],
				8, 2
			)
			var c_i := Color(0.14, 0.34, 0.20)
			var c_o := Color(0.28, 0.54, 0.26)
			if sp == "trumpet_spiral":
				c_o = Color(0.56, 0.32, 0.58)
			elif sp == "frill_spiral":
				c_o = Color(0.24, 0.58, 0.48)
			OrganicLoft.append_foliage_cluster_to_st(
				st_sl, tip_a, (1.15 if is_tall else 0.56) * sc, (0.42 if is_tall else 0.28) * sc,
				c_i, c_o, 61 + ai * 7 + stage_idx, 5
			)
		st_sw.generate_tangents()
		st_sl.generate_tangents()
		var ms := st_sw.commit()
		st_sl.commit(ms)
		if mats.has("bark") and ms.get_surface_count() > 0:
			ms.surface_set_material(0, mats["bark"])
		if mats.has("foliage") and ms.get_surface_count() > 1:
			ms.surface_set_material(1, mats["foliage"])
		return ms

	# 4. `breakawaymulga` / `tumulusthorn` (arid WA redlands mulga & basalt tumulus thorn trees)
	if sp in ["breakawaymulga", "tumulusthorn"]:
		var h_m := (4.2 if sp == "breakawaymulga" else 2.4) * sc
		var r_m := 0.16 * sc
		var st_mw := SurfaceTool.new()
		st_mw.begin(Mesh.PRIMITIVE_TRIANGLES)
		var st_ml := SurfaceTool.new()
		st_ml.begin(Mesh.PRIMITIVE_TRIANGLES)
		OrganicLoft.append_tube_to_st(
			st_mw,
			[Vector3(0.0, -0.3, 0.0), Vector3(0.08 * sc, h_m * 0.45, 0.0), Vector3(-0.05 * sc, h_m * 0.86, 0.04 * sc)],
			[r_m * 1.25, r_m * 0.85, r_m * 0.35],
			[Color(0.32, 0.26, 0.22), Color(0.38, 0.32, 0.27), Color(0.38, 0.32, 0.27)],
			10, 2
		)
		for bi: int in range(3 + stage_idx):
			var ba := float(bi) * 2.39996
			var bt := Vector3(cos(ba) * 1.35 * sc, h_m * lerpf(0.58, 0.96, float(bi) / float(2 + stage_idx)), sin(ba) * 1.35 * sc)
			OrganicLoft.append_tube_to_st(st_mw, [Vector3(0.0, h_m * 0.48, 0.0), bt], [r_m * 0.42, r_m * 0.14], [Color(0.36, 0.30, 0.25), Color(0.36, 0.30, 0.25)], 8, 1)
			OrganicLoft.append_foliage_cluster_to_st(
				st_ml, bt, 0.95 * sc, 0.28 * sc,
				Color(0.24, 0.32, 0.20), Color(0.42, 0.48, 0.30), 37 + bi * 11, 5
			)
		st_mw.generate_tangents()
		st_ml.generate_tangents()
		var mm := st_mw.commit()
		st_ml.commit(mm)
		if mats.has("bark") and mm.get_surface_count() > 0:
			mm.surface_set_material(0, mats["bark"])
		if mats.has("foliage") and mm.get_surface_count() > 1:
			mm.surface_set_material(1, mats["foliage"])
		return mm

	# 5. Ground Cushions, North-Slope `mossmat`, Metallophytes (`ilmenitecup`, `endolith`, `geodewort`), Halophytes & Grasses
	var st_g := SurfaceTool.new()
	st_g.begin(Mesh.PRIMITIVE_TRIANGLES)
	if sp in ["mossmat", "endolith", "kaolincrust", "scoriacushion", "ilmenitecup", "playasaltbush", "lateriteheath"]:
		var flat_y := 0.16 if sp in ["mossmat", "endolith", "kaolincrust"] else 0.48
		var cg0 := Color(0.14, 0.38, 0.18)
		var cg1 := Color(0.26, 0.56, 0.24)
		if sp == "ilmenitecup":
			cg0 = Color(0.22, 0.24, 0.30); cg1 = Color(0.42, 0.48, 0.58)
		elif sp == "endolith":
			cg0 = Color(0.48, 0.36, 0.18); cg1 = Color(0.72, 0.54, 0.24)
		elif sp == "kaolincrust":
			cg0 = Color(0.62, 0.60, 0.54); cg1 = Color(0.80, 0.78, 0.70)
		elif sp == "playasaltbush":
			cg0 = Color(0.38, 0.46, 0.40); cg1 = Color(0.58, 0.66, 0.58)
		elif sp == "lateriteheath":
			cg0 = Color(0.32, 0.36, 0.20); cg1 = Color(0.64, 0.34, 0.24)
		OrganicLoft.append_foliage_cluster_to_st(
			st_g, Vector3(0.0, 0.08 * flat_y * sc, 0.0),
			0.46 * sc, 0.36 * flat_y * sc, cg0, cg1, (sp.hash() & 127) + stage_idx, 5
		)
	else:
		var nb2 := 8 + stage_idx * 3
		var bl2 := (0.62 if sp in ["dunereed", "partingsedge", "desertspinifex"] else 0.44) * sc
		var cb_0 := Color(0.22, 0.36, 0.18)
		var cb_1 := Color(0.46, 0.56, 0.26)
		if sp == "glasswort":
			cb_0 = Color(0.44, 0.16, 0.18); cb_1 = Color(0.74, 0.24, 0.24) # ruby succulent halophyte!
		elif sp == "desertspinifex":
			cb_1 = Color(0.66, 0.58, 0.30)
		for bi3: int in range(nb2):
			var a3 := float(bi3) * 2.39996
			OrganicLoft.append_blade_or_petal_to_st(
				st_g, Vector3(0.0, -0.04, 0.0), Vector3(cos(a3), 0.0, sin(a3)),
				bl2, 0.055 * sc, bl2 * 0.65, bl2 * 0.25, cb_0, cb_1
			)
	st_g.generate_tangents()
	var mg := st_g.commit()
	if mats.has("foliage") and mg.get_surface_count() > 0:
		mg.surface_set_material(0, mats["foliage"])
	return mg


static func build_all_prototypes(mats: Dictionary, allow_lplant: bool = true) -> Dictionary:
	var out: Dictionary = {}
	for sp: String in ALL_SPECIES:
		var arr: Array[ArrayMesh] = []
		for si: int in range(5):
			arr.append(build_species_stage_mesh(sp, si, mats))
		out[sp] = arr
	if allow_lplant:
		var lp_keys := KLPlantSwap.wanted("gp")
		if not lp_keys.is_empty():
			KLPlantSwap.swap_nested_stage_meshes(out, KLPlantSwap.keys_for(lp_keys, "gp."), "gp", 7)
	return out


static func build_aura_geode_mesh(basalt_mat: Material, crystal_mat: Material) -> ArrayMesh:
	## Cracked vesicular titanium-basalt nodule (`Surface 0`) exposing faceted titanium-filmed
	## amethyst/aura-quartz crystal prisms (`Surface 1` — legitimate mineral crystal facets!).
	var st_rock := SurfaceTool.new()
	st_rock.begin(Mesh.PRIMITIVE_TRIANGLES)
	OrganicLoft._append_organic_spheroid(
		st_rock, Vector3(0.0, 0.28, 0.0), 0.56, 0.42,
		Color(0.24, 0.23, 0.25), Color(0.34, 0.33, 0.36), 14, 8, 811
	)
	var st_cryst := SurfaceTool.new()
	st_cryst.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ci: int in range(11):
		var a := float(ci) * 2.39996
		var r := 0.08 + 0.16 * float(ci % 3) * 0.5
		var base := Vector3(cos(a) * r, 0.34, sin(a) * r + 0.10)
		var dir := Vector3(cos(a) * 0.35, 1.0, sin(a) * 0.35 + 0.30).normalized()
		var h := 0.22 + 0.10 * float(ci % 2)
		var col_b := Color(0.46, 0.26, 0.68) if (ci % 2 == 0) else Color(0.32, 0.62, 0.78)
		var col_t := Color(0.78, 0.64, 0.94)
		OrganicLoft.append_tube_to_st(
			st_cryst,
			[base - dir * 0.08, base + dir * (h * 0.72), base + dir * h],
			[0.065, 0.058, 0.004],
			[col_b, col_t, Color.WHITE],
			6, 1
		)
	st_rock.generate_tangents()
	st_cryst.generate_tangents()
	var m := st_rock.commit()
	st_cryst.commit(m)
	if basalt_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, basalt_mat)
	if crystal_mat != null and m.get_surface_count() > 1:
		m.surface_set_material(1, crystal_mat)
	return m


static func build_tube_god_07_cave_mouth(basalt_mat: Material, salt_mat: Material) -> Node3D:
	## Walkable `tube_god_07` (`26 m` span x `9.5 m` arch) collapsed lava-tube skylight & arched portal
	## on `godstep/rille`, complete with spatter hornito & pale guano/nitre floor apron!
	var root := Node3D.new()
	root.name = "TubeGod07_CollapsedRilleCaveMouth"
	# Arched basalt portal ribs (walkable clear span `14 m` wide x `7.2 m` high!)
	for zi: int in range(5):
		var z_off := -float(zi) * 4.2
		var r_arch := 8.4 - float(zi) * 0.35
		var h_arch := 7.2 - float(zi) * 0.25
		OrganicLoft.build_continuous_limb(
			root,
			[
				Vector3(-r_arch - 1.5, -1.8, z_off),
				Vector3(-r_arch * 0.82, h_arch * 0.68, z_off),
				Vector3(0.0, h_arch, z_off),
				Vector3(r_arch * 0.82, h_arch * 0.68, z_off),
				Vector3(r_arch + 1.5, -1.8, z_off),
			],
			[2.6, 2.3, 2.1, 2.3, 2.6],
			[Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE],
			basalt_mat, 14, 3
		)
	# Back cave plug wall at `z = -20 m`
	var back := MeshInstance3D.new()
	back.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(17.5, 8.8, 4.2), 0.14, basalt_mat, 829)
	back.position = Vector3(0.0, -1.2, -20.5)
	root.add_child(back)

	# Pale guano & cave-salt crust shelf along inner wall (`z = -10..-16 m`)
	var guano := MeshInstance3D.new()
	guano.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(7.5, 0.55, 6.8), 0.12, salt_mat, 839)
	guano.position = Vector3(-2.4, -0.18, -11.5)
	root.add_child(guano)

	# Adjacent rootless spatter hornito cone (`+5.8 m`) outside the tube rim
	var hornito := MeshInstance3D.new()
	hornito.name = "RootlessSpatterHornito"
	hornito.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(4.6, 5.8, 4.4), 0.20, basalt_mat, 853)
	hornito.position = Vector3(13.5, -0.8, 4.5)
	root.add_child(hornito)
	return root


static func build_breakaway_mesa_mesh(laterite_mat: Material, kaolin_mat: Material, seed_v: int = 951) -> ArrayMesh:
	## Western-Australia-style natural bedrock breakaway escarpment mesa (`0` stacked-pillow overhang!):
	##   - Surface 0 (`kaolin_mat`): Wide basal talus pediment (`r = 1.48 * R`, `y = -3.2 m`) flaring continuously up
	##     into steep radial-gully-fluted pallid white kaolin scarp walls (`y = 0 .. +14.8 m`).
	##   - Surface 1 (`laterite_mat`): Flush flat-topped brick-red ferricrete duricrust tableland cap (`y = +14.2 .. +21.5 m`)
	##     sharing the exact fluted planform perimeter so there is zero pinch/pillow seam between kaolin and laterite!
	var st_kao := SurfaceTool.new()
	st_kao.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_lat := SurfaceTool.new()
	st_lat.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rx_top := 46.0
	var rz_top := 32.0
	var n_az := 44
	var prof_kao: Array[Array] = [
		[-3.2, 1.52, 0.04],
		[1.8,  1.30, 0.08],
		[6.8,  1.14, 0.14],
		[11.6, 1.04, 0.16],
		[14.8, 0.99, 0.13],
	]
	var prof_lat: Array[Array] = [
		[14.2, 0.98, 0.12],
		[15.6, 1.03, 0.14],
		[19.8, 1.01, 0.12],
		[21.4, 0.94, 0.08],
	]

	var ring_pt := func(ang: float, y_lvl: float, r_mult: float, flute_amp: float) -> Vector3:
		var lobe := 1.0 + 0.14 * sin(ang * 2.0 + float(seed_v) * 0.13) + 0.09 * cos(ang * 3.0 - float(seed_v) * 0.27) + 0.05 * sin(ang * 5.0 + 1.1)
		var flute := 1.0 - flute_amp * (0.5 + 0.5 * sin(ang * 11.0 + sin(ang * 3.0) * 1.6 + float(seed_v)))
		var rad_k := r_mult * lobe * flute
		return Vector3(cos(ang) * rx_top * rad_k, y_lvl, sin(ang) * rz_top * rad_k)

	# Build Surface 0: Fluted pallid white kaolin pediment & scarp wall
	for ri: int in range(prof_kao.size() - 1):
		var r0: Array = prof_kao[ri]
		var r1: Array = prof_kao[ri + 1]
		for ai: int in range(n_az):
			var a0 := float(ai) / float(n_az) * TAU
			var a1 := float(ai + 1) / float(n_az) * TAU
			var p00: Vector3 = ring_pt.call(a0, float(r0[0]), float(r0[1]), float(r0[2]))
			var p10: Vector3 = ring_pt.call(a1, float(r0[0]), float(r0[1]), float(r0[2]))
			var p01: Vector3 = ring_pt.call(a0, float(r1[0]), float(r1[1]), float(r1[2]))
			var p11: Vector3 = ring_pt.call(a1, float(r1[0]), float(r1[1]), float(r1[2]))
			var nrm := (p10 - p00).cross(p01 - p00).normalized()
			if nrm.dot(Vector3(p00.x, 0.2, p00.z)) < 0.0:
				nrm = -nrm
			for vp: Vector3 in [p00, p10, p11, p00, p11, p01]:
				st_kao.set_normal(nrm)
				st_kao.set_uv(Vector2(vp.x + vp.z, vp.y) * 0.08)
				st_kao.set_color(Color.WHITE)
				st_kao.add_vertex(vp)

	# Build Surface 1: Flush brick-red ferricrete duricrust cap + flat eroded plateau top!
	for ri2: int in range(prof_lat.size() - 1):
		var l0: Array = prof_lat[ri2]
		var l1: Array = prof_lat[ri2 + 1]
		for ai2: int in range(n_az):
			var a0 := float(ai2) / float(n_az) * TAU
			var a1 := float(ai2 + 1) / float(n_az) * TAU
			var q00: Vector3 = ring_pt.call(a0, float(l0[0]), float(l0[1]), float(l0[2]))
			var q10: Vector3 = ring_pt.call(a1, float(l0[0]), float(l0[1]), float(l0[2]))
			var q01: Vector3 = ring_pt.call(a0, float(l1[0]), float(l1[1]), float(l1[2]))
			var q11: Vector3 = ring_pt.call(a1, float(l1[0]), float(l1[1]), float(l1[2]))
			var nrm2 := (q10 - q00).cross(q01 - q00).normalized()
			if nrm2.dot(Vector3(q00.x, 0.2, q00.z)) < 0.0:
				nrm2 = -nrm2
			for vq: Vector3 in [q00, q10, q11, q00, q11, q01]:
				st_lat.set_normal(nrm2)
				st_lat.set_uv(Vector2(vq.x + vq.z, vq.y) * 0.08)
				st_lat.set_color(Color.WHITE)
				st_lat.add_vertex(vq)

	var top_row: Array = prof_lat[prof_lat.size() - 1]
	var center_top := Vector3(0.0, float(top_row[0]) + 0.45, 0.0)
	for ai3: int in range(n_az):
		var a0 := float(ai3) / float(n_az) * TAU
		var a1 := float(ai3 + 1) / float(n_az) * TAU
		var t0: Vector3 = ring_pt.call(a0, float(top_row[0]), float(top_row[1]), float(top_row[2]))
		var t1: Vector3 = ring_pt.call(a1, float(top_row[0]), float(top_row[1]), float(top_row[2]))
		for vt: Vector3 in [center_top, t1, t0]:
			st_lat.set_normal(Vector3.UP)
			st_lat.set_uv(Vector2(vt.x, vt.z) * 0.06)
			st_lat.set_color(Color.WHITE)
			st_lat.add_vertex(vt)

	st_kao.generate_tangents()
	st_lat.generate_tangents()
	var m := st_kao.commit()
	if kaolin_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, kaolin_mat)
	var s_idx := m.get_surface_count()
	st_lat.commit(m)
	if laterite_mat != null and m.get_surface_count() > s_idx:
		m.surface_set_material(s_idx, laterite_mat)
	return m
