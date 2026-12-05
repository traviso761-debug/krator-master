extends RefCounted
## KCrime: crime and punishment for a Godot host, the twin of core/simulation/77-sim-6-crime.js (proved on the isle
## demo: settlements/isle-demo/src/15-isle-tune.js, `crime`). The same rules and the same numbers:
##   seen      the odds a crime is seen: base + perWitness a witness + guard a guard among them, times `night` in the
##             night hours, at most max. (A host that draws its people asks who has it in sight instead, and calls
##             offence() with seen true: an embodied witness sees or does not.)
##   arrest    on an alarm the nearest guard on duty within `reach` m arrests with base x (1 - d / reach)
##   jail      the arrested are held `days` (`resist` of them resist: `resistDays`); what they stole goes back
## and one thing more, for a world with a player in it: standing. Every faction holds the player (or whoever) at a
## standing, 0 at first; an offence against it that one of its own sees costs standing by its kind (COST), and the
## host reads the standing for what its people do about it.
##   const KCrime := preload("res://krator/crime.gd")
##   var law := KCrime.new(seed)
##   law.seen_odds(witnesses, guards, hour)                # 0..1, for a host with no sight of its own
##   law.offence("theft", "player", "jimjam", true)        # -> {seen, cost, standing}: standing lost if seen
##   law.arrest_odds(metres_to_guard)                      # 0..1
##   law.arrest("player", "theft", minute, odds)           # -> {arrested, days, resisted}
##   law.held("player", minute)                            # -> true while held
## Every roll is a hash of the seed, the offender and the minute (the JS's own hash): nothing draws from a random
## stream, so a day replays the same.

const DAY := 1440.0
const KParams := preload("res://krator/sim/kparams.gd")
## the Sim master's table (crime.seen, crime.arrest, crime.jail: core/simulation/params), the isle demo's numbers.
## A host's override of reach or the sentence is a ledger entry (godot-crime-reach, godot-jail-days), not a default.
static var DEFAULTS: Dictionary = {
	"seen": KParams.value("crime.seen"),
	"arrest": KParams.value("crime.arrest"),
	"jail": KParams.value("crime.jail"),
}
## standing lost when one of the faction sees it
const COST := {"loot_body": 6.0, "theft": 10.0, "assault": 20.0, "resist": 15.0, "escape": 5.0}
const KIND := {"pickpocket": 1, "burglary": 2, "assault": 3, "theft": 4, "loot_body": 5, "resist": 6, "escape": 7}

var seed: int = 20261102
var cfg: Dictionary = {}
var standing: Dictionary = {}        # "<who>|<faction>" -> -100..100
var held_until: Dictionary = {}      # who -> {until, crime, days, resisted}
var events: Array = []               # [{kind, who, faction, crime, m, ...}], newest last
var stats: Dictionary = {"seen": 0, "unseen": 0, "arrested": 0, "escaped": 0, "resisted": 0}


func _init(p_seed: int = 20261102, p_cfg: Dictionary = {}) -> void:
	seed = p_seed
	cfg = DEFAULTS.duplicate(true)
	for k: String in p_cfg:
		if cfg.has(k) and p_cfg[k] is Dictionary:
			(cfg[k] as Dictionary).merge(p_cfg[k] as Dictionary, true)
		else:
			cfg[k] = p_cfg[k]


## the JS's hash, on 32-bit integers: 0..1
static func hash01(parts: Array) -> float:
	var h := 0x2545F491
	for p_v: Variant in parts:
		h = _imul(h ^ (int(p_v) & 0xFFFFFFFF), 0x85EBCA6B)
		h ^= h >> 13
		h = _imul(h, 0xC2B2AE35)
		h ^= h >> 16
	return float(h & 0xFFFFFFFF) / 4294967296.0


static func _imul(a: int, b: int) -> int:
	a &= 0xFFFFFFFF
	b &= 0xFFFFFFFF
	# 32-bit multiply, low word (as Math.imul): by halves, so nothing overflows 64 bits
	return ((a & 0xFFFF) * b + ((((a >> 16) & 0xFFFF) * b) << 16)) & 0xFFFFFFFF


static func key_of(s: String) -> int:
	var h := 2166136261
	for i in range(s.length()):
		h = ((h ^ s.unicode_at(i)) * 16777619) & 0xFFFFFFFF
	return h


## the odds a crime is seen (for a host that does not draw who is looking)
func seen_odds(witnesses: int, guards: int, hour: float) -> float:
	var s: Dictionary = cfg["seen"]
	var p: float = float(s["base"]) + float(s["perWitness"]) * float(witnesses) + float(s["guard"]) * float(guards)
	var nh: Array = s["nightHours"]
	var night: bool = (hour >= float(nh[0]) or hour < float(nh[1])) if float(nh[0]) > float(nh[1]) else (hour >= float(nh[0]) and hour < float(nh[1]))
	if night:
		p *= float(s["night"])
	return minf(float(s["max"]), p)


func standing_of(faction: String, who: String = "player") -> float:
	return float(standing.get(who + "|" + faction, 0.0))


func add_standing(faction: String, delta: float, who: String = "player") -> float:
	var v := clampf(standing_of(faction, who) + delta, -100.0, 100.0)
	standing[who + "|" + faction] = v
	return v


## an offence against a faction. Seen by one of its own (or its guard), it costs the offender standing with it.
## -> {seen, cost, standing}
func offence(kind: String, who: String, faction: String, seen: bool, minute: float = 0.0, n: int = 1) -> Dictionary:
	stats["seen" if seen else "unseen"] = int(stats["seen" if seen else "unseen"]) + 1
	var cost := 0.0
	if seen:
		cost = float(COST.get(kind, 8.0)) * float(maxi(1, n))
		add_standing(faction, -cost, who)
	var e := {"kind": "crime", "crime": kind, "who": who, "faction": faction, "seen": seen, "m": minute, "cost": cost}
	_note(e)
	return {"seen": seen, "cost": cost, "standing": standing_of(faction, who)}


## the odds the guard who comes makes the arrest, by how far off he was when the alarm went up
func arrest_odds(d_m: float) -> float:
	var a: Dictionary = cfg["arrest"]
	if d_m > float(a["reach"]):
		return 0.0
	return float(a["base"]) * (1.0 - d_m / float(a["reach"]))


## the guard has come up with the offender. `resisting`: the offender fights it (else `jail.resist` of them do, by
## the hash). -> {arrested, days, resisted}; arrested, the offender is held until then
func arrest(who: String, kind: String, minute: float, odds: float, resisting: Variant = null, faction: String = "") -> Dictionary:
	var j: Dictionary = cfg["jail"]
	if hash01([seed, 917, key_of(who), int(minute), int(KIND.get(kind, 9))]) >= odds:
		stats["escaped"] = int(stats["escaped"]) + 1
		_note({"kind": "escape", "who": who, "crime": kind, "m": minute})
		return {"arrested": false, "days": 0.0, "resisted": false}
	var res: bool = bool(resisting) if resisting != null else hash01([seed, 919, key_of(who), int(minute)]) < float(j["resist"])
	var days: float = float(j["resistDays"]) if res else float(j["days"])
	if res:
		stats["resisted"] = int(stats["resisted"]) + 1
		if faction != "":
			add_standing(faction, -float(COST["resist"]), who)
	stats["arrested"] = int(stats["arrested"]) + 1
	held_until[who] = {"until": minute + days * DAY, "crime": kind, "days": days, "resisted": res, "since": minute}
	_note({"kind": "arrest", "who": who, "crime": kind, "days": days, "resisted": res, "m": minute})
	return {"arrested": true, "days": days, "resisted": res}


func held(who: String, minute: float) -> bool:
	return held_until.has(who) and minute < float((held_until[who] as Dictionary)["until"])


## let go, their time served (or let off): -> true if they were held
func release(who: String, minute: float) -> bool:
	if not held_until.has(who):
		return false
	_note({"kind": "release", "who": who, "m": minute})
	held_until.erase(who)
	return true


func _note(e: Dictionary) -> void:
	events.append(e)
	if events.size() > 4000:
		events = events.slice(events.size() - 3000)


func report() -> Dictionary:
	return {"standing": standing.duplicate(), "held": held_until.duplicate(true), "stats": stats.duplicate(), "events": events.size()}
