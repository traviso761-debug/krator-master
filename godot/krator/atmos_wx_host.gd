extends Node
## THE WEATHER CELLS' HOST in Godot: the twin of core/atmos/wx/89-atmos-wx-host.js, as core/atmos/GODOT.md ("Weather cells")
## lays it out, on krator/atmos_cells.gd (the cells themselves, exact against core/atmos/wx/golden-cells.json):
##   the eye    each frame the cells' sample at the camera (weather_at) is the Atmos autoload's W in mode "live" (atmos.gd
##              weather_step takes it as it is): the rain, the fog, the snow and the wet fall where the cells are; and the sky's
##              weather (sky.gd `weather`: grey and wet by ATMOS.wxLook's law; no cover: the map clouds the sky)
##   the map    the coverage map (cover, dark, precipitation, fog; n x n texels over span m round the camera, P.map) redrawn every
##              P.map.every s or when the camera has moved a texel, on a worker thread, uploaded as the global sampler2D
##              atm_wx_map with atm_wx_box (centre x, z, span, on) and atm_wx_mean (the system's mean): what the cloud deck
##              (shaders/clouddeck.gdshader) and the ground's cloud shadows (atmos_cloudshade.gdshaderinc) take the cells from;
##              and as the sky material's uWxMap, uWxBox, uWxMean: the sky's cumulus and its volumetric clouds stand over the cells
## A scene that is not an export reads the presets from godot/data/atmos/wxcells.json (godot/tools/export_wxcells.py): the
## preset and its biome's axes (kits/crops, as ATMOS.wxAxesFromCrops gives them).
##   var H = AtmosWxHost.new(); add_child(H); H.setup(preset, {"seed": s, "climate": {...}, "axes": {...}}, wind_base, sky)
## THE MAP MOVES SMOOTHLY (the owner, 2026-12-01: the clouds "advance in a stepwise fashion that's a little too
## stop-motion-ey"). The map was redrawn once a second into 8-bit texels and swapped in whole: the clouds' edges are a
## threshold on it, so each swap moved every edge at once and nothing moved between swaps (measured from a fixed eye: a
## frame differed from the last by 0.02 of a level, and by 0.11 across a swap). Now (1) the map is redrawn every
## `map_every` s (0.1; the preset's `every` is the web twin's, and a ceiling here), (2) its texels are half floats, so a
## slow change is not held back and then let go a 255th at a time, and (3) between redraws the map's box rides the
## system's wind (every cell drifts at S.vx, S.vz: a translation of the whole map), so the cells move every frame.
## mode "clear" keeps the map (and the deck it shapes) but holds the eye's weather clear: the shots (verify passes ?weather=clear).

const Cells := preload("res://krator/atmos_cells.gd")

var C: RefCounted = null
var S: Dictionary = {}
var P: Dictionary = {}
var sky: Node = null
var mode := "live"
var live: Dictionary = {}
var _t := 0.0
var _img: Image = null
var _tex: ImageTexture = null
var _map_t := -1e9
var _cx := INF
var _cz := INF
var _task := -1
var _res := PackedFloat64Array()
var _res_box := Vector4.ZERO
var box := Vector4(0, 0, 1, 0)   # the map's box as last uploaded (the global atm_wx_box; headless Godot keeps no globals to read)
var stats := {"map_draws": 0, "map_ms": 0.0}
var map_every := 0.1             # s between the map's redraws (see THE MAP MOVES SMOOTHLY)
var _res_f := PackedFloat32Array()
var _res_t := 0.0                # the clock the map in flight was drawn at
var _up_t := 0.0                 # the clock the uploaded map was drawn at
var _up_box := Vector4(0, 0, 1, 0)


func setup(preset: Dictionary, input: Dictionary, wind_base: Array, p_sky: Node) -> void:
	P = preset
	C = Cells.new(preset, wind_base)
	S = C.system(input)
	sky = p_sky
	var n := int((P["map"] as Dictionary)["n"])
	_img = Image.create_empty(n, n, false, Image.FORMAT_RGBAH)
	_tex = ImageTexture.create_from_image(_img)
	RenderingServer.global_shader_parameter_set("atm_wx_map", _tex)
	RenderingServer.global_shader_parameter_set("atm_wx_box", Vector4(0, 0, 1, 0))
	var m: Array = C.call("mean", S)
	RenderingServer.global_shader_parameter_set("atm_wx_mean", Vector4(float(m[0]), float(m[1]), float(m[2]), float(m[3])))
	# THE SKY (shaders/atmos_sky.gdshaderinc, atmWx and atmCloudCoverAt: generated with the cells by godot/tools/atmos_sky.js):
	# its own material uniforms, the same map. The flat cumulus and the volumes cloud over where the cells are, a storm's base
	# darkens and its tower thickens; the ground's cloud shadows (atmos_cloudshade.gdshaderinc) read the globals above
	var sm: ShaderMaterial = sky.get("mat") if sky != null else null
	if sm != null:
		sm.set_shader_parameter("uWxMap", _tex)
		sm.set_shader_parameter("uWxBox", Vector4(0, 0, 1, 0))
		sm.set_shader_parameter("uWxMean", Vector4(float(m[0]), float(m[1]), float(m[2]), float(m[3])))


## the module clock: the Atmos autoload's (its t), so the cells, the deck and the waves keep one time
func clock() -> float:
	var A := get_node_or_null("/root/Atmos")
	return float(A.get("t")) if A != null else _t


func _process(dt: float) -> void:
	_t += dt
	if C == null:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var tt := clock()
	var p := cam.global_position
	live = C.call("weather_at", p.x, p.z, tt, S)
	_feed()
	_ride(tt)
	# the map: on a worker, uploaded when it is done
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_upload()
		return
	var M: Dictionary = P["map"]
	var n := int(M["n"])
	var span := float(M["span"])
	var px := span / float(n)
	var cx := roundf(p.x / px) * px
	var cz := roundf(p.z / px) * px
	if tt - _map_t < minf(float(M["every"]), map_every) and cx == _cx and cz == _cz:
		return
	_map_t = tt
	_cx = cx
	_cz = cz
	_res_box = Vector4(cx, cz, span, 1.0)
	_res_t = tt
	_task = WorkerThreadPool.add_task(func() -> void:
		var u0 := Time.get_ticks_usec()
		_res = C.call("cover_map", S, tt, cx, cz, n, span)
		_res_f = _floats(_res, n)
		stats["map_ms"] = float(Time.get_ticks_usec() - u0) / 1000.0)


## the map's values as 32-bit floats, clamped (on the worker: the upload is then one copy)
static func _floats(res: PackedFloat64Array, n: int) -> PackedFloat32Array:
	var f := PackedFloat32Array()
	f.resize(n * n * 4)
	for i in range(mini(res.size(), n * n * 4)):
		f[i] = clampf(res[i], 0.0, 1.0)
	return f


## between redraws the uploaded map rides the system's wind: its box moves with the cells, every frame
func _ride(tt: float) -> void:
	if _up_box.w < 0.5:
		return
	var b := Vector4(_up_box.x + float(S.get("vx", 0.0)) * (tt - _up_t), _up_box.y + float(S.get("vz", 0.0)) * (tt - _up_t), _up_box.z, 1.0)
	RenderingServer.global_shader_parameter_set("atm_wx_box", b)
	var sm: ShaderMaterial = sky.get("mat") if sky != null else null
	if sm != null:
		sm.set_shader_parameter("uWxBox", b)
	box = b


## draw the map now, on this thread (the tests and the first frame)
func redraw_now(x: float, z: float) -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	var M: Dictionary = P["map"]
	var n := int(M["n"])
	var span := float(M["span"])
	_cx = roundf(x / (span / n)) * (span / n)
	_cz = roundf(z / (span / n)) * (span / n)
	_map_t = clock()
	_res_box = Vector4(_cx, _cz, span, 1.0)
	_res_t = _map_t
	_res = C.call("cover_map", S, _map_t, _cx, _cz, n, span)
	_res_f = _floats(_res, n)
	_upload()
	# and the eye's weather from the first frame (the sample at that point)
	live = C.call("weather_at", x, z, _map_t, S)
	_feed()


func _upload() -> void:
	var n := int((P["map"] as Dictionary)["n"])
	if _res_f.size() != n * n * 4:
		return
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RGBAF, _res_f.to_byte_array())
	img.convert(Image.FORMAT_RGBAH)
	_img = img
	_tex.update(_img)
	_up_t = _res_t
	_up_box = _res_box
	_ride(clock())
	stats["map_draws"] = int(stats["map_draws"]) + 1


## the eye's weather into the Atmos autoload (mode live) and the sky
func _feed() -> void:
	var A := get_node_or_null("/root/Atmos")
	var w := live if mode == "live" else {"rain": 0.0, "fog": 0.0, "wet": 0.0, "wind": 1.0, "snow": 0.0, "ash": 0.0, "dust": 0.0, "storm": 0.0, "cover": 0.0, "dark": 0.0}
	if A != null:
		A.set("weather_on", true)
		var W: Dictionary = A.get("W")
		W["mode"] = "live"
		W["live"] = w
	if sky != null:
		# ATMOS.wxLook's law (host/89-atmos-e-weatherhost.js): the eye's weather greys the light; live, the coverage map clouds
		# the sky where the cells are, so the eye's own weather adds no cover
		var grey := clampf(0.8 * float(w.get("rain", 0.0)) + 0.85 * float(w.get("snow", 0.0)) + 0.9 * float(w.get("ash", 0.0)) + 0.45 * float(w.get("fog", 0.0)), 0.0, 1.0)
		sky.set("weather", {"cover": 0.0, "grey": grey, "wet": float(w.get("wet", 0.0))})


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
