extends SceneTree
## The ward's cart ramps (oidong/ov_monastery_ramps.gd) in the valley scene:
##   R1 clear     nothing of the case stands in a ramp's way (its deck from 0.2 m to 2.4 m up, inside its kerb)
##   R2 walked    a walker (a CharacterBody3D capsule, move_and_slide) goes up each ramp from its foot to the terrace above
##   R3 carts     every depot's bay is reached on the carts' graph from the cart yard, and no cart's way takes a step
##   R4 drawn     each ramp has its deck, sides and collider, in the case's own materials
##   & <godot> --headless --path godot --script res://tests/longsong_ramps_test.gd '--' --no-flora --no-villages --no-shrines
const Ramps := preload("res://oidong/ov_monastery_ramps.gd")
var scene: Node3D = null
var frame := 0
var fails := 0
var walker: CharacterBody3D = null
var walk_i := 0
var walk_pts: Array = []
var walk_ramp := 0
var walk_steps := 0
var mon: RefCounted = null


func _initialize() -> void:
	scene = (load("res://oidong.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _ok(name: String, good: bool, line: String) -> void:
	print("%s  %s: %s" % ["PASS" if good else "FAIL", name, line])
	if not good:
		fails += 1


func _physics_process(dt: float) -> bool:
	frame += 1
	if frame < 8:
		return false
	if mon == null:
		mon = scene.get("monastery")
		if mon == null:
			_ok("R0 scene", false, "no monastery")
			quit(1)
			return true
		scene.set_process(false)
		_static_checks()
		_start_walk(0)
		return false
	return _walk_step(dt)


func _static_checks() -> void:
	var case_node: Node3D = mon.get("node")
	var holder := case_node.get_node_or_null("CartRamps")
	_ok("R4 drawn", holder != null and holder.get_child_count() == Ramps.RAMPS.size(), "%d ramps drawn" % (holder.get_child_count() if holder != null else 0))
	if holder != null:
		for rn in holder.get_children():
			var deck := rn.get_node_or_null("Deck") as MeshInstance3D
			var sides := rn.get_node_or_null("Sides") as MeshInstance3D
			_ok("R4 drawn", deck != null and sides != null and deck.material_override != null and sides.material_override != null and rn.get_node_or_null("RampCollider") != null,
				"%s: deck, sides, collider and the case's materials" % rn.name)
	var space := case_node.get_world_3d().direct_space_state
	var own: Array[RID] = []
	if holder != null:
		for b in holder.find_children("*", "CollisionObject3D", true, false):
			own.append((b as CollisionObject3D).get_rid())
	for r: Array in Ramps.RAMPS:
		var f := Ramps.frame(r)
		var hits := {}
		var n := 14
		for k in range(n + 1):
			var t := float(k) / float(n)
			var z := lerpf(float(f["z0"]) + 0.6, float(f["z2"]) - 0.6, t)
			var y := Ramps.deck_y(r, z)
			var box := BoxShape3D.new()
			box.size = Vector3(Ramps.W - 2.0 * Ramps.KERB_T - 0.2, 2.2, 1.0)
			var q := PhysicsShapeQueryParameters3D.new()
			q.shape = box
			var x := float(f["xc"])
			var pc := Vector3(x, y + 0.25 + 1.1, z)
			q.transform = Transform3D(mon.get("basis"), mon.call("to_world", pc))
			q.exclude = own
			for h: Dictionary in space.intersect_shape(q, 8):
				var co: Object = h["collider"]
				hits[str(co.get("name")) if co != null else "?"] = "z %.1f" % z
		_ok("R1 clear", hits.is_empty(), "%s: %s" % [r[0], "clear" if hits.is_empty() else str(hits)])
	# R3: the carts' graph
	var ms: Node3D = scene.get("monastery_sim")
	var me: Node3D = scene.get("monastery_econ") if scene.get("monastery_econ") != null else null
	if ms == null:
		_ok("R3 carts", false, "no sim")
		return
	var deps: Dictionary = (ms.get("econ") as Node3D).get("depots") if ms.get("econ") != null else {}
	var yard := Vector3(132.0, -7.5, -186.0)
	var bad: Array = []
	var stair_legs := 0
	var nodes: Array = (ms.get("data") as Dictionary).get("nodes", [])
	for dep_id: Variant in deps:
		var dep: Dictionary = deps[dep_id]
		if str(dep.get("kind", "")) == "hall":
			continue
		var route: Array = ms.call("cart_route", yard, dep["bay"])
		var end: Vector3 = route[route.size() - 1]
		if end.distance_to(dep["bay"] as Vector3) > 6.0:
			bad.append("%s ends %.1f m short" % [dep_id, end.distance_to(dep["bay"] as Vector3)])
		for k2 in range(1, route.size()):
			var dy := absf((route[k2] as Vector3).y - (route[k2 - 1] as Vector3).y)
			var dl := Vector2((route[k2] as Vector3).x - (route[k2 - 1] as Vector3).x, (route[k2] as Vector3).z - (route[k2 - 1] as Vector3).z).length()
			if dy > 0.05 and dy / maxf(0.01, dl) > 0.2:
				stair_legs += 1
				bad.append("%s: a leg climbs %.1f m in %.1f m at (%.0f, %.0f)" % [dep_id, dy, dl, (route[k2] as Vector3).x, (route[k2] as Vector3).z])
	_ok("R3 carts", bad.is_empty(), "every bay from the cart yard, no step: %s" % ("yes" if bad.is_empty() else str(bad.slice(0, 6))))


func _start_walk(ri: int) -> void:
	walk_ramp = ri
	var r: Array = Ramps.RAMPS[ri]
	walk_pts = Ramps.points(r)
	walk_i = 1
	walk_steps = 0
	if walker != null:
		walker.queue_free()
	walker = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	walker.add_child(cs)
	walker.floor_snap_length = 0.6
	walker.floor_max_angle = deg_to_rad(46.0)
	(mon.get("node") as Node3D).get_parent().add_child(walker)
	walker.global_position = mon.call("to_world", (walk_pts[0] as Vector3) + Vector3(0, 0.3, 0))


func _walk_step(dt: float) -> bool:
	walk_steps += 1
	var target: Vector3 = mon.call("to_world", walk_pts[walk_i] as Vector3)
	var flat := Vector3(target.x - walker.global_position.x, 0, target.z - walker.global_position.z)
	if flat.length() < 0.5:
		walk_i += 1
		if walk_i >= walk_pts.size():
			var end_page: Vector3 = mon.call("to_page", walker.global_position)
			var want: Vector3 = walk_pts[walk_pts.size() - 1]
			_ok("R2 walked", absf(end_page.y - want.y) < 0.4, "%s: up from y %.1f to %.2f (the terrace %.1f) in %d steps" % [Ramps.RAMPS[walk_ramp][0], (walk_pts[0] as Vector3).y, end_page.y, want.y, walk_steps])
			if walk_ramp + 1 < Ramps.RAMPS.size():
				_start_walk(walk_ramp + 1)
				return false
			print("longsong_ramps_test: %s" % ("all pass" if fails == 0 else "%d failed" % fails))
			quit(1 if fails > 0 else 0)
			return true
		return false
	walker.velocity = flat.normalized() * 2.0 + Vector3(0, walker.velocity.y - 9.8 * dt, 0)
	if walker.is_on_floor():
		walker.velocity.y = minf(walker.velocity.y, 0.0)
	walker.move_and_slide()
	if walk_steps > 60 * 90:
		var p: Vector3 = mon.call("to_page", walker.global_position)
		_ok("R2 walked", false, "%s: stuck at page (%.1f, %.2f, %.1f) going to point %d" % [Ramps.RAMPS[walk_ramp][0], p.x, p.y, p.z, walk_i])
		print("longsong_ramps_test: %d failed" % fails)
		quit(1)
		return true
	return false
