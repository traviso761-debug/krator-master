## THE CLIMATE UNDER THE EYE in Greater Xanadu, for the weather toggle (krator/weather_control.gd climate_fn; 2026-12-14).
## The scale model's own numbers, not a table: the year's rain from the sphere's bake (data/xanadu-sphere/rain.png, 2 km a
## texel, byte / 255 x 4000 mm as xanadu_sphere.gd reads it), the air's mean temperature the site's mean carried by the lapse
## rate to the ground's height (xa_climate_hud.gd's law: the bake's temperature grid is not used, xanadu_open.gd TREE_LINE_C
## says why), its pressure the sphere's barometric law. They become the weather cells' axes on the crops kit's scales:
##   warmth    (T + 5) / 35, clamped: polar -5 C, cool 5, temperate 12, subtropic 18, tropic 25, hot 30
##   aridity   1 - log2(rain / 200 mm) / 4, clamped: 200 mm arid (1), 400 semiarid, 800 subhumid, 1600 humid, 3200 wet (0)
##   pressure  0.6 under 0.9 atm, 1.6 from 1.5 atm, else 1 (ATMOS.wxAxesFromCrops's three steps)
## and the flags: cold under 2 C (the cells' snow share), dry under 250 mm (the dust share). So the Catch's floor raises dust,
## the Nail's summit snow and thunder, the Gihon basin rain; and the toggle offers what the place allows.
extends RefCounted

const DATA := "res://data/xanadu-sphere/"
const LAPSE := 0.0065

var ok := false
var _rain := PackedFloat32Array()
var _nx := 0
var _nz := 0
var _box := Vector2.ZERO
var _origin_px := Vector2(960.0, 1540.0)
var _m_per_px := 2000.0
var subregions: Array = []


func load_data() -> bool:
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA + "meta.json")) if FileAccess.file_exists(DATA + "meta.json") else null
	if not (meta is Dictionary):
		return false
	var M: Dictionary = meta
	var bp: Array = M.get("box_px", [744, 1272, 1643, 1721])
	_box = Vector2(float(bp[0]), float(bp[1]))
	var op: Array = M.get("origin_px", [960, 1540])
	_origin_px = Vector2(float(op[0]), float(op[1]))
	_m_per_px = float(M.get("m_per_sample", 2000.0)) * float(M.get("step", 1))
	subregions = M.get("subregions", [])
	var img := Image.new()
	if img.load(DATA + "rain.png") != OK:
		return false
	if img.get_format() != Image.FORMAT_L8:
		img.convert(Image.FORMAT_L8)
	_nx = img.get_width()
	_nz = img.get_height()
	var b := img.get_data()
	_rain.resize(_nx * _nz)
	for i in _nx * _nz:
		_rain[i] = float(b[i]) / 255.0 * 4000.0
	ok = true
	return true


## the year's rain at a scene point (metres), mm, bilinear; -1 outside the bake
func rain_at(sx: float, sz: float) -> float:
	if not ok:
		return -1.0
	var fx := _origin_px.x + sx / _m_per_px - _box.x
	var fz := _origin_px.y + sz / _m_per_px - _box.y
	if fx < 0.0 or fz < 0.0 or fx >= float(_nx - 1) or fz >= float(_nz - 1):
		return -1.0
	var x0 := int(fx)
	var z0 := int(fz)
	var tx := fx - x0
	var tz := fz - z0
	var i := z0 * _nx + x0
	return lerpf(lerpf(_rain[i], _rain[i + 1], tx), lerpf(_rain[i + _nx], _rain[i + _nx + 1], tx), tz)


## the subregion a scene point lies in (meta.json subregions: centre and radius in px), or ""
func subregion_at(sx: float, sz: float) -> String:
	var p := Vector2(_origin_px.x + sx / _m_per_px, _origin_px.y + sz / _m_per_px)
	var best := ""
	var bd := INF
	for s in subregions:
		var c: Array = s.get("center_px", [0, 0])
		var d := p.distance_to(Vector2(float(c[0]), float(c[1])))
		if d <= float(s.get("radius_px", 0.0)) and d < bd:
			bd = d
			best = str(s.get("id", ""))
	return best


static func axes_of(rain_mm: float, temp_c: float, p_atm: float) -> Dictionary:
	var w := clampf((temp_c + 5.0) / 35.0, 0.0, 1.0)
	var a := clampf(1.0 - log(maxf(rain_mm, 1.0) / 200.0) / log(2.0) / 4.0, 0.0, 1.0)
	return {"warmth": w, "aridity": a, "pressure": 0.6 if p_atm < 0.9 else (1.6 if p_atm >= 1.5 else 1.0)}


## the climate record krator/weather_control.gd takes: {axes, climate, source, koppen}
func climate_at(sx: float, sz: float, ground_h: float, site_temp: float, site_h: float) -> Dictionary:
	var r := rain_at(sx, sz)
	if r < 0.0:
		return {}
	var t := site_temp - LAPSE * (ground_h - site_h)
	var p := KratorCatchBowlNetwork.pressure_at_elev(ground_h)
	var flags := {}
	if t < 2.0:
		flags["cold"] = true
	if r < 250.0:
		flags["dry"] = true
	var sub := subregion_at(sx, sz)
	return {"axes": axes_of(r, t, p), "climate": flags, "koppen": [],
		"source": "%s%d mm, %.0f C, %.2f atm (the scale model)" % [(sub + ": ") if sub != "" else "", roundi(r), t, p],
		"rain_mm": r, "temp_c": t, "p_atm": p, "subregion": sub}
