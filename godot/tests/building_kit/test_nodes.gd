extends "res://tests/building_kit/pk_test_case.gd"
## The 2D and 3D build nodes, the controller and the interface (headless).


func _world_3d() -> PKBuildSystem3D:
	var root := Node3D.new()
	add_to_tree(root)
	var ground := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(100, 1, 100)
	shape.shape = box
	shape.position = Vector3(0, -0.5, 0)
	ground.add_child(shape)
	root.add_child(ground)
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.position = Vector3(0, 20, 0.001)
	camera.look_at(Vector3.ZERO)
	camera.current = true
	var system := PKBuildSystem3D.new()
	system.catalog = survival_catalog()
	system.grid_cell_size = Vector3(2, 3, 2)
	system.camera = camera
	system.input_enabled = false
	root.add_child(system)
	return system


func test_3d_place_demolish_undo_with_nodes() -> void:
	var system := _world_3d()
	await wait_physics(3)
	var aim := system.aim_along(Vector3(1, 10, 1), Vector3.DOWN)
	assert_near(aim.position, Vector3(1, 0, 1), "the ray finds the ground")
	var placed := []
	system.placed.connect(func(p: PKPlacement, node: Node3D) -> void: placed.append([p, node]))
	system.select_buildable(&"foundation")
	system.controller.aim(aim)
	assert_true(system.controller.preview.valid, "ghost valid: %s" % system.controller.preview.reason)
	var ghost: Node3D = system._ghosts[0].node
	assert_true(ghost.visible, "a ghost is shown")
	var mesh := system._geometry(ghost)[0]
	assert_true(mesh.material_override is StandardMaterial3D and (mesh.material_override as StandardMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA, "a transparent tinted material")
	assert_near((mesh.material_override as StandardMaterial3D).albedo_color.g, system.valid_color.g, "green")
	system.controller.press(aim)
	system.controller.release(aim)
	assert_eq(placed.size(), 1)
	var node: Node3D = placed[0][1]
	assert_eq(system.uid_of(node), placed[0][0].uid)
	assert_eq(node.collision_layer, system.piece_layer, "the body moved to the piece layer")
	await wait_physics(2)
	# The cursor goes through the foundation for grid pieces...
	system.select_buildable(&"fence")
	assert_eq(system.aim_along(Vector3(1, 10, 1), Vector3.DOWN).hit_uid, 0)
	# ...and hits it for socket pieces: a wall snaps on its edge.
	system.select_buildable(&"wall")
	var top := system.aim_along(Vector3(1, 10, 1.7), Vector3.DOWN)
	assert_eq(top.hit_uid, placed[0][0].uid, "the wall aims at the foundation")
	system.controller.aim(top)
	assert_true(system.controller.preview.valid, "the wall snaps: %s" % system.controller.preview.reason)
	assert_true(system.controller.preview.snapped_to_socket)
	system.controller.aim(PKAim.at(Vector3(1, 0.4, 1), Vector3.UP, placed[0][0].uid))
	assert_false(system.controller.preview.valid, "a wall in the middle of nowhere stays red")
	var colour := (system._geometry(system._ghosts[0].node)[0].material_override as StandardMaterial3D).albedo_color
	assert_near(colour.r, system.invalid_color.r, "red")
	system.set_mode(PKBuildController.Mode.DEMOLISH)
	system.controller.aim(system.aim_along(Vector3(1, 10, 1), Vector3.DOWN))
	assert_eq(system.controller.hover_uid, placed[0][0].uid, "hover in demolish mode")
	assert_true(system._geometry(node)[0].material_overlay != null, "highlighted")
	system.controller.press()
	assert_eq(system.builder.layout.size(), 0)
	await wait_frames(1)
	assert_false(is_instance_valid(node), "the node is freed")
	system.undo()
	assert_eq(system.builder.layout.size(), 1, "undo brings it back")
	assert_true(system.get_node_of(placed[0][0].uid) != null, "with a new node")


func test_3d_save_load_rebuilds_nodes_and_drag() -> void:
	var system := _world_3d()
	await wait_physics(2)
	system.select_buildable(&"fence")
	system.controller.press(PKAim.at(Vector3(1, 0, 1)))
	system.controller.aim(PKAim.at(Vector3(9, 0, 1)))
	assert_eq(system.controller.drag.previews.size(), 5, "dragging a line")
	assert_eq(system._ghosts.filter(func(g: Dictionary) -> bool: return g.node.visible).size(), 5, "5 ghosts")
	system.controller.release()
	assert_eq(system.builder.layout.size(), 5)
	assert_near(system.get_node_of(3).position.y, 0.0, "fences on the ground", 0.01)
	var data := system.to_data()
	system.builder.clear()
	assert_eq(system._nodes.size(), 0)
	system.load_data(data)
	assert_eq(system._nodes.size(), 5, "nodes rebuilt from the save")


func test_3d_move_mode_hides_and_moves() -> void:
	var system := _world_3d()
	await wait_physics(2)
	var table := system.builder.place_at(piece(system.builder, &"table"), Vector3(3, 0, 3)).placements[0]
	system.set_mode(PKBuildController.Mode.MOVE)
	system.controller.aim(PKAim.at(Vector3(3, 0.5, 3), Vector3.UP, table.uid))
	system.controller.press()
	assert_eq(system.controller.moving_uid, table.uid)
	assert_false(system.get_node_of(table.uid).visible, "hidden while carried")
	system.controller.rotate(1)
	system.controller.aim(PKAim.at(Vector3(7, 0, 3)))
	assert_true(system.controller.preview.valid, "%s" % system.controller.preview.reason)
	system.controller.press()
	assert_eq(system.controller.moving_uid, 0)
	assert_true(system.get_node_of(table.uid).visible)
	assert_near(system.get_node_of(table.uid).position, Vector3(7, 0, 3))
	assert_near(table.angle, 90.0)


func _world_2d() -> PKBuildSystem2D:
	var root := Node2D.new()
	add_to_tree(root)
	var tiles := TileMapLayer.new()
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(32, 32)
	tile_set.add_custom_data_layer()
	tile_set.set_custom_data_layer_name(0, "zone")
	tile_set.set_custom_data_layer_type(0, TYPE_STRING)
	var source := TileSetAtlasSource.new()
	var image := Image.create(64, 32, false, Image.FORMAT_RGBA8)
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(32, 32)
	source.create_tile(Vector2i(0, 0))
	source.create_tile(Vector2i(1, 0))
	tile_set.add_source(source, 0)
	source.get_tile_data(Vector2i(0, 0), 0).set_custom_data("zone", "grass")
	source.get_tile_data(Vector2i(1, 0), 0).set_custom_data("zone", "water")
	tiles.tile_set = tile_set
	for x in 20:
		for y in 20:
			tiles.set_cell(Vector2i(x, y), 0, Vector2i(1 if x >= 10 else 0, 0))
	root.add_child(tiles)
	var system := PKBuildSystem2D.new()
	system.tile_map = tiles
	system.input_enabled = false
	var catalog := city_builder().catalog
	for buildable in catalog.buildables:
		buildable.cells = buildable.cells
	system.catalog = catalog
	root.add_child(system)
	system.set_cost_handler(PKWalletCost.make({&"gold": 500}))
	return system


func test_2d_tilemap_zones_and_same_api() -> void:
	var system := _world_2d()
	assert_eq(system.builder.grid.cell_size, Vector3(32, 1, 32), "cell size from the tiles")
	system.select_buildable(&"road")
	system.controller.press(system.aim_at_local(Vector2(40, 40)))
	system.controller.aim(system.aim_at_local(Vector2(40 + 32 * 12, 40)))
	assert_eq(system.controller.drag.previews.size(), 13)
	system.controller.release()
	assert_eq(system.builder.layout.size(), 13, "roads go on water too")
	assert_eq(system.builder.cost_handler.count(&"gold"), 500 - 65)
	var road_node := system.get_node_of(1)
	assert_near(Vector3(road_node.position.x, 0, road_node.position.y), Vector3(48, 0, 48), "centred on its tile")
	system.select_buildable(&"house")
	system.controller.aim(system.aim_at_local(Vector2(10 * 32 + 8, 3 * 32)))
	assert_eq(system.controller.preview.reason, &"wrong_zone", "a house in the water")
	system.controller.aim(system.aim_at_local(Vector2(4 * 32, 3 * 32)))
	assert_true(system.controller.preview.valid, "%s" % system.controller.preview.reason)
	var ghost: Node2D = system._ghosts[0].node
	assert_true(ghost.material is ShaderMaterial, "tinted ghost material")
	system.controller.press()
	assert_eq(system.builder.layout.count_of(&"house"), 1)
	# Picking in 2D.
	system.set_mode(PKBuildController.Mode.SELECT)
	system.aim_at_point(Vector2(4 * 32, 3 * 32))
	system.controller.press()
	system.controller.release()
	assert_eq(system.builder.layout.get_piece(system.controller.selected_uid).buildable_id, &"house")
	var data := system.to_data()
	system.builder.clear()
	system.load_data(data)
	assert_eq(system._nodes.size(), 14)


func test_hud_catalog_greys_and_selects() -> void:
	var system := _world_2d()
	var layer := CanvasLayer.new()
	add_to_tree(layer)
	var hud := PKBuildHUD.new()
	layer.add_child(hud)
	hud.bind(system)
	await wait_frames(2)
	var panel := hud.catalog_panel
	assert_eq(panel._tabs.tab_count, 1, "one category (no category set)")
	assert_eq(panel._buttons.size(), 4)
	system.set_cost_handler(PKWalletCost.make({&"gold": 20}))
	assert_false(panel.is_available(&"house"), "a 50 gold house with 20 gold is greyed")
	assert_true(panel.is_available(&"road"))
	assert_true(panel.get_button(&"house").modulate.r < 0.9)
	panel.get_button(&"road").pressed.emit()
	assert_eq(system.controller.buildable.id, &"road", "a click picks the piece")
	assert_true(panel.get_button(&"road").button_pressed)
	system.controller.aim(system.aim_at_local(Vector2(40, 40)))
	assert_eq(hud.info_title.text, "Road")
	hud.mode_bar.get_mode_button(PKBuildController.Mode.DEMOLISH).pressed.emit()
	assert_eq(system.controller.mode, PKBuildController.Mode.DEMOLISH)
	system.message.emit("Hello", false)
	assert_eq(hud.toast.text, "Hello")
	system.select_buildable(&"house")
	system.controller.aim(system.aim_at_local(Vector2(200, 200)))
	assert_eq(hud.info_status.text, PKText.reason(&"needs_nearby"), "why the ghost is red")


func test_controller_keys_and_cycles() -> void:
	PKInput.ensure_actions()
	var builder := survival_builder()
	var controller := PKBuildController.new(builder)
	PKInput.cycle_piece(controller, 1)
	assert_eq(controller.buildable.id, &"foundation")
	PKInput.cycle_piece(controller, -1)
	assert_eq(controller.buildable.id, &"lamp", "wraps around")
	var key := InputEventKey.new()
	key.physical_keycode = KEY_R
	key.pressed = true
	controller.select_buildable(&"table")
	assert_true(PKInput.handle_common(key, controller))
	assert_near(controller.angle, 90.0, "R turns by the default step")
	key.ctrl_pressed = true
	PKInput.handle_common(key, controller)
	assert_near(controller.angle, 105.0, "Ctrl+R turns by the fine step")
	var three := InputEventKey.new()
	three.physical_keycode = KEY_3
	three.pressed = true
	PKInput.handle_common(three, controller)
	assert_eq(controller.mode, PKBuildController.Mode.DEMOLISH)
	var messages := []
	controller.message.connect(func(text: String, error: bool) -> void: messages.append([text, error]))
	controller.set_mode(PKBuildController.Mode.BUILD)
	controller.select_buildable(null)
	controller.press(PKAim.at(Vector3.ZERO))
	assert_eq(messages.back()[0], PKText.reason(&"no_buildable"))
	controller.select_buildable(&"fence")
	controller.press(PKAim.at(Vector3(1, 0, 1)))
	assert_true(controller.is_dragging())
	controller.cancel()
	assert_false(controller.is_dragging(), "cancel drops the drag")
	assert_eq(builder.layout.size(), 0)
	controller.cancel()
	assert_eq(controller.buildable, null, "a second cancel puts the tool away")


func test_tilt_cycles_six_directions() -> void:
	var builder := survival_builder()
	var log := PKBuildable.make(&"log", "Log")
	log.can_tilt = true
	log.size = Vector3(2, 0.4, 0.4)
	builder.catalog.add(log)
	var controller := PKBuildController.new(builder)
	controller.select_buildable(log)
	controller.aim(PKAim.at(Vector3(1, 0, 1)))
	var ups := []
	for i in 6:
		ups.append(controller.preview.placement.up)
		controller.tilt()
	assert_eq(ups.size(), 6)
	assert_eq(ups[0], Vector3.UP)
	assert_eq(ups[5], Vector3.DOWN)
	assert_eq(controller.preview.placement.up, Vector3.UP, "back to the start")
