extends SceneTree
## The fallen dead or out cold, carried and held (krator/party/kcaptives.gd in party_yard.tscn): the dead-or-out rule,
## one carrier over the shoulder or two between them, a body taken to the prisoner pole and tied, coming to, questioned,
## a ransom sent for and paid, a place offered and taken, let go, one left lying who wakes and runs, an ally who
## carries a foe off when the fight is won, how the head hangs of one out cold at each restraint, and how his long coat lies
## over his lap on the bench of a cell. Headless:
##   <godot> --headless --path godot --script res://tests/captives_test.gd
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var law: Node = null
var cap: Node = null
var f := 0
var fails := 0
var passes := 0
var heard: Array = []
var gone_n: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		law.call("step", 0.05)
		cap.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


func spawn(people: String, stance: String, at: Vector3, more: Dictionary = {}) -> Node3D:
	var spec := {"people": people, "sex": "male", "skill": 0.4, "status": [], "stance": stance}
	spec.merge(more, true)
	return yard.call("spawn", spec, at)


func haul_of(id: String) -> Dictionary:
	for h_v: Variant in party.get("hauls") as Array:
		if str((h_v as Dictionary)["thing"]) == id:
			return h_v
	return {}


func held(rid: String) -> Array:
	return ((cap.get("restraints") as Dictionary)[rid] as Dictionary)["held"]


# how much longer or shorter the bones of his arms and legs are than his own, the most of any (cm)
func off_length(m: Node3D) -> float:
	var fig: KCharFigure = m.get("fig")
	var worst := 0.0
	for b: String in ["LeftForeArm", "LeftHand", "RightForeArm", "RightHand", "LeftLeg", "LeftFoot", "RightLeg", "RightFoot"]:
		var k := fig.skeleton.find_bone(b)
		worst = maxf(worst, fig.skeleton.get_bone_pose_position(k).distance_to(fig.morph["t"][k]) * 100.0)
	return worst


func rec(m: Node3D) -> Dictionary:
	return (cap.get("captives") as Dictionary).get(m, {})


## the furthest a thigh or shin of his is from where his garments' shader was last told it is, in metres (a body no clip
## steps, carried or laid down, had his trousers and boots drawn to where his legs had been)
func legs_off(m: Node3D) -> float:
	var fig: KCharFigure = m.get("fig")
	if fig == null or fig._push_mats.is_empty():
		return 0.0
	var told: Array = (fig._push_mats[0] as ShaderMaterial).get_shader_parameter("kcA")
	var off := 0.0
	for i in 4:
		var at := fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"][i])).origin
		var t: Vector4 = told[i]
		off = maxf(off, at.distance_to(Vector3(t.x, t.y, t.z)) * fig.size)
	return off
## how the head hangs of one held: the way from the neck to the head, and the way the face looks, each along the chest's
## front (Spine2's front at rest, as the pose has turned it) and down
func hang(m: Node3D) -> Dictionary:
	var fig := m.get("fig") as KCharFigure
	if fig == null or fig.skeleton == null:
		return {"head_fwd": 0.0, "head_down": 0.0, "face_fwd": 0.0, "face_down": 0.0}
	var sk := fig.skeleton
	var to_world := sk.global_transform.basis.orthonormalized()
	var c := sk.find_bone("Spine2")
	var turned := sk.get_bone_global_pose(c).basis.get_rotation_quaternion() * sk.get_bone_global_rest(c).basis.get_rotation_quaternion().inverse()
	var chest := to_world * (turned * Vector3.BACK)
	var head := (to_world * (sk.get_bone_global_pose(sk.find_bone("Head")).origin - sk.get_bone_global_pose(sk.find_bone("Neck")).origin)).normalized()
	var face := to_world * fig.face_forward()
	return {"head_fwd": head.dot(chest), "head_down": -head.y, "face_fwd": face.dot(chest), "face_down": -face.y}


## how the long coat of one held sitting lies, by its cloth's points: the lowest its front comes along the thighs, over the
## line from the hips to the knees (cm); how far past the knees the front reaches, where it reaches least (cm); and the most
## any two neighbours round the coat are drawn apart, against how far apart they are in the coat as fitted. {}: no coat on
func coat(m: Node3D) -> Dictionary:
	var fig := m.get("fig") as KCharFigure
	if fig == null or fig.skeleton == null:
		return {}
	var at := func(bone: String) -> Vector3: return fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(bone)).origin
	var hips: Vector3 = ((at.call("LeftUpLeg") as Vector3) + (at.call("RightUpLeg") as Vector3)) * 0.5
	var knees: Vector3 = ((at.call("LeftLeg") as Vector3) + (at.call("RightLeg") as Vector3)) * 0.5
	var th := hips.distance_to(knees)
	var along := (knees - hips).normalized()
	var up := along.cross(Vector3.UP.cross(along)).normalized()
	var cm := 100.0 * fig.size
	var out := {}
	for key: String in fig._cloth:
		var c: Dictionary = fig._cloth[key]
		if not bool(c["on"]) or str((c["item"] as Dictionary)["id"]) != str((fig.record["armour"] as Dictionary).get("torso")):
			continue
		out = {"over": INF, "past": INF, "apart": 0.0}
		for ch: Dictionary in c["chains"]:
			var top: Vector3 = ch["p"][0]
			if absf(rad_to_deg(atan2(top.x, top.z))) > 50.0:
				continue
			var past := -INF
			for k in range(1, (ch["x"] as Array).size()):
				var x: Vector3 = ch["x"][k]
				var s := (x - hips).dot(along) / th
				if s > 0.1 and s < 0.9:
					out["over"] = minf(float(out["over"]), (x - hips).dot(up) * cm)
				past = maxf(past, (x - knees).dot(along) * cm)
			out["past"] = minf(float(out["past"]), past)
		for pt: Dictionary in c["parts"]:
			var g: Array = pt["chains"]
			for i in range(g.size() if bool(pt["closed"]) else g.size() - 1):
				var a: Dictionary = c["chains"][int(g[i])]
				var b: Dictionary = c["chains"][int(g[(i + 1) % g.size()])]
				for k in range(1, mini((a["x"] as Array).size(), (b["x"] as Array).size())):
					out["apart"] = maxf(float(out["apart"]), (a["x"][k] as Vector3).distance_to(b["x"][k]) / maxf((a["p"][k] as Vector3).distance_to(b["p"][k]), 1e-4))
	return out


## a long coat on him that is in this checkout, where his own is not
func long_coat(m: Node3D, sex: String) -> void:
	var fig := m.get("fig") as KCharFigure
	var own: Variant = KChar.item(fig.record, fig.kit, "torso")
	if own != null and FileAccess.file_exists("%s/%s" % [fig.dir, own["glb"]]):
		return
	var rec_c: Dictionary = fig.record.duplicate(true)
	rec_c["armour"]["torso"] = "brn_%s_noble_deel" % sex[0]
	var it: Variant = KChar.item(rec_c, fig.kit, "torso")
	if it != null and FileAccess.file_exists("%s/%s" % [fig.dir, it["glb"]]):
		fig.apply(rec_c)


func coat_ok(m: Node3D, name: String) -> void:
	var l := coat(m)
	if l.is_empty():
		print("SKIP  %s: no long coat on him (its piece is not in this checkout)" % name)
		return
	ok("%s, his coat lies over both thighs and down over the knees, in one piece (its front %.1f cm over the thighs' line at the least, %.1f cm past the knees; neighbours drawn %.2f times apart at the most)" % [name, float(l["over"]), float(l["past"]), float(l["apart"])],
		float(l["over"]) > 0.0 and float(l["past"]) > 2.0 and float(l["apart"]) < 1.8)


func _process(_dt: float) -> bool:
	f += 1
	if f != 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	law = yard.get("law")
	cap = yard.get("captives")
	cap.connect("said", func(text: String) -> void: heard.append(text))
	cap.connect("gone", func(m: Node3D) -> void: gone_n.append(m))
	var ids: Dictionary = yard.get("ids")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here (no character pieces in this checkout)")
		quit(0)
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var pole := str(ids["pole"])
	var cage := str(ids["cage"])
	var cell := str(ids["cell"])

	# one who came to and was walking off, taken back meanwhile by the town whose man he was (es_fight.gd frees his body)
	var lost := Node3D.new()
	(cap.get("walkers") as Array).append({"m": lost, "then": "gone", "wait": 0.0})
	lost.free()
	cap.call("step", 0.05)
	ok("one walking off who is there no more is let go of", (cap.get("walkers") as Array).is_empty())

	# five raiders by the west wall, put down at once: four out cold, one dead
	var rs: Array = []
	for i in range(5):
		rs.append(spawn("fellgangs", "hostile", Vector3(-11.0 + 1.7 * float(i), 0.0, -5.0 + 0.8 * float(i % 2))))
	run(0.5)
	for i in range(5):
		yard.call("knock_out", rs[i], i == 4)
	run(1.0)
	var r1: Node3D = rs[0]
	var r2: Node3D = rs[1]
	var r3: Node3D = rs[2]
	var r4: Node3D = rs[3]
	var dead: Node3D = rs[4]
	ok("a blow that leaves a little of the head is out cold, one that leaves none is dead (%s, %s)" % [str(r1.get_meta("down_as", "")), str(dead.get_meta("down_as", ""))],
		bool(cap.call("is_out_cold", r1)) and not bool(cap.call("is_out_cold", dead)) and bool(cap.call("is_down", dead)))
	ok("the fight is over with all five down", not bool(combat.get("fighting")))

	# one over the shoulder, or two between them
	var b1 := str(cap.call("body_thing", r1))
	kira.set("strength", 5.0)
	var too: Dictionary = party.call("order_interact", b1, [kira], true)
	var t_weak := str(cap.call("carry_text", b1, [kira]))
	ok("too heavy for a weak one alone, and she is told: \"%s\"" % t_weak, not bool(too.get("ok", true)) and t_weak.contains("too heavy"))
	kira.set("strength", 40.0)
	var t_strong := str(party.call("interaction_text", b1, [kira]))
	ok("a strong one is offered the shoulder: \"%s\"" % t_strong, t_strong.contains("over the shoulder"))
	party.call("select", kira)
	var go: Dictionary = party.call("order_interact", b1, [kira], true)
	var took := run(30.0, func() -> bool: return str(haul_of(b1).get("state", "")) == "carried")
	var c1: Dictionary = (cap.get("carries") as Dictionary).get(b1, {})
	ok("Kira walks to him and takes him over her shoulder (%.1f s)" % took, bool(go.get("ok", false)) and str(c1.get("mode", "")) == "shoulder" and bool(c1.get("lifted", false)))
	ok("... his clothes drawn round his legs as they hang (%.2f m off them)" % legs_off(r1), legs_off(r1) < 0.02)

	var as_carried := off_length(r1)

	# to the prisoner pole, and tied
	var to: Dictionary = party.call("order_interact", pole, [kira], false)
	var walked := run(40.0, func() -> bool: return not rec(r1).is_empty())
	ok("she carries him to the pole and he is tied there (%.1f s)" % walked, bool(to.get("ok", false)) and not rec(r1).is_empty() and held(pole)[0] == r1)
	ok("the held body is no longer picked as a body to carry", bool(((party.get("things") as Dictionary)[b1] as Dictionary).get("nopick", false)) and haul_of(b1).is_empty())
	ok("the dead are not held", not bool(cap.call("bind", dead, cage)))

	# two between them
	var b2 := str(cap.call("body_thing", r2))
	kira.set("strength", 8.0)
	kiri.set("strength", 8.0)
	var go2: Dictionary = party.call("order_interact", b2, [kira, kiri], true)
	var took2 := run(40.0, func() -> bool: return str(haul_of(b2).get("state", "")) == "carried")
	var c2: Dictionary = (cap.get("carries") as Dictionary).get(b2, {})
	ok("the sisters take the next between them (%.1f s)" % took2, bool(go2.get("ok", false)) and str(c2.get("mode", "")) == "pair" and str(haul_of(b2).get("state", "")) == "carried")
	run(1.0)
	party.call("put_down", b2)
	run(0.2)
	ok("put down, he is a body lying again", haul_of(b2).is_empty() and not (cap.get("carries") as Dictionary).has(b2) and bool(((party.get("things") as Dictionary)[b2] as Dictionary).get("fixed", false)))
	ok("... his clothes round his legs as they lie (%.2f m off them)" % legs_off(r2), legs_off(r2) < 0.02)

	# coming to and questioned
	((cap.get("fallen") as Dictionary)[r1] as Dictionary)["wake_at"] = 0.0
	run(0.5)
	ok("the one at the pole comes to", bool(rec(r1).get("awake", false)))
	var will0 := float(rec(r1)["will"])
	for i in range(4):
		cap.call("question", r1, kira, i >= 2)
	var told: Array = rec(r1)["told"]
	ok("questioned and threatened, his will gives (%.0f -> %.0f) and he tells %d things: %s" % [will0, float(rec(r1)["will"]), told.size(), str(told)],
		float(rec(r1)["will"]) < will0 and not told.is_empty() and float(rec(r1)["fear"]) > 0.0 and float(rec(r1)["grudge"]) > 0.0)

	# a ransom: word sent, the messenger comes, the silver paid, he goes
	cap.call("bind", r3, cage)
	((cap.get("fallen") as Dictionary)[r3] as Dictionary)["wake_at"] = 0.0
	run(0.3)
	var crime: Object = law.get("crime")
	crime.call("add_standing", "fellgangs", -crime.call("standing_of", "fellgangs"))
	var silver0 := int((kira.get("inv") as RefCounted).call("count", "silver"))
	var amount := int((rec(r3)["ransom"] as Dictionary)["amount"])
	var asked: Dictionary = cap.call("ask_ransom", r3, kira)
	ok("word goes for a ransom of %d silver" % amount, bool(asked.get("ok", false)) and str((rec(r3)["ransom"] as Dictionary)["state"]) == "sent")
	var paid := run(150.0, func() -> bool: return int((kira.get("inv") as RefCounted).call("count", "silver")) > silver0)
	ok("their messenger comes and pays (%.0f s): Kira has %d silver more" % [paid, int((kira.get("inv") as RefCounted).call("count", "silver")) - silver0],
		int((kira.get("inv") as RefCounted).call("count", "silver")) - silver0 == amount and rec(r3).is_empty() and held(cage)[0] == null)
	var left := run(80.0, func() -> bool: return gone_n.has(r3))
	ok("and he walks off with the messenger, gone (%.0f s)" % left, gone_n.has(r3))

	# a refused ransom: at war, they will not pay
	cap.call("bind", r4, cell)
	((cap.get("fallen") as Dictionary)[r4] as Dictionary)["wake_at"] = 0.0
	run(0.3)
	crime.call("add_standing", "fellgangs", -60.0)
	var no: Dictionary = cap.call("ask_ransom", r4, kira)
	ok("with the party their enemy, his people refuse", not bool(no.get("ok", true)) and str((rec(r4)["ransom"] as Dictionary)["state"]) == "refused")

	# a place offered
	var n0 := (party.get("members") as Array).size()
	var r_hard := rec(r4).duplicate()
	r_hard["will"] = 90.0
	r_hard["grudge"] = 60.0
	ok("a proud, bitter man would hardly turn (%.2f), a broken one surely (%.2f)" % [float(cap.call("recruit_chance", r_hard)), float(cap.call("recruit_chance", {"will": 0.0, "grudge": 0.0}))],
		float(cap.call("recruit_chance", r_hard)) < 0.1 and is_equal_approx(float(cap.call("recruit_chance", {"will": 0.0, "grudge": 0.0})), 1.0))
	rec(r1)["will"] = 0.0
	rec(r1)["grudge"] = 0.0
	var join: Dictionary = cap.call("recruit", r1, kira)
	run(0.5)
	ok("broken, he takes the offer and is one of the party (%d -> %d)" % [n0, (party.get("members") as Array).size()],
		bool(join.get("ok", false)) and (party.get("members") as Array).has(r1) and held(pole)[0] == null and not (cap.get("fallen") as Dictionary).has(r1))

	# let go
	var as_held := off_length(r4)
	var lg: Dictionary = cap.call("release", r4)
	var as_freed := off_length(r4)
	ok("carried, locked in and let go, they are as long of arm and leg as they were (%.1f, %.1f and %.1f cm off)" % [as_carried, as_held, as_freed], maxf(as_carried, maxf(as_held, as_freed)) < 0.1)
	var off := run(80.0, func() -> bool: return gone_n.has(r4))
	ok("let go, he walks off and is gone (%.0f s)" % off, bool(lg.get("ok", false)) and held(cell)[0] == null and gone_n.has(r4))

	# the one left lying comes to and runs
	((cap.get("fallen") as Dictionary)[r2] as Dictionary)["wake_at"] = 0.0
	var ran := run(80.0, func() -> bool: return gone_n.has(r2))
	ok("the one left lying comes to and runs for it (%.0f s)" % ran, gone_n.has(r2) and heard.filter(func(h: Variant) -> bool: return str(h).contains("comes to and runs")).size() >= 1)

	# an ally takes a foe off when the fight is won
	var ally: Node3D = spawn("jimjam", "ally", Vector3(-6.0, 0.0, 2.0), {"skill": 0.8})
	ally.set("strength", 40.0)
	var foe: Node3D = spawn("fellgangs", "hostile", Vector3(-8.0, 0.0, 4.0))
	run(0.3)
	yard.call("knock_out", foe, false)
	var won := run(4.0, func() -> bool: return not (cap.get("carries") as Dictionary).is_empty())
	var brought := run(60.0, func() -> bool: return not rec(foe).is_empty())
	ok("the fight won, the ally carries the out-cold foe to a free place and he is held (%.1f + %.1f s)" % [won, brought], not rec(foe).is_empty())

	# out cold at each restraint, both bodies: the head let down on the chest. Not thrown back behind the shoulders, nor
	# bowed so far that the face goes into the chest
	cap.call("release", foe)
	cap.set("allies_take_captives", false)
	for sex: String in ["male", "female"]:
		for kind: String in ["pole", "cage", "cell"]:
			var m := spawn("fellgangs", "hostile", Vector3(-9.0, 0.0, -5.0), {"sex": sex})
			long_coat(m, sex)
			yard.call("knock_out", m, false)
			run(0.3)
			var bound := bool(cap.call("bind", m, str(ids[kind]))) and not bool(rec(m)["awake"])
			var h := hang(m)
			ok("out cold at the %s (%s), the head is in front of the neck, near level with it (%.2f along the chest's front, %.2f down)" % [kind, sex, float(h["head_fwd"]), float(h["head_down"])],
				bound and float(h["head_fwd"]) > 0.7 and absf(float(h["head_down"])) < 0.5)
			ok("... and the face looks down, not back into the chest (%.2f along the chest's front, %.2f down)" % [float(h["face_fwd"]), float(h["face_down"])],
				bound and float(h["face_fwd"]) > 0.3 and float(h["face_down"]) > 0.5)
			# on the bench, out cold and come to: his long coat over his lap, not his thighs through it. (On the cage's planks
			# it lies round his legs: captive_seat_test.gd)
			if kind == "cell":
				run(0.3)
				coat_ok(m, "out cold in the %s (%s)" % [kind, sex])
				rec(m)["awake"] = true
				cap.call("_hold_pose", rec(m))
				run(1.5)
				coat_ok(m, "awake in the %s (%s)" % [kind, sex])
			cap.call("release", m)

	print("captives_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
