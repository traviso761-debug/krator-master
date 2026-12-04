extends RefCounted
## The breath family of KHazard's named state functions (KHazard.load_states() registers them by name):
##   'GILLS.suck'   the Gills' sumps drawing on the in-breath (Suq): k = 1 - GILLS.breath(the clock in days), state
##                  drawing / still. The one line is the same in all three stations' copies
##                  (biomes/catch/stations/gills-candles, biomes/godthrone/stations/gills, biomes/xanadu/stations/gills,
##                  87-host-gills.js); the breath is biomes/gills/src/44-gills-life.js's GILLS.breath. The copies differ
##                  only in the page clock they read (gillsClockT): Catch GDAY() + (the host clock's hour, else STAGE.hour,
##                  18.6) / 24; Godthrone GDAY() (0 without it) + (the host clock's hour, else ATMOS.SKY.viewHour or 6) / 24;
##                  Xanadu (89x-host-fountain.js) ?day= + the host clock's day + hour / 24, else viewHour / 24.
##   'LUNG.breath'  the Cliff Lungs' hazards on the one breath (biomes/clivobredos/src/41-biome-lung-data.js): the record's
##                  seed names its role (":draw", ":cold", ":film", ":sphincter"), LUNG.roleK(role, LUNG.breath(now)).
## Hosts preload this file (no class_name) and set the clocks:
##   gills_days        the page's clock in days (day + hour / 24) for GILLS.suck; NAN: t / KCLOCK.DAY_SECONDS (4320 s)
##   lung_now          [t days, W weather or null] for LUNG.breath, as LUNG.now() on the page ([0.5, null] by default)
## Pure helpers: gills_nod_phase(t), gills_breath_at(u), gills_breath(t or {phase}), gills_peak_hour(day);
##   lung_engines(t, W), lung_breath(t, W), lung_deck_k(hour), deck_level(hour, W, o) (ATMOS.deckLevel), lung_role_k(role, b),
##   lung_role_of(h), lung_atm_at(y), lung_y_at(atm), lung_band_at(atm).
## GAPS: GILLS.suck ignores KHazard's t on the page (it reads the page clock); the port reads gills_days, which the host
## must keep with its WorldClock (the fallback t / 4320 is a world day of motion seconds, not the page's clock). LUNG's
## layout, hazards, sites, yield and physics are placement and economy data, not state functions: not ported here.
## The season (LUNG's summer when W has none) is KCLOCK.season's GDScript twin, res://tests/clock/kseason.gd.

const KSeason := preload("res://tests/clock/kseason.gd")

## seconds a game day: one game day for every scene, clock.day_real_min real minutes at 1x (the Sim master's ruling, 2026-12-04; KGamePace reads it). It was KCLOCK.DAY_SECONDS, 4320; the JS page's KCLOCK moves with it at the
## all-builds rebuild (the ledger's godot-four-days)
static var DAY_SECONDS: float = KGamePace.DAY_REAL_MIN * 60.0
static var gills_days := NAN
static var lung_now: Array = [0.5, null]

# ---- GILLS (44-gills-life.js) --------------------------------------------------------------------------------------
const SID := 1.0027379
const NOD := 4.04
const PLAT := 1.5 / 24.0
const RAMP := 1.0 / 24.0


## (static methods by name, not lambdas: a lambda kept in KHazard.STATES outlives its script at exit and crashes it)
static func register(states: Dictionary) -> void:
	var me: GDScript = load("res://krator/hazard/states/breath.gd")
	states["GILLS.suck"] = Callable(me, "_st_gills")
	states["LUNG.breath"] = Callable(me, "_st_lung")


static func _st_gills(rec: Dictionary, h: Dictionary, t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	return gills_suck(rec, h, t)


static func _st_lung(rec: Dictionary, h: Dictionary, _t: float, _speed: float, _x: float, _z: float) -> Dictionary:
	return lung_state(rec, h)


static func _fr(v: float) -> float:
	return v - floorf(v)


## the cl-based smoothstep both fragments use (no guard for b <= a)
static func _sm(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func gills_nod_phase(t: float) -> float:
	return _fr(t * SID + (NOD - PI / 2.0) / TAU)


static func gills_breath_at(u: float) -> float:
	var d := minf(u, 1.0 - u) / SID
	return 1.0 if d <= PLAT else 1.0 - _sm(PLAT, PLAT + RAMP, d)


## t a clock in days, or ATMOS.libration's record {phase}
static func gills_breath(t: Variant) -> float:
	if t is Dictionary:
		return gills_breath_at(_fr(float(t["phase"]) + (NOD - PI / 2.0) / TAU))
	return gills_breath_at(gills_nod_phase(float(t)))


static func gills_peak_hour(day: float) -> float:
	var k := ceilf(day * SID + (NOD - PI / 2.0) / TAU)
	var t := (k - (NOD - PI / 2.0) / TAU) / SID
	return (t - day) * 24.0


static func gills_suck(_rec: Dictionary, _h: Dictionary, t: float) -> Dictionary:
	var days := gills_days if not is_nan(gills_days) else t / DAY_SECONDS
	var k := 1.0 - gills_breath(days)
	return {"state": "drawing" if k > 0.0 else "still", "k": k, "on": k > 0.0}


# ---- ATMOS.deckLevel (core/atmos/fx/89-atmos-fx-deckday.js) --------------------------------------------------------

static func _jmod(a: float, b: float) -> float:
	return fmod(a, b)


static func _ss(a: float, b: float, x: float) -> float:
	var t := maxf(0.0, minf(1.0, (x - a) / (b - a)))
	return t * t * (3.0 - 2.0 * t)


static func _day_k(h: float, hi: float, lo: float) -> float:
	var H := _jmod(_jmod(h, 24.0) + 24.0, 24.0)
	var a := _jmod(_jmod(lo - hi, 24.0) + 24.0, 24.0)
	var u := _jmod(_jmod(H - hi, 24.0) + 24.0, 24.0)
	return 1.0 - _ss(0.0, a, u) if u <= a else _ss(a, 24.0, u)


## the deck's level at an hour: o {y, lap 60, burn 60, high 8, low 15.5, fog 40, rain 25}, W {fog, rain} 0..1 or null
static func deck_level(hour: float, W: Variant, o: Dictionary) -> float:
	var y := float(o["y"])
	var lap := float(o["lap"]) if o.get("lap") != null else 60.0
	var burn := float(o["burn"]) if o.get("burn") != null else 60.0
	var hi := float(o["high"]) if o.get("high") != null else 8.0
	var lo := float(o["low"]) if o.get("low") != null else 15.5
	var k := _day_k(hour, hi, lo)
	var w: Dictionary = W if W is Dictionary else {}
	var up := (float(o["fog"]) if o.get("fog") != null else 40.0) * float(w.get("fog", 0.0) if w.get("fog") else 0.0) \
		+ (float(o["rain"]) if o.get("rain") != null else 25.0) * float(w.get("rain", 0.0) if w.get("rain") else 0.0)
	return y - burn + (lap + burn) * k + up


# ---- LUNG (41-biome-lung-data.js) ----------------------------------------------------------------------------------
const DECK := {"high": 7.5, "low": 15.5, "lap": 60.0, "burn": 60.0}
const W0 := {"wet": 0.9, "cloud": 0.0, "wind": 7.0}
const BAND := 0.05
const BANDS := 12
const BAND_RAMP := [[1.60, [0.36, 0.30, 0.46]], [1.50, [0.20, 0.40, 0.44]], [1.40, [0.26, 0.46, 0.40]], [1.30, [0.44, 0.52, 0.38]],
	[1.20, [0.58, 0.54, 0.34]], [1.12, [0.62, 0.40, 0.24]], [1.05, [0.72, 0.64, 0.52]], [1.00, [0.80, 0.76, 0.68]]]
const BAND_NAMES := ["violet", "teal", "sea-green", "sage", "olive", "ochre", "rust", "bone"]
const ROLES := ["draw", "cold", "film", "sphincter"]


static func lung_deck_k(hour: float) -> float:
	return deck_level(hour, null, {"y": 0.0, "lap": 1.0, "burn": 0.0, "high": DECK["high"], "low": DECK["low"], "fog": 0.0, "rain": 0.0})


static func _season_of(t: float, W: Dictionary) -> float:
	if W.get("summer") != null:
		return clampf(float(W["summer"]), -1.0, 1.0)
	var d := floorf(t)
	return float(KSeason.season(d, (t - d) * 24.0)["summer"])


static func _w(W: Dictionary, key: String) -> float:
	return float(W[key]) if W.get(key) != null else float(W0[key])


## {latent, solar, reverse, wind, summer, hour, b}: the breath's parts at t days in weather W {wet, cloud, wind, summer, sun}
static func lung_engines(t: float, W_in: Variant = null) -> Dictionary:
	var W: Dictionary = W_in if W_in is Dictionary else {}
	var wet := clampf(_w(W, "wet"), 0.0, 1.0)
	var cloud := clampf(_w(W, "cloud"), 0.0, 1.0)
	var wind := maxf(0.0, _w(W, "wind"))
	var summer := _season_of(t, W)
	var h := _fr(t) * 24.0
	var warm := _sm(5.0, 7.0, h) * (1.0 - _sm(16.0, 18.5, h))
	var latent := 0.3 * wet * lung_deck_k(h) * warm / 0.98
	var sun_k := 1.0 if W.get("sun") == null else clampf(float(W["sun"]), 0.0, 1.0)
	var sun := maxf(0.0, sin(PI * (h - 6.0) / 12.0))
	var solar := pow(sun, 1.5) * (1.0 - 0.7 * cloud) * (0.85 + 0.15 * summer) * sun_k
	var night := maxf(_sm(19.0, 21.5, h), 1.0 - _sm(4.5, 6.0, h))
	var winter := _sm(0.2, -0.6, summer)
	var reverse := -0.2 * winter * night * (1.0 - cloud)
	var b := latent + solar + reverse
	var wk := clampf(wind / 7.0, 0.0, 1.5)
	if b > 0.0:
		b *= 1.0 + 0.1 * wk
	return {"latent": latent, "solar": solar, "reverse": reverse, "wind": wk, "summer": summer, "hour": h, "b": clampf(b, -1.0, 1.0)}


static func lung_breath(t: float, W: Variant = null) -> float:
	return float(lung_engines(t, W)["b"])


static func lung_atm_at(y: float) -> float:
	return 1.6 * exp(-y / 8000.0)


static func lung_y_at(atm: float) -> float:
	return -8000.0 * log(atm / 1.6)


## {i, name, col: [r, g, b], atm0, atm1}: the pressure band a ring is born in; {} for atm <= 0
static func lung_band_at(atm: float) -> Dictionary:
	if not is_finite(atm) or atm <= 0.0:
		push_error("LUNG.bandAt: atm is a number over 0")
		return {}
	var i := clampi(int(floorf((1.6 - atm) / BAND + 1e-9)), 0, BANDS - 1)
	var mid := 1.6 - (i + 0.5) * BAND
	var c: Array = BAND_RAMP[BAND_RAMP.size() - 1][1]
	var nm: String = BAND_NAMES[BAND_NAMES.size() - 1]
	for k in BAND_RAMP.size() - 1:
		var a: Array = BAND_RAMP[k]
		var b: Array = BAND_RAMP[k + 1]
		if mid <= float(a[0]) and mid >= float(b[0]):
			var f := (float(a[0]) - mid) / (float(a[0]) - float(b[0]))
			c = [0, 1, 2].map(func(j: int) -> float: return float(a[1][j]) + (float(b[1][j]) - float(a[1][j])) * f)
			nm = BAND_NAMES[k if f < 0.5 else k + 1]
			break
	return {"i": i, "name": nm, "col": c.map(func(v: float) -> float: return roundf(v * 1000.0) / 1000.0),
		"atm0": 1.6 - i * BAND, "atm1": 1.6 - (i + 1) * BAND}


## a hazard's state at breath b by its role; {} for an unknown role
static func lung_role_k(role: String, b: float) -> Dictionary:
	if role == "draw":
		var k := clampf(b, 0.0, 1.0)
		return {"state": "drawing" if k > 0.02 else "still", "k": k, "on": k > 0.02}
	if role == "cold":
		var k := clampf(-b / 0.2, 0.0, 1.0)
		return {"state": "cold breath" if k > 0.02 else "still", "k": k, "on": k > 0.02}
	if role == "film":
		return {"state": "wet", "k": 0.6 + 0.4 * b if b > 0.0 else 0.6, "on": true}
	if role == "sphincter":
		var k := 1.0 - _sm(0.05, 0.25, absf(b))
		return {"state": "closing" if k > 0.5 else "open", "k": k, "on": k > 0.5}
	push_error("LUNG.roleK: no role " + role)
	return {}


## the role a record's seed names (".. :draw"), or ""
static func lung_role_of(h: Dictionary) -> String:
	var s: Variant = h.get("seed")
	if not (s is String):
		return ""
	for r: String in ROLES:
		if (s as String).ends_with(":" + r):
			return r
	return ""


static func lung_state(_rec: Dictionary, h: Dictionary) -> Dictionary:
	var role := lung_role_of(h)
	if role == "":
		return {"state": "steady", "k": 1.0, "on": true}
	return lung_role_k(role, lung_breath(float(lung_now[0]), lung_now[1]))
