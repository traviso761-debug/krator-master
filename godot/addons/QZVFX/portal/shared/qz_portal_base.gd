@tool
@icon("icons/qz_portal.svg")
class_name QZPortalBase
extends Node3D
## Base of every portal effect: QZPortal (particle style) and QZSpritePortal (pixel sprite style).

signal finished
## Emitted when the effect starts. `strength` is the Shake value: use it to push your camera.
signal impact(strength: float)

@export_group("Playback")
## Plays when the scene starts. Turn off to cast from code.
@export var autoplay := true
## Seconds to wait after the scene starts before the first play. Only used with Autoplay.
@export_range(0.0, 30.0, 0.05, "or_greater", "suffix:s") var start_delay := 0.0
## Speed of the whole effect: 1 is normal, 2 is twice as fast (and half as long), 0.5 is slow motion.
@export_range(0.1, 3.0, 0.05) var speed := 1.0:
    set = set_speed
## Frees the effect once it has finished.
@export var free_when_done := false
## Seconds a sustained effect lasts. -1 = until stop().
@export_range(-1.0, 60.0, 0.1, "or_greater", "suffix:s") var duration := 2.0:
    set = set_duration

@export_group("Repeat")
## Once, or repeat every Interval seconds.
@export_enum("once", "repeat") var mode := "once":
    set = set_mode
## Seconds between two plays in Repeat mode, from the start of one to the start of the next.
@export_range(0.05, 60.0, 0.01, "or_greater", "suffix:s") var interval := 2.0

@export_group("Look")
## Effect color, light included.
@export var palette := "arcane":
    set = set_palette
## Your own colors (QZPortalColors), used instead of Palette when set.
@export var custom_palette: QZPortalColors:
    set(v):
        custom_palette = v
        if v != null and not v.changed.is_connected(_recolor_custom):
            v.changed.connect(_recolor_custom)
        _recolor_custom()
## Particle amount and light brightness. Low values drop glows, then big parts.
@export_range(0.0, 1.0, 0.01) var intensity := 1.0:
    set = set_intensity
## Multiplies the brightness of the effect's light: 1 is as designed, 0 turns the light off.
@export_range(0.0, 2.0, 0.05) var light_scale := 1.0:
    set = set_light_scale

@export_group("Impact")
## Number sent with the `impact` signal for your camera shake. Nothing moves by itself.
@export var shake := 1.0
## Peak brightness of the effect's light.
@export var light_energy := 2.0:
    set(v):
        light_energy = v
        _relight()
## Seconds the light takes to fade out after its peak.
@export_range(0.02, 5.0, 0.01, "suffix:s") var light_time := 0.5

@export_group("Ground", "ground_")
## Decal-like: marks, rings and floor glows are painted onto the surfaces inside a box around them,
## so they follow slopes and steps (those surfaces must write depth). Flat Plane: flat sheets, cheaper.
@export_enum("Decal-like:1", "Flat Plane:2") var ground_mode := 1:
    set(v):
        ground_mode = v
        _ground_changed()
        update_configuration_warnings()
        notify_property_list_changed()  # the options below only show when they do something
## How far the decal box reaches up from the mark's center, in meters (not the box's whole height).
## The paint thins out near this limit. Scaling the effect does not change it.
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:m") var ground_box_top := 0.15:
    set(v):
        ground_box_top = v
        _ground_changed()
## How far the decal box reaches down from the mark's center, in meters: raise it for steps and
## ditches. The paint thins out near this limit. Scaling the effect does not change it.
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:m") var ground_box_bottom := 1.0:
    set(v):
        ground_box_bottom = v
        _ground_changed()
## Steepest surface painted, measured from the mark's own up direction: 0 = level surfaces only,
## 50 = floors and ramps but not walls, 90 = every surface.
@export_range(0.0, 90.0, 1.0, "suffix:°") var ground_max_slope := 35.0:
    set(v):
        ground_max_slope = v
        _ground_changed()
## For each flat ground shader, the one that paints it as a decal. Only shown while a part has no
## entry (your own shader): add the pair here.
@export var ground_wrap_shaders: Dictionary[Shader, Shader] = {}:
    set(v):
        ground_wrap_shaders = v
        _ground_changed()
        update_configuration_warnings()

@export_group("Editor")
## Plays in the editor viewport. The preview is never saved.
@export var preview_in_editor := true:
    set = set_preview_in_editor
## Plays the effect once now, in the editor.
@export_tool_button("Play", "Play") var _btn_play := _tool_play
## Stops the effect: a sustained effect dies down.
@export_tool_button("Stop", "Stop") var _btn_stop := stop
## Stops the effect and plays it again from the start.
@export_tool_button("Restart", "Reload") var _btn_restart := restart

var active := false
## Particle scale of this effect (see QZPortalQuality).
var quality := 1.0

var _preview: QZPortalPreview
var _preview_id := 0
var _now := []  # one-shot particles that go off with the effect
var _bursts := []  # Short bursts: a second play does not wipe the first.
var _streams := []  # sustained emitters (not one-shot)
var _parts := []  # portal parts: sheets, beams, circles (begin / end)
var _part_sustained := false
var _seeded := []  # emitters whose shader has a per-play random seed
var _armed := false  # repeat mode: counting to the next play
var _light: Light3D
var _light_tween: Tween
var _held := false  # a sustained effect is keeping its light on
var _speed_base := {}
var _gate_seq := {}  # burst emitter -> number of its newest play: only that play closes it (kept here, never in the scene)
var _linger := 0.0  # seconds from the start until the last particle is gone
var _id := 0
var _since := 0.0
var _base := "arcane"  # the color the scene was made in


func _ready() -> void:
    if not _begin():
        return
    _scan()
    _look_ready()
    _idle()
    _finish_ready()


func _process(delta: float) -> void:
    if Engine.is_editor_hint() and _preview == null:
        return
    if mode != "repeat" or not _armed:
        return
    _since += delta
    if _since >= interval:
        play()


# ---- API

## Plays in place.
func play() -> void:
    _id += 1
    var id := _id
    active = true
    _armed = true
    _since = 0.0
    _sync_process()
    _apply_amount()
    var k := 1.0 / speed
    for p in _seeded:
        p.set_instance_shader_parameter("shot_seed", randf())
    for c in _now + _bursts + _streams + _parts:
        _start(c, float(c.get_meta("delay", 0.0)) * k, id)
    _pulse(light_energy * light_scale * intensity, _sustained())
    var at := float(get_meta("impact_at", 0.0)) * k
    if at > 0.0:
        get_tree().create_timer(at).timeout.connect(_impact.bind(id))
    else:
        impact.emit(shake)
    if not _sustained():
        get_tree().create_timer((_linger + 0.1) * k).timeout.connect(_done.bind(id))
    elif duration >= 0.0:
        get_tree().create_timer(duration * k).timeout.connect(_stop_streams.bind(id))


## A sustained effect dies down; `finished` follows once the last particle is gone.
func stop() -> void:
    _armed = false
    _sync_process()
    if not active:
        return
    _id += 1
    var id := _id
    active = false
    _sync_process()
    _set_streams(false)
    _fade_light()
    get_tree().create_timer((_linger + 0.1) / speed).timeout.connect(_done.bind(id))


## Stops, then plays again.
func restart() -> void:
    stop()
    play()


## Plays at `point`, facing `dir` if given; `up` is the ground normal.
func cast_at(point: Vector3, dir := Vector3.ZERO, up := Vector3.UP) -> void:
    _place(point, dir, up)
    play()


## Scales the number of particles of every emitter (0..1).
func set_intensity(v: float) -> void:
    intensity = clampf(v, 0.0, 1.0)
    if _live():
        _apply_amount()
        _relight()


## Particle scale of this effect.
func set_quality(q: float) -> void:
    quality = clampf(q, 0.05, 1.0)
    _apply_amount()


## Recolors the effect.
func set_palette(palette_name: String) -> void:
    palette = palette_name
    if _live():
        QZPortalPalette.apply(self, palette_name if palette_name != "" else _base)


## Seconds a sustained effect lasts (-1 = until stop()).
func set_duration(v: float) -> void:
    duration = v
    if Engine.is_editor_hint() and _preview != null and is_node_ready() and preview_in_editor:
        _editor_replay()


## once or repeat.
func set_mode(v: String) -> void:
    mode = v
    if is_node_ready():
        _sync_process()
    notify_property_list_changed()  # `interval` only shows in repeat mode


## Speed of everything (0.1..3, 1 = normal).
func set_speed(v: float) -> void:
    speed = clampf(v, 0.1, 3.0)
    if _live():
        _apply_speed()


## Multiplies the brightness of the light (0 = no light).
func set_light_scale(v: float) -> void:
    light_scale = clampf(v, 0.0, 2.0)
    _relight()


## Turns the editor preview on or off.
func set_preview_in_editor(on: bool) -> void:
    preview_in_editor = on
    if Engine.is_editor_hint() and _preview != null:
        if on:
            _editor_replay()
        else:
            _preview_id += 1
            stop()
            _idle()


# ---- children

func _scan() -> void:
    for c in find_children("*", "", true, false):
        if c is GPUParticles3D:
            var gp := c as GPUParticles3D
            var d := float(gp.get_meta("delay", 0.0))
            if gp.has_meta("gate"):
                _bursts.append(gp)
                _linger = maxf(_linger, gp.lifetime + d + float(gp.get_meta("gate")))
            elif not gp.one_shot:
                _streams.append(gp)
                _linger = maxf(_linger, gp.lifetime + d)
            else:
                _now.append(gp)
                _linger = maxf(_linger, gp.lifetime + d)
            var mat := gp.draw_pass_1.surface_get_material(0) if gp.draw_pass_1 != null else null
            if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null and (mat as ShaderMaterial).shader.code.contains("shot_seed"):
                _seeded.append(gp)
        elif c.has_method("begin") and c.has_method("part_time"):
            _parts.append(c)
            _linger = maxf(_linger, float(c.get_meta("delay", 0.0)) + float(c.call("part_time", 0.0)))
            if c.call("is_sustained"):
                _part_sustained = true
        elif c is Light3D and _light == null:
            _light = c


# Per-frame processing runs only when it is needed: repeat mode.
func _sync_process() -> void:
    set_process(_armed and mode == "repeat")


# True when something keeps going until the effect is stopped.
func _sustained() -> bool:
    return not _streams.is_empty() or _part_sustained


# Starts a child now, or after `delay` seconds.
func _start(c: Node, delay: float, id: int) -> void:
    if delay > 0.0:
        get_tree().create_timer(delay).timeout.connect(_start.bind(c, 0.0, id))
        return
    if id != _id or not is_instance_valid(c) or not is_inside_tree():
        return
    if _skipped(c):
        return
    if not c is GPUParticles3D:
        c.set("time_scale", speed)
        c.call("begin", duration if duration >= 0.0 else 1.0e9)
        return
    var gp := c as GPUParticles3D
    if gp.has_meta("gate"):
        # a burst that does not restart the emitter: particles of an earlier play stay alive
        var seq := int(_gate_seq.get(gp, 0)) + 1
        _gate_seq[gp] = seq
        gp.emitting = true
        get_tree().create_timer(float(gp.get_meta("gate")) / speed).timeout.connect(_close_burst.bind(gp, seq))
    else:
        gp.restart()
        if not gp.one_shot:
            gp.emitting = true


# Low quality drops decorations (metadata `qz_lux` 1 or 2).
func _skipped(c: Node) -> bool:
    var lux := int(c.get_meta("qz_lux", 0))
    return lux > 0 and clampf(intensity * quality, 0.0, 1.0) < (0.5 if lux == 1 else 0.25)


func _close_burst(gp: GPUParticles3D, seq: int) -> void:
    # a later play has its own timer: only the newest one closes the burst
    if is_instance_valid(gp) and int(_gate_seq.get(gp, 0)) == seq:
        gp.emitting = false


func _impact(id: int) -> void:
    if id == _id and is_inside_tree():
        impact.emit(shake)


func _stop_streams(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    _set_streams(false)
    _fade_light()
    get_tree().create_timer((_linger + 0.1) / speed).timeout.connect(_done.bind(id))


func _done(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    active = false
    _sync_process()
    finished.emit()
    if free_when_done and not Engine.is_editor_hint():
        queue_free()


# Sustained emitters stop, sustained parts close (the ones with a fixed time run their own).
func _set_streams(on: bool) -> void:
    for p in _streams:
        p.emitting = on
    if not on:
        for p in _bursts:
            p.emitting = false
        for c in _parts:
            if is_instance_valid(c) and c.call("is_sustained"):
                c.call("end")


# Moves the effect to `point`, facing `dir` if given.
func _place(point: Vector3, dir := Vector3.ZERO, up := Vector3.UP) -> void:
    if dir.length_squared() > 0.0001:
        var d := dir.normalized()
        var u := up.normalized()
        if absf(d.dot(u)) < 0.99 and up != Vector3.UP:
            d = (d - u * d.dot(u)).normalized()  # along the slope
        global_transform = Transform3D(Basis.looking_at(d, u if absf(d.dot(u)) < 0.99 else Vector3.RIGHT) * Basis.from_scale(global_basis.get_scale()), point)
    elif up != Vector3.UP:
        global_transform = Transform3D(Basis(Quaternion(Vector3.UP, up.normalized())) * global_transform.basis, point)
    else:
        global_position = point


# `hold`: a sustained effect keeps the light on until it stops.
func _pulse(energy: float, hold := false) -> void:
    if _light == null:
        return
    if _light_tween:
        _light_tween.kill()
    _light.light_energy = energy
    _light.visible = true
    _held = hold
    if not hold:
        _fade_light()


func _fade_light() -> void:
    if _light == null:
        return
    _held = false
    if _light_tween:
        _light_tween.kill()
    _light_tween = create_tween()
    _light_tween.tween_property(_light, "light_energy", 0.0, light_time).set_ease(Tween.EASE_OUT)
    _light_tween.tween_callback(func() -> void: _light.visible = false)  # an idle light is hidden, so the renderer does not count it


# A light that is being held on takes a changed setting at once.
func _relight() -> void:
    if _held:
        _light.light_energy = light_energy * light_scale * intensity


# A light color changed by hand while the editor preview runs is kept and saved.
func _keep_light_color() -> void:
    if _light == null:
        return
    var look: Dictionary = custom_palette.to_dictionary() if custom_palette != null else QZPortalPalette.PALETTES.get(palette if palette != "" else _base, {})
    if look.has("light") and not _light.light_color.is_equal_approx(look["light"]):
        _preview.keep(_light, "light_color", _light.light_color)


# Look of an effect that is not playing.
func _idle() -> void:
    _set_streams(false)
    _held = false
    if _light:
        _light.light_energy = 0.0
        _light.visible = false


func _apply_amount() -> void:
    QZPortalSize.apply(self)
    var r := clampf(intensity * quality, 0.01, 1.0)
    for p in _now + _bursts + _streams:
        if p is GPUParticles3D and (p as GPUParticles3D).amount > 3:  # single-particle bodies (the glow) stay whole
            (p as GPUParticles3D).amount_ratio = r


func _apply_speed() -> void:
    for p in _speed_base:
        if is_instance_valid(p):
            p.speed_scale = float(_speed_base[p]) * speed


# ---- plumbing

# True when the controller may touch its children: in game after _ready, in the editor only while previewing.
func _live() -> bool:
    return is_node_ready() and (not Engine.is_editor_hint() or _preview != null)


# First thing in _ready(). False = an editor instance that stays quiet.
func _begin() -> bool:
    if Engine.is_editor_hint():
        if not QZPortalPreview.editing(self):
            return false
        _preview = QZPortalPreview.new(self)
    _base = String(get_meta("palette_base", "arcane"))
    add_to_group("qz_portal")
    set_process(false)
    if not Engine.is_editor_hint():
        quality = QZPortalQuality.scale
    return true


# Remembers each emitter's speed, applies palette and speed.
func _look_ready() -> void:
    for p in find_children("*", "GPUParticles3D", true, false):
        _speed_base[p] = p.speed_scale
    if custom_palette != null or (palette != "" and palette != _base):
        QZPortalPalette.apply(self, palette)
    _apply_speed()
    QZPortalGround.apply(self)


# The preview restores originals on save, so reapply the Inspector look.
func _reapply_look() -> void:
    if custom_palette != null or (palette != "" and palette != _base):
        QZPortalPalette.apply(self, palette)
    _apply_speed()
    _apply_amount()
    QZPortalGround.apply(self)


# Last thing in _ready().
func _finish_ready() -> void:
    if Engine.is_editor_hint():
        finished.connect(_editor_replay_later)
        add_child(QZPortalGroundBox.new(), false, Node.INTERNAL_MODE_BACK)
        if preview_in_editor:
            _editor_replay()
        else:
            _idle()
    elif autoplay:
        if start_delay > 0.0:
            get_tree().create_timer(start_delay).timeout.connect(play)
        else:
            play()


func _editor_replay() -> void:
    _preview_id += 1
    play()


func _editor_replay_later() -> void:
    var id := _preview_id
    get_tree().create_timer(1.0).timeout.connect(func() -> void:
        if id == _preview_id and is_inside_tree() and preview_in_editor and mode != "repeat":
            _editor_replay())


func _tool_play() -> void:
    if Engine.is_editor_hint() and _preview == null:
        return
    play()


# A changed Ground option shows at once.
func _ground_changed() -> void:
    if _live():
        QZPortalGround.apply(self)


# Ground options show only where they do something; the wrap shaders only while a part has none.
func _ground_shown(option: String) -> bool:
    if get_child_count() == 0:
        return true
    if option == "ground_wrap_shaders":
        return ground_mode == 1 and not QZPortalGround.without_wrap(self).is_empty()
    return not QZPortalGround.parts(self).is_empty() and (option == "ground_mode" or ground_mode == 1)


func _validate_property(property: Dictionary) -> void:
    if property.name.begins_with("ground_") and not _ground_shown(property.name):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "palette":
        property.hint = PROPERTY_HINT_ENUM
        property.hint_string = ",".join(PackedStringArray(QZPortalPalette.names()))
    elif property.name == "duration" and not _made_of_sustained():
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "interval" and mode != "repeat":
        property.usage = PROPERTY_USAGE_NO_EDITOR


# Show only the options this effect uses.
func _made_of_sustained() -> bool:
    if get_child_count() == 0:
        return true
    for c in find_children("*", "", true, false):
        if c is GPUParticles3D:
            if not (c as GPUParticles3D).one_shot and not c.has_meta("gate"):
                return true
        elif c.has_method("is_sustained") and c.call("is_sustained"):
            return true
    return false


func _get_configuration_warnings() -> PackedStringArray:
    var w := PackedStringArray()
    if find_children("*", "GPUParticles3D", true, false).is_empty() and find_children("*", "MeshInstance3D", true, false).is_empty():
        w.append("This portal effect has no emitters or parts under it: there is nothing to play.")
    if ground_mode == 1:
        var bare := QZPortalGround.without_wrap(self)
        if not bare.is_empty():
            w.append("No entry in Ground Wrap Shaders for: %s. They stay flat." % ", ".join(bare))
    return w


func _notification(what: int) -> void:
    if _preview == null:
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        _preview_id += 1
        _keep_light_color()
        _preview.restore()
        QZPortalSize.restore(self)
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        _reapply_look()
        if preview_in_editor:
            _editor_replay()
        else:
            _idle()


func _recolor_custom() -> void:
    set_palette(palette)
