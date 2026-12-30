extends RefCounted
## TO BUY AND TO SELL HERE BY WORD OF MOUTH: whoever has a thing to sell names it and its price when one speaks to them, and whoever speaks to them again before
## they have turned to somebody else has bought it. (There is no window for it: nobody here writes a price down.) The one who comes at night buys, in the same way,
## the best thing that one has on one, and says that it is worth nothing.
##
## What is sold is part of what they carried in: it comes out of the stock at their feet (bn_sim_goods.gd: low.unload, low.market) by its weight, and is entered as
## gone out. The money goes by KTrade, on KMoney's accounts: the coins in the visitor's bag stand in the account "player" for as long as that takes. All prices *proposed*.

const KTrade := preload("res://krator/items/ktrade.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const LONG := 7.0                        # game minutes for which a price stands (some twenty seconds)
const COIN := "bn_qud"

## who has what: [the thing (bn_wares.gd), its good, kg, quds, what is said]
const SELLS := {
	"smuggler": [["tea", "tea", 1.0, 72, "“{price},” {he} says, about a brick of tea. “It has never had a stamp on it. That is what you are paying for.”"],
		["powder", "powder", 0.4, 45, "“{price} for a horn of it,” {he} says. “Keep it dry. Keep it a long way from me.”"],
		["gunlock", "gunlocks", 0.6, 115, "“{price},” {he} says, and unwraps one, and wraps it up again. “It is not for anything yet. That is what is good about it.”"]],
	"stranger0": [["glass", "wares", 0.08, 30, "“{price} for the glass,” {he} says. “It makes small things large. It cannot be persuaded to do the opposite.”"]],
	"stranger1": [["scarf", "cloth", 0.05, 14, "“{price}, for the scarf,” {he} says. “It was a present. I was present.”"]],
	"stranger2": [["hook", "wares", 1.8, 60, "“{price}. A hook, and forty metres of what is on it,” {he} says. “For people who leave by the window.”"]],
	"stranger3": [["pass", "tea", 0.01, 25, "{He} puts a paper on the cloth, shows me two hands and a half, and looks at something else. It is a pass, and it is {price}."]],
	"stranger4": [["keys", "iron", 0.35, 8, "“{price} for the keys,” {he} says. “They are the ones to the mine. I would rather that somebody else had them.”"]],
	"stranger5": [], "stranger6": [], "stranger7": [],
	"undyed7": [["shoe", "wares", 0.3, 2, "“{price} for the shoe,” {he} says. “It is a left one. They all are. I do not ask.”"]],
	"purse": [["tally", "wares", 0.03, 40, "“{price},” says the Purse, and turns it over. “It is half a tally. Whoever carries it is not touched. We are keeping the other half, so that we know whom not to touch.”"]]}

## what the one who comes at night gives for a thing out of this house
const BUYS := {"tally": 3, "tea": 30, "salt": 3, "powder": 18, "gunlock": 48, "caltrop": 1, "smoke": 4, "hook": 20, "needles": 1, "face": 35, "beard": 11, "kohl": 2, "pass": 9, "die": 14, "glass": 12, "ink": 3, "leaf": 6, "sleep": 9, "cure": 5,
	"bane": 12, "cup": 4, "lamp": 5, "bell": 4, "keys": 2, "cellkey": 2, "pin": 1, "unworn": 1, "splinter": 25, "camel": 1, "letter": 2, "dice": 5, "scarf": 6, "weight": 2, "handwheel": 5, "nail": 1, "ninth": 40, "prism": 90}
const WORTHLESS := ["It has been wet.", "I have two of them already. I am sorry that I have two.", "I say it out of kindness.", "Look at it. No, do not look at it.", "I know the man it belonged to. He was glad to be rid of it."]
const ONES := ["none", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
const TENS := ["", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"]


static func words(n: int) -> String:
	if n < 20:
		return ONES[maxi(n, 0)]
	if n < 100:
		return TENS[n / 10] + ("-" + ONES[n % 10] if n % 10 else "")
	return ONES[n / 100] + " hundred" + (" and " + words(n % 100) if n % 100 else "")


static func _up(s: String) -> String:
	return s.left(1).to_upper() + s.substr(1)


## which list a person sells from, and where it lies: ["smuggler", "low.unload", till], or []
static func stall(c: Dictionary) -> Array:
	if bool((c["cp"] as Dictionary)["moving"]) or bool(c["away"]):
		return []
	var role := str(c["role"])
	var k := int(c["k"])
	match role:
		"smuggler":
			return ["smuggler", "low.unload", "road:smugglers"] if k > 0 and str(c["on"]).begins_with("smug") else []
		"stranger":
			return ["stranger%d" % k, "low.market", "road:market"] if str(c["act"]) == "SELL" else []
		"undyed":
			return ["undyed7", "low.market", "chest:house"] if k == 7 and str(c["on"]) == "sell5" else []
		"purse":
			return ["purse", "low.market", "chest:house"] if str(c["on"]) == "sell8" else []
		"fence":
			return ["fence", "low.unload" if str(c["on"]).begins_with("low.fence") else "low.market", "road:fence"] if k == 0 and (str(c["on"]).begins_with("low.fence") or str(c["act"]) == "SELL") else []
	return []


## what is said about it: `line` is what they would have said anyway. "" when there is nothing to sell, or nobody to sell to
static func word(sim: Object, c: Dictionary, host: Node, line: String) -> String:
	var s := stall(c)
	if s.is_empty():
		return ""
	var tch: Variant = host.get("touch")
	var inv: RefCounted = (tch as Object).get("inv") if tch != null else null
	if inv == null:
		return ""
	var t := float(sim.get("clock_min"))
	var d: Dictionary = sim.get("deal")
	if not d.is_empty() and str(d["who"]) == str(c["id"]) and t - float(d["t"]) <= LONG:
		sim.set("deal", {})
		return _buy(sim, c, host, inv, d) if str(d["kind"]) == "buy" else _sell(sim, c, host, inv, d)
	var o := _best(inv, sim, s) if str(s[0]) == "fence" else _offer(sim, c, s, t)
	if o.is_empty():
		return ""
	o["who"] = str(c["id"])
	o["t"] = t
	sim.set("deal", o)
	return line + "\n\n" + str(o["say"])


static func _offer(sim: Object, c: Dictionary, s: Array, t: float) -> Dictionary:
	var L: Array = SELLS.get(s[0], [])
	var stock: Dictionary = ((sim.get("places") as Dictionary)[s[1]] as Dictionary)["stock"]
	var from := int(c["k"]) + int(floorf(t / 31.0))
	for j in L.size():
		var q: Array = L[posmod(from + j, L.size())]
		if float(stock.get(q[1], 0.0)) >= float(q[2]):
			return {"kind": "buy", "item": q[0], "good": q[1], "kg": q[2], "price": q[3], "from": s[1], "till": s[2], "say": str(q[4]).format({"price": _up(words(int(q[3]))) if str(q[4]).begins_with("“{price}") else words(int(q[3]))})}
	return {}


static func _best(inv: RefCounted, sim: Object, s: Array) -> Dictionary:
	var best := ""
	for g: String in BUYS:
		if int(inv.call("count", "bn_" + g)) > 0 and (best == "" or int(BUYS[g]) > int(BUYS[best])):
			best = g
	if best == "":
		return {}
	var r := _ware(best)
	if float(sim.call("room_for", s[1], "wares")) < float(r[2]):
		return {}
	return {"kind": "sell", "item": best, "good": "wares", "kg": float(r[2]), "price": int(BUYS[best]), "from": s[1], "till": s[2],
		"say": "“For the %s, %s,” {he} says. “%s”" % [str(r[1]), words(int(BUYS[best])), WORTHLESS[posmod(int(BUYS[best]) + best.length(), WORTHLESS.size())]]}


static func _ware(id: String) -> Array:
	for q: Array in (load("res://black_ninth/bn_wares.gd") as GDScript).get_script_constant_map()["LIST"]:
		if str(q[0]) == id:
			return q
	return [id, id, 0.1]


## the visitor's coins into the account, and what is left of them back into the bag
static func _open(km: RefCounted, inv: RefCounted) -> int:
	var n := int(inv.call("count", COIN))
	if n > 0:
		km.call("mint", "player", n * KMoney.MINOR, "out of the bag")
	return n


static func _shut(km: RefCounted, inv: RefCounted, had: int) -> void:
	var left := int(km.call("balance", "player"))
	if left > 0:
		km.call("burn", "player", left, "into the bag", true)
	var n := left / KMoney.MINOR
	if n < had:
		inv.call("remove", COIN, had - n)
	elif n > had:
		inv.call("add", COIN, n - had)


static func _buy(sim: Object, c: Dictionary, host: Node, inv: RefCounted, d: Dictionary) -> String:
	var price := int(d["price"])
	var had := int(inv.call("count", COIN))
	if had < price:
		return "“You have %s,” {he} says, without looking. “It is %s.”" % [words(had), words(price)]
	var stock: Dictionary = ((sim.get("places") as Dictionary)[d["from"]] as Dictionary)["stock"]
	if float(stock.get(d["good"], 0.0)) < float(d["kg"]):
		return "“It has gone,” {he} says. “One should not think about it for so long.”"
	if int(inv.call("add", "bn_" + str(d["item"]), 1)) > 0:
		return "“And where are you going to put it?” {he} asks. {He} is right. I have not got a hand free."
	var km: RefCounted = sim.get("kmoney")
	_open(km, inv)
	var shop := {"id": "word", "till": d["till"], "currency": "qud", "stock": {d["item"]: 1.0}, "prices": {d["item"]: price * KMoney.MINOR}, "items": {d["item"]: "bn_" + str(d["item"])}, "ledger": []}
	var r: Dictionary = KTrade.buy(km, shop, null, "player", str(d["item"]), 1)
	_shut(km, inv, had)
	if not bool(r["ok"]):
		inv.call("remove", "bn_" + str(d["item"]), 1)
		return "“No,” {he} says. “I have changed my mind. It happens.”"
	stock[d["good"]] = float(stock[d["good"]]) - float(d["kg"])
	if float(stock[d["good"]]) <= 1e-6:
		sim.call("_book", "exported", str(d["good"]), float(stock[d["good"]]))
		stock.erase(d["good"])
	sim.call("_book", "exported", str(d["good"]), float(d["kg"]))
	_told(sim, c, host)
	return ["“It is one short,” {he} says. We count it again. It is not.", "“Done,” {he} says. {He} does not wrap it. “You bought it somewhere else.”", "The money goes into one sleeve and the thing comes out of the other."][posmod(int(c["i"]) + price, 3)] \
		if price != 2 else "“It was a pleasure,” {he} says. It seems that it was."


static func _sell(sim: Object, c: Dictionary, host: Node, inv: RefCounted, d: Dictionary) -> String:
	var id := "bn_" + str(d["item"])
	if int(inv.call("count", id)) < 1:
		return "“You had it a moment ago,” {he} says. {He} looks quite proud of me."
	var km: RefCounted = sim.get("kmoney")
	var had := _open(km, inv)
	var shop := {"id": "word", "till": d["till"], "currency": "qud", "stock": {}, "buys": {d["item"]: int(d["price"]) * KMoney.MINOR}, "room": {d["item"]: 1.0}, "items": {d["item"]: id}, "ledger": []}
	var r: Dictionary = KTrade.sell(km, shop, null, "player", str(d["item"]), 1)
	_shut(km, inv, had)
	if not bool(r["ok"]):
		return "“I have been buying all evening,” {he} says, and shows me an empty bag."
	inv.call("remove", id, 1)
	var got: float = sim.call("_lay", str(d["from"]), "wares", float(d["kg"]))
	sim.call("_book", "imported", "wares", got)
	_told(sim, c, host)
	return "{He} counts %s into my hand, one at a time, like somebody who is saying goodbye to them." % words(int(d["price"]))


static func _told(sim: Object, c: Dictionary, host: Node) -> void:
	var m: Dictionary = sim.get("metrics")
	m["player_trades"] = int(m.get("player_trades", 0)) + 1
	host.call("sound", "coin", (c["cp"] as Dictionary)["pos3"] + Vector3.UP, 0.8)
