extends "res://tests/building_kit/pk_test_case.gd"
## Snap points: walls on foundations, roofs on walls, nearest socket, rotation on sockets.


func test_wall_snaps_to_nearest_edge() -> void:
	var builder := survival_builder()
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	# Aim on the top of the foundation, near its +Z edge.
	var preview := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(1.1, 0.4, 1.7), Vector3.UP, foundation.uid))
	assert_true(preview.valid, "wall on the edge: %s" % preview.reason)
	assert_true(preview.snapped_to_socket)
	assert_near(preview.placement.position, Vector3(1, 0.4, 2), "centred on the edge, on top")
	assert_near(preview.placement.angle, 0.0, "along X")
	assert_eq(preview.placement.parent_uid, foundation.uid)
	# Near the +X edge instead: the wall turns along Z.
	var side := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(1.8, 0.4, 0.9), Vector3.UP, foundation.uid))
	assert_near(side.placement.position, Vector3(2, 0.4, 1), "on the +X edge")
	assert_true(is_equal_approx(side.placement.angle, 90.0) or is_equal_approx(side.placement.angle, 270.0), "along Z")


func test_wall_without_socket_is_refused() -> void:
	var builder := survival_builder()
	var preview := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(9, 0, 9)))
	assert_false(preview.valid)
	assert_eq(preview.reason, &"no_socket")


func test_overlapping_sockets_pick_the_free_one_and_the_rotation() -> void:
	var builder := survival_builder()
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	build(builder, &"foundation", Vector3(3, 0, 1))
	var aim := PKAim.at(Vector3(2.0, 0.4, 1.0), Vector3.UP, a.uid)
	# Two sockets at the same place (A's east edge, B's west edge): the player's rotation picks.
	var east := builder.preview(piece(builder, &"wall"), aim, 270.0)
	var west := builder.preview(piece(builder, &"wall"), aim, 90.0)
	assert_near(east.placement.position, west.placement.position, "same spot")
	assert_near(east.placement.angle, 270.0, "faces east")
	assert_near(west.placement.angle, 90.0, "faces west")
	builder.place(east)
	var again := builder.preview(piece(builder, &"wall"), aim, 270.0)
	assert_false(again.valid, "the edge is taken")
	assert_eq(again.reason, &"overlap")
	# Aiming between the shared edge and A's north edge prefers a free socket when both are close.
	builder.socket_radius = 2.0
	var corner := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(1.9, 0.4, 1.5), Vector3.UP, a.uid), 270.0)
	assert_true(corner.valid, "a free socket nearby is chosen: %s" % corner.reason)


func test_free_rotation_step_flips_the_wall() -> void:
	var builder := survival_builder()
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var aim := PKAim.at(Vector3(1, 0.4, 1.8), Vector3.UP, foundation.uid)
	var front := builder.preview(piece(builder, &"wall"), aim, 0.0)
	var back := builder.preview(piece(builder, &"wall"), aim, 180.0)
	assert_near(front.placement.angle, 0.0)
	assert_near(back.placement.angle, 180.0, "turned twice: flipped on the same edge")
	assert_near(front.placement.position, back.placement.position, "rotation keeps the snap point")
	var quarter := builder.preview(piece(builder, &"wall"), aim, 90.0)
	assert_true(is_equal_approx(quarter.placement.angle, 0.0) or is_equal_approx(quarter.placement.angle, 180.0), "a wall on an edge never turns across it")


func test_roof_on_walls_and_wall_on_wall() -> void:
	var builder := survival_builder()
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, foundation.uid)
	assert_near(wall.position, Vector3(1, 0.4, 2))
	var upper := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(1, 3.4, 2), Vector3.UP, wall.uid))
	assert_true(upper.valid, "wall on wall: %s" % upper.reason)
	assert_near(upper.placement.position, Vector3(1, 3.4, 2))
	var roof := builder.preview(piece(builder, &"roof"), PKAim.at(Vector3(1, 3.4, 1.9), Vector3.UP, wall.uid))
	assert_true(roof.valid, "roof on the wall: %s" % roof.reason)
	assert_near(roof.placement.position, Vector3(1, 3.4, 1), "eave on the wall, centred over the foundation")


func test_foundations_chain_by_sockets_and_stand_alone() -> void:
	var builder := survival_builder()
	var first := build(builder, &"foundation", Vector3(1, 0, 1))
	# Aim on the ground just outside the +X edge: the new foundation snaps edge to edge, level.
	var preview := builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(2.3, -0.3, 1.2)))
	assert_true(preview.snapped_to_socket)
	assert_near(preview.placement.position, Vector3(3, 0, 1), "next to it, at the same height")
	var second := builder.place(preview).placements[0]
	assert_eq(second.parent_uid, first.uid)
	assert_true(second.grounded, "edge sockets do not hold: it stands by itself")
	var result := builder.remove(first.uid)
	assert_eq(result.placements.size(), 1, "demolishing the first does not bring the second down")
	assert_true(builder.layout.has(second.uid))


func test_flipped_piece_uses_mirrored_sockets() -> void:
	var builder := survival_builder()
	var corner := PKBuildable.make(&"corner", "Corner")
	corner.snap = PKBuildable.Snap.SOCKET
	corner.can_flip = true
	corner.size = Vector3(1, 1, 1)
	corner.sockets = [PKSocket.make(&"corner_foot", Vector3(0.5, 0, 0), 0.0, [&"foundation_edge"])]
	builder.catalog.add(corner)
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var aim := PKAim.at(Vector3(1, 0.4, 1.9), Vector3.UP, foundation.uid)
	var normal := builder.preview(corner, aim, 0.0, false)
	var mirrored := builder.preview(corner, aim, 0.0, true)
	assert_near(normal.placement.position, Vector3(0.5, 0.4, 2))
	assert_near(mirrored.placement.position, Vector3(1.5, 0.4, 2), "the foot moved to the other side")
	assert_true(mirrored.placement.flipped)
