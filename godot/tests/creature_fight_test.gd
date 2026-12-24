extends SceneTree
## Animals and machines in the fight (krator/combat/kcombat_bestiary.gd, kcombat_creature.gd; kparty_combat.add_creature),
## headless:   <godot> --headless --path godot --script res://tests/creature_fight_test.gd
## Every fauna rig the bestiary knows and the Mechs kit's walkers get stats and strikes, and the clips those strikes
## play; then fights with nobody at the keys: a lynx against a horse, two pairs whose reaches do not meet, a walker against
## two mules. PASS or FAIL per check; any FAIL exits 1.
const PartyCombat := preload("res://krator/party/kparty_combat.gd")

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func flat0(_x: float, _z: float) -> float:
	return 0.0


func new_fight() -> Node:
	var c := PartyCombat.new()
	c.name = "Combat"
	root.add_child(c)
	c.setup(null, false)
	return c


## steps the fight until it is over (or `seconds` pass); returns the winner ("" if none)
func run(combat: Node, seconds: float) -> String:
	var won := [""]
	combat.fight_over.connect(func(w: String) -> void: won[0] = w)
	var t := 0.0
	while t < seconds and won[0] == "":
		combat.call("step", 0.05)
		t += 0.05
	return won[0]


func _initialize() -> void:
	# ---- the bestiary ----
	var bad := []
	for k: String in KCombatBestiary.FAUNA.keys():
		var sp := KCombatBestiary.fauna(k)
		var rows := KCombatBestiary.links_for(sp)
		if float(sp["hp"]) <= 0.0 or rows.is_empty() or float(sp["reach"]) < 0.7:
			bad.append(k)
	ok("every fauna species has hit points, a reach and its strikes", bad.is_empty(), str(bad))
	var sp_horse := KCombatBestiary.fauna("horse")
	var sp_mam := KCombatBestiary.fauna("two-snout-mammoth")
	var sp_moth := KCombatBestiary.fauna("lodestar_moth")
	ok("hit points follow bulk: a moth, a horse, a mammoth", float(sp_moth["hp"]) < float(sp_horse["hp"]) and float(sp_horse["hp"]) < float(sp_mam["hp"]),
		"%.0f < %.0f < %.0f" % [sp_moth["hp"], sp_horse["hp"], sp_mam["hp"]])
	var low := KCombatBestiary.links_for(KCombatBestiary.fauna("rust_crab"))[0] as Dictionary
	ok("a low animal goes for the legs", String(low["target_zone"]).ends_with("_leg"), String(low["target_zone"]))
	var own := {}
	for k3: String in KCombatBestiary.FAUNA.keys():
		var e: Array = KCombatBestiary.FAUNA[k3]
		var mine := KCombatBestiary.links_for(KCombatBestiary.fauna(k3))
		var kin := KCombatBestiary.links_for(KCombatBestiary._spec(k3, "fauna", String(e[0]), e[1]))
		if mine != kin:
			own[k3] = float(mine[0]["base_dmg"]) / float(kin[0]["base_dmg"])
	ok("a species' blows are what its family and its bulk make them; the shell beetle's alone are a little lighter",
		own.size() == 1 and float(own.get("br_staghorn_beetle", 1.0)) < 1.0 and float(own.get("br_staghorn_beetle", 0.0)) > 0.9, str(own))
	var m_small := KCombatBestiary.mech("x", {"w": 1.0, "d": 1.0, "h": 1.6})
	var m_large := KCombatBestiary.mech("y", {"w": 4.0, "d": 4.0, "h": 9.0})
	ok("a walker's family by its height", m_small["family"] == "mech_small" and m_large["family"] == "mech_large")
	var st_m := KCombatBestiary.stats_for(m_large)
	st_m.apply_limb_damage("chest", 30.0, "cut", true)
	ok("a machine is plate: it does not bleed, and an EMP reaches it", float(st_m.limbs["chest"]["bleed_rate"]) == 0.0 and st_m.status.is_machine)
	var st_h := KCombatBestiary.stats_for(sp_horse)
	st_h.apply_limb_damage("chest", 30.0, "cut", true)
	ok("an animal bleeds", float(st_h.limbs["chest"]["bleed_rate"]) > 0.0)

	# ---- the bodies: every fauna rig, with its strikes' clips ----
	var spawner := KratorCaravanSpawner.new()
	root.add_child(spawner)
	var missing := []
	var built := 0
	for k2: String in KCombatBestiary.FAUNA.keys():
		var c := KCombatCreature.fauna(spawner, k2, flat0)
		if c == null:
			missing.append(k2 + " (no rig)")
			continue
		built += 1
		for mv: String in c.spec["moves"]:
			if not c.ap.has_animation("kc_" + mv):
				missing.append("%s kc_%s" % [k2, mv])
		for nm: String in ["knock_down", "ual_get_up", "hit_body", c.idle_clip, c.move_clip]:
			if not c.ap.has_animation(nm):
				missing.append("%s %s" % [k2, nm])
		c.free()
	ok("every fauna rig is a fighter with its clips", missing.is_empty() and built == KCombatBestiary.FAUNA.size(), "%d built; %s" % [built, str(missing)])

	# ---- the Mechs kit's walkers ----
	var loader := KratorVehiclesLoader.new()
	loader.load_textures = false
	var mech_keys := ["an_trooper", "iz_catulus", "iz_lictor", "iz_castra", "st_blade"]
	var mbad := []
	var fams := {}
	for mk: String in mech_keys:
		var mc := KCombatCreature.mech(loader, mk, 0, flat0)
		if mc == null:
			mbad.append(mk)
			continue
		fams[mk] = mc.spec["family"]
		for mv2: String in mc.spec["moves"]:
			if not mc.ap.has_animation("kc_" + mv2):
				mbad.append("%s kc_%s" % [mk, mv2])
		mc.free()
	ok("the Mechs kit's walkers are fighters with their clips", mbad.is_empty(), "%s %s" % [str(mbad), str(fams)])

	# ---- a lynx against a horse ----
	var combat := new_fight()
	var horse := KCombatCreature.fauna(spawner, "horse", flat0)
	var lynx := KCombatCreature.fauna(spawner, "suevite_lynx", flat0)
	combat.add_child(horse)
	combat.add_child(lynx)
	horse.position = Vector3(0, 0, 0)
	lynx.position = Vector3(6, 0, 3)
	var fh: Dictionary = combat.call("add_creature", horse, "party")
	var fl: Dictionary = combat.call("add_creature", lynx, "foe")
	ok("each is enlisted with its own strikes", not fh.is_empty() and not fl.is_empty() and (fl["ai"] as KCombatAI).moves().size() == 2 and String(((fl["ai"] as KCombatAI).moves()[0] as Dictionary)["attack"]).begins_with("suevite_lynx:"))
	var start := Vector2(lynx.position.x, lynx.position.z).distance_to(Vector2.ZERO)
	var played := {}
	var t := 0.0
	var winner := [""]
	combat.fight_over.connect(func(w: String) -> void: winner[0] = w)
	while t < 120.0 and winner[0] == "":
		combat.call("step", 0.05)
		t += 0.05
		for c2: KCombatCreature in [horse, lynx]:
			if c2.ap.current_animation.begins_with("kc_"):
				played[c2.ap.current_animation] = true
		if t > 1.0 and t < 1.1:
			start = minf(start, 99.0)
	ok("they close and strike: strikes are exchanged and their clips play", int(combat.get("exchanges")) > 0 and played.size() >= 2, "%d exchanges; %s" % [combat.get("exchanges"), str(played.keys())])
	ok("the fight ends with one of them down", winner[0] != "", "winner %s after %.1f s" % [winner[0], t])
	var loser: KCombatCreature = lynx if winner[0] == "party" else horse
	# its fall plays, and it lies on its side
	for i in 30:
		combat.call("step", 0.05)
	ok("the one down falls onto its side and lies there", absf(loser.pose.rotation.z) > 1.2, "roll %.2f" % loser.pose.rotation.z)
	combat.queue_free()

	# ---- one that has got inside the other's reach, and is after it as fast as it backs off: they do not walk away so for good ----
	var two_met := func(pair: Array, off_m: float) -> Array:
		var c0 := new_fight()
		var both: Array = pair.map(func(key: String) -> KCombatCreature: return KCombatCreature.fauna(spawner, key, flat0))
		for i2 in 2:
			c0.add_child(both[i2])
			both[i2].position = Vector3(off_m * (i2 - 0.5), 0, 0)
			c0.call("add_creature", both[i2], ["party", "foe"][i2])
		return [c0] + both
	for pair: Array in [["mule", "great-aurochs"], ["suevite_lynx", "br_staghorn_beetle"]]:
		var two: Array = two_met.call(pair, 6.0)
		var c1: Node = two.pop_front()
		var over := [false]
		c1.connect("fight_over", func(_w: String) -> void: over[0] = true)
		var t1 := 0.0
		var off := 0.0
		while t1 < 60.0 and not over[0]:
			c1.call("step", 0.05)
			t1 += 0.05
			off = maxf(off, maxf(two[0].position.length(), two[1].position.length()))
		ok("a %s and a %s, whose reaches do not meet, do not walk off but fight it out" % pair, over[0] and off < 40.0, "%.0f m off after %.0f s, %d blows" % [off, t1, c1.get("exchanges")])
		c1.queue_free()
	var close: Array = two_met.call(["mule", "great-aurochs"], 1.0)
	var c1n: Node = close.pop_front()
	var big: Dictionary = c1n.get("by_member")[close[1]]
	var blow: Dictionary = (big["ai"] as KCombatAI).moves()[0]
	(big["brain"] as KCombatBrain).queue_action({"type": "attack", "attack": blow["attack"], "target": c1n.get("by_member")[close[0]]["brain"]})
	var stood: Vector3 = close[1].position
	var hit := [false]
	(c1n.get("director") as KCombatDirector).exchange_contact.connect(func(_e: Dictionary, _r: Dictionary) -> void: hit[0] = true)
	for i3 in 60:
		if not hit[0]:
			c1n.call("step", 0.05)
	var drew: float = (close[1].position - stood).length()
	ok("one that strikes from metres too near draws back for its blow by a stride, no more", hit[0] and drew > 0.3 and drew <= KCombatDirector.BACK_M + 0.01, "%.2f m; it strikes from %.1f m and stood at 1.0" % [drew, blow["dist_m"]])
	c1n.queue_free()

	# ---- a walker against two mules ----
	var c2f := new_fight()
	var walker := KCombatCreature.mech(loader, "iz_lictor", 0, flat0)
	var mule_a := KCombatCreature.fauna(spawner, "mule", flat0)
	var mule_b := KCombatCreature.fauna(spawner, "mule", flat0)
	for b: Node3D in [walker, mule_a, mule_b]:
		c2f.add_child(b)
	walker.position = Vector3(0, 0, 0)
	mule_a.position = Vector3(7, 0, 0)
	mule_b.position = Vector3(-6, 0, 4)
	mule_b.who = "Mule 2"
	# (a walker works only with a pilot in its seat, kmech_crew.gd: a driver who is not in the fight sits in it)
	var driver := Node3D.new()
	driver.name = "Driver"
	c2f.add_child(driver)
	walker.crew.board(driver)
	c2f.call("add_creature", walker, "foe")
	c2f.call("add_creature", mule_a, "party")
	c2f.call("add_creature", mule_b, "party")
	var w2 := run(c2f, 180.0)
	var ws := (c2f.call("fighter", walker) as Dictionary)["stats"] as KCombatStats
	ok("the walker beats two mules", w2 == "foe", "winner %s; walker %s" % [w2, c2f.call("condition", walker)])
	ok("... and its plate took their blows without bleeding", ws.blood_pool >= ws.max_blood_pool - 0.01)

	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
