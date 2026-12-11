extends RefCounted
## The scene's drawn load split by group, for the perf gate's render-CPU hunt (tests/xanadu_open_perf.gd --groups): every
## GeometryInstance3D visible in the tree, keyed by its first two names under the scene root ("flora/Flora_..." keyed by the
## first name and the node name's stem). Per group: nodes, surfaces (a surface of a drawn node is a draw call before culling
## and shadows), instances (a multimesh's visible instances, 1 for a mesh), and shadow casters. Counts, not timings: the split
## says where the render CPU's work comes from, the gate's render_cpu_ms what it costs.


static func count(scene: Node) -> Dictionary:
	var out := {}
	_walk(scene, scene, out)
	return out


static func _key(scene: Node, n: Node) -> String:
	var path := str(scene.get_path_to(n)).split("/")
	var a := path[0] if path.size() > 0 else "?"
	var b := ""
	if path.size() > 1:
		b = path[1]
		# a node's own name's stem (Flora_<tile>_<n> -> Flora; MM_<key> -> MM): the groups stay a handful
		var cut := b.find("_")
		if cut > 0:
			b = b.left(cut)
		var d := b.find("@")
		if d > 0:
			b = b.left(d)
		b = b.rstrip("0123456789")
	return a + ("/" + b if b != "" else "")


static func _walk(scene: Node, n: Node, out: Dictionary) -> void:
	if n is Node3D and not (n as Node3D).visible:
		return
	if n is GeometryInstance3D:
		var gi := n as GeometryInstance3D
		var surf := 0
		var inst := 0
		if gi is MultiMeshInstance3D:
			var mm := (gi as MultiMeshInstance3D).multimesh
			if mm != null and mm.mesh != null:
				inst = mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
				surf = mm.mesh.get_surface_count() if inst > 0 else 0
		elif gi is MeshInstance3D:
			var m := (gi as MeshInstance3D).mesh
			if m != null:
				surf = m.get_surface_count()
				inst = 1
		else:
			surf = 1
			inst = 1
		if surf > 0:
			var k := _key(scene, n)
			if not out.has(k):
				out[k] = {"nodes": 0, "surfaces": 0, "instances": 0, "shadow_surfaces": 0}
			var g: Dictionary = out[k]
			g["nodes"] += 1
			g["surfaces"] += surf
			g["instances"] += inst
			if gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				g["shadow_surfaces"] += surf
	for c in n.get_children():
		_walk(scene, c, out)
