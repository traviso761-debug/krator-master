extends Node3D
## Guari's open-world capital sim (`guari/gu_sim.gd`, Capital of the Principality of Tiguantin, +3,503.4 m,
## pop. 8,516) on `data/guari/guari-laid.json` and `EsperGround` (`data/guari/`), with nothing drawn:
## loaded by `tests/sim/adapters/guari.gd` for `town_audit --town=guari`.
const EsperGround := preload("res://esper/es_ground.gd")
const GuariSim := preload("res://guari/gu_sim.gd")
const LAID_PATH := "res://data/guari/guari-laid.json"

var sim: Node = null
var ground: RefCounted = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var doc_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc_v is Dictionary):
		push_error("no Guari laid data at " + LAID_PATH)
		return
	var g := EsperGround.new()
	g.data_dir = "res://data/guari/"
	var h_fn := func(_x: float, _z: float) -> float: return 3503.4
	if g.load_data():
		ground = g
		h_fn = func(x: float, z: float) -> float: return float(g.height_at(x, z))
	var t := Time.get_ticks_msec()
	var a: Array = GuariSim.adapt(doc_v as Dictionary, h_fn)
	var s := GuariSim.new()
	s.name = "GuariCitySim"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
