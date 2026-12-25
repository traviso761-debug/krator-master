extends "res://krator/hero/hero_rim.gd"
# The hero slice, to play: the rim's land and light, and the hero on its path under a player's hand.
#   godot --path godot res://hero_walk.tscn
#   W A S D walk, Shift runs, the mouse turns the camera, the wheel brings it nearer. T: he walks the path by himself.
#   1 the grade, 2 the clothes' own swing, 3 a gust of wind: each on and off, to compare. Q and E, held, turn the hour back and on.
#   Esc frees the mouse.
#   ... -- --shot-batch=<json>    then quit. Each shot walks him on from the last at 1/60 s:
#        {"point": 178, "round": false, "pace": 1.4, "secs": 3, "wind": [x,y,z], "gaze": [yaw,pitch], "fov": 40, "out": "abs.png"}
#        and the camera: "eye" and "at" as in hero_rim; with "own": true they are his (+z the way he faces, +x his left, y from his
#        feet); with "behind": [yaw, pitch, metres, aside] the player's camera. "reel": n takes n frames 1/30 s apart, out_0000.png on
#        (run the engine with --fixed-fps 30 then, or the wind in the grass runs on the machine's own clock)
# Switches: hero_rim's, and --no-hero, --at=178 (where on the path he begins), --auto (he sets off by himself), --no-dust

const HeroWalker := preload("res://krator/hero/hero_walker.gd")
const HeroDust := preload("res://krator/hero/hero_dust.gd")

var walker: Node3D
var auto := false
var _rig := Vector2.INF                    # the height and the way he faces, as a camera that travels beside him takes them in a reel: eased


func _ready() -> void:
	super()
	if _arg("no-hero") != null or ground == null:
		return
	walker = HeroWalker.new()
	walker.name = "Walker"
	add_child(walker)
	if not walker.setup({"height": ground.height_at, "normal": ground.normal_at, "camera": cam, "path": ground.path_points(), "land": true}):
		push_error("hero_walk: the hero is not built (data/hero/char/hero.bin)")
		walker.queue_free()
		walker = null
		return
	for m: ShaderMaterial in walker.hero.materials:
		HeroLight.bind(m, light)
		m.set_shader_parameter("debug_view", float(_arg("debug", 0.0)))
	walker.step_done = func(feet: Vector3) -> void: ground.set_walker(feet)
	if _arg("no-dust") == null:
		walker.dust = HeroDust.new()
		walker.dust.name = "Dust"
		add_child(walker.dust)
		walker.dust.setup(func(x: float, z: float) -> float: return ground.cover_at("path", x, z) + 0.5 * ground.cover_at("bare", x, z))
		HeroLight.bind(walker.dust.material, light)
	walker.hero.sway = _arg("no-sway") == null
	auto = _arg("auto") != null
	walker.place(int(_arg("at", 178)), 0.0)
	walker.follow(1.0 / 60.0)


func _process(dt: float) -> void:
	if walker == null:
		super(dt)
		return
	_follow_sky(dt)
	if not _batch.is_empty():
		return
	var turn := float(Input.is_key_pressed(KEY_E)) - float(Input.is_key_pressed(KEY_Q))
	if turn != 0.0:
		light["sky"].hour = fposmod(light["sky"].hour + turn * minf(dt, 0.05) * 0.8, 24.0)
		_read %= 8                             # while it turns, shade and haze are read anew every eighth frame
	if auto:
		dt = minf(dt, 0.05)
		walker.stroll(dt, 1.4)
		walker.follow(dt)
	else:
		walker.play(dt)


func _unhandled_input(e: InputEvent) -> void:
	if walker == null:
		super(e)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).keycode:
			KEY_T:
				auto = not auto
			KEY_1:
				if light.has("grade"):
					light["grade"].enabled = not light["grade"].enabled
			KEY_2:
				walker.hero.sway = not walker.hero.sway
			KEY_3:
				walker.hero.wind = Vector3(5.0, 0, 1.5) if walker.hero.wind == Vector3.ZERO else Vector3.ZERO
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		walker.turn(e)


func _place(s: Dictionary) -> void:
	cam.fov = float(s.get("fov", 44.0))
	if s.has("behind"):
		var h: Array = s["behind"]
		walker.look = Vector2(walker.facing + PI + float(h[0]), float(h[1]))
		walker.back = float(h[2])
		walker.side = float(h[3])
		walker.follow(1.0 / 60.0)
		if s.has("fov"):
			cam.fov = float(s["fov"])
	elif s.get("own", false):
		var p: Vector3 = walker.hero.position
		var yaw: float = walker.hero.rotation.y
		if s.has("reel") and _rig != Vector2.INF:                # a sixtieth of a second on
			_rig = Vector2(lerpf(_rig.x, p.y, 0.05), lerp_angle(_rig.y, yaw, 0.035))
		else:
			_rig = Vector2(p.y, yaw)
		p.y = _rig.x
		var b := Basis(Vector3.UP, _rig.y)
		var e: Array = s["eye"]
		var a: Array = s["at"]
		_view(p + b * Vector3(e[0], e[1], e[2]), p + b * Vector3(a[0], a[1], a[2]))
	else:
		_view(_point(s["eye"]), _point(s["at"]))


func _walk(steps: int, s: Dictionary) -> void:
	for i in steps:
		walker.stroll(1.0 / 60.0, float(s.get("pace", 0.0)))
		if s.has("reel"):                  # the camera keeps up with him: the player's on its springs, one beside him on `_rig`
			_place(s)


func _shoot() -> void:
	if walker == null:
		await super()
		return
	var full := get_viewport().scaling_3d_scale
	if light.has("grade"):
		light["grade"].rate = 1.0
	get_viewport().scaling_3d_scale = 0.25
	ground.visible = false
	for f in 30:
		await get_tree().process_frame
	for s: Dictionary in _batch:
		var t := Time.get_ticks_msec()
		_rig = Vector2.INF
		_try(s)
		if s.has("point"):
			walker.place(int(s["point"]), float(s.get("pace", 0.0)), bool(s.get("round", false)))
		var w: Array = s.get("wind", [0, 0, 0])
		walker.hero.wind = Vector3(w[0], w[1], w[2])
		var g: Array = s.get("gaze", [0, 0])
		walker.hero.motion.look_at = Vector2(g[0], g[1])
		_walk(int(float(s.get("secs", 1.5)) * 60.0), s)
		var ms := Time.get_ticks_msec() - t
		_place(s)
		get_viewport().scaling_3d_scale = 0.25
		ground.visible = false
		for f in int(s.get("frames", 3)):
			await get_tree().process_frame
		ground.visible = true
		get_viewport().scaling_3d_scale = full
		var n := int(s.get("reel", 0))
		for k in maxi(n, 1):
			if n > 0:
				_walk(2, s)
			for f in (2 if k == 0 else 1):
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var out := str(s["out"]) if n == 0 else str(s["out"]).replace(".png", "_%04d.png" % k)
			DirAccess.make_dir_recursive_absolute(out.get_base_dir())
			get_viewport().get_texture().get_image().save_png(out)
			if light.has("grade"):             # metered at once for the first, then as slowly as in play
				light["grade"].rate = 0.0 if k + 1 < n else 1.0
		var vp := get_viewport().get_viewport_rid()
		print("shot %s: %d ms (%d ms of it running him), %d draws, %d triangles, shadows %d draws %d triangles, %d MB video; he is at %s" % [str(s["out"]).get_file(), Time.get_ticks_msec() - t, ms,
			RenderingServer.viewport_get_render_info(vp, 0, 2), RenderingServer.viewport_get_render_info(vp, 0, 1), RenderingServer.viewport_get_render_info(vp, 1, 2), RenderingServer.viewport_get_render_info(vp, 1, 1),
			int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0), walker.hero.position])
	get_tree().quit()
