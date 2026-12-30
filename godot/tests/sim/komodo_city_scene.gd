extends Node3D
## Komodo's open-world Lizardman spiral-town sim (`lizardmen/lz_town_sim.gd`, `spnqhezhiw`, pop. 3,000,
## Cassiterite Tin Placers & Eastern Terminal Sea Shore Weirs) on `data/lizardmen/east_coil_towns.json`,
## loaded by `tests/sim/adapters/komodo.gd` for `town_audit --town=komodo`.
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
			if str((tv as Dictionary).get("key", "")) == "komodo":
				tdoc = tv as Dictionary
				break
	if tdoc.is_empty():
		push_error("no Komodo data in east_coil_towns.json")
		return
	var seat_y := float(tdoc.get("seat_y", 48.8))
	var water_y := float(tdoc.get("water_y", 22.8))
	var shore_z := float(tdoc.get("shore_z", -265.0))
	var h_fn := func(x: float, z: float) -> float:
		var r := Vector2(x, z).length()
		var h := seat_y + sin(x * 0.011) * cos(z * 0.013) * 0.55 * smoothstep(65.0, 395.0, r)
		if z < -175.0:
			h = lerpf(h, water_y + 0.95, smoothstep(0.0, 1.0, clampf((-175.0 - z) / 72.0, 0.0, 1.0)))
		if z < shore_z + 18.0:
			h = lerpf(h, water_y - 4.4, smoothstep(0.0, 1.0, clampf(((shore_z + 18.0) - z) / 56.0, 0.0, 1.0)))
		return h
	var t := Time.get_ticks_msec()
	var a: Array = LzSim.adapt_town_doc(tdoc, h_fn)
	var s := LzSim.new()
	s.name = "KomodoCitySim"
	s.town_key = "komodo"
	s.draw_containers_in_scene = false
	add_child(s)
	s.setup_simulation(a[0], a[1], 30.0, hour0, null)
	setup_ms = Time.get_ticks_msec() - t
	sim = s
