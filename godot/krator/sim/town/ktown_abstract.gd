extends RefCounted
## A town nobody is watching: its people, trades and stores kept as books, at the abstract level of
## core/simulation/77-sim-7-lod.js (a worker counts at its job by its rota, no one walks, nothing is drawn, no random
## draws), on the same town rules as a watched one: its stores hold what their kilograms and cubic metres allow
## (godot/krator/CARGO.md), its workshops are governed (ktown_govern.gd), its perishables rot (ktown_spoil.gd), its
## days are booked (ktown_books.gd), its prices follow its stock (ktown_money.gd). Goods leave and arrive only by a
## carrier the watched town drives (Skywatch's royal caravan draws its load here and lands its cargo here).
## Jimjam, the Raja's seat, is the first (Skywatch's sw_sim_layer.gd JIMJAM).
##
##   const KTownAbstract := preload("res://krator/sim/town/ktown_abstract.gd")
##   var jj := KTownAbstract.new(spec)
##   jj.hour(minute, hrs)            # each hour: the trades work, the people use
##   jj.night(minute)                # each midnight: the perishables rot, prices move
##   jj.available("rice") -> n       jj.draw("rice", n) -> got       jj.land("almanacs", n) -> landed (what the stores had room for)
##
## spec: {id, name, people, goods: {good: {kg, m3}}, store: {cap_kg, cap_m3}, stock: {good: n},
##   trades: {name: {workers, shift, out: {good: a worker-hour}, in: {good: a worker-hour}}},
##   use: {good: a person a day}, spoil: {good: share a night}, govern: {cfg}, policy: {good: {min, target, max}}}

const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
const KTownSpoil := preload("res://krator/sim/town/ktown_spoil.gd")
const KTownMoney := preload("res://krator/sim/town/ktown_money.gd")
const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")

var id: String = ""
var name: String = ""
var people: int = 0
var goods: Dictionary = {}
var cap_kg: float = INF
var cap_m3: float = INF
var stock: Dictionary = {}
var trades: Dictionary = {}
var use: Dictionary = {}
var spoil: Dictionary = {}
var policy: Dictionary = {}
var books := KTownBooks.new(3)
var governor = null
var rate_k: Dictionary = {}          # trade -> the governor's multiplier on its full rate
var rel: Dictionary = {}             # good -> its price over the usual
var overflow: Dictionary = {}        # good -> what a trade made or a carrier brought that the stores had no room for (an error the sim must not make)


func _init(spec: Dictionary) -> void:
	id = str(spec.get("id", ""))
	name = str(spec.get("name", id))
	people = int(spec.get("people", 0))
	goods = spec.get("goods", {})
	var st: Dictionary = spec.get("store", {})
	cap_kg = float(st.get("cap_kg", INF))
	cap_m3 = float(st.get("cap_m3", INF))
	stock = (spec.get("stock", {}) as Dictionary).duplicate()
	trades = spec.get("trades", {})
	use = spec.get("use", {})
	spoil = spec.get("spoil", {})
	policy = spec.get("policy", {})
	governor = KTownGovern.new(spec.get("govern", {}))


func held_kg() -> float:
	var n: float = 0.0
	for g: Variant in stock:
		n += float(stock[g]) * float((goods.get(g, {}) as Dictionary).get("kg", 0.0))
	return n


func held_m3() -> float:
	var n: float = 0.0
	for g: Variant in stock:
		n += float(stock[g]) * float((goods.get(g, {}) as Dictionary).get("m3", 0.0))
	return n


## the units of a good the stores have room for: their kilograms and their cubic metres, whichever is less
func room(g: String) -> float:
	var gd: Dictionary = goods.get(g, {})
	var kg: float = float(gd.get("kg", 0.0))
	var m3: float = float(gd.get("m3", 0.0))
	var r: float = INF
	if kg > 0.0:
		r = minf(r, maxf(0.0, cap_kg - held_kg()) / kg)
	if m3 > 0.0:
		r = minf(r, maxf(0.0, cap_m3 - held_m3()) / m3)
	return r


func available(g: String) -> float:
	return float(stock.get(g, 0.0))


func _put(g: String, n: float) -> float:
	var k: float = minf(n, room(g))
	if k < n - 1e-9:
		overflow[g] = float(overflow.get(g, 0.0)) + (n - k)
	if k > 0.0:
		stock[g] = float(stock.get(g, 0.0)) + k
	return k


func _take(g: String, n: float) -> float:
	var k: float = minf(n, float(stock.get(g, 0.0)))
	if k > 0.0:
		stock[g] = float(stock[g]) - k
	return k


## taken by a carrier for elsewhere -> what it got
func draw(g: String, n: float, minute: float) -> float:
	var k: float = _take(g, n)
	books.add("exported", g, k, minute)
	return k


## landed from a carrier -> what the stores took (the rest stays with the carrier)
func land(g: String, n: float, minute: float) -> float:
	var k: float = minf(n, room(g))
	if k > 0.0:
		stock[g] = float(stock.get(g, 0.0)) + k
	books.add("imported", g, k, minute)
	return k


## an hour: each trade's workers on shift make by the governor's rate, as far as their inputs and the stores' room
## allow; the people use theirs, what is not there booked short
func hour(minute: float, hrs: float = 1.0) -> void:
	var hr: float = fposmod(minute / 60.0, 24.0)
	for t: Variant in trades:
		var tr: Dictionary = trades[t]
		if not KTownRota.on_shift(str(tr.get("shift", "day")), hr):
			continue
		var hands: float = float(tr.get("workers", 0)) * float(KTownRota.WEEK - 1) / float(KTownRota.WEEK)   # each its day off
		var f: float = hands * float(rate_k.get(t, 1.0)) * hrs
		var ins: Dictionary = tr.get("in", {})
		var outs: Dictionary = tr.get("out", {})
		for i: Variant in ins:
			var need: float = float(ins[i]) * f
			if need > 1e-9 and float(stock.get(i, 0.0)) < need:
				books.add("short", str(i), need - float(stock.get(i, 0.0)), minute)
				f *= float(stock.get(i, 0.0)) / need
		for o: Variant in outs:
			var want: float = float(outs[o]) * f
			if want > 1e-9:
				f *= minf(1.0, room(str(o)) / want)
		if f <= 1e-9:
			continue
		for i2: Variant in ins:
			books.add("used", str(i2), _take(str(i2), float(ins[i2]) * f), minute)
		for o2: Variant in outs:
			books.add("made", str(o2), _put(str(o2), float(outs[o2]) * f), minute)
	for g: Variant in use:
		var want_u: float = float(use[g]) * float(people) / 24.0 * hrs
		var got: float = _take(str(g), want_u)
		books.add("used", str(g), got, minute)
		if want_u - got > 1e-9:
			books.add("short", str(g), want_u - got, minute)
	var recipes: Dictionary = {}
	var inputs: Dictionary = {}
	for t2: Variant in trades:
		var o_m: Dictionary = trades[t2].get("out", {})
		recipes[t2] = {"out": o_m.keys()}
		var o_sum: float = 0.0
		for o3: Variant in o_m:
			o_sum += float(o_m[o3])
		for o4: Variant in o_m:
			var q: Dictionary = inputs.get(o4, {})
			for i3: Variant in (trades[t2].get("in", {}) as Dictionary):
				q[i3] = float(trades[t2]["in"][i3]) / maxf(o_sum, 1e-9)
			inputs[o4] = q
	rate_k = governor.look(minute, books, recipes, inputs, func(g2: Variant) -> float: return float(stock.get(g2, 0.0)), policy)


## midnight: the perishables rot; prices move toward the stock's cover
func night(minute: float) -> void:
	var rot: Dictionary = KTownSpoil.night([stock], spoil, {"whole": false})
	for g: Variant in rot:
		books.add("spoiled", str(g), float(rot[g]), minute)
	KTownMoney.scarcity(governor.view, rel)


## what a good costs here over the usual (dear when short of its cover)
func price_rel(g: String) -> float:
	return float(rel.get(g, 1.0))


## a summary for a HUD or a test
func report() -> Dictionary:
	return {"id": id, "name": name, "people": people, "stock": stock.duplicate(), "held_kg": held_kg(), "held_m3": held_m3(),
		"cap_kg": cap_kg, "cap_m3": cap_m3, "rates": rate_k.duplicate(), "prices": rel.duplicate(), "overflow": overflow.duplicate(),
		"governed": governor.view.duplicate(true)}
