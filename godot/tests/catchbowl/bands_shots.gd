extends SceneTree
## Shots of the band living off the land (openworld/catch-bowl/PLAN-BANDS.md, stage B3) on the region host, windowed:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/catchbowl/bands_shots.gd
## BANDS_SHOT: a path stem (required); each view saved as <stem>-<name>.png after 220 frames. The first band on its summer
## pasture: the well with the donkeys at it, the water file on its way, a child gathering fuel, the herd at the grazing
## front late in the stay, the camp at midday.
const WARM := 220

var scene: Node3D = null
var B: Node3D = null
var views: Array = []
var vi := -1
var vf := 0
var frame := 0


func _initialize() -> void:
	if DisplayServer.get_name() == "headless" or OS.get_environment("BANDS_SHOT") == "":
		print("FAIL  bands_shots.gd runs windowed, with BANDS_SHOT set")
		quit(1)
		return
	scene = (load("res://catch_bowl.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _start() -> void:
	B = scene.get("bands")
	var ui: Node = scene.get("ui")
	if ui != null and ui.has_method("set_chrome_visible"):
		ui.call("set_chrome_visible", false)
	var b: Dictionary = (B.get("bands") as Array)[0]
	var L: Node3D = B.get("living")
	var c: Dictionary = (b["camps"] as Dictionary)["summer.base"]
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var d0 := 30.0 * 1440.0
	var wp: Vector2 = L.call("water_point", b, c)
	var leg: float = hc.distance_to(wp) / 72.0
	var t_fill := d0 + 360.0 + leg + 4.0
	var t_way := d0 + 360.0 + leg * 0.5
	var st: Dictionary = L.call("water_state", b, c, fposmod(t_way, 1440.0))
	var mid: Vector2 = (L.call("water_place", b, c, st, 2) as Dictionary)["pos"]
	var side := (wp - hc).normalized().orthogonal()
	var t_fuel := d0 + 15.5 * 60.0
	var fw: Array = L.call("fuel_walkers", b, c, fposmod(t_fuel, 1440.0), int(t_fuel / 1440.0))
	var child: Vector2 = (fw[0] as Dictionary)["pos"]
	for f_v: Variant in fw:
		if str((f_v as Dictionary).get("clip", "")) == "pick_up":
			child = (f_v as Dictionary)["pos"]
	var t_late := 54.0 * 1440.0 + 12.5 * 60.0
	var herd: Vector2 = B.call("herd_centre", b, B.call("op_at", b, t_late))
	views = [
		{"name": "well", "t": t_fill, "at": wp, "eye": wp + (hc - wp).normalized() * 13.0 + side * 6.0, "agl": 2.0},
		{"name": "water-file", "t": t_way, "at": mid, "eye": mid + side * 11.0 + (wp - hc).normalized() * 5.0, "agl": 1.7},
		{"name": "fuel", "t": t_fuel, "at": child, "eye": child + Vector2(6.0, 4.5), "agl": 1.5},
		{"name": "grazing-front", "t": t_late, "at": herd, "eye": herd + (hc - herd).normalized() * 75.0, "agl": 9.0},
		{"name": "camp-midday", "t": d0 + 12.5 * 60.0, "at": hc, "eye": hc + Vector2(34.0, 26.0), "agl": 7.0},
	]
	_next()


func _next() -> void:
	vi += 1
	vf = 0
	if vi >= views.size():
		return
	var v: Dictionary = views[vi]
	var t: float = float(v["t"])
	B.set("forced_minute", t)
	scene.set("minute", fposmod(t, 1440.0))
	var eye: Vector2 = v["eye"]
	var d: Vector2 = (v["at"] as Vector2) - eye
	var agl: float = float(v["agl"])
	scene.call("_apply_batch_item", {"x": eye.x, "y": 0.0, "z": eye.y, "agl": agl, "yaw": rad_to_deg(atan2(d.x, -d.y)),
		"pitch": -rad_to_deg(atan2(agl - 1.0, d.length())), "out": ""})
	B.call("refresh")
	(B.get("living") as Node).call("update_grass", t, (scene.get("cam") as Camera3D).global_position)


func _process(_dt: float) -> bool:
	if scene == null:
		return false
	if vi < 0:
		frame += 1
		if frame == 6:
			_start()
		return false
	if vi >= views.size():
		quit(0)
		return true
	vf += 1
	if vf == WARM:
		var path := "%s-%s.png" % [OS.get_environment("BANDS_SHOT"), str((views[vi] as Dictionary)["name"])]
		root.get_texture().get_image().save_png(path)
		print("saved ", path)
		_next()
	return false
