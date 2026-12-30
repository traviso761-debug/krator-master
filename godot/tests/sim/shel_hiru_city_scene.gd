extends Node3D
## Shel-Hīru's open-world Lower Lake pueblo-village sim (`xanadu/xa_lower_lake_sim.gd`, `ll.shel-hirw`,
## pop. 700, Kimr-descended glyptodont-herding pueblo on Lake Qiblai) on `data/lower-lake-survey/lower-villages-laid.json`,
## with nothing drawn: loaded by `tests/sim/adapters/shel_hiru.gd` for `town_audit --town=shel_hiru`.
const LlSim := preload("res://xanadu/xa_lower_lake_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var a: Array = LlSim.load_village_from_disk("shel-hirw")
	if a.is_empty():
		return
	var s := LlSim.new()
	s.name = "ShelHiruCitySim"
	s.village_key = "shel-hirw"
	s.trade_kind = "glyptodont"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
