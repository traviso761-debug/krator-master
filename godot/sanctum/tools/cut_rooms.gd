extends SceneTree
## WHICH ROOMS A BOX OF BOUNCED LIGHT CUTS THROUGH. A VoxelGI lights whatever stands inside its box and nothing outside it: where its side goes through a room instead of
## through a wall, that room has a strip of paler floor and wall with an edge as sharp as a knife's, and no lamp to blame. The usual place is a passage behind a room's
## wall (a hidden stair, a servants' lane): the box was drawn round the room with half a metre to spare. No picture shows it but one taken in the passage.
## `godot --headless --path godot --script res://sanctum/tools/cut_rooms.gd -- --scene=res://black_ninth.tscn --no-gi --no-crowd [--zones=a,b] [--least=0.03]`
## `--also=s8:0.2,2.5,0:16.6,6,17` asks as well about a box that is not there (the zone, the middle, the size): a fault to try the tool on.
## A row: the box, the room, how much of the room's floor lies in the box, and which of the box's sides goes through it where. A room without a box of its own that another's
## box ends in is a fault; one that has its own (`own`) is lit by both, and one only sees it if the two do not agree. The last line names the rooms that lie in no box.
## It reckons with the box as the ENGINE has it: its short sides are rounded up to a half, a quarter, an eighth ... of the longest (sn_light.gd, `true_box`), and what that is more
## lies beyond the far corner. `MORE` names those that are larger than they were written. (How it was found: the hall of a temple lit the storey over it.)
const Light := preload("res://sanctum/sn_light.gd")
var host: Node = null
var n := 0


func _initialize() -> void:
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
	root.add_child(host)


static func _area(p: PackedVector2Array) -> float:
	var a := 0.0
	for i in p.size():
		var q := p[(i + 1) % p.size()]
		a += p[i].x * q.y - q.x * p[i].y
	return absf(a) * 0.5


## the box of `g` in zone z as a polygon of the world's floor, and its foot and head
static func _box(z: Node3D, g: Dictionary) -> Array:
	var c: Vector3 = g["c"]
	var h := (g["s"] as Vector3) * 0.5
	var s := Light.true_box(g["s"])
	var t := z.global_transform * Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), c)
	var poly := PackedVector2Array()
	for q: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]:
		var w := t * Vector3(-h.x + q.x * s.x, 0, -h.z + q.y * s.z)
		poly.append(Vector2(w.x, w.z))
	return [poly, t.origin.y - h.y, t.origin.y - h.y + s.y]


func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	var zones: Dictionary = host.get("zones")
	var plan: Script = host.get("its_plan")
	var fr: Dictionary = plan.call("frames")
	var least := 0.03
	var also: Array = []
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--least="):
			least = float(a.get_slice("=", 1))
		elif a.begins_with("--also="):
			var q := a.trim_prefix("--also=").split(":")
			var c := q[1].split_floats(",")
			var s := q[2].split_floats(",")
			also.append([q[0], {"c": Vector3(c[0], c[1], c[2]), "s": Vector3(s[0], s[1], s[2]), "tried": true}])
	var rows: Array = []
	for id: String in zones:
		var z: Node3D = zones[id]
		if not (z.get("gi_spec") as Dictionary).is_empty():
			rows.append([id, z.get("gi_spec")])
		for g: Dictionary in (z.get("gi_more") as Array):
			rows.append([id, g])
	rows.append_array(also.filter(func(a: Array) -> bool: return zones.has(a[0])))
	var boxes: Array = rows.map(func(r: Array) -> Array: return _box(zones[r[0]], r[1]))
	var found := 0
	for i in rows.size():
		var g: Dictionary = rows[i][1]
		var b: Array = boxes[i]
		var is_s := Light.true_box(g["s"])
		if is_s.x > (g["s"] as Vector3).x * 1.04 or is_s.y > (g["s"] as Vector3).y * 1.04 or is_s.z > (g["s"] as Vector3).z * 1.04:
			print("MORE %-9s box %s of %s is one of %s" % [rows[i][0], str(g["c"]), str(g["s"]), str(is_s.snappedf(0.01))])
		for r: Dictionary in (plan.call("rooms") as Array):
			if r.get("open", false) or not fr.has(r["zone"]):
				continue
			var y0: float = (fr[r["zone"]] as Transform3D).origin.y + float(r["y"])
			var y1 := y0 + float(r["h"])
			if minf(y1, b[2]) - maxf(y0, b[1]) < 0.35:
				continue      # (above it, or below)
			var poly: PackedVector2Array = plan.call("world_poly", r, fr)
			var inside := 0.0
			for q: PackedVector2Array in Geometry2D.intersect_polygons(poly, b[0]):
				inside += _area(q)
			var k := inside / maxf(_area(poly), 0.01)
			if k < least or k > 1.0 - least:
				continue
			var own := false
			for j in rows.size():
				if j != i and not (rows[j][1] as Dictionary).has("tried"):
					var o: Array = boxes[j]
					var there := 0.0
					for q: PackedVector2Array in Geometry2D.intersect_polygons(poly, o[0]):
						there += _area(q)
					own = own or there / maxf(_area(poly), 0.01) > 0.97 and minf(y1, o[2]) - maxf(y0, o[1]) > 0.6 * (y1 - y0)
			var bb := Rect2((b[0] as PackedVector2Array)[0], Vector2.ZERO)
			for q: Vector2 in (b[0] as PackedVector2Array):
				bb = bb.expand(q)
			var rb := Rect2(poly[0], Vector2.ZERO)
			for q: Vector2 in poly:
				rb = rb.expand(q)
			var sides := PackedStringArray()
			for s: Array in [["west", bb.position.x, rb.position.x, rb.end.x, "x"], ["east", bb.end.x, rb.position.x, rb.end.x, "x"], ["north", bb.position.y, rb.position.y, rb.end.y, "z"], ["south", bb.end.y, rb.position.y, rb.end.y, "z"]]:
				if float(s[1]) > float(s[2]) + 0.02 and float(s[1]) < float(s[3]) - 0.02:
					sides.append("%s side at %s %.2f (the room: %.2f to %.2f)" % [s[0], s[4], s[1], s[2], s[3]])
			found += 0 if own else 1
			print("CUT %s %-9s box %s of %s  >  %-11s %4.0f %% of its floor, %.1f m high   %s" % ["own " if own else "!!  ", rows[i][0], str(g["c"]), str(g["s"]), r["id"], k * 100.0, minf(y1, b[2]) - maxf(y0, b[1]), "; ".join(sides)])
	# and the rooms that lie in no box at all: what no lamp shines on in them is as dark as the air's own light (`amb`) leaves it, and nothing shines back from their floors
	var none := PackedStringArray()
	for r: Dictionary in (plan.call("rooms") as Array):
		if r.get("open", false) or not zones.has(r["zone"]):
			continue
		var y0: float = (fr[r["zone"]] as Transform3D).origin.y + float(r["y"])
		var poly: PackedVector2Array = plan.call("world_poly", r, fr)
		var best := 0.0
		for i in rows.size():
			var b: Array = boxes[i]
			if (rows[i][1] as Dictionary).has("tried") or minf(y0 + float(r["h"]), b[2]) - maxf(y0, b[1]) < 0.35:
				continue
			var there := 0.0
			for q: PackedVector2Array in Geometry2D.intersect_polygons(poly, b[0]):
				there += _area(q)
			best = maxf(best, there / maxf(_area(poly), 0.01))
		if best < least:
			none.append(r["id"])
	print("in no box: %s" % ", ".join(none))
	print("cut_rooms: %d boxes, %d rooms cut that have no light of their own" % [rows.size(), found])
	quit(0)
	return true
