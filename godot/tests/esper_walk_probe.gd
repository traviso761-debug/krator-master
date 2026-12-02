extends SceneTree
## A probe: Esper's citizens who are "walking" (citizen_pos says moving) and how far they really go in a second of the
## real-time clock; where those that barely move are, what they are about, and their path. Prints; asserts nothing.
##   godot --headless --path godot --script res://tests/esper_walk_probe.gd [-- --hour=9.5]
var es: Node3D = null
var f := 0


func _initialize() -> void:
	es = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(es)


func _process(_dt: float) -> bool:
	f += 1
	if f != 6:
		return false
	var hour := 9.5
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--hour="):
			hour = float(a.substr(7))
	var sim: Node3D = es.get("sim")
	sim.call("jump_to", 40.0, hour)
	var places: Dictionary = sim.get("places")
	var stuck := {}
	var moving_seen := 0
	var slow_seen := 0
	var by_why := {}
	var examples: Array = []
	for k in range(600):                         # ten minutes of sim, a look each sim second
		var before := {}
		for c: Dictionary in (sim.get("citizens") as Array):
			before[str(c["id"])] = sim.call("citizen_pos", c)
		sim.call("step_minutes", 1.0 / 60.0)
		for c2: Dictionary in (sim.get("citizens") as Array):
			var b: Dictionary = before[str(c2["id"])]
			var a2: Dictionary = sim.call("citizen_pos", c2)
			if not bool(a2["moving"]) or not bool(b["moving"]):
				continue
			moving_seen += 1
			var d: float = (a2["pos"] as Vector2).distance_to(b["pos"] as Vector2)
			# a second of walk is 1.2 m: under a fifth of that is walking in place
			if d < 0.24:
				slow_seen += 1
				var key := "%s act %s speed %.1f" % [str(c2["id"]), str(c2["act"]), float(c2.get("speed", 0.0))]
				stuck[key] = int(stuck.get(key, 0)) + 1
				var path: Array = c2["path"]
				var why := "zero-length leg" if _zero_leg(path, a2["pos"]) else ("slow (%.0f m/min)" % float(c2.get("speed", 0.0)) if float(c2.get("speed", 72.0)) < 30.0 else "other")
				by_why[why] = int(by_why.get(why, 0)) + 1
				if examples.size() < 8 and int(stuck[key]) == 30:
					examples.append("%s at %s: act %s, place %s (%s), speed %.1f, path %d points %s, t0 %.2f t1 %.2f now %.2f" % [str(c2["id"]), str((a2["pos"] as Vector2).snappedf(0.1)), str(c2["act"]),
						str(c2["place"]), str((places.get(str(c2["place"]), {}) as Dictionary).get("kind", "")), float(c2.get("speed", 0.0)), path.size(), str(path.slice(0, 6)).left(260),
						float(c2["t0"]), float(c2["t1"]), float(sim.get("clock_min"))])
	print("ESPER moving looks %d; under a fifth of a walk's pace %d (%.1f %%); by why %s" % [moving_seen, slow_seen, 100.0 * float(slow_seen) / maxf(1.0, float(moving_seen)), str(by_why)])
	var worst: Array = []
	for key2: String in stuck:
		worst.append([int(stuck[key2]), key2])
	worst.sort_custom(func(x: Array, y: Array) -> bool: return int(x[0]) > int(y[0]))
	for w: Array in worst.slice(0, 12):
		print("ESPER   %4d s in place: %s" % [int(w[0]), str(w[1])])
	for ex: String in examples:
		print("ESPER   e.g. ", ex)
	quit(0)
	return true


func _zero_leg(path: Array, at: Vector2) -> bool:
	for i in range(path.size() - 1):
		if (path[i] as Vector2).distance_to(path[i + 1]) < 0.05 and (path[i] as Vector2).distance_to(at) < 0.3:
			return true
	return false
