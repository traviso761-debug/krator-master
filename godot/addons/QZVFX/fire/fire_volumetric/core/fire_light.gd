@tool
extends OmniLight3D
## Cheap flicker from a few summed sines.

## Brightness of this light when the fire is at full strength.
@export var base_energy := 2.2
## How much the brightness flickers (0 = steady).
@export var flicker := 0.5

var _phase := randf() * 100.0
var _live := true


func _ready() -> void:
    _live = QZFirePreview.child_live(self)


func _process(_delta: float) -> void:
    if not _live:
        return
    var t := Time.get_ticks_msec() * 0.001 + _phase
    light_energy = base_energy + flicker * (sin(t * 13.0) * 0.5 + sin(t * 7.3 + 1.0) * 0.3 + sin(t * 29.0) * 0.2)
