extends "res://esper/es_sim_layer.gd"
## Mount Esper's sim in the open world: Esper's own (esper/es_sim_layer.gd), with the band's raiding camp at Bani Qaht's pin
## instead of a point 1.1 km out, so the region holds one Bani Qaht. Raids are rolled, not fought live: the fight's bodies
## stand in the world's frame (esper/es_fight.gd), which is the town's only in the town's own scene.

var camp_at := Vector2.INF       # Bani Qaht in the town's frame


func _setup_band() -> void:
	super._setup_band()
	live_fights = false
	if camp_at != Vector2.INF and not band.is_empty():
		raid_camp = camp_at
