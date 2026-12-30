extends "res://krator/region_map_ground.gd"
## THE SE BASINS ON THE REGION MAP (M; krator/region_map.gd): its ground, waters and the places its minimap names (sb_map.gd).
## Their click is the minimap's: the camera there, with Shift the walker.


func prepare() -> void:
	super.prepare()
	title = "THE SE BASINS"


func viewer() -> Array:
	var cam: Camera3D = scene.get("cam")
	var w: Node3D = scene.get("walker")
	if cam == null:
		return []
	var p: Vector3 = region.call("local_to_scene", w.global_position if bool(scene.get("walk_mode")) and w != null else cam.global_position)
	var f := -cam.global_transform.basis.z
	return [Vector2(p.x, p.z), Vector2(f.x, f.z)]


func places() -> Array:
	var out: Array = []
	var m: Node = scene.get("map")
	if m == null:
		return out
	for r_v: Variant in (m.call("named_places") as Array):
		var r: Array = r_v
		if (r[0] as Vector2).is_finite():
			out.append({"p": r[0], "name": r[1], "rank": 1 if float(r[3]) >= 60.0 else 2, "col": r[2], "view": {}})
	return out
