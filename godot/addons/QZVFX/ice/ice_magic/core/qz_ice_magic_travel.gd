@tool
class_name QZIceMagicTravel
extends QZIceMagic
## Something that travels from the caster to "Spell/End" (move that node to change how far). cast_to() and
## cast_on() send it to the target. The puffs under "Spell/Path" are spread along the way.


func _prepare_cast() -> void:
    var end := $Spell/End as Node3D
    var reach := -end.position.z
    if _targeted:
        var ground := to_local(_destination)
        ground.y = 0.0
        reach = ground.length()
        if reach > 0.0001:
            _spell.basis = Basis.looking_at(ground, Vector3.UP)
        _spell.top_level = true
        _tweak(end, "position", Vector3.FORWARD * reach)
    var stretch := maxf(reach, 0.5) / float(get_meta("shape_reach"))
    for g: GeometryInstance3D in _spell.find_children("*", "GeometryInstance3D", true, false):
        if not g is GPUParticles3D:
            _shader_value(g, "stretch", stretch)
    for p: Node3D in $Spell/Path.get_children():
        _tweak(p, "position", p.position * Vector3(1.0, 1.0, stretch))


func _target_step(_delta: float) -> void:
    _tracking = null  # once it sets off its course is fixed
