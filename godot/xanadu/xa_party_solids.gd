extends KTownSolids
## WHAT STOPS A PARTY IN THE OPEN WORLD (xanadu/xa_party_mode.gd): the towns here are streamed and have no records of their
## walls beside the colliders the walker meets, so a step is swept through those (a body's width, from the knee up: a stair, a
## kerb or a platform is stepped onto), slid along what it meets, or held. The ground's own colliders are left out: a member
## stands on height_at. One is given to each member as its `solids` (KPartyMember.step's last check).

const KNEE := 0.75                 # metres over the feet the swept body begins
const TOP := 1.72
const R := 0.27

var scene: Node3D = null
var shape := CapsuleShape3D.new()
var _q := PhysicsShapeQueryParameters3D.new()
var _ray := PhysicsRayQueryParameters3D.new()
var _skip: Array[RID] = []          # (one list a frame: a way planned asks thousands of times)
var _skip_f := -1


func setup(p_scene: Node3D) -> void:
	scene = p_scene
	shape.radius = R
	shape.height = TOP - KNEE
	_q.shape = shape
	_q.margin = 0.0


func _space() -> PhysicsDirectSpaceState3D:
	return scene.get_world_3d().direct_space_state if scene != null and scene.is_inside_tree() else null


## the walker, and the region's own ground (it is only round the walker, and swapped as it moves)
func skip() -> Array[RID]:
	if _skip_f == Engine.get_process_frames():
		return _skip
	_skip_f = Engine.get_process_frames()
	var out: Array[RID] = []
	_skip = out
	var w: Variant = scene.get("walker")
	if w is CollisionObject3D:
		out.append((w as CollisionObject3D).get_rid())
	var region: Variant = scene.get("region")
	if region is RefCounted:
		for k: String in ["_col_body", "_col_next"]:
			var b: Variant = (region as RefCounted).get(k)
			if is_instance_valid(b) and b is CollisionObject3D:
				out.append((b as CollisionObject3D).get_rid())
	return out


func _at(feet: Vector3) -> Transform3D:
	return Transform3D(Basis.IDENTITY, feet + Vector3(0.0, (KNEE + TOP) * 0.5, 0.0))


## whether a body standing at `feet` is in a wall
func blocked(feet: Vector3) -> bool:
	var sp := _space()
	if sp == null:
		return false
	_q.exclude = skip()
	_q.motion = Vector3.ZERO
	_q.transform = _at(feet)
	return not sp.intersect_shape(_q, 1).is_empty()


func step_out(was: Vector3, now: Vector3, _pad := BODY_R) -> Vector3:
	var sp := _space()
	var mv := Vector3(now.x - was.x, 0.0, now.z - was.z)
	if sp == null or mv.length_squared() < 1e-9:
		return now
	_q.exclude = skip()
	_q.transform = _at(was)
	_q.motion = Vector3.ZERO
	if not sp.intersect_shape(_q, 1).is_empty():
		return now                             # (in one already, a town come up round it: let out whichever way it goes)
	var at := was
	for _k in 2:
		_q.transform = _at(at)
		_q.motion = mv
		var c := sp.cast_motion(_q)
		if c.is_empty() or c[0] >= 1.0:
			at += mv
			break
		at += mv * maxf(0.0, c[0] - 0.02)
		_q.transform = _at(at + mv * (c[1] - c[0] + 0.04))
		_q.motion = Vector3.ZERO
		var hit := sp.get_rest_info(_q)
		if hit.is_empty():
			break
		var n: Vector3 = hit["normal"]
		n.y = 0.0
		if n.length() < 0.05:
			break
		n = n.normalized()
		mv *= 1.0 - c[0]
		mv -= n * minf(0.0, mv.dot(n))
		if mv.length() < 0.002:
			break
	return Vector3(at.x, now.y, at.z)


## the first built thing under a point, from `up` over y to `down` under it: its top, or NAN
func floor_at(x: float, y: float, z: float, up: float, down: float) -> float:
	var sp := _space()
	if sp == null:
		return NAN
	_ray.from = Vector3(x, y + up, z)
	_ray.to = Vector3(x, y - down, z)
	_ray.exclude = skip()
	var h := sp.intersect_ray(_ray)
	if h.is_empty() or (h["normal"] as Vector3).y < 0.5:
		return NAN
	return (h["position"] as Vector3).y


## how far along a line something stands (0..1), 1 for none: the camera's own way back from the party
func clear_to(a: Vector3, b: Vector3) -> float:
	var sp := _space()
	if sp == null:
		return 1.0
	_ray.from = a
	_ray.to = b
	_ray.exclude = skip()
	var h := sp.intersect_ray(_ray)
	return 1.0 if h.is_empty() else a.distance_to(h["position"]) / maxf(a.distance_to(b), 0.001)
