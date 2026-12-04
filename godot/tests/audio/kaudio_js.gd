# core/audio's shared helpers in GDScript: the JS directors' number rules, so kcue.gd, ksoundscape.gd and kmusic.gd clean and
# curve exactly as 22-core-audio-cues.js, 24-core-audio-soundscape.js and 26-core-audio-music.js do.
#   num(v, lo, hi, d)     JS num(): +v, then clamped; missing or not a number -> d (null and false count as 0, true as 1)
#   round_js(x)           Math.round: halves go up (GDScript's round() goes away from zero)
#   eval_curve(pts, x, cyclic)   the directors' evalCurve (a stable sort on x, cyclic wrap for hours)
extends RefCounted


## JS's unary plus: null 0, bools 0/1, numbers as they are, strings parsed ("" is 0), anything else NaN
static func plus(v: Variant) -> float:
	if v == null:
		return 0.0
	match typeof(v):
		TYPE_BOOL:
			return 1.0 if v else 0.0
		TYPE_INT, TYPE_FLOAT:
			return float(v)
		TYPE_STRING, TYPE_STRING_NAME:
			var s := String(v).strip_edges()
			if s == "":
				return 0.0
			return float(s) if s.is_valid_float() or s.is_valid_int() else NAN
	return NAN


## JS num(v, lo, hi, d) on a record's field: an absent key is undefined (NaN in JS), so it takes d
static func num_of(r: Dictionary, key: String, lo: float, hi: float, d: float) -> float:
	if not r.has(key):
		return d
	return num(r[key], lo, hi, d)


static func num(v: Variant, lo: float, hi: float, d: float) -> float:
	var x := plus(v)
	if is_nan(x) or is_inf(x):
		return d
	return minf(hi, maxf(lo, x))


static func round_js(x: float) -> float:
	return floorf(x + 0.5)


static func str_of(r: Dictionary, key: String, d: String, cap: int) -> String:
	var v: Variant = r.get(key)
	if v == null or (typeof(v) == TYPE_STRING and String(v) == "") or (typeof(v) == TYPE_BOOL and not v) or ((typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT) and float(v) == 0.0):
		return d.substr(0, cap)
	return js_string(v).substr(0, cap)


## String(v) as JS writes it for the values records carry (whole floats print without ".0")
static func js_string(v: Variant) -> String:
	if typeof(v) == TYPE_FLOAT and float(v) == floorf(float(v)) and absf(float(v)) < 1e15:
		return str(int(v))
	return str(v)


## a stable sort of [x, y] points on x (JS's Array.prototype.sort is stable; GDScript's sort_custom is not)
static func sort_points(points: Array) -> Array:
	var pts := points.duplicate()
	for i in range(1, pts.size()):
		var cur: Variant = pts[i]
		var j := i - 1
		while j >= 0 and float(pts[j][0]) > float(cur[0]):
			pts[j + 1] = pts[j]
			j -= 1
		pts[j + 1] = cur
	return pts


static func eval_curve(points: Variant, x: float, cyclic_max: float) -> float:
	if not (points is Array) or (points as Array).is_empty():
		return 1.0
	var p: Array = points
	if p.size() == 1:
		return clampf(num(p[0][1], 0.0, 1.0, 1.0), 0.0, 1.0)
	var pts := sort_points(p)
	if cyclic_max > 0.0:
		x = fmod(fmod(x, cyclic_max) + cyclic_max, cyclic_max)
		var first: Array = pts[0]
		var last: Array = pts[pts.size() - 1]
		if x < float(first[0]):
			var span := float(first[0]) + (cyclic_max - float(last[0]))
			var t := (x + (cyclic_max - float(last[0]))) / span
			return clampf(float(last[1]) + t * (float(first[1]) - float(last[1])), 0.0, 1.0)
		if x > float(last[0]):
			var span2 := float(first[0]) + (cyclic_max - float(last[0]))
			var t2 := (x - float(last[0])) / span2
			return clampf(float(last[1]) + t2 * (float(first[1]) - float(last[1])), 0.0, 1.0)
	else:
		if x <= float(pts[0][0]):
			return clampf(float(pts[0][1]), 0.0, 1.0)
		if x >= float(pts[pts.size() - 1][0]):
			return clampf(float(pts[pts.size() - 1][1]), 0.0, 1.0)
	for i in pts.size() - 1:
		var p0: Array = pts[i]
		var p1: Array = pts[i + 1]
		if x >= float(p0[0]) and x <= float(p1[0]):
			var rng := float(p1[0]) - float(p0[0])
			if rng <= 0.0:
				return clampf(float(p0[1]), 0.0, 1.0)
			var f := (x - float(p0[0])) / rng
			return clampf(float(p0[1]) + f * (float(p1[1]) - float(p0[1])), 0.0, 1.0)
	return 1.0


static func eval_weather(curves: Variant, atmos: Variant) -> float:
	if not (curves is Dictionary):
		return 1.0
	var c: Dictionary = curves
	var a: Dictionary = atmos if atmos is Dictionary else {}
	var w := 1.0
	if c.get("rain"):
		w *= eval_curve(c["rain"], num_of(a, "rain", 0.0, 1.0, 0.0), 0.0)
	if c.get("wind"):
		w *= eval_curve(c["wind"], num_of(a, "wind", 0.0, 3.0, 1.0), 0.0)
	if c.get("fog"):
		w *= eval_curve(c["fog"], num_of(a, "fog", 0.0, 1.0, 0.0), 0.0)
	return clampf(w, 0.0, 1.0)
