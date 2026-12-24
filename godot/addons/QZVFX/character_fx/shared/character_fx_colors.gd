@tool
class_name QZCharacterFXColors
extends Resource
## Your own colors: make one in your project and put it in an effect's Custom Palette slot.

@export var highlight := Color(1, 1, 1):
    set(v):
        highlight = v
        emit_changed()
@export var bright := Color(0.96, 0.97, 1):
    set(v):
        bright = v
        emit_changed()
@export var main := Color(0.82, 0.86, 0.95):
    set(v):
        main = v
        emit_changed()
@export var shade := Color(0.55, 0.6, 0.72):
    set(v):
        shade = v
        emit_changed()
@export var darkest := Color(0.2, 0.23, 0.32):
    set(v):
        darkest = v
        emit_changed()
@export var light_color := Color(0.92, 0.95, 1):
    set(v):
        light_color = v
        emit_changed()


func to_dictionary() -> Dictionary:
    var colors := {"core": highlight, "yellow": bright, "orange": main, "red": shade, "deep": darkest, "light": light_color}
    return colors
