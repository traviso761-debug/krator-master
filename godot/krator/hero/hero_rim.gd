extends Node3D
# The hero rim as a scene: the ground, its light, a mark on the path where a character stands, and a camera.
#   godot --path godot res://hero_rim.tscn                       # walk it: W A S D, mouse, Shift fast, E and Q up and down
#   ... -- --shot-batch=<json>     [{"eye":[x,y,z],"at":[x,y,z],"fov":50,"out":"abs.png","frames":n}] then quit; eye and at may
#                                  give y as "+1.6": metres above the ground there. A shot may carry "light", "grade", "sky"
#                                  and "env": {name: value}, for that picture and the ones after it; and "off": what this one
#                                  picture goes without, of grade, grass, rocks, plants, wall, far
# The look is the high tier's, less what this card cannot draw at 60 a second: hero_pace.gd times it for the first seconds. --tier=high
# (low, photo) takes that tier as it is, and so does a shot list.
# Switches for A/B: --no-grade, --no-hero-ground, --no-grass, --no-rocks, --no-plants, --hour=17.25, --day=22, --cover=0.5, --tier=auto, --aa=smaa|fxaa|none,
# --haze=1, --clouds=heaps|layers|volumes|off, --debug=1|2|3 (ground and rock: albedo, normal, cover). For trials, name:value,...
# with a vector as 1/2/3: --set= (the sky's shader), --light= (hero_light.gd's options), --look= (the tier's), --grade= (hero_grade.gd's).

const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")
const HeroLight := preload("res://krator/hero/hero_light.gd")
const HeroPace := preload("res://krator/hero/hero_pace.gd")

var ground: Node3D
var light: Dictionary
var cam: Camera3D
var _look := Vector2.ZERO
var _batch := []
var _read := 0


func _arg(n: String, d: Variant = null) -> Variant:
	for a in OS.get_cmdline_user_args():
		if a == "--" + n:
			return true
		if a.begins_with("--" + n + "="):
			return a.trim_prefix("--" + n + "=")
	return d


func _trial(n: String) -> Dictionary:
	var out := {}
	for q: String in str(_arg(n, "")).split(",", false):
		var kv := q.split(":")
		if kv.size() < 2:
			push_warning("--%s wants name:number, not \"%s\"" % [n, q])
			continue
		out[kv[0]] = _value(Array(kv[1].split("/")).map(func(x: String) -> float: return float(x)))
	return out


static func _value(v: Variant) -> Variant:
	if not v is Array:
		return v
	match v.size():
		1:
			return v[0]
		2:
			return Vector2(v[0], v[1])
		3:
			return Vector3(v[0], v[1], v[2])
	return Vector4(v[0], v[1], v[2], v[3])


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	cam = Camera3D.new()
	cam.name = "Camera"
	cam.fov = 50.0
	cam.near = 0.08
	cam.far = 160000.0
	add_child(cam)
	cam.make_current()
	var tier := str(_arg("tier", "auto"))
	var o := {"sky": _trial("set"), "hour": float(_arg("hour", 17.25)), "day": float(_arg("day", 22.0)), "cover": float(_arg("cover", 0.5)),
		"tier": "high" if tier == "auto" else tier, "aa": str(_arg("aa", "smaa")), "clouds": str(_arg("clouds", "heaps")), "haze": float(_arg("haze", 1.0)), "grade": _arg("no-grade") == null}
	o["look"] = _trial("look")
	o.merge(_trial("light"), true)
	light = HeroLight.setup(self, o)
	_try({"grade": _trial("grade")})
	print("hero_rim: light %d ms" % (Time.get_ticks_msec() - t0))
	if _arg("no-hero-ground") == null:
		ground = HeroGround.new()
		ground.name = "HeroGround"
		add_child(ground)
		ground.build({"camera": cam, "grass": _arg("no-grass") == null, "rocks": _arg("no-rocks") == null, "plants": _arg("no-plants") == null, "far": _arg("no-far") == null, "wall": _arg("no-wall") == null})
		for m: ShaderMaterial in ground.materials:
			HeroLight.bind(m, light)
			m.set_shader_parameter("debug_view", float(_arg("debug", 0.0)))
		var h: Node3D = get_node_or_null("Hero")
		if h != null and not ground.path_points().is_empty():
			var P: PackedVector3Array = ground.path_points()
			var i := clampi(int(_arg("hero", 178)), 1, P.size() - 2)
			h.position = P[i]
			h.look_at_from_position(P[i], P[i] + (P[i + 1] - P[i - 1]) * Vector3(1, 0, 1), Vector3.UP, true)
			_view(P[i] + Vector3(0.6, 1.9, 4.2), P[i] + Vector3(0, 1.2, -4.0))
	print("hero_rim: ready in %d ms" % (Time.get_ticks_msec() - t0))
	var b: Variant = _arg("shot-batch")
	if b != null:
		var q: Variant = JSON.parse_string(FileAccess.get_file_as_string(str(b)))
		if not q is Array:
			push_error("hero_rim: no shot list at %s (give an absolute path)" % b)
			get_tree().quit(1)
			return
		_batch = q
		_shoot.call_deferred()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if tier == "auto":
			settle.call_deferred()


## as much of the look as this card draws in time (hero_pace.gd); it stops where it is when a shot list or a test takes the scene over
func settle() -> Dictionary:
	if not _batch.is_empty():              # not begun, even: settling ends by stopping the card's clock, which a test may be reading
		return {}
	var got: Dictionary = await HeroPace.settle(light, get_viewport(), 60.0, func() -> bool: return is_inside_tree() and _batch.is_empty())
	if got["says"] != "":
		print("hero_rim: %s (the card's own time, rung by rung: %s ms)" % [got["says"], got["card_ms"]])
	return got


# a shot's own settings, on top of what stands
## another hour or another sky from now on. Sun and clouds follow at once, shade and haze as the new sky is read (a few frames)
func set_sky(hour: float, cover := -1.0) -> void:
	light["sky"].hour = fposmod(hour, 24.0)
	if cover >= 0.0:
		light["sky"].cover = clampf(cover, 0.0, 1.0)
	_read = 0


func _try(s: Dictionary) -> void:
	if s.has("hour") or s.has("cover"):
		set_sky(float(s.get("hour", light["sky"].hour)), float(s.get("cover", -1.0)))
	for k: String in s.get("light", {}):
		light["opts"][k] = _value(s["light"][k])
	for k: String in s.get("grade", {}):
		if light.has("grade"):
			light["grade"].set(k, _value(s["grade"][k]))
	for k: String in s.get("sky", {}):
		(light["sky"].mat as ShaderMaterial).set_shader_parameter(k, _value(s["sky"][k]))
	for k: String in s.get("env", {}):
		(light["env"] as Environment).set(k, _value(s["env"][k]))


func _view(eye: Vector3, at: Vector3) -> void:
	cam.look_at_from_position(eye, at, Vector3.UP)
	_look = Vector2(cam.rotation.y, cam.rotation.x)


func _point(a: Array) -> Vector3:
	var y: Variant = a[1]
	if y is String:
		return Vector3(a[0], (ground.height_at(a[0], a[2]) if ground != null else 40.0) + float(y), a[2])
	return Vector3(a[0], y, a[2])


func _follow_sky(dt: float) -> void:
	HeroLight.refresh(light, dt)
	_read += 1
	if _read in [4, 24, 90]:                 # the sky's radiance map settles over a few frames
		HeroLight.read_sky(light)


func _process(dt: float) -> void:
	if light.is_empty():
		return
	_follow_sky(dt)
	if _batch.is_empty() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var v := Vector3(Input.get_axis("ui_left", "ui_right"), 0, Input.get_axis("ui_up", "ui_down"))
		v += Vector3(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_E)) - float(Input.is_key_pressed(KEY_Q)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
		cam.position += cam.basis * v * dt * (40.0 if Input.is_key_pressed(KEY_SHIFT) else 4.0)


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look -= (e as InputEventMouseMotion).relative * 0.0022
		_look.y = clampf(_look.y, -1.5, 1.5)
		cam.rotation = Vector3(_look.y, _look.x, 0)
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED


func _without(kinds: Array, on: bool) -> void:
	for k: String in kinds:
		if k == "grade":
			if light.has("grade"):
				light["grade"].enabled = on
		elif ground != null:
			ground.show_part(k, on)


func _shoot() -> void:
	# the sky's light map and the followed grids settle in small frames without the land; the last two are drawn whole
	var full := get_viewport().scaling_3d_scale
	if light.has("grade"):
		light["grade"].rate = 1.0
	get_viewport().scaling_3d_scale = 0.25
	if ground != null:
		ground.visible = false              # it follows the camera all the same
	for f in 30:
		await get_tree().process_frame
	for s: Dictionary in _batch:
		var t := Time.get_ticks_msec()
		cam.fov = float(s.get("fov", 50.0))
		_try(s)
		_view(_point(s["eye"]), _point(s["at"]))
		get_viewport().scaling_3d_scale = 0.25
		if ground != null:
			ground.visible = false
		var off: Array = s.get("off", [])
		_without(off, false)
		for f in int(s.get("frames", 3)):
			await get_tree().process_frame
		if ground != null:
			ground.visible = true
		get_viewport().scaling_3d_scale = full
		for f in 2:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		DirAccess.make_dir_recursive_absolute(str(s["out"]).get_base_dir())
		img.save_png(str(s["out"]))
		var vp := get_viewport().get_viewport_rid()
		var info := func(ty: int, k: int) -> int: return RenderingServer.viewport_get_render_info(vp, ty, k)
		print("shot %s %d ms, visible: %d draws %d triangles %d objects, shadows: %d draws %d triangles, textures %d MB, buffers %d MB, video %d MB" % [
			str(s["out"]).get_file(), Time.get_ticks_msec() - t,
			info.call(0, 2), info.call(0, 1), info.call(0, 0), info.call(1, 2), info.call(1, 1),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) / 1048576.0),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) / 1048576.0),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0)])
		if light.has("grade") and light["grade"].enabled:
			var m: Dictionary = light["grade"].reading()
			if not m.is_empty():
				print("meter %s: exposure %.3f, held %.3f, mean %.3f, brightest hundredth %.3f, not sky %.2f" % [str(s["out"]).get_file(), m["exposure"], m["held"], m["mean"], m["bright"], m["seen"]])
		_without(off, true)
	if ground != null:
		print("counts ", JSON.stringify(ground.counts))
	if light.has("read"):
		print("sky read ", light["read"], " look ", light["look"])
	get_tree().quit()
