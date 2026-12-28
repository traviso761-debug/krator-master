extends RefCounted
## The floor as the colliders of a scene have it, where no formula knows it: on decks, in tower rooms, on quays, between walls and fences. For
## whoever gives out places to work (sim/town/ktown_standing.gd).
##
##   const KFloor := preload("res://krator/kfloor.gd")
##   var floors := KFloor.new(get_world_3d(), ground_at, water_at)      # Callables (x, z) -> how high the ground is, how high water stands
##   floors.at(x, z, y)        # how high the floor is there for one who is at `y`, a deck's or the ground's: NAN if there is none
##   floors.room(x, z, y)      # the same, and NAN as well if he cannot stand there: a wall, a rail, water
##   floors.clear(a, b)        # he can go from `a` straight to `b`, and stand there
##
## On the main thread, outside the physics step. What moves (a lift's cage, a raft) is no floor.

const RISE := 0.3           # what he steps up or down
const BANK := 4.5           # the ground belongs to his place if it is no farther up or down than this: else it is another level
const ROOM := 0.25          # a body's radius, with a hand's breadth round it
const HIGH := 1.4           # and what of it must not be in anything: all over RISE, up to the head
const CHEST := Vector3(0.0, 1.0, 0.0)       # the middle of that

var _ground_at: Callable
var _water_at: Callable
var _space: PhysicsDirectSpaceState3D
var _ray := PhysicsRayQueryParameters3D.new()
var _body := PhysicsShapeQueryParameters3D.new()


func _init(world: World3D, ground_at: Callable, water_at: Callable) -> void:
	_ground_at = ground_at
	_water_at = water_at
	# (a town's colliders are made in the frame it is loaded in: they would not be seen before the next, but for this test)
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_space(b, world.space)
	PhysicsServer3D.body_test_motion(b, PhysicsTestMotionParameters3D.new())
	PhysicsServer3D.free_rid(b)
	_space = world.direct_space_state
	_body.shape = BoxShape3D.new()
	_body.shape.size = Vector3(2.0 * ROOM, HIGH, 0.0)


func at(x: float, z: float, y: float) -> float:
	var g: float = _ground_at.call(x, z)
	if absf(g - y) > BANK:
		g = y
	_ray.from = Vector3(x, maxf(y, g) + RISE, z)
	_ray.to = Vector3(x, minf(y, g) - RISE, z)
	var hit := _space.intersect_ray(_ray)
	if hit.is_empty() or hit["collider"] is AnimatableBody3D:
		return NAN
	var h: float = hit["position"].y
	return h if minf(absf(h - y), absf(h - g)) <= RISE else NAN


func room(x: float, z: float, y: float) -> float:
	var p := Vector3(x, at(x, z, y), z)
	return p.y if not is_nan(p.y) and clear(p, p) else NAN


func clear(a: Vector3, b: Vector3) -> bool:
	_body.shape.size.z = a.distance_to(b) + 2.0 * ROOM
	_body.transform = Transform3D(Basis.IDENTITY if a == b else Basis.looking_at(b - a), (a + b) / 2.0 + CHEST)
	return _space.intersect_shape(_body, 1).is_empty() and b.y > _water_at.call(b.x, b.z)
