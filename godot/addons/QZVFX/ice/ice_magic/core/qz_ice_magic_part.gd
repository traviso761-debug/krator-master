@tool
extends GeometryInstance3D
## A mesh of an ice magic effect. Its shader runs on the instance values `t` (seconds since it started) and
## `t_end` (when it lets go: shatters, melts or pulls in).

## Seconds from the start until it lets go by itself. -1 = it stays until the effect ends it.
@export var release := -1.0
## Seconds it needs after that to be gone.
@export var tail := 1.4

var time_scale := 1.0
## Seconds this part runs behind the effect (set by spells that move their far end).
var late := 0.0

var _t := 0.0
var _end := INF
var _running := false


func _ready() -> void:
    set_process(false)
    if not Engine.is_editor_hint():
        visible = false


func is_sustained() -> bool:
    return release < 0.0


func part_time(_hold_time: float) -> float:
    return maxf(release, 0.0) + tail


func begin(hold_time: float) -> void:
    _t = 0.0
    _end = release if release >= 0.0 else hold_time
    _running = true
    visible = true
    set_process(true)
    _push()


func end() -> void:
    if _running:
        _end = minf(_end, _t - late)


## Stays until end(), whatever Release says (an aimed flight ends it on arrival).
func hold_open() -> void:
    _end = 1.0e9


func _process(delta: float) -> void:
    _t += delta * time_scale
    _push()
    if _t - late > _end + tail:
        _running = false
        visible = false
        set_process(false)


func _push() -> void:
    # straight to the renderer: set on the node, these would be written into the scene when you save it
    RenderingServer.instance_geometry_set_shader_parameter(get_instance(), "t", _t - late)
    RenderingServer.instance_geometry_set_shader_parameter(get_instance(), "t_end", minf(_end, 1.0e9))


# Undo the preview before saving.
func _notification(what: int) -> void:
    if Engine.is_editor_hint() and what == NOTIFICATION_EDITOR_PRE_SAVE:
        _running = false
        set_process(false)
        visible = true

