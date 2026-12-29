extends RefCounted
## A settlement's money rules beyond the accounts (krator/items/kmoney.gd holds those): the rules of
## core/simulation/77-sim-6-money.js's M1 and M2 (PLAN-MONEY.md), for a town whose goods sit in real stores and
## whose people are paid and buy at real tills (Skywatch; Xanadu next). Each is a pure function on plain data: the
## host keeps its own accounts and calls these for the numbers.
##
##   const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
##   KTownMoney.cost_prices(recipes, wage_hr, fallback)   -> {good: what a unit costs to make here}
##   KTownMoney.wage(hours, wage_hr)                      -> a day's wage for the hours worked
##   KTownMoney.scarcity(view, rel, cfg)                  -> {good: price over the usual}, from the governor's look
##   KTownMoney.markup_level(markup, owed, took, cfg)     -> the markup that brings the takings to the wages
##   KTownMoney.spend_budget(balance, keep, people, cfg)  -> what a household spends a day past its needs
##
## COST (M1). A unit made here costs the labour that made it (a worker-hour's wage over what an hour makes) plus its
## inputs at their own cost; a good made in several workshops costs their average; one not made here (imported) its
## `fallback` price. A workshop of several goods splits its hour's cost by the units it makes.
## WAGES (M1). Paid for the hours worked: a day off, a sick day or a day in the cells earns nothing.
## SCARCITY (M2). Each night a good's price over the usual moves toward (target / supply line) ^ k, clamped to
## [lo, hi], a `smooth`-th of the way: short of its cover it is dear, over it cheap.
## LEVEL (M2). The markup moves so what the households spend comes to what they are paid: by gain x (owed - took) /
## owed, at most `step` a day, never under 1.
## SPENDING (M1). A household with more than `reserve` days of keep put by spends `share` of the rest a day on what it
## does not need (treats, cloth, gear).
##
## The accounts' side (RECONCILE.md section 5 step 4, taken from Esper's es_sim_layer.gd; Battered Port, Erewhon, Skywatch,
## Longsong and Girder call it). Amounts are in the currency's major unit (a Talent, a rupee); KMoney keeps hundredths.
##   KTownMoney.open_account(km, spec, opening)            open an account and mint its opening balance
##   KTownMoney.balance(km, id) / pay(km, from, to, amount, why)   -> major units (pay: as much as `from` holds)
##   KTownMoney.mirror_off(km, pairs)                      -> M1's lines: [[account, the field the sim reads]] off by a cent
##   KTownMoney.day_close(km, tills, treasury, earners, cfg, pay)  the day's close: dues, then wages -> the wage
##   KTownMoney.ema_prices(hold, goods, ref, fac, hrs, cfg) the moving-average price, a factor a good
##   KTownMoney.shop_lines(goods, stock, unit, cfg)         a shop's prices, buy-backs, room and items for KTrade
##   KTownMoney.shop_open(km, prev, rec)                    the shop record, its ledger kept from the record before
##   KTownMoney.trade_coin(shop, good, n) / book_trade(book, kind, good, n)   the player's trade in the town's books
##
## THE DAY'S CLOSE. Each till holding more than its float (`float`) pays the rest to the treasury as dues; then every
## earner (an account a worker's wage goes to: a worker's house once a worker) is paid min(`cap`, what the treasury holds
## over its `reserve`, shared by the earners). So the town's coin goes round (households -> shops -> treasury -> wages)
## and never runs out on one side.
## THE MOVING-AVERAGE PRICE (Skywatch's rule). Each tick a good's usual holding `ref` moves toward what the town holds by
## hrs / `memory_h`; the price factor is sqrt(ref / held), the held floored at 8% of the usual (and half a kg), clamped to
## [lo, hi]: half the usual stock is about 1.4 times the price, double about 0.7. A good the town has hardly held (ref
## under 2) keeps its usual price.

const KMoney := preload("res://krator/items/kmoney.gd")
const KTrade := preload("res://krator/items/ktrade.gd")


# ---------------------------------------------------------------------------------------------------------- accounts
## spec: KMoney.account's {id, owner, kind, currency, settlement, owned_by, name}; opening in major units
static func open_account(km: RefCounted, spec: Dictionary, opening: float = 0.0) -> void:
	km.call("account", spec)
	km.call("mint", str(spec["id"]), int(round(opening * KMoney.MINOR)), "opening")


static func balance(km: RefCounted, id: String) -> float:
	return float(km.call("balance", id)) / float(KMoney.MINOR) if km != null else 0.0


## pay as much of `amount` as `from` holds (whole hundredths, rounded down) -> what was paid
static func pay(km: RefCounted, from: String, to: String, amount: float, why: String) -> float:
	var n := int(floor(amount * float(KMoney.MINOR) + 1e-6))
	if km == null or n <= 0 or from == to:
		return 0.0
	return float(km.call("pay", from, to, n, why)) / float(KMoney.MINOR)


## pairs: [[account id, the value of the field the sim reads for it]] -> a line for each off its balance by over a cent
static func mirror_off(km: RefCounted, pairs: Array) -> Array:
	var out: Array = []
	if km == null:
		return out
	for pr: Array in pairs:
		var b: float = balance(km, str(pr[0]))
		if absf(b - float(pr[1])) > 0.005:
			out.append("%s holds %.2f, its field %.2f" % [pr[0], b, float(pr[1])])
	return out


# ---------------------------------------------------------------------------------------------------- the day's close
## tills: [account ids]; earners: [account ids], one an earner (an account twice is paid twice). `payer(from, to, amount,
## why) -> paid` is the host's own pay (to keep its mirrors), else `pay`. cfg: {float (20), cap (2.5), reserve (60)}.
## -> the wage paid each earner, or -1 when there are none
static func day_close(km: RefCounted, tills: Array, treasury: String, earners: Array, cfg: Dictionary = {}, payer: Callable = Callable()) -> float:
	var keep: float = float(cfg.get("float", 20.0))
	for t_v: Variant in tills:
		var t: String = str(t_v)
		if t != "" and balance(km, t) > keep:
			_pay_by(km, payer, t, treasury, balance(km, t) - keep, "dues")
	if earners.is_empty():
		return -1.0
	var wage_each: float = minf(float(cfg.get("cap", 2.5)), maxf(0.0, balance(km, treasury) - float(cfg.get("reserve", 60.0))) / float(earners.size()))
	for e_v: Variant in earners:
		_pay_by(km, payer, treasury, str(e_v), wage_each, "wages")
	return wage_each


static func _pay_by(km: RefCounted, payer: Callable, from: String, to: String, amount: float, why: String) -> float:
	if payer.is_valid():
		return float(payer.call(from, to, amount, why))
	return pay(km, from, to, amount, why)


# ------------------------------------------------------------------------------------------- the moving-average price
## hold: {good: what the town holds}; ref, fac: the usual holdings and the factors, moved in place.
## cfg: {memory_h (48), lo (0.6), hi (2.2)}
static func ema_prices(hold: Dictionary, goods: Array, ref: Dictionary, fac: Dictionary, hrs: float, cfg: Dictionary = {}) -> void:
	var k: float = clampf(hrs / float(cfg.get("memory_h", 48.0)), 0.0, 1.0)
	var lo: float = float(cfg.get("lo", 0.6))
	var hi: float = float(cfg.get("hi", 2.2))
	for g_v: Variant in goods:
		var g: String = str(g_v)
		var h: float = float(hold.get(g, 0.0))
		if not ref.has(g):
			ref[g] = h
			fac[g] = 1.0
			continue
		var r: float = float(ref[g]) + (h - float(ref[g])) * k
		ref[g] = r
		fac[g] = clampf(sqrt(r / maxf(h, maxf(0.08 * r, 0.5))), lo, hi) if r >= 2.0 else 1.0


# -------------------------------------------------------------------------------------------------------- the shop
## a shop's lines for KTrade: `unit(good) -> its price in major units` (under 0: not sold here). cfg:
##   markup (1.0)            the shop's price over the unit price
##   buys ({good: share})    what the shop buys back, at a share of its price; buy_all: a share for every good it sells
##   listed ("stock")        "stock": a good the shop holds a unit of (or buys back); "all": every good it prices
##   room (Callable good -> units of room), item (Callable good -> the inventory item; else the good)
##   min_each (1), buy_min (1)   the least price and buy-back in hundredths
## -> {prices, buys, room, items}, prices and buy-backs in hundredths a unit
static func shop_lines(goods: Array, stock: Dictionary, unit: Callable, cfg: Dictionary = {}) -> Dictionary:
	var markup: float = float(cfg.get("markup", 1.0))
	var buys_of: Dictionary = cfg.get("buys", {})
	var buy_all: float = float(cfg.get("buy_all", -1.0))
	var all_listed: bool = str(cfg.get("listed", "stock")) == "all"
	var room_of: Callable = cfg.get("room", Callable())
	var item_of: Callable = cfg.get("item", Callable())
	var min_each: int = int(cfg.get("min_each", 1))
	var buy_min: int = int(cfg.get("buy_min", 1))
	var prices := {}
	var buys := {}
	var room := {}
	var items := {}
	for g_v: Variant in goods:
		var g: String = str(g_v)
		var u: float = float(unit.call(g))
		if u < 0.0:
			continue
		var share: float = buy_all if buy_all >= 0.0 else float(buys_of.get(g, -1.0))
		if not (all_listed or float(stock.get(g, 0.0)) >= 1.0 or share >= 0.0):
			continue
		var each := maxi(min_each, int(round(u * markup * KMoney.MINOR)))
		prices[g] = each
		if share >= 0.0:
			buys[g] = maxi(buy_min, int(float(each) * share))
			if room_of.is_valid():
				room[g] = floorf(float(room_of.call(g)))
		items[g] = str(item_of.call(g)) if item_of.is_valid() else g
	return {"prices": prices, "buys": buys, "room": room, "items": items}


## rec: the shop's {id, name, keeper, till, currency, stock, prices, buys, room, items}. Its ledger is opened the first
## time (KTrade.open_shop: the till and the stock as they stand) and kept from `prev` after, so the trades since add up
static func shop_open(km: RefCounted, prev: Dictionary, rec: Dictionary) -> Dictionary:
	if prev.has("ledger"):
		rec["ledger"] = prev["ledger"]
		rec["open"] = prev.get("open", null)
	elif km != null:
		KTrade.open_shop(km, rec)
	return rec


## what the player's trade of n units came to at the shop's price, in major units
static func trade_coin(shop: Dictionary, good: String, n: int) -> float:
	return float((shop.get("prices", {}) as Dictionary).get(good, 0)) * float(n) / float(KMoney.MINOR)


## the player's trade as the town's books see it: what was bought left the town's holdings, what was sold came in.
## book(column, good, amount)
static func book_trade(book: Callable, kind: String, good: String, n: int) -> void:
	if kind == "buy":
		book.call("exported", good, float(n))
	elif kind == "sell":
		book.call("imported", good, float(n))

## {id: {out: {good: units a worker-hour}, in: {good: units a worker-hour}}}, a worker-hour's wage, fallback(good)
static func cost_prices(recipes: Dictionary, wage_hr: float, fallback: Callable) -> Dictionary:
	var makes: Dictionary = {}
	for id: Variant in recipes:
		for g: Variant in (recipes[id].get("out", {}) as Dictionary):
			if not makes.has(g):
				makes[g] = []
			(makes[g] as Array).append(id)
	var memo: Dictionary = {}
	var busy: Dictionary = {}
	var out: Dictionary = {}
	for g: Variant in makes:
		out[g] = _cost(g, recipes, makes, wage_hr, fallback, memo, busy)
	return out


static func _cost(g: Variant, recipes: Dictionary, makes: Dictionary, wage_hr: float, fallback: Callable, memo: Dictionary, busy: Dictionary) -> float:
	if memo.has(g):
		return float(memo[g])
	if not makes.has(g):
		return float(fallback.call(g)) if fallback.is_valid() else 0.0
	if busy.has(g):
		return 0.0
	busy[g] = true
	var tot: float = 0.0
	var n: int = 0
	for id: Variant in makes[g]:
		var r: Dictionary = recipes[id]
		var outs: Dictionary = r.get("out", {})
		var units: float = 0.0
		for o: Variant in outs:
			units += float(outs[o])
		if not (units > 0.0):
			continue
		var hour: float = wage_hr
		var ins: Dictionary = r.get("in", {})
		for i: Variant in ins:
			hour += float(ins[i]) * _cost(i, recipes, makes, wage_hr, fallback, memo, busy)
		tot += hour / units
		n += 1
	busy.erase(g)
	var c: float = tot / float(n) if n > 0 else (float(fallback.call(g)) if fallback.is_valid() else 0.0)
	memo[g] = c
	return c


static func wage(hours: float, wage_hr: float) -> float:
	return maxf(0.0, hours) * wage_hr


## `view`: the governor's {good: {pos, target}}; `rel`: the prices over the usual, moved in place and returned.
## cfg: {k (0.5), lo (0.7), hi (1.6), smooth (3)}
static func scarcity(view: Dictionary, rel: Dictionary, cfg: Dictionary = {}) -> Dictionary:
	var k: float = float(cfg.get("k", 0.5))
	var lo: float = float(cfg.get("lo", 0.7))
	var hi: float = float(cfg.get("hi", 1.6))
	var sm: float = maxf(1.0, float(cfg.get("smooth", 3.0)))
	for g: Variant in view:
		var v: Dictionary = view[g]
		if not (float(v.get("target", 0.0)) > 0.0):
			continue
		var want: float = clampf(pow(float(v["target"]) / maxf(float(v.get("pos", 0.0)), 1e-6), k), lo, hi)
		var cur: float = float(rel.get(g, 1.0))
		rel[g] = cur + (want - cur) / sm
	return rel


## cfg: {gain (0.5), step (0.05)}
static func markup_level(markup: float, owed: float, took: float, cfg: Dictionary = {}) -> float:
	if not (owed > 0.0):
		return markup
	var st: float = float(cfg.get("step", 0.05))
	var f: float = 1.0 + clampf(float(cfg.get("gain", 0.5)) * (owed - took) / owed, -st, st)
	return maxf(1.0, markup * f)


## `keep`: a person's keep a day; cfg: {reserve (days, 5), share (of the rest, 0.1)}
static func spend_budget(balance: float, keep: float, people: int, cfg: Dictionary = {}) -> float:
	if not (keep > 0.0) or people <= 0:
		return 0.0
	var over: float = balance - float(cfg.get("reserve", 5.0)) * keep * float(people)
	return maxf(0.0, over * float(cfg.get("share", 0.1)))
