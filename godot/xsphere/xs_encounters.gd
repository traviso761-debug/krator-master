extends RefCounted
## Encounters in the Xanadu sphere: who the party meets on the road, rolled by the sim, as plain records (no nodes).
## The party's host (xs_party.gd) asks once a game hour; an encounter rolled near the party is handed to its fight
## (krator/party/kparty_combat.gd), and the outcome comes back here and to the sim (xs_world_sim.gd `result`).
##
## THE INTERFACE (for 05's raids, 08's predators and Stalkers, and anyone else who puts something on the road):
##   enc.add_source({id, kind, band, label, people, tiers: [outfit tier ids], gender, along: [[px, py], ...] (a
##       stretch in scale-model px, the sphere's export frame), reach_m, per_hour (the chance an hour that a party on
##       the stretch meets them), size: [lo, hi], skill, stats: {} (the autopilot's, optional), hold: {} (optional),
##       roll_fn: Callable(at: Vector2, hour: int) -> float (optional: the source's own odds an hour, replacing per_hour:
##       the owner, 2026-12-03, "by region danger": no flat rate; the Sim master's rule goes in here, a source's odds by
##       place and hour),
##       medium: "road" (the default: met by a party on foot or mounted) | "water" (met by a party aboard a ship)})
##   enc.offer(rec)        an encounter rolled elsewhere (a raid's band on the move), fought if the party is near it
##   enc.roll(at, hour, medium)  -> the encounter rolled for a party at `at` (sphere world x, z) in game hour `hour`, or
##       {}; `medium` is how the party travels ("road", or "water" aboard a ship: a ship's risk is the water's, D12)
## A rolled encounter: {id, source, kind, band, label, people, tiers, gender, n, skill, stats, hold, at: Vector2,
##   hour, state: "rolled" | "fighting" | "over", outcome: "" | "beaten_off" | "overrun" | "broke_off", foes_down,
##   party_down}
## Deterministic: a roll is a hash of (source, hour, the 2 km cell the party is in), never of how many rolls came
## before, so an hour replays the same.
##
## The stand-in source (until 05 and 08 feed it): BF-07, the Tin-Skulls (core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md:
## HQ by Stair on the Catch's rim, sub-camps at Lasso, Godsgate and on the Qiblai road), in their own outfits
## (godot_native_peoples.json, bandits: bf07_tin_skull_mimic). Its odds and band size are this session's numbers:
## PROPOSED to the Sim master (HANDOFF-06), behind the switch `standin` in xs_world_sim.gd.

const KNews := preload("res://krator/news.gd")

const M_PER_PX := 2000.0
const CELL_M := 2000.0

var sources: Array = []
var offered: Array = []
var rolled: Dictionary = {}           # id -> record (every encounter rolled, fought or not)
var px_to_world: Callable = Callable()   # (px, py) -> Vector2: the sphere's (xanadu_sphere.gd px_to_world)


static func tin_skulls() -> Dictionary:
	return {"id": "bf07_tin_skulls", "kind": "bandits", "band": "bf07", "label": "Tin-Skulls", "people": "bandits",
		"tiers": ["bf07_tin_skull_mimic", "bf07_tin_skull_mimic", "bf07_godsgate_scrap_sniper"], "gender": "male",
		# (the Gihon -> Qiblai -> Strongbow trunk, the sub-camp on the Qiblai road; Lasso to Stair on the Catch's rim)
		"along": [[955.0, 1608.0], [922.0, 1595.0], [964.0, 1596.0]], "rim": [[1083.0, 1474.0], [1106.0, 1442.0]],
		"reach_m": 3000.0, "per_hour": KGamePace.ROAD_PER_H,   # (A STAND-IN, flat: the owner wants odds by region danger, the Sim master's rule, via roll_fn)
		"size": [3, 5], "skill": 0.55,
		"stats": {"martial_arts": 48.0, "melee_atk": 54.0, "melee_def": 46.0, "dodge": 50.0, "toughness": 52.0, "strength": 56.0, "dexterity": 56.0}}


func add_source(src: Dictionary) -> void:
	for s_v: Variant in sources:
		if str((s_v as Dictionary)["id"]) == str(src["id"]):
			return
	sources.append(src)


func offer(rec: Dictionary) -> void:
	rec["state"] = "rolled"
	offered.append(rec)
	rolled[str(rec["id"])] = rec


## how far a world point is from a source's stretches (its `along`, and its `rim` if it has one), metres
func distance_to(src: Dictionary, at: Vector2) -> float:
	var best := INF
	for key: String in ["along", "rim"]:
		var pts: Array = src.get(key, [])
		for i in range(pts.size() - 1):
			var a := _w(pts[i] as Array)
			var b := _w(pts[i + 1] as Array)
			best = minf(best, _seg_d(at, a, b))
		if pts.size() == 1:
			best = minf(best, at.distance_to(_w(pts[0] as Array)))
	return best


func _w(p: Array) -> Vector2:
	if px_to_world.is_valid():
		return px_to_world.call(float(p[0]), float(p[1]))
	return Vector2(float(p[0]), float(p[1])) * M_PER_PX


static func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
	return p.distance_to(a + ab * t)


static func u01(s: String) -> float:
	return float(KNews.h32(s) & 0xffffff) / float(0x1000000)


## the encounter for a party at `at` in game hour `hour`: an offered one near it first, then each source in turn
func roll(at: Vector2, hour: int, medium: String = "road") -> Dictionary:
	for o_v: Variant in offered:
		var o: Dictionary = o_v
		if str(o.get("medium", "road")) != medium:
			continue
		if str(o["state"]) == "rolled" and (o["at"] as Vector2).distance_to(at) <= float(o.get("reach_m", 3000.0)):
			offered.erase(o)
			return o
	var cell := "%d,%d" % [int(floor(at.x / CELL_M)), int(floor(at.y / CELL_M))]
	for s_v: Variant in sources:
		var s: Dictionary = s_v
		if str(s.get("medium", "road")) != medium:
			continue
		if distance_to(s, at) > float(s.get("reach_m", 3000.0)):
			continue
		var id := "enc.%s.%d.%s" % [str(s["id"]), hour, cell]
		if rolled.has(id):
			continue
		var p := float(s["roll_fn"].call(at, hour)) if s.get("roll_fn") is Callable and (s["roll_fn"] as Callable).is_valid() else float(s.get("per_hour", 0.0))
		if u01(id) >= p:
			continue
		return make(s, at, hour, id)


	return {}


## an encounter of source `s` at `at`, rolled now (or forced: a test, a demo, a host's own trigger)
func make(s: Dictionary, at: Vector2, hour: int, id: String = "") -> Dictionary:
	if id == "":
		id = "enc.%s.%d.forced" % [str(s["id"]), hour]
	var sz: Array = s.get("size", [3, 4])
	var n := int(sz[0]) + int(floor(u01(id + ":n") * float(int(sz[1]) - int(sz[0]) + 1)))
	var rec := {"id": id, "source": str(s["id"]), "kind": str(s.get("kind", "bandits")), "band": str(s.get("band", s["id"])),
		"label": str(s.get("label", s["id"])), "people": str(s.get("people", "bandits")), "tiers": (s.get("tiers", []) as Array).duplicate(),
		"gender": str(s.get("gender", "male")), "n": n, "skill": float(s.get("skill", 0.6)), "stats": (s.get("stats", {}) as Dictionary).duplicate(),
		"hold": (s.get("hold", {}) as Dictionary).duplicate(), "medium": str(s.get("medium", "road")), "at": at, "hour": hour, "state": "rolled", "outcome": "",
		"foes_down": 0, "party_down": 0}
	rolled[id] = rec
	return rec


func source(id: String) -> Dictionary:
	for s_v: Variant in sources:
		if str((s_v as Dictionary)["id"]) == id:
			return s_v
	return {}
