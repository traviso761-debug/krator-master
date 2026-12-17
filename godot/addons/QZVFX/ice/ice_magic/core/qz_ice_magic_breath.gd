@tool
class_name QZIceMagicBreath
extends QZIceMagic
## A cone breathed from the caster. cast_to() and cast_on() turn it toward the target, and it keeps sweeping
## after a target that moves.


func _prepare_cast() -> void:
    if _targeted:
        _face()


func _target_step(_delta: float) -> void:
    _face()


func _face() -> void:
    var flat := to_local(_destination)
    flat.y = 0.0
    if flat.length_squared() > 0.0001:
        _spell.basis = Basis.looking_at(flat)
