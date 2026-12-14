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
