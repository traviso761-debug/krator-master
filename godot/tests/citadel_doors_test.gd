extends SceneTree
## THE DOORS OF THE CITADEL (cd_doors.gd): is there one in every doorway the plan has, does it fill it, does it open for whoever walks at it and shut behind them, does it answer to [E] from
## either side; do its leaves stand clear of walls and furniture when they are open; and is what lies behind a shut one put away.
##   python3 tools/harness.py lock --lane auto --stall 120 -- godot --headless --path godot --script res://tests/citadel_doors_test.gd -- --no-gi --no-people
## (the whole citadel; about a minute and a half)
const Plan := preload("res://citadel/cd_plan.gd")
const Doors := preload("res://citadel/cd_doors.gd")
var passed := 0
var failed := 0
var host: Node3D = null
var doors: Node3D = null
var n := 0


func ok(name: String, cond: bool, why: Variant = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	host = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(host)


## (what a body is changed to is there for a ray only when physics has stepped: a stage a dozen frames)
func _process(_dt: float) -> bool:
	n += 1
	if n < 5:
		return false
	if n == 5:
		host.set_process(false)
		doors = host.get("doors")
		ok("there are doors", doors != null)
		if doors != null:
			_there()
			_all(0.0)
	if doors != null and n < 80:
		match n:
			20:
				_shut()
			21:
				_all(0.4)
			35:
				_clear(0.4)
				_all(0.7)
			50:
				_clear(0.7)
				_all(1.0)
			65:
				_clear(1.0)
				var l: Array = stuck.values()
				ok("open leaves stand in nothing", l.is_empty(), "%d:\n         %s" % [l.size(), "\n         ".join(l)])
				_walked()
				_hand()
				_hidden()
		if n < 66:
			return false
	print("citadel_doors: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true


func _list() -> Array:
	return doors.get("list")


static func _nm(d: Dictionary) -> String:
	return "%s-%s" % [d["a"], d["b"]]


# ------------------------------------------------------------------ is there one everywhere
func _there() -> void:
	var have := {}
	for d: Dictionary in _list():
		have[int(d["i"])] = true
	var missing: Array = []
	var want := 0
	for i in Plan.LINKS.size():
		var l: Array = Plan.LINKS[i]
		if not str(l[6]) in ["door", "secret"] or Doors._named(str(l[0]), str(l[1]), Doors.OWN):
			continue
		want += 1
		if not have.has(i):
			missing.append("%s-%s" % [l[0], l[1]])
	print("  %d doors, of %d doorways in the plan; without: %s" % [have.size(), want, ", ".join(missing)])
	ok("every doorway of the plan has its door", missing.is_empty(), missing)
	var faceless: Array = []
	for d: Dictionary in _list():
		for r: String in [d["a"], d["b"]]:
			if not Doors.FACE.has(r) and not r in faceless:
				faceless.append(r)
	ok("every room has given its door a face", faceless.is_empty(), faceless)
	var alone: Array = _list().filter(func(d: Dictionary) -> bool: return not d["whole"]).map(_nm)
	ok("what lies behind each of them has been drawn", alone.is_empty(), alone)
	var low: Array = []
	for d: Dictionary in _list():
		if float(d["hl"]) < 1.99 or float(d["hw"]) < 0.36:
			low.append("%s %.2f x %.2f" % [_nm(d), float(d["hw"]) * 2.0, d["hl"]])
	ok("one can go through each upright", low.is_empty(), low)


# ------------------------------------------------------------------ does it fill its doorway; do its leaves stand free
func _all(e: float) -> void:
	for d: Dictionary in _list():
		doors.call("_stand", d, e)


func _shut() -> void:
	var space := host.get_world_3d().direct_space_state
	var holes: Array = []
	for d: Dictionary in _list():
		var xf: Transform3D = d["xf"]
		var hw: float = d["hw"]
		for y: float in [0.35, 1.2, float(d["hl"]) - 0.15]:
			for j in 7:
				var x := lerpf(-hw - 0.10, hw + 0.10, j / 6.0)
				var q := PhysicsRayQueryParameters3D.create(xf * Vector3(x, y, float(d["zh"]) + 0.30), xf * Vector3(x, y, float(d["zh"]) - 0.30))
				q.hit_from_inside = true
				if space.intersect_ray(q).is_empty():
					holes.append("%s at %.2f, %.2f" % [_nm(d), x, y])
	ok("a shut door shuts", holes.is_empty(), "%d: %s" % [holes.size(), ", ".join(holes.slice(0, 12))])


var stuck := {}
func _clear(e: float) -> void:
	var space := host.get_world_3d().direct_space_state
	for d: Dictionary in _list():
		var high := minf(float(d["hl"]) * 0.94, 2.9)      # (under the lintel of a wall that leans, its solids are coarser than it is)
		for h: Array in d["at"]:
			if float(h[1]) == 0.0:
				continue
			var wide := Doors._swing(d)
			var bad := 0
			var where := Vector3.ZERO
			for i in 5:      # (in the leaf's own middle plane, from its axis to its edge)
				for j in 4:
					var p := (h[0] as Node3D).global_transform * Vector3(-float(h[1]) * wide * (0.12 + 0.84 * i / 4.0), lerpf(0.16, high, j / 3.0), 0.0)
					var q := PhysicsPointQueryParameters3D.new()
					q.position = p
					for hit: Dictionary in space.intersect_point(q, 4):
						if not hit["collider"] is AnimatableBody3D:
							bad += 1
							where = (d["xf"] as Transform3D).affine_inverse() * p
							break
			if bad > 1:
				stuck[_nm(d)] = "%s open by %.1f: %d of 20 points, one at x %.2f y %.2f z %.2f (half %.2f, W %.2f, zh %.2f, free %.2f..%.2f%s)" % [_nm(d), e, bad, where.x, where.y, where.z, d["hw"], d["W"], d["zh"], d["z0"], d["z1"],
					", folded" if d["fold"] else ""]


## one is in the room before the door
func _there_is(d: Dictionary) -> void:
	(host.get("walker") as Node3D).global_position = d["mid"]
	(host.get("cam") as Camera3D).global_position = d["mid"]
	host.set("active", "")
	host.call("_enter", d["za"], true)


# ------------------------------------------------------------------ one walks at it, and through, and away
func _walked() -> void:
	host.set("walk_mode", true)
	host.set("sim_hour", 23.0)      # (no door stands open by itself)
	var w: Node3D = host.get("walker")
	var hit: Array = []
	var left: Array = []
	for d: Dictionary in _list():
		if not d["whole"]:
			continue
		_there_is(d)
		for way: float in ([1.0] if d["jib"] else [1.0, -1.0]):      # (a hidden one opens by itself only for whoever comes from behind)
			d["hand"] = 0
			d["held"] = 0.0
			d["since"] = 9.0
			doors.call("_stand", d, 0.0)
			d["to"] = 0.0
			var xf: Transform3D = d["xf"]
			var dt := 1.0 / 60.0
			var z := -3.4
			w.global_position = xf * Vector3(0.0, 0.02, float(d["zh"]) + z * way)
			doors.set("_was", w.global_position)
			var worst := 1.0
			while z < 3.4:
				z += 1.43 * dt
				w.global_position = xf * Vector3(0.0, 0.02, float(d["zh"]) + z * way)
				doors.call("step", dt)
				if absf(z) < 0.45:
					worst = minf(worst, float(d["e"]))
			if worst < 0.36:
				hit.append("%s %s %.2f" % [_nm(d), "in" if way < 0.0 else "out", worst])
			for i in 60 * 7:
				doors.call("step", dt)
			if float(d["e"]) > 0.0:
				left.append("%s %.2f" % [_nm(d), d["e"]])
	ok("whoever walks at a door finds it open", hit.is_empty(), "%d: %s" % [hit.size(), ", ".join(hit.slice(0, 14))])
	ok("and it shuts behind them", left.is_empty(), "%d: %s" % [left.size(), ", ".join(left.slice(0, 14))])


# ------------------------------------------------------------------ the hand
func _hand() -> void:
	var none: Array = []
	var stays: Array = []
	var w: Node3D = host.get("walker")
	for d: Dictionary in _list():
		if not d["whole"]:
			continue
		var uses: Array = d["uses"]
		_there_is(d)
		w.global_position = (d["xf"] as Transform3D) * Vector3(0.0, 0.02, float(d["zh"]) + (1.5 if d["jib"] else Doors._swing(d) + 0.75))
		doors.set("_was", w.global_position)
		doors.call("step", 0.016)
		if uses.is_empty() or str(uses[0]["prompt"]) != ("Push at the wall" if d["jib"] else "Open the door") or float(uses[0]["reach"]) < w.global_position.distance_to(d["mid"]) - 1.1:
			none.append(_nm(d))
			continue
		(uses[0]["act"] as Callable).call({})
		for i in 90:
			doors.call("step", 1.0 / 60.0)
		var open := float(d["e"])
		var says := str(uses[-1]["prompt"])
		(uses[-1]["act"] as Callable).call({})
		for i in 90:
			doors.call("step", 1.0 / 60.0)
		if open < 1.0 or says != "Shut the door" or float(d["e"]) > 0.0:
			stays.append("%s %.2f %s %.2f" % [_nm(d), open, says, d["e"]])
	ok("[E] is offered at every door", none.is_empty(), none)
	ok("[E] opens it, and shuts it", stays.is_empty(), "%d: %s" % [stays.size(), ", ".join(stays.slice(0, 10))])


# ------------------------------------------------------------------ what is behind a shut door is put away, and is there when it opens
func _hidden() -> void:
	var zones: Dictionary = host.get("zones")
	for d: Dictionary in _list():
		d["hand"] = 0
		d["held"] = 0.0
		d["to"] = 0.0
		doors.call("_stand", d, 0.0)
	var z: Node3D = zones["spine"]
	(host.get("walker") as Node3D).global_position = z.transform * Vector3(0.0, 0.02, 0.0)
	(host.get("cam") as Camera3D).global_position = z.transform * Vector3(0.0, 1.65, 0.0)
	host.set("active", "")
	host.call("_enter", "spine", true)
	var there := func(id: String) -> bool: return (zones[id] as Node3D).visible
	var six := ["decree", "waiting", "wheel", "divan"]      # (from the Feast an arch leads into it, and from the Court of Cups)
	var seen: Array = six.filter(there)
	ok("in the Long Passage nothing is drawn behind shut doors", seen.is_empty(), seen)
	for d: Dictionary in _list():
		if _nm(d) in ["wheel.gold-spine.mid", "spine.mid-wheel.gold"]:
			doors.call("_stand", d, 0.02)
	host.call("_show_neighbours", host.call("eye_at"))
	ok("and as soon as one is ajar the room behind it is", there.call("wheel") and not there.call("divan"), six.filter(there))
