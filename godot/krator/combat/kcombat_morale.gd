class_name KCombatMorale
extends RefCounted
## Morale (nerve): KCombatStats.morale, 0..100, the will to stand and fight. Plain functions on the stats record; the
## host (kparty_combat._step_morale) says what moves it:
##   down:  a blow taken (by the harm), a comrade falling near (more if it was the side's leader), being outnumbered
##          near at hand, a Stalker rising out of the ground, a blow out of nowhere (an unseen strike)
##   up:    a leader near (the side's best leadership, within LEAD_M), landing blows, a foe falling, a Rally
## Under SHAKEN it hesitates and its blows go astray a little; under BREAKING more so; at ROUTED it runs (KCombatAI
## flees: no strikes) until no foe is within SAFE_M, and comes back to RALLY_TO. An NPC band breaks as a whole
## (kparty_combat). A fearless one (a machine, a Stalker) has no morale; a cornered one (the arena's) has, and never runs.
const SHAKEN := 40.0
const BREAKING := 20.0
const ROUTED := 5.0
const RALLY_TO := 25.0            # a routed one that gets clear (or is rallied) comes back to this
const LEAD_M := 12.0              # how near a leader must be to steady it, and how far a Rally carries
const NEAR_M := 15.0              # how near a comrade's fall, or the odds, are felt
const SAFE_M := 20.0              # a routed one with no foe nearer than this stops running
const ODDS_K := 9.0               # each foe more than its side near at hand: it settles this much lower
const HURT_K := 0.35              # morale lost a point of harm taken


## steady | shaken | breaking | routed
static func state(st: KCombatStats) -> String:
	if st == null or st.fearless:
		return "steady"
	if st.routed:
		return "routed"
	if st.morale < BREAKING:
		return "breaking"
	if st.morale < SHAKEN:
		return "shaken"
	return "steady"


## move it by `amount` (a fearless one is not moved); falling to ROUTED it runs
static func shift(st: KCombatStats, amount: float) -> void:
	if st == null or st.fearless:
		return
	st.morale = clampf(st.morale + amount, 0.0, 100.0)
	if st.morale <= ROUTED and not st.cornered:
		st.routed = true
	sync(st)


## where its morale settles left alone: its own nerve, lifted by a leader near (`lead`: that leader's leadership, 0
## none), lowered by the odds (`odds`: foes near at hand more than its own side) and by want (KCombatNeeds: hungry, cold)
static func rest(st: KCombatStats, lead: float, odds: int) -> float:
	var r := 55.0 + clampf(st.leadership, 0.0, 100.0) * 0.1 + clampf(lead, 0.0, 100.0) * 0.3
	return clampf(r - maxf(0.0, float(odds)) * ODDS_K + KCombatNeeds.morale_shift(st), 10.0, 100.0)


## a second's drift toward where it settles: up slowly (faster with a leader near), down a little faster
static func tick(st: KCombatStats, dt: float, settle: float, lead: float) -> void:
	if st == null or st.fearless or st.routed:
		return
	var rate := (0.8 + clampf(lead, 0.0, 100.0) * 0.02) if st.morale < settle else 1.5
	st.morale = move_toward(st.morale, settle, rate * dt)
	if st.morale <= ROUTED and not st.cornered:
		st.routed = true
	sync(st)


## got clear (or rallied): it stops running
static func recover(st: KCombatStats, to: float = RALLY_TO) -> void:
	st.routed = false
	st.morale = maxf(st.morale, to)
	sync(st)


## its status levels (the status window's pills, the director's roll): shaken, breaking, routed
static func sync(st: KCombatStats) -> void:
	var s := state(st)
	for e: String in ["shaken", "breaking", "routed"]:
		if e == s:
			st.status.levels[e] = 1.0
		else:
			st.status.levels.erase(e)


## how much a Rally of this quality (0..1, from leadership) lifts each comrade in reach
static func rally_lift(q: float) -> float:
	return 15.0 + 30.0 * clampf(q, 0.0, 1.0)


## a strike's pause stretched by its nerve (KCombatAI._pause)
static func hesitation(st: KCombatStats) -> float:
	match state(st):
		"shaken":
			return 1.3
		"breaking":
			return 1.9
	return 1.0


static func label(st: KCombatStats) -> String:
	if st.fearless:
		return "fearless"
	return "%d · %s" % [int(st.morale), state(st)]
