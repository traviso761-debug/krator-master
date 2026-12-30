extends SceneTree
## WHAT EVERYTHING WEIGHS: triangles (times how often a thing stands there) and pieces to draw, zone by zone, and the heaviest meshes with the room each takes up. A mesh as large
## as the whole place is drawn whichever way one looks, and again for every ring of the sun's shadow:
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "what it weighs" -- godot --headless --path godot -s res://citadel/tools/weigh.gd -- --no-gi --no-people [--zones=...] [--top=12]
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 3:
		return false
	var top := 12
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--top="):
			top = int(a.get_slice("=", 1))
	var zones: Dictionary = host.get("zones")
	var sum := [0, 0]
	for id: String in zones:
		var l: Array = []
		var tris := 0
		var draws := 0
		var far := 0
		for g: Node in (zones[id] as Node3D).find_children("*", "GeometryInstance3D", true, false):
			var m: Mesh = null
			var many := 1
			if g is MeshInstance3D:
				m = (g as MeshInstance3D).mesh
			elif g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
				var mm := (g as MultiMeshInstance3D).multimesh
				m = mm.mesh
				many = mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
			if m == null or many == 0:
				continue
			var t := 0
			for s in m.get_surface_count():
				t += (m.surface_get_array_index_len(s) if m is ArrayMesh else 0) / 3
			var box := (g as VisualInstance3D).get_aabb()
			var wide := Vector2(box.size.x, box.size.z).length()
			tris += t * many
			draws += m.get_surface_count()
			if wide > 90.0:
				far += t * many
			l.append([t * many, str(g.name), many, wide, box.size.snappedf(0.1), (g as GeometryInstance3D).visibility_range_end])
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		sum[0] += tris
		sum[1] += draws
		print("%-8s %6.2f M triangles, %5d pieces; %5.2f M of them in meshes more than 90 m across" % [id, tris / 1e6, draws, far / 1e6])
		for j in mini(top, l.size()):
			print("      %8d  %-34s x%-5d %5.0f m  %s  to %s m" % [l[j][0], str(l[j][1]).left(34), l[j][2], l[j][3], l[j][4], str(l[j][5])])
	print("weigh: %.2f M triangles in %d pieces" % [sum[0] / 1e6, sum[1]])
	quit(0)
	return true
