@tool
class_name QZCharacterFXGround
extends RefCounted
## The effect's Ground options for its flat ground parts (a mark, a ring, a floor glow on a flat PlaneMesh).


## The flat ground parts of `effect` (a nested effect keeps its own).
static func parts(effect: Node) -> Array:
    return effect.find_children("*", "GeometryInstance3D", true, false).filter(func(c: Node) -> bool: return _effect_of(c) == effect and not _look(c).is_empty())


## Puts every part the way the options say. Safe to call again at any time.
static func apply(effect: Node) -> void:
    for c in parts(effect):
        _apply(effect, c)


static func _effect_of(n: Node) -> Node:
    var p := n.get_parent()
    while p != null and not "ground_mode" in p:
        p = p.get_parent()
    return p


static func _key(n: Node) -> String:
    if n is GPUParticles3D:
        return "draw_pass_1"
    return "mesh" if n is MeshInstance3D else ""


# [mesh, material, whether the material sits on the node] of a flat ground part, or empty for anything else.
static func _look(n: Node) -> Array:
    var key := _key(n)
    if key == "":
        return []
    var mesh := n.get(key) as PrimitiveMesh
    if mesh == null:
        return []
    var plane := mesh.get_meta("ep_src", mesh) as PlaneMesh
    if plane == null or plane.orientation != PlaneMesh.FACE_Y:
        return []
    var on_node := (n as GeometryInstance3D).material_override is ShaderMaterial
    var mat := ((n as GeometryInstance3D).material_override if on_node else mesh.material) as ShaderMaterial
    return [] if mat == null else [mesh, mat, on_node]


## Names of the parts that have no entry in the effect's Ground Wrap Shaders.
static func without_wrap(effect: Node) -> PackedStringArray:
    var out := PackedStringArray()
    for c in parts(effect):
        if _wrap_of(effect, c) == null:
            out.append(c.name)
    return out


static func _wrap_of(effect: Node, n: Node) -> Shader:
    var mat: ShaderMaterial = _look(n)[1]
    var src: ShaderMaterial = mat.get_meta("ep_src", mat)
    return null if src.shader == null else effect.ground_wrap_shaders.get(src.shader)


static func _apply(effect: Node, n: Node3D) -> void:
    var look := _look(n)
    var mesh: PrimitiveMesh = look[0]
    var mat: ShaderMaterial = look[1]
    var on_node: bool = look[2]
    var wrapper := _wrap_of(effect, n)
    var wrap: bool = effect.ground_mode == 1 and wrapper != null
    var wrapped := mesh is BoxMesh
    if not wrap and not wrapped:
        return  # never wrapped: nothing is copied or touched
    var plane: PlaneMesh = mesh.get_meta("ep_src", mesh)
    var src: ShaderMaterial = mat.get_meta("ep_src", mat)
    var above: float = effect.ground_box_top
    var below: float = effect.ground_box_bottom
    var geo := n as GeometryInstance3D
    geo.set_instance_shader_parameter("ground", Vector3(above, below, -1.0 if effect.ground_max_slope >= 90.0 else cos(deg_to_rad(effect.ground_max_slope))) if wrap else null)
    if wrap and wrapped:
        var box := mesh as BoxMesh
        box.size.y = 2.0 * maxf(above, below)
        return
    if int(mat.get_meta("qz_mat", 0)) != n.get_instance_id():
        mat = mat.duplicate() as ShaderMaterial
        mat.set_meta("ep_src", src)
        mat.set_meta("qz_mat", n.get_instance_id())
    mat.shader = wrapper if wrap else src.shader
    mat.render_priority = src.render_priority - 2 if wrap else src.render_priority  # under the flames, glows and sparks
    var next: PrimitiveMesh
    if wrap:
        var tall := BoxMesh.new()
        tall.size = Vector3(plane.size.x, 2.0 * maxf(above, below), plane.size.y)
        next = tall
    else:
        next = plane if on_node else plane.duplicate() as PrimitiveMesh
    if next != plane:
        next.set_meta("ep_src", plane)
    if on_node:
        geo.material_override = mat
    else:
        next.material = mat
    n.set(_key(n), next)
