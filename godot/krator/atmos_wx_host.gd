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
## A FLOATING ORIGIN (xanadu_open.gd: the scene's frame re-seated every 4 km): the cells live in the world's frame, the camera
## and the map's box in the local one. `frame_offset` is the local frame's origin in the world's (x, z); the scene sets it on
## each rebase. The cells are sampled at local + offset, the box uploaded in local metres, so a rebase moves no cloud. Zero
## (every scene without a floating origin) changes nothing
var frame_offset := Vector2.ZERO
var _res_off := Vector2.ZERO     # the offset the map in flight was drawn at
var _up_off := Vector2.ZERO      # and the uploaded one's
## the cells' memos (atmos_cells.gd _cell_m): the eye's, on this thread, and the map's, on its worker (one map in flight at a time)
var _eye_memo := {}
var _map_memo := {}
var _res_ms := 0.0               # the map in flight's time on its worker
## THE EYE'S SAMPLE IS TAKEN EVERY EYE_MS, or when the eye has moved EYE_M (the open world's 160 m/s flight, 2026-12-14). A sample
## is four scans of the cells round the eye (now, and the rain 2, 8 and 20 minutes ago for the wet); beside the open world's
## script workers (the sward's, the plants') one cost 6-7 ms of the main thread, every frame. A cell's weather falls off over
## a third of its radius (850 m and more) and it drifts at the wind's 9 m/s, so the eye's rain, fog and wind move by a few
## hundredths between samples even at the 296 m/s free fly (the Atmos autoload takes each sample as it comes, as before)
const EYE_MS := 150
const EYE_M := 40.0
var _eye_ms := -1000000
var _eye_p := Vector2.INF


func setup(preset: Dictionary, input: Dictionary, wind_base: Array, p_sky: Node) -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_eye_memo = {}   # a memo holds one system's draws
	_map_memo = {}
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
	var p := cam.global_position + Vector3(frame_offset.x, 0.0, frame_offset.y)
	var now := Time.get_ticks_msec()
	if now - _eye_ms >= EYE_MS or Vector2(p.x - _eye_p.x, p.z - _eye_p.y).length() >= EYE_M or live.is_empty():
		_eye_ms = now
		_eye_p = Vector2(p.x, p.z)
		var ue := Time.get_ticks_usec()
		live = C.call("weather_at", p.x, p.z, tt, S, _eye_memo)
		stats["eye_us"] = Time.get_ticks_usec() - ue
	else:
		stats["eye_us"] = 0
	stats["map_live"] = _task >= 0
	_feed()
	_ride(tt)
	# the map: on a worker, uploaded when it is done
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			stats["map_ms"] = _res_ms   # (stats is written on this thread only)
			var u1 := Time.get_ticks_usec()
			_upload()
			stats["up_us"] = Time.get_ticks_usec() - u1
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
	_res_off = frame_offset
	_task = WorkerThreadPool.add_task(func() -> void:
		var u0 := Time.get_ticks_usec()
		_res = C.call("cover_map", S, tt, cx, cz, n, span, _map_memo)
		_res_f = _floats(_res, n)
		_res_ms = float(Time.get_ticks_usec() - u0) / 1000.0)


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
	# the box in the world's frame (as drawn) less the local frame's origin now: a rebase since the draw moves it with the frame
	var b := Vector4(_up_box.x + _up_off.x - frame_offset.x + float(S.get("vx", 0.0)) * (tt - _up_t),
		_up_box.y + _up_off.y - frame_offset.y + float(S.get("vz", 0.0)) * (tt - _up_t), _up_box.z, 1.0)
	RenderingServer.global_shader_parameter_set("atm_wx_box", b)
	var sm: ShaderMaterial = sky.get("mat") if sky != null else null
	if sm != null:
		sm.set_shader_parameter("uWxBox", b)
	box = b


## draw the map now, on this thread (the tests and the first frame); x, z in the world's frame (local + frame_offset)
func redraw_now(x: float, z: float) -> void:
	_res_off = frame_offset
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
	_res = C.call("cover_map", S, _map_t, _cx, _cz, n, span, _map_memo)
	_res_f = _floats(_res, n)
	_upload()
	# and the eye's weather from the first frame (the sample at that point)
	live = C.call("weather_at", x, z, _map_t, S, _eye_memo)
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
	_up_off = _res_off
	_ride(clock())
	stats["map_draws"] = int(stats["map_draws"]) + 1


## the Atmos autoload's own named weathers (atmos.gd weather_target): the host hands the eye's weather to them, the cells still
## shaping the clouds, and the sky takes the cover each names. "live" and "clear" are as they were (Oidong, Guari)
const NAMED_COVER := {"rain": 0.7, "storm": 0.9, "fog": 0.35, "auto": 0.0}


## the kinds the autoload has no named weather for (atmos.gd weather_target knows auto, clear, rain, storm, fog): the host
## eases the eye's weather toward the cell kind's own row of the preset (P.kinds[kind]: its snow, dust, ash, fog, wind,
## cover, dark) and hands it on as live, so snow, a dust storm and an ash fall can be asked for by name
## (krator/weather_control.gd's toggle; 2026-12-14). No scene asked for these before: none changes
const FORCED := ["snow", "dust", "ash"]
var forced := {"rain": 0.0, "fog": 0.0, "wet": 0.0, "wind": 1.0, "snow": 0.0, "ash": 0.0, "dust": 0.0, "storm": 0.0, "cover": 0.0, "dark": 0.0}


## one step of the forced weather toward its kind's row: the amounts in about two seconds, wet slowly, as weather_step
func forced_step(kind: String, dt: float) -> Dictionary:
	var K: Dictionary = (P.get("kinds", {}) as Dictionary).get(kind, {})
	var f := forced
	var k_in := minf(1.0, dt * 1.2)
	for c in ["rain", "fog", "snow", "ash", "dust", "cover", "dark"]:
		f[c] = float(f[c]) + (float(K.get(c, 0.0)) - float(f[c])) * k_in
	f["wind"] = float(f["wind"]) + (1.0 + float(K.get("wind", 0.0)) - float(f["wind"])) * minf(1.0, dt * 0.4)
	var pr := maxf(float(f["rain"]), float(f["snow"]))
	f["wet"] = clampf(float(f["wet"]) + dt * (0.12 * pr if pr > 0.15 else -0.02), 0.0, 1.0)
	f["mode"] = "live"
	return f


## the eye's weather into the Atmos autoload (mode live) and the sky
func _feed() -> void:
	var A := get_node_or_null("/root/Atmos")
	if NAMED_COVER.has(mode):
		_feed_named(A)
		return
	if mode in FORCED:
		var fw := forced_step(mode, get_process_delta_time())
		if A != null:
			A.set("weather_on", true)
			var WA: Dictionary = A.get("W")
			WA["mode"] = "live"
			WA["live"] = fw
		if sky != null:
			var grey_f := clampf(0.85 * float(fw["snow"]) + 0.9 * float(fw["ash"]) + 0.45 * float(fw["fog"]) + 0.3 * float(fw["dust"]), 0.0, 1.0)
			sky.set("weather", {"cover": float(fw["cover"]), "grey": grey_f, "wet": float(fw["wet"])})
		return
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


## a named weather: the autoload steps toward it (its rain, fog, wet and wind eased in), the sky greys by the same law as live
func _feed_named(A: Node) -> void:
	var W: Dictionary = {}
	if A != null:
		A.set("weather_on", true)
		W = A.get("W")
		W["mode"] = mode
	if sky != null:
		var grey := clampf(0.8 * float(W.get("rain", 0.0)) + 0.45 * float(W.get("fog", 0.0)), 0.0, 1.0)
		sky.set("weather", {"cover": float(NAMED_COVER[mode]), "grey": grey, "wet": float(W.get("wet", 0.0))})


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
