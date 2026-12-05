extends SceneTree
## The ability bar and the Bus Wizard, the yard's test wizard (krator/combat/kcombat_abilities.gd, krator/party/ability_bar.gd,
## kparty_combat fire_arm / use_move / use_guard, party_yard's make_bus_wizard and Space), headless:
##   <godot> --headless --path godot --script res://tests/abilities_test.gd
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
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
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, each: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		if each.is_valid():
			each.call()
		t += 0.05


func ids_of(list: Array) -> Array:
	return list.map(func(a): return String((a as Dictionary)["id"]))


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 3:
		print("SKIP  no character pieces in this checkout")
		_end()
		return true
	for m_v: Variant in ms:                          # (athletics pinned at 50: the fight timed as these checks were written)
		(m_v as Node3D).set("athletics", 50.0)
		((m_v as Node3D).get("inv") as RefCounted).set("athletics", 50.0)
	var kira: Node3D = ms[0]
	var wiz: Node3D = ms[2]
	ok("the third member is the Bus Wizard", str(wiz.get("who")) == "The Bus Wizard" and wiz.has_meta("all_moves"), str(wiz.get("who")))
	# ---- before any fight: the bar shows what each would have, and enlists nobody
	var pre: Array = KCombatAbilities.of(combat, kira)
	var pre_ids := ids_of(pre)
	var wpre := ids_of(KCombatAbilities.of(combat, wiz))
	ok("before any fight the bar shows her guards, strikes and uses, and enlists nobody",
		pre_ids.has("guard:block") and pre.filter(func(a): return a["kind"] == "move").size() >= 3 and pre_ids.has("use:tend") and pre_ids.has("use:throw_stone")
		and not pre_ids.has("use:repair") and (combat.get("fighters") as Array).is_empty(), str(pre_ids))
	ok("... and the wizard's every arm and every use, a cyber mod's too", wpre.has("arm:arc_caster") and wpre.has("use:repair") and wpre.has("use:overclock")
		and wpre.has("use:gene_regen") and wpre.has("use:purge") and wpre.has("use:throw_knife"), str(wpre.filter(func(x): return String(x).begins_with("use:"))))
	# ---- Kira: the guards, her style's strikes at her skill, nothing carried
	combat.call("ready_member", kira)
	var kl: Array = KCombatAbilities.of(combat, kira)
	var kids := ids_of(kl)
	ok("Kira's bar has parry, block and dodge, and her own strikes", kids.has("guard:parry") and kids.has("guard:block") and kids.has("guard:dodge")
		and kl.filter(func(a): return a["kind"] == "move").size() >= 3 and kl.filter(func(a): return a["kind"] == "arm").is_empty(), str(kids.slice(0, 8)))
	# a higher skill opens more of them
	var kst := (combat.call("fighter", kira) as Dictionary)["stats"] as KCombatStats
	var was_ma := kst.martial_arts
	var was_ma2 := kst.melee_attack
	kst.martial_arts = 10.0
	kst.melee_attack = 10.0
	var low := KCombatAbilities.of(combat, kira).filter(func(a): return a["kind"] == "move").size()
	kst.martial_arts = 100.0
	kst.melee_attack = 100.0
	var high := KCombatAbilities.of(combat, kira).filter(func(a): return a["kind"] == "move").size()
	kst.martial_arts = was_ma
	kst.melee_attack = was_ma2
	ok("a higher skill opens more strikes", high > low, "%d at skill 10, %d at 100" % [low, high])
	# equipment opens its own
	combat.call("arm", kira, "rifle", "ap")
	ok("a rifle carried is a new icon", ids_of(KCombatAbilities.of(combat, kira)).has("arm:rifle"))
	(combat.get("armed") as Dictionary).erase(kira)
	# ---- the wizard: every arm, strikes of more than one style
	var wf: Dictionary = combat.call("ready_member", wiz)
	var wl: Array = KCombatAbilities.of(combat, wiz)
	var wids := ids_of(wl)
	var all_arms := KCombatArms.ARMS.keys().all(func(k): return wids.has("arm:" + String(k)))
	var styles := {}
	for a_v: Variant in wl:
		if (a_v as Dictionary)["kind"] == "move":
			styles[String((combat.get("links") as KCombatLinks).get_link(String(a_v["key"]))["style"])] = true
	ok("the wizard has every arm and every style's strikes", all_arms and styles.size() >= 3, "%d icons; styles %s" % [wl.size(), str(styles.keys())])
	ok("the wizard is at the top of every skill", float((wf["stats"] as KCombatStats).martial_arts) >= 99.0 and float((wf["stats"] as KCombatStats).ranged) >= 99.0)
	# ---- the bar draws them all, in a rectangle that scrolls
	var bar: Node = (yard.get("hud") as Node).get("abilities")
	party.call("select_index", 2)
	bar.call("_rebuild_if_changed")
	var grid := bar.get("_grid") as GridContainer
	var scroll := bar.get("_scroll") as ScrollContainer
	var n_icons := grid.get_child_count()
	var host_n := (bar.get("host_abilities") as Array).size()
	ok("the bar has an icon for each, square, with its name in the tooltip, and the wizard's own tools",
		n_icons == wl.size() + host_n and host_n == 5 and (grid.get_child(0) as Control).custom_minimum_size.x == (grid.get_child(0) as Control).custom_minimum_size.y
		and String((grid.get_child(0) as Control).tooltip_text).begins_with("Parry"), "%d icons" % n_icons)
	var rows := ceili(float(n_icons) / float(grid.columns))
	ok("more than it shows at once: it scrolls", rows * 63.0 > scroll.custom_minimum_size.y, "%d rows, %.0f px shown" % [rows, scroll.custom_minimum_size.y])
	# ---- the wizard's arms wait for the bar
	var fired: Array = []
	combat.connect("fired", func(s: Node3D, _t: Node3D, id: String, _h: bool, _d: float):
		if s == wiz:
			fired.append(id))
	var raiders: Array = yard.call("raid", 3, 12.0, 0.6)
	var w0: Vector3 = wiz.call("feet")
	for i in raiders.size():
		(raiders[i] as Node3D).position = Vector3(w0.x - 2.0 + 2.0 * i, 0.0, w0.z + 10.0)
	run(2.0)
	ok("left alone, the wizard fires nothing", fired.is_empty(), str(fired))
	var arc_icon: Dictionary = wl.filter(func(a): return a["id"] == "arm:arc_caster")[0]
	bar.call("use", arc_icon, false)
	ok("its arc caster's icon fires it, and the icon is then being made ready", fired.has("arc_caster") and float(combat.call("arm_ready_k", wiz, "arc_caster")) < 0.2,
		"%s, ready %.2f" % [str(fired), float(combat.call("arm_ready_k", wiz, "arc_caster"))])
	# right click: the next load
	var gren: Dictionary = wl.filter(func(a): return a["id"] == "arm:grenade")[0]
	var before := String(gren["ammo"])
	bar.call("use", gren, true)
	var now := String((combat.call("_armed_entry", wiz, "grenade") as Dictionary)["ammo"])
	ok("right click takes the grenade's next load", now != before, "%s -> %s" % [before, now])
	# a strike from the bar: it closes and throws that one
	var ai := wf["ai"] as KCombatAI
	var swept := {"n": 0}
	(wf["brain"] as KCombatBrain).action_executed.connect(func(act: Dictionary):
		if String(act.get("attack", "")) == "leg_sweep":
			swept["n"] = int(swept["n"]) + 1)
	var r: Dictionary = combat.call("use_move", wiz, "leg_sweep")
	run(4.0, func() -> void:
		if int(swept["n"]) == 0 and ai._next.is_empty():
			combat.call("use_move", wiz, "leg_sweep"))
	ok("the Leg Sweep icon closes on a raider and sweeps", bool(r.get("ok", false)) and int(swept["n"]) >= 1, "%s; %d sweeps" % [str(r.get("why", "")), int(swept["n"])])
	# ---- the uses: a stone thrown, wounds tended, a limb splinted, plate mended, a gene shot, a purge, a cyber mod
	var wst := wf["stats"] as KCombatStats
	fired.clear()
	(raiders[0] as Node3D).position = (wiz.call("feet") as Vector3) + Vector3(0.0, 0.0, 8.0)
	run(0.1)
	var thr: Dictionary = combat.call("use_tool", wiz, "throw_stone")
	run(1.0)
	ok("a stone is thrown and comes down", bool(thr.get("ok", false)) and fired.has("throw_stone"), "%s; %s" % [str(thr.get("why", "")), str(fired)])
	var knives0 := int((wiz.get("inv") as RefCounted).call("count", "throwing_knife"))
	combat.call("use_tool", wiz, "throw_knife")
	ok("a knife thrown is one fewer carried", int((wiz.get("inv") as RefCounted).call("count", "throwing_knife")) == knives0 - 1, "%d of %d" % [int((wiz.get("inv") as RefCounted).call("count", "throwing_knife")), knives0])
	wst.limbs["left_arm"]["bleed_rate"] = 3.0
	wst.limbs["left_arm"]["hp"] = 20.0
	wst.blood_pool = 60.0
	var band0 := int((wiz.get("inv") as RefCounted).call("count", "bandage"))
	var tr: Dictionary = combat.call("use_tool", wiz, "tend")
	ok("Tend binds the bleeding, gives back blood and the worst limb, and uses a bandage",
		bool(tr.get("ok", false)) and float(wst.limbs["left_arm"]["bleed_rate"]) < 0.5 and float(wst.limbs["left_arm"]["hp"]) > 20.0 and wst.blood_pool > 60.0
		and int((wiz.get("inv") as RefCounted).call("count", "bandage")) == band0 - 1, str(tr.get("why", "")))
	var again: Dictionary = combat.call("use_tool", wiz, "tend")
	ok("... and is not ready again at once", not bool(again.get("ok", false)) and String(again.get("why", "")).contains("again in"), str(again.get("why", "")))
	wst.limbs["right_leg"]["crippled"] = true
	var sp: Dictionary = combat.call("use_tool", wiz, "splint")
	ok("Splint sets a crippled leg", bool(sp.get("ok", false)) and not bool(wst.limbs["right_leg"]["crippled"]), str(sp.get("why", "")))
	var a0 := float(((wf["armor0"] as Dictionary)["chest"] as Dictionary)["armor_cut"])
	wst.limbs["chest"]["armor_cut"] = 0.0
	wst.status.apply("corroding", 0.5)
	var rp: Dictionary = combat.call("use_tool", wiz, "repair")
	ok("Repair brings plate back toward what it was and takes the acid off", bool(rp.get("ok", false)) and not wst.status.has("corroding")
		and (a0 <= 0.0 or float(wst.limbs["chest"]["armor_cut"]) > 0.5 * a0), "%s; plate %.2f of %.2f" % [str(rp.get("why", "")), float(wst.limbs["chest"]["armor_cut"]), a0])
	wst.limbs["head"]["hp"] = 30.0
	combat.call("use_tool", wiz, "gene_regen")
	run(3.0)
	ok("a regeneration gene shot mends over time", wst.status.has("regenerating") and float(wst.limbs["head"]["hp"]) > 38.0, "head %.0f" % float(wst.limbs["head"]["hp"]))
	combat.call("use_tool", wiz, "gene_adrenal")
	ok("an adrenal shot makes it faster than its best", wst.status.speed_mult() > 1.1, "%.2f" % wst.status.speed_mult())
	wst.status.apply("poisoned", 0.6)
	var pg: Dictionary = combat.call("use_tool", wiz, "purge")
	ok("a purgative takes the poison out", bool(pg.get("ok", false)) and not wst.status.has("poisoned"), str(pg.get("why", "")))
	combat.call("use_tool", wiz, "overclock")
	combat.call("use_tool", wiz, "targeting")
	ok("its cyber eye overclocks and targets: its clock runs fast, its blows land more", wst.status.time_scale() > 1.1 and wst.status.roll_own() < -0.1,
		"time %.2f, roll %.2f" % [wst.status.time_scale(), wst.status.roll_own()])
	var kira_uses := ids_of(KCombatAbilities.of(combat, kira))
	ok("Kira, with no cyber mod and no repair kit, has neither", not kira_uses.has("use:overclock") and not kira_uses.has("use:repair") and kira_uses.has("use:tend"), str(kira_uses))
	wst.status.clear()
	# block: the guarding stance, on and off
	combat.call("use_guard", wiz, "block")
	run(0.1)
	var on := bool(combat.call("guarding", wiz))
	combat.call("use_guard", wiz, "block")
	run(0.1)
	ok("Block puts the guarding stance on and takes it off", on and not bool(combat.call("guarding", wiz)))
	# ---- the status window: Skywatch's citizen rows and more
	(wf["stats"] as KCombatStats).status.apply("burning", 0.5)
	var hud := yard.get("hud") as Node
	hud.call("_refresh_status")
	var sd: Dictionary = (hud.get("status") as Node).get("current_data")
	var dkeys: Array = (sd.get("details", []) as Array).map(func(r): return String(r[0]))
	ok("the status window has the fight's bars (morale too), seven limbs, the shield, what is on it, its kit and the party as kin",
		(sd.get("combat_bars", []) as Array).size() == 8 and (sd.get("limbs", []) as Array).size() == 7
		and (sd.get("effects", []) as Array).any(func(e): return String(e["label"]) == "Burning")
		and dkeys.has("Arms") and dkeys.has("Skills") and dkeys.has("Stance") and (sd.get("social_ties", []) as Array).size() == 2
		and String(sd.get("combat_summary", "")) != "", "%s; %d ties" % [str(dkeys), (sd.get("social_ties", []) as Array).size()])
	# ---- Space stops the clock: nothing moves, a fire waits for it
	raiders = (yard.call("raid", 1, 12.0, 0.6) as Array) + raiders      # (a fresh one: however the fight went, a foe stands to aim at)
	run(0.2)
	yard.call("toggle_clock")
	var c0 := float(combat.get("_clock"))
	var p0: Vector3 = (raiders[0] as Node3D).call("feet")
	for i in 20:
		yard.call("_process", 0.05)
	var held: Dictionary = combat.call("fire_arm", wiz, "laser")
	ok("Space stops the clock: nobody moves, the bar says so, a laser waits", is_equal_approx(float(combat.get("_clock")), c0)
		and ((raiders[0] as Node3D).call("feet") as Vector3).is_equal_approx(p0) and bool(bar.get("paused")) and String(held.get("why", "")).contains("when the clock runs"))
	fired.clear()
	yard.call("toggle_clock")
	yard.call("_process", 0.05)
	ok("Space again: the clock runs, and the laser goes", fired.has("laser") and not bool(bar.get("paused")), str(fired))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
