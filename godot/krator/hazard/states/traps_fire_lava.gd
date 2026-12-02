extends RefCounted
## KHAZ.STATES for the core families (core/hazard/GODOT.md, "KHazard"): KHazard.load_states() calls register().
##   'KTRAPS.state'  a carnivore (core/biome/37-core-traps.js): the record's tags.trap on the trap's four phases
##                   (open, shutting, shut, opening; the slow three divided by KHazard.speed); dangerous unless shut
##   'KFIRE.run'     a live fire (core/hazard/20-core-hazard.js): a point burns from lit + its cell's arrival for `burn` s,
##                   smoulders at smoulderK for `smoulder` s, then is burnt; with no point, the worst anywhere on it now.
##                   The run is the export record's `front` {N, cs, x0, z0, cells, arrive} (GODOT.md, "The 2026-10-26
##                   fields"), or one bound by bind_fire (any Object with ok, at(x, z) and range(t0, t1)). The page's
##                   per-cell radiant heat (KHAZ's radiantK from the nearest burning cell) is NOT here: the record's normal
##                   radiant (from its box) stands in for it
##   'KLAVA.flow'    a lava flow (core/terrain/46-core-lava.js flowState): a KLava sim bound by bind_lava (by the hazard's
##                   seed, else the record's id: a sim is runtime state, as on the page). Molten k 1, a crust frozen within
##                   `hot` s (a day) of the sim's clock k .25, else frozen or clear. The sim: any Object with at(x, z)
##                   -> {k, h, dep, molten, pond, frozeAt?}, t, molten and froze_at (KLava's own, godot/tests/terrain/klava.gd)
## The same numbers as the page: godot/tests/hazard/states/traps_kits_test.gd against golden_traps_kits.json.

const KRandT := preload("res://tests/rand/krand.gd")

## KTRAPS.KINDS (whether it moves), SIZES and the kinds' default cycles
const TRAP_MOVES := {"pitfall": false, "tank": false, "flypaper": true, "snap": true, "suction": true, "snare": true, "grab": true}
const TRAP_SIZES := ["insect", "small", "medium", "large", "person"]
const TRAP_DEF := {
	"pitfall": {"wait": 0.0, "shut": 0.0, "digest": 0.0, "reopen": 0.0}, "tank": {"wait": 0.0, "shut": 0.0, "digest": 0.0, "reopen": 0.0},
	"flypaper": {"wait": 3600.0, "shut": 900.0, "digest": 172800.0, "reopen": 3600.0}, "snap": {"wait": 1209600.0, "shut": 0.3, "digest": 604800.0, "reopen": 43200.0},
	"suction": {"wait": 600.0, "shut": 0.002, "digest": 3600.0, "reopen": 1800.0}, "snare": {"wait": 3600.0, "shut": 1.0, "digest": 259200.0, "reopen": 7200.0},
	"grab": {"wait": 600.0, "shut": 1.5, "digest": 86400.0, "reopen": 600.0}}

## the live fires and lava sims, by record id (or a lava hazard's seed): page state, bound, not stored in the record
static var fire_runs: Dictionary = {}
static var lava_sims: Dictionary = {}


static func register(states: Dictionary) -> void:
	# static functions, not lambdas: a lambda held in KHazard.STATES (a static var) crashes the engine at exit
	states["KTRAPS.state"] = ktraps_state
	states["KFIRE.run"] = kfire_run
	states["KLAVA.flow"] = klava_flow


## String(v) as JS gives it for an id or a seed (a whole number without its ".0")
static func js_str(v: Variant) -> String:
	if v is float and is_finite(v) and float(v) == floorf(v) and absf(v) < 1e21:
		return str(int(v))
	return str(v)


# ---- KTRAPS ---------------------------------------------------------------------------------------------------------

## KTRAPS.make: a checked trap record with its kind's defaults ({} and an error on an unknown kind or prey class)
static func trap_make(o: Dictionary) -> Dictionary:
	var kind := String(o.get("kind", ""))
	if not TRAP_MOVES.has(kind):
		push_error("KTRAPS.make: unknown kind " + kind)
		return {}
	var pm := String(KHazard._d(o.get("preyMax"), "insect"))
	if not TRAP_SIZES.has(pm):
		push_error("KTRAPS.make: unknown prey class " + pm)
		return {}
	var d: Dictionary = TRAP_DEF[kind]
	var c: Dictionary = o["cycle"] if o.get("cycle") is Dictionary else {}
	var cyc := {}
	for k: String in ["wait", "shut", "digest", "reopen"]:
		cyc[k] = float(KHazard._d(c.get(k), d[k]))
	return {"kind": kind, "mouth": float(KHazard._d(o.get("mouth"), 0.05)), "preyMax": pm, "cycle": cyc, "lure": o.get("lure"),
		"danger": float(KHazard._d(o.get("danger"), 0.0)), "moves": TRAP_MOVES[kind]}


## KTRAPS.state: {state 'open'|'shutting'|'shut'|'opening', k (0 open .. 1 shut)}; speed compresses the slow phases
static func trap_state(tr: Dictionary, t: float, id: String, speed: float = 1.0) -> Dictionary:
	if not bool(tr.get("moves", false)):
		return {"state": "open", "k": 0.0}
	var c: Dictionary = tr["cycle"]
	var w := float(c["wait"]) / speed
	var s := float(c["shut"])
	var d := float(c["digest"]) / speed
	var r := float(c["reopen"]) / speed
	var L := w + s + d + r
	if not (L > 0.0):
		return {"state": "open", "k": 0.0}
	var q := KHazard.cycle([["open", w, 0.0, 0.0], ["shutting", s, 0.0, 1.0], ["shut", d, 1.0, 1.0], ["opening", r, 1.0, 0.0]], t, KHazard.phase(id) * L)
	return {"state": q["state"], "k": q["k"]}


static func ktraps_state(rec: Dictionary, h: Dictionary, t: float, speed: float, _x: float, _z: float) -> Dictionary:
	var tg: Variant = rec.get("tags")
	var tr: Variant = (tg as Dictionary).get("trap") if tg is Dictionary else null
	if not (tr is Dictionary):
		return {"state": "steady", "k": 1.0, "on": true}
	var full: Dictionary = trap_make(tr) if (tr as Dictionary).get("moves") == null else tr
	var s := trap_state(full, t, js_str(h["seed"]) if h.get("seed") != null else js_str(rec.get("id")), speed)
	var k := 0.0 if s["state"] == "shut" else (1.0 - float(s["k"]) if s["state"] == "opening" else 1.0)
	return {"state": s["state"], "k": k, "on": k > 0.0}


# ---- KFIRE.run ------------------------------------------------------------------------------------------------------

## a live fire's run from the export's front: the arrival at a point (its nearest cell; INF where it never came) and the
## index range of the cells that caught in [t0, t1) (the cells in the order they caught, as KFIRE.run's `order`)
class FireFront extends RefCounted:
	var ok := true
	var N := 0
	var cs := 1.0
	var x0 := 0.0
	var z0 := 0.0
	var cells := PackedInt64Array()
	var arrive := PackedFloat64Array()
	var _at := {}

	func _init(f: Dictionary) -> void:
		N = int(f["N"])
		cs = float(f["cs"])
		x0 = float(f["x0"])
		z0 = float(f["z0"])
		var C: Array = f["cells"]
		var A: Array = f["arrive"]
		for i in C.size():
			cells.append(int(C[i]))
			arrive.append(float(A[i]))
			_at[int(C[i])] = float(A[i])

	func near(x: float, z: float) -> int:
		return clampi(int(floorf((z - z0) / cs + 0.5)), 0, N - 1) * N + clampi(int(floorf((x - x0) / cs + 0.5)), 0, N - 1)

	func at(x: float, z: float) -> float:
		return float(_at.get(near(x, z), INF))

	func _lo(t: float) -> int:
		var a := 0
		var b := arrive.size()
		while a < b:
			var m := (a + b) >> 1
			if arrive[m] < t:
				a = m + 1
			else:
				b = m
		return a

	func range(t0: float, t1: float) -> Array:
		return [_lo(t0), _lo(t1)]


## KHAZ.bindFire: a run for a fire record (null unbinds); a record with a `front` needs none
static func bind_fire(rec_id: String, run: Object) -> void:
	if run == null:
		fire_runs.erase(rec_id)
	else:
		fire_runs[rec_id] = run


static func fire_run(rec: Dictionary) -> Object:
	var id := js_str(rec.get("id"))
	if fire_runs.has(id):
		return fire_runs[id]
	if rec.get("front") is Dictionary:
		if not (rec.get("_fire_run") is FireFront):
			rec["_fire_run"] = FireFront.new(rec["front"])
		return rec["_fire_run"]
	return null


static func kfire_run(rec: Dictionary, h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	var F: Dictionary = h["fire"] if h.get("fire") is Dictionary else {}
	var run := fire_run(rec)
	var u := t - float(KHazard._d(F.get("lit"), 0.0))
	var burn := float(KHazard._d(F.get("burn"), 30.0))
	var sm := float(KHazard._d(F.get("smoulder"), 400.0))
	var sk := float(KHazard._d(F.get("smoulderK"), 0.3))
	if run == null or not bool(run.get("ok")):
		return {"state": "unlit", "k": 0.0, "on": false}
	if not is_nan(x) and not is_nan(z):
		var A := float(run.call("at", x, z))
		if not (A < INF) or u < A:
			return {"state": "unburnt", "k": 0.0, "on": false, "left": A - u if A < INF else INF}
		if u < A + burn:
			return {"state": "burning", "k": 1.0, "on": true, "left": A + burn - u}
		if u < A + burn + sm:
			return {"state": "smouldering", "k": sk, "on": sk > 0.0, "left": A + burn + sm - u}
		return {"state": "burnt", "k": 0.0, "on": false}
	if u < 0.0:
		return {"state": "unlit", "k": 0.0, "on": false, "left": -u}
	var r: Array = run.call("range", u - burn, u)
	if int(r[1]) > int(r[0]):
		return {"state": "burning", "k": 1.0, "on": true}
	r = run.call("range", u - burn - sm, u - burn)
	if int(r[1]) > int(r[0]):
		return {"state": "smouldering", "k": sk, "on": sk > 0.0}
	return {"state": "burnt", "k": 0.0, "on": false}


# ---- KLAVA.flow -----------------------------------------------------------------------------------------------------

## KLAVA.bind: a sim for a record id or a key (the hazard's seed, sim.hazard({key})); null unbinds
static func bind_lava(key: Variant, sim: Object) -> void:
	var k := js_str(key)
	if sim == null:
		lava_sims.erase(k)
	else:
		lava_sims[k] = sim


static func klava_flow(rec: Dictionary, hz: Dictionary, _t: float, _speed: float, x: float, zz: float) -> Dictionary:
	var s: Object = null
	if hz.get("seed") != null and lava_sims.has(js_str(hz["seed"])):
		s = lava_sims[js_str(hz["seed"])]
	elif lava_sims.has(js_str(rec.get("id"))):
		s = lava_sims[js_str(rec.get("id"))]
	if s == null:
		return {"state": "none", "k": 0.0, "on": false}
	if not is_nan(x) and not is_nan(zz):
		var c: Dictionary = s.call("at", x, zz)
		if (bool(c.get("pond", false)) and float(c["h"]) > 0.0) or bool(c["molten"]):
			return {"state": "molten", "k": 1.0, "on": true}
		var fa := float(c["frozeAt"]) if c.has("frozeAt") else float((s.get("froze_at") as PackedFloat64Array)[int(c["k"])])
		var hot := float(KHazard._d(hz.get("hot"), 86400.0))
		if float(c["dep"]) > 0.0 and float(s.get("t")) - fa < hot:
			return {"state": "crust", "k": 0.25, "on": true}
		return {"state": "frozen" if float(c["dep"]) > 0.0 else "clear", "k": 0.0, "on": false}
	return {"state": "molten", "k": 1.0, "on": true} if int(s.get("molten")) > 0 else {"state": "frozen", "k": 0.0, "on": false}
