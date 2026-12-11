extends RefCounted
## A settlement's working week: shifts, the hours each sleeps, the day each has off, and the roles' 24-hour schedules.
## The rules of core/simulation/77-sim-0-core.js (SIM.sched) and 77-sim-3-actors.js (SIM.weekday, SIM.schedOf: a role's
## named schedules and week, an actor's day off and aliases), with Skywatch's shifts as the default table, for any town
## (Skywatch; Xanadu next). Plain data; nothing here touches a node.
##
##   const KTownRota := preload("res://krator/sim/town/ktown_rota.gd")
##   KTownRota.on_shift("early", 9.5)            -> true: 06:00 to 15:00
##   KTownRota.asleep("night", 11.0)             -> true: a night worker sleeps by day
##   KTownRota.rest_day(idx)                     -> the weekday this worker has off (a rota: each its own)
##   KTownRota.sched([[0, "SLEEP"], [6, "WORK"], [18, "EAT"], [22, "SLEEP"]])  -> 24 hourly activities
##   KTownRota.sched_of(actor, role, minute)     -> the 24 hours it follows that day

const WEEK := 7

## shift -> [from, to] hours (to past midnight wraps)
const SHIFTS := {
	"day": [7.0, 16.5],
	"early": [6.0, 15.0],
	"market": [7.5, 18.0],
	"late": [11.5, 22.5],
	"night": [19.5, 5.0],
}
## shift -> [from, to] sleeping hours (the default: the night's)
const SLEEP := {
	"default": [22.2, 5.6],
	"night": [9.0, 16.5],
}


static func window(shift: String, table: Dictionary = SHIFTS) -> Vector2:
	var w: Array = table.get(shift, table.get("day", [7.0, 16.5]))
	return Vector2(float(w[0]), float(w[1]))


static func in_window(hr: float, win: Vector2) -> bool:
	if win.x <= win.y:
		return hr >= win.x and hr < win.y
	return hr >= win.x or hr < win.y


static func on_shift(shift: String, hr: float, table: Dictionary = SHIFTS) -> bool:
	return in_window(hr, window(shift, table))


static func asleep(shift: String, hr: float, table: Dictionary = SLEEP) -> bool:
	var w: Array = table.get(shift, table["default"])
	return in_window(hr, Vector2(float(w[0]), float(w[1])))


## the weekday a worker has off: spread through the week so the town never all rests at once
static func rest_day(idx: int, salt: int = 1) -> int:
	return posmod(idx * 3 + salt, WEEK)


static func weekday(minute: float) -> int:
	return posmod(int(floor(minute / 1440.0)), WEEK)


## SIM.sched: [[hour, ACT], ...] -> 24 hourly activities (each span holds till the next; the last wraps to the first)
static func sched(spans: Array) -> Array:
	if spans.size() == 24 and spans[0] is String:
		return spans.duplicate()
	if spans.is_empty():
		push_error("KTownRota.sched: empty schedule")
		return []
	var out: Array = []
	out.resize(24)
	var a: Variant = spans[spans.size() - 1][1]
	for h: int in range(24):
		for sp: Variant in spans:
			if int(sp[0]) == h:
				a = sp[1]
		out[h] = a
	return out


## SIM.schedOf: an actor's own `sched`, else its role's: with a `week` of named `scheds`, that weekday's, its `off`
## day's `off` schedule, and its `alias` of one schedule for another
static func sched_of(actor: Dictionary, role: Dictionary, minute: float) -> Variant:
	if actor.get("sched") != null:
		return actor["sched"]
	if role.is_empty():
		return null
	if role.get("week") != null and role.get("scheds") != null:
		var d: int = weekday(minute)
		var k: Variant = role["week"][d]
		var sc: Dictionary = role["scheds"]
		if actor.get("off") != null and int(actor["off"]) == d and sc.has("off"):
			k = "off"
		var al: Variant = actor.get("alias")
		if al is Dictionary and (al as Dictionary).has(k) and sc.has(al[k]):
			k = al[k]
		return sc.get(k, role.get("sched"))
	return role.get("sched")


## what the schedule says now
static func act_at(s: Array, minute: float) -> Variant:
	return s[int(floor(fposmod(minute, 1440.0) / 60.0))] if s.size() == 24 else null
