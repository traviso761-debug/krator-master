extends SceneTree
## A walker's crew (krator/combat/kmech_crew.gd; kits/mechs' seats, 2026-12-02): no one is drawn aboard; real people
## climb on and off, and a walker works only while a pilot who can act sits in its pilot's seat. PASS or FAIL per check.
##   godot --headless --path godot -s res://tests/mech_crew_test.gd

const PartyCombat := preload("res://krator/party/kparty_combat.gd")

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func flat0(_x: float, _z: float) -> float:
	return 0.0


func new_fight() -> Node:
	var c := PartyCombat.new()
	c.name = "Combat"
	root.add_child(c)
	c.setup(null, false)
	return c


func steps(combat: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		combat.call("step", 0.05)
		t += 0.05


## a person who fights: a figure on a KFightBody, enlisted on `side`
func person(combat: Node, who: String, at: Vector3, side: String) -> Node3D:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_male")
	var holder := Node3D.new()
	holder.name = who + "_holder"
	combat.add_child(holder)
	holder.position = at
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, who, Callable(self, "flat0"))
	combat.add_child(b)
	combat.call("add_body", b, side, 1.0, {"melee_atk": 55.0, "melee_def": 55.0, "dodge": 50.0, "toughness": 50.0})
	return b


func _initialize() -> void:
	var loader := KratorVehiclesLoader.new()
	loader.load_textures = false
	var spawner := KratorCaravanSpawner.new()

	# ---- the places aboard come from the export ----
	var lic := KCombatCreature.mech(loader, "iz_lictor", 0, Callable(self, "flat0"))
	var tur := KCombatCreature.mech(loader, "iz_turris", 0, Callable(self, "flat0"))
	var cat := KCombatCreature.mech(loader, "iz_catulus", 0, Callable(self, "flat0"))
	ok("a walker's places aboard come from its export", lic.crew != null and lic.crew.seats.size() == 1 and String(lic.crew.seats[0]["role"]) == "pilot" and bool(lic.crew.seats[0]["enclosed"]),
		"lictor %s" % [str(lic.crew.seats.map(func(s: Dictionary) -> String: return s["id"]) if lic.crew != null else "none")])
	var roles := {}
	for s_v: Variant in tur.crew.seats:
		roles[String((s_v as Dictionary)["role"])] = int(roles.get(String((s_v as Dictionary)["role"]), 0)) + 1
	ok("the Turris has its pilot, its gunners and its gallery crew", roles.get("pilot", 0) == 1 and roles.get("gunner", 0) == 3 and roles.get("rider", 0) == 5, str(roles))
	ok("a drone no one rides has no crew and works of itself", cat.crew == null and cat.powered)
	ok("a walker with an empty pilot's seat does not work", not lic.powered)
	# each seat is inside the walker's bounds (local), its board spot on the ground outside its footprint
	var bad := []
	for c: KCombatCreature in [lic, tur]:
		var aabb := AABB()
		var first := true
		for ch: Node in c.rig.get_children():
			if ch is MeshInstance3D:
				var bb := (ch as MeshInstance3D).get_aabb()
				bb.position += (ch as MeshInstance3D).position
				aabb = bb if first else aabb.merge(bb)
				first = false
		for s_v: Variant in c.crew.seats:
			var s: Dictionary = s_v
			if not aabb.grow(0.1).has_point((s["marker"] as Node3D).position):
				bad.append("%s %s in" % [c.pid, s["id"]])
			var bd: Vector3 = s["board"]
			if aabb.has_point(Vector3(bd.x, aabb.position.y + 0.1, bd.z)) and absf(bd.x) < aabb.size.x * 0.5:
				bad.append("%s %s board" % [c.pid, s["id"]])
	ok("each place is in the walker, its board spot beside it", bad.is_empty(), str(bad))

	# ---- the rule: no pilot, no walker ----
	var cf := new_fight()
	var walker := KCombatCreature.mech(loader, "iz_lictor", 0, Callable(self, "flat0"))
	var mule_a := KCombatCreature.fauna(spawner, "mule", Callable(self, "flat0"))
	var mule_b := KCombatCreature.fauna(spawner, "mule", Callable(self, "flat0"))
	for b: Node3D in [walker, mule_a, mule_b]:
		cf.add_child(b)
	walker.position = Vector3(0, 0, 0)
	mule_a.position = Vector3(12, 0, 0)
	mule_b.position = Vector3(-12, 0, 6)
	mule_b.who = "Mule 2"
	cf.call("add_creature", walker, "foe")
	cf.call("add_creature", mule_a, "party")
	cf.call("add_creature", mule_b, "party")
	var wf: Dictionary = cf.call("fighter", walker)
	var start := walker.position
	var x0 := int(cf.get("exchanges"))
	steps(cf, 6.0)
	ok("with no one in its seat it stands where it is and strikes nothing", walker.position.distance_to(start) < 0.01 and not walker.powered and walker.ap.current_animation.begins_with("kc_") == false,
		"moved %.2f m; powered %s; playing %s" % [walker.position.distance_to(start), walker.powered, walker.ap.current_animation])
	ok("... and is not standing for its side", not (cf.call("standing", "foe") as Array).has(walker))

	# the pilot walks to it (not to the mules) and climbs in
	var pilot := person(cf, "Pilot", walker.position + Vector3(-4, 0, -3), "foe")
	cf.call("order_board", [pilot], walker)
	var t := 0.0
	while t < 20.0 and walker.crew.pilot() != pilot:
		cf.call("step", 0.05)
		t += 0.05
	ok("the pilot walks to the board spot and climbs into the seat", walker.crew.pilot() == pilot and pilot.get_parent() == walker.crew.seats[0]["marker"], "after %.1f s; parent %s; out %s; at %s; spot %s; moving %s" % [t, pilot.get_parent().name if pilot.get_parent() else "none",
		((cf.call("fighter", pilot) as Dictionary)["ai"] as KCombatAI).out, pilot.global_position, walker.crew.board_spot(), pilot.get("moving")])
	steps(cf, 0.5)
	ok("with its pilot in the seat it works again", walker.powered)
	ok("the pilot sits in the seat, moving with the walker", pilot.get_parent() is Marker3D and pilot.position.distance_to(Vector3(0, -KMechCrew.SIT_HIPS, 0)) < 0.01)
	ok("no one fights the pilot aboard", not (cf.call("standing", "foe") as Array).has(pilot))
	steps(cf, 25.0)
	var struck := int(cf.get("exchanges")) - x0
	ok("the walker fights with its pilot aboard", struck > 0, "%d exchanges" % struck)

	# the pilot is killed (or knocked out) in the seat: the walker stops dead
	var pfr: Dictionary = cf.call("fighter", pilot)
	(pfr["stats"] as KCombatStats).blood_pool = 0.0
	steps(cf, 0.2)
	var at_down := walker.position
	var x1 := int(cf.get("exchanges"))
	ok("its pilot down, the walker stops", (pfr["ai"] as KCombatAI).out and not walker.powered)
	steps(cf, 4.0)
	ok("... where it was, striking no more", walker.position.distance_to(at_down) < 0.01 and not walker.ap.current_animation.begins_with("kc_"), "moved %.2f" % walker.position.distance_to(at_down))

	# another person takes the fallen pilot's place
	ok("the fallen pilot is taken off and laid beside it", cf.call("unboard", pilot) and walker.crew.pilot() == null and pilot.get_parent() == walker.get_parent())
	var second := person(cf, "Second", Vector3(3, 0, -4), "foe")
	cf.call("order_board", [second], walker)
	t = 0.0
	while t < 20.0 and walker.crew.pilot() != second:
		cf.call("step", 0.05)
		t += 0.05
	steps(cf, 0.2)
	ok("a new pilot climbs in and the walker works again", walker.crew.pilot() == second and walker.powered, "after %.1f s" % t)

	# a paralysed pilot cannot drive either
	var sfr: Dictionary = cf.call("fighter", second)
	(sfr["stats"] as KCombatStats).status.paralysed_s = 3.0
	steps(cf, 0.1)
	ok("a pilot who cannot act (paralysed) leaves it standing dead", not walker.powered)
	ok("NEGATIVE: the rule's check fails a pilot who can act", bool(cf.call("can_pilot", second)) == false and bool(cf.call("can_pilot", Node3D.new())) == true)

	# a rider or a gunner does not drive
	var cf2 := new_fight()
	var tw := KCombatCreature.mech(loader, "iz_turris", 0, Callable(self, "flat0"))
	cf2.add_child(tw)
	cf2.call("add_creature", tw, "party")
	var rider := Node3D.new()
	cf2.add_child(rider)
	var gid := tw.crew.board(rider, "gallery0")
	steps(cf2, 1.5)
	ok("a rider on a gallery does not drive the walker", gid == "gallery0" and not tw.powered)
	var drv := Node3D.new()
	cf2.add_child(drv)
	tw.crew.board(drv)
	steps(cf2, 1.5)
	ok("its pilot on the bridge does", tw.powered and tw.crew.pilot() == drv)
	ok("one climbs off to the ground beside it", tw.crew.leave(rider) and rider.get_parent() == cf2)
	steps(cf2, 1.5)
	ok("... and stands on the ground at its board spot", absf(rider.global_position.y) < 0.01 and tw.crew.seat("gallery0")["person"] == null, "y %.2f" % rider.global_position.y)

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
