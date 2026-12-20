@tool
@icon("icons/qz_weapon.svg")
class_name QZWeaponZone
extends Node3D
## A box around the part of a weapon that an effect works on: a blade, an axe head, a staff's crystal. Put it under the weapon (next to the effect, so every
## effect you put on the weapon uses it) or under one effect. Move, rotate and scale it like any node: its scale is its size in meters. Add as many as you need
## (an axe head and a spike). The effect's particles and glow appear inside the boxes. An effect with no zone anywhere covers the whole weapon.
## The effect spreads along the longest side of the box, from the end nearest the weapon's origin (the hilt) to the other end.

## Spreads from the other end of the box.
@export var flip := false


func _ready() -> void:
    if not Engine.is_editor_hint():
        return
    var m := StandardMaterial3D.new()
    m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    m.albedo_color = Color(1.0, 0.6, 0.15, 0.2)
    m.cull_mode = BaseMaterial3D.CULL_DISABLED
    var box := MeshInstance3D.new()  # an internal child: it is never saved
    box.mesh = BoxMesh.new()
    box.material_override = m
    box.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    box.set_meta("qz_shell", true)
    add_child(box, false, Node.INTERNAL_MODE_FRONT)


## The box in the world without its scale, centered on its middle.
func frame() -> Transform3D:
    return Transform3D(global_basis.orthonormalized(), global_position)


## The size of the box in meters.
func size() -> Vector3:
    return global_basis.get_scale().abs()
