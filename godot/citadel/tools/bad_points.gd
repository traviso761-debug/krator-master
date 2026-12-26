extends SceneTree
## POINTS THAT BREAK A PICTURE: a normal or a tangent of no length, or the two along one line, makes a pixel of no colour at all, and the glow spreads it into a white ball
## as large as a head, with a black speck in the middle, that comes and goes as one walks. Every mesh of the zones, as it was made (furniture included):
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "points that break a picture" -- godot --headless --path godot -s res://citadel/tools/bad_points.gd -- --no-gi --no-people [--zones=a,b]
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 3:
		return false
	var seen := {}
	var all := 0
	var bad := 0
	var zones: Dictionary = host.get("zones")
	for id: String in zones:
		for g: Node in (zones[id] as Node3D).find_children("*", "GeometryInstance3D", true, false):
			var m: Mesh = (g as MeshInstance3D).mesh if g is MeshInstance3D else ((g as MultiMeshInstance3D).multimesh.mesh if g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null else null)
			if m == null or not m is ArrayMesh or seen.has(m):
				continue
			seen[m] = true
			for s in m.get_surface_count():
				var r := _look(m.surface_get_arrays(s))
				all += r[0]
				if r[1] + r[2] + r[3] > 0:
					bad += r[1] + r[2] + r[3]
					var mt := m.surface_get_material(s)
					print("  %s %s surface %d (%s): of %d points %d without a normal, %d without a tangent, %d with the two along one line; the first at %s" % [id, g.name, s,
						str(g.get_meta("key", "")) if mt == null else mt.resource_name, r[0], r[1], r[2], r[3], str(r[4])])
	print("bad_points: %d of %d in %d meshes" % [bad, all, seen.size()])
	quit(1 if bad > 0 else 0)
	return true


## [points, without a normal, without a tangent, normal and tangent along one line, where the first is]
func _look(a: Array) -> Array:
	var out := [0, 0, 0, 0, Vector3.INF]
	if a.is_empty() or a[Mesh.ARRAY_NORMAL] == null:
		return out
	var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var T: PackedFloat32Array = a[Mesh.ARRAY_TANGENT] if a[Mesh.ARRAY_TANGENT] != null else PackedFloat32Array()
	out[0] = N.size()
	for i in N.size():
		var q := N[i]
		var why := 0
		if not q.length_squared() > 0.25:
			why = 1
		elif not T.is_empty():
			var t := Vector3(T[i * 4], T[i * 4 + 1], T[i * 4 + 2])
			if not t.length_squared() > 0.25:
				why = 2
			elif not q.cross(t).length_squared() > 1e-6:
				why = 3
		if why > 0:
			if out[1] + out[2] + out[3] == 0:
				out[4] = V[i]
			out[why] += 1
	return out
