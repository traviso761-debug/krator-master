extends RefCounted
## KHAZ.STATES the biome kits register (core/hazard/GODOT.md, "KHazard"): KHazard.load_states() calls register().
##   'GEYSER.state'     biomes/geyser/src/46-biome-geyser-layout.js: a geyser's heat on the one clock (warn the preplay, on
##                      the column, after the steam at afterK, idle the rest), phased by its authored offset. The page reads
##                      the geyser's live times (an erupt moves its clock) and the show's clock (GEYSER.SHOW.t); here those
##                      are `geysers` (key -> {period, pre, dur, steam, off}) and `geyser_show_t` (NAN: none), both empty by
##                      default, so a port without the kit reads the record's cycle with the same maths, as the page says
##   'KORONA.pitState'  biomes/korona/src/50-biome-korona-species.js: the punji pit, always a pit (k 1), hidden while its
##                      membrane is whole; the membrane (whole 720 s, tear .6, torn 120, regrow 360) on the record's
##                      tags.trap.membrane.phase. pit_state(p, t) is KORONA.pitState itself (hang, gap, scar, progress).
##                      The page also sets KHAZ.speed to KORONA.SPEED: a Godot world sets KHazard.speed itself
##   'GODT.lake'        biomes/godthrone/src/89c-host-lake.js: the Godthrone vent's lava lake. Its state is the page's
##                      time-lapse (LAKE.state: {phase, V, r}), bound here by bind_lake (by record id; the pit's centre is
##                      the record's `at`, or the state's x and z). lake_at(L, day) is the kit's LAKE.at, pure, given the
##                      pit's hypsometry: L = {VV (m3 under each metre from L0), n, E: {Q0, tau, T, days, crustDays, L0,
##                      coneTop}}. GAP: VV comes from the page's baked ground field and terrainH (the pit's cells and its
##                      lip): a Godot world must export it with the record (or build it from its own heightfield); it is not
##                      in the krator-hazard export yet
## The same numbers as the page: godot/tests/hazard/states/traps_kits_test.gd against golden_traps_kits.json.

const KORONA_MEMBRANE := {"whole": 720.0, "tear": 0.6, "torn": 120.0, "regrow": 360.0}
const DAY := 86400.0

static var geysers: Dictionary = {}
static var geyser_show_t := NAN
static var lakes: Dictionary = {}


static func register(states: Dictionary) -> void:
	# static functions, not lambdas: a lambda held in KHazard.STATES (a static var) crashes the engine at exit
	states["GEYSER.state"] = geyser_state
	states["KORONA.pitState"] = korona_pit
	states["GODT.lake"] = godt_lake


static func _js_str(v: Variant) -> String:
	if v is float and is_finite(v) and float(v) == floorf(v) and absf(v) < 1e21:
		return str(int(v))
	return str(v)


# ---- GEYSER.state ---------------------------------------------------------------------------------------------------

static func geyser_state(_rec: Dictionary, h: Dictionary, t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	var c: Dictionary = h["cycle"] if h.get("cycle") is Dictionary else {}
	var g: Variant = geysers.get(_js_str(h["seed"])) if h.get("seed") != null else null
	var T := geyser_show_t if not is_nan(geyser_show_t) else t
	var pre: float
	var dur: float
	var steam: float
	var period: float
	var off: float
	if g is Dictionary and g.get("period") != null and float(g["period"]) != 0.0:
		period = float(g["period"]); pre = float(g["pre"]); dur = float(g["dur"]); steam = float(g["steam"]); off = float(g["off"])
	elif not c.is_empty():
		period = float(c["period"]); pre = float(c["warn"]); dur = float(c["on"]); steam = float(c["after"]); off = -float(KHazard._d(c.get("offset"), 0.0))
	else:
		return {"state": "steady", "k": 1.0, "on": true}
	var ak := float(KHazard._d(c.get("afterK"), 0.25))
	var q := KHazard.cycle([["warn", pre, 0.0, 0.0], ["on", dur, 1.0, 1.0], ["after", steam, ak, ak], ["idle", maxf(0.0, period - pre - dur - steam), 0.0, 0.0]], T, -off)
	if q.is_empty():
		return {"state": "steady", "k": 1.0, "on": true}
	var o := {"state": q["state"], "k": q["k"], "on": float(q["k"]) > 0.0, "left": q["left"]}
	if q["state"] == "warn":
		o["warn"] = true
	return o


# ---- KORONA.pitState ------------------------------------------------------------------------------------------------

static func _sstep(a: float, b: float, x: float) -> float:
	x = clampf((x - a) / (b - a), 0.0, 1.0)
	return x * x * (3.0 - 2.0 * x)


## KORONA.pitState: the membrane at world time t, p {phase}: {state, hang, gap, scar, progress?}
static func pit_state(p: Dictionary, t: float) -> Dictionary:
	var c := KORONA_MEMBRANE
	var L: float = float(c["whole"]) + float(c["tear"]) + float(c["torn"]) + float(c["regrow"])
	var ph := float(p["phase"]) if p.get("phase") != null else 0.0
	var C := KHazard.cycle([["whole", c["whole"], 0.0, 0.0], ["tearing", c["tear"], 0.0, 1.0], ["torn", c["torn"], 1.0, 1.0], ["regrowing", c["regrow"], 0.0, 1.0]], t, ph * L)
	var u := float(C["u"])
	if C["state"] == "whole":
		return {"state": "whole", "hang": 0.0, "gap": 0.0, "scar": 1.0 - _sstep(0.0, float(c["whole"]) * 0.3, u)}
	if C["state"] == "tearing":
		var k := float(C["k"])
		return {"state": "tearing", "hang": k, "gap": k, "scar": 1.0}
	if C["state"] == "torn":
		return {"state": "torn", "hang": 1.0, "gap": 1.0, "scar": 1.0}
	var q := float(C["k"])
	return {"state": "regrowing", "hang": 1.0 - _sstep(0.0, 0.35, q), "gap": 1.0 - _sstep(0.2, 1.0, q), "scar": 1.0, "progress": q}


static func korona_pit(rec: Dictionary, _h: Dictionary, t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	var m: Variant = null
	if rec.get("tags") is Dictionary and rec["tags"].get("trap") is Dictionary:
		m = rec["tags"]["trap"].get("membrane")
	var s := pit_state(m if m is Dictionary else {}, t)
	return {"state": s["state"], "k": 1.0, "on": true, "hidden": s["state"] == "whole"}


# ---- GODT.lake ------------------------------------------------------------------------------------------------------

## the lake's state for a record (LAKE.state: {phase, V, r, x?, z?}); null unbinds
static func bind_lake(rec_id: String, s: Variant) -> void:
	if s == null:
		lakes.erase(rec_id)
	else:
		lakes[rec_id] = s


static func _lake_V(L: Dictionary, lv: float) -> float:
	var VV: Array = L["VV"]
	var n := int(L["n"])
	var f := clampf(lv - float(L["E"]["L0"]), 0.0, float(n - 1))
	var i := mini(n - 2, int(floorf(f)))
	return float(VV[i]) + (float(VV[i + 1]) - float(VV[i])) * (f - i)


static func _lake_Linv(L: Dictionary, v: float) -> float:
	var VV: Array = L["VV"]
	var n := int(L["n"])
	var L0 := float(L["E"]["L0"])
	if v <= 0.0:
		return L0
	if v >= float(VV[n - 1]):
		return L0 + n - 1
	var lo := 0
	var hi := n - 1
	while hi - lo > 1:
		var m := (lo + hi) >> 1
		if float(VV[m]) < v:
			lo = m
		else:
			hi = m
	return L0 + lo + (v - float(VV[lo])) / (float(VV[hi]) - float(VV[lo]))


static func _lake_A(L: Dictionary, lv: float) -> float:
	var VV: Array = L["VV"]
	var n := int(L["n"])
	var f := lv - float(L["E"]["L0"])
	if f <= 0.0:
		return 0.0
	var i := mini(n - 2, int(floorf(f)))
	return float(VV[i + 1]) - float(VV[i])


## LAKE.at(day): {day, phase 'before'|'erupting'|'crusting'|'frozen', Q, V, L, r, crust 0..1, drowned}
static func lake_at(L: Dictionary, day: float) -> Dictionary:
	var E: Dictionary = L["E"]
	var Q0 := float(E["Q0"])
	var tau := float(E["tau"])
	var T := float(E["T"])
	var cd := float(E["crustDays"])
	var t := day * DAY
	var v := 0.0 if t <= 0.0 else Q0 * tau * (1.0 - exp(-minf(t, T) / tau))
	var lv := _lake_Linv(L, v) if v > 0.0 else float(E["L0"])
	var q := 0.0 if t < 0.0 or t > T else Q0 * exp(-t / tau)
	var phase := "before" if day < 0.0 else ("erupting" if t <= T else ("crusting" if day <= float(E["days"]) + cd else "frozen"))
	var crust := 0.0
	if phase == "erupting":
		crust = clampf(1.0 - pow(q / Q0, 0.6), 0.0, 1.0) * 0.75
	elif phase == "crusting":
		crust = 0.75 + 0.25 * clampf((day - float(E["days"])) / cd, 0.0, 1.0)
	elif phase == "frozen":
		crust = 1.0
	return {"day": day, "phase": phase, "Q": q, "V": v, "L": lv, "r": sqrt(_lake_A(L, lv) / PI), "crust": crust, "drowned": lv > float(E["coneTop"])}


static func godt_lake(rec: Dictionary, _h: Dictionary, _t: float, _speed: float, x: float, z: float) -> Dictionary:
	var s: Variant = lakes.get(_js_str(rec.get("id")))
	if not (s is Dictionary) or s["phase"] == "before" or s["phase"] == "frozen" or float(s["V"]) <= 0.0:
		return {"state": s["phase"] if s is Dictionary else "none", "k": 0.0, "on": false}
	if not is_nan(x) and not is_nan(z):
		var a: Array = rec["at"]
		var px := float(s["x"]) if s.get("x") != null else float(a[0])
		var pz := float(s["z"]) if s.get("z") != null else float(a[2])
		if sqrt((x - px) * (x - px) + (z - pz) * (z - pz)) > float(s["r"]):      # (doubles: a Vector2 is single precision)
			return {"state": "shore", "k": 0.0, "on": false}
	var er: bool = s["phase"] == "erupting"
	return {"state": "molten" if er else "crusting", "k": 1.0 if er else 0.5, "on": true}
