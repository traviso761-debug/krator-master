@tool
class_name QZIceMagicBeam
extends QZIceMagic
## A beam. It reaches to "Spell/Tip": move that node to make it longer or shorter. cast_to() and cast_on()
## stretch it to the target.


func _prepare_cast() -> void:
    if not _targeted:
        _set_span(maxf(-($Spell/Tip as Node3D).position.z, 0.1))


func _target_step(_delta: float) -> void:
    _set_span(_aim_spell())


func _set_span(distance: float) -> void:
    var stretch := distance / float(get_meta("shape_reach"))
    ($Spell/Shaft as Node3D).visible = distance > 0.001
    for g: GeometryInstance3D in $Spell/Shaft.find_children("*", "GeometryInstance3D", true, false):
        _shader_value(g, "stretch", stretch)
        _tweak(g, "extra_cull_margin", maxf(distance - 20.0, 0.0))
    if _targeted:
        _tweak($Spell/Tip, "position", Vector3.FORWARD * distance)
        var snow := $Spell/Snow as GPUParticles3D  # loose snow must not overshoot a near target
        var flies := (snow.process_material as ParticleProcessMaterial).initial_velocity_max * snow.lifetime
        _tweak(snow, "scale", Vector3(1.0, 1.0, minf(distance / flies, 1.0)))
