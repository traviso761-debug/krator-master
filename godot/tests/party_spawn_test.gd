extends SceneTree
## Bringing people into the Party Yard (party_yard.gd spawn(), krator/party/spawn_panel.gd) with what they hold, the
## state they come in and their stance (player, ally, neutral, hostile), and changing a stance after. Headless:
##   <godot> --headless --path godot --script res://tests/party_spawn_test.gd
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var panel: Node = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	# (a headless window is 64 pixels and will not be resized: the canvas is stretched to a real screen's, so what is on it can be clicked)
	root.content_scale_size = Vector2i(1600, 900)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


func fighter(m: Node3D) -> Dictionary:
	return combat.call("fighter", m) as Dictionary


func ai_of(m: Node3D) -> KCombatAI:
	return fighter(m).get("ai") as KCombatAI


func ring_color(m: Node3D) -> Variant:
	var r := m.get_node_or_null("FoeRing") as MeshInstance3D
	return (r.material_override as StandardMaterial3D).albedo_color if r != null else null


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	combat.set("routs", false)        # (a lone hostile against four breaks and leaves the field in seconds: morale_test has that)
	panel = yard.get("spawn_ui")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here (no character pieces in this checkout)")
		quit(0)
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]

	# the panel: what it offers and what it gives
	var people_n := int((panel.get("people_btn") as OptionButton).item_count)
	var right_n := int((panel.get("right_btn") as OptionButton).item_count)
	var left_n := int((panel.get("left_btn") as OptionButton).item_count)
	panel.call("set_spec", {"people": "izani", "sex": "male", "right": "msh_izani_legion_gladius", "left": "iziz_ornate_shield", "skill": 1.0, "status": ["wounded", "bleeding"], "stance": "ally"})
	var sp: Dictionary = panel.call("spec")
	ok("the panel offers %d peoples, %d right-hand and %d left-hand choices, six states and four stances; it gives what was set: %s" % [people_n, right_n, left_n, str(sp)],
		people_n >= 15 and right_n > 50 and left_n > 50 and str(sp["people"]) == "izani" and str(sp["sex"]) == "male" and (sp["hold"] as Dictionary).get("R") == "msh_izani_legion_gladius"
		and (sp["hold"] as Dictionary).get("L") == "iziz_ornate_shield" and float(sp["skill"]) == 1.0 and (sp["status"] as Array).has("wounded") and (sp["status"] as Array).has("bleeding") and str(sp["stance"]) == "ally")
	panel.call("set_spec", {"right": "own", "left": "own"})
	var sp_own: Dictionary = panel.call("spec")
	ok("\"their people's own\" is the people's own arms: %s" % str(sp_own["hold"]), (sp_own["hold"] as Dictionary).get("R") == "msh_izani_legion_hasta" and (sp_own["hold"] as Dictionary).get("L") == "msh_izani_legion_parma")
	panel.call("set_spec", {"right": "none", "left": "none"})
	ok("bare hands are nothing held", (panel.call("spec") as Dictionary)["hold"].is_empty())

	# the panel takes the mouse: a real click on "Place" arms it, a click on the ground then places, Esc-like disarm
	var pb: Button = panel.get("place_btn")
	var at_btn: Vector2 = pb.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = pressed
		ev.position = at_btn
		ev.global_position = at_btn
		root.push_input(ev, true)
	var armed_by_click := str(panel.get("armed"))
	var before_n: int = (yard.get("spawned") as Array).size()
	var took: bool = yard.call("_spawn_click", root.get_visible_rect().size * Vector2(0.5, 0.62))
	ok("a click on the panel's Place button reaches it (armed: \"%s\"), and a click on the ground then brings someone in" % armed_by_click,
		armed_by_click == "place" and took and (yard.get("spawned") as Array).size() == before_n + 1)
	panel.call("disarm")

	# an ally, armed and hurt
	var ally: Node3D = yard.call("spawn", sp, Vector3(3.0, 0.0, -2.0))
	var fa: Dictionary = fighter(ally)
	var st := fa.get("stats") as KCombatStats
	var fig := ally.get("fig") as KCharFigure
	ok("an ally comes in holding what was chosen (%s, %s)" % [str(fig.held.get("R")), str(fig.held.get("L"))], ally != null and fig.held.get("R") == "msh_izani_legion_gladius" and fig.held.get("L") == "iziz_ornate_shield")
	ok("as wounded and bleeding: chest %d of %d, bleeding %.1f; the hover says \"%s\"" % [int(float(st.limbs["chest"]["hp"])), int(float(st.limbs["chest"]["max_hp"])), float(st.limbs["chest"]["bleed_rate"]), str(combat.call("condition", ally))],
		absf(float(st.limbs["chest"]["hp"]) - float(st.limbs["chest"]["max_hp"]) * 0.6) < 0.5 and float(st.limbs["chest"]["bleed_rate"]) > 1.0 and str(combat.call("condition", ally)).contains("bleeding"))
	ok("allied: of the party's side, not in the party, a blue ring under him, fighting with a sword", str(fa["side"]) == "party" and not (party.get("members") as Array).has(ally) and (ring_color(ally) as Color).b > 0.8
		and str(ai_of(ally).style) == "sword" and str(combat.call("stance_of", ally)) == "ally")

	# a neutral and a hostile
	var neutral: Node3D = yard.call("spawn", {"people": "jimjam", "sex": "female", "hold": {}, "skill": 0.75, "status": ["exhausted"], "stance": "neutral"}, Vector3(-4.0, 0.0, -3.0))
	var foe: Node3D = yard.call("spawn", {"people": "fellgangs", "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.6, "status": ["crippled_leg"], "stance": "hostile"}, Vector3(4.0, 0.0, -8.0))
	var stn := fighter(neutral).get("stats") as KCombatStats
	var stf := fighter(foe).get("stats") as KCombatStats
	ok("a neutral comes in worn out (poise %d of %d), a yellow ring; a hostile with an axe and a crippled leg, a red ring" % [int(stn.poise), int(stn.max_poise)],
		stn.poise < stn.max_poise * 0.3 and (ring_color(neutral) as Color).g > 0.6 and (ring_color(foe) as Color).r > 0.5 and (ring_color(foe) as Color).g < 0.1
		and bool(stf.limbs["left_leg"]["crippled"]) and str(ai_of(foe).style) == "axe")
	# (what the lambda sees is kept in a Dictionary: it has its own copy of a local bool, and one set there was lost)
	var seen := {"neutral_targeted": false, "neutral_struck_first": false}
	run(6.0, func() -> bool:
		for fv: Variant in combat.get("fighters"):
			var ai := (fv as Dictionary)["ai"] as KCombatAI
			if ai.target == ai_of(neutral):
				seen["neutral_targeted"] = true
		if ai_of(neutral).target != null:
			seen["neutral_struck_first"] = true
		return ai_of(foe).out)
	var ally_on_foe := ai_of(ally).target == ai_of(foe) or ai_of(foe).out
	ok("the fight is between the party's side and the hostile: the ally goes for him (%s); the neutral goes for nobody and nobody for her (%s, %s)" % [str(ally_on_foe), str(seen["neutral_targeted"]), str(seen["neutral_struck_first"])],
		ally_on_foe and not seen["neutral_targeted"] and not seen["neutral_struck_first"])

	# struck, the neutral takes a side
	run(8.0, func() -> bool: return ai_of(foe).out)
	combat.call("order_attack", [kira], neutral)
	run(10.0, func() -> bool: return str(combat.call("stance_of", neutral)) != "neutral")
	ok("sent at the neutral, Kira strikes her, and she turns hostile to the party (%s)" % str(combat.call("stance_of", neutral)), str(combat.call("stance_of", neutral)) == "hostile" and str(fighter(neutral)["side"]) == "foe")

	# changing stances: the ally into the party, a sister out of it
	ok("the ally made player-controlled joins the party: in its members, its ring gone", bool(combat.call("set_stance", ally, "player")) and (party.get("members") as Array).has(ally) and ring_color(ally) == null and str(fighter(ally)["side"]) == "party")
	party.call("select", kiri)
	ok("Kiri made neutral leaves the party (out of the selection, the selection still someone's), a yellow ring under her",
		bool(combat.call("set_stance", kiri, "neutral")) and not (party.get("members") as Array).has(kiri) and not (party.get("selected") as Array).has(kiri)
		and not (party.get("selected") as Array).is_empty() and str(fighter(kiri)["side"]) == "neutral" and (ring_color(kiri) as Color).g > 0.6)
	ok("and back again", bool(combat.call("set_stance", kiri, "player")) and (party.get("members") as Array).has(kiri))
	var only: Array = (party.get("members") as Array).duplicate()
	for i in range(only.size() - 1):
		combat.call("set_stance", only[i], "ally")
	ok("the party's last member cannot be sent away", not bool(combat.call("set_stance", only[only.size() - 1], "hostile")) and (party.get("members") as Array).size() == 1)

	# a player-controlled one brought in mid fight is enlisted with its state
	yard.call("spawn", {"people": "fellgangs", "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.6, "status": [], "stance": "hostile"}, Vector3(-3.0, 0.0, -9.0))
	var pc: Node3D = yard.call("spawn", {"people": "xanadu", "sex": "female", "hold": {"R": "msh_xanadu_spear"}, "skill": 1.25, "status": ["badly_wounded"], "stance": "player"}, Vector3(0.0, 0.0, 4.0))
	var stp := fighter(pc).get("stats") as KCombatStats
	ok("one brought in as the player's with a foe about joins the party and the fight, badly wounded (head %d of %d) and a champion (melee %.0f)" % [int(float(stp.limbs["head"]["hp"])), int(float(stp.limbs["head"]["max_hp"])), stp.melee_attack],
		(party.get("members") as Array).has(pc) and str(fighter(pc)["side"]) == "party" and absf(float(stp.limbs["head"]["hp"]) - float(stp.limbs["head"]["max_hp"]) * 0.45) < 0.5)

	# a wave: five at once, neutral, each with a pack of provisions on the back, kept together as one party
	var panel2: CanvasLayer = yard.get("spawn_ui")
	panel2.call("set_spec", {"people": "dasri", "sex": "male", "right": "own", "left": "own", "stance": "neutral", "count": 5, "packs": "provisions", "band": true, "status": []})
	var sp2: Dictionary = panel2.call("spec")
	var waves_before: int = (yard.get("waves") as Array).size()
	var lead: Node3D = yard.call("spawn", sp2, Vector3(8.0, 0.0, -12.0))
	var wv: Array = (yard.get("waves") as Array)
	var wave: Array = (wv[wv.size() - 1] as Dictionary)["members"] if wv.size() > waves_before else []
	var packed := 0
	var food := 0
	for m_v: Variant in wave:
		var inv: RefCounted = (m_v as Node3D).get("inv")
		if (inv.get("worn") as Dictionary).has("back"):
			packed += 1
		if int(inv.call("count", "bread")) >= 3:
			food += 1
	var min_gap := 1e9
	for i in range(wave.size()):
		for j in range(i + 1, wave.size()):
			min_gap = minf(min_gap, ((wave[i] as Node3D).call("feet") as Vector3).distance_to((wave[j] as Node3D).call("feet")))
	ok("the panel's wave (%d, packs %s, one party %s): %d come in at once in a wedge (%.1f m apart at the least), %d with a pack on the back, %d with bread in it" % [int(sp2["count"]), str(sp2["packs"]), str(sp2["band"]), wave.size(), min_gap, packed, food],
		int(sp2["count"]) == 5 and wave.size() == 5 and lead == wave[0] and min_gap > 0.9 and packed == 5 and food == 5)
	# the wave's first walks off; the rest follow him (no fight on: whoever is still hostile is made neutral)
	for m_v2: Variant in combat.call("standing", "foe"):
		combat.call("set_stance", m_v2, "neutral")
	(lead as Node3D).call("go_to", [Vector3(14.0, 0.0, 2.0)], {})
	var tt := 0.0
	while tt < 14.0:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		yard.call("_step_waves")
		tt += 0.05
	var lf: Vector3 = lead.call("feet")
	var far := 0.0
	for m_v3: Variant in wave:
		far = maxf(far, ((m_v3 as Node3D).call("feet") as Vector3).distance_to(lf))
	ok("kept together: the first walked 15 m off and the rest followed (the farthest %.1f m from him)" % far, lf.distance_to(Vector3(14.0, 0.0, 2.0)) < 1.0 and far < 5.0)

	print("party_spawn_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
