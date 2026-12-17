@tool
class_name QZCharacterFXPreview
extends RefCounted
## Editor preview of a character effect: the scene plays in place, and restore() puts back what the preview
## touched on the effect's own children (emitters, lights, parts) before saving.

var _snap := {}


## True when `n` (an effect controller) is the root of the open scene or anywhere inside it.
static func editing(n: Node) -> bool:
    if not Engine.is_editor_hint() or not n.is_inside_tree():
        return false
    var r := n.get_tree().edited_scene_root
    return r != null and (n == r or r.is_ancestor_of(n))


func _init(root: Node3D) -> void:
    for c in root.get_children():
        var d := {}
        if c is Node3D:
            d["transform"] = c.transform
            d["visible"] = c.visible
        if c is GPUParticles3D:
            d["emitting"] = c.emitting
            d["amount_ratio"] = c.amount_ratio
            d["speed_scale"] = c.speed_scale
            d["draw_pass_1"] = _src(c.draw_pass_1)
            d["process_material"] = _src(c.process_material)
        elif c is Light3D:
            d["light_energy"] = c.light_energy
            d["light_color"] = c.light_color
        if c is MeshInstance3D:
            d["mesh"] = _src(c.mesh)
        if c is GeometryInstance3D:
            d["material_override"] = _src(c.material_override)
        if not d.is_empty():
            _snap[c] = d


# Save the originals, never the copies.
static func _src(r: Resource) -> Resource:
    return r.get_meta("ep_src", r) if r != null else null


## Makes restore() put back `value` instead of what was there when the preview started.
func keep(node: Node, key: String, value: Variant) -> void:
    if _snap.has(node):
        _snap[node][key] = value


func restore() -> void:
    for n in _snap:
        if is_instance_valid(n):
            for k in _snap[n]:
                n.set(k, _snap[n][k])
            if n is GeometryInstance3D and n.get_instance_shader_parameter("ground") != null:
                n.set_instance_shader_parameter("ground", null)
