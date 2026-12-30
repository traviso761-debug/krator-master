extends Node3D
## Shared headless audit scene for Upper Lake settlements (`xanadu/xa_upper_lake_sim.gd`):
## parameterized via `site_kind` ("pher", "lake_town", "south_site", "upper_village") and `site_key`.
const UlSim := preload("res://xanadu/xa_upper_lake_sim.gd")

@export var site_kind := "pher"
@export var site_key := "pher"

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = []
	match site_kind:
		"pher":
			a = UlSim.load_pher_from_disk()
		"lake_town":
			a = UlSim.load_lake_town_from_disk(site_key)
		"south_site":
			a = UlSim.load_south_site_from_disk(site_key, true)
		"upper_village":
			a = UlSim.load_upper_village_from_disk(site_key)
	if a.is_empty():
		return
	var s := UlSim.new()
	s.name = ("UpperLakeAuditSim_" + site_key).validate_node_name()
	s.site_key = site_key
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
