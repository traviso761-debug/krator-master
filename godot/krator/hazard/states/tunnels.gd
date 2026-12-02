class_name KHazardTunnels
extends RefCounted
## The tunnels' hazards in GDScript (core/hazard/GODOT.md, "The tunnels' kinds"): core/hazard/22-core-hazard-tunnel.js's
## three kinds (rockburst, inrush, seal), each on its own state function, and the seal of 22-core-hazard-bore.js.
## Registered into KHazard.STATES by name (KHazard.load_states() calls register): 'KHAZ.rockburst', 'KHAZ.inrush', 'KHAZ.seal'.
## A record selects one by its filled hazard's stateFn (the page's KHAZ.TUNNEL builders set it with the kind; the kinds'
## rows are not in KHazard.KINDS, so an exported record arrives filled, or tunnel_record() fills one here). Its own fields
## (burst, inrush, seal) are read from the export's hazard.raw, else the hazard, else rec.tags.hazard.
##
## 'KHAZ.seal' has two writers on the page: 22-core-hazard-bore.js (a `gas` record whose door is open or shut:
## KHAZ.setSeal(door, sealed)) and 22-core-hazard-tunnel.js (a `seal` record: the section's pressure). On a page with both
## the tunnel file, loaded later, wins for every record. Here the record's kind picks: kind 'seal' runs the pressure model,
## any other kind the bore's door switch (set_seal / sealed).
##
##   rockburst: burst_at(rec, t), spalls(rec, t, n = 8)                    KHAZ.burstAt, KHAZ.spalls
##   inrush:    flood(rec, t) {state, level, y, k, left}, flood_share(rec, t, y) (the water over the feet: a status scales
##              KHazard.dose by it; the page does this inside KHAZ.dose)
##   seal:      pressure(rec, t), breach(rec, t, open = 1), reseal(rec, t), bind_door(rec, fn(t) -> open 0..1),
##              seal_step(t, dt, recs) each physics tick for a bound door (KHAZ.sealStep)
##   bore:      set_seal(door, sealed) (KHAZ.setSeal), bore_rockburst(o), bore_inrush(o), bore_seal(o) (filled hazards)
##   builders:  tunnel_rockburst(o), tunnel_inrush(o), tunnel_seal(o) (tags.hazard bodies, as KHAZ.TUNNEL), and
##              tunnel_record(id, at, h, ry) (a filled record of those kinds)

const KRandT := preload("res://tests/rand/krand.gd")

## the kinds' rows (KHAZ.TUNNEL_ROWS)
const ROWS := {
	"rockburst": {"effect": "damage", "danger": 1.0, "dose": 20.0, "falloff": "none", "nav": {"travel": 2.0, "enter": 0.0, "avoid": false}, "tell": {"colour": "#a88a68", "fx": "spall", "sound": "crack"}},
	"inrush": {"effect": "drown", "danger": 0.9, "dose": 0.5, "falloff": "none", "nav": {"travel": 6.0, "enter": 10.0, "avoid": false}, "tell": {"colour": "#2f6ad8", "fx": "seep", "sound": "roar"}},
	"seal": {"effect": "suffocate", "danger": 1.0, "dose": 1.0, "falloff": "none", "nav": {"travel": 1.0, "enter": 0.0, "avoid": false}, "tell": {"colour": "#c8d0ff", "fx": "frost", "sound": "hiss"}},
}
const FN := {"rockburst": "KHAZ.rockburst", "inrush": "KHAZ.inrush", "seal": "KHAZ.seal"}
const RB := {"period": 1800.0, "warn": 12.0, "ramp": 0.4, "on": 1.6, "after": 40.0, "afterK": 0.25}
const IR := {"period": 7200.0, "warn": 90.0, "ramp": 240.0, "on": 900.0, "after": 600.0, "afterK": 0.15}

static var bound: Dictionary = {}     # id -> Callable(t) -> open 0..1 (a live door)
static var events: Dictionary = {}    # id -> [[t, open]...] (the page's breaches and reseals)
static var live: Dictionary = {}      # id -> the bound section's pressure, integrated by seal_step
static var sealed: Dictionary = {}    # door id -> bool (the bore's seal: true, the default, is shut)


static func register(states: Dictionary) -> void:
	states["KHAZ.rockburst"] = rockburst_state
	states["KHAZ.inrush"] = inrush_state
	states["KHAZ.seal"] = seal_state


static func reset() -> void:
	bound.clear()
	events.clear()
	live.clear()
	sealed.clear()


static func _d(v: Variant, x: Variant) -> Variant:
	return x if v == null else v


static func _cl(x: float) -> float:
	return 0.0 if x < 0.0 else (1.0 if x > 1.0 else x)


## a record's own field: the export's hazard.raw, else the filled hazard, else the raw tags.hazard
static func _raw(rec: Dictionary, key: String) -> Variant:
	var h := KHazard.of(rec)
	if h.get("raw") is Dictionary and (h["raw"] as Dictionary).get(key) != null:
		return h["raw"][key]
	if h.get(key) != null:
		return h[key]
	var tg: Variant = rec.get("tags")
	if tg is Dictionary and (tg as Dictionary).get("hazard") is Dictionary:
		return (tg["hazard"] as Dictionary).get(key)
	return null


static func _seed(rec: Dictionary, h: Dictionary) -> String:
	return String(h["seed"]) if h.get("seed") != null else String(rec.get("id", ""))


# ---- the clock (as KHAZ's cycleState: the idle part compressed by speed) ----

static func cyc_of(c: Dictionary) -> Dictionary:
	return {"period": float(c["period"]), "warn": float(_d(c.get("warn"), 0.0)), "ramp": float(_d(c.get("ramp"), 0.0)), "on": float(c["on"]),
		"after": float(_d(c.get("after"), 0.0)), "afterK": float(_d(c.get("afterK"), 0.3)), "offset": null if c.get("offset") == null else float(c["offset"])}


static func segs_of(c: Dictionary, speed: float) -> Array:
	var idle: float = c["period"] - c["warn"] - 2.0 * c["ramp"] - c["on"] - c["after"]
	return [["warn", c["warn"], 0.0, 0.0], ["rising", c["ramp"], 0.0, 1.0], ["on", c["on"], 1.0, 1.0], ["falling", c["ramp"], 1.0, 0.0],
		["after", c["after"], c["afterK"], c["afterK"]], ["idle", idle / (speed if speed != 0.0 else 1.0), 0.0, 0.0]]


## {q (KHazard.cycle's answer, {} for none), L, off, S, n (the period's number)}
static func clock(rec: Dictionary, h: Dictionary, c: Dictionary, t: float, speed: float) -> Dictionary:
	var S := segs_of(c, speed)
	var L := 0.0
	for g: Variant in S:
		L += float(g[1])
	var off: float = c["offset"] if c["offset"] != null else KHazard.phase(_seed(rec, h)) * L
	return {"q": KHazard.cycle(S, t, off), "L": L, "off": off, "S": S, "n": floori((t + off) / L)}


# ---- rockburst ----

static func burst_of(rec: Dictionary) -> Dictionary:
	var b: Variant = _raw(rec, "burst")
	var B: Dictionary = b if b is Dictionary else {}
	var sp: Array = B["spall"] if B.get("spall") is Array else [0.05, 0.4]
	return {"cell": float(_d(B.get("cell"), 40.0)), "throw": float(_d(B.get("throw"), 6.0)), "spall": [float(sp[0]), float(sp[1])]}


## the shape's long axis in the record's frame: {ax (0: local x, 1: local z), len, mid, across}
static func axis_of(rec: Dictionary) -> Dictionary:
	var s := KHazard.shape(rec)
	if s["type"] == "box":
		var w := float(s["w"])
		var dd := float(s["d"])
		return {"ax": 0, "len": w, "mid": 0.0, "across": dd} if w >= dd else {"ax": 1, "len": dd, "mid": 0.0, "across": w}
	if s["type"] == "poly":
		var x0 := INF
		var x1 := -INF
		var z0 := INF
		var z1 := -INF
		for p: Variant in s["pts"]:
			x0 = minf(x0, float(p[0]))
			x1 = maxf(x1, float(p[0]))
			z0 = minf(z0, float(p[1]))
			z1 = maxf(z1, float(p[1]))
		if x1 - x0 >= z1 - z0:
			return {"ax": 0, "len": x1 - x0, "mid": (x0 + x1) / 2.0, "across": z1 - z0}
		return {"ax": 1, "len": z1 - z0, "mid": (z0 + z1) / 2.0, "across": x1 - x0}
	return {"ax": 0, "len": 2.0 * float(s["r"]), "mid": 0.0, "across": 2.0 * float(s["r"])}


static func _ry(rec: Dictionary) -> float:
	return float(_d(rec.get("ry"), 0.0))


static func to_local(rec: Dictionary, x: float, z: float) -> Array:
	var ry := _ry(rec)
	var c := cos(ry)
	var s := sin(ry)
	var dx := x - float(rec["at"][0])
	var dz := z - float(rec["at"][2])
	return [dx * c - dz * s, dx * s + dz * c]


static func to_world(rec: Dictionary, lx: float, lz: float) -> Array:
	var ry := _ry(rec)
	var c := cos(ry)
	var s := sin(ry)
	return [float(rec["at"][0]) + lx * c + lz * s, float(rec["at"][2]) - lx * s + lz * c]


static func _cells(rec: Dictionary, B: Dictionary) -> Dictionary:
	var A := axis_of(rec)
	return {"A": A, "n": maxi(1, ceili(float(A["len"]) / float(B["cell"]) - 1e-9))}


static func _cell_pick(rec: Dictionary, h: Dictionary, n: int, cells: int) -> int:
	return KRandT.hash_ints(KRandT.child(0x524f43, _seed(rec, h)), [n]) % cells


static func _cell_mid(rec: Dictionary, A: Dictionary, cells: int, i: int) -> Array:
	var L := float(A["len"]) / cells
	var u := float(A["mid"]) - float(A["len"]) / 2.0 + (i + 0.5) * L
	return to_world(rec, u, 0.0) if int(A["ax"]) == 0 else to_world(rec, 0.0, u)


static func rockburst_state(rec: Dictionary, h: Dictionary, t: float, speed: float, x: float, z: float) -> Dictionary:
	var c := cyc_of(h["cycle"] if h.get("cycle") is Dictionary else RB)
	var B := burst_of(rec)
	var C := clock(rec, h, c, t, speed)
	var q: Dictionary = C["q"]
	var k: float = q["k"] if not q.is_empty() else 1.0
	var o := {"state": q["state"] if not q.is_empty() else "steady", "k": k, "on": k > 0.0, "left": q["left"] if not q.is_empty() else null}
	if not q.is_empty() and q["state"] == "warn":
		o["warn"] = true
	var CC := _cells(rec, B)
	o["cell"] = _cell_pick(rec, h, C["n"], CC["n"])
	if not is_nan(x) and not is_nan(z) and k > 0.0:
		var l := to_local(rec, x, z)
		var A: Dictionary = CC["A"]
		var u: float = l[0] if int(A["ax"]) == 0 else l[1]
		var L := float(A["len"]) / int(CC["n"])
		var a := float(A["mid"]) - float(A["len"]) / 2.0 + int(o["cell"]) * L - float(B["throw"])
		var b := a + L + 2.0 * float(B["throw"])
		if u < a or u > b:
			o["k"] = 0.0
			o["on"] = false
			o["state"] = "far"
	return o


## KHAZ.burstAt: {n (the period), cell, cells, x, z (the cell's middle, world), t0 (the burst's start), state}
static func burst_at(rec: Dictionary, t: float) -> Dictionary:
	var h := KHazard.of(rec)
	var c := cyc_of(h["cycle"] if h.get("cycle") is Dictionary else RB)
	var B := burst_of(rec)
	var C := clock(rec, h, c, t, KHazard.speed)
	var CC := _cells(rec, B)
	var i := _cell_pick(rec, h, C["n"], CC["n"])
	var m := _cell_mid(rec, CC["A"], CC["n"], i)
	var q: Dictionary = C["q"]
	return {"n": C["n"], "cell": i, "cells": CC["n"], "x": m[0], "z": m[1], "t0": int(C["n"]) * float(C["L"]) - float(C["off"]) + float(c["warn"]),
		"state": q["state"] if not q.is_empty() else "steady"}


## KHAZ.spalls: the last n bursts started by t, newest first: [{n, t, cell, x, z, along, side, up, spall}]
static func spalls(rec: Dictionary, t: float, n: int = 8) -> Array:
	var h := KHazard.of(rec)
	var c := cyc_of(h["cycle"] if h.get("cycle") is Dictionary else RB)
	var B := burst_of(rec)
	var C := clock(rec, h, c, t, KHazard.speed)
	var CC := _cells(rec, B)
	var A: Dictionary = CC["A"]
	var sd := KRandT.child(0x53504c, _seed(rec, h))
	var out: Array = []
	var m: int = C["n"]
	while out.size() < n and m > int(C["n"]) - n - 1:
		var t0 := m * float(C["L"]) - float(C["off"]) + float(c["warn"])
		if t0 > t:
			m -= 1
			continue
		var i := _cell_pick(rec, h, m, CC["n"])
		var L := float(A["len"]) / int(CC["n"])
		var u := float(A["mid"]) - float(A["len"]) / 2.0 + (i + KRandT.unit(KRandT.hash_ints(sd, [m, 1]))) * L
		var side := 1 if KRandT.hash_ints(sd, [m, 2]) & 1 else -1
		var w := float(A["across"]) / 2.0 * side
		var p := to_world(rec, u, w) if int(A["ax"]) == 0 else to_world(rec, w, u)
		var spl: Array = B["spall"]
		out.append({"n": m, "t": t0, "cell": i, "x": p[0], "z": p[1], "along": u, "side": side, "up": KRandT.unit(KRandT.hash_ints(sd, [m, 3])),
			"spall": float(spl[0]) + (float(spl[1]) - float(spl[0])) * KRandT.unit(KRandT.hash_ints(sd, [m, 4]))})
		m -= 1
	return out


# ---- inrush ----

static func inrush_of(rec: Dictionary) -> Dictionary:
	var r: Variant = _raw(rec, "inrush")
	var I: Dictionary = r if r is Dictionary else {}
	return {"depth": float(_d(I.get("depth"), 3.0)), "deep": float(_d(I.get("deep"), 1.4)), "at": null if I.get("at") == null else float(I["at"])}


static func floor_of(rec: Dictionary) -> float:
	return float(rec["at"][1]) + float(_d(KHazard.shape(rec).get("y0"), 0.0))


static func inrush_state(rec: Dictionary, h: Dictionary, t: float, speed: float, _x: float = NAN, _z: float = NAN) -> Dictionary:
	var I := inrush_of(rec)
	var o: Dictionary
	if I["at"] != null:
		var c0: Dictionary = h["cycle"] if h.get("cycle") is Dictionary else IR
		var w := float(_d(c0.get("warn"), IR["warn"]))
		var rp := float(_d(c0.get("ramp"), IR["ramp"]))
		var u := t - float(I["at"])
		if u < -w:
			o = {"state": "dry", "k": 0.0, "on": false, "left": -w - u, "level": 0.0}
		elif u < 0.0:
			o = {"state": "warn", "k": 0.0, "on": false, "warn": true, "left": -u, "level": 0.0}
		elif u < rp:
			o = {"state": "rising", "k": u / rp, "on": true, "left": rp - u, "level": float(I["depth"]) * u / rp}
		else:
			o = {"state": "flooded", "k": 1.0, "on": true, "level": I["depth"]}
	else:
		var c := cyc_of(h["cycle"] if h.get("cycle") is Dictionary else IR)
		var q: Dictionary = clock(rec, h, c, t, speed)["q"]
		var f: float = q["k"] if not q.is_empty() else 1.0
		o = {"state": q["state"] if not q.is_empty() else "steady", "k": f, "on": f > 0.0, "left": q["left"] if not q.is_empty() else null, "level": float(I["depth"]) * f}
		if not q.is_empty() and q["state"] == "warn":
			o["warn"] = true
	o["k"] = _cl(float(o["level"]) / float(I["deep"]))
	o["on"] = float(o["k"]) > 0.0
	return o


## KHAZ.flood: {state, level (m over the floor), y (the water's height, world), k, left}
static func flood(rec: Dictionary, t: float) -> Dictionary:
	var s := inrush_state(rec, KHazard.of(rec), t, KHazard.speed)
	return {"state": s["state"], "level": s["level"], "y": floor_of(rec) + float(s["level"]), "k": s["k"], "left": s.get("left")}


## the share of the state's k a walker standing at y takes (the water over the feet): 1 for any other kind or no y
static func flood_share(rec: Dictionary, t: float, y: float) -> float:
	var h := KHazard.of(rec)
	if h.get("kind") != "inrush" or is_nan(y):
		return 1.0
	var s := inrush_state(rec, h, t, KHazard.speed)
	if not (float(s["k"]) > 0.0):
		return 1.0
	var I := inrush_of(rec)
	return _cl((floor_of(rec) + float(s["level"]) - y) / float(I["deep"])) / float(s["k"])


# ---- seal (the tunnel's pressure model) ----

static func seal_of(rec: Dictionary) -> Dictionary:
	var r: Variant = _raw(rec, "seal")
	var s: Dictionary = r if r is Dictionary else {}
	var out_v: Variant = s.get("outside")
	var outside: Variant = 0.05 if out_v == null else (out_v if out_v is Callable else float(out_v))
	var ev: Array = []
	if s.get("events") is Array:
		for e: Variant in s["events"]:
			ev.append([float(e[0]), float(e[1])])
	return {"door": s.get("door"), "inside": float(_d(s.get("inside"), 1.0)), "outside": outside, "bleed": float(_d(s.get("bleed"), 40.0)),
		"refill": float(_d(s.get("refill"), 900.0)), "fail": cyc_of(s["fail"]) if s.get("fail") is Dictionary else null, "events": ev}


static func _out_at(S: Dictionary, t: float) -> float:
	return float((S["outside"] as Callable).call(t)) if S["outside"] is Callable else float(S["outside"])


## one stretch of constant openness o for dt s: p relaxes to the mix of the two targets (exact: a linear ODE)
static func relax(S: Dictionary, p: float, o: float, dt: float, t: float) -> float:
	if not (dt > 0.0):
		return p
	var a := o / float(S["bleed"]) + (1.0 - o) / float(S["refill"])
	var tg := (o * _out_at(S, t) / float(S["bleed"]) + (1.0 - o) * float(S["inside"]) / float(S["refill"])) / a
	return tg + (p - tg) * exp(-a * dt)


## the record's events and the page's, by time (a stable sort, as the page's)
static func _events_of(rec: Dictionary, S: Dictionary) -> Array:
	var E: Array = (S["events"] as Array).duplicate()
	E.append_array(events.get(String(rec.get("id", "")), []))
	var idx: Array = []
	for i in E.size():
		idx.append([E[i][0], i])
	idx.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	var out: Array = []
	for q: Variant in idx:
		out.append(E[q[1]])
	return out


static func _steps(seg: Array) -> Array:
	var L: Array = []
	for g: Variant in seg:
		if not (float(g[1]) > 0.0):
			continue
		if float(g[2]) == float(g[3]):
			L.append([float(g[1]), float(g[2])])
		else:
			for j in 4:
				L.append([float(g[1]) / 4.0, float(g[2]) + (float(g[3]) - float(g[2])) * (j + 0.5) / 4.0])
	return L


static func _pressure_of(rec: Dictionary, h: Dictionary, t: float, speed: float) -> float:
	var S := seal_of(rec)
	var id := String(rec.get("id", ""))
	if bound.has(id):
		return float(S["inside"]) if live.get(id) == null else float(live[id])
	var E := _events_of(rec, S)
	if not E.is_empty():
		var p := float(S["inside"])
		var o := 0.0
		var tc := -INF
		var i := 0
		while i < E.size() and float(E[i][0]) <= t:
			if tc > -INF:
				p = relax(S, p, o, float(E[i][0]) - tc, float(E[i][0]))
			tc = float(E[i][0])
			o = float(E[i][1])
			i += 1
		if tc > -INF:
			p = relax(S, p, o, t - tc, t)
		return p
	if S["fail"] != null:
		var C := clock(rec, h, S["fail"], t, speed)
		if (C["q"] as Dictionary).is_empty():
			return relax(S, float(S["inside"]), 1.0, 1e9, t)
		var P := _steps(C["S"])
		var A := 1.0
		var Bv := 0.0
		for s_v: Variant in P:
			var s: Array = s_v
			var a := float(s[1]) / float(S["bleed"]) + (1.0 - float(s[1])) / float(S["refill"])
			var tg := (float(s[1]) * _out_at(S, t) / float(S["bleed"]) + (1.0 - float(s[1])) * float(S["inside"]) / float(S["refill"])) / a
			var e := exp(-a * float(s[0]))
			A *= e
			Bv = Bv * e + tg * (1.0 - e)
		var p0 := Bv / (1.0 - A) if A < 1.0 else float(S["inside"])
		var u := 0.0
		var L := float(C["L"])
		var off := float(C["off"])
		var want := t + off - floorf((t + off) / L) * L
		for st_v: Variant in P:
			var st: Array = st_v
			if u + float(st[0]) >= want:
				return relax(S, p0, float(st[1]), want - u, t)
			p0 = relax(S, p0, float(st[1]), float(st[0]), t)
			u += float(st[0])
		return p0
	return float(S["inside"])


## the thin-air ambient row's ramp of a pressure (atm): .6 k 0 to .06 k 1
static func thin_k(p: float) -> float:
	var r: Dictionary = KHazard.AMBIENT["thin-air"]
	var sp := float(r["start"]) - float(r["worst"])
	return _cl((float(r["start"]) - p) / sp) if sp != 0.0 else 0.0


static func _open_now(rec: Dictionary, S: Dictionary, t: float) -> float:
	var id := String(rec.get("id", ""))
	if bound.has(id):
		return _door_open(bound[id], t)
	var o := 0.0
	for e: Variant in _events_of(rec, S):
		if float(e[0]) > t:
			break
		o = float(e[1])
	return o


static func _door_open(fn: Callable, t: float) -> float:
	var v: Variant = fn.call(t)
	var f := float(v) if (v is float or v is int or v is bool) else 0.0
	return 0.0 if is_nan(f) else _cl(f)


static func seal_state(rec: Dictionary, h: Dictionary, t: float, speed: float, _x: float = NAN, _z: float = NAN) -> Dictionary:
	if h.get("kind") != "seal":
		return bore_seal_state(rec, h, t)
	var S := seal_of(rec)
	var id := String(rec.get("id", ""))
	var p := _pressure_of(rec, h, t, speed)
	var k := thin_k(p)
	var o: Dictionary
	if S["fail"] != null and not bound.has(id) and _events_of(rec, S).is_empty():
		var q: Dictionary = clock(rec, h, S["fail"], t, speed)["q"]
		var stt := "failed"
		if not q.is_empty():
			stt = "failed" if float(q["k"]) > 0.0 else ("warn" if q["state"] == "warn" else ("refilling" if p < float(S["inside"]) - 1e-3 else "sealed"))
		o = {"state": stt, "open": q["k"] if not q.is_empty() else 1.0, "left": q["left"] if not q.is_empty() else null}
		if not q.is_empty() and q["state"] == "warn":
			o["warn"] = true
	else:
		var op := _open_now(rec, S, t)
		o = {"state": "breached" if op > 0.0 else ("refilling" if p < float(S["inside"]) - 1e-3 else "sealed"), "open": op}
	o["k"] = k
	o["on"] = k > 0.0
	o["pressure"] = p
	return o


## KHAZ.pressure: the section's pressure now (atm)
static func pressure(rec: Dictionary, t: float) -> float:
	return _pressure_of(rec, KHazard.of(rec), t, KHazard.speed)


## KHAZ.breach: the door fails (open 1, or a share) at t
static func breach(rec: Dictionary, t: float, open: float = 1.0) -> void:
	var id := String(rec["id"])
	if not events.has(id):
		events[id] = []
	(events[id] as Array).append([t, _cl(open)])


## KHAZ.reseal: the door shut at t
static func reseal(rec: Dictionary, t: float) -> void:
	breach(rec, t, 0.0)


## KHAZ.bindDoor: a live door (core/door's KDoor leaf: fn(t) -> open 0..1); an invalid Callable unbinds
static func bind_door(rec: Dictionary, fn: Callable) -> void:
	var id := String(rec["id"])
	if not fn.is_valid():
		bound.erase(id)
		live.erase(id)
		return
	bound[id] = fn
	live[id] = float(seal_of(rec)["inside"])


## KHAZ.sealStep: integrate every bound section among recs over dt at t (each physics tick)
static func seal_step(t: float, dt: float, recs: Array) -> void:
	for r_v: Variant in recs:
		var r: Dictionary = r_v
		var id := String(r.get("id", ""))
		if not bound.has(id):
			continue
		var S := seal_of(r)
		live[id] = relax(S, float(S["inside"]) if live.get(id) == null else float(live[id]), _door_open(bound[id], t), dt, t)


# ---- the bore's seal (22-core-hazard-bore.js): a door shut or open ----

## KHAZ.setSeal: the door's state (true: shut, the section breathable; false: failed, airless)
static func set_seal(door: String, is_sealed: bool) -> bool:
	sealed[door] = is_sealed
	return is_sealed


static func bore_seal_state(rec: Dictionary, h: Dictionary, _t: float) -> Dictionary:
	var S: Variant = null
	var tg: Variant = rec.get("tags")
	if tg is Dictionary and (tg as Dictionary).get("hazard") is Dictionary:
		S = (tg["hazard"] as Dictionary).get("seal")
	if S == null:
		S = h.get("seal")
	var door: Variant = S.get("door") if S is Dictionary else null
	var ok: bool = true if door == null else sealed.get(door) != false
	return {"state": "sealed", "k": 0.0, "on": false} if ok else {"state": "airless", "k": 1.0, "on": true}


static func _box(s: Variant) -> Dictionary:
	return (s as Dictionary).duplicate(true) if s is Dictionary else {"type": "box", "w": 20.0, "h": 12.0, "d": 40.0}


## KHAZ.rockburst (bore): a crush on a cycle, filled
static func bore_rockburst(o: Dictionary = {}) -> Dictionary:
	return KHazard.make({"kind": "crush", "effect": "bleed", "danger": _d(o.get("danger"), 1.0), "shape": _box(o.get("shape")), "falloff": "none",
		"cycle": {"period": _d(o.get("period"), 900.0), "warn": _d(o.get("warn"), 8.0), "ramp": 0.5, "on": _d(o.get("on"), 3.0), "after": _d(o.get("after"), 20.0),
			"afterK": _d(o.get("afterK"), 0.25), "offset": o.get("offset")},
		"tell": {"colour": "#9a8f80", "fx": "dust", "sound": "tick", "sign": "rockburst: the lining ticks and dusts before it bursts"}, "seed": o.get("seed")})


## KHAZ.inrush (bore): a drown on a cycle, filled
static func bore_inrush(o: Dictionary = {}) -> Dictionary:
	return KHazard.make({"kind": "drown", "effect": "drown", "danger": _d(o.get("danger"), 0.9), "shape": _box(o.get("shape")), "falloff": "none",
		"cycle": {"period": _d(o.get("period"), 3600.0), "warn": _d(o.get("warn"), 30.0), "ramp": _d(o.get("ramp"), 60.0), "on": _d(o.get("on"), 600.0),
			"after": _d(o.get("after"), 900.0), "afterK": _d(o.get("afterK"), 0.4), "base": _d(o.get("base"), 0.0), "offset": o.get("offset")},
		"tell": {"colour": "#2a5aa0", "fx": "surge", "sound": "roar", "sign": "inrush: the drains back up and roar before the water comes"}, "seed": o.get("seed")})


## KHAZ.seal (bore): a gas whose state is its door's (o.door required), filled; the door rides as seal.door
static func bore_seal(o: Dictionary) -> Dictionary:
	if o.get("door") == null:
		push_error("KHazardTunnels.bore_seal: o.door (the door record's id) required")
		return {}
	var h := KHazard.make({"kind": "gas", "effect": "suffocate", "danger": _d(o.get("danger"), 1.0), "dose": _d(o.get("dose"), 1.0), "shape": _box(o.get("shape")),
		"falloff": "none", "stateFn": "KHAZ.seal", "tell": {"colour": "#b8c0d0", "fx": "frost", "sound": "hiss", "sign": "seal: past this door the air is thin or gone if the door fails"}})
	h["seal"] = {"door": o["door"]}
	return h


# ---- the tunnel builders (KHAZ.TUNNEL): tags.hazard bodies, their state function named; o overrides any field ----

static func tunnel_rockburst(o: Dictionary = {}) -> Dictionary:
	var h := {"kind": "rockburst", "stateFn": FN["rockburst"], "cycle": RB.duplicate(), "burst": {"cell": 40.0, "throw": 6.0, "spall": [0.05, 0.4]}}
	h.merge(o, true)
	if h.get("cycle") == null:
		h["cycle"] = RB.duplicate()
	return h


static func tunnel_inrush(o: Dictionary = {}) -> Dictionary:
	var h := {"kind": "inrush", "stateFn": FN["inrush"], "cycle": IR.duplicate(), "inrush": {"depth": 3.0, "deep": 1.4}}
	h.merge(o, true)
	if h.get("cycle") == null:
		h["cycle"] = IR.duplicate()
	return h


static func tunnel_seal(o: Dictionary = {}) -> Dictionary:
	var h := {"kind": "seal", "stateFn": FN["seal"], "seal": {"door": null, "inside": 1.0, "outside": 0.05, "bleed": 40.0, "refill": 900.0}}
	h.merge(o, true)
	return h


## a record of a tunnel kind, filled from its row (KHazard.make does not know the kinds), its own fields under hazard.raw
static func tunnel_record(id: String, at: Variant, h: Dictionary, ry: float = 0.0) -> Dictionary:
	var kind := String(h.get("kind", ""))
	if not ROWS.has(kind):
		return KHazard.record(id, at, h, ry)
	var R: Dictionary = ROWS[kind]
	var hm := h.duplicate(true)
	hm["kind"] = "crush"
	var out := KHazard.make(hm)
	out["kind"] = kind
	out["effect"] = h["effect"] if h.has("effect") else R["effect"]
	out["danger"] = float(_d(h.get("danger"), R["danger"]))
	out["dose"] = float(_d(h.get("dose"), R["dose"]))
	out["falloff"] = String(_d(h.get("falloff"), R["falloff"]))
	out["colour"] = String(_d(h.get("colour"), R["tell"]["colour"]))
	var raw := {}
	for k: String in ["burst", "inrush", "seal"]:
		if h.get(k) != null:
			raw[k] = h[k].duplicate(true) if h[k] is Dictionary else h[k]
	out["raw"] = raw
	var a: Array = [at.x, at.y, at.z] if at is Vector3 else at
	return {"id": id, "at": a, "ry": ry, "hazard": out}
