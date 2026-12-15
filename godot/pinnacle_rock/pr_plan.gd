extends RefCounted
## Pinnacle Rock's own plan, as the station made it (settlements/pinnacle-rock: the rock on KSTACKS, the roosts PRR, the town
## on core/city PRT, the farms PRF, the bands' grounds PRC, the Garden's great-houses PRG), exported as plain records by
## `settlements/pinnacle-rock/tools/export_plan.py` into `res://data/pinnacle_rock/plan.json`. The Godot port draws these
## records: it does not re-draw a stand-in of its own (godot/CLAUDE.md rule 8; the owner, 2026-12-14: the port had lost most
## of the town, the farms and the camps by inventing a smaller rock and a sparse town of its own).
##
## Every coordinate is the page's frame: metres, x east, z south (north is -z), y up, the mesa's middle at 0,0.
## Rerun the exporter after the station changes; `hash` names the export.

const PLAN_PATH := "res://data/pinnacle_rock/plan.json"

static var _plan: Dictionary = {}
static var _bodies: Dictionary = {}


static func plan() -> Dictionary:
	if _plan.is_empty():
		var txt := FileAccess.get_file_as_string(PLAN_PATH)
		if txt == "":
			push_error("pinnacle-rock: %s is missing (run settlements/pinnacle-rock/tools/export_plan.py)" % PLAN_PATH)
			return {}
		var d: Variant = JSON.parse_string(txt)
		if not (d is Dictionary):
			push_error("pinnacle-rock: %s does not parse" % PLAN_PATH)
			return {}
		_plan = d
		for b_v: Variant in (_plan.get("rock", []) as Array):
			var b: Dictionary = b_v
			_bodies[str(b["id"])] = b
	return _plan


static func body(id: String) -> Dictionary:
	plan()
	return _bodies.get(id, {})


static func bodies_of(kinds: Array) -> Array:
	plan()
	var out: Array = []
	for b_v: Variant in (_plan.get("rock", []) as Array):
		if str((b_v as Dictionary)["kind"]) in kinds:
			out.append(b_v)
	return out


## a body's top bed (the one the town stands on)
static func top_bed(b: Dictionary) -> Dictionary:
	var beds: Array = b.get("beds", [])
	return beds[beds.size() - 1] if not beds.is_empty() else {}


## the top bed's centre (its lean applied: the centre the rim table is measured about)
static func top_centre(b: Dictionary) -> Vector2:
	var tb: Dictionary = top_bed(b)
	if tb.is_empty():
		return Vector2(float(b.get("x", 0.0)), float(b.get("z", 0.0)))
	return Vector2(float(tb["cx"]) + float(tb.get("tx", 0.0)), float(tb["cz"]) + float(tb.get("tz", 0.0)))


## a radius table (96 world angles about the bed's centre, atan2(z, x)) read at an angle, linearly between samples
static func table_r(tab: Array, ang: float) -> float:
	var n: int = tab.size()
	if n == 0:
		return 0.0
	var f: float = fposmod(ang / TAU * float(n), float(n))
	var i: int = int(floor(f)) % n
	var t: float = f - floor(f)
	return lerpf(float(tab[i]), float(tab[(i + 1) % n]), t)


## the top rim's radius of a body at a world angle about its top centre
static func rim_r(b: Dictionary, ang: float) -> float:
	return table_r(top_bed(b).get("rim", []), ang)


## the foot's radius of a body's lowest bed at a world angle about that bed's centre
static func foot_r(b: Dictionary, ang: float) -> float:
	var beds: Array = b.get("beds", [])
	if beds.is_empty():
		return 0.0
	return table_r((beds[0] as Dictionary).get("foot", []), ang)


## 1 on the body's top rim, < 1 inside its top (the measure the port's mesa_norm_r always meant)
static func norm_r(b: Dictionary, x: float, z: float) -> float:
	if b.is_empty():
		return 9.0
	var c: Vector2 = top_centre(b)
	var dx: float = x - c.x
	var dz: float = z - c.y
	var r: float = rim_r(b, atan2(dz, dx))
	return sqrt(dx * dx + dz * dz) / maxf(r, 0.01)


## how far a point lies beyond a body's foot (its lowest bed's outline, about that bed's centre): < 0 under the rock
static func foot_d(b: Dictionary, x: float, z: float) -> float:
	var beds: Array = b.get("beds", [])
	if beds.is_empty():
		return INF
	var b0: Dictionary = beds[0]
	var dx: float = x - float(b0.get("cx", 0.0))
	var dz: float = z - float(b0.get("cz", 0.0))
	return sqrt(dx * dx + dz * dz) - foot_r(b, atan2(dz, dx))
