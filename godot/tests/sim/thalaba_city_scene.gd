extends Node3D
## Thalaba & Dalab Trade Mission Bio-Hub open-world sim (`xanadu/xa_placed_thalaba_sim.gd`, `shvo49k0y2`,
## pop. 2,424, Spring-Line Market Town, Salphar Sulfur Kilns, Rare Devisers' Hall & 8-Zone Dalab Bio-Hub)
## on `data/thalaba/town-laid.json` + `town-ground.bin`, with nothing drawn: loaded by `tests/sim/adapters/thalaba.gd`
## for `town_audit --town=thalaba`.
const XaThalabaTown := preload("res://xanadu/xa_thalaba_town.gd")
const TbSim := preload("res://xanadu/xa_placed_thalaba_sim.gd")

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var t := Time.get_ticks_msec()
	var town := XaThalabaTown.new()
	if not town.load_data():
		push_error("thalaba_city_scene: failed to load res://data/thalaba/town-laid.json")
		return
	var a: Array = TbSim.adapt(town.laid, Callable(town, "height_at"))
	var s := TbSim.new()
	s.name = "ThalabaDalabCitySim"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
