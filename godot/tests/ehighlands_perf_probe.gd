extends SceneTree
## Measures load time, triangle count, MeshInstance3D / MultiMeshInstance3D / surface (draw-call)
## counts across `res://ehighlands.tscn` and shared settlement ground (`EsperGround` on Guari).
##   & <godot> --headless --path godot --script res://tests/ehighlands_perf_probe.gd

const EsperGround := preload("res://esper/es_ground.gd")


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
	return {"mesh_instances": 0, "multimesh_instances": 0, "surfaces": 0, "tris": 0}


func _initialize() -> void:
	var t0 := Time.get_ticks_usec()
	var packed: Resource = load("res://ehighlands_map.tscn")
	var t1 := Time.get_ticks_usec()
	var inst := (packed as PackedScene).instantiate()
	var t2 := Time.get_ticks_usec()
	root.add_child(inst)
	var t3 := Time.get_ticks_usec()
	await process_frame
	var t4 := Time.get_ticks_usec()

	var net: Node = inst.get("network")
	if net != null:
		net.call("set_ley_visible", true)

	print("=== Eastern Highlands Performance Probe ===")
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
	print("  Triangles:           %d" % int(total["tris"]))

	print("\n--- Per-Branch Breakdown ---")
	for bname: String in ["Terrain", "Water"]:
		var bn: Node = inst.get_node_or_null(bname)
		if bn != null:
			var b := _new_bucket()
			_count_mesh_stats(bn, b)
			print("  %-22s  MI=%3d  MMI=%2d  Surf=%3d  Tris=%8d" % [bname, int(b["mesh_instances"]), int(b["multimesh_instances"]), int(b["surfaces"]), int(b["tris"])])
	if net != null:
		for ch_name: String in ["Highways", "Trails", "Megaliths", "LeyLines", "Settlements", "Caravans"]:
			var ch: Node = net.get_node_or_null(ch_name)
			if ch != null:
				var b := _new_bucket()
				_count_mesh_stats(ch, b)
				print("  Network/%-14s  MI=%3d  MMI=%2d  Surf=%3d  Tris=%8d" % [ch_name, int(b["mesh_instances"]), int(b["multimesh_instances"]), int(b["surfaces"]), int(b["tris"])])

	var sample_h: float = float(inst.call("height_at", 120000.0, 220000.0))
	print("  sample_height_at:    %.2f m" % sample_h)

	inst.queue_free()
	await process_frame

	# Shared settlement ground benchmark (EsperGround on Guari)
	var tg0 := Time.get_ticks_usec()
	var g := EsperGround.new()
	g.data_dir = "res://data/guari/"
	var ok_load := bool(g.load_data())
	var tg1 := Time.get_ticks_usec()
	var tr := Node3D.new()
	var wr := Node3D.new()
	root.add_child(tr)
	root.add_child(wr)
	if ok_load:
		g.build(tr, wr)
	var tg2 := Time.get_ticks_usec()
	print("\n--- Shared Settlement Ground (Guari EsperGround) ---")
	print("  load_data():         %7.1f ms" % [(tg1 - tg0) / 1000.0])
	print("  build():             %7.1f ms" % [(tg2 - tg1) / 1000.0])
	print("  TOTAL ground:        %7.1f ms" % [(tg2 - tg0) / 1000.0])
	print("  ground_chunks=%d  ground_tris=%d" % [int(g.stats["ground_chunks"]), int(g.stats["ground_tris"])])
	tr.queue_free()
	wr.queue_free()
	await process_frame
	quit(0)
