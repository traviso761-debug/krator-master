# A/B GPU shots and GPU frame time of the baked river current and white water and the lake shore (krator/water_bake.gd) in any
# scene: it loads the scene (--ab-scene=res://x.tscn, the scene's own arguments read as usual) or an imported world
# (--ab-world=res://data/<case>/world.json, KratorWorld.build under a sun and sky), waits --ab-wait frames, finds the water
# (water_flow ribbons baked: use_bake; water_still with its shore on), aims a camera at the most white-watered ribbon and at a
# shore it finds by raycasting (or at --ab-cams="[name@]x,y,z>x,y,z;..."), and for each view flips the features in the same run
# (use_bake and shore off on every water material, then on: ON OFF OFF ON, so a steady drift cancels), so the GPU's drift
# between runs does not enter the difference. Shots shots/water-ab/<--ab-out>/<view>-on.png and -off.png; report.json beside them (each view's GPU
# ms on and off, the delta, the water found).
# Never headless (godot/CLAUDE.md 1): on the GPU lane,
#   $env:KRATOR_GL="gpu"; python tools/harness.py lock --lane rtx --stall 300 '--' <godot> --path godot --resolution 1600x900
#     --script res://tests/water/water_ab_shots.gd '--' --ab-scene=res://koldlod.tscn --ab-out=koldlod
extends SceneTree

var args := {}
var out_dir := ""
var frame := 0
var wait := 240
var cam: Camera3D
var flows: Array = []        # [MeshInstance3D, ShaderMaterial]
var stills: Array = []       # [MeshInstance3D, ShaderMaterial] (shore on)
var views: Array = []        # [name, eye, at]
var report := {"views": []}
var phase := "load"
var vi := 0
var step := 0
var sub := 0
var acc: Array = []
var seq := [true, false, false, true]   # ABBA: a steady drift cancels
var gpu := {}
var cpu := {}
var world_node: Node3D = null   # an imported world (its ground sampled where no collider stands: a grid terrain has none)


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--ab-") and a.contains("="):
			args[a.get_slice("=", 0)] = a.substr(a.find("=") + 1)
	wait = int(args.get("--ab-wait", "240"))
	out_dir = ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/shots/water-ab/" + str(args.get("--ab-out", "run"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])
	if args.has("--ab-scene"):
		var ps := load(str(args["--ab-scene"])) as PackedScene
		root.add_child.call_deferred(ps.instantiate())
	elif args.has("--ab-world"):
		_stage()
		var w: Node3D = KratorWorld.build(str(args["--ab-world"]))
		world_node = w
		root.add_child.call_deferred(w)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)


func _stage() -> void:
	var env := WorldEnvironment.new()
	var E := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sky.sky_material = sm
	E.background_mode = Environment.BG_SKY
	E.sky = sky
	E.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	E.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	E.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = E
	root.add_child.call_deferred(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, 35.0, 0.0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	root.add_child.call_deferred(sun)


func _process(_dt: float) -> bool:
	frame += 1
	match phase:
		"load":
			# a scene that builds its station over many frames (the testbed on the GPU): look again every 60 frames, up to
			# four times the wait, until some water is there
			if frame >= wait and (frame - wait) % 60 == 0:
				flows.clear()
				stills.clear()
				_find_water()
				if not flows.is_empty() or not stills.is_empty() or frame >= wait * 4:
					phase = "aim"
		"run":
			_run_step()
		"done":
			return true
	return false


func _physics_process(_dt: float) -> bool:
	if phase == "aim":
		_aim()
		if views.is_empty():
			print("WATER-AB: no view (flows %d, shore stills %d)" % [flows.size(), stills.size()])
			_write()
			phase = "done"
			return false
		cam = Camera3D.new()
		cam.name = "WaterAbCam"
		cam.fov = 60.0
		cam.far = 6000.0
		root.add_child(cam)
		phase = "run"
		vi = 0
		step = 0
		sub = 0
	return false


func _mats(n: Node, out: Array) -> void:
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var m := mi.material_override as ShaderMaterial
		if m == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
			m = mi.mesh.surface_get_material(0) as ShaderMaterial
		if m == null or m.shader == null:
			continue
		out.append([mi, m])


# water_flow or water_still, by the shader's file or, for a copy of it (the testbed's), by its uniforms
func _kind(m: ShaderMaterial) -> String:
	var p: String = m.shader.resource_path
	var c: String = m.shader.code if p == "" else ""
	if p.ends_with("water_flow.gdshader") or c.contains("uniform bool use_bake"):
		return "flow"
	if p.ends_with("water_still.gdshader") or c.contains("uniform bool shore "):
		return "still"
	return ""


func _find_water() -> void:
	var all: Array = []
	_mats(root, all)
	for e: Array in all:
		var p: String = _kind(e[1])
		if p == "flow" and (e[1] as ShaderMaterial).get_shader_parameter("use_bake") == true:
			flows.append(e)
		elif p == "still" and (e[1] as ShaderMaterial).get_shader_parameter("shore") == true:
			stills.append(e)
	report["flows_baked"] = flows.size()
	report["stills_shore"] = stills.size()
	var n_f := 0
	var n_s := 0
	for e: Array in all:
		var q: String = _kind(e[1])
		n_f += 1 if q == "flow" else 0
		n_s += 1 if q == "still" else 0
	print("WATER-AB: %d baked ribbons (of %d water_flow), %d shore stills (of %d water_still)" % [flows.size(), n_f, stills.size(), n_s])


# --ab-only=flowtex: flips the flow texture alone (the vertex bake stays on: what the texture adds); else everything
func _flip(on: bool) -> void:
	var tex_only := str(args.get("--ab-only", "")) == "flowtex"
	for e: Array in flows:
		var fm := e[1] as ShaderMaterial
		if fm.get_shader_parameter("flow_tex") != null:
			fm.set_shader_parameter("use_flow_tex", on)
		if not tex_only:
			fm.set_shader_parameter("use_bake", on)
	if tex_only:
		return
	for e: Array in stills:
		(e[1] as ShaderMaterial).set_shader_parameter("shore", on)


func _aim() -> void:
	if args.has("--ab-cams"):
		var k := 0
		for s: String in str(args["--ab-cams"]).split(";"):
			var nm := "cam%d" % k
			if s.contains("@"):
				nm = s.get_slice("@", 0)
				s = s.get_slice("@", 1)
			var ea := s.split(">")
			var e := ea[0].split_floats(",")
			var a := ea[1].split_floats(",")
			views.append([nm, Vector3(e[0], e[1], e[2]), Vector3(a[0], a[1], a[2])])
			k += 1
		return
	# the ribbon with the most white water: its foamiest vertex, seen from the side and above
	var best: Array = []
	var best_n := -1.0
	print("WATER-AB: aiming")
	for e: Array in flows:
		if not is_instance_valid(e[0]):
			continue
		var mi := e[0] as MeshInstance3D
		if not (mi.mesh is ArrayMesh) or not mi.is_visible_in_tree():
			continue
		var arr := (mi.mesh as ArrayMesh).surface_get_arrays(0)
		if not (arr[Mesh.ARRAY_CUSTOM1] is PackedFloat32Array):
			continue
		var C1: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM1]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var C0: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM0]
		var nf := 0.0
		var fi := -1
		var fv := 0.0
		for i in V.size():
			nf += C1[i * 4 + 1]
			# the foamiest vertex, preferring one within a few hundred metres of the scene's origin
			var sc := C1[i * 4 + 1] - (mi.global_transform * V[i]).length() * 0.0004
			if sc > fv:
				fv = sc
				fi = i
		if fi < 0:
			fi = V.size() / 2
		if nf > best_n:
			best_n = nf
			var p := mi.global_transform * V[fi]
			var d := Vector2(C0[fi * 4], C0[fi * 4 + 1])
			d = d.normalized() if d.length() > 1e-4 else Vector2(1.0, 0.0)
			best = [p, d]
	if not best.is_empty():
		var p: Vector3 = best[0]
		var d: Vector2 = best[1]
		var side := Vector3(-d.y, 0.0, d.x)
		# downstream of it and a little aside, looking back up the water (a cascade's face, a river coming on)
		views.append(["river", p + Vector3(d.x, 0.0, d.y) * 22.0 + side * 7.0 + Vector3(0.0, 6.0, 0.0), p])
	# a shore: the biggest still with its shore on; a point where the ground comes up through its level, the eye over the water
	var space := root.get_world_3d().direct_space_state
	stills.sort_custom(func(a: Array, b: Array) -> bool:
		var aa := (a[0] as MeshInstance3D).get_aabb()
		var bb := (b[0] as MeshInstance3D).get_aabb()
		return aa.size.x * aa.size.z > bb.size.x * bb.size.z)
	print("WATER-AB: river view %s; finding a shore" % [views.size()])
	for e: Array in stills:
		if not is_instance_valid(e[0]):
			continue
		var mi := e[0] as MeshInstance3D
		if not mi.is_visible_in_tree():
			continue
		var bb := mi.global_transform * mi.get_aabb()
		var level := bb.position.y + bb.size.y * 0.5
		var c := bb.get_center()
		# search no wider than 700 m round the box's centre (or round the scene's own camera when it is over the water)
		var vcam := root.get_viewport().get_camera_3d()
		if vcam != null and bb.grow(50.0).has_point(Vector3(vcam.global_position.x, level, vcam.global_position.z)):
			c = vcam.global_position
		var hx := minf(bb.size.x * 0.5, 700.0)
		var hz := minf(bb.size.z * 0.5, 700.0)
		var found := false
		var bestd := INF
		var bp := Vector3.ZERO
		var bdeep := Vector2.ZERO
		for i in 41:
			for j in 41:
				var x := c.x - hx + 2.0 * hx * float(i) / 40.0
				var z := c.z - hz + 2.0 * hz * float(j) / 40.0
				var hy := _ground(space, x, z, level)
				if hy < level - 0.5 or hy > level + 0.15:
					continue
				# the deeper side: the way the ground falls away under the water within 25 m
				var deep := Vector2.ZERO
				for k in 8:
					var an := TAU * float(k) / 8.0
					var g2 := _ground(space, x + cos(an) * 25.0, z + sin(an) * 25.0, level)
					if g2 < level - 1.0:
						deep += Vector2(cos(an), sin(an))
				if deep.length() < 0.5:
					continue
				var dd := Vector2(x - c.x, z - c.z).length()
				if dd < bestd:
					bestd = dd
					bp = Vector3(x, level, z)
					bdeep = deep.normalized()
					found = true
		if found:
			var eye := bp + Vector3(bdeep.x, 0.0, bdeep.y) * 14.0 + Vector3(0.0, 7.5, 0.0)
			views.append(["shore", eye, bp + Vector3(bdeep.x, 0.0, bdeep.y) * 2.0])
			report["shore_at"] = [bp.x, bp.y, bp.z]
			break


## the eye lifted (2 m at a time, 60 m at most) until nothing stands between it and what it looks at
func _clear_eye(eye: Vector3, at: Vector3) -> Vector3:
	var space := root.get_world_3d().direct_space_state
	var e := eye
	for k in 30:
		var q := PhysicsRayQueryParameters3D.create(e, at.lerp(e, 0.04))
		if space.intersect_ray(q).is_empty():
			return e
		e += Vector3(0.0, 2.0, 0.0)
	return eye


func _ground(space: PhysicsDirectSpaceState3D, x: float, z: float, level: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, level + 400.0, z), Vector3(x, level - 400.0, z))
	var h := space.intersect_ray(q)
	if not h.is_empty():
		return float((h["position"] as Vector3).y)
	if world_node != null and world_node.has_meta("ground") and not world_node.has_meta("origin_shifted"):
		return KData.height_at(world_node.get_meta("ground"), x, z)
	return -INF


func _run_step() -> void:
	var v: Array = views[vi]
	if step == 0 and sub == 0:
		v[1] = _clear_eye(v[1], v[2])
		cam.look_at_from_position(v[1], v[2])
		cam.make_current()
		gpu[v[0]] = {"on": [], "off": []}
		cpu[v[0]] = {"on": [], "off": []}
	var on: bool = seq[step]
	if sub == 0:
		_flip(on)
		acc = []
	sub += 1
	if sub > 30:
		var rid := root.get_viewport_rid()
		acc.append([RenderingServer.viewport_get_measured_render_time_gpu(rid), RenderingServer.viewport_get_measured_render_time_cpu(rid)])
	if sub == 30 and step < 2:
		var img := root.get_texture().get_image()
		img.save_png("%s/%s-%s.png" % [out_dir, v[0], "on" if on else "off"])
	if sub >= 120:
		var g := 0.0
		var c := 0.0
		for a: Array in acc:
			g += float(a[0])
			c += float(a[1])
		gpu[v[0]]["on" if on else "off"].append(g / acc.size())
		cpu[v[0]]["on" if on else "off"].append(c / acc.size())
		sub = 0
		step += 1
		if step >= seq.size():
			var gon := _mean(gpu[v[0]]["on"])
			var goff := _mean(gpu[v[0]]["off"])
			var rec := {"view": v[0], "eye": [v[1].x, v[1].y, v[1].z], "at": [v[2].x, v[2].y, v[2].z],
				"gpu_on_ms": snappedf(gon, 0.001), "gpu_off_ms": snappedf(goff, 0.001), "gpu_delta_ms": snappedf(gon - goff, 0.001),
				"gpu_runs": gpu[v[0]], "cpu_on_ms": snappedf(_mean(cpu[v[0]]["on"]), 0.001), "cpu_off_ms": snappedf(_mean(cpu[v[0]]["off"]), 0.001)}
			report["views"].append(rec)
			print("WATER-AB %s: GPU on %.3f ms, off %.3f ms, delta %.3f ms" % [v[0], gon, goff, gon - goff])
			step = 0
			vi += 1
			if vi >= views.size():
				_flip(true)
				_write()
				phase = "done"


func _mean(a: Array) -> float:
	var s := 0.0
	for x in a:
		s += float(x)
	return s / maxf(1.0, float(a.size()))


func _write() -> void:
	report["args"] = args
	var f := FileAccess.open(out_dir + "/report.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("WATER-AB report: " + out_dir + "/report.json")
