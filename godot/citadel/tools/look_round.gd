extends SceneTree
## WHAT NOBODY SHOULD SEE, all over the citadel: the back of a face (a slab without its underside, a jar with one skin, a wall drawn for the next room), and out of the
## house through a crack. krator/look_audit.gd does the looking, with rays, at the very triangles that are drawn; this stands it wherever one of the household ever walks.
## The whole citadel at once is more than this machine holds: a few zones at a time (whatever they see is built with them).
##   python3 tools/harness.py lock --lane auto --stall 90 --desc "backs of things" -- godot --headless --path godot -s res://citadel/tools/look_round.gd -- --no-gi --no-people
## A back is only counted when what one sees through it stands well behind it (`_instead`): that is written after each find.
##     --zones=kitchen,under [--only=kitchen] [--rays=1.0 (millions a room)] [--cells=<float32 x y z of every place one can stand on>] [--least=20 (rays in a million)] [--holes]
const Look := preload("res://krator/look_audit.gd")
const Plan := preload("res://citadel/cd_plan.gd")

var host: Node = null
var n := 0
var opt := {}


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var q := a.trim_prefix("--").split("=", true, 1)
			opt[q[0]] = q[1] if q.size() > 1 else "1"
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _process(_dt: float) -> bool:
	n += 1
	if n < 3:
		return false
	_go()
	quit(0)
	return true


func _go() -> void:
	var t := Time.get_ticks_msec()
	var zones: Dictionary = host.get("zones")
	var L := Look.new()
	var names := {}
	for d: String in ["_m", "_two"]:
		var made: Variant = (host.get("mats") as Object).get(d)
		if made is Dictionary:
			for k: String in made:
				if made[k] is Material:
					names[(made[k] as Material).get_instance_id()] = k
	var stuff := func(m: Material) -> String: return "" if m == null else str(names.get(m.get_instance_id(), m.resource_name))
	for id: String in zones:
		var top: Node = zones[id]
		L.add(id, top, func(g: Node) -> bool:
			var path := str(top.get_path_to(g))
			return not (path.contains("Under") and id != "under") and not path.contains("Shade") and ((g as VisualInstance3D).layers & 0xFFFFF) != 0, stuff)
	print("%d zones, %.1f million triangles in %.1f s" % [zones.size(), L.tris / 1e6, (Time.get_ticks_msec() - t) / 1000.0])
	# where one can stand: the household's own ways, or every half metre
	var rooms: Array = Plan.rooms()
	var by := {}      # room -> its eyes
	var pts := PackedVector3Array()
	if opt.has("cells"):
		pts = FileAccess.get_file_as_bytes(str(opt["cells"])).to_vector3_array()
	else:
		var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/walk.json"))
		for q: Array in w["node"]:
			pts.append(Vector3(q[0], q[1], q[2]))
		for k: String in w["spots"]:
			for q: Array in w["spots"][k]:
				pts.append(Vector3(q[0], q[1], q[2]))
	var known: Array = []
	for r: Dictionary in rooms:      # (outlines and floors are in the plan's own metres)
		known.append([r["id"], r["zone"], r["poly"], float(r["y"]) - float(r.get("deep", 0.0)), float(r["h"]) + float(r.get("deep", 0.0)), bool(r.get("open", false))])
	for p: Vector3 in pts:
		for r: Array in known:
			if p.y > float(r[3]) - 0.9 and p.y < float(r[3]) + float(r[4]) and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r[2]):
				if zones.has(r[1]):
					if not by.has(r[0]):
						by[r[0]] = [r[1], PackedVector3Array(), r[5], r[2]]
					by[r[0]][1].append(p)
				break
	# the doors to what is not built
	var gone: Array = []
	for l: Array in Plan.LINKS:
		var a := str(l[0]).get_slice(".", 0)
		var b := str(l[1]).get_slice(".", 0)
		if not zones.has(a) or not zones.has(b):
			gone.append([Vector2(l[2], l[3]), float(l[4]) * 0.5 + 0.7])
	var only: PackedStringArray = str(opt.get("only", "")).split(",", false)
	var million := float(opt.get("rays", "1.0")) * 1e6
	var least := float(opt.get("least", "20"))
	var all := {}
	for at: String in by:
		var zn: String = by[at][0]
		if not only.is_empty() and not only.has(zn) and not only.has(at):
			continue
		var cells: PackedVector3Array = by[at][1]
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([at, 7])
		var eyes := PackedVector3Array()
		var want := clampi(int(million / 64.0), 256, 200000)
		for i in want:
			var p := cells[rng.randi() % cells.size()]
			eyes.append(p + Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(1.45, 1.72), rng.randf_range(-0.1, 0.1)))
		var open: bool = by[at][2]
		var ids: Array = zones.keys()
		var got: Array = L.look(ids, eyes, 64, hash(at), opt.has("holes"))
		var ground: PackedVector2Array = by[at][3]
		got = got.filter(func(q: Dictionary) -> bool:
			if open and q["what"] == "nothing":      # (under the open sky only what falls through the ground is a hole)
				var way: Vector3 = q["d"]
				if way.y > -0.3:
					return false
				var foot: Vector3 = (q["eye"] as Vector3) + way * (1.6 / -way.y)
				if not Geometry2D.is_point_in_polygon(Vector2(foot.x, foot.z), ground):
					return false
			if q["what"] != "nothing":      # (the outsides of the houses are drawn to be seen from outside; whoever stands in a room looks through their backs, at the day)
				if not open and str(q.get("id", "")) in ["shells", "walls", "land"]:
					return false
				return q["what"] != "back" or float(_instead(L, q["p"], q["d"])[0]) > float(opt.get("behind", "0.7"))
			for g: Array in gone:
				var e: Vector3 = q["eye"]
				var d: Vector3 = q["d"]
				var f := Vector2(d.x, d.z)
				if f.length() < 0.05:
					continue
				var s := ((g[0] as Vector2) - Vector2(e.x, e.z)).dot(f) / f.length_squared()
				if s > 0.0 and (Vector2(e.x, e.z) + f * s).distance_to(g[0]) < float(g[1]):
					return false
			return true)
		var rays := float(eyes.size() * 64)
		var inv: Transform3D = Plan.frame(zn).affine_inverse()
		for q: Dictionary in L.gathered(got.filter(func(q: Dictionary) -> bool: return q["what"] != "inside")):
			var nm: Array = L.names[q["who"]]
			var part := float(q["n"]) / rays * 1e6
			if int(q["n"]) < 3 or part < least:
				continue
			var p3: Vector3 = inv * (q["p"] as Vector3)
			var e3: Vector3 = inv * (q["eye"] as Vector3)
			var k := "%s %s/%s" % ["back of" if q["what"] == "back" else "NOTHING beside", nm[0], nm[1]]
			if not all.has(k):
				all[k] = [0.0, 0, {}, [], INF]
			all[k][0] += part
			all[k][1] += 1
			all[k][2][at] = true
			if (all[k][3] as Array).size() < 4 or float(q["near"]) < float(all[k][4]):
				var line := "%s (%.2f, %.2f, %.2f) from (%.2f, %.2f, %.2f)" % [at, p3.x, p3.y, p3.z, e3.x, e3.y, e3.z]
				if q["what"] == "back":
					var i: Array = _instead(L, q["p"], q["d"])
					line += " sees %s +%.1f" % [i[1], minf(float(i[0]), 999.0)]
				if float(q["near"]) < float(all[k][4]):
					all[k][4] = q["near"]
					(all[k][3] as Array).push_front(line)
				else:
					(all[k][3] as Array).append(line)
				if (all[k][3] as Array).size() > 4:
					(all[k][3] as Array).resize(4)
		var inside := {}
		for q: Dictionary in got:
			if q["what"] == "inside":
				var nm: Array = L.names[q["who"]]
				var k := "%s/%s" % [nm[0], nm[1]]
				if not inside.has(k):
					inside[k] = [0, inv * (q["eye"] as Vector3)]
				inside[k][0] += 1
		for k: String in inside:
			if int(inside[k][0]) * 1000 > want:
				print("  %s: one stands inside %s, %d of %d times, at (%.2f, %.2f, %.2f)" % [at, k, inside[k][0], want, inside[k][1].x, inside[k][1].y, inside[k][1].z])
	var keys: Array = all.keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return float(all[a][0]) > float(all[b][0]))
	for k: String in keys:
		print("%7.0f  %s: %d places in %d rooms, %.1f m: %s" % [all[k][0], k, all[k][1], (all[k][2] as Dictionary).size(), all[k][4], " | ".join(all[k][3])])
	print("look_round: %d kinds of faults, %.1f million rays, %.1f s" % [keys.size(), L.rays / 1e6, (Time.get_ticks_msec() - t) / 1000.0])


## what one sees instead of a face that turns its back: [how far behind it, what]
func _instead(L: Look, p: Vector3, d: Vector3) -> Array:
	var from := p - d * 0.03      # (two walls drawn back to back in one plane are a wall)
	for k in 24:
		var hit: Array = L._first(from, d)
		if hit.is_empty():
			break
		var g: Dictionary = L._g[hit[1]]
		var run: int = L._run(hit[1], int(hit[2]))
		var f: PackedVector3Array = g["f"]
		var b := int(hit[2]) * 3
		from += d * (float(hit[0]) + 0.002)
		if (g["two"] as PackedByteArray)[run] == 1 or (f[b + 1] - f[b]).cross(f[b + 2] - f[b]).dot(d) >= 0.0:
			var nm: Array = L.names[(g["who"] as PackedInt32Array)[run]]
			return [p.distance_to(from), "%s/%s" % [nm[0], nm[1]]]
	return [INF, "the sky"]
