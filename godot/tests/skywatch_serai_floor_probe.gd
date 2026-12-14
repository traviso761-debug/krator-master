extends SceneTree
## A probe: maps a kit piece's floors by rays straight down on a 1 m grid in the piece's own frame, so beds can be put
## where there is covered floor. For each cell: the first hit from above the roof, and the first hit from just under
## each storey's ceiling. Prints a map per storey; asserts nothing.
##   godot --headless --path godot --script res://tests/skywatch_serai_floor_probe.gd -- --piece=sw_caravanserai
var sw: Node3D = null
var pf := 0
var piece := "sw_caravanserai"


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--piece="):
			piece = a.substr(8)
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _find(n: Node, nm: String) -> Node3D:
	if str(n.name) == nm and n is Node3D:
		return n as Node3D
	for c in n.get_children():
		var f := _find(c, nm)
		if f != null:
			return f
	return null


func _down(space: PhysicsDirectSpaceState3D, p: Vector3, h0: float, h1: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0.0, h0, 0.0), p + Vector3(0.0, h1, 0.0))
	var hit := space.intersect_ray(q)
	return NAN if hit.is_empty() else (hit["position"] as Vector3).y - p.y


func _physics_process(_dt: float) -> bool:
	pf += 1
	if pf != 12:
		return false
	var node := _find(sw, piece)
	if node == null:
		print("no node ", piece)
		quit(1)
		return true
	var xf := node.global_transform
	print("PIECE %s origin %s yaw %.3f" % [piece, str(xf.origin), xf.basis.get_euler().y])
	var space := root.get_world_3d().direct_space_state
	var aabb := AABB()
	var first := true
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var bb: AABB = xf.affine_inverse() * (m.global_transform * m.get_aabb())
		aabb = bb if first else aabb.merge(bb)
		first = false
	print("local AABB ", aabb)
	var x0 := floori(aabb.position.x)
	var x1 := ceili(aabb.end.x)
	var z0 := floori(aabb.position.z)
	var z1 := ceili(aabb.end.z)
	for lv: Array in [["roof", 40.0], ["under 4.6", 4.6], ["under 9.6", 9.6]]:
		print("== %s: rows z %d..%d, cols x %d..%d" % [str(lv[0]), z0, z1, x0, x1])
		for z in range(z0, z1 + 1):
			var row := "%4d " % z
			for x in range(x0, x1 + 1):
				var wp := xf * Vector3(float(x) + 0.5, 0.0, float(z) + 0.5)
				var y := _down(space, wp, float(lv[1]), -1.0)
				var ch := " "
				if is_nan(y):
					ch = " "
				elif y < 0.35:
					ch = "."
				elif y < 1.2:
					ch = "-"
				elif y < 4.0:
					ch = "#"
				elif y < 5.4:
					ch = "2"
				elif y < 9.0:
					ch = "+"
				else:
					ch = "R"
				row += ch
			print(row)
	# the piece's own beds: a fine grid of rays down from under each storey's ceiling; a bed is a patch whose top
	# stands 0.30-0.85 m over the floor under it, clustered into boxes
	for st: Array in [[0.0, 2.2], [4.0, 6.6], [5.0, 7.4]]:
		var fy: float = float(st[0])
		var cells := {}
		var gx := aabb.position.x
		while gx < aabb.end.x:
			var gz := aabb.position.z
			while gz < aabb.end.z:
				var wp2 := xf * Vector3(gx, 0.0, gz)
				var y2 := _down(space, wp2, float(st[1]), fy - 0.5)
				if not is_nan(y2) and y2 > fy + 0.30 and y2 < fy + 0.85:
					var y_fl := _down(space, wp2, y2 - 0.12, fy - 0.5)
					if not is_nan(y_fl) and absf(y_fl - fy) < 0.9:
						cells[Vector2i(roundi(gx * 10.0), roundi(gz * 10.0))] = y2
				gz += 0.1
			gx += 0.1
		var seen := {}
		var n_b := 0
		for k: Vector2i in cells:
			if seen.has(k):
				continue
			var stack: Array = [k]
			seen[k] = true
			var mn := Vector2(k)
			var mx := Vector2(k)
			var top := 0.0
			var cnt := 0
			while not stack.is_empty():
				var c: Vector2i = stack.pop_back()
				cnt += 1
				mn = mn.min(Vector2(c))
				mx = mx.max(Vector2(c))
				top = maxf(top, float(cells[c]))
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nb := c + d
					if cells.has(nb) and not seen.has(nb):
						seen[nb] = true
						stack.append(nb)
			var sx := (mx.x - mn.x) * 0.1 + 0.1
			var sz := (mx.y - mn.y) * 0.1 + 0.1
			if cnt >= 60 and maxf(sx, sz) > 1.6 and maxf(sx, sz) < 2.6 and minf(sx, sz) > 0.7 and minf(sx, sz) < 1.9:
				n_b += 1
				print("BED floor %.1f centre (%.2f, %.2f) size %.2f x %.2f top %.2f cells %d" % [fy, (mn.x + mx.x) * 0.05, (mn.y + mx.y) * 0.05, sx, sz, top, cnt])
		print("BEDS on floor %.1f: %d" % [fy, n_b])
	# across the side ranges at waist height: along z on lines of x, and along x on lines of z
	for lx: float in [-24.5, -23.0, -21.5, 20.5, 22.0, 23.5]:
		var hits := ""
		var z := -14.0
		while z < 26.0:
			var a := xf * Vector3(lx, 1.0, z)
			var q := PhysicsRayQueryParameters3D.create(a, xf * Vector3(lx, 1.0, 26.0))
			var hit := space.intersect_ray(q)
			if hit.is_empty():
				break
			var hz: float = (xf.affine_inverse() * (hit["position"] as Vector3)).z
			hits += " %.2f" % hz
			z = hz + 0.25
		print("ALONG z at x %.1f from -14: hits%s" % [lx, hits])
	for lz: float in [-9.0, -4.0, 0.5, 5.0, 10.0, 15.0, 20.0]:
		for side: Array in [[-15.0, -28.0], [15.0, 28.0]]:
			var a2 := xf * Vector3(float(side[0]), 1.0, lz)
			var hit2 := space.intersect_ray(PhysicsRayQueryParameters3D.create(a2, xf * Vector3(float(side[1]), 1.0, lz)))
			print("ACROSS z %.1f from x %.0f: %s" % [lz, float(side[0]), "none" if hit2.is_empty() else "%.2f %s" % [(xf.affine_inverse() * (hit2["position"] as Vector3)).x, str((hit2["collider"] as Node).name)]])
	quit(0)
	return true
