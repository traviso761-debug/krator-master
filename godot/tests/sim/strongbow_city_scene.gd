extends Node3D
## Strongbow's open-world city sim (`xanadu/xa_placed_strongbow_sim.gd`) on its canonical `sb_town.json`
## full-size `xanadu-scrap` layout, with nothing drawn:
## loaded by `tests/sim/adapters/strongbow.gd` for `town_audit --town=strongbow`.
const CitySim := preload("res://xanadu/xa_placed_strongbow_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = CitySim.adapt_standalone()
	var s := CitySim.new()
	s.name = "StrongbowCitySim"
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
