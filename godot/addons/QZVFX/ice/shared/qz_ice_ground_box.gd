@tool
class_name QZIceGroundBox
extends MeshInstance3D
## Editor only: draws the decal box of each ground part while its effect is selected. The effect adds it as an
## internal node, so it is never saved and never in the game.

const TOP := Color(1.0, 0.6, 0.1)
const BOTTOM := Color(0.2, 0.7, 1.0)

var _lines := ImmediateMesh.new()


func _init() -> void:
    visible = false
    top_level = true  # the lines are in world space
    mesh = _lines
    cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    var material := StandardMaterial3D.new()
    material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    material.vertex_color_use_as_albedo = true
    material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    material.no_depth_test = true  # the half under the floor shows too
    material_override = material


func _process(_delta: float) -> void:
    if not Engine.is_editor_hint():
        return
    var fx := get_parent()
    var boxes: Array = _boxes(fx) if fx.ground_mode == 1 and _selected(fx) else []
    visible = not boxes.is_empty()
    _lines.clear_surfaces()
    if boxes.is_empty():
        return
    global_transform = Transform3D.IDENTITY
    _lines.surface_begin(Mesh.PRIMITIVE_LINES)
    for box in _merged(boxes):
        _outline(box[0], box[1], box[2], box[3])
    _lines.surface_end()


func _selected(fx: Node) -> bool:
    var editor: Variant = Engine.get_singleton("EditorInterface")
    for n: Node in editor.get_selection().get_selected_nodes():
        if n == fx or fx.is_ancestor_of(n):
            return true
    return false


# One [frame at the part's center, half size on the ground, reach up, reach down] for each decal part.
func _boxes(fx: Node) -> Array:
    var out := []
    for n: Node in fx.find_children("*", "MeshInstance3D", true, false):
        if not n.has_method("apply_ground") or n.call("_effect") != fx:
            continue
        var mark := n as MeshInstance3D
        var designed := mark.mesh.get_meta("ep_src", mark.mesh) as BoxMesh
        var turn := mark.global_basis
        if designed == null or is_zero_approx(turn.determinant()):
            continue
        var own := designed.size.y * 0.5 * turn.y.length()  # 0 = the mark's own box
        var radius: float = n.get("radius")
        var k := radius / (designed.size.x * 0.5) if radius > 0.0 else 1.0
        var half := Vector2(designed.size.x * turn.x.length(), designed.size.z * turn.z.length()) * 0.5 * k
        var up: float = fx.ground_box_top if fx.ground_box_top > 0.0 else own
        var down: float = fx.ground_box_bottom if fx.ground_box_bottom > 0.0 else own
        out.append([Transform3D(turn.orthonormalized(), mark.global_position), half, up, down])
    return out


# Parts stacked on the same spot show as one box, as wide and reaching as far as the biggest of them.
func _merged(boxes: Array) -> Array:
    var out := []
    for box: Array in boxes:
        var same := out.filter(func(o: Array) -> bool: return _stacked(o[0], box[0]))
        if same.is_empty():
            out.append(box)
            continue
        var into: Array = same[0]
        var lift: float = (into[0].affine_inverse() * box[0].origin).y  # how much higher this part sits
        into[1] = into[1].max(box[1])
        into[2] = maxf(into[2], box[2] + lift)
        into[3] = maxf(into[3], box[3] - lift)
    return out


# Turned the same way and only a few centimeters above or below each other.
func _stacked(a: Transform3D, b: Transform3D) -> bool:
    var apart := a.affine_inverse() * b.origin
    return a.basis.is_equal_approx(b.basis) and Vector2(apart.x, apart.z).length() < 0.01 and absf(apart.y) < 0.25


func _outline(frame: Transform3D, half: Vector2, up: float, down: float) -> void:
    var corners := PackedVector2Array([-half, Vector2(half.x, -half.y), half, Vector2(-half.x, half.y)])
    for i in 4:
        var a: Vector2 = corners[i]
        var b: Vector2 = corners[(i + 1) % 4]
        for side: Array in [[up, TOP], [-down, BOTTOM]]:  # the color changes at the mark's center
            var end := Vector3(a.x, side[0], a.y)
            _line(frame * Vector3(a.x, 0.0, a.y), frame * end, side[1])
            _line(frame * end, frame * Vector3(b.x, side[0], b.y), side[1])


func _line(a: Vector3, b: Vector3, color: Color) -> void:
    _lines.surface_set_color(color)
    _lines.surface_add_vertex(a)
    _lines.surface_set_color(color)
    _lines.surface_add_vertex(b)
