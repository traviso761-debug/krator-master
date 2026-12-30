extends SceneTree
## Is every passage between two rooms lit by one of them?  … -s res://citadel/tools/gi_gaps.gd [-- <zone> …]
## A room's bounced light comes out of a box (z.bounce), and so does what a polished thing shows and a room's own glimmer (z.probe). Where two rooms' boxes do not
## meet inside the wall between them, the reveal of the door has the sky's light on it instead: a blue seam in a lamplit house. This walks through every door,
## arch and stair of the plan at three heights and along both jambs, and says where neither room's box reaches.
## (cd_zone.gd `_meet` lets the boxes reach for one another; what is still listed here is too long for that and wants a z.bounce of its own.)
const Plan := preload("res://citadel/cd_plan.gd")
const Zone := preload("res://citadel/cd_zone.gd")
var done := false


func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	var only := OS.get_cmdline_user_args()
	var boxes := {}      # zone -> [[to the box's own axes, half its size], …]
	var rooms := {}
	for r: Dictionary in Plan.rooms():
		rooms[r["id"]] = r
	for id: String in Plan.ZONES:
		if not ResourceLoader.exists("res://citadel/cd_z_%s.gd" % id):
			continue
		var mats: RefCounted = load("res://citadel/cd_mats.gd").new()
		var z: Node3D = Zone.new()
		z.call("setup", id, Plan.frame(id), mats, null, 1)
		root.add_child(z)
		(load("res://citadel/cd_z_%s.gd" % id) as Script).call("build", z)
		if not (z.get("gi_spec") as Dictionary).is_empty():
			z.call("_meet")
		var l: Array = []
		for g: Dictionary in ([z.get("gi_spec")] if not (z.get("gi_spec") as Dictionary).is_empty() else []) + (z.get("gi_more") as Array):
			var t := Plan.frame(id) * Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"])
			l.append([t.affine_inverse(), (g["s"] as Vector3) * 0.5])
		for p: ReflectionProbe in z.get("probes"):
			if p.ambient_mode == ReflectionProbe.AMBIENT_COLOR:
				l.append([(Plan.frame(id) * p.transform).affine_inverse(), p.size * 0.5])
		boxes[id] = l
		z.free()
	var faults := 0
	var seen := 0
	for q: Array in Plan.LINKS:
		if not rooms.has(q[0]) or not rooms.has(q[1]) or str(q[6]) == "hoist":
			continue
		var a: Dictionary = rooms[q[0]]
		var b: Dictionary = rooms[q[1]]
		if bool(a.get("open", false)) or bool(b.get("open", false)) or str(a["zone"]) == "" or not (boxes.has(a["zone"]) and boxes.has(b["zone"])):
			continue
		if bool((Plan.ZONES[a["zone"]] as Dictionary).get("out", false)) or bool((Plan.ZONES[b["zone"]] as Dictionary).get("out", false)):
			continue
		if not only.is_empty() and not (str(a["zone"]) in only or str(b["zone"]) in only):
			continue
		var c := Vector2(float(q[2]), float(q[3]))
		var pa := _near(a["poly"], c)
		var pb := _near(b["poly"], c)
		if pa.distance_to(pb) < 0.05:
			continue
		seen += 1
		var along := (pb - pa).normalized()
		var side := Vector2(-along.y, along.x) * (float(q[4]) * 0.5 - 0.03)
		var bad := 0.0
		var where := Vector3.ZERO
		var n := maxi(2, ceili(pa.distance_to(pb) / 0.05))
		var all: Array = (boxes[a["zone"]] as Array) + (boxes[b["zone"]] as Array)
		var worst := 0.0
		for e: float in [-1.0, 1.0]:
			for h: float in [0.1, float(q[5]) * 0.5, float(q[5]) - 0.05]:
				bad = 0.0
				for i in n + 1:
					var u := float(i) / n
					var p2 := pa.lerp(pb, u) + side * e
					var p := Vector3(p2.x, lerpf(float(a["y"]), float(b["y"]), u) + h, p2.y)
					var ok := false
					for x: Array in all:
						var l: Vector3 = (x[0] as Transform3D) * p
						var s: Vector3 = x[1]
						if absf(l.x) < s.x and absf(l.y) < s.y and absf(l.z) < s.z:
							ok = true
							break
					if not ok:
						bad += pa.distance_to(pb) / n
						if bad > worst:
							where = p
				worst = maxf(worst, bad)
		if worst > 0.06:
			faults += 1
			print("  %-18s – %-18s %-6s %5.2f m of %5.2f without light, at %s" % [q[0], q[1], q[6], worst, pa.distance_to(pb), where.snappedf(0.01)])
	print("%d passages, %d with a seam" % [seen, faults])
	return true


func _near(poly: PackedVector2Array, c: Vector2) -> Vector2:
	var best := poly[0]
	for j in poly.size():
		var p := Geometry2D.get_closest_point_to_segment(c, poly[j], poly[(j + 1) % poly.size()])
		if p.distance_squared_to(c) < best.distance_squared_to(c):
			best = p
	return best
