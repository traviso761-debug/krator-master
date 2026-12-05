class_name KDestructParams
extends RefCounted
## The numbers building destruction runs on (krator/destruct/PLAN.md). They belong to the Sim master's registry
## (core/simulation/params/): every value here is PROPOSED until it adopts them, and a host takes the adopted ones with
## `KDestructParams.adopt(dict)`. Keyed by KratorWeather's material classes (krator/kweather.gd `class_of`), so a new kit
## needs no new table. A cause's outcome follows from these and its own inputs (force, mass, speed, heat), never from a
## factor set per building.
##
##   KDestructParams.on              the switch, off by default: a host turns it on (off, nothing is hurt or burns)
##   KDestructParams.mat(cls)        a class's record (falls back to "plain")
##   KDestructParams.class_of(lib, fam)   KratorWeather's class, with skins (canvas, hide, felt, rope) read as cloth

## adopted by the Sim master 2026-12-04 (its registry's destruct.*, claude/sim-master-1203 8bf529895): fire on the game
## clock (ign_min, fuel_min; burn and cool a game minute), brick's rupture 70 kPa. At integration these are read from
## KParams.value("destruct.*") in place of this table, and adopt() goes
const STATUS := "adopted"

static var on := false             # a host's opt-in: off, nothing is hurt and nothing burns

## the game clock: game minutes a real second at the 1x step (the sim's needs and wounds run on it), and the host's
## clock step (1 at 1x, 5 at 5x; 0 paused). A chunk's fire advances dt x these, so at 5x it burns five times as fast
static var game_min_per_s := 0.5
static var clock_rate := 1.0


static func game_min(dt: float) -> float:
	return dt * game_min_per_s * clock_rate

## per material class:
##   thick     m, the shell a chunk of it stands for (its mass: area x thick x density)
##   density   kg/m3
##   rupture   kPa of blast that breaks a chunk of it outright (less takes a share: p / rupture of its structure)
##   break_j   J per m2 a body must spend to burst through it (a ram's energy against the body's cross-section)
##   slack     sideways hops of support a chunk of it can span past what it had whole (a lintel's, a beam's reach)
##   ign_heat  the least heat (0..1) that can set it alight: radiant heat reaches thatch and canvas, a touching fire
##             timber, only flames on it a tiled roof (0: it never burns, only chars)
##   ign_min   game minutes of heat at or over ign_heat before it catches
##   fuel_min  game minutes it burns once caught
##   burn      share of its structure a game minute of burning takes
static var MATS := {
	"stone": {"thick": 0.4, "density": 2300.0, "rupture": 120.0, "break_j": 30000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"paving": {"thick": 0.3, "density": 2200.0, "rupture": 120.0, "break_j": 30000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"brick": {"thick": 0.3, "density": 1900.0, "rupture": 70.0, "break_j": 15000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"earth": {"thick": 0.4, "density": 1700.0, "rupture": 60.0, "break_j": 10000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"plaster": {"thick": 0.15, "density": 1400.0, "rupture": 40.0, "break_j": 5000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"painted": {"thick": 0.15, "density": 1400.0, "rupture": 40.0, "break_j": 5000.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"wood": {"thick": 0.1, "density": 600.0, "rupture": 25.0, "break_j": 4000.0, "slack": 1, "ign_heat": 0.35, "ign_min": 6.0, "fuel_min": 45.0, "burn": 0.04},
	"furniture": {"thick": 0.05, "density": 600.0, "rupture": 15.0, "break_j": 1500.0, "slack": 1, "ign_heat": 0.3, "ign_min": 4.0, "fuel_min": 30.0, "burn": 0.06},
	"plain": {"thick": 0.1, "density": 900.0, "rupture": 30.0, "break_j": 5000.0, "slack": 1, "ign_heat": 0.4, "ign_min": 10.0, "fuel_min": 30.0, "burn": 0.03},
	"roof": {"thick": 0.08, "density": 1200.0, "rupture": 15.0, "break_j": 2500.0, "slack": 1, "ign_heat": 0.7, "ign_min": 10.0, "fuel_min": 35.0, "burn": 0.024},
	"thatch": {"thick": 0.25, "density": 150.0, "rupture": 8.0, "break_j": 500.0, "slack": 1, "ign_heat": 0.15, "ign_min": 1.0, "fuel_min": 17.5, "burn": 0.1},
	"cloth": {"thick": 0.005, "density": 600.0, "rupture": 3.0, "break_j": 100.0, "slack": 0, "ign_heat": 0.1, "ign_min": 0.5, "fuel_min": 7.5, "burn": 0.24},
	"metal": {"thick": 0.01, "density": 7800.0, "rupture": 200.0, "break_j": 40000.0, "slack": 2, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
	"glazed": {"thick": 0.01, "density": 2500.0, "rupture": 4.0, "break_j": 300.0, "slack": 0, "ign_heat": 0.0, "ign_min": 0.0, "fuel_min": 0.0, "burn": 0.0},
}

## fire between chunks and buildings
static var FIRE := {
	"touch": 0.6,          # the heat a burning chunk puts on a chunk touching it
	"radiant_m": 14.0,     # a burning chunk heats chunks of other buildings this near (KBurnable's RADIANT_M)
	"radiant": 0.6,        # ... by radiant x (1 - d / radiant_m)^2
	"ground_burning": 1.0, # a burning cell under a chunk whose foot is low (ground_h of the ground)
	"ground_smoulder": 0.25,
	"ground_h": 2.0,
	"cool": 0.2,           # the warmth a chunk loses a game minute out of the heat
	"hazard_burn": 3.0,    # a hazard's burn dose a second (KHazard) that is full heat on a chunk: an incendiary's burning ground
}

## a body with no mass given: its box's volume x this fill density (kg/m3; a walking machine is mostly air)
static var BODY_FILL := 450.0

## falling debris: the crush a landing chunk deals, by its mass and speed (damage = crush_k x sqrt(mass x speed))
static var CRUSH_K := 0.5


static func mat(cls: String) -> Dictionary:
	return MATS.get(cls, MATS["plain"])


## PROPOSED (2026-12-04, to the Sim master): how far a material spans over a gap below it, in metres. Masonry arches over
## an opening about a metre and a bit wide (a window's, a rocket's hole), so the wall over a small hole stands. A material
## not here spans its slack in cells of the default cut (slack x KDestructCut.CELL). At the default cut (2.5 m cells)
## 1.3 m is no hop at all, so every building cut the default way stands and falls exactly as before; at a finer cut
## (KDestructCut.cut's `fine`) it is one hop of 1.25 m.
static var SPAN_M := {"stone": 1.3, "brick": 1.3, "earth": 1.3, "paving": 1.3}


## the sideways hops of support a chunk of `cls` spans in a cut of `cell` metres
static func span_hops(cls: String, cell: float) -> int:
	var m := mat(cls)
	var span := float(SPAN_M.get(cls, float(m["slack"]) * KDestructCut.CELL))
	return int(floor(span / maxf(cell, 0.01) + 1e-6))


const SKINS := ["canvas", "hide", "felt", "rope", "fibre", "leather", "silk", "cloth", "rug", "carpet"]


static func class_of(lib: Variant, fam: Variant = "") -> String:
	var c := KratorWeather.class_of(lib, fam if fam != null else "")
	if c == "plain":
		var s := (str(lib) + "." + str(fam)).to_lower()
		for w: String in SKINS:
			if s.contains(w):
				return "cloth"
		if s.contains("timber") or s.contains("plank") or s.contains("beam") or s.contains("bamboo"):
			return "wood"
	return c


## take the Sim master's adopted values over these (any subset: {"MATS": {cls: {key: v}}, "FIRE": {...}, ...})
static func adopt(d: Dictionary) -> void:
	for cls: String in (d.get("MATS", {}) as Dictionary):
		var rec: Dictionary = MATS.get(cls, {}).duplicate()
		rec.merge(d["MATS"][cls], true)
		MATS[cls] = rec
	FIRE.merge(d.get("FIRE", {}), true)
	SPAN_M.merge(d.get("SPAN_M", {}), true)
	BODY_FILL = float(d.get("BODY_FILL", BODY_FILL))
	CRUSH_K = float(d.get("CRUSH_K", CRUSH_K))


## a body's mass from its box when nothing says it (kg)
static func body_mass(size: Vector3) -> float:
	return size.x * size.y * size.z * BODY_FILL
