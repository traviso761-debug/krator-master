extends SceneTree
## The lean of a crowd's cloth chains (krator/character/kchar_hang.gd; where they hang: coat_hang_test.gd), headless:
##   <godot> --headless --path godot --script res://tests/character/chain_sway_test.gd
## A figure in a robe hung on cloth chains (the first of ROBES that is in this checkout), stepped as a crowd figure
## (cloth_hero_dist 0.5 m: never in full). Standing, the chains hang at their rest; run at 4.6 m/s the chains at the back
## swing out behind and those at the front do not swing in; stopped, they come back; far off (no near pose) they swing out
## the same; with chain_sway off they are at their rest.
var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
var fails := 0
var passes := 0
const ROBES := ["hykk_f_noble_chiton", "order_f_elder_robe"]


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 0.5)
	var specs: Array[Dictionary] = []
	specs.append({"id": "ROBE_00", "people": "yonni", "tier": "trident_reef_champion", "body": "mpfb_female", "seed": 7100, "group": "x",
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _run_for(frames: int, speed: float, pos: Vector3, clip: String, cam_d := 3.0) -> Vector3:
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	for k in frames:
		pos += Vector3(0.0, 0.0, speed / 60.0)
		en["world_pos"] = pos
		en["yaw"] = 0.0
		en["moving"] = false
		en["idle_clip"] = clip
		en["exact_y"] = true
		cam.global_position = pos + Vector3(0.0, 1.6, cam_d)
		cam.look_at(pos + Vector3(0.0, 1.0, 0.0))
		crowd.call("step_external_pool", 1.0 / 60.0, cam.global_position, {0: "c0"})
	return pos


## per chain: how far its last joint stands out from the body's axis, along its own way out, past where it hangs at rest
## (the rest: where the full step has it in the same pose, KCharFigure._rigid)
func _swing(fig: Node) -> Dictionary:
	var sk: Skeleton3D = fig.get("skeleton")
	var cl: Dictionary = fig.get("_cloth")
	var hips: int = fig.get("_hips")
	var hip := sk.get_bone_global_pose(hips).origin
	var back := 0.0
	var front := 0.0
	var n := 0
	for key in cl:
		var c: Dictionary = cl[key]
		if not c["on"]:
			continue
		for ch: Dictionary in c["chains"]:
			var bones: Array = ch["bones"]
			if bones.size() < 2:
				continue
			var tip_now := sk.get_bone_global_pose(int(bones[bones.size() - 1])).origin
			var top := sk.get_bone_global_pose(int(bones[0])).origin
			fig.call("_rigid", ch)
			var tip_rest: Vector3 = ch.get("tw_rig", ch["tw"])[bones.size() - 1]
			var o := top - hip
			o.y = 0.0
			if o.length() < 1e-3:
				continue
			o = o.normalized()
			var out := (tip_now - tip_rest).dot(o)
			n += 1
			# the figure runs along +z in the world, its own -z... in its own space the run is along its facing, +z
			if o.z < -0.5:
				back = maxf(back, out)
			elif o.z > 0.5:
				front = minf(front, out)
	return {"back": back, "front": front, "n": n}


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return true
	var specs: Array = crowd.get("spawn_specs")
	crowd.call("flush_spawns")
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	var fig: Node = en["fig"]
	var rec: Dictionary = (fig.get("record") as Dictionary).duplicate(true)
	(rec["armour"] as Dictionary)["back"] = null
	for robe: String in ROBES:
		var piece := FileAccess.open("res://data/characters/pieces/mpfb_female/%s.glb" % robe, FileAccess.READ)
		if piece != null and piece.get_length() > 2000:       # (not a pointer of git-lfs)
			(rec["armour"] as Dictionary)["torso"] = robe
			break
	fig.call("apply", rec)
	var pos := _run_for(60, 0.0, Vector3.ZERO, "idle")
	var cl: Dictionary = fig.get("_cloth")
	var nch := 0
	for key in cl:
		if cl[key]["on"]:
			nch += (cl[key]["chains"] as Array).size()
	ok("the robe hangs on cloth chains (%d chains)" % nch, nch >= 6)
	if nch == 0:
		print("chain_sway_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var s0 := _swing(fig)
	ok("standing, stepped as a crowd figure, the chains hang at their rest (the most %.3f m off)" % maxf(s0["back"], -s0["front"]), s0["back"] < 0.01 and s0["front"] > -0.01)
	var t0 := Time.get_ticks_usec()
	pos = _run_for(90, 4.6, pos, "run")
	var per := float(Time.get_ticks_usec() - t0) / 90.0
	var s1 := _swing(fig)
	ok("running at 4.6 m/s, the chains at the back swing out behind it (%.3f m)" % s1["back"], s1["back"] > 0.05)
	ok("and those at the front do not swing in (%.3f m)" % s1["front"], s1["front"] > -0.005)
	print("  a crowd step of the figure: %.3f ms (lean and all)" % (per / 1000.0))
	pos = _run_for(150, 0.0, pos, "idle")
	var s2 := _swing(fig)
	ok("stopped for 2.5 s, they have come back (%.3f m)" % s2["back"], s2["back"] < 0.015)
	pos = _run_for(60, 4.6, pos, "run")
	pos = _run_for(60, 4.6, pos, "run", 30.0)
	var s3 := _swing(fig)
	ok("far off (no near pose), those at the back swing out behind it as well (%.3f m)" % s3["back"], s3["back"] > 0.05)
	fig.set("chain_sway", false)
	pos = _run_for(60, 4.6, pos, "run")
	var s4 := _swing(fig)
	# the lean's own cost: the same crowd step with it on and off
	var t_off := Time.get_ticks_usec()
	pos = _run_for(120, 4.6, pos, "run")
	var c_off := float(Time.get_ticks_usec() - t_off) / 120.0
	fig.set("chain_sway", true)
	pos = _run_for(10, 4.6, pos, "run")
	var t_on := Time.get_ticks_usec()
	pos = _run_for(120, 4.6, pos, "run")
	var c_on := float(Time.get_ticks_usec() - t_on) / 120.0
	print("  the lean's own cost: %.3f ms a frame (%.3f on, %.3f off, the whole crowd frame)" % [(c_on - c_off) / 1000.0, c_on / 1000.0, c_off / 1000.0])
	fig.set("chain_sway", false)
	pos = _run_for(2, 4.6, pos, "run")
	ok("with chain_sway off, at their rest while running (%.3f m)" % s4["back"], s4["back"] < 0.005)
	print("chain_sway_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
