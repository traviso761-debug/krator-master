extends RefCounted
## The water family of KHazard's named state functions (KHazard.load_states() registers them by name):
##   'KHAZ.tide'     core/hazard/23-core-hazard-tide.js: a basin's tide over a ghat or slipway (dry, incoming, flooding,
##                   submerged, ebbing, drawdown), k by the water over the feet (smoothstep 0..tide.full)
##   'KHAZ.race'     the same file: a reversing tidal race (flood-race, slack, ebb-race, above), its pull along +-axis
##   'KHAZ.tsunami'  core/hazard/24-core-hazard-tsunami.js: calm, tremor_warn, drawdown_warn, bore_impact, inundated,
##                   backwash_scour, safe_refuge, above, dry, read from a bound wave at the point
## Hosts preload this file (no class_name: the global class cache stays as it is) and call the helpers:
##   bind_tide(basin, fn)             fn(t) -> a level (float) or {y, vy?, vRace?, drawdown?}; null unbinds
##   tide_sample(basin, t)            {y, vy, vRace (null or float), drawdown}: the tide's water level and its rate at t
##   bind_tsunami(key, src)           src: a Callable(x, z, t) -> sample dict (WATER.tsunami's hazardFn() shape), or a
##                                    Dictionary {sample: Callable(x, z, t), state_at: Callable(t), trimlineM} (an instance)
##   tsunami_sample(key, x, z, t)     the wave at a point: {phase, s, q, groundY, level, depth, wet, vx, vz, speed,
##                                    momentumFlux, boreFront, foam, exposedShelf, safeRefuge, seaBaseY, seaY, boreS, trimlineM}
##   tide_state / race_state / tsunami_state(rec, t, x, z, y)    the state with the walker's height y passed (NAN: none)
##   move_at(rec, x, z, t, y)         the race's or the surge's pull {speed, sink, slip, pull: Vector3, k}, {} outside
##   bench(p, o), race(p, o)          KHAZ.TIDE's builders (a record's raw tags.hazard); tsunami_zone(p, o) KHAZ.TSUNAMI.zone
##   fill(h)                          KHazard.make(h) with the tide, race and tsunami blocks validated and defaulted
##   tide_fields(h, id)               {tide?, race?, tsunami?} validated, {} with last_error set when bad
## GAPS (port what is pure): the walker's height. The page threads it through KHAZ.at/dose/doses/here/state as a module
## variable (CUR_Y); KHazard.state passes no y to a state function, so a host sets `cur_y` (NAN: none) around the call,
## or calls tide_state / race_state / tsunami_state with y. The wave itself (core/water/ext/64-core-water-tsunami.js,
## WATER.tsunami: bore speed, run-up, backwash) is not ported here: a host binds its own source (a port of that solver,
## or recorded samples, as tests/hazard/states/water_breath_test.gd does). Errors the page throws (an unbound basin, a bad
## block) set `last_error` and give state "invalid" with k 0 instead.

const KH := preload("res://krator/hazard/khazard.gd")

static var TIDES: Dictionary = {}
static var TSUNAMIS: Dictionary = {}
static var cur_y := NAN               ## the walker's height the page's CUR_Y carries (NAN: no height, the record's own)
static var last_error := ""

const TIDE_KEYS := ["basin", "full", "warnRate", "warnLead", "drawdownY"]
const RACE_KEYS := ["basin", "axis", "vMax", "slackV", "vyScale"]
const TS_KEYS := ["key", "trimlineM", "fullDepth", "fluxLethal"]


## (static methods by name, not lambdas: a lambda kept in KHazard.STATES outlives its script at exit and crashes it)
static func register(states: Dictionary) -> void:
	var me: GDScript = load("res://krator/hazard/states/water.gd")
	states["KHAZ.tide"] = Callable(me, "_st_tide")
	states["KHAZ.race"] = Callable(me, "_st_race")
	states["KHAZ.tsunami"] = Callable(me, "_st_tsunami")


static func _st_tide(rec: Dictionary, h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	return tide_state(rec, t, x, z, cur_y, h)


static func _st_race(rec: Dictionary, h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	return race_state(rec, t, x, z, cur_y, h)


static func _st_tsunami(rec: Dictionary, h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	return tsunami_state(rec, t, x, z, cur_y, h)


# ---- small things (the fragments' own d, sm, fall, clamp) ----------------------------------------------------------

static func _d(v: Variant, x: Variant) -> Variant:
	return x if v == null else v


static func _sm(a: float, b: float, x: float) -> float:
	if not (b > a):
		return 0.0 if x < a else 1.0
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _fall(kind: String, f: float) -> float:
	if kind == "none":
		return 1.0
	if kind == "linear":
		return 1.0 - f
	var k := clampf(f, 0.0, 1.0)
	return 1.0 - k * k * (3.0 - 2.0 * k)


static func _num(v: Variant) -> bool:
	return (v is float or v is int) and is_finite(float(v))


static func _bad(id: String, m: String) -> void:
	last_error = "KHAZ: %s: %s" % [id, m]


static func _invalid() -> Dictionary:
	return {"state": "invalid", "k": 0.0, "on": false, "error": last_error}


## the record's raw block: its tags.hazard as the kit gave it (a registry record), else its filled hazard (an export)
static func _raw(rec: Dictionary, h: Variant = null) -> Dictionary:
	if rec.get("tags") is Dictionary and (rec["tags"] as Dictionary).get("hazard") is Dictionary:
		return rec["tags"]["hazard"]
	if h is Dictionary:
		return h
	return KH.of(rec)


static func _at(rec: Dictionary, i: int) -> float:
	return float((rec["at"] as Array)[i])


# ---- validation (tideV, raceV, tsunamiV) --------------------------------------------------------------------------

static func _only(o: Variant, keys: Array, what: String, id: String) -> bool:
	if not (o is Dictionary):
		_bad(id, what + " is an object")
		return false
	for k: Variant in o:
		if not keys.has(k):
			_bad(id, "unknown field %s.%s (one of %s)" % [what, k, ", ".join(PackedStringArray(keys))])
			return false
	return true


static func _fin(v: Variant, w: String, id: String) -> Variant:
	if not _num(v):
		_bad(id, w + " must be a finite number")
		return null
	return float(v)


static func tide_v(td: Variant, id: String) -> Dictionary:
	if not _only(td, TIDE_KEYS, "tide", id):
		return {}
	if not (td.get("basin") is String) or String(td["basin"]) == "":
		_bad(id, "tide.basin must be a non-empty string")
		return {}
	var full: Variant = _fin(_d(td.get("full"), 1.4), "tide.full", id)
	var wr: Variant = _fin(_d(td.get("warnRate"), 0.0002), "tide.warnRate", id)
	var wl: Variant = _fin(_d(td.get("warnLead"), 600.0), "tide.warnLead", id)
	if full == null or wr == null or wl == null:
		return {}
	if not (float(full) > 0.0):
		_bad(id, "tide.full must be above 0 (m)")
		return {}
	if float(wr) < 0.0 or float(wl) < 0.0:
		_bad(id, "tide.warnRate and tide.warnLead must be 0 or more")
		return {}
	var dy: Variant = null
	if td.get("drawdownY") != null:
		dy = _fin(td["drawdownY"], "tide.drawdownY", id)
		if dy == null:
			return {}
	return {"basin": td["basin"], "full": full, "warnRate": wr, "warnLead": wl, "drawdownY": dy}


static func race_v(rc: Variant, id: String) -> Dictionary:
	if not _only(rc, RACE_KEYS, "race", id):
		return {}
	if not (rc.get("basin") is String) or String(rc["basin"]) == "":
		_bad(id, "race.basin must be a non-empty string")
		return {}
	var ax: Variant = rc.get("axis")
	if not (ax is Array) or (ax as Array).size() != 2 or not _num(ax[0]) or not _num(ax[1]):
		_bad(id, "race.axis must be [ux, uz]")
		return {}
	var L := Vector2(float(ax[0]), float(ax[1])).length()
	if not (L > 1e-9):
		_bad(id, "race.axis cannot be zero")
		return {}
	var vm: Variant = _fin(_d(rc.get("vMax"), 4.5), "race.vMax", id)
	var sv: Variant = _fin(_d(rc.get("slackV"), 0.35), "race.slackV", id)
	var vs: Variant = _fin(_d(rc.get("vyScale"), 1500.0), "race.vyScale", id)
	if vm == null or sv == null or vs == null:
		return {}
	if not (float(sv) >= 0.0 and float(vm) > float(sv)):
		_bad(id, "race.vMax must exceed race.slackV >= 0 (m/s)")
		return {}
	if not (float(vs) > 0.0):
		_bad(id, "race.vyScale must be above 0")
		return {}
	return {"basin": rc["basin"], "axis": [float(ax[0]) / L, float(ax[1]) / L], "vMax": vm, "slackV": sv, "vyScale": vs}


static func tsunami_v(ts: Variant, id: String) -> Dictionary:
	if not _only(ts, TS_KEYS, "tsunami", id):
		return {}
	var key: Variant = _d(ts.get("key"), "tsunami")
	if not (key is String) or String(key) == "":
		_bad(id, "tsunami.key must be a non-empty string")
		return {}
	var trim: Variant = null
	if ts.get("trimlineM") != null:
		trim = _fin(ts["trimlineM"], "tsunami.trimlineM", id)
		if trim == null:
			return {}
		if not (float(trim) > 0.0):
			_bad(id, "tsunami.trimlineM must be above 0 (m)")
			return {}
	var full: Variant = _fin(_d(ts.get("fullDepth"), 1.4), "tsunami.fullDepth", id)
	if full == null:
		return {}
	if not (float(full) > 0.0):
		_bad(id, "tsunami.fullDepth must be above 0 (m)")
		return {}
	var flux: Variant = _fin(_d(ts.get("fluxLethal"), 18.0), "tsunami.fluxLethal", id)
	if flux == null:
		return {}
	if not (float(flux) > 0.0):
		_bad(id, "tsunami.fluxLethal must be above 0 (m^3/s^2)")
		return {}
	return {"key": key, "trimlineM": trim, "fullDepth": full, "fluxLethal": flux}


## {tide?, race?, tsunami?} validated; {} with last_error set when a block is bad
static func tide_fields(h: Dictionary, id: String) -> Dictionary:
	last_error = ""
	var fn: Variant = h.get("stateFn")
	if fn == "KHAZ.tide" and h.get("tide") == null:
		_bad(id, "stateFn KHAZ.tide needs tags.hazard.tide")
		return {}
	if fn == "KHAZ.race" and h.get("race") == null:
		_bad(id, "stateFn KHAZ.race needs tags.hazard.race")
		return {}
	if fn == "KHAZ.tsunami" and h.get("tsunami") == null:
		_bad(id, "stateFn KHAZ.tsunami needs tags.hazard.tsunami")
		return {}
	var o := {}
	for k: String in ["tide", "race", "tsunami"]:
		if h.get(k) == null:
			continue
		var v := tide_v(h[k], id) if k == "tide" else (race_v(h[k], id) if k == "race" else tsunami_v(h[k], id))
		if v.is_empty():
			return {}
		o[k] = v
	return o


static func _fields(rec: Dictionary, h: Variant = null) -> Dictionary:
	return tide_fields(_raw(rec, h), String(_d(rec.get("id"), "record")))


## KHazard.make(h) with the blocks validated and filled in (the page's KHAZ.make once 23 and 24 are loaded)
static func fill(h: Dictionary) -> Dictionary:
	var out := KH.make(h)
	var f := tide_fields(h, "KHAZ.make")
	if f.is_empty() and last_error != "":
		return {}
	for k: Variant in f:
		out[k] = (f[k] as Dictionary).duplicate(true)
	return out


# ---- the tide ------------------------------------------------------------------------------------------------------

static func bind_tide(basin: String, fn: Variant) -> void:
	if fn == null or not (fn is Callable) or not (fn as Callable).is_valid():
		TIDES.erase(basin)
		return
	TIDES[basin] = fn


## {y, vy, vRace, drawdown} at t; {} with last_error set when the basin is not bound or its fn gives a bad level
static func tide_sample(basin: String, t: float) -> Dictionary:
	if not TIDES.has(basin):
		last_error = 'KHAZ: tidal basin "%s" is not bound (call KHAZ.bindTide("%s", fn))' % [basin, basin]
		return {}
	var fn: Callable = TIDES[basin]
	var s: Variant = fn.call(t)
	if s is float or s is int:
		if not is_finite(float(s)):
			last_error = 'KHAZ.tideSample: non-finite level for basin "%s"' % basin
			return {}
		var y1: Variant = fn.call(t + 1.0)
		var y0: Variant = fn.call(t - 1.0)
		var vy := (float(y1) - float(y0)) / 2.0 if (y1 is float or y1 is int) and (y0 is float or y0 is int) else 0.0
		return {"y": float(s), "vy": vy, "vRace": null, "drawdown": false}
	if not (s is Dictionary) or not _num(s.get("y")):
		last_error = 'KHAZ.tideSample: fn(t) for "%s" must return a finite y or {y, vy?, vRace?, drawdown?}' % basin
		return {}
	var vy2: Variant = s.get("vy")
	if vy2 == null:
		var a: Variant = fn.call(t + 1.0)
		var b: Variant = fn.call(t - 1.0)
		vy2 = (float(a["y"]) - float(b["y"])) / 2.0 if a is Dictionary and b is Dictionary and _num(a.get("y")) and _num(b.get("y")) else 0.0
	if not _num(vy2) or (s.get("vRace") != null and not _num(s["vRace"])):
		_bad(basin, "vy and vRace must be finite numbers")
		return {}
	return {"y": float(s["y"]), "vy": float(vy2), "vRace": null if s.get("vRace") == null else float(s["vRace"]), "drawdown": bool(s.get("drawdown", false))}


## 'KHAZ.tide' with the walker's height y (NAN: none, the record's own height)
static func tide_state(rec: Dictionary, t: float, _x: float = NAN, _z: float = NAN, y: float = NAN, h: Variant = null) -> Dictionary:
	var F := _fields(rec, h)
	if not F.has("tide"):
		if last_error == "":
			_bad(String(_d(rec.get("id"), "record")), "no tide block")
		return _invalid()
	var td: Dictionary = F["tide"]
	var S := tide_sample(String(td["basin"]), t)
	if S.is_empty():
		return _invalid()
	var sy := float(S["y"])
	var svy := float(S["vy"])
	var is_draw := bool(S["drawdown"]) or (td["drawdownY"] != null and sy <= float(td["drawdownY"]))
	var has_y := not is_nan(y)
	var ref_y := y if has_y else _at(rec, 1)
	var sub := sy - ref_y
	if sub > 0.0:
		var k := _sm(0.0, float(td["full"]), sub)
		var wr := float(td["warnRate"])
		var st := "flooding" if svy > wr else ("ebbing" if svy < -wr else "submerged")
		return {"state": st, "k": k, "on": k > 0.0, "level": sy, "depth": sub, "vy": svy}
	if is_draw:
		return {"state": "drawdown", "k": 0.0, "on": false, "warn": true, "above": has_y, "level": sy, "vy": svy}
	if svy > float(td["warnRate"]) and sy + svy * float(td["warnLead"]) > ref_y:
		return {"state": "incoming", "k": 0.0, "on": false, "warn": true, "above": has_y, "level": sy, "vy": svy}
	return {"state": "dry", "k": 0.0, "on": false, "above": has_y, "level": sy, "vy": svy}


static func _race_calc(rec: Dictionary, t: float, y: float, h: Variant = null) -> Dictionary:
	var F := _fields(rec, h)
	if not F.has("race"):
		if last_error == "":
			_bad(String(_d(rec.get("id"), "record")), "no race block")
		return {}
	var rc: Dictionary = F["race"]
	var S := tide_sample(String(rc["basin"]), t)
	if S.is_empty():
		return {}
	var v := float(S["vRace"]) if S["vRace"] != null else float(S["vy"]) * float(rc["vyScale"])
	var vm := absf(v)
	if not is_nan(y) and y > float(S["y"]):
		return {"rc": rc, "S": S, "v": v, "k": 0.0, "above": true, "state": "above"}
	if vm <= float(rc["slackV"]):
		return {"rc": rc, "S": S, "v": v, "k": 0.0, "above": false, "state": "slack"}
	var k := _sm(float(rc["slackV"]), float(rc["vMax"]), vm)
	return {"rc": rc, "S": S, "v": v, "k": k, "above": false, "state": "flood-race" if v > 0.0 else "ebb-race"}


## 'KHAZ.race' with the walker's height y (NAN: none)
static func race_state(rec: Dictionary, t: float, _x: float = NAN, _z: float = NAN, y: float = NAN, h: Variant = null) -> Dictionary:
	var R := _race_calc(rec, t, y, h)
	if R.is_empty():
		return _invalid()
	var o := {"state": R["state"], "k": R["k"], "on": float(R["k"]) > 0.0, "level": R["S"]["y"], "v": R["v"]}
	if bool(R["above"]):
		o["above"] = true
	return o


static func _race_move_at(rec: Dictionary, x: float, z: float, t: float, y: float) -> Dictionary:
	var h := KH.of(rec)
	var f := KH.inside(rec, Vector3(x, 0.0 if is_nan(y) else y, z), not is_nan(y))
	if f < 0.0:
		return {}
	var R := _race_calc(rec, t, y)
	if R.is_empty() or not (float(R["k"]) > 0.0):
		return {"speed": 1.0, "sink": 0.0, "slip": 0.0, "pull": Vector3.ZERO, "k": 0.0}
	var w := _fall(String(h["falloff"]), f)
	var ke := w * float(R["k"])
	var mv: Variant = h.get("move")
	var sp0 := float(mv["speed"]) if mv is Dictionary and (mv as Dictionary).get("speed") != null else 0.45
	var ax: Array = R["rc"]["axis"]
	var v := float(R["v"])
	return {"speed": 1.0 - (1.0 - sp0) * ke, "sink": 0.0, "slip": 0.0, "pull": Vector3(float(ax[0]) * v * w, 0.0, float(ax[1]) * v * w), "k": ke}


# ---- the tsunami ---------------------------------------------------------------------------------------------------

static func bind_tsunami(key: String, src: Variant) -> void:
	if src == null:
		TSUNAMIS.erase(key)
		return
	var is_obj: bool = src is Dictionary and (src as Dictionary).get("sample") is Callable and (src as Dictionary).get("state_at") is Callable
	if not is_obj and not (src is Callable):
		last_error = "KHAZ.bindTsunami: pass a WATER.tsunami instance or fn(x, z, t)"
		return
	TSUNAMIS[key] = src


## the bound wave at (x, z, t), normalised; {} with last_error set when the key is not bound or the sample is bad
static func tsunami_sample(key: String, x: float, z: float, t: float) -> Dictionary:
	if not TSUNAMIS.has(key):
		last_error = 'KHAZ: tsunami "%s" is not bound (call KHAZ.bindTsunami("%s", tsOrFn))' % [key, key]
		return {}
	var src: Variant = TSUNAMIS[key]
	var tv := 0.0 if is_nan(t) else t
	var qx := 0.0 if is_nan(x) else x
	var qz := 0.0 if is_nan(z) else z
	if src is Dictionary:
		var st: Dictionary = (src["state_at"] as Callable).call(tv)
		var sp: Dictionary = (src["sample"] as Callable).call(qx, qz, tv)
		return {"phase": sp.get("phase"), "s": sp.get("s"), "q": sp.get("q"), "groundY": sp.get("groundY"), "level": sp.get("level"),
			"depth": sp.get("depth"), "wet": bool(sp.get("wet", false)), "vx": float(_d(sp.get("vx"), 0.0)), "vz": float(_d(sp.get("vz"), 0.0)),
			"speed": float(_d(sp.get("speed"), 0.0)), "momentumFlux": float(_d(sp.get("momentumFlux"), 0.0)),
			"boreFront": float(_d(sp.get("boreFront"), 0.0)), "foam": float(_d(sp.get("foam"), 0.0)),
			"exposedShelf": bool(sp.get("exposedShelf", false)), "safeRefuge": bool(sp.get("safeRefuge", false)),
			"seaBaseY": float(_d(st.get("seaBaseY"), 0.0)), "seaY": _d(st.get("seaY"), sp.get("level")), "boreS": float(_d(st.get("boreS"), 0.0)),
			"trimlineM": (src as Dictionary).get("trimlineM")}
	var r: Variant = (src as Callable).call(qx, qz, tv)
	if not (r is Dictionary) or not (r.get("phase") is String):
		last_error = 'KHAZ.tsunamiSample: fn(x, z, t) for "%s" must return a sample object with phase' % key
		return {}
	var vals := {}
	var lvl: Variant = _fin(_d(r.get("level"), _d(r.get("seaY"), 0.0)), "level", key)
	var vx: Variant = _fin(_d(r.get("vx"), 0.0), "vx", key)
	var vz: Variant = _fin(_d(r.get("vz"), 0.0), "vz", key)
	if lvl == null or vx == null or vz == null:
		return {}
	var spd: Variant = Vector2(float(vx), float(vz)).length() if r.get("speed") == null else _fin(r["speed"], "speed", key)
	var dep: Variant = _fin(_d(r.get("depth"), 0.0), "depth", key)
	if spd == null or dep == null:
		return {}
	var wet := bool(r.get("wet", false))
	var flux: Variant = (float(dep) * float(spd) * float(spd) if wet else 0.0) if r.get("momentumFlux") == null else _fin(r["momentumFlux"], "momentumFlux", key)
	if flux == null:
		return {}
	for k: String in ["s", "q", "boreFront", "foam", "seaBaseY", "boreS"]:
		vals[k] = _fin(_d(r.get(k), 0.0), k, key)
		if vals[k] == null:
			return {}
	vals["seaY"] = _fin(_d(r.get("seaY"), lvl), "seaY", key)
	if vals["seaY"] == null:
		return {}
	for k: String in ["groundY", "trimlineM"]:
		vals[k] = null
		if r.get(k) != null:
			vals[k] = _fin(r[k], k, key)
			if vals[k] == null:
				return {}
	return {"phase": r["phase"], "s": vals["s"], "q": vals["q"], "groundY": vals["groundY"], "level": lvl, "depth": dep, "wet": wet,
		"vx": vx, "vz": vz, "speed": spd, "momentumFlux": flux, "boreFront": vals["boreFront"], "foam": vals["foam"],
		"exposedShelf": bool(r.get("exposedShelf", false)), "safeRefuge": bool(r.get("safeRefuge", false)), "seaBaseY": vals["seaBaseY"],
		"seaY": vals["seaY"], "boreS": vals["boreS"], "trimlineM": vals["trimlineM"]}


## the page's evalAt: {st, S, wetHere}; x, z NAN: the record's own place; y NAN: no walker's height
static func tsunami_eval(rec: Dictionary, t: float, x: float, z: float, y: float, h: Variant = null) -> Dictionary:
	var F := _fields(rec, h)
	if not F.has("tsunami"):
		if last_error == "":
			_bad(String(_d(rec.get("id"), "record")), "no tsunami block")
		return {}
	var ts: Dictionary = F["tsunami"]
	var qx := _at(rec, 0) if is_nan(x) else x
	var qz := _at(rec, 2) if is_nan(z) else z
	var has_y := not is_nan(y)
	var S := tsunami_sample(String(ts["key"]), qx, qz, t)
	if S.is_empty():
		return {}
	var at_y := _at(rec, 1)
	var trim_m: float = float(ts["trimlineM"]) if ts["trimlineM"] != null else (float(S["trimlineM"]) if S["trimlineM"] != null else 28.0)
	var trim_elev := float(S["seaBaseY"]) + trim_m
	var ground: Variant = S["groundY"]
	var ref_y: float = y if has_y else (maxf(at_y, float(ground)) if ground != null else at_y)
	var sea_y: Variant = S["seaY"]
	if S["phase"] == "calm":
		return {"st": {"state": "calm", "k": 0.0, "on": false, "level": sea_y}, "S": S, "wetHere": false}
	if ref_y >= trim_elev or (not has_y and bool(S["safeRefuge"]) and at_y >= (0.0 if ground == null else float(ground))):
		return {"st": {"state": "safe_refuge", "k": 0.0, "on": false, "above": true, "trimlineM": trim_m, "level": sea_y}, "S": S, "wetHere": false}
	var wet := bool(S["wet"])
	var level := float(S["level"])
	var sub_depth := 0.0
	if has_y:
		sub_depth = level - y if wet else 0.0
	else:
		var base_y := maxf(at_y, float(ground)) if ground != null else at_y
		sub_depth = maxf(0.0, level - base_y) if wet else 0.0
	var wet_here := wet and sub_depth > 0.0
	var phase := String(S["phase"])
	if not wet_here and (phase == "tremor" or phase == "drawdown" or (phase == "bore" and float(S["s"]) > float(S["boreS"]))):
		return {"st": {"state": "tremor_warn" if phase == "tremor" else "drawdown_warn", "k": 0.0, "on": false, "warn": true, "level": sea_y, "boreS": S["boreS"]},
			"S": S, "wetHere": false}
	if not wet_here:
		var is_above := has_y and wet and y >= level
		return {"st": {"state": "above" if is_above else "dry", "k": 0.0, "on": false, "above": is_above, "level": sea_y}, "S": S, "wetHere": false}
	var flux_ratio := clampf(float(S["momentumFlux"]) / float(ts["fluxLethal"]), 0.0, 1.0)
	var full := float(ts["fullDepth"])
	if phase == "backwash":
		var k_sub := _sm(0.08, full, sub_depth)
		var k_back := clampf(k_sub + (1.0 - k_sub) * flux_ratio, 0.0, 1.0)
		return {"st": {"state": "backwash_scour", "k": k_back, "on": k_back > 0.0, "level": level, "depth": sub_depth, "speed": S["speed"],
			"momentumFlux": S["momentumFlux"]}, "S": S, "wetHere": true}
	if float(S["boreFront"]) > 0.25:
		var k_bore := clampf(maxf(_sm(0.1, full, sub_depth), flux_ratio), 0.0, 1.0)
		return {"st": {"state": "bore_impact", "k": k_bore, "on": k_bore > 0.0, "level": level, "depth": sub_depth, "boreFront": S["boreFront"],
			"speed": S["speed"], "momentumFlux": S["momentumFlux"]}, "S": S, "wetHere": true}
	var k_inun := _sm(0.1, full, sub_depth)
	return {"st": {"state": "inundated", "k": k_inun, "on": k_inun > 0.0, "level": level, "depth": sub_depth, "speed": S["speed"],
		"momentumFlux": S["momentumFlux"]}, "S": S, "wetHere": true}


## 'KHAZ.tsunami' with the point (x, z; NAN: the record's own) and the walker's height y (NAN: none)
static func tsunami_state(rec: Dictionary, t: float, x: float = NAN, z: float = NAN, y: float = NAN, h: Variant = null) -> Dictionary:
	var E := tsunami_eval(rec, t, x, z, y, h)
	if E.is_empty():
		return _invalid()
	return E["st"]


static func _tsunami_move_at(rec: Dictionary, x: float, z: float, t: float, y: float) -> Dictionary:
	var h := KH.of(rec)
	var f := KH.inside(rec, Vector3(x, 0.0 if is_nan(y) else y, z), not is_nan(y))
	if f < 0.0:
		return {}
	var E := tsunami_eval(rec, t, x, z, y)
	if E.is_empty() or not bool(E["wetHere"]) or not (float(E["st"]["k"]) > 0.0):
		return {"speed": 1.0, "sink": 0.0, "slip": 0.0, "pull": Vector3.ZERO, "k": 0.0}
	var w := _fall(String(h["falloff"]), f)
	var ke := w * float(E["st"]["k"])
	var mv: Dictionary = h["move"] if h.get("move") is Dictionary else {}
	var sp0 := float(_d(mv.get("speed"), 0.35))
	var sk0 := float(_d(mv.get("sink"), 0.0))
	var sl0 := float(_d(mv.get("slip"), 0.45))
	return {"speed": 1.0 - (1.0 - sp0) * ke, "sink": sk0 * ke, "slip": sl0 * ke,
		"pull": Vector3(float(E["S"]["vx"]) * w, 0.0, float(E["S"]["vz"]) * w), "k": ke}


## the page's KHAZ.moveAt once 21, 23 and 24 are loaded: a surge's or a race's pull at (x, z) and height y (NAN: any
## height), {} outside it; any other record goes to KHazard.move_at (21's moveAt) at y (0 when NAN)
static func move_at(rec: Dictionary, x: float, z: float, t: float, y: float = NAN) -> Dictionary:
	var raw := _raw(rec)
	if raw.get("tsunami") != null:
		return _tsunami_move_at(rec, x, z, t, y)
	if raw.get("race") != null:
		return _race_move_at(rec, x, z, t, y)
	return KH.move_at(rec, Vector3(x, 0.0 if is_nan(y) else y, z), t)


# ---- the builders (KHAZ.TIDE.bench, KHAZ.TIDE.race, KHAZ.TSUNAMI.zone) --------------------------------------------

static func _area(p: Variant, hh: float) -> Dictionary:
	if p is Array:
		if (p as Array).size() < 3:
			last_error = "KHAZ.TIDE: a polygon needs 3 or more [dx, dz]"
			return {}
		return {"type": "poly", "pts": (p as Array).duplicate(true), "h": hh, "edge": 2.0}
	if p is Dictionary and p.get("w") != null and p.get("d") != null:
		return {"type": "box", "w": float(p["w"]), "d": float(p["d"]), "h": float(_d(p.get("h"), hh))}
	if not (_num(p) and float(p) > 0.0):
		last_error = "KHAZ.TIDE: pass pts [[dx, dz]...], {w, d}, or radius > 0"
		return {}
	return {"type": "cyl", "r": float(p), "h": hh}


static func _over(h: Dictionary, o: Dictionary, skip: Array) -> Dictionary:
	for k: Variant in o:
		if not skip.has(k):
			h[k] = o[k]
	return h


## KHAZ.TIDE.bench: a ghat or slipway the tide covers (the raw tags.hazard)
static func bench(p: Variant, o: Dictionary = {}) -> Dictionary:
	var hh := float(_d(o.get("h"), 16.0))
	var sh := _area(p, hh)
	if sh.is_empty():
		return {}
	sh["y0"] = float(_d(o.get("y0"), -4.0))
	sh["y1"] = float(_d(o.get("y1"), hh))
	var td := {"basin": _d(o.get("basin"), "sound"), "full": _d(o.get("full"), 1.4), "warnRate": _d(o.get("warnRate"), 0.0002), "warnLead": _d(o.get("warnLead"), 600.0)}
	if o.get("drawdownY") != null:
		td["drawdownY"] = o["drawdownY"]
	return _over({"kind": "drown", "danger": 0.85, "dose": 0.6, "falloff": "none", "stateFn": "KHAZ.tide", "tide": td, "shape": sh,
		"move": {"speed": 0.55, "slip": 0.35}, "nav": {"travel": 2.0, "enter": 4.0, "avoid": false},
		"tell": {"colour": "#2a84b8", "fx": "foam", "sound": "chime", "sign": "tide-washed stone encrusted with oysters and tide-marks"}},
		o, ["basin", "full", "warnRate", "warnLead", "drawdownY", "h", "y0", "y1"])


## KHAZ.TIDE.race: a reversing race through narrows (the raw tags.hazard)
static func race(p: Variant, o: Dictionary = {}) -> Dictionary:
	var hh := float(_d(o.get("h"), 24.0))
	var sh := _area(p, hh)
	if sh.is_empty():
		return {}
	sh["y0"] = float(_d(o.get("y0"), -18.0))
	sh["y1"] = float(_d(o.get("y1"), _d(o.get("h"), 12.0)))
	var rc := {"basin": _d(o.get("basin"), "sound"), "axis": o["axis"] if o.get("axis") != null else [1.0, 0.0], "vMax": _d(o.get("vMax"), 4.8),
		"slackV": _d(o.get("slackV"), 0.35), "vyScale": _d(o.get("vyScale"), 1500.0)}
	return _over({"kind": _d(o.get("kind"), "grab"), "effect": "drown", "danger": 0.9, "dose": 0.75, "falloff": _d(o.get("falloff"), "smooth"),
		"stateFn": "KHAZ.race", "race": rc, "shape": sh, "move": {"speed": 0.4}, "nav": {"travel": 4.0, "enter": 12.0, "avoid": false},
		"tell": {"colour": "#1d9ec4", "fx": "eddy", "sound": "roar", "sign": "standing boils and reversing tidal eddies through the narrows"}},
		o, ["basin", "axis", "vMax", "slackV", "vyScale", "h", "y0", "y1"])


## KHAZ.TSUNAMI.zone: a run-up zone, filled (KHazard.make with the tsunami block validated); {} when bad
static func tsunami_zone(p: Variant, o: Dictionary = {}) -> Dictionary:
	var span := float(_d(o.get("h"), 48.0))
	var sh := _area(p, span)
	if sh.is_empty():
		return {}
	sh["y0"] = float(_d(o.get("y0"), -16.0))
	sh["y1"] = float(_d(o.get("y1"), span))
	var k_name: Variant = _d(o.get("key"), "tsunami")
	var bound: Variant = TSUNAMIS.get(k_name) if k_name is String else null
	var def_trim := float(bound["trimlineM"]) if bound is Dictionary and (bound as Dictionary).get("trimlineM") != null else 28.0
	var ts := {"key": k_name, "trimlineM": _d(o.get("trimlineM"), def_trim), "fullDepth": _d(o.get("fullDepth"), 1.4), "fluxLethal": _d(o.get("fluxLethal"), 18.0)}
	var raw := _over({"kind": _d(o.get("kind"), "drown"), "effect": o["effect"] if o.has("effect") else "drown", "danger": 0.95, "dose": 0.85,
		"falloff": _d(o.get("falloff"), "none"), "stateFn": "KHAZ.tsunami", "tsunami": ts, "shape": sh, "move": {"speed": 0.35, "slip": 0.45},
		"nav": {"travel": 3.0, "enter": 8.0, "avoid": false},
		"tell": {"colour": "#1b7ea8", "fx": "foam", "sound": "roar", "sign": "tsunami run-up trimline, salt-bleached wrack and refuge stairs"}},
		o, ["key", "trimlineM", "fullDepth", "fluxLethal", "h", "y0", "y1"])
	return fill(raw)
