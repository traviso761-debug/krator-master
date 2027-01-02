extends "res://xanadu/xa_scene_base.gd"
## THE CITADEL OF EREHWON (2026-12-24): the Sultan of Xanadu's palace, his Pleasure Dome, the household's, the Vizier's house, the bath, the ministries and
## the gardens inside the wall on the bluff. Godot-native, a scene of its own; every place is where the open world has it (citadel/cd_mount.gd sets it
## there). The plan is data (citadel/cd_plan.gd, audited), the water too (cd_water.gd), and the Song on its walls (cd_song.gd); each zone is a builder
## (citadel/cd_z_*.gd) on the citadel's kit (cd_kit.gd, on the Sanctum's). citadel/PLAN.md says why, citadel/README.md how to run and shoot it.
##   godot --path godot res://citadel.tscn                    -- --hour=9.5 --day=3
##   ... -- --zones=decree,talar        build only these       --no-gi  no baked bounce     --rebake  bake again     --try=<zone>=<script>
##   ... -- --shot-batch=<abs>.json     [{"zone", "eye", "at", "fov", "wait", "out", "hour", "day"}]: eye and at in the plan's own metres
##   and a drawing instead of a view: {"cut": "plan"|"floor"|"long"|"cross", "c": [x, y, z], "size", "deep", "bright"} (citadel/tools/draw_section.py lays them out)
##   ... -- --fx-off=fog,ssr,glow,cd_haze an effect left out, for the A/B shot       --no-people  the house empty

const BOUNCE := Color(0.46, 0.41, 0.345)      # what lights a shadow by day besides the sky (linear)
var shade := [1.35, 0.36]                      # how bright it is there, and how much of it is the sky's (at 0.90 and 0.46 every yard was navy at noon)
const Plan := preload("res://citadel/cd_plan.gd")
const Mats := preload("res://citadel/cd_mats.gd")
const Zone := preload("res://citadel/cd_zone.gd")
const Kit := preload("res://citadel/cd_kit.gd")
const Dress := preload("res://citadel/cd_dress.gd")
const Light := preload("res://sanctum/sn_light.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const PROMPT := preload("res://krator/interact_prompt.gd")
const Touch := preload("res://citadel/cd_things.gd")
const Things := preload("res://sanctum/sn_things.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Wares := preload("res://citadel/cd_wares.gd")
const SimLayer := preload("res://citadel/cd_sim_layer.gd")
const People := preload("res://citadel/cd_people.gd")
const Specks := preload("res://citadel/cd_specks.gd")
const Doors := preload("res://citadel/cd_doors.gd")
const Audio := preload("res://citadel/cd_audio.gd")
const Contact := preload("res://citadel/cd_contact.gd")
const Guide := preload("res://citadel/cd_guide.gd")
const Perf := preload("res://citadel/cd_perf.gd")
const WeatherControl := preload("res://krator/weather_control.gd")

const B := "res://citadel/cd_z_"
## the builders, in the order one is likely to come to them. What is not a zone of the plan ("land", "shell_...") is drawn always
const ORDER := ["land", "walls", "shells", "gate", "court", "talar", "decree", "waiting", "feast", "spine", "wheel", "sultan", "divan", "cups", "upper", "tower", "kitchen", "under", "way",
	"dome", "ice", "harem", "sea", "temple", "envoys", "guard", "mint", "seals", "vizier", "bath", "yard", "night", "rills", "forest", "chasm", "bowl", "street"]

## WHAT IS DONE AT THE START, and what the loading screen (krator/load_screen.gd) says meanwhile; the number is how many seconds it took where it was measured. First every
## zone is drawn, then the stuffs they ask for are read, then every zone is made, in the order of ORDER both times (tests/citadel_plan_test.gd sees to it that none is left out).
## Whoever comes by a test or for a picture gets all of it at once, in `_ready`
const LoadScreen := preload("res://krator/load_screen.gd")
const KWarmup := preload("res://krator/kwarmup.gd")
const LOAD_STEPS := [
	["sky", "The sky over the lake, and the giant in it", 2.0],
	["draw land walls shells", "Setting out the hill, the town and the walls", 21.0],
	["draw gate court talar decree waiting feast spine wheel sultan divan cups upper tower", "Setting out the palace", 15.6],
	["draw kitchen under way dome ice harem sea temple envoys guard mint seals vizier bath yard", "Setting out the cellars, the Dome and the houses", 16.0],
	["draw night rills forest chasm bowl street", "Setting out the gardens", 4.5],
	["stuffs", "Stone, lime, lapis, silk, glass and gold", 9.0],
	["raise land walls shells", "The hill, the town and the walls", 6.0],
	["raise gate court talar decree", "The gate, the great court, the porch, the hall", 4.6],
	["raise waiting feast spine", "The waiting rooms, the feast hall, the long passage", 3.8],
	["raise wheel sultan", "The eight rooms round the still water, and the Sultan's over them", 4.8],
	["raise divan cups upper tower", "The council, the library, the guests, the garden on the roof", 4.4],
	["raise kitchen under way", "The kitchens, and what runs under them", 3.4],
	["raise dome ice", "The Pleasure Dome, and its caves of ice", 2.2],
	["raise harem sea temple envoys guard", "The household, the cistern, the temple, the envoys, the guard", 6.4],
	["raise mint seals vizier bath yard", "The treasury, the chancellery, the Vizier, the bath, the yards", 5.6],
	["raise night rills forest chasm bowl street", "The gardens", 4.8],
	["doors", "The doors, painted on both sides", 0.6],
	["you", "You, and what a hand can do here", 0.8],
	["people", "The residents, and what they are at today", 3.0],
	["view", "The first look", 0.4],
	["warm", "Warming the shaders", 1.2],
]
var loading := false             # the place is still being built, behind the loading screen
signal loaded()
var _load_t := 0
var _load_shot := ""             # --load-shot=<png>: the loading screen pictured part way, the first look beside it (<png>.first.png), and then the end
var _quit_after_load := false
var _made := {}                  # id -> [a zone, how long it took to draw]: drawn, and not yet in the scene
var _keys := {}                  # the stuffs they ask for
var _asked := {}                 # and the furniture

var mats: RefCounted = null
var dress: RefCounted = null
var zones := {}                  # id -> cd_zone node
var active := ""
var rooms: Array = []            # the plan's rooms
var _room_idx: RefCounted = null
var boxes := {}                  # id -> AABB of a zone
var frames := {}
var hud: CanvasLayer = null
var touch: Node3D = null         # what a hand can do: [E], [Alt], [Ctrl], the bag, what is read (citadel/cd_things.gd, on the Sanctum's sn_touch.gd)
var picker := KInteract.Picker.new()
var ctx_now := {}
var safe := Vector3.ZERO
var flags := {}
var sim: Node = null             # the residents: where everyone is and what they do there (citadel/cd_sim_layer.gd), and who draws them (citadel/cd_people.gd)
var folk: Node3D = null
var doors: Node3D = null         # and the leaves in every doorway between two rooms (citadel/cd_doors.gd)
var audio: Node3D = null
var sim_day := Plan.DAY          # the residents' clock, the sky's and the lamps'
var sim_hour := Plan.HOUR
var clock_on := true
var _sim_jump_pending := false
var weather_ctl: Node = null
var _cli_weather := "off"
var daylight := {"day": 1.0, "dark": 0.0, "to": Vector3.UP, "sun": Vector3.ONE, "exp": 1.0}
var _opt := {"zones": "", "gi": true, "rebake": false, "try": {}, "people": true}
var env: Environment = null      # what the eye sees by: the sky's own; in the open world one of the citadel's, lent to the sky while one is within (cd_mounted.gd)
var _env := {}
var _title: Label = null
var _subt: Label = null
var _title_t := 0.0
var _seen := {}
var _fixed_zone := ""


func _ready() -> void:
	_load_t = Time.get_ticks_msec()
	_parse_base_cli()
	_options()
	process_priority = 10
	if _wants_load_screen():
		_load_staged()
		return
	for st: Array in LOAD_STEPS:
		_load_step(str(st[0]))


## a loading screen when somebody comes here (this is the tree's own scene, on a real screen; or krator/scene_loader.gd put it in the tree and says so), not for a test or a
## picture, which want everything to stand when `_ready` is through. Off switch: cd_load
func _wants_load_screen() -> bool:
	if DisplayServer.get_name() == "headless" or _shot_path != "" or not _batch_jobs.is_empty() or not KFxSwitch.on("cd_load"):
		return false
	if OS.get_cmdline_args().has("--script") or OS.get_cmdline_args().has("-s"):
		return false
	return get_tree().current_scene == self or bool(get_meta("krator_staged_load", false))


func _load_staged() -> void:
	loading = true
	set_process(false)
	set_physics_process(false)
	set_process_input(false)
	set_process_unhandled_input(false)
	var ls := LoadScreen.new()
	ls.title = "The Citadel of Erehwon"
	add_child(ls)
	ls.setup(LOAD_STEPS)
	await get_tree().process_frame
	var warm_on := not OS.get_cmdline_user_args().has("--no-warmup")
	for i in LOAD_STEPS.size():
		var w := str((LOAD_STEPS[i] as Array)[0]).split(" ")
		if w[0] == "warm" and not warm_on:
			ls.begin(i)
			ls.done(i, 0)
			continue
		ls.begin(i)
		await get_tree().process_frame
		var t := Time.get_ticks_msec()
		if w[0] == "warm":
			var wu: Node = KWarmup.warm(self, self, {"screen": ls, "step": i})
			await wu.finished
		elif w.size() == 1:
			_load_step(w[0])
		else:
			var frame_t := Time.get_ticks_msec()
			for j in range(1, w.size()):      # batch quick sub-24ms zones together, updating the bar smoothly
				_load_step(w[0] + " " + w[j])
				ls.progress(i, float(j) / (w.size() - 1))
				if Time.get_ticks_msec() - frame_t >= 24 or j == w.size() - 1:
					await get_tree().process_frame
					frame_t = Time.get_ticks_msec()
		ls.done(i, Time.get_ticks_msec() - t)
		if _load_shot != "" and i == LOAD_STEPS.size() / 2:
			await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(_load_shot)
	await get_tree().process_frame
	ls.finish()
	loading = false
	if audio != null:
		audio.call("hush", false)
	set_process(true)
	set_physics_process(true)
	set_process_input(true)
	set_process_unhandled_input(true)
	loaded.emit()
	if _load_shot != "" or _quit_after_load or OS.get_cmdline_user_args().has("--quit-after-load"):
		if _load_shot != "":
			for q in 16:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(_load_shot + ".first.png")
			print("[load] first look pictured: %s (total %d ms)" % [_load_shot + ".first.png", Time.get_ticks_msec() - _load_t])
		preload("res://krator/kworkers.gd").request_cancel()
		if mats != null:
			mats.call("stop_cooking")
		set_process(false)
		set_physics_process(false)
		get_tree().quit(0)


func _load_step(id: String) -> void:
	var w := id.split(" ")
	match w[0]:
		"sky":
			_load_sky()
			_reckon()
			_blank()
		"draw":
			for q: String in w.slice(1):
				_draw_zone(q)
		"stuffs":
			_fetch()
		"raise":
			for q: String in w.slice(1):
				_raise_zone(q)
		"doors":
			if doors != null:
				doors.call("hang", mats)
			_blank()
			print("CITADEL built in %d ms (%d parts with simpler versions, made in %d ms; %d still shadows)" % [Time.get_ticks_msec() - _load_t, Kit.spent[0], Kit.spent[1], Zone.twins])
			_tick_day(0.0, true)
		"you":
			_setup_player_and_camera()
			_mend(true)
			SnWalker.round_foot(walker)
			cam.near = 0.08
			cam.cull_mask = 0xFFFFF
			cam.fov = 70.0
			_setup_standard_hud([])
			_setup_clock_and_weather_ui()
			if KFxSwitch.on("cd_guide") and _batch_jobs.is_empty() and DisplayServer.get_name() != "headless":      # the map, and every room by its name
				var guide := Guide.new()
				add_child(guide)
				guide.setup(self, ui)
			_setup_hands()
		"people":
			_build_sim()
			_setup_sound()
			if loading and audio != null:      # (one is nowhere yet; it begins with the first look)
				audio.call("hush", true)
		"warm":
			pass
		"view":
			_load_view()


func _load_sky() -> void:
	if _cli_day >= 0.0:
		sim_day = floorf(_cli_day)
	if _cli_hour >= 0.0:
		sim_hour = _cli_hour
	_fine(true)
	_setup_sky_and_roots(Plan.SITE_PX, 1.0, sim_hour, 260.0)
	clock_rate = 1.0 if (clock_on and _batch_jobs.is_empty() and _shot_path == "") else 0.0
	clock_on = clock_rate > 0.0
	sky.cover = 0.56      # real high-valley clouds in the sky (the shared base starts at 0.18, which is bare blue)
	if KFxSwitch.on("cd_haze") and sky.preset is Dictionary and (sky.preset as Dictionary).get("air") is Dictionary:      # a high valley over a lake: at a mile the air is something one sees (in a room it is nothing)
		(sky.preset["air"] as Dictionary)["fogDensity"] = 0.00072
		sky._constants()
	sky._update()
	_soft_ring()
	if KFxSwitch.on("cd_keen"):      # (a carpet or a floor seen along its length: four samples smeared its pattern into streaks a few steps away)
		get_viewport().anisotropic_filtering_level = Viewport.ANISOTROPY_16X
	sky.day = sim_day
	sky.hour = sim_hour
	env = sky.env
	_setup_environment()
	RenderingServer.environment_set_volumetric_fog_filter_active(true)
	RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 50.0, 300.0)


func _load_view() -> void:
	var first := _start()
	if _cli_walk.x == INF:
		_cli_walk = Vector2((first[0] as Vector3).x, (first[0] as Vector3).z)
	_apply_cli_view_or_batch(_cli_walk, float(first[1]))
	if _batch_jobs.is_empty() and not _cli_has_eye:
		_place_walker((first[0] as Vector3).x, (first[0] as Vector3).z, (first[0] as Vector3).y)
	safe = walker.global_position
	_enter(_zone_at(eye_at() if not walk_mode else here(walker.global_position) + Vector3(0, 1.0, 0)), true)
	print("CITADEL ready in %d ms: %s" % [Time.get_ticks_msec() - _load_t, str(stats.get("citadel", {}))])
	if _batch_jobs.is_empty() and _shot_path == "" and _load_shot == "" and not _quit_after_load and DisplayServer.get_name() != "headless":
		mats.call("cook_rest")


## what was asked for on the command line
func _options() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--zones="):
			_opt["zones"] = a.get_slice("=", 1)
		elif a == "--no-gi":
			_opt["gi"] = false
		elif a == "--rebake":
			_opt["rebake"] = true
		elif a == "--no-people":
			_opt["people"] = false
		elif a.begins_with("--load-shot="):
			_load_shot = a.get_slice("=", 1)
		elif a == "--quit-after-load":
			_quit_after_load = true
		elif a.begins_with("--weather="):
			_cli_weather = a.get_slice("=", 1)
		elif a.begins_with("--try="):
			_opt["try"][a.get_slice("=", 1)] = a.get_slice("=", 2)


## the plan's frames, its rooms, a box round each zone; and the shelves of stuffs and of furniture, empty as yet
func _reckon() -> void:
	for id: String in Plan.ZONES:
		frames[id] = Plan.frame(id)
	rooms = Plan.rooms()
	_room_idx = Perf.RoomIndex.new()
	_room_idx.build(rooms)
	for r: Dictionary in rooms:
		var lo := float(r["y"]) - float(r.get("deep", 0.0))
		var b := AABB(Vector3((r["poly"][0] as Vector2).x, lo, (r["poly"][0] as Vector2).y), Vector3(0, float(r["h"]) + float(r.get("deep", 0.0)), 0))
		for p: Vector2 in Plan.corners(r):
			b = b.expand(Vector3(p.x, lo, p.y))
		boxes[r["zone"]] = (boxes[r["zone"]] as AABB).merge(b) if boxes.has(r["zone"]) else b
	mats = Mats.new()
	dress = Dress.new(mats)
	Things.data = "res://citadel/things.json"
	Things.thin = PackedStringArray(["wa.", "cau.", "worn", "shade", "blind", "void", "stain", "soot"])


func _setup_clock_and_weather_ui() -> void:
	if ui != null:
		ui.hour_changed.connect(_on_ui_hour_changed)
		ui.clock_rate_selected.connect(_on_ui_clock_rate_selected)
	var wx_row: HBoxContainer = null
	if ui != null and ui.left_body != null:
		wx_row = HBoxContainer.new()
		wx_row.name = "WeatherRow"
		wx_row.add_theme_constant_override("separation", 6)
		ui.left_body.add_child(wx_row)
		if ui.left_body.get_child_count() >= 2:
			ui.left_body.move_child(wx_row, ui.left_body.get_child_count() - 2)
	weather_ctl = WeatherControl.make({
		"sky": sky,
		"cam": cam,
		"env": env,
		"ui_parent": ui,
		"ui_row": wx_row,
		"biome": "xanadu",
		"station": {"name": "The Citadel of Erehwon", "summary": "1.71 atm, Cfb"},
		"seed": 404,
		"mode": _cli_weather,
		"ground_fn": _weather_ground_at,
	})
	add_child(weather_ctl)
	var pick := weather_ctl.get("_ui_pick") as OptionButton
	if pick != null:
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		KratorHostUI._style_btn(pick)
	var box := weather_ctl.get("_ui_box") as HBoxContainer
	if box != null:
		box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box.add_theme_constant_override("separation", 6)
		if box.get_child_count() > 0 and box.get_child(0) is Label:
			var lb := box.get_child(0) as Label
			lb.text = "Weather (N):"
			lb.add_theme_font_size_override("font_size", 11)
			lb.add_theme_color_override("font_color", Color(0.76, 0.68, 0.53))
	if ui != null:
		ui.register_shortcut("weather_cycle", "World, Layers & UI", "Cycle Weather Mode (Shift+N: all)", "N", KEY_N, _cycle_weather_ui, false, false)


func _cycle_weather_ui() -> void:
	if weather_ctl != null:
		weather_ctl.call("cycle", 1, false)


func _weather_ground_at(gx: float, gz: float) -> float:
	var ref_y := (eye_at().y if cam != null else 20.0) + 40.0
	var fy := floor_under(Vector3(gx, ref_y, gz), 220.0)
	return fy if fy < 99999.0 else 0.0


func _on_ui_hour_changed(h: float) -> void:
	sim_hour = fposmod(h, 24.0)
	if sky != null:
		sky.hour = sim_hour
	_sim_jump_pending = true
	_tick_day(0.0, true)


func _on_ui_clock_rate_selected(rv: float) -> void:
	clock_rate = maxf(0.0, rv)
	clock_on = clock_rate > 0.0


func _game_sec_per_s() -> float:
	if not clock_on or clock_rate <= 0.0:
		return 0.0
	if is_equal_approx(clock_rate, 1.0):
		return KGamePace.game_min_per_s() * 60.0
	return clock_rate


## the line that says what [E] would do, the names of the places, and the hand itself
func _setup_hands() -> void:
	hud = PROMPT.new()
	add_child(hud)
	_setup_title()
	touch = Touch.new()
	add_child(touch)
	touch.call("setup", self)
	picker.add("citadel", func(c: Dictionary) -> Array: return touch.call("offers", c))


## (there is no one ground here, but floors above one another: whoever asks this gets the depth below which nobody flies or falls. Only the line in the panel that says how high
## the eye is over the ground is told of the floor under it: `_process`)
var _told := -400.0
var _under := INF
func height_at(_x: float, _z: float) -> float:
	return _told


## the floor under a point, as a body would stand on it; INF: none within `far`
func floor_under(p: Vector3, far := 500.0) -> float:
	if walker == null or not is_inside_tree():
		return INF
	var q := PhysicsRayQueryParameters3D.create(there(p), there(p) - Vector3(0, far, 0), walker.collision_mask & ~People.SOLID, [walker.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return INF if hit.is_empty() else here(hit["position"]).y


## (where no height is given: the floor under the eye, or the highest there is, or where one last stood)
func _place_walker(x: float, z: float, y_override: float = INF) -> void:
	var y := y_override
	if y > 999999.0:
		var p := here(Vector3(x, cam.global_position.y + 0.2 if cam != null else 0.0, z))
		y = floor_under(p)
		if y == INF:
			y = floor_under(Vector3(p.x, 90.0, p.z))
		if y == INF:
			super(safe.x, safe.z, safe.y)
			return
		y = there(Vector3(p.x, y + 0.03, p.z)).y
	super(x, z, y)


# ------------------------------------------------------------------ where it stands
## Alone, the scene's zero is the world's. In the open world (citadel/cd_mount.gd) it is a gate on a hill over a lake, and it moves whenever the world shifts its origin. All
## the citadel's own reckoning is in the plan's metres, which are this node's own; only what the engine is asked, and what stands before the camera, is in the world's.
## (Shifted, never turned: the mount refuses a turned place, since a turn would be one for `yaw` as well)
func here(p: Vector3) -> Vector3:
	return p - global_position


func there(p: Vector3) -> Vector3:
	return p + global_position


## where one looks from
func eye_at() -> Vector3:
	return here(cam.global_position)


# ------------------------------------------------------------------ the zones
func _want(id: String) -> bool:
	var s: String = _opt["zones"]
	return s == "" or (id in s.split(","))


func _blank() -> void:
	_made = {}
	_keys = {}
	_asked = {}


## every zone drawn by its builder, and all the stuffs and furniture they ask for fetched: id -> [the zone, how long it took]
func _draw_zones() -> Dictionary:
	_blank()
	for id: String in ORDER:
		_draw_zone(id)
	_fetch()
	var made := _made
	_blank()
	return made


func _draw_zone(id: String) -> void:
	if _made.is_empty():
		Doors.Rooms.cut_doors.clear()
	var path: String = (_opt["try"] as Dictionary).get(id, B + id + ".gd")
	if not _want(id) or not ResourceLoader.exists(path):
		return
	var t := Time.get_ticks_msec()
	var z: Node3D = Zone.new()
	z.call("setup", id, frames.get(id, Transform3D.IDENTITY), mats, self, int((Plan.ZONES.get(id, {}) as Dictionary).get("bit", 0)))
	interiors_root.add_child(z)
	(load(path) as Script).call("build", z)
	for kit: RefCounted in [z.get("k")] + (z.get("more") as Array).map(func(m: Dictionary) -> RefCounted: return m["kit"]):
		for q: String in kit.get("bufs"):
			_keys[q] = true
		for p: String in kit.get("parts"):
			for q: String in (kit.get("parts")[p] as RefCounted).get("bufs"):
				_keys[q] = true
	for c: Dictionary in z.get("k").get("cols"):
		if (c["xf"] as Transform3D).basis.determinant() < 0.0:
			push_warning("citadel: %s: a collider seen in a mirror at %s" % [id, str((c["xf"] as Transform3D).origin)])
	for q: String in (z.get("wants") as Array):
		_keys[q] = true
	for q: Dictionary in (z.get("props") as Array):
		if not Wares.SWAP.has(q["key"]):      # (chests and cabinets are our own: they open)
			_asked[q["key"]] = true
	_made[id] = [z, Time.get_ticks_msec() - t]


## what all of them ask for: the catalogue's furniture, the stuffs, and the doors between them
func _fetch() -> void:
	var t := Time.get_ticks_msec()
	dress.call("fetch", _asked.keys())
	for id: String in _made:
		for q: Dictionary in (_made[id][0].get("props") as Array):
			for g: String in ([] if Wares.SWAP.has(q["key"]) else dress.call("wears", q["key"], q["pal"])):
				_keys[g] = true
	Goods.materials(mats)
	for q: String in Wares.keys():
		_keys[q] = true
	if KFxSwitch.on("cd_doors"):
		doors = Doors.new()
		interiors_root.add_child(doors)
		var by := {}
		for id: String in _made:
			by[id] = _made[id][0]
		for q: String in doors.call("plan", self, by):
			_keys[q] = true
	mats.call("load_all", _keys.keys())
	print("CITADEL %d stuffs read in %d ms; missing %s; furniture missing %s" % [_keys.size(), Time.get_ticks_msec() - t, str(mats.get("missing")), str(dress.get("missing"))])


func _raise_zone(id: String) -> void:
	if not _made.has(id):
		return
	var t := Time.get_ticks_msec()
	_make_zone(_made[id][0])
	_count_zone(id, _made[id][0], _made[id][1], Time.get_ticks_msec() - t, _light_zone(id, _made[id][0]))
	if loading:      # (put away until one is there: with an eye in the scene all of it would be drawn behind the loading screen, every frame)
		(_made[id][0] as Node3D).visible = false


## what the builder drew becomes meshes, bodies, lamps and things
func _make_zone(z: Node3D) -> void:
	Touch.dress(z)
	z.call("finish", town_root)
	_place_figures(z)
	_place_props(z)
	if KFxSwitch.on("cd_contact"):
		z.set_meta("contact", Contact.lay(z))


## and has the light its lamps and windows throw back, baked or out of the store (it must be in the scene for that). Its name for the log
func _light_zone(id: String, z: Node3D) -> String:
	var how := ""
	if _opt["gi"] and RenderingServer.get_rendering_device() != null:
		z.call("choose")
		var gs: Array = []
		if not (z.get("gi_spec") as Dictionary).is_empty():
			gs.append(z.get("gi_spec"))
		gs.append_array(z.get("gi_more") as Array)
		if not gs.is_empty():
			var pool := KFxSwitch.on("cd_gi_pool")
			var all_ready := not bool(_opt["rebake"])
			var paths: Array = []
			for i in gs.size():
				var p := Light.DIR + Light.key_of(z, gs[i], i) + ".res"
				paths.append(p)
				if not FileAccess.file_exists(p) or FileAccess.get_size(p) < 256:
					all_ready = false
			if pool and all_ready:
				how = "kept"
				for i in gs.size():
					var g: Dictionary = gs[i]
					var nm := "GI" if i == 0 else "GI%d" % (i + 1)
					var v: VoxelGI = z.get_node_or_null(nm)
					if v == null:
						v = VoxelGI.new()
						v.name = nm
						v.transform = Transform3D(Basis(Vector3.UP, float(g.get("yaw", 0.0))), g["c"])
						v.size = g["s"]
						v.subdiv = g["sub"]
						v.visible = false
						z.add_child(v)
						if i == 0:
							z.set("gi", v)
					v.set_meta("gi_path", paths[i])
					v.set_meta("gi_cfg", g)
					v.set_meta("gi_zone", z)
				z.set_meta("gis", z.find_children("*", "VoxelGI", false, false))
			else:
				z.call("plain", true)
				how = Light.bake(z, _opt["rebake"])
				z.call("plain", false)
				var gis := z.find_children("*", "VoxelGI", false, false)
				z.set_meta("gis", gis)
				for i in mini(gis.size(), gs.size()):
					var v := gis[i] as VoxelGI
					v.set_meta("gi_path", Light.DIR + Light.key_of(z, gs[i], i) + ".res")
					v.set_meta("gi_cfg", gs[i])
					v.set_meta("gi_zone", z)
					if pool:
						v.visible = false
						v.data = null
					elif KFxSwitch.on("cd_trim"):
						_trim(v)
	zones[id] = z
	for p: ReflectionProbe in (z.get("probes") as Array):
		p.visible = false
	take(z.get("probes"))
	return how


func _count_zone(id: String, z: Node3D, drawn: int, made: int, how: String) -> void:
	var st: Dictionary = z.get("stats")
	var tot: Dictionary = stats.get_or_add("citadel", {"tris": 0, "meshes": 0, "parts": 0, "cols": 0})
	for q: String in tot:
		tot[q] += int(st.get(q, 0))
	print("  %s: %d ms drawn, %d ms made; %d tris, %d meshes, %d parts, %d colliders, %d lamps, %d pieces; light %s" % [id, drawn, made, st["tris"], st["meshes"], st["parts"], st["cols"], (z.get("lamps") as Array).size(),
		(z.get("props") as Array).size(), how])


## a box of bounced light reaches further than was asked: the engine rounds its shorter sides up to a half, a quarter, an eighth of the longest, toward +x, +y and +z, and
## whatever stands there under the sky takes the lamplight of the rooms (gi_mode "disabled" only keeps a thing out of the bake, not out of the light). Here its cells are
## cut back to what was asked for
func _trim(v: VoxelGI) -> void:
	var d := v.data
	if d == null:
		return
	var raw: Dictionary = d.get("_data")
	var n := Vector3i(raw["octree_size"] as Vector3)
	var cell := maxf(v.size.x, maxf(v.size.y, v.size.z)) / maxi(n.x, maxi(n.y, n.z))
	var m := Vector3i.ZERO
	for i in 3:
		m[i] = clampi(ceili(v.size[i] / cell / 4.0 - 0.2) * 4, 4, n[i])      # (by fours, so that its coarser copies still lie on the finer)
	if m == n or not raw.has("octree_df_png"):
		return
	var im := Image.new()
	im.load_png_from_buffer(raw["octree_df_png"])
	im.convert(Image.FORMAT_L8)
	var df := im.get_data()
	if df.size() != n.x * n.y * n.z:
		return
	var cut := PackedByteArray()
	for q in m.z:
		for r in m.y:
			var o := (q * n.y + r) * n.x
			cut.append_array(df.slice(o, o + m.x))
	d.allocate(d.get_to_cell_xform(), d.get_bounds(), Vector3(m), d.get_octree_cells(), d.get_data_cells(), cut, d.get_level_counts())


## models of their own (a great prayer wheel, a statue): at the height the builder gives, on their zone's layer
func _place_figures(z: Node3D) -> void:
	for f: Dictionary in (z.get("figures") as Array):
		var path: String = f["glb"]
		if not FileAccess.file_exists(path) or FileAccess.open(path, FileAccess.READ).get_length() < 2048:
			(stats.get_or_add("missing_models", []) as Array).append(path)
			continue
		var n := place_runtime_glb(z, path, "F_" + path.get_file().get_basename(), Vector3.ZERO, 0.0, 1.0, Vector3.ZERO)
		if n == null:
			continue
		var box := _bounds(n)
		var s := float(f["h"]) / maxf(box.size.y, 0.01) if float(f["h"]) > 0.0 else 1.0
		n.transform = Transform3D(Basis(Vector3.UP, float(f["ry"])).scaled(Vector3.ONE * s), (f["p"] as Vector3) - Vector3(0, box.position.y * s, 0))
		for g: Node in n.find_children("*", "GeometryInstance3D", true, false):
			(g as GeometryInstance3D).layers = z.call("layers")
			(g as GeometryInstance3D).gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		f["node"] = n


## the catalogue's pieces: one MultiMesh for all of a kind in a zone, a box of the piece's own size to walk round
func _place_props(z: Node3D) -> void:
	var by := {}
	for q: Dictionary in (z.get("props") as Array):
		(by.get_or_add([q["key"], str(q["pal"]), Kit.side_of(z.get("cut"), q["p"])], []) as Array).append(q)
	for kt: Array in by:
		var key: String = kt[0]
		var qs: Array = by[kt]
		var xfs: Array = qs.map(func(q: Dictionary) -> Transform3D: return Transform3D(Basis(Vector3.UP, float(q["ry"])).scaled(Vector3.ONE * float(q["s"])), q["p"]))
		var mt: Dictionary = dress.call("meta", key)
		if mt.is_empty():
			continue
		var b: Array = mt.get("bounds", [-0.4, 0, -0.4, 0.4, 1, 0.4])
		var lo := Vector3(b[0], b[1], b[2])
		var hi := Vector3(b[3], b[4], b[5])
		for q: Array in dress.call("mesh", key, qs[0]["pal"]):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = q[0]
			mm.instance_count = xfs.size()
			for i in xfs.size():
				mm.set_instance_transform(i, xfs[i])
			var mi := MultiMeshInstance3D.new()
			mi.name = "C_" + key + ("" if q[1] else "_lit")
			mi.multimesh = mm
			mi.layers = z.call("layers")
			mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			if not q[1]:
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.visibility_range_end = 45.0 + (hi - lo).length() * 16.0
			mi.set_meta("key", "maho")
			mi.set_meta("piece", key)
			if DisplayServer.get_name() == "headless":
				mi.set_meta("xfs", xfs)
			z.add_child(mi)
		if str(mt.get("anchor", "floor")) != "floor" or (hi.y - lo.y) < 0.2:
			continue
		for i in xfs.size():
			if float(qs[i].get("y0", 0.0)) > 0.0 or qs[i].get("free", false):
				continue
			var xf: Transform3D = xfs[i]
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = (hi - lo) * xf.basis.get_scale()
			cs.shape = sh
			cs.transform = Transform3D(xf.basis.orthonormalized(), xf * ((lo + hi) * 0.5))
			(z.get("body") as Node).add_child(cs)


static func _bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for g: Node in n.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var p: Node = g
		while p != null and p != n:
			t = (p as Node3D).transform * t if p is Node3D else t
			p = p.get_parent()
		var b := t * (g as MeshInstance3D).get_aabb()
		out = b if first else out.merge(b)
		first = false
	return out


# ------------------------------------------------------------------ the day
## the sky's hour is the residents'. What follows it: the light behind the stained glass, the lamps, the sun's pictures on the floors
var _day_t := 0.0
var _day_h := -99.0
func _tick_day(dt: float, now := false) -> void:
	var gsec := _game_sec_per_s()
	if gsec > 0.0 and not now:
		sim_hour += dt * gsec / 3600.0
		while sim_hour >= 24.0:
			sim_hour -= 24.0
			sim_day += 1.0
		if sky != null:
			sky.hour = sim_hour
			sky.day = sim_day
			sky._update()
	_day_t -= dt
	var h := sim_day * 24.0 + sim_hour
	var fast_step := gsec >= 59.0 and absf(h - _day_h) >= 0.03
	if not now and not fast_step and (_day_t > 0.0 or absf(h - _day_h) < 0.008):
		return
	_day_t = 0.2
	_day_h = h
	if sky != null:
		sky.hour = sim_hour
		sky.day = sim_day
		sky._update()
	_by_the_sky()


## the lamps, the glass, the sun on the floors and what the eye is told of the day, after the sky as it now is
func _by_the_sky() -> void:
	var L: Dictionary = sky.look_now
	var s: Dictionary = sky.state
	var c: Color = sky.sun.light_color
	var sun: float = sky.sun.light_energy
	_two_shadows(sun)
	var night := clampf(float(L["night"]), 0.0, 1.0)
	var to: Vector3 = s["sunDir"]
	var bright := clampf(sun / SUN_FULL, 0.0, 1.2)
	var day := clampf(0.28 * (1.0 - night) + 0.72 * bright, 0.0, 1.1) if to.y > -0.1 else 0.0
	day = maxf(day, 0.02 * night)
	var dark := smoothstep(0.42, 0.12, day)
	daylight = {"day": day, "dark": dark, "to": to, "sun": Vector3(c.r, c.g, c.b) * bright, "exp": sky.env.tonemap_exposure, "night": night, "tint": Color(1, 1, 1).lerp(c, 0.5), "amb": sky.env.ambient_light_color, "air": sky.env.ambient_light_sky_contribution}
	RenderingServer.global_shader_parameter_set("cd_sun", Vector3(c.r, c.g, c.b) * bright)
	mats.call("daylight", Vector3(1.0, 0.98, 0.94).lerp(Vector3(c.r, c.g, c.b), 0.5) * day * 1.0 + Vector3(0.010, 0.016, 0.030) * night)
	for id: String in zones:
		var z: Node3D = zones[id]
		z.call("hour", day, dark, daylight["tint"])
		if z.visible:
			z.call("sun_at", to, bright, c)
	_stop_down()

const SUN_FULL := 2.2      # (the sky's own number at noon on the first day)


## The giant's ring is seen nearly edge on from here, a few pixels high and each of its gaps less than one, and looked up once for a pixel it had teeth like a saw. Here the
## sky's own code looks six times, one below the other. (Only in this scene's copy: the file is made by godot/tools/atmos_sky.js and serves every world.)
func _soft_ring() -> void:
	const INC := "#include \"res://shaders/atmos_sky.gdshaderinc\""
	const ONE := "vec4 r=atmSkyRing(d,tG,g.a>0.5);"
	const SIX := "vec4 r=vec4(0.0);{vec3 ax=normalize(uRingN-d*dot(d,uRingN)+vec3(1e-7));for(int j=0;j<6;j++){vec4 q=atmSkyRing(normalize(d+ax*uPixAng*(float(j)-2.5)*0.25),tG,g.a>0.5);r+=vec4(q.rgb*q.a,q.a);}if(r.a>0.0)r=vec4(r.rgb/r.a,r.a/6.0);}"
	if not KFxSwitch.on("cd_ring") or sky.mat == null:
		return
	var from: Shader = sky.mat.shader
	var inc := load("res://shaders/atmos_sky.gdshaderinc") as ShaderInclude
	if from == null or inc == null or from.code.count(INC) != 1 or inc.code.count(ONE) != 1:
		push_warning("citadel: the sky's code has changed, and its ring is drawn as it was")
		return
	var own := Shader.new()
	own.code = from.code.replace(INC, inc.code.replace(ONE, SIX))
	sky.mat.shader = own


## The sky gives the giant's light no shadow, and so by night it came through every wall and roof. Here it has one, and the sun puts its own away while it is down (at most
## times one map is drawn, during an eclipse two). Off switch: cd_giant.
func _two_shadows(sun: float) -> void:
	var by_night: DirectionalLight3D = sky.shine
	if not Perf.sun_allowed(active, Perf.any_outdoor_visible(zones), not _cut.is_empty()):
		by_night.visible = false
		by_night.shadow_enabled = false
		sky.sun.visible = false
		sky.sun.shadow_enabled = false
		return
	sky.sun.visible = true
	by_night.visible = true
	var on: bool = by_night.light_energy > 0.02 and KFxSwitch.on("cd_giant")
	if on and not by_night.shadow_enabled:
		for q: String in ["directional_shadow_mode", "directional_shadow_max_distance", "directional_shadow_fade_start", "directional_shadow_split_1", "directional_shadow_blend_splits",
				"shadow_bias", "shadow_normal_bias", "shadow_blur", "light_angular_distance"]:
			by_night.set(q, sky.sun.get(q))
	by_night.shadow_enabled = on
	sky.sun.shadow_enabled = sun > 0.004


# ------------------------------------------------------------------ the eye and the air
func _setup_environment() -> void:
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 8.0
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 1.8
	env.ssao_power = 1.4
	env.ssao_light_affect = 0.1
	env.ssr_enabled = KFxSwitch.on("ssr")
	env.ssr_max_steps = 96
	Perf.tune_environment(env)
	env.ssr_fade_in = 0.0      # (else the probe's bright ceiling shines out from under whatever stands on a polished floor)
	env.ssr_fade_out = 2.0
	env.ssr_depth_tolerance = 0.4
	env.glow_enabled = KFxSwitch.on("glow")
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.15
	env.glow_hdr_scale = 1.6
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.volumetric_fog_enabled = KFxSwitch.on("fog")
	env.volumetric_fog_length = 90.0
	env.volumetric_fog_detail_spread = 1.6
	env.volumetric_fog_anisotropy = 0.35
	env.volumetric_fog_emission_energy = 0.0
	env.volumetric_fog_gi_inject = 0.4
	env.volumetric_fog_ambient_inject = 0.0
	env.volumetric_fog_temporal_reprojection_enabled = true
	env.volumetric_fog_temporal_reprojection_amount = FOG_KEEP
	env.adjustment_enabled = true
	var sober := KFxSwitch.on("cd_sober")
	var full := KFxSwitch.on("cd_full")      # (AgX takes a tenth of every strong colour's strength: it is given back)
	env.adjustment_contrast = 1.06 if sober else 1.05
	env.adjustment_saturation = 1.16 if sober and full else 1.0 if sober else 1.10
	if KFxSwitch.on("cd_ramp"):      # the same strength in the middle by a curve instead: turned about the middle, everything under seven parts in 255 went to nothing, and the
		var g := Gradient.new()                          # earth of a bed in the shade was a hole
		g.offsets = PackedFloat32Array(range(33).map(func(j: int) -> float: return j / 32.0))
		g.colors = PackedColorArray(range(33).map(func(j: int) -> Color:
			var y := j / 32.0 - 0.07 * sin(TAU * j / 32.0) / TAU
			return Color(y, y, y)))
		var t := GradientTexture1D.new()
		t.width = 1024
		t.use_hdr = true
		t.gradient = g
		env.adjustment_contrast = 1.0
		env.adjustment_color_correction = t
	_mend(true)


## pixels that came out without a colour are mended before the glow makes white balls of them (cd_specks.gd). An eye that already has effects of somebody else's keeps those
var _mender: Compositor
func _mend(on: bool) -> void:
	if cam == null:
		return
	if on and cam.compositor == null and KFxSwitch.on("cd_specks") and RenderingServer.get_rendering_device() != null:
		_mender = Compositor.new()
		var l: Array[CompositorEffect] = [Specks.new()]
		_mender.compositor_effects = l
		cam.compositor = _mender
	elif not on and _mender != null and cam.compositor == _mender:
		cam.compositor = null


func _spec(id: String) -> Dictionary:
	return (zones[id] as Node3D).get("spec") if zones.has(id) else {}


func _enter(id: String, now := false) -> void:
	if id == "" or not zones.has(id) or id == active:
		return
	active = id
	var sp := _spec(id)
	_show_neighbours(eye_at())
	_set_air(sp, 1.0 if now else 0.0)
	if audio != null:
		audio.call("enter", id)
	if touch != null:
		touch.call("entered", id)
	if not _seen.has(id) and str(sp.get("title", "")) != "":
		_seen[id] = true
		_show_title(str(sp.get("title", id)), str(sp.get("sub", "")))


## what is drawn: all that has no roof (unless one is under the ground), the zone one is in, those it sees, and any other whose box is near enough to be
## looked into (`far`: a room with a great door can be seen from farther off)
const DEEP := ["sea", "ice", "under", "kitchen", "way"]
func _show_neighbours(eye: Vector3) -> void:
	var sp := _spec(active)
	var sees: Array = sp.get("sees", [])
	var inside := not bool(sp.get("out", false))
	var buried := active in DEEP and not bool(sp.get("open", false))
	var enclosed := (active in Perf.NO_SHELLS) and not bool(sp.get("open", false))
	var stairs := _on_a_stair(eye)
	var by_door: Dictionary = doors.call("through", active, sees, eye) if doors != null and _cut.is_empty() else {}
	for id: String in zones:
		var on := id == active or id in sees or id in stairs or not _cut.is_empty()      # (a drawing shows whatever has been loaded)
		if not on and id == "land":
			on = not buried and not enclosed
		if not on:
			var q := _spec(id)
			var out: bool = q.get("out", not Plan.ZONES.has(id))
			if out:
				on = (not buried and not (enclosed and id == "shells")) or id in sees
			elif id in DEEP:
				on = false
			elif boxes.has(id):
				var d := (eye - (boxes[id] as AABB).get_center()).abs() - (boxes[id] as AABB).size * 0.5
				on = not inside and not buried and d.max(Vector3.ZERO).length() < float(q.get("far", 12.0))
		if by_door.has(id) and not id in stairs:      # (one looks through a door that is open, and does not look through one that is shut)
			on = by_door[id]
		var z: Node3D = zones[id]
		if on and not z.visible:
			_sort = SORT_AFTER
			z.visible = true
			z.call("sun_at", daylight["to"], (daylight["sun"] as Vector3).length() / 1.7, sky.sun.light_color)
		elif not on:
			z.visible = false
	var roofed: bool = zones.has("shells") and (zones["shells"] as Node3D).visible and KFxSwitch.on("cd_shade")
	for id: String in zones:      # a room's sun-blocker is for whoever stands in the room. From without the real roofs throw the shadow, and some of the sheets lie a hand
		var sh := (zones[id] as Node3D).get_node_or_null("Shade") as Node3D      # above them: a roof lay in the shadow of nothing, and only as far as the near cascade goes
		if sh != null:
			sh.visible = id == active or not roofed
	_nearest_light(eye)
	for id: String in zones:      # ... and what stands for a zone while it is put away
		for q: String in (zones[id].get("stands") as Dictionary):
			((zones[id].get("stands") as Dictionary)[q] as Node3D).visible = not (zones.has(q) and (zones[q] as Node3D).visible)


## two zones that a stair joins are both drawn while somebody is on it: whichever of them one is in, the other is what one would look into
const STAIR := Vector2(9.0, 7.5)      # (so near it on the plan, and so near the other end's floor)
var _stairs := {}
func _on_a_stair(eye: Vector3) -> Array:
	if not KFxSwitch.on("cd_stairs"):
		return []
	if _stairs.is_empty():
		var by: Dictionary = Plan.by_id(rooms)
		for l: Array in Plan.LINKS:
			if str(l[6]) in ["stair", "spiral", "ramp"] and by.has(l[0]) and by.has(l[1]) and by[l[0]]["zone"] != by[l[1]]["zone"]:
				for q: Array in [[l[0], l[1]], [l[1], l[0]]]:
					var id := str(by[q[0]]["zone"])
					if not _stairs.has(id):
						_stairs[id] = []
					(_stairs[id] as Array).append([str(by[q[1]]["zone"]), Vector3(float(l[2]), float(by[q[1]]["y"]) + 1.6, float(l[3]))])
	var out: Array = []
	for q: Array in _stairs.get(active, []):
		var d := eye - (q[1] as Vector3)
		var more := 1.5 if zones.has(q[0]) and (zones[q[0]] as Node3D).visible else 0.0
		if Vector2(d.x, d.z).length() < STAIR.x + more and absf(d.y) < STAIR.y + more:
			out.append(q[0])
	return out


## the engine takes eight boxes of bounced light into a picture and drops the rest as it likes: here the rooms one stands in come first, then what is nearest.
## Only GI_KEEP boxes keep their 3D voxel textures mounted on the card at once (all ~100 boxes together were 11.4 GB of VRAM and lost the device on 8 GB cards).
const BOXES := 8
const GI_KEEP := 10
var _gi_live: Array = []
var _gi_mul := 1.0


func _mount_gi(v: VoxelGI) -> void:
	if v == null or not is_instance_valid(v):
		return
	var idx := _gi_live.find(v)
	if idx >= 0:
		_gi_live.remove_at(idx)
	if v.data != null:
		_gi_live.append(v)
		return
	var p: String = str(v.get_meta("gi_path", ""))
	var g: Dictionary = v.get_meta("gi_cfg", {})
	if p == "" or g.is_empty():
		return
	var d: VoxelGIData = null
	if FileAccess.file_exists(p):
		d = ResourceLoader.load(p, "VoxelGIData", ResourceLoader.CACHE_MODE_IGNORE)
		if d != null and d.get_octree_cells().is_empty():
			d = null
	if d == null:
		var z := v.get_meta("gi_zone", null) as Node3D
		if z != null and is_instance_valid(z):
			z.call("plain", true)
			Light.bake(z, false)
			z.call("plain", false)
			for o: VoxelGI in z.get_meta("gis", []):
				if o != v and KFxSwitch.on("cd_gi_pool"):
					o.visible = false
					o.data = null
			d = v.data
	if d == null:
		return
	d.interior = bool(g.get("interior", true))
	d.energy = float(g.get("energy", 1.0)) * _gi_mul
	d.propagation = float(g.get("prop", 0.7))
	d.bias = float(g.get("bias", 1.5))
	d.normal_bias = float(g.get("nbias", 1.0))
	d.dynamic_range = float(g.get("range", 2.0))
	d.use_two_bounces = true
	v.data = d
	if KFxSwitch.on("cd_trim"):
		_trim(v)
	_gi_live.append(v)


func _nearest_light(eye: Vector3) -> void:
	var at := there(eye)
	var l: Array = []
	for id: String in zones:
		var z: Node3D = zones[id]
		if z.visible:
			for v: VoxelGI in z.get_meta("gis", []):
				var d := ((v.global_transform.affine_inverse() * at).abs() - v.size * 0.5).max(Vector3.ZERO).length()
				l.append([d - (1e4 if id == active else 0.0), v])
	if l.size() > BOXES:
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var pool := KFxSwitch.on("cd_gi_pool")
	for i in l.size():
		var want_on := i < BOXES
		var v := l[i][1] as VoxelGI
		if want_on and pool:
			_mount_gi(v)
		if v.visible != want_on:
			v.visible = want_on
	if pool and _gi_live.size() > GI_KEEP:
		var i := 0
		while i < _gi_live.size() and _gi_live.size() > GI_KEEP:
			var v := _gi_live[i] as VoxelGI
			if not is_instance_valid(v):
				_gi_live.remove_at(i)
			elif not v.is_visible_in_tree():
				v.visible = false
				v.data = null
				v.set_meta("first", false)
				_gi_live.remove_at(i)
			else:
				i += 1
	if KFxSwitch.on("cd_first"):
		_own_light_first()


## A MESH TAKES THE LIGHT OF TWO BOXES AND NO MORE, THE FIRST TWO THE ENGINE HAS FOUND IT IN. A zone's boxes reach a little way into the rooms beside, over and under it:
## where two neighbours' were found before its own, the black border of a floor lay in the blue of the sky, until one had been elsewhere and come back. So when a box is shown
## (its zone, or itself) each mesh that is lit by it is for a moment no larger than a hand, in the middle of it: there it is found first, and the others after it.
## (`force_update_transform`: until its first frame the engine has not been told where anything stands. Asked then, it found nobody anywhere, and rooms shown from the start were
## lit as it happened: gilding and tiles by the open sky, the rest by nothing)
## The second place goes to the neighbouring box of the same zone, if there is one that it reaches into: the drum over the Still Water stands in the shaft that the Sultan's rooms
## are built round, and was dark on the days when their box was found before its own zone's (tools/gi_second.gd says where that can happen)
func _own_light_first() -> void:
	var met: Array = []
	var then: Array = []
	for id: String in zones:
		var gis: Array = (zones[id] as Node3D).get_meta("gis", [])
		var fresh := false
		for v: VoxelGI in gis:
			var on := v.is_visible_in_tree()
			fresh = fresh or (on and not bool(v.get_meta("first", false)))
			v.set_meta("first", on)
		if not fresh:
			continue
		for v: VoxelGI in gis:
			if v.is_visible_in_tree():
				v.force_update_transform()
				for g: GeometryInstance3D in _lit_by(zones[id], v):
					if is_instance_valid(g):
						g.force_update_transform()
						_met_at(g, v.global_position)
						met.append(g)
						var w := _beside(g, v, gis)
						if w != null and _between(v, w).is_finite():
							then.append([g, _between(v, w)])
	if met.is_empty():
		return
	_who_stands_where()
	if not then.is_empty():
		for q: Array in then:
			_met_at(q[0], q[1])
		_who_stands_where()
	for g: GeometryInstance3D in met:
		RenderingServer.instance_set_custom_aabb(g.get_instance(), g.custom_aabb)


func _met_at(g: GeometryInstance3D, p: Vector3) -> void:
	RenderingServer.instance_set_custom_aabb(g.get_instance(), AABB(g.global_transform.affine_inverse() * p, Vector3.ZERO).grow(0.05))


func _who_stands_where() -> void:      # (asked for anything at all, it looks first who stands in what)
	RenderingServer.instances_cull_aabb(AABB(Vector3(0, -9000, 0), Vector3.ONE), get_world_3d().scenario)


static func _world(v: VoxelGI) -> AABB:
	return v.global_transform * AABB(v.size * -0.5, v.size)


## which of its zone's other boxes has most of a thing in it (null: none)
func _beside(g: GeometryInstance3D, v: VoxelGI, gis: Array) -> VoxelGI:
	var best: VoxelGI = null
	var most := 0.0
	if gis.size() > 1:
		var at := (g.global_transform * g.get_aabb()).grow(0.05)
		for w: VoxelGI in gis:
			if w != v and w.is_visible_in_tree():
				var much := at.intersection(_world(w)).get_volume()
				if much > most:
					most = much
					best = w
	return best


## a spot that two boxes have in common and nobody else's reaches (INF: there is none). Asked once
func _between(v: VoxelGI, w: VoxelGI) -> Vector3:
	var key := "with_" + str(w.name)
	if not v.has_meta(key):
		w.force_update_transform()
		var both := _world(v).intersection(_world(w))
		var best := Vector3.INF
		var most := 0.08
		if both.size.x > 0.3 and both.size.y > 0.3 and both.size.z > 0.3:
			both = both.grow(-0.07)
			for i in 5 * 5 * 9:
				var p := both.position + both.size * Vector3((i % 5) * 0.25, (i / 25) * 0.125, (i / 5 % 5) * 0.25)
				var free := 1.0
				for id: String in zones:
					for q: VoxelGI in (zones[id] as Node3D).get_meta("gis", []):
						if q != v and q != w:
							var b := _world(q)
							var out := (p - b.get_center()).abs() - b.size * 0.5
							free = minf(free, maxf(out.x, maxf(out.y, out.z)))
				if free > most:
					most = free
					best = p
		v.set_meta(key, here(best) if best.is_finite() else best)
	var at: Vector3 = v.get_meta(key)
	return there(at) if at.is_finite() else at


## what a zone has standing in one of its light boxes. (A zone of several is cut by them, and each piece says whose it is: cd_kit.gd `_build_cut`)
func _lit_by(z: Node3D, v: VoxelGI) -> Array:
	if not v.has_meta("lights"):
		var l: Array = z.get_meta("gis")
		var by: Array = l.map(func(_v: VoxelGI) -> Array: return [])
		for g: GeometryInstance3D in z.find_children("*", "GeometryInstance3D", true, false):
			var j := 0
			if l.size() > 1:
				var nm := str(g.name)
				var cut := nm.rfind("_r")
				if cut > 0 and nm.substr(cut + 2).is_valid_int() and int(nm.substr(cut + 2)) < l.size():
					j = int(nm.substr(cut + 2))
				else:
					var at := g.global_transform * g.get_aabb().get_center()
					var near := INF
					for i in l.size():
						var b: VoxelGI = l[i]
						var d := ((b.global_transform.affine_inverse() * at).abs() - b.size * 0.5).max(Vector3.ZERO).length()
						if d < near:
							near = d
							j = i
			(by[j] as Array).append(g)
		for i in l.size():
			(l[i] as VoxelGI).set_meta("lights", by[i])
	return v.get_meta("lights")


const SORT_AFTER := 3
var _sort := SORT_AFTER * 2
func _sort_lamps() -> void:      # (sanctum.gd: a bounce volume is told again which lamps are not its business)
	if _sort <= 0:
		return
	_sort -= 1
	if _sort > 0:
		return
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			for l: Light3D in ((zones[id] as Node3D).get("lamps") as Array):
				if l.light_bake_mode == Light3D.BAKE_DISABLED:
					l.light_bake_mode = Light3D.BAKE_DISABLED


func _room_air(z: Node3D, eye: Vector3) -> Dictionary:
	var sp: Dictionary = z.get("spec")
	if not z.has_meta("airs"):
		return sp
	var p := z.transform.affine_inverse() * eye
	for a: Dictionary in z.get_meta("airs"):
		if (a["box"] as AABB).has_point(p):
			return sp.merged(a, true)
	return sp


## exp: how wide the eye opens in there (outdoors a share of the sky's own setting), noon: the share of that by day (a white room with great arches); fog: the air's thickness in thousandths; amb: a room under the ground
## has this much light from nowhere instead of the sky's
func _set_air(sp: Dictionary, k: float) -> void:
	var out: bool = sp.get("out", false)
	var want := {"exp": float(sp.get("exp", 1.0 if out else 1.25)), "fog": float(sp.get("fog", 0.4 if out else 3.0)) * 0.001, "gif": float(sp.get("gif", 0.35)), "sky": 1.0 if out else 0.0, "under": 1.0 if sp.has("amb") else 0.0}
	for q: String in want:
		_env[q] = lerpf(float(_env.get(q, want[q])), want[q], k)
	env.volumetric_fog_density = _env["fog"]
	env.volumetric_fog_albedo = sp.get("fogc", Color(0.94, 0.90, 0.84))
	env.volumetric_fog_gi_inject = _env["gif"]
	env.volumetric_fog_length = float(sp.get("foglen", 90.0))
	Perf.tune_air_and_sun(active, sp, env, sky, zones, not _cut.is_empty())
	if weather_ctl != null:
		var wx_mode := str(weather_ctl.get("mode"))
		var vols := weather_ctl.get("volumes") as Node3D
		if vols != null:
			vols.visible = wx_mode != "off" and not (active in Perf.NO_SHELLS)
		if out and wx_mode not in ["off", "clear"] and _cut.is_empty():
			if KFxSwitch.on("fog") and RenderingServer.get_current_rendering_method() == "forward_plus":
				env.volumetric_fog_enabled = true
				env.volumetric_fog_density = 0.0
				env.volumetric_fog_length = 160.0
	_stop_down(sp)


func _stop_down(sp := {}) -> void:
	if _env.is_empty():
		return
	if sp.is_empty():
		sp = _spec(active)
	env.tonemap_exposure = float(_env["exp"]) * lerpf(1.0, float(daylight["exp"]), float(_env["sky"])) * lerpf(1.0, float(sp.get("noon", 1.0)), float(daylight["day"]))
	if sp.has("amb"):
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = sp.get("ambc", Color(0.7, 0.8, 1.0))
		env.ambient_light_energy = float(sp["amb"])
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	else:
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		if KFxSwitch.on("cd_sober"):      # (out of doors by day a shadow is a shadow)
			var d := clampf(float(daylight["day"]), 0.0, 1.0)
			env.ambient_light_energy = lerpf(1.0, lerpf(0.96, float(shade[0]), d), float(_env["sky"]))
			# and it is lit as much by what the sun strikes round about as by the sky: pale walls and dry ground, not blue air alone
			env.ambient_light_color = (daylight.get("amb", env.ambient_light_color) as Color).lerp(BOUNCE, d)
			env.ambient_light_sky_contribution = lerpf(float(daylight.get("air", 0.88)), float(shade[1]), d)


## the zone a point is in: the smallest room of the plan that holds it, the present zone kept while it still does
func _zone_at(p: Vector3) -> String:
	if _fixed_zone != "":
		return _fixed_zone
	var best: String = _room_idx.zone_at(p, zones) if _room_idx != null else ""
	if best == "":
		if zones.has("walls") and (p.y > -6.0 or p.z < -10.0):
			return "walls"
		if active == "" and not zones.is_empty():
			best = zones.keys()[0]
	return best


# ------------------------------------------------------------------ the walk
func _start() -> Array:
	for id: String in ["gate", "court", "talar", "decree"] + ORDER:
		if zones.has(id) and (zones[id] as Node3D).has_meta("start"):
			var s: Array = (zones[id] as Node3D).get_meta("start")
			return [(zones[id] as Node3D).transform * (s[0] as Vector3), float(s[1]) + rad_to_deg((zones[id] as Node3D).transform.basis.get_euler().y)]
	return [Vector3(0, 1, 0), 180.0]


func _physics_process(dt: float) -> void:
	for id: String in zones:
		if (zones[id] as Node3D).visible:
			for c: Callable in ((zones[id] as Node3D).get("pticks") as Array):
				c.call(dt)
	_physics_step_walker(dt)
	if walk_mode:
		if walker.is_on_floor():
			safe = walker.global_position
		elif walker.global_position.y < safe.y - 60.0:
			walker.global_position = safe + Vector3(0, 0.3, 0)
			walker.velocity = Vector3.ZERO


func _process(dt: float) -> void:
	if not _cut.is_empty():
		cam.global_position = _cut["at"]
	_live(dt)
	if _rest > 0:
		_rest -= 1
		_batch_wait += 1
		if _rest == 0:
			get_viewport().scaling_3d_scale = _full
			_shot_t[1] = Time.get_ticks_msec()
	if ui != null and _batch_jobs.is_empty():
		if Engine.get_frames_drawn() % 6 == 0:
			_under = floor_under(eye_at())
		_told = _under
	var eff_rate := clock_rate if clock_on else 0.0
	var saved_rate := clock_rate
	clock_rate = 0.0
	_tick_shots_and_cam(dt, "THE CITADEL · Erehwon", "%s\n%s" % [str(_spec(active).get("title", "")), str(_spec(active).get("sub", ""))])
	clock_rate = saved_rate
	if ui != null:
		ui._current_rate = eff_rate
		if eff_rate > 0.0:
			ui._saved_clock_rate = eff_rate
		ui._select_rate_btn(eff_rate)
	_told = -400.0
	if not _cut.is_empty():
		cam.global_transform = _cut["xf"]
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color.BLACK
		env.tonemap_exposure = float(_cut["bright"])
		env.fog_enabled = false
		sky.sun.directional_shadow_max_distance = cam.far
		sky.sun.directional_shadow_fade_start = 1.0
	_tick_fog()
	_sort_lamps()


## a moment of the house: which room one is in, what is shown, the hour, the people, the hand
func _live(dt: float) -> void:
	var eye := eye_at()
	_enter(_zone_at(eye))
	if active != "":
		if doors != null:
			doors.call("step", dt)
		if Engine.get_frames_drawn() % 6 == 0:
			_show_neighbours(eye)
		_set_air(_room_air(zones[active], eye), clampf(dt * 1.6, 0.0, 1.0))
		for id: String in zones:
			if (zones[id] as Node3D).visible:
				for c: Callable in ((zones[id] as Node3D).get("ticks") as Array):
					c.call(dt)
	_tick_day(dt)
	_tick_sim(dt)
	_tick_seat(dt)
	_tick_prompt(dt)
	_tick_title(dt)
	_tick_probes(eye)


## where the walker's feet are (the eye less a person's height, when one flies)
func eye_feet() -> Vector3:
	return here(walker.global_position) if walk_mode else eye_at() - Vector3(0, 1.62, 0)


## what is heard here (citadel/cd_audio.gd): asked for by the builders, the doors and the hand by a word and a place; the rest it finds in the zones and among the people
func _setup_sound() -> void:
	if not KFxSwitch.on("cd_sound"):
		return
	audio = Audio.new()
	add_child(audio)
	audio.call("setup", self, "--sound" in OS.get_cmdline_user_args())


func sound(what: String, at: Vector3, k: float) -> void:
	if audio != null:
		audio.call("cue", what, at, k)


func someone_near(t: Transform3D, hw: float, dz: float) -> bool:
	return sim != null and bool(sim.call("someone_near", t, hw, dz))


## the litter's hoist: how high it stands (0 in the Room of Robes, 1 at his own door), and how wide its gate is above and below (cd_sim_chair.gd)
func hoist() -> Vector3:
	return sim.call("hoist") if sim != null else Vector3(1.0, 0.0, 0.0)


## the residents: their week as data (cd_sim_plan.gd), walked by the sim on the plan's own ways, and bodies for those one can see
func _build_sim() -> void:
	if not bool(_opt["people"]) or not KFxSwitch.on("cd_people"):
		return
	var t := Time.get_ticks_msec()
	if sim != null:      # (they were here before: the citadel in the open world, come back to)
		sim.call("jump_to", sim_day, sim_hour)
	else:
		sim = _new_sim()
		sim.name = "Sim"
		if not bool(sim.call("setup_simulation", sim_day, sim_hour)):
			push_warning("citadel: nobody lives here: the book of ways could not be read")
			sim.free()
			sim = null
			return
	add_child(sim)
	if touch != null:
		sim.set("player_inv", touch.get("inv"))      # (one bag)
	if not zones.is_empty():
		folk = People.new()
		if bool(folk.call("begin", sim, self)):
			add_child(folk)
			walker.collision_mask |= People.SOLID
		else:
			folk.free()
			folk = null
	print("CITADEL %d residents in %d ms" % [(sim.get("citizens") as Array).size(), Time.get_ticks_msec() - t])


func _new_sim() -> Node:
	return SimLayer.new()


func _tick_sim(dt: float) -> void:
	if sim == null:
		return
	if _sim_jump_pending:
		_sim_jump_pending = false
		sim.call("jump_to", sim_day, sim_hour)
		if folk != null and folk.has_method("still"):
			folk.call("still")
	sim.call("set_viewer", eye_feet() if walk_mode else Vector3.INF)
	sim.tick_frame(dt, sim_day, sim_hour, eye_at())
	if folk != null:
		folk.call("live", dt, eye_at())


## (a picture's hour) everyone where the book has them, three quarters of an hour before, and those three quarters lived through: some are on the way, some late
func _sim_to(day: float, hour: float) -> void:
	if sim == null:
		return
	var h := day * 24.0 + hour - 0.75
	sim.call("jump_to", floorf(h / 24.0), fposmod(h, 24.0))
	sim.call("step_minutes", 45.0)
	if folk != null:
		folk.call("still")


## what is said. What the key's own act says stays until one has done with it; what happens by itself passes
func toast(a: String, b := "", secs := 6.0) -> void:
	if touch != null and bool(touch.get("acting")):
		touch.set("spoke", true)
		(touch.get("rd") as CanvasLayer).call("observe", a, b)
	elif hud != null:
		hud.call("show_toast", a, b, secs)


func stand(zone: String, lp: Vector3, lyaw := 0.0) -> void:
	var f: Transform3D = frames.get(zone, Transform3D.IDENTITY)
	set_down(f * lp, rad_to_deg(f.basis.get_euler().y) + lyaw, 0.0)


## somebody is set down somewhere, on foot (p: the feet, in the plan's metres)
func set_down(p: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	_sits = {}
	walk_mode = true
	var w := there(p)
	_place_walker(w.x, w.z, w.y)
	safe = w
	yaw = deg_to_rad(yaw_deg)
	pitch = deg_to_rad(pitch_deg)
	cam.global_position = w + Vector3(0, 1.62, 0)
	_enter(_zone_at(p + Vector3(0, 1.0, 0)), true)


# ------------------------------------------------------------------ what a hand can do (as in sanctum.gd, where the reasons are)
func has(flag: String) -> bool:
	if flag == "hoist:down":      # (what nobody has to do for it to be so)
		return hoist().x < 0.5
	return bool(flags.get(flag, false))


func set_flag(flag: String, v: Variant = true) -> void:
	flags[flag] = v


## (a room's act) something is put into the visitor's hand; is it in the bag; and out of the bag again
func give(item: String, n := 1) -> bool:
	return touch != null and bool(touch.call("receive", item, n))


func carries(item: String) -> bool:
	return touch != null and bool(touch.call("has", item))


func hand_over(item: String) -> bool:
	return carries(item) and int((touch.get("inv") as RefCounted).call("remove", Wares.PRE + item, 1)) > 0


func zone_of(p: Vector3) -> String:
	return _zone_at(p)


## nothing is offered through a wall. What stops the look less than a metre from the thing is the thing itself; the second look, half a metre higher, is over a rail
func sees(v: Vector3, p: Vector3, wide := 1.0) -> bool:
	var space := get_world_3d().direct_space_state
	for up: float in [0.0, 0.55]:
		var q := PhysicsRayQueryParameters3D.create(there(v), there(p) + Vector3(0, up, 0))
		q.exclude = [(walker as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(q)
		if hit.is_empty() or (hit["position"] as Vector3).distance_to(there(p)) < wide:
			return true
	return false


## down on a seat, the eye where a head would be, and the look to `at`; once one sits one looks where one likes. A step, and one is up again
var _sits := {}
func sit(eye: Vector3, at: Vector3) -> void:
	var d := at - eye
	_sits = {"eye": eye, "from": here(walker.global_position), "yaw0": yaw, "pitch0": pitch, "yaw": atan2(-d.x, -d.z), "pitch": clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.2, 1.2),
		"t": float(_sits.get("t", 0.0)), "down": true}
	sound("cloth", eye, 0.5)


func rise() -> void:
	if seated():
		_sits["down"] = false
		sound("cloth", cam.global_position, 0.4)


func seated() -> bool:
	return bool(_sits.get("down", false))


func _tick_seat(dt: float) -> void:
	if _sits.is_empty():
		return
	if not walk_mode:
		_sits = {}
		return
	if here(walker.global_position).distance_to(_sits["from"]) > 0.06:
		_sits["down"] = false
	var down: bool = _sits["down"]
	var was: float = _sits["t"]
	var t := move_toward(was, 1.0 if down else 0.0, dt / (1.1 if down else 0.55))
	_sits["t"] = t
	var s := smoothstep(0.0, 1.0, t)
	if down and was < 1.0:
		yaw = lerp_angle(_sits["yaw0"], _sits["yaw"], s)
		pitch = lerpf(_sits["pitch0"], _sits["pitch"], s)
	var from := walker.global_position + Vector3(0.0, 1.62, 0.0)
	if not first_person:
		from += Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch)).normalized() * 3.8
	cam.global_position = from.lerp(there(_sits["eye"]), s)
	if t <= 0.0:
		_sits = {}


func _tick_prompt(dt: float) -> void:
	if hud == null or touch == null:
		return
	hud.set("suppressed", not _batch_jobs.is_empty() or _shot_path != "")
	ctx_now = KInteract.ctx(eye_feet(), -cam.global_transform.basis.z, {}, {"hud": hud, "host": self, "eye": eye_at()})      # (whoever sits is still where they stood: the seat is in reach, to get up from)
	touch.call("step", dt, ctx_now, walk_mode, hud)


func _unhandled_input(ev: InputEvent) -> void:
	if touch != null and bool(touch.call("input", ev, walk_mode)):
		get_viewport().set_input_as_handled()
		return
	if weather_ctl != null and bool(weather_ctl.call("handle_input", ev)):
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(ev)
	clock_on = clock_rate > 0.0


func _setup_title() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 17
	add_child(cl)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	vb.grow_horizontal = Control.GROW_DIRECTION_BOTH
	vb.position.y -= 190.0
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(vb)
	_title = Label.new()
	_subt = Label.new()
	for l: Label in [_title, _subt]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.add_theme_color_override("font_color", Color(0.98, 0.90, 0.74))
		l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		l.add_theme_constant_override("shadow_offset_y", 2)
		l.modulate.a = 0.0
		vb.add_child(l)
	_title.add_theme_font_size_override("font_size", 30)
	_subt.add_theme_font_size_override("font_size", 16)


func _show_title(a: String, b: String) -> void:
	if _title == null:
		return
	_title.text = a.to_upper()
	_subt.text = b
	_title_t = 6.0


func _tick_title(dt: float) -> void:
	if _title == null or _title_t <= 0.0:
		return
	_title_t -= dt
	var a := clampf(minf(6.0 - _title_t, _title_t) / 1.2, 0.0, 1.0)
	_title.modulate.a = a
	_subt.modulate.a = a * 0.8


# ------------------------------------------------------------------ reflections one at a time, and the fog's memory (as in sanctum.gd, where the reasons are)
const TAKE := 18
var _line: Array = []
var _take_n := 0
func take(ps: Array) -> void:
	for p: ReflectionProbe in ps:
		if not _line.has(p):
			_line.append(p)


func _tick_probes(eye: Vector3) -> void:
	var at := there(eye)
	_take_n -= 1
	if _take_n > 0 or _line.is_empty():
		return
	var next := -1
	var least := INF
	for i in _line.size():
		var p: ReflectionProbe = _line[i]
		if not (p.get_parent() as Node3D).is_visible_in_tree():
			continue
		var out := (p.global_transform.affine_inverse() * at).abs() - p.size * 0.5
		var d := out.max(Vector3.ZERO).length() + p.size.length() * 0.001
		if d < least:
			least = d
			next = i
	if next < 0:
		return
	var p: ReflectionProbe = _line[next]
	_line.remove_at(next)
	if p.visible:
		p.origin_offset += Vector3(0.0, 0.002 if p.origin_offset.y < 0.0 else -0.002, 0.0)
	else:
		p.visible = true
	_take_n = TAKE


const FOG_KEEP := 0.92
var _fog_n := 99
var _fog_eye := Vector3.INF
func _tick_fog() -> void:
	var p := cam.global_position
	if p.distance_to(_fog_eye) > 4.0:
		_fog_n = 0
	_fog_eye = p
	if _fog_n < 14:
		env.volumetric_fog_temporal_reprojection_amount = minf(FOG_KEEP, float(_fog_n) / float(_fog_n + 1))
		_fog_n += 1


# ------------------------------------------------------------------ pictures
const REST := 44
var _rest := 0
var _shot_t := [0, 0]
var _full := 1.0
func _on_batch_hook(j: Dictionary) -> void:
	_fixed_zone = str(j.get("zone", ""))
	clock_on = false
	clock_rate = 0.0
	if weather_ctl != null and j.has("weather"):
		weather_ctl.call("set_mode", str(j["weather"]))
	_rest = int(j.get("rest", REST))
	_shot_t = [Time.get_ticks_msec(), Time.get_ticks_msec()]
	_take_n = 0      # (the reflections of the room one is in, before anything else)
	if get_viewport().scaling_3d_scale > 0.2:
		_full = get_viewport().scaling_3d_scale
	get_viewport().scaling_3d_scale = 0.125 if _rest > 0 else _full
	cam.fov = float(j.get("fov", 70.0))
	_set_cut(j)
	if ui != null:
		ui.visible = not bool(j.get("hide_ui", true))
	if _title != null:
		_title.visible = false
		_subt.visible = false
	sim_hour = float(j.get("hour", sim_hour))
	sim_day = float(j.get("day", sim_day))
	if j.has("eye"):
		walk_mode = false      # (what is done here is done from there)
		cam.global_position = there(Vector3(j["eye"][0], j["eye"][1], j["eye"][2]))
	active = ""
	_enter(_fixed_zone if _fixed_zone != "" else _zone_at(eye_at()), true)
	_tick_day(0.0, true)
	_sim_to(sim_day, sim_hour)
	_gi_mul = float(j.get("gi", 1.0))
	for id: String in zones:
		var how: Array = [(zones[id] as Node3D).get("gi_spec")] + ((zones[id] as Node3D).get("gi_more") as Array)
		for i in how.size():
			var v := (zones[id] as Node3D).get_node_or_null("GI" if i == 0 else "GI%d" % (i + 1)) as VoxelGI
			if v != null and v.data != null and not (how[i] as Dictionary).is_empty():
				v.data.energy = float(how[i]["energy"]) * _gi_mul
	if j.has("do"):
		for d: String in (j["do"] as Array):
			var q := d.split("=")
			if has_method("do_" + q[0]):
				if q.size() > 1:
					call("do_" + q[0], float(q[1]))
				else:
					call("do_" + q[0])
	for e: String in (j.get("eval", []) as Array):      # (a question put to the scene from the batch, for finding faults: an Expression on this node)
		var x := Expression.new()
		if x.parse(e, ["dbg"]) == OK:
			print("  eval ", e, " -> ", x.execute([load("res://citadel/tools/dbg.gd").new()], self))
		else:
			print("  eval ", e, ": ", x.get_error_text())
	if j.has("use") and zones.has(_fixed_zone):      # somebody does something first: the first thing with this prompt; "Try the door#2" the third, "#0#2" both
		var word := str(j["use"]).split("#")
		var left: Array = Array(word).slice(1).map(func(t: String) -> int: return int(t)) if word.size() > 1 else [0]
		var n := 0
		for u: Dictionary in ((zones[_fixed_zone] as Node3D).get("uses") as Array):
			if str(u["prompt"]) == word[0]:
				for again in left.count(n):
					(u["act"] as Callable).call({})
				n += 1
	if j.has("run"):      # so many seconds go by before the shot
		for i in int(float(j["run"]) / 0.05):
			for id: String in zones:
				if (zones[id] as Node3D).visible:
					for q: String in ["ticks", "pticks"]:
						for c: Callable in ((zones[id] as Node3D).get(q) as Array):
							c.call(0.05)
	if touch != null:      # ("hold": "all"|"goods" as if [Alt] or [Ctrl] were down; "act": a thing's id, as if [E] had been pressed at it; "bag": true)
		touch.call("batch", j, _fixed_zone)


func _capture(out: String) -> void:
	super(out)
	print("  (settled in %.1f s, drawn in %.1f s)" % [(_shot_t[1] - _shot_t[0]) * 0.001, (Time.get_ticks_msec() - _shot_t[1]) * 0.001])
	var v := get_viewport().get_viewport_rid()
	var part := func(kind: int, what: int) -> int: return RenderingServer.viewport_get_render_info(v, kind, what)
	print("  (to the eye %d draws, %.2f M triangles; for shadows %d draws, %.2f M)" % [part.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
		part.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, part.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
		part.call(RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6])
	print("  %s %05.2f: day %.2f sun %.2f exp %.2f; %d draw calls, %.2f M triangles; %d MB of textures, %d MB of buffers" % [active, sim_hour, daylight["day"], sky.sun.light_energy, env.tonemap_exposure, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0])


var _cut := {}                   # a drawing being made: where the camera stands, square on, and how bright
var _cam0 := []
var _shown: Array = []
## a drawing: the building cut open and seen square on from four kilometres (sanctum.gd `_set_cut` says why not with a parallel camera). North is at the
## top of a plan; a long section looks west, a cross section south; "floor" is a plan with the north on the right, so that it lies under the long section
func _set_cut(j: Dictionary) -> void:
	var was := not _cut.is_empty()
	_cut = {}
	if not j.has("cut"):
		if was:
			cam.projection = Camera3D.PROJECTION_PERSPECTIVE
			cam.near = _cam0[0]
			cam.far = _cam0[1]
			sky.sun.directional_shadow_fade_start = _cam0[2]
			sky.sun.directional_shadow_max_distance = 260.0
			for q: Array in _shown:
				if is_instance_valid(q[0]):
					(q[0] as Node).set(q[1], q[2])
			_shown.clear()
			env.volumetric_fog_enabled = KFxSwitch.on("fog")
			env.ssr_enabled = KFxSwitch.on("ssr")
			env.glow_enabled = KFxSwitch.on("glow")
			env.background_mode = Environment.BG_SKY
			env.fog_enabled = true
		return
	if not was:
		_cam0 = [cam.near, cam.far, sky.sun.directional_shadow_fade_start]
		for n: Node in find_children("*", "VisualInstance3D", true, false):
			if n is Light3D and not n is DirectionalLight3D and (n as Light3D).distance_fade_enabled:
				_shown.append([n, "distance_fade_enabled", true])
				(n as Light3D).distance_fade_enabled = false
			elif n is GeometryInstance3D and (n as GeometryInstance3D).visibility_range_end > float(j.get("coarse", 0.0)):      # (from very high up only what is still drawn a hundred metres off)
				_shown.append([n, "visibility_range_end", (n as GeometryInstance3D).visibility_range_end])
				(n as GeometryInstance3D).visibility_range_end = 0.0
	var c: Array = j["c"]
	var b: Basis = {"plan": Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), "floor": Basis(Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)), "long": Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)),
		"cross": Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))}[j["cut"]]
	var at := Transform3D(b, Vector3(c[0], c[1], c[2]))
	var off := 4000.0 if j["cut"] in ["plan", "floor"] else maxf(4000.0, float(j["size"]) * 60.0)
	_cut = {"at": at.origin, "xf": at.translated_local(Vector3(0, 0, off)), "bright": float(j.get("bright", 1.0))}
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.size = float(j["size"])
	cam.far = off + float(j.get("deep", 60.0))
	cam.near = off
	env.volumetric_fog_enabled = false
	env.ssr_enabled = false
	env.glow_enabled = false


func _fine(on: bool) -> void:      # (sanctum.gd `_deep`: finer shadow maps, calmer grain, softer edges, whole reflections)
	Perf.apply_render_quality(get_viewport(), on)


static func _clear_zone_callables(z: Node) -> void:
	if z == null or not is_instance_valid(z):
		return
	for prop_nm: String in ["uses", "things", "ticks", "pticks"]:
		var arr_v: Variant = z.get(prop_nm)
		if arr_v is Array:
			(arr_v as Array).clear()


func _release_citadel_statics() -> void:
	if interiors_root != null and is_instance_valid(interiors_root):
		for ch: Node in interiors_root.get_children():
			_clear_zone_callables(ch)
	for z_v: Variant in zones.values():
		if z_v is Node:
			_clear_zone_callables(z_v as Node)
	for rec_v: Variant in _made.values():
		if rec_v is Array and (rec_v as Array).size() > 0 and (rec_v as Array)[0] is Node:
			_clear_zone_callables((rec_v as Array)[0] as Node)
	Touch.forget_statics()
	People.forget()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		preload("res://krator/kworkers.gd").request_cancel()
		if mats != null:
			mats.call("stop_cooking")


func _exit_tree() -> void:
	preload("res://krator/kworkers.gd").request_cancel()
	_fine(false)
	RenderingServer.environment_set_ssr_half_size(bool(ProjectSettings.get_setting("rendering/environment/screen_space_reflection/half_size", true)))
	RenderingServer.gi_set_use_half_resolution(bool(ProjectSettings.get_setting("rendering/global_illumination/gi/use_half_resolution", false)))
	if mats != null:
		mats.call("stop_cooking")
	_release_citadel_statics()
