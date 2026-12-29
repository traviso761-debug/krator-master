extends "res://sanctum.gd"
## LONGSONG: the History Monks' mother house in the Oidong valley (longsong/PLAN.md says what it is and why). It is built on the Sanctum's machinery: this script is
## sanctum.gd with another plan, other builders, another table of stuffs, and what this house has that the Sanctum has not:
##   the sky       the valley's own (krator/sky_model.gd): the sun by every window is where it stands at that hour, and on most mornings of the opening weeks the giant
##                 goes before it from ten to ten until ten to twelve. Every lamp and pane of the house goes by it ("the Dark": PLAN.md, section 5)
##   the clock     one hour for the whole house, and it goes on (72 minutes a day). `pass_time` sleeps some hours away
##   the rings     `may(ring)`: how far a visitor is trusted, by what they have done (PLAN.md, section 2)
##   the carry     `haul`: something has hold of the visitor and takes them along a line (the hoist, a procession)
##
##   godot --path godot res://longsong.tscn -- [--zones=hall,round] [--no-gi] [--hour=9.4] [--day=2] [--heavy] [--once]
##   [E] use, look at, read, take   [Alt] what can be used   [Ctrl] what holds things and what can be taken   [I] the bag

const LsPlan := preload("res://longsong/ls_plan.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Grade := preload("res://longsong/ls_grade.gd")
const Land := preload("res://longsong/ls_land.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const KReading := preload("res://krator/interact/kreading.gd")
const DIR := "res://longsong/"
const WALK := ["front", "asking", "hall", "chapels", "debate", "readers", "testimony", "welcome", "round", "assembly", "garden", "table", "kitchen", "cells", "school", "dojo", "closed",
	"restore", "catalogue", "stacks", "deep", "neck", "keepers", "glass", "red", "chronicle", "silence", "abbot", "stillness", "hours", "tithe", "press", "hands", "run"]

var haul_now := {}                     # what has hold of the visitor: {path, t, secs, L, then, look}
var dark := 0.0                        # the eyes shut, 0..1
var _dark_to := 0.0
var _sleep := {}                       # {hours, t, done, then}
var _lit_t := 0.0
var _lit_h := -1.0
var by_sun: Array = []                 # [ShaderMaterial, uniform, by day, by night]: papers and panes that follow the hour

# the sky over the house: asked four times a second
var model: RefCounted = null
var site := {}
var sun_dir := Vector3(0, 0.47, -0.88)      # toward it
var sun_alt := 28.0
var sun_k := 1.0                       # how strong it is in the open: 0 below the ridge, and in the Dark
var sun_col := Color(1.0, 0.90, 0.74)
var day_now := 1.0                     # how much light the sky has
var hidden := 0.0                      # how much of the sun the giant covers


func _init() -> void:
	its_plan = LsPlan
	Kit.coarse_from = 1500
	its_builders = {}
	for id: String in WALK:
		if ResourceLoader.exists(DIR + "ls_z_%s.gd" % id):
			its_builders[id] = DIR + "ls_z_%s.gd" % id
	for q: String in OS.get_cmdline_user_args():      # (--try=<zone>=<script>: a room that is not in the house yet, in that zone's place)
		if q.begins_with("--try=") and not its_builders.has(q.get_slice("=", 1)):
			its_builders[q.get_slice("=", 1)] = q.get_slice("=", 2)
	for h: Dictionary in Valley.HAMLETS:      # (the valley's fifteen: none is there until one sets out for it, or --zones asks for it by its name)
		if ResourceLoader.exists(DIR + "ls_h_%s.gd" % h["id"]):
			its_builders["h_" + str(h["id"])] = DIR + "ls_h_%s.gd" % h["id"]
	its_order = WALK.duplicate()
	for q: String in OS.get_cmdline_user_args():
		if q.begins_with("--zones="):
			for id: String in q.get_slice("=", 1).split(","):
				if id.begins_with("h_"):
					(its_order as Array).append(id)
	its_layer = _shared_layers()
	for h: Dictionary in Valley.HAMLETS:      # (no two of them are ever drawn together; one with the front may be)
		its_layer["h_" + str(h["id"])] = 1 if int(its_layer["front"]) != 1 else 2
	its_zone = load(DIR + "ls_zone.gd")
	its_touch = load(DIR + "ls_touch.gd")
	if ResourceLoader.exists(DIR + "ls_audio.gd"):
		its_audio = load(DIR + "ls_audio.gd")
	its_name = "longsong"
	its_caption = "LONGSONG · the house of the History Monks"
	its_pressure = 1.23                # 2,100 m, in Krator's thicker air
	sim_day = float(LsPlan.DAY)
	sim_hour = LsPlan.HOUR
	for a: String in OS.get_cmdline_user_args():      # (the zones are lit for the hour one comes at: it has to be known before they are built)
		if a.begins_with("--hour="):
			sim_hour = float(a.trim_prefix("--hour="))
		elif a.begins_with("--day="):
			sim_day = floorf(float(a.trim_prefix("--day=")))
	model = load("res://krator/sky_model.gd").new()
	site = model.call("site_at", LsPlan.SITE.x, LsPlan.SITE.y)
	_ask_the_sun()
	var after := After.new()
	after.name = "AfterSky"
	after.act = _after_sky
	add_child(after)


## --once: build it, say how long that took, and go (a compile run that ends by itself)
func _ready() -> void:
	super._ready()
	if "--once" in OS.get_cmdline_user_args():
		get_tree().quit()


## (something whose turn comes after everybody else's)
class After extends Node:
	var act: Callable
	func _init() -> void:
		process_priority = 100
	func _process(_dt: float) -> void:
		act.call()


# ------------------------------------------------------------------ thirty-four zones, seventeen layers
## what is drawn while one is in a zone: itself, what it sees, and what stands behind its doors
static func shown_from(id: String) -> Array:
	var l: Array = [id]
	for o: String in (LsPlan.ZONES[id] as Dictionary).get("sees", []):
		if not l.has(o):
			l.append(o)
	for q: Array in LsPlan.JOINTS:
		if q[0] == id and not l.has(q[1]):
			l.append(q[1])
	return l


## a layer for each zone (1..16 and 18), so that no two that are ever drawn together have the same: the zones with the most neighbours choose first
static func _shared_layers() -> Dictionary:
	var by := {}
	for id: String in WALK:
		by[id] = {}
	for id: String in WALK:
		var l := shown_from(id)
		for a: String in l:
			for b: String in l:
				if a != b:
					by[a][b] = true
	var order := WALK.duplicate()
	order.sort_custom(func(a: String, b: String) -> bool: return (by[a] as Dictionary).size() > (by[b] as Dictionary).size() or ((by[a] as Dictionary).size() == (by[b] as Dictionary).size() and WALK.find(a) < WALK.find(b)))
	var out := {}
	var used := {}
	for id: String in order:
		var best := -1
		for l: int in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 18]:
			var free := true
			for o: String in by[id]:
				if out.get(o, -1) == l:
					free = false
			if free and (best < 0 or int(used.get(l, 0)) < int(used.get(best, 0))):      # (the one fewest have yet: two that share a layer light each other's figures)
				best = l
		if best < 0:
			push_error("longsong: no layer left for " + id)
			best = 18
		out[id] = best
		used[best] = int(used.get(best, 0)) + 1
	return out


## the Sanctum's air with this house's own grade over it: the one it brings turns every red to gold
func _setup_environment() -> void:
	super._setup_environment()
	var env: Environment = sky.env
	env.adjustment_saturation = 1.04
	# (the valley's own air, as godot/oidong.gd has it: forty kilometres are seen through it)
	sky.preset["fogDensity"] = 0.000016
	sky.cover = 0.22
	env.fog_aerial_perspective = 0.5
	if KFxSwitch.on("sn_grade"):
		env.adjustment_color_correction = Grade.lut()


## (what the rooms are made of is read before they are built, by the engine's threads: which stuffs those are is read off their builders)
func _build_zones() -> void:
	var from: Array = [DIR + "ls_parts.gd", DIR + "ls_wares.gd"]
	for id: String in its_order:
		if its_builders.has(id) and _want(id):
			from.append((_opt["try"] as Dictionary).get(id, its_builders[id]))
			if id.begins_with("h_"):
				_know(id)
	from = _taken_from(from)
	if _wants_out():
		for f: String in _taken_from([OUT]):
			if not from.has(f):
				from.append(f)
	LsMats.scan(from)
	super._build_zones()
	if zones.has("front"):
		interiors_root.add_child(Land.solid())
	if _wants_out():
		_build_out()
	if "--heavy" in OS.get_cmdline_user_args():
		_heavy()


## a builder's files, and whatever of the house's they take from (one level deep: their stuffs are read off all of these)
func _taken_from(files: Array) -> Array:
	var from := files.duplicate()
	var also := RegEx.create_from_string("preload\\(\"(res://longsong/ls_[a-z0-9_]+\\.gd)\"\\)")
	for f: String in files:
		for m: RegExMatch in also.search_all(FileAccess.get_file_as_string(f)):
			if not from.has(m.get_string(1)) and not m.get_string(1).ends_with("ls_mats.gd"):
				from.append(m.get_string(1))
	return from


# ------------------------------------------------------------------ down into the valley
## A HAMLET is a zone like the house's, at its true place in the valley, made when one first sets out for it: the eyes are shut then, and the way takes its time. What of the valley
## lies further off than its own ground (ls_vale.gd) is the house's far picture (ls_out.gd), with a hole in it for as long as one is there

## the plan of the house does not know it: its frame and its one room
func _know(id: String) -> void:
	frames[id] = Transform3D(Basis(), Valley.at(id.trim_prefix("h_")))
	if not rooms.any(func(r: Dictionary) -> bool: return r["zone"] == id):
		rooms.append(Valley.room(id))


## `to`: a hamlet's name, or "" for the house. From where one stands; the hours pass on the way
func travel(to: String) -> bool:
	var here := active.trim_prefix("h_") if active.begins_with("h_") else ""
	if to == here or not _sleep.is_empty() or (to != "" and not its_builders.has("h_" + to)):
		return false
	var t := Valley.hours(here, to)
	var said := Valley.said(t)
	sound("knock", eye_feet(), 0.5)
	pass_time(t, str(Valley.of(to)["name"]) if to != "" else "Longsong", "%s on foot." % (said.left(1).to_upper() + said.substr(1)), _arrive.bind(to))
	return true


func _arrive(to: String) -> void:
	if to == "":
		if not zones.has("front"):
			return
		var g: Array = (zones["front"] as Node3D).get_meta("roads", [Vector3(0, -7.4, -258.0), 180.0])
		stand("front", g[0], float(g[1]))
		return
	var id := "h_" + to
	if not zones.has(id):
		_build_one(id)
	var s: Array = (zones[id] as Node3D).get_meta("start", [Vector3(0, 0.3, 0), 0.0])
	stand(id, s[0], float(s[1]))


## one zone more, while the scene stands (sanctum.gd, _build_zones, does the same for all at the start)
func _build_one(id: String) -> void:
	var t0 := Time.get_ticks_msec()
	var path: String = (_opt["try"] as Dictionary).get(id, its_builders[id])
	_know(id)
	LsMats.scan(_taken_from([path]))
	LsMats.more(mats)
	var b: Script = load(path)
	mats.set("who", id)
	b.call("materials", mats)
	var z: Node3D = its_zone.new()
	z.call("setup", id, frames[id], mats, self, int(its_layer[id]))
	interiors_root.add_child(z)
	z.visible = false
	b.call("build", z)
	_hand.call("furnish", z, _hand.get("words"), _hand.get("wares"))
	var want := {}
	for q: Dictionary in (z.get("props") as Array):
		want[q["key"]] = true
	_load_props(want.keys())
	mats.set("who", id)
	z.call("finish", town_root)
	_place_figures(z)
	_place_props(z)
	mats.set("who", "")
	zones[id] = z
	for p: ReflectionProbe in (z.get("probes") as Array):
		p.visible = false
	take(z.get("probes"))
	if z.has_method("more_uses"):
		z.call("more_uses")
	var st: Dictionary = z.get("stats")
	print("  %s: %d ms on the way; %d tris, %d meshes, %d parts, %d colliders" % [id, Time.get_ticks_msec() - t0, st["tris"], st["meshes"], st["parts"], st["cols"]])


## THE OUTSIDE (ls_out.gd): made like a zone and none: nobody is ever in it, the plan does not know it, and it has the render layer 0 for itself. It is there while the zone one is in
## has the sky over it, or a window on it ("out" in the plan's row). A run without a picture leaves it out (--out asks for it)
const OUT := DIR + "ls_out.gd"
var out: Node3D = null
func _wants_out() -> bool:
	if "--no-out" in OS.get_cmdline_user_args() or not ResourceLoader.exists(OUT):
		return false
	if DisplayServer.get_name() == "headless" and not "--out" in OS.get_cmdline_user_args():
		return false
	for id: String in its_order:
		var sp: Dictionary = LsPlan.ZONES[id] if LsPlan.ZONES.has(id) else Valley.spec(id)
		if its_builders.has(id) and _want(id) and (sp.get("sky", false) or sp.get("pane", false) or sp.get("out", false)):
			return true
	return false


func _build_out() -> void:
	var t := Time.get_ticks_msec()
	var b: Script = load(OUT)
	out = its_zone.new()
	mats.set("who", "out")
	b.call("materials", mats)
	out.call("setup", "out", Transform3D.IDENTITY, mats, self, 0)
	interiors_root.add_child(out)
	b.call("build", out)
	mats.set("who", "out")
	out.call("finish", town_root)
	mats.set("who", "")
	var st: Dictionary = out.get("stats")
	print("  the outside: %d ms; %d tris, %d meshes, %d parts, %d lamps" % [Time.get_ticks_msec() - t, st["tris"], st["meshes"], st["parts"], (out.get("lamps") as Array).size()])


## (--heavy: what each zone is made of, by triangles, the most of them first)
func _heavy() -> void:
	for id: String in zones:
		var l: Array = []
		var all := 0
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
			all += t * n
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
		print("HEAVY %s %.0fk" % [id, all / 1000.0])
		for q: Array in l.slice(0, 16):
			print("   %7.1fk  %s" % [float(q[0]) / 1000.0, q[1]])


# ------------------------------------------------------------------ the sky and the clock
func _hour_for(_sp: Dictionary) -> float:
	return sim_hour


func _ask_the_sun() -> void:
	var s: Dictionary = model.call("sky_state", site, sim_hour, floorf(sim_day))
	sun_dir = s["sunDir"]
	sun_alt = s["sunAlt"]
	hidden = s["eclipse"]
	# (behind the giant it is not gone all at once, and its air still glows round the edge)
	sun_k = smoothstep(-1.0, 8.0, sun_alt) * (0.35 + 0.65 * smoothstep(5.0, 30.0, sun_alt)) * (1.0 - smoothstep(0.05, 0.98, hidden))
	day_now = smoothstep(-8.0, 4.0, sun_alt) * (1.0 - 0.96 * smoothstep(0.15, 1.0, hidden))
	sun_col = Color(1.0, 0.60, 0.32).lerp(Color(1.0, 0.89, 0.73), smoothstep(2.0, 30.0, sun_alt))


## THE WINK. No bell may ring in the Lower Glass. At each of the five bells whoever has the watch at the hole in the roof claps its lid to, for a breath: and all the way down
## the shaft, where the only daylight there is falls with the sand, everybody knows what hour it is
const BELLS := [5.0, 12.0, 16.0, 19.0, 23.0]
var wink := 99.0                       # seconds since the lid went to
var _wink_h := -1.0
func _tick_wink(dt: float) -> void:
	if _wink_h >= 0.0 and sim_hour > _wink_h and sim_hour - _wink_h < 0.4:
		for b: float in BELLS:
			if _wink_h < b and sim_hour >= b:
				wink = 0.0
	if has("pan") and (_wink_h > 22.0 or (_wink_h >= 0.0 and _wink_h < BELLS[0])) and sim_hour >= BELLS[0] and sim_hour < 22.0:
		set_flag("pan", false)
		toast("The day has begun", "Somebody has lifted the pack off one's back, from behind, without a word. It has happened before.", 8.0)
	_wink_h = sim_hour
	if wink > 3.0:
		return
	wink += dt
	var k := clampf(1.0 - smoothstep(0.0, 0.16, wink) + smoothstep(1.35, 1.75, wink), 0.0, 1.0)
	if wink > 3.0:
		k = 1.0
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			zones[id].call("wink", k)
	var m := mats.call("mat", "m.thread") as ShaderMaterial
	if m != null:
		m.set_shader_parameter("wink", k)


## the Dark: from ten to ten until ten to twelve, on the mornings when the giant stands before the sun
func in_the_dark() -> bool:
	return hidden > 0.6 and sun_alt > 0.0


func _tick_clock(dt: float) -> void:
	_lit_t -= dt
	if _lit_t > 0.0 and absf(sim_hour - _lit_h) < 0.02:
		return
	var jump := absf(sim_hour - _lit_h) > 0.05
	_lit_t = 0.25
	_lit_h = sim_hour
	_ask_the_sun()
	var wd := posmod(int(floorf(sim_day)), 7)      # (0 is Manḍē: LsPlan.WEEK)
	if out != null and out.visible:
		out.call("at_hour", day_now, sim_hour)
		out.call("at_sun", sun_dir, sun_k, sun_col, jump)
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			z.call("at_hour", day_now, sim_hour)
			z.call("at_sun", sun_dir, sun_k, sun_col, jump)
			if z.has_meta("week"):      # (what the day of the week changes in it: mats, tables, who has hung what out)
				(z.get_meta("week") as Callable).call(wd, sim_hour)
	for q: Array in by_sun:
		(q[0] as ShaderMaterial).set_shader_parameter(q[1], lerpf(float(q[3]), float(q[2]), day_now))
	if sky.env.background_mode == Environment.BG_SKY:
		sky.hour = sim_hour
		sky.day = floorf(sim_day)


## (a pane, a paper, a glass: one number of it that goes with the daylight)
func with_day(key: String, uniform_name: String, by_day: float, by_night: float) -> void:
	var m := mats.call("mat", key) as ShaderMaterial
	if m == null:
		return
	for q: Array in by_sun:
		if q[0] == m and q[1] == uniform_name:
			return
	by_sun.append([m, uniform_name, by_day, by_night])
	m.set_shader_parameter(uniform_name, lerpf(by_night, by_day, day_now))


func _enter(id: String, now := false) -> void:
	super._enter(id, now)
	_lit_t = 0.0
	_whose_people(id)
	if out != null and id == active:
		(load(OUT) as Script).call("make_room", out, Valley.at(id.trim_prefix("h_")) if id.begins_with("h_") else Vector3.INF)


## a room under the open sky ("sky"), and a room with a window on it ("pane": the sky is drawn, and the air is the room's own)
var _air_now := {}
func _set_air(sp: Dictionary, k: float) -> void:
	_air_now = sp
	var open: bool = sp.get("sky", false)
	super._set_air(sp.merged({"sky": false}, true) if bool(sp.get("pane", false)) else sp, k)
	var env: Environment = sky.env
	if (env.background_mode == Environment.BG_SKY) != open:
		env.background_mode = Environment.BG_SKY if open else Environment.BG_COLOR
		sky.set_process(open)
		sky.hour = sim_hour
		sky.day = floorf(sim_day)
		sky._update()
	if not open:
		sky.sun.visible = false


## WHAT THE SKY DOES NOT KNOW. It sets its two lamps, the haze and how far the eye opens, in every frame and after this node's own turn; so this comes after both
func _after_sky() -> void:
	var env: Environment = sky.env if sky != null else null
	if env == null or active == "" or env.background_mode != Environment.BG_SKY or not _cut.is_empty():
		if sky != null and sky.shine != null:
			sky.shine.visible = false
		return
	var sp := _air_now
	var pane: bool = sp.get("pane", false)
	sky.sun.visible = bool(sp.get("sun", not pane)) and sky.sun.light_energy > 0.004      # (a room with a window has its own lamp for what comes in by it)
	sky.shine.visible = bool(sp.get("shine", not pane))
	if pane:
		env.tonemap_exposure = _env["exp"]
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = sp.get("ambc", Color(0.62, 0.72, 0.90))
		env.ambient_light_energy = _env["amb"] * lerpf(0.12, 1.0, day_now)
		env.ambient_light_sky_contribution = _env["skyc"]
	else:
		env.tonemap_exposure *= float(_env["exp"])
		env.ambient_light_energy *= float(_env["ambe"])
		var l: Dictionary = sky.look_now      # (the room's own haze is for rooms: out here it is the valley's, by the hour)
		env.fog_enabled = true
		env.fog_density = float(sp.get("haze", float(l["fogD"]) * 0.8326))
		env.fog_light_color = Color(l["fogC"][0], l["fogC"][1], l["fogC"][2]).srgb_to_linear()
		env.fog_aerial_perspective = 0.5


## what is drawn beside the zone one is in: those it sees, and those that can be seen from a door only while one is near it (LsPlan.JOINTS)
var _near_t := 0.0
func _show_neighbours(_y: float) -> void:
	var own: Node3D = zones[active]
	var sp: Dictionary = own.get("spec")
	var sees: Array = sp.get("sees", [])
	if own.has_meta("shut") and bool((own.get_meta("shut") as Callable).call()):
		sees = []
	var eye := cam.global_position
	if out != null:      # (from the Assembly one sees no more of it than a round of sky, until one is up in its lantern)
		var see: bool = sp.get("sky", false) or sp.get("out", false) or (bool(sp.get("pane", false)) and eye.y > 62.0)
		if out.visible != see:
			out.visible = see
			_lit_t = 0.0
	for o: String in zones:
		var zn: Node3D = zones[o]
		var on := o == active
		if not on:
			var j := LsPlan.joint(active, o)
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
## the visitor is taken along `path` (world, where the feet go) in so many seconds. o: then (called at the end), look (a point the eyes are turned to) or ahead (they follow
## the way), dark (how far the eyes close on the way) and from (which part of the way they begin to: 0.35), mid (called half way)
func haul(path: PackedVector3Array, secs: float, o := {}) -> void:
	if not haul_now.is_empty() or path.size() < 2 or not walk_mode:
		return
	var L := PackedFloat32Array([0.0])
	for j in range(1, path.size()):
		L.append(L[j - 1] + path[j].distance_to(path[j - 1]))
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
	var s := smoothstep(0.0, 1.0, t)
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
	elif h.has("ahead"):      # (where one is going)
		var m := minf(at + 1.7, L[L.size() - 1])
		var i := j
		while i < L.size() - 1 and L[i] < m:
			i += 1
		var to := P[i - 1].lerp(P[i], clampf(inverse_lerp(L[i - 1], L[i], m), 0.0, 1.0) if L[i] > L[i - 1] else 1.0) - walker.global_position
		if Vector2(to.x, to.z).length() > 0.3:
			yaw = lerp_angle(yaw, atan2(-to.x, -to.z), 1.0 if t < 0.02 else clampf(dt * 3.4, 0.0, 1.0))
			pitch = lerpf(pitch, clampf(atan2(to.y, Vector2(to.x, to.z).length()) * 0.7 - 0.06, -0.6, 0.6), clampf(dt * 2.4, 0.0, 1.0))
	if h.has("dark"):
		var fr: float = h.get("from", 0.35)
		_dark_to = float(h["dark"]) * smoothstep(fr, lerpf(fr, 1.0, 0.62), t)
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
			var was := speed_mult
			if has("pan"):      # (the day is on one's back)
				speed_mult *= 0.62
			super._physics_process(dt)
			speed_mult = was
			_stay_ashore()
		return
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			for c: Callable in (z.get("pticks") as Array):
				c.call(dt)
	_tick_haul(dt)
	cam.global_position = walker.global_position + Vector3(0, 1.62, 0)


## the Sanctum's own, but for the first quarter of the sheet the lamps' shadows are drawn on: sixteen places in it, not four. Where more lamps want one of the four largest places
## than there are, the engine gives them round in a ring for ever, and draws every one of them anew in every picture: 813 shadows a picture in the School, where nothing moves. With
## sixteen it is none; and a sun's edge, at 1024 points, is if anything softer.
func _deep(on: bool, calm: bool, soft: bool, full: bool) -> void:
	super(on, calm, soft, full)
	var vp := get_viewport()
	if vp != null and on and KFxSwitch.on("sn_atlas"):
		vp.positional_shadow_atlas_quad_0 = Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16


## out of doors: the mere is no floor, and what lies beyond the shelf is the valley's (another scene has it): one finds oneself where one last stood
var _firm := Vector3.INF
func _stay_ashore() -> void:
	if active.begins_with("h_") and walk_mode and walker != null and zones.has(active):
		_stay_about()
		return
	if active != "front" or not walk_mode or walker == null or not zones.has("front"):
		_firm = Vector3.INF
		return
	var p := walker.global_position
	var wet := p.y < Land.MERE + 0.3
	var on := p.z < float(Land.FIELD[1]) + 5.0
	if wet or on or absf(p.x) > float(Land.FIELD[2]) - 5.0 or p.z > float(Land.FIELD[3]) - 5.0:
		if _firm != Vector3.INF:
			walker.global_position = _firm
			walker.velocity = Vector3.ZERO
			if wet:
				sound("splash", p, 1.0)
				toast("The mere", "It is cold, and it goes down at once. The boots remember it all day.")
			elif on:
				toast("The road", "It goes on to Jang, and to everywhere else. One chooses at the stones, down there beside the bridge.")
			else:
				toast("The valley", "That way there is a path that goats have made, and after an hour or so the first house.")
	elif walker.is_on_floor() and p.y > Land.MERE + 0.9:
		_firm = p


## ... and in a hamlet not further than its last field, nor into its water (a zone's meta "wet": how high that stands, in its own axes)
func _stay_about() -> void:
	var z: Node3D = zones[active]
	var p := walker.global_position - z.global_position
	var wet: bool = p.y < float(z.get_meta("wet", -INF)) - 0.35
	if wet or Vector2(p.x, p.z).length() > Valley.REACH:
		if _firm != Vector3.INF:
			walker.global_position = _firm
			walker.velocity = Vector3.ZERO
			if wet:
				sound("splash", _firm, 1.0)
			toast(str((z.get("spec") as Dictionary)["title"]), "The water is cold, and nobody here goes in for pleasure." if wet else "That is the last field. The road is behind you, by the stone.", 5.0)
	elif walker.is_on_floor():
		_firm = walker.global_position


func _process(dt: float) -> void:
	_tick_clock(dt)
	_tick_wink(dt)
	_tick_sleep(dt)
	_near_t -= dt
	if active != "" and (_near_t <= 0.0 or not _batch_jobs.is_empty()):
		_near_t = 0.2
		_show_neighbours(cam.global_position.y)
	super._process(dt)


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


# ------------------------------------------------------------------ the rings (PLAN.md, section 2)
## what a visitor has done that lets them farther in. The house has no keys: somebody at each threshold knows
const DEEDS := {
	2: ["swept", "ate", "answered"],                    # the second rope: one has done a turn of the house's work, or said at the Asking what one came for and meant it
	3: ["novice", "carried", "found"],                  # monks' rooms: taught the first form, or carried sand
	4: ["wrong", "letter"],                             # the Red Door: one has said one thing one was wrong about
	5: ["vouched"],                                     # the Warden's Gate: a keeper speaks for one, or one comes with the carriers
}

## may the visitor pass into this ring? A broom in the hand opens everything but the innermost: nobody hinders whoever is sweeping. The carriers at eleven at night are
## not asked either
func may(ring: int) -> bool:
	if ring <= 1 or has("anywhere") or not walk_mode:
		return true
	if ring <= 4 and carries("broom"):
		return true
	if carrying_day():
		return true
	for r in range(ring, 6):      # (whoever is let into the inner is let through the outer)
		for d: String in DEEDS.get(r, []):
			if has(d):
				return true
	return false


## one has taken a pan of the day's sand on one's shoulder, and it is still the hour for it
func carrying_day() -> bool:
	return has("pan")      # (it can only be taken up after the last bell, and is taken off one at the first: _tick_wink)


## a deed is done, once: the house is told in one line how far it lets one now
func deed(what: String, title: String, text: String) -> void:
	if has(what):
		return
	set_flag(what)
	toast(title, text, 8.0)


## what passes by itself stands in the prompt's own plain letters, which cannot slant; what the key's own act says comes in the reading pane, which can
func toast(a: String, b: String, secs := 6.0) -> void:
	super.toast(a, b if touch != null and bool(touch.get("acting")) else KReading.plain(b), secs)


# ------------------------------------------------------------------ the residents
var stage: RefCounted                    # what the rooms show of who is out of them (ls_sim_stage.gd)
func _build_sim() -> void:
	if _cli_day >= 0.0:
		sim_day = floorf(_cli_day)
	if _cli_hour >= 0.0:
		sim_hour = _cli_hour
	var said := OS.get_cmdline_user_args()
	if not ResourceLoader.exists(DIR + "ls_sim_layer.gd") or ("--no-crowd" in said and not "--sim" in said):      # (--no-crowd: an empty house, for whoever builds a room; with --sim its people are reckoned with, not drawn)
		return
	var t := Time.get_ticks_msec()
	if enable_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
	sim = (load(DIR + "ls_sim_layer.gd") as GDScript).new()
	var wants := ["get_player_inv", "citizen_pos", "describe", "step_minutes", "set_viewer", "is_still"].filter(func(f: String) -> bool: return not sim.has_method(f))
	if not wants.is_empty():
		print("LONGSONG without its people: the sim has no %s yet" % ", ".join(wants))
		sim.free()
		sim = null
		return
	sim.name = "Sim"
	sim.call("setup_simulation", (load(DIR + "ls_sim_plan.gd") as GDScript).call("make"), sim_day, sim_hour, crowd)
	if crowd != null:
		town_root.add_child(crowd)
	add_child(sim)
	if not zones.is_empty() and ResourceLoader.exists(DIR + "ls_folk.gd"):
		folk = (load(DIR + "ls_folk.gd") as GDScript).new()
		folk.call("setup", sim, self, mats, 0xFFFFF)
		add_child(folk)
	for id: String in zones:      # (what they keep their things in, and what is not there while they are out)
		(zones[id] as Node3D).call("stores")
	if ResourceLoader.exists(DIR + "ls_sim_stage.gd"):
		stage = (load(DIR + "ls_sim_stage.gd") as GDScript).new()
		stage.call("setup", sim, self)
	print("LONGSONG %d residents in %d ms%s" % [(sim.get("citizens") as Array).size(), Time.get_ticks_msec() - t, "" if crowd != null else "; robed figures only"])


## A HAMLET HAS PEOPLE OF ITS OWN (ls_hamlet_life.gd, the zone's child "Life"): while one is there, whoever one sees and speaks to is of them, and the house goes on by itself
var _life: Node3D = null
var _house_folk: Node3D = null
func _whose_people(id: String) -> void:
	if _house_folk == null:
		_house_folk = folk
	var z: Node3D = zones.get(id)
	_life = z.get_node_or_null("Life") if z != null and id.begins_with("h_") else null
	folk = _house_folk
	if _life == null or not ResourceLoader.exists(DIR + "ls_folk.gd"):
		return
	if _life.get("folk") == null:
		var f: Node3D = (load(DIR + "ls_folk.gd") as GDScript).new()
		_life.call("tick", sim_day, sim_hour)
		f.call("setup", _life, self, mats, 0xFFFFF)
		_life.add_child(f)
		_life.set("folk", f)
	folk = _life.get("folk")


## who somebody is, and what they say
func told(who: Dictionary) -> Array:
	return (_life if _life != null and not (_life.call("_cit", str(who["id"])) as Dictionary).is_empty() else sim).call("describe", who)


func _speak(who: Dictionary) -> void:
	if _life == null:
		super(who)
		return
	who["greet"] = float(_life.get("clock_min")) + 5.0 * KGamePace.game_min_per_s()
	var d := told(who)
	toast(str(d[0]), str(d[1]), 6.0)


func _side_of(p: Vector3) -> String:
	return zone_of(p + Vector3(0, 0.8, 0))


func _tick_sim(dt: float) -> void:
	if _life != null:
		_life.call("tick", sim_day, sim_hour)
		if sim == null and folk != null:
			folk.call("draw", dt, cam.global_position, _shown_at)
	if sim != null:
		if _follow:
			var t: float = sim.get("clock_min")
			if t > sim_day * 1440.0 + sim_hour * 60.0:
				sim_day = floorf(t / 1440.0)
				sim_hour = fposmod(t / 60.0, 24.0)
		super._tick_sim(dt)
		if stage != null:
			stage.call("tick", dt)
		return
	if not _batch_jobs.is_empty():      # (a picture is taken at the hour it was asked for)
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


## (saffron and maroon are this house's: nothing is taken out of the bodies that wear them)
func _lawful(_n: Node3D) -> void:
	pass


func _on_batch_hook(j: Dictionary) -> void:
	if j.has("day"):
		sim_day = float(j["day"])
	if j.has("hour"):
		sim_hour = float(j["hour"])
		_cli_hour = -1.0
	for d: String in (j.get("do", []) as Array):      # (what is no function's name is a flag's)
		if not has_method("do_" + d.get_slice("=", 0)):
			set_flag(d)
	super._on_batch_hook(j)
	for i in 3:
		_lit_t = 0.0
		_lit_h = -9.0
		_tick_clock(0.0)
	if j.has("hour"):
		sky.hour = float(j["hour"])
	sky.day = floorf(sim_day)
