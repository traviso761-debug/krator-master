extends "res://tests/building_kit/pk_test_case.gd"
## Demolition cascades, moves, undo, saves.


func _house(builder: PKBuilder) -> Dictionary:
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var wall := build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, foundation.uid)
	var roof := build(builder, &"roof", Vector3(1, 3.4, 1.9), 0.0, wall.uid)
	return {"foundation": foundation, "wall": wall, "roof": roof}


func test_cascade_demolition_and_refund() -> void:
	var builder := survival_builder({&"stone": 20, &"wood": 20})
	var house := _house(builder)
	assert_eq(builder.dependents_of(house.foundation.uid).size(), 2, "wall and roof rest on it")
	var removed := []
	builder.removed.connect(func(p: PKPlacement, _refund: Dictionary) -> void: removed.append(p.buildable_id))
	var result := builder.remove(house.foundation.uid)
	assert_true(result.ok)
	assert_eq(removed, [&"roof", &"wall", &"foundation"], "top first")
	assert_eq(builder.layout.size(), 0)
	assert_eq(result.refund, {&"wood": 2 + 1, &"stone": 2}, "50 % of each, rounded down")


func test_no_cascade_refuses() -> void:
	var builder := survival_builder()
	var house := _house(builder)
	builder.demolish_cascade = false
	assert_eq(builder.remove(house.foundation.uid).reason, &"supports_others")
	assert_true(builder.remove(house.roof.uid).ok, "the top piece can go")


func test_undo_place_remove_move() -> void:
	var builder := survival_builder({&"stone": 20, &"wood": 20})
	var house := _house(builder)
	assert_eq(builder.last_action(), "place")
	assert_true(builder.undo().ok)
	assert_false(builder.layout.has(house.roof.uid), "roof undone")
	assert_eq(builder.cost_handler.count(&"wood"), 16, "undo refunds in full")
	# Demolish the foundation (cascade), then undo: everything is back, refund taken back.
	var before := builder.cost_handler.count(&"stone")
	builder.remove(house.foundation.uid)
	assert_eq(builder.layout.size(), 0)
	assert_true(builder.undo().ok)
	assert_eq(builder.layout.size(), 2, "foundation and wall restored")
	assert_true(builder.layout.has(house.wall.uid), "with the same uids")
	assert_eq(builder.cost_handler.count(&"stone"), before, "refund taken back")
	assert_eq(builder.layout.get_piece(house.wall.uid).supports, [house.foundation.uid] as Array[int], "supports kept")
	# Move a table and undo the move.
	var table := build(builder, &"table", Vector3(9, 0, 9))
	var preview := builder.preview(piece(builder, &"table"), PKAim.at(Vector3(12, 0, 9)), 45.0, false, [table.uid])
	assert_true(builder.move(table.uid, preview).ok)
	assert_near(table.position, Vector3(12, 0, 9))
	assert_near(table.angle, 45.0)
	assert_true(builder.undo().ok)
	assert_near(table.position, Vector3(9, 0, 9), "moved back")
	assert_near(table.angle, 0.0)


func test_undo_refused_when_refund_cannot_be_taken_back() -> void:
	var builder := survival_builder({&"stone": 4})
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	builder.remove(foundation.uid)
	(builder.cost_handler as PKWalletCost).amounts[&"stone"] = 0  # the player spent the refund
	var result := builder.undo()
	assert_eq(result.reason, &"cannot_afford")
	assert_eq(builder.layout.size(), 0, "nothing restored for free")
	assert_true(builder.can_undo(), "the action stays to retry later")


func test_undo_remove_blocked_by_new_piece() -> void:
	var builder := survival_builder()
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	builder.remove(foundation.uid)
	build(builder, &"table", Vector3(1, 0, 1))
	builder._undo.pop_back()  # the table came from elsewhere (another player, a script)
	var result := builder.undo()
	assert_eq(result.reason, &"overlap", "the spot is taken")
	assert_false(builder.layout.has(foundation.uid))
	assert_eq(survival_builder().undo().reason, &"nothing_to_undo")


func test_move_refused_when_holding_others() -> void:
	var builder := survival_builder()
	var house := _house(builder)
	var preview := builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(9, 0, 9)), 0.0, false, [house.foundation.uid])
	assert_eq(builder.move(house.foundation.uid, preview).reason, &"supports_others")


func test_undo_limit() -> void:
	var builder := city_builder(100000)
	builder.undo_limit = 3
	for i in 5:
		build(builder, &"road", Vector3(i + 0.5, 0, 0.5))
	var undone := 0
	while builder.undo().ok:
		undone += 1
	assert_eq(undone, 3)
	assert_eq(builder.layout.size(), 2)


func test_save_and_load_roundtrip() -> void:
	var builder := survival_builder({&"stone": 20, &"wood": 20})
	var house := _house(builder)
	var table := build(builder, &"table", Vector3(7.3, 0, 5.1), 30.0)
	table.data = {"color": "red"}
	var text := builder.to_json()
	var data: Dictionary = JSON.parse_string(text)
	assert_eq(data.format, "building_kit")
	assert_eq(int(data.version), PKBuilder.SAVE_VERSION)
	var loaded := survival_builder({&"stone": 0})
	var events := [0]
	loaded.reset.connect(func() -> void: events[0] += 1)
	var result := loaded.load_json(text)
	assert_true(result.ok)
	assert_eq(events[0], 1)
	assert_eq(loaded.layout.size(), 4)
	var wall := loaded.layout.get_piece(house.wall.uid)
	assert_near(wall.position, house.wall.position)
	assert_eq(wall.parent_uid, house.foundation.uid)
	assert_eq(wall.paid, {&"wood": 4}, "paid kept: refunds stay honest after a load")
	var loaded_table := loaded.layout.get_piece(table.uid)
	assert_near(loaded_table.angle, 30.0)
	assert_eq(loaded_table.data, {"color": "red"})
	assert_eq(loaded.dependents_of(house.foundation.uid).size(), 2, "supports survive a save")
	assert_false(loaded.can_undo(), "undo starts empty after a load")
	var fresh := loaded.place_at(piece(loaded, &"table"), Vector3(15, 0, 15))
	assert_true(fresh.placements[0].uid > table.uid, "new uids do not collide")


func test_load_survives_removed_buildables() -> void:
	var builder := survival_builder()
	var house := _house(builder)
	build(builder, &"table", Vector3(9, 0, 9))
	var data := builder.to_data()
	# A later version of the game removed the wall.
	var catalog := survival_catalog()
	catalog.buildables = catalog.buildables.filter(func(b: PKBuildable) -> bool: return b.id != &"wall")
	var loaded := PKBuilder.new(catalog)
	loaded.grid = PKGrid.make(Vector3(2, 3, 2))
	var result := loaded.load_data(data)
	assert_true(result.ok)
	assert_eq(result.skipped_ids, [&"wall"] as Array[StringName])
	assert_eq(loaded.layout.size(), 3)
	var roof := loaded.layout.get_piece(house.roof.uid)
	assert_true(roof.grounded and roof.supports.is_empty(), "the roof stays where it was")
	assert_eq(loaded.get_unknown_entries().size(), 1, "the wall is kept aside")
	var saved_again := loaded.to_data()
	assert_eq(saved_again.pieces.size(), 4, "and written back, so a later fix brings it back")


func test_bad_saves() -> void:
	var builder := survival_builder()
	assert_eq(builder.load_json("not json").reason, &"bad_save")
	assert_eq(builder.load_data({"format": "other", "pieces": []}).reason, &"bad_save")
	assert_eq(builder.load_data({"format": "building_kit", "version": 99, "pieces": []}).reason, &"save_too_new")
	var duplicate := {"format": "building_kit", "version": 1, "pieces": [
		{"uid": 3, "id": "table", "pos": [0, 0, 0]}, {"uid": 3, "id": "table", "pos": [5, 0, 5]}, "junk"]}
	var result := builder.load_data(duplicate)
	assert_true(result.ok)
	assert_eq(builder.layout.size(), 2, "duplicate uid renumbered, junk ignored")
