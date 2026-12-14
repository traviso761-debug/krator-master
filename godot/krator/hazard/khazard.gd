class_name KHazard
extends RefCounted
## core/hazard in GDScript (core/hazard/GODOT.md, "KHazard"): KHAZ's plain functions on hazard records, transliterated.
## No nodes here: a record is the export's shape (core/export's `hazards` section, krator-hazard v1)
##   {id, at: [x, y, z], ry, hazard: {filled}, shape: {world shape, optional}}
## or a record made here (KHazard.record(id, at, h) fills `hazard` from its kind's row, as KHAZ.make does).
##
##   KHazard.state(rec, t)              {state, k, on, warn?, left?}: the one clock (KTRAPS.cycle), triggers, mines, until
##   KHazard.inside(rec, p)             -1 outside, else the falloff fraction (0 at the core .. 1 at the edge)
##   KHazard.dose(rec, p, t, t_in)      the dose a second at p now; KHazard.doses(...) {effect: dose} (radiant heat is burn)
##   KHazard.time_of(rec, p, t)         a time field's scale at p (1 outside one)
##   KHazard.trip(rec, t) / disarm / rearm      a trigger or a mine set off (a mine once; a dud by its own hash)
##   KHazard.blast(rec, p)              a mine's blast at p: {f, doses: {effect: dose}} or {} outside it
##   KHazard.mine(id, at, load, t)      a mine record (KHAZ.MINES' loads: frag, incendiary, cryo, emp, stun, gas)
##   KHazard.leaves(rec, t)             the record a tripped mine leaves (burning ground, ice, a cloud), gone at `until`
## A record's runtime state (trips, disarmed, spent, duds, found) is kept here by id, as on the page (KHazard.reset()).

const KRandT := preload("res://tests/rand/krand.gd")

## KTAGS.VOCAB.hazardKinds (core/tags/52-core-tags-vocab.js): what a record of each kind leaves out
const KINDS := {
	"heat": {"effect": "burn", "danger": 0.5, "dose": 1.0, "falloff": "smooth", "colour": "#ff7a20"},
	"cold": {"effect": "freeze", "danger": 0.3, "dose": 0.2, "falloff": "linear", "colour": "#bfe6ff"},
	"gas": {"effect": "suffocate", "danger": 0.8, "dose": 0.5, "falloff": "smooth", "colour": "#c8d84a"},
	"acid": {"effect": "corrode", "danger": 0.7, "dose": 1.0, "falloff": "none", "colour": "#9cff3a"},
	"poison": {"effect": "poison", "danger": 0.5, "dose": 0.3, "falloff": "linear", "colour": "#a050c0"},
	"fall": {"effect": null, "danger": 0.8, "dose": 0.0, "falloff": "none", "colour": "#e8e8e8"},
	"pit": {"effect": "bleed", "danger": 1.0, "dose": 0.0, "falloff": "none", "colour": "#c03020"},
	"thorn": {"effect": "bleed", "danger": 0.3, "dose": 0.5, "falloff": "none", "colour": "#80a040"},
	"grab": {"effect": "hold", "danger": 0.8, "dose": 0.0, "falloff": "none", "colour": "#d02060"},
	"drown": {"effect": "drown", "danger": 0.8, "dose": 0.3, "falloff": "none", "colour": "#2050c0"},
	"sink": {"effect": "hold", "danger": 0.5, "dose": 0.0, "falloff": "linear", "colour": "#806040"},
	"slip": {"effect": null, "danger": 0.2, "dose": 0.0, "falloff": "none", "colour": "#d0e8f0"},
	"crush": {"effect": "bleed", "danger": 1.0, "dose": 0.0, "falloff": "none", "colour": "#808080"},
	"hunter": {"effect": "bleed", "danger": 0.9, "dose": 0.0, "falloff": "none", "colour": "#c00000"},
	"lava": {"effect": "burn", "danger": 1.0, "dose": 20.0, "falloff": "none", "colour": "#ff5a10", "radiant": {"reach": 8.0, "dose": 2.0, "danger": 0.4}},
	"fire": {"effect": "burn", "danger": 0.9, "dose": 5.0, "falloff": "none", "colour": "#ff9a30", "radiant": {"reach": 10.0, "dose": 1.0, "danger": 0.3}},
	"luck": {"effect": "misfortune", "danger": 0.3, "dose": 0.05, "falloff": "none", "colour": "#c8a040", "soak": {"full": 600.0, "from": 0.0, "out": 1200.0}},
	"time": {"effect": "stasis", "danger": 0.8, "dose": 0.0, "falloff": "smooth", "colour": "#b080ff", "time": {"scale": 0.0001}},
	"mine": {"effect": "damage", "danger": 1.0, "dose": 40.0, "falloff": "smooth", "colour": "#d04020", "trigger": {"by": "step", "reset": null}, "mine": {"blast": 4.0, "arm": 5.0, "dud": 0.0}},
	"trap": {"effect": "damage", "danger": 0.6, "dose": 1.0, "falloff": "none", "colour": "#e0c040", "trigger": {"by": "step", "reset": 30.0}},
	# (the Ancient's Valley's fields, biomes/ancientsvalley/PLAN-ANOMALIES.md: radiation, crushing gravity, lifts, phase
	# rifts, taint, EMP. PORT-ONLY so far: the page's VOCAB.hazardKinds and hazardEffects do not have them yet, so a page
	# cannot export one; add them there before a kit registers such a record)
	"rad": {"effect": "rad", "danger": 0.6, "dose": 1.0, "falloff": "smooth", "colour": "#9cff60"},
	"gravity": {"effect": "crushing", "danger": 0.7, "dose": 6.0, "falloff": "smooth", "colour": "#7060b0"},
	"lift": {"effect": "lift", "danger": 0.4, "dose": 1.0, "falloff": "none", "colour": "#c0a0ff"},
	"phase": {"effect": "phase", "danger": 0.2, "dose": 1.0, "falloff": "none", "colour": "#70f0ff"},
	"taint": {"effect": "taint", "danger": 0.5, "dose": 1.0, "falloff": "smooth", "colour": "#a050c0"},
	"emp": {"effect": "emp", "danger": 0.1, "dose": 50.0, "falloff": "smooth", "colour": "#60a0ff"},
	# (the ruins' own, krator/hazard/kruin.gd: a weak floor piece, and what a building leaves when it comes down. PORT-ONLY:
	# the page's weak floors are KWALK zones of kind `collapse`, not hazard records)
	"collapse": {"effect": null, "danger": 0.7, "dose": 0.0, "falloff": "none", "colour": "#7a6a5a"},
	"rubble": {"effect": null, "danger": 0.1, "dose": 0.0, "falloff": "none", "colour": "#8a8070"},
}

## each kind's navigation (VOCAB.hazardKinds' nav): travel (the path cost a metre inside it, Godot's travel_cost), enter
## (metres added to step in), avoid (never path through it). A record's own `nav` wins
const NAV := {
	"heat": [4.0, 10.0, false], "cold": [2.0, 0.0, false], "gas": [8.0, 20.0, true], "acid": [10.0, 30.0, true], "poison": [4.0, 5.0, false],
	"fall": [1.0, 0.0, true], "pit": [1.0, 0.0, true], "thorn": [3.0, 2.0, false], "grab": [1.0, 0.0, true], "drown": [6.0, 10.0, true],
	"sink": [6.0, 5.0, false], "slip": [2.0, 0.0, false], "crush": [1.0, 0.0, true], "hunter": [1.0, 0.0, true], "lava": [1.0, 0.0, true],
	"fire": [1.0, 0.0, true], "luck": [1.0, 0.0, false], "time": [1.0, 0.0, true], "mine": [1.0, 0.0, false], "trap": [1.0, 0.0, false],
	"rad": [6.0, 10.0, false], "gravity": [5.0, 5.0, false], "lift": [3.0, 5.0, false], "phase": [2.0, 2.0, false], "taint": [4.0, 5.0, false], "emp": [1.0, 0.0, false],
	"collapse": [1.0, 0.0, true], "rubble": [3.0, 2.0, false],
}


static func nav(rec: Dictionary) -> Dictionary:
	var h := of(rec)
	if h.get("nav") is Dictionary:
		var n: Dictionary = h["nav"]
		return {"travel": float(_d(n.get("travel"), 1.0)), "enter": float(_d(n.get("enter"), 0.0)), "avoid": bool(n.get("avoid", false))}
	var row: Array = NAV.get(String(h.get("kind", "")), [1.0, 0.0, false])
	# (a mine is avoided by those who know it: KHAZ.zones carries who knows it; known here means it is avoided)
	return {"travel": float(row[0]), "enter": float(row[1]), "avoid": bool(row[2]) or h.has("mine")}


## KHAZ.MINES: what a mine carries (its effects at the blast, the blast's radius, what it leaves and for how long)
const MINES := {
	"frag": {"effects": [{"effect": "damage", "dose": 40.0}, {"effect": "bleed", "dose": 10.0}], "blast": 5.0},
	"incendiary": {"effects": [{"effect": "burn", "dose": 25.0}], "blast": 4.0, "leaves": {"kind": "heat", "danger": 0.7, "dose": 3.0, "shape": {"type": "cyl", "r": 4.0, "h": 2.0}, "radiant": {"reach": 4.0, "dose": 1.0}}, "life": 30.0},
	"cryo": {"effects": [{"effect": "freeze", "dose": 15.0}, {"effect": "paralysis", "dose": 2.0}], "blast": 5.0, "leaves": {"kind": "slip", "danger": 0.3, "shape": {"type": "cyl", "r": 5.0, "h": 0.5}}, "life": 120.0},
	"emp": {"effects": [{"effect": "emp", "dose": 100.0, "danger": 0.9}], "danger": 0.1, "blast": 8.0},
	"stun": {"effects": [{"effect": "shock", "dose": 10.0}, {"effect": "paralysis", "dose": 8.0}], "danger": 0.5, "blast": 4.0},
	"gas": {"effects": [{"effect": "suffocate", "dose": 5.0}], "blast": 3.0, "leaves": {"kind": "gas", "danger": 0.8, "dose": 1.0, "shape": {"type": "sphere", "r": 6.0}}, "life": 60.0},
	# (PORT-ONLY, krator/combat/kcombat_arms.gd's loads: the page's MINES do not have these yet. `explosive` and `freeze` are
	# the frag and the cryo by the names the party's kit gives them)
	"toxic": {"effects": [{"effect": "poison", "dose": 18.0}, {"effect": "suffocate", "dose": 1.5}], "blast": 4.0,
		"leaves": {"kind": "poison", "danger": 0.6, "dose": 2.5, "shape": {"type": "sphere", "r": 5.0}}, "life": 40.0},
	"gravity": {"effects": [{"effect": "crushing", "dose": 6.0}], "blast": 6.0, "danger": 0.7,
		"leaves": {"kind": "gravity", "danger": 0.7, "dose": 3.0, "shape": {"type": "cyl", "r": 5.0, "h": 4.0}, "move": {"speed": 0.4, "pull": 3.5, "still": 0.8}}, "life": 10.0},
	"explosive": {"effects": [{"effect": "damage", "dose": 40.0}, {"effect": "bleed", "dose": 10.0}], "blast": 5.0},
	"freeze": {"effects": [{"effect": "freeze", "dose": 15.0}, {"effect": "paralysis", "dose": 2.0}], "blast": 5.0, "leaves": {"kind": "slip", "danger": 0.3, "shape": {"type": "cyl", "r": 5.0, "h": 0.5}}, "life": 120.0},
}

## KTAGS.VOCAB.ambientKinds: the air and the cold everywhere, sampled from fields (KHazardSet.provide), each ramped from
## `start` (k 0) to `worst` (k 1); a row with `times` needs both fields and multiplies their ramps
const AMBIENT_FIELDS := ["pressure", "temperature", "rain", "ph", "dust", "ash", "alkali", "visibility", "submerged", "h2s", "co2_sat"]
const AMBIENT := {
	"dust": {"field": "dust", "start": 2.0, "worst": 50.0, "effect": "suffocate", "dose": 0.3, "danger": 0.4},
	"ash": {"field": "ash", "start": 1.0, "worst": 25.0, "effect": "suffocate", "dose": 0.5, "danger": 0.6},
	"caustic-dust": {"field": "alkali", "start": 0.05, "worst": 0.5, "times": {"field": "dust", "start": 1.0, "worst": 25.0}, "effect": "corrode", "dose": 0.4, "danger": 0.5},
	"acid-rain": {"field": "ph", "start": 4.0, "worst": 1.0, "times": {"field": "rain", "start": 0.0, "worst": 10.0}, "effect": "corrode", "dose": 0.5, "danger": 0.6},
	"thin-air": {"field": "pressure", "start": 0.6, "worst": 0.06, "effect": "suffocate", "dose": 1.0, "danger": 1.0},
	"cold": {"field": "temperature", "start": 0.0, "worst": -40.0, "effect": "freeze", "dose": 0.5, "danger": 0.7},
	"hot": {"field": "temperature", "start": 45.0, "worst": 70.0, "effect": "burn", "dose": 0.5, "danger": 0.6},
	# Planetary underwater column providers (`godot/deeps/dp_phys.gd`, active only when submerged / high-baric):
	"submerged-drown": {"field": "submerged", "start": 0.05, "worst": 1.0, "effect": "drown", "dose": 0.55, "danger": 0.85},
	"hydrostatic-crush": {"field": "pressure", "start": 10.0, "worst": 48.0, "effect": "crushing", "dose": 4.5, "danger": 1.0},
	"h2s-still": {"field": "h2s", "start": 0.5, "worst": 16.0, "effect": "suffocate", "dose": 3.5, "danger": 1.0},
	"limnic-co2": {"field": "co2_sat", "start": 0.30, "worst": 0.95, "effect": "suffocate", "dose": 2.8, "danger": 0.95},
	"acid-water": {"field": "ph", "start": 3.5, "worst": 1.5, "times": {"field": "submerged", "start": 0.0, "worst": 1.0}, "effect": "corrode", "dose": 1.4, "danger": 0.8},
}
const DUST_SIGHT := {"c": 56.0, "p": 1.25}        # VOCAB.dustSight: V km = (c / C)^(1/p), C mg/m3
const SIGHT_THRESHOLD := 0.02                      # VOCAB.sightContrast.threshold (Koschmieder)

## the named state functions (KHAZ.STATES): name -> Callable(rec, h, t: float, speed: float, x: float, z: float) ->
## {state, k, on, ...}; x and z are NAN when the caller asks for the record as a whole. Each family registers its own
## from krator/hazard/states/ (KHazard.load_states()); a record naming one that is not registered is steady, and says so
static var STATES: Dictionary = {}
static var speed := 1.0                 # KHAZ.speed: a page's compression of slow phases (1)
static var _states_loaded := false
static var _families: Array = []        # the loaded states/*.gd scripts (their static cur_y gets the walker's height)
static var missing_states: Dictionary = {}

static var trips: Dictionary = {}
static var disarmed: Dictionary = {}
static var spent: Dictionary = {}
static var duds: Dictionary = {}
static var found: Dictionary = {}


## every states/*.gd family registers its functions (each file's static register(states: Dictionary))
static func load_states() -> void:
	if _states_loaded:
		return
	_states_loaded = true
	var dir := DirAccess.open("res://krator/hazard/states")
	if dir == null:
		return
	var names := PackedStringArray()
	for f: String in dir.get_files():
		if f.ends_with(".gd"):
			names.append(f)
	names.sort()
	for f: String in names:
		var scr := load("res://krator/hazard/states/" + f) as GDScript
		if scr != null and scr.has_method("register"):
			scr.call("register", STATES)
			_families.append(scr)


## let go of every family's bound state (Callables held in static vars crash Godot at exit): a host calls it on quit,
## KHazardSet when the last one leaves the tree, every test before it quits. The next query loads them again
static func shutdown() -> void:
	for scr_v: Variant in _families:
		var scr := scr_v as GDScript
		if scr != null and scr.has_method("reset"):
			scr.call("reset")
	_families.clear()
	STATES.clear()
	_states_loaded = false


static func reset() -> void:
	trips.clear()
	disarmed.clear()
	spent.clear()
	duds.clear()
	found.clear()


static func _d(v: Variant, x: Variant) -> Variant:
	return x if v == null else v


## KHAZ.make: a filled hazard from a record's tags.hazard (its kind's row fills what it leaves out)
static func make(h: Dictionary) -> Dictionary:
	var kind := String(h.get("kind", ""))
	if not KINDS.has(kind):
		push_error("KHazard.make: unknown kind %s" % kind)
		return {}
	var K: Dictionary = KINDS[kind]
	var out := {"kind": kind, "effect": h["effect"] if h.has("effect") else K["effect"],
		"danger": float(_d(h.get("danger"), K["danger"])), "dose": float(_d(h.get("dose"), K["dose"])),
		"falloff": String(_d(h.get("falloff"), K["falloff"])), "shape": (h["shape"] as Dictionary).duplicate(true) if h.get("shape") is Dictionary else null,
		"cycle": null, "trigger": null, "seed": h.get("seed"), "stateFn": h.get("stateFn"), "colour": String(_d(h.get("colour"), K["colour"]))}
	if h.get("cycle") is Dictionary:
		var c: Dictionary = h["cycle"]
		out["cycle"] = {"period": float(c["period"]), "warn": float(_d(c.get("warn"), 0.0)), "ramp": float(_d(c.get("ramp"), 0.0)),
			"on": float(c["on"]), "after": float(_d(c.get("after"), 0.0)), "afterK": float(_d(c.get("afterK"), 0.3)), "offset": c.get("offset"), "base": c.get("base")}
	var tg: Variant = h["trigger"] if h.has("trigger") else K.get("trigger")
	if tg is Dictionary:
		out["trigger"] = (tg as Dictionary).duplicate()
	for key: String in ["radiant", "soak", "time"]:
		var v: Variant = h[key] if h.has(key) else K.get(key)
		if v is Dictionary:
			var kv: Dictionary = K.get(key, {}) if K.get(key) is Dictionary else {}
			var m: Dictionary = kv.duplicate()
			m.merge(v as Dictionary, true)
			out[key] = m
	if out.has("radiant") and not (out["radiant"] as Dictionary).has("danger"):
		out["radiant"]["danger"] = out["danger"]
	if out.has("soak") and not (out["soak"] as Dictionary).has("out"):
		out["soak"]["out"] = out["soak"]["full"]
	var mn: Variant = h["mine"] if h.has("mine") else K.get("mine")
	if mn is Dictionary:
		var km: Dictionary = K.get("mine", {}) if K.get("mine") is Dictionary else {}
		var M := {"blast": float(_d(mn.get("blast"), _d(km.get("blast"), 4.0))), "arm": float(_d(mn.get("arm"), _d(km.get("arm"), 0.0))),
			"dud": float(_d(mn.get("dud"), _d(km.get("dud"), 0.0))), "laid": mn.get("laid"), "owner": mn.get("owner"),
			"known": (mn.get("known", []) as Array).duplicate(), "exposed": bool(mn.get("exposed", false)), "load": mn.get("load")}
		if mn.get("leaves") is Dictionary:
			M["leaves"] = (mn["leaves"] as Dictionary).duplicate(true)
			M["life"] = float(_d(mn.get("life"), 30.0))
		out["mine"] = M
	if h.get("effects") is Array:
		var es: Array = []
		for e_v: Variant in h["effects"]:
			var e: Dictionary = e_v
			es.append({"effect": e["effect"], "dose": float(_d(e.get("dose"), out["dose"])), "danger": float(_d(e.get("danger"), out["danger"]))})
		out["effects"] = es
	if h.get("until") != null:
		out["until"] = float(h["until"])
	# the fields this port's make does not fill (the env's crust, under, night, front, a tide, `raw`, move ...) ride as given
	for k: Variant in h:
		if not out.has(k):
			out[k] = h[k]
	return out


## a record from a hazard (`at` a Vector3 or [x, y, z]): the export's shape, filled
static func record(id: String, at: Variant, h: Dictionary, ry: float = 0.0) -> Dictionary:
	var a: Array = [at.x, at.y, at.z] if at is Vector3 else at
	return {"id": id, "at": a, "ry": ry, "hazard": make(h)}


## the record's filled hazard (an exported record carries it filled; a registry record's tags.hazard is filled here)
static func of(rec: Dictionary) -> Dictionary:
	if rec.get("hazard") is Dictionary:
		return rec["hazard"]
	if rec.get("tags") is Dictionary and (rec["tags"] as Dictionary).get("hazard") is Dictionary:
		rec["hazard"] = make(rec["tags"]["hazard"])
		return rec["hazard"]
	return {}


## the shape, with the record's footprint filled in (KHAZ.fill)
static func shape(rec: Dictionary) -> Dictionary:
	if rec.get("_shape") is Dictionary:
		return rec["_shape"]
	var h := of(rec)
	var s: Dictionary = {}
	if h.get("shape") is Dictionary:
		s = (h["shape"] as Dictionary).duplicate(true)
	elif rec.get("shape") is Dictionary:
		s = (rec["shape"] as Dictionary).duplicate(true)
	var size: Array = rec.get("size", []) if rec.get("size") is Array else []
	if s.is_empty():
		s = {"type": "box", "w": float(size[0]), "d": float(size[1]), "h": float(_d(size[2] if size.size() > 2 else null, 2.0))} if not size.is_empty() \
			else {"type": "cyl", "r": float(_d(rec.get("r"), 1.0)), "h": float(_d(rec.get("h"), 2.0))}
	var t := String(s["type"])
	if t in ["cyl", "sphere"] and s.get("r") == null:
		s["r"] = float(rec["r"]) if rec.get("r") != null else (maxf(float(size[0]), float(size[1])) / 2.0 if not size.is_empty() else 1.0)
	if t in ["cyl", "poly"] and s.get("h") == null:
		s["h"] = float(rec["h"]) if rec.get("h") != null else (float(size[2]) if size.size() > 2 else 2.0)
	if t == "box":
		if s.get("w") == null:
			s["w"] = float(size[0]) if not size.is_empty() else 2.0 * float(_d(rec.get("r"), 1.0))
		if s.get("d") == null:
			s["d"] = float(size[1]) if not size.is_empty() else 2.0 * float(_d(rec.get("r"), 1.0))
		if s.get("h") == null:
			s["h"] = float(size[2]) if size.size() > 2 else float(_d(rec.get("h"), 2.0))
	rec["_shape"] = s
	return s


static func _at(rec: Dictionary) -> Vector3:
	var a: Array = rec["at"]
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


static func _in_poly(P: Array, x: float, z: float) -> bool:
	var c := false
	var j := P.size() - 1
	for i in P.size():
		var a: Array = P[i]
		var b: Array = P[j]
		if (float(a[1]) > z) != (float(b[1]) > z) and x < (float(b[0]) - float(a[0])) * (z - float(a[1])) / (float(b[1]) - float(a[1])) + float(a[0]):
			c = not c
		j = i
	return c


static func _edge_d(P: Array, x: float, z: float) -> float:
	var m := INF
	var j := P.size() - 1
	for i in P.size():
		var a: Array = P[j]
		var b: Array = P[i]
		var dx := float(b[0]) - float(a[0])
		var dz := float(b[1]) - float(a[1])
		var L2 := dx * dx + dz * dz
		var t := clampf(((x - float(a[0])) * dx + (z - float(a[1])) * dz) / L2, 0.0, 1.0) if L2 > 0.0 else 0.0
		m = minf(m, Vector2(float(a[0]) + dx * t - x, float(a[1]) + dz * t - z).length())
		j = i
	return m


static func _local(rec: Dictionary, dx: float, dz: float) -> Vector2:
	var ry := float(_d(rec.get("ry"), 0.0))
	var c := cos(ry)
	var sn := sin(ry)
	return Vector2(dx * c - dz * sn, dx * sn + dz * c)


## -1 outside the shape, else the fraction from the core (0) to the edge (1). y: the point's height (NAN: any height)
static func inside(rec: Dictionary, p: Vector3, use_y: bool = true) -> float:
	var s := shape(rec)
	var at := _at(rec)
	var dx := p.x - at.x
	var dz := p.z - at.z
	var t := String(s["type"])
	if t == "sphere":
		var dy := (p.y - (at.y + float(_d(s.get("y0"), 0.0)))) if use_y else 0.0
		var q := Vector3(dx, dy, dz).length()
		return q / float(s["r"]) if q <= float(s["r"]) else -1.0
	if use_y:
		var y0 := at.y + float(_d(s.get("y0"), 0.0))
		var y1 := at.y + float(_d(s.get("y1"), s.get("h")))
		if p.y < y0 or p.y > y1:
			return -1.0
	if t == "cyl":
		var r := Vector2(dx, dz).length()
		return r / float(s["r"]) if r <= float(s["r"]) else -1.0
	var l := _local(rec, dx, dz)
	if t == "box":
		var fx := absf(l.x) / (float(s["w"]) / 2.0)
		var fz := absf(l.y) / (float(s["d"]) / 2.0)
		return maxf(fx, fz) if fx <= 1.0 and fz <= 1.0 else -1.0
	if not _in_poly(s["pts"], l.x, l.y):
		return -1.0
	return maxf(0.0, 1.0 - _edge_d(s["pts"], l.x, l.y) / float(_d(s.get("edge"), 2.0)))


## metres outside the shape (0 inside it): what radiant heat falls with
static func beyond(rec: Dictionary, p: Vector3, use_y: bool = true) -> float:
	var s := shape(rec)
	var at := _at(rec)
	var dx := p.x - at.x
	var dz := p.z - at.z
	var t := String(s["type"])
	if t == "sphere":
		var dy := (p.y - (at.y + float(_d(s.get("y0"), 0.0)))) if use_y else 0.0
		return maxf(0.0, Vector3(dx, dy, dz).length() - float(s["r"]))
	var v := 0.0
	if use_y:
		var y0 := at.y + float(_d(s.get("y0"), 0.0))
		var y1 := at.y + float(_d(s.get("y1"), s.get("h")))
		v = y0 - p.y if p.y < y0 else (p.y - y1 if p.y > y1 else 0.0)
	var e := 0.0
	if t == "cyl":
		e = maxf(0.0, Vector2(dx, dz).length() - float(s["r"]))
	else:
		var l := _local(rec, dx, dz)
		if t == "box":
			e = Vector2(maxf(0.0, absf(l.x) - float(s["w"]) / 2.0), maxf(0.0, absf(l.y) - float(s["d"]) / 2.0)).length()
		else:
			e = 0.0 if _in_poly(s["pts"], l.x, l.y) else _edge_d(s["pts"], l.x, l.y)
	return sqrt(e * e + v * v) if v != 0.0 else e


static func fall(kind: String, f: float) -> float:
	if kind == "none":
		return 1.0
	if kind == "linear":
		return 1.0 - f
	var k := clampf(f, 0.0, 1.0)
	return 1.0 - k * k * (3.0 - 2.0 * k)


static func soak_k(h: Dictionary, t_in: float) -> float:
	if not h.has("soak"):
		return 1.0
	var s: Dictionary = h["soak"]
	return float(s["from"]) + (1.0 - float(s["from"])) * minf(1.0, maxf(0.0, t_in) / float(s["full"]))


## KTRAPS.phase: the cycle's hashed phase of an id, 0..1
static func phase(id: String) -> float:
	return float(KRandT.hash_ints(0x7A9, [id.length(), KRandT.child(5, id)])) / 4294967296.0


## KTRAPS.cycle, the one clock: segs [[name, dur, k0, k1], ...], u = t + off wrapped to the length
static func cycle(segs: Array, t: float, off: float) -> Dictionary:
	var L := 0.0
	for g: Variant in segs:
		L += float((g as Array)[1])
	if not (L > 0.0):
		return {}
	var u := t + off
	u -= floorf(u / L) * L
	var i := 0
	while i < segs.size() - 1:
		if u < float(segs[i][1]):
			break
		u -= float(segs[i][1])
		i += 1
	var G: Array = segs[i]
	var k := float(G[2]) if float(G[2]) == float(G[3]) else float(G[2]) + (float(G[3]) - float(G[2])) * u / float(G[1])
	return {"state": G[0], "k": k, "i": i, "u": u, "left": float(G[1]) - u}


static func _cycle_state(h: Dictionary, id: String, t: float) -> Dictionary:
	var c: Dictionary = h["cycle"]
	var idle := float(c["period"]) - float(c["warn"]) - 2.0 * float(c["ramp"]) - float(c["on"]) - float(c["after"])
	var segs := [["warn", c["warn"], 0.0, 0.0], ["rising", c["ramp"], 0.0, 1.0], ["on", c["on"], 1.0, 1.0], ["falling", c["ramp"], 1.0, 0.0],
		["after", c["after"], c["afterK"], c["afterK"]], ["idle", idle, 0.0, 0.0]]
	var L := float(c["period"])
	var off := float(c["offset"]) if c.get("offset") != null else phase(String(_d(h.get("seed"), id))) * L
	var q := cycle(segs, t, off)
	if q.is_empty():
		return {"state": "steady", "k": 1.0, "on": true}
	var k := float(q["k"])
	if c.get("base") != null:
		k = float(c["base"]) + (1.0 - float(c["base"])) * k
	var o := {"state": q["state"], "k": k, "on": k > 0.0, "left": q["left"]}
	if q["state"] == "warn":
		o["warn"] = true
	return o


## the state now: {state, k (0..1: how much of its harm it does now), on, ...}. p: the point, for a record whose state
## differs across it (a fire's front, a rockburst's cell, a tide's line); null asks for the record as a whole
## y: the walker's height, for the families that read one (a tide's line, a front's flood, a lung's deck); NAN leaves
## their own cur_y as the caller set it
static func state(rec: Dictionary, t: float, p: Variant = null, y: float = NAN) -> Dictionary:
	var h := of(rec)
	var id := String(rec.get("id", ""))
	if h.is_empty():
		return {"state": "none", "k": 0.0, "on": false}
	if disarmed.has(id):
		return {"state": "disarmed", "k": 0.0, "on": false}
	if h.get("until") != null and t >= float(h["until"]):
		return {"state": "gone", "k": 0.0, "on": false}
	if h.has("mine"):
		var M: Dictionary = h["mine"]
		var hid := not (found.has(id) or bool(M["exposed"]))
		if spent.has(id):
			return {"state": "spent", "k": 0.0, "on": false}
		if duds.has(id):
			return {"state": "dud", "k": 0.0, "on": false}
		if M.get("laid") != null and t < float(M["laid"]) + float(M["arm"]):
			return {"state": "arming", "k": 0.0, "on": false, "left": float(M["laid"]) + float(M["arm"]) - t, "hidden": hid}
		return {"state": "armed", "k": 1.0, "on": true, "hidden": hid}
	if h.get("trigger") is Dictionary and trips.has(id):
		var u := t - float(trips[id])
		var rs := float(_d((h["trigger"] as Dictionary).get("reset"), 0.0))
		if u >= 0.0 and u < rs:
			return {"state": "resetting", "k": 0.0, "on": false, "left": rs - u}
	if h.get("stateFn") != null:
		var fn := String(h["stateFn"])
		load_states()
		if STATES.has(fn):
			var x := (p as Vector3).x if p is Vector3 else NAN
			var z := (p as Vector3).z if p is Vector3 else NAN
			# (the page threads the walker's height through its queries as CUR_Y; the families read their own cur_y)
			if is_nan(y):
				return (STATES[fn] as Callable).call(rec, h, t, speed, x, z)
			var was := {}
			for scr_v: Variant in _families:
				if "cur_y" in (scr_v as Object):
					was[scr_v] = (scr_v as Object).get("cur_y")
					(scr_v as Object).set("cur_y", y)
			var o: Dictionary = (STATES[fn] as Callable).call(rec, h, t, speed, x, z)
			for scr_v: Variant in was:
				(scr_v as Object).set("cur_y", was[scr_v])
			return o
		missing_states[fn] = true
	if h.get("cycle") is Dictionary:
		return _cycle_state(h, id, t)
	return {"state": "steady", "k": 1.0, "on": true}


static func _is_dud(rec: Dictionary, h: Dictionary) -> bool:
	var dud := float((h["mine"] as Dictionary)["dud"])
	if not (dud > 0.0):
		return false
	var sd := KRandT.child(0x4d494e, String(_d(h.get("seed"), rec.get("id"))))
	return KRandT.unit(KRandT.hash_ints(sd, [7])) < dud


## set it off at t: true when it was armed (its doses apply now)
static func trip(rec: Dictionary, t: float) -> bool:
	var h := of(rec)
	if not (h.get("trigger") is Dictionary) and not h.has("mine"):
		return false
	var s := String(state(rec, t)["state"])
	if s in ["resetting", "disarmed", "spent", "dud", "arming", "gone"]:
		return false
	var id := String(rec["id"])
	if h.has("mine"):
		if _is_dud(rec, h):
			duds[id] = true
			found[id] = true
			return false
		spent[id] = true
	trips[id] = t
	return true


static func disarm(rec: Dictionary, on: bool = true) -> void:
	if on:
		disarmed[String(rec["id"])] = true
	else:
		disarmed.erase(String(rec["id"]))


static func rearm(rec: Dictionary) -> void:
	var id := String(rec["id"])
	for d: Dictionary in [trips, disarmed, spent, duds]:
		d.erase(id)


static func _radiant_k(rec: Dictionary, h: Dictionary, p: Vector3, t: float) -> float:
	if not h.has("radiant"):
		return 0.0
	var reach := float(h["radiant"]["reach"])
	# a live fire's from its nearest burning (or smouldering) cell, inside its box or out (KHAZ radiantK's fire branch)
	if h.get("fire") is Dictionary:
		var fam := load("res://krator/hazard/states/traps_fire_lava.gd")
		var run: Object = fam.call("fire_run", rec)
		if run == null or not bool(run.get("ok")):
			return 0.0
		var F: Dictionary = h["fire"]
		var u := t - float(_d(F.get("lit"), 0.0))
		var burn := float(_d(F.get("burn"), 30.0))
		var sm := float(_d(F.get("smoulder"), 400.0))
		var sk := float(_d(F.get("smoulderK"), 0.3))
		var N := int(run.get("N"))
		var cs := float(run.get("cs"))
		var x0 := float(run.get("x0"))
		var z0 := float(run.get("z0"))
		var at: Dictionary = run.get("_at")
		var n := int(ceil(reach / cs))
		var ci := int(floor((p.x - x0) / cs + 0.5))
		var cj := int(floor((p.z - z0) / cs + 0.5))
		var best := 0.0
		for j in range(cj - n, cj + n + 1):
			for i in range(ci - n, ci + n + 1):
				if i < 0 or j < 0 or i >= N or j >= N:
					continue
				var A := float(at.get(j * N + i, INF))
				if not (A <= u):
					continue
				var k := 1.0 if u < A + burn else (sk if u < A + burn + sm else 0.0)
				if k <= 0.0:
					continue
				var e2 := Vector2(x0 + i * cs - p.x, z0 + j * cs - p.z).length()
				if e2 >= reach:
					continue
				var q2 := 1.0 - e2 / reach
				best = maxf(best, k * q2 * q2)
		return best
	var e := beyond(rec, p)
	if e >= reach:
		return 0.0
	var q := 1.0 - e / reach
	return q * q * float(state(rec, t, p, p.y)["k"])


## what it does at p now: {} when it does not reach it, else {dose, danger, state, radiant?}
static func hit(rec: Dictionary, p: Vector3, t: float, t_in: float = 0.0) -> Dictionary:
	var h := of(rec)
	if h.is_empty():
		return {}
	var f := inside(rec, p)
	var rk := _radiant_k(rec, h, p, t)
	var rd := float(h["radiant"]["dose"]) * rk if h.has("radiant") else 0.0
	if f < 0.0:
		if not (rd > 0.0):
			return {}
		return {"dose": rd, "danger": h["radiant"]["danger"], "state": {"state": "radiant", "k": rk, "on": true}, "radiant": true}
	var s := state(rec, t, p, p.y)
	var dd := 0.0 if h.has("mine") else float(h["dose"]) * fall(String(h["falloff"]), f) * float(s["k"]) * soak_k(h, t_in)
	if rd > dd:
		return {"dose": rd, "danger": h["radiant"]["danger"], "state": {"state": "radiant", "k": rk, "on": true}, "radiant": true}
	return {"dose": dd, "danger": h["danger"], "state": s, "f": f}


static func dose(rec: Dictionary, p: Vector3, t: float, t_in: float = 0.0) -> float:
	var o := hit(rec, p, t, t_in)
	return float(o.get("dose", 0.0)) * pool_k(rec, p.y)


## every effect's dose a second at p now, {effect: dose}: radiant heat is burn
static func doses(rec: Dictionary, p: Vector3, t: float, t_in: float = 0.0) -> Dictionary:
	var out := _doses(rec, p, t, t_in)
	var pk := pool_k(rec, p.y)
	if pk < 1.0:
		for e: Variant in out:
			out[e] = float(out[e]) * pk
	return out


static func _doses(rec: Dictionary, p: Vector3, t: float, t_in: float = 0.0) -> Dictionary:
	var h := of(rec)
	var o := hit(rec, p, t, t_in)
	var out := {}
	if o.is_empty():
		return out
	if bool(o.get("radiant", false)):
		out["burn"] = o["dose"]
		return out
	if h.get("effects") is Array and not h.has("mine"):
		var m := fall(String(h["falloff"]), float(o.get("f", 0.0))) * float(o["state"]["k"]) * soak_k(h, t_in)
		for e_v: Variant in h["effects"]:
			var e: Dictionary = e_v
			out[e["effect"]] = float(out.get(e["effect"], 0.0)) + float(e["dose"]) * m
		return out
	out["none" if h.get("effect") == null else h["effect"]] = o["dose"]      # (0 included, as the page gives it)
	return out


## a time field's scale at p: exp(ln(scale) x falloff x k), 1 outside one
static func time_of(rec: Dictionary, p: Vector3, t: float) -> float:
	var h := of(rec)
	if not h.has("time"):
		return 1.0
	var f := inside(rec, p)
	if f < 0.0:
		return 1.0
	return exp(log(float(h["time"]["scale"])) * fall(String(h["falloff"]), f) * float(state(rec, t, p, p.y)["k"]))


## the furthest a record reaches from its `at` (its shape plus its radiant reach), for a cheap cull
static func reach(rec: Dictionary) -> float:
	var s := shape(rec)
	var h := of(rec)
	var r := 0.0
	match String(s["type"]):
		"cyl", "sphere":
			r = float(s["r"])
		"box":
			r = Vector2(float(s["w"]), float(s["d"])).length() / 2.0
		_:
			for p_v: Variant in s["pts"]:
				r = maxf(r, Vector2(float(p_v[0]), float(p_v[1])).length())
	if h.has("mine"):
		r = maxf(r, float(h["mine"]["blast"]))
	return r + (float(h["radiant"]["reach"]) if h.has("radiant") else 0.0)


# ---- mines --------------------------------------------------------------------------------------------------------

## a mine record of a load (KHAZ.MINES), laid at t: its trigger a small disc, its blast the load's
static func mine(id: String, at: Variant, load: String, t: float = 0.0, o: Dictionary = {}) -> Dictionary:
	var L: Dictionary = MINES[load]
	var h := {"kind": "mine", "shape": {"type": "cyl", "r": float(o.get("r", 0.6)), "h": 1.0}, "effects": L["effects"],
		"mine": {"blast": L["blast"], "arm": float(o.get("arm", 0.0)), "laid": t, "dud": float(o.get("dud", 0.0)), "exposed": bool(o.get("exposed", false)), "load": load}}
	if L.has("danger"):
		h["danger"] = L["danger"]
	if L.has("leaves"):
		h["mine"]["leaves"] = L["leaves"]
		h["mine"]["life"] = L["life"]
	return record(id, at, h)


## a mine's blast at p: {f (0 at the mine .. 1 at its edge), doses: {effect: dose}}, {} outside it
static func blast(rec: Dictionary, p: Vector3) -> Dictionary:
	var h := of(rec)
	if not h.has("mine"):
		return {}
	var q := (p - _at(rec)).length()
	var f := q / float(h["mine"]["blast"])
	if f >= 1.0:
		return {}
	var m := fall(String(h["falloff"]), f)
	var D := {}
	if h.get("effects") is Array:
		for e_v: Variant in h["effects"]:
			var e: Dictionary = e_v
			D[e["effect"]] = float(D.get(e["effect"], 0.0)) + float(e["dose"]) * m
	elif h.get("effect") != null:
		D[h["effect"]] = float(h["dose"]) * m
	return {"f": f, "doses": D}


## the record a tripped mine leaves at t (burning ground, ice, a cloud), gone at t + its life; {} for none
static func leaves(rec: Dictionary, t: float) -> Dictionary:
	var h := of(rec)
	if not h.has("mine") or not (h["mine"] as Dictionary).has("leaves"):
		return {}
	var lv: Dictionary = (h["mine"]["leaves"] as Dictionary).duplicate(true)
	lv["until"] = t + float(h["mine"]["life"])
	return record(String(rec["id"]) + ":left", rec["at"], lv)


# ---- the ambient bridge (KHAZ.ambient, sight, seen, aim): the fields are the caller's, {field: value} at a point ----

static func ramp_k(row: Dictionary, v: float) -> float:
	var span := float(row["start"]) - float(row["worst"])
	if span == 0.0:
		return 0.0
	return clampf((float(row["start"]) - v) / span, 0.0, 1.0)


## [{kind, field, value, k, effect, dose, danger, times?, value2?}] where a field is past its row's start, the worst
## (danger x k) first. vals: the fields at the point (a field left out is not provided); guard {kind: 0..1} the gear's
static func ambient(vals: Dictionary, guard: Dictionary = {}) -> Array:
	var out: Array = []
	for name: String in AMBIENT:
		var row: Dictionary = AMBIENT[name]
		if not vals.has(row["field"]) or (row.has("times") and not vals.has(row["times"]["field"])):
			continue
		var v := float(vals[row["field"]])
		if is_nan(v) or is_inf(v):
			continue
		var k := ramp_k(row, v)
		var v2 := NAN
		if row.has("times") and k > 0.0:
			v2 = float(vals[row["times"]["field"]])
			if is_nan(v2) or is_inf(v2):
				continue
			k *= ramp_k(row["times"], v2)
		if not (k > 0.0):
			continue
		var g := clampf(float(guard[name]), 0.0, 1.0) if guard.get(name) != null else 0.0
		var o := {"kind": name, "field": row["field"], "value": v, "k": k, "effect": row["effect"], "dose": float(row["dose"]) * k * (1.0 - g), "danger": row["danger"]}
		if row.has("times"):
			o["times"] = row["times"]["field"]
			o["value2"] = v2
		out.append(o)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var wa := float(a["danger"]) * float(a["k"])
		var wb := float(b["danger"]) * float(b["k"])
		return wa > wb if wa != wb else String(a["kind"]) < String(b["kind"]))
	return out


## how far one sees (m): the nearer of the visibility field and what the dust and ash allow; {range, by}
static func sight(vals: Dictionary) -> Dictionary:
	var best := INF
	var by: Variant = null
	if vals.has("visibility"):
		var v := float(vals["visibility"])
		if not is_nan(v) and not is_inf(v) and v >= 0.0 and v < best:
			best = v
			by = "visibility"
	var cd := maxf(0.0, float(vals.get("dust", 0.0))) if not is_nan(float(vals.get("dust", 0.0))) else 0.0
	var ca := maxf(0.0, float(vals.get("ash", 0.0))) if not is_nan(float(vals.get("ash", 0.0))) else 0.0
	var C := cd + ca
	if C > 0.0:
		var m := 1000.0 * pow(float(DUST_SIGHT["c"]) / C, 1.0 / float(DUST_SIGHT["p"]))
		if m < best:
			best = m
			by = "ash" if ca > cd else "dust"
	return {"range": best, "by": by}


## what is left of a target's contrast at d metres in air whose sight is `range`: 1 point-blank, 0 at the range
static func seen(d: float, range_m: float) -> float:
	if not (range_m < INF):
		return 1.0
	if not (d < range_m):
		return 0.0
	var th := SIGHT_THRESHOLD
	return maxf(0.0, (exp(-log(1.0 / th) * d / range_m) - th) / (1.0 - th))


# ---- moving and pooling (21-core-hazard-flow.js: KHAZ.moveAt, drift, poolK) ----

static func _ss(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


## the pooled share at height y: 1 for a record without shape.pool (a sump's CO2 is deadly on the floor, gone `pool` m up)
static func pool_k(rec: Dictionary, y: float) -> float:
	var h := of(rec)
	if h.is_empty() or not (h.get("shape") is Dictionary) or (h["shape"] as Dictionary).get("pool") == null or is_nan(y):
		return 1.0
	var floor_y := float(rec["at"][1]) + float(_d((h["shape"] as Dictionary).get("y0"), 0.0))
	return 1.0 - _ss(0.0, float(h["shape"]["pool"]), y - floor_y)


## {speed, sink, slip, pull: Vector3 m/s, k} at p now, {} outside it or with no move
static func move_at(rec: Dictionary, p: Vector3, t: float) -> Dictionary:
	var h := of(rec)
	if h.is_empty() or not (h.get("move") is Dictionary):
		return {}
	var m: Dictionary = h["move"]
	var f := inside(rec, p)
	if f < 0.0:
		return {}
	var k := fall(String(h["falloff"]), f) * float(state(rec, t, p, p.y)["k"]) * pool_k(rec, p.y)
	var out := {"speed": 1.0 - (1.0 - float(_d(m.get("speed"), 1.0))) * k, "sink": float(_d(m.get("sink"), 0.0)) * k,
		"slip": float(_d(m.get("slip"), 0.0)) * k, "pull": Vector3.ZERO, "k": k}
	var pull := float(_d(m.get("pull"), 0.0))
	if pull > 0.0 and k > 0.0:
		var sh: Variant = h.get("shape")
		var to: Array = m["to"] if m.get("to") is Array else [0.0, float(_d((sh as Dictionary).get("y0"), 0.0)) if sh is Dictionary else 0.0, 0.0]
		var at := _at(rec)
		var tv := Vector3(at.x + float(to[0]) - p.x, at.y + float(to[1]) - p.y, at.z + float(to[2]) - p.z)
		var L := tv.length()
		if L > 1e-9:
			var still := float(_d(m.get("still"), 0.5))
			out["pull"] = tv * (pull * k * (_ss(0.0, still, L) if still > 0.0 else 1.0) / L)
	return out
