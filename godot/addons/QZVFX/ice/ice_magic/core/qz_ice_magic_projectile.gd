@tool
class_name QZIceMagicProjectile
extends QZIceMagic
## A spell that flies. "Spell/Head" flies forward (metadata `fly_distance` and `fly_speed`; Duration is the
## flight time). To ride your own node: Duration -1, fly_distance 0, then stop() on arrival.
## cast_to() and cast_on() make it home in on the point at `fly_speed`.
## What is under "Spell/Hit" (if anything) goes off where the flight ends.


var _hit_rest := Transform3D.IDENTITY


func _prepare_cast() -> void:
    for c in find_children("*", "GeometryInstance3D", true, false):
        if _in_hit(c):  # clear what is left of the last burst
            if c is GPUParticles3D:
                (c as GPUParticles3D).restart()
                (c as GPUParticles3D).emitting = false
            else:
                c.visible = false
    if _targeted:
        _open = true
        _spell.top_level = true
        _spell.global_transform = global_transform


func _target_step(delta: float) -> void:
    if not _open:
        return
    var here := _spell.global_position
    var offset := _destination - here
    var scale_by := _spell.global_basis.get_scale()
    var distance := offset.length()
    var step := delta * float($Spell/Head.get_meta("fly_speed", 16.0)) * absf(scale_by.z)
    if distance > 0.00001:
        var up := Vector3.RIGHT if absf(offset.y / distance) > 0.99 else Vector3.UP
        _spell.global_basis = Basis.looking_at(offset, up) * Basis.from_scale(scale_by)
    _spell.global_position = here.move_toward(_destination, step)
    if distance <= step:
        _tracking = null
        impact.emit(shake)
        _arrive()
        _explode()


func stop() -> void:
    var riding := active and duration < 0.0 and not _open
    super()
    if riding and get_node_or_null("Spell/Hit") != null:
        _explode()
        impact.emit(shake)


func _arm_impact(id: int, k: float) -> void:
    if get_node_or_null("Spell/Hit") == null:
        super(id, k)
    elif not _open and duration >= 0.0:  # aimed flights say when they hit
        get_tree().create_timer(duration * k).timeout.connect(_impact.bind(id))


func _impact(id: int) -> void:
    if get_node_or_null("Spell/Hit") == null:
        super(id)
    elif id == _id and is_inside_tree():
        _explode()
        impact.emit(shake)


# The hit waits for the end of the flight instead of starting with the cast.
func _skipped(c: Node) -> bool:
    return _in_hit(c) or super(c)


func _in_hit(c: Node) -> bool:
    var hit := get_node_or_null("Spell/Hit")
    return hit != null and hit.is_ancestor_of(c)


func _explode() -> void:
    var hit := get_node_or_null("Spell/Hit") as Node3D
    if hit == null:
        return
    var head := $Spell/Head as Node3D
    var at := head.global_position
    for c in head.get_children():
        if c in _parts:
            c.visible = false  # the rock itself is gone
    if not hit.top_level:
        _hit_rest = hit.transform
        hit.top_level = true  # level with the world, whichever way it flew
    hit.global_transform = Transform3D(Basis.from_scale(global_basis.get_scale()), at)
    if _light != null:
        _tweak(_light, "position", _spell.to_local(at))
        _pulse(light_energy * light_scale * intensity)
    for c in hit.get_children():
        if super._skipped(c):
            continue
        if c is GPUParticles3D:
            (c as GPUParticles3D).restart()
            (c as GPUParticles3D).emitting = true
        else:
            c.set("time_scale", speed)
            c.call("begin", 1.0e9)


# Also puts the burst back: before the next cast and before the scene is saved.
func _untweak() -> void:
    var hit := get_node_or_null("Spell/Hit") as Node3D
    if hit != null and hit.top_level:
        hit.top_level = false
        hit.transform = _hit_rest
    super()
