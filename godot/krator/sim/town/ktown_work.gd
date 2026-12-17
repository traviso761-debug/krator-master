extends RefCounted
## Work: posts, the hands present at them scaling what a works makes, the governor's rate, and the inputs on hand
## (RECONCILE.md section 5, step 6; Esper's `_produce_hour` first). Plain data, pure rules: the host keeps its places, its
## recipes and its books, and calls these for the hour's batches.
##
##   const KTownWork := preload("res://krator/sim/town/ktown_work.gd")
##   var present := KTownWork.hands_present(p["workers"], _cit, id, clock_min)
##   var batches := per_hour * KTownWork.rate(gov_k, id, govern_enabled) * KTownWork.crew_share(present, p["posts"])
##   batches = KTownWork.inputs_limit(rc["in"], p["stock"], batches, ["water"], short)
##
## A works makes only with its hands there (I7, I3): a hand counts once arrived at its post and at WORK (`hands_present`,
## or `present_by_place` over the whole town). Its share of the full rate is the hands over the posts, at most one
## (`crew_share`). The governor's multiplier sets the rate (`rate`). The inputs on hand cut the batches pro rata
## (`inputs_limit`, Esper and Battered Port: each short input in turn; `inputs_cap`, Erewhon: the scarcest input).

## the hands at work at `pid` now: of its workers' ids (`cit_of(id) -> Dictionary`), those at WORK at the place, arrived
static func hands_present(worker_ids: Array, cit_of: Callable, pid: String, now: float, act: String = "WORK") -> int:
	var present := 0
	for cid: Variant in worker_ids:
		var c: Dictionary = cit_of.call(str(cid))
		if not c.is_empty() and str(c["act"]) == act and str(c["place"]) == pid and now >= float(c["t1"]):
			present += 1
	return present


## the hands at work by place over the whole town: {place id: n}
static func present_by_place(citizens: Array, now: float, act: String = "WORK") -> Dictionary:
	var present := {}
	for c_v: Variant in citizens:
		var c: Dictionary = c_v
		if str(c["act"]) == act and now >= float(c["t1"]):
			present[str(c["place"])] = int(present.get(str(c["place"]), 0)) + 1
	return present


## the share of the full rate the hands present make: present over the posts, at most one
static func crew_share(present: float, posts: Variant) -> float:
	return minf(1.0, float(present) / maxf(1.0, float(posts)))


## the governor's multiplier for a place (1 with no governor, or it switched off)
static func rate(gov_k: Dictionary, pid: String, enabled: bool = true) -> float:
	return float(gov_k.get(pid, 1.0)) if enabled else 1.0


## the batches the inputs on hand allow: each input short of what the batches need (past `least`) cuts them pro rata, in
## turn; the goods in `skip` are drawn as used (a well, a leat); what was wanted and not had goes into `short` when given.
## `by_ratio` multiplies by have / need (Skywatch's arithmetic) where the default is batches x have / need (Esper's)
static func inputs_limit(ins: Dictionary, stock: Dictionary, batches: float, skip: Array = [], short: Variant = null,
		least: float = 0.0, by_ratio: bool = false) -> float:
	for g_v: Variant in ins.keys():
		var g: String = str(g_v)
		if g in skip:
			continue
		var need: float = float(ins[g]) * batches
		if need > least and float(stock.get(g, 0.0)) < need:
			if by_ratio:
				if short is Dictionary:
					(short as Dictionary)[g] = float((short as Dictionary).get(g, 0.0)) + (need - float(stock.get(g, 0.0)))
				batches *= (float(stock.get(g, 0.0)) / need)
			else:
				if short is Dictionary:
					(short as Dictionary)[g] = float((short as Dictionary).get(g, 0.0)) + need - float(stock.get(g, 0.0))
				batches = batches * float(stock.get(g, 0.0)) / need
	return batches


## Erewhon's and Longsong's form: the share of a full make (`per` batches) the scarcest input allows, at most `scale`
## (a need at or under `skip_below` is not counted; a need is divided as at least `least`)
static func inputs_cap(ins: Dictionary, stock: Dictionary, per: float, scale: float, least: float = 1e-6, skip_below: float = -1.0) -> float:
	for g: String in ins.keys():
		var need := float(ins[g]) * per
		if need <= skip_below:
			continue
		if float(stock.get(g, 0.0)) < need:
			scale = minf(scale, float(stock.get(g, 0.0)) / maxf(need, least))
	return scale
