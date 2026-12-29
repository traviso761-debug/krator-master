extends SceneTree
## do the ways people have worn lie on the floors they were drawn for? (a floor's UVs against its shader's `worn`)
func _initialize() -> void:
	var host: Node = (load("res://longsong.tscn") as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	host.set("enable_crowd", false)
	root.add_child(host)
	for i in 4:
		await process_frame
	var zones: Dictionary = host.get("zones")
	for zn: String in zones:
		for c: Node in (zones[zn] as Node).find_children("*", "MeshInstance3D", true, false):
			var am := (c as MeshInstance3D).mesh as ArrayMesh
			if am == null:
				continue
			for s in am.get_surface_count():
				var mat := am.surface_get_material(s) as ShaderMaterial
				if mat == null:
					continue
				var w: Variant = mat.get_shader_parameter("worn")
				if not w is PackedVector4Array:
					continue
				var n := int(mat.get_shader_parameter("worn_n"))
				var uv: PackedVector2Array = am.surface_get_arrays(s)[Mesh.ARRAY_TEX_UV]
				var lo := Vector2(INF, INF)
				var hi := -lo
				for u: Vector2 in uv:
					lo = lo.min(u)
					hi = hi.max(u)
				var on := 0
				for j in n:
					var p: Vector4 = (w as PackedVector4Array)[j]
					if p.x > lo.x - 1.0 and p.x < hi.x + 1.0 and p.y > lo.y - 1.0 and p.y < hi.y + 1.0:
						on += 1
				print("WORN %-10s %-18s %2d of %2d points on the floor (floor %s..%s, first point %.1f %.1f; the zone stands at %s)" % [zn, c.name, on, n, lo.snappedf(0.1), hi.snappedf(0.1), (w as PackedVector4Array)[0].x, (w as PackedVector4Array)[0].y, (zones[zn] as Node3D).global_position])
	quit(0)
