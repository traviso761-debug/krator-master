extends Node3D
## Lightwall's open-world city sim (`xanadu/xa_placed_lightwall_sim.gd`) on its canonical laid plan
## (`data/lightwall/town-laid.json`) and bench height grid, with nothing drawn:
## loaded by `tests/sim/adapters/lightwall.gd` for `town_audit --town=lightwall`.
const CityTown := preload("res://xanadu/xa_lightwall_town.gd")
const CitySim := preload("res://xanadu/xa_placed_lightwall_sim.gd")

var sim: Node = null
var town: RefCounted = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var T := CityTown.new()
	if not T.load_data():
		push_error("no Lightwall City data")
		return
	town = T
	var t := Time.get_ticks_msec()
	var a: Array = CitySim.adapt(T.laid, T.height_at)
	var s := CitySim.new()
	s.name = "LightwallCitySim"
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
