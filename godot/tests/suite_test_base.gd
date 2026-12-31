extends Node
## Base class for SceneTree test scripts executed in-process by godot/tests/suite_runner.gd.
##
## Provides the SceneTree surface used across godot/tests/**/*_test.gd (root, get_root(),
## process_frame, physics_frame, paused, current_scene, get_nodes_in_group(), create_timer(),
## quit(code)) without letting individual tests terminate the shared Godot engine process.

signal process_frame
signal physics_frame

var root: Window = null
var _suite_script_path: String = ""
static var _suite_active_args: PackedStringArray = PackedStringArray()
var _suite_done: bool = false
var _suite_exit_code: int = 0

var paused: bool:
	get:
		var t: SceneTree = get_tree()
		return t.paused if t != null else false
	set(v):
		var t: SceneTree = get_tree()
		if t != null:
			t.paused = v

var current_scene: Node:
	get:
		var t: SceneTree = get_tree()
		return t.current_scene if t != null else null
	set(v):
		var t: SceneTree = get_tree()
		if t != null:
			t.current_scene = v


func get_root() -> Window:
	return root


func get_nodes_in_group(group: StringName) -> Array[Node]:
	var t: SceneTree = get_tree()
	if t == null:
		return []
	return t.get_nodes_in_group(group)


func create_timer(time_sec: float, process_always: bool = true, process_in_physics: bool = false, ignore_time_scale: bool = false) -> SceneTreeTimer:
	var t: SceneTree = get_tree()
	return t.create_timer(time_sec, process_always, process_in_physics, ignore_time_scale)


func quit(exit_code: int = 0) -> void:
	if _suite_done:
		return
	_suite_exit_code = exit_code
	_suite_done = true


static func _suite_user_args() -> PackedStringArray:
	return _suite_active_args


static func _suite_all_args() -> PackedStringArray:
	var out: PackedStringArray = OS.get_cmdline_args()
	for a in _suite_active_args:
		out.append(a)
	return out


## Adapter for KResult.finish(self): runs KResult.finish(null) and records exit code on this test.
func _suite_finish(r: Object) -> int:
	if r == null:
		quit(1)
		return 1
	var code: int = int(r.call("finish", null))
	quit(code)
	return code
