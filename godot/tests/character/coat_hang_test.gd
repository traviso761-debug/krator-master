extends SceneTree
# Coats, robes and skirts on cloth joints hang from people in a crowd as they do from somebody solved up close (KCharFigure._chains_hang and
# _chains_lap for step_crowd_lod, KCharFar for the far mesh). They rode on the joint that they hang from, for most the lowest of the spine, which the
# men's clips lean back: every man's coat stood out behind him by a third to a half of a metre, near by in the towns that solve nobody's cloth and
# anywhere past 7.5 m in the others, and a robe left the legs of a man on his knees or on his back bare. Measured on the joints as posed: where the
# hem is under the hips, how far a coat is from where the full step has it at rest, whether a long robe has the shins in it, and how far the hem goes
# in a frame as somebody comes nearer, goes away, sits down or gets up. Of the far mesh, how far behind its wearer its cloth reaches.
# Of short jackets, solved in full, whether the hem lies on the thigh of somebody who is down at a load: it was laid as far along as it had hung under the
# hip joint, and so came up past the belt, inside out. And of all of them, whether what the shader takes for a sleeve, which no leg pushes, is on an arm.
#   python tools/harness.py lock --lane auto --stall 60 --desc "coats" -- godot --headless --path godot --script res://tests/character/coat_hang_test.gd
# (`-- male` or `-- female` after it: one body only, so that the two can go side by side)
const DIR := "res://data/characters"
const DT := 1.0 / 60.0
const COATS := {"male": ["xan_m_town_tunic", "xan_m_guild_coat", "order_m_elder_robe", "xan_m_rich_jama", "order_m_novice_skirt"],
	"female": ["xan_f_town_tunic", "xan_f_guild_coat", "order_f_elder_robe", "xan_f_rich_jama", "order_f_novice_skirt"]}
const SHORT := {"male": ["order_m_courier_jacket", "order_m_tethis_jerkin", "order_m_chronomonk_robe"],
	"female": ["order_f_courier_jacket", "order_f_tethis_jerkin", "order_f_chronomonk_robe"]}
const SHADER := "res://krator/character/kchar_push.gdshaderinc"
const NEAR := 11.0                         # metres from the camera: near enough for the near pose, not for the full step
const OFF := 25.0                          # and past it
const UNDER := 8.0                         # cm: how far the middle of a hem may be from where it is under the hips as it was fitted
const SAME := 15.0                         # cm: how far the points of a coat may be, on average, from where the full step leaves them, which has them swing
const BELL := 50.0                         # cm: how far out from the hips the hem of a robe may be about somebody on his knees
const JUMP := 25.0                         # cm: how far any point of a hem may go in a frame that changes how it is worked out, or as he sits down
const LIES := 33.0                         # cm: and how high over the ankles of somebody asleep on his back
const BELT := 2.0                          # cm: how far the hem of a jacket may come up past where it hangs from, on somebody who stays down at a load
const FAR := 15.0                          # cm: how much farther behind him than it was fitted the cloth of the far mesh may reach
const GOES := {"walk": 1.4, "walk_carry": 1.2}
var bad := 0
var worn := 0
var crowd: KratorSimCrowd
var e: Dictionary
var fig: KCharFigure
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
	for body: String in COATS:
		if not only.is_empty() and not body in only:
			continue
		if not KratorSimCrowd.has_character_pieces():
			break
		_spawn(body)
		for coat: String in COATS[body]:
			if not _wears(coat):
				print("     %s is not in this checkout" % coat)
				continue
			worn += 1
			_hangs(coat)
			_covers(coat)
			_sits_down(coat)
			_comes_and_goes(coat)
			_far_mesh(coat)
			_sleeves(coat)
		_told()
		_told_none()
		for coat: String in SHORT[body]:
			if not _wears(coat):
				print("     %s is not in this checkout" % coat)
				continue
			_lies_on_the_leg(coat)
			_sleeves(coat)
		crowd.free()
	ok("there was a coat to look at", worn > 0)
	print("coat_hang_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)


func _spawn(body: String) -> void:
	crowd = KratorSimCrowd.new()
	crowd.external_sim_driven = true
	var specs: Array[Dictionary] = [{"id": "w", "people": "dasri", "tier": "peasant", "body": "mpfb_" + body, "seed": 4100,
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}, "exact_start": true}]
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	e = crowd.npcs[0]
	e["exact_y"] = true
	fig = e["fig"]
	at = Vector3.ZERO


# he puts it on, if its piece is in this checkout
func _wears(coat: String) -> bool:
	for it: Dictionary in fig.kit["items"]:
		if it["id"] == coat:
			var own := "%s/mpfb_%s/%s" % [DIR, "male" if coat.contains("_m_") else "female", it["glb"]]
			var f := FileAccess.open(own if FileAccess.file_exists(own) else "%s/%s" % [DIR, it["glb"]], FileAccess.READ)
			if f == null or f.get_length() < 2000:            # (a pointer of git-lfs)
				return false
			var armour: Dictionary = fig.record["armour"]
			armour["torso"] = coat if it["slot"] == "torso" else null
			armour["legs"] = coat if it["slot"] == "legs" else null
			fig.apply(fig.record)
			return true
	return false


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


# the chains that hang below the hips
func _chains() -> Array[Dictionary]:
	var all: Array[Dictionary] = []
	for key: String in fig._cloth:
		if fig._cloth[key]["on"]:
			for ch: Dictionary in fig._cloth[key]["chains"]:
				if not ch["whole"]:
					all.append(ch)
	return all


# a chain's points as they are now, in the skeleton's space
func _points(ch: Dictionary) -> PackedVector3Array:
	var P: Array = ch["p"]
	var all := PackedVector3Array()
	for b: int in ch["bones"]:
		all.append(fig._gp(b).origin)
	all.append(fig._gp(int(ch["bones"][-1])) * ((P[-1] as Vector3) - (P[-2] as Vector3)))
	return all


# the way that he faces
func _heading() -> Basis:
	var by: Transform3D = fig._gp(fig._hips) * (fig._binds[fig._hips] as Transform3D)
	return Basis(Vector3.UP, atan2(by.basis.z.x, by.basis.z.z))


# where the hem's points are against the hip joint as he faces
func _hem() -> PackedVector3Array:
	var turn := _heading().inverse()
	var hip := fig._gp(fig._hips).origin
	var all := PackedVector3Array()
	for ch in _chains():
		all.append(turn * (_points(ch)[-1] - hip))
	return all


# the middle of the hem is under the hips where it was fitted, in what he does, near by and farther off; and near by, as he stands, all of it is
# where the full step would have it at rest in the same pose
func _hangs(coat: String) -> void:
	var fitted := Vector3.ZERO
	var hip: Vector3 = (fig._binds[fig._hips] as Transform3D).affine_inverse().origin
	var chains := _chains()
	for ch in chains:
		fitted += ((ch["p"][-1] as Vector3) - hip) / chains.size()
	for away: float in [NEAR, OFF]:
		var most := 0.0
		var most_in := ""
		var off := 0.0
		for clip: String in ["idle", "ual_talk", "walk", "stand_ual_carry", "craft_bench"]:
			for i in 60:
				_step(clip, away)
			for k in 4:
				for i in 11:
					_step(clip, away)
				var mid := Vector3.ZERO
				for p in _hem():
					mid += p / chains.size()
				var by := Vector2(mid.x - fitted.x, mid.z - fitted.z)
				if by.length() * 100.0 > most:
					most = by.length() * 100.0
					most_in = "%s%s in %s" % ["%.0f cm " % absf(by.y * 100.0), "behind" if by.y < 0.0 else "ahead", clip]
			if not GOES.has(clip):
				off = maxf(off, _off_full(clip) if away == NEAR else 0.0)
		ok("%s at %.0f m hangs under the hips (%s)" % [coat, away, most_in], most < UNDER)
		if away == NEAR:
			ok("%s hangs as it does from somebody solved up close who stands like that (%.1f cm off on average)" % [coat, off], off < SAME)


# how far all the points of what hangs are from where the full step leaves them in a second and a half of `clip`, against his hips, on average, cm
func _off_full(clip: String) -> float:
	var light: Array[PackedVector3Array] = []
	var hip := fig._gp(fig._hips).origin
	for ch in _chains():
		light.append(Transform3D(Basis(), -hip) * _points(ch))
	crowd.cloth_hero_dist = 7.5
	for i in 90:
		_step(clip, 4.0)
	hip = fig._gp(fig._hips).origin
	var sum := 0.0
	var n := 0
	for ch in _chains():
		var now := Transform3D(Basis(), -hip) * _points(ch)
		var was: PackedVector3Array = light.pop_front()
		for k in now.size():
			sum += now[k].distance_to(was[k]) * 100.0
			n += 1
	crowd.cloth_hero_dist = 0.0
	return sum / maxi(n, 1)


# a robe that comes down over the knees has the shins in it as he sits and sleeps, where it lies on him besides (off a leg that hangs it is kept by
# the shader: _told). On his knees they come out behind him from under its hem, as they do from the full step's: it hangs round his thighs to the
# floor, and does not stand out about him like a bell to have them in it
func _covers(coat: String) -> void:
	var knee: float = fig.skeleton.get_bone_global_rest(fig.skeleton.find_bone("LeftLeg")).origin.y
	var low := INF
	for ch in _chains():
		low = minf(low, (ch["p"][-1] as Vector3).y)
	if low > knee * 0.6:
		return
	var seen := 0
	var bare := {}
	var lies := -INF
	var bell := 0.0
	for away: float in [NEAR, OFF]:
		for i in 100:
			_step("kneel_pray", away)
		for p in _hem():
			bell = maxf(bell, Vector2(p.x, p.z).length() * 100.0)
	ok("%s hangs round who kneels in it (its hem at most %.0f cm out from the hips)" % [coat, bell], bell < BELL)
	for how: Array in [["ual_sit", NEAR], ["ual_sit", OFF], ["sleep", NEAR], ["sleep", OFF]]:
		for i in 60:
			_step(how[0], how[1])
		for k in 6:
			for i in 9:
				_step(how[0], how[1])
			# (who lies as if he stood)
			var turn := _heading().inverse() if how[0] != "sleep" else (fig._gp(fig._hips) * (fig._binds[fig._hips] as Transform3D)).basis.orthonormalized().inverse()
			var ankle := -INF
			for side: String in ["Left", "Right"]:
				var a := fig._gp(fig.skeleton.find_bone(side + "Leg")).origin
				var b := fig._gp(fig.skeleton.find_bone(side + "Foot")).origin
				ankle = maxf(ankle, b.y)
				seen += 1
				if not _inside(a.lerp(b, 0.4), turn):
					bare["%s at %.0f m" % how] = int(bare.get("%s at %.0f m" % how, 0)) + 1
			if how[0] == "sleep":
				for ch in _chains():
					lies = maxf(lies, (_points(ch)[-1].y - ankle) * 100.0)
	ok("%s has the shins in it as its wearer sits and sleeps (%d of %d times it had not%s)" % [coat, _total(bare), seen, ": " + str(bare) if not bare.is_empty() else ""],
		_total(bare) <= seen / 20)
	ok("%s lies on who sleeps in it (its hem %.0f cm over the ankles at the most)" % [coat, lies], lies < LIES)


func _total(of: Dictionary) -> int:
	var n := 0
	for k: String in of:
		n += int(of[k])
	return n


# whether a point is inside the ring of the chains at its height (a chain that ends above it: at its end), all of it turned by `turn`
func _inside(at_point: Vector3, turn: Basis) -> bool:
	var p := turn * at_point
	var ring: Array = []
	for ch in _chains():
		var q := _points(ch)
		for k in q.size():
			q[k] = turn * q[k]
		var c := q[-1]
		for k in range(1, q.size()):
			if (q[k - 1].y >= p.y) != (q[k].y >= p.y):
				c = q[k - 1].lerp(q[k], (p.y - q[k - 1].y) / (q[k].y - q[k - 1].y))
		ring.append(Vector2(c.x, c.z))
	var mid := Vector2.ZERO
	for c: Vector2 in ring:
		mid += c / ring.size()
	ring.sort_custom(func(a: Vector2, b: Vector2) -> bool: return (a - mid).angle() < (b - mid).angle())
	return Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), PackedVector2Array(ring))


# the farthest that a point of the hem goes in a frame, cm, while `frame` is called `n` times with how many it has been
func _farthest(n: int, frame: Callable) -> float:
	var was := PackedVector3Array()
	var most := 0.0
	for i in n:
		frame.call(i)
		var now := _hem()
		for k in was.size():
			most = maxf(most, now[k].distance_to(was[k]) * 100.0)
		was = now
	return most


func _sits_down(coat: String) -> void:
	for i in 60:
		_step("idle", NEAR)
	var most := _farthest(150, func(i: int) -> void: _step("ual_sit" if i > 5 and i < 80 else "idle", NEAR))
	ok("%s goes with its wearer sitting down and getting up (%.0f cm in a frame at the most)" % [coat, most], most < JUMP)


# somebody stands there, and the camera comes nearer and goes away again: over the limits of the near pose (18 m) and of the full step (7.5 m)
func _comes_and_goes(coat: String) -> void:
	crowd.cloth_hero_dist = 7.5
	for limit: float in [18.0, 7.5]:
		for i in 60:
			_step("idle", limit + 3.0)
		var comes := _farthest(80, func(i: int) -> void: _step("idle", limit + 2.0 - 0.05 * i))
		var goes := _farthest(80, func(i: int) -> void: _step("idle", limit - 2.0 + 0.05 * i))
		ok("%s does not jump as the camera comes nearer than %.1f m (%.0f cm in a frame at the most) and goes away again (%.0f)" % [coat, limit, comes, goes],
			comes < JUMP and goes < JUMP)
	crowd.cloth_hero_dist = 0.0


# the far mesh, as he stands: its cloth reaches no farther behind him than it was fitted
func _far_mesh(coat: String) -> void:
	for i in 60:
		_step("idle", OFF)
	var mi: MeshInstance3D = load("res://krator/character/kchar_far.gd").build(fig)
	if mi == null:
		ok("%s has a far mesh" % coat, false)
		return
	var hip: Vector3 = (fig._binds[fig._hips] as Transform3D).affine_inverse().origin
	var low := INF
	for ch in _chains():
		low = minf(low, (ch["p"][-1] as Vector3).y)
	var turn := _heading().inverse()
	var hip_now := fig._gp(fig._hips).origin
	var by: Array[Transform3D] = []
	for k in mi.skin.get_bind_count():
		by.append(fig._gp(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
	var fitted := 0.0
	var now := 0.0
	var arrays := mi.mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	for j in points.size():
		var p := points[j]
		if p.y < low - 0.02 or p.y > hip.y:
			continue
		fitted = maxf(fitted, hip.z - p.z)
		var q := Vector3.ZERO
		for h in 4:
			q += by[bones[j * 4 + h]] * p * weights[j * 4 + h]
		now = maxf(now, -(turn * (q - hip_now)).z)
	mi.free()
	ok("%s on the far mesh reaches %.0f cm behind its wearer (%.0f as fitted)" % [coat, now * 100.0, fitted * 100.0], (now - fitted) * 100.0 < FAR)


# the shader, which keeps the cloth off a leg that hangs and off the seat, is told where they are at every distance: at every step near by, now and then
# farther off, as long as his legs move. It was told of nobody who stood or walked past the near pose, and his seat came through his coat
func _told() -> void:
	if fig._push_mats.is_empty():
		return
	var knee := fig.skeleton.find_bone("LeftLeg")
	var pm := fig._push_mats[0] as ShaderMaterial
	for how: Array in [["walk", NEAR, 55, 0.1], ["walk", OFF, 13, 15.0], ["craft_bench", OFF, 3, 4.0], ["ual_sit", OFF, 0, 2.0], ["idle", OFF, 3, 2.0]]:
		for i in 90:
			_step(how[0], how[1])
		var times := 0
		var off := 0.0
		var late := 0.0
		var was: Variant = pm.get_shader_parameter("kcB")
		for i in 60:
			_step(how[0], how[1])
			var now: Variant = pm.get_shader_parameter("kcB")
			var far := INF
			if now != null:
				far = Vector3(now[0].x, now[0].y, now[0].z).distance_to(fig._gp(knee).origin) * 100.0
			if now != was:
				times += 1
				off = maxf(off, far)
			late = maxf(late, far)
			was = now
		ok("at %.0f m the shader is told where the legs are of somebody in %s (%d times in a second, %.2f cm off; %.1f cm at the most in between)" % [how[1], how[0], times, off, late],
			(times >= how[2] or late < 0.2) and off < 0.05 and late < how[3])


# but of nobody who is drawn as his far mesh
func _told_none() -> void:
	if fig._push_mats.is_empty():
		return
	crowd.far_mesh_dist = OFF - 1.0
	for i in 60:
		_step("walk", OFF)
	var was: Variant = (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcB")
	var on: bool = e.get("far_on", false)
	for i in 60:
		_step("walk", OFF)
	ok("and of nobody's who is drawn as his far mesh", on and (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcB") == was)
	crowd.far_mesh_dist = OFF * 2.0
	for i in 60:
		_step("walk", OFF)
	ok("until he is himself again", (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcB") != was)


# a jacket's hem lies on the thigh of somebody who stays down at a load: it does not come up past the belt that it hangs from
func _lies_on_the_leg(coat: String) -> void:
	crowd.cloth_hero_dist = 7.5
	for clip: String in ["low_armful", "low_pack"]:
		for i in 60:
			_step("idle", 4.0)
		var over := -INF
		for i in 100:
			_step(clip, 4.0)
			if i < 60:
				continue
			var up := (fig._gp(fig._hips) * (fig._binds[fig._hips] as Transform3D)).basis.y.normalized()
			for ch in _chains():
				var q := _points(ch)
				over = maxf(over, (q[-1] - q[0]).dot(up) * 100.0)
		ok("%s lies on the thigh of somebody in %s (its hem %.1f cm %s the belt)" % [coat, clip, absf(over), "over" if over > 0.0 else "under"], over < BELT)
	crowd.cloth_hero_dist = 0.0


# the legs push nothing that is an arm's, and all the rest: a point of a sleeve has its distance from the axis at rest below 0 (KCharFigure._build), and
# that is how the shader knows it
func _sleeves(coat: String) -> void:
	ok("%s: the shader knows a sleeve" % coat, FileAccess.get_file_as_string(SHADER).contains("if (rr < 0.0) {"))
	var on := 0
	var wrong := 0
	var out := 0.0
	for id: String in fig._live:
		var mi := fig._live[id] as MeshInstance3D
		if not id.contains(coat) or mi == null or mi.skin == null:
			continue
		for si in mi.mesh.get_surface_count():
			var arrays := mi.mesh.surface_get_arrays(si)
			if arrays[Mesh.ARRAY_CUSTOM1] == null or arrays[Mesh.ARRAY_BONES] == null:
				continue
			var at_rest: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var rest: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM1]
			var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / at_rest.size()
			for v in at_rest.size():
				var arm := 0.0
				var fore := 0.0
				for k in range(v * per, v * per + per):
					if weights[k] > 0.0:
						var joint := str(mi.skin.get_bind_name(bones[k]))
						if joint == "":
							joint = fig.skeleton.get_bone_name(mi.skin.get_bind_bone(bones[k]))
						arm += weights[k] if joint.contains("Arm") or joint.contains("Hand") else 0.0
						fore += weights[k] if joint.contains("ForeArm") or joint.contains("Hand") else 0.0
				var off := Vector2(at_rest[v].x, at_rest[v].z).length()
				var told := rest[2 * v + 1] < 0.0
				# (what is by the trunk need not be told: no sleeve is there)
				wrong += int(told and arm < 0.49 or not told and fore > 0.51 and off > 0.151)
				on += int(told)
				out = maxf(out, absf(absf(rest[2 * v + 1]) - off))
	ok("%s: no leg pushes its sleeves, and only those (%d points are told as an arm's, %d wrongly; the distance to %.5f m)" % [coat, on, wrong, out], wrong == 0 and out < 1e-4)
