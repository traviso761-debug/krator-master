extends RefCounted
## A settlement's production governor: how hard each workshop works, so a town makes what it uses and keeps a few
## days' cover, not a heap of what nobody wants. The rule of core/simulation/77-sim-6-govern.js (an order-up-to rule
## with its supply line: Sterman's Beer Game, Towill's IOBPCS), written for a town that keeps its stock in real
## containers and moves it on carriers (Skywatch; Xanadu next): the host says what it holds and where its goods go, and
## sets each workshop's rate to what this gives back.
##
##   const KTownGovern := preload("res://krator/sim/town/ktown_govern.gd")
##   var gov := KTownGovern.new({"cover": 3, "ti": 1.5, "alpha": 0.3, "min": 0.3, "max": 1.5})
##   var k: Dictionary = gov.look(minute, books, recipes, inputs, position)     # each hour
##   for id in k: recipe[id].per_hr = recipe[id].per_hr_full * k[id]
##
## For each good the town makes: its DEMAND a day is its use and its unmet draws over the books' window, plus what it
## sent away (or, if more, what the other towns its trade carries it to want: `elsewhere`, and the buyers set to take a
## day: `buys`), plus what the goods made from it here want of it (their demand less what was made of them, times the
## inputs). Its SUPPLY LINE (`position`) is what the town holds of it in its stores and on its carriers toward its
## stores, not what its households have put by. Wanted output a day = demand + alpha (target - supply line) / ti, the
## target `cover` days of demand or the shelf stock `least[good]` kept with no demand, whichever is more; over what the
## town makes of it at the full rate (made a day over the multiplier it was made at, both smoothed over `smooth` days),
## clamped to [min (or minBy[good]), max]; a good never made yet asks for `max` only when it is wanted. A workshop of
## several goods runs at the rate its most wanted good asks for (none wanted: the lowest of its goods' floors). For the
## first day, while there is no history, every workshop runs at its full rate, unless every good it makes has its shelf
## stock already held: then at its floor. A stockpile `policy` ({good: {min, target, max}}) floors, replaces or caps
## the target; at `max` the good's makers stop.
## Deterministic: no draws. Plain data; nothing here touches a node.

const DEFAULTS := {"every": 60, "cover": 3.0, "ti": 1.5, "alpha": 0.3, "min": 0.3, "max": 1.5, "smooth": 2.0,
	"minBy": {}, "least": {}, "buys": {}, "exported": true}

var cfg: Dictionary = {}
var last: Dictionary = {}            # recipe id -> the multiplier it was last set
var est: Dictionary = {}             # good -> {made, k, last}: made a day and its multiplier, smoothed
var view: Dictionary = {}            # good -> {use, pos, cap, mult, target}: the last look, for the HUD and the tests
var t0: float = -1.0                 # the minute of the first look (its first day runs at the full rates)


func _init(o: Dictionary = {}) -> void:
	cfg = DEFAULTS.duplicate(true)
	for k: Variant in o:
		cfg[k] = o[k]


func _demand(books, g: String, minute: float, inputs: Dictionary, made_by: Dictionary, elsewhere: Callable, memo: Dictionary) -> float:
	if memo.has(g):
		return float(memo[g])
	memo[g] = 0.0
	var r: Dictionary = books.rate(g, minute, ["used", "short", "exported"])
	var want: float = float(elsewhere.call(g)) if elsewhere.is_valid() else 0.0
	var sent: float = float(r["exported"]) if bool(cfg["exported"]) else 0.0
	var dem: float = float(r["used"]) + float(r["short"]) + maxf(sent, want + float((cfg["buys"] as Dictionary).get(g, 0.0)))
	for o: Variant in inputs:
		var q: Dictionary = inputs[o]
		if not q.has(g) or not made_by.has(o):
			continue
		dem += (_demand(books, str(o), minute, inputs, made_by, elsewhere, memo) - float(books.rate(str(o), minute, ["made"])["made"])) * float(q[g])
	dem = maxf(0.0, dem)
	memo[g] = dem
	return dem


## one look. `books`: the town's KTownBooks. `recipes`: {id: {out: [goods]}}. `inputs`: {good: {input: units a unit}}.
## `position`: Callable(good) -> the supply line. `policy`: {good: {min, target, max}}. `elsewhere`: Callable(good) ->
## what the towns its trade carries the good to want of it a day. -> {recipe id: its multiplier on the full rate}
func look(minute: float, books, recipes: Dictionary, inputs: Dictionary, position: Callable, policy: Dictionary = {}, elsewhere: Callable = Callable()) -> Dictionary:
	if t0 < 0.0:
		t0 = minute
	var a: float = float(cfg["every"]) / (1440.0 * float(cfg["smooth"]))
	var first: bool = minute - t0 < 1440.0
	var memo: Dictionary = {}
	var want: Dictionary = {}
	var wanted: Dictionary = {}
	var lows: Dictionary = {}
	var made_by: Dictionary = {}
	for id: Variant in recipes:
		for g: Variant in recipes[id]["out"]:
			if not made_by.has(g):
				made_by[g] = []
			(made_by[g] as Array).append(id)
	var least: Dictionary = cfg["least"]
	var min_by: Dictionary = cfg["minBy"]
	for gv: Variant in made_by:
		var g: String = str(gv)
		var made_tot: float = float((books.total["made"] as Dictionary).get(g, 0.0))
		if not est.has(g):
			est[g] = {"made": 0.0, "k": 0.0, "last": made_tot}
		var st: Dictionary = est[g]
		var k0: float = 0.0
		for id: Variant in made_by[g]:
			k0 += float(last.get(id, 1.0))
		k0 /= float((made_by[g] as Array).size())
		var dm: float = (made_tot - float(st["last"])) * 1440.0 / float(cfg["every"])
		st["last"] = made_tot
		st["made"] = float(st["made"]) + a * (dm - float(st["made"]))
		st["k"] = float(st["k"]) + a * (k0 - float(st["k"]))
		var use: float = _demand(books, g, minute, inputs, made_by, elsewhere, memo)
		var pos: float = float(position.call(g))
		var cap: float = float(st["made"]) / float(st["k"]) if float(st["k"]) > 0.0 else 0.0
		var pol: Dictionary = policy.get(g, {})
		var target: float = float(pol["target"]) if pol.get("target") != null else maxf(float(cfg["cover"]) * use, maxf(float(least.get(g, 0.0)), float(pol.get("min", 0.0))))
		if pol.get("max") != null and target > float(pol["max"]):
			target = float(pol["max"])
		var out: float = use + float(cfg["alpha"]) * (target - pos) / float(cfg["ti"])
		var full: bool = pol.get("max") != null and pos >= float(pol["max"])
		var lo: float = float(min_by[g]) if min_by.has(g) else float(cfg["min"])
		var m: float = out / cap if cap > 0.0 else (float(cfg["max"]) if out > 0.0 else lo)
		want[g] = maxf(lo, minf(float(cfg["max"]), m))
		if full:
			want[g] = 0.0
			lo = 0.0
		wanted[g] = out > 0.0 and not full
		lows[g] = lo
		view[g] = {"use": use, "pos": pos, "cap": cap, "mult": want[g], "target": target}
	var res: Dictionary = {}
	for id: Variant in recipes:
		var outs: Array = recipes[id]["out"]
		var k: float = 1.0
		if first:
			var shelved: bool = not outs.is_empty()
			for g: Variant in outs:
				if not least.has(g) or float(view[g]["pos"]) < float(least[g]):
					shelved = false
			if shelved:
				k = INF
				for g: Variant in outs:
					k = minf(k, float(lows[g]))
		else:
			k = 0.0
			for g: Variant in outs:
				if bool(wanted[g]) and float(want[g]) > k:
					k = float(want[g])
			if k == 0.0:
				k = INF
				for g: Variant in outs:
					k = minf(k, float(lows[g]))
		if k == INF:
			k = 1.0
		last[id] = k
		res[id] = k
	return res
