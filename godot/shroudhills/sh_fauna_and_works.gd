extends RefCounted
## SHROUDED HILLS (*SHRUDA-KHILTAE*) CAT-SIZED EUSOCIAL SHROUD-ANTS (*KHROMA-MIRA*, `28-44 cm`),
## SPLINE-WALKING `ROOT-HAMMOCK` WORKER COLUMNS, `6.0 Hz` DRUM-GALL SOLDIER RATTLE, COMPANION FAUNA,
## ROUND ZERO-PODIUM YONNI `YC1` WATCH-PLINTH & SQUALL-HOODED SMUDGE-BRAZIERS (`godot/shroudhills/sh_fauna_and_works.gd`).

const KRand := preload("res://tests/rand/krand.gd")
const KShroudhillsPhys := preload("res://krator/biome/shroudhills_phys.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const KScript := preload("res://krator/kscript_plaques.gd")

var _bridge_workers: Array[Dictionary] = []
var _gall_soldiers: Array[Dictionary] = []
var _other_fauna: Array[Dictionary] = []
var placed_fauna: Array[Dictionary] = []
var ant_mode: String = "peaceful"


func clear_state() -> void:
	_bridge_workers.clear()
	_gall_soldiers.clear()
	_other_fauna.clear()
	placed_fauna.clear()
	ant_mode = "peaceful"


static func _make_eye_mi(pos: Vector3, rad: float, eye_mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = rad
	sph.height = rad * 2.0
	sph.radial_segments = 10
	sph.rings = 6
	mi.mesh = sph
	mi.material_override = eye_mat
	mi.position = pos
	return mi


static func _build_shroud_ant_actor(is_soldier: bool, body_len_m: float, mats: Dictionary) -> Dictionary:
	## Cat-sized (`0.30-0.44 m`) 6-limbed Kratorian hexapod Shroud-Ant (*Khroma-Mira*) in `chitin.shroudant.bronze`
	## (`roughness = 0.78`, `emission_enabled = false`, 3D corneal compound eyes `roughness = 0.03`).
	var actor := Node3D.new()
	var sc := body_len_m / 0.36
	var c_d := Color(0.42, 0.24, 0.12) if not is_soldier else Color(0.52, 0.22, 0.10)
	var c_v := Color(0.22, 0.13, 0.07)

	# Continuous 3-tagma `OrganicLoft` mesosoma + petiole + metasoma gaster (`0` disconnected balls!)
	var gaster_torso := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.12 * sc, -0.22 * sc), 0.03 * sc, 0.03 * sc, 0.02 * sc, c_d, c_v],
		[Vector3(0.0, 0.14 * sc, -0.14 * sc), 0.095 * sc, 0.088 * sc, 0.072 * sc, c_d * 1.1, c_v],
		[Vector3(0.0, 0.12 * sc, -0.04 * sc), 0.028 * sc, 0.028 * sc, 0.024 * sc, c_v, c_v], # constricted petiole waist!
		[Vector3(0.0, 0.13 * sc, 0.05 * sc), 0.064 * sc, 0.062 * sc, 0.052 * sc, c_d, c_v],
		[Vector3(0.0, 0.14 * sc, 0.13 * sc), 0.046 * sc, 0.045 * sc, 0.038 * sc, c_d, c_v],
	], mats["ant_chitin"], 18, 3)
	gaster_torso.name = "HexapodMesosomaAndGaster"
	actor.add_child(gaster_torso)

	# 6 rooted articulated hexapod legs (`3` pairs anchored into mesosoma thorax!)
	var st_legs := SurfaceTool.new()
	st_legs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z_mounts: Array[float] = [-0.01, 0.05, 0.11]
	var z_splays: Array[float] = [-0.12, 0.04, 0.18]
	for li: int in range(3):
		for side_s: float in [-1.0, 1.0]:
			var coxa := Vector3(side_s * 0.045 * sc, 0.12 * sc, z_mounts[li] * sc)
			var femur_top := Vector3(side_s * 0.14 * sc, 0.19 * sc, (z_mounts[li] + z_splays[li] * 0.45) * sc)
			var tarsus := Vector3(side_s * 0.20 * sc, 0.0, (z_mounts[li] + z_splays[li]) * sc)
			OrganicLoft.append_tube_to_st(
				st_legs, [coxa, femur_top, tarsus],
				[0.018 * sc, 0.014 * sc, 0.008 * sc],
				[c_v, c_d, c_v], 6, 1
			)
	st_legs.generate_tangents()
	var legs_mi := MeshInstance3D.new()
	legs_mi.name = "SixHexapodWalkingLimbs"
	var lm := st_legs.commit()
	if lm.get_surface_count() > 0:
		lm.surface_set_material(0, mats["ant_chitin"])
	legs_mi.mesh = lm
	actor.add_child(legs_mi)

	# Articulated Head, Antennae & Scissoring Mandibles Pivot (`6.0 Hz` drum-rattle target!)
	var head_piv := Node3D.new()
	head_piv.name = "HeadAndMandibleRattlePivot"
	head_piv.position = Vector3(0.0, 0.145 * sc, 0.14 * sc)
	actor.add_child(head_piv)

	var hd_scale := 1.32 if is_soldier else 0.96
	var head_mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.0, -0.02 * sc), 0.042 * sc * hd_scale, 0.038 * sc * hd_scale, 0.034 * sc * hd_scale, c_d, c_v],
		[Vector3(0.0, 0.01 * sc, 0.05 * sc), 0.072 * sc * hd_scale, 0.060 * sc * hd_scale, 0.048 * sc * hd_scale, c_d * 1.12, c_v],
		[Vector3(0.0, -0.01 * sc, 0.10 * sc), 0.048 * sc * hd_scale, 0.036 * sc * hd_scale, 0.030 * sc * hd_scale, c_d, c_v],
	], mats["ant_chitin"], 16, 2)
	head_piv.add_child(head_mi)

	var st_m := SurfaceTool.new()
	st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side_m: float in [-1.0, 1.0]:
		# Curved serrated soldier/worker mandibles
		var m0 := Vector3(side_m * 0.042 * sc * hd_scale, -0.01 * sc, 0.09 * sc)
		var m1 := Vector3(side_m * 0.058 * sc * hd_scale, -0.015 * sc, 0.15 * sc * hd_scale)
		var m2 := Vector3(side_m * 0.014 * sc, -0.015 * sc, 0.19 * sc * hd_scale)
		OrganicLoft.append_tube_to_st(st_m, [m0, m1, m2], [0.018 * sc * hd_scale, 0.013 * sc * hd_scale, 0.005 * sc], [c_v, c_v, Color(0.10, 0.06, 0.04)], 6, 1)
		# Elbowed geniculate antennae
		var a0 := Vector3(side_m * 0.030 * sc, 0.032 * sc, 0.07 * sc)
		var a1 := Vector3(side_m * 0.095 * sc, 0.10 * sc, 0.13 * sc)
		var a2 := Vector3(side_m * 0.12 * sc, 0.07 * sc, 0.22 * sc)
		OrganicLoft.append_tube_to_st(st_m, [a0, a1, a2], [0.009 * sc, 0.007 * sc, 0.005 * sc], [c_d, c_d, c_d * 1.15], 5, 1)
		head_piv.add_child(_make_eye_mi(Vector3(side_m * 0.058 * sc * hd_scale, 0.024 * sc, 0.055 * sc), maxf(0.008, 0.015 * sc), mats["cornea_eye"]))
	st_m.generate_tangents()
	var mand_mi := MeshInstance3D.new()
	mand_mi.name = "MandiblesAndAntennae"
	var mm := st_m.commit()
	if mm.get_surface_count() > 0:
		mm.surface_set_material(0, mats["ant_chitin"])
	mand_mi.mesh = mm
	head_piv.add_child(mand_mi)

	return {"actor": actor, "head": head_piv}


static func _build_small_vertebrate(kind: String, mats: Dictionary) -> Node3D:
	## Companion Shrouded Hills vertebrates (`sister_cup_reed_frog`, `battered_sound_seal`, `battered_stack_petrel`, `ravine_salamander`, `cloak_crag_goat`).
	var actor := Node3D.new()
	if kind == "sister_cup_reed_frog":
		var f_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.03, -0.05), 0.025, 0.022, 0.015, Color(0.18, 0.56, 0.24), Color(0.72, 0.68, 0.30)],
			[Vector3(0.0, 0.04, 0.01), 0.038, 0.032, 0.022, Color(0.22, 0.62, 0.26), Color(0.76, 0.72, 0.34)],
			[Vector3(0.0, 0.045, 0.06), 0.024, 0.020, 0.015, Color(0.24, 0.66, 0.28), Color(0.76, 0.72, 0.34)],
		], mats["vert_hide"], 12, 2)
		actor.add_child(f_mi)
		for s: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(s * 0.020, 0.058, 0.048), 0.008, mats["cornea_eye"]))
		return actor

	if kind == "battered_sound_seal":
		var s_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.08, -0.82), 0.08, 0.06, 0.04, Color(0.24, 0.26, 0.28), Color(0.42, 0.44, 0.44)],
			[Vector3(0.0, 0.18, -0.25), 0.24, 0.20, 0.15, Color(0.26, 0.28, 0.30), Color(0.46, 0.47, 0.46)],
			[Vector3(0.0, 0.22, 0.32), 0.22, 0.19, 0.15, Color(0.28, 0.30, 0.32), Color(0.48, 0.49, 0.48)],
			[Vector3(0.0, 0.30, 0.68), 0.11, 0.10, 0.09, Color(0.28, 0.30, 0.32), Color(0.46, 0.47, 0.46)],
		], mats["vert_hide"], 18, 2)
		actor.add_child(s_mi)
		for s2: float in [-1.0, 1.0]:
			actor.add_child(_make_eye_mi(Vector3(s2 * 0.085, 0.34, 0.64), 0.018, mats["cornea_eye"]))
		return actor

	if kind == "battered_stack_petrel":
		var p_mi := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.0, -0.24), 0.04, 0.03, 0.02, Color(0.18, 0.20, 0.24), Color(0.76, 0.78, 0.80)],
			[Vector3(0.0, 0.0, 0.02), 0.09, 0.07, 0.06, Color(0.20, 0.22, 0.26), Color(0.82, 0.84, 0.86)],
			[Vector3(0.0, 0.02, 0.22), 0.04, 0.04, 0.03, Color(0.22, 0.24, 0.28), Color(0.82, 0.84, 0.86)],
		], mats["vert_hide"], 14, 2)
		actor.add_child(p_mi)
		var st_w := SurfaceTool.new()
		st_w.begin(Mesh.PRIMITIVE_TRIANGLES)
		for sw: float in [-1.0, 1.0]:
			OrganicLoft.append_blade_or_petal_to_st(st_w, Vector3(sw * 0.06, 0.02, 0.02), Vector3(sw, 0.0, -0.15), 0.56, 0.16, 0.06, 0.04, Color(0.20, 0.22, 0.26), Color(0.12, 0.13, 0.16))
		st_w.generate_tangents()
		var w_mi := MeshInstance3D.new()
		var wm := st_w.commit()
		if wm.get_surface_count() > 0:
			wm.surface_set_material(0, mats["vert_hide"])
		w_mi.mesh = wm
		actor.add_child(w_mi)
		return actor

	if kind == "ravine_salamander":
		var sal := OrganicLoft.loft_organic_body([
			[Vector3(0.0, 0.03, -0.34), 0.015, 0.022, 0.012, Color(0.12, 0.12, 0.14), Color(0.72, 0.36, 0.10)],
			[Vector3(0.0, 0.05, -0.06), 0.055, 0.045, 0.032, Color(0.14, 0.14, 0.16), Color(0.80, 0.44, 0.12)],
			[Vector3(0.0, 0.06, 0.18), 0.048, 0.038, 0.028, Color(0.14, 0.14, 0.16), Color(0.80, 0.44, 0.12)],
		], mats["vert_hide"], 14, 2)
		actor.add_child(sal)
		return actor

	# `cloak_crag_goat` (`cloaktor` agile mountain goat!)
	var g_mi := OrganicLoft.loft_organic_body([
		[Vector3(0.0, 0.64, -0.44), 0.12, 0.13, 0.10, Color(0.54, 0.50, 0.44), Color(0.74, 0.72, 0.68)],
		[Vector3(0.0, 0.68, 0.18), 0.16, 0.17, 0.14, Color(0.56, 0.52, 0.46), Color(0.76, 0.74, 0.70)],
		[Vector3(0.0, 0.92, 0.42), 0.09, 0.10, 0.08, Color(0.58, 0.54, 0.48), Color(0.76, 0.74, 0.70)],
	], mats["vert_hide"], 16, 2)
	actor.add_child(g_mi)
	var st_gl := SurfaceTool.new()
	st_gl.begin(Mesh.PRIMITIVE_TRIANGLES)
	for gz: float in [-0.32, 0.20]:
		for gs: float in [-1.0, 1.0]:
			OrganicLoft.append_tube_to_st(st_gl, [Vector3(gs * 0.11, 0.62, gz), Vector3(gs * 0.12, 0.0, gz)], [0.036, 0.022], [Color(0.46, 0.42, 0.38), Color(0.24, 0.22, 0.20)], 6, 1)
	for hs: float in [-1.0, 1.0]:
		OrganicLoft.append_tube_to_st(st_gl, [Vector3(hs * 0.05, 0.98, 0.40), Vector3(hs * 0.10, 1.16, 0.24)], [0.024, 0.008], [Color(0.22, 0.20, 0.18), Color(0.16, 0.15, 0.14)], 6, 1)
		actor.add_child(_make_eye_mi(Vector3(hs * 0.075, 0.94, 0.44), 0.014, mats["cornea_eye"]))
	st_gl.generate_tangents()
	var gl_mi := MeshInstance3D.new()
	var glm := st_gl.commit()
	if glm.get_surface_count() > 0:
		glm.surface_set_material(0, mats["vert_hide"])
	gl_mi.mesh = glm
	actor.add_child(gl_mi)
	return actor


func populate_fauna_and_works(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	hammock_spans: Array[Dictionary],
	gall_records: Array[Dictionary],
	cup_positions: Array[Vector3],
	yonni_protos: Dictionary,
	mats: Dictionary,
	trade_cache: Dictionary
) -> Dictionary:
	clear_state()
	var f_root := Node3D.new()
	f_root.name = "ShroudhillsFaunaAndYonniWorks"
	parent.add_child(f_root)

	var site_meta: Dictionary = KShroudhillsPhys.SITES.get(station_id, KShroudhillsPhys.SITES["cove"])
	var atm := float(site_meta.get("atm", 1.47))

	# 1. Spline-Walking `shroud_ant_worker` Columns Along 3D `Root-Hammock` Catenary Spans!
	var max_ant_spans := mini(12, hammock_spans.size())
	for si: int in range(max_ant_spans):
		var sp := hammock_spans[si]
		var col_spec := KShroudhillsPhys.ant_colony_spec(9300 + si * 29, atm)
		var w_len := float(col_spec["workerCm"]) * 0.01
		for wi: int in range(3):
			var pkg := _build_shroud_ant_actor(false, w_len, mats)
			var act := pkg["actor"] as Node3D
			act.name = "ShroudAntWorker_S%d_%d" % [si, wi]
			f_root.add_child(act)
			var rec := {
				"node": act,
				"head": pkg["head"],
				"pts": sp["pts"],
				"u": fmod(0.18 + float(wi) * 0.31 + float(si) * 0.13, 0.92) + 0.04,
				"dir": 1.0 if (wi % 2 == 0) else -1.0,
				"speed_u": 0.10 + 0.02 * float(wi),
			}
			_pose_bridge_worker(rec)
			_bridge_workers.append(rec)
			placed_fauna.append({"species": "shroud_ant_worker", "pos": act.position, "clade": "hexapod", "on_hammock": true})

	# 2. `shroud_ant_soldier` Sentries Guarding Bole `Drum-Galls` (`0` on `cloaktor` where `gall_records` is empty above `tor > 0.45`!)
	var max_galls := mini(14, gall_records.size())
	for gi: int in range(max_galls):
		var gr := gall_records[gi]
		var gpos: Vector3 = gr["pos"]
		var col_spec2 := KShroudhillsPhys.ant_colony_spec(9500 + gi * 41, atm)
		var s_len := float(col_spec2["soldierCm"]) * 0.01
		for k: int in range(2):
			var pkg_s := _build_shroud_ant_actor(true, s_len, mats)
			var s_act := pkg_s["actor"] as Node3D
			s_act.name = "ShroudAntSoldier_G%d_%d" % [gi, k]
			var ang := float(gi) * 1.7 + float(k) * PI
			var base_p := Vector3(gpos.x + cos(ang) * 0.85, float(sampler.call("terrain_h", gpos.x + cos(ang) * 0.85, gpos.z + sin(ang) * 0.85)), gpos.z + sin(ang) * 0.85)
			s_act.position = base_p
			s_act.rotation.y = -ang + PI * 0.5
			f_root.add_child(s_act)
			_gall_soldiers.append({
				"node": s_act,
				"head": pkg_s["head"],
				"base_pos": base_p,
				"gall_pos": gpos,
				"ang": ang,
				"phase": float(gi * 2 + k) * 0.9,
			})
			placed_fauna.append({"species": "shroud_ant_soldier", "pos": base_p, "clade": "hexapod"})

	# 3. Companion Station Vertebrate Fauna
	for ci: int in range(mini(6, cup_positions.size())):
		var frg := _build_small_vertebrate("sister_cup_reed_frog", mats)
		frg.name = "SisterCupReedFrog_%d" % ci
		frg.position = cup_positions[ci] + Vector3(0.28, 0.28, 0.0)
		f_root.add_child(frg)
		placed_fauna.append({"species": "sister_cup_reed_frog", "pos": frg.position, "clade": "amphibia"})

	if station_id == "cove":
		for si2: int in range(4):
			var sx := 28.0 - float(si2) * 12.0
			var sz := -74.0 + float(si2) * 9.0
			var sy := maxf(0.15, float(sampler.call("terrain_h", sx, sz)))
			var seal := _build_small_vertebrate("battered_sound_seal", mats)
			seal.name = "BatteredSoundSeal_%d" % si2
			seal.position = Vector3(sx, sy, sz)
			seal.rotation.y = -0.6 + float(si2) * 0.3
			f_root.add_child(seal)
			placed_fauna.append({"species": "battered_sound_seal", "pos": seal.position, "clade": "mammalia"})
		for pi: int in range(5):
			var pet := _build_small_vertebrate("battered_stack_petrel", mats)
			pet.name = "BatteredStackPetrel_%d" % pi
			var p_ctr := Vector3(-48.0, 22.0 + float(pi) * 2.5, -96.0)
			pet.position = p_ctr
			f_root.add_child(pet)
			_other_fauna.append({"node": pet, "kind": "flyer", "ctr": p_ctr, "rad": 26.0 + float(pi) * 4.0, "ph": float(pi) * 1.25})
			placed_fauna.append({"species": "battered_stack_petrel", "pos": pet.position, "clade": "aves"})
	elif station_id == "canopy":
		for sai: int in range(5):
			var sz2 := -85.0 + float(sai) * 42.0
			var ax := 28.0 * sin(sz2 * 0.0036 + 0.4) + 12.0 * cos(sz2 * 0.0085 - 0.7)
			var sx2 := ax + (3.8 if sai % 2 == 0 else -3.8)
			var sal := _build_small_vertebrate("ravine_salamander", mats)
			sal.name = "RavineStreamSalamander_%d" % sai
			sal.position = Vector3(sx2, float(sampler.call("terrain_h", sx2, sz2)), sz2)
			sal.rotation.y = float(sai) * 1.4
			f_root.add_child(sal)
			placed_fauna.append({"species": "ravine_salamander", "pos": sal.position, "clade": "amphibia"})
	elif station_id == "cloaktor":
		for cgi: int in range(5):
			var ga := float(cgi) * 1.25 + 0.4
			var gx := cos(ga) * 34.0
			var gz := sin(ga) * 34.0
			var goat := _build_small_vertebrate("cloak_crag_goat", mats)
			goat.name = "CloakTorCragGoat_%d" % cgi
			goat.position = Vector3(gx, float(sampler.call("terrain_h", gx, gz)), gz)
			goat.rotation.y = -ga + PI * 0.5
			f_root.add_child(goat)
			placed_fauna.append({"species": "cloak_crag_goat", "pos": goat.position, "clade": "mammalia"})

	# 4. Yonni Spear-Queen Works, Zero-Podium Round `yc1_plinth`, Squall-Hooded Myrtle-Smudge Braziers & 6 Trade Goods!
	var trade_placed := _build_yonni_works(f_root, station_id, sampler, yonni_protos, mats, trade_cache)
	return {
		"fauna_count": placed_fauna.size(),
		"bridge_workers": _bridge_workers.size(),
		"gall_soldiers": _gall_soldiers.size(),
		"trade_goods": trade_placed,
	}


static func _build_smudge_brazier(pos: Vector3, idx: int, mats: Dictionary) -> Node3D:
	## Squall-hooded Yonni aromatic *myrtle-smudge* brazier (warm ember firelight + soft fragrant smoke — ONLY light emitter!).
	var root_b := Node3D.new()
	root_b.name = "YonniMyrtleSmudgeBrazier_%d" % idx
	root_b.position = pos

	var ped := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.42
	cyl.bottom_radius = 0.54
	cyl.height = 1.05
	cyl.radial_segments = 16
	cyl.material = mats["granite"]
	ped.mesh = cyl
	ped.position.y = 0.52
	root_b.add_child(ped)

	# Squall-hood rain-umbrella cap supported on 3 bronze struts
	var hood := MeshInstance3D.new()
	var h_cyl := CylinderMesh.new()
	h_cyl.top_radius = 0.08
	h_cyl.bottom_radius = 0.62
	h_cyl.height = 0.36
	h_cyl.radial_segments = 16
	h_cyl.material = mats["bronze"]
	hood.mesh = h_cyl
	hood.position.y = 1.56
	root_b.add_child(hood)

	var coals := MeshInstance3D.new()
	coals.name = "SmudgeBrazierEmberCoals"
	var sph := SphereMesh.new()
	sph.radius = 0.24
	sph.height = 0.18
	coals.mesh = sph
	coals.material_override = mats["brazier_ember"]
	coals.position.y = 1.08
	root_b.add_child(coals)

	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.64, 0.28)
	light.light_energy = 1.35
	light.omni_range = 8.5
	light.position.y = 1.22
	root_b.add_child(light)

	var gp := GPUParticles3D.new()
	gp.name = "AromaticMyrtleSmudgeSmoke"
	gp.amount = 16
	gp.lifetime = 3.2
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.35, 1.0, 0.25)
	pm.spread = 24.0
	pm.initial_velocity_min = 0.35
	pm.initial_velocity_max = 0.75
	pm.gravity = Vector3(0.0, 0.22, 0.0)
	pm.scale_min = 1.1
	pm.scale_max = 2.4
	gp.process_material = pm
	var pq := QuadMesh.new()
	pq.size = Vector2(0.95, 0.95)
	pq.material = mats["smudge_puff"]
	gp.draw_pass_1 = pq
	gp.position.y = 1.32
	root_b.add_child(gp)
	return root_b


static func _build_yonni_works(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	yonni_protos: Dictionary,
	mats: Dictionary,
	trade_cache: Dictionary
) -> Array[String]:
	var trade_specs: Array[Array] = [
		["drum_gall_saltpeter", "mirabilis_hv_insulator_saltpeter_crate.glb"],
		["kauri_amber", "north_rim_amber_strongbox.glb"],
		["smudge_myrtle_leaf", "korona_reagent_herb_bale.glb"],
		["saffron_cloak_dye", "saffron_lichen_dye_bale.glb"],
		["ravine_iron_bloom", "valapo_charcoal_iron_bloom_cradle.glb"],
		["spear_queen_pearls", "kautoa_shell_money_pearl_chest.glb"],
	]
	var cargo_anchor := Vector2(72.0, -38.0)

	if station_id == "cove":
		# Landing fish-quay at water's edge, pylon-dome shrine, smudge-brazier & granite stream-ford (`0` overhanging hoisted boat!)
		KitPbrHydrator.spawn_seated_kit_proto(parent, yonni_protos, "yn-fishquay", "YonniCoveFishQuay", 52.0, -56.0, -0.75, 0.95, sampler, null, 0.14)
		KitPbrHydrator.spawn_seated_kit_proto(parent, yonni_protos, "yn-shrine-pylondome", "YonniCovePylonShrine", 74.0, -36.0, -0.68, 0.95, sampler, null, 0.14)
		parent.add_child(_build_smudge_brazier(Vector3(84.0, float(sampler.call("terrain_h", 84.0, -30.0)), -30.0), 0, mats))
		cargo_anchor = Vector2(78.0, -32.0)

	elif station_id == "canopy":
		# Safe Smudge-Myrtle scout footpath braziers, cairns & dressed granite flagstones along `x = ax + 23`!
		for bz_i: int in range(2):
			var zz := -88.0 if bz_i == 0 else 68.0
			var ax := 28.0 * sin(zz * 0.0036 + 0.4) + 12.0 * cos(zz * 0.0085 - 0.7)
			var bx := ax + 21.5
			parent.add_child(_build_smudge_brazier(Vector3(bx, float(sampler.call("terrain_h", bx, zz)), zz), bz_i, mats))
			var cairn := MeshInstance3D.new()
			cairn.name = "YonniTrailSmudgeCairn_%d" % bz_i
			cairn.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.65, 1.85, 0.55), 0.10, mats["granite"], 411 + bz_i, 14, 10)
			cairn.position = Vector3(bx + 1.8, float(sampler.call("terrain_h", bx + 1.8, zz - 4.0)) - 0.12, zz - 4.0)
			parent.add_child(cairn)
		var zz0 := -56.0
		var ax0 := 28.0 * sin(zz0 * 0.0036 + 0.4) + 12.0 * cos(zz0 * 0.0085 - 0.7)
		KitPbrHydrator.spawn_seated_kit_proto(parent, yonni_protos, "yn-beacon", "YonniRavineScoutPost", ax0 + 25.5, zz0, -1.5, 0.85, sampler, null, 0.12)
		cargo_anchor = Vector2(ax0 + 22.8, zz0 + 5.5)

	else:
		# `cloaktor`: Round telescoping ZERO-PODIUM `yc1_plinth` (3 concentric stepped circular drums at `(0, 0)`) + `yn-watchtower`!
		var sum_y := float(sampler.call("terrain_h", 0.0, 0.0))
		var yc1 := Node3D.new()
		yc1.name = "YonniRoundTelescopingYC1Plinth"
		yc1.position = Vector3(0.0, sum_y, 0.0)
		parent.add_child(yc1)
		for tier_i: int in range(3):
			var r_t := 7.6 - float(tier_i) * 1.15
			var h_t := 0.52
			var drum := MeshInstance3D.new()
			drum.name = "RoundGraniteDrumTier_%d" % tier_i
			var dcyl := CylinderMesh.new()
			dcyl.top_radius = r_t
			dcyl.bottom_radius = r_t + 0.28
			dcyl.height = h_t
			dcyl.radial_segments = 32
			dcyl.material = mats["granite"]
			drum.mesh = dcyl
			drum.position.y = -0.18 + float(tier_i) * 0.44
			yc1.add_child(drum)
		# Pass `plinth_mat = null` so NO rectangular `HillsideTerracePlinth` box ever spawns under the round drum!
		var tower := KitPbrHydrator.spawn_seated_kit_proto(parent, yonni_protos, "yn-watchtower", "YonniCloakTorWatchDrum", 0.0, 0.0, 0.35, 0.92, sampler, null, 0.05)
		if tower != null:
			tower.position.y += 0.86
		parent.add_child(_build_smudge_brazier(Vector3(8.2, float(sampler.call("terrain_h", 8.2, 4.8)), 4.8), 0, mats))
		cargo_anchor = Vector2(-6.5, 5.2)

	# Non-ASCII Twin-Queen `KScript` stele (`0` English `Label3D`s!)
	var stele := MeshInstance3D.new()
	stele.name = "YonniTwinQueenKScriptStele"
	stele.mesh = OrganicLoft.build_bevelled_rock_mesh(Vector3(0.52, 2.15, 0.26), 0.08, mats["granite"], 773, 14, 10)
	stele.position = Vector3(cargo_anchor.x + 2.2, float(sampler.call("terrain_h", cargo_anchor.x + 2.2, cargo_anchor.y - 2.2)) - 0.12, cargo_anchor.y - 2.2)
	parent.add_child(stele)
	var plq := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(0.68, 0.30, 0.04)
	plq.mesh = pb
	plq.material_override = KScript.qori_plaque_mat("Shruda Khiltae")
	plq.position = Vector3(0.0, 1.28, 0.28)
	stele.add_child(plq)

	var placed_goods: Array[String] = []
	for ti: int in range(trade_specs.size()):
		var tg: Array = trade_specs[ti]
		var gid := str(tg[0])
		var gpath := "res://data/props/trade/" + str(tg[1])
		var g_inst := KitPbrHydrator.load_runtime_glb_cached(gpath, trade_cache)
		if g_inst == null:
			continue
		g_inst.name = "TradeGood_" + gid
		var ga := float(ti) / float(trade_specs.size()) * TAU
		var gx := cargo_anchor.x + cos(ga) * 2.4
		var gz := cargo_anchor.y + sin(ga) * 2.4
		g_inst.position = Vector3(gx, float(sampler.call("terrain_h", gx, gz)) - 0.02, gz)
		g_inst.rotation.y = -ga
		parent.add_child(g_inst)
		placed_goods.append(gid)
	return placed_goods


static func _pose_bridge_worker(rec: Dictionary) -> void:
	var pts: Array = rec["pts"]
	if pts.size() < 2:
		return
	var u := clampf(float(rec["u"]), 0.0, 0.9999)
	var seg_f := u * float(pts.size() - 1)
	var idx := mini(pts.size() - 2, int(floor(seg_f)))
	var frac := seg_f - float(idx)
	var pa: Vector3 = (pts[idx] as Dictionary)["pos"]
	var pb: Vector3 = (pts[idx + 1] as Dictionary)["pos"]
	var th := lerpf(float((pts[idx] as Dictionary)["thick"]), float((pts[idx + 1] as Dictionary)["thick"]), frac)
	var pos := pa.lerp(pb, frac) + Vector3(0.0, th * 0.56, 0.0)
	var nd := rec["node"] as Node3D
	nd.position = pos
	var dir3 := (pb - pa) * float(rec["dir"])
	if Vector2(dir3.x, dir3.z).length_squared() > 1e-6:
		nd.rotation.y = atan2(dir3.x, dir3.z)


func set_ant_mode(mode_name: String) -> void:
	var m := mode_name.to_lower().replace("-", "_")
	if m not in ["peaceful", "drum_rattle", "phalanx"]:
		m = "peaceful"
	ant_mode = m
	# Update immediate pose so single-frame screenshots & A/B headless assertions see the distinct state right away!
	tick_fauna(0.016, 0.125)


func tick_fauna(delta: float, clock: float) -> void:
	var speed_mult := 2.25 if ant_mode == "phalanx" else (1.35 if ant_mode == "drum_rattle" else 1.0)
	var rattle_wave := sin(clock * TAU * 6.0) # Canonical `6.0 Hz` Shroud-Ant mandible warning rattle!

	for rec: Dictionary in _bridge_workers:
		var nd: Variant = rec.get("node")
		if nd == null or not is_instance_valid(nd):
			continue
		var u := float(rec["u"]) + float(rec["dir"]) * float(rec["speed_u"]) * speed_mult * delta
		if u > 0.94:
			u = 0.94
			rec["dir"] = -1.0
		elif u < 0.06:
			u = 0.06
			rec["dir"] = 1.0
		rec["u"] = u
		_pose_bridge_worker(rec)
		var hd := rec.get("head") as Node3D
		if hd != null:
			hd.rotation.x = -0.22 * rattle_wave if ant_mode != "peaceful" else 0.0

	for s_rec: Dictionary in _gall_soldiers:
		var snd := s_rec.get("node") as Node3D
		var shd := s_rec.get("head") as Node3D
		if snd == null or not is_instance_valid(snd):
			continue
		var base_p: Vector3 = s_rec["base_pos"]
		var ang := float(s_rec["ang"])
		var out_dir := Vector3(cos(ang), 0.0, sin(ang))
		if ant_mode == "peaceful":
			snd.position = base_p
			if shd != null:
				shd.rotation = Vector3.ZERO
		elif ant_mode == "drum_rattle":
			# 6.0 Hz resonant head/mandible strike against the hollow Drum-Gall chamber!
			snd.position = base_p + out_dir * (0.06 * rattle_wave)
			if shd != null:
				shd.rotation = Vector3(-0.34 * absf(rattle_wave), 0.16 * rattle_wave, 0.0)
		else:
			# `phalanx`: soldiers surge outward `0.85 m` into a defensive ring with raised mandibles!
			snd.position = base_p + out_dir * 0.85
			if shd != null:
				shd.rotation = Vector3(-0.42 + 0.18 * rattle_wave, 0.22 * rattle_wave, 0.0)

	for o_rec: Dictionary in _other_fauna:
		var ond := o_rec.get("node") as Node3D
		if ond == null or not is_instance_valid(ond):
			continue
		if str(o_rec.get("kind", "")) == "flyer":
			var a := clock * 0.36 + float(o_rec["ph"])
			var ctr: Vector3 = o_rec["ctr"]
			var rad := float(o_rec["rad"])
			ond.position = ctr + Vector3(cos(a) * rad, sin(a * 2.0) * 1.4, sin(a) * rad)
			ond.rotation.y = -a
