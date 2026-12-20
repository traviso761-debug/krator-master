extends "res://tests/building_kit/pk_test_case.gd"
## Boxes, grid snapping, rotation conventions, layout queries.


func test_box_overlap_and_touch() -> void:
	var a := PKBox.make(Vector3.ZERO, Vector3.ONE)
	assert_true(a.overlaps(PKBox.make(Vector3(1.5, 0, 0), Vector3.ONE)), "half overlap")
	assert_false(a.overlaps(PKBox.make(Vector3(2, 0, 0), Vector3.ONE)), "touching faces do not overlap")
	assert_false(a.overlaps(PKBox.make(Vector3(0, 2.5, 0), Vector3.ONE)), "above")
	var turned := PKBox.make(Vector3(2.3, 0, 0), Vector3.ONE, Basis(Vector3.UP, PI / 4.0))
	assert_true(a.overlaps(turned), "a diamond corner reaches in (2.3 - 1.41 < 1)")
	var far_turned := PKBox.make(Vector3(2.5, 0, 0), Vector3.ONE, Basis(Vector3.UP, PI / 4.0))
	assert_false(a.overlaps(far_turned), "the diamond corner stays out")


func test_box_ray_and_point() -> void:
	var box := PKBox.make(Vector3(0, 1, 0), Vector3(1, 1, 1))
	assert_near(box.ray_distance(Vector3(0, 1, -5), Vector3(0, 0, 1)), 4.0, "ray hits the front face")
	assert_eq(box.ray_distance(Vector3(3, 1, -5), Vector3(0, 0, 1)), -1.0, "ray misses")
	assert_true(box.has_point(Vector3(0.5, 1.5, 0.5)))
	assert_false(box.has_point(Vector3(0.5, 2.5, 0.5)))
	var aabb := PKBox.make(Vector3.ZERO, Vector3(1, 1, 1), Basis(Vector3.UP, PI / 4.0)).get_aabb()
	assert_near(aabb.size.x, 2.0 * sqrt(2.0), "aabb of a turned box", 0.01)


func test_angle_convention_matches_2d() -> void:
	# 90° clockwise from above: forward (+Z) turns to -X, like Vector2(0, 1).rotated(PI / 2).
	var placement := PKPlacement.make(PKBuildable.make(&"x"), Vector3.ZERO, 90.0)
	assert_near(placement.to_world(Vector3(0, 0, 1)), Vector3(-1, 0, 0), "forward after a quarter turn")
	var flat := Vector2(0, 1).rotated(PI / 2.0)
	assert_near(Vector3(flat.x, 0, flat.y), Vector3(-1, 0, 0), "same as 2D")
	assert_near(placement.world_angle(0.0), 90.0)
	placement.flipped = true
	assert_near(placement.to_world(Vector3(1, 0, 0)), Vector3(0, 0, -1), "flip mirrors local X")


func test_grid_snap_odd_even_and_rotation_keeps_offset() -> void:
	var grid := PKGrid.make(Vector3(1, 1, 1))
	var one := PKBuildable.make(&"one", "", Vector2i(1, 1))
	var long := PKBuildable.make(&"long", "", Vector2i(2, 1))
	var snapped := grid.snap(Vector3(3.3, 0, 5.8), one)
	assert_near(snapped.position, Vector3(3.5, 0, 5.5), "1x1 on a cell centre")
	assert_eq(snapped.cell, Vector3i(3, 0, 5))
	var even := grid.snap(Vector3(3.3, 0, 5.8), long)
	assert_near(even.position, Vector3(3.0, 0, 5.5), "2x1 on a cell corner in X")
	assert_eq(even.cell, Vector3i(2, 0, 5))
	var turned := grid.snap(Vector3(3.3, 0, 5.8), long, 90.0)
	assert_near(turned.position, Vector3(3.5, 0, 6.0), "turned 2x1 stays under the cursor")
	assert_eq(PKGrid.turned_cells(long, 90.0), Vector2i(1, 2))
	assert_eq(grid.footprint(turned.cell, long, 90.0).size(), 2)
	# The footprint still covers the cursor after the turn.
	var covers := false
	for cell in grid.footprint(turned.cell, long, 90.0):
		covers = covers or cell == grid.cell_of(Vector3(3.3, 0, 5.8))
	assert_true(covers, "the turned footprint covers the aimed cell")


func test_grid_heights_and_bounds() -> void:
	var grid := PKGrid.make(Vector3(2, 3, 2), Vector3(10, 0, 0))
	grid.snap_height = true
	var block := PKBuildable.make(&"block")
	var snapped := grid.snap(Vector3(11.0, 4.0, 1.0), block)
	assert_near(snapped.position, Vector3(11, 3, 1), "levels of 3 m, origin shifted")
	assert_eq(snapped.cell.y, 1)
	grid.bounds = Rect2i(0, 0, 4, 4)
	assert_true(grid.contains(Vector3i(3, 0, 3), block))
	assert_false(grid.contains(Vector3i(4, 0, 0), block))
	assert_false(grid.contains(Vector3i(3, 0, 3), PKBuildable.make(&"big", "", Vector2i(2, 1))))


func test_layout_queries() -> void:
	var builder := survival_builder()
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	var b := build(builder, &"foundation", Vector3(3, 0, 1))
	assert_eq(builder.layout.size(), 2)
	assert_eq(builder.layout.count_of(&"foundation"), 2)
	assert_eq(builder.layout.count_tagged(&"foundation"), 2)
	assert_eq(builder.layout.piece_at_plane(Vector3(3.2, 0, 1.4)), b, "plane picking")
	var hit := builder.layout.raycast(Vector3(1, 5, 1), Vector3.DOWN)
	assert_eq(hit.get("piece"), a, "ray picking")
	assert_near(hit.get("distance", -1.0), 4.6, "ray distance to the top", 0.01)
	var sockets := builder.layout.sockets_near(Vector3(2, 0.4, 1), 0.3)
	assert_eq(sockets.size(), 2, "the shared edge has a socket on each side")
	var far := build(builder, &"foundation", Vector3(41, 0, 41))
	assert_eq(builder.layout.near(AABB(Vector3(40, -1, 40), Vector3(2, 2, 2))), [far] as Array[PKPlacement], "spatial index")


func test_catalog_categories_and_validate() -> void:
	var catalog := survival_catalog()
	catalog.buildables[0].category = &"base"
	catalog.buildables[1].category = &"walls"
	catalog.buildables[2].category = &"base"
	var categories := catalog.get_categories()
	assert_eq(categories[0], &"base")
	assert_eq(categories[1], &"walls")
	assert_eq(catalog.in_category(&"base").size(), 2)
	assert_eq(catalog.get_buildable(&"wall").display_name, "Wall")
	catalog.add(PKBuildable.make(&"wall"))
	var issues := catalog.validate()
	assert_true(Array(issues).any(func(issue: String) -> bool: return issue.contains("Two buildables")), "duplicate id reported")
	assert_true(Array(issues).any(func(issue: String) -> bool: return issue.contains("floor_edge")), "socket type with no piece reported")
