extends "res://esper/es_host.gd"
## Upsprings' host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the muster yard, the village on its fan and the
## spring (settlements/upsprings/PLAN.md section 4).


func setup(p_scene: Node3D) -> void:
	map_half = 480.0
	map_centre = Vector2(0.0, 0.0)
	map_title = "UPSPRINGS (1,185 m) · THE MUSTER GROUND"
	map_centre_label = "the yard's gate"
	map_h_lo = 1150.0
	map_h_span = 80.0
	super.setup(p_scene)
