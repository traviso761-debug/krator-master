extends RefCounted
## Trade at a shop: buying and selling goods for money, the same rules for the player, a party member or anyone a town
## lets trade. The trade screen (`trade_window.gd`) is drawn on this; a town's sim keeps its shops as these records.
##   const KTrade := preload("res://krator/items/ktrade.gd")
##   KTrade.open_shop(money, shop)
##   KTrade.buy(money, shop, inv, "player", "flatbread", 2)   -> {ok, why, paid, got}
##   KTrade.sell(money, shop, inv, "player", "amber", 1)      -> {ok, why, paid, got}
##   KTrade.ledger(money, shop)                                -> {ok, till_want, till_have, stock_bad}
## A shop: {id, name, keeper, till (a KMoney account id), currency (the till's), stock {good: units},
## prices {good: what one unit sells for, in hundredths of the till's currency}, buys {good: what the shop pays a unit},
## room {good: how many more units its containers take}, items {good: the inventory item it is carried as}, optional:
## a town whose goods are items of another name ("good:rice") maps them here}. The shop sells what it holds at its price and buys only what
## it names in `buys`, while its till can pay and its containers have room. A buyer pays from an account in any
## currency: in the till's own it is a payment, in another it goes through the money changers, the spread to them
## (KMoney.exchange). Goods go by measure (KInventory.add_bulk): a carrier is refused a load past MAX_BURDEN of what it
## carries freely, where it could hardly walk. Every trade is in the shop's ledger, which closes: the till's opening
## + sales - purchases is its balance, and the stock's opening - sold + bought is its stock.
## Plain data; nothing here touches a node.

const KItems := preload("res://krator/items/kitems.gd")

## the most a carrier is let take on: twice what it carries freely, a third of its pace (KInventory.speed_mult)
const MAX_BURDEN := 2.0


## the inventory item a good of the shop is carried as
static func item_of(shop: Dictionary, good: String) -> String:
	return str((shop.get("items", {}) as Dictionary).get(good, good))


## start the shop's ledger here
static func open_shop(money: RefCounted, shop: Dictionary) -> void:
	shop["ledger"] = []
	shop["open"] = {"till": int(money.call("balance", str(shop["till"]))), "stock": (shop.get("stock", {}) as Dictionary).duplicate()}


## what n units cost a buyer paying from an account in its own currency (hundredths): through the changers if it is
## not the till's
static func cost_to(money: RefCounted, shop: Dictionary, good: String, n: int, payer_cur: String) -> int:
	var at_till: int = int((shop.get("prices", {}) as Dictionary).get(good, 0)) * n
	return int(money.call("cost_in", at_till, str(shop["currency"]), payer_cur))


## what n units fetch a seller paid into an account in its own currency
static func offer_to(money: RefCounted, shop: Dictionary, good: String, n: int, payee_cur: String) -> int:
	var at_till: int = int((shop.get("buys", {}) as Dictionary).get(good, 0)) * n
	return int(money.call("quote", at_till, str(shop["currency"]), payee_cur))


static func _fail(why: String) -> Dictionary:
	return {"ok": false, "why": why, "paid": 0, "got": 0}


## buy n units: the goods into the buyer's inventory, the money from the buyer's account into the till
static func buy(money: RefCounted, shop: Dictionary, inv: RefCounted, payer: String, good: String, n: int) -> Dictionary:
	if n <= 0:
		return _fail("nothing asked")
	var prices: Dictionary = shop.get("prices", {}) as Dictionary
	if not prices.has(good):
		return _fail("not for sale here")
	var stock: Dictionary = shop.get("stock", {}) as Dictionary
	if float(stock.get(good, 0.0)) + 1e-6 < float(n):
		return _fail("the shop has only %d" % int(floor(float(stock.get(good, 0.0)) + 1e-6)))
	if not money.call("has", payer):
		return _fail("no purse")
	var pcur: String = str((money.call("acct", payer) as Dictionary)["currency"])
	var price: int = int(prices[good]) * n
	var need: int = cost_to(money, shop, good, n, pcur)
	if int(money.call("balance", payer)) < need:
		return _fail("short of money: %s wanted" % str(money.call("format", need, pcur, true)))
	var kg := KItems.kg(item_of(shop, good)) * float(n)
	if inv != null and float(inv.call("load_kg")) + kg > float(inv.call("cap_kg")) * MAX_BURDEN:
		return _fail("too heavy to carry: %.1f kg more" % kg)
	var got: int = 0
	if pcur == str(shop["currency"]):
		got = int(money.call("pay", payer, str(shop["till"]), price, "bought " + good, true))
	else:
		got = int(money.call("exchange", payer, str(shop["till"]), need, "bought " + good))
	if got < price:
		# the changers could not change it (they are short of the shop's money): nothing has moved
		return _fail("the money changers cannot change it")
	stock[good] = float(stock.get(good, 0.0)) - float(n)
	if float(stock[good]) <= 1e-6:
		stock.erase(good)
	if inv != null:
		inv.call("add_bulk", item_of(shop, good), float(n))
	(shop["ledger"] as Array).append({"kind": "sale", "good": good, "n": n, "till": got, "by": payer})
	return {"ok": true, "why": "", "paid": need, "got": got}


## sell n units: the goods out of the seller's inventory into the shop's containers, the money from the till
static func sell(money: RefCounted, shop: Dictionary, inv: RefCounted, payee: String, good: String, n: int) -> Dictionary:
	if n <= 0:
		return _fail("nothing offered")
	var buys: Dictionary = shop.get("buys", {}) as Dictionary
	if not buys.has(good):
		return _fail("the shop does not buy it")
	if inv != null and float(inv.call("amount", item_of(shop, good))) + 1e-6 < float(n):
		return _fail("you have only %d" % int(floor(float(inv.call("amount", item_of(shop, good))) + 1e-6)))
	var room: Dictionary = shop.get("room", {}) as Dictionary
	if float(room.get(good, 0.0)) + 1e-6 < float(n):
		return _fail("no room in the shop's stores")
	if not money.call("has", payee):
		return _fail("no purse")
	var pcur: String = str((money.call("acct", payee) as Dictionary)["currency"])
	var price: int = int(buys[good]) * n
	if int(money.call("balance", str(shop["till"]))) < price:
		return _fail("the till is short")
	var got: int = 0
	if pcur == str(shop["currency"]):
		got = int(money.call("pay", str(shop["till"]), payee, price, "sold " + good, true))
	else:
		got = int(money.call("exchange", str(shop["till"]), payee, price, "sold " + good))
	if got <= 0:
		return _fail("the money changers cannot change it")
	if inv != null:
		inv.call("remove_bulk", item_of(shop, good), float(n))
	var stock: Dictionary = shop["stock"]
	stock[good] = float(stock.get(good, 0.0)) + float(n)
	room[good] = float(room.get(good, 0.0)) - float(n)
	(shop["ledger"] as Array).append({"kind": "purchase", "good": good, "n": n, "till": -price, "by": payee})
	return {"ok": true, "why": "", "paid": price, "got": got}


## a movement the shop's host made itself (a delivery to its stores, a citizen's purchase it settled, the till's takings
## carried to the treasury), into the ledger: kind "sale" takes n from the stock, "purchase" or "delivery" adds it,
## "till" moves only money; till_delta is the till's change
static func record(shop: Dictionary, kind: String, good: String, n: float, till_delta: int, by: String = "") -> void:
	if not shop.has("ledger"):
		shop["ledger"] = []
	(shop["ledger"] as Array).append({"kind": kind, "good": good, "n": n, "till": till_delta, "by": by})


## the shop's ledger: the till and the stock as its opening and its trades say they should be
static func ledger(money: RefCounted, shop: Dictionary) -> Dictionary:
	var op: Dictionary = shop.get("open", {"till": 0, "stock": {}}) as Dictionary
	var till_want: int = int(op["till"])
	var st: Dictionary = (op["stock"] as Dictionary).duplicate()
	for e_v: Variant in shop.get("ledger", []):
		var e: Dictionary = e_v
		till_want += int(e["till"])
		if str(e["kind"]) == "till" or str(e["good"]) == "":
			continue
		var sign := -1.0 if str(e["kind"]) == "sale" else 1.0
		st[e["good"]] = float(st.get(e["good"], 0.0)) + sign * float(e["n"])
	var till_have: int = int(money.call("balance", str(shop["till"])))
	var bad: Array = []
	var keys: Dictionary = {}
	for g_v: Variant in st:
		keys[g_v] = true
	for g_v: Variant in shop.get("stock", {}):
		keys[g_v] = true
	for g_v: Variant in keys:
		if absf(float(st.get(g_v, 0.0)) - float((shop["stock"] as Dictionary).get(g_v, 0.0))) > 1e-6:
			bad.append(str(g_v))
	return {"ok": till_want == till_have and bad.is_empty(), "till_want": till_want, "till_have": till_have, "stock_bad": bad}
