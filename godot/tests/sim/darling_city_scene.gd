extends Node3D
## Darling's open-world & standalone `KTown*` sim (`kyrene_fall/kf_darling_sim.gd`) on its canonical `darling.json`
## + `darling-rooms.json` layout and irrigated End-Cap Hulk crop terraces, with nothing drawn:
## loaded by `tests/sim/adapters/darling.gd` for `town_audit --town=darling`.
const DarlingSim := preload("res://kyrene_fall/kf_darling_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = DarlingSim.adapt_standalone()
	var s := DarlingSim.new()
	s.name = "DarlingCitySim"
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
