extends SceneTree
## Growth with use, levels, feats and the training ground (krator/kprogress.gd, krator/ktraining.gd; party_yard.tscn),
## headless:
##   <godot> --headless --path godot --script res://tests/training_test.gd
## The record: a use gains less as the skill rises and more against a stronger opponent; nothing past a cap, nothing
## with the switch off; the level from the points gained, a feat point every few levels, a feat taken only with its
## needs met and a point to spend, its bonus in what the fight reads; the skills put on the member; the save's round
## trip. The yard: a station for every skill, drawn from library materials; one sent to a station works it and grows;
## a second refused while she is at it; another order takes her off it (no more gain); at the cap she is told and
## stops; the lanes walked (running, sneaking). A fight's gain kept by one that grows. PASS or FAIL per check; any
## FAIL exits 1.

const KProgress := preload("res://krator/kprogress.gd")
const KTraining := preload("res://krator/ktraining.gd")

var yard: Node3D = null
var party: Node3D = null
var tr: Node = null
var f := 0
var fails := 0
var passes := 0
var said: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float) -> void:
	for i in range(int(ceil(seconds / 0.05))):
		party.call("step", 0.05, Vector3.ZERO)
		tr.call("step", 0.05)


func tid(key: String) -> String:
	return str((yard.get("ids") as Dictionary).get("train_" + key, ""))


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	_record_checks()
	_yard_checks()
	print("training_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _record_checks() -> void:
	var p: RefCounted = KProgress.new()
	p.call("from_preset", {})
	ok("record: every skill has a value", (p.get("skills") as Dictionary).size() == KProgress.SKILLS.size())
	# the Kenshi rule: less as the skill rises, more against a stronger opponent
	(p.get("skills") as Dictionary)["strength"] = 10.0
	var low := float(p.call("use", "strength", 1.0))
	(p.get("skills") as Dictionary)["strength"] = 60.0
	var high := float(p.call("use", "strength", 1.0))
	ok("a use gains less as the skill rises", low > high and high > 0.0, "%.3f at 10, %.3f at 60" % [low, high])
	(p.get("skills") as Dictionary)["dodge"] = 30.0
	var even := float(p.call("use", "dodge", 1.0, 30.0))
	(p.get("skills") as Dictionary)["dodge"] = 30.0
	var strong := float(p.call("use", "dodge", 1.0, 70.0))
	ok("more against a stronger opponent", strong > even, "%.3f vs %.3f" % [strong, even])
	# the cap: up to it, never past it; at it nothing
	(p.get("skills") as Dictionary)["perception"] = 39.99
	p.call("use", "perception", 5.0, -1.0, 40.0)
	ok("a use stops at its cap", absf(float(p.call("skill", "perception")) - 40.0) < 1e-4, str(p.call("skill", "perception")))
	ok("NEG: nothing gained at the cap", float(p.call("use", "perception", 5.0, -1.0, 40.0)) == 0.0)
	ok("NEG: nothing for an unknown skill", float(p.call("use", "juggling", 5.0)) == 0.0)
	# the switch
	KProgress.P["on"] = false
	ok("NEG: nothing with the switch off", float(p.call("use", "strength", 5.0)) == 0.0 and float(p.call("add", "strength", 5.0)) == 0.0)
	KProgress.P["on"] = true
	# the fight's names
	var ma0 := float(p.call("skill", "melee_atk"))
	p.call("add", "melee_attack", 1.5)
	ok("a fight's melee_attack is melee_atk", absf(float(p.call("skill", "melee_atk")) - ma0 - 1.5) < 1e-4)
	# levels and feats
	var q: RefCounted = KProgress.new()
	q.call("from_preset", {})
	var lg := float(KProgress.P.get("level_gain", 5.0))
	var fe := int(KProgress.P.get("feat_every", 3))
	ok("a fresh record is level 1 with no feat point", int(q.call("level")) == 1 and int(q.call("feat_points")) == 0)
	var levelled: Array = []
	q.connect("levelled", func(lv: int) -> void: levelled.append(lv))
	(q.get("skills") as Dictionary)["toughness"] = 20.0
	q.call("add", "medicine", lg * float(fe - 1) + 0.01)
	ok("the level from the points gained", int(q.call("level")) == fe, "level %d" % int(q.call("level")))
	ok("a level is told", not levelled.is_empty() and int(levelled[levelled.size() - 1]) == fe)
	ok("a feat point every %d levels" % fe, int(q.call("feat_points")) == 1)
	ok("NEG: a feat refused without its needs (Iron Body wants toughness 30)", not bool(q.call("take", "iron_body")))
	var ids_before: Array = []
	for f_v: Variant in q.call("available_feats"):
		ids_before.append(str((f_v as Dictionary)["id"]))
	ok("NEG: a feat not offered without its needs", not ids_before.has("iron_body"))
	(q.get("skills") as Dictionary)["toughness"] = 31.0
	var t0 := float(q.call("effective", "toughness"))
	ok("a feat taken with its needs met and a point", bool(q.call("take", "iron_body")))
	ok("its bonus in what the fight reads", absf(float(q.call("effective", "toughness")) - t0 - 5.0) < 1e-4 and absf(float((q.call("combat_stats") as Dictionary)["toughness"]) - 36.0) < 1e-4)
	ok("NEG: not taken twice, nor without a point", not bool(q.call("take", "iron_body")) and int(q.call("feat_points")) == 0)
	(q.get("skills") as Dictionary)["strength"] = 40.0
	ok("NEG: no point, no feat (Strong Back's needs met)", not bool(q.call("take", "strong_back")))
	ok("NEG: a feat above the level not offered", not (q.call("available_feats") as Array).any(func(x: Variant) -> bool: return int((x as Dictionary)["level"]) > int(q.call("level"))))
	# the save
	var r: RefCounted = KProgress.new()
	r.call("from_preset", {})
	r.call("from_dict", q.call("to_dict"))
	ok("the save round trip", int(r.call("level")) == int(q.call("level")) and (r.get("feats") as Array) == ["iron_body"] and int(r.call("feat_points")) == 0
		and absf(float(r.call("effective", "toughness")) - 36.0) < 1e-4)


func _yard_checks() -> void:
	party = yard.get("party")
	tr = yard.get("training")
	ok("the yard has its training ground", tr != null)
	if tr == null:
		return
	tr.connect("said", func(t: String) -> void: said.append(t))
	# a station for every skill, each drawn from library materials
	var skills_trained: Array = []
	for id: String in KTraining.stations():
		skills_trained.append(str((KTraining.station(id))["skill"]))
	var missing: Array = []
	for k: String in KProgress.SKILLS:
		if KProgress.NO_STATION.has(k):
			continue
		if not skills_trained.has(k) or tid(KTraining.for_skill(k)) == "":
			missing.append(k)
	ok("a station in the yard for every skill but those use alone teaches", missing.is_empty(), ", ".join(missing))
	# NEG: medicine is not a gym skill (the owner, 2026-12-13): no station teaches it
	ok("NEG: no station teaches medicine", not skills_trained.has("medicine") and KTraining.for_skill("medicine") == "", str(skills_trained))
	var bare: Array = []
	for id: String in (tr.get("things") as Dictionary):
		var node: Node3D = (tr.get("things") as Dictionary)[id]["node"]
		var meshes := node.find_children("*", "MeshInstance3D", true, false)
		var textured := meshes.size() > 0
		for mi_v: Variant in meshes:
			var sm := (mi_v as MeshInstance3D).material_override as ShaderMaterial
			textured = textured and sm != null and sm.get_shader_parameter("albedo_tex") != null
		if not textured:
			bare.append(str((tr.get("things") as Dictionary)[id]["station"]))
	ok("every station drawn, every piece in a library material", bare.is_empty(), ", ".join(bare))
	var stands_clear := true
	for id: String in (tr.get("things") as Dictionary):
		var at: Vector3 = (tr.call("stand_of", id) as Array)[0]
		stands_clear = stands_clear and absf(at.x) < 21.5 and absf(at.z) < 21.5
	ok("every stand inside the yard", stands_clear)
	var ms: Array = party.get("members")
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	# Kira to the wooden man, as a click sends her
	var wm := tid("wooden_man")
	var prog: RefCounted = KProgress.of(kira)
	var kp: RefCounted = KProgress.of(kiri)
	var past: Dictionary = party.call("order_interact", wm, [kira])
	ok("NEG: refused one already past what it teaches", float(prog.call("skill", "martial_arts")) < 40.0 or (not bool(past.get("ok", true)) and str(past.get("why", "")).contains("nothing more")), str(past.get("why", "")))
	for k: String in ["martial_arts", "athletics", "stealth"]:
		(prog.get("skills") as Dictionary)[k] = 15.0
		(kp.get("skills") as Dictionary)[k] = 15.0
	var res: Dictionary = party.call("order_interact", wm, [kira])
	ok("an order to a station taken", bool(res.get("ok", false)), str(res.get("why", "")))
	run(30.0)
	ok("she arrives and works it", (tr.get("trainees") as Dictionary).has(kira), str(kira.get("activity")))
	var ma_a := float(prog.call("skill", "martial_arts"))
	run(12.0)
	var ma_b := float(prog.call("skill", "martial_arts"))
	ok("martial arts grows at the wooden man", ma_b > ma_a, "%.3f -> %.3f" % [ma_a, ma_b])
	ok("the fight reads it (meta combat_stats)", absf(float((kira.get_meta("combat_stats") as Dictionary)["martial_arts"]) - float(prog.call("effective", "martial_arts"))) < 1e-4)
	var res2: Dictionary = party.call("order_interact", wm, [kiri])
	ok("NEG: a second refused while she is at it", not bool(res2.get("ok", true)), str(res2.get("why", "")))
	# another order takes her off it
	party.call("order_move", Vector3(2.0, 0.0, 4.0), [kira])
	run(0.2)
	ok("another order takes her off it", not (tr.get("trainees") as Dictionary).has(kira))
	var ma_c := float(prog.call("skill", "martial_arts"))
	run(10.0)
	ok("NEG: no more gain once off it", absf(float(prog.call("skill", "martial_arts")) - ma_c) < 1e-6)
	# the owner's ruling (growth.training): half the max skill, tapered 1 - (skill/cap)^2 before it, none at or past it
	var cap := KTraining.cap_of(KTraining.station("pell"))
	var pell := KTraining.station("pell")
	ok("a rep is the registry's pace (growth.training per_s x rep_s)", absf(KTraining.base_of(pell) - float(KTraining.TR["per_s"]) * float(pell["rep_s"])) < 1e-9 and not pell.has("base"), "%.6f" % KTraining.base_of(pell))
	ok("the cap half the max skill (50), the gong's its own 35", cap == 50.0 and KTraining.cap_of(KTraining.station("drill_gong")) == 35.0)
	ok("the taper: gentle low down, steep near the cap, nothing at it", absf(KProgress.taper(10.0, 50.0) - 0.96) < 1e-6 and absf(KProgress.taper(45.0, 50.0) - 0.19) < 1e-6 and KProgress.taper(50.0, 50.0) == 0.0)
	var tp: RefCounted = KProgress.new()
	tp.call("from_preset", {})
	(tp.get("skills") as Dictionary)["melee_atk"] = 20.0
	var g20 := float(tp.call("train", "melee_atk", 1.0, -1.0, cap))
	(tp.get("skills") as Dictionary)["melee_atk"] = 45.0
	var g45 := float(tp.call("train", "melee_atk", 1.0, -1.0, cap))
	var u45 := float(tp.call("use", "melee_atk", 1.0, -1.0, 100.0))
	ok("near the cap training gains far less than real use", g45 > 0.0 and g45 < u45 * 0.25 and g20 > g45, "%.4f at 20, %.4f at 45 (use %.4f)" % [g20, g45, u45])
	(tp.get("skills") as Dictionary)["melee_atk"] = cap
	ok("NEG: nothing trained at the cap", float(tp.call("train", "melee_atk", 1.0, -1.0, cap)) == 0.0)
	(prog.get("skills") as Dictionary)["melee_atk"] = cap
	party.call("order_interact", tid("pell"), [kira])
	run(4.0)
	ok("NEG: at the cap the station takes her not", not (tr.get("trainees") as Dictionary).has(kira) and absf(float(prog.call("skill", "melee_atk")) - cap) < 1e-6)
	# a punch at the post is over in a third of its rep: thrown three times; an elbow and a knee fill theirs
	(prog.get("skills") as Dictionary)["toughness"] = 15.0
	party.call("order_interact", tid("conditioning_post"), [kira])
	for i in 600:
		if (tr.get("trainees") as Dictionary).has(kira):
			break
		run(0.05)
	var fig: KCharFigure = kira.get("fig")
	var struck := {}
	var was := ["", 0.0]
	for i in 191:                        # (four reps of 2.4 s, but for the last step, which begins the fifth)
		run(0.05)
		var now := [fig._clip, fig.player.current_animation_position]
		if now[0] != was[0] or now[1] < was[1]:
			struck[now[0]] = int(struck.get(now[0], 0)) + 1
		was = now
	var post := ["cmu_punch_r1", "elbow_strike", "knee_strike", "cmu_punch_r2"]
	ok("at the post three punches to a rep, or an elbow, or a knee", post.map(func(c: String) -> int: return int(struck.get(c, 0))) == [3, 1, 1, 3], str(struck))
	# the lanes: run, and walked sneaking
	var at_a := float(kp.call("skill", "athletics"))
	party.call("order_interact", tid("running_lane"), [kiri])
	run(14.0)
	var ran := bool(kiri.get("_run"))
	run(14.0)
	ok("the running lane run end to end", (tr.get("trainees") as Dictionary).has(kiri) and ran and int(((tr.get("trainees") as Dictionary)[kiri] as Dictionary)["leg"]) >= 3,
		"legs %d" % int(((tr.get("trainees") as Dictionary).get(kiri, {"leg": 0}) as Dictionary)["leg"]))
	ok("athletics grows on it, and on the member", float(kp.call("skill", "athletics")) > at_a and absf(float(kiri.get("athletics")) - float(kp.call("effective", "athletics"))) < 1e-4)
	party.call("order_interact", tid("gravel_walk"), [kiri])
	run(30.0)
	ok("the gravel walk walked sneaking", (tr.get("trainees") as Dictionary).has(kiri) and bool(kiri.get("sneaking")))
	party.call("order_move", Vector3(0.0, 0.0, 6.0), [kiri])
	run(0.2)
	ok("NEG: off the gravel walk, no longer sneaking", not bool(kiri.get("sneaking")))
	# a fight's gain kept by one that grows
	var combat: Node = yard.get("combat")
	var fr: Dictionary = combat.call("enlist", kiri, "ally")
	if fr.is_empty():
		ok("a fight's gain kept (enlist)", false, "no figure")
		return
	var st: KCombatStats = fr["stats"]
	var d0 := float(kp.call("skill", "dodge"))
	st.grant_combat_xp("dodge", 1.0, st.dodge + 30.0)
	ok("a fight's gain kept by one that grows", float(kp.call("skill", "dodge")) > d0, "%.3f -> %.3f" % [d0, float(kp.call("skill", "dodge"))])
