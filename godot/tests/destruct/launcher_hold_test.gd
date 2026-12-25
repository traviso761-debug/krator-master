extends SceneTree
## The Ancients' shoulder launcher held like any character prop (KDestructLauncherArm, KCharFigure.hold and aim_hold), in
## the party yard, headless:
##   <godot> --headless --path godot --script res://tests/destruct/launcher_hold_test.gd
## Its props row and model; equipped, the figure loads it through hold() from that row, and out of her own eyes the arm
## lays it on her right shoulder: the right hand's grip frame on the prop's grip, its fingers closed round the handle,
## the left hand on the forend, the pad on the shoulder, clear of her head, the tube level along her facing; a rocket
## leaves from its mouth along its axis. Negatives: no skeleton gives no lay, a grip out of reach is reported short, put
## away it is gone. Needs the character pieces (the sisters); skips without them.
var yard: Node3D = null
var f := 0
var fails := 0
var passes := 0

const TOL := 0.02          # m: the grip frame on the prop's grip, the pad on its seat
const HEAD_CLEAR := 0.02   # m between the skull (0.09 round its middle) and the tube's shell, at least
const R_TUBE := 0.112      # the tube's widest (its bronze bands)
const IDLE := 160          # steps of 0.05 s: a whole idle (idle_8)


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
	ok("no skeleton gives no lay (negative)", KDestructLauncherArm.shoulder_lay(null) == Transform3D())
	# its props row (data/characters/godot_native_props.json, merged into the figure's props) and its model
	var row: Dictionary = (fig.get("props") as Dictionary).get(KDestructLauncherArm.ITEM, {})
	ok("its row is in the props list", str(row.get("glb", "")) == "pieces/props/ancient_launcher_hand.glb" and str(row.get("kind", "")) == "rifle" \
		and str(row.get("grip", "")) == "trigger" and (row.get("support", []) as Array).size() == 6, str(row))
	ok("its model is made", FileAccess.file_exists(KDestructLauncherArm.PROP_GLB))
	# equip it from her kit, out of her own eyes
	var body: Array = inv.get("body")
	var idx := -1
	for i in body.size():
		if body[i] != null and str((body[i] as Dictionary)["id"]) == KDestructLauncherArm.ITEM:
			idx = i
	var eq: Dictionary = inv.call("equip_from", "body", idx)
	lead.call("redress")
	ok("the launcher is in her kit and equips", bool(eq.get("ok", false)) and KDestructLauncherArm.held(inv), str(eq))
	var hd: Dictionary = fig.get("held")
	ok("the figure holds it in both hands", hd.get("R") == KDestructLauncherArm.ITEM and bool(hd.get("both")), str(hd))
	var path := "%s/%s" % [str(fig.get("dir")), str(row.get("glb", ""))]
	ok("hold() loaded it from its model", KCharFigure._prop_cache.has(path) and KCharFigure._prop_cache[path] != null, path)
	var sk: Skeleton3D = fig.get("skeleton")
	var hr := sk.get_node_or_null("HoldR")
	var prop: Node3D = (hr.get_child(0).get_child(0) as Node3D) if hr != null and hr.get_child_count() > 0 and hr.get_child(0).get_child_count() > 0 else null
	var mk := {}
	for nm: String in ["Muzzle", "Breech", "GripL", "Shoulder"]:
		var n := prop.find_child(nm, true, false) as Node3D if prop != null else null
		if n != null:
			mk[nm] = KAncientLauncher._rel(prop, n).origin
	ok("its markers came with it", mk.size() == 4, str(mk.keys()))
	_run(2.0)
	ok("the arm laid it on her", arm.laid != Transform3D())
	# its model's plain materials (named ancient_<key>) given the library's back, and a round in its mouth
	var dressed := 0
	var surfs := 0
	for mi in (prop.find_children("*", "MeshInstance3D", true, false) if prop != null else []):
		var gm := mi as MeshInstance3D
		if gm.find_parent("Round") != null:
			continue
		for s in gm.mesh.get_surface_count():
			surfs += 1
			if gm.get_surface_override_material(s) == KAncientLauncher._mat(gm.mesh.surface_get_material(s).resource_name.trim_prefix("ancient_")):
				dressed += 1
	ok("its materials are the library's again", surfs > 0 and dressed == surfs, "%d of %d" % [dressed, surfs])
	ok("a round in its mouth", prop != null and prop.get_node_or_null("Round") != null)
	var sh: Dictionary = fig.get("skel")
	var gp := func(side: String) -> Transform3D:
		var gr: Array = sh["hands"][side]["grip"]
		var gt := Transform3D(Basis(Quaternion(gr[3], gr[4], gr[5], gr[6])), Vector3(gr[0], gr[1], gr[2]))
		return sk.global_transform * sk.get_bone_global_pose(int(sh["hands"][side]["bone"])) * gt
	var bone := func(nm: String) -> Vector3:
		return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(nm)).origin
	# where the prop is: the right hand's grip frame (the holder's, the prop modelled in it)
	var rg: Transform3D = gp.call("R")
	var lg: Transform3D = gp.call("L")
	ok("her right hand's grip frame is on the prop's grip", rg.origin.distance_to(arm.laid.origin) < TOL and rg.basis.z.normalized().dot(arm.laid.basis.z) > 0.995,
		"%.3f m off, short %.3f, the left hand short %.3f" % [rg.origin.distance_to(arm.laid.origin), arm.short, float(fig.get("reach"))])
	# the fingers closed round the handle (the grip's +Y line): the middle finger's last joint near it
	var mid := sk.find_bone("RightHandMiddle3")
	if mid >= 0:
		var tip := rg.affine_inverse() * (bone.call("RightHandMiddle3") as Vector3)
		ok("her right fingers are closed round the grip", Vector2(tip.x, tip.z).length() < 0.06, "%.3f m from the handle" % Vector2(tip.x, tip.z).length())
	# the left hand on the forend (the row's support, round GripL)
	var sp: Array = row["support"]
	var a := rg * Vector3(sp[0], sp[1], sp[2])
	var b := rg * Vector3(sp[3], sp[4], sp[5])
	var on := Geometry3D.get_closest_point_to_segment(lg.origin, a, b)
	ok("her left hand is on the forend", lg.origin.distance_to(on) < 0.03 and lg.origin.distance_to(rg * (mk.get("GripL", Vector3.ZERO) as Vector3)) < 0.12,
		"%.3f m off the forend, %.3f m from GripL" % [lg.origin.distance_to(on), lg.origin.distance_to(rg * (mk.get("GripL", Vector3.ZERO) as Vector3))])
	var rw: Vector3 = bone.call("RightHand")
	var lw: Vector3 = bone.call("LeftHand")
	ok("each hand on its own grip, not crossed", rw.distance_to(rg.origin) < rw.distance_to(lg.origin) and lw.distance_to(lg.origin) < lw.distance_to(rg.origin))
	# the pad on her right shoulder
	var ra: Vector3 = bone.call("RightArm")
	var la: Vector3 = bone.call("LeftArm")
	var pad := rg * (mk.get("Shoulder", Vector3.ZERO) as Vector3)
	var rh: Vector3 = bone.call("RightUpLeg")
	var lh: Vector3 = bone.call("LeftUpLeg")
	var out := Vector3(rh.x - lh.x, 0.0, rh.z - lh.z).normalized()       # her right, from her hips (the trunk is turned)
	var seat := ra + Vector3.UP * KDestructLauncherArm.SEAT_UP + out * KDestructLauncherArm.SEAT_OUT
	ok("the pad rests on her right shoulder", pad.distance_to(seat) < TOL and pad.y > ra.y and pad.distance_to(ra) < pad.distance_to(la), "%.3f m off its seat" % pad.distance_to(seat))
	# level along her facing, and clear of her head
	var mz := rg * (mk.get("Muzzle", Vector3.ZERO) as Vector3)
	var br := rg * (mk.get("Breech", Vector3.ZERO) as Vector3)
	var fw := Vector3.UP.cross(out)
	ok("the tube points along her facing, level", (mz - br).normalized().dot(fw) > 0.99, "%.3f" % (mz - br).normalized().dot(fw))
	var skull: Vector3 = (bone.call("Head") as Vector3) + Vector3.UP * 0.08
	var clear := skull.distance_to(Geometry3D.get_closest_point_to_segment(skull, br, mz)) - R_TUBE - 0.09
	ok("clear of her head", clear >= HEAD_CLEAR, "%.3f m between the skull and the shell (want %.2f)" % [clear, HEAD_CLEAR])
	# the sight pod on the tube's face side (her left of it), by her eye and clear of her head: its body a capsule
	# (KAncientLauncher.handheld: at (0.15, axis + 0.05, 0.04), 0.035 round, 0.08 either way along the tube)
	var pod_a := rg * Vector3(0.15, KAncientLauncher.H_AXIS_Y + 0.05, -0.05)
	var pod_b := rg * Vector3(0.15, KAncientLauncher.H_AXIS_Y + 0.05, 0.12)
	var pod_c := (pod_a + pod_b) * 0.5
	var ax_c := Geometry3D.get_closest_point_to_segment(skull, br, mz)
	ok("the sight is on the face side of the tube", skull.distance_to(pod_c) < skull.distance_to(ax_c),
		"the sight %.3f m from the skull, the axis %.3f m" % [skull.distance_to(pod_c), skull.distance_to(ax_c)])
	var pod_clear := INF
	for c_v: Array in [[bone.call("Head") as Vector3, 0.08], [skull, 0.09]]:
		var c: Vector3 = c_v[0]
		pod_clear = minf(pod_clear, c.distance_to(Geometry3D.get_closest_point_to_segment(c, pod_a, pod_b)) - float(c_v[1]) - 0.035)
	ok("the sight is clear of her head", pod_clear >= 0.01, "%.3f m" % pod_clear)
	# the left forearm, crossing under the tube to the forend, clear of her face: the forearm's line (the gauntlet 0.05
	# round it) from the head joint (the jaw 0.08 round it) and from the skull's middle (0.09)
	# (her chin and mouth: 0.1 m ahead of the head joint along her facing, a little down, 0.05 round)
	var off_face := func() -> float:
		var head: Vector3 = bone.call("Head")
		var least := INF
		for c_v: Array in [[head, 0.08], [head + Vector3.UP * 0.08, 0.09], [head + fw * 0.1 - Vector3.UP * 0.02, 0.05]]:
			var c: Vector3 = c_v[0]
			least = minf(least, c.distance_to(Geometry3D.get_closest_point_to_segment(c, bone.call("LeftForeArm"), bone.call("LeftHand"))) - float(c_v[1]) - 0.05)
		return least
	var face: float = off_face.call()
	ok("her left forearm is clear of her face", face >= 0.02, "%.3f m" % face)
	# without the left elbow's pole the forearm crosses nearer her chin (negative: the pole is what clears it). Not in every
	# moment by as much, she looks about: where each comes nearest in a whole idle
	var least := {}
	for drop: bool in [true, false]:
		arm.drop_elbow = drop
		_run(0.3)
		least[drop] = INF
		for k in IDLE:
			_run(0.05)
			least[drop] = minf(least[drop], off_face.call())
	ok("without the left elbow's pole it crosses nearer her chin (negative)", least[false] < least[true] - 0.005,
		"%.3f m at the least against %.3f m" % [least[false], least[true]])
	arm.drop_elbow = true
	_run(0.3)
	# a rocket leaves the tube's mouth along its axis
	var res := arm.fire(inv, (lead.call("feet") as Vector3) + Vector3(0.0, 1.55, 0.0), fw)
	ok("fired from its mouth", bool(res.get("ok")) and (res["from"] as Vector3).distance_to(arm.laid * (mk.get("Muzzle", Vector3.ZERO) as Vector3)) < TOL, str(res))
	# another of the party leads: she still holds it on her shoulder, level along her facing, both hands on it (hold()
	# alone left it a rifle at her hip, pointing across her: the arm lays it for everyone who holds one)
	party.call("select", ms[1])
	_run(1.0)
	var rg2: Transform3D = gp.call("R")
	var lg2: Transform3D = gp.call("L")
	var out2 := Vector3((bone.call("RightUpLeg") as Vector3).x - (bone.call("LeftUpLeg") as Vector3).x, 0.0,
		(bone.call("RightUpLeg") as Vector3).z - (bone.call("LeftUpLeg") as Vector3).z).normalized()
	var seat2: Vector3 = (bone.call("RightArm") as Vector3) + Vector3.UP * KDestructLauncherArm.SEAT_UP + out2 * KDestructLauncherArm.SEAT_OUT
	var pad2 := rg2 * (mk.get("Shoulder", Vector3.ZERO) as Vector3)
	var ax2 := ((rg2 * (mk.get("Muzzle", Vector3.ZERO) as Vector3)) - (rg2 * (mk.get("Breech", Vector3.ZERO) as Vector3))).normalized()
	var on2 := Geometry3D.get_closest_point_to_segment(lg2.origin, rg2 * Vector3(sp[0], sp[1], sp[2]), rg2 * Vector3(sp[3], sp[4], sp[5]))
	ok("not the leader, the pad still rests on her right shoulder", party.call("leader") != lead and pad2.distance_to(seat2) < TOL, "%.3f m off its seat" % pad2.distance_to(seat2))
	ok("... the tube level along her facing", ax2.dot(Vector3.UP.cross(out2)) > 0.99, "%.3f" % ax2.dot(Vector3.UP.cross(out2)))
	ok("... her left hand on the forend", lg2.origin.distance_to(on2) < 0.06, "%.3f m off the forend" % lg2.origin.distance_to(on2))
	party.call("select", lead)
	_run(0.5)
	# a grip out of her reach is reported short (negative)
	var far := arm.laid.translated(fw * 2.0)
	var s2 := float(fig.call("aim_hold", far))
	ok("a grip out of reach is reported short (negative)", s2 > 1.0, "%.2f m" % s2)
	# put away, the figure lets it go and the arm lays nothing
	inv.call("unequip", "hand_r")
	lead.call("redress")
	_run(0.5)
	ok("put away, it is gone from her hands (negative)", not KDestructLauncherArm.held(inv) and (fig.get("held") as Dictionary).get("R") == null \
		and arm.laid == Transform3D())
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## the yard's own frames (party, fight, the launcher's step)
func _run(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		yard.call("_process", 0.05)
		t += 0.05
