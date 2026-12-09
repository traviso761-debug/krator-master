extends SceneTree
## Kit doors lock and unlock (the owner, 2026-12-05; krator/kit_doors.gd): a portal the pack wrote `locked` comes shut and stays
## shut through toggle_entry, set_all_open and a rig that opens every door as it is made, until set_locked(entry, false);
## set_locked(entry, true) swings an open door to and keeps it there. An unlocked door in the same rig opens as before. Headless:
##   <godot> --headless --path godot --script res://tests/door/door_lock_test.gd
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func portal(id: String, x: float, locked: bool) -> Dictionary:
	var p := {"id": id, "pos": [x, 0.45, 3.87], "hinge": [x - 0.514, 0.45, 3.87], "yaw": 0, "sign": 1, "w": 1.029, "h": 2.02, "t": 0.08,
		"doorKind": "swing", "pair": false, "style": null, "explicit": true, "kind": "door"}
	if locked:
		p["locked"] = true
	return p


func run(rig: Dictionary, n := 60) -> void:
	for i in n:
		KratorKitDoors.tick(rig, 1.0 / 30.0)


func open_of(ent: Dictionary) -> float:
	return float(ent.get("open", 0.0))


func _initialize() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	# a house with two street doors: the shop's (unlocked) and the yard's (locked by the kit's record)
	var info := {"id": "house", "transform": Transform3D(Basis(), Vector3(5.0, 0.0, 0.0)), "lighting": {"portals": [
		portal("house.shop", -1.7, false), portal("house.yard", 1.7, true)]}}
	var rig := KratorKitDoors.create_rig(holder, "Locks")
	var added := KratorKitDoors.add_building_doors(rig, info, true)
	ok("both doors are made", added.size() == 2)
	var shop: Dictionary = added[0]
	var yard: Dictionary = added[1]
	ok("the pack's lock reaches the door", KratorKitDoors.is_locked(yard) and not KratorKitDoors.is_locked(shop))
	# toggling: the unlocked door opens (the fix), the locked one does not (the fault caught)
	KratorKitDoors.toggle_entry(shop)
	KratorKitDoors.toggle_entry(yard)
	run(rig)
	ok("an unlocked door opens on toggle", open_of(shop) > 0.99, str(open_of(shop)))
	ok("a locked door stays shut on toggle", open_of(yard) < 0.01, str(open_of(yard)))
	# opening every door leaves the locked one shut
	KratorKitDoors.set_all_open(rig, 0.0, true)
	KratorKitDoors.set_all_open(rig, 1.0, true)
	ok("set_all_open opens the unlocked door", open_of(shop) > 0.99, str(open_of(shop)))
	ok("set_all_open leaves the locked door shut", open_of(yard) < 0.01, str(open_of(yard)))
	# unlocking, then opening
	KratorKitDoors.set_locked(yard, false)
	KratorKitDoors.toggle_entry(yard)
	run(rig)
	ok("unlocked, the yard door opens", open_of(yard) > 0.99, str(open_of(yard)))
	# locking an open door swings it to and keeps it shut
	KratorKitDoors.set_locked(yard, true)
	run(rig)
	ok("locking an open door shuts it", open_of(yard) < 0.01, str(open_of(yard)))
	KratorKitDoors.toggle_entry(yard)
	run(rig)
	ok("locked again, it stays shut", open_of(yard) < 0.01, str(open_of(yard)))
	# a rig that opens every door as it is made leaves a locked one shut
	var wide := KratorKitDoors.create_rig(holder, "OpenAll")
	wide["open_all"] = true
	var w_added := KratorKitDoors.add_building_doors(wide, info, true)
	ok("an open-all rig makes the unlocked door open", w_added.size() == 2 and open_of(w_added[0]) > 0.99, str(open_of(w_added[0])))
	ok("an open-all rig makes the locked door shut", w_added.size() == 2 and open_of(w_added[1]) < 0.01, str(open_of(w_added[1])))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
