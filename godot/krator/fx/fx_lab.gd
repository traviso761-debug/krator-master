extends Node3D
## The effects' test scene (README.md in this folder): each effect alone on a test ground, or placed in a real scene at
## the spot its camera looks at, as "before" (what Krator drew there until now) and "after" (the new effect), for shots
## and for cost.
##
##   <godot> --path godot res://krator/fx/fx_lab.tscn '--' --fx=fire --variant=both --shot=<png>
##   ... '--' --scene=res://crater_fire.tscn --view=camp --fx=fire --variant=after --wait=400 --shot=<png>
##   ... '--' --scene=res://biome_testbed.tscn --biome=ancientsvalley --station=overlook --hour=23 --fx=aurora --shot=<png>
##   ... '--' --fx=fire --perf=10           frame time (ms p50/p90) and GPU time with the effect, then without it
##
## --fx: crack | crack-ground | ice | fire | lightning | aurora | aurora8 | wet | rain | snow | sand | ash | frost | all     --variant: before | after | both (side by side)
## --cam=x,y,z --look=x,y,z: the camera (world metres; the wrapped scene's camera is overridden)
## --at=x,z: where the effect stands (default: the ground the camera looks at); --spread=<m>: the gap between before and after
## --wait=<frames> (240): frames for the scene to build before the effect is placed; the shot is 90 frames after it
## The wrapped scene reads the same arguments (its own --hour, --station, --view); give it no --shot of its own.

var args := {}
var host: Node = null
var cam: Camera3D = null
var fx_root: Node3D = null
var frame := 0
var placed_at := -1
var wait := 240
var perf_s := 0.0
var _perf: Array = []
var _perf_phase := 0
var _perf_t0 := 0
var _gpu: Array = []
var _sky_node: Node = null
var _before_nodes: Array = []
var _after_nodes: Array = []
var steps: Array = []     # --seq: [fx, variant] still to do
var _overlaid: Array = []  # [mesh, its material_override before the crack overlay], put back between steps


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--"):
			var kv := a.substr(2).split("=", true, 1)
			args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	wait = int(args.get("wait", "240"))
	# --seq=fire:both,lightning:both,...  several effects in one run (the lanes' queue is long): each gets its shot,
	# <--shots dir>/<fx>-<variant>.png, and its --perf in turn
	if args.has("seq"):
		for it: String in String(args["seq"]).split(","):
			var p := it.split(":")
			steps.append([p[0], p[1] if p.size() > 1 else "after"])
		args["fx"] = steps[0][0]
		args["variant"] = steps[0][1]
		steps.pop_front()
	perf_s = float(args.get("perf", "0"))
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	var sc := String(args.get("scene", ""))
	if sc != "":
		host = (load(sc) as PackedScene).instantiate()
		add_child(host)
	else:
		_test_ground()
	fx_root = Node3D.new()
	fx_root.name = "FxLab"
	add_child(fx_root)


## a plain place to look at an effect: a dull ground, the shared sky at the given hour, a camera
func _test_ground() -> void:
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(400, 400)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.3, 0.24)
	gm.roughness = 0.95
	g.material_override = gm
	add_child(g)
	var sky = load("res://krator/sky.gd").new()
	sky.hour = float(args.get("hour", "17.5"))
	add_child(sky)
	_sky_node = sky
	cam = Camera3D.new()
	cam.far = 4000.0
	add_child(cam)
	cam.current = true
	_test_cam(String(args.get("fx", "fire")))


func _test_cam(fx: String) -> void:
	if _sky_node != null and host == null:
		_sky_node.set("hour", float(args.get("night_hour", "23.0")) if fx.begins_with("aurora") else float(args.get("hour", "17.5")))
		if _sky_node.has_method("_update"):
			_sky_node.call("_update")
	if host != null or args.has("cam"):
		return
	var eye := Vector3(0, 2.2, 9.0)
	var at := Vector3(0, 1.0, 0)
	if fx == "lightning":
		eye = Vector3(0, 6, 140)
		at = Vector3(0, 60, 0)
	elif fx.begins_with("aurora"):
		eye = Vector3(0, 2, 0)
		at = Vector3(0, 40, -100)
	elif fx in ["crack", "crack-ground", "ice", "wet", "rain", "snow", "sand", "ash", "frost"]:
		eye = Vector3(0, 7, 12)
		at = Vector3(0, 0, 0)
	cam.look_at_from_position(eye, at)


func _v3(s: String) -> Vector3:
	var p := s.split(",")
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


func _ground(x: float, z: float) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 6000.0, z), Vector3(x, -6000.0, z))
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		return (hit["position"] as Vector3).y
	if host != null and host.has_method("height"):
		return float(host.call("height", x, z))
	if host != null and host.has_method("height_at"):
		return float(host.call("height_at", x, z))
	return 0.0


func _process(_dt: float) -> void:
	frame += 1
	if frame == wait:
		_place()
	if placed_at < 0:
		return
	var since := frame - placed_at
	if since == 90 and (args.has("shot") or args.has("shots")):
		var img := get_viewport().get_texture().get_image()
		var p := String(args.get("shot", ""))
		if args.has("shots"):
			p = String(args["shots"]).path_join("%s-%s.png" % [args["fx"], args["variant"]])
		DirAccess.make_dir_recursive_absolute(p.get_base_dir())
		img.save_png(p)
		print("shot: ", p)
		if perf_s <= 0.0:
			_step_done()
			return
	if perf_s > 0.0:
		_perf_step()


## the step's shot (and perf) taken: the next --seq step, or quit
func _step_done() -> void:
	if steps.is_empty():
		get_tree().quit()
		return
	for c in fx_root.get_children():
		c.queue_free()
	_before_nodes = []
	_after_nodes = []
	for mo: Array in _overlaid:
		(mo[0] as MeshInstance3D).material_override = mo[1]
	_overlaid = []
	if _sky_node != null:
		KAurora.remove(_sky_node.get("mat"))
	var st: Array = steps.pop_front()
	args["fx"] = st[0]
	args["variant"] = st[1]
	_perf_phase = 0
	_test_cam(String(st[0]))
	wait = frame + 30
	placed_at = -1


func _place() -> void:
	if args.has("cam"):
		var c := Camera3D.new()
		c.far = 8000.0
		add_child(c)
		c.look_at_from_position(_v3(String(args["cam"])), _v3(String(args.get("look", "0,0,0"))))
		c.current = true
		cam = c
	if cam == null:
		cam = get_viewport().get_camera_3d()
	if _sky_node == null:
		_sky_node = _find_sky(self)
	var fx := String(args.get("fx", "fire"))
	var variant := String(args.get("variant", "after"))
	# the spot: --at, else the ground 45% of the way from the camera to where it looks (or 12 m out, level)
	var spot := Vector3.ZERO
	if args.has("at"):
		var p := String(args["at"]).split(",")
		spot = Vector3(float(p[0]), 0.0, float(p[1]))
	else:
		var fwd := -cam.global_basis.z
		# a bolt stands well out (a storm far off), the rest on the near ground
		var d := float(args.get("dist", "130" if fx == "lightning" else "12"))
		spot = cam.global_position + Vector3(fwd.x, 0.0, fwd.z).normalized() * d
	spot.y = _ground(spot.x, spot.z)
	var side := cam.global_basis.x
	side.y = 0.0
	side = side.normalized()
	var gap := float(args.get("spread", "3.0"))
	var kinds := [fx] if fx != "all" else ["crack", "ice", "fire", "lightning"]
	var n := 0
	for k: String in kinds:
		var base := spot + side * (float(n) - (kinds.size() - 1) * 0.5) * gap * 2.2
		base.y = _ground(base.x, base.z)
		if variant == "both":
			_put(k, "before", base - side * gap * 0.5)
			_put(k, "after", base + side * gap * 0.5)
		else:
			_put(k, variant, base)
		n += 1
	placed_at = frame
	print("placed %s (%s) at %s, camera %s" % [fx, variant, spot, cam.global_position])


func _put(kind: String, variant: String, at: Vector3) -> void:
	at.y = _ground(at.x, at.z)
	var before := variant == "before"
	var made: Array = []
	match kind:
		"fire":
			var size := float(args.get("size", "1.0"))
			if before:
				# what a fire hazard draws now (khazard_look.gd "fire": KCombatFx puff tongues and its light)
				var area := PI * size * size * 0.25
				var p := KCombatFx.puff({"kind": 0, "c": KCombatFx.FLAME, "amount": clampi(int(area * 7.0 * 6.0), 16, 260), "life": 0.7, "speed": 0.6,
					"up": 2.4 * size, "size": Vector2(0.34, 0.55) * size, "box": Vector3(0.4, 0.05, 0.4) * size, "at": Vector3(0.0, 0.25, 0.0), "spread": 12.0})
				var holder := Node3D.new()
				holder.position = at
				fx_root.add_child(holder)
				holder.add_child(p)
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.45, 0.08)
				l.light_energy = 3.0
				l.omni_range = 9.0
				l.position = Vector3(0, 0.8, 0)
				holder.add_child(l)
				made.append(holder)
			else:
				var f := KRayFire.make(fx_root, at, 0.9 * size, 1.3 * size)
				f.preset(String(args.get("preset", "camp")))
				if args.has("size"):
					f.size(0.9 * size, 1.3 * size)
				made.append(f)
		"lightning":
			var top := at + Vector3(float(args.get("lean", "18")), float(args.get("bolt_h", "260")), 0.0)
			if before:
				made.append(_weather_ribbon(top, at))
			else:
				var b := KLightning.strike(fx_root, top, at, {"life_s": 100000.0, "restrikes": 0, "seed": float(args.get("seed", "3"))})
				made.append(b)
		"crack":
			if not before:
				var hfn := Callable(self, "_ground")
				made.append(KGroundCrack.spawn(fx_root, at, float(args.get("radius", "5")), {"persist": true, "height": hfn, "glow_energy": float(args.get("glow", "1.4"))}))
		"crack-ground":
			if not before:
				_overlay_ground(at)
		"ice":
			if not before:
				var s := float(args.get("radius", "8")) * 2.0
				made.append(KParallaxIce.sheet(fx_root, at + Vector3(0, float(args.get("lift", "0.05")), 0), Vector2(s, s)))
		"aurora", "aurora8":
			if not before and _sky_node != null:
				var ok := KAurora.apply(_sky_node.get("mat"), {"aurora_night_only": float(args.get("night_only", "1")),
					"aurora_layers": 8 if kind == "aurora8" else int(args.get("layers", "20"))})
				print("aurora applied: ", ok)
		"wet", "rain", "snow", "sand", "ash", "frost":
			# the weather cover: one box over the spot, built up at once
			if not before:
				var r := float(args.get("radius", "12"))
				var c := KWeatherCover.spawn(fx_root, at, Vector2(r * 2.0, r * 2.0), kind)
				c.build(1.0, 0.0)
				made.append(c)
	if before:
		_before_nodes.append_array(made)
	else:
		_after_nodes.append_array(made)


## the storm bolt weather_fx.gd draws today: a jagged ribbon of 15 points, additive, unshaded, 3.2 m wide at the top
func _weather_ribbon(top: Vector3, base: Vector3) -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(0.91, 0.93, 1.0, 1.0)
	var to_cam := (cam.global_position - base)
	var sdir := Vector3(-to_cam.z, 0, to_cam.x).normalized()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var x := top.x
	var z := top.z
	for k in 15:
		var y := top.y + (base.y - top.y) * k / 14.0
		if k > 0:
			x += (rng.randf() - 0.5) * 40.0 * (top.y - base.y) / 440.0
			z += (rng.randf() - 0.5) * 40.0 * (top.y - base.y) / 440.0
		var w := (3.2 - 2.4 * k / 14.0) * (top.y - base.y) / 440.0
		st.add_vertex(Vector3(x, y, z) - sdir * w)
		st.add_vertex(Vector3(x, y, z) + sdir * w)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	fx_root.add_child(mi)
	return mi


## cracked ground over the scene's own terrain: the overlay chained on every mesh under the camera's spot within 60 m
func _overlay_ground(at: Vector3) -> void:
	var o := KGroundCrack.overlay(null, {"cell_m": float(args.get("cell", "1.3")), "crust_amount": float(args.get("crust", "0.0")),
		"flat_min": float(args.get("flat", "0.85")), "patch_m": float(args.get("patch", "30")), "height_max": at.y + float(args.get("above", "6"))})
	var n := 0
	for mi: Node in _all(self):
		if mi is MeshInstance3D and mi != null and not fx_root.is_ancestor_of(mi):
			var m := mi as MeshInstance3D
			if m.mesh == null or m.get_aabb().size.y > 400.0:
				continue
			var gb := m.global_transform * m.get_aabb()
			if gb.size.x < 30.0 and gb.size.z < 30.0:
				continue
			if not gb.grow(1.0).has_point(Vector3(at.x, gb.get_center().y, at.z)):
				continue
			var base: Material = m.material_override if m.material_override != null else m.mesh.surface_get_material(0)
			if base == null:
				continue
			_overlaid.append([m, m.material_override])
			base = base.duplicate()
			var tail := base
			while tail.next_pass != null:
				tail.next_pass = tail.next_pass.duplicate()
				tail = tail.next_pass
			tail.next_pass = o
			m.material_override = base
			n += 1
	print("crack overlay on %d ground meshes" % n)


func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out


func _find_sky(n: Node) -> Node:
	if n.get_script() != null and String((n.get_script() as Script).resource_path).ends_with("krator/sky.gd"):
		return n
	for c in n.get_children():
		var s := _find_sky(c)
		if s != null:
			return s
	return null


## --perf: settle 3 s, measure perf_s with the effect, hide it, settle, measure without; print both
func _perf_step() -> void:
	var now := Time.get_ticks_msec()
	if _perf_phase == 0:
		_perf_t0 = now
		_perf_phase = 1
	elif _perf_phase == 1 and now - _perf_t0 > 3000:
		_perf_phase = 2
		_perf_t0 = now
		_perf = []
		_gpu = []
	elif _perf_phase == 2 or _perf_phase == 4:
		_perf.append(get_process_delta_time() * 1000.0)
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
		if now - _perf_t0 > perf_s * 1000.0:
			var tag := "with" if _perf_phase == 2 else "without"
			_report(tag)
			if _perf_phase == 2:
				for nd: Node in _after_nodes + _before_nodes:
					if is_instance_valid(nd):
						(nd as Node3D).visible = false
						nd.process_mode = Node.PROCESS_MODE_DISABLED
				if String(args.get("fx", "")).begins_with("aurora") and _sky_node != null:
					KAurora.remove(_sky_node.get("mat"))
				_perf_phase = 3
				_perf_t0 = now
			else:
				_step_done()
	elif _perf_phase == 3 and now - _perf_t0 > 3000:
		_perf_phase = 4
		_perf_t0 = now
		_perf = []
		_gpu = []


func _report(tag: String) -> void:
	_perf.sort()
	_gpu.sort()
	var n := _perf.size()
	if n == 0:
		return
	print("perf %s %s %s: frames=%d  frame ms p50=%.2f p90=%.2f  fps(p50)=%.1f  gpu ms p50=%.2f p90=%.2f" % [args.get("fx", ""), args.get("variant", ""), tag, n, _perf[n / 2], _perf[int(n * 0.9)],
		1000.0 / maxf(_perf[n / 2], 0.001), _gpu[n / 2], _gpu[int(n * 0.9)]])
