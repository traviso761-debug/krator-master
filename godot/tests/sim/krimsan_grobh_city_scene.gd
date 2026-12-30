extends Node3D
## Krimsan-Grōbh's open-world Lower Lake lacquer-center sim (`xanadu/xa_lower_lake_sim.gd`, `ll.timbar`,
## pop. 2,200, Public Lacquer-Panel Park & West Lacquerers' Yard) on `data/lower-lake-survey/lower-villages-laid.json`,
## with nothing drawn: loaded by `tests/sim/adapters/krimsan_grobh.gd` for `town_audit --town=krimsan_grobh`.
const LlSim := preload("res://xanadu/xa_lower_lake_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = LlSim.load_village_from_disk("timbar")
	if a.is_empty():
		return
	var s := LlSim.new()
	s.name = "KrimsanGrobhCitySim"
	s.village_key = "timbar"
	s.trade_kind = "lacquer"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
