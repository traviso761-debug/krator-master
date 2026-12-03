extends SceneTree
## Pictures of Rigo's defence won and its captives (esper.gd's captives on krator/party/kcaptives.gd), on the GPU lane:
##   ESPER_CAPTIVE_OUT=<stem> <godot> --path godot --resolution 1600x900 --script res://tests/esper_captive_shot.gd
## Rigo joins the player, the Bani Qaht come for the outer gardens and are fought; once it is won <stem>-carry.png is
## Rigo carrying a raider put down out cold (over his shoulder, the raider's coat hanging), and <stem>-pole.png the watch
## house's prisoner pole and cage with a raider on each.
var scene: Node3D = null
var sim: Node = null
var frame := 0
var phase := 0
var t_real := 0.0
var t_phase := 0.0
var town_side := Vector2.ZERO
var shot_in := -1
var out := ""
var ordered := false


func _initialize() -> void:
	out = OS.get_environment("ESPER_CAPTIVE_OUT")
	scene = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _phase(p: int) -> void:
	phase = p
	t_phase = 0.0


func _process(dt: float) -> bool:
	frame += 1
	if frame < 6:
		return false
	t_real += dt
	t_phase += dt
	if t_real > 900.0:
		print("esper_captive_shot: timed out in phase ", phase)
		quit(1)
		return true
	if phase == 0:
		sim = scene.get("sim")
		if sim == null or scene.get("crowd") == null:
			print("esper_captive_shot: no sim or no crowd")
			quit(1)
			return true
		# ten in the morning (as esper_rigo_test): Rigo at his post, then he joins and the raid is called
		var sky: Object = scene.get("sky")
		sky.set("hour", 10.0)
		sim.call("jump_to", float(sky.get("day")), 10.0)
		var r: Dictionary = scene.call("start_defence", int(sim.call("hero_index", "rigo")))
		if r.is_empty():
			print("esper_captive_shot: no raid")
			quit(1)
			return true
		var tp: Vector2 = r["target_pt"]
		town_side = (Vector2(0.0, -20.0) - tp).normalized()
		_phase(1)
		return false
	if phase == 1 and t_phase < 0.3:
		# the two out at the fields (as if walked there)
		var raid0: Dictionary = sim.get("raid")
		var party0: Node3D = scene.get("party")
		if not raid0.is_empty() and raid0.has("target_pt") and party0 != null and (party0.get("members") as Array).size() >= 2:
			var tp0: Vector2 = raid0["target_pt"]
			var spot := Vector3(tp0.x + 14.0, scene.call("height_at", tp0.x + 14.0, tp0.y), tp0.y)
			(party0.get("members") as Array)[0].position = spot
			(party0.get("members") as Array)[1].position = spot + Vector3(2.0, 0.0, 0.0)
	var fight: Node = sim.get("fight")
	var party: Node3D = scene.get("party")
	var cap: Node = scene.get("captives")
	if phase == 1:
		if fight != null and bool(fight.get("active")):
			# (two against a band can be cut down, and then there is no one to carry: for the pictures they are hardened
			# veterans, so the fight is won with Rigo on his feet)
			var cmb: Node = fight.get("combat")
			for m_v0: Variant in party.get("members") as Array:
				var fr0: Dictionary = cmb.call("fighter", m_v0) if cmb != null else {}
				if not fr0.is_empty():
					var st: KCombatStats = fr0["stats"]
					for k0: String in ["toughness", "melee_defense", "dodge", "melee_attack"]:
						st.set(k0, 90.0)
					st.recalculate_derived(true)
			_phase(2)
		return false
	if phase == 2:
		if fight != null and bool(fight.get("active")):
			return false
		scene.set("clock_rate", 60.0)
		var kept: Dictionary = fight.get("kept") if fight != null else {}
		print("esper_captive_shot: over; %d raiders kept out cold, captives %s" % [kept.size(), str(cap != null)])
		if kept.is_empty() or cap == null:
			quit(1)
			return true
		# (for the pictures: the raiders kept stay out cold, and one of the party put down in the melee comes to now,
		# as he would in a minute, to carry them off; the fight itself is the sim's, won by whoever won it)
		var fallen: Dictionary = cap.get("fallen")
		var now := float(cap.get("t"))
		for m_v: Variant in fallen:
			var fr: Dictionary = fallen[m_v]
			if str(fr["as"]) != "out":
				continue
			fr["wake_at"] = now if (party.get("members") as Array).has(m_v) else now + 600.0
		_phase(3)
		return false
	if phase == 3:
		# Rigo, the fight won, carries one off: the picture once he has him up and is walking
		var rigo: Node3D = null
		var carries: Dictionary = cap.get("carries")
		for h_v: Variant in party.get("hauls") as Array:
			var h: Dictionary = h_v
			var cr: Dictionary = carries.get(str(h["thing"]), {})
			if bool(cr.get("lifted", false)):
				rigo = h["members"][0]
		if rigo == null and (party.get("hauls") as Array).is_empty() and t_phase > 3.0 and not ordered:
			# nobody took one up when it ended (Rigo was down then): the first of the party on his feet does now
			var members: Array = (party.get("members") as Array).duplicate()
			members.sort_custom(func(a: Node3D, b: Node3D) -> bool: return not bool(a.get("manual")) and bool(b.get("manual")))
			for m_v2: Variant in members:
				var mm: Node3D = m_v2
				if bool(cap.call("is_out_cold", mm)) or (cap.get("fallen") as Dictionary).has(mm):
					if fmod(t_phase, 2.0) < 0.03:
						print("esper_captive_shot: %s is down still (%s)" % [mm.get("who"), str(((cap.get("fallen") as Dictionary).get(mm, {}) as Dictionary).get("as", ""))])
					continue
				var best: Node3D = null
				var bd := 1e9
				for k_v: Variant in (fight.get("kept") as Dictionary).keys():
					var kb: Node3D = k_v
					if bool(cap.call("is_out_cold", kb)) and kb.global_position.distance_to(mm.global_position) < bd:
						bd = kb.global_position.distance_to(mm.global_position)
						best = kb
				if best != null:
					mm.set("manual", false)
					var res: Dictionary = cap.call("npc_carry", [mm], best, str(cap.call("nearest_free", best.global_position)))
					print("esper_captive_shot: %s sent to carry %s: %s" % [mm.get("who"), best.get("who"), str(res.get("ok", false))])
					ordered = true
					break
		if rigo != null and t_phase > 1.0:
			var f := Vector3(sin(float(rigo.get("yaw"))), 0.0, cos(float(rigo.get("yaw"))))
			var side := Vector3(f.z, 0.0, -f.x)
			var at: Vector3 = rigo.call("feet")
			scene.set("walk_mode", false)
			scene.call("_look_from", at + f * 2.4 + side * 2.2 + Vector3(0.0, 1.6, 0.0), at + Vector3(0.0, 1.2, 0.0))
			if shot_in < 0:
				shot_in = 8
			shot_in -= 1
			if shot_in <= 0:
				scene.call("_capture", out + "-carry.png")
				shot_in = -1
				_phase(4)
		elif t_phase > 40.0:
			print("esper_captive_shot: nobody carried a raider")
			_phase(4)
		return false
	if phase == 4:
		# the pole and the cage: a raider bound on each (those still lying taken there at once)
		var rs: Dictionary = cap.get("restraints")
		var kept2: Array = (fight.get("kept") as Dictionary).keys()
		var pole := ""
		var cage := ""
		for rid: String in rs:
			if str((rs[rid] as Dictionary)["kind"]) == "pole":
				pole = rid
			elif str((rs[rid] as Dictionary)["kind"]) == "cage":
				cage = rid
		var held := 0
		for rid2: String in [pole, cage]:
			if rid2 == "":
				continue
			for m_v: Variant in ((rs[rid2] as Dictionary)["held"] as Array):
				if m_v != null:
					held += 1
		var k := 0
		for rid3: String in [pole, cage]:
			if rid3 == "" or k >= kept2.size():
				continue
			var hl: Array = (rs[rid3] as Dictionary)["held"]
			if hl.has(null) or hl.is_empty():
				# (the first kept who can be: one in someone's arms is put in by him, one come to is gone)
				var bound := false
				while k < kept2.size() and not bound:
					var b: Node3D = kept2[k]
					k += 1
					bound = bool(cap.call("bind", b, rid3))
				if not bound:
					print("esper_captive_shot: could not bind at ", rid3)
		var pa: Vector3 = (rs[pole] as Dictionary)["at"]
		var ca: Vector3 = (rs[cage] as Dictionary)["at"]
		var mid := (pa + ca) * 0.5
		var yaw := float((rs[pole] as Dictionary)["yaw"])
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		scene.set("walk_mode", false)
		scene.call("_look_from", mid + fwd * 7.0 + Vector3(0.0, 2.2, 0.0), mid + Vector3(0.0, 1.0, 0.0))
		print("esper_captive_shot: pole %s, cage %s, %d already held" % [pa, ca, held])
		for m_v5: Variant in (cap.get("captives") as Dictionary).keys():
			var rc: Dictionary = (cap.get("captives") as Dictionary)[m_v5]
			var fg := (m_v5 as Node3D).get("fig") as KCharFigure
			print("esper_captive_shot: %s held at %s, clip %s (has %s, playing %s), slaved %s" % [rc["who"], rc["restraint"], rc.get("clip", ""),
				str(fg != null and fg.player.has_animation(str(rc.get("clip", "")))), fg._clip if fg != null else "-", str((m_v5 as Node3D).get("slaved"))])
		shot_in = 30
		_phase(5)
		return false
	if phase == 5:
		var rs2: Dictionary = cap.get("restraints")
		var mid2 := Vector3.ZERO
		var yaw2 := 0.0
		for rid4: String in rs2:
			mid2 += ((rs2[rid4] as Dictionary)["at"] as Vector3) * 0.5
			yaw2 = float((rs2[rid4] as Dictionary)["yaw"])
		var fwd2 := Vector3(sin(yaw2), 0.0, cos(yaw2))
		scene.call("_look_from", mid2 + fwd2 * 7.0 + Vector3(0.0, 2.2, 0.0), mid2 + Vector3(0.0, 1.0, 0.0))
		shot_in -= 1
		if shot_in <= 0:
			scene.call("_capture", out + "-pole.png")
			quit(0)
			return true
	return false
