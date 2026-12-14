extends RefCounted
## Unrest from a settlement's happiness pool: the rules of core/simulation/77-sim-6-unrest.js (PLAN-MONEY.md M6) for a
## Godot town (Loj Twenny first: loj_twenny/lt_sim_layer.gd). Plain data; no draws but a hash; the host applies what it
## returns (it holds the people, the works and the books).
##
##   const KTownUnrest := preload("res://krator/sim/town/ktown_unrest.gd")
##   var U := KTownUnrest.new(cfg)
##   var ev: Array = U.midnight(day, pool, short, ask)   # each midnight
##     pool   {"all": mean happiness, <class>: mean, ...}   (the host's KTownNeeds over its people)
##     short  {good: kg the town lacked yesterday}
##     ask    Callable(goods: Dictionary) -> {good: kg sent}: the faction's other settlements' answer to a shipment (the host
##            books it imported here and exported there)
##   -> events: {kind: "stage", key, from, to} | {kind: "demand", id, key(s), what: "goods"|"ruler", goods} |
##      {kind: "answer", id, granted, sent} | {kind: "mood", keys, n, days, why} | {kind: "strike", key, days, share} |
##      {kind: "treason", key}
##
## THE POOL. Each midnight each key's (all, or a class's) LEVEL eases toward the day's pool over `smooth` days, and its
## STAGE is the deepest whose line the level is under: calm, grumble (50), demand (40), strike (30), treason (20); a stage
## eases back only once the level is `hyst` points over its line.
## DEMANDS: one at a time, for every key at demand or worse, none made in the last `demand.every` days: a SHIPMENT of the
## goods the town fell short of (the host's `ask` answers the next midnight: granted when `grant` of what was asked came)
## else A NEW RULER (the host's `ruler` Callable(demand) -> true when granted: Loj Twenny's loj elects a new steward by show
## of hands). Granted, the asking keys are cheered (`granted.n` points, fading over its days); refused, angrier.
## STRIKES: a key at strike or worse, a demand refused in the last `strike.after` days: its works held `strike.days` by
## `strike.share` of its people. TREASON: logged (the host decides what it means).

const STAGES := ["calm", "grumble", "demand", "strike", "treason"]
const DEFAULTS := {"smooth": 5.0, "hyst": 5.0, "stages": {"grumble": 50.0, "demand": 40.0, "strike": 30.0, "treason": 20.0},
	"demand": {"goods": 2, "days": 5.0, "every": 5, "grant": 0.4, "granted": {"n": -10.0, "days": 10.0}, "refused": {"n": 5.0, "days": 10.0}},
	"strike": {"after": 5, "share": 0.5, "days": 1}}
var cfg: Dictionary = {}
var ruler: Callable = Callable()
var level := {}          # key -> eased pool
var stage := {}          # key -> stage name
var demands: Array = []  # [{id, day, keys, what, goods, answer: "" | "granted" | "refused", sent}]
var strikes: Array = []  # [{day, key, days, share}]
var events: Array = []   # every event, with its day
var _open := {}          # the demand awaiting its answer
var _seq := 0


func _init(o: Dictionary = {}, p_ruler: Callable = Callable()) -> void:
	cfg = DEFAULTS.duplicate(true)
	for k: Variant in o:
		cfg[k] = o[k]
	ruler = p_ruler


func _line(s: String) -> float:
	return float((cfg["stages"] as Dictionary).get(s, -INF))


func _stage_of(key: String, lv: float) -> String:
	var cur := str(stage.get(key, "calm"))
	var deep := "calm"
	for s: String in STAGES.slice(1):
		if lv < _line(s):
			deep = s
	# easing back: only past the line by the hysteresis
	var ci := STAGES.find(cur)
	var di := STAGES.find(deep)
	if di < ci:
		var keep := cur
		for i in range(ci, di, -1):
			if lv >= _line(STAGES[i]) + float(cfg["hyst"]):
				keep = STAGES[i - 1]
			else:
				break
		return keep
	return deep


func midnight(day: int, pool: Dictionary, short: Dictionary, ask: Callable) -> Array:
	var out: Array = []
	var k := 1.0 / maxf(1.0, float(cfg["smooth"]))
	for key_v: Variant in pool:
		var key := str(key_v)
		var v := float(pool[key_v])
		level[key] = v if not level.has(key) else float(level[key]) + (v - float(level[key])) * k
		var s := _stage_of(key, float(level[key]))
		if s != str(stage.get(key, "calm")):
			out.append({"kind": "stage", "key": key, "from": str(stage.get(key, "calm")), "to": s, "level": snappedf(float(level[key]), 0.1)})
		stage[key] = s
	var D: Dictionary = cfg["demand"]
	# the answer to yesterday's demand
	if not _open.is_empty():
		var dm: Dictionary = _open
		_open = {}
		var granted := false
		if str(dm["what"]) == "goods":
			var sent: Dictionary = ask.call(dm["goods"]) if ask.is_valid() else {}
			var want := 0.0
			var got := 0.0
			for g: Variant in (dm["goods"] as Dictionary):
				want += float((dm["goods"] as Dictionary)[g])
				got += float(sent.get(g, 0.0))
			dm["sent"] = sent
			granted = want > 0.0 and got >= float(D["grant"]) * want
		else:
			granted = ruler.is_valid() and bool(ruler.call(dm))
		dm["answer"] = "granted" if granted else "refused"
		out.append({"kind": "answer", "id": dm["id"], "what": dm["what"], "granted": granted, "sent": dm.get("sent", {})})
		var M: Dictionary = D["granted"] if granted else D["refused"]
		out.append({"kind": "mood", "keys": dm["keys"], "n": float(M["n"]), "days": float(M["days"]), "why": "the demand %s" % dm["answer"]})
	# a new demand: every key at demand or worse, none in the last `every` days
	var askers: Array = []
	for key2: Variant in stage:
		if STAGES.find(str(stage[key2])) >= STAGES.find("demand"):
			askers.append(str(key2))
	var last_day := -9999
	for d_v: Variant in demands:
		last_day = maxi(last_day, int((d_v as Dictionary)["day"]))
	if not askers.is_empty() and day - last_day >= int(D["every"]):
		_seq += 1
		var goods := {}
		var ranked: Array = short.keys()
		ranked.sort_custom(func(a: Variant, b: Variant) -> bool: return float(short[a]) > float(short[b]))
		for g2: Variant in ranked.slice(0, int(D["goods"])):
			goods[g2] = float(short[g2]) * float(D["days"])
		var dm2 := {"id": "demand.%d" % _seq, "day": day, "keys": askers, "what": "goods" if not goods.is_empty() else "ruler", "goods": goods, "answer": ""}
		demands.append(dm2)
		_open = dm2
		out.append({"kind": "demand", "id": dm2["id"], "keys": askers, "what": dm2["what"], "goods": goods})
	# strikes: a key at strike or worse with a demand refused within `after` days
	var S: Dictionary = cfg["strike"]
	for key3: Variant in stage:
		if STAGES.find(str(stage[key3])) < STAGES.find("strike") or str(key3) == "all":
			continue
		var refused := false
		for d2_v: Variant in demands:
			var d2: Dictionary = d2_v
			var ks: Array = d2["keys"]
			if str(d2["answer"]) == "refused" and day - int(d2["day"]) <= int(S["after"]) and (ks.has(str(key3)) or ks.has("all")):
				refused = true
		if refused:
			var st := {"kind": "strike", "day": day, "key": str(key3), "days": int(S["days"]), "share": float(S["share"])}
			strikes.append(st)
			out.append(st)
		if str(stage[key3]) == "treason":
			out.append({"kind": "treason", "key": str(key3)})
	for e_v: Variant in out:
		var e: Dictionary = (e_v as Dictionary).duplicate()
		e["day"] = day
		events.append(e)
	return out


func report() -> Dictionary:
	return {"level": level.duplicate(), "stage": stage.duplicate(), "demands": demands.duplicate(true), "strikes": strikes.duplicate(true),
		"events": events.size()}
