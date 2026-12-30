extends Node3D
## Shāh-Isṭabal's open-world Lower Lake town sim (`xanadu/xa_lower_lake_sim.gd`, `ll.shahi-istabal`,
## pop. 2,000, mixed Xanadu / Bowl & Free Dasri royal horse & herds town) on `data/lower-lake-survey/lower-villages-laid.json`,
## with nothing drawn: loaded by `tests/sim/adapters/shah_istabal.gd` for `town_audit --town=shah_istabal`.
const LlSim := preload("res://xanadu/xa_lower_lake_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = LlSim.load_village_from_disk("shahi-istabal")
	if a.is_empty():
		return
	var s := LlSim.new()
	s.name = "ShahIstabalCitySim"
	s.village_key = "shahi-istabal"
	s.trade_kind = "stud"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
