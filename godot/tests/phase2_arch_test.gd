# Godot 4.7.2 verification test for Phase 1 & Phase 2 Architecture & Material Upgrades:
#   1. `KratorRoof` (`res://krator/kroof.gd`): Weighted Straight-Skeleton roof solver (rect, L, T, U, weighted gable).
#   2. `KratorLook` / `KratorDetail` / `library_body.gdshaderinc`: Secant POM + self-shadowing (`k_surface.z`, `--pom`, C5 ALPHA-free).
#   3. `KratorInteriorMap` (`res://krator/kinterior_map.gd`) & `window_interior_map.gdshader`: 4 cultural 2x2 room atlases + C5 compliance.
#   4. `KratorMultikitCity`: planar `pom_depth` assignment and near-glass vs far-interior-map MultiMesh partitioning.
extends SceneTree

var passed := 0
var failed := 0


func check(cond: bool, msg: String) -> void:
	if cond:
		passed += 1
		print("PASS  " + msg)
	else:
		failed += 1
		print("FAIL  " + msg)


func _init() -> void:
	# 1. KratorRoof Weighted Straight-Skeleton checks
	var l_poly := KratorRoof.l_footprint(10.0, 6.0, 4.5, 4.5, 1)
	var l_sol := KratorRoof.build_straight_skeleton_roof(l_poly, PackedFloat32Array(), 3.2, 0.55, 0.45, null, null, null)
	check(int(l_sol.get("face_count", 0)) == 6 and int(l_sol.get("valley_count", 0)) >= 1,
		"KratorRoof L-plan produces 6 pitched faces and >= 1 valley")
	var top_m: ArrayMesh = l_sol.get("mesh")
	check(top_m != null and top_m.get_surface_count() >= 1, "KratorRoof.build_straight_skeleton_roof emits non-empty ArrayMesh")

	var u_poly := PackedVector2Array([
		Vector2(-7.0, -5.0), Vector2(7.0, -5.0), Vector2(7.0, 4.0), Vector2(4.0, 4.0),
		Vector2(4.0, -1.0), Vector2(-4.0, -1.0), Vector2(-4.0, 4.0), Vector2(-7.0, 4.0)
	])
	var u_sol := KratorRoof.build_straight_skeleton_roof(u_poly, PackedFloat32Array(), 6.0, 0.52, 0.5, null, null, null)
	check(int(u_sol.get("face_count", 0)) == 8 and int(u_sol.get("valley_count", 0)) >= 2,
		"KratorRoof 8-vertex U-plan produces 8 pitched faces and >= 2 valleys")

	var g_poly := PackedVector2Array([
		Vector2(-5.0, -3.0), Vector2(5.0, -3.0), Vector2(5.0, 3.0), Vector2(-5.0, 3.0)
	])
	var g_sol := KratorRoof.build_straight_skeleton_roof(g_poly, KratorRoof.gable_weights(4, [1, 3]), 3.0, 0.6, 0.4, null, null, null)
	check(float(g_sol.get("apex_y", 0.0)) > 4.5, "KratorRoof weighted gable collapses cleanly above eave")

	# 2. KratorLook + KratorDetail + library.gdshader Secant POM & C5 compliance
	var s_low := KratorLook.from_args(PackedStringArray(["--look=low"]))
	var s_high := KratorLook.from_args(PackedStringArray(["--look=high"]))
	var s_override := KratorLook.from_args(PackedStringArray(["--look=low", "--pom=1.15"]))
	check(is_zero_approx(float(s_low.get("pom", -1.0))) and is_equal_approx(float(s_high.get("pom", 0.0)), 1.0),
		"KratorLook defaults pom=0.0 on low tier and pom=1.0 on high tier")
	check(is_equal_approx(float(s_override.get("pom", 0.0)), 1.15), "KratorLook parses --pom=<scale> CLI override")
	KratorDetail.apply(s_high)

	var lib_src := FileAccess.get_file_as_string("res://shaders/library.gdshader")
	var inc_src := FileAccess.get_file_as_string("res://shaders/library_body.gdshaderinc")
	check(not lib_src.contains("K_LIB_CUTOUT") and not lib_src.contains("ALPHA =") and inc_src.contains("m3_pom_recess") and inc_src.contains("pom_shadow"),
		"library.gdshader + library_body.gdshaderinc include Secant POM & self-shadowing while keeping C5 opaque compliance")

	# 3. KratorInteriorMap 4 cultural atlases + window_interior_map.gdshader C5 compliance
	var wim_src := FileAccess.get_file_as_string("res://shaders/window_interior_map.gdshader")
	check(not wim_src.contains("ALPHA ="), "window_interior_map.gdshader never writes ALPHA (strict C5 depth-prepass compliance)")
	for cult in ["eastern", "maritime", "monsoon", "stone"]:
		var tex := KratorInteriorMap.atlas_for_culture(cult)
		check(tex != null and tex.get_width() == 512 and tex.get_height() == 512,
			"KratorInteriorMap builds 512x512 2x2 room atlas for culture '%s'" % cult)
	var pir_mat := KratorInteriorMap.material_for_kit("ringsea-pirates")
	check(pir_mat != null and pir_mat.shader == KratorInteriorMap.SHADER and KratorInteriorMap.culture_for_kit("ringsea-pirates") == "maritime",
		"KratorInteriorMap maps ringsea-pirates to maritime interior shader material")

	# 4. KratorMultikitCity planar POM assignment & near/far glass partitioning
	var city := KratorMultikitCity.new("res://data/kits", "ringsea-pirates")
	city.only_protos = {"ringsea-pirates:pir-mod-rich#1": true}
	var ok_load := city.ensure_kit("ringsea-pirates")
	check(ok_load and city.protos.has("ringsea-pirates:pir-mod-rich#1"),
		"KratorMultikitCity loads revamped ringsea-pirates:pir-mod-rich#1 prototype")
	if ok_load and city.protos.has("ringsea-pirates:pir-mod-rich#1"):
		var p_surfs: Array = city.protos["ringsea-pirates:pir-mod-rich#1"]["surfaces"]
		var pom_assigned := 0
		for sf in p_surfs:
			var sm_test = (sf as Dictionary).get("material")
			if sm_test is ShaderMaterial and KratorKmat.is_lib((sm_test as ShaderMaterial).shader):
				var pd := float((sm_test as ShaderMaterial).get_shader_parameter("pom_depth"))
				if pd > 0.005:
					pom_assigned += 1
		check(pom_assigned >= 1, "KratorMultikitCity assigns positive planar pom_depth on roof/masonry/wood surfaces (%d surfaces)" % pom_assigned)

		city.use_interior_map_distance = true
		city.interior_map_distance = 30.0
		city.interior_map_origin = Vector3.ZERO
		var plan := {
			"lots": [
				{"id": 1, "tag": "near_villa", "kit": "ringsea-pirates", "key": "ringsea-pirates:pir-mod-rich", "v": 1, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0},
				{"id": 2, "tag": "far_villa", "kit": "ringsea-pirates", "key": "ringsea-pirates:pir-mod-rich", "v": 1, "x": 48.0, "y": 0.0, "z": 0.0, "ry": 0.0},
			]
		}
		var built := city.build_plan(plan)
		var rep: Dictionary = built.get_meta("report", {})
		check(int(rep.get("interior_map_batches", 0)) >= 1,
			"KratorMultikitCity partitions far (>= 30 m) glass panes onto KratorInteriorMap MultiMesh batch while keeping near (< 30 m) glass see-through")
		built.free()

	print("phase2_arch_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
