extends SceneTree
## A PLACE, SEEN BY ITS FLOOR: floods from one spot and draws the cells round another, a letter a cell:
##   .  walked        #  a body does not fit there (what is in its way is listed below, with the cells)
##   ~  no floor      o  it would fit, and was not got to
## Ask it when the reach test says that a room, a prompt or a resident's way cannot be got to, or that something leaks: two hands' breadth between a
## tub and a pier take an hour to find by eye and a minute here.
##
##   python3 tools/harness.py lock --desc "draw one place by its floor" --lane auto --stall 6 -- godot --headless --audio-driver Dummy --path godot \
##       --script res://sanctum/tools/flood_map.gd -- <zone> sx sy sz  cx cz half [step] [more sets of the same]
##
## (sx, sy, sz) is where the flood begins and (cx, cz) the middle of the drawing, `half` metres to each side of it, all in the zone's own axes; x goes
## right, z goes down; `step` is 0.5 unless said (0.125 for a room of a suite).

const Audit := preload("res://krator/walk_audit.gd")
const Plan := preload("res://sanctum/sn_plan.gd")

var host: Node3D
var frames := 0


func _initialize() -> void:
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	(host.get("_opt") as Dictionary)["gi"] = false
	host.set("enable_crowd", false)
	root.add_child(host)


func _physics_process(_d: float) -> bool:
	frames += 1
	if frames < 4:      # (bodies are in the physics from the second frame on)
		return false
	var a := OS.get_cmdline_user_args()
	var i := 0
	while i < a.size() and a[i].begins_with("--"):
		i += 1
	while i + 6 < a.size():
		var v: Array = Array(a.slice(i + 1, i + 7)).map(func(s: String) -> float: return float(s))
		var step := 0.5
		var zone := a[i]
		i += 7
		if i < a.size() and a[i].is_valid_float():
			step = float(a[i])
			i += 1
		_draw(zone, Vector3(v[0], v[1], v[2]), v[3], v[4], v[5], step)
	quit()
	return true


func _draw(zone: String, start: Vector3, cx: float, cz: float, half: float, step: float) -> void:
	var fr: Transform3D = (host.get("frames") as Dictionary)[zone]
	var inv := fr.affine_inverse()
	var seed := fr * start
	var f: RefCounted = Audit.new()
	f.call("setup", root.get_world_3d().direct_space_state, {"step": step})
	f.call("skip_moving", root)
	var rooms: Array = host.get("rooms")
	for q: Dictionary in rooms:
		q["_wp"] = q["wp"]
		q["more"] = Plan.behind(q).map(func(e: Array) -> PackedVector2Array: return e[0])
	var plan: Callable = Audit.in_plan(rooms, (host.get("its_plan") as GDScript).get("LINKS"), 0.5, 4.2 if host.get("its_plan") != Plan else 3.4)
	f.set("inside", func(p: Vector3) -> bool: return absf(p.y - seed.y) < 3.0 and bool(plan.call(p)))
	f.call("flood", [seed])
	var got := {}      # cell of the drawing -> the places walked in it (the flood's cells lie along the world's axes, the drawing's along the zone's)
	for p: Vector3 in (f.get("pos") as PackedVector3Array):
		var l := inv * p
		var c := Vector2i(roundi((l.x - cx) / step), roundi((l.z - cz) / step))
		if not got.has(c):
			got[c] = PackedVector2Array()
		got[c].append(Vector2(l.x, l.z))
	var walked := func(c: Vector2i) -> bool:
		var q := Vector2(cx + c.x * step, cz + c.y * step)
		for x in range(-1, 2):
			for y in range(-1, 2):
				for v: Vector2 in got.get(c + Vector2i(x, y), PackedVector2Array()):
					if v.distance_to(q) < step * 0.75:
						return true
		return false
	var leaks: Array = f.get("leaks")
	print("== %s: %d cells walked, %d out of the plan%s" % [zone, (f.get("pos") as PackedVector3Array).size(), leaks.size(),
		"" if leaks.is_empty() else " (the first at %s)" % str((inv * (leaks[0]["p"] as Vector3)).snappedf(0.01))])
	print("   x from %.2f to %.2f goes right, z goes down, a letter is %.3f m" % [cx - half, cx + half, step])
	var m := int(half / step)
	var why := {}      # what is in the way -> [how often, the cells]
	for z in range(-m, m + 1):
		var line := "%8.2f  " % (cz + z * step)
		for x in range(-m, m + 1):
			if walked.call(Vector2i(x, z)):
				line += "."
				continue
			var w := fr * Vector3(cx + x * step, 0, cz + z * step)
			var floor_: Dictionary = f.call("floor_at", w.x, w.z, seed.y, 0.9, 1.2)
			if floor_.is_empty():
				line += "~"
				continue
			var at := Vector3(w.x, floor_["y"], w.z)
			if f.call("fits", at):
				line += "o"
				continue
			line += "#"
			for s: String in _in_the_way(f, at, inv):
				if not why.has(s):
					why[s] = [0, PackedStringArray()]
				why[s][0] += 1
				why[s][1].append("%.1f,%.1f" % [cx + x * step, cz + z * step])
		print(line)
	var ks := why.keys()
	ks.sort_custom(func(p: String, q: String) -> bool: return why[p][0] > why[q][0])
	for k: String in ks.slice(0, 24):
		print("   %4d  %s | %s" % [why[k][0], k, " ".join((why[k][1] as PackedStringArray).slice(0, 12))])


## the shapes a body standing at `at` would be in
func _in_the_way(f: RefCounted, at: Vector3, inv: Transform3D) -> PackedStringArray:
	var b: PhysicsShapeQueryParameters3D = f.get("_body")
	b.transform = Transform3D(Basis.IDENTITY, at + Vector3(0, (float(f.get("lift")) + float(f.get("h"))) * 0.5, 0))
	var o := PackedStringArray()
	for h: Dictionary in root.get_world_3d().direct_space_state.intersect_shape(b, 4):
		var who: CollisionObject3D = h["collider"]
		var cs: CollisionShape3D = who.shape_owner_get_owner(who.shape_find_owner(h["shape"]))
		var g := inv * cs.global_position
		var s := cs.shape.get_class()
		if cs.shape is BoxShape3D:
			s = "box %s" % str((cs.shape as BoxShape3D).size.snappedf(0.01))
		elif cs.shape is CylinderShape3D:
			s = "cylinder r %.2f h %.2f" % [(cs.shape as CylinderShape3D).radius, (cs.shape as CylinderShape3D).height]
		o.append("%s, %s at (%.2f, %.2f, %.2f)" % [who.name, s, g.x, g.y, g.z])
	return o
