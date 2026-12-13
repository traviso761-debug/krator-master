extends SceneTree
## Headless Automated Verification Suite for Krator R&D Prototypes (`godot/tests/proto_lab_test.gd`).
## Verifies all 5 prototype modules (`KProtoArch`, `KProtoLighting`, `KProtoFlora`, `KProtoImpostor`, `KProtoFauna`)
## and the full `res://proto_lab.tscn` scene (including positive & negative invariants, Vulkan CW triangle winding,
## 0 untextured surfaces, 0 English in-world Label3Ds, and quantitative Godot 4.7 TwoBoneIK3D slope error reduction).

var _checks := 0
var _fails := 0
var _lab: Node3D = null
var _frames := 0


func _assert(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_fails += 1
		printerr("FAIL [%d]: %s" % [_checks, msg])


func _count_inverted_cw_tris(mesh: ArrayMesh) -> int:
	var inv := 0
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var nt := (idx.size() / 3) if not idx.is_empty() else (v.size() / 3)
		for ti in range(nt):
			var i0 := idx[ti * 3] if not idx.is_empty() else (ti * 3)
			var i1 := idx[ti * 3 + 1] if not idx.is_empty() else (ti * 3 + 1)
			var i2 := idx[ti * 3 + 2] if not idx.is_empty() else (ti * 3 + 2)
			var fn := (v[i1] - v[i0]).cross(v[i2] - v[i0])
			if fn.length_squared() < 1e-10:
				continue
			var vn := (n[i0] + n[i1] + n[i2]).normalized()
			# Godot 4 Vulkan outward front-face winding is CW -> ((v1-v0)x(v2-v0)).dot(N) < 0
			if fn.dot(vn) > 1e-4:
				inv += 1
	return inv


func _initialize() -> void:
	# 1. Direct unit checks on KProtoArch Straight-Skeleton Roof Solver (Convex, Angled, L-shape, T-shape + negative)
	var neg_roof := KProtoArch.build_straight_skeleton_roof(PackedVector2Array([Vector2.ZERO, Vector2.ONE]), PackedFloat32Array(), 3.0, 0.5, 0.3, null, null, null)
	_assert(int(neg_roof["face_count"]) == 0, "Negative: <3 vertices produces 0 roof faces cleanly")

	var trap_poly := PackedVector2Array([Vector2(-4.0, -2.5), Vector2(4.5, -2.2), Vector2(3.1, 2.6), Vector2(-3.4, 2.3)])
	var trap_roof := KProtoArch.build_straight_skeleton_roof(trap_poly, PackedFloat32Array([1.0, 1.4, 1.0, 1.4]), 4.0, 0.6, 0.35, null, null, null)
	_assert(int(trap_roof["face_count"]) == 4, "Angled trapezoid produces 4 sloped roof faces (got %d)" % int(trap_roof["face_count"]))
	_assert(float(trap_roof["apex_y"]) > 5.2, "Angled trapezoid apex rises above eave_y=4.0 (got %.2f)" % float(trap_roof["apex_y"]))
	_assert(_count_inverted_cw_tris(trap_roof["mesh"]) == 0, "Angled trapezoid roof has 0 inverted Vulkan CW triangles")

	var l_poly := PackedVector2Array([
		Vector2(-3.6, -3.2), Vector2(3.6, -3.2), Vector2(3.6, 0.4),
		Vector2(0.2, 0.4), Vector2(0.2, 3.6), Vector2(-3.6, 3.6),
	])
	var l_roof := KProtoArch.build_straight_skeleton_roof(l_poly, PackedFloat32Array(), 5.0, 0.58, 0.4, null, null, null)
	_assert(int(l_roof["face_count"]) == 6, "L-shaped polygon produces 6 sloped roof faces (got %d)" % int(l_roof["face_count"]))
	_assert(int(l_roof["valley_count"]) >= 1, "L-shaped polygon detects >=1 reflex valley (got %d)" % int(l_roof["valley_count"]))
	_assert(_count_inverted_cw_tris(l_roof["mesh"]) == 0, "L-shaped roof + soffit has 0 inverted Vulkan CW triangles")
	_assert(_count_inverted_cw_tris(l_roof["ridge_mesh"]) == 0, "L-shaped 3D ridge caps have 0 inverted Vulkan CW triangles")

	# 2. Mount full `res://proto_lab.tscn` scene and step authentic engine frames so SkeletonModifier3D IK & simulations run
	var packed := load("res://proto_lab.tscn") as PackedScene
	_assert(packed != null, "res://proto_lab.tscn loads cleanly")
	_lab = packed.instantiate() as Node3D
	root.add_child(_lab)
	process_frame.connect(_on_frame)


func _on_frame() -> void:
	_frames += 1
	if _frames < 8:
		return

	var m_v: Variant = _lab.get("metrics") if _lab != null else null
	if not (m_v is Dictionary):
		_assert(false, "ProtoLab script failed to attach or expose metrics")
		quit(1)
		return
	var m: Dictionary = m_v
	_assert(bool(m.get("ready", false)), "ProtoLab completed _ready()")
	_assert(int(m.get("arch_l_faces", 0)) == 6 and int(m.get("arch_l_valleys", 0)) >= 1, "Station 1 L-guildhall roof built (faces=%d, valleys=%d)" % [int(m.get("arch_l_faces", 0)), int(m.get("arch_l_valleys", 0))])
	_assert(int(m.get("arch_t_faces", 0)) == 8 and int(m.get("arch_t_valleys", 0)) >= 2, "Station 1 T-annex roof built (faces=%d, valleys=%d)" % [int(m.get("arch_t_faces", 0)), int(m.get("arch_t_valleys", 0))])

	_assert(int(m.get("lighting_area_count", 0)) == 3, "Station 2 Prototype spawns 3 Godot 4.7 AreaLight3D emitters")
	_assert(int(m.get("lighting_omni_count", 0)) == 5, "Station 2 Baseline spawns 5 OmniLight3D emitters")

	_assert(float(m.get("flora_trample_max", 0.0)) > 0.65, "Station 3 viscoelastic TrampleField records strong hoof depression (%.3f)" % float(m.get("flora_trample_max", 0.0)))

	_assert(int(m.get("impostor_views", 0)) == 64, "Station 4 Octahedral Impostor baked all 64 (8x8) hemisphere views (got %d)" % int(m.get("impostor_views", 0)))
	_assert(int(m.get("impostor_forest_count", 0)) == 320, "Station 4 spawns 320-tree impostor hillside MultiMesh")

	var err_base := float(m.get("fauna_baseline_foot_err_m", 0.0))
	var err_ik47 := float(m.get("fauna_ik47_foot_err_m", 999.0))
	print("Slope hoof-to-ground error: Baseline = %.4f m -> Godot 4.7 TwoBoneIK3D = %.4f m" % [err_base, err_ik47])
	_assert(err_base > 0.14, "Negative/Baseline: Un-IK'd horse on 22° slope exhibits large hoof hover/clip error (%.3f m)" % err_base)
	_assert(err_ik47 < 0.045 and err_ik47 < err_base * 0.25, "Station 5 Godot 4.7 TwoBoneIK3D plants all 4 hooves flush on 22° slope (%.4f m < %.4f m)" % [err_ik47, err_base])

	_assert(int(m.get("vat_herd_count", 0)) == 160 and int(m.get("vat_frames", 0)) == 32, "Station 5 VAT baked 32 frames and spawned 160-horse single-MultiMesh herd")
	_assert(int(m.get("boids_count", 0)) == 256, "Station 5 spawned 256 flocking avian boids")

	# Audit entire 3D scene tree for hard Krator invariants: 0 Label3D nodes & 0 untextured MeshInstance3D surfaces
	var label3d_cnt := 0
	var untextured_cnt := 0
	var mesh_cnt := 0
	var stack: Array[Node] = [_lab]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is Label3D:
			label3d_cnt += 1
		elif nd is GeometryInstance3D and (nd is MeshInstance3D or nd is MultiMeshInstance3D):
			var mesh: Mesh = (nd as MeshInstance3D).mesh if nd is MeshInstance3D else ((nd as MultiMeshInstance3D).multimesh.mesh if (nd as MultiMeshInstance3D).multimesh != null else null)
			if mesh != null and nd.name.find("GazeEye_") < 0 and nd.name.find("LanternDiffuser") < 0:
				mesh_cnt += 1
				var mat: Material = (nd as GeometryInstance3D).material_override
				if mat == null and mesh.get_surface_count() > 0:
					mat = mesh.surface_get_material(0)
				if not _material_has_texture(mat):
					untextured_cnt += 1
					printerr("Untextured node: ", nd.get_path())
		for ch in nd.get_children():
			stack.append(ch)

	_assert(label3d_cnt == 0, "0 English in-world Label3D nodes in ProtoLab (got %d)" % label3d_cnt)
	_assert(mesh_cnt >= 40 and untextured_cnt == 0, "Zero untextured surfaces across all %d 3D geometry nodes (untextured=%d)" % [mesh_cnt, untextured_cnt])

	print("proto_lab_test: %d/%d checks passed" % [_checks - _fails, _checks])
	quit(1 if _fails > 0 else 0)


func _material_has_texture(mat: Material) -> bool:
	if mat == null:
		return false
	if mat is StandardMaterial3D:
		return (mat as StandardMaterial3D).albedo_texture != null
	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		for pname: String in ["albedo_tex", "albedo_atlas", "room_atlas_tex", "vat_pos_tex"]:
			var v: Variant = sm.get_shader_parameter(pname)
			if v is Texture2D:
				return true
	return false
