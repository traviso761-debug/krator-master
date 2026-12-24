@tool
class_name QZIceMagicCleave
extends QZIceMagic
## A ridge of crystals that tears along the ground to "Spell/End" (move that node to change the length).
## cast_to() and cast_on() run it to the target: the ridge in "Spell/Ridge" is refilled to the new length.


func _prepare_cast() -> void:
    var reach := -($Spell/End as Node3D).position.z
    if _targeted:
        var ground := to_local(_destination)
        ground.y = 0.0
        reach = ground.length()
        if reach > 0.0001:
            _spell.basis = Basis.looking_at(ground, Vector3.UP)
        _spell.top_level = true
    _stretch(maxf(reach, 0.6))


func _target_step(_delta: float) -> void:
    _tracking = null  # once it breaks ground its path is committed


func _stretch(reach: float) -> void:
    var made_for := float(get_meta("shape_reach"))
    if is_equal_approx(reach, made_for):
        return
    var run_speed := float(get_meta("run_speed"))
    var shift := (reach - made_for) / run_speed
    var k := reach / made_for
    _tweak($Spell/End, "position", Vector3.FORWARD * reach)
    _tweak(self, "metadata/impact_at", reach / run_speed)
    _tweak(self, "_linger", _linger + maxf(shift, 0.0))
    for c in $Spell/End.get_children():
        if c is GPUParticles3D:
            _tweak(c, "metadata/delay", float(c.get_meta("delay", 0.0)) + shift)
        elif "late" in c:
            _tweak(c, "late", shift)
    for c in $Spell/Ridge.get_children():
        if c is GPUParticles3D:
            _tweak(c, "position", c.position * Vector3(1.0, 1.0, k))
            _tweak(c, "metadata/delay", float(c.get_meta("delay", 0.0)) * k)
        elif c is MultiMeshInstance3D:
            _tweak(c, "release", float(c.get("release")) + shift)
            _tweak(c, "multimesh", _refilled(c.multimesh, k, run_speed))
            _tweak(c, "extra_cull_margin", maxf(reach - 20.0, 0.0))


# The same crystals at the same spacing over a ridge `k` times as long. (A buffer entry is 16 floats: the
# transform, where [11] is the z position, then the custom data, where [12] is the moment it grows.)
func _refilled(from: MultiMesh, k: float, run_speed: float) -> MultiMesh:
    var data := from.buffer
    var order := range(from.instance_count)
    order.sort_custom(func(a: int, b: int) -> bool: return data[a * 16 + 11] > data[b * 16 + 11])
    var count := maxi(roundi(from.instance_count * k), 1)
    var spacing := float(get_meta("shape_reach")) / from.instance_count
    var slots := range(count)
    slots.sort_custom(func(a: int, b: int) -> bool: return fposmod(a * 0.618034, 1.0) < fposmod(b * 0.618034, 1.0))  # any prefix stays spread out
    var filled := PackedFloat32Array()
    for slot: int in slots:
        var at := float(slot) / count * from.instance_count
        var i: int = order[mini(int(at), from.instance_count - 1)]
        var one := data.slice(i * 16, i * 16 + 16)
        var z := (one[11] - (at - int(at)) * spacing) * k
        one[12] = maxf(one[12] + (one[11] - z) / run_speed, 0.0)
        one[11] = z
        filled.append_array(one)
    var mm := MultiMesh.new()
    mm.transform_format = MultiMesh.TRANSFORM_3D
    mm.use_custom_data = true
    mm.mesh = from.mesh
    mm.instance_count = count
    mm.buffer = filled
    mm.visible_instance_count = maxi(roundi(count * CRYSTALS[detail]), 1)
    return mm
