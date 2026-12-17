extends "res://tests/building_kit/pk_test_case.gd"
## Built-in placement rules and custom ones.


func test_overlap_refused_touching_accepted() -> void:
	var builder := survival_builder()
	build(builder, &"foundation", Vector3(1, 0, 1))
	var same := builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(1.2, 0, 0.8)))
	assert_eq(same.reason, &"overlap", "same cell")
	var next := builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(5, 0, 1)))
	assert_true(next.valid, "other cell")


func test_layers_do_not_collide() -> void:
	var builder := survival_builder()
	var rug := PKBuildable.make(&"rug", "Rug", Vector2i(2, 2))
	rug.layer = 1
	builder.catalog.add(rug)
	build(builder, &"foundation", Vector3(1, 0, 1))
	var preview := builder.preview(rug, PKAim.at(Vector3(1, 0, 1)))
	assert_true(preview.valid, "a rug (layer 1) overlaps a foundation (layer 0): %s" % preview.reason)


func test_zone_rule() -> void:
	var builder := city_builder()
	builder.zone_provider = func(position: Vector3, _cell: Vector3i) -> StringName:
		return &"water" if position.x > 10.0 else &"grass"
	build(builder, &"road", Vector3(10.5, 0, 0.5))
	build(builder, &"road", Vector3(8.5, 0, 0.5))
	var wet := builder.preview(piece(builder, &"house"), PKAim.at(Vector3(11, 0, 2)))
	assert_eq(wet.reason, &"wrong_zone", "one cell of the house is in the water")
	var dry := builder.preview(piece(builder, &"house"), PKAim.at(Vector3(9, 0, 2)))
	assert_true(dry.valid, "on grass next to the road: %s" % dry.reason)
	var allowed := PKBuildable.make(&"dock", "Dock")
	allowed.allowed_zones = [&"water"]
	assert_eq(builder.preview(allowed, PKAim.at(Vector3(3.5, 0, 5.5))).reason, &"wrong_zone", "dock only on water")
	assert_true(builder.preview(allowed, PKAim.at(Vector3(15.5, 0, 5.5))).valid)


func test_slope_rule() -> void:
	var builder := survival_builder()
	var tilted := Vector3(0, 1, 0).rotated(Vector3.RIGHT, deg_to_rad(40.0))
	var steep := builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(1, 0, 1), tilted))
	assert_eq(steep.reason, &"too_steep", "40° > 35°")
	var gentle := Vector3(0, 1, 0).rotated(Vector3.RIGHT, deg_to_rad(20.0))
	assert_true(builder.preview(piece(builder, &"foundation"), PKAim.at(Vector3(1, 0, 1), gentle)).valid)


func test_surface_rule_walls_and_stacking() -> void:
	var builder := survival_builder()
	var painting := PKBuildable.make(&"painting", "Painting")
	painting.snap = PKBuildable.Snap.SURFACE
	painting.surface = PKBuildable.Surface.WALL
	painting.align_to_normal = true
	painting.size = Vector3(0.8, 0.05, 0.6)
	builder.catalog.add(painting)
	assert_eq(builder.preview(painting, PKAim.at(Vector3(0, 1, 0), Vector3.UP)).reason, &"wrong_surface", "not on a floor")
	var on_wall := builder.preview(painting, PKAim.at(Vector3(0, 1.5, 0), Vector3.BACK))
	assert_true(on_wall.valid, "on a wall: %s" % on_wall.reason)
	assert_near(on_wall.placement.get_basis().y, Vector3.BACK, "aligned to the wall normal")
	var table := build(builder, &"table", Vector3(5, 0, 5))
	var lamp := builder.preview(piece(builder, &"lamp"), PKAim.at(Vector3(5, 0.8, 5), Vector3.UP, table.uid))
	assert_true(lamp.valid, "a lamp is stackable: %s" % lamp.reason)
	var second_table := builder.preview(piece(builder, &"table"), PKAim.at(Vector3(5, 0.8, 5), Vector3.UP, table.uid))
	assert_eq(second_table.reason, &"cannot_stack", "a table is not stackable")
	var placed_lamp := builder.place(lamp).placements[0]
	var on_lamp := builder.preview(piece(builder, &"lamp"), PKAim.at(Vector3(5, 1.3, 5), Vector3.UP, placed_lamp.uid))
	assert_eq(on_lamp.reason, &"cannot_stack", "nothing goes on a lamp")


func test_needs_foundation() -> void:
	var builder := survival_builder()
	var post := PKBuildable.make(&"post", "Post")
	post.snap = PKBuildable.Snap.SURFACE
	post.size = Vector3(0.3, 2, 0.3)
	post.needs_foundation = true
	post.stackable = true
	builder.catalog.add(post)
	assert_eq(builder.preview(post, PKAim.at(Vector3(1, 0, 1))).reason, &"needs_foundation", "on the ground")
	var foundation := build(builder, &"foundation", Vector3(1, 0, 1))
	var on_top := builder.preview(post, PKAim.at(Vector3(1, 0.4, 1), Vector3.UP, foundation.uid))
	assert_true(on_top.valid, "on a foundation: %s" % on_top.reason)
	var table := build(builder, &"table", Vector3(7, 0, 7))
	assert_eq(builder.preview(post, PKAim.at(Vector3(7, 0.8, 7), Vector3.UP, table.uid)).reason, &"needs_foundation", "a table is no foundation")


func test_limit_per_type_and_tag() -> void:
	var builder := city_builder()
	build(builder, &"tower", Vector3(0.5, 0, 0.5))
	build(builder, &"tower", Vector3(2.5, 0, 0.5))
	assert_eq(builder.preview(piece(builder, &"tower"), PKAim.at(Vector3(4.5, 0, 0.5))).reason, &"limit_reached")
	builder.remove(builder.layout.get_all()[0].uid)
	assert_true(builder.preview(piece(builder, &"tower"), PKAim.at(Vector3(4.5, 0, 0.5))).valid, "room again after a demolition")
	var limit := PKLimitRule.new()
	limit.tag_limits = {&"road": 1}
	builder.rules.append(limit)
	build(builder, &"road", Vector3(8.5, 0, 8.5))
	assert_eq(builder.preview(piece(builder, &"road"), PKAim.at(Vector3(9.5, 0, 8.5))).reason, &"limit_reached", "one road allowed by tag")


func test_nearby_rule() -> void:
	var builder := city_builder()
	assert_eq(builder.preview(piece(builder, &"house"), PKAim.at(Vector3(3, 0, 3))).reason, &"needs_nearby")
	build(builder, &"road", Vector3(4.5, 0, 2.5))
	assert_true(builder.preview(piece(builder, &"house"), PKAim.at(Vector3(3, 0, 3))).valid, "touching the road")
	assert_eq(builder.preview(piece(builder, &"house"), PKAim.at(Vector3(2, 0, 3))).reason, &"needs_nearby", "one cell away")


func test_bounds_rule() -> void:
	var builder := city_builder()
	builder.grid.bounds = Rect2i(0, 0, 10, 10)
	assert_eq(builder.preview(piece(builder, &"house"), PKAim.at(Vector3(10, 0, 5))).reason, &"out_of_bounds")
	builder.grid.bounds = Rect2i()
	builder.world_bounds = AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))
	assert_eq(builder.preview(piece(builder, &"tower"), PKAim.at(Vector3(6.5, 0, 0.5))).reason, &"out_of_bounds", "world bounds")


func test_custom_rules_and_order() -> void:
	var builder := city_builder()
	var calls := []
	builder.rules.append(PKCallableRule.make(func(context: PKPlacementContext) -> StringName:
		calls.append(context.buildable.id)
		return &"too_far" if context.placement.position.x > 20.0 else &""))
	assert_eq(builder.preview(piece(builder, &"tower"), PKAim.at(Vector3(25.5, 0, 0.5))).reason, &"too_far")
	assert_true(builder.preview(piece(builder, &"tower"), PKAim.at(Vector3(5.5, 0, 0.5))).valid)
	# A per-piece rule, and a disabled one.
	var never := PKCallableRule.make(func(_context: PKPlacementContext) -> StringName: return &"never")
	piece(builder, &"park").rules = [never]
	assert_eq(builder.preview(piece(builder, &"park"), PKAim.at(Vector3(5, 0, 5))).reason, &"never")
	never.enabled = false
	assert_true(builder.preview(piece(builder, &"park"), PKAim.at(Vector3(5, 0, 5))).valid)
	assert_true(calls.size() >= 3, "the custom rule ran")
	PKText.reason_texts[&"too_far"] = "Too far from the town."
	assert_eq(PKText.reason(&"too_far"), "Too far from the town.")
	PKText.reason_texts.erase(&"too_far")


func test_rejected_signal_carries_reason() -> void:
	var builder := city_builder()
	var reasons := []
	builder.rejected.connect(func(reason: StringName, _buildable: PKBuildable) -> void: reasons.append(reason))
	builder.place_at(piece(builder, &"house"), Vector3(3, 0, 3))
	assert_eq(reasons, [&"needs_nearby"])
