extends Node3D
## Kyrene's fall, the ten big pieces at true scale (openworld/kyrene-fall/PLAN.md): the wreck and nine landmarks, each on its own ground
## (ground.bin, scale model 5.1), Darling, and stops along the trail (kf_trail.gd), rusted through, with wreckage strewn round it. Metres; +x east, +z south; the origin is the piece's px.
##   godot --path godot res://kyrene_fall/kf_sites.tscn -- --kf-site=kf-wreck [--kf-out=<folder>] [--kf-only=<parts of shot names, commas between>]
## With --kf-out it takes the site's shots and quits (site "all" does every one). Without it, keys 1-9 pick a shot, [ and ] step through them all, and F (or --kf-walk) goes on foot.
## It opens where one left off on foot (kf_save.gd); --kf-new begins again, and puts the old save by.
## Opened from the Gallery or the home screen (krator/gallery_nav.gd) it takes its entry's "args" as well, and F2 goes back there.

const KRand := preload("res://tests/rand/krand.gd")
const KFShell := preload("res://kyrene_fall/kf_shell.gd")
const Walk := preload("res://kyrene_fall/kf_walk.gd")
const Trail := preload("res://kyrene_fall/kf_trail.gd")
const Darling := preload("res://kyrene_fall/kf_darling.gd")
const Inside := preload("res://kyrene_fall/kf_inside.gd")
const Core := preload("res://kyrene_fall/kf_core.gd")
const Save := preload("res://kyrene_fall/kf_save.gd")
const STEEL := preload("res://kyrene_fall/kf_steel.gdshader")
const EARTH := preload("res://kyrene_fall/kf_ground.gdshader")
const TRACK := Vector2(0.5980, -0.8015)     # the way everything slid: 37 degrees east of north
const HAZE_COL := Color(0.60, 0.67, 0.72)
const IDS := ["kf-wreck", "kf-north-cap", "kf-suntube-2", "kf-dock", "kf-valley", "kf-darling", "kf-lattice-3", "kf-lattice-2", "kf-lattice-1"]

# the wreck, m along the slide: the open end, where the barrel meets the end cap, the cap's depth
const RX := 3200.0
const RY := 1800.0
const CY := 700.0
const TAIL := -3500.0
const NOSE := 1500.0
const CAP := 1344.0

## name, eye along and across the slide from the origin, eye height, target along, across, height, fov[, the eye's height over the base instead]
const Field := preload("res://kyrene_fall/kf_field.gd")
const TEX := "res://data/kyrene-fall/tex/%s.%s.webp"
const SHOTS := {
	"kf-wreck": [["1_open_end", -4100.0, 300.0, 1.7, -1500.0, 0.0, 900.0, 75.0], ["2_at_4km", -7600.0, -900.0, 1.7, -1000.0, 0.0, 800.0, 58.0],
		["3_at_20km", -23000.0, 900.0, 1.7, -1000.0, 0.0, 700.0, 34.0], ["4_inside", 300.0, -900.0, 1.7, -2600.0, 500.0, 900.0, 80.0],
		["5_from_the_air", -10500.0, 7600.0, 3600.0, -700.0, 0.0, 300.0, 50.0], ["6_side", -1000.0, 9000.0, 1.7, -700.0, 0.0, 700.0, 55.0],
		["7_tube_mouth", -1420.0, 352.0, 1.7, -1180.0, 304.0, 62.0, 78.0], ["8_in_the_tube", -300.0, 182.0, 0.0, -100.0, 154.0, 372.0, 80.0, 302.0], ["9_the_hub", 1032.0, 6.0, 0.0, 1240.0, -10.0, 735.0, 84.0, 675.7],
		["10_from_the_hub", 1003.0, -60.0, 0.0, -2600.0, 900.0, 120.0, 82.0, 676.5], ["11_high_gallery", 1330.0, 222.0, 0.0, 1150.0, -40.0, 720.0, 82.0, 765.0], ["14_the_core", 1380.0, 8.0, 0.0, 1440.0, 0.0, 677.0, 76.0, 675.0], ["15_the_passage", 1440.0, -1.5, 0.0, 1500.0, 1.0, 674.0, 78.0, 674.7], ["16_lamp_control", 1457.0, -7.0, 0.0, 1446.0, -20.0, 673.6, 80.0, 674.7],
		["17_the_pump_hall", 1499.0, 8.5, 0.0, 1522.0, 27.0, 668.0, 82.0, 675.0], ["18_the_cabins", 1579.0, 6.0, 0.0, 1586.0, 20.0, 673.6, 80.0, 674.7], ["19_the_memory", 1625.5, 2.5, 0.0, 1646.0, 0.0, 671.5, 84.0, 668.8], ["12_hanging_town", -500.0, 2200.0, 1.7, 150.0, 3150.0, 430.0, 78.0], ["13_the_town_close", -420.0, 2250.0, 90.0, 0.0, 2950.0, 260.0, 74.0]],
	"kf-north-cap": [["1_foot", -1900.0, 500.0, 1.7, 0.0, 0.0, 750.0, 75.0], ["2_in_the_chasm", -5200.0, -300.0, 1.7, 0.0, 0.0, 600.0, 55.0], ["3_from_the_air", -5200.0, 2600.0, 1900.0, 0.0, 0.0, 400.0, 45.0]],
	"kf-suntube-2": [["1_foot", -420.0, 260.0, 1.7, 250.0, 0.0, 520.0, 78.0], ["2_at_3km", -2600.0, 1500.0, 1.7, 250.0, 0.0, 420.0, 42.0], ["3_at_12km", -9000.0, 8000.0, 1.7, 0.0, 0.0, 350.0, 20.0]],
	"kf-dock": [["1_foot", -640.0, 420.0, 1.7, 0.0, 0.0, 260.0, 75.0], ["2_at_2km", -1800.0, -1100.0, 1.7, 80.0, 60.0, 230.0, 40.0]],
	"kf-valley": [["1_under_the_lip", -1050.0, 160.0, 1.7, -200.0, 0.0, 190.0, 72.0], ["2_the_streets", -640.0, -420.0, 420.0, 60.0, 0.0, 70.0, 58.0], ["3_at_3km", -2700.0, 1300.0, 1.7, 0.0, 0.0, 170.0, 34.0]],
	"kf-darling": [["1_the_gate", -520.0, 16.0, 1.7, -400.0, -4.0, 13.0, 72.0], ["2_gate_street", -385.0, -3.0, 1.7, -200.0, 3.0, 9.0, 66.0], ["3_from_the_fields", 6.5, 101.5, -999.0, -260.0, 10.0, 0.0, 68.0],
		["4_from_above", -780.0, -330.0, 330.0, -200.0, -10.0, 0.0, 48.0], ["5_market_hall", -458.0, -226.0, 1.7, -436.0, -40.0, 9.0, 75.0], ["6_breakers_yard", -309.0, 398.0, 1.7, -215.0, 485.0, 9.0, 74.0],
		["7_ranger_post", -204.0, -222.0, 1.7, -150.0, -206.0, 6.0, 80.0], ["12_among_the_stalls", -224.0, 9.0, 1.7, -190.0, 12.0, 1.0, 74.0], ["14_the_caravans", -345.0, -219.0, 1.7, -380.0, -238.0, 1.5, 74.0], ["15_the_plating", -366.0, -10.0, 1.7, -410.0, 60.0, 6.0, 74.0], ["13_a_stall", -189.6, 20.6, 1.7, -184.5, 17.5, 0.7, 62.0], ["8_scrap_market", -238.0, 3.0, 1.7, -180.0, -14.0, 6.0, 74.0], ["9_plan_view", -420.0, 40.0, 470.0, -215.0, 20.0, 0.0, 62.0], ["10_at_3km", -3000.0, 900.0, 1.7, -200.0, 50.0, 60.0, 26.0], ["11_over_the_roofs", -455.0, -165.0, 62.0, -190.0, 0.0, 0.0, 62.0],
		["16_the_road_out", -640.0, 20.0, 1.7, -1600.0, 60.0, 30.0, 68.0], ["17_from_the_field", -1300.0, 90.0, 1.7, -300.0, 0.0, 60.0, 52.0]],
	"trail-pits": [["1", 0.0, 0.0, 1.7, 1000.0, 60.0, 20.0, 65.0], ["2_air", -1500.0, 0.0, 420.0, 600.0, 0.0, 0.0, 55.0], ["3_beside", 9.0, 40.0]],
	"trail-slabs": [["1", 0.0, 0.0, 1.7, 1000.0, 60.0, 60.0, 65.0], ["2_air", -1500.0, 0.0, 700.0, 1400.0, 0.0, 0.0, 55.0], ["3_beside", 9.0, 40.0], ["4_tower", 60.0, 400.0]],
	"trail-rim": [["1", 0.0, 0.0, 1.7, 1000.0, 60.0, 60.0, 65.0], ["2_air", -1500.0, 0.0, 700.0, 1400.0, 0.0, 0.0, 55.0], ["3_beside", 9.0, 40.0], ["4_tower", 60.0, 400.0]],
	"trail-chasms": [["1", 0.0, 0.0, 1.7, 1000.0, 60.0, 60.0, 65.0], ["2_air", -1500.0, 0.0, 700.0, 1400.0, 0.0, 0.0, 55.0], ["3_beside", 9.0, 40.0], ["4_tower", 60.0, 400.0]],
	"kf-lattice-1": [["1_foot", -1150.0, 300.0, 1.7, 0.0, 0.0, 420.0, 75.0], ["2_at_5km", -4400.0, 2300.0, 1.7, 0.0, 0.0, 330.0, 36.0]],
	"kf-lattice-2": [["1_foot", -900.0, -420.0, 1.7, 0.0, 0.0, 130.0, 75.0], ["2_from_above", -1500.0, 1300.0, 700.0, 0.0, 0.0, 0.0, 45.0]],
	"kf-lattice-3": [["1_foot", -1650.0, 200.0, 1.7, 0.0, 0.0, 560.0, 75.0], ["2_at_6km", -5200.0, -2900.0, 1.7, 0.0, 0.0, 420.0, 36.0]],
}

var site := "kf-wreck"
var _all: Dictionary
var _fall: Dictionary
var _trail: RefCounted
var _inside: RefCounted
var _core: RefCounted                       # the rooms behind the hub
var _lamp := SpotLight3D.new()              # carried: lit where it is dark
var _h := PackedInt32Array()
var _g0 := Vector2.ZERO
var _px := Vector2.ZERO
var _n := 0
var _m := 0
var _ax := TRACK                           # this piece's own "along" and "across"
var _side := Vector2(-TRACK.y, TRACK.x)
var _noise := FastNoiseLite.new()
var _steel := ShaderMaterial.new()
var _earth := ShaderMaterial.new()
var _cam := Camera3D.new()
var _sun := DirectionalLight3D.new()
var _ground := MeshInstance3D.new()
var _piece := Node3D.new()
var _litter := Node3D.new()
var field := Field.new()
var _base := 0.0
var _darling: RefCounted                     # Darling, when it is drawn (kf_darling.gd)
var _foot: CharacterBody3D                  # and whoever walks it (kf_walk.gd)
var clock: KGameClock                       # in Darling, whose people keep hours
var save := Save.new(self)                   # what lasts from one session to the next
var _sky := ShaderMaterial.new()
var _env := Environment.new()
var _dents := {}                            # 1 km cell -> [Vector4(x, z, radius, depth)]: the bigger wreckage's hollows


func _ready() -> void:
	_fall = JSON.parse_string(FileAccess.get_file_as_string("res://kyrene_fall/fall.json"))
	_all = _fall.sites
	_trail = Trail.new(_fall)
	var raw := FileAccess.get_file_as_bytes("res://kyrene_fall/ground.bin")
	_n = int(_fall.w)
	_m = int(_fall.h)
	_g0 = Vector2(_fall.x0, _fall.y0)
	_h.resize(_n * _m)
	for i in _h.size():
		_h[i] = raw.decode_s16(i * 2)
	_noise.seed = 1974
	_noise.frequency = 1.0 / 900.0
	_noise.fractal_octaves = 4
	_steel.shader = STEEL
	_earth.shader = EARTH
	for q in [[_steel, "plate", "plate"], [_steel, "paint", "paint"], [_steel, "rust", "rust"], [_earth, "sand", "sand"], [_earth, "pave", "pavement"]]:
		q[0].set_shader_parameter(q[1] + "_a", _tex(q[2], "albedo"))
		q[0].set_shader_parameter(q[1] + "_n", _tex(q[2], "nr"))
	_sun.shadow_enabled = true
	add_child(_sun)
	_sky.shader = Shader.new()
	_sky.shader.code = """shader_type sky;
uniform float day = 1.0;
uniform float dusk = 0.0;
void sky() {
	float y = max(EYEDIR.y, 0.0);
	COLOR = mix(vec3(0.60, 0.67, 0.72), vec3(0.20, 0.34, 0.52), 1.0 - exp(-y * 3.2));
	COLOR = mix(COLOR, vec3(0.72, 0.36, 0.17), dusk * exp(-y * 5.0));
	COLOR *= mix(vec3(0.012, 0.018, 0.034), vec3(1.0), day);
}"""
	var env := _env
	env.sky = Sky.new()
	env.sky.sky_material = _sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.70, 0.80)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 1.6
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	_cam.near = 0.5
	_cam.far = 200000.0
	add_child(_cam)
	_lamp.spot_range = 46.0
	_lamp.spot_angle = 58.0
	_lamp.spot_angle_attenuation = 0.45
	_lamp.spot_attenuation = 0.8
	_lamp.light_color = Color(1.0, 0.90, 0.74)
	_lamp.light_energy = 9.0
	_lamp.shadow_enabled = true
	_lamp.position = Vector3(0.25, -0.35, 0.0)                                   # in the hand, not between the eyes: things have shadows
	_lamp.visible = false
	_cam.add_child(_lamp)
	var spill := OmniLight3D.new()                                              # and what it throws round about
	spill.omni_range = 12.0
	spill.light_color = _lamp.light_color
	spill.light_energy = 0.5
	_lamp.add_child(spill)
	_ground.material_override = _earth
	field.h = self
	for x in [_ground, _piece, _litter, field.node, field.litter, field.solid]:
		add_child(x)
	var out := ""
	var only := ""
	var shot_hour := 16.5
	var asked := false
	var args: Array = Array(OS.get_cmdline_user_args())
	var pend: Variant = KratorGalleryNav.pending_entry.get("args", [])
	if pend is Array:
		args.append_array(pend)
	for a: String in args:
		if a.begins_with("--kf-out="):
			out = a.get_slice("=", 1)
		elif a.begins_with("--kf-site="):
			site = a.get_slice("=", 1)
			asked = true
		elif a.begins_with("--kf-only="):
			only = a.get_slice("=", 1)
		elif a.begins_with("--kf-hour="):                                       # the hour of day Darling is shot at, 0 to 24
			shot_hour = float(a.get_slice("=", 1))
	if out == "":
		_hint_up()
		if OS.get_cmdline_user_args().has("--kf-new"):
			Save.put_by()
		save.open()
		if not asked and _all.has(save.site()):
			site = save.site()
		show_site(site)
		save.doors()
		if _darling != null:
			clock = KGameClock.attach(self)
		_shot(1)
		if save.site() == site:
			await resume()
		elif OS.get_cmdline_user_args().has("--kf-walk"):
			walk_here()
		return
	for id in (IDS if site == "all" else site.split(",")):
		show_site(id)
		for i in SHOTS[id].size():
			if only != "" and not Array(only.split(",")).any(func(q: String) -> bool: return String(SHOTS[id][i][0]).contains(q)):
				continue
			_shot(i)
			_at_hour(shot_hour)
			for k in 3:
				await get_tree().process_frame
			await _settle()
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(out.path_join("%s_%s.png" % [id, SHOTS[id][i][0]]))
			print("%s: %.1f million triangles drawn, shadows counted, in %d calls" % [SHOTS[id][i][0], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1.0e6, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--kf-room=") and _darling != null:                # --kf-room=<piece id>,...: from inside the door
				for q: String in a.get_slice("=", 1).split(","):
					_look_in(q)
					await _settle()
					await RenderingServer.frame_post_draw
					get_viewport().get_texture().get_image().save_png(out.path_join("room_%s.png" % q))
	get_tree().quit()


## whatever Darling draws only near the eye, all of it there
func _settle() -> void:
	while _darling != null and _darling.near(_cam.global_position):
		await get_tree().process_frame
	if _darling != null:
		_darling.people.settle(_cam.global_position)
	for k in 2:
		await get_tree().process_frame


## stand in a room's back corner, looking across it at the door
func _look_in(id: String) -> void:
	var l: Dictionary = _darling.rooms.at[id]
	var r: Dictionary = _darling.rooms.doc().rooms[l.key]
	var b: Array = r.box
	var f := 0.42 if r.poly.size() == 4 else 0.30
	_cam.near = 0.1
	_cam.fov = 84.0
	_cam.global_position = _darling.rooms.world(l, (b[0] + b[2]) * 0.5 + (b[2] - b[0]) * f, r.floor + 1.55, (b[1] + b[3]) * 0.5 - (b[3] - b[1]) * f)
	_cam.look_at(_darling.rooms.world(l, r.door.x - (b[2] - b[0]) * 0.12, r.floor + 0.75, r.door.z))


var _near_t := 0.0
func _process(dt: float) -> void:
	_near_t -= dt
	if _hint != null:
		_hint.text = HINT_FOOT if on_foot() else HINT_VIEW
	var here := Vector2(_cam.global_position.x, _cam.global_position.z)
	field.follow(here, on_foot(), on_foot() or _darling == null)
	if _core != null:
		var d: float = _core.dark(_cam.global_position)
		_env.ambient_light_energy = lerpf(0.42, 0.05, d)
		_lamp.visible = d > 0.25
	else:
		_lamp.visible = false
	if _darling != null and _near_t <= 0.0:
		_near_t = 0.2
		_darling.near(_cam.global_position)
	if clock != null and _darling != null:
		clock.advance(dt, func(d: float) -> void: _darling.people.step(d, _cam.global_position))
		_light(_darling.people.hour)


## the light every site but Darling keeps: late afternoon, from the west
func _afternoon() -> void:
	_sun.rotation_degrees = Vector3(-30, -78, 0)
	_sun.light_energy = 1.45
	_sun.light_color = Color(1.0, 0.90, 0.76)
	_env.ambient_light_energy = 0.42
	_sky.set_shader_parameter("day", 1.0)
	_sky.set_shader_parameter("dusk", 0.0)
	for m in [_earth, _steel]:
		m.set_shader_parameter("haze_col", Vector3(HAZE_COL.r, HAZE_COL.g, HAZE_COL.b))


func _at_hour(t: float) -> void:
	if _darling != null:
		_darling.people.hour = t
		_light(t)


## the sun over Darling at hour t: up in the east at half past five, down at half past six
func _light(t: float) -> void:
	var a := (t - 5.5) / 13.0 * PI
	var up := sin(a)
	var d := Vector3(cos(a), 0.0, 0.0).rotated(Vector3.UP, deg_to_rad(-12.0)) + Vector3(0.0, up, 0.0)      # toward the sun
	var day := smoothstep(-0.16, 0.14, up)
	var low := smoothstep(0.42, 0.04, absf(up))
	_sun.basis = Basis.looking_at(-Vector3(d.x, maxf(d.y, 0.02), d.z).normalized())
	_sun.light_energy = lerpf(1.6, 0.95, maxf(up, 0.0)) * smoothstep(-0.02, 0.10, up)
	_sun.light_color = Color(1.0, 0.97, 0.92).lerp(Color(1.0, 0.66, 0.38), low)
	_sky.set_shader_parameter("day", day)
	_sky.set_shader_parameter("dusk", low * day)
	_env.ambient_light_energy = lerpf(0.10, 0.42, day)                          # starlight, not nothing
	_darling.dress.dark(1.0 - smoothstep(0.1, 0.7, day))
	for m in [_earth, _steel]:
		m.set_shader_parameter("haze_col", Vector3(HAZE_COL.r, HAZE_COL.g, HAZE_COL.b) * lerpf(0.02, 1.0, day))


func on_foot() -> bool:
	return _foot != null and _foot.is_physics_processing()


## go on foot from (s, c) looking toward (s1, c1): Darling's streets, or the open field anywhere else
func walk(s: float, c: float, s1: float, c1: float) -> void:
	var from := _xz(s, c)
	for n in _litter.get_children():
		n.free()
	if _darling != null:
		while not _darling.solid():
			await get_tree().process_frame
		field.now(from, true)
	else:
		field.now(from, true)
		from = field.open(from)
	field.stand(from, true)
	if _foot == null:
		_foot = Walk.new()
		add_child(_foot)
	_cam.near = 0.12
	_cam.fov = 72.0
	_foot.start(self, from, _xz(s1 - s, c1 - c))
	_foot.set_physics_process(true)


## after a death: all as it was last kept
func back() -> void:
	var from: Vector3 = _foot.began
	_foot.scavenge.close()
	save.restore(_foot.scavenge.salvage, _foot.hurt)
	save.doors()
	if save.site() == site:
		await resume()
		return
	var o := Vector2(from.x, from.z)                                            # never saved here: where this walk set out
	await walk(o.dot(_ax), o.dot(_side), o.dot(_ax) + 1.0, o.dot(_side))
	_foot.position = from + Vector3(0, 0.05, 0)


## on foot again where one was
func resume() -> void:
	var r: Dictionary = save.rec
	var p := Vector3(r.pos[0], r.pos[1], r.pos[2])
	if _darling != null and r.get("hour") != null:
		_darling.people.hour = r.hour
	var o := Vector2(p.x, p.z)
	await walk(o.dot(_ax), o.dot(_side), o.dot(_ax) + 1.0, o.dot(_side))
	if _darling != null:
		_darling.collide.near(p)
	field.stand(o, true)
	_foot.position = p + Vector3(0, 0.05, 0)
	_foot.stood = p
	_foot.yaw = r.yaw
	_foot.pitch = r.pitch


func _exit_tree() -> void:
	save.keep()
	field.wait()


## on foot where the eye is, looking the way it looks
func walk_here() -> void:
	if _foot != null and _foot.hurt.dead:
		back()
		return
	if _darling != null:
		walk(-500.0, 9.0, -400.0, 0.0)
		return
	var p := Vector2(_cam.global_position.x, _cam.global_position.z)
	var f := -_cam.global_basis.z
	var t := p + Vector2(f.x, f.z).normalized() * 10.0
	var eye := _cam.global_position
	var under := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(eye, eye - Vector3(0, 6, 0)))
	walk(p.dot(_ax), p.dot(_side), t.dot(_ax), t.dot(_side))
	if not under.is_empty() and under.position.y > height(eye.x, eye.z) + 3.0:   # up in a wreck: on the floor one looks from
		_foot.position = under.position + Vector3(0, 0.1, 0)


var _view := 0                    # the shot last taken


## the keys, along the foot of the window: this scene has no menu of its own to say them
var _hint: Label
func _hint_up() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Hint"
	add_child(layer)
	_hint = Label.new()
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_hint.add_theme_constant_override("outline_size", 5)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 14)
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_hint)


const HINT_VIEW := "F: go on foot    [ and ]: the next view    F2: back to the menu"
const HINT_FOOT := "W A S D: walk    Shift: run    Space: jump    E: search    I: what you carry    F5: save    Esc: free the mouse    [ and ]: views    F2: back to the menu"


func _unhandled_key_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_F2:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		KratorGalleryNav.return_to_gallery(get_tree())
		return
	if e is InputEventKey and e.pressed and e.keycode == KEY_F:
		walk_here()
	if e is InputEventKey and e.pressed and e.keycode >= KEY_1 and e.keycode < KEY_1 + mini(9, SHOTS[site].size()):
		_shot(e.keycode - KEY_1)
	if e is InputEventKey and e.pressed and e.keycode in [KEY_BRACKETLEFT, KEY_BRACKETRIGHT]:
		_shot(posmod(_view + (1 if e.keycode == KEY_BRACKETRIGHT else -1), SHOTS[site].size()))


# ---- the ground ----

func _xz(s: float, c: float) -> Vector2:
	return _ax * s + _side * c


func _cell(x: int, y: int) -> float:
	return _h[clampi(y, 0, _m - 1) * _n + clampi(x, 0, _n - 1)]


func _land(x: float, z: float) -> float:
	var px := x / 2000.0 + _px.x - _g0.x
	var pz := z / 2000.0 + _px.y - _g0.y
	var ix := floori(px)
	var iz := floori(pz)
	var r: Array[float] = []
	for j in range(-1, 3):
		r.append(cubic_interpolate(_cell(ix, iz + j), _cell(ix + 1, iz + j), _cell(ix - 1, iz + j), _cell(ix + 2, iz + j), px - ix))
	var rough := 3.0 if site == "kf-suntube-2" else (1.0 if site == "kf-darling" else 14.0)                        # the playa is flat
	return cubic_interpolate(r[1], r[2], r[0], r[3], pz - iz) + _noise.get_noise_2d(x, z) * rough + _noise.get_noise_2d(x * 7.0, z * 7.0) * rough * 0.12


func height(x: float, z: float) -> float:
	var h := _land(x, z)
	var p := Vector2(x, z)
	var s := p.dot(_ax)
	var c := p.dot(_side)
	match site:
		"kf-wreck":
			var ac := absf(c)
			var run := smoothstep(-44000.0, -35000.0, s) * (1.0 - smoothstep(NOSE, NOSE + 900.0, s))
			h -= 110.0 * run * (1.0 - smoothstep(1900.0, 2900.0, ac))
			h += 90.0 * run * exp(-pow((ac - 3500.0) / 420.0, 2.0)) * (0.7 + _noise.get_noise_2d(x * 1.7, z * 1.7))
			if s > NOSE - 1500.0:
				var e := Vector2((s - NOSE) / (CAP + 500.0), c / (RX + 500.0)).length()
				h += 260.0 * exp(-pow((e - 1.0) / 0.22, 2.0)) * smoothstep(NOSE - 1500.0, NOSE + 300.0, s)
			if s > TAIL and s < NOSE:                                           # sand banked against the hull inside
				h += 150.0 * smoothstep(1500.0, 3000.0, ac) * (1.0 - smoothstep(3000.0, 3500.0, ac)) * (0.6 + 1.6 * maxf(0.0, _noise.get_noise_2d(x * 0.8, z * 0.8)))
		"kf-north-cap":
			h += 110.0 * exp(-pow((s - 1250.0) / 420.0, 2.0) - pow(c / 1700.0, 2.0))
		"kf-suntube-2":
			var d := p.length()
			h += 26.0 * exp(-pow((d - 110.0) / 45.0, 2.0)) - 14.0 * exp(-pow(d / 70.0, 2.0))
		"kf-dock", "kf-valley":
			var half := 330.0 if site == "kf-dock" else 520.0
			var run := smoothstep(-5200.0, -3600.0, s) * (1.0 - smoothstep(-500.0, 100.0, s))
			h -= 16.0 * run * (1.0 - smoothstep(half * 0.7, half, absf(c)))
			h += 13.0 * run * exp(-pow((absf(c) - half * 1.12) / 60.0, 2.0))
			h += 34.0 * exp(-pow((s - 720.0) / 150.0, 2.0) - pow(c / (half * 1.4), 2.0))
	for d: Vector4 in _dents.get(Vector2i(floori(x / 1000.0), floori(z / 1000.0)), []):
		var q := Vector2(x - d.x, z - d.y).length() / d.z
		if q < 2.2:
			h += d.w * (0.7 * exp(-pow((q - 1.15) / 0.3, 2.0)) - (1.0 - smoothstep(0.4, 1.0, q)))
		var fs := Vector2(x - d.x, z - d.y).dot(TRACK) / d.z                    # and the furrow it ploughed getting there
		if fs < 0.0 and fs > -6.0:
			var fc := absf(Vector2(x - d.x, z - d.y).dot(Vector2(-TRACK.y, TRACK.x))) / d.z
			h += d.w * smoothstep(-6.0, -3.0, fs) * smoothstep(0.0, -0.8, fs) * (0.6 * exp(-pow((fc - 1.0) / 0.22, 2.0)) - 0.9 * (1.0 - smoothstep(0.45, 0.85, fc)))
	return h


## the sand as it is drawn round e, finest underfoot. Reads only, so a worker can do it
func ground_arrays(e: Vector2) -> Array:
	var na := 320
	var nr := 230
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in nr:
		var rad := 0.0 if j == 0 else 1.2 * pow(200000.0 / 1.2, float(j - 1) / (nr - 2))
		for i in na:
			var a := TAU * i / na
			var x := e.x + cos(a) * rad
			var z := e.y + sin(a) * rad
			v.append(Vector3(x, height(x, z), z))
	var n := PackedVector3Array()
	n.resize(v.size())
	for j in nr - 1:
		for i in na:
			var a := j * na + i
			var b := j * na + (i + 1) % na
			for t in [[a, a + na, b], [b, a + na, b + na]]:
				ix.append_array([t[0], t[1], t[2]])
				var m: Vector3 = (v[t[2]] - v[t[0]]).cross(v[t[1]] - v[t[0]])
				if m.length_squared() > 0.0:
					m = m.normalized()
				for k in t:
					n[k] += m
	for k in n.size():
		n[k] = n[k].normalized() if n[k].length_squared() > 0.0 else Vector3.UP
		if n[k].y < 0.0:
			n[k] = -n[k]
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_INDEX] = ix
	return arr


func ground_up(arr: Array) -> void:
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_ground.mesh = m


# ---- a site and its shots ----

func show_site(id: String) -> void:
	field.wait()
	site = id
	var d: Dictionary = _all[id]
	_darling = null
	_core = null
	_afternoon()
	_px = Vector2(d.px[0], d.px[1])
	field.clear()
	_dents.clear()
	for n in _piece.get_children():
		n.free()
	_earth.set_shader_parameter("salt", 0.85 if id == "kf-suntube-2" else 0.0)
	_ax = _down_the_chasm() if id == "kf-north-cap" else TRACK
	_side = Vector2(-_ax.y, _ax.x)
	_base = height(0.0, 0.0)
	_shape_up()
	var sh := KFShell.new()
	match id:
		"kf-wreck": _wreck(sh)
		"kf-north-cap": _north_cap(sh)
		"kf-suntube-2": _tube(sh, 1600.0, 57.0)
		"kf-dock": _dock(sh)
		"kf-valley": _valley(sh)
		"kf-darling":
			_tube(sh, 1100.0, 0.0)
			_terrace(sh)
		"kf-lattice-1", "kf-lattice-2", "kf-lattice-3": _lattice(sh, int(id.right(1)))
	if not sh.v.is_empty():
		_show(sh.mesh())
	if id == "kf-wreck":
		_core = Core.new()
		_core.build(self)
	if on_trail():
		var o := _px * 2000.0
		var towers: Array = _trail.towers(o.x, o.y, 26000.0)
		for t in towers:
			_dent(Vector2(t[0], t[1]) - o, t[2])
		for t in towers:
			field.lay(field.base, Vector2(t[0], t[1]) - o, t[2], t[3], t[4])
	if not id.begins_with("trail"):
		_strew(float(d.size_m))
	print("%s: %d plates and ribs kept, %d left out as floating, %d points snapped off, longest one-footed overhang %d m, ground %d m" % [id, sh.kept, sh.dropped, sh.snapped, sh.worst, _base])


## which way the north cap faces: it rolled to a stop across its chasm, so it looks along the lowest open ground
func _down_the_chasm() -> Vector2:
	var best := INF
	var way := TRACK
	for k in 72:
		var d := Vector2.from_angle(TAU * k / 72.0)
		var top := -INF
		for m in range(1, 15):
			top = maxf(top, _land(d.x * m * 500.0, d.y * m * 500.0))
		if top < best:
			best = top
			way = -d
	return way


func _show(m: ArrayMesh) -> void:
	var i := MeshInstance3D.new()
	i.mesh = m
	i.material_override = _steel
	i.extra_cull_margin = 16000.0
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var tri := m.create_trimesh_shape() as ConcavePolygonShape3D
	tri.backface_collision = true                                               # plate is solid from either side
	col.shape = tri
	body.add_child(col)
	i.add_child(body)
	_piece.add_child(i)


func _shot(i: int) -> void:
	_view = i
	if _foot != null:
		_foot.set_physics_process(false)
		_foot.scavenge.rest()
	field.unstand()
	_cam.near = 0.5
	var q: Array = SHOTS[site][i]
	if q.size() == 3:                                                           # beside the nearest piece from q[1] to q[2] metres across, the sun behind the eye
		var near := field.nearest(q[1], q[2])
		if near.is_empty():
			return
		var best: Vector2 = near[3]
		var d: float = near[2]
		var o := best + Vector2(sin(deg_to_rad(-78.0 + 35.0)), cos(deg_to_rad(-78.0 + 35.0))) * (d * 1.45 + 5.0)
		q = [q[0], o.dot(_ax), o.dot(_side), 1.7, best.dot(_ax), best.dot(_side), height(best.x, best.y) - _base + d * (0.22 if d < 60.0 else 0.36), 66.0 if d < 60.0 else 74.0]
	var e := _xz(q[1], q[2])
	_cam.position = Vector3(e.x, height(e.x, e.y) + float(q[3]), e.y)
	if q.size() > 8:
		_cam.position.y = _base + float(q[8])
	if float(q[3]) < 0.0:                                                       # on the terrace's sixth step
		_cam.position.y = _base + 1.5 + 5 * 9.5 + 1.7
	_cam.fov = q[7]
	var t := _xz(q[4], q[5])
	var d2 := (t - e).length_squared()
	_cam.look_at(Vector3(t.x, _base + float(q[6]) - d2 / 9600000.0, t.y))
	_sun.directional_shadow_max_distance = clampf(sqrt(d2) * 2.6, 900.0, 26000.0)
	for n in _litter.get_children():
		n.free()
	var low: bool = float(q[3]) >= 0.0 and float(q[3]) <= 10.0 and q.size() <= 8
	field.now(e, low)
	if not low or _hint != null:                                                # (the figure is for the survey's shots, --kf-out, not for a player)
		return
	if _darling != null and KratorSimCrowd.has_character_pieces():              # its own people give the scale
		return
	var f := (t - e).normalized()
	var w := e + f * 26.0 + Vector2(-f.y, f.x) * 3.0                            # one person, 1.8 m, 26 m off
	var y := height(w.x, w.y)
	var b := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.height = 1.8
	cm.radius = 0.24
	b.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.70, 0.16, 0.08)
	b.material_override = mat
	b.position = Vector3(w.x, y + 0.9, w.y)
	_litter.add_child(b)


# ---- the pieces ----

func _r(a: int, b: int, salt: String) -> float:
	return KRand.unit(KRand.hash_ints((site + "|" + salt).hash() & 0x7fffffff, [a, b]))


func _p(s: float, c: float, y: float) -> Vector3:                               # along, across, metres over the site's base
	var w := _xz(s, c)
	return Vector3(w.x, _base + y, w.y)


func _buried(p: Vector3, _i: int, _j: int) -> bool:
	return p.y < height(p.x, p.z) - 1.0


func _n3(p: Vector3, scale: float) -> float:
	return _noise.get_noise_3d(p.x * scale, p.y * scale, p.z * scale)


func _hull(s: float, th: float) -> Vector3:
	var f := 1.0
	if s > NOSE:
		f = sqrt(maxf(0.0, 1.0 - pow((s - NOSE) / CAP, 2.0)))
	return _p(s, cos(th) * RX * f, CY + sin(th) * RY * f)


func _wreck_gone(s: float, th: float) -> float:
	var open := smoothstep(NOSE + 300.0, TAIL, s)
	return 0.30 + 0.42 * open + 0.20 * maxf(0.0, sin(th)) + 1.35 * _n3(_hull(s, th), 0.75) + 0.22 * _n3(_hull(s, th), 4.0)


func _wreck(sh: KFShell) -> void:
	var nb := 100                                                               # 50 m along the barrel, then 26 round the cap
	var nu := nb + 26
	var nv := 264
	var at := func(i: int) -> float:
		return TAIL + 50.0 * i if i <= nb else NOSE + CAP * sin(PI / 2 * float(i - nb) / 26.0) * 0.996
	var ang := func(j: int) -> float: return deg_to_rad(-42.0 + float(j))
	var g: Dictionary = sh.build({"nu": nu, "nv": nv,
		"pos": func(i: int, j: int) -> Vector3:
			var s: float = at.call(i)
			var th: float = ang.call(j)
			var p := _hull(s, th)
			var g := _wreck_gone(s, th)
			var mid := _p(s, 0.0, CY)
			var into := (mid - p) / maxf(1.0, (mid - p).length())
			p += into * (190.0 * maxf(0.0, _n3(p, 0.6)) + 150.0 * smoothstep(0.62, 1.15, g))      # stove in, and torn ends curl inward
			p.y -= 330.0 * smoothstep(NOSE, TAIL, s) * maxf(0.0, sin(th)) + 110.0 * smoothstep(0.62, 1.15, g) * maxf(0.0, sin(th))
			return p + Vector3(_r(i, j, "x") - 0.5, _r(i, j, "y") - 0.5, _r(i, j, "z") - 0.5) * 5.0,
		"gone": func(i: int, j: int) -> float: return _wreck_gone(at.call(i), ang.call(j)) + (_r(i, j, "g") - 0.5) * 0.10,
		"skin_ok": func(i: int, j: int) -> bool: return i >= nb or fposmod(float(j) - 42.0 + 22.0, 120.0) < 60.0,       # land strips; the windows' glass is gone
		"anchor": _buried, "skin": 0.45, "rib": 0.72, "ru": 5, "rv": 6, "mu": 10, "mv": 12, "wu": 16.0, "wv": 14.0, "mw": 58.0, "truss": 70.0,
		"centre": func(i: int, _j: int) -> Vector3: return _p(at.call(i), 0.0, CY)})
	var hub := NOSE - 500.0                                                     # the hub in the end cap, and the sun tube fallen from it
	_drum(sh, _p(hub, 0.0, CY), _p(NOSE + CAP * 0.97, 0.0, CY), 260.0, 0.35)
	_inside = Inside.new()
	_inside.build(self, sh, g)
	for k in 9:                                                                 # spokes from the hub to the frame the cap hangs on
		var th := deg_to_rad(8.0 + 20.5 * k)
		if k != 2 and k != 5:
			var o := _p(hub + 60.0, 0.0, CY)
			var e := _hull(NOSE, th)
			sh.beam(o + (e - _p(NOSE, 0.0, CY)).normalized() * 256.0, e, 44.0)     # from the hub's rim: the chamber inside it is clear


## a tube of ribs and torn plate between two points
func _drum(sh: KFShell, a: Vector3, b: Vector3, r: float, rot: float) -> void:
	var f := (b - a).normalized()
	var u := Vector3.UP.cross(f).normalized() * r
	var v := f.cross(u).normalized() * r
	var nu := maxi(6, int(a.distance_to(b) / (r * 0.4)))
	sh.build({"nu": nu, "nv": 24, "wrap": true,
		"pos": func(i: int, j: int) -> Vector3: return a.lerp(b, float(i) / nu) + (u * cos(TAU * j / 24) + v * sin(TAU * j / 24)) * (1.0 + 0.12 * (_r(i, j, "drum") - 0.5)),
		"gone": func(i: int, j: int) -> float: return 0.5 + rot * 0.6 + 1.6 * _n3(a.lerp(b, float(i) / nu) + u * cos(TAU * j / 24) + v * sin(TAU * j / 24), 60.0 / r),
		"anchor": func(_q: Vector3, i: int, _j: int) -> bool: return i == 0 or i == nu,
		"skin": 0.62, "rib": 0.95, "ru": 3, "rv": 4, "wu": r * 0.12, "wv": r * 0.08})


## half the north end cap, on edge in its chasm: a dish 3.2 km across whose inner face is still stepped
func _north_cap(sh: KFShell) -> void:
	var nu := 56
	var nv := 150
	var lean := deg_to_rad(14.0)
	var pos := func(i: int, j: int) -> Vector3:
		var q := 0.12 + 0.88 * float(i) / nu
		var th := deg_to_rad(-25.0 + 230.0 * j / nv)
		var step := floorf(q * 14.0) / 14.0 + 0.02 * fposmod(q * 14.0, 1.0)
		var deep := 760.0 * sqrt(1.0 - pow(step * 0.93, 2.0))
		var y := sin(th) * q * 1600.0
		var p := _p(deep * cos(lean) + y * sin(lean) - 250.0, cos(th) * q * 1600.0, 40.0 + y * cos(lean) - deep * sin(lean))
		return p + Vector3(_r(i, j, "x") - 0.5, _r(i, j, "y") - 0.5, _r(i, j, "z") - 0.5) * 9.0
	sh.build({"nu": nu, "nv": nv, "pos": pos,
		"gone": func(i: int, j: int) -> float:
			var p: Vector3 = pos.call(i, j)
			return 0.36 + 0.34 * smoothstep(0.55, 1.0, float(i) / nu) + 1.35 * _n3(p, 1.1) + 0.3 * _n3(p, 5.0) + 0.25 * smoothstep(0.55, 1.0, float(j) / nv),
		"anchor": _buried, "skin": 0.56, "rib": 0.86, "ru": 4, "rv": 5, "mu": 28, "mv": 10, "wu": 13.0, "wv": 15.0, "mw": 34.0})


func _tube(sh: KFShell, long: float, tilt: float) -> void:
	var r := 34.0
	var nu := int(long / 8.0)
	var nv := 30
	var line := func(t: float) -> Vector3:                                      # t in metres from the lower end
		if tilt > 0.0:                                                          # a spear, a little bent, 260 m of it in the ground
			var a := deg_to_rad(tilt)
			return _p((t - 260.0) * cos(a) + 40.0 * pow(t / long, 3.0), 26.0 * sin(t / long * 2.4), (t - 260.0) * sin(a))
		var c := t - 430.0                                                      # lying crosswise, as it rolled to rest; broken at the gate and past the south wall
		var q := Darling.tube_at(c, 0.0)
		var w := _xz(q.x, q.y)
		return Vector3(w.x, _land(w.x, w.y) + 12.0 + 5.0 * sin(c * 0.011), w.y)
	var pos := func(i: int, j: int) -> Vector3:
		var t := long * i / nu
		var o: Vector3 = line.call(t)
		var f: Vector3 = (line.call(t + 4.0) - line.call(t - 4.0)).normalized()
		var u := (Vector3.UP if absf(f.y) < 0.9 else Vector3.RIGHT).cross(f).normalized()
		var th := TAU * j / nv
		var k := r * (1.0 + 0.10 * (_r(i, j, "k") - 0.5) - 0.18 * maxf(0.0, _noise.get_noise_2d(t * 9.0, th * 300.0)))
		return o + (u * cos(th) + f.cross(u) * sin(th)) * k
	sh.build({"nu": nu, "nv": nv, "wrap": true, "pos": pos,
		"gone": func(i: int, j: int) -> float:
			var t := long * i / nu
			var ends := 0.75 * smoothstep(long - 260.0, long, t) if tilt > 0.0 else 1.6 * exp(-pow((t - 430.0) / 24.0, 4.0)) + 0.6 * exp(-pow((t - 785.0) / 30.0, 2.0))
			return 0.36 + ends + 1.5 * _n3(pos.call(i, j), 9.0) + 0.20 * (_r(i, j, "g") - 0.5),
		"anchor": _buried, "skin": 0.52, "rib": 0.92, "ru": 3, "rv": 5, "mu": 12, "wu": 1.3, "wv": 1.6, "mw": 3.6})


func tube_kink(c: float) -> float:
	return 9.0 * smoothstep(-20.0, 20.0, c) - 40.0 * smoothstep(340.0, 400.0, c)


## the north dock: its bearing ring stood on edge like a wheel, and the docking drum with its berths beside it
func _dock(sh: KFShell) -> void:
	var lean := deg_to_rad(17.0)
	var ring := func(i: int, j: int, r0: float, tube: float, ni: int, nj: int) -> Vector3:
		var th := TAU * i / ni
		var ph := TAU * j / nj
		var rr := r0 + cos(ph) * tube
		var y := sin(th) * rr
		var a := sin(ph) * tube * 0.8
		return _p(a * cos(lean) + y * sin(lean), cos(th) * rr, 235.0 + y * cos(lean) - a * sin(lean))
	sh.build({"nu": 120, "nv": 14, "wrap": true, "pos": func(i: int, j: int) -> Vector3: return ring.call(i, j, 400.0, 44.0, 120, 14),
		"gone": func(i: int, j: int) -> float: return 0.40 + 1.5 * _n3(ring.call(i, j, 400.0, 44.0, 120, 14), 5.0) + 0.6 * exp(-pow((i - 38.0) / 5.0, 2.0)),
		"anchor": _buried, "skin": 0.55, "rib": 0.95, "ru": 2, "rv": 2, "mu": 10, "wu": 3.5, "wv": 4.0, "mw": 9.0})
	for k in 10:                                                                # spokes to the inner race; three are gone, and none hangs from the break
		if k in [2, 3, 7]:
			continue
		var i := k * 12
		sh.beam(ring.call(i, 7, 400.0, 44.0, 120, 14), _p(0.0, 0.0, 235.0) + (ring.call(i, 0, 60.0, 1.0, 120, 14) - _p(0.0, 0.0, 235.0)), 13.0)
	for i in 24:
		sh.beam(ring.call(i, 0, 60.0, 1.0, 24, 14), ring.call(i + 1, 0, 60.0, 1.0, 24, 14), 17.0)
	var a := _p(-330.0, -560.0, 38.0)
	var b := _p(210.0, -640.0, 60.0)
	_grounded_drum(sh, a, b, 112.0)
	var f := (b - a).normalized()
	for k in 5:                                                                 # berth arms, thrown out of the drum, their ends in the sand
		var o := a.lerp(b, 0.12 + 0.19 * k)
		var out := (f.cross(Vector3.UP).normalized() * (1.0 if k % 2 == 0 else -1.0) + Vector3.UP * (0.55 - 0.1 * k)).normalized()
		var tip := o + out * (190.0 + 60.0 * _r(k, 0, "arm"))
		sh.beam(o, tip, 15.0)
		sh.beam(tip, Vector3(tip.x + out.x * 60.0, height(tip.x + out.x * 60.0, tip.z + out.z * 60.0) - 6.0, tip.z + out.z * 60.0), 9.0)


func _grounded_drum(sh: KFShell, a: Vector3, b: Vector3, r: float) -> void:
	var f := (b - a).normalized()
	var u := Vector3.UP.cross(f).normalized() * r
	var v := f.cross(u)
	var nu := 44
	var pos := func(i: int, j: int) -> Vector3:
		return a.lerp(b, float(i) / nu) + (u * cos(TAU * j / 40) + v * sin(TAU * j / 40)) * (1.0 - 0.16 * maxf(0.0, _noise.get_noise_2d(i * 60.0, j * 60.0)))
	sh.build({"nu": nu, "nv": 40, "wrap": true, "pos": pos, "gone": func(i: int, j: int) -> float: return 0.42 + 1.5 * _n3(pos.call(i, j), 6.0) + 0.12 * (_r(i, j, "g") - 0.5),
		"anchor": _buried, "skin": 0.56, "rib": 0.95, "ru": 4, "rv": 5, "mu": 8, "wu": 3.0, "wv": 3.0, "mw": 8.0})


## a slab of valley floor, one edge dug in and the other in the air, with its street grid and the shells of its houses
func _valley(sh: KFShell) -> void:
	var tilt := deg_to_rad(11.0)
	var top := func(s: float, c: float) -> Vector3:                             # the slab's own plane, bowed as the hull was
		var y := (420.0 - s) * sin(tilt) - 45.0 + c * c / 6400.0
		return _p(s * cos(tilt), c, y)
	var gone := func(s: float, c: float) -> float:
		var edge := maxf(smoothstep(430.0, 660.0, absf(s)), smoothstep(290.0, 460.0, absf(c)))
		return 0.05 + 0.75 * edge + 0.9 * _noise.get_noise_2d(s * 4.0 + 900.0, c * 4.0)
	var at := func(i: int, j: int) -> Vector2: return Vector2(-660.0 + 20.0 * i + 8.0 * (_r(i, j, "x") - 0.5), -460.0 + 20.0 * j + 8.0 * (_r(i, j, "z") - 0.5))
	var g: Dictionary = sh.build({"nu": 66, "nv": 46, "pos": func(i: int, j: int) -> Vector3:
			var q: Vector2 = at.call(i, j)
			return top.call(q.x, q.y),
		"gone": func(i: int, j: int) -> float:
			var q: Vector2 = at.call(i, j)
			return gone.call(q.x, q.y),
		"soil": func(_i: int, _j: int) -> float: return 0.75, "anchor": _buried, "skin": 0.52, "rib": 0.0})
	var under := func(i: int, j: int) -> Vector3:
		var q := Vector2(-660.0 + 40.0 * i, -460.0 + 40.0 * j)
		return top.call(q.x, q.y) - Vector3(0, 46.0, 0)
	var u: Dictionary = sh.build({"nu": 33, "nv": 23, "pos": under, "gone": func(i: int, j: int) -> float: return gone.call(-660.0 + 40.0 * i, -460.0 + 40.0 * j) + 0.3 * _n3(under.call(i, j), 5.0),
		"anchor": _buried, "skin": 0.30, "rib": 0.72, "ru": 1, "rv": 2, "mu": 4, "wu": 5.0, "wv": 5.0, "mw": 13.0})
	for i in 34:                                                                # the webs between the floor and the hull's frames
		for j in 24:
			if u.held.has(i * u.w + j) and g.held.has(i * 2 * g.w + j * 2):
				sh.beam(g.pts[i * 2 * g.w + j * 2] - Vector3(0, 1, 0), under.call(i, j), 3.2)
	for i in range(-15, 16):                                                    # blocks of 40 m, a street every third
		for j in range(-11, 12):
			if posmod(i, 4) == 0 or posmod(j, 4) == 0 or _r(i, j, "house") < 0.22:
				continue
			var s := i * 36.0
			var c := j * 36.0
			var cell := Vector2i(int((s + 660.0) / 20.0), int((c + 460.0) / 20.0))
			var whole := true
			for a in range(-1, 2):
				for b in range(-1, 2):
					whole = whole and g.up.has((cell.x + a) * g.w + cell.y + b)
			if whole:
				_shell_house(sh, top.call(s, c), Basis(_p(1, 0, 0) - _p(0, 0, 0), Vector3.UP, _p(0, 1, 0) - _p(0, 0, 0)).rotated(Vector3(_side.x, 0, _side.y), -tilt), i, j)


func _shell_house(sh: KFShell, o: Vector3, b: Basis, i: int, j: int, big := 1.0) -> void:
	var w := (9.0 + 5.0 * _r(i, j, "w")) * big
	var d := (9.0 + 5.0 * _r(i, j, "d")) * big
	var tall := 6.0 + 30.0 * pow(_r(i, j, "h"), 2.2)
	var c := [Vector2(-w, -d), Vector2(w, -d), Vector2(w, d), Vector2(-w, d)]
	for k in 4:                                                                 # four walls, their tops broken in steps
		var p: Vector2 = c[k]
		var q: Vector2 = c[(k + 1) % 4]
		for m in 4:
			var h := tall * (0.35 + 0.75 * _r(i * 40 + k, j * 40 + m, "wall"))
			var a := p.lerp(q, m / 4.0)
			var e := p.lerp(q, (m + 1) / 4.0)
			var pa := o + b * Vector3(a.x, -4.0, a.y)
			var pe := o + b * Vector3(e.x, -4.0, e.y)
			sh.quad(pa, pe, pe + b.y * (h + 4.0), pa + b.y * (h + 4.0), Color(0, 0.45, 0.85))


## Darling's east side: a piece of end cap lying on its back, its farm steps nearly level
func _terrace(sh: KFShell) -> void:
	var steps := 13
	var tread := 27.0
	var rise := 9.5
	var arc := 1300.0
	var pos := func(i: int, j: int) -> Vector3:                                 # i: 4 to a step (three on the tread, one up the riser)
		var k := i / 4
		var q := i % 4
		var run := k * tread + minf(q, 3.0) / 3.0 * tread
		var up := k * rise + (0.0 if q < 3 else 0.0)
		if q == 0 and k > 0:
			run = k * tread
		var a := (j - 35.0) * 10.0 / arc
		var o := Darling.cap_at(a * arc, run)
		var w := _xz(o.x, o.y)
		return Vector3(w.x, _base + 1.5 + up, w.y)
	var gone := func(i: int, j: int) -> float:
		var k := float(i / 4) / steps
		var edge := smoothstep(20.0, 36.0, absf(j - 35.0) + 9.0 * _noise.get_noise_2d(i * 45.0, 30.0))
		return 0.05 + 0.8 * edge + 0.55 * smoothstep(0.72, 1.0, k) + 0.8 * _noise.get_noise_2d(i * 28.0, j * 28.0)
	var g: Dictionary = sh.build({"nu": steps * 4, "nv": 70, "pos": pos, "gone": gone,
		"soil": func(i: int, _j: int) -> float: return 0.95 if i % 4 != 3 else 0.0,
		"anchor": func(p: Vector3, i: int, _j: int) -> bool: return i < 5 or p.y < height(p.x, p.z), "skin": 0.50, "rib": 0.0})
	# the hull behind and under it: ribs standing on past the last step like a broken comb
	var back := func(i: int, j: int) -> Vector3:
		var t := float(i) / 26.0
		var a := (j - 35.0) * 10.0 / arc
		var run := 60.0 + 330.0 * sin(t * PI * 0.5)
		var y := -30.0 + 290.0 * (1.0 - cos(t * PI * 0.5))
		var o := Darling.cap_at(a * arc, run)
		var w := _xz(o.x, o.y)
		return Vector3(w.x, _base + y, w.y) + Vector3(_r(i, j, "x") - 0.5, 0, _r(i, j, "z") - 0.5) * 3.0
	sh.build({"nu": 26, "nv": 70, "pos": back, "gone": func(i: int, j: int) -> float: return 0.18 + 0.55 * smoothstep(10.0, 26.0, i) + 0.4 * smoothstep(24.0, 36.0, absf(j - 35.0)) + 1.3 * _n3(back.call(i, j), 5.0),
		"anchor": _buried, "skin": 0.50, "rib": 0.84, "ru": 2, "rv": 2, "mu": 8, "mv": 8, "wu": 1.8, "wv": 3.2, "mw": 5.5})
	for k in range(1, steps):                                                   # posts from each riser to the hull's back, so the steps rest on something
		for j in range(8, 63, 6):
			if g.up.has(k * 4 * g.w + j):
				var p: Vector3 = pos.call(k * 4, j)
				sh.beam(p, Vector3(p.x, height(p.x, p.z) - 3.0, p.z), 3.0)
	_darling = Darling.new()
	_darling.build(self, sh, pos, g)


func _hut(sh: KFShell, p: Vector3, fr: Basis, a: int, b: int) -> void:
	var w := 3.2 + 2.4 * _r(a, b, "w")
	var d := 2.8 + 1.8 * _r(a, b, "d")
	var h := 2.8 + 2.6 * _r(a, b, "h")
	var t := fr.rotated(Vector3.UP, (_r(a, b, "yaw") - 0.5) * 0.7)
	var col := Color(0, 0.25 * _r(a, b, "c"), 0)
	sh.beam(p - t.x * w + t.y * (h * 0.5 - 0.7), p + t.x * w + t.y * (h * 0.5 - 0.7), d * 2.0, col, h + 1.4)
	var lean := 0.5 + _r(a, b, "roof")                                          # a sheet of hull for a roof, overhanging
	var r0 := p + t.y * (h + 0.1)
	sh.quad(r0 + t * Vector3(-w - 0.7, 0, -d - 0.8), r0 + t * Vector3(w + 0.7, 0, -d - 0.8), r0 + t * Vector3(w + 0.7, lean, d + 0.8), r0 + t * Vector3(-w - 0.7, lean, d + 0.8), Color(0, 0, 0))
	if _r(a, b, "lean") < 0.4:                                                  # a lean-to
		sh.beam(p + t * Vector3(-w * 0.4, 0.4, d + 1.4), p + t * Vector3(w * 0.6, 0.4, d + 1.4), 3.0, col, 2.6)


## the window lattices: 1 a curled wave of mullions, 2 folded down over the ground, 3 a vault with three of the habitat's ring frames in it
func _lattice(sh: KFShell, kind: int) -> void:
	var long: float = [0.0, 1800.0, 1400.0, 2200.0][kind]
	var r: float = [0.0, 640.0, 0.0, 860.0][kind]
	var nu := int(long / 25.0)
	var nv := 72
	var pos := func(i: int, j: int) -> Vector3:
		var s := long * (float(i) / nu - 0.5)
		var t := float(j) / nv
		var p: Vector3
		if kind == 2:
			var c := (t - 0.5) * 1150.0
			var w := _xz(s, c)
			var fold := 95.0 * absf(sin(s * 0.0062 + 0.5 + 0.0014 * c)) + 150.0 * maxf(0.0, _noise.get_noise_2d(w.x * 1.6, w.y * 1.6))
			p = Vector3(w.x, _land(w.x, w.y) - 14.0 + fold, w.y)
		else:
			var th := deg_to_rad(-14.0 + (142.0 if kind == 1 else 196.0) * t)
			var sag := 0.10 * smoothstep(0.4, 1.0, t) + 0.10 * sin(s * 0.004)
			p = _p(s, cos(th) * r * 1.15, sin(th) * r * (0.92 - sag))
		return p + Vector3(_r(i, j, "x") - 0.5, _r(i, j, "y") - 0.5, _r(i, j, "z") - 0.5) * 7.0
	sh.build({"nu": nu, "nv": nv, "pos": pos,
		"gone": func(i: int, j: int) -> float:
			var ends := smoothstep(0.30, 0.5, absf(float(i) / nu - 0.5))
			return 0.46 + 0.36 * ends + 0.25 * smoothstep(0.5, 1.0, float(j) / nv) * (1.0 if kind == 1 else 0.0) + 1.4 * _n3(pos.call(i, j), 1.7) + 0.16 * (_r(i, j, "g") - 0.5),
		"reach": 430.0 if kind == 1 else INF,
		"fall": func(p: Vector3, i: int, j: int) -> Vector3:                    # the far arm of the wave: dropped flat, crushed, a little turned
			var q := Vector2(p.x, p.z) - _side * (70.0 + 0.05 * (i - nu * 0.5) * 25.0) + _ax * 30.0
			var fold := 34.0 * absf(sin(i * 0.23 + j * 0.06)) + 40.0 * maxf(0.0, _noise.get_noise_2d(q.x * 2.2, q.y * 2.2))
			return Vector3(q.x, height(q.x, q.y) - 12.0 + maxf(0.0, p.y - _base - 430.0) * 0.22 + fold * 0.7, q.y),
		"anchor": _buried, "skin": 0.20, "rib": 0.70, "ru": 2, "rv": 4, "mu": 8, "mv": 12, "wu": 5.0, "wv": 7.0, "mw": 19.0, "truss": 26.0 if kind == 1 else 0.0,
		"centre": func(i: int, _j: int) -> Vector3: return _p(long * (float(i) / nu - 0.5), 0.0, 0.0)})
	if kind == 3:
		for k in 3:
			var s0 := -620.0 + 560.0 * k
			var ring := func(i: int, j: int) -> Vector3:
				var th := deg_to_rad(-12.0 + 204.0 * j / 90.0)
				return _p(s0 + (i * 40.0) + 130.0 * (k - 1) * sin(th), cos(th) * 1120.0, sin(th) * (980.0 - 70.0 * k))
			sh.build({"nu": 1, "nv": 90, "pos": ring, "gone": func(i: int, j: int) -> float: return 0.5 + 1.2 * _n3(ring.call(i, j), 1.6),
				"anchor": _buried, "skin": 0.5, "rib": 0.92, "ru": 1, "rv": 2, "mu": 1, "wu": 12.0, "wv": 10.0, "mw": 40.0, "truss": 46.0, "centre": func(_i: int, _j: int) -> Vector3: return _p(s0, 0.0, 0.0)})


# ---- the wreckage round it ----

## seven shapes, 100 units across, standing on y = 0 and reaching 25 under it
func _chunk(k: int, fine: int) -> ArrayMesh:
	var sh := KFShell.new()
	var pos := func(i: int, j: int) -> Vector3:
		var a := float(i) / fine - 0.5
		var b := float(j) / fine
		var p: Vector3
		match k:
			0: p = Vector3(a * 90.0, sin(b * 1.9 - 0.25) * 78.0, cos(b * 1.9 - 0.25) * 78.0 - 30.0)          # an arc of hull
			1: p = Vector3(a * 100.0, -22.0 + b * 62.0, b * 70.0 - 30.0 + 14.0 * sin(a * 5.0))                # a slab dug in at a slant
			2: p = Vector3(a * 26.0, sin(b * 2.9 - 0.3) * 66.0, cos(b * 2.9 - 0.3) * 56.0)                    # a hoop of ring frame
			3: p = Vector3(a * 100.0, 8.0 + sin(b * TAU) * 17.0, cos(b * TAU) * 17.0)                         # a pipe
			4: p = Vector3(a * 60.0, -20.0 + b * 118.0, 16.0 * b * b + 10.0 * sin(a * 4.0))                   # a standing blade
			5: p = Vector3(a * 80.0, 26.0 * sin(b * TAU) + 10.0, 26.0 * cos(b * TAU) * (1.0 + 0.4 * a))       # a crushed box
			_: p = Vector3(a * 100.0, -9.0 + 13.0 * absf(sin(a * 6.0 + b * 3.0)), (b - 0.5) * 90.0)           # sheet lying crumpled
		return p + Vector3(KRand.unit(KRand.hash_ints(4220, [k, i, j])) - 0.5, KRand.unit(KRand.hash_ints(4221, [k, i, j])) - 0.5, KRand.unit(KRand.hash_ints(4222, [k, i, j])) - 0.5) * 5.0
	sh.build({"nu": fine, "nv": fine, "pos": pos, "gone": func(i: int, j: int) -> float:
			var e := maxf(absf(float(i) / fine - 0.5) * 2.0, 0.0 if k == 3 or k == 5 else float(j) / fine)
			return 0.22 + 0.42 * pow(e, 3.0) + 0.9 * _noise.get_noise_3d(i * 1520.0 / fine, j * 1520.0 / fine, k * 777.0) + 0.12 * (KRand.unit(KRand.hash_ints(4203, [k, i, j])) - 0.5),
		"anchor": func(p: Vector3, _i: int, _j: int) -> bool: return p.y < 0.0,
		"skin": 0.0 if k == 2 else 0.46, "rib": 0.74, "ru": fine / 4 if k != 2 else fine / 2, "rv": maxi(2, fine / 4), "wu": 3.0, "wv": 2.4, "mw": 5.0, "mu": fine / 2})
	return sh.mesh()


## a surface with its smaller sizes made here: the project imports pictures without them
static func _tex(name: String, what: String) -> ImageTexture:
	# godot/data carries .gdignore, so the pack is never imported: read the webp itself
	var im := Image.load_from_file(TEX % [name, what])
	if im.is_compressed():
		im.decompress()
	im.generate_mipmaps()
	return ImageTexture.create_from_image(im)


## the hollow and furrow of a big piece, filed by 1 km cell
func _dent(w: Vector2, d: float) -> void:
	for a in range(floori((w.x - d * 5.4) / 1000.0), floori((w.x + d * 5.4) / 1000.0) + 1):
		for e in range(floori((w.y - d * 5.4) / 1000.0), floori((w.y + d * 5.4) / 1000.0) + 1):
			_dents.get_or_add(Vector2i(a, e), []).append(Vector4(w.x, w.y, d * 0.85, d * 0.07))


static var _shapes: Array[ArrayMesh] = []       # Darling's breaking-yard heaps (kf_darling.gd): its paths were walked out round these; the field's own pieces are kf_scrap.gd's


func _shape_up() -> void:
	if _shapes.is_empty():
		for fine in [16, 5]:
			for k in 7:
				_shapes.append(_chunk(k, fine))


func _strew(size: float) -> void:
	var heavy := site in ["kf-wreck", "kf-north-cap", "kf-dock", "kf-valley"]
	var big := site == "kf-wreck"
	# tier, how many, size from and to, how far along (short of the piece, past it) and across
	_tier("tower", 240 if big else (26 if heavy else (0 if site.begins_with("kf-lattice") else 5)), 60.0, 300.0 if heavy else 110.0, size)
	_tier("house", 4500 if big else (700 if heavy else 380), 8.0, 40.0, size)
	_tier("car", 7000 if big else 2200, 3.0, 8.0, size)


## the town has long since cut up what lay here
func _cleared(w: Vector2) -> bool:
	return site == "kf-darling" and w.dot(_ax) > -700.0 and w.dot(_ax) < 300.0 and absf(w.dot(_side)) < 720.0


## the sites the long trail runs through: its stops, and Darling, whose field it takes up again 4 km out
func on_trail() -> bool:
	return site.begins_with("trail") or site == "kf-darling"


## is this square wholly on the town's own solid ground
func paved(r: Rect2) -> bool:
	if _darling == null:
		return false
	for p: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
		var s := p.dot(_ax)
		var c := p.dot(_side)
		if s < Darling.PATCH[0] or s > Darling.PATCH[1] or c < Darling.PATCH[2] or c > Darling.PATCH[3]:
			return false
	return true


func _tier(tier: String, many: int, lo: float, hi: float, size: float) -> void:
	var lie := []
	var reach := 5600.0 if site == "kf-wreck" else size * 1.6 + 900.0
	for m in many:
		var u := _r(m, 1, tier)
		var s := -reach * 2.1 * pow(u, 1.5) + reach * 0.45 * _r(m, 2, tier)      # a tail back down the track, thick near the piece
		var g := sqrt(-2.0 * log(maxf(1e-6, _r(m, 3, tier)))) * cos(TAU * _r(m, 4, tier))
		var c := g * reach * (0.33 + 0.10 * u)
		var d := lo * pow(hi / lo, pow(_r(m, 5, tier), 2.6 if tier != "car" else 1.0))
		var w := _xz(s, c)
		var clear := true
		for q in SHOTS[site]:
			var e := _xz(q[1], q[2])
			var t := (_xz(q[4], q[5]) - e)
			var along := (w - e).dot(t.normalized())
			if (w - e).length() < 14.0 + d * 1.4 or (tier == "tower" and along > 0.0 and along < 900.0 and absf((w - e).cross(t.normalized())) < d + 60.0):
				clear = false
		if tier == "tower" and site != "kf-wreck" and w.length() < size * 0.5 + d:
			clear = false                                                       # not up through the piece itself
		if _cleared(w):
			clear = false
		if not clear:
			continue
		if tier == "tower":
			_dent(w, d)
		lie.append([w, d, _r(m, 6, tier), TAU * _r(m, 7, tier)])
	for q in lie:                                                               # once every furrow is cut
		field.lay(field.base, q[0], q[1], q[2], q[3])


func _many(m: ArrayMesh, at: Array, to: Node3D, mat: Material = _steel) -> void:
	if at.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	n.extra_cull_margin = 16000.0
	to.add_child(n)
