extends SceneTree
## The cloth chains' crowd tier (KCharFigure._crowd_air, _chains_hang), headless:
##   <godot> --headless --path godot --script res://tests/character/chain_sway_test.gd
## A figure in a robe hung on cloth chains (the first of ROBES that is in this checkout), stepped as a crowd figure
## (cloth_hero_dist 0.5 m: never in full). Standing, the chains hang straight down; run at 4.6 m/s the chains at the back swing
## out behind and those at the front do not swing in; stopped, they come back; far off (no near pose), they come to hang
## straight down; with chain_sway off too. The full step's lap (_lay_lap): one who sat close by and walks on as a crowd figure
## leaves it behind.
var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
var fails := 0
var passes := 0
const ROBES := ["hykk_f_noble_chiton", "brn_f_noble_deel"]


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
		en["moving"] = speed > 0.0             # (who is told to walk and does not go stands: KCharStand)
		en["move_clip"] = clip
		en["idle_clip"] = "idle"
		en["exact_y"] = true
		cam.global_position = pos + Vector3(0.0, 1.6, cam_d)
		cam.look_at(pos + Vector3(0.0, 1.0, 0.0))
		crowd.call("step_external_pool", 1.0 / 60.0, cam.global_position, {0: "c0"})
	return pos


## per chain: how far its last joint stands out from the body's axis, along its own way out, past where it hangs in still air
## (worked out from the same pose: the chains hung again in still air, the bones read, the pose put back)
func _swing(fig: KCharFigure) -> Dictionary:
	var sk: Skeleton3D = fig.get("skeleton")
	var cl: Dictionary = fig.get("_cloth")
	var hips: int = fig.get("_hips")
	var hip := sk.get_bone_global_pose(hips).origin
	var back := 0.0
	var front := 0.0
	var n := 0
	var keep := {}
	var now := {}
	for key in cl:
		for ch: Dictionary in cl[key]["chains"]:
			for b: int in ch["bones"]:
				keep[b] = [sk.get_bone_pose_rotation(b), sk.get_bone_pose_position(b)]
				now[b] = sk.get_bone_global_pose(b).origin
	fig._hang_on = false                      # (from the cut)
	fig._chains_hang(sk.get_bone_global_pose(hips), Vector3.ZERO)
	for key in cl:
		var c: Dictionary = cl[key]
		if not c["on"]:
			continue
		for ch: Dictionary in c["chains"]:
			var bones: Array = ch["bones"]
			if bones.size() < 2:
				continue
			var tip_now: Vector3 = now[int(bones[bones.size() - 1])]
			var tip_rest := sk.get_bone_global_pose(int(bones[bones.size() - 1])).origin
			var top := sk.get_bone_global_pose(int(bones[0])).origin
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
	for b: int in keep:
		sk.set_bone_pose_rotation(b, keep[b][0])
		sk.set_bone_pose_position(b, keep[b][1])
	fig._hang_on = false
	return {"back": back, "front": front, "n": n}


## whether the push shader is told that what the figure wears lies on its lap (kcLp: kchar_push.gdshaderinc)
func _lapped(fig: Node) -> bool:
	for m: ShaderMaterial in fig.get("_push_mats"):
		var share: Variant = m.get_shader_parameter("kcLp")
		if share != null and float(share) > 0.5:
			return true
	return false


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
	var fig: KCharFigure = en["fig"]
	var robe := ""
	for it: Dictionary in fig.kit["items"]:
		if ROBES.has(it["id"]) and FileAccess.file_exists("%s/%s" % [fig.dir, it["glb"]]) and (robe == "" or ROBES.find(it["id"]) < ROBES.find(robe)):
			robe = it["id"]
	if robe == "":
		print("SKIP  no robe of the list is in this checkout")
		return true
	var rec: Dictionary = (fig.get("record") as Dictionary).duplicate(true)
	(rec["armour"] as Dictionary)["torso"] = robe
	(rec["armour"] as Dictionary)["back"] = null
	fig.call("apply", rec)
	var pos := _run_for(60, 0.0, Vector3.ZERO, "idle")
	var cl: Dictionary = fig.get("_cloth")
	var nch := 0
	for key in cl:
		if cl[key]["on"]:
			nch += (cl[key]["chains"] as Array).size()
	ok("the robe (%s) hangs on cloth chains (%d chains)" % [robe, nch], nch >= 6)
	if nch == 0:
		print("chain_sway_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var s0 := _swing(fig)
	ok("standing, stepped as a crowd figure, the chains hang straight down (the most %.3f m off)" % maxf(s0["back"], -s0["front"]), s0["back"] < 0.01 and s0["front"] > -0.01)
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
	pos = _run_for(120, 4.6, pos, "run", 40.0)
	var s3 := _swing(fig)
	ok("far off (no near pose) for 2 s, the chains hang straight down (%.3f m)" % s3["back"], s3["back"] < 0.01)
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
	ok("with chain_sway off, they hang straight down while running (%.3f m)" % s4["back"], s4["back"] < 0.01)
	fig.call("play", "sit")
	for k in 90:
		fig.call("_process", 1.0 / 60.0)
	var sat := _lapped(fig)
	pos = _run_for(60, 1.4, pos, "walk")
	ok("one who sat close by has a lap, and leaves it behind walking on in the crowd", sat and not _lapped(fig), "a lap sitting: %s, walking on: %s" % [sat, _lapped(fig)])
	print("chain_sway_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
