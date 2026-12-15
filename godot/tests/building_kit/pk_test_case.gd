extends RefCounted
## Base class of Building & Placement Kit tests: assertions and shared pieces.

var _failures := PackedStringArray()
var _nodes: Array[Node] = []


func get_failures() -> PackedStringArray:
	return _failures


func get_tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


## Adds [param node] to the scene root; it is freed after the test.
func add_to_tree(node: Node) -> Node:
	get_tree().root.add_child(node)
	_nodes.append(node)
	return node


func wait_frames(count: int = 1) -> void:
	for i in count:
		await get_tree().process_frame


func wait_physics(count: int = 2) -> void:
	for i in count:
		await get_tree().physics_frame


## Called by the runner after each test.
func cleanup() -> void:
	for node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()
	await get_tree().process_frame


func fail(message: String) -> void:
	_failures.append(message)


func assert_true(condition: bool, message: String = "expected true") -> void:
	if not condition:
		fail(message)


func assert_false(condition: bool, message: String = "expected false") -> void:
	if condition:
		fail(message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	if typeof(actual) != typeof(expected) or actual != expected:
		fail("%sexpected <%s> but got <%s>" % [message + ": " if message else "", expected, actual])


func assert_near(actual: Variant, expected: Variant, message: String = "", tolerance := 0.001) -> void:
	var ok := false
	if actual is Vector3 and expected is Vector3:
		ok = actual.distance_to(expected) <= tolerance
	elif (actual is float or actual is int) and (expected is float or expected is int):
		ok = absf(float(actual) - float(expected)) <= tolerance
	if not ok:
		fail("%sexpected ~<%s> but got <%s>" % [message + ": " if message else "", expected, actual])


# --- Pieces ------------------------------------------------------------------------------

## A survival set on a 2 m grid: foundation, wall, roof, floor, fence, lamp, table.
func survival_catalog() -> PKCatalog:
	var foundation := PKBuildable.make(&"foundation", "Foundation", Vector2i.ONE, {&"stone": 4})
	foundation.size = Vector3(2, 0.4, 2)
	foundation.tags = [&"foundation"]
	foundation.snap = PKBuildable.Snap.SOCKET | PKBuildable.Snap.GRID
	foundation.drag = PKBuildable.Drag.RECT
	var edges: Array[PKSocket] = []
	for side in [[Vector3(0, 0.4, 1), 0.0], [Vector3(1, 0.4, 0), 270.0], [Vector3(0, 0.4, -1), 180.0], [Vector3(-1, 0.4, 0), 90.0]]:
		var socket := PKSocket.make(&"foundation_edge", side[0], side[1], [&"foundation_edge"], PKSocket.Facing.OPPOSITE)
		socket.holds = false
		edges.append(socket)
	foundation.sockets = edges

	var wall := PKBuildable.make(&"wall", "Wall", Vector2i(1, 1), {&"wood": 4})
	wall.size = Vector3(2, 3, 0.2)
	wall.snap = PKBuildable.Snap.SOCKET
	wall.needs_foundation = true
	wall.refund_percent = 50.0
	var bottom := PKSocket.make(&"wall_bottom", Vector3.ZERO, 0.0, [&"foundation_edge", &"floor_edge", &"wall_top"])
	bottom.free_rotation_step = 180.0
	wall.sockets = [bottom, PKSocket.make(&"wall_top", Vector3(0, 3, 0), 0.0)]

	var roof := PKBuildable.make(&"roof", "Roof", Vector2i.ONE, {&"wood": 3})
	roof.size = Vector3(2, 1, 2)
	roof.snap = PKBuildable.Snap.SOCKET
	roof.needs_foundation = true
	roof.sockets = [PKSocket.make(&"roof_eave", Vector3(0, 0, 1), 0.0, [&"wall_top"])]

	var fence := PKBuildable.make(&"fence", "Fence", Vector2i.ONE, {&"wood": 1})
	fence.size = Vector3(2, 1, 0.2)
	fence.drag = PKBuildable.Drag.LINE

	var table := PKBuildable.make(&"table", "Table", Vector2i.ONE, {})
	table.snap = PKBuildable.Snap.SURFACE
	table.size = Vector3(1.2, 0.8, 0.8)

	var lamp := PKBuildable.make(&"lamp", "Lamp", Vector2i.ONE, {})
	lamp.snap = PKBuildable.Snap.SURFACE
	lamp.size = Vector3(0.3, 0.5, 0.3)
	lamp.stackable = true
	lamp.supports_on_top = false

	return PKCatalog.make([foundation, wall, roof, fence, table, lamp])


func survival_builder(wallet := {}) -> PKBuilder:
	var builder := PKBuilder.new(survival_catalog())
	builder.grid = PKGrid.make(Vector3(2, 3, 2))
	if not wallet.is_empty():
		builder.cost_handler = PKWalletCost.make(wallet)
	return builder


func piece(builder: PKBuilder, id: StringName) -> PKBuildable:
	return builder.catalog.get_buildable(id)


## Places [param id] at [param point] and fails the test when refused.
func build(builder: PKBuilder, id: StringName, point: Vector3, angle := 0.0, hit_uid := 0) -> PKPlacement:
	var preview := builder.preview(piece(builder, id), PKAim.at(point, Vector3.UP, hit_uid), angle)
	if not preview.valid:
		fail("could not build %s at %s: %s" % [id, point, preview.reason])
		return null
	var result := builder.place(preview)
	if not result.ok:
		fail("place %s refused: %s" % [id, result.reason])
		return null
	return result.placements[0]


## A city set on a 1 unit grid: road (path drag), house (2×2, next to a road), park (3×3).
func city_builder(money := 1000) -> PKBuilder:
	var road := PKBuildable.make(&"road", "Road", Vector2i.ONE, {&"gold": 5})
	road.tags = [&"road"]
	road.drag = PKBuildable.Drag.PATH
	road.refund_percent = 100.0
	var house := PKBuildable.make(&"house", "House", Vector2i(2, 2), {&"gold": 50})
	house.needs_nearby_tag = &"road"
	house.forbidden_zones = [&"water"]
	var park := PKBuildable.make(&"park", "Park", Vector2i(3, 2), {&"gold": 30})
	park.drag = PKBuildable.Drag.RECT
	var tower := PKBuildable.make(&"tower", "Tower", Vector2i.ONE, {&"gold": 10})
	tower.max_count = 2
	var builder := PKBuilder.new(PKCatalog.make([road, house, park, tower]))
	builder.grid = PKGrid.make(Vector3.ONE)
	builder.cost_handler = PKWalletCost.make({&"gold": money})
	return builder
