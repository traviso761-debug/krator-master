extends RefCounted
## KUnrest: a settlement's unrest as a bowl (core/simulation/PLAN-POLITICS.md, section 1). The settlement rests at the
## bottom; the world's shocks and the player push it up the side; its authorities push back in proportion to how far
## up it has gone; how high it sits is its stage (calm, grumble, demand, strike, treason).
##   const KUnrest := preload("res://krator/unrest.gd")
##   var u := KUnrest.new(); u.pushback = 1.4                      # the balance knob, a nation's own
##   u.press("short:rice", 0.3, "no rice to be had", "relief")     # a standing pressure, a day's worth, while it lasts
##   u.lift("short:rice")                                          # the cause is gone
##   u.push(0.2, "the granary burned", "player")                   # one push, the player's
##   u.step(60.0, now_min)                                         # an hour passes
##   for e in u.take_events(): ...                                 # stage changes, a crisis, the authorities' answer
## The rules it keeps:
##  - Pressure carries its source. The world's alone stops short of treason (WORLD_CAP); a stage past it opens only
##    with some of the player's in it, and only the player can take it over the rim (`tipped`).
##  - A standing crisis, not a ruin: at strike and over, it is a crisis with its grievance named (an event for the
##    host to make news of). Left alone it holds; after `crisis_wait_days` the authorities answer on their own terms
##    (relief, pay or a crackdown, by the grievance's remedy), again and again until it has eased.
##  - The push back is proportional: a standing pressure P a day settles at P / pushback. The player can weaken it
##    (`hindered` 0..1: the relief caravan robbed, the garrison bribed); goodwill strengthens it.
## Plain data: nothing here draws from a clock or a random stream. The host does what a stage means in its world.

const STAGES: Array = ["calm", "grumble", "demand", "strike", "treason"]
const STAGE_AT: Array = [0.0, 0.2, 0.4, 0.6, 0.8]
const WORLD_CAP := 0.78           # as far as the world's pressure alone takes it: the top of strike
const DAY := 1440.0
const RELIEF := {"relief": 0.18, "pay": 0.15, "crackdown": 0.22}
const CRACKDOWN_RANKLES := 0.08   # a crackdown leaves a grievance of its own, this much a day
const CRACKDOWN_DAYS := 3.0

var pushback: float = 1.2         # the authorities' pull a day, at the rim
var hindered: float = 0.0         # 0..1: how much of the push back the player has taken away
var goodwill: float = 0.0         # -1..1: the people's regard for their authorities strengthens (or weakens) the pull
var crisis_wait_days: float = 1.0
var auto_answer: bool = true      # false: the host answers (an "answer_due" event; it calls relieve() with its own measure)
var world: float = 0.0            # the world's part of the height
var player: float = 0.0           # the player's part
var presses: Dictionary = {}      # id -> {per_day, label, remedy, source, about, until}
var blame: Dictionary = {}        # id -> {w, label, remedy, source, about}: what the height is made of, fading with it
var crisis: bool = false
var crisis_since: float = -1.0
var last_answer: float = -1.0e12
var tipped: bool = false
var answers: int = 0
var _stage_i: int = 0
var _events: Array = []


func level() -> float:
	return clampf(world + player, 0.0, 1.0)


func stage_index() -> int:
	var lv := level()
	var i := 0
	for k in range(STAGE_AT.size()):
		if lv >= float(STAGE_AT[k]):
			i = k
	return i


func stage() -> String:
	return str(STAGES[stage_index()])


## a standing pressure: `per_day` of height a day while it lasts (set again to change it; 0 lifts it). `remedy` is how
## the authorities would answer it: "relief", "pay" or "crackdown". `until`: the minute it ends of itself (-1: never)
func press(id: String, per_day: float, label: String, remedy: String = "relief", source: String = "world", about: String = "", until: float = -1.0) -> void:
	if per_day <= 0.0:
		presses.erase(id)
		return
	presses[id] = {"per_day": per_day, "label": label, "remedy": remedy, "source": source, "about": about, "until": until}


func lift(id: String) -> void:
	presses.erase(id)


func _add(amount: float, source: String) -> float:
	# the world's part stops at its cap; the player's does not
	if source == "player":
		var room_p: float = maxf(0.0, 1.0 - world - player)
		var got_p: float = minf(amount, room_p)
		player += got_p
		return got_p
	var room: float = maxf(0.0, minf(WORLD_CAP - world, 1.0 - world - player))
	var got: float = minf(amount, room)
	world += got
	return got


func _blame(id: String, amount: float, label: String, remedy: String, source: String, about: String) -> void:
	if amount <= 0.0:
		return
	if not blame.has(id):
		blame[id] = {"w": 0.0, "label": label, "remedy": remedy, "source": source, "about": about}
	var b: Dictionary = blame[id]
	b["w"] = float(b["w"]) + amount
	b["label"] = label


## one push, now
func push(amount: float, label: String, source: String = "world", remedy: String = "crackdown", about: String = "", id: String = "") -> float:
	var got := _add(maxf(0.0, amount), source)
	_blame(id if id != "" else ("push:" + label), got, label, remedy, source, about)
	return got


## the heaviest thing the height is made of: {id, label, remedy, source, about, w}; {} at rest
func grievance() -> Dictionary:
	var best: Dictionary = {}
	var best_id := ""
	for id: String in blame:
		var b: Dictionary = blame[id]
		if best.is_empty() or float(b["w"]) > float(best["w"]) or (float(b["w"]) == float(best["w"]) and id < best_id):
			best = b
			best_id = id
	if best.is_empty():
		return {}
	var out := best.duplicate()
	out["id"] = best_id
	return out


## the authorities ease it by a measure ("relief", "pay", "crackdown") or by an amount of their own
func relieve(measure: String, now: float, amount: float = -1.0) -> float:
	var a: float = amount if amount >= 0.0 else float(RELIEF.get(measure, 0.15))
	var lv := world + player
	if lv <= 0.0:
		return 0.0
	var f: float = maxf(0.0, 1.0 - a / lv)
	world *= f
	player *= f
	for id: String in blame:
		(blame[id] as Dictionary)["w"] = float((blame[id] as Dictionary)["w"]) * f
	if measure == "crackdown":
		press("crackdown", CRACKDOWN_RANKLES, "the crackdown", "relief", "world", "", now + CRACKDOWN_DAYS * DAY)
	return a


func take_events() -> Array:
	var e := _events
	_events = []
	return e


func step(dt_min: float, now: float) -> void:
	if dt_min <= 0.0:
		return
	var days: float = dt_min / DAY
	# the push back: in proportion to how far it has gone
	var pull: float = maxf(0.0, pushback * (1.0 - clampf(hindered, 0.0, 1.0)) * (1.0 + clampf(goodwill, -0.6, 1.0)))
	var f: float = exp(-pull * days)
	world *= f
	player *= f
	for id0: String in blame:
		(blame[id0] as Dictionary)["w"] = float((blame[id0] as Dictionary)["w"]) * f
	# the pressures that stand, over the same time (so that a pressure P a day settles at exactly P / pull)
	var span: float = (1.0 - f) / pull if pull > 1e-6 else days
	var gone: Array = []
	for id: String in presses:
		var p: Dictionary = presses[id]
		if float(p["until"]) >= 0.0 and now >= float(p["until"]):
			gone.append(id)
			continue
		var got := _add(float(p["per_day"]) * span, str(p["source"]))
		_blame(id, got, str(p["label"]), str(p["remedy"]), str(p["source"]), str(p["about"]))
	for id2: String in gone:
		presses.erase(id2)
	var dead: Array = []
	for id3: String in blame:
		if float((blame[id3] as Dictionary)["w"]) < 0.005 and not presses.has(id3):
			dead.append(id3)
	for id4: String in dead:
		blame.erase(id4)
	# the stage
	var si := stage_index()
	if si != _stage_i:
		_events.append({"kind": "stage", "from": str(STAGES[_stage_i]), "to": str(STAGES[si]), "up": si > _stage_i, "grievance": grievance(), "at": now})
		_stage_i = si
	# a crisis stands from strike until it has eased below demand
	if not crisis and si >= 3:
		crisis = true
		crisis_since = now
		last_answer = now
		_events.append({"kind": "crisis", "grievance": grievance(), "at": now})
	elif crisis and si < 2:
		crisis = false
		_events.append({"kind": "eased", "at": now, "answers": answers})
		answers = 0
	# the authorities' own answer, when it has stood long enough
	if crisis and now - last_answer >= crisis_wait_days * DAY:
		var g := grievance()
		var measure: String = str(g.get("remedy", "crackdown"))
		last_answer = now
		answers += 1
		if auto_answer:
			var eased := relieve(measure, now)
			_events.append({"kind": "answer", "measure": measure, "eased": eased, "grievance": g, "at": now, "nth": answers})
		else:
			_events.append({"kind": "answer_due", "measure": measure, "grievance": g, "at": now, "nth": answers})
	# over the rim: the player's doing only
	if not tipped and world + player >= 0.999 and player > 0.0:
		tipped = true
		_events.append({"kind": "tipped", "grievance": grievance(), "at": now})


func report() -> Dictionary:
	var rows: Array = []
	for id: String in blame:
		var b: Dictionary = blame[id]
		rows.append({"id": id, "label": str(b["label"]), "w": float(b["w"]), "source": str(b["source"]), "about": str(b["about"]), "pressing": presses.has(id)})
	rows.sort_custom(func(a: Dictionary, b2: Dictionary) -> bool: return float(a["w"]) > float(b2["w"]) or (float(a["w"]) == float(b2["w"]) and str(a["id"]) < str(b2["id"])))
	var press_sum := 0.0
	for id2: String in presses:
		press_sum += float((presses[id2] as Dictionary)["per_day"])
	return {"level": level(), "world": world, "player": player, "stage": stage(), "crisis": crisis, "tipped": tipped, "grievances": rows,
		"pressing_per_day": press_sum, "settles_at": minf(1.0, press_sum / maxf(0.01, pushback * (1.0 - hindered) * (1.0 + clampf(goodwill, -0.6, 1.0))))}
