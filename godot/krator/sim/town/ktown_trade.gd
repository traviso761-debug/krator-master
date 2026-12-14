extends RefCounted
## Trade between towns nobody is watching (ktown_abstract.gd), by carrier: the rule of core/simulation/77-sim-6-trade.js
## (a route between towns, a carrier on it, goods loaded where they are over their cover and landed where they are
## short), for a settlement that takes it as an option (Xanadu's towns; Skywatch's own caravans are driven by its sim).
## A carrier holds what its kilograms and cubic metres allow (godot/krator/CARGO.md); its trip takes its days; the goods
## are in neither town while it is under way, and the books of both say so (exported at the start, imported at the end).
## Deterministic: no draws.
##
##   const KTownTrade := preload("res://krator/sim/town/ktown_trade.gd")
##   var route := KTownTrade.new({"a": town_a, "b": town_b, "goods": ["rice", "salt"], "cap_kg": 4000, "cap_m3": 8,
##       "days": 2.0, "keep": 1.5})
##   route.hour(minute)   # each hour: a carrier at a town unloads, loads and sets off
##
## Loading: of each good the far town will be short of before the next load (under `keep` days of its use plus the
## round trip) and this town has over `keep` days of its own, the most it can spare toward the far town's want, the shortest of cover first, as far as the carrier
## holds. Landing: as far as the far town's stores have room; the rest rides back (and is counted in `unlanded`).

var a = null
var b = null
var goods: Array = []
var cap_kg: float = 4000.0
var cap_m3: float = 8.0
var days: float = 2.0
var keep: float = 1.5
var at: String = "a"                 # where the carrier is, or "road"
var dest: String = "b"
var arrive: float = -1.0
var hold: Dictionary = {}            # good -> units aboard
var trips: int = 0
var carried: Dictionary = {}         # good -> units landed, both ways
var unlanded: Dictionary = {}        # good -> units the far town had no room for


func _init(o: Dictionary) -> void:
	a = o["a"]
	b = o["b"]
	goods = o.get("goods", [])
	cap_kg = float(o.get("cap_kg", cap_kg))
	cap_m3 = float(o.get("cap_m3", cap_m3))
	days = float(o.get("days", days))
	keep = float(o.get("keep", keep))


func _town(k: String):
	return a if k == "a" else b


func _use_a_day(t, g: String, minute: float) -> float:
	var r: Dictionary = t.books.rate(g, minute, ["used", "short"])
	return float(r["used"]) + float(r["short"])


func _room(g: String) -> float:
	var kg: float = 0.0
	var m3: float = 0.0
	for h: Variant in hold:
		var gd: Dictionary = a.goods.get(h, {})
		kg += float(hold[h]) * float(gd.get("kg", 0.0))
		m3 += float(hold[h]) * float(gd.get("m3", 0.0))
	var gd2: Dictionary = a.goods.get(g, {})
	var r: float = INF
	if float(gd2.get("kg", 0.0)) > 0.0:
		r = minf(r, maxf(0.0, cap_kg - kg) / float(gd2["kg"]))
	if float(gd2.get("m3", 0.0)) > 0.0:
		r = minf(r, maxf(0.0, cap_m3 - m3) / float(gd2["m3"]))
	return r


func hour(minute: float) -> void:
	if at == "road":
		if minute < arrive:
			return
		at = dest
		var here = _town(at)
		for g: Variant in hold.keys():
			var n: float = here.land(str(g), float(hold[g]), minute)
			carried[g] = float(carried.get(g, 0.0)) + n
			hold[g] = float(hold[g]) - n
			if float(hold[g]) > 1e-6:
				unlanded[g] = float(unlanded.get(g, 0.0)) + float(hold[g])
			else:
				hold.erase(g)
	var src = _town(at)
	var far_k: String = "b" if at == "a" else "a"
	var far = _town(far_k)
	var wants: Array = []
	for gv: Variant in goods:
		var g: String = str(gv)
		var fu: float = _use_a_day(far, g, minute)
		var want: float = (keep + 2.0 * days) * fu - far.available(g)   # to the next load: the round trip and its cover
		var spare: float = src.available(g) - keep * _use_a_day(src, g, minute)
		if want > 0.0 and spare > 0.0:
			wants.append([far.available(g) / maxf(fu, 1e-9), g, minf(want, spare)])
	wants.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) < float(y[0]) or (float(x[0]) == float(y[0]) and str(x[1]) < str(y[1])))
	for w: Array in wants:
		var n: float = minf(float(w[2]), _room(str(w[1])))
		if n > 1e-6:
			hold[w[1]] = float(hold.get(w[1], 0.0)) + src.draw(str(w[1]), n, minute)
	at = "road"
	dest = far_k
	arrive = minute + days * 1440.0
	trips += 1
