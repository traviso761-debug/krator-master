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
## The shared recipe record (`recipe`), its gate (`can_make`) and the work's factor (`work_factor`, taken by `rate`) are
## the hooks of the owner's 2026-12-17 rulings, neutral until the registry gives them their tables.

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


## the field keys a host's citizen records use: act, place, the minute the walk ends (Skywatch: place_id, travel_end_min)
const KEYS := {"act": "act", "place": "place", "t1": "t1"}


## the hands at work by place over a list of people, each weighed by `weight(c) -> float` (1 when not given: Skywatch
## by efficiency x its trade's pace by skill, Loj by efficiency), read through `keys` (KEYS by default) -> {place: sum}
static func present_weighted(people: Array, now: float, act: String = "WORK", keys: Dictionary = KEYS, weight: Callable = Callable()) -> Dictionary:
	var ka: String = keys.get("act", "act")
	var kp: String = keys.get("place", "place")
	var kt: String = keys.get("t1", "t1")
	var out := {}
	for c_v: Variant in people:
		var c: Dictionary = c_v
		if c.is_empty() or str(c.get(ka, "")) != act or now < float(c.get(kt, 0.0)):
			continue
		var pid := str(c.get(kp, ""))
		out[pid] = float(out.get(pid, 0.0)) + (float(weight.call(c)) if weight.is_valid() else 1.0)
	return out


## the share of the full rate the hands present make: present over the posts, at most one
static func crew_share(present: float, posts: Variant) -> float:
	return minf(1.0, float(present) / maxf(1.0, float(posts)))


## the governor's multiplier for a place (1 with no governor, or it switched off), times the work's own factor from the
## worker, the station and the space (`work`: `work_factor`'s inputs; none given, 1: no town's numbers move)
static func rate(gov_k: Dictionary, pid: String, enabled: bool = true, work: Dictionary = {}, table: Dictionary = NEUTRAL) -> float:
	var k: float = float(gov_k.get(pid, 1.0)) if enabled else 1.0
	if not work.is_empty():
		k *= work_factor(work, table)
	return k


# ---------------------------------------------------------------- recipes, the gate and the work's factor (step 7a: the hooks)
##
## THE RULINGS (RECONCILE.md decisions 6 to 14, the owner 2026-12-17): work goes by RECIPE, not by town: the same crop
## or item takes the same time and inputs anywhere, given equal skill, station and tools. A recipe is GATED (can it be
## made here at all: the region knows it, the polity holds its tech, the station has its equipment and tier) and its
## speed is MODIFIED only by the worker's skill, the station's tech tier and power, the light of the space and the
## worker's body mods. A polity's edge is no multiplier of its own: it is more masters (skill) or a higher tech tier.
## Only the shapes are here, with neutral defaults; the tables (the recipes with their region and equipment, the
## polities' techs, the stations' power, the effects) are the shared registry, its own step after 7a.

## the neutral table: every modifier 1 (the registry's table replaces it): `skill` {level: k}, `power` {power: k},
## `tier_step` (k per tier the station is over the recipe's), `dark` (k in an unlit space), `mods` {mod: {trade or act: k}},
## `culture` {cultural tech: k on the workshop it unlocks}
const NEUTRAL := {"skill": {}, "power": {}, "tier_step": 0.0, "dark": 1.0, "mods": {}, "culture": {}}
## the powers a station runs on (decision 11)
const POWERS := ["hand", "beast", "water", "wind", "steam", "petrol", "electric"]


## a shared recipe record: one batch makes `outs` from `ins` (kg) in `minutes` at the base (a journeyman's hands, a
## hand-powered station of the recipe's tier, in good light). opts: trade (the skill it takes), act ("WORK"), tech (the
## tech it needs, "" none: "electronics_2"), tier (the station's least tier), culture_tech (a cultural tech: a regional
## product's, a unique workshop's), region (only made there, "" anywhere), equipment (the station kinds it needs),
## lit (it needs light: true)
static func recipe(id: String, ins: Dictionary, outs: Dictionary, minutes: float, opts: Dictionary = {}) -> Dictionary:
	var rc := {"id": id, "in": ins, "out": outs, "min": minutes, "trade": str(opts.get("trade", "")), "act": str(opts.get("act", "WORK")),
		"tech": str(opts.get("tech", "")), "tier": int(opts.get("tier", 0)), "culture_tech": str(opts.get("culture_tech", "")),
		"region": str(opts.get("region", "")), "equipment": opts.get("equipment", []), "lit": bool(opts.get("lit", true))}
	for k: Variant in opts:
		if not rc.has(k):
			rc[k] = opts[k]
	return rc


## the batches an hour a recipe makes at the base (the hosts' `per_hour`)
static func per_hour(rc: Dictionary) -> float:
	return 60.0 / maxf(float(rc["min"]), 1e-6)


## THE GATE: can this place make this recipe at all -> "" yes, else why not. `place`: {region, techs: [the tech ids its
## polity holds, cultural techs among them], station: {equipment: [kinds], tier, culture_tech, power}}
static func can_make(rc: Dictionary, place: Dictionary) -> String:
	var st: Dictionary = place.get("station", {})
	var techs: Array = place.get("techs", [])
	# (step R1: region and culture_tech take a list, any one of them: mezcal, ranjrum and lacquerware have several)
	var regions := _list(rc.get("region", ""))
	if not regions.is_empty() and not (str(place.get("region", "")) in regions):
		return "region"
	if str(rc.get("tech", "")) != "" and not (str(rc["tech"]) in techs):
		return "tech"
	var cts := _list(rc.get("culture_tech", ""))
	if not cts.is_empty():
		var held := cts.filter(func(ct: String) -> bool: return ct in techs)
		if held.is_empty():
			return "culture_tech"
		if not (str(st.get("culture_tech", "")) in held):
			return "workshop"
	for e: Variant in rc.get("equipment", []):
		if not (e in (st.get("equipment", []) as Array)):
			return "equipment"
	if int(st.get("tier", 0)) < int(rc.get("tier", 0)):
		return "tier"
	return ""


## a field that is one id or a list of them, as a list ("" none)
static func _list(v: Variant) -> Array:
	if v is Array:
		return (v as Array).map(func(x: Variant) -> String: return str(x))
	return [] if str(v) == "" else [str(v)]


## the light of a space (decision 12): indoors a window by day or a light source at any hour; outside, day or a light
## source. `space`: {indoor, windows, light, night}
static func lit(space: Dictionary) -> bool:
	var night := bool(space.get("night", false))
	if bool(space.get("light", false)):
		return true
	if bool(space.get("indoor", false)):
		return not night and int(space.get("windows", 0)) > 0
	return not night


## THE WORK'S FACTOR on a recipe's base rate, from `w`: {recipe, worker: {skill: {trade: level}, mods: [ids], tool:
## crude|common|fine}, station: {tier, power, speed, culture_tech}, space: (as `lit`)}, by `table` (NEUTRAL: 1; the
## registry's `table()`: TECH-TREE.md 3.2, skill x tool x station x power x light x mods). Each factor reads either form:
##   skill   {level: k} (exact level) or {form, a, b}: a + b x level / 100 (the registry's curve, 50 is 1)
##   power   {power: k} (flat) or `gains` {power: gain} with the recipe's `machine` share: 1 / ((1 - m) + m / gain)
##   dark    k for any unlit space, or {lit_general, lit_fine} by the recipe's `fine`; an `outdoor` recipe is lit by day
##           alone (windows count for nothing); the mod "night_vision" waives it
##   tool    {grade: k} by the worker's tool; the station's own `speed` (a wheel spins 3 times a spindle) multiplies
## The station's tiers over the recipe's (`tier_step`, 0 in the registry: a better station states its own speed) and its
## cultural workshop's factor (`culture`) as before; each mod's factor on the recipe's trade or act
static func work_factor(w: Dictionary, table: Dictionary = NEUTRAL) -> float:
	var rc: Dictionary = w.get("recipe", {})
	var wk: Dictionary = w.get("worker", {})
	var st: Dictionary = w.get("station", {})
	var trade: String = str(rc.get("trade", ""))
	var k := 1.0
	var lvl: Variant = (wk.get("skill", {}) as Dictionary).get(trade, null)
	var sk: Dictionary = table.get("skill", {})
	if lvl != null:
		if sk.has("form"):
			k *= float(sk.get("a", 1.0)) + float(sk.get("b", 0.0)) * float(lvl) / 100.0
		else:
			k *= float(sk.get(lvl, 1.0))
	k *= float((table.get("tool", {}) as Dictionary).get(str(wk.get("tool", "common")), 1.0))
	k *= float(st.get("speed", 1.0))
	k *= 1.0 + float(table.get("tier_step", 0.0)) * float(maxi(0, int(st.get("tier", 0)) - int(rc.get("tier", 0))))
	var pw: String = str(st.get("power", "hand"))
	if table.has("gains"):
		var m: float = clampf(float(rc.get("machine", 0.0)), 0.0, 1.0)
		var gain: float = maxf(float((table["gains"] as Dictionary).get(pw, 1.0)), 1e-6)
		k *= 1.0 / ((1.0 - m) + m / gain)
	else:
		k *= float((table.get("power", {}) as Dictionary).get(pw, 1.0))
	if str(st.get("culture_tech", "")) != "":
		k *= float((table.get("culture", {}) as Dictionary).get(str(st["culture_tech"]), 1.0))
	var mods: Array = wk.get("mods", [])
	if bool(rc.get("lit", true)) and w.has("space") and not ("night_vision" in mods):
		var sp: Dictionary = w["space"]
		if bool(rc.get("outdoor", false)):
			sp = {"indoor": false, "night": sp.get("night", false), "light": sp.get("light", false)}
		if not lit(sp):
			var dk: Variant = table.get("dark", 1.0)
			if dk is Dictionary:
				k *= float((dk as Dictionary).get("lit_fine" if bool(rc.get("fine", false)) else "lit_general", 1.0))
			else:
				k *= float(dk)
	for m2: Variant in mods:
		var on: Variant = (table.get("mods", {}) as Dictionary).get(m2, {})
		if on is Dictionary:
			var f: Variant = (on as Dictionary).get(trade, (on as Dictionary).get(str(rc.get("act", "WORK")), 1.0))
			if f is float or f is int:
				k *= float(f)
	return k


## a crew's factor: the sum of each hand's work_factor (TECH-TREE 6.3 item 8: a works with five reads five workers),
## each `w` sharing the recipe, station and space -> the batches an hour over per_hour(rc)
static func crew_factor(rc: Dictionary, workers: Array, station: Dictionary, space: Dictionary, table: Dictionary = NEUTRAL) -> float:
	var k := 0.0
	for wk: Variant in workers:
		var w := {"recipe": rc, "worker": wk, "station": station}
		if not space.is_empty():
			w["space"] = space
		k += work_factor(w, table)
	return k


# ---------------------------------------------------------------- the hold (TECH-TREE 6.3 item 6: a vat, a kiln, the dough's rise)
##
## A recipe's `hold_h`: the batch, its worker-minutes done, then waits that many game hours before its output is there.
## It takes no hands, but it fills a vessel. The host keeps one list a place (`place_hold`, plain records), takes the
## inputs when the batch starts (as for any batch), counts the waiting output toward the place's room (`hold_held`: the
## vat is full) and books the output when it comes due (`hold_due`). Nothing calls these but a host on the registry, so a
## town not on it is unchanged.
##   var now_out := KTownWork.hold_start(p["hold"], rc, batches, clock_min / 60.0)   # {} while it waits; its out when hold_h is 0
##   var due := KTownWork.hold_due(p["hold"], clock_min / 60.0)                        # {good: kg} ready now, taken off the list

## start `batches` of `rc` at game hour `now_h` -> the output to book now ({good: kg}) when the recipe holds nothing
## (`hold_h` 0), else {} and one waiting record {due, out} on `place_hold`
static func hold_start(place_hold: Array, rc: Dictionary, batches: float, now_h: float) -> Dictionary:
	var out := {}
	if batches <= 0.0:
		return out
	for g: Variant in (rc.get("out", {}) as Dictionary):
		out[str(g)] = float(rc["out"][g]) * batches
	var hh: float = float(rc.get("hold_h", 0.0))
	if hh <= 0.0:
		return out
	place_hold.append({"due": now_h + hh, "out": out, "rid": str(rc.get("id", ""))})
	return {}


## the output of every waiting batch due by game hour `now_h`, taken off `place_hold` -> {good: kg}
static func hold_due(place_hold: Array, now_h: float) -> Dictionary:
	var out := {}
	var i := 0
	while i < place_hold.size():
		var b: Dictionary = place_hold[i]
		if float(b["due"]) <= now_h + 1e-9:
			for g: Variant in (b["out"] as Dictionary):
				out[str(g)] = float(out.get(str(g), 0.0)) + float(b["out"][g])
			place_hold.remove_at(i)
		else:
			i += 1
	return out


## what the waiting batches hold, kg and m3 (`kg_m3`: each good's density, `d_default` for one not listed): it counts
## toward the place's room
static func hold_held(place_hold: Array, kg_m3: Dictionary, d_default: float = 500.0) -> Vector2:
	var kg := 0.0
	var m3 := 0.0
	for b_v: Variant in place_hold:
		var o: Dictionary = (b_v as Dictionary)["out"]
		for g: Variant in o:
			kg += float(o[g])
			m3 += float(o[g]) / float(kg_m3.get(str(g), d_default))
	return Vector2(kg, m3)


## a recipe's inputs with each either-or key ("wool|cotton") resolved to the one the stock holds most of (TECH-TREE 6.3
## item 7) -> {good: kg}, for inputs_limit and the booking
static func pick_inputs(ins: Dictionary, stock: Dictionary) -> Dictionary:
	var out := {}
	for k: Variant in ins:
		var opts: PackedStringArray = str(k).split("|")
		var best: String = opts[0]
		for g: String in opts:
			if float(stock.get(g, 0.0)) > float(stock.get(best, 0.0)) + 1e-6:   # (a stock drawn to -1e-14 is empty, not less than none)
				best = g
		out[best] = float(out.get(best, 0.0)) + float(ins[k])
	return out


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
