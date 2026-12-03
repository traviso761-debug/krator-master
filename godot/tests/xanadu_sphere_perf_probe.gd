extends SceneTree
## Measures Xanadu Sphere load time, triangle count, MeshInstance3D / surface (draw-call) count,
## and per-branch breakdown (Terrain, Water, DeliveredSetpieces, Caravans, Watercraft).

func _count_mesh_stats(n: Node, out: Dictionary) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		out["mesh_instances"] = int(out["mesh_instances"]) + 1
		if mi.mesh != null:
			var sc := mi.mesh.get_surface_count()
			out["surfaces"] = int(out["surfaces"]) + sc
			for s: int in range(sc):
				var arrs := mi.mesh.surface_get_arrays(s)
				var idxs: Variant = arrs[Mesh.ARRAY_INDEX]
				var verts: Variant = arrs[Mesh.ARRAY_VERTEX]
				var prim: int = (mi.mesh as ArrayMesh).surface_get_primitive_type(s) if mi.mesh is ArrayMesh else Mesh.PRIMITIVE_TRIANGLES
				if prim == Mesh.PRIMITIVE_TRIANGLES:
					if idxs is PackedInt32Array and (idxs as PackedInt32Array).size() > 0:
						out["tris"] = int(out["tris"]) + int((idxs as PackedInt32Array).size() / 3)
					elif verts is PackedVector3Array:
						out["tris"] = int(out["tris"]) + int((verts as PackedVector3Array).size() / 3)
				elif prim == Mesh.PRIMITIVE_LINE_STRIP or prim == Mesh.PRIMITIVE_LINES:
					out["lines"] = int(out["lines"]) + 1
	elif n is MultiMeshInstance3D:
		var mmi := n as MultiMeshInstance3D
		out["multimesh_instances"] = int(out["multimesh_instances"]) + 1
		if mmi.multimesh != null and mmi.multimesh.mesh != null:
			var sc := mmi.multimesh.mesh.get_surface_count()
			out["surfaces"] = int(out["surfaces"]) + sc
			var ic := mmi.multimesh.visible_instance_count
			if ic < 0:
				ic = mmi.multimesh.instance_count
			for s: int in range(sc):
				var arrs := mmi.multimesh.mesh.surface_get_arrays(s)
				var idxs: Variant = arrs[Mesh.ARRAY_INDEX]
				var verts: Variant = arrs[Mesh.ARRAY_VERTEX]
				var t := 0
				if idxs is PackedInt32Array and (idxs as PackedInt32Array).size() > 0:
					t = int((idxs as PackedInt32Array).size() / 3)
				elif verts is PackedVector3Array:
					t = int((verts as PackedVector3Array).size() / 3)
				out["tris"] = int(out["tris"]) + t * ic
	for ch: Node in n.get_children():
		_count_mesh_stats(ch, out)


func _new_bucket() -> Dictionary:
	return {"mesh_instances": 0, "multimesh_instances": 0, "surfaces": 0, "tris": 0, "lines": 0}


func _initialize() -> void:
	var t0 := Time.get_ticks_usec()
	var packed: Resource = load("res://xanadu_sphere.tscn")
	var t1 := Time.get_ticks_usec()
	var inst := (packed as PackedScene).instantiate()
	var t2 := Time.get_ticks_usec()
	root.add_child(inst)
	var t3 := Time.get_ticks_usec()
	await process_frame
	var t4 := Time.get_ticks_usec()

	print("=== Xanadu Sphere Performance Probe ===")
	print("  load(tscn):        %7.1f ms" % [(t1 - t0) / 1000.0])
	print("  instantiate():     %7.1f ms" % [(t2 - t1) / 1000.0])
	print("  _ready() total:    %7.1f ms" % [(t3 - t2) / 1000.0])
	print("  first frame:       %7.1f ms" % [(t4 - t3) / 1000.0])
	print("  TOTAL to frame 1:  %7.1f ms" % [(t4 - t0) / 1000.0])

	var total := _new_bucket()
	_count_mesh_stats(inst, total)
	print("\n--- Total Scene Geometry ---")
	print("  MeshInstance3D:      %d" % int(total["mesh_instances"]))
	print("  MultiMeshInstance3D: %d" % int(total["multimesh_instances"]))
	print("  Surfaces (draw est): %d" % int(total["surfaces"]))
	print("  Triangles:           %d (%.2f M)" % [int(total["tris"]), float(total["tris"]) / 1_000_000.0])
	print("  Line strips:         %d" % int(total["lines"]))

	print("\n--- Per-Child Breakdown under TerrainRoot ---")
	var tr: Node = inst.get_node_or_null("TerrainRoot")
	if tr != null:
		for ch: Node in tr.get_children():
			var b := _new_bucket()
			_count_mesh_stats(ch, b)
			if int(b["surfaces"]) > 0 or int(b["tris"]) > 0 or int(b["mesh_instances"]) > 0:
				print("  %-28s  MI=%4d  Surf=%4d  Tris=%8d  Lines=%d" % [ch.name, int(b["mesh_instances"]), int(b["surfaces"]), int(b["tris"]), int(b["lines"])])

	print("\n--- Lazy Subregion Switch Timings (on-demand GLB stream) ---")
	for sid: String in ["theodiga_cascades", "gihon_basin", "godshearth", "the_catch"]:
		var ts0 := Time.get_ticks_usec()
		inst.call("fly_to_subregion", sid)
		var ts1 := Time.get_ticks_usec()
		var vis_b := _new_bucket()
		var sp_node: Node = tr.get_node_or_null("DeliveredSetpieces/Setpieces_" + sid)
		if sp_node != null:
			_count_mesh_stats(sp_node, vis_b)
		print("  fly(%-18s): %6.1f ms  active_setpiece_MI=%3d  Surf=%3d  Tris=%7d" % [sid, (ts1 - ts0) / 1000.0, int(vis_b["mesh_instances"]), int(vis_b["surfaces"]), int(vis_b["tris"])])

	inst.queue_free()
	await process_frame
	quit(0)
