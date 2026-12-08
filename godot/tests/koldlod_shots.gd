extends SceneTree
## Kōlḍ-Lōḍ views (godot/koldlod.gd): each camp wide, the stamp mill and the ore yard, an adit mouth, the drainage adit
## with its stations, the placer sluice on the stream. Not headless (a GPU or llvmpipe under xvfb):
##   godot --path godot --rendering-driver opengl3 -s res://tests/koldlod_shots.gd -- --out=<dir> [--only=<name>[,<name>...]]

## [x, height over the ground, z] for the eye and the target
const VIEWS := [
	{"name": "adit_camp_wide", "eye": [40.0, 42.0, 425.0], "at": [-115.0, 4.0, 545.0]},
	{"name": "mill_camp_wide", "eye": [170.0, 40.0, -560.0], "at": [40.0, 2.0, -420.0]},
	{"name": "stamp_mill", "eye": [62.0, 9.0, -452.0], "at": [86.0, 4.5, -422.0]},
	{"name": "adit_mouth", "eye": [-108.0, 4.0, 562.0], "at": [-119.0, 3.0, 596.0]},
	{"name": "drain_adit_stations", "eye": [64.0, 5.0, 562.0], "at": [48.0, 1.5, 586.0]},
	{"name": "placer_sluice", "eye": [86.0, 9.0, -608.0], "at": [118.0, 0.5, -646.0]},
	# the launder from its intake to the mill's wheel, seen from the stream's east bank
	{"name": "mill_launder", "eye": [150.0, 12.0, -452.0], "at": [98.0, 4.0, -398.0]},
	# the stream close by, below the mill camp's lane: its banks and bed
	{"name": "stream_bank", "eye": [141.0, 3.5, -268.0], "at": [126.0, 0.0, -222.0]},
	# the gold stations in place: the horse whim over the winze, the stamp battery and the arrastra in the ore yard, the
	# rocker and the long tom at the sluice
	{"name": "station_whim_hoist", "eye": [108.0, 4.5, 534.0], "at": [96.0, 2.0, 547.0]},
	{"name": "station_battery_arrastra", "eye": [59.0, 5.0, -463.0], "at": [73.0, 1.5, -487.0]},
	{"name": "station_rocker_long_tom", "eye": [90.0, 3.5, -630.0], "at": [100.0, 0.8, -642.0]},
]
const KlLayout := preload("res://koldlod/kl_layout.gd")

var _out := "user://koldlod_shots"
var _only := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(_out)
	var scene := (load("res://koldlod.tscn") as PackedScene).instantiate() as Node3D
	var jobs: Array = []
	var lay := KlLayout.new()
	lay.build_pads()
	var gy := func(p: Array) -> Array: return [p[0], lay.height(p[0], p[2]) + float(p[1]), p[2]]
	for v: Dictionary in VIEWS:
		if _only != "" and not (str(v["name"]) in _only.split(",")):
			continue
		jobs.append({"eye": gy.call(v["eye"]), "at": gy.call(v["at"]), "out": _out.path_join(str(v["name"]) + ".png"), "hide_ui": true, "wait": 6, "hour": 10.6})
	# the scene's own batch runner (xa_scene_base.gd): it captures each view and quits after the last
	scene.set("_batch_jobs", jobs)
	root.add_child(scene)
