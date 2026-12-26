extends Node3D
## THE EYE ON THE ROOF (2026-12-24): *in a vision once I saw.* Over the Valide's salon stands a copper hen with one glass eye; a mirror in her head and a lens in her neck
## throw what the eye looks at down a tube on to a round white table in a dark tent. It is the oldest trick there is with a dark room and a hole, and in this one the
## picture is the citadel itself, as it is at that minute: whoever crosses the garden crosses the table. A brass handle turns her head.
## The picture is taken by a second camera, small, and only while somebody is in the room (four times a second, or as fast as the screen while the head turns).
## Off switch: KFxSwitch "obscura" (then the table is a table).
const COPY := ["background_energy_multiplier", "ambient_light_source", "ambient_light_color", "ambient_light_energy", "ambient_light_sky_contribution",
	"fog_enabled", "fog_mode", "fog_light_color", "fog_light_energy", "fog_sun_scatter", "fog_density", "fog_aerial_perspective", "fog_sky_affect", "fog_height", "fog_height_density", "fog_depth_begin", "fog_depth_end", "fog_depth_curve"]
const EVERY := 0.25
static var now := 1.15              # which way the head on the roof is turned (cd_shell_harem.gd turns it); while the table is looked at, the table says
static var at_work := false

var host: Node
var vp: SubViewport
var eye: Camera3D
var env: Environment
var mat: ShaderMaterial
var seat := Vector3.ZERO         # where the eye is, in the world
var yaw := 0.0                   # which way it looks (0 north, a quarter east): in radians
var want := 0.0
var _t := 0.0


## z: the zone; c: the table's middle (its top), r: how wide; up: the eye, in the zone; yaw0: which way it looks when nobody has turned it; hide: the layers it must not see
static func table(z: Node3D, nm: String, c: Vector3, r: float, up: Vector3, yaw0: float, hide: int) -> Node3D:
	var t: Node3D = (load("res://citadel/cd_obscura.gd") as Script).new()
	t.name = nm
	t.set("host", z.get("host"))
	z.add_child(t)
	t.call("_make", z, c, r, up, yaw0, hide)
	return t


func _make(z: Node3D, c: Vector3, r: float, up: Vector3, yaw0: float, hide: int) -> void:
	yaw = yaw0
	want = yaw0
	var base: Transform3D = host.get("frames")[z.get("id")] if host != null and host.get("frames") is Dictionary and (host.get("frames") as Dictionary).has(z.get("id")) else z.transform
	seat = base * up
	mat = ShaderMaterial.new()
	mat.shader = load("res://citadel/shaders/cd_table.gdshader")
	mat.set_shader_parameter("mid", Vector2(c.x, c.z))
	mat.set_shader_parameter("r", r)
	mat.set_shader_parameter("alb", (z.get("mats") as RefCounted).call("tex", "stone.marble.calacatta", "albedo"))
	mat.set_shader_parameter("turn", yaw)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	for j in 72:
		for q: float in [-1.0, j / 72.0, (j + 1) / 72.0]:
			st.add_vertex(c + (Vector3.ZERO if q < 0.0 else Vector3(cos(TAU * q), 0.0, sin(TAU * q)) * r))
	var mi := MeshInstance3D.new()
	mi.name = "Picture"
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.layers = z.call("layers")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	add_child(mi)
	vp = SubViewport.new()
	vp.name = "Head"
	vp.size = Vector2i(640, 640)
	vp.use_hdr_2d = true
	vp.msaa_3d = Viewport.MSAA_DISABLED
	vp.positional_shadow_atlas_size = 0
	vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(vp)
	eye = Camera3D.new()
	eye.cull_mask = 0xFFFFF & ~hide
	eye.fov = 46.0
	eye.near = 0.4
	eye.far = 6000.0
	vp.add_child(eye)
	mat.set_shader_parameter("view", vp.get_texture())


## a push at the handle: an eighth of the way round
func push(way := 1.0) -> void:
	want += way * PI * 0.25


func _process(dt: float) -> void:
	var on := is_visible_in_tree() and KFxSwitch.on("obscura")
	mat.set_shader_parameter("on", 1.0 if on else 0.0)
	if not on:
		if at_work and _t > 0.0:
			at_work = false
		if vp.render_target_update_mode != SubViewport.UPDATE_DISABLED:
			vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_t = 0.0
		return
	if not at_work:      # (one finds it where she has been looking)
		at_work = true
		yaw = now
		want = now
		mat.set_shader_parameter("turn", yaw)
	var turning := absf(want - yaw) > 0.002
	if turning:
		yaw = move_toward(yaw, want, dt * 0.42 * clampf(absf(want - yaw) * 4.0, 0.25, 1.0))
		mat.set_shader_parameter("turn", yaw)
	now = yaw
	_t -= dt
	if turning or _t <= 0.0:
		_t = EVERY
		_look()
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE


func _look() -> void:
	var d := Vector3(sin(yaw), -0.115, -cos(yaw)).normalized()
	var stands: Vector3 = (host as Node3D).global_position if host is Node3D else Vector3.ZERO      # (where the citadel itself is, in a larger world)
	eye.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP), stands + seat + Vector3(d.x, 0.0, d.z) * 0.5)
	var from: Environment = (host.get("sky") as Node).get("env") if host != null and host.get("sky") != null else null
	if from != null:
		if env == null:
			env = Environment.new()
			env.background_mode = Environment.BG_SKY
			env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
			env.tonemap_exposure = 1.0
			eye.environment = env
		env.sky = from.sky
		for q: String in COPY:
			env.set(q, from.get(q))
	var dl: Dictionary = host.get("daylight") if host != null and host.get("daylight") is Dictionary else {}
	mat.set_shader_parameter("bright", 0.85 + 2.2 * float(dl.get("night", 0.0)))      # (by night she has them put a finer glass in, she says)
