extends RefCounted
## Money: M0 of `core/simulation/PLAN-MONEY.md`, a port of `SIM.money` (`core/simulation/77-sim-6-money.js`), with its
## names and shapes, so a Godot town keeps the same books as the browser sim.
##   const KMoney := preload("res://krator/items/kmoney.gd")
##   var m := KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0}, "rupee": {"name": "rupee", "talent": 1.0 / 12.0}})
##   m.account({"id": "till:shop_a", "owner": "shop_a", "kind": "workplace", "currency": "rupee", "settlement": "skywatch"})
##   m.mint("treasury:skywatch", 640 * 100, "opening")   # balances are whole numbers in the smallest unit (hundredths)
##   m.pay("hh:12", "till:shop_a", 340, "flatbread")
##   m.exchange("player", "till:shop_a", 120, "buy")   # two currencies: through the money changers, less the spread
## Each nation has its own currency, the Izani Talent is the trade money everyone takes, and prices compare in it
## (LORE.md, "Coinage is settled"). A currency is {id, name, talent (its value in Talents), unit}. An account is
## {id, owner, kind, currency, settlement, owned_by, name, balance}: kind is treasury, guild, workplace, household,
## player, caravan, changer or other. Every payment moves money between two accounts in one call; only `mint` (a
## faucet) and `burn` (a sink) change the total. Each currency gets a changer account ("changer:<currency>") that the
## exchange pays through, so the spread is the changers'. The books, per settlement and currency, are {minted, burned,
## in, out}, and they close: opening + minted - burned + in - out = the accounts' total (`check`).
## Plain data; nothing here touches a node.

## the smallest unit: balances and prices are whole hundredths of a currency's unit
const MINOR := 100

var cur: Dictionary = {}       # currency id -> {id, name, talent, unit}
var acc: Dictionary = {}       # account id -> account
var order: Array = []          # account ids, in the order they were opened
var books: Dictionary = {}     # settlement ("" none) -> currency -> {minted, burned, in, out}
var flows: Dictionary = {}     # currency -> {minted: {why: n}, burned: {why: n}, paid: {why: n}}
var opening: Dictionary = {}   # settlement -> currency -> total when the books were opened (`open_books`)
var spread := 0.03


func _init(currencies: Dictionary = {}, p_spread: float = 0.03, changers: bool = true) -> void:
	spread = p_spread
	for c_v: Variant in currencies:
		var cd: Dictionary = currencies[c_v]
		if not float(cd.get("talent", 0.0)) > 0.0:
			push_error("KMoney: currency %s needs its value in Talents" % str(c_v))
			continue
		cur[str(c_v)] = {"id": str(c_v), "name": str(cd.get("name", c_v)), "talent": float(cd["talent"]), "unit": str(cd.get("unit", c_v))}
	if changers:
		for c: String in cur:
			account({"id": "changer:" + c, "owner": "changers", "kind": "changer", "currency": c,
				"name": "the money changers (%s)" % str((cur[c] as Dictionary)["name"])})


## open an account. -> the account, or {} (unknown currency, duplicate id)
func account(o: Dictionary) -> Dictionary:
	var id: String = str(o.get("id", ""))
	if id == "" or acc.has(id) or not cur.has(str(o.get("currency", ""))):
		push_error("KMoney.account: %s (an id, a known currency, not opened before)" % id)
		return {}
	var a := {"id": id, "owner": o.get("owner", null), "kind": str(o.get("kind", "other")), "currency": str(o["currency"]),
		"settlement": o.get("settlement", null), "owned_by": o.get("owned_by", null), "name": o.get("name", null), "balance": 0}
	acc[id] = a
	order.append(id)
	return a


func acct(id: String) -> Dictionary:
	return acc.get(id, {}) as Dictionary


func has(id: String) -> bool:
	return acc.has(id)


func balance(id: String) -> int:
	return int((acc.get(id, {}) as Dictionary).get("balance", 0))


## the accounts that match: {kind, settlement, currency, owned_by} (each optional)
func accounts(q: Dictionary = {}) -> Array:
	var out: Array = []
	for id: String in order:
		var a: Dictionary = acc[id]
		if q.has("kind") and str(a["kind"]) != str(q["kind"]):
			continue
		if q.has("settlement") and a["settlement"] != q["settlement"]:
			continue
		if q.has("currency") and str(a["currency"]) != str(q["currency"]):
			continue
		if q.has("owned_by") and a["owned_by"] != q["owned_by"]:
			continue
		out.append(a)
	return out


static func _key(s: Variant) -> String:
	return "" if s == null else str(s)


func _book(s: Variant, c: String) -> Dictionary:
	var k := _key(s)
	if not books.has(k):
		books[k] = {}
	var t: Dictionary = books[k]
	if not t.has(c):
		t[c] = {"minted": 0, "burned": 0, "in": 0, "out": 0}
	return t[c]


func _flow(c: String, kind: String, why: String, n: int) -> void:
	if not flows.has(c):
		flows[c] = {"minted": {}, "burned": {}, "paid": {}}
	var f: Dictionary = (flows[c] as Dictionary)[kind]
	f[why] = int(f.get(why, 0)) + n


func _ok(n: int, what: String) -> bool:
	if n < 0:
		push_error("KMoney: %s must be a whole number >= 0, not %d" % [what, n])
		return false
	return true


## money from nowhere (a mint, a subsidy from beyond the map, the opening balances). -> how much
func mint(id: String, n: int, why: String = "minted") -> int:
	if not acc.has(id) or not _ok(n, "a mint") or n == 0:
		return 0
	var a: Dictionary = acc[id]
	a["balance"] = int(a["balance"]) + n
	var b := _book(a["settlement"], str(a["currency"]))
	b["minted"] = int(b["minted"]) + n
	_flow(str(a["currency"]), "minted", why, n)
	return n


## money out of the world (paid to someone off the map). whole: all of n or nothing. -> how much
func burn(id: String, n: int, why: String = "burned", whole: bool = false) -> int:
	if not acc.has(id) or not _ok(n, "a burn"):
		return 0
	var a: Dictionary = acc[id]
	var k: int = (n if int(a["balance"]) >= n else 0) if whole else mini(n, int(a["balance"]))
	if k == 0:
		return 0
	a["balance"] = int(a["balance"]) - k
	var b := _book(a["settlement"], str(a["currency"]))
	b["burned"] = int(b["burned"]) + k
	_flow(str(a["currency"]), "burned", why, k)
	return k


## pay between two accounts of one currency. whole: all of n or nothing. -> how much was paid
func pay(from: String, to: String, n: int, why: String = "paid", whole: bool = false) -> int:
	if not acc.has(from) or not acc.has(to) or not _ok(n, "a payment"):
		return 0
	var f: Dictionary = acc[from]
	var t: Dictionary = acc[to]
	if str(f["currency"]) != str(t["currency"]):
		push_error("KMoney.pay %s > %s: %s to %s (use exchange)" % [from, to, f["currency"], t["currency"]])
		return 0
	var k: int = (n if int(f["balance"]) >= n else 0) if whole else mini(n, int(f["balance"]))
	if k == 0 or from == to:
		return 0
	f["balance"] = int(f["balance"]) - k
	t["balance"] = int(t["balance"]) + k
	_flow(str(f["currency"]), "paid", why, k)
	if _key(f["settlement"]) != _key(t["settlement"]):
		var bo := _book(f["settlement"], str(f["currency"]))
		bo["out"] = int(bo["out"]) + k
		var bi := _book(t["settlement"], str(t["currency"]))
		bi["in"] = int(bi["in"]) + k
	return k


## what n of one currency comes to in another at the changers, after the spread
func quote(n: int, from_cur: String, to_cur: String) -> int:
	if from_cur == to_cur:
		return n
	if not cur.has(from_cur) or not cur.has(to_cur):
		return 0
	return int(floor(float(n) * float(cur[from_cur]["talent"]) / float(cur[to_cur]["talent"]) * (1.0 - spread) + 1e-9))


## how much of one currency must be changed to get at least n of another
func cost_in(n: int, to_cur: String, from_cur: String) -> int:
	if from_cur == to_cur:
		return n
	if not cur.has(from_cur) or not cur.has(to_cur) or n <= 0:
		return 0
	var need := int(ceil(float(n) * float(cur[to_cur]["talent"]) / float(cur[from_cur]["talent"]) / (1.0 - spread) - 1e-9))
	while quote(need, from_cur, to_cur) < n:
		need += 1
	return need


## pay across two currencies through the money changers, the spread to them: n of the payer's money in, its worth less
## the spread out. All or nothing (the payer short, or the changers short of the other money). -> what the payee got
func exchange(from: String, to: String, n: int, why: String = "exchange") -> int:
	if not acc.has(from) or not acc.has(to) or not _ok(n, "an exchange"):
		return 0
	var f: Dictionary = acc[from]
	var t: Dictionary = acc[to]
	if str(f["currency"]) == str(t["currency"]):
		return pay(from, to, n, why, true)
	var cf := "changer:" + str(f["currency"])
	var ct := "changer:" + str(t["currency"])
	if not acc.has(cf) or not acc.has(ct):
		push_error("KMoney.exchange: no money changers for %s and %s" % [f["currency"], t["currency"]])
		return 0
	var got := quote(n, str(f["currency"]), str(t["currency"]))
	if n == 0 or int(f["balance"]) < n or balance(ct) < got or got == 0:
		return 0
	pay(from, cf, n, why + " (in)", true)
	pay(ct, to, got, why + " (out)", true)
	return got


## a sum in a currency's units and its worth in Talents: "3.40 rupees (0.28 Talents)"
func format(n: int, c: String, with_talents: bool = true) -> String:
	var cd: Dictionary = cur.get(c, {"name": c, "talent": 1.0, "unit": c}) as Dictionary
	var s := "%.2f %s" % [float(n) / MINOR, str(cd["unit"])]
	if with_talents and float(cd["talent"]) != 1.0:
		s += " (%.2f Talents)" % (float(n) / MINOR * float(cd["talent"]))
	return s


## the money supply by settlement and currency now
func totals() -> Dictionary:
	var out: Dictionary = {}
	for id: String in order:
		var a: Dictionary = acc[id]
		var k := _key(a["settlement"])
		if not out.has(k):
			out[k] = {}
		var t: Dictionary = out[k]
		t[a["currency"]] = int(t.get(a["currency"], 0)) + int(a["balance"])
	return out


## start the books here: the totals now are each settlement's opening, and the flows start from nought
func open_books() -> void:
	opening = totals()
	books.clear()
	flows.clear()


## the books' check: every settlement and currency whose accounts do not come to opening + minted - burned + in - out.
## -> [] when every book closes
func check() -> Array:
	var bad: Array = []
	var now := totals()
	var keys: Dictionary = {}
	for k_v: Variant in now:
		keys[k_v] = true
	for k_v: Variant in books:
		keys[k_v] = true
	for k_v: Variant in opening:
		keys[k_v] = true
	for k: String in keys:
		var cs: Dictionary = {}
		for src: Dictionary in [now.get(k, {}) as Dictionary, books.get(k, {}) as Dictionary, opening.get(k, {}) as Dictionary]:
			for c_v: Variant in src:
				cs[c_v] = true
		for c: String in cs:
			var b: Dictionary = (books.get(k, {}) as Dictionary).get(c, {"minted": 0, "burned": 0, "in": 0, "out": 0}) as Dictionary
			var want: int = int((opening.get(k, {}) as Dictionary).get(c, 0)) + int(b["minted"]) - int(b["burned"]) + int(b["in"]) - int(b["out"])
			var have: int = int((now.get(k, {}) as Dictionary).get(c, 0))
			if want != have:
				bad.append({"settlement": k, "currency": c, "want": want, "have": have})
	return bad


## SIM.moneyReport's shape: per currency its supply, accounts and flows; per settlement its books and total
func report(s: Variant = null, all_towns: bool = true) -> Dictionary:
	var out := {"currencies": {}, "towns": {}}
	for c: String in cur:
		var sup := 0
		var n := 0
		for id: String in order:
			var a: Dictionary = acc[id]
			if str(a["currency"]) != c or (not all_towns and a["settlement"] != s):
				continue
			sup += int(a["balance"])
			n += 1
		var f: Dictionary = flows.get(c, {"minted": {}, "burned": {}, "paid": {}}) as Dictionary
		out["currencies"][c] = {"name": cur[c]["name"], "talent": cur[c]["talent"], "supply": sup, "accounts": n,
			"minted": (f["minted"] as Dictionary).duplicate(), "burned": (f["burned"] as Dictionary).duplicate(), "paid": (f["paid"] as Dictionary).duplicate()}
	var now := totals()
	for k: String in books:
		if not all_towns and k != _key(s):
			continue
		out["towns"][k] = {}
		for c: String in books[k]:
			var r: Dictionary = (books[k][c] as Dictionary).duplicate()
			r["total"] = int((now.get(k, {}) as Dictionary).get(c, 0))
			out["towns"][k][c] = r
	return out


## every balance by id, and the settlements' totals with their books
func snap() -> Dictionary:
	var bal: Dictionary = {}
	for id: String in order:
		bal[id] = int((acc[id] as Dictionary)["balance"])
	return {"accounts": bal, "towns": report()["towns"]}


func to_dict() -> Dictionary:
	return {"cur": cur.duplicate(true), "acc": acc.duplicate(true), "order": order.duplicate(), "books": books.duplicate(true),
		"flows": flows.duplicate(true), "opening": opening.duplicate(true), "spread": spread}


func from_dict(d: Dictionary) -> void:
	cur = (d.get("cur", {}) as Dictionary).duplicate(true)
	acc = (d.get("acc", {}) as Dictionary).duplicate(true)
	order = (d.get("order", []) as Array).duplicate()
	books = (d.get("books", {}) as Dictionary).duplicate(true)
	flows = (d.get("flows", {}) as Dictionary).duplicate(true)
	opening = (d.get("opening", {}) as Dictionary).duplicate(true)
	spread = float(d.get("spread", 0.03))
