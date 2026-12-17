extends SceneTree
## The town sim modules (krator/sim/town/): the day books and the running ledger, the stores, the production governor,
## spoilage and keeping, the walk graph and the places.
##   godot --headless --path godot --script res://tests/sim/ktown_test.gd

const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")
const KTownStore := preload("res://krator/sim/town/ktown_store.gd")
const KMover := preload("res://krator/kmover.gd")
const KTownWalk := preload("res://krator/sim/town/ktown_walk.gd")
const KTownPlaces := preload("res://krator/sim/town/ktown_places.gd")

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
	_rota()
	_abstract()
	_trade()
	_store()
	_ledger()
	_mover()
	_walk()
	_places()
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
