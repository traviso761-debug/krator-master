extends SceneTree
## The one mover (krator/kmover.gd): what is drawn never outruns the agent's speed; a wanted spot out of reach is gone to at that
## speed and counted; a jump that is meant is a warp, counted apart. The cases are `_mover` of tests/sim/ktown_test.gd on the branch
## KMover comes from (claude/tech-tree-design-d5b344, RECONCILE step 2a): when that branch is merged this file can go.
##   godot --headless --path godot --script res://tests/sim/kmover_test.gd

const KMover := preload("res://krator/kmover.gd")

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	var bk := {}
	var a := {"id": "a"}
	var r0: Dictionary = KMover.follow(a, Vector3(0, 0, 0), 0.0, 4.0, bk)
	ok("the first spot is taken as it is", (r0["pos"] as Vector3) == Vector3.ZERO and not bool(r0["moving"]))
	var r1: Dictionary = KMover.follow(a, Vector3(4, 0, 0), 1.0, 4.0, bk)
	ok("a walk at its speed is drawn where it is, and is a walk", (r1["pos"] as Vector3).is_equal_approx(Vector3(4, 0, 0)) and bool(r1["moving"]))
	var w := {"id": "w"}
	KMover.follow(w, Vector3.ZERO, 0.0, 4.0, {})
	var r1b: Dictionary = KMover.follow(w, Vector3(0.5, 0, 0), 0.5, 4.0, {})
	ok("a wander within the slack is standing", not bool(r1b["moving"]))
	var r2: Dictionary = KMover.follow(a, Vector3(40, 0, 0), 2.0, 4.0, bk)
	ok("a spot 36 m off in a minute is walked to, 4 m of it", (r2["pos"] as Vector3).is_equal_approx(Vector3(8, 0, 0)) and bool(r2["moving"]) and absf(float(r2["short_m"]) - 32.0) < 1e-4, str(r2))
	ok("the jump is counted once", int(KMover.report(bk)["catchups"]) == 1)
	for m: int in range(3, 12):
		KMover.follow(a, Vector3(40, 0, 0), float(m), 4.0, bk)
	ok("still one catch-up while it walks there", int(KMover.report(bk)["catchups"]) == 1, str(KMover.report(bk)))
	var r3: Dictionary = KMover.follow(a, Vector3(40, 0, 0), 12.0, 4.0, bk)
	ok("it arrives", (r3["pos"] as Vector3).is_equal_approx(Vector3(40, 0, 0)) and not bool(r3["moving"]), str(r3))
	KMover.warp(a, "ride")
	var r4: Dictionary = KMover.follow(a, Vector3(900, 0, 0), 12.5, 4.0, bk)
	ok("a warp is taken at once and counted apart", (r4["pos"] as Vector3) == Vector3(900, 0, 0) and int((KMover.report(bk)["warps"] as Dictionary).get("ride", 0)) == 1 and int(KMover.report(bk)["catchups"]) == 1)
	var r5: Dictionary = KMover.follow(a, Vector3(1900, 0, 0), 300.0, 4.0, bk)
	ok("a long time between frames lets it go far (a fast-forward is no jump)", (r5["pos"] as Vector3) == Vector3(1900, 0, 0))
	var r6: Dictionary = KMover.follow(a, Vector3(0, 0, 0), 100.0, 4.0, bk)
	ok("time going back is a warp, not a chase", (r6["pos"] as Vector3) == Vector3.ZERO and int((KMover.report(bk)["warps"] as Dictionary).get("time_back", 0)) == 1)
	var bk2 := {}
	KMover.follow({"id": "b"}, Vector3.ZERO, 0.0, 4.0, bk2)
	ok("each world keeps its own book", int(KMover.report(bk2)["catchups"]) == 0 and int((KMover.report(bk2)["warps"] as Dictionary).get("first", 0)) == 1)
	ok("speeds by kind from KGamePace (a cart outruns a walker)", KMover.m_min("cart") > KMover.m_min("porter") and absf(KMover.m_min("walk") - KGamePace.town_m_per_min()) < 1e-6)
	print("kmover: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
