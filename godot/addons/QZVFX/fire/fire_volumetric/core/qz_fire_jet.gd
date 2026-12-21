@tool
class_name QZFireVolumetricJet
extends QZFireVolumetric
## A held, aimed jet of fire (flamethrower, fire trap).

signal fired
signal released

@export_group("Jet")
## Starts the main flame, like squeezing a flamethrower's trigger. Turns the whole effect on first if it is off.
## In code: fire()
@export_tool_button("Pull Trigger", "Play") var _btn_fire := fire
## Stops the main flame, like letting go of the trigger. A small pilot flame (if there is one) stays lit;
## use Stop to put everything out. In code: fire(false)
@export_tool_button("Release Trigger", "Stop") var _btn_release := _release

var firing := false

var _burst_id := 0


func play() -> void:
    firing = true
    super.play()


func stop() -> void:
    firing = false
    super.stop()


func cast_at(point: Vector3, dir := Vector3.ZERO) -> void:
    follow = null
    global_position = point
    aim(dir)
    play()


func aim(dir: Vector3) -> void:
    if dir.length_squared() > 0.0001:
        global_basis = QZFireAim.aim_basis(Vector3.FORWARD, dir) * Basis.from_scale(global_basis.get_scale())


func aim_at(point: Vector3) -> void:
    aim(point - global_position)


func fire(on := true) -> void:
    if on == firing:
        return
    firing = on
    if on:
        if not active:
            play()
        for p in _streams:
            p.emitting = _due(p)
        _fade_light(1.0)
        fired.emit()
    else:
        for p in _streams:
            if not String(p.name).begins_with("Pilot"):
                p.emitting = false
        if not _has_pilot():
            _fade_light(0.0)  # no flame left to light the scene
        released.emit()


func burst(seconds := 1.0) -> void:
    _burst_id += 1
    var id := _burst_id
    fire(true)
    get_tree().create_timer(maxf(seconds, 0.05)).timeout.connect(func() -> void:
        if id == _burst_id:
            fire(false))


# A delayed flame stays out if the trigger was let go while it waited.
func _may_burn(p: Node) -> bool:
    return firing or String(p.name).begins_with("Pilot")


func _has_pilot() -> bool:
    return _streams.any(func(p: GPUParticles3D) -> bool: return String(p.name).begins_with("Pilot"))


func _release() -> void:
    fire(false)
