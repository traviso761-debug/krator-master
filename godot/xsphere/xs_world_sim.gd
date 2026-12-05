extends Node
## The Xanadu sphere's clock and the records the party's doings land in: a THIN STAND-IN for the embodied sim (03) and
## society (04), which will take these records over. It steps in dev mode and game mode alike (krator/game_mode.gd
## never touches it): the host calls step(dt) every frame, whatever the mode.
##   clock_min, day        game minutes since the start (the day starts at 08:00), the whole days stepped
##   polities              KSimWorldPolities (the sphere's own, xanadu_sphere.gd world_polities): a world day each day
##   news                  KNews (krator/news.gd): what came of an encounter, told at the nearest town
##   corpses               KCorpses (krator/kcorpses.gd): the dead of a fight, by the world's x, z; borne off and buried
##                         by the town they lie in (its bearers, as records: no figures yet, 03's), else left to the road
##   encounters            XsEncounters: the rolled and the offered, and their outcomes
##   ledger                every encounter brought to an end: {id, source, outcome, foes_down, party_down, t, where}
## Switches (this session's numbers, PROPOSED to the Sim master, HANDOFF-06): `standin` (the Tin-Skulls on the road),
## `wax_fire` (a Tin-Skull's wax pot thrown as an incendiary in a fight), `burial` (town bearers take the dead).

const KNews := preload("res://krator/news.gd")
const KCorpses := preload("res://krator/kcorpses.gd")
const XsEncounters := preload("res://xsphere/xs_encounters.gd")
const XsTowns := preload("res://xsphere/xs_towns.gd")
const XsDanger := preload("res://xsphere/xs_danger.gd")

const START_MIN := 8.0 * 60.0
const FETCH_AFTER_MIN := 90.0     # the town's bearers come for a body on its ground this long after it fell
const BURY_AFTER_MIN := 240.0     # ... and it is in the ground (a friend's or a stranger's) or the pit (an enemy's) by this

var clock_min := START_MIN
## game minutes a second of the world's time (the time bodies move by; KGameClock's levels speed both): read from
## KGamePace, the one place (a game day in DAY_REAL_MIN real minutes at 1x). Everything here (the dead, the bearers,
## the hour's encounter odds, news; needs when the party has them) runs on clock_min, the game's time, never on distance or real time
var rate := KGamePace.game_min_per_s()
## seconds of the world's time stepped (what rides and walkers move in)
var world_s := 0.0
var day := 0
var polities: KSimWorldPolities = null
var news: RefCounted = KNews.new()
var corpses: RefCounted = KCorpses.new()
var encounters: RefCounted = XsEncounters.new()
var towns: Array = []
var ledger: Array = []
var standin := true
## the owner's rule (encounters by region danger, xs_danger.gd, the twin of KPARAMS.encounterRate) as the Tin-Skulls'
## roll_fn in place of the stand-in's flat odds: ON (signed off by the Sim master, a2e2030d6: the golden's 28 rows within
## 1e-14). Where the registry or danger.json is not in the checkout, danger_fn is invalid and the stand-in's odds stay
var danger_rule := true
## the party's size, stealth and speed for the rule: () -> {party, hidden, kmh} (xs_party.encounter_ctx)
var party_ctx: Callable = Callable()
## the rule's ground is WORLD km (the scale model's: kmh, along, reach_km; the Sim master, a2e2030d6). (at) -> world m a
## ground m here: 1 on today's 1:1 sphere; on 01's compressed ground travel.compress's far (30) out, 1 inside a town's 0.5 km apron. The
## party's speed and the reach gate's distance are multiplied by it before the rule is called
var compress: Callable = Callable()
var wax_fire := true
var burial := true
var steps := 0


func setup(p_polities: KSimWorldPolities, p_towns: Array, px_to_world: Callable) -> void:
	name = "XsWorldSim"
	polities = p_polities
	towns = p_towns
	news.call("load_data")
	encounters.set("px_to_world", px_to_world)
	if standin:
		var tin := XsEncounters.tin_skulls()
		if danger_rule:
			var fn := danger_fn(XsDanger.sources("xanadu-sphere"), XsDanger.rule())
			if fn.is_valid():
				tin["roll_fn"] = fn
		encounters.call("add_source", tin)


## the rule's chance a game hour at `at`: the meeting rates of every danger.json source whose ground the party is on,
## summed (encounter.rule), p = 1 - exp(-sum). An invalid Callable while the registry or danger.json is not here
func danger_fn(dsrcs: Array, R: Dictionary) -> Callable:
	if dsrcs.is_empty() or R.is_empty():
		return Callable()
	return func(at: Vector2, hour: int) -> float:
		var c: Dictionary = (party_ctx.call() as Dictionary).duplicate() if party_ctx.is_valid() else {}
		c["hour"] = hour
		var k := float(compress.call(at)) if compress.is_valid() else 1.0
		if c.get("kmh") != null:
			c["kmh"] = float(c["kmh"]) * k
		var lam := 0.0
		for d_v: Variant in dsrcs:
			var d: Dictionary = d_v
			if float(encounters.call("distance_to", {"along": d.get("along", [])}, at)) * k <= float(d.get("reach_km", 0.0)) * 1000.0:
				lam += XsDanger.rate(d, c, R["kinds"], R["party"])
		return 1.0 - exp(-lam)

func hour() -> int:
	return int(floor(clock_min / 60.0))


func step(dt: float) -> void:
	steps += 1
	clock_min += dt * rate
	world_s += dt
	var d := int(floor((clock_min - START_MIN) / 1440.0))
	while day < d:
		day += 1
		if polities != null:
			polities.step_world_day(day)
	corpses.call("tick", clock_min)
	if burial:
		_bearers()


## the town the dead lie in takes them away: fetched, then buried (or the pit for an enemy's)
func _bearers() -> void:
	for id_v: Variant in corpses.get("order") as Array:
		var r: Dictionary = corpses.call("get_rec", str(id_v))
		if r.is_empty():
			continue
		var st := str(r["state"])
		if st in ["buried", "dumped", "gone"]:
			continue
		var p: Vector3 = r["pos"]
		var t := XsTowns.at(towns, Vector2(p.x, p.z))
		if t.is_empty():
			continue
		var age := clock_min - float(r["died"])
		if st == "lying" and age >= FETCH_AFTER_MIN:
			corpses.call("set_state", str(id_v), "borne", clock_min)
			r["dest"] = str(t["id"])
		elif st in ["borne", "fetching"] and age >= BURY_AFTER_MIN:
			corpses.call("set_state", str(id_v), "dumped" if str(r["side"]) == "enemy" else "buried", clock_min)


## the party buries one who lies near (its own hands, on the road): -> how many
func bury_near(at: Vector2, reach: float) -> int:
	var n := 0
	for id_v: Variant in corpses.call("lying_near", at, reach) as Array:
		var id := str(id_v) if not (id_v is Dictionary) else str((id_v as Dictionary)["id"])
		corpses.call("set_state", id, "buried", clock_min)
		n += 1
	return n


## a body: one who died in a fight at world `pos` (side from the party's view of the world: the party's own and
## strangers are "friend"/"neutral", the band's "enemy")
func add_dead(who: String, side: String, pos: Vector3, yaw: float, of: String) -> String:
	return str(corpses.call("add", who, side, pos, yaw, clock_min, of))


## an encounter brought to an end: in the ledger, and the news of it born at the nearest town
func result(enc: Dictionary, outcome: String, foes_down: int, party_down: int, foes_dead: int = 0) -> Dictionary:
	enc["state"] = "over"
	enc["outcome"] = outcome
	enc["foes_down"] = foes_down
	enc["party_down"] = party_down
	var at: Vector2 = enc["at"]
	var near: Dictionary = XsTowns.nearest(towns, at)
	var town: Dictionary = near["row"]
	var where := str(town.get("name", "the road"))
	var km := float(near["d"]) / 1000.0
	var what := {"beaten_off": "beaten off", "overrun": "overran a party of travellers", "broke_off": "broke off from a party of travellers"}
	var text := ("%s on the road %.0f km from %s: beaten off by a party of travellers, %d of theirs dead and %d struck senseless" % [
		str(enc["label"]), km, where, foes_dead, foes_down - foes_dead]) if outcome == "beaten_off" else ("%s %s on the road %.0f km from %s" % [str(enc["label"]),
		str(what.get(outcome, outcome)), km, where])
	var nid := str(news.call("add", {"kind": "bandits", "about": str(enc["band"]), "where": str(town.get("sim_id", "")),
		"born": clock_min, "weight": 0.5, "tone": -0.4 if outcome != "beaten_off" else -0.2, "power": -0.3 if outcome == "beaten_off" else 0.3,
		"ttl_days": 10, "source": "local", "text": text, "topic": "road:" + str(enc["band"])}))
	news.call("learn", "town:" + str(town.get("sim_id", "")), nid, clock_min)
	var row := {"id": str(enc["id"]), "source": str(enc["source"]), "outcome": outcome, "foes_down": foes_down, "foes_dead": foes_dead,
		"party_down": party_down, "t": clock_min, "where": str(town.get("sim_id", "")), "news": nid, "text": text}
	ledger.append(row)
	return row


## what the sim is now, for the game-mode test and a host's dev panel (a digest of it is KGameMode.digest(state()))
func state() -> Dictionary:
	var cd: Dictionary = corpses.call("counts")
	return {"clock": clock_min, "day": day, "residual": polities.conservation_residual() if polities != null else 0.0,
		"talents": polities.total_world_talents() if polities != null else 0.0, "ledger": ledger.duplicate(true),
		"corpses": cd, "news": (news.get("items") as Dictionary).size(), "rolled": (encounters.get("rolled") as Dictionary).size()}
