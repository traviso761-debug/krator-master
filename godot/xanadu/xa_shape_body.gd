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


func _enter_tree() -> void:
	if pending.is_empty():
		return
	var rid := get_rid()
	for e_v: Variant in pending:
		var e: Array = e_v
		PhysicsServer3D.body_add_shape(rid, (e[0] as Shape3D).get_rid(), e[1] as Transform3D)
		kept.append(e[0])
	pending.clear()
