extends Node3D
## Gihon's open-world city sim (`xanadu/xa_placed_gihon_sim.gd`) on its canonical laid plan
## (`data/lower-lake-survey/gihon-laid.json`) and cut-ground grid, with nothing drawn:
## loaded by `tests/sim/adapters/gihon_city.gd` for `town_audit --town=gihon_city`.
const CityTown := preload("res://xanadu/xa_gihon_town.gd")
const CitySim := preload("res://xanadu/xa_placed_gihon_sim.gd")

var sim: Node = null
var town: RefCounted = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var T := CityTown.new()
	if not T.load_data():
		push_error("no Gihon City data")
		return
	town = T
	var t := Time.get_ticks_msec()
	var a: Array = CitySim.adapt(T.laid, T.height_at)
	var s := CitySim.new()
	s.name = "GihonCitySim"
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
