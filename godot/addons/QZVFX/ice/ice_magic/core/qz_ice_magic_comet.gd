@tool
class_name QZIceMagicComet
extends QZIceMagic
## A comet: "Spell/Head" falls onto this spot and lands at the root's `impact_at`.

## Where the comet starts, seen from the impact point.
@export var from_offset := Vector3(5.0, 13.0, 2.0)


func _prepare_cast() -> void:
    var up := from_offset.normalized()
    _tweak($Spell/Head, "basis", Basis.looking_at(-up, Vector3.BACK if absf(up.z) < 0.9 else Vector3.UP))
    _tweak($Spell/Head, "position", from_offset)
    if _targeted:
        _spell.top_level = true
        _spell.global_transform = global_transform


func _target_step(delta: float) -> void:
    super(delta)
    if time >= float(get_meta("impact_at")):
        _tracking = null  # the crater stays where it hit


func _cast_step() -> void:
    var k := clampf(time / float(get_meta("impact_at")), 0.0, 1.0)
    ($Spell/Head as Node3D).position = from_offset * (1.0 - k * k) + Vector3(0.0, 0.5 * k, 0.0)
