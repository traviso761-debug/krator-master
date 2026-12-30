extends RefCounted
## Shared read-only fixture pool for consolidated Godot test suites (godot/tests/suite_runner.gd).
##
## Tests that run inside suite_runner.gd can share heavy scenes/worlds (e.g., skywatch.tscn,
## xanadu_open.tscn, biome_testbed.tscn) across multiple read-only checks inside one Godot process.
## Any Node registered here is preserved across per-test root cleanup in suite_runner.gd until
## release() or clear_all() is called at the end of the batch.

static var _fixtures: Dictionary = {}   # key: String -> Node
static var _owned: Dictionary = {}      # instance_id: int -> String (key)
static var _hits: Dictionary = {}       # key: String -> int (reuse count)


static func has(key: String) -> bool:
	if not _fixtures.has(key):
		return false
	var n: Variant = _fixtures[key]
	if n == null or not is_instance_valid(n):
		_fixtures.erase(key)
		return false
	return true


static func get_fixture(key: String) -> Node:
	if not has(key):
		return null
	_hits[key] = int(_hits.get(key, 0)) + 1
	return _fixtures[key] as Node


static func register(key: String, node: Node) -> Node:
	if has(key):
		release(key)
	_fixtures[key] = node
	_owned[node.get_instance_id()] = key
	if not _hits.has(key):
		_hits[key] = 0
	return node


static func acquire(key: String, host_root: Node, builder: Callable) -> Node:
	if has(key):
		return get_fixture(key)
	var node: Node = builder.call() as Node
	if node != null:
		if node.get_parent() == null and host_root != null:
			host_root.add_child(node)
		register(key, node)
	return node


static func is_owned(node: Node) -> bool:
	if node == null or not is_instance_valid(node):
		return false
	return _owned.has(node.get_instance_id())


static func hit_count(key: String) -> int:
	return int(_hits.get(key, 0))


static func release(key: String) -> void:
	if not _fixtures.has(key):
		return
	var n: Variant = _fixtures[key]
	_fixtures.erase(key)
	if n != null and is_instance_valid(n):
		var nd: Node = n as Node
		_owned.erase(nd.get_instance_id())
		if nd.get_parent() != null:
			nd.get_parent().remove_child(nd)
		nd.queue_free()


static func clear_all() -> void:
	var keys: Array = _fixtures.keys().duplicate()
	for k in keys:
		release(String(k))
	_owned.clear()
	_hits.clear()
