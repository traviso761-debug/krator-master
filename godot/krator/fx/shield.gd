class_name KShield
extends MeshInstance3D
## An energy shield round a figure: a hex grid on a bubble, bright at the rim, rippling where it is struck
## (shield.gdshader, Pixel Dreamer Studio's, MIT; the hit bookkeeping is the page's helper, as a class). For the
## Ancients' machines, a mech's or a ward's barrier, a guard ability.
##
##   var s := KShield.make(figure, 1.1)                 a bubble of 1.1 m radius on the figure, centred at chest height
##   s.hit(blow_point)                                  a ripple from where a blow or a shot met it (world space; four at once)
##   s.raise(0.4)    s.lower(0.4, true)                 rises from the feet, falls back (and frees itself)
##   s.color = Color(1.0, 0.55, 0.2)                    its tint
##
## Cost: one additive, unshaded sphere (96 x 48), drawn without depth (README).

const SHADER := preload("res://krator/fx/shield.gdshader")

var mat: ShaderMaterial = null
var color := Color(0.25, 0.75, 1.0):
	set(v):
		color = v
		if mat != null:
			mat.set_shader_parameter("shield_color", v)
var _hits: Array[Vector4] = []


static func make(parent: Node3D, radius: float = 1.1, opts: Dictionary = {}) -> KShield:
	var s := KShield.new()
	s.name = "Shield"
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	sm.radial_segments = 96
	sm.rings = 48
	s.mesh = sm
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	s.mat = ShaderMaterial.new()
	s.mat.shader = SHADER
	s.material_override = s.mat
	s.color = opts.get("color", s.color)
	s.mat.set_shader_parameter("energy", float(opts.get("energy", 1.0)))
	s.mat.set_shader_parameter("appear", float(opts.get("appear", 1.0)))
	s.position = opts.get("at", Vector3(0.0, float(opts.get("center_y", 0.95)), 0.0))
	parent.add_child(s)
	return s


## a ripple where a blow coming from `from` (world space) meets the bubble
func hit_from(from: Vector3) -> void:
	var r := (mesh as SphereMesh).radius if mesh is SphereMesh else 1.0
	var d := from - global_position
	if d.length() < 0.01:
		d = Vector3.FORWARD
	hit(global_position + d.normalized() * r)


## a ripple from `global_point`; the newest four are drawn
func hit(global_point: Vector3) -> void:
	var p := to_local(global_point)
	_hits.push_front(Vector4(p.x, p.y, p.z, 0.0))
	if _hits.size() > 4:
		_hits.resize(4)


func raise(seconds: float = 0.4) -> Tween:
	mat.set_shader_parameter("appear", 0.0)
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("appear", v), 0.0, 1.0, maxf(seconds, 0.01))
	return tw


func lower(seconds: float = 0.4, free_after: bool = false) -> Tween:
	var tw := create_tween()
	tw.tween_method(func(v: float) -> void: mat.set_shader_parameter("appear", v), 1.0, 0.0, maxf(seconds, 0.01))
	if free_after:
		tw.tween_callback(queue_free)
	return tw


func _process(delta: float) -> void:
	if mat == null:
		return
	for i in 4:
		if i < _hits.size():
			var h := _hits[i]
			h.w += delta
			_hits[i] = h
			mat.set_shader_parameter("hit_%d" % i, h)
		else:
			mat.set_shader_parameter("hit_%d" % i, Vector4(0, 0, 1, -1))
