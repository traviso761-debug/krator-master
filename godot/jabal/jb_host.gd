extends "res://esper/es_host.gd"
## Jabal's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the walled city, its three suburbs and the date
## gardens toward the levee (settlements/jabal/PLAN.md section 7).


func setup(p_scene: Node3D) -> void:
	map_half = 1150.0
	map_centre = Vector2(120.0, 120.0)
	map_title = "JABAL (−1,162 m) · THE TRAIN'S CITY"
	map_centre_label = "the souq"
	map_h_lo = -1180.0
	map_h_span = 50.0
	super.setup(p_scene)
