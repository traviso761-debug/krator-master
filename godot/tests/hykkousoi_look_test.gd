extends SceneTree
## Headless Physics, Winding, Texture-Wiring & Determinism Audit for `res://krator/khykkousoi.gd`
## Run:
##   godot --headless --path godot --script res://tests/hykkousoi_look_test.gd

const KHyk := preload("res://krator/khykkousoi.gd")

var failures := 0
var checks := 0


func _assert(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		printerr("FAIL: " + msg)


func _initialize() -> void:
	_run.call_deferred()


func _audit_tree_meshes_and_materials(node: Node, kind: String) -> Dictionary:
	var mesh_cnt := 0
	var untextured := 0
	var bad_winding := 0
	var total_tris := 0
	var stack: Array = [node]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		stack.append_array(n.get_children())
		var mesh: Mesh = null
		var mat_ov: Material = null
		if n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
			mat_ov = (n as MeshInstance3D).material_override
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
			mat_ov = (n as MultiMeshInstance3D).material_override
		if mesh == null:
			continue
		mesh_cnt += 1
		for s in range(mesh.get_surface_count()):
			var m: Material = mat_ov if mat_ov != null else mesh.surface_get_material(s)
			if not (m is ShaderMaterial):
				untextured += 1
			else:
				var sm := m as ShaderMaterial
				if sm.resource_name != "hyk_water_lagoon":
					var alb: Variant = sm.get_shader_parameter("albedo_tex")
					var nrm: Variant = sm.get_shader_parameter("normal_tex")
					var rgh: Variant = sm.get_shader_parameter("rough_tex")
					if not (alb is Texture2D) or not (nrm is Texture2D) or not (rgh is Texture2D):
						untextured += 1

			# Verify clockwise outward Vulkan front-face winding on single-sided ArrayMeshes
			if mesh is ArrayMesh and n.name != "HangingCoastalVines":
				var arr := (mesh as ArrayMesh).surface_get_arrays(s)
				if arr.size() > Mesh.ARRAY_NORMAL and arr[Mesh.ARRAY_VERTEX] is PackedVector3Array and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array:
					var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
					var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
					var has_idx: bool = arr[Mesh.ARRAY_INDEX] is PackedInt32Array and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3
					if has_idx:
						var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
						var nt := IDX.size() / 3
						total_tris += nt
						for ti in range(nt):
							var i0 := IDX[ti * 3]
							var i1 := IDX[ti * 3 + 1]
							var i2 := IDX[ti * 3 + 2]
							var cr := (V[i1] - V[i0]).cross(V[i2] - V[i0])
							if cr.length_squared() > 1e-10:
								var navg := (N[i0] + N[i1] + N[i2]).normalized()
								if cr.dot(navg) > 1e-3:
									bad_winding += 1
	_assert(mesh_cnt > 0, "%s: emitted 0 meshes" % kind)
	_assert(untextured == 0, "%s: %d untextured surfaces" % [kind, untextured])
	_assert(bad_winding == 0, "%s: %d inverted counter-clockwise triangles" % [kind, bad_winding])
	return {"meshes": mesh_cnt, "tris": total_tris}


func _run() -> void:
	var repo_root := ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
	var mats := {}
	KHyk.build_materials(repo_root, mats)
	_assert(mats.size() >= 10, "expected >= 10 PBR materials, got %d" % mats.size())

	var stage := Node3D.new()
	root.add_child(stage)
	await process_frame

	for kind: String in KHyk.KINDS:
		var rec := {"kind": kind, "seed": 30211}
		# 1. [G data] KRand determinism check
		var p1 := KHyk.plan_record(rec)
		var p2 := KHyk.plan_record(rec)
		_assert(str(p1) == str(p2), "%s: plan_record is non-deterministic" % kind)

		# 2. Build geometry + audit materials & clockwise Vulkan triangle winding
		var built := KHyk.build(rec, mats, stage)
		var st: Dictionary = built.get_meta("hyk_stats", {})
		var audit := _audit_tree_meshes_and_materials(built, kind)
		if kind != "travertine_rimstone_pools":
			_assert(int(st.get("barnacles", 0)) > 20, "%s: too few barnacles (%d)" % [kind, int(st.get("barnacles", 0))])

		# 3. Real CharacterBody3D kinematic walk across threshold / promenade (`move_and_slide()`)
		var wt: Dictionary = p1.get("walk_test", {})
		if not wt.is_empty():
			var walker := CharacterBody3D.new()
			walker.floor_max_angle = deg_to_rad(52.0)
			walker.floor_snap_length = 0.35
			var cs := CollisionShape3D.new()
			var cap := CapsuleShape3D.new()
			cap.radius = 0.28
			cap.height = 1.70
			cs.shape = cap
			cs.position = Vector3(0.0, 0.85, 0.0)
			walker.add_child(cs)
			stage.add_child(walker)

			var start_p: Vector3 = wt["outside"]
			var goal_p: Vector3 = wt["inside"]
			var floor_y := float(wt["floor_y"])
			walker.global_position = start_p + Vector3(0.0, 0.25, 0.0)

			await physics_frame
			await physics_frame

			var dt := 1.0 / 60.0
			for _step in range(95):
				var to_goal := Vector3(goal_p.x - walker.global_position.x, 0.0, goal_p.z - walker.global_position.z)
				var horiz_v := Vector3.ZERO
				if to_goal.length() > 0.18:
					horiz_v = to_goal.normalized() * 4.8
				var vy := walker.velocity.y - 18.0 * dt
				if walker.is_on_floor():
					vy = -0.5
				walker.velocity = Vector3(horiz_v.x, vy, horiz_v.z)
				walker.move_and_slide()
				await physics_frame

			var dist_xz := Vector2(walker.global_position.x - goal_p.x, walker.global_position.z - goal_p.z).length()
			_assert(dist_xz < 0.75, "%s: walker blocked before reaching interior (dist=%.2f m, pos=%s, goal=%s)" % [
				kind, dist_xz, str(walker.global_position), str(goal_p)])
			_assert(walker.global_position.y >= floor_y - 0.45, "%s: walker fell through floor (y=%.2f < %.2f)" % [
				kind, walker.global_position.y, floor_y])
			walker.free()

		print("PASS %s: tris=%d barnacles=%d corals=%d vines=%d" % [
			kind, int(st.get("tris", audit["tris"])), int(st.get("barnacles", 0)),
			int(st.get("corals", 0)), int(st.get("vines", 0))])
		built.free()
		await process_frame

	stage.free()
	mats.clear()
	KHyk.clear_caches()
	print("hykkousoi_look_test: %d checks, %d failures" % [checks, failures])
	quit(1 if failures > 0 else 0)
