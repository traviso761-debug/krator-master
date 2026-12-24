@tool
@icon("icons/qz_explosion.svg")
class_name QZExplosionBase
extends Node3D
## Base of every explosion: QZExplosion (particle style) and QZSpriteExplosion (pixel sprite style).

signal finished
## Emitted at the blast and the second stage. Use `strength` for camera shake.
signal exploded(strength: float)

@export_group("Playback")
## Plays when the scene starts. Turn off to trigger it from code.
@export var autoplay := true
## Seconds to wait after the scene starts before the effect goes off. Only used with Autoplay.
@export_range(0.0, 30.0, 0.05, "or_greater", "suffix:s") var start_delay := 0.0
## Speed of the whole effect: 1 is normal, 2 is twice as fast (and half as long), 0.5 is slow motion.
@export_range(0.1, 3.0, 0.05) var speed := 1.0:
    set = set_speed
## Frees the effect once it has finished.
@export var free_when_done := false
## Seconds the lingering fire burns. -1 = until stop().
@export_range(-1.0, 60.0, 0.1, "or_greater", "suffix:s") var burn_time := 4.0:
    set = set_burn_time

@export_group("Repeat")
## Once, or repeat every Interval seconds.
@export_enum("once", "repeat") var mode := "once":
    set = set_mode
## Seconds from one blast to the next in Repeat mode.
@export_range(0.2, 60.0, 0.1, "or_greater", "suffix:s") var interval := 4.0

@export_group("Look")
## Fire color. Smoke, debris and scorch marks keep theirs.
@export var palette := "orange":
    set = set_palette
## Your own colors (QZExplosionColors), used instead of Palette when set.
@export var custom_palette: QZExplosionColors:
    set(v):
        custom_palette = v
        if v != null and not v.changed.is_connected(_recolor_custom):
            v.changed.connect(_recolor_custom)
        _recolor_custom()
## Particle amount and light brightness (0 to 1).
@export_range(0.0, 1.0, 0.01) var intensity := 1.0:
    set = set_intensity
## Multiplies the brightness of the flash light: 1 is as designed, 0 turns the light off.
@export_range(0.0, 2.0, 0.05) var light_scale := 1.0:
    set = set_light_scale

@export_group("Blast")
## Number sent with the `exploded` signal for your camera shake. Nothing moves by itself.
@export var shake := 1.0
## Peak brightness of the blast light.
@export var light_energy := 10.0
## Seconds the light flash takes to fade out after its peak.
@export_range(0.05, 10.0, 0.05, "suffix:s") var light_time := 0.35
## Seconds until the second stage starts.
@export_range(0.0, 10.0, 0.05, "suffix:s") var late_delay := 0.4
## Second flash strength, as a multiple of Light Energy (0 = none).
@export_range(0.0, 4.0, 0.05) var late_light := 1.4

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
## Sets the effect off once now, in the editor.
@export_tool_button("Play", "Play") var _btn_play := _tool_play
## Stops the effect: lingering fire dies down and the parts dissolve.
@export_tool_button("Stop", "Stop") var _btn_stop := stop
## Stops the effect and sets it off again from the start.
@export_tool_button("Restart", "Reload") var _btn_restart := restart

var active := false
## Particle scale of this explosion (see QZExplosionQuality).
var quality := 1.0

var _preview: QZExplosionPreview
var _preview_id := 0
var _now := []  # one-shot particles and parts that go off with the blast
var _late := []  # the same for the "Late*" stage
var _streams := []  # lingering fire (emitters that are not one-shot)
var _late_streams := []
var _seeded := []  # emitters whose shader has a per-shot random seed
var _late_lingers := false  # the "Late*" stage has lingering fire too
var _lingers := false  # stays on screen until burn_time / stop(): emitters that are not one-shot, parts with hold < 0
var _armed := false  # repeat mode: counting to the next blast
var _light: Light3D
var _light_tween: Tween
var _speed_base := {}
var _linger := 0.0  # seconds from the blast until the last one-shot is gone
var _late_end := 0.0
var _id := 0
var _since := 0.0


func _ready() -> void:
    if not _begin():
        return
    _scan()
    _look_ready()
    _idle()
    _finish_ready()


func _process(delta: float) -> void:
    if mode != "repeat" or not _armed or (Engine.is_editor_hint() and _preview == null):
        return
    _since += delta
    if _since >= interval:
        play()


# ---- API

## Goes off in place.
func play() -> void:
    _id += 1
    var id := _id
    active = true
    _armed = true
    _since = 0.0
    _apply_amount()
    var k := 1.0 / speed
    for p in _seeded:
        p.set_instance_shader_parameter("shot_seed", randf())
    for c in _now:
        _start(c, float(c.get_meta("delay", 0.0)) * k, id)
    for p in _streams:
        _start(p, float(p.get_meta("delay", 0.0)) * k, id)
    _pulse(light_energy * light_scale * intensity)
    exploded.emit(shake)
    if not _late.is_empty() or not _late_streams.is_empty():
        get_tree().create_timer(late_delay * k).timeout.connect(_play_late.bind(id))
    if _lingers and burn_time >= 0.0:
        get_tree().create_timer(burn_time * k).timeout.connect(_stop_burning.bind(id, false))
        if _late_lingers:
            get_tree().create_timer((late_delay + burn_time) * k).timeout.connect(_stop_burning.bind(id, true))
    elif not _lingers:
        get_tree().create_timer((maxf(_linger, late_delay + _late_end) + 0.3) * k).timeout.connect(_done.bind(id))


## Lingering fire dies down and the parts close; `finished` fires when everything is gone.
func stop() -> void:
    _armed = false
    if not active:
        return
    _id += 1
    var id := _id
    active = false
    _set_streams(false)
    for c in _now + _late:
        if c.has_method("end"):
            c.call("end")
    if _light_tween:
        _light_tween.kill()
    if _light:
        _light.light_energy = 0.0
    get_tree().create_timer((maxf(_linger, late_delay + _late_end) + 0.3) / speed).timeout.connect(_done.bind(id))


## Stops, then goes off again.
func restart() -> void:
    stop()
    play()


## Places the explosion on a surface (`normal` points away from it) and plays it.
func play_at(point: Vector3, normal := Vector3.UP) -> void:
    var up := normal.normalized() if normal.length_squared() > 0.0001 else Vector3.UP
    var ref := Vector3.FORWARD if absf(up.dot(Vector3.FORWARD)) < 0.99 else Vector3.RIGHT
    var x := ref.cross(up).normalized()
    global_transform = Transform3D(Basis(x, up, x.cross(up)) * Basis.from_scale(global_basis.get_scale()), point)
    play()


## Plays at a point, facing `dir` (a zero `dir` keeps the facing).
func cast_at(point: Vector3, dir := Vector3.ZERO) -> void:
    if dir.length_squared() > 0.0001:
        var d := dir.normalized()
        var up := Vector3.UP if absf(d.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
        global_transform = Transform3D(Basis.looking_at(d, up) * Basis.from_scale(global_basis.get_scale()), point)
    else:
        global_position = point
    play()


## Plays at `from` with forward (-Z) pointing at `to`.
func cast_between(from: Vector3, to: Vector3) -> void:
    cast_at(from, to - from)


## Scales the number of particles of every emitter (0..1).
func set_intensity(v: float) -> void:
    intensity = clampf(v, 0.0, 1.0)
    if _live():
        _apply_amount()


## Particle scale of this explosion.
func set_quality(q: float) -> void:
    quality = clampf(q, 0.05, 1.0)
    _apply_amount()


## Recolors the fire.
func set_palette(palette_name: String) -> void:
    palette = palette_name
    if _live():
        QZExplosionPalette.apply(self, palette_name if palette_name != "" else "orange")


## Seconds the lingering fire burns (-1 = until stop()).
func set_burn_time(v: float) -> void:
    burn_time = v
    if Engine.is_editor_hint() and _preview != null and is_node_ready() and preview_in_editor:
        _editor_replay()


## once or repeat.
func set_mode(v: String) -> void:
    mode = v
    notify_property_list_changed()  # `interval` only shows in repeat mode


## Speed of everything (0.1..3, 1 = normal).
func set_speed(v: float) -> void:
    speed = clampf(v, 0.1, 3.0)
    if _live():
        _apply_speed()


## Multiplies the flash of the light (0 = no light).
func set_light_scale(v: float) -> void:
    light_scale = clampf(v, 0.0, 2.0)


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
        var late := String(c.name).begins_with("Late")
        if c is GPUParticles3D:
            var gp := c as GPUParticles3D
            var d := float(gp.get_meta("delay", 0.0))
            var life := gp.lifetime + d
            if late:
                _late_end = maxf(_late_end, life)
            else:
                _linger = maxf(_linger, life)
            if not gp.one_shot:
                (_late_streams if late else _streams).append(gp)
                _lingers = true
                _late_lingers = _late_lingers or late
            else:
                (_late if late else _now).append(gp)
            var mat := gp.draw_pass_1.surface_get_material(0) if gp.draw_pass_1 != null else null
            if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null and (mat as ShaderMaterial).shader.code.contains("shot_seed"):
                _seeded.append(gp)
        elif c.has_method("begin") and c.has_method("part_time"):
            var t := float(c.call("part_time", 0.0))
            if float(c.get("hold")) < 0.0:
                _lingers = true
                _late_lingers = _late_lingers or late
            if late:
                _late_end = maxf(_late_end, t)
                _late.append(c)
            else:
                _linger = maxf(_linger, t)
                _now.append(c)
        elif c is Light3D and _light == null:
            _light = c


# Starts a child now, or after `delay` seconds.
func _start(c: Node, delay: float, id: int) -> void:
    if delay > 0.0:
        get_tree().create_timer(delay).timeout.connect(_start.bind(c, 0.0, id))
        return
    if id != _id or not is_instance_valid(c) or not is_inside_tree():
        return
    if c is GPUParticles3D:
        (c as GPUParticles3D).restart()
        if not (c as GPUParticles3D).one_shot:
            (c as GPUParticles3D).emitting = true
    else:
        c.call("begin", 0.0)


func _play_late(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    for p in _seeded:
        if String(p.name).begins_with("Late"):
            p.set_instance_shader_parameter("shot_seed", randf())
    var k := 1.0 / speed
    for c in _late + _late_streams:
        _start(c, float(c.get_meta("delay", 0.0)) * k, id)
    if late_light > 0.0:
        _pulse(light_energy * light_scale * intensity * late_light)
    exploded.emit(shake * 0.7)


# Ends the lingering fire; `finished` follows the last particle.
func _stop_burning(id: int, late: bool) -> void:
    if id != _id or not is_inside_tree():
        return
    for p in (_late_streams if late else _streams):
        p.emitting = false
    for c in (_late if late else _now):
        if c.has_method("end") and c.get("hold") != null and float(c.get("hold")) < 0.0:
            c.call("end")
    if late or not _late_lingers:
        get_tree().create_timer((maxf(_linger, late_delay + _late_end) + 0.3) / speed).timeout.connect(_done.bind(id))


func _done(id: int) -> void:
    if id != _id or not is_inside_tree():
        return
    active = false
    finished.emit()
    if free_when_done and not Engine.is_editor_hint():
        queue_free()


func _set_streams(on: bool) -> void:
    for p in _streams + _late_streams:
        p.emitting = on


func _pulse(energy: float) -> void:
    if _light == null:
        return
    if _light_tween:
        _light_tween.kill()
    _light.light_energy = energy
    _light_tween = create_tween()
    _light_tween.tween_property(_light, "light_energy", 0.0, light_time).set_ease(Tween.EASE_OUT)


# Look of an explosion that is not playing.
func _idle() -> void:
    _set_streams(false)
    if _light:
        _light.light_energy = 0.0


func _apply_amount() -> void:
    QZExplosionSize.apply(self)
    var r := clampf(intensity * quality, 0.01, 1.0)
    for p in _now + _late + _streams + _late_streams:
        if p is GPUParticles3D and (p as GPUParticles3D).amount > 3:  # single-particle bodies (fireballs, rings) stay whole
            (p as GPUParticles3D).amount_ratio = r


func _apply_speed() -> void:
    for p in _speed_base:
        if is_instance_valid(p):
            p.speed_scale = float(_speed_base[p]) * speed
    for c in _now + _late:
        if c.get("time_scale") != null:
            c.set("time_scale", speed)


# ---- plumbing

# True when the controller may touch its children: in game after _ready, in the editor only while previewing.
func _live() -> bool:
    return is_node_ready() and (not Engine.is_editor_hint() or _preview != null)


# First thing in _ready(). False = an editor instance that stays quiet.
func _begin() -> bool:
    if Engine.is_editor_hint():
        if not QZExplosionPreview.editing(self):
            return false
        _preview = QZExplosionPreview.new(self)
    add_to_group("qz_explosion")
    if not Engine.is_editor_hint():
        quality = QZExplosionQuality.scale
    return true


# Remembers each emitter's speed, applies palette and speed.
func _look_ready() -> void:
    for p in find_children("*", "GPUParticles3D", true, false):
        _speed_base[p] = p.speed_scale
    if custom_palette != null or (palette != "" and palette != "orange"):
        QZExplosionPalette.apply(self, palette)
    _apply_speed()
    QZExplosionGround.apply(self)


# The preview restores originals on save, so reapply the Inspector look.
func _reapply_look() -> void:
    if custom_palette != null or (palette != "" and palette != "orange"):
        QZExplosionPalette.apply(self, palette)
    _apply_speed()
    _apply_amount()
    QZExplosionGround.apply(self)


# Last thing in _ready().
func _finish_ready() -> void:
    if Engine.is_editor_hint():
        finished.connect(_editor_replay_later)
        add_child(QZExplosionGroundBox.new(), false, Node.INTERNAL_MODE_BACK)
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
        QZExplosionGround.apply(self)


# Ground options show only where they do something; the wrap shaders only while a part has none.
func _ground_shown(option: String) -> bool:
    if get_child_count() == 0:
        return true
    if option == "ground_wrap_shaders":
        return ground_mode == 1 and not QZExplosionGround.without_wrap(self).is_empty()
    return not QZExplosionGround.parts(self).is_empty() and (option == "ground_mode" or ground_mode == 1)


func _validate_property(property: Dictionary) -> void:
    if property.name.begins_with("ground_") and not _ground_shown(property.name):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "palette":
        property.hint = PROPERTY_HINT_ENUM
        property.hint_string = ",".join(PackedStringArray(QZExplosionPalette.names()))
    elif property.name == "burn_time" and not _made_of(true):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif (property.name == "late_delay" or property.name == "late_light") and not _made_of(false):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "interval" and mode != "repeat":
        property.usage = PROPERTY_USAGE_NO_EDITOR


# Show only the options this effect uses.
func _made_of(lingering: bool) -> bool:
    if get_child_count() == 0:
        return true
    for c in find_children("*", "", true, false):
        if lingering:
            if c is GPUParticles3D and not (c as GPUParticles3D).one_shot:
                return true
            if c.has_method("begin") and c.get("hold") != null and float(c.get("hold")) < 0.0:
                return true
        elif String(c.name).begins_with("Late"):
            return true
    return false


func _get_configuration_warnings() -> PackedStringArray:
    var w := PackedStringArray()
    if find_children("*", "GPUParticles3D", true, false).is_empty():
        w.append("This explosion has no GPUParticles3D emitters under it: there is nothing to play.")
    if ground_mode == 1:
        var bare := QZExplosionGround.without_wrap(self)
        if not bare.is_empty():
            w.append("No entry in Ground Wrap Shaders for: %s. They stay flat." % ", ".join(bare))
    return w


func _notification(what: int) -> void:
    if _preview == null:
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        _preview_id += 1
        _preview.restore()
        QZExplosionSize.restore(self)
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        _reapply_look()
        if preview_in_editor:
            _editor_replay()
        else:
            _idle()


func _recolor_custom() -> void:
    set_palette(palette)
