# core/clock's season in GDScript: the twin of KCLOCK.season (20-core-clock.js; biomes/hyperjungle/PLAN-LANDS.md, gap H7).
# Where a world day falls in the sky model's year (krator/sky_model.gd's yearD, startDay, solsticeDay; day 0 is game
# start's date), as plain numbers. kseason_test.gd checks it against golden-season.json, which test-clock.js writes.
#
#   KSeason.season(day, hour, o) -> {yearDay, phase, summer, wet, dry, quarter, name}
#   o: {latitude, lagD, sharp, wetIn, year: {yearD, startDay, solsticeDay}}: the same keys as the JavaScript
extends RefCounted

const YEAR := {"yearD": 365.0, "startDay": 259.0, "solsticeDay": 350.0}
const NAMES := ["summer", "autumn", "winter", "spring"]


static func _frac(x: float) -> float:
	return x - floor(x)


static func season(day: float, hour: float, o: Dictionary = {}) -> Dictionary:
	var y: Dictionary = o.get("year", YEAR)
	var yd_n := float(y["yearD"])
	var t := day + hour / 24.0
	var yd := yd_n * _frac((float(y["startDay"]) + t) / yd_n)
	var north: bool = o.get("latitude") != null and float(o["latitude"]) > 0.0
	var half := 0.5 if north else 0.0
	var lag := float(o.get("lagD", 0.0))
	var sh := float(o.get("sharp", 0.0))
	var sol := float(y["solsticeDay"])
	var ph := _frac((yd - sol) / yd_n + half)
	var lw := cos(TAU * _frac((yd - sol - lag) / yd_n + half))
	if o.get("wetIn") == "winter":
		lw = -lw
	var wet := 0.5 + 0.5 * tanh(sh * lw) / tanh(sh) if sh > 0.0 else 0.5 + 0.5 * lw
	var q := int(floor(_frac(ph + 0.125) * 4.0)) % 4
	return {"yearDay": yd, "phase": ph, "summer": cos(TAU * ph), "wet": wet, "dry": 1.0 - wet, "quarter": q, "name": NAMES[q]}


static func _sm(a: float, b: float, v: float) -> float:
	var t := clampf((v - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


# KCLOCK.flush's twin (opt/21-core-clock-flush.js): the copper flush, a pulse keyed to the day the wet last rose through one half.
#   KSeason.flush(day, hour, o) -> {flush (0..1), since (days since the rains began)}; o adds rise (5), hold (18), fade (12) days
static func flush(day: float, hour: float, o: Dictionary = {}) -> Dictionary:
	var y: Dictionary = o.get("year", YEAR)
	var yd_n := float(y["yearD"])
	var s := season(day, hour, o)
	var north: bool = o.get("latitude") != null and float(o["latitude"]) > 0.0
	var lag := float(o.get("lagD", 0.0)) if o.get("lagD") != null else 0.0
	var arg := (float(s["yearDay"]) - float(y["solsticeDay"]) - lag) / yd_n + (0.5 if north else 0.0)
	var a0 := 0.25 if o.get("wetIn") == "winter" else 0.75
	var since := yd_n * _frac(arg - a0)
	var rise := float(o.get("rise", 5.0)) if o.get("rise") != null else 5.0
	var hold := float(o.get("hold", 18.0)) if o.get("hold") != null else 18.0
	var fade := float(o.get("fade", 12.0)) if o.get("fade") != null else 12.0
	return {"flush": _sm(0.0, rise, since) * (1.0 - _sm(rise + hold, rise + hold + fade, since)), "since": since}


# the leaf shader's two global uniforms (godot/shaders/lib/season.gdshaderinc) from a world day and hour: season_dry from
# season(), season_flush from flush(). o: the season's options, and the flush's (rise, hold, fade). Call it each frame.
static func set_globals(day: float, hour: float, o: Dictionary = {}) -> void:
	RenderingServer.global_shader_parameter_set("season_dry", float(season(day, hour, o)["dry"]))
	RenderingServer.global_shader_parameter_set("season_flush", float(flush(day, hour, o)["flush"]))


# ---- the caller (docs/FEATURE-GAP-2026-12-21.md: set_globals had none) ----------------------------------------------
# A host calls KSeasonDriver.attach(self) once (krator/kseason_driver.gd, a node that calls tick below as the days pass),
# or tick(source) itself. With no calendar the season is NEUTRAL: both globals 0, their values in project.godot, so a
# scene with no clock looks as it did before anything called this.
const NEUTRAL := {"dry": 0.0, "flush": 0.0}


# a calendar's [day, hour], or [] where `src` is none:
#   an Object with `day` and `hour` (KratorSky: days since game start, the hour 0..24)
#   a Callable returning the game day as one number (KGameSession.game_day: the hour is its fraction), or [day, hour]
#   a Dictionary {day, hour}, or a number (the game day)
static func calendar_of(src: Variant) -> Array:
	if src == null:
		return []
	if src is Callable:
		if not (src as Callable).is_valid():
			return []
		return calendar_of((src as Callable).call())
	if src is float or src is int:
		var t := float(src)
		if not is_finite(t):
			return []
		return [floor(t), (t - floor(t)) * 24.0]
	if src is Array:
		var a: Array = src
		if a.size() >= 2 and (a[0] is float or a[0] is int) and (a[1] is float or a[1] is int):
			return [float(a[0]), float(a[1])]
		return []
	if src is Dictionary:
		var d: Dictionary = src
		if d.get("day") == null:
			return []
		return [float(d["day"]), float(d.get("hour", 0.0))]
	if src is Object:
		if not is_instance_valid(src):
			return []
		var day: Variant = (src as Object).get("day")
		if not (day is float or day is int):
			return []
		var hour: Variant = (src as Object).get("hour")
		return [float(day), float(hour) if (hour is float or hour is int) else 0.0]
	return []


# the two numbers the leaf shader gets for a calendar: {dry, flush, calendar (false: neutral)}
static func values(src: Variant, o: Dictionary = {}) -> Dictionary:
	var c := calendar_of(src)
	if c.is_empty():
		return {"dry": float(NEUTRAL["dry"]), "flush": float(NEUTRAL["flush"]), "calendar": false}
	return {"dry": float(season(float(c[0]), float(c[1]), o)["dry"]), "flush": float(flush(float(c[0]), float(c[1]), o)["flush"]), "calendar": true}


# sets the two globals from a calendar (or to neutral where there is none) and returns values()
static func tick(src: Variant = null, o: Dictionary = {}) -> Dictionary:
	var v := values(src, o)
	RenderingServer.global_shader_parameter_set("season_dry", float(v["dry"]))
	RenderingServer.global_shader_parameter_set("season_flush", float(v["flush"]))
	return v
