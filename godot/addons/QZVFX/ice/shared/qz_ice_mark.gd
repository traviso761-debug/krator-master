@tool
class_name QZIceMark
extends MeshInstance3D
## A ground mark projected onto the surfaces under it, started and ended by the effect.

## Radius in meters. 0 = the box mesh's size. Ground options are on the effect.
@export_range(0.0, 20.0, 0.01, "or_greater", "suffix:m") var radius := 0.0:
    set(v):
        radius = v
        if is_node_ready() and visible:
            apply_ground()

## Seconds the mark takes to spread out.
@export_range(0.02, 5.0, 0.01, "suffix:s") var appear_time := 0.4
## Seconds the mark takes to dissolve at the end.
@export_range(0.02, 10.0, 0.01, "suffix:s") var fade_time := 0.6
## Seconds the mark stays before it dissolves. -1 keeps it until the effect ends it.
@export_range(-1.0, 60.0, 0.1, "or_greater", "suffix:s") var hold := 0.0

## The shader used in the effect's Flat Plane ground mode.
@export var flat_shader: Shader

## Speed of the effect (set by the controller).
var time_scale := 1.0

var _tween: Tween
var _fade := 0.0
var _orig_visible := false


func _runs() -> bool:
    return QZIcePreview.child_live(self)


func _ready() -> void:
    if not _runs():
        return
    _orig_visible = visible
    visible = false


## True for a mark that stays until the effect ends it.
func is_sustained() -> bool:
    return hold < 0.0


## Seconds the mark is visible (a mark that waits to be ended counts its growth and dissolve).
func part_time(_hold_time: float) -> float:
    return appear_time + maxf(hold, 0.0) + fade_time


func begin(_hold_time: float) -> void:
    if not _runs():
        return
    visible = true
    apply_ground()
    _set_progress(0.0)
    _set_fade(0.0)
    if _tween:
        _tween.kill()
    _tween = create_tween().set_speed_scale(time_scale)
    _tween.tween_method(_set_progress, 0.0, 1.0, maxf(appear_time, 0.02))
    if hold >= 0.0:
        _tween.tween_interval(hold)
        _close()


## Dissolves now (a mark with a fixed `hold` runs its own time).
func end() -> void:
    if hold >= 0.0 or not visible:
        return
    if _tween:
        _tween.kill()
    _tween = create_tween().set_speed_scale(time_scale)
    _close()


# Dissolves from however faded the mark is when this step starts.
func _close() -> void:
    var from := [0.0]
    _tween.tween_callback(func() -> void: from[0] = _fade)
    _tween.tween_method(func(v: float) -> void: _set_fade(lerpf(from[0], 1.0, v)), 0.0, 1.0, maxf(fade_time, 0.02))
    _tween.tween_callback(_hide)


# Applies the radius and the effect's Ground options.
func apply_ground() -> void:
    var mat := material_override as ShaderMaterial
    var designed := (mesh.get_meta("ep_src", mesh) if mesh != null else null) as BoxMesh
    var fx := _effect()
    if designed == null or fx == null:
        return
    var tall := maxf(global_basis.y.length(), 0.001)
    var half := designed.size.y * 0.5 * tall  # the mark's own box: this far up and down
    var above: float = fx.ground_box_top if fx.ground_box_top > 0.0 else half
    var below: float = fx.ground_box_bottom if fx.ground_box_bottom > 0.0 else half
    var angle: float = fx.ground_max_slope
    set_instance_shader_parameter("ground", Vector3(above, below, -1.0 if angle >= 90.0 else cos(deg_to_rad(angle))))
    # a bigger box is this mark's own copy
    var k := radius / (designed.size.x * 0.5) if radius > 0.0 else 1.0
    var size := Vector3(designed.size.x * k, maxf(designed.size.y, 2.0 * maxf(above, below) / tall), designed.size.z * k)
    if size.is_equal_approx(designed.size):
        mesh = designed
    else:
        if int(mesh.get_meta("qz_box", 0)) != get_instance_id():
            var box := designed.duplicate() as BoxMesh
            box.set_meta("ep_src", designed)
            box.set_meta("qz_box", get_instance_id())
            mesh = box
        (mesh as BoxMesh).size = size
    if mat != null:
        _apply_material(fx, mat)


func _apply_material(fx: Node, mat: ShaderMaterial) -> void:
    var src: ShaderMaterial = mat.get_meta("ep_src", mat)
    if src.shader == null:
        return
    var shader := src.shader
    if fx.ground_mode == 2 and flat_shader != null:
        shader = flat_shader
    var cracks: Texture2D = src.get_shader_parameter("crack_tex")
    if fx.ground_crack_texture != null:
        cracks = fx.ground_crack_texture
    if mat.shader == shader and mat.get_shader_parameter("crack_tex") == cracks:
        return
    if int(mat.get_meta("qz_mat", 0)) != get_instance_id():
        mat = mat.duplicate() as ShaderMaterial
        mat.set_meta("ep_src", src)
        mat.set_meta("qz_mat", get_instance_id())
        material_override = mat
    mat.shader = shader
    mat.set_shader_parameter("crack_tex", cracks)


# The effect this mark belongs to: it holds the Ground options.
func _effect() -> Node:
    var n := get_parent()
    while n != null and not "ground_mode" in n:
        n = n.get_parent()
    return n


# True for the cracked look, the only one that shows a crack texture.
func has_cracks() -> bool:
    var m := material_override as ShaderMaterial
    if m == null:
        return false
    var style: Variant = m.get_shader_parameter("style")
    return style == null or style == 0


func _set_progress(v: float) -> void:
    set_instance_shader_parameter("progress", v)


func _set_fade(v: float) -> void:
    _fade = v
    set_instance_shader_parameter("fade", v)


func _hide() -> void:
    visible = false
