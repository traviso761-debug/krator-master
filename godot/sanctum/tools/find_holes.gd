extends SceneTree
## Where one looks out of the building through a crack: from the middle of every room, six ways, with no light and nothing behind the walls.
##   godot --rendering-driver vulkan --path godot --script res://sanctum/tools/find_holes.gd -- --zones=a,b,c --in=a,b --holes=<dir> [--px=560]
## With --corners, from every corner of every room instead, a step from both walls: what stands open behind a pilaster shows along the wall only.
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
var some := ""                     # --rooms=well.at: only the rooms whose name begins so
var n := 0
var vp: SubViewport = null
var cam: Camera3D = null
var todo: Array = []               # [zone, room, n, eye, face]
var at := -1
var found := 0
var zone := ""
var backs := false
var corners := false
# the tower's own skin hangs before the great windows of the House, the suites and the Last Light, turned outward: from inside it is not there
const SKIN := ["M_fac_prow", "M_fac_star"]
# --backs: the other question. Nobody inside a building should ever see the back of a face before the front of one: where he does, a solid is wound
# inside out (one looks through its near side at the inside of its far one), or a wall was drawn for the room next door only. Backs are magenta,
# what is meant to be seen from both sides (cloth, leaves) is grey or left out. (A back counts only if no front follows within a hand behind it:
# two rooms' walls stand back to back, the one a finger through the other, and nobody sees it. So a back is drawn a hand farther off than it is)
const LOOK := "shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform float two = 0.0;\nuniform float hand = 0.12;\nvoid fragment() {\n\tvec3 w = abs((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);\n\tif (two > 1.5) { discard; }\n\tALBEDO = FRONT_FACING || two > 0.5 ? vec3(0.10 + 0.22 * w.y + 0.12 * w.x + 0.05 * w.z) : vec3(1.0, 0.0, 1.0);\n\tvec4 c = PROJECTION_MATRIX * vec4(VERTEX + (FRONT_FACING || two > 0.5 ? vec3(0.0) : normalize(VERTEX) * hand), 1.0);\n\tDEPTH = c.z / c.w;\n}\n"


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--holes="):
			out = a.substr(8)
		elif a.begins_with("--in="):
			only = a.substr(5).split(",", false)
		elif a.begins_with("--px="):
			px = int(a.substr(5))
		elif a.begins_with("--rooms="):
			some = a.substr(8)
		elif a == "--backs":
			backs = true
		elif a == "--corners":
			corners = true
	host = (load(preload("res://sanctum/tools/which.gd").scene()) as PackedScene).instantiate()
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
	if backs:
		_repaint()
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
	if some != "":
		todo = todo.filter(func(q: Array) -> bool: return str(q[1]).begins_with(some))
	print("HOLES %d eyes, %d pictures" % [todo.size() / 6, todo.size()])


## every surface in one of three plain paints: seen from the front only, from both sides, not at all (glass, leaves cut out of a card)
func _repaint() -> void:
	var sh := Shader.new()
	sh.code = LOOK
	var paint: Array = []
	for i in 3:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("two", float(i))
		paint.append(m)
	var done := {}
	var outside: bool = only.is_empty() or ["gate", "petitions", "roof", "shell"].any(func(q: String) -> bool: return only.has(q))
	for g: Node in host.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		var mesh: Mesh = null
		if g is MultiMeshInstance3D and (g as MultiMeshInstance3D).multimesh != null:
			mesh = (g as MultiMeshInstance3D).multimesh.mesh
		elif g is MeshInstance3D:
			mesh = (g as MeshInstance3D).mesh
		if mesh == null:
			continue
		var over := gi.material_override
		gi.material_override = null
		gi.material_overlay = null
		if done.has(mesh):
			continue
		done[mesh] = true
		for s in mesh.get_surface_count():
			var m: Material = over if over != null else (g as MeshInstance3D).get_active_material(s) if g is MeshInstance3D else mesh.surface_get_material(s)
			var how := 2 if String(g.name) in SKIN and not outside else _sides(m)
			if g is MeshInstance3D and (g as MeshInstance3D).get_surface_override_material(s) != null:
				(g as MeshInstance3D).set_surface_override_material(s, null)
			if mesh is PrimitiveMesh:
				(mesh as PrimitiveMesh).material = paint[how]
			else:
				mesh.surface_set_material(s, paint[how])


func _sides(m: Material) -> int:
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		var c := (m as ShaderMaterial).shader.code
		var cut := c.contains("ALPHA") or c.contains("discard") or c.contains("blend_")
		return 2 if cut else (1 if c.contains("cull_disabled") else 0)
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D
		return 2 if b.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED else (1 if b.cull_mode == BaseMaterial3D.CULL_DISABLED else 0)
	return 0


## where the eyes are. Before anything is switched off: a body whose process mode is disabled leaves the physics, and a ray falls through its floor
func _stand() -> void:
	var frames: Dictionary = host.get("frames")
	for r: Dictionary in host.get("rooms"):
		if not (host.get("zones") as Dictionary).has(r["zone"]) or (r.get("open", false) and not backs) or r.has("built") or (not only.is_empty() and not only.has(r["zone"])):
			continue
		var j := 0
		for e: Vector3 in (_corners(r) if corners else _eyes(r)):
			var g := _aside(r, e, frames[r["zone"]])
			if g == Vector3.INF:
				j += 1
				continue
			for f: String in FACES:
				todo.append([r["zone"], r["id"], j, g, f])
			j += 1
	# ... and where one walks that is no room of the plan's: the walkways round the well were looked at by nobody for two drafts, and three of
	# their doors had two walls in one place. A zone says where: set_meta("look", [[name, eye in its own axes], ...])
	for zn: String in host.get("zones"):
		if corners or not only.is_empty() and not only.has(zn):
			continue
		var seen := {}
		for q: Array in (host.get("zones")[zn] as Node).get_meta("look", []):
			seen[q[0]] = int(seen.get(q[0], -1)) + 1
			for f: String in FACES:
				todo.append([zn, q[0], seen[q[0]], (frames[zn] as Transform3D) * (q[1] as Vector3), f])


## one stands on what is there (a floor may climb, or be a landing), and with air round one's head: an eye inside a screen or a bookcase sees that
## and nothing of the room, and the room passes for sound. So a step aside, then two, then more, till there is room; and it is said
func _aside(r: Dictionary, e: Vector3, frame: Transform3D) -> Vector3:
	var space: PhysicsDirectSpaceState3D = host.get_world_3d().direct_space_state
	var head := SphereShape3D.new()
	head.radius = 0.35
	var ask := PhysicsShapeQueryParameters3D.new()
	ask.shape = head
	var first := Vector3.INF
	for step: float in [0.0, 0.8, 1.6, 2.6, 4.0]:
		for i in (8 if step > 0.0 else 1):
			var c := e + Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0)) * step
			if not Geometry2D.is_point_in_polygon(Vector2(c.x, c.z), r["poly"]):
				continue
			var g: Vector3 = frame * c
			var up := minf(2.6, float(r["h"]) - EYE - 0.15)      # (from under the ceiling: from over it the eye was set down on the room's roof)
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(g + Vector3(0, up, 0), g + Vector3(0, -3.2, 0)))
			if not hit.is_empty():
				var fl: float = (hit["position"] as Vector3).y
				if fl - (g.y - EYE) > float(r["h"]) - EYE - 0.15:      # (that is the top of a wall, or the roof)
					continue
				g.y = fl + EYE
			if first == Vector3.INF:
				first = g
			ask.transform = Transform3D(Basis.IDENTITY, g)
			if space.intersect_shape(ask, 1).is_empty():
				if step > 0.0:
					print("  %s: something stands where the eye was to be; %.1f m aside" % [r["id"], step])
				return g
	print("  %s: NO ROOM for an eye at (%.1f, %.1f)" % [r["id"], e.x, e.z])
	if corners:      # (a corner of the plan's outline that is wall in the building: nothing is to be seen from inside it)
		return Vector3.INF
	return first if first != Vector3.INF else frame * e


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


## its corners, eighty centimetres from both walls; one for two that are closer to one another than a man is tall
func _corners(r: Dictionary) -> Array:
	var poly: PackedVector2Array = r["poly"]
	var m := poly.size()
	var got: Array = []
	for i in m:
		var a := (poly[(i + m - 1) % m] - poly[i]).normalized()
		var b := (poly[(i + 1) % m] - poly[i]).normalized()
		var wide := absf(a.cross(b))
		if a.dot(b) < -0.9 or wide < 0.05:
			continue
		for s: float in [1.0, -1.0]:      # (inward, whichever way the outline runs and the corner turns)
			var c := poly[i] + (a + b) * s * 0.8 / wide
			var e := Vector3(c.x, float(r["y"]) + EYE, c.y)
			if Geometry2D.is_point_in_polygon(c, poly):
				if not got.any(func(q: Vector3) -> bool: return q.distance_to(e) < 1.7):
					got.append(e)
				break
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
		if backs or im.detect_alpha() != Image.ALPHA_NONE:
			im.convert(Image.FORMAT_RGBA8)
			var used := 0
			var d := im.get_data()
			for q in range(3, d.size(), 4 * 7):
				if (d[q - 3] > 240 and d[q - 2] < 12 and d[q - 1] > 240) if backs else d[q] < 8:
					used += 1
			if used > 0:
				found += 1
				im.save_png(out.path_join("%s.%d.%s.png" % [t[1], t[2], t[4]]))
				print("HOLE %s %s %d %s eye %.3f %.3f %.3f: about %d points of %d" % [t[0], t[1], t[2], t[4], (t[3] as Vector3).x, (t[3] as Vector3).y, (t[3] as Vector3).z, used * 7, px * px])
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
		var bl: Dictionary = host.get("_blinds")      # (a room that is drawn has its own door: not the one that stands in for it)
		for o: String in bl:
			(bl[o] as Node3D).visible = not (zs.has(o) and (zs[o] as Node3D).visible)
	var f: Vector3 = FACES[w[4]]
	var b: Basis = ((host.get("frames") as Dictionary)[zone] as Transform3D).basis
	cam.global_transform = Transform3D(b * Basis.looking_at(f, Vector3.UP if absf(f.y) < 0.5 else Vector3.FORWARD), w[3])
	return false
