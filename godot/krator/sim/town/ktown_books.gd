extends RefCounted
## A settlement's goods books by the day: what it made, used, went short of, sent away and took in, per good per day,
## for the rules that read a town's rates (the governor, ktown_govern.gd; prices; trade). The rules of
## core/simulation/77-sim-6-economy.js's day books (E.day), for a town that keeps its own running totals: Skywatch's
## ledger, or Xanadu's, is read as it stands (`observe`), and the books split what moved since the last look into
## the day it moved on. Plain data; nothing here touches a node.
##
##   const KTownBooks := preload("res://krator/sim/town/ktown_books.gd")
##   var books := KTownBooks.new()
##   books.observe(minute, {"made": ledger.made, "used": ledger.consumed, "short": ledger.short, ...})   # each hour
##   books.rate("flour", minute, ["used", "short"])   -> {used: a day, short: a day}
##
## `observe` takes running totals ({kind: {good: n}}); a total that fell (the town reset its ledger) starts again
## from where it is, and nothing of it is booked. `add` books one flow directly, for a town without running totals.

const KINDS: Array[String] = ["made", "used", "short", "exported", "imported", "spoiled"]

var window: int = 3                  # the whole days a rate is taken over (today so far on the first day)
var keep_days: int = 14              # the days kept
var day: Dictionary = {}             # int day -> {kind: {good: n}}
var total: Dictionary = {}           # kind -> {good: n}, booked here since the start
var _mark: Dictionary = {}           # kind -> {good: the running total at the last look}


func _init(p_window: int = 3) -> void:
	window = p_window
	for k: String in KINDS:
		total[k] = {}


func _day_rec(d: int) -> Dictionary:
	if not day.has(d):
		var r: Dictionary = {}
		for k: String in KINDS:
			r[k] = {}
		day[d] = r
	return day[d]


## one flow, booked on the day of `minute`
func add(kind: String, good: String, n: float, minute: float) -> void:
	if n == 0.0 or not total.has(kind):
		return
	var dd: Dictionary = _day_rec(int(floor(minute / 1440.0)))[kind]
	dd[good] = float(dd.get(good, 0.0)) + n
	total[kind][good] = float((total[kind] as Dictionary).get(good, 0.0)) + n


## a town's running totals as they stand: what moved since the last look is booked on the day of `minute`
func observe(minute: float, totals: Dictionary) -> void:
	for k: Variant in totals:
		var kind: String = str(k)
		if not total.has(kind):
			continue
		var cur: Dictionary = totals[k]
		var mk: Dictionary = _mark.get(kind, {})
		for g: Variant in cur:
			var now: float = float(cur[g])
			var was: float = float(mk.get(g, now if not _mark.has(kind) else 0.0))
			if now > was:
				add(kind, str(g), now - was, minute)
			mk[g] = now
		_mark[kind] = mk
	var cut: int = int(floor(minute / 1440.0)) - keep_days
	for d: Variant in day.keys():
		if int(d) < cut:
			day.erase(d)


## the running totals' new start (the town reset them): nothing booked
func rebase(totals: Dictionary) -> void:
	for k: Variant in totals:
		_mark[str(k)] = (totals[k] as Dictionary).duplicate()


## a day's worth of each kind of flow of `good`: over the last `window` whole days, or today so far (past its first
## hour) while there is no whole day yet. The JS's rate (77-sim-6-govern.js)
func rate(good: String, minute: float, kinds: Array, p_window: int = -1) -> Dictionary:
	var w: int = window if p_window < 0 else p_window
	var d: int = int(floor(minute / 1440.0))
	var m: float = fposmod(minute, 1440.0)
	var tot: Dictionary = {}
	var days: float = 0.0
	for k: int in range(maxi(0, d - w), d):
		if day.has(k):
			for kind: Variant in kinds:
				tot[kind] = float(tot.get(kind, 0.0)) + float((day[k][kind] as Dictionary).get(good, 0.0))
			days += 1.0
	if days == 0.0 and day.has(d) and m > 60.0:
		for kind: Variant in kinds:
			tot[kind] = float(tot.get(kind, 0.0)) + float((day[d][kind] as Dictionary).get(good, 0.0))
		days += m / 1440.0
	var out: Dictionary = {}
	for kind: Variant in kinds:
		out[kind] = float(tot.get(kind, 0.0)) / days if days > 0.0 else 0.0
	return out
