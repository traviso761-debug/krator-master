extends SceneTree
## Where one looks out of the building through a crack: from the middle of every room, six ways, with no light and nothing behind the walls.
##   godot --rendering-driver vulkan --path godot --script res://sanctum/tools/find_holes.gd -- --zones=a,b,c --in=a,b --holes=<dir> [--px=560]
## (--zones: what is built, with the neighbours one sees through a door; --in: the zones whose rooms are gone through, else all)
## (it draws, so not --headless). What no face covers stays see-through in the picture. A face that has any of that is kept, as <dir>/<room>.<n>.<face>.png,
## and a line says how much. holes.py sorts them: a window is one big piece, a fault a sliver. The doors stand shut.
const FACES := {"n": Vector3(0, 0, -1), "s": Vector3(0, 0, 1), "e": Vector3(1, 0, 0), "w": Vector3(-1, 0, 0), "up": Vector3(0, 1, 0), "dn": Vector3(0, -1, 0)}
const STEP := 13.0                 # an eye every so many metres of a long room
const EYE := 1.62
const BESIDE := 0.23               # ... and never in the middle: there something stands
var host: Node = null
var out := ""
var px := 560
var only: PackedStringArray = []
var n := 0
var vp: SubViewport = null
var cam: Camera3D = null
var todo: Array = []               # [zone, room, n, eye, face]
var at := -1
var found := 0
var zone := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--holes="):
			out = a.substr(8)
		elif a.begins_with("--in="):
			only = a.substr(5).split(",", false)
		elif a.begins_with("--px="):
			px = int(a.substr(5))
	host = (load("res://sanctum.tscn") as PackedScene).instantiate()
	root.add_child(host)


func _begin() -> void:
	_stand()
	root.disable_3d = true
	host.set_process(false)
	host.set_physics_process(false)
	for g: Node in host.find_children("*", "Node3D", true, false):      # (nothing is lit: no lamp, no probe, no bake)
		if g is Light3D or g is ReflectionProbe or g is VoxelGI or g is GPUParticles3D or g is FogVolume:
			(g as Node3D).visible = false
	for g: Node in host.get_children():
		g.process_mode = Node.PROCESS_MODE_DISABLED
	vp = SubViewport.new()
	vp.size = Vector2i(px, px)
	vp.transparent_bg = true
	vp.debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	vp.positional_shadow_atlas_size = 0
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.world_3d = root.find_world_3d()
	root.add_child(vp)
	cam = Camera3D.new()
	cam.fov = 90.0
	cam.near = 0.05
	cam.far = 600.0
	cam.cull_mask = 0xFFFFF
	var env := Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	cam.environment = env
	vp.add_child(cam)
	cam.current = true
	print("HOLES %d eyes, %d pictures" % [todo.size() / 6, todo.size()])


## where the eyes are. Before anything is switched off: a body whose process mode is disabled leaves the physics, and a ray falls through its floor
func _stand() -> void:
	var frames: Dictionary = host.get("frames")
	for r: Dictionary in host.get("rooms"):
		if not (host.get("zones") as Dictionary).has(r["zone"]) or r.get("open", false) or r.has("built") or (not only.is_empty() and not only.has(r["zone"])):
			continue
		var j := 0
		for e: Vector3 in _eyes(r):
			# (one stands on what is there: a floor may climb, or be a landing)
			var g: Vector3 = (frames[r["zone"]] as Transform3D) * e
			var hit: Dictionary = host.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(g + Vector3(0, 2.6, 0), g + Vector3(0, -3.2, 0)))
			if not hit.is_empty():
				g.y = (hit["position"] as Vector3).y + EYE
			for f: String in FACES:
				todo.append([r["zone"], r["id"], j, g, f])
			j += 1


## where one stands to look: along the room's longer side, a little off its axis
func _eyes(r: Dictionary) -> Array:
	var poly: PackedVector2Array = r["poly"]
	var b := Rect2(poly[0], Vector2.ZERO)
	for q: Vector2 in poly:
		b = b.expand(q)
	var along := Vector2(1, 0) if b.size.x > b.size.y else Vector2(0, 1)
	var long := maxf(b.size.x, b.size.y)
	var m := maxi(1, roundi(long / STEP))
	var got: Array = []
	for i in m:
		var c := b.get_center() + along * (long * ((i + 0.5) / m - 0.5)) + Vector2(along.y, along.x) * minf(b.size.x, b.size.y) * BESIDE
		if not Geometry2D.is_point_in_polygon(c, poly):
			c = b.get_center() + along * (long * ((i + 0.5) / m - 0.5)) * 0.8
		if Geometry2D.is_point_in_polygon(c, poly):
			got.append(Vector3(c.x, float(r["y"]) + EYE, c.y))
	return got


func _process(_d: float) -> bool:
	n += 1
	if n < 4:
		return false
	if n == 4:
		_begin()
		return false
	if at >= 0 and at < todo.size():
		# (what was asked for a frame ago is drawn by now)
		if n % 2 == 0:
			return false
		var t: Array = todo[at]
		var im := vp.get_texture().get_image()
		if im.detect_alpha() != Image.ALPHA_NONE:
			im.convert(Image.FORMAT_RGBA8)
			var used := 0
			var d := im.get_data()
			for q in range(3, d.size(), 4 * 7):
				used += 1 if d[q] < 8 else 0
			if used > 0:
				found += 1
				im.save_png(out.path_join("%s.%d.%s.png" % [t[1], t[2], t[4]]))
				print("HOLE %s %s %d %s: about %d points of %d" % [t[0], t[1], t[2], t[4], used * 7, px * px])
	elif at < 0 and n % 2 == 0:
		return false
	at += 1
	if at % 60 == 0:
		print("  %d of %d at %.0f s" % [at, todo.size(), Time.get_ticks_msec() / 1000.0])
	if at >= todo.size():
		print("HOLES done: %d pictures, %d with something to see through" % [todo.size(), found])
		quit()
		return true
	var w: Array = todo[at]
	if w[0] != zone:
		zone = w[0]
		var zs: Dictionary = host.get("zones")
		for o: String in zs:      # (and what one sees from it)
			(zs[o] as Node3D).visible = o == zone or o in ((zs[zone] as Node3D).get("spec") as Dictionary).get("sees", [])
	var f: Vector3 = FACES[w[4]]
	var b: Basis = ((host.get("frames") as Dictionary)[zone] as Transform3D).basis
	cam.global_transform = Transform3D(b * Basis.looking_at(f, Vector3.UP if absf(f.y) < 0.5 else Vector3.FORWARD), w[3])
	return false
