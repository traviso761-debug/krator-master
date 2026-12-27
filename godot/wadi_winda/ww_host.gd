extends "res://esper/es_host.gd"
## W5's host ("Wadi Winda", a working name): Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the village, its gardens
## and the Winda Riba (settlements/wadi-winda/PLAN.md section 4).


func setup(p_scene: Node3D) -> void:
	map_half = 520.0
	map_centre = Vector2(-120.0, 120.0)
	map_title = "WADI WINDA (165 m) · THE WINDA RIBA OASIS"
	map_centre_label = "the well-head"
	map_h_lo = 155.0
	map_h_span = 20.0
	super.setup(p_scene)
