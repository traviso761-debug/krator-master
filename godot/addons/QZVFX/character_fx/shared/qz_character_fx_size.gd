@tool
class_name QZCharacterFXSize
extends RefCounted
## Makes an effect follow its scale: Godot leaves world-space particle sizes and forces, and light range, unscaled.

# Process material values in meters. Spawn area and start speed already follow the node's scale.
const METERS := ["scale_min", "scale_max", "gravity", "damping_min", "damping_max", "radial_velocity_min", "radial_velocity_max",
        "radial_accel_min", "radial_accel_max", "linear_accel_min", "linear_accel_max", "tangential_accel_min", "tangential_accel_max"]


## One number for the effect's size: the average of its global scale.
static func of(effect: Node3D) -> float:
    var s := effect.global_basis.get_scale().abs()
    return (s.x + s.y + s.z) / 3.0


static func apply(effect: Node3D) -> void:
    if not effect.is_inside_tree():
        return
    var k := of(effect)
    if is_equal_approx(k, float(effect.get_meta("qz_k", 1.0))):
        return  # nothing changed since the last play
    effect.set_meta("qz_k", k)
    for c in effect.find_children("*", "VisualInstance3D", true, false):
        if _effect_of(c) != effect:
            continue  # a nested effect sizes itself
        if c is GPUParticles3D and not (c as GPUParticles3D).local_coords:
            _particles(c, k)
        if c is OmniLight3D:
            _light(c, k)
        elif c is GeometryInstance3D and _has_pixels(c):
            _pixels(c, k)


## Undoes light range and pixel size before the editor saves (the preview restores the particle materials).
static func restore(effect: Node) -> void:
    effect.remove_meta("qz_k")
    for c in effect.find_children("*", "VisualInstance3D", true, false):
        if c is OmniLight3D and c.has_meta("qz_range"):
            c.omni_range = c.get_meta("qz_range")
            c.remove_meta("qz_range")
        elif c is GeometryInstance3D and c.get_instance_shader_parameter("qz_size") != null:
            c.set_instance_shader_parameter("qz_size", null)


static func _effect_of(n: Node) -> Node:
    var p := n.get_parent()
    while p != null and not p.has_method("set_intensity"):
        p = p.get_parent()
    return p


# Always worked out from the original values, on a copy that belongs to this emitter.
static func _particles(p: GPUParticles3D, k: float) -> void:
    var pm := p.process_material as ParticleProcessMaterial
    if pm == null or (is_equal_approx(k, 1.0) and not pm.has_meta("qz_base")):
        return
    var base: Dictionary = pm.get_meta("qz_base", {})
    if base.is_empty():
        for n in METERS:
            base[n] = pm.get(n)
    if int(pm.get_meta("qz_size", 0)) != p.get_instance_id():
        var own := pm.duplicate() as ParticleProcessMaterial
        own.set_meta("ep_src", pm.get_meta("ep_src", pm))
        own.set_meta("qz_size", p.get_instance_id())
        p.process_material = own
        pm = own
    pm.set_meta("qz_base", base)
    for n in METERS:
        pm.set(n, base[n] * k)


static func _light(l: OmniLight3D, k: float) -> void:
    if is_equal_approx(k, 1.0) and not l.has_meta("qz_range"):
        return
    if not l.has_meta("qz_range"):
        l.set_meta("qz_range", l.omni_range)
    l.omni_range = float(l.get_meta("qz_range")) * k


# Shaders that measure their pixels in meters take the size too, so the pixels grow with the effect.
static func _has_pixels(g: GeometryInstance3D) -> bool:
    var mat := g.material_override
    if mat == null and g is GPUParticles3D and (g as GPUParticles3D).draw_pass_1 != null:
        mat = (g as GPUParticles3D).draw_pass_1.surface_get_material(0)
    elif mat == null and g is MeshInstance3D and (g as MeshInstance3D).mesh != null:
        mat = (g as MeshInstance3D).mesh.surface_get_material(0)
    if not mat is ShaderMaterial or (mat as ShaderMaterial).shader == null:
        return false
    return (mat as ShaderMaterial).shader.get_shader_uniform_list().any(func(u: Dictionary) -> bool: return u.name == "pixel_world")


static func _pixels(g: GeometryInstance3D, k: float) -> void:
    if not is_equal_approx(k, 1.0) or g.get_instance_shader_parameter("qz_size") != null:
        g.set_instance_shader_parameter("qz_size", k)
