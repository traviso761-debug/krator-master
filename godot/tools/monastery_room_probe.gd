extends SceneTree
## Lists what the monastery case puts in one room (interiors.json box, page frame): every node under Items and every
## mesh bucket whose bounds touch the room, with its page-frame bounds, so a room's dressing can be audited.
##   godot --headless --path godot --script res://tools/monastery_room_probe.gd -- <room_id>

const ValleyMonastery := preload("res://oidong/ov_monastery.gd")


func _initialize() -> void:
	var rid := OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "lr.hours"
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/oidong-valley/longsong/ground.json"))
	var town := Node3D.new()
	root.add_child(town)
	var mo = ValleyMonastery.new()
	if not mo.build(town, g["monastery"]):
		quit(3)
		return
	var box: Array = []
	for r_v in (mo.imeta.get("rooms", []) as Array):
		if str(r_v.get("id", "")) == rid:
			box = r_v["box"]
	if box.is_empty():
		print("ROOM ", rid, " not found")
		quit(2)
		return
	var lo := Vector3(float(box[0]), float(box[1]), float(box[2]))
	var hi := Vector3(float(box[3]), float(box[4]), float(box[5]))
	print("ROOM ", rid, " ", lo, " .. ", hi)
	var node: Node3D = mo.node
	var inv: Transform3D = node.global_transform.affine_inverse()
	for mi_v in node.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var ab := mi.mesh.get_aabb()
		var xf := inv * mi.global_transform
		var a := Vector3(INF, INF, INF)
		var b := -a
		for ix in 2:
			for iy in 2:
				for iz in 2:
					var p := xf * (ab.position + ab.size * Vector3(ix, iy, iz))
					a = a.min(p)
					b = b.max(p)
		if b.x < lo.x or a.x > hi.x or b.y < lo.y or a.y > hi.y or b.z < lo.z or a.z > hi.z:
			continue
		var big := (b - a).length() > 40.0
		print("MESH ", "BIG " if big else "", mi.get_parent().name, "/", mi.name, " ", a.snappedf(0.01), " .. ", b.snappedf(0.01), " surf=", mi.mesh.get_surface_count())
	for mm_v in node.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := mm_v as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		var mab := mmi.multimesh.mesh.get_aabb()
		var mxf := inv * mmi.global_transform
		for i in mmi.multimesh.instance_count:
			var ixf := mxf * mmi.multimesh.get_instance_transform(i)
			var c := ixf * (mab.position + mab.size * 0.5)
			if c.x < lo.x or c.x > hi.x or c.y < lo.y - 0.5 or c.y > hi.y or c.z < lo.z or c.z > hi.z:
				continue
			var bot := ixf * mab.position
			var top := ixf * (mab.position + mab.size)
			print("INST ", mmi.name, " #", i, " centre=", c.snappedf(0.01), " ylo=", snappedf(minf(bot.y, top.y), 0.01), " yhi=", snappedf(maxf(bot.y, top.y), 0.01), " size=", (mab.size * ixf.basis.get_scale()).snappedf(0.01), " label=", mmi.get_meta("krator", {}).get("label", "") if mmi.get_meta("krator", {}) is Dictionary else "")
	quit(0)
