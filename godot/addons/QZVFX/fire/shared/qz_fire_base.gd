@tool
@icon("icons/qz_fire.svg")
class_name QZFireBase
extends Node3D
## Base of every fire controller: QZFire (particles), QZSpriteFire (sprites) and their Jet / Projectile /
## Shield subclasses.

signal finished
## The second stage (the "Late*" parts) has started.
signal triggered

@export_group("Playback")
## Starts burning by itself as soon as the scene starts. Turn it off to start the fire from code with play().
@export var autoplay := true
## Seconds the fire burns. -1 = until stop() (sprite fires: 0 = one shot).
@export var duration := -1.0
## Speed of all the flames and sparks: 1 is normal, 2 is twice as fast, 0.5 is slow motion.
@export_range(0.1, 3.0, 0.05) var speed := 1.0:
    set = set_speed
## A node the fire follows every frame. Empty = stays put.
@export var follow: Node3D
## Frees the fire once it has finished.
@export var free_when_done := false
## Seconds until the second stage (the Late parts) starts. Below 0 = only when code calls trigger().
@export var trigger_delay := -1.0
## play_at() lays the fire flat on the surface it is given. Off keeps it upright.
@export var align_to_normal := false

@export_group("Duty cycle")
## Steady, Pulse (On Time / Off Time) or Grow (swells the light, not the flames).
@export_enum("steady", "pulse", "grow") var mode := "steady":
    set = set_mode
## Seconds the fire burns in each cycle. Only shown when Mode is not Steady.
@export_range(0.05, 30.0, 0.05, "or_greater", "suffix:s") var on_time := 1.4
## Seconds the fire rests between two burns. Only shown when Mode is not Steady.
@export_range(0.05, 30.0, 0.05, "or_greater", "suffix:s") var off_time := 2.6

@export_group("Look")
## Flame color. Smoke stays gray.
@export var palette := "orange":
    set = set_palette
## Your own colors (QZFireColors), used instead of Palette when set.
@export var custom_palette: QZFireColors:
    set(v):
        custom_palette = v
        if v != null and not v.changed.is_connected(_recolor_custom):
            v.changed.connect(_recolor_custom)
        _recolor_custom()
## Fire size: particle amount and light brightness (0 to 1).
@export_range(0.0, 1.0, 0.01) var intensity := 1.0:
    set = set_intensity
## Multiplies the brightness of the fire's light: 1 is as designed, 0 turns the light off.
@export_range(0.0, 2.0, 0.05) var light_scale := 1.0:
    set = set_light_scale

@export_group("Light")
## Seconds the light takes to come up and go out.
@export var light_fade := 0.3
@export_subgroup("Grow mode (light only)")
## Seconds the light takes to grow from nothing to full. Only used in Grow mode.
@export var grow_time := 2.5
## Seconds the light takes to die down after burning, before the fire rests. Only used in Grow mode.
@export var fade_time := 1.0
## Start again after resting. Off = light up once and burn until stop(). Only used in Grow mode.
@export var repeat := true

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
@export_range(0.05, 10.0, 0.05, "or_greater", "suffix:m") var ground_box_top := 0.5:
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
@export_range(0.0, 90.0, 1.0, "suffix:°") var ground_max_slope := 50.0:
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
## Starts the fire now, in the editor.
@export_tool_button("Play", "Play") var _btn_play := _tool_play
## Stops the fire: it dies down and `finished` follows.
@export_tool_button("Stop", "Stop") var _btn_stop := stop
## Stops the fire and starts it again from the beginning.
@export_tool_button("Restart", "Reload") var _btn_restart := restart
## Fires the flare: a burst of extra flames and a surge of light. Only shown on fires that have a flare.
@export_tool_button("Pop (flare)", "Node") var _btn_pop := pop

var active := false
## Particle scale of this fire (see QZFireQuality).
var quality := 1.0
## True if the fire has Pop* emitters or parts.
var has_pop := false

var _preview: QZFirePreview
var _preview_id := 0
var _speed_base := {}
var _lights: Array[Light3D] = []
var _base_energy := {}
var _base_flicker := {}
var _factor := 0.0  # how far the light has come up, 0 to 1
var _factor_tween: Tween
var _light_k := 1.0  # share of the designed light the lights hold now
var _flare := 0.0
var _t := 0.0  # seconds since the fire started


# ---- API (the styles implement what they can)

## Burns in place.
func play() -> void:
    pass


## Dies down; `finished` fires when everything is gone.
func stop() -> void:
    pass


## Stops, then plays.
func restart() -> void:
    stop()
    play()


## A flare.
func pop() -> void:
    pass


## Pulse on for `on` seconds, off for `off`, repeating. set_cycle(0) = constant.
func set_cycle(_on: float, _off := 0.0) -> void:
    pass


## Starts the second stage (the "Late*" parts) now.
func trigger() -> void:
    pass


## Plays at a point facing `dir` (only the horizontal direction counts; zero keeps the facing).
func cast_at(point: Vector3, dir := Vector3.ZERO) -> void:
    follow = null
    global_position = point
    _face(dir)
    play()


## With `align_to_normal` the up axis follows the surface normal.
func play_at(point: Vector3, normal := Vector3.UP) -> void:
    follow = null
    global_position = point
    if align_to_normal and normal.length_squared() > 0.0001:
        var up := normal.normalized()
        var ref := Vector3.RIGHT if absf(up.dot(Vector3.RIGHT)) < 0.9 else Vector3.FORWARD
        var x := up.cross(ref).normalized()
        global_basis = Basis(x, up, x.cross(up).normalized()) * Basis.from_scale(global_basis.get_scale())
        rotate_object_local(Vector3.UP, randf() * TAU)
    play()


func cast_between(from: Vector3, to: Vector3) -> void:
    cast_at(from, to - from)


func set_intensity(v: float) -> void:
    intensity = clampf(v, 0.0, 1.0)
    if _live():
        _apply_amount()
        _apply_light()


## Particle scale of this fire.
func set_quality(q: float) -> void:
    quality = clampf(q, 0.05, 1.0)
    _apply_amount()


## Recolors the fire.
func set_palette(palette_name: String) -> void:
    palette = palette_name
    if _live():
        QZFirePalette.apply(self, palette_name if palette_name != "" else "orange")


func set_speed(v: float) -> void:
    speed = clampf(v, 0.1, 3.0)
    if _live():
        _apply_speed()


func set_light_scale(v: float) -> void:
    light_scale = clampf(v, 0.0, 2.0)
    if _live():
        _apply_light()


func set_preview_in_editor(on: bool) -> void:
    preview_in_editor = on
    if Engine.is_editor_hint() and _preview != null:
        if on:
            _editor_replay()
        else:
            _preview_id += 1
            stop()
            _idle()


# ---- filled in by the styles

## Look of a fire that is not playing.
func _idle() -> void:
    pass


## Applies intensity and quality to the emitters.
func _apply_amount() -> void:
    pass


# ---- light


# Remembers each light as designed, then turns it off until the fire plays.
func _read_lights() -> void:
    for l in _lights:
        _base_energy[l] = float(l.get("base_energy")) if l.get("base_energy") != null else l.light_energy
        _base_flicker[l] = float(l.get("flicker")) if l.get("flicker") != null else 0.0
    _set_light(0.0)


# Applies intensity and light_scale to the light.
func _apply_light() -> void:
    if active and not _cycled_light():
        _set_light(_factor)


# True when the cycle sets the light every frame; otherwise it only fades in and out with the fire.
func _cycled_light() -> bool:
    return mode == "grow"


func _tick_light(delta: float) -> void:
    if _cycled_light():
        _set_light(_cycle_level() * _factor)
    elif _flare > 0.0:
        _flare = maxf(_flare - delta * 3.0, 0.0)
        _set_light(_factor + _flare)


# Length of one pulse or grow cycle.
func _period() -> float:
    var swell := grow_time + fade_time if mode == "grow" else 0.0
    return swell + on_time + off_time


# How far up the cycle is now, 0 to 1.
func _cycle_level() -> float:
    if mode == "grow" and not repeat:
        return clampf(_t / maxf(grow_time, 0.01), 0.0, 1.0)
    var rise := grow_time if mode == "grow" else 0.0
    var fall := fade_time if mode == "grow" else 0.0
    var t := fmod(_t, _period())
    if t < rise:
        return t / rise
    if t < rise + on_time:
        return 1.0
    if t < rise + on_time + fall:
        return 1.0 - (t - rise - on_time) / fall
    return 0.0


# True on the frame a new cycle begins.
func _new_cycle(delta: float) -> bool:
    if mode == "steady" or (mode == "grow" and not repeat):
        return false
    return fmod(_t - delta, _period()) > fmod(_t, _period())


func _fade_light(target: float) -> void:
    if _factor_tween:
        _factor_tween.kill()
    _factor_tween = create_tween()
    _factor_tween.tween_method(_set_factor, _factor, target, maxf(light_fade, 0.01))


func _set_factor(v: float) -> void:
    _factor = v
    if not active or not _cycled_light():
        _set_light(v)


func _set_light(f: float) -> void:
    if _preview != null:
        _keep_light_edits()
    _light_k = f * intensity * light_scale
    for l in _lights:
        l.set("base_energy", float(_base_energy[l]) * _light_k)
        l.set("flicker", float(_base_flicker[l]) * _light_k)
        if l.get("base_energy") == null:
            l.light_energy = float(_base_energy[l]) * _light_k


# A brightness or flicker changed on a light while the editor preview runs is kept and saved.
func _keep_light_edits() -> void:
    for l in _lights:
        for pair in [["base_energy", _base_energy], ["flicker", _base_flicker]]:
            var now = l.get(pair[0])
            if now != null and not is_equal_approx(now, float(pair[1][l]) * _light_k):
                pair[1][l] = now
                _preview.keep(l, pair[0], now)


# ---- plumbing

# True when the controller may touch its children: in game after _ready, in the editor only while previewing.
func _live() -> bool:
    return is_node_ready() and (not Engine.is_editor_hint() or _preview != null)


# First thing in _ready(). False = an editor instance that stays quiet.
func _begin() -> bool:
    if Engine.is_editor_hint():
        if not QZFirePreview.editing(self):
            return false
        _preview = QZFirePreview.new(self)
    add_to_group("qz_fire")
    if not Engine.is_editor_hint():
        quality = QZFireQuality.scale
    return true


# Remembers each emitter's speed, applies palette and speed.
func _look_ready() -> void:
    for p in find_children("*", "GPUParticles3D", true, false):
        _speed_base[p] = p.speed_scale
    if custom_palette != null or (palette != "" and palette != "orange"):
        QZFirePalette.apply(self, palette)
    _apply_speed()
    QZFireGround.apply(self)


# The preview restores originals on save, so reapply the Inspector look.
func _reapply_look() -> void:
    if custom_palette != null or (palette != "" and palette != "orange"):
        QZFirePalette.apply(self, palette)
    _apply_speed()
    _apply_amount()
    QZFireGround.apply(self)


# Last thing in _ready().
func _finish_ready() -> void:
    if Engine.is_editor_hint():
        finished.connect(_editor_replay_later)
        add_child(QZFireGroundBox.new(), false, Node.INTERNAL_MODE_BACK)
        if preview_in_editor:
            _editor_replay()
        else:
            _idle()
    elif autoplay:
        play()


func _apply_speed() -> void:
    for p in _speed_base:
        if is_instance_valid(p):
            p.speed_scale = float(_speed_base[p]) * speed


func _editor_replay() -> void:
    _preview_id += 1
    play()


func _editor_replay_later() -> void:
    var id := _preview_id
    get_tree().create_timer(1.0).timeout.connect(func() -> void:
        if id == _preview_id and is_inside_tree() and preview_in_editor:
            _editor_replay())


func _tool_play() -> void:
    if Engine.is_editor_hint() and _preview == null:
        return
    play()


# Turns the fire's front (-Z) toward `dir`, around Y only.
func _face(dir: Vector3) -> void:
    if Vector2(dir.x, dir.z).length_squared() > 0.0001:
        global_basis = Basis(Vector3.UP, QZFireAim.yaw_between(Vector3.FORWARD, dir)) * Basis.from_scale(global_basis.get_scale())


# A changed Ground option shows at once.
func _ground_changed() -> void:
    if _live():
        QZFireGround.apply(self)


# Ground options show only where they do something; the wrap shaders only while a part has none.
func _ground_shown(option: String) -> bool:
    if get_child_count() == 0:
        return true
    if option == "ground_wrap_shaders":
        return ground_mode == 1 and not QZFireGround.without_wrap(self).is_empty()
    return not QZFireGround.parts(self).is_empty() and (option == "ground_mode" or ground_mode == 1)


func _validate_property(property: Dictionary) -> void:
    if property.name.begins_with("ground_") and not _ground_shown(property.name):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "palette":
        property.hint = PROPERTY_HINT_ENUM
        property.hint_string = ",".join(PackedStringArray(QZFirePalette.names()))
    elif (property.name == "on_time" or property.name == "off_time") and mode == "steady":
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif (property.name == "grow_time" or property.name == "fade_time" or property.name == "repeat") and mode != "grow":
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "trigger_delay" and not _made_of("Late"):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "_btn_pop" and not _made_of("Pop"):
        property.usage = PROPERTY_USAGE_NO_EDITOR
    elif property.name == "light_fade" and not _made_of("", true):
        property.usage = PROPERTY_USAGE_NO_EDITOR


# Show only the options this fire uses.
func _made_of(prefix: String, light := false) -> bool:
    if get_child_count() == 0:
        return true
    for c in find_children("*", "", true, false):
        if light:
            if c is Light3D:
                return true
        elif String(c.name).begins_with(prefix) or (prefix == "Pop" and c.has_method("pulse")):
            return true
    return false


## Steady, pulse or grow.
func set_mode(v: String) -> void:
    mode = v
    notify_property_list_changed()  # the timings and the grow settings only show for the modes that use them


func _get_configuration_warnings() -> PackedStringArray:
    var w := PackedStringArray()
    if find_children("*", "GPUParticles3D", true, false).is_empty():
        w.append("This fire has no GPUParticles3D emitters under it: there is nothing to play.")
    if follow != null and (follow == self or follow.is_ancestor_of(self)):
        w.append("`follow` is this fire or one of its parents: it would follow itself.")
    if ground_mode == 1:
        var bare := QZFireGround.without_wrap(self)
        if not bare.is_empty():
            w.append("No entry in Ground Wrap Shaders for: %s. They stay flat." % ", ".join(bare))
    return w


func _notification(what: int) -> void:
    if _preview == null:
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        _preview_id += 1
        _keep_light_edits()
        _preview.restore()
        QZFireSize.restore(self)
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        _reapply_look()
        if preview_in_editor:
            _editor_replay()
        else:
            _idle()


func _recolor_custom() -> void:
    set_palette(palette)
