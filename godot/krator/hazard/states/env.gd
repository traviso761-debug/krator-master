class_name KHazardEnv
extends RefCounted
## core/hazard/22-core-hazard-env.js's state functions in GDScript (core/hazard/GODOT.md, "Crusts, night and fronts"):
## crusts that break and stay broken, air that pools at night and in still air, fronts that travel a path. Registered into
## KHazard.STATES by name (KHazard.load_states() calls register): 'KHAZ.crust', 'KHAZ.under', 'KHAZ.night', 'KHAZ.front'.
## A record's fields (crust, under, night, front, charge) are read off its filled hazard (the export attaches the checked
## forms; a record made with KHazard.record carries them as written, so the defaults are filled here as the page fills them),
## else off rec.tags.hazard.
##
## Crusts (page state by record id, as KHazard's trips: not in the record; the save game keeps it):
##   KHazardEnv.load_on(rec, mass_kg, t) -> bool    a load on the crust at t: true when this load broke it (KHAZ.load)
##   KHazardEnv.trip(rec, t, mass_kg = NAN) -> bool on a crust as load_on (no mass: a step or near trigger breaks it; a weight
##                                                  trigger needs the mass); on any other record KHazard.trip (KHAZ.trip)
##   KHazardEnv.mend(rec_or_id)                     the crust whole again (KHAZ.mend); KHazardEnv.rearm(rec) = KHazard.rearm + mend
##   KHazardEnv.broken_state() -> Dictionary        {format: 'krator-hazard-crusts', version: 1, broken: {id: {t, heal}}}
##   KHazardEnv.restore(s: Dictionary) -> bool      KHAZ.loadCrusts: replaces the broken set (false, and nothing changed, on a bad s)
##
## Night (the page binds a clock and a wind; here the host sets them):
##   KHazardEnv.hour: float      the world hour now (NAN: unbound; the page throws there, this port warns once and uses noon)
##   KHazardEnv.hour_fn          optional Callable(t) -> hour, read before `hour` (KHAZ.bindClock(fn))
##   KHazardEnv.wind: Vector2    the wind (m/s, x and z) everywhere; the page's default is still air (Vector2.ZERO)
##   KHazardEnv.wind_fn          optional Callable(x, z, t) -> Vector2 | [vx, vz] | speed, read before `wind` (KHAZ.bindWind(fn))
##
## Fronts:
##   KHazardEnv.cur_y: float     the height a query is asked at (NAN: a plan view). KHazard.state passes only x and z to a
##                               state function, so a status sets cur_y round its call, or calls front_state(rec, t, x, z, y)
##   KHazardEnv.front_at(rec, x, z, t), flood_level(rec, x, z, t) (null off the path), bind_herd(rec, fn(t) -> [{x, z, r}...])

const SURF := 0.3

static var broken: Dictionary = {}       # id -> {t, heal (null: stays broken)}
static var hour: float = NAN
static var hour_fn: Callable = Callable()
static var wind: Vector2 = Vector2.ZERO
static var wind_fn: Callable = Callable()
static var cur_y: float = NAN
static var herds: Dictionary = {}        # id -> Callable(t) -> [{x, z, r}...]
static var _warned_hour := false


static func register(states: Dictionary) -> void:
	states["KHAZ.crust"] = crust_state
	states["KHAZ.under"] = under_state
	states["KHAZ.night"] = night_state
	states["KHAZ.front"] = front_state_fn


static func reset() -> void:
	broken.clear()
	herds.clear()
	hour = NAN
	hour_fn = Callable()
	wind = Vector2.ZERO
	wind_fn = Callable()
	cur_y = NAN


static func _d(v: Variant, x: Variant) -> Variant:
	return x if v == null else v


static func _sm(a: float, b: float, x: float) -> float:
	if not (b > a):
		return 0.0 if x < a else 1.0
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func _nanv(v: float) -> Variant:
	return null if is_nan(v) else v


## a field of the record: its filled hazard's, else its raw tags.hazard's
static func _field(rec: Dictionary, key: String) -> Variant:
	var h := KHazard.of(rec)
	if h.get(key) != null:
		return h[key]
	var tg: Variant = rec.get("tags")
	if tg is Dictionary and (tg as Dictionary).get("hazard") is Dictionary:
		return (tg["hazard"] as Dictionary).get(key)
	return null


# ---- 1. crusts ---------------------------------------------------------------------------------------------------

## {mass, heal}: the crust's mass (crust.mass, else a weight trigger's mass, else 60) and heal (s, or null)
static func crust_of(rec: Dictionary) -> Dictionary:
	var c: Variant = _field(rec, "crust")
	if not (c is Dictionary):
		push_error("KHazardEnv: %s has no crust (tags.hazard.crust)" % rec.get("id"))
		return {}
	var tg: Variant = KHazard.of(rec).get("trigger")
	var tm: Variant = null
	if tg is Dictionary and tg.get("by") == "weight" and tg.get("mass") != null:
		tm = float(tg["mass"])
	return {"mass": float(_d(c.get("mass"), _d(tm, 60.0))), "heal": null if c.get("heal") == null else float(c["heal"])}


static func _broken_at(id: String, t: float) -> Dictionary:
	var b: Variant = broken.get(id)
	if b == null or t < float(b["t"]):
		return {}
	if b["heal"] != null and t >= float(b["t"]) + float(b["heal"]):
		return {}
	return b


static func _break_it(rec: Dictionary, c: Dictionary, t: float) -> bool:
	var id := String(rec["id"])
	if not _broken_at(id, t).is_empty():
		return false
	broken[id] = {"t": t, "heal": c["heal"]}
	return true


## a load of mass_kg on the crust at t: true when this load broke it (an already broken crust is not broken again)
static func load_on(rec: Dictionary, mass_kg: float, t: float) -> bool:
	var c := crust_of(rec)
	if c.is_empty() or mass_kg < 0.0 or mass_kg < float(c["mass"]):
		return false
	return _break_it(rec, c, t)


## KHAZ.trip: on a crust, load_on (mass NAN: a step or near trigger breaks it outright); on anything else KHazard.trip
static func trip(rec: Dictionary, t: float, mass_kg: float = NAN) -> bool:
	var h := KHazard.of(rec)
	if _field(rec, "crust") == null:
		return KHazard.trip(rec, t)
	var tg: Variant = h.get("trigger")
	if not (tg is Dictionary):
		return KHazard.trip(rec, t)
	if is_nan(mass_kg):
		if tg.get("by") == "weight":
			push_error("KHazardEnv.trip: %s: a crust on a weight trigger needs the load's mass (kg)" % rec.get("id"))
			return false
		return _break_it(rec, crust_of(rec), t)
	return load_on(rec, mass_kg, t)


static func mend(rec_or_id: Variant) -> void:
	broken.erase(String(rec_or_id["id"]) if rec_or_id is Dictionary else String(rec_or_id))


static func rearm(rec: Dictionary) -> void:
	KHazard.rearm(rec)
	broken.erase(String(rec["id"]))


## the broken crusts as plain data (KHAZ.saveCrusts): ids sorted
static func broken_state() -> Dictionary:
	var ids: Array = broken.keys()
	ids.sort()
	var o := {}
	for id: Variant in ids:
		o[id] = {"t": broken[id]["t"], "heal": broken[id]["heal"]}
	return {"format": "krator-hazard-crusts", "version": 1, "broken": o}


## KHAZ.loadCrusts: the saved set replaces the broken one; false (and nothing changed) on a bad save
static func restore(s: Dictionary) -> bool:
	if s.get("format") != "krator-hazard-crusts" or s.get("version") == null or int(s["version"]) != 1 or not (s.get("broken") is Dictionary):
		push_error("KHazardEnv.restore: {format: 'krator-hazard-crusts', version: 1, broken}")
		return false
	var B := {}
	for id: Variant in s["broken"]:
		var b: Variant = s["broken"][id]
		if not (b is Dictionary) or not (b.get("t") is float or b.get("t") is int):
			push_error("KHazardEnv.restore: %s: a saved crust's t" % id)
			return false
		if b.get("heal") != null and not ((b["heal"] is float or b["heal"] is int) and float(b["heal"]) > 0.0):
			push_error("KHazardEnv.restore: %s: a saved crust's heal is above 0, or null" % id)
			return false
		B[String(id)] = {"t": float(b["t"]), "heal": null if b.get("heal") == null else float(b["heal"])}
	broken = B
	return true


static func crust_state(rec: Dictionary, _h: Dictionary, t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	var b := _broken_at(String(rec["id"]), t)
	if b.is_empty():
		return {"state": "intact", "k": 0.0, "on": false, "warn": true}
	var o := {"state": "broken", "k": 1.0, "on": true}
	if b.get("heal") != null:
		o["left"] = float(b["t"]) + float(b["heal"]) - t
	return o


## the record's own state without its stateFn (steady, or its cycle on the one clock): what a broken crust's harm does,
## and what a night record's cycle multiplies
static func _base_state(rec: Dictionary, h: Dictionary, t: float) -> Dictionary:
	var hc := h.duplicate()
	hc["stateFn"] = null
	return KHazard.state({"id": rec.get("id", ""), "at": rec["at"], "ry": rec.get("ry", 0.0), "hazard": hc}, t)


static func under_state(rec: Dictionary, h: Dictionary, t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	var U: Variant = _field(rec, "under")
	var b := _broken_at(String(U["crust"]), t) if U is Dictionary and U.get("crust") != null else {}
	if b.is_empty():
		return {"state": "held", "k": 0.0, "on": false}
	var o := _base_state(rec, h, t).duplicate()
	o["crust"] = "broken"
	return o


# ---- 2. night ----------------------------------------------------------------------------------------------------

static func night_of(rec: Dictionary) -> Dictionary:
	var n: Variant = _field(rec, "night")
	var N: Dictionary = n if n is Dictionary else {}
	return {"from": float(_d(N.get("from"), 19.0)), "to": float(_d(N.get("to"), 6.0)), "ramp": float(_d(N.get("ramp"), 2.0)),
		"still": float(_d(N.get("still"), 1.0)), "calm": float(_d(N.get("calm"), 4.0)), "base": float(_d(N.get("base"), 0.0))}


static func hour_at(t: float) -> float:
	var h := NAN
	if hour_fn.is_valid():
		h = float(hour_fn.call(t))
	elif not is_nan(hour):
		h = hour
	if is_nan(h) or is_inf(h):
		if not _warned_hour:
			_warned_hour = true
			push_warning("KHazardEnv: no world hour: set KHazardEnv.hour (or hour_fn) from the WorldClock; using noon")
		h = 12.0
	h = fmod(h, 24.0)
	return h + 24.0 if h < 0.0 else h


static func wind_at(x: float, z: float, t: float) -> float:
	if wind_fn.is_valid():
		var v: Variant = wind_fn.call(x, z, t)
		if v is Vector2:
			return sqrt(float(v.x) * float(v.x) + float(v.y) * float(v.y))
		if v is Array and (v as Array).size() >= 2:
			return sqrt(float(v[0]) * float(v[0]) + float(v[1]) * float(v[1]))
		return absf(float(v))
	return sqrt(float(wind.x) * float(wind.x) + float(wind.y) * float(wind.y))


static func night_n(N: Dictionary, hr: float) -> float:
	var a := fposmod(hr - float(N["from"]), 24.0)
	var span := fposmod(float(N["to"]) - float(N["from"]), 24.0)
	var r := float(N["ramp"])
	if a < span:
		return _sm(0.0, r, a) if r > 0.0 else 1.0
	return _sm(0.0, r, span) * (1.0 - _sm(0.0, r, a - span)) if r > 0.0 else 0.0


static func night_w(N: Dictionary, v: float) -> float:
	if float(N["calm"]) > float(N["still"]):
		return 1.0 - _sm(float(N["still"]), float(N["calm"]), v)
	return 1.0 if v <= float(N["still"]) else 0.0


static func night_state(rec: Dictionary, h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	var N := night_of(rec)
	var hr := hour_at(t)
	var wv := wind_at(float(rec["at"][0]) if is_nan(x) else x, float(rec["at"][2]) if is_nan(z) else z, t)
	var nw := night_n(N, hr) * night_w(N, wv)
	var k := float(N["base"]) + (1.0 - float(N["base"])) * nw
	if h.get("cycle") != null:
		k *= float(_base_state(rec, h, t)["k"])
	return {"state": "pooled" if nw >= 1.0 else ("pooling" if nw > 0.0 else "clear"), "k": k, "on": k > 0.0, "hour": hr, "wind": wv}


# ---- 3. fronts ---------------------------------------------------------------------------------------------------

## {spec (the checked front, defaults filled), S (arc length at each point), L, flood}
static func front_of(rec: Dictionary) -> Dictionary:
	var f: Variant = _field(rec, "front")
	if not (f is Dictionary):
		push_error("KHazardEnv: %s has no front" % rec.get("id"))
		return {}
	var path: Array = []
	for p_v: Variant in f["path"]:
		path.append([float(p_v[0]), float(p_v[1]), float(p_v[2])])
	var S: Array = [0.0]
	for i in range(1, path.size()):
		var dx: float = path[i][0] - path[i - 1][0]
		var dz: float = path[i][2] - path[i - 1][2]
		S.append(float(S[i - 1]) + sqrt(dx * dx + dz * dz))
	var sp := {"path": path, "w": float(f["w"]), "speed": float(f["speed"]), "start": float(_d(f.get("start"), 0.0)),
		"period": null if f.get("period") == null else float(f["period"]), "edge": float(_d(f.get("edge"), 2.0))}
	var is_flood: bool = f.get("len") == null
	if is_flood:
		for k: String in ["rise", "hold", "fall", "base"]:
			sp[k] = float(_d(f.get(k), 0.0))
		sp["depth"] = float(f["depth"])
	else:
		sp["len"] = float(f["len"])
	return {"spec": sp, "S": S, "L": float(S[S.size() - 1]), "flood": is_flood}


static func _near(F: Dictionary, x: float, z: float) -> Dictionary:
	var P: Array = F["spec"]["path"]
	var SS: Array = F["S"]
	var best := INF
	var s := 0.0
	var y: float = P[0][1]
	for i in P.size() - 1:
		var a: Array = P[i]
		var b: Array = P[i + 1]
		var dx: float = b[0] - a[0]
		var dz: float = b[2] - a[2]
		var L2 := dx * dx + dz * dz
		var u := clampf(((x - a[0]) * dx + (z - a[2]) * dz) / L2, 0.0, 1.0) if L2 > 0.0 else 0.0
		var px: float = a[0] + dx * u - x
		var pz: float = a[2] + dz * u - z
		var q2 := px * px + pz * pz
		if q2 < best:
			best = q2
			s = float(SS[i]) + u * (float(SS[i + 1]) - float(SS[i]))
			y = a[1] + (b[1] - a[1]) * u
	return {"s": s, "q": sqrt(best), "bed": y}


static func _u_of(sp: Dictionary, t: float) -> float:
	var u := t - float(sp["start"])
	if sp["period"] != null:
		u = fmod(u, float(sp["period"]))
		if u < 0.0:
			u += float(sp["period"])
	return u


static func _fk_of(sp: Dictionary, v: float) -> float:
	var a := float(sp["rise"])
	var b := a + float(sp["hold"])
	var c := b + float(sp["fall"])
	if v < 0.0:
		return 0.0
	if v < a:
		return _sm(0.0, a, v)
	if v < b:
		return 1.0
	if v < c:
		return 1.0 - _sm(b, c, v)
	return 0.0


static func _phase_of(sp: Dictionary, v: float) -> String:
	var a := float(sp["rise"])
	var b := a + float(sp["hold"])
	var c := b + float(sp["fall"])
	var lo := "standing" if float(sp["base"]) > 0.0 else "dry"
	if v < 0.0:
		return lo
	if v < a:
		return "rising"
	if v < b:
		return "high"
	if v < c:
		return "falling"
	return lo


static func _ck_of(sp: Dictionary, head: float, s: float) -> float:
	return _sm(head - float(sp["len"]) - float(sp["edge"]), head - float(sp["len"]), s) * (1.0 - _sm(head, head + float(sp["edge"]), s))


static func _discs(rec: Dictionary, fn: Callable, t: float) -> Array:
	var D: Variant = fn.call(t)
	if not (D is Array):
		push_error("KHazardEnv.bind_herd: %s: the herd gave no list of {x, z, r}" % rec.get("id"))
		return []
	return D


## KHAZ.frontAt: {s, q, inside, k, level?, bed?, v? (a flood's), head? (a charge's), herd?}
static func front_at(rec: Dictionary, x: float, z: float, t: float) -> Dictionary:
	var F := front_of(rec)
	var sp: Dictionary = F["spec"]
	var n := _near(F, x, z)
	var u := _u_of(sp, t)
	var o := {"s": n["s"], "q": n["q"], "inside": float(n["q"]) <= float(sp["w"]), "k": 0.0}
	var id := String(rec.get("id", ""))
	if herds.has(id):
		var inn := false
		for c_v: Variant in _discs(rec, herds[id], t):
			var c: Dictionary = c_v
			var ddx := x - float(c["x"])
			var ddz := z - float(c["z"])
			if sqrt(ddx * ddx + ddz * ddz) <= float(c["r"]):
				inn = true
				break
		o["inside"] = inn
		o["k"] = 1.0 if inn else 0.0
		o["herd"] = true
		return o
	if F["flood"]:
		var v := u - float(n["s"]) / float(sp["speed"])
		var fk := _fk_of(sp, v)
		o["level"] = float(n["bed"]) + float(sp["base"]) + float(sp["depth"]) * fk
		o["bed"] = n["bed"]
		o["v"] = v
		if o["inside"]:
			o["k"] = fk
		return o
	var head := float(sp["speed"]) * u
	o["head"] = head
	if o["inside"]:
		o["k"] = _ck_of(sp, head, float(n["s"]))
	return o


## KHAZ.floodLevel: the water's surface y at the point now; null off the path (q > w) or on a charge
static func flood_level(rec: Dictionary, x: float, z: float, t: float) -> Variant:
	var F := front_of(rec)
	if F.is_empty() or not F["flood"]:
		push_error("KHazardEnv.flood_level: %s is a charge (front.len): it has no level" % rec.get("id"))
		return null
	var A := front_at(rec, x, z, t)
	return A["level"] if A["inside"] else null


static func _front_whole(rec: Dictionary, F: Dictionary, t: float) -> Dictionary:
	var sp: Dictionary = F["spec"]
	var u := _u_of(sp, t)
	var id := String(rec.get("id", ""))
	if herds.has(id):
		return {"state": "charging", "k": 1.0, "on": true} if not _discs(rec, herds[id], t).is_empty() else {"state": "quiet", "k": 0.0, "on": false}
	if F["flood"]:
		var vmax := u
		var vmin := u - float(F["L"]) / float(sp["speed"])
		var a := float(sp["rise"])
		var b := a + float(sp["hold"])
		var v := vmax if vmax < a else (vmin if vmin > b else maxf(vmin, a))
		var k := _fk_of(sp, v)
		return {"state": "flooding" if k > 0.0 else ("standing" if float(sp["base"]) > 0.0 else "dry"), "k": k, "on": k > 0.0}
	var head := float(sp["speed"]) * u
	var L := float(F["L"])
	var s := 0.0 if head < 0.0 else (L if head - float(sp["len"]) > L else maxf(0.0, head - float(sp["len"])))
	var c := _ck_of(sp, head, s)
	return {"state": "charging" if c > 0.0 else ("coming" if head < 0.0 else "passed"), "k": c, "on": c > 0.0}


## the front's state at (x, z) and height y (NAN: a plan view); x or z NAN: the record as a whole
static func front_state(rec: Dictionary, t: float, x: float, z: float, y: float = NAN) -> Dictionary:
	var F := front_of(rec)
	var sp: Dictionary = F["spec"]
	if is_nan(x) or is_nan(z):
		return _front_whole(rec, F, t)
	var A := front_at(rec, x, z, t)
	if A.has("herd"):
		return {"state": "charging", "k": 1.0, "on": true} if A["inside"] else {"state": "clear", "k": 0.0, "on": false}
	if not A["inside"]:
		return {"state": "clear", "k": 0.0, "on": false}
	if F["flood"]:
		var k := float(A["k"]) if is_nan(y) else _sm(0.0, SURF, float(A["level"]) - y)
		var o := {"state": _phase_of(sp, float(A["v"])), "k": k, "on": k > 0.0, "level": A["level"]}
		if not is_nan(y) and y >= float(A["level"]):
			o["above"] = true
		return o
	if float(A["k"]) > 0.0:
		return {"state": "charging", "k": A["k"], "on": true}
	if float(A["head"]) < float(A["s"]):
		return {"state": "coming", "k": 0.0, "on": false, "left": (float(A["s"]) - float(A["head"])) / float(sp["speed"])}
	return {"state": "passed", "k": 0.0, "on": false}


## 'KHAZ.front' in KHazard.STATES: front_state at the height cur_y the host set (NAN: a plan view)
static func front_state_fn(rec: Dictionary, _h: Dictionary, t: float, _speed: float, x: float, z: float) -> Dictionary:
	return front_state(rec, t, x, z, cur_y)


## KHAZ.bindHerd: a charge's live herd (fn(t) -> [{x, z, r}...]); an invalid Callable unbinds
static func bind_herd(rec: Dictionary, fn: Callable) -> void:
	var F := front_of(rec)
	if F.is_empty() or F["flood"]:
		push_error("KHazardEnv.bind_herd: %s is a flood: a herd binds to a charge (front.len)" % rec.get("id"))
		return
	if not fn.is_valid():
		herds.erase(String(rec["id"]))
	else:
		herds[String(rec["id"])] = fn
