extends SceneTree
## The interaction contract and what rides on it (krator/interact/*.gd, krator/quest/kquest_run.gd; 2026-12-17), headless,
## each check with a negative beside it:
##   python tools/harness.py lock --lane auto --stall 60 -- godot --headless --path godot --script res://tests/kinteract_test.gd
##  - the picker takes the lowest score; an interactable is offered within reach and ahead, not behind or past its reach
##  - gates: a strength gate refuses the weak and lets the strong through; a lock refuses without its key, opens with it,
##    and hands a lockpick to the host's picking
##  - lockpicking: turned at the pin's spot it opens; forced far off it the pick breaks; the spot is the lock's own
##  - loot: a container's roll is the same on every load; what does not fit stays in it
##  - carry and throw: a crate is lifted, held to the hand and thrown at the strength's speed; a too-heavy one is not
##  - the action map: E and X by default, a rebinding saved and loaded, reset to the default
##  - the quest runtime on Pinnacle Rock's hooks: accepted, stepped by reaching each place, the delivery held until the
##    goods are carried, the reward paid once

const KI := preload("res://krator/interact/kinteract.gd")
const KInteractableS := preload("res://krator/interact/kinteractable.gd")
const KLockS := preload("res://krator/interact/klock.gd")
const KLootS := preload("res://krator/interact/kloot.gd")
const KCarryS := preload("res://krator/interact/kcarry.gd")
const KInputS := preload("res://krator/interact/kinput.gd")
const KQuestRunS := preload("res://krator/quest/kquest_run.gd")
const KQuestHooksS := preload("res://krator/quest/kquest_hooks.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KItems := preload("res://krator/items/kitems.gd")

var fails := 0
var frame := 0
var crate: RigidBody3D = null
var carry: RefCounted = null
var hold_at := Vector3(0, 1.4, 1.0)


class Hud extends RefCounted:
	var toasts: Array = []
	func show_toast(t: String, b: String, _d := 4.0) -> void:
		toasts.append([t, b])


func _ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if not c:
		fails += 1


func _initialize() -> void:
	pass


func _run() -> void:
	_picker()
	_gates_and_locks()
	_pick_model()
	_loot()
	_input()
	_quest()
	_carry_setup()


func _mark(arr: Array, v: Variant) -> bool:
	arr.append(v)
	return true


func _ctx(viewer: Vector3, fwd: Vector3, extra := {}) -> Dictionary:
	return KI.ctx(viewer, fwd, {}, extra)


func _node(pos: Vector3) -> Node3D:
	var n: Node3D = KInteractableS.new()
	root.add_child(n)
	n.global_position = pos
	return n


func _picker() -> void:
	var P := KI.Picker.new()
	var hits := []
	P.add("a", func(_c: Dictionary) -> Dictionary: return KI.cand("a", 2.0, "A", "", func(_c2: Dictionary) -> bool: return _mark(hits, "a")))
	P.add("b", func(_c: Dictionary) -> Array: return [KI.cand("b", 1.0, "B", "sub", func(_c2: Dictionary) -> bool: return _mark(hits, "b")), {}])
	P.add("none", func(_c: Dictionary) -> Dictionary: return {})
	var c := _ctx(Vector3.ZERO, Vector3(0, 0, -1))
	var pr := P.prompt(c)
	_ok(pr["prompt"] == "B" and pr["sub"] == "sub" and P.interact(c) and hits == ["b"], "the picker takes the lowest score and acts on it (%s, %s)" % [str(pr), str(hits)])
	var n: Node3D = _node(Vector3(0, 0, -2.0))
	n.set("prompt", "Ring the Bell")
	var NP := KI.nodes_provider(self)
	var ahead: Array = NP.call(_ctx(Vector3.ZERO, Vector3(0, 0, -1)))
	var behind: Array = NP.call(_ctx(Vector3(0, 0, 0.5), Vector3(0, 0, 1)))
	var far: Array = NP.call(_ctx(Vector3(0, 0, 4.0), Vector3(0, 0, -1)))
	_ok(ahead.size() == 1 and str(ahead[0]["prompt"]) == "Ring the Bell", "an interactable 2 m ahead is offered (%d)" % ahead.size())
	_ok(behind.is_empty() and far.is_empty(), "(negative) behind the viewer or past its reach it is not (%d, %d)" % [behind.size(), far.size()])
	n.queue_free()


func _gates_and_locks() -> void:
	var hud := Hud.new()
	var weak := KInventory.new(10.0)
	var strong := KInventory.new(40.0)
	var n: Node3D = _node(Vector3(0, 0, -1.5))
	n.set("gates", {"strength": 30})
	var did := []
	n.set("act", func(_c: Dictionary) -> bool: return _mark(did, 1))
	var r_weak := bool(n.call("interact", _ctx(Vector3.ZERO, Vector3(0, 0, -1), {"inv": weak, "hud": hud})))
	var r_strong := bool(n.call("interact", _ctx(Vector3.ZERO, Vector3(0, 0, -1), {"inv": strong, "hud": hud})))
	_ok(r_strong and did.size() == 1, "a strength gate of 30 lets strength 40 through")
	_ok(not r_weak and hud.toasts.size() == 1 and str(hud.toasts[0][1]).contains("strength"), "(negative) and refuses strength 10, saying why (%s)" % str(hud.toasts))
	n.set("gates", {})
	KLockS.register_items()
	var L := KLockS.make("door:test_cellar", "", 40.0)
	n.set("lock", L)
	var inv := KInventory.new(15.0)
	var c := _ctx(Vector3.ZERO, Vector3(0, 0, -1), {"inv": inv, "hud": hud})
	var no_key := bool(n.call("interact", c))
	_ok(not no_key and bool(L["locked"]) and str(n.call("_prompt_now", c)) == "Locked", "(negative) locked, no key and no pick: refused, still locked")
	inv.add(KLockS.PICK_ITEM, 2)
	var picked := []
	c["on_lockpick"] = func(l: Dictionary) -> bool: return _mark(picked, l["id"])
	var by_pick := bool(n.call("interact", c))
	_ok(by_pick and picked == ["door:test_cellar"] and bool(L["locked"]), "with a lockpick the host's picking starts (%s), the lock still shut" % str(picked))
	inv.add(KLockS.key_item(L), 1)
	_ok(str(n.call("_prompt_now", c)) == "Unlock" and bool(n.call("interact", c)) and not bool(L["locked"]), "with its key it opens")
	n.set("lock", {})
	n.set("readable", {"title": "Stele", "body": "The ferry runs at the third bell."})
	hud.toasts.clear()
	n.call("interact", c)
	_ok(hud.toasts.size() == 1 and str(hud.toasts[0][0]) == "Stele", "a readable is shown on the HUD (%s)" % str(hud.toasts))
	n.queue_free()


func _pick_model() -> void:
	var L := KLockS.make("chest:smugglers", "", 50.0)
	var P = KLockS.Pick.new(L, 30.0)
	var P2 = KLockS.Pick.new(KLockS.make("chest:smugglers", "", 50.0), 30.0)
	var Pskill = KLockS.Pick.new(KLockS.make("chest:smugglers", "", 50.0), 90.0)
	_ok(is_equal_approx(P.sweet, P2.sweet) and Pskill.width > P.width, "the pin's spot is the lock's own (%.1f, %.1f); skill widens it (%.1f > %.1f)" % [P.sweet, P2.sweet, Pskill.width, P.width])
	var res := ""
	var t := 0.0
	while t < 3.0 and res != "open":
		res = P.step(P.sweet + P.width * 0.5, true, 1.0 / 30.0)
		t += 1.0 / 30.0
	_ok(res == "open" and not bool(L["locked"]) and t < 2.0, "turned at the spot it opens in %.2f s" % t)
	var L2 := KLockS.make("chest:other", "", 50.0)
	var Q = KLockS.Pick.new(L2, 30.0)
	var off: float = Q.sweet + 6.0 * Q.width if Q.sweet < 0.0 else Q.sweet - 6.0 * Q.width
	var res2 := ""
	t = 0.0
	while t < 3.0 and res2 != "broke" and res2 != "open":
		res2 = Q.step(off, true, 1.0 / 30.0)
		t += 1.0 / 30.0
	_ok(res2 == "broke" and bool(L2["locked"]), "(negative) forced far off it the pick breaks (%s at %.2f s), the lock shut" % [res2, t])


func _loot() -> void:
	var T := {"rolls": [2, 4], "always": [{"id": "bread", "n": [1, 2]}],
		"entries": [{"id": "lockpick", "w": 3, "n": [1, 4]}, {"id": "dagger", "w": 1}, {"none": true, "w": 2}]}
	var s1 := KLootS.seed_of("xanadu", "chest:inn", 0)
	var a: Array = KLootS.roll(T, s1)
	var b: Array = KLootS.roll(T, s1)
	var differ := 0
	for i in 20:
		if JSON.stringify(KLootS.roll(T, KLootS.seed_of("xanadu", "chest:%d" % i, 0))) != JSON.stringify(a):
			differ += 1
	_ok(JSON.stringify(a) == JSON.stringify(b) and not a.is_empty(), "a container's roll is the same on every load (%s)" % JSON.stringify(a))
	_ok(differ >= 10, "(negative) other containers roll otherwise (%d of 20 differ)" % differ)
	var inv := KInventory.new(0.0)   # 16 places about the body, no pack
	var big := {"always": [{"id": "stone_block", "n": 40}]}
	KItems.register("stone_block", {"n": "stone", "kg": 2.0, "mat": "stone", "stack": 1})
	var n: Node3D = _node(Vector3(0, 0, -1.0))
	n.set("loot", {"table": big, "seed": 1})
	var c := _ctx(Vector3.ZERO, Vector3(0, 0, -1), {"inv": inv, "hud": Hud.new()})
	n.call("interact", c)
	var got := int(inv.count("stone_block"))
	var left_now: Dictionary = n.get("loot")
	var left_n := int(((left_now.get("table", {}) as Dictionary).get("always", [{}]) as Array)[0].get("n", 0))
	_ok(got == 16 and left_n == 24 and not bool(n.get("looted")), "what does not fit stays in the container (took %d, %d left)" % [got, left_n])
	n.queue_free()


func _input() -> void:
	var path := "user://krator_input_test.cfg"
	KInputS.reset(path)
	_ok(KInputS.glyph("k_interact", false) == "E" and KInputS.glyph("k_interact", true) == "X", "the default: E on the keyboard, X on a pad (%s, %s)" % [KInputS.glyph("k_interact", false), KInputS.glyph("k_interact", true)])
	var e := InputEventKey.new()
	e.physical_keycode = KEY_F
	KInputS.rebind("k_interact", e)
	KInputS.save(path)
	KInputS.ensure()   # (the default file: not the test's) back to E
	var after_default := KInputS.glyph("k_interact", false)
	KInputS.ensure(path)
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_F
	ev.pressed = true
	_ok(KInputS.glyph("k_interact", false) == "F" and ev.is_action_pressed("k_interact"), "a rebinding saved and loaded: F does it (%s)" % KInputS.glyph("k_interact", false))
	KInputS.reset(path)
	var ev2 := InputEventKey.new()
	ev2.physical_keycode = KEY_F
	ev2.pressed = true
	_ok(KInputS.glyph("k_interact", false) == "E" and not ev2.is_action_pressed("k_interact") and after_default == "E", "(negative) reset, F no longer does it (%s)" % KInputS.glyph("k_interact", false))
	KInputS.ensure()


func _quest() -> void:
	var hooks: Array = KQuestHooksS.load_site("pinnacle-rock")
	var places := {"lot:town.43": Vector3(0, 0, 0), "lot:town.58": Vector3(60, 0, 0), "lift:lift-north": Vector3(60, 0, 80)}
	var resolver := func(at: Dictionary) -> Variant:
		for k: String in at:
			return places.get("%s:%s" % [k, str(at[k])], null)
		return null
	var Q := KQuestRunS.new(hooks, resolver)
	var paid := []
	Q.on_reward = func(qid: String, r: Dictionary) -> bool: return _mark(paid, [qid, r.get("money_talent", 0)])
	var id := "q-pinnacle-rock-lift-rope"
	KItems.register("cordage", {"n": "cordage", "kg": 1.0, "mat": "wood", "stack": 100})
	var inv := KInventory.new(15.0)
	_ok(Q.status(id) == "offered" and Q.accept(id) and Q.target(id) == Vector3(60, 0, 0), "a hook taken: its first step is at the ropewalk (%s)" % str(Q.target(id)))
	Q.notify({"kind": "reach", "pos": Vector3(30, 0, 0), "inv": inv})
	var s0 := int(Q.state[id]["step"])
	Q.notify({"kind": "reach", "pos": Vector3(61, 0, 1), "inv": inv})
	_ok(s0 == 0 and int(Q.state[id]["step"]) == 1, "the step is done at its place, not short of it")
	Q.notify({"kind": "reach", "pos": Vector3(60, 0, 80), "inv": inv})
	_ok(int(Q.state[id]["step"]) == 1, "(negative) at the lift without the cordage the delivery waits")
	inv.add_bulk("cordage", 60.0)
	Q.notify({"kind": "reach", "pos": Vector3(60, 0, 80), "inv": inv})
	Q.notify({"kind": "reach", "pos": Vector3(0, 0, 1), "inv": inv})
	Q.notify({"kind": "reach", "pos": Vector3(0, 0, 1), "inv": inv})
	var saved := Q.to_dict()
	var Q2 := KQuestRunS.new(hooks, resolver)
	Q2.from_dict(saved)
	_ok(Q.status(id) == "done" and paid.size() == 1 and int(paid[0][1]) == 6 and Q2.status(id) == "done", "carrying it the quest is done, paid once (%s), and saved" % str(paid))


func _carry_setup() -> void:
	crate = RigidBody3D.new()
	crate.mass = 12.0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.5, 0.4, 0.4)
	cs.shape = bs
	crate.add_child(cs)
	root.add_child(crate)
	crate.global_position = Vector3(0, 0.3, 1.5)
	carry = KCarryS.new()
	var heavy := RigidBody3D.new()
	heavy.mass = 120.0
	var cp_h := KCarryS.can_pick(heavy, 15.0)
	_ok(not bool(cp_h["ok"]), "(negative) a 120 kg chest is too heavy for strength 15 (%s)" % str(cp_h["why"]))
	heavy.free()
	_ok(bool(carry.call("grab", crate, 15.0)), "a 12 kg crate is picked up at strength 15")


func _physics_process(dt: float) -> bool:
	if frame == 0 and crate == null:
		_run()   # (in the first frame: in _initialize the root is not in the tree yet)
	frame += 1
	if frame <= 40:
		carry.call("hold", hold_at, dt)
		return false
	if frame == 41:
		_ok(crate.global_position.distance_to(hold_at) < 0.15, "held: it follows the hand (%.3f m off)" % crate.global_position.distance_to(hold_at))
		var v := float(carry.call("throw", Vector3(0, 0.3, 1)))
		var want := KCarryS.throw_speed(12.0, 15.0)
		_ok(absf(v - want) < 1e-4 and absf(crate.linear_velocity.length() - want) < 1e-3 and absf(want - sqrt(2.0 * 130.0 / 12.0)) < 1e-3,
			"thrown at the strength's speed (%.2f m/s)" % v)
		print("kinteract: %d failed" % fails)
		quit(1 if fails else 0)
		return true
	return false
