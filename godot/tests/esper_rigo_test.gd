extends SceneTree
## Rigo asks for help (esper.gd start_defence, es_sim_layer.gd talk hooks, es_fight.gd's party): walk up to him, press E,
## the talk window opens on him; "I'll stand with you" makes the party (the player walked by hand, and Rigo) and calls
## the raid on the fields; at the fields the fight takes the two of them in on the town's side, and a raider who falls
## leaves a body to search. Headless, with real frames (the fight needs them):
##   <godot> --headless --path godot --script res://tests/esper_rigo_test.gd
var es: Node3D = null
var f := 0
var fails := 0
var passes := 0
var stage := 0
var t := 0.0
var ci := -1
var seen_fight := false
var seen_body := false
var party_side := false
var shots := ""                  # --shots=<dir>: run windowed (GPU lane), the talk and the fight are pictured
var fight_t := -1.0


func shot(name: String) -> void:
	if shots != "" and DisplayServer.get_name() != "headless":
		var p := "%s/esper-rigo-%s.png" % [shots, name]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("shot ", p)


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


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
		if es.get("crowd") == null:
			print("SKIP  no character pieces in this checkout")
			quit(0)
			return true
		# ten in the morning: Rigo at his post
		var sky: Object = es.get("sky")
		sky.set("hour", 10.0)
		sim.call("jump_to", float(sky.get("day")), 10.0)
		ci = int(sim.call("hero_index", "rigo"))
		ok("the lancers' captain is Rigo", ci >= 0 and str(((sim.get("citizens") as Array)[ci] as Dictionary)["name"]) == "Rigo")
		stage = 1
		t = 0.0
		return false
	if stage == 1:
		# stand two metres in front of him (his own figure: es_heroes.gd, the pc_rigo preset), looking at him
		var heroes: Node = es.get("heroes")
		var rigo_m: Node3D = (heroes.get("members") as Dictionary).get("rigo") if heroes != null else null
		var hp3: Vector3 = rigo_m.call("feet") if rigo_m != null else Vector3.ZERO
		var hp := Vector2(hp3.x, hp3.z)
		var cp: Dictionary = {"outdoor": rigo_m != null and rigo_m.visible}
		var w: CharacterBody3D = es.get("walker")
		var stand := hp + Vector2(0.0, 2.0)
		es.call("_place_walker", stand.x, stand.y)
		es.call("_look_from", Vector3(stand.x, es.call("height_at", stand.x, stand.y) + 1.62, stand.y), Vector3(hp.x, es.call("height_at", hp.x, hp.y) + 1.3, hp.y))
		t += dt
		if (rigo_m != null and rigo_m.visible and t > 1.0) or t > 40.0:
			if rigo_m != null:
				var pt := rigo_m.get("portrait") as Texture2D
				print("      Rigo (%s, portrait %s) at %s (visible %s); the walker at %s" % [str(rigo_m.get("pid")), str(pt.get_size()) if pt != null else "none", str(hp3.snappedf(0.1)), str(rigo_m.visible), str(w.global_position.snappedf(0.1))])
				ok("Rigo is his own character: the pc_rigo preset, with the portrait made for him (not the 144x176 silhouette)", str(rigo_m.get("pid")) == "pc_rigo" and pt != null and pt.get_width() != 144)
			else:
				print("      Rigo has no figure")
			key(KEY_E)
			var talk: Object = es.get("talk")
			var open: bool = talk != null and bool(talk.call("is_open"))
			var nm := str((talk.get("_open_npc") as Dictionary).get("talk_name", "")) if open else ""
			ok("walked up to him, E opens the talk window on Rigo (\"%s\")" % nm, open and nm == "Rigo", "outdoor %s at %s" % [str(cp["outdoor"]), str(hp)])
			if not open:
				print("esper_rigo_test: %d passed, %d failed" % [passes, fails])
				quit(1)
				return true
			talk.call("_refresh_host_actions")
			stage = 15
			t = 0.0
		return false
	if stage == 15:
		# a few frames for the window to be drawn, then (windowed) its picture, and the answer
		t += 1.0
		if t < 6.0:
			return false
		shot("talk")
		var talk: Object = es.get("talk")
		if true:
			var btns: Array = talk.get("_host_btns")
			var label := str((btns[0] as Button).text) if not btns.is_empty() else ""
			ok("he asks: the window offers \"%s\"" % label, label == "I'll stand with you")
			talk.call("_on_host_action_pressed", 0)
			var party: Node3D = es.get("party")
			var ms: Array = party.get("members") if party != null else []
			var raid: Dictionary = sim.get("raid")
			ok("said yes: a party of two, the player walked by hand and Rigo (%s); the raid called on the %s, the clock running (%sx)" % [", ".join(ms.map(func(m: Node3D) -> String: return str(m.get("who")))), str(raid.get("target", "")), str(es.get("clock_rate"))],
				ms.size() == 2 and bool((ms[0] as Node3D).get("manual")) and str((ms[1] as Node3D).get("who")) == "Rigo" and not raid.is_empty() and str(raid["target"]) == "fields"
				and float(es.get("clock_rate")) > 0.0 and bool(((sim.get("citizens") as Array)[ci] as Dictionary).get("in_party", false)))
			talk.call("close_talk")
			stage = 2
			t = 0.0
		return false
	if stage == 2:
		# out to the fields: the leader taken there (as if walked), Rigo following on his own
		var party2: Node3D = es.get("party")
		var raid2: Dictionary = sim.get("raid")
		var lead: Node3D = party2.call("leader")
		if not raid2.is_empty() and raid2.has("target_pt") and t < 0.2:
			var tp: Vector2 = raid2["target_pt"]
			var spot := Vector3(tp.x + 14.0, es.call("height_at", tp.x + 14.0, tp.y), tp.y)
			lead.position = spot
			(party2.get("members") as Array)[1].position = spot + Vector3(2.0, 0.0, 0.0)
		t += dt
		var fight: Node = sim.get("fight")
		var combat: Node = fight.get("combat") if fight != null else null
		if combat != null and bool(fight.get("active")):
			if not seen_fight:
				fight_t = t
			if fight_t >= 0.0 and t - fight_t > 4.0 and t - fight_t < 4.0 + dt * 1.5:
				# the eye beside the leader, looking into the fight
				shot("fight")
			seen_fight = true
			var fl: Dictionary = combat.call("fighter", lead)
			var fr: Dictionary = combat.call("fighter", (party2.get("members") as Array)[1])
			party_side = str(fl.get("side", "")) == "party" and str(fr.get("side", "")) == "party"
		var law: Node = es.get("law")
		if law != null and not (law.get("bodies") as Dictionary).is_empty():
			seen_body = true
		if (seen_fight and seen_body) or t > 260.0 or (not raid2.is_empty() and str(raid2.get("state", "")) in ["contact", "over"] and t > 5.0 and not seen_fight):
			ok("at the fields the raid is fought for real, the player and Rigo in it on the town's side", seen_fight and party_side, "raid %s, %.0f s" % [str(raid2.get("state", "gone")), t])
			ok("a raider who falls leaves a body to search", seen_body, "%.0f s" % t)
			print("esper_rigo_test: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false
