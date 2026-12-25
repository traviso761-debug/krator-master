## A BODY PUT SOMEWHERE ELSE STILL FINDS THE GROUND autoload (KBodyJumps, 2026-12-25).
##
## A CharacterBody3D moved by its position (a spawn: add_child, then global_position; a fast travel; the floating origin's
## rebase) is, to the physics engine, a body that swept the whole way there within one step: for that step the box it looks for
## colliders in runs from where it was to where it is. Godot Physics keeps the first 2048 shapes it finds in that box
## (GodotSpace3D's INTERSECTION_QUERY_MAX) and drops the rest without a word. Across a town (its hollow rooms' walls are
## thousands of boxes) the ground's height map is easily among the dropped, and every move_and_slide, move_and_collide and
## test_move until the next step goes through it, while a ray still hits it. Which shapes are dropped goes by the order the
## broadphase holds them in, so one more box anywhere moved the failures about (tests/xs_north_shore_towns_walk_test.gd: its
## walkers take 14 moves a step and sank 0.6 m in the first).
##
## So every CharacterBody3D is watched here, after all the other nodes' physics and before the engine's step: one that has
## gone farther than JUMP_M since the last step has its way there forgotten (forget_way) and stands where it stands. Nothing
## that spawns or moves a walker has to know. Held by tests/body_jumps_test.gd.
##
## KRATOR_BODY_JUMPS=0: off (the fault, for a comparison).
extends Node

const JUMP_M := 8.0                 # in one step: 480 m/s. A shorter way is a short box, and no walk is this fast

var jumps := 0                      # ways forgotten so far
var _last := {}                     # instance id -> where the body stood at the last step


func _enter_tree() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_physics_priority = 1 << 30
	if OS.get_environment("KRATOR_BODY_JUMPS") == "0":
		set_physics_process(false)
		return
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(n: Node) -> void:
	# (one that comes back into the tree keeps its old place: the engine kept it too)
	if n is CharacterBody3D and not _last.has(n.get_instance_id()):
		_last[n.get_instance_id()] = (n as CharacterBody3D).global_position


func _physics_process(_dt: float) -> void:
	for id: int in _last.keys():
		var b := instance_from_id(id) as CharacterBody3D
		if b == null:
			_last.erase(id)
			continue
		if not b.is_inside_tree():
			continue
		var p := b.global_position
		if p.distance_squared_to(_last[id]) > JUMP_M * JUMP_M:
			forget_way(b)
			jumps += 1
		_last[id] = p


## the body stands where it is, as if it had never been anywhere else: a body turned kinematic takes its next place at once
static func forget_way(b: CharacterBody3D) -> void:
	var rid := b.get_rid()
	if PhysicsServer3D.body_get_mode(rid) != PhysicsServer3D.BODY_MODE_KINEMATIC:
		return
	PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_mode(rid, PhysicsServer3D.BODY_MODE_KINEMATIC)
	PhysicsServer3D.body_set_state(rid, PhysicsServer3D.BODY_STATE_TRANSFORM, b.global_transform)
