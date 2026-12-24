@tool
class_name QZPortalPart
extends MeshInstance3D
## A visual part of a portal effect that draws itself with a shader: the portal sheet itself (`kind` sheet: a
## flat quad with a tunnel behind it), a circle on the ground (a teleport pad, a summoning circle) or a column
## of light (a beam).

## What the part is. Sheet closes by shrinking, circle and beam dissolve.
@export_enum("sheet", "circle", "beam") var kind := "sheet"
## Seconds the part takes to open.
@export_range(0.02, 10.0, 0.01, "suffix:s") var grow_time := 0.8
## Circle and beam only: seconds the part takes to dither in while it opens.
@export_range(0.0, 5.0, 0.01, "suffix:s") var appear_time := 0.2
## Seconds the part stays open before it closes. -1 keeps it until the effect ends it.
@export_range(-1.0, 60.0, 0.1, "or_greater", "suffix:s") var hold := -1.0
## Seconds the part takes to close.
@export_range(0.02, 10.0, 0.01, "suffix:s") var fade_time := 0.6

## Speed of the effect (set by the controller).
var time_scale := 1.0

var _tween: Tween
var _fade_tween: Tween
var _fade := 0.0
var _progress := 0.0


func _runs() -> bool:
    return QZPortalPreview.child_live(self)


func _ready() -> void:
    if _runs():
        visible = false
        _fade = 0.0 if kind == "sheet" else 1.0  # a hidden circle or beam rests fully dithered away, so opening it is not a jump


## True for a part that stays open until the effect ends it.
func is_sustained() -> bool:
    return hold < 0.0


## Seconds the part is visible (a part that waits to be ended counts its opening and closing).
func part_time(_hold_time: float) -> float:
    return grow_time + maxf(hold, 0.0) + fade_time


func begin(_hold_time: float) -> void:
    if not _runs():
        return
    _kill()
    visible = true
    _set_progress(0.0)
    _set_fade(0.0 if kind == "sheet" else 1.0)
    if kind != "sheet":
        _fade_tween = create_tween().set_speed_scale(time_scale)
        _fade_tween.tween_method(_set_fade, 1.0, 0.0, maxf(appear_time, 0.02))
    _tween = create_tween().set_speed_scale(time_scale)
    _tween.tween_method(_set_progress, 0.0, 1.0, maxf(grow_time, 0.02)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    if hold >= 0.0:
        _tween.tween_interval(hold)
        _close()


## Closes now (a part with a fixed `hold` runs its own time).
func end() -> void:
    if hold >= 0.0 or not visible:
        return
    _kill()
    _tween = create_tween().set_speed_scale(time_scale)
    _close()


# Closes from however open the part is when this step starts.
func _close() -> void:
    var from := [0.0, 0.0]
    _tween.tween_callback(func() -> void:
        from[0] = _fade
        from[1] = _progress)
    if kind == "sheet":
        _tween.tween_method(func(v: float) -> void: _set_progress(lerpf(from[1], 0.0, v)), 0.0, 1.0, maxf(fade_time, 0.02)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    else:
        _tween.tween_method(func(v: float) -> void: _set_fade(lerpf(from[0], 1.0, v)), 0.0, 1.0, maxf(fade_time, 0.02))
    _tween.tween_callback(_hide)


func _kill() -> void:
    for t in [_tween, _fade_tween]:
        if t:
            t.kill()


func _set_progress(v: float) -> void:
    _progress = v
    set_instance_shader_parameter("progress", v)


func _set_fade(v: float) -> void:
    _fade = v
    set_instance_shader_parameter("fade", v)


func _hide() -> void:
    visible = false
    _fade = 0.0 if kind == "sheet" else 1.0
