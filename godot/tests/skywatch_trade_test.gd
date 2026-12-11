extends SceneTree
## News moves trade in Skywatch: prices that move with stock, caravans that bring and take by what they and their homes
## have heard, and a premium only for the seller who has heard. Headless:
##   godot --headless --path godot --script res://tests/skywatch_trade_test.gd
const KNews := preload("res://krator/news.gd")
var sw: Node3D = null
var f := 0
var done := false
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	if f > 6:
		print("FAIL  the test ran twice (a script error?)")
		quit(1)
		return true
	done = true
	var sim: Node3D = sw.get("sim_layer")
	var cits: Array = sim.get("citizens")
	var places: Dictionary = sim.get("places")
	var cvs: Array = sim.get("caravans")
	sim.call("jump_to_clock", 45.0, 6.0)

	# a day of itself: the caravans come in with their homes' prices and trade by them
	var lo := 9.0
	var hi := 0.0
	for i in range(104):                       # to eight the next morning
		sim.call("step_minutes", 15.0)
		var pf: Dictionary = sim.get("_price_fac")
		for g: String in pf:
			lo = minf(lo, float(pf[g]))
			hi = maxf(hi, float(pf[g]))
	var m: Dictionary = sim.get("metrics")
	var tr: Dictionary = sim.call("get_trade_report")
	ok("through a day every good has a price that moves with the town's stock of it, within its bounds (%.2f to %.2f of the usual)" % [lo, hi], lo >= 0.7 - 1e-4 and hi <= 1.6 + 1e-4 and hi > lo)
	ok("the caravans traded by the news they carried: %d times more of a good than usual, %d times less, %d prices moved" % [int(m.get("news_trades_more", 0)), int(m.get("news_trades_less", 0)), int(m.get("news_prices_moved", 0))],
		int(m.get("news_trades_more", 0)) + int(m.get("news_trades_less", 0)) >= 1)
	for row: Dictionary in (tr["rows"] as Array):
		print("      %s %s %s  x%.2f at x%.2f  %s" % [str(row["caravan"]), "brings" if str(row["role"]) == "in" else "takes", str(row["good"]), float(row["qty"]), float(row["price"]), str(row["why"])])
	var led0: Dictionary = sim.call("get_ledger_report")
	ok("and the books still close after it", bool(led0.get("ok", false)))

	var news: KNews = sim.get("news")
	var now := float(sim.get("sim_minute"))
	var royal: Dictionary = cvs[0]
	var izani: Dictionary = cvs[3]
	var guild: Dictionary = cvs[1]

	# 1. what a caravan knows of its home's market
	var alm := news.add({"id": "t:alm", "kind": "price", "about": "iziz", "source": "izani_roads", "born": now, "weight": 0.5, "ttl_days": 10, "data": {"good": "almanacs", "dir": 1}, "text": "Almanacs fetch double on the Izani roads."})
	var b0: Dictionary = sim.call("_trade_bias", izani, "almanacs", "out", [str(izani["depot_id"])])
	news.learn("cv:" + str(izani["id"]), alm, now)
	var b1: Dictionary = sim.call("_trade_bias", izani, "almanacs", "out", [str(izani["depot_id"])])
	ok("a caravan that knows almanacs are dear at home takes more of them (%.2f times; before it knew, %.2f), but pays no more to a seller who has not heard (%.2f)" % [float(b1["qty"]), float(b0["qty"]), float(b1["price"])],
		absf(float(b0["qty"]) - 1.0) < 0.2 and float(b1["qty"]) > float(b0["qty"]) + 0.35 and absf(float(b1["price"]) - float(b0["price"])) < 1e-4)
	news.learn("notice:" + str(izani["depot_id"]), alm, now)
	var b2: Dictionary = sim.call("_trade_bias", izani, "almanacs", "out", [str(izani["depot_id"])])
	ok("once the depot has heard, it gets the better price: %.2f times the usual" % float(b2["price"]), float(b2["price"]) > float(b1["price"]) + 0.2)
	var brz := news.add({"id": "t:brz", "kind": "price", "about": "iron_republic", "source": "roketstad", "born": now, "weight": 0.5, "ttl_days": 10, "data": {"good": "precision_parts", "dir": 1}, "text": "Gearwork is dear at Roketstad."})
	news.learn("cv:" + str(guild["id"]), brz, now)
	var b3: Dictionary = sim.call("_trade_bias", guild, "precision_parts", "in")
	ok("what is dear at a caravan's home it brings less of, and asks more for: %.2f times as much at %.2f times the price" % [float(b3["qty"]), float(b3["price"])], float(b3["qty"]) < 0.75 and float(b3["price"]) > 1.2)
	var other: Dictionary = sim.call("_trade_bias", royal, "almanacs", "out")
	ok("another caravan's trade in the same good is not moved by it", absf(float(other["qty"]) - 1.0) < 1e-4 or not (other["why"] as Array).has(alm))

	# 2. one of its people at a stall: what is dear at home first, over the usual price only where the seller knows
	var stall := ""
	var ware := ""
	for pid: String in places:
		var pl: Dictionary = places[pid]
		for w_v: Variant in (pl.get("shop", []) as Array):
			if float((pl["stock"] as Dictionary).get(str(w_v), 0.0)) >= 6.0 and str(w_v) != "almanacs":
				stall = pid
				ware = str(w_v)
				break
		if stall != "":
			break
	if stall == "":
		print("SKIP  no stall with a ware to spare")
	else:
		var wn := news.add({"id": "t:ware", "kind": "price", "about": "iziz", "source": "izani_roads", "born": now, "weight": 0.5, "ttl_days": 10, "data": {"good": ware, "dir": 1}, "text": "It is dear on the Izani roads."})
		news.learn("cv:" + str(izani["id"]), wn, now)
		var v: Dictionary = (sim.get("visitors") as Array)[3 * 3 + 1]
		v["place_id"] = stall
		v["task"] = "shop"
		v["spot"] = (places[stall] as Dictionary)["door"]
		var m0 := float(sim.call("_acct_t", "guild:bazaar"))
		sim.call("_visitor_arrived", v, now)
		var paid_a := float(sim.call("_acct_t", "guild:bazaar")) - m0
		var bought_a := str(v["bought"])
		news.learn("notice:" + stall, wn, now)
		m0 = float(sim.call("_acct_t", "guild:bazaar"))
		sim.call("_visitor_arrived", v, now)
		var paid_b := float(sim.call("_acct_t", "guild:bazaar")) - m0
		ok("a caravaneer at a stall buys what is dear at home (%s), and pays over the usual once the stall has heard: %.2f talents, then %.2f" % [bought_a, paid_a, paid_b],
			bought_a == ware and paid_a > 0.0 and paid_b > paid_a * 1.15 and int((sim.get("metrics") as Dictionary).get("news_premium_sales", 0)) >= 1)

	# 3. a staple runs short: its price goes up, the town says so, and the word goes home with a caravan
	sim.call("_tick_prices", 0.01)
	for pid2: String in places:
		var stk: Dictionary = (places[pid2] as Dictionary)["stock"]
		if float(stk.get("rice", 0.0)) > 0.0:
			sim.call("_book_consume_dict", stk, "rice", float(stk["rice"]) * 0.55)       # eaten (booked: the ledger keeps closing)
	sim.call("_tick_prices", 1.0)
	var rice_p := float(sim.call("price_factor", "rice"))
	var day := int(floorf(now / 1440.0))
	sim.call("_tick_news_daily", day, now)
	var sid := "l:shortage:rice:%d" % day
	ok("with over half the town's rice gone its price is %.2f times the usual, and the town calls it short" % rice_p, rice_p >= 1.3 and news.items.has(sid) and str(((news.items.get(sid, {}) as Dictionary).get("data", {}) as Dictionary).get("good", "")) == "rice")
	var before: Dictionary = sim.call("_trade_bias", royal, "rice", "in")
	news.learn("cv:" + str(royal["id"]), sid, now)
	news.carry_out("cv:" + str(royal["id"]), "jimjam_court", now + 3.0 * 1440.0)
	var on_road: Dictionary = sim.call("_trade_bias", royal, "rice", "in")
	sim.set("sim_minute", now + 3.2 * 1440.0)
	var heard: Dictionary = sim.call("_trade_bias", royal, "rice", "in")
	var izani_rice: Dictionary = sim.call("_trade_bias", izani, "rice", "in")
	sim.set("sim_minute", now + 9.5 * 1440.0)
	var later: Dictionary = sim.call("_trade_bias", royal, "rice", "in")
	sim.set("sim_minute", now)
	ok("relief comes late: while the word is on the road the Raja's convoy brings the usual rice (%.2f); once the court has heard, %.2f times as much; six days on, the usual again (%.2f); the Izani, who were not told, the usual (%.2f)" % [float(on_road["qty"]), float(heard["qty"]), float(later["qty"]), float(izani_rice["qty"])],
		absf(float(on_road["qty"]) - float(before["qty"])) < 1e-4 and float(heard["qty"]) > float(before["qty"]) * 1.4 and absf(float(later["qty"]) - float(before["qty"])) < 1e-4 and absf(float(izani_rice["qty"]) - 1.0) < 0.2)

	# 4. off: the trade is as it was before any of this
	sim.set("news_trade_enabled", false)
	var off: Dictionary = sim.call("_trade_bias", izani, "almanacs", "out", [str(izani["depot_id"])])
	sim.set("news_trade_enabled", true)
	ok("switched off, no news moves the trade", float(off["qty"]) == 1.0 and float(off["price"]) == 1.0)

	# an exchange with all of it in play still books every measure and coin
	sim.call("_execute_caravan_exchange", izani)
	sim.call("_execute_caravan_exchange", guild)
	var led: Dictionary = sim.call("get_ledger_report")
	ok("and after all of it the goods and the money still close", bool(led.get("ok", false)), str(led.get("max_abs_residual", "")))

	print("skywatch_trade_test: %d passed, %d failed" % [passed, failed])
	sw.queue_free()
	quit(1 if failed > 0 else 0)
	return true
