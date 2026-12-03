extends "res://esper/es_host.gd"
## Solta's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the works and the pans. The map is framed on the yard
## and the pans together and paints the pans by their brine (settlements/solta/PLAN.md section 3).


func setup(p_scene: Node3D) -> void:
	map_half = 1250.0
	map_centre = Vector2(-560.0, 860.0)
	map_title = "SOLTA (−1,093 m) · THE SABKHA"
	map_centre_label = "the yard"
	map_h_lo = -1122.0
	map_h_span = 50.0
	super.setup(p_scene)


## the pans: the concentrators by their brine, the canal, the crystallisers white, the causeway
func _paint_site(_laid: Dictionary, fill_obb: Callable, fill_strip: Callable) -> void:
	var gm: Dictionary = (scene.get("ground") as RefCounted).get("meta")
	var pans: Dictionary = gm.get("pans", {})
	if pans.is_empty():
		return
	var col := {1: Color(0.30, 0.42, 0.40), 2: Color(0.36, 0.44, 0.38), 3: Color(0.50, 0.48, 0.38), 4: Color(0.62, 0.46, 0.40), 5: Color(0.70, 0.44, 0.44)}
	for p_v: Variant in (pans["ponds"] as Array):
		var p: Dictionary = p_v
		var c: Color = Color(0.93, 0.90, 0.86) if str(p["role"]) == "crystalliser" else col.get(int(p.get("grade", 1)), Color(0.5, 0.5, 0.5))
		fill_obb.call((float(p["x0"]) + float(p["x1"])) * 0.5, (float(p["z0"]) + float(p["z1"])) * 0.5, (float(p["x1"]) - float(p["x0"])) * 0.5,
			(float(p["z1"]) - float(p["z0"])) * 0.5, 0.0, c)
	var cz: Array = pans["causeway"]
	var fd: Array = pans["field"]
	fill_strip.call(Vector2(float(fd[0]), (float(cz[0]) + float(cz[1])) * 0.5), Vector2(float(fd[2]) + 60.0, (float(cz[0]) + float(cz[1])) * 0.5), 10.0, Color(0.80, 0.70, 0.52))
