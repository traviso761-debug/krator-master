extends "res://tests/building_kit/pk_test_case.gd"
## Drag building: lines, L paths, rectangles, outlines, total cost, one undo step.


func test_line_along_dominant_axis_turns_pieces() -> void:
	var builder := survival_builder({&"wood": 100})
	var fence := piece(builder, &"fence")
	var drag := builder.drag_preview(fence, PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(9.2, 0, 2.1)))
	assert_eq(drag.previews.size(), 5, "5 cells along X (x = 1, 3, 5, 7, 9)")
	assert_eq(drag.valid_count, 5)
	for preview in drag.previews:
		assert_near(preview.placement.angle, 0.0, "along X")
		assert_near(preview.placement.position.z, 1.0, "straight line")
	var vertical := builder.drag_preview(fence, PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(1.5, 0, -5)))
	assert_eq(vertical.previews.size(), 4, "z = 1, -1, -3, -5")
	assert_near(vertical.previews[0].placement.angle, 90.0, "turned along Z")
	assert_eq(drag.total_cost, {&"wood": 5})


func test_path_is_an_l_without_duplicate_corner() -> void:
	var builder := city_builder()
	var road := piece(builder, &"road")
	var drag := builder.drag_preview(road, PKAim.at(Vector3(0.5, 0, 0.5)), PKAim.at(Vector3(3.5, 0, 2.5)))
	assert_eq(drag.previews.size(), 6, "4 along X + 2 along Z")
	var cells := {}
	for preview in drag.previews:
		cells[preview.placement.cell] = true
	assert_eq(cells.size(), 6, "no cell twice")
	assert_true(cells.has(Vector3i(3, 0, 0)), "the corner")
	assert_true(cells.has(Vector3i(3, 0, 2)), "the end")
	assert_eq(drag.total_cost, {&"gold": 30})


func test_rect_and_outline() -> void:
	var builder := survival_builder({&"stone": 1000})
	var foundation := piece(builder, &"foundation")
	foundation.drag = PKBuildable.Drag.RECT
	var rect := builder.drag_preview(foundation, PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(7, 0, 5)))
	assert_eq(rect.previews.size(), 12, "4 × 3 foundations")
	assert_eq(rect.total_cost, {&"stone": 48})
	foundation.drag = PKBuildable.Drag.OUTLINE
	var outline := builder.drag_preview(foundation, PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(7, 0, 5)))
	assert_eq(outline.previews.size(), 10, "the border only")
	var park := city_builder().catalog.get_buildable(&"park")
	var city := city_builder()
	var parks := city.drag_preview(park, PKAim.at(Vector3(1.5, 0, 1)), PKAim.at(Vector3(7.5, 0, 3)))
	assert_eq(parks.previews.size(), 6, "3x2 pieces step by their size: 3 × 2")


func test_drag_skips_blocked_cells_and_counts_cost() -> void:
	var builder := city_builder(1000)
	build(builder, &"road", Vector3(2.5, 0, 0.5))
	var drag := builder.drag_preview(piece(builder, &"road"), PKAim.at(Vector3(0.5, 0, 0.5)), PKAim.at(Vector3(4.5, 0, 0.5)))
	assert_eq(drag.previews.size(), 5)
	assert_eq(drag.valid_count, 4, "the existing road is skipped")
	assert_eq(drag.first_reason(), &"overlap")
	assert_eq(drag.total_cost, {&"gold": 20})
	var result := builder.place_many(drag)
	assert_true(result.ok)
	assert_eq(result.placements.size(), 4)
	assert_eq(builder.cost_handler.count(&"gold"), 1000 - 5 - 20)
	assert_eq(builder.layout.size(), 5)
	builder.undo()
	assert_eq(builder.layout.size(), 1, "one undo removes the whole drag")
	assert_eq(builder.cost_handler.count(&"gold"), 1000 - 5, "and refunds it all")


func test_drag_stops_at_budget() -> void:
	var builder := city_builder(12)
	var drag := builder.drag_preview(piece(builder, &"road"), PKAim.at(Vector3(0.5, 0, 0.5)), PKAim.at(Vector3(5.5, 0, 0.5)))
	assert_eq(drag.valid_count, 2, "12 gold pays 2 roads of 5")
	assert_false(drag.affordable)
	assert_eq(drag.previews[2].reason, &"cannot_afford")
	var result := builder.place_many(drag)
	assert_eq(result.placements.size(), 2)
	assert_eq(builder.cost_handler.count(&"gold"), 2)


func test_drag_pieces_do_not_overlap_each_other() -> void:
	var builder := city_builder()
	var house := piece(builder, &"house")
	house.needs_nearby_tag = &""
	house.drag = PKBuildable.Drag.LINE
	var drag := builder.drag_preview(house, PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(7, 0, 1)))
	assert_eq(drag.previews.size(), 4, "2 wide houses step by 2")
	assert_eq(drag.valid_count, 4)
	var result := builder.place_many(drag)
	assert_eq(result.placements.size(), 4)


func test_drag_uses_ground_provider() -> void:
	var builder := survival_builder({&"wood": 50})
	builder.ground_provider = func(point: Vector3) -> Dictionary:
		if point.x > 6.0:
			return {}
		return {"position": Vector3(point.x, point.x * 0.1, point.z), "normal": Vector3.UP}
	var drag := builder.drag_preview(piece(builder, &"fence"), PKAim.at(Vector3(1, 0, 1)), PKAim.at(Vector3(9, 0, 1)))
	assert_near(drag.previews[2].placement.position.y, 0.5, "height from the ground under each piece")
	assert_eq(drag.previews[4].reason, &"no_surface", "no ground there")
	assert_eq(drag.valid_count, 3)


func test_drag_limit() -> void:
	var builder := city_builder(100000)
	builder.max_drag_pieces = 10
	var drag := builder.drag_preview(piece(builder, &"road"), PKAim.at(Vector3(0.5, 0, 0.5)), PKAim.at(Vector3(50.5, 0, 0.5)))
	assert_eq(drag.previews.size(), 10)
