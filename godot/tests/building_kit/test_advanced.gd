extends "res://tests/building_kit/pk_test_case.gd"
## Structural integrity, upgrades, health and repairs, blueprints, autotiling.


## A tower of walls on a foundation, with stability on (each wall loses 30 %).
func _tower(levels: int) -> Dictionary:
	var builder := survival_builder()
	builder.stability_enabled = true
	builder.min_stability = 0.3
	piece(builder, &"wall").stability_loss = 0.3
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var walls: Array[PKPlacement] = []
	var below := foundation
	var point := Vector3(1, 0.4, 1.9)
	for i in levels:
		var preview := builder.preview(piece(builder, &"wall"), PKAim.at(point, Vector3.UP, below.uid))
		if not preview.valid:
			return {"builder": builder, "foundation": foundation, "walls": walls, "refused": preview}
		var wall: PKPlacement = builder.place(preview).placements[0]
		walls.append(wall)
		below = wall
		point = wall.to_world(Vector3(0, 3, 0))
	return {"builder": builder, "foundation": foundation, "walls": walls}


func test_stability_decreases_and_refuses() -> void:
	var tower := _tower(6)
	var walls: Array[PKPlacement] = tower.walls
	assert_near(tower.foundation.stability, 1.0, "the ground holds fully")
	assert_near(walls[0].stability, 0.7, "first wall")
	assert_near(walls[1].stability, 0.49, "second wall", 0.001)
	assert_eq(walls.size(), 3, "0.7, 0.49, 0.343 then 0.24 < 0.3: the fourth is refused")
	assert_eq(tower.refused.reason, &"unstable")
	assert_true(tower.refused.placement.stability < 0.3, "the preview carries the stability (for the ghost colour)")


func test_stability_off_allows_any_height() -> void:
	var builder := survival_builder()
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var below := foundation
	var point := Vector3(1, 0.4, 1.9)
	for i in 8:
		var wall := build(builder, &"wall", point, 0.0, below.uid)
		below = wall
		point = wall.to_world(Vector3(0, 3, 0))
	assert_eq(builder.layout.count_of(&"wall"), 8)


func test_collapse_when_support_weakens() -> void:
	# A floor held by two walls: removing one keeps it (the other holds), removing both drops it.
	var builder := survival_builder()
	builder.stability_enabled = true
	var floor_piece := PKBuildable.make(&"floor", "Floor", Vector2i.ONE)
	floor_piece.size = Vector3(2, 0.15, 2)
	floor_piece.snap = PKBuildable.Snap.SOCKET
	floor_piece.sockets = [PKSocket.make(&"floor_foot", Vector3(0, 0, 1), 0.0, [&"wall_top"])]
	builder.catalog.add(floor_piece)
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	var front := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, a.uid)
	var back := build(builder, &"wall", Vector3(1, 0.4, 0.1), 180.0, a.uid)
	var upper := build(builder, &"floor", front.to_world(Vector3(0, 3, 0)), 0.0, front.uid)
	assert_true(upper.supports.has(front.uid) and upper.supports.has(back.uid), "held by both walls: %s" % [upper.supports])
	var result := builder.remove(front.uid)
	assert_eq(result.placements.size(), 1, "the back wall still holds the floor")
	assert_true(builder.layout.has(upper.uid))
	builder.remove(back.uid)
	assert_false(builder.layout.has(upper.uid), "nothing holds it any more")


func test_cascade_by_weakness() -> void:
	var tower := _tower(3)
	var builder: PKBuilder = tower.builder
	var walls: Array[PKPlacement] = tower.walls
	# A weaker material at the bottom: the top wall drops under the minimum and falls.
	builder.min_stability = 0.3
	var weak := PKBuildable.make(&"weak_wall", "Weak wall")
	weak.size = Vector3(2, 3, 0.2)
	weak.strength = 0.5
	weak.stability_loss = 0.3
	weak.snap = PKBuildable.Snap.SOCKET
	weak.sockets = piece(builder, &"wall").sockets
	builder.catalog.add(weak)
	piece(builder, &"wall").upgrade_to = weak
	var result := builder.upgrade(walls[1].uid)
	assert_true(result.ok, "%s" % result.reason)
	assert_near(walls[1].stability, 0.49 if 0.49 < 0.5 else 0.5, "capped by its strength", 0.001)
	assert_eq(builder.remove(walls[0].uid).placements.size(), 3, "removing the bottom wall drops the two above")


func test_upgrade_in_place_and_undo() -> void:
	var builder := survival_builder({&"wood": 20, &"stone": 20})
	var stone_wall := PKBuildable.make(&"stone_wall", "Stone wall", Vector2i.ONE, {&"stone": 6})
	stone_wall.size = Vector3(2, 3, 0.3)
	stone_wall.snap = PKBuildable.Snap.SOCKET
	stone_wall.sockets = piece(builder, &"wall").sockets
	stone_wall.max_health = 300.0
	builder.catalog.add(stone_wall)
	var wall_piece := piece(builder, &"wall")
	wall_piece.upgrade_to = stone_wall
	wall_piece.upgrade_cost = {&"stone": 3}
	wall_piece.max_health = 100.0
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, foundation.uid)
	var roof := build(builder, &"roof", wall.to_world(Vector3(0, 3, 0)), 0.0, wall.uid)
	builder.damage(wall.uid, 50.0)
	var events := []
	builder.upgraded.connect(func(p: PKPlacement, previous: PKBuildable) -> void: events.append([p.buildable_id, previous.id]))
	var result := builder.upgrade(wall.uid)
	assert_true(result.ok, "%s" % result.reason)
	assert_eq(wall.buildable_id, &"stone_wall")
	assert_eq(builder.cost_handler.count(&"stone"), 20 - 4 - 3, "upgrade cost paid")
	assert_eq(wall.paid, {&"wood": 4, &"stone": 3}, "paid grows: refunds cover the upgrade")
	assert_near(wall.get_health(), 150.0, "half health stays half health")
	assert_true(builder.layout.has(roof.uid) and roof.supports.has(wall.uid), "what rests on it stays")
	assert_eq(builder.layout.count_of(&"stone_wall"), 1)
	assert_eq(builder.layout.count_of(&"wall"), 0)
	assert_eq(builder.can_upgrade(wall.uid), &"no_upgrade", "no further tier")
	assert_true(builder.undo().ok)
	assert_eq(wall.buildable_id, &"wall", "undo goes back to wood")
	assert_eq(builder.cost_handler.count(&"stone"), 20 - 4, "and refunds the upgrade")
	assert_eq(wall.paid, {&"wood": 4})
	assert_eq(events.size(), 2)
	var wallet: PKWalletCost = builder.cost_handler
	wallet.amounts[&"stone"] = 0
	assert_eq(builder.upgrade(wall.uid).reason, &"cannot_afford")


func test_save_keeps_upgrades_and_health() -> void:
	var builder := survival_builder()
	var tough := piece(builder, &"table")
	tough.max_health = 80.0
	var table := build(builder, &"table", Vector3(3, 0, 3))
	builder.damage(table.uid, 30.0)
	var loaded := survival_builder()
	piece(loaded, &"table").max_health = 80.0
	loaded.load_data(builder.to_data())
	assert_near(loaded.layout.get_piece(table.uid).get_health(), 50.0)


func test_damage_destroy_loot_and_repair() -> void:
	var builder := survival_builder({&"wood": 50, &"stone": 50})
	var wall_piece := piece(builder, &"wall")
	wall_piece.max_health = 100.0
	wall_piece.destroy_refund_percent = 25.0
	wall_piece.loot = {&"nails": 2}
	wall_piece.repair_cost_percent = 50.0
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, foundation.uid)
	var roof := build(builder, &"roof", wall.to_world(Vector3(0, 3, 0)), 0.0, wall.uid)
	var hits := []
	builder.damaged.connect(func(p: PKPlacement, amount: float) -> void: hits.append(amount))
	assert_eq(builder.damage(foundation.uid, 10.0).reason, &"indestructible", "foundations have no health here")
	builder.damage(wall.uid, 60.0)
	assert_near(wall.get_health(), 40.0)
	assert_true(wall.is_damaged())
	assert_eq(builder.repair_cost(wall.uid), {&"wood": 2}, "60 % missing × 50 % of 4 wood, rounded up")
	assert_true(builder.repair(wall.uid).ok)
	assert_false(wall.is_damaged())
	assert_eq(builder.cost_handler.count(&"wood"), 50 - 4 - 3 - 2)
	assert_eq(builder.repair(wall.uid).reason, &"not_damaged")
	var gone := []
	builder.destroyed.connect(func(p: PKPlacement, items: Dictionary) -> void: gone.append([p.buildable_id, items]))
	var result := builder.damage(wall.uid, 500.0)
	assert_true(result.ok)
	assert_false(builder.layout.has(wall.uid), "destroyed")
	assert_false(builder.layout.has(roof.uid), "the roof on it collapses")
	assert_eq(gone.size(), 2)
	assert_eq(gone[1][1], {&"wood": 1, &"nails": 2}, "25 % of 4 wood + loot")
	assert_eq(builder.cost_handler.count(&"nails"), 2)
	assert_eq(hits, [60.0, 500.0])


func test_blueprint_roundtrip_rotation_and_cost() -> void:
	var builder := survival_builder({&"stone": 100, &"wood": 100})
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, a.uid)
	var roof := build(builder, &"roof", wall.to_world(Vector3(0, 3, 0)), 0.0, wall.uid)
	var blueprint := builder.make_blueprint([roof.uid, wall.uid, a.uid], "Shed")
	assert_eq(blueprint.size(), 3)
	assert_eq(blueprint.entries[0].id, &"foundation", "the grounded piece is the anchor")
	assert_eq(blueprint.get_cost(builder.catalog), {&"stone": 4, &"wood": 7})
	# JSON round trip.
	var data: Dictionary = JSON.parse_string(JSON.stringify(blueprint.to_data()))
	var copy := PKBlueprint.from_data(data)
	assert_eq(copy.size(), 3)
	assert_eq(copy.title, "Shed")
	# Put it down turned by a quarter, away from the first one.
	var drag := builder.blueprint_preview(copy, PKAim.at(Vector3(9.2, 0, 9.1)), 90.0)
	assert_eq(drag.valid_count, 3, "every piece fits: %s" % drag.first_reason())
	assert_eq(drag.total_cost, {&"stone": 4, &"wood": 7})
	var placed_wall: PKPlacement = drag.previews[1].placement
	assert_near(drag.previews[0].placement.position, Vector3(9, 0, 9), "anchor snapped to the grid")
	assert_near(placed_wall.position, Vector3(9, 0, 9) + Vector3(0, 0.4, 1).rotated(Vector3.UP, -PI / 2.0), "turned around the anchor")
	assert_near(placed_wall.angle, 90.0)
	var result := builder.place_many(drag)
	assert_eq(result.placements.size(), 3)
	var new_wall := result.placements[1]
	var new_roof := result.placements[2]
	assert_true(new_wall.uid > 0 and new_wall.supports.has(result.placements[0].uid), "supports point to the new pieces")
	assert_true(new_roof.supports.has(new_wall.uid))
	assert_eq(new_roof.parent_uid, new_wall.uid)
	assert_eq(builder.cost_handler.count(&"stone"), 100 - 8)
	# The same spot again overlaps.
	var again := builder.blueprint_preview(copy, PKAim.at(Vector3(9.2, 0, 9.1)), 90.0)
	assert_eq(again.valid_count, 0)
	assert_eq(again.previews[1].reason, &"needs_foundation", "a piece whose holder is refused is refused too")
	builder.undo()
	assert_eq(builder.layout.size(), 3, "one undo removes the whole blueprint")


func test_blueprint_with_missing_buildable() -> void:
	var builder := survival_builder()
	var data := {"format": "building_kit_blueprint", "title": "Odd", "entries": [
		{"id": "foundation", "pos": [0, 0, 0], "angle": 0, "grounded": true, "on_grid": true},
		{"id": "statue", "pos": [3, 0, 0], "angle": 0, "grounded": true}]}
	var blueprint := PKBlueprint.from_data(data)
	assert_eq(blueprint.missing_ids(builder.catalog), [&"statue"] as Array[StringName])
	var drag := builder.blueprint_preview(blueprint, PKAim.at(Vector3(5, 0, 5)))
	assert_eq(drag.valid_count, 1)
	assert_eq(drag.previews[1].reason, &"no_buildable")
	assert_eq(PKBlueprint.from_data({"format": "nope"}).size(), 0)


func test_autotile_shapes() -> void:
	assert_eq(PKAutotile.shape_of(0), {"shape": "single", "angle": 0.0})
	assert_eq(PKAutotile.shape_of(PKAutotile.EAST), {"shape": "end", "angle": 0.0})
	assert_eq(PKAutotile.shape_of(PKAutotile.SOUTH), {"shape": "end", "angle": 90.0})
	assert_eq(PKAutotile.shape_of(PKAutotile.NORTH | PKAutotile.SOUTH), {"shape": "straight", "angle": 90.0})
	assert_eq(PKAutotile.shape_of(PKAutotile.WEST | PKAutotile.NORTH), {"shape": "corner", "angle": 180.0})
	assert_eq(PKAutotile.shape_of(15 & ~PKAutotile.WEST), {"shape": "t", "angle": 270.0})
	assert_eq(PKAutotile.shape_of(15), {"shape": "cross", "angle": 0.0})
	var builder := city_builder()
	builder.place_many(builder.drag_preview(piece(builder, &"road"), PKAim.at(Vector3(0.5, 0, 0.5)), PKAim.at(Vector3(2.5, 0, 2.5))))
	var corner := builder.layout.piece_at_plane(Vector3(2.5, 0, 0.5))
	assert_eq(PKAutotile.shape_of(PKAutotile.mask_of(builder.layout, corner, &"road", 1.0)).shape, "corner")
	var end := builder.layout.piece_at_plane(Vector3(0.5, 0, 0.5))
	assert_eq(PKAutotile.mask_of(builder.layout, end, &"road", 1.0), PKAutotile.EAST)


func test_layout_indices_follow_changes() -> void:
	var builder := survival_builder()
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, a.uid)
	assert_eq(builder.layout.dependents_of(a.uid), [wall.uid] as Array[int])
	assert_eq(builder.layout.count_tagged(&"foundation"), 1)
	builder.remove(wall.uid)
	assert_eq(builder.layout.dependents_of(a.uid), [] as Array[int])
	assert_eq(builder.layout.count_of(&"wall"), 0)
	builder.undo()
	assert_eq(builder.layout.dependents_of(a.uid), [wall.uid] as Array[int], "back after undo")
	builder.layout.clear()
	assert_eq(builder.layout.count_of(&"foundation"), 0)


func test_undo_skips_pieces_destroyed_since() -> void:
	var builder := survival_builder()
	piece(builder, &"table").max_health = 10.0
	var keep := build(builder, &"table", Vector3(1, 0, 1))
	var table := build(builder, &"table", Vector3(5, 0, 5))
	builder.damage(table.uid, 50.0)
	assert_false(builder.layout.has(table.uid))
	var result := builder.undo()
	assert_true(result.ok, "the stale action is skipped: %s" % result.reason)
	assert_false(builder.layout.has(keep.uid), "and the one before it is undone")
	assert_eq(builder.undo().reason, &"nothing_to_undo")
