extends SceneTree
## Kit doors send the audio design's events as they move (krator/kit_doors.gd `_cross`): `door.opened` as a door leaves
## shut, `door.closed` as it comes to shut, to rig["on_event"]; nothing without one. Headless:
##   <godot> --headless --path godot --script res://tests/destruct/door_events_test.gd
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	# a wynd house's front door (highlands-rustic's pack record)
	var info := {"id": "wynd", "transform": Transform3D(Basis(), Vector3(5.0, 0.0, 0.0)), "lighting": {"portals": [
		{"id": "hl_rus_wynd_house_a@0,0.0", "pos": [-1.7, 0.45, 3.87], "hinge": [-2.214, 0.45, 3.87], "yaw": 0, "sign": 1, "w": 1.029,
			"h": 2.02, "t": 0.08, "doorKind": "swing", "pair": false, "style": null, "explicit": true, "kind": "door"}]}}
	# negative first: a rig with no listener moves its door and nothing breaks
	var quiet := KratorKitDoors.create_rig(holder, "Quiet")
	var q_added := KratorKitDoors.add_building_doors(quiet, info, true)
	KratorKitDoors.toggle_entry(q_added[0])
	for i in 60:
		KratorKitDoors.tick(quiet, 1.0 / 30.0)
	ok("a rig with no listener opens its door as before", float((q_added[0] as Dictionary)["open"]) > 0.99)
	var rig := KratorKitDoors.create_rig(holder, "Heard")
	var events: Array = []
	rig["on_event"] = func(ev: String, did: String, at: Vector3) -> void: events.append([ev, did, at])
	var added := KratorKitDoors.add_building_doors(rig, info, true)
	ok("the house's door is made", added.size() == 1)
	var ent: Dictionary = added[0]
	KratorKitDoors.toggle_entry(ent)
	for i in 60:
		KratorKitDoors.tick(rig, 1.0 / 30.0)
	ok("opening sends door.opened once, with the door's id and place", events.size() == 1 and events[0][0] == "door.opened" and events[0][1] == "wynd_d0"
		and (events[0][2] as Vector3).distance_to(Vector3(3.3, 0.45, 3.87)) < 1.5, str(events))
	KratorKitDoors.toggle_entry(ent)
	for i in 8:
		KratorKitDoors.tick(rig, 1.0 / 30.0)
	ok("half shut, nothing more is sent", events.size() == 1, str(events.map(func(e): return e[0])))
	for i in 60:
		KratorKitDoors.tick(rig, 1.0 / 30.0)
	ok("shut, door.closed is sent", events.size() == 2 and events[1][0] == "door.closed", str(events.map(func(e): return e[0])))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
