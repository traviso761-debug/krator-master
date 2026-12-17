@tool
class_name QZIceColors
extends Resource
## Your own colors: make one in your project and put it in an effect's Custom Palette slot.

@export var highlight := Color(0.92, 0.99, 1.0):
    set(v):
        highlight = v
        emit_changed()
@export var bright := Color(0.62, 0.9, 1.0):
    set(v):
        bright = v
        emit_changed()
@export var main := Color(0.3, 0.65, 0.95):
    set(v):
        main = v
        emit_changed()
@export var shade := Color(0.18, 0.4, 0.75):
    set(v):
        shade = v
        emit_changed()
@export var darkest := Color(0.08, 0.15, 0.4):
    set(v):
        darkest = v
        emit_changed()
@export var light_color := Color(0.5, 0.8, 1.0):
    set(v):
        light_color = v
        emit_changed()


func to_dictionary() -> Dictionary:
    var colors := {"core": highlight, "yellow": bright, "orange": main, "red": shade, "deep": darkest, "light": light_color}
    return colors
