extends SceneTree
## Whether people can walk every way Battered Port's sim sends them by, headless:
##   godot --headless --path godot --script res://tests/battered_port_ways_test.gd
## The streets, lanes, stairs and quays between the nodes of the sim's ways, and the ways looked up between those and the doors and
## standing places (battered_port/bp_legs.gd): along each there is a dry floor, no step higher than KTownFooting.STEP and nothing
## solid across it, by the town as it is built. The ways looked up belong to the town that is laid now, and every place somebody goes
## to has one. Where the check must fail (the line that ran over the sea, a kiln, a wall) it is shown to.
const Legs := preload("res://battered_port/bp_legs.gd")

var fails := 0
var passes := 0
var F: RefCounted


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## can one walk straight from one point to another
func _clear(a: Vector2, b: Vector2, ya: float = NAN, yb: float = NAN) -> bool:
	return F.call("clear", a, b, ya, yb, 0.0, F.STEP)


func _initialize() -> void:
	var scene: Node3D = (load("res://battered_port.tscn") as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	while scene.get("sim") == null:
		await process_frame
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	var sim: Node3D = scene.get("sim")
	F = sim.get("footing")
	_streets(sim)
	_ways(sim)
	_faults(sim)
	print("battered_port_ways_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _streets(sim: Node3D) -> void:
	var pts: PackedVector2Array = sim.get("nav_pts")
	var ys: PackedFloat32Array = sim.get("nav_y")
	var laid: Array = sim.get("laid")["ways"]
	var way: PackedInt32Array = sim.get("nav_way")
	var bad: Array = []
	var n := 0
	for i in pts.size():
		for e: Array in sim.get("nav_adj")[i]:
			var j: int = e[0]
			if j < i or str(e[2]).begins_with("hoist"):
				continue
			n += 1
			if not _clear(pts[i], pts[j], ys[i], ys[j]):
				bad.append("%s %s to %s" % [laid[way[i]]["id"] if way[i] >= 0 else str(e[2]), pts[i], pts[j]])
	ok("every stretch of the streets can be walked", bad.is_empty() and n > 900, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])


func _ways(sim: Node3D) -> void:
	var legs: RefCounted = sim.get("legs")
	ok("the ways to the doors and standing places were looked up in the town as it is laid", not legs.get("stale"), "else run tools/bake_battered_port_legs.gd")
	var P: Dictionary = sim.get("places")
	var pts: PackedVector2Array = sim.get("nav_pts")
	var bad: Array = []
	var off: Array = []                 # those that end at no node
	var none: Array = []                # places without: a way from the door for all, from their standing places for those out of doors
	var n := 0
	for id: String in P:
		var p: Dictionary = P[id]
		var y := float(p["y"])
		var lines: Array = p.get("ways", []) + ([p["way"]] if p.has("way") else [])
		var to: Array = p.get("ways_to", []) + ([p["way_to"]] if p.has("way") else [])
		if str(p["kind"]) != "raid" and (not p.has("way") or (bool(p["outdoor"]) and is_nan(y) and not (p["spots"] as Array).is_empty() and not p.has("ways"))):
			none.append(id)
		for k in lines.size():
			var line: PackedVector2Array = lines[k]
			n += 1
			if pts[to[k]].distance_to(line[-1]) > 0.01:
				off.append(id)
			for i in line.size() - 1:
				if not _clear(line[i], line[i + 1], y, y):
					bad.append("%s %s, %s to %s" % [id, p["key"], line[i], line[i + 1]])
					break
	ok("every way to a door or a standing place can be walked", bad.is_empty() and n > 2000, "%d of %d not%s" % [bad.size(), n, "".join(bad.slice(0, 12).map(func(s: String) -> String: return "; " + s))])
	ok("each ends on a street", off.is_empty(), "%d not: %s" % [off.size(), ", ".join(off.slice(0, 8))])
	ok("every place has one", none.is_empty(), "%d not: %s" % [none.size(), ", ".join(none.slice(0, 8))])


## what must not pass: the old straight line from the west boom tower over the harbour, the old passage to the vault over open water,
## a line through a pottery kiln, and through a villa's wall
func _faults(sim: Node3D) -> void:
	var P: Dictionary = sim.get("places")
	var L := {}
	for l: Dictionary in (sim.get("town") as RefCounted).call("_plan_lots"):
		L[l["id"]] = l
	var through := func(id: String) -> bool:
		var half := Vector2(0.0, float(L[id]["d"]) * 0.5 + 1.0)
		return _clear(sim.call("_lot_local", L[id], 0.0, half.y), sim.call("_lot_local", L[id], 0.0, -half.y))
	ok("a line over the harbour, one over the cave's water, one through a kiln and one through a villa are not",
		not _clear(Vector2(-57.0, 392.0), Vector2(-160.0, -120.0)) and not _clear(Vector2(-200.0, -60.0), Vector2(-245.0, -5.0)) and
		not through.call("rim:206") and not through.call("rim:10"), "rim:206 is an %s, rim:10 an %s" % [P["rim:206"]["key"], P["rim:10"]["key"]])
