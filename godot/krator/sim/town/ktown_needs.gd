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
