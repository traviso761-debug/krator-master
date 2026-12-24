@tool
class_name QZFireVolumetric
extends QZFireBase
## Controller of the volumetric fires: goes on the root of a fire made of flames, particles and lights, and
## finds them anywhere under it.

@export_group("Quality")
## Use Global follows QZFireVolumetricQuality (a settings menu). Any other level fixes this fire to it.
@export_enum("Use Global:0", "High:1", "Medium:2", "Low:3", "Very Low:4", "Custom:5") var quality_level := 0:
    set(v):
        quality_level = v
        apply_quality()
        notify_property_list_changed()
## Samples per pixel through a flame: more is smoother and costs more.
@export_range(8, 64) var custom_flame_samples := 36:
    set(v):
        custom_flame_samples = v
        apply_quality()
## The second noise that bends the flames. Off is cheaper and stiffer.
@export var custom_flame_detail := true:
    set(v):
        custom_flame_detail = v
        apply_quality()
## Share of the sparks and smoke that is drawn.
@export_range(0.05, 1.0, 0.01) var custom_particles := 1.0:
    set(v):
        custom_particles = v
        apply_quality()
## Draws the smoke.
@export var custom_smoke := true:
    set(v):
        custom_smoke = v
        apply_quality()
## Draws the shimmer of hot air above the bigger fires.
@export var custom_heat_haze := true:
    set(v):
        custom_heat_haze = v
        apply_quality()
## Lights the scene around the fire.
@export var custom_light := true:
    set(v):
        custom_light = v
        apply_quality()
## Lets that light cast shadows, on the fires made with shadows.
@export var custom_light_shadows := true:
    set(v):
        custom_light_shadows = v
        apply_quality()

var _streams: Array[GPUParticles3D] = []
var _cyc: Array[GPUParticles3D] = []
var _once: Array[GPUParticles3D] = []
var _pop: Array[GPUParticles3D] = []
var _subs: Array[QZFireVolumetric] = []
var _late_once: Array[GPUParticles3D] = []
var _bodies: Array[MeshInstance3D] = []  # the flames themselves (metadata `flame`)
var _burn := {}  # how far each of them is lit, 0 to 1
var _cut := {}  # what a lower quality switched off, to switch back on: [node, property]
var _lit := false  # the second stage has started
var _linger := 0.0
var _id := 0


func _ready() -> void:
    if not _begin():
        return
    add_to_group("qz_fire_volumetric")
    _scan(self)
    _look_ready()
    _read_lights()
    _set_streams(false)
    _apply_amount()
    _finish_ready()


func _scan(n: Node) -> void:
    for c in n.get_children():
        if c is QZFireVolumetric:
            _subs.append(c)
            continue
        if c is GPUParticles3D:
            var gp := c as GPUParticles3D
            if String(gp.name).begins_with("Late") and (gp.one_shot or gp.has_meta("restart")):
                _late_once.append(gp)
            elif gp.has_meta("restart"):
                _once.append(gp)
            elif String(gp.name).begins_with("Pop"):
                _pop.append(gp)
                has_pop = true
            elif gp.one_shot:
                _once.append(gp)
            else:
                _streams.append(gp)
                if gp.has_meta("cycle"):
                    _cyc.append(gp)
            _linger = maxf(_linger, gp.lifetime)
        elif c is Light3D:
            _lights.append(c)
        elif c is MeshInstance3D and c.has_meta("flame"):
            _bodies.append(c)
            _linger = maxf(_linger, 0.6)
        _scan(c)


func _process(delta: float) -> void:
    _t += delta
    if active and follow != null and is_instance_valid(follow):
        global_position = follow.global_position
    _tick_bodies(delta)
    if not active:
        return
    if _new_cycle(delta):
        _fire_once()
    if mode == "pulse":
        var on := _cycle_level() > 0.02
        for p in _pulsed():
            p.emitting = on and _due(p)
    _tick_light(delta)


## Burns in place.
func play() -> void:
    _id += 1
    var id := _id
    active = true
    _t = 0.0
    if follow != null and is_instance_valid(follow):
        global_position = follow.global_position
    _apply_amount()
    _fire_once()
    for p in _streams:
        if _due(p):
            p.restart()
            p.emitting = true
        else:
            p.emitting = false
    _fade_light(1.0)
    for sub in _subs:
        sub.play()
    if duration > 0.0:
        get_tree().create_timer(duration).timeout.connect(_auto_stop.bind(id))


## Dies down: emitters stop, the light fades, `finished` fires when the last particle is gone.
func stop() -> void:
    if not active:
        return
    _id += 1
    var id := _id
    active = false
    _set_streams(false)
    _fade_light(0.0)
    for sub in _subs:
        sub.stop()
    get_tree().create_timer(_linger + 0.3).timeout.connect(_done.bind(id))


## A flare: the light surges and the "Pop*" emitters fire.
func pop() -> void:
    if not active:
        return
    for p in _pop:
        p.restart()
    _flare = 0.6


## Starts the second stage (the "Late*" emitters) now.
func trigger() -> void:
    _trigger(_id)
    for sub in _subs:
        sub.trigger()


## Pulse on for `on` seconds, off for `off`, repeating. set_cycle(0) = constant.
func set_cycle(on: float, off := 0.0) -> void:
    if on > 0.0 and off > 0.0:
        mode = "pulse"
        on_time = on
        off_time = off
        _t = 0.0
    else:
        mode = "steady"
        if active:
            for p in _pulsed():
                p.emitting = _due(p)
            _set_light(_factor)
    for sub in _subs:
        sub.set_cycle(on, off)


# Emitters a duty cycle switches: those with the metadata `cycle`, or all the steady ones.
func _pulsed() -> Array[GPUParticles3D]:
    return _cyc if not _cyc.is_empty() else _streams


func _apply_amount() -> void:
    QZFireSize.apply(self)
    var settings := quality_settings()
    var r := clampf(intensity * quality * float(settings.particles), 0.01, 1.0)
    for p in _streams:
        var haze := String(p.name).contains("Haze")  # a few big quads: all of them or none
        p.amount_ratio = 1.0 if haze else r
        if haze or String(p.name).contains("Smoke") or String(p.name).contains("Wisp"):
            _switch(p, "visible", settings.haze if haze else settings.smoke)
    for l in _lights:
        _switch(l, "visible", settings.light)
        _switch(l, "shadow_enabled", settings.shadows)
    for sub in _subs:
        sub.set_intensity(intensity)
        sub.set_quality(quality)


## The quality values this fire uses right now (see QZFireVolumetricQuality.PRESETS).
func quality_settings() -> Dictionary:
    if quality_level == 5:
        return {"samples": custom_flame_samples, "detail": custom_flame_detail, "particles": custom_particles, "smoke": custom_smoke,
                "haze": custom_heat_haze, "light": custom_light, "shadows": custom_light_shadows}
    return QZFireVolumetricQuality.PRESETS[quality_level if quality_level > 0 else QZFireVolumetricQuality.level]


## Applies a changed quality while the fire burns: nothing restarts.
func apply_quality() -> void:
    if _live():
        _apply_amount()


# Only ever switches off what was on, and only switches back on what it switched off itself.
func _switch(node: Node, property: String, allowed: bool) -> void:
    var key := [node, property]
    if not allowed and node.get(property):
        node.set(property, false)
        _cut[key] = true
    elif allowed and _cut.erase(key):
        node.set(property, true)


func _notification(what: int) -> void:
    if what == NOTIFICATION_EDITOR_PRE_SAVE:  # a lower quality must not end up in the saved scene
        for key in _cut:
            if is_instance_valid(key[0]):
                key[0].set(key[1], true)
        _cut.clear()


func _validate_property(property: Dictionary) -> void:
    super(property)
    if String(property.name).begins_with("custom_") and property.name != "custom_palette" and quality_level != 5:
        property.usage = PROPERTY_USAGE_NO_EDITOR


func _idle() -> void:
    _set_streams(false)
    _set_light(0.0)
    for b in _bodies:
        _burn[b] = 0.0
        _set_burn(b, 0.0)


# Each flame catches and dies down on its own clock: stopped, waiting for the second stage, or let go.
func _tick_bodies(delta: float) -> void:
    var in_cycle := mode != "pulse" or _cycle_level() > 0.02
    for b in _bodies:
        var on := active and in_cycle and _due(b) and _may_burn(b)
        var v := move_toward(float(_burn.get(b, 0.0)), 1.0 if on else 0.0, delta / (0.35 if on else 0.6))
        _burn[b] = v
        _set_burn(b, v * lerpf(0.4, 1.0, intensity))


# Every flame has its own copy of its material: its own height, timing and speed. The preview puts the original back.
func _set_burn(b: MeshInstance3D, v: float) -> void:
    var m := b.material_override as ShaderMaterial
    if m == null:
        return
    if int(m.get_meta("qz_burn", 0)) != b.get_instance_id():
        var own := m.duplicate() as ShaderMaterial
        own.set_meta("fp_src", m.get_meta("fp_src", m))
        own.set_meta("qz_burn", b.get_instance_id())
        own.set_shader_parameter("phase", randf() * 40.0)
        b.material_override = own
        m = own
    m.set_shader_parameter("burn", v)
    m.set_shader_parameter("flame_speed", speed)
    var settings := quality_settings()
    m.set_shader_parameter("steps", maxi(roundi(float(settings.samples) * lerpf(0.4, 1.0, quality)), 8))
    m.set_shader_parameter("detail", settings.detail)


func _cycled_light() -> bool:
    return mode != "steady"


# A "Late*" emitter burns only once the second stage has started.
func _due(p: Node) -> bool:
    return _lit or not String(p.name).begins_with("Late")


func _trigger(id: int) -> void:
    if id != _id or not active:
        return
    _lit = true
    for p in _streams:
        if String(p.name).begins_with("Late") and _may_burn(p):
            p.restart()
            p.emitting = true
    for p in _late_once:
        if _may_burn(p):
            p.restart()
    if _factor > 0.0:  # no flash from a released jet
        _flare = 0.5
    triggered.emit()


func _may_burn(_p: Node) -> bool:
    return true


func _set_streams(on: bool) -> void:
    for p in _streams:
        p.emitting = on


# The start of a play or of a new cycle: bursts go off and the second stage is timed.
func _fire_once() -> void:
    _lit = false
    for p in _once:
        var d := float(p.get_meta("delay", 0.0))
        if d > 0.0:
            get_tree().create_timer(d).timeout.connect(p.restart)
        else:
            p.restart()
    if trigger_delay >= 0.0:
        get_tree().create_timer(maxf(trigger_delay, 0.001)).timeout.connect(_trigger.bind(_id))


func _auto_stop(id: int) -> void:
    if id == _id:
        stop()


func _done(id: int) -> void:
    if id != _id:
        return
    finished.emit()
    if free_when_done and not Engine.is_editor_hint():
        queue_free()
