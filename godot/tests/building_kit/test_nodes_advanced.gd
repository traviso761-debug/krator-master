extends "res://tests/building_kit/pk_test_case.gd"
## Build nodes: MultiMesh batches under load, floor levels, autotiling, navigation rebakes,
## blueprints, selection boxes, upgrade and repair modes, the HUD for them.


func _system_3d(catalog: PKCatalog = null) -> PKBuildSystem3D:
	var root := Node3D.new()
	add_to_tree(root)
	var system := PKBuildSystem3D.new()
	system.catalog = catalog if catalog != null else survival_catalog()
	system.grid_cell_size = Vector3(2, 3, 2)
	system.input_enabled = false
	root.add_child(system)
	return system


func test_multimesh_batches_5000_pieces() -> void:
	var catalog := survival_catalog()
	catalog.get_buildable(&"foundation").batch_render = true
	var system := _system_3d(catalog)
	var pieces := []
	for i in 5000:
		pieces.append({"uid": i + 1, "id": "foundation", "pos": [(i % 70) * 2 + 1, 0, (i / 70) * 2 + 1], "angle": 0, "cell": [i % 70, 0, i / 70]})
	var started := Time.get_ticks_usec()
	var result := system.load_data({"format": "building_kit", "version": 1, "pieces": pieces})
	var load_ms := (Time.get_ticks_usec() - started) / 1000.0
	started = Time.get_ticks_usec()
	assert_eq(system.get_batched_count(&"foundation"), 5000, "one MultiMesh draws them all")
	var flush_ms := (Time.get_ticks_usec() - started) / 1000.0
	assert_true(result.ok)
	var multimeshes := system.find_children("PKBatch_*", "MultiMeshInstance3D", true, false)
	assert_eq(multimeshes.size(), 1, "the default box piece has one mesh")
	# Still pickable: each copy has a box collision.
	var node := system.get_node_of(77)
	assert_true(node is StaticBody3D and system.uid_of(node) == 77)
	started = Time.get_ticks_usec()
	system.builder.remove(77)
	await wait_frames(1)
	var demolish_ms := (Time.get_ticks_usec() - started) / 1000.0
	assert_eq(system.get_batched_count(&"foundation"), 4999)
	started = Time.get_ticks_usec()
	for i in 60:
		system.controller.select_buildable(&"wall")
		system.controller.aim(PKAim.at(Vector3(41, 0.4, 41.9), Vector3.UP, 1001))
	var aim_ms := (Time.get_ticks_usec() - started) / 1000.0 / 60.0
	print("    multimesh 5000: load + nodes %.0f ms, first flush %.1f ms, demolish + frame %.1f ms, aim + ghost %.3f ms" % [load_ms, flush_ms, demolish_ms, aim_ms])
	assert_true(aim_ms < 8.0, "aiming stays cheap with 5000 pieces (%.3f ms)" % aim_ms)


func test_levels_hide_upper_floors_and_aim_at_the_floor() -> void:
	var catalog := survival_catalog()
	var system := _system_3d(catalog)
	system.max_level = 2
	system.controller.max_level = 2
	var table := catalog.get_buildable(&"table")
	var low := system.builder.place_at(table, Vector3(3, 0, 3)).placements[0]
	system.set_level(1)
	assert_eq(system.controller.level, 1)
	var aim := system.aim_along(Vector3(5, 20, 5), Vector3.DOWN)
	assert_near(aim.position, Vector3(5, 3, 5), "the cursor lands on the floor of level 1")
	var high := system.builder.place_at(table, aim.position).placements[0]
	assert_near(high.position.y, 3.0)
	system.set_level(0)
	assert_false(system.get_node_of(high.uid).visible, "level 1 is hidden from the ground floor")
	assert_true(system.get_node_of(low.uid).visible)
	assert_eq((system.get_node_of(high.uid) as CollisionObject3D).collision_layer, 0, "and the cursor goes through it")
	system.set_level(1)
	assert_true(system.get_node_of(high.uid).visible)
	system.set_level(5)
	assert_eq(system.controller.level, 2, "clamped to max_level")


func test_2d_autotile_variants() -> void:
	var root := Node2D.new()
	add_to_tree(root)
	var system := PKBuildSystem2D.new()
	system.input_enabled = false
	system.grid_cell_size = Vector2(10, 10)
	var builder := city_builder()
	var road := piece(builder, &"road")
	road.autotile_tag = &"road"
	for shape in PKAutotile.SHAPES:
		var holder := Node2D.new()
		holder.name = shape
		road.variant_scenes[shape] = _pack(holder)
	system.catalog = builder.catalog
	root.add_child(system)
	var b := system.builder
	b.place_many(b.drag_preview(road, PKAim.at(Vector3(5, 0, 5)), PKAim.at(Vector3(25, 0, 25))))
	var corner := b.layout.piece_at_plane(Vector3(25, 0, 5))
	var end := b.layout.piece_at_plane(Vector3(5, 0, 5))
	var middle := b.layout.piece_at_plane(Vector3(15, 0, 5))
	assert_eq(system.get_variant(corner.uid), "corner")
	assert_eq(system.get_variant(end.uid), "end")
	assert_eq(system.get_variant(middle.uid), "straight")
	assert_eq(system.get_node_of(corner.uid).get_child(0).name, &"corner")
	b.place_at(road, Vector3(15, 0, 15))
	assert_eq(system.get_variant(middle.uid), "t", "a new neighbour turns the straight into a T")
	b.remove(b.layout.piece_at_plane(Vector3(15, 0, 15)).uid)
	assert_eq(system.get_variant(middle.uid), "straight", "and back")


func _pack(node: Node) -> PackedScene:
	var scene := PackedScene.new()
	scene.pack(node)
	node.free()
	return scene


func test_navigation_rebake_is_requested_after_building() -> void:
	var root := Node3D.new()
	add_to_tree(root)
	var region := NavigationRegion3D.new()
	region.navigation_mesh = NavigationMesh.new()
	region.navigation_mesh.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	root.add_child(region)
	var system := PKBuildSystem3D.new()
	system.catalog = survival_catalog()
	system.grid_cell_size = Vector3(2, 3, 2)
	system.input_enabled = false
	system.navigation_region = region
	region.add_child(system)
	system.rebaker.delay = 0.05
	await wait_frames(2)
	var before := system.rebaker.bake_count
	for i in 5:
		system.builder.place_at(piece(system.builder, &"table"), Vector3(i * 3, 0, 0))
	assert_true(system.rebaker.is_waiting(), "a bake is pending")
	await get_tree().create_timer(0.3).timeout
	assert_eq(system.rebaker.bake_count - before, 1, "five pieces in a row: one bake")


func test_controller_blueprint_flow() -> void:
	var builder := survival_builder({&"stone": 100, &"wood": 100})
	var controller := PKBuildController.new(builder)
	var a := build(builder, &"foundation", Vector3(1, 0, 1))
	build(builder, &"wall", Vector3(1, 0.4, 1.9), 0.0, a.uid)
	controller.set_mode(PKBuildController.Mode.SELECT)
	controller.aim(PKAim.at(Vector3(-0.5, 0, -0.5)))
	controller.press()
	controller.aim(PKAim.at(Vector3(2.5, 0, 2.5)))
	assert_true(controller.is_selecting_area())
	controller.release()
	assert_eq(controller.get_selection().size(), 2, "the box selects both pieces")
	var blueprint := controller.save_selection_as_blueprint("Corner")
	assert_true(blueprint != null and controller.blueprints.has(blueprint))
	controller.select_blueprint(blueprint)
	assert_eq(controller.mode, PKBuildController.Mode.BUILD)
	controller.aim(PKAim.at(Vector3(9, 0, 9)))
	assert_true(controller.drag != null and controller.drag.valid_count == 2, "ghosts of the whole blueprint")
	controller.rotate(1)
	assert_near(controller.angle, 90.0, "blueprints turn by quarter turns")
	controller.press()
	assert_eq(builder.layout.size(), 4)
	controller.cancel()
	assert_eq(controller.blueprint, null)
	# Shift + click toggles pieces in and out of the selection.
	controller.set_mode(PKBuildController.Mode.SELECT)
	controller.aim(PKAim.at(Vector3(1, 0.2, 1), Vector3.UP, a.uid))
	controller.press(null, true)
	controller.release()
	controller.press(null, true)
	controller.release()
	assert_eq(controller.get_selection().size(), 0)


func test_upgrade_and_repair_modes_through_the_controller() -> void:
	var builder := survival_builder({&"stone": 50, &"wood": 50})
	var stone := PKBuildable.make(&"stone_table", "Stone table", Vector2i.ONE, {&"stone": 3})
	stone.snap = PKBuildable.Snap.SURFACE
	stone.size = Vector3(1.2, 0.8, 0.8)
	builder.catalog.add(stone)
	var table_piece := piece(builder, &"table")
	table_piece.upgrade_to = stone
	table_piece.max_health = 50.0
	table_piece.cost = {&"wood": 4}
	stone.max_health = 120.0
	var table := build(builder, &"table", Vector3(5, 0, 5))
	var controller := PKBuildController.new(builder)
	var messages := []
	controller.message.connect(func(text: String, _e: bool) -> void: messages.append(text))
	controller.set_mode(PKBuildController.Mode.UPGRADE)
	controller.aim(PKAim.at(Vector3(5, 0.4, 5), Vector3.UP, table.uid))
	controller.press()
	assert_eq(table.buildable_id, &"stone_table")
	assert_true(messages.back().contains("Stone table"))
	builder.damage(table.uid, 60.0)
	controller.set_mode(PKBuildController.Mode.REPAIR)
	controller.aim(PKAim.at(Vector3(5, 0.4, 5), Vector3.UP, table.uid))
	controller.press()
	assert_false(table.is_damaged(), "repaired")


func test_hud_shows_new_modes_and_blueprints_tab() -> void:
	var root := Node3D.new()
	add_to_tree(root)
	var catalog := survival_catalog()
	catalog.get_buildable(&"wall").max_health = 100.0
	catalog.get_buildable(&"wall").upgrade_to = catalog.get_buildable(&"roof")
	var system := PKBuildSystem3D.new()
	system.catalog = catalog
	system.grid_cell_size = Vector3(2, 3, 2)
	system.input_enabled = false
	system.max_level = 1
	root.add_child(system)
	var layer := CanvasLayer.new()
	root.add_child(layer)
	var hud := PKBuildHUD.new()
	layer.add_child(hud)
	hud.bind(system)
	await wait_frames(1)
	assert_true(hud.mode_bar.get_mode_button(PKBuildController.Mode.UPGRADE).visible, "upgrade mode shown: the catalog has upgrades")
	assert_true(hud.mode_bar.get_mode_button(PKBuildController.Mode.REPAIR).visible, "repair mode shown: pieces have health")
	assert_true(hud.mode_bar._level_box.visible, "floor buttons shown")
	var a := system.builder.place_at(catalog.get_buildable(&"foundation"), Vector3(1, 0, 1)).placements[0]
	system.builder.place_at(catalog.get_buildable(&"wall"), Vector3(1, 0.4, 1.9), 0.0, false, Vector3.UP, a.uid)
	system.set_mode(PKBuildController.Mode.SELECT)
	system.controller.select_area(Vector3(-1, 0, -1), Vector3(3, 0, 3))
	assert_true(hud.blueprint_button.visible, "save button in the select mode")
	hud.blueprint_button.pressed.emit()
	await wait_frames(1)
	assert_eq(system.controller.blueprints.size(), 1)
	assert_true(hud.catalog_panel._categories.has(PKCatalogPanel.BLUEPRINTS), "a Blueprints tab appears")
	assert_eq(hud.catalog_panel.get_current_category(), PKCatalogPanel.BLUEPRINTS)
	var button: Button = hud.catalog_panel._row.get_child(hud.catalog_panel._row.get_child_count() - 1)
	button.pressed.emit()
	assert_eq(system.controller.blueprint, system.controller.blueprints[0])
	system.builder.stability_enabled = true
	system.set_mode(PKBuildController.Mode.SELECT)
	system.controller.aim(PKAim.at(Vector3(1, 0.2, 1), Vector3.UP, a.uid))
	assert_true(hud.info_detail.text.contains("Stability"), "stability shown: %s" % hud.info_detail.text)


func test_stability_ghost_colour() -> void:
	var system := _system_3d()
	var builder := system.builder
	builder.stability_enabled = true
	var a := builder.place_at(piece(builder, &"foundation"), Vector3(1, 0, 1)).placements[0]
	var strong := builder.preview(piece(builder, &"wall"), PKAim.at(Vector3(1, 0.4, 1.9), Vector3.UP, a.uid))
	var weak := PKPreview.new()
	weak.valid = true
	weak.placement = strong.placement.duplicate_pose()
	weak.placement.stability = builder.min_stability
	assert_true(system.ghost_color(strong).g > system.ghost_color(weak).g - 0.2 and system.ghost_color(weak).is_equal_approx(system.weak_color), "a barely stable piece is amber")
	assert_true(system.ghost_color(strong).is_equal_approx(system.weak_color.lerp(system.valid_color, (strong.placement.stability - builder.min_stability) / (1.0 - builder.min_stability))))
