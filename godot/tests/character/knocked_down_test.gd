extends "res://tests/character/ground_sitters_test.gd"
# Someone knocked off their feet in a fight, by a blast, a heavy blow or falling rubble (combat/kragdoll.gd; party/kparty_combat.gd has them thrown
# and get up again). They are to be seen where the thrown body goes, all the way, no part of them in the ground and no knee or elbow bent the wrong
# way; to lie as they come to rest and get up from there, once, over one side if they lie on their front, without a jump and on arms and legs as
# long as they had before; and to go as far at any frame rate. So too a short body and a tall one, struck from in front, from behind and from the
# side, one struck again on the way up, and one of the player's party while the map's middle is moved under it. Who is knocked out, or killed,
# lies still where they came to rest; who is taken out of the fight dead in mid-air lies on the ground, and who is let go alive stands up.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/knocked_down_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female); a body that is not there is skipped, and none at all fails.
const KParty := preload("res://krator/party/kparty.gd")
const KFight := preload("res://krator/party/kparty_combat.gd")
# who; body; its sliders; how far it is turned from facing the one who pushes it (degrees); how hard it is pushed (metres a second); what else befalls it
const CAST := [
	["a man", "male", {}, 0.0, 6.0, ""],
	["a woman", "female", {}, 20.0, 4.2, ""],
	["a tall man struck from behind", "male", {"height": 1.0}, 180.0, 6.0, ""],
	["a short woman struck from behind", "female", {"height": -1.0}, 200.0, 7.0, ""],
	["a short man struck from the side", "male", {"height": -1.0}, 90.0, 8.0, ""],
	["a tall woman struck from the side", "female", {"height": 1.0}, -90.0, 5.0, ""],
	["a man struck again on the way up", "male", {"height": 0.4}, 150.0, 5.0, "again"],
	["one of the party", "female", {"height": 0.7}, 30.0, 6.0, "moved"],
	["a woman knocked out", "female", {"height": 0.6}, 170.0, 6.0, "out"],
	["a man killed", "male", {"height": -0.6}, 10.0, 7.0, "killed"],
	["a woman taken out of the fight in mid-air", "female", {}, 40.0, 6.0, "taken"],
	["a man let go in mid-air", "male", {"height": 0.5}, 180.0, 6.0, "let go"],
]
# the thrown body's points that are joints of the figure's, and the rest that is looked at
const POINTS := ["Hips", "Spine2", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
const TIPS := ["Head", "LeftToeBase", "RightToeBase", "LeftHandMiddle1", "RightHandMiddle1"]
const BENDS := [["LeftUpLeg", "LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg", "RightFoot"], ["LeftArm", "LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm", "RightHand"]]
const SHIFT := Vector3(-200.0, 0.0, 90.0)  # metres
# cm:
const ASTRAY := 6.0                        # so near its point a joint is drawn,
const IN_GROUND := 1.0                     # no deeper in the ground than this while it is loose,
const ROLLED_IN := 3.5                     # nor than this as it rolls over and gets up;
const FRAME_ON := 30.0                     # no joint goes further from one frame to the next (18 metres a second),
const HANDED := 5.0                        # nor than this as the get-up takes over;
const ROLLS_S := 0.3                       # in the first so many seconds of that the hips
const LIFTED := 30.0                       # are no higher than this;
const LENGTHS := 0.1                       # each bone is as far from the one it hangs on as it was before,
const STIRS := 0.5                         # and who stays down does not move
const BENT := 0.7                          # radians: a joint bent further than this shows which way it bends
const RATES := [30.0, 60.0, 144.0]
const ALIKE := 0.05                        # and the furthest any of them throws it is no more than so much over the least

var fight: Node
var folk: Node3D                           # the party
var cast: Array = []


func _where(fig: KCharFigure) -> Dictionary:
	var out := {}
	for b: String in POINTS + TIPS:
		out[b] = fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b)).origin
	return out


# how far each bone is from the one it hangs on (what hangs from the clothes and moves in the face left out)
func _spans(fig: KCharFigure) -> Dictionary:
	var out := {}
	for i in fig.skeleton.get_bone_count():
		var b := String(fig.skeleton.get_bone_name(i))
		if i != fig._hips and not b.begins_with("cloth") and not b.begins_with("face"):
			out[b] = fig.skeleton.get_bone_pose_position(i)
	return out


# the axis each knee and elbow turns on, in its thigh's or its upper arm's own frame: as they bend in a run
func _hinges(fig: KCharFigure) -> Dictionary:
	var out := {}
	fig.play("run")
	for i in 60:
		fig._process(DT)
		for j: Array in BENDS:
			var ax := _bend(fig, j)
			if ax != Vector3.ZERO:
				out[j[1]] = out.get(j[1], Vector3.ZERO) + ax
	fig.play("unarmed_guard")
	return out


# the axis it is bent about now, there, or none when it is all but straight
func _bend(fig: KCharFigure, j: Array) -> Vector3:
	var at := []
	for b: String in j:
		at.append(fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b)))
	var down: Vector3 = at[0].origin.direction_to(at[1].origin)
	var on: Vector3 = at[1].origin.direction_to(at[2].origin)
	return at[0].basis.orthonormalized().inverse() * down.cross(on).normalized() if down.angle_to(on) > BENT else Vector3.ZERO


func _throw(r: Dictionary) -> void:
	var br := r["f"]["brain"] as KCombatBrain
	br.enter_downed("knock_down", "ual_get_up", 0.9, 0.65)
	(fight.get("director") as KCombatDirector).knocked_down.emit(br, Vector3(float(r["push"]), 0.0, 0.0))
	r["throws"] += 1
	r["since"] = 0.0
	r["let"] = INF
	r["at"] = _where(r["fig"])


func _stand(k: int) -> void:
	var c: Array = CAST[k]
	var at := Vector3(0.0, 0.0, 7.0 * k)
	var yaw := deg_to_rad(-90.0 + float(c[3]))
	var fig := KCharFigure.new()
	var m: Node3D
	if c[5] == "moved":
		m = folk.call("add_member", {"id": "knocked", "name": c[0], "gender": c[1], "morph": c[2]}, at, yaw)
		fig = m.get("fig")
	else:
		var holder := Node3D.new()
		holder.position = at
		holder.rotation.y = yaw
		root.add_child(holder)
		fig.load_body(DIR, "mpfb_" + String(c[1]))
		holder.add_child(fig)
		fig.set_process(false)
		var rec := KChar.blank(fig.kit)
		for s: String in c[2]:
			rec["morph"][s] = c[2][s]
		if FileAccess.file_exists("%s/pieces/mpfb_%s/%s.glb" % [DIR, c[1], WEARS[c[1]]]):
			rec["armour"]["torso"] = WEARS[c[1]]
		fig.apply(rec)
		m = KFightBody.new().take(holder, fig, c[0], func(_x: float, _z: float) -> float: return 0.0)
		root.add_child(m)
	var turns := _hinges(fig)
	for i in 60:
		fig._process(DT)
	var f: Dictionary = fight.call("add_body", m, "foe", 1.0, {})
	cast.append({"who": c[0], "m": m, "fig": fig, "f": f, "push": c[4], "does": c[5], "from": at, "turns": turns, "had": _spans(fig), "tall": _where(fig)["Head"].y, "throws": 0, "since": 0.0,
		"stray": 0.0, "deep": 0.0, "deep_up": 0.0, "goes": 0.0, "handed": 0.0, "lifted": 0.0, "falls": 0, "up": true, "bent": 0, "wrong": 0, "clothes": 0.0, "stirs": 0.0, "last": _where(fig), "at": {}, "loose": false})


# the most there has been of something, and where
func _most(r: Dictionary, what: String, much: float, where := "") -> void:
	if much > r[what]:
		r[what] = much
		r[what + "_at"] = "%s after %.2f s" % [where, r["since"]]


# a frame of one of them
func _watch(r: Dictionary) -> void:
	var fig: KCharFigure = r["fig"]
	var now := _where(fig)
	var rd := (fight.get("ragdolls") as Dictionary).get(r["m"]) as KRagdoll
	var tumbles := rd != null and not rd.settled
	if r["loose"] and rd == null:
		r["let"] = r["since"]
	if r["since"] >= r["let"] and r["since"] < r["let"] + ROLLS_S:
		_most(r, "lifted", now["Hips"].y * 100.0, "the hips")
	for b: String in now:
		var on: float = now[b].distance_to(r["last"][b]) * 100.0
		_most(r, "goes", on, b)
		if r["loose"] and rd == null:
			_most(r, "handed", on, b)
		_most(r, "deep" if tumbles else "deep_up", -now[b].y * 100.0, b)
	if tumbles:
		for b: String in POINTS:
			# (it may be drawn anywhere between the thrown body's last step and this one)
			_most(r, "stray", now[b].distance_to(Geometry3D.get_closest_point_to_segment(now[b], r["at"][b], rd.pos[b])) * 100.0, b)
		if (now["Spine2"] as Vector3).distance_to(r["last"]["Spine2"]) > 0.6 * DT:           # (one that has all but stopped falls as it may)
			for j: Array in BENDS:
				var ax := _bend(fig, j)
				if ax != Vector3.ZERO:
					r["bent"] += 1
					r["wrong"] += int(ax.dot(r["turns"][j[1]]) < 0.0)
		var off := _shapes_off(fig)
		_most(r, "clothes", 0.0 if is_nan(off) else off)
		r["at"] = rd.pos.duplicate()
	# (who stays down goes limp once at rest, the head and the hands let down on the ground: KRagdoll.go_limp. From then on nothing of it moves)
	if rd != null and rd.settled and fig.lying:
		if not r.has("lay"):
			r["lay"] = now
			r["still"] = 0.0
		for b: String in now:
			r["stirs"] = maxf(r["stirs"], now[b].distance_to(r["lay"][b]) * 100.0)
		r["still"] += DT
	r["loose"] = rd != null
	r["last"] = now
	r["since"] += DT
	var high: float = now["Head"].y / float(r["tall"])
	if r["up"] and high < 0.5:
		r["up"] = false
		r["falls"] += 1
	elif high > 0.8:
		r["up"] = true


# what else befalls it, before the next frame
func _befalls(r: Dictionary) -> void:
	var m: Node3D = r["m"]
	var f: Dictionary = r["f"]
	var st := f.get("stats") as KCombatStats
	match r["does"]:
		"again":
			if r["throws"] == 1 and r["since"] > 0.6 and not r["loose"]:
				if not r.has("rises"):
					r["rises"] = r["since"]
				elif r["since"] > r["rises"] + 0.3:
					_throw(r)
		"moved":
			if not r.has("moved") and r["since"] > 0.3:
				r["moved"] = true
				m.position += SHIFT
				for d: String in ["last", "at"]:
					for b: String in r[d]:
						r[d][b] += SHIFT
		"out":
			if r["since"] < 0.1:
				st.pain = 1000.0
			elif r.get("still", 0.0) > 1.2 and not r.has("woken"):
				r["woken"] = true
				r["was_out"] = String(f.get("ko", ""))
				st.pain = 0.0
				f["ko_t"] = 100.0
		"killed", "taken":
			if r["since"] > 0.15 and not r.has("dead"):
				r["dead"] = true
				fight.call("_down", f, {}, "chest")
			elif r["does"] == "taken" and r["since"] > 0.3 and r["since"] < 1e6:
				fight.call("discharge", m)
				r["since"] = 1e9
				r["taken"] = _where(r["fig"])
		"let go":
			if r["since"] > 0.3:
				if r["since"] < 1e6:
					fight.call("discharge", m)
					r["since"] = 1e9
				# (whoever has the figure now may ask for the same clip in every frame)
				r["fig"].play("idle")
				r["fig"]._process(DT)
				if not r.has("stands") and _where(r["fig"])["Head"].y > 0.9 * float(r["tall"]):
					r["stands"] = r.get("lay_s", 0.0)
				r["lay_s"] = r.get("lay_s", 0.0) + DT


# none of them has had more of `by` than `most` cm
func _none_over(what: String, of: Array, by: String, most: float) -> void:
	var off := []
	var worst: Dictionary = of[0]
	for r: Dictionary in of:
		if r[by] > worst[by]:
			worst = r
		if not (r[by] <= most):
			off.append("%s %.1f cm, %s" % [r["who"], r[by], r[by + "_at"]])
	ok(what, off.is_empty(), _list(off, "%.1f cm at most" % worst[by]))


func _in_a_fight() -> void:
	folk = KParty.new()
	root.add_child(folk)
	fight = KFight.new()
	root.add_child(fight)
	fight.call("setup", folk, false)
	fight.set("routs", false)
	for n: Node in [folk, fight, fight.get("director")]:
		n.set_process(false)
	for k in CAST.size():
		if FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, CAST[k][1]]):
			_stand(k)
	walked = cast.size()
	if cast.is_empty():
		return
	var step := func() -> void:
		folk.call("step", DT, Vector3.ZERO)
		fight.call("step", DT)
	for i in 10:
		step.call()
	for r: Dictionary in cast:
		r["last"] = _where(r["fig"])
		_throw(r)
	for i in int(7.0 / DT):
		step.call()
		for r: Dictionary in cast:
			if r["since"] < 1e6:
				_watch(r)
		for r: Dictionary in cast:
			_befalls(r)
	var up := cast.filter(func(r: Dictionary) -> bool: return not r["does"] in ["killed", "taken", "let go"])
	_none_over("each is seen where the thrown body is", cast, "stray", ASTRAY)
	_none_over("... no part of them in the ground", cast, "deep", IN_GROUND)
	var bent := 0
	var wrong := 0
	for r: Dictionary in cast:
		bent += r["bent"]
		wrong += r["wrong"]
	ok("... their knees and elbows bent the way they bend", bent > 0 and wrong == 0, "%d of %d the other way" % [wrong, bent])
	_none_over("... and what keeps their clothes off their legs where those are", cast, "clothes", PUSHES)
	_none_over("nowhere does a joint leap", cast, "goes", FRAME_ON)
	_none_over("... least of all as they start to get up", up, "handed", HANDED)
	_none_over("... nor does anyone go into the ground on the way up", up, "deep_up", ROLLED_IN)
	_none_over("... or rise off it to roll over", up, "lifted", LIFTED)
	var twice := []
	var down := []
	var off := []
	for r: Dictionary in up:
		if r["falls"] > r["throws"]:
			twice.append("%s %d times" % [r["who"], r["falls"]])
		if not r["up"] or r["loose"] or (r["f"]["brain"] as KCombatBrain).state == KCombatBrain.State.DOWNED:
			down.append(r["who"])
		# (as it stands in the stance it was thrown out of)
		r["fig"].play("unarmed_guard")
		for i in 60:
			r["fig"]._process(DT)
		var has := _spans(r["fig"])
		var most := 0.0
		var bone := ""
		for b: String in has:
			var d: float = has[b].distance_to(r["had"][b]) * 100.0
			if d > most:
				most = d
				bone = b
		if most > LENGTHS:
			off.append("%s, %s %.1f cm off" % [r["who"], bone, most])
	ok("each goes down once for each blow, and does not fall by a clip and again by the blow", twice.is_empty(), _list(twice, "%d of them" % up.size()))
	ok("each gets up again", down.is_empty(), _list(down, "%d of them" % up.size()))
	ok("... on their own arms and legs", off.is_empty(), _list(off, "each bone within %.1f cm of where it was" % LENGTHS))
	for r: Dictionary in cast:
		var hips: Vector3 = _where(r["fig"])["Hips"]
		match r["does"]:
			"moved":
				var gone := hips - (r["from"] as Vector3) - SHIFT
				ok("one of the party goes along when the map is moved under it", Vector2(gone.x, gone.z).length() < 6.0, "%.1f m from where it stood, on the new map" % Vector2(gone.x, gone.z).length())
			"out":
				ok("who is knocked out by it lies still until they come to", r.get("was_out", "") == "unconscious" and r["stirs"] < STIRS, "%s, moved %.1f cm" % [r.get("was_out", "never out"), r["stirs"]])
			"killed":
				ok("who is killed lies still where they came to rest", r.get("still", 0.0) > 1.0 and r["stirs"] < STIRS and hips.y < 0.35, "for %.1f s, moved %.1f cm, the hips %.0f cm up" % [r.get("still", 0.0), r["stirs"], hips.y * 100.0])
			"taken":
				var at: Dictionary = r.get("taken", _where(r["fig"]))
				var ys: Array = at.values().map(func(p: Vector3) -> float: return p.y * 100.0)
				ok("who is taken out of the fight in mid-air lies on the ground", at["Head"].y < 0.35 and at["Hips"].y < 0.35 and ys.min() > -IN_GROUND, "from %.0f to %.0f cm up" % [ys.min(), ys.max()])
			"let go":
				ok("who is let go in mid-air is soon on their feet", r.get("stands", INF) < 1.0, "after %.2f s" % r.get("stands", INF))
	# (it lies as the falls of the clips leave a body, for whoever is to drag it, carry it off or have it get up)
	var askew := []
	for r: Dictionary in cast:
		if r["does"] in ["killed", "taken"]:
			var at: Dictionary = _where(r["fig"])
			var m: Node3D = r["m"]
			var head := m.global_transform.affine_inverse() * (at["Head"] as Vector3)
			var hips := m.global_transform.affine_inverse() * (at["Hips"] as Vector3)
			if Vector2(hips.x, hips.z).length() > 0.05 or head.z > -0.3 or absf(head.x) > 0.25:
				askew.append("%s, the hips %.0f cm off, the head %.0f behind and %.0f aside" % [r["who"], Vector2(hips.x, hips.z).length() * 100.0, -head.z * 100.0, head.x * 100.0])
	ok("... the head behind where it is said to be, the hips over that", askew.is_empty(), _list(askew, "both of them"))


# the thrown body alone, from the same stance, at several frame rates
func _at_any_rate() -> void:
	var told_of := []
	var off := []
	for sex: String in ["male", "female"]:
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, sex]):
			continue
		var fig := KCharFigure.new()
		fig.load_body(DIR, "mpfb_" + sex)
		root.add_child(fig)
		fig.set_process(false)
		_of(fig, {})
		var went := []
		for rate: float in RATES:
			fig.play("")
			fig.play("unarmed_guard")
			fig._process(DT)
			var rd := KRagdoll.new()
			rd.start(fig, Vector3(0.0, 0.0, -6.0), func(_x: float, _z: float) -> float: return 0.0)
			while not rd.settled and rd.t < 10.0:
				rd.step(1.0 / rate)
			went.append(Vector2(rd.rest_xz().x, rd.rest_xz().z).length())
			rd.stop()
		told_of.append("a %s %s m" % [{"male": "man", "female": "woman"}[sex], ", ".join(PackedStringArray(went.map(func(d: float) -> String: return "%.2f" % d)))])
		if went.max() > went.min() * (1.0 + ALIKE):
			off.append(told_of[-1])
		fig.queue_free()
	ok("a blow throws one as far at %s frames a second" % ", ".join(PackedStringArray(RATES.map(func(r: float) -> String: return "%d" % r))), off.is_empty(), _list(off, "; ".join(PackedStringArray(told_of))))


func _run() -> void:
	await process_frame
	_in_a_fight()
	_at_any_rate()
	ok("a body was there to be knocked down", walked > 0)
	print("knocked_down_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
