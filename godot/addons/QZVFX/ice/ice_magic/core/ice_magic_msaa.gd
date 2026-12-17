extends Node
## Keeps MSAA on while the showcase is open.

@export_enum("2x:1", "4x:2", "8x:3") var anti_aliasing := 2

var _old := Viewport.MSAA_DISABLED


func _ready() -> void:
    _old = get_viewport().msaa_3d
    get_viewport().msaa_3d = anti_aliasing as Viewport.MSAA


func _exit_tree() -> void:
    get_viewport().msaa_3d = _old
