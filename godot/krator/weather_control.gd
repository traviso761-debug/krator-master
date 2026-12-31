## THE WEATHER TOGGLE (the owner, 2026-12-14: "implement weather toggle / full volumetric weather in greater xanadu" and "we
## should have weather toggle for all testbed biomes"). One switch a scene adds, opt-in: a scene that does not make one draws
## what it drew before, and one that makes one starts in the mode it asks for ("off" in the biome testbed, so its shots and
## tests are unchanged until someone turns the weather on).
##
##   var wc := KratorWeatherControl.make({sky, cam, env, ui_parent, ground_fn, wx (an AtmosWxHost the scene already runs, or
##             null: one is made from data/atmos/wxcells.json), climate (or biome + station + note: read here), seed, mode})
##   add_child(wc)                    # then wc.handle_input(ev) from the scene's _unhandled_input, and wc.rebind(...) when the
##                                    # scene moves to another biome or station
##
## THE MODES. off (no weather: the scene as it was), live (the weather cells of the place's climate, moving over it: rain
## shafts on the horizon, a storm's lightning, clear between), clear (the cells shape the clouds, the eye held clear), and the
## named kinds rain, storm, fog, snow, dust, ash (the Atmos autoload's rain, storm and fog; krator/atmos_wx_host.gd FORCED's
## snow, dust and ash). N steps through the modes THE CLIMATE ALLOWS (a kind whose weight in the cells' weights() is at least
## MIN_WEIGHT: no snow in a tropical lowland, no dust in a rainforest, no ash away from a volcano); Shift+N steps through every
## mode, the climate notwithstanding (a test, a look). A drop-down on the host's canvas does the same.
##
## THE CLIMATE OF A PLACE (climate_for): the station's own Koppen codes and air pressure where its summary gives them (the
## testbed's manifest, the scale model's numbers: "1.58 atm, Af"), else kits/crops' axes for the biome (ATMOS.wxAxesFromCrops,
## exported to wxcells.json), else the biome note's codes, else a temperate default; the flags from the words (a volcano's ash,
## an ice cap's frozen ground, a desert's dryness). The weights follow from the axes by atmos_cells.gd weights(), the page's.
##
## WHAT IS DRAWN: krator/weather_volumes.gd (rain with splashes and a roof-and-canopy heightfield, snow, dust and ash motes, a
## volumetric veil, the cells' rain shafts, bolts and thunder). The sky greys and clouds by the host's law; this adds the eye's
## fog to the sky's distance fog, the dust's or the ash's browning (sky.storm_murk, only when nothing else holds it) and the
## wet to the weathering stack (k_weather.y). Off puts every one of them back as it found them.
class_name KratorWeatherControl
extends Node

const WxHost := preload("res://krator/atmos_wx_host.gd")
const Volumes := preload("res://krator/weather_volumes.gd")
const WXCELLS := "res://data/atmos/wxcells.json"
const KINDS := ["rain", "storm", "fog", "snow", "dust", "ash"]
const ALL_MODES := ["off", "live", "clear", "rain", "storm", "fog", "snow", "dust", "ash"]
const LABELS := {"off": "Off", "live": "Live (the climate's own)", "clear": "Clear", "rain": "Rain", "storm": "Thunderstorm",
	"fog": "Fog", "snow": "Snow", "dust": "Dust storm", "ash": "Ash fall", "auto": "By the hour"}
const MIN_WEIGHT := 0.01
const KEY := KEY_N
## testbed biomes kits/crops names otherwise (the same country under another key)
const ALIASES := {"bowl-sedesert": "sedesert", "northern-hyperjungle": "hyperjungle", "savage-hyperjungle": "hyperjungle",
	"savannah-rim": "abyssal-savannah", "outland-gate": "outlands", "slabfields": "midbasin"}

var sky: Node = null
var cam: Camera3D = null
var env: Environment = null
var ui_parent: Node = null        # a CanvasLayer (the host's): the toast, and the drop-down unless ui_row is given
var ui_row: Container = null       # a container in the host's own panel for the drop-down (the biome testbed's left column)
var ground_fn: Callable
var frame_offset_fn: Callable      # () -> Vector2: the scene's floating origin in the world's frame (xanadu_open), else zero
var wx: Node = null
var own_wx := false
var volumes: Volumes = null
var mode := "off"
var modes: Array = ["off"]
var climate: Dictionary = {}       # {axes, climate, source, koppen}
var weights: Dictionary = {}
var enable_volumetric := true      # turn the scene's volumetric fog on while there is weather (and back off after)
var write_wet := true              # the wet into k_weather.y (false where krator/kair.gd already writes it: xanadu_open)
var allow_off := true              # a scene whose cells run anyway (xanadu_open) lists clear first and no off
var legacy_fx: Node = null         # krator/weather_fx.gd a scene ran before: hidden while this draws
var seed_v := 1
## the climate under the eye, for a world wider than one climate (xanadu_open: xanadu/xa_weather_climate.gd): () -> a climate
## record ({} where there is none). Followed every CLIMATE_EVERY s once the toggle has been used (or follow_climate is set),
## the cells' system made anew when the warmth or the aridity moves by CLIMATE_STEP or a flag changes. Not before: a scene's
## start and its shots keep the system they always had
var climate_fn: Callable
var follow_climate := false
const CLIMATE_EVERY := 3.0
const CLIMATE_STEP := 0.15
var _clim_t := 0.0
var wind_base: Array = [0.8, 0.35]

var _doc: Dictionary = {}
var _saved := {}                   # what off restores: the env's volumetric fog, the sky's weather and murk, the wet
var _owns_murk := false
var _shadow_dimmed := false
var _ui_box: Control = null
var _ui_pick: OptionButton = null
var _ui_toast: Label = null
var _toast_t := 0.0


static func make(o: Dictionary) -> KratorWeatherControl:
	var c := KratorWeatherControl.new()
	c.name = "WeatherControl"
	c.sky = o.get("sky")
	c.cam = o.get("cam")
	c.env = o.get("env", c.sky.get("env") if c.sky != null else null)
	c.ui_parent = o.get("ui_parent")
	c.ui_row = o.get("ui_row")
	if o.get("ground_fn") is Callable:
		c.ground_fn = o["ground_fn"]
	if o.get("frame_offset_fn") is Callable:
		c.frame_offset_fn = o["frame_offset_fn"]
	c.wx = o.get("wx")
	c.legacy_fx = o.get("legacy_fx")
	c.enable_volumetric = bool(o.get("enable_volumetric", true))
	c.write_wet = bool(o.get("write_wet", true))
	c.allow_off = bool(o.get("allow_off", c.wx == null))
	c.seed_v = int(o.get("seed", 1))
	if o.get("climate_fn") is Callable:
		c.climate_fn = o["climate_fn"]
	c.follow_climate = bool(o.get("follow_climate", false))
	c.mode = str(o.get("mode", "off" if c.allow_off else "clear"))
	if o.get("climate") is Dictionary and not (o["climate"] as Dictionary).is_empty():
		c.climate = o["climate"]
	else:
		c.climate = climate_for(str(o.get("biome", "")), o.get("station", {}), str(o.get("note", "")), c._load_doc())
	return c


func _load_doc() -> Dictionary:
	if _doc.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(WXCELLS)) if FileAccess.file_exists(WXCELLS) else null
		_doc = d if d is Dictionary else {}
		if _doc.has("wind_base"):
			wind_base = _doc["wind_base"]
	return _doc


# ---- the climate ---------------------------------------------------------------------------------------------------------

const KOPPEN_RE := "\\b(A[fmws]|B[WS][hk]|C[sfw][abc]|D[sfw][abcd]|E[TF])\\b"


## the axes one Koppen code stands for, on the crops kit's scales (warmth 0 polar .. 1 hot over WARMTH's six bands, aridity
## 0 wet .. 1 arid over ARID's five): A tropic, B by its h or k, C and D by the summer letter, E polar; f wet all year, s a dry
## summer, w a dry winter; BW desert, BS steppe
static func koppen_axes(code: String) -> Dictionary:
	var a := code.substr(0, 1)
	var b := code.substr(1, 1)
	var c := code.substr(2, 1)
	var w := 0.5
	var ar := 0.4
	match a:
		"A":
			w = 0.8
			ar = {"f": 0.1, "m": 0.2, "w": 0.5, "s": 0.5}.get(b, 0.3)
		"B":
			w = 0.9 if c == "h" else 0.45
			ar = 0.95 if b == "W" else 0.75
		"C":
			w = {"a": 0.6, "b": 0.45, "c": 0.3}.get(c, 0.5)
			ar = {"f": 0.3, "s": 0.55, "w": 0.45}.get(b, 0.4)
		"D":
			w = {"a": 0.4, "b": 0.3, "c": 0.15, "d": 0.05}.get(c, 0.25)
			ar = {"f": 0.35, "s": 0.55, "w": 0.45}.get(b, 0.4)
		"E":
			w = 0.0 if b == "F" else 0.05
			ar = 0.7 if b == "F" else 0.6
	return {"warmth": w, "aridity": ar}


static func _codes(text: String) -> Array:
	var re := RegEx.new()
	re.compile(KOPPEN_RE)
	var out := []
	for m in re.search_all(text):
		if not out.has(m.get_string(1)):
			out.append(m.get_string(1))
	return out


static func _atm(text: String) -> float:
	var re := RegEx.new()
	re.compile("(\\d\\.\\d+)\\s*(?:to\\s*\\d\\.\\d+\\s*)?atm")
	var m := re.search(text)
	return float(m.get_string(1)) if m != null else -1.0


static func _has(text: String, pattern: String) -> bool:
	var re := RegEx.new()
	re.compile("(?i)" + pattern)
	return re.search(text) != null


## the climate of a biome and station: {axes, climate (flags), source, koppen}. `doc` is wxcells.json (its biomes' axes)
static func climate_for(biome_id: String, station: Variant, note: String, doc: Dictionary) -> Dictionary:
	var st: Dictionary = station if station is Dictionary else {}
	var st_text := str(st.get("name", "")) + " " + str(st.get("summary", ""))
	var all_text := st_text + " " + note
	var crops: Dictionary = doc.get("biomes", {}) if doc.get("biomes") is Dictionary else {}
	var key := str(ALIASES.get(biome_id, biome_id))
	var axes := {}
	var src := ""
	var codes := _codes(st_text)
	if not codes.is_empty():
		src = "station Koppen " + "/".join(codes)
	elif crops.has(key):
		axes = (crops[key] as Dictionary).duplicate()
		src = "kits/crops " + key
	else:
		codes = _codes(note)
		if not codes.is_empty():
			src = "biome Koppen " + "/".join(codes)
	if axes.is_empty() and not codes.is_empty():
		var w := 0.0
		var a := 0.0
		for c in codes:
			var k := koppen_axes(c)
			w += float(k["warmth"])
			a += float(k["aridity"])
		axes = {"warmth": w / codes.size(), "aridity": a / codes.size(), "pressure": 1.0}
		var p := _atm(st_text)
		if p < 0.0:
			p = _atm(note)
		if p < 0.0 and crops.has(key):
			p = float((crops[key] as Dictionary).get("pressure", 1.0))
		if p > 0.0:
			axes["pressure"] = 0.6 if p < 0.9 else (1.6 if p >= 1.5 else 1.0)
	if axes.is_empty():
		# no numbers at all: the words
		var cold := _has(all_text, "glacier|ice ?cap|ice sheet|tundra|permafrost|snowfield|frozen")
		var dry := _has(all_text, "desert|dune|playa|salt flat|hyper-?arid|badland")
		var wet := _has(all_text, "jungle|rainforest|swamp|bayou|mangrove|monsoon|cloud ?forest")
		axes = {"warmth": 0.1 if cold else (0.75 if wet or dry else 0.45), "aridity": 0.9 if dry else (0.15 if wet else 0.45), "pressure": 1.0}
		src = "the biome's words (no Koppen code, no crops record)"
	var flags := {}
	if _has(all_text, "volcan|\\blava|tephra|scoria|eruption|ash ?fall|ash-fall|pyroclast"):
		flags["ash"] = true
	if codes.has("EF") or _has(all_text, "ice ?cap|ice sheet"):
		flags["frozen"] = true
	elif codes.has("ET") or float(axes.get("warmth", 0.5)) < 0.12:
		flags["cold"] = true
	var dry_codes := false
	for c2 in codes:
		if str(c2).begins_with("BW"):
			dry_codes = true
	if dry_codes:
		flags["dry"] = true
	return {"axes": axes, "climate": flags, "source": src, "koppen": codes, "biome": biome_id}


## the modes a climate allows, in the toggle's order
static func modes_for(w: Dictionary, with_off: bool, with_live: bool) -> Array:
	var out: Array = ["off"] if with_off else []
	if with_live:
		out.append("live")
	out.append("clear")
	for k in KINDS:
		if float(w.get(k, 0.0)) >= MIN_WEIGHT:
			out.append(k)
	return out


# ---- the switch ----------------------------------------------------------------------------------------------------------

## the aurora on the shared sky (krator/sky.gd aurora; KFxSwitch "aurora") where the climate is cold or frozen (ET, EF, an
## ice cap, warmth under 0.12); the sky shows it at night only
func _aurora_sync() -> void:
	if sky == null or not ("aurora" in sky):
		return
	var fl: Dictionary = climate.get("climate", {}) if climate is Dictionary else {}
	sky.set("aurora", KFxSwitch.on("aurora") and (bool(fl.get("cold", false)) or bool(fl.get("frozen", false))))

func _ready() -> void:
	process_priority = 10   # after the cells' host has fed the eye's weather this frame
	_load_doc()
	volumes = Volumes.new()
	volumes.name = "WeatherVolumes"
	volumes.cam = cam
	volumes.env = env
	if ground_fn.is_valid():
		volumes.ground_fn = ground_fn
	if sky != null and sky.get("preset") is Dictionary:
		var cl: Dictionary = (sky.get("preset") as Dictionary).get("clouds", {})
		volumes.cloud_base = clampf(float(cl.get("height", 1600.0)), 400.0, 4000.0)
	add_child(volumes)
	_aurora_sync()
	if legacy_fx != null:
		legacy_fx.set_process(false)
		(legacy_fx as Node3D).visible = false
		var A := get_node_or_null("/root/Atmos")
		if A != null and legacy_fx.has_method("_on_strike") and A.is_connected("strike", Callable(legacy_fx, "_on_strike")):
			A.disconnect("strike", Callable(legacy_fx, "_on_strike"))
	_refresh_weights()
	_build_ui()
	var m0 := mode
	mode = "" if m0 != "off" else "off"
	if m0 == "off":
		volumes.set_process(false)
		volumes.visible = false
	set_mode(m0)


func _refresh_weights() -> void:
	var C := _cells()
	if C != null:
		weights = C.call("weights", climate.get("climate", {}), climate.get("axes", {}))
	modes = modes_for(weights, allow_off, (wx != null or not _load_doc().is_empty()))


func _cells() -> RefCounted:
	if wx != null and wx.get("C") != null:
		return wx.get("C")
	var d := _load_doc()
	if d.has("preset"):
		return load("res://krator/atmos_cells.gd").new(d["preset"], wind_base)
	return null


func _offset() -> Vector2:
	return frame_offset_fn.call() if frame_offset_fn.is_valid() else Vector2.ZERO


## the cells' host this control runs (none was given): the climate's system, the map drawn round the eye at once
func _ensure_wx() -> bool:
	if wx != null:
		return true
	var d := _load_doc()
	if not d.has("preset"):
		return false
	wx = WxHost.new()
	wx.name = "WeatherCells"
	own_wx = true
	add_child(wx)
	move_child(wx, 0)
	wx.call("setup", d["preset"], {"seed": seed_v, "climate": climate.get("climate", {}), "axes": climate.get("axes", {})}, wind_base, sky)
	var o := _offset()
	var p := cam.global_position if cam != null else Vector3.ZERO
	wx.set("frame_offset", o)
	wx.call("redraw_now", p.x + o.x, p.z + o.y)
	volumes.wx = wx
	return true


func _drop_wx() -> void:
	if own_wx and wx != null:
		wx.queue_free()
		remove_child(wx)
	if own_wx:
		wx = null
		own_wx = false
	volumes.wx = wx
	RenderingServer.global_shader_parameter_set("atm_wx_box", Vector4(0, 0, 1, 0))
	var sm: ShaderMaterial = sky.get("mat") if sky != null else null
	if sm != null:
		sm.set_shader_parameter("uWxBox", Vector4(0, 0, 1, 0))


func set_mode(m: String) -> void:
	if not ALL_MODES.has(m) and m != "auto":
		push_warning("KratorWeatherControl: no weather mode '%s'" % m)
		return
	if m == "off" and not allow_off:
		m = "clear"
	if m == mode:
		return
	var was_off := mode == "off" or mode == ""
	mode = m
	var A := get_node_or_null("/root/Atmos")
	if m == "off":
		_drop_wx()
		if A != null:
			A.set("weather_on", false)
			A.set("W", A.call("weather_state", "auto"))
			A.set("rain", 0.0)
			A.set("fog", 0.0)
			A.set("flash", 0.0)
			A.set("wind_scale", 1.0)
		_restore()
		volumes.set_process(false)
		volumes.visible = false
	else:
		if was_off:
			_save()
		if _ensure_wx():
			if own_wx and wx.get("C") != null and weights.is_empty():
				_refresh_weights()
			wx.set("mode", m)
			if m in WxHost.FORCED:
				# start the forced weather from what the eye has now, so the change eases in
				var f: Dictionary = wx.get("forced")
				var W: Dictionary = A.get("W") if A != null else {}
				var L: Variant = W.get("live")
				var cur: Dictionary = L if L is Dictionary else W
				for k in f.keys():
					if cur.has(k) and k != "mode":
						f[k] = cur[k]
		elif A != null:
			A.call("set_weather", m if m in ["rain", "storm", "fog", "clear", "auto"] else "clear")
		volumes.wx = wx
		volumes.set_process(true)
		volumes.visible = true
		_volumetric_sync()
	_sync_ui()
	_toast()


func cycle(step: int, every_kind := false) -> String:
	follow_climate = true
	var list: Array = ALL_MODES.duplicate() if every_kind else modes
	if not allow_off:
		list.erase("off")
	var i := list.find(mode)
	var n := list.size()
	set_mode(list[(i + step + n) % n] if i >= 0 else list[0])
	return mode


## N (next), Shift+N (every kind, the climate notwithstanding). True when the event was the toggle's
func handle_input(ev: InputEvent) -> bool:
	if ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo and (ev as InputEventKey).keycode == KEY:
		cycle(1, (ev as InputEventKey).shift_pressed)
		return true
	return false


## the scene moved to another biome or station: its climate, the cells' system anew (the mode kept)
func rebind(biome_id: String, station: Variant, note: String, p_seed := -1) -> void:
	if p_seed >= 0:
		seed_v = p_seed
	apply_climate(climate_for(biome_id, station, note, _load_doc()))


## a new climate: the weights, the modes, and the cells' system made anew (a host the scene runs is set up again in place)
func apply_climate(c: Dictionary) -> void:
	climate = c
	_aurora_sync()
	var keep := mode
	var was_own := own_wx
	if own_wx:
		_drop_wx()
	elif wx != null and _load_doc().has("preset"):
		wx.call("setup", _doc["preset"], {"seed": seed_v, "climate": climate.get("climate", {}), "axes": climate.get("axes", {})}, wind_base, sky)
		var o := _offset()
		var p := cam.global_position if cam != null else Vector3.ZERO
		wx.call("redraw_now", p.x + o.x, p.z + o.y)
	weights = {}
	_refresh_weights()
	if keep != "off" and (was_own or wx == null):
		mode = "off_rebind"     # not off: what off restores stays saved
		set_mode(keep)
	_sync_ui()
	if keep != "off":
		_toast()


static func climate_moved(a: Dictionary, b: Dictionary) -> bool:
	var xa: Dictionary = a.get("axes", {})
	var xb: Dictionary = b.get("axes", {})
	if absf(float(xa.get("warmth", 0.5)) - float(xb.get("warmth", 0.5))) >= CLIMATE_STEP:
		return true
	if absf(float(xa.get("aridity", 0.4)) - float(xb.get("aridity", 0.4))) >= CLIMATE_STEP:
		return true
	if float(xa.get("pressure", 1.0)) != float(xb.get("pressure", 1.0)):
		return true
	return (a.get("climate", {}) as Dictionary).hash() != (b.get("climate", {}) as Dictionary).hash()


# ---- what off puts back ---------------------------------------------------------------------------------------------------

func _save() -> void:
	_saved = {"vf": env.volumetric_fog_enabled if env != null else false,
		"vf_density": env.volumetric_fog_density if env != null else 0.0,
		"vf_length": env.volumetric_fog_length if env != null else 64.0,
		"sky_weather": (sky.get("weather") as Dictionary).duplicate() if sky != null and sky.get("weather") is Dictionary else {},
		"wet": KratorWeather._last_k_weather.y, "k": KratorWeather._last_k_weather.x,
		"shadow": _sun().shadow_opacity if _sun() != null else 1.0,
		"sun_vf": _sun().light_volumetric_fog_energy if _sun() != null else 1.0}
	_owns_murk = sky != null and float(sky.get("storm_murk")) <= 0.0001


func _restore() -> void:
	if _saved.is_empty():
		return
	if env != null:
		env.volumetric_fog_enabled = bool(_saved["vf"])
		env.volumetric_fog_density = float(_saved["vf_density"])
		env.volumetric_fog_length = float(_saved["vf_length"])
	if sky != null:
		sky.set("weather", _saved["sky_weather"])
		if _owns_murk:
			sky.set("storm_murk", 0.0)
			sky.set("storm_sun_dim", 1.0)
			sky.set("storm_sky_lit", 1.0)
		if sky.has_method("_update"):
			sky.call("_update")
	if write_wet and float(_saved["k"]) >= 0.0:
		KratorWeather.set_wet(float(_saved["k"]), float(_saved["wet"]))
	if _sun() != null and _shadow_dimmed:
		_sun().shadow_opacity = float(_saved["shadow"])
		_sun().light_volumetric_fog_energy = float(_saved["sun_vf"])
	_shadow_dimmed = false
	_owns_murk = false
	_saved = {}


## volumetric fog while a weather is in the air (not for clear: a scene's clear look stays its own), put back otherwise
func _volumetric_sync() -> void:
	if env == null or not enable_volumetric or _saved.is_empty():
		return
	if mode == "clear":
		if env.volumetric_fog_enabled != bool(_saved["vf"]):
			env.volumetric_fog_enabled = bool(_saved["vf"])
			env.volumetric_fog_density = float(_saved["vf_density"])
			env.volumetric_fog_length = float(_saved["vf_length"])
		return
	if env.volumetric_fog_enabled:
		return
	if RenderingServer.get_current_rendering_method() != "forward_plus":
		return
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0          # only the veil adds fog: the scene's own look stays as it was
	env.volumetric_fog_length = 160.0
	env.volumetric_fog_emission = Color.BLACK
	env.volumetric_fog_emission_energy = 0.0


func _sun() -> DirectionalLight3D:
	return sky.get("sun") as DirectionalLight3D if sky != null else null


# ---- each frame -----------------------------------------------------------------------------------------------------------

func _process(dt: float) -> void:
	if own_wx and wx != null:
		wx.set("frame_offset", _offset())
	_ui_tick(dt)
	if mode == "off" or volumes == null:
		return
	if follow_climate and climate_fn.is_valid():
		_clim_t += dt
		if _clim_t >= CLIMATE_EVERY:
			_clim_t = 0.0
			var c: Dictionary = climate_fn.call()
			if not c.is_empty() and climate_moved(c, climate):
				apply_climate(c)
	var a := volumes.amounts()
	if sky != null and sky.get("weather") is Dictionary:
		var sw: Dictionary = sky.get("weather")
		sw["fog"] = 0.6 * float(a["fog"]) + 0.25 * float(a["snow"]) + 0.15 * float(a["rain"])
		if _owns_murk:
			var dust: float = a["dust"]
			var ash: float = a["ash"]
			var murk := clampf(0.55 * dust + 0.45 * ash, 0.0, 1.0)
			sky.set("storm_murk", murk)
			if murk > 0.0001:
				sky.set("storm_colour", Color(0.54, 0.39, 0.22).lerp(Color(0.3, 0.29, 0.28), ash / maxf(1e-4, ash + dust)))
				sky.set("storm_sun_dim", 1.0 - 0.6 * murk)
				sky.set("storm_sky_lit", 1.0 - 0.3 * murk)
	# an overcast sun casts soft, faint shadows: their opacity falls with the sky's grey (put back by off)
	if _sun() != null and not _saved.is_empty() and sky.get("weather") is Dictionary:
		var grey := float((sky.get("weather") as Dictionary).get("grey", 0.0))
		if grey > 0.001 or _shadow_dimmed:   # untouched in clear air (a look that moves the shadows keeps them)
			_sun().shadow_opacity = float(_saved["shadow"]) * (1.0 - 0.65 * clampf(grey, 0.0, 1.0))
			# and lights the veil less: a fog bank under an overcast is grey, not sunlit sand (the fog shot, 2026-12-14)
			if not write_wet:
				pass   # xanadu_open: krator/kair.gd sets the sun's share of the volumetric fog by the hour; left to it
			else:
				_sun().light_volumetric_fog_energy = float(_saved["sun_vf"]) * (1.0 - 0.75 * clampf(grey, 0.0, 1.0))
			_shadow_dimmed = grey > 0.001
	if write_wet and not _saved.is_empty() and float(_saved["k"]) >= 0.0:
		KratorWeather.set_wet(float(_saved["k"]), maxf(float(_saved["wet"]), float(a["wet"])))


## the state, for the HUD, the metrics and the tests
func status() -> Dictionary:
	var a := volumes.amounts() if volumes != null else {}
	return {"mode": mode, "modes": modes, "climate": climate, "weights": weights, "amounts": a,
		"stats": volumes.stats if volumes != null else {}, "own_cells": own_wx, "volumetric": env.volumetric_fog_enabled if env != null else false}


func describe() -> String:
	var parts := []
	for k in KINDS:
		var v := float(weights.get(k, 0.0))
		if v >= MIN_WEIGHT:
			parts.append("%s %d%%" % [k, roundi(v * 100.0)])
	return "%s; climate: %s%s" % [str(LABELS.get(mode, mode)), str(climate.get("source", "?")), (" (" + ", ".join(parts) + ")") if not parts.is_empty() else ""]


# ---- the drop-down and the toast -----------------------------------------------------------------------------------------

func _build_ui() -> void:
	if ui_parent == null:
		return
	_ui_box = HBoxContainer.new()
	_ui_box.name = "WeatherToggle"
	_ui_box.mouse_filter = Control.MOUSE_FILTER_PASS
	if ui_row == null:
		_ui_box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
		_ui_box.position = Vector2(-300, 186)
		_ui_box.size = Vector2(290, 30)
	var lb := Label.new()
	lb.text = "Weather (N)"
	lb.add_theme_color_override("font_outline_color", Color.BLACK)
	lb.add_theme_constant_override("outline_size", 4)
	_ui_box.add_child(lb)
	_ui_pick = OptionButton.new()
	_ui_pick.custom_minimum_size = Vector2(190, 0)
	_ui_pick.focus_mode = Control.FOCUS_NONE
	_ui_pick.item_selected.connect(func(i: int) -> void:
		follow_climate = true
		set_mode(str(_ui_pick.get_item_metadata(i))))
	_ui_box.add_child(_ui_pick)
	_ui_toast = Label.new()
	_ui_toast.name = "WeatherToast"
	_ui_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_ui_toast.position = Vector2(-320, 96)
	_ui_toast.size = Vector2(640, 26)
	_ui_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ui_toast.add_theme_color_override("font_outline_color", Color.BLACK)
	_ui_toast.add_theme_constant_override("outline_size", 5)
	_ui_toast.visible = false
	var holder := Control.new()
	holder.name = "WeatherUI"
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ui_row != null:
		ui_row.add_child(_ui_box)
	else:
		holder.add_child(_ui_box)
	holder.add_child(_ui_toast)
	ui_parent.add_child(holder)
	_sync_ui()


func _sync_ui() -> void:
	if _ui_pick == null:
		return
	_ui_pick.clear()
	var list: Array = modes.duplicate()
	if not list.has(mode) and mode != "":
		list.append(mode)
	for i in list.size():
		var m: String = list[i]
		_ui_pick.add_item(str(LABELS.get(m, m)) + ("" if modes.has(m) else "  (out of climate)"))
		_ui_pick.set_item_metadata(i, m)
		if m == mode:
			_ui_pick.select(i)


func _toast() -> void:
	if _ui_toast == null:
		return
	_ui_toast.text = "Weather: " + describe()
	_ui_toast.visible = true
	_toast_t = 4.0


func _ui_tick(dt: float) -> void:
	if _ui_box == null:
		return
	if ui_row == null:
		var chrome: Variant = ui_parent.get("chrome_visible")
		_ui_box.visible = chrome == null or bool(chrome)
	if _toast_t > 0.0:
		_toast_t -= dt
		if _toast_t <= 0.0:
			_ui_toast.visible = false
