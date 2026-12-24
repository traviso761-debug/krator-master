@tool
extends MeshInstance3D
## A visual part of an explosion, drawn on a mesh whose shader has the instance values `progress`, `fade`
## and `flash`.

## Shape: Ball (swelling sphere), Ground (flat disc), Column (rising tube).
@export_enum("ball", "ground", "column") var kind: String = "ball"
## Seconds after the blast until the part appears.
@export var delay := 0.0
## Columns only: seconds the column takes to fade in.
@export var appear_time := 0.2
## Seconds to reach full size.
@export var grow_time := 0.4
## Seconds at full size before dissolving. -1 stays until the explosion ends it.
@export var hold := 0.0
## Seconds the part takes to dissolve at the end.
@export var fade_time := 0.5
## Size in meters: the radius of a ball, a ring or a column.
@export var radius := 1.0
## Balls only: meters the part climbs while it grows (the cap of a mushroom cloud rises with its stem).
@export var rise := 0.0
## Flashes the part white-hot on its first frames (fireballs).
@export var pop_flash := false
## Column height. On balls, 0 keeps them round; smaller values flatten them.
@export var height := 0.0
## Speed of the explosion (set by the controller).
var time_scale := 1.0

var _tween: Tween
var _fade_tween: Tween
var _flash_tween: Tween
var _fade := 1.0
var _fade_from := 0.0
var _progress := 0.0
var _y0 := 0.0
var _orig := {}
var _applied := {}


# In the editor a part only runs in the scene being edited; elsewhere it stays as saved.
func _runs() -> bool:
    return QZExplosionPreview.child_live(self)


func _ready() -> void:
    if not _runs():
        return
    _orig = {"visible": visible, "cast_shadow": cast_shadow, "position": position, "scale": scale}
    _layout()


func _layout() -> void:
    visible = false
    cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    _y0 = position.y
    match kind:
        "column":
            scale = Vector3(radius, height, radius)
            position.y = _y0 + height * 0.5
        "ground":
            scale = Vector3(radius, 1.0, radius)
        _:
            scale = Vector3(radius, height if height > 0.0 else radius, radius)
    _applied = {"position": position, "scale": scale}


# Undo the preview before saving.
func _notification(what: int) -> void:
    if not Engine.is_editor_hint() or _orig.is_empty():
        return
    if what == NOTIFICATION_EDITOR_PRE_SAVE:
        _kill()
        for n in ["progress", "fade", "flash"]:
            set_instance_shader_parameter(n, null)
        visible = _orig["visible"]
        cast_shadow = _orig["cast_shadow"]
        if scale == _applied["scale"]:
            scale = _orig["scale"]
        if rise != 0.0:
            position.y = float(_orig["position"].y)
        if position == _applied["position"]:
            position = _orig["position"]
    elif what == NOTIFICATION_EDITOR_POST_SAVE:
        _y0 = position.y
        _layout()


## Seconds from the blast until the part is gone (a part that stays until end() counts its growth only).
func part_time(_warn: float) -> float:
    return delay + grow_time + maxf(hold, 0.0) + fade_time


## Starts the part: waits `delay`, grows, stays `hold` seconds, then dissolves.
func begin(_warn := 0.0) -> void:
    _kill()
    visible = false
    if delay > 0.0:
        _tween = create_tween().set_speed_scale(time_scale)
        _tween.tween_interval(delay)
        _tween.tween_callback(_appear)
    else:
        _appear()


func _appear() -> void:
    visible = true
    _set_progress(0.0)
    if kind == "column":
        _set_fade(1.0)
        _fade_tween = create_tween().set_speed_scale(time_scale)
        _fade_tween.tween_method(_set_fade, 1.0, 0.0, maxf(appear_time, 0.01))
    else:
        _set_fade(0.0)
    _set_flash(1.0 if pop_flash else 0.0)
    _tween = create_tween().set_speed_scale(time_scale)
    _tween.tween_method(_set_progress, 0.0, 1.0, maxf(grow_time, 0.02)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    if pop_flash:
        _flash_tween = create_tween().set_speed_scale(time_scale)
        _flash_tween.tween_method(_set_flash, 1.0, 0.0, 0.12)
    if hold >= 0.0:
        _tween.tween_interval(hold)
        _close()


## Dissolves now (or cancels a part still waiting for its delay).
func end() -> void:
    _kill()
    if not visible:
        return
    _tween = create_tween().set_speed_scale(time_scale)
    _close()


# Dissolve from the current fade (the part may still be fading in).
func _close() -> void:
    _tween.tween_callback(func() -> void: _fade_from = _fade)
    _tween.tween_method(func(v: float) -> void: _set_fade(lerpf(_fade_from, 1.0, v)), 0.0, 1.0, maxf(fade_time, 0.01))
    _tween.tween_callback(_hide)


func _kill() -> void:
    for t in [_tween, _fade_tween, _flash_tween]:
        if t:
            t.kill()


func _set_progress(v: float) -> void:
    _progress = v
    if rise != 0.0:
        position.y = _y0 + rise * v
    set_instance_shader_parameter("progress", v)


func _set_fade(v: float) -> void:
    _fade = v
    set_instance_shader_parameter("fade", v)


func _set_flash(v: float) -> void:
    set_instance_shader_parameter("flash", v)


func _hide() -> void:
    visible = false
