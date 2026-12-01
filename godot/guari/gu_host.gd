extends "res://esper/es_host.gd"
## Guari's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the capital's ground. G1 has no town, so the map is
## the ground's relief round the seat and the bofedales along the streams (ground.json's wet field). HUD text only: nothing
## here is drawn in the world (godot/CLAUDE.md: no English in the world).


func setup(p_scene: Node3D) -> void:
	map_half = 2400.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "GUARI (+3,503 m) · THE PUNA OF TIGUANTIN"
	map_centre_label = "the seat"
	map_h_lo = 3440.0
	map_h_span = 120.0
	super.setup(p_scene)


## the bofedales: the wet field, a 40 m cell at a time
func _paint_site(_laid: Dictionary, fill_obb: Callable, _fill_strip: Callable) -> void:
	var g: RefCounted = scene.get("ground")
	var z := map_centre.y - map_half
	while z < map_centre.y + map_half:
		var x := map_centre.x - map_half
		while x < map_centre.x + map_half:
			if float(g.call("wet_at", x + 20.0, z + 20.0)) > 0.45:
				fill_obb.call(x + 20.0, z + 20.0, 20.0, 20.0, 0.0, Color(0.30, 0.46, 0.26))
			x += 40.0
		z += 40.0
