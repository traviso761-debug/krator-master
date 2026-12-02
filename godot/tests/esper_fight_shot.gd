extends SceneTree
## A picture of a raid on Esper being fought (esper/es_fight.gd), on the GPU lane:
##   ESPER_FIGHT_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/esper_fight_shot.gd
## The player by the outer gardens, the Bani Qaht sent at them; <stem>-fight.png some seconds into the fight, seen from
## the town's side, and <stem>-after.png when it is over (who fell, lying where they fell).
var scene: Node3D = null
var sim: Node = null
var frame := 0
var phase := 0
var t_real := 0.0
var town_side := Vector2.ZERO
var shot_in := -1
var out := ""


func _initialize() -> void:
	out = OS.get_environment("ESPER_FIGHT_OUT")
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _centre() -> Vector3:
	var fight: Node = sim.get("fight")
	var sum := Vector3.ZERO
	var n := 0
	for b_v: Variant in (fight.get("bodies") as Dictionary).values():
		sum += (b_v as Node3D).position
		n += 1
	return sum / float(maxi(1, n))


func _look(dist: float, up: float) -> void:
	var c := _centre()
	scene.set("walk_mode", false)
	scene.call("_look_from", c + Vector3(town_side.x, 0.0, town_side.y) * dist + Vector3(0.0, up, 0.0), c + Vector3(0.0, 1.0, 0.0))


func _process(dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	t_real += dt
	if phase == 0:
		sim = scene.get("sim")
		if sim == null or scene.get("crowd") == null:
			print("esper_fight_shot: no sim or no crowd")
			quit(1)
			return true
		var r: Dictionary = sim.call("make_raid", "fields", float(sim.get("clock_min")) + 34.0)
		if r.is_empty():
			quit(1)
			return true
		var tp: Vector2 = r["target_pt"]
		town_side = (Vector2(0.0, -20.0) - tp).normalized()
		var stand := tp + town_side * 44.0
		scene.call("_place_walker", stand.x, stand.y)
		scene.set("clock_rate", 240.0)
		phase = 1
		return false
	var raid: Dictionary = sim.get("raid")
	var fight: Node = sim.get("fight")
	if raid.is_empty() or t_real > 600.0:
		print("esper_fight_shot: no fight (", "raid gone" if raid.is_empty() else "timed out", ")")
		quit(1)
		return true
	if phase == 1 and fight != null and bool(fight.get("active")) and float(fight.get("_t")) > 7.0:
		_look(8.5, 2.6)
		phase = 2
		shot_in = 6
		return false
	if phase == 2:
		_look(8.5, 2.6)
		shot_in -= 1
		if shot_in <= 0:
			scene.call("_capture", out + "-fight.png")
			phase = 3
		return false
	if phase == 3:
		if fight != null and bool(fight.get("active")):
			_look(11.0, 4.0)
			return false
		# over: the fallen, from a little higher
		var lying: Dictionary = fight.get("lying")
		var npcs: Array = (scene.get("crowd") as Node).get("npcs")
		var sum := Vector3.ZERO
		for s_v: Variant in lying.values():
			sum += ((npcs[int(s_v)] as Dictionary)["actor"] as Node3D).global_position
		var c := sum / float(maxi(1, lying.size()))
		scene.call("_look_from", c + Vector3(town_side.x, 0.0, town_side.y) * 12.0 + Vector3(0.0, 5.0, 0.0), c + Vector3(0.0, 0.4, 0.0))
		print("esper_fight_shot: ", (fight.get("log") as Array).back())
		phase = 4
		shot_in = 30
		return false
	if phase == 4:
		shot_in -= 1
		if shot_in <= 0:
			scene.call("_capture", out + "-after.png")
			quit(0)
			return true
	return false
