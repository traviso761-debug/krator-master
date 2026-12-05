extends SceneTree
## Skywatch's carts and caravans, for the eye. Windowed, on the GPU lane (from the repo root):
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/skywatch_vehicles_shots.gd -- --out=<folder> [--hour=19] [--only=yards|wagons|carts] [--empty]
## The clock is set and held; then: each depot's yard from above (where the carts stand and the caravans park), each
## wagon of each caravan in town from beside it (its cargo on its bed), and the carts that are loaded.
var sw: Node3D = null
var sim: Node3D = null
var out_dir := ""
var hour := 19.0
var only := ""
var empty_too := false     # --empty: frame each kind of cart, loaded or not
var handcart := false      # --handcart: run on until a hand cart is pulled; frame it pulled (beside and from its side), then parked
var pf := 0
var wait := 0
var views: Array = []        # [name, eye, at]
var name_now := ""


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
		elif raw.begins_with("--hour="):
			hour = float(raw.trim_prefix("--hour="))
		elif raw == "--handcart":
			handcart = true
			only = "handcart"
		elif raw == "--empty":
			empty_too = true
		elif raw.begins_with("--only="):
			only = raw.trim_prefix("--only=")
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _hold_clock() -> void:
	var sm := float(sim.get("sim_minute"))
	var sky: Object = sw.get("sky")
	sky.set("day", floorf(sm / 1440.0))
	sky.set("hour", fposmod(sm, 1440.0) / 60.0)
	sw.set("clock_rate", 0.0)
	sim.set("_last_sky_abs_min", sm)


## the day run on a minute at a time until a hand cart is on the move; it is framed held mid-pull (the clock held, so it
## stays "moving"), from beside and square from its side, and again once it has stood still (or, failing that, any parked one)
func _frame_handcart() -> void:
	var carts: Array = sim.get("carts")
	var pulled := -1
	for _m in range(900):
		for ki in range(carts.size()):
			var ct: Dictionary = carts[ki]
			if str(ct.get("proto_key", "")) == "hl_rep_hand_cart" and bool(ct.get("moving", false)):
				pulled = ki
				break
		if pulled >= 0:
			break
		sim.call("step_minutes", 1.0)
	_hold_clock()
	if pulled >= 0:
		var ct2: Dictionary = carts[pulled]
		var cp: Vector3 = ct2["pos"]
		var yw := float(ct2["yaw"])
		views.append(["handcart-pulled", _beside(cp, yw, 3.6, -1.2, 1.6), cp + Vector3(0.0, 0.6, 0.0)])
		views.append(["handcart-pulled-side", _beside(cp, yw, 4.2, 0.4, 0.7), cp + Vector3(0.0, 0.6, 0.0)])
		print("hand cart %d pulled at %s" % [pulled, str(cp)])
	else:
		print("no hand cart moved in 15 hours")
	for ki in range(carts.size()):
		var ct3: Dictionary = carts[ki]
		if str(ct3.get("proto_key", "")) == "hl_rep_hand_cart" and not bool(ct3.get("moving", false)):
			var pp: Vector3 = ct3["pos"]
			views.append(["handcart-parked", _beside(pp, float(ct3["yaw"]), 3.6, -1.2, 1.6), pp + Vector3(0.0, 0.6, 0.0)])
			break


func _beside(p: Vector3, yaw: float, side: float, back: float, up: float) -> Vector3:
	return p + Vector3(-cos(yaw), 0.0, sin(yaw)) * side + Vector3(sin(yaw), 0.0, cos(yaw)) * back + Vector3(0.0, up, 0.0)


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
		# the day run up to the hour from the morning, so that the carts are about their work and the caravans are in
		sim.call("jump_to_clock", 45.0, 6.0)
		var n := int((hour - 6.0) * 60.0 / 5.0)
		for i in range(n):
			sim.call("step_minutes", 5.0)
		_hold_clock()
		if only == "" or only == "yards":
			for y: Array in [["vault", Vector3(-18.0, 4.5, 93.0), 46.0], ["serai", Vector3(72.0, 2.8, 238.0), 78.0], ["customs", Vector3(80.0, 2.8, 290.0), 62.0],
					["inn", Vector3(4.0, 2.2, 358.0), 56.0], ["granary", Vector3(-80.0, 2.8, 288.0), 62.0], ["town-cross", Vector3(0.0, 2.8, 276.0), 70.0]]:
				views.append(["yard-" + str(y[0]), (y[1] as Vector3) + Vector3(0.0, float(y[2]), 0.6), y[1]])
		if only == "" or only == "wagons":
			var cvs: Array = sim.get("caravans")
			for vi in range(cvs.size()):
				var cv: Dictionary = cvs[vi]
				if not bool(cv["visible"]):
					continue
				var wp: Array = cv.get("wagon_poses", [])
				for wk in range(wp.size()):
					var p: Vector3 = (wp[wk] as Dictionary)["pos"]
					var yw := float((wp[wk] as Dictionary)["yaw"])
					views.append(["caravan%d-wagon%d" % [vi, wk], _beside(p, yw, 5.2, -1.6, 2.7), p + Vector3(0.0, 1.1, 0.0)])
		if only == "" or only == "carts":
			var seen := {}
			var carts: Array = sim.get("carts")
			for ki in range(carts.size()):
				var ct: Dictionary = carts[ki]
				var key := str(ct.get("proto_key", "")) + "#" + str(ct.get("proto_var", 0))
				if (float(ct["qty"]) < 0.5 and not empty_too) or seen.has(key):
					continue
				seen[key] = true
				var cp: Vector3 = ct["pos"]
				views.append(["cart%02d-%s" % [ki, str(ct.get("proto_key", ""))], _beside(cp, float(ct["yaw"]), 4.6, -1.4, 2.4), cp + Vector3(0.0, 1.0, 0.0)])
		if handcart:
			_frame_handcart()
		print("views: ", views.size())
	if wait > 0:
		wait -= 1
		if wait == 0:
			var path := "%s/skywatch-veh-%s.png" % [out_dir, name_now]
			root.get_texture().get_image().save_png(path)
			print("shot ", path)
		return false
	if views.is_empty():
		sw.queue_free()
		quit(0)
		return true
	var v: Array = views.pop_front()
	name_now = str(v[0])
	sw.call("_pose_camera_look", v[1] as Vector3, v[2] as Vector3)
	_hold_clock()
	wait = 50
	return false
