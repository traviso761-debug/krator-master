extends "res://tests/esper_fight_end_test.gd"
## How a Censorate landing fought for real ends at Bè-tõ-pò (battered_port/bp_sim_layer.gd, bp_fight.gd), headless:
##   <godot> --headless --path godot --script res://tests/battered_port_fight_end_test.gd
## Esper's test on this town (esper_fight_end_test.gd): a fight that outlasts the landing's planned end and all-clear, here
## until the boarders are beaten, and one given up halfway.


func _init() -> void:
	town = "battered_port"
	cit = "bp.cit."
	to_limit = false


## the player behind the line, on the town's side of the manifest shed
func _stand(tp: Vector2) -> Vector2:
	return tp + Vector2(0.0, -30.0)
