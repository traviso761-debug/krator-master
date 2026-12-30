extends "res://sanctum/sn_touch.gd"
## WHAT A HAND CAN DO in the House of the Ninth Spoke: the Sanctum's interface ([E], [Alt], [Ctrl], the bag, notes, chests) with this house's words and
## goods (krator/interact/README.md, "A building with tables of its own"). Whose words they are: the Keeper of the Left-hand Book's (PLAN.md, section 3)

func _init() -> void:
	words = preload("res://black_ninth/bn_words.gd")
	wares = preload("res://black_ninth/bn_wares.gd")
	Things.data = "res://black_ninth/things.json"
	Things.foliage = "hl."      # (here "l." is lacquer, and the leaves of the garden have keys of their own: bn_herbs.gd)


## A DRAWER IS ITS FRONT. Its box reaches back through the case, and whoever looks down at one of six looks through the depth of three
func _parts(z: Node3D, u: Dictionary) -> Array[AABB]:
	var id := hl_id(z, u)
	if not _boxes.has(id) and u.get("part") is Node3D and str((u["part"] as Node3D).name).begins_with("Slide_Drawer"):
		var part: Node3D = u["part"]
		var own := AABB()
		for m: Node in part.find_children("*", "MeshInstance3D", true, false):
			var b := part.global_transform.affine_inverse() * (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
			own = b if own.size == Vector3.ZERO else own.merge(b)
		if own.size != Vector3.ZERO:
			var l: Array[AABB] = [part.global_transform * AABB(Vector3(own.position.x, own.position.y, own.end.z - 0.05), Vector3(own.size.x, own.size.y, 0.05))]
			_boxes[id] = l
	return super._parts(z, u)
