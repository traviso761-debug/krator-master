extends SceneTree
## The rocket launcher carried on her shoulder in third person (KDestructLauncherArm.seat, KCharFigure.hands_on), in the
## party yard, headless:
##   <godot> --headless --path godot --script res://tests/destruct/launcher_carry_test.gd
## Equipped and out of her own eyes, the tube sits on top of her right shoulder, clear of her head, and both wrists reach
## the spade grips; unequipped, the arm lets go of the hands it set and leaves another's (negatives). Needs the
## character pieces (the sisters); skips without them.
var yard: Node3D = null
var f := 0
var fails := 0
var passes := 0

const HEAD_CLEAR := 0.1    # m from the skull's middle to the tube's shell, at least (the skull and its hood)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		print("FAIL  the run stopped on a script error")
		quit(1)
		return true
	var party: Node3D = yard.get("party")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here: no character pieces in this checkout")
		quit(0)
		return true
	var lead: Node3D = party.call("leader")
	var fig: Node3D = lead.get("fig")
	var inv: RefCounted = lead.get("inv")
	var arm: KDestructLauncherArm = yard.get("launcher")
	ok("an unseated figure gives no seat (negative)", KDestructLauncherArm.seat(null, Vector3.FORWARD) == Transform3D())
	# equip it from her kit, out of her own eyes
	var body: Array = inv.get("body")
	var idx := -1
	for i in body.size():
		if body[i] != null and str((body[i] as Dictionary)["id"]) == KDestructLauncherArm.ITEM:
			idx = i
	var eq: Dictionary = inv.call("equip_from", "body", idx)
	lead.call("redress")
	ok("the launcher is in her kit and equips", bool(eq.get("ok", false)) and KDestructLauncherArm.held(inv), str(eq))
	_run(2.0)
	var yw := float(lead.get("yaw"))
	var look := Vector3(-sin(yw), 0.0, -cos(yw))
	var xf := KDestructLauncherArm.seat(fig, look)
	var sk: Skeleton3D = fig.get("skeleton")
	var bone := func(nm: String) -> Vector3:
		return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(nm)).origin
	ok("seated by her skeleton", xf != Transform3D())
	var hs: Dictionary = fig.get("hands_short")
	var ho: Dictionary = fig.get("hands_on")
	ok("her hands are set on the grips", ho.has("R") and ho.has("L") and (ho["R"] as Vector3).distance_to(xf * (KDestructLauncherArm.GRIP_WRIST[0] as Vector3)) < 1e-3)
	ok("both wrists reach their grips", float(hs["R"]) < 0.03 and float(hs["L"]) < 0.03, "short by %.3f m and %.3f m" % [float(hs["R"]), float(hs["L"])])
	# the right wrist is nearer the right grip than the left (the arms are not crossed)
	var rw: Vector3 = bone.call("RightHand")
	var lw: Vector3 = bone.call("LeftHand")
	var gr := xf * (KDestructLauncherArm.GRIP_WRIST[0] as Vector3)
	var gl := xf * (KDestructLauncherArm.GRIP_WRIST[1] as Vector3)
	ok("each hand on its own grip, not crossed", rw.distance_to(gr) < rw.distance_to(gl) and lw.distance_to(gl) < lw.distance_to(gr),
		"right %.2f / %.2f, left %.2f / %.2f" % [rw.distance_to(gr), rw.distance_to(gl), lw.distance_to(gl), lw.distance_to(gr)])
	# on her right shoulder: over the upper arm's head, the tube's underside just above it
	var ra: Vector3 = bone.call("RightArm")
	var la: Vector3 = bone.call("LeftArm")
	var axis_at := xf * Vector3(0.0, 0.0, KDestructLauncherArm.REST_Z)
	var r_rest := 0.112
	var under := axis_at.y - r_rest - ra.y
	ok("the tube rests on her right shoulder, not floating over it", axis_at.distance_to(ra) < axis_at.distance_to(la) and under > 0.02 and under < 0.09,
		"its underside %.3f m over the upper arm's head" % under)
	# clear of her head: the skull's middle (a little up from the head joint) to the tube's axis, less the shell's radius
	var hd: Vector3 = bone.call("Head")
	var skull := hd + Vector3.UP * 0.08
	var lo := xf.affine_inverse() * skull
	var zc := clampf(lo.z, KDestructLauncherArm.REST_Z - 1.8, KDestructLauncherArm.REST_Z + 0.06)
	var r_at := 0.148 if zc < 0.42 else 0.112
	var clear := Vector2(lo.x, lo.y).length() - r_at if absf(lo.z - zc) < 1e-6 else Vector3(lo.x, lo.y, lo.z - zc).length() - r_at
	ok("clear of her head", clear >= HEAD_CLEAR, "%.3f m from the skull's middle to the shell (want %.2f)" % [clear, HEAD_CLEAR])
	# a haul's hand point is someone else's: the arm leaves it when it lets go (negative), and lets go of its own
	ho["L"] = Vector3(1.0, 1.0, 1.0)
	inv.call("unequip", "hand_r")
	lead.call("redress")
	_run(0.5)
	ok("put away, the arm lets go of the hand it set", not KDestructLauncherArm.held(inv) and not ho.has("R"), str(ho))
	ok("and leaves a hand someone else set (negative)", ho.get("L") == Vector3(1.0, 1.0, 1.0))
	ho.erase("L")
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the yard's own frames (party, fight, the launcher's step)
func _run(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		yard.call("_process", 0.05)
		t += 0.05
