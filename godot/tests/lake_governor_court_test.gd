extends SceneTree
## The governor's house in the lake towns: its forecourt is open to the player.
##   python3 tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/lake_governor_court_test.gd [-- <town> ...]
## In every lake town that has one (or those named), the scene's own player with the W key held: up the terrace's stair (or in off
## the ground where there is none), along the terrace to the gate, through it, over the court to the portico and the door, and back.
## On the way their feet are on the drawn floor, the hill nowhere over it; and the walls, the house and the office stop them.

const COURT := [[0.0, 13.8, 0.0], [0.0, 10.5, 0.075], [0.0, 8.0, 0.075], [-9.0, 8.0, 0.075], [-9.0, 1.5, 0.075], [-9.0, 5.5, 0.075],
	[0.0, 5.5, 0.075], [0.0, 1.2, 0.32], [0.0, -0.2, 0.32]]
const INTO := [["the gate's side wall", [-9.0, 8.0], [-9.0, 15.0]], ["the west wall", [-9.0, 8.0], [-17.0, 8.0]],
	["the office", [2.0, 6.0], [10.0, 6.0]], ["the house", [-9.0, 1.5], [-9.0, -5.0]]]
const NEAR := 0.25
const HAND := 0.10

var scene: Node3D = null
var walker: CharacterBody3D = null
var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var asked := OS.get_cmdline_user_args()
	scene = (load("res://xanadu_lake_town.tscn") as PackedScene).instantiate()
	scene.set("enable_crowd", false)
	root.add_child(scene)
	await process_frame
	scene.set_process(false)
	scene.set_physics_process(false)
	scene.set("walk_mode", true)
	walker = scene.get("walker")
	var towns: Dictionary = scene.get("towns_by_key")
	var walked := 0
	for key: String in towns:
		if not asked.is_empty() and not asked.has(key):
			continue
		var lots: Array = ((towns[key] as Dictionary).get("lots", []) as Array).filter(func(L: Dictionary) -> bool: return str(L["key"]) == "xa_governor")
		if lots.is_empty():
			continue
		if str(scene.get("current_key")) != key:
			scene.call("load_town", key)
		for i in 3:
			await physics_frame
		for L: Dictionary in (scene.get("town_lots") as Array).filter(func(l: Dictionary) -> bool: return str(l["key"]) == "xa_governor"):
			_court(L)
			walked += 1
	ok("there are governor's houses to walk to", walked > 0, "%d" % walked)
	print("lake_governor_court_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## a point of the lot's frame in the town
func _at(L: Dictionary, x: float, z: float, y := 0.0) -> Vector3:
	return Vector3(L["x"], L["y"], L["z"]) + Vector3(x, y, z).rotated(Vector3.UP, float(L["ry"]))


func _in(L: Dictionary, p: Vector3) -> Vector3:
	return (p - Vector3(L["x"], L["y"], L["z"])).rotated(Vector3.UP, -float(L["ry"]))


func _key(down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = KEY_W
	e.physical_keycode = KEY_W
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## the W key held until the player is at a point, or has had half as long again as it takes
func _go(to: Vector3) -> bool:
	var left := int(_level(to) / 6.0 * 60.0 * 1.5) + 60
	_key(true)
	while left > 0 and _level(to) > NEAR:
		scene.set("yaw", atan2(walker.global_position.x - to.x, walker.global_position.z - to.z))
		scene.call("_physics_process", 1.0 / 60.0)
		left -= 1
	_key(false)
	return _level(to) <= NEAR


func _level(to: Vector3) -> float:
	return Vector2(to.x - walker.global_position.x, to.z - walker.global_position.z).length()


func _set_down(p: Vector3) -> void:
	walker.global_position = p + Vector3.UP * 0.1
	walker.velocity = Vector3.ZERO
	for k in 40:
		scene.call("_physics_process", 1.0 / 60.0)


func _court(L: Dictionary) -> void:
	var id := str(L["id"])
	# the way up: the terrace's own (its stair, or level ground); the ground before the gate where the house has no terrace
	var way: Array = []          # [where, its height or NAN]
	var meta: Dictionary = (scene.get("town_root") as Node3D).get_meta("terrace_walk", {})
	for r: Dictionary in meta.get("access_routes", []):
		if str(r["id"]) == "solo " + id:
			for p: Vector3 in r["waypoints"]:
				way.append([p, NAN])
	var kind := "by its stair" if way.size() > 2 else "off the ground"
	if way.is_empty():
		var g := _at(L, 0.0, 17.0)
		way.append([Vector3(g.x, float(scene.call("height_at", g.x, g.z)), g.z), NAN])
	for c: Array in COURT:
		way.append([_at(L, c[0], c[1], c[2]), c[2] if c[1] < 13.0 else NAN])
	var back := way.duplicate()
	back.reverse()
	way.append_array(back.slice(1))
	var missed := PackedStringArray()
	_set_down(way[0][0])
	for w: Array in way.slice(1):
		var there := _go(w[0])
		var q := _in(L, walker.global_position)
		if not there:
			missed.append("stops at x %.1f z %.1f %.2f, on the way to x %.1f z %.1f" % [q.x, q.z, q.y, _in(L, w[0]).x, _in(L, w[0]).z])
			_set_down(w[0])
			continue
		for k in 20:
			scene.call("_physics_process", 1.0 / 60.0)
		q = _in(L, walker.global_position)
		if not is_nan(w[1]) and absf(q.y - float(w[1])) > HAND:
			missed.append("%.2f at x %.1f z %.1f, not %.2f" % [q.y, q.x, q.z, w[1]])
	ok("%s: the player gets %s through the gate, over the court to the door and back" % [id, kind], missed.is_empty(), "; ".join(missed.slice(0, 4)))
	var through := PackedStringArray()
	for t: Array in INTO:
		_set_down(_at(L, t[1][0], t[1][1], 0.075))
		if _go(_at(L, t[2][0], t[2][1])):
			through.append(str(t[0]))
	ok("%s: and its walls, office and house stop them" % id, through.is_empty(), "through " + ", ".join(through) if through else "")
