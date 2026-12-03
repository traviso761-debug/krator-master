extends "res://esper/es_host.gd"
## Mantis's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the town and its lake. The map is framed on the
## wall's egg and the strand, and paints the lake west of the shore (settlements/mantis/PLAN.md section 3).


func setup(p_scene: Node3D) -> void:
	map_half = 900.0
	map_centre = Vector2(40.0, 110.0)
	map_title = "MANTIS (−1,035 m) · THE FRESH LAKE"
	map_centre_label = "the souq"
	map_h_lo = -1075.0
	map_h_span = 95.0
	super.setup(p_scene)


## the lake: the water west of the shore, row by row (the ground's own level set, ground.json lake.level_m)
func _paint_site(_laid: Dictionary, _fill_obb: Callable, fill_strip: Callable) -> void:
	var g: RefCounted = scene.get("ground")
	var gm: Dictionary = g.get("meta")
	var lk: Dictionary = gm.get("lake", {})
	if lk.is_empty():
		return
	var lvl: float = float(lk["level_m"])
	var z := map_centre.y - map_half
	while z < map_centre.y + map_half:
		var x := map_centre.x - map_half
		var x_end := x
		while x_end < map_centre.x + map_half and float(g.call("height_at", x_end, z + 6.0)) < lvl:
			x_end += 12.0
		if x_end > x:
			fill_strip.call(Vector2(x, z + 6.0), Vector2(x_end, z + 6.0), 12.0, Color(0.16, 0.34, 0.42))
		z += 12.0
