extends SceneTree
## Money and trade (krator/items/kmoney.gd, ktrade.gd), headless:
##   <godot> --headless --path godot --script res://tests/trade_test.gd
## Accounts in two currencies, payments, the money changers' spread, the books that close; buying and selling at a
## shop moves the goods and the money both ways, is refused when the buyer is short of money or strength, the shop of
## stock, room or till, and the shop's ledger closes. PASS or FAIL per check; any FAIL exits 1.
const KItems := preload("res://krator/items/kitems.gd")
const KInventory := preload("res://krator/items/kinventory.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const TradeWindow := preload("res://krator/items/trade_window.gd")
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _init() -> void:
	KItems.register("kt_grain", {"n": "grain, a sack", "kg": 25.0, "cat": "goods"})
	KItems.register("kt_amber", {"n": "amber, a nodule", "kg": 0.5, "cat": "goods"})
	KItems.register("kt_lens", {"n": "a lens", "kg": 0.3, "cat": "goods"})

	# ---- money ------------------------------------------------------------------------------------------------------
	var m := KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0, "unit": "Talents"},
		"rupee": {"name": "rupee", "talent": 1.0 / 12.0, "unit": "rupees"}}, 0.03)
	ok("each currency has its money changers", m.has("changer:talent") and m.has("changer:rupee"))
	m.account({"id": "treasury:town", "owner": "town", "kind": "treasury", "currency": "talent", "settlement": "town"})
	m.account({"id": "till:stall", "owner": "stall", "kind": "workplace", "currency": "rupee", "settlement": "town"})
	m.account({"id": "hh:1", "owner": "hh1", "kind": "household", "currency": "rupee", "settlement": "town"})
	m.account({"id": "player", "owner": "player", "kind": "player", "currency": "talent", "settlement": null})
	ok("a duplicate account or an unknown currency is refused", m.account({"id": "hh:1", "currency": "rupee"}).is_empty() and m.account({"id": "x", "currency": "shells"}).is_empty())
	m.mint("changer:rupee", 1200 * KMoney.MINOR, "opening")
	m.mint("changer:talent", 100 * KMoney.MINOR, "opening")
	m.mint("hh:1", 30 * KMoney.MINOR, "opening")
	m.mint("player", 10 * KMoney.MINOR, "opening")
	m.mint("till:stall", 50 * KMoney.MINOR, "opening")
	m.open_books()
	var paid := m.pay("hh:1", "till:stall", 340, "flatbread")
	ok("a household pays a stall 3.40 rupees", paid == 340 and m.balance("hh:1") == 2660 and m.balance("till:stall") == 5340)
	ok("a payment more than the balance is refused whole", m.pay("hh:1", "till:stall", 999999, "too dear", true) == 0 and m.balance("hh:1") == 2660)
	ok("and a payment across currencies goes through the changers, not pay", m.pay("player", "till:stall", 100) == 0)
	var q := m.quote(100, "talent", "rupee")
	ok("a Talent is 12 rupees, less the 3%% spread: %s" % m.format(q, "rupee"), q == 1164)
	var got := m.exchange("player", "till:stall", 100, "buy")
	ok("an exchange pays the changers in Talents and the till in rupees", got == 1164 and m.balance("player") == 900 and m.balance("till:stall") == 5340 + 1164)
	var need := m.cost_in(1200, "rupee", "talent")
	ok("12 rupees cost %d hundredths of a Talent through the changers, and that is enough" % need, m.quote(need, "talent", "rupee") >= 1200 and m.quote(need - 1, "talent", "rupee") < 1200)
	ok("the books close after payments and exchanges", m.check().is_empty(), str(m.check()))
	var tot_before: int = m.balance("hh:1")
	(m.acc["hh:1"] as Dictionary)["balance"] = tot_before + 5
	ok("money made outside mint shows in the check (and its fault is the household's town)", not m.check().is_empty())
	(m.acc["hh:1"] as Dictionary)["balance"] = tot_before
	ok("and the fix puts the books right", m.check().is_empty())
	var saved := JSON.stringify(m.to_dict())
	var back := KMoney.new()
	back.from_dict(JSON.parse_string(saved) as Dictionary)
	ok("the books save and come back the same", back.balance("till:stall") == m.balance("till:stall") and back.check().is_empty())

	# ---- a shop -----------------------------------------------------------------------------------------------------
	var shop := {"id": "stall", "name": "the grain stall", "keeper": "the keeper", "till": "till:stall", "currency": "rupee",
		"stock": {"kt_grain": 6.0, "kt_amber": 3.0}, "prices": {"kt_grain": 600, "kt_amber": 2400},
		"buys": {"kt_amber": 1800, "kt_lens": 3000}, "room": {"kt_amber": 4.0, "kt_lens": 0.0}}
	KTrade.open_shop(m, shop)
	var inv := KInventory.new(15.0)
	m.mint("player", 200 * KMoney.MINOR, "a purse found")
	m.open_books()
	var till0 := m.balance("till:stall")
	var pl0 := m.balance("player")
	var r := KTrade.buy(m, shop, inv, "player", "kt_grain", 2)
	ok("the player buys two sacks of grain in Talents: the grain in the bag, the stock down, the till up 12 rupees",
		bool(r["ok"]) and absf(inv.amount("kt_grain") - 2.0) < 1e-6 and absf(float(shop["stock"]["kt_grain"]) - 4.0) < 1e-6 and m.balance("till:stall") - till0 == int(r["got"]) and int(r["got"]) >= 1200, str(r))
	ok("and paid what cost_to said, in Talents", pl0 - m.balance("player") == int(r["paid"]) and int(r["paid"]) == KTrade.cost_to(m, shop, "kt_grain", 2, "talent"))
	r = KTrade.buy(m, shop, inv, "player", "kt_grain", 9)
	ok("buying more than the shop holds is refused, and nothing moves", not bool(r["ok"]) and absf(float(shop["stock"]["kt_grain"]) - 4.0) < 1e-6, str(r["why"]))
	r = KTrade.buy(m, shop, inv, "player", "kt_lens", 1)
	ok("buying what the shop does not sell is refused", not bool(r["ok"]))
	var weak := KInventory.new(0.0)
	r = KTrade.buy(m, shop, weak, "player", "kt_grain", 4)
	ok("a load past twice what the buyer carries freely is refused (%.0f kg on a %.0f kg carrier)" % [100.0, weak.cap_kg()], not bool(r["ok"]) and weak.amount("kt_grain") == 0.0, str(r["why"]))
	m.account({"id": "pauper", "owner": "pauper", "kind": "player", "currency": "rupee", "settlement": "town"})
	m.mint("pauper", 500, "a few coins")
	var pv := m.balance("pauper")
	r = KTrade.buy(m, shop, KInventory.new(15.0), "pauper", "kt_amber", 1)
	ok("a buyer short of money is refused, and keeps the money", not bool(r["ok"]) and m.balance("pauper") == pv, str(r["why"]))
	r = KTrade.buy(m, shop, inv, "player", "kt_amber", 1)
	ok("the player buys a nodule of amber", bool(r["ok"]) and absf(inv.amount("kt_amber") - 1.0) < 1e-6)
	var tl := m.balance("till:stall")
	var pl := m.balance("player")
	r = KTrade.sell(m, shop, inv, "player", "kt_amber", 1)
	ok("and sells it back: the amber in the shop's stock, the till pays 18 rupees, the player gets its worth in Talents less the spread",
		bool(r["ok"]) and inv.amount("kt_amber") == 0.0 and absf(float(shop["stock"]["kt_amber"]) - 3.0) < 1e-6 and tl - m.balance("till:stall") == 1800 and m.balance("player") - pl == m.quote(1800, "rupee", "talent"), str(r))
	ok("a round trip loses the shop's margin and the changers' spread", m.balance("player") < pl0 - int(KTrade.cost_to(m, shop, "kt_grain", 2, "talent")))
	inv.add_bulk("kt_lens", 1.0)
	r = KTrade.sell(m, shop, inv, "player", "kt_lens", 1)
	ok("selling to a shop with no room for it is refused, and the seller keeps it", not bool(r["ok"]) and inv.amount("kt_lens") == 1.0, str(r["why"]))
	r = KTrade.sell(m, shop, inv, "player", "kt_amber", 1)
	ok("selling what you do not have is refused", not bool(r["ok"]))
	r = KTrade.sell(m, shop, inv, "player", "kt_grain", 1)
	ok("selling what the shop does not buy is refused", not bool(r["ok"]))
	shop["room"]["kt_lens"] = 2.0
	m.burn("till:stall", m.balance("till:stall") - 1000, "takings to the treasury")
	var tl2 := m.balance("till:stall")
	r = KTrade.sell(m, shop, inv, "player", "kt_lens", 1)
	ok("a till short of the price cannot buy", not bool(r["ok"]) and m.balance("till:stall") == tl2, str(r["why"]))
	var lg := KTrade.ledger(m, shop)
	ok("money taken from the till outside the ledger shows in it", not bool(lg["ok"]) and (lg["stock_bad"] as Array).is_empty())
	KTrade.record(shop, "till", "", 0.0, int(lg["till_have"]) - int(lg["till_want"]), "the takings to the treasury")
	lg = KTrade.ledger(m, shop)
	ok("and booked, the shop's ledger closes: till and stock", bool(lg["ok"]), str(lg))
	ok("and the money's books close", m.check().is_empty(), str(m.check()))

	# ---- the screen ---------------------------------------------------------------------------------------------------
	shop["stock"]["kt_grain"] = 4.0
	var win: PanelContainer = TradeWindow.new()
	root.add_child(win)
	var winv := KInventory.new(15.0)
	win.call("bind", m, shop, winv, "player")
	var wares: Tree = win.get("_wares")
	var bag: Tree = win.get("_bag")
	var rows: Array = []
	for ti: TreeItem in wares.get_root().get_children():
		rows.append([str(ti.get_metadata(0)), ti.get_text(0), ti.get_text(1), ti.get_text(2)])
	ok("the screen lists each ware with its count and its price in rupees and Talents: %s" % str(rows), rows.size() >= 1 and str(rows[0][2]).begins_with("×") and str(rows[0][3]).contains("rupees") and str(rows[0][3]).contains("Talents"))
	var note_b: TreeItem = bag.get_root().get_child(0)
	ok("an empty bag says so, and what the shop buys is on its tip (%s)" % note_b.get_text(0), bag.get_root().get_child_count() == 1 and str(note_b.get_metadata(0)) == "" and note_b.get_tooltip_text(0).contains("It buys"))
	var gi: TreeItem = null
	for ti2: TreeItem in wares.get_root().get_children():
		if str(ti2.get_metadata(0)) == "kt_grain":
			gi = ti2
	gi.select(0)
	win.call("_update_buttons")
	var bt: Button = win.get("_buy")
	ok("a ware chosen, Buy names its price (%s)" % bt.text, not bt.disabled and bt.text.begins_with("Buy for "))
	var traded: Array = []
	win.connect("traded", func(k: String, g: String, n: int, _r: Dictionary) -> void: traded.append([k, g, n]))
	win.call("_do_buy")
	ok("and Buy trades through the shop's rules: one grain into the bag, the screen tells the host", winv.amount("kt_grain") == 1.0 and traded == [["buy", "kt_grain", 1]] and float(shop["stock"]["kt_grain"]) == 3.0, str(traded))
	ok("the shop's ledger and the books still close", bool(KTrade.ledger(m, shop)["ok"]) and m.check().is_empty())
	win.queue_free()
	print("trade_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
