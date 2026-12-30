extends StaticBody3D
## A static body whose shapes are added straight to the physics server, not as CollisionShape3D nodes (perf pass 2026-12-11).
##
## Erehwon City's room walls, floors, stairs and furniture were ~98,000 CollisionShape3D nodes (~0.5 GB, and a long stall as
## the town entered the tree). The builder runs on a worker thread, where touching the physics server races its step, so it
## only queues (shape, transform) pairs here; they are added on the main thread when the body enters the tree. The Shape3D
## resources are kept referenced by the body (the shared prototype shapes are also held by their caches).

var pending: Array = []     # [Shape3D, Transform3D] in this body's frame, not yet on the server
var kept: Array = []        # the shapes on the server (kept alive with the body)
var shape_count := 0


func queue_shape(shape: Shape3D, xf: Transform3D) -> void:
	pending.append([shape, xf])
	shape_count += 1


## THE CHUNKS (perf, 2026-12-14): a town's walls, floors and furniture queued on one body went onto the physics server in one
## frame as the town entered the tree (10,000 to 51,000 shapes and a town-wide body for a lake town). Before it enters the tree,
## split() moves its queued shapes into bodies of one cell_m cell each (by the shape's origin in this body's frame), so a
## mount can add them a few at a time over frames: each body's shapes still go on at once (a body whose shapes change rebuilds
## its whole compound shape), and each body's bounds are its cell's, not the town's. Returns the new bodies, not in the tree,
## to be added as this body's children (at its origin, in its layers and mask as they are now: a later change to this body's
## layers does not reach them); this body is left with no queued shapes (its own CollisionShape3D children stay).
func split(cell_m: float, min_shapes := 64) -> Array:
	var out: Array = []
	if is_inside_tree() or pending.size() < min_shapes or cell_m <= 0.0:
		return out
	var by_cell := {}
	for e_v: Variant in pending:
		var o: Vector3 = ((e_v as Array)[1] as Transform3D).origin
		var ck := Vector2i(floori(o.x / cell_m), floori(o.z / cell_m))
		if not by_cell.has(ck):
			by_cell[ck] = []
		(by_cell[ck] as Array).append(e_v)
	var keys: Array = by_cell.keys()
	keys.sort()
	for ck_v: Variant in keys:
		var ck: Vector2i = ck_v
		var b: StaticBody3D = (get_script() as GDScript).new()
		b.name = "%s_c%d_%d" % [name, ck.x, ck.y]
		b.collision_layer = collision_layer
		b.collision_mask = collision_mask
		for e_v: Variant in (by_cell[ck] as Array):
			b.call("queue_shape", (e_v as Array)[0], (e_v as Array)[1])
		out.append(b)
	shape_count -= pending.size()
	pending.clear()
	return out


## Freed with its shapes still on it, the body is emptied by the physics server from the front: every shape taken off moves all
## those behind it, so a body of n costs n x n (2026-12-25). Taken off here from the end first, each costs one. Only the
## queued ones: a CollisionShape3D child's shapes were on before them and are its own to take off
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and not kept.is_empty():
		var rid := get_rid()
		var n := PhysicsServer3D.body_get_shape_count(rid)
		for i in range(n - 1, maxi(n - kept.size(), 0) - 1, -1):
			PhysicsServer3D.body_remove_shape(rid, i)


func _enter_tree() -> void:
	if pending.is_empty():
		return
	var rid := get_rid()
	for e_v: Variant in pending:
		var e: Array = e_v
		PhysicsServer3D.body_add_shape(rid, (e[0] as Shape3D).get_rid(), e[1] as Transform3D)
		kept.append(e[0])
	pending.clear()
