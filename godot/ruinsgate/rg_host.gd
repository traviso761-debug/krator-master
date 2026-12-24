extends "res://esper/es_host.gd"
## Ruinsgate's host: Esper's (Skywatch's KratorHostUI, esper/es_host.gd) over the bench, the severed arcology, the divers'
## camps and the cisterns (settlements/ruinsgate/PLAN.md section 5).


func setup(p_scene: Node3D) -> void:
	map_half = 520.0
	map_centre = Vector2(80.0, 60.0)
	map_title = "RUINSGATE (1,711 m) · THE SEVERED ARCOLOGY"
	map_centre_label = "the blown core"
	map_h_lo = 1680.0
	map_h_span = 120.0
	super.setup(p_scene)
