extends SceneTree
## The four effects wired 2026-12-17, each through the hook it is wired to, on a bare ground (krator/fx/README.md,
## "Burning, dissolving, shields and steam"): the boiling hero stations with their steam (KratorHeroStationRig, its
## _add_steam), a fighter with the shield arm struck from three sides (KCombatFx.shield, KCombatStats.shield_hit), a
## stand-in figure in a character's own shader forming out of the air as the teleporter's user does (KDissolve.into),
## and a hut burnt down to ash (KBurnable, its _to_ash).
##
##   <godot> --path godot --resolution 1600x900 -s res://tests/fx_wire4_shots.gd -- --shot=<dir> [--perf=<s>] [--fx-off=all]
##
## --shot: pictures of the stations and of the fighters, `stations.png` and `close.png`; --perf: GPU ms p50 over that
## many seconds once the pictures are taken (vsync off), printed as `fx-wire4 on|off ...`.

var _t := 0.0
var _out := ""
var _perf_s := 0.0
var cam: Camera3D = null
var fx: KCombatFx = null
var st: KCombatStats = null
var holder: Node3D = null
var fig: Node3D = null
var hut: KBurnable = null
var _phase := 0
var _gpu: Array = []
var _hits := 0
var _next_hit := 1.0
var _next_blink := 0.5
var _stations := 0
var _steam := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_out = a.trim_prefix("--shot=")
		elif a.begins_with("--perf="):
			_perf_s = float(a.trim_prefix("--perf="))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var w := Node3D.new()
	root.add_child(w)
	_world(w)
	# the boiling stations in a row, 5 m apart
	var x := -9.0
	for sid: String in KratorHeroStationRig.STEAM_STATIONS:
		var rig := KratorHeroStationRig.make(sid, Transform3D(Basis(Vector3.UP, 0.0), Vector3(x, 0.0, -6.0)))
		if rig != null:
			w.add_child(rig)
			_stations += 1
			_steam += rig.find_children("Steam", "KSteamPlume", true, false).size()
			print("fx-wire4: %s steam from %s" % [sid, str(rig.get_meta("steam_from", "none"))])
		x += 6.0
	# a fighter with the shield arm, at the front left
	fx = KCombatFx.new()
	w.add_child(fx)
	holder = _mannequin(w, Vector3(-1.6, 0.0, 2.0), null)
	st = KCombatStats.new()
	st.shield_max = 60.0
	st.shield = 60.0
	fx.shield(holder, st, Color(0.3, 0.75, 1.0))
	# a stand-in figure in the skin shader, forming out of the air again and again
	var skin := ShaderMaterial.new()
	skin.shader = load("res://krator/character/kchar_skin.gdshader")
	skin.set_shader_parameter("albedo", Color(0.62, 0.45, 0.36))
	fig = _mannequin(w, Vector3(1.6, 0.0, 2.0), skin)
	# a hut of crates, burnt to the ground
	var hut_node := Node3D.new()
	hut_node.position = Vector3(5.5, 0.0, 1.0)
	w.add_child(hut_node)
	for i in 3:
		var bm := BoxMesh.new()
		bm.size = Vector3(1.8 - i * 0.4, 0.9, 1.6 - i * 0.4)
		bm.subdivide_width = 16
		bm.subdivide_height = 12
		bm.subdivide_depth = 16
		var mi := MeshInstance3D.new()
		mi.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.55, 0.42, 0.26)
		mi.material_override = m
		mi.position = Vector3(0.0, 0.45 + i * 0.9, 0.0)
		hut_node.add_child(mi)
	hut = KBurnable.new()
	w.add_child(hut)
	hut.take(hut_node, {"material": "timber", "id": "lab_hut"}, null)
	hut.collapse()
	cam = Camera3D.new()
	cam.far = 500.0
	w.add_child(cam)
	cam.look_at_from_position(Vector3(0.0, 4.0, 13.0), Vector3(0.0, 1.4, -2.0))
	cam.current = true
	print("fx-wire4: %d stations, %d plumes; shield %s" % [_stations, _steam, str(holder.find_children("*", "KShield", true, false).size())])


func _process(dt: float) -> bool:
	_t += dt
	fx.step(dt)
	hut.step(dt)
	if _t > _next_hit:
		_next_hit = _t + 0.5
		_hits += 1
		var a := float(_hits) * 2.3
		st.set_meta("k_threat_from", holder.global_position + Vector3(sin(a) * 6.0, 1.2 + cos(a * 1.7) * 0.6, cos(a) * 6.0 + 3.0))
		st.shield_hit.emit(4.0, st.shield)
	if _t > _next_blink:
		_next_blink = _t + 2.4
		KDissolve.into(fig, 1.6, {"color": Color(0.5, 0.8, 1.0), "energy": 3.0, "noise": 0.5})
	if _phase == 0 and _t > 3.2:
		_phase = 1
		_save("stations.png")
		cam.look_at_from_position(Vector3(1.0, 1.8, 7.2), Vector3(1.0, 1.0, 1.5))
		_next_blink = _t + 0.05
	elif _phase == 1 and _t > 4.0:
		_phase = 2
		_save("close.png")
		cam.look_at_from_position(Vector3(0.0, 4.0, 13.0), Vector3(0.0, 1.4, -2.0))
		_t = 4.0
		if _perf_s <= 0.0:
			quit(0)
	elif _phase == 2:
		_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()))
		if _t > 4.0 + _perf_s:
			_gpu.sort()
			print("fx-wire4 %s: gpu ms p50 %.2f over %d frames (%d plumes)" % ["off" if _steam == 0 else "on", _gpu[_gpu.size() / 2], _gpu.size(), _steam])
			quit(0)
	return false


func _save(n: String) -> void:
	if _out == "":
		return
	DirAccess.make_dir_recursive_absolute(_out)
	root.get_texture().get_image().save_png(_out.path_join(n))
	print("shot: ", _out.path_join(n))


func _world(w: Node3D) -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.glow_enabled = true
	env.environment = e
	w.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, 30.0, 0.0)
	sun.shadow_enabled = true
	w.add_child(sun)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80.0, 80.0)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.36, 0.3, 0.24)
	gm.roughness = 0.95
	g.material_override = gm
	w.add_child(g)


## a stand-in figure, 1.8 m: capsules and a ball, in `mat` (a plain grey-brown when null)
func _mannequin(w: Node3D, at: Vector3, mat: Material) -> Node3D:
	var r := Node3D.new()
	r.position = at
	if mat == null:
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.42, 0.38, 0.34)
		mat = m
	for p: Array in [[0.17, 0.62, Vector3(0, 1.2, 0), 0.0], [0.07, 0.8, Vector3(-0.1, 0.42, 0), 0.0], [0.07, 0.8, Vector3(0.1, 0.42, 0), 0.0],
			[0.055, 0.66, Vector3(-0.3, 1.18, 0), 12.0], [0.055, 0.66, Vector3(0.3, 1.18, 0), -12.0], [0.11, 0.24, Vector3(0, 1.66, 0), 0.0]]:
		var cm := CapsuleMesh.new()
		cm.radius = p[0]
		cm.height = maxf(p[1], p[0] * 2.0)
		cm.radial_segments = 24
		cm.rings = 12
		var mi := MeshInstance3D.new()
		mi.mesh = cm
		mi.material_override = mat
		mi.position = p[2]
		mi.rotation_degrees.z = p[3]
		r.add_child(mi)
	w.add_child(r)
	return r
