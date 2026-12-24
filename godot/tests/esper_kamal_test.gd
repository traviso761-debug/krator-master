extends SceneTree
## Kamal and the band's ride (es_heroes.gd, es_sim_layer.gd's talk hooks and raiding camp, esper.gd start_raid_with_kamal,
## es_fight.gd party_side "raiders"): Kamal (the pc_kamal preset) stands by the fire at the raiding camp; E talks to
## him; "I'll ride with you" makes the party, and the band rides from the camp at once; at the gardens the player and
## Kamal fight on the raiders' side against the lancers; the cut is paid out of the take; the fallen are bodies; when
## the band is home Kamal leaves the party, and Rigo will have nothing to do with the player.
##   <godot> --headless --path godot --script res://tests/esper_kamal_test.gd [-- --shots=<dir>]
var es: Node3D = null
var f := 0
var fails := 0
var passes := 0
var stage := 0
var t := 0.0
var shots := ""
var seen_fight := false
var sides_ok := false
var fight_t := -1.0
var kamal: Node3D = null


func shot(name: String) -> void:
	if shots != "" and DisplayServer.get_name() != "headless":
		var p := "%s/esper-kamal-%s.png" % [shots, name]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("shot ", p)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func done() -> bool:
	print("esper_kamal_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.substr(8)
	es = (load("res://esper.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(es)


func key(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.pressed = true
	es.call("_unhandled_input", ev)


func _process(dt: float) -> bool:
	f += 1
	if f < 5:
		return false
	var sim: Node3D = es.get("sim")
	if stage == 0:
		if es.get("crowd") == null or es.get("heroes") == null:
			print("SKIP  no character pieces in this checkout")
			quit(0)
			return true
		var sky: Object = es.get("sky")
		sky.set("hour", 10.0)
		sim.call("jump_to", float(sky.get("day")), 10.0)
		kamal = ((es.get("heroes") as Node).get("members") as Dictionary).get("kamal")
		var rc: Vector2 = sim.get("raid_camp")
		var kf: Vector3 = kamal.call("feet") if kamal != null else Vector3.ZERO
		ok("Kamal is his own character (pc_kamal), by the fire at the raiding camp %.0f m out" % rc.length(),
			kamal != null and str(kamal.get("pid")) == "pc_kamal" and Vector2(kf.x, kf.z).distance_to(rc) < 4.0, "at %s, the camp %s" % [str(kf.snappedf(0.1)), str(rc.snappedf(0.1))])
		stage = 1
		return false
	if stage == 1:
		var kf2: Vector3 = kamal.call("feet")
		var stand := Vector2(kf2.x, kf2.z) + Vector2(1.4, 1.4)
		es.call("_place_walker", stand.x, stand.y)
		es.call("_look_from", Vector3(stand.x, es.call("height_at", stand.x, stand.y) + 1.62, stand.y), Vector3(kf2.x, kf2.y + 1.3, kf2.z))
		t += dt
		if t < 1.5:
			return false
		shot("camp")
		key(KEY_E)
		var talk: Object = es.get("talk")
		var open: bool = talk != null and bool(talk.call("is_open"))
		var nm := str((talk.get("_open_npc") as Dictionary).get("talk_name", "")) if open else ""
		ok("walked up to him at the camp, E opens the talk window on Kamal (\"%s\")" % nm, open and nm == "Kamal")
		if not open:
			return done()
		talk.call("_refresh_host_actions")
		stage = 15
		t = 0.0
		return false
	if stage == 15:
		t += 1.0
		if t < 6.0:
			return false
		shot("talk")
		var talk2: Object = es.get("talk")
		var btns: Array = talk2.get("_host_btns")
		var label := str((btns[0] as Button).text) if not btns.is_empty() else ""
		ok("he offers: the window says \"%s\"" % label, label == "I'll ride with you")
		talk2.call("_on_host_action_pressed", 0)
		var party: Node3D = es.get("party")
		var ms: Array = party.get("members") if party != null else []
		var raid: Dictionary = sim.get("raid")
		var from_ok: bool = not raid.is_empty() and (raid.get("from_v", Vector2.INF) as Vector2).distance_to(sim.get("raid_camp")) < 1.0
		ok("said yes: a party of the player and Kamal; the band rides from the raiding camp now, the clock at 1x (%s)" % ", ".join(ms.map(func(m: Node3D) -> String: return str(m.get("who")))),
			ms.size() == 2 and str((ms[1] as Node3D).get("who")) == "Kamal" and from_ok and bool(raid.get("with_player", false)) and is_equal_approx(float(es.get("clock_rate")), KGamePace.game_min_per_s() * 60.0)
			and str(sim.get("fight_side")) == "raiders", "raid %s, contact in %.1f min" % [str(raid.get("state", "")), float(raid.get("t_contact", 0.0)) - float(sim.get("clock_min"))])
		talk2.call("close_talk")
		es.set("clock_rate", 120.0)     # (to the contact sooner: the fight holds the clock to 1x once it is on)
		stage = 2
		t = 0.0
		return false
	if stage == 2:
		var party2: Node3D = es.get("party")
		var raid2: Dictionary = sim.get("raid")
		var lead: Node3D = party2.call("leader")
		# (taken there as if run: a few metres on the band's side of the gardens)
		if not raid2.is_empty() and t < 0.2:
			var tp: Vector2 = raid2["target_pt"]
			var away: Vector2 = ((raid2["from_v"] as Vector2) - tp).normalized()
			var spot2 := tp + away * 16.0
			var spot := Vector3(spot2.x, es.call("height_at", spot2.x, spot2.y), spot2.y)
			lead.position = spot
			(party2.get("members") as Array)[1].position = spot + Vector3(2.0, 0.0, 0.0)
		t += dt
		var fight: Node = sim.get("fight")
		var combat: Node = fight.get("combat") if fight != null else null
		if combat != null and bool(fight.get("active")):
			if not seen_fight:
				fight_t = t
			seen_fight = true
			if t - fight_t > 3.5 and t - fight_t < 3.5 + dt * 1.5:
				# the eye on the gardens the band rides at (es.yaw: forward is (-sin, -cos))
				var tp3: Vector2 = raid2["target_pt"]
				var d3 := tp3 - Vector2(lead.position.x, lead.position.z)
				es.set("yaw", atan2(-d3.x, -d3.y))
				es.set("pitch", -0.05)
			if t - fight_t > 4.0 and t - fight_t < 4.0 + dt * 1.5:
				shot("fight")
			var fl: Dictionary = combat.call("fighter", lead)
			var fk: Dictionary = combat.call("fighter", (party2.get("members") as Array)[1])
			var raider_party := 0
			var lancer_foe := 0
			for b_v: Variant in (fight.get("bodies") as Dictionary).keys():
				var fb: Dictionary = combat.call("fighter", (fight.get("bodies") as Dictionary)[b_v])
				if fb.is_empty():
					continue
				if str(b_v).contains(".rider.") and str(fb["side"]) == "party":
					raider_party += 1
				elif str(b_v).begins_with("es.cit.") and str(fb["side"]) == "foe":
					lancer_foe += 1
			if str(fl.get("side", "")) == "party" and str(fk.get("side", "")) == "party" and raider_party > 0 and lancer_foe > 0:
				sides_ok = true
		var st := str(raid2.get("state", "gone"))
		if seen_fight and st in ["contact", "over"] or t > 320.0 or (st in ["contact", "over"] and not seen_fight and t > 5.0):
			ok("at the gardens the raid is fought for real, the player and Kamal with the riders against the lancers", seen_fight and sides_ok, "raid %s (%s), %.0f s" % [st, str(raid2.get("outcome", "")), t])
			var cut_said := raid2.has("cut")
			ok("the raid struck, the cut is reckoned (%s)" % (", ".join(raid2.get("cut", [])) if not (raid2.get("cut", []) as Array).is_empty() else "nothing taken"), cut_said)
			var me: Node3D = (party2.get("members") as Array)[0]
			var inv: RefCounted = me.get("inv")
			var got := 0.0
			for g: String in ["water", "grain", "salt", "dates"]:
				got += float(inv.call("amount", "esper_" + g))
			ok("what the cut said is in the player's pack (%.1f)" % got, (raid2.get("cut", []) as Array).is_empty() == (got <= 0.0))
			# (the town may break the raid: the share of a raid that did take is paid the same way)
			var g0 := float(inv.call("amount", "esper_grain"))
			var won := {"id": "test.won", "with_player": true, "take": {"grain": 300.0, "salt": 0.5}, "riders": 30}
			es.call("_on_raid_struck", won)
			var dg := float(inv.call("amount", "esper_grain")) - g0
			ok("a raid that took 300 grain among 30 riders pays the player 15 (1.5 shares); too little salt pays nothing (%.1f grain; %s)" % [dg, str(won.get("cut", []))],
				absf(dg - 15.0) < 0.11 and float(inv.call("amount", "esper_salt")) <= 0.0)
			var dl: Node = sim.get("dead_layer")
			var rep: Dictionary = dl.call("report")
			ok("the fallen are left as bodies (es_dead: %d fell; %s)" % [int(rep["fell"]), str(rep["records"])], int(rep["fell"]) > 0)
			es.set("clock_rate", 3000.0)
			stage = 3
			t = 0.0
		return false
	if stage == 3:
		t += dt
		if str(es.get("venture")) == "" or t > 60.0:
			var party3: Node3D = es.get("party")
			var heroes: Node = es.get("heroes")
			ok("the band home, Kamal leaves the party and goes back to his fire", str(es.get("venture")) == "" and (party3.get("members") as Array).size() == 1 and str(heroes.get("joined")) == "",
				"venture %s, %d in the party, %.0f s" % [str(es.get("venture")), (party3.get("members") as Array).size(), t])
			var rci: int = int(sim.call("hero_index", "rigo"))
			ok("Rigo will have nothing to do with one who rode with the Qaht", (sim.call("get_talk_actions", rci) as Array).is_empty() and str((sim.call("hero_lines", "rigo") as Array)[0]).contains("rode with"))
			return done()
	return false
