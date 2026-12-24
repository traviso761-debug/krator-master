class_name KLightning
extends Node3D
## A lightning bolt between two points (lightning.gdshader, Loop_Box's CC0 shader): a storm's strike, an ability's
## bolt, or a held beam. One quad turned round the bolt's axis to face the camera, and a flash light.
##
##   KLightning.strike(parent, sky_point, ground_point)                 a storm strike: 2-4 re-strikes in 0.5 s, gone
##   KLightning.strike(parent, hand, target, {"width": 1.5, "color": Color(0.6, 0.4, 1.0)})   an ability's bolt
##   var b := KLightning.beam(parent, a, b);  b.set_ends(a2, b2);  b.queue_free()             a held, crawling beam
##
## opts: width (m: the quad's width, the glow's reach; default length / 12, at least 0.8), color (Effect_Color),
## restrikes (3), life_s (0.55), light (energy of the flash, 0 = none; default 8 for a storm bolt over 60 m, else 3),
## branches (0..1), seed.

const SHADER := preload("res://krator/fx/lightning.gdshader")

var mat: ShaderMaterial = null
var quad: MeshInstance3D = null
var light: OmniLight3D = null
var life_s := 0.55
var restrikes := 3
var held := false
var light_energy := 3.0
var _t := 0.0
var _next := 0.0
var _width := 1.0
var _pulse := 1.0


static func strike(parent: Node, from: Vector3, to: Vector3, opts: Dictionary = {}) -> KLightning:
	var b := KLightning.new()
	parent.add_child(b)
	var ln := from.distance_to(to)
	b.life_s = float(opts.get("life_s", 0.55))
	b.restrikes = int(opts.get("restrikes", 3))
	b.light_energy = float(opts.get("light", 8.0 if ln > 60.0 else 3.0))
	b._build(opts, ln)
	b.set_ends(from, to)
	b.mat.set_shader_parameter("Speed", 0.0)
	b.mat.set_shader_parameter("seed", float(opts.get("seed", randf() * 100.0)))
	return b


static func beam(parent: Node, from: Vector3, to: Vector3, opts: Dictionary = {}) -> KLightning:
	var b := KLightning.new()
	parent.add_child(b)
	b.held = true
	b.light_energy = float(opts.get("light", 2.0))
	b._build(opts, from.distance_to(to))
	b.set_ends(from, to)
	b.mat.set_shader_parameter("Speed", float(opts.get("speed", 1.5)))
	b.mat.set_shader_parameter("flicker", float(opts.get("flicker", 0.35)))
	return b


func _build(opts: Dictionary, ln: float) -> void:
	mat = ShaderMaterial.new()
	mat.shader = SHADER
	var c: Color = opts.get("color", Color(0.45, 0.5, 1.0))
	mat.set_shader_parameter("Effect_Color", Vector3(c.r, c.g, c.b))
	mat.set_shader_parameter("branches", float(opts.get("branches", 0.6 if ln > 30.0 else 0.0)))
	# the bolt kinks about once per 3 widths: Y_Size grows with the length over the width
	_width = float(opts.get("width", maxf(0.8, ln / 12.0)))
	mat.set_shader_parameter("Y_Size", clampf(ln / _width * 0.35, 1.5, 12.0))
	quad = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	quad.mesh = qm
	quad.material_override = mat
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(quad)
	if light_energy > 0.0:
		light = OmniLight3D.new()
		light.light_color = Color(c.r * 0.5 + 0.5, c.g * 0.5 + 0.5, c.b * 0.5 + 0.5)
		light.omni_range = clampf(ln * 1.2, 8.0, 400.0)
		light.shadow_enabled = false
		add_child(light)


## the bolt from a to b: the quad's Y along it, scaled to its length; the shader turns its X to the camera
func set_ends(a: Vector3, b: Vector3) -> void:
	var d := b - a
	var ln := maxf(d.length(), 0.01)
	var y := d / ln
	var x := y.cross(Vector3.FORWARD if absf(y.dot(Vector3.FORWARD)) < 0.9 else Vector3.RIGHT).normalized()
	var z := x.cross(y)
	quad.transform = Transform3D(Basis(x * _width, y * ln, z), (a + b) * 0.5)
	if light != null:
		light.position = a.lerp(b, 0.75)


func _process(dt: float) -> void:
	_t += dt
	if held:
		if light != null:
			light.light_energy = light_energy * (0.8 + 0.2 * randf())
		return
	# a strike: bright, then dims, and restrikes the same channel a few times (real return strokes reuse it)
	var k := clampf(_t / life_s, 0.0, 1.0)
	if _t >= _next and restrikes > 0:
		restrikes -= 1
		_next = _t + life_s * randf_range(0.12, 0.3)
		mat.set_shader_parameter("seed", float(mat.get_shader_parameter("seed")) + randf() * 0.15)
		_pulse = 1.0
	_pulse = maxf(0.0, _pulse - dt * 9.0)
	var s := (1.0 - k) * (0.35 + 0.65 * _pulse)
	mat.set_shader_parameter("strike", s)
	if light != null:
		light.light_energy = light_energy * s
	if k >= 1.0:
		queue_free()

