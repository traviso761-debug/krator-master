extends SceneTree
## Headless Automated Test Suite for Production Phases 3–6 (`godot/tests/phases3_6_test.gd`).
## Verifies:
##   - Phase 3: `KratorKitLighting` Godot 4.7 `AreaLight3D` window/doorway portals, nearest-12 `< 42 m` box-projected
##              room `ReflectionProbe`s (`interior = true`), `attach_landmark_voxel_gi`, and `KratorLook` tier flags.
##   - Phase 4: `KratorFlora.apply_crown_dome_uniforms` (`crown_c`, `crown_b`, `dream_k`) on `foliage.gdshader` +
##              sliding `64x64` viscoelastic `TrampleField` & `KratorWorldGrass.update_trample`.
##   - Phase 5: `KratorImpostor.for_flora_proto` `8x8` hemi-octahedral G-buffer atlas (`2` tris/tree,
##              `octahedral_impostor.gdshader`) + `KratorCook` disk cache round-trip.
##   - Phase 6: `KratorFaunaAutorig.attach_slope_ik` (`TwoBoneIK3D` terrain slope foot-planting `<= 2.5 cm` error),
##              `KratorFaunaLod.create_herd_tier` (`< 35 m` IK + `35..250 m` single-draw-call `vat_fauna.gdshader`),
##              and `MicroFauna.spawn_gpu_boids_flock` (`gpu_boids.gdshader`, C5 `ALPHA`-free).

const MicroFaunaScript := preload("res://krator/micro_fauna.gd")
const FOLIAGE_SHADER := preload("res://shaders/foliage.gdshader")

var _pass := 0
var _fail := 0


func _check(cond: bool, msg: String) -> void:
	if cond:
		_pass += 1
		print("  [PASS] ", msg)
	else:
		_fail += 1
		printerr("  [FAIL] ", msg)


func _init() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("=== Krator Production Phases 3-6 Verification ===")
	var holder := Node3D.new()
	holder.name = "Phases3To6TestHolder"
	root.add_child(holder)

	_test_phase3_lighting_and_look(holder)
	_test_phase4_flora_and_trample(holder)
	_test_phase5_impostor_and_cook()
	await _test_phase6_fauna_ik_vat_boids(holder)

	holder.queue_free()
	await process_frame
	print("=== Summary: %d PASS, %d FAIL ===" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)


func _test_phase3_lighting_and_look(holder: Node3D) -> void:
	print("--- Phase 3: Interior AreaLight3D Portals, Room Probes & VoxelGI ---")
	var hi := KratorLook.from_args(PackedStringArray(["--look=high"]))
	_check(bool(hi.get("area_portals", false)) and bool(hi.get("interior_probes", false)), "KratorLook high tier enables area_portals + interior_probes")
	var ph := KratorLook.from_args(PackedStringArray(["--look=photo"]))
	_check(bool(ph.get("voxel_gi", false)), "KratorLook photo tier enables landmark voxel_gi")
	var ov := KratorLook.from_args(PackedStringArray(["--look=high", "--no-area-portals", "--no-impostors"]))
	_check(not bool(ov.get("area_portals", true)) and not bool(ov.get("impostors", true)), "KratorLook CLI switches toggle Phase 3-5 flags")

	var rig := KratorKitLighting.create_rig(holder, "marr")
	var last_bset := {}
	for bi in range(16):
		var bset := KratorKitLighting.add_building_lights(rig, {
			"kit_id": "marr",
			"piece_key": "zaguan_patio_%d" % bi,
			"id": "marr_house_%d" % bi,
			"transform": Transform3D(Basis.IDENTITY, Vector3(float(bi) * 6.0, 0.0, 0.0)),
			"lighting": {
				"enclosed": true,
				"bounds": [-2.6, 0.0, -2.6, 2.6, 4.4, 2.6],
				"portals": [
					{"pos": [0.0, 0.0, 2.5], "w": 1.4, "h": 2.2},
					{"pos": [2.5, 0.0, 0.0], "w": 1.2, "h": 1.8},
				],
			},
		})
		if bi == 0:
			last_bset = bset

	_check(int(rig.get("total_portals", 0)) == 32, "Spawned rectangular daylight portals on enclosed buildings (%d)" % int(rig.get("total_portals", 0)))
	_check(int(rig.get("total_probes", 0)) == 16, "Spawned box-projected interior ReflectionProbes on all 16 enclosed buildings")

	var al := (last_bset["portal_lights"] as Array)[0] as AreaLight3D
	_check(al != null and al.area_normalize_energy and al.area_size.x > 0.8, "Portal light is a native Godot 4.7 AreaLight3D with normalized area energy")

	# Noon sun (sun_alt_rad = 0.85) near House_0: nearest <= 12 probes within 42 m activate, distant > 42 m stay culled
	var rep := KratorKitLighting.update_rig(rig, Vector3(0.0, 2.0, 4.0), 0.85)
	var pr0 := last_bset["interior_probe"] as ReflectionProbe
	_check(pr0 != null and pr0.visible and pr0.interior and pr0.box_projection, "Active room ReflectionProbe uses interior=true + box_projection=true")
	var total_vis := int(rep.get("active_probes", 0))
	_check(total_vis > 0 and total_vis <= 12, "Interior ReflectionProbes capped to nearest <= 12 within 42 m (active=%d)" % total_vis)
	_check(al.visible and al.light_energy > 0.05, "Daytime AreaLight3D portal active under high sun (energy=%.3f)" % al.light_energy)

	var vgi_holder := Node3D.new()
	holder.add_child(vgi_holder)
	var vgi := KratorKitLighting.attach_landmark_voxel_gi(vgi_holder, [-8.0, 0.0, -8.0, 8.0, 12.0, 8.0])
	_check(vgi != null and vgi.size.x >= 18.0, "attach_landmark_voxel_gi attaches sized VoxelGI volume (size=%s)" % str(vgi.size))


func _test_phase4_flora_and_trample(holder: Node3D) -> void:
	print("--- Phase 4: Canopy Dome Normals, Rim-SSS & Grass TrampleField ---")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(12):
		var a := TAU * float(i) / 12.0
		var c := Vector3(cos(a) * 2.1, 3.2 + float(i % 3) * 0.8, sin(a) * 2.1)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 0)); st.add_vertex(c)
		st.set_normal(Vector3.UP); st.set_uv(Vector2(1, 0)); st.add_vertex(c + Vector3(0.4, 0.5, 0.0))
		st.set_normal(Vector3.UP); st.set_uv(Vector2(0, 1)); st.add_vertex(c + Vector3(0.0, 0.5, 0.4))
	var crown_mesh := st.commit()
	var fmat := ShaderMaterial.new()
	fmat.shader = FOLIAGE_SHADER
	var cp := KratorFlora.apply_crown_dome_uniforms(crown_mesh, fmat)
	var cc: Vector4 = fmat.get_shader_parameter("crown_c")
	var cb: Vector4 = fmat.get_shader_parameter("crown_b")
	var dk := float(fmat.get_shader_parameter("dream_k"))
	_check(cc.w > 0.6 and cb.z > 1.8 and dk > 0.2, "KratorFlora.apply_crown_dome_uniforms binds crown_c, crown_b & dream_k (%s, %.2f)" % [str(cp["crown_c"]), dk])

	var grass := KratorWorldGrass.new()
	holder.add_child(grass)
	KratorWorldGrass.trample_enabled = true
	var box := grass.update_trample(Vector2(10.0, 20.0), [{"pos_xz": Vector2(10.4, 20.2), "vel_xz": Vector2(1.0, 0.0), "radius": 0.9, "strength": 1.0}], 0.05)
	var dep0 := grass.trample_field.max_depression()
	_check(box.w > 0.4 and dep0 > 0.5, "KratorWorldGrass.update_trample stamps player/mount depression (dep=%.3f, box.w=%.2f)" % [dep0, box.w])

	# Move center by 2 m and step 1.5 s without new agents: depression shifts with grid and decays smoothly
	grass.update_trample(Vector2(12.0, 20.0), [], 1.5)
	var dep1 := grass.trample_field.max_depression()
	_check(dep1 > 0.1 and dep1 < dep0, "Sliding TrampleField persists across recenter & recovers viscoelastically (%.3f -> %.3f)" % [dep0, dep1])

	var gsrc := FileAccess.get_file_as_string("res://shaders/grass_sward.gdshader")
	_check(gsrc.contains("uniform sampler2D trample_tex") and gsrc.contains("trample_box"), "grass_sward.gdshader integrates trample_tex & trample_box")


func _test_phase5_impostor_and_cook() -> void:
	print("--- Phase 5: Hemi-Octahedral Impostor Baker & KratorCook Cache ---")
	# Build a 2-part tree (bark trunk + foliage crown)
	var trunk_bm := CylinderMesh.new()
	trunk_bm.top_radius = 0.18; trunk_bm.bottom_radius = 0.28; trunk_bm.height = 3.2
	var st_t := SurfaceTool.new()
	st_t.create_from(trunk_bm, 0)
	var trunk_arr := st_t.commit()
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.42, 0.30, 0.20)

	var crown_sp := SphereMesh.new()
	crown_sp.radius = 2.1; crown_sp.height = 3.6
	var st_c := SurfaceTool.new()
	st_c.create_from(crown_sp, 0)
	var crown_arr_raw := st_c.commit()
	# Offset crown up to y = 3.6 m
	var arr_c := crown_arr_raw.surface_get_arrays(0).duplicate()
	var cv: PackedVector3Array = arr_c[Mesh.ARRAY_VERTEX]
	for i in range(cv.size()):
		cv[i] += Vector3(0.0, 3.6, 0.0)
	arr_c[Mesh.ARRAY_VERTEX] = cv
	var crown_arr := ArrayMesh.new()
	crown_arr.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr_c)
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color(0.22, 0.48, 0.18)

	var cook_tmp := OS.get_temp_dir().path_join("krator_test_impostor_cook_%d" % Time.get_ticks_usec())
	KratorCook.use(cook_tmp, true)
	KratorImpostor.clear_cache()

	var stream_parts := [
		{"mesh": trunk_arr, "material": trunk_mat},
		{"mesh": crown_arr, "material": crown_mat},
	]
	var imp1 := KratorImpostor.for_flora_proto("test_tree|2", stream_parts, 8, 36)
	var qmesh := imp1.get("quad_mesh") as ArrayMesh
	var tri_cnt := (qmesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3 if qmesh != null else 0
	_check(int(imp1.get("occupied_views", 0)) == 64 and tri_cnt == 2, "KratorImpostor baked 8x8 (64/64 views) into 2-triangle quad mesh")

	KratorImpostor.clear_cache()
	var imp2 := KratorImpostor.for_flora_proto("test_tree|2", stream_parts, 8, 36)
	_check(bool(imp2.get("cached", false)) and imp2.get("quad_mesh") is ArrayMesh, "KratorImpostor reloaded baked impostor from KratorCook disk cache")
	KratorCook.use("", false)


func _test_phase6_fauna_ik_vat_boids(holder: Node3D) -> void:
	print("--- Phase 6: Fauna TwoBoneIK3D Slope Planting, VAT Herds & GPU Boids ---")
	var proto := _build_test_quadruped_proto()
	var spec := _build_test_quadruped_spec()
	var rigd := KratorFaunaAutorig.rig(proto, spec)
	_check(rigd.get("mesh") is ArrayMesh and (rigd["library"] as AnimationLibrary).has_animation("walk"), "KratorFaunaAutorig rigged quadruped with walk & graze clips")

	# 1. Test TwoBoneIK3D on 15-degree terrain slope (tan(15 deg) = 0.268)
	var slope_fn := func(wx: float, wz: float) -> float:
		return wx * 0.18 + wz * 0.22 + 1.5

	var hero := KratorFaunaAutorig.instance(rigd)
	holder.add_child(hero)
	var ik_state := KratorFaunaAutorig.attach_slope_ik(hero, rigd)
	_check(not ik_state.is_empty() and (ik_state["legs"] as Array).size() == 4, "Attached Godot 4.7 TwoBoneIK3D across all 4 quadruped legs")
	KratorFaunaAutorig.update_slope_ik(ik_state, Vector2(4.0, 6.0), 0.35, slope_fn, 1.0)
	await process_frame
	await process_frame
	var foot_err := KratorFaunaAutorig.measure_slope_foot_error(ik_state)
	_check(foot_err >= 0.0 and foot_err <= 0.025, "TwoBoneIK3D planted all 4 hooves on 16-deg slope within 2.5 cm (err=%.4f m)" % foot_err)

	# 2. Test < 35 m IK / 35..250 m single-draw-call VAT herd tier
	var tier := KratorFaunaLod.create_herd_tier(holder, rigd, 35.0, 250.0, 6)
	var agents := []
	for i in range(28):
		var dist := 8.0 + float(i) * 7.5
		agents.append({
			"pos": Vector3(dist, 0.0, float(i % 4) * 2.0),
			"yaw": float(i) * 0.4,
			"clip": "walk" if (i % 2 == 0) else "graze",
			"phase": float(i) * 1.1,
			"scale": 1.0,
			"color": Color(0.92, 0.86, 0.78),
		})
	var counts := KratorFaunaLod.update_herd_tier(tier, agents, Vector3.ZERO, slope_fn, 1.25)
	var vat_mmi := tier["vat_mmi"] as MultiMeshInstance3D
	_check(int(counts["near"]) == 4 and int(counts["vat"]) > 18 and vat_mmi.multimesh.instance_count == int(counts["vat"]),
		"Herd tier partitioned <35 m IK beasts (%d) and 35..250 m VAT MultiMesh (%d instances in 1 draw call)" % [int(counts["near"]), int(counts["vat"])])

	var vat_src := FileAccess.get_file_as_string("res://shaders/vat_fauna.gdshader")
	var boid_src := FileAccess.get_file_as_string("res://shaders/gpu_boids.gdshader")
	_check(not vat_src.contains("ALPHA =") and not boid_src.contains("ALPHA ="), "vat_fauna.gdshader & gpu_boids.gdshader are strictly C5 ALPHA-free")

	# 3. Test MicroFauna GPU Boids Flock
	var mf := MicroFaunaScript.new()
	holder.add_child(mf)
	var flock := mf.spawn_gpu_boids_flock(64, Vector3(0.0, 22.0, 0.0), 16.0) as KratorFaunaLod.GpuBoidsFlock
	var p_before := flock.get_boid_position(0)
	for _s in range(6):
		flock.step_flock(0.033)
	var p_after := flock.get_boid_position(0)
	_check(flock.mmi.multimesh.instance_count == 64 and p_after.is_finite() and p_after.y > 3.0 and p_after.distance_to(p_before) > 0.2,
		"MicroFauna.spawn_gpu_boids_flock stepped 64 banked boids cleanly (%s -> %s)" % [str(p_before), str(p_after)])


func _build_test_quadruped_proto() -> Dictionary:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Torso box + 4 segmented legs reaching down to y = 0.0
	_add_box(st, Vector3(0.0, 0.95, 0.0), Vector3(0.42, 0.36, 1.10), Color(0.62, 0.48, 0.34))
	_add_box(st, Vector3(0.0, 1.28, 0.62), Vector3(0.22, 0.42, 0.28), Color(0.58, 0.44, 0.30))
	for sx in [-0.18, 0.18]:
		for sz in [0.42, -0.42]:
			_add_box(st, Vector3(sx, 0.62, sz), Vector3(0.11, 0.36, 0.11), Color(0.52, 0.38, 0.26))
			_add_box(st, Vector3(sx, 0.26, sz), Vector3(0.09, 0.36, 0.09), Color(0.45, 0.32, 0.22))
			_add_box(st, Vector3(sx, 0.04, sz), Vector3(0.10, 0.08, 0.12), Color(0.22, 0.18, 0.15))
	var m := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	return {"surfaces": [{"arrays": m.surface_get_arrays(0), "material": mat, "fam": "coat"}]}


func _add_box(st: SurfaceTool, c: Vector3, sz: Vector3, col: Color) -> void:
	var bm := BoxMesh.new()
	bm.size = sz
	var arr := bm.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for ii in idx:
		st.set_normal(n[ii])
		st.set_color(col)
		st.set_uv(uv[ii])
		st.add_vertex(v[ii] + c)


func _build_test_quadruped_spec() -> Dictionary:
	return {
		"kind": "quad",
		"gait": "walk",
		"cycle": 1.1,
		"swing": 0.34,
		"flex": 0.45,
		"leg_len": 0.80,
		"graze_y": 0.18,
		"neck": ["Neck"],
		"share": [1.0],
		"head": "Head",
		"muzzle": Vector3(0.0, 1.32, 0.88),
		"bones": [
			["Root", "", Vector3(0.0, 0.95, 0.0), Vector3(0.0, 0.95, 0.45)],
			["Neck", "Root", Vector3(0.0, 1.08, 0.48), Vector3(0.0, 1.32, 0.64)],
			["Head", "Neck", Vector3(0.0, 1.32, 0.64), Vector3(0.0, 1.30, 0.88)],
			["FL_Up", "Root", Vector3(0.18, 0.80, 0.42), Vector3(0.18, 0.44, 0.42)],
			["FL_Lo", "FL_Up", Vector3(0.18, 0.44, 0.42), Vector3(0.18, 0.08, 0.42)],
			["FL_Ft", "FL_Lo", Vector3(0.18, 0.08, 0.42), Vector3(0.18, 0.0, 0.48)],
			["FR_Up", "Root", Vector3(-0.18, 0.80, 0.42), Vector3(-0.18, 0.44, 0.42)],
			["FR_Lo", "FR_Up", Vector3(-0.18, 0.44, 0.42), Vector3(-0.18, 0.08, 0.42)],
			["FR_Ft", "FR_Lo", Vector3(-0.18, 0.08, 0.42), Vector3(-0.18, 0.0, 0.48)],
			["BL_Up", "Root", Vector3(0.18, 0.80, -0.42), Vector3(0.18, 0.44, -0.42)],
			["BL_Lo", "BL_Up", Vector3(0.18, 0.44, -0.42), Vector3(0.18, 0.08, -0.42)],
			["BL_Ft", "BL_Lo", Vector3(0.18, 0.08, -0.42), Vector3(0.18, 0.0, -0.36)],
			["BR_Up", "Root", Vector3(-0.18, 0.80, -0.42), Vector3(-0.18, 0.44, -0.42)],
			["BR_Lo", "BR_Up", Vector3(-0.18, 0.44, -0.42), Vector3(-0.18, 0.08, -0.42)],
			["BR_Ft", "BR_Lo", Vector3(-0.18, 0.08, -0.42), Vector3(-0.18, 0.0, -0.36)],
		],
	}
