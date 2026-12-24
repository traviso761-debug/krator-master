extends Node3D
# The hero's way of moving, worn by any of Krator's human figures (krator/character/kchar_figure.gd): captured strides mixed by
# speed, springs, and feet that stay where they come down, on the figure's own build. The figure keeps all the rest: how its preset
# stands, its clothes and their cloth, what it holds, its gaze and its blinks.
#   var g := HeroGait.new(); parent.add_child(g); g.wear(figure)       # false: it is not built like a man (hooves, no legs)
#   g.stand(height, normal)                                            # as hero_char.gd
#   g.drive(dt, velocity, yaw)                                         # every frame, in place of the figure's own _process
#   g.take_off()                                                       # its clips have it back
# The strides were fitted to one man (tools/hero_motion) and are run in his metres: the figure's joints are measured in them, what it
# feels of the world is turned into them, and the pose is turned back.

const Pack := preload("res://krator/hero/hero_pack.gd")
const Motion := preload("res://krator/hero/hero_motion.gd")
const STRIDES := "res://data/hero/char/gaits.bin"

var motion: RefCounted
var fig: KCharFigure
var wind := Vector3.ZERO                   # not used: the figure's cloth has its own
var metre := 1.0                           # one of his metres in the figure's: its legs to his
var _bone := PackedInt32Array()            # his bones in the figure's skeleton
var _lay: Array[Quaternion] = []           # from the figure's bone to his, at rest: two bodies' bones need not lie quite alike
var _look := {}
var _height := Callable()
var _normal := Callable()
var _yaw := 0.0
var _dt := 0.0
var _vel := Vector3.ZERO
var _rate := 0.0


func wear(f: KCharFigure) -> bool:
	if f == null or f.skeleton == null or f.morph.is_empty() or not f._dg.is_empty():
		return false
	var p: RefCounted = Pack.open(STRIDES)
	if p == null:
		return false
	var sk := f.skeleton
	var names: Array = p.head["bones"]
	var up: Array = p.head["parent"]
	var rq: PackedVector4Array = p.vec4s("rest_q")
	var rt: PackedVector3Array = p.vec3s("rest_t")
	var his: Array[Quaternion] = []                    # his bones at rest, whole
	_bone.clear()
	_lay.clear()
	for i in names.size():
		var b := sk.find_bone(names[i])
		if b < 0 or (int(up[i]) >= 0 and sk.get_bone_parent(b) != _bone[int(up[i])]):
			return false
		_bone.append(b)
		var q := Quaternion(rq[i].x, rq[i].y, rq[i].z, rq[i].w).normalized()
		his.append(q if int(up[i]) < 0 else his[int(up[i])] * q)
		_lay.append((his[i].inverse() * sk.get_bone_global_rest(b).basis.get_rotation_quaternion()).normalized())
	fig = f
	var own: Array = f.morph["t"]                      # the figure's joints, after its sliders
	var leg := func(t: Callable) -> float: return (t.call(Motion.LEG[0]) as Vector3).length() + (t.call(Motion.FOOT[0]) as Vector3).length()
	metre = f.size * leg.call(func(i: int) -> Vector3: return own[_bone[i]]) / leg.call(func(i: int) -> Vector3: return rt[i])
	var t := PackedVector3Array()
	for i in names.size():
		var x: Vector3 = (own[_bone[i]] as Vector3) * f.size / metre
		t.append(x if int(up[i]) < 0 else _lay[int(up[i])] * x)
	motion = Motion.new()
	motion.setup(p, {"rest_t": t, "sole": f.skeleton.position.y / metre})
	motion.ground = _ground_at
	motion.slope = _slope_at
	_look = f.look
	f.look = {}                                        # his head is turned by the motion; the eyes keep their own small darts
	f.gait = self
	return true


func take_off() -> void:
	if fig != null and is_instance_valid(fig) and fig.gait == self:
		fig.gait = null
		fig.look = _look
	fig = null


func stand(height: Callable, normal: Callable) -> void:
	_height = height
	_normal = normal
	motion.settle()


func _ground_at(x: float, z: float) -> float:
	if not _height.is_valid():
		return 0.0
	var w := global_transform * Vector3(x * metre, 0.0, z * metre)
	return (float(_height.call(w.x, w.z)) - global_position.y) / metre


func _slope_at(x: float, z: float) -> Vector3:
	if not _normal.is_valid():
		return Vector3.UP
	var w := global_transform * Vector3(x * metre, 0.0, z * metre)
	return (global_basis.inverse() * (_normal.call(w.x, w.z) as Vector3)).normalized()


# velocity: the world's, metres a second; yaw: the way he faces, 0 is +z
func drive(dt: float, velocity: Vector3, yaw: float) -> void:
	if fig == null or not is_instance_valid(fig):
		return
	_rate = clampf(wrapf(yaw - _yaw, -PI, PI) / dt, -9.0, 9.0) if dt > 1e-5 else 0.0
	_yaw = yaw
	rotation.y = yaw
	_dt = dt
	_vel = velocity
	if fig.is_inside_tree() and is_inside_tree():
		fig.global_transform = global_transform
	fig._process(dt)


# from KCharFigure._after_clip: its clip and its posture have posed the skeleton, which is how this preset stands; he sets off from there
func pose() -> void:
	var sk := fig.skeleton
	var n := _bone.size()
	var q := PackedVector4Array()
	q.resize(n)
	for i in n:
		var u: int = motion.parent[i]
		var l := sk.get_bone_pose_rotation(_bone[i]) * _lay[i].inverse()
		if u >= 0:
			l = _lay[u] * l
		q[i] = Vector4(l.x, l.y, l.z, l.w)
	motion.stand_q = q
	motion.stand_r = sk.get_bone_pose_position(_bone[0]) * fig.size / metre
	var at := Transform3D(global_basis, global_position / metre) if is_inside_tree() else Transform3D(basis, position / metre)
	motion.step(_dt, _vel / metre, _rate, at)
	for i in n:
		var u: int = motion.parent[i]
		var l: Quaternion = motion.q[i] * _lay[i]
		if u >= 0:
			l = _lay[u].inverse() * l
		sk.set_bone_pose_rotation(_bone[i], l.normalized())
	sk.set_bone_pose_position(_bone[0], (motion.hips * metre - Vector3(0, sk.position.y, 0)) / fig.size)


# from KCharFigure._after_clip, once it has parted thighs that would run into each other: the knees stay out as far as the bend of
# the leg lets them, and the feet go back to where they stand
func hold() -> void:
	var sk := fig.skeleton
	for s in 2:
		var gf: Transform3D = motion.g[Motion.FOOT[s]]
		var c := (gf.origin * metre - Vector3(0, sk.position.y, 0)) / fig.size
		var f := _bone[Motion.FOOT[s]]
		var now := fig._gp(f).origin
		if now.distance_squared_to(c) < 1e-9:
			continue
		var u := _bone[Motion.UPLEG[s]]
		var k := _bone[Motion.LEG[s]]
		var a := fig._gp(u).origin
		var b := fig._gp(k).origin
		var l1 := a.distance_to(b)
		var l2 := b.distance_to(now)
		var d := clampf(a.distance_to(c), absf(l1 - l2) + 0.001, (l1 + l2) * 0.9999)
		var ax := (c - a).normalized()
		var out := (b - a) - ax * (b - a).dot(ax)
		if out.length_squared() < 1e-10:
			out = Vector3.BACK - ax * ax.z
		var x := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
		var knee := a + ax * x + out.normalized() * sqrt(maxf(0.0, l1 * l1 - x * x))
		fig._turn(u, Motion.arc((b - a).normalized(), (knee - a).normalized()))
		b = fig._gp(k).origin
		fig._turn(k, Motion.arc((fig._gp(f).origin - b).normalized(), (c - b).normalized()))
		var whole: Quaternion = gf.basis.get_rotation_quaternion() * _lay[Motion.FOOT[s]]
		sk.set_bone_pose_rotation(f, (fig._gp(k).basis.get_rotation_quaternion().inverse() * whole).normalized())
