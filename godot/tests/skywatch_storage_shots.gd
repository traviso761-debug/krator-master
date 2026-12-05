extends SceneTree
## Skywatch's stores and caravans as they hold goods (godot/krator/CARGO.md), for the eye. Windowed, on the GPU lane
## (from the repo root):
##   $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane rtx '--' <godot> --path godot --resolution 1600x900
##       --script res://tests/skywatch_storage_shots.gd '--' --out=<folder>
##   vault     the cliff-foot dock's rice bins and fuel ricks: every container of each bay, open, their goods in them
##   cellar    the optics cellar's strongboxes, one bay opened (selected): its goods in its sections
##   wagons    a caravan standing for the night at its depot: what each wagon carries, a good to a strip of its bed
var sw: Node3D = null
var sim: Node3D = null
var out_dir := ""
var pf := 0
var stage := -1
var wait := 0
var shots: Array = ["vault", "cellar", "wagons"]
var views: Array = []
var suffix := ""


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
	DirAccess.make_dir_recursive_absolute(out_dir)
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _hold_clock() -> void:
	var sm := float(sim.get("sim_minute"))
	var sky: Object = sw.get("sky")
	sky.set("day", floorf(sm / 1440.0))
	sky.set("hour", fposmod(sm, 1440.0) / 60.0)
	sw.set("clock_rate", 0.0)
	sim.set("_last_sky_abs_min", sm)


func _next_view(frames: int) -> bool:
	if views.is_empty():
		return false
	var v: Array = views.pop_front()
	suffix = str(v[0])
	sw.call("_pose_camera_look", v[1] as Vector3, v[2] as Vector3)
	wait = frames
	return true


## the bay whose name has `part`, its index
func _bay(part: String) -> int:
	var st: Array = sim.get("storage_containers")
	for i in range(st.size()):
		if str((st[i] as Dictionary)["name"]).contains(part):
			return i
	return -1


func _physics_process(_dt: float) -> bool:
	pf += 1
	if pf < 8:
		return false
	if sim == null:
		sim = sw.get("sim_layer") as Node3D
		sw.call("clear_selected_target")
		var ui: Object = sw.get("host_ui")
		if ui != null:
			ui.call("set_chrome_visible", false)
		sim.call("jump_to_clock", 45.0, 10.0)
		for i in range(8):
			sim.call("step_minutes", 15.0)
		_hold_clock()
	if wait > 0:
		wait -= 1
		if wait == 0:
			var path := "%s/storage-%s%s.png" % [out_dir, str(shots[stage]), suffix]
			root.get_texture().get_image().save_png(path)
			print("shot ", path)
		return false
	if _next_view(70):
		return false
	sim.call("set_selected_storage", -1)
	stage += 1
	if stage >= shots.size():
		sw.queue_free()
		quit(0)
		return true
	var st: Array = sim.get("storage_containers")
	match str(shots[stage]):
		"vault":
			var bi := _bay("Royal Subsidy Rice Bins")
			var e: Dictionary = st[bi]
			var at: Vector3 = e["pos"]
			sim.call("_sync_all_storage_containers", at, true)
			print("vault: ", e["name"], " ", int(e["bay_count"]), " bins, loads ", sim.call("_bay_loads", e))
			views = [["", at + Vector3(6.5, 3.2, -4.0), at + Vector3(1.6, 0.2, 2.0)],
				["-b", at + Vector3(7.0, 2.6, -12.0), at + Vector3(1.0, 0.4, -6.0)]]
		"cellar":
			var bi2 := _bay("Strongbox")
			if bi2 < 0:
				bi2 = _bay("Chest")
			var e2: Dictionary = st[bi2]
			sim.call("set_selected_storage", bi2)
			var at2: Vector3 = e2["pos"]
			var fwd := Vector3(sin(float((e2["node"] as Node3D).rotation.y)), 0.0, cos(float((e2["node"] as Node3D).rotation.y)))
			print("cellar: ", e2["name"], " ", int(e2["bay_count"]), " boxes, loads ", sim.call("_bay_loads", e2))
			views = [["", at2 + fwd * 4.2 + Vector3(0.0, 2.6, 0.0), at2 + fwd * 0.8 + Vector3(0.0, 0.3, 0.0)]]
		"wagons":
			sim.call("jump_to_clock", 45.0, 12.0)
			for i in range(25):
				sim.call("step_minutes", 15.0)
			_hold_clock()
			var wag: Array = sim.get("_caravan_wagon_nodes")
			var cvs: Array = sim.get("caravans")
			for vi in range(cvs.size()):
				var cv: Dictionary = cvs[vi]
				if str(cv["state"]) != "trading" or vi >= wag.size():
					continue
				var w0: Node3D = (wag[vi] as Array)[0] as Node3D
				if w0 == null or not w0.visible:
					continue
				var p0 := w0.global_position
				var fw := -w0.global_transform.basis.z
				print("wagons: ", cv["id"], " load ", cv.get("load", []))
				views = [["", p0 + fw.cross(Vector3.UP).normalized() * 4.5 + Vector3(0.0, 3.4, 0.0), p0 + Vector3(0.0, 1.0, 0.0)],
					["-b", p0 - fw * 5.0 + Vector3(0.0, 3.6, 0.0), p0 + Vector3(0.0, 1.0, 0.0)]]
				# the whole train: from the side and above its middle
				var wl: Node3D = (wag[vi] as Array)[(wag[vi] as Array).size() - 1] as Node3D
				var mid: Vector3 = (p0 + wl.global_position) * 0.5
				views.append(["-train", mid + fw.cross(Vector3.UP).normalized() * 24.0 + Vector3(0.0, 12.0, 0.0), mid])
				break
			if views.is_empty():
				print("wagons: no caravan standing")
	return false
