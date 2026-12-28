extends Node3D
## Erehwon City's sim with nothing drawn, on its laid plan and its own ground grid (no open world): the scene the town audit
## and the city's test load (tests/sim/adapters/erehwon_city.gd). In the open world xa_erehwon_city_mount.gd starts the same sim.
const CityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const CitySim := preload("res://xanadu/xa_placed_erehwon_sim.gd")
var sim: Node = null
var town: RefCounted = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var T := CityTown.new()
	if not T.load_data():
		push_error("no Erehwon City data")
		return
	town = T
	var t := Time.get_ticks_msec()
	var a: Array = CitySim.adapt(T.laid, T.height_at)
	var s := CitySim.new()
	s.name = "ErehwonCitySim"
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
