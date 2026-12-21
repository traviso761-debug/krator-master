class_name KGamePace
extends RefCounted
## THE ONE PLACE the game's pace is read (D12; the owner's target: travel between settlements "like Kenshi's"). A thin
## adapter on the Sim master's parameter registry (core/simulation/params/params.json, read in Godot by
## krator/sim/kparams.gd, branch claude/sim-master-1203): each number is read by its id there. Until that branch is
## merged the reader is absent and the FALLBACK beside each id (06's values) stands. Nothing else holds a copy.
##   clock.day_real_min    the base clock: real (world) minutes a game day takes at 1x; the sim's clock runs on it
##   clock.steps           the player's clock (KGameClock): pause, then the multiples of the base clock
##   travel.run_ms         the run (base, athletics_span, load_k, min, max): the party's pace everywhere by default (the
##                         owner, 2026-12-04: "Yes run by default"); walking is the player's toggle
##   travel.walk_ms        the walk: the player's toggle (xs_party R / the HUD's Walk), and under the run's min
##   travel.trudge_ms      a party laden so its run falls under the run's floor trudges (the registry, 8cfcc8b79: 1.1 m/s
##                         at labour 1), and so does one past its load limit (the owner); slow, below the walk, moving
##   encounter.standin_per_h  the stand-in's flat odds (06's Tin-Skulls); the owner's rule is by region danger:
##                         encounter.rule / kinds / party, xsphere/xs_danger.gd, a source's roll_fn
## The world steps in WORLD seconds (what a figure's metres a second are in). Game time is world time x game_min_per_s().
## Needs, encounter odds and news run on game time only, never on distance or real time: a change to the clock, the
## pace or the space between towns needs no other code change.

const KPARAMS_PATH := "res://krator/sim/kparams.gd"

static var _reader: Variant = null
static var _tried := false

## a game day in 72 real minutes (the owner, 2026-12-13, with the towns' walk; 60 from 2026-12-09, 48 before; was a game
## minute a real second, a day in 24 h)
static var DAY_REAL_MIN: float = float(read("clock.day_real_min", 72.0))
## a town's people walk (citizens, porters, field hands): the drawn speed and the sim's, at 1x (the owner, 2026-12-12/13)
static var TOWN_WALK_MPS: float = float(read("town.walk_ms", 1.43))
## what else moves in a town, at 1x, in world m/s (RECONCILE step 2, 2026-12-14: no town hard-codes its own metres a minute):
## a porter under a load, a beast's cart at a walk, a pack caravan at its drovers' walk. A ship goes at its own spec's
## speed_mps (travel.ride); a hoist is a timed ride, not a speed. A town's sim counts each in game minutes by m_per_min()
static var TOWN_PORTER_MPS: float = float(read("town.porter_ms", 1.2))
static var TOWN_CART_MPS: float = float(read("town.cart_ms", 1.4))
static var TOWN_CARAVAN_MPS: float = float(read("town.caravan_ms", 1.3))
## a hand trolley or barrow pushed by its hauler (step 7c: Loj's haulers push at the walk, not a beast's cart's pace)
static var TOWN_TROLLEY_MPS: float = float(read("town.trolley_ms", 1.43))
## a ship working a harbour (under oars and a reefed sail), where its spec gives no speed
static var TOWN_SHIP_MPS: float = float(read("town.ship_ms", 2.5))
## THE EVERYDAY ACTS' TIMES, game minutes, one table for every settlement (RECONCILE.md decision 5, the owner 2026-12-17:
## "eating is eating"; no town overrides them). Read by KTownTask.act. The values are Esper's, the base engine's, the
## other towns' (drink 4 to 10, buy 10 to 16) drift its 7b sessions remove. EAT_PACKED is Esper's cold meal from a pack
## eaten where one is; WORK is a stretch of a shift between two looks at the chain (work itself goes by recipe, decision 6)
## Step 7c (2026-12-21) added the rows the towns kept as their own: fetching water (Loj 8), stowing what was fetched at
## home (Loj 5, Esper 3: one row, 5), a bath (Loj 45), warming up out of the cold (Esper 45; Battered Port borrowed
## COOL_OFF), taking the dole (Esper 4, Battered Port 5: one row, 5), and contemplation a row a kind (the owner,
## 2026-12-17: "standard between towns, but can differ by type"; Skywatch's minutes), read as act_min("CONTEMPLATE", kind)
static var ACT_MIN: Dictionary = read("town.act_min", {"DRINK": 6.0, "EAT": 25.0, "EAT_PACKED": 20.0, "BUY": 12.0,
	"SOCIALIZE": 35.0, "RELAX": 40.0, "REST": 45.0, "COOL_OFF": 45.0, "PLAY": 40.0, "WORK": 60.0,
	"WATER": 8.0, "STOW": 5.0, "BATHE": 45.0, "WARM_UP": 45.0, "DOLE": 5.0,
	"CONTEMPLATE": 38.0, "CONTEMPLATE_VIGIL": 45.0, "CONTEMPLATE_STARGAZING": 34.0, "CONTEMPLATE_WITNESS": 30.0,
	"CONTEMPLATE_REFLECTION": 38.0})
## pause / 1x / 2x / 5x
static var LEVELS: Array = _floats(read("clock.steps", [0.0, 1.0, 2.0, 5.0]))
## the overland run: speed = base x (1 + athletics_span x (athletics - 50) / 50) x (1 - load_k x burden), kept within
## [min, max]; under min it walks (WALK_MPS). Terrain is a stub (1.0). KPartyCombat's numbers are not touched.
## ONE PACE (the owner, 2026-12-04, the Sim master 3d7908894): the same walk and run a body has in a scene
## (KPartyMember, KFightBody read these), the fallbacks the registry's values until kparams.gd is on this line
static var RUN: Dictionary = read("travel.run_ms", {"base": 4.4, "athletics_span": 0.25, "load_k": 0.25, "min": 3.3, "max": 5.5})
static var WALK_MPS: float = float(read("travel.walk_ms", 1.9))
## metres to go past which a body in a scene runs (movement.run_over)
static var RUN_OVER_M: float = float(read("movement.run_over", 6.0))
static var TRUDGE_MPS: float = float(read("travel.trudge_ms", 1.1))
static var ROAD_PER_H: float = float(read("encounter.standin_per_h", 0.12))
## a ride (the Sim master 8574789a3): at the vessel's own spec speed_mps, fallback_ms for a vessel with none; a passenger
## near rest, its needs advanced at labour travel.labour.ride (not the run's)
static var RIDE: Dictionary = read("travel.ride", {"speed": "spec", "fallback_ms": 7.0})
## the labour (0..1) KCombatNeeds.advance takes on the march (travel.labour: the Sim master 2026-12-03): walk, run,
## trudge, and aboard a ride a passenger near rest
static var LABOUR: Dictionary = read("travel.labour", {"walk": 0.3, "run": 0.6, "trudge": 1.0, "ride": 0.1})
static var RIDE_LABOUR: float = float(LABOUR.get("ride", 0.1))


## the registry's value for `id`, or `fallback` while the registry is not in this checkout
static func read(id: String, fallback: Variant) -> Variant:
	if not _tried:
		_tried = true
		if ResourceLoader.exists(KPARAMS_PATH) and FileAccess.file_exists("res://krator/sim/params.json"):
			_reader = load(KPARAMS_PATH)
	if _reader != null and bool(_reader.call("has", id)):
		return _reader.call("value", id)
	return fallback


## is the registry read (true once the Sim master's branch is merged)?
static func from_registry() -> bool:
	read("clock.day_real_min", 0)
	return _reader != null


static func _floats(a: Array) -> Array:
	var out: Array = []
	for v: Variant in a:
		out.append(float(v))
	return out


## metres a town's walker covers in a game minute at the drawn pace (4.29 at a 72-minute day): the unit a town sim counts its
## walks in, so at 1x nobody zooms
static func town_m_per_min() -> float:
	return TOWN_WALK_MPS / game_min_per_s()


## the game minutes an everyday act takes (ACT_MIN), the same in every town; `fallback` for an act the table does not hold
## `kind` picks a kind's own row ("CONTEMPLATE", "vigil" -> CONTEMPLATE_VIGIL), the act's row when the kind has none
static func act_min(act: String, fallback: float = 30.0, kind: String = "") -> float:
	if kind != "":
		var k := act + "_" + kind.to_upper()
		if ACT_MIN.has(k):
			return float(ACT_MIN[k])
	return float(ACT_MIN.get(act, fallback))


## metres covered in a game minute at `mps` world metres a second on the one clock (a cart, a caravan, a ship's spec speed)
static func m_per_min(mps: float) -> float:
	return mps / game_min_per_s()


## game minutes in `world_s` world seconds: a timed thing (a hoist's lift, a ferry's crossing) set in the world's seconds
static func game_min(world_s: float) -> float:
	return world_s * game_min_per_s()


## game seconds a real second at 1x: the clock_rate a town's scene runs at (20 at a 72-minute day)
static func one_x() -> float:
	return game_min_per_s() * 60.0


## game minutes a world second
static func game_min_per_s() -> float:
	return 1440.0 / (DAY_REAL_MIN * 60.0)


## game seconds -> world seconds (a figure given in game time, as a dwell, set in the world's seconds)
static func world_s(game_s: float) -> float:
	return game_s / (game_min_per_s() * 60.0)


## metres a world second on the open road (travel.run_ms): `athletics` 0..100, `burden` the load over what it can carry
## (KInventory.burden(): 0 unladen, 1 full), `terrain` the ground's cost (a STUB, 1.0). Under the run's min, or past
## the load limit (burden > 1): a trudge (KPARAMS.gap's mode)
static func overland_mps(athletics: float = 50.0, burden: float = 0.0, terrain: float = 1.0) -> float:
	if burden > 1.0:
		return TRUDGE_MPS
	var a := (clampf(athletics, 0.0, 100.0) - 50.0) / 50.0
	var v := float(RUN["base"]) * (1.0 + float(RUN["athletics_span"]) * a) * (1.0 - float(RUN["load_k"]) * clampf(burden, 0.0, 1.0)) * terrain
	if v < float(RUN["min"]) - 1e-9:
		return TRUDGE_MPS
	return minf(v, float(RUN["max"]))
