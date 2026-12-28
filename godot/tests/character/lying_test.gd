extends SceneTree
## One who stays down lies on the ground (krator/character/kchar_lie.gd, krator/combat/kragdoll.gd), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "lying test" -- \
##     godot --headless --path godot --script res://tests/character/lying_test.gd
## What touches is measured on the skin as it is drawn (every fourth vertex, put where its joints have it): for the head, the
## trunk and each limb the lowest point over the ground right under it. In every fall of both bodies, stepped in full (near
## the camera) and in the crowd's light step, a fighter's own fall too; for other builds, children (numbers only, nothing is
## drawn here), four arms and beast legs; along a slope; for one thrown loose. One at rest stays as it is: for a second; as
## things are taken from its hands and clothes off it; thrown, for as long as it is stepped, until the floor goes from under
## it. It gets up from where it lies without a jump, and stands as straight and as tall as before; with a clip put on it that
## nobody sees it go into (play's `cut`), it stands in that at once. PASS or FAIL per check; a mod whose git-ignored piece is
## not in the checkout is skipped.
const Lab := preload("res://character_lab.gd")
const BODIES := ["mpfb_male", "mpfb_female"]
const FALLS := ["knock_down", "fall_down", "die", "dead", "ual_death", "cmu_fall_face_cut", "cmu_rug_pull_fall_cut"]
const SITS := "fall_down"        # (this one ends sat back on its hands, the head up)
const PARTS := {"Hips": "trunk", "Spine": "trunk", "Spine1": "trunk", "Spine2": "trunk", "LeftShoulder": "trunk", "RightShoulder": "trunk",
	"Neck": "head", "Head": "head", "LeftArm": "left arm", "RightArm": "right arm", "LeftUpLeg": "left leg", "RightUpLeg": "right leg",
	"Left2Shoulder": "second left arm", "Right2Shoulder": "second right arm", "LeftDigiThigh": "left leg", "RightDigiThigh": "right leg", "Tail1": ""}
const DT := 1.0 / 60.0
const IN := 0.05                 # metres a part may be in the ground (flesh gives) ...
const OVER := 0.04               # ... and that it may lie over it,
const ROUGH := 0.06              # on a slope, or thrown down anyhow
const STILL := 0.002             # and a joint of one at rest may move
const WAIT := 0.5                # seconds after its fall in which it comes to rest
const JUMP := 0.12               # metres a joint may go in the first step of its get-up,
const SWING := 0.3               # ... in a later one,
const RISE := 0.06               # and the head, up from its back
const SHIRT := {"mpfb_male": "beast_m_peasant_shirt", "mpfb_female": "beast_f_peasant_shirt"}      # (it hangs loose, on joints of its own)

var f := 0
var fails := 0
var passes := 0
var _skins := {}                 # figure -> its skin, sampled


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if f > 3:
		ok("the test runs to its end", false, "a script error above")
		return _end()
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		var fig := _figure(body, true)
		for clip: String in FALLS:
			_falls(fig, body, clip)
		_handled(fig, body)
		fig.free()
		fig = _figure(body, true)
		Lab._install_combat_clips_on(fig)
		_falls(fig, body + ", in a fight", "knock_down")
		_slope(fig, body)
		_thrown(fig, body)
		_up_again(fig, body)
		fig.free()
	_builds()
	return _end()


func _end() -> bool:
	print("lying_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


# ---- the checks

## a fall it stays down in (the fall is the clip to return to: krator/party/kparty_combat.gd)
func _falls(fig: KCharFigure, who: String, clip: String) -> void:
	if not fig.player.has_animation(clip):
		return
	for full: bool in [true, false]:
		var name := "%s: %s, %s" % [who, clip, "in full" if full else "in the light step"]
		_stand(fig, full)
		_fall(fig, clip)
		var on := ceili(fig.player.get_animation(clip).length / fig.cadence / DT)
		var took := -1
		for k in on + ceili(WAIT / DT):
			_step(fig, full)
			if fig.get("lying"):
				took = k + 1
				break
		var was := _joints(fig)
		_ground(name + (": it sits on the ground" if clip == SITS else ": it lies on the ground"), fig, IN, OVER, Callable(),
			["head", "left arm", "right arm"] if clip == SITS else [])
		for k in 60:
			_step(fig, full)
		var crept := _apart(was, _joints(fig))
		ok(name + ": at rest soon after, and stays so", took > 0 and crept <= STILL,
			("at rest %.2f s after it falls, the clip %.2f s" % [took * DT, on * DT] if took > 0 else "never at rest") + ", %.1f mm in the next second" % (crept * 1000.0))


## down on a slope of 20 degrees, and up again (a fighter's fall and get-up: the library's knock_down slides two metres back)
func _slope(fig: KCharFigure, body: String) -> void:
	var land := func(p: Vector3) -> float: return (p.x * 0.6 + p.z * 0.8) * tan(deg_to_rad(20.0))
	fig.set("ground", land)
	for clip: String in ["cmu_fall_face_cut", "knock_down"]:
		_stand(fig, true)
		_fall(fig, clip)
		for k in ceili((fig.player.get_animation(clip).length / fig.cadence + WAIT) / DT):
			_step(fig, true)
		_ground("%s: %s on a slope of 20 degrees: it lies along it" % [body, clip], fig, IN, ROUGH, land)
		if clip != "knock_down":
			continue
		fig.looping = "idle"
		fig.play("ual_get_up")
		var most := 0.0
		for k in 180:
			var head := _joints(fig)[0]
			_step(fig, true)
			most = maxf(most, head.distance_to(_joints(fig)[0]))
		var lean := rad_to_deg(fig.skeleton.global_basis.y.angle_to(Vector3.UP))
		ok("%s: %s on a slope: up again without a jump, and straight" % [body, clip], most <= RISE and lean < 0.1 and _joints(fig)[0].y > 1.2,
			"the head goes %.0f mm at most in a step, it leans %.1f degrees, the head %.2f m up" % [most * 1000.0, lean, _joints(fig)[0].y])
	fig.set("ground", Callable())


## one who lies and is stepped no more: things taken from its hands, its clothes taken off and put on again
func _handled(fig: KCharFigure, body: String) -> void:
	_stand(fig, true)
	_fall(fig, "knock_down")
	for k in ceili((fig.player.get_animation("knock_down").length / fig.cadence + WAIT) / DT):
		_step(fig, true)
	var was := _joints(fig)
	fig.hold({})
	var bare := _apart(was, _joints(fig))
	_dress(fig, SHIRT[body])
	var clad := _apart(was, _joints(fig))
	_dress(fig, null)
	ok(body + ": handled as it lies, it stays as it lies", maxf(bare, maxf(clad, _apart(was, _joints(fig)))) <= STILL,
		"its hands emptied %.1f mm, dressed %.1f, stripped %.1f" % [bare * 1000.0, clad * 1000.0, _apart(was, _joints(fig)) * 1000.0])


func _dress(fig: KCharFigure, torso: Variant) -> void:
	var rec: Dictionary = fig.record.duplicate(true)
	rec["armour"]["torso"] = torso
	fig.apply(rec)


## up from each fall and each way of being thrown, as a fight has it (kparty_combat.gd _wake, _clips_again)
func _up_again(fig: KCharFigure, body: String) -> void:
	_stand(fig, true)
	var tall := _joints(fig)[0].y
	var first := 0.0
	var most := 0.0
	var by := ""
	var off := 0.0
	var lean := 0.0
	for how: Variant in ["cmu_fall_face_cut", "cmu_rug_pull_fall_cut", "knock_down", 0, 2, 5, 7]:
		_stand(fig, true)
		var was: PackedVector3Array
		if how is String:
			_fall(fig, how)
			for k in ceili((fig.player.get_animation(how).length / fig.cadence + WAIT) / DT):
				_step(fig, true)
			was = _joints(fig)
		else:
			var rd := _throw(fig, "idle", TAU * how / 8.0, Callable())
			_at_rest(fig, rd)
			was = _joints(fig)
			if fig.has_method("gets_up"):
				fig.call("gets_up")
			fig.position = rd.rest_xz()
			fig.rotation.y = rd.lying_yaw()
			rd.stop()
			fig.stay_at_end()
		fig.looping = "idle"
		fig.play("ual_get_up")
		for k in 150:
			_step(fig, true)
			var now := _joints(fig)
			if k == 0:
				first = maxf(first, _apart(was, now))
			elif _apart(was, now) > most:
				most = _apart(was, now)
				by = "%s, step %d" % ["thrown %d" % how if how is int else how, k]
			was = now
		_stand(fig, true)
		off = maxf(off, absf(_joints(fig)[0].y - tall))
		lean = maxf(lean, rad_to_deg(fig.skeleton.global_basis.y.angle_to(Vector3.UP)))
		fig.position = Vector3.ZERO
		fig.rotation = Vector3.ZERO
	ok(body + ": it gets up from where it lies", first <= JUMP and most <= SWING,
		"a joint goes %.0f mm at most in the first step, %.0f in a later one (%s)" % [first * 1000.0, most * 1000.0, by])
	# struck down again as it gets up
	_fall(fig, "cmu_fall_face_cut")
	for k in ceili((fig.player.get_animation("cmu_fall_face_cut").length / fig.cadence + WAIT) / DT):
		_step(fig, true)
	fig.looping = "idle"
	fig.play("ual_get_up")
	for k in 15:
		_step(fig, true)
	var up := _joints(fig)
	_fall(fig, "knock_down")
	_step(fig, true)
	ok(body + ": struck down again as it gets up, it goes on from where it is", _apart(up, _joints(fig)) <= JUMP,
		"a joint goes %.0f mm at most in the step" % (_apart(up, _joints(fig)) * 1000.0))
	_stand(fig, true)
	ok(body + ": down and up seven times, it stands as tall and as straight as before", off < 0.015 and lean < 0.1,
		"the head %.0f mm off at most (it breathes), it leans %.1f degrees" % [off * 1000.0, lean])
	# seen by nobody (sim_crowd.gd change_clip): no way up, but the clip's own pose, as from one who never fell
	var never: PackedVector3Array
	for fell: bool in [false, true]:
		_stand(fig, true)
		if fell:
			_fall(fig, "knock_down")
			for k in ceili((fig.player.get_animation("knock_down").length / fig.cadence + WAIT) / DT):
				_step(fig, true)
		fig.play("walk", 0.3, KCharFigure.CUT)
		_step(fig, true)
		if not fell:
			never = _joints(fig)
	ok(body + ": given a clip out of sight, it stands in that at once", not fig.lying and _apart(never, _joints(fig)) <= STILL,
		"a joint %.1f mm at most from where one who never fell has it" % (_apart(never, _joints(fig)) * 1000.0))
	_stand(fig, true)


## thrown loose from its feet, as a fight does it (krator/party/kparty_combat.gd _on_knocked, _step_ragdolls): bare, and in
## a shirt that hangs loose
func _thrown(fig: KCharFigure, body: String) -> void:
	for stand: String in ["idle", "unarmed_guard"]:
		_dress(fig, null if stand == "idle" else SHIRT[body])
		var worst := {}
		var good := true
		var crept := 0.0
		var grown := 0.0
		for k: int in [0, 2, 5, 7]:
			var rd := _throw(fig, stand, TAU * k / 8.0, Callable())
			_at_rest(fig, rd)
			var gaps := _gaps(fig, Callable())
			for part: String in gaps:
				good = good and gaps[part] >= -IN and gaps[part] <= ROUGH
				if absf(gaps[part]) > absf(worst.get(part, 0.0)):
					worst[part] = gaps[part]
			var was := _joints(fig)
			for n in 1200:
				_limp(rd)
			crept = maxf(crept, _apart(was, _joints(fig)))
			for b in fig.skeleton.get_bone_count():
				grown = maxf(grown, (fig.skeleton.get_bone_pose_scale(b) - Vector3.ONE).length())
			rd.stop()
		var clad := stand + (", bare" if stand == "idle" else ", in a shirt")
		ok("%s: thrown from %s, it lies on the ground" % [body, clad], good, "the furthest of four throws: " + _say(worst))
		ok("%s: thrown from %s, it stays as it lies, however long it is stepped" % [body, clad], crept <= STILL and grown <= 0.001,
			"%.1f mm in twenty seconds, its bones %.4f off their size" % [crept * 1000.0, grown])
	_dress(fig, null)
	# a floor that goes from under it
	var floor_y := [1.0]
	var under := func(_x: float, _z: float) -> float: return floor_y[0]
	fig.position.y = 1.0
	var rd := _throw(fig, "idle", 1.0, under)
	_at_rest(fig, rd)
	floor_y[0] = 0.0
	for n in 30:
		_limp(rd)
	var fell := not rd.settled
	_at_rest(fig, rd)
	fig.position.y = 0.0
	_ground(body + ": the floor gone from under it, it falls and lies on the ground below" + ("" if fell else " (it never fell)"), fig, IN, ROUGH, func(_p: Vector3) -> float: return -1.0)
	rd.stop()


func _throw(fig: KCharFigure, stand: String, yaw: float, ground: Callable) -> KRagdoll:
	_stand(fig, true)
	fig.play(stand)
	for k in 8:
		fig._process(0.05)
	_fall(fig, "knock_down")
	fig._process(DT)
	fig.skeleton.force_update_all_bone_transforms()
	var rd := KRagdoll.new()
	rd.start(fig, Vector3(3.5, 1.5, 1.0).rotated(Vector3.UP, yaw), ground)
	return rd


func _limp(rd: KRagdoll) -> void:
	rd.step(DT)
	if rd.has_method("go_limp"):
		rd.call("go_limp", DT)


func _at_rest(fig: KCharFigure, rd: KRagdoll) -> void:
	for n in 480:
		_limp(rd)
		if rd.settled and (fig.get("lying") or not rd.has_method("go_limp")):
			break


## other builds, laid down at once where a fall ends
func _builds() -> void:
	for one: Array in [["a heavy man made by hand", "mpfb_male", false, {"morph": {"weight": 1.0, "muscle": 0.3}}],
			["a short woman made by hand", "mpfb_female", false, {"morph": {"height": -1.0}}],
			["a boy of nine in the crowd", "mpfb_male", true, {"age": 9.0}], ["a girl of five in the crowd", "mpfb_female", true, {"age": 5.0}],
			["a man with four arms", "mpfb_male", true, {"mods": ["mod_arms_flesh"]}], ["a woman with a lizard's legs", "mpfb_female", true, {"mods": ["mod_legs_lizard"]}]]:
		var fig := _figure(one[1], one[2], one[3])
		if (one[3] as Dictionary).has("mods") and not _wears(fig, one[3]["mods"][0]):
			print("SKIP  ", one[0], ": the piece is not in this checkout")
			fig.free()
			continue
		for clip: String in ["knock_down", "cmu_fall_face_cut"]:
			_stand(fig, not one[2])
			_fall(fig, clip)
			fig.stay_at_end()
			for k in 3:
				_step(fig, not one[2])
			_ground("%s: %s: lies on the ground" % [one[0], clip], fig, IN, OVER)
		if (one[3] as Dictionary).has("morph"):
			_stand(fig, true)
			var was := _places(fig)
			_throw(fig, "idle", 0.0, Callable()).stop()
			fig._process(DT)
			var now := _places(fig)
			var off := 0.0
			for n: String in was:
				off = maxf(off, (was[n] as Vector3).distance_to(now[n]))
			ok("%s: thrown and up again, has the limbs of its own build" % one[0], off <= 0.001, "%.0f mm off" % (off * 1000.0))
		fig.free()


## where the joints of the limbs are, each on its parent
func _places(fig: KCharFigure) -> Dictionary:
	var out := {}
	for n: String in ["LeftForeArm", "LeftHand", "RightHand", "LeftLeg", "LeftFoot", "RightFoot"]:
		out[n] = fig.skeleton.get_bone_pose_position(fig.skeleton.find_bone(n))
	return out


# ---- figures and steps

func _figure(body: String, crowd: bool, more := {}) -> KCharFigure:
	var fig: KCharFigure
	if crowd:
		fig = KratorSimCrowd.create_cached_figure(body)
	else:
		fig = KCharFigure.new()
		fig.load_body("res://data/characters", body)
	root.add_child(fig)
	fig.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_child_record(8800, fig.kit, "beast_riders", float(more["age"])) if more.has("age") \
		else KratorSimCrowd.build_cultural_record(8800, fig.kit, "beast_riders", "peasant", null)
	rec = rec.duplicate(true)
	rec["hair"] = null
	rec["beard"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	rec.merge(more, true)
	fig.apply(rec)
	fig.cloth = false
	return fig


func _wears(fig: KCharFigure, mod: String) -> bool:
	for k: String in fig._live:
		if k.contains(mod) and fig._live[k] != null:
			return true
	return false


func _stand(fig: KCharFigure, full: bool) -> void:
	fig.looping = "idle"
	fig.play("idle")
	for k in 8:
		if full:
			fig._process(0.05)
		else:
			fig.step_crowd_lod(0.05, true)


func _fall(fig: KCharFigure, clip: String) -> void:
	fig.play(clip)
	fig.stay_in_clip()


func _step(fig: KCharFigure, full: bool) -> void:
	if full:
		fig._process(DT)
	else:
		fig.step_crowd_lod(DT, true)


# ---- measures

func _joints(fig: KCharFigure) -> PackedVector3Array:
	var sk := fig.skeleton
	var out := PackedVector3Array()
	for n: String in ["Head", "Hips", "Spine2", "LeftHand", "RightHand", "LeftForeArm", "RightForeArm", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
		out.append(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin)
	return out


func _apart(a: PackedVector3Array, b: PackedVector3Array) -> float:
	var most := 0.0
	for j in a.size():
		most = maxf(most, a[j].distance_to(b[j]))
	return most


func _ground(name: String, fig: KCharFigure, into: float, over: float, land := Callable(), free := []) -> void:
	var gaps := _gaps(fig, land)
	var good := gaps.has("head") and gaps.has("trunk")
	for part: String in gaps:
		good = good and gaps[part] >= -into and (gaps[part] <= over or part in free)
	ok(name, good, _say(gaps))


func _say(gaps: Dictionary) -> String:
	var out := PackedStringArray()
	for part: String in gaps:
		out.append("%s %.0f" % [part, gaps[part] * 1000.0])
	return ", ".join(out) + " mm over it"


## part -> how far its lowest skin is over the ground right under it (`land`: a point of the world -> the ground's height)
func _gaps(fig: KCharFigure, land: Callable) -> Dictionary:
	if not _skins.has(fig):
		_skins[fig] = _sampled(fig)
	var sk := fig.skeleton
	sk.force_update_all_bone_transforms()
	var out := {}
	for s: Array in _skins[fig]:
		var mi: MeshInstance3D = s[0]
		var M: Array[Transform3D] = []
		for k in mi.skin.get_bind_count():
			M.append(sk.global_transform * sk.get_bone_global_pose(mi.skin.get_bind_bone(k)) * mi.skin.get_bind_pose(k))
		var verts: PackedVector3Array = s[1]
		var bones: PackedInt32Array = s[2]
		var weights: PackedFloat32Array = s[3]
		var parts: PackedStringArray = s[4]
		var per := bones.size() / verts.size()
		for i in verts.size():
			var p := Vector3.ZERO
			for q in range(i * per, i * per + per):
				if weights[q] > 0.0:
					p += weights[q] * (M[bones[q]] * verts[i])
			var h := p.y - (float(land.call(p)) if land.is_valid() else 0.0)
			if h < out.get(parts[i], INF):
				out[parts[i]] = h
	return out


## the skin that shows, of the body and of its mods: [its mesh, vertices as this build has them, joints, weights, parts]
func _sampled(fig: KCharFigure) -> Array:
	var out := []
	for mi: MeshInstance3D in fig.skeleton.find_children("*", "MeshInstance3D", true, false):
		if mi.skin == null or not mi.visible or not mi.has_meta("part"):
			continue
		var role := String((mi.get_meta("part") as Dictionary).get("role", ""))
		if role != "base" and role != "mod":
			continue
		var am := mi.mesh as ArrayMesh
		for s in am.get_surface_count():
			if role == "mod" and am.surface_get_name(s).begins_with("Skin."):       # (it only carries textures)
				continue
			var a := am.surface_get_arrays(s)
			var v0: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := bones.size() / v0.size()
			var hidden := _hidden(mi, s)
			var pick := PackedInt32Array()
			for i in range(0, v0.size(), 4):
				if hidden.is_empty() or hidden[i] == 0:
					pick.append(i)
			var v := PackedVector3Array()
			for i in pick:
				v.append(v0[i])
			var shapes := am.surface_get_blend_shape_arrays(s)
			var relative := am.blend_shape_mode == Mesh.BLEND_SHAPE_MODE_RELATIVE
			for q in shapes.size():
				var w := mi.get_blend_shape_value(q)
				if absf(w) < 1e-4:
					continue
				var d: PackedVector3Array = shapes[q][Mesh.ARRAY_VERTEX]
				for k in pick.size():
					v[k] += w * (d[pick[k]] if relative else d[pick[k]] - v0[pick[k]])
			var row := [mi, PackedVector3Array(), PackedInt32Array(), PackedFloat32Array(), PackedStringArray()]
			for k in pick.size():
				var at := pick[k] * per
				var best := at
				for q in range(at, at + per):
					if weights[q] > weights[best]:
						best = q
				var part := _part(fig.skeleton, mi.skin.get_bind_bone(bones[best]))
				if part == "":
					continue
				row[1].append(v[k])
				row[2].append_array(bones.slice(at, at + per))
				row[3].append_array(weights.slice(at, at + per))
				row[4].append(part)
			if not row[1].is_empty():
				out.append(row)
	return out


## the skin a mod stands in for is there and not drawn (kchar_figure.gd, hide_tex): 1 for each such vertex
func _hidden(mi: MeshInstance3D, s: int) -> PackedByteArray:
	var out := PackedByteArray()
	var mat := mi.get_surface_override_material(s) as ShaderMaterial
	if mat == null or mat.get_shader_parameter("hide_tex") == null or not mi.has_meta("built"):
		return out
	var im: Image = (mat.get_shader_parameter("hide_tex") as Texture2D).get_image()
	var region: Variant = ((mi.get_meta("built") as Dictionary).get("joined", []) as Array)
	if (region as Array).is_empty() or region[Mesh.ARRAY_CUSTOM0] == null:
		return out
	var of: PackedFloat32Array = region[Mesh.ARRAY_CUSTOM0]
	for i in of.size() / 4:
		out.append(1 if im.get_pixel(int(of[4 * i] + 0.5), 0).r > 0.5 else 0)
	return out


func _part(sk: Skeleton3D, b: int) -> String:
	while b >= 0:
		if PARTS.has(sk.get_bone_name(b)):
			return PARTS[sk.get_bone_name(b)]
		b = sk.get_bone_parent(b)
	return ""
