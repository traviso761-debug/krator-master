extends Node
## A live picture of who or what is selected, for the status window's bottom-left corner: a small view of the world
## through a camera of its own, held on the head and shoulders of a figure from a three-quarter angle, or on the whole
## of a thing (a cart, a chest).
##   const KPortraitCam := preload("res://krator/portrait_cam.gd")
##   var pc := KPortraitCam.new(); add_child(pc)
##   pc.watch(figure_or_node, key)        # key: anything stable for it (its id): the angle is chosen from it
##   status["portrait"] = pc.texture()    # null when nothing is watched or there is no renderer
##   pc.unwatch()
## It draws only while something is watched, and only what is within a few metres of it. Off for every host that does
## not make one.

const SIZE := 176
const YAWS := [-32.0, -22.0, -12.0, 12.0, 22.0, 32.0]

var _vp: SubViewport
var _cam: Camera3D
var _target: Node3D = null
var _key := ""
var _is_figure := false
var can_render := true


func _ready() -> void:
	can_render = DisplayServer.get_name() != "headless"
	_vp = SubViewport.new()
	_vp.name = "PortraitView"
	_vp.size = Vector2i(SIZE, SIZE)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.msaa_3d = Viewport.MSAA_2X
	add_child(_vp)
	_cam = Camera3D.new()
	_cam.fov = 24.0
	_cam.near = 0.1
	_cam.far = 14.0
	_vp.add_child(_cam)


func watch(node: Node3D, key: String = "") -> void:
	if node == _target and key == _key:
		return
	_target = node
	_key = key
	_is_figure = node is KCharFigure
	if _vp.world_3d == null and get_viewport() != null:
		_vp.world_3d = get_viewport().find_world_3d()
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if (can_render and node != null) else SubViewport.UPDATE_DISABLED
	_aim()


func unwatch() -> void:
	_target = null
	_key = ""
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED


func watching() -> Node3D:
	return _target if _target != null and is_instance_valid(_target) else null


func texture() -> Texture2D:
	return _vp.get_texture() if (can_render and watching() != null) else null


static func _pick(id: String, n: int) -> int:
	var h := 2166136261
	for i in range(id.length()):
		h = ((h ^ id.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return int((h >> 7) % n)


func _aim() -> void:
	var t := watching()
	if t == null or not t.is_inside_tree():
		return
	if _is_figure:
		var fig := t as KCharFigure
		var head := fig.skeleton.find_bone("Head")
		if head < 0:
			return
		var xf := fig.skeleton.global_transform
		var hp: Vector3 = xf * fig.skeleton.get_bone_global_pose(head).origin
		var sc := fig.size if fig.size > 0.1 else 1.0
		# the way the face points, from the face itself: the middle of the skull to the mouth (the head joint's own
		# forward is turned some twenty-five degrees from it on one of the bodies)
		var face := xf.basis * fig.face_forward()
		var skull: Array = fig._face_point("head")
		var mouth: Array = fig._face_point("mouth")
		if not skull.is_empty() and not mouth.is_empty():
			face = xf.basis * ((mouth[0] as Vector3) - (skull[0] as Vector3))
		face.y = 0.0
		face = face.normalized() if face.length() > 1e-4 else Vector3(0, 0, 1)
		var top := hp.y + 0.24 * sc
		var bottom := hp.y - 0.24 * sc
		var mid := Vector3(hp.x, (top + bottom) * 0.5, hp.z)
		var dist := ((top - bottom) * 0.5) / tan(deg_to_rad(_cam.fov * 0.5))
		var dir := face.rotated(Vector3.UP, deg_to_rad(float(YAWS[_pick(_key, YAWS.size())])))
		_cam.look_at_from_position(mid + dir * dist + Vector3(0.0, 0.03 * sc, 0.0), mid, Vector3.UP)
		_cam.far = dist + 3.0
	else:
		# a thing: all of it, from a little above and to one side
		var bb := AABB()
		var first := true
		var stack: Array = [t]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n is MeshInstance3D and (n as MeshInstance3D).visible and (n as MeshInstance3D).mesh != null:
				var b: AABB = (n as MeshInstance3D).global_transform * (n as MeshInstance3D).mesh.get_aabb()
				bb = b if first else bb.merge(b)
				first = false
			for c in n.get_children():
				stack.append(c)
		if first:
			bb = AABB(t.global_position - Vector3(0.6, 0.0, 0.6), Vector3(1.2, 1.2, 1.2))
		var r := maxf(0.3, bb.size.length() * 0.5)
		var dist2 := r / tan(deg_to_rad(_cam.fov * 0.5)) * 1.05
		var dir2 := Vector3(0.55, 0.42, 0.72).normalized()
		_cam.look_at_from_position(bb.get_center() + dir2 * dist2, bb.get_center(), Vector3.UP)
		_cam.far = dist2 + r * 2.0 + 2.0


func _process(_dt: float) -> void:
	if _target != null and not is_instance_valid(_target):
		unwatch()
	elif _target != null:
		_aim()
