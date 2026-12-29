extends SceneTree
## Skywatch's citizens on the shared item mechanics (krator/items), headless:
##   <godot> --headless --path godot --script res://tests/skywatch_items_test.gd
## Every citizen owns an inventory; a good in a citizen's hands is an item in it, with its weight; porters load by their
## own strength; shopping is carried home before it is in the pantry; two porters take a crate of a heavy good between
## them, the mate the crate's length behind the lead and both with their hands on it; an overloaded citizen walks
## slower; a hand cart carries what its puller can pull; the status window shows a citizen's load. And through all of it
## the goods ledger still closes to nothing. Porters with nothing to carry wait on the paving by the dock, out of everyone's
## way and the carts', and those who sit do so on it. PASS or FAIL per check; any FAIL exits 1.
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KMover := preload("res://krator/kmover.gd")        # (KMover.warp: somebody is where the test puts them, and is not walked there from where they were)
const Feet := preload("res://tests/character/walker_feet_test.gd")
var sw: Node3D = null
var sim: Node3D = null
var f := 0
var fails := 0
var passes := 0
var done := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	done = true
	sim = sw.get("sim_layer") as Node3D
	_run()
	print("skywatch_items_test: %d passed, %d failed" % [passes, fails])
	sw.queue_free()
	quit(1 if fails > 0 else 0)
	return true


## the town by its own frames, its clock at 1: whoever is drawn on his way is moved in every frame, though the whole town's poses are worked
## out only ten times a second, no cart hops along or is put back, and the feet of two porters with a crate hold the ground
func _goes_on(lead: Dictionary, two: Array) -> void:
	var cits: Array = sim.get("citizens")
	sim.set("_last_sky_abs_min", -INF)         # (the day and night above were stepped without the sky)
	var was := {}                              # citizen, or cart: where it was the frame before
	var seen := {"moves": 0, "halts": 0, "who": {}, "carts": 0, "hops": 0}
	var frame := func() -> void:
		var now: float = float(sim.get("sim_minute")) + float(sim.get("_accum_min"))
		sim.call("tick_frame", 1.0 / 60.0, floorf(now / 1440.0), fmod(now, 1440.0) / 60.0, KGamePace.one_x(), (lead["pos"] as Vector3) + Vector3(2.5, 1.6, 2.5))
		now = float(sim.get("sim_minute")) + float(sim.get("_accum_min"))
		for ci: int in (sim.get("_citizen_to_slot") as Dictionary):
			var c: Dictionary = cits[ci]
			var on: bool = bool(c["moving"]) and now < float((lead if str(c.get("team_role", "")) == "mate" else c)["travel_end_min"])
			if on and was.has(ci):
				seen["moves"] += 1
				seen["who"][ci] = true
				seen["halts"] += int((was[ci] as Vector3).distance_to(c["pos"]) < 1e-4)
			if on:
				was[ci] = c["pos"]
			else:
				was.erase(ci)
		for ct: Dictionary in (sim.get("carts") as Array):
			if bool(ct["moving"]) and was.has(ct["id"]):
				var by: float = ((ct["pos"] as Vector3) - (was[ct["id"]] as Vector3)).dot(Vector3(sin(ct["yaw"]), 0.0, cos(ct["yaw"])))
				seen["carts"] += 1
				seen["hops"] += int(by < -0.005 or by > 0.06)
			was[ct["id"]] = ct["pos"]
	var held := true
	var said := PackedStringArray()
	for k in 2:
		var r: Dictionary = Feet._walk(two[k], frame, 2.5)
		var down: Vector2 = r["down"]
		held = held and int(r["steps"]) >= 2 and down.x <= Feet.HELD and down.y <= 2.0 * Feet.HELD
		said.append("the one %s %.1f cm a step, there and back %.1f, over %d steps, in %s" % [["before", "behind"][k], down.x, down.y, r["steps"], ", ".join(PackedStringArray(r["clips"]))])
	ok("in the town's own frames everybody drawn on his way goes on in every one (%d of them, %d frames)" % [(seen["who"] as Dictionary).size(), seen["moves"]],
		int(seen["moves"]) > 100 and int(seen["halts"]) == 0 and int(seen["hops"]) == 0, "%d frames without a move; carts: %d frames, %d hops" % [seen["halts"], seen["carts"], seen["hops"]])
	ok("and the feet of the two with the crate hold the ground", held, "; ".join(said))


## what a citizen's inventory should hold of each good, from the sim's own books for that citizen
func _expected(c: Dictionary) -> Dictionary:
	var want := {}
	var pg := str(c.get("porter_cargo_good", ""))
	var role := str(c.get("team_role", ""))
	if pg != "" and float(c.get("porter_cargo_qty", 0.0)) > 0.0:
		want[pg] = float(c["porter_cargo_qty"]) * (0.5 if role == "lead" else 1.0)
	if role == "mate":
		for th_v: Variant in (sim.get("team_hauls") as Array):
			if int((th_v as Dictionary)["mate"]) == int(c["idx"]):
				want[str((th_v as Dictionary)["good"])] = float(want.get(str((th_v as Dictionary)["good"]), 0.0)) + float((th_v as Dictionary)["qty"]) * 0.5
	var bag: Dictionary = c.get("bag", {}) as Dictionary
	for g_v: Variant in bag:
		want[g_v] = float(want.get(g_v, 0.0)) + float(bag[g_v])
	var cg := str(c.get("carrying_good", ""))
	if cg != "" and not bag.has(cg) and bag.is_empty():
		want[cg] = float(want.get(cg, 0.0)) + 1.0
	return want


# how far one of two with a crate stands behind the other: its length, and what each keeps from its end
func _team_gap(team_pose: Dictionary) -> float:
	var off: Array = sim.get("TEAM_STAND_OFF")
	return float(team_pose["len"]) * 2.0 + float(off[0]) + float(off[1])


func _run() -> void:
	var cits: Array = sim.get("citizens")
	var no_inv := 0
	for c_v: Variant in cits:
		if not ((c_v as Dictionary).get("inv") is RefCounted):
			no_inv += 1
	ok("every citizen (%d) owns an inventory, its places and free load by the citizen's own strength" % cits.size(), no_inv == 0 and cits.size() >= 700)
	var rice := str(sim.call("item_of", "rice"))
	ok("a good is an item with the weight of its measure: rice %.0f kg, bronze ingots %.0f kg" % [KItems.kg(rice), KItems.kg(str(sim.call("item_of", "bronze_ingots")))],
		KItems.has_item(rice) and absf(KItems.kg(rice) - 12.0) < 0.01 and absf(KItems.kg(str(sim.call("item_of", "bronze_ingots"))) - 16.0) < 0.01)
	# porters load by strength
	var porters: Array = sim.call("_porters")
	var weak: Dictionary = {}
	var strong: Dictionary = {}
	for pi_v: Variant in porters:
		var pc: Dictionary = cits[int(pi_v)]
		var s := float((pc["inv"] as RefCounted).get("strength"))
		if weak.is_empty() or s < float((weak["inv"] as RefCounted).get("strength")):
			weak = pc
		if strong.is_empty() or s > float((strong["inv"] as RefCounted).get("strength")):
			strong = pc
	var lw := float(sim.call("porter_load_units", weak, "rice")) * 12.0
	var ls := float(sim.call("porter_load_units", strong, "rice")) * 12.0
	ok("a porter's load is by the porter's strength: %.0f kg of rice at strength %d, %.0f kg at %d (it was 22 kg for all)" % [lw, int((weak["inv"] as RefCounted).get("strength")), ls, int((strong["inv"] as RefCounted).get("strength"))],
		porters.size() >= 8 and ls > lw and lw > 22.0)
	# a day and a night, looked at every quarter hour
	sim.call("jump_to_clock", 45.0, 6.0)
	var bad_inv := 0
	var bad_note := ""
	var team_seen := 0
	var team_form_ok := 0
	var team_hands_ok := 0
	var team_crates := 0
	var bags_seen := 0
	var bag_kg_max := 0.0
	var worst_gap := 0.0
	var night_in := 0                       # the most caravans standing in town at a look between midnight and five
	var town_most := 0                      # the most of their people about the town at a look
	var asleep_most := 0
	var gone_by_eight := 0
	var cvs: Array = sim.get("caravans")
	for step in range(108):                 # a day and a night, and on to nine the next morning
		sim.call("step_minutes", 15.0)
		var hr_l := fposmod(float(sim.get("sim_minute")), 1440.0) / 60.0
		var staying := 0
		for cv_v: Variant in cvs:
			if str((cv_v as Dictionary)["state"]) == "trading":
				staying += 1
		if hr_l < 5.0:
			night_in = maxi(night_in, staying)
		if step >= 100:
			gone_by_eight = cvs.size() - staying
		var about := 0
		var abed := 0
		for v_v: Variant in (sim.get("visitors") as Array):
			if bool((v_v as Dictionary)["in_town"]):
				if str((v_v as Dictionary)["task"]) == "sleep" and bool((v_v as Dictionary)["hidden"]):
					abed += 1
				elif str((v_v as Dictionary)["task"]) != "wagon":
					about += 1
		town_most = maxi(town_most, about)
		asleep_most = maxi(asleep_most, abed)
		for c_v2: Variant in cits:
			var c: Dictionary = c_v2
			var want := _expected(c)
			var inv: RefCounted = c["inv"]
			for g_v: Variant in want:
				if absf(float(inv.call("amount", str(sim.call("item_of", str(g_v))))) - float(want[g_v])) > 0.01:
					bad_inv += 1
					if bad_note == "":
						bad_note = "%s %s: has %.2f, books say %.2f (role %s)" % [str(c["name"]), str(g_v), float(inv.call("amount", str(sim.call("item_of", str(g_v))))), float(want[g_v]), str(c.get("team_role", ""))]
			if want.is_empty() and float(inv.call("body_kg")) > 0.01:
				bad_inv += 1
				if bad_note == "":
					bad_note = "%s carries %.1f kg the books do not know of" % [str(c["name"]), float(inv.call("body_kg"))]
			if not (c.get("bag", {}) as Dictionary).is_empty():
				bags_seen += 1
				bag_kg_max = maxf(bag_kg_max, float(inv.call("body_kg")))
		for th_v: Variant in (sim.get("team_hauls") as Array):
			var th: Dictionary = th_v
			if not bool(th["carried"]):
				continue
			team_seen += 1
			var la: Dictionary = cits[int(th["lead"])]
			var ma: Dictionary = cits[int(th["mate"])]
			var tp: Dictionary = sim.call("_team_pose", th)
			var back: Vector3 = (la["pos"] as Vector3) - (ma["pos"] as Vector3)
			var want_gap := _team_gap(tp)
			var along := back.dot(tp["fwd"] as Vector3)
			worst_gap = maxf(worst_gap, absf(along - want_gap))
			if absf(along - want_gap) < 0.02 and absf(wrapf(float(la["yaw"]) - float(ma["yaw"]), -PI, PI)) < 0.01:
				team_form_ok += 1
			# drawn: the viewer beside them; both figures' hands on the crate's ends, the crate between them
			var eye: Vector3 = (la["pos"] as Vector3) + Vector3(2.5, 1.6, 2.5)
			for k in range(4):
				sim.call("_update_embodiment", eye, 0.4, k == 0)
			var fl: Variant = sim.call("get_citizen_figure", int(th["lead"]))
			var fm: Variant = sim.call("get_citizen_figure", int(th["mate"]))
			if fl is KCharFigure and fm is KCharFigure:
				var hl: Dictionary = (fl as KCharFigure).hands_on
				var hm: Dictionary = (fm as KCharFigure).hands_on
				if hl.has("R") and hl.has("L") and hm.has("R") and hm.has("L") and ((hl["R"] as Vector3).distance_to(hm["R"] as Vector3) > float(tp["len"])) and (fl as KCharFigure).held.get("R") == null:
					team_hands_ok += 1
			if th.get("node") is Node3D and (th["node"] as Node3D).visible:
				team_crates += 1
	var m: Dictionary = sim.get("metrics")
	ok("through a day and a night, what each citizen's inventory holds is what the sim's books say that citizen carries", bad_inv == 0, "%d mismatches. %s" % [bad_inv, bad_note])
	ok("porters hauled %d loads, %.0f kg a load on average" % [int(m["porter_hauls"]), float(m.get("porter_kg_hauled", 0.0)) / maxf(1.0, float(m["porter_hauls"]))], int(m["porter_hauls"]) >= 8 and float(m.get("porter_kg_hauled", 0.0)) / maxf(1.0, float(m["porter_hauls"])) > 22.0)
	ok("two porters took a crate of a heavy good between them %d times (%.0f kg a crate)" % [int(m.get("team_hauls", 0)), float(m.get("team_kg_hauled", 0.0)) / maxf(1.0, float(m.get("team_hauls", 1)))],
		int(m.get("team_hauls", 0)) >= 1 and float(m.get("team_kg_hauled", 0.0)) / maxf(1.0, float(m.get("team_hauls", 1))) > 50.0)
	if team_seen > 0:
		ok("a team caught mid-carry by a quarter-hour look keeps its formation (%d of %d looks, worst %.0f mm off)" % [team_form_ok, team_seen, worst_gap * 1000.0], team_form_ok == team_seen)
	# the caravans' day
	ok("caravans stay the night: %d of %d stood in town between midnight and five, and by nine the next morning %d were off again" % [night_in, cvs.size(), gone_by_eight],
		night_in >= 4 and gone_by_eight >= 4 and int(m.get("caravan_nights", 0)) >= 4)
	ok("their people go about the town while they stay: up to %d about at once, %d things bought, %d words with townsfolk, %d in bed at the deepest of the night" % [town_most, int(m.get("visitor_purchases", 0)), int(m.get("visitor_chats", 0)), asleep_most],
		town_most >= 3 and int(m.get("visitor_purchases", 0)) >= 3 and int(m.get("visitor_chats", 0)) >= 2 and asleep_most >= 4)
	# porters with nothing to carry wait together; carts at the dock are unloaded by them
	ok("porters carried %d loads off carts standing at the dock" % int(m.get("cart_loads_carried", 0)), int(m.get("cart_loads_carried", 0)) >= 2)
	ok("shopping is carried home: %d looks caught a citizen with a full bag (up to %.0f kg), and %d bags reached their pantries" % [bags_seen, bag_kg_max, int(m.get("bags_brought_home", 0))],
		bags_seen >= 1 and int(m.get("bags_brought_home", 0)) >= 5 and bag_kg_max > 5.0)
	var led: Dictionary = sim.call("get_ledger_report")
	ok("and the goods and the money still close to nothing (residual %.5f)" % float(led.get("max_residual", led.get("max_res", 0.0))), bool(led.get("ok", false)), str(led.keys()))
	ok("the ground-level print shop prints sacred almanacs from palm_paper (%.2f printed)" % float(m.get("almanacs_printed", 0.0)), float(m.get("almanacs_printed", 0.0)) > 0.5)
	# the crate is not lifted until the second porter has come to it
	var pa: Dictionary = {}
	var pb: Dictionary = {}
	for pi_v2: Variant in porters:
		var pc2: Dictionary = cits[int(pi_v2)]
		if str(pc2.get("porter_cargo_good", "")) == "" and str(pc2.get("team_role", "")) == "":
			if pa.is_empty():
				pa = pc2
			elif pb.is_empty():
				pb = pc2
	if pa.is_empty() or pb.is_empty():
		print("SKIP  no two idle porters to stage the gather with")
	else:
		var t0 := float(sim.get("sim_minute"))
		var dock_spot: Vector3 = (((sim.get("places") as Dictionary)["sw_mesa_cliff_vault"] as Dictionary)["spots"] as Array)[0]
		for pp: Dictionary in [pa, pb]:
			pp["place_id"] = "sw_mesa_cliff_vault"
			pp["moving"] = false
			pp["travel_end_min"] = t0 - 1.0
		pa["pos"] = dock_spot
		pb["pos"] = dock_spot + Vector3(7.0, 0.0, 3.0)
		KMover.warp(pa, "test")
		KMover.warp(pb, "test")
		var wait: float = sim.call("_start_team", pa, int(pb["idx"]), "bronze_ingots", 4.0, "sw_mesa_optics_cellar")
		sim.call("_assign_task", pa, {"act": "WORK", "place_id": "sw_mesa_optics_cellar", "dur": 12.0, "errand_kind": "", "errand_good": "", "depart_delay": wait}, t0, false)
		var th2: Dictionary = (sim.get("team_hauls") as Array)[-1]
		sim.call("_evaluate_all_poses", t0 + wait * 0.4)
		var far0 := (pb["pos"] as Vector3).distance_to(pa["pos"] as Vector3)
		var g1: bool = not bool(th2["carried"]) and not bool(pa["moving"]) and bool(pb["moving"]) and far0 > 2.0 and far0 < 7.6
		sim.call("_evaluate_all_poses", t0 + wait - 1.6 * SEC)      # (the mover walks the second there on the way to this look: in the next they stand)
		sim.call("_evaluate_all_poses", t0 + wait - 1.2 * SEC)
		var tp2: Dictionary = sim.call("_team_pose", th2)
		var at_end := absf(((pa["pos"] as Vector3) - (pb["pos"] as Vector3)).dot(tp2["fwd"] as Vector3) - _team_gap(tp2))
		var g2: bool = bool(th2["carried"]) and not bool(pa["moving"]) and not bool(pb["moving"]) and at_end < 0.02
		sim.call("_evaluate_all_poses", t0 + wait + 24.0 * SEC)
		var g3: bool = bool(th2["carried"]) and bool(pa["moving"]) and bool(pb["moving"])
		# walking: the litter's formation, and drawn with both figures' hands on the crate's ends
		var tp3: Dictionary = sim.call("_team_pose", th2)
		var gap3 := ((pa["pos"] as Vector3) - (pb["pos"] as Vector3)).dot(tp3["fwd"] as Vector3)
		var form3: bool = absf(gap3 - _team_gap(tp3)) < 0.02 and absf(wrapf(float(pa["yaw"]) - float(pb["yaw"]), -PI, PI)) < 0.01
		var eye3: Vector3 = (pa["pos"] as Vector3) + Vector3(2.5, 1.6, 2.5)
		for k3 in range(6):
			sim.call("_update_embodiment", eye3, 0.4, k3 == 0)
		var fa: Variant = sim.call("get_citizen_figure", int(pa["idx"]), true)
		var fb: Variant = sim.call("get_citizen_figure", int(pb["idx"]), true)
		var hands3 := false
		var off3 := 0.0                         # how far the wrist that misses its hold the most is from it, metres
		if fa is KCharFigure and fb is KCharFigure:
			var ha: Dictionary = (fa as KCharFigure).hands_on
			var hb: Dictionary = (fb as KCharFigure).hands_on
			hands3 = ha.has("R") and ha.has("L") and hb.has("R") and hb.has("L") and (ha["R"] as Vector3).distance_to(hb["R"] as Vector3) > float(tp3["len"]) and (fa as KCharFigure).held.get("R") == null
			for f3: KCharFigure in [fa, fb]:
				off3 = maxf(off3, maxf(f3.hands_short["R"], f3.hands_short["L"]))
		var crate3: bool = th2.get("node") is Node3D and (th2["node"] as Node3D).visible
		ok("carried as a litter: the mate the crate's length behind the lead (%.2f m), both facing the way they go" % gap3, form3)
		ok("and drawn so: both figures' hands on the crate's ends, their own hands empty, the crate between them", hands3 and off3 < 0.02 and crate3, "figures %s %s, hands %s, %.0f mm off, crate %s" % [str(fa is KCharFigure), str(fb is KCharFigure), str(hands3), off3 * 1000.0, str(crate3)])
		ok("the crate stays on the ground while the second porter walks to it (%.1f m off, the lead standing by it %.2f minutes); with both at its ends it is lifted; then they set off together" % [far0, wait],
			g1 and g2 and g3 and wait > 4.8 * SEC, "walking to it %s, lifting %s, off %s" % [str(g1), str(g2), str(g3)])
		sim.call("step_minutes", wait + 24.0 * SEC)
		_goes_on(pa, [fa, fb])
		sim.call("_end_team", pa)
	# with nothing to carry a porter waits with the others by the dock, empty-handed
	if not pa.is_empty():
		pa["place_id"] = "sw_mesa_cliff_vault"
		var rest: Dictionary = sim.call("_porter_rest_task", pa)
		var rest_b: Dictionary = sim.call("_porter_rest_task", pb)
		pa["act"] = "WORK"
		var ring_r := (rest["custom_spot"] as Vector3).distance_to(rest["look_target"] as Vector3)
		ok("a porter with nothing to carry waits with the others by the dock: a place in their ring, facing its middle, hands empty, sitting or talking (%s)" % str(sim.call("_clip_for_citizen_activity", pa)),
			str(pa.get("porter_state", "")) == "rest" and absf(ring_r - 1.6) < 0.05 and (rest["custom_spot"] as Vector3).distance_to(rest_b["custom_spot"] as Vector3) > 0.5
			and (sim.call("_hold_spec_for_citizen", pa) as Dictionary).is_empty() and str(sim.call("_clip_for_citizen_activity", pa)) in ["sit_crosslegged", "ual_talk", "ual_sit_talk", "talk_open", "idle_5"])
		pa["porter_state"] = ""
		pb["porter_state"] = ""
	# an overloaded citizen walks slower
	var walker: Dictionary = cits[40]
	for c_v3: Variant in cits:
		if not bool((c_v3 as Dictionary).get("is_hero", false)) and str((c_v3 as Dictionary).get("team_role", "")) == "" and str((c_v3 as Dictionary)["home_id"]) != "" and str((c_v3 as Dictionary)["work_id"]) != "" and str((c_v3 as Dictionary)["work_id"]) != str((c_v3 as Dictionary)["home_id"]):
			walker = c_v3
			break
	var from_pl := str(walker["home_id"])
	var to_pl := str(walker["work_id"])
	var now := float(sim.get("sim_minute"))
	walker["place_id"] = from_pl
	sim.call("_assign_task", walker, {"act": "WORK", "place_id": to_pl, "dur": 10.0, "errand_kind": "", "errand_good": ""}, now, false)
	var light := float(walker["travel_end_min"]) - float(walker["travel_start_min"])
	var winv: RefCounted = walker["inv"]
	winv.call("add_bulk", rice, 2.0 * float(winv.call("cap_kg")) / 12.0)
	var pace := float(winv.call("speed"))
	walker["place_id"] = from_pl
	sim.call("_assign_task", walker, {"act": "WORK", "place_id": to_pl, "dur": 10.0, "errand_kind": "", "errand_good": ""}, now, false)
	var laden := float(walker["travel_end_min"]) - float(walker["travel_start_min"])
	winv.call("remove_bulk", rice)
	ok("a citizen carrying twice what its strength carries freely takes %.1f minutes over a walk of %.1f (%d %% of its pace)" % [laden, light, int(pace * 100.0)], light > 12.0 * SEC and absf(laden - light / pace) < 3.0 * SEC and pace < 0.6)
	# the hand cart by its puller
	var caps := PackedStringArray()
	var hand_ok := true
	var n_hand := 0
	var carts: Array = sim.get("carts")
	for ki in range(carts.size()):
		var ct: Dictionary = carts[ki]
		if str(ct.get("proto_key", "")) != "hl_rep_hand_cart":
			continue
		n_hand += 1
		var s2 := float(ct.get("puller_strength", 0.0))
		caps.append("strength %d: %.0f kg" % [int(s2), float(ct["cap_kg"])])
		if absf(float(ct["cap_kg"]) - (KInventory.pull_cap_kg(s2, 0.07) - 70.0)) > 0.5 or not str((sim.call("_format_cart_status_data", ki) as Dictionary)["properties"]).contains("pulls up to"):
			hand_ok = false
	ok("a hand cart carries what its puller can pull, less the cart: %s" % ", ".join(caps), n_hand >= 2 and hand_ok and float(sim.call("drover_strength", 4)) != float(sim.call("drover_strength", 10)))
	# the status window
	var who := int(porters[0])
	sw.call("select_citizen", who)
	var sd: Dictionary = (sw.get("host_ui") as Object).get("status_window").get("current_data")
	var carry: Dictionary = sd.get("carry", {}) as Dictionary
	ok("the status window shows the selected citizen's picture corner, load and the way to the inventory: carrying %.1f of %.0f kg" % [float(carry.get("cur", -1.0)), float(carry.get("max", -1.0))],
		sd.has("portrait") and float(carry.get("max", 0.0)) > 60.0 and bool(sd.get("equipment", false)) and ((sw.get("host_ui") as Object).get("status_window").get("_who_box") as Control).visible)
	sw.call("toggle_citizen_screens", true, true)
	var iw: Object = sw.get("_inv_win")
	var ew: Object = sw.get("_eq_win")
	ok("and its inventory and equipment open beside it, to be looked at and not handled", iw != null and (iw as Control).visible and (ew as Control).visible and iw.get("inv") == (cits[who] as Dictionary)["inv"] and bool(iw.get("read_only")) and bool(ew.get("read_only")))
	_waiting(porters)


# ---- the porters who wait, as they are drawn

const SEAT := Vector2(0.06, 0.25)      # metres the hips of one who sits on the ground are over it, for its size,
const LEGS := Vector2(0.0, 0.35)       # ... and its knees and ankles
const STANDS := 0.7                    # the hips of one who stands
const HOP := 0.25                      # metres the hips and the head may go in a thirtieth of a second (the sim's walkers go on every tenth)
const TICK := 1.0 / 30.0
static var SEC := KGamePace.game_min(1.0)      # the game's minutes in a second of the world, as the town runs them


## All ten wait: their ring is on clear floor, and through a morning nobody else walks into it and no cart is put there;
## those who sit do so on the paving (there is nothing else there to sit on), as near and as far as they are drawn. One
## walks there from the dock's door, past the others and nothing solid in its way, sits down, gets up to be talked to, sits
## down again and is off: nothing of it jumps.
func _waiting(porters: Array) -> void:
	var cits: Array = sim.get("citizens")
	var crowd: Node3D = sim.get("sim_crowd")
	var middle: Vector3 = (sim.call("_porter_rest_task", cits[int(porters[0])]) as Dictionary)["look_target"]
	var others := 0                       # looks that found somebody else in the ring, and a cart or a caravan's wagon
	var carted := 0
	sim.call("jump_to_clock", 45.0, 9.0)
	for k in 180:
		sim.call("step_minutes", 1.0)
		for c: Dictionary in cits:
			if not porters.has(int(c["idx"])) and not bool(c["hidden"]) and (c["pos"] as Vector3).distance_to(middle) < 2.1:
				others += 1
		var on_wheels: Array = (sim.get("carts") as Array).duplicate()
		for cv: Dictionary in sim.get("caravans"):
			on_wheels.append_array(cv.get("wagon_poses", []) if bool(cv["visible"]) else [])
		for w: Dictionary in on_wheels:
			var ahead := Vector3(sin(float(w["yaw"])), 0.0, cos(float(w["yaw"])))
			var off := middle - (w["pos"] as Vector3)
			carted += 1 if (off - ahead * clampf(off.dot(ahead), -1.9, 3.6)).length() < 3.1 else 0       # (from its tail to its beast's nose, a metre to a side)
	ok("through a morning, looked at every minute, no one else is in the porters' ring and no cart", others == 0 and carted == 0, "%d looks at somebody, %d at a cart" % [others, carted])
	var t := float(sim.get("sim_minute"))
	var low := []                         # those of them who sit
	for p_v: Variant in porters:
		var c: Dictionary = cits[int(p_v)]
		sim.call("_end_team", c)
		c["porter_cargo_good"] = ""
		c["place_id"] = "sw_mesa_cliff_vault"
		var task: Dictionary = sim.call("_porter_rest_task", c)
		c["pos"] = task["custom_spot"]
		KMover.warp(c, "test")
		sim.call("_assign_task", c, task, t, false)
		if str(sim.call("_clip_for_citizen_activity", c)).contains("sit"):
			low.append(int(p_v))
	sim.call("_evaluate_all_poses", t + 0.5)
	var off_floor := 0.0
	var solid := 0
	for p_v: Variant in porters:
		var at: Vector3 = cits[int(p_v)]["pos"]
		off_floor = maxf(off_floor, absf(at.y - _floor(at)))
		solid += 1 if _in_solid(at) else 0
	ok("the ten who wait stand and sit on the floor there, and nothing solid is in their places", off_floor < 0.02 and solid == 0,
		"%.0f cm off it at most, %d of them in something solid" % [off_floor * 100.0, solid])
	# drawn, each by a figure of its own (the town's pool goes to whoever is nearest), and none of the carts' people
	crowd.call("flush_spawns")
	(sim.get("caravaneer_actors") as Array).clear()
	sim.call("_update_embodiment", middle, TICK, true)
	var slot_of := {}
	var pool: Array = crowd.get("npcs")
	for i in range(3, pool.size()):
		if slot_of.size() < porters.size() and pool[i]["fig"] is KCharFigure:
			slot_of[int(porters[slot_of.size()])] = i
	if slot_of.size() < porters.size():
		print("SKIP  the porters as they are drawn (no character pieces)")
		return
	(sim.get("_citizen_to_slot") as Dictionary).clear()
	(sim.get("_slot_to_citizen") as Dictionary).clear()
	for ci: int in slot_of:
		sim.get("_citizen_to_slot")[ci] = slot_of[ci]
		sim.get("_slot_to_citizen")[slot_of[ci]] = ci
	for far: float in [3.0, 14.0, 30.0, 60.0, 90.0]:
		_shown(middle + Vector3(0.0, 1.6, far), 2.5)
		var hips := Vector2(INF, -INF)
		var legs := Vector2(INF, -INF)
		var stand := INF
		for ci: int in slot_of:
			var e: Dictionary = pool[slot_of[ci]]
			var h := _over(e, ["Hips"])
			if ci in low:
				var l := _over(e, ["LeftLeg", "RightLeg", "LeftFoot", "RightFoot"])
				hips = Vector2(minf(hips.x, h.x), maxf(hips.y, h.y))
				legs = Vector2(minf(legs.x, l.x), maxf(legs.y, l.y))
			else:
				stand = minf(stand, h.x)
		ok("%.0f m off, the %d who sit do so on the paving, the others stand" % [far, low.size()],
			low.size() >= 2 and hips.x > SEAT.x and hips.y < SEAT.y and legs.x > LEGS.x and legs.y < LEGS.y and stand > STANDS,
			"their hips %.0f to %.0f cm over it, knees and ankles %.0f to %.0f, a stander's hips %.0f at least" % [hips.x * 100.0, hips.y * 100.0, legs.x * 100.0, legs.y * 100.0, stand * 100.0])
	# one of them (the one who walks furthest to the side of the way) goes to a load on either side of each cart's bay and
	# in the store, and as a second porter to a crate there; then it comes back from the dock's door
	var who: int = low.filter(func(ci: int) -> bool: return ci % 5 == 0)[-1]
	var c: Dictionary = cits[who]
	var one: Dictionary = pool[slot_of[who]]
	var eye := middle + Vector3(1.0, 1.6, 5.0)
	var place: Vector3 = c["pos"]
	var store: Vector3 = (((sim.get("places") as Dictionary)["sw_mesa_cliff_vault"] as Dictionary)["spots"] as Array)[2]
	var to := [store]
	for k in 4:
		for side: float in [-1.45, 1.45]:
			to.append((sim.call("_depot_dock_slot", "sw_mesa_cliff_vault", k) as Dictionary)["pos"] + Vector3(side, 0.0, 0.0))
	var past := Vector2(0.0, INF)
	var lead: Dictionary = cits[int(porters.filter(func(p_v: Variant) -> bool: return not (int(p_v) in low))[0])]
	var waiting: Array = porters.map(func(p_v: Variant) -> Dictionary: return cits[int(p_v)]).filter(func(w: Dictionary) -> bool: return w != c and w != lead)
	for at: Vector3 in to:
		c["pos"] = place
		KMover.warp(c, "test")
		sim.call("_assign_task", c, _go_to(at), t, false)
		past = _way(c, waiting, t, float(c["travel_end_min"]), past)
	var up_there := {"act": "WORK", "place_id": "sw_mesa_optics_cellar", "dur": 12.0, "errand_kind": "", "errand_good": ""}
	c["pos"] = place
	lead["pos"] = store
	KMover.warp(c, "test")
	KMover.warp(lead, "test")
	up_there["depart_delay"] = sim.call("_start_team", lead, who, "bronze_ingots", 4.0, up_there["place_id"])
	sim.call("_assign_task", lead, up_there, t, false)
	past = _way(c, waiting, t, t + float(up_there["depart_delay"]) - 3.6 * SEC, past)
	sim.call("_end_team", lead)
	for back: Dictionary in [lead, c]:
		back["place_id"] = "sw_mesa_cliff_vault"
		back["pos"] = place + (middle - place) * 2.0
		KMover.warp(back, "test")
	sim.call("_assign_task", lead, sim.call("_porter_rest_task", lead), t - 5.0, false)
	c["pos"] = sim.DOCK_DOOR
	KMover.warp(c, "test")
	sim.call("_assign_task", c, sim.call("_porter_rest_task", c), t, false)
	var last := float(c["travel_end_min"])
	past = _way(c, waiting, t, last, past)
	ok("one of them goes to a cart, to the store, to a crate two carry, and comes back: by no wall, and past the others", past.x == 0.0 and past.y > 0.6, "%d of %d steps in something solid, %.2f m from the nearest of them" % [int(past.x), 60 * (to.size() + 2), past.y])
	var came := _goes(one, eye, last - 6.0 * SEC, 12.0)       # (it turns round there on its feet before it sits down: krator/character/kchar_turn.gd)
	t = last + 60.0 * SEC
	ok("one walks up and sits down where it stands, in its own time", came.x < HOP and came.y >= 8.0 and _over(one, ["Hips"]).y < SEAT.y,
		"it goes %.0f cm at most in a step, %d steps on the way down" % [came.x * 100.0, int(came.y)])
	one["talking"] = true
	_shown(eye, 1.5)
	var up := _over(one, ["Hips"]).x
	one["talking"] = false
	_shown(eye, 5.0)
	ok("it gets up to be talked to, and sits down again", up > STANDS and _over(one, ["Hips"]).y < SEAT.y, "hips %.0f cm up, then %.0f" % [up * 100.0, _over(one, ["Hips"]).y * 100.0])
	sim.call("_assign_task", c, _go_to(store), t, false)
	var went := _goes(one, eye, t, 2.0)
	ok("and is up and off to work", went.x < HOP and _over(one, ["Hips"]).x > STANDS, "it goes %.0f cm at most in a step" % (went.x * 100.0))


## a porter's task: to be at `at`, at the dock
func _go_to(at: Vector3) -> Dictionary:
	return {"act": "WORK", "place_id": "sw_mesa_cliff_vault", "dur": 5.0, "custom_spot": at, "exact_spot": true, "exact_y": true, "walk_in_place": true}


## `c` looked at 60 times on its walk between two minutes -> how often it was in something solid, and how near it came to
## one of `waiting`; both added to `so_far`
func _way(c: Dictionary, waiting: Array, from: float, to: float, so_far: Vector2) -> Vector2:
	for k in 60:
		sim.call("_evaluate_all_poses", lerpf(from, to, (k + 0.5) / 60.0))
		so_far.x += 1.0 if _in_solid(c["pos"]) else 0.0
		for w: Dictionary in waiting:
			so_far.y = minf(so_far.y, (w["pos"] as Vector3).distance_to(c["pos"]))
	return so_far


## the figures' own clock run for `seconds` for a viewer at `from`, those who draw the porters kept to it
func _shown(from: Vector3, seconds: float) -> void:
	for k in maxi(1, roundi(seconds / TICK)):
		sim.set("_pool_reassign_acc", 0.0)
		sim.call("_update_embodiment", from, TICK, false)


## `seconds` of the sim's and the figures' clocks from the minute `t` on, as the town runs them -> the furthest the hips or
## the head of the one drawn by `e` go in a step, and how many steps the hips are between sitting and standing
func _goes(e: Dictionary, from: Vector3, t: float, seconds: float) -> Vector2:
	var out := Vector2.ZERO
	var was := PackedVector3Array()
	var clock: float = sim.get("sim_minute")
	for k in roundi(seconds / TICK):
		sim.set("sim_minute", t + (k + 1) * TICK * SEC)     # (one who walks is drawn where it is by then, each frame)
		if k % 3 == 0:
			sim.call("_evaluate_all_poses", t + (k + 1) * TICK * SEC)
		_shown(from, TICK)
		var sk: Skeleton3D = (e["fig"] as KCharFigure).skeleton
		var now := PackedVector3Array()
		for n: String in ["Head", "Hips"]:
			now.append(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin)
		for i in was.size():
			out.x = maxf(out.x, was[i].distance_to(now[i]))
		was = now
		var h := _over(e, ["Hips"]).x
		out.y += 1.0 if h > SEAT.y + 0.05 and h < STANDS else 0.0
	sim.set("sim_minute", clock)
	return out


## how high the lowest and the highest of some joints of one of the crowd are over the floor it is on, for its size
func _over(e: Dictionary, joints: Array) -> Vector2:
	var fig: KCharFigure = e["fig"]
	var on := _floor((e["actor"] as Node3D).global_position)
	var out := Vector2(INF, -INF)
	for n: String in joints:
		var h := ((fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(n)).origin).y - on) / fig.size
		out = Vector2(minf(out.x, h), maxf(out.y, h))
	return out


## something solid where the body of one who stands at `at` is, but for doors (the player's to open: the town goes through)
func _in_solid(at: Vector3) -> bool:
	var room := CapsuleShape3D.new()
	room.radius = 0.25
	room.height = 1.5
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = room
	q.transform.origin = at + Vector3(0.0, 0.95, 0.0)
	q.exclude = _nobody()
	return root.world_3d.direct_space_state.intersect_shape(q, 4).any(func(h: Dictionary) -> bool: return (h["collider"] as Node).name != "DoorBody")


## the height of the floor someone at `at` is on or in
func _floor(at: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0.0, 1.0, 0.0), at - Vector3(0.0, 1.5, 0.0))
	q.exclude = _nobody()
	var hit := root.world_3d.direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector3).y if not hit.is_empty() else -INF


## the people's own colliders, to look past
func _nobody() -> Array[RID]:
	var out: Array[RID] = []
	out.assign((sim.get("sim_crowd") as Node3D).get("_talk_hitbox_rids"))
	out.append((sw.get("walker") as CharacterBody3D).get_rid())
	return out
