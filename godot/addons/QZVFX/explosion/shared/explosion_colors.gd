@tool
class_name QZExplosionColors
extends Resource
## Your own colors: make one in your project and put it in an effect's Custom Palette slot.

@export var highlight := Color(1.0, 0.96, 0.72):
    set(v):
        highlight = v
        emit_changed()
@export var bright := Color(1.0, 0.82, 0.25):
    set(v):
        bright = v
        emit_changed()
@export var main := Color(1.0, 0.54, 0.12):
    set(v):
        main = v
        emit_changed()
@export var shade := Color(0.88, 0.23, 0.12):
    set(v):
        shade = v
        emit_changed()
@export var darkest := Color(0.54, 0.11, 0.15):
    set(v):
        darkest = v
        emit_changed()
@export var light_color := Color(1.0, 0.55, 0.2):
    set(v):
        light_color = v
        emit_changed()


func to_dictionary() -> Dictionary:
    var colors := {"core": highlight, "yellow": bright, "orange": main, "red": shade, "deep": darkest, "light": light_color}
    return colors
