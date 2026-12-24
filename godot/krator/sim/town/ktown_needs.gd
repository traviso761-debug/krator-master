extends RefCounted
## A settlement's need meters with traits, happiness, its bands and loyalty: the rules of core/simulation/77-sim-6-needs.js
## (Loj Twenny's tuning: settlements/loj-twenny/src/40-lt-sim.js LTS.NEEDS), for a Godot town that keeps its people as
## Dictionaries (Loj Twenny first: loj_twenny/lt_sim_layer.gd; any town can take it).
##
##   const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
##   var N := KTownNeeds.new(cfg)                    # cfg as DEFAULTS (rates a game hour, fills a game hour, traits ...)
##   N.init_person(c, seed)                          # its trait and opening meters (by a hash: no draws)
##   N.advance(c, minutes, act, labour, role_rate)   # the meters rise, the activity fills them
##   N.meal(c, kind)                                 # an event: a meal eaten ("full" or "single"), a drink
##   N.happiness(c) / N.band(c) / N.efficiency(c)    # 0..100, its band's label, the band's efficiency at work
##   N.add_mod(c, n, days, why, minute)              # an unhappiness modifier (+ angrier, - cheered), fading over its days
##
## THE METERS. A person's `nd` holds a PRESSURE a meter, 0 (met) to 100 (unmet), rising `rate[m]` points a game hour (times
## the person's trait and role), and by the labour of its work (`work[m]` x labour an hour). An activity fills its meters
## (`fill[ACT][m]` points an hour); a meal is an event (`meal` points off at once). `c.needs[m]` is the meter's
## SATISFACTION 1 - pressure / 100, the shape the Skywatch-rules audits read (a meal is the eat meter rising).
## HAPPINESS = 100 - the weighted mean pressure - the modifiers; hunger past `vital.eat` caps it (pain x the excess).
## Its BAND (content, uneasy, unhappy, restless) sets the person's efficiency at work; LOYALTY eases toward happiness
## over `loyalty.tau` game minutes. Deterministic; plain data; nothing here touches a node.
##
## THE SATISFACTION METERS AND MEALS (static: Esper's family, the same keys and rates in Esper, Battered Port and Erewhon;
## RECONCILE.md step 6). A person's `needs[m]` runs 1 (met) down to 0 at `SPAN[m]` game minutes from full (`decay` at a rate
## a minute, `drain` by the span: each town's own arithmetic kept, so its numbers do not move); `low` and `pressing` say
## which want comes first; a meal is eaten from a larder, a pail or a bag of food, a meal's kg at a time (`eat_from`,
## `food_kg`), and a purchase is bounded by the shelf, the buyer's strength and purse (`buy_kg`).

const DEFAULTS := {
	"list": ["eat", "drink", "sleep", "company", "wash", "voice"],
	"rate": {"eat": 3.0, "drink": 3.6, "sleep": 4.2, "company": 2.0, "wash": 1.2, "voice": 0.3},
	"fill": {},
	"work": {"eat": 1.5, "sleep": 0.6},
	"weight": {"eat": 1.5, "drink": 1.2, "sleep": 1.3, "company": 1.0, "wash": 0.7, "voice": 1.0},
	"traits": {},
	"meal": {"full": {"eat": 55.0, "drink": 40.0}, "single": {"eat": 40.0, "drink": 40.0}, "drink": {"drink": 60.0}},
	"bands": [{"label": "content", "min": 70.0, "eff": 1.0}, {"label": "uneasy", "min": 50.0, "eff": 0.92},
		{"label": "unhappy", "min": 30.0, "eff": 0.8}, {"label": "restless", "min": 0.0, "eff": 0.65}],
	"loyalty": {"tau": 4320.0, "start": 70.0},
	"vital": {"eat": 60.0},
	"pain": 1.5,
	"init": {},
}
var cfg: Dictionary = {}
var traits_list: Array = []


func _init(o: Dictionary = {}) -> void:
	cfg = DEFAULTS.duplicate(true)
	for k: Variant in o:
		cfg[k] = o[k]
	traits_list = (cfg["traits"] as Dictionary).keys()
	traits_list.sort()


static func _h(a: int, b: int, c: int) -> float:
	var x := (a * 73856093) ^ (b * 19349663) ^ (c * 83492791)
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(absi(x) % 100000) / 100000.0


## a person's trait and opening meters, from its seed (no draws)
func init_person(c: Dictionary, seed: int) -> void:
	if not traits_list.is_empty():
		c["trait"] = str(traits_list[int(floor(_h(seed, 1, 0) * traits_list.size())) % traits_list.size()])
	var nd := {}
	var init: Dictionary = cfg["init"]
	var i := 0
	for m: String in cfg["list"]:
		var r: Array = init.get(m, [5.0, 30.0])
		nd[m] = float(r[0]) + (float(r[1]) - float(r[0])) * _h(seed, 2, i)
		i += 1
	c["nd"] = nd
	c["mods"] = []
	c["loyalty"] = float((cfg["loyalty"] as Dictionary).get("start", 70.0))
	_sync(c)


func _mult(c: Dictionary, m: String, role_rate: Dictionary) -> float:
	var k := float(role_rate.get(m, 1.0))
	var tr: Dictionary = (cfg["traits"] as Dictionary).get(str(c.get("trait", "")), {})
	return k * float(tr.get(m, 1.0))


## `minutes` of `act` at `labour` (0..1 when at work): the meters rise and the activity fills them; loyalty eases
func advance(c: Dictionary, minutes: float, act: String, labour: float, role_rate: Dictionary = {}) -> void:
	var nd: Dictionary = c["nd"]
	var hrs := minutes / 60.0
	var fill: Dictionary = (cfg["fill"] as Dictionary).get(act, {})
	var work: Dictionary = cfg["work"]
	for m: String in cfg["list"]:
		var up := float((cfg["rate"] as Dictionary).get(m, 0.0)) * _mult(c, m, role_rate) + float(work.get(m, 0.0)) * labour
		nd[m] = clampf(float(nd[m]) + (up - float(fill.get(m, 0.0))) * hrs, 0.0, 100.0)
	var tau := float((cfg["loyalty"] as Dictionary).get("tau", 4320.0))
	c["loyalty"] = float(c["loyalty"]) + (happiness(c) - float(c["loyalty"])) * minf(1.0, minutes / tau)
	_sync(c)


## a meal ("full": food of the diet, "single": one food alone) or a drink, eaten now
func meal(c: Dictionary, kind: String) -> void:
	var nd: Dictionary = c["nd"]
	var M: Dictionary = (cfg["meal"] as Dictionary).get(kind, {})
	for m: String in M:
		if nd.has(m):
			nd[m] = maxf(0.0, float(nd[m]) - float(M[m]))
	_sync(c)


## the satisfaction view the audits read: needs[m] = 1 - pressure / 100
func _sync(c: Dictionary) -> void:
	if not c.has("needs"):
		c["needs"] = {}
	var n: Dictionary = c["needs"]
	for m: String in (c["nd"] as Dictionary):
		n[m] = 1.0 - float((c["nd"] as Dictionary)[m]) / 100.0


## an unhappiness modifier: n points (+ angrier, - cheered), fading to nothing over `days`
func add_mod(c: Dictionary, n: float, days: float, why: String, minute: float) -> void:
	(c["mods"] as Array).append({"n": n, "t0": minute, "t1": minute + days * 1440.0, "why": why})


func _mods(c: Dictionary, minute: float) -> float:
	var s := 0.0
	var keep: Array = []
	for m_v: Variant in (c.get("mods", []) as Array):
		var m: Dictionary = m_v
		if minute >= float(m["t1"]):
			continue
		keep.append(m)
		s += float(m["n"]) * (float(m["t1"]) - minute) / maxf(1.0, float(m["t1"]) - float(m["t0"]))
	c["mods"] = keep
	return s


func happiness(c: Dictionary, minute: float = -1.0) -> float:
	var nd: Dictionary = c["nd"]
	var ws := 0.0
	var s := 0.0
	for m: String in cfg["list"]:
		var w := float((cfg["weight"] as Dictionary).get(m, 1.0))
		ws += w
		s += w * float(nd[m])
	var h := 100.0 - s / maxf(ws, 1e-6)
	for m2: String in (cfg["vital"] as Dictionary):
		var lim := float((cfg["vital"] as Dictionary)[m2])
		var over := float(nd.get(m2, 0.0)) - lim
		if over > 0.0:
			h = minf(h, 100.0 - lim - over * float(cfg["pain"]))
	if minute >= 0.0:
		h -= _mods(c, minute)
	return clampf(h, 0.0, 100.0)


func band(c: Dictionary, minute: float = -1.0) -> Dictionary:
	var h := happiness(c, minute)
	for b_v: Variant in (cfg["bands"] as Array):
		if h >= float((b_v as Dictionary)["min"]):
			return b_v
	return (cfg["bands"] as Array).back()


func efficiency(c: Dictionary, minute: float = -1.0) -> float:
	return float(band(c, minute)["eff"])


## the meters' census over people (by a key Callable -> String, "" left out): {key: {n, mean: {m}, met: {m: share <= 30},
## happy, bands: {label: n}}}
func census(people: Array, key_of: Callable, minute: float) -> Dictionary:
	var out := {}
	for c_v: Variant in people:
		var c: Dictionary = c_v
		var k := str(key_of.call(c))
		if k == "":
			continue
		if not out.has(k):
			out[k] = {"n": 0, "mean": {}, "met": {}, "happy": 0.0, "bands": {}}
		var r: Dictionary = out[k]
		r["n"] = int(r["n"]) + 1
		for m: String in cfg["list"]:
			(r["mean"] as Dictionary)[m] = float((r["mean"] as Dictionary).get(m, 0.0)) + float((c["nd"] as Dictionary)[m])
			if float((c["nd"] as Dictionary)[m]) <= 30.0:
				(r["met"] as Dictionary)[m] = int((r["met"] as Dictionary).get(m, 0)) + 1
		r["happy"] = float(r["happy"]) + happiness(c, minute)
		var bl := str(band(c, minute)["label"])
		(r["bands"] as Dictionary)[bl] = int((r["bands"] as Dictionary).get(bl, 0)) + 1
	for k2: Variant in out:
		var r2: Dictionary = out[k2]
		var n := maxf(1.0, float(r2["n"]))
		for m2: Variant in (r2["mean"] as Dictionary):
			(r2["mean"] as Dictionary)[m2] = snappedf(float((r2["mean"] as Dictionary)[m2]) / n, 0.1)
		r2["happy"] = snappedf(float(r2["happy"]) / n, 0.1)
	return out


# ---------------------------------------------------------------- satisfaction meters and meals (static)

const KEYS := ["eat", "drink", "sleep", "social", "rest"]
## game minutes from met to empty
const SPAN := {"eat": 420.0, "drink": 260.0, "sleep": 1080.0, "social": 600.0, "rest": 500.0}
## the fall a game minute (1 / SPAN)
const RATE := {"eat": 1.0 / 420.0, "drink": 1.0 / 260.0, "sleep": 1.0 / 1080.0, "social": 1.0 / 600.0, "rest": 1.0 / 500.0}
## a meter under this is a want that turns a person from what it does (Esper's, Battered Port's, Erewhon's 0.35)
const LOW := 0.35


## the meters fall `rate[m]` a minute over `dtm` minutes, in `keys`' order (none below 0)
static func decay(n: Dictionary, dtm: float, rate: Dictionary = RATE, keys: Array = KEYS) -> void:
	for k: String in keys:
		n[k] = maxf(0.0, float(n[k]) - float(rate[k]) * dtm)


## the meters fall dtm / span[m] over `dtm` minutes, in the span's order (none below 0)
static func drain(n: Dictionary, dtm: float, span: Dictionary = SPAN) -> void:
	for k: String in span:
		n[k] = maxf(0.0, float(n[k]) - dtm / float(span[k]))


static func low(n: Dictionary, k: String, below: float = LOW) -> bool:
	return float(n.get(k, 1.0)) < below


## the first meter in `order` under `below` -> its key ("" none): how a task is chosen from the wants (drink before eat)
static func pressing(n: Dictionary, order: Array = ["drink", "eat"], below: float = LOW) -> String:
	for k: String in order:
		if low(n, k, below):
			return k
	return ""


## the food a larder holds of `foods`, kg
static func food_kg(larder: Dictionary, foods: Array) -> float:
	var q := 0.0
	for g: String in foods:
		q += float(larder.get(g, 0.0))
	return q


## whether eat_from would find a meal: some one of `foods` held at `meal` kg or more. Scraps of three foods that only add up
## to a meal (food_kg) are none: a house sent home to eat on them ate nothing, again and again, and never went to buy
static func has_meal(larder: Dictionary, foods: Array, meal: float) -> bool:
	for g: String in foods:
		if float(larder.get(g, 0.0)) >= meal:
			return true
	return false


## a meal of `meal` kg eaten from the first of `foods` the larder holds a meal of -> the good eaten ("" none). A good left
## at or under `drop_at` leaves the larder (a pail, a bag); a larder keeps its empty jars (the default)
static func eat_from(larder: Dictionary, foods: Array, meal: float, drop_at: float = -1.0) -> String:
	for g: String in foods:
		if float(larder.get(g, 0.0)) >= meal:
			larder[g] = float(larder[g]) - meal
			if float(larder[g]) <= drop_at:
				larder.erase(g)
			return g
	return ""


## what a buyer takes of a food: what it wants, at most the shelf, its strength and what its purse pays for
static func buy_kg(want: float, shelf: float, carry_room: float, purse: float, price: float) -> float:
	var q: float = minf(minf(want, shelf), carry_room)
	return minf(q, purse / maxf(price, 0.01))


# ---------------------------------------------------------------- pressure meters, 0 (met) to 100 (static: Skywatch's)

## the pressures rise `rates[k]` a minute over `dt` minutes, times `scale[k]` where given (drink at work), none past 100;
## the keys in `skip` stay as they are (sleep while asleep)
static func rise(n: Dictionary, rates: Dictionary, dt: float, keys: Array, scale: Dictionary = {}, skip: Array = []) -> void:
	for k: String in keys:
		if k in skip:
			continue
		var r: float = float(rates[k])
		if scale.has(k):
			r *= float(scale[k])
		n[k] = clampf(float(n[k]) + r * dt, 0.0, 100.0)


## an activity eases its pressures `fills[k]` a minute over `dt` minutes, in the table's order (none below 0)
static func relieve(n: Dictionary, fills: Dictionary, dt: float) -> void:
	for k: String in fills:
		n[k] = maxf(0.0, float(n[k]) - float(fills[k]) * dt)


## an event (a meal) takes `amounts[k]` off at once, in the table's order (none below 0)
static func ease(n: Dictionary, amounts: Dictionary) -> void:
	for k: String in amounts:
		n[k] = maxf(0.0, float(n[k]) - float(amounts[k]))


# ---------------------------------------------------------------- meal policies (RECONCILE.md step 7a: the hooks only)
##
## A town says how its people come to be hungry and what a meal is with a MEAL POLICY, a plain record; the task chain
## (`ktown_task.gd`, its "eat" step) asks `hungry` and the host's own "where to eat" policy answers where. Three kinds:
##   "meter"      (Esper, Battered Port, Erewhon) hungry when the eat meter is under `below` (LOW)
##   "pressure"   (Loj Twenny's instance meters in `c.nd`; Skywatch's in `c.needs` with `field`) hungry when the eat
##                pressure (0 met .. 100) is at or over `above`
##   "fed_time"   (Longsong) hungry when `hungry_min` minutes have gone since the person was fed (`c[fed_key]`), or
##                `fed_day_min` when the host says its timetable feeds it today; a meal due within the host's wait is
##                waited for (the host's `meal_soon(c)`), and a try is not repeated within `retry_min` (`c[try_key]`)
##   "store"      (Skywatch) the meal is dishes drawn out of a store: `dishes` in the order tried, `want_n` of them make
##                a full meal, a dish counts when `min_share` of its portion was drawn; `ease_full` and `ease_one` are
##                what a full meal and a single dish take off the pressure meters (`ease`)
## The host passes its own Callables where the policy needs its world: {meal_soon(c) -> bool, fed_today(c) -> bool}.

const MEAL_KINDS := ["meter", "pressure", "fed_time", "store"]


## a meal policy of `kind`, its fields from `opts` over the kind's defaults
static func meal_policy(kind: String, opts: Dictionary = {}) -> Dictionary:
	var p: Dictionary = {"kind": kind}
	match kind:
		"meter":
			p.merge({"key": "eat", "below": LOW})
		"pressure":
			p.merge({"field": "nd", "key": "eat", "above": 50.0})
		"fed_time":
			p.merge({"fed_key": "fed_min", "try_key": "meal_try", "hungry_min": 390.0, "fed_day_min": 840.0, "retry_min": 60.0})
		"store":
			p.merge({"dishes": [], "want_n": 2, "min_share": 0.55, "ease_full": {}, "ease_one": {}})
	p.merge(opts, true)
	return p


## whether the person is hungry now, by its town's policy (a "meter" reads c.needs; a "fed_time" the minutes since fed;
## a "store" policy says nothing of hunger: its town reads its pressure meters, which `ease` fills)
static func hungry(pol: Dictionary, c: Dictionary, now: float, hooks: Dictionary = {}) -> bool:
	match str(pol["kind"]):
		"meter":
			return low(c["needs"], str(pol["key"]), float(pol["below"]))
		"pressure":
			return float((c.get(str(pol["field"]), {}) as Dictionary).get(str(pol["key"]), 0.0)) >= float(pol["above"])
		"fed_time":
			var fed_today: bool = hooks.has("fed_today") and bool((hooks["fed_today"] as Callable).call(c))
			var wait: float = float(pol["fed_day_min"]) if fed_today else float(pol["hungry_min"])
			if now - float(c.get(str(pol["fed_key"]), -1e9)) < wait:
				return false
			if now - float(c.get(str(pol["try_key"]), -1e9)) < float(pol["retry_min"]):
				return false
			return not (hooks.has("meal_soon") and bool((hooks["meal_soon"] as Callable).call(c)))
	return false


## the person was fed now (a "fed_time" policy keeps the minute)
static func fed(pol: Dictionary, c: Dictionary, now: float) -> void:
	if str(pol["kind"]) == "fed_time":
		c[str(pol["fed_key"])] = now


## the minutes since the person was fed (a "fed_time" policy; -1 for the others)
static func since_fed(pol: Dictionary, c: Dictionary, now: float) -> float:
	if str(pol["kind"]) != "fed_time":
		return -1.0
	return now - float(c.get(str(pol["fed_key"]), -1e9))


## a "store" meal: dishes drawn in the policy's order by the host's `draw(good, portion) -> kg got` (out of a mess, its
## warehouses, a stall), each a `portion(good) -> kg`, until `want_n` count -> the number of dishes eaten
static func dishes_from(pol: Dictionary, draw: Callable, portion: Callable, dishes: Array = []) -> int:
	var n := 0
	for g: String in (dishes if not dishes.is_empty() else pol["dishes"]):
		if n >= int(pol["want_n"]):
			break
		var por: float = float(portion.call(g))
		if float(draw.call(g, por)) >= por * float(pol["min_share"]):
			n += 1
	return n


## what a meal of n dishes takes off the pressure meters by a "store" policy ({} for none eaten)
static func meal_ease(pol: Dictionary, n: int) -> Dictionary:
	if n >= int(pol.get("want_n", 2)):
		return pol.get("ease_full", {})
	if n >= 1:
		return pol.get("ease_one", {})
	return {}
