@tool
class_name QZFireColors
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
@export var ember_young := Color(1.0, 0.9, 0.5):
    set(v):
        ember_young = v
        emit_changed()
@export var ember_old := Color(1.0, 0.45, 0.1):
    set(v):
        ember_old = v
        emit_changed()
@export var ember_dying := Color(0.5, 0.12, 0.1, 0.0):
    set(v):
        ember_dying = v
        emit_changed()


func to_dictionary() -> Dictionary:
    var colors := {"core": highlight, "yellow": bright, "orange": main, "red": shade, "deep": darkest, "light": light_color}
    colors["ember"] = [ember_young, ember_old, ember_dying]
    return colors
