extends Node3D
# The hero rim as a scene: the ground, its light, a mark on the path where a character stands, and a camera.
#   godot --path godot res://hero_rim.tscn                       # walk it: W A S D, mouse, Shift fast, E and Q up and down
#   ... -- --shot-batch=<json>     [{"eye":[x,y,z],"at":[x,y,z],"fov":50,"out":"abs.png","frames":n}] then quit; eye and at may
#                                  give y as "+1.6": metres above the ground there
# Switches for A/B: --no-grade, --no-hero-ground, --no-grass, --no-rocks, --no-plants, --hour=17.25, --day=22, --cover=0.5, --tier=high,
# --haze=1, --clouds=volumes|layers|off, --debug=1|2|3 (ground and rock: albedo, normal, cover).

const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")
const HeroLight := preload("res://krator/hero/hero_light.gd")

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


func _ready() -> void:
	var t0 := Time.get_ticks_msec()
	cam = Camera3D.new()
	cam.name = "Camera"
	cam.fov = 50.0
	cam.near = 0.08
	cam.far = 160000.0
	add_child(cam)
	cam.make_current()
	light = HeroLight.setup(self, {"hour": float(_arg("hour", 17.25)), "day": float(_arg("day", 22.0)), "cover": float(_arg("cover", 0.5)),
		"tier": str(_arg("tier", "high")), "clouds": str(_arg("clouds", "volumes")), "haze": float(_arg("haze", 1.0)), "grade": _arg("no-grade") == null})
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
		_batch = JSON.parse_string(FileAccess.get_file_as_string(str(b)))
		_shoot.call_deferred()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _view(eye: Vector3, at: Vector3) -> void:
	cam.look_at_from_position(eye, at, Vector3.UP)
	_look = Vector2(cam.rotation.y, cam.rotation.x)


func _point(a: Array) -> Vector3:
	var y: Variant = a[1]
	if y is String:
		return Vector3(a[0], (ground.height_at(a[0], a[2]) if ground != null else 40.0) + float(y), a[2])
	return Vector3(a[0], y, a[2])


func _process(dt: float) -> void:
	if light.is_empty():
		return
	HeroLight.refresh(light, dt)
	_read += 1
	if _read in [4, 24, 90]:                 # the sky's radiance map settles over a few frames
		HeroLight.read_sky(light)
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


func _shoot() -> void:
	for f in 6:
		await get_tree().process_frame
	for s: Dictionary in _batch:
		var t := Time.get_ticks_msec()
		cam.fov = float(s.get("fov", 50.0))
		_view(_point(s["eye"]), _point(s["at"]))
		for f in int(s.get("frames", 4)):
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
	if ground != null:
		print("counts ", JSON.stringify(ground.counts))
	if light.has("read"):
		print("sky read ", light["read"], " look ", light["look"])
	get_tree().quit()
