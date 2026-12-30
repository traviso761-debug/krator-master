extends "res://sanctum.gd"
## THE HOUSE OF THE NINTH SPOKE: the Black Ninth's monastery in the Dry Hollow, temple, monastery and dojo under one nine-storey tower
## (black_ninth/PLAN.md says what it is and why). It is built on the Sanctum's machinery: this script is sanctum.gd with another plan, other builders,
## another table of stuffs, and what this house has that the Sanctum has not:
##   the clock     one hour for the whole house, and it goes on (72 minutes a day): one comes at dusk and is at the top at dawn. A lamp that a zone
##                 gives a time of day (bn_zone.gd: `lit`) follows the sun; `pass_time` sleeps some hours away
##   the traps     `haul`: something has hold of the visitor and takes them along a line; nobody is hurt (PLAN.md, section 2, law 6)
##   the manners   `cord`: the eight threads one came in with, and which storeys have been paid
##
##   godot --path godot res://black_ninth.tscn -- [--zones=temple,kora] [--no-gi] [--hour=17.7] [--day=231]
##   [E] use, look at, read, take   [Alt] what can be used   [Ctrl] what holds things and what can be taken   [I] the bag

const BnPlan := preload("res://black_ninth/bn_plan.gd")
const BnMats := preload("res://black_ninth/bn_mats.gd")
const Grade := preload("res://black_ninth/bn_grade.gd")
const Land := preload("res://black_ninth/bn_land.gd")
const Things := preload("res://sanctum/sn_things.gd")
const DIR := "res://black_ninth/"
const ORDER_9 := ["gorge", "court", "temple", "kora", "mouth", "under", "deep", "quarters", "dojo", "course", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "shell"]

var haul_now := {}                     # what has hold of the visitor: {path, t, secs, L, then, look}
var dark := 0.0                        # the eyes shut, 0..1 (a sleep, a fall)
var _dark_to := 0.0
var _sleep := {}                       # {hours, t, done, then}
var _lit_t := 0.0
var _lit_h := -1.0
var by_sun: Array = []                 # [ShaderMaterial, uniform, by day, by night]: papers and panes that follow the hour
const Bounce := preload("res://black_ninth/bn_bounce.gd")
var _bounce: RefCounted = null         # which of the boxes of bounced light are lit


func _init() -> void:
	its_plan = BnPlan
	Kit.coarse_from = 1500 if KFxSwitch.on("bn_coarse") else 0      # (carved figures by the dozen: coarser ones for far off)
	Light.clear_of = 0.45 if KFxSwitch.on("bn_burnt") else 0.0      # (what a lamp stands in is not baked: it was burnt white, and every polished floor showed it)
	Light.strongest = KFxSwitch.on("bn_burnt")      # (... and no wick shines for thirty others)
	its_builders = {}
	for id: String in ORDER_9:
		if ResourceLoader.exists(DIR + "bn_z_%s.gd" % id):
			its_builders[id] = DIR + "bn_z_%s.gd" % id
	its_order = ORDER_9
	# (nineteen zones; layer 17 is what stands about on floors (sn_kit.gd), 19 the people, and there are twenty. The white room and the tower's outside would have been on those two)
	its_layer = {"s8": 1 + ORDER_9.find("gorge"), "shell": 1 + ORDER_9.find("deep")}
	its_zone = load(DIR + "bn_zone.gd")
	its_touch = load(DIR + "bn_touch.gd")
	if ResourceLoader.exists(DIR + "bn_audio.gd"):
		its_audio = load(DIR + "bn_audio.gd")
	its_map = null               # (no plans of its storeys are drawn yet: sanctum/tools/floor_maps.py)
	its_name = "black_ninth"
	its_caption = "THE HOUSE OF THE NINTH SPOKE · the Dry Hollow"
	its_pressure = 1.085               # 3,110 m, in Krator's thicker air
	sim_day = float(BnPlan.DAY)
	sim_hour = BnPlan.HOUR
	var after := After.new()
	after.name = "AfterSky"
	after.act = _after_sky
	add_child(after)


## (something whose turn comes after everybody else's)
class After extends Node:
	var act: Callable
	func _init() -> void:
		process_priority = 100
	func _process(_dt: float) -> void:
		act.call()


func _exit_tree() -> void:
	super._exit_tree()
	KCharFigure.mips = false      # (what comes after this house has people of its own, and many more of them)
	KCharFigure.coat = 1.0
	Kit.coarse_from = 0
	Light.clear_of = 0.0
	Light.strongest = false
	Things.data = Things.OURS
	Things.foliage = "l."


## the Sanctum's air with this house's own grade over it: the one it brings turns every red to gold
func _setup_environment() -> void:
	super._setup_environment()
	var env: Environment = sky.env
	env.adjustment_saturation = 1.05
	if KFxSwitch.on("sn_grade"):
		env.adjustment_color_correction = Grade.lut()


## (the stones a room names are read before it is built, by the engine's threads: which they are is read off its builder)
func _build_zones() -> void:
	var rx := RegEx.create_from_string("\"((?:n|c|f)\\.[a-z0-9.]+)\"")
	var want := {}
	var from: Array = [DIR + "bn_orn.gd", DIR + "bn_props.gd", DIR + "bn_masks.gd"]
	for id: String in its_order:
		if its_builders.has(id) and _want(id):
			from.append((_opt["try"] as Dictionary).get(id, its_builders[id]))
	var also := RegEx.create_from_string("preload\\(\"(res://black_ninth/bn_[a-z0-9_]+\\.gd)\"\\)")      # (and whatever of the house's that builder takes from)
	for f: String in from.duplicate():
		for m: RegExMatch in also.search_all(FileAccess.get_file_as_string(f)):
			if not from.has(m.get_string(1)) and not m.get_string(1).ends_with("bn_mats.gd"):
				from.append(m.get_string(1))
	for f: String in from:
		for m: RegExMatch in rx.search_all(FileAccess.get_file_as_string(f)):
			want[m.get_string(1)] = true
	BnMats.wanted = want.keys()
	super._build_zones()
	if "--heavy" in OS.get_cmdline_user_args():
		_heavy()


## (--heavy: what each zone is made of, by triangles, the most of them first: "part x how many = thousands")
func _heavy() -> void:
	for id: String in zones:
		var l: Array = []
		for c: Node in (zones[id] as Node).get_children():
			var m: Mesh = null
			var n := 1
			if c is MultiMeshInstance3D and (c as MultiMeshInstance3D).multimesh != null:
				m = (c as MultiMeshInstance3D).multimesh.mesh
				n = (c as MultiMeshInstance3D).multimesh.instance_count
			elif c is MeshInstance3D:
				m = (c as MeshInstance3D).mesh
			if not m is ArrayMesh:
				continue
			var t := 0
			for j in m.get_surface_count():
				var a: int = (m as ArrayMesh).surface_get_array_index_len(j)
				t += (a if a > 0 else (m as ArrayMesh).surface_get_array_len(j)) / 3
			l.append([t * n, "%s %d x %d" % [c.name, t, n]])
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		print("HEAVY %s" % id)
		for q: Array in l.slice(0, 26):
			print("   %7.1fk  %s" % [float(q[0]) / 1000.0, q[1]])


# ------------------------------------------------------------------ the clock
func _hour_for(_sp: Dictionary) -> float:
	return sim_hour


## how much of the day is in the sky: 1 in the sun, 0 at night, between them at dusk and at dawn
func day_k(h := -1.0) -> float:
	var t := sim_hour if h < 0.0 else h
	return smoothstep(4.9, 6.9, t) * (1.0 - smoothstep(17.6, 19.4, t))


## full daylight only (0 at dusk 17.4+ and dawn <=6.65 so dusk views stay unchanged while midday lamps go out)
func bright_day_k(h := -1.0) -> float:
	var t := sim_hour if h < 0.0 else h
	return smoothstep(6.65, 7.12, t) * (1.0 - smoothstep(16.5, 17.4, t))


## the half hour when the sun looks into the crystal at the top, through the one low place the rim has in the east (bn_land.gd)
func dawn_k(h := -1.0) -> float:
	var t := sim_hour if h < 0.0 else h
	return smoothstep(6.24, 6.40, t) * (1.0 - smoothstep(6.80, 7.02, t))


func _tick_clock(dt: float) -> void:
	_lit_t -= dt
	if _lit_t > 0.0 and absf(sim_hour - _lit_h) < 0.02:
		return
	_lit_t = 0.25
	_lit_h = sim_hour
	var d := day_k()
	var a := dawn_k()
	var eclipse: float = float((sky.get("state") as Dictionary).get("eclipse", 0.0)) if sky != null and sky.get("state") is Dictionary else 0.0
	var bd := bright_day_k() * (1.0 - smoothstep(0.35, 0.8, eclipse))
	var wd := posmod(int(floorf(sim_day)), 7)      # (0 is Manḍē: BnPlan.WEEK)
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			(zones[id] as Node3D).call("at_hour", d, a, sim_hour)
			if (zones[id] as Node3D).has_meta("week"):      # (what the day of the week changes in it: mules, tables, who has hung what out)
				((zones[id] as Node3D).get_meta("week") as Callable).call(wd, sim_hour)
	for q: Array in by_sun:
		var mode := str(q[4]) if q.size() > 4 else ""
		var val := lerpf(float(q[3]), float(q[2]), bd) if mode == "bright" else lerpf(float(q[3]), float(q[2]), d) * (lerpf(1.0, 0.14, bd) if mode == "dim_day" else 1.0)
		(q[0] as ShaderMaterial).set_shader_parameter(q[1], val)
	if mats != null and (mats.get("added") as Dictionary).has("p.lant.out"):
		var lo: Variant = ((mats.get("added") as Dictionary)["p.lant.out"] as Dictionary).get("mat")
		if lo is ShaderMaterial:
			(lo as ShaderMaterial).set_shader_parameter("energy", lerpf(0.66, 0.02, bd))
	if sky.env.background_mode == Environment.BG_SKY and _cli_hour < 0.0:
		sky.hour = sim_hour


func _enter(id: String, now := false) -> void:
	super._enter(id, now)
	_lit_t = 0.0


## a room under the open sky in a house without one (the crown, the bridge: `airs` with "sky"), a room with a window on it ("pane": the sky is drawn, and the air
## is the room's own), and a storey's own place where red ends ("amber")
var _grades := {}
var _amber := -1.0
var _air_now := {}
func _set_air(sp: Dictionary, k: float) -> void:
	_air_now = sp
	var open: bool = sp.get("sky", false)
	super._set_air(sp.merged({"sky": false}, true) if bool(sp.get("pane", false)) else sp, k)
	var env: Environment = sky.env
	if (env.background_mode == Environment.BG_SKY) != open:
		env.background_mode = Environment.BG_SKY if open else Environment.BG_COLOR
		sky.set_process(open)
		sky.hour = sim_hour if _cli_hour < 0.0 else _cli_hour
		sky._update()
	if not open:
		sky.sun.visible = false
	var a: float = sp.get("amber", Grade.AMBER)
	if a != _amber and KFxSwitch.on("sn_grade"):
		_amber = a
		if not _grades.has(a):
			_grades[a] = Grade.lut(a)
		env.adjustment_color_correction = _grades[a]


## WHAT THE SKY DOES NOT KNOW. It sets its two lamps, the haze and how far the eye opens, in every frame and after this node's own turn; so this comes after both.
## The hollow has a rim: the sun is gone from the house long before it sets, and looks over that rim in one place only, for half an hour in the morning; what is
## still in it then is on the far wall (bn_land.gd). When it is gone the ringed planet, which never moves from its place in the north-east, throws the shadows
func _after_sky() -> void:
	var env: Environment = sky.env if sky != null else null
	if env == null or active == "" or env.background_mode != Environment.BG_SKY or not _cut.is_empty():
		if sky != null and sky.shine != null:
			sky.shine.visible = false
		return
	var sp := _air_now
	var pane: bool = sp.get("pane", false)
	var door: bool = sp.get("door", false)      # (a room with a great door that stands open: outside is what it is out there, but for the two lamps of the sky; the eye is the room's)
	var dir: Vector3 = sky.state["sunDir"]
	var over := Land.clear(dir)
	if zones.has("shell"):
		Land.sun(mats, dir, sky.sun.light_color, sky.sun.light_energy * (1.0 - over))
	sky.sun.light_energy *= over
	var gone: bool = sky.sun.light_energy < 0.004
	sky.sun.visible = bool(sp.get("sun", not (pane or door))) and not gone      # (a room with a window has its own lamp for what comes in by it)
	var sh: DirectionalLight3D = sky.shine
	sh.visible = bool(sp.get("shine", not (pane or door))) and KFxSwitch.on("bn_shine")
	sh.shadow_enabled = gone
	# the planet is a warm grey thing and its light a cold one; as blue as the sky has it, the black house was denim all night
	sh.light_color = _paler(sh.light_color, 0.6)
	if zones.has("shell"):
		Land.air(mats, sky.look_now, over, dir, sky.sun.light_color * sky.sun.light_energy, sky.state["giantDir"], sh.light_color * sh.light_energy, sky.hour)
		Land.far_light(mats, dir, sky.sun.light_color * sky.sun.light_energy, sh.global_basis.z, sh.light_color * sh.light_energy, clampf(float(sky.look_now["night"]), 0.0, 1.0))
	if sh.visible and sh.directional_shadow_max_distance != sky.sun.directional_shadow_max_distance:
		for q: String in ["directional_shadow_mode", "directional_shadow_max_distance", "shadow_bias", "shadow_normal_bias", "directional_shadow_split_1", "directional_shadow_blend_splits"]:
			sh.set(q, sky.sun.get(q))
		sh.light_volumetric_fog_energy = 0.4
	if pane:
		env.tonemap_exposure = _env["exp"]
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = sp.get("ambc", Color(0.42, 0.50, 0.72))
		env.ambient_light_energy = _env["amb"]
		env.ambient_light_sky_contribution = _env["skyc"]
	else:
		env.tonemap_exposure = float(_env["exp"]) * (1.0 if door else env.tonemap_exposure)
		env.ambient_light_energy *= float(_env["ambe"])      # (it does not reach the room: a box of bounced light that is `interior` keeps it out)
		env.ambient_light_color = _paler(env.ambient_light_color, 0.6 * float(sky.look_now["night"]))
	# the air close by is there for the lamps to stand in. By day it is dry and nothing hangs in it: ninety metres of it, white with the noon sun, stood before
	# the black house and it was the colour of sand
	if not pane and not door:
		env.volumetric_fog_density *= lerpf(1.0, 0.30, over)
		sky.sun.light_volumetric_fog_energy = 0.35
	# the haze in the hollow is lit by whatever lights the hollow: with the sun behind the rim that is the blue overhead, and not the sunset, which is happening to
	# somebody else (left as the sky has it, all four walls of the place were one orange fog). The air is thin up here, and dry
	var hz: Color = env.fog_light_color
	var hl := 0.72 * hz.get_luminance()
	env.fog_light_color = hz.lerp(Color(0.60 * hl, 0.80 * hl, 1.20 * hl), 0.92 * (1.0 - over))
	env.fog_sun_scatter *= over
	# (and none of the engine's own where the land is drawn: up here its colour is nearly black, and it took a fifth of the light from the far floor and all of it from the
	# white range. The air between is reckoned with the land: shaders/bn_air.gdshaderinc)
	env.fog_density *= 0.0 if zones.has("shell") else 0.62
	if zones.has("shell"):
		Land.veil(mats, env)


static func _paler(c: Color, k: float) -> Color:
	var l := c.get_luminance()
	return c.lerp(Color(l, l, l, c.a), k)


## what is drawn beside the zone one is in: those it sees, and those that can be seen from a door or a window only while one is near it (BnPlan.JOINTS); and in the
## openings of a storey that is not drawn, what they look like from outside (a zone's meta `blinds`: {the zone that is away: [nodes]})
var _near_t := 0.0
func _show_neighbours(_y: float) -> void:
	var own: Node3D = zones[active]
	var sees: Array = (own.get("spec") as Dictionary).get("sees", [])
	if own.has_meta("shut") and bool((own.get_meta("shut") as Callable).call()):
		sees = []
	var eye := cam.global_position
	for o: String in zones:
		var zn: Node3D = zones[o]
		var on := o == active
		if not on:
			var j := BnPlan.joint(active, o)
			if j.is_empty():
				on = o in sees
			else:
				var r := float(j[2]) + (1.5 if zn.visible else 0.0)
				for p: Vector3 in j[3]:
					on = on or eye.distance_squared_to(p) < r * r
		if zn.visible != on:
			zn.visible = on
			if on:
				_sort = SORT_AFTER
				_lit_t = 0.0
	for w: String in zones:
		if not (zones[w] as Node3D).visible or not (zones[w] as Node3D).has_meta("blinds"):
			continue
		var bl: Dictionary = (zones[w] as Node3D).get_meta("blinds")
		for o: String in bl:
			var away := not (zones.has(o) and (zones[o] as Node3D).visible)
			for n: Node3D in bl[o]:
				n.visible = away


## some hours go by with the eyes shut
func pass_time(hours: float, title := "", text := "", then := Callable()) -> void:
	if _sleep.is_empty() and haul_now.is_empty():
		_sleep = {"hours": hours, "t": 0.0, "done": false, "title": title, "text": text, "then": then}


func _tick_sleep(dt: float) -> void:
	if _sleep.is_empty():
		return
	_sleep["t"] = float(_sleep["t"]) + dt
	var t: float = _sleep["t"]
	_dark_to = 1.0 if t < 2.2 else 0.0
	if t > 1.4 and not bool(_sleep["done"]):
		_sleep["done"] = true
		sim_hour += float(_sleep["hours"])
		while sim_hour >= 24.0:
			sim_hour -= 24.0
			sim_day += 1.0
		_cli_hour = -1.0
		_lit_t = 0.0
		if sim != null:
			sim.call("jump_to", sim_day, sim_hour)
		if (_sleep["then"] as Callable).is_valid():
			(_sleep["then"] as Callable).call()
		if str(_sleep["title"]) != "":
			toast(_sleep["title"], _sleep["text"], 7.0)
	if t > 3.2:
		_sleep = {}


# ------------------------------------------------------------------ what has hold of one
## the visitor is taken along `path` (world, where the feet go) in so many seconds. o: then (called at the end), look (a point the eyes are turned to, or
## none), dark (how far the eyes close on the way), fall (true: it gets faster), mid (called half way)
func haul(path: PackedVector3Array, secs: float, o := {}) -> void:
	if not haul_now.is_empty() or path.size() < 2 or not walk_mode:
		return
	var L := PackedFloat32Array([0.0])
	for j in range(1, path.size()):
		L.append(L[j - 1] + path[j].distance_to(path[j - 1]))
	if touch != null and not bool(touch.get("acting")):      # (something else takes hold of one: nobody goes on reading. What one's own hand has set going may still be saying why)
		(touch.get("rd") as Object).call("close")
	haul_now = {"path": path, "L": L, "secs": maxf(secs, 0.05), "t": 0.0, "half": false}.merged(o, true)
	walker.velocity = Vector3.ZERO


## ... in a zone's own axes
func haul_in(zone: String, path: Array, secs: float, o := {}) -> void:
	var w := PackedVector3Array()
	for p: Vector3 in path:
		w.append(_to_world(zone, p))
	if o.has("look"):
		o["look"] = _to_world(zone, o["look"])
	haul(w, secs, o)


func _tick_haul(dt: float) -> void:
	var h := haul_now
	h["t"] = float(h["t"]) + dt
	var t := clampf(float(h["t"]) / float(h["secs"]), 0.0, 1.0)
	var s := t * t if bool(h.get("fall", false)) else smoothstep(0.0, 1.0, t)
	var L: PackedFloat32Array = h["L"]
	var P: PackedVector3Array = h["path"]
	var at := s * L[L.size() - 1]
	var j := 1
	while j < L.size() - 1 and L[j] < at:
		j += 1
	var u := inverse_lerp(L[j - 1], L[j], at) if L[j] > L[j - 1] else 1.0
	walker.global_position = P[j - 1].lerp(P[j], clampf(u, 0.0, 1.0))
	walker.velocity = Vector3.ZERO
	if h.has("look"):
		var d := (h["look"] as Vector3) - (walker.global_position + Vector3(0, 1.62, 0))
		yaw = lerp_angle(yaw, atan2(-d.x, -d.z), clampf(dt * 3.0, 0.0, 1.0))
		pitch = lerpf(pitch, clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2), clampf(dt * 3.0, 0.0, 1.0))
	if h.has("dark"):
		_dark_to = float(h["dark"]) * smoothstep(0.35, 0.75, t)
	if t >= 0.5 and not bool(h["half"]):
		h["half"] = true
		if h.has("mid") and (h["mid"] as Callable).is_valid():
			(h["mid"] as Callable).call()
	if t >= 1.0:
		haul_now = {}
		_dark_to = 0.0
		safe = walker.global_position
		if h.has("then") and (h["then"] as Callable).is_valid():
			(h["then"] as Callable).call()


func _physics_process(dt: float) -> void:
	if haul_now.is_empty():
		if _sleep.is_empty():
			super._physics_process(dt)
		return
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			for c: Callable in (z.get("pticks") as Array):
				c.call(dt)
	_tick_haul(dt)
	cam.global_position = walker.global_position + Vector3(0, 1.62, 0)


func _process(dt: float) -> void:
	_tick_clock(dt)
	_tick_sleep(dt)
	_near_t -= dt
	if active != "" and (_near_t <= 0.0 or not _batch_jobs.is_empty()):
		_near_t = 0.2
		_show_neighbours(cam.global_position.y)
	super._process(dt)
	if active != "" and KFxSwitch.on("bn_boxes"):
		if _bounce == null:
			_bounce = Bounce.new(zones, rooms)
		_bounce.call("tick", cam.global_position, -cam.global_basis.z, active)


## WHOEVER LOOKS INTO A GLASS HERE SEES SOMEBODY: a pilgrim with the black strip about the neck, who stands where one's own shadow stands and walks and bows as it does, on a
## layer (Glass.HIM) that only the glasses' own cameras draw. He is there in the zones whose meta `glass` says so: true, or a Callable that is asked
var _him: MultiMeshInstance3D = null
func _tick_own(dt: float) -> void:
	super._tick_own(dt)
	if _own == null:
		return
	var z: Node3D = zones.get(active)
	var q: Variant = z.get_meta("glass", false) if z != null else false
	var on: bool = _own.visible and (bool((q as Callable).call()) if q is Callable else bool(q))
	if on and _him == null:
		_him = _looker()
	if _him != null:
		_him.visible = on
		if on:
			_him.transform = _own_lies[1]
			_him.multimesh.set_instance_custom_data(0, _own_how)


func _looker() -> MultiMeshInstance3D:
	const HIM := 1 << 20
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = (load(DIR + "bn_folk.gd") as GDScript).call("form", "bnlooker", 1, 1, mats)
	mm.custom_aabb = Folk.REACH
	mm.instance_count = 1
	mm.set_instance_transform(0, Transform3D.IDENTITY)
	mm.set_instance_color(0, Color.WHITE)
	var mi := MultiMeshInstance3D.new()
	mi.name = "WhoeverLooks"
	mi.multimesh = mm
	mi.layers = HIM
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	for id: String in zones:
		if (zones[id] as Node3D).has_meta("glass"):
			for l: Light3D in (zones[id] as Node3D).get("lamps"):
				l.light_cull_mask |= HIM
	return mi


func _tick_body(dt: float) -> void:
	super._tick_body(dt)
	dark = move_toward(dark, _dark_to, dt * 1.7)
	if _view != null and dark > 0.004:
		_view.set_shader_parameter("fade", maxf(dark, 0.0))
		_view_rect.visible = true


## (what is in the hand, what one is told: neither while something has hold of one)
func _tick_prompt(dt: float) -> void:
	if hud == null or touch == null:
		return
	hud.set("suppressed", not _batch_jobs.is_empty() or _shot_path != "")
	ctx_now = KInteract.ctx(cam.global_position - Vector3(0, 1.62, 0), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self})
	touch.call("step", dt, ctx_now, walk_mode and not _ride.has("t") and haul_now.is_empty() and _sleep.is_empty(), hud)


# ------------------------------------------------------------------ the manners of the house
## the cord of eight threads one was given with the black yak-hair strip at the gate
func thread(h: String) -> bool:
	return not has("paid." + h)


func pay(h: String) -> bool:
	if has("paid." + h):
		return false
	set_flag("paid." + h)
	return true


func paid(h: String) -> bool:
	return has("paid." + h)


# ------------------------------------------------------------------ the residents
var stage: RefCounted                    # what the rooms show of who is out of them (bn_sim_stage.gd)
func _build_sim() -> void:
	if _cli_day >= 0.0:
		sim_day = floorf(_cli_day)
	if _cli_hour >= 0.0:
		sim_hour = _cli_hour
	if not ResourceLoader.exists(DIR + "bn_sim_layer.gd"):
		return
	var t := Time.get_ticks_msec()
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
	sim = (load(DIR + "bn_sim_layer.gd") as GDScript).new()
	sim.name = "Sim"
	sim.call("setup_simulation", (load(DIR + "bn_sim_plan.gd") as GDScript).call("make"), sim_day, sim_hour, crowd)
	if crowd != null:
		town_root.add_child(crowd)
	add_child(sim)
	if not zones.is_empty() and ResourceLoader.exists(DIR + "bn_folk.gd"):
		folk = (load(DIR + "bn_folk.gd") as GDScript).new()
		folk.call("setup", sim, self, mats, 0xFFFFF)
		add_child(folk)
		if KFxSwitch.on("sn_own"):      # (one's own shadow, a pilgrim's: sanctum.gd, _tick_own)
			(folk.get_script() as GDScript).call("form", "bnlooker", 1, 0, mats)
			_own = Folk.shade("bnlooker", 1, mats, 0xFFFFF)
			_own.name = "Own"
			_own_lies = [_own, Transform3D(Basis(), Vector3(0, -9000, 0)), Color()]
			add_child(_own)
	for id: String in zones:      # (what they keep their things in, and what is not there while they are out)
		(zones[id] as Node3D).call("stores")
	stage = (load(DIR + "bn_sim_stage.gd") as GDScript).new()
	stage.call("setup", sim, self)
	print("BLACK_NINTH %d residents in %d ms%s" % [(sim.get("citizens") as Array).size(), Time.get_ticks_msec() - t, "" if crowd != null else "; robed figures only"])


func _side_of(p: Vector3) -> String:
	return zone_of(p + Vector3(0, 0.8, 0))


func _tick_sim(dt: float) -> void:
	if sim != null:
		if _follow:
			var t: float = sim.get("clock_min")
			if t > sim_day * 1440.0 + sim_hour * 60.0:
				sim_day = floorf(t / 1440.0)
				sim_hour = fposmod(t / 60.0, 24.0)
		if not _batch_jobs.is_empty():      # (waiting for dressed bodies on a GPU must not drift the clock past a scene's hour)
			var eye := cam.global_position
			sim.set("side_seen", _side_of(eye))
			sim.call("set_viewer", Vector3.INF)
			sim.tick_frame(dt, sim_day, sim_hour, eye)
			if folk != null:
				folk.call("draw", dt, eye, _shown_at)
				_tick_goods(dt)
		else:
			super._tick_sim(dt)
		if stage != null:
			stage.call("tick", dt)
		return
	sim_hour += dt * KGamePace.game_min_per_s() / 60.0
	if sim_hour >= 24.0:
		sim_hour -= 24.0
		sim_day += 1.0


## (a picture's "do") which day it is, at the line's own hour; and from then on, when the line waits for somebody (its "until"), the clock goes on with them
var _follow := false
func do_day(d: float) -> void:
	sim_day = d
	_follow = true
	if sim != null:
		sim.call("jump_to", sim_day, sim_hour)
		sim.call("_pose_pass", true)


func _tick_goods(dt: float) -> void:
	if sim != null and sim.has_method("pieces_at"):
		super._tick_goods(dt)


func _known(who: Dictionary) -> String:
	return str(sim.call("known", who, self)) if sim != null and sim.has_method("known") else ""


## (red is this house's first colour: nothing is taken out of the bodies that wear it)
func _lawful(_n: Node3D) -> void:
	pass


func _on_batch_hook(j: Dictionary) -> void:
	if j.has("hour"):
		sim_hour = float(j["hour"])
		_cli_hour = -1.0
	for d: String in (j.get("do", []) as Array):      # (what is no function's name is a flag's: "s9.east", "guest.gone")
		if not has_method("do_" + d.get_slice("=", 0)):
			set_flag(d)
	super._on_batch_hook(j)
	for i in 3:
		_lit_t = 0.0
		_tick_clock(0.0)
	if j.has("hour"):
		sky.hour = float(j["hour"])


## (a picture's "do") the deep: which of the ring's sockets goes by the platform just now (8 the empty one, 8.5 between it and the next)
func do_low(k := 8.0) -> void:
	if zones.has("deep"):
		var ring := ((zones["deep"] as Node3D).get_meta("deep") as Dictionary)["ring"] as Node3D
		ring.set("turn", -TAU / 9.0 * k)
		ring.set("speed", 0.0)      # (and there it rests: while a picture is made ready it would go on by half a socket)
		ring.set("resting", 1.0e6)


## (a picture's "do")
func do_mask_on() -> void:
	wear_mask(true)


## whose: "his", from the stand at the top, or "plain", from the Maskmaker's bench. There are two, and one has one face: the other hangs where it hangs
func wear_mask(on: bool, whose := "his") -> void:
	flags["mask"] = on
	flags["mask.whose"] = whose if on else ""
	flags["mask.his"] = on and whose == "his"
	if on:
		flags["mask.once"] = true
	_mask_t = 2.6 if on else 0.0
