extends SceneTree
## Probe (not a test): every visual node anywhere in the SE basins scene whose underside stands well over the drawn ground
## and which is wide, by class. Hunts the grey sheet in the sky (PLAN issue 12/15).

var scene: Node3D = null
var frame := 0


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	var region: RefCounted = scene.get("region")
	var stack: Array = [scene]
	var n := 0
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		stack.append_array(nd.get_children())
		var vi := nd as VisualInstance3D
		if vi == null or not vi.is_visible_in_tree():
			continue
		var ab: AABB = vi.global_transform * vi.get_aabb()
		if ab.size.x < 60.0 and ab.size.z < 60.0:
			continue
		var cen := ab.get_center()
		var sc: Vector3 = region.call("local_to_scene", Vector3(cen.x, 0.0, cen.z))
		var gh := float(region.call("height_at", sc.x, sc.z))
		var up := ab.position.y - gh
		if up > 40.0 or (ab.size.y < 8.0 and ab.position.y - gh > 15.0):
			n += 1
			print("SKYPROBE %s %s up %+.0f size %.0fx%.0fx%.0f at %s" % [vi.get_class(), str(scene.get_path_to(vi)), up,
				ab.size.x, ab.size.y, ab.size.z, str(cen.round())])
			if str(vi.name).begins_with("se_lake") or str(vi.get_parent().name).begins_with("se_lake"):
				var lid := str(vi.name) if str(vi.name).begins_with("se_lake") else str(vi.get_parent().name)
				for L_v: Variant in region.get("region_lakes"):
					if str((L_v as Dictionary).get("id", "")).replace(".", "_") == lid:
						var bx: Array = (L_v as Dictionary)["box"]
						var mx := 0.5 * (float(bx[0]) + float(bx[2]))
						var mz := 0.5 * (float(bx[1]) + float(bx[3]))
						print("SKYLAKE %s level %s box %s h(mid) %.1f scene-centre %s" % [lid, str((L_v as Dictionary)["level"]),
							str(bx), float(region.call("height_at", mx, mz)), str(sc.round())])
	print("SKYPROBE done %d" % n)
	quit(0)
	return true
