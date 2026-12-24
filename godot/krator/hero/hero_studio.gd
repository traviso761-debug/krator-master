extends Node3D
# The hero on plain ground in the rim's own light: to look at him, his clothes and his walk without the land round him.
#   godot --path godot res://hero_studio.tscn         # W and S pace, A and D turn, mouse orbits, wheel nearer, G a gust, R reset
#   ... -- --shot-batch=<json>    then quit. Each shot runs him on from the last at 1/60 s and takes one frame:
#        {"speed": 1.4, "secs": 2, "turn": 0, "wind": [x,y,z], "look": [yaw,pitch], "eye": [x,y,z], "at": [x,y,z], "fov": 30, "out": "abs.png"}
#        eye and at are his own: +z the way he faces, +x his left; with "fixed": true the camera goes along but does not turn with
#        him. "turn" is radians a second, + to his left. "reel": n takes n frames 1/30 s apart, out_0000.png and on
# Switches: --no-grade, --no-sway, --engine-light (the shaders' other half: the engine's ambient and fog), --debug=1|2|3,
# --set=name:value,... (any setting of his shaders, for trials),
# --body=man|woman|giant and --build=height:-1,weight:1,... (the character creator's sliders, -1 to 1): him on another build, or
# --body=pc_styv on a recruitable character's (krator/player_avatar.gd),
# --beside="woman|height:-1;giant|;pc_kira" more of him in a row to his left, --apart=1.0 metres from one to the next,
# --hour=17.25, --cover=0.5, --clouds=layers, --sun-size=0.45 (degrees across: how soft shadows are), --no-shadow,
# --slope=0.3 (the floor climbs so much a metre along +z), --shadow-near=5 (metres the sharpest shadow map covers; 0: the look tier's own), --shadow-q=4, --aa=smaa|fxaa|none

const HeroChar := preload("res://krator/hero/hero_char.gd")
const HeroLight := preload("res://krator/hero/hero_light.gd")
const FLOOR := "shader_type spatial;\n#include \"res://shaders/hero/ground_light.gdshaderinc\"\nvarying vec3 w;\nvoid vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n\tfloat a = hl_fbm(w.xz * 0.7, 4), b = hl_fbm(w.xz * 23.0, 3);\n\tvec3 c = mix(vec3(0.20, 0.135, 0.085), vec3(0.33, 0.25, 0.165), clamp(a * 0.7 + b * 0.5, 0.0, 1.0));\n\tALBEDO = c; ROUGHNESS = 0.95; SPECULAR = 0.2;\n\tIRRADIANCE = vec4(hl_shade(vec3(0.0, 1.0, 0.0), 1.0, 0.03), 1.0); FOG = hl_haze(w, CAMERA_POSITION_WORLD);\n}\n"

var hero: Node3D
var others: Array[Node3D] = []             # --beside: whatever he does, they do
var light: Dictionary
var cam: Camera3D
var pace := 0.0
var facing := 0.0
var orbit := Vector3(0.6, 0.12, 3.4)
var _batch: Array = []
var _read := 0
var _gust := 0.0
var _height := Callable()
var _hold := NAN                           # the way he faced when a run of "fixed" shots began


func _arg(n: String, d: Variant = null) -> Variant:
	for a in OS.get_cmdline_user_args():
		if a == "--" + n:
			return true
		if a.begins_with("--" + n + "="):
			return a.trim_prefix("--" + n + "=")
	return d


func _ready() -> void:
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 60000.0
	add_child(cam)
	cam.make_current()
	light = HeroLight.setup(self, {"aa": str(_arg("aa", "smaa")), "hour": float(_arg("hour", 17.25)), "cover": float(_arg("cover", 0.5)), "clouds": str(_arg("clouds", "layers")), "base_y": 0.0, "grade": _arg("no-grade") == null, "sun_size": float(_arg("sun-size", 0.45))})
	var sun: DirectionalLight3D = light["sun"]
	sun.shadow_enabled = _arg("no-shadow") == null
	var near := float(_arg("shadow-near", 5.0))
	if near > 0.0:                         # the sharpest of the four shadow maps on the first metres only: he is always in them
		sun.directional_shadow_max_distance = float(_arg("shadow-max", 140.0))
		sun.directional_shadow_split_1 = near / sun.directional_shadow_max_distance
		sun.directional_shadow_split_2 = 3.0 * near / sun.directional_shadow_max_distance
		sun.directional_shadow_split_3 = 9.0 * near / sun.directional_shadow_max_distance
	sun.directional_shadow_pancake_size = float(_arg("pancake", sun.directional_shadow_pancake_size))
	RenderingServer.directional_soft_shadow_filter_set_quality(int(_arg("shadow-q", RenderingServer.SHADOW_QUALITY_SOFT_HIGH)))      # medium leaves white dots where the caster is close
	var s := Shader.new()
	s.code = FLOOR
	var m := ShaderMaterial.new()
	m.shader = s
	HeroLight.bind(m, light)
	var f := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(4000, 4000)
	f.mesh = p
	f.material_override = m
	add_child(f)
	hero = HeroChar.new()
	hero.name = "Hero"
	add_child(hero)
	if not hero.build({"land": _arg("engine-light") == null, "body": body_of(str(_arg("body", "man")), str(_arg("build", "")))}):
		get_tree().quit(1)
		return
	for b: String in str(_arg("beside", "")).split(";", false):
		var h: Node3D = HeroChar.new()
		add_child(h)
		if h.build({"land": _arg("engine-light") == null, "body": body_of(b.get_slice("|", 0), b.get_slice("|", 1))}):
			others.append(h)
	for h in [hero] + others:
		h.sway = _arg("no-sway") == null
	var climb := float(_arg("slope", 0.0))
	if climb != 0.0:
		f.rotation.x = -atan(climb)
		var up := Vector3(0, 1, -climb).normalized()
		_height = func(_x: float, z: float) -> float: return z * climb
		for h in [hero] + others:
			h.stand(_height, func(_x: float, _z: float) -> Vector3: return up)
	var all: Array[ShaderMaterial] = hero.materials.duplicate()
	for h in others:
		all.append_array(h.materials)
	for x in all:
		HeroLight.bind(x, light)
		x.set_shader_parameter("debug_view", float(_arg("debug", 0.0)))
		for q: String in str(_arg("set", "")).split(",", false):
			x.set_shader_parameter(q.get_slice(":", 0), float(q.get_slice(":", 1)))
	var b: Variant = _arg("shot-batch")
	if b != null:
		_batch = JSON.parse_string(FileAccess.get_file_as_string(str(b)))
		_shoot.call_deferred()


# "woman" and "height:-1,weight:1" as the record of a character, or "pc_styv" for his
static func body_of(who: String, build: String) -> Dictionary:
	if who.begins_with("pc_"):
		return (load("res://tools/hero_cloth/roster.gd") as GDScript).call("record", who)
	var m := {}
	for x: String in build.split(",", false):
		m[x.get_slice(":", 0)] = float(x.get_slice(":", 1))
	return {"body": {"woman": "mpfb_female", "giant": "mpfb_giant"}.get(who, "mpfb_male"), "morph": m}


func _run(dt: float) -> void:
	var v := Vector3(sin(facing), 0.0, cos(facing)) * pace
	hero.position += v * dt
	if _height.is_valid():
		hero.position.y = _height.call(hero.position.x, hero.position.z)
	hero.drive(dt, v, facing)
	for i in others.size():
		var h := others[i]
		h.position = hero.position + Vector3(cos(facing), 0.0, -sin(facing)) * float(_arg("apart", 1.0)) * (i + 1)
		h.wind = hero.wind
		h.motion.look_at = hero.motion.look_at
		h.drive(dt, v, facing)


func _process(dt: float) -> void:
	HeroLight.refresh(light, dt)
	_read += 1
	if _read in [4, 24, 90]:
		HeroLight.read_sky(light)
	if not _batch.is_empty():
		return
	dt = minf(dt, 0.05)
	pace = clampf(pace + (float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))) * 2.2 * dt, 0.0, 5.2)
	facing += (float(Input.is_key_pressed(KEY_A)) - float(Input.is_key_pressed(KEY_D))) * 1.8 * dt
	_gust = move_toward(_gust, 7.0 if Input.is_key_pressed(KEY_G) else 0.0, dt * 9.0)
	hero.wind = Vector3(_gust, 0.0, 0.0)
	_run(dt)
	var at: Vector3 = hero.position + Vector3(0, 1.05, 0)
	cam.fov = 32.0
	cam.look_at_from_position(at + Vector3(sin(orbit.x) * cos(orbit.y), sin(orbit.y), cos(orbit.x) * cos(orbit.y)) * orbit.z, at, Vector3.UP)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and (e as InputEventMouseMotion).button_mask != 0:
		orbit.x -= (e as InputEventMouseMotion).relative.x * 0.006
		orbit.y = clampf(orbit.y + (e as InputEventMouseMotion).relative.y * 0.004, -0.1, 1.2)
	elif e is InputEventMouseButton and e.pressed:
		orbit.z = clampf(orbit.z * (0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1 if e.button_index == MOUSE_BUTTON_WHEEL_DOWN else 1.0), 0.5, 14.0)
	elif e is InputEventKey and e.pressed and e.keycode == KEY_R:
		pace = 0.0


func _place(s: Dictionary) -> void:
	var b := Basis(Vector3.UP, facing if is_nan(_hold) else _hold)
	var e: Array = s.get("eye", [1.2, 1.5, 3.2])
	var a: Array = s.get("at", [0, 1.0, 0])
	cam.fov = float(s.get("fov", 32.0))
	cam.look_at_from_position(hero.position + b * Vector3(e[0], e[1], e[2]), hero.position + b * Vector3(a[0], a[1], a[2]), Vector3.UP)


func _take(out: String, n: int) -> void:
	for f in n:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	get_viewport().get_texture().get_image().save_png(out)


func _shoot() -> void:
	if light.has("grade"):                 # a still is metered at once, as on the rim
		light["grade"].rate = 1.0
	for f in 6:
		await get_tree().process_frame
	print("studio: msaa %d, taa %s, size %s" % [get_viewport().msaa_3d, get_viewport().use_taa, get_viewport().get_visible_rect().size])
	for s: Dictionary in _batch:
		var t := Time.get_ticks_msec()
		pace = float(s.get("speed", pace))
		if not bool(s.get("fixed", false)):
			_hold = NAN
		elif is_nan(_hold):
			_hold = facing
		var w: Array = s.get("wind", [0, 0, 0])
		hero.wind = Vector3(w[0], w[1], w[2])
		var l: Array = s.get("look", [0, 0])
		hero.motion.look_at = Vector2(l[0], l[1])
		var turn := float(s.get("turn", 0.0))
		for i in int(float(s.get("secs", 1.5)) * 60.0):
			facing += turn / 60.0
			_run(1.0 / 60.0)
		var ms := Time.get_ticks_msec() - t
		var n := int(s.get("reel", 0))
		if n == 0:
			_place(s)
			await _take(str(s["out"]), int(s.get("frames", 3)))
		for k in n:
			for i in 2:
				facing += turn / 60.0
				_run(1.0 / 60.0)
			_place(s)
			await _take(str(s["out"]).replace(".png", "_%04d.png" % k), 1)
			if light.has("grade"):             # metered at once for the first, then as slowly as in play
				light["grade"].rate = 0.0 if k + 1 < n else 1.0
		var vp := get_viewport().get_viewport_rid()
		print("shot %s: %d ms (%d ms of it running him), %d draws, %d triangles, %d MB video" % [str(s["out"]).get_file(), Time.get_ticks_msec() - t, ms,
			RenderingServer.viewport_get_render_info(vp, 0, 2), RenderingServer.viewport_get_render_info(vp, 0, 1), int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)])
	get_tree().quit()
