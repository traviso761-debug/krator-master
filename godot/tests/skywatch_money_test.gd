extends SceneTree
## Skywatch's money (sw_sim_layer.gd on krator/items/kmoney.gd and ktrade.gd): Jimjam's rupee, 12 to the Izani Talent
## (the owner, 2026-12-11). Every shop keeps a till in rupees and has its keeper; households hold rupees; the Raja's
## treasury and the bazaar's merchant houses Talents. A day of the town: wages paid in rupees, the shops' takings in
## their tills, the excise to the Crown, and the books close. The player, in Talents, asks a shopkeeper to trade and buys
## and sells through the changers. Headless:
##   godot --headless --path godot --script res://tests/skywatch_money_test.gd
const KTrade := preload("res://krator/items/ktrade.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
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
	var km: RefCounted = sim.get("kmoney")
	var cits: Array = sim.get("citizens")
	var places: Dictionary = sim.get("places")
	ok("the town keeps its books in two currencies, the rupee at 12 to the Talent", km != null and absf(float(km.get("cur")["rupee"]["talent"]) * 12.0 - 1.0) < 1e-9)

	var shops: Array = []
	var keepers := 0
	for pid: String in places:
		if not ((places[pid] as Dictionary).get("shop", []) as Array).is_empty():
			shops.append(pid)
			if int((places[pid] as Dictionary).get("keeper", -1)) >= 0:
				keepers += 1
	var tills := 0
	for pid2: String in shops:
		if km.call("has", "till:" + pid2) and str((km.call("acct", "till:" + pid2) as Dictionary)["currency"]) == "rupee":
			tills += 1
	ok("every shop (%d) has a till in rupees, and %d of them a keeper who works there" % [shops.size(), keepers], tills == shops.size() and keepers >= shops.size() * 3 / 4)
	var purses := 0
	for c: Dictionary in cits:
		if km.call("has", "cit:%d" % int(c["idx"])) and str((km.call("acct", "cit:%d" % int(c["idx"])) as Dictionary)["currency"]) == "rupee":
			purses += 1
	ok("every citizen's purse holds rupees (%d)" % purses, purses == cits.size())
	ok("the Raja's treasury, the bazaar and the player hold Talents", str((km.call("acct", "treasury:skywatch") as Dictionary)["currency"]) == "talent" and str((km.call("acct", "guild:bazaar") as Dictionary)["currency"]) == "talent" and str((km.call("acct", "player") as Dictionary)["currency"]) == "talent")

	# a day of the town
	sim.call("jump_to_clock", 45.0, 6.0)
	sim.call("reset_ledger")
	var tills0: int = 0
	for pid3: String in shops:
		tills0 += int(km.call("balance", "till:" + pid3))
	var rep0: Dictionary = km.call("report")
	var paid0: Dictionary = (rep0["currencies"]["rupee"]["paid"] as Dictionary).duplicate()
	for i in range(104):
		sim.call("step_minutes", 15.0)
	var rep1: Dictionary = km.call("report")
	var paid1: Dictionary = rep1["currencies"]["rupee"]["paid"]
	var wages := int(paid1.get("wages", 0)) - int(paid0.get("wages", 0))
	var took := 0
	for k_v: Variant in paid1:
		if str(k_v).begins_with("bought at "):
			took += int(paid1[k_v]) - int(paid0.get(k_v, 0))
	var excise := int(paid1.get("till excise", 0)) - int(paid0.get("till excise", 0))
	ok("a day: the Crown paid %s in wages, the shops took %s from their customers, %s went to the Crown in excise" % [km.call("format", wages, "rupee", true), km.call("format", took, "rupee", false), km.call("format", excise, "rupee", false)],
		wages > 0 and took > 0 and excise > 0)
	ok("the money's books close (opening + minted - burned + in - out, each currency)", (km.call("check") as Array).is_empty(), str(km.call("check")))
	var led: Dictionary = sim.call("get_ledger_report")
	ok("and the town's ledger closes, money and goods (money residual %.4f)" % float(led["money_residual"]), bool(led["ok"]), str(led["money_residual"]))

	# four more days: the rupees go round (wages out of the changers, takings back through them), so the Crown keeps paying
	var worst_unpaid := 0.0
	var low_changer := 1 << 40
	for d in range(4):
		for i2 in range(96):
			sim.call("step_minutes", 15.0)
			low_changer = mini(low_changer, int(km.call("balance", "changer:rupee")))
		worst_unpaid = maxf(worst_unpaid, float((sim.get("metrics") as Dictionary).get("wages_unpaid_share", 0.0)))
	ok("five days on, every wage was paid (worst day %.0f%% unpaid), the changers never ran out of rupees (low %s), the treasury holds %.0f Talents" % [worst_unpaid * 100.0, km.call("format", low_changer, "rupee", false), float(sim.call("treasury_talents"))],
		worst_unpaid < 1e-6 and low_changer > 0)
	var mny: Dictionary = sim.get("money")
	ok("the Crown's subsidy comes a week at a time, 240 Talents a day: no more than two weeks in five days (%.0f in five days)" % float(mny["subsidy_received"]), float(mny["subsidy_received"]) <= 240.0 * 14.0 + 1e-3, str(mny))
	ok("and the books still close", (km.call("check") as Array).is_empty() and bool((sim.call("get_ledger_report") as Dictionary)["ok"]), str(km.call("check")))

	# the player and a shopkeeper
	var at_shop := ""
	var keeper := -1
	for pid4: String in shops:
		var ki: int = int((places[pid4] as Dictionary).get("keeper", -1))
		if ki < 0:
			continue
		var kc: Dictionary = cits[ki]
		# set the keeper at the counter: the test asks of a keeper at work
		kc["act"] = "WORK"
		kc["place_id"] = pid4
		if str(sim.call("keeper_shop_here", ki)) == pid4:
			var rec: Dictionary = sim.call("shop_record", pid4)
			var any := false
			for g_v: Variant in rec["prices"]:
				if float((rec["stock"] as Dictionary).get(g_v, 0.0)) >= 2.0:
					any = true
			if any:
				at_shop = pid4
				keeper = ki
				break
	ok("a shopkeeper at a shop with stock is found (%s)" % at_shop, at_shop != "")
	if at_shop == "":
		print("skywatch_money_test: %d passed, %d failed" % [passed, failed])
		quit(1)
		return true
	var acts: Array = sim.call("get_talk_actions", keeper)
	var has_trade := false
	for a_v: Variant in acts:
		if str((a_v as Dictionary).get("id", "")) == "trade":
			has_trade = true
	ok("talking to the keeper offers Trade", has_trade, str(acts))
	var asked: Array = []
	sim.connect("trade_requested", func(pid_s: String, _k: int) -> void: asked.append(pid_s))
	var said: Dictionary = sim.call("do_talk_action", keeper, "trade")
	ok("and asking opens the shop's trade: %s" % str(said.get("line", "")), bool(said.get("ok", false)) and asked == [at_shop])
	var shop: Dictionary = sim.call("shop_record", at_shop)
	KTrade.open_shop(km, shop)
	var good := ""
	for g2_v: Variant in shop["prices"]:
		if float((shop["stock"] as Dictionary).get(g2_v, 0.0)) >= 2.0:
			good = str(g2_v)
			break
	var inv: RefCounted = sim.call("get_player_inv")
	var stock0 := float((places[at_shop] as Dictionary)["stock"][good])
	var till_a := int(km.call("balance", "till:" + at_shop))
	var pl_a := int(km.call("balance", "player"))
	var r: Dictionary = KTrade.buy(km, shop, inv, "player", good, 1)
	if bool(r["ok"]):
		sim.call("book_player_trade", "buy", good, 1)
	ok("the player buys a %s for %s (%s at the till): out of the shop's own stock, into the player's bag" % [good, km.call("format", int(r["paid"]), "talent", false), km.call("format", int(r["got"]), "rupee", true)],
		bool(r["ok"]) and absf(float((places[at_shop] as Dictionary)["stock"].get(good, 0.0)) - (stock0 - 1.0)) < 1e-6 and absf(float(inv.call("amount", "good:" + good)) - 1.0) < 1e-6
		and int(km.call("balance", "till:" + at_shop)) - till_a == int(r["got"]) and pl_a - int(km.call("balance", "player")) == int(r["paid"]), str(r))
	var paid_buy: int = int(r["paid"])
	var shop_room: float = float((shop["room"] as Dictionary).get(good, 0.0))
	if shop_room >= 1.0:
		r = KTrade.sell(km, shop, inv, "player", good, 1)
		if bool(r["ok"]):
			sim.call("book_player_trade", "sell", good, 1)
		ok("and sells it back for less (%s)" % km.call("format", int(r["got"]), "talent", false), bool(r["ok"]) and float(inv.call("amount", "good:" + good)) < 1e-6 and int(r["got"]) < paid_buy, str(r))
	var poor := KTrade.buy(km, shop, inv, "cit:%d" % keeper, good, 999)
	ok("asking more than the shop holds is refused", not bool(poor["ok"]))
	var lg: Dictionary = KTrade.ledger(km, shop)
	ok("the shop's ledger of the player's trades closes", bool(lg["ok"]), str(lg))
	ok("the money's books still close", (km.call("check") as Array).is_empty(), str(km.call("check")))
	var led2: Dictionary = sim.call("get_ledger_report")
	ok("and so does the town's ledger, the trade booked as goods out and in", bool(led2["ok"]), "money %s, goods %s" % [str(led2["money_residual"]), str(led2["max_abs_residual"])])
	print("skywatch_money_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
	return true
