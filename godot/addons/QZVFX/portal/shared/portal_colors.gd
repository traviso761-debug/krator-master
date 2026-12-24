@tool
class_name QZPortalColors
extends Resource
## Your own colors: make one in your project and put it in an effect's Custom Palette slot.

@export var highlight := Color(0.95, 0.97, 1):
    set(v):
        highlight = v
        emit_changed()
@export var bright := Color(0.6, 0.85, 1):
    set(v):
        bright = v
        emit_changed()
@export var main := Color(0.4, 0.45, 1):
    set(v):
        main = v
        emit_changed()
@export var shade := Color(0.15, 0.1, 0.5):
    set(v):
        shade = v
        emit_changed()
@export var darkest := Color(0.07, 0.05, 0.25):
    set(v):
        darkest = v
        emit_changed()
@export var light_color := Color(0.45, 0.55, 1):
    set(v):
        light_color = v
        emit_changed()


func to_dictionary() -> Dictionary:
    var colors := {"core": highlight, "yellow": bright, "orange": main, "red": shade, "deep": darkest, "light": light_color}
    return colors
