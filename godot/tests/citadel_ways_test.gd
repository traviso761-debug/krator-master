extends SceneTree
## THE WAYS OF THE RESIDENTS (citadel/data/walk.json, made by citadel/tools/make_walk.py) AGAINST THE CITADEL AS IT IS BUILT: every line of the graph is walked by the
## body that will walk it, every place has a floor under it and room to stand, everybody's bed is there, and from the gate one gets to all of it.
##   python3 tools/harness.py lock --lane auto --stall 240 --desc "ways" -- godot --headless --path godot -s res://tests/citadel_ways_test.gd -- --no-gi [--verbose]
## (if it fails after a wall was moved: tools/walk_raw.gd, then make_walk.py)
const Plan := preload("res://citadel/cd_plan.gd")
const Audit := preload("res://krator/walk_audit.gd")
const FILE := "res://citadel/data/walk.json"
const R := 0.26              # half as wide as a person with the arms at the sides
const FOOT := 0.36
const TOP := 1.74

var host: Node3D = null
var a: RefCounted = null
var frame := 0
var passed := 0
var failed := 0
var verbose := false
var W := {}


func ok(name: String, faults: Array, n := 40) -> void:
	if faults.is_empty():
		passed += 1
		print("  ok   ", name)
		return
	failed += 1
	print("  FAIL %s (%d)" % [name, faults.size()])
	for q: String in faults.slice(0, faults.size() if verbose else n):
		print("         ", q)


func _initialize() -> void:
	verbose = OS.get_cmdline_user_args().has("--verbose")
	W = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


func at(i: int) -> Vector3:
	var q: Array = W["node"][i]
	return Vector3(q[0], q[1], q[2])


func zone_of(i: int) -> String:
	return str(W["zones"][int(W["node"][i][3])])


## a point in the axes of a zone, as the zone's own script writes it
func own(zone: String, p: Vector3) -> String:
	var q := Plan.frame(zone).affine_inverse() * p
	return "%s (%.2f, %.2f, %.2f)" % [zone, q.x, q.y, q.z]


static func thing(w: Dictionary) -> String:
	if w.is_empty() or (w["what"] as Dictionary).is_empty():
		return "?"
	var q: Dictionary = w["what"]
	return "%s at %s, %s" % [q.get("body", "?"), str((q.get("at", Vector3.ZERO) as Vector3).snappedf(0.01)), str((q.get("size", Vector3.ZERO) as Vector3).snappedf(0.01))]


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var space := host.get_viewport().get_world_3d().direct_space_state
	a = Audit.new()
	a.call("setup", space)
	a.call("skip_moving", host)
	_lines()
	_spots()
	_joined()
	_beds()
	print("citadel_ways: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true


func _lines() -> void:
	var hit: Array = []
	var air: Array = []
	var n := 0
	for e: Array in W["edge"]:
		if int(e[4]) == 1:      # (within a wall: nobody sees it)
			continue
		n += 1
		var p := at(int(e[0]))
		var q := at(int(e[1]))
		var z := zone_of(int(e[0]))
		var w: Dictionary = a.call("sweep", p, q, R, FOOT, TOP)
		if not w.is_empty():
			hit.append("%s to %s: %s" % [own(z, p), own(z, q), thing(w)])
			continue
		# and there is a floor under it all the way
		var d := p.distance_to(q)
		var m := int(ceil(d / 0.5))
		for i in range(1, m):
			var s := p.lerp(q, float(i) / m)
			var f: Dictionary = a.call("floor_at", s.x, s.z, s.y, 0.45, 0.6)
			if f.is_empty() or absf(float(f["y"]) - s.y) > 0.4:
				air.append("%s to %s: at %s %s" % [own(z, p), own(z, q), own(z, s), "nothing under it" if f.is_empty() else "the floor is %.2f m off" % (float(f["y"]) - s.y)])
				break
	print("  %d lines walked" % n)
	ok("nobody walks through anything", hit)
	ok("and everybody has a floor to walk on", air)


func _spots() -> void:
	var bad: Array = []
	var n := 0
	for nm: String in W["spots"]:
		for s: Array in W["spots"][nm]:
			n += 1
			var p := Vector3(s[0], s[1], s[2])
			var z := nm.get_slice(".", 0)
			if str(s[7]) == "at":
				var f: Dictionary = a.call("floor_at", p.x, p.z, p.y, 0.45, 0.6)
				if f.is_empty() or absf(float(f["y"]) - p.y) > 0.25:
					bad.append("%s %s: %s" % [nm, own(z, p), "no floor" if f.is_empty() else "the floor is %.2f m off" % (float(f["y"]) - p.y)])
				var w: Dictionary = a.call("stands", p, 0.2, FOOT, TOP)
				if not w.is_empty():
					bad.append("%s %s stands in %s" % [nm, own(z, p), thing(w)])
			# from the way to the spot nothing is between them
			var q := at(int(s[4]))
			if str(s[7]) == "at" and p.distance_to(q) > 0.05:
				var w: Dictionary = a.call("sweep", q, Vector3(p.x, q.y, p.z), 0.2, FOOT, TOP)
				if not w.is_empty():
					bad.append("%s %s is not come to from its way: %s" % [nm, own(z, p), thing(w)])
			elif str(s[7]) != "at" and Vector2(p.x - q.x, p.z - q.z).length() > 1.5:      # (across a dais, a takht, the edge of a bunk: then with nothing standing on it)
				var y := maxf(q.y, p.y - 0.1)
				var short := Vector3(q.x - p.x, 0.0, q.z - p.z).normalized()
				var w: Dictionary = a.call("sweep", Vector3(p.x, y, p.z) + short * 1.3, Vector3(q.x, y, q.z), 0.2, 0.5, TOP)
				if not w.is_empty() or Vector2(p.x - q.x, p.z - q.z).length() > 2.9:
					bad.append("%s %s: %.1f m from its way, %s" % [nm, own(z, p), Vector2(p.x - q.x, p.z - q.z).length(), thing(w)])
	print("  %d spots" % n)
	ok("every place has room for whoever it is for", bad)


func _joined() -> void:
	var up := PackedInt32Array()
	up.resize((W["node"] as Array).size())
	for i in up.size():
		up[i] = i
	var top := func(i: int) -> int:
		while up[i] != i:
			up[i] = up[up[i]]
			i = up[i]
		return i
	for e: Array in W["edge"]:
		up[top.call(int(e[0]))] = top.call(int(e[1]))
	var gate := 0
	for i in up.size():
		if at(i).distance_to(Vector3(0, -1.4, -4)) < at(gate).distance_to(Vector3(0, -1.4, -4)):
			gate = i
	var bad: Array = []
	for i in up.size():
		if top.call(i) != top.call(gate):
			bad.append(own(zone_of(i), at(i)))
	ok("from the gate one gets everywhere", bad)


func _beds() -> void:
	var have := {}
	for b: Dictionary in W["beds"]:
		have[b["room"]] = int(have.get(b["room"], 0)) + 1
	var bad: Array = []
	var n := 0
	for r: Dictionary in Plan.rooms():
		n += int(r.get("bed", 0))
		if int(have.get(r["id"], 0)) != int(r.get("bed", 0)):
			bad.append("%s: %d beds, the plan says %d" % [r["id"], int(have.get(r["id"], 0)), int(r.get("bed", 0))])
	print("  %d beds" % n)
	ok("every bed of the plan is one that somebody can get into", bad)
