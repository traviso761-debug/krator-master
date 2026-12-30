extends Node3D
## Tuatara's open-world Lizardman spiral-town sim (`lizardmen/lz_town_sim.gd`, `szv27b2reu`, pop. 3,000,
## East Coil Volcanic Savanna & Copper Diggings) on `data/lizardmen/east_coil_towns.json`, with nothing drawn:
## loaded by `tests/sim/adapters/tuatara.gd` for `town_audit --town=tuatara`.
const LzSim := preload("res://lizardmen/lz_town_sim.gd")
const TOWNS_PATH := "res://data/lizardmen/east_coil_towns.json"

var sim: Node = null
var setup_ms := 0
var hour0 := 5.0


func _ready() -> void:
	var doc_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(TOWNS_PATH))
	var tdoc: Dictionary = {}
	if doc_v is Dictionary:
		for tv: Variant in ((doc_v as Dictionary).get("towns", []) as Array):
			if str((tv as Dictionary).get("key", "")) == "tuatara":
				tdoc = tv as Dictionary
				break
	if tdoc.is_empty():
		push_error("no Tuatara data in east_coil_towns.json")
		return
	var seat_y := float(tdoc.get("seat_y", 124.5))
	var h_fn := func(x: float, z: float) -> float:
		var r := Vector2(x, z).length()
		return seat_y + sin(x * 0.011) * cos(z * 0.013) * 0.55 * smoothstep(65.0, 412.0, r)
	var t := Time.get_ticks_msec()
	var a: Array = LzSim.adapt_town_doc(tdoc, h_fn)
	var s := LzSim.new()
	s.name = "TuataraCitySim"
	s.town_key = "tuatara"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
