extends RefCounted
## THE VISITOR'S BODY: a round foot and a straight side, not a capsule.
##
## A capsule's straight side runs parallel to the edge of every jamb, pier and bench there is. Within a millimetre or two of such an
## edge the engine's distance test between the two gives up and calls them stuck: `move_and_slide` then reports six contacts with the
## floor and travels nowhere, whichever way one pushes, until one jumps. `tests/walker_corner_test.gd` holds 245 of 3,150 capsules at
## corners of every kind and none of these: the same outline (0.36 m about, 1.74 m high), the same kerb of 0.14 m climbed.
## (Found by the walk through the whole building: at the portal of the Gate the walker stood still for a minute and a half.)

const R := 0.36
const H := 1.74

static func round_foot(b: CharacterBody3D, r := R, h := H) -> void:
	for c in b.get_children():
		if c is CollisionShape3D:
			b.remove_child(c)
			c.queue_free()
	var foot := SphereShape3D.new()
	foot.radius = r
	var side := CylinderShape3D.new()
	side.radius = r
	side.height = h - r
	for q: Array in [["Foot", foot, r], ["Side", side, r + (h - r) * 0.5]]:
		var cs := CollisionShape3D.new()
		cs.name = q[0]
		cs.shape = q[1]
		cs.position = Vector3(0.0, q[2], 0.0)
		b.add_child(cs)
