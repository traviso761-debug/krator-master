extends SceneTree
## The rocket launcher as a carried weapon (krator/destruct/kdestruct_launcher_arm.gd), headless:
##   <godot> --headless --path godot --script res://tests/destruct/launcher_arm_test.gd
## It is an item that goes in the hands (two-handed) and leaves the figure's hands empty for the host to draw; with it in
## hand a look at the stone house fires a round that strikes where the look met the wall; without it, or reloading, it
## refuses (negatives); the heavy warhead fired by hand brings the house down. Needs the kit pack highlands-rustic.
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const STONE := "highlands-rustic:hl_rus_wynd_house_a#0"
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	KDestructLauncherArm.register_item()
	var it := KItems.get_item(KDestructLauncherArm.ITEM)
	ok("the launcher is an item held in two hands", KItems.equip_slots(KDestructLauncherArm.ITEM).has("hand_r") and KItems.hands(KDestructLauncherArm.ITEM) == 2 and float(it["kg"]) > 1.0)
	var inv := KInventory.new()
	inv.strength = 30.0
	inv.add(KDestructLauncherArm.ITEM, 1)
	inv.add("bread", 1)
	ok("in the pack it is not in hand (negative)", not KDestructLauncherArm.held(inv))
	var idx := -1
	for i in inv.body.size():
		if inv.body[i] != null and str((inv.body[i] as Dictionary)["id"]) == KDestructLauncherArm.ITEM:
			idx = i
	var eq: Dictionary = inv.equip_from("body", idx)
	ok("equipped, it is in hand", bool(eq.get("ok", false)) and KDestructLauncherArm.held(inv), str(eq))
	var hw := inv.held_want()
	ok("the figure's hands are left for the host to draw it (no prop to load)", hw["R"] == null and hw["L"] == null and bool(hw["both"]), str(hw))
	var city := KratorMultikitCity.new()
	city.load_textures = false
	city.only_protos[STONE] = true
	city.ensure_kit("highlands-rustic")
	if not city.protos.has(STONE):
		ok("the pack holds " + STONE, false, "missing: link godot/data/kits")
		_end()
		return
	KDestructParams.on = true
	var w := KDestructWorld.new()
	root.add_child(w)
	var b := KDestructible.new()
	w.add_child(b)
	b.take(STONE, city.protos[STONE], {"id": "stone", "xf": Transform3D()})
	w.buildings.append(b)
	var rk := KDestructRockets.new()
	root.add_child(rk)
	rk.dw = w
	var arm := KDestructLauncherArm.new()
	root.add_child(arm)
	arm.rockets = rk
	var fz := INF
	for ch: Dictionary in b.chunks:
		if String(ch["phase"]) == "wall" and float(ch["area"]) > 0.5 and (ch["aabb"] as AABB).position.y < b.lo_y + 1.0:
			fz = minf(fz, (ch["aabb"] as AABB).position.z)
	# her eye 18 m out and to the left, looking at a point of the wall 1.3 m up
	var eye := Vector3(-3.0, 1.6, fz - 18.0)
	var mark := Vector3(0.4, 1.3, fz)
	var d := (mark - eye).normalized()
	var at := arm.aim_point(eye, d)
	ok("the look meets the wall where it is aimed", at.distance_to(mark) < 0.4, "at %s, aimed at %s" % [str(at), str(mark)])
	var away := arm.aim_point(eye, Vector3(0.0, 0.05, -1.0).normalized())
	ok("a look away from the house meets nothing of it: a point far out (negative)", away.distance_to(eye) > KDestructLauncherArm.AIM_RANGE - 1.0, str(away))
	var down := arm.aim_point(eye, Vector3(0.0, -0.5, -1.0).normalized())
	ok("a look down meets the ground", absf(down.y) < 0.01 and down.distance_to(eye) < 5.0, str(down))
	var empty := KInventory.new()
	var r0 := arm.fire(empty, eye, d)
	ok("with no launcher in hand nothing fires (negative)", not bool(r0["ok"]) and rk.fired == 0, str(r0.get("why", "")))
	var n0 := b.standing_count()
	var r1 := arm.fire(inv, eye, d)
	ok("in hand, a round is fired from the tube's mouth on her shoulder", bool(r1["ok"]) and rk.fired == 1 and absf((r1["from"] as Vector3).distance_to(eye) - KDestructLauncherArm.MOUTH) < 0.1, str(r1))
	var r2 := arm.fire(inv, eye, d)
	ok("a second at once is refused while it is reloaded (negative)", not bool(r2["ok"]) and rk.fired == 1, str(r2.get("why", "")))
	_fly(w, rk, arm, 1.5)
	var s: Dictionary = rk.strikes[0] if rk.strikes.size() > 0 else {}
	ok("it strikes under the crosshair: where the look met the wall", s.get("building", "") == "stone" and (s["at"] as Vector3).distance_to(at) < 0.6, "struck %s, the look met %s" % [str(s.get("at", "-")), str(at)])
	ok("a hole warhead holes it; the house stands", not b.down and b.standing_count() < n0 and b.standing_count() > n0 / 2, "%d -> %d" % [n0, b.standing_count()])
	_fly(w, rk, arm, KDestructLauncherArm.RELOAD)
	ok("the warhead turns to heavy", arm.next_warhead() == "heavy")
	var r3 := arm.fire(inv, eye, (Vector3(-1.5, 1.6, fz) - eye).normalized())
	_fly(w, rk, arm, 2.0)
	ok("reloaded, a heavy round by hand brings the house down", bool(r3["ok"]) and b.down, "%s, %d standing" % [str(r3.get("why", "fired")), b.standing_count()])
	ok("and back to the hole warhead", arm.next_warhead() == "hole")
	# the crew-served launcher on its legs (KDestructRockets.make_launcher, the Ancients' prop): it keeps the prop's
	# contract, and its mouth is on the line from the pivot to the mark
	var mk := Vector3(3.0, 2.0, -20.0)
	var lw := KDestructRockets.make_launcher(Vector3(1.0, 0.0, 2.0), mk)
	var probs := KAncientLauncher.check_launcher(lw)
	var mouth_w: Vector3 = lw.get_meta("muzzle")
	var piv := Vector3(1.0, KAncientLauncher.AIM_Y, 2.0)
	var on_line := (mouth_w - piv).normalized().dot((mk - piv).normalized()) > 0.9999 and absf(mouth_w.distance_to(piv) + KAncientLauncher.MUZZLE_Z) < 0.01
	ok("the launcher on its legs is the Ancients', aimed: its mouth on the line to the mark", probs.is_empty() and on_line, "%s, mouth %s" % [str(probs), str(mouth_w)])
	var bad := KDestructRockets.make_launcher(Vector3.ZERO, mk)
	bad.get_node("Aim").free()
	ok("one without its Aim breaks the contract (negative)", not KAncientLauncher.check_launcher(bad).is_empty())
	lw.free()
	bad.free()
	w.queue_free()
	rk.queue_free()
	arm.queue_free()
	_end()


func _fly(w: KDestructWorld, rk: KDestructRockets, arm: KDestructLauncherArm, secs: float) -> void:
	var t := 0.0
	while t < secs:
		rk.step(0.02)
		w.step(0.02)
		arm.step(0.02, null, true, null, Vector3.ZERO, Vector3.FORWARD)
		t += 0.02


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
