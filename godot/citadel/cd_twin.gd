extends Node3D
## THE WORLD ONCE MORE, SEEN FROM UNDER STILL WATER (2026-12-24): *the shadow of the dome of pleasure floated midway on the waves.* The screen's own
## reflections lose whatever the frame cuts off, and what the Song talks of is forty metres high; so a second eye, as far under the pool as one's own is over
## it, looks up through the water, and what it sees is laid on the pool (shaders/cd_twin.gdshader). It sees only what is told to be seen there (layer 20:
## the shells, the gardens' great things, the mountains), only while the pool itself is in sight, and smaller than the screen.
## Off switch: KFxSwitch "twin" (then the pool is plain black water).
const LAYER := 20
const COPY := ["background_energy_multiplier", "ambient_light_source", "ambient_light_color", "ambient_light_energy", "ambient_light_sky_contribution",
	"fog_enabled", "fog_mode", "fog_light_color", "fog_light_energy", "fog_sun_scatter", "fog_density", "fog_aerial_perspective", "fog_sky_affect", "fog_height", "fog_height_density", "fog_depth_begin", "fog_depth_end", "fog_depth_curve", "sky_rotation"]
var level := 0.0                 # the water's height, in the plan
var far := 150.0
var share := 0.7                 # how fine, over the screen's
var marks: Array = []            # which zones lie in it
var pts := PackedVector3Array()  # the pool's corners and middles, in the plan
var vp: SubViewport
var eye: Camera3D
var env: Environment
var mat: ShaderMaterial
var water: Array = []            # the water's meshes
var host: Node
var near := 9.0                  # so near that one need not have it before one's eyes
var deep := Vector3(0.004, 0.007, 0.009)      # what it is like down there
var but := ""                    # nodes whose name begins so are left out: a wall between the second eye and the water (it stands as far under the water as one's own over it, and nothing cuts away what is lower)
var inside := false              # it lies in a room, with the room's lamps over it and people beside it
var under := false               # ... or it is a lid, and one stands beneath it
var upright := false             # ... or a looking glass, and one stands before it:
var face := Transform3D.IDENTITY # its middle in the plan, +z out of it
var wide := Vector2.ONE          # how wide, how high
var room := AABB()               # ... and the room it can be seen from (in the plan; without a size: from everywhere)
var _marked := 0
const FOLK := 19


## a pool over `poly` (the zone's x and z), its face at y. falls: [Vector3(x, z, how hard)...]; o: inside, far, near, share, but, deep
static func pool(z: Node3D, nm: String, poly: PackedVector2Array, y: float, falls: Array, marks_: Array, o := {}) -> Node3D:
	var q: RefCounted = (load("res://citadel/cd_kit.gd") as Script).new()
	q.call("flat", "wa.black", poly, y)
	var node: Node3D = z.call("mover", nm, q, Transform3D.IDENTITY, false)
	var t: Node3D = (load("res://citadel/cd_twin.gd") as Script).new()
	t.name = nm + "Twin"
	t.set("host", z.host)
	t.set("marks", marks_)
	for e: String in o:
		t.set(e, o[e])
	z.add_child(t)
	t.call("_make", z, node, poly, y, falls)
	return t


## ... and a ceiling polished until the room hangs from it: the same, but the second eye is above it and looks down. What lies over it is not seen; whoever is in the room, is.
## parts: the ceiling's pieces (it may have a hole in it), `poly` its outline
static func lid(z: Node3D, nm: String, key: String, parts: Array, poly: PackedVector2Array, y: float, marks_: Array) -> Node3D:
	var q: RefCounted = (load("res://citadel/cd_kit.gd") as Script).new()
	for p: PackedVector2Array in parts:
		q.call("flat", key, p, y, false)
	var node: Node3D = z.call("mover", nm, q, Transform3D.IDENTITY, false)
	var t: Node3D = (load("res://citadel/cd_twin.gd") as Script).new()
	t.name = nm + "Twin"
	t.set("host", z.host)
	t.set("marks", marks_)
	t.set("under", true)
	t.set("far", 40.0)
	z.add_child(t)
	t.call("_make", z, node, poly, y, [])
	return t


## ... and a looking glass that stands or hangs: xf its middle in the zone's axes, +z out of it, w wide and h high. The second eye stands as far behind it as one's own before it, and
## looks out through it as through a window: its frustum begins at the glass, so that neither the wall behind it nor its own back is in the way
## (within: the room it belongs to, in the zone's axes. Whoever is not in there does not see it, and nothing is drawn for them)
static func glass(z: Node3D, nm: String, xf: Transform3D, w: float, h: float, within := AABB()) -> Node3D:
	var q: RefCounted = (load("res://citadel/cd_kit.gd") as Script).new()
	q.call("panel", "silv.m", Vector3(-w * 0.5, -h * 0.5, 0), Vector3(w * 0.5, -h * 0.5, 0), Vector3(w * 0.5, h * 0.5, 0), Vector3(-w * 0.5, h * 0.5, 0), Vector3.BACK)
	var node: Node3D = z.call("mover", nm, q, xf, false)
	var t: Node3D = (load("res://citadel/cd_twin.gd") as Script).new()
	t.name = nm + "Twin"
	t.set("host", z.host)
	t.set("marks", [z.get("id")])
	t.set("upright", true)
	t.set("wide", Vector2(w, h))
	t.set("room", within)
	z.add_child(t)
	t.call("_make_glass", z, node, xf)
	return t


func _make_glass(z: Node3D, node: Node3D, xf: Transform3D) -> void:
	for c: Node in node.get_children():
		if c is GeometryInstance3D:
			water.append(c)
	var base: Transform3D = host.get("frames")[z.get("id")] if host != null and host.get("frames") is Dictionary and (host.get("frames") as Dictionary).has(z.get("id")) else z.transform
	face = base * xf
	if room.has_volume():
		room = (base * room).grow(0.7)
	mat = ShaderMaterial.new()
	mat.shader = load("res://citadel/shaders/cd_looking.gdshader")
	mat.set_shader_parameter("size", wide)
	_second_eye()


func _second_eye() -> void:
	vp = SubViewport.new()
	vp.name = "Eye"
	vp.size = Vector2i(640, 360)
	vp.use_hdr_2d = true
	vp.msaa_3d = Viewport.MSAA_4X if inside else Viewport.MSAA_DISABLED      # (in a room its gilt lines lie in it near by, and nothing ripples them)
	vp.positional_shadow_atlas_size = 1024 if under or upright or inside else 0
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	eye = Camera3D.new()
	eye.cull_mask = 1 << LAYER | ((1 << FOLK) if under or upright or inside else 0)
	vp.add_child(eye)
	mat.set_shader_parameter("twin", vp.get_texture())


## the looking glass, every frame
func _look(c: Camera3D) -> void:
	var stands: Vector3 = (host as Node3D).global_position if host is Node3D else Vector3.ZERO
	var at := face.origin + stands
	var n := face.basis.z.normalized()
	var right := face.basis.x.normalized()
	var on := false
	var d := 0.0
	if c != null and is_visible_in_tree() and KFxSwitch.on("twin"):
		var o := c.global_position
		d = (o - at).dot(n)
		if d > 0.05 and o.distance_to(at) < 15.0 and (not room.has_volume() or room.has_point(o - stands)):
			for q: Vector2 in [Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				on = on or c.is_position_in_frustum(at + right * q.x * wide.x * 0.5 + Vector3.UP * q.y * wide.y * 0.5) or o.distance_to(at) < 1.6
	var was := vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS
	if on != was:
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		for w: GeometryInstance3D in water:
			w.material_override = mat if on else null
	if not on:
		return
	_mark()
	var s := get_viewport().get_visible_rect().size
	if get_viewport() is Window:
		s = Vector2((get_viewport() as Window).size)
	var tall := wide.y / maxf(0.5, c.global_position.distance_to(at)) * s.y / (2.0 * tan(deg_to_rad(c.fov) * 0.5))      # (as fine as it is seen, in steps)
	var py := clampi(ceili(tall / 128.0) * 128, 256, 1280)
	var want := Vector2i(maxi(64, roundi(py * wide.x / wide.y)), py)
	if vp.size != want:
		vp.size = want
	eye.global_transform = Transform3D(Basis(-right, Vector3.UP, -n), c.global_position - n * 2.0 * d)
	var off := at - eye.global_position
	eye.set_frustum(wide.y, Vector2(off.dot(-right), off.y), d, 60.0)
	_air()


func _make(z: Node3D, node: Node3D, poly: PackedVector2Array, y: float, falls: Array) -> void:
	for c: Node in node.get_children():
		if c is GeometryInstance3D:
			water.append(c)
	var base: Transform3D = host.get("frames")[z.get("id")] if host != null and host.get("frames") is Dictionary and (host.get("frames") as Dictionary).has(z.get("id")) else z.transform
	level = (base * Vector3(0, y, 0)).y
	var mid := Vector2.ZERO
	for p in poly:
		mid += p / poly.size()
	for p in poly:
		for u: float in [1.0, 0.5]:
			var a := mid.lerp(p, u)
			pts.append(base * Vector3(a.x, y, a.y))
	pts.append(base * Vector3(mid.x, y, mid.y))
	mat = ShaderMaterial.new()
	mat.shader = load("res://citadel/shaders/cd_lid.gdshader" if under else "res://citadel/shaders/cd_twin.gdshader")
	var fl: Array = []
	for f: Vector3 in falls:
		fl.append(Vector4(f.x, f.y, f.z, 0.0))
	if not under:
		mat.set_shader_parameter("deep", deep)
		mat.set_shader_parameter("n", fl.size())
		while fl.size() < 6:
			fl.append(Vector4.ZERO)
		mat.set_shader_parameter("fall", fl)
	_second_eye()


func _process(_dt: float) -> void:
	var c := get_viewport().get_camera_3d()
	if upright:
		_look(c)
		return
	var stands: Vector3 = (host as Node3D).global_position if host is Node3D else Vector3.ZERO      # (where the citadel itself is, in a larger world)
	var top := level + stands.y
	var on := c != null and is_visible_in_tree() and KFxSwitch.on("twin") and (c.global_position.y < top - 0.06 if under else c.global_position.y > top + 0.06)
	if on:
		on = false
		for q in pts:
			var p := q + stands
			var d := p.distance_to(c.global_position)
			if d < near or d < far and c.is_position_in_frustum(p):
				on = true
				break
	var was := vp.render_target_update_mode == SubViewport.UPDATE_ALWAYS
	if on != was:
		vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
		for w: GeometryInstance3D in water:
			w.material_override = mat if on else null
	if not on:
		return
	_mark()
	var s := get_viewport().get_visible_rect().size
	if get_viewport() is Window:
		s = Vector2((get_viewport() as Window).size)
	var part := Rect2(0, 0, 1, 1) if under else _crop(c, stands)
	var want := Vector2i(maxi(64, int(s.x * share * part.size.x)), maxi(64, int(s.y * share * part.size.y)))
	if vp.size != want:
		vp.size = want
	var x := c.get_camera_transform()
	var b := x.basis.orthonormalized()
	var o := Vector3(x.origin.x, 2.0 * top - x.origin.y, x.origin.z)
	# mirrored in the water, and turned head over heels, so that right stays right: the picture comes out upside down, and the water's shader knows
	eye.global_transform = Transform3D(Basis(Vector3(b.x.x, -b.x.y, b.x.z), -Vector3(b.y.x, -b.y.y, b.y.z), Vector3(b.z.x, -b.z.y, b.z.z)), o)
	if part.size == Vector2.ONE:
		eye.projection = Camera3D.PROJECTION_PERSPECTIVE
		eye.keep_aspect = c.keep_aspect
		eye.fov = c.fov
		eye.near = c.near
		eye.far = c.far
	else:
		var tall := 2.0 * c.near * tan(deg_to_rad(c.fov) * 0.5) * (1.0 if c.keep_aspect == Camera3D.KEEP_HEIGHT else s.y / s.x)
		var m := part.get_center() - Vector2(0.5, 0.5)
		eye.keep_aspect = Camera3D.KEEP_HEIGHT
		eye.set_frustum(tall * part.size.y, Vector2(m.x * tall * s.x / s.y, m.y * tall), c.near, c.far)
	if not under:
		mat.set_shader_parameter("cut", Vector4(part.position.x, 1.0 - part.end.y, part.size.x, part.size.y))
	_air()


## the part of the screen the water lies in (0..1, down from its top left corner), a little more all round for what the ripples bend in. In sizes of an eighth, so that the second
## eye's picture is not made anew at every step one takes
func _crop(c: Camera3D, stands: Vector3) -> Rect2:
	var s := c.get_viewport().get_visible_rect().size
	var lo := Vector2.INF
	var hi := -Vector2.INF
	for q in pts:
		var p := q + stands
		if c.is_position_behind(p):
			return Rect2(0, 0, 1, 1)
		var u := c.unproject_position(p) / s
		lo = lo.min(u)
		hi = hi.max(u)
	lo = (lo - Vector2(0.05, 0.05)).clamp(Vector2.ZERO, Vector2.ONE)
	hi = (hi + Vector2(0.05, 0.05)).clamp(Vector2.ZERO, Vector2.ONE)
	var w := Vector2(clampf(ceilf((hi.x - lo.x) * 8.0) / 8.0, 0.125, 1.0), clampf(ceilf((hi.y - lo.y) * 8.0) / 8.0, 0.125, 1.0))
	if w.x * w.y > 0.8:
		return Rect2(0, 0, 1, 1)
	return Rect2(((lo + hi) * 0.5 - w * 0.5).clamp(Vector2.ZERO, Vector2.ONE - w), w)


## the second eye breathes what the first one does
func _air() -> void:
	var from: Environment = (host.get("sky") as Node).get("env") if host != null and host.get("sky") != null else null
	if from != null:
		if env == null:
			env = Environment.new()
			env.background_mode = Environment.BG_COLOR if under or upright else Environment.BG_SKY      # (past a room's walls there is nothing to be seen in its lid)
			env.background_color = Color(0.0, 0.0, 0.0)
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			env.tonemap_exposure = 1.0
			eye.environment = env
		env.sky = from.sky
		for q: String in COPY:
			env.set(q, from.get(q))


## what is to be seen in it gets the layer the second eye sees (only what is large: small flowers would be lost in it anyhow)
func _mark() -> void:
	var zs: Dictionary = host.get("zones") if host != null else {}
	if zs.size() == _marked:
		return
	_marked = zs.size()
	for id: String in marks:
		if zs.has(id):
			_deep(zs[id])


func _deep(n: Node) -> void:
	for c: Node in n.get_children():
		if c == self or c.is_in_group("no_twin") or but != "" and str(c.name).begins_with(but):
			continue
		if upright:
			var stands: Vector3 = (host as Node3D).global_position
			var near := false
			if c is GeometryInstance3D and not c in water and not c is GPUParticles3D:
				near = ((c as GeometryInstance3D).global_transform * (c as GeometryInstance3D).get_aabb()).grow(14.0).has_point(face.origin + stands)
			elif c is Light3D:
				near = (c as Light3D).global_position.distance_to(face.origin + stands) < 18.0
			elif c is VoxelGI:
				near = true
			if near:
				(c as VisualInstance3D).layers |= 1 << LAYER
			_deep(c)
			continue
		if c is GeometryInstance3D and not c in water and not c is GPUParticles3D and not (under and ((c as GeometryInstance3D).global_transform * (c as GeometryInstance3D).get_aabb()).position.y > level + (host as Node3D).global_position.y - 0.02):
			(c as GeometryInstance3D).layers |= 1 << LAYER
		elif (under or inside) and (c is Light3D or c is VoxelGI):      # (a room has lamps of its own, and an eye is not told of a lamp that is on none of its layers)
			(c as VisualInstance3D).layers |= 1 << LAYER
		_deep(c)
