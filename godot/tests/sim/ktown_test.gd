extends SceneTree
## The town sim modules (krator/sim/town/): the day books, the production governor, spoilage and keeping.
##   godot --headless --path godot --script res://tests/sim/ktown_test.gd

const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")
const KTownFacing := preload("res://krator/sim/town/ktown_facing.gd")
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
	_facing()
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


## a spot each, and none that is somebody's
func _places() -> void:
	var t := KTownPlaces.new()
	var quay := {"spots": [Vector2(0, 0), Vector2(1, 0), Vector2(2, 0), Vector2(3, 0)], "taken": {}}      # the first two are its work
	var well := {"spots": [Vector2(9, 9)], "taken": {}}
	ok("places: who come one after another each have a spot, the first that is free", t.claim("ann", quay) == Vector2(0, 0) and t.claim("bo", quay) == Vector2(1, 0) and quay["taken"] == {0: "ann", 1: "bo"}, str(quay["taken"]))
	t.leave("ann")
	ok("places: one who comes for company has none of those before", t.claim("cy", quay, 2) == Vector2(2, 0) and quay["taken"] == {1: "bo", 2: "cy"}, str(quay["taken"]))
	ok("places: who has one keeps it, though one before it is free", t.claim("bo", quay) == Vector2(1, 0) and t.claim("cy", quay) == Vector2(2, 0) and quay["taken"].size() == 2, str(quay["taken"]))
	ok("places: ... and gives it up where they may not have it", t.claim("bo", quay, 2) == Vector2(3, 0) and quay["taken"] == {2: "cy", 3: "bo"}, str(quay["taken"]))
	ok("places: whether one who comes finds room", t.room(quay) and not t.room(quay, 2) and t.room(well), str(quay["taken"]))
	ok("places: who goes elsewhere leaves the spot to the next", t.claim("cy", well) == Vector2(9, 9) and t.claim("di", quay, 2) == Vector2(2, 0), str(quay["taken"]))
	ok("places: at a full place there is none, and who asked has what they had", not t.room(well) and t.claim("di", well) == Vector2.INF and quay["taken"][2] == "di" and well["taken"] == {0: "cy"}, str([quay["taken"], well["taken"]]))
	t.leave("cy")
	t.leave("cy")
	ok("places: ... until somebody leaves it", t.claim("di", well) == Vector2(9, 9) and quay["taken"] == {3: "bo"}, str([quay["taken"], well["taken"]]))

	var r: Array = KTownPlaces.rounds([[10.0, 5.0, 2], [20.0, 5.0, 3], [30.0, 5.0, 5]])
	var gaps: Array = [[0, 1], [2, 3], [3, 4], [4, 2], [5, 6], [9, 5]].map(func(k: Array) -> float: return (r[k[0]] as Vector2).distance_to(r[k[1]]))
	ok("places: in a round each stands a pace from the next", r.size() == 10 and gaps.all(func(d: float) -> bool: return is_equal_approx(d, KTownPlaces.PACE)), str(gaps))
	ok("places: ... about its middle", ((r[2] + r[3] + r[4]) / 3.0 as Vector2).distance_to(Vector2(20, 5)) < 1e-4, str(r))
