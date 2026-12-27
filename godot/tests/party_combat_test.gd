extends SceneTree
## The party at a fight (krator/party/kparty_combat.gd, krator/combat/kcombat_ai.gd; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/party_combat_test.gd
## The twin sisters in the yard, raiders in at the gate, and nobody at the keys: the autopilots close, strike and
## defend, somebody goes down, the fight ends. Then the player's orders: attack that one, hold here. PASS or FAIL per
## check; any FAIL exits 1.
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var f := 0
var fails := 0
var passes := 0
var said: Array = []
var downs: Array = []
var overs: Array = []
var crowd_worst := 99.0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


## the yard's own frame, without its camera: the party, then the fight
func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


## a fighter made whole again between the test's sections (each tests its own thing, not how the last fight wore her)
func whole(m: Node3D) -> void:
	var f: Dictionary = combat.call("fighter", m)
	if f.is_empty() or (f["ai"] as KCombatAI).out:
		return
	var st := f["stats"] as KCombatStats
	for z: String in KCombatStats.LIMBS:
		st.limbs[z]["hp"] = st.limbs[z]["max_hp"]
		st.limbs[z]["bleed_rate"] = 0.0
		st.limbs[z]["crippled"] = false
	st.blood_pool = st.max_blood_pool
	st.poise = st.max_poise
	st.pain = 0.0
	st.stamina = st.max_stamina


func ai_of(m: Node3D) -> KCombatAI:
	return (combat.call("fighter", m) as Dictionary).get("ai") as KCombatAI


func brain_of(m: Node3D) -> KCombatBrain:
	return (combat.call("fighter", m) as Dictionary).get("brain") as KCombatBrain


func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		print("FAIL  the run stopped on a script error")
		quit(1)
		return true
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here: no character pieces in this checkout")
		quit(0)
		return true
	combat.connect("said", func(t: String): said.append(t))
	combat.connect("fighter_down", func(m: Node3D, _by: Node3D, zone: String): downs.append([m, zone]))
	combat.connect("fight_over", func(w: String): overs.append(w))
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]

	# ---- peace: the party is its own, nothing of the fight on it
	run(0.5)
	ok("before any foe, nobody is enlisted", (combat.get("fighters") as Array).is_empty() and not (kira.get("pose_by") as Callable).is_valid())

	# ---- a raid, and nobody at the keys
	var raiders: Array = yard.call("raid", 3, 12.0, 0.6)
	ok("three raiders stand at the gate, each a fighter with its own head", raiders.size() == 3 and (combat.get("fighters") as Array).size() == 3 + (party.get("members") as Array).size(),
		"%d raiders, %d fighters" % [raiders.size(), (combat.get("fighters") as Array).size()])
	if raiders.size() < 3:
		quit(1)
		return true
	ok("the sisters are enlisted with them, armed as they stand", ai_of(kira) != null and ai_of(kira).style == "sword" and brain_of(kira).idle_clip == "ual_sword_idle",
		"style %s, guard %s" % [ai_of(kira).style if ai_of(kira) != null else "-", brain_of(kira).idle_clip if brain_of(kira) != null else "-"])
	ok("each knows strikes it can make", ai_of(kira).moves().size() >= 3 and ai_of(raiders[0]).moves().size() >= 3,
		"sister %d, raider %d" % [ai_of(kira).moves().size(), ai_of(raiders[0]).moves().size()])
	# a fight is real use (growth.use, the owner's ruling): every gain in it heard, and the longest exchange
	var fight_gains: Array = []
	var e_max := [0.0]
	for fv0: Variant in combat.get("fighters") as Array:
		var b0 := brain_of((fv0 as Dictionary)["member"])
		if b0 != null and b0.stats != null:
			b0.stats.xp_gained.connect(func(sk: String, d: float, v: float) -> void: fight_gains.append([sk, d, v]))
	(combat.get("director") as KCombatDirector).exchange_started.connect(func(ex: Dictionary) -> void: e_max[0] = maxf(e_max[0], float(ex.get("contact_t", 0.0)) + 0.12))
	var start_gap := flat(raiders[0].call("feet"), kira.call("feet"))
	run(1.0)
	ok("the raiders come on", flat(raiders[0].call("feet"), kira.call("feet")) < start_gap - 1.0 and bool(raiders[0].get("moving")),
		"%.1f m -> %.1f m" % [start_gap, flat(raiders[0].call("feet"), kira.call("feet"))])
	ok("a fight is on, and a fighter stands in her guard, posed by her brain", bool(combat.get("fighting")) and brain_of(kiri).drive_figure
		and (kiri.get("fig") as KCharFigure)._clip in ["ual_sword_idle", "combat_idle", "idle", "walk", "run"], str((kiri.get("fig") as KCharFigure)._clip))
	var t_first := run(30.0, func() -> bool: return int(combat.get("exchanges")) >= 1)
	ok("blows are traded with nobody at the keys", int(combat.get("exchanges")) >= 1, "first after %.1f s" % (t_first + 1.0))
	var t_fight := run(240.0, func() -> bool:
		for a_v: Variant in combat.get("fighters") as Array:
			for b_v: Variant in combat.get("fighters") as Array:
				var fa: Dictionary = a_v
				var fb: Dictionary = b_v
				if fa != fb and str(fa["side"]) == str(fb["side"]) and not (fa["ai"] as KCombatAI).out and not (fb["ai"] as KCombatAI).out:
					crowd_worst = minf(crowd_worst, flat((fa["member"] as Node3D).call("feet"), (fb["member"] as Node3D).call("feet")))
		return not overs.is_empty())
	# the bound: per_s x the longest exchange x the heaviest weight (1.2) x the best outcome (1.25) x the stronger rule's
	# top (6), the level damp at most 1: within it every gain of the fight
	var per_s := KCombatStats.use_per_s()
	# the registry's own number, read from its file here (the owner's day length moves it: 0.0005919 until 2026-12-13)
	var reg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://krator/sim/params.json"))
	var reg_s := float(reg["params"]["growth.use"]["value"]["per_s"])
	var bound := per_s * maxf(e_max[0], 0.3) * 1.2 * 1.25 * 6.0
	var worst := 0.0
	var any_g := false
	for g_v: Variant in fight_gains:
		var gd: float = (g_v as Array)[1]
		worst = maxf(worst, gd)
		any_g = any_g or gd > 0.0
	ok("a fight's gains are the registry's pace (growth.use per_s x the exchange's seconds x its weight)", any_g and worst <= bound and reg_s > 0.0 and absf(per_s - reg_s) < 1e-9,
		"%d gains, the largest %.6f, the bound %.6f (per_s %.7f, exchange %.2f s)" % [fight_gains.size(), worst, bound, per_s, e_max[0]])
	# the old grant (0.85-1.2 an exchange, before the rate) at even skill 50, the weakest weight: far past the bound
	var old_g := KCombatStats.skill_gain(50.0, 0.85, 50.0, 1.0)
	ok("NEG: the old rate (0.85 an exchange) is caught", old_g > bound * 50.0, "%.4f vs the bound %.6f" % [old_g, bound])
	var struck_p := 0
	var struck_f := 0
	for fv: Variant in combat.get("fighters") as Array:
		var fd: Dictionary = fv
		if str(fd["side"]) == "party":
			struck_p += (fd["ai"] as KCombatAI).attacks
		else:
			struck_f += (fd["ai"] as KCombatAI).attacks
	ok("nobody stands on a comrade", crowd_worst >= 0.6, "nearest two of a side %.2f m apart at their closest" % crowd_worst)
	ok("both sides strike of their own accord", struck_p >= 2 and struck_f >= 2, "the sisters %d, the raiders %d" % [struck_p, struck_f])
	ok("the fight comes to an end", overs.size() == 1, "%s after %.0f s, %d exchanges, %d down" % [str(overs), t_fight, int(combat.get("exchanges")), downs.size()])
	ok("somebody went down, and was said to", downs.size() >= 2 and said.size() >= downs.size(), "%d down; said: %s" % [downs.size(), str(said.slice(0, 4))])
	var lost: Array = combat.call("standing", "foe" if (not overs.is_empty() and str(overs[0]) == "party") else "party")
	ok("the losing side has nobody standing", lost.is_empty(), str(lost.size()))
	# nobody is left hung in a strike that will never land, or walking where they lie
	var stuck := PackedStringArray()
	var wandering := PackedStringArray()
	run(3.0)
	for fv2: Variant in combat.get("fighters") as Array:
		var fd2: Dictionary = fv2
		var br := fd2["brain"] as KCombatBrain
		var m2 := fd2["member"] as Node3D
		if not (fd2["ai"] as KCombatAI).out and br.state != KCombatBrain.State.IDLE:
			stuck.append("%s %d" % [str(m2.get("who")), int(br.state)])
		var p: Vector3 = m2.call("feet")
		if is_nan(p.x) or absf(p.x) > 40.0 or absf(p.z) > 40.0 or ((fd2["ai"] as KCombatAI).out and bool(m2.get("moving"))):
			wandering.append(str(m2.get("who")))
	ok("after it, the standing are at rest and the fallen lie still", stuck.is_empty() and wandering.is_empty(), "stuck %s, astray %s" % [str(stuck), str(wandering)])
	var winners: Array = combat.call("standing", str(overs[0]) if not overs.is_empty() else "party")
	if not winners.is_empty() and str(overs[0]) == "party":
		var w: Node3D = winners[0]
		ok("the fight over, a sister is her own again", not brain_of(w).drive_figure and (w.get("fig") as KCharFigure)._clip in ["idle", str(w.get("_idle"))],
			str((w.get("fig") as KCharFigure)._clip))
	var down_fig_ok := true
	for d_v: Variant in downs:
		var dm: Node3D = (d_v as Array)[0]
		if not ai_of(dm).out or brain_of(dm).state != KCombatBrain.State.DOWNED:
			down_fig_ok = false
	ok("the fallen stay down", down_fig_ok)
	# ... on the ground, not standing frozen: each one's head is near the earth, and stays there
	run(4.0)
	var heads := PackedStringArray()
	var high := 0
	for d_v2: Variant in downs:
		var dm2: Node3D = (d_v2 as Array)[0]
		var sk2 := (dm2.get("fig") as KCharFigure).skeleton
		var hy := (sk2.global_transform * sk2.get_bone_global_pose(sk2.find_bone("Head")).origin).y - (dm2.call("feet") as Vector3).y
		heads.append("%.2f" % hy)
		if hy > 0.75:
			high += 1
	ok("... lying on the ground: no fallen head higher than a knee", high == 0 and not downs.is_empty(), "heads at %s m" % ", ".join(heads))

	# ---- orders: a second raid, the clock stopped while they are given
	var alive: Array = combat.call("standing", "party")
	if alive.size() >= 1:
		for w_v: Variant in alive:
			whole(w_v as Node3D)
		var raid2: Array = yard.call("raid", 2, 13.0, 0.45)
		var her: Node3D = alive[0]
		party.call("select", her)
		var far_one: Node3D = raid2[1] if flat(raid2[1].call("feet"), her.call("feet")) > flat(raid2[0].call("feet"), her.call("feet")) else raid2[0]
		# as the player gives it: a right click on him
		var o: Vector3 = (far_one.call("feet") as Vector3) + Vector3(0.2, 9.0, 0.3)
		var d: Vector3 = ((far_one.call("feet") as Vector3) + Vector3(0, 1.0, 0) - o).normalized()
		ok("the pointer on a raider says who he is and what a click does", str(combat.call("hover", o, d)).contains("attack") and str(combat.call("hover", o, d)).contains(str(far_one.get("who"))),
			str(combat.call("hover", o, d)).replace("\n", " / "))
		ok("a right click on him is taken as an attack order", bool(combat.call("click", o, d, true, false)) and ai_of(her).ordered == ai_of(far_one))
		run(0.6)
		ok("she goes for the one she was sent at, not the nearer", ai_of(her).target == ai_of(far_one), str(ai_of(her).target.label if ai_of(her).target != null else "nobody"))
		# a place to hold: she walks there though a raider is on her, and fights from it
		var post := Vector3(-9.0, 0.0, -9.0)
		party.call("order_move", post)
		combat.call("note_move", party.get("selected"))
		ok("sent to a place, she is marching and seeks no fight", ai_of(her).marching and ai_of(her).ordered == null and ai_of(her).post != null)
		run(0.4)
		ok("... and walks", bool(her.get("moving")) or brain_of(her).state != KCombatBrain.State.IDLE, "state %d" % int(brain_of(her).state))
		var t_hold := run(120.0, func() -> bool: return (combat.call("standing", "foe") as Array).is_empty() or (combat.call("standing", "party") as Array).is_empty())
		ok("the second fight ends too", (combat.call("standing", "foe") as Array).is_empty() or (combat.call("standing", "party") as Array).is_empty(), "%.0f s" % t_hold)
		if not ai_of(her).out:
			run(8.0)
			ok("one who holds ends at her post", flat(her.call("feet"), ai_of(her).post if ai_of(her).post != null else post) < HOLD_NEAR or ai_of(her).post == null,
				"%.1f m from it" % flat(her.call("feet"), post))
	# the clock stopped: nothing moves
	var dir := combat.get("director") as KCombatDirector
	var raid3: Array = yard.call("raid", 1, 14.0, 0.4)
	run(0.3)
	dir.set_tactical_pause(true)
	var at0: Vector3 = raid3[0].call("feet")
	for i in range(20):
		combat.call("step", 0.05)
	ok("the clock stopped, a raider stands where he was", flat(at0, raid3[0].call("feet")) < 0.001)
	dir.set_tactical_pause(false)
	run(1.0)
	ok("... and on again he comes", flat(at0, raid3[0].call("feet")) > 0.5 or brain_of(raid3[0]).state != KCombatBrain.State.IDLE)

	# ---- aimed strikes: what an aim costs
	var links := combat.get("links") as KCombatLinks
	var jab := links.get_link("jab_l")                      # made for the head
	var cut := links.get_link("attack")                     # made for the chest
	ok("a strike at the chest it was made for costs nothing; at the head, something; at a leg, more",
		is_zero_approx(KCombatLinks.aim_penalty(cut, "chest", links.rules)) and KCombatLinks.aim_penalty(cut, "head", links.rules) > 0.1
		and KCombatLinks.aim_penalty(cut, "left_leg", links.rules) > KCombatLinks.aim_penalty(cut, "head", links.rules),
		"chest %.2f, head %.2f, leg %.2f" % [KCombatLinks.aim_penalty(cut, "chest", links.rules), KCombatLinks.aim_penalty(cut, "head", links.rules), KCombatLinks.aim_penalty(cut, "left_leg", links.rules)])
	ok("a jab cannot be turned to a leg; aimed at the head it lands there", KCombatLinks.aim(jab, "left_leg", links.rules).is_empty()
		and str(KCombatLinks.aim(jab, "head", links.rules).get("target_zone", "")) == "head" and bool(KCombatLinks.aim(jab, "head", links.rules).get("aimed", false)))

	# ---- by hand, from her own eyes
	var up: Array = combat.call("standing", "party")
	var him: Node3D = raid3[0]
	if not up.is_empty() and not ai_of(him).out:
		var me: Node3D = up[0]
		for o_v: Variant in up:
			if o_v != me:
				ai_of(o_v as Node3D).hold_at(Vector3(-16.0, 0.0, -16.0))     # (her sister out of it: the blows counted are mine)
		whole(me)
		party.call("select", me)
		party.call("set_first_person", true)
		var thrown := ai_of(me).attacks
		var met := int(combat.get("exchanges"))
		combat.call("order_attack", [him], me)
		ai_of(him).attack(ai_of(me))      # (he comes for her, not for those held off at the side)
		run(30.0, func() -> bool: return int(combat.get("exchanges")) > met and flat(him.call("feet"), me.call("feet")) < 3.0)      # (he has the yard to cross; the blows counted are between us two)
		ok("walked by hand, she throws nothing of her own accord, though she is struck at", ai_of(me).manual and ai_of(me).attacks == thrown and int(combat.get("exchanges")) > met,
			"%d thrown, %d exchanges" % [ai_of(me).attacks - thrown, int(combat.get("exchanges")) - met])
		# what a look is on: his head, his chest, his knee
		var sk := (him.get("fig") as KCharFigure).skeleton
		var eye: Vector3 = (me.call("feet") as Vector3) + Vector3(0.0, 1.62, 0.0)
		var seen := PackedStringArray()
		for jn: String in ["Head", "Spine2", "LeftLeg"]:
			var jp: Vector3 = sk.global_transform * sk.get_bone_global_pose(sk.find_bone(jn)).origin
			var on: Dictionary = combat.call("aim", eye, (jp - eye).normalized())
			seen.append(str(on.get("zone", "-")) if on.get("foe") == him else "nobody")
		ok("a look at his head, his chest and his knee finds each", seen == PackedStringArray(["head", "chest", "left_leg"]), str(seen))
		var sky: Dictionary = combat.call("aim", eye, Vector3(0.0, 1.0, 0.0))
		ok("a look at the sky finds nobody", sky.is_empty())
		ok("the crosshair says who, what part, how it is and what the buttons do",
			str(combat.call("aim_text", eye, ((sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin) - eye).normalized(), me)).contains("[ head"),
			str(combat.call("aim_text", eye, ((sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin) - eye).normalized(), me)).replace("\n", " / "))
		# too far off, no blow; near, a blow at the leg that lands on the leg
		var his: Vector3 = him.call("feet")
		me.call("place", his + Vector3(0.0, 0.0, 6.0))
		run(0.1)
		var far: Dictionary = combat.call("strike", me, him, "left_leg", false)
		ok("from six metres off a blow is refused, and she is told why", not bool(far.get("ok", true)) and str(far.get("why", "")) == "Out of reach", str(far))
		var begun: Array = []
		var landed: Array = []
		var dir2 := combat.get("director") as KCombatDirector
		var mine := brain_of(me)
		dir2.exchange_started.connect(func(ex: Dictionary):
			if ex.get("attacker") == mine:
				begun.append(ex["link"]))
		dir2.exchange_contact.connect(func(ex: Dictionary, rep: Dictionary):
			if ex.get("attacker") == mine and rep.get("limb_report") is Dictionary:
				landed.append(str((rep["limb_report"] as Dictionary).get("limb", ""))))
		var leg0 := float((combat.call("fighter", him)["stats"] as KCombatStats).limbs["left_leg"]["hp"])
		var struck := 0
		var held_feet := false
		for i in range(14):
			if ai_of(me).out or ai_of(him).out or landed.size() >= 2:
				break
			his = him.call("feet")
			if brain_of(me).state == KCombatBrain.State.IDLE:
				me.call("place", his + (((me.call("feet") as Vector3) - his) * Vector3(1, 0, 1)).normalized() * 1.5)
				var res: Dictionary = combat.call("strike", me, him, "left_leg", i % 2 == 1)
				if bool(res.get("ok", false)):
					struck += 1
					held_feet = held_feet or not bool(combat.call("can_walk", me))
			run(1.5)
		ok("near enough, her blows by hand are thrown", struck >= 2 and begun.size() >= 2 and ai_of(me).attacks - thrown >= 2, "%d struck, %d begun" % [struck, begun.size()])
		var all_leg := not begun.is_empty()
		for l_v: Variant in begun:
			if str((l_v as Dictionary).get("target_zone", "")) != "left_leg" or not bool((l_v as Dictionary).get("aimed", false)):
				all_leg = false
		ok("each is aimed at the leg she looked at, at its cost", all_leg and float((begun[0] as Dictionary).get("aim_penalty", 0.0)) > 0.0,
			"penalty %.2f" % (float((begun[0] as Dictionary).get("aim_penalty", 0.0)) if not begun.is_empty() else -1.0))
		var only_leg := true
		for z_v: Variant in landed:
			if str(z_v) != "left_leg":
				only_leg = false
		ok("what lands, lands on that leg and hurts it", landed.size() >= 1 and only_leg and float((combat.call("fighter", him)["stats"] as KCombatStats).limbs["left_leg"]["hp"]) < leg0,
			"%s; the leg %.0f -> %.0f" % [str(landed), leg0, float((combat.call("fighter", him)["stats"] as KCombatStats).limbs["left_leg"]["hp"])])
		ok("mid blow, her feet are held", held_feet)
		combat.call("defend", me, "parry")
		combat.call("defend", me, "dodge")
		run(1.0)
		# ---- and told what to go for, back on her own
		party.call("set_first_person", false)
		if not ai_of(me).out:
			# (she is made whole and the one she has been cutting at sent off: this is about the order, not how long she lasts)
			var mst := combat.call("fighter", me)["stats"] as KCombatStats
			for z: String in KCombatStats.LIMBS:
				mst.limbs[z]["hp"] = mst.limbs[z]["max_hp"]
				mst.limbs[z]["bleed_rate"] = 0.0
				mst.limbs[z]["crippled"] = false
			mst.blood_pool = mst.max_blood_pool
			KCombatMorale.recover(mst, 70.0)         # (her nerve too)
			ai_of(him).hold_at(Vector3(17.0, 0.0, -17.0))
			var fresh: Array = yard.call("raid", 1, 12.0, 0.5)
			var he: Node3D = fresh[0]
			begun.clear()
			ok("an order to go for the right leg is taken", int(combat.call("order_aim", [me], "right_leg")) == 1 and ai_of(me).prefer_zone == "right_leg")
			combat.call("order_attack", [me], he)
			run(60.0, func() -> bool: return begun.size() >= 3 or ai_of(he).out or ai_of(me).out)
			var for_leg := 0
			for l_v2: Variant in begun:
				if str((l_v2 as Dictionary).get("target_zone", "")) == "right_leg":
					for_leg += 1
			ok("on her own again she strikes, and goes for the leg she was told to", begun.size() >= 1 and for_leg >= 1, "%d of %d at the right leg" % [for_leg, begun.size()])

	print("party_combat_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


const HOLD_NEAR := 5.0
