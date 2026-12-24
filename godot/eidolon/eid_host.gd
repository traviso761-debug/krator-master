extends "res://esper/es_host.gd"
## Eidolon's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the walled town round the Citadel and the Godsgate
## faubourg (settlements/eidolon/PLAN.md section 8).


func setup(p_scene: Node3D) -> void:
	map_half = 820.0
	map_centre = Vector2(0.0, 160.0)
	map_title = "EIDOLON (2,119 m) · THE LEGION'S TOWN"
	map_centre_label = "the Citadel"
	map_h_lo = 2085.0
	map_h_span = 50.0
	super.setup(p_scene)
