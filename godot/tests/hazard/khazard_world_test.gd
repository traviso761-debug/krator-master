extends SceneTree
## KHazardWorld (krator/hazard/khazard_world.gd): a Godot-ported world's hazards live for its walker, headless:
##   <godot> --headless --path godot --script res://tests/hazard/khazard_world_test.gd
## An imported "Hazards" node becomes the set; a walker in a lava pool burns, one in a mire is slowed, a stream's plan
## records come and go with their gate (a season); a walker whose body gives out is down, then up again; and every host
## the helper is wired into (the biome testbed, the streamed walk, the Catch bowl, Esper and its towns, Skywatch) compiles.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	# the hosts compile with the helper in them
	var bad := []
	for p: String in ["res://biome_testbed.gd", "res://walk.gd", "res://krator/catch_bowl.gd", "res://esper.gd", "res://mantis.gd", "res://solta.gd", "res://skywatch.gd", "res://crater_fire.gd"]:
		var sc := load(p) as GDScript
		if sc == null or not sc.can_instantiate():
			bad.append(p)
	ok("every wired host compiles", bad.is_empty(), str(bad))
	# a world as KratorWorld imports it: a Hazards node of Area3Ds, each with its record
	var world := Node3D.new()
	root.add_child(world)
	var hz_node := Node3D.new()
	hz_node.name = "Hazards"
	world.add_child(hz_node)
	for rec: Dictionary in [
		KHazard.record("lava", Vector3(0, 0, 0), {"kind": "lava", "shape": {"type": "cyl", "r": 4.0, "h": 2.0}}),
		KHazard.record("mire", Vector3(40, 0, 0), {"kind": "sink", "move": {"speed": 0.4, "sink": 0.3}, "shape": {"type": "cyl", "r": 6.0, "h": 2.0}}),
	]:
		var a := Area3D.new()
		a.set_meta("krator_hazard", rec)
		hz_node.add_child(a)
	var hw := KHazardWorld.attach(root, world, {"hud": false})
	ok("the imported records are the world's set", hw.count() == 2, "%d records" % hw.count())
	# away from both: nothing
	var d0 := hw.step(0.1, Vector3(20, 0, 20))
	ok("out of every hazard the walker walks freely", float(d0["speed"]) > 0.99 and (d0["pull"] as Vector3).length() < 0.001 and hw.stats.status.describe() == "", hw.stats.status.describe())
	# in the lava
	for i in 10:
		hw.step(0.1, Vector3(0.5, 0, 0.5))
	ok("in the lava pool it burns, and knows the lava", hw.stats.status.has("burning") and hw.known.has("lava"), hw.stats.status.describe())
	# the mire slows it
	var dm := {}
	for i in 5:
		dm = hw.step(0.1, Vector3(40.5, 0, 0.5))
	ok("a mire slows it", float(dm["speed"]) < 0.9, "speed x%.2f" % float(dm["speed"]))
	# a stream's plan records, gated (a season)
	var hw2 := KHazardWorld.attach(root, null, {"hud": false})
	var season_on := [true]
	hw2.use_records([{"id": "plan:geyser", "at": [0, 0, 0], "r": 5.0, "hazard": KHazard.make({"kind": "steam"})}], func(_r: Dictionary) -> bool: return season_on[0])
	var in_season := hw2.hazards.by_id.has("plan:geyser")
	season_on[0] = false
	hw2.step(0.6, Vector3(100, 0, 100))
	ok("a plan record is in the set in its season and out of it after", in_season and not hw2.hazards.by_id.has("plan:geyser"))
	# a body that gives out: down, then up again
	var was_down := [false]
	hw.downed.connect(func() -> void: was_down[0] = true)
	for l: String in hw.stats.limbs.keys():
		hw.stats.apply_limb_damage(l, 9999.0, "blunt", true)
	hw.step(0.1, Vector3(20, 0, 20))
	var down := hw.is_down
	for i in 50:
		hw.step(0.1, Vector3(20, 0, 20))
	ok("its body gives out: it is down, then on its feet again", was_down[0] and down and not hw.is_down and not hw.stats.is_incapacitated())
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
