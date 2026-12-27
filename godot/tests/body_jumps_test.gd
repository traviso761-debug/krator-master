extends SceneTree
## A walker put down across a town still finds the ground (krator/body_jumps.gd, the KBodyJumps autoload), about ten seconds:
##   & <godot> --headless --path godot --script res://tests/body_jumps_test.gd
## A body moved by its position looks for colliders, until the engine's next step, in a box from where it was to where it is,
## and Godot Physics keeps 2048 shapes of what is in it. A height map, BOXES boxes between the origin and the spot, a walker
## put on the spot and driven STEPS moves in one step (as the walk tests drive theirs): does it stay on the ground? In
## several orders of the engine's bodies (the ground put in first or last, boxes far up), for each way to be put there.
## The negatives: with the autoload stopped it sinks in some order; with few boxes it never does, stopped or not.

const BOXES := 4000
const FEW := 1000
const STEPS := 14
const SPOT := Vector3(-200.0, -518.0, 200.0)
const ORDERS := [[true, 0], [true, 1], [true, 7], [false, 0], [false, 1], [false, 7]]

var passes := 0
var fails := 0
var watch: Node = null
var _done := false


func ok(label: String, good: bool, detail := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", label, detail])


func _shape(b: Node3D, s: Shape3D, at := Vector3.ZERO, k := 1.0) -> void:
	var cs := CollisionShape3D.new()
	cs.shape = s
	cs.position = at
	cs.scale = Vector3.ONE * k
	b.add_child(cs)


func _walker() -> CharacterBody3D:
	var w := CharacterBody3D.new()
	w.collision_layer = 0
	w.floor_max_angle = deg_to_rad(54.0)
	w.floor_snap_length = 0.55
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.74
	_shape(w, cap, Vector3(0.0, 0.87, 0.0))
	return w


## the ground (a flat height map at the spot's height) and `n` boxes between it and the origin, in one order of bodies
func _world(n: int, ground_first: bool, far: int) -> Array:
	var ground := StaticBody3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = 65
	hm.map_depth = 65
	var d := PackedFloat32Array()
	d.resize(65 * 65)
	hm.map_data = d
	_shape(ground, hm, Vector3.ZERO, 4.0)
	ground.position = Vector3(-150.0, SPOT.y, 150.0)
	var town := StaticBody3D.new()
	var bx := BoxShape3D.new()
	for i in n:                         # (none nearer the spot than 50 m, none in the ground)
		_shape(town, bx, Vector3(-150.0 * ((i * 7919) % n) / n, -3.0 - 500.0 * i / n, 150.0 * ((i * 104729) % n) / n))
	var out: Array = []
	for i in far:
		var f := StaticBody3D.new()
		_shape(f, bx)
		f.position = Vector3(40.0 * i, 300.0, 0.0)
		out.append(f)
	out.append_array([ground, town] if ground_first else [town, ground])
	for b: Node in out:
		root.add_child(b)
	return out


func _drive(w: CharacterBody3D) -> void:
	w.velocity = Vector3(6.0, -0.5 if w.is_on_floor() else w.velocity.y - 20.0 / 60.0, 0.0)
	w.move_and_slide()


## the deepest a walker gets under the ground in the three steps after it was put on the spot
func _sink(how: String) -> float:
	var w := _walker()
	if how == "placed before it is added":
		w.position = SPOT
	root.add_child(w)
	if how == "moved after it has stood elsewhere":
		for f in 3:
			await physics_frame
	w.global_position = SPOT
	var deep := 0.0
	for f in 3:
		await physics_frame
		for s in STEPS:
			_drive(w)
			deep = maxf(deep, SPOT.y - w.global_position.y)
	w.free()
	return deep


## [the deepest sink in each order]
func _orders(n: int, how: String) -> Array:
	var out: Array = []
	for o: Array in ORDERS:
		var made := _world(n, o[0], o[1])
		for f in 3:
			await physics_frame
		out.append(snappedf(await _sink(how), 0.01))
		for b: Node in made:
			b.free()
		await physics_frame
	return out


func _physics_process(_dt: float) -> bool:
	if watch == null:
		watch = root.get_node_or_null("KBodyJumps")
		if watch == null:
			print("FAIL  no KBodyJumps autoload")
			quit(1)
			return true
		_run()
	return _done


func _run() -> void:
	for how: String in ["added, then moved", "moved after it has stood elsewhere", "placed before it is added"]:
		var r := await _orders(BOXES, how)
		ok("a walker %s stays on the ground in every order" % how, float(r.max()) < 0.05, "deepest %s m" % str(r))
	# a walk is no jump: nothing is forgotten, and the walker is left as it was
	var made := _world(FEW, true, 0)
	var w := _walker()
	w.position = SPOT
	root.add_child(w)
	await physics_frame
	await physics_frame
	var j0 := int(watch.get("jumps"))
	for f in 60:
		_drive(w)
		await physics_frame
	ok("a walk of a second is not taken for a jump", int(watch.get("jumps")) == j0 and w.is_on_floor(), "%d jumps, %.1f m walked" % [int(watch.get("jumps")) - j0, w.global_position.x - SPOT.x])
	w.global_position += Vector3(20.0, 0.0, 0.0)
	await physics_frame
	await physics_frame
	ok("  negative: 20 m at once is one", int(watch.get("jumps")) == j0 + 1, "%d" % (int(watch.get("jumps")) - j0))
	w.free()
	for b: Node in made:
		b.free()
	# the fault, with the autoload stopped
	watch.set_physics_process(false)
	for how: String in ["added, then moved", "moved after it has stood elsewhere"]:
		var r := await _orders(BOXES, how)
		ok("  negative: unwatched, a walker %s sinks in some order" % how, float(r.max()) > 0.3, "deepest %s m" % str(r))
	var few := await _orders(FEW, "added, then moved")
	ok("  and never among %d boxes: it is the engine's 2048 shapes" % FEW, float(few.max()) < 0.05, "deepest %s m" % str(few))
	watch.set_physics_process(true)
	print("\n=== body_jumps_test: %d passed, %d failed ===" % [passes, fails])
	quit(0 if fails == 0 else 1)
	_done = true
