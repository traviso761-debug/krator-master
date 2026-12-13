extends RefCounted
## A settlement's meetings on their calendar: the rules of settlements/loj-twenny/src/40-lt-sim.js (LTS.MEETINGS: the
## loj meeting every week, the Big Meeting once a year) for a Godot town (Loj Twenny first: loj_twenny/lt_sim_layer.gd).
## Plain data; the host calls its people and counts the hands.
##
##   const KTownMeetings := preload("res://krator/sim/town/ktown_meetings.gd")
##   var M := KTownMeetings.new([{id, name, day, every, hour, hours, cheer, days}], call_min)
##   var due: Dictionary = M.call_due(minute)   # each game minute: {} or the meeting to call now (call_min before it sits)
##   var sit: Dictionary = M.sitting(minute)    # the meeting sitting now, or {}
##   M.hands(minute, n)                         # the hands counted while it sits (the most is kept)
##
## A meeting falls on `day` and every `every` days after, at `hour`, for `hours`. Its CALL goes out `call_min` game minutes
## before it sits, so a walk at the drawn pace (KGamePace's 1x: some 3 m a game minute) reaches the hall in time from the
## far end of the town; when two fall due together the first listed (the Big Meeting) is held. `cheer` points off
## unhappiness fading over `days` (KTownNeeds.add_mod) is the host's to apply to those called.

var list: Array = []
var call_min := 120.0
var held: Array = []          # [{id, name, day, call, start, until, called, hands}]


func _init(p_list: Array = [], p_call_min: float = 120.0) -> void:
	list = p_list
	call_min = p_call_min


## the meeting that falls at the absolute game minute `m` (its start), or {}
func falls_at(m: float) -> Dictionary:
	if int(m) % 60 != 0:
		return {}
	var day := int(floor(m / 1440.0))
	var h := int(fposmod(m / 60.0, 24.0))
	for M_v: Variant in list:
		var M: Dictionary = M_v
		if h != int(M["hour"]) or day < int(M["day"]) or (day - int(M["day"])) % maxi(1, int(M["every"])) != 0:
			continue
		return M
	return {}


## the meeting to call at minute `m` (its start call_min later), once; {} when none
func call_due(m: float) -> Dictionary:
	var start := floorf(m) + call_min
	var M := falls_at(start)
	if M.is_empty():
		return {}
	for r_v: Variant in held:
		if float((r_v as Dictionary)["start"]) == start:
			return {}
	var rec := {"id": str(M["id"]), "name": str(M["name"]), "day": int(floor(start / 1440.0)), "call": floorf(m), "start": start,
		"until": start + float(M["hours"]) * 60.0, "called": 0, "hands": 0, "cheer": float(M.get("cheer", 0.0)), "days": float(M.get("days", 0.0))}
	held.append(rec)
	return rec


func sitting(m: float) -> Dictionary:
	if held.is_empty():
		return {}
	var r: Dictionary = held.back()
	return r if m >= float(r["call"]) and m < float(r["until"]) else {}


func hands(m: float, n: int) -> void:
	var r := sitting(m)
	if not r.is_empty() and m >= float(r["start"]):
		r["hands"] = maxi(int(r["hands"]), n)


func report() -> Array:
	return held.duplicate(true)
