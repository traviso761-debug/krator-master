extends RefCounted
## Encounters by region danger (the owner, 2026-12-04: not a flat rate), the GDScript twin of the Sim master's
## KPARAMS.encounterRate (core/simulation/params/kparams.js, claude/sim-master-1203 8cfcc8b79; encounter.rule,
## encounter.kinds, encounter.party in params.json, the sources in danger.json). The meeting rate, a game hour:
##   rate = groups / area x 2 x width x sqrt(v_party^2 + v_group^2) x activity[hour] x engage x min(1, size / (party x nerve))
##   area = 2 x reach_km x length of along (km; scale-model px, 2 km a px), or area_km2
##   width = sight_km x (party / size_ref)^size_exp x (1 - sneak_k x hidden)
## and the chance of a meeting in an hour p = 1 - exp(-rate). Pure functions on plain records ([G data]); the kinds and
## the party's rule come in as arguments, so a test can hold them still. Used as a source's roll_fn
## (xs_encounters.gd) behind xs_world_sim's `danger_rule` switch (on; the Sim master signed it off, a2e2030d6). Its ground
## is world km: on compressed ground the caller scales the party's speed and distances first (xs_world_sim `compress`).
##   const XsDanger := preload("res://xsphere/xs_danger.gd")
##   XsDanger.rate(src, {hour, party, hidden, kmh}, kinds, party_rule)
##   XsDanger.roll_fn(src, ctx_fn)   -> Callable(at, hour) -> p for the hour (ctx_fn() -> {party, hidden, kmh})

const DANGER_PATH := "res://krator/sim/danger.json"


## a stretch's length, km (scale-model px, 2 km a px)
static func length_km(along: Array) -> float:
	var L := 0.0
	for i in range(1, along.size()):
		var a: Array = along[i - 1]
		var b: Array = along[i]
		var dx := float(b[0]) - float(a[0])
		var dy := float(b[1]) - float(a[1])
		L += sqrt(dx * dx + dy * dy) * 2.0      # (in doubles: a Vector2 is float32, 1e-8 off the JS)
	return L


## encounters a game hour with one source (encounter.rule); c {hour, party, hidden, kmh (world km a game hour)}
static func rate(src: Dictionary, c: Dictionary, kinds: Dictionary, P: Dictionary) -> float:
	var k: Dictionary = kinds.get(str(src.get("kind", "")), {})
	if k.is_empty():
		push_error("xs_danger: no encounter kind %s" % str(src.get("kind", "")))
		return 0.0
	var area := float(src["area_km2"]) if src.get("area_km2") != null else 2.0 * float(src.get("reach_km", 0.0)) * length_km(src.get("along", []))
	if not (area > 0.0):
		return 0.0
	var n := float(P["size_ref"]) if c.get("party") == null else float(c["party"])
	var hidden := 0.0 if c.get("hidden") == null else float(c["hidden"])
	var w := float(k["sight_km"]) * pow(n / float(P["size_ref"]), float(P["size_exp"])) * (1.0 - float(P["sneak_k"]) * clampf(hidden, 0.0, 0.95))
	var kmh := 0.0 if c.get("kmh") == null else float(c["kmh"])
	var v := sqrt(kmh * kmh + float(k["roam_kmh"]) * float(k["roam_kmh"]))
	var sz: Array = src["size"]
	var size := (float(sz[0]) + float(sz[1])) / 2.0
	var odds := minf(1.0, size / (n * float(k["nerve"])))
	var hour := posmod(12 if c.get("hour") == null else int(floor(float(c["hour"]))), 24)   # (floored, as the JS)
	return float(src["groups"]) / area * 2.0 * w * v * float((k["activity"] as Array)[hour]) * float(k["engage"]) * odds


## the chance of a meeting within one game hour
static func p_hour(src: Dictionary, c: Dictionary, kinds: Dictionary, P: Dictionary) -> float:
	return 1.0 - exp(-rate(src, c, kinds, P))


## the rule's inputs from the registry (KGamePace's adapter), or {} while the registry is not in this checkout
static func rule() -> Dictionary:
	var kinds: Variant = KGamePace.read("encounter.kinds", null)
	var P: Variant = KGamePace.read("encounter.party", null)
	if not (kinds is Dictionary) or not (P is Dictionary):
		return {}
	return {"kinds": kinds, "party": P}


## danger.json's sources for a region ([] if the file is not in this checkout: godot/tools/sync_core.py copies it)
static func sources(region: String) -> Array:
	if not FileAccess.file_exists(DANGER_PATH):
		return []
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DANGER_PATH))
	if not (d is Dictionary):
		return []
	return (((d as Dictionary).get("regions", {}) as Dictionary).get(region, {}) as Dictionary).get("sources", []) as Array


## a source's roll_fn: (at, hour) -> the chance this game hour, by the rule; the party's size, stealth and speed from
## ctx_fn() -> {party, hidden, kmh}. `src` is a danger.json source (kind, groups, size, along, reach_km)
static func roll_fn(src: Dictionary, ctx_fn: Callable, R: Dictionary = {}) -> Callable:
	var r := R if not R.is_empty() else rule()
	return func(_at: Vector2, hour: int) -> float:
		if r.is_empty():
			return 0.0
		var c: Dictionary = (ctx_fn.call() as Dictionary).duplicate() if ctx_fn.is_valid() else {}
		c["hour"] = hour
		return p_hour(src, c, r["kinds"], r["party"])
