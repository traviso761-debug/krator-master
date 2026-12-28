extends SceneTree
## The town sim modules (krator/sim/town/): the day books and the running ledger, the stores, the production governor,
## spoilage and keeping, the walk graph and the places.
##   godot --headless --path godot --script res://tests/sim/ktown_test.gd

const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
const KTownCaravan := preload("res://krator/sim/town/ktown_caravan.gd")
const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")
const KSeats := preload("res://krator/kseats.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KMover := preload("res://krator/kmover.gd")
const KMoney := preload("res://krator/items/kmoney.gd")
const KTrade := preload("res://krator/items/ktrade.gd")
const KTownCarry := preload("res://krator/sim/town/ktown_carry.gd")
const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")
const KTownTask := preload("res://krator/sim/town/ktown_task.gd")

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	_books()
	_govern()
	_spoil()
	_money()
	_money_accounts()
	_rota()
	_abstract()
	_trade()
	_facing()
	_standing()
	_at_work()
	_beside_the_road()
	_beside_the_camp()
	_store()
	_ledger()
	_mover()
	_carry()
	_order_book()
	_carriers()
	_meals()
	_meal_policy()
	_task_chain()
	_rulings()
	_work()
	_pressure()
	_walk()
	_places()
	_company()
	_step7c()
	print("ktown: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _books() -> void:
	var b := KTownBooks.new(3)
	var led := {"used": {"bread": 0.0}}
	b.observe(0.0, led)
	ok("books: the first look books nothing", is_zero_approx(float(b.total["used"].get("bread", 0.0))))
	for h: int in range(1, 24 * 4 + 1):
		led["used"]["bread"] = float(led["used"]["bread"]) + 2.0
		b.observe(h * 60.0, led)
	var r: Dictionary = b.rate("bread", 4 * 1440.0, ["used"])
	ok("books: a steady 48 a day reads 48 a day", absf(float(r["used"]) - 48.0) < 1e-6, str(r))
	b.rebase({"used": {"bread": 0.0}})
	led["used"]["bread"] = 5.0
	b.observe(4 * 1440.0 + 60.0, led)
	ok("books: a reset ledger books on from its new start", absf(float(b.total["used"]["bread"]) - (192.0 + 5.0)) < 1e-6, str(b.total["used"]))
	var r1: Dictionary = KTownBooks.new().rate("x", 30.0, ["used"])
	ok("books: no history reads 0", float(r1["used"]) == 0.0)


## a bakery with a town that eats 40 bread a day, made at up to 60 a day at full rate; its stock settles near cover
func _govern() -> void:
	var b := KTownBooks.new(3)
	var g := KTownGovern.new({"cover": 3.0, "ti": 1.5, "alpha": 0.3, "min": 0.3, "max": 1.5})
	var stock := 0.0
	var k := 1.0
	var made := 0.0
	var used := 0.0
	var short := 0.0
	var rec := {"bakery": {"out": ["bread"]}}
	var ks: Array = []
	for h: int in range(24 * 20):
		var m: float = h * 60.0
		var mk: float = 60.0 / 24.0 * k
		stock += mk
		made += mk
		var eat: float = 40.0 / 24.0
		var got: float = minf(eat, stock)
		stock -= got
		used += got
		short += eat - got
		b.observe(m + 60.0, {"made": {"bread": made}, "used": {"bread": used}, "short": {"bread": short}})
		var res: Dictionary = g.look(m + 60.0, b, rec, {}, func(_x: Variant) -> float: return stock)
		k = float(res["bakery"])
		ks.append(k)
	ok("govern: the first day runs at the full rate", float(ks[10]) == 1.0, str(ks[10]))
	ok("govern: the stock settles near three days' cover (120)", stock > 80.0 and stock < 170.0, "stock %.1f" % stock)
	ok("govern: and the rate near use over full (0.67)", absf(k - 40.0 / 60.0) < 0.15, "k %.3f" % k)
	ok("govern: it keeps within [min, max]", ks.all(func(x: Variant) -> bool: return float(x) >= 0.3 - 1e-9 and float(x) <= 1.5 + 1e-9))
	# no use at all: down to its floor, but not below a shelf stock asked for
	var b2 := KTownBooks.new(3)
	var g2 := KTownGovern.new({"least": {"almanacs": 40.0}})
	var res2: Dictionary = {}
	for d: int in range(3):
		b2.observe(d * 1440.0 + 1440.0, {"made": {"almanacs": 0.0}})
		res2 = g2.look(d * 1440.0 + 1440.0, b2, {"press": {"out": ["almanacs"]}}, {}, func(_x: Variant) -> float: return 0.0)
	ok("govern: a shelf stock not held is made (max)", float(res2["press"]) == 1.5, str(res2))
	res2 = g2.look(4 * 1440.0, b2, {"press": {"out": ["almanacs"]}}, {}, func(_x: Variant) -> float: return 60.0)
	ok("govern: a shelf stock held, its floor", float(res2["press"]) == 0.3, str(res2))
	# a policy max stops its makers
	var res3: Dictionary = g2.look(5 * 1440.0, b2, {"press": {"out": ["almanacs"]}}, {}, func(_x: Variant) -> float: return 90.0, {"almanacs": {"max": 80.0}})
	ok("govern: at a stockpile's max its makers stop", float(res3["press"]) == 0.0, str(res3))


func _spoil() -> void:
	var a := {"flatbread": 100.0, "salt": 10.0}
	var c := {"flatbread": 3.0}
	var rot: Dictionary = KTownSpoil.night([a, c], {"flatbread": 0.06, "salt": 0.0}, {"whole": false})
	ok("spoil: a share of each store rots", absf(float(rot["flatbread"]) - 6.18) < 1e-9 and absf(float(a["flatbread"]) - 94.0) < 1e-9, str(rot))
	ok("spoil: salt never", not rot.has("salt") and float(a["salt"]) == 10.0)
	var w := {"fish": 50.0}
	var rot_w: Dictionary = KTownSpoil.night([w, {"fish": 10.0}], {"fish": 0.04})
	ok("spoil: whole units only rot whole", float(rot_w["fish"]) == 2.0, str(rot_w))
	var salt := [20.0]
	var draw := func(_by: Variant, n: float) -> float:
		var got: float = minf(n, salt[0])
		salt[0] -= got
		return got
	var f := {"fish": 100.0}
	var rot_k: Dictionary = KTownSpoil.night([f], {"fish": 0.04}, {"keep": {"by": "salt", "goods": ["fish"], "share": 0.75, "per": 4.0},
		"draw": draw, "stock_of": func(_by: Variant) -> float: return salt[0]})
	ok("keep: three quarters of the rot is salted, a salt to four", float(rot_k["fish"]) == 1.0 and float(rot_k["kept"]["fish"]) == 3.0 and float(rot_k["kept"]["salt"]) == 1.0, str(rot_k))
	ok("seasoned: the stores hold it", KTownSpoil.seasoned([{"salt": 1.0}], "salt") and not KTownSpoil.seasoned([{}], "salt"))


func _money() -> void:
	# a mill: an hour makes 2 flour from 1 grain (imported at 1.0); a bakery: an hour makes 4 bread from 2 flour
	var rc := {"mill": {"out": {"flour": 2.0}, "in": {"grain": 1.0}}, "bakery": {"out": {"bread": 4.0}, "in": {"flour": 2.0}}}
	var c: Dictionary = KTownMoney.cost_prices(rc, 0.5, func(_g: Variant) -> float: return 1.0)
	ok("cost: flour is (wage + a grain) over two", absf(float(c["flour"]) - 0.75) < 1e-9, str(c))
	ok("cost: bread is (wage + two flour) over four", absf(float(c["bread"]) - 0.5) < 1e-9, str(c))
	ok("wage: by the hour", KTownMoney.wage(9.0, 0.5) == 4.5 and KTownMoney.wage(-1.0, 0.5) == 0.0)
	var rel: Dictionary = KTownMoney.scarcity({"bread": {"pos": 25.0, "target": 100.0}, "salt": {"pos": 400.0, "target": 100.0}}, {}, {"smooth": 1.0})
	ok("scarcity: short of cover is dear, over it cheap", is_equal_approx(float(rel["bread"]), 1.6) and is_equal_approx(float(rel["salt"]), 0.7), str(rel))
	ok("level: takings short of wages raise the markup, at most a step", is_equal_approx(KTownMoney.markup_level(1.2, 100.0, 50.0), 1.26))
	ok("level: never under 1", KTownMoney.markup_level(1.0, 100.0, 300.0) == 1.0)
	ok("spend: past its reserve a household spends a share", is_equal_approx(KTownMoney.spend_budget(30.0, 1.0, 4, {"reserve": 5.0, "share": 0.1}), 1.0) and KTownMoney.spend_budget(10.0, 1.0, 4) == 0.0)



## the accounts' side of ktown_money (RECONCILE.md step 4): opening, paying, the mirrors, the day's close, the moving-average
## price, the shop record and the player's trade
func _money_accounts() -> void:
	var km: RefCounted = KMoney.new({"talent": {"name": "Izani Talent", "talent": 1.0}})
	var acct := func(id: String, kind: String, opening: float) -> void:
		KTownMoney.open_account(km, {"id": id, "owner": id, "kind": kind, "currency": "talent", "settlement": "t", "name": id}, opening)
	acct.call("treasury", "treasury", 100.0)
	acct.call("till:a", "workplace", 35.5)
	acct.call("till:b", "workplace", 5.0)
	acct.call("hh:1", "household", 0.0)
	acct.call("hh:2", "household", 0.0)
	km.call("open_books")
	ok("open: the opening balance is minted", KTownMoney.balance(km, "treasury") == 100.0 and KTownMoney.balance(km, "till:a") == 35.5)
	ok("pay: as much as the payer holds, in whole hundredths", is_equal_approx(KTownMoney.pay(km, "till:b", "hh:1", 7.256, "x"), 5.0)
		and KTownMoney.balance(km, "till:b") == 0.0)
	ok("pay: nothing to oneself or of nothing", KTownMoney.pay(km, "hh:1", "hh:1", 1.0, "x") == 0.0 and KTownMoney.pay(km, "hh:1", "hh:2", 0.001, "x") == 0.0)
	KTownMoney.pay(km, "hh:1", "till:b", 5.0, "back")
	# the day's close: till a pays 15.5 over its float of 20; the treasury then holds 115.5, 55.5 over its reserve of 60,
	# so three earners (hh:1 twice) would get 18.5 each, capped at 2.5
	var w: float = KTownMoney.day_close(km, ["till:a", "till:b", ""], "treasury", ["hh:1", "hh:2", "hh:1"], {"float": 20.0, "cap": 2.5, "reserve": 60.0})
	ok("close: the tills' takings past their float to the treasury", KTownMoney.balance(km, "till:a") == 20.0 and KTownMoney.balance(km, "till:b") == 5.0)
	ok("close: the wage capped, an earner listed twice paid twice", w == 2.5 and KTownMoney.balance(km, "hh:1") == 5.0
		and KTownMoney.balance(km, "hh:2") == 2.5 and is_equal_approx(KTownMoney.balance(km, "treasury"), 108.0))
	var w2: float = KTownMoney.day_close(km, [], "treasury", ["hh:2"], {"cap": 100.0, "reserve": 100.0})
	ok("close: the wage is what the treasury holds over its reserve", is_equal_approx(w2, 8.0) and is_equal_approx(KTownMoney.balance(km, "treasury"), 100.0))
	ok("close: no earners, no wage", KTownMoney.day_close(km, [], "treasury", []) == -1.0)
	var paid_by := []
	var payer := func(f: String, t: String, a: float, why: String) -> float:
		paid_by.append(why)
		return KTownMoney.pay(km, f, t, a, why)
	KTownMoney.day_close(km, ["till:a"], "treasury", ["hh:2"], {"float": 10.0, "reserve": 0.0}, payer)
	ok("close: the host's own pay is used when given (its mirrors)", paid_by == ["dues", "wages"], str(paid_by))
	ok("books: every payment closes", (km.call("check") as Array).is_empty(), str(km.call("check")))
	ok("mirror: a field off its account is named", KTownMoney.mirror_off(km, [["till:a", 10.0], ["hh:2", 0.0]]).size() == 1
		and KTownMoney.mirror_off(km, [["till:a", 10.004]]).is_empty())
	# the moving-average price: the first tick sets the usual; half the usual is dearer, a hardly-held good keeps its price
	var ref := {}
	var fac := {}
	KTownMoney.ema_prices({"grain": 100.0, "salt": 1.0}, ["grain", "salt"], ref, fac, 1.0)
	ok("ema: the first look is the usual", float(ref["grain"]) == 100.0 and float(fac["grain"]) == 1.0)
	KTownMoney.ema_prices({"grain": 50.0, "salt": 1.0}, ["grain", "salt"], ref, fac, 48.0, {"memory_h": 48.0})
	ok("ema: a full memory moves the usual to the stock", float(ref["grain"]) == 50.0 and float(fac["grain"]) == 1.0)
	KTownMoney.ema_prices({"grain": 25.0, "salt": 1.0}, ["grain", "salt"], ref, fac, 12.0, {"memory_h": 48.0})
	ok("ema: short of its usual a good is dear", is_equal_approx(float(ref["grain"]), 43.75) and is_equal_approx(float(fac["grain"]), sqrt(43.75 / 25.0))
		and float(fac["salt"]) == 1.0, str(fac))
	KTownMoney.ema_prices({"grain": 0.0}, ["grain"], ref, fac, 0.0, {"lo": 0.6, "hi": 2.2})
	ok("ema: clamped", float(fac["grain"]) == 2.2)
	# the shop: listed by stock or buy-back; the price by the markup in hundredths; room for what it buys back
	var unit := func(g: String) -> float: return {"bread": 0.5, "salt": 1.0, "wool": 2.0}.get(g, -1.0)
	var room := func(_g: String) -> float: return 12.7
	var ln: Dictionary = KTownMoney.shop_lines(["bread", "salt", "wool", "gold"], {"bread": 3.0, "salt": 0.5, "gold": 9.0}, unit,
		{"markup": 1.2, "buys": {"wool": 0.5}, "room": room})
	ok("shop: a good held or bought back is listed, one unpriced is not", (ln["prices"] as Dictionary).keys() == ["bread", "wool"], str(ln["prices"]))
	ok("shop: price in hundredths by the markup, buy-back at its share", int(ln["prices"]["bread"]) == 60 and int(ln["buys"]["wool"]) == 120
		and float(ln["room"]["wool"]) == 12.0 and str(ln["items"]["bread"]) == "bread")
	var ln2: Dictionary = KTownMoney.shop_lines(["bread", "salt"], {}, unit, {"listed": "all", "buy_all": 0.5, "buy_min": 0})
	ok("shop: every priced good listed and bought back when asked", (ln2["prices"] as Dictionary).size() == 2 and int(ln2["buys"]["salt"]) == 50)
	var rec := {"id": "m", "till": "till:a", "currency": "talent", "stock": {"bread": 3.0}, "prices": ln["prices"], "buys": {}, "items": {}}
	var shop: Dictionary = KTownMoney.shop_open(km, {}, rec)
	var r: Dictionary = KTrade.buy(km, shop, null, "hh:1", "bread", 2)
	var again: Dictionary = KTownMoney.shop_open(km, shop, {"id": "m", "till": "till:a", "currency": "talent", "stock": shop["stock"], "prices": ln["prices"]})
	ok("shop: the ledger is kept from the record before, so the trades since add up", bool(r["ok"]) and (again["ledger"] as Array).size() == 1
		and bool(KTrade.ledger(km, again)["ok"]), str(KTrade.ledger(km, again)))
	ok("trade: the coin at the shop's price", is_equal_approx(KTownMoney.trade_coin(shop, "bread", 2), 1.2))
	var booked := {}
	var book := func(col: String, g: String, q: float) -> void: booked[col + ":" + g] = q
	KTownMoney.book_trade(book, "buy", "bread", 2)
	KTownMoney.book_trade(book, "sell", "wool", 3)
	ok("trade: a purchase leaves the town's books, a sale comes in", booked == {"exported:bread": 2.0, "imported:wool": 3.0}, str(booked))


func _rota() -> void:
	ok("rota: the early shift", KTownRota.on_shift("early", 9.5) and not KTownRota.on_shift("early", 15.0))
	ok("rota: the night shift wraps midnight", KTownRota.on_shift("night", 23.0) and KTownRota.on_shift("night", 2.0) and not KTownRota.on_shift("night", 12.0))
	ok("rota: night workers sleep by day", KTownRota.asleep("night", 11.0) and not KTownRota.asleep("night", 23.0) and KTownRota.asleep("day", 23.0))
	var offs: Dictionary = {}
	for i: int in range(14):
		offs[KTownRota.rest_day(i)] = true
	ok("rota: days off spread through the week", offs.size() == 7)
	var s: Array = KTownRota.sched([[0, "SLEEP"], [6, "WORK"], [18, "EAT"], [22, "SLEEP"]])
	ok("sched: spans to 24 hours", s.size() == 24 and s[5] == "SLEEP" and s[6] == "WORK" and s[17] == "WORK" and s[20] == "EAT" and s[23] == "SLEEP", str(s))
	var work: Array = KTownRota.sched([[0, "SLEEP"], [7, "WORK"], [17, "SLEEP"]])
	var off: Array = KTownRota.sched([[0, "SLEEP"], [9, "RELAX"], [21, "SLEEP"]])
	var role := {"scheds": {"work": work, "off": off}, "week": ["work", "work", "work", "work", "work", "work", "work"], "sched": work}
	ok("sched_of: a worker's day off is its off schedule", KTownRota.sched_of({"off": 2}, role, 2 * 1440.0) == off and KTownRota.sched_of({"off": 2}, role, 3 * 1440.0) == work)
	ok("act_at: the hour's activity", KTownRota.act_at(work, 8 * 60.0) == "WORK")


func _abstract() -> void:
	var KTownAbstract := load("res://krator/sim/town/ktown_abstract.gd")
	var spec := {"id": "t", "people": 100, "goods": {"rice": {"kg": 10.0, "m3": 0.01}, "flour": {"kg": 10.0, "m3": 0.01}},
		"store": {"cap_kg": 5000.0, "cap_m3": 100.0}, "use": {"rice": 0.5},
		"trades": {"farm": {"workers": 10, "shift": "day", "out": {"rice": 1.0}}}, "stock": {"rice": 100.0}}
	var t = KTownAbstract.new(spec)
	ok("abstract: room is the stores' mass left", is_equal_approx(t.room("rice"), 400.0), str(t.room("rice")))
	ok("abstract: a carrier lands no more than there is room for", is_equal_approx(t.land("flour", 1000.0, 0.0), 400.0) and t.room("rice") == 0.0)
	ok("abstract: a carrier draws no more than there is", is_equal_approx(t.draw("flour", 1000.0, 0.0), 400.0))
	for h: int in range(24 * 10):
		t.hour(h * 60.0 + 60.0)
		if (h + 1) % 24 == 0:
			t.night((h + 1) * 60.0)
	var r: Dictionary = t.report()
	ok("abstract: its stores stay within their mass", float(r["held_kg"]) <= 5000.0 + 1e-6, str(r["held_kg"]))
	ok("abstract: the governed farm feeds the town (50 a day) near its cover", float(r["stock"]["rice"]) > 60.0 and float(r["stock"]["rice"]) < 300.0, str(r["stock"]))
	ok("abstract: nothing overflowed by its own work", (r["overflow"] as Dictionary).is_empty() or not (r["overflow"] as Dictionary).has("rice"), str(r["overflow"]))


func _trade() -> void:
	var KTownAbstract := load("res://krator/sim/town/ktown_abstract.gd")
	var KTownTrade := load("res://krator/sim/town/ktown_trade.gd")
	var gd := {"rice": {"kg": 10.0, "m3": 0.01}, "salt": {"kg": 10.0, "m3": 0.01}}
	var farm = KTownAbstract.new({"id": "farm", "people": 50, "goods": gd, "store": {"cap_kg": 20000.0}, "use": {"rice": 0.5},
		"trades": {"f": {"workers": 30, "shift": "day", "out": {"rice": 1.0}}}, "stock": {"rice": 200.0, "salt": 0.0}})
	var city = KTownAbstract.new({"id": "city", "people": 100, "goods": gd, "store": {"cap_kg": 20000.0}, "use": {"rice": 0.5},
		"trades": {}, "stock": {"rice": 50.0}})
	var rt = KTownTrade.new({"a": farm, "b": city, "goods": ["rice"], "cap_kg": 1000.0, "cap_m3": 10.0, "days": 1.0, "keep": 2.0})
	var short0: float = 0.0
	for h: int in range(24 * 12):
		var m: float = h * 60.0 + 60.0
		farm.hour(m)
		city.hour(m)
		rt.hour(m)
		var held_kg: float = 0.0
		for g: Variant in rt.hold:
			held_kg += float(rt.hold[g]) * 10.0
		if held_kg > 1000.0 + 1e-6:
			ok("trade: the carrier never over its mass", false, str(held_kg))
			return
	var r: Dictionary = city.books.rate("rice", 12 * 1440.0, ["short", "used"])
	ok("trade: the carrier made trips", rt.trips >= 5, str(rt.trips))
	ok("trade: the city is fed from the farm", float(rt.carried.get("rice", 0.0)) > 300.0, str(rt.carried))
	ok("trade: the city's shortfall is small", float(r["short"]) < 0.25 * (float(r["used"]) + float(r["short"])), str(r))


## the way from a spot to a point, and how far a heading is off it
func _off(heading: float, spot: Vector2, to: Vector2) -> float:
	return absf(angle_difference(heading, atan2(to.x - spot.x, to.y - spot.y)))


func _facing() -> void:
	var f := KTownFacing.new({"pens": [[2.0, 0.0], [-3.0, 4.0, 3.0, 4.0]], "field": 0.0, "paddy": PI * 0.5, "well": [[0.0, 0.0]]})
	# a lot at (100, 50) that looks down +x: its front's u runs down -z, its v out down +x
	var lot := {"x": 100.0, "z": 50.0, "ry": PI * 0.5}
	var pens := {"id": "a", "kind": "pens", "key": "", "centre": Vector2(100, 50), "lot": lot}
	ok("facing: a thing at a point, in the lot's own frame", _off(f.at(pens, Vector2(100, 45), 7, "WORK"), Vector2(100, 45), Vector2(100, 48)) < 1e-4)
	ok("facing: a thing along a line, at its nearest point", _off(f.at(pens, Vector2(108, 52), 7, "WORK"), Vector2(108, 52), Vector2(104, 52)) < 1e-4)
	ok("facing: a thing underfoot is passed over for the next", _off(f.at(pens, Vector2(100, 48.2), 7, "WORK"), Vector2(100, 48.2), Vector2(104, 48.2)) < 1e-4)
	var sacks := {"id": "b", "kind": "market", "centre": Vector2(0, 0), "containers": [{"x": 5.0, "z": 1.0}, {"x": -9.0, "z": 0.0}]}
	ok("facing: what is laid there", _off(f.at(sacks, Vector2(2, 1), 7, "WORK"), Vector2(2, 1), Vector2(5, 1)) < 1e-4)
	var bare := {"id": "c", "kind": "square", "centre": Vector2(10, 10)}
	ok("facing: with nothing there, the middle", _off(f.at(bare, Vector2(10, 4), 7, "PLAY"), Vector2(10, 4), Vector2(10, 10)) < 1e-4)
	ok("facing: in the very middle, any way", is_equal_approx(f.at(bare, Vector2(10, 10), 725, "PLAY"), deg_to_rad(5.0)))
	ok("facing: a place that knows only its door has its middle there", _off(f.at({"id": "d", "kind": "yard", "door": Vector2(20, 10)}, Vector2(10, 4), 7, "PLAY"), Vector2(10, 4), Vector2(20, 10)) < 1e-4)
	bare["look"] = Vector2(10, -90)
	ok("facing: the point a place names comes first", _off(f.at(bare, Vector2(10, 4), 7, "SALLY"), Vector2(10, 4), Vector2(10, -90)) < 1e-4)
	bare["look"] = Vector2(90, 4)
	ok("facing: ... and may be named anew", _off(f.at(bare, Vector2(10, 4), 7, "SALLY"), Vector2(10, 4), Vector2(90, 4)) < 1e-4)
	ok("facing: ... and who stands on that very point looks the way the others do", _off(f.at(bare, Vector2(90, 4), 7, "SALLY"), Vector2(10, 10), Vector2(90, 4)) < 1e-4)
	for kind: String in ["field", "paddy"]:
		var field := {"id": kind, "kind": kind, "centre": Vector2(0, 0), "ry": 0.3}
		var rows: float = 0.3 + (PI * 0.5 if kind == "paddy" else 0.0)
		ok("facing: %s hands look along the rows, half of them each way" % kind, absf(angle_difference(f.at(field, Vector2(3, 3), 4, "WORK"), rows)) < 1e-4
			and absf(angle_difference(f.at(field, Vector2(3, 3), 5, "WORK"), rows + PI)) < 1e-4)
	ok("facing: ... and who only drinks there, to the middle", _off(f.at({"id": "g", "kind": "field", "centre": Vector2(0, 0), "ry": 0.3}, Vector2(3, 3), 4, "DRINK"),
		Vector2(3, 3), Vector2.ZERO) < 1e-4)
	ok("facing: the next leg of a path, past the corners it waits at", is_equal_approx(KTownFacing.leg([Vector2(1, 1), Vector2(1, 1), Vector2(4, 1)], 0, 9.0), PI * 0.5)
		and KTownFacing.leg([Vector2(1, 1), Vector2(1, 1)], 0, 9.0) == 9.0 and KTownFacing.leg([], 0, 9.0) == 9.0)

	# company: slot -> [place, spot, act], all with a heading of their own of 0.5; the headings they take
	var sq := {"id": "s", "kind": "square"}
	var take := func(people: Dictionary) -> Dictionary:
		var g := KTownFacing.new()
		var npcs: Array = range(9).map(func(_i: int) -> Dictionary: return {"yaw": 0.0})
		for slot: int in people:
			g.stand(slot, 0.5, people[slot][0], people[slot][1], people[slot][2])
		g.turn(npcs, people, 0.1)
		return npcs.reduce(func(out: Dictionary, e: Dictionary) -> Dictionary: out[out.size()] = float(e["yaw"]); return out, {})
	var two: Dictionary = take.call({0: [sq, Vector2(0, 0), "SOCIALIZE"], 1: [sq, Vector2(2, 0), "SOCIALIZE"]})
	ok("facing: two who talk look at each other", _off(two[0], Vector2(0, 0), Vector2(2, 0)) < 1e-4 and _off(two[1], Vector2(2, 0), Vector2(0, 0)) < 1e-4, str(two))
	var ring := {}
	for k in 5:
		ring[k] = [sq, Vector2.from_angle(TAU * k / 5.0) * 1.2, "RELAX"]
	var r: Dictionary = take.call(ring)
	ok("facing: five in a ring look into it", range(5).all(func(k: int) -> bool: return _off(r[k], ring[k][1], Vector2.ZERO) < 0.02), str(r))
	var row: Dictionary = take.call({0: [sq, Vector2(-2, 0), "SOCIALIZE"], 1: [sq, Vector2(0, 0), "SOCIALIZE"], 2: [sq, Vector2(1.5, 0), "SOCIALIZE"], 3: [sq, Vector2(0, 40), "SOCIALIZE"]})
	ok("facing: who has others on both sides looks to the nearer", _off(row[1], Vector2.ZERO, Vector2(1.5, 0)) < 1e-4, str(row))
	ok("facing: who is alone keeps to what they are at", is_equal_approx(row[3], 0.5), str(row))
	var mid: Dictionary = take.call({0: [sq, Vector2.ZERO, "PLAY"], 1: [sq, Vector2(2, 0), "PLAY"], 2: [sq, Vector2(-1.9, 0.9), "PLAY"], 3: [sq, Vector2(-1.9, -0.9), "PLAY"]})
	ok("facing: who is in the middle of others looks at the nearest, not out between two", _off(mid[0], Vector2.ZERO, Vector2(2, 0)) < 1e-4, str(mid))
	var work: Dictionary = take.call({0: [sq, Vector2(0, 0), "WORK"], 1: [sq, Vector2(2, 0), "SOCIALIZE"], 2: [{"id": "t", "kind": "square"}, Vector2(1, 1), "SOCIALIZE"]})
	ok("facing: who works does not turn to who talks, nor they to them, nor anybody to the next place", work.values().slice(0, 3).all(func(y: float) -> bool: return is_equal_approx(y, 0.5)), str(work))
	var market := {"id": "m", "kind": "market"}
	var sold: Dictionary = take.call({0: [market, Vector2(0, 0), "WORK"], 1: [market, Vector2(0, 3), "BUY"]})
	ok("facing: a seller looks to the buyer, and the buyer to the seller", _off(sold[0], Vector2.ZERO, Vector2(0, 3)) < 1e-4 and _off(sold[1], Vector2(0, 3), Vector2.ZERO) < 1e-4, str(sold))
	var stands: Dictionary = take.call({0: [market, Vector2(0, 0), "WORK"], 1: [market, Vector2(2, 0), "WORK"], 2: [market, Vector2(10, 0), "BUY"], 3: [market, Vector2(12, 0), "BUY"],
		4: [market, Vector2(20, 0), "WORK"], 5: [market, Vector2(22, 0), "DELIVER"], 6: [market, Vector2(30, 0), "WORK"], 7: [market, Vector2(32, 0), "SOCIALIZE"]})
	ok("facing: a seller beside another looks to the goods, and so do two buyers, and a porter and the seller by them", stands.values().slice(0, 6).all(func(y: float) -> bool: return is_equal_approx(y, 0.5)), str(stands))
	ok("facing: who stands talking at a market looks to the seller, and the seller to them", _off(stands[6], Vector2.ZERO, Vector2(2, 0)) < 1e-4 and _off(stands[7], Vector2(2, 0), Vector2.ZERO) < 1e-4, str(stands))
	var well := {"id": "w", "kind": "well"}
	var drink: Dictionary = take.call({0: [well, Vector2(0, 0), "DRINK"], 1: [well, Vector2(2, 0), "DRINK"], 2: [sq, Vector2(0, 0), "DRINK"], 3: [sq, Vector2(2, 0), "DRINK"]})
	ok("facing: who drinks at a well looks to it, elsewhere to who drinks with them", is_equal_approx(drink[0], 0.5) and _off(drink[2], Vector2.ZERO, Vector2(2, 0)) < 1e-4, str(drink))
	var knot := {}
	for k in 8:
		knot[k] = [sq, Vector2(3, 3), "WORK"]
	var kn: Array = (take.call(knot) as Dictionary).values().slice(0, 8)
	ok("facing: eight on one spot stand fanned out from it", range(8).all(func(k: int) -> bool: return range(k).all(func(j: int) -> bool:
		return absf(angle_difference(kn[k], kn[j])) > TAU / 9.0)), str(kn))

	# a body comes round, the short way, and stops; one just given to somebody else is that way at once
	var g := KTownFacing.new()
	var e := {"yaw": 3.0}
	var step := func(own: float, who: String, n: int) -> Array:
		var seen: Array = []
		for k in n:
			g.stand(0, own, {}, Vector2.ZERO, "")
			g.turn([e], {0: who}, 1.0 / 30.0)
			seen.append(float(e["yaw"]))
		return seen
	ok("facing: a body just given to somebody has their heading", step.call(1.0, "ann", 1) == [1.0], str(e))
	var went: Array = step.call(1.0 + PI * 0.9, "ann", 60)
	ok("facing: it comes round and does not jump", is_equal_approx(went[-1], 1.0 + PI * 0.9)
		and range(60).all(func(k: int) -> bool: return absf(went[k] - (went[k - 1] if k > 0 else 1.0)) < 0.6), str(went.slice(0, 4)))
	ok("facing: ... and is then still", went[-1] == went[-10], str(went.slice(-10)))
	e["yaw"] = 3.0
	went = step.call(-3.0, "ann", 5)
	ok("facing: it turns the short way", went.all(func(y: float) -> bool: return y > 2.99 or y < -2.99), str(went))
	e["talking"] = true
	e["yaw"] = 0.2
	ok("facing: while the player talks to them the crowd has them", step.call(2.0, "ann", 5) == [0.2, 0.2, 0.2, 0.2, 0.2], str(e))
	e["talking"] = false
	step.call(2.0, "ann", 60)
	ok("facing: ... and then they turn back to it", is_equal_approx(float(e["yaw"]), 2.0), str(e))
	# somebody comes up, and goes: the one who stood there looks round to them in a moment, and back
	var a := {"yaw": 0.0}
	var b := {"yaw": 0.0}
	for k in 90:
		g.stand(0, 0.5, sq, Vector2.ZERO, "RELAX")
		if k >= 20:
			g.stand(1, 0.5, sq, Vector2(-2, 0), "RELAX")
		g.turn([a, b], {0: "ann", 1: "bo"}, 1.0 / 30.0)
	ok("facing: one looks round to who comes up", _off(a["yaw"], Vector2.ZERO, Vector2(-2, 0)) < 0.01, str(a))
	for k in 90:
		g.stand(0, 0.5, sq, Vector2.ZERO, "RELAX")
		g.turn([a, b], {0: "ann"}, 1.0 / 30.0)
	ok("facing: ... and back when they have gone", is_equal_approx(float(a["yaw"]), 0.5), str(a))


## 60 people sent to the middle of a bench, on a floor that ends at a wall
func _standing() -> void:
	var at := Vector3(3.0, 0.0, -2.0)
	var floor_at := func(x: float, _z: float) -> float: return 0.0 if x < 5.0 else NAN
	var crowd := func() -> Array:
		var p := KTownStanding.new()
		p.block(at, 0.5, Vector3(4.0, 0.5, 0.6))
		return range(60).map(func(_i: int) -> Vector3: return p.stand(at, floor_at))
	var stood: Array = crowd.call()
	var gap := INF
	for i: int in stood.size():
		for j: int in i:
			gap = minf(gap, (stood[i] as Vector3).distance_to(stood[j]))
	ok("standing: no two on one spot", gap >= KTownStanding.APART, str(gap))
	ok("standing: nobody where there is no floor", stood.all(func(q: Vector3) -> bool: return q.x < 5.0))
	ok("standing: who asks first stands nearest", stood[0].distance_to(at) < 0.8 and stood[59].distance_to(at) > 3.0, "%s %s" % [stood[0], stood[59]])
	ok("standing: the same places every time", crowd.call() == stood)

	var p := KTownStanding.new()
	p.block(at, 0.5, Vector3(4.0, 0.5, 0.6))
	var along := Basis(Vector3.UP, 0.5) * Vector3(1.9, 0.0, 0.0)
	ok("standing: not in the bench, whichever way it is turned", not p.is_free(at) and not p.is_free(at + along) and not p.is_free(at - along)
		and p.is_free(at + along * Vector3(1.0, 0.0, -1.0)) and stood.all(p.is_free))
	ok("standing: on the roof over it", p.is_free(at + Vector3(0.0, 3.0, 0.0)))
	p.hold(Vector3.ZERO)
	ok("standing: not beside somebody, but a storey over him", not p.is_free(Vector3(0.8, 0.0, 0.0)) and p.is_free(Vector3(1.0, 0.0, 0.0)) and p.is_free(Vector3(0.0, 3.0, 0.0)))

	var seats := KSeats.new()
	seats.add_piece("br_common_bench", at, 0.5, Vector3(2.0, 0.45, 0.5))
	var named: Array[Dictionary] = [{"id": "elder", "duty_pos": at, "duty_yaw": 0.0}, {"id": "guard", "duty_pos": Vector3(9.0, 0.0, 9.0), "duty_yaw": 1.0}]
	var sat := p.hold_posts(named, seats)
	ok("standing: whose post is a bench sits on it, and only he", sat.keys() == ["elder"] and named[0]["duty_pos"] == sat["elder"]["pos"] and named[1]["duty_yaw"] == 1.0, str(sat))
	ok("standing: a post and the front of a seat are somebody's", not p.is_free(Vector3(9.0, 0.0, 9.0)) and seats.seats.size() > 1
		and seats.seats.all(func(s: Dictionary) -> bool: return not p.is_free(seats.stand_spot(s["id"]))))


## a level yard that ends at a wall: what krator/kfloor.gd answers in a town
class Yard:
	func at(x: float, _z: float, _y: float) -> float:
		return 0.0 if x < 5.0 else NAN

	func room(x: float, z: float, y: float) -> float:
		return at(x, z, y)

	func clear(_a: Vector3, _b: Vector3) -> bool:
		return true


## 60 people who work at one bench, a third of them in each shift, and 20 who meet round it at lunch; a mount is tied beside it. The refuge
## bell calls them all to the same bench, where one has his post
func _at_work() -> void:
	var at := Vector3(3.0, 0.0, -2.0)
	var mount := at + Vector3(-12.0, 0.0, 0.0)
	var yard := Yard.new()
	var p := KTownStanding.new()
	p.block(at, 0.0, Vector3(1.6, 0.9, 0.7))
	p.block_beasts([{"home_pos": mount, "home_yaw": 0.0, "mountable": true, "fixed_deck": false}] as Array[Dictionary])
	var post := at + Vector3(0.0, 0.0, 2.0)
	p.hold(post)
	var meet := range(20).map(func(_i: int) -> Vector3: return p.stand(at, yard.at.bind(0.0)))
	var team: Array[Dictionary] = []
	for i: int in 60:
		team.append({"shift": i % 3, "work_pos": at})
	p.give_work(team, yard)

	ok("work: everybody has a way to go to and fro", team.all(func(c: Dictionary) -> bool: return is_equal_approx(c["work_pos"].distance_to(c["work_pos_b"]), KTownStanding.PACE)))
	var gap := INF
	for i: int in team.size():
		for j: int in i:
			var near := Geometry3D.get_closest_points_between_segments(team[i]["work_pos"], team[i]["work_pos_b"], team[j]["work_pos"], team[j]["work_pos_b"])
			gap = minf(gap, near[0].distance_to(near[1]))
	ok("work: no two ways cross, or come near each other", gap > 0.6, str(gap))
	var past := func(c: Dictionary, q: Vector3) -> float: return Geometry3D.get_closest_point_to_segment(q, c["work_pos"], c["work_pos_b"]).distance_to(q)
	var over := team.filter(func(c: Dictionary) -> bool: return meet.any(func(q: Vector3) -> bool: return past.call(c, q) < 0.6))
	ok("work: over the places where the others meet only while they do not", not over.is_empty() and over.all(func(c: Dictionary) -> bool: return c["shift"] == 0), str(over))
	ok("work: not in the wall, in the bench or under the mount", team.all(func(c: Dictionary) -> bool: return maxf(c["work_pos"].x, c["work_pos_b"].x) < 5.0)
		and team.all(func(c: Dictionary) -> bool: return past.call(c, at) > 0.35 and past.call(c, mount) > 4.8))
	ok("work: who asks first is nearest to it, and faces it", team[0]["work_pos"].distance_to(at) < 1.5 and team[59]["work_pos"].distance_to(at) > 4.0
		and team.all(func(c: Dictionary) -> bool: return Vector3.BACK.rotated(Vector3.UP, c["yaw"]).dot(c["work_pos"] - c["work_pos_b"]) > 4.0),
		"%s %s" % [team[0], team[59]])
	var far := Vector3(60.0, 0.0, 0.0)
	ok("work: where there is no room he stays at his work", p.pace(far, yard) == ([far, far] as Array[Vector3]))

	var called := range(60).map(func(_i: int) -> Vector3: return p.stand(at, yard.at.bind(0.0), KTownStanding.BELL))
	gap = INF
	for i: int in called.size():
		gap = minf(gap, called[i].distance_to(post))
		for j: int in i:
			gap = minf(gap, called[i].distance_to(called[j]))
	ok("refuge: a place each, and none on a post, in the bench or under the mount", gap >= KTownStanding.APART
		and called.all(func(q: Vector3) -> bool: return q.distance_to(at) > 0.7 and q.distance_to(mount) > 4.8), str(gap))
	ok("refuge: over the places where they meet and work, which are empty then", called.any(func(q: Vector3) -> bool: return q in meet)
		and called.any(func(q: Vector3) -> bool: return team.any(func(c: Dictionary) -> bool: return past.call(c, q) < 0.3)))
	var quiet := KTownStanding.new()
	quiet.hold(Vector3.ZERO, KTownStanding.BELL)
	ok("refuge: a place there is nobody's while the bell is silent", quiet.is_free(Vector3.ZERO, KTownStanding.DAY | KTownStanding.MEET)
		and not quiet.is_free(Vector3.ZERO, KTownStanding.BELL) and not quiet.is_free(Vector3.ZERO))

	p.block_lifts([{"x": -40.0, "z": 0.0, "y0": 0.0, "y_top": 90.0}] as Array[Dictionary])
	ok("standing: not in a lift's shaft, whatever the storey", not p.is_free(Vector3(-43.0, 50.0, 3.0)) and not p.is_free(Vector3(-40.0, 90.0, 0.0)) and p.is_free(Vector3(-45.0, 50.0, 0.0)))
	var camp := Vector3(-80.0, 0.0, 40.0)
	p.block_camp(camp, 1.0, camp + Vector3(0.0, 0.0, -20.0))
	var beside := func(x: float, z: float) -> bool: return p.is_free(camp + Vector3(x, 0.0, z).rotated(Vector3.UP, 1.0))
	ok("standing: not in a band's two tents or its mount, but in front of them", not beside.call(0.0, 0.0) and not beside.call(5.5, 5.5) and not beside.call(-10.0, -1.2)
		and not p.is_free(camp + Vector3(3.0, 0.0, -23.0)) and beside.call(0.0, 6.6) and beside.call(6.6, 0.0))


## a road with a bend, over a hill, that caravans go along, and a porter's path that leads up a lift: 40 people meet and 20 work at the bend, where
## two benches stand, one in the road
func _beside_the_road() -> void:
	var hill := func(x: float, _z: float) -> float: return maxf(0.0, x - 10.0) * 0.5
	var caravan := {"poly": PackedVector2Array([Vector2(0.0, -30.0), Vector2.ZERO, Vector2(40.0, 0.0)]), "cum": PackedFloat32Array([0.0, 30.0, 70.0]), "len": 70.0,
		"units": [{}], "gap": 6.8, "ends": Vector2(10.0, 62.0), "head_s": 61.0, "dir": 1.0, "turn": 0.0}
	var porter := {"path": PackedVector3Array([Vector3(-20.0, 0.0, -10.0), Vector3(-20.0, 0.0, 10.0), Vector3(-20.0, 9.0, 10.0), Vector3(-20.0, 9.0, 30.0)])}
	var p := KTownStanding.new()
	p.block_routes([caravan] as Array[Dictionary], [porter, porter] as Array[Dictionary], hill)
	ok("routes: not in the road, but beside it", not p.is_free(Vector3(1.8, 0.0, -15.0)) and p.is_free(Vector3(1.9, 0.0, -15.0)) and not p.is_free(Vector3(8.0, 0.0, -1.8)))
	ok("routes: nor just beyond its bend, where the beasts swing out", not p.is_free(Vector3(0.0, 0.0, 1.9)) and p.is_free(Vector3(0.0, 0.0, 2.3)) and not p.is_free(Vector3(-1.9, 0.0, 0.0)))
	ok("routes: nor beside the road where they do at its ends", not p.is_free(Vector3(4.3, 0.0, -20.0)) and p.is_free(Vector3(4.4, 0.0, -20.0)))
	var round := [27.0, 28.5, 30.0, 31.5, 33.0].map(func(s: float) -> int: return roundi(rad_to_deg((KTownCaravan.at(caravan, s)["dir"] as Vector2).angle_to(Vector2.RIGHT))))
	ok("caravan: it swings through a bend over its own length, a little inside of it", round[0] == -90 and round[2] == -45 and round[4] == 0 and
		round[1] == -round[3] - 90 and round[1] < -60 and round[1] > -90 and (KTownCaravan.at(caravan, 30.0)["pos"] as Vector2).is_equal_approx(Vector2(1.5, -1.5)), str(round))
	var there := KTownCaravan.walk(caravan, 2.0, 0.6)
	var looks := []
	for k: int in 5:
		looks.append(roundi(rad_to_deg(KTownCaravan.yaw(caravan, Vector2.RIGHT))))
		if KTownCaravan.walk(caravan, 2.0, KTownCaravan.TURN_MIN / 4.0):
			there = false
	ok("caravan: at the end of its road it stands, turns half round slowly, and goes back", there and looks == [90, 62, 0, -62, -90] and
		is_equal_approx(caravan["head_s"], 62.0 - 2.0 * KTownCaravan.TURN_MIN / 4.0), "%s, at %.2f m" % [looks, caravan["head_s"]])
	ok("routes: up the hill, not under it or in the air over it", not p.is_free(Vector3(30.0, 10.0, 0.0)) and p.is_free(Vector3(30.0, 5.0, 0.0)) and p.is_free(Vector3(30.0, 18.0, 0.0)))
	ok("routes: a porter needs as much room as anybody", not p.is_free(Vector3(-20.8, 0.0, 0.0)) and p.is_free(Vector3(-21.0, 0.0, 0.0)))
	ok("routes: his path upstairs is in nobody's way downstairs", not p.is_free(Vector3(-20.0, 9.0, 20.0)) and p.is_free(Vector3(-20.0, 0.0, 20.0)))

	var seats := KSeats.new()
	seats.add_piece("br_common_bench", Vector3(2.0, 0.0, 0.5), 0.0, Vector3(2.0, 0.45, 0.5))
	seats.add_piece("br_common_bench", Vector3(-6.0, 0.0, 6.0), 0.0, Vector3(2.0, 0.45, 0.5))
	var named: Array[Dictionary] = [{"id": "elder", "duty_pos": Vector3(-6.0, 0.0, 6.0), "duty_yaw": 0.0}]
	var sat := p.hold_posts(named, seats)
	ok("routes: nobody sits on a bench in the road, but on the one beside it", seats.seats.size() == 3 and seats.seats.all(func(s: Dictionary) -> bool: return s["at"].x < -4.0)
		and seats.find("social", Vector3(2.0, 0.0, 0.5), "", 6.0) == "" and sat.has("elder"), str(seats.seats.size()))

	var yard := Yard.new()
	var meet := range(40).map(func(_i: int) -> Vector3: return p.stand(Vector3.ZERO, yard.at.bind(0.0)))
	var team: Array[Dictionary] = []
	for i: int in 20:
		team.append({"shift": i % 3, "work_pos": Vector3.ZERO})
	p.give_work(team, yard)
	var in_road := func(q: Vector3, room: float) -> bool: return range(281).any(func(i: int) -> bool:          # (in a beast somewhere on its way)
		var on := KTownCaravan.at(caravan, i / 4.0)
		var way: Vector2 = on["dir"]
		var off: Vector2 = Vector2(q.x, q.z) - on["pos"]
		return absf(off.dot(way)) < 3.7 + room and absf(off.cross(way)) < 1.5 + room)
	ok("routes: nobody who meets the others at the bend stands in the road", not meet.any(in_road.bind(0.3)), str(meet.filter(in_road.bind(0.3))))
	ok("routes: nor does anybody's way at work cross it", team.all(func(c: Dictionary) -> bool: return c["work_pos"] != c["work_pos_b"])
		and not team.any(func(c: Dictionary) -> bool: return range(21).any(func(i: int) -> bool: return in_road.call(c["work_pos"].lerp(c["work_pos_b"], i / 20.0), 0.0))))


## a flyer that is to stand to the right of its band's tents, where the yard ends at a wall: first with nothing there, then with a bench
func _beside_the_camp() -> void:
	var yard := Yard.new()
	var yaw := 0.4
	var camp := Vector3(-14.0, 0.0, 0.0)
	var near := camp + Vector3(10.8, 0.0, 0.0).rotated(Vector3.UP, yaw)
	var bench := near + Vector3(0.5, 0.0, 3.0)
	var p := KTownStanding.new()
	p.block_camp(camp, yaw, camp + Vector3(0.0, 0.0, -20.0))
	ok("perch: right there if nothing is in the way", p.perch(near, yaw, yard) == near, str(p.perch(near, yaw, yard) - near))
	p.block(bench, yaw, Vector3(1.6, 0.9, 0.7))
	var at := p.perch(near, yaw, yard)
	var half := KTownStanding.FLYER / 2.0
	var in_it := func(q: Vector3) -> bool:
		var r := (q - at).rotated(Vector3.UP, -yaw)
		return absf(r.x) < half.x - 0.1 and absf(r.z) < half.z - 0.1
	var corners := [Vector3(half.x, 0.0, half.z), Vector3(-half.x, 0.0, half.z), Vector3(half.x, 0.0, -half.z), Vector3(-half.x, 0.0, -half.z)].map(
		func(c: Vector3) -> Vector3: return at + c.rotated(Vector3.UP, yaw))
	ok("perch: not on the bench, and no farther from it than that takes", at != near and at.distance_to(near) < 3.0
		and not range(17).any(func(i: int) -> bool: return in_it.call(bench + Vector3(0.1 * i - 0.8, 0.0, -0.35).rotated(Vector3.UP, yaw))), str(at - near))
	ok("perch: all of its room is this side of the wall, and beside the tents", corners.all(func(c: Vector3) -> bool: return c.x < 5.5)
		and (at - camp).rotated(Vector3.UP, -yaw).x > 6.0 + half.x - 0.1, str(corners))
	ok("perch: where there is no room it is the place asked for", p.perch(Vector3(60.0, 0.0, 0.0), yaw, yard) == Vector3(60.0, 0.0, 0.0))


## the stores: room by kg and m3, put and take, the overflow reported and never written, bulk bins apart, loads, sections
func _store() -> void:
	var dens := {"grain": 750.0, "wool": 120.0, "salt": 1200.0}
	var st := {"stock": {}, "cap_kg": 100.0, "cap_m3": 0.5}
	ok("store: an empty store's room is its kg for a dense good", absf(KTownStore.room_for(st, "salt", dens) - 100.0) < 1e-5)
	ok("store: and its m3 for a light one", absf(KTownStore.room_for(st, "wool", dens) - 60.0) < 1e-5,
		str(KTownStore.room_for(st, "wool", dens)))
	var over := {}
	var got := KTownStore.put(st, "wool", 80.0, dens, over)
	ok("store: put lays in what fits", absf(got - 60.0) < 1e-5, str(got))
	ok("store: the rest is reported, not written", absf(float(over.get("wool", 0.0)) - 20.0) < 1e-5 and float(st["stock"]["wool"]) <= 60.0, str(over))
	var h: Vector2 = KTownStore.held(st, dens)
	ok("store: held is its kg and m3", absf(h.x - 60.0) < 1e-4 and absf(h.y - 0.5) < 1e-4, str(h))
	ok("store: full, it has no room", KTownStore.room_for(st, "salt", dens) < 1e-4, str(KTownStore.room_for(st, "salt", dens)))
	ok("store: take gives what is there", absf(KTownStore.take(st, "wool", 100.0) - 60.0) < 1e-5 and float(st["stock"]["wool"]) == 0.0)
	ok("store: take of a good it lacks gives nothing", KTownStore.take(st, "salt", 5.0) == 0.0)
	ok("store: put of nothing is nothing", KTownStore.put(st, "salt", -3.0, dens) == 0.0 and not (st["stock"] as Dictionary).has("salt"))
	var none := {"stock": {}}
	ok("store: a store with no containers holds nothing", KTownStore.room_for(none, "salt", dens) == 0.0 and KTownStore.put(none, "salt", 1.0, dens) == 0.0)
	var gr := {"stock": {"grain": 100.0}, "cap_kg": 1100.0 + 50.0, "cap_m3": 1.0 + 0.1, "gen_kg": 50.0, "gen_m3": 0.1,
		"bulk": {"m3": 1.0, "goods": ["grain"]}}
	ok("store: the bulk bins hold their goods apart", absf(KTownStore.room_for(gr, "grain", dens) - minf(1100.0 - 100.0, (1.0 - 100.0 / 750.0) * 750.0)) < 1e-3,
		str(KTownStore.room_for(gr, "grain", dens)))
	ok("store: and the pieces the rest", absf(KTownStore.room_for(gr, "salt", dens) - 50.0) < 1e-3, str(KTownStore.room_for(gr, "salt", dens)))
	var bag := {"grain": 20.0}
	ok("store: a bag is bounded by its kg", absf(KTownStore.load_room(bag, "wool", 30.0, -1.0, dens) - 10.0) < 1e-6)
	ok("store: a hold by its kg and m3", absf(KTownStore.load_room({}, "wool", 500.0, 1.0, dens) - 120.0) < 1e-6)
	var fit: Dictionary = KTownStore.fit_load({"grain": 600.0, "wool": 120.0}, 300.0, 10.0, dens)
	ok("store: a manifest scales down together to its hold", absf(float(fit["grain"]) - 250.0) < 1e-4 and absf(float(fit["wool"]) - 50.0) < 1e-4, str(fit))
	# sections: three, each taking one good up to 10 units; a works' output keeps the last free one
	var secs := [{"accepts": ["grain", "flour"]}, {"accepts": ["grain", "flour"]}, {"accepts": ["grain", "flour"]}]
	var cap := func(_sec: Dictionary, _g: String) -> float: return 10.0
	var assign: Array = []
	var f1: Dictionary = KTownStore.sections_fill(secs, assign, {"grain": 25.0}, cap, ["flour"])
	ok("store: a works keeps a section for its make", (f1["reserved"] as Dictionary).values().has("flour"), str(f1))
	ok("store: what does not fit its sections is over", absf(float((f1["over"] as Dictionary).get("grain", 0.0)) - 5.0) < 1e-6, str(f1["over"]))
	ok("store: the make has its section's room", absf(KTownStore.sections_room(secs, f1, "flour", cap) - 10.0) < 1e-6)
	ok("store: the over good has none", KTownStore.sections_room(secs, f1, "grain", cap) == 0.0)
	var f2: Dictionary = KTownStore.sections_fill(secs, assign, {"grain": 12.0, "flour": 4.0}, cap, ["flour"])
	ok("store: a section keeps its good while the good needs it", str(assign[0]) == "grain" and str(assign[1]) == "grain" and str(assign[2]) == "flour", str(assign))
	ok("store: room in a part-filled section", absf(KTownStore.sections_room(secs, f2, "grain", cap) - 8.0) < 1e-6, str(f2))
	var rule: Array = KTownStore.piece_rule("no_such_piece_anywhere")
	ok("store: an unknown piece has no rule (the town counts it as assumed)", rule.is_empty())


## the running ledger: kept by good or by column, one residual for both
func _ledger() -> void:
	var L := KTownBooks.ledger_open({"grain": 100.0})
	KTownBooks.ledger_book(L, "made", "grain", 30.0)
	KTownBooks.ledger_book(L, "consumed", "grain", 20.0)
	KTownBooks.ledger_book(L, "imported", "salt", 5.0)
	var r: Dictionary = KTownBooks.ledger_residuals(L.keys(), KTownBooks.by_good(L), {"grain": 110.0, "salt": 5.0})
	ok("ledger: books that close have no residual", float(r["max_abs_residual"]) < 1e-9, str(r))
	var r2: Dictionary = KTownBooks.ledger_residuals(L.keys(), KTownBooks.by_good(L), {"grain": 109.0, "salt": 5.0})
	ok("ledger: a lost kilo is a residual", absf(float(r2["max_abs_residual"]) - 1.0) < 1e-9 and float(r2["rows"]["grain"]["residual"]) < 0.0, str(r2))
	var C := {"opening": {"grain": 100.0}, "made": {"grain": 30.0}, "consumed": {"grain": 20.0}, "spoiled": {"grain": 0.0}}
	var r3: Dictionary = KTownBooks.ledger_residuals(["grain"], KTownBooks.by_col(C), {"grain": 110.0})
	ok("ledger: kept by column, the same check", float(r3["max_abs_residual"]) < 1e-9 and float(r3["rows"]["grain"]["stolen"]) == 0.0, str(r3))


## the one mover (krator/kmover.gd): what is drawn never outruns the agent's speed; a wanted spot out of reach is gone
## to at that speed and counted
func _mover() -> void:
	var bk := {}
	var a := {"id": "a"}
	var r0: Dictionary = KMover.follow(a, Vector3(0, 0, 0), 0.0, 4.0, bk)
	ok("mover: the first spot is taken as it is", (r0["pos"] as Vector3) == Vector3.ZERO and not bool(r0["moving"]))
	var r1: Dictionary = KMover.follow(a, Vector3(4, 0, 0), 1.0, 4.0, bk)
	ok("mover: a walk at its speed is drawn where it is, and is a walk", (r1["pos"] as Vector3).is_equal_approx(Vector3(4, 0, 0)) and bool(r1["moving"]))
	var w := {"id": "w"}
	KMover.follow(w, Vector3.ZERO, 0.0, 4.0, {})
	var r1b: Dictionary = KMover.follow(w, Vector3(0.5, 0, 0), 0.5, 4.0, {})
	ok("mover: a wander within the slack is standing", not bool(r1b["moving"]))
	var r2: Dictionary = KMover.follow(a, Vector3(40, 0, 0), 2.0, 4.0, bk)
	ok("mover: a spot 36 m off in a minute is walked to, 4 m of it", (r2["pos"] as Vector3).is_equal_approx(Vector3(8, 0, 0)) and bool(r2["moving"]) and absf(float(r2["short_m"]) - 32.0) < 1e-4, str(r2))
	ok("mover: the jump is counted once", int(KMover.report(bk)["catchups"]) == 1)
	for m: int in range(3, 12):
		KMover.follow(a, Vector3(40, 0, 0), float(m), 4.0, bk)
	ok("mover: still one catch-up while it walks there", int(KMover.report(bk)["catchups"]) == 1, str(KMover.report(bk)))
	var r3: Dictionary = KMover.follow(a, Vector3(40, 0, 0), 12.0, 4.0, bk)
	ok("mover: it arrives", (r3["pos"] as Vector3).is_equal_approx(Vector3(40, 0, 0)) and not bool(r3["moving"]), str(r3))
	KMover.warp(a, "ride")
	var r4: Dictionary = KMover.follow(a, Vector3(900, 0, 0), 12.5, 4.0, bk)
	ok("mover: a warp is taken at once and counted apart", (r4["pos"] as Vector3) == Vector3(900, 0, 0) and int((KMover.report(bk)["warps"] as Dictionary).get("ride", 0)) == 1 and int(KMover.report(bk)["catchups"]) == 1)
	var r5: Dictionary = KMover.follow(a, Vector3(1900, 0, 0), 300.0, 4.0, bk)
	ok("mover: a long time between frames lets it go far (a fast-forward is no jump)", (r5["pos"] as Vector3) == Vector3(1900, 0, 0))
	var r6: Dictionary = KMover.follow(a, Vector3(0, 0, 0), 100.0, 4.0, bk)
	ok("mover: time going back is a warp, not a chase", (r6["pos"] as Vector3) == Vector3.ZERO and int((KMover.report(bk)["warps"] as Dictionary).get("time_back", 0)) == 1)
	var bk2 := {}
	KMover.follow({"id": "b"}, Vector3.ZERO, 0.0, 4.0, bk2)
	ok("mover: each world keeps its own book", int(KMover.report(bk2)["catchups"]) == 0 and int((KMover.report(bk2)["warps"] as Dictionary).get("first", 0)) == 1)
	ok("mover: speeds by kind from KGamePace (a cart outruns a walker)", KMover.m_min("cart") > KMover.m_min("porter") and absf(KMover.m_min("walk") - KGamePace.town_m_per_min()) < 1e-6)


## carriers: loads bounded by strength and burden, the job board, standing orders, wants, the room on arrival
func _carry() -> void:
	var c := {"carry_kg": KTownCarry.strength("elder"), "bag": {"salt": 5.0}}
	ok("carry: an elder carries 12 kg, 7 left with 5 in the bag", absf(KTownCarry.carry_room(c) - 7.0) < 1e-6)
	KTownCarry.load_add(c["bag"], "salt", 3.0)
	KTownCarry.load_add(c["bag"], "salt", -2.0)
	ok("carry: a load adds what is put in, never less", absf(KTownCarry.load_kg(c["bag"]) - 8.0) < 1e-6)
	ok("carry: a train of six carries five packs (the lead beast none)", absf(KTownCarry.pack_cap(6, 450.0) - 2250.0) < 1e-6 and KTownCarry.pack_cap(0, 450.0) == 0.0)
	ok("carry: a hold's room is its burden less aboard and coming", absf(KTownCarry.burden_room(100.0, 60.0, 30.0) - 10.0) < 1e-6)
	ok("carry: a load fits to the kilo and not past it", KTownCarry.fits(100.0, 70.0, 30.0) and not KTownCarry.fits(100.0, 70.0, 30.1))
	ok("carry: room on arrival is the room less what is coming, never below nothing", absf(KTownCarry.room_left(50.0, 20.0) - 30.0) < 1e-6 and KTownCarry.room_left(10.0, 20.0) == 0.0)
	var porters := [{"to": "A", "load": {"salt": 4.0}}, {"to": "A", "load": {}}, {"to": "B", "load": {"salt": 9.0}}, {"to": "A", "load": {"salt": 1.5, "tea": 2.0}}]
	var coming := KTownCarry.coming_in(porters, "A", "salt", func(p: Dictionary) -> String: return p["to"], func(p: Dictionary) -> Dictionary: return p["load"])
	ok("carry: what is coming sums the loads bound there", absf(coming - 5.5) < 1e-6, str(coming))
	var stocks := {"k": {"tsampa": 900.0}, "h": {"tsampa": 100.0, "tea": 790.0}, "t": {"tea": 0.0}}
	var levels := [["k", "h", {"tsampa": 600.0}], ["t", "h", {"tea": 800.0}]]
	var nd: Array = KTownCarry.neediest(levels, func(id: String) -> Dictionary: return stocks[id], func(_d: String, _g: String) -> float: return 50.0)
	ok("carry: the neediest haul is furthest under its level, with goods at its source", nd.size() == 4 and str(nd[2]) == "tsampa" and absf(float(nd[3]) - 450.0) < 1e-6, str(nd))


## the satisfaction meters, how a want is chosen, and meals from a larder, a pail or a shelf
func _meals() -> void:
	var n := {"eat": 1.0, "drink": 1.0, "sleep": 1.0, "social": 1.0, "rest": 1.0}
	KTownNeeds.decay(n, 130.0)
	ok("meals: drink empties in 260 minutes, eat in 420", absf(float(n["drink"]) - 0.5) < 1e-9 and absf(float(n["eat"]) - (1.0 - 130.0 / 420.0)) < 1e-9, str(n))
	var m := {"eat": 1.0, "drink": 1.0, "sleep": 1.0, "social": 1.0, "rest": 1.0}
	KTownNeeds.drain(m, 130.0)
	ok("meals: drain by the span is the same fall", absf(float(m["drink"]) - 0.5) < 1e-9 and absf(float(m["sleep"]) - float(n["sleep"])) < 1e-9)
	KTownNeeds.decay(n, 1e6)
	ok("meals: no meter falls below empty", float(n["rest"]) == 0.0)
	ok("meals: thirst comes before hunger", KTownNeeds.pressing(n) == "drink" and KTownNeeds.pressing({"drink": 0.9, "eat": 0.2}) == "eat" and KTownNeeds.pressing({"drink": 0.9, "eat": 0.9}) == "")
	var larder := {"bread": 0.2, "dates": 1.0}
	var scraps := {"bread": 0.05, "dates": 0.05, "grain": 0.25}
	ok("meals: scraps that add up to a meal are no meal, as eat_from finds none", not KTownNeeds.has_meal(scraps, ["bread", "dates", "grain"], 0.35)
		and KTownNeeds.eat_from(scraps, ["bread", "dates", "grain"], 0.35) == "")
	ok("meals: one food held at a meal is a meal", KTownNeeds.has_meal({"bread": 0.05, "grain": 0.35}, ["bread", "dates", "grain"], 0.35))
	ok("meals: a larder's food in kg", absf(KTownNeeds.food_kg(larder, ["bread", "dates", "grain"]) - 1.2) < 1e-9)
	ok("meals: a meal is eaten from the first food with a meal of it", KTownNeeds.eat_from(larder, ["bread", "dates"], 0.35) == "dates" and absf(float(larder["dates"]) - 0.65) < 1e-9 and absf(float(larder["bread"]) - 0.2) < 1e-9)
	var pail := {"fish": 0.35}
	ok("meals: a pail emptied lets the good go", KTownNeeds.eat_from(pail, ["fish"], 0.35, 1e-9) == "fish" and pail.is_empty())
	ok("meals: nothing to eat is no meal", KTownNeeds.eat_from({"bread": 0.1}, ["bread"], 0.35) == "")
	ok("meals: a purchase is bounded by want, shelf, strength and purse", absf(KTownNeeds.buy_kg(10.0, 8.0, 6.0, 100.0, 1.0) - 6.0) < 1e-9 and absf(KTownNeeds.buy_kg(10.0, 8.0, 6.0, 2.0, 0.5) - 4.0) < 1e-9)


## work: the hands present, their share of the posts, the governor's rate, the inputs on hand
func _work() -> void:
	var cits := {"a": {"act": "WORK", "place": "w", "t1": 0.0}, "b": {"act": "WORK", "place": "w", "t1": 50.0},
		"c": {"act": "EAT", "place": "w", "t1": 0.0}, "d": {"act": "WORK", "place": "x", "t1": 0.0}}
	var cit_of := func(id: String) -> Dictionary: return cits.get(id, {})
	ok("work: a hand counts once arrived at its post at work", KTownWork.hands_present(["a", "b", "c", "d", "z"], cit_of, "w", 10.0) == 1
		and KTownWork.hands_present(["a", "b"], cit_of, "w", 60.0) == 2)
	var by: Dictionary = KTownWork.present_by_place(cits.values(), 60.0)
	ok("work: the hands by place over the town", int(by.get("w", 0)) == 2 and int(by.get("x", 0)) == 1 and not by.has("y"))
	ok("work: two hands of four posts make half, five make all", absf(KTownWork.crew_share(2, 4) - 0.5) < 1e-9 and KTownWork.crew_share(5, 4) == 1.0 and KTownWork.crew_share(1, 0) == 1.0)
	ok("work: the governor's rate, or 1 with it off", absf(KTownWork.rate({"w": 0.4}, "w") - 0.4) < 1e-9 and KTownWork.rate({"w": 0.4}, "w", false) == 1.0 and KTownWork.rate({}, "w") == 1.0)
	var short := {}
	var b := KTownWork.inputs_limit({"grain": 2.0, "water": 5.0}, {"grain": 3.0}, 4.0, ["water"], short)
	ok("work: a short input cuts the batches pro rata, the well's water drawn as used", absf(b - 1.5) < 1e-9 and absf(float(short.get("grain", 0.0)) - 5.0) < 1e-9 and not short.has("water"), str([b, short]))
	ok("work: with its inputs on hand it makes the full batches", absf(KTownWork.inputs_limit({"grain": 2.0}, {"grain": 30.0}, 4.0) - 4.0) < 1e-9)
	ok("work: the scarcest input caps the share", absf(KTownWork.inputs_cap({"salt": 1.0, "water": 4.0}, {"salt": 0.5, "water": 1.0}, 2.0, 1.0) - 0.125) < 1e-9)
	var sk := {}
	var b2 := KTownWork.inputs_limit({"paper": 0.5, "ink": 0.00001}, {"paper": 1.0}, 4.0, [], sk, 1e-4, true)
	ok("work: Skywatch's form cuts by have over need, a need under its least uncounted", absf(b2 - 2.0) < 1e-9 and not sk.has("ink") and absf(float(sk["paper"]) - 1.0) < 1e-9, str([b2, sk]))
	ok("work: Longsong's form leaves a vanishing need alone", KTownWork.inputs_cap({"barley": 1e-12}, {}, 1.0, 1.0, 0.0, 1e-9) == 1.0
		and absf(KTownWork.inputs_cap({"barley": 2.0}, {"barley": 1.0}, 1.0, 1.0, 0.0, 1e-9) - 0.5) < 1e-9)
	ok("work: a crew counted in fractions (Longsong's staff)", absf(KTownWork.crew_share(7.5, 15.0) - 0.5) < 1e-9)


## pressure meters (Skywatch's): rising by the minute, eased by an activity and by a meal
func _pressure() -> void:
	var n := {"eat": 10.0, "drink": 99.0, "sleep": 40.0}
	var rates := {"eat": 1.0, "drink": 1.0, "sleep": 1.0}
	KTownNeeds.rise(n, rates, 5.0, ["eat", "drink", "sleep"], {"eat": 2.0}, ["sleep"])
	ok("pressure: the meters rise, a scaled one faster, none past 100, a skipped one held", absf(float(n["eat"]) - 20.0) < 1e-9 and float(n["drink"]) == 100.0 and float(n["sleep"]) == 40.0, str(n))
	KTownNeeds.relieve(n, {"eat": 3.0, "sleep": 10.0}, 5.0)
	ok("pressure: an activity eases its meters, none below 0", absf(float(n["eat"]) - 5.0) < 1e-9 and float(n["sleep"]) == 0.0, str(n))
	KTownNeeds.ease(n, {"eat": 76.0, "drink": 32.0})
	ok("pressure: a meal takes its points off at once", float(n["eat"]) == 0.0 and absf(float(n["drink"]) - 68.0) < 1e-9, str(n))


## a square of streets with a stair cut across it, a hoist to a rim above, and a lane end left apart
func _walk() -> void:
	var w := KTownWalk.new(10.0)
	var a := w.add(Vector3(0, 0, 0), "cove")
	var b := w.add(Vector3(100, 0, 0), "cove")
	var c := w.add(Vector3(100, 0, 100), "cove")
	var d := w.add(Vector3(0, 0, 100), "cove")
	w.link(a, b)
	w.link(b, c)
	w.link(c, d)
	w.link(d, a)
	w.link(a, b)
	ok("walk: a way laid twice is one way", (w.adj[a] as Array).size() == 2)
	var r: PackedInt32Array = w.route_ids(a, c)
	ok("walk: a route runs node to node round the square", r.size() == 3 and r[0] == a and r[2] == c, str(r))
	ok("walk: its length is the ways'", absf(w.ids_len(w.pos[a], r, w.pos[c]) - 200.0) < 1e-3)
	var s := w.add(Vector3(50, 0, 50), "stair")
	w.link(a, s, "stair", 70.71 * 3.0)
	w.link(s, c, "stair", 70.71 * 3.0)
	ok("walk: a dear stair is not taken when the street is cheaper", w.route_ids(a, c).size() == 3)
	w.link(a, s, "stair", 10.0, true)
	var e := w.add(Vector3(400, 0, 0), "cove")
	ok("walk: a node no way reaches has no route", w.route_ids(a, e).is_empty())
	ok("walk: and its walk is four times the line", absf(w.walk_len(a, e, w.pos[a], w.pos[e]) - 1600.0) < 1e-3)
	ok("walk: the nearest node, exact on the grid", w.nearest(Vector3(98, 0, 3)) == b and w.nearest(Vector3(260, 0, 0)) == e)
	ok("walk: the nearest of a tag", w.nearest(Vector3(52, 0, 52), ["cove"]) != s and w.nearest(Vector3(52, 0, 52), ["stair"]) == s)
	ok("walk: a merge within its radius takes the lowest id", w.add_merged(Vector3(1, 0, 1), 3.0) == a and w.add_merged(Vector3(20, 0, 0), 3.0) == w.size() - 1)
	var t := w.tree_to(c)
	ok("walk: the tree's next hop from a is toward c", t[c] == c and t[a] >= 0 and w.tree_ids(a, c)[w.tree_ids(a, c).size() - 1] == c)
	ok("walk: no tree hop from a node apart", t[e] == -1)
	var dist := w.dist_from(a)
	ok("walk: the lanes from a home", absf(dist[b] - 100.0) < 1e-3 and dist[e] >= 1.0e8)
	var gaps := w.join_pieces(["cove"], ["walk"], 400.0)
	ok("walk: a piece apart joined at its nearest pair", gaps.contains("300 m") and not w.route_ids(a, e).is_empty(), gaps)
	ok("walk: the walk between two doors is cached by the pair", w.pair_m("x", "y", w.pos[a], w.pos[c], a, c) >= 141.0 and w._pairs.has("x>y"))
	# roads only
	var rw := KTownWalk.new(10.0)
	var p0 := rw.add(Vector3(0, 0, 0), "road", "p0")
	var p1 := rw.add(Vector3(50, 0, 10), "", "p1")
	var p2 := rw.add(Vector3(100, 0, 0), "road", "p2")
	var p3 := rw.add(Vector3(50, 0, -40), "road", "p3")
	rw.link(p0, p1, "walk")
	rw.link(p1, p2, "walk")
	rw.link(p0, p3, "road")
	rw.link(p3, p2, "road")
	ok("walk: a cart keeps to the roads", rw.route_ids(p0, p2, ["road"]) == PackedInt32Array([p0, p3, p2]) and rw.route_ids(p0, p2) == PackedInt32Array([p0, p1, p2]))
	ok("walk: nodes by name", rw.id("p3") == p3 and rw.key_of[p2] == "p2")
	ok("walk: the climb weighed", rw.nearest(Vector3(50, 30, 10), [], 3.5) == p1 and rw.nearest(Vector3(0, 0, 0), ["road"]) == p0)
	# native (AStar3D), a disabled node, the level search
	var nw := KTownWalk.new(8.0, true)
	var n0 := nw.add(Vector3(0, 0, 0))
	var n1 := nw.add(Vector3(10, 0, 0))
	var n2 := nw.add(Vector3(20, 0, 0))
	var n3 := nw.add(Vector3(10, 0, 8))
	var up := nw.add(Vector3(10, 6, 1))
	nw.link(n0, n1)
	nw.link(n1, n2)
	nw.link(n0, n3)
	nw.link(n3, n2)
	ok("walk: native routes by AStar3D", nw.route_ids(n0, n2) == PackedInt32Array([n0, n1, n2]))
	nw.set_disabled(n1)
	ok("walk: a disabled node is walked round", nw.route_ids(n0, n2) == PackedInt32Array([n0, n3, n2]))
	ok("walk: the level search keeps to the floor", nw.nearest_level(Vector3(10, 0.2, 1.5)) == n3 and nw.nearest_level(Vector3(10, 6, 1)) == up)
	# a lift that costs its ride's time, less than its height: guessed on the flat, the search takes it over the stairs
	var lw := KTownWalk.new(8.0)
	lw.h_flat = true
	var foot := lw.add(Vector3(0, 0, 0), "liftfoot")
	var head := lw.add(Vector3(0, 150, 0), "lifthead")
	var st0 := lw.add(Vector3(30, 0, 0), "stair")
	var st1 := lw.add(Vector3(30, 150, 0), "stair")
	var deck := lw.add(Vector3(10, 150, 0), "deckwalk")
	lw.link(foot, st0)
	lw.link(st0, st1, "stair", 600.0)
	lw.link(st1, deck)
	lw.link(foot, head, "lift", 40.0)
	lw.link(head, deck)
	ok("walk: the lift is ridden, not the stairs", lw.route_ids(foot, deck) == PackedInt32Array([foot, head, deck]) and lw.edge_kind(foot, head) == "lift")


func _places() -> void:
	var recs := {
		"well": {"id": "well", "kind": "square", "acts": ["DRINK"], "hours": [0, 24], "door": Vector2(0, 0), "spots": [Vector2(0, 0)], "taken": {}},
		"inn": {"id": "inn", "kind": "inn", "acts": ["DRINK", "EAT"], "hours": [10, 22], "door": Vector2(30, 0), "spots": [], "taken": {}},
		"far": {"id": "far", "kind": "inn", "acts": ["DRINK"], "hours": [0, 24], "door": Vector2(200, 0), "spots": [], "taken": {}},
	}
	var reg := KTownPlaces.new(recs, ["well", "inn", "far"])
	ok("places: by act, in the town's order", reg.by_act("DRINK") == ["well", "inn", "far"] and reg.by_act("DRINK", ["inn"]) == ["well"])
	ok("places: the nearest open for an act", reg.nearest_with("DRINK", Vector2(28, 0), 12.0) == "inn" and reg.nearest_with("DRINK", Vector2(28, 0), 23.0) == "well")
	ok("places: open by the hours", reg.open_at("inn", 10.0) and not reg.open_at("inn", 22.0))
	var walk_m := func(id: String) -> float: return 500.0 if id == "inn" else (recs[id]["door"] as Vector2).distance_to(Vector2(28, 0))
	var nb: Array = KTownPlaces.nearest_by_walk(recs, ["well", "inn", "far"], Vector2(28, 0), walk_m)
	ok("places: the nearest by the walk, not the line", str(nb[0]) == "well", str(nb))
	var s0: Array = reg.take_slot(recs["well"], "a")
	reg.stand_hold("a", s0[1])
	var s1: Array = reg.take_slot(recs["well"], "b")
	ok("places: two at one spot stand apart", int(s0[0]) == 0 and int(s1[0]) >= 1 and (s1[1] as Vector2).distance_to(s0[1]) >= KTownPlaces.STAND_M, str(s1))
	ok("places: a stand clashes with another's", reg.stand_clash(Vector2(0.2, 0), "b") and not reg.stand_clash(Vector2(0.2, 0), "a"))
	KTownPlaces.release_slot(recs["well"], int(s0[0]))
	reg.stand_release("a", KTownPlaces.stand_key(s0[1]))
	ok("places: a slot given back is free", not (recs["well"]["taken"] as Dictionary).has(0) and not reg.stand_clash(Vector2(0.2, 0), "b"))
	var spots := [[0, 0, 0], [10, 0, 0], [0, 0, 6]]
	var c0: Array = reg.spot_claim("hall", spots, Vector3(9, 0, 0))
	var c1: Array = reg.spot_claim("hall", spots, Vector3(9, 0, 0))
	ok("places: the nearest spot held least", int(c0[0]) == 1 and int(c1[0]) == 0, str([c0, c1]))
	ok("places: a spot on the floor before one up a storey", int(reg.spot_claim("hall", spots, Vector3(9, 0, 0))[0]) == 2)
	var c3: Array = reg.spot_claim("hall", spots, Vector3(9, 0, 0))
	ok("places: all held, a second share", int(c3[0]) == 1 and int(c3[1]) == 1 and int(c3[2]) == 4, str(c3))
	reg.spot_leave("hall", 1, 0)
	var c4: Array = reg.spot_claim("hall", spots, Vector3(9, 0, 0))
	ok("places: a share given back is taken again", int(c4[0]) == 1 and int(c4[1]) == 0, str(c4))
	reg.beds_open(["cells", "cells", "guest"])
	ok("places: one bed a sleeper, the rest away", reg.bed_take("cells") == 0 and reg.bed_take("cells") == 1 and reg.bed_take("cells") == -1 and reg.bed_take("guest") == 2)
	reg.place_load["a"] = 3
	var cands := [{"id": "a", "x": 1.0, "y": 0.0, "z": 0.0, "cap": 3}, {"id": "b", "x": 40.0, "y": 0.0, "z": 0.0, "cap": 2}]
	ok("places: the nearest with room under its cap", reg.nearest_with_room(cands, Vector3.ZERO) == "b")


## those who come to a place for company stand behind the spots of those who work there, and talk in rounds
func _company() -> void:
	var t := KTownPlaces.new()
	var quay := {"spots": [Vector2(0, 0), Vector2(1, 0), Vector2(2, 0), Vector2(3, 0)], "taken": {}}      # the first two are its work
	ok("places: who come one after another each have a spot, the first that is free", t.take_slot(quay, "ann") == [0, Vector2(0, 0)]
		and t.take_slot(quay, "bo") == [1, Vector2(1, 0)] and quay["taken"] == {0: "ann", 1: "bo"}, str(quay["taken"]))
	KTownPlaces.release_slot(quay, 0)
	ok("places: one who comes for company has none of those before", t.take_slot(quay, "cy", true, 4000, 2) == [2, Vector2(2, 0)]
		and quay["taken"] == {1: "bo", 2: "cy"}, str(quay["taken"]))
	ok("places: whether one who comes finds a spot", KTownPlaces.room(quay) and KTownPlaces.room(quay, 2), str(quay["taken"]))
	t.take_slot(quay, "di", true, 4000, 2)
	ok("places: ... and there is none left for company, though one is for work", KTownPlaces.room(quay) and not KTownPlaces.room(quay, 2), str(quay["taken"]))
	var ring: Array = t.take_slot(quay, "ed", true, 4000, 2)
	ok("places: who comes all the same stands in the ring round them, not at the work", ring[0] == 4
		and is_equal_approx((ring[1] as Vector2).distance_to(Vector2.ZERO), KTownPlaces.SLOT_RING_M), str(ring))

	var r: Array = KTownPlaces.rounds([[10.0, 5.0, 2], [20.0, 5.0, 3], [30.0, 5.0, 5]])
	var gaps: Array = [[0, 1], [2, 3], [3, 4], [4, 2], [5, 6], [9, 5]].map(func(k: Array) -> float: return (r[k[0]] as Vector2).distance_to(r[k[1]]))
	ok("places: in a round each stands a pace from the next", r.size() == 10 and gaps.all(func(d: float) -> bool: return is_equal_approx(d, KTownPlaces.PACE)), str(gaps))
	ok("places: ... about its middle", ((r[2] + r[3] + r[4]) / 3.0 as Vector2).distance_to(Vector2(20, 5)) < 1e-4, str(r))


## the one order book: one-load wants, standing wants, a destination's largest want, claims by kind, landing
func _order_book() -> void:
	var b := KTownCarry.book()
	ok("book: a want under 2 kg is not posted", KTownCarry.want(b, "S", "A", "salt", 1.0).is_empty() and KTownCarry.wants(b).is_empty())
	var w1 := KTownCarry.want(b, "S", "A", "salt", 20.0, {"due": 600.0})
	var w2 := KTownCarry.want(b, "T", "A", "salt", 10.0, {"kind": "cart", "farm_note": "x"})
	var w3 := KTownCarry.want(b, "S", "B", "tea", 5.0)
	ok("book: a want has the one shape (good, kg, from, to, by when, claimed by)", int(w1["id"]) == 1 and str(w1["key"]) == "1"
		and float(w1["due"]) == 600.0 and str(w1["by"]) == "" and float(w1["carrying"]) == 0.0 and str(w2["kind"]) == "cart"
		and str(w2["farm_note"]) == "x", str(w1))
	ok("book: the wants in posting order", KTownCarry.wants(b) == [w1, w2, w3])
	ok("book: promised out of and coming into a place", absf(KTownCarry.promised_from(b, "S", "salt") - 20.0) < 1e-6
		and absf(KTownCarry.coming_into(b, "A", "salt") - 30.0) < 1e-6)
	ok("book: late past its due minute, never without one", KTownCarry.late(w1, 601.0) and not KTownCarry.late(w1, 600.0) and not KTownCarry.late(w3, 1e9))
	var doors := {"S": Vector2(100, 0), "T": Vector2(60, 0)}
	var door_of := func(id: String) -> Vector2: return doors[id]
	var porter := KTownCarry.porter("p1")
	var c1: Dictionary = KTownCarry.claim(b, Vector2.ZERO, door_of, "", "p1", porter)
	ok("book: a porter does not take a cart's want (the nearer), takes the next", str(c1.get("from", "")) == "S" and str(c1["by"]) == "p1"
		and str(w2["by"]) == "", str(c1))
	var cart := KTownCarry.carrier("cart", "k1", {"cap_kg": 120.0, "cap_m3": 0.5})
	ok("book: a cart takes the cart's want", is_same(KTownCarry.claim(b, Vector2.ZERO, door_of, "", "k1", cart), w2))
	KTownCarry.take_up(w1, 12.0)
	ok("book: taken up, the source owes less and the end still waits for it", absf(KTownCarry.promised_from(b, "S", "salt") - 8.0) < 1e-6
		and absf(KTownCarry.coming_into(b, "A", "salt") - 30.0) < 1e-6)
	KTownCarry.landed(w1, 12.0)
	ok("book: landed, no longer owed or carried", absf(float(w1["kg"]) - 8.0) < 1e-6 and float(w1["carrying"]) == 0.0)
	KTownCarry.reopen(b)
	ok("book: the hour's plan keeps the claimed wants, drops the open", KTownCarry.wants(b) == [w1, w2])
	KTownCarry.let_go(b, w1)
	ok("book: one let go with a load left is open again", str(w1["by"]) == "" and KTownCarry.wants(b).size() == 2)
	KTownCarry.landed(w1, 7.0)
	KTownCarry.let_go(b, w1)
	ok("book: one let go done leaves the book", KTownCarry.wants(b) == [w2])
	KTownCarry.drop(b, {"id": -1, "from": "F", "to": "A", "g": "dates", "kg": 3.0, "by": "p9", "farm": true})
	ok("book: dropping a load that was never on it changes nothing", KTownCarry.wants(b) == [w2])
	# a hoist: only between its two ends
	var hoist := KTownCarry.carrier("hoist", "h0", {"cap_kg": 400.0, "ends": ["foot", "head"]})
	var wh := KTownCarry.want(b, "foot", "head", "tea", 50.0, {"kind": "hoist"})
	var wx := KTownCarry.want(b, "foot", "quay", "tea", 50.0, {"kind": "hoist"})
	ok("book: a hoist takes a want between its ends, not past them", KTownCarry.can_take(hoist, wh) and not KTownCarry.can_take(hoist, wx)
		and not KTownCarry.can_take(porter, wh) and KTownCarry.can_take({}, wx))
	# standing wants (Battered Port's orders on the book)
	var s := KTownCarry.book()
	ok("book: a standing want for nothing is not opened", not KTownCarry.standing(s, "S", "A", "salt", 0.3) and KTownCarry.wants(s).is_empty())
	ok("book: a standing want opens with its own fields", KTownCarry.standing(s, "S", "A", "salt", 40.0, {"pay": 0.5, "tier": "cove"})
		and str((KTownCarry.wants(s)[0] as Dictionary)["tier"]) == "cove")
	ok("book: set again it opens nothing new", not KTownCarry.standing(s, "S", "A", "salt", 30.0) and KTownCarry.wants(s).size() == 1)
	var sw := KTownCarry.want_of(s, KTownCarry.order_key("S", "A", "salt"))
	KTownCarry.take_up(sw, 18.0)
	ok("book: a standing want asks its amount less what it carries", absf(KTownCarry.asked(sw) - 12.0) < 1e-6 and float(sw["pay"]) == 0.5)
	KTownCarry.standing(s, "S", "A", "salt", 0.0)
	ok("book: wanting nothing, it stays while its load is out", KTownCarry.wants(s).size() == 1 and absf(float(sw["kg"]) - 18.0) < 1e-6)
	KTownCarry.landed(sw, 18.0)
	KTownCarry.prune(s)
	ok("book: landed and wanting nothing, it closes", KTownCarry.wants(s).is_empty())
	# a destination's largest want (Skywatch's)
	var m := KTownCarry.book()
	KTownCarry.want_most(m, "A", "salt", 10.0, "S")
	KTownCarry.want_most(m, "A", "salt", 6.0)
	KTownCarry.want_most(m, "B", "tea", 0.2)
	var ma := KTownCarry.want_of(m, "A|salt")
	ok("book: a destination's largest want is kept, a tiny one not posted", KTownCarry.wants(m).size() == 1 and absf(float(ma["kg"]) - 10.0) < 1e-6
		and str(ma["from"]) == "S")
	KTownCarry.less(m, "A|salt", 9.8)
	KTownCarry.prune(m)
	ok("book: less what is on its way, and nothing left to want", KTownCarry.wants(m).is_empty())

## carrier kinds: a porter's strength, a cart's bed by mass and volume, a team's strengths summed, a ship's hold
func _carriers() -> void:
	var p := KTownCarry.porter("p", "elder")
	ok("carriers: a porter is its strength", str(p["kind"]) == "porter" and absf(float(p["cap_kg"]) - 12.0) < 1e-6 and absf(KTownCarry.room_of(p, "salt") - 12.0) < 1e-6)
	var cart := KTownCarry.carrier("cart", "k", {"cap_kg": 400.0, "cap_m3": 1.0})
	var dens := {"wool": 150.0, "salt": 1200.0}
	ok("carriers: a cart of wool fills by volume, of salt by mass", absf(KTownCarry.room_of(cart, "wool", dens) - 150.0) < 1e-6
		and absf(KTownCarry.room_of(cart, "salt", dens) - 400.0) < 1e-6)
	KTownCarry.load_add(cart["load"], "wool", 75.0)
	ok("carriers: half a bed of wool leaves half the volume", absf(KTownCarry.room_of(cart, "wool", dens) - 75.0) < 1e-6
		and absf(KTownCarry.room_of(cart, "salt", dens) - 325.0) < 1e-6 and absf(KTownCarry.load_m3(cart["load"], dens) - 0.5) < 1e-6)
	ok("carriers: a good with no density is bounded by mass alone", absf(KTownCarry.room_of(cart, "relic", dens) - 325.0) < 1e-6)
	var t := KTownCarry.team("t", [KTownCarry.porter("a"), KTownCarry.porter("b"), KTownCarry.porter("c", "child")])
	ok("carriers: a team carries its members' strengths summed", str(t["kind"]) == "team" and absf(float(t["cap_kg"]) - 68.0) < 1e-6
		and (t["members"] as Array).size() == 3)
	var ship := KTownCarry.carrier("ship", "s", {"cap_kg": 8000.0, "vessel": "lugger"})
	ok("carriers: a ship's hold with the host's own fields", absf(KTownCarry.room_of(ship, "salt") - 8000.0) < 1e-6 and str(ship["vessel"]) == "lugger"
		and float(ship["cap_m3"]) < 0.0)


## meal policies: by the meter, by the time since fed, by dishes out of a store
func _meal_policy() -> void:
	var meter := KTownNeeds.meal_policy("meter")
	ok("meal policy: by the meter, hungry under LOW", KTownNeeds.hungry(meter, {"needs": {"eat": 0.3}}, 0.0)
		and not KTownNeeds.hungry(meter, {"needs": {"eat": 0.35}}, 0.0))
	var fed := KTownNeeds.meal_policy("fed_time", {"hungry_min": 390.0, "fed_day_min": 840.0})
	var monk := {"fed_min": 0.0, "meal_try": -1e9}
	ok("meal policy: by the time since fed", not KTownNeeds.hungry(fed, monk, 389.0) and KTownNeeds.hungry(fed, monk, 390.0))
	var soon := {"meal_soon": func(_c: Dictionary) -> bool: return true}
	ok("meal policy: a meal due soon is waited for", not KTownNeeds.hungry(fed, monk, 400.0, soon))
	var today := {"fed_today": func(_c: Dictionary) -> bool: return true}
	ok("meal policy: one the timetable feeds today waits the longer span", not KTownNeeds.hungry(fed, monk, 800.0, today) and KTownNeeds.hungry(fed, monk, 840.0, today))
	monk["meal_try"] = 380.0
	ok("meal policy: a try is not repeated within the hour", not KTownNeeds.hungry(fed, monk, 400.0) and KTownNeeds.hungry(fed, monk, 440.0))
	KTownNeeds.fed(fed, monk, 500.0)
	ok("meal policy: fed keeps the minute", float(monk["fed_min"]) == 500.0 and absf(KTownNeeds.since_fed(fed, monk, 560.0) - 60.0) < 1e-9
		and KTownNeeds.since_fed(meter, monk, 560.0) == -1.0)
	var store := KTownNeeds.meal_policy("store", {"dishes": ["rice", "bread", "tea"], "ease_full": {"eat": 76.0, "drink": 32.0}, "ease_one": {"eat": 42.0}})
	var shelf := {"rice": 0.1, "bread": 1.0, "tea": 1.0}
	var draw := func(g: String, por: float) -> float:
		var got: float = minf(float(shelf.get(g, 0.0)), por)
		shelf[g] = float(shelf.get(g, 0.0)) - got
		return got
	var portion := func(_g: String) -> float: return 0.3
	var nd := KTownNeeds.dishes_from(store, draw, portion)
	ok("meal policy: dishes drawn in order, a short one not counted, stopping at a full meal", nd == 2 and absf(float(shelf["tea"]) - 0.7) < 1e-9
		and absf(float(shelf["rice"])) < 1e-9, str(shelf))
	ok("meal policy: a full meal and a single dish ease by the policy", (KTownNeeds.meal_ease(store, 2) as Dictionary)["drink"] == 32.0
		and (KTownNeeds.meal_ease(store, 1) as Dictionary)["eat"] == 42.0 and KTownNeeds.meal_ease(store, 0).is_empty())


## the choice of task: the steps asked in order, gates, a policy that passes, one that set the task itself, the fallback
func _task_chain() -> void:
	var seen: Array = []
	var steps := {
		"night": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return bool(t["night"]),
			func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "SLEEP", 420.0)),
		"drink": KTownTask.need_step("drink", func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task("well", "DRINK", 6.0)),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("meter"), func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task("", "EAT", 25.0)),
		"raid": KTownTask.step(Callable(), func(c: Dictionary, _t: Dictionary) -> Dictionary:
			seen.append(c["id"])
			return KTownTask.done() if bool(c.get("alarm", false)) else {}),
		"work": KTownTask.step(func(_c: Dictionary, t: Dictionary) -> bool: return KTownTask.in_window(float(t["h"]), [8, 17]),
			func(_c: Dictionary, _t: Dictionary) -> Dictionary: return {}),   # (no post today: passes)
	}
	var ch := KTownTask.chain(steps, ["raid", "night", "drink", "eat", "heat", "work"],
		func(c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.task(str(c["home"]), "RELAX", 40.0))
	var c := {"id": "a", "home": "h", "needs": {"eat": 0.2, "drink": 0.2}}
	var known := func(id: String) -> bool: return id in ["h", "well"]
	var t := KTownTask.choose(ch, c, {"h": 10.0, "night": false, "n": c["needs"]})
	ok("task: drink comes before eat (KTownNeeds.pressing's order)", str(t["step"]) == "drink" and str(t["dest"]) == "well" and seen == ["a"])
	c["needs"] = {"eat": 0.2, "drink": 0.9}
	t = KTownTask.settle(KTownTask.choose(ch, c, {"h": 10.0, "night": false, "n": c["needs"]}), known, "h")
	ok("task: a task with no place is settled at home", str(t["step"]) == "eat" and str(t["dest"]) == "h")
	t = KTownTask.choose(ch, c, {"h": 23.0, "night": true, "n": c["needs"]})
	ok("task: the night before the needs", str(t["step"]) == "night" and str(t["act"]) == "SLEEP")
	c["alarm"] = true
	t = KTownTask.settle(KTownTask.choose(ch, c, {"h": 23.0, "night": true, "n": c["needs"]}), known, "h")
	ok("task: a host's own step first in its order, the task set by the policy itself", bool(t.get("done", false)) and str(t["step"]) == "raid")
	c.erase("alarm")
	c["needs"] = {"eat": 0.9, "drink": 0.9}
	t = KTownTask.choose(ch, c, {"h": 10.0, "night": false, "n": c["needs"]})
	ok("task: a policy that passes goes on to the next; none left is the fallback", str(t["step"]) == "fallback" and str(t["act"]) == "RELAX")
	ok("task: a chain with no fallback answers nothing", KTownTask.choose(KTownTask.chain({}, KTownTask.ORDER), c, {}).is_empty())
	ok("task: the night window wraps midnight", KTownTask.is_night(23.0) and KTownTask.is_night(3.0) and not KTownTask.is_night(4.5) and not KTownTask.is_night(12.0))
	ok("task: the default order is the needs before the day", KTownTask.ORDER == ["night", "drink", "eat", "heat", "errand", "work", "social", "rest"])


## the owner's 2026-12-17 rulings' hooks: one table of acts, pressure meters, ships to an abstract town, recipes gated
## and modified by the worker, the station and the space
func _rulings() -> void:
	ok("acts: one table of times, Esper's values", KGamePace.act_min("DRINK") == 6.0 and KGamePace.act_min("EAT") == 25.0
		and KGamePace.act_min("BUY") == 12.0 and KGamePace.act_min("NOT_AN_ACT", 7.0) == 7.0)
	var t := KTownTask.act("well", "DRINK")
	ok("acts: a task's minutes from the table", str(t["act"]) == "DRINK" and float(t["dur"]) == 6.0
		and float(KTownTask.act("here", "EAT", "EAT_PACKED")["dur"]) == 20.0)
	# Loj Twenny's pressure meters (the instance API's c.nd) in the chain
	var N := KTownNeeds.new()
	var lj := {"id": "l"}
	N.init_person(lj, 7)
	lj["nd"]["eat"] = 80.0
	lj["nd"]["drink"] = 10.0
	var ch := KTownTask.chain({
		"drink": KTownTask.pressure_step("drink", func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act("well", "DRINK")),
		"eat": KTownTask.meal_step(KTownNeeds.meal_policy("pressure", {"above": 60.0}), func(_c: Dictionary, _t: Dictionary) -> Dictionary: return KTownTask.act("hall", "EAT")),
	})
	var lt := KTownTask.choose(ch, lj, {})
	ok("pressure: Loj Twenny's instance meters choose the task (eat at 80, drink at 10)", str(lt.get("step", "")) == "eat" and float(lt["dur"]) == 25.0, str(lt))
	ok("pressure: Skywatch's pressures in c.needs", KTownNeeds.hungry(KTownNeeds.meal_policy("pressure", {"field": "needs"}), {"needs": {"eat": 55.0}}, 0.0)
		and not KTownNeeds.hungry(KTownNeeds.meal_policy("pressure", {"field": "needs"}), {"needs": {"eat": 45.0}}, 0.0))
	# a ship to an abstract town
	var lakatoi := KTownCarry.ship("lakatoi:1", 6000.0, "quay:hanuabada", ["town:valapo"])
	var b := KTownCarry.book()
	var out := KTownCarry.want(b, "quay:hanuabada", "town:valapo", "pots", 400.0, {"kind": "ship"})
	var inland := KTownCarry.want(b, "store:1", "shop:2", "pots", 40.0)
	ok("ships: a ship takes a load to its port, an abstract town, not one between two stores", KTownCarry.can_take(lakatoi, out)
		and not KTownCarry.can_take(lakatoi, inland) and str(lakatoi["kind"]) == "ship" and absf(KTownCarry.room_of(lakatoi, "pots") - 6000.0) < 1e-6)
	# recipes: the gate and the work's factor
	var champagne := KTownWork.recipe("champagne", {"grapes": 1.5}, {"champagne": 1.0}, 30.0, {"region": "champagne", "culture_tech": "champenoise",
		"equipment": ["press", "cellar"], "trade": "vintner"})
	var here := {"region": "champagne", "techs": ["champenoise"], "station": {"equipment": ["press", "cellar"], "culture_tech": "champenoise", "tier": 0}}
	ok("work: a recipe record, its batches an hour", absf(KTownWork.per_hour(champagne) - 2.0) < 1e-9 and str(champagne["act"]) == "WORK")
	ok("work: made in its region at its workshop", KTownWork.can_make(champagne, here) == "")
	var abroad := here.duplicate(true)
	abroad["region"] = "voth"
	ok("work: a regional product is not made abroad", KTownWork.can_make(champagne, abroad) == "region")
	var no_tech := here.duplicate(true)
	no_tech["techs"] = []
	ok("work: nor without its cultural tech", KTownWork.can_make(champagne, no_tech) == "culture_tech")
	var radio := KTownWork.recipe("radio", {"copper": 0.2}, {"radio": 1.0}, 120.0, {"tech": "electronics_2", "tier": 2, "trade": "tinker"})
	ok("work: a tiered recipe wants its tech and a station of its tier",
		KTownWork.can_make(radio, {"techs": ["electronics_2"], "station": {"tier": 1}}) == "tier"
		and KTownWork.can_make(radio, {"techs": ["electronics_1"], "station": {"tier": 3}}) == "tech"
		and KTownWork.can_make(radio, {"techs": ["electronics_2"], "station": {"tier": 3}}) == "")
	ok("work: no lit room indoors at night, a window by day, a lamp always", not KTownWork.lit({"indoor": true, "windows": 2, "night": true})
		and KTownWork.lit({"indoor": true, "windows": 1}) and not KTownWork.lit({"indoor": true}) and KTownWork.lit({"indoor": true, "night": true, "light": true})
		and not KTownWork.lit({"night": true}) and KTownWork.lit({}))
	var w := {"recipe": radio, "worker": {"skill": {"tinker": "master"}, "mods": []}, "station": {"tier": 3, "power": "electric"},
		"space": {"indoor": true, "night": true}}
	ok("work: with the neutral table the factor is 1, and the governor's rate is as it was", KTownWork.work_factor(w) == 1.0
		and KTownWork.rate({"p": 0.7}, "p", true, w) == 0.7 and KTownWork.rate({"p": 0.7}, "p") == 0.7 and KTownWork.rate({"p": 0.7}, "p", false, w) == 1.0)
	var tb := {"skill": {"master": 1.5}, "power": {"electric": 2.0}, "tier_step": 0.1, "dark": 0.5, "mods": {"gills": {"diver": 1.3}}, "culture": {}}
	ok("work: skill, the tiers over the recipe's, power and the dark, each a factor", absf(KTownWork.work_factor(w, tb) - 1.5 * 1.1 * 2.0 * 0.5) < 1e-9,
		str(KTownWork.work_factor(w, tb)))
	(w["worker"] as Dictionary)["mods"] = ["night_vision"]
	ok("work: night vision waives the dark", absf(KTownWork.work_factor(w, tb) - 1.5 * 1.1 * 2.0) < 1e-9)
	var pearl := KTownWork.recipe("pearls", {}, {"pearls": 0.01}, 60.0, {"trade": "diver", "lit": false})
	ok("work: a mod on the trade it serves (the Hykkoussoi's gills)", absf(KTownWork.work_factor({"recipe": pearl, "worker": {"mods": ["gills"]}}, tb) - 1.3) < 1e-9
		and KTownWork.work_factor({"recipe": pearl, "worker": {"mods": ["gills"]}, "space": {"night": true}}, tb) == 1.3)


## step 7c: the shared rows, the window past midnight, spots, shifts, the grid, stacked pairs, weighted hands, the
## book's index, claim options, caravans, a carrier's sum and the per-key close; each with a negative
func _step7c() -> void:
	ok("7c: the new everyday rows", KGamePace.act_min("WATER") == 8.0 and KGamePace.act_min("STOW") == 5.0 and KGamePace.act_min("BATHE") == 45.0
		and KGamePace.act_min("WARM_UP") == 45.0 and KGamePace.act_min("DOLE") == 5.0)
	ok("7c: contemplation a row a kind, the act's row for a kind with none", KGamePace.act_min("CONTEMPLATE", 30.0, "vigil") == 45.0
		and KGamePace.act_min("CONTEMPLATE", 30.0, "stargazing") == 34.0 and KGamePace.act_min("CONTEMPLATE", 30.0, "unheard") == 38.0)
	var ct: Dictionary = KTownTask.contemplate("shrine", "witness")
	ok("7c: a contemplation task carries its kind and its row", float(ct["dur"]) == 30.0 and str(ct["contemplate_kind"]) == "witness")
	ok("7c: a night window wraps past 24", KTownPlaces.in_window(2.0, [18, 30]) and KTownTask.in_window(2.0, [18, 30]) and KTownPlaces.in_window(20.0, [18, 30]))
	ok("7c (neg): outside the night window", not KTownPlaces.in_window(12.0, [18, 30]) and not KTownTask.in_window(6.5, [18, 30]) and not KTownPlaces.in_window(2.0, [8, 17]))
	var spots := [Vector2(0, 0), Vector2(1, 0), Vector2(5, 0)]
	var taken := {}
	var s1 := KTownPlaces.spot_nearest_free(spots, taken, Vector2(0.9, 0), "a")
	var s2 := KTownPlaces.spot_nearest_free(spots, taken, Vector2(0.9, 0), "b")
	ok("7c: the nearest free spot, one person a spot", s1 == 1 and s2 == 0 and str(taken[1]) == "a")
	KTownPlaces.spot_nearest_free(spots, taken, Vector2.ZERO, "c")
	ok("7c (neg): every spot held gives -1", KTownPlaces.spot_nearest_free(spots, taken, Vector2.ZERO, "d") == -1)
	var reg := KTownPlaces.new()
	reg.beds_open_shifts(["h", "h"], ["N", "D", "E"])
	var got := [reg.bed_take_shift("h", "N"), reg.bed_take_shift("h", "N"), reg.bed_take_shift("h", "D")]
	ok("7c: a bed is dealt once a shift", got == [0, 1, 0], str(got))
	ok("7c (neg): a shift's beds run out", reg.bed_take_shift("h", "N") == -1)
	var pr := KTownPlaces.new()
	for i in range(40):
		pr.add({"id": "m%d" % i, "acts": ["BUY"], "hours": [0, 24], "door": Vector2(float(i % 8) * 90.0, float(i / 8) * 90.0)})
	var line := pr.nearest_with("BUY", Vector2(400, 170), 12.0)
	pr.use_grid(160.0)
	var grid := pr.nearest_with("BUY", Vector2(400, 170), 12.0)
	ok("7c: the gridded nearest is the line's nearest", line != "" and grid == line, "%s %s" % [line, grid])
	var not_it := pr.nearest_with("BUY", Vector2(400, 170), 12.0, func(id: String) -> bool: return id != line)
	ok("7c (neg): ok() turns the nearest down", not_it != "" and not_it != line)
	ok("7c: stacked pairs, flat and 3D", KTownPlaces.stacked([Vector2(0, 0), Vector2(0.3, 0), Vector2(3, 0)]) == 1
		and KTownPlaces.stacked([Vector3(0, 0, 0), Vector3(0, 3, 0.1)]) == 0)
	var ppl := [{"job": "WORK", "at": "w", "end": 0.0, "eff": 0.5}, {"job": "WORK", "at": "w", "end": 0.0, "eff": 1.5}, {"job": "WORK", "at": "w", "end": 99.0, "eff": 1.0}]
	var pw := KTownWork.present_weighted(ppl, 10.0, "WORK", {"act": "job", "place": "at", "t1": "end"}, func(c: Dictionary) -> float: return float(c["eff"]))
	ok("7c: hands weighed, under the host's keys, the walker not yet there", absf(float(pw.get("w", 0.0)) - 2.0) < 1e-6, str(pw))
	var b := KTownCarry.book()
	KTownCarry.want(b, "S", "A", "salt", 20.0)
	KTownCarry.want(b, "T", "A", "salt", 10.0)
	var wt := KTownCarry.want(b, "S", "B", "tea", 5.0, {"kind": "caravan", "cv": "cv1"})
	ok("7c: the index reads the same sums", absf(KTownCarry.promised_from(b, "S", "salt") - 20.0) < 1e-6 and absf(KTownCarry.coming_into(b, "A", "salt") - 30.0) < 1e-6)
	KTownCarry.drop(b, KTownCarry.want_of(b, "1"))
	ok("7c (neg): a dropped want leaves the sums", absf(KTownCarry.coming_into(b, "A", "salt") - 10.0) < 1e-6 and KTownCarry.promised_from(b, "S", "salt") == 0.0)
	ok("7c: a caravan kind takes a caravan want", KTownCarry.KINDS.has("caravan") and KTownCarry.can_take(KTownCarry.carrier("caravan", "cv1"), wt))
	KTownCarry.take_up(wt, 4.0)
	ok("7c: what a carrier has coming aboard", absf(KTownCarry.coming_to_carrier(b, "cv", "cv1") - 4.0) < 1e-6 and KTownCarry.coming_to_carrier(b, "cv", "cv2") == 0.0)
	var rw: Dictionary = KTownCarry.want_of(b, "2")
	KTownCarry.reroute(b, rw, "Z")
	ok("7c: a rerouted want counts at its new end, not its old", absf(KTownCarry.coming_into(b, "Z", "salt") - 10.0) < 1e-6 and KTownCarry.coming_into(b, "A", "salt") == 0.0)
	KTownCarry.reroute(b, rw, "A")
	var doors := {"S": Vector2(100, 0), "T": Vector2(60, 0)}
	var door_of := func(id: String) -> Vector2: return doors[id]
	var walk := func(_h: Vector2, from: String) -> float: return 10.0 if from == "S" else 500.0
	var c1: Dictionary = KTownCarry.claim(b, Vector2.ZERO, door_of, "", "p1", {}, {"dist": walk})
	ok("7c: claim by the walk, not the line", str(c1.get("from", "")) == "S", str(c1))
	var c2: Dictionary = KTownCarry.claim(b, Vector2.ZERO, door_of, "", "p2", {}, {"max_d": 50.0})
	ok("7c (neg): nothing within max_d", c2.is_empty())
	var c3: Dictionary = KTownCarry.claim(b, Vector2.ZERO, door_of, "", "p3", {}, {"ok": func(w: Dictionary) -> bool: return str(w["g"]) == "salt"})
	ok("7c: ok() keeps a porter to its beat", str(c3.get("g", "")) == "salt" and str(c3.get("from", "")) == "T", str(c3))
	var sb := KTownCarry.book()
	KTownCarry.standing(sb, "S", "A", "salt", 30.0)
	var key := KTownCarry.order_key("S", "A", "salt")
	ok("7c (neg): a standing want still asked is not closed", not KTownCarry.close_if_done(sb, key))
	(KTownCarry.want_of(sb, key) as Dictionary)["kg"] = 0.2
	ok("7c: a standing want done is closed", KTownCarry.close_if_done(sb, key) and KTownCarry.want_of(sb, key).is_empty())
