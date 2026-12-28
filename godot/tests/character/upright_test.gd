extends SceneTree
# Everybody in a crowd holds his back, neck, head and shoulders as somebody stepped in full does (krator/character/kchar_posture.gd). The clips alone
# have a man arch his back and poke his head out over his chest; what puts that right ran for the few before the camera only, so that the others
# stood crooked and straightened up in one frame as one came near. Measured on the joints as posed, against a figure of the same body stepped in full
# at the same moment of the same clip: as one of a crowd near by, farther off, as a far mesh, and on the skeleton that far people share.
# His feet are where the full step has them too: he is tipped forward about his hips, and they do not go with him.
# And what the full step itself did not get right: whoever pulls a cart or carries a basket looks where he goes, not at the sky (their clips are made
# from the walk, whose chin comes down by an entry of its own in posture.json); a joint that a clip leaves alone is not turned on and on; and who stands
# at a work that is a walk stands no further over to one side than he goes (his hips and his trunk are of two clips); and nobody's head or shoulder goes
# down into his bed (a man on his side was tipped into it, as if he stood).
#   python tools/harness.py lock --lane auto --stall 60 --desc "backs" -- godot --headless --path godot --script res://tests/character/upright_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
const DT := 1.0 / 60.0
const TURNED := 1.0                        # degrees a joint may be turned off the full step's
const MOVED := 0.5                         # and cm it may be off, from the hips
const STEPPED := 1.0                       # and cm an ankle may be off its place
const ASIDE := 6.0                         # degrees his chest or his head may lean further to a side where he stands than where he goes
const LIES := ["lie_bed", "sleep", "sleep_toss", "wake"]
const OVER := 3.0                          # cm: how far over what he lies on his head's joint and his shoulders' are at the least
const SKY := 16.0                          # degrees the face may point up, on average, in somebody who hauls
const FEET := 30.0                         # and down
const HELD := ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder"]
const ARMS := ["LeftArm", "RightArm"]      # (where they begin; which way they point is another thing: the full step has them clear of the body)
const CLIPS := ["idle", "idle_1", "idle_5", "ual_talk", "sit_drink", "sweep", "craft_bench", "harvest", "sleep", "walk", "run", "pull_handcart", "walk_carry"]
const GOES := {"walk": 1.4, "run": 3.6, "pull_handcart": 1.1, "walk_carry": 1.2}
# metres from the camera, from where on the far mesh is worn, and from where on far people share a skeleton
const SEEN := {"near by": [11.0, 0.0, 0.0], "farther off": [25.0, 0.0, 0.0], "as a far mesh": [40.0, 24.0, 0.0], "on a shared skeleton": [70.0, 24.0, 40.0]}
var bad := 0
var crowd: KratorSimCrowd
var e: Dictionary
var fig: KCharFigure
var whole: KCharFigure                     # stepped in full
var at := Vector3.ZERO


func ok(what: String, good: bool) -> void:
	if not good:
		bad += 1
	print(("ok   " if good else "FAIL "), what)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	var only := OS.get_cmdline_user_args()
	var looked := 0
	for body: String in ["male", "female"]:
		if not only.is_empty() and not body in only:
			continue
		if not KratorSimCrowd.has_character_pieces():
			break
		looked += 1
		whole = KratorSimCrowd.create_cached_figure("mpfb_" + body)
		root.add_child(whole)
		whole.apply(_plain(KratorSimCrowd.build_cultural_record(4100, whole.kit, "dasri", "peasant")))
		whole.cloth = false
		whole.look = {}                        # (where he looks is not how he holds himself)
		_tracks(body)
		_looks_ahead(body)
		_head_stays(body)
		_stands_up_straight(body)
		_lies_on_his_bed(body)
		for how: String in SEEN:
			_as_in_full(body, how)
		_comes_near(body)
		whole.free()
	ok("there was a body to look at", looked > 0)
	print("upright_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


# nothing on: no clothes, hair or props to load
func _plain(rec: Dictionary) -> Dictionary:
	var none := {}
	for slot: String in (rec["armour"] as Dictionary):
		none[slot] = null
	rec["armour"] = none
	rec["hair"] = null
	rec["beard"] = null
	rec["hold"] = {"R": null, "L": null, "both": false}
	return rec


func _spawn(body: String, far_mesh: float, share: float) -> void:
	crowd = KratorSimCrowd.new()
	crowd.external_sim_driven = true
	crowd.far_mesh_dist = far_mesh
	crowd.far_share_dist = share
	crowd.far_build_ms = 1e6
	var specs: Array[Dictionary] = [{"id": "w", "people": "dasri", "tier": "peasant", "body": "mpfb_" + body, "seed": 4100,
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}, "exact_start": true}]
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	e = crowd.npcs[0]
	e["exact_y"] = true
	fig = e["fig"]
	fig.apply(_plain(fig.record))
	at = Vector3.ZERO


# one frame in `clip`, `away` metres from the camera
func _step(clip: String, away: float) -> void:
	var speed: float = GOES.get(clip, 0.0)
	at.z += speed * DT
	e["world_pos"] = at
	e["yaw"] = 0.0
	e["moving"] = speed > 0.0
	e["idle_clip"] = "idle" if speed > 0.0 else clip
	e["move_clip"] = clip if speed > 0.0 else "walk"
	crowd.step_external_pool(DT, at + Vector3(0.0, 0.0, away), {0: "w"})


# where a joint is in its skeleton's space (Skeleton3D's own answer comes a frame late)
static func _joint(sk: Skeleton3D, b: int) -> Transform3D:
	var t := sk.get_bone_pose(b)
	var up := sk.get_bone_parent(b)
	while up >= 0:
		t = sk.get_bone_pose(up) * t
		up = sk.get_bone_parent(up)
	return t


# the one stepped in full, at that moment of that clip
func _in_full(clip: String, when: float) -> void:
	if whole._clip != clip:
		whole.play(clip, 0.0)
		whole._process(1.0)
	whole.player.seek(when, true)
	whole._process(0.0)


# how far the joints that make up how he holds himself are off the full step's: degrees, and cm from the hips; and his ankles. `sk`: his skeleton, or the shared one
func _off(sk: Skeleton3D) -> Array:
	var worst := [0.0, 0.0, "", 0.0]
	for nm: String in ["LeftFoot", "RightFoot"]:
		var foot := sk.find_bone(nm)
		worst[3] = maxf(worst[3], (_joint(sk, foot).origin - _joint(whole.skeleton, foot).origin).length() * 100.0)
	var hip := _joint(sk, fig._hips).origin
	var hip_full := _joint(whole.skeleton, whole._hips).origin
	for nm: String in HELD + ARMS:
		var a := _joint(sk, sk.find_bone(nm))
		var b := _joint(whole.skeleton, whole.skeleton.find_bone(nm))
		var turned := rad_to_deg(a.basis.get_rotation_quaternion().angle_to(b.basis.get_rotation_quaternion()))
		if turned > worst[0] and nm in HELD:
			worst[0] = turned
			worst[2] = nm
		worst[1] = maxf(worst[1], ((a.origin - hip) - (b.origin - hip_full)).length() * 100.0)
	return worst


func _as_in_full(body: String, how: String) -> void:
	var seen: Array = SEEN[how]
	_spawn(body, seen[1], seen[2])
	var most := [0.0, 0.0, "", "", 0.0]
	var shares := 0
	for clip: String in CLIPS:
		for i in 100:
			_step(clip, seen[0])
		var worst := [0.0, 0.0, "", 0.0]
		for i in 40:
			_step(clip, seen[0])
			if i % 5 > 0:
				continue
			var sk := fig.skeleton
			var player := fig.player
			if String(e.get("far_pose_key", "")) != "":
				sk = e["far_pose_ref"]["sk"]
				player = e["far_pose_ref"]["player"]
				shares += 1
			_in_full(player.current_animation, player.current_animation_position)
			var off := _off(sk)
			if off[0] > worst[0]:
				worst[0] = off[0]
				worst[2] = off[2]
			worst[1] = maxf(worst[1], off[1])
			worst[3] = maxf(worst[3], off[3])
		print("     %s %s, %s: %.1f degrees (%s), %.1f cm off the full step, his ankles %.1f" % [body, how, clip, worst[0], worst[2], worst[1], worst[3]])
		if worst[0] > most[0]:
			most[0] = worst[0]
			most[2] = worst[2]
			most[3] = clip
		most[1] = maxf(most[1], worst[1])
		most[4] = maxf(most[4], worst[3])
	ok("%s %s: his back, neck, head and shoulders are as in the full step (%.1f degrees off at most, %.1f cm; the worst his %s in %s)" % [body, how, most[0], most[1],
		most[2], most[3]], most[0] < TURNED and most[1] < MOVED)
	ok("%s %s: his feet are where the full step has them (%.1f cm off at most)" % [body, how, most[4]], most[4] < STEPPED)
	if seen[2] > 0.0:
		ok("%s %s: he did share one" % [body, how], shares > 0)
	crowd.free()


# someone standing about, the camera coming up to him from 60 m to 3: from the shared skeleton onto his own, off the far mesh, and at last in full
func _comes_near(body: String) -> void:
	_spawn(body, 30.0, 45.0)
	crowd.cloth_hero_dist = 7.5
	fig.look = {}
	for i in 60:
		_step("idle", 35.0)                    # (out of the clip that he was spawned in first)
	var most := 0.0
	var where := 0.0
	for i in 320:
		var away := 60.0 - 0.18 * i
		_step("idle", away)
		var sk := fig.skeleton
		var player := fig.player
		if String(e.get("far_pose_key", "")) != "":
			sk = e["far_pose_ref"]["sk"]
			player = e["far_pose_ref"]["player"]
		_in_full("idle", player.current_animation_position)
		var off: float = _off(sk)[0]
		if off > most:
			most = off
			where = away
	ok("%s: nobody straightens up as one comes near him (%.1f degrees off the full step at most, at %.1f m)" % [body, most, where], most < TURNED)
	crowd.free()


# every clip has a track of each joint that is turned after it: what no track sets back is turned on from where it was left, frame after frame
func _tracks(body: String) -> void:
	var lack := PackedStringArray()
	for clip: String in whole.player.get_animation_list():
		var a := whole.player.get_animation(clip)
		for nm: String in HELD + ARMS + ["Hips", "LeftUpLeg", "RightUpLeg"]:
			if a.find_track(NodePath("Skeleton3D:" + nm), Animation.TYPE_ROTATION_3D) < 0:
				lack.append(clip)
				break
	ok("%s: no clip leaves out a joint that is turned after it (%d do: %s)" % [body, lack.size(), ", ".join(lack.slice(0, 6))], lack.is_empty())


# those who haul, lead, drive and carry: their clips were made from the walk
func _looks_ahead(body: String) -> void:
	var clips := ["ual_carry", "stand_ual_carry", "walk_armful", "stand_walk_armful", "ual_drive"]
	for key: String in whole.clip_data:
		if str((whole.clip_data[key].get("derive", {}) as Dictionary).get("from", "")) in ["walk", "run"] and whole.player.has_animation(key):
			clips.append(key)
			if whole.player.has_animation("stand_" + key):
				clips.append("stand_" + key)
	var up := PackedStringArray()
	for clip: String in clips:
		var long := whole.player.get_animation(clip).length
		var sum := 0.0
		for i in 8:
			_in_full(clip, long * (i + 0.5) / 8.0)
			sum += rad_to_deg(asin(clampf(whole.face_forward().y, -1.0, 1.0))) / 8.0
		if sum > SKY or sum < -FEET:
			up.append("%s %.0f" % [clip, sum])
	ok("%s: whoever hauls, leads or drives looks ahead (%d clips; the face too far up or down in %d: %s)" % [body, clips.size(), up.size(), ", ".join(up)], up.is_empty() and
		clips.size() > 4)


# somebody with a basket on his head
func _head_stays(body: String) -> void:
	if not whole.player.has_animation("walk_head_basket"):
		return
	whole.play("idle", 0.0)
	for i in 10:
		whole._process(DT)
	whole.play("walk_head_basket")
	var low := INF
	var high := -INF
	for i in 120:
		whole._process(DT)
		if i > 40:
			var y := rad_to_deg(asin(clampf(whole.face_forward().y, -1.0, 1.0)))
			low = minf(low, y)
			high = maxf(high, y)
	ok("%s: the head under a basket stays as it is (the face between %.0f and %.0f degrees up)" % [body, low, high], high - low < 12.0)


# how far a joint leans to one side in a clip on average, degrees
func _aside(clip: String, nm: String) -> float:
	var b := whole.skeleton.find_bone(nm)
	var side := whole.skeleton.get_bone_global_rest(b).basis.get_rotation_quaternion().inverse() * Vector3.RIGHT
	var sum := 0.0
	for i in 8:
		_in_full(clip, whole.player.get_animation(clip).length * i / 8.0)
		sum += rad_to_deg(asin(clampf((_joint(whole.skeleton, b).basis.get_rotation_quaternion() * side).y, -1.0, 1.0))) / 8.0
	return sum


# whoever stands at a work that is a walk (kchar_stand.gd)
func _stands_up_straight(body: String) -> void:
	var over := PackedStringArray()
	var looked := 0
	for clip: String in whole.clip_data:
		var form := "stand_" + clip
		if not whole.player.has_animation(form) or not whole.player.has_animation(clip):
			continue
		looked += 1
		for nm: String in ["Spine2", "Head"]:
			var further := absf(_aside(form, nm)) - absf(_aside(clip, nm))
			if further > ASIDE:
				over.append("%s, his %s by %.0f" % [clip, "head" if nm == "Head" else "chest", further])
	ok("%s: whoever stands at such a work leans to no side (%d of them; further over than as he goes: %s)" % [body, looked, ", ".join(over)], looked > 12 and over.is_empty())


# whoever goes to bed, sleeps, turns over and wakes
func _lies_on_his_bed(body: String) -> void:
	var low := INF
	var who := ""
	for clip: String in LIES:
		for i in 16:
			_in_full(clip, whole.player.get_animation(clip).length * i / 16.0)
			for nm: String in ["Head", "LeftArm", "RightArm"]:
				var y := _joint(whole.skeleton, whole.skeleton.find_bone(nm)).origin.y * 100.0
				if y < low:
					low = y
					who = "%s, %s" % [clip, nm]
	ok("%s: whoever lies in bed lies on it (at the lowest %.1f cm over it: %s)" % [body, low, who], low > OVER)
