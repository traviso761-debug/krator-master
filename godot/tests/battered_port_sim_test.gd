extends SceneTree
## Bè-tõ-pò's sim, headless and standalone (no scene, no ground, no crowd): three days run, then its invariants.
##   godot --headless --path godot --script res://tests/battered_port_sim_test.gd
## The town: the census housed (no homeless), sleepers in their beds, every role's post reachable from the worker's home
## (the cliff stair, the hoists and the vault passage counted), no route failures. The economy: goods and money ledgers
## close to 0.01. The ships: all four lines arrive and leave; the hoists lift goods and riders; the carts run with their
## headway (>= 4.8 m) and clear of the lots. Then Skywatch's systems: items (porters' loads in KInventory), news brought
## and carried out by the ships, unrest reported, the law (a seen theft costs standing, the ledger still closes).

const BpSim := preload("res://battered_port/bp_sim_layer.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")

var fails := 0


func ok(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


## the systemic venues (bp_town.gd VENUE_LOTS): each a lot of the laid town, a store place by the lots' own kind table with
## its door on the nav (a route from the Kettle quay reaches it), its box clear of every other lot and way. Negative: the
## bake's customs house (cove:8) is a place, and not a store.
func _check_venues(sim: Node3D, places: Dictionary) -> void:
	var venues: Array = (load("res://battered_port/bp_town.gd") as GDScript).get_script_constant_map()["VENUE_LOTS"]
	var laid: Dictionary = sim.get("laid")
	var bad: Array = []
	var q: Dictionary = places.get("cove:1", {})
	for V_v: Variant in venues:
		var V: Dictionary = V_v
		var P: Dictionary = places.get(str(V["id"]), {})
		if P.is_empty() or str(P["kind"]) != "store" or not bool(P["store"]):
			bad.append(str(V["id"]) + ": not a store place")
			continue
		if not q.is_empty() and not bool((sim.call("find_route", q["door"], P["door"], "cove", str(P["tier"])) as Dictionary)["ok"]):
			bad.append(str(V["id"]) + ": no route from the quay")
		if not FileAccess.file_exists("res://data/kits/%s.glb" % str(V.get("kit", "eternian"))):
			bad.append(str(V["id"]) + ": no pack")
	ok(bad.is_empty() and venues.size() == 2, "the venues (bonded warehouse, BT-07 water-gate) are store places reached from the quay %s" % ", ".join(bad))
	var cu: Dictionary = places.get("cove:8", {})
	ok(not cu.is_empty() and str(cu["kind"]) != "store", "the bake's customs house is a place but not a store (negative: %s)" % str(cu.get("kind", "none")))
	var clash: Array = []
	for V_v: Variant in venues:
		var V: Dictionary = V_v
		var bv := _box(V)
		for L_v: Variant in (laid.get("lots", []) as Array):
			var L: Dictionary = L_v
			if str(L["id"]) != str(V["id"]) and not Geometry2D.intersect_polygons(bv, _box(L)).is_empty():
				clash.append("%s/%s" % [V["id"], L["id"]])
		for w_v: Variant in (laid.get("ways", []) as Array):
			var pts: Array = (w_v as Dictionary)["pts"]
			for k in range(pts.size() - 1):
				var a := Vector2(float(pts[k][0]), float(pts[k][1]))
				var b := Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
				for c: Vector2 in bv:
					if Geometry2D.get_closest_point_to_segment(c, a, b).distance_to(c) < float((w_v as Dictionary).get("w", 4.0)) * 0.5:
						clash.append("%s/%s" % [V["id"], (w_v as Dictionary)["id"]])
	print("  venues: ", ", ".join(venues.map(func(V: Dictionary) -> String: return "%s %s:%s (%.1f, %.1f)" % [V["id"], V.get("kit", "eternian"), V["key"], V["x"], V["z"]])))
	ok(clash.is_empty(), "no venue overlaps another lot or way (%s)" % ", ".join(clash))


static func _box(L: Dictionary) -> PackedVector2Array:
	var ry := float(L.get("ry", 0.0))
	var c := Vector2(float(L["x"]), float(L["z"]))
	var ax := Vector2(cos(ry), -sin(ry)) * float(L["w"]) * 0.5
	var az := Vector2(sin(ry), cos(ry)) * float(L["d"]) * 0.5
	return PackedVector2Array([c + ax + az, c - ax + az, c - ax - az, c + ax - az])


func _initialize() -> void:
	var t0 := Time.get_ticks_msec()
	var sim: Node3D = BpSim.new()
	root.add_child(sim)
	sim.call("setup_simulation", null, null, 0.0, 5.0, null)
	var cit: Array = sim.get("citizens")
	var m: Dictionary = sim.get("metrics")
	print("setup %d ms: %d citizens, %d households, %d places, %d nav nodes, %d hoists, %d carts" % [Time.get_ticks_msec() - t0, cit.size(),
		(sim.get("households") as Array).size(), (sim.get("places") as Dictionary).size(), int(m.get("nav_nodes", 0)), (sim.get("hoists") as Array).size(), (sim.get("carts") as Array).size()])
	ok(cit.size() == int(m.get("census_people", -1)) and cit.size() > 1000, "the census housed: %d people (laid %d)" % [cit.size(), int(m.get("census_people", -1))])
	ok(int(m["homeless"]) == 0, "no homeless (%d)" % int(m["homeless"]))
	ok((sim.get("hoists") as Array).size() >= 4, "four hoists")
	ok((sim.get("carts") as Array).size() >= 1, "the carters' carts (%d)" % (sim.get("carts") as Array).size())
	# every worker's post reachable from home
	var places: Dictionary = sim.get("places")
	var bad := 0
	var checked := 0
	var roles_seen := {}
	for c_v: Variant in cit:
		var c: Dictionary = c_v
		var w: String = str(c["work"])
		if w == "" or roles_seen.has(str(c["role"]) + w):
			continue
		roles_seen[str(c["role"]) + w] = true
		var hp: Dictionary = places[c["home"]]
		var wp: Dictionary = places[w]
		var r: Dictionary = sim.call("find_route", hp["door"], wp["door"], str(hp["tier"]), str(wp["tier"]))
		checked += 1
		if not bool(r["ok"]):
			bad += 1
	ok(bad == 0, "every post reachable from its worker's home (%d routes, %d failed)" % [checked, bad])
	_check_venues(sim, places)
	var role_ids := {}
	for c_v: Variant in cit:
		role_ids[str((c_v as Dictionary)["role"])] = true
	for rid: String in (sim.get("roles") as Dictionary):
		ok(role_ids.has(rid), "role %s has hands" % rid)
	# three days
	var t1 := Time.get_ticks_msec()
	var night_off := -1
	for h in range(72):
		sim.call("step_minutes", 60.0)
		if h == 22:
			night_off = int(sim.call("off_bed_sleepers"))
	print("72 h in %d ms" % (Time.get_ticks_msec() - t1))
	m = sim.get("metrics")
	ok(night_off == 0, "sleepers in their beds at 03:00 (off-bed %d)" % night_off)
	ok(int(sim.call("off_bed_sleepers")) == 0, "sleepers in their beds at the end (%d)" % int(sim.call("off_bed_sleepers")))
	ok(int(m["route_failures"]) == 0, "no route failures (%d)" % int(m["route_failures"]))
	var L: Dictionary = sim.call("get_ledger_report")
	ok(bool(L["ok"]), "ledger closes: goods %.5f, money %.5f" % [float(L["max_abs_residual"]), float(L["money_residual"])])
	ok(int(m["meals"]) > cit.size(), "meals eaten (%d)" % int(m["meals"]))
	ok(float(m["produced"]) > 0.0, "goods made (%.0f)" % float(m["produced"]))
	ok((m.get("gate_refused", []) as Array).is_empty(), "no works' recipe refused by the gate %s (its chains: battered_port_works_test.gd)" % str(m.get("gate_refused", [])))
	for lid: String in (sim.get("lines") as Dictionary):
		ok(int(m.get("arrivals:" + lid, 0)) > 0 and int(m.get("departures:" + lid, 0)) > 0,
			"line %s: %d in, %d out" % [lid, int(m.get("arrivals:" + lid, 0)), int(m.get("departures:" + lid, 0))])
	ok(int(m["porter_trips"]) > 0, "porters carried loads (%d trips)" % int(m["porter_trips"]))
	ok(int(m["hoist_runs"]) > 0 and float(m["hoist_goods_up"]) > 0.0, "hoists lifted goods (%d runs, %.0f up, %.0f down)" % [int(m["hoist_runs"]), float(m["hoist_goods_up"]), float(m["hoist_goods_down"])])
	ok(int(m["hoist_riders"]) > 0, "hoists carried people (%d rides, %d waited)" % [int(m["hoist_riders"]), int(m["hoist_waits"])])
	ok(int(m["cart_trips"]) > 0, "carts ran (%d trips)" % int(m["cart_trips"]))
	var cm: float = float(sim.get("clock_min"))
	var au: Dictionary = sim.call("cart_audit", cm - 1440.0, cm, 0.05)
	ok(float(au["min_sep"]) >= 4.8, "cart headway >= 4.8 m (min %.2f over %d samples)" % [float(au["min_sep"]), int(au["samples"])])
	var worst: Array = (au["by_lot"] as Dictionary).keys()
	worst.sort_custom(func(x, y): return int(au["by_lot"][x]) > int(au["by_lot"][y]))
	var wl: Array = []
	for w_v: Variant in worst.slice(0, 8):
		wl.append("%s x%d at %s" % [w_v, int(au["by_lot"][w_v]), str(au["where"][w_v])])
	ok(int(au["clips"]) == 0, "carts clear of the lots (%d clips%s)" % [int(au["clips"]), (": " + ", ".join(wl)) if wl.size() else ""])
	# items
	var porter := -1
	for c_v: Variant in cit:
		if str((c_v as Dictionary)["role"]) == "bp_rigger" and (sim.get("_invs") as Dictionary).has(int((c_v as Dictionary)["idx"])):
			porter = int((c_v as Dictionary)["idx"])
			break
	ok(porter >= 0, "a porter has a KInventory")
	# news
	var nr: Dictionary = sim.call("get_news_report")
	ok((nr["items"] as Array).size() > 0, "news items (%d)" % (nr["items"] as Array).size())
	ok(int(m.get("news_brought", 0)) > 0 and int(m.get("news_carried_out", 0)) > 0, "ships bring news (%d) and carry it out (%d)" % [int(m.get("news_brought", 0)), int(m.get("news_carried_out", 0))])
	ok(int(m.get("news_tellings", 0)) > 0, "townsfolk pass it on (%d)" % int(m.get("news_tellings", 0)))
	var ur: Dictionary = sim.call("get_unrest_report")
	ok(ur.has("level") and ur.has("stage"), "unrest reported (%s %.2f)" % [str(ur.get("stage", "")), float(ur.get("level", 0.0))])
	var tr: Dictionary = sim.call("get_trade_report")
	ok(tr.has("ships") and tr.has("prices"), "trade report (%d ships)" % (tr["ships"] as Array).size())
	# the law: take from a store with people about
	var lst: Array = sim.call("storage_list")
	var pick := -1
	for i in range(lst.size()):
		var p: Dictionary = places[lst[i]]
		var have := false
		for g: String in (p["stock"] as Dictionary):
			if float((p["stock"] as Dictionary)[g]) >= 1.0:
				have = true
		if have and (sim.call("_law_witnesses", p["door"]) as Array).size() > 0:
			pick = i
			break
	ok(pick >= 0, "a store with witnesses")
	if pick >= 0:
		var door: Vector2 = (places[lst[pick]] as Dictionary)["door"]
		var res: Dictionary = sim.call("player_take", pick, Vector3(door.x, 0.0, door.y))
		print("  " + str(res.get("line", "")))
		ok(bool(res["ok"]) and bool(res["seen"]) and float(res["standing"]) < 0.0, "a seen theft costs standing (%.1f)" % float(res.get("standing", 0.0)))
		sim.call("step_minutes", 30.0)
		var L2: Dictionary = sim.call("get_ledger_report")
		ok(bool(L2["ok"]), "ledger closes after the theft: goods %.5f, money %.5f" % [float(L2["max_abs_residual"]), float(L2["money_residual"])])
	# every way a cart could be sent, not the day's alone: from its bay to each of the rim's stores, works and shops, on to
	# the strongroom and back to the bay: on the streets clear of the lots by its own width, on the way laid up from there to a door or to their yard
	# (battered-port-legs.json; battered_port_ways_test leads the cart itself over each of those) by its middle, as far as the cart goes: its
	# carter goes before it, up to the doorstep. And its stop there is by the door, or near enough that its carter carries the load on by hand
	var cut := {}
	var off := []                       # those a cart comes to no nearer than the street
	var legs_n := 0
	var by_hand := 0
	var far := 0.0
	var stuck: Array = []
	var bay: Vector2 = (sim.get("carts") as Array)[0]["bay"]
	var home: Vector2 = places[str(sim.get("_rimwh_id"))]["door"]
	for pid: String in places:
		var p3: Dictionary = places[pid]
		if not bool(sim.call("_cart_door", p3)):
			continue
		if not bool(sim.call("_cart_end", p3["door"])[2]):
			off.append(pid)
		var from := bay
		for to: Vector2 in [p3["door"], home, bay]:
			var leg: Dictionary = sim.call("_cart_leg", from, to, 0.0)
			legs_n += 1
			if leg.is_empty():
				cut[pid] = "no way"
				break
			var laid: Array = (sim.call("_cart_end", from)[1] as Array) + (sim.call("_cart_end", to)[1] as Array)
			from = leg["end"]
			if to == p3["door"]:
				var way: Dictionary = sim.call("_carry_way", leg["hand"], p3)
				var on_foot := (leg["hand"] as Vector2).distance_to(sim.call("_leg", p3, to, -1)["out"]) if way.is_empty() else 0.0
				for i in range((way.get("pts", []) as Array).size() - 1):
					on_foot += (way["pts"][i] as Vector2).distance_to(way["pts"][i + 1])
				by_hand += int(not way.is_empty())
				far = maxf(far, on_foot)
				if way.is_empty() and on_foot > float(sim.get("CART_AT_HAND")):
					stuck.append(pid)
			var to_go: float = (float(leg["t1"]) - float(leg["t0"])) * float(sim.get("CART_M_MIN"))
			for i in range((leg["pts"] as Array).size() - 1):
				var a: Vector2 = leg["pts"][i]
				var b: Vector2 = (a as Vector2).move_toward(leg["pts"][i + 1], maxf(0.0, to_go))
				to_go -= a.distance_to(b)
				if laid.has(a) or laid.has(leg["pts"][i + 1]):
					for k in ceili(a.distance_to(b)) + 1:
						var lot: String = sim.call("building_clip_lot", a.move_toward(b, k))
						if lot != "" and lot != str(sim.get("_rimwh_id")):      # (their own yard)
							cut["%s at its door" % pid] = [a.move_toward(b, k), lot]
				elif bool(sim.call("_line_clips", a, b)):
					cut[pid] = a
	ok(legs_n > 400 and cut.is_empty(), "every cart way clear of the lots (%d ways, %d places cut off%s)" % [legs_n, cut.size(), (": " + str(cut)) if cut.size() else ""])
	ok(far <= 100.0 and stuck.is_empty() and by_hand > 0, "a cart stops by the door it serves, or its carter carries the load on by hand (%d do, %.0f m at the most; at %d doors the cart stays on the street; %s)" % [by_hand, far, off.size(),
		"none has neither" if stuck.is_empty() else "neither at " + ", ".join(stuck)])
	ok(int(m.get("legs_off", 0)) == 0, "every way laid up ends at a node of the streets (%d do not)" % int(m.get("legs_off", 0)))
	# scraps are no meal: a larder (and a hand's pail) whose foods only add up to a meal. The house goes to buy, and eats
	# (it was sent home to eat nothing, over and over). Last, after the ledger's checks: the larder is emptied by hand
	var foods: Array = sim.get("food")
	var poor: Dictionary = {}
	var hand: Dictionary = {}
	for c_v: Variant in cit:
		var c3: Dictionary = c_v
		var h3: Dictionary = sim.call("_hh", c3)
		if str(c3["age"]) == "adult" and str(c3["work"]) != "" and (h3["members"] as Array).size() in [3, 4, 5]:
			poor = h3
			hand = c3
			break
	ok(not poor.is_empty(), "a household for the scraps")
	if not poor.is_empty():
		poor["pantry"] = {foods[0]: 0.2, foods[1]: 0.2}
		ok(KTownNeeds.food_kg(poor["pantry"], foods) >= BpSim.MEAL and not KTownNeeds.has_meal(poor["pantry"], foods, BpSim.MEAL),
			"its scraps add up to a meal, and are none")
		var before := {}
		for c_v: Variant in cit:
			var c4: Dictionary = c_v
			if is_same(sim.call("_hh", c4), poor):
				c4["pail"] = {}
				before[int(c4["idx"])] = int(c4.get("meals_n", 0))
		hand["pail"] = {foods[0]: 0.2, foods[1]: 0.2}
		sim.call("step_minutes", 1440.0)
		var unfed := 0
		for ix: int in before:
			var c5: Dictionary = cit[ix]
			if int(c5.get("meals_n", 0)) - int(before[ix]) < 2:
				unfed += 1
		ok(before.size() >= 3 and unfed == 0, "a house left with scraps buys and eats twice in the day (%d people, %d did not)" % [before.size(), unfed])
	print("HUD: " + str(sim.call("format_sim_hud")))
	print("%s: %d failed" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
