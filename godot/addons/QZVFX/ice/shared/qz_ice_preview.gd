@tool
class_name QZIcePreview
extends RefCounted
## Editor preview of an ice effect (QZIce and QZSpriteIce are @tool): the scene plays in place, and restore()
## puts back what the preview touched (emitters, lights, marks, instance values) before saving.

var _snap := {}
var _geo: Array[GeometryInstance3D] = []


## True when `n` (an effect controller) is the root of the open scene or anywhere inside it.
static func editing(n: Node) -> bool:
    if not Engine.is_editor_hint() or not n.is_inside_tree():
        return false
    var r := n.get_tree().edited_scene_root
    return r != null and (n == r or r.is_ancestor_of(n))


## True when this part may run (in the editor, only in the edited scene).
static func child_live(n: Node) -> bool:
    if not Engine.is_editor_hint() or not n.is_inside_tree():
        return true
    return editing(n)


func _init(root: Node3D) -> void:
    for c in root.find_children("*", "", true, false):
        var d := {}
        if c is GPUParticles3D:
            d["emitting"] = c.emitting
            d["amount_ratio"] = c.amount_ratio
            d["speed_scale"] = c.speed_scale
            d["draw_pass_1"] = _src(c.draw_pass_1)
            d["process_material"] = _src(c.process_material)
        elif c is Light3D:
            d["light_energy"] = c.light_energy
            d["visible"] = c.visible
            d["light_color"] = c.light_color
        if c is Node3D and c.has_meta("fly_distance"):  # a flying spell's group moves while it plays
            d["position"] = c.position
        if c is MeshInstance3D:
            d["mesh"] = _src(c.mesh)
            if c.has_method("begin"):  # marks show themselves while they play
                d["visible"] = c.visible
        if c is GeometryInstance3D:
            d["material_override"] = _src(c.material_override)
            _geo.append(c)
        if not d.is_empty():
            _snap[c] = d


# Save the originals, never the palette copies.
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
    for g in _geo:
        if is_instance_valid(g):
            for p in ["fade", "progress", "shot_seed"]:
                g.set_instance_shader_parameter(p, null)
            if g.get_instance_shader_parameter("ground") != null:  # only where the Ground options set it
                g.set_instance_shader_parameter("ground", null)
