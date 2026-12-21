@tool
class_name QZFirePreview
extends RefCounted
## Editor preview of a fire scene (QZFire and QZSpriteFire are @tool): the scene plays in place, and restore()
## puts back what the preview touched (emitters, lights, instance values) before saving.

var _snap := {}
var _geo: Array[GeometryInstance3D] = []


## True when `n` (a fire controller) is the root of the open scene or anywhere inside it.
static func editing(n: Node) -> bool:
    if not Engine.is_editor_hint() or not n.is_inside_tree():
        return false
    var r := n.get_tree().edited_scene_root
    return r != null and (n == r or r.is_ancestor_of(n))


## True when `n` is a node of a fire scene that is previewing: its lights, spinners and parts run too.
static func child_live(n: Node) -> bool:
    if not Engine.is_editor_hint() or not n.is_inside_tree():
        return true
    var r := n.get_tree().edited_scene_root
    return r != null and (n == r or r.is_ancestor_of(n))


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
            d["light_color"] = c.light_color
            for p in ["base_energy", "flicker"]:
                if c.get(p) != null:
                    d[p] = c.get(p)
        if c is MeshInstance3D:
            d["mesh"] = _src(c.mesh)
        if c is GeometryInstance3D:
            d["material_override"] = _src(c.material_override)
            _geo.append(c)
        if not d.is_empty():
            _snap[c] = d


# Save the originals, never the palette copies.
static func _src(r: Resource) -> Resource:
    return r.get_meta("fp_src", r) if r != null else null


## Makes restore() put back `value` instead of what was there when the preview started.
func keep(node: Node, key: String, value: Variant) -> void:
    if _snap.has(node):
        _snap[node][key] = value


func restore() -> void:
    for n in _snap:
        if not is_instance_valid(n):
            continue
        for k in _snap[n]:
            n.set(k, _snap[n][k])
    for g in _geo:
        if is_instance_valid(g):
            for p in ["fade", "flash", "progress"]:
                g.set_instance_shader_parameter(p, null)
            if g.get_instance_shader_parameter("ground") != null:  # only where the Ground options set it
                g.set_instance_shader_parameter("ground", null)
