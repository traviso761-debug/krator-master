extends SceneTree
## THE GROUND AT A WALKER'S FEET, ALONE (krator/near_ground.gd): the drawn world's own land with the biomes' soils, its middle shapes and its worn
## trails (with -- --soils), the near ground, the field stones, the crags and the ledges past it (krator/rocks; --no-field-stones, --no-crags,
## --no-ledges), the shrubs (xanadu/xa_bushes.gd; --no-bushes, --no-far-scrub), a sun and a sky, and nothing else: no towns, stations, plants, other
## rocks or carved rivers. For tuning a soil's relief and stones (`near` in
## data/xanadu-sphere/terrain_rules.json) in a minute a round; the world itself is shot by tests/xanadu_terrain_look.gd. Never headless:
##   python tools/harness.py lock --priority --lane rtx -- <godot> --path godot --resolution 1280x720 --script res://tests/xanadu_near_ground_look.gd -- --out=<dir>
## --only=a,b            these spots (VIEWS)
## --at=<name>:<x>,<z>,<eye over the ground>,<to x>,<to z>[,<fov>]
## --states=on,off       with the near ground, without it (both)
## --sun=<height>,<turn> degrees (24,-60)
## --sky=<hour>          the game's own sky, light and grade at that hour instead (krator/sky.gd, xanadu/xa_look.gd; --look=, --old-light)
## --near=<soil>:<rise>,<shape>,<m>,<wide>,<stones>   another relief for a soil, tried without writing it down
## --also=<name>:<uniform>=<value>[,...]   the picture once more with these of the ground's own numbers so (as often as it is given)
## --maps                the maps too: relief, lumps, stones, grass, and the sun's and the sky's shares, <name>_lie4.png and so on
## --time=<n>            no pictures: what a frame costs the card and the script, n frames a state
## --count               no pictures: how much a frame draws, in the view and in the sun's shadow maps (objects, triangles, draws)

const Region := preload("res://krator/xa_region_ground.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const NearGround := preload("res://krator/near_ground.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const Rocks := preload("res://krator/rocks/krock_stream.gd")
const LandShape := preload("res://krator/land_shape.gd")
const LandWays := preload("res://krator/land_ways.gd")
const SkyScript := preload("res://krator/sky.gd")
const XaLook := preload("res://xanadu/xa_look.gd")
const XaSampler := preload("res://xanadu/xa_sampler.gd")
const XaBushes := preload("res://xanadu/xa_bushes.gd")
## name, the eye's place (the drawn world's own metres), its height over the ground, the place looked at, the view's angle
const VIEWS := [
	["high_rift", -155334.0, -59682.0, 1.7, -155450.0, -59500.0, 60.0],
	["xanadu", -238929.0, -61045.0, 1.7, -239110.0, -61150.0, 60.0],
	["catch", -212458.0, -81512.0, 1.7, -212660.0, -81580.0, 60.0],
	["rift", -256281.0, -59310.0, 1.7, -256450.0, -59200.0, 60.0],
	["bowl", -205970.0, -103633.0, 1.7, -205900.0, -103430.0, 60.0],
	["gods_hearth", -234686.0, -83046.0, 1.7, -234780.0, -82850.0, 60.0],
]

var out_dir := ""
var stones: Node3D = null
var bushes: Node3D = null


func _initialize() -> void:
	_run()


static func _arg(k: String, d := "") -> String:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--" + k + "="):
			return a.substr(k.length() + 3)
	return d


func _run() -> void:
	out_dir = _arg("out", ProjectSettings.globalize_path("res://../shots/near-ground"))
	DirAccess.make_dir_recursive_absolute(out_dir)
	await process_frame
	var anchor := Node3D.new()
	root.add_child(anchor)
	var land := Node3D.new()
	anchor.add_child(land)
	var water := Node3D.new()
	anchor.add_child(water)
	var region: RefCounted = Region.new()
	region.set("anchor", anchor)
	region.call("use_drawn")
	var t0 := Time.get_ticks_msec()
	if not bool(region.call("load_data")):
		print("FAIL  the drawn world is not here (godot/data/xanadu-drawn)")
		quit(1)
		return
	if LandWays.wanted():
		region.set("land_ways", LandWays.make(region))
	if LandShape.wanted():
		region.call("set_land_shape", LandShape.make(region, "res://data/xanadu-sphere/stands.json"))
	region.call("build", land, water)
	var g: ShaderMaterial = region.get("mat_ground")
	(load("res://xanadu_open.gd") as GDScript).call("ground_look", g, region.get("meta"))
	print("soils ", BiomeSoils.switch_on(g, region.get("off")))
	g.set_shader_parameter("slope_soft", 3.0)
	g.set_shader_parameter("slope_soft_far", 2.0)
	g.set_shader_parameter("slope_shift", 0.15)
	var sun := _sky(float(_arg("sky"))) if _arg("sky") != "" else _plain_sun()
	g.set_shader_parameter("sun_w", sun.global_basis.z)
	var cam := Camera3D.new()
	root.add_child(cam)
	cam.far = 30000.0
	cam.near = 0.05
	cam.current = true
	var near := NearGround.new()
	root.add_child(near)
	var laid := near.setup(region, {})
	_try(near)
	stones = Rocks.new()
	anchor.add_child(stones)
	stones.call("setup", region, {"slope_shift": 0.15, "lie": BiomeLie.make(region.get("off"))})
	if stones.get("G") != null:
		(stones.get("ctx") as Dictionary)["packs"] = false
	if not OS.get_cmdline_user_args().has("--no-bushes"):
		var smp: RefCounted = XaSampler.new(region, null)
		smp.set("lie", BiomeLie.make(region.get("off")))
		bushes = XaBushes.new()
		bushes.set("sampler", smp)
		anchor.add_child(bushes)
	print("near ground ", laid, "; world ", Time.get_ticks_msec() - t0, " ms")
	if not laid:
		quit(1)
		return
	var views := VIEWS.duplicate()
	var only := _arg("only")
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--at="):
			var q := a.substr(5).split(":")
			var f := q[1].split_floats(",")
			views.append([q[0], f[0], f[1], f[2], f[3], f[4], f[5] if f.size() > 5 else 60.0])
			only += "," + q[0]
	for v: Array in views:
		if only != "" and not only.split(",").has(v[0]):
			continue
		await _view(v, region, near, cam, sun)
	quit(0)


## the game's sky, its look and its light by day, at one hour
var _xlook: RefCounted = null
func _sky(hour: float) -> DirectionalLight3D:
	var sky: Node = SkyScript.new()
	sky.set("site_px", Vector2(1306.0, 1634.0) + Vector2(-223008.0, -54432.0) / 2000.0)      # (xanadu_open _site_px)
	sky.set("day", 22.0)
	sky.set("hour", hour)
	root.add_child(sky)
	_xlook = XaLook.new()
	_xlook.call("setup", sky, KratorLook.from_args(OS.get_cmdline_user_args()), root)
	return sky.get("sun")


func _plain_sun() -> DirectionalLight3D:
	var sa := _arg("sun", "24,-60").split_floats(",")
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-sa[0], sa[1], 0.0)
	sun.light_color = Color(1.0, 0.90, 0.77)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 320.0
	root.add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.20, 0.33, 0.56)
	sm.sky_horizon_color = Color(0.62, 0.68, 0.74)
	sm.ground_horizon_color = Color(0.55, 0.55, 0.52)
	sm.ground_bottom_color = Color(0.30, 0.27, 0.24)
	env.sky = Sky.new()
	env.sky.sky_material = sm
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	return sun


## --near=: a soil's row as this run is to have it
func _try(near: NearGround) -> void:
	var img := NearGround.soils_table()
	var pack: Array = BiomeSoils.read(BiomeSoils.PACK + "soils.json")["soils"]
	var any := false
	for a: String in OS.get_cmdline_user_args():
		if not a.begins_with("--near="):
			continue
		var q := a.substr(7).split(":")
		var f := q[1].split(",")
		for i in pack.size():
			if pack[i]["id"] == q[0]:
				img.set_pixel(i, 0, Color(float(f[0]), float(f[2]), roundf(256.0 / float(f[3])), float(NearGround.KINDS[f[1]])))
				var w := img.get_pixel(i, 1)
				img.set_pixel(i, 1, Color(float(f[4]), w.g, w.b, w.a))
				any = true
	if any:
		near.set_soils(img)


func _view(v: Array, region: RefCounted, near: NearGround, cam: Camera3D, sun: DirectionalLight3D) -> void:
	var t0 := Time.get_ticks_msec()
	var from: Vector2 = region.call("sphere_to_scene", float(v[1]), float(v[2]))
	var to: Vector2 = region.call("sphere_to_scene", float(v[4]), float(v[5]))
	region.call("rebase_to", from.x, from.y)
	var org: Vector2 = region.get("origin")
	var e := from - org
	var t := to - org
	cam.fov = float(v[6])
	RenderingServer.render_loop_enabled = false
	var y := 0.0
	for i in 4000:
		y = float(region.call("local_h", e.x, e.y))
		cam.look_at_from_position(Vector3(e.x, y + float(v[3]), e.y), Vector3(t.x, float(region.call("local_h", t.x, t.y)), t.y))
		region.call("update_local", cam.global_position)
		await process_frame
		if i > 3 and bool(region.call("is_settled")):
			break
	var t1 := Time.get_ticks_msec()
	RenderingServer.render_loop_enabled = true
	(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("noise_off", org)
	stones.call("plan_now", Vector3(from.x, y + float(v[3]), from.y))
	if bushes != null:
		bushes.call("rebuild", from)
		bushes.call("rebuild_far", from)
	print("%s: field stones %s, shrubs %s" % [v[0], (stones.get("stats") as Dictionary).get("by_class"), [bushes.get("count"), bushes.get("far_count")] if bushes != null else []])
	for s: String in _arg("states", "on,off").split(","):
		near.on = s == "on"
		root.disable_3d = true      # (only the maps are drawn until they are whole: a picture a frame would take a software card minutes)
		near.step(cam.global_position, Vector3(INF, 0.0, 0.0), 1.0)
		var n := 0
		while n < 90:
			await process_frame
			near.step(cam.global_position, Vector3(INF, 0.0, 0.0), 1.0)
			n += 1
			if n > 5 and near.settled():
				break
		var count := OS.get_cmdline_user_args().has("--count")
		root.scaling_3d_scale = 0.25 if count else 1.0      # (which stage of a mesh is drawn goes by the window, not by this)
		root.disable_3d = false
		await process_frame
		await process_frame
		await RenderingServer.frame_post_draw
		if count:
			var said := PackedStringArray()
			for q in [Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_TYPE_SHADOW]:
				said.append("%d objects, %.2f million triangles, %d draws" % [root.get_render_info(q, Viewport.RENDER_INFO_OBJECTS_IN_FRAME),
					root.get_render_info(q, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME) / 1.0e6, root.get_render_info(q, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
			print("COUNT %s %s: in the view %s; in its shadows %s" % [v[0], s, said[0], said[1]])
			continue
		var k := int(_arg("time", "0"))
		if k > 0:
			await _time(v[0], s, k, near, cam)
			continue
		root.get_texture().get_image().save_png("%s/%s_%s.png" % [out_dir, v[0], s])
		for a: String in OS.get_cmdline_user_args():
			if a.begins_with("--also="):
				await _also(a.substr(7), "%s/%s_%s" % [out_dir, v[0], s], region)
		if s == "on" and OS.get_cmdline_user_args().has("--maps"):
			near.save_maps("%s/%s" % [out_dir, v[0]])
		print("%s %s: ground %d ms, near ground after %d frames, reach %s, %s" % [v[0], s, t1 - t0, n, near.reach, near.stats])


## the same once more with a few of the ground's numbers changed
func _also(what: String, to: String, region: RefCounted) -> void:
	var was := []
	for q: String in what.get_slice(":", 1).split(","):
		for m: ShaderMaterial in [region.get("mat_ground"), region.get("mat_near")] + Array(region.get("_near_followers")):
			if m != null:
				was.append([m, q.get_slice("=", 0), m.get_shader_parameter(q.get_slice("=", 0))])
				m.set_shader_parameter(q.get_slice("=", 0), str_to_var(q.get_slice("=", 1)))
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s_%s.png" % [to, what.get_slice(":", 0)])
	for w: Array in was:
		(w[0] as ShaderMaterial).set_shader_parameter(w[1], w[2])


func _time(id: String, state: String, k: int, near: NearGround, cam: Camera3D) -> void:
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var g: Array[float] = []
	var u: Array[float] = []
	for i in k + 10:
		near.step(cam.global_position, Vector3(INF, 0.0, 0.0), 0.016)
		await process_frame
		if i >= 10:
			g.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			u.append(float(near.stats["us"]))
	g.sort()
	u.sort()
	print("TIME %s %s: card %.2f ms, the near ground's script %.0f us, %d draws" % [id, state, g[k / 2], u[k / 2], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
